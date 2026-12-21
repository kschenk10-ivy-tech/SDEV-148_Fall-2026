SDEV 148 | Final Project 

## Play the Game

👉 **[Download for Windows (v2.0.0)](https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026/releases/download/godot/countdown-to-christmas.exe)**

<p align="center">
    <img width="auto" height="300" src="https://media.githubusercontent.com/media/kschenk10-ivy-tech/SDEV-148_Fall-2026/main/screenshots/Capture.PNG">
  <img width="auto" height="300" src="https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026/blob/main/screenshots/countdown-to-christmas-screenshot-01.PNG?raw=true">
</p>

### How to Run
1. Download and extract the `.zip` file.
2. Double-click `MyGame.exe` to play.
*(Note: If Windows SmartScreen appears, click **More info** -> **Run anyway**.)*
# Project Documentation

**Document status:** Last updated on December 20th, 2026.  
**Engine / language:** Godot 4 / GDScript  
**Primary platform:** Windows PC

> *A cozy, interactive Christmas advent calendar lets the player open one numbered door for each available day in December. Each opened door
> reveals a festive daily activity or surprise message, supported by
> playful animations, synthesized chime sounds, and locally saved
> progress.*

<p align="center">
  <img width="auto" height="400" src="https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026/blob/main/screenshots/finalCapture.PNG?raw=true">
</p>
<!--
<p align="center">
<img src="https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026/blob/main/Screenshots/working-version-01.png?raw=true" width="auto" height="400" border="0" alt="The game's user interface displays the Christmas countdown above the 25-day calendar, with snowfall visible throughout the background."/>
</p>
<br>
-->

The user interface is designed to remain simple and accessible, allowing players to immediately understand which calendar days are available. The snowfall effect adds movement and atmosphere while maintaining the calendar as the primary visual focus.


## Player Experience & Game POV

*The intention is for the player to feel curiosity, comfort, and holiday cheer, so the gameplay is deliberately simple and low-pressure, with no player character, movement, combat, or fail state.*

The player experiences the game from a fixed, front-facing 2D interface. The calendar is the main screen: the heading displays the Christmas countdown, and a grid of 25 numbered buttons represents the days from December 1 through December 25. The player chooses an available door with the mouse. A locked door gives tactile feedback but cannot be opened; an available door pops, displays its daily surprise in a dialog, and changes to an opened visual state.


## Interactivity

The player uses the mouse to select a numbered button in the calendar grid.

1. The player views the title and the 25 numbered doors.
2. The player clicks a door.
3. If the door is locked, the game plays the low locked-door sound, shakes the button, and stops. No surprise is shown and no progress is saved.
4. If the door is unlocked, the button performs a brief scale-pop animation.
5. An `AcceptDialog` appears with a countdown line and the selected day's surprise message.
6. On the first opening, the game plays the opening chime, records the day as opened, saves progress, and changes the button to its star-marked opened style.
7. On later clicks of that already-opened door, the game plays the shorter reopening chime and displays the same message again.


## Core loops

**Primary interaction loop:** inspect the calendar → choose a door → receive locked feedback or open an available door → read the surprise message → return to the calendar → choose another available door. The short animation and distinct sound for each outcome make the simple click interaction feel responsive.

**Daily progression loop:** return on a later December date → newly eligible doors become available → open their surprises → save progress → gradually complete the 25-day calendar. Year-specific saving preserves the current year's discoveries while allowing a fresh calendar in a later year.


## Internal Structure

This project is implemented in Godot using GDScript and the Control-based UI system. The script: `main.gd` extends `Control` and expects the following scene nodes:

- `VBoxContainer/DayGrid` — a `GridContainer` that receives the 25 day buttons at runtime.
- `VBoxContainer/TitleLabel` — a `Label` for the countdown or calendar title.
- `VBoxContainer/SurprisePopup` — an `AcceptDialog` that displays the selected day's message.
- `AudioStreamPlayer` — plays the generated sound effects.
- A `timer` node/reference — used to call `_check_date` periodically (see implementation note below).

The day buttons are created dynamically in `_ready()`; they are not pre-authored reusable door scenes. The script uses Godot's `Time`, `ConfigFile`, `AudioStreamWAV`, `StyleBoxFlat`, and `Tween` APIs.

Audio is generated in GDScript at runtime rather than loaded from external sound files. Three short WAV chimes are synthesized from sine-wave tones: a bright ascending sequence for the first opening, a shorter higher-pitched sequence for reopening, and a low two-note sound for locked doors. The script also uses short tween animations: an available door scales up and settles back, while a locked door shakes side to side. 


| **Code** | **Location** |
|---|---|
| **Folder** | `scripts` |
| **File** | `main.gd` |

The `main.gd` script is responsible for:

- Accessing the calendar grid and countdown heading.
- Retrieving the computer's current system date.
- Calculating the number of days remaining until Christmas.
- Generating all 25 calendar buttons dynamically.
- Determining which calendar days are unlocked.
- Disabling buttons for future dates.
- Connecting unlocked buttons to their corresponding click events.
- Displaying the appropriate holiday surprise message.
- Updating the button's appearance after it has been opened.


The current iteration does not implement a hover interaction or a separate close-and-return flow beyond the standard dismissal behavior of `AcceptDialog`. It also does not reveal an image, launch a mini-game, or animate a physical flap as the original proposale had planned. These are all features planned for the second version.


## Main Scene Structure
The main scene uses a `Control` node as its root.

The children of the `Main` node are organized in the following order:

1. `ColorRect` - Provides the midnight-blue background.
2. `CPUParticles2D` - Generates the continuously falling snow.
3. `VBoxContainer` - Organizes the countdown heading and calendar grid.
4. `SurprisePopup` - Displays the holiday surprise messages when a calendar day is selected.
The `SurprisePopup` node is hidden by default in the scene tree and becomes visible when a calendar button is selected.

The `VBoxContainer` contains the following interface elements:

- `TitleLabel` - Displays the Christmas countdown or Christmas greeting.
- `DayGrid` - A `GridContainer` that holds the 25 dynamically generated calendar buttons.

The snowfall particle system is positioned behind the calendar interface so that the snow remains visible without obstructing the interactive elements.



## Environmental Snow Particle System

An additional atmospheric feature was implemented in Version 1.0.0: a continuously animated falling snow effect.

A `CPUParticles2D` node was added to the main scene to generate falling snowflakes behind the calendar interface.

The particle system uses a 2D physics-based effect to simulate gentle snowfall throughout the application.

### Particle Configuration
The particle system operates continuously while the application is running, providing a subtle winter atmosphere without interfering with the calendar buttons or their functionality.


#### Physics and Particle Settings

| **Property** | **Configuration** |
|---|---|
| **Node** | `CPUParticles2D` |
| **Effect** | Continuous falling snow |
| **Positioning** | Behind the calendar grid |
| **Particle Appearance** | Varied small and large snowflakes |
| **Animation** | Continuous downward movement |

**Gravity: `X = 0`, `Y = 45`**
   *To create a gentle downward falling motion without horizontal gravitational movement.*

**Initial Velocity: `Min = 10`, `Max = 30`**
   *The randomized initial velocity produces variation in the movement of individual snowflakes.*

**Scale Amount: `Min = 2.0`, `Max = 5.0`**
   *The randomized particle scale creates a mixture of smaller and larger snowflakes, adding visual depth to the snowfall.*


| **Property** | **Value** |
|---|---:|
| Gravity X | 0 |
| Gravity Y | 45 |
| Initial Velocity Min | 10 |
| Initial Velocity Max | 30 |
| Scale Amount Min | 2.0 |
| Scale Amount Max | 5.0 |


### Surprise Message System

The script contains an array of 25 predefined holiday messages.

When an unlocked calendar button is pressed, the script retrieves the corresponding message and displays it using the `AcceptDialog` popup.


### Date-Based Unlocking

The application retrieves the current date using Godot's `Time.get_datetime_dict_from_system()` function.

The calendar checks whether the current month is December and whether the current day is greater than or equal to the selected calendar day.

This allows calendar doors to unlock automatically as December progresses.

A demonstration/testing option is also included in the script through two commented-out date override variables. These can be temporarily enabled to simulate a specific December date during development.


## Scene dependencies

| Node / reference | Expected type | Responsibility |
|---|---|---|
| `$VBoxContainer/DayGrid` | `GridContainer` | Parent for the dynamically created day buttons. |
| `$VBoxContainer/TitleLabel` | `Label` | Displays the calendar title or countdown. |
| `$VBoxContainer/SurprisePopup` | `AcceptDialog` | Displays countdown text and the daily surprise. |
| `$AudioStreamPlayer` | `AudioStreamPlayer` | Plays opening, reopening, and locked-door sounds. |
| `timer` | Expected timer reference | Calls `_check_date` through its `timeout` signal. It must be declared and present/assigned in the scene for the supplied code to compile and run. |

## Data and state

| Variable / constant | Purpose |
|---|---|
| `SAVE_PATH` | Uses `user://advent_save.cfg` as the local save file. |
| `day_buttons` | Stores the 25 `Button` instances created at runtime. |
| `opened_days` | Dictionary keyed by day number; tracks which doors have been opened. |
| `last_checked_day` | Avoids repeating the date refresh when the day number has not changed. |
| `style_locked`, `style_unopened`, `style_today`, `style_opened` | `StyleBoxFlat` resources used for the four button states. |
| `sfx_open`, `sfx_reopen`, `sfx_locked` | Runtime-generated `AudioStream` values for the three interaction sounds. |
| `surprises` | Array of 25 strings, one daily activity/message for each calendar day. |


### Visual Presentation

The current application interface features:

- A decorative Christmas countdown heading.
- A dark midnight-blue background.
- A five-column, five-row calendar layout.
- Numbered calendar buttons.
- Visual indicators for locked and opened days.
- Continuously falling snow behind the calendar.
- A festive, high-contrast visual design.


## Original Project Vision
The long-term vision is to create a cozy, interactive Christmas Advent calendar that recreates the anticipation and nostalgia of opening a traditional Advent calendar. The original project concept and development pitch remain part of the documentation.


Future development possibilities include:

- Individual illustrated holiday rewards.
- Animated calendar door-opening effects.
- More detailed visual feedback when hovering over calendar buttons.
- Holiday sound effects and ambient winter audio.
- A persistent save system for opened calendar days.
- Expanded visual presentation of discovered surprises.
- Additional festive particle and lighting effects.

The original project pitch, player experience, genre, game world fiction, objectives, progression, interactivity, internal structure, and core gameplay loops remain the foundation of the project's design.



## Version History

| **Version** | **Development Updates** |
|---|---|
| **1.0.0** | Implemented the functional 25-day Advent calendar, dynamic Christmas countdown, date-based unlocking, holiday surprise popup system, opened-day indicators, midnight-blue background, and continuously animated `CPUParticles2D` snowfall effect. |

The Version 1.0.0 implementation establishes the functional foundation of the game.

Some features described in the original proposal [Link to M05: Writing Assignment - Project Pitch](https://github.com/kschenk10-ivy-tech/SDEV-148_Fall-2026/blob/f7faf72b880a12401630b297fddf620396468e1713d5c5ac21adc176716170df/M05-Writing-Assignment-Project-Pitch/SDEV-148-M05-Assignment-Project%20Pitch.pdf) are not yet part of the current implementation.



## Resources, Research, and Notes

- [Official Godot Engine documentation (4.3 branch, deprecated)](https://docs.godotengine.org/en/4.3/)
- [Download Godot 4.3 (stable)](https://godotengine.org/download/archive/4.3-stable/)
- *(Link to Issues I've had while making the project and the solutions that worked for me)*
