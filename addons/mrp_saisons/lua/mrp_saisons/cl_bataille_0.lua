-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/cl_bataille.lua










local S = MRP_Saisons

local VAR_ON, VAR_END = "mrp_saisons.bataille", "mrp_saisons.bataille.fin"
local VAR_P, VAR_C, VAR_HITS = "mrp_saisons.bataille.police", "mrp_saisons.bataille.civils", "mrp_saisons.bataille.touches"

S.BattleRect = S.BattleRect or {}

local last = { police = 0, civils = 0, tp = 0, tc = 0 }

local function mySide()
	return S.BattleSide(LocalPlayer())
end

local function card()
	local St = MRP.Sticker
	local rect = S.BattleRect

	rect.visible = false

	local margin = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(MRP.Space.MD)
	local dessous = MRP_HUD and MRP_HUD.TopLeftBottom and MRP_HUD.TopLeftBottom()
	local x = margin
	local y = dessous and (dessous + MRP.SH(MRP.Space.MD))
		or (MRP_HUD and MRP_HUD.TopLeftY and MRP_HUD.TopLeftY()) or MRP.SH(MRP.Space.MD)
	local w = MRP.SH(267)
	local iconD, gap = MRP.SH(34), MRP.SH(10)
	local textX = x + iconD + gap
	local droite = x + w
	local headH = MRP.SH(19)

	local sp, sc = GetGlobal2Int(VAR_P, 0), GetGlobal2Int(VAR_C, 0)
	local now = RealTime()

	 
	if sp ~= last.police then last.police, last.tp = sp, now end
	if sc ~= last.civils then last.civils, last.tc = sc, now end

	local age = math.min(now - last.tp, now - last.tc)
	local pushed = St.Push(x + iconD / 2, y + iconD / 2, 1 + 0.3 * St.Bounce(age, 0.35))
	St.Icon("star", x + iconD / 2, y + iconD / 2, iconD, MRP.Brand.Peach)
	St.Pop(pushed)

	St.Text("Boules de neige", MRP.Font.HudMicro, textX, y + headH / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local left = math.max(0, math.ceil(GetGlobal2Float(VAR_END, 0) - CurTime()))
	local txt = string.format("%d:%02d", math.floor(left / 60), left % 60)
	local pw = MRP.TextWidth(txt, MRP.Font.HudStrong) + MRP.SH(10) + MRP.SH(4.5) + MRP.SH(8) * 2
	local fill = left <= 30 and MRP.Color.Danger or MRP.Color.OverlayBg
	local fg = left <= 30 and St.InkOn(fill) or MRP.Color.OverlayText
	St.Pill(droite - pw, y, pw, headH, fill)
	MRP.Icon("clock", droite - pw + MRP.SH(8), y + (headH - MRP.SH(10)) / 2, MRP.SH(10), fg)
	MRP.Draw.Text(txt, MRP.Font.HudStrong, math.Round(droite - MRP.SH(8)), math.Round(y + headH / 2), fg, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local ry = y + headH + MRP.SH(4)
	local rowH = MRP.SH(24)
	local mine = mySide()
	local rows = {
		{ side = "police", name = "Police", score = sp, dot = MRP.Color.Info or MRP.Color.Armor, t = last.tp },
		{ side = "civils", name = "Citoyens", score = sc, dot = MRP.Brand.Coral, t = last.tc },
	}

	for _, r in ipairs(rows) do
		local cy = ry + rowH / 2
		local score = tostring(r.score)
		St.Circle(textX + MRP.SH(5), cy, MRP.SH(5), r.dot)

		local nx = textX + MRP.SH(20)
		local tw = MRP.TextWidth(r.name, MRP.Font.HudStrong)
		local moi = r.side == mine
		if moi then St.Pill(nx - MRP.SH(7), cy - MRP.SH(10), tw + MRP.SH(14), MRP.SH(20), MRP.Brand.Coral) end
		St.Text(r.name, MRP.Font.HudStrong, nx, cy, moi and St.InkOn(MRP.Brand.Coral) or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local bump = 1 + 0.35 * St.Bounce(now - r.t, 0.4)
		local p2 = St.Push(droite - MRP.SH(10), cy, bump)
		St.Text(score, MRP.Font.HudValue, droite, cy, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		St.Pop(p2)

		ry = ry + rowH + MRP.SH(2)
	end

	 
	local ply = LocalPlayer()
	local mineHits = IsValid(ply) and ply:GetNW2Int(VAR_HITS, 0) or 0
	local line = mineHits == 0 and "Clic gauche : lancer ; clic droit : ramasser" or (mineHits == 1 and "1 touche pour toi" or (mineHits .. " touches pour toi"))
	St.Text(line, MRP.Font.HudMicro, textX, ry + MRP.SH(8), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	ry = ry + MRP.SH(16)

	rect.x, rect.y, rect.w = x, y, w
	rect.h = math.max(iconD, ry - y)
	rect.visible, rect.frame = true, FrameNumber()
	if MRP_HUD and MRP_HUD.TopLeftColumn then MRP_HUD.TopLeftColumn.saisons_bataille = rect end
end

hook.Add("HUDPaint", "MRP_Saisons.Bataille", function()
	if not GetGlobal2Bool(VAR_ON, false) then
		S.BattleRect.visible = false
		return
	end

	if not (MRP.Sticker and MRP.Draw and MRP.Draw.Screen) then return end

	MRP.Draw.Screen(card)
end)

