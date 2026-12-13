-- oink.industries
-- lua source: addons/mrp_interrupteurs/lua/autorun/mrp_interrupteurs.lua
AddCSLuaFile()















MRP_Interrupteurs = MRP_Interrupteurs or {}

local SHARED = {
	"sh_interrupteurs.lua",    
}
local SERVER_FILES = {
	"sv_interrupteurs.lua",    
}
local CLIENT_FILES = {
	"cl_interrupteurs.lua",    
}

for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_interrupteurs/" .. f) end
for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_interrupteurs/" .. f) end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		ErrorNoHalt("[mrp_interrupteurs] mrp_core absent : addon non chargé\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_interrupteurs/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_interrupteurs/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_interrupteurs/" .. f) end
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Interrupteurs.Boot", boot)
end

