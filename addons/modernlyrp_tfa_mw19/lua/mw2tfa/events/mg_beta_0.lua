-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_beta.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_beta", {
	["ads_in"] = {{0.3, "weap_sm_beta_ads_up"}},
	["ads_out"] = {{0.3, "weap_sm_beta_ads_down"}},
	["draw"] = {{0.04167, "wfoly_plr_sm_beta_raise_01"}, {0.45833, "Viewmodel.Medium"}},
	["draw_first"] = {{0, "wfoly_plr_sm_beta_raise_first_01"}, {0.26087, "wfoly_plr_sm_beta_raise_first_02"}, {0.3913, "Viewmodel.Medium"}, {0.45652, "Viewmodel.Large"}, {0.54348, "wfoly_plr_sm_beta_raise_first_03"}, {0.78261, "Viewmodel.Medium"}},
	["holster"] = {{0.04545, "wfoly_plr_sm_beta_drop_01"}},
	["inspect"] = {{0.02597, "wfoly_plr_sm_beta_inspect_01"}, {0.28571, "wfoly_plr_sm_beta_inspect_02"}, {0.46104, "wfoly_plr_sm_beta_inspect_03"}, {0.67532, "wfoly_plr_sm_beta_inspect_04"}, {0.81818, "wfoly_plr_sm_beta_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0.02778, "wfoly_plr_sm_beta_reload_01"}, {0.06944, "wfoly_plr_sm_beta_reload_02"}, {0.15278, "Viewmodel.Medium"}, {0.18056, "wfoly_plr_sm_beta_reload_03"}, {0.23611, "Viewmodel.Large"}, {0.5, "wfoly_plr_sm_beta_reload_04"}, {0.54167, "Viewmodel.Medium"}, {0.61111, "Viewmodel.Small"}, {0.68056, "wfoly_plr_sm_beta_reload_045"}, {0.69444, "wfoly_plr_sm_beta_reload_05"}, {0.69444, "Viewmodel.Large"}, {0.90278, "Viewmodel.Medium"}},
	["reload_empty"] = {{0.01111, "wfoly_plr_sm_beta_reload_empty_01"}, {0.08889, "wfoly_plr_sm_beta_reload_empty_02"}, {0.13333, "Viewmodel.Small"}, {0.18889, "Viewmodel.Medium"}, {0.22222, "MW_MagazineDrop.SMG.Metal"}, {0.28889, "wfoly_plr_sm_beta_reload_empty_03"}, {0.4, "wfoly_plr_sm_beta_reload_empty_04"}, {0.44444, "Viewmodel.Medium"}, {0.54444, "wfoly_plr_sm_beta_reload_empty_045"}, {0.56667, "Viewmodel.Large"}, {0.66667, "wfoly_plr_sm_beta_reload_empty_05"}, {0.67778, "wfoly_plr_sm_beta_reload_empty_06"}, {0.72222, "Viewmodel.Medium"}, {0.77778, "Viewmodel.Large"}, {0.93333, "Viewmodel.Medium"}},
	["reload_empty_fast"] = {{0, "wfoly_plr_sm_beta_reload_empty_fast_01"}, {0.10145, "wfoly_plr_sm_beta_reload_empty_fast_02"}, {0.13043, "Viewmodel.Small"}, {0.23188, "Viewmodel.Medium"}, {0.23188, "MW_MagazineDrop.SMG.Metal"}, {0.30435, "wfoly_plr_sm_beta_reload_empty_fast_03"}, {0.36232, "wfoly_plr_sm_beta_reload_empty_fast_04"}, {0.3913, "Viewmodel.Small"}, {0.50725, "wfoly_plr_sm_beta_reload_empty_fast_045"}, {0.50725, "Viewmodel.Large"}, {0.6087, "wfoly_plr_sm_beta_reload_empty_fast_05"}, {0.66667, "wfoly_plr_sm_beta_reload_empty_fast_06"}, {0.68116, "Viewmodel.Medium"}, {0.72464, "Viewmodel.Large"}, {0.91304, "Viewmodel.Medium"}},
	["reload_empty_xmag"] = {{0, "wfoly_plr_sm_beta_reload_empty_xmag_01"}, {0.08889, "wfoly_plr_sm_beta_reload_empty_xmag_02"}, {0.13333, "Viewmodel.Small"}, {0.18889, "Viewmodel.Medium"}, {0.22222, "MW_MagazineDrop.SMG.Metal"}, {0.26667, "wfoly_plr_sm_beta_reload_empty_xmag_03"}, {0.42222, "wfoly_plr_sm_beta_reload_empty_xmag_04"}, {0.44444, "Viewmodel.Medium"}, {0.54444, "wfoly_plr_sm_beta_reload_empty_xmag_045"}, {0.56667, "Viewmodel.Large"}, {0.65556, "wfoly_plr_sm_beta_reload_empty_xmag_05"}, {0.67778, "wfoly_plr_sm_beta_reload_empty_xmag_06"}, {0.72222, "Viewmodel.Medium"}, {0.77778, "Viewmodel.Large"}, {0.93333, "Viewmodel.Medium"}},
	["reload_fast"] = {{0, "wfoly_plr_sm_beta_reload_fast_01"}, {0.15094, "Viewmodel.Small"}, {0.16981, "wfoly_plr_sm_beta_reload_fast_02"}, {0.20755, "MW_MagazineDrop.SMG.Metal"}, {0.30189, "Viewmodel.Medium"}, {0.39623, "wfoly_plr_sm_beta_reload_fast_03"}, {0.4717, "wfoly_plr_sm_beta_reload_fast_04"}, {0.50943, "Viewmodel.Small"}, {0.64151, "wfoly_plr_sm_beta_reload_fast_045"}, {0.66038, "Viewmodel.Large"}, {0.69811, "wfoly_plr_sm_beta_reload_fast_05"}, {0.88679, "Viewmodel.Medium"}},
	["reload_fast_xmag"] = {{0, "wfoly_plr_sm_beta_reload_fast_xmag_01"}, {0.13208, "wfoly_plr_sm_beta_reload_fast_xmag_02"}, {0.15094, "Viewmodel.Small"}, {0.20755, "MW_MagazineDrop.SMG.Metal"}, {0.30189, "Viewmodel.Medium"}, {0.37736, "wfoly_plr_sm_beta_reload_fast_xmag_03"}, {0.50943, "wfoly_plr_sm_beta_reload_fast_xmag_04"}, {0.50943, "Viewmodel.Small"}, {0.64151, "wfoly_plr_sm_beta_reload_fast_xmag_045"}, {0.66038, "Viewmodel.Large"}, {0.77358, "wfoly_plr_sm_beta_reload_fast_xmag_05"}, {0.88679, "Viewmodel.Medium"}},
	["reload_xmag"] = {{0, "wfoly_plr_sm_beta_reload_xmag_01"}, {0.08333, "wfoly_plr_sm_beta_reload_xmag_02"}, {0.15278, "Viewmodel.Medium"}, {0.18056, "wfoly_plr_sm_beta_reload_xmag_03"}, {0.23611, "Viewmodel.Large"}, {0.375, "wfoly_plr_sm_beta_reload_xmag_04"}, {0.54167, "Viewmodel.Medium"}, {0.54167, "wfoly_plr_sm_beta_reload_xmag_05"}, {0.61111, "Viewmodel.Small"}, {0.68056, "wfoly_plr_sm_beta_reload_xmag_055"}, {0.69444, "Viewmodel.Large"}, {0.79167, "wfoly_plr_sm_beta_reload_xmag_06"}, {0.90278, "Viewmodel.Medium"}},
	["semi_off"] = {{0.2381, "weap_sm_beta_selector_off"}, {0.42857, "Viewmodel.Small"}},
	["semi_on"] = {{0.04348, "weap_sm_beta_selector_on"}, {0.3913, "Viewmodel.Small"}},
})

