-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_menu.lua













local P = MRP_Property

local function pct(ratio)
	return ("%d %%"):format(math.floor((ratio or 0) * 100 + 0.5))
end

local function label(parent, text, role, color)
	local l = parent:Add("MRPLabel")
	l:SetRole(role or "Small")
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetColor(color or MRP.Color.TextMuted)
	l:SetText(text)

	return l
end

local function button(row, text, icon, variant, onClick)
	local b = row:Add("MRPButton")
	b:SetLabel(text)
	b:SetIcon(icon)
	b:SetVariant(variant or "primary")
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

 
 
 

local function hero(parent, d)
	




	local card = parent:Add("MRPPanel")
	card:SetVariant("elevated")
	card:SetTall(MRP.S(118))

	card.PaintOver = function(_, w, h)
		local S = MRP.S
		local pad = S(MRP.Space.MD)
		local text = MRP.Color.Text
		local soft = MRP.Color.TextSoft
		local muted = MRP.Color.TextMuted

		MRP.Icon("home", pad, pad, S(20), MRP.Color.Accent)

		if d.owned then
			local caption = d.ownerName and "Propriétaire" or "Propriété privée"

			draw.SimpleText(MRP.Upper(caption), MRP.Font.Caption, pad + S(28), pad + S(2), muted)
			draw.SimpleText(d.ownerName or "Occupée", MRP.Font.H1, pad, pad + S(30), text)

			local guard = P.GuardLeftOf(P.Public[d.id])

			if guard > 0 then
				draw.SimpleText(("En installation, encore %s : crochet refusé"):format(P.FormatCountdown(guard)),
					MRP.Font.Small, pad, h - pad - S(16), soft)
			elseif d.since then
				draw.SimpleText(("Depuis %s"):format(MRP.FormatDuration(d.since)), MRP.Font.Small,
					pad, h - pad - S(16), soft)
			end
		else
			draw.SimpleText(MRP.Upper("À vendre"), MRP.Font.Caption, pad + S(28), pad + S(2), muted)
			draw.SimpleText(MRP.Money(d.price), MRP.Font.MoneyLarge, pad, pad + S(30), text)
			draw.SimpleText(("Taxe foncière %s par heure, revente à %s du prix")
				:format(MRP.Money(d.taxHour), pct(d.sellRatio)), MRP.Font.Small,
				pad, h - pad - S(16), soft)
		end

		if d.alarm then
			MRP.Icon("shield", w - pad - S(22), pad, S(22), MRP.Color.Accent)
		end
	end
end

 
 
 

local function offer(col, d)
	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	local full = d.ownedCount and d.maxOwned and d.ownedCount >= d.maxOwned

	local buy = button(row, "Acheter " .. MRP.Money(d.price), "key", "primary", function()
		 
		 
		 
		local leave = MRP_Property.LeaveRatio and MRP_Property.LeaveRatio() or 0
		local session = leave > 0
			and ("La propriété est à vous jusqu'à votre déconnexion : vous récupérez alors %s du prix. "):format(pct(leave))
			or ("La propriété est à vous jusqu'à votre déconnexion, sans remboursement : revendez-la avant de partir pour récupérer %s du prix. "):format(pct(d.sellRatio))

		MRP.Confirm("Acheter " .. d.name,
			("%s seront prélevés sur votre compte, la poche complétant ce qui manque. " ..
			"%sLa taxe foncière est de %s par heure."):format(MRP.Money(d.price), session,
			MRP.Money(d.taxHour)),
			function() P.Act("buy", d.id) end,
			{ confirmLabel = "Acheter" })
	end)

	if full or (d.funds or 0) < d.price then buy:SetEnabled(false) end

	if full then
		label(col, "Vous possédez déjà le nombre maximum de propriétés.", "Small", MRP.Color.Warning)
	elseif (d.funds or 0) < d.price then
		label(col, ("Il vous manque %s, compte et poche réunis."):format(MRP.Money(d.price - (d.funds or 0))),
			"Small", MRP.Color.Warning)
	else
		label(col, ("%d porte%s, achetées d'un seul coup. Paiement par le compte bancaire, " ..
			"la poche complète."):format(d.doors, d.doors > 1 and "s" or ""))
	end
end

local function visitor(col, d)
	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	local ring = button(row, "Sonner", "bell", "primary", function() P.Act("ring", d.id) end)

	if not d.bell then
		ring:SetEnabled(false)
		label(col, "La sonnette est coupée.")
	end
end

 
 
 

local function keys(col, d)
	local title = col:Add("MRPSectionTitle")
	title:SetText("Portes")

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	button(row, "Tout verrouiller", "lock", "primary", function() P.Act("lock", d.id) end)
	button(row, "Tout ouvrir", "unlock", "outline", function() P.Act("unlock", d.id) end)
end

 
 
 
local function armor(col, d)
	local a = d.armor
	if not a or (a.count or 0) == 0 then return end

	local card = col:Add("MRPPanel")
	card:SetVariant("sunken")
	card:SetTall(MRP.S(78))

	card.PaintOver = function(_, w, h)
		local S = MRP.S
		local pad = S(MRP.Space.SM)
		local on = a.level > 0

		MRP.Icon("shield", pad, pad + S(2), S(20), on and MRP.Color.Accent or MRP.Color.TextMuted)
		draw.SimpleText(a.name or "Portes ordinaires", MRP.Font.H3, pad + S(30), pad, MRP.Color.Text)
		draw.SimpleText(("%d coups de bélier pour enfoncer une porte"):format(a.hits or 0), MRP.Font.Small,
			pad, h - pad - S(18), MRP.Color.TextSoft)

		local n = a.count
		local pw, ph, gap = S(24), S(8), S(4)
		local x = w - pad - n * pw - (n - 1) * gap

		for i = 1, n do
			MRP.Draw.RoundedBox(x + (i - 1) * (pw + gap), pad + S(8), pw, ph, ph / 2,
				i <= (a.rank or 0) and MRP.Color.Accent or MRP.Color.ControlBg)
		end
	end

	if not a.nextLevel then
		label(col, "Le blindage est au plus haut.", "Small", MRP.Color.Success)
		return
	end

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	local b = button(row, ("%s (%s)"):format(a.nextName, MRP.Money(a.nextPrice)), "shield", "outline", function()
		MRP.Confirm(a.nextName,
			("%s. Il faudra %d coups de bélier au lieu de %d pour enfoncer chaque porte. " ..
			"Le blindage reste posé tant que vous possédez les lieux et part à la revente, sans remboursement.")
			:format(MRP.Money(a.nextPrice), a.nextHits, a.hits),
			function() P.Act("armor", d.id, a.nextLevel) end, { confirmLabel = "Blinder" })
	end)

	if d.funds and d.funds < a.nextPrice then b:SetEnabled(false) end
end

local function manage(col, d)
	local title = col:Add("MRPSectionTitle")
	title:SetText("Réglages")

	local bell = col:Add("MRPToggle")
	bell:SetLabel("Sonnette")
	bell:SetDescription("Les visiteurs peuvent sonner au panneau ; vous êtes prévenu.")
	bell:SetChecked(d.bell, true)
	bell.OnChange = function(_, state) P.Act("bell", d.id, state and 1 or 0) end

	local up = col:Add("MRPSectionTitle")
	up:SetText("Améliorations")

	armor(col, d)

	if d.alarm then
		label(col, "Alarme posée : un crochetage ou un coup de bélier déclenche la sirène " ..
			"et prévient la police.", "Small", MRP.Color.Success)
	else
		local row = col:Add("MRPRow")
		row:SetGap(MRP.Space.XS)
		row:SetAlign("left")

		button(row, "Poser une alarme (" .. MRP.Money(d.alarmPrice) .. ")", "shield", "outline", function()
			MRP.Confirm("Poser une alarme",
				("L'alarme coûte %s et reste posée tant que vous possédez les lieux. " ..
				"Au crochet ou au bélier, la sirène sonne et la police reçoit la position.")
				:format(MRP.Money(d.alarmPrice)),
				function() P.Act("alarm", d.id) end, { confirmLabel = "Poser" })
		end)
	end
end

local function coowners(col, d)
	local title = col:Add("MRPSectionTitle")
	title:SetText(("Copropriétaires (%d / %d)"):format(#d.coowners, d.maxCoowners or 0))

	if #d.coowners == 0 then
		local slot = col:Add("MRPPlaceholder")
		slot:SetIcon("key")
		slot:SetTitle("Aucun copropriétaire")
		slot:SetText("Un copropriétaire ouvre et verrouille, sans pouvoir revendre")
	end

	for _, co in ipairs(d.coowners) do
		local item = col:Add("MRPListItem")
		item:SetIcon("user")
		item:SetLabel(co.name)
		item:SetMeta("Reprendre les clés")
		item:SetMetaColor(MRP.Color.Danger)
		item.DoClick = function()
			MRP.Confirm("Reprendre les clés", ("%s n'aura plus accès à %s."):format(co.name, d.name),
				function() P.Act("revoke", d.id, co.uid) end,
				{ confirmLabel = "Reprendre", variant = "danger" })
		end
	end

	if #d.coowners >= (d.maxCoowners or 0) then return end

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	local give = button(row, "Donner des clés", "plus", "outline", function()
		local choices = {}

		for _, c in ipairs(d.candidates or {}) do
			choices[#choices + 1] = { label = c.name, data = c.uid, icon = "user" }
		end

		if #choices == 0 then return MRP.Notify("Aucune de vos connaissances n'est connectée : présentez-vous d'abord.", "info") end

		MRP.Choose("Donner les clés de " .. d.name, choices, function(_, _, uid)
			P.Act("invite", d.id, uid)
		end)
	end)

	if not d.candidates or #d.candidates == 0 then give:SetEnabled(false) end
end

local function sell(col, d)
	local refund = math.floor((d.paid or d.price) * (d.sellRatio or 0))

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.XS)
	row:SetAlign("left")

	button(row, "Revendre (" .. MRP.Money(refund) .. ")", "money", "danger", function()
		MRP.Confirm("Revendre " .. d.name,
			("Vous récupérez %s. Toutes les clés sont reprises, l'alarme et le blindage retirés.")
			:format(MRP.Money(refund)),
			function() P.Act("sell", d.id) end,
			{ confirmLabel = "Revendre", variant = "danger" })
	end)
end

 
 
 

local function build(frame, d)
	frame.Body:Clear()

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local col = vgui.Create("MRPColumn", scroll)
	col:Dock(TOP)
	col:SetGap(MRP.Space.SM)

	hero(col, d)

	local role = d.role

	if not d.owned then
		offer(col, d)
	elseif role == "visitor" then
		visitor(col, d)
	else
		keys(col, d)

		if role == "owner" then manage(col, d) end
		if role == "owner" and d.coowners then coowners(col, d) end

		if role == "coowner" then
			local row = col:Add("MRPRow")
			row:SetAlign("left")

			button(row, "Rendre mes clés", "logout", "ghost", function()
				P.Act("leave", d.id)
			end)
		end

		if role == "owner" then
			local t = col:Add("MRPSectionTitle")
			t:SetText("Revente")

			sell(col, d)
		end
	end
end

function P.ShowDetail(d, open)
	local frame = P.Window

	if IsValid(frame) and frame.preview and not d.preview and not open then return end

	if not IsValid(frame) or frame.propId ~= d.id or (open and frame.preview ~= d.preview) then
		if not open then return end
		if IsValid(frame) then frame:Remove() end

		frame = vgui.Create("MRPFrame")
		frame:SetResponsiveSize(0.34, 0.62, 520, 520, 700, 780)
		frame.propId = d.id
		frame.preview = d.preview
		frame.OnClose = function() P.Act("close", d.id) end
		frame:Open()

		P.Window = frame
	end

	frame:SetTitle(d.name)
	frame:SetSubtitle(("%s%s, %d porte%s%s"):format(isstring(d.address) and (d.address .. ", ") or "",
		P.CategoryLabel(d.category), d.doors, d.doors > 1 and "s" or "",
		d.preview and " (aperçu visiteur)" or ""))

	build(frame, d)
end

