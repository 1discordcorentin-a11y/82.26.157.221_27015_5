-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/sh_config.lua




















MRP_Tat = MRP_Tat or {}

local T = MRP_Tat

T.DesignDir = "modernlyrp/tatouages/"

 
T.Kinds = {
	tat = {
		title = "Salon de tatouage", one = "tatouage", many = "tatouages", the = "le tatouage",
		mine = "Mes tatouages", chosen = "Tatouage choisi", worn = "Tatouage posé", designs = "Motifs",
		erase = "Effacer au laser", eraseVerb = "Le laser efface", eraseTitle = "Effacer le tatouage",
		buyTitle = "Se faire tatouer", subtitle = "Choisissez un motif, cliquez sur votre corps pour le poser, "
			.. "ajoutez-en autant que vous voulez.",
	},
	scar = {
		title = "Chirurgien", one = "cicatrice", many = "cicatrices", the = "la cicatrice",
		mine = "Mes cicatrices", chosen = "Cicatrice choisie", worn = "Cicatrice posée", designs = "Cicatrices",
		erase = "Chirurgie réparatrice", eraseVerb = "Le chirurgien fait disparaître",
		eraseTitle = "Faire disparaître la cicatrice",
		buyTitle = "Passer au bloc", subtitle = "Balafres, sutures, brûlures : choisissez, cliquez sur votre corps "
			.. "ou votre visage pour la poser, réglez-la.",
	},
}

 
T.Categories = {
	{ id = "animaux", name = "Animaux" },
	{ id = "tribal", name = "Tribal et celtique" },
	{ id = "japonais", name = "Japonais" },
	{ id = "geo", name = "Géométrique" },
	{ id = "sombre", name = "Sombre" },
	{ id = "symboles", name = "Symboles" },
	{ id = "petits", name = "Petits motifs" },
	{ id = "zodiaque", name = "Zodiaque" },
	{ id = "foi", name = "Amour et foi" },
	{ id = "nature", name = "Nature" },

	{ id = "balafres", name = "Balafres et entailles", kind = "scar" },
	{ id = "chirurgie", name = "Opérations et sutures", kind = "scar" },
	{ id = "griffures", name = "Griffures et morsures", kind = "scar" },
	{ id = "brulures", name = "Brûlures et impacts", kind = "scar" },
}

 
 
 
 
 
T.Designs = {
	 
	{ id = "lion", name = "Lion", cat = "animaux", price = 6250 },
	{ id = "tigre", name = "Tigre", cat = "animaux", price = 6250 },
	{ id = "panthere", name = "Panthère", cat = "animaux", price = 7500 },
	{ id = "loup", name = "Loup", cat = "animaux", price = 6250 },
	{ id = "ours", name = "Ours", cat = "animaux", price = 6250 },
	{ id = "aigle", name = "Aigle", cat = "animaux", price = 5000 },
	{ id = "hirondelle", name = "Hirondelle", cat = "animaux", price = 3750 },
	{ id = "corbeau", name = "Corbeau", cat = "animaux", price = 4500 },
	{ id = "hibou", name = "Hibou", cat = "animaux", price = 5000 },
	{ id = "koi", name = "Carpe koï", cat = "animaux", price = 6250 },
	{ id = "requin", name = "Requin", cat = "animaux", price = 4500 },
	{ id = "pieuvre", name = "Pieuvre", cat = "animaux", price = 7000 },
	{ id = "dragon", name = "Dragon", cat = "animaux", price = 8750 },
	{ id = "serpent", name = "Serpent", cat = "animaux", price = 6250 },
	{ id = "scorpion", name = "Scorpion", cat = "animaux", price = 3750 },
	{ id = "araignee", name = "Araignée", cat = "animaux", price = 3000 },
	{ id = "cerf", name = "Cerf", cat = "animaux", price = 5500 },
	{ id = "chauvesouris", name = "Chauve-souris", cat = "animaux", price = 3000 },
	{ id = "papillon", name = "Papillon", cat = "animaux", price = 3750 },
	 
	{ id = "crane", name = "Crâne", cat = "sombre", price = 5000 },
	{ id = "cranecouronne", name = "Crâne couronné", cat = "sombre", price = 6250 },
	{ id = "faucheuse", name = "Faucheuse", cat = "sombre", price = 7500 },
	{ id = "taureau", name = "Crâne de taureau", cat = "sombre", price = 5000 },
	{ id = "clown", name = "Clown", cat = "sombre", price = 5500 },
	{ id = "toile", name = "Toile d'araignée", cat = "sombre", price = 3000 },
	{ id = "revolver", name = "Revolver", cat = "sombre", price = 5000 },
	{ id = "dague", name = "Dague", cat = "sombre", price = 3750 },
	{ id = "larme", name = "Larme", cat = "petits", price = 2000 },
	 
	{ id = "ancre", name = "Ancre", cat = "symboles", price = 3750 },
	{ id = "etoile", name = "Étoile nautique", cat = "symboles", price = 2500 },
	{ id = "boussole", name = "Boussole", cat = "symboles", price = 5000 },
	{ id = "montre", name = "Montre à gousset", cat = "symboles", price = 5000 },
	{ id = "des", name = "Dés", cat = "symboles", price = 3000 },
	{ id = "oeil", name = "Œil", cat = "symboles", price = 3750 },
	{ id = "eclair", name = "Éclair", cat = "petits", price = 2000 },
	{ id = "lune", name = "Lune et étoiles", cat = "symboles", price = 3000 },
	{ id = "soleil", name = "Soleil", cat = "symboles", price = 3000 },
	{ id = "trefle", name = "Trèfle", cat = "symboles", price = 2500 },
	{ id = "fer", name = "Fer à cheval", cat = "symboles", price = 5000 },
	{ id = "argent", name = "Sac d'argent", cat = "symboles", price = 4500 },
	{ id = "coeurnoir", name = "Cœur noir", cat = "petits", price = 2000 },
	{ id = "couronne", name = "Couronne", cat = "symboles", price = 5000 },
	{ id = "masques", name = "Masques de théâtre", cat = "symboles", price = 5500 },
	 
	{ id = "coeur", name = "Cœur sacré", cat = "foi", price = 5000 },
	{ id = "coeurail", name = "Cœur ailé", cat = "foi", price = 4500 },
	{ id = "coeurdague", name = "Cœur et dague", cat = "foi", price = 5000 },
	{ id = "croix", name = "Croix", cat = "foi", price = 2500 },
	{ id = "croixgothique", name = "Croix gothique", cat = "foi", price = 3750 },
	{ id = "mainspriere", name = "Mains en prière", cat = "foi", price = 6250 },
	{ id = "ailes", name = "Ailes", cat = "foi", price = 6250 },
	 
	{ id = "rose", name = "Rose", cat = "nature", price = 3750 },
	{ id = "lotus", name = "Lotus", cat = "nature", price = 4500 },
	{ id = "cerisier", name = "Cerisier", cat = "japonais", price = 5000 },
	{ id = "vague", name = "La vague", cat = "japonais", price = 7500 },
	{ id = "flammes", name = "Flammes", cat = "nature", price = 3000 },
	 
	{ id = "tribal", name = "Tribal", cat = "tribal", price = 6250 },
	{ id = "maori", name = "Bande maorie", cat = "tribal", price = 6250 },
	{ id = "mandala", name = "Mandala", cat = "geo", price = 6250 },
	{ id = "barbele", name = "Fil barbelé", cat = "tribal", price = 4500 },
	{ id = "chaine", name = "Chaîne", cat = "tribal", price = 4500 },
	{ id = "samourai", name = "Samouraï", cat = "japonais", price = 8750 },

	 
	 
	{ id = "bandetribale1", name = "Bande tribale I", cat = "tribal", price = 4500 },
	{ id = "bandetribale2", name = "Bande tribale II", cat = "tribal", price = 4500 },
	{ id = "bandetribale3", name = "Bande tribale III", cat = "tribal", price = 4500 },
	{ id = "polynesien1", name = "Polynésien", cat = "tribal", price = 7500 },
	{ id = "soleiltribal", name = "Soleil tribal", cat = "tribal", price = 3750 },
	{ id = "dragontribal", name = "Dragon tribal", cat = "tribal", price = 6250 },
	{ id = "tigretribal", name = "Tigre tribal", cat = "tribal", price = 6250 },
	{ id = "scorpiontribal", name = "Scorpion tribal", cat = "tribal", price = 4500 },
	{ id = "coeurtribal", name = "Cœur tribal", cat = "tribal", price = 3750 },
	{ id = "croixtribale", name = "Croix tribale", cat = "tribal", price = 3750 },
	{ id = "ailestribales", name = "Ailes tribales", cat = "tribal", price = 5500 },
	{ id = "cranetribal", name = "Crâne tribal", cat = "tribal", price = 5000 },
	{ id = "tortue", name = "Tortue polynésienne", cat = "tribal", price = 5500 },
	{ id = "gecko", name = "Gecko tribal", cat = "tribal", price = 3750 },
	{ id = "aigletribal", name = "Aigle tribal", cat = "tribal", price = 6250 },
	{ id = "louptribal", name = "Loup tribal", cat = "tribal", price = 6250 },
	{ id = "colonne", name = "Colonne tribale", cat = "tribal", price = 5500 },
	{ id = "celte1", name = "Nœud celtique I", cat = "tribal", price = 4500 },
	{ id = "celte2", name = "Nœud celtique II", cat = "tribal", price = 4500 },
	{ id = "croixceltique", name = "Croix celtique", cat = "tribal", price = 5000 },
	{ id = "bandeceltique", name = "Bande celtique", cat = "tribal", price = 4500 },
	{ id = "triskel", name = "Triskèle", cat = "tribal", price = 3000 },
	{ id = "hannya", name = "Masque hannya", cat = "japonais", price = 7500 },
	{ id = "oni", name = "Masque oni", cat = "japonais", price = 7500 },
	{ id = "pivoine", name = "Pivoine", cat = "japonais", price = 5500 },
	{ id = "tetedragon", name = "Tête de dragon", cat = "japonais", price = 7500 },
	{ id = "grue", name = "Grue", cat = "japonais", price = 6250 },
	{ id = "kitsune", name = "Kitsune", cat = "japonais", price = 6250 },
	{ id = "loupgeo", name = "Loup géométrique", cat = "geo", price = 5500 },
	{ id = "cerfgeo", name = "Cerf géométrique", cat = "geo", price = 5500 },
	{ id = "geometrie", name = "Géométrie sacrée", cat = "geo", price = 5000 },
	{ id = "mandala2", name = "Mandala pointillé", cat = "geo", price = 6250 },
	{ id = "bateau", name = "Voilier", cat = "symboles", price = 7500 },
	{ id = "phare", name = "Phare", cat = "symboles", price = 6250 },
	{ id = "sablier", name = "Sablier", cat = "symboles", price = 5000 },
	{ id = "pirate", name = "Tête de mort", cat = "sombre", price = 3750 },
	{ id = "gouvernail", name = "Gouvernail", cat = "symboles", price = 4500 },
	{ id = "micro", name = "Micro", cat = "symboles", price = 4500 },
	{ id = "troispoints", name = "Trois points", cat = "petits", price = 1000 },
	{ id = "cinqpoints", name = "Cinq points", cat = "petits", price = 1000 },
	{ id = "etoilepleine", name = "Petite étoile", cat = "petits", price = 1250 },
	{ id = "croixpleine", name = "Petite croix", cat = "petits", price = 1250 },
	{ id = "infini", name = "Infini", cat = "petits", price = 1500 },
	{ id = "fleche", name = "Flèche", cat = "petits", price = 1250 },
	{ id = "avion", name = "Avion en papier", cat = "petits", price = 1750 },
	{ id = "pouls", name = "Battement de cœur", cat = "petits", price = 1750 },
	{ id = "note", name = "Note de musique", cat = "petits", price = 1250 },
	{ id = "coeurcontour", name = "Cœur", cat = "petits", price = 1250 },
	{ id = "couronnesimple", name = "Petite couronne", cat = "petits", price = 1750 },
	{ id = "z_belier", name = "Bélier", cat = "zodiaque", price = 1500 },
	{ id = "z_taureau", name = "Taureau", cat = "zodiaque", price = 1500 },
	{ id = "z_gemeaux", name = "Gémeaux", cat = "zodiaque", price = 1500 },
	{ id = "z_cancer", name = "Cancer", cat = "zodiaque", price = 1500 },
	{ id = "z_lion", name = "Lion (signe)", cat = "zodiaque", price = 1500 },
	{ id = "z_vierge", name = "Vierge", cat = "zodiaque", price = 1500 },
	{ id = "z_balance", name = "Balance", cat = "zodiaque", price = 1500 },
	{ id = "z_scorpion", name = "Scorpion (signe)", cat = "zodiaque", price = 1500 },
	{ id = "z_sagittaire", name = "Sagittaire", cat = "zodiaque", price = 1500 },
	{ id = "z_capricorne", name = "Capricorne", cat = "zodiaque", price = 1500 },
	{ id = "z_verseau", name = "Verseau", cat = "zodiaque", price = 1500 },
	{ id = "z_poissons", name = "Poissons", cat = "zodiaque", price = 1500 },
	{ id = "arbre", name = "Arbre de vie", cat = "nature", price = 6250 },
	{ id = "plume", name = "Plume", cat = "nature", price = 3000 },
	{ id = "montagne", name = "Montagnes", cat = "nature", price = 3750 },
	{ id = "foret", name = "Forêt", cat = "nature", price = 4500 },
	{ id = "tournesol", name = "Tournesol", cat = "nature", price = 4500 },
	{ id = "phenix", name = "Phénix", cat = "animaux", price = 8750 },
	{ id = "renard", name = "Renard", cat = "animaux", price = 5500 },
	{ id = "elephant", name = "Éléphant", cat = "animaux", price = 6250 },
	{ id = "colibri", name = "Colibri", cat = "animaux", price = 3750 },
	{ id = "gorille", name = "Gorille", cat = "animaux", price = 6250 },
	{ id = "cobra", name = "Cobra", cat = "animaux", price = 5500 },
	{ id = "meduse", name = "Méduse", cat = "animaux", price = 5000 },
	 
	 
	 
	{ id = "pop67", name = "67 pop", cat = "symboles", price = 6250, gold = 200000 },

	 
	{ id = "cic_balafre", name = "Balafre", cat = "balafres", price = 3750 },
	{ id = "cic_balafre_double", name = "Double balafre", cat = "balafres", price = 4500 },
	{ id = "cic_balafre_croix", name = "Balafres croisées", cat = "balafres", price = 5000 },
	{ id = "cic_balafre_courbe", name = "Balafre en croissant", cat = "balafres", price = 3750 },
	{ id = "cic_entaille", name = "Entaille", cat = "balafres", price = 2250 },
	{ id = "cic_sourcil", name = "Sourcil fendu", cat = "balafres", price = 2250 },
	{ id = "cic_couteau", name = "Coup de couteau", cat = "balafres", price = 3000 },
	{ id = "cic_dechiree", name = "Plaie déchirée", cat = "balafres", price = 3750 },
	{ id = "cic_fouet", name = "Coup de fouet", cat = "balafres", price = 3000 },
	{ id = "cic_quadrillage", name = "Entailles croisées", cat = "balafres", price = 4500 },
	{ id = "cic_suture", name = "Suture", cat = "chirurgie", price = 3750 },
	{ id = "cic_suture_courbe", name = "Suture courbe", cat = "chirurgie", price = 3750 },
	{ id = "cic_suture_y", name = "Suture en Y", cat = "chirurgie", price = 5000 },
	{ id = "cic_thorax", name = "Opération du cœur", cat = "chirurgie", price = 5500 },
	{ id = "cic_points", name = "Points de suture", cat = "chirurgie", price = 2250 },
	{ id = "cic_vaccin", name = "Marque de vaccin", cat = "chirurgie", price = 1500 },
	{ id = "cic_keloide", name = "Chéloïde", cat = "chirurgie", price = 3750 },
	{ id = "cic_griffes", name = "Coups de griffes", cat = "griffures", price = 4500 },
	{ id = "cic_griffes4", name = "Griffures", cat = "griffures", price = 4500 },
	{ id = "cic_morsure", name = "Morsure", cat = "griffures", price = 3750 },
	{ id = "cic_balle", name = "Impact de balle", cat = "brulures", price = 5000 },
	{ id = "cic_eclats", name = "Éclats", cat = "brulures", price = 4500 },
	{ id = "cic_brulure", name = "Brûlure", cat = "brulures", price = 5000 },
	{ id = "cic_cigarette", name = "Brûlures de cigarette", cat = "brulures", price = 3000 },
	{ id = "cic_acide", name = "Brûlure d'acide", cat = "brulures", price = 5500 },
}

T.CategoryById = {}
for _, c in ipairs(T.Categories) do
	c.kind = c.kind or "tat"
	T.CategoryById[c.id] = c
end

T.DesignById = {}
for i, d in ipairs(T.Designs) do
	d.order = i
	d.kind = T.CategoryById[d.cat] and T.CategoryById[d.cat].kind or "tat"
	T.DesignById[d.id] = d
end









T.ImageVersion = { scar = "_v4" }

function T.DesignImage(d)
	d = istable(d) and d or T.DesignById[d]
	if not d then return nil end

	return d.id .. (T.ImageVersion[d.kind] or "")
end

 
function T.KindOf(it)
	local d = T.DesignById[istable(it) and it.design or it]
	return d and d.kind or "tat"
end











T.Regions = {
	{ id = "bras_d", name = "Bras droit", chain = { "R_UpperArm", "R_Forearm" }, size = 5 },
	{ id = "bras_g", name = "Bras gauche", chain = { "L_UpperArm", "L_Forearm" }, size = 5 },
	{ id = "mains", name = "Mains (les deux)", chain = { "R_Hand" }, size = 2.6 },
	{ id = "torse", name = "Torse, dos et cou", chain = { "Spine", "Spine1", "Spine2", "Spine4", "Neck1" }, size = 6 },
	{ id = "visage", name = "Visage", chain = { "Head1" }, size = 1.4 },
}

T.RegionById = {}
for _, r in ipairs(T.Regions) do T.RegionById[r.id] = r end

 
T.BoneRegion = {
	R_UpperArm = "bras_d", R_Forearm = "bras_d", R_Clavicle = "bras_d",
	L_UpperArm = "bras_g", L_Forearm = "bras_g", L_Clavicle = "bras_g",
	R_Hand = "mains", L_Hand = "mains",
	Pelvis = "torse", Spine = "torse", Spine1 = "torse", Spine2 = "torse", Spine4 = "torse", Neck1 = "torse",
	Head1 = "visage",
}












 
 
 
 
 
T.ItemKeys = { "t", "around", "size", "rot", "flip", "sw", "sh", "op" }
T.ItemLimits = {
	t = { 0, 1000 }, around = { -180, 180 }, size = { 5, 240 }, rot = { -180, 180 }, flip = { 0, 1 },
	sw = { 25, 400 }, sh = { 25, 400 }, op = { 10, 100 },
}
local DEFAULTS = { t = 500, sw = 100, sh = 100, op = 100 }

T.MaxTattoos = 24       
T.MaxDesignId = 32

 
function T.CleanItem(it)
	if not istable(it) then return nil end

	local region = T.RegionById[it.region]
	local design = T.DesignById[it.design]
	if not region or not design then return nil end

	local out = { region = region.id, design = design.id, id = tonumber(it.id) }

	for _, k in ipairs(T.ItemKeys) do
		local v = tonumber(it[k])
		local lim = T.ItemLimits[k]

		if not v or v ~= v then
			v = k == "size" and math.Round(region.size * 10) or DEFAULTS[k] or 0
		end

		out[k] = math.Clamp(math.Round(v), lim[1], lim[2])
	end

	return out
end

 
function T.ItemsText(items)
	local parts = {}

	for _, it in ipairs(items) do
		parts[#parts + 1] = ("%d:%s:%s:%d:%d:%d:%d:%d:%d:%d:%d"):format(it.id or 0, it.region, it.design,
			it.t, it.around, it.size, it.rot, it.flip or 0, it.sw or 100, it.sh or 100, it.op or 100)
	end

	return table.concat(parts, ";")
end

function T.ParseItems(text)
	local out = {}

	for part in string.gmatch(text or "", "[^;]+") do
		 
		 
		local f = string.Explode(":", part)
		local ok = #f >= 7 and #f <= 11 and f[1]:match("^%d+$") and f[2]:match("^[%w_]+$") and f[3]:match("^[%w_]+$")

		for i = 4, #f do
			if ok and not f[i]:match("^%-?%d+$") then ok = false end
		end

		local it = ok and T.CleanItem({ id = f[1], region = f[2], design = f[3], t = f[4], around = f[5],
			size = f[6], rot = f[7], flip = f[8], sw = f[9], sh = f[10], op = f[11] })

		if it then out[#out + 1] = it end
	end

	return out
end

 
 
 
 
 
function T.DragItem(it, right, up, len)
	local region = T.RegionById[it.region]
	local out = table.Copy(it)
	local hanging = region and (region.id == "bras_d" or region.id == "bras_g" or region.id == "mains")

	len = math.max(len or 20, 1)
	out.t = out.t + (hanging and -up or up) / len * 1000

	if region and (region.id == "bras_d" or region.id == "bras_g") then
		out.around = out.around + right * 24
	else
		out.around = out.around + right * 8
	end

	out.around = (out.around + 180) % 360 - 180

	return T.CleanItem(out)
end

 
 
 
 
 
T.MirrorRegion = { bras_d = "bras_g", bras_g = "bras_d" }

function T.MirrorItem(it)
	if it.region == "mains" then return nil end

	local other = T.MirrorRegion[it.region]

	 
	 
	if not other and (math.abs(it.around) <= 6 or math.abs(it.around) >= 174) then return nil end

	return T.CleanItem({
		region = other or it.region, design = it.design, t = it.t, size = it.size, sw = it.sw, sh = it.sh, op = it.op,
		around = -it.around, rot = -it.rot, flip = 1 - (it.flip or 0),
	})
end

T.NW = "mrp_tat"








T.NWParts = 8

local PART_MAX = 500

function T.NWKey(i)
	return i == 1 and T.NW or (T.NW .. i)
end

 
function T.SplitText(text)
	local parts, cur = {}, ""

	for item in string.gmatch(text or "", "[^;]+") do
		if cur ~= "" and #cur + 1 + #item > PART_MAX then
			parts[#parts + 1] = cur
			cur = item
		else
			cur = cur == "" and item or (cur .. ";" .. item)
		end
	end

	if cur ~= "" then parts[#parts + 1] = cur end

	return parts
end

 
function T.WornText(ply)
	local text = ply:GetNW2String(T.NW, "")

	for i = 2, T.NWParts do
		local part = ply:GetNW2String(T.NWKey(i), "")
		if part ~= "" then text = text .. ";" .. part end
	end

	return text
end
T.MaxTitle = 40

