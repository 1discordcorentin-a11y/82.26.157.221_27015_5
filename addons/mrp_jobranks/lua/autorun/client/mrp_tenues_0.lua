-- oink.industries
-- lua source: addons/mrp_jobranks/lua/autorun/client/mrp_tenues.lua
 
 
 
local charge = false

local function reglages()
    if charge or not (MRP and MRP.Settings) then return end
    if not file.Exists("mrp_tenues/sh_reglages.lua", "LUA") then return end
    charge = true
    include("mrp_tenues/sh_reglages.lua")
end

hook.Add("Initialize", "MRP_Tenues.Reglages", reglages)
hook.Add("InitPostEntity", "MRP_Tenues.Reglages", reglages)
reglages()

include("mrp_tenues/cl_equipement.lua")

