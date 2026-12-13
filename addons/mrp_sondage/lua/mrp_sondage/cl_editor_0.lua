-- oink.industries
-- lua source: addons/mrp_sondage/lua/mrp_sondage/cl_editor.lua














local S = MRP_Sondage
local NET = S.NET

S.Staff = S.Staff or {}

local ST = S.Staff
ST.liste = ST.liste or {}
ST.stats = ST.stats or {}

 
 
 

local function trouve(id)
	for _, sd in ipairs(ST.liste) do
		if sd.id == id then return sd end
	end
end

 
local function etatDe(sd)
	if not sd.actif then return "Coupé", MRP.Color.TextMuted, "neutral" end

	local now = os.time()

	if (sd.debut or 0) > 0 and now < sd.debut then return "Programmé", MRP.Color.Info, "info" end
	if (sd.fin or 0) > 0 and now > sd.fin then return "Terminé", MRP.Color.Warning, "warning" end

	return "En cours", MRP.Color.Success, "success"
end

 
 
 
local function lireDate(txt, finDeJour)
	txt = string.Trim(txt or "")
	if txt == "" then return 0 end

	local d, m, y, h, mi = string.match(txt, "^(%d+)/(%d+)/(%d+)%s+(%d+)[h:](%d+)$")

	if not d then
		d, m, y = string.match(txt, "^(%d+)/(%d+)/(%d+)$")
		if not d then return nil end
	end

	d, m, y = tonumber(d), tonumber(m), tonumber(y)
	if d < 1 or d > 31 or m < 1 or m > 12 or y < 2024 or y > 2100 then return nil end

	local heure, minute, seconde = 0, 0, 0

	if h then
		heure, minute = tonumber(h), tonumber(mi)
		if heure > 23 or minute > 59 then return nil end
	elseif finDeJour then
		heure, minute, seconde = 23, 59, 59
	end

	local t = os.time({ year = y, month = m, day = d, hour = heure, min = minute, sec = seconde })

	 
	if tonumber(os.date("%d", t)) ~= d then return nil end

	return t
end

local function ecrireDate(t, finDeJour)
	t = tonumber(t) or 0
	if t <= 0 then return "" end

	local hm = os.date("%H:%M", t)

	if hm == "00:00" or (finDeJour and hm == "23:59") then return os.date("%d/%m/%Y", t) end

	return os.date("%d/%m/%Y %H:%M", t)
end

 
local function brouillon(sd)
	local b = sd and table.Copy(sd) or {
		id = 0, titre = "", commentaire = false, argent = 0, badge = "",
		debut = 0, fin = 0, actif = false, reponses = 0, version = 1,
		questions = { { q = "", r = { "", "" } } },
	}

	b._argent = (tonumber(b.argent) or 0) > 0 and tostring(b.argent) or ""
	b._debut = ecrireDate(b.debut, false)
	b._fin = ecrireDate(b.fin, true)

	return b
end

 
local function charge(b)
	local debut = lireDate(b._debut, false)
	if not debut then return nil, "Date de début illisible : JJ/MM/AAAA, ou JJ/MM/AAAA HH:MM." end

	local fin = lireDate(b._fin, true)
	if not fin then return nil, "Date de fin illisible : JJ/MM/AAAA, ou JJ/MM/AAAA HH:MM." end

	local argentTxt = string.gsub(string.Trim(b._argent or ""), "[%s%.$]", "")
	local argent = argentTxt == "" and 0 or tonumber(argentTxt)
	if not argent or argent < 0 then return nil, "Récompense : un nombre de dollars, ou vide." end

	local questions, raison = S.NettoyerQuestions(b.questions)
	if not questions then return nil, raison end

	return {
		titre = b.titre, questions = questions, commentaire = b.commentaire == true,
		argent = math.floor(argent), badge = b.badge or "", debut = debut, fin = fin, actif = b.actif == true,
	}
end

local function demanderStats(id)
	net.Start(NET.Stats)
		net.WriteUInt(id, 32)
	net.SendToServer()
end

local function geste(op, id)
	net.Start(NET.Geste)
		net.WriteUInt(op, 4)
		net.WriteUInt(id, 32)
	net.SendToServer()
end

 
 
 

local function titreSection(list, texte)
	local t = list:Add("MRPSectionTitle")
	t:SetText(texte)
	t:SetTall(MRP.S(24))

	return t
end

local function champ(parent, valeur, placeholder, editable, onChange)
	local e = vgui.Create("MRPTextEntry", parent)
	e:SetPlaceholder(placeholder or "")
	e:SetValue(valeur or "")
	e:SetEnabled(editable)
	e.OnChange = function(s) onChange(s:GetValue()) end

	return e
end

 
local function deuxChamps(list)
	local holder = list:Add("Panel")
	holder.Paint = function() end

	local a = vgui.Create("MRPTextEntry", holder)
	local b = vgui.Create("MRPTextEntry", holder)

	holder:SetTall(a:GetTall())
	holder.PerformLayout = function(_, w, h)
		local gap = MRP.S(MRP.Space.SM)
		local half = math.floor((w - gap) / 2)

		a:SetPos(0, 0)
		a:SetSize(half, h)
		b:SetPos(half + gap, 0)
		b:SetSize(w - half - gap, h)
	end

	return a, b
end

 
local function ligneAvecRetrait(list, retrait, onRetirer, indent)
	local row = list:Add("Panel")
	row.Paint = function() end

	local size = MRP.S(38)

	if retrait then
		local x = vgui.Create("MRPIconButton", row)
		x:Dock(RIGHT)
		x:SetWide(size)
		x:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		x:SetIcon("trash")
		x:MRPTooltip("Retirer")
		x.DoClick = onRetirer
	end

	local holder = vgui.Create("Panel", row)
	holder:Dock(FILL)
	holder:DockMargin(indent or 0, 0, 0, 0)
	holder.Paint = function() end

	return row, holder
end

 
local function boutonLigne(list, label, icon, variant, onClick)
	local row = list:Add("MRPRow")
	row:SetTall(MRP.S(42))

	local b = row:Add("MRPButton")
	b:SetVariant(variant or "ghost")
	b:SetButtonSize("sm")
	b:SetIcon(icon)
	b:SetLabel(label)
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

 
local function barre(list, texte, n, total)
	local p = list:Add("Panel")
	p:SetTall(MRP.S(50))
	p.m_t = 0

	local frac = total > 0 and n / total or 0
	local part = ("%d (%d %%)"):format(n, math.Round(frac * 100))

	p.Paint = function(s, w, h)
		s.m_t = MRP.Approach(s.m_t, 1, MRP.Speed.Fast)

		local droite = MRP.TextWidth(part, MRP.Font.BodyStrong)

		MRP.Draw.Text(MRP.Truncate(texte, MRP.Font.Body, w - droite - MRP.S(MRP.Space.MD)), MRP.Font.Body, 0, 0, MRP.Color.Text)
		MRP.Draw.Text(part, MRP.Font.BodyStrong, w, 0, MRP.Color.TextSoft, TEXT_ALIGN_RIGHT)

		local bh = MRP.S(10)
		local y = h - bh - MRP.S(2)

		MRP.Draw.RoundedBox(0, y, w, bh, bh / 2, MRP.Color.ControlBg)

		if frac > 0 then
			MRP.Draw.RoundedBox(0, y, math.max(bh, w * frac * s.m_t), bh, bh / 2, MRP.Color.Accent)
		end
	end

	return p
end

 
 
 

function S.OuvrirEditeur()
	if IsValid(S.Editeur) then S.Editeur:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Sondages")
	f:SetSubtitle("Questions posées aux joueurs à leur arrivée")
	f:SetShowLogo(true)
	f:SetResponsiveSize(0.72, 0.84, 900, 600, 1500, 1000)
	f:Open()

	S.Editeur = f

	local selection = nil    
	local draft = nil
	local page = "contenu"

	 
	local left = vgui.Create("MRPPanel", f.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(290))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local nouveau = vgui.Create("MRPButton", left)
	nouveau:Dock(TOP)
	nouveau:SetVariant("secondary")
	nouveau:SetButtonSize("sm")
	nouveau:SetIcon("plus")
	nouveau:SetLabel("Nouveau sondage")
	nouveau:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	nouveau:SetVisible(false)

	local liste = vgui.Create("MRPScrollPanel", left)
	liste:Dock(FILL)
	liste:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", f.Body)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local vide = vgui.Create("MRPEmptyState", right)
	vide:Dock(FILL)
	vide:SetIcon("message")
	vide:SetTitle("Choisissez un sondage")
	vide:SetDescription("Ou créez-en un : quelques questions, une récompense, et il s'ouvre aux joueurs à leur arrivée.")

	local zone = vgui.Create("Panel", right)
	zone:Dock(FILL)
	zone:SetVisible(false)
	zone.Paint = function() end

	 
	local onglets = vgui.Create("MRPRow", zone)
	onglets:Dock(TOP)
	onglets:SetTall(MRP.S(44))
	onglets:SetGap(MRP.Space.XS)
	onglets:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local ongletContenu = onglets:Add("MRPButton")
	ongletContenu:SetButtonSize("sm")
	ongletContenu:SetIcon("edit")
	ongletContenu:SetLabel("Contenu")
	ongletContenu:SizeToLabel()

	local ongletResultats = onglets:Add("MRPButton")
	ongletResultats:SetButtonSize("sm")
	ongletResultats:SetIcon("gauge")
	ongletResultats:SetLabel("Résultats")
	ongletResultats:SizeToLabel()

	local pastille = onglets:Add("MRPBadge")

	 
	local contenu = vgui.Create("Panel", zone)
	contenu:Dock(FILL)
	contenu.Paint = function() end

	local piedContenu = vgui.Create("Panel", contenu)
	piedContenu:Dock(BOTTOM)
	piedContenu:SetTall(MRP.S(54))
	piedContenu:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	piedContenu.Paint = function() end

	local retirer = vgui.Create("MRPButton", piedContenu)
	retirer:Dock(LEFT)
	retirer:SetVariant("danger")
	retirer:SetIcon("trash")
	retirer:SetLabel("Retirer")
	retirer:SizeToLabel()

	local enregistrer = vgui.Create("MRPButton", piedContenu)
	enregistrer:Dock(RIGHT)
	enregistrer:SetIcon("check")
	enregistrer:SetLabel("Enregistrer")
	enregistrer:SizeToLabel()

	local apercu = vgui.Create("MRPButton", piedContenu)
	apercu:Dock(RIGHT)
	apercu:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
	apercu:SetVariant("secondary")
	apercu:SetIcon("eye")
	apercu:SetLabel("Aperçu")
	apercu:SizeToLabel()

	local form = vgui.Create("MRPScrollPanel", contenu)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.Space.XS)

	 
	local resultats = vgui.Create("Panel", zone)
	resultats:Dock(FILL)
	resultats:SetVisible(false)
	resultats.Paint = function() end

	local piedResultats = vgui.Create("Panel", resultats)
	piedResultats:Dock(BOTTOM)
	piedResultats:SetTall(MRP.S(54))
	piedResultats:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	piedResultats.Paint = function() end

	local remise = vgui.Create("MRPButton", piedResultats)
	remise:Dock(LEFT)
	remise:SetVariant("danger")
	remise:SetIcon("refresh")
	remise:SetLabel("Remettre à zéro")
	remise:SizeToLabel()

	local actualiser = vgui.Create("MRPButton", piedResultats)
	actualiser:Dock(RIGHT)
	actualiser:SetVariant("secondary")
	actualiser:SetIcon("refresh")
	actualiser:SetLabel("Actualiser")
	actualiser:SizeToLabel()

	local res = vgui.Create("MRPScrollPanel", resultats)
	res:Dock(FILL)
	res:SetItemSpacing(MRP.Space.XS)

	local rafraichirListe, choisir, construireContenu, construireResultats, montrerPage

	 
	function rafraichirListe()
		liste:Clear()
		nouveau:SetVisible(ST.gerer == true)

		if #ST.liste == 0 and selection ~= 0 then
			local none = liste:Add("MRPListItem")
			none:SetLabel("Aucun sondage pour l'instant")
			none:SetMuted(true)
		end

		if selection == 0 and draft then
			local row = liste:Add("MRPListItem")
			row:SetLabel(draft.titre ~= "" and draft.titre or "Nouveau sondage")
			row:SetSub("Pas encore enregistré")
			row:SetSelected(true)
		end

		for _, sd in ipairs(ST.liste) do
			local etat, couleur = etatDe(sd)

			local row = liste:Add("MRPListItem")
			row:SetLabel(sd.titre)
			row:SetSub(etat)
			row:SetMeta(("%d rép."):format(sd.reponses or 0))
			row:SetMetaColor(couleur)
			row:SetMuted(not sd.actif)
			row:SetSelected(sd.id == selection)
			row.DoClick = function() choisir(sd.id) end
		end
	end

	 
	function choisir(id)
		selection = id
		draft = (id == 0) and brouillon(nil) or brouillon(trouve(id))

		if id ~= 0 and not trouve(id) then
			selection, draft = nil, nil
		end

		vide:SetVisible(draft == nil)
		zone:SetVisible(draft ~= nil)

		if not draft then return rafraichirListe() end

		if id == 0 or not ST.resultats then page = "contenu" end

		rafraichirListe()
		montrerPage(page)
	end

	function montrerPage(p)
		page = p

		local avecResultats = ST.resultats == true and draft and draft.id ~= 0

		ongletResultats:SetVisible(avecResultats and true or false)
		if not avecResultats then page = "contenu" end

		ongletContenu:SetVariant(page == "contenu" and "outline" or "ghost")
		ongletResultats:SetVariant(page == "resultats" and "outline" or "ghost")

		local etat, _, look = etatDe(draft)
		pastille:SetVariant(draft.id == 0 and "neutral" or look)
		pastille:SetLabel(draft.id == 0 and "Brouillon" or etat)
		onglets:InvalidateLayout()

		contenu:SetVisible(page == "contenu")
		resultats:SetVisible(page == "resultats")

		if page == "contenu" then construireContenu() else construireResultats() end
	end

	ongletContenu.DoClick = function() montrerPage("contenu") end
	ongletResultats.DoClick = function() montrerPage("resultats") end

	nouveau.DoClick = function() choisir(0) end
	vide:SetAction("Nouveau sondage", function()
		if ST.gerer then choisir(0) else MRP.Notify("Créer un sondage demande l'accès « gérer les sondages ».", "warning") end
	end, "plus")

	 
	function construireContenu()
		local scroll = form.VBar and form.VBar:GetScroll() or 0
		form:Clear()

		local b = draft
		local editable = ST.gerer == true
		local verrou = b.id ~= 0 and (b.reponses or 0) > 0
		local questionsLibres = editable and not verrou

		retirer:SetVisible(editable)
		enregistrer:SetVisible(editable)

		 
		titreSection(form, "Titre")
		local titre = champ(form, b.titre, "Ce que le joueur lit en haut de la fenêtre", editable, function(v) b.titre = v end)
		form:Add(titre)
		titre:SetMaximumCharCount(S.Max.Titre * 2)

		local actif = form:Add("MRPToggle")
		actif:SetLabel("Sondage actif")
		actif:SetDescription("Proposé aux joueurs à leur arrivée, entre ses dates s'il en a.")
		actif:SetChecked(b.actif, true)
		actif:SetMouseInputEnabled(editable)
		actif.OnChange = function(_, v) b.actif = v end

		 
		titreSection(form, "Récompense")
		local argent, badge = deuxChamps(form)

		argent:SetPlaceholder("Dollars (vide : aucun)")
		argent:SetIcon("money")
		argent:SetValue(b._argent)
		argent:SetEnabled(editable)
		argent.OnChange = function(s) b._argent = s:GetValue() end

		badge:SetPlaceholder("Texte du badge (vide : aucun)")
		badge:SetIcon("star")
		badge:SetValue(b.badge or "")
		badge:SetEnabled(editable)
		badge:SetMaximumCharCount(S.Max.Badge * 2)
		badge.OnChange = function(s) b.badge = s:GetValue() end

		MRP.UI.Note(form,
			("Une seule fois par compte Steam, au personnage joué. Plafond : %s. Le badge se voit au tableau des scores.")
				:format(MRP.Money(ST.argentMax or 0)))

		 
		titreSection(form, "Dates (facultatives)")
		local debut, fin = deuxChamps(form)

		debut:SetPlaceholder("Début : JJ/MM/AAAA")
		debut:SetIcon("calendar")
		debut:SetValue(b._debut)
		debut:SetEnabled(editable)
		debut.OnChange = function(s) b._debut = s:GetValue() end

		fin:SetPlaceholder("Fin : JJ/MM/AAAA")
		fin:SetIcon("calendar")
		fin:SetValue(b._fin)
		fin:SetEnabled(editable)
		fin.OnChange = function(s) b._fin = s:GetValue() end

		MRP.UI.Note(form, "Vide : dès l'activation, et sans fin. Une heure se précise ainsi : 05/12/2026 18:00.")

		 
		titreSection(form, "Questions")

		if verrou then
			MRP.UI.Note(form, ("%d réponse%s déjà : les questions sont figées. Remettre les résultats à zéro les libère.")
				:format(b.reponses, b.reponses > 1 and "s" or ""), "Small", MRP.Color.Warning)
		end

		for i, q in ipairs(b.questions) do
			local _, holder = ligneAvecRetrait(form, questionsLibres and #b.questions > 1, function()
				table.remove(b.questions, i)
				construireContenu()
			end)

			local e = champ(holder, q.q, ("Question %d"):format(i), questionsLibres, function(v) q.q = v end)
			e:Dock(FILL)
			e:SetIcon("message")
			e:SetMaximumCharCount(S.Max.Question * 2)
			holder:GetParent():SetTall(e:GetTall())

			for j = 1, #q.r do
				local _, h = ligneAvecRetrait(form, questionsLibres and #q.r > S.Max.MinReponses, function()
					table.remove(q.r, j)
					construireContenu()
				end, MRP.S(MRP.Space.XL))

				local r = champ(h, q.r[j], ("Réponse %d"):format(j), questionsLibres, function(v) q.r[j] = v end)
				r:Dock(FILL)
				r:SetMaximumCharCount(S.Max.Reponse * 2)
				h:GetParent():SetTall(r:GetTall())
			end

			if questionsLibres and #q.r < S.Max.Reponses then
				local add = boutonLigne(form, "Ajouter une réponse", "plus", "ghost", function()
					q.r[#q.r + 1] = ""
					construireContenu()
				end)
				add:GetParent():DockMargin(MRP.S(MRP.Space.XL), 0, 0, MRP.S(MRP.Space.SM))
			end
		end

		if questionsLibres and #b.questions < S.Max.Questions then
			boutonLigne(form, "Ajouter une question", "plus", "secondary", function()
				b.questions[#b.questions + 1] = { q = "", r = { "", "" } }
				construireContenu()
			end)
		end

		 
		local com = form:Add("MRPToggle")
		com:SetLabel("Commentaire libre à la fin")
		com:SetDescription(("Un dernier écran facultatif, %d caractères au plus."):format(S.Max.Commentaire))
		com:SetChecked(b.commentaire, true)
		com:SetMouseInputEnabled(editable)
		com.OnChange = function(_, v) b.commentaire = v end

		 
		timer.Simple(0, function()
			if IsValid(form) and form.VBar then form.VBar:SetScroll(scroll) end
		end)
	end

	enregistrer.DoClick = function()
		if not draft then return end

		local data, raison = charge(draft)
		if not data then return MRP.Notify(raison, "warning") end

		net.Start(NET.Enregistrer)
			net.WriteUInt(draft.id, 32)
			local ok = MRP.Net.WriteTable(data)
		if not ok then return MRP.Notify("Sondage trop long.", "warning") end
		net.SendToServer()
	end

	apercu.DoClick = function()
		if not draft then return end

		local questions, raison = S.NettoyerQuestions(draft.questions)
		if not questions then return MRP.Notify(raison, "warning") end

		local argentTxt = string.gsub(string.Trim(draft._argent or ""), "[%s%.$]", "")

		S.Ouvrir({
			id = draft.id, version = draft.version, titre = MRP.CleanLine(draft.titre, S.Max.Titre),
			questions = questions, commentaire = draft.commentaire,
			argent = math.max(0, math.floor(tonumber(argentTxt) or 0)),
			badge = MRP.CleanLine(draft.badge or "", S.Max.Badge),
		}, true)
	end

	retirer.DoClick = function()
		if not draft then return end

		if draft.id == 0 then
			selection, draft = nil, nil
			vide:SetVisible(true)
			zone:SetVisible(false)
			return rafraichirListe()
		end

		local id = draft.id

		MRP.Confirm("Retirer le sondage",
			"Il ne sera plus proposé, ses résultats sont effacés et ses badges disparaissent du tableau des scores. "
			.. "Ceux qui ont déjà répondu restent payés une seule fois.", function()
				geste(S.Op.RETIRER, id)
			end, { confirmLabel = "Retirer", variant = "danger" })
	end

	 
	function construireResultats()
		res:Clear()

		local sd = draft and trouve(draft.id)
		if not sd then return end

		remise:SetVisible(ST.gerer == true)

		local st = ST.stats[sd.id]

		if not st or st.version ~= sd.version then
			demanderStats(sd.id)
			MRP.UI.Placeholder(res, "clock", "Chargement des résultats…", "Un instant.")
			return
		end

		local total = res:Add("MRPLabel")
		total:SetRole("H3")
		total:SetText(("%d réponse%s"):format(st.total, st.total > 1 and "s" or ""))
		total:SizeToContentsY()

		if st.total == 0 then
			MRP.UI.Placeholder(res, "message", "Aucune réponse pour l'instant",
				"Les barres apparaissent avec les premières réponses des joueurs.")
			return
		end

		for i, q in ipairs(sd.questions) do
			titreSection(res, ("Question %d"):format(i))

			MRP.UI.Note(res, q.q, "BodyStrong", MRP.Color.Text)

			local counts = istable(st.compte) and st.compte[i] or {}

			for j, r in ipairs(q.r) do
				barre(res, r, tonumber(counts[j]) or 0, st.total)
			end
		end

		local coms = istable(st.commentaires) and st.commentaires or {}

		if sd.commentaire or #coms > 0 then
			titreSection(res, ("Commentaires (%d)"):format(#coms))

			if #coms == 0 then
				MRP.UI.Placeholder(res, "message", "Aucun commentaire", "Les joueurs n'ont rien ajouté pour l'instant.")
			end

			for _, c in ipairs(coms) do
				MRP.UI.Note(res, ("%s, le %s"):format(tostring(c.nom or "?"),
					os.date("%d/%m/%Y à %H:%M", tonumber(c.quand) or 0)), "Caption")

				local texte = MRP.UI.Note(res, tostring(c.texte or ""), "Body", MRP.Color.Text)
				texte:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
			end
		end
	end

	actualiser.DoClick = function()
		if draft and draft.id ~= 0 then
			ST.stats[draft.id] = nil
			construireResultats()
		end
	end

	remise.DoClick = function()
		if not draft or draft.id == 0 then return end

		local id = draft.id

		MRP.Confirm("Remettre à zéro",
			"Les réponses et les commentaires de ce sondage sont effacés, et ses questions redeviennent modifiables. "
			.. "Ceux qui ont déjà répondu ne le reverront pas et ne seront pas payés une seconde fois.", function()
				ST.stats[id] = nil
				geste(S.Op.REMISE, id)
			end, { confirmLabel = "Remettre à zéro", variant = "danger" })
	end

	 
	function f:SurListe(choisi)
		if choisi and (selection == choisi or selection == 0) then
			return choisir(choisi)
		end

		if selection and selection ~= 0 and not trouve(selection) then
			selection, draft = nil, nil
			vide:SetVisible(true)
			zone:SetVisible(false)
		end

		rafraichirListe()
	end

	function f:SurStats(id)
		if draft and draft.id == id and page == "resultats" then construireResultats() end
	end

	rafraichirListe()

	net.Start(NET.Liste)
	net.SendToServer()

	return f
end

 
 
 

net.Receive(NET.Liste, function()
	local data = MRP.Net.ReadTable(48000)
	if not istable(data) then return end

	ST.liste = istable(data.liste) and data.liste or {}
	ST.gerer = data.gerer == true
	ST.resultats = data.resultats == true
	ST.argentMax = tonumber(data.argentMax) or 0

	if IsValid(S.Editeur) then S.Editeur:SurListe(tonumber(data.choisi)) end
end)

net.Receive(NET.Stats, function()
	local data = MRP.Net.ReadTable(48000)
	if not istable(data) or not tonumber(data.id) then return end

	ST.stats[data.id] = data

	if IsValid(S.Editeur) then S.Editeur:SurStats(data.id) end
end)

 
concommand.Add("mrp_sondages", function() S.OuvrirEditeur() end)

