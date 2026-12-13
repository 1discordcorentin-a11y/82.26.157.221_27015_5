-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_quote.lua


















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local function S(v) return MRP.S(v) end

local function answer(id, accept)
	net.Start("mrp_tuning.QuoteAnswer")
		net.WriteUInt(id, 32)
		net.WriteBool(accept)
	net.SendToServer()
end

 
 
 

 
local function paragraph(parent, text, role, col, top)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:DockMargin(0, S(top or 0), 0, 0)
	l:SetRole(role or "Small")
	l:SetColor(col or MRP.Color.TextSoft)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	return l
end

local function section(parent, title)
	local t = vgui.Create("MRPSectionTitle", parent)
	t:Dock(TOP)
	t:DockMargin(0, S(MRP.Space.LG), 0, S(MRP.Space.XS))
	t:SetText(title)

	return t
end







local function partCard(parent, q)
	local card = vgui.Create("Panel", parent)
	card:Dock(TOP)
	card:SetTall(S(76))

	local rarity = tonumber(q.rarity)
	local grad = rarity and MRP.Grad.Rarity[rarity] or nil
	local titleCol = rarity and rarity > 1 and MRP.Color.Rarity[rarity] or MRP.Color.Text
	local slot = T.SlotByID[q.slot]
	local fam = slot and T.FamilyByID[slot.family]

	local sub = (q.removal and "Dépose" or "Pose") .. ", " .. (fam and fam.name or "Pièce")
	if rarity and not q.removal then sub = sub .. " : " .. T.GradeName(rarity) end

	local icon = T.SlotIcon(q.slot)

	 
	if q.repair then
		sub = tostring(q.condition or "")
		icon = "tool"
		grad = nil
		titleCol = MRP.Color.Text
	end

	card.Paint = function(_, w, h)
		MRP.PaintSurface(card, 0, 0, w, h, "elevated", S(MRP.Radius.LG))

		local pad = S(MRP.Space.SM)
		local tile = h - pad * 2

		 
		 
		if grad then
			MRP.Draw.GradientRounded(pad, pad, tile, tile, S(MRP.Radius.MD), grad, 20)
			MRP.Icon(icon, pad + tile * 0.2, pad + tile * 0.2, tile * 0.6, MRP.Color.White)
		else
			MRP.Draw.RoundedBox(pad, pad, tile, tile, S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Accent, 40))
			MRP.Icon(icon, pad + tile * 0.2, pad + tile * 0.2, tile * 0.6, MRP.Color.Accent)
		end

		local x = pad * 2 + tile

		 
		 
		MRP.Draw.Text(MRP.Truncate(tostring(q.part or ""), MRP.Font.Title, w - x - pad),
			MRP.Font.Title, x, h / 2 - S(2), titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, w - x - pad), MRP.Font.Small, x, h / 2 + S(3),
			MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	return card
end

 
local function priceRow(parent, label, value, strong, valueCol)
	local role = strong and "BodyStrong" or "Body"
	local row = vgui.Create("Panel", parent)
	row:Dock(TOP)
	row:SetTall(MRP.LineHeight(role) + S(MRP.Space.XS))

	 
	 
	local cutW, shown

	row.Paint = function(_, w, h)
		local font = MRP.Font[role]

		if cutW ~= w then
			cutW = w
			shown = MRP.Truncate(label, font, math.max(0, w - MRP.TextWidth(value, font) - S(MRP.Space.SM)))
		end

		MRP.Draw.Text(shown, font, 0, h / 2, strong and MRP.Color.Text or MRP.Color.TextSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(value, font, w, h / 2, valueCol or MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	return row
end

local function rule(parent)
	local r = vgui.Create("Panel", parent)
	r:Dock(TOP)
	r:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.XS))
	r:SetTall(math.max(1, S(MRP.Stroke.Thin)))
	r.Paint = function(_, w, h) MRP.Draw.Box(0, 0, w, h, MRP.Color.Border) end

	return r
end

local COUNTDOWN_BAR = 4    

 
local function countdown(parent, lifetime)
	local born = CurTime()
	local bar = vgui.Create("Panel", parent)
	bar:Dock(TOP)
	bar:DockMargin(0, S(MRP.Space.LG), 0, 0)
	bar:SetTall(MRP.LineHeight("Caption") + S(MRP.Space.XS) + S(COUNTDOWN_BAR))

	 
	local shownSec, text

	bar.Paint = function(_, w, h)
		local left = math.max(0, lifetime - (CurTime() - born))
		local frac = left / math.max(lifetime, 1)
		local bh = S(COUNTDOWN_BAR)
		local sec = math.ceil(left)

		if sec ~= shownSec then
			shownSec = sec
			text = ("Ce devis expire dans %d s"):format(sec)
		end

		MRP.Draw.Text(text, MRP.Font.Caption, 0, 0, left < 10 and MRP.Color.Warning or MRP.Color.TextMuted)

		MRP.Draw.RoundedBox(0, h - bh, w, bh, bh / 2, MRP.Color.ControlBg)

		 
		if frac * w >= bh then
			MRP.Draw.RoundedBox(0, h - bh, frac * w, bh, bh / 2,
				left < 10 and MRP.Color.Danger or MRP.Color.Text)
		end
	end

	return bar, born
end

 
 
 

function T.OpenQuote(q)
	if IsValid(T.QuoteUI) then T.QuoteUI.m_silent = true T.QuoteUI:Remove() end

	local id = tonumber(q.id)
	local labour = tonumber(q.labour) or 0
	 
	 
	local price = (tonumber(q.price) or 0) + (tonumber(q.margin) or 0)
	local gold = q.currency == "gold" and price > 0
	local lifetime = tonumber(q.lifetime) or 60

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Devis du mécanicien")
	frame:SetSubtitle(("%s, sur votre %s"):format(tostring(q.mech or "?"), tostring(q.vehicle or "voiture")))
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(S(560), S(400))

	T.QuoteUI = frame

	local answered = false

	local function reply(accept)
		if answered then return end
		answered = true

		answer(id, accept)
	end

	 
	 
	frame.OnClose = function()
		if not frame.m_silent then reply(false) end
		if T.QuoteUI == frame then T.QuoteUI = nil end
	end

	local body = frame.Body

	 
	partCard(body, q)

	if q.help and q.help ~= "" then paragraph(body, q.help, "Small", MRP.Color.TextSoft, MRP.Space.SM) end

	 
	if q.repair then
		section(body, "Les dégâts")

		for _, l in ipairs(istable(q.lines) and q.lines or {}) do
			priceRow(body, ("%s : %s"):format(tostring(l.name or "?"), tostring(l.detail or "")),
				T.Money(tonumber(l.price) or 0))
		end
	end

	if q.current and not q.removal then
		paragraph(body, ("Remplace : %s. Elle revient dans votre stock."):format(q.current),
			"Small", MRP.Color.TextMuted, MRP.Space.XS)
	elseif q.removal then
		paragraph(body, "La pièce déposée revient dans votre stock ; la voiture retrouve la pièce d'origine.",
			"Small", MRP.Color.TextMuted, MRP.Space.XS)
	end

	 
	local gauges = istable(q.gauges) and q.gauges or {}

	if #gauges > 0 then
		section(body, "Sur votre voiture")

		for i, g in ipairs(gauges) do
			local panel = vgui.Create("MRPTuningGauge", body)
			panel:Dock(TOP)
			panel:DockMargin(0, i > 1 and S(MRP.Space.SM) or 0, 0, 0)
			panel:Setup(tostring(g.name or "?"), g.lower == true)
			panel:SetValues(tonumber(g.before) or 1, tonumber(g.after) or 1)
		end
	end

	if q.capped then paragraph(body, q.capped, "Small", MRP.Color.Warning, MRP.Space.SM) end

	 
	section(body, "L'intervention")

	local points = istable(q.points) and q.points or {}
	local where = #points > 0 and table.concat(points, ", ") or "sur la voiture"
	local n = #points

	paragraph(body, ("Environ %d s de travail à la clé, %s : %s."):format(
		tonumber(q.work) or 8, n > 1 and ("en %d points"):format(n) or "en un point", where),
		"Small", MRP.Color.TextSoft)

	local under = false
	for _, name in ipairs(points) do if tostring(name):find("^dessous") then under = true end end

	if under and q.lift then
		paragraph(body, "Une partie du travail se fait sous la voiture : elle passera sur le pont élévateur.",
			"Small", MRP.Color.TextMuted, MRP.Space.XS)
	end

	paragraph(body, q.repair
		and "Rien n'est réparé avant la fin : si l'intervention n'aboutit pas, vous êtes remboursé en entier."
		or "Rien n'est monté avant la fin : si l'intervention n'aboutit pas, la pièce reste dans votre stock et la main-d'œuvre vous est rendue.",
		"Small", MRP.Color.TextMuted, MRP.Space.XS)

	 
	section(body, "Le prix")

	if q.repair then
		priceRow(body, "Réparations", T.Money(price))
	elseif q.fromStock then
		priceRow(body, "Pièce", "Dans votre stock", false, MRP.Color.TextSoft)
	elseif q.removal then
		priceRow(body, "Pièce", "Aucune", false, MRP.Color.TextSoft)
	else
		priceRow(body, "Pièce", T.FormatPrice(price, q.currency))
	end

	priceRow(body, "Main-d'œuvre", labour > 0 and T.Money(labour) or (q.self and "Votre voiture" or "Offerte"),
		false, labour > 0 and MRP.Color.Text or MRP.Color.TextSoft)

	rule(body)

	local total

	if gold then
		total = T.FormatPrice(price, "gold") .. (labour > 0 and (" + " .. T.Money(labour)) or "")
	else
		total = T.Money(price + labour)
	end

	priceRow(body, "Total", total, true)

	if gold then
		paragraph(body, "Le Gold est prélevé sur votre coffre, sinon sur votre poche. Il ne passe jamais au mécanicien.",
			"Caption", MRP.Color.TextMuted, MRP.Space.XS)
	end

	local _, born = countdown(body, lifetime)

	 
	local row = vgui.Create("Panel", body)
	row:Dock(TOP)
	row:DockMargin(0, S(MRP.Space.MD), 0, 0)
	row:SetTall(S(44))
	row.Paint = function() end

	local accept = vgui.Create("MRPButton", row)
	accept:Dock(RIGHT)
	accept:SetVariant("primary")
	accept:SetIcon("check")
	accept:SetLabel("Accepter")
	accept:SizeToLabel(MRP.Space.LG)
	accept.DoClick = function()
		reply(true)
		frame:Close()
	end

	local refuse = vgui.Create("MRPButton", row)
	refuse:Dock(RIGHT)
	refuse:DockMargin(0, 0, S(MRP.Space.SM), 0)
	refuse:SetVariant("ghost")
	refuse:SetLabel("Refuser")
	refuse:SizeToLabel(MRP.Space.MD)
	refuse.DoClick = function()
		reply(false)
		frame:Close()
	end

	 
	local think = frame.Think
	frame.Think = function(self, ...)
		if think then think(self, ...) end

		if not answered and CurTime() - born > lifetime then
			answered = true
			self:Close()
		end
	end

	 
	frame:InvalidateLayout(true)
	body:InvalidateLayout(true)

	local tall = 0

	for _, child in ipairs(body:GetChildren()) do
		if child.SizeToContentsY and child.GetWrap and child:GetWrap() then child:SizeToContentsY() end

		local _, top, _, bottom = child:GetDockMargin()

		tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.92))
	frame:Open()

	surface.PlaySound("buttons/button15.wav")

	return frame
end

 
 
 


















function T.AskLabour(opts, send)
	if IsValid(T.LabourUI) then T.LabourUI:Remove() end

	local cost = tonumber(opts.cost) or 0
	local gold = opts.currency == "gold" and cost > 0
	local max = tonumber(opts.max) or 0

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Envoyer le devis")
	frame:SetSubtitle(opts.title or "")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(S(480), S(300))

	T.LabourUI = frame

	local body = frame.Body

	priceRow(body, (opts.costLabel or "Pièce") .. " : prix de base",
		opts.costText or (cost > 0 and T.FormatPrice(cost, opts.currency) or "Rien"),
		false, cost > 0 and MRP.Color.Text or MRP.Color.TextSoft)

	 
	 
	paragraph(body, "Le prix des pièces part à la ville. Vous êtes payé à la main-d'œuvre.",
		"Caption", MRP.Color.TextMuted, MRP.Space.XXS)

	local slider

	local function margin()
		if not slider then return 0, 0 end

		local pct = math.floor(slider:GetValue())

		return math.floor(cost * pct / 100), pct
	end

	local entry
	local tariff = tonumber(opts.tariff)

	if opts.self then
		section(body, "Votre main-d'œuvre")
		paragraph(body, "C'est votre propre voiture : pas de main-d'œuvre à facturer.", "Small", MRP.Color.TextSoft)
	elseif tariff then
		 
		tariff = math.max(0, math.floor(tariff))
		if max > 0 then tariff = math.min(tariff, max) end

		section(body, "Votre main-d'œuvre, à vos tarifs")
		priceRow(body, opts.tariffText or "Main-d'œuvre", T.Money(tariff), false, MRP.Color.Text)
		 
		if opts.tariffNote then paragraph(body, opts.tariffNote, "Caption", MRP.Color.TextMuted, MRP.Space.XXS) end
		paragraph(body, "Vos tarifs se règlent sur la tablette, écran Tarifs.", "Caption", MRP.Color.TextMuted, MRP.Space.XXS)
	else
		section(body, ("Votre main-d'œuvre, 0 à %s"):format(T.Money(max)))

		entry = vgui.Create("MRPTextEntry", body)
		entry:Dock(TOP)
		entry:SetNumeric(true)
		entry:SetSuffix(" $")
		entry:SetValue(tostring(math.Clamp(tonumber(T.LastLabour) or 0, 0, max)))
		entry:RequestFocus()
	end

	local function labour()
		if tariff and not opts.self then return tariff end
		if not entry then return 0 end

		return math.Clamp(math.floor(tonumber(entry:GetValue()) or 0), 0, max)
	end

	rule(body)

	






	local total = vgui.Create("Panel", body)
	total:Dock(TOP)
	total:SetTall((MRP.LineHeight("BodyStrong") + S(MRP.Space.XS)) * 2)

	local lastL, lastM, payText, earnText

	total.Paint = function(_, w, h)
		local l = labour()
		local m = margin()

		if l ~= lastL or m ~= lastM then
			lastL, lastM = l, m
			payText = gold and (T.FormatPrice(cost, "gold") .. (l > 0 and (" + " .. T.Money(l)) or ""))
				or T.Money(cost + m + l)
			earnText = T.Money(m + l)
		end

		local line = h / 4

		MRP.Draw.Text("Le client paiera", MRP.Font.BodyStrong, 0, line, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(payText, MRP.Font.BodyStrong, w, line, MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		MRP.Draw.Text("Vous encaisserez", MRP.Font.BodyStrong, 0, line * 3, MRP.Color.Success,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(earnText, MRP.Font.BodyStrong, w, line * 3, MRP.Color.Success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	paragraph(body, "Votre part vous est versée à la fin du travail.",
		"Caption", MRP.Color.TextMuted, MRP.Space.XXS)

	local function validate()
		local raw = entry and tonumber(entry:GetValue())

		if entry and (not raw or raw < 0 or raw > max) then
			return MRP.Notify(("Main-d'œuvre : un montant de 0 à %s."):format(T.Money(max)), "warning")
		end

		local l = labour()
		local _, pct = margin()

		T.LastLabour = l
		if slider then T.LastMargin = pct end

		frame:Close()
		send(l, pct or 0)
	end

	if entry then entry.OnEnter = validate end

	local row = vgui.Create("Panel", body)
	row:Dock(TOP)
	row:DockMargin(0, S(MRP.Space.MD), 0, 0)
	row:SetTall(S(44))
	row.Paint = function() end

	local ok = vgui.Create("MRPButton", row)
	ok:Dock(RIGHT)
	ok:SetVariant("primary")
	ok:SetIcon("message")
	ok:SetLabel(opts.confirmLabel or "Envoyer au client")
	ok:SizeToLabel(MRP.Space.LG)
	ok.DoClick = validate

	local cancel = vgui.Create("MRPButton", row)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	frame:InvalidateLayout(true)
	body:InvalidateLayout(true)

	local tall = 0

	for _, child in ipairs(body:GetChildren()) do
		if child.SizeToContentsY and child.GetWrap and child:GetWrap() then child:SizeToContentsY() end

		local _, top, _, bottom = child:GetDockMargin()

		tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()

	return frame
end

net.Receive("mrp_tuning.QuoteAsk", function()
	local q = MRP.Net.ReadTable(8000)
	if not istable(q) or not tonumber(q.id) then return end

	T.OpenQuote(q)
end)

