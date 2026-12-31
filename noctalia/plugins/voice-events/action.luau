--!strict
local process = require("@lune/process")
local args = process.args
if args[1] == "warning" then
	require("./modules/audio")(args[2])
elseif args[1] == "battery" then
	require("./modules/battery")(args[2])
elseif args[1] == "brightness" then
	require("./modules/brightness")(args[2])
else
	process.exit(2)
end
