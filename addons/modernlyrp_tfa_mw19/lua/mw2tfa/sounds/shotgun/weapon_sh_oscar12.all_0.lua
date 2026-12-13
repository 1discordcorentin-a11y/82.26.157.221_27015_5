-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/shotgun/weapon_sh_oscar12.all.lua
 
 
 

 
 
sound.Add({
    name =           "wfoly_plr_sh_oscar12_raise_first_01",
    channel =        CHAN_WPNFOLEY +1,
    volume =         1,
    sound = {"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_first_start.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sh_oscar12_raise_first_02",
    channel =        CHAN_WPNFOLEY +2,
    volume =         1,
    sound = {"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_first_magin_01.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sh_oscar12_raise_first_03",
    channel =        CHAN_WPNFOLEY +3,
    volume =         1,
    sound = {"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_first_end_hit.ogg"}              
})
sound.Add({
    name =           "wfoly_plr_sh_oscar12_raise_first_04",
    channel =        CHAN_WPNFOLEY +4,
    volume =         1,
    sound = {"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_first_end.ogg"}              
})
 
sound.Add({
	name = "mount_enter_side_oscar12_vestlight_plr",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"foley/mount/mount_enter_side_oscar12_vestlight_plr.ogg",
		}
})

 
sound.Add({
	name = "weap_oscar12_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = 
		"^weapons/oscar12/weap_oscar12_fire_plr_01_wav.ogg",
		
})
sound.Add({
	name = "weap_oscar12_fire_plr_first",
	channel = CHAN_TRIGGER,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/oscar12/weap_oscar12_fire_first_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_oscar12_sup_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = 
		"^weapons/oscar12/weap_oscar12_sup_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_sh_oscar12_ads_down",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/weap_sh_oscar12_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_sh_oscar12_ads_up",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/weap_sh_oscar12_ads_up.ogg",
		}
})
sound.Add({
	name = "weap_sh_oscar12_ads_down",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/weap_sh_oscar12_ads_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_ads_down_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_ads_down_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_ads_down_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_ads_down_cloth.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_ads_down_nvg_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_ads_down_nvg_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_ads_down_nvg_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_ads_down_nvg_cloth.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_drop_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_drop_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_drop_quick_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_drop_quick_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_inspect_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_sh_oscar12_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_inspect_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_sh_oscar12_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_inspect_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_sh_oscar12_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_inspect_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_sh_oscar12_inspect_04.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_inspect_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_sh_oscar12_inspect_05.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_raise_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_raise_quick_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_raise_quick_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_pull.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_045",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_drum_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_drum_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_drum_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_drum_drumout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_drum_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_drum_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_drum_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_drum_drumin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_drum_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_045",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_05",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_hands.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_06",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_07",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_drumout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_drumin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_grip.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_07",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_drum_08",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_045",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_drumout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_drumin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_05",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_drum_06",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_fast_xmag_06",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_grab.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_07",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_empty_xmag_08",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_drum_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_drum_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_drum_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_drum_drumout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_drum_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_drum_tilt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_drum_04",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_drum_drumin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_drum_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_xmag_start.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_xmag_magin_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_xmag_arm.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sh_oscar12_reload_xmag_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_oscar12/wfoly_plr_sh_oscar12_reload_xmag_end.ogg",
		}
})

