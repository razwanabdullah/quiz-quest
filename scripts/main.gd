extends Control
## Quiz Quest: a simple trivia game for Android.
## The whole UI is built in code so it is easy to read and change.

const Questions = preload("res://scripts/questions.gd")

const SAVE_PATH := "user://save.cfg"
const QUESTIONS_PER_ROUND := 10
const TIME_PER_QUESTION := 15.0
const POINTS_CORRECT := 100
const POINTS_PER_SECOND_LEFT := 10

const COLOR_BG := Color("#14112b")
const COLOR_CARD := Color("#241f4a")
const COLOR_ACCENT := Color("#ffb627")
const COLOR_CORRECT := Color("#2ecc71")
const COLOR_WRONG := Color("#e74c3c")
const COLOR_TEXT := Color("#f5f3ff")
const COLOR_MUTED := Color("#a9a3d6")

var round_questions: Array = []
var current_index := 0
var current_correct := 0
var score := 0
var correct_count := 0
var best_score := 0
var time_left := 0.0
var answering := false
var round_id := 0

var menu_screen: VBoxContainer
var game_screen: VBoxContainer
var result_screen: VBoxContainer
var best_label: Label
var progress_label: Label
var score_label: Label
var category_label: Label
var timer_bar: ProgressBar
var question_label: Label
var option_buttons: Array[Button] = []
var result_title: Label
var result_detail: Label


func _ready() -> void:
	randomize()
	_load_best()
	_build_ui()
	_show_screen(menu_screen)


func _process(delta: float) -> void:
	if not answering:
		return
	time_left -= delta
	timer_bar.value = maxf(time_left, 0.0)
	if time_left <= 0.0:
		_on_answer(-1)


func _notification(what: int) -> void:
	# Android back button: go to the menu, or quit from the menu.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if menu_screen.visible:
			get_tree().quit()
		else:
			answering = false
			round_id += 1
			_show_menu()


# ─── Game flow ──────────────────────────────────────────────────────────────

func _start_game() -> void:
	round_id += 1
	var pool: Array = Questions.ALL.duplicate(true)
	pool.shuffle()
	round_questions = pool.slice(0, mini(QUESTIONS_PER_ROUND, pool.size()))
	current_index = 0
	score = 0
	correct_count = 0
	_show_screen(game_screen)
	_show_question()


func _show_question() -> void:
	var q: Dictionary = round_questions[current_index]
	progress_label.text = "Question %d / %d" % [current_index + 1, round_questions.size()]
	score_label.text = "Score: %d" % score
	category_label.text = str(q.get("category", "")).to_upper()
	question_label.text = q["q"]

	# Shuffle the options and remember where the right one ended up.
	var order := [0, 1, 2, 3]
	order.shuffle()
	current_correct = order.find(int(q["answer"]))
	for i in 4:
		var b := option_buttons[i]
		b.text = q["options"][order[i]]
		b.disabled = false
		_style_button(b, COLOR_CARD)

	time_left = TIME_PER_QUESTION
	timer_bar.value = time_left
	answering = true


func _on_answer(choice: int) -> void:
	if not answering:
		return
	answering = false
	var my_round := round_id

	if choice == current_correct:
		var bonus := int(ceil(maxf(time_left, 0.0))) * POINTS_PER_SECOND_LEFT
		score += POINTS_CORRECT + bonus
		correct_count += 1

	for b in option_buttons:
		b.disabled = true
	_style_button(option_buttons[current_correct], COLOR_CORRECT)
	if choice >= 0 and choice != current_correct:
		_style_button(option_buttons[choice], COLOR_WRONG)
	score_label.text = "Score: %d" % score

	await get_tree().create_timer(1.2).timeout
	if my_round != round_id:
		return  # the player left this round

	current_index += 1
	if current_index < round_questions.size():
		_show_question()
	else:
		_show_results()


func _show_results() -> void:
	var total := round_questions.size()
	var ratio := float(correct_count) / float(total)
	if ratio >= 0.9:
		result_title.text = "Genius!"
	elif ratio >= 0.6:
		result_title.text = "Great job!"
	elif ratio >= 0.3:
		result_title.text = "Not bad!"
	else:
		result_title.text = "Keep practising!"

	var text := "You got %d of %d right\nScore: %d" % [correct_count, total, score]
	if score > best_score:
		best_score = score
		_save_best()
		text += "\nNew best score!"
	else:
		text += "\nBest: %d" % best_score
	result_detail.text = text
	_show_screen(result_screen)


func _show_menu() -> void:
	best_label.text = "Best score: %d" % best_score
	_show_screen(menu_screen)


func _show_screen(screen: Control) -> void:
	for s in [menu_screen, game_screen, result_screen]:
		s.visible = s == screen
	if screen == menu_screen:
		best_label.text = "Best score: %d" % best_score


# ─── Saving ─────────────────────────────────────────────────────────────────

func _load_best() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_score = int(cfg.get_value("stats", "best_score", 0))


func _save_best() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "best_score", best_score)
	cfg.save(SAVE_PATH)


# ─── UI building ────────────────────────────────────────────────────────────

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	add_child(margin)

	menu_screen = _build_menu()
	game_screen = _build_game()
	result_screen = _build_result()
	for s in [menu_screen, game_screen, result_screen]:
		margin.add_child(s)


func _build_menu() -> VBoxContainer:
	var box := _make_screen()
	box.add_child(_make_label("Quiz Quest", 88, COLOR_ACCENT))
	box.add_child(_make_label("How much do you really know?", 32, COLOR_MUTED))
	box.add_child(_spacer(60))
	var play := _make_button("Play", COLOR_ACCENT, COLOR_BG)
	play.pressed.connect(_start_game)
	box.add_child(play)
	best_label = _make_label("", 30, COLOR_MUTED)
	box.add_child(best_label)
	return box


func _build_game() -> VBoxContainer:
	var box := _make_screen()
	box.alignment = BoxContainer.ALIGNMENT_BEGIN

	var top := HBoxContainer.new()
	progress_label = _make_label("", 28, COLOR_MUTED)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_label = _make_label("", 28, COLOR_ACCENT)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(progress_label)
	top.add_child(score_label)
	box.add_child(top)

	timer_bar = ProgressBar.new()
	timer_bar.max_value = TIME_PER_QUESTION
	timer_bar.show_percentage = false
	timer_bar.custom_minimum_size = Vector2(0, 14)
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = COLOR_CARD
	bar_bg.set_corner_radius_all(7)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = COLOR_ACCENT
	bar_fill.set_corner_radius_all(7)
	timer_bar.add_theme_stylebox_override("background", bar_bg)
	timer_bar.add_theme_stylebox_override("fill", bar_fill)
	box.add_child(timer_bar)

	box.add_child(_spacer(20))
	category_label = _make_label("", 26, COLOR_ACCENT)
	box.add_child(category_label)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 320)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = COLOR_CARD
	card_style.set_corner_radius_all(28)
	card_style.set_content_margin_all(32)
	card.add_theme_stylebox_override("panel", card_style)
	question_label = _make_label("", 42)
	question_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(question_label)
	box.add_child(card)

	box.add_child(_spacer(20))
	for i in 4:
		var b := _make_button("", COLOR_CARD, COLOR_TEXT)
		b.pressed.connect(_on_answer.bind(i))
		option_buttons.append(b)
		box.add_child(b)
	return box


func _build_result() -> VBoxContainer:
	var box := _make_screen()
	result_title = _make_label("", 80, COLOR_ACCENT)
	box.add_child(result_title)
	result_detail = _make_label("", 38)
	box.add_child(result_detail)
	box.add_child(_spacer(60))
	var again := _make_button("Play again", COLOR_ACCENT, COLOR_BG)
	again.pressed.connect(_start_game)
	box.add_child(again)
	var menu := _make_button("Menu", COLOR_CARD, COLOR_TEXT)
	menu.pressed.connect(_show_menu)
	box.add_child(menu)
	return box


func _make_screen() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	return box


func _make_label(text: String, font_size: int, color: Color = COLOR_TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _make_button(text: String, bg: Color, fg: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 110)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 34)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_style_button(b, bg)
	return b


func _style_button(b: Button, color: Color) -> void:
	var states := {
		"normal": color,
		"hover": color.lightened(0.08),
		"pressed": color.darkened(0.15),
		"disabled": color,
	}
	for state in states:
		var sb := StyleBoxFlat.new()
		sb.bg_color = states[state]
		sb.set_corner_radius_all(24)
		sb.set_content_margin_all(20)
		b.add_theme_stylebox_override(state, sb)


func _spacer(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c
