-- oink.industries
-- lua source: addons/mrp_pets/lua/autorun/mrp_pets.lua
AddCSLuaFile()




















MRP_Pets = MRP_Pets or {}
MRP_Pets.Version = "1.1.0"

local SHARED = { "sh_config.lua", "sh_settings.lua" }
local SERVER_FILES = { "sv_pets.lua" }
local CLIENT_FILES = { "cl_pets.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_pets/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_pets/" .. f) end
end

 
 
 
local function boot()
	if not MRP or not AptInst or (SERVER and not AptInst.RegisterZone) then
		MsgN("[mrp_pets] vip_appartements absent : pas d'animaux")
		return
	end
	for _, f in ipairs(SHARED) do include("mrp_pets/" .. f) end
	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do include("mrp_pets/" .. f) end
	print(("[mrp_pets] animaux chargés (v%s)"):format(MRP_Pets.Version))
end

 
 
if AptInst and AptInst.Config and MRP then
	boot()
else
	hook.Add("Initialize", "mrp_pets.Boot", function() timer.Simple(0, boot) end)
end

