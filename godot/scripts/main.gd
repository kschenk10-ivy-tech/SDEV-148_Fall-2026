extends Control

@onready var day_grid: GridContainer = $VBoxContainer/DayGrid
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var surprise_popup: AcceptDialog = $SurprisePopup

# Add 25 messages or treats here (Index 0 = Day 1, Index 24 = Day 25)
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
	# Get the current system date dictionary (year, month, day, etc.)
	var current_date: Dictionary = Time.get_datetime_dict_from_system()
	var current_month: int = current_date["month"]
	var current_day: int = current_date["day"]
	
	# Optional: Uncomment the two lines below to test any date in December!
	# current_month = 12
	# current_day = 16
	
	# Update the countdown header
	if current_month == 12 and current_day <= 25:
		var days_left: int = 25 - current_day
		if days_left == 0:
			title_label.text = "Merry Christmas!"
		else:
			title_label.text = "%d Days Until Christmas!" % days_left
	else:
		title_label.text = "Christmas Advent Calendar"

	# Create 25 buttons dynamically
	for day_number in range(1, 26):
		var btn := Button.new()
		btn.text = str(day_number)
		
		# Make each button expand to fill its grid cell evenly
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 24)
		
		# Unlock if it is December and the day has arrived
		var is_unlocked: bool = (current_month == 12 and current_day >= day_number)
		
		if not is_unlocked:
			btn.disabled = true
			btn.text = str(day_number) + "\n🔒"
		else:
			# Connect the button click to our reveal function
			btn.pressed.connect(_on_day_pressed.bind(day_number, btn))
			
		day_grid.add_child(btn)

func _on_day_pressed(day_number: int, btn: Button) -> void:
	# Show the surprise message in the popup
	surprise_popup.dialog_text = surprises[day_number - 1]
	surprise_popup.popup_centered()
	
	# Mark the door as opened
	btn.text = str(day_number) + "\n⭐"
