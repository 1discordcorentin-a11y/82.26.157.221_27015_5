-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_store.lua


















local P = MRP_Perf

local PREFIX = "mrp_perf."

function P.Load(name, default)
	local raw = cookie.GetString(PREFIX .. name, "")

	if raw == "" then return default end

	local ok, tbl = pcall(util.JSONToTable, raw)

	return (ok and istable(tbl)) and tbl or default
end

function P.Save(name, tbl)
	cookie.Set(PREFIX .. name, util.TableToJSON(tbl or {}))
end

 
 
 
P.Choice = P.Choice or P.Load("choice", { preset = "auto", values = {} })
P.Choice.values = P.Choice.values or {}

