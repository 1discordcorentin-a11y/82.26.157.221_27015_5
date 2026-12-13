-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_phone.lua

















local M = MRP_Mairie

M.PhoneApp = "mairie"

local function register()
	local Ph = MRP_Phone

	if not Ph or not Ph.RegisterApp then return end

	local app = Ph.RegisterApp(M.PhoneApp, {
		name = "Mairie",
		icon = "flag",
		accent = "aurora",
		order = 18,
		desc = "La ville : licence d'arme, requêtes au maire, lois. Le maire y traite les demandes.",
		rates = { fetch = 1, licence = 2, requete = 3, decider = 0.5, couvrefeu = 2, annonce = 2, candidat = 2, retrait = 2, voter = 1, panique = 2 },
	})

	 
	if SERVER then
		if M.PhoneServeur then M.PhoneServeur(app) end
		return
	end

	 
	local UI = Ph.UI

	local function toast(ok, msg)
		if msg and msg ~= "" then Ph.OS.Toast(msg, ok and "success" or "warning") end
	end

	 
	local function saisie(A, titre, aide, placeholder, max, bouton, onSend)
		A:Push(titre, function(pg)
			local lbl = pg:Add("MRPLabel", MRP.Space.SM)
			lbl:SetRole("Body")
			lbl:SetWrap(true)
			lbl:SetColor(MRP.Color.TextSoft)
			lbl:SetText(aide)

			local entry = pg:Add("MRPTextEntry", MRP.Space.SM)
			entry:SetPlaceholder(placeholder)
			entry:SetMaximumCharCount(max)

			local row = pg:Add("MRPRow")
			row:SetTall(Ph.S(44))
			row:SetAlign("right")

			local b = UI.Button(row, bouton, "arrowup", function()
				local texte = string.Trim(entry:GetValue() or "")
				if texte == "" then return end
				onSend(texte, function() A:Pop() end)
			end)
			b:SetButtonSize("sm")
			b:SizeToLabel()

			entry.OnEnter = function() b:DoClick() end
		end)
	end

	local function detail(A, d, onDone)
		local def = M.Types[d.type] or { label = d.type }

		A:Push(def.label, function(pg)
			local g = pg:Group()
			g:Row({ icon = "user", accent = "aurora", title = d.nom, sub = "Demandeur" })
			if d.cible then g:Row({ icon = "search", accent = "corail", title = d.cible, sub = "Visé par le mandat" }) end
			if d.motif and d.motif ~= "" then g:Row({ icon = "message", accent = "graphite", title = d.motif, sub = "Motif" }) end
			if d.prix and d.prix > 0 then g:Row({ icon = "money", accent = "menthe", title = MRP.Money(d.prix), sub = "Déjà payé, rendu en cas de refus" }) end

			local mot = pg:Add("MRPTextEntry", MRP.Space.SM)
			mot:SetPlaceholder("Un mot pour le demandeur (facultatif)")
			mot:SetMaximumCharCount(M.Limits.Motif)

			local row = pg:Add("MRPRow")
			row:SetTall(Ph.S(44))
			row:SetAlign("right")

			local function decider(ok)
				A:Request("decider", { id = d.id, ok = ok, mot = mot:GetValue() or "" }, function(okr, msg, etat)
					toast(okr, msg)
					if okr then A:Pop() onDone(etat) end
				end)
			end

			local non = UI.Button(row, "Refuser", "close", function() decider(false) end, "outline")
			non:SetButtonSize("sm")
			non:SizeToLabel()

			local oui = UI.Button(row, d.type == "rancon" and "Payer" or "Accepter", d.type == "rancon" and "money" or "check",
				function() decider(true) end)
			oui:SetButtonSize("sm")
			oui:SizeToLabel()
			oui:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		end)
	end

	function app.build(page, A)
		local shown

		local function render(s)
			 
			 
			 
			 
			if not istable(s) or s.taux == nil then return end

			page:Clear()

			 
			page:Section("La ville")
			local g = page:Group()
			g:Row({ icon = "flag", accent = "aurora", title = "Maire", value = s.maire and "En fonction" or "Aucun" })
			g:Row({ icon = "wallet", accent = "menthe", title = "Impôt sur les salaires", value = s.taux .. " %" })
			g:Row({ icon = "bank", accent = "menthe", title = "Caisse de la ville", value = MRP.Money(s.solde) })
			if s.couvrefeu then
				g:Row({ icon = "warning", accent = "corail", title = "Couvre-feu en cours", sub = "Restez chez vous." })
			end

			 
			if s.demandes then
				page:Section(("Demandes (%d)"):format(#s.demandes))

				if #s.demandes == 0 then
					page:Add("MRPPhoneState"):Setup("empty", "Aucune demande en attente.", "check")
				else
					local gd = page:Group()

					for _, d in ipairs(s.demandes) do
						local def = M.Types[d.type] or { label = d.type, icon = "info" }

						gd:Row({
							icon = def.icon, accent = d.type == "mandat" and "corail" or "aurora", chevron = true,
							title = d.cible and (d.nom .. " → " .. d.cible) or d.nom,
							sub = def.label .. (d.motif ~= "" and (" : " .. d.motif) or ""),
							onClick = function() detail(A, d, render) end,
						})
					end
				end
			end

			 
			local e = s.election or {}

			if e.phase or (e.ouvrable and not s.maire) then
				page:Section(e.phase == "vote" and ("Vote - clôture %s"):format(MRP.Clock(e.reste or 0))
					or e.phase == "candidatures" and ("Candidatures - %s"):format(MRP.Clock(e.reste or 0))
					or "Le fauteuil est vide")

				local ge = page:Group()

				for _, c in ipairs(e.cands or {}) do
					local peut = e.phase == "vote" and not e.monVote

					ge:Row({
						icon = "user", accent = e.monVote == c.sid and "menthe" or "aurora",
						title = c.nom .. (c.moi and " (vous)" or ""),
						sub = e.monVote == c.sid and "Votre vote" or (peut and "Toucher pour voter" or nil),
						chevron = peut,
						onClick = peut and function()
							A:Request("voter", { sid = c.sid }, function(ok, msg, etat)
								toast(ok, msg)
								if istable(etat) then render(etat) end
							end)
						end or nil,
					})
				end

				if e.retirable then
					ge:Row({
						icon = "close", accent = "corail", chevron = true, title = "Retirer ma candidature",
						sub = "Possible jusqu'au lancement du vote, frais rendus",
						onClick = function()
							A:Request("retrait", nil, function(ok, msg, etat)
								toast(ok, msg)
								if istable(etat) then render(etat) end
							end)
						end,
					})
				end

				if not e.candidat and (e.phase == "candidatures" or (not e.phase and e.ouvrable)) then
					ge:Row({
						icon = "flag", accent = "aurora", chevron = true, title = "Se présenter",
						sub = ("Frais : %s, versés à la caisse"):format(MRP.Money(e.frais or 0)),
						onClick = function()
							A:Request("candidat", nil, function(ok, msg, etat)
								toast(ok, msg)
								if istable(etat) then render(etat) end
							end)
						end,
					})
				end
			end

			if s.estMaire then
				page:Section("Pouvoirs du maire")
				local gm = page:Group()

				gm:Row({
					icon = "warning", accent = "corail", title = "Alerte : je suis en danger",
					sub = (s.paniqueDans or 0) > 0 and ("Envoyée, encore %d s"):format(s.paniqueDans) or "Police et médecins reçoivent votre position",
					danger = true,
					onClick = function()
						A:Request("panique", nil, function(ok, msg, etat)
							toast(ok, msg)
							if istable(etat) then render(etat) end
						end)
					end,
				})

				gm:Row({
					icon = "warning", accent = "corail", title = "Couvre-feu", toggle = s.couvrefeu,
					onToggle = function(_, on)
						A:Request("couvrefeu", { on = on }, function(ok, msg, etat)
							toast(ok, msg)
							if istable(etat) then render(etat) end
						end)
					end,
				})

				gm:Row({
					icon = "bell", accent = "aurora", chevron = true, title = "Faire une annonce",
					sub = (s.annonceDans or 0) > 0 and ("Disponible dans %d s"):format(s.annonceDans) or "Un bandeau pour toute la ville",
					onClick = function()
						saisie(A, "Annonce", "Elle s'affiche en haut de l'écran de toute la ville.", "Votre annonce",
							M.Limits.Annonce, "Annoncer", function(texte, done)
								A:Request("annonce", { texte = texte }, function(ok, msg) toast(ok, msg) if ok then done() end end)
							end)
					end,
				})
			end

			 
			page:Section("Démarches")
			local gc = page:Group()

			local sub = s.licence and "Vous en avez une."
				or s.maLicence and "Demande sur le bureau du maire."
				or ("Demander : %s"):format(MRP.Money(s.prix))

			gc:Row({
				icon = "license", accent = "aurora", title = "Licence d'arme", sub = sub,
				chevron = not s.licence and not s.maLicence,
				locked = s.licence or s.maLicence,
				onClick = (not s.licence and not s.maLicence) and function()
					A:Request("licence", nil, function(ok, msg, etat)
						toast(ok, msg)
						if istable(etat) then render(etat) end
					end)
				end or nil,
			})

			gc:Row({
				icon = "message", accent = "aurora", title = "Écrire au maire",
				sub = s.maRequete and "En attente de réponse." or "Une requête, une question, une plainte.",
				chevron = not s.maRequete, locked = s.maRequete,
				onClick = not s.maRequete and function()
					saisie(A, "Requête", "Le maire la lit à son bureau et vous répond par une notification.",
						"Votre requête", M.Limits.Motif, "Envoyer", function(texte, done)
							A:Request("requete", { texte = texte }, function(ok, msg) toast(ok, msg) if ok then done() end end)
						end)
				end or nil,
			})

			 
			page:Section(s.regime and "Régime et lois" or "Lois")
			local gl = page:Group()

			if s.regime then
				local dictature = s.regime == "dictature"

				gl:Row({
					icon = dictature and "warning" or "flag", accent = dictature and "corail" or "menthe",
					title = (dictature and "Dictature" or "Démocratie") .. (s.maireNom and (" de " .. s.maireNom) or ""),
					sub = dictature and "Pas de destitution possible" or "Destitution possible au guichet",
				})

				for _, ligne in ipairs(s.regimeEffets or {}) do
					gl:Row({ icon = "info", accent = "graphite", title = ligne })
				end
			end

			for _, loi in ipairs(s.lois or {}) do
				gl:Row({ icon = loi.fixe and "lock" or "edit", accent = "graphite", title = ("%d. %s"):format(loi.i, loi.texte) })
			end

			page:InvalidateLayout(true)
		end

		local state = page:Add("MRPPhoneState")
		state:Setup("loading")

		local function refresh()
			A:Request("fetch", nil, function(ok, msg, s)
				if not IsValid(page) then return end

				if not ok then
					shown = nil
					page:Clear()
					return page:Add("MRPPhoneState"):Setup("error", msg or "Pas de réseau.")
				end

				 
				local sig = util.TableToJSON({ s.regime, s.maire, s.taux, s.solde, s.couvrefeu, s.licence, s.maLicence, s.maRequete,
					s.demandes and #s.demandes, s.demandes and s.demandes[1] and s.demandes[1].id, #(s.lois or {}),
					s.election and s.election.phase, s.election and #(s.election.cands or {}), s.election and s.election.monVote,
					s.election and s.election.candidat, s.election and s.election.ouvrable })

				if sig ~= shown then
					shown = sig
					render(s)
				end
			end)
		end

		refresh()
		A:Every(5, refresh)
	end
end

register()

hook.Add("MRP_Phone.Loaded", "mrp_mairie.phone", register)

