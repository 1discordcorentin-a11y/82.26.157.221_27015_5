-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu_sanctions.lua










local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local UI = Menu.UI

local function S(n) return MRP.S(n) end

local function finDe(b)
	if (tonumber(b.fin) or 0) == 0 then return "définitif", "danger" end

	return os.date("jusqu'au %d/%m à %H:%M", b.fin), "warning"
end

Menu.Builders.sanctions = function(body, ctx)
	local page = vgui.Create("MRPScrollPanel", body)
	page:Dock(FILL)
	page:SetItemSpacing(MRP.Space.MD)

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("shield", "Sanctions", "Les bans en cours. Un clic ouvre la fiche : le ban s'y modifie ou s'y lève.")

	local filtre = UI.add(head:Body(), "MRPTextEntry")
	filtre:SetIcon("filter")
	filtre:SetPlaceholder("Filtrer : nom, SteamID, motif, auteur")

	local bans = UI.add(page, "MRPColumn")
	bans:SetGap(MRP.Space.SM)

	UI.label(bans, "Lecture des bans…", "Small", MRP.Color.TextMuted)

	local etat = { page = 1, q = "" }
	local dernier = 0

	local function charger()
		dernier = RealTime()

		Menu.Request("bans", { q = etat.q ~= "" and etat.q or nil, page = etat.page }, function(ok, d)
			if not IsValid(bans) then return end

			 
			local sig = (ok and "1" or "0") .. etat.q .. (util.TableToJSON(istable(d) and d or { d }) or "")

			if sig == etat.sig then return end

			etat.sig = sig
			bans:Clear()

			if not ok then return UI.label(bans, tostring(d), "Small", MRP.Color.Warning) end

			local card = UI.add(bans, "MRPCard")
			local total = tonumber(d.total) or 0
			local pages = tonumber(d.pages) or 1
			local sousTitre = etat.q ~= "" and ("Filtre : « " .. etat.q .. " »") or "Tels qu'ULX les garde"

			if pages > 1 then sousTitre = sousTitre .. (", page %d sur %d"):format(tonumber(d.page) or 1, pages) end

			card:SetHeading("error", "Bans en cours", sousTitre, tostring(total), total > 0 and "danger" or "neutral")

			local corps = card:Body()

			if not istable(d.bans) or #d.bans == 0 then
				UI.label(corps, etat.q ~= "" and "Aucun ban ne correspond." or "Aucun ban en cours.", "Small", MRP.Color.TextMuted)
			end

			for _, b in ipairs(istable(d.bans) and d.bans or {}) do
				local item = UI.add(corps, "MRPListItem")
				local fin, ton = finDe(b)
				local nom = (b.nom ~= "" and b.nom) or b.steamid or "?"

				if b.rp then nom = nom .. " (" .. b.rp .. ")" end

				local sous = (b.motif ~= "" and b.motif or "sans motif") .. ", par " .. (b.par ~= "" and b.par or "?")
					.. ", depuis le " .. os.date("%d/%m/%Y", tonumber(b.debut) or 0)

				item:SetLabel(nom)
				item:SetIcon("error")
				item:SetMeta(fin)
				item:SetMetaColor(UI.TONES[ton])
				item:SetTall(S(52))
				item:SetTooltip("Ouvrir sa fiche")
				UI.sous(item, sous)

				local sid = isstring(b.sid) and string.match(b.sid, "^7656119%d+$") and b.sid

				item.DoClick = function()
					if sid then Menu.OpenFiche({ sid = sid }) end
				end
			end

			if pages > 1 then
				local row = UI.row(corps)

				row:SetAlign("right")

				if etat.page > 1 then
					UI.button(row, "Précédents", "chevronleft", "ghost", function() etat.page = etat.page - 1 charger() end)
				end

				if etat.page < pages then
					UI.button(row, "Suivants", "chevronright", "ghost", function() etat.page = etat.page + 1 charger() end)
				end
			end

			bans:InvalidateLayout()
		end)
	end

	 
	local function filtrer()
		timer.Create("MRP_Admin.Menu.FiltreBans", 0.5, 1, function()
			if not IsValid(filtre) then return end

			etat.q = string.Trim(filtre:GetValue() or "")
			etat.page = 1
			charger()
		end)
	end

	filtre.OnChange = filtrer
	filtre.OnEnter = filtrer

	charger()

	 
	local site

	local function chargerSite() end

	if Menu.Caps and Menu.Caps.droits and Menu.Caps.droits.mrp_admin_menu_dossier then
		site = UI.add(page, "MRPColumn")
		site:SetGap(MRP.Space.SM)

		chargerSite = function()
			Menu.Request("sanctions_site", nil, function(ok, d)
				if not IsValid(site) then return end

				local sig = (ok and "1" or "0") .. (util.TableToJSON(istable(d) and d or { d }) or "")

				if sig == etat.sigSite then return end

				etat.sigSite = sig
				site:Clear()

				if not ok then return UI.label(site, tostring(d), "Small", MRP.Color.Warning) end
				if d.absent then return UI.label(site, "Le site n'est pas branché : ses sanctions et contestations n'apparaissent pas ici.", "Small", MRP.Color.TextMuted) end
				if d.erreur then return UI.label(site, tostring(d.erreur), "Small", MRP.Color.Warning) end

				local attente = tonumber(d.attente) or 0

				Menu.Render.tuiles(site, { tuiles = {
					{ label = "Contestations en attente", valeur = tostring(attente), ton = attente > 0 and "warning" or nil, icone = "message" },
					{ label = "Sanctions sur 24 h", valeur = tostring(tonumber(d.jour) or 0), icone = "shield" },
				} })

				local url = Menu.Site and Menu.Site("/equipe/")

				if url then
					local row = UI.row(site)

					row:SetAlign("right")
					UI.button(row, "Contestations sur le site", "external", "secondary", function() gui.OpenURL(url) end)
				end

				Menu.Render.liste(site, {
					icone = "info", titre = "Dernières sanctions", sous = "Gardées par le site, toutes sources",
					lignes = istable(d.lignes) and d.lignes or {}, vide = "Aucune sanction sur le site.",
				})

				site:InvalidateLayout()
			end)
		end

		chargerSite()
	end

	 
	ctx.refresh = function()
		if RealTime() - dernier < 15 then return end

		charger()
		chargerSite()
	end
end

