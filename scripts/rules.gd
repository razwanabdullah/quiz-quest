extends RefCounted
## Game rules as pure functions, kept apart from the UI so they can be unit tested
## headless (see tests/run_tests.gd).

const QUESTIONS_PER_ROUND := 10
const TIME_PER_QUESTION := 15.0
const POINTS_CORRECT := 100
const POINTS_PER_SECOND_LEFT := 10
const OPTIONS_PER_QUESTION := 4


## Points for one answer: 100 for a correct answer plus 10 for every second left
## (rounded up). Wrong answers and timeouts score 0.
static func points_for(is_correct: bool, time_left: float) -> int:
	if not is_correct:
		return 0
	var seconds_left := int(ceil(clampf(time_left, 0.0, TIME_PER_QUESTION)))
	return POINTS_CORRECT + seconds_left * POINTS_PER_SECOND_LEFT


## Highest possible score for a round of `count` questions.
static func max_score(count: int) -> int:
	return count * points_for(true, TIME_PER_QUESTION)


## Pick a round: a shuffled copy of the bank, at most QUESTIONS_PER_ROUND long.
static func pick_round(bank: Array, rng: RandomNumberGenerator = null) -> Array:
	var pool := bank.duplicate(true)
	_shuffle(pool, rng)
	return pool.slice(0, mini(QUESTIONS_PER_ROUND, pool.size()))


## Shuffle a question's options. Returns {"options": [...], "correct": index}
## so the UI knows where the right answer ended up.
static func shuffle_options(question: Dictionary, rng: RandomNumberGenerator = null) -> Dictionary:
	var order := range(question["options"].size())
	_shuffle(order, rng)
	var options := []
	for i in order:
		options.append(question["options"][i])
	return {"options": options, "correct": order.find(int(question["answer"]))}


## Title on the results screen.
static func result_title(correct: int, total: int) -> String:
	var ratio := float(correct) / float(total) if total > 0 else 0.0
	if ratio >= 0.9:
		return "Genius!"
	if ratio >= 0.6:
		return "Great job!"
	if ratio >= 0.3:
		return "Not bad!"
	return "Keep practising!"


## Problems with one question, as a list of messages (empty when it is valid).
static func validate_question(q) -> Array:
	var problems := []
	if typeof(q) != TYPE_DICTIONARY:
		return ["not a dictionary"]
	for key in ["category", "q", "options", "answer"]:
		if not q.has(key):
			problems.append("missing '%s'" % key)
	if not problems.is_empty():
		return problems
	if str(q["q"]).strip_edges() == "":
		problems.append("empty question text")
	if typeof(q["options"]) != TYPE_ARRAY or q["options"].size() != OPTIONS_PER_QUESTION:
		problems.append("needs exactly %d options" % OPTIONS_PER_QUESTION)
	else:
		var seen := {}
		for o in q["options"]:
			var key := str(o).strip_edges().to_lower()
			if key == "":
				problems.append("empty option")
			elif seen.has(key):
				problems.append("duplicate option '%s'" % o)
			seen[key] = true
	if typeof(q["answer"]) != TYPE_INT or q["answer"] < 0 or q["answer"] >= OPTIONS_PER_QUESTION:
		problems.append("answer must be 0-%d" % (OPTIONS_PER_QUESTION - 1))
	return problems


static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	if rng == null:
		arr.shuffle()
		return
	# Fisher-Yates with a seeded generator, so tests are repeatable.
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
