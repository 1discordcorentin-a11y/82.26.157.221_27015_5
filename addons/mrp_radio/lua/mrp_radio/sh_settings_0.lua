-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/sh_settings.lua





local ID = "mrp_radio"

MRP_Radio.PRIV_MANAGE = MRP.RegisterPrivilege("mrp_radio_manage", "superadmin",
	"Radio : liste des stations")
MRP_Radio.PRIV_POSER = MRP.RegisterPrivilege("mrp_radio_poser", "admin",
	"Radio : poser les postes de radio (F7) et choisir la station de ceux réservés au staff")

MRP.Settings.Addon(ID, "Radio",
	"Les webradios du serveur : les stations, la radio des véhicules et les postes posés sur la carte.", "music")

MRP.Settings.Defs[ID] = {}
MRP.Settings.Order[ID] = {}

local function reg(def) MRP.Settings.Register(ID, def) end

reg({ key = "stations", type = "action",
	label = "Stations",
	help = "Les webradios qu'on peut écouter en jeu (appartements, véhicules) : un nom et l'adresse du flux. Aucun lien libre côté joueurs.",
	button = "Modifier les stations", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Radio.OpenEditor() end or nil })

MRP.Settings.PoseButton(ID, "Les postes de radio se posent dans les commerces, les bars, les halls, et se règlent " ..
	"dans l'éditeur de pose ({touche:@mrp_pose}) : on appuie sur E devant pour choisir la station, " ..
	"tout le monde autour l'entend.")

reg({ key = "vehicle_enabled", type = "bool", default = true,
	label = "Radio des véhicules",
	help = "Le conducteur d'un véhicule Glide choisit une station ; ses passagers l'entendent, et un peu ceux qui passent." })

reg({ key = "vehicle_outside", type = "number", default = 35, min = 0, max = 100, decimals = 0,
	label = "Volume d'une voiture, dehors",
	help = "En pourcentage du volume de chacun. 0 : seuls les occupants entendent la radio." })

reg({ key = "vehicle_range", type = "number", default = 700, min = 200, max = 1500, decimals = 0,
	label = "Portée d'une voiture, dehors",
	help = "Unités de jeu au-delà desquelles on n'entend plus la radio d'une voiture." })

MRP_Radio.Cfg = MRP_Radio.Cfg or {}
local Cfg = MRP_Radio.Cfg

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get(ID, key)
	if v == nil then return fallback end
	return v
end

local function num(key, fallback, min, max)
	local v = tonumber(setting(key, fallback))
	if not v or v ~= v then return fallback end
	return math.Clamp(v, min, max)
end

function Cfg.VehicleEnabled() return setting("vehicle_enabled", true) == true end
function Cfg.VehicleOutside() return num("vehicle_outside", 35, 0, 100) / 100 end
function Cfg.VehicleRange()   return num("vehicle_range", 700, 200, 1500) end

