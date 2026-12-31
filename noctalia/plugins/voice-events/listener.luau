-- Noctalia owns the stream's process group and stops it on reload or disable.
local command = [[nice -n 10 "$HOME/.config/noctalia/hooks/voice-events.py" || echo listener-failed]]
local started = noctalia.runStream(command, function(line)
	if line == "listener-failed" then
		noctalia.notifyError("Voice Events", "Listener stopped. Re-enable Voice Events to restart it.")
	end
end)
if not started then
	noctalia.notifyError("Voice Events", "Could not start the notification listener.")
end
