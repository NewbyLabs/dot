History_file = os.getenv("HOME") .. "/.config/pomodoro/.history"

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
		if line_count <= n then
			-- Extract the status (the second part of the line after the timestamp)
			local _, _, status = string.find(line, "^%d+-%d+-%d+ %d+:%d+:%d+ (%S+)")
			if status then
				table.insert(last_statuses, 1, status) -- Insert at the beginning (reverse order)
			end
		else
			-- Remove the oldest entry if we exceed 'n'
			table.remove(last_statuses, 1)
			-- Extract the status (the second part of the line after the timestamp)
			local _, _, status = string.find(line, "^%d+-%d+-%d+ %d+:%d+:%d+ (%S+)")
			if status then
				table.insert(last_statuses, status)
			end
		end
	end
	file:close()

	return last_statuses
end

local last_statuses = get_last_n_statuses(7)

for i = 1, #last_statuses do
	print(last_statuses[i]) -- Print the extracted status only
end
