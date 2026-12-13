-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_papa90.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_papa90", {
	["ads_in"] = {{0.3, "weap_sm_papa90_ads_up"}},
	["ads_out"] = {{0.3, "weap_sm_papa90_ads_up"}},
	["draw"] = {{0.04167, "wfoly_plr_sm_papa90_raise_01"}, {0.41667, "Viewmodel.Small"}},
	["draw_first"] = {{0.02326, "wfoly_plr_sm_papa90_raise_first_01"}, {0.25581, "wfoly_plr_sm_papa90_raise_first_02"}, {0.27907, "Viewmodel.Medium"}, {0.32558, "Viewmodel.Small"}, {0.39535, "wfoly_plr_sm_papa90_raise_first_03"}},
	["holster"] = {{0.05, "wfoly_plr_sm_papa90_drop_01"}},
	["inspect"] = {{0.01299, "wfoly_plr_sm_papa90_inspect_01"}, {0.25325, "wfoly_plr_sm_papa90_inspect_02"}, {0.44805, "wfoly_plr_sm_papa90_inspect_03"}, {0.62987, "wfoly_plr_sm_papa90_inspect_04"}, {0.80519, "wfoly_plr_sm_papa90_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0, "wfoly_plr_sm_papa90_reload_01"}, {0.10638, "wfoly_plr_sm_papa90_reload_02"}, {0.10638, "Viewmodel.Small"}, {0.1383, "Viewmodel.Small"}, {0.19149, "wfoly_plr_sm_papa90_reload_03"}, {0.37234, "wfoly_plr_sm_papa90_reload_04"}, {0.46809, "Viewmodel.Small"}, {0.48936, "wfoly_plr_sm_papa90_reload_05"}, {0.55319, "Viewmodel.Small"}, {0.55319, "wfoly_plr_sm_papa90_reload_055"}, {0.62766, "wfoly_plr_sm_papa90_reload_06"}, {0.65957, "Viewmodel.Medium"}, {0.67021, "wfoly_plr_sm_papa90_reload_07"}, {0.80851, "wfoly_plr_sm_papa90_reload_08"}},
	["reload_empty"] = {{0.03774, "wfoly_plr_sm_papa90_reload_empty_01"}, {0.08491, "Viewmodel.Small"}, {0.09434, "wfoly_plr_sm_papa90_reload_empty_02"}, {0.11321, "Viewmodel.Small"}, {0.18868, "MW_MagazineDrop.AR.Poly"}, {0.18868, "wfoly_plr_sm_papa90_reload_empty_03"}, {0.33019, "wfoly_plr_sm_papa90_reload_empty_04"}, {0.40566, "Viewmodel.Small"}, {0.45283, "wfoly_plr_sm_papa90_reload_empty_05"}, {0.49057, "Viewmodel.Small"}, {0.49057, "wfoly_plr_sm_papa90_reload_empty_055"}, {0.5566, "wfoly_plr_sm_papa90_reload_empty_06"}, {0.58491, "Viewmodel.Medium"}, {0.59434, "wfoly_plr_sm_papa90_reload_empty_07"}, {0.74528, "wfoly_plr_sm_papa90_reload_empty_08"}, {0.75472, "Viewmodel.Medium"}, {0.77358, "Viewmodel.Small"}, {0.85849, "wfoly_plr_sm_papa90_reload_empty_09"}},
	["reload_empty_fast"] = {{0.02381, "wfoly_plr_sm_papa90_reload_empty_fast_01"}, {0.04762, "wfoly_plr_sm_papa90_reload_empty_fast_02"}, {0.11905, "Viewmodel.Small"}, {0.15476, "Viewmodel.Small"}, {0.19048, "MW_MagazineDrop.AR.Poly"}, {0.40476, "wfoly_plr_sm_papa90_reload_empty_fast_03"}, {0.41667, "wfoly_plr_sm_papa90_reload_empty_fast_04"}, {0.4881, "wfoly_plr_sm_papa90_reload_empty_fast_045"}, {0.5119, "Viewmodel.Small"}, {0.52381, "Viewmodel.Small"}, {0.66667, "wfoly_plr_sm_papa90_reload_empty_fast_06"}, {0.70238, "Viewmodel.Small"}, {0.71429, "Viewmodel.Medium"}, {0.79762, "wfoly_plr_sm_papa90_reload_empty_fast_07"}},
	["reload_fast"] = {{0.02703, "wfoly_plr_sm_papa90_reload_fast_01"}, {0.06757, "wfoly_plr_sm_papa90_reload_fast_02"}, {0.10811, "Viewmodel.Small"}, {0.13514, "Viewmodel.Small"}, {0.2027, "wfoly_plr_sm_papa90_reload_fast_03"}, {0.43243, "wfoly_plr_sm_papa90_reload_fast_04"}, {0.44595, "wfoly_plr_sm_papa90_reload_fast_05"}, {0.55405, "Viewmodel.Small"}, {0.56757, "wfoly_plr_sm_papa90_reload_fast_055"}, {0.59459, "Viewmodel.Medium"}, {0.60811, "wfoly_plr_sm_papa90_reload_fast_06"}, {0.78378, "wfoly_plr_sm_papa90_reload_fast_08"}},
	["semi_off"] = {{0.31579, "weap_sm_papa90_selector_off"}, {0.47368, "Viewmodel.Small"}},
	["semi_on"] = {{0.31579, "weap_sm_papa90_selector_on"}, {0.47368, "Viewmodel.Small"}},
})

