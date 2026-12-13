-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_paint.lua










































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
 







T.PaintShades = {
	{ id = "white", name = "Blancs", colors = {
		{ "Blanc pur", "f4f4f2" }, { "Blanc glacier", "eeeeea" }, { "Blanc nacré", "ece6da" },
		{ "Blanc crème", "e9e1c9" }, { "Blanc os", "ddd5c4" }, { "Blanc arctique", "e4ecf0" },
	} },
	{ id = "grey", name = "Gris", colors = {
		{ "Argent", "b8bcc2" }, { "Gris aluminium", "a4a8ad" }, { "Gris titane", "8a8e93" },
		{ "Gris acier", "6f757c" }, { "Gris anthracite", "3e4248" }, { "Gris graphite", "2e3136" },
		{ "Gris ciment", "9c9a94" }, { "Gris nardo", "7d8084" },
	} },
	{ id = "black", name = "Noirs", colors = {
		{ "Noir profond", "141416" }, { "Noir minuit", "1a1d26" }, { "Noir ébène", "1f1a17" },
		{ "Noir carbone", "222326" }, { "Noir pétrole", "16211f" },
	} },
	{ id = "red", name = "Rouges", colors = {
		{ "Rouge course", "b2181e" }, { "Rouge vif", "d7261e" }, { "Rouge ferrari", "c4141a" },
		{ "Rouge carmin", "9a0f1c" }, { "Bordeaux", "60121e" }, { "Rouge grenat", "7a1a24" },
		{ "Rouge corail", "e05a47" }, { "Rouge brique", "8f3426" },
	} },
	{ id = "orange", name = "Oranges", colors = {
		{ "Orange brûlé", "de6c1a" }, { "Orange vif", "f07f13" }, { "Orange mandarine", "f5962a" },
		{ "Orange cuivré", "b5562b" }, { "Pêche", "f5a27d" }, { "Orange rouille", "9c4a22" },
	} },
	{ id = "yellow", name = "Jaunes", colors = {
		{ "Jaune soleil", "e6be20" }, { "Jaune taxi", "f2b705" }, { "Jaune citron", "e8e04a" },
		{ "Jaune moutarde", "c2971f" }, { "Jaune paille", "dccb7a" }, { "Or jaune", "c9a43a" },
	} },
	{ id = "green", name = "Verts", colors = {
		{ "Vert anglais", "16462e" }, { "Vert forêt", "23502f" }, { "Vert pomme", "6cbf3a" },
		{ "Vert citron", "a9d12b" }, { "Vert menthe", "5fc7a5" }, { "Vert kaki", "5c5f3a" },
		{ "Vert olive", "4a5226" }, { "Vert émeraude", "0f7a52" }, { "Vert sauge", "8a9e86" },
	} },
	{ id = "blue", name = "Bleus", colors = {
		{ "Bleu électrique", "1e6ec8" }, { "Bleu nuit", "162658" }, { "Bleu marine", "1c2f4f" },
		{ "Bleu ciel", "6fb2e3" }, { "Bleu roi", "2846b4" }, { "Bleu pétrole", "1d5566" },
		{ "Bleu turquoise", "1fb4be" }, { "Bleu glacier", "a9cfe0" }, { "Bleu acier", "4b6a85" },
	} },
	{ id = "purple", name = "Violets", colors = {
		{ "Violet impérial", "4b1f6e" }, { "Violet électrique", "7a2bd1" }, { "Prune", "5a2340" },
		{ "Lavande", "9d8ac7" }, { "Aubergine", "3a1d33" },
	} },
	{ id = "pink", name = "Roses", colors = {
		{ "Rose bonbon", "f07aa8" }, { "Rose vif", "e0287d" }, { "Rose poudré", "e3b3b8" },
		{ "Fuchsia", "c2187a" }, { "Corail", "ed6b52" },
	} },
	{ id = "brown", name = "Bruns et beiges", colors = {
		{ "Beige sable", "c0aa80" }, { "Beige champagne", "d6c39b" }, { "Brun chocolat", "4a2e22" },
		{ "Brun cognac", "8a4b26" }, { "Brun bronze", "7b5a33" }, { "Taupe", "7c6e62" },
		{ "Terre cuite", "a24f2f" },
	} },
}

 
T.PearlColors = {
	{ "Perle blanche", "ffffff" }, { "Perle or", "f2c14e" }, { "Perle cuivre", "e07b3c" },
	{ "Perle rouge", "e0303a" }, { "Perle rose", "f07aa8" }, { "Perle violette", "9a5cf0" },
	{ "Perle bleue", "3d8bff" }, { "Perle turquoise", "2fd1c8" }, { "Perle verte", "4fd16a" },
	{ "Perle jaune", "f2e04e" }, { "Perle argent", "c8d0d8" }, { "Perle noire", "3a3d48" },
}

 
T.ChromeTints = {
	{ "Chrome", "e8ecf0" }, { "Chrome or", "f0c860" }, { "Chrome or rose", "eaa48c" },
	{ "Chrome bleu", "7fb2ff" }, { "Chrome rouge", "ff6a6a" }, { "Chrome vert", "7ee08a" },
	{ "Chrome violet", "b88aff" }, { "Chrome noir", "5a5e66" },
}

 
T.Metals = {
	{ "Acier brossé", "b7bbbf" }, { "Aluminium brossé", "cfd3d6" }, { "Titane brossé", "8d8f94" },
	{ "Or brossé", "d1aa52" }, { "Cuivre brossé", "c07a4c" }, { "Bronze brossé", "9a7444" },
}

 
 
 
 
T.CarbonTints = {
	{ "Carbone", "34363b" }, { "Carbone rouge", "b3161d" }, { "Carbone bleu", "1b4fc4" },
	{ "Carbone vert", "178a45" }, { "Carbone or", "c79a2e" }, { "Carbone violet", "6d2bc0" },
	{ "Carbone orange", "e0661a" }, { "Carbone argent", "b9bdc4" },
}

 
 
 









T.PaintFamilies = {
	{ id = "c", key = "classic",  name = "Classique", help = "Un vernis brillant, la finition d'usine.",
		named = 1500, free = 3000, currency = "money" },
	{ id = "m", key = "metallic", name = "Métallisé", help = "Un vernis métal lisse et luisant : la lumière glisse sur la caisse en reflets nets.",
		named = 3500, free = 6000, currency = "money" },
	{ id = "t", key = "matte",    name = "Mat", help = "Aucun reflet : la teinte absorbe la lumière.",
		named = 3000, free = 5500, currency = "money" },
	{ id = "s", key = "satin",    name = "Satiné", help = "Un reflet doux et diffus, entre mat et brillant.",
		named = 3000, free = 5500, currency = "money" },
	{ id = "h", key = "chrome",   name = "Chrome", help = "Un miroir : la carrosserie reflète le décor.",
		named = 15000, free = 20000, currency = "money", palette = "ChromeTints", special = true },
	{ id = "b", key = "brushed",  name = "Métal brossé", help = "Le métal nu, strié, au reflet allongé.",
		named = 7500, free = 11000, currency = "money", palette = "Metals", special = true },
	{ id = "k", key = "chameleon", name = "Caméléon", help = "Deux couleurs : l'une de face, l'autre quand la carrosserie fuit le regard.",
		named = 18000, free = 18000, currency = "money", special = true, two = true },
	{ id = "f", key = "carbon",   name = "Carbone", help = "La fibre de carbone tissée, sous vernis.",
		named = 9000, free = 13000, currency = "money", palette = "CarbonTints", special = true },
}

T.PaintFamilyByID = {}
for _, f in ipairs(T.PaintFamilies) do T.PaintFamilyByID[f.id] = f end

 
 
 

























































local PATTERN_DIR = "modernlyrp/tuning/patterns/"

T.Patterns = {
	 
	{ id = "ka", group = "camo", name = "Camouflage classique", scale = 2.5, price = 6000 },
	{ id = "kd", group = "camo", name = "Camouflage digital",   scale = 3,   price = 7000 },
	{ id = "kt", group = "camo", name = "Camouflage tigre",     scale = 2.5, price = 7500, premium = true },

	 
	{ id = "gh", group = "art", name = "Hexagones",         scale = 4,   price = 7500 },
	{ id = "gc", group = "art", name = "Chevrons",          scale = 3,   price = 6500 },
	{ id = "gt", group = "art", name = "Triangles",         scale = 3,   price = 8000 },
	{ id = "gl", group = "art", name = "Lignes fines",      scale = 3,   price = 6000 },
	{ id = "gk", group = "art", name = "Courbes de niveau", scale = 2,   price = 9000, premium = true },
	{ id = "gd", group = "art", name = "Damier de course",  scale = 3,   price = 6500 },

	 
	{ id = "of", group = "wild", name = "Flammes", livery = true, price = 12000, premium = true,
		anchor = { top = { 0, 0.5 }, side = { 0, 0.7 } } },
	{ id = "os", group = "wild", name = "Éclaboussures",   scale = 2,   price = 9000 },
	{ id = "om", group = "wild", name = "Marbre à veines", scale = 1.6, price = 10000, premium = true },

	 
	{ id = "vr", group = "livery", name = "Bandes rallye", livery = true, uniform = true, price = 9000 },
	{ id = "vl", group = "livery", name = "Bande latérale", livery = true, uniform = true, price = 7500,
		anchor = { side = { 0.5, 0.61 } } },
	{ id = "vb", group = "livery", name = "Bas de caisse dégradé", livery = true, uniform = true, price = 8500,
		anchor = { side = { 0.5, 1 }, front = { 1, 0.5 } } },
	{ id = "vp", group = "livery", name = "Flanc à pointe", livery = true, uniform = true, price = 11000, premium = true,
		anchor = { side = { 1, 0.8 } } },
}

T.PatternGroups = {
	{ id = "camo",   name = "Camouflages" },
	{ id = "art",    name = "Géométriques" },
	{ id = "wild",   name = "Organiques" },
	{ id = "livery", name = "Livrées" },
}

 
 
T.PatternFreeMul = 1.5

 
 
T.PatternFinishes = {
	{ id = "c", key = "classic",  name = "Brillant",  help = "Un vernis brillant sur le motif." },
	{ id = "t", key = "matte",    name = "Mat",       help = "Le motif ne reflète rien, même sur une caisse vernie." },
	{ id = "m", key = "metallic", name = "Métallisé", help = "Un vernis métal : la lumière glisse sur le motif." },
}

 
 
T.PatternZones = {
	{ id = "hood",  bit = 1, name = "Capot",   help = "Le capot et le bouclier avant." },
	{ id = "roof",  bit = 2, name = "Toit",    help = "Le pavillon et ses montants." },
	{ id = "sides", bit = 4, name = "Flancs",  help = "Les deux flancs : ailes, portes, bas de caisse." },
	{ id = "rear",  bit = 8, name = "Arrière", help = "Le coffre et le bouclier arrière." },
}
T.PatternZoneAll = 15

 
 
T.PatternSizes = {
	{ id = 1, name = "Petit",  scale = 0.65 },
	{ id = 2, name = "Normal", scale = 1 },
	{ id = 3, name = "Grand",  scale = 1.5 },
}

 
T.PatternOpacities = {
	{ id = 1, name = "40 %",  alpha = 0.4 },
	{ id = 2, name = "60 %",  alpha = 0.6 },
	{ id = 3, name = "80 %",  alpha = 0.8 },
	{ id = 4, name = "100 %", alpha = 1 },
}

 
 
T.PatternDefaults = { hex = "f4f4f2", finish = "c", zone = 15, size = 2, opacity = 4 }

T.PatternByID, T.PatternFinishByID = {}, {}

for _, p in ipairs(T.Patterns) do
	p.texture = PATTERN_DIR .. p.id
	p.livery = p.livery == true
	p.scale = p.livery and 1 or (p.scale or 3)
	T.PatternByID[p.id] = p
end

for _, f in ipairs(T.PatternFinishes) do T.PatternFinishByID[f.id] = f end

 
 
 
function T.PatternTexture(def, face)
	if isstring(def) then def = T.PatternByID[def] end
	if not def then return nil end

	if def.livery then return def.texture .. "_" .. (face or "side") end

	return def.texture
end

 
function T.PatternZoneHas(mask, zoneID)
	for _, z in ipairs(T.PatternZones) do
		if z.id == zoneID then return bit.band(tonumber(mask) or 0, z.bit) ~= 0 end
	end

	return false
end

 
function T.PatternZoneName(mask)
	mask = tonumber(mask) or 0
	if mask == T.PatternZoneAll then return "toute la caisse" end

	local names = {}

	for _, z in ipairs(T.PatternZones) do
		if bit.band(mask, z.bit) ~= 0 then names[#names + 1] = string.lower(z.name) end
	end

	return table.concat(names, ", ")
end

 
 
 
 
 
 
 
 
 
 
function T.PatternCode(id, h, finish, zone, size, opacity)
	if not (isstring(id) and T.PatternByID[id]) then return nil, "Motif inconnu" end

	local D = T.PatternDefaults
	local c = D.hex

	if h ~= nil then
		c = isstring(h) and string.match(string.lower(h), "^#?(%x%x%x%x%x%x)$") or nil
		if not c then return nil, "Couleur illisible" end
	end

	finish = T.PatternFinishByID[finish] and finish or D.finish
	zone = math.Clamp(math.floor(tonumber(zone) or D.zone), 1, T.PatternZoneAll)
	size = math.floor(tonumber(size) or D.size)
	opacity = math.floor(tonumber(opacity) or D.opacity)

	if not T.PatternSizes[size] then size = D.size end
	if not T.PatternOpacities[opacity] then opacity = D.opacity end

	return ("q%s%s%s%x%d%d"):format(id, c, finish, zone, size, opacity)
end








T.WindowTints = {
	{ level = 1, name = "Teinte légère 15 %", pct = 15, alpha = 0.15, price = 1500 },
	{ level = 2, name = "Teinte foncée 35 %", pct = 35, alpha = 0.35, price = 2500 },
	{ level = 3, name = "Teinte limousine 60 %", pct = 60, alpha = 0.6, price = 4000 },
}

 
T.LightColors = {
	{ "Blanc froid", "dff4ff" }, { "Blanc chaud", "ffe2b0" }, { "Jaune", "ffd23c" },
	{ "Orange", "ff8a2a" }, { "Rouge", "ff2a2a" }, { "Rose", "ff4fb4" },
	{ "Violet", "a14fff" }, { "Bleu", "2a6aff" }, { "Cyan", "2ae0ff" },
	{ "Vert", "3cff6a" }, { "Vert citron", "b4ff2a" },
}

T.SmokeColors = {
	{ "Blanche", "e6e6e6" }, { "Noire", "2a2a2a" }, { "Rouge", "e0303a" }, { "Orange", "f07f13" },
	{ "Jaune", "f2d23c" }, { "Verte", "4fd16a" }, { "Bleue", "3d7bff" }, { "Violette", "9a5cf0" },
	{ "Rose", "f07aa8" }, { "Cyan", "2fd1e0" },
}









T.SmokeRainbowCode = "xrainbow"
T.SmokeRainbowName = "Multicolore"

 
 
 




























T.PaintLayers = {
	{ id = "skin",      slot = "paint_skin",      name = "Livrée",             kind = "skin", needs = "skins", price = 3000, icon = "tuning_paint",
		evicts = { "paint_primary", "paint_secondary", "paint_pearl" } },
	{ id = "primary",   slot = "paint_primary",   name = "Couleur principale", kind = "paint", icon = "tuning_paint", evicts = { "paint_skin" } },
	{ id = "secondary", slot = "paint_secondary", name = "Couleur secondaire", kind = "paint", needs = "secondary", mul = 0.6, icon = "tuning_paint", evicts = { "paint_skin" } },
	{ id = "pearl",     slot = "paint_pearl",     name = "Nacrage",            kind = "pearl", named = 2500, free = 4500, icon = "tuning_paint", evicts = { "paint_skin" } },
	{ id = "rims",      slot = "paint_rims",      name = "Couleur des jantes", kind = "paint", mul = 0.5, icon = "tuning_wheels" },
	{ id = "seats",     slot = "paint_seats",     name = "Couleur des sièges", kind = "paint", needs = "seats", onlyIfModel = true,
		families = { "c", "t", "s" }, named = 2000, free = 3500, icon = "tuning_paint" },
	{ id = "pattern",   slot = "paint_pattern",   name = "Motif",              kind = "pattern", icon = "tuning_paint" },
	{ id = "glass",     slot = "paint_glass",     name = "Teinte des vitres",  kind = "glass", icon = "tuning_paint" },
	{ id = "neon",      slot = "paint_neon",      name = "Néons",              kind = "light", named = 5000, free = 8000, icon = "tuning_paint" },
	{ id = "headlight", slot = "paint_headlight", name = "Couleur des phares", kind = "light", named = 3000, free = 5000, icon = "tuning_paint" },
	{ id = "smoke",     slot = "paint_smoke",     name = "Fumée de pneus",     kind = "smoke", named = 2500, free = 4000, icon = "tuning_paint" },
}

T.PaintLayerByID, T.PaintLayerBySlot = {}, {}
for _, l in ipairs(T.PaintLayers) do
	T.PaintLayerByID[l.id] = l
	T.PaintLayerBySlot[l.slot] = l

	if l.families then
		l.familySet = {}
		for _, f in ipairs(l.families) do l.familySet[f] = true end
	end
end

 
function T.LayerAllowsFamily(layer, famID)
	if isstring(layer) then layer = T.PaintLayerByID[layer] end

	return layer ~= nil and (not layer.familySet or layer.familySet[famID] == true)
end






























T.StickerLayerIDs = {
	hood = "sthood", door_l = "stdoorl", door_r = "stdoorr", fender_l = "stfenderl",
	fender_r = "stfenderr", rear_window = "strear", windshield_band = "stband",
}

T.StickerLayers, T.StickerLayerByPlace, T.StickerSlotByID, T.StickerByCode = {}, {}, {}, {}

for _, s in ipairs(T.Stickers or {}) do
	if isstring(s.code) then T.StickerByCode[s.code] = s end

	s.slotSet = {}
	for _, place in ipairs(s.slots or {}) do s.slotSet[place] = true end
end

for _, place in ipairs(T.StickerSlots or {}) do
	local id = T.StickerLayerIDs[place.id]

	if id then
		local layer = {
			id = id, slot = "paint_" .. id, kind = "sticker", icon = "tuning_paint",
			name = "Sticker : " .. place.name, place = place.id, face = place.face,
		}

		T.StickerLayers[#T.StickerLayers + 1] = layer
		T.StickerLayerByPlace[place.id] = layer
		T.StickerSlotByID[place.id] = place
		T.PaintLayerByID[id] = layer
		T.PaintLayerBySlot[layer.slot] = layer
	end
end

 
T.JobLayers = {}
for _, l in ipairs(T.PaintLayers) do T.JobLayers[#T.JobLayers + 1] = l end
for _, l in ipairs(T.StickerLayers) do T.JobLayers[#T.JobLayers + 1] = l end










T.StickerSizes = {
	{ id = 1, name = "Très petit", scale = 0.5 },
	{ id = 2, name = "Petit", scale = 0.75 },
	{ id = 3, name = "Normal", scale = 1 },
	{ id = 4, name = "Grand", scale = 1.3 },
	{ id = 5, name = "Très grand", scale = 1.6 },
}
T.StickerSizeDefault = 3

 
function T.StickerSize(n)
	n = math.floor(tonumber(n) or T.StickerSizeDefault)

	return T.StickerSizes[n] and n or T.StickerSizeDefault
end

 
function T.IsStickerLayer(layerID)
	local l = T.PaintLayerByID[layerID]

	return l ~= nil and l.kind == "sticker"
end

 
 
T.StickerColors = {
	{ "Blanc", "f4f4f2" }, { "Noir", "141416" }, { "Pêche", "f5a27d" }, { "Corail", "ed6b52" },
	{ "Rouge", "d7261e" }, { "Orange", "f07f13" }, { "Jaune", "f2b705" }, { "Vert", "3cb04a" },
	{ "Bleu", "1e6ec8" }, { "Cyan", "1fb4be" }, { "Violet", "7a2bd1" }, { "Rose", "e0287d" },
	{ "Argent", "b8bcc2" }, { "Or", "c9a43a" },
}

 
 
 

local function hex(s) return s and string.match(string.lower(s), "^%x%x%x%x%x%x$") and string.lower(s) or nil end

 
function T.HexRGB(h)
	h = hex(h)
	if not h then return nil end

	return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) }
end

function T.RGBHex(r, g, b)
	if istable(r) then r, g, b = r[1] or r.r, r[2] or r.g, r[3] or r.b end

	local function c(v) return math.Clamp(math.floor(tonumber(v) or 0), 0, 255) end

	return ("%02x%02x%02x"):format(c(r), c(g), c(b))
end

 
local nameCache, nameCacheSize, nameCacheFor = {}, 0, nil

function T.PaletteName(listName, h)
	if not isstring(h) then return nil end

	 
	 
	 
	local cat = T.Catalog and T.Catalog.paint
	if cat ~= nameCacheFor or nameCacheSize > 2000 then
		nameCache, nameCacheSize, nameCacheFor = {}, 0, cat
	end

	local key = listName .. h
	if nameCache[key] ~= nil then return nameCache[key] or nil end

	local found = false

	if listName == "shades" then
		for _, shade in ipairs(T.PaintShadesLive and T.PaintShadesLive() or T.PaintShades) do
			for _, c in ipairs(shade.colors) do
				if c[2] == h then found = c[1] break end
			end

			if found then break end
		end
	else
		for _, c in ipairs(T[listName] or {}) do
			if c[2] == h then found = c[1] break end
		end
	end

	nameCache[key] = found
	nameCacheSize = nameCacheSize + 1

	return found or nil
end

 
function T.ResetPaletteNames() nameCache, nameCacheSize = {}, 0 end

 
 
 
 
 
 
 
 
 
 
 
 
 
function T.ParsePaint(layerID, code)
	local layer = T.PaintLayerByID[layerID]
	if not layer or not isstring(code) then return nil end

	code = string.lower(code)

	local kind = layer.kind

	if kind == "paint" then
		local f, a, b = string.match(code, "^(%a)(%x%x%x%x%x%x)(%x*)$")
		local fam = f and T.PaintFamilyByID[f]
		if not fam or not T.LayerAllowsFamily(layer, f) then return nil end

		if fam.two then
			if not hex(b) then return nil end
		elseif b ~= "" then
			return nil
		end

		return { family = f, a = a, b = fam.two and b or nil }, code
	end

	 
	 
	if kind == "sticker" then
		local c, h, z = string.match(code, "^s(%w%w)(%x-)z(%d)$")
		if not c then c, h = string.match(code, "^s(%w%w)(%x*)$") end

		local def = c and T.StickerByCode[c]
		if not def or not def.slotSet[layer.place] then return nil end

		if def.tint then
			if not hex(h) then return nil end
		elseif h ~= "" then
			return nil
		end

		 
		local size = T.StickerSizeDefault

		if z then
			size = tonumber(z)
			if not T.StickerSizes[size] then return nil end
		end

		local canon = "s" .. c .. h .. (size ~= T.StickerSizeDefault and ("z" .. size) or "")

		return { sticker = def.id, place = layer.place, hex = def.tint and h or nil, size = size }, canon
	end

	if kind == "smoke" and code == T.SmokeRainbowCode then
		return { a = "ffffff", rainbow = true }, code
	end

	if kind == "pearl" or kind == "light" or kind == "smoke" then
		local prefix = ({ pearl = "p", light = (layerID == "neon" and "n" or "l"), smoke = "x" })[kind]
		local a = string.match(code, "^" .. prefix .. "(%x%x%x%x%x%x)$")
		if not a then return nil end

		return { a = a }, code
	end

	if kind == "pattern" then
		local id, h, f, z, sz, op = string.match(code, "^q(%a%a)(%x%x%x%x%x%x)([ctm])(%x)(%d)(%d)$")
		local D = T.PatternDefaults

		if not id then
			 
			id = string.match(code, "^q(%a%a)$")
			if not id then return nil end

			h, f, z, sz, op = D.hex, D.finish, D.zone, D.size, D.opacity
		else
			z, sz, op = tonumber(z, 16), tonumber(sz), tonumber(op)
		end

		if not T.PatternByID[id] then return nil end
		if z < 1 or not T.PatternSizes[sz] or not T.PatternOpacities[op] then return nil end

		return { pattern = id, hex = h, finish = f, zone = z, size = sz, opacity = op },
			("q%s%s%s%x%d%d"):format(id, h, f, z, sz, op)
	end

	if kind == "glass" then
		local n = tonumber(string.match(code, "^g(%d)$"))
		if not n or not T.WindowTints[n] then return nil end

		return { level = n }, code
	end

	 
	 
	if kind == "skin" then
		local n = tonumber(string.match(code, "^k(%d%d?)$"))
		if not n or n > 31 then return nil end

		return { skin = n }, ("k%d"):format(n)
	end

	return nil
end







function T.SkinForCodes(codes, kept)
	local s = istable(codes) and codes.skin and T.ParsePaint("skin", codes.skin)
	if s then return s.skin end

	if istable(codes) and (codes.primary or codes.secondary or codes.pearl) then return 0 end

	return tonumber(kept) or 0
end

 
function T.PaintPrefix(layerID)
	return ({ pearl = "p", neon = "n", headlight = "l", smoke = "x", glass = "g", skin = "k" })[layerID]
end

 
function T.PaintName(layerID, code)
	local spec = T.ParsePaint(layerID, code)
	if not spec then return "?" end

	local layer = T.PaintLayerByID[layerID]

	if layer.kind == "paint" then
		local fam = T.PaintFamilyByID[spec.family]

		if fam.two then
			return ("%s #%s → #%s"):format(fam.name, string.upper(spec.a), string.upper(spec.b))
		end

		local named = T.PaletteName(fam.palette or "shades", spec.a)

		if fam.palette then return named or (fam.name .. " #" .. string.upper(spec.a)) end

		return fam.name .. " " .. (named or ("#" .. string.upper(spec.a)))
	end

	if layer.kind == "pattern" then
		local name = T.PatternByID[spec.pattern].name .. " "
			.. (T.PaletteName("shades", spec.hex) or ("#" .. string.upper(spec.hex)))

		if spec.zone ~= T.PatternZoneAll then name = name .. " (" .. T.PatternZoneName(spec.zone) .. ")" end

		return name
	end

	if layer.kind == "glass" then return T.WindowTints[spec.level].name end

	if layer.kind == "skin" then return ("Livrée %d"):format(spec.skin + 1) end

	if layer.kind == "sticker" then
		local def = T.StickerByID[spec.sticker]
		local name = def.name

		if spec.hex then
			name = name .. " " .. (T.PaletteName("StickerColors", spec.hex) or ("#" .. string.upper(spec.hex)))
		end

		if spec.size and spec.size ~= T.StickerSizeDefault then
			name = name .. " (" .. string.lower(T.StickerSizes[spec.size].name) .. ")"
		end

		return name
	end

	if spec.rainbow then return T.SmokeRainbowName end

	local list = layer.kind == "pearl" and "PearlColors" or layer.kind == "smoke" and "SmokeColors" or "LightColors"
	local named = T.PaletteName(list, spec.a)

	return named or ("#" .. string.upper(spec.a))
end

 
 
 

 
function T.PaintOverrides()
	local cat = T.Catalog and T.Catalog.paint

	return istable(cat) and cat or {}
end

local function famOverride(fam)
	local o = T.PaintOverrides().families

	return istable(o) and istable(o[fam.key]) and o[fam.key] or {}
end

local function patternOverride(id)
	local o = T.PaintOverrides().patterns

	return istable(o) and istable(o[id]) and o[id] or {}
end

 
 
 
 
 
 
 
function T.PatternPrice(id, h)
	local def = T.PatternByID[id]
	if not def then return 0 end

	local o = patternOverride(id)
	if o.gold == true then o = {} end

	local price = tonumber(o.price) or def.price

	if h == nil or T.PaletteName("shades", h) ~= nil then return math.max(0, math.floor(price)) end

	 
	 
	return math.max(0, math.floor(price), math.floor(tonumber(o.free) or def.free or price * T.PatternFreeMul))
end

 
 
local function stickerOverride(id)
	local o = T.PaintOverrides().stickers

	return istable(o) and istable(o[id]) and o[id] or {}
end

 
 
function T.StickerEnabled(id)
	return T.StickerByID[id] ~= nil and stickerOverride(id).enabled ~= false
end

 
function T.StickerPrice(id)
	local def = T.StickerByID[id]
	if not def then return 0 end

	return math.max(0, math.floor(tonumber(stickerOverride(id).price) or def.price or 0))
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function T.PaintPrice(layerID, code, class)
	local price, currency = T.PaintBasePrice(layerID, code)
	local layer = T.PaintLayerByID[layerID]

	if class and price > 0 and layer and layer.kind ~= "sticker" and T.CarFactor then
		price = math.floor(price * T.CarFactor(class) + 0.5)
	end

	return price, currency
end

 
function T.PaintBasePrice(layerID, code)
	local layer = T.PaintLayerByID[layerID]
	local spec = layer and T.ParsePaint(layerID, code)
	if not spec then return 0, "money" end

	 
	 
	 
	 
	if T.UnlockOfCode and T.UnlockOfCode(layerID, code) then return 0, "money" end

	if layer.kind == "paint" and layer.named then
		 
		 
		local o = T.PaintOverrides().layers
		o = istable(o) and istable(o[layerID]) and o[layerID] or {}

		local named = T.PaletteName("shades", spec.a) ~= nil

		return math.floor(named and (tonumber(o.named) or layer.named) or (tonumber(o.free) or layer.free)), "money"
	end

	if layer.kind == "paint" then
		local fam = T.PaintFamilyByID[spec.family]
		local o = famOverride(fam)
		if o.currency == "gold" then o = {} end

		local named = not fam.two and T.PaletteName(fam.palette or "shades", spec.a) ~= nil
		local base = named and (tonumber(o.named) or fam.named) or (tonumber(o.free) or fam.free)

		return math.floor(base * (layer.mul or 1)), "money"
	end

	if layer.kind == "pattern" then
		return T.PatternPrice(spec.pattern, spec.hex), "money"
	end

	if layer.kind == "sticker" then return T.StickerPrice(spec.sticker), "money" end

	 
	if layer.kind == "skin" then
		local o = T.PaintOverrides().layers
		o = istable(o) and istable(o.skin) and o.skin or {}

		return math.floor(tonumber(o.named) or layer.price or 3000), "money"
	end

	if spec.rainbow then return 0, "money" end

	if layer.kind == "glass" then
		local o = T.PaintOverrides().glass

		return math.floor(istable(o) and tonumber(o[spec.level]) or T.WindowTints[spec.level].price), "money"
	end

	local list = layer.kind == "pearl" and "PearlColors" or layer.kind == "smoke" and "SmokeColors" or "LightColors"
	local named = T.PaletteName(list, spec.a) ~= nil
	local o = T.PaintOverrides().layers
	o = istable(o) and istable(o[layerID]) and o[layerID] or {}

	return math.floor(named and (tonumber(o.named) or layer.named) or (tonumber(o.free) or layer.free)), "money"
end

 
function T.PaintVIPDiscount()
	local d = tonumber(T.PaintOverrides().vipDiscount)

	return math.Clamp(d or 0.15, 0, 0.9)
end

 
function T.PaintPriceFor(isVIP, layerID, code, class)
	local price, currency = T.PaintPrice(layerID, code, class)

	if isVIP then price = math.floor(price * (1 - T.PaintVIPDiscount())) end

	return price, currency
end

 
 
 
function T.PaintRequirements(layerID, code)
	local layer = T.PaintLayerByID[layerID]
	local spec = layer and T.ParsePaint(layerID, code)
	if not spec then return {} end

	local o

	if layer.kind == "paint" and not layer.named then
		local fam = T.PaintFamilyByID[spec.family]
		o = famOverride(fam)

		 
		 
		local named = fam.two or T.PaletteName(fam.palette or "shades", spec.a) ~= nil

		return {
			vip = o.vip == true or (not named and o.freeVip == true),
			level = tonumber(o.level) or 0,
		}
	end

	if layer.kind == "pattern" then
		o = patternOverride(spec.pattern)
	elseif layer.kind == "sticker" then
		o = stickerOverride(spec.sticker)
	else
		o = T.PaintOverrides().layers
		o = istable(o) and istable(o[layerID]) and o[layerID] or {}
	end

	return { vip = o.vip == true, level = tonumber(o.level) or 0 }
end

 
 
 
function T.PaintAllowed(isVIP, level, layerID, code)
	local req = T.PaintRequirements(layerID, code)

	if req.vip and not isVIP then return false, "Réservé à l'" .. (MRP_Tuning.UltraName and MRP_Tuning.UltraName() or "Ultra") end

	if (req.level or 0) > 0 and level and level < req.level then
		return false, ("Débloqué au niveau %d"):format(req.level)
	end

	return true
end










T.PearlFamilies = { c = true, m = true, s = true }

 
 
function T.PearlFits(primaryCode)
	local spec = primaryCode ~= nil and primaryCode ~= 1 and tostring(primaryCode) ~= "1"
		and T.ParsePaint("primary", tostring(primaryCode)) or nil

	if not spec then
		return false, "Le nacrage se pose sur une couleur principale : choisissez-la d'abord (classique, métallisée ou satinée)."
	end

	if T.PearlFamilies[spec.family] then return true end

	local fam = T.PaintFamilyByID[spec.family]

	return false, ("Le nacrage ne se voit pas sur une finition %s : il se pose sur une principale classique, métallisée ou satinée.")
		:format(fam and string.lower(fam.name) or "spéciale")
end

 
 
 














T.SERVICE_SYNC = "mrp_tuning.service"

 
function T.ServiceClasses()
	local set = {}

	if SERVER then
		local V, C = MRP.Vendor, MRP_Concession

		for _, entry in pairs(V and V.NPCs or {}) do
			if C and entry.type == C.ServiceType and isfunction(C.SvcLines) then
				for _, line in ipairs(C.SvcLines(entry)) do
					if istable(line) and isstring(line.class) then set[string.lower(line.class)] = true end
				end
			end
		end

		return set
	end

	local list = MRP.Sync and MRP.Sync.Get(T.SERVICE_SYNC)

	for _, class in ipairs(istable(list) and list or {}) do
		if isstring(class) then set[class] = true end
	end

	return set
end

function T.IsServiceClass(class)
	if not isstring(class) then return false end

	class = string.lower(class)

	if T.ServiceClasses()[class] then return true end

	local extra = T.PaintOverrides().service

	for _, p in ipairs(istable(extra) and extra or {}) do
		if isstring(p) and p ~= "" and string.find(class, p, 1, true) then return true end
	end

	return false
end















local function luma(h)
	local c = T.HexRGB(h)
	if not c then return 0.5 end

	return (0.2126 * c[1] + 0.7152 * c[2] + 0.0722 * c[3]) / 255
end

 
 
local POLICE_DARK, POLICE_LIGHT = 0.12, 0.82
local POLICE_SEEN_LIGHT, POLICE_SEEN_DARK = 0.5, 0.3

function T.LooksLikePolice(job)
	local p = job.primary and T.ParsePaint("primary", job.primary)
	if not p or T.PaintFamilyByID[p.family].two then return false end

	local other

	local s = job.secondary and T.ParsePaint("secondary", job.secondary)
	if s then other = s.a end

	local a = luma(p.a)

	local q = job.pattern and T.ParsePaint("pattern", job.pattern)
	local def = q and T.PatternByID[q.pattern]

	if def and def.uniform then
		local k = T.PatternOpacities[q.opacity].alpha
		local seen = a + (luma(q.hex) - a) * k

		if a < POLICE_DARK and seen > POLICE_SEEN_LIGHT then return true end
		if a > POLICE_LIGHT and seen < POLICE_SEEN_DARK then return true end
	end

	if not other then return false end

	local b = luma(other)

	return (a < POLICE_DARK and b > POLICE_LIGHT) or (a > POLICE_LIGHT and b < POLICE_DARK)
end

 
 
 










local function addLayerSlot(layer)
	local slot = {
		id = layer.slot, family = "body", kind = "choice",
		name = layer.name,
		icon = layer.icon,
		help = "",
		options = { { id = "custom", name = layer.name, template = true } },
		dynamic = true,
		unlock = true,
		 
		 
		perPose = layer.kind == "sticker" or nil,
		paintLayer = layer.id,
		studio = true,
		parse = function(id)
			local spec, code = T.ParsePaint(layer.id, id)
			if not spec then return nil end

			return {
				id = code,
				name = T.PaintName(layer.id, code),
				help = layer.name,
				effects = {},
				paint = spec,
				priceKey = "custom",
			}
		end,
	}

	slot.order = #T.Slots + 1
	slot.maxGrade = T.GOLD_GRADE
	slot.optionByID = { custom = slot.options[1] }

	T.Slots[#T.Slots + 1] = slot
	T.SlotByID[slot.id] = slot
end

for _, layer in ipairs(T.JobLayers) do
	if not T.SlotByID[layer.slot] then addLayerSlot(layer) end
end

 
 
 
for _, id in ipairs({ "paint", "gradient", "gradient_custom", "finish" }) do
	local s = T.SlotByID[id]
	if s then s.legacy = true end
end

T.SlotByID.paint_primary.group = "paint"






function T.PaintShadesLive()
	local o = T.PaintOverrides().colors
	if not istable(o) then return T.PaintShades end

	local removed = {}
	for _, h in ipairs(istable(o.removed) and o.removed or {}) do
		if isstring(h) then removed[h] = true end
	end

	local out = {}

	for _, shade in ipairs(T.PaintShades) do
		local colors = {}

		for _, c in ipairs(shade.colors) do
			if not removed[c[2]] then colors[#colors + 1] = c end
		end

		for _, a in ipairs(istable(o.added) and o.added or {}) do
			if istable(a) and a[3] == shade.id and isstring(a[1]) and hex(a[2]) then
				colors[#colors + 1] = { a[1], hex(a[2]) }
			end
		end

		out[#out + 1] = { id = shade.id, name = shade.name, colors = colors }
	end

	return out
end

 
 
 






 
 
function T.StickerLayerOf(placeOrLayer)
	local l = T.StickerLayerByPlace[placeOrLayer] or T.PaintLayerByID[placeOrLayer]

	return (l and l.kind == "sticker") and l or nil
end

 
 
 
 
 
function T.StickerCode(id, place, h, size)
	local def = T.StickerByID[id]
	if not def or not isstring(def.code) then return nil, "Sticker inconnu" end

	local layer = T.StickerLayerOf(place)
	if not layer then return nil, "Emplacement inconnu" end

	if not def.slotSet[layer.place] then
		return nil, ("%s ne se pose pas à cet emplacement"):format(def.name)
	end

	local code = "s" .. def.code

	if def.tint then
		local c = isstring(h) and string.match(string.lower(h), "^#?(%x%x%x%x%x%x)$") or (h == nil and "f4f4f2" or nil)
		if not c then return nil, "Couleur illisible" end

		code = code .. c
	end

	size = T.StickerSize(size)
	if size ~= T.StickerSizeDefault then code = code .. "z" .. size end

	local _, canon = T.ParsePaint(layer.id, code)

	return canon, canon and nil or "Sticker refusé"
end

 
 
 
 
 
function T.StickerList(job)
	local out = {}
	if not istable(job) then return out end

	for _, layer in ipairs(T.StickerLayers) do
		local v = job[layer.id]
		local spec, code

		if istable(v) and v.sticker then
			spec, code = v, v.code
		elseif isstring(v) and v ~= "1" then
			spec, code = T.ParsePaint(layer.id, v)
		end

		if spec and T.StickerByID[spec.sticker] then
			out[#out + 1] = { id = spec.sticker, place = layer.place, hex = spec.hex,
				size = spec.size or T.StickerSizeDefault, layer = layer.id, code = code }
		end
	end

	return out
end

 
function T.StickerCount(job)
	return #T.StickerList(job)
end

 
 
 
function T.StickerCountWith(fitted, cart)
	local job = {}

	for _, layer in ipairs(T.StickerLayers) do
		local v = cart and cart[layer.id]
		if v == nil then v = fitted and fitted[layer.id] end

		job[layer.id] = v
	end

	return T.StickerCount(job)
end

 
 
 
 
function T.PaintPotsFor(items)
	local n = 0
	if not istable(items) then return 0 end

	if items[1] ~= nil then
		for _, it in ipairs(items) do
			local layer = istable(it) and T.PaintLayerBySlot[it[1]]

			if not layer or layer.kind ~= "sticker" then n = n + 1 end
		end

		return n
	end

	for layerID in pairs(items) do
		if not T.IsStickerLayer(layerID) then n = n + 1 end
	end

	return n
end

