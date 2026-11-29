# Kids Games

A collection of small 2D games in one Godot 4.7 project. The first screen is a
game picker; every game shares the same controls, pause screen and win screen.
Runs on desktop and in the browser, with keyboard or gamepad.

## Run it

Open the folder in Godot and press F5, or:

```
godot --path .
```

## Controls

| | Keyboard | Gamepad |
|---|---|---|
| Move | WASD / arrows | D-pad / left stick |
| Jump | Space, W, Up | A or B |
| Action (spray water in Secret Bobo) | X, Shift | X or Y |
| Pause | Esc, P | Start |
| Menus | arrows + Enter | D-pad / stick + A or B |

A/B and X/Y are doubled up because Xbox and Nintendo pads swap them; the extra
buttons are added in `launcher/games.gd`.

These are the input actions `move_left`, `move_right`, `move_up`, `move_down`,
`jump`, `action` and `pause` (Project Settings > Input Map).

## Add a game

1. Make a folder under `games/`, for example `games/my_game/`.
2. Put the game's scene in it as `main.tscn`.
3. Add a `game.tres` beside it: in Godot, New Resource > `GameInfo`, then set
   the title, blurb, card colour and order.

That's it: the picker finds every folder in `games/` that has a `game.tres`.

From the game's scripts:

```gdscript
Games.win("You did it!")   # win screen: Play again / Pick another game
Games.lose("Oh no!")       # same, with Try again
Games.restart()            # start this game again
Games.menu()               # back to the picker
```

Pause (Start / Esc) works in every game without any code.

## Shared pieces

In `shared/`, for building levels in the editor without art:

- `Block` (`block.gd`): a solid rectangle. Add a StaticBody2D, attach the
  script, set size and colour.
- `Pickup` (`pickup.gd`): a coin or star on an Area2D that emits `collected`.
- `PlatformerPlayer` (`platformer_player.gd`): run-and-jump player on a
  CharacterBody2D, with forgiving jumps and a respawn when it falls.
- `MorphSprite` (`morph_sprite.gd` + `morph.gdshader`): makes one still
  picture move: legs swing, bodies ripple, wings flap, the whole thing
  squashes and stretches.

The two samples show both styles: `games/star_hopper` (side-on platformer) and
`games/carrot_patch` (top-down, timed).

## Secret Bobo

`games/secret_bobo`: the unicorn sprays water (X) at bad guys that come one at
a time; the winged cat tags along.

- The level is one picture (`art/level.jpg`). What you can stand on are the
  `Block` nodes under `Platforms` in `main.tscn`, traced over the picture.
  They show as faint red and yellow boxes in the editor and are hidden in the
  game; yellow ones can be jumped up through.
- Bad guys and their speed, health and movement are the `KINDS` table in
  `enemy.gd`; the order they arrive in is `BAD_GUYS` in `secret_bobo.gd`.
- New art: `python tools/cut_sprites.py <folder of source images>` removes the
  flat grey background, drops loose bits, and writes the pictures to `art/`.
  Add new source images to the list at the top of that script.

## Web build

```
./export_web.sh           # builds build/web
./export_web.sh --serve   # ...and serves it on http://localhost:8790
```

Every push to `main` runs the test, builds the web version and publishes it to
https://adamribaudo.github.io/kids-games/ (`.github/workflows/pages.yml`).

`build/web` is a static site, so it can be hosted anywhere else too. The build has threads off, so
it needs no special server headers. Browsers only report a gamepad after its
first button press.

## Test

```
godot --headless --path . --import
godot --headless --fixed-fps 60 --path . -s tests/smoke.gd
```

Plays every game with pretend input and checks it can be won.
