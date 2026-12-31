--!strict
-- Noctalia owns the process groups of all streams, including their pipelines.
local function stream(command: string, callback: (string) -> ())
	if not noctalia.runStream(command, callback) then
		noctalia.notifyError("Voice Events", "Could not start an event monitor.")
	end
end

local function play(clip: string)
	local runtime = assert(noctalia.getenv("XDG_RUNTIME_DIR"))
	local action = assert(noctalia.pluginDir()) .. "/action.luau"
	if
		not noctalia.runAsync({
			"flock",
			"-w",
			"12",
			runtime .. "/noctalia-warning.lock",
			"lune",
			"run",
			action,
			"warning",
			clip,
		})
	then
		noctalia.log("Could not play " .. clip)
	end
end

-- Timers exist only while a transition is pending. Repeated signals do not extend them.
local function transition(start: string, stop: string?, delay: number, reset: number, silentInitial: boolean)
	local active = false
	local initialized = not silentInitial
	local pending = false
	local generation = 0
	return function(value: boolean)
		if not initialized then
			active = value
			initialized = true
		end
		if value == active then
			generation += 1
			pending = false
		elseif not pending then
			local token = generation
			local seconds = if value then delay else reset
			pending = noctalia.runAsync({ "sleep", tostring(seconds) }, function(result)
				if token ~= generation then
					return
				end
				pending = false
				if result.exitCode ~= 0 then
					return
				end
				active = value
				local clip = if active then start else stop
				if clip then
					play(clip)
				end
			end, seconds * 1000 + 3000)
		end
	end
end

local wifi = transition("wifi-connected", "wifi-disconnected", 1, 3, true)
local offline = transition("internet-lost", "internet-restored", 30, 10, false)
local busy, dirty = false, false
local function network()
	if busy then
		dirty = true
		return
	end
	busy = true
	local function finish()
		busy = false
		if dirty then
			dirty = false
			network()
		end
	end
	local function query(args: { string }, callback: (string) -> (), done: () -> ())
		if
			not noctalia.runAsync(args, function(result)
				if result.exitCode == 0 then
					callback(result.stdout)
				end
				done()
			end, 3000)
		then
			finish()
		end
	end
	query({ "env", "LC_ALL=C", "nmcli", "-t", "-f", "TYPE,STATE", "device" }, function(text)
		wifi(("\n" .. text):find("\nwifi:connected", 1, true) ~= nil)
	end, function()
		query({ "env", "LC_ALL=C", "nmcli", "networking", "connectivity" }, function(text)
			local state = text:match("%S+")
			if state and state ~= "unknown" then
				offline(state ~= "full")
			end
		end, finish)
	end)
end
stream("exec nmcli monitor", function(_)
	network()
end)
network()

local alerts = {
	mic = transition("mic-active", nil, 0.5, 5, false),
	camera = transition("camera-active", nil, 0.5, 5, false),
	screen = transition("screen-capture", nil, 0.5, 5, false),
}
local sources: { [string]: string } = {}
local function capture(id: string, kind: string?)
	if sources[id] == kind then
		return
	end
	sources[id] = kind
	local active: { [string]: boolean } = {}
	for _, value in sources do
		active[value] = true
	end
	for key, notify in alerts do
		notify(active[key] == true)
	end
end

-- Emit one bounded JSON record per node change. Never pass metadata to a shell.
stream(
	[=[pw-dump -m -N | jq --unbuffered -c '.[] | select(.type == "PipeWire:Interface:Node" or .info == null) | [.id,.info.state,.info.props["media.class"],.info.props["media.role"],.info.props["device.api"],.info.props["node.name"]]']=],
	function(line)
		local row = noctalia.json.decode(line)
		if not row or not row[1] then
			return
		end
		local kind: string? = nil
		if row[2] == "running" then
			if row[3] == "Audio/Source" then
				kind = "mic"
			elseif row[3] == "Video/Source" or row[3] == "Stream/Output/Video" then
				local name = string.lower(row[6] or "")
				if row[4] == "Camera" or row[5] == "v4l2" or row[5] == "libcamera" then
					kind = "camera"
				elseif
					row[4] == "Screen"
					or row[4] == "ScreenCast"
					or name:find("portal")
					or name:find("screencast")
					or name:find("screen%-cast")
					or name:find("screen%-share")
				then
					kind = "screen"
				end
			end
		end
		capture(tostring(row[1]), kind)
	end
)

local cameras = noctalia.listDir("/sys/class/video4linux") or {}
for _, device in cameras do
	if
		device:match("^video%d+$")
		and tonumber(noctalia.readFile("/sys/class/video4linux/" .. device .. "/index") or "") == 0
	then
		local generation = 0
		stream("exec inotifywait -mq -e open,close --format %e /dev/" .. device, function(event)
			generation += 1
			local token = generation
			if event == "OPEN" then
				noctalia.runAsync({ "sleep", "3" }, function(result)
					if generation == token and result.exitCode == 0 then
						capture(device, "camera")
					end
				end, 5000)
			else
				capture(device, nil)
			end
		end)
	end
end

local function downloads(dir: string)
	if dir == "" or dir == noctalia.getenv("HOME") then
		return
	end
	local previous = ""
	local rename: string? = nil
	local quoted = "'" .. dir:gsub("'", "'\\''") .. "'"
	stream(
		"exec inotifywait -mq -e close_write,moved_from,moved_to,delete --format '%e %c %f' -- " .. quoted,
		function(line)
			local event, cookie, name = line:match("^(%S+) (%S+) (.+)$")
			if not name or name:find("/") or name:sub(1, 1) == "." then
				return
			end
			local temp = name:match("%.part$") or name:match("%.crdownload$") or name:match("%.download$")
			if event == "MOVED_FROM" then
				rename = if temp then cookie else nil
				return
			end
			if event == "MOVED_TO" and cookie ~= rename then
				return
			end
			if event == "DELETE" then
				if not name:match("%.aria2$") then
					return
				end
				name = name:sub(1, -7)
			elseif temp or name:match("%.tmp$") or name:match("%.aria2$") then
				return
			end
			local path = dir .. "/" .. name
			local info = noctalia.fileInfo(path)
			if not info or info.isDir or info.size < 100 * 1024 * 1024 or noctalia.fileExists(path .. ".aria2") then
				return
			end
			local key = path .. ":" .. tostring(info.mtime)
			if key ~= previous then
				previous = key
				play("download-complete")
			end
		end
	)
end
noctalia.runAsync({ "xdg-user-dir", "DOWNLOAD" }, function(result)
	if result.exitCode == 0 then
		downloads((result.stdout:gsub("\n$", "")))
	end
end)
