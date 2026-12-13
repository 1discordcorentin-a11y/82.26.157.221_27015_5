-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/sounds/pistol/weapon_pi_mike.all.sabs.lua
 
 
 

 
 

 
sound.Add({
	name = "weap_mike_fire_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = "^weapons/mike/weap_mike_fire_plr_wav.ogg"
		
})
sound.Add({
	name = "weap_mike_fire_first",
	channel = CHAN_WPNFOLEY,
	volume = 1,
	pitch = {100,100},
	sound = "weapons/mike/weap_mike_hammer_plr_01.ogg",
		
})
sound.Add({
	name = "weap_mike_fire_disconnector",
	channel = CHAN_WPNFOLEY +1,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/mike/weap_mike_disconnector_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_mike_sup_plr",
	channel = CHAN_WEAPON,
	level = 140,
	volume = 1,
	pitch = {100,100},
	sound = {
		"weapons/mike/weap_mike_sup_fire_plr_01.ogg",
		}
})
 
sound.Add({
	name = "weap_pi_mike_ads_down",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike1911/wfoly_pi_mike1911_ads_down.ogg",
		}
})
 
sound.Add({
	name = "weap_pi_mike_ads_up",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike1911/wfoly_pi_mike1911_ads_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_quick_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_quick_stock_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop_quick_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_singleaction_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop_singleaction.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_singleaction_stock_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop_singleaction_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_drop_stock_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_drop_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_stock_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_stock_02",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_stock_03",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_stock_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_stock_04",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_drum_stock_05",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_drum_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_stock_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_stock_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_stock_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_stock_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_stock_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_stock_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_stock_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_stock_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_stock_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_inspect_xmag_stock_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_inspect_xmag_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_drop_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_drop_quick_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_drop_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_inspect_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_inspect_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_inspect_02",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_inspect_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_inspect_03",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_inspect_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_raise_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_06",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_07",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_fast_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_fast_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_fast_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_fast_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_l_reload_fast_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_i_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_drop_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_drop.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_drop_quick_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_drop_quick.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_inspect_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_inspect_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_inspect_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_inspect_rotate.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_inspect_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_inspect_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_raise_01",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike'/wfoly_pi_mike_r_reload_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike'/wfoly_pi_mike_r_reload_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike'/wfoly_pi_mike_r_reload_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike'/wfoly_pi_mike_r_reload_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike'/wfoly_pi_mike_r_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_04",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_06",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_07",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_empty_fast_06",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_empty_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_fast_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_fast_down.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_fast_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_fast_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_r_reload_fast_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_r_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_first_raise_up.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_first_raise_magout.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_first_raise_magin.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_first_raise_end.ogg",
		}
})

 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_drum_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_first_drum_drumout.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_drum_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_first_drum_drumin.ogg",
		}
})
sound.Add({
	name = "wfoly_plr_pi_mike_raise_first_drum_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_first_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_singleaction_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_singleaction.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_singleaction_stock_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_singleaction_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_raise_stock_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_raise_stock.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_grab_drum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_05",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_06",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_06",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_drum_stock_07",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_drum_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_01",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_02",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_03",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_04",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_05",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_06",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_06",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_07",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_06",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_07",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_drum_stock_08",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_drum_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_04",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_stock_06",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_empty_xmag_stock_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_empty_xmag_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_01",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_02",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_03",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_04",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_05",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_06",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_drum_stock_06",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_drum_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_mvmnt.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_05",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_06",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_07",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_grabdrum.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_drumout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_drumhit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_drumin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_06",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_drum_stock_07",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_drum_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_stock_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_stock_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_stock_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_stock_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_stock_05",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_stock_end1.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_01",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_02",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_03",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_04",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_05",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_06",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_stock_01",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_stock_02",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_stock_03",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_stock_04",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_stock_charge.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_empty_xmag_stock_05",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_empty_xmag_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_stock_01",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_stock_02",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_stock_03",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_stock_04",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_01",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_02",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_03",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_04",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_stock_01",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_stock_02",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_stock_03",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_fast_xmag_stock_04",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_fast_xmag_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_stock_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_stock_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_stock_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_stock_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_stock_04",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_stock_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_stock_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_01",
	channel = CHAN_WPNFOLEY + 5,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_02",
	channel = CHAN_WPNFOLEY + 6,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_03",
	channel = CHAN_WPNFOLEY + 7,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_04",
	channel = CHAN_WPNFOLEY + 8,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_05",
	channel = CHAN_WPNFOLEY + 9,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_end.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_stock_01",
	channel = CHAN_WPNFOLEY + 10,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_stock_up.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_stock_02",
	channel = CHAN_WPNFOLEY + 1,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_stock_magout.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_stock_03",
	channel = CHAN_WPNFOLEY + 2,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_stock_maghit.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_stock_04",
	channel = CHAN_WPNFOLEY + 3,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_stock_magin.ogg",
		}
})
 
sound.Add({
	name = "wfoly_plr_pi_mike_reload_xmag_stock_05",
	channel = CHAN_WPNFOLEY + 4,
	
	volume = 1,
	pitch = {100,100},
	sound = {
		"reloads/iw8_mike/wfoly_pi_mike_reload_xmag_stock_end.ogg",
		}
})

