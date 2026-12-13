-- oink.industries
-- lua source: addons/mrp_scoreboard/lua/autorun/mrp_scoreboard.lua
AddCSLuaFile()



























MRP_Scoreboard = MRP_Scoreboard or {}
MRP_Scoreboard.Version = "1.6.1"

local SHARED = {
	"sh_config.lua",     
}

local CLIENT_FILES = {
	"cl_row.lua",          
	"cl_scoreboard.lua",   
}

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_scoreboard/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_scoreboard/" .. f) end

	for _, f in ipairs(SHARED) do include("mrp_scoreboard/" .. f) end

	include("mrp_scoreboard/sv_scoreboard.lua")

	return
end

for _, f in ipairs(SHARED) do include("mrp_scoreboard/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_scoreboard/" .. f) end

