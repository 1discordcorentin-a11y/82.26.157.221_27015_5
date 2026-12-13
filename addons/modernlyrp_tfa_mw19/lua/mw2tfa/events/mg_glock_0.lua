-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_glock.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_glock", {
	["ads_in"] = {{0.3, "weap_pi_golf21_ads_up"}},
	["ads_out"] = {{0.13636, "weap_pi_golf21_ads_down"}},
	["draw"] = {{0.05882, "wfoly_plr_pi_golf21_raise_01"}},
	["draw_first"] = {{0, "wfoly_plr_pi_golf21_first_raise_01"}, {0.25641, "Viewmodel.Small"}, {0.48718, "wfoly_plr_pi_golf21_first_raise_02"}, {0.51282, "Viewmodel.Small"}},
	["holster"] = {{0.09091, "wfoly_plr_pi_golf21_drop_01"}},
	["inspect"] = {{0.00714, "wfoly_plr_pi_golf21_inspect_01"}, {0.26429, "wfoly_plr_pi_golf21_inspect_02"}, {0.44286, "wfoly_plr_pi_golf21_inspect_03"}, {0.48571, "Viewmodel.Small"}, {0.82143, "wfoly_plr_pi_golf21_inspect_04"}, {0.84286, "Viewmodel.Small"}},
	["melee_fatal_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.01754, "wfoly_plr_pi_golf21_reload_01"}, {0.22807, "Viewmodel.Small"}, {0.4386, "wfoly_plr_pi_golf21_reload_02"}, {0.45614, "Viewmodel.Small"}, {0.54386, "wfoly_plr_pi_golf21_reload_025"}, {0.54386, "Viewmodel.Medium"}, {0.64912, "wfoly_plr_pi_golf21_reload_03"}},
	["reload_empty"] = {{0, "wfoly_plr_pi_golf21_reload_empty_01"}, {0.01639, "wfoly_plr_pi_golf21_reload_empty_02"}, {0.09836, "Viewmodel.Small"}, {0.14754, "Viewmodel.Medium"}, {0.19672, "MW_MagazineDrop.SMG.Metal"}, {0.29508, "wfoly_plr_pi_golf21_reload_empty_03"}, {0.31148, "Viewmodel.Small"}, {0.40984, "Viewmodel.Medium"}, {0.40984, "wfoly_plr_pi_golf21_reload_empty_035"}, {0.4918, "wfoly_plr_pi_golf21_reload_empty_04"}, {0.57377, "wfoly_plr_pi_golf21_reload_empty_05"}, {0.63934, "Viewmodel.Large"}, {0.70492, "wfoly_plr_pi_golf21_reload_empty_06"}},
	["reload_empty_fast"] = {{0, "wfoly_plr_pi_golf21_reload_empty_fast_01"}, {0.14583, "Viewmodel.Small"}, {0.1875, "MW_MagazineDrop.SMG.Metal"}, {0.375, "Viewmodel.Small"}, {0.39583, "wfoly_plr_pi_golf21_reload_empty_fast_02"}, {0.45833, "Viewmodel.Medium"}, {0.45833, "wfoly_plr_pi_golf21_reload_empty_fast_025"}, {0.52083, "wfoly_plr_pi_golf21_reload_empty_fast_03"}, {0.54167, "Viewmodel.Small"}, {0.5625, "Viewmodel.Medium"}, {0.66667, "wfoly_plr_pi_golf21_reload_empty_fast_04"}},
	["reload_empty_xmag"] = {{0, "wfoly_plr_pi_golf21_reload_empty_01"}, {0.03125, "wfoly_plr_pi_golf21_reload_empty_02"}, {0.09375, "Viewmodel.Small"}, {0.14063, "Viewmodel.Medium"}, {0.1875, "MW_MagazineDrop.SMG.Metal"}, {0.28125, "wfoly_plr_pi_golf21_reload_empty_03"}, {0.29688, "Viewmodel.Small"}, {0.39063, "Viewmodel.Medium"}, {0.39063, "wfoly_plr_pi_golf21_reload_empty_035"}, {0.46875, "wfoly_plr_pi_golf21_reload_empty_04"}, {0.54688, "wfoly_plr_pi_golf21_reload_empty_05"}, {0.67188, "Viewmodel.Large"}, {0.71875, "wfoly_plr_pi_golf21_reload_empty_06"}},
	["reload_empty_xmag_fast"] = {{0, "wfoly_pi_golf21_reload_empty_fast_01"}, {0.14583, "Viewmodel.Small"}, {0.1875, "MW_MagazineDrop.SMG.Metal"}, {0.375, "Viewmodel.Small"}, {0.39583, "wfoly_pi_golf21_reload_empty_fast_02"}, {0.45833, "Viewmodel.Medium"}, {0.45833, "wfoly_pi_golf21_reload_empty_fast_025"}, {0.54167, "Viewmodel.Small"}, {0.54167, "wfoly_pi_golf21_reload_empty_fast_03"}, {0.5625, "Viewmodel.Medium"}, {0.66667, "wfoly_pi_golf21_reload_empty_fast_04"}},
	["reload_empty_xmaglrg"] = {{0, "wfoly_plr_pi_golf21_reload_empty_01"}, {0.03125, "wfoly_plr_pi_golf21_reload_empty_02"}, {0.09375, "Viewmodel.Small"}, {0.14063, "Viewmodel.Medium"}, {0.1875, "MW_MagazineDrop.SMG.Metal"}, {0.28125, "wfoly_plr_pi_golf21_reload_empty_03"}, {0.29688, "Viewmodel.Small"}, {0.39063, "Viewmodel.Medium"}, {0.39063, "wfoly_plr_pi_golf21_reload_empty_035"}, {0.46875, "wfoly_plr_pi_golf21_reload_empty_04"}, {0.54688, "wfoly_plr_pi_golf21_reload_empty_05"}, {0.67188, "Viewmodel.Large"}, {0.71875, "wfoly_plr_pi_golf21_reload_empty_06"}},
	["reload_empty_xmaglrg_fast"] = {{0, "wfoly_pi_golf21_reload_empty_fast_01"}, {0.14583, "Viewmodel.Small"}, {0.1875, "MW_MagazineDrop.SMG.Metal"}, {0.375, "Viewmodel.Small"}, {0.39583, "wfoly_pi_golf21_reload_empty_fast_02"}, {0.45833, "Viewmodel.Medium"}, {0.45833, "wfoly_pi_golf21_reload_empty_fast_025"}, {0.54167, "Viewmodel.Small"}, {0.54167, "wfoly_pi_golf21_reload_empty_fast_03"}, {0.5625, "Viewmodel.Medium"}, {0.66667, "wfoly_pi_golf21_reload_empty_fast_04"}},
	["reload_fast"] = {{0, "wfoly_plr_pi_golf21_reload_fast_01"}, {0.14894, "Viewmodel.Small"}, {0.23404, "MW_MagazineDrop.SMG.Metal"}, {0.3617, "wfoly_plr_pi_golf21_reload_fast_02"}, {0.38298, "Viewmodel.Small"}, {0.46809, "wfoly_plr_pi_golf21_reload_fast_025"}, {0.46809, "Viewmodel.Medium"}, {0.59574, "wfoly_plr_pi_golf21_reload_fast_03"}},
	["reload_xmag"] = {{0.01695, "wfoly_plr_pi_golf21_reload_01"}, {0.22034, "Viewmodel.Small"}, {0.42373, "wfoly_plr_pi_golf21_reload_02"}, {0.44068, "Viewmodel.Small"}, {0.50847, "wfoly_plr_pi_golf21_reload_025"}, {0.50847, "Viewmodel.Medium"}, {0.69492, "wfoly_plr_pi_golf21_reload_03"}},
	["reload_xmag_fast"] = {{0, "wfoly_plr_pi_golf21_reload_fast_01"}, {0.14894, "Viewmodel.Small"}, {0.23404, "MW_MagazineDrop.SMG.Metal"}, {0.3617, "wfoly_plr_pi_golf21_reload_fast_02"}, {0.38298, "Viewmodel.Small"}, {0.46809, "wfoly_plr_pi_golf21_reload_fast_025"}, {0.46809, "Viewmodel.Medium"}, {0.61702, "wfoly_plr_pi_golf21_reload_fast_03"}},
	["reload_xmaglrg"] = {{0.01695, "wfoly_plr_pi_golf21_reload_01"}, {0.22034, "Viewmodel.Small"}, {0.42373, "wfoly_plr_pi_golf21_reload_02"}, {0.44068, "Viewmodel.Small"}, {0.50847, "wfoly_plr_pi_golf21_reload_025"}, {0.50847, "Viewmodel.Medium"}, {0.69492, "wfoly_plr_pi_golf21_reload_03"}},
	["reload_xmaglrg_fast"] = {{0, "wfoly_plr_pi_golf21_reload_fast_01"}, {0.14894, "Viewmodel.Small"}, {0.23404, "MW_MagazineDrop.SMG.Metal"}, {0.3617, "wfoly_plr_pi_golf21_reload_fast_02"}, {0.38298, "Viewmodel.Small"}, {0.46809, "wfoly_plr_pi_golf21_reload_fast_025"}, {0.46809, "Viewmodel.Medium"}, {0.61702, "wfoly_plr_pi_golf21_reload_fast_03"}},
})

