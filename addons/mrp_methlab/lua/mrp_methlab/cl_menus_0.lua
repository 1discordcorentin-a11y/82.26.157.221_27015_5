-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_menus.lua



















local I = {}           
MRP_METHLAB.Fenetre = I

local function argent(n)
	return zclib.Money.Display(n)
end

 
 
 

 
 
 
 
 
local function apercu(parent, t, carte)
	local mdl = vgui.Create("DModelPanel", parent)
	mdl:SetMouseInputEnabled(false)

	t = t or {}
	if not t.model then return mdl end

	mdl:SetModel(t.model)
	mdl:SetFOV((t.render and t.render.FOV) or 35)

	local ent = mdl:GetEntity()
	if IsValid(ent) then
		if t.color then ent:SetColor(t.color) end
		for id, v in pairs(t.bodygroup or {}) do ent:SetBodygroup(id, v) end

		local mn, mx = ent:GetRenderBounds()
		local centre = (mn + mx) / 2
		local taille = (mx - mn):Length()

		mdl:SetLookAt(centre)
		mdl:SetCamPos(centre + Vector(taille * 0.9, taille * 0.9, taille * 0.55))
	end

	if carte then
		 
		 
		 
		local function survol() return carte:IsHovered() end

		mdl.m_yaw = 0

		function mdl:LayoutEntity(e)
			if not IsValid(e) then return end
			if survol() then self.m_yaw = (self.m_yaw + FrameTime() * 18) % 360 end
			e:SetAngles(Angle(0, self.m_yaw, 0))
		end

		if MRP.Photo then MRP.Photo.Wrap(mdl, { live = survol }) end
	else
		function mdl:LayoutEntity(e)
			if IsValid(e) then e:SetAngles(Angle(0, RealTime() * 18 % 360, 0)) end
		end
	end

	return mdl
end

 
 
 

 
local function difficulte(d)
	local txt, col = MRP_METHLAB.Niveau(d)
	return txt, col
end

 
 
 
local function CreateTooltip(t_mdldata, s_name, s_money, data)
	local fiche = IsValid(I.frame) and I.frame.Fiche
	if not IsValid(fiche) then return end

	fiche:Clear()
	data = data or {}

	local vue = apercu(fiche, t_mdldata)
	vue:Dock(TOP)
	vue:SetTall(MRP.S(170))

	local titre = vgui.Create("MRPLabel", fiche)
	titre:Dock(TOP)
	titre:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	titre:SetRole("H3")
	titre:SetText(s_name or "")
	titre:SizeToContentsY()

	if data.desc then
		local desc = vgui.Create("MRPLabel", fiche)
		desc:Dock(TOP)
		desc:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.SM))
		desc:SetRole("Small")
		desc:SetColor(MRP.Color.TextSoft)
		desc:SetWrap(true)
		desc:SetText(data.desc)
		desc:SetAutoHeight(true)
	end

	local function ligne(cle, valeur, col)
		local p = vgui.Create("Panel", fiche)
		p:Dock(TOP)
		p:SetTall(MRP.S(34))
		p:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
		p.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.SM), MRP.Color.Surface)
			MRP.Draw.Text(cle, MRP.Font.Small, MRP.S(MRP.Space.SM), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(valeur, MRP.Font.SmallStrong, w - MRP.S(MRP.Space.SM), h / 2, col or MRP.Color.Text,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local L = zmlab2.language

	if data.filter_time and data.mix_time and data.vent_time then
		ligne(L["Duration"], MRP.FormatDuration(data.filter_time + data.mix_time * 2 + data.vent_time))
	end
	if data.batch_size then ligne(L["Amount"], MRP_METHLAB.E.Grammes(data.batch_size)) end
	if data.difficulty then
		local txt, col = difficulte(data.difficulty)
		ligne(L["Difficulty"], txt, col)
	end
	if s_money then ligne(L["Money"], s_money, MRP.Color.Money) end
end

 
 
 

 
 
 
 
 
local function Create(w, h, title, AppendContent)
	if IsValid(I.frame) then I.frame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(title or "")
	 
	f:SetSize(math.min(MRP.S((w or 600) + 320), ScrW() * 0.92),
		math.min(MRP.S((h or 365) * 1.4 + 60), ScrH() * 0.88))
	f:SetVeil(false)
	I.frame = f

	local fiche = vgui.Create("Panel", f.Body)
	fiche:Dock(RIGHT)
	fiche:SetWide(MRP.S(280))
	fiche:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	fiche.Paint = function() end
	f.Fiche = fiche

	local corps = vgui.Create("Panel", f.Body)
	corps:Dock(FILL)
	corps.Paint = function() end
	corps.Close = function() if IsValid(f) then f:Close() end end
	corps.Frame = f
	f.Corps = corps

	f:Open()

	if AppendContent then
		local ok, err = pcall(AppendContent, corps)
		if not ok then MRP_METHLAB.Journal("menu : " .. tostring(err)) end
	end

	return f
end

 
local function carte(grille, opts)
	local c = grille:Add("DButton")
	c:SetText("")
	c.mrpCarte = true    
	c:SetTall(MRP.S(opts.tall or 190))

	local vue = opts.mdl and apercu(c, opts.mdl, c)
	if vue then
		vue:Dock(FILL)
		vue:DockMargin(MRP.S(6), MRP.S(6), MRP.S(6), MRP.S(46))
	end

	c.Paint = function(s, w, h)
		local r = MRP.S(MRP.Radius.LG)
		local choisi = opts.selected and opts.selected()

		MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(choisi and MRP.Stroke.Thin or MRP.Stroke.Hair),
			choisi and MRP.Color.Primary or MRP.Color.Border)

		if opts.swatch then
			MRP.Draw.RoundedBox(MRP.S(10), MRP.S(10), w - MRP.S(20), h - MRP.S(20), MRP.S(MRP.Radius.MD), opts.swatch)
			return
		end

		local pad = MRP.S(MRP.Space.SM)
		MRP.Draw.Text(MRP.Truncate(opts.name or "", MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong,
			pad, h - MRP.S(30), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if opts.sub then
			MRP.Draw.Text(MRP.Truncate(opts.sub, MRP.Font.Small, w - pad * 2), MRP.Font.Small,
				pad, h - MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if opts.accent then
			MRP.Draw.RoundedBox(pad, pad, MRP.S(26), MRP.S(5), MRP.S(3), opts.accent)
		end
	end

	c.OnCursorEntered = function()
		MRP.Play("Hover")
		if opts.hover then opts.hover() end
	end

	c.DoClick = function()
		MRP.Play("Click")
		if opts.click then opts.click() end
	end

	return c
end

local function grilleDans(pnl, minCol)
	local scroll = vgui.Create("MRPScrollPanel", pnl)
	scroll:Dock(FILL)

	local grille = scroll:Add("MRPGrid")
	grille:Dock(TOP)
	grille:SetMinColumn(minCol or 170)
	grille:SetGap(MRP.Space.SM)

	return grille, scroll
end

 
 
 
local function AddModelList(pnl, list, isLocked, isSelected, onClick, getData, prePopulate)
	local grille = grilleDans(pnl, 170)

	if prePopulate then pcall(prePopulate, grille, MRP.S(170)) end

	local premier

	for k, v in ipairs(list or {}) do
		local okL, locked = pcall(isLocked, k)

		if not (okL and locked == true) then
			local okD, t_mdldata, s_name, s_money = pcall(getData, v)
			if not okD then t_mdldata, s_name = {}, v.name end

			local survol = function() CreateTooltip(t_mdldata, s_name, s_money, v) end
			premier = premier or survol

			carte(grille, {
				name = s_name, sub = s_money, mdl = t_mdldata,
				selected = function() local ok, s = pcall(isSelected, k) return ok and s == true end,
				hover = survol,
				click = function() pcall(onClick, k) end,
			})
		end
	end

	 
	 
	if premier then premier() end

	return grille
end

 
local function AddColorList(pnl, list, isLocked, isSelected, onClick, prePopulate)
	local grille = grilleDans(pnl, 70)
	if prePopulate then pcall(prePopulate, grille, MRP.S(70)) end

	for k, col in ipairs(list or {}) do
		local okL, locked = pcall(isLocked, k)

		if not (okL and locked == true) then
			carte(grille, {
				swatch = col, tall = 70,
				selected = function() local ok, s = pcall(isSelected, k) return ok and s == true end,
				click = function() pcall(onClick, k) end,
			})
		end
	end

	return grille
end

 
 
 

local function rang()
	return MRP_METHLAB.MultiplicateurVente and MRP_METHLAB.MultiplicateurVente(LocalPlayer()) or 1
end

 
local function OpenEquipment()
	local f = Create(600, 365, zmlab2.language["Equipment"], function(pnl)
		AddModelList(pnl, zmlab2.config.Equipment.List,
			function() return false end,
			function() return false end,
			function(id)
				zmlab2.Equipment.Place(LocalPlayer().zmlab2_Equipment, id)
				pnl:Close()
			end,
			function(raw)
				return { model = raw.model, render = { FOV = 35 } }, raw.name, argent(raw.price)
			end)
	end)

	f:SetSubtitle("Choisissez une machine, puis visez son emplacement dans la tente")
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
local NIVEAUX = {
	{ max = 2,  cle = "Difficulty_Easy",    col = "Success" },
	{ max = 4,  cle = "Difficulty_Medium",  col = "Warning" },
	{ max = 7,  cle = "Difficulty_Hard",    col = "Danger" },
	{ max = 9,  cle = "Difficulty_Expert",  col = "Danger" },
	{ max = 10, cle = "Difficulty_Extreme", col = "Danger" },
}

 
function MRP_METHLAB.Niveau(d)
	for i, n in ipairs(NIVEAUX) do
		if d <= n.max then return zmlab2.language[n.cle] or n.cle, MRP.Color[n.col], i end
	end
	local n = NIVEAUX[#NIVEAUX]
	return zmlab2.language[n.cle] or n.cle, MRP.Color[n.col], #NIVEAUX
end

 
 
local function prixGramme(p)
	local cents = math.Round(p * 100)
	local s = MRP.Money(math.floor(cents / 100))
	local dec = ("%02d"):format(cents % 100)
	local cfg = GAMEMODE and GAMEMODE.Config

	if cfg and cfg.currencyLeft == false then
		return (s:gsub("(%d)(%D*)$", "%1." .. dec .. "%2"))
	end

	return s .. "." .. dec
end

local function minutes(s)
	return "≈ " .. math.max(1, math.Round(s / 60)) .. " min"
end

local CRISTAL_SECOURS = "models/zerochain/props_methlab/zmlab2_crystall01.mdl"

 
 
 
 
 
 
 
local function vitrine(parent, d, vitesse, carte)
	local mdl = vgui.Create("DModelPanel", parent)
	mdl:SetMouseInputEnabled(false)

	local chemin = d.crystal_mdl
	local secours = not (chemin and util.IsValidModel(chemin))
	mdl:SetModel(secours and CRISTAL_SECOURS or chemin)
	mdl:SetFOV(32)

	local c = d.color or color_white
	local function teinte(k) return Color(c.r * k, c.g * k, c.b * k) end

	mdl:SetAmbientLight(Color(46, 46, 54))
	mdl:SetDirectionalLight(BOX_TOP, Color(255, 250, 242))
	mdl:SetDirectionalLight(BOX_FRONT, Color(150, 150, 160))
	mdl:SetDirectionalLight(BOX_RIGHT, Color(120, 120, 130))
	mdl:SetDirectionalLight(BOX_BACK, teinte(0.9))
	mdl:SetDirectionalLight(BOX_LEFT, teinte(0.45))
	mdl:SetDirectionalLight(BOX_BOTTOM, Color(18, 18, 22))

	local ent = mdl:GetEntity()
	if IsValid(ent) then
		ent:SetColor(secours and c or color_white)

		local mn, mx = ent:GetRenderBounds()
		local centre = (mn + mx) / 2
		local taille = (mx - mn):Length()

		mdl:SetLookAt(centre)
		mdl:SetCamPos(centre + Vector(taille * 0.9, taille * 0.9, taille * 0.55))
	end

	local depart = math.Rand(0, 360)

	if carte then
		local function survol() return carte:IsHovered() end

		mdl.m_yaw = depart

		function mdl:LayoutEntity(e)
			if not IsValid(e) then return end
			if survol() then self.m_yaw = (self.m_yaw + FrameTime() * (vitesse or 16)) % 360 end
			e:SetAngles(Angle(0, self.m_yaw, 0))
		end

		if MRP.Photo then MRP.Photo.Wrap(mdl, { live = survol }) end
	else
		function mdl:LayoutEntity(e)
			if IsValid(e) then e:SetAngles(Angle(0, (depart + RealTime() * (vitesse or 16)) % 360, 0)) end
		end
	end

	return mdl
end

 
local function crans(x, y, n, col, w, h, gap)
	for i = 1, 5 do
		MRP.Draw.RoundedBox(x + (i - 1) * (w + gap), y, w, h, h / 2, i <= n and col or MRP.Color.ControlBg)
	end
end

 
local function marqueUltra(x, y, h)
	local txt = "ULTRA"
	surface.SetFont(MRP.Font.Micro)
	local tw = surface.GetTextSize(txt)
	local w = tw + MRP.S(MRP.Space.SM) * 2

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.Rarity[5])
	MRP.Draw.Text(txt, MRP.Font.Micro, x + w / 2, y + h / 2, MRP.Color.OverlayInk, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w
end

local function ouvrirTypes(Mixer)
	local L = zmlab2.language
	local types = zmlab2.config.MethTypes
	local ply = LocalPlayer()

	if IsValid(I.frame) then I.frame:Remove() end

	local choisi = IsValid(Mixer) and types[Mixer:GetMethType()] and Mixer:GetMethType() or 1
	local survole = nil
	local function libre(id) return zmlab2.Mixer.MethTypeCheck(ply, id) ~= false end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(L["SelectMethType"])
	f:SetSubtitle("Cinq recettes, de la plus simple à la plus risquée")
	f:SetSize(math.min(MRP.S(1240), ScrW() * 0.94), math.min(MRP.S(760), ScrH() * 0.9))
	f:SetVeil(false)
	I.frame = f

	 
	local fiche = vgui.Create("Panel", f.Body)
	fiche:Dock(RIGHT)
	fiche:SetWide(MRP.S(420))
	fiche:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	fiche.Paint = function() end

	local action = vgui.Create("MRPButton", fiche)
	action:Dock(BOTTOM)
	action:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	action:SetVariant("primary")
	action:SetIcon("play")

	local note = vgui.Create("MRPLabel", fiche)
	note:Dock(BOTTOM)
	note:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	note:SetRole("Small")
	note:SetColor(MRP.Color.TextMuted)
	note:SetWrap(true)
	note:SetAutoHeight(true)

	local defile = vgui.Create("MRPScrollPanel", fiche)
	defile:Dock(FILL)

	local function ligne(parent, cle, valeur, col)
		local p = vgui.Create("Panel", parent)
		p:Dock(TOP)
		p:SetTall(MRP.S(38))
		p:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
		p.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.SM), MRP.Color.Surface)
			MRP.Draw.Text(cle, MRP.Font.Small, MRP.S(MRP.Space.SM), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(valeur, MRP.Font.SmallStrong, w - MRP.S(MRP.Space.SM), h / 2, col or MRP.Color.Text,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		return p
	end

	local function remplir(id)
		local d = types[id]
		if not d then return end

		defile:Clear()
		local P = defile:GetCanvas()
		local est = MRP_METHLAB.Estimation(id) or {}
		local niveau, colNiveau, n = MRP_METHLAB.Niveau(zmlab2.Meth.GetDifficulty(id) or 1)

		 
		local vue = vitrine(P, d, 12)
		vue:Dock(TOP)
		vue:SetTall(MRP.S(230))

		 
		local tete = vgui.Create("Panel", P)
		tete:Dock(TOP)
		tete:SetTall(MRP.S(44))
		tete:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		tete.Paint = function(_, w, h)
			MRP.Draw.Text(d.name or "", MRP.Font.H2, 0, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local bh = MRP.S(24)
			local x = w
			surface.SetFont(MRP.Font.Micro)
			local tw = surface.GetTextSize(niveau)
			local bw = tw + MRP.S(MRP.Space.SM) * 2 + MRP.S(5 * 9 + 4 * 3) + MRP.S(MRP.Space.XS)
			x = x - bw
			MRP.Draw.RoundedBox(x, (h - bh) / 2, bw, bh, bh / 2, MRP.Color.ControlBg)
			crans(x + MRP.S(MRP.Space.SM), h / 2 - MRP.S(3), n, colNiveau, MRP.S(9), MRP.S(6), MRP.S(3))
			MRP.Draw.Text(niveau, MRP.Font.Micro, x + bw - MRP.S(MRP.Space.SM), h / 2, colNiveau, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if d.ultra then
				surface.SetFont(MRP.Font.Micro)
				local uw = surface.GetTextSize("ULTRA") + MRP.S(MRP.Space.SM) * 2
				marqueUltra(x - uw - MRP.S(MRP.Space.XS), (h - bh) / 2, bh)
			end
		end

		if d.desc then
			local desc = vgui.Create("MRPLabel", P)
			desc:Dock(TOP)
			desc:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.SM))
			desc:SetRole("Small")
			desc:SetColor(MRP.Color.TextSoft)
			desc:SetWrap(true)
			desc:SetText(d.desc)
			desc:SetAutoHeight(true)
		end

		 
		local prix = vgui.Create("Panel", P)
		prix:Dock(TOP)
		prix:SetTall(MRP.S(58))
		prix:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		prix.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Surface)
			MRP.Draw.Text(prixGramme((d.price or 0) * rang()) .. " / " .. (zmlab2.config.UoM or "g"), MRP.Font.H2,
				MRP.S(MRP.Space.MD), h / 2, MRP.Color.Money, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("à 100 % de qualité", MRP.Font.Small, w - MRP.S(MRP.Space.MD), h / 2, MRP.Color.TextMuted,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		local g = zmlab2.config.UoM or "g"
		ligne(P, "Fournée", MRP.Number(d.batch_size) .. " " .. g .. ", " .. (est.plaques or "?") .. " plaques")
		if est.duree then ligne(P, "Cycle complet", minutes(est.duree)) end
		if est.duree then ligne(P, "Rendement", MRP.Number(math.Round(d.batch_size / est.duree * 60)) .. " " .. g .. " / min") end
		ligne(P, "Valeur d'une fournée", MRP.Money(math.Round((est.valeur or 0) * rang())), MRP.Color.Money)
		ligne(P, "Recette", (d.recipe_barrel or 0) .. " méthylamine, " .. (d.recipe_alu or 0) .. " aluminium")
		if est.matieres then ligne(P, "Matières", "≈ " .. MRP.Money(math.Round(est.matieres))) end
		local mg = zmlab2.config.MiniGame
		ligne(P, "Qualité par incident", "raté −" .. (d.quality_penalty or mg.Quality_Penalty) .. ", réussi +"
			.. (d.quality_reward or mg.Quality_Reward))

		local risques = { "pollution", "feu", "explosion" }
		local r = est.risque or 0
		local txt = r == 0 and "aucun" or table.concat(risques, ", ", 1, math.min(r, 3))
		ligne(P, "Risques", txt, r >= 3 and MRP.Color.Danger or (r == 2 and MRP.Color.Warning or nil))

		 
		local ok = libre(id)
		action:SetEnabled(ok)
		action:SetLabel(ok and ("Cuisiner : " .. (d.name or "")) or "Réservé aux joueurs Ultra")
		action:SetIcon(ok and "play" or "lock")
		note:SetText(ok and (survole and survole ~= choisi and "Cliquez sur la carte pour choisir cette recette." or
				"Les chiffres supposent un bon cuisinier : chaque incident raté coûte de la qualité, et la qualité, c'est le prix.")
			or "Cette recette s'ouvre avec l'Ultra, dans la boutique du serveur.")
		action.mrpType = id
	end

	local grilleCote = vgui.Create("Panel", f.Body)
	grilleCote:Dock(FILL)
	grilleCote.Paint = function() end

	local scroll = vgui.Create("MRPScrollPanel", grilleCote)
	scroll:Dock(FILL)

	local grille = scroll:Add("MRPGrid")
	grille:Dock(TOP)
	grille:SetMinColumn(220)
	grille:SetGap(MRP.Space.SM)

	local function montrer(id)
		remplir(id)
	end

	for id, d in ipairs(types) do
		local est = MRP_METHLAB.Estimation(id) or {}
		local niveau, colNiveau, n = MRP_METHLAB.Niveau(zmlab2.Meth.GetDifficulty(id) or 1)

		local c = grille:Add("DButton")
		c:SetText("")
		c.mrpCarte = true    
		c.mrpType = id
		c:SetTall(MRP.S(268))

		local vue = vitrine(c, d, nil, c)
		vue:Dock(FILL)
		vue:DockMargin(MRP.S(8), MRP.S(34), MRP.S(8), MRP.S(74))

		c.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			local estChoisi = choisi == id

			MRP.Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(estChoisi and MRP.Stroke.Thin or MRP.Stroke.Hair),
				estChoisi and MRP.Color.Primary or MRP.Color.Border)

			local pad = MRP.S(MRP.Space.SM)
			crans(pad, pad + MRP.S(6), n, colNiveau, MRP.S(12), MRP.S(6), MRP.S(3))
			if d.ultra then marqueUltra(w - pad - MRP.S(62), pad, MRP.S(22)) end
		end

		c.PaintOver = function(s, w, h)
			local pad = MRP.S(MRP.Space.SM)
			local ouvert = libre(id)

			if not ouvert then
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Alpha(MRP.Color.Base, 150))
				MRP.Icon("lock", w / 2 - MRP.S(14), h / 2 - MRP.S(44), MRP.S(28), MRP.Color.Rarity[5])
			end

			MRP.Draw.Text(MRP.Truncate(d.name or "", MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong,
				pad, h - MRP.S(52), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(prixGramme((d.price or 0) * rang()) .. " / " .. (zmlab2.config.UoM or "g"), MRP.Font.SmallStrong,
				pad, h - MRP.S(26), MRP.Color.Money, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(est.duree and minutes(est.duree) or "", MRP.Font.Small,
				w - pad, h - MRP.S(26), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(not ouvert and "Réservé Ultra" or niveau, MRP.Font.Micro,
				w - pad, h - MRP.S(52), not ouvert and MRP.Color.Rarity[5] or colNiveau, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		c.OnCursorEntered = function()
			MRP.Play("Hover")
			survole = id
			montrer(id)
		end

		c.OnCursorExited = function()
			 
			timer.Simple(0, function()
				if not IsValid(f) then return end
				local h = vgui.GetHoveredPanel()
				if not (IsValid(h) and (h.mrpCarte or (IsValid(h:GetParent()) and h:GetParent().mrpCarte))) then
					survole = nil
					montrer(choisi)
				end
			end)
		end

		c.DoClick = function()
			MRP.Play("Click")
			choisi = id
			montrer(id)
		end
	end

	action.DoClick = function()
		local id = action.mrpType or choisi
		if not libre(id) or not IsValid(Mixer) then return end

		net.Start("zmlab2_Mixer_SetMethType")
		net.WriteEntity(Mixer)
		net.WriteUInt(id, 16)
		net.SendToServer()

		MRP.Play("Success")
		f:Close()
	end

	f:Open()
	montrer(choisi)

	return f
end
MRP_METHLAB.OuvrirTypes = ouvrirTypes

local function recevoirMelangeur()
	local Mixer = net.ReadEntity()
	LocalPlayer().zmlab2_Mixer = Mixer
	ouvrirTypes(Mixer)
end

 
local function recevoirDepot()
	LocalPlayer().zmlab2_Storage = net.ReadEntity()

	local f = Create(600, 365, zmlab2.language["Storage"], function(pnl)
		AddModelList(pnl, zmlab2.config.Storage.Shop,
			function(id) return zmlab2.Storage.BuyCheck(LocalPlayer(), id) == false end,
			function() return false end,
			function(id)
				local st = LocalPlayer().zmlab2_Storage
				if not IsValid(st) or st:GetNextPurchase() > CurTime() then return end

				net.Start("zmlab2_Storage_Buy")
				net.WriteEntity(st)
				net.WriteUInt(id, 16)
				net.SendToServer()
			end,
			function(raw)
				return { model = raw.model, render = { FOV = 35 }, color = raw.color, bodygroup = { [0] = 5 } },
					raw.name, argent(raw.price)
			end)
	end)

	f:SetSubtitle("Cliquez pour acheter : l'objet sort à côté du dépôt")
end

 
local function recevoirTente()
	local ply = LocalPlayer()
	ply.zmlab2_Tent = net.ReadEntity()
	ply.zmlab2_TentID = net.ReadInt(16)
	ply.zmlab2_TentFold = net.ReadBool()

	local tente = ply.zmlab2_Tent
	if not IsValid(tente) then return end

	local L = zmlab2.language

	 
	if ply.zmlab2_TentFold == true then
		MRP.Confirm(L["TentFoldInfo01"], L["TentFoldInfo02"], function()
			net.Start("zmlab2_Tent_Fold")
			net.WriteEntity(tente)
			net.SendToServer()
		end, { confirmLabel = L["TentFoldAction"], variant = "danger" })
		return
	end

	 
	if tente:GetBuildState() < 1 then
		local f = Create(700, 470, L["SelectTentType"], function(pnl)
			local bas = vgui.Create("MRPButton", pnl)
			bas:Dock(BOTTOM)
			bas:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
			bas:SetLabel(L["TentAction_Build"])
			bas:SetIcon("home")
			bas:SetVariant("primary")
			bas.DoClick = function()
				net.Start("zmlab2_Tent_Build")
				net.WriteEntity(tente)
				net.SendToServer()
				pnl:Close()
			end

			local function choisir(id)
				net.Start("zmlab2_Tent_ChangeType")
				net.WriteEntity(tente)
				net.WriteInt(id, 16)
				net.SendToServer()
				ply.zmlab2_TentID = id
			end

			AddModelList(pnl, zmlab2.config.Tent,
				function(id)
					local t = zmlab2.config.Tent[id]
					return t.customcheck and t.customcheck(ply) == false or false
				end,
				function(id) return ply.zmlab2_TentID == id end,
				choisir,
				function(raw)
					return { model = raw.model, render = { FOV = 40 }, color = raw.color, bodygroup = { [0] = 5 } },
						raw.name, argent(raw.price)
				end,
				function(grille)
					carte(grille, {
						name = L["TentType_None"], sub = "Remballer le kit",
						selected = function() return ply.zmlab2_TentID == -1 end,
						click = function() choisir(-1) end,
					})
				end)
		end)

		f:SetSubtitle("Le prix est prélevé une fois la tente montée")
		return
	end

	 
	Create(500, 300, L["LightColor"], function(pnl)
		AddColorList(pnl, zmlab2.Tent_LightColors,
			function() return false end,
			function(id) return IsValid(tente) and tente:GetColorID() == id end,
			function(id)
				net.Start("zmlab2_Tent_UpdateLightColorID")
				net.WriteEntity(tente)
				net.WriteUInt(id, 16)
				net.SendToServer()
			end)
	end)
end

 
local function recevoirEquipement()
	LocalPlayer().zmlab2_Equipment = net.ReadEntity()
	zclib.PointerSystem.Stop()
	OpenEquipment()
end

 
 
 

function MRP_METHLAB.PoserMenus()
	local It = zmlab2.Interface
	local R = MRP_METHLAB.Remplacer

	R("Interface.Create", It, "Create", Create)
	R("Interface.AddModelList", It, "AddModelList", AddModelList)
	R("Interface.AddColorList", It, "AddColorList", AddColorList)
	R("Interface.CreateTooltip", It, "CreateTooltip", CreateTooltip)
	R("Equipment.OpenInterface", zmlab2.Equipment, "OpenInterface", OpenEquipment)

	MRP_METHLAB.R.zmlab2_Mixer_OpenInterface = recevoirMelangeur
	MRP_METHLAB.R.zmlab2_Storage_OpenInterface = recevoirDepot
	MRP_METHLAB.R.zmlab2_Tent_OpenInterface = recevoirTente
	MRP_METHLAB.R.zmlab2_Equipment_OpenInterface = recevoirEquipement

	net.Receive("zmlab2_Mixer_OpenInterface", recevoirMelangeur)
	net.Receive("zmlab2_Storage_OpenInterface", recevoirDepot)
	net.Receive("zmlab2_Tent_OpenInterface", recevoirTente)
	net.Receive("zmlab2_Equipment_OpenInterface", recevoirEquipement)
end

