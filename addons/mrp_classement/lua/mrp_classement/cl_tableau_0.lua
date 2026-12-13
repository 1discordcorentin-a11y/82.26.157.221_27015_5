-- oink.industries
-- lua source: addons/mrp_classement/lua/mrp_classement/cl_tableau.lua























local C = MRP_Classement
local S = MRP.Screen
local Col = S.Col

C.Recu = C.Recu or nil           
C.Masque = C.Masque or false     

net.Receive(C.Net.Donnees, function()
	local data = MRP.Net.ReadTable(64000)

	if istable(data) then
		C.Recu = data
		C.RecuLe = os.time()
		hook.Run("MRP_Classement.Donnees", data)
	end
end)

net.Receive(C.Net.Etat, function()
	C.Masque = net.ReadBool()
	hook.Run("MRP_Classement.Etat", C.Masque)
end)

function C.Demander()
	net.Start(C.Net.Demander)
	net.SendToServer()
end

function C.SetMasque(on)
	net.Start(C.Net.Masquer)
	net.WriteBool(on == true)
	net.SendToServer()

	C.Masque = on == true      
end

hook.Add("InitPostEntity", "MRP_Classement.Demander", function()
	timer.Simple(4, C.Demander)
end)

 
 
 

local function libelle(id)
	for _, p in ipairs(C.Periodes) do
		if p.id == id then return p.label end
	end

	return id
end

local function ilYa(t)
	local d = math.max(0, os.time() - (tonumber(t) or 0))

	if d < 60 then return "à l'instant" end
	if d < 3600 then return ("il y a %d min"):format(math.floor(d / 60)) end

	return ("il y a %d h"):format(math.floor(d / 3600))
end

 
local function periodeCourante(data)
	local list = data and data.periodes or {}

	if #list == 0 then return nil, 0, 0, 0 end

	local tour = C.Defilement()
	local t = CurTime() / tour
	local i = math.floor(t) % #list + 1

	return list[i], t - math.floor(t), i, #list
end

 
local function montant(v, x, y, font, col, iconCol)
	local text = MRP_Gold and MRP_Gold.Format(v) or tostring(v)
	local tw = S.TextW(text, font)
	local is = 22

	S.Text(text, font, x, y, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	S.Icon("gold", x - tw - 8 - is, y - is / 2, is, iconCol)
end

 
local function pastille(text, x, y, fg, bg, font)
	font = font or MRP.Font.Micro

	local w, h = S.TextW(text, font) + 16, 24

	S.Rect(x, y - h / 2, w, h, MRP.Radius.Pill, bg)
	S.Text(text, font, x + w / 2, y, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 

local sin, cos, floor, max, min = math.sin, math.cos, math.floor, math.max, math.min

 
local function podium(i)
	local P = MRP.Grad.Podium

	if P and P[i] then return P[i] end

	return ({ MRP.Grad.Warning, MRP.Grad.Steel, MRP.Grad.Brand })[i]
end

 
local function A(col, a)
	return MRP.Alpha(col, floor(math.Clamp(a, 0, 255) / 5) * 5)
end









local faisceau = CreateMaterial("mrp_classement_faisceau", "UnlitGeneric", {
	["$basetexture"] = "gui/center_gradient",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
})

 
 
local pos = Vector()

local function sommet(x, y, u, v, col, a)
	pos.x, pos.y = x, y
	mesh.Position(pos)
	mesh.TexCoord(0, u, v)
	mesh.Color(col.r, col.g, col.b, a)
	mesh.AdvanceVertex()
end

 
local function projecteurs(W, H, force)
	if faisceau:IsError() then return end

	local k = S.K()
	local t = RealTime()
	local col = MRP.Brand.Peach

	render.SetMaterial(faisceau)
	mesh.Begin(MATERIAL_QUADS, 3)

	for i, fx in ipairs({ 0.2, 0.5, 0.8 }) do
		local x0 = W * fx
		 
		local x1 = x0 + sin(t * 0.22 + i * 2.1) * W * 0.08
		local w0, w1 = W * 0.02, W * 0.11
		local a = (34 + 10 * sin(t * 0.5 + i)) * (force or 1)

		 
		 
		sommet((x0 - w0) * k, 0, 0, 0.5, col, a)
		sommet((x0 + w0) * k, 0, 1, 0.5, col, a)
		sommet((x1 + w1) * k, H * k, 1, 0.5, col, a * 0.15)
		sommet((x1 - w1) * k, H * k, 0, 0.5, col, a * 0.15)
	end

	mesh.End()
end

 
local tour = {}

local function pourtour(W, H)
	local key = W .. "x" .. H

	if tour[key] then return tour[key] end

	local inset, step, pts = 12, 16, {}

	local function run(x0, y0, x1, y1)
		local n = max(1, floor(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) / step))

		for i = 0, n - 1 do pts[#pts + 1] = { x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n } end
	end

	run(inset, inset, W - inset, inset)
	run(W - inset, inset, W - inset, H - inset)
	run(W - inset, H - inset, inset, H - inset)
	run(inset, H - inset, inset, inset)

	tour[key] = pts

	return pts
end

 
 
 
 
local halo = CreateMaterial("mrp_classement_halo", "UnlitGeneric", {
	["$basetexture"] = "particle/particle_glow_04",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$additive"] = 1,
	["$nocull"] = 1,
	["$ignorez"] = 1,
})

 
local function cometes(W, H)
	if halo:IsError() then return end

	local pts = pourtour(W, H)
	local n = #pts
	local trail = 12
	local head = RealTime() * 0.06 * n
	local k = S.K()
	local peach, text = MRP.Brand.Peach, MRP.Color.Text

	render.SetMaterial(halo)
	mesh.Begin(MATERIAL_QUADS, trail * 2)

	for c = 0, 1 do
		local h = floor(head + c * n / 2)

		for j = 0, trail - 1 do
			local p = pts[(h - j) % n + 1]
			local life = 1 - j / trail
			local r = (5 + 9 * life) * k
			local x, y = p[1] * k, p[2] * k
			local col = j == 0 and text or peach
			local a = 255 * life

			sommet(x - r, y - r, 0, 0, col, a)
			sommet(x + r, y - r, 1, 0, col, a)
			sommet(x + r, y + r, 1, 1, col, a)
			sommet(x - r, y + r, 0, 1, col, a)
		end
	end

	mesh.End()
end

 
local function reflet(rx, ry, rw, rh)
	local t = (RealTime() % 6) / 1.4

	if t >= 1 then return end

	local band = rw * 0.18
	local bx = rx - band + (rw + band) * t
	local x0, x1 = max(rx, bx), min(rx + rw, bx + band)

	if x1 > x0 then S.Rect(x0, ry, x1 - x0, rh, 0, A(MRP.Color.Text, 22 * sin(t * math.pi))) end
end






local function vide(icon, title, sub, x, y, w, h)
	local c = Col("Border")

	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Sunken"))

	for p = x, x + w - 1, 11 do
		local len = min(6, x + w - p)
		S.Rect(p, y, len, 1, 0, c)
		S.Rect(p, y + h - 1, len, 1, 0, c)
	end

	for p = y, y + h - 1, 11 do
		local len = min(6, y + h - p)
		S.Rect(x, p, 1, len, 0, c)
		S.Rect(x + w - 1, p, 1, len, 0, c)
	end

	local s = 34
	local ty = y + (h - s) / 2

	S.Rect(x + 12, ty, s, s, MRP.Radius.SM, Col("ControlBg"))
	S.Icon(icon, x + 12 + s / 4, ty + s / 4, s / 2, Col("TextDisabled"))

	local tx = x + 12 + s + 12
	local room = w - (tx - x) - 12

	S.Text(S.Fit(MRP.Upper(title), MRP.Font.Micro, room), MRP.Font.Micro, tx, y + h / 2 - (sub and 9 or 0),
		Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if sub then
		S.Text(S.Fit(sub, MRP.Font.Small, room), MRP.Font.Small, tx, y + h / 2 + 10,
			Col("TextDisabled"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

 
 
 
 
 
 
 
local function colonne(x, y, w, h, titre, icon, lignes, entete, opts)
	opts = opts or {}

	local pad = 22
	local headH = 70

	S.Rect(x, y, w, h, MRP.Radius.XL, Col("Raise"))

	 
	local icx, icy = x + pad + 20, y + headH / 2

	S.Circle(icx, icy, 24, MRP.Color.PrimarySoft)
	S.Icon(icon, icx - 13, icy - 13, 26, MRP.Color.Accent)
	S.Text(titre, MRP.Font.H3, x + pad + 54, icy, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if entete then entete(x + pad, icy, w - pad * 2) end

	local top = y + headH
	local rowH = (h - headH - pad / 2) / C.Places

	if not lignes then
		S.Text("Chargement du classement…", MRP.Font.Body, x + w / 2, top + (h - headH) / 2, Col("Muted"),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	if #lignes == 0 then
		vide(icon, "Aucun classé", "Les premiers noms prendront place ici", x + pad / 2, top + 3, w - pad, 58)
		return
	end

	for i = 1, C.Places do
		local e = lignes[i]
		local ry = top + (i - 1) * rowH
		local cy = ry + rowH / 2
		local rx, rw = x + pad / 2, w - pad
		local mx = rx + 30

		if not e then
			 
			S.Text(tostring(i), MRP.Font.Title, mx, cy, Col("Track"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			local fg = Col("Text")

			if i == 1 then
				S.Rect(rx, ry + 3, rw, rowH - 6, MRP.Radius.LG, Col("Bg"))
				S.Outline(rx, ry + 3, rw, rowH - 6, MRP.Radius.LG, 2, A(MRP.Brand.Peach, 120))

				if opts.vivant then reflet(rx, ry + 3, rw, rowH - 6) end
				if opts.live then opts.live.reflets[#opts.live.reflets + 1] = { rx, ry + 3, rw, rowH - 6 } end
			elseif i % 2 == 0 then
				S.Rect(rx, ry + 3, rw, rowH - 6, MRP.Radius.LG, Col("Bg"))
			end

			 
			if i <= 3 then
				local r = min(rowH / 2 - 5, i == 1 and 20 or 17)

				if i == 1 and opts.vivant then
					 
					local pulse = 0.5 + 0.5 * sin(RealTime() * 2.4)

					S.Circle(mx, cy, r + 3 + 4 * pulse, A(podium(1)[2].col, 70 * (1 - pulse) + 30))
				end

				if i == 1 and opts.live then opts.live.pouls[#opts.live.pouls + 1] = { mx, cy, r } end

				S.Grad(mx - r, cy - r, r * 2, r * 2, r, podium(i), 45)
				S.Text(tostring(i), MRP.Font.Title, mx, cy, MRP.Color.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				S.Text(tostring(i), MRP.Font.Title, mx, cy, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			 
			 
			local font = i <= 3 and MRP.Font.H3 or MRP.Font.Title
			local valeur, vw

			if e.pts then
				local n = tonumber(e.v) or 0

				valeur = n == 1 and "1 pt" or (string.Comma(n) .. " pts")
				vw = S.TextW(valeur, font)

				S.Text(valeur, font, rx + rw - 16, cy, fg, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			else
				valeur = MRP_Gold and MRP_Gold.Format(e.v) or tostring(e.v)
				vw = S.TextW(valeur, font) + 30

				montant(e.v, rx + rw - 16, cy, font, fg, MRP.Color.Accent)
			end

			 
			local ex = rx + rw - 16 - vw - 14
			local d = tonumber(e.d)

			if e.new then
				local t = "nouveau"
				local tw = S.TextW(t, MRP.Font.Micro) + 16

				pastille(t, ex - tw, cy, MRP.Color.Info, MRP.Color.InfoSoft)
				ex = ex - tw - 10
			elseif d and d ~= 0 then
				local up = d > 0
				local t = tostring(math.abs(d))
				local c = up and MRP.Color.Success or MRP.Color.Danger
				local tw = S.TextW(t, MRP.Font.SmallStrong)

				S.Text(t, MRP.Font.SmallStrong, ex, cy, c, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				S.Icon(up and "arrowup" or "arrowdown", ex - tw - 22, cy - 9, 18, c)
				ex = ex - tw - 30
			end

			 
			 
			local nx = rx + 64

			if e.c and MRP_Gang and MRP_Gang.Color then
				S.Circle(nx + 7, cy, 7, MRP_Gang.Color(e.c))
				nx = nx + 22
			end

			local nameFont = i <= 3 and MRP.Font.H3 or MRP.Font.Title
			local badgeW = e.u and (S.TextW("ULTRA", MRP.Font.Micro) + 16 + 32) or 0
			 
			 
			local pill = e.u and (ex - nx - badgeW - 12) >= 110
			if e.u and not pill then badgeW = 30 end
			local name = S.Fit(tostring(e.n or "?"), nameFont, math.max(40, ex - nx - badgeW - 12))

			S.Text(name, nameFont, nx, cy, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if e.u then
				local bx = nx + S.TextW(name, nameFont) + 12

				S.Icon("vip", bx + 6, cy - 9, 18, MRP.Color.Accent)
				if pill then pastille("ULTRA", bx + 28, cy, MRP.Color.Accent, MRP.Color.PrimarySoft) end
			end
		end
	end

	 
	 
	if (opts.fondu or 0) > 0.01 then
		S.Rect(x, top, w, h - headH, MRP.Radius.XL, A(Col("Raise"), 255 * opts.fondu))
	end

	if opts.live and opts.fondable then opts.live.fondus[#opts.live.fondus + 1] = { x, top, w, h - headH } end
end

 
 
 

 
local function fonduPeriode(frac)
	if frac < 0.04 then return 1 - frac / 0.04 end
	if frac > 0.97 then return (frac - 0.97) / 0.03 end

	return 0
end

 
local function messages(data)
	local out = {}

	if data and data.organisations then
		out[#out + 1] = "Organisations : tenez vos territoires, chaque heure compte"
		out[#out + 1] = ("Saison %d : les trois premières organisations reçoivent une prime"):format(data.saisonOrga or 1)
	end

	out[#out + 1] = "Ne pas apparaître ici : Échap > Options > Classements"

	return out
end

 
 
 
 
 
 
 
function C.Paint(W, H, opts)
	opts = opts or {}

	local data = C.Recu
	 
	 
	local pad = opts.sansEntete and 0 or 34
	local statique = opts.statique == true
	local vivant = opts.mural and not statique
	local live = statique and { reflets = {}, pouls = {}, fondus = {} } or nil

	if not opts.sansEntete then
		S.Rect(0, 0, W, H, opts.mural and MRP.Radius.None or MRP.Radius.XL, Col("Bg"))
	end

	if vivant then
		projecteurs(W, H)
		cometes(W, H)
	end

	 
	local headH = opts.sansEntete and 0 or 96
	local mark = 0
	local orgas = data and data.organisations

	if opts.sansEntete then
		 
	elseif MRP.Logo and MRP.Logo.DrawMark then
		local k = S.K()
		mark = (MRP.Logo.DrawMark(pad * k, (headH / 2 - 30) * k, 60 * k) or 0) / k
	end

	if not opts.sansEntete then
		local tx = pad + (mark > 0 and mark + 18 or 0)
		local titre = "Tableau d'honneur"

		S.TextGrad(titre, MRP.Font.H1, tx, headH / 2 - 12, MRP.Grad.Brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		S.Text(orgas and "Les plus gros dépensiers, les plus grandes fortunes et les organisations de la ville"
			or "Les plus gros dépensiers et les plus grandes fortunes en Gold de la ville", MRP.Font.Small,
			tx, headH / 2 + 20, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if data and data.at then
			S.Text("Mis à jour " .. ilYa(data.at), MRP.Font.Small, W - pad, headH / 2, Col("Muted"),
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local footH = (opts.mural or opts.sansEntete) and 44 or 16
	local top = opts.sansEntete and 0 or headH + 10
	local gap = 24
	local n = orgas and 3 or 2
	local cw = (W - pad * 2 - gap * (n - 1)) / n
	local ch = H - top - footH - (opts.mural and 0 or pad / 2)

	local periode, frac, idx, count = periodeCourante(data)
	local depenses = data and periode and data.depenses and data.depenses[periode] or nil

	if data and not periode then depenses = {} end

	colonne(pad, top, cw, ch, orgas and "Dépensiers" or "Plus gros dépensiers", "bag", depenses, function(x, y, w)
		if not periode then return end

		 
		local text = libelle(periode)
		local fw = S.TextW(text, MRP.Font.SmallStrong) + 24
		local px = x + w - fw

		S.Rect(px, y - 16, fw, 32, MRP.Radius.Pill, Col("Bg"))
		S.Text(text, MRP.Font.SmallStrong, px + fw / 2, y, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if live then
			 
			S.Bar(px + 12, y + 22, fw - 24, 4, 0, Col("Soft"), Col("Track"))
			live.barre = { px + 12, y + 22, fw - 24, 4 }
		else
			S.Bar(px + 12, y + 22, fw - 24, 4, frac, Col("Soft"), Col("Track"))
		end

		 
		if count > 1 and not orgas then S.Dots(px - 14 - (count - 1) * 12 - 9, y, idx, count) end
	end, { vivant = vivant, live = live, fondable = count > 1,
		fondu = (count > 1 and not statique) and fonduPeriode(frac) or 0 })

	colonne(pad + cw + gap, top, cw, ch, orgas and "Fortunes" or "Plus grandes fortunes", "wallet",
		data and data.fortunes or nil, function(x, y, w)
		local titre = orgas and "Fortunes" or "Plus grandes fortunes"
		local text = orgas and "Coffre, poche, logement" or "Coffre, poche et appartement"

		 
		if 54 + S.TextW(titre, MRP.Font.H3) + 24 + S.TextW(text, MRP.Font.Small) <= w then
			S.Text(text, MRP.Font.Small, x + w, y, Col("Muted"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end, { vivant = vivant, live = live })

	if orgas then
		colonne(pad + (cw + gap) * 2, top, cw, ch, "Organisations", "shield", orgas, function(x, y, w)
			 
			local text = ("Saison %d"):format(data.saisonOrga or 1)
			local fw = S.TextW(text, MRP.Font.SmallStrong) + 24
			local px = x + w - fw

			S.Rect(px, y - 16, fw, 32, MRP.Radius.Pill, Col("Bg"))
			S.Text(text, MRP.Font.SmallStrong, px + fw / 2, y, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, { vivant = vivant, live = live })
	end

	if opts.sansEntete and data and data.at then
		S.Text("Mis à jour " .. ilYa(data.at) .. "  -  Ne pas apparaître ici : Options > Classements",
			MRP.Font.Small, W / 2, H - footH / 2, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if live then
		live.pied = { W / 2, H - footH / 2 - 4 }
	elseif opts.mural then
		 
		local list = messages(data)
		local t = RealTime() / 7
		local i = floor(t) % #list + 1
		local f = t - floor(t)
		local a = 255 * math.Clamp(min(f / 0.08, (1 - f) / 0.08), 0, 1)

		S.Text(list[i], MRP.Font.Small, W / 2, H - footH / 2 - 4, A(Col("Muted"), a),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return live
end

 
 
 

 
 
 
 
 
 
 
 
local FACE_W, FACE_H = 380.1, 190.3
local CADRE = 3

local SURF = {
	origin = Vector(-FACE_H / 2 + CADRE, -FACE_W / 2 + CADRE, 1.75),
	right = Vector(0, 1, 0),
	down = Vector(1, 0, 0),
	width = FACE_W - CADRE * 2, height = FACE_H - CADRE * 2,
}
local W = 1440
local H = math.floor(W * SURF.height / SURF.width)





















local RT_LARGEUR = 2048    
local rt, rtMat, rtW, rtH, rtF
local cle, live
local vuLe = -1e9

 
 
 
local function texture()
	local s1 = MRP.S(1)
	local f = math.max(1, RT_LARGEUR / (W * s1))
	local w, h = math.ceil(W * s1 * f), math.ceil(H * s1 * f)

	if rt and rtW == w and rtH == h then return true end

	rt = GetRenderTargetEx(("mrp_classement_%dx%d"):format(w, h), w, h, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_BGRA8888)

	if not rt then return false end

	rtMat = CreateMaterial(("mrp_classement_tableau_%dx%d"):format(w, h), "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
	})
	rtW, rtH, rtF = w, h, f
	cle = nil

	return true
end

 
local function cleCourante()
	local data = C.Recu
	local _, _, idx = periodeCourante(data)
	local bg = Col("Bg")
	local at = data and tonumber(data.at) or 0

	return ("%s|%s|%d|%d,%d,%d|%d|%d"):format(tostring(data), tostring(C.RecuLe), idx or 0,
		bg.r, bg.g, bg.b, math.floor((os.time() - at) / 60), MRP.S(1))
end

local function peindre()
	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 255, true, true)
	cam.Start2D()
		S.Begin(nil, nil, nil, rtF)
		local ok, res = pcall(C.Paint, W, H, { mural = true, statique = true })
		S.End()
	cam.End2D()
	render.PopRenderTarget()

	if ok then
		live = res
	else
		ErrorNoHalt("[mrp_classement] peinture du tableau : " .. tostring(res) .. "\n")
	end
end

 
 
hook.Add("PreRender", "MRP_Classement.Texture", function()
	if RealTime() - vuLe > 1 or not texture() then return end

	local k = cleCourante()

	if k ~= cle then
		cle = k
		peindre()
	end
end)

 
local function anneau(x, y, r)
	local pulse = 0.5 + 0.5 * sin(RealTime() * 2.4)
	local ep = 2 + 4 * pulse

	S.Arc(x, y, r + 1 + ep, ep, 0, 360, A(podium(1)[2].col, 70 * (1 - pulse) + 30))
end

local function animations(data)
	projecteurs(W, H, 0.6)
	cometes(W, H)

	if not live then return end

	for _, r in ipairs(live.reflets) do reflet(r[1], r[2], r[3], r[4]) end
	for _, p in ipairs(live.pouls) do anneau(p[1], p[2], p[3]) end

	local periode, frac, _, count = periodeCourante(data)

	if periode and live.barre then
		local b = live.barre

		S.Bar(b[1], b[2], b[3], b[4], frac, Col("Soft"), Col("Track"))
	end

	if count > 1 then
		local f = fonduPeriode(frac)

		if f > 0.01 then
			for _, r in ipairs(live.fondus) do S.Rect(r[1], r[2], r[3], r[4], MRP.Radius.XL, A(Col("Raise"), 255 * f)) end
		end
	end
end

 
local function pied(data, anime)
	if not live or not live.pied then return end

	local list = messages(data)
	local t = RealTime() / 7
	local i = floor(t) % #list + 1
	local a = 255

	if anime then
		local f = t - floor(t)

		a = 255 * math.Clamp(min(f / 0.08, (1 - f) / 0.08), 0, 1)
	end

	S.Text(list[i], MRP.Font.Small, live.pied[1], live.pied[2], A(Col("Muted"), a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function C.DrawEcran(ent)
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())
	local portee = C.Portee()

	if dist > portee * portee then return end

	local o, ang, right, down, normal = S.Place(ent, SURF)
	if (eye - o):Dot(normal) <= 0 then return end

	vuLe = RealTime()

	 
	if not rtMat or not cle then return end

	local anim = C.PorteeAnim and C.PorteeAnim() or 900
	local anime = anim > 0 and dist <= anim * anim
	local k = MRP.S(1)

	cam.Start3D2D(o, ang, S.Scale(SURF.width, W, 1))
		surface.SetMaterial(rtMat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, W * k, H * k)

		S.Begin(ent, nil, nil, 1)
		if anime then animations(C.Recu) end
		pied(C.Recu, anime)
		 
		S.End()
	cam.End3D2D()
end

