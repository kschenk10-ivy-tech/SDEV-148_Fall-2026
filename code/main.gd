extends Control

@onready var day_grid: GridContainer = $VBoxContainer/DayGrid
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var surprise_popup: AcceptDialog =  $VBoxContainer/SurprisePopup
@onready var sfx_player: AudioStreamPlayer = $AudioStreamPlayer

const SAVE_PATH := "user://advent_save.cfg"

var day_buttons: Array[Button] = []
var opened_days: Dictionary = {}
var last_checked_day: int = -1

var style_locked: StyleBoxFlat
var style_unopened: StyleBoxFlat
var style_today: StyleBoxFlat
var style_opened: StyleBoxFlat

var sfx_open: AudioStream
var sfx_reopen: AudioStream
var sfx_locked: AudioStream

var surprises: Array[String] = [
	"Day 1: Hot cocoa with extra marshmallows!",
	"Day 2: Watch a classic holiday movie.",
	"Day 3: Bake gingerbread cookies.",
	"Day 4: Listen to your favorite winter playlist.",
	"Day 5: Wear your coziest fuzzy socks.",
	"Day 6: Make paper snowflakes.",
	"Day 7: Drink warm apple cider.",
	"Day 8: Read a winter story.",
	"Day 9: Drive around to see holiday lights.",
	"Day 10: Write a card to a friend.",
	"Day 11: Eat a candy cane.",
	"Day 12: Halfway there! Treat yourself to dessert.",
	"Day 13: Build a blanket fort.",
	"Day 14: Try a new festive tea or coffee.",
	"Day 15: Hang a favorite ornament.",
	"Day 16: Donate a toy or canned food.",
	"Day 17: Have a board game night.",
	"Day 18: Make popcorn garland.",
	"Day 19: Stargaze on a clear winter night.",
	"Day 20: Wrap a present with fancy ribbon.",
	"Day 21: Call a family member to catch up.",
	"Day 22: Enjoy a peppermint treat.",
	"Day 23: Prepare snacks for tomorrow.",
	"Day 24: Christmas Eve! Set out cookies and milk.",
	"Day 25: Merry Christmas!"
]

func _ready() -> void:
	_create_door_styles()
	_build_festive_sounds()
	_load_progress()
	
	for day_number in range(1, 26):
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 24)
		btn.pressed.connect(_on_day_pressed.bind(day_number))
		
		day_grid.add_child(btn)
		day_buttons.append(btn)
	

func _build_festive_sounds() -> void:
	sfx_open = _generate_chime([523.25, 659.25, 783.99, 1046.50], 0.11, 0.35)
	sfx_reopen = _generate_chime([783.99, 1046.50], 0.08, 0.2)
	sfx_locked = _generate_chime([160.0, 120.0], 0.06, 0.15)

func _generate_chime(notes: Array, note_step: float, release: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var total_duration := (notes.size() * note_step) + release
	var total_samples := int(total_duration * sample_rate)
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	
	for i in range(total_samples):
		var t := float(i) / sample_rate
		var wave := 0.0
		for n in range(notes.size()):
			var note_start := n * note_step
			if t >= note_start:
				var local_t := t - note_start
				var env := exp(-local_t * (5.0 / release))
				wave += (sin(TAU * notes[n] * local_t) * 0.7 + sin(TAU * notes[n] * 2.0 * local_t) * 0.2) * env
		
		var sample_val := int(clamp(wave * 0.35, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample_val)
	
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.data = data
	return wav

func _play_sfx(stream: AudioStream) -> void:
	if sfx_player and stream:
		sfx_player.stream = stream
		sfx_player.play()

func _create_door_styles() -> void:
	style_locked = _make_box(Color("#252a34"), Color("#1b1f26"), 2, 10)
	style_unopened = _make_box(Color("#b8293d"), Color("#e6b85c"), 2, 10)
	style_today = _make_box(Color("#1e7a46"), Color("#ffd166"), 5, 10)
	style_opened = _make_box(Color("#16213e"), Color("#4a5568"), 2, 10)


func _make_box(bg_color: Color, border_color: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg_color
	box.border_color = border_color
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	return box

func _apply_button_theme(btn: Button, style: StyleBoxFlat, text_color: Color, allow_hover: bool = true) -> void:
	btn.add_theme_stylebox_override("normal", style)
	
	var hover_style := style.duplicate() as StyleBoxFlat
	if allow_hover:
		hover_style.bg_color = style.bg_color.lightened(0.12)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("pressed", hover_style)
	
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)

func _check_date() -> void:
	var current_date: Dictionary = Time.get_datetime_dict_from_system()
	var current_month: int = current_date["month"]
	var current_day: int = current_date["day"]
	
	if current_day == last_checked_day:
		return
	last_checked_day = current_day
	
	if current_month == 12 and current_day <= 25:
		var days_left: int = 25 - current_day
		title_label.text = "Merry Christmas!" if days_left == 0 else "%d Days Until Christmas!" % days_left
	else:
		title_label.text = "Christmas Advent Calendar"
	
	for i in range(25):
		var day_number: int = i + 1
		var btn: Button = day_buttons[i]
		var is_unlocked: bool = (current_month == 12 and current_day >= day_number)
		
		if not is_unlocked:
			btn.text = "%d\n🔒" % day_number
			_apply_button_theme(btn, style_locked, Color("#718096"), false)
		elif opened_days.has(day_number):
			btn.text = "%d\n⭐" % day_number
			_apply_button_theme(btn, style_opened, Color("#ffd166"))
		elif current_day == day_number:
			btn.text = "%d\n🎁" % day_number
			_apply_button_theme(btn, style_today, Color("#ffffff"))
		else:
			btn.text = str(day_number)
			_apply_button_theme(btn, style_unopened, Color("#ffffff"))

func _animate_unlock_pop(btn: Button) -> void:
	# Center the pivot so the door scales outward evenly
	btn.pivot_offset = btn.size / 2.0
	var tween := create_tween()
	tween.tween_property(btn, "scale", Vector2(1.12, 1.12), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _animate_locked_shake(btn: Button) -> void:
	btn.pivot_offset = btn.size / 2.0
	var tween := create_tween()
	tween.tween_property(btn, "rotation_degrees", -6.0, 0.05)
	tween.tween_property(btn, "rotation_degrees", 6.0, 0.05)
	tween.tween_property(btn, "rotation_degrees", -4.0, 0.05)
	tween.tween_property(btn, "rotation_degrees", 0.0, 0.05)

func _on_day_pressed(day_number: int) -> void:
	var btn: Button = day_buttons[day_number - 1]
	var current_date: Dictionary = Time.get_datetime_dict_from_system()
	var current_month: int = current_date["month"]
	var current_day: int = current_date["day"]
	var is_unlocked: bool = (current_month == 12 and current_day >= day_number)
	
	# Locked door: rattle and play wooden knock
	if not is_unlocked:
		_play_sfx(sfx_locked)
		_animate_locked_shake(btn)
		return
	
	# Unlocked door: scale pop!
	_animate_unlock_pop(btn)
	
	var countdown_text: String = ""
	if current_month == 12 and current_day < 25:
		var sleeps_left: int = 25 - current_day
		countdown_text = "Only 1 more sleep until Christmas!" if sleeps_left == 1 else "Only %d more sleeps until Christmas!" % sleeps_left
	elif current_month == 12 and current_day == 25:
		countdown_text = "Christmas is here!"
	else:
		countdown_text = "Happy Holidays!"

	var daily_message: String = surprises[day_number - 1]
	surprise_popup.dialog_text = "%s\n\n%s" % [countdown_text, daily_message]
	surprise_popup.popup_centered()
	
	if not opened_days.has(day_number):
		_play_sfx(sfx_open)
		opened_days[day_number] = true
		_save_progress()
	else:
		_play_sfx(sfx_reopen)
		
	btn.text = "%d\n⭐" % day_number
	_apply_button_theme(btn, style_opened, Color("#ffd166"))

func _save_progress() -> void:
	var config := ConfigFile.new()
	var current_year: int = Time.get_datetime_dict_from_system()["year"]
	config.set_value("progress", "year", current_year)
	config.set_value("progress", "opened_days", opened_days.keys())
	config.save(SAVE_PATH)

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
		
	var current_year: int = Time.get_datetime_dict_from_system()["year"]
	var saved_year: int = config.get_value("progress", "year", -1)
	
	if saved_year == current_year:
		var saved_list: Array = config.get_value("progress", "opened_days", [])
		for day in saved_list:
			opened_days[int(day)] = true


func _on_sfx_player_finished() -> void:
	pass # Replace with function body.
