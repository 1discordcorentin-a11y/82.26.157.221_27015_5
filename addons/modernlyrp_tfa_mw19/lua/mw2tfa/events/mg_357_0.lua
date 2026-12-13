-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_357.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_357", {
	["ads_in"] = {{0.3, "weap_pi_cpapa_ads_up"}},
	["ads_out"] = {{0.3, "weap_pi_cpapa_ads_down"}},
	["draw"] = {{0.04, "wfoly_plr_pi_cpapa_raise_01"}},
	["draw_first"] = {{0.11321, "wfoly_plr_pi_cpapa_first_raise_02"}, {0.11321, "wfoly_plr_pi_cpapa_first_raise_01"}, {0.26415, "Viewmodel.Small"}, {0.32075, "Viewmodel.Small"}, {0.41509, "wfoly_plr_pi_cpapa_first_raise_03"}, {0.49057, "wfoly_plr_pi_cpapa_first_raise_04"}, {0.54717, "Viewmodel.Medium"}, {0.77358, "Viewmodel.Small"}, {0.81132, "Viewmodel.Small"}},
	["holster"] = {{0.09091, "wfoly_plr_pi_cpapa_drop_01"}},
	["inspect"] = {{0.00714, "wfoly_plr_pi_cpapa_inspect_01"}, {0.25, "wfoly_plr_pi_cpapa_inspect_02"}, {0.45, "wfoly_plr_pi_cpapa_inspect_03"}, {0.48571, "Viewmodel.Small"}, {0.82143, "wfoly_plr_pi_cpapa_inspect_04"}, {0.85714, "Viewmodel.Small"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Small"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["reload"] = {{0, "wfoly_plr_pi_cpapa_charge_reload_01"}, {0.1087, "Viewmodel.Small"}, {0.1413, "Viewmodel.Small"}, {0.20652, "wfoly_plr_pi_cpapa_charge_reload_03"}, {0.23913, "wfoly_plr_pi_cpapa_charge_reload_04"}, {0.23913, "Viewmodel.Medium"}, {0.36957, "wfoly_plr_pi_cpapa_charge_reload_05"}, {0.5, "wfoly_plr_pi_cpapa_charge_reload_06"}, {0.58696, "Viewmodel.Small"}, {0.63043, "Viewmodel.Medium"}, {0.6413, "wfoly_plr_pi_cpapa_charge_reload_07"}, {0.83696, "Viewmodel.Small"}, {0.83696, "wfoly_plr_pi_cpapa_charge_reload_08"}, {0.84783, "Viewmodel.Medium"}, {0.88043, "wfoly_plr_pi_cpapa_charge_reload_09"}},
	["reload_fast"] = {{0.01515, "wfoly_plr_pi_cpapa_charge_reload_fast_01"}, {0.09091, "wfoly_plr_pi_cpapa_charge_reload_fast_02"}, {0.10606, "Viewmodel.Small"}, {0.13636, "Viewmodel.Small"}, {0.18182, "wfoly_plr_pi_cpapa_charge_reload_fast_03"}, {0.19697, "Viewmodel.Medium"}, {0.21212, "wfoly_plr_pi_cpapa_charge_reload_fast_04"}, {0.34848, "wfoly_plr_pi_cpapa_charge_reload_fast_06"}, {0.43939, "wfoly_plr_pi_cpapa_charge_reload_fast_07"}, {0.5, "Viewmodel.Small"}, {0.56061, "Viewmodel.Medium"}, {0.63636, "wfoly_plr_pi_cpapa_charge_reload_fast_08"}, {0.75758, "wfoly_plr_pi_cpapa_charge_reload_fast_09"}, {0.78788, "wfoly_plr_pi_cpapa_charge_reload_fast_10"}, {0.81818, "Viewmodel.Medium"}},
})

