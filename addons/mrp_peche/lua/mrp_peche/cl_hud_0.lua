-- oink.industries
-- lua source: addons/mrp_peche/lua/mrp_peche/cl_hud.lua

















local P = MRP_Peche
local S = P.S

local function D() return MRP.Draw end
local function C(name) return MRP.Color[name] end

 
 
 

local UI = {}
P.UI = UI

local function rgba(c, a) return Color(c.r, c.g, c.b, a or c.a) end

function UI.Bois()
	local cs = MRP.FxStyle and MRP.FxStyle.Carnet
	local b = cs and cs.Couvertures and cs.Couvertures.bois
	return b and b[1] or Color(122, 84, 52), b and b[2] or Color(96, 64, 38), b and b[3] or Color(150, 108, 70)
end

function UI.Page()
	local cs = MRP.FxStyle and MRP.FxStyle.Carnet
	return cs and cs.Page or MRP.Brand.Paper, cs and cs.PageEdge or Color(226, 220, 212),
		cs and cs.Ink or MRP.Brand.Ink, cs and cs.InkSoft or Color(110, 104, 100)
end

 
local ARDOISE = MRP.FxStyle and MRP.FxStyle.Ardoise or {}
UI.Craie = ARDOISE.Craie or color_white
UI.CraieDouce = ARDOISE.CraieDouce or color_white
UI.Ardoise = ARDOISE.Fond or color_black

 
local function veines(x, y, w, h, col, seed, planche)
	local ph = math.max(MRP.S(18), planche or MRP.S(46))
	local n = math.max(1, math.floor(h / ph + 0.5))
	ph = h / n

	for p = 0, n - 1 do
		local py = y + p * ph
		 
		if p > 0 then
			surface.SetDrawColor(col.r * 0.7, col.g * 0.7, col.b * 0.7, 200)
			surface.DrawRect(x, math.floor(py), w, math.max(1, MRP.S(2)))
		end
		 
		surface.SetDrawColor(col.r, col.g, col.b, 110)
		local lignes = math.max(2, math.floor(ph / MRP.S(7)))
		for i = 1, lignes do
			local k = seed * 13.7 + p * 5.1 + i * 1.93
			local yy = py + i * ph / (lignes + 1) + math.sin(k) * MRP.S(2)
			local x0 = x + math.abs(math.sin(k * 2.3)) * w * 0.25
			local lw = w * (0.35 + 0.55 * math.abs(math.cos(k * 0.9)))
			surface.DrawRect(x0, math.floor(yy), math.min(lw, x + w - x0), math.max(1, MRP.S(1)))
		end
		 
		if math.abs(math.sin(seed * 3.1 + p * 7.7)) > 0.82 then
			local kx = x + w * (0.2 + 0.6 * math.abs(math.sin(seed + p * 2.9)))
			local ky = py + ph * 0.5
			surface.SetDrawColor(col.r * 0.8, col.g * 0.8, col.b * 0.8, 150)
			surface.DrawRect(kx - MRP.S(9), ky - MRP.S(1), MRP.S(18), MRP.S(3))
			surface.DrawRect(kx - MRP.S(5), ky - MRP.S(3), MRP.S(10), MRP.S(7))
		end
	end
end

 
function UI.Planche(x, y, w, h, r, seed, opts)
	opts = opts or {}
	local fond, veine, lisere = UI.Bois()
	local a = opts.alpha or 255
	D().RoundedBox(x, y, w, h, r, rgba(fond, a))
	veines(x + r * 0.5, y + MRP.S(3), w - r, h - MRP.S(6), veine, seed or 1, opts.planche)
	if opts.filet ~= false then
		surface.SetDrawColor(lisere.r, lisere.g, lisere.b, 160)
		local i = MRP.S(5)
		surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2, 1)
	end
end

 
function UI.ArdoiseBox(x, y, w, h, r)
	local cadre = MRP.S(10)
	UI.Planche(x, y, w, h, r, 7, { filet = false, planche = MRP.S(80) })
	D().RoundedBox(x + cadre, y + cadre, w - cadre * 2, h - cadre * 2, math.max(2, r - cadre / 2), UI.Ardoise)
	 
	return x + cadre, y + cadre, w - cadre * 2, h - cadre * 2
end

 
function UI.Papier(x, y, w, h, r)
	local page, bord = UI.Page()
	D().RoundedBox(x, y, w, h, r, bord)
	D().RoundedBox(x + 1, y + 1, w - 2, h - 2, r, page)
end

local function cercle(cx, cy, r, col, a0, a1, n)
	n = n or 20
	a0, a1 = a0 or 0, a1 or 360
	local pts = { { x = cx, y = cy } }
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(pts)
end
UI.Cercle = cercle

 
local function ellipse(cx, cy, rx, ry, col, a0, a1, n)
	n = n or 24
	a0, a1 = a0 or 0, a1 or 360
	local pts = { { x = cx, y = cy } }
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		pts[#pts + 1] = { x = cx + math.cos(a) * rx, y = cy + math.sin(a) * ry }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(pts)
end
UI.Ellipse = ellipse

local ANTENNE = Color(255, 206, 48)    

 
local function corpsBouchon(cx, cy, s, a)
	local ink, paper, coral = MRP.Brand.Ink, MRP.Brand.Paper, MRP.Brand.Coral
	local o = math.max(1, s * 0.07)
	local function c(col, k) return Color(col.r, col.g, col.b, (col.a or 255) * a * (k or 1)) end

	 
	local aw = math.max(2, s * 0.11)
	surface.SetDrawColor(c(ink))
	surface.DrawRect(cx - aw / 2 - o / 2, cy - s * 1.5 - o, aw + o, s * 1.0 + o)
	surface.SetDrawColor(c(Color(70, 64, 60)))
	surface.DrawRect(cx - aw / 2, cy - s * 1.2, aw, s * 0.72)
	surface.SetDrawColor(c(ANTENNE))
	surface.DrawRect(cx - aw / 2, cy - s * 1.5, aw, s * 0.32)

	 
	surface.SetDrawColor(c(ink))
	surface.DrawRect(cx - aw / 2, cy + s * 0.7, aw, s * 0.32)
	ellipse(cx, cy + s * 1.08, s * 0.1, s * 0.1, c(ink), 0, 360, 10)
	ellipse(cx, cy + s * 1.08, s * 0.045, s * 0.045, c(paper, 0.8), 0, 360, 8)

	 
	ellipse(cx, cy, s * 0.48 + o, s * 0.5 + o, c(ink), 180, 360)
	ellipse(cx, cy, s * 0.48 + o, s * 0.78 + o, c(ink), 0, 180)
	ellipse(cx, cy, s * 0.48, s * 0.5, c(coral), 180, 360)
	ellipse(cx, cy, s * 0.48, s * 0.78, c(paper), 0, 180)

	 
	ellipse(cx + s * 0.12, cy, s * 0.36, s * 0.5, c(Color(60, 20, 10), 0.22), 270, 360, 10)
	ellipse(cx + s * 0.12, cy, s * 0.36, s * 0.74, c(Color(40, 40, 50), 0.16), 0, 90, 10)
	ellipse(cx - s * 0.2, cy - s * 0.22, s * 0.07, s * 0.17, c(Color(255, 255, 255), 0.55), 0, 360, 10)
	ellipse(cx - s * 0.22, cy + s * 0.3, s * 0.06, s * 0.2, c(Color(255, 255, 255), 0.5), 0, 360, 10)

	 
	surface.SetDrawColor(c(ink))
	surface.DrawRect(cx - s * 0.48, cy - s * 0.05, s * 0.96, math.max(2, s * 0.1))
	surface.SetDrawColor(c(Color(255, 255, 255), 0.35))
	surface.DrawRect(cx - s * 0.4, cy - s * 0.09, s * 0.8, math.max(1, s * 0.03))
end






function UI.Bouchon(cx, cy, s, dip, opts)
	dip, opts = dip or 0, opts or {}

	if opts.ligne then
		surface.SetDrawColor(MRP.Brand.Paper.r, MRP.Brand.Paper.g, MRP.Brand.Paper.b, 200)
		surface.DrawRect(cx - 0.5, opts.ligne, 1, cy - s * 1.5 - opts.ligne)
	end

	if not opts.eau then
		corpsBouchon(cx, cy + dip * s * 0.9, s, 1)
		return
	end

	local niveau = cy + s * 0.1           
	local by = cy + dip * s * 1.3         
	 
	corpsBouchon(cx, by, s, 0.28)
	 
	render.SetScissorRect(0, 0, ScrW(), math.floor(niveau), true)
	corpsBouchon(cx, by, s, 1)
	render.SetScissorRect(0, 0, 0, 0, false)

	 
	local p = MRP.Brand.Paper
	surface.SetDrawColor(p.r, p.g, p.b, 170)
	surface.DrawRect(cx - s * 1.25, niveau, s * 0.6, math.max(1, s * 0.07))
	surface.DrawRect(cx + s * 0.65, niveau, s * 0.6, math.max(1, s * 0.07))
	if dip > 0.1 then
		local f = (CurTime() * 2) % 1
		local rx = s * (0.7 + f * 1.1)
		surface.DrawCircle(cx, niveau, rx, p.r, p.g, p.b, 140 * dip * (1 - f))
	end
end

 
function UI.Poisson(cx, cy, len, col, flip, fretille)
	local h = len * 0.38
	local s = flip and -1 or 1
	local wag = (fretille or 0) * math.sin(CurTime() * 18) * h * 0.25
	local corps = {}
	for i = 0, 16 do
		local a = math.rad(i / 16 * 360)
		corps[#corps + 1] = { x = cx + math.cos(a) * len * 0.36 * s, y = cy + math.sin(a) * h * 0.5 }
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(corps)
	local qx = cx - len * 0.3 * s
	local queue = {
		{ x = qx, y = cy },
		{ x = qx - len * 0.24 * s, y = cy - h * 0.45 + wag },
		{ x = qx - len * 0.24 * s, y = cy + h * 0.45 + wag },
	}
	if s < 0 then queue = { queue[1], queue[3], queue[2] } end
	surface.DrawPoly(queue)
	 
	local dors = { { x = cx - len * 0.08 * s, y = cy - h * 0.42 }, { x = cx + len * 0.06 * s, y = cy - h * 0.72 }, { x = cx + len * 0.16 * s, y = cy - h * 0.38 } }
	if s < 0 then dors = { dors[1], dors[3], dors[2] } end
	surface.DrawPoly(dors)
	cercle(cx + len * 0.22 * s, cy - h * 0.08, math.max(1.5, len * 0.035), MRP.Alpha(MRP.Brand.Ink, 220), 0, 360, 10)
end

 
 
 

local function text(t, font, x, y, col, ax, ay)
	D().Text(t, MRP.Font[font] or MRP.Font.HudText, x, y, col or MRP.Brand.Paper, ax or TEXT_ALIGN_CENTER, ay or TEXT_ALIGN_CENTER)
end

local DOUX = MRP.Alpha(MRP.Brand.Paper, 170)

local function appatNom(wep)
	local a = P.Appats[math.max(1, wep:GetBait())] or P.Appats[1]
	return a.nom
end

local function tag(x, y, w, h, seed)
	UI.Planche(x, y, w, h, MRP.SH(MRP.Radius and MRP.Radius.LG or 14), seed, { alpha = 245, planche = h })
end

 
local function piste(x, y, w, h, f, ruban, col)
	local r = h / 2
	D().RoundedBox(x, y, w, h, r, MRP.FxStyle.Carnet.Creux)
	if f <= 0 then return end
	local fw = math.max(h, w * math.Clamp(f, 0, 1))
	if ruban then
		D().GradientRounded(x, y, fw, h, r, MRP.Grad.Brand, 0)
	else
		D().RoundedBox(x, y, fw, h, r, col or MRP.Brand.Paper)
	end
end









P.HudBas = 0.93
P.HudEchelle = 0.72

local F_TITRE, F_TEXTE, F_FORT = "Title", "Small", "H2"

local function U(v) return MRP.SH(v * P.HudEchelle) end

local function drawIdle(wep, cx, bas)
	local ply = LocalPlayer()
	local n, max = ply:GetNW2Int("mrp_peche_n", 0), P.Int("bourriche_max")
	local val = ply:GetNW2Int("mrp_peche_val", 0)

	local w, h = U(560), U(92)
	local x, y = cx - w / 2, bas - h
	tag(x, y, w, h, 3)

	local swing = math.sin(CurTime() * 1.7) * U(1.5)
	UI.Bouchon(x + U(48) + swing, y + h * 0.6, U(19), 0, { ligne = y + U(6) })

	local glaciere = ("Glacière %d/%d"):format(n, max)
	if val > 0 then glaciere = glaciere .. " - " .. (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(val) or (val .. " $")) end
	local tx = x + U(92)
	text(glaciere, F_TITRE, tx, y + h * 0.34, n >= max and MRP.Brand.Peach or nil, TEXT_ALIGN_LEFT)
	text(("%s - clic tenu : lancer, %s : appât"):format(appatNom(wep), MRP.Keys.Bind("+reload")), F_TEXTE, tx, y + h * 0.7, DOUX, TEXT_ALIGN_LEFT)
end

local function drawCharge(wep, cx, bas)
	local f = P.Jauge(CurTime() - wep:GetStateAt())
	local w, h = U(560), U(96)
	local x, y = cx - w / 2, bas - h
	tag(x, y, w, h, 5)

	text("Relâchez pour lancer", F_TITRE, cx, y + U(28))
	piste(x + U(24), y + U(54), w - U(48), U(20), f, true)
end

local function drawAttente(wep, cx, bas)
	local w, h = U(620), U(84)
	local x, y = cx - w / 2, bas - h
	tag(x, y, w, h, 9)

	local poisson = wep:GetState() == S.ATTENTE and P.EtatPoisson and P.EtatPoisson(wep)
	local bob = math.max(0, math.sin(CurTime() * 2.2) * 0.12)
	if poisson == "goute" then bob = bob + (P.Grignote(wep) or 0) * 0.3 end
	UI.Bouchon(x + U(46), y + h * 0.56, U(17), bob, { eau = true })
	local dots = string.rep(".", math.floor(CurTime() * 2) % 4)
	local titre, col = ("%s à l'eau%s"):format(appatNom(wep), dots), nil
	if poisson == "approche" then titre = "Un poisson approche" .. dots
	elseif poisson == "goute" then titre, col = "Il goûte… attendez qu'il morde", MRP.Brand.Peach end
	text(titre, F_TITRE, x + U(86), y + h * 0.38, col, TEXT_ALIGN_LEFT)
	text("Molette : ramener doucement, clic droit : rembobiner", F_TEXTE, x + U(86), y + h * 0.7, DOUX, TEXT_ALIGN_LEFT)
end






local VUE_TEXTE = { approche = "Il approche…", goute = "Il goûte l'hameçon…", mord = "Il mord : ferrez !" }

local function drawVueEau(wep, bas)
	if not P.VueEau then return end
	local pad, bande = MRP.SH(8), MRP.SH(30)
	local w, h = MRP.SH(340), MRP.SH(200)
	local fw, fh = w + pad * 2, h + pad * 2 + bande
	local fx, fy = ScrW() - fw - MRP.SH(24), bas - fh

	 
	if not wep.mrpVueEauOk and (wep.mrpVueEauEssai or 0) > CurTime() then return end
	UI.Planche(fx, fy, fw, fh, MRP.SH(12), 13, { planche = fh })
	D().RoundedBox(fx + pad - 2, fy + pad + bande - 2, w + 4, h + 4, 4, MRP.FxStyle.Carnet.Eau)
	local ok = P.VueEau(wep, fx + pad, fy + pad + bande, w, h)
	wep.mrpVueEauOk = ok
	if not ok then wep.mrpVueEauEssai = CurTime() + 1 return end

	local etat = P.EtatPoisson and P.EtatPoisson(wep)
	local t = VUE_TEXTE[etat] or "Sous l'eau"
	text(t, F_TEXTE, fx + fw / 2, fy + pad + bande / 2, etat == "mord" and MRP.Brand.Peach or UI.Craie)
end

local function drawTouche(wep, cx, bas)
	local w, h = U(440), U(96)
	local x, y = cx - w / 2, bas - h
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 18)

	D().GradientRounded(x, y, w, h, U(MRP.Radius and MRP.Radius.LG or 14), MRP.Grad.Brand, 0)
	UI.Bouchon(x + U(50), y + h * 0.5, U(18), 0.6 + 0.4 * pulse, { eau = true })
	text("Ferrez !", F_FORT, cx + U(26), y + h / 2, MRP.Alpha(MRP.Brand.Ink, 180 + 75 * pulse))
end

local function drawDuel(wep, cx, bas)
	local w, h = U(620), U(156)
	local x, y = cx - w / 2, bas - h
	tag(x, y, w, h, 11)

	local tension = wep:GetTension()
	local line = math.Clamp(wep:GetLine() / P.Num("decroche"), 0, 1)
	local pad = U(26)
	local bw = w - pad * 2
	local rush = wep:GetRush() == 1

	local titre = rush and "Il tire ! Relâchez" or (tension > 0.8 and "Ça va casser !" or "Tenez la ligne")
	text(titre, F_TITRE, cx, y + U(26), (rush or tension > 0.8) and MRP.Brand.Peach or nil)

	 
	local ty = y + U(50)
	piste(x + pad, ty, bw, U(20), tension, true)
	D().RoundedBox(x + pad + bw * 0.8, ty - U(4), U(4), U(28), 1, MRP.Brand.Coral)
	text("Tension", F_TEXTE, x + pad, ty + U(36), DOUX, TEXT_ALIGN_LEFT)
	text("Ligne", F_TEXTE, x + w - pad, ty + U(36), DOUX, TEXT_ALIGN_RIGHT)

	 
	local ly = y + U(126)
	local x0, x1 = x + pad + U(8), x + w - pad - U(30)
	local fxp = x0 + (x1 - x0) * math.Clamp(0.12 + line * 0.88, 0, 1)
	surface.SetDrawColor(P.Lignes[math.Clamp(wep:GetMoulinetLvl() + 1, 1, 4)] or MRP.Brand.Paper)
	surface.DrawRect(x0, ly - 1, fxp - x0, 2)
	surface.SetDrawColor(MRP.Brand.Paper)
	surface.DrawRect(x0 - U(5), ly - U(8), U(5), U(16))
	UI.Poisson(fxp + U(20), ly + (rush and math.sin(CurTime() * 20) * U(4) or 0), U(46), MRP.Brand.Paper, false, rush and 1 or 0.4)
end

local DRAW = {
	[S.IDLE] = drawIdle,
	[S.CHARGE] = drawCharge,
	[S.VOL] = drawAttente,
	[S.ATTENTE] = drawAttente,
	[S.TOUCHE] = drawTouche,
	[S.DUEL] = drawDuel,
}

function P.DrawHUD(wep)
	if not (MRP.Draw and MRP.Font and MRP.SH) then return end

	local fn = DRAW[wep:GetState()]
	if not fn then return end

	local st = wep:GetState()
	if st == S.ATTENTE or st == S.TOUCHE then
		local okV, errV = pcall(drawVueEau, wep, ScrH() * P.HudBas)
		if not okV and not P.HudErrV then
			P.HudErrV = true
			ErrorNoHalt("[mrp_peche] vue sous l'eau : " .. tostring(errV) .. "\n")
		end
	end

	local ok, err = pcall(fn, wep, ScrW() / 2, ScrH() * P.HudBas)
	render.SetScissorRect(0, 0, 0, 0, false)
	if not ok and not P.HudErr then
		P.HudErr = true
		ErrorNoHalt("[mrp_peche] HUD : " .. tostring(err) .. "\n")
	end
end

