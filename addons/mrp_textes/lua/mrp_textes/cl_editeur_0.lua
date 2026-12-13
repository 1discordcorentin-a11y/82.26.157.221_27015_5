-- oink.industries
-- lua source: addons/mrp_textes/lua/mrp_textes/cl_editeur.lua

















local T = MRP_Textes

local DOSSIER = "mrp_textes"
local F_MODELES = DOSSIER .. "/modeles.json"
local F_BROUILLON = DOSSIER .. "/brouillon.json"
local MAX_MODELES = 12

 
 
 

local function lireJSON(f)
	local s = file.Read(f, "DATA")
	return s and util.JSONToTable(s) or nil
end

local function ecrireJSON(f, t)
	if not file.IsDir(DOSSIER, "DATA") then file.CreateDir(DOSSIER) end
	file.Write(f, util.TableToJSON(t))
end

 
local function brut(c)
	local out = T.Nettoyer(c) or T.ContenuDefaut()
	return out
end

T.Brouillon = T.Brouillon or brut(lireJSON(F_BROUILLON) or T.ContenuDefaut())
T.Apercu = T.Apercu or T.Nettoyer(T.Brouillon)
T.BrouillonEnvoye = false

local function envoyerBrouillon()
	local c = T.Nettoyer(T.Brouillon)
	if not c then return end
	net.Start(T.Net.Brouillon)
		T.EcrireContenu(c)
	net.SendToServer()
	T.BrouillonEnvoye = true
end

 
function T.BrouillonChange()
	T.Apercu = T.Nettoyer(T.Brouillon)
	if T.Edition then return end
	timer.Create("MRP_Textes.Brouillon", 0.3, 1, function()
		envoyerBrouillon()
		ecrireJSON(F_BROUILLON, T.Brouillon)
	end)
end

local function flush()
	if timer.Exists("MRP_Textes.Brouillon") then
		timer.Remove("MRP_Textes.Brouillon")
		envoyerBrouillon()
		ecrireJSON(F_BROUILLON, T.Brouillon)
	end
end
T.FlushBrouillon = flush

 
 
 

local modeles = lireJSON(F_MODELES) or {}

local function sauverModeles() ecrireJSON(F_MODELES, modeles) end

local function titreDe(c)
	for _, l in ipairs(c.li or {}) do
		if l.t and l.t ~= "" then return l.t end
	end
	return "Texte"
end

 
 
 

local sauvegarde  

local function cloneContenu(c)
	local out = table.Copy(c)
	out._m = nil
	return brut(out)
end

function T.DebutEdition(t)
	if not T.Edition then sauvegarde = T.Brouillon end
	T.Edition = t.id
	T.Brouillon = cloneContenu(t.c)
	T.BrouillonChange()
	if T.OuvrirEditeur then T.OuvrirEditeur() end
end

function T.FinEdition()
	if not T.Edition then return end
	T.Edition = nil
	if sauvegarde then T.Brouillon = sauvegarde end
	sauvegarde = nil
	T.BrouillonChange()
	if T.Reconstruire then T.Reconstruire() end
end

function T.ValiderEdition()
	local c = T.Nettoyer(T.Brouillon)
	if not (T.Edition and c) then return end
	net.Start(T.Net.Modifier)
		net.WriteUInt(T.Edition, 16)
		T.EcrireContenu(c)
	net.SendToServer()
	T.FinEdition()
end

local function notifier(texte, genre)
	if MRP and MRP.Notify then MRP.Notify(texte, genre or "info", 4) else chat.AddText(texte) end
end

 
function T.Reprendre(pos)
	local best, bestD = nil, 48 * 48
	for _, t in pairs(T.Liste) do
		local d = t.pos:DistToSqr(pos)
		if d < bestD then best, bestD = t, d end
	end
	if not best then return false end
	if best.sid ~= LocalPlayer():SteamID64() and not T.EstStaff(LocalPlayer()) then
		notifier("Ce texte n'est pas à vous.", "warning")
		return false
	end
	T.DebutEdition(best)
	return true
end

 
 
 

local S = function(n) return MRP.S(n) end

 
local function pastille(parent, getCol, onPick, alpha)
	local p = vgui.Create("DButton", parent)
	p:SetText("")
	p:SetSize(S(40), S(40))
	p.Paint = function(self, w, h)
		local col = getCol()
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Sunken)
		MRP.Draw.RoundedBox(S(5), S(5), w - S(10), h - S(10), S(MRP.Radius.SM), Color(col.r, col.g, col.b, math.max(col.a or 255, 60)))
		MRP.Draw.Outline(S(5), S(5), w - S(10), h - S(10), S(MRP.Radius.SM), S(1), MRP.Color.BorderStrong)
		if self:IsHovered() then MRP.Draw.Outline(0, 0, w, h, S(MRP.Radius.MD), S(2), MRP.Color.Primary) end
	end
	p.DoClick = function(self)
		T.ChoisirCouleur(self, getCol(), onPick, alpha)
	end
	return p
end

local nuancier

 
function T.ChoisirCouleur(ancre, actuelle, onPick, alpha)
	if IsValid(nuancier) then nuancier:Remove() end

	local cols, d, g = 8, S(30), S(6)
	local pad = S(MRP.Space.SM)
	local w = cols * d + (cols - 1) * g + pad * 2
	local h = 2 * d + g + pad * 3 + S(36)

	local root = ancre:GetParent()
	while IsValid(root:GetParent()) and root:GetParent() ~= vgui.GetWorldPanel() do root = root:GetParent() end

	nuancier = vgui.Create("DPanel", root)
	nuancier:SetSize(w, h)
	local ax, ay = root:ScreenToLocal(ancre:LocalToScreen(0, ancre:GetTall()))
	nuancier:SetPos(math.Clamp(ax, 0, root:GetWide() - w), math.Clamp(ay + S(4), 0, root:GetTall() - h))
	nuancier.Paint = function(_, pw, ph)
		MRP.Draw.RoundedBox(0, 0, pw, ph, S(MRP.Radius.LG), MRP.Color.Elevated)
		MRP.Draw.Outline(0, 0, pw, ph, S(MRP.Radius.LG), S(1), MRP.Color.Border)
	end

	for i, col in ipairs(T.Nuancier) do
		local b = vgui.Create("DButton", nuancier)
		b:SetText("")
		b:SetSize(d, d)
		b:SetPos(pad + ((i - 1) % cols) * (d + g), pad + math.floor((i - 1) / cols) * (d + g))
		b.Paint = function(self, bw, bh)
			local r = bw / 2 * (self:IsHovered() and 1 or 0.85)
			MRP.Draw.Circle(bw / 2, bh / 2, r, col)
			if col.r == actuelle.r and col.g == actuelle.g and col.b == actuelle.b then
				MRP.Draw.Arc(bw / 2, bh / 2, bw / 2 - S(1), S(2), 0, 360, MRP.Color.Primary)
			end
		end
		b.DoClick = function()
			onPick(Color(col.r, col.g, col.b, actuelle.a or 255))
			nuancier:Remove()
		end
	end

	local autre = vgui.Create("MRPButton", nuancier)
	autre:SetButtonSize("sm")
	autre:SetVariant("ghost")
	autre:SetLabel("Autre couleur…")
	autre:SetIcon("palette")
	autre:SetPos(pad, h - pad - S(36))
	autre:SetSize(w - pad * 2, S(36))
	autre.DoClick = function()
		nuancier:Clear()
		nuancier:SetTall(S(260) + pad * 2)
		local mix = vgui.Create("DColorMixer", nuancier)
		mix:Dock(FILL)
		mix:DockMargin(pad, pad, pad, pad)
		mix:SetPalette(false)
		mix:SetAlphaBar(alpha ~= false)
		mix:SetWangs(true)
		mix:SetColor(Color(actuelle.r, actuelle.g, actuelle.b, actuelle.a or 255))
		mix.ValueChanged = function(_, c) onPick(Color(c.r, c.g, c.b, alpha ~= false and c.a or 255)) end
	end

	nuancier.Think = function(self)
		if input.IsMouseDown(MOUSE_LEFT) and not self:IsChildHovered() and not self:IsHovered() and not ancre:IsHovered() then
			self:Remove()
		end
	end
end

 
 
 

local cadre

function T.EditeurOuvert() return IsValid(cadre) end

function T.FermerEditeur()
	if IsValid(nuancier) then nuancier:Remove() end
	if IsValid(cadre) then cadre:Close() end
	cadre = nil
	flush()
end

local function section(parent, titre, droite)
	local p = vgui.Create("Panel", parent)
	p:SetTall(S(30))
	p.Paint = function(_, w, h)
		MRP.Draw.Text(MRP.Upper and MRP.Upper(titre) or titre, MRP.Font.Micro, 0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if droite then
			MRP.Draw.Text(droite(), MRP.Font.Micro, w, h / 2, MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
	return p
end

local function vide(parent, icone, titre, texte)
	local p = vgui.Create("Panel", parent)
	p:SetTall(S(60))
	p.Paint = function(_, w, h) MRP.Draw.Slot(0, 0, w, h, icone, titre, texte) end
	return p
end

local function mesTextes()
	local sid = LocalPlayer():SteamID64()
	local out = {}
	for _, t in pairs(T.Liste) do
		if t.sid == sid and not t.perm then out[#out + 1] = t end
	end
	local eye = LocalPlayer():GetPos()
	table.sort(out, function(a, b) return a.pos:DistToSqr(eye) < b.pos:DistToSqr(eye) end)
	return out
end

local function compteur()
	local lim = T.Limite(LocalPlayer())
	if T.EstStaff(LocalPlayer()) then return ("%d, sans limite"):format(#mesTextes()) end
	return ("%d / %d"):format(#mesTextes(), lim)
end
T.Compteur = compteur

local function construire(corps)
	corps:Clear()
	local c = T.Brouillon
	local ultraOk = T.PeutUltra(LocalPlayer())

	local pied = vgui.Create("Panel", corps)
	pied:Dock(BOTTOM)
	pied:DockMargin(0, S(MRP.Space.SM), 0, 0)
	pied:SetTall(S(54))

	local scroll = vgui.Create("MRPScrollPanel", corps)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)

	 
	scroll:Add(section(scroll, "Style"))
	local styles = scroll:Add("Panel")
	styles:SetTall(S(42))
	for i, st in ipairs(T.Styles) do
		local b = vgui.Create("MRPButton", styles)
		b:SetButtonSize("sm")
		b:SetVariant(c.st == st.id and "secondary" or "ghost")
		b:SetLabel(st.nom)
		if st.ultra and not ultraOk then b:SetIcon("lock") end
		b:MRPTooltip(st.ultra and not ultraOk and (st.aide .. " - réservé aux Ultra") or st.aide)
		b.DoClick = function()
			if st.ultra and not ultraOk then return notifier("Le néon est réservé aux Ultra.", "warning") end
			c.st = st.id
			T.BrouillonChange()
			T.Reconstruire()
		end
		styles.PerformLayout = function(self, w)
			local n, g = #T.Styles, S(6)
			local bw = (w - g * (n - 1)) / n
			for k, child in ipairs(self:GetChildren()) do
				child:SetPos((k - 1) * (bw + g), 0)
				child:SetSize(bw, self:GetTall())
			end
		end
	end

	 
	scroll:Add(section(scroll, "Police et effet"))
	local rang = scroll:Add("Panel")
	rang:SetTall(S(54))
	local police = vgui.Create("MRPComboBox", rang)
	for i, p in ipairs(T.Polices) do police:AddChoice(p.nom, i, i == c.po) end
	police.OnSelect = function(_, _, data) c.po = data T.BrouillonChange() end

	local effet = vgui.Create("MRPComboBox", rang)
	for i = 0, T.NB_EFFETS do
		local nom = T.Effets[i].nom
		if i > 0 and not ultraOk then nom = nom .. " (Ultra)" end
		effet:AddChoice(nom, i, i == c.fx)
	end
	effet.OnSelect = function(self, _, data)
		if data > 0 and not ultraOk then
			notifier("Les effets animés sont réservés aux Ultra.", "warning")
			self:ChooseByData(c.fx, true)
			return
		end
		c.fx = data
		T.BrouillonChange()
	end
	rang.PerformLayout = function(_, w, h)
		local g = S(6)
		police:SetPos(0, 0) police:SetSize((w - g) * 0.55, h)
		effet:SetPos((w - g) * 0.55 + g, 0) effet:SetSize((w - g) * 0.45, h)
	end

	 
	scroll:Add(section(scroll, "Lignes", function() return ("%d / %d"):format(#c.li, T.LIGNES) end))

	for i, l in ipairs(c.li) do
		local row = scroll:Add("Panel")
		row:SetTall(S(54))

		local coul = pastille(row, function() return l.c end, function(col) l.c = col T.BrouillonChange() end)

		local saisie = vgui.Create("MRPTextEntry", row)
		saisie:SetPlaceholder(("Ligne %d"):format(i))
		saisie:SetValue(l.t)
		saisie:SetUpdateOnType(true)
		saisie.OnValueChange = function(_, v)
			l.t = MRP.Cut and MRP.Cut(v, T.CARACTERES) or string.sub(v, 1, T.CARACTERES)
			T.BrouillonChange()
		end
		saisie.OnEnter = function(self) self:KillFocus() end

		 
		local taille = vgui.Create("DPanel", row)
		taille:SetCursor("sizens")
		taille:MRPTooltip("Taille : molette, ou clic gauche / droit")
		local function regler(d)
			l.s = math.Clamp(l.s + d, T.TAILLE_MIN, T.TAILLE_MAX)
			T.BrouillonChange()
		end
		taille.Paint = function(self, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Sunken)
			MRP.Draw.Text(tostring(l.s), MRP.Font.BodyStrong, w / 2, h / 2 - S(7), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("taille", MRP.Font.Micro, w / 2, h / 2 + S(13), MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		taille.OnMouseWheeled = function(_, d) regler(d * (input.IsShiftDown() and 10 or 2)) return true end
		taille.OnMousePressed = function(_, code) regler(code == MOUSE_RIGHT and -5 or 5) end

		local suppr
		if #c.li > 1 then
			suppr = vgui.Create("MRPIconButton", row)
			suppr:SetIcon("close")
			suppr:MRPTooltip("Retirer la ligne")
			suppr.DoClick = function()
				table.remove(c.li, i)
				T.BrouillonChange()
				T.Reconstruire()
			end
		end

		row.PerformLayout = function(_, w, h)
			local g = S(6)
			local x = 0
			coul:SetPos(0, (h - coul:GetTall()) / 2) x = coul:GetWide() + g
			local tw, sw = S(62), suppr and S(40) or 0
			local fin = w - tw - (suppr and (sw + g) or 0)
			saisie:SetPos(x, 0) saisie:SetSize(fin - x - g, h)
			taille:SetPos(fin, 0) taille:SetSize(tw, h)
			if suppr then suppr:SetPos(w - sw, (h - sw) / 2) suppr:SetSize(sw, sw) end
		end
	end

	if #c.li < T.LIGNES then
		local ajout = scroll:Add("MRPButton")
		ajout:SetButtonSize("sm")
		ajout:SetVariant("ghost")
		ajout:SetIcon("plus")
		ajout:SetLabel("Ajouter une ligne")
		ajout.DoClick = function()
			local der = c.li[#c.li]
			c.li[#c.li + 1] = { t = "", s = der and der.s or T.TAILLE_DEF, c = der and Color(der.c.r, der.c.g, der.c.b, der.c.a) or Color(249, 247, 246) }
			T.BrouillonChange()
			T.Reconstruire()
		end
	end

	 
	if c.st == 3 then
		local fond = scroll:Add("Panel")
		fond:SetTall(S(44))
		local p = pastille(fond, function() return c.fd end, function(col) c.fd = col T.BrouillonChange() end)
		fond.Paint = function(_, w, h)
			MRP.Draw.Text("Couleur de la plaque", MRP.Font.Body, p:GetWide() + S(10), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	if T.EstStaff(LocalPlayer()) and not T.Edition then
		local perm = scroll:Add("MRPToggle")
		perm:SetLabel("Texte permanent (équipe)")
		perm:SetDescription("Reste après la déconnexion et le redémarrage")
		perm:SetChecked(GetConVar("mrp_textes_permanent") and GetConVar("mrp_textes_permanent"):GetBool() or false, true)
		perm.OnChange = function(_, v) RunConsoleCommand("mrp_textes_permanent", v and "1" or "0") end
	end

	 
	scroll:Add(section(scroll, "Mes modèles", function() return ("%d / %d"):format(#modeles, MAX_MODELES) end))
	if #modeles == 0 then
		scroll:Add(vide(scroll, "star", "Aucun modèle", "Gardez ce texte pour le reposer en un clic"))
	end
	for k, m in ipairs(modeles) do
		local row = scroll:Add("Panel")
		row:SetTall(S(42))
		local b = vgui.Create("MRPButton", row)
		b:SetButtonSize("sm")
		b:SetVariant("secondary")
		b:SetLabel(MRP.Truncate and MRP.Truncate(m.nom or "Texte", MRP.Font.SmallStrong, S(300)) or (m.nom or "Texte"))
		b.DoClick = function()
			T.Brouillon = brut(table.Copy(m.c))
			T.BrouillonChange()
			T.Reconstruire()
		end
		local x = vgui.Create("MRPIconButton", row)
		x:SetIcon("trash")
		x:MRPTooltip("Oublier ce modèle")
		x.DoClick = function()
			table.remove(modeles, k)
			sauverModeles()
			T.Reconstruire()
		end
		row.PerformLayout = function(_, w, h)
			x:SetSize(h, h) x:SetPos(w - h, 0)
			b:SetPos(0, 0) b:SetSize(w - h - S(6), h)
		end
	end
	if #modeles < MAX_MODELES and not T.Edition then
		local garder = scroll:Add("MRPButton")
		garder:SetButtonSize("sm")
		garder:SetVariant("ghost")
		garder:SetIcon("star")
		garder:SetLabel("Garder ce texte comme modèle")
		garder.DoClick = function()
			local copie = T.Nettoyer(T.Brouillon)
			if not copie then return notifier("Le texte est vide.", "warning") end
			table.insert(modeles, 1, { nom = titreDe(copie), c = copie })
			sauverModeles()
			T.Reconstruire()
		end
	end

	 
	scroll:Add(section(scroll, "Mes textes posés", compteur))
	local mes = mesTextes()
	if #mes == 0 then
		local lim = T.Limite(LocalPlayer())
		scroll:Add(vide(scroll, "edit", "Aucun texte posé",
			lim > 0 and "Clic gauche sur un mur pour poser" or "Votre métier ne pose pas de textes"))
	end
	for _, t in ipairs(mes) do
		local row = scroll:Add("Panel")
		row:SetTall(S(42))
		row.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w - h * 2 - S(12), h, S(MRP.Radius.MD), MRP.Color.Sunken)
			MRP.Draw.Text(MRP.Truncate and MRP.Truncate(titreDe(t.c), MRP.Font.SmallStrong, w - h * 2 - S(90)) or titreDe(t.c),
				MRP.Font.SmallStrong, S(12), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local m = math.Round(LocalPlayer():GetPos():Distance(t.pos) * 0.019)
			MRP.Draw.Text(("%d m"):format(m), MRP.Font.Micro, w - h * 2 - S(24), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		local e = vgui.Create("MRPIconButton", row)
		e:SetIcon("edit")
		e:MRPTooltip("Modifier")
		e.DoClick = function() T.DebutEdition(t) T.Reconstruire() end
		local x = vgui.Create("MRPIconButton", row)
		x:SetIcon("trash")
		x:MRPTooltip("Retirer")
		x.DoClick = function()
			net.Start(T.Net.Supprimer)
				net.WriteUInt(t.id, 16)
			net.SendToServer()
		end
		row.PerformLayout = function(_, w, h)
			x:SetSize(h, h) x:SetPos(w - h, 0)
			e:SetSize(h, h) e:SetPos(w - h * 2 - S(6), 0)
		end
	end

	 

	if T.Edition then
		local ok = vgui.Create("MRPButton", pied)
		ok:SetVariant("primary")
		ok:SetLabel("Enregistrer")
		ok:SetIcon("check")
		ok.DoClick = function() T.ValiderEdition() end
		local annuler = vgui.Create("MRPButton", pied)
		annuler:SetVariant("ghost")
		annuler:SetLabel("Annuler")
		annuler.DoClick = function() T.FinEdition() end
		pied.PerformLayout = function(_, w, h)
			annuler:SetSize(S(130), h) annuler:SetPos(w - S(130), 0)
			ok:SetSize(w - S(136), h) ok:SetPos(0, 0)
		end
	else
		local prix = math.floor(T.Num("prix"))
		pied.Paint = function(_, w, h)
			local txt = "Clic gauche sur un mur : poser"
			if prix > 0 and not T.EstStaff(LocalPlayer()) then
				txt = txt .. " pour " .. (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(prix) or (prix .. " $"))
			end
			MRP.Draw.Text(txt, MRP.Font.SmallStrong, w / 2, h / 2 - S(9), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("Clic droit sur un de vos textes : le modifier", MRP.Font.Micro, w / 2, h / 2 + S(12), MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function T.Reconstruire()
	if not IsValid(cadre) then return end
	cadre:SetTitle(T.Edition and "Modifier le texte" or "Textes")
	construire(cadre.Body)
end

function T.ListeChangee()
	if IsValid(cadre) then
		 
		local f = vgui.GetKeyboardFocus()
		if IsValid(f) and f:HasParent(cadre) then return end
		T.Reconstruire()
	end
end

function T.OuvrirEditeur()
	if IsValid(cadre) then return T.Reconstruire() end

	cadre = vgui.Create("MRPFrame")
	cadre:SetModal(false)
	cadre:SetSound(true)
	cadre:SetTitle(T.Edition and "Modifier le texte" or "Textes")
	cadre:SetIcon("edit")
	cadre:SetSize(S(440), math.min(S(780), ScrH() - S(120)))
	cadre:SetBodyPadding(MRP.Space.LG)
	cadre:Open()
	 
	cadre:SetPos(ScrW() - cadre:GetWide() - S(40), (ScrH() - cadre:GetTall()) / 2)
	 
	cadre:SetKeyboardInputEnabled(false)
	cadre.OnClose = function()
		if T.Edition then T.FinEdition() end
		flush()
	end
	cadre.Think = function(self)
		if self.m_closing then return end
		if not T.OutilEnMain() then T.FermerEditeur() end
	end

	construire(cadre.Body)
end

 
hook.Add("OnTextEntryGetFocus", "MRP_Textes.Clavier", function(p)
	if IsValid(cadre) and p:HasParent(cadre) then cadre:SetKeyboardInputEnabled(true) end
end)

hook.Add("OnTextEntryLoseFocus", "MRP_Textes.Clavier", function(p)
	if IsValid(cadre) and p:HasParent(cadre) then cadre:SetKeyboardInputEnabled(false) end
end)

 
 
 

 
hook.Add("PlayerBindPress", "MRP_Textes.Editeur", function(_, bind, presse)
	if not presse or not string.find(bind, "+menu_context", 1, true) then return end
	if not T.OutilEnMain() then return end
	if IsValid(cadre) then T.FermerEditeur() else T.OuvrirEditeur() end
	return true
end)

 
hook.Add("GUIMousePressed", "MRP_Textes.Monde", function(code, dir)
	if not IsValid(cadre) or not T.OutilEnMain() then return end

	local f = vgui.GetKeyboardFocus()
	if IsValid(f) and f:HasParent(cadre) then f:KillFocus() return end

	if code == MOUSE_LEFT and not T.Edition then
		flush()
		if not T.BrouillonEnvoye then envoyerBrouillon() end
		local cv = GetConVar("mrp_textes_permanent")
		net.Start(T.Net.Poser)
			net.WriteNormal(dir)
			net.WriteBool(cv and cv:GetBool() or false)
		net.SendToServer()
	elseif code == MOUSE_RIGHT then
		local tr = T.TraceVisee(dir)
		if tr and tr.Hit then T.Reprendre(tr.HitPos) end
	end
end)

 
hook.Add("Think", "MRP_Textes.PremierEnvoi", function()
	if T.BrouillonEnvoye then return end
	if T.OutilEnMain() then envoyerBrouillon() end
end)

concommand.Add("mrp_textes_editeur", function()
	if not T.OutilEnMain() then
		RunConsoleCommand("gmod_tool", T.OUTIL)
		timer.Simple(0.3, function() if T.OutilEnMain() then T.OuvrirEditeur() end end)
		return
	end
	T.OuvrirEditeur()
end)

