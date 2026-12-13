-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_kilo98.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_kilo98", {
	["ads_in"] = {{0.3, "weap_sn_kilo98_ads_up"}},
	["ads_out"] = {{0.3, "weap_sn_kilo98_ads_down"}},
	["draw"] = {{0.06667, "wfoly_plr_sn_kilo98_raise_01"}, {0.73333, "Viewmodel.Small"}},
	["draw_first"] = {{0.03509, "wfoly_plr_sn_kilo98_raise_first_01"}, {0.24561, "Viewmodel.Small"}, {0.40351, "wfoly_plr_sn_kilo98_raise_first_02"}, {0.45614, "wfoly_plr_sn_kilo98_raise_first_03"}, {0.47368, "Viewmodel.Medium"}, {0.82456, "Viewmodel.Small"}},
	["holster"] = {{0.09091, "wfoly_plr_sn_kilo98_drop_01"}, {0.18182, "wfoly_plr_sn_kilo98_drop_02"}},
	["hybrid_toggle_off"] = {{0.12121, "Flipsight.Down"}, {0.48485, "Viewmodel.Small"}},
	["hybrid_toggle_on"] = {{0.12903, "Flipsight.Up"}, {0.51613, "Viewmodel.Small"}},
	["inspect"] = {{0.00649, "wfoly_plr_sn_kilo98_inspect_01"}, {0.09091, "Viewmodel.Small"}, {0.27922, "wfoly_plr_sn_kilo98_inspect_02"}, {0.46104, "wfoly_plr_sn_kilo98_inspect_03"}, {0.50649, "Viewmodel.Small"}, {0.64935, "wfoly_plr_sn_kilo98_inspect_04"}, {0.80519, "wfoly_plr_sn_kilo98_inspect_05"}, {0.8961, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["rechamber"] = {{0.05405, "wfoly_plr_sn_kilo98_rechamber_01"}, {0.18919, "wfoly_plr_sn_kilo98_rechamber_02"}, {0.2973, "Viewmodel.Small"}, {0.48649, "wfoly_plr_sn_kilo98_rechamber_03"}, {0.51351, "wfoly_plr_sn_kilo98_rechamber_04"}, {0.56757, "Viewmodel.Small"}, {0.86486, "wfoly_plr_sn_kilo98_rechamber_scope_05"}},
	["rechamber_scope"] = {{0.13514, "wfoly_plr_sn_kilo98_rechamber_scope_01"}, {0.18919, "wfoly_plr_sn_kilo98_rechamber_scope_02"}, {0.27027, "Viewmodel.Small"}, {0.43243, "wfoly_plr_sn_kilo98_rechamber_scope_03"}, {0.45946, "wfoly_plr_sn_kilo98_rechamber_scope_04"}, {0.54054, "Viewmodel.Small"}, {0.78378, "wfoly_plr_sn_kilo98_rechamber_scope_05"}},
	["reload"] = {{0.00855, "wfoly_plr_sn_kilo98_reload_01"}, {0.11966, "Viewmodel.Small"}, {0.25641, "wfoly_plr_sn_kilo98_reload_03"}, {0.29915, "Viewmodel.Small"}, {0.31624, "wfoly_plr_sn_kilo98_reload_04"}, {0.35897, "Viewmodel.Small"}, {0.45299, "Viewmodel.Small"}, {0.45299, "wfoly_plr_sn_kilo98_reload_045"}, {0.57265, "wfoly_plr_sn_kilo98_reload_05"}, {0.5812, "Viewmodel.Small"}, {0.71795, "wfoly_plr_sn_kilo98_reload_06"}, {0.75214, "Viewmodel.Medium"}, {0.78632, "wfoly_plr_sn_kilo98_reload_07"}},
	["reload_empty"] = {{0, "wfoly_plr_sn_kilo98_reload_empty_01"}, {0.11966, "Viewmodel.Small"}, {0.23932, "wfoly_plr_sn_kilo98_reload_empty_03"}, {0.29915, "Viewmodel.Small"}, {0.35043, "wfoly_plr_sn_kilo98_reload_empty_04"}, {0.39316, "Viewmodel.Small"}, {0.47863, "Viewmodel.Small"}, {0.48718, "wfoly_plr_sn_kilo98_reload_empty_045"}, {0.50427, "Viewmodel.Medium"}, {0.59829, "Viewmodel.Small"}, {0.64103, "wfoly_plr_sn_kilo98_reload_empty_05"}, {0.7265, "wfoly_plr_sn_kilo98_reload_empty_06"}, {0.74359, "Viewmodel.Small"}, {0.76068, "Viewmodel.Medium"}, {0.88034, "wfoly_plr_sn_kilo98_reload_empty_07"}},
	["reload_empty_fast"] = {{0, "wfoly_plr_sn_kilo98_reload_empty_fast_02"}, {0, "wfoly_plr_sn_kilo98_reload_empty_fast_01"}, {0.15663, "Viewmodel.Small"}, {0.42169, "Viewmodel.Small"}, {0.42169, "wfoly_plr_sn_kilo98_reload_empty_fast_03"}, {0.54217, "Viewmodel.Small"}, {0.56627, "wfoly_plr_sn_kilo98_reload_empty_fast_035"}, {0.57831, "Viewmodel.Medium"}, {0.66265, "wfoly_plr_sn_kilo98_reload_empty_fast_04"}, {0.71084, "wfoly_plr_sn_kilo98_reload_empty_fast_05"}, {0.73494, "Viewmodel.Small"}, {0.75904, "Viewmodel.Medium"}},
	["reload_end"] = {{0.15, "wfoly_plr_sn_kilo98_reload_scope_end_01"}, {0.2, "wfoly_plr_sn_kilo98_reload_scope_end_02"}, {0.3, "Viewmodel.Medium"}, {0.625, "wfoly_plr_sn_kilo98_reload_scope_end_03"}},
	["reload_end_fast"] = {{0.21429, "wfoly_plr_sn_kilo98_reload_scope_end_01"}, {0.28571, "wfoly_plr_sn_kilo98_reload_scope_end_02"}, {0.35714, "Viewmodel.Medium"}, {0.67857, "wfoly_plr_sn_kilo98_reload_scope_end_03"}},
	["reload_fast"] = {{0.06024, "wfoly_plr_sn_kilo98_reload_fast_01"}, {0.12048, "Viewmodel.Small"}, {0.13253, "wfoly_plr_sn_kilo98_reload_fast_02"}, {0.3253, "wfoly_plr_sn_kilo98_reload_fast_03"}, {0.3253, "Viewmodel.Small"}, {0.48193, "Viewmodel.Small"}, {0.48193, "wfoly_plr_sn_kilo98_reload_fast_035"}, {0.63855, "Viewmodel.Small"}, {0.75904, "wfoly_plr_sn_kilo98_reload_fast_04"}, {0.75904, "Viewmodel.Medium"}, {0.78313, "wfoly_plr_sn_kilo98_reload_fast_05"}, {0.86747, "wfoly_plr_sn_kilo98_reload_fast_06"}},
	["reload_loop"] = {{0.05, "wfoly_plr_sn_kilo98_reload_scope_loop_01"}, {0.7, "Viewmodel.Small"}},
	["reload_loop_fast"] = {{0.06667, "wfoly_plr_sn_kilo98_reload_scope_loop_fast_01"}, {0.13333, "Viewmodel.Small"}, {0.6, "Viewmodel.Small"}},
	["reload_start"] = {{0.03509, "wfoly_plr_sn_kilo98_reload_scope_start_01"}, {0.15789, "wfoly_plr_sn_kilo98_reload_scope_start_02"}, {0.26316, "Viewmodel.Medium"}, {0.45614, "wfoly_plr_sn_kilo98_reload_scope_start_03"}, {0.47368, "wfoly_plr_sn_kilo98_reload_scope_start_04"}, {0.66667, "Viewmodel.Small"}, {0.82456, "Viewmodel.Small"}},
	["reload_start_fast"] = {{0.02381, "wfoly_plr_sn_kilo98_reload_scope_start_01"}, {0.09524, "wfoly_plr_sn_kilo98_reload_scope_start_02"}, {0.21429, "Viewmodel.Medium"}, {0.54762, "wfoly_plr_sn_kilo98_reload_scope_start_03"}, {0.57143, "wfoly_plr_sn_kilo98_reload_scope_start_04"}, {0.64286, "Viewmodel.Small"}, {0.80952, "Viewmodel.Small"}},
})

