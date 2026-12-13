-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_romeo870.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_romeo870", {
	["ads_in"] = {{0.3, "weap_sh_romeo870_ads_up"}},
	["ads_out"] = {{0.3, "weap_sh_romeo870_ads_down"}},
	["draw"] = {{0, "wfoly_plr_sh_romeo870_raise_01"}, {0.79167, "Viewmodel.Large"}},
	["draw_first"] = {{0.03226, "wfoly_plr_sh_romeo870_raise_first_01"}, {0.19355, "wfoly_plr_sh_romeo870_raise_first_02"}, {0.35484, "Viewmodel.Large"}, {0.58065, "Viewmodel.Large"}, {0.6129, "wfoly_plr_sh_romeo870_raise_first_03"}, {0.87097, "Viewmodel.Medium"}},
	["holster"] = {{0, "wfoly_plr_sh_romeo870_drop_01"}},
	["inspect"] = {{0.02581, "wfoly_plr_sh_charlie725_inspect_01"}, {0.27742, "wfoly_plr_sh_charlie725_inspect_02"}, {0.48387, "wfoly_plr_sh_charlie725_inspect_03"}, {0.69032, "wfoly_plr_sh_charlie725_inspect_04"}, {0.82581, "wfoly_plr_sh_charlie725_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_01_nostock"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02_nostock"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03_nostock"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01_nostock"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02_nostock"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03_nostock"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["rechamber"] = {{0, "wfoly_plr_sh_romeo870_rechamber_01"}, {0.10526, "Viewmodel.Large"}, {0.36842, "wfoly_plr_sh_romeo870_rechamber_015"}, {0.42105, "Viewmodel.Medium"}},
	["reload"] = {{0.04706, "wfoly_plr_sh_romeo871_caldb_reload_01"}, {0.16471, "Viewmodel.Small"}, {0.23529, "wfoly_plr_sh_romeo871_caldb_reload_02"}, {0.25882, "Viewmodel.Medium"}, {0.4, "wfoly_plr_sh_romeo871_caldb_reload_03"}, {0.51765, "Viewmodel.Small"}, {0.54118, "wfoly_plr_sh_romeo871_caldb_reload_04"}, {0.69412, "wfoly_plr_sh_romeo871_caldb_reload_05"}, {0.69412, "Viewmodel.Large"}, {0.74118, "wfoly_plr_sh_romeo871_caldb_reload_06"}, {0.89412, "Viewmodel.Medium"}},
	["reload_empty"] = {{0, "wfoly_plr_sh_romeo872_caldb_reload_empty_01"}, {0.04545, "Viewmodel.Large"}, {0.1, "wfoly_plr_sh_romeo872_caldb_reload_empty_02"}, {0.19091, "Viewmodel.Small"}, {0.22727, "wfoly_plr_sh_romeo872_caldb_reload_empty_03"}, {0.25455, "Viewmodel.Medium"}, {0.38182, "wfoly_plr_sh_romeo872_caldb_reload_empty_04"}, {0.46364, "Viewmodel.Small"}, {0.46364, "wfoly_plr_sh_romeo872_caldb_reload_empty_05"}, {0.6, "wfoly_plr_sh_romeo872_caldb_reload_empty_06"}, {0.6, "Viewmodel.Large"}, {0.68182, "wfoly_plr_sh_romeo872_caldb_reload_empty_07"}, {0.77273, "Viewmodel.Large"}, {0.81818, "wfoly_plr_sh_romeo872_caldb_reload_empty_08"}, {0.88182, "Viewmodel.Medium"}},
	["reload_empty_fast"] = {{0.01333, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_01"}, {0.09333, "Viewmodel.Large"}, {0.2, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_02"}, {0.2, "Viewmodel.Small"}, {0.26667, "Viewmodel.Medium"}, {0.42667, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_03"}, {0.50667, "Viewmodel.Small"}, {0.50667, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_04"}, {0.61333, "Viewmodel.Large"}, {0.73333, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_05"}, {0.8, "Viewmodel.Large"}, {0.82667, "wfoly_plr_sh_romeo873_caldb_reload_empty_fast_06"}, {0.89333, "Viewmodel.Medium"}},
	["reload_end"] = {{0, "wfoly_plr_sh_romeo870_reload_end_01"}, {0.78947, "Viewmodel.Small"}},
	["reload_end_empty"] = {{0, "wfoly_plr_sh_romeo870_reload_end_01"}, {0.34375, "wfoly_plr_sh_romeo870_rechamber_01"}, {0.34375, "Viewmodel.Large"}, {0.5625, "Viewmodel.Large"}, {0.5625, "wfoly_plr_sh_romeo870_rechamber_015"}, {0.59375, "wfoly_plr_sh_romeo870_raise_first_03"}, {0.84375, "Viewmodel.Medium"}},
	["reload_end_empty_fast"] = {{0, "wfoly_plr_sh_romeo870_reload_end_fast_01"}, {0.32258, "wfoly_plr_sh_romeo870_rechamber_01"}, {0.45161, "Viewmodel.Large"}, {0.54839, "wfoly_plr_sh_romeo870_rechamber_015"}, {0.64516, "Viewmodel.Medium"}},
	["reload_end_fast"] = {{0, "wfoly_plr_sh_romeo870_reload_end_fast_01"}, {0.84211, "wfoly_plr_sh_romeo870_reload_end_fast_02"}},
	["reload_fast"] = {{0, "wfoly_plr_sh_romeo874_caldb_reload_fast_01"}, {0.11475, "Viewmodel.Small"}, {0.14754, "wfoly_plr_sh_romeo874_caldb_reload_fast_02"}, {0.19672, "Viewmodel.Medium"}, {0.36066, "wfoly_plr_sh_romeo874_caldb_reload_fast_03"}, {0.4918, "wfoly_plr_sh_romeo874_caldb_reload_fast_04"}, {0.4918, "Viewmodel.Small"}, {0.62295, "Viewmodel.Large"}, {0.72131, "wfoly_plr_sh_romeo874_caldb_reload_fast_05"}, {0.88525, "Viewmodel.Medium"}},
	["reload_loop"] = {{0, "wfoly_plr_sh_romeo870_reload_loop_01"}, {0.40909, "wfoly_plr_sh_romeo870_reload_loop_02"}, {0.45455, "wfoly_plr_sh_romeo870_reload_loop_03"}, {0.63636, "Viewmodel.Medium"}},
	["reload_loop_fast"] = {{0, "wfoly_plr_sh_romeo870_reload_loop_01"}, {0.5, "wfoly_plr_sh_romeo870_reload_loop_03"}, {0.8125, "Viewmodel.Large"}},
	["reload_start"] = {{0, "wfoly_plr_sh_romeo870_reload_start_01"}, {0.33333, "Viewmodel.Small"}, {0.59259, "wfoly_plr_sh_romeo870_reload_start_02"}, {0.66667, "Viewmodel.Small"}, {0.85185, "Viewmodel.Large"}},
	["reload_start_fast"] = {{0, "wfoly_plr_sh_romeo870_reload_start_fast_01"}, {0.32, "Viewmodel.Small"}, {0.6, "wfoly_plr_sh_romeo870_reload_start_fast_02"}, {0.68, "Viewmodel.Large"}},
})

