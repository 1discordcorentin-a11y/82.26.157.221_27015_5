-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/cl_labo.lua




















local L = MRP_Legiste
local S = MRP.Screen
local Col = S.Col

L.LABO_ANALYSER = 1
L.LABO_RAPPORT = 2
L.LABO_RECONSTITUER = 3

local W, H = 640, 360
local PAD = 14
local HEAD = 38
local FOOT = 22
local SIDE = 168
local CX = SIDE + PAD
local CW = W - CX - PAD
local CT = HEAD + 12
local CB = H - FOOT - 10
local LIGNE = 30

local V = L.LaboVue or { ent = nil, d = nil, page = "mallette", quiz = nil, pages = {} }
L.LaboVue = V

local function agir(act, ecrire)
	net.Start(L.Net.LaboAct)
		net.WriteUInt(act, 3)
		if ecrire then ecrire() end
	net.SendToServer()
end

local function fit(text, font, w) return S.Fit(tostring(text or ""), font, w) end

local cur    

 
 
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

 
 
local function choix(id, x, y, w, h, label, icon, on)
	local acc = MRP.Color.Primary
	local pressed, hover = hit(id, x, y, w, h)

	if on then
		S.Rect(x, y, w, h, MRP.Radius.SM, Col("Track"))
		S.Rect(x, y + 6, 3, h - 12, 2, acc)
	elseif hover then
		S.Outline(x, y, w, h, MRP.Radius.SM, 1, acc)
	else
		S.Rect(x, y, w, h, MRP.Radius.SM, Col("Raise"))
	end

	local tx = x + 12
	if icon then
		S.Icon(icon, x + 10, y + h / 2 - 8, 16, on and acc or Col("Muted"))
		tx = x + 34
	end
	S.Text(fit(label, MRP.Font.Small, x + w - tx - 8), MRP.Font.Small, tx, y + h / 2, on and Col("Text") or Col("Soft"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return pressed
end

local function sys(text, x, y, col, ax)
	S.Text(text, MRP.Font.MonoSmall, x, y, col or Col("Muted"), ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function accent() return MRP.Color.Primary end

 
local function helice(x, y, w, h, t)
	local n = 20
	local acc = accent()
	for i = 0, n do
		local px = x + i / n * w
		local ph = t * 3 + i * 0.55
		local y1 = y + h / 2 + math.sin(ph) * h / 2
		local y2 = y + h / 2 - math.sin(ph) * h / 2
		local devant = math.cos(ph) > 0
		S.Rect(px - 1, math.min(y1, y2), 2, math.abs(y2 - y1), 1, Col("Track"))
		S.Circle(px, y1, 4, devant and acc or Col("Muted"))
		S.Circle(px, y2, 4, devant and Col("Muted") or acc)
	end
end

 
local TONS = {
	success = { "SuccessSoft", "Success" }, warning = { "WarningSoft", "Warning" },
	info = { "InfoSoft", "Info" }, brand = { "PrimarySoft", "Primary" },
}
local function pastille(texte, ton, xr, cy)
	local t = TONS[ton] or TONS.info
	local font = MRP.Font.Micro
	local w = S.TextW(texte, font) + 16
	S.Rect(xr - w, cy - 10, w, 20, 10, Col(t[1]))
	S.Text(texte, font, xr - w / 2, cy, Col(t[2]), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w
end

 
local function ligne(y, icon, label, meta, metaCol)
	S.Rect(CX, y, CW, LIGNE - 4, MRP.Radius.SM, Col("Raise"))
	S.Icon(icon, CX + 9, y + (LIGNE - 4) / 2 - 8, 16, accent())
	local mw = meta and math.min(S.TextW(meta, MRP.Font.SmallStrong), CW * 0.45) or 0
	S.Text(fit(label, MRP.Font.Small, CW - 50 - mw), MRP.Font.Small, CX + 34, y + (LIGNE - 4) / 2, Col("Text"),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if meta then
		S.Text(fit(meta, MRP.Font.SmallStrong, CW * 0.45), MRP.Font.SmallStrong, CX + CW - 10, y + (LIGNE - 4) / 2,
			metaCol or Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
local function vide(icon, titre, sous, y)
	local x, w, h = CX, CW, 58
	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Sunken"))
	for p = x, x + w - 1, 11 do
		local len = math.min(6, x + w - p)
		S.Rect(p, y, len, 1, 0, Col("Border"))
		S.Rect(p, y + h - 1, len, 1, 0, Col("Border"))
	end
	S.Icon(icon, x + 16, y + h / 2 - 12, 24, Col("Muted"))
	S.Text(titre, MRP.Font.SmallStrong, x + 52, y + 20, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(fit(sous, MRP.Font.Small, w - 64), MRP.Font.Small, x + 52, y + 39, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function pager(key, n, x, y)
	local page = math.Clamp(V.pages[key] or 1, 1, math.max(1, n))
	V.pages[key] = page
	if n <= 1 then return page end
	if S.Arrow(key .. ".prev", x, y, 28, 28, "left", page <= 1) then V.pages[key] = page - 1 end
	S.Dots(x + 52, y + 14, page, n)
	if S.Arrow(key .. ".next", x + 76, y, 28, 28, "right", page >= n) then V.pages[key] = page + 1 end
	return page
end

 
 
 

local function sceneParId(id)
	for _, sc in ipairs(V.d and V.d.scenes or {}) do if sc.id == id then return sc end end
end

local function cadre(d)
	S.Rect(0, 0, W, H, 0, Col("Bg"))

	S.Rect(0, 0, W, HEAD, 0, Col("Raise"))
	S.Rect(0, HEAD - 2, W, 2, 0, accent())
	S.Icon("search", PAD, HEAD / 2 - 9, 18, accent())
	S.Text("LABO DU LÉGISTE", MRP.Font.SmallStrong, PAD + 26, HEAD / 2 - 1, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), W - PAD, HEAD / 2 - 1, Col("Soft"), TEXT_ALIGN_RIGHT)

	 
	S.Rect(0, HEAD, SIDE, H - HEAD - FOOT, 0, Col("Raise"))
	S.Rect(SIDE - 1, HEAD, 1, H - HEAD - FOOT, 0, Col("Border"))
	local y = HEAD + 10
	local entrees = { { id = "mallette", label = ("Mallette (%d)"):format(#d.sachets), icon = "box" } }
	for _, sc in ipairs(d.scenes) do
		entrees[#entrees + 1] = { id = sc.id, label = sc.lieu, icon = sc.generee and "user" or "search", pret = sc.pret }
	end

	for _, e in ipairs(entrees) do
		local actif = V.page == e.id
		if choix("leg.menu." .. tostring(e.id), 6, y, SIDE - 12, 28, e.pret and fit(e.label, MRP.Font.Small, SIDE - 70) or e.label,
			e.icon, actif) and not actif then
			V.page, V.quiz = e.id, nil
			MRP.Play("Tab")
		end
		if e.pret then S.Circle(SIDE - 20, y + 14, 4, MRP.Color.Success) end
		y = y + 32
		if y > H - FOOT - 34 then break end
	end

	S.Rect(0, H - FOOT, W, FOOT, 0, Col("Raise"))
	sys("CLIC DROIT : QUITTER", PAD, H - FOOT / 2, Col("Muted"))
	sys("ANALYSES ADN ET BALISTIQUE", W - PAD, H - FOOT / 2, Col("Muted"), TEXT_ALIGN_RIGHT)
end

 
 
 

local function pageMallette(d)
	S.Text("Mallette", MRP.Font.H3, CX, CT + 10, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys(("%d / %d SCELLÉS"):format(#d.sachets, L.SachetsMax), CX + CW, CT + 10, Col("Soft"), TEXT_ALIGN_RIGHT)

	local y = CT + 32
	local a = d.analyse

	if a then
		local reste = math.max(0, a.fin - CurTime())
		local k = 1 - reste / math.max(a.dur, 1)
		S.Rect(CX, y, CW, 112, MRP.Radius.MD, Col("Raise"))
		helice(CX + 20, y + 12, CW - 40, 40, RealTime())
		S.Bar(CX + 20, y + 66, CW - 40, 10, k, MRP.Grad.Ruban)
		sys(("ANALYSE DE %d SCELLÉ%s"):format(a.n, a.n > 1 and "S" or ""), CX + 20, y + 94, Col("Soft"))
		sys(MRP.Clock(reste), CX + CW - 20, y + 94, Col("Text"), TEXT_ALIGN_RIGHT)
		y = y + 120
	end

	if #d.sachets == 0 then
		if not a then vide("box", "Mallette vide", "Relevez des indices sur une scène de crime", y) end
	else
		local par = math.max(1, math.floor((CB - 44 - y) / LIGNE))
		local page = pager("mallette", math.ceil(#d.sachets / par), CX, CB - 28)
		for i = (page - 1) * par + 1, math.min(#d.sachets, page * par) do
			local x = d.sachets[i]
			ligne(y, "box", ("Scellé n°%d"):format(x.num or 0), x.libelle)
			y = y + LIGNE
		end
	end

	 
	if not a and S.Button("leg.analyser", CX + CW - 170, CB - 30, 170, 30, "Analyser",
		{ variant = "primary", icon = "search", font = MRP.Font.SmallStrong, disabled = #d.sachets == 0 }) then
		agir(L.LABO_ANALYSER)
	end
end

local function lignesScene(sc)
	local out = {}
	if sc.examen then
		local e = sc.examen
		out[#out + 1] = { "user", e.cause, e.mort and "Décédé" or "À terre" }
		out[#out + 1] = { "medkit", (#e.zones > 0) and table.concat(e.zones, ", ") or "Aucune trace visible", "Zones" }
		out[#out + 1] = { "clock", ("Il y a environ %d min"):format(e.minutes or 0), "Faits" }
	end
	for _, r in ipairs(sc.resultats) do
		if r.kind == "adn" then
			out[#out + 1] = { "search", ("Profil %s, %s"):format(r.code or "?", L.Minuscule(r.origine or "")),
				r.concordance and ("Concordance : " .. r.concordance) or r.traits, r.concordance and MRP.Color.Warning or nil }
		else
			out[#out + 1] = { r.kind == "arme" and "ammo" or "box", r.texte or "?", r.kind == "arme" and "Arme" or "Objet" }
		end
	end
	return out
end

local function pageScene(sc)
	local titre = sc.generee and "Corps découvert" or "Scène de crime"
	S.Text(titre, MRP.Font.H3, CX, CT + 10, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local tag, ton = "À compléter", "warning"
	if sc.enAnalyse then tag, ton = "Analyse en cours", "info" elseif sc.pret then tag, ton = "Prête", "success" end
	local pw = pastille(tag, ton, CX + CW, CT + 10)
	local sx = CX + S.TextW(titre, MRP.Font.H3) + 14
	sys(fit(("%s, IL Y A %d MIN"):format(string.upper(sc.lieu), sc.age), MRP.Font.MonoSmall, CX + CW - pw - 12 - sx),
		sx, CT + 11, Col("Soft"))

	local y = CT + 32
	local lignes = lignesScene(sc)

	if #lignes == 0 then
		vide("user", "Corps pas encore examiné", "Mallette en main, regardez le corps et maintenez " .. MRP.Keys.Bind("+use"), y)
	else
		local par = math.max(1, math.floor((CB - 44 - y) / LIGNE))
		local page = pager("scene" .. sc.id, math.ceil(#lignes / par), CX, CB - 28)
		for i = (page - 1) * par + 1, math.min(#lignes, page * par) do
			local l = lignes[i]
			ligne(y, l[1], l[2], l[3], l[4])
			y = y + LIGNE
		end
	end

	if not sc.pret and sc.pourquoi then
		sys(fit(string.upper(sc.pourquoi), MRP.Font.MonoSmall, CW - 320), CX + 116, CB - 14, Col("Muted"))
	end

	local label = sc.generee and "Reconstituer" or "Rendre le rapport"
	if S.Button("leg.rapport." .. sc.id, CX + CW - 190, CB - 30, 190, 30, label,
		{ variant = "primary", icon = sc.generee and "search" or "edit", font = MRP.Font.SmallStrong, disabled = not sc.pret }) then
		if sc.generee then V.quiz = { scene = sc.id } else agir(L.LABO_RAPPORT, function() net.WriteUInt(sc.id, 16) end) end
	end
end

 
local function pageQuiz(sc, d)
	local q = V.quiz
	S.Text("Reconstitution", MRP.Font.H3, CX, CT + 10, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys(fit(string.upper(sc.lieu), MRP.Font.MonoSmall, CW - 180), CX + CW, CT + 11, Col("Soft"), TEXT_ALIGN_RIGHT)

	local function rangee(cle, titre, options, y, h, colonnes)
		sys(titre, CX, y + 6, Col("Soft"))
		y = y + 16
		local gap = 6
		local cw = (CW - gap * (colonnes - 1)) / colonnes
		for i, o in ipairs(options) do
			local c, r = (i - 1) % colonnes, math.floor((i - 1) / colonnes)
			local x, yy = CX + c * (cw + gap), y + r * (h + gap)
			if choix("leg.quiz." .. cle .. i, x, yy, cw, h, o[2], nil, q[cle] == o[1]) then q[cle] = o[1] end
		end
		return y + math.ceil(#options / colonnes) * (h + gap)
	end

	local y = CT + 30
	y = rangee("cause", "CAUSE DU DÉCÈS", d.causes or {}, y, 22, 2)
	y = rangee("agresseurs", "AGRESSEURS", d.agresseurs or {}, y, 22, 3)
	rangee("deroule", "CE QUI S'EST PASSÉ", sc.deroules or {}, y, 20, 1)

	if S.Button("leg.quiz.retour", CX, CB - 30, 100, 30, "Retour", { variant = "ghost", icon = "chevronleft", font = MRP.Font.Small }) then
		V.quiz = nil
	end

	local pret = q.cause ~= nil and q.agresseurs ~= nil and q.deroule ~= nil
	if S.Button("leg.quiz.valider", CX + CW - 190, CB - 30, 190, 30, "Rendre le rapport",
		{ variant = "primary", icon = "check", font = MRP.Font.SmallStrong, disabled = not pret }) then
		agir(L.LABO_RECONSTITUER, function()
			net.WriteUInt(sc.id, 16)
			net.WriteString(q.cause)
			net.WriteUInt(q.agresseurs, 2)
			net.WriteString(q.deroule)
		end)
		V.quiz, V.page = nil, "mallette"
	end
end

 
 
 

local function veille(ent)
	S.Rect(0, 0, W, H, 0, Col("Bg"))
	S.Rect(0, 0, W, 4, 0, accent())

	S.Icon("search", PAD + 16, 46, 40, accent())
	S.Text("LABO", MRP.Font.H1, PAD + 70, 66, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	sys("MÉDECIN LÉGISTE, ANALYSES ADN ET BALISTIQUE", PAD + 70, 100, Col("Soft"))

	local fin, dur = ent:GetNW2Float(L.NW.LaboFin, 0), ent:GetNW2Float(L.NW.LaboDur, 0)

	if fin > CurTime() and dur > 0 then
		local k = math.Clamp(1 - (fin - CurTime()) / dur, 0, 1)
		helice(PAD + 22, 150, W - PAD * 2 - 44, 70, RealTime())
		S.Bar(PAD + 22, 252, W - PAD * 2 - 44 - 130, 12, k, MRP.Grad.Ruban)
		S.Text(math.floor(k * 100) .. " %", MRP.Font.BodyStrong, W - PAD - 22, 258, Col("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		sys("ANALYSE EN COURS", PAD + 22, 290, accent())
	else
		S.Text("En attente de scellés", MRP.Font.BodyStrong, PAD + 22, 196, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if math.floor(RealTime() * 2) % 2 == 0 then S.Rect(PAD + 22, 270, 12, 20, 2, accent()) end
		sys("[" .. MRP.Upper(MRP.Keys.Bind("+use")) .. "] OUVRIR LE LABO", PAD + 44, 280, Col("Muted"))
	end

	sys((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), W - PAD, H - 18, Col("Muted"), TEXT_ALIGN_RIGHT)
end

 
 
 

function L.DrawLabo(ent)
	local D = MRP.Device
	local eye = EyePos()
	if eye:DistToSqr(ent:GetPos()) > D.DrawDist * D.DrawDist then return end

	local surf = L.Ecran
	local o, ang, right, down, normal = S.Place(ent, surf)
	if (eye - o):Dot(normal) <= 0 then return end

	local miroir = (MRP_Bodycam and MRP_Bodycam.LiveRendering) or (MRP_CCTV and MRP_CCTV.Rendering)
	local ouvert = not miroir and S.Focused(ent) and V.ent == ent and istable(V.d)
	local cx, cy
	if ouvert then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	local tier = (not miroir and S.Resolution) and S.Resolution(ent, o, right, surf.width, W) or 1

	cur = ent

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		if miroir then
			S.Rect(0, 0, W, H, 0, Col("Bg"))
			S.Rect(0, 0, W, 4, 0, accent())
		elseif not ouvert then
			veille(ent)
		else
			local d = V.d
			cadre(d)
			if V.page ~= "mallette" and not sceneParId(V.page) then V.page, V.quiz = "mallette", nil end

			if V.page == "mallette" then
				pageMallette(d)
			else
				local sc = sceneParId(V.page)
				if V.quiz and sc.generee then pageQuiz(sc, d) else pageScene(sc) end
			end
		end

		S.End()
	cam.End3D2D()

	cur = nil
end

 
 
 

net.Receive(L.Net.Labo, function()
	local ent = net.ReadEntity()
	local rafraichir = net.ReadBool()
	local d = net.ReadTable() or {}
	d.sachets, d.scenes = d.sachets or {}, d.scenes or {}

	if not IsValid(ent) then return end

	 
	if rafraichir and not (V.ent == ent and S.Focused(ent)) then return end

	V.d = d

	if V.ent ~= ent or not S.Focused(ent) then
		V.ent = ent
		V.page, V.quiz, V.pages = "mallette", nil, {}
		MRP.Play("Click")
		S.Focus(ent, L.Ecran)
	end
end)

hook.Add("Think", "MRP_Legiste.Labo", function()
	if not V.ent then return end
	if not IsValid(V.ent) or not S.Focused(V.ent) then
		V.ent, V.d, V.quiz = nil, nil, nil
	end
end)

