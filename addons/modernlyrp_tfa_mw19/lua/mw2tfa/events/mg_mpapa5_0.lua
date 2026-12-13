-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_mpapa5.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_mpapa5", {
	["ads_in"] = {{0.3, "weap_sm_mpapa5_ads_up"}},
	["ads_out"] = {{0.3, "weap_sm_mpapa5_ads_up"}},
	["draw"] = {{0.04762, "wfoly_plr_sm_mpapa5_raise_01"}},
	["draw_first"] = {{0.175, "wfoly_plr_sm_mpapa5_raise_first_01"}, {0.425, "Viewmodel.Large"}, {0.45, "wfoly_plr_sm_mpapa5_raise_first_02"}, {0.65, "wfoly_plr_sm_mpapa5_raise_first_03"}},
	["holster"] = {{0.08333, "wfoly_plr_sm_mpapa5_drop_01"}},
	["inspect"] = {{0.00645, "wfoly_plr_sm_mpapa5_inspect_01"}, {0.25161, "wfoly_plr_sm_mpapa5_inspect_02"}, {0.45161, "wfoly_plr_sm_mpapa5_inspect_03"}, {0.63226, "wfoly_plr_sm_mpapa5_inspect_04"}, {0.81935, "wfoly_plr_sm_mpapa5_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.01087, "wfoly_plr_sm_mpapa5_reload_01"}, {0.06522, "wfoly_plr_sm_mpapa5_reload_02"}, {0.09783, "Viewmodel.Medium"}, {0.25, "wfoly_plr_sm_mpapa5_reload_03"}, {0.32609, "wfoly_plr_sm_mpapa5_reload_04"}, {0.3587, "Viewmodel.Small"}, {0.38043, "wfoly_plr_sm_mpapa5_reload_05"}, {0.51087, "wfoly_plr_sm_mpapa5_reload_06"}, {0.57609, "Viewmodel.Medium"}, {0.57609, "wfoly_plr_sm_mpapa5_reload_065"}, {0.63043, "wfoly_plr_sm_mpapa5_reload_07"}, {0.75, "wfoly_plr_sm_mpapa5_reload_08"}, {0.76087, "wfoly_plr_sm_mpapa5_reload_09"}, {0.76087, "Viewmodel.Large"}, {0.83696, "wfoly_plr_sm_mpapa5_reload_10"}},
	["reload_empty"] = {{0.03261, "wfoly_plr_sm_mpapa5_reload_empty_01"}, {0.06522, "wfoly_plr_sm_mpapa5_reload_empty_02"}, {0.09783, "Viewmodel.Medium"}, {0.17391, "wfoly_plr_sm_mpapa5_reload_empty_03"}, {0.22826, "wfoly_plr_sm_mpapa5_reload_empty_04"}, {0.23913, "Viewmodel.Small"}, {0.28261, "MW_MagazineDrop.SMG.Metal"}, {0.51087, "wfoly_plr_sm_mpapa5_reload_empty_05"}, {0.57609, "Viewmodel.Medium"}, {0.57609, "wfoly_plr_sm_mpapa5_reload_empty_055"}, {0.59783, "wfoly_plr_sm_mpapa5_reload_empty_06"}, {0.68478, "wfoly_plr_sm_mpapa5_reload_empty_07"}, {0.73913, "Viewmodel.Large"}, {0.78261, "Viewmodel.Medium"}, {0.80435, "wfoly_plr_sm_mpapa5_reload_empty_08"}},
	["reload_empty_fast"] = {{0.01613, "wfoly_plr_sm_mpapa5_reload_empty_fast_01"}, {0.03226, "wfoly_plr_sm_mpapa5_reload_empty_fast_02"}, {0.08065, "Viewmodel.Medium"}, {0.16129, "wfoly_plr_sm_mpapa5_reload_empty_fast_03"}, {0.24194, "wfoly_plr_sm_mpapa5_reload_empty_fast_04"}, {0.27419, "Viewmodel.Small"}, {0.30645, "MW_MagazineDrop.SMG.Metal"}, {0.41935, "wfoly_plr_sm_mpapa5_reload_empty_fast_05"}, {0.56452, "wfoly_plr_sm_mpapa5_reload_empty_fast_06"}, {0.58065, "Viewmodel.Medium"}, {0.74194, "wfoly_plr_sm_mpapa5_reload_empty_fast_07"}, {0.77419, "Viewmodel.Large"}, {0.83871, "wfoly_plr_sm_mpapa5_reload_empty_fast_08"}},
	["reload_empty_fast_xmag"] = {{0.01613, "wfoly_plr_sm_mpapa5_reload_empty_fast_01"}, {0.03226, "wfoly_plr_sm_mpapa5_reload_empty_fast_02"}, {0.08065, "Viewmodel.Medium"}, {0.16129, "wfoly_plr_sm_mpapa5_reload_empty_fast_03"}, {0.24194, "wfoly_plr_sm_mpapa5_reload_empty_fast_04"}, {0.27419, "Viewmodel.Small"}, {0.30645, "MW_MagazineDrop.SMG.Metal"}, {0.41935, "wfoly_plr_sm_mpapa5_reload_empty_fast_05"}, {0.56452, "wfoly_plr_sm_mpapa5_reload_empty_fast_06"}, {0.58065, "Viewmodel.Medium"}, {0.74194, "wfoly_plr_sm_mpapa5_reload_empty_fast_07"}, {0.77419, "Viewmodel.Large"}, {0.83871, "wfoly_plr_sm_mpapa5_reload_empty_fast_08"}},
	["reload_empty_xmag"] = {{0.03261, "wfoly_plr_sm_mpapa5_reload_empty_01"}, {0.06522, "wfoly_plr_sm_mpapa5_reload_empty_02"}, {0.09783, "Viewmodel.Medium"}, {0.17391, "wfoly_plr_sm_mpapa5_reload_empty_03"}, {0.22826, "wfoly_plr_sm_mpapa5_reload_empty_04"}, {0.23913, "Viewmodel.Small"}, {0.28261, "MW_MagazineDrop.SMG.Metal"}, {0.51087, "wfoly_plr_sm_mpapa5_reload_empty_05"}, {0.57609, "Viewmodel.Medium"}, {0.57609, "wfoly_plr_sm_mpapa5_reload_empty_055"}, {0.59783, "wfoly_plr_sm_mpapa5_reload_empty_06"}, {0.68478, "wfoly_plr_sm_mpapa5_reload_empty_07"}, {0.76087, "Viewmodel.Large"}, {0.80435, "wfoly_plr_sm_mpapa5_reload_empty_08"}},
	["reload_fast"] = {{0, "wfoly_plr_sm_mpapa5_reload_01"}, {0.11475, "wfoly_plr_sm_mpapa5_reload_empty_fast_03"}, {0.19672, "Viewmodel.Medium"}, {0.21311, "wfoly_plr_sm_mpapa5_reload_empty_fast_04"}, {0.2459, "MW_MagazineDrop.SMG.Metal"}, {0.45902, "Viewmodel.Small"}, {0.57377, "wfoly_plr_sm_mpapa5_reload_fast_05"}, {0.59016, "Viewmodel.Medium"}, {0.60656, "wfoly_plr_sm_mpapa5_reload_fast_06"}, {0.81967, "Viewmodel.Large"}},
	["reload_fast_xmag"] = {{0, "wfoly_plr_sm_mpapa5_reload_01"}, {0.11475, "wfoly_plr_sm_mpapa5_reload_empty_fast_03"}, {0.19672, "Viewmodel.Medium"}, {0.21311, "wfoly_plr_sm_mpapa5_reload_empty_fast_04"}, {0.2459, "MW_MagazineDrop.SMG.Metal"}, {0.45902, "Viewmodel.Small"}, {0.57377, "wfoly_plr_sm_mpapa5_reload_fast_05"}, {0.59016, "Viewmodel.Medium"}, {0.60656, "wfoly_plr_sm_mpapa5_reload_fast_06"}, {0.81967, "Viewmodel.Large"}},
	["reload_xmag"] = {{0.01087, "wfoly_plr_sm_mpapa5_reload_01"}, {0.06522, "wfoly_plr_sm_mpapa5_reload_02"}, {0.09783, "Viewmodel.Medium"}, {0.25, "wfoly_plr_sm_mpapa5_reload_03"}, {0.32609, "wfoly_plr_sm_mpapa5_reload_04"}, {0.3587, "Viewmodel.Small"}, {0.38043, "wfoly_plr_sm_mpapa5_reload_05"}, {0.51087, "wfoly_plr_sm_mpapa5_reload_06"}, {0.57609, "Viewmodel.Medium"}, {0.57609, "wfoly_plr_sm_mpapa5_reload_065"}, {0.63043, "wfoly_plr_sm_mpapa5_reload_07"}, {0.75, "wfoly_plr_sm_mpapa5_reload_08"}, {0.76087, "wfoly_plr_sm_mpapa5_reload_09"}, {0.76087, "Viewmodel.Large"}, {0.83696, "wfoly_plr_sm_mpapa5_reload_10"}},
	["semi_off"] = {{0.33333, "weap_sm_mpapa5_selector_off"}, {0.5, "Viewmodel.Small"}},
	["semi_on"] = {{0.42105, "weap_sm_mpapa5_selector_on"}, {0.52632, "Viewmodel.Small"}},
})

