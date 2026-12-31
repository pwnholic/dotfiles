local shared = require("./shared.luau")
local state = { phase = "Checking" }
local visible = false
local angle = 0

local function spacer()
	return ui.spacer({ flexGrow = 1 })
end

local function endpoint(icon, label, port, ready)
	return ui.row({ align = "center", gap = 10, height = 32 }, {
		ui.glyph({ name = icon, size = 18, color = "on_surface_variant" }),
		ui.label({ text = label }),
		spacer(),
		ui.label({ text = port and ":" .. port or "--" }),
		ui.glyph({
			name = ready and "circle-filled" or "circle",
			size = 11,
			color = ready and "secondary" or "on_surface_variant",
		}),
	})
end

local function buttons()
	local items = {}
	if state.phase == "Running" then
		table.insert(
			items,
			ui.button({
				text = "Open Web UI",
				glyph = "external-link",
				variant = "primary",
				height = 36,
				flexGrow = 1,
				enabled = true,
				onClick = "openWeb",
			})
		)
		table.insert(
			items,
			ui.button({
				glyph = "refresh",
				tooltip = "Restart",
				variant = "outline",
				height = 36,
				width = 44,
				onClick = "restart",
			})
		)
	else
		local failed = state.phase == "Error"
		local enabled = failed or state.phase == "Stopped"
		table.insert(
			items,
			ui.button({
				text = failed and "Retry" or enabled and "Start" or state.phase,
				glyph = failed and "refresh" or enabled and "player-play" or "loader-2",
				enabled = enabled,
				variant = "primary",
				height = 36,
				flexGrow = 1,
				onClick = "start",
			})
		)
	end
	if state.since and (state.phase == "Running" or state.phase == "Error") then
		table.insert(
			items,
			ui.button({ text = "Stop", glyph = "player-stop", variant = "destructive", height = 36, onClick = "stop" })
		)
	end
	return ui.row({ gap = 8, align = "center" }, items)
end

local function render()
	local color = shared.colors[state.phase]
	local spinning = color == "primary"
	panel.setNeedsFrameTick(spinning)
	panel.setWantsSecondTicks(state.since ~= nil)
	panel.render(ui.column({ align = "stretch", justify = "space_between", flexGrow = 1 }, {
		ui.row({ align = "center", gap = 8, height = 32 }, {
			ui.glyph({ name = "book", size = 24, color = "primary" }),
			ui.label({ text = "DeepTutor", fontSize = 18, fontWeight = "bold" }),
			spacer(),
			ui.glyph({
				name = spinning and "loader-2" or "circle-filled",
				color = color,
				size = spinning and 16 or 10,
				rotation = spinning and angle or 0,
			}),
			ui.label({ text = state.phase, color = color }),
		}),
		ui.separator({}),
		ui.column({ align = "stretch" }, {
			endpoint("device-desktop", "Frontend", state.frontend, state.webReady),
			endpoint("server", "Backend", state.backend, state.apiReady),
			ui.row({ align = "center", gap = 10, height = 32 }, {
				ui.glyph({ name = "clock", size = 18, color = "on_surface_variant" }),
				ui.label({ text = "Uptime" }),
				spacer(),
				ui.label({ text = shared.uptime(state) }),
			}),
		}),
		ui.separator({}),
		buttons(),
		ui.row({ align = "center" }, {
			ui.label({
				text = state.message or "127.0.0.1",
				fontSize = 13,
				color = state.message and "error" or "on_surface_variant",
			}),
			spacer(),
			ui.button({ glyph = "terminal", text = "Logs", controlSize = "sm", variant = "ghost", onClick = "logs" }),
		}),
	}))
end

function onOpen()
	visible = true
	state = noctalia.state.get("status") or state
	render()
	shared.request("refresh")
end

function onClose()
	visible = false
end

function update()
	if visible then
		render()
	end
end

function onFrameTick(deltaMs)
	angle = (angle + deltaMs * 0.36) % 360
	update()
end

function start()
	shared.request(state.since and "restart" or "start")
end
function stop()
	shared.request("stop")
end
function restart()
	shared.request("restart")
end
function openWeb()
	shared.openWeb()
end
function logs()
	if not noctalia.runInTerminal("journalctl --user -u noctalia-deeptutor.service -n 80 -f --no-pager") then
		noctalia.notifyError("DeepTutor", "Could not open the terminal.")
	end
end

noctalia.state.watch("status", function(value)
	state = value
	update()
end)
