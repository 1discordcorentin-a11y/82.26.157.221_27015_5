-- oink.industries
-- lua source: addons/mrp_viewfx/lua/autorun/mrp_viewfx.lua
AddCSLuaFile()



























MRP_ViewFX = MRP_ViewFX or {}
MRP_ViewFX.Version = "1.7.0"

local SHARED_FILES = {
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_viewfx.lua",     
}

local CLIENT_FILES = {
	"cl_prefs.lua",      
	"cl_view.lua",       
	"cl_bob.lua",        
	"cl_fire.lua",       
	"cl_hit.lua",        
	"cl_health.lua",     
	"cl_preview.lua",    
	"cl_thirdperson.lua",  
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_viewfx/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_viewfx/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_viewfx/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_viewfx/" .. f) end

	print(("[mrp_viewfx] effets de camera v%s charge"):format(MRP_ViewFX.Version))
else
	for _, f in ipairs(SHARED_FILES) do include("mrp_viewfx/" .. f) end

	 
	 
	for _, f in ipairs(CLIENT_FILES) do
		if file.Exists("mrp_viewfx/" .. f, "LUA") then include("mrp_viewfx/" .. f) end
	end
end

