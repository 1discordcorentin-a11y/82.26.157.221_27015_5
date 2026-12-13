-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_greffe.lua














local P = MRP_Police

local function S(n) return MRP.S(n) end

local function add(parent, class)
	if parent.GetCanvas then return parent:Add(class) end

	return vgui.Create(class, parent)
end

local function label(parent, text, role, color, wrap)
	local l = add(parent, "MRPLabel")
	l:Dock(TOP)
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	if wrap then l:SetWrap(true) end
	l:SetText(text)
	return l
end

local function button(row, text, icon, variant, onClick)
	local b = row:Add("MRPButton")
	b:SetLabel(text)
	if icon then b:SetIcon(icon) end
	if variant then b:SetVariant(variant) end
	b:SizeToLabel()
	b.DoClick = onClick
	return b
end







 
local function card(page, icon, title, sub, tag, tone, iconCol)
	local c = page:Add("MRPCard")
	c:SetHeading(icon, title, sub, tag, tone, iconCol)

	return c, c:Body()
end

 
local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

 
local function field(body, text)
	return label(body, text, "Caption", MRP.Color.TextMuted)
end

 
local function actions(body)
	local row = body:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("right")
	return row
end

local function plural(n, one, many) return ("%d %s"):format(n, n > 1 and many or one) end

 
 
 

local STATUTS = {
	en_cours = "en cours", purgee = "purgée", caution = "sortie sous caution",
	liberee = "libéré", fusionnee = "cumulée", amende = "contravention",
	evadee = "évadé", reprise = "reprise après évasion", plainte = "plainte",
	preuve = "preuve du médecin légiste",
}

 
local function casierLigne(page, c, nom)
	local item = page:Add("MRPListItem")
	item:Dock(TOP)

	local quoi = c.chefs ~= "" and c.chefs or "Sans chef"

	item:SetLabel(nom and (nom .. " : " .. quoi) or quoi)
	item:SetIcon(c.statut == "amende" and "license" or (c.statut == "plainte" and "message")
		or (c.statut == "preuve" and "search") or "clock")
	item:SetMuted(c.statut ~= "en_cours" and c.statut ~= "evadee")

	local duree = c.statut == "amende" and MRP.Money(c.amende)
		or (c.statut == "plainte" and "plainte")
		or (c.statut == "evadee" and "évadé")
		or (c.statut == "preuve" and "preuve")
		or (c.minutes .. " min")

	item:SetMeta(("%s  %s"):format(os.date("%d/%m", c.t), duree))

	if c.impaye > 0 then
		item:SetMeta(("%s  impayé %s"):format(os.date("%d/%m", c.t), MRP.Money(c.impaye)))
		item:SetMetaColor(MRP.Color.Warning)
	end

	item:SetTooltip(STATUTS[c.statut] or c.statut)

	return item
end

local function pageGreffe(page, s, frame)
	local casier = s.casier or {}

	 
	do
		local head, body = card(page, "user", s.nom, "Présenté au greffe",
			#casier > 0 and plural(#casier, "antécédent", "antécédents") or "Casier vierge",
			#casier > 0 and "warning" or "success")
		head:SetVariant("elevated")

		if #casier == 0 then
			placeholder(body, "check", "Casier vierge", "Aucune peine, contravention ni plainte à son nom")
		end

		for _, c in ipairs(casier) do casierLigne(body, c) end
	end

	 
	local chefsCard, chefs = card(page, "license", "Chefs d'accusation", "Cochez ce qui est retenu contre lui")

	 
	local peineCard, peine = card(page, "clock", "Peine", "Cochez au moins un chef")

	local checked = {}
	local slider, motif, submit

	local function refresh()
		local ids = {}

		for id, on in pairs(checked) do if on then ids[#ids + 1] = id end end

		chefsCard:SetHeading("license", "Chefs d'accusation", "Cochez ce qui est retenu contre lui",
			#ids > 0 and plural(#ids, "retenu", "retenus") or nil, "brand")

		local minutes, amende, _, caution = P.Calculer(ids, (slider and slider:GetValue() or 0) / 100)

		if minutes then
			local texte = ("%s de détention, %s d'amende"):format(MRP.Clock(math.ceil(minutes * 60)), MRP.Money(amende))

			if (caution or 0) > 0 then texte = texte .. (", caution %s"):format(MRP.Money(caution)) end

			peineCard:SetHeading("clock", "Peine", texte,
				"Calculée", "success")
		else
			peineCard:SetHeading("clock", "Peine", "Cochez au moins un chef")
		end

		if IsValid(submit) then submit:SetEnabled(minutes ~= nil and s.prete) end
	end

	for _, chef in ipairs(P.Delits()) do
		local box = chefs:Add("MRPCheckBox")
		box:SetLabel(("%s  (%s min, %s)"):format(chef.label, chef.minutes, MRP.Money(chef.amende)))
		box.OnChange = function(_, on)
			checked[chef.id] = on
			refresh()
		end
	end

	local pct = math.floor((s.marge or 0) * 100)

	slider = peine:Add("MRPSlider")
	slider:SetLabel("Ajustement de l'agent")
	slider:SetMin(-pct)
	slider:SetMax(pct)
	slider:SetSuffix(" %")
	slider:SetValue(0, true)
	slider.OnValueChanged = function() refresh() end

	label(peine, ("Plafond : %s min de jeu connecté. L'amende est prélevée sur son portefeuille, puis sur son compte en banque."):format(s.plafond),
		"Caption", MRP.Color.TextMuted, true)

	motif = peine:Add("MRPTextEntry")
	motif:SetPlaceholder("Motif, circonstances (facultatif)")
	motif:SetIcon("edit")

	if not s.prete then
		placeholder(peine, "lock", "Aucune cellule posée", "Demandez au staff d'en poser sur cette carte")
	end

	submit = button(actions(peine), "Écrouer", "lock", "primary", function()
		local ids = {}

		for id, on in pairs(checked) do if on then ids[#ids + 1] = id end end

		net.Start("mrp_police.Ecrouer")
			net.WriteUInt(math.min(#ids, 20), 5)
			for i = 1, math.min(#ids, 20) do net.WriteUInt(ids[i], 8) end
			net.WriteInt(math.Clamp(math.Round(slider:GetValue()), -100, 100), 8)
			MRP.Net.WriteString(motif:GetValue() or "", P.Config.MaxReason)
		net.SendToServer()

		if IsValid(frame) then frame:Close() end
	end)

	refresh()
end

 
 
 

 
local function detenuLigne(body, det, d, frame)
	local row = body:Add("MRPPanel")
	row:SetVariant("elevated")
	row:SetTall(S(60))

	 
	local fin = RealTime() + (det.restant or 0)

	row.PaintOver = function(_, w, h)
		local pad = S(MRP.Space.SM)
		local s = S(40)

		MRP.Draw.IconTile("lock", pad, (h - s) / 2, s, false)

		local x = pad + s + pad
		local room = w - x - pad - (IsValid(row.caution) and row.caution:GetWide() + pad or 0)
		local reste = math.max(0, math.ceil(fin - RealTime()))

		MRP.Draw.Text(MRP.Truncate(det.nom or "Détenu inconnu", MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2 - S(11), det.nom and MRP.Color.Text or MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(reste > 0 and ("Encore %s"):format(MRP.Clock(reste)) or "Sortie imminente", MRP.Font.Small,
			x, h / 2 + S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if not (d.caution and det.caution) then return end

	local b = vgui.Create("MRPButton", row)
	b:SetVariant("success")
	b:SetButtonSize("sm")
	b:SetIcon("money")
	b:SetLabel(("Caution %s"):format(MRP.Money(det.caution)))
	b:SizeToLabel(MRP.Space.MD)
	b.DoClick = function()
		MRP.Confirm("Payer la caution",
			("Payer %s pour faire sortir ce détenu tout de suite ?"):format(MRP.Money(det.caution)),
			function()
				net.Start("mrp_police.PayerCaution")
					net.WriteUInt(det.id, 32)
				net.SendToServer()

				if IsValid(frame) then frame:Close() end
			end)
	end

	row.caution = b
	row.PerformLayout = function(_, w, h)
		b:SetPos(w - b:GetWide() - S(MRP.Space.SM), (h - b:GetTall()) / 2)
	end
end

local function pageDetenus(page, d, frame)
	local list = d.detenus or {}

	local sub = d.caution and "Un proche peut payer la caution pour le faire sortir"
		or "Qui purge une peine, et pour combien de temps"

	local _, body = card(page, "lock", "En cellule", sub,
		#list > 0 and plural(#list, "détenu", "détenus") or "Vides", #list > 0 and "brand" or "neutral")

	if #list == 0 then
		placeholder(body, "lock", "Cellules vides", "Personne ne purge de peine en ce moment")
		return
	end

	for _, det in ipairs(list) do detenuLigne(body, det, d, frame) end
end

 
 
 

local function pagePlainte(page, d, frame)
	local etat = d.plaignant or { ouvertes = 0, max = 3, attente = 0 }
	local plein = etat.ouvertes >= etat.max

	local tag, tone

	if plein then
		tag, tone = "Limite atteinte", "warning"
	elseif etat.attente > 0 then
		tag, tone = ("Dans %s"):format(MRP.Clock(etat.attente)), "warning"
	elseif etat.ouvertes > 0 then
		tag, tone = ("%d en cours"):format(etat.ouvertes), "neutral"
	end

	local _, body = card(page, "edit", "Porter plainte", "Contre une personne que vous connaissez, ou contre X", tag, tone)

	label(body, "La police prend la suite. Une dénonciation calomnieuse est un délit.",
		"Caption", MRP.Color.TextMuted, true)

	if plein then
		placeholder(body, "clock", "Plaintes en cours",
			("Vous en avez déjà %d : attendez qu'elles soient traitées"):format(etat.ouvertes))
		return
	end

	if etat.attente > 0 then
		placeholder(body, "clock", "Plainte récente",
			("Vous pourrez en déposer une nouvelle dans %s"):format(MRP.Clock(etat.attente)))
	end

	field(body, "Contre qui")

	local qui = body:Add("MRPComboBox")
	qui:AddChoice("Contre X (personne inconnue)", "", true)

	for _, c in ipairs(d.connus or {}) do qui:AddChoice(c.nom, c.id) end

	local perso = ""

	 
	qui.OnSelect = function(_, _, data) perso = data or "" end

	field(body, "Infraction")

	local quoi = body:Add("MRPComboBox")
	quoi:AddChoice("Autre, à préciser", 0, true)

	for _, c in ipairs(P.Code()) do quoi:AddChoice(c.label, c.id) end

	local chef = 0

	quoi.OnSelect = function(_, _, data) chef = tonumber(data) or 0 end

	field(body, "Les faits")

	local faits = body:Add("MRPTextEntry")
	faits:SetTall(S(120))
	faits:SetMultiline(true)
	faits:SetPlaceholder("Où, quand, ce qui s'est passé, à quoi ressemblait la personne…")

	local b = button(actions(body), "Déposer la plainte", "edit", "primary", function()
		net.Start("mrp_police.Plainte")
			MRP.Net.WriteString(perso, 64)
			net.WriteUInt(math.Clamp(chef, 0, 255), 8)
			MRP.Net.WriteString(faits:GetValue() or "", 300)
		net.SendToServer()

		if IsValid(frame) then frame:Close() end
	end)

	b:SetEnabled(etat.attente <= 0)
end

 
 
 

local function traiter(id, op, note, frame)
	net.Start("mrp_police.TraiterPlainte")
		net.WriteUInt(id, 32)
		net.WriteUInt(op, 3)
		MRP.Net.WriteString(note or "", 160)
	net.SendToServer()

	if IsValid(frame) then frame:Close() end
end

local function pagePlaintes(page, d, frame)
	local list = d.plaintes or {}

	if #list == 0 then
		local _, body = card(page, "message", "Plaintes à traiter", "Déposées à l'accueil par les citoyens", "Aucune", "neutral")

		placeholder(body, "message", "Aucune plainte en attente", "Les nouvelles plaintes arrivent ici")
		return
	end

	for _, pl in ipairs(list) do
		local prise = pl.statut == "prise"
		local quand = os.date("%d/%m %H:%M", pl.t)

		local _, body = card(page, "message",
			("N°%d  %s contre %s"):format(pl.id, pl.plaignant, pl.vise or "X"),
			pl.chef and ("%s, le %s"):format(pl.chef, quand) or ("Le %s"):format(quand),
			prise and "Prise en charge" or "Ouverte", prise and "info" or "brand")

		label(body, pl.description, "Body", MRP.Color.TextSoft, true)

		if prise then
			label(body, ("Prise en charge par %s."):format(pl.agent or "?"), "Caption", MRP.Color.TextMuted)
		end

		if pl.enVille then
			label(body, "La personne visée est en ville.", "Caption", MRP.Color.Info)
		end

		local row = actions(body)

		button(row, "Classer", "close", "ghost", function()
			MRP.Prompt("Classer la plainte", "Pourquoi ?", function(note) traiter(pl.id, P.OpPlainte.Classer, note, frame) end)
		end)

		local avis = button(row, "Avis de recherche", "warning", "outline", function() traiter(pl.id, P.OpPlainte.Avis, nil, frame) end)
		avis:SetEnabled(pl.enVille == true)

		if not prise then
			button(row, "Prendre en charge", "check", "secondary", function() traiter(pl.id, P.OpPlainte.Prendre, nil, frame) end)
		end
	end
end

 
 
 

local fichierPage

 
local function fichierResultats(page, q, rows)
	if IsValid(page.Resultats) then page.Resultats:Remove() end

	local res, body

	if not q then
		res, body = card(page, "search", "Résultats", "Aucune recherche pour l'instant")
		placeholder(body, "search", "Rien de cherché", "Tapez un nom ou un prénom, puis Chercher")
	elseif #rows == 0 then
		res, body = card(page, "search", "Résultats", ("Pour « %s »"):format(q), "Aucun", "neutral")
		placeholder(body, "search", "Rien au fichier", ("Aucune trace pour « %s »"):format(q))
	else
		res, body = card(page, "search", "Résultats", ("Pour « %s »"):format(q), tostring(#rows), "brand")

		for _, c in ipairs(rows) do casierLigne(body, c, c.nom) end
	end

	page.Resultats = res
end

local function pageFichier(page)
	fichierPage = page

	local _, body = card(page, "search", "Fichier", "Peines, contraventions et plaintes, par nom")

	local row = body:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	local q = row:Add("MRPTextEntry")
	q:SetWide(S(360))
	q:SetPlaceholder("Nom ou prénom")
	q:SetIcon("search")

	local function chercher()
		net.Start("mrp_police.Fichier")
			MRP.Net.WriteString(q:GetValue() or "", 40)
		net.SendToServer()
	end

	q.OnEnter = chercher
	button(row, "Chercher", "search", "primary", chercher)

	fichierResultats(page)
end

 
 
function P.FichierRecu(q, rows)
	if not IsValid(fichierPage) then return end

	fichierResultats(fichierPage, q, rows or {})

	fichierPage:InvalidateLayout(true)
end

 
 
 

net.Receive("mrp_police.Accueil", function()
	local d = MRP.Net.ReadTable(65000)

	if not istable(d) then return end

	 
	if d.poste and d.posteEnt and P.PosteRecu then return P.PosteRecu(d) end

	if IsValid(P.AccueilFrame) then P.AccueilFrame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Commissariat")
	f:SetSubtitle(d.poste and "Poste de police" or (d.cellules and (d.suspect and "Présentation au greffe" or "Cellules") or "Accueil"))
	f:SetResponsiveSize(0.42, 0.78, 560, 560, 820, 960)
	f:Open()

	P.AccueilFrame = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.XS)

	local tabs = add(body, "MRPTabs")
	tabs:Dock(TOP)

	if d.suspect then tabs:AddTab("greffe", "Greffe", "shield") end

	if d.agent and not d.cellules then
		tabs:AddTab("plaintes", ("Plaintes (%d)"):format(#(d.plaintes or {})), "message")
		tabs:AddTab("fichier", "Fichier", "search")
	end

	tabs:AddTab("detenus", "Détenus", "lock")

	if not d.poste and not d.cellules then tabs:AddTab("plainte", "Porter plainte", "edit") end

	 
	hook.Run("MRP_Police.PosteOnglets", tabs, d)

	local page = add(body, "MRPColumn")
	page:Dock(TOP)
	page:DockMargin(0, S(MRP.Space.MD), 0, 0)

	function tabs:OnTabChanged(id)
		page:Clear()

		fichierPage = nil

		if id == "greffe" and d.suspect then
			pageGreffe(page, d.suspect, f)
		elseif id == "plaintes" then
			pagePlaintes(page, d, f)
		elseif id == "fichier" then
			pageFichier(page)
		elseif id == "plainte" then
			pagePlainte(page, d, f)
		elseif hook.Run("MRP_Police.PostePage", id, page, d, f) then
			 
		else
			pageDetenus(page, d, f)
		end

		page:InvalidateLayout(true)
	end

	tabs:OnTabChanged(tabs:GetActiveTab())
end)

 
 
 

net.Receive("mrp_police.OffreCaution", function()
	local montant = net.ReadUInt(32)

	MRP.Confirm("Caution",
		("Vous pouvez sortir tout de suite en payant une caution de %s. Sinon, un proche peut la payer à l'accueil du commissariat."):format(MRP.Money(montant)),
		function()
			net.Start("mrp_police.PayerMaCaution")
			net.SendToServer()
		end, { confirmLabel = "Payer", cancelLabel = "Purger ma peine" })
end)

