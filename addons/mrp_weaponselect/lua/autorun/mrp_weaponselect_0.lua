-- oink.industries
-- lua source: addons/mrp_weaponselect/lua/autorun/mrp_weaponselect.lua
AddCSLuaFile()




















MRP_WeaponSelect = MRP_WeaponSelect or {}
MRP_WeaponSelect.Version = "1.0.1"

local FILES = {
	"sh_config.lua",    
	"cl_state.lua",     
	"cl_input.lua",     
	"cl_paint.lua",     
}

if SERVER then
	for _, f in ipairs(FILES) do
		AddCSLuaFile("mrp_weaponselect/" .. f)
	end

	include("mrp_weaponselect/sh_config.lua")

	print(("[mrp_weaponselect] selecteur v%s pret a l'envoi (%d fichier(s) client)")
		:format(MRP_WeaponSelect.Version, #FILES))
	return
end

for _, f in ipairs(FILES) do
	include("mrp_weaponselect/" .. f)
end

