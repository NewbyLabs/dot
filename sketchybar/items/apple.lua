local icons = require("icons")

SketchyBar.add("item", { width = 4 })

local apple = SketchyBar.add("item", {
	icon = {
		font = { size = 16.0 },
		string = icons.apple,
		padding_right = 8,
		padding_left = 8,
	},
	label = { drawing = false },
	y_offset = 1,
	padding_left = 1,
	padding_right = 4,
	click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})

SketchyBar.add("bracket", { apple.name }, {})

SketchyBar.add("item", { width = 8 })
