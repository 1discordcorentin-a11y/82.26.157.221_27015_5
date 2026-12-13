-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_hud.lua
































MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end
MRP_HUD.Burst = MRP_HUD.Burst or function() end

 
 
 
local CFG    = MRP_HUD.Config
local Source = MRP_HUD.Source
local Draw   = MRP.Draw

 
 
local NO_BARS = {}

 
 
 

local M = {
	Gap      = MRP.Space.XS,    
	Avatar   = 34,
	Badge    = 16,              
	IdH      = 48,              
	IdPadL   = 7,
	IdPadR   = 16,
	ColGap   = MRP.Space.SM,    
	Licence  = 15,
	RoleH    = 18,
	RolePad  = MRP.Space.XS,

	Ring     = 50,              
	RingW    = 4,               
	RingGap  = MRP.Space.XS,
	RingIcon = 12,

	MoneyH   = 42,
	MoneyPad = MRP.Space.MD,
	Coin     = 28,              
	CoinIcon = 15,
}

 
 
 
 
 
 

local state = {
	intro      = 0,    
	wallet     = 0,    
	bank       = 0,
	levelFlash = 0,
	lastWallet = nil,
	lastBank   = nil,
	lastLevel  = nil,
	lastBar    = {},    
	ringLast   = {},    
	introAt    = nil,   
}

local avatar







MRP_HUD.Rect = MRP_HUD.Rect or { x = 0, y = 0, w = 0, h = 0, visible = false }

local function resetIntro()
	state.intro = 0
	state.lastWallet, state.lastBank, state.lastLevel = nil, nil, nil
	table.Empty(state.lastBar)
	table.Empty(state.ringLast)

	 
	for _, def in ipairs(CFG.Bars or NO_BARS) do
		MRP.MotionSet(state, def.key, 0)
	end

	MRP.MotionSet(state, "xp", 0)
	MRP.MotionSet(state, "idW", 0)
	MRP.MotionSet(state, "moneyW", 0)
end

 
 
 

local function ensureAvatar(ply)
	local id = ply:SteamID64()

	if IsValid(avatar) and avatar.mrpSteamID == id then return avatar end
	if IsValid(avatar) then avatar:Remove() end

	avatar = vgui.Create("MRPAvatar")
	avatar:SetPaintedManually(true)
	avatar:SetMouseInputEnabled(false)
	avatar:SetKeyboardInputEnabled(false)
	avatar:SetRadius(MRP.Radius.Pill)
	avatar:SetPlayer(ply, 184)
	avatar.mrpSteamID = id

	return avatar
end

hook.Add("MRP.ScreenChanged", "MRP_HUD.Rebuild", function()
	if IsValid(avatar) then avatar:Remove() end
end)

 
 
 

 
 
local fade = MRP.Fade

 
local function block(x, y, w, h, alpha)
	local r = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayBg, alpha))
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))
end

 
local function cap(cx, cy, radius, ang, thick, col)
	local a = math.rad(ang)
	local mid = radius - thick / 2

	Draw.Circle(cx + math.cos(a) * mid, cy + math.sin(a) * mid, thick / 2, col)
end

 
 
 
 
 
local function ring(cx, cy, key, iconName, tint, value, maximum, alpha)
	local d = MRP.SH(M.Ring)
	local thick = MRP.SH(M.RingW)
	local radius = d / 2 - MRP.SH(4)

	Draw.Circle(cx, cy, d / 2, fade(MRP.Color.OverlayBg, alpha))

	local shown = MRP.Motion(state, key, math.Clamp(maximum > 0 and value / maximum or 0, 0, 1), MRP.Speed.Base)

	 
	 
	if shown < 0.997 then
		Draw.Arc(cx, cy, radius, thick, -90 + 360 * math.max(shown, 0), 270, fade(MRP.Color.OverlayTrack, alpha))
	end

	if shown > 0.003 then
		local a0, a1 = -90, -90 + 360 * shown
		local startCol, endCol

		if tint then
			Draw.Arc(cx, cy, radius, thick, a0, a1, fade(tint, alpha))
			startCol, endCol = fade(tint, alpha), fade(tint, alpha)
		else
			surface.SetAlphaMultiplier(alpha)
			Draw.GradientArc(cx, cy, radius, thick, a0, a1, MRP.Grad.Health)
			surface.SetAlphaMultiplier(1)

			local g = MRP.Grad.Health
			startCol, endCol = fade(g[1].col, alpha), fade(MRP.GradColor(g, 1), alpha)
		end

		 
		if shown < 0.997 then
			cap(cx, cy, radius, a0, thick, startCol)
			cap(cx, cy, radius, a1, thick, endCol)
		end
	end

	local is = MRP.SH(M.RingIcon)
	local _, vh = MRP.TextSize("0", MRP.Font.HudMicro)
	local top = cy - (is + vh) / 2

	MRP.Icon(iconName, cx - is / 2, top, is, fade(tint or MRP.Color.OverlayText, alpha))

	MRP_HUD.TextScaled(tostring(math.Round(value)), MRP.Font.HudMicro, cx, top + is,
		fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP,
		MRP_HUD.Kick(state, "bar." .. key))

	 
	MRP_HUD.DrawFloat("bar." .. key, cx, cy - d / 2 - MRP.SH(2), MRP.Font.HudStrong,
		MRP_HUD.DeltaNumber, TEXT_ALIGN_CENTER, alpha)
end

 
 
 
local function levelBadge(cx, cy, level, xpFrac, alpha)
	local r = MRP.SH(M.Badge) / 2

	 
	local since = CurTime() - state.levelFlash
	local pop = since < MRP.Duration.Slow
		and MRP.Ease.OutElastic(since / MRP.Duration.Slow) or 1

	local label = tostring(level)
	local lw = MRP.TextWidth(label, MRP.Font.HudMicro)
	r = math.max(r, lw / 2 + MRP.SH(3)) * (0.8 + 0.2 * pop)

	 
	MRP_HUD.Burst(cx, cy, since, 0.55, (r + MRP.SH(4)) * 1.6, MRP.Brand.Peach, 8)

	Draw.Circle(cx, cy, r + MRP.SH(3), fade(MRP.Color.OverlayBg, alpha))
	Draw.Circle(cx, cy, r, fade(MRP.Color.OverlayText, alpha))

	Draw.Text(label, MRP.Font.HudMicro, cx, cy,
		fade(MRP.Color.OverlayInk, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if not xpFrac then return end

	local shown = MRP.Motion(state, "xp", xpFrac, MRP.Speed.Slow)
	local ring = MRP.SH(MRP.Stroke.Thin)

	if shown > 0.001 then
		Draw.Arc(cx, cy, r + ring * 2 + MRP.SH(1), ring, -90, -90 + 360 * shown,
			fade(MRP.Brand.Peach, alpha))
	end
end

 
 
 






local barBuf = {}
local barCount = 0

 
 
 
 
local function collectBars(ply)
	barCount = 0

	for _, def in ipairs(CFG.Bars or NO_BARS) do
		local source = Source[def.source]

		if source then
			local value, maximum = source(ply, def)

			if value then
				barCount = barCount + 1

				local slot = barBuf[barCount] or {}
				barBuf[barCount] = slot

				slot.def = def
				slot.value = value
				slot.maximum = maximum or 100

				





				local seen = state.lastBar[def.key]

				if seen and value ~= seen and not def.quiet then
					MRP_HUD.Push("bar." .. def.key, value - seen)
					MRP_HUD.Bump(state, "bar." .. def.key)
				end

				state.lastBar[def.key] = value
			end
		end
	end

	return barCount
end

 
 
 
 
local function tintOf(def)
	if def.grad == "Health" then return nil end

	return MRP.Color[def.grad] or MRP.Color.OverlayText
end

 
local function identityWidth(name, job, roleLabel, licence)
	local nameW = MRP.TextWidth(name, MRP.Font.HudTitle)
		+ (roleLabel and (MRP.TextWidth(roleLabel, MRP.Font.HudMicro) + MRP.SH(M.RolePad) * 2 + MRP.SH(MRP.Space.XS)) or 0)
	local jobW = MRP.TextWidth(job, MRP.Font.HudText)
		+ (licence and (MRP.SH(M.Licence) + MRP.SH(MRP.Space.XS)) or 0)

	return MRP.SH(M.IdPadL) + MRP.SH(M.Avatar) + MRP.SH(M.ColGap)
		+ math.min(math.max(nameW, jobW), ScrW() * 0.3) + MRP.SH(M.IdPadR)
end







local function identityBlock()
	return CFG.IdentityBlock
end

local function idText(str, font, x, y, col, onBlock)
	if onBlock then return Draw.Text(str, font, x, y, col) end

	return Draw.TextShadow(str, font, x, y, col, nil, nil, MRP.SH(1))
end

local function paintIdentity(ply, x, y, w, alpha, name, job, roleLabel, roleColor, licence, level, xp)
	local h = MRP.SH(M.IdH)
	local onBlock = identityBlock()

	if onBlock then block(x, y, w, h, alpha) end

	local avS = MRP.SH(M.Avatar)
	local ax, ay = x + (onBlock and MRP.SH(M.IdPadL) or 0), y + (h - avS) / 2

	local av = ensureAvatar(ply)

	av:SetPos(ax, ay)
	av:SetSize(avS, avS)
	av:SetAlpha(255 * alpha)
	av:PaintManual()

	if level and MRP_HUD.Opt("show_level", true) then
		levelBadge(ax + avS - MRP.SH(3), ay + avS - MRP.SH(3), level, xp, alpha)
	end

	local tx = ax + avS + MRP.SH(M.ColGap)
	local room = x + w - MRP.SH(M.IdPadR) - tx

	local nameH = select(2, MRP.TextSize(name, MRP.Font.HudTitle))
	local jobH = select(2, MRP.TextSize(job, MRP.Font.HudText))
	local ty = y + (h - nameH - jobH) / 2

	local roleW = roleLabel and (MRP.TextWidth(roleLabel, MRP.Font.HudMicro) + MRP.SH(M.RolePad) * 2) or 0
	local shownName = MRP.Truncate(name, MRP.Font.HudTitle, room - (roleLabel and roleW + MRP.SH(MRP.Space.XS) or 0))

	idText(shownName, MRP.Font.HudTitle, tx, ty, fade(MRP.Color.OverlayText, alpha), onBlock)

	if roleLabel then
		 
		 
		local rh = MRP.SH(M.RoleH)
		local rx = tx + MRP.TextWidth(shownName, MRP.Font.HudTitle) + MRP.SH(MRP.Space.XS)
		local ry = ty + (nameH - rh) / 2

		Draw.RoundedBox(rx, ry, roleW, rh, MRP.SH(MRP.Radius.XS), fade(MRP.Alpha(roleColor, 52), alpha))
		Draw.Text(roleLabel, MRP.Font.HudMicro, rx + roleW / 2, ry + rh / 2,
			fade(roleColor, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local licenceW = licence and (MRP.SH(M.Licence) + MRP.SH(MRP.Space.XS)) or 0
	local jobText = MRP.Truncate(job, MRP.Font.HudText, room - licenceW)
	local jy = ty + nameH

	idText(jobText, MRP.Font.HudText, tx, jy, fade(MRP.Mix(MRP.Color.OverlaySoft, MRP.JobColor(ply), 0.45), alpha), onBlock)

	 
	if licence then
		local ls = MRP.SH(M.Licence)

		MRP.Icon("license", tx + MRP.TextWidth(jobText, MRP.Font.HudText) + MRP.SH(MRP.Space.XS),
			jy + (jobH - ls) / 2, ls, fade(MRP.Brand.Peach, alpha))
	end

	return h
end

 
local function moneyWidth(wallet, bank)
	local w = MRP.SH(M.MoneyPad) / 2 + MRP.SH(M.Coin) + MRP.SH(MRP.Space.SM)
		+ MRP.TextWidth(MRP.Money(math.Round(wallet)), MRP.Font.HudValue)

	if bank then
		w = w + MRP.SH(MRP.Space.MD) * 2 + MRP.SH(1)
			+ MRP.TextWidth("Banque ", MRP.Font.HudText)
			+ MRP.TextWidth(MRP.Money(math.Round(bank)), MRP.Font.HudStrong)
	end

	return w + MRP.SH(M.MoneyPad)
end

local function paintMoney(x, y, w, alpha, bank)
	local h = MRP.SH(M.MoneyH)

	block(x, y, w, h, alpha)

	local cs = MRP.SH(M.Coin)
	local cx = x + MRP.SH(M.MoneyPad) / 2
	local mid = y + h / 2

	 
	 
	local age, kind = MRP_HUD.Since("wallet")
	local b = MRP_HUD.Bounce(age, 0.5)
	local coin = MRP_HUD.PushAt(cx + cs / 2, mid,
		kind == "gain" and 1 + 0.35 * b or 1,
		kind == "gain" and 18 * math.sin(age * 20) * b or 0,
		kind == "loss" and math.sin(age * 70) * MRP.SH(3) * MRP_HUD.Bounce(age, 0.35) or 0, 0)

	Draw.Circle(cx + cs / 2, mid, cs / 2, fade(MRP.Alpha(MRP.Color.Money, 46), alpha))

	local is = MRP.SH(M.CoinIcon)
	MRP.Icon("wallet", cx + (cs - is) / 2, mid - is / 2, is, fade(MRP.Color.Money, alpha))

	MRP_HUD.PopAt(coin)

	if kind == "gain" then MRP_HUD.Burst(cx + cs / 2, mid, age, 0.5, cs * 0.8, MRP.Color.Money, 7) end

	local tx = cx + cs + MRP.SH(MRP.Space.SM)

	MRP_HUD.TextScaled(MRP.Money(math.Round(state.wallet)), MRP.Font.HudValue, tx, mid,
		fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
		MRP_HUD.Kick(state, "wallet"))

	 
	MRP_HUD.DrawFloat("wallet", tx, y - MRP.SH(MRP.Space.XXS), MRP.Font.HudStrong,
		MRP_HUD.DeltaMoney, TEXT_ALIGN_LEFT, alpha)

	if not bank then return h end

	local dx = tx + MRP.TextWidth(MRP.Money(math.Round(state.wallet)), MRP.Font.HudValue) + MRP.SH(MRP.Space.MD)

	Draw.Box(dx, mid - MRP.SH(11), MRP.SH(1), MRP.SH(22), fade(MRP.Color.OverlayBorder, alpha))

	local bx = dx + MRP.SH(1) + MRP.SH(MRP.Space.MD)

	Draw.Text("Banque ", MRP.Font.HudText, bx, mid, fade(MRP.Color.OverlayMuted, alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local vx = bx + MRP.TextWidth("Banque ", MRP.Font.HudText)

	MRP_HUD.TextScaled(MRP.Money(math.Round(state.bank)), MRP.Font.HudStrong, vx, mid,
		fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
		MRP_HUD.Kick(state, "bank"))

	MRP_HUD.DrawFloat("bank", vx, y - MRP.SH(MRP.Space.XXS), MRP.Font.HudStrong,
		MRP_HUD.DeltaMoney, TEXT_ALIGN_LEFT, alpha)

	return h
end

 
local function introScale(i)
	local at = state.introAt
	if not at or not MRP.Vif then return 1 end

	local u = (RealTime() - at - i * 0.07) / 0.34
	if u >= 1 then return 1 end
	if u <= 0 then return 0.6 end

	return 0.6 + 0.4 * MRP.Vif.Ease.pop(u)
end

local function paintBlock(ply)
	local alpha = state.intro

	 
	local name  = Source.Name(ply)
	local job   = Source.Job(ply)
	local level = Source.Level(ply)
	local xp    = Source.XPFraction(ply)

	local wallet = Source.Wallet(ply)
	local bank   = Source.Bank(ply)

	local rows = MRP_HUD.Opt("show_vitals", true) and collectBars(ply) or 0
	local money = MRP_HUD.Opt("show_money", true)

	 
	 
	if state.lastWallet and wallet ~= state.lastWallet then
		MRP_HUD.Push("wallet", wallet - state.lastWallet)
		MRP_HUD.Bump(state, "wallet")
		MRP_HUD.Mark("wallet", wallet > state.lastWallet and "gain" or "loss")
	end

	if state.lastBank and bank and bank ~= state.lastBank then
		MRP_HUD.Push("bank", bank - state.lastBank)
		MRP_HUD.Bump(state, "bank")
	end

	if state.lastLevel and level and level > state.lastLevel then
		state.levelFlash = CurTime()
	end

	state.lastWallet, state.lastBank, state.lastLevel = wallet, bank, level

	 
	 
	state.wallet = MRP.Approach(state.wallet, wallet, MRP.Speed.Fast)
	if bank then state.bank = MRP.Approach(state.bank, bank, MRP.Speed.Fast) end

	local licence = CFG.ShowGunLicense and MRP_HUD.Opt("show_license", true)
		and Source.GunLicense(ply)
	local roleLabel, roleColor = Source.Role(ply)

	 
	local gap = MRP.SH(M.Gap)
	local idW = MRP.Motion(state, "idW", identityWidth(name, job, roleLabel, licence), MRP.Speed.Fast)
	local moneyW = money and MRP.Motion(state, "moneyW", moneyWidth(state.wallet, bank and state.bank or nil), MRP.Speed.Fast) or 0

	local ringD = MRP.SH(M.Ring)
	local ringsW = rows > 0 and (rows * ringD + (rows - 1) * MRP.SH(M.RingGap)) or 0

	local idH = MRP.SH(M.IdH)
	local moneyH = money and MRP.SH(M.MoneyH) or 0
	local stackH = idH + (rows > 0 and gap + ringD or 0) + (money and gap + moneyH or 0)

	local x = MRP.SH(CFG.MarginX)
	local y = ScrH() - MRP.SH(CFG.MarginY) - stackH

	 
	y = y + MRP.SH(20) * (1 - MRP.Ease.OutCubic(alpha))

	local rect = MRP_HUD.Rect
	rect.x, rect.y, rect.w, rect.h = x, y, math.max(idW, ringsW, moneyW), stackH
	rect.visible = alpha > 0.01

	 
	 
	 
	local idPush = MRP_HUD.PushAt(x, y + idH / 2, introScale(0))
	local cy = y + paintIdentity(ply, x, y, idW, alpha, name, job, roleLabel, roleColor, licence, level, xp) + gap
	MRP_HUD.PopAt(idPush)

	 
	if rows > 0 then
		local rowsPush = MRP_HUD.PushAt(x, cy + ringD / 2, introScale(1))

		for i = 1, rows do
			local slot = barBuf[i]
			local def = slot.def
			local tint = tintOf(def)
			local ringAlpha = alpha

			 
			 
			 
			local threshold = def.critical == true
				and MRP_HUD.Opt("critical_health", 25) / 100 or def.critical

			local critical = threshold and slot.maximum > 0 and slot.value / slot.maximum <= threshold

			if critical then
				tint = MRP.Color.Danger
				ringAlpha = alpha * (0.72 + 0.28 * math.abs(math.sin(CurTime() * 3.4)))
			end

			local rx, ry = x + (i - 1) * (ringD + MRP.SH(M.RingGap)) + ringD / 2, cy + ringD / 2

			 
			 
			 
			local evKey = def.vifKey

			if not evKey then
				evKey = "ring." .. def.key
				def.vifKey = evKey
			end

			local last = state.ringLast[def.key]

			if last and slot.value < last - 0.5 then
				MRP_HUD.Mark(evKey, "hit")
			elseif last and slot.value > last + 0.5 then
				MRP_HUD.Mark(evKey, "heal")
			end

			state.ringLast[def.key] = slot.value

			local age, kind = MRP_HUD.Since(evKey)
			local scale, dx = 1, 0

			if kind == "hit" then
				dx = math.sin(age * 70) * MRP.SH(4) * MRP_HUD.Bounce(age, 0.35)
			elseif kind == "heal" then
				scale = 1 + 0.14 * MRP_HUD.Bounce(age, 0.45)
			end

			if critical and MRP.Vif then
				local ph = (CurTime() * 1.25) % 1
				local beat = ph < 0.12 and math.sin(ph / 0.12 * math.pi)
					or (ph > 0.2 and ph < 0.32) and 0.6 * math.sin((ph - 0.2) / 0.12 * math.pi) or 0

				scale = scale * (1 + 0.07 * beat)
			end

			local pushed = MRP_HUD.PushAt(rx, ry, scale, 0, dx, 0)

			ring(rx, ry, def.key, def.icon, tint, slot.value, slot.maximum, ringAlpha)

			if kind == "hit" and age < 0.25 and MRP.Vif then
				Draw.Circle(rx, ry, ringD / 2, fade(MRP.Alpha(MRP.Color.Danger, 110), alpha * (1 - age / 0.25)))
			end

			MRP_HUD.PopAt(pushed)

			 
			 
			if kind == "heal" then MRP_HUD.Burst(rx, ry, age, 0.45, ringD * 0.75, tint or MRP.Color.Success, 8) end
		end

		MRP_HUD.PopAt(rowsPush)

		cy = cy + ringD + gap
	end

	 
	if money then
		local moneyPush = MRP_HUD.PushAt(x, cy + moneyH / 2, introScale(2))
		paintMoney(x, cy, moneyW, alpha, bank)
		MRP_HUD.PopAt(moneyPush)
	end
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local SH = {
	Avatar  = 56, Border = 0.8, PillBorder = 0.6, XP = 3,
	TextGap = 12,
	JobH    = 22, JobPad = 10, JobTilt = -2.5,
	RoleH   = 18, RolePad = 7,
	Row     = 9,
	Icon    = 28, IconGlyph = 15,
	PillW   = 108, PillH = 18, PillGap = 16,
	 
	 
	Cols    = 2, LineGap = 8,
	Coin    = 34, CoinGlyph = 18,
	Level   = 11, LevelFont = 15,
}

local function S(n) return MRP.SH(n) end

local paper = function(a) return fade(MRP.Brand.Paper, a) end

 
 
local edge = function(a) return fade(MRP.Brand.Paper, a * 0.85) end







 
local function stickerCircle(cx, cy, r, fill, alpha)
	local b = S(SH.Border)

	Draw.Circle(cx, cy, r, fade(fill, alpha))
	Draw.Arc(cx, cy, r + b, b, 0, 360, edge(alpha))
end

 
local function stickerPill(x, y, w, h, fill, alpha)
	local b = S(SH.PillBorder)

	Draw.RoundedBox(x, y, w, h, h / 2, fade(fill, alpha))
	Draw.Outline(x - b, y - b, w + b * 2, h + b * 2, h / 2 + b, b, edge(alpha))

	return h / 2
end

 
local function inkOn(col)
	return (0.299 * col.r + 0.587 * col.g + 0.114 * col.b) > 140 and MRP.Brand.Ink or MRP.Brand.Paper
end

 
 
local function shadowText(str, font, x, y, col, ax, ay)
	return Draw.TextShadow(str, font, math.Round(x), math.Round(y), col, ax, ay, S(1))
end

 
local function shadowScaled(str, font, x, y, col, ax, ay, scale)
	local p = MRP_HUD.PushAt(x, y, scale or 1)
	shadowText(str, font, x, y, col, ax, ay)
	MRP_HUD.PopAt(p)
end

 
 
local levelFont

local function levelFontName()
	if not levelFont then
		levelFont = MRP.FontCustom and MRP.FontCustom(SH.LevelFont * MRP.HudScale, "extrabold") or MRP.Font.HudTitle
	end

	return levelFont
end

state.ghost = state.ghost or {}
state.barVis = state.barVis or {}

local function paintSheet(ply)
	local alpha = state.intro

	 
	local name  = Source.Name(ply)
	local job   = Source.Job(ply)
	local level = Source.Level(ply)
	local xp    = Source.XPFraction(ply)
	local wallet = Source.Wallet(ply)
	local bank   = Source.Bank(ply)
	local rows = MRP_HUD.Opt("show_vitals", true) and collectBars(ply) or 0
	local money = MRP_HUD.Opt("show_money", true)

	if state.lastWallet and wallet ~= state.lastWallet then
		MRP_HUD.Push("wallet", wallet - state.lastWallet)
		MRP_HUD.Bump(state, "wallet")
		MRP_HUD.Mark("wallet", wallet > state.lastWallet and "gain" or "loss")
	end

	if state.lastBank and bank and bank ~= state.lastBank then
		MRP_HUD.Push("bank", bank - state.lastBank)
		MRP_HUD.Bump(state, "bank")
	end

	if state.lastLevel and level and level > state.lastLevel then
		state.levelFlash = CurTime()
		MRP_HUD.Mark("level", "up")
	end

	state.lastWallet, state.lastBank, state.lastLevel = wallet, bank, level
	state.wallet = MRP.Approach(state.wallet, wallet, MRP.Speed.Fast)
	if bank then state.bank = MRP.Approach(state.bank, bank, MRP.Speed.Fast) end

	local licence = CFG.ShowGunLicense and MRP_HUD.Opt("show_license", true) and Source.GunLicense(ply)
	local roleLabel, roleColor = Source.Role(ply)

	 
	local av = S(SH.Avatar)
	local row = S(SH.Row)
	local iconD = S(SH.Icon)
	local coinD = S(SH.Coin)
	local cols = SH.Cols
	local lineGap = S(SH.LineGap)

	 
	 
	local nv = 0
	for i = 1, rows do
		local sl = barBuf[i]
		if not (sl.def.hideEmpty and sl.value <= 0) then nv = nv + 1 end
	end

	local lines = nv > 0 and math.ceil(nv / cols) or 0
	local capsH = lines > 0 and (lines * iconD + (lines - 1) * lineGap) or 0
	local stackH = av + (lines > 0 and (row + capsH) or 0) + (money and (row + coinD) or 0)

	local x = MRP.SH(CFG.MarginX) + S(SH.Border) + S(SH.XP)
	local y = ScrH() - MRP.SH(CFG.MarginY) - stackH

	y = y + MRP.SH(20) * (1 - MRP.Ease.OutCubic(alpha))

	local pillW, pillH, pillGap = S(SH.PillW), S(SH.PillH), S(SH.PillGap)
	local used = math.min(math.max(nv, 1), cols)
	local capsW = rows > 0 and (used * (iconD / 2 + pillW) + (used - 1) * pillGap + iconD / 2) or 0
	local nameW = MRP.TextWidth(name, MRP.Font.HudTitle)

	local rect = MRP_HUD.Rect
	rect.x, rect.y = x - S(SH.Border) - S(SH.XP), y - S(SH.Border) - S(SH.XP)
	rect.w, rect.h = math.max(av + S(SH.TextGap) + nameW + S(60), capsW), stackH + S(SH.Border) + S(SH.XP)
	rect.visible = alpha > 0.01

	 
	local idPush = MRP_HUD.PushAt(x, y + av / 2, introScale(0))
	local acx, acy, ar = x + av / 2, y + av / 2, av / 2

	 
	Draw.Arc(acx, acy, ar + S(SH.Border), S(SH.Border), 0, 360, edge(alpha))

	local avp = ensureAvatar(ply)
	avp:SetPos(x, y)
	avp:SetSize(av, av)
	avp:SetAlpha(255 * alpha)
	avp:PaintManual()

	if xp and MRP_HUD.Opt("show_level", true) then
		local shown = MRP.Motion(state, "xp", xp, MRP.Speed.Slow)
		if shown > 0.001 then
			Draw.Arc(acx, acy, ar + S(SH.Border) + S(SH.XP), S(SH.XP), -90, -90 + 360 * shown, fade(MRP.Brand.Peach, alpha))
		end
	end

	 
	 
	if level and MRP_HUD.Opt("show_level", true) then
		local age = MRP_HUD.Since("level")
		local bx, by = acx + ar * 0.78, acy + ar * 0.78
		local lr = S(SH.Level)
		local font = levelFontName()
		local txt = tostring(level)
		local lw = math.max(lr * 2, MRP.TextWidth(txt, font) + S(8))
		local wiggle = age < 0.6 and 14 * math.sin(age * 30) * (1 - age / 0.6) or 0
		local lp = MRP_HUD.PushAt(bx, by, 1 + 0.4 * MRP_HUD.Bounce(age, 0.5), wiggle)

		stickerPill(bx - lw / 2, by - lr, lw, lr * 2, MRP.Brand.Coral, alpha)
		Draw.Text(txt, font, math.Round(bx), math.Round(by), fade(MRP.Brand.Ink, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		MRP_HUD.PopAt(lp)
		MRP_HUD.Burst(bx, by, age, 0.55, lr * 2.6, MRP.Brand.Peach, 9)
	end

	 
	local tx = x + av + S(SH.TextGap)
	local nameH = select(2, MRP.TextSize(name, MRP.Font.HudTitle))
	local ty = y + av / 2 - (nameH + S(SH.JobH) + S(4)) / 2

	shadowText(name, MRP.Font.HudTitle, tx, ty, fade(MRP.Color.OverlayText, alpha))

	if roleLabel then
		local rw = MRP.TextWidth(roleLabel, MRP.Font.HudMicro) + S(SH.RolePad) * 2
		local rh = S(SH.RoleH)
		local rx = tx + nameW + S(8)
		local ry = ty + (nameH - rh) / 2

		stickerPill(rx, ry, rw, rh, roleColor, alpha)
		Draw.Text(roleLabel, MRP.Font.HudMicro, rx + rw / 2, ry + rh / 2, fade(inkOn(roleColor), alpha),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local jobCol = MRP.JobColor(ply)
	local jw = MRP.TextWidth(job, MRP.Font.HudStrong) + S(SH.JobPad) * 2
	local jh = S(SH.JobH)
	local jx, jy = tx, ty + nameH + S(4)
	local jp = MRP_HUD.PushAt(jx + jw / 2, jy + jh / 2, 1, SH.JobTilt)

	stickerPill(jx, jy, jw, jh, jobCol, alpha)
	Draw.Text(job, MRP.Font.HudStrong, jx + jw / 2, jy + jh / 2, fade(inkOn(jobCol), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	MRP_HUD.PopAt(jp)

	if licence then
		local lr = S(10)
		local lx, ly = jx + jw + S(8) + lr, jy + jh / 2

		stickerCircle(lx, ly, lr, MRP.Brand.Peach, alpha)
		MRP.Icon("license", lx - lr * 0.65, ly - lr * 0.65, lr * 1.3, fade(MRP.Brand.Ink, alpha))
	end

	MRP_HUD.PopAt(idPush)

	local cy = y + av + row

	 
	if rows > 0 and lines > 0 then
		local capsPush = MRP_HUD.PushAt(x, cy + iconD / 2, introScale(1))
		local place = 0    

		for i = 1, rows do
			local slot = barBuf[i]
			local def = slot.def

			




			local want = (def.hideEmpty and slot.value <= 0) and 0 or 1
			local vis = state.barVis[def.key]
			vis = vis and MRP.Approach(vis, want, MRP.Speed.Base) or want
			state.barVis[def.key] = vis

			local alpha = alpha * vis
			local tint = tintOf(def)
			local frac = slot.maximum > 0 and math.Clamp(slot.value / slot.maximum, 0, 1) or 0

			local threshold = def.critical == true and MRP_HUD.Opt("critical_health", 25) / 100 or def.critical
			local critical = threshold and frac <= threshold

			if critical then tint = MRP.Color.Danger end

			local col = tint or MRP.Brand.Coral

			




			local idx = place
			if want == 1 then place = place + 1 end

			local gx, gy = def.vifGX, def.vifGY
			if not gx then
				gx, gy = "gx." .. def.key, "gy." .. def.key
				def.vifGX, def.vifGY = gx, gy
			end

			local offX = MRP.Motion(state, gx, (idx % cols) * (iconD / 2 + pillW + pillGap), MRP.Speed.Base)
			local offY = MRP.Motion(state, gy, math.floor(idx / cols) * (iconD + lineGap), MRP.Speed.Base)

			local icx = x + offX + iconD / 2
			local icy = cy + offY + iconD / 2

			 
			local evKey = def.vifKey
			if not evKey then evKey = "ring." .. def.key def.vifKey = evKey end

			local last = state.ringLast[def.key]
			if last and slot.value < last - 0.5 then MRP_HUD.Mark(evKey, "hit")
			elseif last and slot.value > last + 0.5 then MRP_HUD.Mark(evKey, "heal") end
			state.ringLast[def.key] = slot.value

			if vis < 0.01 then continue end

			local age, kind = MRP_HUD.Since(evKey)
			local dx = kind == "hit" and math.sin(age * 70) * S(3) * MRP_HUD.Bounce(age, 0.35) or 0
			local scale = kind == "heal" and (1 + 0.1 * MRP_HUD.Bounce(age, 0.45)) or 1

			if vis < 1 then scale = scale * (0.35 + 0.65 * MRP.Ease.OutCubic(vis)) end

			if critical then
				local ph = (CurTime() * 1.25) % 1
				local beat = ph < 0.12 and math.sin(ph / 0.12 * math.pi)
					or (ph > 0.2 and ph < 0.32) and 0.6 * math.sin((ph - 0.2) / 0.12 * math.pi) or 0
				scale = scale * (1 + 0.08 * beat)
			end

			local pushed = MRP_HUD.PushAt(icx, icy, scale, 0, dx, 0)

			 
			local px, py = icx, icy - pillH / 2
			local r = stickerPill(px, py, pillW, pillH, MRP.Color.OverlayBg, alpha)

			local shown = MRP.Motion(state, def.key, frac, MRP.Speed.Base)

			 
			local ghost = state.ghost[def.key] or shown
			if shown >= ghost then ghost = shown
			elseif age > 0.3 then ghost = MRP.Approach(ghost, shown, MRP.Speed.Slow) end
			state.ghost[def.key] = ghost

			local inner = pillW - pillH * 0.2
			local fx = px + pillH * 0.1

			if ghost > shown + 0.002 then
				Draw.RoundedBox(fx, py + pillH * 0.15, inner * ghost, pillH * 0.7, pillH * 0.35, paper(alpha * 0.85))
			end

			if shown > 0.003 then
				local fw = math.max(inner * shown, pillH * 0.7)

				if not tint then
					local paintGrad = Draw.GradientPill or Draw.GradientRounded

					surface.SetAlphaMultiplier(alpha)
					paintGrad(fx, py + pillH * 0.15, fw, pillH * 0.7, pillH * 0.35, MRP.Grad.Health)
					surface.SetAlphaMultiplier(1)
				else
					Draw.RoundedBox(fx, py + pillH * 0.15, fw, pillH * 0.7, pillH * 0.35, fade(col, alpha))
				end
			end

			 
			if kind == "heal" and age < 0.6 and MRP.Vif and MRP.Vif.GlintAt then
				surface.SetAlphaMultiplier(alpha)
				MRP.Vif.GlintAt(px, py, pillW, pillH, r, age / 0.6)
				surface.SetAlphaMultiplier(1)
			end

			 
			if kind == "hit" and age < 0.25 then
				Draw.RoundedBox(px, py, pillW, pillH, r, fade(MRP.Alpha(MRP.Color.Danger, 120), alpha * (1 - age / 0.25)))
			end

			 
			 
			 
			local barKey = def.vifBar
			if not barKey then barKey = "bar." .. def.key def.vifBar = barKey end

			local vx, vy = math.Round(px + pillW - S(7)), math.Round(icy)
			local vp = MRP_HUD.PushAt(vx, vy, MRP_HUD.Kick(state, barKey))
			Draw.Text(tostring(math.Round(slot.value)), MRP.Font.HudStrong, vx, vy,
				fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			MRP_HUD.PopAt(vp)

			 
			stickerCircle(icx, icy, iconD / 2, col, alpha)
			local g = S(SH.IconGlyph)
			MRP.Icon(def.icon, icx - g / 2, icy - g / 2, g, fade(inkOn(col), alpha))

			MRP_HUD.PopAt(pushed)

			if kind == "heal" then MRP_HUD.Burst(icx, icy, age, 0.45, iconD * 0.9, col, 8) end

			MRP_HUD.DrawFloat(barKey, px + pillW / 2, py - S(4), MRP.Font.HudStrong,
				MRP_HUD.DeltaNumber, TEXT_ALIGN_CENTER, alpha)
		end

		MRP_HUD.PopAt(capsPush)

		cy = cy + capsH + row
	end

	 
	if money then
		local mPush = MRP_HUD.PushAt(x, cy + coinD / 2, introScale(2))
		local ccx, ccy = x + coinD / 2, cy + coinD / 2

		local age, kind = MRP_HUD.Since("wallet")
		local b = MRP_HUD.Bounce(age, 0.5)
		local coin = MRP_HUD.PushAt(ccx, ccy,
			kind == "gain" and 1 + 0.3 * b or 1,
			kind == "gain" and 360 * MRP.Ease.OutCubic(math.min(age / 0.5, 1)) * (age < 0.5 and 1 or 0) or -8,
			kind == "loss" and math.sin(age * 70) * S(3) * MRP_HUD.Bounce(age, 0.35) or 0, 0)

		stickerCircle(ccx, ccy, coinD / 2, MRP.Color.Money, alpha)
		local g = S(SH.CoinGlyph)
		MRP.Icon("wallet", ccx - g / 2, ccy - g / 2, g, fade(inkOn(MRP.Color.Money), alpha))

		MRP_HUD.PopAt(coin)

		if kind == "gain" then MRP_HUD.Burst(ccx, ccy, age, 0.5, coinD * 0.85, MRP.Color.Money, 8) end

		local mx = ccx + coinD / 2 + S(SH.Border) + S(10)
		local amount = MRP.Money(math.Round(state.wallet))

		shadowScaled(amount, MRP.Font.HudValue, mx, ccy, fade(MRP.Color.OverlayText, alpha),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, MRP_HUD.Kick(state, "wallet"))

		MRP_HUD.DrawFloat("wallet", mx, cy - S(2), MRP.Font.HudStrong, MRP_HUD.DeltaMoney, TEXT_ALIGN_LEFT, alpha)

		if bank then
			local bx = mx + MRP.TextWidth(amount, MRP.Font.HudValue) + S(14)
			local label = "Banque "

			 
			Draw.TextShadow(label, MRP.Font.HudText, bx, ccy, fade(MRP.Color.OverlaySoft, alpha),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, S(1))

			local vx = bx + MRP.TextWidth(label, MRP.Font.HudText)
			local bp = MRP_HUD.PushAt(vx, ccy, MRP_HUD.Kick(state, "bank"))

			Draw.TextShadow(MRP.Money(math.Round(state.bank)), MRP.Font.HudStrong, vx, ccy,
				fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, S(1))
			MRP_HUD.PopAt(bp)

			MRP_HUD.DrawFloat("bank", vx, cy - S(2), MRP.Font.HudStrong, MRP_HUD.DeltaMoney, TEXT_ALIGN_LEFT, alpha)
		end

		MRP_HUD.PopAt(mPush)
	end
end

local function paintHUD()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	 
	 
	CFG = MRP_HUD.Config
	Source = MRP_HUD.Source

	local ply = LocalPlayer()

	if not Source.ShouldDraw(ply) then
		state.intro = MRP.Approach(state.intro, 0, MRP.Speed.Fast)

		if state.intro < 0.01 then
			MRP_HUD.Rect.visible = false
			return
		end
	else
		 
		if state.intro < 0.02 then state.introAt = RealTime() end

		state.intro = MRP.Approach(state.intro, 1, MRP.Speed.Base)
	end

	 
	 
	if not state.lastWallet then
		state.wallet = Source.Wallet(ply)
		state.bank = Source.Bank(ply) or 0
	end

	 
	 
	 
	 
	 
	 
	if MRP.Vif and MRP_HUD.Mark and MRP_HUD.Since and MRP_HUD.Unwind and not state.sheetBroken then
		local base = MRP_HUD.Depth or 0
		local ok, err = pcall(paintSheet, ply)

		if ok then return end

		MRP_HUD.Unwind(base)
		state.sheetBroken = true
		ErrorNoHalt("[mrp_hud] planche d'autocollants en erreur, retour a la carte : " .. tostring(err) .. "\n")
	end

	paintBlock(ply)
end

 
 
hook.Add("HUDPaint", "MRP_HUD.Paint", function()
	local screen = MRP.Draw.Screen

	if screen then screen(paintHUD) else paintHUD() end
end)

hook.Add("HUDShouldDraw", "MRP_HUD.HideDefault", function(name)
	if CFG.Hide[name] then return false end
end)







local function takeOverLevelHUD()
	if not CFG.TakeOverLevelHUD then return end
	if not LevelSystemConfiguration then return end

	LevelSystemConfiguration.EnableBar = false
	LevelSystemConfiguration.BarText = false
	LevelSystemConfiguration.LevelText = false
end

hook.Add("InitPostEntity", "MRP_HUD.Init", function()
	takeOverLevelHUD()
	resetIntro()
end)

hook.Add("OnReloaded", "MRP_HUD.Reload", function()
	takeOverLevelHUD()
	resetIntro()
end)

 
 
if IsValid(LocalPlayer()) then
	takeOverLevelHUD()
	resetIntro()
end

