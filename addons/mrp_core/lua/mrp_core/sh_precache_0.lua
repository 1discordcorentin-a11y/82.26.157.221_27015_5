-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_precache.lua


















MRP = MRP or {}
MRP.Precache = MRP.Precache or {}

local PC = MRP.Precache

PC.ID = "mrp_precache"
PC.Net = "MRP.Precache.Bilan"

 
PC.Limit = 8192

 
PC.Categories = {
	{ id = "vehicules", label = "Véhicules", help = "Concession (en $ et en Gold) et garages de service : carrosserie, roues et pièces déclarées par le véhicule." },
	{ id = "armes", label = "Armes", help = "Armurerie, armes des métiers et armes permanentes : modèle en main, au sol, et accessoires proposés." },
	{ id = "personnages", label = "Personnages", help = "Corps de base, uniformes, tenues, modèles des métiers et leurs mains." },
	{ id = "entites", label = "Entités du F4", help = "Ce qui s'achète au F4 : entités et cargaisons." },
	{ id = "appris", label = "Appris en jeu", help = "Les modèles apparus en jeu sans être dans un catalogue (objets d'addons, PNJ, décors ajoutés) : notés pendant la partie, préchargés au démarrage suivant. Ce que les joueurs posent au menu de spawn n'y entre pas. Taille de la liste et durée : section « Liste apprise »." },
}

PC.CategoryOf = PC.CategoryOf or {}

for _, cat in ipairs(PC.Categories) do PC.CategoryOf[cat.id] = cat end

local S = MRP.Settings

if not S then return end

S.Addon(PC.ID, "Préchargement", "Les modèles chargés au démarrage, pour qu'ils ne gèlent plus le jeu à leur première sortie.", "layers")

S.Register(PC.ID, {
	key = "on", type = "bool", default = true,
	label = "Précharger les modèles au démarrage",
	help = "Les véhicules, armes et personnages des catalogues sont chargés quand le serveur démarre : les joueurs les chargent pendant l'écran de connexion au lieu de geler en pleine partie. Pris en compte au prochain redémarrage.",
})

S.Section(PC.ID, "categories", "Catégories", "Coupez une catégorie si la mémoire des joueurs pose problème (un jeu en 32 bits plafonne vers 4 Go). Pris en compte au prochain redémarrage.")

for _, cat in ipairs(PC.Categories) do
	S.Register(PC.ID, {
		key = "cat_" .. cat.id, type = "bool", default = true,
		label = cat.label,
		help = cat.help,
	})
end

 
 
 
S.Register(PC.ID, {
	key = "exclus_vehicules", type = "classes", kind = "vehicle", default = "", maxlen = 1500,
	label = "Véhicules jamais préchargés",
	help = "Ces véhicules (carrosserie, roues, pièces) ne sont pas chargés au démarrage, même si la catégorie Véhicules est cochée : ils gèleront le jeu une fois, à leur première sortie. Pris en compte au prochain redémarrage.",
})

S.Register(PC.ID, {
	key = "exclus_armes", type = "classes", kind = "weapon", default = "", maxlen = 1500,
	label = "Armes jamais préchargées",
	help = "Ces armes (modèles en main, au sol et accessoires) ne sont pas chargées au démarrage, même si la catégorie Armes est cochée. Pris en compte au prochain redémarrage.",
})

S.Section(PC.ID, "appris", "Liste apprise", "Les modèles notés en jeu, gardés pour le démarrage suivant. Pris en compte à la prochaine écriture de la liste (au plus tard à l'arrêt du serveur).")

S.Register(PC.ID, {
	key = "appris_max", type = "number", default = 300,
	min = 50, max = 2000, decimals = 0, suffix = " modèles",
	label = "Modèles gardés au plus",
	help = "Au-delà, ceux qu'on a vus le moins récemment sortent de la liste.",
})

S.Register(PC.ID, {
	key = "appris_jours", type = "number", default = 14,
	min = 1, max = 90, decimals = 0, suffix = " jours",
	label = "Oubliés au bout de",
	help = "Un modèle qui n'est pas réapparu depuis ce nombre de jours sort de la liste.",
})

S.Section(PC.ID, "bilan", "Bilan")

S.Register(PC.ID, {
	key = "bilan", type = "action",
	label = "Bilan du préchargement",
	help = "Nombre de modèles, poids, marge sous la limite du moteur, détail par catégorie, fichiers introuvables et modèles chargés en jeu qui n'étaient dans aucun catalogue.",
	button = "Voir le bilan", icon = "gauge", variant = "primary",
	onClick = CLIENT and function()
		net.Start(PC.Net)
		net.SendToServer()
	end or nil,
})

 
 
 
 
 
 
 
 
 
 

MRP.ModelBodygroupsCache = MRP.ModelBodygroupsCache or {}    

local function cstring(f, pos, size)
	if pos <= 0 or pos >= size then return "" end

	f:Seek(pos)

	return string.match(f:Read(math.min(64, size - pos)) or "", "^[^%z]*") or ""
end

 
 
 
 
function MRP.ModelBodygroups(model)
	if not isstring(model) or model == "" then return nil end

	model = string.lower(model)

	local cache = MRP.ModelBodygroupsCache
	local cached = cache[model]
	if cached ~= nil then return cached or nil end

	local f = file.Open(model, "rb", "GAME")
	if not f then
		cache[model] = false

		return nil
	end

	local out = {}

	local ok = pcall(function()
		local size = f:Size()
		if size < 240 then error("trop court") end

		f:Seek(232)
		local count, at = f:ReadLong(), f:ReadLong()
		if count < 0 or count > 64 or at <= 0 or at + count * 16 > size then error("parties illisibles") end

		for i = 0, count - 1 do
			local o = at + i * 16

			f:Seek(o)
			local nameAt, models, _, modelAt = f:ReadLong(), f:ReadLong(), f:ReadLong(), f:ReadLong()

			local part = { index = i, name = cstring(f, o + nameAt, size), count = math.Clamp(models, 0, 64), empty = {} }

			for k = 0, part.count - 1 do
				 
				 
				local mo = o + modelAt + k * 148

				if mo + 84 <= size then
					f:Seek(mo + 80)
					if f:ReadLong() <= 0 then part.empty[k] = true end
				end
			end

			out[#out + 1] = part
		end
	end)

	f:Close()

	cache[model] = ok and out or false

	return ok and out or nil
end

 
 
 

















MRP.BoneParentsCache = MRP.BoneParentsCache or {}    
MRP.BoneSubtreeCache = MRP.BoneSubtreeCache or {}    

local MAX_RACINES = 4

 
 
 
function MRP.BoneParents(ent)
	if not IsValid(ent) then return nil, false end

	local model = ent:GetModel() or ""
	local cached = MRP.BoneParentsCache[model]
	if cached then return cached, true end

	local n = ent:GetBoneCount()
	if not n or n <= 0 then return nil, false end

	local parents, racines = { n = n }, 0

	for i = 0, n - 1 do
		local p = ent:GetBoneParent(i) or -1

		parents[i] = p
		if p < 0 then racines = racines + 1 end
	end

	local complete = racines <= MAX_RACINES

	if complete then MRP.BoneParentsCache[model] = parents end

	return parents, complete
end

 
 
 
 
function MRP.BoneSubtree(ent, root)
	if not IsValid(ent) or not root then return nil, false end

	local model = ent:GetModel() or ""
	local byRoot = MRP.BoneSubtreeCache[model]
	local cached = byRoot and byRoot[root]
	if cached then return cached, true end

	local parents, complete = MRP.BoneParents(ent)
	if not parents then return nil, false end

	local inside = { [root] = true }
	local list = { root }

	 
	for i = root + 1, parents.n - 1 do
		if inside[parents[i]] then
			inside[i] = true
			list[#list + 1] = i
		end
	end

	if complete then
		MRP.BoneSubtreeCache[model] = byRoot or {}
		MRP.BoneSubtreeCache[model][root] = list
	end

	return list, complete
end

