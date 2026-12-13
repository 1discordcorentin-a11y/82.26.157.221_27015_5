-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_juice.lua



















local M = MRP_Miner

local GLINT = Material("sprites/light_glow02_add")
local STAR = Material("sprites/glow04_noz")

local function fx() return MRP.Fx end

local function holdingPick(me)
	local wep = me:GetActiveWeapon()
	return IsValid(wep) and M.IsPickaxe and M.IsPickaxe(wep:GetClass())
end

local function peach(a) return MRP.Alpha(MRP.Brand.Peach, a) end

 
 
 

local function aimedRock(me)
	local tr = me:GetEyeTrace()
	local ent = tr.Entity
	if not IsValid(ent) then return nil end
	local c = ent:GetClass()
	if c ~= M.Classes.rock and c ~= M.Classes.filon then return nil end
	local reach = 85 * M.Num("pick_reach") + 40
	if tr.HitPos:DistToSqr(me:EyePos()) > reach * reach then return nil end
	return ent, tr.HitPos, tr.HitNormal
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Miner.CritGlint", function(depth, sky)
	if depth or sky then return end
	if not M.Bool("crit_enabled", true) then return end
	local me = LocalPlayer()
	if not IsValid(me) or not holdingPick(me) then return end

	local ent, pos, normal = aimedRock(me)
	if not ent then return end

	local spot = ent:NearestPoint(me:EyePos()) + (normal or vector_up) * 2
	local phase = M.CritPhase(ent)
	local lit = M.CritOn(ent)

	render.SetMaterial(STAR)
	if lit then
		local s = 26 + math.sin(CurTime() * 40) * 4
		render.DrawSprite(spot, s, s, peach(255))
		render.DrawSprite(spot, s * 0.4, s * 0.4, color_white)
	else
		 
		local k = math.Clamp((phase - 0.6) / 0.4, 0, 1)
		if k > 0 then render.DrawSprite(spot, 10 * k, 10 * k, peach(120 * k)) end
	end
end)





local SK_CRIT = "mrp_miner.crit"
local critLit = false

local function stickerRing(cx, cy, r, col, lit)
	local St = MRP.Sticker
	local th = MRP.SH(2)
	MRP.Draw.Arc(cx, cy, r + th / 2, th, 0, 360, col)

	local p = St.Push(cx, cy, 1 + 0.7 * St.Bounce(St.Since(SK_CRIT), 0.3))
	St.Circle(cx, cy, MRP.SH(3), lit and MRP.Color.Primary or MRP.Color.OverlayBg)
	St.Pop(p)
end

hook.Add("HUDPaint", "MRP_Miner.CritRing", function()
	if not M.Bool("crit_enabled", true) then return end
	local me = LocalPlayer()
	if not IsValid(me) or not holdingPick(me) then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ent = aimedRock(me)
	if not ent then return end

	local cx, cy = ScrW() / 2, ScrH() / 2 + MRP.SH(40)
	local lit = M.CritOn(ent)
	local phase = M.CritPhase(ent)
	 
	local open = lit and 0 or (1 - phase)
	local r = MRP.SH(7) + MRP.SH(16) * open
	local col = lit and MRP.Color.Primary or MRP.Alpha(MRP.Color.OverlayText, 150)

	if MRP.Sticker and MRP.Draw.Screen then
		if lit and not critLit then MRP.Sticker.Mark(SK_CRIT) end
		critLit = lit
		MRP.Draw.Screen(stickerRing, cx, cy, r, col, lit)
		return
	end

	surface.SetDrawColor(col)
	local seg = 28
	for i = 0, seg - 1 do
		local a1, a2 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
		surface.DrawLine(cx + math.cos(a1) * r, cy + math.sin(a1) * r, cx + math.cos(a2) * r, cy + math.sin(a2) * r)
	end
	MRP.Draw.RoundedBox(cx - MRP.SH(3), cy - MRP.SH(3), MRP.SH(6), MRP.SH(6), MRP.SH(3), lit and MRP.Color.Primary or MRP.Alpha(MRP.Color.OverlayText, 90))
end)

 
 
 

local seenCrit = setmetatable({}, { __mode = "k" })

local function checkCrit(p, me, f)
	local at = p:GetNW2Float("mrpMinerCritAt", 0)
	if at > 0 and seenCrit[p] ~= at then
		local fresh = seenCrit[p] ~= nil and CurTime() - at < 1
		seenCrit[p] = at
		if fresh and f then
			local pos = p:GetNW2Vector("mrpMinerCritPos", p:GetPos())
			if pos:DistToSqr(me:GetPos()) < 1200 * 1200 and f.Burst then f.Burst(pos, "etincelles", { n = 12 }) end
			if p == me then
				if f.FloatText then f.FloatText(pos, "Critique !", { ton = "rare" }) end
				if f.Shake then f.Shake(0.25, 0.2) end
			end
		end
	end
end






local nextOthers = 0

hook.Add("Think", "MRP_Miner.Juice", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local f = fx()

	checkCrit(me, me, f)

	local now = RealTime()
	if now < nextOthers then return end
	nextOthers = now + 0.1

	for _, p in player.Iterator() do
		if p ~= me then checkCrit(p, me, f) end
	end
end)

 
hook.Add("OnEntityCreated", "MRP_Miner.IngotFresh", function(ent)
	timer.Simple(0, function()
		if not IsValid(ent) or ent:GetClass() ~= M.Classes.ingot then return end
		local t = ent:GetNW2Float("mrpMinerFresh", 0)
		if t <= 0 or CurTime() - t > 2 then return end
		local f = fx()
		if not f then return end
		local pos = ent:WorldSpaceCenter()
		if pos:DistToSqr(LocalPlayer():GetPos()) > 1200 * 1200 then return end
		if f.Burst then f.Burst(pos, "etincelles", { n = 10 }) end
		 
		 
		local index = ent.GetOre and ent:GetOre() or (M.IngotOreOfModel and M.IngotOreOfModel(ent:GetModel()))
		local ore = index and M.Ores[index]
		if f.FloatText and ore then f.FloatText(pos + Vector(0, 0, 10), "+1 lingot de " .. string.lower(ore.name), {}) end
	end)
end)

 
 
 

function M.FilonGlint(f)
	local me = LocalPlayer()
	if not IsValid(me) or f:GetPos():DistToSqr(me:GetPos()) > 1500 * 1500 then return end

	local ore = f:GetOre()
	local rare = ore >= 4
	local t = CurTime() * (rare and 1.6 or 1.1) + f:EntIndex() * 1.7
	local mins, maxs = f:OBBMins(), f:OBBMaxs()

	render.SetMaterial(GLINT)
	 
	for i = 0, 1 do
		local cycle = math.floor(t + i * 0.5)
		local frac = (t + i * 0.5) % 1
		local k = math.max(0, math.sin(frac * math.pi)) ^ 3
		if k > 0.02 then
			local seed = cycle * 7.13 + f:EntIndex() * 3.1 + i
			local p = Vector(
				Lerp(0.5 + 0.4 * math.sin(seed), mins.x, maxs.x),
				Lerp(0.5 + 0.4 * math.cos(seed * 1.3), mins.y, maxs.y),
				Lerp(0.75 + 0.2 * math.sin(seed * 0.7), mins.z, maxs.z))
			local s = (rare and 16 or 11) * k
			local wp = f:LocalToWorld(p)
			render.DrawSprite(wp, s, s, peach(255 * k))
			render.DrawSprite(wp, s * 0.35, s * 0.35, Color(255, 255, 255, 255 * k))
		end
	end
end

