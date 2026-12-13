-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_buyer.lua








local M = MRP_Miner

function M.OpenMarket(npc)
	if IsValid(M.MarketFrame) then M.MarketFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Négociant en métaux")
	f:SetSubtitle("Cours du moment et contenu de votre sac")
	f:SetResponsiveSize(0.36, 0.62, 560, 560, 760, 820)
	f:Open()
	M.MarketFrame = f

	local actions = vgui.Create("MRPRow", f.Body)
	actions:Dock(BOTTOM)
	actions:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	actions:SetGap(MRP.Space.SM)
	actions:SetAlign("right")

	local function button(label, id, variant, kind)
		local b = actions:Add("MRPButton")
		b:SetLabel(label)
		b:SetVariant(variant)
		b:SizeToLabel()
		b.DoClick = function()
			if IsValid(npc) then M.Send(npc, id) end
		end
		 
		 
		b.Think = function(self) self:SetEnabled(IsValid(npc) and (kind ~= "ore" or M.BagTotal(kind) > 0)) end
		return b
	end

	button("Vendre le minerai", "sell_raw", "outline", "ore")
	button("Vendre les lingots", "sell_ingot", "outline", "ingot")
	button("Tout vendre", "sell_all", "primary")

	local total = vgui.Create("MRPLabel", f.Body)
	total:Dock(BOTTOM)
	total:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	total:SetRole("BodyStrong")
	total:SetText("")

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.S(MRP.Space.XS))

	local rows = {}
	for i, o in ipairs(M.Ores) do
		local row = list:Add("MRPListItem")
		row:SetCursor("arrow")
		rows[i] = row
	end

	local function refresh()
		if not IsValid(f) then return end

		for i, o in ipairs(M.Ores) do
			local raw, crushed, ingot = M.Bag.raw[i], M.Bag.crushed[i], M.Bag.ingot[i]

			rows[i]:SetLabel(("%s : lingot %s, concassé %s, brut %s, cours %d %%"):format(
				o.name, MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "ingot", i))), MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "crushed", i))),
				MRP.Money(math.floor(M.SellPrice(LocalPlayer(), "raw", i))), math.Round(M.Market(i) * 100)))

			if raw + crushed > 0 then
				rows[i]:SetMeta(("%d concassés, %d bruts"):format(crushed, raw))
				rows[i]:SetMuted(false)
			else
				rows[i]:SetMeta("-")
				rows[i]:SetMuted(true)
			end
		end

		local left = math.max(0, GetGlobal2Float("mrpMinerMarketEnd", 0) - CurTime())
		total:SetText(("Minerai du sac : %s. Lingots à poser devant le négociant, nouveau cours dans %s"):format(MRP.Money(M.BagValue()), MRP.Clock(left)))
	end

	refresh()

	 
	timer.Create("MRP_Miner.MarketUI", 0.5, 0, function()
		if not IsValid(f) then return timer.Remove("MRP_Miner.MarketUI") end
		refresh()
	end)
end

