SDEV 148 | Final Project 

# Game Design Documentation - Current Implementation

[Link to GitHub](https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026)


**Engine / language:** Godot 4 / GDScript  
**Primary platform:** Windows PC (planned target)

## Working title

**Cozy Advent Calendar, 2026**

## Concept statement

A cozy, interactive Christmas advent calendar lets the player open one numbered door for each available day in December. Each opened door reveals a festive daily activity or surprise message, supported by playful animations, synthesized chime sounds, and locally saved progress.

## Player experience and game POV

The player experiences the game from a fixed, front-facing 2D interface. The calendar is the main screen: a heading communicates the Christmas countdown, and a grid of 25 numbered buttons represents the days from December 1 through December 25. The player chooses an available door with the mouse. A locked door gives tactile feedback but cannot be opened; an available door pops, displays its daily surprise in a dialog, and changes to an opened visual state. The intended feelings are anticipation, curiosity, comfort, and holiday cheer. The experience is deliberately simple and low-pressure, with no player character, movement, combat, or fail state.

## Genre(s)

**Casual interactive experience / cozy seasonal game.** The focus is on date-based discovery and small festive rewards rather than challenge, competition, or complex progression.

## Visual / audio style

The current interface uses four rounded, flat button styles to communicate door state:

- **Locked:** dark charcoal background, darker border, and muted blue-gray text.
- **Available but unopened:** deep red background with a gold border and white text.
- **Today's door:** green background with a thicker gold border and white text.
- **Opened:** deep navy background with a slate border and gold text; a star marks the opened state.

Button labels show the day number and, depending on state, a lock, gift, or star symbol. The title displays a Christmas countdown during December 1–25, shows “Merry Christmas!” on December 25, and otherwise displays “Christmas Advent Calendar.”

Audio is generated in GDScript at runtime rather than loaded from external sound files. Three short WAV chimes are synthesized from sine-wave tones: a bright ascending sequence for the first opening, a shorter higher-pitched sequence for reopening, and a low two-note sound for locked doors. The script also uses short tween animations: an available door scales up and settles back, while a locked door shakes side to side. The current script does not implement hover effects, ambient music, falling snow, particle effects, paper textures, or a physical door-opening animation.

## Platform(s) and primary technology

The project is implemented in Godot using GDScript and the Control-based UI system. The supplied script extends `Control` and expects the following scene nodes:

- `VBoxContainer/DayGrid` - a `GridContainer` that receives the 25 day buttons at runtime.
- `VBoxContainer/TitleLabel` - a `Label` for the countdown or calendar title.
- `VBoxContainer/SurprisePopup` - an `AcceptDialog` that displays the selected day's message.
- `AudioStreamPlayer` - plays the generated sound effects.
- A `timer` node/reference - used to call `_check_date` periodically (see implementation note below).

The day buttons are created dynamically in `_ready()`; they are not pre-authored reusable door scenes. The script uses Godot's `Time`, `ConfigFile`, `AudioStreamWAV`, `StyleBoxFlat`, and `Tween` APIs.

## Interactivity

The player uses the mouse to select a numbered button in the calendar grid.

1. The player views the title and the 25 numbered doors.
2. The player clicks a door.
3. If the door is locked, the game plays the low locked-door sound, shakes the button, and stops. No surprise is shown and no progress is saved.
4. If the door is unlocked, the button performs a brief scale-pop animation.
5. An `AcceptDialog` appears with a countdown line and the selected day's surprise message.
6. On the first opening, the game plays the opening chime, records the day as opened, saves progress, and changes the button to its star-marked opened style.
7. On later clicks of that already-opened door, the game plays the shorter reopening chime and displays the same message again.

## Internal structure

### Scene dependencies

| Node / reference | Expected type | Responsibility |
|---|---|---|
| `$VBoxContainer/DayGrid` | `GridContainer` | Parent for the dynamically created day buttons. |
| `$VBoxContainer/TitleLabel` | `Label` | Displays the calendar title or countdown. |
| `$VBoxContainer/SurprisePopup` | `AcceptDialog` | Displays countdown text and the daily surprise. |
| `$AudioStreamPlayer` | `AudioStreamPlayer` | Plays opening, reopening, and locked-door sounds. |
| `timer` | Expected timer reference | Calls `_check_date` through its `timeout` signal. It must be declared and present/assigned in the scene for the supplied code to compile and run. |

### Data and state

| Variable / constant | Purpose |
|---|---|
| `SAVE_PATH` | Uses `user://advent_save.cfg` as the local save file. |
| `day_buttons` | Stores the 25 `Button` instances created at runtime. |
| `opened_days` | Dictionary keyed by day number; tracks which doors have been opened. |
| `last_checked_day` | Avoids repeating the date refresh when the day number has not changed. |
| `style_locked`, `style_unopened`, `style_today`, `style_opened` | `StyleBoxFlat` resources used for the four button states. |
| `sfx_open`, `sfx_reopen`, `sfx_locked` | Runtime-generated `AudioStream` values for the three interaction sounds. |
| `surprises` | Array of 25 strings, one daily activity/message for each calendar day. |

### Main functions and behavior

- `_ready()` creates the button styles and sounds, loads saved progress, creates 25 buttons, connects each button to `_on_day_pressed(day_number)`, connects the timer timeout to `_check_date()`, and performs an initial date check.
- `_create_door_styles()` and `_make_box()` create the four rounded button styles.
- `_apply_button_theme()` applies normal, hover, and pressed style overrides and text colors. The hover override is a slightly lightened version when hover is allowed; this is visual button-state styling, not a dedicated hover gameplay effect.
- `_build_festive_sounds()` and `_generate_chime()` synthesize short 16-bit, 22,050 Hz WAV audio streams from sine waves.
- `_play_sfx()` assigns a generated stream to the audio player and plays it.
- `_check_date()` reads the system month and day, updates the title, and refreshes each button's label and style according to unlock and opened status.
- `_animate_unlock_pop()` scales an unlocked button up and back down using a tween.
- `_animate_locked_shake()` briefly rotates a locked button left and right using a tween.
- `_on_day_pressed()` checks whether the selected day is unlocked, plays the appropriate animation and sound, displays the message, and updates/saves first-time openings.
- `_save_progress()` stores the current year and the keys of `opened_days` in a `ConfigFile`.
- `_load_progress()` restores opened days only when the saved year matches the current system year.

### Save behavior

Progress is saved locally to `user://advent_save.cfg`. The save data contains the current year and the list of opened day numbers. When the game starts, saved openings are restored only if the stored year matches the current year; otherwise, the in-memory opened-day dictionary remains empty. Reopening a door does not create a new save entry.

## Core loops

**Primary interaction loop:** inspect the calendar → choose a door → receive locked feedback or open an available door → read the surprise message → return to the calendar → choose another available door. The short animation and distinct sound for each outcome make the simple click interaction feel responsive.

**Daily progression loop:** return on a later December date → newly eligible doors become available → open their surprises → save progress → gradually complete the 25-day calendar. Year-specific saving preserves the current year's discoveries while allowing a fresh calendar in a later year.

## Implementation notes and known limitations

- **Unlock rule:** The current rule unlocks days only during December. It does not treat dates after December 25 as unlocked, and it does not provide a test/demo override.
- **Scope alignment:** The design documentation now describes the implemented 25-day calendar rather than the earlier proposed image/mini-game system.
- **Visual/audio scope:** The script includes button styling, two tween animations, and three generated sound effects. Other previously proposed atmospheric effects and hover sounds are not present in this script.

