-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/cl_shop.lua












MRP_NPCStore = MRP_NPCStore or {}

local CFG = MRP_NPCStore.Config

 
 
 

 
local function wallet()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply.getDarkRPVar then return 0 end

	return ply:getDarkRPVar("money") or 0
end

 
local function kindIcon(kind)
	local def = MRP_NPCStore.KindByID[kind or ""]

	return def and def.icon or "menu"
end

 
local function visibleProducts(category, search)
	local out = {}

	for _, product in ipairs(category.products or {}) do
		if product.enabled then
			if search == "" or string.find(string.lower(product.name), search, 1, true) then
				out[#out + 1] = product
			end
		end
	end

	return out
end

 
 
 

local CARD = {}

function CARD:Init()
	self:SetText("")

	self.Model = vgui.Create("DModelPanel", self)
	self.Model:SetMouseInputEnabled(false)
	self.Model:SetAnimated(false)
	self.Model.LayoutEntity = function(panel, ent)
		 
		if not self:IsHovered() then return end

		ent:SetAngles(Angle(0, RealTime() * 40 % 360, 0))
	end

	 
	 
	 
	if MRP.Photo then
		MRP.Photo.Wrap(self.Model, { live = function() return self:IsHovered() end })
	end

	self.Buy = vgui.Create("MRPButton", self)
	self.Buy:SetLabel("Acheter")
	 
	 
	self.Buy:SetVariant("secondary")
	self.Buy:SetIcon("plus")
	self.Buy:SetButtonSize("sm")
	self.Buy.DoClick = function() self:OnBuy() end
end

 
function CARD:OnBuy() end

function CARD:Setup(product)
	self.m_product = product

	local model = product.model or CFG.FallbackModel

	self.Model:SetModel(model)

	local ent = self.Model:GetEntity()

	if IsValid(ent) and MRP_NPCStore.ProductSkin then ent:SetSkin(MRP_NPCStore.ProductSkin(product)) end

	if IsValid(ent) then
		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		self.Model:SetFOV(38)
		self.Model:SetCamPos(center + Vector(size * 1.6, size * 1.6, size * 1.1))
		self.Model:SetLookAt(center)
	end

	self.m_allowed = MRP_NPCStore.JobAllowed(LocalPlayer(), product)

	self.Buy:SetEnabled(self.m_allowed)

	if not self.m_allowed then
		local names = {}

		for _, job in ipairs(product.jobs) do
			names[#names + 1] = MRP_NPCStore.JobName(job)
		end

		self:MRPTooltip("Réservé à : " .. table.concat(names, ", "))
	end

	return self
end

function CARD:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)
	local buttonH = self.Buy:GetTall()

	self.Model:SetPos(pad, pad)
	self.Model:SetSize(w - pad * 2, h * 0.44)

	self.Buy:SetPos(pad, h - pad - buttonH)
	self.Buy:SetWide(w - pad * 2)
end

function CARD:Paint(w, h)
	local product = self.m_product

	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local radius = MRP.S(MRP.Radius.MD)

	 
	 
	 
	 
	 
	 
	 
	 
	 
	MRP.Draw.Shadow(0, 0, w, h, radius,
		hover > 0.5 and MRP.Elevation.Medium or MRP.Elevation.Low)

	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Color.Elevated)

	MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin),
		MRP.Mix(MRP.Color.BorderSoft, MRP.Color.Text, hover))

	if not product then return end

	local pad = MRP.S(MRP.Space.SM)
	local y = pad + h * 0.44 + MRP.S(MRP.Space.XS)
	local width = w - pad * 2

	MRP.Draw.Text(MRP.Truncate(product.name, MRP.Font.BodyStrong, width),
		MRP.Font.BodyStrong, pad, y, MRP.Color.Text)

	y = y + MRP.LineHeight("BodyStrong")

	if product.desc ~= "" then
		MRP.Draw.Text(MRP.Truncate(product.desc, MRP.Font.Small, width),
			MRP.Font.Small, pad, y, MRP.Color.TextMuted)
	end

	 
	local price = MRP_NPCStore.Money(product.price)
	local priceY = self.Buy:GetY() - MRP.LineHeight("Money") - MRP.S(MRP.Space.XXS)

	MRP.Draw.Text(price, MRP.Font.Money, pad, priceY, MRP.Color.Money)

	 
	 
	 
	local iconSize = MRP.S(16)

	MRP.Icon(kindIcon(product.kind), w - pad - iconSize, priceY + MRP.S(2),
		iconSize, MRP.Color.TextDisabled)

	if not self.m_allowed then
		MRP.Draw.RoundedBox(pad, pad, MRP.S(26), MRP.S(26), MRP.S(MRP.Radius.SM),
			MRP.Color.DangerSoft)
		MRP.Icon("lock", pad + MRP.S(5), pad + MRP.S(5), MRP.S(16), MRP.Color.Danger)
	end
end

vgui.Register("MRPStoreCard", CARD, "DButton")

 
 
 

local DETAIL_WIDTH = 520

local function openDetail(product, onBuy, opts)
	opts = opts or {}

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(product.name)
	frame:SetSubtitle(MRP_NPCStore.KindByID[product.kind].label)
	frame:SetBodyPadding(MRP.Space.LG)

	 
	 
	 
	frame:SetSize(math.min(MRP.S(DETAIL_WIDTH), ScrW() * 0.9), MRP.S(400))

	local preview = vgui.Create("DModelPanel", frame.Body)
	preview:Dock(TOP)
	preview:SetTall(MRP.S(170))
	preview:SetModel(product.model or CFG.FallbackModel)
	preview.LayoutEntity = function(_, ent)
		ent:SetAngles(Angle(0, RealTime() * 30 % 360, 0))
	end

	local ent = preview:GetEntity()

	if IsValid(ent) and MRP_NPCStore.ProductSkin then ent:SetSkin(MRP_NPCStore.ProductSkin(product)) end

	if IsValid(ent) then
		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		preview:SetFOV(38)
		preview:SetCamPos(center + Vector(size * 1.6, size * 1.6, size * 1.1))
		preview:SetLookAt(center)
	end

	local column = vgui.Create("MRPColumn", frame.Body)
	column:Dock(TOP)
	column:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	column:SetGap(MRP.Space.MD)

	local desc

	if product.desc ~= "" then
		desc = column:Add("MRPLabel")
		desc:SetRole("Body")
		desc:SetColor(MRP.Color.TextMuted)
		desc:SetWrap(true)
		desc:SetAutoHeight(true)
		desc:SetText(product.desc)
	end

	 
	 
	 
	local maximum = MRP_NPCStore.PurchaseMax(product)
	local quantity

	if maximum > 1 then
		quantity = column:Add("MRPSlider")
		quantity:SetLabel("Quantité")
		quantity:SetMin(1)
		quantity:SetMax(maximum)
		quantity:SetDecimals(0)
		quantity:SetValue(1, true)
	end

	local function count()
		return quantity and math.floor(quantity:GetValue() or 1) or 1
	end

	 
	 
	 
	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(TOP)
	footer:DockMargin(0, MRP.S(MRP.Space.LG), 0, 0)
	footer:SetAlign("between")

	local total = footer:Add("MRPLabel")
	total:SetRole("MoneyLarge")
	total:SetColor(MRP.Color.Money)

	local actions = footer:Add("MRPRow")
	actions:SetAlign("right")

	local cancel = actions:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Fermer")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local buy = actions:Add("MRPButton")
	buy:SetLabel(opts.label or "Acheter")
	buy:SetIcon(opts.icon or "check")
	buy:SizeToLabel()
	buy.DoClick = function()
		onBuy(count())

		frame:Close()
	end

	actions:SetWide(cancel:GetWide() + MRP.S(actions:GetGap()) + buy:GetWide())
	actions:SizeToChildren()

	local function refresh()
		total:SetText(MRP_NPCStore.Money(product.price * count()))
		total:SizeToContentsX()
		total:SizeToContentsY()
		footer:InvalidateLayout()
	end

	if quantity then quantity.OnValueChanged = refresh end

	refresh()

	 
	 
	for _ = 1, 3 do
		frame:InvalidateLayout(true)
		frame.Body:InvalidateLayout(true)
		if desc then desc:InvalidateLayout(true) end
		column:InvalidateLayout(true)
		footer:InvalidateLayout(true)
	end

	local tall = 0

	for _, child in ipairs(frame.Body:GetChildren()) do
		if child:IsVisible() then
			local _, top, _, bottom = child:GetDockMargin()

			tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
		end
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()

	return frame
end

 
MRP_NPCStore.OpenDetail = openDetail

 
 
 

 
 
 
local function requestBuy(product, quantity)
	quantity = math.Clamp(math.floor(tonumber(quantity) or 1), 1, MRP_NPCStore.PurchaseMax(product))

	local function send()
		net.Start("mrp_npcstore.Buy")
			net.WriteUInt(product.id, 32)
			net.WriteUInt(quantity, 8)
		net.SendToServer()
	end

	local total = product.price * quantity
	local threshold = MRP_NPCStore.ConfirmOver()

	if threshold > 0 and total >= threshold then
		return MRP.Confirm("Confirmer l'achat",
			("%s ×%d pour %s ?"):format(product.name, quantity, MRP_NPCStore.Money(total)), send)
	end

	send()
end

 
 
 

 
 
 
function MRP_NPCStore.OpenShop(npc)
	if IsValid(MRP_NPCStore.Shop) then MRP_NPCStore.Shop:Remove() end
	if not IsValid(npc) then return end

	local title = npc:GetStoreTitle()

	if title == "" then title = MRP_NPCStore.DefaultTitle() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle("Payé comptant, emporté tout de suite.")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.7, 0.8, 900, 600, 1500, 1000)
	frame:SetBodyPadding(MRP.Space.XS)
	frame:Open()

	MRP_NPCStore.Shop = frame

	 
	 
	local backdrop = vgui.Create("MRPStoreBackdrop", frame.Body)
	backdrop:Dock(FILL)
	backdrop:DockPadding(MRP.S(MRP.Space.MD), MRP.S(MRP.Space.MD),
		MRP.S(MRP.Space.MD), MRP.S(MRP.Space.MD))

	local selected, search = nil, ""

	 
	local left = vgui.Create("Panel", backdrop)
	left:Dock(LEFT)
	left:SetWide(MRP.S(250))
	left.Paint = function() end

	local purse = vgui.Create("MRPPanel", left)
	purse:Dock(TOP)
	purse:SetTall(MRP.S(74))
	purse:SetVariant("elevated")
	purse.Paint = function(panel, w, h)
		MRP.PaintSurface(panel, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

		local pad = MRP.S(MRP.Space.SM)

		MRP.Draw.Text("Porte-monnaie", MRP.Font.Caption, pad, pad, MRP.Color.TextMuted)
		MRP.Draw.Text(MRP_NPCStore.Money(wallet()), MRP.Font.Money,
			pad, pad + MRP.LineHeight("Caption"), MRP.Color.Money)
	end

	 
	if MRP_NPCStore.RobEnabled() then
		local rob = vgui.Create("MRPButton", left)
		rob:Dock(BOTTOM)
		rob:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		rob:SetVariant("danger")
		rob:SetIcon("warning")
		rob:SetLabel("Braquer la caisse")
		rob:MRPTooltip("Le serveur vérifiera que vous êtes en état de le faire")
		rob.DoClick = function()
			MRP.Confirm("Braquer l'épicier",
				("Vous devrez rester sur place %s, et la police sera prévenue.")
					:format(MRP_NPCStore.Duration(MRP_NPCStore.RobDuration())), function()
					net.Start("mrp_npcstore.Rob")
					net.SendToServer()

					frame:Close()
				end)
		end
	end

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", backdrop)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local searchBox = vgui.Create("MRPSearch", right)
	searchBox:Dock(TOP)
	searchBox:SetPlaceholder("Chercher un produit…")

	local shelf = vgui.Create("MRPScrollPanel", right)
	shelf:Dock(FILL)
	shelf:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	shelf:SetItemSpacing(MRP.Space.SM)

	local refreshShelf, refreshCategories

	 
	function refreshShelf()
		shelf:Clear()

		local category = selected and MRP_NPCStore.FindCategory(selected)

		if not category then
			local none = shelf:Add("MRPEmptyState")
			none:SetTall(MRP.S(260))
			none:SetTitle("Choisissez un rayon")
			none:SetDescription("La colonne de gauche liste ce que vend l'épicier.")
			none:SetIcon("menu")

			return
		end

		local products = visibleProducts(category, search)

		if #products == 0 then
			local none = shelf:Add("MRPEmptyState")
			none:SetTall(MRP.S(260))
			none:SetTitle(search ~= "" and "Rien de ce nom-là" or "Rayon vide")
			none:SetDescription(search ~= ""
				and "Essayez un autre mot, ou changez de rayon."
				or "L'épicier n'a rien mis en rayon ici.")
			none:SetIcon("search")

			return
		end

		local grid = shelf:Add("MRPGrid")
		grid:SetMinColumn(230)
		grid:SetGap(MRP.Space.SM)
		grid:SetRowHeight(300)

		local cards = {}

		for _, product in ipairs(products) do
			local card = grid:Add("MRPStoreCard")
			card:Setup(product)
			card.DoClick = function()
				if not MRP_NPCStore.JobAllowed(LocalPlayer(), product) then
					return MRP.Notify("Votre métier ne donne pas droit à ce produit.", "warning")
				end

				openDetail(product, function(quantity) requestBuy(product, quantity) end)
			end
			card.OnBuy = function() requestBuy(product, 1) end

			cards[#cards + 1] = card
		end

		MRP.StaggerIn(cards, 0.02)
	end

	 
	function refreshCategories()
		list:Clear()

		local catalog = MRP_NPCStore.GetCatalog()
		local first = nil
		local any = false

		 
		 
		local shop = MRP_NPCStore.ShopOfNPC(npc)

		for _, category in ipairs(catalog.categories) do
			if category.enabled and MRP_NPCStore.InShop(category, shop) then
				local count = #visibleProducts(category, "")

				any = true
				first = first or category.id

				local row = list:Add("MRPListItem")
				row:SetLabel(category.name)
				row:SetIcon(category.icon)
				row:SetMeta(count > 0 and tostring(count) or "0")
				row:SetMuted(count == 0)
				row:SetSelected(selected == category.id)
				row.DoClick = function()
					selected = category.id

					refreshCategories()
					refreshShelf()
				end
			end
		end

		if not any then
			local none = list:Add("MRPEmptyState")
			none:SetTall(MRP.S(200))
			none:SetTitle("Boutique vide")
			none:SetDescription("Le catalogue n'a pas encore été rempli.")
			none:SetIcon("info")

			return
		end

		if not selected or not MRP_NPCStore.FindCategory(selected) then
			selected = first

			refreshCategories()
			refreshShelf()
		end
	end

	searchBox.OnSearch = function(_, text)
		search = string.lower(string.Trim(text or ""))

		refreshShelf()
	end

	 
	 
	 
	 
	 
	 
	backdrop.Think = function()
		if not IsValid(frame) then return end
		if not IsValid(npc) then return frame:Close() end

		local ply = LocalPlayer()

		if not IsValid(ply) then return end

		local reach = MRP_NPCStore.UseDistance() * 1.3

		if ply:GetPos():DistToSqr(npc:GetPos()) > reach * reach then
			frame:Close()
		end
	end

	MRP.Sync.OnChange(MRP_NPCStore.SyncKey, "shop", function()
		if not IsValid(frame) then return end

		refreshCategories()
		refreshShelf()
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_NPCStore.SyncKey, "shop")

		net.Start("mrp_npcstore.Close")
		net.SendToServer()

		MRP_NPCStore.Shop = nil
	end

	refreshCategories()
	refreshShelf()
end

net.Receive("mrp_npcstore.Open", function()
	local npc = net.ReadEntity()

	 
	 
	if IsValid(npc) then return MRP_NPCStore.OpenShop(npc) end

	timer.Simple(0.1, function()
		if IsValid(npc) then MRP_NPCStore.OpenShop(npc) end
	end)
end)

net.Receive("mrp_npcstore.Close", function()
	if IsValid(MRP_NPCStore.Shop) then MRP_NPCStore.Shop:Close() end
end)

