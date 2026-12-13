-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_m1911.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_m1911", {
	["ads_in"] = {{0.3, "weap_pi_mike1911_ads_up"}},
	["ads_out"] = {{0.13636, "weap_pi_mike1911_ads_down"}},
	["draw"] = {{0.05, "wfoly_plr_pi_mike1911_raise_01"}},
	["draw_first"] = {{0.02564, "wfoly_plr_pi_mike1911_first_raise_01"}, {0.25641, "wfoly_plr_pi_mike1911_first_raise_02"}, {0.25641, "Viewmodel.Small"}, {0.30769, "wfoly_plr_pi_mike1911_first_raise_03"}, {0.53846, "wfoly_plr_pi_mike1911_first_raise_04"}, {0.53846, "Viewmodel.Medium"}},
	["holster"] = {{0.09091, "wfoly_plr_pi_mike1911_drop_01"}},
	["inspect"] = {{0.00714, "wfoly_plr_pi_mike1911_inspect_01"}, {0.26429, "wfoly_plr_pi_mike1911_inspect_02"}, {0.44286, "wfoly_plr_pi_mike1911_inspect_03"}, {0.48571, "Viewmodel.Small"}, {0.80714, "wfoly_plr_pi_mike1911_inspect_04"}, {0.84286, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.03509, "wfoly_plr_pi_mike1911_reload_01"}, {0.22807, "Viewmodel.Small"}, {0.26316, "wfoly_plr_pi_mike1911_reload_02"}, {0.42105, "wfoly_plr_pi_mike1911_reload_03"}, {0.4386, "Viewmodel.Small"}, {0.54386, "wfoly_plr_pi_mike1911_reload_035"}, {0.54386, "Viewmodel.Medium"}, {0.59649, "wfoly_plr_pi_mike1911_reload_04"}},
	["reload_empty"] = {{0.03333, "wfoly_plr_pi_mike1911_reload_empty_01"}, {0.13333, "Viewmodel.Small"}, {0.15, "wfoly_plr_pi_mike1911_reload_empty_02"}, {0.2, "MW_MagazineDrop.SMG.Metal"}, {0.35, "Viewmodel.Small"}, {0.35, "wfoly_plr_pi_mike1911_reload_empty_03"}, {0.45, "Viewmodel.Medium"}, {0.45, "wfoly_plr_pi_mike1911_reload_empty_035"}, {0.55, "wfoly_plr_pi_mike1911_reload_empty_04"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_05"}, {0.63333, "Viewmodel.Small"}},
	["reload_empty_fast"] = {{0.02222, "wfoly_plr_pi_mike1911_reload_empty_fast_01"}, {0.15556, "wfoly_plr_pi_mike1911_reload_empty_fast_02"}, {0.17778, "Viewmodel.Small"}, {0.22222, "MW_MagazineDrop.SMG.Metal"}, {0.31111, "wfoly_plr_pi_mike1911_reload_empty_fast_03"}, {0.35556, "wfoly_plr_pi_mike1911_reload_empty_fast_04"}, {0.42222, "Viewmodel.Medium"}, {0.57778, "Viewmodel.Small"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_fast_05"}},
	["reload_empty_mmag"] = {{0.03333, "wfoly_plr_pi_mike1911_reload_empty_01"}, {0.13333, "Viewmodel.Small"}, {0.15, "wfoly_plr_pi_mike1911_reload_empty_02"}, {0.2, "MW_MagazineDrop.SMG.Metal"}, {0.35, "Viewmodel.Small"}, {0.35, "wfoly_plr_pi_mike1911_reload_empty_03"}, {0.45, "Viewmodel.Medium"}, {0.45, "wfoly_plr_pi_mike1911_reload_empty_035"}, {0.55, "wfoly_plr_pi_mike1911_reload_empty_04"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_05"}, {0.63333, "Viewmodel.Small"}},
	["reload_empty_mmag_fast"] = {{0.02222, "wfoly_plr_pi_mike1911_reload_empty_fast_01"}, {0.15556, "wfoly_plr_pi_mike1911_reload_empty_fast_02"}, {0.17778, "Viewmodel.Small"}, {0.22222, "MW_MagazineDrop.SMG.Metal"}, {0.31111, "wfoly_plr_pi_mike1911_reload_empty_fast_03"}, {0.35556, "wfoly_plr_pi_mike1911_reload_empty_fast_04"}, {0.42222, "Viewmodel.Medium"}, {0.57778, "Viewmodel.Small"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_fast_05"}},
	["reload_empty_xmag"] = {{0.03333, "wfoly_plr_pi_mike1911_reload_empty_01"}, {0.13333, "Viewmodel.Small"}, {0.15, "wfoly_plr_pi_mike1911_reload_empty_02"}, {0.2, "MW_MagazineDrop.SMG.Metal"}, {0.35, "Viewmodel.Small"}, {0.35, "wfoly_plr_pi_mike1911_reload_empty_03"}, {0.45, "Viewmodel.Medium"}, {0.45, "wfoly_plr_pi_mike1911_reload_empty_035"}, {0.55, "wfoly_plr_pi_mike1911_reload_empty_04"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_05"}, {0.63333, "Viewmodel.Small"}},
	["reload_empty_xmag_fast"] = {{0.02222, "wfoly_plr_pi_mike1911_reload_empty_fast_01"}, {0.15556, "wfoly_plr_pi_mike1911_reload_empty_fast_02"}, {0.17778, "Viewmodel.Small"}, {0.22222, "MW_MagazineDrop.SMG.Metal"}, {0.31111, "wfoly_plr_pi_mike1911_reload_empty_fast_03"}, {0.35556, "wfoly_plr_pi_mike1911_reload_empty_fast_04"}, {0.42222, "Viewmodel.Medium"}, {0.57778, "Viewmodel.Small"}, {0.6, "wfoly_plr_pi_mike1911_reload_empty_fast_05"}},
	["reload_fast"] = {{0.02326, "wfoly_plr_pi_mike1911_reload_fast_01"}, {0.18605, "Viewmodel.Small"}, {0.18605, "wfoly_plr_pi_mike1911_reload_fast_02"}, {0.23256, "MW_MagazineDrop.SMG.Metal"}, {0.32558, "wfoly_plr_pi_mike1911_reload_fast_03"}, {0.44186, "Viewmodel.Medium"}, {0.46512, "wfoly_plr_pi_mike1911_reload_fast_04"}},
	["reload_mmag"] = {{0.03509, "wfoly_plr_pi_mike1911_reload_01"}, {0.22807, "Viewmodel.Small"}, {0.26316, "wfoly_plr_pi_mike1911_reload_02"}, {0.42105, "wfoly_plr_pi_mike1911_reload_03"}, {0.4386, "Viewmodel.Small"}, {0.54386, "wfoly_plr_pi_mike1911_reload_035"}, {0.54386, "Viewmodel.Medium"}, {0.59649, "wfoly_plr_pi_mike1911_reload_04"}},
	["reload_mmag_fast"] = {{0.02326, "wfoly_plr_pi_mike1911_fast_reload_01"}, {0.18605, "wfoly_plr_pi_mike1911_fast_reload_02"}, {0.18605, "Viewmodel.Small"}, {0.23256, "MW_MagazineDrop.SMG.Metal"}, {0.32558, "wfoly_plr_pi_mike1911_fast_reload_03"}, {0.44186, "Viewmodel.Medium"}, {0.46512, "wfoly_plr_pi_mike1911_fast_reload_04"}},
	["reload_xmag"] = {{0.03509, "wfoly_plr_pi_mike1911_reload_01"}, {0.22807, "Viewmodel.Small"}, {0.26316, "wfoly_plr_pi_mike1911_reload_02"}, {0.42105, "wfoly_plr_pi_mike1911_reload_03"}, {0.4386, "Viewmodel.Small"}, {0.54386, "wfoly_plr_pi_mike1911_reload_035"}, {0.54386, "Viewmodel.Medium"}, {0.59649, "wfoly_plr_pi_mike1911_reload_04"}},
	["reload_xmag_fast"] = {{0.02326, "wfoly_plr_pi_mike1911_reload_fast_01"}, {0.18605, "Viewmodel.Small"}, {0.18605, "wfoly_plr_pi_mike1911_reload_fast_02"}, {0.23256, "MW_MagazineDrop.SMG.Metal"}, {0.32558, "wfoly_plr_pi_mike1911_reload_fast_03"}, {0.44186, "Viewmodel.Medium"}, {0.46512, "wfoly_plr_pi_mike1911_reload_fast_04"}},
})

