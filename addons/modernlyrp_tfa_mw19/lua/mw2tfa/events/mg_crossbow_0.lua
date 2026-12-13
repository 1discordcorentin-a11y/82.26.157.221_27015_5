-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_crossbow.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_crossbow", {
	["ads_in"] = {{0.3, "weap_sn_sksierra_ads_up"}},
	["ads_out"] = {{0.3, "weap_sn_sksierra_ads_down"}},
	["draw"] = {{0.04167, "wfoly_plr_sn_crossbow_raise_01"}, {0.625, "Viewmodel.Small"}},
	["draw_first"] = {{0.25641, "wfoly_plr_sn_crossbow_raise_first_01"}, {0.28205, "Viewmodel.Small"}, {0.4359, "wfoly_plr_sn_crossbow_raise_first_02"}, {0.76923, "Viewmodel.Small"}},
	["holster"] = {{0, "wfoly_plr_sn_crossbow_drop_01"}},
	["inspect"] = {{0.01948, "wfoly_plr_sn_crossbow_inspect_01"}, {0.09091, "Viewmodel.Small"}, {0.25974, "wfoly_plr_sn_crossbow_inspect_02"}, {0.46104, "wfoly_plr_sn_crossbow_inspect_03"}, {0.50649, "Viewmodel.Small"}, {0.64935, "wfoly_plr_sn_crossbow_inspect_04"}, {0.82468, "wfoly_plr_sn_crossbow_inspect_05"}, {0.8961, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.0404, "wfoly_plr_sn_crossbow_reload_01"}, {0.12121, "Viewmodel.Small"}, {0.13131, "wfoly_plr_sn_crossbow_reload_02"}, {0.27273, "Viewmodel.Small"}, {0.29293, "Viewmodel.Small"}, {0.30303, "Viewmodel.Small"}, {0.33333, "Viewmodel.Medium"}, {0.55556, "wfoly_plr_sn_crossbow_reload_03"}, {0.58586, "Viewmodel.Small"}, {0.65657, "wfoly_plr_sn_crossbow_reload_04"}, {0.66667, "Viewmodel.Small"}, {0.70707, "Viewmodel.Small"}, {0.71717, "wfoly_plr_sn_crossbow_reload_045"}, {0.79798, "wfoly_plr_sn_crossbow_reload_05"}, {0.90909, "Viewmodel.Small"}},
	["reload_fast"] = {{0.04, "wfoly_plr_sn_crossbow_reload_fast_01"}, {0.18667, "Viewmodel.Small"}, {0.18667, "wfoly_plr_sn_crossbow_reload_fast_02"}, {0.28, "Viewmodel.Medium"}, {0.45333, "wfoly_plr_sn_crossbow_reload_fast_03"}, {0.56, "Viewmodel.Small"}, {0.58667, "wfoly_plr_sn_crossbow_reload_fast_04"}, {0.61333, "Viewmodel.Small"}, {0.66667, "wfoly_plr_sn_crossbow_reload_fast_045"}, {0.72, "wfoly_plr_sn_crossbow_reload_fast_05"}, {0.88, "Viewmodel.Small"}},
})

