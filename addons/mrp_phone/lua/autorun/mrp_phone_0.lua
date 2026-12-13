-- oink.industries
-- lua source: addons/mrp_phone/lua/autorun/mrp_phone.lua
AddCSLuaFile()

















MRP_Phone = MRP_Phone or {}

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_apps.lua", "sh_prefs.lua" }
local SERVER_FILES = { "sv_data.lua", "sv_phone.lua" }
local CLIENT_FILES = { "cl_util.lua", "cl_wall.lua", "cl_ui.lua", "cl_home.lua", "cl_notif.lua", "cl_model.lua", "cl_os.lua" }

if not MRP or not MRP.Settings then
	ErrorNoHalt("[mrp_phone] mrp_core absent : addon non chargé\n")
	return
end

for _, f in ipairs(SHARED) do
	if SERVER then AddCSLuaFile("mrp_phone/" .. f) end
	include("mrp_phone/" .. f)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_phone/" .. f) end
	for _, f in ipairs(SERVER_FILES) do include("mrp_phone/" .. f) end
else
	for _, f in ipairs(CLIENT_FILES) do include("mrp_phone/" .. f) end
end

 
local apps = file.Find("mrp_phone/apps/*.lua", "LUA")
table.sort(apps)

for _, f in ipairs(apps) do
	if SERVER then AddCSLuaFile("mrp_phone/apps/" .. f) end
	include("mrp_phone/apps/" .. f)
end

MRP_Phone.RegisterAppSettings()

hook.Run("MRP_Phone.Loaded")

