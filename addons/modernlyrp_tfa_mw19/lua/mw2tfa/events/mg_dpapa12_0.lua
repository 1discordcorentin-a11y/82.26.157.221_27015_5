-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/events/mg_dpapa12.lua
 
 
 
 
AddCSLuaFile()

MW2TFA.RegisterWeaponEvents("mg_dpapa12", {
	["ads_in"] = {{0.3, "weap_sh_dpapa12_ads_up"}},
	["ads_out"] = {{0.3, "weap_sh_dpapa12_ads_down"}},
	["draw"] = {{0.04348, "wfoly_plr_sh_dpapa12_raise_01"}, {0.56522, "Viewmodel.Small"}},
	["draw_first"] = {{0.02326, "wfoly_plr_sh_dpapa12_raise_first_01"}, {0.32558, "Viewmodel.Medium"}, {0.37209, "wfoly_plr_sh_dpapa12_raise_first_02"}, {0.46512, "Viewmodel.Medium"}, {0.67442, "wfoly_plr_sh_dpapa12_raise_first_03"}},
	["holster"] = {{0.07143, "wfoly_plr_sh_dpapa12_drop_01"}},
	["inspect"] = {{0.00633, "wfoly_plr_sh_dpapa12_inspect_01"}, {0.26582, "wfoly_plr_sh_dpapa12_inspect_02"}, {0.46203, "wfoly_plr_sh_dpapa12_inspect_03"}, {0.63924, "wfoly_plr_sh_dpapa12_inspect_04"}, {0.8038, "wfoly_plr_sh_dpapa12_inspect_05"}},
	["melee_hit_01"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_02"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_hit_03"] = {{0, "MW_Melee.Flesh_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_01"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_02"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["melee_miss_03"] = {{0, "MW_Melee.Miss_Medium"}, {0.17949, "Viewmodel.Large"}, {0.20513, "Viewmodel.Medium"}, {0.79487, "Viewmodel.Small"}},
	["rechamber"] = {{0.05, "wfoly_plr_sh_dpapa12_rechamber_01"}, {0.15, "wfoly_plr_sh_dpapa12_rechamber_02"}, {0.2, "Viewmodel.Medium"}, {0.35, "wfoly_plr_sh_dpapa12_rechamber_025"}, {0.45, "Viewmodel.Small"}},
	["reload_end"] = {{0.04348, "wfoly_plr_sh_dpapa12_reload_end_01"}, {0.13043, "Viewmodel.Small"}, {0.3913, "wfoly_plr_sh_dpapa12_reload_end_02"}, {0.78261, "Viewmodel.Small"}},
	["reload_end_empty"] = {{0.03125, "wfoly_plr_sh_dpapa12_reload_empty_end_01"}, {0.09375, "Viewmodel.Small"}, {0.375, "wfoly_plr_sh_dpapa12_reload_empty_end_02"}, {0.40625, "Viewmodel.Medium"}, {0.5, "Viewmodel.Small"}, {0.65625, "Viewmodel.Small"}, {0.71875, "Viewmodel.Small"}},
	["reload_loop"] = {{0.14286, "wfoly_plr_sh_dpapa12_reload_loop_01"}, {0.28571, "wfoly_plr_sh_dpapa12_reload_loop_02"}, {0.35714, "Viewmodel.Small"}, {0.39286, "Viewmodel.Medium"}, {0.64286, "wfoly_plr_sh_dpapa12_reload_loop_03"}, {0.67857, "wfoly_plr_sh_dpapa12_reload_loop_04"}, {0.71429, "Viewmodel.Small"}, {0.75, "Viewmodel.Medium"}},
	["reload_start"] = {{0.02439, "wfoly_plr_sh_dpapa12_reload_start_01"}, {0.29268, "Viewmodel.Small"}, {0.56098, "wfoly_plr_sh_dpapa12_reload_start_02"}, {0.56098, "Viewmodel.Small"}, {0.60976, "Viewmodel.Medium"}, {0.80488, "wfoly_plr_sh_dpapa12_reload_start_03"}, {0.82927, "Viewmodel.Small"}, {0.87805, "Viewmodel.Medium"}},
	["reload_start_onebullet"] = {{0.02439, "wfoly_plr_sh_dpapa12_reload_start_01"}, {0.29268, "Viewmodel.Small"}, {0.56098, "wfoly_plr_sh_dpapa12_reload_start_02"}, {0.56098, "Viewmodel.Small"}, {0.60976, "Viewmodel.Medium"}},
})

