-- oink.industries
-- lua source: addons/mrp_context/lua/autorun/mrp_context.lua
AddCSLuaFile()

























MRP_Context = MRP_Context or {}
MRP_Context.Version = "3.0.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_settings.lua",   
}

local SERVER_FILES = {
	"sv_context.lua",    
}

local CLIENT_FILES = {
	"cl_bar.lua",        
	"cl_editor.lua",     
}

 
 
if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_context/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_context/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end

	 
	 
	if not istable(MRP) then
		MsgC(Color(255, 179, 64),
			"[mrp_context] mrp_core introuvable : menu contextuel non charge.\n")

		return
	end

	loaded = true

	for _, f in ipairs(SHARED_FILES) do include("mrp_context/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_context/" .. f) end

		print(("[mrp_context] menu contextuel v%s charge"):format(MRP_Context.Version))

		return
	end

	for _, f in ipairs(CLIENT_FILES) do include("mrp_context/" .. f) end

	MsgC(MRP.Brand.Coral, "[mrp_context] ", color_white,
		"menu contextuel charge (v" .. MRP_Context.Version .. ")\n")
end

if istable(MRP) and istable(MRP.Settings) then
	boot()
else
	hook.Add("Initialize", "mrp_context.Boot", boot)
end

