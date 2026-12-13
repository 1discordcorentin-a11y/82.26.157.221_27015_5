-- oink.industries
-- lua source: addons/mrp_jobranks/lua/autorun/mrp_rpd.lua

















AddCSLuaFile()

MRP_RPD = MRP_RPD or {}

 
 
 
local function present(f) return file.Exists(f, "LUA") end

if SERVER then
    AddCSLuaFile("mrp_rpd/sh_config.lua")
    AddCSLuaFile("mrp_rpd/cl_rpd.lua")
    if present("mrp_rpd/cl_effectif.lua") then AddCSLuaFile("mrp_rpd/cl_effectif.lua") end

    include("mrp_rpd/sh_config.lua")
    include("mrp_rpd/sv_rpd.lua")
    if present("mrp_rpd/sv_effectif.lua") then include("mrp_rpd/sv_effectif.lua") end
else
    include("mrp_rpd/sh_config.lua")
    if present("mrp_rpd/cl_effectif.lua") then include("mrp_rpd/cl_effectif.lua") end
    include("mrp_rpd/cl_rpd.lua")
end

