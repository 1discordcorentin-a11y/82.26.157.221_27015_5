-- oink.industries
-- lua source: addons/mrp_emotes/lua/autorun/mrp_emotes.lua
AddCSLuaFile()





























MRP_Emotes = MRP_Emotes or {}
MRP_Emotes.Version = "1.2.2"





local SHARED = {
	"sh_config.lua",    
	"sh_poses.lua",     
	"sh_dances.lua",    
	"sh_pose.lua",      
	"sh_anim.lua",      
}

local CLIENT_FILES = {
	"cl_dance.lua",     
	"cl_play.lua",      
	"cl_wheel.lua",     
	"cl_input.lua",     
}

local SERVER_FILES = {
	"sv_emotes.lua",    
	"sv_dances.lua",    
}

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_emotes/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_emotes/" .. f) end

	for _, f in ipairs(SHARED) do include("mrp_emotes/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_emotes/" .. f) end

	print(("[mrp_emotes] %d émotes prêtes (v%s)")
		:format(#MRP_Emotes.Poses, MRP_Emotes.Version))

	return
end

for _, f in ipairs(SHARED) do include("mrp_emotes/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_emotes/" .. f) end

