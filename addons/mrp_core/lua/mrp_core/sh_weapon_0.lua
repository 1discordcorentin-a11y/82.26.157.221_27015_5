-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_weapon.lua




























MRP = MRP or {}
MRP.Weapon = MRP.Weapon or {}

local Weapon = MRP.Weapon

 
 
 
 
local SKIP_KEYS = { BaseClass = true }

 
 
 

 
 
local cache = {}

 
function Weapon.Flush()
	cache = {}
end

 
 
 
function Weapon.Get(class)
	if not isstring(class) or class == "" then return nil end

	local hit = cache[class]
	if hit ~= nil then
		return hit or nil
	end

	local swep = weapons.Get(class)

	 
	 
	cache[class] = swep or false

	return swep
end

 
function Weapon.Exists(class)
	return Weapon.Get(class) ~= nil
end

 
 
 
function Weapon.Info(class)
	local swep = Weapon.Get(class)
	if not swep then return nil end

	return {
		class = class,
		name  = swep.PrintName or class,
		model = swep.WorldModel or "",
		category = swep.Category,

		 
		 
		mw = swep.IsMW2TFAWeapon and true or false,
	}
end

 
 
 

 
function Weapon.Att(id)
	if not isstring(id) or id == "" then return nil end
	if not istable(TFA) or not istable(TFA.Attachments) then return nil end
	if not istable(TFA.Attachments.Atts) then return nil end

	return TFA.Attachments.Atts[id]
end

 
 
 
 
 
 
 
local function phrase(text, fallback)
	if not isstring(text) or text == "" then return fallback end
	if string.sub(text, 1, 1) ~= "#" then return text end

	local key = string.sub(text, 2)

	if CLIENT and language and isfunction(language.GetPhrase) then
		local out = language.GetPhrase(key)

		 
		 
		if isstring(out) and out ~= "" and out ~= key then return out end
	end

	return fallback or key
end

 
 
 
function Weapon.AttInfo(id)
	local att = Weapon.Att(id)
	if not att then return nil end

	return {
		id = id,
		name = phrase(att.Name, phrase(att.ShortName, id)),
		short = phrase(att.ShortName, nil),
		icon = att.Icon,
		description = att.Description,
	}
end

 
 
 
 
 
 
 
 
 
function Weapon.Slots(class)
	local swep = Weapon.Get(class)
	if not swep or not istable(swep.Attachments) then return {} end

	local slots = {}

	for key, data in pairs(swep.Attachments) do
		if not SKIP_KEYS[key] and istable(data) and istable(data.atts) then
			local atts, missing = {}, {}

			for _, id in ipairs(data.atts) do
				table.insert(Weapon.Att(id) and atts or missing, id)
			end

			table.insert(slots, {
				key = key,
				order = data.order,
				atts = atts,
				missing = missing,
			})
		end
	end

	 
	 
	 
	 
	 
	table.sort(slots, function(a, b)
		local oa, ob = a.order or math.huge, b.order or math.huge
		if oa ~= ob then return oa < ob end

		return tostring(a.key) < tostring(b.key)
	end)

	return slots
end

 
 
 





























 
local function mwData(swep)
	if not swep or not swep.IsMW2TFAWeapon then return nil end
	if not istable(MW2TFA) or not istable(MW2TFA.Weapons) or not istable(MW2TFA.Atts) then return nil end

	local data = MW2TFA.Weapons[swep.MWClass or ""]

	if not istable(data) or not istable(data.Customization) then return nil end

	return data
end

 
local function mwClass(id)
	if not isstring(id) or not isfunction(MW2TFA.ClassFromTFAId) then return nil end

	return MW2TFA.ClassFromTFAId(id)
end

 
 
 
 
 
 
 
local function mwSelection(data, atts)
	local wanted = {}

	for _, id in ipairs(istable(atts) and atts or {}) do
		local class = mwClass(id)

		if class then wanted[class] = true end
	end

	local out = {}

	for slot, classes in ipairs(data.Customization) do
		if istable(classes) then
			local pick, index = classes[1], 1

			for i = 2, #classes do
				if wanted[classes[i]] then
					pick, index = classes[i], i

					break
				end
			end

			local att = pick and MW2TFA.Atts[pick]

			if istable(att) then
				out[#out + 1] = { slot = slot, class = pick, index = index, att = att }
			end
		end
	end

	return out
end

 
local function has(list, value)
	if not istable(list) then return false end

	for _, v in ipairs(list) do
		if v == value then return true end
	end

	return false
end

 
 
 
 
 
 
local function mwLocal(ve, picked)
	local oPos, oAng = Vector(), Angle()

	if istable(ve.Offsets) then
		for _, sel in ipairs(picked) do
			local o = ve.Offsets[sel.class]

			if istable(o) and o[1] and o[2] then
				oPos:Add(o[1])
				oAng:Add(o[2])
			end
		end
	end

	local a = ve.Angles or Angle()
	local ang = Angle()

	ang:RotateAroundAxis(ang:Forward(), a.r + oAng.r)
	ang:RotateAroundAxis(ang:Right(), a.y + oAng.y)
	ang:RotateAroundAxis(ang:Up(), a.p + oAng.p)

	local p = ve.Position or Vector()

	local pos = ang:Forward() * (p.y + oPos.y)
		+ ang:Right() * (p.x + oPos.x)
		+ ang:Up() * (p.z + oPos.z)

	return pos, ang
end

 
local function mwName(slot)
	return "mw" .. slot
end

 
 
 
local function mwElements(data, atts)
	local picked = mwSelection(data, atts)

	 
	local blocked = {}

	for _, sel in ipairs(picked) do
		for _, name in ipairs(istable(sel.att.BlockedBodygroups) and sel.att.BlockedBodygroups or {}) do
			blocked[name] = true
		end
	end

	local rootGroups, partGroups = {}, {}

	for _, sel in ipairs(picked) do
		for name, value in pairs(istable(sel.att.Bodygroups) and sel.att.Bodygroups or {}) do
			if not blocked[name] then rootGroups[name] = value end
		end

		for name, value in pairs(istable(sel.att.AttachmentBodygroups) and sel.att.AttachmentBodygroups or {}) do
			if not blocked[name] then partGroups[name] = value end
		end
	end

	 
	 
	local shown = {}

	for _, sel in ipairs(picked) do
		local att = sel.att

		if isstring(att.Model) and att.Model ~= "" and att.ShowOnWorldModel ~= false then
			shown[#shown + 1] = sel
		end
	end

	local out = {}

	for _, sel in ipairs(shown) do
		local att = sel.att
		local ve = istable(att.VElement) and att.VElement or nil
		local pos, ang

		if ve then pos, ang = mwLocal(ve, picked) end

		 
		 
		local parents = {}

		if not ve then
			for _, other in ipairs(shown) do
				if other ~= sel and not istable(other.att.VElement)
					and (has(att.BonemergeToCategory, other.att.Category)
						or has(att.BonemergeToAttachment, other.class)) then
					parents[#parents + 1] = mwName(other.slot)
				end
			end
		end

		out[#out + 1] = {
			name = mwName(sel.slot),
			model = att.Model,
			bone = ve and ve.Bone or nil,
			bonemerge = ve == nil,

			mw = {
				class = sel.class,
				category = att.Category,
				parents = parents,
				groups = partGroups,
				pos = pos,
				ang = ang,

				 
				 
				 
				lens = istable(att.Optic) and (att.Optic.LensBodygroup or "lens") or nil,
			},
		}
	end

	return out, { bodygroups = rootGroups, studio = true }
end

 
 
 
 
 
 
 
 
 
 
local function mwValidate(data, atts)
	local picked = mwSelection(data, atts)

	local function blocks(inUse, sel)
		local a, b = inUse.att, sel.att

		if has(a.ExcludedAttachments, sel.class) then return true end

		if istable(a.ExcludedCategories) then
			if has(a.ExcludedCategories, b.Category) then return true end

			for _, alias in ipairs(istable(b.CategoryAliases) and b.CategoryAliases or {}) do
				if has(a.ExcludedCategories, alias) then return true end
			end
		end

		if has(b.ExcludedByAttachments, inUse.class) then return true end

		if has(b.ExcludedByCategories, a.Category) and inUse.index > 1 then return true end

		return false
	end

	local limit = istable(MW2TFA.CV) and MW2TFA.CV.CustomizationLimit
		and MW2TFA.CV.CustomizationLimit:GetInt() or 0

	local counted = 0

	for _, sel in ipairs(picked) do
		if sel.index > 1 and not sel.att.CosmeticChange then counted = counted + 1 end
	end

	if limit > 0 and counted > limit then
		return false, ("trop d'accessoires : %d au plus sur cette arme"):format(limit)
	end

	for _, sel in ipairs(picked) do
		 
		 
		if sel.index > 1 then
			for _, other in ipairs(picked) do
				if other ~= sel and blocks(other, sel) then
					return false, "accessoires incompatibles"
				end
			end
		end
	end

	return true
end






local MW_LABEL = {
	["Barrels"]        = "Canon",
	["Stocks"]         = "Crosse",
	["Magazines"]      = "Chargeur",
	["Muzzle Devices"] = "Bouche",
	["Sights"]         = "Viseur",
	["Lasers"]         = "Rail latéral",
	["Grips"]          = "Sous-canon",
	["Underbarrels"]   = "Sous-canon",
	["Perks"]          = "Atout",
	["Receivers"]      = "Boîtier",
	["Pistol Grips"]   = "Poignée",
	["Pumps"]          = "Pompe",
	["Forends"]        = "Garde-main",
	["Rails"]          = "Rail",
	["Toprails"]       = "Rail",
	["Bolts"]          = "Culasse",
	["Ammo"]           = "Munitions",
	["Arrows"]         = "Munitions",
	["Conversions"]    = "Conversion",
}

 
local function mwSlotLabel(group)
	for _, id in ipairs(group.atts or {}) do
		local class = mwClass(id)
		local att = class and MW2TFA.Atts[class]
		local label = istable(att) and MW_LABEL[tostring(att.Category)]

		if label then return label end
	end

	return nil
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
function Weapon.Validate(class, atts)
	local swep = Weapon.Get(class)
	if not swep then return false, "arme inconnue" end
	if not istable(atts) then return false, "liste invalide" end

	local slots = Weapon.Slots(class)

	 
	local slotOf = {}

	for _, slot in ipairs(slots) do
		for _, id in ipairs(slot.atts) do
			slotOf[id] = slot.key
		end
	end

	local wanted, taken = {}, {}

	for _, id in ipairs(atts) do
		if not isstring(id) then return false, "identifiant invalide" end
		if wanted[id] then return false, "accessoire en double" end

		local slot = slotOf[id]
		if not slot then return false, "accessoire refuse par cette arme" end

		 
		 
		if taken[slot] then return false, "deux accessoires sur le meme emplacement" end

		wanted[id] = true
		taken[slot] = true
	end

	for id in pairs(wanted) do
		local needs = istable(swep.AttachmentDependencies) and swep.AttachmentDependencies[id]

		if istable(needs) then
			for _, dep in ipairs(needs) do
				if not wanted[dep] then return false, "accessoire manquant : " .. dep end
			end
		end

		local blocks = istable(swep.AttachmentExclusions) and swep.AttachmentExclusions[id]

		if istable(blocks) then
			for _, other in ipairs(blocks) do
				if wanted[other] then return false, "accessoires incompatibles" end
			end
		end
	end

	local mw = mwData(swep)

	if mw then return mwValidate(mw, atts) end

	return true
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Weapon.Elements(class, atts)
	local swep = Weapon.Get(class)
	if not swep then return "", {} end

	local model = swep.WorldModel or ""

	local mw = mwData(swep)

	if mw then
		local elements, state = mwElements(mw, atts)

		return model, elements, state
	end

	if not istable(swep.WElements) then return model, {} end

	 
	local active = {}

	for name, element in pairs(swep.WElements) do
		if not SKIP_KEYS[name] and istable(element) then
			active[name] = element.active and true or false
		end
	end

	for _, id in ipairs(istable(atts) and atts or {}) do
		local att = Weapon.Att(id)
		local overrides = att and istable(att.WeaponTable) and att.WeaponTable.WElements

		if istable(overrides) then
			for name, over in pairs(overrides) do
				if active[name] ~= nil and istable(over) and over.active ~= nil then
					active[name] = over.active and true or false
				end
			end
		end
	end

	local out = {}

	for name, on in pairs(active) do
		local element = swep.WElements[name]

		 
		 
		if on and isstring(element.model) and element.model ~= "" then
			table.insert(out, {
				name = name,
				model = element.model,
				bone = element.bone,

				 
				 
				 
				 
				 
				 
				bonemerge = element.bonemerge and true or false,
				rel = element.rel,

				pos = element.pos,
				angle = element.angle,
				size = element.size,
				color = element.color,
				material = element.material,
				skin = element.skin,
				bodygroup = element.bodygroup,
			})
		end
	end

	 
	 
	table.sort(out, function(a, b) return a.name < b.name end)

	return model, out
end

 
 
 


















local BONE_LABEL = {
	ATTACH_Muzzle   = "Bouche",
	ATTACH_ModKit   = "Viseur",
	A_Optic         = "Viseur",
	ATTACH_Foregrip = "Sous-canon",
	ATTACH_GL       = "Sous-canon",
	ATTACH_Laser    = "Rail latéral",
}

 
local function labelFromID(id)
	if string.find(id, "skin", 1, true) then return "Apparence" end
	if string.match(id, "^am_") or string.match(id, "_am_") then return "Munitions" end
	if string.match(id, "^sg_") or string.match(id, "_sg_") then return "Munitions" end

	return nil
end

 
 
 
 
 
 
function Weapon.SlotLabel(class, group)
	if not istable(group) then return "Accessoires" end

	local swep = Weapon.Get(class)

	if mwData(swep) then
		local label = mwSlotLabel(group)

		if label then return label end
	end

	if swep and istable(swep.WElements) then
		for _, id in ipairs(group.atts or {}) do
			local att = Weapon.Att(id)
			local overrides = att and istable(att.WeaponTable) and att.WeaponTable.WElements

			if istable(overrides) then
				for name, over in pairs(overrides) do
					 
					 
					if istable(over) and over.active and istable(swep.WElements[name]) then
						local label = BONE_LABEL[tostring(swep.WElements[name].bone)]

						if label then return label end
					end
				end
			end
		end
	end

	for _, id in ipairs(group.atts or {}) do
		local label = labelFromID(id)

		if label then return label end
	end

	return "Accessoires"
end

 
 
 
 
 
 
 
 
function Weapon.AttElements(class, att)
	local swep = Weapon.Get(class)
	local info = Weapon.Att(att)

	 
	 
	local mw = mwData(swep)

	if mw then
		local wanted = mwClass(att)
		local stored = wanted and MW2TFA.Atts[wanted]

		if not istable(stored) or not isstring(stored.Model) or stored.Model == ""
			or stored.ShowOnWorldModel == false then
			return {}
		end

		for slot, classes in ipairs(mw.Customization) do
			if istable(classes) then
				for i = 2, #classes do
					if classes[i] == wanted then return { mwName(slot) } end
				end
			end
		end

		return {}
	end

	if not swep or not info or not istable(swep.WElements) then return {} end

	local overrides = istable(info.WeaponTable) and info.WeaponTable.WElements
	if not istable(overrides) then return {} end

	local out = {}

	for name, over in pairs(overrides) do
		if istable(over) and over.active and istable(swep.WElements[name]) then
			out[#out + 1] = name
		end
	end

	table.sort(out)

	return out
end













MRP.WeaponAsideNW = "MRPCote"

 
function MRP.WeaponAside(wep)
	return IsValid(wep) and wep:GetNW2Bool(MRP.WeaponAsideNW, false) == true
end

