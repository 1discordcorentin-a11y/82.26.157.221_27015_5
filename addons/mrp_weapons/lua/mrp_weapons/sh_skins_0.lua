-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_skins.lua






























MRP_Weapons = MRP_Weapons or {}
MRP_Weapons.Skins = MRP_Weapons.Skins or {}

local S = MRP_Weapons.Skins

 
S.Category = "Skins"

 
local ORIGIN = {
	att_skin_default = true,
	mw19_att_skin_default = true,
}

 
 
 

 
local function tfaAtt(att)
	if not isstring(att) or att == "" then return nil end
	if not istable(TFA) or not istable(TFA.Attachments) then return nil end
	if not istable(TFA.Attachments.Atts) then return nil end

	return TFA.Attachments.Atts[att]
end

 
local function mwAtt(tbl)
	if not istable(tbl) or not isstring(tbl.MWClass) then return nil end
	if not istable(MW2TFA) or not istable(MW2TFA.Atts) then return nil end

	return MW2TFA.Atts[tbl.MWClass]
end

 
 
 
local function isSellableSkin(att)
	if ORIGIN[att] then return false end

	local tbl = tfaAtt(att)
	if not tbl then return false end

	if tbl.MWCategory ~= S.Category and tbl.Category ~= S.Category then return false end

	if isstring(tbl.MWClass) and ORIGIN[tbl.MWClass] then return false end

	 
	local mw = mwAtt(tbl)
	if mw and mw.Category == S.Category and mw.Skin == nil then return false end

	return true
end

 
 
 
 
 
 
 
 
 
local QMARK = "entities/tfa_qmark.png"

local function iconOf(tbl)
	local icon = isstring(tbl.Icon) and tbl.Icon or nil

	if icon and icon ~= "" and icon ~= QMARK then return icon end

	local rest = isstring(tbl.MWClass) and string.match(tbl.MWClass, "^att_skin_(.+)$")

	if rest then
		local guess = "mw2tfa_skins/icons/" .. rest .. ".png"

		if file.Exists("materials/" .. guess, "GAME") then return guess end
	end

	return icon or QMARK
end

 
 
 
 
 
 
 
 

local catalog

 
function S.Flush()
	catalog = nil
end

local function build()
	local list, byAtt, byClass = {}, {}, {}

	for _, stored in ipairs(weapons.GetList()) do
		local class = stored.ClassName

		if isstring(class) and MRP.Weapon.Exists(class) then
			for _, slot in ipairs(MRP.Weapon.Slots(class)) do
				for _, att in ipairs(slot.atts) do
					if isSellableSkin(att) then
						local info = MRP.Weapon.AttInfo(att) or {}
						local tbl = tfaAtt(att)

						local entry = {
							att = att,
							class = class,
							name = info.name or att,
							icon = iconOf(tbl),
						}

						list[#list + 1] = entry

						byAtt[att] = byAtt[att] or { classes = {}, name = entry.name, icon = entry.icon }
						byAtt[att].classes[class] = true

						byClass[class] = byClass[class] or {}
						byClass[class][#byClass[class] + 1] = att
					end
				end
			end
		end
	end

	 
	table.sort(list, function(a, b)
		if a.class ~= b.class then return a.class < b.class end
		if a.name ~= b.name then return a.name < b.name end

		return a.att < b.att
	end)

	for _, atts in pairs(byClass) do table.sort(atts) end

	return { list = list, byAtt = byAtt, byClass = byClass }
end

local function get()
	if catalog then return catalog end

	local built = build()

	if #built.list > 0 then catalog = built end

	return built
end

 
 
hook.Add("InitPostEntity", "MRP.Weapons.Skins.Flush", S.Flush)
hook.Add("OnReloaded", "MRP.Weapons.Skins.Flush", S.Flush)

 
 
 

 
 
 
function S.List()
	local out = {}

	for i, e in ipairs(get().list) do
		out[i] = { att = e.att, class = e.class, name = e.name, icon = e.icon }
	end

	return out
end

 
function S.IsSkin(att)
	return isstring(att) and get().byAtt[att] ~= nil
end

 
function S.IsSkinOf(class, att)
	local e = isstring(att) and get().byAtt[att]

	return e ~= nil and e ~= false and e.classes[class] == true
end

 
function S.SkinsOf(class)
	local atts = get().byClass[class]

	return atts and table.Copy(atts) or {}
end

 
function S.HasSkins(class)
	return get().byClass[class] ~= nil
end

 
function S.Info(att)
	local e = isstring(att) and get().byAtt[att]
	if not e then return nil end

	return { name = e.name, icon = e.icon, classes = table.Copy(e.classes) }
end

 
function S.MountedOn(wep)
	local out = {}

	for _, att in ipairs(MRP_Weapons.MountedOn(wep)) do
		if S.IsSkin(att) then out[#out + 1] = att end
	end

	return out
end

