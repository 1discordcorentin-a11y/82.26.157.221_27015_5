-- oink.industries
-- lua source: addons/mrp_voix/lua/autorun/mrp_voice.lua
AddCSLuaFile()






















MRP_Voice = MRP_Voice or {}
MRP_Voice.Version = "1.5.0"

if SERVER then
	AddCSLuaFile("mrp_voice/sh_config.lua")
	AddCSLuaFile("mrp_voice/cl_voice.lua")
	AddCSLuaFile("mrp_voice/cl_mode.lua")

	include("mrp_voice/sh_config.lua")
	include("mrp_voice/sv_voice.lua")
else
	include("mrp_voice/sh_config.lua")
	include("mrp_voice/cl_voice.lua")
	include("mrp_voice/cl_mode.lua")    
end

