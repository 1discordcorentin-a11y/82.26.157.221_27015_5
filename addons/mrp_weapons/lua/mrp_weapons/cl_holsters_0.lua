-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/cl_holsters.lua





























local H = MRP_Weapons.Holsters

 
 
 
 
local REFRESH = 0.25

 
local cvDist = CreateClientConVar("mrp_holsters_distance", "1", true, false,
	"Part de la distance d'affichage des armes rangées des autres (0.25 à 1)", 0.25, 1)

 
local W = Matrix()

 
local ENTITY = FindMetaTable("Entity")
local colorAlpha = ENTITY.GetColor4Part
	and function(ent) local _, _, _, a = ent:GetColor4Part() return a end
	or function(ent) return ent:GetColor().a end

 
 
 
local SHADOW_PASS = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)

H.Active = H.Active or {}        
H.Displays = H.Displays or {}    

 
 
 

local function dropDisplay(ply, class)
	local byClass = H.Displays[ply]
	local disp = byClass and byClass[class]

	if disp then
		disp:Remove()
		byClass[class] = nil
	end
end

local function dropPlayer(ply)
	for class in pairs(H.Displays[ply] or {}) do dropDisplay(ply, class) end

	H.Displays[ply] = nil
	H.Active[ply] = nil
end

local function displayFor(ply, class)
	H.Displays[ply] = H.Displays[ply] or {}

	local disp = H.Displays[ply][class]
	if disp then return disp end

	disp = MRP.Weapon and MRP.Weapon.Display and MRP.Weapon.Display(class)
	if not disp then return nil end

	H.Displays[ply][class] = disp

	return disp
end

 
local function syncAttachments(entry)
	if not IsValid(entry.wep) or not MRP_Weapons.MountedOn then return end

	local list = MRP_Weapons.MountedOn(entry.wep)
	local sig = table.concat(list, ",")

	if sig ~= entry.disp.mrpHolsterSig then
		entry.disp.mrpHolsterSig = sig
		entry.disp:SetAttachments(list)
	end
end

 
 
 

local function hidden(ply)
	if not IsValid(ply) or not ply:Alive() or ply:IsDormant() then return true end
	if ply:GetNoDraw() then return true end

	 
	 
	 
	if ply:GetColor().a < 20 then return true end

	return false
end

 
local function wanted(ply)
	local out = {}
	local active = ply:GetActiveWeapon()
	local candidates = {}

	for _, wep in ipairs(ply:GetWeapons()) do
		 
		if IsValid(wep) and wep ~= active and not (MRP.WeaponAside and MRP.WeaponAside(wep)) then
			local class = wep:GetClass()
			local info = H.Info(class)

			if info and H.Shown(class, info) and H.VisibleOn(ply, info.cat) then
				local len = (info.center and info.butt) and (info.center.x - info.butt.x) or 0
				candidates[#candidates + 1] = { class = class, wep = wep, info = info, order = H.CatOrder[info.cat] or 9, len = len }
			end
		end
	end

	 
	local preview = ply == LocalPlayer() and H.Preview

	if preview then
		local info = H.Info(preview.class)

		if info then
			out[1] = { class = preview.class, info = info, slot = preview.slot, preview = true }
		end
	end

	table.sort(candidates, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		if a.len ~= b.len then return a.len > b.len end
		return a.class < b.class
	end)

	local used = {}
	for _, e in ipairs(out) do used[e.slot] = true end

	for _, c in ipairs(candidates) do
		if not (preview and c.class == preview.class) then
			for _, slot in ipairs(H.PlacesOf(c.class, c.info)) do
				if not used[slot] then
					used[slot] = true
					out[#out + 1] = { class = c.class, wep = c.wep, info = c.info, slot = slot }
					break
				end
			end
		end
	end

	return out
end

function H.Refresh()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local enabled = H.Enabled() and MRP.Weapon and MRP.Weapon.Display
	local eye = EyePos()
	local part = math.Clamp(cvDist:GetFloat(), 0.25, 1)
	local maxSqr = (H.Distance() * part) ^ 2
	local fullSqr = (math.min(H.FullDistance(), H.Distance()) * part) ^ 2

	 
	local players = {}

	for _, ply in player.Iterator() do
		local d = ply:GetPos():DistToSqr(eye)

		if enabled and (d <= maxSqr or ply == me) and not hidden(ply) then
			players[#players + 1] = { ply = ply, d = d }
		elseif H.Active[ply] or H.Displays[ply] then
			dropPlayer(ply)
		end
	end

	table.sort(players, function(a, b) return a.d < b.d end)

	local budget = H.MaxDisplays()

	for _, p in ipairs(players) do
		local ply = p.ply
		local list = {}
		local keep = {}
		local full = ply == me or p.d <= fullSqr

		 
		for _, entry in ipairs(budget > 0 and wanted(ply) or {}) do
			if budget <= 0 then break end

			entry.disp = displayFor(ply, entry.class)

			if entry.disp then
				budget = budget - 1
				keep[entry.class] = true
				entry.full = full
				if not entry.preview then
					syncAttachments(entry)
					H.LocalMatrix(entry)
				end
				list[#list + 1] = entry
			end
		end

		for class in pairs(H.Displays[ply] or {}) do
			if not keep[class] then dropDisplay(ply, class) end
		end

		H.Active[ply] = #list > 0 and list or nil
	end
end

timer.Create("MRP.Weapons.Holsters", REFRESH, 0, function()
	local ok, err = pcall(H.Refresh)
	if not ok and not H.RefreshFailed then
		H.RefreshFailed = true
		ErrorNoHalt("[mrp_weapons] armes rangées : " .. tostring(err) .. "\n")
	end
end)

hook.Add("EntityRemoved", "MRP.Weapons.Holsters", function(ent)
	if ent:IsPlayer() then dropPlayer(ent) end
end)

 
 
 

 
 
local boneCache = {}

local function boneOf(ply, name)
	local model = ply:GetModel() or ""
	local byModel = boneCache[model]

	if not byModel then
		byModel = {}
		boneCache[model] = byModel
	end

	local id = byModel[name]

	if id == nil then
		id = ply:LookupBone(name) or false
		byModel[name] = id
	end

	return id or nil
end

 
local function anchorOf(entry, slot)
	local info = entry.info

	if info.center then
		return slot.anchor == "butt" and info.butt or info.center
	end

	 
	local mins, maxs = entry.disp:Bounds()
	if not mins then return vector_origin end

	local c = (mins + maxs) * 0.5
	if slot.anchor == "butt" then c.x = mins.x end

	return c
end

 
 
 
 
 
 
function H.LocalMatrix(entry)
	local slot = H.Slots[entry.slot]
	if not slot then entry.lm = nil return nil end

	local dpos, dang = H.Delta(entry.class)
	local m = Matrix()

	m:Translate(slot.pos)
	m:Rotate(slot.ang)
	m:Translate(dpos)
	m:Rotate(dang)
	m:Translate(-anchorOf(entry, slot))
	if entry.info.rot then m:Rotate(entry.info.rot) end

	entry.lm = m
	entry.bone = slot.bone

	return m
end

 
local function placed(ply, entry)
	local bone = boneOf(ply, entry.bone)
	local m = bone and ply:GetBoneMatrix(bone)
	if not m then return nil end

	 
	 
	W:SetTranslation(m:GetTranslation())
	W:SetAngles(m:GetAngles())
	W:Mul(entry.lm)

	return W:GetTranslation(), W:GetAngles()
end

 
function H.Transform(ply, entry)
	local slot = H.Slots[entry.slot]
	if not slot then return nil end

	local bone = boneOf(ply, slot.bone)
	local m = bone and ply:GetBoneMatrix(bone)
	if not m then return nil end

	local pos, ang = LocalToWorld(slot.pos, slot.ang, m:GetTranslation(), m:GetAngles())

	local dpos, dang
	if entry.preview and H.Preview and H.Preview.d then
		local d = H.Preview.d
		dpos, dang = Vector(d[1], d[2], d[3]), Angle(d[4], d[5], d[6])
	else
		dpos, dang = H.Delta(entry.class)
	end

	pos, ang = LocalToWorld(dpos, dang, pos, ang)

	local origin = LocalToWorld(-anchorOf(entry, slot), angle_zero, pos, ang)
	local _, wang = LocalToWorld(vector_origin, entry.info.rot or angle_zero, vector_origin, ang)

	return origin, wang
end

hook.Add("PostPlayerDraw", "MRP.Weapons.Holsters", function(ply, flags)
	local list = H.Active[ply]
	if not list then return end

	if flags and bit.band(flags, SHADOW_PASS) ~= 0 then return end

	local active = ply:GetActiveWeapon()
	local alpha = colorAlpha(ply)
	if alpha < 255 then render.SetBlend(alpha / 255) end

	for _, entry in ipairs(list) do
		local disp = entry.disp

		 
		if disp and not disp.mrpHolsterFailed and (entry.preview or (IsValid(entry.wep) and entry.wep ~= active)) then
			local pos, ang

			if entry.lm then
				pos, ang = placed(ply, entry)
			else
				pos, ang = H.Transform(ply, entry)
			end

			if pos then
				disp:SetTransform(pos, ang)

				local ok, err = pcall(disp.DrawParts, disp, not entry.full)

				if not ok then
					disp.mrpHolsterFailed = true
					ErrorNoHalt(("[mrp_weapons] arme rangée %s : %s\n"):format(entry.class, tostring(err)))
				end
			end
		end
	end

	if alpha < 255 then render.SetBlend(1) end
end)







hook.Add("MRP.ScenePostDraw", "MRP.Weapons.Holsters", function(ent, ply)
	local list = IsValid(ply) and H.Active[ply]
	if not list or not IsValid(ent) then return end

	local active = ply:GetActiveWeapon()

	for _, entry in ipairs(list) do
		local disp = entry.disp

		if disp and not disp.mrpHolsterFailed and not entry.preview and entry.lm
			and IsValid(entry.wep) and entry.wep ~= active then
			local pos, ang = placed(ent, entry)

			if pos then
				disp:SetTransform(pos, ang)

				local ok, err = pcall(disp.DrawParts, disp, false)

				if not ok then
					disp.mrpHolsterFailed = true
					ErrorNoHalt(("[mrp_weapons] arme rangée %s : %s\n"):format(entry.class, tostring(err)))
				end
			end
		end
	end
end)

