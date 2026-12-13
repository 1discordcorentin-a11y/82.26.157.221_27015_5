-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/cl_fouille.lua















MRP_Gold = MRP_Gold or {}

local NET = MRP_Gold.Net

 
 
local vue = -1

net.Receive(NET.FouilleVu, function()
	vue = net.ReadDouble()

	if MRP_Inventory and MRP_Inventory.RebuildSearch then
		MRP_Inventory.RebuildSearch()
	end
end)

hook.Add("MRP.Inventory.SearchExtra", "mrp_gold.fouille", function(content, target, canTake)
	if vue < 0 then return end

	 
	if vue <= 0 then
		local slot = content:Add("MRPPlaceholder")
		slot:Dock(TOP)
		slot:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		slot:SetIcon("gold")
		slot:SetTitle("Aucun Gold")
		slot:SetText("Cette personne n'a rien sur elle")

		return
	end

	local p = content:Add("MRPPanel")
	p:Dock(TOP)
	p:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	p:SetVariant("outline")
	p:SetRadius(MRP.Radius.LG)
	p:SetPadding(MRP.Space.MD)
	 
	 
	p:SetTall(MRP.S(MRP.Space.MD) * 2 + MRP.LineHeight("Label") + MRP.LineHeight("Money"))

	if canTake then
		local prendre = p:Add("MRPButton")
		prendre:Dock(RIGHT)
		prendre:SetWide(MRP.S(160))
		prendre:SetVariant("danger")
		prendre:SetIcon("gold")
		prendre:SetLabel("Prendre")

		prendre.DoClick = function()
			 
			 
			 
			net.Start(NET.FouillePrix)
			net.SendToServer()

			prendre:SetEnabled(false)
		end
	end

	local titre = p:Add("MRPLabel")
	titre:Dock(TOP)
	titre:SetRole("Label")
	titre:SetColor(MRP.Color.TextMuted)
	titre:SetText("Gold en poche")

	local val = p:Add("MRPLabel")
	val:Dock(TOP)
	val:SetRole("Money")
	val:SetColor(MRP.Color.Warning)
	val:SetText(MRP_Gold.Format(vue))
end)

