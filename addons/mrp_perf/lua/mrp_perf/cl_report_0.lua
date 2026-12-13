-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_report.lua











local P = MRP_Perf

local TRACE = "mrp_perf_trace.txt"

function P.Trace(text)
	if text then file.Write(TRACE, text) else file.Delete(TRACE) end
end

local function send(kind, text)
	net.Start(P.Net.Report)
		MRP.Net.WriteString(kind, 8)
		MRP.Net.WriteString(text, 1500)
	net.SendToServer()
end

local pending = file.Read(TRACE, "DATA")

if pending and pending ~= "" then
	file.Delete(TRACE)

	hook.Add("InitPostEntity", "MRP_Perf.Report", function()
		timer.Simple(5, function() send("crash", pending) end)
	end)
end

local sent = {}

hook.Add("OnLuaError", "MRP_Perf.Report", function(err, realm, stack, name)
	if not isstring(err) or not err:find("mrp_perf", 1, true) or sent[err] then return end

	sent[err] = true

	local lines = { err }

	for _, f in ipairs(istable(stack) and stack or {}) do
		lines[#lines + 1] = ("  %s:%s %s"):format(f.File or "?", f.Line or "?", f.Function or "")
	end

	send("error", table.concat(lines, "\n"))
end)

