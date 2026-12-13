-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_stickers.lua


















MRP_Tuning = MRP_Tuning or {}
local T = MRP_Tuning

T.StickerMax = 6
T.StickerDir = "modernlyrp/tuning/stickers/"

T.StickerSlots = {
	{ id = "hood", name = "Capot", face = "top" },
	{ id = "door_l", name = "Portière gauche", face = "side" },
	{ id = "door_r", name = "Portière droite", face = "side" },
	{ id = "fender_l", name = "Aile avant gauche", face = "side" },
	{ id = "fender_r", name = "Aile avant droite", face = "side" },
	{ id = "rear_window", name = "Lunette arrière", face = "back" },
	{ id = "windshield_band", name = "Bandeau de pare-brise", face = "front" },
}

T.StickerGroups = {
	{ id = "jdm", name = "JDM et drift" },
	{ id = "mrp", name = "ModernlyRP" },
	{ id = "race", name = "Numéros et sponsors" },
	{ id = "gfx", name = "Graphismes modernes" },
}

T.Stickers = {
	 
	{ id = "band_drift", code = "bd", group = "jdm", name = "Bandeau DRIFT", ratio = 8, tint = true, price = 2500, slots = { "windshield_band", "rear_window" } },
	{ id = "band_modernly", code = "bm", group = "jdm", name = "Bandeau MODERNLY", ratio = 8, tint = true, price = 2500, slots = { "windshield_band", "rear_window" } },
	{ id = "band_hashiriya", code = "bh", group = "jdm", name = "Bandeau Hashiriya", ratio = 8, tint = true, price = 3000, slots = { "windshield_band", "rear_window" } },
	{ id = "wakaba", code = "wk", group = "jdm", name = "Wakaba (débutant)", ratio = 1, tint = false, price = 2500, slots = { "hood", "rear_window", "fender_l", "fender_r" } },
	{ id = "kanji_hashiriya", code = "kh", group = "jdm", name = "Kanji Hashiriya", ratio = 2, tint = true, price = 3500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "kanji_drift", code = "kd", group = "jdm", name = "Katakana Drift", ratio = 4, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "touge", code = "tg", group = "jdm", name = "Touge", ratio = 4, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "tsurikawa", code = "ts", group = "jdm", name = "Tsurikawa", ratio = 1, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "flames", code = "fl", group = "jdm", name = "Flammes", ratio = 2, tint = true, price = 3500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "jdm", code = "jd", group = "jdm", name = "JDM", ratio = 2, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "hanko", code = "hk", group = "jdm", name = "Sceau Hashiru", ratio = 1, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },

	 
	{ id = "mrp_logo", code = "ml", group = "mrp", name = "Logo ModernlyRP", ratio = 4, tint = true, price = 0, slots = { "hood", "door_l", "door_r", "rear_window", "windshield_band" } },
	{ id = "mrp_logo_color", code = "mc", group = "mrp", name = "Logo ModernlyRP (couleurs)", ratio = 4, tint = false, price = 0, slots = { "hood", "door_l", "door_r", "rear_window", "windshield_band" } },
	{ id = "mrp_mark", code = "mm", group = "mrp", name = "Monogramme ModernlyRP", ratio = 1, tint = true, price = 0, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "mrp_mark_color", code = "mk", group = "mrp", name = "Monogramme ModernlyRP (couleurs)", ratio = 1, tint = false, price = 0, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "mrp_spark", code = "ms", group = "mrp", name = "Étincelle ModernlyRP", ratio = 1, tint = true, price = 0, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "mrp_ruban", code = "mr", group = "mrp", name = "Ruban ModernlyRP", ratio = 4, tint = false, price = 0, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "mrp_racing", code = "mp", group = "mrp", name = "ModernlyRP Racing", ratio = 2, tint = false, price = 0, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "mrp_racing_mono", code = "mn", group = "mrp", name = "ModernlyRP Racing (monochrome)", ratio = 4, tint = true, price = 0, slots = { "hood", "door_l", "door_r", "rear_window", "windshield_band" } },

	 
	{ id = "num_07", code = "n7", group = "race", name = "Numéro 07 (rond)", ratio = 1, tint = true, price = 1500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r" } },
	{ id = "num_21", code = "n2", group = "race", name = "Numéro 21 (plaque)", ratio = 1, tint = true, price = 1500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r" } },
	{ id = "num_88", code = "n8", group = "race", name = "Numéro 88 (rond plein)", ratio = 1, tint = true, price = 1500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r" } },
	{ id = "num_99", code = "n9", group = "race", name = "Numéro 99 (cadre)", ratio = 1, tint = true, price = 1500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r" } },
	{ id = "sp_trakkor", code = "st", group = "race", name = "Sponsor Trakkor (pneus)", ratio = 4, tint = true, price = 2000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "sp_petravo", code = "sp", group = "race", name = "Sponsor Petravo (huile)", ratio = 4, tint = true, price = 2000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "sp_furyx", code = "sf", group = "race", name = "Sponsor Furyx (boisson énergisante)", ratio = 2, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "sp_torqen", code = "sq", group = "race", name = "Sponsor Torqen (pièces)", ratio = 4, tint = true, price = 2000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "sp_decela", code = "sd", group = "race", name = "Sponsor Decela (freins)", ratio = 4, tint = true, price = 2000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "sp_veloxa", code = "sv", group = "race", name = "Sponsor Veloxa (carburant)", ratio = 1, tint = true, price = 2000, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "sp_band", code = "sb", group = "race", name = "Bandeau sponsors", ratio = 8, tint = true, price = 1500, slots = { "windshield_band", "rear_window" } },

	 
	{ id = "gfx_chevrons", code = "gc", group = "gfx", name = "Chevrons", ratio = 4, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_speedlines", code = "gs", group = "gfx", name = "Lignes de vitesse", ratio = 4, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_glitch", code = "gg", group = "gfx", name = "Glitch", ratio = 2, tint = true, price = 3500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_waves", code = "gw", group = "gfx", name = "Vagues", ratio = 4, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_shards", code = "ge", group = "gfx", name = "Éclats", ratio = 2, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_stripes", code = "gt", group = "gfx", name = "Bandes en dégradé", ratio = 4, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_burst", code = "gb", group = "gfx", name = "Éclat (étoile)", ratio = 1, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
	{ id = "gfx_hex", code = "gh", group = "gfx", name = "Hexagones", ratio = 2, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_halftone", code = "gd", group = "gfx", name = "Trame de points", ratio = 2, tint = true, price = 3000, slots = { "hood", "door_l", "door_r", "rear_window" } },
	{ id = "gfx_slashes", code = "gl", group = "gfx", name = "Triple barre ///", ratio = 1, tint = true, price = 2500, slots = { "hood", "door_l", "door_r", "fender_l", "fender_r", "rear_window" } },
}

T.StickerByID = {}
for _, s in ipairs(T.Stickers) do
	s.texture = T.StickerDir .. s.id
	T.StickerByID[s.id] = s
end

