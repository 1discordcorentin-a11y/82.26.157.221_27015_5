-- oink.industries
-- lua source: addons/mrp_nouveautes/lua/autorun/mrp_nouveautes.lua
AddCSLuaFile()


















MRP_News = MRP_News or {}
MRP_News.Version = "1.1.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_journal.lua",    
	"sv_prix.lua",       
	"sv_news.lua",       
}

local CLIENT_FILES = {
	"cl_news.lua",       
	"cl_admin.lua",      
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_nouveautes/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_nouveautes/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_nouveautes/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_nouveautes/" .. f) end

	print(("[mrp_nouveautes] journal des nouveautes v%s charge"):format(MRP_News.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_nouveautes/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_nouveautes/" .. f) end

