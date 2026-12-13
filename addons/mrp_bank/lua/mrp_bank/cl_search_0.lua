-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_search.lua








local cards = nil    

net.Receive(MRP_Bank.NET.Search, function()
	local open = net.ReadBool()
	local list = MRP.Net.ReadTable(4096)

	cards = open and (istable(list) and list or {}) or nil

	if MRP_Inventory and MRP_Inventory.RebuildSearch then MRP_Inventory.RebuildSearch() end
end)

hook.Add("MRP.Inventory.SearchExtra", "MRP_Bank.Search", function(content, target, canTake)
	if not cards or #cards == 0 then return end

	for i, card in ipairs(cards) do
		local row = content:Add("MRPPanel")
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		row:SetVariant("outline")
		row:SetRadius(MRP.Radius.LG)
		row:SetPadding(MRP.Space.MD)
		row:SetTall(MRP.S(MRP.Space.MD) * 2 + MRP.LineHeight("Label") + MRP.LineHeight("BodyStrong"))

		if canTake then
			local take = row:Add("MRPButton")
			take:Dock(RIGHT)
			take:SetWide(MRP.S(160))
			take:SetVariant("danger")
			take:SetIcon("bank")
			take:SetLabel("Prendre")

			take.DoClick = function()
				MRP_Bank.Send({ a = "search_take", i = i })
				take:SetEnabled(false)
			end
		end

		local title = row:Add("MRPLabel")
		title:Dock(TOP)
		title:SetRole("Label")
		title:SetColor(MRP.Color.TextMuted)
		title:SetText("Carte bancaire")

		local val = row:Add("MRPLabel")
		val:Dock(TOP)
		val:SetRole("BodyStrong")
		val:SetText(("%s  •••• %s"):format(card.name or "?", card.digits or "????"))
	end
end)

