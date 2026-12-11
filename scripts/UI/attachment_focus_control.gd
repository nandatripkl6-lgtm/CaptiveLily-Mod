extends GridContainer

const COLUMNS: = 3

func _ready() -> void :
	var buttons: Array[Button] = []
	for child in get_children():
		var btn = child.button
		buttons.append(btn)

	for i in buttons.size():
		var row: = i / COLUMNS
		var col: = i % COLUMNS
		var btn: = buttons[i]


		if col > 0:
			var left_btn: = buttons[i - 1]
			btn.focus_neighbor_left = btn.get_path_to(left_btn)


		if col < COLUMNS - 1 and i + 1 < buttons.size():
			var right_btn: = buttons[i + 1]
			btn.focus_neighbor_right = btn.get_path_to(right_btn)


		if row > 0:
			var top_btn: = buttons[i - COLUMNS]
			btn.focus_neighbor_top = btn.get_path_to(top_btn)


		if i + COLUMNS < buttons.size():
			var bottom_btn: = buttons[i + COLUMNS]
			btn.focus_neighbor_bottom = btn.get_path_to(bottom_btn)
