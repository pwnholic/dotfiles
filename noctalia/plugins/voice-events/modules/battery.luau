--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local sys = require("./system")
local bat = "/sys/class/power_supply/BAT0/"
local low = sys.state .. "battery-low-fired"
local critical = sys.state .. "battery-critical-fired"
local charger = sys.runtime .. "charger-state"
local limit = 80

local function connection(event: string)
	if event == "init" then
		local status = fs.readFile(bat .. "status"):match("%S+")
		fs.writeFile(
			charger,
			if status == "Charging" then "charging" elseif status == "Discharging" then "discharging" else "full"
		)
		return
	end
	local previous = if fs.isFile(charger) then fs.readFile(charger) else "discharging"
	local clip = "charger-disconnected"
	if event ~= "discharging" then
		if assert(tonumber(fs.readFile(bat .. "capacity"))) >= limit then
			event = "full"
			clip = if previous == "charging" then "battery-full" else "charger-at-limit"
		elseif event == "charging" then
			clip = "charger-connected"
		else
			return
		end
	end
	if previous ~= event then
		fs.writeFile(charger, event)
		sys.locked("warning", { clip })
	end
end

local function onBattery(): boolean
	local power = sys.optional({
		"busctl",
		"--system",
		"get-property",
		"org.freedesktop.UPower",
		"/org/freedesktop/UPower",
		"org.freedesktop.UPower",
		"OnBattery",
	})
	if power == "b false" then
		return false
	end
	if power == "b true" then
		return true
	end
	local ok, status = pcall(fs.readFile, bat .. "status")
	return not ok or status:match("^Discharging") ~= nil
end

return function(event: string?)
	if event then
		connection(event)
		return
	end
	local raw = process.env.NOCTALIA_BATTERY_PERCENT or ""
	local n = tonumber(raw)
	if not n or not raw:match("^%d+$") or n > 100 or tostring(n) ~= raw then
		return
	end
	if n > 10 then
		sys.remove(critical)
	end
	if n > 20 then
		sys.remove(low)
		return
	end
	if process.env.NOCTALIA_BATTERY_STATE ~= "discharging" then
		return
	end
	if not fs.isDir(sys.state) then
		fs.writeDir(sys.state)
	end
	if n > 5 then
		if not fs.isFile(low) then
			fs.writeFile(low, "")
			sys.locked("warning", { "battery-low" })
		end
		return
	end
	if fs.isFile(critical) then
		return
	end
	fs.writeFile(low, "")
	fs.writeFile(critical, "")
	sys.locked("warning", { "battery-critical" })
	if not onBattery() then
		sys.remove(critical)
		return
	end
	sys.optional({
		"notify-send",
		"-a",
		"Battery",
		"-u",
		"critical",
		"Battery critical",
		raw .. "% - suspending to protect data.",
	})
	sys.optional({ "logger", "-t", "noctalia-hooks", "battery critical " .. raw .. "%: lock-and-suspend" })
	local ok, err = pcall(sys.run, { "noctalia", "msg", "session", "lock-and-suspend" }, 5)
	if not ok then
		sys.remove(critical)
		error(err)
	end
end
