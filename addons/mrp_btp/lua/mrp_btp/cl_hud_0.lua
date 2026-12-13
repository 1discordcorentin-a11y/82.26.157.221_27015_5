-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_hud.lua












local B = MRP_BTP
local Draw = MRP.Draw

local UNITS_TO_M = 0.01905
local MAX_LINES = 5

local function openOrders()
	local out = {}
	local eye = EyePos()

	for _, class in ipairs(B.PostClasses) do
		for _, e in MRP.EachOfClass(class) do
			if e.GetState and e:GetState() == B.S_ORDERED then
				out[#out + 1] = { ent = e, dist = eye:Distance(e:GetPos()) }
			end
		end
	end

	table.sort(out, function(a, b) return a.dist < b.dist end)
	return out
end







local function drawLine(o, x, y, w)
	local e = o.ent
	local kind = B.Kinds[e.MRPBTPKind] or B.Kinds.dalle
	local iconSize = MRP.SH(12)

	MRP.Icon(kind.icon, x, y + MRP.SH(1.5), iconSize, MRP.Color.OverlayText)

	local textX = x + iconSize + MRP.SH(4.5)
	local textW = w - iconSize - MRP.SH(4.5)
	local money = MRP.Money(e:GetPrime())
	local moneyW = MRP.TextWidth(money, MRP.Font.HudMicro) + MRP.SH(6)

	draw.SimpleText(MRP.Truncate(kind.order, MRP.Font.HudStrong, textW - moneyW), MRP.Font.HudStrong,
		textX, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(money, MRP.Font.HudMicro, x + w, y + MRP.SH(1),
		MRP.Color.Money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	draw.SimpleText(B.PostName(e), MRP.Font.HudMicro, textX, y + MRP.SH(13),
		MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(("%d m"):format(math.floor(o.dist * UNITS_TO_M)), MRP.Font.HudMicro, x + w, y + MRP.SH(13),
		MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local barY, barH = y + MRP.SH(25), MRP.SH(3)
	Draw.RoundedBox(x, barY, w, barH, barH * 0.5, MRP.Color.OverlayTrack)

	local prog = e:GetProgress()
	if prog > 0 then
		Draw.RoundedBox(x, barY, math.max(barH, w * prog), barH, barH * 0.5, MRP.Color.OverlayText)
	end
end






local SK_NEW = "mrp_btp.tickets"
local stk = { n = -1, count = "" }
local distText = {}

local function meters(m)
	local s = distText[m]
	if not s then s = m .. " m" distText[m] = s end
	return s
end

local function stickerLine(o, x, y, w)
	local St = MRP.Sticker
	local SH = MRP.SH
	local e = o.ent
	local kind = B.Kinds[e.MRPBTPKind] or B.Kinds.dalle
	local d = SH(18)

	St.Icon(kind.icon, x + d / 2, y + SH(11), d, MRP.Color.OverlayBg)

	local textX = x + d + SH(6)
	local textW = w - d - SH(6)
	local money = MRP.Money(e:GetPrime())
	local moneyW = MRP.TextWidth(money, MRP.Font.HudMicro) + SH(6)

	St.Text(MRP.Truncate(kind.order, MRP.Font.HudStrong, textW - moneyW), MRP.Font.HudStrong, textX, y, MRP.Color.OverlayText)
	St.Text(money, MRP.Font.HudMicro, x + w, y + SH(1), MRP.Color.Money, TEXT_ALIGN_RIGHT)

	St.Text(B.PostName(e), MRP.Font.HudMicro, textX, y + SH(13), MRP.Color.OverlayMuted)
	St.Text(meters(math.floor(o.dist * UNITS_TO_M)), MRP.Font.HudMicro, x + w, y + SH(13), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)

	St.Bar(textX, y + SH(26), x + w - textX, SH(5), e:GetProgress(), MRP.Color.Success)
end

local function stickerTickets(orders, lines)
	local St = MRP.Sticker
	local SH = MRP.SH
	local n = #orders

	if n ~= stk.n then
		if stk.n >= 0 and n > stk.n then St.Mark(SK_NEW) end
		stk.n = n
		stk.count = n > 0 and ("%d commande%s"):format(n, n > 1 and "s" or "") or "aucune commande"
	end

	local w = math.min(SH(190), ScrW() * 0.17)
	local lineH = SH(36)
	local x = SH(18)
	local y = math.max(SH(67), ScrH() * 0.26)
	local d = SH(22)

	local age = St.Since(SK_NEW)
	local p = St.Push(x + d / 2, y + d / 2, 1 + 0.35 * St.Bounce(age, 0.35), age < 0.4 and 12 * math.sin(age * 30) * (1 - age / 0.4) or 0)
	St.Icon("tool", x + d / 2, y + d / 2, d, n > 0 and MRP.Color.Primary or MRP.Color.OverlayBg)
	St.Pop(p)

	St.Text("CHANTIER", MRP.Font.HudMicro, x + d + SH(6), y + d / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Text(stk.count, MRP.Font.HudMicro, x + w, y + d / 2, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local ly = y + d + SH(8)
	for i = 1, lines do
		stickerLine(orders[i], x, ly, w)
		ly = ly + lineH
	end
end

hook.Add("HUDPaint", "MRP_BTP.Tickets", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or not B.IsWorker(me) then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local orders = openOrders()
	local lines = math.min(#orders, ScrH() < 900 and 3 or MAX_LINES)

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerTickets, orders, lines)
		return
	end

	local pad = MRP.SH(8)
	local w = math.min(MRP.SH(170), ScrW() * 0.16)
	local headH = MRP.SH(19)
	local lineH = MRP.SH(33)
	local h = headH + (lines > 0 and lines * lineH + pad * 0.5 or 0)
	local x = MRP.SH(14)
	local y = math.max(MRP.SH(67), ScrH() * 0.26)
	local radius = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w + pad * 2, h + pad * 0.6, radius, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w + pad * 2, h + pad * 0.6, radius, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local hx, hy = x + pad, y + pad * 0.6
	MRP.Icon("tool", hx, hy + MRP.SH(1), MRP.SH(11), MRP.Color.OverlaySoft)
	draw.SimpleText("CHANTIER", MRP.Font.HudMicro, hx + MRP.SH(15.5), hy + MRP.SH(1.5),
		MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(#orders > 0 and ("%d commande%s"):format(#orders, #orders > 1 and "s" or "") or "aucune commande",
		MRP.Font.HudMicro, x + w + pad, hy + MRP.SH(1.5), MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local ly = y + headH + MRP.SH(1.5)
	for i = 1, lines do
		drawLine(orders[i], x + pad, ly, w)
		ly = ly + lineH
	end
end)






local cooldownRing

hook.Add("HUDPaint", "MRP_BTP.Cooldown", function()
	if not MRP.HoldRing then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local finish = me:GetNW2Float("mrp_btp_cd_end", 0)
	local len = math.max(0.05, me:GetNW2Float("mrp_btp_cd_len", 1))
	local waiting = me:Alive() and finish > CurTime()

	cooldownRing = cooldownRing or MRP.HoldRing.New()
	MRP.HoldRing.Paint(cooldownRing, waiting, finish - len, finish, "", { small = true })
end)






local known = {}
local primed = false

timer.Create("MRP_BTP.OrderChime", 0.5, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local fresh = false
	local now = {}

	for _, class in ipairs(B.PostClasses) do
		for _, e in MRP.EachOfClass(class) do
			if e.GetState and e:GetState() == B.S_ORDERED then
				now[e] = true
				if primed and not known[e] then fresh = true end
			end
		end
	end

	known = now
	primed = true

	if fresh and B.IsWorker(me) then surface.PlaySound("buttons/blip1.wav") end
end)

