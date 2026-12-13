-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_att_desc.lua
 
 
 
 

local U = MW2TFA.Utils

MW2TFA.AttDescriptions = MW2TFA.AttDescriptions or {}

 
 
 
local METRICS = {
	{"dégâts", function(s) return s.Bullet and s.Bullet.Damage and s.Bullet.Damage[1] end, true},
	{"dégâts à distance", function(s) return s.Bullet and s.Bullet.Damage and s.Bullet.Damage[2] end, true},
	{"portée", function(s) return s.Bullet and (s.Bullet.DropOffStartRange or 0) + (s.Bullet.EffectiveRange or 0) end, true},
	{"cadence de tir", function(s) return s.Primary and s.Primary.RPM end, true},
	{"recul vertical", function(s)
		local v = s.Recoil and s.Recoil.Vertical
		return istable(v) and (math.abs(v[1] or 0) + math.abs(v[2] or 0)) / 2 or nil
	end, false},
	{"recul horizontal", function(s)
		local h = s.Recoil and s.Recoil.Horizontal
		return istable(h) and (math.abs(h[1] or 0) + math.abs(h[2] or 0)) / 2 or nil
	end, false},
	{"recul en visée", function(s) return s.Recoil and s.Recoil.AdsMultiplier end, false},
	{"précision au jugé", function(s) return s.Cone and s.Cone.Hip end, false, true},
	{"pénétration", function(s) return s.Bullet and s.Bullet.Penetration and s.Bullet.Penetration.Thickness end, true},
	{"dégâts à la tête", function(s) return s.Bullet and s.Bullet.HeadshotMultiplier end, true},
	{"dispersion en tir continu", function(s) return s.Cone and s.Cone.Increase end, false},
	{"vitesse de visée", function(s) return s.Animations and s.Animations.Ads_In and s.Animations.Ads_In.Fps end, true},
	{"vitesse de rechargement", function(s) return s.Animations and s.Animations.Reload and s.Animations.Reload.Fps end, true},
	{"sortie de sprint", function(s) return s.Animations and s.Animations.Sprint_Out and s.Animations.Sprint_Out.Fps end, true},
	{"stabilité en visée", function(s) return s.Zoom and s.Zoom.IdleSway end, false, true},
	 
	{"stabilité en mouvement", function(s) return s.Zoom and s.Zoom.MovementMultiplier end, false, true},
}

local function stand_in(inUse)
	 
	return {
		m_CustomizationInUse = inUse,
		GetOwner = function() return NULL end,
		IsValid = function() return true end,
		GetClass = function() return "mw2tfa_desc" end,
		IsCarriedByLocalPlayer = function() return false end,
		EntIndex = function() return 0 end,
	}
end

 
local function buildStats(data, slot, class)
	local cust = data.Customization or {}
	local inUse = {}

	for s = 1, #cust do
		local cls = (s == slot and class) or (istable(cust[s]) and cust[s][1])
		local stored = cls and MW2TFA.Atts[cls]
		if stored then
			inUse[s] = setmetatable({Slot = s, Index = 1}, {__index = stored})
		end
	end

	local stats = U.DeepCopy(data)
	local proxy = MW2TFA.MakeProxy(stand_in(inUse), stats)

	if isfunction(stats.PreAttachments) then pcall(stats.PreAttachments, proxy) end

	for s = 1, #cust do
		local att = inUse[s]
		if att and isfunction(att.Stats) then pcall(att.Stats, att, proxy) end
	end

	return stats, inUse[slot]
end

local function isSuppressor(class)
	local seen = 0
	local att = MW2TFA.Atts[class]

	while att and seen < 16 do
		if att.ClassName == "att_suppressor" then return true end
		att = att.Base and MW2TFA.Atts[att.Base]
		seen = seen + 1
	end

	return false
end

local function fmt(n) return string.format("%d", math.Round(n)) end

local baseCache = {}

local function describe(class)
	 
	local refData, refSlot
	local keys = table.GetKeys(MW2TFA.Weapons)
	table.sort(keys)

	for _, mwClass in ipairs(keys) do
		local data = MW2TFA.Weapons[mwClass]
		for s, list in ipairs(data.Customization or {}) do
			if istable(list) and table.HasValue(list, class) then
				refData, refSlot = data, s
				break
			end
		end
		if refData then break end
	end

	if not refData then return nil end

	local key = tostring(refData.MWClass) .. "#" .. refSlot
	baseCache[key] = baseCache[key] or {buildStats(refData, refSlot, nil)}
	local base = baseCache[key][1]
	local cand = buildStats(refData, refSlot, class)

	local good, bad = {}, {}

	for _, m in ipairs(METRICS) do
		local okB, b = pcall(m[2], base)
		local okC, c = pcall(m[2], cand)

		if okB and okC and isnumber(b) and isnumber(c) and b ~= 0 then
			local pct = (c / b - 1) * 100
			if math.abs(pct) >= 1 then
				local better = (pct > 0) == m[3]
				local shown = m[4] and -pct or pct
				table.insert(better and good or bad, (shown > 0 and "+" or "") .. fmt(shown) .. " % " .. m[1])
			end
		end
	end

	local bp, cp = base.Primary or {}, cand.Primary or {}
	if isnumber(cp.ClipSize) and cp.ClipSize ~= bp.ClipSize then
		table.insert(cp.ClipSize > (bp.ClipSize or 0) and good or bad, "Chargeur : " .. cp.ClipSize .. " coups")
	end

	local bb, cb = base.Bullet or {}, cand.Bullet or {}
	if isnumber(cb.NumBullets) and cb.NumBullets ~= bb.NumBullets then
		table.insert(good, "Plombs par tir : " .. cb.NumBullets)
	end

	if cp.Automatic ~= nil and cp.Automatic ~= bp.Automatic then
		table.insert(cp.Automatic and good or bad, cp.Automatic and "Tir automatique" or "Tir semi-automatique")
	end

	local bz, cz = base.Zoom or {}, cand.Zoom or {}
	if isnumber(cz.FovMultiplier) and cz.FovMultiplier ~= bz.FovMultiplier and cz.FovMultiplier > 0 then
		table.insert(good, string.format("Grossissement : x%.1f", 1 / cz.FovMultiplier))
	end

	if isSuppressor(class) then
		table.insert(good, 1, "Silencieux : tir discret")
	end

	 
	local stored = MW2TFA.Atts[class] or {}
	local seq = function(s) local a = s.Animations and s.Animations.Reload; return a and a.Sequences and tostring(a.Sequences[1]) or "" end
	if string.find(string.lower(seq(cand)), "fast", 1, true) and not string.find(string.lower(seq(base)), "fast", 1, true) then
		table.insert(good, "Rechargement rapide")
	end
	if stored.Laser ~= nil then table.insert(good, "Pointeur laser") end
	if stored.Flashlight ~= nil then table.insert(good, "Lampe torche (touche " .. ((CLIENT and MRP and MRP.Keys and MRP.Keys.Bind) and MRP.Keys.Bind("impulse 100") or "F") .. ")") end
	if stored.Bipod then table.insert(good, "Bipied") end
	if cb.Ricochet and not bb.Ricochet then table.insert(good, "Balles ricochantes") end
	if cand.Explosive and not base.Explosive then table.insert(good, "Munitions explosives") end
	if cand.Projectile and not base.Projectile then table.insert(good, "Projectile physique") end
	if isfunction(stored.OnImpact) then table.insert(good, "Effet spécial à l'impact") end

	return {good = good, bad = bad}
end

function MW2TFA.GetAttachmentDescription(class)
	local cached = MW2TFA.AttDescriptions[class]
	if cached ~= nil then return cached or nil end

	if table.IsEmpty(MW2TFA.Weapons) then return nil end  

	local ok, d = pcall(describe, class)
	MW2TFA.AttDescriptions[class] = (ok and d) or false
	return ok and d or nil
end

 
function MW2TFA.BuildDescriptionLines(att, class)
	local C = TFA and TFA.Attachments and TFA.Attachments.Colors or {}
	local desc = {}

	if att.Category then
		table.insert(desc, C["="] or color_white)
		table.insert(desc, att.Category)
	end

	local d = MW2TFA.GetAttachmentDescription(class)

	if d then
		for _, l in ipairs(d.good) do
			table.insert(desc, C["+"] or color_white)
			table.insert(desc, l)
		end

		for _, l in ipairs(d.bad) do
			table.insert(desc, C["-"] or color_white)
			table.insert(desc, l)
		end
	end

	if att.CustomText then
		table.insert(desc, att.CustomTextColor or C["+"] or color_white)
		table.insert(desc, att.CustomText)
	end

	return desc
end

 
function MW2TFA.UpdateAttachmentDescriptions()
	if not (TFA and TFA.Attachments and TFA.Attachments.Atts) then return end
	if table.IsEmpty(MW2TFA.Weapons) then return end

	local t0, n = SysTime(), 0

	for class, att in pairs(MW2TFA.Atts) do
		local tfaAtt = att.ClassName and TFA.Attachments.Atts[MW2TFA.TFAIdFromClass(class)]
		if tfaAtt then
			tfaAtt.Description = MW2TFA.BuildDescriptionLines(att, class)
			n = n + 1
		end
	end

	MW2TFA.Debug("attachment descriptions: %d in %.2f s", n, SysTime() - t0)
end

hook.Add("InitPostEntity", "MW2TFA_AttDescriptions", MW2TFA.UpdateAttachmentDescriptions)
hook.Add("TFAAttachmentsInitialized", "MW2TFA_AttDescriptions", function()
	timer.Simple(0, MW2TFA.UpdateAttachmentDescriptions)
end)

