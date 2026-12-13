-- oink.industries
-- lua source: addons/mrp_zclib/lua/autorun/mrp_zclib.lua


























AddCSLuaFile()
AddCSLuaFile("mrp_zclib/sh_argent.lua")
AddCSLuaFile("mrp_zclib/cl_notify.lua")
AddCSLuaFile("mrp_zclib/cl_pointeur.lua")

MRP_ZCLIB = MRP_ZCLIB or {}
MRP_ZCLIB.Version = "0.2.0"

include("mrp_zclib/sh_argent.lua")

if SERVER then
	include("mrp_zclib/sv_admin.lua")
	include("mrp_zclib/sv_revenus.lua")
	include("mrp_zclib/sv_nettoyage.lua")
else
	include("mrp_zclib/cl_notify.lua")
	include("mrp_zclib/cl_pointeur.lua")
end

 
function MRP_ZCLIB.AuDemarrage(id, fn)
	local function run() if zclib and zclib.Player then fn() end end

	hook.Add("Initialize", "MRP_ZCLIB." .. id, function() run() end)
	hook.Add("InitPostEntity", "MRP_ZCLIB." .. id, function() run() end)

	run()
end

for _, id in ipairs({ "Admin", "Argent", "Notify", "Pointeur", "Revenus", "Nettoyage" }) do
	local fn = MRP_ZCLIB["Poser" .. id]
	if fn then MRP_ZCLIB.AuDemarrage(id, fn) end
end

