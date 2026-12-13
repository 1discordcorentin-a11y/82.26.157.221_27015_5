-- oink.industries
-- lua source: addons/mrp_construction/lua/autorun/mrp_construction.lua












AddCSLuaFile()

 
 
 
 
 
 
 
 
 
 

MRP_Construction = MRP_Construction or {}

if SERVER then
	AddCSLuaFile("mrp_construction/sh_materiaux.lua")
	AddCSLuaFile("mrp_construction/sh_config.lua")
end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		MsgC(Color(255, 179, 64), "[mrp_construction] mrp_core introuvable : construction non chargée.\n")
		return
	end

	loaded = true

	include("mrp_construction/sh_materiaux.lua")
	include("mrp_construction/sh_config.lua")

	if not SERVER then return end

	include("mrp_construction/sv_base.lua")
	include("mrp_construction/sv_props.lua")
	include("mrp_construction/sv_materiaux.lua")
	include("mrp_construction/sv_dupe.lua")
	include("mrp_construction/sv_keypad.lua")
	include("mrp_construction/sv_stacker.lua")
	include("mrp_construction/sv_precision.lua")
	include("mrp_construction/sv_fadingdoor.lua")
	include("mrp_construction/sv_staff.lua")
	include("mrp_construction/sv_vehicules.lua")
	include("mrp_construction/sv_droits.lua")
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Construction.Boot", function() boot() end)
end

