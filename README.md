# Quiz Quest

[![tests](https://github.com/razwanabdullah/quiz-quest/actions/workflows/tests.yml/badge.svg)](https://github.com/razwanabdullah/quiz-quest/actions/workflows/tests.yml)
![Godot 4.4](https://img.shields.io/badge/Godot-4.4-478cbf)

A fast, colourful trivia game for Android, built with Godot 4 and GDScript.

**Live demo:** [play the web demo in your browser](https://razwanabdullah.github.io/quiz-quest/) (an HTML/JS version of the same rules and questions).

![Quiz Quest screens](docs/screens.jpg)

## How it plays

- 10 random questions per round from a bank of 32 across science, geography, history, arts, maths and sports
- 15 seconds per question, shown on a countdown bar
- 100 points per correct answer, plus 10 bonus points for every second left
- Answer options are shuffled every time, so you can't just memorise positions
- Best score is saved on the device
- The Android back button returns to the menu

## Run it

1. Install [Godot 4](https://godotengine.org/download) (standard version, 4.4 or newer).
2. Open Godot → **Import** → select this folder's `project.godot`.
3. Press **F5** to play.

## Web demo

`web/index.html` is a single page that plays the same rounds in a browser. It loads the questions
from `scripts/questions.gd`, so new questions show up in the demo too. The `pages` workflow
deploys it on every push to `main`. To try it locally:

```
cp scripts/questions.gd web/ && python3 -m http.server -d web
```

## Add your own questions

Edit `scripts/questions.gd`. Each line is one question:

```gdscript
{"category": "Science", "q": "Your question?", "options": ["A", "B", "C", "D"], "answer": 0},
```

`answer` is the position of the correct option, counting from 0. Run the tests afterwards: they
catch a wrong answer index, a missing option or a duplicate question.

## Project structure

```
project.godot        Project settings (portrait 720×1280, mobile renderer)
main.tscn            Main scene
scripts/main.gd      Game flow and UI (built in code)
scripts/rules.gd     Game rules as pure functions: scoring, rounds, shuffling, validation
scripts/questions.gd Question bank
tests/run_tests.gd   Headless test runner
web/index.html       Browser demo, deployed to GitHub Pages (reads scripts/questions.gd)
```

## Tests

The rules live in `scripts/rules.gd`, apart from the UI, so they can be tested headless with no
add-ons. GitHub Actions runs them with Godot 4.4.1 on every push.

```
godot --headless --path . -s tests/run_tests.gd
```

The tests cover scoring (speed bonus, rounding, clamping), result titles, round picking (no
repeats, seeded and repeatable), option shuffling (the right answer is tracked wherever it lands),
and they validate every question in the bank: four distinct options, an answer index in range, and
no duplicate questions. A smoke test checks that the main scene and game script load.

## Roadmap

- [ ] Sound effects and button animations
- [ ] Category picker
- [ ] Bigger question bank, loaded from a file
- [ ] Android export and Google Play release

## Devlog

**13 Dec 2026:** Playable first version: menu, 10-question rounds, timer, speed bonus, results screen and saved best score.

## Licence

MIT. See [LICENSE](LICENSE).

## Author

**Razwan Abdullah** · [GitHub](https://github.com/razwanabdullah) · [LinkedIn](https://www.linkedin.com/in/razwan-abdullah/)
