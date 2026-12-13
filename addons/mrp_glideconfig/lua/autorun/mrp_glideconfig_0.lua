-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/autorun/mrp_glideconfig.lua


















AddCSLuaFile()

MRP_GlideConfig = MRP_GlideConfig or {}
MRP_GlideConfig.Version = "1.0.1"

local SHARED_FILES = {
	"sh_schema.lua",
	"sh_physics.lua",
	"sh_settings.lua",
}

local SERVER_FILES = {
	"sv_probe.lua",
	"sv_data.lua",
	"sv_apply.lua",
	"sv_net.lua",
	"sv_power.lua",
}

local CLIENT_FILES = {
	"cl_charts.lua",
	"cl_editor.lua",
	"cl_trial.lua",
}

local DIR = "mrp_glideconfig/"

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile(DIR .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(DIR .. f) end

	for _, f in ipairs(SHARED_FILES) do include(DIR .. f) end
	for _, f in ipairs(SERVER_FILES) do include(DIR .. f) end
else
	for _, f in ipairs(SHARED_FILES) do include(DIR .. f) end
	for _, f in ipairs(CLIENT_FILES) do include(DIR .. f) end
end

