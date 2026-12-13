-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_counter.lua

















local NET = MRP_Bank.NET

local Counter = {}
MRP_Bank.CounterUI = Counter

local function S(n) return MRP.S(n) end

 
local function add(parent, class)
	if parent.GetCanvas then return parent:Add(class) end

	return vgui.Create(class, parent)
end

local function send(tbl) MRP_Bank.Send(tbl) end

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

local function frame(title, subtitle)
	if IsValid(Counter.Frame) then Counter.Frame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(title)
	f:SetSubtitle(subtitle)
	f:SetResponsiveSize(0.42, 0.86, 560, 520, 820, 960)
	f:Open()

	Counter.Frame = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.XS)

	return f, body
end








local Draw = MRP.Draw

 
local function cardFrame(title, subtitle)
	local f, scroll = frame(title, subtitle)

	local column = add(scroll, "MRPColumn")
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	return f, column
end

local function card(parent, icon, title, sub, tag, tone, iconCol)
	local c = parent:Add("MRPCard")
	c:SetHeading(icon, title, sub, tag, tone, iconCol)

	return c, c:Body()
end

local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

 
local function stat(parent, caption, value, color)
	local p = parent:Add("MRPPanel")
	p:SetVariant("sunken")
	p:SetRadius(MRP.Radius.MD)
	p:SetTall(S(80))
	p.PaintOver = function(_, w, h)
		local pad = S(MRP.Space.MD)

		Draw.Text(MRP.Truncate(MRP.Upper(caption), MRP.Font.Micro, w - pad * 2), MRP.Font.Micro,
			pad, pad, MRP.Color.TextMuted)
		Draw.Text(MRP.Truncate(value, MRP.Font.MoneyMedium, w - pad * 2), MRP.Font.MoneyMedium,
			pad, h - pad, color or MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return p
end

local function stats(body, columns)
	local grid = body:Add("MRPGrid")
	grid:SetColumns(columns or 2)
	grid:SetGap(MRP.Space.SM)

	return grid
end

 
 
 
 
local function service(body, spec)
	local row = body:Add("MRPPanel")
	row:SetVariant("elevated")
	row:SetRadius(MRP.Radius.MD)
	row:SetTall(S(68))

	 
	local b

	if spec.label then
		b = vgui.Create("MRPButton", row)
		b:SetVariant(spec.variant or "secondary")
		b:SetButtonSize("sm")
		b:SetLabel(spec.label)
		if spec.btnIcon then b:SetIcon(spec.btnIcon) end
		b:SizeToLabel(MRP.Space.MD)
		b:SetEnabled(spec.enabled ~= false)
		b.DoClick = spec.onClick
	end

	row.PerformLayout = function(_, w, h)
		if b then b:SetPos(w - b:GetWide() - S(MRP.Space.SM), (h - b:GetTall()) / 2) end
	end

	row.PaintOver = function(_, w, h)
		local pad = S(MRP.Space.SM)
		local s = S(40)

		Draw.IconTile(spec.icon, pad, (h - s) / 2, s, spec.dim)

		local x = pad + s + pad
		local room = (b and b:GetX() or w) - pad - x

		Draw.Text(MRP.Truncate(spec.title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
			x, h / 2 - S(11), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if spec.sub then
			Draw.Text(MRP.Truncate(spec.sub, MRP.Font.Small, room), MRP.Font.Small,
				x, h / 2 + S(12), spec.subColor or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	return row, b
end

 
 
 

local REQUEST_NAME = { unlock = "déblocage de la carte", card = "nouvelle carte" }

 
local function accountCard(col, d)
	if not d.balance then return end

	local c, body = card(col, "bank", "Compte courant",
		"N° " .. MRP.StreamerHide(MRP_Bank.FormatNumber(d.number or "")))
	c:SetVariant("elevated")

	local grid = stats(body, 2)
	stat(grid, "Sur le compte", MRP.Money(d.balance))
	stat(grid, "En poche", MRP.Money(d.wallet or 0))
end

 
local function cashCard(col, d)
	local _, body = card(col, "money", "Retrait et dépôt", "Sans limite de billets, devant un banquier",
		d.banker and "Ouvert" or "Fermé", d.banker and "success" or "neutral")

	if not d.banker then
		local slot = placeholder(body, "user", "Aucun banquier au guichet", "En attendant, les distributeurs restent ouverts")
		slot:SetAction("Appeler", function() send({ a = "ctr_call", ent = d.ent }) end, "bell", "primary")
		return
	end

	local amount = body:Add("MRPTextEntry")
	amount:SetPlaceholder("Montant")
	amount:SetNumeric(true)
	amount:SetIcon("money")

	local function value() return math.floor(tonumber(amount:GetValue()) or 0) end

	local row = body:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	button(row, "Retirer", "arrowup", "primary", function()
		send({ a = "ctr_cash", ent = d.ent, dir = "out", amount = value() })
	end)

	button(row, "Déposer", "arrowdown", "secondary", function()
		send({ a = "ctr_cash", ent = d.ent, dir = "in", amount = value() })
	end)

	 
	local fill = row:Add("MRPRow")
	fill:SetGap(MRP.Space.XS)

	local all = button(fill, "Tout le compte", nil, "ghost", function() amount:SetValue(tostring(d.balance or 0)) end)
	all:SetButtonSize("sm") all:SizeToLabel()

	local pocket = button(fill, "Toute la poche", nil, "ghost", function() amount:SetValue(tostring(d.wallet or 0)) end)
	pocket:SetButtonSize("sm") pocket:SizeToLabel()

	fill:SetSize(all:GetWide() + pocket:GetWide() + S(MRP.Space.XS), all:GetTall())
end

 
local function cardCard(col, d)
	local locked = (d.locked or 0) > 0
	local tag, tone = "Active", "success"

	if d.request then tag, tone = "Demande en attente", "info"
	elseif locked then tag, tone = "Bloquée", "danger" end

	local _, body = card(col, "key", "Votre carte", d.request and ("Demande : " .. REQUEST_NAME[d.request]) or "Carte bancaire du compte courant",
		tag, tone)

	service(body, {
		icon = "unlock", dim = not locked,
		title = "Débloquer ma carte",
		sub = locked and ("Bloquée encore %s"):format(MRP.FormatDuration(d.locked)) or "Elle fonctionne : rien à débloquer",
		subColor = locked and MRP.Color.Danger or nil,
		label = d.request == "unlock" and "En attente" or "Demander",
		enabled = locked and d.request ~= "unlock",
		onClick = function() send({ a = "ctr_request", ent = d.ent, kind = "unlock" }) end,
	})

	service(body, {
		icon = "plus",
		title = ("Nouvelle carte, %s"):format(MRP.Money(d.fee or 0)),
		sub = "Annule toutes les anciennes, volées comprises",
		label = d.request == "card" and "En attente" or "Demander",
		enabled = d.request ~= "card",
		onClick = function() send({ a = "ctr_request", ent = d.ent, kind = "card" }) end,
	})
end

 
local function loanCard(col, d)
	local loan = d.loan

	if loan then
		local late = (loan.late or 0) > 0
		local _, body = card(col, "calendar", "Prêt en cours",
			(loan.banker or "") ~= "" and ("Signé avec " .. loan.banker) or "Rembourser plus tôt : au distributeur",
			late and "En retard" or "En cours", late and "danger" or "info")

		local grid = stats(body, 2)
		stat(grid, "Reste à rembourser", MRP.Money(loan.remaining))
		stat(grid, ("Échéance dans %s"):format(MRP.FormatDuration(loan.next)), MRP.Money(loan.installment))

		if late then
			stat(grid, "En retard, repris sur vos salaires", MRP.Money(loan.late), MRP.Color.Danger)
		end

		return
	end

	if not d.loansOn then return end

	local _, body = card(col, "calendar", "Prêt", "Montant, taux et échéances négociés avec un banquier", "Aucun", "neutral")
	placeholder(body, "calendar", "Aucun prêt en cours", "Un banquier peut vous en proposer un, ici au guichet")
end

function Counter.Client(d)
	local _, col = cardFrame("Guichet de la banque", d.banker and ("Banquier présent : " .. d.banker) or "Aucun banquier au guichet")

	accountCard(col, d)
	cashCard(col, d)
	cardCard(col, d)
	loanCard(col, d)
end

 
 
 

local function loanForm(body, d, client)
	local terms = body:Add("MRPLabel")
	terms:SetRole("Caption")
	terms:SetColor(MRP.Color.TextMuted)
	terms:SetWrap(true)
	terms:SetText(("Prêt : jusqu'à %s, %s %% au plus, %d échéances au plus, une toutes les %s. Commission : %s %% des intérêts.")
		:format(MRP.Money(d.loanMax), d.rateMax, d.countMax, MRP.FormatDuration(d.period), d.commission))

	local row = body:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	local amount = row:Add("MRPTextEntry")
	amount:SetWide(S(170))
	amount:SetPlaceholder("Montant")
	amount:SetNumeric(true)
	amount:SetIcon("money")

	local rate = row:Add("MRPTextEntry")
	rate:SetWide(S(120))
	rate:SetPlaceholder("Taux %")
	rate:SetIcon("gauge")

	local count = row:Add("MRPTextEntry")
	count:SetWide(S(130))
	count:SetPlaceholder("Échéances")
	count:SetNumeric(true)
	count:SetIcon("calendar")

	button(row, "Proposer", "check", "secondary", function()
		send({ a = "ctr_loan", ent = d.ent, client = client.ent,
			amount = math.floor(tonumber(amount:GetValue()) or 0),
			rate = tonumber((rate:GetValue():gsub(",", "."))) or 0,
			count = math.floor(tonumber(count:GetValue()) or 0) })
	end)
end

local function clientCard(col, d, c)
	local tag, tone, sub = nil, nil, "Au guichet"

	if c.request then
		tag, tone = "Demande", "brand"
		sub = "Demande : " .. REQUEST_NAME[c.request]
	elseif c.locked then
		tag, tone = "Carte bloquée", "warning"
		sub = "Sa carte est bloquée : il peut demander un déblocage"
	end

	local _, body = card(col, "user", c.name, sub, tag, tone)

	if c.request == "unlock" then
		service(body, {
			icon = "unlock", title = "Débloquer sa carte", sub = "À sa demande",
			label = "Débloquer", btnIcon = "check", variant = "success",
			onClick = function() send({ a = "ctr_serve", ent = d.ent, client = c.ent, kind = "unlock" }) end,
		})
	elseif c.request == "card" then
		service(body, {
			icon = "plus", title = "Remettre une nouvelle carte", sub = MRP.Money(d.fee or 0) .. " pour vous",
			label = "Remettre", btnIcon = "check", variant = "success",
			onClick = function() send({ a = "ctr_serve", ent = d.ent, client = c.ent, kind = "card" }) end,
		})
	else
		placeholder(body, "check", "Aucune demande", "Il peut demander un déblocage ou une nouvelle carte")
	end

	if c.loan then
		placeholder(body, "calendar", "Prêt en cours", "Un seul prêt à la fois")
	elseif d.loansOn then
		loanForm(body, d, c)
	end
end

local function loansCard(col, d)
	local loans = d.loans or {}

	if not d.loansOn and #loans == 0 then return end

	local _, body = card(col, "calendar", "Prêts en cours", "Tous les prêts signés à la banque",
		#loans > 0 and tostring(#loans) or "Aucun", #loans > 0 and "info" or "neutral")

	if #loans == 0 then
		placeholder(body, "calendar", "Aucun prêt en cours", "Proposez-en un à un client présent au guichet")
		return
	end

	for _, l in ipairs(loans) do
		local item = body:Add("MRPListItem")
		item:SetLabel(("%s  (signé par %s)"):format(l.name, l.banker ~= "" and l.banker or "?"))
		item:SetMeta(l.late > 0 and ("Retard " .. MRP.Money(l.late)) or ("Reste " .. MRP.Money(l.remaining)))
		item:SetMetaColor(l.late > 0 and MRP.Color.Danger or nil)
		item:SetIcon(l.online and "user" or "clock")
	end
end

function Counter.Banker(d)
	local clients = d.clients or {}
	local asks = 0

	for _, c in ipairs(clients) do if c.request then asks = asks + 1 end end

	local _, col = cardFrame("Poste du banquier", ("%d client(s) au guichet"):format(#clients))

	local head, body = card(col, "users", "Clients au guichet",
		asks > 0 and ("%d demande(s) à servir"):format(asks) or "Ils s'approchent du guichet et appuient sur {touche:+use}",
		#clients > 0 and tostring(#clients) or "Personne", asks > 0 and "brand" or "neutral")
	head:SetVariant("elevated")

	local row = body:Add("MRPRow")
	row:SetAlign("right")
	local refresh = button(row, "Actualiser", "refresh", "ghost", function() send({ a = "ctr_refresh", ent = d.ent }) end)
	refresh:SetButtonSize("sm") refresh:SizeToLabel()

	if #clients == 0 then
		placeholder(body, "user", "Personne au guichet", "Un client qui s'approche apparaît ici, avec ses demandes")
	end

	for _, c in ipairs(clients) do clientCard(col, d, c) end

	loansCard(col, d)
end

 
 
 








 
local function cassetteCard(col, d)
	local needy = d.needy or 0
	local _, body = card(col, "money", "Cassettes", "Ravitaillement des distributeurs",
		needy > 0 and ("%d distributeur%s"):format(needy, needy > 1 and "s" or "") or "Aucune demande",
		needy > 0 and "warning" or "neutral")

	local grid = stats(body, 2)
	stat(grid, "En circulation", ("%d / %d"):format(d.cassettes or 0, d.cassetteMax or 0))
	stat(grid, "Prime par livraison", MRP.Money(d.convoyPay or 0), MRP.Color.Success)

	local full = (d.cassettes or 0) >= (d.cassetteMax or 0)

	service(body, {
		icon = "arrowup",
		title = ("Sortir une cassette de %s"):format(MRP.Money(d.cassetteAmount or 0)),
		sub = full and "Vous en portez déjà le maximum"
			or ("Elle rentre seule au bout de %s"):format(MRP.FormatDuration(d.ttl or 0)),
		subColor = full and MRP.Color.Warning or nil,
		label = "Sortir", btnIcon = "arrowup", variant = "primary",
		enabled = not full,
		onClick = function() send({ a = "ctr_cassette", ent = d.ent }) end,
	})
end

 
local function missionRow(body, d, m)
	local late = (m.left or 0) <= 0
	local left = late and "en retard" or ("encore %s"):format(MRP.FormatDuration(math.ceil(m.left)))
	local where = m.kind == "collecte"
		and ("du %s à la banque"):format(string.lower(m.fromLabel or "?"))
		or ("vers le %s"):format(string.lower(m.toLabel or "?"))

	local spec = {
		icon = m.kind == "collecte" and "money" or "bank",
		title = ("%s, %s"):format(m.title or "Mission", MRP.Money(m.pay or 0)),
		sub = ("%d / %d sacs livrés, %s, %s"):format(m.done or 0, m.need or 0, where, left),
		subColor = late and MRP.Color.Warning or nil,
	}

	if m.atDepot then
		spec.label = "Sortir un sac"
		spec.btnIcon = "bag"
		spec.enabled = (m.done or 0) + (m.out or 0) < (m.need or 0)
		spec.onClick = function() send({ a = "ctr_missionbag", ent = d.ent, id = m.id }) end
	end

	service(body, spec)
end

 
local function missionsCard(col, d)
	local ms = d.missions
	if not istable(ms) then return end

	local list = istable(ms.list) and ms.list or {}
	local _, body = card(col, "flag", "Missions", "Coffres de la ville, prime partagée en équipe",
		#list > 0 and ("%d en cours"):format(#list) or "En attente", #list > 0 and "info" or "neutral")

	if #list == 0 then
		placeholder(body, "clock", "Aucune mission",
			ms.next and ("Prochaine dans %s environ"):format(MRP.FormatDuration(math.ceil(ms.next)))
			or "La prochaine mission du dépôt s'affichera ici")
		return
	end

	for _, m in ipairs(list) do missionRow(body, d, m) end
end

 
local function rulesCard(col)
	local _, body = card(col, "info", "Consignes", "Ce qu'il faut savoir en route")

	service(body, { icon = "arrowdown", title = "Au fourgon",
		sub = MRP.Keys and MRP.Keys.Fill and MRP.Keys.Fill("Poussez la charge contre les portes, {touche:+use} derrière pour la ressortir")
			or "Poussez la charge contre les portes, E derrière pour la ressortir" })
	service(body, { icon = "key", title = "Carte Brinks",
		sub = "Elle ouvre les digicodes des sites de vos missions" })
	service(body, { icon = "warning", title = "Gare aux voleurs",
		sub = "Cassettes et sacs se volent et se forcent : ne les lâchez pas", subColor = MRP.Color.Warning })
end

function Counter.Convoy(d)
	local f, col = cardFrame(d.depot and "Dépôt Brinks" or "Convoyeur de fonds", "Transport de fonds")

	cassetteCard(col, d)
	missionsCard(col, d)
	rulesCard(col)

	 
	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	local r = button(row, "Actualiser", "refresh", "ghost", function() send({ a = "ctr_refresh", ent = d.ent }) end)
	r:SetButtonSize("sm") r:SizeToLabel()

	return f
end

net.Receive(NET.Counter, function()
	local d = MRP.Net.ReadTable(65000)
	if not istable(d) then return end

	if d.view == "banker" then Counter.Banker(d)
	elseif d.view == "convoy" then Counter.Convoy(d)
	else Counter.Client(d) end
end)

 
 
 

net.Receive(NET.Offer, function()
	local o = MRP.Net.ReadTable(4096)
	if not istable(o) or o.kind ~= "loan" then return end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Proposition de prêt")
	f:SetSubtitle("De " .. (o.banker or "?"))
	f:SetResponsiveSize(0.32, 0.5, 480, 420, 640, 600)
	f:Open()

	local body = vgui.Create("MRPColumn", f.Body)
	body:Dock(TOP)

	label(body, "Vous recevez", "Label", MRP.Color.TextMuted)
	label(body, MRP.Money(o.amount), "MoneyLarge")
	label(body, ("Vous remboursez %s en %d échéance(s) de %s, une toutes les %s (taux total %s %%).")
		:format(MRP.Money(o.total), o.count, MRP.Money(o.installment), MRP.FormatDuration(o.period), tostring(o.rate)), "Body", MRP.Color.TextSoft, true)
	label(body, "Les échéances sont prélevées sur votre compte. Ce qui manque est repris sur vos salaires.", "Caption", MRP.Color.TextMuted, true)

	local row = vgui.Create("MRPRow", f.Body)
	row:Dock(BOTTOM)
	row:SetAlign("right")

	button(row, "Refuser", nil, "ghost", function()
		send({ a = "offer_reply", token = o.token, accept = false })
		f:Close()
	end)

	button(row, "Accepter", "check", "success", function()
		send({ a = "offer_reply", token = o.token, accept = true })
		f:Close()
	end)

	 
	timer.Simple(o.ttl or 60, function() if IsValid(f) then f:Close() end end)
end)

 
 

