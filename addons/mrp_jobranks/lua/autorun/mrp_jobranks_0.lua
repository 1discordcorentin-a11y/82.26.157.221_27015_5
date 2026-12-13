-- oink.industries
-- lua source: addons/mrp_jobranks/lua/autorun/mrp_jobranks.lua




























AddCSLuaFile()
AddCSLuaFile("mrp_jobranks/sh_moteur.lua")
AddCSLuaFile("mrp_jobranks/sh_config.lua")
AddCSLuaFile("mrp_jobranks/cl_hud.lua")
AddCSLuaFile("mrp_jobranks/cl_echelles.lua")

MRP_JobRanks = MRP_JobRanks or {}
MRP_JobRanks.Version = "1.1.0"

if SERVER then
	include("mrp_jobranks/sh_moteur.lua")
	include("mrp_jobranks/sh_config.lua")
	include("mrp_jobranks/sv_usine.lua")
	include("mrp_jobranks/sv_donnees.lua")
	include("mrp_jobranks/sv_moteur.lua")
	include("mrp_jobranks/sv_paie.lua")
	include("mrp_jobranks/sv_grades.lua")
	include("mrp_jobranks/sv_echelles.lua")
	include("mrp_jobranks/sv_poser.lua")
	return
end

local charges = false

 
 
local function inclure(chemin)
	if file.Exists(chemin, "LUA") then include(chemin) return true end
	return false
end

local function chargerClient()
	if charges or not (MRP and MRP.Draw and MRP.Sync) then return end
	charges = true

	inclure("mrp_jobranks/sh_moteur.lua")
	inclure("mrp_jobranks/sh_config.lua")
	inclure("mrp_jobranks/cl_hud.lua")
	inclure("mrp_jobranks/cl_echelles.lua")
end

local function poser()
	chargerClient()
	if MRP_JobRanks.PoserClient then MRP_JobRanks.PoserClient() end
	if MRP_JobRanks.PoserMethodesPartagees then MRP_JobRanks.PoserMethodesPartagees() end
end

hook.Add("Initialize", "MRP_JobRanks.Client", function() poser() end)
hook.Add("InitPostEntity", "MRP_JobRanks.Client", function() poser() end)

poser()

