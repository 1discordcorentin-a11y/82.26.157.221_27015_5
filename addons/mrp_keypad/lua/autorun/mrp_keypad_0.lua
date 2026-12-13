-- oink.industries
-- lua source: addons/mrp_keypad/lua/autorun/mrp_keypad.lua













































AddCSLuaFile()
AddCSLuaFile("mrp_keypad/sh_textes.lua")
AddCSLuaFile("mrp_keypad/sh_cracker.lua")
AddCSLuaFile("mrp_keypad/cl_ecran.lua")
AddCSLuaFile("mrp_keypad/cl_reglages.lua")

MRP_Keypad = MRP_Keypad or {}
MRP_Keypad.Version = "0.2.0"

include("mrp_keypad/sh_textes.lua")
include("mrp_keypad/sh_cracker.lua")

if SERVER then
	include("mrp_keypad/sv_reseau.lua")
	include("mrp_keypad/sv_autorisation.lua")
	include("mrp_keypad/sv_portes.lua")
	include("mrp_keypad/sv_cracker.lua")
end

 
 
 
 
 
 
 
function MRP_Keypad.EstLaNotre(fn, ours, prof)
	if fn == ours then return true end

	prof = prof or 0
	if not isfunction(fn) or prof >= 3 then return false end

	for i = 1, 60 do
		local nom, valeur = debug.getupvalue(fn, i)

		if not nom then return false end
		if isfunction(valeur) and MRP_Keypad.EstLaNotre(valeur, ours, prof + 1) then return true end
	end

	return false
end

function MRP_Keypad.Pret()
	return istable(sKeypad) and istable(sKeypad.config)
		and scripted_ents.GetStored("s_keypad") ~= nil
end

 
 
 
function MRP_Keypad.Poser()
	if not MRP_Keypad.Pret() then return false end

	MRP_Keypad.PoserTextes()
	 
	if MRP_Keypad.HabillerCrackers then MRP_Keypad.HabillerCrackers() end

	if SERVER then
		MRP_Keypad.PoserReseau()
		MRP_Keypad.PoserAutorisation()
		MRP_Keypad.PoserPortes()
	elseif MRP_Keypad.PoserClient then
		MRP_Keypad.PoserClient()
	end

	return true
end

 
function MRP_Keypad.EnPlace()
	if MRP_Keypad.CrackersHabilles and not MRP_Keypad.CrackersHabilles() then return false end

	if SERVER then
		return MRP_Keypad.ReseauEnPlace() and MRP_Keypad.AutorisationEnPlace() and MRP_Keypad.PortesEnPlace()
	end

	return MRP_Keypad.ClientEnPlace ~= nil and MRP_Keypad.ClientEnPlace()
end

local charges = SERVER

 
local function chargerClient()
	if charges or not (MRP and MRP.Draw and MRP.Screen) then return end
	charges = true

	include("mrp_keypad/cl_ecran.lua")
	include("mrp_keypad/cl_reglages.lua")
end

local function poser()
	chargerClient()
	MRP_Keypad.Poser()
end

hook.Add("Initialize", "MRP_Keypad.Poser", function() poser() end)

hook.Add("InitPostEntity", "MRP_Keypad.Poser", function()
	poser()

	 
	for _, delai in ipairs({ 1, 5, 20 }) do timer.Simple(delai, poser) end
end)

 
hook.Add("slib:loadedUtils", "MRP_Keypad.Poser", function() timer.Simple(0, poser) end)

 
timer.Create("MRP_Keypad.Verifier", 5, 0, function()
	chargerClient()

	if MRP_Keypad.Pret() and not MRP_Keypad.EnPlace() then
		MRP_Keypad.Poser()
		print("[mrp_keypad] remplacements reposes (sKeypad recharge)")
	end
end)

 
poser()

