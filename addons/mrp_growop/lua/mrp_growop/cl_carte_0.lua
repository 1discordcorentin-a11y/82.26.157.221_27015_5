-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_carte.lua


























MRP_GROWOP = MRP_GROWOP or {}

local Co = MRP_GROWOP.Cours
local Carte = MRP_GROWOP.Carte or {}
MRP_GROWOP.Carte = Carte

 
 
 

net.Receive(Co.NET, function()
	Co.Lire()
	hook.Run("MRP_GROWOP.CoursRecus")
end)

 
function Carte.Demander()
	if next(Co.Taux) ~= nil then return end
	net.Start(Co.NET_DEMANDE)
	net.SendToServer()
end

 
 
 

 
 
local VILLES = {
	california = { 34.05, -118.24 },    
	jamaica    = { 17.97, -76.79 },     
	amsterdam  = { 52.37, 4.90 },
	tokyo      = { 35.68, 139.69 },
	sydney     = { -33.87, 151.21 },
	taiwan     = { 25.03, 121.56 },     
	tansania   = { -6.79, 39.21 },      
	chile      = { -33.45, -70.67 },    
	paris      = { 48.86, 2.35 },
	kiev       = { 50.45, 30.52 },
	moscow     = { 55.76, 37.62 },
	newyork    = { 40.71, -74.01 },
	beijing    = { 39.90, 116.40 },
}

 
local function lonLat(m)
	if not m.mrpLonLat then
		local nom = m.img and not m.img:IsError() and m.img:GetName() or ""
		local v = VILLES[string.lower(string.GetFileFromFilename(nom)):gsub("%.png$", "")]
		 
		 
		m.mrpLonLat = v and { v[2], v[1] } or { (m.pos.x - 3.4) / 4.11 - 180, (331 - m.pos.y) / 3.64 }
	end
	return m.mrpLonLat[1], m.mrpLonLat[2]
end

 
local function stockIci(id)
	local m = zgo2.Marketplace.List[id]
	local out, n = {}, 0
	for _, data in pairs(m and m.Cargo or {}) do
		local cfg = zgo2.Cargo.Get(data[1])
		local cle = Co.Cle(data)
		if cfg and cle then
			out[cle] = (out[cle] or 0) + cfg.GetAmount(data)
			n = n + 1
		end
	end
	return out, n
end

local function prixDe(id, drogue)
	return drogue.prix * Co.TauxDe(id, drogue.cle) / 100
end

 
local function tendance(id, cle)
	local a = Co.Avant[id] and Co.Avant[id][cle]
	local t = Co.Taux[id] and Co.Taux[id][cle]
	if not a or not t or a == t then return 0 end
	return t > a and 1 or -1
end

local function tonTendance(sens)
	if sens > 0 then return MRP.Color.Success end
	if sens < 0 then return MRP.Color.Warning end
	return MRP.Color.TextMuted
end

local function fleche(sens, x, y, taille)
	if sens == 0 then return end
	MRP.Icon(sens > 0 and "arrowup" or "arrowdown", x, y, taille, tonTendance(sens))
end

 
local function classement(drogue)
	local out = {}
	for id in pairs(zgo2.Marketplace.List) do
		out[#out + 1] = { id = id, prix = prixDe(id, drogue) }
	end
	table.sort(out, function(a, b)
		if a.prix ~= b.prix then return a.prix > b.prix end
		return a.id < b.id
	end)
	return out
end

local function kilo()
	local u = (zgo2.config and zgo2.config.UoM) or "g"
	return u == "g" and "1" .. MRP_GROWOP.NB .. "kg" or (MRP.Number(Co.UNITES) .. MRP_GROWOP.NB .. u)
end

 
 
 

local CARTE = {
	fichier = "modernlyrp/growop/carte_monde_v1.png",
	largeur = 2048, hauteur = 929, hauteurTex = 1024,    
	latHaut = 78, latBas = -56,
}

local function miller(lat)
	local p = math.rad(math.Clamp(lat, -89, 89))
	return 1.25 * math.log(math.tan(math.pi / 4 + 0.4 * p))
end
local Y_HAUT, Y_BAS = miller(CARTE.latHaut), miller(CARTE.latBas)

local matCarte
local function fondCarte()
	if matCarte == nil then
		matCarte = Material(CARTE.fichier, "smooth mips")
		if matCarte:IsError() then matCarte = false end
	end
	return matCarte or nil
end

 
 
 
 
 
 
 
 
 

local DIRECTIONS = {
	{ 1, 0 }, { -1, 0 }, { 0, -1 }, { 0, 1 },
	{ 1, -1 }, { -1, -1 }, { 1, 1 }, { -1, 1 },
}

local function chevauche(a, b)
	return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

local function placer(points, ordre, tailles, w, h)
	local pris, out = {}, {}
	local rp = MRP.S(7)
	local ecart = MRP.S(8)

	local obstacles = {}
	for id, p in pairs(points) do
		obstacles[id] = { x = p.x - rp, y = p.y - rp, w = rp * 2, h = rp * 2 }
	end

	for _, id in ipairs(ordre) do
		local p, t = points[id], tailles[id]
		local choisi, moindre, moindreN = nil, nil, math.huge

		for rang = 0, 3 do
			local d = ecart + rang * MRP.S(18)
			for _, dir in ipairs(DIRECTIONS) do
				local bx = dir[1] > 0 and p.x + d or (dir[1] < 0 and p.x - d - t.w or p.x - t.w / 2)
				local by = dir[2] > 0 and p.y + d or (dir[2] < 0 and p.y - d - t.h or p.y - t.h / 2)
				local r = { x = math.floor(bx), y = math.floor(by), w = t.w, h = t.h }

				if r.x >= 0 and r.y >= 0 and r.x + r.w <= w and r.y + r.h <= h then
					local n = 0
					for _, q in ipairs(pris) do if chevauche(r, q) then n = n + 1 end end
					for oid, o in pairs(obstacles) do if oid ~= id and chevauche(r, o) then n = n + 1 end end
					if n == 0 then choisi = r break end
					if n < moindreN then moindre, moindreN = r, n end
				end
			end
			if choisi then break end
		end

		choisi = choisi or moindre or { x = p.x + ecart, y = p.y - t.h / 2, w = t.w, h = t.h }
		pris[#pris + 1] = choisi
		out[id] = choisi
	end

	return out
end

 
 
 

 
 
 
 
function Carte.Construire(parent, etat, ouvrirMarche)
	Carte.Demander()

	local drogues = Co.Drogues(LocalPlayer())
	if #drogues == 0 then
		return MRP_GROWOP.UI.Vide(parent, "pin", "Rien à vendre à l'étranger", "Aucune marchandise que vous puissiez exporter.")
	end

	 
	local parCle = {}
	for _, d in ipairs(drogues) do parCle[d.cle] = d end
	if not parCle[etat.drogue] then
		local total = {}
		for id in pairs(zgo2.Marketplace.List) do
			for cle, q in pairs((stockIci(id))) do total[cle] = (total[cle] or 0) + q end
		end
		local mieux, max = drogues[1].cle, 0
		for cle, q in pairs(total) do
			if parCle[cle] and q > max then mieux, max = cle, q end
		end
		etat.drogue = mieux
	end
	local function drogue() return parCle[etat.drogue] or drogues[1] end

	 
	local barre = vgui.Create("DPanel", parent)
	barre:Dock(TOP)
	barre:SetTall(MRP.S(40))
	barre:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	barre.decalage = 0

	local function pastilles(w)
		surface.SetFont(MRP.Font.SmallStrong)
		local pad, gap = MRP.S(MRP.Space.SM), MRP.S(MRP.Space.XS)

		 
		local largeur = 0
		for _, d in ipairs(drogues) do largeur = largeur + surface.GetTextSize(d.nom) + pad * 2 + gap end
		if largeur - gap > w then pad = MRP.S(MRP.Space.XS) gap = MRP.S(MRP.Space.XXS) end

		local out, x = {}, -barre.decalage
		for _, d in ipairs(drogues) do
			local tw = surface.GetTextSize(d.nom)
			out[#out + 1] = { d = d, x = x, w = tw + pad * 2 }
			x = x + tw + pad * 2 + gap
		end
		return out, x + barre.decalage - gap
	end

	barre.Paint = function(s, w, h)
		local liste = pastilles(w)
		local mx, my = s:CursorPos()
		for _, p in ipairs(liste) do
			if p.x + p.w < 0 or p.x > w then continue end
			local choisi = p.d.cle == etat.drogue
			local survol = s:IsHovered() and mx >= p.x and mx < p.x + p.w
			local r = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(p.x, 0, p.w, h, r, choisi and MRP.Color.Text or (survol and MRP.Color.SurfaceHover or MRP.Color.Surface))
			if not choisi then MRP.Draw.Outline(p.x, 0, p.w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border) end
			MRP_GROWOP.UI.Texte(p.d.nom, "SmallStrong", p.x + p.w / 2, h / 2, choisi and MRP.Color.TextInverse or MRP.Color.TextSoft, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	barre.OnMousePressed = function(s, code)
		if code ~= MOUSE_LEFT then return end
		local mx = s:CursorPos()
		for _, p in ipairs((pastilles(s:GetWide()))) do
			if mx >= p.x and mx < p.x + p.w then
				if etat.drogue ~= p.d.cle then
					MRP.Play("Select")
					etat.drogue = p.d.cle
					if s.OnDrogue then s:OnDrogue() end
				end
				return
			end
		end
	end
	barre.OnMouseWheeled = function(s, delta)
		local _, total = pastilles(s:GetWide())
		s.decalage = math.Clamp(s.decalage - delta * MRP.S(60), 0, math.max(0, total - s:GetWide()))
		return true
	end
	barre:SetCursor("hand")

	 
	local droite = vgui.Create("Panel", parent)
	droite:Dock(RIGHT)
	droite:SetWide(MRP.S(340))
	droite:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)

	local entete = vgui.Create("DPanel", droite)
	entete:Dock(TOP)
	entete:SetTall(MRP.S(52))
	entete.Paint = function(s, w, h)
		MRP_GROWOP.UI.Texte("Où vendre " .. drogue().nom, "BodyStrong", 0, MRP.S(4), MRP.Color.Text, w)
		MRP_GROWOP.UI.Texte("Prix pour " .. kilo() .. ", au cours du jour.", "Small", 0, MRP.S(28), MRP.Color.TextMuted, w)
	end

	local liste = MRP_GROWOP.UI.Liste(droite)

	local function remplir()
		if not IsValid(liste) then return end
		liste:Clear()
		local d = drogue()
		for rang, e in ipairs(classement(d)) do
			local id = e.id
			local m = zgo2.Marketplace.List[id]
			local l = vgui.Create("DButton")
			l:SetText("")
			l:SetTall(MRP.S(60))
			l.Paint = function(s, w, h)
				if s:IsHovered() then etat.survolListe = id elseif etat.survolListe == id then etat.survolListe = nil end

				local r = MRP.S(MRP.Radius.LG)
				local vise = etat.survolListe == id or etat.survolCarte == id
				MRP.Draw.RoundedBox(0, 0, w, h, r, vise and MRP.Color.SurfaceHover or MRP.Color.Surface)
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), rang == 1 and MRP.Color.PrimaryEdge or MRP.Color.Border)

				local pad = MRP.S(MRP.Space.SM)
				local q = stockIci(id)[d.cle]
				MRP_GROWOP.UI.Texte(m.name or "?", "BodyStrong", pad, pad - MRP.S(2), MRP.Color.Text, w * 0.55)
				local sous = q and ("Vous y avez " .. MRP_GROWOP.UI.Grammes(q)) or ("Nouveau cours dans " .. MRP_GROWOP.UI.Chrono(Co.ProchainChangement(id) - CurTime()))
				MRP_GROWOP.UI.Texte(sous, "Small", pad, pad + MRP.S(22), q and MRP.Color.Primary or MRP.Color.TextMuted, w * 0.6)

				local ic = MRP.S(16)
				local sens = tendance(id, d.cle)
				local px = w - pad - (sens ~= 0 and ic + MRP.S(4) or 0)
				MRP_GROWOP.UI.Texte(MRP_GROWOP.UI.Argent(prixDe(id, d)), "BodyStrong", px, h / 2, MRP.Color.Text, w * 0.4, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				fleche(sens, w - pad - ic, h / 2 - ic / 2, ic)
			end
			l.DoClick = function() MRP.Play("Click") ouvrirMarche(id) end
			liste:Add(l)
		end
	end
	remplir()

	barre.OnDrogue = function() remplir() end
	hook.Add("MRP_GROWOP.CoursRecus", liste, function() remplir() end)

	 
	local carte = vgui.Create("DPanel", parent)
	carte:Dock(FILL)
	carte:SetCursor("arrow")

	 
	local function cadre(w, h)
		local pad = MRP.S(MRP.Space.SM)
		local ratio = CARTE.largeur / CARTE.hauteur
		local cw, ch = w - pad * 2, h - pad * 2
		if cw / ch > ratio then cw = ch * ratio else ch = cw / ratio end
		return math.floor((w - cw) / 2), math.floor((h - ch) / 2), math.floor(cw), math.floor(ch)
	end

	local function projeter(cx, cy, cw, ch, lon, lat)
		return cx + (lon + 180) / 360 * cw, cy + (Y_HAUT - miller(lat)) / (Y_HAUT - Y_BAS) * ch
	end

	local etiquettes, etiquettesCle

	carte.Paint = function(s, w, h)
		local r = MRP.S(MRP.Radius.LG)
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Sunken)

		local cx, cy, cw, ch = cadre(w, h)

		 
		local cle = cw .. "x" .. ch
		local fond = fondCarte()
		if fond then
			local c = MRP.Color.BorderStrong
			surface.SetMaterial(fond)
			surface.SetDrawColor(c.r, c.g, c.b, 255)
			surface.DrawTexturedRectUV(cx, cy, cw, ch, 0, 0, 1, CARTE.hauteur / CARTE.hauteurTex)
		end

		local d = drogue()
		local points = {}
		for id, m in pairs(zgo2.Marketplace.List) do
			local lon, lat = lonLat(m)
			local x, y = projeter(cx, cy, cw, ch, lon, lat)
			points[id] = { x = math.floor(x), y = math.floor(y) }
		end

		 
		 
		local sid = LocalPlayer():SteamID64()
		for _, t in pairs(zgo2.Marketplace.Transfers or {}) do
			if t.Player64 ~= sid or (t.ArivalTime or 0) <= CurTime() then continue end
			local a, b = points[t.StartID], points[t.DestinationID]
			if not a or not b then continue end

			local duree = math.max(1, t.TravelDuration or 1)
			local frac = math.Clamp(1 - (t.ArivalTime - CurTime()) / duree, 0, 1)
			local mx, my = (a.x + b.x) / 2, (a.y + b.y) / 2 - math.abs(b.x - a.x) * 0.18 - MRP.S(12)
			local function bez(u) return (1 - u) ^ 2 * a.x + 2 * (1 - u) * u * mx + u * u * b.x, (1 - u) ^ 2 * a.y + 2 * (1 - u) * u * my + u * u * b.y end

			local px, py = a.x, a.y
			local N = 24
			for i = 1, N do
				local u = i / N
				local qx, qy = bez(u)
				if i % 2 == 1 then MRP.Draw.Stroke(px, py, qx, qy, MRP.S(2), MRP.Alpha(MRP.Color.TextSoft, 160)) end
				px, py = qx, qy
			end
			local ox, oy = bez(frac)
			MRP.Draw.Circle(ox, oy, MRP.S(5), MRP.Color.Primary)
		end

		 
		local cl = classement(d)
		local ordre, tailles, textes = {}, {}, {}
		surface.SetFont(MRP.Font.SmallStrong)
		local ic = MRP.S(14)
		local sig = {}
		for _, e in ipairs(cl) do
			local txt = MRP_GROWOP.UI.Argent(e.prix)
			local tw, th = surface.GetTextSize(txt)
			local sens = tendance(e.id, d.cle)
			ordre[#ordre + 1] = e.id
			textes[e.id] = { txt = txt, sens = sens }
			tailles[e.id] = { w = tw + MRP.S(16) + (sens ~= 0 and ic + MRP.S(2) or 0), h = th + MRP.S(8) }
			sig[#sig + 1] = e.id .. txt .. sens
		end
		local cleEt = cle .. table.concat(sig, "|")
		if etiquettesCle ~= cleEt then
			etiquettesCle = cleEt
			etiquettes = placer(points, ordre, tailles, w, h)
		end

		 
		local mx, my = s:CursorPos()
		s.sous = nil
		if s:IsHovered() then
			local best, bd = nil, MRP.S(16) ^ 2
			for id, p in pairs(points) do
				local dd = (p.x - mx) ^ 2 + (p.y - my) ^ 2
				if dd < bd then best, bd = id, dd end
			end
			if not best then
				for id, e in pairs(etiquettes) do
					if mx >= e.x and mx < e.x + e.w and my >= e.y and my < e.y + e.h then best = id break end
				end
			end
			s.sous = best
		end
		etat.survolCarte = s.sous

		local meilleur = ordre[1]
		local survol = s.sous or etat.survolListe

		 
		for id, e in pairs(etiquettes) do
			local p = points[id]
			if not p then continue end
			local ex = math.Clamp(p.x, e.x, e.x + e.w)
			local ey = math.Clamp(p.y, e.y, e.y + e.h)
			if (ex - p.x) ^ 2 + (ey - p.y) ^ 2 > MRP.S(14) ^ 2 then
				MRP.Draw.Stroke(p.x, p.y, ex, ey, MRP.S(1), MRP.Color.BorderStrong)
			end
		end

		 
		for id, p in pairs(points) do
			local _, n = stockIci(id)
			local vise = survol == id
			if n > 0 then MRP.Draw.Circle(p.x, p.y, MRP.S(vise and 10 or 9), MRP.Alpha(MRP.Color.Primary, 90)) end
			MRP.Draw.Circle(p.x, p.y, MRP.S(vise and 6 or 4.5), id == meilleur and MRP.Color.Primary or (vise and MRP.Color.Text or MRP.Color.TextSoft))
		end

		for id, e in pairs(etiquettes) do
			local tx = textes[id]
			if not tx then continue end
			local rr = MRP.S(MRP.Radius.MD)
			local fg
			if id == meilleur then
				MRP.Draw.GradientRounded(e.x, e.y, e.w, e.h, rr, MRP.Grad.Ruban)
				fg = MRP.Color.TextOnBrand
			else
				MRP.Draw.RoundedBox(e.x, e.y, e.w, e.h, rr, survol == id and MRP.Color.SurfaceHover or MRP.Color.Surface)
				MRP.Draw.Outline(e.x, e.y, e.w, e.h, rr, MRP.S(MRP.Stroke.Hair), survol == id and MRP.Color.BorderStrong or MRP.Color.Border)
				fg = MRP.Color.Text
			end
			MRP_GROWOP.UI.Texte(tx.txt, "SmallStrong", e.x + MRP.S(8), e.y + e.h / 2, fg, nil, nil, TEXT_ALIGN_CENTER)
			if tx.sens ~= 0 then
				local col = id == meilleur and MRP.Color.TextOnBrand or tonTendance(tx.sens)
				MRP.Icon(tx.sens > 0 and "arrowup" or "arrowdown", e.x + e.w - MRP.S(8) - ic, e.y + (e.h - ic) / 2, ic, col)
			end
		end

		s:SetCursor(s.sous and "hand" or "arrow")

		if s.sous then s:PeindreFiche(s.sous, points[s.sous], w, h, mx, my) end
	end

	 
	function carte:PeindreFiche(id, p, w, h, mx, my)
		local m = zgo2.Marketplace.List[id]
		if not m or not p then return end
		local stock = stockIci(id)
		local pad = MRP.S(MRP.Space.SM)
		local ligne = MRP.S(24)
		local fw = MRP.S(300)
		local fh = pad * 2 + MRP.S(48) + #drogues * ligne + MRP.S(28)

		local fx = p.x + MRP.S(18)
		if fx + fw > w - pad then fx = p.x - MRP.S(18) - fw end
		local fy = math.Clamp(p.y - fh / 2, pad, math.max(pad, h - fh - pad))
		fx = math.Clamp(fx, pad, math.max(pad, w - fw - pad))

		local r = MRP.S(MRP.Radius.LG)
		MRP.Draw.RoundedBox(fx, fy, fw, fh, r, MRP.Color.Elevated or MRP.Color.Surface)
		MRP.Draw.Outline(fx, fy, fw, fh, r, MRP.S(MRP.Stroke.Hair), MRP.Color.BorderStrong)

		local x, y = fx + pad, fy + pad
		MRP_GROWOP.UI.Texte(m.name or "?", "BodyStrong", x, y, MRP.Color.Text, fw - pad * 2)
		MRP_GROWOP.UI.Texte("Nouveau cours dans " .. MRP_GROWOP.UI.Chrono(Co.ProchainChangement(id) - CurTime()), "Small", x, y + MRP.S(24), MRP.Color.TextMuted, fw - pad * 2)
		y = y + MRP.S(52)

		local ic = MRP.S(14)
		for _, d in ipairs(drogues) do
			local choisi = d.cle == etat.drogue
			if choisi then MRP.Draw.RoundedBox(fx + MRP.S(4), y - MRP.S(1), fw - MRP.S(8), ligne, MRP.S(MRP.Radius.SM), MRP.Color.SurfaceHover) end
			local q = stock[d.cle]
			MRP_GROWOP.UI.Texte(d.nom, choisi and "SmallStrong" or "Small", x, y + ligne / 2, choisi and MRP.Color.Text or MRP.Color.TextSoft, fw * 0.45, nil, TEXT_ALIGN_CENTER)
			if q then MRP_GROWOP.UI.Texte(MRP_GROWOP.UI.Grammes(q), "Small", x + fw * 0.45, y + ligne / 2, MRP.Color.Primary, fw * 0.22, nil, TEXT_ALIGN_CENTER) end
			local sens = tendance(id, d.cle)
			MRP_GROWOP.UI.Texte(MRP_GROWOP.UI.Argent(prixDe(id, d)), "SmallStrong", fx + fw - pad - ic - MRP.S(4), y + ligne / 2, MRP.Color.Text, fw * 0.3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			fleche(sens, fx + fw - pad - ic, y + (ligne - ic) / 2, ic)
			y = y + ligne
		end

		MRP_GROWOP.UI.Texte("Cliquer pour ouvrir ce marché", "Small", x, fy + fh - pad, MRP.Color.TextMuted, fw - pad * 2, nil, TEXT_ALIGN_BOTTOM)
	end

	carte.OnMousePressed = function(s, code)
		if code == MOUSE_LEFT and s.sous then
			MRP.Play("Click")
			ouvrirMarche(s.sous)
		end
	end

	return carte
end

