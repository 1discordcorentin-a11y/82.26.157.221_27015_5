-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/sh_catalog.lua











































local A = MRP_Armory
local L = A.Limits

 
 
 

 
function A.CleanModel(path)
	return MRP.CleanModel(path, 120)
end

function A.CleanID(id)
	 
	 
	return MRP.CleanID(id, { max = 24, lettre = true })
end

local function cleanClass(class)
	if not isstring(class) or #string.Trim(class) > 64 then return nil end

	return MRP.CleanClass(class, 64)
end

local function int(v, min, max, fallback)
	v = tonumber(v)

	if not v or v ~= v then return fallback end

	return math.Clamp(math.floor(v), min, max)
end

 
 
function A.CleanItem(raw)
	if not istable(raw) then return nil, "article illisible" end

	local id = A.CleanID(raw.id)
	if not id then return nil, "identifiant invalide (une lettre, puis a-z, 0-9, _ ; 24 caractères)" end

	local class = cleanClass(raw.class)
	if not class then return nil, "classe d'arme invalide" end

	local name = MRP.CleanLine(tostring(raw.name or ""), L.name)
	if name == "" then return nil, "nom vide" end

	local jobs = {}

	if istable(raw.jobs) then
		for _, cmd in ipairs(raw.jobs) do
			if isstring(cmd) then
				cmd = string.lower(string.Trim(cmd))

				if cmd:match("^[%w_]+$") and #cmd <= 32 and not table.HasValue(jobs, cmd) then
					jobs[#jobs + 1] = cmd
				end
			end

			if #jobs >= L.jobs then break end
		end
	end

	table.sort(jobs)

	local ranks = {}

	if istable(raw.ranks) then
		for cmd, rank in pairs(raw.ranks) do
			if isstring(cmd) and table.Count(ranks) < L.jobs then
				cmd = string.lower(string.Trim(cmd))
				rank = int(rank, 0, L.rank, 0)

				if cmd:match("^[%w_]+$") and #cmd <= 32 then ranks[cmd] = rank end
			end
		end
	end

	 
	 
	local kits = {}

	if istable(raw.kits) then
		for cmd, steps in pairs(raw.kits) do
			if isstring(cmd) and istable(steps) and table.Count(kits) < L.jobs then
				cmd = string.lower(string.Trim(cmd))

				if cmd:match("^[%w_]+$") and #cmd <= 32 then
					local list, seen = {}, {}

					for _, st in ipairs(steps) do
						local att = istable(st) and isstring(st.a) and string.Trim(st.a) or ""

						if att:match("^[%w_%.%-]+$") and #att <= 80 and #list < L.kit and not seen[att] then
							seen[att] = true
							list[#list + 1] = {
								r = int(st.r, 0, L.rank, 0),
								a = att,
								n = MRP.CleanLine(tostring(st.n or att), 40),
							}
						end
					end

					table.sort(list, function(x, y) return x.r < y.r end)

					if #list > 0 then kits[cmd] = list end
				end
			end
		end
	end

	return {
		id     = id,
		class  = class,
		name   = name,
		stock  = int(raw.stock, 0, L.stock, 2),
		ammo   = int(raw.ammo, 0, L.ammo, 60),
		weight = int(raw.weight, 1, L.weight, 1),
		heavy  = raw.heavy == true,
		jobs   = jobs,
		rank   = int(raw.rank, 0, L.rank, 0),
		ranks  = ranks,
		gear   = raw.gear == true,
		issue  = raw.issue == true,
		cooldown = int(raw.cooldown, 0, 3600, 0),
		kits   = kits,
		sort   = int(raw.sort, 0, 999, 100),
	}
end

 
 
 

 
 
 
function A.Catalog()
	if SERVER then return A.Items and A.Items.items or {} end

	local data = MRP.Sync.Get(A.SyncCatalog)

	return istable(data) and istable(data.items) and data.items or {}
end

function A.Item(id)
	for _, item in ipairs(A.Catalog()) do
		if item.id == id then return item end
	end
end

 
function A.ItemByClass(class)
	for _, item in ipairs(A.Catalog()) do
		if item.class == class then return item end
	end
end

 
function A.WeaponName(class)
	local info = MRP.Weapon and MRP.Weapon.Info and MRP.Weapon.Info(class)
	if info and info.name then return info.name end

	local stored = weapons.GetStored(class)

	return stored and stored.PrintName or class
end

 
 
 







local function k(r, a, n) return { r = r, a = a, n = n } end

A.Defaults = {
	 
	 
	{ id = "matraque", class = "mrp_police_matraque", name = "Matraque", stock = 14, ammo = 0, weight = 1, sort = 5,
		issue = true, gear = true },

	 
	 
	{ id = "x16", class = "tfa_mw19_glock", name = "X16", stock = 10, ammo = 68, weight = 1, sort = 10,
		jobs = { "police", "chief" }, issue = true,
		kits = {
			police = {
				k(2,  "mw19_att_vm_laser01_pstl", "Laser tactique"),
				k(4,  "mw19_att_vm_minireddot01", "Mini reflex"),
				k(5,  "mw19_att_vm_pi_golf21_mag_xmags", "Chargeur 17 coups"),
				k(7,  "mw19_att_vm_compensator01_pstl", "Compensateur"),
				k(8,  "mw19_att_vm_pi_golf21_soh", "Dextérité"),
				k(10, "mw19_att_vm_pi_golf21_mag_xxmags", "Chargeur 26 coups"),
			},
			chief = {
				k(0, "mw19_att_vm_laser01_pstl", "Laser tactique"),
				k(0, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(0, "mw19_att_vm_pi_golf21_mag_xxmags", "Chargeur 26 coups"),
				k(0, "mw19_att_vm_compensator01_pstl", "Compensateur"),
				k(0, "mw19_att_vm_pi_golf21_soh", "Dextérité"),
			},
		} },

	 
	 
	{ id = "m19", class = "tfa_mw19_p320", name = "M19", stock = 4, ammo = 68, weight = 1, sort = 11,
		jobs = { "swat", "chief" }, issue = true,
		kits = {
			swat = {
				k(1, "mw19_att_vm_pi_papa320_laser01", "Laser tactique"),
				k(2, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(4, "mw19_attachment_vm_pi_papa320_mag_ext", "Chargeur 21 coups"),
				k(5, "mw19_attachment_vm_pi_papa320_silencer", "Silencieux Osprey"),
				k(8, "mw19_att_vm_pi_papa320_soh", "Dextérité"),
			},
			chief = {
				k(0, "mw19_att_vm_pi_papa320_laser01", "Laser tactique"),
				k(0, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(0, "mw19_attachment_vm_pi_papa320_mag_ext", "Chargeur 21 coups"),
				k(0, "mw19_att_vm_pi_papa320_soh", "Dextérité"),
			},
		} },

	 
	{ id = "m680", class = "tfa_mw19_romeo870", name = "Model 680", stock = 4, ammo = 32, weight = 2, sort = 20,
		ranks = { police = 2 },
		kits = {
			police = {
				k(3, "mw19_attachment_vm_sh_romeo870_laser01", "Laser tactique"),
				k(5, "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
				k(5, "mw19_attachment_vm_sh_romeo870_angledgrip02", "Poignée avant tactique"),
				k(7, "mw19_att_ammo_slugs", "Balles slug"),
				k(8, "mw19_att_vm_romeo870_stock_medium01", "Crosse courte FSS"),
			},
			swat = {
				k(1, "mw19_att_vm_breacher02_shgn", "Embout de brèche"),
				k(1, "mw19_attachment_vm_sh_romeo870_laser01", "Laser tactique"),
				k(6, "mw19_att_ammo_slugs", "Balles slug"),
			},
			chief = {
				k(0, "mw19_attachment_vm_sh_romeo870_laser01", "Laser tactique"),
				k(0, "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
				k(0, "mw19_attachment_vm_sh_romeo870_angledgrip02", "Poignée avant tactique"),
				k(0, "mw19_att_ammo_slugs", "Balles slug"),
				k(0, "mw19_att_vm_romeo870_stock_medium01", "Crosse courte FSS"),
			},
		} },

	 
	{ id = "m4a1", class = "tfa_mw19_mike4", name = "M4A1", stock = 4, ammo = 120, weight = 3, sort = 30,
		ranks = { police = 5, swat = 2 },
		kits = {
			police = {
				k(5,  "mw19_attachment_vm_ar_mike4_laser01", "Laser tactique"),
				k(5,  "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
				k(6,  "mw19_attachment_vm_ar_mike4_angledgrip02", "Poignée avant tactique"),
				k(7,  "mw19_att_vm_holo_east01", "Viseur holographique"),
				k(8,  "mw19_attachment_vm_ar_mike4_xmags", "Chargeur 50 coups"),
				k(9,  "mw19_att_vm_4x_east01_tall", "Optique x3"),
				k(10, "mw19_att_perk_fmj", "Balles blindées"),
			},
			swat = {
				k(2, "mw19_att_vm_holo_east01", "Viseur holographique"),
				k(2, "mw19_attachment_vm_ar_mike4_laser01", "Laser tactique"),
				k(2, "mw19_attachment_vm_ar_mike4_angledgrip02", "Poignée avant tactique"),
				k(4, "mw19_att_vm_hybrid_west02", "Hybride x3"),
				k(6, "mw19_att_vm_silencer04", "Silencieux tactique"),
				k(6, "mw19_attachment_vm_ar_mike4_xmags", "Chargeur 50 coups"),
				k(7, "mw19_att_perk_fmj", "Balles blindées"),
			},
			chief = {
				k(0, "mw19_attachment_vm_ar_mike4_laser01", "Laser tactique"),
				k(0, "mw19_attachment_vm_ar_mike4_angledgrip02", "Poignée avant tactique"),
				k(0, "mw19_attachment_vm_ar_mike4_xmags", "Chargeur 50 coups"),
				k(0, "mw19_att_vm_4x_east01_tall", "Optique x3"),
				k(0, "mw19_att_perk_fmj", "Balles blindées"),
			},
		} },

	 
	{ id = "mp5", class = "tfa_mw19_mpapa5", name = "MP5", stock = 3, ammo = 120, weight = 2, sort = 40,
		jobs = { "swat" },
		kits = {
			swat = {
				k(1, "mw19_attachment_vm_sm_mpapa5_laser01", "Laser tactique"),
				k(1, "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
				k(2, "mw19_attachment_vm_sm_mpapa5_angledgrip02", "Poignée avant tactique"),
				k(3, "mw19_att_vm_holo_east01", "Viseur holographique"),
				k(3, "mw19_attachment_vm_sm_mpapa5_mag_xmag", "Chargeur 45 coups"),
				k(5, "mw19_att_vm_silencer02", "Silencieux monolithique"),
			},
		} },

	{ id = "mp7", class = "tfa_mw19_mpapa7", name = "MP7", stock = 2, ammo = 160, weight = 2, sort = 41,
		jobs = { "swat" }, ranks = { swat = 3 },
		kits = {
			swat = {
				k(3, "mw19_att_vm_holo_east01", "Viseur holographique"),
				k(3, "mw19_attachment_vm_sm_mpapa7_laser01", "Laser tactique"),
				k(3, "mw19_attachment_vm_sm_mpapa7_angledgrip02", "Poignée avant tactique"),
				k(5, "mw19_attachment_vm_sm_mpapa7_mmags", "Chargeur 50 coups"),
				k(6, "mw19_att_vm_silencer04", "Silencieux tactique"),
			},
		} },

	 
	{ id = "ebr14", class = "tfa_mw19_mike14", name = "EBR-14", stock = 1, ammo = 40, weight = 3, sort = 50,
		jobs = { "swat" }, ranks = { swat = 4 },
		kits = {
			swat = {
				k(4, "mw19_att_vm_4x_east01_tall", "Optique x3"),
				k(4, "mw19_attachment_vm_sn_mike14_bipodgrip", "Poignée bipied"),
				k(8, "mw19_att_vm_silencer03", "Silencieux léger"),
			},
		} },

	{ id = "hdr", class = "tfa_mw19_hdromeo", name = "HDR", stock = 1, ammo = 15, weight = 3, sort = 51,
		jobs = { "swat" }, ranks = { swat = 7 },
		kits = {
			swat = {
				k(7, "mw19_attachment_vm_sn_hdromeo_snprscope", "Lunette HDR"),
			},
		} },

	 
	{ id = "fumigene", class = "weapon_smokenade", name = "Grenade fumigène", stock = 6, ammo = 1, weight = 1, gear = true, sort = 60,
		ranks = { police = 5, swat = 1 } },
	{ id = "lacrymo", class = "weapon_gasnade", name = "Grenade lacrymogène", stock = 6, ammo = 1, weight = 1, gear = true, sort = 61,
		ranks = { police = 5, swat = 1 } },

	 
	 
	 
	 
	 
	{ id = "traceur",  class = "mrp_gps_launcher",    name = "Lance-traceur",    stock = 2, ammo = 4, weight = 1, gear = true, sort = 74,
		ranks = { police = 3 } },

	 
	{ id = "drone",    class = "mrp_police_drone_remote", name = "Drone d'intervention", stock = 1, ammo = 0, weight = 1, gear = true,
		cooldown = 600, sort = 80, ranks = { police = 5, swat = 3, chief = 0 } },
}

















A.ConvoyDefaults = {
	{ id = "cv_matraque", class = "mrp_police_matraque", name = "Matraque", stock = 50, ammo = 0, weight = 1, sort = 100,
		jobs = { "convoyeur" }, gear = true },

	{ id = "cv_glock", class = "tfa_mw19_glock", name = "Glock", stock = 50, ammo = 26, weight = 1, sort = 101,
		jobs = { "convoyeur" }, ranks = { convoyeur = 2 },
		kits = {
			convoyeur = {
				k(3, "mw19_att_vm_laser01_pstl", "Laser tactique"),
				k(3, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(4, "mw19_att_vm_pi_golf21_mag_xmags", "Chargeur 17 coups"),
			},
		} },

	{ id = "cv_grau", class = "tfa_mw19_sierra552", name = "Grau 5.56", stock = 50, ammo = 60, weight = 3, sort = 102,
		jobs = { "convoyeur" }, ranks = { convoyeur = 4 },
		kits = {
			convoyeur = {
				k(5, "mw19_att_vm_minireddot01_tall", "Mini reflex"),
				k(5, "mw19_attachment_vm_ar_sierra552_laser01", "Laser tactique"),
				k(5, "mw19_attachment_vm_ar_sierra552_angledgrip02", "Poignée avant tactique"),
			},
		} },
}




















A.ACUDefaults = {
	{ id = "acu_m9", class = "tfa_mw19_m9", name = "M9A3", stock = 4, ammo = 60, weight = 1, sort = 12,
		jobs = { "acu" }, issue = true,
		kits = {
			acu = {
				k(2, "mw19_att_vm_pi_mike9_laser01", "Laser tactique"),
				k(3, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(4, "mw19_attachment_vm_pi_mike9_xmags", "Chargeur 18 coups"),
				k(5, "mw19_att_vm_pi_mike9_soh", "Dextérité"),
			},
		} },

	{ id = "acu_357", class = "tfa_mw19_357", name = "Revolver .357", stock = 2, ammo = 36, weight = 1, sort = 13,
		jobs = { "acu" }, ranks = { acu = 3 },
		kits = {
			acu = {
				k(3, "mw19_att_vm_pi_cpapa_barrel_short", "Canon court"),
				k(4, "mw19_att_vm_pi_cpapa_laser01", "Laser tactique"),
				k(5, "mw19_attachment_vm_pi_cpapa_loader_snake", "Chargeur rapide"),
			},
		} },

	{ id = "acu_scorpion", class = "tfa_mw19_secho", name = "Scorpion", stock = 2, ammo = 120, weight = 2, sort = 42,
		jobs = { "acu" }, ranks = { acu = 4 },
		kits = {
			acu = {
				k(4, "mw19_attachment_vm_sm_secho_barshort", "Canon court"),
				k(4, "mw19_attachment_vm_sm_secho_laser01", "Laser tactique"),
				k(5, "mw19_att_vm_minireddot01_tall", "Mini reflex"),
			},
		} },
}







A.MaskDefaults = {
	{ id = "masque_gaz", class = "mrp_masque_gaz", name = "Masque à gaz", stock = 8, ammo = 0, weight = 1, gear = true, sort = 62,
		jobs = { "police", "swat", "chief" } },
}







 
 
A.BrecheDefaults = {
	{ id = "breche", class = "mrp_charge_breche", name = "Charge de brèche", stock = 4, ammo = 2, weight = 1, gear = true, sort = 63,
		jobs = { "swat" } },
}

A.RadarDefaults = {
	{ id = "radar", class = "mrp_police_radar", name = "Radar de vitesse", stock = 6, ammo = 0, weight = 1, gear = true, sort = 76,
		jobs = { "police" } },
}







A.ACUPatch = {
	m680    = { ranks = { acu = 3 }, kits = { acu = {
		k(3, "mw19_attachment_vm_sh_romeo870_laser01", "Laser tactique"),
		k(5, "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
	} } },
	traceur = { ranks = { acu = 1 } },
	drone   = { ranks = { acu = 4 } },

	 
	m4a1     = { jobs = { "police", "swat", "chief" } },
	fumigene = { jobs = { "police", "swat", "chief" } },
	lacrymo  = { jobs = { "police", "swat", "chief" } },
}















A.GardeDefaults = {
	{ id = "gm_matraque", class = "mrp_police_matraque", name = "Matraque", stock = 6, ammo = 0, weight = 1, sort = 110,
		jobs = { "gardemaire" }, issue = true, gear = true },

	{ id = "gm_glock", class = "tfa_mw19_glock", name = "Glock", stock = 4, ammo = 52, weight = 1, sort = 111,
		jobs = { "gardemaire" }, ranks = { gardemaire = 2 },
		kits = {
			gardemaire = {
				k(3, "mw19_att_vm_laser01_pstl", "Laser tactique"),
				k(4, "mw19_att_vm_minireddot01", "Mini reflex"),
				k(4, "mw19_att_vm_pi_golf21_mag_xmags", "Chargeur 17 coups"),
			},
		} },

	{ id = "gm_m4", class = "tfa_mw19_mike4", name = "M4A1", stock = 1, ammo = 120, weight = 3, sort = 112,
		jobs = { "gardemaire" }, ranks = { gardemaire = 5 },
		kits = {
			gardemaire = {
				k(5, "mw19_attachment_vm_ar_mike4_laser01", "Laser tactique"),
				k(5, "mw19_att_vm_minireddot01_tall", "Viseur reflex"),
			},
		} },
}

