-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_falpha.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_falpha", {
	["ads_in"] = {{0.3, "weap_ar_falpha_ads_up"}},
	["ads_out"] = {{0.16667, "weap_ar_falpha_ads_down"}},
	["draw"] = {{0.04167, "wfoly_plr_ar_falpha_raise_01"}, {0.75, "Viewmodel.Small"}},
	["draw_first"] = {{0.01887, "wfoly_plr_ar_falpha_raise_first_01"}, {0.30189, "Viewmodel.Small"}, {0.5283, "Viewmodel.Medium"}, {0.77358, "Viewmodel.Small"}},
	["holster"] = {{0.05, "wfoly_plr_ar_falpha_drop_01"}, {0.35, "Viewmodel.Small"}},
	["hybrid_toggle_off"] = {{0.12121, "Flipsight.Down"}, {0.48485, "Viewmodel.Small"}},
	["hybrid_toggle_on"] = {{0.12903, "Flipsight.Up"}, {0.51613, "Viewmodel.Small"}},
	["inspect"] = {{0, "wfoly_plr_ar_falpha_inspect_01"}, {0.09091, "Viewmodel.Small"}, {0.26623, "wfoly_plr_ar_falpha_inspect_02"}, {0.46104, "wfoly_plr_ar_falpha_inspect_03"}, {0.50649, "Viewmodel.Small"}, {0.64935, "wfoly_plr_ar_falpha_inspect_04"}, {0.81818, "wfoly_plr_ar_falpha_inspect_05"}, {0.8961, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.0119, "wfoly_plr_ar_falpha_reload_01"}, {0.2381, "wfoly_plr_ar_falpha_reload_02"}, {0.2619, "Viewmodel.Small"}, {0.30952, "Viewmodel.Small"}, {0.41667, "wfoly_plr_ar_falpha_reload_03"}, {0.46429, "Viewmodel.Small"}, {0.5119, "wfoly_plr_ar_falpha_reload_04"}, {0.54762, "Viewmodel.Medium"}, {0.63095, "wfoly_plr_ar_falpha_reload_05"}, {0.84524, "Viewmodel.Small"}},
	["reload_empty"] = {{0, "wfoly_plr_ar_falpha_reload_empty_01"}, {0.10309, "wfoly_plr_ar_falpha_reload_empty_02"}, {0.1134, "Viewmodel.Small"}, {0.12371, "Viewmodel.Small"}, {0.12371, "MW_MagazineDrop.AR.Metal"}, {0.39175, "wfoly_plr_ar_falpha_reload_empty_03"}, {0.4433, "Viewmodel.Small"}, {0.49485, "Viewmodel.Medium"}, {0.63918, "wfoly_plr_ar_falpha_reload_empty_04"}, {0.64948, "Viewmodel.Small"}, {0.68041, "Viewmodel.Medium"}, {0.76289, "Viewmodel.Large"}, {0.79381, "wfoly_plr_ar_falpha_reload_empty_05"}, {0.87629, "Viewmodel.Small"}},
	["reload_empty_fast"] = {{0.01316, "wfoly_plr_ar_falpha_reload_empty_fast_01"}, {0.10526, "Viewmodel.Small"}, {0.11842, "wfoly_plr_ar_falpha_reload_empty_fast_02"}, {0.13158, "Viewmodel.Small"}, {0.13158, "MW_MagazineDrop.AR.Metal"}, {0.34211, "Viewmodel.Small"}, {0.34211, "wfoly_plr_ar_falpha_reload_empty_fast_03"}, {0.40789, "Viewmodel.Medium"}, {0.48684, "wfoly_plr_ar_falpha_reload_empty_fast_04"}, {0.57895, "wfoly_plr_ar_falpha_reload_empty_fast_05"}, {0.59211, "Viewmodel.Small"}, {0.61842, "Viewmodel.Medium"}, {0.69737, "Viewmodel.Small"}, {0.78947, "wfoly_plr_ar_falpha_reload_empty_fast_06"}, {0.84211, "Viewmodel.Small"}},
	["reload_empty_xmag"] = {{0, "wfoly_plr_ar_falpha_reload_empty_xmag_01"}, {0.06579, "wfoly_plr_ar_falpha_reload_empty_xmag_03"}, {0.14474, "Viewmodel.Small"}, {0.15789, "Viewmodel.Small"}, {0.15789, "MW_MagazineDrop.AR.Metal"}, {0.48684, "wfoly_plr_ar_falpha_reload_empty_xmag_04"}, {0.56579, "Viewmodel.Small"}, {0.63158, "Viewmodel.Medium"}, {0.67105, "wfoly_plr_ar_falpha_reload_empty_xmag_05"}, {0.81579, "wfoly_plr_ar_falpha_reload_empty_xmag_06"}, {0.82895, "Viewmodel.Small"}, {0.86842, "Viewmodel.Medium"}, {0.96053, "Viewmodel.Small"}, {0.98684, "Viewmodel.Small"}},
	["reload_empty_xmag2"] = {{0, "wfoly_plr_ar_falpha_reload_empty_xmag_01"}, {0.05155, "wfoly_plr_ar_falpha_reload_empty_xmag_03"}, {0.1134, "Viewmodel.Small"}, {0.12371, "Viewmodel.Small"}, {0.12371, "MW_MagazineDrop.AR.Metal"}, {0.38144, "wfoly_plr_ar_falpha_reload_empty_xmag_04"}, {0.4433, "Viewmodel.Small"}, {0.49485, "Viewmodel.Medium"}, {0.52577, "wfoly_plr_ar_falpha_reload_empty_xmag_05"}, {0.63918, "wfoly_plr_ar_falpha_reload_empty_xmag_06"}, {0.64948, "Viewmodel.Small"}, {0.68041, "Viewmodel.Medium"}, {0.75258, "Viewmodel.Small"}, {0.8866, "Viewmodel.Small"}},
	["reload_empty_xmag2_fast"] = {{0, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_01"}, {0.06579, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_03"}, {0.10526, "Viewmodel.Small"}, {0.13158, "Viewmodel.Small"}, {0.13158, "MW_MagazineDrop.AR.Metal"}, {0.31579, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_04"}, {0.34211, "Viewmodel.Small"}, {0.40789, "Viewmodel.Medium"}, {0.57895, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_05"}, {0.59211, "Viewmodel.Small"}, {0.61842, "Viewmodel.Medium"}, {0.69737, "Viewmodel.Small"}, {0.78947, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_06"}, {0.85526, "Viewmodel.Small"}},
	["reload_empty_xmag_fast"] = {{0, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_01"}, {0.06579, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_03"}, {0.10526, "Viewmodel.Small"}, {0.13158, "Viewmodel.Small"}, {0.13158, "MW_MagazineDrop.AR.Metal"}, {0.31579, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_04"}, {0.34211, "Viewmodel.Small"}, {0.40789, "Viewmodel.Medium"}, {0.57895, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_05"}, {0.59211, "Viewmodel.Small"}, {0.61842, "Viewmodel.Medium"}, {0.69737, "Viewmodel.Small"}, {0.78947, "wfoly_plr_ar_falpha_reload_empty_xmag_fast_06"}, {0.85526, "Viewmodel.Small"}},
	["reload_fast"] = {{0.01563, "wfoly_plr_ar_falpha_reload_fast_01"}, {0.20313, "wfoly_plr_ar_falpha_reload_fast_02"}, {0.21875, "Viewmodel.Small"}, {0.26563, "wfoly_plr_ar_falpha_reload_fast_03"}, {0.29688, "Viewmodel.Small"}, {0.40625, "wfoly_plr_ar_falpha_reload_fast_04"}, {0.45313, "Viewmodel.Small"}, {0.53125, "Viewmodel.Medium"}, {0.73438, "wfoly_plr_ar_falpha_reload_fast_05"}, {0.84375, "Viewmodel.Small"}},
	["semi_off"] = {{0.16667, "weap_falpha_selector_off"}, {0.36667, "Viewmodel.Small"}},
	["semi_on"] = {{0.16667, "weap_falpha_selector_on"}, {0.26667, "Viewmodel.Small"}},
})

