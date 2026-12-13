-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_bodykit.lua









































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.BODYKIT_MAX = 32           
T.BODYKIT_FAMILY = "bodykit"

 
 
T.BodyKitViews = {
	{ id = "overview",  name = "Ensemble" },
	{ id = "kit_front", name = "Avant" },
	{ id = "rear",      name = "Arrière" },
	{ id = "kit_side",  name = "Côté" },
	{ id = "kit_top",   name = "Dessus" },
}

T.BodyKitViewByID = {}
for _, v in ipairs(T.BodyKitViews) do T.BodyKitViewByID[v.id] = v end

 
T.BodyKitCategories = {
	"Pare-chocs", "Aileron", "Capot", "Bas de caisse", "Toit", "Arceau",
	"Accessoires", "Intérieur", "Feux et équipements", "Autres",
}









T.BodyKitDictDefault = {
	{ words = "headlight, taillight, brakelight, light, glow, siren, indicator, signal, reverse, brake, lightbar, licence, license, plate, laptop",
		name = "", cat = "Feux et équipements", view = "overview" },
	{ words = "bumper_front, bumperfront, bumper front, front bumper, bumpf, bumper_f, bumper_fm",
		name = "Pare-chocs avant", cat = "Pare-chocs", view = "kit_front" },
	{ words = "bumper_rear, bumperrear, bumper rear, rear bumper, bumper back, bumpr, bumper_b, bumper_bm",
		name = "Pare-chocs arrière", cat = "Pare-chocs", view = "rear" },
	{ words = "bumper", name = "Pare-chocs", cat = "Pare-chocs", view = "kit_front" },
	{ words = "wing front, wing_f, fender", name = "Aile", cat = "Accessoires", view = "kit_side" },
	{ words = "spoiler, wing", name = "Aileron", cat = "Aileron", view = "rear" },
	{ words = "hood, bonnet", name = "Capot", cat = "Capot", view = "kit_front" },
	{ words = "skirt, sidestep, side step", name = "Bas de caisse", cat = "Bas de caisse", view = "kit_side" },
	{ words = "rollcage, rolcage, roll cage, cage", name = "Arceau", cat = "Arceau", view = "kit_side" },
	{ words = "roofrack, roof rack, boot rack, rack", name = "Galerie", cat = "Toit", view = "kit_top" },
	{ words = "roof, visor", name = "Toit", cat = "Toit", view = "kit_top" },
	{ words = "bullbar, bull bar, pushbar, push bar", name = "Pare-buffle", cat = "Accessoires", view = "kit_front" },
	{ words = "exhaust", name = "Pot d'échappement", cat = "Accessoires", view = "rear" },
	{ words = "mirror", name = "Rétroviseurs", cat = "Accessoires", view = "kit_front" },
	{ words = "seat", name = "Sièges", cat = "Intérieur", view = "kit_side" },
	{ words = "steering", name = "Volant", cat = "Intérieur", view = "kit_side" },
	{ words = "door", name = "Portière", cat = "Accessoires", view = "kit_side" },
	{ words = "window", name = "Vitre", cat = "Accessoires", view = "kit_side" },
	{ words = "boot, trunk", name = "Coffre", cat = "Accessoires", view = "rear" },
	{ words = "spare, back wheel", name = "Roue de secours", cat = "Accessoires", view = "rear" },
	{ words = "towbar, tow bar", name = "Attelage", cat = "Accessoires", view = "rear" },
	{ words = "antenna", name = "Antenne", cat = "Accessoires", view = "kit_top" },
	{ words = "flag", name = "Drapeau", cat = "Accessoires", view = "kit_top" },
	{ words = "decal, sticker", name = "Décoration", cat = "Accessoires", view = "overview" },
	{ words = "bags", name = "Sacoches", cat = "Accessoires", view = "rear" },
	{ words = "tail", name = "Coque arrière", cat = "Accessoires", view = "rear" },
}

 
 
 

 
 
 
 
function T.BodyKitScan(model)
	return MRP.ModelBodygroups and MRP.ModelBodygroups(model) or nil
end

 
function T.BodyKitModelOf(class)
	local model = isstring(class) and (scripted_ents.GetMember(class, "ChassisModel") or scripted_ents.GetMember(class, "Model"))

	return isstring(model) and model ~= "" and model or nil
end

 
 
 














T.BodyKitIndex = T.BodyKitIndex or nil    

function T.BodyKitConfig()
	local c = T.Catalog and T.Catalog.bodykit

	return istable(c) and c or {}
end

 
function T.BodyKitPct()
	local v = tonumber(T.BodyKitConfig().pct)

	return v and math.Clamp(v, 0, 100) or 3
end

 
function T.BodyKitFallback()
	local v = tonumber(T.BodyKitConfig().fallback)

	return v and math.max(0, math.floor(v)) or 3000
end

function T.BodyKitDict()
	local d = T.BodyKitConfig().dict

	return istable(d) and d or T.BodyKitDictDefault
end

 
function T.BodyKitGuess(raw)
	local low = string.lower(raw or "")

	for _, e in ipairs(T.BodyKitDict()) do
		for word in string.gmatch(e.words or "", "[^,]+") do
			word = string.Trim(word)

			if word ~= "" and string.find(low, string.lower(word), 1, true) then return e end
		end
	end

	return nil
end

 
local function pretty(raw)
	local s = string.Trim(string.gsub(raw or "", "[_%-]+", " "))
	if s == "" then return "Pièce" end

	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

T.BodyKitGroupCache = T.BodyKitGroupCache or {}

 
function T.BodyKitReset()
	T.BodyKitGroupCache = {}
	T.BodyKitIndex = nil
end

 
function T.BodyKitSetting(class, index)
	if not T.BodyKitIndex then
		local idx = {}

		for _, entry in ipairs(istable(T.BodyKitConfig().classes) and T.BodyKitConfig().classes or {}) do
			if istable(entry) and isstring(entry.class) and istable(entry.groups) then
				local byIndex = {}

				for _, g in ipairs(entry.groups) do
					if istable(g) and tonumber(g.index) then byIndex[tonumber(g.index)] = g end
				end

				idx[entry.class] = byIndex
			end
		end

		T.BodyKitIndex = idx
	end

	local c = T.BodyKitIndex[class]

	return c and c[index] or {}
end

 
 
 
 
 
 
 
function T.BodyKitGroups(class)
	if not isstring(class) then return {} end

	local cached = T.BodyKitGroupCache[class]
	if cached then return cached end

	local scan = T.BodyKitScan(T.BodyKitModelOf(class)) or {}
	local out = {}

	for _, part in ipairs(scan) do
		if part.count >= 2 and part.index < T.BODYKIT_MAX then
			local o = T.BodyKitSetting(class, part.index)

			local g = T.BodyKitGuess(part.name) or {}
			local guess = {
				name = (isstring(g.name) and g.name ~= "") and g.name or pretty(part.name),
				cat = (isstring(g.cat) and g.cat ~= "") and g.cat or "Autres",
				view = T.BodyKitViewByID[g.view or ""] and g.view or "overview",
			}

			 
			 
			local variants, defaults, n = {}, {}, 0
			local names = {}

			for _, e in ipairs(istable(o.variants) and o.variants or {}) do
				if istable(e) and tonumber(e.v) then names[tonumber(e.v)] = e.name end
			end

			for v = 0, part.count - 1 do
				local default

				if part.empty[v] then
					default = "Sans"
				else
					n = n + 1
					default = ("Variante %d"):format(n)
				end

				local custom = names[v]
				defaults[v] = default
				variants[v] = (isstring(custom) and custom ~= "") and custom or default
			end

			out[#out + 1] = {
				index = part.index,
				raw = part.name,
				count = part.count,
				on = o.off ~= true,
				name = (isstring(o.name) and o.name ~= "") and o.name or guess.name,
				cat = (isstring(o.cat) and o.cat ~= "") and o.cat or guess.cat,
				view = T.BodyKitViewByID[o.view or ""] and o.view or guess.view,
				price = tonumber(o.price),
				vip = o.vip == true,
				level = math.max(0, math.floor(tonumber(o.level) or 0)),
				variants = variants,
				defaults = defaults,
				empty = part.empty,
				guess = guess,
			}
		end
	end

	T.BodyKitGroupCache[class] = out

	return out
end

 
function T.BodyKitGroup(class, index)
	for _, g in ipairs(T.BodyKitGroups(class)) do
		if g.index == index then return g end
	end

	return nil
end

 
 
 
 
function T.BodyKitPrice(class, index)
	local g = T.BodyKitGroup(class, index)
	if g and g.price then return math.max(0, math.floor(g.price)) end

	local car = T.CarValue and T.CarValue(class) or T.VehiclePrice and T.VehiclePrice(class) or 0
	if car > 0 then return math.floor(car * T.BodyKitPct() / 100) end

	return T.BodyKitFallback()
end

 
 
 

T.BodyKitTagCache = T.BodyKitTagCache or {}    
T.BodyKitClassByTag = T.BodyKitClassByTag or {}

 
function T.BodyKitTag(class)
	local tag = T.BodyKitTagCache[class]

	if not tag then
		tag = ("%08x"):format(tonumber(util.CRC(class)) or 0)
		T.BodyKitTagCache[class] = tag
		T.BodyKitClassByTag[tag] = class
	end

	return tag
end

 
function T.BodyKitClassOf(tag)
	local class = T.BodyKitClassByTag[tag]
	if class then return class end

	for name, t in pairs(scripted_ents.GetList()) do
		if istable(t) and istable(t.t) and (t.t.ChassisModel or t.t.IsGlideVehicle) then T.BodyKitTag(name) end
	end

	return T.BodyKitClassByTag[tag]
end

 
function T.BodyKitCode(class, variant)
	return T.BodyKitTag(class) .. "_" .. tostring(variant)
end

 
function T.BodyKitParse(index, code)
	local tag, v = string.match(tostring(code or ""), "^(%x%x%x%x%x%x%x%x)_(%d%d?)$")
	if not tag then return nil end

	local class = T.BodyKitClassOf(tag)
	local g = class and T.BodyKitGroup(class, index)
	v = tonumber(v)

	if not (g and v and v < g.count) then return nil end

	return {
		id = tag .. "_" .. v,
		name = g.name .. " : " .. g.variants[v],
		help = "Une pièce de carrosserie du modèle. Elle ne change rien à la conduite.",
		effects = {},
		kit = { class = class, index = index, variant = v },
		priceKey = "custom",
	}
end

 
function T.BodyKitEncode(groups)
	local parts = {}

	for idx, v in SortedPairs(groups or {}) do
		if tonumber(v) and tonumber(v) ~= 0 then parts[#parts + 1] = idx .. "=" .. v end
	end

	return table.concat(parts, ",")
end

function T.BodyKitDecode(text)
	local out = {}

	for idx, v in string.gmatch(tostring(text or ""), "(%d+)=(%d+)") do
		out[tonumber(idx)] = tonumber(v)
	end

	return out
end

 
 
 






if T.Families and not T.FamilyByID[T.BODYKIT_FAMILY] then
	local fam = { id = T.BODYKIT_FAMILY, name = "Kit carrosserie", icon = "edit", view = "overview" }

	T.Families[#T.Families + 1] = fam
	fam.order = #T.Families
	T.FamilyByID[fam.id] = fam
end

for i = 0, T.BODYKIT_MAX - 1 do
	local id = "bodykit_" .. i
	local slot = T.SlotByID[id]
	local fresh = slot == nil

	slot = slot or {}
	slot.id = id
	slot.family = T.BODYKIT_FAMILY
	slot.kind = "choice"
	slot.name = "Pièce de carrosserie"
	slot.icon = "tuning_paint"
	slot.help = "Une pièce de carrosserie du modèle. Elle ne change rien à la conduite ; démontée, elle revient au stock."
	slot.options = { { id = "custom", name = "Pièce de carrosserie", template = true, price = 0 } }
	slot.optionByID = { custom = slot.options[1] }
	slot.dynamic = true
	slot.external = true
	slot.noEditor = true
	slot.bodykitIndex = i
	slot.parse = function(code) return T.BodyKitParse(i, code) end

	if fresh then
		T.Slots[#T.Slots + 1] = slot
		slot.order = #T.Slots
		slot.maxGrade = T.GOLD_GRADE
		T.SlotByID[id] = slot
	end
end

 
function T.BodyKitSlotName(slot, class)
	local g = slot and slot.bodykitIndex and T.BodyKitGroup(class, slot.bodykitIndex)

	return g and g.name or (slot and slot.name) or "?"
end

if CLIENT then
	hook.Add("MRP_Tuning.Catalog", "mrp_tuning.BodyKit", function() T.BodyKitReset() end)
end

