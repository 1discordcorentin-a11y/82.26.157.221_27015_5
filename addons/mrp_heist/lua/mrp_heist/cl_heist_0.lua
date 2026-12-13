-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/cl_heist.lua
















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

H.SYNC = "mrp_heist.state"

local function state()
	return MRP.Sync and MRP.Sync.Get(H.SYNC) or nil
end

 
local function isRobber(st)
	local me = LocalPlayer():SteamID64()

	for _, sid in ipairs(st.robbers or {}) do
		if sid == me then return true end
	end

	return false
end

local function isPolice()
	local ply = LocalPlayer()

	return ply.isCP ~= nil and ply:isCP()
end

 
 
 






local ROBBER_GOALS = {
	[H.PHASE_SECURITY] = "Coupez le courant au disjoncteur, puis piratez le terminal avec un boîtier de piratage.",
	[H.PHASE_DRILL]    = "Portez une perceuse contre la serrure du coffre et appuyez. Défendez-la : la police peut la saboter.",
	[H.PHASE_LOOT]     = "Sac en main, videz les étagères, puis revendez les sacs au receleur avant la fin du temps.",
}

local POLICE_GOALS = {
	[H.PHASE_SECURITY] = "Des braqueurs sont dans la banque : bouclez le quartier et entrez.",
	[H.PHASE_DRILL]    = "Ils percent le coffre : tenez la touche d'utilisation sur la perceuse pour la saboter.",
	[H.PHASE_LOOT]     = "Le coffre est ouvert : arrêtez les porteurs de sacs avant le receleur.",
}

local function robberGoal(st)
	if st.phase == H.PHASE_SECURITY and (st.powerOffUntil or 0) > CurTime() then
		return "Courant coupé : piratez le terminal maintenant, boîtier de piratage sur vous.",
			{ text = ("Secours dans %d s"):format(math.ceil(st.powerOffUntil - CurTime())), color = MRP.Color.Warning }
	end

	if st.phase == H.PHASE_SECURITY then
		local rounds = H.HackRounds and H.HackRounds() or 3
		local done = math.floor((st.hack or 0) * rounds + 1e-6)

		if done > 0 then
			return "Le secours a relancé le courant : recoupez le disjoncteur pour finir le piratage.",
				{ text = ("Piratage %d / %d"):format(done, rounds), color = MRP.Color.Info }
		end
	end

	return ROBBER_GOALS[st.phase] or "", nil
end

 
 
 


















local STEPS = { H.PHASE_SECURITY, H.PHASE_DRILL, H.PHASE_LOOT }

local banner = { alpha = 0, st = nil, robber = false, phase = nil, changedAt = 0 }

local function stepIndex(phase)
	for i, p in ipairs(STEPS) do
		if p == phase then return i end
	end

	return 0
end

 
 
local wrapCache = {}

local function wrapped(text, width)
	local c = wrapCache[text]

	if not c or c.width ~= width then
		if table.Count(wrapCache) > 16 then wrapCache = {} end

		c = { width = width, lines = MRP.WrapText(text, MRP.Font.HudText, width) }
		wrapCache[text] = c
	end

	return c.lines
end
























local objState = {}    

local function paintObjectiveSticker(o, a, x, y, w, tint, lines, titleH, lineH)
	local St = MRP.Sticker
	local now = CurTime()
	local steps, step = o.steps or 0, o.step or 0

	local key = o.header or ""
	local rec = objState[key]
	if not rec then
		rec = {}
		objState[key] = rec
	end

	local iconD = MRP.SH(34)
	local gap = MRP.SH(10)
	local textX = x + iconD + gap
	local innerW = w - iconD - gap
	local headH = MRP.SH(19)

	 
	local icx, icy = x + iconD / 2, y + iconD / 2
	local age = now - (o.changedAt or -10)
	local wiggle = age < 0.45 and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local pushed = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	St.Icon(o.icon or (o.robber and "bank" or "shield"), icx, icy, iconD, tint, a)

	St.Pop(pushed)

	 
	St.Text(o.header or "", MRP.Font.HudMicro, textX, y + headH / 2,
		MRP.Fade(MRP.Color.OverlaySoft, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	 
	local left = math.max(0, (o.deadline or 0) - now)
	local urgent = left < 60

	if urgent ~= rec.urgent then
		if urgent and rec.urgent ~= nil then rec.urgentAt = RealTime() end
		rec.urgent = urgent
	end

	local clock = MRP.Clock(left)
	local cw = MRP.TextWidth(clock, MRP.Font.HudStrong)
	local pillW = cw + MRP.SH(10) + MRP.SH(4.5) + MRP.SH(8) * 2
	local px = x + w - pillW
	local fill = urgent and MRP.Color.Danger or MRP.Color.OverlayBg
	local fg = MRP.Fade(urgent and St.InkOn(fill) or MRP.Color.OverlayText, a)

	local cp = St.Push(px + pillW / 2, y + headH / 2,
		1 + 0.3 * St.Bounce(RealTime() - (rec.urgentAt or -10), 0.35))

	St.Pill(px, y, pillW, headH, fill, a)
	MRP.Icon("clock", px + MRP.SH(8), y + (headH - MRP.SH(10)) / 2, MRP.SH(10), fg)
	MRP.Draw.Text(clock, MRP.Font.HudStrong, math.Round(px + pillW - MRP.SH(8)), math.Round(y + headH / 2), fg,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	St.Pop(cp)

	 
	local ty = y + headH + MRP.SH(2)

	St.Text(o.title or "", MRP.Font.HudTitle, textX, ty + titleH / 2,
		MRP.Fade(MRP.Color.OverlayText, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if steps > 0 and step > 0 then
		if rec.step ~= step or rec.steps ~= steps then
			rec.step, rec.steps = step, steps
			rec.stepText = ("Étape %d/%d"):format(step, steps)
		end

		St.Text(rec.stepText, MRP.Font.HudMicro, x + w, ty + titleH / 2,
			MRP.Fade(MRP.Color.OverlayMuted, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local ly = math.max(ty + titleH, y + iconD) + MRP.SH(4)

	if o.tag then
		local col = o.tag.color or tint
		local tagH = MRP.SH(16)
		local tw = MRP.TextWidth(o.tag.text, MRP.Font.HudMicro) + MRP.SH(8) * 2

		St.Pill(textX, ly, tw, tagH, col, a)
		MRP.Draw.Text(o.tag.text, MRP.Font.HudMicro, math.Round(textX + tw / 2), math.Round(ly + tagH / 2),
			MRP.Fade(St.InkOn(col), a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		ly = ly + tagH + MRP.SH(6)
	end

	for i, line in ipairs(lines) do
		St.Text(line, MRP.Font.HudText, textX, ly + (i - 1) * lineH + lineH / 2,
			MRP.Fade(MRP.Color.OverlaySoft, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if steps <= 0 then return end

	 
	local by = ly + #lines * lineH + MRP.SH(8)
	local sgap = MRP.SH(6)
	local segW = (innerW - sgap * (steps - 1)) / steps
	local barH = MRP.SH(8)

	for i = 1, steps do
		St.Bar(textX + (i - 1) * (segW + sgap), by, segW, barH,
			i < step and 1 or (i == step and 0.5 or 0), tint, a)
	end
end

function H.DrawObjective(o, a)
	if not o or a < 0.01 then return end

	local robber = o.robber
	local now = CurTime()
	local pad = MRP.SH(MRP.Space.SM)
	local w = MRP.SH(267)
	local radius = MRP.SH(MRP.Radius.LG)
	 
	local margin = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(MRP.Space.MD)
	local x = margin - MRP.SH(18) * (1 - a)
	 
	 
	local gang = MRP_Gang and MRP_Gang.HUDRect
	local y = (gang and gang.visible) and (gang.y + gang.h + MRP.SH(MRP.Space.MD))
		or (MRP_HUD and MRP_HUD.TopLeftY and MRP_HUD.TopLeftY())
		or MRP.SH(MRP.Space.MD)

	 
	local tint = robber and MRP.Brand.Peach or MRP.Color.Danger
	local steps = o.steps or 0
	local step = o.step or 0

	local headH = MRP.SH(19)
	local titleH = MRP.LineHeight("HudTitle", 1.25)
	local lineH = MRP.LineHeight("HudText", 1.25)
	local tagH = o.tag and MRP.SH(15) or 0
	local barH = steps > 0 and MRP.SH(4) or 0
	local accent = MRP.SH(3)
	local textX = x + pad + accent
	local innerW = w - pad * 2 - accent

	 
	local sticker = MRP.Sticker ~= nil and MRP.Draw.Screen ~= nil
	local lines = wrapped(o.goal or "", sticker and (w - MRP.SH(44)) or innerW)
	local h = pad + headH + MRP.SH(8) + titleH + MRP.SH(2)
		+ (tagH > 0 and (tagH + MRP.SH(4.5)) or 0)
		+ #lines * lineH + (barH > 0 and (MRP.SH(8) + barH) or 0) + pad

	 
	if MRP_HUD and MRP_HUD.TopLeftColumn then
		H.ObjectiveRect = H.ObjectiveRect or {}
		local rect = H.ObjectiveRect
		rect.x, rect.y, rect.w, rect.h = margin, y, w, h
		rect.visible, rect.frame = true, FrameNumber()
		MRP_HUD.TopLeftColumn.heist = rect
	end

	 
	if sticker then
		if MRP.Draw.InScreen and MRP.Draw.InScreen() then
			paintObjectiveSticker(o, a, x, y, w, tint, lines, titleH, lineH)
		else
			MRP.Draw.Screen(paintObjectiveSticker, o, a, x, y, w, tint, lines, titleH, lineH)
		end

		return
	end

	 
	if a > 0.6 then MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World) end

	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 236 * a))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, a))
	MRP.Draw.Clip(x, y, w, h, radius, MRP.Draw.Box, x, y, accent, h, MRP.Alpha(tint, 255 * a))

	 
	local iconBox = headH
	local iy = y + pad

	MRP.Draw.RoundedBox(textX, iy, iconBox, iconBox, MRP.SH(MRP.Radius.SM),
		MRP.Alpha(tint, 40 * a))
	MRP.Icon(o.icon or (robber and "bank" or "shield"), textX + MRP.SH(4), iy + MRP.SH(4), iconBox - MRP.SH(8),
		MRP.Alpha(tint, 255 * a))

	MRP.Draw.Text(o.header or "", MRP.Font.HudMicro,
		textX + iconBox + MRP.SH(4.5), iy + iconBox / 2,
		MRP.Alpha(MRP.Color.OverlaySoft, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	 
	 
	local left = math.max(0, (o.deadline or 0) - now)
	local urgent = left < 60
	local clock = MRP.Clock(left)
	local cw = MRP.TextWidth(clock, MRP.Font.HudStrong)
	local pillW = cw + MRP.SH(10) + MRP.SH(4.5) + MRP.SH(8) * 2
	local px = x + w - pad - pillW

	MRP.Draw.RoundedBox(px, iy, pillW, headH, headH / 2, MRP.Alpha(MRP.Color.OverlayRaise, 255 * a))

	if urgent then
		local beat = 0.55 + 0.45 * math.abs(math.sin(now * 3))

		MRP.Draw.RoundedBox(px, iy, pillW, headH, headH / 2, MRP.Alpha(MRP.Color.Danger, (30 + 40 * beat) * a))
	end

	local fg = MRP.Alpha(urgent and MRP.Color.Danger or MRP.Color.OverlayText, 255 * a)

	MRP.Icon("clock", px + MRP.SH(8), iy + (headH - MRP.SH(10)) / 2, MRP.SH(10), fg)
	MRP.Draw.Text(clock, MRP.Font.HudStrong, px + pillW - MRP.SH(8), iy + headH / 2, fg,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	 
	local ty = iy + headH + MRP.SH(8)

	MRP.Draw.Text(o.title or "", MRP.Font.HudTitle, textX, ty + titleH / 2,
		MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if steps > 0 and step > 0 then
		MRP.Draw.Text(("Étape %d/%d"):format(step, steps), MRP.Font.HudMicro, x + w - pad, ty + titleH / 2,
			MRP.Alpha(MRP.Color.OverlayMuted, 255 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local ly = ty + titleH + MRP.SH(2)

	 
	 
	if o.tag then
		local col = o.tag.color or tint
		local tw = MRP.TextWidth(o.tag.text, MRP.Font.HudMicro) + MRP.SH(8) * 2

		MRP.Draw.RoundedBox(textX, ly, tw, tagH, tagH / 2, MRP.Alpha(col, 46 * a))
		MRP.Draw.Text(o.tag.text, MRP.Font.HudMicro, textX + tw / 2, ly + tagH / 2,
			MRP.Alpha(col, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		ly = ly + tagH + MRP.SH(4.5)
	end

	for i, line in ipairs(lines) do
		MRP.Draw.Text(line, MRP.Font.HudText, textX, ly + (i - 1) * lineH + lineH / 2,
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if steps <= 0 then return end

	 
	 
	 
	 
	local by = ly + #lines * lineH + MRP.SH(8)
	local gap = MRP.SH(4.5)
	local segW = (innerW - gap * (steps - 1)) / steps
	local fresh = math.Clamp(1 - (now - (o.changedAt or 0)) / 1.5, 0, 1)

	for i = 1, steps do
		local sx = textX + (i - 1) * (segW + gap)

		MRP.Draw.RoundedBox(sx, by, segW, barH, barH / 2, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))

		if i < step then
			MRP.Draw.RoundedBox(sx, by, segW, barH, barH / 2, MRP.Alpha(tint, 255 * a))
		elseif i == step then
			local breathe = 0.45 + 0.35 * (0.5 + 0.5 * math.sin(now * 2.4))

			MRP.Draw.RoundedBox(sx, by, segW, barH, barH / 2, MRP.Alpha(tint, 255 * math.max(breathe, fresh) * a))
		end
	end
end

 
local bannerO = {}

local function drawBanner()
	local st, robber = banner.st, banner.robber

	if not st then return end

	local goals = robber and ROBBER_GOALS or POLICE_GOALS
	local o = bannerO

	o.robber = robber
	o.header = robber and "BRAQUAGE EN COURS" or "ALERTE BRAQUAGE"
	o.icon = robber and "bank" or "shield"
	o.title = H.PhaseLabel[st.phase] or ""
	if robber then
		o.goal, o.tag = robberGoal(st)
	else
		o.goal, o.tag = goals[st.phase] or "", nil
	end
	o.deadline = st.deadline
	o.step = stepIndex(st.phase)
	o.steps = #STEPS
	o.changedAt = banner.changedAt

	H.DrawObjective(o, banner.alpha)
end

 
local function updateBanner(st, robber, show)
	banner.alpha = MRP.Approach(banner.alpha, show and 1 or 0, MRP.Speed.Base)

	if not show then return end

	if banner.phase ~= st.phase then
		banner.phase = st.phase
		banner.changedAt = CurTime()
	end

	banner.st, banner.robber = st, robber
end

 
 
 

local bagAlpha = 0
local bagCard = {}    






local function drawBagHint()
	local wep = LocalPlayer():GetActiveWeapon()
	local holding = IsValid(wep) and wep:GetClass() == H.BagClass

	bagAlpha = MRP.Approach(bagAlpha, holding and 1 or 0, MRP.Speed.Fast)

	if bagAlpha < 0.01 or not holding then return end

	local a = bagAlpha
	local weight = wep:GetNW2Int("MRPHeistWeight", 0)
	local cap = math.max(1, wep:GetNW2Int("MRPHeistCap", H.BankBagCapacity()))
	local full = weight >= cap - (H.WeightCash - 1)

	 
	 
	if MRP.Sticker and MRP.Sticker.Card then
		local d = bagCard

		if d.weight ~= weight or d.cap ~= cap then
			d.weight, d.cap = weight, cap
			d.title = ("Sac de braquage, %d / %d"):format(weight, cap)
		end

		local summary = wep:GetNW2String("MRPHeistSummary", "")

		d.icon = "bag"
		d.tone = full and MRP.Color.Warning or MRP.Color.Primary
		d.sub = weight > 0 and summary ~= "" and summary or "Vide"
		d.frac = math.Clamp(weight / cap, 0, 1)
		d.fracCol = full and MRP.Color.Warning or MRP.Color.OverlayText
		d.hint = "Clic droit pour le poser"
		d.alpha = a

		local cw = MRP.SH(300)
		MRP.Sticker.Card("mrp_heist.bag", (ScrW() - cw) / 2, ScrH() - MRP.SH(89) - MRP.SH(84) + MRP.SH(6) * (1 - a), cw, d)
		return
	end

	local w, h = MRP.SH(222), MRP.SH(55)
	local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(89) + MRP.SH(6) * (1 - a)
	local pad = MRP.SH(8)
	local radius = MRP.SH(MRP.Radius.MD)
	local icon = MRP.SH(16)

	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 232 * a))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, a))

	MRP.Icon("bag", x + pad, y + pad, icon, MRP.Alpha(MRP.Color.OverlayText, 255 * a))
	MRP.Draw.Text("Sac de braquage", MRP.Font.HudStrong, x + pad + icon + MRP.SH(4.5),
		y + pad + icon / 2, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(("%d / %d"):format(weight, cap), MRP.Font.HudStrong, x + w - pad, y + pad + icon / 2,
		MRP.Alpha(full and MRP.Color.Warning or MRP.Color.OverlayMuted, 255 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local barY = y + pad + icon + MRP.SH(4.5)
	local barH = MRP.SH(4.5)
	local barW = w - pad * 2

	MRP.Draw.RoundedBox(x + pad, barY, barW, barH, barH / 2, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))

	 
	if weight > 0 then
		MRP.Draw.RoundedBox(x + pad, barY, math.max(barH, barW * math.Clamp(weight / cap, 0, 1)), barH, barH / 2,
			MRP.Alpha(full and MRP.Color.Warning or MRP.Color.OverlayText, 255 * a))
	end

	local summary = wep:GetNW2String("MRPHeistSummary", "")
	local line = (weight > 0 and summary ~= "" and summary or "Vide") .. ". Clic droit pour le poser"

	MRP.Draw.Text(line, MRP.Font.HudText, x + pad, barY + barH + MRP.SH(2),
		MRP.Alpha(MRP.Color.OverlayMuted, 255 * a))
end

 
 
 

local bankTxt = { m = -1 }

local function paintBankSticker(x, y, meters)
	local St = MRP.Sticker
	local d = MRP.SH(28)
	local age = St.Since("mrp_heist.bank")
	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4), wiggle)

	St.Icon("bank", x, y, d, MRP.Color.Danger)

	St.Pop(pushed)

	if bankTxt.m ~= meters then
		bankTxt.m = meters
		bankTxt.text = meters .. " m"
	end

	local font = MRP.Font.HudStrong
	local ph = MRP.SH(18)
	local pw = MRP.TextWidth(bankTxt.text, font) + MRP.SH(8) * 2
	local py = y + d / 2 + MRP.SH(6)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg)
	MRP.Draw.Text(bankTxt.text, font, math.Round(x), math.Round(py + ph / 2), MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	St.Text("Banque", MRP.Font.HudText, x, py + ph + MRP.SH(3), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

local bankShown = false

local function drawBankMarker(st)
	if not st.bank then return end

	local screen = (st.bank + Vector(0, 0, 60)):ToScreen()

	if not screen.visible then return end

	local dist = LocalPlayer():GetPos():Distance(st.bank)

	 
	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintBankSticker, screen.x, screen.y, math.floor(dist * 0.019))
		return
	end

	local size = MRP.SH(16)

	MRP.Icon("bank", screen.x - size / 2, screen.y - size / 2, size, MRP.Color.Danger)
	MRP.Draw.Text(("Banque, %d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText,
		screen.x, screen.y + size / 2 + MRP.SH(1.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

 
 
 

hook.Add("HUDPaint", "MRP_Heist.HUD", function()
	if not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	drawBagHint()

	local st = state()
	local active = st and H.IsActivePhase(st.phase)
	local robber = active and isRobber(st) or false
	 
	local police = active and isPolice() and CurTime() >= (st.policeAt or 0) or false

	updateBanner(st, robber, robber or police)
	drawBanner()

	 
	if police ~= bankShown then
		bankShown = police
		if police and MRP.Sticker then MRP.Sticker.Mark("mrp_heist.bank") end
	end

	if police then drawBankMarker(st) end
end)

 
 
 

















local waistBags = {}

local BAG_CENTER = Vector(0, 0, 8.5)    

local function bonePos(ply, name)
	local bone = ply:LookupBone(name)

	return bone and ply:GetBonePosition(bone) or nil
end

 
local function wornModel(ply, model, merge)
	local csm = waistBags[ply]

	if IsValid(csm) and csm.mrpModel == model then return csm end
	if IsValid(csm) then csm:Remove() end

	csm = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(csm) then return nil end

	csm:SetNoDraw(true)
	csm.mrpModel = model

	if merge then
		csm:SetParent(ply)
		csm:AddEffects(EF_BONEMERGE)
	end

	waistBags[ply] = csm

	return csm
end

 
local function drawFallback(ply)
	local pelvis = bonePos(ply, "ValveBiped.Bip01_Pelvis")
	if not pelvis then return end

	local csm = wornModel(ply, H.Models.bag, false)
	if not csm then return end

	local body = Angle(0, ply:GetRenderAngles().y, 0)
	local fwd, right, up = body:Forward(), body:Right(), body:Up()

	local ang = Angle(body.p, body.y, body.r)
	ang:RotateAroundAxis(ang:Right(), -25)
	ang:RotateAroundAxis(ang:Forward(), 20)

	local center = pelvis - fwd * 9 + right * 3 + up * 2

	csm:SetPos(center - LocalToWorld(BAG_CENTER, angle_zero, vector_origin, ang))
	csm:SetAngles(ang)
	csm:SetupBones()
	csm:DrawModel()
end

 
 
 
 
local drawingBag = false

local function drawWaistBag(ply)
	local wep = ply:GetActiveWeapon()
	local inHand = IsValid(wep) and wep:GetClass() == H.BagClass

	if not ply:GetNW2Bool("MRPHeistHasBag", false) or inHand or not ply:Alive() then return end

	local model = ply:GetNW2Bool("MRPHeistBagFull", false) and H.Models.bagWorn or H.Models.bagWornEmpty

	if not util.IsValidModel(model) then return drawFallback(ply) end

	local csm = wornModel(ply, model, true)
	if not csm then return end

	 
	 
	if csm:GetParent() ~= ply then
		csm:SetParent(ply)
		csm:AddEffects(EF_BONEMERGE)
	end

	csm:DrawModel()
end

hook.Add("PostPlayerDraw", "MRP_Heist.WaistBag", function(ply)
	if drawingBag then return end

	drawingBag = true
	local ok, err = pcall(drawWaistBag, ply)
	drawingBag = false

	if not ok then ErrorNoHalt("[mrp_heist] sac porte : " .. tostring(err) .. "\n") end
end)

timer.Create("MRP_Heist.WaistBagGC", 2, 0, function()
	for ply, csm in pairs(waistBags) do
		if not IsValid(ply) or not ply:GetNW2Bool("MRPHeistHasBag", false) then
			if IsValid(csm) then csm:Remove() end
			waistBags[ply] = nil
		end
	end
end)

 
 
 












 
local ring

 

 
 
 
 
local function gradientArc(cx, cy, radius, thick, a0, a1, grad, alpha)
	local span = a1 - a0
	if span <= 0.5 then return end

	local steps = math.max(2, math.ceil(span / 12))

	for i = 0, steps - 1 do
		local s0 = a0 + span * i / steps
		local s1 = a0 + span * (i + 1) / steps + 0.6    

		MRP.Draw.Arc(cx, cy, radius, thick, s0, math.min(s1, a1),
			MRP.Alpha(MRP.GradColor(grad, i / math.max(1, steps - 1)), 255 * alpha))
	end
end

 
 
 
local function keyName()
	return MRP.Keys and MRP.Keys.Bind("+use") or "E"
end

local function keycapWidth(size)
	local St = MRP.Sticker
	local name = keyName()

	if St and St.Key then
		return MRP.TextWidth(name, MRP.Font.HudStrong) + MRP.SH(6) * 2
	end

	return math.max(size, MRP.TextWidth(name, MRP.Font.HudTitle) + MRP.SH(6) * 2)
end

local function keycap(cx, cy, size, alpha, dim, on)
	local St = MRP.Sticker
	local name = keyName()

	if St and St.Key then
		local w = MRP.TextWidth(name, MRP.Font.HudStrong) + MRP.SH(6) * 2
		St.Key(name, cx - w / 2, cy, on ~= nil, on, dim and alpha * 0.5 or alpha)
		return
	end

	local r = MRP.SH(MRP.Radius.SM)
	local w = keycapWidth(size)

	MRP.Draw.RoundedBox(cx - w / 2, cy - size / 2, w, size, r,
		MRP.Alpha(MRP.Color.OverlayBg, 240 * alpha))
	MRP.Draw.Outline(cx - w / 2, cy - size / 2, w, size, r, MRP.SH(MRP.Stroke.Thin),
		MRP.Alpha(dim and MRP.Color.OverlayMuted or MRP.Color.OverlayText, 200 * alpha))
	MRP.Draw.Text(name, MRP.Font.HudTitle, cx, cy,
		MRP.Alpha(dim and MRP.Color.OverlayMuted or MRP.Color.OverlayText, 255 * alpha),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
H.UI = H.UI or {}
H.UI.GradientArc = gradientArc
H.UI.Keycap = keycap
H.UI.KeycapWidth = keycapWidth

 

hook.Add("HUDPaint", "MRP_Heist.Hold", function()
	if not MRP.HoldRing then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	ring = ring or MRP.HoldRing.New()

	local label = ply:GetNW2String("MRPHeistHoldLabel", "")
	local startT = ply:GetNW2Float("MRPHeistHoldStart", 0)
	local endT = ply:GetNW2Float("MRPHeistHoldEnd", 0)

	MRP.HoldRing.Paint(ring, label ~= "", startT, endT, label)
end)












local GHOST_NEAR = 600     
local drillGhost

local function freeDrillNear(pos)
	for _, d in ipairs(ents.FindByClass("mrp_heist_drill")) do
		if IsValid(d) and not d:GetMounted() and not d:IsDormant()
			and d:GetPos():DistToSqr(pos) < GHOST_NEAR * GHOST_NEAR then
			return d
		end
	end
end

 
function H.DrillGhost()
	local st = state()
	local pos, ang = st and st.drillPos, st and st.drillAng

	if not (isvector(pos) and isangle(ang)) then return nil end
	if LocalPlayer():GetPos():DistToSqr(pos) > GHOST_NEAR * GHOST_NEAR then return nil end

	local drill = freeDrillNear(pos)
	if not drill then return nil end

	return pos, ang, st.phase == H.PHASE_DRILL, drill
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Heist.DrillGhost", function(_, skybox)
	if skybox then return end

	local pos, ang, ready = H.DrillGhost()

	if not pos then
		if IsValid(drillGhost) then drillGhost:SetNoDraw(true) end
		return
	end

	if not IsValid(drillGhost) then
		drillGhost = ClientsideModel(H.Models.drill, RENDERGROUP_TRANSLUCENT)
		if not IsValid(drillGhost) then return end
		drillGhost:SetNoDraw(true)
	end

	drillGhost:SetPos(pos)
	drillGhost:SetAngles(ang)
	drillGhost:SetupBones()

	local col = ready and MRP.Color.Accent or MRP.Color.Danger
	local pulse = 0.35 + 0.15 * math.sin(RealTime() * 4)

	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(pulse)
	render.SuppressEngineLighting(true)
	drillGhost:DrawModel()
	render.SuppressEngineLighting(false)
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
end)

