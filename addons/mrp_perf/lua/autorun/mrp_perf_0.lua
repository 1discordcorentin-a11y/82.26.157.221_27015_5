-- oink.industries
-- lua source: addons/mrp_perf/lua/autorun/mrp_perf.lua
AddCSLuaFile()





























MRP_Perf = MRP_Perf or {}
MRP_Perf.Version = "1.4.1"

if not MRP or not MRP.Settings then
	print("[mrp_perf] mrp_core introuvable : addon inactif")
	return
end

local SHARED_FILES = {
	"sh_config.lua",    
}

local SERVER_FILES = {
	"sv_seats.lua",     
	"sv_watch.lua",     
	"sv_status.lua",    
	"sv_profile.lua",   
	"sv_journal.lua",
	"sv_report.lua",    
}

local CLIENT_FILES = {
	"cl_store.lua",     
	"cl_report.lua",    
	"cl_options.lua",   
	"cl_players.lua",   
	"cl_apply.lua",     
	"cl_monitor.lua",   
	"cl_menu.lua",      
	"cl_entries.lua",   
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_perf/" .. f)
		include("mrp_perf/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile("mrp_perf/" .. f)
	end

	for _, f in ipairs(SERVER_FILES) do
		include("mrp_perf/" .. f)
	end

	return
end

for _, f in ipairs(SHARED_FILES) do
	include("mrp_perf/" .. f)
end

for _, f in ipairs(CLIENT_FILES) do
	include("mrp_perf/" .. f)
end

