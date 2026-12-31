#!/usr/bin/lune run
--!strict
local process = require("@lune/process")
local fs = require("@lune/fs")
local sys = require("../modules/system")
local function uptime(): number
	return assert(tonumber(fs.readFile("/proc/uptime"):match("^[%d.]+")))
end
local args = table.clone(process.args)
local command = table.remove(args, 1)
if not command then
	warn("Usage: notify-build COMMAND [ARGS...]")
	process.exit(2)
end
local start = uptime()
local result = process.exec("env", { "--", command, table.unpack(args) }, { stdio = "forward" })
if not result.ok then
	process.exit(result.code)
end
if uptime() - start >= 60 then
	sys.locked("warning", { "build-complete" })
end
