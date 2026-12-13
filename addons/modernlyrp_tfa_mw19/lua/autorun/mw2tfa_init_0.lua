-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/autorun/mw2tfa_init.lua
 
 
AddCSLuaFile()

if MW2TFA and MW2TFA.Loaded then return end

MW2TFA = MW2TFA or {}
MW2TFA.Version = "0.1.0"

 
 
CHAN_ATMO = CHAN_ATMO or 137
CHAN_REFLECTION = CHAN_REFLECTION or 138
CHAN_CASINGS = CHAN_CASINGS or 139
CHAN_TRIGGER = CHAN_TRIGGER or 140
CHAN_MINIGUNFIRE = CHAN_MINIGUNFIRE or 141
CHAN_MAGAZINEDROP = CHAN_MAGAZINEDROP or 142
CHAN_WPNFOLEY = CHAN_WPNFOLEY or 143

CUSTOMIZATION_COLOR_COMMON = CUSTOMIZATION_COLOR_COMMON or Color(0, 220, 30, 255)
CUSTOMIZATION_COLOR_LEGENDARY = CUSTOMIZATION_COLOR_LEGENDARY or Color(255, 175, 0, 255)
CUSTOMIZATION_COLOR_EPIC = CUSTOMIZATION_COLOR_EPIC or Color(255, 0, 150, 255)
CUSTOMIZATION_COLOR_RARE = CUSTOMIZATION_COLOR_RARE or Color(0, 175, 255, 255)
SLOT_CONVERSIONS = SLOT_CONVERSIONS or -999

local function shared(path)
	AddCSLuaFile(path)
	include(path)
end

local function client(path)
	AddCSLuaFile(path)
	if CLIENT then include(path) end
end

shared("mw2tfa/core/sh_convars.lua")
shared("mw2tfa/core/sh_util.lua")
shared("mw2tfa/core/sh_registry.lua")
shared("mw2tfa/core/sh_vrais_noms.lua")
shared("mw2tfa/core/sh_particles.lua")
shared("mw2tfa/core/sh_api.lua")
shared("mw2tfa/core/sh_setup.lua")
shared("mw2tfa/core/sh_att_desc.lua")
shared("mw2tfa/core/sh_tfa_atts.lua")
shared("mw2tfa/core/sh_darkrp.lua")
shared("mw2tfa/core/sh_bash.lua")
client("mw2tfa/core/cl_matproxy.lua")

 
if SERVER then include("mw2tfa/core/sv_hitmarker.lua") end

MW2TFA.LoadSounds()
MW2TFA.LoadAttachments()

MW2TFA.Loaded = true

