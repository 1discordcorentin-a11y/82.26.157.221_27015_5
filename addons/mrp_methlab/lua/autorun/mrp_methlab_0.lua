-- oink.industries
-- lua source: addons/mrp_methlab/lua/autorun/mrp_methlab.lua




























AddCSLuaFile()

MRP_METHLAB = MRP_METHLAB or {}
MRP_METHLAB.Version = "0.4.0"

local PARTAGES = { "sh_base.lua", "sh_textes.lua", "sh_reglages.lua", "sh_meth.lua" }
local CLIENTS = { "cl_init.lua", "cl_base.lua", "cl_menus.lua", "cl_ecrans.lua",
	"cl_plaques.lua", "cl_hud.lua", "cl_minijeux.lua", "cl_fumee.lua" }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile("mrp_methlab/" .. f) end
	for _, f in ipairs(CLIENTS) do AddCSLuaFile("mrp_methlab/" .. f) end
end

for _, f in ipairs(PARTAGES) do include("mrp_methlab/" .. f) end

if SERVER then
	include("mrp_methlab/sv_init.lua")
else
	include("mrp_methlab/cl_init.lua")
end

