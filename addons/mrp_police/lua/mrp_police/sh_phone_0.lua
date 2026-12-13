-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_phone.lua



















local P = MRP_Police

P.PhoneApp = "police_fichier"

local function register()
	local Ph = MRP_Phone

	if not Ph or not Ph.RegisterApp then return end

	local app = Ph.RegisterApp(P.PhoneApp, {
		name = "Fichier",
		icon = "search",
		accent = "azur",
		order = 17,
		desc = "Forces de l'ordre : plaintes en attente, détenus, recherche au fichier.",
		check = function(ply) return P.EstAgent(ply) end,
		rates = { fetch = 1, search = 1, connus = 1, demander = 2, trancher = 0.5 },
	})

	 
	if SERVER then
		function app.fetch(ply, _, reply)
			P.PlaintesOuvertes(function(rows)
				local detenus = {}

				for det, d in pairs(P.Detenus or {}) do
					if IsValid(det) then
						detenus[#detenus + 1] = {
							nom = P.Connait(ply, det) and det:Nick() or nil,
							restant = math.ceil(P.Restant(det)),
						}
					end
				end

				table.SortByMember(detenus, "restant", true)

				reply(true, nil, { plaintes = rows, detenus = detenus })
			end)
		end

		function app.actions.search(ply, args, reply)
			local q = isstring(args.q) and string.Trim(string.sub(args.q, 1, 40)) or ""

			if (utf8.len(q) or #q) < 2 then return false, "Deux lettres au moins." end

			P.RechercherFichier(q, function(rows) reply(true, nil, { rows = rows }) end)
		end

		if P.PhoneDemandes then P.PhoneDemandes(app) end

		return
	end

	 
	local function clock(sec)
		sec = math.max(0, math.floor(sec or 0))
		return ("%d:%02d"):format(math.floor(sec / 60), sec % 60)
	end

	local function toast(ok, msg)
		if msg and msg ~= "" then Ph.OS.Toast(msg, ok and "success" or "warning") end
	end

	 
	local function typeDe(t)
		local Mr = MRP_Mairie
		return Mr and Mr.Types and Mr.Types[t] or { label = t, icon = "info" }
	end

	local OP = { Accepter = 1, Refuser = 2, Lever = 3 }

	 
	local function pageDemande(A, genre, titre, aide, bouton, onDone)
		A:Push(titre, function(pg)
			local lbl = pg:Add("MRPLabel", MRP.Space.SM)
			lbl:SetRole("Body")
			lbl:SetWrap(true)
			lbl:SetColor(MRP.Color.TextSoft)
			lbl:SetText(aide)

			local motif = pg:Add("MRPTextEntry", MRP.Space.SM)
			motif:SetPlaceholder("Motif (obligatoire)")
			motif:SetMaximumCharCount(80)

			pg:Section("Personnes connues en ville")

			local st = pg:Add("MRPPhoneState")
			st:Setup("loading")

			A:Request("connus", nil, function(ok, msg, d)
				if not IsValid(pg) then return end
				if not ok then return st:Setup("error", msg or "Pas de réseau.") end

				local list = d and d.connus or {}
				if #list == 0 then return st:Setup("empty", "Personne de connu en ville. Seules les identités connues apparaissent.", "user") end

				st:SetVisible(false)

				local g = pg:Group()

				for _, c in ipairs(list) do
					g:Row({
						icon = "user", accent = genre == "mandat" and "corail" or "azur", chevron = true,
						title = c.nom, sub = bouton,
						onClick = function()
							local m = string.Trim(motif:GetValue() or "")
							if (utf8.len(m) or #m) < 3 then return Ph.OS.Toast("Indiquez d'abord le motif.", "warning") end

							A:Request("demander", { genre = genre, uid = c.uid, motif = m }, function(okr, msgr)
								toast(okr, msgr)
								if okr then A:Pop() onDone() end
							end)
						end,
					})
				end

				pg:InvalidateLayout(true)
			end)
		end)
	end

	 
	local function pageTrancher(A, dm, onDone)
		local def = typeDe(dm.type)

		A:Push(def.label, function(pg)
			local g = pg:Group()
			g:Row({ icon = "user", accent = "azur", title = dm.nom or "?", sub = "Demandeur" })
			if dm.cible then g:Row({ icon = def.icon, accent = "corail", title = dm.cible, sub = "Visé" }) end
			if (dm.motif or "") ~= "" then g:Row({ icon = "message", accent = "graphite", title = dm.motif, sub = "Motif" }) end
			if (dm.prix or 0) > 0 then g:Row({ icon = "money", accent = "menthe", title = MRP.Money(dm.prix), sub = "Déjà payé, rendu en cas de refus" }) end
			g:Row({ icon = "clock", accent = "graphite", title = "Expire dans " .. clock(dm.reste) })

			local row = pg:Add("MRPRow")
			row:SetTall(Ph.S(44))
			row:SetAlign("right")

			local function trancher(op)
				A:Request("trancher", { op = op, n = dm.id }, function(ok, msg)
					toast(ok, msg)
					if ok then A:Pop() onDone() end
				end)
			end

			local non = Ph.UI.Button(row, "Refuser", "close", function() trancher(OP.Refuser) end, "outline")
			non:SetButtonSize("sm")
			non:SizeToLabel()

			local oui = Ph.UI.Button(row, "Accorder", "check", function() trancher(OP.Accepter) end)
			oui:SetButtonSize("sm")
			oui:SizeToLabel()
			oui:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		end)
	end

	function app.build(page, A)
		local state = page:Add("MRPPhoneState")
		state:Setup("loading")

		local built, shown = {}, nil

		local function keep(p) built[#built + 1] = p return p end

		local function clear()
			for _, p in ipairs(built) do if IsValid(p) then p:Remove() end end
			built = {}
		end

		 
		page:Section("Fichier")

		local search = page:Add("MRPTextEntry", MRP.Space.SM)
		search:SetPlaceholder("Nom ou prénom, puis Entrée")
		search:SetIcon("search")

		 
		 
		local box = page:Add("MRPColumn", MRP.Space.SM)

		local function showResults(rows)
			box:Clear()

			if #rows == 0 then
				box:Add("MRPPhoneState"):Setup("empty", "Rien au fichier.", "search")
			else
				local g = box:Add("MRPPhoneGroup")

				for _, c in ipairs(rows) do
					local quoi = c.statut == "amende" and MRP.Money(c.amende)
						or (c.statut == "plainte" and "plainte")
						or (c.statut == "evadee" and "évadé")
						or (c.minutes .. " min")

					g:Row({
						icon = c.statut == "amende" and "license" or (c.statut == "plainte" and "message" or "lock"),
						accent = c.impaye > 0 and "corail" or "azur",
						title = c.nom,
						sub = ("%s, %s, %s"):format(os.date("%d/%m", c.t), quoi, c.chefs ~= "" and c.chefs or "sans chef"),
					})
				end
			end

			box:InvalidateLayout(true)
			page:InvalidateLayout(true)
		end

		search.OnEnter = function()
			A:Request("search", { q = search:GetValue() or "" }, function(ok, msg, d)
				if not IsValid(page) then return end
				if not ok then return Ph.OS.Toast(msg or "Recherche impossible.", "warning") end
				showResults(d.rows or {})
			end)
		end

		local refresh

		 
		local function renderDemandes(dm)
			local types = dm.types or {}

			if next(types) then
				keep(page:Section(("À trancher (%d)"):format(#(dm.demandes or {}))))

				if #(dm.demandes or {}) == 0 then
					keep(page:Add("MRPPhoneState")):Setup("empty", "Aucune demande en attente.", "check")
				else
					local g = keep(page:Group())

					for _, x in ipairs(dm.demandes) do
						local def = typeDe(x.type)

						g:Row({
							icon = def.icon, accent = x.type == "licence" and "aurora" or "corail", chevron = true,
							title = x.cible and (x.nom .. " → " .. x.cible) or x.nom,
							sub = def.label .. ((x.motif or "") ~= "" and (" : " .. x.motif) or ""),
							onClick = function() pageTrancher(A, x, refresh) end,
						})
					end
				end
			end

			if dm.mandats and #dm.mandats > 0 then
				keep(page:Section(("Mandats en cours (%d)"):format(#dm.mandats)))

				local g = keep(page:Group())

				for _, m in ipairs(dm.mandats) do
					local armed = false
					local row

					row = g:Row({
						icon = "search", accent = "corail", title = m.nom, sub = "Toucher pour lever le mandat",
						onClick = function()
							if not armed then
								armed = true
								if IsValid(row) and row.SetSub then row:SetSub("Toucher encore pour confirmer") end
								return
							end

							A:Request("trancher", { op = OP.Lever, n = m.uid }, function(ok, msg)
								toast(ok, msg)
								refresh()
							end)
						end,
					})
				end
			end

			keep(page:Section("Demander"))

			local g = keep(page:Group())

			 
			if P.MandatsActifs() then
				g:Row({
					icon = "search", accent = "corail", chevron = true, title = "Mandat de perquisition",
					sub = types.mandat and "Vous l'accordez vous-même" or "Pour entrer chez quelqu'un : un gradé l'accorde",
					onClick = function()
						pageDemande(A, "mandat", "Mandat de perquisition",
							"Choisissez la personne visée. Devant sa porte, la touche C fait la même demande sans connaître son nom.",
							types.mandat and "Accorder le mandat" or "Demander le mandat", refresh)
					end,
				})
			end

			g:Row({
				icon = "warning", accent = "azur", chevron = true, title = "Avis de recherche",
				sub = dm.avisDirect and "Vous le lancez vous-même" or "Un gradé l'accorde",
				onClick = function()
					pageDemande(A, "avis", "Avis de recherche",
						dm.avisDirect and "L'avis part tout de suite chez les agents." or "La demande part chez les gradés en ville.",
						dm.avisDirect and "Lancer l'avis" or "Demander l'avis", refresh)
				end,
			})

			if #(dm.miennes or {}) > 0 then
				keep(page:Section(("Mes demandes (%d)"):format(#dm.miennes)))

				local gm = keep(page:Group())

				for _, x in ipairs(dm.miennes) do
					local def = typeDe(x.type)
					gm:Row({ icon = def.icon, accent = "graphite", title = x.cible or def.label, sub = def.label .. ", en attente " .. clock(x.reste) })
				end
			end
		end

		local function render(d)
			clear()
			state:SetVisible(false)

			if istable(d.demandes) then renderDemandes(d.demandes) end

			keep(page:Section(("Plaintes en attente (%d)"):format(#d.plaintes)))

			if #d.plaintes == 0 then
				keep(page:Add("MRPPhoneState")):Setup("empty", "Aucune plainte en attente.", "message")
			else
				local g = keep(page:Group())

				for _, pl in ipairs(d.plaintes) do
					g:Row({
						icon = "message",
						accent = pl.statut == "prise" and "menthe" or "corail",
						title = ("N°%d contre %s%s"):format(pl.id, pl.vise or "X", pl.enVille and " (en ville)" or ""),
						sub = (pl.chef and (pl.chef .. ", ") or "") .. Ph.Ago(pl.t),
					})
				end
			end

			keep(page:Section(("En cellule (%d)"):format(#d.detenus)))

			if #d.detenus == 0 then
				keep(page:Add("MRPPhoneState")):Setup("empty", "Personne en cellule.", "lock")
			else
				local g = keep(page:Group())

				for _, det in ipairs(d.detenus) do
					g:Row({ icon = "lock", accent = "azur", title = det.nom or "Détenu inconnu", sub = "Reste " .. clock(det.restant) })
				end
			end

			page:InvalidateLayout(true)
		end

		function refresh()
			A:Request("fetch", nil, function(ok, msg, d)
				if not IsValid(page) then return end

				if not ok then
					clear()
					shown = nil
					state:SetVisible(true)
					return state:Setup("error", msg or "Pas de réseau.")
				end

				 
				 
				local sig = {}
				for _, pl in ipairs(d.plaintes) do sig[#sig + 1] = pl.id .. pl.statut .. tostring(pl.enVille) end
				for _, det in ipairs(d.detenus) do sig[#sig + 1] = (det.nom or "?") .. math.floor(det.restant / 60) end

				local dm = d.demandes
				if istable(dm) then
					sig[#sig + 1] = table.concat(table.GetKeys(dm.types or {}), ",") .. tostring(dm.avisDirect)
					for _, x in ipairs(dm.demandes or {}) do sig[#sig + 1] = "d" .. x.id end
					for _, x in ipairs(dm.mandats or {}) do sig[#sig + 1] = "m" .. x.uid end
					for _, x in ipairs(dm.miennes or {}) do sig[#sig + 1] = "n" .. x.id .. math.floor((x.reste or 0) / 60) end
				end

				sig = table.concat(sig, "|")

				if sig ~= shown then
					shown = sig
					render(d)
				end
			end)
		end

		refresh()
		A:Every(5, refresh)
	end
end

register()

hook.Add("MRP_Phone.Loaded", "mrp_police.phone", register)

 
 
 

if SERVER then
	 
	function P.AlerteTelephone(title, text, kind)
		local Ph = MRP_Phone

		if not Ph or not Ph.Notify or not Ph.CanUseApp then return end

		for _, ply in player.Iterator() do
			if ply:HasWeapon(Ph.Class) and Ph.CanUseApp(ply, P.PhoneApp) then
				Ph.Notify(ply, { app = P.PhoneApp, kind = kind or "info", title = title, text = text })
			end
		end
	end

	 
	function P.MessageTelephone(sid, title, text, kind)
		local Ph = MRP_Phone

		if not Ph or not Ph.Notify then return end

		Ph.Notify(sid, { title = title, text = text, kind = kind or "info" })
	end
end

