--!strict
local fs = require("@lune/fs")
local task = require("@lune/task")
local sys = require("./system")
local prefix = sys.runtime .. "idle-brightness."
local panel = "/sys/class/backlight/intel_backlight/"

local function adjust(id: string, dim: boolean, current: number, maximum: number, set: (number) -> ())
	local path = prefix .. id
	if dim then
		local target = math.floor(maximum / 5)
		if target < 1 or current <= target or current > maximum then
			return
		end
		fs.writeFile(path, `{current} {target}\n`)
		local ok, err = pcall(set, target)
		if not ok then
			sys.remove(path)
			error(err)
		end
	elseif fs.isFile(path) then
		local saved, target = fs.readFile(path):match("^(%d+) (%d+)%s*$")
		local value = tonumber(saved)
		if current == tonumber(target) and value and value > 0 and value <= maximum then
			set(value)
		end
		sys.remove(path)
	end
end

local function builtin(dim: boolean)
	if not fs.isFile(panel .. "brightness") then
		return
	end
	local current = assert(tonumber(fs.readFile(panel .. "brightness")))
	local maximum = assert(tonumber(fs.readFile(panel .. "max_brightness")))
	adjust("panel", dim, current, maximum, function(value)
		sys.run({
			"busctl",
			"--system",
			"call",
			"org.freedesktop.login1",
			"/org/freedesktop/login1/session/auto",
			"org.freedesktop.login1.Session",
			"SetBrightness",
			"ssu",
			"backlight",
			"intel_backlight",
			tostring(value),
		})
	end)
end

local function external(dim: boolean)
	if not dim and not fs.isFile(prefix .. "DP-1") then
		return
	end
	for _, name in fs.readDir("/sys/class/drm") do
		if not name:match("^card%d+%-DP%-1$") then
			continue
		end
		local path = "/sys/class/drm/" .. name
		if not fs.readFile(path .. "/status"):match("^connected") then
			continue
		end
		local bus = sys.run({ "readlink", "-f", path .. "/ddc" }):match("i2c%-(%d+)$")
		if not bus then
			continue
		end
		local query = { "ddcutil", "--bus", bus, "--terse", "getvcp", "10" }
		local ok, result = pcall(sys.run, query)
		if not ok then
			if dim then
				error(result)
			end
			task.wait(1) -- Allow DP-1 to wake after DPMS off.
			result = sys.run(query)
		end
		local current, maximum = result:match("^VCP%s+10%s+C%s+(%d+)%s+(%d+)$")
		adjust("DP-1", dim, assert(tonumber(current)), assert(tonumber(maximum)), function(value)
			sys.run({ "ddcutil", "--bus", bus, "--terse", "setvcp", "10", tostring(value) })
		end)
		break
	end
end

return function(mode: string)
	assert(mode == "dim" or mode == "restore")
	local ok, err = pcall(builtin, mode == "dim")
	external(mode == "dim")
	if not ok then
		error(err)
	end
end
