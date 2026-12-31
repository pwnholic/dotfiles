--!strict
local process = require("@lune/process")
local fs = require("@lune/fs")
local home = assert(process.env.HOME)
local M = {
	root = home .. "/.config/noctalia/plugins/voice-events/",
	runtime = assert(process.env.XDG_RUNTIME_DIR) .. "/noctalia-",
	state = (process.env.XDG_STATE_HOME or home .. "/.local/state") .. "/noctalia/",
}

function M.run(args: { string }, seconds: number?): string
	local result = process.exec("timeout", { "-k", "1", tostring(seconds or 3), table.unpack(args) })
	if not result.ok then
		error(args[1] .. " failed: " .. tostring(result.code))
	end
	return (result.stdout:gsub("%s+$", ""))
end

function M.optional(args: { string }): string?
	local ok, output = pcall(M.run, args)
	if ok then
		return output
	end
	warn(output)
	return nil
end

function M.remove(path: string)
	if fs.isFile(path) then
		fs.removeFile(path)
	end
end

-- flock owns the lock for the child lifetime, including exceptional exits.
function M.locked(kind: string, args: { string }): boolean
	local result = process.exec("flock", {
		"-w",
		"12",
		M.runtime .. kind .. ".lock",
		"lune",
		"run",
		M.root .. "action.luau",
		kind,
		table.unpack(args),
	})
	if not result.ok then
		warn(kind .. " failed: " .. result.stderr)
	end
	return result.ok
end
return M
