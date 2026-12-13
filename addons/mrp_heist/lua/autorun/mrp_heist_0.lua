-- oink.industries
-- lua source: addons/mrp_heist/lua/autorun/mrp_heist.lua
AddCSLuaFile()


















MRP_Heist = MRP_Heist or {}
MRP_Heist.Version = "0.4.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_settings.lua",  
	"sh_camera.lua",    
	"sh_sounds.lua",    
	"sh_guide.lua",     
	"sh_placer.lua",    
	"sh_fence.lua",     
}

local SERVER_FILES = {
	"sv_points.lua",    
	"sv_placer.lua",    
	"sv_doors.lua",     
	"sv_access.lua",    
	"sv_heist.lua",     
	"sv_hold.lua",      
	"sv_game.lua",      
	"sv_drill.lua",     
	"sv_bags.lua",      
	"sv_gold.lua",      
	"sv_fence.lua",     
	"sv_mask.lua",      
	"sv_camera.lua",    
	"sv_admin.lua",     
}

local CLIENT_FILES = {
	"cl_heist.lua",     
	"cl_game.lua",      
	"cl_mask.lua",      
	"cl_guide.lua",     
	"cl_placer.lua",    
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_heist/" .. f)
		include("mrp_heist/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_heist/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_heist/" .. f) end

	print(("[mrp_heist] braquage de banque v%s charge"):format(MRP_Heist.Version))

	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_heist/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_heist/" .. f) end

