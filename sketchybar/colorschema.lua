local colors = require("colors")

local pallete = {
	purple = 0xFFA000B0,
	red = 0xfffc5d7c,
}

return {
	bar_background = 0xf02c2e34 & 0x00FFFFFF,
	background = 0xFFEAEAEA & 0xAAFFFFFF,
	white = colors.white,
	foreground = 0xff363944,
	accent = pallete.red,
}
