-- oink.industries
-- lua source: addons/mrp_gold/lua/autorun/mrp_gold_boutique.lua











AddCSLuaFile()
AddCSLuaFile("mrp_gold/sh_boutique.lua")

include("mrp_gold/sh_boutique.lua")

if SERVER then include("mrp_gold/sv_boutique.lua") end

