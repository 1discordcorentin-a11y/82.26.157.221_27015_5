-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_safe.lua











local UI = AptInst.UI
local send = AptInst.Send

local frame
local side = "pocket"  

local function fmt(ug)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end
	return (string.format("%.4f G", (tonumber(ug) or 0) / 1000000):gsub("%.", ","))
end

local function parse(text)
	return MRP_Gold and MRP_Gold.Parse and MRP_Gold.Parse(text) or nil
end

 
 
local function tile(grid, label, icon, tone, value, note)
	local t = grid:Add("MRPPanel")
	t:SetVariant("surface")
	t:SetRadius(MRP.Radius.MD)
	t:SetTall(MRP.S(92))
	t.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local is = MRP.S(18)
		MRP.Icon(icon, pad, pad, is, tone)
		MRP.Draw.Text(label, MRP.Font.Caption, pad + is + MRP.S(MRP.Space.XS), pad + is / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(fmt(value), MRP.Font.Title, w - pad * 2), MRP.Font.Title,
			pad, h / 2 + MRP.S(6), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(note, MRP.Font.Small, w - pad * 2), MRP.Font.Small, pad, h - pad,
			MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
	return t
end

local function build(data)
	local first = not IsValid(frame)
	if first then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("lock")
		frame:SetTitle("Coffre de l'appartement")
		frame:SetResponsiveSize(0.4, 0.62, 600, 520, 820, 760)
	end
	frame:SetSubtitle("Votre Gold à l'abri du braquage, dans tous vos appartements")

	if IsValid(frame.AptBody) then frame.AptBody:Remove() end
	local body = vgui.Create("Panel", frame.Body)
	body:Dock(FILL)
	frame.AptBody = body

	local column = UI.scroller(body)

	if not data.ok then
		UI.empty(column, "lock", "Coffre indisponible", "Le Gold ne répond pas pour le moment. Réessayez dans un instant.")
		if first then frame:Open() end
		return
	end

	local bank, pocket, safe, cap = data.bank or 0, data.pocket or 0, data.safe or 0, data.cap or 0
	local rankCap = data.rankCap or cap

	local grid = column:Add("MRPGrid")
	grid:SetMinColumn(170)
	grid:SetGap(MRP.Space.SM)
	tile(grid, "Sur vous", "wallet", MRP.Color.Warning, pocket, "Perdu si vous mourez")
	tile(grid, "À la banque", "bank", MRP.Color.Warning, bank, "Exposé au braquage")
	tile(grid, "Au coffre", "lock", MRP.Color.Rarity[5], safe, "À l'abri, quoi qu'il arrive")

	 
	local gauge = column:Add("MRPPanel")
	gauge:SetVariant("surface")
	gauge:SetRadius(MRP.Radius.MD)
	gauge:SetTall(MRP.S(88))
	local bar = vgui.Create("MRPProgress", gauge)
	bar:SetFraction(cap > 0 and math.min(safe / cap, 1) or 1)
	gauge.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		bar:SetPos(pad, h - pad - bar:GetTall())
		bar:SetWide(w - pad * 2)
	end
	local detail = cap > rankCap and ("Rang %s, améliorations %s"):format(fmt(rankCap), fmt(cap - rankCap)) or "Celui de votre rang"
	gauge.PaintOver = function(_, w)
		local pad = MRP.S(MRP.Space.MD)
		MRP.Draw.Text("Plafond du coffre", MRP.Font.BodyStrong, pad, pad, MRP.Color.Text)
		MRP.Draw.Text(("%s sur %s"):format(fmt(safe), fmt(cap)), MRP.Font.Small, w - pad, pad + MRP.S(2),
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
		MRP.Draw.Text(detail, MRP.Font.Small, pad, pad + MRP.LineHeight("BodyStrong"), MRP.Color.TextSoft)
	end

	if safe > cap then
		UI.hint(column, "Votre coffre dépasse son plafond actuel : vous pouvez sortir votre Gold, plus en ranger.", MRP.Color.Warning)
	end

	 
	local form = column:Add("MRPPanel")
	form:SetVariant("surface")
	form:SetRadius(MRP.Radius.MD)
	form:SetTall(MRP.S(200))

	local tabs = vgui.Create("MRPTabs", form)
	tabs:AddTab("pocket", "Avec la poche", "wallet")
	tabs:AddTab("bank", "Avec la banque", "bank")
	tabs:SetActiveTab(side, true)

	local entry = vgui.Create("MRPTextEntry", form)
	entry:SetPlaceholder("Montant en Gold, par exemple 0,5")
	entry:SetIcon("gold")

	local busy = data.busy
	local function amount()
		local m = parse(entry:GetValue())
		if not m then
			MRP.Notify("Écrivez un montant en Gold, par exemple 0,5.", "warning")
		end
		return m
	end

	local storeAll = vgui.Create("MRPButton", form)
	storeAll:SetButtonSize("sm")
	storeAll:SetVariant("ghost")
	storeAll:SetLabel("Tout ranger")
	storeAll:SizeToLabel()
	storeAll.DoClick = function() send("safe_store", { all = true, side = side }) end

	local takeAll = vgui.Create("MRPButton", form)
	takeAll:SetButtonSize("sm")
	takeAll:SetVariant("ghost")
	takeAll:SetLabel("Tout sortir")
	takeAll:SizeToLabel()
	takeAll.DoClick = function() send("safe_take", { all = true, side = side }) end

	local store = vgui.Create("MRPButton", form)
	store:SetVariant("primary")
	store:SetLabel("Ranger")
	store:SetIcon("lock")
	store:SizeToLabel()
	store.DoClick = function()
		local m = amount()
		if m then send("safe_store", { amount = m, side = side }) end
	end

	local take = vgui.Create("MRPButton", form)
	take:SetVariant("secondary")
	take:SetLabel("Sortir")
	take:SetIcon("unlock")
	take:SizeToLabel()
	take.DoClick = function()
		local m = amount()
		if m then send("safe_take", { amount = m, side = side }) end
	end

	local function refresh()
		local from = side == "pocket" and pocket or bank
		store:SetEnabled(not busy)
		take:SetEnabled(not busy)
		storeAll:SetEnabled(not busy and from > 0 and safe < cap)
		takeAll:SetEnabled(not busy and safe > 0)
	end
	refresh()
	tabs.OnTabChanged = function(_, id)
		side = id == "bank" and "bank" or "pocket"
		refresh()
	end

	form.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local gap = MRP.S(MRP.Space.SM)
		tabs:SetPos(pad, pad)
		tabs:SetSize(w - pad * 2, MRP.S(40))
		local y = pad + tabs:GetTall() + gap
		entry:SetPos(pad, y)
		entry:SetSize(w - pad * 2, entry:GetTall())
		y = y + entry:GetTall() + gap
		storeAll:SetPos(pad, y)
		takeAll:SetPos(pad + storeAll:GetWide() + gap, y)
		take:SetPos(w - pad - take:GetWide(), h - pad - take:GetTall())
		store:SetPos(w - pad - take:GetWide() - gap - store:GetWide(), h - pad - store:GetTall())
	end

	 
	local ups, level = data.upgrades or {}, data.level or 0
	if #ups > 0 then
		local nextUp = ups[level + 1]
		local card = column:Add("MRPPanel")
		card:SetVariant("surface")
		card:SetRadius(MRP.Radius.MD)
		card:SetTall(MRP.S(88))
		local title = nextUp and ("Agrandir le coffre : %s de plus"):format(fmt(nextUp.gain)) or "Coffre agrandi au maximum"
		local note = ("Amélioration %d sur %d, achetée une fois, gardée à vie"):format(math.min(level + (nextUp and 1 or 0), #ups), #ups)
		if not nextUp then note = ("Les %d améliorations sont à vous."):format(#ups) end
		local buy
		if nextUp then
			local price = nextUp.price > 0 and MRP.Money(nextUp.price) or "Gratuit"
			buy = vgui.Create("MRPButton", card)
			buy:SetVariant("secondary")
			buy:SetIcon("wallet")
			buy:SetLabel(price)
			buy:SizeToLabel()
			buy:SetEnabled(not busy)
			buy.DoClick = function()
				MRP.Confirm("Agrandir le coffre",
					("%s de plus dans le coffre de tous vos appartements, pour %s.\n\nPayé une fois avec l'argent que vous avez sur vous, gardé à vie.")
						:format(fmt(nextUp.gain), price),
					function() send("safe_upgrade", { level = level + 1, price = nextUp.price }) end,
					{ confirmLabel = "Payer " .. price })
			end
		end
		card.PerformLayout = function(_, w, h)
			if IsValid(buy) then
				local pad = MRP.S(MRP.Space.MD)
				buy:SetPos(w - pad - buy:GetWide(), (h - buy:GetTall()) / 2)
			end
		end
		card.PaintOver = function(_, w, h)
			local pad = MRP.S(MRP.Space.MD)
			local is = MRP.S(18)
			local room = w - pad * 3 - is - (IsValid(buy) and buy:GetWide() or 0)
			MRP.Icon("gauge", pad, h / 2 - is / 2, is, MRP.Color.Rarity[5])
			local x = pad + is + MRP.S(MRP.Space.SM)
			MRP.Draw.Text(MRP.Truncate(title, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong, x, h / 2 - MRP.S(2),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(note, MRP.Font.Small, room), MRP.Font.Small, x, h / 2 + MRP.S(2),
				MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	UI.hint(column, "Choisissez d'où vient le Gold et où il repart : votre poche ou votre banque. Sorti en poche, il est de nouveau perdu si vous mourez. Le coffre est le même dans tous vos appartements.")

	if first then frame:Open() end
end

net.Receive("AptInst.Safe", function()
	local data = MRP.Net.ReadTable()
	if istable(data) then build(data) end
end)

hook.Add("AptInst.ShellChanged", "AptInst.Safe", function()
	if IsValid(frame) then frame:Close() end
end)

