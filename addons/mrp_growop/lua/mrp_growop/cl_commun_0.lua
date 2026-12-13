-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_commun.lua












MRP_GROWOP = MRP_GROWOP or {}
MRP_GROWOP.UI = MRP_GROWOP.UI or {}

local U = MRP_GROWOP.UI

 
 
 

 
function U.Pret()
	return MRP ~= nil and MRP.Draw ~= nil and MRP.Color ~= nil and vgui.GetControlTable("MRPFrame") ~= nil
end

 
function U.L(cle, repli)
	local t = zgo2 and zgo2.language and zgo2.language[cle]
	if isstring(t) and t ~= "" then return t end
	return repli or cle
end

function U.Argent(n)
	if MRP_ZCLIB and MRP_ZCLIB.Argent then return MRP_ZCLIB.Argent(n) end
	return MRP.Money(math.Round(tonumber(n) or 0))
end

 
function U.Grammes(n)
	return MRP.Number(math.Round(tonumber(n) or 0)) .. MRP_GROWOP.NB .. ((zgo2.config and zgo2.config.UoM) or "g")
end

 
function U.Pourcent(n)
	return MRP.Number(math.Round(tonumber(n) or 0)) .. MRP_GROWOP.NB .. "%"
end

 
function U.Duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	local h, m, sec = math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60
	if h > 0 then return ("%d" .. MRP_GROWOP.NB .. "h %02d"):format(h, m) end
	if m > 0 then return ("%d" .. MRP_GROWOP.NB .. "min %02d"):format(m, sec) end
	return sec .. MRP_GROWOP.NB .. "s"
end

 
function U.Chrono(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	return ("%02d:%02d"):format(math.floor(s / 60), s % 60)
end

 
 
 

local courante

 
 
 
 
 
function U.Fenetre(opts)
	if IsValid(courante) then courante:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(opts.title or "")
	if opts.subtitle then f:SetSubtitle(opts.subtitle) end
	if opts.icon then f:SetIcon(opts.icon) end
	f:SetVeil(false)

	local w = math.min(MRP.S(opts.w or 720), ScrW() - MRP.S(32))
	local h = math.min(MRP.S(opts.h or 560), ScrH() - MRP.S(32))
	f:SetSize(w, h)
	f:Center()
	f:Open()

	courante = f
	return f, f.Body
end

function U.Courante() return IsValid(courante) and courante or nil end

function U.Fermer()
	if IsValid(courante) then courante:Close() end
end

 
 
 

 
function U.Carte(parent, peindre, variant)
	local p = vgui.Create("DPanel", parent)
	p.Paint = function(s, w, h)
		local r = MRP.S(MRP.Radius.LG)
		if variant ~= "ghost" then
			MRP.Draw.RoundedBox(0, 0, w, h, r, variant == "sunken" and MRP.Color.Sunken or MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		end
		if peindre then peindre(s, w, h) end
	end
	return p
end

 
function U.Bouton(parent, label, variant, icon, fn)
	local b = vgui.Create("MRPButton", parent)
	b:SetLabel(label)
	b:SetVariant(variant or "secondary")
	if icon then b:SetIcon(icon) end
	b.DoClick = function() if fn then fn(b) end end
	return b
end

 
function U.Texte(txt, role, x, y, col, maxW, ax, ay)
	local font = MRP.Font[role] or MRP.Font.Body
	txt = tostring(txt or "")
	if maxW then txt = MRP.Truncate(txt, font, maxW) end
	MRP.Draw.Text(txt, font, x, y, col or MRP.Color.Text, ax, ay)
end

 
function U.Ligne(label, valeur, x, y, w, col)
	U.Texte(label, "Small", x, y, MRP.Color.TextMuted, w * 0.55)
	U.Texte(valeur, "SmallStrong", x + w, y, col or MRP.Color.Text, w * 0.45, TEXT_ALIGN_RIGHT)
end

 
function U.Jauge(x, y, w, h, frac, col)
	frac = math.Clamp(tonumber(frac) or 0, 0, 1)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.ControlBgHover)
	if frac > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(h, w * frac), h, h / 2, col or MRP.Color.Text)
	end
end

 
 
 
 
function U.Apercu(parent, donnees)
	local img = vgui.Create("MRPImage", parent)
	img:SetFit("contain")
	img:SetIcon("box")
	img:SetBackgroundColor(MRP.Color.Sunken)

	if donnees and zclib and zclib.Snapshoter then
		local ok, chemin = pcall(zclib.Snapshoter.Get, donnees, img)
		if ok and isstring(chemin) then img:SetMaterial(chemin) end
	end

	return img
end

 
function U.ApercuObjet(objet)
	if not objet then return nil end

	if objet.class == "zgo2_seed" then
		local plante = zgo2.Plant.GetData(objet.id)
		if plante then
			return { class = "zgo2_plant", model = "models/zerochain/props_growop2/zgo2_plant_root.mdl", PlantID = plante.uniqueid }
		end
	elseif objet.class == "zgo2_pot" then
		local pot = zgo2.Pot.GetData(objet.id)
		if pot then
			return { class = "zgo2_pot", model = zgo2.Pot.GetModel(objet.id), PotID = pot.uniqueid }
		end
	end

	if objet.mdl then return { class = objet.class, model = objet.mdl } end
end

 
function U.ApercuVariete(id)
	local plante = zgo2.Plant.GetData(id)
	if not plante then return nil end
	return { class = "zgo2_seed", model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl", PlantID = plante.uniqueid or id }
end

 
function U.Liste(parent)
	local s = vgui.Create("MRPScrollPanel", parent)
	s:Dock(FILL)
	s:SetItemSpacing(MRP.Space.XS)
	return s
end

 
function U.Vide(parent, icone, titre, texte)
	local e
	if parent.SetItemSpacing then
		 
		e = vgui.Create("MRPEmptyState")
		parent:Add(e)
		e:SetTall(MRP.S(220))
	else
		e = vgui.Create("MRPEmptyState", parent)
		e:Dock(FILL)
	end
	e:SetIcon(icone or "box")
	e:SetTitle(titre or "")
	e:SetDescription(texte or "")
	return e
end

 
 
 

 
 
function U.CarteHUD(opts)
	local Draw = MRP.Draw
	local w = MRP.SH(300)
	local pad = MRP.SH(12)
	local box = MRP.SH(34)
	local h = pad * 2 + box + (opts.frac and MRP.SH(14) or 0)
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(opts.y or (ScrH() * 0.80))
	local r = MRP.SH(MRP.Radius.LG)
	local tone = opts.tone or MRP.Color.Primary

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), tone)
	local ic = MRP.SH(18)
	MRP.Icon(opts.icon or "info", x + pad + (box - ic) / 2, y + pad + (box - ic) / 2, ic, MRP.Color.OverlayInk)

	local tx = x + pad + box + MRP.SH(10)
	local tw = w - (tx - x) - pad

	Draw.Text(MRP.Truncate(opts.title or "", MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText)
	if opts.sub then
		Draw.Text(MRP.Truncate(opts.sub, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(18), MRP.Color.OverlayMuted)
	end

	if opts.frac then
		local by, bh = y + pad + box + MRP.SH(6), MRP.SH(6)
		Draw.RoundedBox(x + pad, by, w - pad * 2, bh, bh / 2, MRP.Color.OverlayTrack)
		local f = math.Clamp(opts.frac, 0, 1)
		if f > 0 then Draw.RoundedBox(x + pad, by, math.max(bh, (w - pad * 2) * f), bh, bh / 2, tone) end
	end

	return x, y, w, h
end

 
 
 


















 
function U.Ecran(ent, pos, ang, echelle, fn)
	cam.Start3D2D(pos, ang, echelle / MRP.S(1))
		MRP.Screen.Begin(ent)
		local ok, err = pcall(fn)
		MRP.Screen.End()
	cam.End3D2D()
	if not ok then ErrorNoHalt("[mrp_growop] ecran : " .. tostring(err) .. "\n") end
end

 
function U.Police(role, facteur)
	return MRP.FontAt(role, facteur or 3)
end

 
function U.Pastille(x, y, taille, icone, actif, vise)
	local S = MRP.Screen
	local r = taille / 2
	S.Circle(x, y, r, actif and MRP.Color.Primary or S.Col("Raise"))
	if vise then S.Arc(x, y, r + taille * 0.06, taille * 0.06, 0, 360, S.Col("Text")) end
	local ic = taille * 0.5
	S.Icon(icone, x - ic / 2, y - ic / 2, ic, actif and MRP.Color.TextOnBrand or S.Col("Text"))
end

 
function U.JaugeEcran(x, y, w, h, frac, col, icone)
	local S = MRP.Screen
	S.Rect(x, y, w, h, h / 2, S.Col("Bg"))
	local pad = h * 0.18
	local ix = 0
	if icone then
		ix = h
		S.Icon(icone, x + pad, y + pad, h - pad * 2, S.Col("Text"))
	end
	S.Bar(x + ix + pad, y + h * 0.35, w - ix - pad * 2, h * 0.30, frac, col or MRP.Color.Primary, S.Col("Track"))
end

 
function U.Etiquette(txt, police, x, y, col, fond)
	local S = MRP.Screen
	local tw = S.TextW(txt, police)
	local th = draw.GetFontHeight(police) / S.K()
	local px, py = th * 0.45, th * 0.18
	if fond ~= false then
		S.Rect(x - tw / 2 - px, y - th / 2 - py, tw + px * 2, th + py * 2, (th + py * 2) / 2, fond or S.Col("Bg"))
	end
	S.Text(txt, police, x, y, col or S.Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
function U.TonDe(col)
	local c = zclib and zclib.colors
	if not c or not col then return MRP.Color.Primary end
	if col == c["blue02"] then return MRP.Color.Info end
	if col == c["green01"] or (zgo2.colors and col == zgo2.colors["green01"]) then return MRP.Color.Success end
	if col == c["yellow01"] then return MRP.Color.Warning end
	if col == c["red01"] then return MRP.Color.Danger end
	return MRP.Color.Primary
end

