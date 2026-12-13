-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_manage.lua












local C = MRP_Cooking

local function dishRow(parent, pass, dish, index, st)
	local m = st and st.menu[dish.id]

	local row = parent:Add("MRPPanel")
	row:SetPadding(MRP.Space and MRP.Space.SM or 12)
	row:SetTall(MRP.S(150))

	local head = vgui.Create("Panel", row)
	head:Dock(TOP)
	head:SetTall(MRP.S(40))

	local toggle = vgui.Create("MRPToggle", head)
	toggle:Dock(RIGHT)
	toggle:SetWide(MRP.S(170))
	toggle:SetLabel("À la carte")
	toggle:SetChecked(m == nil or m.on, true)
	toggle.OnChange = function(_, on) C.SendManage("menu", index, on and 1 or 0) end

	local name = vgui.Create("MRPLabel", head)
	name:Dock(FILL)
	name:SetRole("BodyStrong")
	name:SetText(dish.name)

	local info = vgui.Create("MRPLabel", row)
	info:Dock(TOP)
	info:SetRole("Small")
	info:SetText(("Nourrit jusqu'à %d %%, %d couches"):format(dish.energy, #dish.parts))

	local foot = vgui.Create("Panel", row)
	foot:Dock(FILL)
	foot:DockMargin(0, MRP.S(6), 0, 0)

	local slider = vgui.Create("MRPSlider", foot)
	slider:Dock(FILL)
	slider:DockMargin(0, 0, MRP.S(16), 0)
	slider:SetLabel("Prix")
	slider:SetMin(dish.priceMin)
	slider:SetMax(dish.priceMax)
	slider:SetSuffix(" $")
	slider:SetValue(m and m.price or dish.price, true)
	slider.OnValueCommitted = function(_, v) C.SendManage("price", index, v) end

	return row
end

 
 
function C.OpenManage(pass)
	if IsValid(C.ManageFrame) then C.ManageFrame:Close() end

	local st = C.StateOf(pass)

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Ma cuisine")
	f:SetSubtitle("La carte, les prix, les produits")
	f:SetResponsiveSize(0.42, 0.72, 560, 520, 820, 900)
	f:SetVeil(false)
	f:Open()

	C.ManageFrame = f

	local top = vgui.Create("Panel", f.Body)
	top:Dock(TOP)
	top:SetTall(MRP.S(54))

	local crate = vgui.Create("MRPButton", top)
	crate:Dock(RIGHT)
	crate:SetButtonSize("sm")
	crate:SetLabel(("Livraison au frigo : %s"):format(MRP.Money(C.CratePrice())))
	crate:SetIcon("bag")
	crate:SizeToLabel()
	 
	crate:DockMargin(MRP.S(24), 0, 0, 0)
	crate.DoClick = function() C.SendManage("crate") end

	local open = vgui.Create("MRPToggle", top)
	open:Dock(FILL)
	open:SetLabel("Cuisine ouverte")
	open:SetChecked(st == nil or st.open, true)
	open.OnChange = function(_, on) C.SendManage("open", 0, on and 1 or 0) end

	local help = vgui.Create("MRPLabel", f.Body)
	help:Dock(TOP)
	help:DockMargin(0, MRP.S(6), 0, MRP.S(10))
	help:SetRole("Small")
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText(("Une livraison dépose à la passe un carton de %d produits : portez-le au frigo, puis {touche:+use} sur le frigo pour en sortir un ingrédient. "
		.. "Un plat terminé posé sur la passe se sert de lui-même : au plus ancien ticket de ce plat, sinon il est mis en vente au comptoir, au prix de la carte."):format(C.CrateUnits()))

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(8)

	for i, dish in ipairs(C.Dishes()) do
		dishRow(list, pass, dish, i, st)
	end

	 
	 
	hook.Add("MRP_Cooking.StateChanged", f, function(_, owner, state)
		if owner ~= LocalPlayer() or not IsValid(open) then return end
		open:SetChecked(state.open, true)
	end)
end

