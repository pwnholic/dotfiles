local shared = require("./shared.luau")
local unit = "noctalia-deeptutor.service"
local home = noctalia.getenv("DEEPTUTOR_HOME") or noctalia.expandPath("~/.local/share/deeptutor")
local executable = noctalia.expandPath("~/.local/bin/deeptutor")
local state = { phase = "Checking" }
local busy = false
local pending
local frontend, backend

local function publish(phase, message, since, webReady, apiReady)
	state = {
		phase = phase,
		message = message,
		since = since,
		frontend = frontend,
		backend = backend,
		webReady = webReady,
		apiReady = apiReady,
	}
	noctalia.state.set("status", state)
	noctalia.setUpdateInterval(phase == "Stopped" and 30000 or phase == "Starting" and 1000 or 5000)
end

local function readPorts()
	local data = noctalia.readFile(home .. "/data/user/settings/system.json")
	local config = data and noctalia.json.decode(data)
	if type(config) ~= "table" then
		return false
	end
	local function valid(port)
		return type(port) == "number" and port % 1 == 0 and port > 0 and port <= 65535
	end
	if not valid(config.frontend_port) or not valid(config.backend_port) then
		return false
	end
	frontend, backend = config.frontend_port, config.backend_port
	return frontend ~= backend
end

-- One operation at a time, including both probes. Keep one click arriving during a poll.
local function finish()
	busy = false
	if pending then
		local action = pending
		pending = nil
		onIpc(action)
	end
end

local function fail(message)
	publish("Error", message)
	finish()
end

local function run(args, timeout, callback)
	if not noctalia.runAsync(args, callback, timeout) then
		fail("Cannot launch " .. args[1])
	end
end

local function probe(since)
	-- Never use a proxy or follow redirects from a local service. Check endpoints independently.
	run(
		{
			"curl",
			"-q",
			"--noproxy",
			"*",
			"-s",
			"--max-time",
			"1",
			"-w",
			"%{http_code} ",
			"-o",
			"/dev/null",
			shared.url(frontend),
			"-o",
			"/dev/null",
			shared.url(backend) .. "health/ready",
		},
		3000,
		function(result)
			local web, api = result.stdout:match("^(%d%d%d) (%d%d%d)")
			local webReady = web ~= nil and web >= "200" and web < "400"
			local apiReady = api == "200"
			if webReady and apiReady then
				publish("Running", nil, since, true, true)
			elseif state.phase == "Running" or state.phase == "Error" or os.clock() - since > 120 then
				publish("Error", "Endpoint unavailable", since, webReady, apiReady)
			else
				publish("Starting", nil, since, webReady, apiReady)
			end
			finish()
		end
	)
end

local function inspect()
	run(
		{ "systemctl", "--user", "show", unit, "-p", "ActiveState,LoadState,Transient,ActiveEnterTimestampMonotonic" },
		3000,
		function(result)
			local props = {}
			for key, value in result.stdout:gmatch("(%w+)=([^\n]+)") do
				props[key] = value
			end
			if result.exitCode ~= 0 or not props.ActiveState then
				return fail("Cannot query systemd")
			end
			if props.LoadState ~= "not-found" and props.Transient ~= "yes" then
				return fail("Unit name in use")
			end
			if props.ActiveState == "active" then
				local since = tonumber(props.ActiveEnterTimestampMonotonic)
				if not since or since <= 0 then
					return fail("No startup time")
				end
				return probe(since / 1000000)
			elseif props.ActiveState == "failed" then
				return fail("Launch failed - see logs")
			elseif props.ActiveState == "deactivating" then
				publish("Stopping")
			elseif props.ActiveState == "activating" then
				publish("Starting")
			elseif state.phase == "Starting" or state.phase == "Restarting" then
				return fail("Launch failed - see logs")
			elseif state.phase ~= "Error" or state.since then
				publish("Stopped")
			end
			finish()
		end
	)
end

function update()
	if busy then
		return
	end
	busy = true
	if not readPorts() then
		return fail("Check system.json ports")
	end
	inspect()
end

local function completed(result)
	if result.exitCode ~= 0 or result.timedOut then
		return fail("Action failed - see logs")
	end
	inspect()
end

local function start()
	-- DeepTutor may try to reclaim occupied ports. Do not take over an external instance.
	run({ "ss", "-H", "-ltn", "( sport = :" .. frontend .. " or sport = :" .. backend .. " )" }, 3000, function(result)
		if result.exitCode ~= 0 then
			return fail("Cannot check ports")
		end
		if result.stdout:match("%S") then
			return fail("Port already in use")
		end
		run({
			"systemd-run",
			"--user",
			"--unit=" .. unit,
			"--service-type=exec",
			"--working-directory=" .. home,
			"--property=KillSignal=SIGINT",
			"--property=KillMode=mixed",
			"--property=TimeoutStopSec=30s",
			"--collect",
			executable,
			"start",
			"--home",
			home,
			"--no-browser",
		}, 5000, completed)
	end)
end

function onIpc(action)
	if action == "refresh" then
		return update()
	end
	if action ~= "toggle" and action ~= "start" and action ~= "stop" and action ~= "restart" then
		return
	end
	if state.phase ~= "Stopped" and state.phase ~= "Running" and state.phase ~= "Error" then
		return
	end
	if busy then
		pending = action
		return
	end
	if action == "toggle" then
		action = state.since and "stop" or "start"
	end
	if action == "start" and state.since then
		return
	end
	if action ~= "start" and not state.since then
		return
	end
	busy = true
	if action == "start" then
		if not readPorts() then
			return fail("Check system.json ports")
		end
		publish("Starting")
		start()
	else
		publish(action == "restart" and "Restarting" or "Stopping")
		run({ "systemctl", "--user", action, unit }, 35000, completed)
	end
end

noctalia.state.watch("request", function(request)
	onIpc(request.action)
end)
update()
