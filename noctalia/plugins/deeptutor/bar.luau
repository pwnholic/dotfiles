local shared = require("./shared.luau")
local state = noctalia.state.get("status") or { phase = "Checking" }

function update()
	barWidget.setGlyph("book")
	barWidget.setGlyphColor(shared.colors[state.phase])
	barWidget.setTooltip({
		{ key = "DeepTutor", value = state.phase },
		{ key = "Uptime", value = shared.uptime(state) },
	})
	noctalia.setUpdateInterval(state.since and 1000 or 60000)
end

function onClick()
	noctalia.togglePanel("personal/deeptutor:panel")
end

function onRightClick()
	shared.request("toggle")
end

function onMiddleClick()
	shared.openWeb()
end

noctalia.state.watch("status", function(value)
	state = value
	update()
end)
update()
