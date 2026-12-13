-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_m9.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_m9", {
	["ads_in"] = {{0.3, "weap_pi_mike9_ads_up"}},
	["ads_out"] = {{0.14286, "weap_pi_mike9_ads_down"}},
	["draw"] = {{0, "wfoly_plr_pi_mike9_raise_01"}},
	["draw_first"] = {{0.02857, "wfoly_plr_pi_mike9_raise_first_01"}, {0.34286, "wfoly_plr_pi_mike9_raise_first_02"}, {0.4, "Viewmodel.Medium"}, {0.45714, "wfoly_plr_pi_mike9_raise_first_03"}},
	["holster"] = {{0, "wfoly_plr_pi_mike9_drop_01"}},
	["inspect"] = {{0.00714, "wfoly_plr_pi_mike9_inspect_01"}, {0.27143, "wfoly_plr_pi_mike9_inspect_02"}, {0.43571, "wfoly_plr_pi_mike9_inspect_03"}, {0.48571, "Viewmodel.Small"}, {0.7, "wfoly_plr_pi_mike9_inspect_04"}, {0.81429, "wfoly_plr_pi_mike9_inspect_05"}, {0.84286, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.03509, "wfoly_plr_pi_mike9_reload_01"}, {0.17544, "wfoly_plr_pi_mike9_reload_02"}, {0.22807, "Viewmodel.Small"}, {0.40351, "wfoly_plr_pi_mike9_reload_03"}, {0.4386, "Viewmodel.Small"}, {0.50877, "wfoly_plr_pi_mike9_reload_04"}, {0.54386, "Viewmodel.Medium"}, {0.59649, "wfoly_plr_pi_mike9_reload_05"}},
	["reload_empty"] = {{0.01639, "wfoly_plr_pi_mike9_reload_empty_01"}, {0.09836, "Viewmodel.Small"}, {0.11475, "wfoly_plr_pi_mike9_reload_empty_02"}, {0.11475, "MW_MagazineDrop.SMG.Metal"}, {0.14754, "Viewmodel.Medium"}, {0.34426, "wfoly_plr_pi_mike9_reload_empty_03"}, {0.37705, "Viewmodel.Small"}, {0.47541, "Viewmodel.Medium"}, {0.62295, "wfoly_plr_pi_mike9_reload_empty_04"}, {0.63934, "Viewmodel.Small"}, {0.65574, "wfoly_plr_pi_mike9_reload_empty_05"}, {0.68852, "Viewmodel.Large"}},
	["reload_empty_fast"] = {{0, "wfoly_plr_pi_mike9_reload_empty_fast_01"}, {0.15556, "wfoly_plr_pi_mike9_reload_empty_fast_02"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.2, "Viewmodel.Small"}, {0.44444, "wfoly_plr_pi_mike9_reload_empty_fast_03"}, {0.53333, "Viewmodel.Medium"}, {0.62222, "wfoly_plr_pi_mike9_reload_empty_fast_04"}, {0.62222, "Viewmodel.Medium"}, {0.68889, "wfoly_plr_pi_mike9_reload_empty_fast_05"}},
	["reload_empty_xmag"] = {{0.04918, "wfoly_plr_pi_mike9_reload_empty_xmags_01"}, {0.09836, "Viewmodel.Small"}, {0.11475, "MW_MagazineDrop.SMG.Metal"}, {0.11475, "wfoly_plr_pi_mike9_reload_empty_xmags_02"}, {0.14754, "Viewmodel.Medium"}, {0.37705, "Viewmodel.Small"}, {0.37705, "wfoly_plr_pi_mike9_reload_empty_xmags_03"}, {0.47541, "Viewmodel.Medium"}, {0.47541, "wfoly_plr_pi_mike9_reload_empty_xmags_04"}, {0.63934, "Viewmodel.Small"}, {0.65574, "wfoly_plr_pi_mike9_reload_empty_xmags_05"}, {0.68852, "Viewmodel.Large"}},
	["reload_empty_xmag_fast"] = {{0.04444, "wfoly_plr_pi_mike9_reload_empty_fast_xmags_01"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.17778, "wfoly_plr_pi_mike9_reload_empty_fast_xmags_02"}, {0.2, "Viewmodel.Small"}, {0.46667, "wfoly_plr_pi_mike9_reload_empty_fast_xmags_03"}, {0.53333, "Viewmodel.Medium"}, {0.62222, "Viewmodel.Medium"}, {0.64444, "wfoly_plr_pi_mike9_reload_empty_fast_xmags_04"}, {0.66667, "wfoly_plr_pi_mike9_reload_empty_fast_xmags_05"}},
	["reload_empty_xmaglrg"] = {{0.04918, "wfoly_plr_pi_mike9_reload_empty_xmagslrg_01"}, {0.09836, "Viewmodel.Small"}, {0.11475, "MW_MagazineDrop.SMG.Metal"}, {0.11475, "wfoly_plr_pi_mike9_reload_empty_xmagslrg_02"}, {0.14754, "Viewmodel.Medium"}, {0.37705, "wfoly_plr_pi_mike9_reload_empty_xmagslrg_03"}, {0.37705, "Viewmodel.Small"}, {0.47541, "Viewmodel.Medium"}, {0.62295, "wfoly_plr_pi_mike9_reload_empty_xmagslrg_04"}, {0.63934, "Viewmodel.Small"}, {0.67213, "wfoly_plr_pi_mike9_reload_empty_xmagslrg_05"}, {0.68852, "Viewmodel.Large"}},
	["reload_empty_xmaglrg_fast"] = {{0.08889, "wfoly_plr_pi_mike9_reload_empty_fast_xmagslrg_01"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.17778, "wfoly_plr_pi_mike9_reload_empty_fast_xmagslrg_02"}, {0.2, "Viewmodel.Small"}, {0.42222, "wfoly_plr_pi_mike9_reload_empty_fast_xmagslrg_03"}, {0.53333, "Viewmodel.Medium"}, {0.62222, "Viewmodel.Medium"}, {0.64444, "wfoly_plr_pi_mike9_reload_empty_fast_xmagslrg_04"}, {0.66667, "wfoly_plr_pi_mike9_reload_empty_fast_xmagslrg_05"}},
	["reload_fast"] = {{0.02222, "wfoly_plr_pi_mike9_reload_fast_01"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.17778, "wfoly_plr_pi_mike9_reload_fast_02"}, {0.2, "Viewmodel.Small"}, {0.4, "wfoly_plr_pi_mike9_reload_fast_03"}, {0.48889, "wfoly_plr_pi_mike9_reload_fast_04"}, {0.53333, "Viewmodel.Medium"}, {0.62222, "wfoly_plr_pi_mike9_reload_fast_05"}},
	["reload_xmag"] = {{0.03509, "wfoly_plr_pi_mike9_reload_xmags_01"}, {0.15789, "wfoly_plr_pi_mike9_reload_xmags_02"}, {0.22807, "Viewmodel.Small"}, {0.42105, "wfoly_plr_pi_mike9_reload_xmags_03"}, {0.4386, "Viewmodel.Small"}, {0.54386, "Viewmodel.Medium"}, {0.68421, "wfoly_plr_pi_mike9_reload_xmags_04"}},
	["reload_xmag_fast"] = {{0.04444, "wfoly_plr_pi_mike9_reload_fast_xmags_01"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.17778, "wfoly_plr_pi_mike9_reload_fast_xmags_02"}, {0.2, "Viewmodel.Small"}, {0.4, "wfoly_plr_pi_mike9_reload_fast_xmags_03"}, {0.44444, "wfoly_plr_pi_mike9_reload_fast_xmags_04"}, {0.53333, "Viewmodel.Medium"}, {0.62222, "wfoly_plr_pi_mike9_reload_fast_xmags_05"}},
	["reload_xmaglrg"] = {{0, "wfoly_plr_pi_mike9_reload_xmagslrg_01"}, {0.14035, "wfoly_plr_pi_mike9_reload_xmagslrg_02"}, {0.22807, "Viewmodel.Small"}, {0.40351, "wfoly_plr_pi_mike9_reload_xmagslrg_03"}, {0.4386, "Viewmodel.Small"}, {0.4386, "wfoly_plr_pi_mike9_reload_xmagslrg_04"}, {0.54386, "Viewmodel.Medium"}, {0.57895, "wfoly_plr_pi_mike9_reload_xmagslrg_05"}},
	["reload_xmaglrg_fast"] = {{0, "wfoly_plr_pi_mike9_reload_fast_xmagslrg_01"}, {0.15556, "MW_MagazineDrop.SMG.Metal"}, {0.17778, "wfoly_plr_pi_mike9_reload_fast_xmagslrg_02"}, {0.2, "Viewmodel.Small"}, {0.42222, "wfoly_plr_pi_mike9_reload_fast_xmagslrg_03"}, {0.53333, "Viewmodel.Medium"}, {0.57778, "wfoly_plr_pi_mike9_reload_fast_xmagslrg_04"}},
})

