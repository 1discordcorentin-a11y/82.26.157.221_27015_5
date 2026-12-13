-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_sbeta.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_sbeta", {
	["ads_in"] = {{0.3, "weap_sn_sbeta_ads_up"}},
	["ads_out"] = {{0.3, "weap_sn_sbeta_ads_down"}},
	["draw"] = {{0.03333, "wfoly_plr_sn_sbeta_raise_01"}, {0.7, "wfoly_plr_sn_sbeta_raise_02"}, {0.73333, "Viewmodel.Small"}},
	["draw_first"] = {{0.04762, "wfoly_plr_sn_sbeta_raise_first_01"}, {0.33333, "wfoly_plr_sn_sbeta_raise_first_02"}, {0.35714, "Viewmodel.Small"}, {0.40476, "Viewmodel.Large"}, {0.57143, "wfoly_plr_sn_sbeta_raise_first_03"}, {0.61905, "Viewmodel.Medium"}, {0.64286, "wfoly_plr_sn_sbeta_raise_first_04"}, {0.88095, "Viewmodel.Small"}},
	["holster"] = {{0, "wfoly_plr_sn_sbeta_drop_01"}, {0.54545, "wfoly_plr_sn_sbeta_drop_02"}},
	["hybrid_toggle_off"] = {{0.12121, "Flipsight.Down"}, {0.48485, "Viewmodel.Small"}},
	["hybrid_toggle_on"] = {{0.12903, "Flipsight.Up"}, {0.51613, "Viewmodel.Small"}},
	["inspect"] = {{0, "wfoly_plr_sn_sbeta_inspect_01"}, {0.09091, "Viewmodel.Small"}, {0.27273, "wfoly_plr_sn_sbeta_inspect_02"}, {0.46753, "wfoly_plr_sn_sbeta_inspect_03"}, {0.50649, "Viewmodel.Small"}, {0.81818, "wfoly_plr_sn_sbeta_inspect_04"}, {0.8961, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["rechamber"] = {{0.04, "wfoly_plr_sn_sbeta_rechamber_02"}, {0.16, "Viewmodel.Medium"}, {0.4, "Viewmodel.Medium"}},
	["reload_end"] = {{0.75, "Viewmodel.Small"}},
	["reload_end_empty"] = {{0, "ps_wfoly_plr_sn_sbeta_reload_end_01_empty"}, {0.25, "ps_wfoly_plr_sn_sbeta_reload_end_02_empty"}, {0.3125, "Viewmodel.Medium"}, {0.5, "Viewmodel.Medium"}, {0.59375, "ps_wfoly_plr_sn_sbeta_reload_end_04_empty"}},
	["reload_loop"] = {{0.09524, "wfoly_plr_sn_sbeta_reload_loop_01"}, {0.19048, "Viewmodel.Small"}, {0.61905, "Viewmodel.Small"}, {0.66667, "wfoly_plr_sn_sbeta_reload_loop_02"}},
	["reload_start"] = {{0, "wfoly_plr_sn_sbeta_reload_start_01"}, {0.3871, "wfoly_plr_sn_sbeta_reload_start_02"}, {0.45161, "Viewmodel.Small"}, {0.64516, "wfoly_plr_sn_sbeta_reload_start_03"}, {0.67742, "Viewmodel.Small"}},
})

