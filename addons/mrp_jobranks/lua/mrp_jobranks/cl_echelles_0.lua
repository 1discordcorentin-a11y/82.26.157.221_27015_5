-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_jobranks/cl_echelles.lua












local J = MRP_JobRanks

local function envoyer(op, data)
	net.Start("mrp_jobranks.Echelles")
		MRP.Net.WriteString(op, 24)
		if not MRP.Net.WriteTable(data) then
			net.Abort()
			return MRP.Notify("Trop volumineux pour être envoyé.", "danger")
		end
	net.SendToServer()
end

local function heures(s)
	s = tonumber(s) or 0
	if s <= 0 then return "dès l'embauche" end
	return MRP.FormatDuration(s)
end

local function nomsMetiers(id)
	local noms = {}
	local parCommande = {}

	for _, job in pairs(RPExtraTeams or {}) do
		if isstring(job.command) then parCommande[string.lower(job.command)] = job.name end
	end

	for _, cmd in ipairs(J.MetiersDe(id)) do noms[#noms + 1] = parCommande[cmd] or (cmd .. " (introuvable)") end

	return noms
end

 
 
local function plafonds(e)
	local out = { { "Sans limite", 0 } }
	local vues = { [e.id] = true }

	for _, r in ipairs(e.rangs) do out[#out + 1] = { r.nom, r.uid } end

	for cmd in string.gmatch(e.commande or "", "[^,%s]+") do
		local autre = J.EchelleDuMetier(cmd)

		if autre and not vues[autre.id] then
			vues[autre.id] = true
			for _, r in ipairs(autre.rangs) do out[#out + 1] = { autre.nom .. " - " .. r.nom, r.uid } end
		end
	end

	return out
end

local function combo(parent, choix, actuel)
	local c = parent:Add("MRPComboBox")
	c:SetTall(MRP.S(46))
	for _, ch in ipairs(choix) do c:AddChoice(ch[1], ch[2], ch[2] == actuel) end
	return c
end

local function valeurCombo(c)
	local _, data = c:GetSelected()
	return tonumber(data) or 0
end

 
 
 

function J.OuvrirGrade(e, r, pos)
	local neuf = r == nil
	r = r or {}

	local f = vgui.Create("MRPFrame")
	f:SetTitle(neuf and "Nouveau grade" or r.nom)
	f:SetSubtitle(e.nom .. (neuf and (" - position " .. pos) or (" - grade " .. pos .. " sur " .. #e.rangs)))
	f:SetResponsiveSize(0.36, 0.84, 520, 560, 700, 1000)
	f:Open()

	local liste = vgui.Create("MRPScrollPanel", f.Body)
	liste:Dock(FILL)
	liste:SetItemSpacing(MRP.S(MRP.Space.XS))

	local pied = vgui.Create("MRPRow", f.Body)
	pied:Dock(BOTTOM)
	pied:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	pied:SetAlign("right")
	pied:SetGap(MRP.Space.SM)

	local function titre(t)
		local l = liste:Add("MRPSectionTitle")
		l:SetText(t)
		l:SetTall(MRP.S(22))
	end

	local function aide(t)
		local l = liste:Add("MRPLabel")
		l:SetRole("Small")
		l:SetColor(MRP.Color.TextMuted)
		l:SetWrap(true)
		l:SetAutoHeight(true)
		l:SetText(t)
	end

	local function champ(t, valeur, indice)
		if t then titre(t) end
		local x = liste:Add("MRPTextEntry")
		x:SetPlaceholder(indice or "")
		x:SetValue(valeur ~= nil and tostring(valeur) or "")
		return x
	end

	local function bascule(t, desc, etat)
		local x = liste:Add("MRPToggle")
		x:SetLabel(t)
		x:SetDescription(desc)
		x:SetChecked(etat == true, true)
		return x
	end

	 
	local tempsDefaut = r.temps
	if neuf then
		local dessous, dessus = e.rangs[pos - 1], e.rangs[pos]
		local a = dessous and dessous.temps or 0
		local b = dessus and dessus.temps or (a + 3600 * 2)
		tempsDefaut = pos == 1 and 0 or math.floor((a + b) / 2)
	end

	local nom = champ("Nom du grade", r.nom, "Sergeant I")
	local abrev = champ("Abréviation", r.abrev, "Sgt")
	aide("Posée devant le nom du joueur (« Sgt.Julian Newman ») si l'échelle l'affiche. Vide : rien.")

	local temps = champ("Temps de service pour l'atteindre (heures)", math.Round((tempsDefaut or 0) / 3600, 2), "6.5")
	aide(pos == 1 and "Le grade d'entrée s'obtient dès l'embauche." or
		"Les seuils montent du bas vers le haut : un seuil plus bas que celui du dessous est relevé d'une seconde.")

	local decision = bascule("Sur décision seulement", "Le temps de service ne suffit pas : il faut une promotion (F6, /promouvoir).", r.decision)

	titre("Armure et vie")
	local armure = champ(nil, r.armure or 0, "0")
	aide("Armure du grade : remise à la prise de service pour les métiers de l'armurerie, au spawn pour les autres. 0 à 255.")
	local vie = champ(nil, r.vie or 0, "0")
	aide("Points de vie ajoutés au maximum du métier. 0 : aucun.")

	titre("Commandement")
	local prom = bascule("Peut promouvoir", "Dans les métiers que commande son échelle, jamais au-dessus de son propre grade.", r.prom)
	local promMax = combo(liste, plafonds(e), r.promMax or 0)
	aide("Jusqu'à quel grade il peut promouvoir.")
	local retro = bascule("Peut rétrograder", "Seulement quelqu'un de strictement inférieur à lui.", r.retro)
	local retroMin = combo(liste, plafonds(e), r.retroMin or 0)
	aide("Jusqu'à quel grade il peut faire descendre.")

	titre("Dans les autres addons")
	local choixHerite = { { "Aucun (le grade lui-même)", 0 } }
	for _, x in ipairs(e.rangs) do
		if x.uid ~= r.uid then choixHerite[#choixHerite + 1] = { x.nom, x.uid } end
	end
	local defautHerite = r.herite or 0
	if neuf then defautHerite = (e.rangs[pos - 1] or e.rangs[pos] or {}).uid or 0 end
	local herite = combo(liste, choixHerite, defautHerite)
	aide("Tenue, insignes, montages d'armes : ce que donne ce grade-là est repris tant que l'addon ne connaît pas ce grade. " ..
		"Les seuils (armurerie, bodycam…) se règlent ensuite dans l'onglet de chaque addon.")

	titre("Équipement du grade")
	local armes = champ(nil, table.concat(r.armes or {}, ", "), "weapon_stunstick, …")
	aide("Armes données au spawn à partir de ce grade (classes séparées par des virgules). Elles ne se lâchent pas.")
	local achats = champ(nil, table.concat(r.achats or {}, ", "), "classe d'entité ou d'arme du F4")
	aide("Achats du F4 réservés à partir de ce grade.")
	local modeles = champ(nil, table.concat(r.modeles or {}, ", "), "models/…/x.mdl")
	aide("Modèles imposés à ce grade (un au hasard). Vide : la tenue du métier (mrp_tenues).")

	local annuler = pied:Add("MRPButton")
	annuler:SetVariant("ghost")
	annuler:SetLabel("Annuler")
	annuler:SizeToLabel()
	annuler.DoClick = function() f:Close() end

	local ok = pied:Add("MRPButton")
	ok:SetLabel(neuf and "Ajouter le grade" or "Enregistrer")
	ok:SetIcon("check")
	ok:SizeToLabel()
	pied:SizeToChildren()

	ok.DoClick = function()
		local h = tonumber((string.gsub(temps:GetValue() or "", ",", "."))) or 0

		envoyer("rang", {
			id = e.id, uid = r.uid or 0, pos = pos,
			nom = nom:GetValue(), abrev = abrev:GetValue(),
			temps = math.floor(math.max(0, h) * 3600),
			decision = decision:GetChecked(),
			armure = tonumber(armure:GetValue()) or 0, vie = tonumber(vie:GetValue()) or 0,
			prom = prom:GetChecked(), promMax = valeurCombo(promMax),
			retro = retro:GetChecked(), retroMin = valeurCombo(retroMin),
			herite = valeurCombo(herite),
			armes = armes:GetValue(), achats = achats:GetValue(), modeles = modeles:GetValue(),
		})

		f:Close()
	end

	return f
end

 
 
 

local function ligneGrade(parent, e, r, pos, rafraichir)
	local p = parent:Add("MRPPanel")
	p:SetVariant("surface")
	p:SetTall(MRP.S(64))
	p:SetPaddingEx(MRP.Space.SM, MRP.Space.XS, MRP.Space.SM, MRP.Space.XS)

	local boutons = vgui.Create("MRPRow", p)
	boutons:Dock(RIGHT)
	boutons:SetGap(MRP.Space.XXS)

	local function bouton(icone, aideTxt, variant, fn)
		local b = boutons:Add("MRPIconButton")
		b:SetIcon(icone)
		if variant then b:SetVariant(variant) end
		b:MRPTooltip(aideTxt)
		b.DoClick = fn
		return b
	end

	bouton("plus", "Ajouter un grade juste au-dessus", "ghost", function() J.OuvrirGrade(e, nil, pos + 1) end)
	bouton("arrowup", "Monter d'un cran", "ghost", function() envoyer("rang_deplacer", { id = e.id, uid = r.uid, sens = 1 }) end):SetEnabled(pos < #e.rangs)
	bouton("arrowdown", "Descendre d'un cran", "ghost", function() envoyer("rang_deplacer", { id = e.id, uid = r.uid, sens = -1 }) end):SetEnabled(pos > 1)
	bouton("edit", "Modifier", "ghost", function() J.OuvrirGrade(e, r, pos) end)
	bouton("trash", "Retirer ce grade", "danger", function()
		local dessous = e.rangs[pos - 1] or e.rangs[pos + 1]
		MRP.Confirm("Retirer « " .. r.nom .. " » ?",
			"Ceux qui le portent descendent d'un cran" .. (dessous and (" : " .. dessous.nom) or "") ..
			". Leur temps de service est conservé.",
			function() envoyer("rang_suppr", { id = e.id, uid = r.uid }) end,
			{ variant = "danger", confirmLabel = "Retirer" })
	end):SetEnabled(#e.rangs > 1)

	 
	 
	boutons:SizeToChildren()
	local large, n = 0, 0
	for _, b in ipairs(boutons:GetChildren()) do large, n = large + b:GetWide(), n + 1 end
	boutons:SetWide(large + math.max(0, n - 1) * MRP.S(MRP.Space.XXS))

	local texte = vgui.Create("Panel", p)
	texte:Dock(FILL)

	local t = vgui.Create("MRPLabel", texte)
	t:Dock(TOP)
	t:SetRole("BodyStrong")
	t:SetText(("%d. %s%s"):format(pos, r.nom, (r.abrev ~= "" and (" (" .. r.abrev .. ")") or "")))
	t:SetAutoHeight(true)

	 
	 
	local repere = (r.uid > e.id * 100 and r.uid < e.id * 100 + 100) and (r.uid - e.id * 100) or r.uid
	local bits = { heures(r.temps), "repère " .. repere }
	if r.decision then bits[#bits + 1] = "sur décision" end
	if (r.armure or 0) > 0 then bits[#bits + 1] = "armure " .. r.armure end
	if (r.vie or 0) > 0 then bits[#bits + 1] = "+" .. r.vie .. " PV" end
	if r.prom then
		local cap = (r.promMax or 0) > 0 and J.EchelleDeUid(r.promMax)
		local capNom
		if cap then for _, x in ipairs(cap.rangs) do if x.uid == r.promMax then capNom = x.nom end end end
		bits[#bits + 1] = "promeut" .. (capNom and (" jusqu'à " .. capNom) or "")
	end
	if r.retro then bits[#bits + 1] = "rétrograde" end
	if #(r.armes or {}) > 0 then bits[#bits + 1] = #r.armes .. " arme(s)" end
	if r.uid >= J.UID_NEUF and (r.herite or 0) > 0 then
		local h = J.EchelleDeUid(r.herite)
		for _, x in ipairs(h and h.rangs or {}) do
			if x.uid == r.herite then bits[#bits + 1] = "reprend " .. x.nom end
		end
	end

	local m = vgui.Create("MRPLabel", texte)
	m:Dock(TOP)
	m:SetRole("Small")
	m:SetColor(MRP.Color.TextMuted)
	m:SetText(table.concat(bits, " - "))
	m:SetAutoHeight(true)

	return p
end

 
 
 

function J.OuvrirEchelles(idVoulu)
	if not MRP.HasAccess(LocalPlayer(), J.Privilege) then
		return MRP.Notify("Réservé à la haute direction.", "danger")
	end

	if IsValid(J.Fenetre) then J.Fenetre:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Grades")
	f:SetSubtitle("Les échelles de grades des métiers")
	f:SetResponsiveSize(0.7, 0.86, 980, 620, 1560, 1060)
	f:Open()
	J.Fenetre = f

	local etat = { id = idVoulu }

	local cote = vgui.Create("Panel", f.Body)
	cote:Dock(LEFT)
	cote:SetWide(MRP.S(300))
	cote:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local nouvelle = vgui.Create("MRPButton", cote)
	nouvelle:Dock(TOP)
	nouvelle:SetLabel("Nouvelle échelle")
	nouvelle:SetIcon("plus")
	nouvelle:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	nouvelle.DoClick = function()
		MRP.Prompt("Nouvelle échelle", "Son nom (par exemple le métier qui la portera).", function(nomE)
			envoyer("echelle", { id = 0, nom = nomE, prime = 0, sep = ".", prefixe = true, progression = true, commande = "" })
		end)
	end

	local liste = vgui.Create("MRPScrollPanel", cote)
	liste:Dock(FILL)
	liste:SetItemSpacing(MRP.S(MRP.Space.XXS))

	local principal = vgui.Create("MRPScrollPanel", f.Body)
	principal:Dock(FILL)
	principal:SetItemSpacing(MRP.S(MRP.Space.XS))

	local dessiner

	local function remplirListe()
		liste:GetCanvas():Clear()

		for _, e in ipairs(J.Echelles()) do
			local metiers = nomsMetiers(e.id)
			local row = liste:Add("MRPListItem")
			row:SetTall(MRP.S(52))
			row:SetLabel(e.nom)
			row:SetMeta(#e.rangs .. " grade" .. (#e.rangs > 1 and "s" or ""))
			row:MRPTooltip(#metiers > 0 and table.concat(metiers, ", ") or "Aucun métier")
			row:SetIcon("star")
			row:SetMuted(#metiers == 0)
			row:SetSelected(e.id == etat.id)
			row.DoClick = function()
				etat.id = e.id
				remplirListe()
				dessiner()
			end
		end
	end

	dessiner = function()
		 
		local barre = principal.GetVBar and principal:GetVBar()
		local defil = barre and barre:GetScroll() or 0
		if barre then timer.Simple(0, function() if IsValid(barre) then barre:SetScroll(defil) end end) end

		principal:GetCanvas():Clear()

		local e = J.Echelle(etat.id)

		if not e then
			local vide = principal:Add("MRPEmptyState")
			vide:SetTall(MRP.S(260))
			vide:SetIcon("star")
			vide:SetTitle("Choisissez une échelle")
			vide:SetDescription("Chaque métier à grades porte une échelle : ses grades, du bas vers le haut.")
			return
		end

		local function titre(t)
			local l = principal:Add("MRPSectionTitle")
			l:SetText(t)
			l:SetTall(MRP.S(22))
		end

		local function aide(t)
			local l = principal:Add("MRPLabel")
			l:SetRole("Small")
			l:SetColor(MRP.Color.TextMuted)
			l:SetWrap(true)
			l:SetAutoHeight(true)
			l:SetText(t)
		end

		 
		titre("Échelle")

		local nomE = principal:Add("MRPTextEntry")
		nomE:SetValue(e.nom)

		local ligne = principal:Add("Panel")
		ligne:SetTall(MRP.S(76))
		local cases = {}
		for i, def in ipairs({ { "Prime par grade ($ à chaque paie)", e.prime }, { "Séparateur du préfixe", e.sep } }) do
			local cap = vgui.Create("MRPLabel", ligne)
			cap:SetRole("Caption")
			cap:SetColor(MRP.Color.TextSoft)
			cap:SetText(def[1])
			local x = vgui.Create("MRPTextEntry", ligne)
			x:SetValue(tostring(def[2] or ""))
			cases[i] = { cap, x }
		end
		ligne.PerformLayout = function(_, w)
			local gap = MRP.S(MRP.Space.SM)
			local cw = (w - gap) / 2
			for i, c in ipairs(cases) do
				local x = (i - 1) * (cw + gap)
				c[1]:SetPos(x, 0) c[1]:SetSize(cw, MRP.S(20))
				c[2]:SetPos(x, MRP.S(22)) c[2]:SetSize(cw, MRP.S(54))
			end
		end
		aide("La prime se multiplie par la position du grade : 15 $ au 3e grade, c'est 45 $ de plus par paie.")

		local progression = principal:Add("MRPToggle")
		progression:SetLabel("Monter au temps de service")
		progression:SetDescription("Coupé, on ne monte que par promotion (SWAT, rôles uniques).")
		progression:SetChecked(e.progression == true, true)

		local prefixe = principal:Add("MRPToggle")
		prefixe:SetLabel("Abréviation devant le nom")
		prefixe:SetDescription("« Sgt.Julian Newman ». Coupé pour les rôles uniques (Maire, Chef).")
		prefixe:SetChecked(e.prefixe == true, true)

		local choixGrades = { { "Tous les grades", 0 } }
		for _, r in ipairs(e.rangs) do choixGrades[#choixGrades + 1] = { r.nom, r.uid } end

		titre("Mandat de perquisition : grade minimal")
		local mandat = combo(principal, choixGrades, J.Ref(e.id, e.mandat) or 0)
		titre("Avis de recherche : grade minimal")
		local recherche = combo(principal, choixGrades, J.Ref(e.id, e.recherche) or 0)

		titre("Commandement")
		local commande = e.commande or ""
		local cmdLabel = principal:Add("MRPLabel")
		cmdLabel:SetWrap(true)
		cmdLabel:SetAutoHeight(true)
		local function majCmd()
			cmdLabel:SetText(commande ~= "" and ("Ses gradés promeuvent : " .. commande) or "Ses gradés ne promeuvent personne.")
		end
		majCmd()

		local choisirCmd = principal:Add("MRPButton")
		choisirCmd:SetVariant("secondary")
		choisirCmd:SetLabel("Métiers que ses gradés commandent…")
		choisirCmd:SetIcon("shield")
		choisirCmd.DoClick = function()
			MRP.ChooseJobs("Commandement - " .. e.nom, commande, function(chaine)
				commande = chaine
				majCmd()
			end, { subtitle = "Les métiers dont ses gradés peuvent promouvoir ou rétrograder les joueurs." })
		end

		local enregistrer = principal:Add("MRPButton")
		enregistrer:SetLabel("Enregistrer l'échelle")
		enregistrer:SetIcon("check")
		enregistrer.DoClick = function()
			envoyer("echelle", {
				id = e.id, nom = nomE:GetValue(),
				prime = tonumber(cases[1][2]:GetValue()) or 0, sep = cases[2][2]:GetValue(),
				progression = progression:GetChecked(), prefixe = prefixe:GetChecked(),
				mandat = valeurCombo(mandat), recherche = valeurCombo(recherche),
				commande = commande,
			})
		end

		 
		titre("Métiers rattachés")
		local metiers = nomsMetiers(e.id)

		if #metiers == 0 then
			local slot = principal:Add("MRPPlaceholder")
			slot:SetIcon("briefcase")
			slot:SetTitle("Aucun métier")
			slot:SetText("Cette échelle ne sert à personne pour l'instant")
		end

		for i, cmd in ipairs(J.MetiersDe(e.id)) do
			local nomM = metiers[i]
			local ligne = principal:Add("MRPPanel")
			ligne:SetTall(MRP.S(48))
			ligne:SetPaddingEx(MRP.Space.SM, MRP.Space.XXS, MRP.Space.XXS, MRP.Space.XXS)

			local retirer = vgui.Create("MRPButton", ligne)
			retirer:Dock(RIGHT)
			retirer:SetVariant("ghost")
			retirer:SetLabel("Retirer ses grades")
			retirer:SetIcon("trash")
			retirer:SizeToLabel()
			retirer.DoClick = function()
				MRP.Confirm("Plus de grades pour « " .. nomM .. " » ?",
					"Le métier n'aura plus d'échelle : ni grade, ni abréviation devant le nom, ni prime de grade. " ..
					"Son temps de service reste rangé, s'il est rattaché de nouveau.",
					function() envoyer("metier_retirer", { commande = cmd }) end,
					{ variant = "danger", confirmLabel = "Retirer les grades" })
			end

			local l = vgui.Create("MRPLabel", ligne)
			l:Dock(FILL)
			l:SetRole("BodyStrong")
			l:SetText(nomM)
		end

		local rattacher = principal:Add("MRPButton")
		rattacher:SetVariant("secondary")
		rattacher:SetLabel("Rattacher des métiers…")
		rattacher:SetIcon("user")
		rattacher.DoClick = function()
			MRP.ChooseJobs("Métiers - " .. e.nom, J.MetiersDe(e.id), function(_, l)
				envoyer("metiers", { id = e.id, liste = l })
			end, { subtitle = "Un métier coché quitte son ancienne échelle. Son temps de service y reste rangé." })
		end

		 
		titre(("Grades (%d), du bas vers le haut"):format(#e.rangs))

		local entree = principal:Add("MRPButton")
		entree:SetVariant("ghost")
		entree:SetLabel("Ajouter un grade tout en bas")
		entree:SetIcon("plus")
		entree.DoClick = function() J.OuvrirGrade(e, nil, 1) end

		for pos, r in ipairs(e.rangs) do ligneGrade(principal, e, r, pos, dessiner) end

		aide("Retirer un grade fait descendre d'un cran ceux qui le portent. Un grade ajouté reprend, dans les autres addons " ..
			"(tenue, armurerie, bodycam…), ce que donne celui du dessous, jusqu'à ce qu'on le règle là-bas.")

		local suppr = principal:Add("MRPButton")
		suppr:SetVariant("danger")
		suppr:SetLabel("Supprimer l'échelle")
		suppr:SetIcon("trash")
		suppr.DoClick = function()
			local texte = #metiers == 0 and "Aucun métier ne la porte. Elle disparaît avec ses grades."
				or ("Elle disparaît avec ses grades, et " .. table.concat(metiers, ", ") ..
					(#metiers > 1 and " n'ont" or " n'a") .. " plus de grades.")
			MRP.Confirm("Supprimer « " .. e.nom .. " » ?", texte,
				function() envoyer("echelle_suppr", { id = e.id, detacher = true }) end, { variant = "danger", confirmLabel = "Supprimer" })
		end
	end

	local function surConfig()
		if not IsValid(f) then return end
		if not J.Echelle(etat.id) then
			local premiere = J.Echelles()[1]
			etat.id = premiere and premiere.id or nil
		end
		remplirListe()
		dessiner()
	end

	J.SurConfig = surConfig
	hook.Add("MRP_JobRanks.Bati", "MRP_JobRanks.Fenetre", function() timer.Simple(0, function() if J.SurConfig then J.SurConfig() end end) end)

	f.OnClose = function()
		J.SurConfig = nil
		hook.Remove("MRP_JobRanks.Bati", "MRP_JobRanks.Fenetre")
	end

	surConfig()
end

net.Receive("mrp_jobranks.Echelles", function()
	local op = MRP.Net.ReadString(24)
	local d = MRP.Net.ReadTable(4000)

	if op == "ouvrir" and istable(d) and IsValid(J.Fenetre) then
		timer.Simple(0.2, function() J.OuvrirEchelles(tonumber(d.id)) end)
	end
end)

concommand.Add("mrp_grades", function() J.OuvrirEchelles() end)

