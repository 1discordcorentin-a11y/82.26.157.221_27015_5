-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_aide.lua

















local T = MRP_Tabac
local V = T.Vape

local M = {
	Tile     = 40,
	Icon     = 18,
	PadX     = MRP.Space.MD,
	PadR     = MRP.Space.MD,
	PadY     = MRP.Space.SM,
	LineGap  = MRP.Space.XXS,
	TitleGap = MRP.Space.XS,
	KeyPadX  = MRP.Space.XS,
	KeyGap   = MRP.Space.SM,
	Margin   = 28,
}

local state = { intro = 0 }

local function line(key, text) return { key = key, text = text } end

 
local function key(bind) return MRP.Upper(MRP.Keys.Bind(bind)) end

local function cigarette(ply, w, active)
	local IC = T.Cig
	if w:GetSmokeState() == IC.DISCARD then return end

	local lines = {}

	if not active then
		 
		if not w:GetInMouth() or not w:GetLit() then return end
		lines[1] = line(key("+walk") .. " + CLIC G", "Tirer une bouffée")
		return "CIGARETTE À LA BOUCHE", lines
	end

	if w:GetLit() and T.BouchePrise(ply, w) then
		table.insert(lines, line("CLIC G", "Bloqué : déjà une vape à la bouche"))
		table.insert(lines, line("CLIC D", "Éteindre"))
	elseif w:GetLit() then
		table.insert(lines, line("CLIC G", "Tirer une bouffée"))
		table.insert(lines, line(key("+use"), "En relâchant : des ronds"))
		table.insert(lines, line("CLIC D", "Éteindre"))
	else
		table.insert(lines, line("CLIC D", "Allumer"))
	end

	table.insert(lines, line(key("+reload"), w:GetInMouth() and "Reprendre en main" or "À la bouche"))
	if w:GetInMouth() and w:GetLit() then table.insert(lines, line(key("+walk") .. " + CLIC G", "Tirer avec une autre arme")) end
	table.insert(lines, line(key("+speed") .. " + " .. key("+reload"), "Jeter"))

	return "CIGARETTE", lines
end

local function vape(ply, w, active)
	local level = V.Level(w)
	local title = ("VAPE - POD %d %%"):format(math.ceil(level * 100))
	local lines = {}

	if not active then
		if not w:GetInMouth() then return end
		if level > 0 then table.insert(lines, line(key("+walk") .. " + CLIC G", "Tirer")) end
		table.insert(lines, line(key("+walk") .. " + " .. key("+use"), "Reprendre en main"))
		return title, lines
	end

	if T.BouchePrise(ply, w) then
		table.insert(lines, line("CLIC G", "Bloqué : déjà quelque chose à la bouche"))
	elseif level > 0 then
		table.insert(lines, line("CLIC G", "Tirer (maintenir)"))
		table.insert(lines, line(key("+use"), "En relâchant : des ronds"))
	end

	table.insert(lines, line(key("+reload"), w:GetInMouth() and "Reprendre en main" or "À la bouche"))
	if w:GetInMouth() and level > 0 then table.insert(lines, line(key("+walk") .. " + CLIC G", "Tirer avec une autre arme")) end

	if level < 0.25 then
		table.insert(lines, line(key("+use"), level > 0 and "Sur un pod neuf : le changer" or "Pod vide : un pod neuf à l'épicier"))
	end

	return title, lines
end

local function paquet(ply, w)
	local n = w:GetCount()
	local title = n > 1 and ("PAQUET - %d CIGARETTES"):format(n) or (n == 1 and "PAQUET - DERNIÈRE CIGARETTE" or "PAQUET VIDE")

	if ply:HasWeapon(T.Cig.Class) then
		return title, { line("CLIC G", "Bloqué : vous avez déjà une cigarette") }
	end

	return title, { line("CLIC G", "Sortir une cigarette") }
end

 
local function current(ply)
	local wep = ply:GetActiveWeapon()
	local title, lines

	if IsValid(wep) and wep.MRPCigarette then
		title, lines = cigarette(ply, wep, true)
		return title, lines, true
	end

	if V.IsWeapon(wep) then
		title, lines = vape(ply, wep, true)
		return title, lines, true
	end

	if IsValid(wep) and wep.MRPPaquet then
		title, lines = paquet(ply, wep)
		return title, lines, true
	end

	if ply:InVehicle() then return end

	local cig = T.Cig.Class and ply:GetWeapon(T.Cig.Class)

	if IsValid(cig) and cig:GetInMouth() then
		title, lines = cigarette(ply, cig, false)
		return title, lines, false
	end

	local v = ply:GetNWEntity("mrp_tabac.Vape")

	if V.IsWeapon(v) and v:GetOwner() == ply then
		title, lines = vape(ply, v, false)
		return title, lines, false
	end
end

local function keyWidth(key)
	return MRP.TextWidth(key, MRP.Font.HudMicro) + MRP.SH(M.KeyPadX) * 2
end

local function paint(title, lines, inHand, alpha)
	local Draw, C, fade = MRP.Draw, MRP.Color, MRP.Fade

	local tile, padX, padR, padY = MRP.SH(M.Tile), MRP.SH(M.PadX), MRP.SH(M.PadR), MRP.SH(M.PadY)
	local lineGap, keyGap = MRP.SH(M.LineGap), MRP.SH(M.KeyGap)

	 
	local keyCol = 0
	for _, l in ipairs(lines) do keyCol = math.max(keyCol, keyWidth(l.key)) end
	local textX = keyCol + keyGap

	local bodyW = MRP.TextWidth(title, MRP.Font.HudTitle)
	for _, l in ipairs(lines) do bodyW = math.max(bodyW, textX + MRP.TextWidth(l.text, MRP.Font.HudText)) end

	local titleH = select(2, MRP.TextSize(title, MRP.Font.HudTitle))
	local lineH = select(2, MRP.TextSize("Ag", MRP.Font.HudText))
	local innerH = titleH + MRP.SH(M.TitleGap) + #lines * lineH + (#lines - 1) * lineGap

	local w = MRP.Motion(state, "w", tile + padX + bodyW + padR, MRP.Speed.Fast)
	local h = MRP.Motion(state, "h", math.max(tile, innerH + padY * 2), MRP.Speed.Fast)

	local CFG = MRP_HUD and MRP_HUD.Config and MRP_HUD.Config.Ammo
	local mx, my = MRP.SH(CFG and CFG.MarginX or M.Margin), MRP.SH(CFG and CFG.MarginY or M.Margin)
	local x = inHand and ScrW() - mx - w or (ScrW() - w) / 2
	local y = ScrH() - my - h + MRP.SH(24) * (1 - MRP.Ease.OutCubic(alpha))

	local r = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, fade(C.OverlayGlass, alpha))
	Draw.RoundedBoxEx(x, y, tile, h, r, 0, 0, r, fade(C.OverlayRaise, alpha))

	local iconS = MRP.SH(M.Icon)
	MRP.Icon("keyboard", x + (tile - iconS) / 2, y + (h - iconS) / 2, iconS, fade(C.OverlayText, alpha))

	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(C.OverlayBorder, alpha))

	local tx = x + tile + padX
	local ty = y + (h - innerH) / 2

	Draw.Text(title, MRP.Font.HudTitle, tx, ty, fade(C.OverlayMuted, alpha))
	ty = ty + titleH + MRP.SH(M.TitleGap)

	local kr = MRP.SH(MRP.Radius.XS)

	for _, l in ipairs(lines) do
		local kw = keyWidth(l.key)

		Draw.RoundedBox(tx, ty, kw, lineH, kr, fade(C.OverlayRaise, alpha))
		Draw.Text(l.key, MRP.Font.HudMicro, tx + kw / 2, ty + lineH / 2, fade(C.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		Draw.Text(l.text, MRP.Font.HudText, tx + textX, ty + lineH / 2, fade(C.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		ty = ty + lineH + lineGap
	end
end







local SK_TITLE = "mrp_tabac.aide"
local lastTitle

local function stickerKeyWidth(key)
	return MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2
end

local function stickerPaint(title, lines, inHand, alpha)
	local mul = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(mul * alpha)
	local St = MRP.Sticker
	local C = MRP.Color
	local SH = MRP.SH

	if title ~= lastTitle then
		if lastTitle then St.Mark(SK_TITLE) end
		lastTitle = title
	end

	local d = SH(30)
	local gap = SH(10)
	local keyGap = SH(M.KeyGap)

	local keyCol = 0
	for _, l in ipairs(lines) do keyCol = math.max(keyCol, stickerKeyWidth(l.key)) end
	local textX = keyCol + keyGap

	local bodyW = MRP.TextWidth(title, MRP.Font.HudTitle)
	for _, l in ipairs(lines) do bodyW = math.max(bodyW, textX + MRP.TextWidth(l.text, MRP.Font.HudText)) end

	local titleH = select(2, MRP.TextSize(title, MRP.Font.HudTitle))
	local rowH = math.max(select(2, MRP.TextSize("Ag", MRP.Font.HudText)), SH(18)) + SH(4)
	local innerH = titleH + SH(M.TitleGap) + #lines * rowH

	local w = MRP.Motion(state, "sw", d + gap + bodyW, MRP.Speed.Fast)
	local h = MRP.Motion(state, "sh", innerH, MRP.Speed.Fast)

	local CFG = MRP_HUD and MRP_HUD.Config and MRP_HUD.Config.Ammo
	local mx, my = SH(CFG and CFG.MarginX or M.Margin), SH(CFG and CFG.MarginY or M.Margin)
	local x = inHand and ScrW() - mx - w or (ScrW() - w) / 2
	local y = ScrH() - my - h + SH(24) * (1 - MRP.Ease.OutCubic(alpha))

	local icx, icy = x + d / 2, y + titleH / 2
	local age = St.Since(SK_TITLE)
	local p = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), age < 0.4 and 12 * math.sin(age * 30) * (1 - age / 0.4) or 0)
	St.Icon("keyboard", icx, icy, d, C.OverlayBg)
	St.Pop(p)

	local tx = x + d + gap
	St.Text(title, MRP.Font.HudTitle, tx, y, C.OverlaySoft)

	local ty = y + titleH + SH(M.TitleGap)
	for _, l in ipairs(lines) do
		local cy = ty + rowH / 2
		St.Key(l.key, tx, cy, false, nil)
		St.Text(l.text, MRP.Font.HudText, tx + textX, cy, C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		ty = ty + rowH
	end
	surface.SetAlphaMultiplier(mul)
end

hook.Add("HUDPaint", "mrp_tabac.Aide", function()
	if not MRP or not MRP.Draw or not MRP.Font then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local title, lines, inHand

	local visible = not T.HorsJeu(ply)
		and not (MRP_HUD and MRP_HUD.Source and MRP_HUD.Source.ShouldDraw and not MRP_HUD.Source.ShouldDraw(ply))
		and not (MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active())

	if visible then
		local t, l
		t, l, inHand = current(ply)
		if t and l and #l > 0 then title, lines = t, l end
	end

	if title then
		state.last = { title = title, lines = lines, inHand = inHand }
		state.intro = MRP.Approach(state.intro, 1, MRP.Speed.Base)
	else
		state.intro = MRP.Approach(state.intro, 0, MRP.Speed.Fast)
	end

	if state.intro < 0.01 or not state.last then return end

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerPaint, state.last.title, state.last.lines, state.last.inHand, state.intro)
		return
	end

	paint(state.last.title, state.last.lines, state.last.inHand, state.intro)
end)

