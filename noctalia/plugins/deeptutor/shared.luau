local M = {}

M.colors = {
	Stopped = "on_surface_variant",
	Checking = "primary",
	Starting = "primary",
	Stopping = "primary",
	Restarting = "primary",
	Running = "secondary",
	Error = "error",
}

function M.uptime(state)
	if not state.since then
		return "--:--:--"
	end
	local seconds = math.max(0, math.floor(os.clock() - state.since))
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end

function M.request(action)
	noctalia.state.set("request", { action = action, at = os.clock() })
end

function M.url(port)
	return "http://127.0.0.1:" .. tostring(port) .. "/"
end

function M.openWeb()
	local state = noctalia.state.get("status")
	if not state or state.phase ~= "Running" then
		noctalia.notify("DeepTutor", "Web UI is not ready.")
		return
	end
	-- Keep the browser detached: a timed callback would kill its process group.
	if not noctalia.runAsync({ "xdg-open", M.url(state.frontend) }) then
		noctalia.notifyError("DeepTutor", "Could not open the browser.")
	end
end

return M
