-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/cl_hud.lua






















local L = MRP_Legiste
local NW = L.NW

local function me() return LocalPlayer() end
local function St() return MRP.Sticker end
local function SH(n) return MRP.SH(n) end

local function touche()
	return MRP.Upper(MRP.Keys.Bind("+use"))
end

 
 
 

local SK_GESTE = "mrp_legiste.geste"
local dernierTitre

local function invite(titre, kind, frac)
	local s = St()
	local g = L.Gestes[kind]
	if not g then return end

	if titre ~= dernierTitre then
		if dernierTitre then s.Mark(SK_GESTE) end
		dernierTitre = titre
	end

	local cx = ScrW() / 2
	local y = ScrH() / 2 + SH(120)
	local d = SH(26)
	local gap = SH(MRP.Space.XS)
	local tf = MRP.Font.HudStrong
	local tw = MRP.TextWidth(titre, tf)
	local x = cx - (d + gap * 2 + tw) / 2

	local p = s.Push(cx, y, 1 + 0.18 * s.Bounce(s.Since(SK_GESTE), 0.35))
	s.Icon(g.icon, x + d / 2, y, d, MRP.Brand.Coral)
	s.Text(titre, tf, x + d + gap * 2, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	s.Pop(p)

	local ly = y + d / 2 + gap * 3

	if frac then
		 
		local bw, bh = SH(180), SH(10)
		local bx = cx - bw / 2
		s.Pill(bx, ly, bw, bh, MRP.Color.OverlayBg)
		local f = math.Clamp(frac, 0, 1)
		if f > 0.003 then
			local inset = bh * 0.18
			local ih = bh - inset * 2
			MRP.Draw.GradientRounded(bx + inset, ly + inset, math.max((bw - inset * 2) * f, ih), ih, ih / 2, MRP.Grad.Ruban, 0)
		end
		return
	end

	 
	local hf = MRP.Font.HudText
	local enMain = L.OutilEnMain(me())
	if enMain ~= g.outil then
		local texte = "sortez " .. (L.Outils[g.outil] or "le bon outil")
		local w = SH(22) + gap * 2 + MRP.TextWidth(texte, hf)
		local ix = cx - w / 2
		s.Icon(g.outil == L.Appareil and "camera" or (g.outil == L.Housse and "user" or "medkit"), ix + SH(11), ly + SH(9), SH(22), MRP.Color.OverlayBg)
		s.Text(texte, hf, ix + SH(22) + gap * 2, ly + SH(9), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end
	local key = g.touche == "clic" and "CLIC" or touche()
	local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + SH(6) * 2
	local consigne = "maintenir : " .. L.Minuscule(g.label)
	local cw = MRP.TextWidth(consigne, hf)
	local kx = cx - (kw + gap * 2 + cw) / 2
	local ky = ly + SH(9)
	s.Key(key, kx, ky, false)
	s.Text(consigne, hf, kx + kw + gap * 2, ky, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function compteSachets(ply)
	local s = St()
	local n = ply:GetNW2Int(NW.Sachets, 0)
	local texte = ("Scellés %d / %d"):format(n, L.SachetsMax)
	local f = MRP.Font.HudText
	local d = SH(22)
	local gap = SH(MRP.Space.XS)
	local w = d + gap * 2 + MRP.TextWidth(texte, f)
	local x, y = ScrW() / 2 - w / 2, ScrH() - SH(132)
	s.Icon("box", x + d / 2, y, d, n >= L.SachetsMax and MRP.Color.Wanted or MRP.Color.OverlayBg)
	s.Text(texte, f, x + d + gap * 2, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
local function viseur(k)
	local col = MRP.Legiste.Viseur
	local w, h = ScrW() * 0.56, ScrH() * 0.56
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	local l, ep = SH(44), SH(4)

	surface.SetDrawColor(col)
	for _, c in ipairs({ { x, y, 1, 1 }, { x + w, y, -1, 1 }, { x, y + h, 1, -1 }, { x + w, y + h, -1, -1 } }) do
		surface.DrawRect(c[3] > 0 and c[1] or c[1] - l, c[4] > 0 and c[2] or c[2] - ep, l, ep)
		surface.DrawRect(c[3] > 0 and c[1] or c[1] - ep, c[4] > 0 and c[2] or c[2] - l, ep, l)
	end

	local f = SH(140) - SH(90) * k
	local cx, cy = ScrW() / 2, ScrH() / 2
	local cl, cep = SH(18), SH(3)
	surface.SetDrawColor(k >= 0.98 and MRP.Legiste.AnneauFait or col)
	for _, s in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		local px, py = cx + s[1] * f, cy + s[2] * f * 0.66
		surface.DrawRect(s[1] < 0 and px or px - cl, py - cep / 2, cl, cep)
		surface.DrawRect(px - cep / 2, s[2] < 0 and py or py - cl, cep, cl)
	end
end

 
 
 

local flash = 0
local fiche = nil    

net.Receive(L.Net.Geste, function()
	local kind = net.ReadString()
	local ent = net.ReadEntity()
	local num = net.ReadUInt(8)
	local typ = net.ReadString()
	local x = net.ReadTable() or {}

	local t = L.Types[typ]
	local nom = t and t.nom or "Indice"
	local pos = IsValid(ent) and ent:GetPos() + Vector(0, 0, 10) or nil
	local Fx = MRP.Fx

	 
	if (kind == "prelever" or kind == "scelles" or kind == "examen") and Fx and Fx.Combo and (x.total or 0) > 0 then
		Fx.Combo(x.fait or 0, ("indices relevés sur %d"):format(x.total))
	end

	if kind == "photo" then
		flash = RealTime()
		surface.PlaySound("npc/scanner/scanner_photo1.wav")
		if Fx and Fx.FloatText and pos then Fx.FloatText(pos, ("Photo n°%d"):format(num), { ton = "ok" }) end
	elseif kind == "prelever" then
		surface.PlaySound("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 4) .. ".wav")
		if Fx and pos then
			Fx.FloatText(pos, "ADN prélevé", { couleur = MRP.Legiste.AnneauFait })
			Fx.Burst(pos, "poussiere", { n = 6, force = 0.5 })
		end
		if Fx and Fx.Card then Fx.Card({ titre = ("Scellé n°%d"):format(num), sous_titre = x.libelle or "Prélèvement", icone = "medkit" }) end
	elseif kind == "scelles" then
		surface.PlaySound("physics/plastic/plastic_box_impact_soft" .. math.random(1, 4) .. ".wav")
		if Fx and Fx.Card then
			Fx.Card({ titre = ("Scellé n°%d"):format(num), sous_titre = x.libelle or nom,
				modele = IsValid(ent) and ent:GetModel() or nil, icone = t and t.icon or "box" })
		end
	elseif kind == "emballer" then
		if Fx and Fx.Burst and pos then Fx.Burst(pos, "poussiere", { n = 8, force = 0.6 }) end
	elseif kind == "examen" then
		surface.PlaySound("physics/body/body_medium_impact_soft" .. math.random(1, 7) .. ".wav")
		fiche = { t = RealTime(), d = x }
		if x.ongles and Fx and Fx.FloatText and pos then
			Fx.FloatText(pos, "ADN sous les ongles", { couleur = MRP.Legiste.AnneauFait })
		end
	end
end)

local function dessinerFlash()
	if flash <= 0 then return end
	local a = 1 - (RealTime() - flash) / 0.4
	if a <= 0 then flash = 0 return end
	local c = MRP.Legiste.Flash
	surface.SetDrawColor(c.r, c.g, c.b, 255 * a * a)
	surface.DrawRect(0, 0, ScrW(), ScrH())
end

 
 
 
local FICHE_VIE = 9

local function dessinerFiche()
	if not fiche then return end
	local age = RealTime() - fiche.t
	if age > FICHE_VIE then fiche = nil return end

	local s = St()
	local d = fiche.d
	local lignes = {
		{ "weapon", "Cause", d.cause or "?" },
		{ "medkit", "Zones touchées", (d.zones and #d.zones > 0) and table.concat(d.zones, ", ") or "Aucune trace visible" },
		{ "clock", "Faits", ("Il y a environ %d min"):format(d.minutes or 0) },
		{ "user", "État", d.mort and "Décédé" or "À terre, vivant" },
	}
	if d.ongles then lignes[#lignes + 1] = { "search", "Sous les ongles", "Prélèvement mis sous scellé" } end

	local alpha = math.Clamp((FICHE_VIE - age) / 0.4, 0, 1)
	local w = SH(300)
	local x = ScrW() - SH(32) - w
	local y = ScrH() * 0.3
	local gap = SH(MRP.Space.XS)

	 
	local td = SH(30)
	local tp = s.Push(x + td / 2, y, 0.6 + 0.4 * math.Clamp(age / 0.25, 0, 1) + 0.15 * s.Bounce(age, 0.35))
	s.Icon("search", x + td / 2, y, td, MRP.Brand.Coral, alpha)
	s.Text("Examen du corps", MRP.Font.HudTitle, x + td + gap * 2, y, MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	s.Pop(tp)

	local ly = y + td / 2 + SH(MRP.Space.MD)
	local d2 = SH(22)
	local lh = SH(44)

	for i, l in ipairs(lignes) do
		local entree = age - 0.12 * i
		if entree > 0 then
			local a = alpha * math.Clamp(entree / 0.15, 0, 1)
			local cy = ly + (i - 1) * lh + d2 / 2
			local p = s.Push(x + d2 / 2, cy, 1 + 0.25 * s.Bounce(entree, 0.3))
			s.Icon(l[1], x + d2 / 2, cy, d2, MRP.Color.OverlayBg, a)
			s.Pop(p)
			local tx = x + d2 + gap * 2
			s.Text(l[2], MRP.Font.HudMicro, tx, cy - SH(9), MRP.Fade(MRP.Color.OverlaySoft, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			s.Text(MRP.Truncate(l[3], MRP.Font.HudStrong, w - d2 - gap * 2), MRP.Font.HudStrong, tx, cy + SH(8),
				MRP.Fade(MRP.Color.OverlayText, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

 
 
 

L.ScenesAppel = L.ScenesAppel or {}

net.Receive(L.Net.Scenes, function()
	local list = {}
	for _ = 1, net.ReadUInt(4) do
		list[#list + 1] = { id = net.ReadUInt(16), pos = net.ReadVector(), lieu = net.ReadString(), generee = net.ReadBool() }
	end
	L.ScenesAppel = list
end)

local function reperes(ply)
	if not L.EstLegiste(ply) then return end
	local s = St()
	local eye = ply:EyePos()

	for _, sc in ipairs(L.ScenesAppel) do
		local p = sc.pos + Vector(0, 0, 40)
		local dist = math.sqrt(eye:DistToSqr(p))
		if dist > 400 then
			local scr = p:ToScreen()
			if scr.visible then
				local d = SH(24)
				local texte = ("Scène de crime   %d m"):format(math.floor(dist * 0.01905))
				s.Icon("search", scr.x, scr.y, d, MRP.Brand.Coral)
				s.Text(texte, MRP.Font.HudStrong, scr.x + d / 2 + SH(6), scr.y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
end

hook.Add("MRP_GPS.MapMarkers", "MRP_Legiste.Scenes", function(add)
	if not L.EstLegiste(LocalPlayer()) then return end
	for _, sc in ipairs(L.ScenesAppel) do
		add({ pos = sc.pos, icon = "search", col = MRP.Brand.Coral, label = "Scène de crime, " .. sc.lieu, showLabel = true })
	end
end)

 
 
 

 
 
 

L.MorguesPos = L.MorguesPos or {}

net.Receive("mrp_legiste.Morgues", function()
	local list = {}
	for _ = 1, net.ReadUInt(4) do list[#list + 1] = { pos = net.ReadVector(), nom = net.ReadString() } end
	L.MorguesPos = list
end)

hook.Add("MRP_GPS.MapMarkers", "MRP_Legiste.Morgues", function(add)
	local ply = LocalPlayer()
	if not L.EstLegiste(ply) or ply:GetNW2Int(NW.Sacs, 0) <= 0 then return end
	for _, m in ipairs(L.MorguesPos) do
		add({ pos = m.pos, icon = "user", col = MRP.Brand.Coral, label = m.nom ~= "" and m.nom or "Morgue", showLabel = true })
	end
end)

 
local proche = { fait = 0, total = 0, t = 0 }
local function sceneProche(ply)
	if RealTime() - proche.t < 0.5 then return proche end
	proche.t = RealTime()
	local par = {}
	for _, e in ipairs(ents.FindInSphere(ply:GetPos(), 700)) do
		if L.EstIndice(e) then
			local id = e:GetNW2Int(NW.Scene, 0)
			local c = par[id] or { fait = 0, total = 0, emballer = false }
			c.total = c.total + 1
			if e:GetNW2Int(NW.Etape, 0) >= 2 then c.fait = c.fait + 1 end
			if L.GesteIndice(e) == "emballer" then c.emballer = true end
			par[id] = c
		end
	end
	local best
	for _, c in pairs(par) do if not best or c.total > best.total then best = c end end
	proche.fait, proche.total, proche.emballer = best and best.fait or 0, best and best.total or 0, best and best.emballer or false
	return proche
end

 
local function progression(ply)
	local p = sceneProche(ply)
	if p.total == 0 then return end
	local s = St()
	local cx, y = ScrW() / 2, SH(118)
	local titre = p.fait >= p.total and "Scène relevée" or ("Scène : %d / %d indices"):format(p.fait, p.total)
	local tf = MRP.Font.HudStrong
	local d = SH(24)
	local tw = MRP.TextWidth(titre, tf)
	local x = cx - (d + SH(8) + tw) / 2
	s.Icon(p.fait >= p.total and "check" or "search", x + d / 2, y, d, p.fait >= p.total and MRP.Color.Success or MRP.Brand.Coral)
	s.Text(titre, tf, x + d + SH(8), y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	s.Bar(cx - SH(90), y + SH(18), SH(180), SH(8), p.fait / p.total, MRP.Color.Success)

	if p.emballer then
		local texte = ply:HasWeapon(L.Housse) and ("Housse en main : maintenez %s sur le corps"):format(MRP.Keys.Bind("+use"))
			or ("Prenez une housse dans votre fourgon (roue %s)"):format(MRP.Keys.Bind("+menu_context"))
		s.Text(texte, MRP.Font.HudText, cx, y + SH(40), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
local function consignesSac(ply)
	local s = St()
	local cx = ScrW() / 2
	local hf = MRP.Font.HudText

	local porte = ply:GetNW2Entity(NW.Porte)
	if IsValid(porte) then
		local y = ScrH() - SH(176)
		local texte = "Sac mortuaire : portez-le contre l'arrière de votre fourgon"
		local w = SH(24) + SH(8) + MRP.TextWidth(texte, hf)
		s.Icon("user", cx - w / 2 + SH(12), y, SH(24), MRP.Brand.Coral)
		s.Text(texte, hf, cx - w / 2 + SH(32), y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local key = touche()
		local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + SH(12)
		s.Key(key, cx - (kw + SH(8) + MRP.TextWidth("poser", hf)) / 2, y + SH(28), false)
		s.Text("poser", hf, cx - (kw + SH(8) + MRP.TextWidth("poser", hf)) / 2 + kw + SH(8), y + SH(28), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local tr = ply:GetEyeTrace()
	if IsValid(tr.Entity) and tr.Entity:GetClass() == "mrp_legiste_sac" and tr.HitPos:Distance(ply:EyePos()) < 120 then
		local key = touche()
		local texte = "porter le sac mortuaire"
		local kw = MRP.TextWidth(key, MRP.Font.HudStrong) + SH(12)
		local x = cx - (kw + SH(8) + MRP.TextWidth(texte, hf)) / 2
		local y = ScrH() / 2 + SH(64)
		s.Key(key, x, y, false)
		s.Text(texte, hf, x + kw + SH(8), y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	if ply:GetNW2Int(NW.Sacs, 0) > 0 then
		local eye = ply:EyePos()
		for _, m in ipairs(L.MorguesPos) do
			local p = m.pos + Vector(0, 0, 60)
			local scr = p:ToScreen()
			if scr.visible then
				local dist = math.floor(math.sqrt(eye:DistToSqr(p)) * 0.01905)
				s.Icon("user", scr.x, scr.y, SH(24), MRP.Brand.Coral)
				s.Text(("%s   %d m"):format(m.nom ~= "" and m.nom or "Morgue", dist), MRP.Font.HudStrong, scr.x + SH(18), scr.y,
					MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
end

local function autocollants(ply, act, k, ent, kind)
	dessinerFiche()
	reperes(ply)
	consignesSac(ply)

	if not L.EstLegiste(ply) then return end
	if L.MalletteEnMain(ply) then progression(ply) end
	if not L.MalletteEnMain(ply) then return end

	compteSachets(ply)

	if act ~= "" then
		local g = L.Gestes[act]
		if g then invite(g.label .. "…", act, k) end
	elseif ent and kind then
		local t = L.Types[ent:GetNW2String(NW.Type, "")]
		invite(t and t.nom or "Indice", kind)
	end
end

hook.Add("HUDPaint", "MRP_Legiste.HUD", function()
	local ply = me()
	if not IsValid(ply) or not ply:Alive() then return end
	if MRP.Screen and MRP.Screen.Focused and MRP.Screen.Focused() then return end
	if not MRP.Sticker or not MRP.Draw.Screen then return end

	dessinerFlash()

	local act, k = "", 0
	local ent, kind

	if L.EstLegiste(ply) and L.MalletteEnMain(ply) then
		act = ply:GetNW2String(NW.Act, "")
		if act ~= "" then
			local t0, dur = ply:GetNW2Float(NW.ActT0, 0), ply:GetNW2Float(NW.ActDur, 1)
			k = math.Clamp((CurTime() - t0) / math.max(dur, 0.1), 0, 1)
			if act == "photo" then viseur(k) end
		else
			ent = L.IndiceVise(ply)
			kind = ent and L.GesteIndice(ent)
		end
	end

	MRP.Draw.Screen(autocollants, ply, act, k, ent, kind)
end)

