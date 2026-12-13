-- oink.industries
-- lua source: addons/mrp_combat/lua/autorun/mrp_octogone.lua
AddCSLuaFile()





















MRP_Octogone = MRP_Octogone or {}
MRP_Octogone.Version = "1.1.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_octogone.lua",   
}

local CLIENT_FILES = {}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_octogone/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_octogone/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_octogone/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_octogone/" .. f) end

	print(("[mrp_octogone] octogone v%s charge"):format(MRP_Octogone.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_octogone/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_octogone/" .. f) end

