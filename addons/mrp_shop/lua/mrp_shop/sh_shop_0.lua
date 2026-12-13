-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/sh_shop.lua

















MRP_Shop = MRP_Shop or {}

local Shop = MRP_Shop

Shop.PRIV_MANAGE = "mrp_shop_manage"
Shop.SyncKey = "mrp_shop.layout"

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(Shop.PRIV_MANAGE, "superadmin",
		"Boutique en jeu : catégories, mises à la une, articles masqués")
end

 
 
 

Shop.Sections = {
	{ id = "packs",       label = "Lots en promotion",     icon = "sparkle", cat = "promo",
	  where = "mrp_shop",
	   
	   
	  themes = true },
	{ id = "vip",         label = "Ultra de saison",       icon = "vip",    cat = "vip",
	  where = "mrp_pass" },
	 
	{ id = "nitro",       label = "Nitro",                 icon = "gauge",  cat = "vip",
	  where = "mrp_tuning" },
	 
	 
	{ id = "argent",      label = "Packs d'argent",        icon = "money",  cat = "argent",
	  where = "mrp_bank" },
	{ id = "premium",     label = "Premium",               icon = "sparkle", cat = "style",
	  where = "mrp_character" },
	{ id = "clothes",     label = "Vêtements",             icon = "user",   cat = "style",
	  where = "mrp_character" },
	{ id = "accessories", label = "Accessoires",           icon = "hat",    cat = "style",
	  where = "mrp_accessories" },
	{ id = "tattoos",     label = "Motifs de tatouage",    icon = "palette", cat = "style",
	  where = "mrp_tatouage" },
	{ id = "dances",      label = "Danses et émotes",      icon = "smiley",  cat = "expression",
	  where = "mrp_emotes" },
	{ id = "finishers",   label = "Finishers",             icon = "fist",   cat = "expression",
	  where = "mrp_combat" },
	{ id = "weapons",     label = "Armes à vie",           icon = "weapon", cat = "armes",
	  where = "mrp_gunshop" },
	{ id = "armor",       label = "Gilets à vie",          icon = "shield", cat = "armes",
	  where = "mrp_permaweapons" },
	{ id = "skins",       label = "Skins d'armes",         icon = "palette", cat = "armes",
	  where = "mrp_weapons",
	   
	   
	  subLabel = "Arme", subTitle = "Skins %s" },
	 
	 
	 
	{ id = "skins_u",     label = "Skins pour toutes vos armes", icon = "palette", cat = "armes",
	  where = "mrp_skins_armes" },
	{ id = "prestige",    label = "Véhicules de prestige", icon = "star",   cat = "vehicules",
	  where = "mrp_concession" },
	{ id = "competition", label = "Préparation Compétition", icon = "gauge", cat = "vehicules",
	  where = "mrp_tuning" },
	{ id = "tuning",      label = "Vos voitures",          icon = "gauge",  cat = "vehicules",
	  where = "mrp_tuning" },
	{ id = "tuning_unlocks", label = "Préparation auto",   icon = "palette", cat = "vehicules",
	  where = "mrp_tuning" },
	 
	 
	{ id = "plaques",     label = "Plaques personnalisées", icon = "key",  cat = "vehicules",
	  where = "mrp_plaque" },
	{ id = "apartments",  label = "Appartements",          icon = "home",   cat = "immobilier",
	  where = "vip_appartements" },
	{ id = "pets",        label = "Animaux",               icon = "paw",    cat = "immobilier",
	  where = "mrp_pets" },
	{ id = "preps",       label = "Préparations de braquage", icon = "plan", cat = "braquage",
	  where = "vip_appartements" },
	{ id = "gang_found",  label = "Fondation d'organisation", icon = "shield", cat = "organisation",
	  where = "mrp_gang" },
	{ id = "gang_complete", label = "Organisation complète", icon = "star", cat = "organisation",
	  where = "mrp_gang" },
	{ id = "gang_places", label = "Places d'organisation", icon = "users", cat = "organisation",
	  where = "mrp_gang" },
	{ id = "organisation", label = "Hangar d'organisation", icon = "shield", cat = "organisation",
	  where = "mrp_hangar" },
	 
	 
	{ id = "org_weapons", label = "Armes d'organisation", icon = "weapon", cat = "organisation",
	  where = "mrp_gunshop" },
}

Shop.SectionById = {}

for i, s in ipairs(Shop.Sections) do
	s.order = i
	Shop.SectionById[s.id] = s
end

Shop.DefaultCats = {
	{ id = "promo",      label = "Promotion",  icon = "sparkle" },
	{ id = "vip",        label = "Ultra",      icon = "vip" },
	{ id = "argent",     label = "Argent",     icon = "money" },
	{ id = "style",      label = "Style",      icon = "hat" },
	{ id = "expression", label = "Expression", icon = "smiley" },
	{ id = "armes",      label = "Armes",      icon = "weapon" },
	{ id = "vehicules",  label = "Véhicules",  icon = "gauge" },
	{ id = "immobilier", label = "Immobilier", icon = "home" },
	{ id = "braquage",   label = "Braquage",   icon = "plan" },
	{ id = "organisation", label = "Organisation", icon = "shield" },
}

 
Shop.CatIcons = {
	"vip", "star", "sparkle", "hat", "user", "smiley", "fist", "weapon", "tool",
	"gauge", "home", "paw", "plan", "gold", "bag", "heart", "trophy", "box",
	"shield", "key", "palette", "camera", "phone", "cat", "dog", "cocktail", "money",
}

Shop.MaxCats = 16
Shop.MaxFlags = 400

 
 
 

local function cleanText(v, max)
	if not isstring(v) then return nil end

	v = string.Trim((v:gsub("[%c]", " ")))
	if v == "" then return nil end

	return MRP.Cut and MRP.Cut(v, max) or string.sub(v, 1, max)
end

local ICON_OK = {}
for _, n in ipairs(Shop.CatIcons) do ICON_OK[n] = true end

function Shop.DefaultLayout()
	local cats = {}
	for i, c in ipairs(Shop.DefaultCats) do cats[i] = { id = c.id, label = c.label, icon = c.icon } end

	return { cats = cats, sections = {}, items = {} }
end

 
 
 
 
function Shop.Clean(raw)
	if not istable(raw) then return Shop.DefaultLayout() end

	local out = { cats = {}, sections = {}, items = {} }
	local seen = {}

	for _, c in ipairs(istable(raw.cats) and raw.cats or {}) do
		if #out.cats >= Shop.MaxCats then break end

		local id = istable(c) and isstring(c.id) and c.id:lower():gsub("[^%w_]", ""):sub(1, 24) or ""
		local label = istable(c) and cleanText(c.label, 24)

		if id ~= "" and label and not seen[id] then
			seen[id] = true
			out.cats[#out.cats + 1] = { id = id, label = label, icon = ICON_OK[c.icon] and c.icon or "star" }
		end
	end

	if #out.cats == 0 then out.cats = Shop.DefaultLayout().cats end

	 
	 
	 
	if not seen.promo then
		table.insert(out.cats, 1, { id = "promo", label = "Promotion", icon = "sparkle" })
		seen.promo = true
	end

	 
	 
	 
	local hasOrg = false
	for _, c in ipairs(out.cats) do if c.id == "organisation" then hasOrg = true end end
	if not hasOrg and #out.cats < Shop.MaxCats then
		out.cats[#out.cats + 1] = { id = "organisation", label = "Organisation", icon = "shield" }
	end
	seen.organisation = true

	for id, s in pairs(istable(raw.sections) and raw.sections or {}) do
		if Shop.SectionById[id] and istable(s) then
			local entry = {}

			if isstring(s.cat) and seen[s.cat] then entry.cat = s.cat end
			if s.off == true then entry.off = true end

			if next(entry) then out.sections[id] = entry end
		end
	end

	local n = 0

	for key, f in pairs(istable(raw.items) and raw.items or {}) do
		if n >= Shop.MaxFlags then break end

		if isstring(key) and #key <= 96 and key:find(":", 1, true) and istable(f) then
			local entry = {}

			if f.star == true then entry.star = true end
			if f.hide == true then entry.hide = true end

			if next(entry) then
				out.items[key] = entry
				n = n + 1
			end
		end
	end

	return out
end

function Shop.Layout()
	if CLIENT then
		local l = MRP.Sync and MRP.Sync.Get(Shop.SyncKey)
		return istable(l) and l.cats and l or Shop.DefaultLayout()
	end

	return Shop.Current or Shop.DefaultLayout()
end

 
function Shop.CatOf(layout, sectionId)
	local s = layout.sections[sectionId]
	local want = s and s.cat or (Shop.SectionById[sectionId] or {}).cat

	for _, c in ipairs(layout.cats) do
		if c.id == want then return c.id end
	end

	return layout.cats[1].id
end

function Shop.SectionOff(layout, sectionId)
	local s = layout.sections[sectionId]
	return s ~= nil and s.off == true
end

function Shop.Flags(layout, key)
	return layout.items[key] or {}
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

Shop.PRIV_PRICES = "mrp_shop_prices"
Shop.PriceSyncKey = "mrp_shop.prices"

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(Shop.PRIV_PRICES, "superadmin",
		"Boutique en jeu : prix en Gold, promotions, retrait de la vente")
end

Shop.PriceMin = 1000           
Shop.PriceMax = 1000000000     
Shop.PromoMaxDays = 60

 
 
 
Shop.FloorShare = 0.5

 
 
function Shop.FloorShareNow()
	return 0
end

function Shop.FloorFor(base)
	if not isnumber(base) then return Shop.PriceMin end
	return math.max(Shop.PriceMin, math.ceil(base * Shop.FloorShareNow() / 100) * 100)
end
Shop.MaxPrices = 600

 
 
 
 
Shop.CapShare = {
	default = false,
}

 
Shop.UltraKey = "vip:season"

local function priceTable()
	if CLIENT then
		local t = MRP.Sync and MRP.Sync.Get(Shop.PriceSyncKey)
		return istable(t) and t or {}
	end

	return Shop.PriceTable or {}
end

Shop.Prices = priceTable

 
function Shop.PriceEntry(key)
	return priceTable()[key]
end

 
function Shop.PromoActive(e)
	return istable(e) and isnumber(e.pp) and isnumber(e.pe) and os.time() < e.pe
end






Shop.SeenBase = Shop.SeenBase or {}

 
 
Shop.ShowRetired = false
Shop.RetiredSeen = Shop.RetiredSeen or {}

 
 
 
 
 
 
 
 
function Shop.GoldPrice(section, id, base)
	local key = section .. ":" .. tostring(id)

	if SERVER and isnumber(base) then Shop.SeenBase[key] = base end

	local e = priceTable()[key]
	if not e then return base end

	if e.off then
		if not Shop.ShowRetired then return nil end
		Shop.RetiredSeen[key] = true
	end

	local p = e.p or base
	if not p then return nil end

	if Shop.PromoActive(e) and e.pp < p then p = e.pp end

	return p
end

 
function Shop.RegularPrice(key, base)
	local e = priceTable()[key]
	return (e and e.p) or base
end

 
 
 
function Shop.CapFor(section, ultra)
	local share = Shop.CapShare[section]
	if share == nil then share = Shop.CapShare.default end
	if not share or not isnumber(ultra) or ultra <= 0 then return nil end

	return math.floor(ultra * share), share
end

 
function Shop.RoundPrice(ug)
	return math.floor((tonumber(ug) or 0) / 100 + 0.5) * 100
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

Shop.PackMax = { packs = 80, parts = 24, themes = 12, look = 3 }
Shop.PackLen = { id = 32, name = 48, tag = 24, pitch = 320, theme = 24, look = 24, cls = 64, fam = 24 }
Shop.PackOffMax = 0.95            
Shop.PackLooks = { tunelogos = true, ultra = true, stat = true }
Shop.PackSorts = { cheap = true, dear = true }
Shop.PackAudiences = { all = true, ultra = true, new = true }
Shop.PackVoucherKinds = { half = true }
Shop.PackReserved = { premium_launch = true }    

Shop.DefaultPackThemes = {
	{ id = "ultra",     label = "Ultra" },
	{ id = "depart",    label = "Démarrage" },
	{ id = "armes",     label = "Armes à vie" },
	{ id = "vehicules", label = "Véhicules" },
	{ id = "style",     label = "Style" },
	{ id = "expression", label = "Expression" },
	{ id = "braquage",  label = "Braquage" },
}

local function packId(v, max)
	if not isstring(v) then return nil end
	v = v:lower():gsub("[^%w_]", ""):sub(1, max)
	return v ~= "" and v or nil
end

local function packInt(v, min, max, default)
	v = tonumber(v)
	if not v or v ~= v then return default end
	return math.Clamp(math.floor(v), min, max)
end

local function packWord(v, max)
	if not isstring(v) then return nil end
	v = v:gsub("[^%w_%-%.]", ""):sub(1, max)
	return v ~= "" and v or nil
end

local function cut(v, max)
	v = tostring(v)
	return MRP.Cut and MRP.Cut(v, max) or string.sub(v, 1, max)
end

local function cleanPart(raw, why)
	if not istable(raw) then return nil end

	if raw.t == "item" then
		local k = isstring(raw.k) and #raw.k <= 96 and raw.k or ""
		local s = string.match(k, "^([%w_]+):.+$")

		if not (s and Shop.SectionById[s]) or s == "packs" then
			why[#why + 1] = "article inconnu écarté : " .. cut(raw.k, 48)
			return nil
		end

		return { t = "item", k = k }
	end

	if raw.t == "rule" then
		local s = isstring(raw.s) and raw.s or ""
		if not Shop.SectionById[s] or s == "packs" then
			why[#why + 1] = "règle sur un rayon inconnu écartée : " .. cut(s, 24)
			return nil
		end

		local r = { t = "rule", s = s, n = packInt(raw.n, 0, 50, 0) }

		if Shop.PackSorts[raw.sort] then r.sort = raw.sort end
		if r.n > 0 and not r.sort then r.sort = "cheap" end

		local mn = packInt(raw.min, 0, Shop.PriceMax, 0)
		local mx = packInt(raw.max, 0, Shop.PriceMax, 0)
		if mn > 0 then r.min = mn end
		if mx > 0 then r.max = mx end
		if r.min and r.max and r.min > r.max then r.min, r.max = r.max, r.min end

		local days = packInt(raw.days, 0, 365, 0)
		if days > 0 then r.days = days end

		r.cls = packWord(raw.cls, Shop.PackLen.cls)
		r.fam = packId(raw.fam, Shop.PackLen.fam)

		return r
	end

	if raw.t == "voucher" then
		if not Shop.PackVoucherKinds[raw.kind] then
			why[#why + 1] = "bon inconnu écarté"
			return nil
		end

		return { t = "voucher", kind = raw.kind, n = packInt(raw.n, 1, 20, 1) }
	end

	why[#why + 1] = "élément de lot illisible écarté"
end

 
 
 
function Shop.CleanPack(raw, themes, why)
	why = why or {}
	if not istable(raw) then return nil, "lot illisible" end

	local id = packId(raw.id, Shop.PackLen.id)
	if not id then return nil, "lot sans identifiant" end
	if Shop.PackReserved[id] then return nil, ("identifiant réservé : %s"):format(id) end

	local name = cleanText(raw.name, Shop.PackLen.name)
	if not name then return nil, ("lot %s sans nom"):format(id) end

	local pk = { id = id, name = name, on = raw.on ~= false }

	pk.tag = cleanText(raw.tag, Shop.PackLen.tag)
	pk.pitch = cleanText(raw.pitch, Shop.PackLen.pitch) or ""

	local theme = packId(raw.theme, Shop.PackLen.theme)
	if theme and themes[theme] then pk.theme = theme else pk.theme = nil end

	if istable(raw.look) and Shop.PackLooks[raw.look[1]] then
		local look = { raw.look[1] }
		for i = 2, Shop.PackMax.look do
			local v = cleanText(raw.look[i], Shop.PackLen.look)
			if v then look[#look + 1] = v end
		end
		pk.look = look
	end

	local price = istable(raw.price) and raw.price or {}

	if price.mode == "fixed" then
		local g = packInt(price.g, 0, Shop.PriceMax, 0)
		if g < Shop.PriceMin then return nil, ("lot %s : prix fixe hors bornes"):format(id) end
		pk.price = { mode = "fixed", g = Shop.RoundPrice(g) }
	else
		local off = tonumber(price.off) or 0
		if off ~= off then off = 0 end
		off = math.Clamp(math.floor(off * 100 + 0.5) / 100, 0, Shop.PackOffMax)
		pk.price = { mode = "pct", off = off }
	end

	pk.parts = {}

	for _, p in ipairs(istable(raw.parts) and raw.parts or {}) do
		if #pk.parts >= Shop.PackMax.parts then
			why[#why + 1] = ("lot %s : au-delà de %d éléments, le reste est écarté"):format(id, Shop.PackMax.parts)
			break
		end

		local c = cleanPart(p, why)
		if c then pk.parts[#pk.parts + 1] = c end
	end

	local start = packInt(raw.start, 0, 2 ^ 31 - 1, 0)
	local stop = packInt(raw.stop, 0, 2 ^ 31 - 1, 0)
	if start > 0 then pk.start = start end
	if stop > 0 then pk.stop = stop end
	if pk.start and pk.stop and pk.stop <= pk.start then return nil, ("lot %s : la fin vient avant le début"):format(id) end

	if raw.once == true then pk.once = true end

	local stock = packInt(raw.stock, 0, 1000000, 0)
	if stock > 0 then pk.stock = stock end

	pk.aud = Shop.PackAudiences[raw.aud] and raw.aud or "all"
	if pk.aud == "new" then pk.hours = packInt(raw.hours, 1, 10000, 20) end

	local order = packInt(raw.order, 0, 999, 0)
	if order > 0 then pk.order = order end

	return pk
end

 
 
 
function Shop.CleanPackDoc(raw)
	local why = {}
	local doc = { v = 1, themes = {}, packs = {} }
	local themes = {}

	for _, t in ipairs(istable(raw) and istable(raw.themes) and raw.themes or {}) do
		if #doc.themes >= Shop.PackMax.themes then break end

		local id = istable(t) and packId(t.id, Shop.PackLen.theme)
		local label = istable(t) and cleanText(t.label, Shop.PackLen.theme)

		if id and label and not themes[id] then
			themes[id] = true
			doc.themes[#doc.themes + 1] = { id = id, label = label }
		end
	end

	if #doc.themes == 0 then
		for _, t in ipairs(Shop.DefaultPackThemes) do
			themes[t.id] = true
			doc.themes[#doc.themes + 1] = { id = t.id, label = t.label }
		end
	end

	local seen = {}

	for _, p in ipairs(istable(raw) and istable(raw.packs) and raw.packs or {}) do
		if #doc.packs >= Shop.PackMax.packs then
			why[#why + 1] = ("au-delà de %d lots, le reste est écarté"):format(Shop.PackMax.packs)
			break
		end

		local pk, err = Shop.CleanPack(p, themes, why)

		if not pk then
			why[#why + 1] = err
		elseif seen[pk.id] then
			why[#why + 1] = ("deux lots « %s » : le second est écarté"):format(pk.id)
		else
			pk.theme = pk.theme or doc.themes[1].id
			seen[pk.id] = true
			doc.packs[#doc.packs + 1] = pk
		end
	end

	Shop.CleanVitrine(doc, istable(raw) and raw or {}, why)

	return doc, why
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

Shop.VitrineMax = { items = 400, shelves = 12, shelfKeys = 40, banners = 8 }
Shop.VitrineLen = { n = 48, u = 64, d = 600, tag = 24, img = 300, label = 32, kicker = 24, title = 48, text = 220 }

 
Shop.ImageHosts = { "modernlyrp.fr", "i.imgur.com", "cdn.discordapp.com", "media.discordapp.net" }

 
function Shop.CleanImage(v)
	if not isstring(v) then return nil end

	v = string.Trim(v)
	if v == "" or #v > Shop.VitrineLen.img then return nil end

	if string.StartWith(v, "https://") then
		local host = string.lower(v:match("^https://([^/:%?#]+)") or "")

		for _, h in ipairs(Shop.ImageHosts) do
			if host == h or string.EndsWith(host, "." .. h) then return v end
		end

		return nil
	end

	 
	if v:find("..", 1, true) then return nil end
	if v:match("^[%w_%-/]+%.png$") or v:match("^[%w_%-/]+%.jpe?g$") then return v end

	return nil
end

local function vText(v, max)
	if not isstring(v) then return nil end
	v = string.Trim((v:gsub("[%c]", " ")))
	if v == "" then return nil end
	return MRP.Cut and MRP.Cut(v, max) or string.sub(v, 1, max)
end

local function itemKey(k)
	if not isstring(k) or #k > 96 then return nil end
	local s = string.match(k, "^([%w_]+):.+$")
	if not (s and Shop.SectionById[s]) or s == "packs" then return nil end
	return k
end

local function vId(v, max)
	if not isstring(v) then return nil end
	v = v:lower():gsub("[^%w_]", ""):sub(1, max or 32)
	return v ~= "" and v or nil
end

local function vInt(v, min, max)
	v = tonumber(v)
	if not v or v ~= v then return nil end
	v = math.floor(v)
	if v < min or v > max then return nil end
	return v
end

local ICON_FOR_SHELF = {}
for _, n in ipairs(Shop.CatIcons) do ICON_FOR_SHELF[n] = true end

function Shop.CleanVitrine(doc, raw, why)
	local L = Shop.VitrineLen

	 
	doc.items = {}
	local n = 0

	for k, e in pairs(istable(raw.items) and raw.items or {}) do
		if n >= Shop.VitrineMax.items then
			why[#why + 1] = "trop de textes d'articles : la fin est écartée"
			break
		end

		local key = itemKey(k)

		if key and istable(e) then
			local c = {
				n = vText(e.n, L.n), u = vText(e.u, L.u), d = vText(e.d, L.d), tag = vText(e.tag, L.tag),
				ord = vInt(e.ord, 1, 999), img = Shop.CleanImage(e.img),
			}

			if e.img and e.img ~= "" and not c.img then why[#why + 1] = ("image refusée pour %s (adresse ou hôte non autorisé)"):format(key) end

			if next(c) then
				doc.items[key] = c
				n = n + 1
			end
		end
	end

	 
	doc.shelves = {}
	local seen = {}

	for _, sh in ipairs(istable(raw.shelves) and raw.shelves or {}) do
		if #doc.shelves >= Shop.VitrineMax.shelves then break end

		local id = istable(sh) and vId(sh.id)
		local label = istable(sh) and vText(sh.label, L.label)

		if id and label and not seen[id] then
			seen[id] = true

			local keys, dup = {}, {}
			for _, k in ipairs(istable(sh.keys) and sh.keys or {}) do
				local key = itemKey(k)
				if key and not dup[key] and #keys < Shop.VitrineMax.shelfKeys then
					dup[key] = true
					keys[#keys + 1] = key
				end
			end

			doc.shelves[#doc.shelves + 1] = {
				id = id, label = label, icon = ICON_FOR_SHELF[sh.icon] and sh.icon or "star",
				cat = vId(sh.cat, 24) or "promo", keys = keys, on = sh.on ~= false,
			}
		end
	end

	 
	doc.banners = {}
	seen = {}

	for _, b in ipairs(istable(raw.banners) and raw.banners or {}) do
		if #doc.banners >= Shop.VitrineMax.banners then break end

		local id = istable(b) and vId(b.id)
		local title = istable(b) and vText(b.title, L.title)

		if id and title and not seen[id] then
			seen[id] = true

			local link
			local rl = istable(b.link) and b.link or {}
			if rl.t == "item" and itemKey(rl.v) then link = { t = "item", v = rl.v }
			elseif rl.t == "pack" and isstring(rl.v) and vId(rl.v) then link = { t = "item", v = "packs:" .. vId(rl.v) }
			elseif rl.t == "item" and isstring(rl.v) and rl.v:match("^packs:[%w_]+$") then link = { t = "item", v = rl.v }
			elseif rl.t == "cat" and vId(rl.v, 24) then link = { t = "cat", v = vId(rl.v, 24) }
			elseif rl.t == "ultra" then link = { t = "ultra" } end

			local start, stop = vInt(b.start, 1, 2 ^ 31 - 1), vInt(b.stop, 1, 2 ^ 31 - 1)
			if start and stop and stop <= start then stop = nil end

			doc.banners[#doc.banners + 1] = {
				id = id, title = title, kicker = vText(b.kicker, L.kicker), text = vText(b.text, L.text),
				img = Shop.CleanImage(b.img), link = link, start = start, stop = stop, on = b.on ~= false,
			}
		end
	end
end

 
 
 

 
function Shop.EurPerGold()
	local v = tonumber(MRP.Settings and MRP.Settings.Get("mrp_shop", "eur_per_gold")) or 5
	return math.Clamp(v, 0.1, 100)
end

function Shop.Euros(ug)
	local e = (tonumber(ug) or 0) / 1000000 * Shop.EurPerGold()
	return (string.format("%.2f", e):gsub("%.", ",")) .. " €"
end

function Shop.Enabled()
	return not (MRP.Settings and MRP.Settings.Get("mrp_shop", "enabled") == false)
end

if not MRP.Settings then return end

local S = MRP.Settings

S.Addon("mrp_shop", "Boutique en jeu", "Tout ce qui s'achète en Gold, depuis le menu Échap", "bag")

S.Register("mrp_shop", {
	key = "enabled", type = "bool", default = true,
	label = "Boutique ouverte",
	help = "Fermée, l'entrée du menu Échap revient à « Bientôt ». Les PNJ et les menus de chaque addon continuent de vendre.",
})

S.Register("mrp_shop", {
	key = "edit", type = "action",
	label = "Rayons et catégories",
	help = "Nommer et ordonner les catégories, y ranger les rayons, mettre des articles à la une ou les masquer. "
		.. "Les prix en Gold, les promotions et le retrait de la vente se règlent dans la boutique elle-même, "
		.. "en mode admin (Échap → Boutique en jeu → Mode admin).",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() if MRP_Shop.OpenEditor then MRP_Shop.OpenEditor() end end or nil,
})











S.Register("mrp_shop", {
	key = "eur_per_gold", type = "number", default = 5, min = 0.1, max = 100, decimals = 2, step = 0.5,
	suffix = " €",
	label = "Valeur d'un Gold",
	help = "En euros, comme sur Tebex. Calcul de départ : ~40 h de jeu gratuit pour 1 G, l'Ultra (15 €) "
		.. "se gagne en une saison à 2 h par jour, soit ~3 G : 1 G = 5 €. Sert au registre des achats.",
})








S.Register("mrp_shop", {
	key = "pack_max_off", type = "number", default = 40, min = 0, max = 95, decimals = 0, step = 5,
	suffix = " %",
	label = "Remise maximale d'un lot",
	help = "Au-delà, publier le lot demande une confirmation (journalisée, signalée sur Discord). "
		.. "Les lots d'origine vont de 15 à 35 %.",
})

S.Register("mrp_shop", {
	key = "announce", type = "bool", default = true,
	label = "Annoncer les achats dans le chat",
	help = "Quand un joueur paie son panier, tout le serveur voit ce qu'il s'est offert et un remerciement, "
		.. "avec un son. Le montant n'est jamais affiché.",
})

S.Register("mrp_shop", {
	key = "ledger", type = "action",
	label = "Achats des joueurs",
	help = "Tout ce qui a été acheté en Gold (boutique et vendeurs de la ville) : par joueur, par article et par jour, "
		.. "avec l'équivalent en euros, et les achats pas encore livrés. Relivrer ou rembourser un achat, d'un clic sur sa ligne.",
	button = "Ouvrir le registre", icon = "money", variant = "secondary",
	onClick = CLIENT and function() if MRP_Shop.OpenLedger then MRP_Shop.OpenLedger() end end or nil,
})

S.Register("mrp_shop", {
	key = "preview", type = "action",
	label = "Voir la boutique",
	help = "L'ouvre dans le menu Échap, telle que les joueurs la voient.",
	button = "Ouvrir la boutique", icon = "eye", variant = "secondary",
	onClick = CLIENT and function() if MRP_Pause and MRP_Pause.Open then MRP_Pause.Open("shop") end end or nil,
})


