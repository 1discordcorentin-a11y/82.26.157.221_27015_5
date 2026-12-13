-- oink.industries
-- lua source: addons/mrp_property/lua/autorun/mrp_property.lua













AddCSLuaFile()

MRP_Property = MRP_Property or {}
MRP_Property.Version = "1.5.0"

local SHARED = {
	"mrp_property/sh_config.lua",
	"mrp_property/sh_settings.lua",
}

local SERVER_FILES = {
	"mrp_property/sv_store.lua",
	"mrp_property/sv_money.lua",
	"mrp_property/sv_property.lua",
	"mrp_property/sv_security.lua",
	"mrp_property/sv_guard.lua",
	"mrp_property/sv_zone.lua",
	"mrp_property/sv_hooks.lua",
	"mrp_property/sv_admin.lua",
	"mrp_property/sv_net.lua",
	"mrp_property/sv_doorgroup.lua",
}

local CLIENT_FILES = {
	"mrp_property/cl_state.lua",
	"mrp_property/cl_sign.lua",
	"mrp_property/cl_menu.lua",
	"mrp_property/cl_world.lua",
	"mrp_property/cl_admin.lua",
	"mrp_property/cl_doorgroup.lua",
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if not MRP or not MRP.Net or not MRP.Settings then
		if SERVER then
			MsgC(Color(255, 90, 90), "[mrp_property] mrp_core introuvable : immobilier non charge.\n")
		end

		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		 
		 
		 
		for _, path in ipairs(CLIENT_FILES) do
			if file.Exists(path, "LUA") then include(path) end
		end
	end

	MRP_Property.Booted = true

	hook.Run("MRP_Property.Loaded")

	MsgC(Color(77, 157, 253), ("[mrp_property] v%s chargee.\n"):format(MRP_Property.Version))
end

if MRP and MRP.Net and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Property.Boot", boot)
end

