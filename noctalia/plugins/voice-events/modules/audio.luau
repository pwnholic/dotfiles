--!strict
local sys = require("./system")
local serde = require("@lune/serde")
local volumes: { [string]: number } = {}
for percent, names in
	{
		[100] = { "idle-warning", "battery-low", "battery-critical", "battery-full" },
		[75] = { "mic-active", "camera-active", "screen-capture" },
		[50] = {
			"charger-connected",
			"charger-at-limit",
			"charger-disconnected",
			"wifi-connected",
			"wifi-disconnected",
			"internet-lost",
			"internet-restored",
			"download-complete",
			"build-complete",
		},
	}
do
	for _, name in names do
		volumes[name] = percent
	end
end

type Snapshot = { muted: boolean, levels: { string } }
local function snapshot(name: string): Snapshot?
	if name:match("^bluez") then
		return nil
	end
	local sinks = serde.decode("json", sys.run({ "pactl", "--format=json", "list", "sinks" }))
	for _, sink in sinks do
		if sink.name ~= name or type(sink.mute) ~= "boolean" then
			continue
		end
		for _, port in sink.ports or {} do
			if port.type == "Speaker" and port.name and port.name == sink.active_port then
				-- pactl prints channels in device order; JSON maps do not preserve it.
				local raw = sys.run({ "env", "LC_ALL=C", "pactl", "get-sink-volume", name })
				local levels = {}
				for value in raw:gmatch(":%s*(%d+)%s*/") do
					table.insert(levels, value)
				end
				if #levels > 0 then
					return { muted = sink.mute, levels = levels }
				end
			end
		end
	end
	return nil
end

local function restore(name: string, saved: Snapshot, target: string)
	if saved.muted then
		sys.optional({ "pactl", "set-sink-mute", name, "1" })
	end
	local raw = sys.optional({ "env", "LC_ALL=C", "pactl", "get-sink-volume", name })
	if raw then
		for value in raw:gmatch(":%s*(%d+)%s*/") do
			if value ~= target then
				return
			end -- manual adjustment wins
		end
	end
	sys.run({ "pactl", "set-sink-volume", name, table.unpack(saved.levels) })
end

return function(clip: string)
	local percent = assert(volumes[clip], "Unknown clip")
	if clip == "idle-warning" then
		sys.optional({
			"notify-send",
			"-a",
			"IdleWarning",
			"-u",
			"critical",
			"-e",
			"-t",
			"15000",
			"Komputer akan mati otomatis dalam 5 menit",
			"Gerakkan mouse atau tekan tombol untuk membatalkan.",
		})
	end
	local name = sys.optional({ "pactl", "get-default-sink" })
	local file = sys.root .. "audio/" .. clip .. ".wav"
	local player = { "pw-play", "--media-role", "Notification" }
	if not name then
		table.insert(player, file)
		sys.run(player, 8)
		return
	end
	table.insert(player, "--target")
	table.insert(player, name)
	table.insert(player, file)
	local ok, saved = pcall(snapshot, name)
	if not ok or not saved then
		sys.run(player, 8)
		return
	end
	local target = tostring(65536 * percent / 100)
	local played, failure = pcall(function()
		sys.run({ "pactl", "set-sink-volume", name, target })
		if saved.muted then
			sys.run({ "pactl", "set-sink-mute", name, "0" })
		end
		sys.run(player, 8)
	end)
	restore(name, saved, target)
	if not played then
		error(failure)
	end
end
