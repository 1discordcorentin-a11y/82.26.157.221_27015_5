-- oink.industries
-- lua source: addons/mrp_sreport/lua/autorun/mrp_sreport.lua































AddCSLuaFile()

MRP_SReport = MRP_SReport or {}
MRP_SReport.Version = "0.3.0"

if SERVER then
	AddCSLuaFile("mrp_sreport/sh_textes.lua")
	AddCSLuaFile("mrp_sreport/cl_signalement.lua")
	AddCSLuaFile("mrp_sreport/cl_messages.lua")
	AddCSLuaFile("mrp_sreport/cl_staff.lua")
	AddCSLuaFile("mrp_sreport/cl_menus.lua")
end

include("mrp_sreport/sh_textes.lua")

 
 
 
 
 
function MRP_SReport.Nom(ply)
	if not IsValid(ply) then return "?" end
	if not ply:IsPlayer() then return tostring(ply) end

	local pseudo = ply.SteamName and ply:SteamName() or ply:Nick()
	local rp = hook.Run("MRP.VraiNom", ply) or (ply.getDarkRPVar and ply:getDarkRPVar("rpname"))

	if isstring(rp) and rp ~= "" and rp ~= pseudo then
		return ("%s (%s)"):format(pseudo, rp)
	end

	return pseudo
end

 
function MRP_SReport.AuDemarrage(id, fn)
	local function run() if sReport and sReport.config and slib and slib.setLang then fn() end end

	hook.Add("Initialize", "MRP_SReport." .. id, function() run() end)
	hook.Add("InitPostEntity", "MRP_SReport." .. id, function() run() end)

	run()
end

local function poserTout()
	for _, id in ipairs({ "Textes", "Signalement", "Messages", "Serveur", "Staff", "Menus" }) do
		local fn = MRP_SReport["Poser" .. id]
		if fn then MRP_SReport.AuDemarrage(id, fn) end
	end
end

if SERVER then
	 
	include("mrp_sreport/sv_serveur.lua")
	poserTout()
else
	local charges = false

	local function chargerClient()
		if charges or not (MRP and MRP.Draw) then return end
		charges = true

		include("mrp_sreport/cl_signalement.lua")
		include("mrp_sreport/cl_messages.lua")
		 
		 
		for _, f in ipairs({ "mrp_sreport/cl_staff.lua", "mrp_sreport/cl_menus.lua" }) do
			if file.Exists(f, "LUA") then include(f) end
		end
		poserTout()
	end

	chargerClient()
	hook.Add("Initialize", "MRP_SReport.Client", function() chargerClient() end)
end

