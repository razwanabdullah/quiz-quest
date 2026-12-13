# Quiz Quest

A fast, colourful trivia game for Android, built with Godot 4 and GDScript.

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

## Add your own questions

Edit `scripts/questions.gd`. Each line is one question:

```gdscript
{"category": "Science", "q": "Your question?", "options": ["A", "B", "C", "D"], "answer": 0},
```

`answer` is the position of the correct option, counting from 0.

## Project structure

```
project.godot        Project settings (portrait 720×1280, mobile renderer)
main.tscn            Main scene
scripts/main.gd      Game logic and UI (built in code)
scripts/questions.gd Question bank
```

## Roadmap

- [ ] Sound effects and button animations
- [ ] Category picker
- [ ] Bigger question bank, loaded from a file
- [ ] Android export and Google Play release

## Devlog

**13 Dec 2026:** Playable first version: menu, 10-question rounds, timer, speed bonus, results screen and saved best score.

## Author

**Razwan Abdullah** · [GitHub](https://github.com/razwanabdullah) · [LinkedIn](https://www.linkedin.com/in/razwan-abdullah/)
