-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_coffre.lua








local M = MRP_Miner

hook.Add("MRP.Inventory.TrunkBagExtra", "MRP_Miner.Trunk", function(content)
	if not M.Bool("trunk", true) then return end

	local total = M.BagTotal()

	 
	if total <= 0 and not (M.IsMiner and M.IsMiner(LocalPlayer())) then return end

	local p = content:Add("MRPPanel")
	p:Dock(TOP)
	p:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	p:SetVariant("outline")
	p:SetRadius(MRP.Radius.MD)
	p:SetPaddingEx(MRP.Space.MD, MRP.Space.XS, MRP.Space.XS, MRP.Space.XS)

	local btn
	if total > 0 then
		btn = p:Add("MRPButton")
		btn:Dock(RIGHT)
		btn:SetLabel("Tout charger dans le coffre")
		btn:SetIcon("arrowdown")
		btn:SetButtonSize("sm")
		btn:SizeToLabel()
		btn.DoClick = function()
			net.Start("mrp_miner.TrunkLoad")
			net.SendToServer()
		end
	end

	local texte = p:Add("MRPLabel")
	texte:Dock(FILL)
	texte:SetRole("Small")
	texte:SetColor(total > 0 and MRP.Color.Text or MRP.Color.TextMuted)
	texte:SetText(total > 0
		and ("Sac de mineur : %d pièce%s"):format(total, total > 1 and "s" or "")
		or "Sac de mineur vide")

	p:SetTall(math.max(MRP.S(MRP.Space.XS) * 2 + MRP.LineHeight("Title"),
		IsValid(btn) and (btn:GetTall() + MRP.S(MRP.Space.XS) * 2) or 0))
end)

 
hook.Add("MRP.Inventory.TrunkItemLabel", "MRP_Miner.Trunk", function(item)
	if item.class == M.Classes.sack then return "Remettre dans le sac de mineur" end
end)

 
hook.Add("MRP_Miner.BagChanged", "MRP_Miner.Trunk", function()
	if MRP_Inventory and MRP_Inventory.RefreshTrunkFrame then MRP_Inventory.RefreshTrunkFrame() end
end)

