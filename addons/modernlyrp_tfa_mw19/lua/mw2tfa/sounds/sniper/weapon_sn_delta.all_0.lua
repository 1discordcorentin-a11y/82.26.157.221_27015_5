-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/sniper/weapon_sn_delta.all.lua
 
 
 

 
 

 
sound.Add({
	name = "weap_delta_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {90,110},
	sound = 
		"^weapons/delta/weap_delta_fire_plr_01_wav.ogg",
		
})
sound.Add({
	name = "weap_delta_fire_first",
	channel = CHAN_WEAPON +1,
	volume = 1,
	pitch = {90,110},
	sound = {
		"weapons/delta/weap_delta_fire_first_plr_01.ogg",
		}
})
sound.Add({
	name = "weap_delta_fire_disconnector",
	channel = CHAN_WEAPON +2,
	volume = 1,
	pitch = {90,110},
	sound = {
		"weapons/delta/weap_delta_disconnector_plr_01.ogg",
		}
})
sound.Add({
	name = "weap_delta_fire_plr_sup",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {90,110},
	sound = 
		"^weapons/delta/weap_delta_sup_plr_01_wav.ogg",
		
})
 
sound.Add({
	name = "weap_sn_delta_ads_down",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/weap_sn_delta_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_sn_delta_ads_up",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/weap_sn_delta_ads_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_drop_01",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_drop_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_inspect_01",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_inspect_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_inspect_02",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_inspect_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_inspect_03",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_inspect_03.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_raise_01",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_raise_mvmnt.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_sn_delta_raise_first_01",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_raise_first_mvmnt.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_sn_delta_raise_first_02",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_raise_first_charge_01.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_sn_delta_raise_first_03",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_raise_first_end.ogg",
		}
})

 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_01",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_02",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_03",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_cloth_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_04",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_cloth_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_05",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_055",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_06",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_01",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_02",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_03",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_throw_mag.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_04",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_045",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_05",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_06",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_maghit_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_045",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_maghit_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_045",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_05",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_fast_xmag_06",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_fast_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_mag_throw.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_045",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_empty_xmag_07",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_empty_xmag_charge_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_01",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_02",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_03",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_04",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_045",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_05",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 4,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_045",
	channel = CHAN_WPNFOLEY + 5,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_fast_xmag_05",
	channel = CHAN_WPNFOLEY + 6,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 7,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 8,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_maggrab_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 9,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_magout_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 10,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_cloth.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_05",
	channel = CHAN_WPNFOLEY + 1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_magin_v2_01.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_055",
	channel = CHAN_WPNFOLEY + 2,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_magin_v2_02.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_sn_delta_reload_xmag_06",
	channel = CHAN_WPNFOLEY + 3,
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_delta/wfoly_sn_delta_reload_xmag_end.ogg",
		}
})

