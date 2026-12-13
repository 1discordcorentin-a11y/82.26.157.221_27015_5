-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_poste.lua



































local P = MRP_Police
local S = MRP.Screen
local Col = S.Col

local W, H = 640, 360
local PAD = 14
local HEAD = 38                
local SIDE = 200               
local CX = SIDE + PAD          
local CW = W - CX - PAD        
local CT = HEAD + 14           
local CB = H - PAD             
local PAGER = 120              

local AUTH = 1.1               

local V = P.PosteVue or { ent = nil, s = nil, tab = "plaintes", page = {}, fields = {} }
P.PosteVue = V

local cur

 
 
 

local function accent()
	local def = MRP.Service and MRP.Service.De and MRP.Service.De(LocalPlayer())
	local th = def and def.id and def.id ~= "" and MRP.Service.Resolu(def)
	return th and th.accent or MRP.Color.Primary
end

local function refresh()
	V.next = RealTime() + 4
	net.Start("mrp_police.PosteEtat")
	net.SendToServer()
end

 
local function hit(id, x, y, w, h)
	if not S.Hover(x, y, w, h) then return false, false end

	S.HotEnt = cur
	S.HotID = id
	S.HotFrame = FrameNumber()

	if S.Click then
		S.Click = false
		MRP.Play("Click")
		return true, true
	end

	return false, true
end

local function fit(text, font, w) return S.Fit(tostring(text or ""), font, w) end

 
 
local function fitFont(text, fonts, w)
	text = tostring(text or "")

	for _, f in ipairs(fonts) do
		if S.TextW(text, f) <= w then return text, f end
	end

	local last = fonts[#fonts]
	return fit(text, last, w), last
end

 
local function btn(id, x, y, w, h, label, opts)
	opts.font = opts.font or MRP.Font.Small
	if opts.icon and S.TextW(label, opts.font) + 22 + 10 + 16 > w then opts.icon = nil end
	return S.Button(id, x, y, w, h, label, opts)
end

 
local function btnW(label, font, icon)
	return math.ceil(S.TextW(label, font or MRP.Font.Small) + 16 + (icon and 32 or 0) + 8)
end

local function sys(text, x, y, col, ax)
	S.Text(text, MRP.Font.MonoSmall, x, y, col or Col("Muted"), ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function pager(key, count, x, y)
	local page = math.Clamp(V.page[key] or 1, 1, math.max(1, count))
	V.page[key] = page

	if count <= 1 then return page end

	 
	 
	if S.Arrow(key .. ".prev", x, y, 28, 28, "left", page <= 1) then V.page[key] = page - 1 end
	sys(fit(page .. "/" .. count, MRP.Font.MonoSmall, PAGER - 64), x + PAGER / 2, y + 14, Col("Soft"), TEXT_ALIGN_CENTER)
	if S.Arrow(key .. ".next", x + PAGER - 28, y, 28, 28, "right", page >= count) then V.page[key] = page + 1 end

	return page
end

local function armed(id) return V.confirm and V.confirm.id == id and V.confirm.t > RealTime() end
local function arm(id) V.confirm = { id = id, t = RealTime() + 3 } end







local function empty(icon, title, sub, y)
	local x, w, h = CX, CW, 58
	local c = Col("Border")

	y = y or CT

	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Sunken"))

	for p = x, x + w - 1, 11 do
		local len = math.min(6, x + w - p)
		S.Rect(p, y, len, 1, 0, c)
		S.Rect(p, y + h - 1, len, 1, 0, c)
	end

	for p = y, y + h - 1, 11 do
		local len = math.min(6, y + h - p)
		S.Rect(x, p, 1, len, 0, c)
		S.Rect(x + w - 1, p, 1, len, 0, c)
	end

	local s = 34
	local ty = y + (h - s) / 2

	S.Rect(x + 12, ty, s, s, MRP.Radius.SM, Col("ControlBg"))
	S.Icon(icon, x + 12 + s / 4, ty + s / 4, s / 2, Col("TextDisabled"))

	local tx = x + 12 + s + 12
	local room = w - (tx - x) - 12

	S.Text(fit(MRP.Upper(title), MRP.Font.Micro, room), MRP.Font.Micro, tx, y + h / 2 - (sub and 9 or 0),
		Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if sub then
		local t, f = fitFont(sub, { MRP.Font.Small, MRP.Font.NotifyBody }, room)
		S.Text(t, f, tx, y + h / 2 + 10,
			Col("TextDisabled"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local Input = {}

local function blur()
	if IsValid(Input.frame) then Input.frame:Remove() end
	Input.frame, Input.id = nil, nil
end

local function focusField(id, max, onEnter)
	blur()

	local fr = vgui.Create("DFrame")
	fr:SetSize(8, 8)
	fr:SetPos(-64, -64)
	fr:SetTitle("")
	fr:ShowCloseButton(false)
	fr:SetDraggable(false)
	fr.Paint = function() end
	fr:MakePopup()

	local e = vgui.Create("DTextEntry", fr)
	e:SetSize(8, 8)
	e:SetValue(V.fields[id] or "")

	e.OnChange = function(self)
		local v = self:GetValue() or ""

		if (utf8.len(v) or #v) > max then
			v = MRP.Cut(v, max)
			self:SetValue(v)
			self:SetCaretPos(#v)
		end

		V.fields[id] = v
	end

	e.OnEnter = function()
		blur()
		if onEnter then onEnter() end
	end

	e:RequestFocus()
	e:SetCaretPos(#(V.fields[id] or ""))

	Input.frame, Input.id = fr, id
end

local function field(id, x, y, w, h, opts)
	local on = Input.id == id and IsValid(Input.frame)
	local pressed, hover = hit("field." .. id, x, y, w, h)

	if pressed and not on then focusField(id, opts.max or 120, opts.onEnter) on = true end

	S.Rect(x, y, w, h, MRP.Radius.SM, Col("Raise"))
	S.Outline(x, y, w, h, MRP.Radius.SM, on and 2 or 1, (on or hover) and accent() or Col("Border"))

	local font = MRP.Font.Mono
	local tx = x + 10
	local v = V.fields[id] or ""

	if opts.icon then
		S.Icon(opts.icon, x + 8, y + (h - 16) / 2, 16, Col("Muted"))
		tx = x + 30
	end

	if v == "" and not on then
		S.Text(fit(opts.placeholder, font, w - (tx - x) - 10), font, tx, y + h / 2, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local shown = v
	while S.TextW(shown, font) > w - (tx - x) - 16 and #shown > 0 do
		shown = utf8.sub and utf8.sub(shown, 2) or string.sub(shown, 2)
	end

	S.Text(shown, font, tx, y + h / 2, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if on and math.floor(RealTime() * 2) % 2 == 0 then
		S.Rect(tx + S.TextW(shown, font) + 2, y + 7, 2, h - 14, 1, accent())
	end
end

local function take(id)
	local v = string.Trim(V.fields[id] or "")
	V.fields[id] = nil
	if Input.id == id then blur() end
	return v
end

hook.Add("GUIMousePressed", "MRP_Police.Poste", function()
	if Input.id and not (S.HotID == "field." .. Input.id and S.HotFrame >= FrameNumber() - 1) then blur() end
end)

 
 
 

local function onglets(s)
	local t = {
		{ "plaintes", ("Plaintes (%d)"):format(#(s.plaintes or {})), "message" },
		{ "fichier", "Fichier", "search" },
		{ "detenus", ("Détenus (%d)"):format(#(s.detenus or {})), "lock" },
	}

	 
	if istable(s.avis) then
		 
		t[#t + 1] = { "avis", P.MandatsActifs() and "Avis et mandats" or "Avis de recherche", "warning" }
	end

	hook.Run("MRP_Police.PosteOnglets", t, s)

	return t
end

local function header(s)
	local acc = accent()

	S.Rect(0, 0, W, HEAD, 0, Col("Raise"))
	S.Rect(0, HEAD - 2, W, 2, 0, acc)

	S.Icon("shield", PAD, (HEAD - 20) / 2, 20, acc)
	S.Text("RPD", MRP.Font.H3, PAD + 28, HEAD / 2, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys("TERMINAL CENTRAL - FICHIER", PAD + 28 + S.TextW("RPD", MRP.Font.H3) + 12, HEAD / 2, Col("Soft"))

	 
	 
	 
	local job = LocalPlayer().getJobTable and LocalPlayer():getJobTable()
	local chef = istable(job) and job.chief == true
	local tag = chef and "ACCÈS COMPLET" or "ACCÈS AGENT"
	local tc = chef and MRP.Color.Success or acc
	local tw = S.TextW(tag, MRP.Font.MonoSmall) + 30
	local tx = W - PAD - 30 - 10 - tw

	S.Rect(tx, 9, tw, 20, MRP.Radius.SM, MRP.Alpha(tc, 40))
	S.Icon(chef and "unlock" or "shield", tx + 6, 12, 14, tc)
	sys(tag, tx + 24, HEAD / 2 - 1, tc)

	if S.IconButton("close", W - PAD - 28, 5, 28, 28, "close", { size = 0.5 }) then
		S.Unfocus()
	end
end

local function sidebar(s, tabs)
	local acc = accent()

	S.Rect(0, HEAD, SIDE, H - HEAD, 0, Col("Raise"))
	S.Rect(SIDE - 1, HEAD, 1, H - HEAD, 0, Col("Border"))

	 
	local me = LocalPlayer()
	local nom, nf = fitFont(me:Nick(), { MRP.Font.SmallStrong, MRP.Font.NotifyBody }, SIDE - PAD * 2)
	S.Text(nom, nf, PAD, HEAD + 20, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys("MAT. " .. (s.matricule or "-----"), PAD, HEAD + 40, Col("Soft"))

	S.Rect(PAD, HEAD + 54, SIDE - PAD * 2, 1, 0, Col("Border"))

	 
	 
	local y = HEAD + 62
	local step = math.min(36, math.floor((H - 8 - y) / math.max(1, #tabs)))
	local th = step - 4
	local room = SIDE - 40 - 8

	for _, t in ipairs(tabs) do
		local on = V.tab == t[1]
		local pressed, hover = hit("tab." .. t[1], 6, y, SIDE - 12, th)

		if pressed and not on then V.tab = t[1] blur() MRP.Play("Tab") end

		if on then
			S.Rect(6, y, SIDE - 12, th, MRP.Radius.SM, Col("Track"))
			S.Rect(6, y + th / 2 - 8, 3, 16, 2, acc)
		elseif hover then
			S.Outline(6, y, SIDE - 12, th, MRP.Radius.SM, 1, acc)
		end

		local lib, lf = fitFont(t[2], { MRP.Font.Small, MRP.Font.NotifyBody }, room)
		S.Icon(t[3] or "info", 15, y + th / 2 - 8, 16, on and acc or Col("Muted"))
		S.Text(lib, lf, 40, y + th / 2, on and Col("Text") or Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		y = y + step
	end
end

 
 
 

local function traiter(id, op, note)
	net.Start("mrp_police.TraiterPlainte")
		net.WriteUInt(id, 32)
		net.WriteUInt(op, 3)
		MRP.Net.WriteString(note or "", 160)
	net.SendToServer()

	timer.Simple(0.4, refresh)
end







local function pagePlaintes(s)
	local list = s.plaintes or {}

	if #list == 0 then return empty("message", "Aucune plainte en attente", "Les nouvelles plaintes arrivent ici") end

	local pages = #list
	field("note", CX, CT, CW - (pages > 1 and PAGER + 8 or 0), 30,
		{ placeholder = "Note de classement", max = 160, icon = "edit" })
	local page = pager("plaintes", pages, CX + CW - PAGER, CT + 1)

	local pl = list[page]
	local acc = accent()
	local x, y, w, h = CX, CT + 42, CW, CB - CT - 42
	local ix, iw = x + 14, w - 28
	local ouverte = pl.statut == "ouverte"

	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Raise"))
	S.Rect(x, y, 3, h, 2, ouverte and acc or Col("Muted"))

	 
	local bh, gap = 30, 8
	local by = y + h - 14 - bh
	local top = ouverte and by - gap - bh or by

	 
	local ty = y + 12
	sys(fit(("N°%05d - %s"):format(pl.id, os.date("%d/%m %H:%M", pl.t)), MRP.Font.MonoSmall, iw), ix, ty + 8)
	ty = ty + 22

	ty = ty + S.Wrap(("%s contre %s%s"):format(pl.plaignant or "?", pl.vise or "X", pl.enVille and " (en ville)" or ""),
		MRP.Font.BodyStrong, ix, ty, iw, Col("Text"), 2, 24) + 4

	local etat = ouverte and "Ouverte, personne ne l'a prise" or ("Prise en charge par " .. (pl.agent or "?"))
	ty = ty + S.Wrap(etat, MRP.Font.Small, ix, ty, iw, ouverte and acc or Col("Muted"), 1, 22) + 6

	if pl.chef then
		ty = ty + S.Wrap(tostring(pl.chef), MRP.Font.Small, ix, ty, iw, MRP.Color.Info, 2, 22) + 2
	end

	local lignes = math.floor((top - 10 - ty) / 22)
	if lignes > 0 then
		S.Wrap(tostring(pl.description or ""), MRP.Font.Small, ix, ty, iw, Col("Soft"), lignes, 22)
	end

	if ouverte and btn("pl.prendre." .. pl.id, ix, top, iw, bh, "Prendre en charge", { variant = "primary", icon = "check" }) then
		traiter(pl.id, P.OpPlainte.Prendre)
	end

	local idC = "pl.classer." .. pl.id
	local cw = btnW("Confirmer", MRP.Font.Small, true)
	local aw = iw - gap - cw

	if btn("pl.avis." .. pl.id, ix, by, aw, bh, "Avis de recherche",
		{ variant = "danger", icon = "warning", disabled = pl.enVille ~= true }) then
		traiter(pl.id, P.OpPlainte.Avis)
	end

	if btn(idC, ix + aw + gap, by, cw, bh, armed(idC) and "Confirmer" or "Classer", { variant = "ghost", icon = "close" }) then
		if armed(idC) then V.confirm = nil traiter(pl.id, P.OpPlainte.Classer, take("note")) else arm(idC) end
	end
end

local PER_FICHE = 5

local function pageFichier(s)
	local function chercher()
		local q = string.Trim(V.fields.q or "")
		if (utf8.len(q) or #q) < 2 then return MRP.Notify("Deux lettres au moins.", "warning") end

		V.fichier = { q = q, rows = nil }
		net.Start("mrp_police.Fichier")
			MRP.Net.WriteString(q, 40)
		net.SendToServer()
	end

	local gw = btnW("Chercher", MRP.Font.Small, true)
	field("q", CX, CT, CW - gw - 8, 30, { placeholder = "Nom ou prénom", max = 40, icon = "search", onEnter = chercher })
	if btn("fichier.go", CX + CW - gw, CT, gw, 30, "Chercher", { variant = "primary", icon = "search" }) then
		chercher()
	end

	local f = V.fichier
	if not f then
		return empty("search", "Rien de cherché", "Tapez un nom, puis Chercher", CT + 44)
	end

	if not f.rows then
		sys("RECHERCHE EN COURS…", CX, CT + 52, accent())
		return
	end

	sys(fit(("%d RÉSULTAT(S) POUR « %s »"):format(#f.rows, string.upper(f.q)), MRP.Font.MonoSmall, CW), CX, CT + 50)

	if #f.rows == 0 then return empty("search", "Rien au fichier", "Aucune trace pour ce nom", CT + 66) end

	local page = pager("fichier", math.ceil(#f.rows / PER_FICHE), CX + CW - PAGER, CB - 28)
	local y = CT + 66

	for i = (page - 1) * PER_FICHE + 1, math.min(#f.rows, page * PER_FICHE) do
		local c = f.rows[i]
		local duree = c.statut == "amende" and MRP.Money(c.amende or 0)
			or (c.statut == "plainte" and "plainte")
			or (c.statut == "evadee" and "évadé")
			or ((c.minutes or 0) .. " min")

		local date = os.date("%d/%m/%y", c.t or 0)
		local dx = CX + 10 + S.TextW(date, MRP.Font.MonoSmall) + 12
		local room = CX + CW - 10 - S.TextW(duree, MRP.Font.SmallStrong) - 12 - dx
		local txt, tf = fitFont((c.nom or "?") .. " : " .. ((c.chefs or "") ~= "" and c.chefs or "Sans chef"),
			{ MRP.Font.Small, MRP.Font.NotifyBody }, room)

		S.Rect(CX, y, CW, 34, MRP.Radius.SM, Col("Raise"))
		sys(date, CX + 10, y + 17)
		S.Text(txt, tf, dx, y + 17, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(duree, MRP.Font.SmallStrong, CX + CW - 10, y + 17,
			(c.statut == "en_cours" or c.statut == "evadee") and MRP.Color.Warning or Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		y = y + 40
	end
end

local PER_DETENU = 6

local function pageDetenus(s)
	local list = s.detenus or {}

	if #list == 0 then return empty("lock", "Cellules vides", "Personne ne purge de peine") end

	local page = pager("detenus", math.ceil(#list / PER_DETENU), CX + CW - PAGER, CB - 28)
	local y = CT

	for i = (page - 1) * PER_DETENU + 1, math.min(#list, page * PER_DETENU) do
		local d = list[i]
		local reste = "RESTE " .. MRP.Clock(d.restant or 0)
		local room = CW - 36 - S.TextW(reste, MRP.Font.MonoSmall) - 22
		local nom, nf = fitFont(d.nom or "Détenu inconnu", { MRP.Font.BodyStrong, MRP.Font.Small }, room)

		S.Rect(CX, y, CW, 36, MRP.Radius.SM, Col("Raise"))
		S.Icon("lock", CX + 10, y + 10, 16, accent())
		S.Text(nom, nf, CX + 36, y + 18, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		sys(reste, CX + CW - 10, y + 18, Col("Soft"), TEXT_ALIGN_RIGHT)

		y = y + 40
	end
end









local PER_AVIS = 4

local function avisGeste(op, uid, motif)
	net.Start("mrp_police.AvisPoste")
		net.WriteUInt(op, 2)
		net.WriteUInt(uid, 16)
		MRP.Net.WriteString(motif or "", 80)
	net.SendToServer()
end

local function pageAvis(s)
	local a = s.avis or {}
	local connus, recherches = a.connus or {}, a.recherches or {}
	local mode = V.avisMode or "lancer"

	 
	local bw = (CW - 8) / 2
	if btn("avis.mode.lancer", CX, CT, bw, 30, a.peut and "Lancer, demander" or "Demander",
		{ variant = mode == "lancer" and "primary" or "ghost", icon = "warning" }) then
		V.avisMode = "lancer" mode = "lancer"
	end
	if btn("avis.mode.cours", CX + bw + 8, CT, bw, 30, ("En cours (%d)"):format(#recherches),
		{ variant = mode == "cours" and "primary" or "ghost", icon = "search" }) then
		V.avisMode = "cours" mode = "cours"
	end

	if mode == "cours" then
		if #recherches == 0 then return empty("search", "Aucun avis en cours", "Personne n'est recherché", CT + 42) end

		local page = pager("avis.cours", math.ceil(#recherches / PER_AVIS), CX + CW - PAGER, CB - 28)
		local y = CT + 42
		local bwl = btnW("Confirmer", MRP.Font.Small, true)

		 
		for i = (page - 1) * PER_AVIS + 1, math.min(#recherches, page * PER_AVIS) do
			local r = recherches[i]
			local room = CW - 34 - (a.peut and bwl + 16 or 10)
			local nom, nf = fitFont(r.nom or "Identité inconnue", { MRP.Font.BodyStrong, MRP.Font.Small }, room)
			local raison, rf = fitFont(r.raison or "", { MRP.Font.Small, MRP.Font.NotifyBody }, room)

			S.Rect(CX, y, CW, 50, MRP.Radius.SM, Col("Raise"))
			S.Icon("warning", CX + 10, y + 9, 16, MRP.Color.Warning)
			S.Text(nom, nf, CX + 34, y + 16, r.nom and Col("Text") or Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			S.Text(raison, rf, CX + 34, y + 35, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			 
			local id = "avis.lever." .. r.uid
			if a.peut and btn(id, CX + CW - 8 - bwl, y + 10, bwl, 30, armed(id) and "Confirmer" or "Lever",
				{ variant = "ghost", icon = "close" }) then
				if armed(id) then V.confirm = nil avisGeste(P.OpAvis and P.OpAvis.Lever or 2, r.uid) timer.Simple(0.4, refresh) else arm(id) end
			end

			y = y + 54
		end

		return
	end

	field("avis_motif", CX, CT + 40, CW, 30, { placeholder = "Motif (obligatoire)", max = 80, icon = "edit" })

	if #connus == 0 then
		return empty("user", "Personne de connu en ville", "Seuls les visages connus apparaissent", CT + 80)
	end

	local page = pager("avis.lancer", math.ceil(#connus / PER_AVIS), CX + CW - PAGER, CB - 28)
	local y = CT + 80

	 
	local function motifSaisi()
		local motif = string.Trim(V.fields.avis_motif or "")

		if (utf8.len(motif) or #motif) < 3 then
			MRP.Notify("Indiquez d'abord le motif.", "warning")
			return nil
		end

		take("avis_motif")
		return motif
	end

	local demande = a.peut or a.demande
	 
	local bwl = demande and btnW("Avis", MRP.Font.Small, true) or 0
	local bwm = a.mandat and btnW("Mandat", MRP.Font.Small, true) or 0

	for i = (page - 1) * PER_AVIS + 1, math.min(#connus, page * PER_AVIS) do
		local c = connus[i]
		local droite = CX + CW - 4
		local room = CW - 34 - bwl - bwm - 20
		local nom, nf = fitFont(c.nom or "?", { MRP.Font.BodyStrong, MRP.Font.Small }, room)

		S.Rect(CX, y, CW, 36, MRP.Radius.SM, Col("Raise"))
		S.Icon("user", CX + 10, y + 10, 16, Col("Muted"))
		S.Text(nom, nf, CX + 34, y + 18, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if demande and btn("avis.lancer." .. c.uid, droite - bwl, y + 3, bwl, 30, "Avis",
			{ variant = a.peut and "danger" or "primary", icon = "warning" }) then
			local motif = motifSaisi()
			if motif then avisGeste(P.OpAvis and P.OpAvis.Lancer or 1, c.uid, motif) timer.Simple(0.4, refresh) end
		end

		 
		if a.mandat and btn("avis.mandat." .. c.uid, droite - bwl - (demande and 6 or 0) - bwm, y + 3, bwm, 30, "Mandat",
			{ variant = "ghost", icon = "search" }) then
			local motif = motifSaisi()
			if motif then avisGeste(P.OpAvis and P.OpAvis.Mandat or 3, c.uid, motif) timer.Simple(0.4, refresh) end
		end

		y = y + 40
	end
end

local PAGES = { plaintes = pagePlaintes, fichier = pageFichier, detenus = pageDetenus, avis = pageAvis }

 
 
 

local function auth(t)
	local acc = accent()
	local k = math.Clamp(t / (AUTH * 0.75), 0, 1)

	S.Rect(0, 0, W, H, 0, Col("Bg"))
	S.Icon("shield", W / 2 - 24, H / 2 - 92, 48, acc)
	S.Text("RPD - TERMINAL CENTRAL", MRP.Font.H3, W / 2, H / 2 - 22, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if k < 1 then
		sys("LECTURE DU BADGE…", W / 2, H / 2 + 12, Col("Soft"), TEXT_ALIGN_CENTER)
	else
		sys("ACCÈS ACCORDÉ - " .. string.upper(LocalPlayer():Nick()), W / 2, H / 2 + 12, MRP.Color.Success, TEXT_ALIGN_CENTER)
	end

	S.Rect(W / 2 - 120, H / 2 + 32, 240, 4, 2, Col("Track"))
	S.Rect(W / 2 - 120, H / 2 + 32, 240 * k, 4, 2, k < 1 and acc or MRP.Color.Success)
end

local function veille(ent)
	local acc = accent()

	S.Rect(0, 0, W, H, 0, Col("Bg"))
	S.Rect(0, 0, W, 4, 0, acc)

	S.Icon("shield", PAD + 16, 64, 40, acc)
	S.Text("RPD", MRP.Font.H1, PAD + 70, 84, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys("TERMINAL CENTRAL - RÉSERVÉ AU R.P.D.", PAD + 70, 120, Col("Soft"))

	local plaintes = GetGlobal2Int("MRPPol.NPlaintes", 0)
	local detenus = GetGlobal2Int("MRPPol.NDetenus", 0)

	S.Text(("Plaintes en attente : %d"):format(plaintes), MRP.Font.BodyStrong, PAD + 22, 196,
		plaintes > 0 and MRP.Color.Warning or Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(("Détenus en cellule : %d"):format(detenus), MRP.Font.BodyStrong, PAD + 22, 228, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if math.floor(RealTime() * 2) % 2 == 0 then S.Rect(PAD + 22, 270, 12, 20, 2, acc) end
	sys("[" .. MRP.Upper(MRP.Keys.Bind("+use")) .. "] S'IDENTIFIER", PAD + 44, 280, Col("Muted"))
	sys((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), W - PAD, H - 18, Col("Muted"), TEXT_ALIGN_RIGHT)
end

 
 
 

function P.DrawPoste(ent)
	local D = MRP.Device
	local eye = EyePos()

	if eye:DistToSqr(ent:GetPos()) > D.DrawDist * D.DrawDist then return end

	local surf = P.Config.Ecran
	local o, ang, right, down, normal = S.Place(ent, surf)

	if (eye - o):Dot(normal) <= 0 then return end

	 
	 
	local mirrored = (MRP_Bodycam and MRP_Bodycam.LiveRendering) or (MRP_CCTV and MRP_CCTV.Rendering)

	local focused = not mirrored and S.Focused(ent) and V.ent == ent and istable(V.s)
	local cx, cy

	if focused then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	local tier = (not mirrored and S.Resolution) and S.Resolution(ent, o, right, surf.width, W) or 1

	cur = ent

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		if mirrored then
			S.Rect(0, 0, W, H, 0, Col("Bg"))
			S.Rect(0, 0, W, 4, 0, accent())
		elseif not focused then
			veille(ent)
		elseif RealTime() - (V.since or 0) < AUTH then
			auth(RealTime() - V.since)
		else
			local s = V.s
			local tabs = onglets(s)
			local valid = false

			for _, t in ipairs(tabs) do if t[1] == V.tab then valid = true end end
			if not valid then V.tab = tabs[1][1] end

			S.Rect(0, 0, W, H, 0, Col("Bg"))
			header(s)
			sidebar(s, tabs)

			local fn = PAGES[V.tab]
			if fn then
				fn(s)
			else
				hook.Run("MRP_Police.PostePage", V.tab, s, CX, CT, CW, CB - CT)
			end
		end

		S.End()
	cam.End3D2D()

	cur = nil
end

 
 
 

 
function P.PosteRecu(d)
	local ent = Entity(tonumber(d.posteEnt) or 0)

	 
	if V.ent and V.ent ~= ent then return end
	if not IsValid(ent) then return end

	local opening = V.ent ~= ent or not S.Focused(ent)

	V.s = d
	V.next = RealTime() + 4

	if opening then
		V.ent = ent
		V.since = RealTime()
		V.page, V.fields, V.confirm, V.fichier = {}, {}, nil, nil
		MRP.Play("Click")
		S.Focus(ent, P.Config.Ecran)
	end
end

net.Receive("mrp_police.FichierRes", function()
	local q = MRP.Net.ReadString(40)
	local rows = MRP.Net.ReadTable(65000) or {}

	if V.ent and V.fichier and V.fichier.q == q then V.fichier.rows = rows end
	if P.FichierRecu then P.FichierRecu(q, rows) end
end)

hook.Add("Think", "MRP_Police.Poste", function()
	if not V.ent then return end

	if not IsValid(V.ent) or not S.Focused(V.ent) then
		blur()
		V.ent, V.s = nil, nil
		return
	end

	if RealTime() > (V.next or 0) then refresh() end
end)

