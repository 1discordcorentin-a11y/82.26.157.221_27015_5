-- oink.industries
-- lua source: addons/mrp_stats/lua/autorun/mrp_stats.lua
AddCSLuaFile()





























MRP_Stats = MRP_Stats or {}
MRP_Stats.Version = "1.0.0"

local SHARED = { "sh_config.lua" }
local SERVER_FILES = { "sv_store.lua", "sv_modules.lua", "sv_report.lua", "sv_site.lua" }
local CLIENT_FILES = { "cl_charts.lua", "cl_stats.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_stats/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_stats/" .. f) end
end

if not MRP then
	MsgN("[mrp_stats] mrp_core absent : statistiques désactivées")
	return
end

for _, f in ipairs(SHARED) do include("mrp_stats/" .. f) end
for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do include("mrp_stats/" .. f) end

if SERVER then
	print(("[mrp_stats] statistiques chargées (v%s)"):format(MRP_Stats.Version))
end

