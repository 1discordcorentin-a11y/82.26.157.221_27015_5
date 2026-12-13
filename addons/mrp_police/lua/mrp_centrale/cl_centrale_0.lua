-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_centrale/cl_centrale.lua















local C = MRP_Centrale

local cvVolume = CreateClientConVar("mrp_centrale_volume", "1", true, false, "Volume de la centrale radio (0 à 1)", 0, 1)
 
local cvVoix = CreateClientConVar("mrp_centrale_voix", "1", true, false, "Voix et bips de la centrale radio", 0, 1)

C.Derniere = C.Derniere or nil      
local cur = nil                     

 
 
 

if MRP.Keys then
	MRP.Keys.Register({
		id = "centrale_gps", group = "Radio", order = 40,
		label = "Aller à la dernière annonce",
		help = "Pose l'adresse annoncée par la centrale sur le GPS du téléphone",
		convar = "mrp_centrale_key_gps",
	})
end

local function options()
	if not (MRP_Pause and MRP_Pause.AddOption) then return end

	 
	 
	MRP_Pause.AddOption({
		id = "centrale_voix", section = "son", convar = "mrp_centrale_voix", order = 60,
		label = "Voix de la centrale",
		help = "Annonces radio de la police. Coupée, il ne reste que le sous-titre.",
	})

	MRP_Pause.AddOption({
		id = "centrale_volume", section = "son", convar = "mrp_centrale_volume", order = 61,
		kind = "slider", percent = true, min = 0, max = 100,
		label = "Volume de la centrale",
	})
end

options()
hook.Add("InitPostEntity", "MRP_Centrale.Options", options)

 
 
 

local function arreter(a)
	if not a then return end
	a.fini = true
	for _, ch in pairs(a.canaux or {}) do
		if IsValid(ch) then ch:Stop() end
	end
	timer.Remove("MRP_Centrale.Suite")
	if MRP_Talkie and MRP_Talkie.SetVirtual then MRP_Talkie.SetVirtual("centrale", nil) end
end

local function jouerSuite(a, i)
	if a.fini or a ~= cur then return end

	local id = a.frags[i]
	if not id then
		timer.Create("MRP_Centrale.Suite", 0.15, 1, function() arreter(a) end)
		return
	end

	local ch = a.canaux[id]
	if not IsValid(ch) then return jouerSuite(a, i + 1) end

	ch:SetVolume(math.Clamp(cvVolume:GetFloat(), 0, 1))
	ch:Play()

	 
	local len = math.max(0.05, (ch:GetLength() or 0.5) - 0.02)
	timer.Create("MRP_Centrale.Suite", len, 1, function() jouerSuite(a, i + 1) end)
end

local function demarrer(a)
	if a.fini or a.parti or a ~= cur then return end
	a.parti = true
	jouerSuite(a, 1)
end

local function lancer(a)
	if cur then arreter(cur) end
	cur = a
	a.canaux = {}
	a.debut = RealTime()

	local muet = not cvVoix:GetBool()

	if not muet and MRP_Talkie and MRP_Talkie.SetVirtual then
		MRP_Talkie.SetVirtual("centrale", {
			name = "Centrale", sub = a.titre,
			col = a.prio >= 3 and MRP.Color.Danger or MRP.Color.Primary,
		})
	end

	 
	 
	if muet or #a.frags == 0 then
		timer.Create("MRP_Centrale.Suite", math.max(2, a.duree), 1, function() arreter(a) end)
		return
	end

	local base = tostring(MRP.Settings.Get(C.ID, "voix_url") or "")
	if not string.match(base, "^https://") then
		timer.Create("MRP_Centrale.Suite", math.max(2, a.duree), 1, function() arreter(a) end)
		return
	end

	local attendus = #a.frags

	for _, id in ipairs(a.frags) do
		sound.PlayURL(base .. id .. ".ogg", "noplay noblock", function(ch)
			if a.fini or a ~= cur then
				if IsValid(ch) then ch:Stop() end
				return
			end

			if IsValid(ch) then a.canaux[id] = ch end
			attendus = attendus - 1

			 
			if attendus <= 0 then
				timer.Simple(math.max(0, 0.3 - (RealTime() - a.debut)), function() demarrer(a) end)
			end
		end)
	end

	 
	timer.Simple(2.5, function() demarrer(a) end)
end

 
C.Jouer = lancer

net.Receive(C.NetAnnonce, function()
	local a = {}
	a.id = net.ReadUInt(16)
	a.type = MRP.Net.ReadString(16)
	a.prio = net.ReadUInt(2)
	a.titre = MRP.Net.ReadString(64)
	a.texte = MRP.Net.ReadString(160)
	a.pos = net.ReadVector()
	a.duree = math.Clamp(net.ReadFloat(), 1, 30)

	a.frags = {}
	for _ = 1, net.ReadUInt(5) do
		local id = MRP.Net.ReadString(48)
		if C.FragValide(id) then a.frags[#a.frags + 1] = id end
	end

	a.recu = RealTime()
	C.Derniere = { pos = a.pos, titre = a.titre, texte = a.texte }

	lancer(a)
end)

 
 
 

local appui = false

hook.Add("Think", "MRP_Centrale.Touche", function()
	local code = MRP.Keys and MRP.Keys.Get("centrale_gps") or 0
	if code <= 0 then return end

	local libre = not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()
	local bas = libre and input.IsButtonDown(code)

	if bas and not appui then
		local d = C.Derniere
		local Ph = MRP_Phone
		if d and Ph and Ph.SetWaypoint then
			Ph.SetWaypoint(d.pos, d.texte, "centrale", { job = true })
			MRP.Notify({ title = "Centrale", text = d.texte .. " : posé sur le GPS", kind = "info", icon = "mic", life = 4 })
		elseif not d then
			MRP.Notify({ title = "Centrale", text = "Aucune annonce reçue pour l'instant", kind = "info", icon = "mic", life = 3 })
		end
	end

	appui = bas
end)

 
 
 

local alpha = 0

hook.Add("HUDPaint", "MRP_Centrale.SousTitre", function()
	local a = cur
	local visible = a ~= nil and not a.fini or (a and RealTime() - a.recu < a.duree + 1.5)

	alpha = MRP.Approach(alpha, visible and 1 or 0, visible and MRP.Speed.Base or MRP.Speed.Fast)
	if alpha < 0.01 or not a then return end

	local rect = MRP_HUD and MRP_HUD.ClockRect
	local cx = ScrW() / 2
	local y = (rect and rect.visible and rect.h > 0) and (rect.y + rect.h + MRP.SH(MRP.Space.SM)) or MRP.SH(24)

	local St = MRP.Sticker
	local f1, f2 = MRP.Font.HudMicro, MRP.Font.HudText
	local accent = a.prio >= 3 and MRP.Color.Danger or MRP.Color.Primary

	 
	local etiquette = MRP.Upper("Centrale")
	local pw = MRP.TextWidth(etiquette, f1) + MRP.SH(MRP.Space.SM) * 2
	local ph = MRP.SH(16)
	local titre = a.titre .. "  |  Code " .. a.prio
	local tw = MRP.TextWidth(titre, f1)
	local gap = MRP.SH(MRP.Space.XS)
	local x0 = math.Round(cx - (pw + gap + tw) / 2)

	if St and St.Pill and St.Text then
		St.Pill(x0, y, pw, ph, accent, alpha)
		draw.SimpleText(etiquette, f1, math.Round(x0 + pw / 2), math.Round(y + ph / 2), MRP.Fade(St.InkOn(accent), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		St.Text(titre, f1, x0 + pw + gap, y + ph / 2, MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Text(a.texte, f2, cx, y + ph + MRP.SH(MRP.Space.XS), MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	else
		MRP.Draw.RoundedBox(x0, y, pw, ph, ph / 2, MRP.Fade(accent, alpha))
		draw.SimpleText(etiquette, f1, math.Round(x0 + pw / 2), math.Round(y + ph / 2), MRP.Fade(MRP.Color.OverlayInk, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(titre, f1, x0 + pw + gap, y + ph / 2, MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(a.texte, f2, cx, y + ph + MRP.SH(MRP.Space.XS), MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end)

 
 
 

local fenetre

net.Receive(C.NetListe, function()
	local titre = MRP.Net.ReadString(64)
	local sous = MRP.Net.ReadString(160)
	local lignes = MRP.Net.ReadTable(60000)
	if not istable(lignes) then return end

	if IsValid(fenetre) then fenetre:Close() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(titre)
	frame:SetSubtitle(sous)
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.3, 0.6, 460, 360, 620, 820)
	fenetre = frame

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	for _, r in ipairs(lignes) do
		local row = scroll:Add("MRPPanel")
		row:Dock(TOP)
		row:SetTall(MRP.S(44))
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

		local base = row.Paint
		row.Paint = function(self, w, h)
			if base then base(self, w, h) end
			local pad = MRP.S(MRP.Space.MD)
			draw.SimpleText(tostring(r.texte or ""), MRP.Font.Body, pad, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(tostring(r.id or ""), MRP.Font.Small, w - pad, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	frame:Open()
end)

