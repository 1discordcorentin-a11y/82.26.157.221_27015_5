-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_ui.lua












local Cfg = AptInst.Cfg
local C = AptInst.Config

local function send(action, args)
	net.Start("AptInst.Action")
	MRP.Net.WriteString(action, 16)
	MRP.Net.WriteTable(args or {})
	net.SendToServer()
end
AptInst.Send = send

 
local function scroller(parent)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	return column, scroll
end

local function hint(column, text, color)
	local l = column:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(color or MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	return l
end

local function empty(column, icon, title, desc)
	local e = column:Add("MRPEmptyState")
	e:SetIcon(icon)
	e:SetTitle(title)
	e:SetDescription(desc)
	return e
end






local function actionRow(column, opts)
	local row = column:Add("MRPPanel")
	row:SetVariant("surface")
	row:SetRadius(MRP.Radius.MD)
	row:SetTall(MRP.S(64))

	local btn
	if opts.button then
		btn = vgui.Create("MRPButton", row)
		btn:SetButtonSize("sm")
		btn:SetVariant(opts.variant or "secondary")
		btn:SetLabel(opts.button)
		btn:SetIcon(opts.buttonIcon)
		btn:SizeToLabel()
		btn.DoClick = opts.onClick
	end

	row.PerformLayout = function(self, w, h)
		if IsValid(btn) then
			btn:SetPos(w - btn:GetWide() - MRP.S(MRP.Space.SM), (h - btn:GetTall()) / 2)
		end
	end

	row.PaintOver = function(self, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local x = pad

		if opts.icon then
			local size = MRP.S(22)
			MRP.Icon(opts.icon, x, (h - size) / 2, size, opts.iconColor or MRP.Color.TextSoft)
			x = x + size + MRP.S(MRP.Space.SM)
		end

		local room = w - x - pad - (IsValid(btn) and btn:GetWide() + MRP.S(MRP.Space.SM) or 0)
		local titleFont, subFont = MRP.Font.BodyStrong, MRP.Font.Small

		if opts.subtitle then
			MRP.Draw.Text(MRP.Truncate(opts.title, titleFont, room), titleFont, x, h / 2 - MRP.S(1),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(opts.subtitle, subFont, room), subFont, x, h / 2 + MRP.S(2),
				opts.subtitleColor or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		else
			MRP.Draw.Text(MRP.Truncate(opts.title, titleFont, room), titleFont, x, h / 2,
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	return row, btn
end

local function footer(parent)
	local bar = vgui.Create("MRPRow", parent)
	bar:Dock(BOTTOM)
	bar:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	bar:SetGap(MRP.Space.SM)
	bar:SetAlign("right")
	return bar
end

local function footerButton(bar, label, icon, variant, onClick)
	local b = bar:Add("MRPButton")
	b:SetVariant(variant or "primary")
	b:SetLabel(label)
	b:SetIcon(icon)
	b:SizeToLabel()
	b.DoClick = onClick
	return b
end

 
AptInst.UI = {
	scroller = scroller, hint = hint, empty = empty, actionRow = actionRow,
	footer = footer, footerButton = footerButton,
}

 
local frame, state
local Pages = {}

local function closeMenu()
	if IsValid(frame) then frame:Close() end
end

 
function Pages.here(parent, data)
	local here = data.inside

	if here.tour then
		local bar = footer(parent)
		footerButton(bar, "Terminer la visite", "logout", "secondary", function()
			send("leave")
			closeMenu()
		end)
		local column = scroller(parent)
		empty(column, "eye", "Visite de " .. AptInst.StyleName(here.tour),
			"Faites le tour : vous serez ramené devant l'interphone à la fin du temps, et la boutique se rouvrira sur cet appartement.")
		return
	end

	local bar = footer(parent)
	footerButton(bar, "Sortir", "logout", "secondary", function()
		send("leave")
		closeMenu()
	end)

	local column = scroller(parent)
	local title = column:Add("MRPSectionTitle")
	title:SetText("Présents")

	if #here.occupants == 0 then
		empty(column, "users", "Personne d'autre ici",
			here.isOwner and "Vos invités apparaîtront ici. Vous pourrez les raccompagner à la sortie."
			or "Vous êtes seul dans l'appartement.")
		return
	end

	for _, o in ipairs(here.occupants) do
		actionRow(column, {
			icon = "user", title = o.name,
			button = here.isOwner and "Raccompagner" or nil, buttonIcon = "logout", variant = "ghost",
			onClick = function() send("kick", { sid = o.sid }) end,
		})
	end
end

local function statusCard(column, data)
	local canEnter = data.near and not data.inside and not data.blocked
	local subtitle, subColor

	if data.inside then
		subtitle = data.active and "Ouvert en ce moment" or "Fermé"
	elseif data.blocked then
		subtitle, subColor = data.blocked, MRP.Color.Warning
	elseif not data.near then
		subtitle = "Rendez-vous à un interphone pour entrer."
	else
		subtitle = data.active and "Ouvert en ce moment" or "Fermé, il s'ouvrira à votre arrivée"
	end

	actionRow(column, {
		icon = "home", iconColor = data.active and MRP.Color.Success or MRP.Color.TextSoft,
		title = ("%s (%s)"):format(AptInst.StyleName(data.style), string.lower(AptInst.StyleKind(data.style))),
		subtitle = subtitle, subtitleColor = subColor,
		button = canEnter and "Entrer" or nil, buttonIcon = "key", variant = "primary",
		onClick = function()
			send("enter")
			closeMenu()
		end,
	})
end








local function walletValue()
	local ply = LocalPlayer()
	if MRP_HUD and MRP_HUD.Source and MRP_HUD.Source.Wallet then return MRP_HUD.Source.Wallet(ply) end
	return ply.getDarkRPVar and ply:getDarkRPVar("money") or nil
end

local function bankValue()
	local ply = LocalPlayer()
	if MRP_HUD and MRP_HUD.Source and MRP_HUD.Source.Bank then return MRP_HUD.Source.Bank(ply) end
	return nil
end

local function goldValue(field)
	local mine = MRP_Gold and MRP_Gold.Mien and MRP_Gold.Mien()
	if not (mine and mine.ok) then return nil end
	return mine[field] or 0
end

 
local TILES = {
	{ label = "Liquide", icon = "wallet", tone = MRP.Color.Money, read = walletValue, fmt = function(v) return MRP.Money(v) end },
	{ label = "Banque", icon = "bank", tone = MRP.Color.Money, read = bankValue, fmt = function(v) return MRP.Money(v) end },
	{ label = "Gold en poche", icon = "gold", tone = MRP.Color.Rarity[5], read = function() return goldValue("poche") end,
		fmt = function(v) return AptInst.FormatPrice(v):gsub("Gratuit", "0 G") end },
	{ label = "Gold au coffre", icon = "gold", tone = MRP.Color.Rarity[5], read = function() return goldValue("coffre") end,
		fmt = function(v) return AptInst.FormatPrice(v):gsub("Gratuit", "0 G") end },
}

local function balances(column)
	if MRP_Gold and MRP_Gold.DemanderSiVide then MRP_Gold.DemanderSiVide() end

	local grid = column:Add("MRPGrid")
	grid:SetMinColumn(150)
	grid:SetGap(MRP.Space.XS)

	for _, t in ipairs(TILES) do
		local tile = grid:Add("MRPPanel")
		tile:SetVariant("surface")
		tile:SetRadius(MRP.Radius.MD)
		tile:SetTall(MRP.S(62))
		tile.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.SM)
			local is = MRP.S(18)
			MRP.Icon(t.icon, pad, pad, is, t.tone)
			MRP.Draw.Text(t.label, MRP.Font.Caption, pad + is + MRP.S(MRP.Space.XS), pad + is / 2,
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local v = t.read()
			local text = v and t.fmt(v) or "…"
			MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Title, w - pad * 2), MRP.Font.Title,
				pad, h - pad, t.tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end

	hint(column, "Un achat se paie en Gold : le coffre d'abord, la poche s'il ne suffit pas.", MRP.Color.TextSoft)
end
AptInst.UI.balances = balances

local function confirmBuy(s, e, data)
	if e.vip and not data.vipRank then
		return MRP.Notify("Cet appartement est réservé aux VIP.", "warning")
	end
	if not data.near then
		return MRP.Notify("Rendez-vous à un interphone pour acheter.", "warning")
	end

	local name = AptInst.StyleName(s.id)
	MRP.Confirm("Acheter un appartement",
		("%s (%s), pour %s.\n\nPayé depuis votre coffre de Gold, ou depuis votre poche si le coffre ne suffit pas. L'appartement est à vous pour toujours%s.")
			:format(name, string.lower(s.kind), AptInst.FormatPrice(e.price),
				e.vip and " ; réservé aux VIP, il ne s'ouvre que tant que vous l'êtes" or ""),
		function() send("buy", { style = s.id, price = e.price }) end,
		{ confirmLabel = e.price > 0 and "Payer " .. AptInst.FormatPrice(e.price) or "Prendre" })
end

 
local shopSel  

local function ownedCards(column, data, mine)
	local owned = data.owned or {}
	local title = column:Add("MRPSectionTitle")
	title:SetText(data.moderator and "Tous les appartements (modération)" or "Vos appartements")
	hint(column, data.active
		and "Changer d'appartement reconstruit celui qui est ouvert : ceux qui s'y trouvent sont replacés à l'entrée, et les objets posés disparaissent."
		or "Choisissez celui qui s'ouvre quand vous entrez.")

	local grid = column:Add("MRPGrid")
	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.SM)

	for _, s in ipairs(mine) do
		local locked = owned[s.id] == "locked"
		local current = s.id == data.style
		local card = grid:Add("AptPhotoCard")
		card:SetStyle(s.id)
		card:SetTitle(AptInst.StyleName(s.id))
		card:SetSelected(current)
		card:SetMuted(locked)
		if locked then
			card:SetIcon("lock")
			card:SetMeta("VIP requis", MRP.Color.Rarity[5])
		elseif current then
			card:SetIcon("key")
			card:SetMeta("S'ouvre à l'entrée", MRP.Brand.Peach)
		else
			card:SetMeta(s.kind)
		end
		card.DoClick = function()
			if current then return end
			if locked then
				return MRP.Notify("Cet appartement se rouvrira quand vous serez de nouveau VIP.", "warning")
			end
			if data.active then
				MRP.Confirm("Changer d'appartement",
					("Votre appartement ouvert va être remplacé par « %s ». Ceux qui s'y trouvent sont replacés à l'entrée, et tout ce qui y a été posé disparaît.")
						:format(AptInst.StyleName(s.id)),
					function() send("style", { style = s.id }) end,
					{ confirmLabel = "Changer" })
			else
				send("style", { style = s.id })
			end
		end
	end
end

 
local function showcaseOpts(it, data, readyAt)
	local s, e = it.s, it.e
	local closed = e.vip and not data.vipRank
	local wait = math.max(0, math.ceil(readyAt - RealTime()))
	local canAct = data.near and not data.inside

	local note, noteColor
	if data.inside then
		note = "Sortez de l'appartement pour visiter ou acheter."
	elseif not data.near then
		note, noteColor = "Rendez-vous à un interphone pour visiter ou acheter.", MRP.Color.Warning
	elseif data.blocked then
		note, noteColor = data.blocked, MRP.Color.Warning
	elseif closed then
		note = "Réservé aux rangs VIP. La visite, elle, est ouverte à tous."
	elseif data.tour then
		note = ("Visite libre de %d secondes, puis retour à l'interphone."):format(Cfg.TourDuration())
	end

	return {
		style = s.id,
		name = AptInst.StyleName(s.id),
		kind = s.kind,
		desc = AptInst.StyleDesc(s.id),
		vip = e.vip,
		price = AptInst.FormatPrice(e.price),
		note = note, noteColor = noteColor,
		buyLabel = closed and "Réservé VIP" or (e.price > 0 and "Acheter" or "Prendre"),
		canBuy = canAct and not closed and not data.buying,
		onBuy = function() confirmBuy(s, e, data) end,
		visitLabel = data.tour and (wait > 0 and ("Visiter dans %d s"):format(wait) or "Visiter") or nil,
		canVisit = data.tour and canAct and not data.blocked and wait == 0,
		onVisit = function()
			send("tour", { style = s.id })
			closeMenu()
		end,
	}
end

function Pages.home(parent, data)
	local column = scroller(parent)
	local owned = data.owned or {}

	if data.vip then
		statusCard(column, data)
	elseif data.ownsAny then
		hint(column, "Vos appartements sont réservés aux VIP : ils se rouvriront avec votre rang.", MRP.Color.Warning)
	end

	 
	local mine = {}
	for _, s in ipairs(C.Styles) do
		if owned[s.id] then mine[#mine + 1] = s end
	end
	if #mine > 0 then ownedCards(column, data, mine) end

	 
	local shop = {}
	for _, s in ipairs(C.Styles) do
		local e = AptInst.StyleEntry(s.id)
		if e and e.sale and not owned[s.id] then shop[#shop + 1] = { s = s, e = e } end
	end

	if #shop == 0 and data.ownsAny then return end

	 
	table.sort(shop, function(a, b)
		if a.e.price ~= b.e.price then return a.e.price < b.e.price end
		return a.s.name < b.s.name
	end)

	local title = column:Add("MRPSectionTitle")
	title:SetText("À vendre")

	local text = Cfg.ShopText()
	if text ~= "" then hint(column, text) end

	balances(column)

	if #shop == 0 then
		empty(column, "home", "Rien à vendre pour le moment", "Les appartements reviendront en vente bientôt.")
		return
	end

	 
	 
	local byId = {}
	for _, it in ipairs(shop) do byId[it.s.id] = it end
	local sel = byId[data.focus or ""] or byId[shopSel or ""] or shop[1]
	shopSel = sel.s.id

	local readyAt = RealTime() + (data.tourWait or 0)
	local show = column:Add("AptShowcase")
	show:Setup(showcaseOpts(sel, data, readyAt))

	 
	local lastWait = math.ceil(readyAt - RealTime())
	show.Think = function(self)
		local w = math.max(0, math.ceil(readyAt - RealTime()))
		if w ~= lastWait then
			lastWait = w
			self:Setup(showcaseOpts(sel, data, readyAt))
		end
	end

	if #shop > 1 then
		local grid = column:Add("MRPGrid")
		grid:SetMinColumn(170)
		grid:SetGap(MRP.Space.SM)

		local cards = {}
		for _, it in ipairs(shop) do
			local s, e = it.s, it.e
			local card = grid:Add("AptPhotoCard")
			card:SetStyle(s.id)
			card:SetTitle(AptInst.StyleName(s.id))
			card:SetSelected(it == sel)
			card:SetMuted(e.vip and not data.vipRank)
			if e.vip then
				card:SetIcon("vip")
				card:SetMeta(AptInst.FormatPrice(e.price), MRP.Color.Rarity[5])
			else
				card:SetMeta(AptInst.FormatPrice(e.price))
			end
			cards[it] = card
			card.DoClick = function()
				if sel == it then return end
				sel, shopSel = it, s.id
				for other, c in pairs(cards) do c:SetSelected(other == it) end
				show:Setup(showcaseOpts(sel, data, readyAt))
			end
		end
	end

end

 
function Pages.access(parent, data)
	local max = Cfg.MaxAllowed()
	local count = #data.allowed

	local listed = {}
	for _, a in ipairs(data.allowed) do listed[a.sid] = true end

	local candidates = {}
	for _, p in ipairs(player.GetHumans()) do
		if p ~= LocalPlayer() and not listed[p:SteamID64()] then
			candidates[#candidates + 1] = { label = p:Nick(), data = p:SteamID64(), icon = "user" }
		end
	end
	table.sort(candidates, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

	local bar = footer(parent)
	local add = footerButton(bar, "Ajouter un joueur", "plus", "primary", function()
		MRP.Choose("Donner un accès permanent", candidates, function(_, _, sid)
			send("allow", { sid = sid, allow = true })
		end, { subtitle = "Il entrera chez vous sans sonner." })
	end)
	add:SetEnabled(count < max and #candidates > 0)

	local column = scroller(parent)
	local title = column:Add("MRPSectionTitle")
	title:SetText(("Accès permanents (%d sur %d)"):format(count, max))
	hint(column, "Ces joueurs entrent chez vous sans sonner, tant que vous êtes connecté. Les autres sonnent, et vous décidez.")

	if count == 0 then
		empty(column, "key", "Aucun accès donné", "Ajoutez un joueur connecté pour qu'il puisse entrer librement.")
		return
	end

	table.sort(data.allowed, function(a, b)
		if (a.name ~= nil) ~= (b.name ~= nil) then return a.name ~= nil end
		return string.lower(a.name or a.sid) < string.lower(b.name or b.sid)
	end)

	for _, a in ipairs(data.allowed) do
		actionRow(column, {
			icon = "user", iconColor = a.name and MRP.Color.Success or MRP.Color.TextMuted,
			title = a.name or "Joueur hors ligne",
			subtitle = a.name and "Connecté" or a.sid,
			button = "Retirer", buttonIcon = "trash", variant = "ghost",
			onClick = function() send("allow", { sid = a.sid, allow = false }) end,
		})
	end
end

 
function Pages.residents(parent, data)
	local column = scroller(parent)
	local act = data.near and not data.inside

	if not data.near and not data.inside then
		hint(column, "Rendez-vous à un interphone pour entrer ou sonner.", MRP.Color.Warning)
	elseif data.blocked and act then
		hint(column, data.blocked, MRP.Color.Warning)
	end

	if #data.owners == 0 then
		empty(column, "users", "Aucun résident connecté", "Personne ne peut vous ouvrir pour le moment.")
		return
	end

	table.sort(data.owners, function(a, b) return string.lower(a.name) < string.lower(b.name) end)

	for _, o in ipairs(data.owners) do
		local label, icon, variant, action
		if act and not data.blocked then
			if o.canEnter then
				label, icon, variant, action = "Entrer", "key", "primary", function()
					send("visit", { sid = o.sid })
					closeMenu()
				end
			else
				label, icon, variant, action = "Sonner", "bell", "secondary", function()
					send("ring", { sid = o.sid })
				end
			end
		end

		actionRow(column, {
			icon = "home", iconColor = o.active and MRP.Color.Success or MRP.Color.TextSoft,
			title = o.name,
			subtitle = (o.active and "Appartement ouvert" or "Appartement fermé")
				.. (o.canEnter and ", vous avez un accès" or ""),
			button = label, buttonIcon = icon, variant = variant, onClick = action,
		})
	end
end

 
local function tabsFor(data)
	local list = {}
	if data.inside and data.inside.tour then
		return { { "here", "Visite", "eye" } }
	end
	if data.inside then
		list[#list + 1] = { "here", data.inside.isOwner and "Chez vous" or "Ici", "users" }
	end
	list[#list + 1] = { "home", "Appartements", "home" }
	if data.ownsAny then list[#list + 1] = { "access", "Accès", "key" } end
	list[#list + 1] = { "residents", "Résidents", "bell" }
	return list
end

local function subtitleFor(data)
	if data.inside and data.inside.tour then return "Visite de " .. AptInst.StyleName(data.inside.tour) end
	if data.inside then
		return data.inside.isOwner and "Vous êtes chez vous"
			or ("Vous êtes chez " .. (data.inside.owner or "?"))
	end
	if data.vip and data.style then return "Appartement " .. AptInst.StyleName(data.style) end
	return "Interphone et boutique"
end

local function build(data)
	state = data
	local first = not IsValid(frame)

	if first then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("home")
		frame:SetResponsiveSize(0.5, 0.8, 640, 560, 1040, 940)
	end

	frame:SetTitle(Cfg.ResidenceName())
	frame:SetSubtitle(subtitleFor(data))

	 
	 
	local keep = IsValid(frame.AptTabs) and frame.AptTabs:GetActiveTab() or nil
	if IsValid(frame.AptTabs) then frame.AptTabs:Remove() end
	if IsValid(frame.AptPage) then frame.AptPage:Remove() end

	local tabs = vgui.Create("MRPTabs", frame.Body)
	tabs:Dock(TOP)
	frame.AptTabs = tabs

	local page = vgui.Create("Panel", frame.Body)
	page:Dock(FILL)
	page:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	frame.AptPage = page

	local ids = {}
	for _, t in ipairs(tabsFor(data)) do
		tabs:AddTab(t[1], t[2], t[3])
		ids[t[1]] = true
	end

	local function show(id)
		page:Clear()
		if Pages[id] then Pages[id](page, state) end
	end

	tabs.OnTabChanged = function(_, id) show(id) end
	if keep and ids[keep] then tabs:SetActiveTab(keep, true) end
	show(tabs:GetActiveTab())

	if first then frame:Open() end
end

net.Receive("AptInst.Menu", function()
	local data = MRP.Net.ReadTable()
	if not istable(data) then return end
	data.owners = data.owners or {}
	data.allowed = data.allowed or {}
	if data.inside then data.inside.occupants = data.inside.occupants or {} end
	build(data)
end)

 






net.Receive("AptInst.Wardrobe", function()
	MRP.Choose("Dressing", {
		{ label = "Mon dressing : mes pièces premium", data = "dressing", icon = "sparkle" },
		{ label = "Boutique Ultra de la ville", data = "ultra", icon = "bag" },
	}, function(_, _, what) send("wardrobe_open", { what = what }) end,
	{ subtitle = "Se changer parmi ses pièces premium, gratuitement, ou passer à la boutique réservée aux Ultra." })
end)

 
 
hook.Add("MRP.SettingChanged", "AptInst.Menu", function(addon)
	if addon == AptInst.SettingsID and IsValid(frame) and state then build(state) end
end)

 
MRP.Sync.OnChange(AptInst.CATALOG, "AptInst.Menu", function()
	if IsValid(frame) and state then build(state) end
end)
hook.Add("MRP.Gold.Synced", "AptInst.Menu", function()
	if IsValid(frame) and state then build(state) end
end)

 





local function priceText(ug)
	ug = math.floor(tonumber(ug) or 0)
	if ug <= 0 then return "0" end
	return (AptInst.FormatPrice(ug):gsub("%s*G$", ""))
end

 
local function parsePrice(text)
	text = string.Trim(tostring(text or ""))
	local n = tonumber((text:gsub(",", ".")))
	if text == "" or n == 0 then return 0 end
	if MRP_Gold and MRP_Gold.Parse then return MRP_Gold.Parse(text) end
	return n and n > 0 and math.floor(n * 1000000) or nil
end

local editor

function AptInst.OpenCatalogEditor()
	if IsValid(editor) then editor:Close() end

	local f = vgui.Create("MRPFrame")
	editor = f
	f:SetTitle("Catalogue des appartements")
	f:SetSubtitle("Prix en Gold, vente et réservation VIP")
	f:SetIcon("edit")
	f:SetResponsiveSize(0.5, 0.8, 700, 560, 980, 920)

	local rows = {}

	local bar = footer(f.Body)
	footerButton(bar, "Valeurs de départ", "refresh", "ghost", function()
		for id, r in pairs(rows) do
			local d = AptInst.DefaultEntry(id)
			r.name:SetValue("")
			r.price:SetValue(priceText(d.price))
			r.sale:SetChecked(d.sale, true)
			r.vip:SetChecked(d.vip, true)
		end
		MRP.Notify("Valeurs de départ posées : enregistrez pour les appliquer.", "info")
	end)
	footerButton(bar, "Enregistrer", "check", "primary", function()
		local payload = {}
		for _, s in ipairs(C.Styles) do
			local r = rows[s.id]
			local price = parsePrice(r.price:GetValue())
			if not price then
				return MRP.Notify(("Prix illisible pour %s : écrivez par exemple 8 ou 2,5."):format(s.name), "danger")
			end
			payload[s.id] = {
				sale = r.sale:GetChecked(), vip = r.vip:GetChecked(),
				price = price, name = string.Trim(r.name:GetValue() or ""),
			}
		end
		net.Start("AptInst.CatalogSave")
		MRP.Net.WriteTable(payload)
		net.SendToServer()
		f:Close()
	end)

	local column = scroller(f.Body)
	hint(column, "Un prix à 0 rend l'appartement gratuit. Retirer un appartement de la vente ne l'enlève pas à ceux qui l'ont déjà. Un appartement réservé VIP ne s'achète et ne s'ouvre qu'avec un rang VIP.")

	local catalog = AptInst.Catalog()

	for _, s in ipairs(C.Styles) do
		local e = catalog[s.id]
		local card = column:Add("MRPPanel")
		card:SetVariant("surface")
		card:SetRadius(MRP.Radius.MD)
		card:SetTall(MRP.S(166))

		local r = {}
		r.name = vgui.Create("MRPTextEntry", card)
		r.name:SetPlaceholder("Nom affiché : " .. s.name)
		r.name:SetValue(e.name)

		r.price = vgui.Create("MRPTextEntry", card)
		r.price:SetPlaceholder("Prix")
		r.price:SetSuffix("G")
		r.price:SetValue(priceText(e.price))

		r.sale = vgui.Create("MRPToggle", card)
		r.sale:SetLabel("En vente")
		r.sale:SetChecked(e.sale, true)

		r.vip = vgui.Create("MRPToggle", card)
		r.vip:SetLabel("Réservé VIP")
		r.vip:SetChecked(e.vip, true)

		rows[s.id] = r

		card.PerformLayout = function(_, w, h)
			local pad, gap = MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM)
			local y = pad + MRP.S(30)
			local inner = w - pad * 2
			local nameW = math.floor((inner - gap) * 0.62)
			r.name:SetPos(pad, y)
			r.name:SetWide(nameW)
			r.price:SetPos(pad + nameW + gap, y)
			r.price:SetWide(inner - nameW - gap)
			y = y + r.name:GetTall() + gap
			local half = math.floor((inner - gap * 3) / 2)
			r.sale:SetPos(pad, y)
			r.sale:SetWide(half)
			r.vip:SetPos(pad + half + gap * 3, y)
			r.vip:SetWide(half)
		end

		card.PaintOver = function(_, w)
			local pad = MRP.S(MRP.Space.MD)
			MRP.Draw.Text(s.name, MRP.Font.BodyStrong, pad, pad, MRP.Color.Text)
			MRP.Draw.Text(s.kind .. ", " .. s.id, MRP.Font.Caption, w - pad, pad + MRP.S(4),
				MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
		end
	end

	f:Open()
end

 






local rings = {}

local function layoutRings()
	local y = ScrH() * 0.56
	local gap = MRP.S(MRP.Space.SM)
	for i = #rings, 1, -1 do
		local p = rings[i]
		if IsValid(p) then
			p:SetPos(ScrW() - p:GetWide() - MRP.S(MRP.Space.XL), y)
			y = y - p:GetTall() - gap
		else
			table.remove(rings, i)
		end
	end
end

net.Receive("AptInst.Ring", function()
	local sid = net.ReadString()
	local name = MRP.Net.ReadString(64)
	local timeout = math.Clamp(net.ReadFloat(), 1, 300)

	for i = #rings, 1, -1 do
		if IsValid(rings[i]) and rings[i].AptSID == sid then rings[i]:Remove() end
	end

	local die = CurTime() + timeout
	local p = vgui.Create("Panel")
	p.AptSID = sid
	p:SetSize(MRP.S(400), MRP.S(142))
	p:SetZPos(30000)

	local function reply(ok)
		send("ringreply", { sid = sid, accept = ok })
		if IsValid(p) then p:Remove() end
		timer.Simple(0, layoutRings)
	end

	local yes = vgui.Create("MRPButton", p)
	yes:SetButtonSize("sm")
	yes:SetVariant("success")
	yes:SetLabel("Ouvrir")
	yes:SetIcon("unlock")
	yes:SizeToLabel()
	yes.DoClick = function() reply(true) end

	local no = vgui.Create("MRPButton", p)
	no:SetButtonSize("sm")
	no:SetVariant("ghost")
	no:SetLabel("Refuser")
	no:SizeToLabel()
	no.DoClick = function() reply(false) end

	p.PerformLayout = function(self, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local by = h - pad - yes:GetTall() - MRP.S(4)
		no:SetPos(w - pad - no:GetWide(), by)
		yes:SetPos(w - pad - no:GetWide() - MRP.S(MRP.Space.XS) - yes:GetWide(), by)
	end

	p.Paint = function(self, w, h)
		local r = MRP.S(MRP.Radius.LG)
		local pad = MRP.S(MRP.Space.MD)
		local frac = math.Clamp((die - CurTime()) / timeout, 0, 1)

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayBg)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

		local icon = MRP.S(22)
		MRP.Icon("bell", pad, pad + MRP.S(2), icon, MRP.Color.OverlayText)
		MRP.Draw.Text("On sonne chez vous", MRP.Font.Title, pad + icon + MRP.S(MRP.Space.XS), pad,
			MRP.Color.OverlayText)
		local who = name .. " attend à l'interphone"
		MRP.Draw.Text(MRP.Truncate(who, MRP.Font.Small, w - pad * 2), MRP.Font.Small, pad, pad + MRP.S(32),
			MRP.Color.OverlaySoft)

		 
		local room = yes:GetPos() - pad - MRP.S(MRP.Space.XS)
		MRP.Draw.Text(MRP.Truncate("Maintenez {touche:+menu_context} pour cliquer", MRP.Font.Caption, room), MRP.Font.Caption,
			pad, select(2, yes:GetPos()) + yes:GetTall() / 2, MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		 
		MRP.Draw.Clip(0, 0, w, h, r, MRP.Draw.Box, 0, h - MRP.S(4), w * frac, MRP.S(4), MRP.Color.OverlayText)
	end

	p.Think = function(self)
		if CurTime() > die then
			self:Remove()
			timer.Simple(0, layoutRings)
		end
	end

	rings[#rings + 1] = p
	layoutRings()
	p:MRPFadeIn()

	MRP.Notify({ title = Cfg.ResidenceName(), text = name .. " sonne à votre interphone.", kind = "brand", icon = "bell" })
end)

 
 
 
 
local function blockInside(ply)
	if ply == LocalPlayer() and AptInst.CurrentShell() and Cfg.BlockEntities() then
		return false, false, "Impossible dans un appartement."
	end
end

for _, name in ipairs({ "canBuyCustomEntity", "canBuyShipment", "canBuyPistol", "canBuyVehicle", "canBuyAmmo" }) do
	hook.Add(name, "AptInst.Inside", blockInside)
end

