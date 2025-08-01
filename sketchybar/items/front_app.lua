local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

local front_app = SketchyBar.add("item", "front_app", {
	display = "active",
	position = "center",
	label = {
		font = {
			style = settings.font.style_map["Black"],
			size = 12.0,
		},
		padding_right = 12,
		y_offset = 1,
	},
	icon = {
		font = "sketchybar-app-font:Regular:16.0",
		padding_left = 12,
	},
	background = {
		color = colors.bg1,
		border_width = 2,
		height = 28,
		border_color = colors.red,
	},
	updates = true,
})

front_app:subscribe("front_app_switched", function(env)
	local app = env.INFO
	local lookup = app_icons[app]
	local icon = ((lookup == nil) and app_icons["Default"] or lookup)
	front_app:set({
		label = { string = env.INFO },
		icon = icon,
	})
end)

front_app:subscribe("mouse.clicked", function()
	SketchyBar.trigger("swap_menus_and_spaces")
end)
