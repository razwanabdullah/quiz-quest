extends SceneTree
## Headless test runner. No add-ons needed:
##   godot --headless --path . -s tests/run_tests.gd
## Exits with code 1 if any check fails, so CI can gate on it.

const Rules = preload("res://scripts/rules.gd")
const Questions = preload("res://scripts/questions.gd")

var _passed := 0
var _failed := 0


func _init() -> void:
	for method in get_method_list():
		var name: String = method["name"]
		if name.begins_with("test_"):
			call(name)
	print("\n%d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + label)
		print("FAIL: ", label)


func check_eq(actual, expected, label: String) -> void:
	check(actual == expected, "%s (expected %s, got %s)" % [label, expected, actual])


# ─── Scoring ────────────────────────────────────────────────────────────────

func test_points() -> void:
	check_eq(Rules.points_for(true, 15.0), 250, "full time left")
	check_eq(Rules.points_for(true, 7.2), 180, "partial seconds round up")
	check_eq(Rules.points_for(true, 0.0), 100, "answered at the buzzer")
	check_eq(Rules.points_for(true, -0.4), 100, "negative time is clamped")
	check_eq(Rules.points_for(true, 99.0), 250, "time over the limit is clamped")
	check_eq(Rules.points_for(false, 12.0), 0, "wrong answer")


func test_max_score() -> void:
	check_eq(Rules.max_score(10), 2500, "max score for a round")


func test_result_titles() -> void:
	check_eq(Rules.result_title(10, 10), "Genius!", "10/10")
	check_eq(Rules.result_title(9, 10), "Genius!", "9/10")
	check_eq(Rules.result_title(6, 10), "Great job!", "6/10")
	check_eq(Rules.result_title(3, 10), "Not bad!", "3/10")
	check_eq(Rules.result_title(2, 10), "Keep practising!", "2/10")
	check_eq(Rules.result_title(0, 0), "Keep practising!", "empty round does not divide by zero")


# ─── Rounds and shuffling ───────────────────────────────────────────────────

func test_round_has_ten_unique_questions() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var round := Rules.pick_round(Questions.ALL, rng)
	check_eq(round.size(), Rules.QUESTIONS_PER_ROUND, "round size")
	var texts := {}
	for q in round:
		texts[q["q"]] = true
	check_eq(texts.size(), round.size(), "no repeats within a round")


func test_small_bank_gives_short_round() -> void:
	var round := Rules.pick_round(Questions.ALL.slice(0, 3))
	check_eq(round.size(), 3, "bank smaller than a round")


func test_pick_round_does_not_change_the_bank() -> void:
	var first = Questions.ALL[0]["q"]
	Rules.pick_round(Questions.ALL)
	check_eq(Questions.ALL[0]["q"], first, "bank order untouched")


func test_shuffle_keeps_the_right_answer() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var positions := {}
	for q in Questions.ALL:
		for i in 5:
			var s := Rules.shuffle_options(q, rng)
			check_eq(s["options"][s["correct"]], q["options"][q["answer"]], "correct option tracked: " + q["q"])
			check_eq(s["options"].size(), 4, "still four options")
			positions[s["correct"]] = true
	check_eq(positions.size(), 4, "the right answer lands in every position")


func test_seeded_shuffle_is_repeatable() -> void:
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 99
	b.seed = 99
	check_eq(Rules.pick_round(Questions.ALL, a), Rules.pick_round(Questions.ALL, b), "same seed, same round")


# ─── Question bank ──────────────────────────────────────────────────────────

func test_question_bank_is_valid() -> void:
	check(Questions.ALL.size() >= Rules.QUESTIONS_PER_ROUND, "bank has at least one full round")
	var seen := {}
	for q in Questions.ALL:
		var problems := Rules.validate_question(q)
		check(problems.is_empty(), "%s: %s" % [q.get("q", "?"), ", ".join(problems)])
		check(not seen.has(q["q"]), "duplicate question: " + q["q"])
		seen[q["q"]] = true


func test_validator_catches_mistakes() -> void:
	var good := {"category": "Math", "q": "2 + 2?", "options": ["3", "4", "5", "6"], "answer": 1}
	check(Rules.validate_question(good).is_empty(), "valid question passes")
	var bad_answer := good.duplicate(true)
	bad_answer["answer"] = 4
	check(not Rules.validate_question(bad_answer).is_empty(), "answer out of range")
	var dup := good.duplicate(true)
	dup["options"] = ["4", "4", "5", "6"]
	check(not Rules.validate_question(dup).is_empty(), "duplicate options")
	var three := good.duplicate(true)
	three["options"] = ["3", "4", "5"]
	check(not Rules.validate_question(three).is_empty(), "three options")
	check(not Rules.validate_question({"q": "?"}).is_empty(), "missing keys")
	check(not Rules.validate_question("text").is_empty(), "not a dictionary")


# ─── Smoke test ─────────────────────────────────────────────────────────────

func test_main_scene_loads() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null and scene.can_instantiate(), "main scene loads")
	var script: GDScript = load("res://scripts/main.gd")
	check(script != null and script.can_instantiate(), "game script compiles")
