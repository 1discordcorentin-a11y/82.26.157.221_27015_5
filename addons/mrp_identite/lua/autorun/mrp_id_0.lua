-- oink.industries
-- lua source: addons/mrp_identite/lua/autorun/mrp_id.lua
AddCSLuaFile()






























MRP_ID = MRP_ID or {}
MRP_ID.Version = "1.6.1"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_store.lua",      
	"sv_id.lua",         
	"sv_acc.lua",        
	"sv_chat.lua",       
	"sv_admin.lua",      
}

local CLIENT_FILES = {
	"cl_names.lua",      
	"cl_world.lua",      
	"cl_prompt.lua",     
	"cl_book.lua",       
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_id/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_id/" .. f) end

	for _, f in ipairs(SHARED_FILES) do include("mrp_id/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_id/" .. f) end

	print(("[mrp_id] connaissance des joueurs v%s chargee"):format(MRP_ID.Version))
	return
end

for _, f in ipairs(SHARED_FILES) do include("mrp_id/" .. f) end
for _, f in ipairs(CLIENT_FILES) do include("mrp_id/" .. f) end

MsgC(Color(0, 100, 253), "[mrp_id] ", color_white,
	"connaissance des joueurs chargee (v" .. MRP_ID.Version .. ")\n")

