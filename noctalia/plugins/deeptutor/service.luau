local shared = require("./shared.luau")
local unit = "noctalia-deeptutor.service"
local home = noctalia.getenv("DEEPTUTOR_HOME") or noctalia.expandPath("~/.local/share/deeptutor")
local executable = noctalia.expandPath("~/.local/bin/deeptutor")
local state = { phase = "Checking" }
local busy = false
local pending
local frontend, backend
local pollMs = { Stopped = 30000, Starting = 1000, Stopping = 1000, Restarting = 1000 }
local startupGrace = 120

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
	noctalia.setUpdateInterval(pollMs[phase] or 5000)
end

local function validPort(port)
	return type(port) == "number" and port % 1 == 0 and port >= 1 and port <= 65535
end

local function readPorts()
	local data = noctalia.readFile(home .. "/data/user/settings/system.json")
	local config = data and noctalia.json.decode(data)
	if type(config) ~= "table" then
		frontend, backend = nil, nil
		return data and "Invalid system.json" or "Cannot read system.json"
	end
	local web, api = config.frontend_port, config.backend_port
	if not validPort(web) or not validPort(api) or web == api then
		frontend, backend = nil, nil
		return "Check system.json ports"
	end
	frontend, backend = web, api
	return nil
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

local function fail(message, since)
	publish("Error", message, since)
	finish()
end

local function run(args, timeout, callback, since)
	local function complete(result)
		if result.timedOut then
			return fail(args[1] .. " timed out", since)
		end
		if result.stdoutTruncated then
			return fail(args[1] .. " output incomplete", since)
		end
		callback(result)
	end
	if not noctalia.runAsync(args, complete, timeout) then
		fail("Cannot launch " .. args[1], since)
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
			"%{http_code}:%{exitcode} ",
			"-o",
			"/dev/null",
			shared.url(frontend),
			"-o",
			"/dev/null",
			shared.url(backend) .. "health/ready",
		},
		3000,
		function(result)
			-- Headers alone can report HTTP 200 even if the transfer timed out.
			local web, webExit, api, apiExit = result.stdout:match("^(%d%d%d):(%d+) (%d%d%d):(%d+)%s*$")
			local webReady = webExit == "0" and web >= "200" and web < "400"
			local apiReady = result.exitCode == 0 and apiExit == "0" and api == "200"
			if webReady and apiReady then
				publish("Running", nil, since, true, true)
			elseif state.phase == "Running" or state.phase == "Error" or os.clock() - since > startupGrace then
				publish("Error", "Endpoint unavailable", since, webReady, apiReady)
			else
				publish("Starting", nil, since, webReady, apiReady)
			end
			finish()
		end,
		since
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
				local timestamp = tonumber(props.ActiveEnterTimestampMonotonic)
				if not timestamp or timestamp <= 0 then
					return fail("No startup time")
				end
				local since = timestamp / 1000000
				-- Keep Stop available even if the config is damaged while running.
				local problem = readPorts()
				if problem then
					return fail(problem, since)
				end
				return probe(since)
			elseif props.ActiveState == "failed" then
				return fail("Launch failed - see logs")
			elseif props.ActiveState == "deactivating" then
				publish("Stopping")
			elseif props.ActiveState == "activating" then
				publish("Starting")
			elseif state.phase == "Starting" or state.phase == "Restarting" then
				return fail("Launch failed - see logs")
			elseif props.ActiveState == "inactive" then
				local problem = readPorts()
				if problem then
					return fail(problem)
				end
				publish("Stopped")
			else
				return fail("Unexpected service state")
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
	inspect()
end

local function completed(result)
	if result.exitCode ~= 0 then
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
	-- Resolve a queued toggle against what was visible when the user clicked.
	if action == "toggle" then
		action = state.since and "stop" or "start"
	end
	if busy then
		pending = action
		return
	end
	local running = state.since ~= nil
	if (action == "start" and running) or (action ~= "start" and not running) then
		return
	end
	busy = true
	if action == "start" then
		local problem = readPorts()
		if problem then
			return fail(problem)
		end
		publish("Starting")
		start()
	else
		if action == "restart" then
			local problem = readPorts()
			if problem then
				return fail(problem, state.since)
			end
		end
		publish(action == "restart" and "Restarting" or "Stopping")
		run({ "systemctl", "--user", action, unit }, 35000, completed)
	end
end

noctalia.state.watch("request", function(request)
	if type(request) == "table" then
		onIpc(request.action)
	end
end)
update()
