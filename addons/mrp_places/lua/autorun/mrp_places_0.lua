-- oink.industries
-- lua source: addons/mrp_places/lua/autorun/mrp_places.lua
AddCSLuaFile()













MRP_Places = MRP_Places or {}
MRP_Places.Version = "1.0.0"

AddCSLuaFile("mrp_places/sh_places.lua")
include("mrp_places/sh_places.lua")

if SERVER then include("mrp_places/sv_places.lua") end

