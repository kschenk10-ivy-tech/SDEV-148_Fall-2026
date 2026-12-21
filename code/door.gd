extends TextureButton

signal door_opened(day_number: int)

@export var day_number: int = 1
var is_unlocked: bool = false
var is_opened: bool = false

@onready var number_label: Label = $Label

func setup(day: int, unlocked: bool, opened: bool) -> void:
	day_number = day
	is_unlocked = unlocked
	is_opened = opened
	number_label.text = str(day_number)
	update_visuals()

func update_visuals() -> void:
	if is_opened:
		modulate = Color(0.5, 0.5, 0.5, 0.8) # Dimmed look for already opened doors
	elif is_unlocked:
		modulate = Color(1, 1, 1, 1) # Bright and ready to open
	else:
		modulate = Color(0.3, 0.3, 0.3, 1) # Dark/locked state

func _on_pressed() -> void:
	if not is_unlocked:
		# Optional: Play a "locked" rattle sound or shake animation here
		return
		
	is_opened = true
	update_visuals()
	door_opened.emit(day_number)
