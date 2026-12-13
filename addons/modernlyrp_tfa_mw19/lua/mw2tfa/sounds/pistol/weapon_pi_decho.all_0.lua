-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/pistol/weapon_pi_decho.all.lua
 
 
 

 
 

 
sound.Add({
	name = "weap_decho_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {80,100},
	sound = "^weapons/decho/weap_decho_fire_plr_01_wav.ogg"
		
})
sound.Add({
	name = "weap_decho_fire_first",
	channel = CHAN_WPNFOLEY,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_fire_first_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_decho_sup_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_sup_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_decho_sup1_last_plr_mech",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_fire_last_plr_mech_01.ogg",
		"weapons/decho/weap_decho_fire_last_plr_mech_02.ogg",
		"weapons/decho/weap_decho_fire_last_plr_mech_03.ogg",
		}
})
 
sound.Add({
	name = "weap_decho_sup1_plr_lfe",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_fire_plr_lfe.ogg",
		}
})
 
sound.Add({
	name = "weap_decho_sup2_last_plr_mech",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_fire_last_plr_mech_01.ogg",
		"weapons/decho/weap_decho_fire_last_plr_mech_02.ogg",
		"weapons/decho/weap_decho_fire_last_plr_mech_03.ogg",
		}
})
 
sound.Add({
	name = "weap_decho_sup2_plr_lfe",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/decho/weap_decho_fire_plr_lfe.ogg",
		}
})
 
sound.Add({
	name = "weap_pi_decho_ads_down",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_pi_decho_ads_up",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_ads_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_drop_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_drop_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_inspect_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_inspect_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_inspect_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_raise_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_raise_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_first_raise_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_first_raise_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_first_raise_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_first_raise_safetyoff.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_first_raise_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_first_raise_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_035",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_shake.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_035",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_06",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_035",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_slide_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_shake.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_035",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_grab.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_035",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_035",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_fast_xmag_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_fast_reload_exmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_xmag_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_xmag_035",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_decho_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_decho/wfoly_pi_decho_reload_xmag_end.ogg",
		}
})

