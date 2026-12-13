-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/sh_config.lua
































MRP_Style = MRP_Style or {}

local S = MRP_Style

S.Kinds = {
	{ id = "walk", name = "Démarches", one = "démarche", icon = "arrowright",
		help = "Votre façon de marcher, et parfois de courir. Elle se voit au pas comme au trot." },
	{ id = "run", name = "Courses", one = "course", icon = "gauge",
		help = "Votre façon de courir, en sprint ({touche:+speed}). Elle se combine avec votre démarche." },
	{ id = "idle", name = "Postures", one = "posture", icon = "user",
		help = "Votre façon de vous tenir quand vous ne bougez pas." },
	{ id = "face", name = "Expressions", one = "expression", icon = "smiley",
		help = "Le visage que vous gardez en permanence. La parole et le clignement des yeux restent." },
}

S.KindById = {}
for _, k in ipairs(S.Kinds) do S.KindById[k.id] = k end

S.Tiers = {
	classique = { name = "Classique", mult = 1 },
	signature = { name = "Signature", mult = 2 },
}

 
 
 
S.DefaultPrice = { walk = 7500, run = 5000, idle = 5000, face = 4000 }

 
 
 













local function face(...)
	local out = {}

	for _, part in ipairs({ ... }) do
		for k, v in pairs(part) do out[k] = v end
	end

	return out
end

local function both(name, w)
	return { ["right_" .. name] = w, ["left_" .. name] = w }
end

local function one(name, w)
	return { [name] = w }
end

 
local function sym(t)
	return { L = t, R = t }
end

S.Forbidden = {
	jaw_drop = true, right_part = true, left_part = true,
	right_mouth_drop = true, left_mouth_drop = true, blink = true,
}

 
 
 

S.Catalog = {
	 
	



	{ id = "w_caid", kind = "walk", tier = "signature", name = "Caïd",
		desc = "Le buste en arrière, les épaules qui roulent, les bras écartés : la rue est à lui.",
		layer = { lean = -3, head = -2, tilt = 4, twist = 9, roll = 2, bob = 1.2, nod = 3,
			armsOut = 10, swing = 4, elbow = 12, shrug = 2, jerk = 0.8 } },
	{ id = "w_saccade", kind = "walk", tier = "signature", name = "Saccadé",
		desc = "Chaque pas claque : la tête et les épaules marquent le rythme, sec.",
		layer = { twist = 7, nod = 7, bob = 1.2, swing = 8, pump = 5, head = 1, jerk = 0.25 } },
	{ id = "w_huppe", kind = "walk", tier = "signature", name = "Huppé",
		desc = "Le menton haut, la poitrine sortie, les bras qui bougent à peine.",
		layer = { chest = 7, head = -9, lean = -2, swing = -4, armsOut = -1, elbow = 12, twist = 2,
			bob = 0.3, shrug = -2 } },
	{ id = "w_dehanche", kind = "walk", tier = "signature", name = "Déhanché",
		desc = "Les hanches qui balancent d'une jambe sur l'autre, le menton levé.",
		layer = { hips = 2.5, roll = 5, head = -5, chest = 3, swing = 3, twist = -3, elbow = 8, jerk = 0.9 } },
	{ id = "w_costaud", kind = "walk", tier = "signature", name = "Costaud",
		desc = "Les bras loin du corps, les épaules hautes, le torse en avant.",
		layer = { armsOut = 16, shrug = 5, chest = 5, twist = 7, elbow = 15, bob = 0.6, roll = 2 } },
	{ id = "w_nonchalant", kind = "walk", tier = "classique", name = "Nonchalant",
		desc = "Le dos un peu rond, les épaules basses, rien ne presse.",
		layer = { lean = 4, head = 5, shrug = -4, armsOut = 3, swing = 4, twist = 4, bob = 0.8, tilt = -3, jerk = 1.4 } },
	{ id = "w_decide", kind = "walk", tier = "classique", name = "Décidé",
		desc = "Penché vers l'avant, les bras qui battent : il sait où il va.",
		layer = { lean = 7, head = 2, swing = 10, elbow = 18, twist = 4, bob = 0.4 } },
	{ id = "w_las", kind = "walk", tier = "classique", name = "Las",
		desc = "La tête basse, les bras qui pendent, chaque pas pèse.",
		layer = { lean = 9, head = 12, shrug = -5, armsOut = 2, swing = -5, bob = 1.5, nod = 2, jerk = 1.3 } },
	{ id = "w_militaire", kind = "walk", tier = "classique", name = "Au pas",
		desc = "Le dos droit, le menton droit, les bras qui battent la mesure.",
		layer = { chest = 4, head = -2, swing = 12, elbow = 4, jerk = 0.6 } },
	{ id = "w_timide", kind = "walk", tier = "classique", name = "Timide",
		desc = "Les yeux au sol, les épaules rentrées, les bras près du corps.",
		layer = { head = 14, lean = 4, shrug = 4, armsOut = -3, swing = -5, bob = 0.3, chest = -3 } },
	{ id = "w_guilleret", kind = "walk", tier = "classique", name = "Guilleret",
		desc = "Un petit rebond à chaque pas, la tête haute.",
		layer = { bob = 2.5, nod = 4, swing = 8, twist = 3, head = -3, jerk = 0.9 } },
	{ id = "w_raide", kind = "walk", tier = "classique", name = "Raide",
		desc = "Un bras qui ne bouge pas, le pas droit.",
		walk = "walk_suitcase" },

	 
	 
	{ id = "r_souple", kind = "run", tier = "classique", name = "Course souple",
		desc = "Une autre façon de courir, plus relâchée.",
		run = "run_all_02" },
	{ id = "r_panique", kind = "run", tier = "classique", name = "Course paniquée",
		desc = "Quand il court, il court comme s'il était en retard pour tout.",
		run = "run_all_panicked_01" },
	{ id = "r_fonceur", kind = "run", tier = "classique", name = "Course tête baissée",
		desc = "La course tête baissée, épaules en avant.",
		run = "run_all_charging" },
	{ id = "r_couvert", kind = "run", tier = "classique", name = "Course à couvert",
		desc = "Il court les bras sur la tête, comme sous la pluie.",
		run = "run_all_protected" },

	 
	





	{ id = "i_hanches", kind = "idle", tier = "classique", name = "Poings sur les hanches",
		desc = "Les deux mains à la taille, les coudes en dehors.",
		layer = { chest = 3, head = -2, ik = sym({ x = -0.5, a = 1, b = 2, z = 4.5, pole = { -0.4, 1, 0 } }) } },
	{ id = "i_hanche", kind = "idle", tier = "classique", name = "Main sur la hanche",
		desc = "Une main à la taille, l'autre le long du corps.",
		layer = { tilt = 3, ik = { R = { x = -0.5, a = 1, b = 2, z = 4.5, pole = { -0.4, 1, 0 } } } } },
	{ id = "i_croises", kind = "idle", tier = "classique", name = "Bras croisés",
		desc = "Les bras croisés sur la poitrine.",
		layer = { chest = 2, head = -1, ik = {
			 
			 
			R = { x = 10, b = -7, z = 13.5, pole = { 0.5, 1, -0.6 } },
			L = { x = 7.5, b = -7, z = 9, pole = { 0.5, 1, -0.6 } },
		} } },
	{ id = "i_dos", kind = "idle", tier = "classique", name = "Mains dans le dos",
		desc = "Les mains jointes derrière, le dos droit.",
		layer = { chest = 4, head = -3, ik = sym({ x = -6.5, b = 1.5, z = 2.5, pole = { -0.6, 1, 0 } }) } },
	{ id = "i_poches", kind = "idle", tier = "classique", name = "Mains dans les poches",
		desc = "Les mains rangées, les épaules relâchées.",
		layer = { shrug = -2, lean = 2, ik = sym({ x = 2, a = 0.55, b = 3, z = -1.5, pole = { -0.3, 1, -0.2 } }) } },
	{ id = "i_jointes", kind = "idle", tier = "classique", name = "Mains jointes",
		desc = "Les mains croisées devant soi, sage.",
		layer = { head = 2, ik = sym({ x = 6.5, b = 1.6, z = 0.5, pole = { -0.2, 1, -0.3 } }) } },
	{ id = "i_bombe", kind = "idle", tier = "classique", name = "Torse bombé",
		desc = "La poitrine sortie, le menton haut, les bras un peu écartés.",
		layer = { chest = 7, head = -6, shrug = -2, armsOut = 4 } },
	{ id = "i_voute", kind = "idle", tier = "classique", name = "Voûté",
		desc = "Le dos rond, la tête basse, les épaules rentrées.",
		layer = { lean = 6, head = 9, shrug = 4, chest = -4, armsOut = 1 } },
	{ id = "i_detendu", kind = "idle", tier = "classique", name = "Détendu",
		desc = "Le poids sur une jambe, les épaules basses.",
		idle = "idle_all_02" },
	{ id = "i_tendu", kind = "idle", tier = "classique", name = "Tendu",
		desc = "Les poings serrés, prêt à en découdre.",
		idle = "idle_all_angry" },
	{ id = "i_garde", kind = "idle", tier = "classique", name = "Sur ses gardes",
		desc = "Le corps ramassé, l'œil partout.",
		idle = "idle_all_scared" },
	{ id = "i_pose1", kind = "idle", tier = "classique", name = "Pose I",
		desc = "Une pose de mannequin.", idle = "pose_standing_01" },
	{ id = "i_pose2", kind = "idle", tier = "classique", name = "Pose II",
		desc = "Une pose de mannequin.", idle = "pose_standing_02" },
	{ id = "i_pose3", kind = "idle", tier = "classique", name = "Pose III",
		desc = "Une pose de mannequin.", idle = "pose_standing_03" },
	{ id = "i_pose4", kind = "idle", tier = "classique", name = "Pose IV",
		desc = "Une pose de mannequin.", idle = "pose_standing_04" },

	 
	{ id = "f_sourire", kind = "face", tier = "classique", name = "Sourire",
		desc = "Un sourire léger, aimable.",
		flex = face(both("corner_puller", 0.45), both("cheek_raiser", 0.25)) },
	{ id = "f_radieux", kind = "face", tier = "classique", name = "Radieux",
		desc = "Le grand sourire, jusqu'aux yeux.",
		flex = face(both("corner_puller", 0.85), both("cheek_raiser", 0.55), one("smile", 0.3),
			both("lid_tightener", 0.15)) },
	{ id = "f_narquois", kind = "face", tier = "classique", name = "Narquois",
		desc = "Un sourire en coin, d'un seul côté.",
		flex = face(one("right_corner_puller", 0.7), one("right_cheek_raiser", 0.35),
			one("left_lowerer", 0.25), one("right_lid_tightener", 0.2)) },
	{ id = "f_serieux", kind = "face", tier = "classique", name = "Sérieux",
		desc = "Les sourcils un peu bas, la bouche fermée.",
		flex = face(both("lowerer", 0.3), both("lid_tightener", 0.3), one("presser", 0.25)) },
	{ id = "f_froid", kind = "face", tier = "classique", name = "Glacial",
		desc = "Pas une émotion ne passe.",
		flex = face(both("lid_tightener", 0.5), both("lowerer", 0.15), one("presser", 0.35),
			one("tightener", 0.2)) },
	{ id = "f_renfrogne", kind = "face", tier = "classique", name = "Renfrogné",
		desc = "Les sourcils froncés, la moue.",
		flex = face(both("lowerer", 0.8), one("wrinkler", 0.35), both("lid_tightener", 0.45),
			both("corner_depressor", 0.35), one("chin_raiser", 0.3)) },
	{ id = "f_colere", kind = "face", tier = "signature", name = "En colère",
		desc = "Les dents serrées, le regard dur.",
		flex = face(both("lowerer", 1), one("wrinkler", 0.5), both("upper_raiser", 0.3),
			one("tightener", 0.4), both("corner_depressor", 0.2), both("stretcher", 0.3)) },
	{ id = "f_triste", kind = "face", tier = "classique", name = "Triste",
		desc = "Les sourcils relevés au milieu, la bouche qui tombe.",
		flex = face(both("inner_raiser", 0.75), both("lowerer", 0.25), both("corner_depressor", 0.6),
			one("chin_raiser", 0.35), both("lid_droop", 0.2)) },
	{ id = "f_inquiet", kind = "face", tier = "classique", name = "Inquiet",
		desc = "Quelque chose le tracasse.",
		flex = face(both("inner_raiser", 0.6), both("outer_raiser", 0.2), both("lowerer", 0.15),
			both("stretcher", 0.25), both("lid_raiser", 0.2)) },
	{ id = "f_mefiant", kind = "face", tier = "signature", name = "Méfiant",
		desc = "Un sourcil bas, l'autre haut, les yeux plissés.",
		flex = face(one("right_lowerer", 0.7), one("left_outer_raiser", 0.35),
			both("lid_tightener", 0.55), one("presser", 0.2)) },
	{ id = "f_fatigue", kind = "face", tier = "classique", name = "Fatigué",
		desc = "Les paupières lourdes.",
		flex = face(both("lid_droop", 0.65), both("inner_raiser", 0.25), both("corner_depressor", 0.2)) },
	{ id = "f_surpris", kind = "face", tier = "classique", name = "Étonné",
		desc = "Les sourcils hauts, les yeux grands ouverts.",
		flex = face(both("inner_raiser", 0.7), both("outer_raiser", 0.7), both("lid_raiser", 0.5)) },
	{ id = "f_degoute", kind = "face", tier = "classique", name = "Dégoûté",
		desc = "Le nez froncé, la lèvre relevée.",
		flex = face(both("upper_raiser", 0.65), one("wrinkler", 0.55), both("lowerer", 0.35),
			one("chin_raiser", 0.3), both("corner_depressor", 0.2)) },
	{ id = "f_reveur", kind = "face", tier = "classique", name = "Rêveur",
		desc = "Les yeux mi-clos, un demi-sourire.",
		flex = face(both("lid_droop", 0.35), both("inner_raiser", 0.2), both("corner_puller", 0.25)) },
	{ id = "f_hautain", kind = "face", tier = "signature", name = "Hautain",
		desc = "Le regard par-dessus, le menton relevé.",
		flex = face(both("outer_raiser", 0.35), both("lid_droop", 0.35), one("chin_raiser", 0.4),
			one("presser", 0.2)) },
	{ id = "f_complice", kind = "face", tier = "signature", name = "Complice",
		desc = "Un œil plissé et un sourire, comme un clin d'œil qui dure.",
		flex = face(one("left_lid_closer", 0.6), one("left_cheek_raiser", 0.5),
			one("right_corner_puller", 0.6), one("left_corner_puller", 0.3)) },
}

S.ById = {}

for i, item in ipairs(S.Catalog) do
	item.order = i
	S.ById[item.id] = item

	 
	if item.flex then
		for name in pairs(item.flex) do
			if S.Forbidden[name] then item.flex[name] = nil end
		end
	end
end

 
function S.Get(id)
	return isstring(id) and S.ById[id] or nil
end

 
function S.OfKind(kind)
	local out = {}

	for _, item in ipairs(S.Catalog) do
		if item.kind == kind then out[#out + 1] = item end
	end

	return out
end


 
 
 

 
S.NW = { walk = "mrp_style.walk", run = "mrp_style.run", idle = "mrp_style.idle", face = "mrp_style.face" }

S.MaxId = 24       
S.MaxTitle = 40    

