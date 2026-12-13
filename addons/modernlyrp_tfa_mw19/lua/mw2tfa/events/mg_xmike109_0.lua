-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_xmike109.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_xmike109", {
	["ads_in"] = {{0.3, "weap_sn_xmike109_ads_up"}},
	["ads_out"] = {{0.3, "weap_sn_xmike109_ads_down"}},
	["draw"] = {{0.05556, "wfoly_plr_sn_xmike109_raise_01"}, {0.61111, "Viewmodel.Medium"}},
	["draw_first"] = {{0.01538, "wfoly_plr_sn_xmike109_raise_first_01"}, {0.27692, "wfoly_plr_sn_xmike109_raise_first_02"}, {0.38462, "Viewmodel.Large"}, {0.46154, "wfoly_plr_sn_xmike109_raise_first_03"}, {0.52308, "Viewmodel.Large"}, {0.56923, "wfoly_plr_sn_xmike109_raise_first_04"}, {0.78462, "Viewmodel.Medium"}},
	["holster"] = {{0.10345, "wfoly_plr_sn_xmike109_drop_01"}},
	["inspect"] = {{0.04225, "wfoly_plr_sn_xmike109_inspect_01"}, {0.12676, "Viewmodel.Medium"}, {0.35915, "wfoly_plr_sn_xmike109_inspect_02"}, {0.42254, "Viewmodel.Small"}, {0.52113, "Viewmodel.Medium"}, {0.61972, "wfoly_plr_sn_xmike109_inspect_03"}, {0.80282, "wfoly_plr_sn_xmike109_inspect_04"}, {0.88028, "Viewmodel.Large"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0, "wfoly_plr_sn_xmike109_reload_01"}, {0.14894, "Viewmodel.Medium"}, {0.19149, "wfoly_plr_sn_xmike109_reload_02"}, {0.24823, "Viewmodel.Small"}, {0.29787, "wfoly_plr_sn_xmike109_reload_03"}, {0.36879, "Viewmodel.Medium"}, {0.50355, "wfoly_plr_sn_xmike109_reload_04"}, {0.57447, "Viewmodel.Medium"}, {0.60993, "wfoly_plr_sn_xmike109_reload_05"}, {0.65957, "wfoly_plr_sn_xmike109_reload_055"}, {0.66667, "Viewmodel.Large"}, {0.75887, "wfoly_plr_sn_xmike109_reload_06"}, {0.89362, "Viewmodel.Medium"}},
	["reload_empty"] = {{0.00559, "wfoly_plr_sn_xmike109_reload_empty_01"}, {0.11732, "Viewmodel.Medium"}, {0.1676, "wfoly_plr_sn_xmike109_reload_empty_02"}, {0.19553, "Viewmodel.Small"}, {0.24022, "wfoly_plr_sn_xmike109_reload_empty_03"}, {0.2905, "Viewmodel.Medium"}, {0.34078, "MW_MagazineDrop.AR.Metal"}, {0.36872, "wfoly_plr_sn_xmike109_reload_empty_04"}, {0.46369, "wfoly_plr_sn_xmike109_reload_empty_05"}, {0.46927, "Viewmodel.Medium"}, {0.53631, "wfoly_plr_sn_xmike109_reload_empty_055"}, {0.5419, "Viewmodel.Large"}, {0.61453, "wfoly_plr_sn_xmike109_reload_empty_06"}, {0.67039, "Viewmodel.Medium"}, {0.71508, "wfoly_plr_sn_xmike109_reload_empty_07"}, {0.77654, "Viewmodel.Large"}, {0.80447, "wfoly_plr_sn_xmike109_reload_empty_08"}, {0.82682, "Viewmodel.Large"}, {0.85475, "wfoly_plr_sn_xmike109_reload_empty_09"}, {0.92179, "Viewmodel.Medium"}},
	["reload_empty_fast"] = {{0.06349, "wfoly_plr_sn_xmike109_reload_empty_fast_01"}, {0.14286, "Viewmodel.Medium"}, {0.15079, "wfoly_plr_sn_xmike109_reload_empty_fast_02"}, {0.19841, "Viewmodel.Medium"}, {0.20635, "MW_MagazineDrop.AR.Metal"}, {0.31746, "wfoly_plr_sn_xmike109_reload_empty_fast_03"}, {0.37302, "Viewmodel.Small"}, {0.39683, "wfoly_plr_sn_xmike109_reload_empty_fast_04"}, {0.46825, "wfoly_plr_sn_xmike109_reload_empty_fast_045"}, {0.47619, "Viewmodel.Medium"}, {0.56349, "wfoly_plr_sn_xmike109_reload_empty_fast_05"}, {0.61905, "Viewmodel.Medium"}, {0.6746, "wfoly_plr_sn_xmike109_reload_empty_fast_06"}, {0.7381, "Viewmodel.Medium"}, {0.76984, "wfoly_plr_sn_xmike109_reload_empty_fast_07"}, {0.80159, "Viewmodel.Large"}, {0.84127, "wfoly_plr_sn_xmike109_reload_empty_fast_08"}, {0.9127, "Viewmodel.Small"}},
	["reload_fast"] = {{0.05435, "wfoly_plr_sn_xmike109_reload_fast_01"}, {0.19565, "Viewmodel.Medium"}, {0.20652, "wfoly_plr_sn_xmike109_reload_fast_02"}, {0.27174, "Viewmodel.Medium"}, {0.28261, "MW_MagazineDrop.AR.Metal"}, {0.45652, "wfoly_plr_sn_xmike109_reload_fast_03"}, {0.51087, "Viewmodel.Small"}, {0.51087, "wfoly_plr_sn_xmike109_reload_fast_04"}, {0.6413, "wfoly_plr_sn_xmike109_reload_fast_045"}, {0.65217, "Viewmodel.Medium"}, {0.65217, "wfoly_plr_sn_xmike109_reload_fast_05"}, {0.80435, "wfoly_plr_sn_xmike109_reload_fast_06"}, {0.84783, "Viewmodel.Medium"}},
})

