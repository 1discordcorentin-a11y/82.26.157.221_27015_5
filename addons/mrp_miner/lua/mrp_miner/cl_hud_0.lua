-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_hud.lua










local M = MRP_Miner

 
 
local SK_AIM = "mrp_miner.aim"
local aimOn = false

local function stickerAim(x, y, on)
	local St = MRP.Sticker
	local p = St.Push(x, y, 1 + 0.6 * St.Bounce(St.Since(SK_AIM), 0.25))
	St.Circle(x, y, MRP.S(3), on and MRP.Color.Primary or MRP.Color.OverlayBg)
	St.Pop(p)
end

hook.Add("HUDPaint", "MRP_Miner.Aim", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or not M.HoldingPickaxe(me) then return end
	if M.EditorActive and M.EditorActive() then return end

	local tr = me:GetEyeTrace()
	local ent = tr.Entity
	local reach = 75 * M.Num("pick_reach")
	local on = IsValid(ent) and (ent:GetClass() == M.Classes.rock or ent:GetClass() == M.Classes.filon)
		and tr.HitPos:DistToSqr(me:EyePos()) <= reach * reach

	local x, y = ScrW() / 2, ScrH() / 2

	 
	local St = MRP.Sticker
	if St and MRP.Draw.Screen then
		if on and not aimOn then St.Mark(SK_AIM) end
		aimOn = on
		MRP.Draw.Screen(stickerAim, x, y, on)
		return
	end

	MRP.Draw.Circle(x, y, MRP.S(4.5), MRP.Color.OverlayBg)
	MRP.Draw.Circle(x, y, MRP.S(2.6), on and MRP.Color.Primary or MRP.Color.OverlayText)
end)

local state = {}

local function fade(c, a) return Color(c.r, c.g, c.b, (c.a or 255) * a) end

 
 
local function arc(cx, cy, r, th, a0, a1, col)
	local span = math.abs(a1 - a0)
	if span < 0.5 then return end
	local seg = math.max(3, math.ceil(span / 360 * math.Clamp(r * 0.8, 16, 64)))
	MRP.Draw.ArcRaw(cx, cy, r + 0.5, th + 1, a0, a1, col, 0.35, seg)
	MRP.Draw.ArcRaw(cx, cy, r, th, a0, a1, col, 1, seg)
end

 
local function cap(cx, cy, radius, ang, thick, col)
	local a = math.rad(ang)
	local mid = radius - thick / 2
	MRP.Draw.Circle(cx + math.cos(a) * mid, cy + math.sin(a) * mid, thick / 2, col)
end







local SK_BAG, SK_LEVEL, SK_CAD = "mrp_miner.bag", "mrp_miner.level", "mrp_miner.cadence"
local stk = { total = -1, cap = -1, level = -1, cadence = -1 }

 
 
 
 
 
local BAG_HAUT, BAG_BAS = 28, 12

local function bagCenterY(d, alpha)
	local h = d + MRP.SH(BAG_HAUT) + MRP.SH(BAG_BAS)
	local y = MRP.World and MRP.World.UnderReticle and MRP.World.UnderReticle("mrp_miner.bag", h, 100)
		or (ScrH() - MRP.SH(28) - h)

	return y + MRP.SH(BAG_HAUT) + d / 2 + MRP.SH(14) * (1 - MRP.Ease.OutCubic(alpha))
end

local function stickerBag(me, alpha, level, total, cap_, cadence, cadMax, shown)
	local mul = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(mul * alpha)
	local St = MRP.Sticker
	local C = MRP.Color
	local SH = MRP.SH

	if total ~= stk.total or cap_ ~= stk.cap then
		if stk.total >= 0 and total > stk.total then St.Mark(SK_BAG) end
		stk.total, stk.cap, stk.bagText = total, cap_, ("%d/%d"):format(total, cap_)
	end
	if level ~= stk.level then
		if stk.level >= 0 then St.Mark(SK_LEVEL) end
		stk.level, stk.levelText = level, ("NIV. %d"):format(level)
	end
	if cadence ~= stk.cadence then
		if stk.cadence >= 0 and cadence > stk.cadence then St.Mark(SK_CAD) end
		stk.cadence, stk.cadText = cadence, ("cadence ×%d"):format(cadence)
	end

	local d = SH(84)
	local thick = SH(6)
	local radius = d / 2 - SH(6)
	local cx = ScrW() / 2
	local cy = bagCenterY(d, alpha)

	St.Circle(cx, cy, d / 2, C.OverlayBg)
	arc(cx, cy, radius, thick, 0, 360, C.OverlayTrack)
	if shown > 0.003 then
		local a0, a1 = -90, -90 + 360 * shown
		local col = C.Primary
		arc(cx, cy, radius, thick, a0, a1, col)
		if shown < 0.997 then cap(cx, cy, radius, a0, thick, col) cap(cx, cy, radius, a1, thick, col) end
	end

	 
	local full = total >= cap_
	local tone = full and C.Warning or C.OverlayText
	local is = SH(16)
	local p = St.Push(cx, cy, 1 + 0.3 * St.Bounce(St.Since(SK_BAG), 0.3))
	MRP.Icon("bag", cx - is / 2, cy - SH(22), is, tone)
	St.Text(stk.bagText, MRP.Font.HudValue, cx, cy + SH(5), tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	St.Pop(p)

	 
	local lw = MRP.TextSize(stk.levelText, MRP.Font.HudMicro)
	local pw, ph = lw + SH(14), SH(18)
	local px, py = cx - pw / 2, cy + d / 2 - ph * 0.6
	local lp = St.Push(cx, py + ph / 2, 1 + 0.4 * St.Bounce(St.Since(SK_LEVEL), 0.45))
	St.Pill(px, py, pw, ph, C.Paper)
	MRP.Draw.Text(stk.levelText, MRP.Font.HudMicro, cx, py + ph / 2, St.InkOn(C.Paper), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	St.Pop(lp)

	 
	if cadMax > 0 then
		local span, gap = 70, 4
		local seg = (span - gap * (cadMax - 1)) / cadMax
		local r2 = d / 2 + SH(8)
		for k = 1, cadMax do
			local a0 = -90 - span / 2 + (k - 1) * (seg + gap)
			arc(cx, cy, r2, SH(3), a0, a0 + seg, k <= cadence and C.Accent or C.OverlayTrack)
		end
		if cadence > 0 then
			local ty = cy - d / 2 - SH(20)
			local cp = St.Push(cx, ty, 1 + 0.3 * St.Bounce(St.Since(SK_CAD), 0.3))
			St.Text(stk.cadText, MRP.Font.HudMicro, cx, ty, C.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			St.Pop(cp)
		end
	end
	surface.SetAlphaMultiplier(mul)
end

hook.Add("HUDPaint", "MRP_Miner.Bag", function()
	local me = LocalPlayer()
	local show = IsValid(me) and me:Alive() and M.HoldingPickaxe(me) and not (M.EditorActive and M.EditorActive())
	local alpha = MRP.Motion(state, "show", show and 1 or 0, MRP.Speed.Base)
	if alpha < 0.01 then return end

	local C = MRP.Color
	local level = M.MyLevel()
	local total, cap_ = M.BagTotal(), M.BagCap(me)
	local cadence, cadMax = me:GetNW2Int("mrpMinerCadence", 0), M.Int("cadence_max")

	local frac = 1
	if level < M.Int("max_level") then
		local a, b = M.XPForLevel(level), M.XPForLevel(level + 1)
		frac = math.Clamp((M.Bag.xp - a) / math.max(b - a, 1), 0, 1)
	end
	local shown = MRP.Motion(state, "xp", frac, MRP.Speed.Base)

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerBag, me, alpha, level, total, cap_, cadence, cadMax, shown)
		return
	end

	 
	local d = MRP.SH(84)
	local thick = MRP.SH(5)
	local radius = d / 2 - MRP.SH(5)
	local cx = ScrW() / 2
	local cy = bagCenterY(d, alpha)

	MRP.Draw.Circle(cx, cy, d / 2, fade(C.OverlayBg, alpha))
	arc(cx, cy, radius, thick, 0, 360, fade(C.OverlayTrack, alpha))
	if shown > 0.003 then
		local a0, a1 = -90, -90 + 360 * shown
		local col = fade(C.Primary, alpha)
		arc(cx, cy, radius, thick, a0, a1, col)
		if shown < 0.997 then cap(cx, cy, radius, a0, thick, col) cap(cx, cy, radius, a1, thick, col) end
	end

	 
	local full = total >= cap_
	local is = MRP.SH(16)
	MRP.Icon("bag", cx - is / 2, cy - MRP.SH(22), is, fade(full and C.Warning or C.OverlayText, alpha))
	MRP.Draw.Text(("%d/%d"):format(total, cap_), MRP.Font.HudValue, cx, cy + MRP.SH(5), fade(full and C.Warning or C.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	local label = ("NIV. %d"):format(level)
	local lw = MRP.TextSize(label, MRP.Font.HudMicro)
	local pw, ph = lw + MRP.SH(14), MRP.SH(18)
	local px, py = cx - pw / 2, cy + d / 2 - ph * 0.6
	MRP.Draw.RoundedBox(px - MRP.SH(2), py - MRP.SH(2), pw + MRP.SH(4), ph + MRP.SH(4), (ph + MRP.SH(4)) / 2, fade(C.OverlayBg, alpha))
	MRP.Draw.RoundedBox(px, py, pw, ph, ph / 2, fade(C.Paper, alpha))
	MRP.Draw.Text(label, MRP.Font.HudMicro, cx, py + ph / 2, fade(C.Ink or C.TextOnBrand, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	if cadMax > 0 then
		local span, gap = 70, 4
		local seg = (span - gap * (cadMax - 1)) / cadMax
		local r2 = d / 2 + MRP.SH(7)
		for k = 1, cadMax do
			local a0 = -90 - span / 2 + (k - 1) * (seg + gap)
			arc(cx, cy, r2, MRP.SH(3), a0, a0 + seg, fade(k <= cadence and C.Accent or C.OverlayTrack, alpha))
		end
		if cadence > 0 then
			MRP.Draw.Text(("cadence ×%d"):format(cadence), MRP.Font.HudMicro, cx, cy - d / 2 - MRP.SH(18), fade(C.Accent, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end)

 
 
 
 

local gain = { n = 0, t = 0, up = nil }
local SK_XP = "mrp_miner.xp"
local GAIN_LIFE = 3

hook.Add("MRP_Miner.XPGained", "MRP_Miner.XPToast", function(delta, before, after)
	if CurTime() - gain.t > GAIN_LIFE then gain.n = 0 gain.up = nil end
	gain.n = gain.n + delta
	gain.t = CurTime()
	local lb, la = M.LevelFromXP(before), M.LevelFromXP(after)
	if la > lb then gain.up = la end
	if MRP.Sticker then MRP.Sticker.Mark(SK_XP) end
end)

local function stickerToast(big, small, a)
	local mul = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(mul * a)
	local St = MRP.Sticker
	local C = MRP.Color
	local SH = MRP.SH

	local tone = gain.up and C.Primary or C.Success
	local id = SH(30)
	local gap = SH(10)
	local tw = math.max(MRP.TextSize(big, MRP.Font.HudTitle), MRP.TextSize(small, MRP.Font.HudText))
	local x = ScrW() / 2 - (id + gap + tw) / 2
	local y = SH(28) + SH(8) * (1 - a)
	local cy = y + SH(22)
	local age = St.Since(SK_XP)

	local p = St.Push(x + id / 2, cy, 1 + 0.35 * St.Bounce(age, 0.35), age < 0.4 and 12 * math.sin(age * 30) * (1 - age / 0.4) or 0)
	St.Icon("star", x + id / 2, cy, id, tone)
	St.Pop(p)

	local tx = x + id + gap
	St.Text(big, MRP.Font.HudTitle, tx, cy - SH(2), gain.up and C.Primary or C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	St.Text(small, MRP.Font.HudText, tx, cy, C.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	surface.SetAlphaMultiplier(mul)
end

hook.Add("HUDPaint", "MRP_Miner.XPToast", function()
	local age = CurTime() - gain.t
	if gain.n <= 0 or age > GAIN_LIFE then return end

	local C = MRP.Color
	local a = math.Clamp(math.min(age / 0.15, (GAIN_LIFE - age) / 0.5), 0, 1)
	local level = M.MyLevel()

	local big = gain.up and ("Mineur niveau %d !"):format(gain.up) or ("+%d XP de mineur"):format(gain.n)
	local small
	if level >= M.Int("max_level") then
		small = "niveau maximum"
	else
		local left = math.max(0, M.XPForLevel(level + 1) - M.Bag.xp)
		small = ("+%d XP, encore %d XP avant le niveau %d"):format(gain.n, left, level + 1)
		if gain.up and M.Bool("talents", true) then small = small .. ", nouveaux points de talent" end
	end

	 
	 
	local St = MRP.Sticker
	if St and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerToast, big, small, a)
		return
	end

	local bw = math.max(MRP.TextSize(big, MRP.Font.HudTitle), MRP.TextSize(small, MRP.Font.HudText)) + MRP.SH(36)
	local bh = MRP.SH(50)
	local x, y = ScrW() / 2 - bw / 2, MRP.SH(28) + MRP.SH(8) * (1 - a)

	MRP.Draw.RoundedBox(x, y, bw, bh, MRP.SH(MRP.Radius.LG), fade(C.OverlayBg, a))
	MRP.Draw.Outline(x, y, bw, bh, MRP.SH(MRP.Radius.LG), 1, fade(gain.up and C.Primary or C.OverlayBorder, a))
	MRP.Draw.Text(big, MRP.Font.HudTitle, ScrW() / 2, y + bh * 0.34, fade(gain.up and C.Primary or C.OverlayText, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(small, MRP.Font.HudText, ScrW() / 2, y + bh * 0.7, fade(C.OverlayMuted or C.TextMuted, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

