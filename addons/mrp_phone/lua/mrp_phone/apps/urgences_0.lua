-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/urgences.lua

















local P = MRP_Phone

local app = P.RegisterApp("urgences", {
	name = "Urgences",
	icon = "warning",
	accent = "corail",
	order = 15,
	desc = "Appeler la police, un médecin, les pompiers ou un dépanneur, et, en service, recevoir les appels.",
	rates = { call = 2, take = 0.5, close = 0.5, cancel = 1, talk = 1, talks = 0.3 },
})














local SOS_DEPART = {
	{ key = "police", actif = true, nom = "Police", icone = "shield", couleur = "azur", droit = "police", metiers = "",
	  delai = 45, aide = "Agression, vol, braquage, accident." },
	{ key = "medic", actif = true, nom = "Médecins", icone = "medkit", couleur = "framboise", droit = "", metiers = "medic, chefems",
	  delai = 45, aide = "Blessé, malaise, personne à terre." },
	 
	 
	{ key = "pompiers", actif = true, nom = "Pompiers", icone = "warning", couleur = "corail", droit = "", metiers = "pompier, chefrfd",
	  delai = 45, aide = "Incendie, fumée, véhicule en feu." },
}

MRP.Settings.Register("mrp_phone", {
	key = "sos_services", type = "rows", default = SOS_DEPART, depart = true, maxrows = 12, maxkey = 16, lowerkey = true,
	label = "Urgences : les services",
	help = "Un bouton par service actif dans l'application Urgences. Reçoivent les appels : les policiers en service "
		.. "(Métiers > Droits des métiers) si « Qui répond » le dit, sinon les métiers cochés. Délai : entre deux appels "
		.. "d'un même joueur. Un nouveau service se crée en saisissant son identifiant (depanneur, maire...).",
	addlabel = "Ajouter un service…",
	allowfree = true,
	keylabel = "… ou saisir l'identifiant d'un nouveau service, puis Entrée",
	options = CLIENT and function()
		local out = {}
		for _, r in ipairs(SOS_DEPART) do out[#out + 1] = { value = r.key, label = r.nom } end
		return out
	end or nil,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
		{ key = "nom", label = "Nom", type = "text", maxlen = 24, default = "" },
		{ key = "icone", label = "Icône", type = "choice", default = "warning", choices = function()
			 
			local out = {}
			for name in SortedPairs(MRP.Icons or {}) do out[#out + 1] = { value = name, label = name } end
			return out
		end },
		{ key = "couleur", label = "Couleur", type = "choice", default = "corail", choices = function()
			local out = {}
			for _, a in ipairs(MRP.Accent or {}) do out[#out + 1] = { value = a.id, label = a.name } end
			return out
		end },
		{ key = "droit", label = "Qui répond", type = "choice", default = "", choices = {
			{ value = "", label = "Métiers cochés" },
			{ value = "police", label = "Policiers en service" },
		} },
		{ key = "metiers", label = "Métiers", type = "jobs", default = "" },
		{ key = "delai", label = "Délai", type = "number", min = 10, max = 600, decimals = 0, default = 45, suffix = " s" },
		{ key = "aide", label = "Description", type = "text", maxlen = 60, default = "" },
	},
	migrer = function(ancien)
		local out, vu = {}, false
		local delai = tonumber(ancien("sos_cooldown"))
		if delai then vu = true end

		for _, r in ipairs(SOS_DEPART) do
			local copie = table.Copy(r)
			local metiers = r.droit == "" and ancien("sos_" .. r.key)

			if isstring(metiers) then
				vu = true
				copie.metiers = metiers
			end

			if delai then copie.delai = math.Clamp(math.floor(delai), 10, 600) end
			out[#out + 1] = copie
		end

		return vu and out or nil
	end,
})








P.SOS = P.SOS or {}
P.SOSById = P.SOSById or {}

 
local sosSource = false

function P.SOSRefresh()
	local rows = MRP.Settings.Get("mrp_phone", "sos_services")
	if rows == sosSource then return end
	sosSource = rows

	table.Empty(P.SOS)
	for _, s in pairs(P.SOSById) do s.actif = false end

	for _, r in ipairs(istable(rows) and rows or SOS_DEPART) do
		if istable(r) and isstring(r.key) and r.key ~= "" then
			local s = P.SOSById[r.key] or {}

			s.id = r.key
			s.name = (isstring(r.nom) and r.nom ~= "") and r.nom or r.key
			s.icon = (isstring(r.icone) and r.icone ~= "") and r.icone or "warning"
			s.accent = (isstring(r.couleur) and r.couleur ~= "") and r.couleur or "corail"
			s.help = isstring(r.aide) and r.aide or ""
			s.droit = (isstring(r.droit) and r.droit ~= "") and r.droit or nil
			s.metiers = isstring(r.metiers) and r.metiers or ""
			s.delai = math.Clamp(tonumber(r.delai) or 45, 10, 600)
			s.actif = r.actif ~= false

			P.SOSById[r.key] = s
			if s.actif then P.SOS[#P.SOS + 1] = s end
		end
	end
end

P.SOSRefresh()

 
hook.Add("MRP.SettingChanged", "MRP_Phone.SOS", function(addon, key)
	if addon == "mrp_phone" and key == "sos_services" then P.SOSRefresh() end
end)

 
function P.Responds(ply, serviceId)
	P.SOSRefresh()

	local service = P.SOSById[serviceId]
	if not service or not IsValid(ply) then return false end

	if service.droit and MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, service.droit) end

	local cmd = P.JobCommand(ply)
	if not cmd then return false end

	cmd = string.lower(cmd)
	for part in string.gmatch(string.lower(service.metiers or ""), "[^,%s]+") do
		if part == cmd then return true end
	end

	return false
end

 
 
local TEXT_MAX = 120
local LIFE = 600
local TALK_MAX = 200      
app.TEXT_MAX, app.LIFE, app.TALK_MAX = TEXT_MAX, LIFE, TALK_MAX

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/urgences.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI









P.Waypoint = P.Waypoint or nil







function P.SetWaypoint(pos, label, id, opts)
	if not pos then P.Waypoint = nil return end

	local me = LocalPlayer()
	P.Waypoint = { pos = pos, label = label, id = id, born = RealTime() }

	if istable(opts) and opts.job and IsValid(me) then
		P.Waypoint.job = true
		P.Waypoint.team = me:Team()
	end
end

 
function P.WaypointPerime(wp)
	if not (wp and wp.job) then return false end

	local me = LocalPlayer()
	return not IsValid(me) or not me:Alive() or me:Team() ~= wp.team
end








local function paintWaypointSticker(wp, x, y, dist)
	 
	 
	if MRP_GPS and MRP_GPS.PaintSticker then return MRP_GPS.PaintSticker(wp, x, y, dist) end

	local St = MRP.Sticker
	local d = MRP.SH(18)
	local age = RealTime() - (wp.born or 0)
	local alpha = math.Clamp(age * 6, 0, 1)

	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.3 * St.Bounce(age, 0.4), wiggle)

	St.Icon("pin", x, y, d, MRP.Color.Danger, alpha)

	St.Pop(pushed)

	local meters = math.floor(dist * 0.01905)
	if wp.shownM ~= meters then
		wp.shownM = meters
		wp.shownTxt = meters .. " m"
	end

	local font, labelFont = MRP.Font.HudStrong, MRP.Font.HudText
	local ph = MRP.SH(18)
	local pw = MRP.TextWidth(wp.shownTxt, font) + MRP.SH(8) * 2
	local gap = MRP.SH(6)
	local _, lh = MRP.TextSize("Ag", labelFont)
	local below = y + d / 2 + gap + ph + lh + MRP.SH(4) < ScrH()

	local py = below and (y + d / 2 + gap) or (y - d / 2 - gap - ph)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg, alpha)
	Draw.Text(wp.shownTxt, font, math.Round(x), math.Round(py + ph / 2),
		MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local ly = below and (py + ph + MRP.SH(3)) or (py - MRP.SH(3))
	St.Text(wp.label or "Appel", labelFont, x, ly, MRP.Fade(MRP.Color.OverlaySoft, alpha),
		TEXT_ALIGN_CENTER, below and TEXT_ALIGN_TOP or TEXT_ALIGN_BOTTOM)
end

hook.Add("HUDPaint", "mrp_phone.Waypoint", function()
	local wp = P.Waypoint
	if not wp then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()

	 
	if P.WaypointPerime(wp) then
		if MRP_GPS and MRP_GPS.SetBalise then MRP_GPS.SetBalise(nil) else P.SetWaypoint(nil) end
		return
	end

	local dist = ply:GetPos():Distance(wp.pos)

	 
	if dist < 150 or RealTime() - wp.born > (wp.life or LIFE) then
		P.SetWaypoint(nil)
		if dist < 150 then
			MRP.Notify({ title = wp.label or "Balise", text = "Vous êtes arrivé.", kind = "success", icon = "pin" })
		elseif wp.life then
			MRP.Notify({ title = wp.label or "Balise", text = "Il est reparti : la balise s'efface.", kind = "info", icon = "pin" })
		end
		return
	end

	local sp = (wp.pos + Vector(0, 0, 40)):ToScreen()
	local sw, sh = ScrW(), ScrH()
	local m = MRP.SH(30)
	local x, y = sp.x, sp.y

	 
	 
	if not sp.visible or x < 0 or x > sw or y < 0 or y > sh then return end
	x, y = math.Clamp(x, m, sw - m), math.Clamp(y, m, sh - m)

	 
	local G = MRP_GPS
	if G and G.PointVise then
		G.PointVise("balise", x, y, function()
			if G.SetBalise then G.SetBalise(nil) else P.SetWaypoint(nil) end
		end)
	end

	 
	if MRP.Sticker and Draw.Screen then
		Draw.Screen(paintWaypointSticker, wp, x, y, dist)
		return
	end

	local s = MRP.SH(22)

	Draw.Circle(x, y, s / 2, MRP.Color.Danger)
	MRP.Icon("pin", x - s * 0.3, y - s * 0.3, s * 0.6, MRP.Color.OverlayText)

	Draw.TextShadow(("%s, %d m"):format(wp.label or "Appel", math.floor(dist * 0.01905)), MRP.Font.HudStrong,
		x, y + s * 0.75, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end)

 
 
 






local function serviceCard(parent, s, onClick)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetCursor("hand")
	b:SetTall(P.S(92))
	b.DoClick = function() MRP.Play("Click") onClick() end
	b.Paint = function(self, w, h)
		local accent = P.AccentOf(s.accent)
		local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local lift = hover * P.S(2)
		local r = P.S(T.Card)

		Draw.RoundedBox(0, -lift, w, h, r, MRP.Color.Surface)
		if hover > 0.01 then Draw.RoundedBox(0, -lift, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

		local is = P.S(44)
		UI.IconChip(P.S(16), (h - is) / 2 - lift, is, s.icon, accent)

		local x = P.S(16) + is + P.S(14)
		Draw.Text(s.name, P.F("head"), x, h / 2 - lift, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.Text(MRP.Truncate(s.help, P.F("sub"), w - x - P.S(10)), P.F("sub"), x, h / 2 - lift, MRP.Color.TextMuted)
	end
	return b
end

 
local function callPage(page, A, s, refresh)
	 
	 
	local head = page:Add("MRPPanel")
	head:SetTall(P.S(120))
	head.Paint = function(_, w, h)
		local accent = P.AccentOf(s.accent)
		local r = P.S(34)
		Draw.Circle(w / 2, h / 2, r, MRP.Alpha(accent.col, 40))
		MRP.Icon(s.icon, w / 2 - r * 0.55, h / 2 - r * 0.55, r * 1.1, accent.col)
	end

	page:Section("Que se passe-t-il ?")

	local entry = page:Add("MRPTextEntry", MRP.Space.SM)
	entry:SetPlaceholder(s.help)
	entry:SetMaximumCharCount(TEXT_MAX)

	local note = page:Add("MRPPanel", MRP.Space.MD)
	note:SetTall(P.S(40))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Votre position part avec l'appel. Un appel abusif est une infraction.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end

	local b = UI.Button(page, "Appeler " .. string.lower(s.name), "phone", function(btn)
		btn:SetLoading(true)
		A:Request("call", { service = s.id, text = entry:GetValue() or "" }, function(ok, msg, res)
			if IsValid(btn) then btn:SetLoading(false) end
			P.OS.Toast(msg or (ok and "Appel transmis." or "Échec de l'appel."), ok and ((res.reached or 0) > 0 and "success" or "warning") or "danger")
			if ok then
				P.Sfx("connect")
				A:Pop()
				refresh()
			end
		end)
	end)
	b:SetGradient(P.AccentOf(s.accent).grad)
	page:Add(b)
	b:SetTall(P.S(52))
end








local MECHANIC = { id = "mechanic", name = "Dépanneur", icon = "tool", accent = "soleil",
	help = "Panne, crevaison, accident, remorquage." }

local function tuning()
	local Tn = MRP_Tuning

	return Tn and Tn.CallMechanic and Tn.CallReasons and Tn or nil
end

 
local function mechanicPage(page, A, refresh)
	local Tn = tuning()
	if not Tn then return end

	local head = page:Add("MRPPanel")
	head:SetTall(P.S(120))
	head.Paint = function(_, w, h)
		local accent = P.AccentOf(MECHANIC.accent)
		local r = P.S(34)
		Draw.Circle(w / 2, h / 2, r, MRP.Alpha(accent.col, 40))
		MRP.Icon(MECHANIC.icon, w / 2 - r * 0.55, h / 2 - r * 0.55, r * 1.1, accent.col)
	end

	page:Section("Que se passe-t-il ?")

	for i, r in ipairs(Tn.CallReasons) do
		page:Add(serviceCard(page, { name = r.label, help = r.help, icon = r.icon, accent = MECHANIC.accent }, function()
			if Tn.MyCall then return P.OS.Toast("Votre appel est déjà en cours.", "info") end

			Tn.CallMechanic(i)
			P.Sfx("connect")
			A:Pop()
			refresh()
		end), MRP.Space.SM)
	end

	local note = page:Add("MRPPanel", MRP.Space.MD)
	note:SetTall(P.S(40))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Votre position part aux dépanneurs en service. Votre nom ne leur est pas donné.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

 
local function talkPage(page, A, id)
	local chat = UI.Chat(page, A, {
		empty = "Écrivez ici : l'autre partie reçoit votre message.",
		placeholder = "Votre message",
		max = TALK_MAX,
		load = function(cb) A:Request("talks", { id = id }, cb) end,
		send = function(text, cb) A:Request("talk", { id = id, text = text }, cb) end,
	})

	P.Listen("urgences", page, function(data)
		if data.kind == "talk" and data.id == id then
			chat.reload()
			P.Sfx("msgIn")
		end
	end)

	 
	page.TalkId = id
end

hook.Add("MRP_Phone.ShouldNotify", "mrp_phone.urgences", function(it)
	if it.app ~= "urgences" or not it.ref then return end

	local st = P.OS.app
	if not st or st.id ~= "urgences" or not IsValid(st.inner) then return end

	local top = st.inner:Top()
	if IsValid(top) and top.TalkId and it.ref == "talk:" .. top.TalkId then return false end
end)

 
local function detailPage(page, A, c, refresh)
	local s = P.SOSById[c.service]

	local g = page:Group()
	g:Row({ icon = s.icon, accent = s.accent, title = s.name, sub = P.Ago(c.at) })
	g:Row({ title = "Appelant", value = c.name or "Inconnu" })
	g:Row({ title = "Distance", value = (c.dist or 0) .. " m" })
	if c.text and c.text ~= "" then g:Row({ title = "Message", sub = c.text }) end

	local function act(action, label, icon, variant, after)
		local b = UI.Button(page, label, icon, function(btn)
			btn:SetLoading(true)
			A:Request(action, { id = c.id }, function(ok, msg, res)
				if IsValid(btn) then btn:SetLoading(false) end
				P.OS.Toast(msg or "", ok and "success" or "warning")
				if ok then
					if after then after(res) end
					refresh()
					A:Pop()
				end
			end)
		end, variant)
		page:Add(b, MRP.Space.SM)
		b:SetTall(P.S(50))
		return b
	end

	local talk = UI.Button(page, "Échanger avec l'appelant", "message", function()
		A:Push("Échange", function(pg) talkPage(pg, A, c.id) end)
	end, "secondary")
	page:Add(talk, MRP.Space.SM)
	talk:SetTall(P.S(50))

	if P.Apps.calls and P.CanUseApp(LocalPlayer(), "calls") then
		local ring = UI.Button(page, "Rappeler l'appelant", "phone", function()
			P.Request("calls", "dialSOS", { id = c.id }, function(ok, msg)
				if not ok then P.OS.Toast(msg or "Appel impossible.", "warning") end
			end)
		end, "secondary")
		page:Add(ring, MRP.Space.SM)
		ring:SetTall(P.S(50))
	end

	if c.taken ~= "other" then
		if c.taken ~= "me" then
			act("take", "Prendre en charge", "check", "primary", function(res)
				local p = res.call and res.call.pos
				if p then P.SetWaypoint(Vector(p.x, p.y, p.z), s.name, c.id, { job = true }) end
			end)
		else
			local b = UI.Button(page, "Afficher la balise", "pin", function()
				if c.pos then P.SetWaypoint(Vector(c.pos.x, c.pos.y, c.pos.z), s.name, c.id, { job = true }) end
				P.OS.Toast("Balise affichée.", "success")
			end, "secondary")
			page:Add(b, MRP.Space.SM)
			b:SetTall(P.S(50))
		end

		act("close", "Terminer l'intervention", "close", "secondary", function()
			if P.Waypoint and P.Waypoint.id == c.id then P.SetWaypoint(nil) end
		end)
	end
end

 
local CALL = {}

function CALL:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(64))
end

function CALL:DoClick()
	MRP.Play("Click")
	if self.OnPick then self:OnPick(self.c) end
end

function CALL:Paint(w, h)
	local c = self.c
	if not c then return end
	local s = P.SOSById[c.service]

	Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
	local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local is = P.S(34)
	UI.IconChip(P.S(12), (h - is) / 2, is, s.icon, P.AccentOf(s.accent))

	local x = P.S(12) + is + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))
	local top = (h - fh - draw.GetFontHeight(P.F("sub"))) / 2
	local right = w - P.S(12)

	local status = c.taken == "me" and "Pris par vous" or c.taken == "other" and "Pris" or (c.dist or 0) .. " m"
	local sw = MRP.TextWidth(status, P.F("caption"))
	Draw.Text(status, P.F("caption"), right, top + P.S(2), c.taken and MRP.Color.Success or MRP.Color.Warning, TEXT_ALIGN_RIGHT)

	Draw.Text(MRP.Truncate((c.name or "Inconnu") .. ", " .. P.Ago(c.at), P.F("title"), right - x - sw - P.S(8)), P.F("title"), x, top, MRP.Color.Text)
	Draw.Text(MRP.Truncate(c.text ~= "" and c.text or "Sans précision", P.F("sub"), right - x), P.F("sub"), x, top + fh, MRP.Color.TextMuted)
end

vgui.Register("MRPPhoneSOSRow", CALL, "DButton")

function app.build(page, A)
	local body = {}

	local function clear()
		for _, p in ipairs(body) do if IsValid(p) then p:Remove() end end
		body = {}
	end

	local function add(p) body[#body + 1] = p return p end

	local refresh

	local function render(d)
		clear()

		 
		if d.mine then
			local c = d.mine
			local s = P.SOSById[c.service]
			local card = add(page:Add("MRPPanel"))
			card:SetTall(P.S(96))
			card.Paint = function(_, w, h)
				local accent = P.AccentOf(s.accent)
				Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
				UI.Edge(0, 0, w, h, P.S(T.Card), MRP.S(4), accent.col)
				local taken = c.taken ~= nil
				local dot = taken and MRP.Color.Success or MRP.Color.Warning
				local pulse = 0.5 + 0.5 * math.sin(RealTime() * 4)
				Draw.Circle(P.S(22), P.S(26), P.S(5) + (taken and 0 or pulse * P.S(2)), dot)
				Draw.Text(s.name, P.F("title"), P.S(36), P.S(26), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				Draw.Text(taken and ("Un agent arrive" .. (c.takerName and (" : " .. c.takerName) or "") .. ".") or "Appel transmis, en attente d'un agent.",
					P.F("sub"), P.S(16), P.S(46), MRP.Color.TextMuted)
				Draw.Text("Appel " .. P.Ago(c.at), P.F("caption"), P.S(16), P.S(70), MRP.Color.TextMuted)
			end

			local talk = add(UI.Button(page, "Échanger avec " .. (s.id == "police" and "la police" or "les secours"), "message", function()
				A:Push(s.name, function(pg) talkPage(pg, A, c.id) end)
			end))
			page:Add(talk, MRP.Space.SM)
			talk:SetTall(P.S(46))

			local cancel = add(UI.Button(page, "Annuler mon appel", "close", function()
				A:Request("cancel", nil, function(ok, msg)
					P.OS.Toast(msg or "", ok and "info" or "warning")
					refresh()
				end)
			end, "secondary"))
			page:Add(cancel, MRP.Space.LG)
			cancel:SetTall(P.S(46))
		end

		 
		local Tn = tuning()
		local myMech = Tn and Tn.MyCall

		if myMech then
			local card = add(page:Add("MRPPanel"))
			card:SetTall(P.S(96))
			card.Paint = function(_, w, h)
				local accent = P.AccentOf(MECHANIC.accent)
				Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
				UI.Edge(0, 0, w, h, P.S(T.Card), MRP.S(4), accent.col)
				local taken = myMech.taken == true
				local dot = taken and MRP.Color.Success or MRP.Color.Warning
				local pulse = 0.5 + 0.5 * math.sin(RealTime() * 4)
				Draw.Circle(P.S(22), P.S(26), P.S(5) + (taken and 0 or pulse * P.S(2)), dot)
				Draw.Text(MECHANIC.name .. " - " .. tostring(myMech.reason or "Dépannage"), P.F("title"), P.S(36), P.S(26), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				Draw.Text(taken and "Un dépanneur a pris votre appel et arrive." or "Appel transmis, en attente d'un dépanneur.",
					P.F("sub"), P.S(16), P.S(46), MRP.Color.TextMuted)
				if Tn.CallAgeText then Draw.Text("Appel " .. Tn.CallAgeText(myMech), P.F("caption"), P.S(16), P.S(70), MRP.Color.TextMuted) end
			end

			local cancel = add(UI.Button(page, "Annuler l'appel au dépanneur", "close", function()
				Tn.CallCancel()
				P.OS.Toast("Appel au dépanneur annulé.", "info")
			end, "secondary"))
			page:Add(cancel, MRP.Space.LG)
			cancel:SetTall(P.S(46))
		end

		 
		if d.responder then
			add(page:Section("Appels en cours"))

			if #d.calls == 0 then
				local st = add(page:Add("MRPPhoneState"))
				st:SetTall(P.S(110))
				st:Setup("empty", "Aucun appel. Restez joignable.", "check")
			end

			for _, c in ipairs(d.calls) do
				local r = add(page:Add("MRPPhoneSOSRow", MRP.Space.XS))
				r.c = c
				r.OnPick = function(_, call)
					A:Push("Appel", function(pg) detailPage(pg, A, call, refresh) end)
				end
			end
		end

		add(page:Section("Appeler"))

		P.SOSRefresh()

		for _, s in ipairs(P.SOS) do
			add(page:Add(serviceCard(page, s, function()
				if d.wait and d.wait > 0 then
					return P.OS.Toast(("Patientez %d s avant un nouvel appel."):format(d.wait), "warning")
				end
				A:Push("Appel " .. string.lower(s.name), function(pg) callPage(pg, A, s, refresh) end)
			end), MRP.Space.SM))
		end

		if Tn and not myMech and not (Tn.IsTower and Tn.IsTower(LocalPlayer())) then
			add(page:Add(serviceCard(page, MECHANIC, function()
				A:Push("Appel dépanneur", function(pg) mechanicPage(pg, A, refresh) end)
			end), MRP.Space.SM))
		end

		page:InvalidateLayout(true)
	end

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	refresh = function()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if IsValid(state) then state:Remove() end
			if ok then render(d) end
		end)
	end

	refresh()
	A:Every(5, refresh)
	P.Listen("urgences", page, function() refresh() end)

	 
	 
	hook.Add("MRP_Tuning.MyCall", "mrp_phone.urgences", function()
		if IsValid(page) then refresh() end
	end)

	 
	local function openRef(ref)
		 
		if ref == "mechanic" then
			local Tn = tuning()
			if not Tn then return end
			if Tn.MyCall then return P.OS.Toast("Votre appel est déjà en cours.", "info") end
			return A:Push("Appel dépanneur", function(pg) mechanicPage(pg, A, refresh) end)
		end

		local talkId = tonumber(string.match(tostring(ref), "^talk:(%d+)$"))
		if talkId then
			return A:Push("Échange", function(pg) talkPage(pg, A, talkId) end)
		end

		A:Request("fetch", nil, function(ok, _, d)
			if not ok then return end
			for _, c in ipairs(d.calls or {}) do
				if tostring(c.id) == tostring(ref) then
					A:Push("Appel", function(pg) detailPage(pg, A, c, refresh) end)
				end
			end
		end)
	end

	A.OnRef = function(_, ref) openRef(ref) end
	if A.Ref then openRef(A.Ref) end
end

