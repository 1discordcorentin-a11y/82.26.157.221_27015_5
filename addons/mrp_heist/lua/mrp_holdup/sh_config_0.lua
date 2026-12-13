-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_holdup/sh_config.lua














MRP_Holdup = MRP_Holdup or {}

MRP_Holdup.SyncKey   = "mrp_holdup.rules"
MRP_Holdup.Privilege = "mrp_holdup_manage"

MRP_Holdup.Config = {
	MaxRules = 200,
	MaxName  = 48,
	MaxClass = 64,

	 
	 
	 
	Tick = 0.25,
}

local CFG = MRP_Holdup.Config

 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Holdup.HardKeep = {
	["mrp_inventory"]      = true,
	["mrp_inventory_bank"] = true,
	["gmod_tool"]          = true,
	["gmod_camera"]        = true,
	["gmod_hands"]         = true,
	["weapon_physgun"]     = true,
	["weapon_physcannon"]  = true,
	["keys"]               = true,
	["pocket"]             = true,
	["weaponchecker"]      = true,
}

 
 
 
 
 
 
 
function MRP_Holdup.HardKept(class)
	if not isstring(class) or class == "" then return true end

	class = string.lower(class)

	if MRP_Holdup.HardKeep[class] then return true end
	if MRP_Holdup.SurrenderClass and class == MRP_Holdup.SurrenderClass() then return true end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Holdup.Families = {
	{ id = "trigger", label = "Armes de braquage", icon = "shield",
	  help = "Ce qu'il faut tenir en main pour pouvoir braquer quelqu'un." },
	{ id = "confiscate", label = "Armes confisquées", icon = "lock",
	  help = "Ce qui est retiré à la victime le temps du braquage, puis rendu." },
	{ id = "comms", label = "Moyens de communication", icon = "mic",
	  help = "Radio, téléphone, talkie : retirés avec le reste, et rendus de même." },
}

MRP_Holdup.Modes = {
	{ value = "whitelist", label = "Liste blanche : seules ces classes comptent" },
	{ value = "blacklist", label = "Liste noire : toutes comptent sauf celles-ci" },
}

MRP_Holdup.DefaultRules = {
	trigger = {
		mode = "whitelist",
		 
		 
		 
		 
		classes = {
			{ class = "tfa_mw19_357",         label = ".357" },
			{ class = "tfa_mw19_akilo47",     label = "AK-47" },
			{ class = "tfa_mw19_alpha50",     label = "AX-50" },
			{ class = "tfa_mw19_anovember94", label = "AN-94" },
			{ class = "tfa_mw19_augolf",      label = "AUG" },
			{ class = "tfa_mw19_beta",        label = "PP19 Bizon" },
			{ class = "tfa_mw19_charlie725",  label = "725" },
			{ class = "tfa_mw19_deagle",      label = ".50 GS" },
			{ class = "tfa_mw19_delta",       label = "Dragunov" },
			{ class = "tfa_mw19_dpapa12",     label = "R9-0" },
			{ class = "tfa_mw19_falima",      label = "FAL" },
			{ class = "tfa_mw19_falpha",      label = "FR 5.56" },
			{ class = "tfa_mw19_galima",      label = "CR-56 AMAX" },
			{ class = "tfa_mw19_glock",       label = "X16" },
			{ class = "tfa_mw19_hdromeo",     label = "HDR" },
			{ class = "tfa_mw19_kilo121",     label = "M91" },
			{ class = "tfa_mw19_kilo98",      label = "Kar98k" },
			{ class = "tfa_mw19_m1911",       label = "M1911" },
			{ class = "tfa_mw19_m9",          label = "Renetti" },
			{ class = "tfa_mw19_makarov",     label = "Sykov" },
			{ class = "tfa_mw19_mcharlie",    label = "M13" },
			{ class = "tfa_mw19_mgolf34",     label = "MG34" },
			{ class = "tfa_mw19_mgolf36",     label = "Holger-26" },
			{ class = "tfa_mw19_mike14",      label = "EBR-14" },
			{ class = "tfa_mw19_mike4",       label = "M4A1" },
			{ class = "tfa_mw19_mkilo3",      label = "Bruen Mk9" },
			{ class = "tfa_mw19_mpapa5",      label = "MP5" },
			{ class = "tfa_mw19_mpapa7",      label = "MP7" },
			{ class = "tfa_mw19_oscar12",     label = "Origin-12" },
			{ class = "tfa_mw19_p320",        label = "M19" },
			{ class = "tfa_mw19_papa90",      label = "P90" },
			{ class = "tfa_mw19_pkilo",       label = "PKM" },
			{ class = "tfa_mw19_romeo870",    label = "Model 680" },
			{ class = "tfa_mw19_sbeta",       label = "MK2 Carbine" },
			{ class = "tfa_mw19_scharlie",    label = "FN SCAR 17" },
			{ class = "tfa_mw19_secho",       label = "CX-9" },
			{ class = "tfa_mw19_sierra552",   label = "Grau 5.56" },
			{ class = "tfa_mw19_uzulu",       label = "UZI" },
			{ class = "tfa_mw19_victor",      label = "Fennec" },
			{ class = "tfa_mw19_xmike109",    label = "Rytec AMR" },
		},
	},

	confiscate = {
		mode = "blacklist",
		classes = {
			{ class = "weapon_fists",   label = "Poings" },
			{ class = "arrest_stick",   label = "Matraque d'arrestation" },
			{ class = "unarrest_stick", label = "Matraque de libération" },
		},
	},

	comms = {
		mode = "whitelist",
		classes = {},
	},
}

 
 
 

 
function MRP_Holdup.CleanText(text, max)
	return isstring(text) and MRP.CleanLine(text, max or CFG.MaxName) or ""
end

 
function MRP_Holdup.CleanClass(class)
	if not isstring(class) then return "" end

	class = string.lower(string.Trim(class))
	class = string.gsub(class, "[^%w_%-]", "")

	return string.sub(class, 1, CFG.MaxClass)
end

 
 
 
 
function MRP_Holdup.JobSet(raw) return MRP.JobSet(raw) end

 
function MRP_Holdup.JobCommand(ply) return IsValid(ply) and MRP.JobCommand(ply) or "" end

