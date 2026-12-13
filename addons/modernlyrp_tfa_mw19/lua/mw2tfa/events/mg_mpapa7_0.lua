-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_mpapa7.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_mpapa7", {
	["ads_in"] = {{0.3, "weap_sm_mpapa7_ads_up"}},
	["ads_out"] = {{0.3, "weap_sm_mpapa7_ads_down"}},
	["draw"] = {{0.04167, "wfoly_plr_sm_mpapa7_raise_01"}, {0.58333, "Viewmodel.Medium"}},
	["draw_first"] = {{0.02857, "wfoly_plr_sm_mpapa7_raise_first_01"}, {0.34286, "wfoly_plr_sm_mpapa7_raise_first_02"}, {0.45714, "Viewmodel.Large"}, {0.48571, "Viewmodel.Large"}, {0.68571, "wfoly_plr_sm_mpapa7_raise_first_03"}, {0.82857, "Viewmodel.Small"}},
	["holster"] = {{0.07143, "wfoly_plr_sm_mpapa7_drop_01"}},
	["inspect"] = {{0.01429, "wfoly_plr_sm_mpapa7_inspect_01"}, {0.23571, "wfoly_plr_sm_mpapa7_inspect_02"}, {0.4, "wfoly_plr_sm_mpapa7_inspect_03"}, {0.56429, "wfoly_plr_sm_mpapa7_inspect_04"}, {0.77143, "wfoly_plr_sm_mpapa7_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.01471, "wfoly_plr_sm_mpapa7_reload_01"}, {0.17647, "wfoly_plr_sm_mpapa7_reload_02"}, {0.23529, "wfoly_plr_sm_mpapa7_reload_03"}, {0.27941, "Viewmodel.Medium"}, {0.33824, "wfoly_plr_sm_mpapa7_reload_04"}, {0.38235, "Viewmodel.Large"}, {0.52941, "wfoly_plr_sm_mpapa7_reload_05"}, {0.52941, "Viewmodel.Medium"}, {0.63235, "wfoly_plr_sm_mpapa7_reload_055"}, {0.64706, "Viewmodel.Large"}, {0.75, "wfoly_plr_sm_mpapa7_reload_06"}, {0.91176, "Viewmodel.Large"}},
	["reload_empty"] = {{0.01429, "wfoly_plr_sm_mpapa7_reload_empty_01"}, {0.15714, "wfoly_plr_sm_mpapa7_reload_empty_02"}, {0.21429, "Viewmodel.Large"}, {0.21429, "MW_MagazineDrop.SMG.Metal"}, {0.38571, "wfoly_plr_sm_mpapa7_reload_empty_03"}, {0.4, "Viewmodel.Medium"}, {0.54286, "wfoly_plr_sm_mpapa7_reload_empty_035"}, {0.54286, "Viewmodel.Large"}, {0.6, "wfoly_plr_sm_mpapa7_reload_empty_04"}, {0.65714, "wfoly_plr_sm_mpapa7_reload_empty_05"}, {0.67143, "Viewmodel.Medium"}, {0.81429, "wfoly_plr_sm_mpapa7_reload_empty_06"}, {0.91429, "Viewmodel.Medium"}},
	["reload_empty_fast"] = {{0.01667, "wfoly_plr_sm_mpapa7_reload_empty_fast_01"}, {0.15, "wfoly_plr_sm_mpapa7_reload_empty_fast_02"}, {0.18333, "Viewmodel.Small"}, {0.21667, "MW_MagazineDrop.SMG.Metal"}, {0.36667, "Viewmodel.Small"}, {0.4, "wfoly_plr_sm_mpapa7_reload_empty_fast_03"}, {0.53333, "wfoly_plr_sm_mpapa7_reload_empty_fast_035"}, {0.53333, "Viewmodel.Large"}, {0.66667, "wfoly_plr_sm_mpapa7_reload_empty_fast_04"}, {0.68333, "Viewmodel.Large"}, {0.7, "wfoly_plr_sm_mpapa7_reload_empty_fast_05"}},
	["reload_empty_xmag"] = {{0.01429, "wfoly_plr_sm_mpapa7_reload_empty_xmag_01"}, {0.15714, "wfoly_plr_sm_mpapa7_reload_empty_xmag_02"}, {0.21429, "Viewmodel.Large"}, {0.21429, "MW_MagazineDrop.SMG.Metal"}, {0.28571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_03"}, {0.4, "Viewmodel.Medium"}, {0.48571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_04"}, {0.54286, "wfoly_plr_sm_mpapa7_reload_empty_xmag_045"}, {0.54286, "Viewmodel.Large"}, {0.65714, "wfoly_plr_sm_mpapa7_reload_empty_xmag_05"}, {0.67143, "Viewmodel.Medium"}, {0.68571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_06"}, {0.91429, "Viewmodel.Medium"}},
	["reload_empty_xmag2"] = {{0.01429, "wfoly_plr_sm_mpapa7_reload_empty_xmag_01"}, {0.15714, "wfoly_plr_sm_mpapa7_reload_empty_xmag_02"}, {0.21429, "Viewmodel.Large"}, {0.21429, "MW_MagazineDrop.SMG.Metal"}, {0.28571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_03"}, {0.4, "Viewmodel.Medium"}, {0.48571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_04"}, {0.54286, "wfoly_plr_sm_mpapa7_reload_empty_xmag_045"}, {0.54286, "Viewmodel.Large"}, {0.65714, "wfoly_plr_sm_mpapa7_reload_empty_xmag_05"}, {0.67143, "Viewmodel.Medium"}, {0.68571, "wfoly_plr_sm_mpapa7_reload_empty_xmag_06"}, {0.91429, "Viewmodel.Medium"}},
	["reload_fast"] = {{0, "wfoly_plr_sm_mpapa7_reload_fast_01"}, {0.18182, "MW_MagazineDrop.SMG.Metal"}, {0.2, "Viewmodel.Small"}, {0.23636, "wfoly_plr_sm_mpapa7_reload_fast_02"}, {0.43636, "Viewmodel.Small"}, {0.54545, "wfoly_plr_sm_mpapa7_reload_fast_03"}, {0.61818, "wfoly_plr_sm_mpapa7_reload_fast_035"}, {0.61818, "Viewmodel.Large"}, {0.76364, "wfoly_plr_sm_mpapa7_reload_fast_04"}, {0.89091, "Viewmodel.Small"}},
	["reload_fast_xmag"] = {{0, "wfoly_plr_sm_mpapa7_reload_fast_xmag_01"}, {0.12727, "wfoly_plr_sm_mpapa7_reload_fast_xmag_02"}, {0.12727, "MW_MagazineDrop.SMG.Metal"}, {0.2, "Viewmodel.Medium"}, {0.41818, "wfoly_plr_sm_mpapa7_reload_fast_xmag_03"}, {0.45455, "Viewmodel.Small"}, {0.56364, "Viewmodel.Large"}, {0.6, "wfoly_plr_sm_mpapa7_reload_fast_xmag_035"}, {0.72727, "wfoly_plr_sm_mpapa7_reload_fast_xmag_04"}, {0.90909, "Viewmodel.Small"}},
	["reload_fast_xmag2"] = {{0, "wfoly_plr_sm_mpapa7_reload_fast_xmag_01"}, {0.12727, "wfoly_plr_sm_mpapa7_reload_fast_xmag_02"}, {0.12727, "MW_MagazineDrop.SMG.Metal"}, {0.2, "Viewmodel.Medium"}, {0.41818, "wfoly_plr_sm_mpapa7_reload_fast_xmag_03"}, {0.45455, "Viewmodel.Small"}, {0.56364, "Viewmodel.Large"}, {0.6, "wfoly_plr_sm_mpapa7_reload_fast_xmag_035"}, {0.72727, "wfoly_plr_sm_mpapa7_reload_fast_xmag_04"}, {0.90909, "Viewmodel.Small"}},
	["reload_xmag"] = {{0.01471, "wfoly_plr_sm_mpapa7_reload_xmag_01"}, {0.17647, "wfoly_plr_sm_mpapa7_reload_xmag_02"}, {0.27941, "Viewmodel.Medium"}, {0.29412, "wfoly_plr_sm_mpapa7_reload_xmag_03"}, {0.45588, "wfoly_plr_sm_mpapa7_reload_xmag_04"}, {0.55882, "Viewmodel.Medium"}, {0.66176, "Viewmodel.Large"}, {0.66176, "wfoly_plr_sm_mpapa7_reload_xmag_045"}, {0.72059, "wfoly_plr_sm_mpapa7_reload_xmag_05"}, {0.91176, "Viewmodel.Large"}},
	["reload_xmag2"] = {{0.01471, "wfoly_plr_sm_mpapa7_reload_xmag_01"}, {0.17647, "wfoly_plr_sm_mpapa7_reload_xmag_02"}, {0.27941, "Viewmodel.Medium"}, {0.29412, "wfoly_plr_sm_mpapa7_reload_xmag_03"}, {0.45588, "wfoly_plr_sm_mpapa7_reload_xmag_04"}, {0.55882, "Viewmodel.Medium"}, {0.66176, "Viewmodel.Large"}, {0.66176, "wfoly_plr_sm_mpapa7_reload_xmag_045"}, {0.72059, "wfoly_plr_sm_mpapa7_reload_xmag_05"}, {0.91176, "Viewmodel.Large"}},
	["semi_off"] = {{0.19048, "weap_mpapa7_selector_off"}, {0.42857, "Viewmodel.Small"}},
	["semi_on"] = {{0.26316, "weap_mpapa7_selector_on"}, {0.47368, "Viewmodel.Small"}},
})

