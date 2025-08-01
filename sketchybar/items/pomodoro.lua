local settings = require("settings")
local schema = require("colorschema")

History_file = os.getenv("HOME") .. "/.config/pomodoro/.history"
local notification_sound = "Submarine"

local statuses = {
	stand_by = {
		icon = "💤",
		label = "Stop",
		text = "Waiting...",
		on_end_text = " ",
		status = "STAND_BY",
		counter_time = 0,
	},
	pause = {
		icon = "⏸️",
		label = "Pause",
		text = " relaxing...",
		on_end_text = "Let`s continue!",
		status = "PAUSE",
		counter_time = 5,
	},
	long_pause = {
		icon = "☕",
		label = "Long break",
		text = " chill out...",
		on_end_text = "It`s time for work!",
		status = "LONG_PAUSE",
		counter_time = 20,
	},
	work = {
		icon = "👨‍💻",
		label = "Work",
		text = " working...",
		on_end_text = "Let`s take a break",
		status = "WORK",
		counter_time = 25,
	},
}

local function send_notification(text, subtitle)
	local command = "osascript -e 'display notification "
	command = command .. '"' .. text .. '" '
	command = command .. 'with title "Pomodoro" '
	command = command .. 'subtitle "' .. subtitle .. '" '
	command = command .. 'sound name "' .. notification_sound .. '"'
	command = command .. "'"
	os.execute(command)
end

local function get_counter_time_by_status_name(status_name)
	for _, info in pairs(statuses) do
		if info.status == status_name then
			return info.counter_time
		end
	end
	return nil
end

local function read_last_status()
	local file = io.open(History_file, "r")
	if not file then
		return nil
	end
	local last_line
	for line in file:lines() do
		last_line = line
	end
	file:close()
	return last_line
end

local function read_last_time()
	local last_line = read_last_status()
	if last_line then
		local time_str = string.match(last_line, "^(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d)")
		return time_str
	end
	return nil
end

local function get_current_status()
	local last_line = read_last_status()
	if not last_line then
		return statuses.stand_by.status
	end

	local timestamp, status_name, counter =
		string.match(last_line, "^(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d) (%S+) (%d+)$")
	if not timestamp or not status_name or not counter then
		return statuses.stand_by.status
	end

	local year, month, day, hour, min, sec = string.match(timestamp, "(%d+)%-(%d+)%-(%d+) (%d+):(%d+):(%d+)")
	local time_table = {
		year = tonumber(year),
		month = tonumber(month),
		day = tonumber(day),
		hour = tonumber(hour),
		min = tonumber(min),
		sec = tonumber(sec),
	}
	local start_time = os.time(time_table)
	local now = os.time()
	local elapsed = now - start_time
	local duration = tonumber(counter) * 60

	if elapsed < duration then
		return status_name
	else
		return statuses.stand_by.status
	end
end

local function get_last_n_statuses(n)
	local file = io.open(History_file, "r")
	if not file then
		print("Error: Cannot open history file for reading.")
		return {}
	end

	local last_statuses = {}
	local line_count = 0

	for line in file:lines() do
		line_count = line_count + 1
		-- Store the last 'n' lines
		if line_count <= n then
			table.insert(last_statuses, 1, line) -- Insert at the beginning (reverse order)
		else
			table.remove(last_statuses, 1) -- Remove the oldest entry if we exceed 'n'
			table.insert(last_statuses, line)
		end
	end
	file:close()

	return last_statuses
end

local function get_next_status_based_on_history()
	local expected_sequence = {
		statuses.work.status,
		statuses.pause.status,
		statuses.work.status,
		statuses.pause.status,
		statuses.work.status,
		statuses.pause.status,
		statuses.work.status,
		statuses.pause.status,
	}

	local last_statuses = get_last_n_statuses(8)
	if #last_statuses < 8 then
		return statuses.pause.status -- не полный цикл
	end

	for i = 1, 8 do
		if last_statuses[i] ~= expected_sequence[i] then
			return statuses.pause.status -- нарушен шаблон
		end
	end

	return statuses.long_pause.status -- цикл завершён
end
local function get_next_status()
	local currentStatus = get_current_status()
	local work_status = statuses.work.status
	if currentStatus ~= work_status then
		return work_status
	else
		return get_next_status_based_on_history()
	end
end

local function get_remaining_time(currentStatus)
	if currentStatus == statuses.stand_by.status then
		return 0
	end

	local last_time_str = read_last_time()
	if not last_time_str then
		return 0
	end

	local year, month, day, hour, min, sec = string.match(last_time_str, "(%d+)%-(%d+)%-(%d+) (%d+):(%d+):(%d+)")
	local start_time = os.time({
		year = tonumber(year),
		month = tonumber(month),
		day = tonumber(day),
		hour = tonumber(hour),
		min = tonumber(min),
		sec = tonumber(sec),
	})

	local now = os.time()
	local elapsed = now - start_time
	local counter = get_counter_time_by_status_name(currentStatus)
	local remaining = math.max((counter * 60) - elapsed, 0)
	return remaining
end

local function get_string_time_remaining(remaining_time)
	local seconds = remaining_time % 60
	local minutes = math.floor(remaining_time / 60)
	local hours = math.floor(remaining_time / 3600)

	local time_str = string.format("%02d", seconds)
	time_str = string.format("%02d", minutes) .. ":" .. time_str
	if hours ~= 0 then
		time_str = string.format("%02d", hours) .. "" .. time_str
	end
	return time_str
end

function WriteStatusToFile(status)
	local file = io.open(History_file, "a")
	if not file then
		print("Error: Cannot open history file for writing.")
		return
	end
	local counter_time = get_counter_time_by_status_name(status)
	local time = os.date("%Y-%m-%d %H:%M:%S")
	file:write(time .. " " .. status .. " " .. counter_time .. "\n")
	file:close()
end

local function get_status_by_code(status)
	local result = nil
	for _, currentStatus in pairs(statuses) do
		if currentStatus.status == status then
			result = currentStatus
		end
	end
	return result
end

local function check_and_advance_status_if_needed()
	local last_status_line = read_last_status()
	if not last_status_line then
		return -- ничего не делать, если нет истории
	end

	local _, _, time_str, current_status = string.find(last_status_line, "^(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d) (%S+)")
	if not time_str or not current_status then
		return
	end

	local start_time = os.time({
		year = tonumber(string.sub(time_str, 1, 4)),
		month = tonumber(string.sub(time_str, 6, 7)),
		day = tonumber(string.sub(time_str, 9, 10)),
		hour = tonumber(string.sub(time_str, 12, 13)),
		min = tonumber(string.sub(time_str, 15, 16)),
		sec = tonumber(string.sub(time_str, 18, 19)),
	})

	local now = os.time()
	local elapsed_minutes = (now - start_time) / 60

	local expected_duration = get_counter_time_by_status_name(current_status)

	if expected_duration and elapsed_minutes >= expected_duration then
		local next_status
		if current_status == statuses.work.status then
			next_status = get_next_status_based_on_history()
		elseif current_status == statuses.pause.status or current_status == statuses.long_pause.status then
			next_status = statuses.work.status
		else
			next_status = statuses.stand_by.status
		end

		WriteStatusToFile(next_status)

		-- 🔔 Уведомление
		local next_status_label = ""
		for _, info in pairs(statuses) do
			if info.status == next_status then
				next_status_label = info.text
				break
			end
		end

		send_notification("Time for " .. next_status:gsub("_", " "):lower(), next_status_label)
	end
end

function UpdatingGroup(group)
	check_and_advance_status_if_needed()
	local currentStatus = get_current_status()
	local status_data = get_status_by_code(currentStatus)
	if status_data == nil then
		return
	end
	local remaining_time = get_remaining_time(currentStatus)
	local string_time = get_string_time_remaining(remaining_time)
	local update_freq = 0
	local label = status_data.text
	if currentStatus ~= statuses.stand_by.status then
		update_freq = 1
		label = string_time .. label
	end
	group:set({
		update_freq = update_freq,
		icon = status_data.icon,
		label = label,
	})
end

local function handle_click_on_popup(popup, status, group)
	popup:subscribe("mouse.clicked", function()
		WriteStatusToFile(status)
		UpdatingGroup(group)
	end)
end

SketchyBar.add("item", { position = "right", width = settings.group_paddings })

local pomodoro_group = SketchyBar.add("item", "pomodoro", {
	position = "center",
	update_freq = 30,
	icon = {
		color = schema.white,
		string = statuses.stand_by.icon,
		padding_left = 12,
		y_offset = 2,
	},
	label = {
		color = schema.white,
		padding_right = 12,
		align = "center",
		font = {
			style = settings.font.style_map["Black"],
			size = 12.0,
		},
		y_offset = 1,
	},
	popup = {
		align = "center",
		horizontal = true,
	},
	background = { color = schema.foreground },
})

local work_popup = SketchyBar.add("item", "pomodoro_work_popup", {
	position = "popup." .. pomodoro_group.name,
	icon = { string = statuses.work.icon },
	label = {
		string = statuses.work.label,
		font = { size = 10 },
		color = schema.white,
	},
})

local pause_popup = SketchyBar.add("item", "pomodoro_pause_popup", {
	position = "popup." .. pomodoro_group.name,
	icon = { string = statuses.pause.icon },
	label = { string = statuses.pause.label, font = { size = 10 }, color = schema.white },
})

local long_pause_popup = SketchyBar.add("item", "pomodoro_long_pause_popup", {
	position = "popup." .. pomodoro_group.name,
	icon = { string = statuses.long_pause.icon },
	label = {
		string = statuses.long_pause.label,
		font = { size = 10 },
		color = schema.white,
	},
})

local stand_by_popup = SketchyBar.add("item", "pomodoro_stand_by_popup", {
	position = "popup." .. pomodoro_group.name,
	icon = { string = statuses.stand_by.icon },
	label = {
		string = statuses.stand_by.label,
		font = { size = 10 },
		color = schema.white,
	},
})

handle_click_on_popup(work_popup, statuses.work.status, pomodoro_group)
handle_click_on_popup(pause_popup, statuses.pause.status, pomodoro_group)
handle_click_on_popup(long_pause_popup, statuses.long_pause.status, pomodoro_group)
handle_click_on_popup(stand_by_popup, statuses.stand_by.status, pomodoro_group)

pomodoro_group:subscribe("mouse.clicked", function()
	pomodoro_group:set({ popup = { drawing = "toggle" } })
end)

pomodoro_group:subscribe("mouse.exited.global", function()
	pomodoro_group:set({ popup = { drawing = false } })
end)

pomodoro_group:subscribe({ "forced", "routine", "system_woke" }, function()
	UpdatingGroup(pomodoro_group)
end)
