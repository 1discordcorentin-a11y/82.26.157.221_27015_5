-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/cl_inventory.lua



















MRP_Gold = MRP_Gold or {}

local function hauteur()
	return MRP.S(MRP.Space.XS) * 2 + MRP.LineHeight("Title")
end

hook.Add("MRP.Inventory.BagExtra", "mrp_gold.bande", function(content)
	local etat = MRP_Gold.Mien()

	local p = content:Add("MRPPanel")
	p:Dock(TOP)
	p:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	p:SetVariant("outline")
	p:SetRadius(MRP.Radius.MD)
	p:SetPaddingEx(MRP.Space.MD, MRP.Space.XS, MRP.Space.MD, MRP.Space.XS)
	p:SetTall(hauteur())

	 
	if not etat.ok then
		 
		MRP_Gold.DemanderSiVide()

		local mot = p:Add("MRPLabel")
		mot:Dock(FILL)
		mot:SetRole("Small")
		mot:SetColor(MRP.Color.TextMuted)
		mot:SetText("Or : service indisponible")

		return
	end

	local vide = etat.poche <= 0

	 
	 
	 
	local val = p:Add("MRPLabel")
	val:Dock(RIGHT)
	val:SetRole("Title")
	val:SetAlign(TEXT_ALIGN_RIGHT)
	val:SetText(MRP_Gold.Format(etat.poche))
	val:SizeToContentsX(MRP.Space.SM)    

	if vide then
		val:SetColor(MRP.Color.TextMuted)
	else
		 
		 
		val:SetColor(MRP.Color.Warning)
	end

	 
	local texte = p:Add("MRPLabel")
	texte:Dock(FILL)
	texte:SetRole("Small")
	texte:SetColor(vide and MRP.Color.TextMuted or MRP.Color.Text)
	texte:SetText(vide and "Aucun or sur vous" or "Or sur vous")
end)

 
 
hook.Add("MRP.Gold.Synced", "mrp_gold.bande", function()
	if not MRP_Inventory or not MRP_Inventory.Rebuild then return end

	MRP_Inventory.Rebuild()
end)

