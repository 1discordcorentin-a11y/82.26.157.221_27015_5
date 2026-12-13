-- oink.industries
-- lua source: addons/mrp_glide/lua/autorun/mrp_glide.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

AddCSLuaFile()

MRP = MRP or {}
MRP_Glide = MRP_Glide or {}
MRP_Glide.Version = "0.4.0"

local SHARED_FILES = {
	"sh_config.lua",
	"sh_fuel.lua",
	"sh_crash.lua",
	"sh_reglages.lua",
	"sh_jerrycan.lua",
}

local SERVER_FILES = {
	"sv_stats.lua",
	"sv_engine.lua",
	"sv_fuel.lua",
	"sv_jerrycan.lua",
	"sv_pumps.lua",
	"sv_license.lua",
	"sv_keys.lua",
	"sv_water.lua",
	"sv_belt.lua",
	"sv_crash.lua",
	"sv_bullets.lua",
	"sv_bounds.lua",
}

local CLIENT_FILES = {
	"cl_water.lua",
	"cl_belt.lua",
	"cl_retouches.lua",
}

local function load( list, doInclude )
	for _, f in ipairs( list ) do
		local path = "mrp_glide/" .. f
		if SERVER then AddCSLuaFile( path ) end
		if doInclude then include( path ) end
	end
end

if SERVER then
	load( SHARED_FILES, true )
	load( CLIENT_FILES, false )
	for _, f in ipairs( SERVER_FILES ) do include( "mrp_glide/" .. f ) end

	MsgC( Color( 0, 100, 253 ), "[mrp_glide] ",
		Color( 255, 255, 255 ), "couche RP de Glide chargée (v" .. MRP_Glide.Version .. ")\n" )
	return
end

for _, f in ipairs( SHARED_FILES ) do include( "mrp_glide/" .. f ) end
for _, f in ipairs( CLIENT_FILES ) do include( "mrp_glide/" .. f ) end

