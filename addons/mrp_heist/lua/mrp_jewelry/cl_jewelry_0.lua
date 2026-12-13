-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_jewelry/cl_jewelry.lua

















MRP_Jewelry = MRP_Jewelry or {}

local J = MRP_Jewelry
local H = MRP_Heist

 
 
 

H.RegisterGameLook(J.GAME_LOCK,  { label = "CROCHETAGE", title = "Crocheter la serrure",   icon = "key",     grad = "Brand",   tint = "Accent", unit = "Goupille" })
H.RegisterGameLook(J.GAME_ALARM, { label = "ALARME",     title = "Pirater l'alarme",      icon = "shield",  grad = "Brand",   tint = "Accent" })
H.RegisterGameLook(J.GAME_GLASS, { label = "COUPE-VERRE", title = "Découper le verre",     icon = "sparkle", grad = "Brand",   tint = "Accent", unit = "Passe" })
H.RegisterGameLook(J.GAME_LASER, { label = "LASERS",     title = "Franchir les faisceaux", icon = "warning", grad = "Danger",  tint = "Danger", unit = "Faisceau" })

 
 
 

local crew = nil           
local crewChangedAt = 0

net.Receive("mrp_jewelry.Crew", function()
	if not net.ReadBool() then
		crew = nil
		return
	end

	local t = util.JSONToTable(net.ReadString() or "")

	if istable(t) then
		if not crew or crew.disarmed ~= t.disarmed or crew.siren ~= t.siren or crew.clerkHeld ~= t.clerkHeld then
			crewChangedAt = CurTime()
		end

		crew = t
	end
end)

local function public()
	return MRP.Sync and MRP.Sync.Get(J.SYNC) or nil
end

local function isPolice()
	local ply = LocalPlayer()

	return ply.isCP ~= nil and ply:isCP()
end

 
 
 

 
local function crewObjective(c)
	local o = {
		robber = true,
		header = "BRAQUAGE EN COURS",
		icon = "sparkle",
		deadline = c.deadline,
		steps = 0,
		changedAt = crewChangedAt,
	}

	local sell = c.filled and " Puis revendez au receleur avant la fin du temps, en restant groupés : la vente se partage entre ceux qui sont là." or ""

	if c.siren then
		o.title = "L'alarme hurle"
		o.goal = "La police arrive. Raflez ce que vous pouvez et partez." .. sell
		o.tag = { text = "Sirène", color = MRP.Color.Danger }
	elseif c.night and not c.disarmed then
		o.title = "Infiltration"
		o.goal = "Restez hors du champ des caméras et piratez l'alarme (boîtier de piratage en main)." .. sell
		o.tag = { text = "Alarme armée", color = MRP.Color.Warning }
	elseif c.night then
		o.title = "Système désarmé"
		o.goal = (c.prestigeLocked and "Coupe-verre en main, découpez les vitrines en silence." or
			"Coupe-verre en main, découpez les vitrines en silence. Vitrine de prestige : passez entre les lasers sans en toucher trois.") .. sell
		o.tag = { text = "Caméras aveugles", color = MRP.Color.Success }
	elseif c.clerkHidden then
		o.title = "À la brutale"
		o.goal = J.Clerk().Le .. " s'est caché" .. J.Clerk().e .. " : la police est sans doute prévenue. Faites vite." .. sell
		o.tag = { text = "Alarme silencieuse", color = MRP.Color.Danger }
	else
		o.title = "À la brutale"
		local w = J.Clerk()
		o.goal = (c.clerkHeld and ("Gardez " .. w.le .. " en joue et videz les vitrines.") or
			("Tenez " .. w.le .. " en joue, ou " .. w.il .. " donnera l'alarme.")) .. sell
		o.tag = c.clerkHeld and { text = w.Nom .. " tenu" .. w.e, color = MRP.Color.Success }
			or { text = w.Nom .. " libre", color = MRP.Color.Danger }
	end

	 
	 
	if c.filmed then o.goal = o.goal .. " Votre visage a été vu : vous serez recherché." end

	 
	if c.neighborsAt and not c.siren then
		local left = math.max(0, math.ceil(c.neighborsAt - CurTime()))

		if left > 0 then
			o.tag = { text = ("Voisins alertés : appel dans %d s"):format(left), color = MRP.Color.Danger }
		end
	end

	return o
end

local POLICE_TITLE = {
	clerk     = "Alarme silencieuse",
	panic     = "Appel du bijoutier",
	alarm     = "Intrusion détectée",
	camera    = "Intrusion filmée",
	neighbors = "Appel de riverains",
	ink       = "Sac piégé",
}

local function policeObjective(p)
	return {
		robber = false,
		header = "ALERTE BIJOUTERIE",
		icon = "shield",
		title = POLICE_TITLE[p.alertBy] or "Braquage en cours",
		goal = "Rendez-vous à la bijouterie. Arrêtez les porteurs de sacs : les bijoux saisis reviennent à leur propriétaire.",
		deadline = p.deadline,
		steps = 0,
		tag = p.siren and { text = "Sirène", color = MRP.Color.Danger } or nil,
	}
end

local panel = { alpha = 0, o = nil }

 
 
 







local shopRec, inkRec = { label = "Bijouterie" }, { label = "Sac piégé" }

local function markerSticker(rec, x, y, icon, tone, meters)
	local St = MRP.Sticker
	local now = RealTime()

	if not rec.seen or now - rec.seen > 0.5 then rec.shownAt = now end
	rec.seen = now

	local age = now - rec.shownAt
	local d = MRP.SH(28)
	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4), wiggle)

	St.Icon(icon, x, y, d, tone)

	St.Pop(pushed)

	if rec.m ~= meters then
		rec.m = meters
		rec.text = meters .. " m"
	end

	local font = MRP.Font.HudStrong
	local ph = MRP.SH(18)
	local pw = MRP.TextWidth(rec.text, font) + MRP.SH(8) * 2
	local py = y + d / 2 + MRP.SH(6)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg)
	MRP.Draw.Text(rec.text, font, math.Round(x), math.Round(py + ph / 2), MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	St.Text(rec.label, MRP.Font.HudText, x, py + ph + MRP.SH(3), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

local function drawShopMarker(pos)
	local screen = (pos + Vector(0, 0, 60)):ToScreen()

	if not screen.visible then return end

	local dist = LocalPlayer():GetPos():Distance(pos)

	if MRP.Sticker then
		markerSticker(shopRec, screen.x, screen.y, "sparkle", MRP.Color.Danger, math.floor(dist * 0.019))
		return
	end

	local size = MRP.SH(16)

	MRP.Icon("sparkle", screen.x - size / 2, screen.y - size / 2, size, MRP.Color.Danger)
	MRP.Draw.Text(("Bijouterie, %d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText,
		screen.x, screen.y + size / 2 + MRP.SH(1.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

 
local function drawInkMarker(p)
	if not p.inkPos or not p.inkAt or CurTime() - p.inkAt > 90 then return end

	local screen = (p.inkPos + Vector(0, 0, 40)):ToScreen()
	if not screen.visible then return end

	local dist = LocalPlayer():GetPos():Distance(p.inkPos)

	if MRP.Sticker then
		markerSticker(inkRec, screen.x, screen.y, "warning", MRP.Color.Info, math.floor(dist * 0.019))
		return
	end

	local size = MRP.SH(15)

	MRP.Icon("warning", screen.x - size / 2, screen.y - size / 2, size, MRP.Color.Info)
	MRP.Draw.Text(("Sac piégé, %d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText,
		screen.x, screen.y + size / 2 + MRP.SH(1.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

 
 
 







local function inked(ply)
	return ply:GetNW2Float("MRPJewelInkUntil", 0) > CurTime()
end

hook.Add("PrePlayerDraw", "MRP_Jewelry.Ink", function(ply)
	if inked(ply) then
		local t = J.InkTint
		render.SetColorModulation(t.x, t.y, t.z)
	end
end)

hook.Add("PostPlayerDraw", "MRP_Jewelry.Ink", function(ply)
	if inked(ply) then render.SetColorModulation(1, 1, 1) end
end)

local lastInk = {}

local function burst(ply)
	local emitter = ParticleEmitter(ply:GetPos())
	if not emitter then return end

	local c = J.Look.ink

	for _ = 1, 28 do
		local p = emitter:Add(J.InkParticle, ply:GetPos() + Vector(0, 0, math.Rand(20, 50)))

		if p then
			p:SetVelocity(VectorRand() * math.Rand(40, 120) + Vector(0, 0, 30))
			p:SetDieTime(math.Rand(2.5, 4.5))
			p:SetStartAlpha(200)
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(8, 16))
			p:SetEndSize(math.Rand(40, 70))
			p:SetRoll(math.Rand(0, 360))
			p:SetColor(c.r, c.g, c.b)
			p:SetAirResistance(60)
		end
	end

	emitter:Finish()
end

timer.Create("MRP_Jewelry.InkWatch", 0.2, 0, function()
	for _, ply in ipairs(player.GetAll()) do
		local untilT = ply:GetNW2Float("MRPJewelInkUntil", 0)

		if untilT > (lastInk[ply] or 0) + 1 and untilT > CurTime() then burst(ply) end

		lastInk[ply] = untilT
	end
end)

local inkSeen = 0

local function drawOwnInk()
	local me = LocalPlayer()
	local untilT = me:GetNW2Float("MRPJewelInkUntil", 0)
	local left = untilT - CurTime()

	if left <= 0 then return end

	 
	if untilT ~= inkSeen then
		inkSeen = untilT
		if MRP.Sticker then MRP.Sticker.Mark("mrp_jewelry.ink") end
	end

	local text = ("Taché d'encre, %s"):format(MRP.Clock(left))
	 
	local H = MRP_Heist
	local ph = MRP.SH(H and H.PillHeight or 19)
	local icon = MRP.SH(10)
	local pad = MRP.SH(8)
	local pw = MRP.TextWidth(text, MRP.Font.HudStrong) + icon + MRP.SH(4.5) + pad * 2
	 
	 
	local x, y

	if MRP_HUD and MRP_HUD.Slot then
		x, y = MRP_HUD.Slot("bijouterie", 60, pw, ph)
	else
		y = H and H.TopPillY and H.TopPillY() or MRP.SH(MRP.Space.MD)

		if H and H.IsMasked and H.IsMasked(me) and me:Alive() then y = y + ph + MRP.SH(MRP.Space.XS) end

		x = (ScrW() - pw) / 2
	end

	 
	local St = MRP.Sticker

	if St and St.Pill then
		local pushed = St.Push(x + pw / 2, y + ph / 2, 1 + 0.3 * St.Bounce(St.Since("mrp_jewelry.ink"), 0.35))

		St.Pill(x, y, pw, ph, MRP.Color.OverlayBg)
		MRP.Icon("warning", x + pad, y + (ph - icon) / 2, icon, MRP.Color.Info)
		MRP.Draw.Text(text, MRP.Font.HudStrong, math.Round(x + pw - pad), math.Round(y + ph / 2),
			MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	MRP.Draw.RoundedBox(x, y, pw, ph, ph / 2, MRP.Alpha(MRP.Color.OverlayBg, 220))
	MRP.Draw.Outline(x, y, pw, ph, ph / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Icon("warning", x + pad, y + (ph - icon) / 2, icon, MRP.Color.Info)
	MRP.Draw.Text(text, MRP.Font.HudStrong, x + pw - pad, y + ph / 2,
		MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

 
 
 







local eyeAlpha = 0
local eyeDanger = false
local eyeShown = 0    

local function drawEye()
	 
	 
	local target = LocalPlayer():GetNW2Float("MRPJewelSeen", 0)

	eyeShown = eyeShown + (target - eyeShown) * math.min(1, FrameTime() * 7)
	if math.abs(target - eyeShown) < 0.002 then eyeShown = target end

	local seen = eyeShown

	eyeAlpha = MRP.Approach(eyeAlpha, (target > 0 or seen > 0.01) and 1 or 0, MRP.Speed.Fast)

	if eyeAlpha < 0.01 then return end

	local a = eyeAlpha
	 
	 
	 
	local w, h = MRP.SH(124), MRP.SH(25)
	local x, y = (ScrW() - w) / 2, ScrH() / 2 + MRP.SH(68)
	local pad = MRP.SH(4.5)
	local icon = MRP.SH(13)
	local danger = seen > 0.6
	local tint = danger and MRP.Color.Danger or MRP.Color.Warning

	 
	 
	local St = MRP.Sticker

	if St and St.Bar then
		if danger ~= eyeDanger then
			eyeDanger = danger
			if danger then St.Mark("mrp_jewelry.eye") end
		end

		local d = MRP.SH(26)
		local icx, icy = x + d / 2, y + h / 2
		local age = St.Since("mrp_jewelry.eye")
		local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
		local pushed = St.Push(icx, icy, 1 + 0.4 * St.Bounce(age, 0.35), wiggle)

		St.Icon("eye", icx, icy, d, tint, a)

		St.Pop(pushed)

		local bx = x + d + MRP.SH(8)
		St.Bar(bx, icy - MRP.SH(5), x + w - bx, MRP.SH(10), seen, tint, a)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.OverlayBg, 230 * a))
	MRP.Icon("eye", x + pad + MRP.SH(3), y + (h - icon) / 2, icon, MRP.Alpha(tint, 255 * a))

	local bx = x + pad + icon + MRP.SH(8)
	local bw = w - (bx - x) - pad - MRP.SH(6)
	local bh = MRP.SH(4.5)
	local by = y + (h - bh) / 2

	MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Alpha(MRP.Color.OverlayTrack, 255 * a))

	 
	if seen > 0 then
		MRP.Draw.RoundedBox(bx, by, math.max(bh, bw * seen), bh, bh / 2, MRP.Alpha(tint, 255 * a))
	end
end

 
 
 

local function paintJewelry()
	local p = public()
	local o

	if crew then
		o = crewObjective(crew)
	elseif p and p.alerted and isPolice() then
		o = policeObjective(p)
	end

	panel.alpha = MRP.Approach(panel.alpha, o and 1 or 0, MRP.Speed.Base)
	if o then panel.o = o end

	if panel.o and H.DrawObjective then H.DrawObjective(panel.o, panel.alpha) end

	if p and p.alerted and p.shop and isPolice() then drawShopMarker(p.shop) end
	if p and p.alerted and isPolice() then drawInkMarker(p) end

	drawEye()
	drawOwnInk()
end

hook.Add("HUDPaint", "MRP_Jewelry.HUD", function()
	if not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintJewelry)
	else
		paintJewelry()
	end
end)

 
 
 



















J.ToolHand = "ValveBiped.Bip01_R_Hand"

function J.ToolViewPosition(wep, pos, ang)
	local o = wep.MRPViewOffset
	if not o then return pos, ang end

	return pos + ang:Forward() * o.x - ang:Right() * o.y + ang:Up() * o.z, ang
end

 
 
 
function J.DrawToolInHand(wep, ent, offsetPos, offsetAng)
	local bone = ent:LookupBone(J.ToolHand)
	local matrix = bone and ent:GetBoneMatrix(bone)
	if not matrix then return false end

	if not IsValid(wep.mrpToolModel) then
		wep.mrpToolModel = ClientsideModel(wep.WorldModel, RENDERGROUP_OPAQUE)
		if not IsValid(wep.mrpToolModel) then return false end
		wep.mrpToolModel:SetNoDraw(true)
	end

	local model = wep.mrpToolModel
	local pos, ang = LocalToWorld(offsetPos, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

	model:SetPos(pos)
	model:SetAngles(ang)
	model:SetupBones()
	model:DrawModel()

	return true
end

 
 
 
 
function J.DrawToolView(wep, vm, offsetPos, offsetAng)
	if not IsValid(vm) then return end

	vm:SetupBones()

	local hands = LocalPlayer():GetHands()

	if IsValid(hands) then
		hands:SetupBones()
		hands:DrawModel()
	end

	J.DrawToolInHand(wep, vm, offsetPos, offsetAng)
end

 
 
 

 
 
function J.AdminRequest(action)
	net.Start(J.AdminNet)
	MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

local adminFrame

local function openStatus(st)
	if IsValid(adminFrame) then adminFrame:Remove() end

	adminFrame = vgui.Create("MRPFrame")
	adminFrame:SetTitle("État du braquage")
	adminFrame:SetSubtitle("Bijouterie - " .. game.GetMap())
	adminFrame:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 820)
	adminFrame:Open()

	local scroll = vgui.Create("MRPScrollPanel", adminFrame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	local function section(text)
		local t = scroll:Add("MRPSectionTitle")
		t:Dock(TOP)
		t:SetText(text)
		t:SetTall(MRP.S(28))
	end

	local function row(label, meta, tone, icon)
		local r = scroll:Add("MRPListItem")
		r:Dock(TOP)
		r:SetLabel(label)
		r:SetMeta(meta)
		if tone then r:SetMetaColor(MRP.Color[tone]) end
		if icon then r:SetIcon(icon) end
		return r
	end

	section("Boutique")
	row("Ouverture", st.open and "Ouverte" or "Fermée", st.open and "Success" or nil, "home")
	if st.hours then row("Horaires", st.hours, nil, "clock") end
	row("Alarme", st.armed and "Armée" or "Non armée", st.armed and "Success" or "Warning", "shield")
	row("Receleur", ("Paie %d %% de la valeur"):format(st.market or 0), nil, "money")
	row("Recharge", (st.cooldown or 0) > 0 and MRP.FormatDuration(st.cooldown) or "Aucune",
		(st.cooldown or 0) > 0 and "Warning" or "Success", "clock")

	section("Braquage")
	if st.phase == "active" then
		row("En cours", st.id or "?", "Danger", "warning")
		row("Temps restant", MRP.FormatDuration(st.left or 0), nil, "clock")
		row("Moment", st.night and "De nuit" or "De jour")
		row("Alarme du braquage", st.disarmed and "Désarmée" or "En service", st.disarmed and "Warning" or nil)
		row("Police", st.alerted and ("Prévenue (" .. (st.alertBy or "?") .. ")") or "Pas prévenue",
			st.alerted and "Danger" or nil)

		for _, name in ipairs(st.robbers or {}) do row("Braqueur", name, nil, "user") end
		for _, b in ipairs(st.bags or {}) do
			row(("Sac %d : %s"):format(b.uid, b.pieces), MRP.Money(b.value) .. " - " .. b.state, nil, "bag")
		end
	else
		row("État", st.phase == "cooldown" and "Remise en état" or "Au repos", nil, "check")
	end

	section("Points posés")
	for _, p in ipairs(st.points or {}) do
		row(p.label, ("%d / %d"):format(p.n, p.max), p.n == 0 and "Warning" or nil)
	end

	if #(st.missing or {}) > 0 then
		row("Il manque", table.concat(st.missing, ", "), "Danger", "warning")
	else
		row("Pose", "Complète", "Success", "check")
	end

	 
	local bar = vgui.Create("MRPRow", adminFrame.Body)
	bar:Dock(BOTTOM)
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	bar:SetAlign("right")

	local refresh = bar:Add("MRPButton")
	refresh:SetVariant("ghost")
	refresh:SetLabel("Actualiser")
	refresh:SizeToLabel()
	refresh.DoClick = function() J.AdminRequest("status") end

	local reset = bar:Add("MRPButton")
	reset:SetVariant("danger")
	reset:SetLabel("Remettre à zéro")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP.Confirm("Remettre la bijouterie à zéro ?",
			"Le braquage en cours s'arrête, la boutique est remise en état et la recharge effacée.",
			function() J.AdminRequest("reset") end, { confirmLabel = "Remettre à zéro", variant = "danger" })
	end

	bar:SetTall(reset:GetTall())
end

net.Receive(J.AdminNet, function()
	local st = MRP.Net.ReadTable(32000)
	if istable(st) then openStatus(st) end
end)

