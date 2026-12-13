-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_ledger.lua
















local Shop = MRP_Shop
local S = MRP.S

local frame

local PERIODS = { { "7", "7 jours", 7 }, { "30", "30 jours", 30 }, { "all", "Depuis toujours", 0 } }

local function euros(ug, rate)
	local e = (tonumber(ug) or 0) / 1000000 * (rate or Shop.EurPerGold())
	return (string.format("%.2f", e):gsub("%.", ",")) .. " €"
end

 
 
local function utcOffset()
	local now = os.time()
	local here, utc = os.date("*t", now), os.date("!*t", now)

	utc.isdst = here.isdst

	return math.Clamp(os.difftime(os.time(here), os.time(utc)), -50400, 50400)
end

local function ask(days, filter)
	net.Start("mrp_shop.LedgerAsk")
		net.WriteUInt(days, 10)
		MRP.Net.WriteString(filter or "", 64)
		net.WriteInt(utcOffset(), 18)
	net.SendToServer()
end

 
local function gold(action, achat, motif)
	net.Start(MRP_Gold.Net.Admin)
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteString(tostring(achat or ""), 17)
		MRP.Net.WriteString("", 32)
		MRP.Net.WriteString(motif or "", 160)
	net.SendToServer()
end

 
local function stateOf(r)
	if r.e == "paye" then return "En attente", MRP.Color.Warning, MRP.Color.WarningSoft end
	if r.e == "rembourse" then return "Remboursé", MRP.Color.Info, MRP.Color.InfoSoft end
	if r.e == "livre" and (r.r or 0) > 0 then return "Remboursé en partie", MRP.Color.Info, MRP.Color.InfoSoft end
	if r.e == "livre" then return "Livré", MRP.Color.Success, MRP.Color.SuccessSoft end
end

 
local function pill(x, y, text, fg, bg)
	local font = MRP.Font.Micro
	surface.SetFont(font)

	local tw, th = surface.GetTextSize(text)
	local w, h = tw + S(MRP.Space.SM) * 2, th + S(MRP.Space.XXS) * 2

	MRP.Draw.RoundedBox(x, y - h / 2, w, h, S(MRP.Radius.Pill), bg)
	MRP.Draw.Text(text, font, x + w / 2, y, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local DAYS = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }

 
local function dayLabel(d)
	local t = os.date("!*t", d * 86400)

	return ("%s %02d/%02d/%d"):format(DAYS[t.wday], t.day, t.month, t.year)
end

local function tile(parent, icon, label, value)
	local t = vgui.Create("Panel", parent)
	t:SetTall(S(92))
	t:SetMouseInputEnabled(false)

	t.Paint = function(_, w, h)
		local pad, is = S(MRP.Space.MD), S(20)

		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.ControlBg)
		MRP.Icon(icon, pad, pad, is, MRP.Color.Accent)
		MRP.Draw.Text(MRP.Upper(label), MRP.Font.Label, pad + is + S(MRP.Space.SM), pad + is / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(value() or "-", MRP.Font.H2, w - pad * 2), MRP.Font.H2, pad, h - pad,
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return t
end

function Shop.OpenLedger()
	if IsValid(frame) then frame:Close() end

	local state = { days = 30, filter = "", view = "players", data = nil, loading = true }

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Achats des joueurs")
	frame:SetSubtitle("Tout ce qui s'achète en Gold : boutique et vendeurs de la ville, converti en euros")
	frame:SetIcon("money")
	frame:SetResponsiveSize(0.62, 0.82, 960, 640, 1400, 1000)
	frame:Open()

	 
	local bar = vgui.Create("Panel", frame.Body)
	bar:Dock(TOP)
	bar:SetTall(S(44))
	bar:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local periods = vgui.Create("MRPTabs", bar)
	periods:Dock(LEFT)
	periods:SetWide(S(470))
	for _, p in ipairs(PERIODS) do periods:AddTab(p[1], p[2], p[1] == "all" and "clock" or "calendar") end
	periods:SetActiveTab("30", true)

	local refresh = vgui.Create("MRPButton", bar)
	refresh:Dock(RIGHT)
	refresh:SetVariant("secondary")
	refresh:SetIcon("refresh")
	refresh:SetLabel("Actualiser")
	refresh:SizeToLabel(MRP.Space.MD)
	refresh:DockMargin(S(MRP.Space.SM), 0, 0, 0)

	 
	local restore = vgui.Create("MRPButton", bar)
	restore:Dock(RIGHT)
	restore:SetVariant("secondary")
	restore:SetIcon("box")
	restore:SetLabel("Restaurer ses achats")
	restore:SizeToLabel(MRP.Space.MD)
	restore:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	restore:SetVisible(false)

	local search = vgui.Create("MRPSearch", bar)
	search:Dock(FILL)
	search:DockMargin(S(MRP.Space.MD), 0, 0, 0)
	search:SetPlaceholder("Un joueur en ligne, ou un SteamID64 - Entrée")
	search:SetUpdateOnType(false)

	 
	local tiles = vgui.Create("MRPGrid", frame.Body)
	tiles:Dock(TOP)
	tiles:SetColumns(4)
	tiles:SetGap(MRP.Space.SM)
	tiles:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local function d() return state.data end

	tile(tiles, "gold", "Gold dépensé", function() return d() and d().total and MRP_Gold.Format(d().total) end)
	tile(tiles, "money", "Équivalent", function() return d() and d().total and euros(d().total, d().rate) end)
	tile(tiles, "bag", "Achats", function() return d() and d().count and MRP.Number(d().count) end)
	tile(tiles, "users", "Acheteurs", function() return d() and d().players and MRP.Number(#d().players) end)

	local rate = vgui.Create("Panel", frame.Body)
	rate:Dock(TOP)
	rate:SetTall(S(26))
	rate:SetMouseInputEnabled(false)
	rate.Paint = function(_, w, h)
		local r = d() and d().rate or Shop.EurPerGold()
		local who = d() and d().filter and (" - joueur " .. ((d().names or {})[d().filter] or d().filter)) or ""

		MRP.Draw.Text(("Taux : 1 G = %s (mrp_config → Boutique en jeu)%s"):format(euros(1000000, r), who),
			MRP.Font.Small, 0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local views = vgui.Create("MRPTabs", frame.Body)
	views:Dock(TOP)
	views:SetTall(S(44))
	views:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.SM))
	 
	local function fillViews()
		local wait = d() and d().wait and #d().wait or 0

		views:Clear()
		views:AddTab("players", "Par joueur", "users")
		views:AddTab("rows", "Derniers achats", "bag")
		views:AddTab("sales", "Par article", "calendar")
		views:AddTab("wait", wait > 0 and ("Non livrés (%d)"):format(wait) or "Non livrés", "clock")
		views:SetActiveTab(state.view, true)
	end
	fillViews()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local function nameOf(sid)
		local map = d() and d().names or {}
		return map[sid] or sid
	end

	local function row(height, paint, click)
		local r = list:Add("DButton")
		r:SetText("")
		r:SetTall(S(height))
		r:SetCursor(click and "hand" or "arrow")
		r.Paint = function(self, w, h)
			local hov = click and MRP.Motion(self, "hov", self:IsHovered() and 1 or 0) or 0
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
			paint(w, h)
		end
		r.DoClick = function() if click then MRP.Play("Click") click() end end
		return r
	end

	local fill

	local function showPlayer(sid)
		state.filter = sid
		search:SetValue(sid)
		state.view = "rows"
		views:SetActiveTab("rows", true)
		state.loading = true
		fill()
		ask(state.days, state.filter)
	end

	 
	local function refund(r)
		local left = math.max((r.g or 0) - (r.r or 0), 0)

		MRP.Prompt("Rembourser un achat", ("« %s », acheté par %s. Motif : il est écrit au journal, avec votre nom.")
			:format(r.a or "", nameOf(r.sid)), function(motif)
			motif = string.Trim(motif or "")

			if motif == "" then return MRP.Notify("Le motif est obligatoire.", "warning") end

			MRP.Confirm(("Rendre %s à %s ?"):format(MRP_Gold.Format(left), nameOf(r.sid)),
				"Le Gold revient au coffre et l'objet est retiré au joueur. La part payée avec du Gold encore "
					.. "bloqué revient bloquée, jusqu'à la même date. Les superadmins connectés sont prévenus.",
				function() gold("rembourser", r.id, motif) end,
				{ confirmLabel = "Rembourser", variant = "danger" })
		end, { placeholder = "Ex. objet jamais reçu" })
	end

	 
	local function actions(r)
		local data = state.data or {}
		local can = data.can or {}
		local choices, run = {}, {}

		local function add(label, icon, fn)
			choices[#choices + 1] = { label = label, icon = icon }
			run[#choices] = fn
		end

		if r.id and r.e == "paye" and can.relivrer then
			add("Relivrer maintenant", "refresh", function() gold("relivrer", r.id) end)
		end

		if r.id and r.e ~= "rembourse" and can.rembourser then
			add("Rembourser au coffre…", "trash", function() refund(r) end)
		end

		if data.filter ~= r.sid then
			add(("Tous les achats de %s"):format(nameOf(r.sid)), "user", function() showPlayer(r.sid) end)
		end

		if #choices == 0 then return end

		local sub = r.id and ("Achat n° %d - %s"):format(r.id, MRP_Gold.Format(r.g or 0))
			or "Hors registre : l'Ultra de saison, ou un achat d'avant le 16/10/2026."

		MRP.Choose(r.a or "Achat", choices, function(i) if run[i] then run[i]() end end, { subtitle = sub })
	end

	local function registryDown()
		local e = list:Add("MRPEmptyState")
		e:SetIcon("warning") e:SetTitle("Registre des achats indisponible")
		e:SetDescription(state.data and state.data.registryError and ("Lecture impossible : " .. state.data.registryError)
			or "Pas de réponse du serveur.") e:SetTall(S(240))
	end

	fill = function()
		list:Clear()

		local data = state.data

		if state.loading then
			local e = list:Add("MRPEmptyState")
			e:SetIcon("refresh") e:SetTitle("Lecture du journal…") e:SetDescription("Les achats arrivent.") e:SetTall(S(240))
			return
		end

		if not data or data.error then
			local e = list:Add("MRPEmptyState")
			e:SetIcon("warning") e:SetTitle("Registre indisponible")
			e:SetDescription(data and data.error or "Pas de réponse du serveur.") e:SetTall(S(240))
			return
		end

		local pad = S(MRP.Space.MD)

		if state.view == "players" then
			if #data.players == 0 then
				local e = list:Add("MRPEmptyState")
				e:SetIcon("bag") e:SetTitle("Aucun achat sur cette période") e:SetDescription("Essayez une période plus longue.") e:SetTall(S(240))
				return
			end

			for i, p in ipairs(data.players) do
				row(56, function(w, h)
					MRP.Draw.Text(("%d"):format(i), MRP.Font.BodyStrong, pad, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(nameOf(p.sid), MRP.Font.BodyStrong, w * 0.34), MRP.Font.BodyStrong,
						pad + S(44), h / 2 - S(9), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(p.sid .. " - dernier achat le " .. os.date("%d/%m/%Y", p.last), MRP.Font.Small,
						pad + S(44), h / 2 + S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(("%d achat(s)"):format(p.n), MRP.Font.Body, w * 0.56, h / 2, MRP.Color.TextSoft,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP_Gold.Format(p.g), MRP.Font.BodyStrong, w * 0.82, h / 2, MRP.Color.Text,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(euros(p.g, data.rate), MRP.Font.BodyStrong, w - pad, h / 2, MRP.Color.Success,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end, function()
					 
					showPlayer(p.sid)
				end)
			end
		elseif state.view == "rows" then
			if #data.rows == 0 then
				local e = list:Add("MRPEmptyState")
				e:SetIcon("bag") e:SetTitle("Aucun achat sur cette période") e:SetDescription("Essayez une période plus longue.") e:SetTall(S(240))
				return
			end

			for _, r in ipairs(data.rows) do
				local state_ = r.id and { stateOf(r) } or nil

				row(56, function(w, h)
					MRP.Draw.Text(os.date("%d/%m %H:%M", r.ts), MRP.Font.Small, pad, h / 2, MRP.Color.TextMuted,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(nameOf(r.sid), MRP.Font.BodyStrong, w * 0.2), MRP.Font.BodyStrong,
						pad + S(110), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(r.a, MRP.Font.Body, w * 0.27), MRP.Font.Body, w * 0.33, h / 2 - S(9),
						MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(r.o, MRP.Font.Small, w * 0.33, h / 2 + S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					if state_ and state_[1] then pill(w * 0.61, h / 2, state_[1], state_[2], state_[3]) end

					MRP.Draw.Text(MRP_Gold.Format(r.g), MRP.Font.BodyStrong, w * 0.82, h / 2, MRP.Color.Text,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(euros(r.g, data.rate), MRP.Font.BodyStrong, w - pad, h / 2, MRP.Color.Success,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end, function() actions(r) end)
			end

			if #data.rows >= 300 then
				local note = list:Add("MRPLabel")
				note:SetRole("Small") note:SetColor(MRP.Color.TextMuted) note:SetAutoHeight(true)
				note:SetText("Les 300 derniers achats seulement : choisissez un joueur pour voir tout son historique.")
			end
		elseif state.view == "sales" then
			if not data.sales then return registryDown() end

			if #data.sales == 0 then
				local e = list:Add("MRPEmptyState")
				e:SetIcon("calendar") e:SetTitle("Aucune vente sur cette période")
				e:SetDescription("Les ventes viennent du registre des achats, tenu depuis le 16/10/2026.") e:SetTall(S(240))
				return
			end

			 
			local days, byDay = {}, {}

			for _, r in ipairs(data.sales) do
				local day = byDay[r.d]

				if not day then
					day = { d = r.d, n = 0, g = 0, items = {} }
					byDay[r.d] = day
					days[#days + 1] = day
				end

				day.n, day.g = day.n + r.n, day.g + r.g
				day.items[#day.items + 1] = r
			end

			for _, day in ipairs(days) do
				local head = list:Add("Panel")
				head:SetTall(S(40))
				head:SetMouseInputEnabled(false)
				head.Paint = function(_, w, h)
					MRP.Draw.Text(MRP.Upper(dayLabel(day.d)), MRP.Font.Label, 0, h - S(10), MRP.Color.TextMuted,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
					MRP.Draw.Text(("%d vente(s) - %s - %s"):format(day.n, MRP_Gold.Format(day.g), euros(day.g, data.rate)),
						MRP.Font.Small, w, h - S(10), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
				end

				for _, r in ipairs(day.items) do
					row(56, function(w, h)
						MRP.Draw.Text(MRP.Truncate(r.a or "", MRP.Font.BodyStrong, w * 0.5), MRP.Font.BodyStrong, pad, h / 2 - S(9),
							MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						MRP.Draw.Text(r.o or "", MRP.Font.Small, pad, h / 2 + S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						MRP.Draw.Text(("× %d"):format(r.n), MRP.Font.Body, w * 0.6, h / 2, MRP.Color.TextSoft,
							TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						MRP.Draw.Text(MRP_Gold.Format(r.g), MRP.Font.BodyStrong, w * 0.82, h / 2, MRP.Color.Text,
							TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						MRP.Draw.Text(euros(r.g, data.rate), MRP.Font.BodyStrong, w - pad, h / 2, MRP.Color.Success,
							TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					end)
				end
			end

			local note = list:Add("MRPLabel")
			note:SetRole("Small") note:SetColor(MRP.Color.TextMuted) note:SetAutoHeight(true)
			note:DockMargin(0, S(MRP.Space.SM), 0, 0)
			note:SetText("Remboursements déduits. Le registre des achats est tenu depuis le 16/10/2026 : "
				.. "les achats plus anciens et l'Ultra de saison n'y figurent pas.")
		else
			if not data.wait then return registryDown() end

			if #data.wait == 0 then
				local e = list:Add("MRPEmptyState")
				e:SetIcon("success") e:SetTitle("Tout est livré")
				e:SetDescription("Un achat payé mais pas livré apparaît ici. Il est retenté à la connexion du joueur ; "
					.. "au troisième échec, il est remboursé au coffre tout seul.") e:SetTall(S(240))
				return
			end

			for _, r in ipairs(data.wait) do
				local line = row(64, function(w, h)
					MRP.Draw.Text(os.date("%d/%m %H:%M", r.ts), MRP.Font.Small, pad, h / 2, MRP.Color.TextMuted,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(nameOf(r.sid), MRP.Font.BodyStrong, w * 0.2), MRP.Font.BodyStrong,
						pad + S(110), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(r.a or "", MRP.Font.Body, w * 0.27), MRP.Font.Body, w * 0.33, h / 2 - S(9),
						MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(("%s - %d essai(s) raté(s)"):format(r.o or "", r.k or 0), MRP.Font.Small, w * 0.33, h / 2 + S(11),
						(r.k or 0) > 0 and MRP.Color.Warning or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP_Gold.Format(r.g), MRP.Font.BodyStrong, w * 0.72, h / 2, MRP.Color.Text,
						TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end, function() actions({ id = r.id, sid = r.sid, a = r.a, g = r.g, r = 0, e = "paye" }) end)

				if data.can and data.can.relivrer then
					local b = vgui.Create("MRPButton", line)
					b:SetVariant("secondary")
					b:SetButtonSize("sm")
					b:SetIcon("refresh")
					b:SetLabel("Relivrer")
					b:SizeToLabel(MRP.Space.SM)
					line.PerformLayout = function(_, w, h)
						b:SetPos(w - b:GetWide() - pad, (h - b:GetTall()) / 2)
					end
					b.DoClick = function()
						MRP.Play("Click")
						b:SetLabel("Livraison…")
						b:SetEnabled(false)
						gold("relivrer", r.id)
					end
				end
			end
		end
	end

	local function load()
		state.loading = true
		fill()
		ask(state.days, state.filter)
	end

	periods.OnTabChanged = function(_, id)
		for _, p in ipairs(PERIODS) do if p[1] == id then state.days = p[3] end end
		load()
	end

	views.OnTabChanged = function(_, id)
		state.view = id
		fill()
	end

	search.OnEnter = function(self)
		state.filter = string.Trim(self:GetValue() or "")
		load()
	end

	refresh.DoClick = function()
		state.filter = string.Trim(search:GetValue() or "")
		load()
	end

	 
	local function fillRestore()
		local data = state.data or {}
		local show = data.filter ~= nil and data.can ~= nil and data.can.restaurer == true

		restore:SetVisible(show)
		restore:SetEnabled(show and data.online == true)
		restore:SetLabel(data.online and "Restaurer ses achats" or "Restaurer : joueur hors ligne")
		restore:SizeToLabel(MRP.Space.MD)
		bar:InvalidateLayout()
	end

	restore.DoClick = function()
		local sid = state.data and state.data.filter
		if not sid then return end

		MRP.Play("Click")
		MRP.Confirm(("Restaurer les achats de %s ?"):format(nameOf(sid)),
			"Après une perte de données : tout ce qu'il a acheté en Gold et qui lui a été livré lui est remis, "
				.. "sans rien débiter ni rembourser. Ce qu'il a encore n'est pas doublé. Les consommables "
				.. "(bons, préparations, versements à une cagnotte) et l'Ultra de saison ne sont pas remis.",
			function()
				restore:SetEnabled(false)
				restore:SetLabel("Restauration…")
				gold("restaurer", sid)
			end,
			{ confirmLabel = "Restaurer" })
	end

	net.Receive("mrp_shop.Ledger", function()
		local data = MRP.Net.ReadTable(200000)
		if not IsValid(frame) then return end

		state.data = data or { error = "Réponse illisible." }
		state.loading = false
		fillViews()
		fillRestore()
		fill()
	end)

	load()
end

