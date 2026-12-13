-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/cl_editor.lua


























MRP_NPCStore = MRP_NPCStore or {}

local CFG = MRP_NPCStore.Config

 
 
 

 
local function jobList()
	local out = {}

	for _, team in pairs(RPExtraTeams or {}) do
		if team.command then
			out[#out + 1] = { command = team.command, name = team.name or team.command }
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	return out
end

 
local function iconNames()
	local out = {}

	for name in pairs(MRP.Icons or {}) do out[#out + 1] = name end

	table.sort(out)

	return out
end









MRP_NPCStore.NPCList = MRP_NPCStore.NPCList or {}

net.Receive("mrp_npcstore.NPCList", function()
	local list = MRP.Net.ReadTable(8192)

	MRP_NPCStore.NPCList = istable(list) and list or {}

	if isfunction(MRP_NPCStore.RefreshNPCPage) then MRP_NPCStore.RefreshNPCPage() end
end)

 
local function requestNPCs()
	net.Start("mrp_npcstore.NPCList")
	net.SendToServer()
end

 
 
 
 
local function defaultHoursText()
	if not MRP_NPCStore.HoursEnabled or not MRP_NPCStore.HoursEnabled() then
		return "les horaires sont coupés pour tout le serveur"
	end

	local label = MRP_NPCStore.DefaultHoursLabel and MRP_NPCStore.DefaultHoursLabel()

	return label and ("horaires par défaut : " .. label) or "ouvert en permanence"
end

 
local function draftFrom(catalog)
	local draft = { shops = {}, categories = {} }

	for _, shop in ipairs(catalog.shops or {}) do
		draft.shops[#draft.shops + 1] = table.Copy(shop)
	end

	for _, category in ipairs(catalog.categories or {}) do
		draft.categories[#draft.categories + 1] = table.Copy(category)
	end

	 
	 
	if #draft.shops == 0 then
		draft.shops[1] = { id = -1, name = CFG.DefaultShopName, enabled = true,
			dropDist = CFG.DropDistance.default, dropHeight = CFG.DropHeight.default }

		for _, category in ipairs(draft.categories) do category.shop = -1 end
	end

	return draft
end

 
 
 
 
 
 
 

local PICK_LIMIT = 150

 
 
 
local function openPicker(title, subtitle, items, onPick)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle)
	frame:SetResponsiveSize(0.36, 0.78, 520, 520, 760, 940)
	frame:Open()

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:SetPlaceholder("Nom ou classe…")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XXS)

	local function fill(query)
		list:GetCanvas():Clear()

		query = string.lower(string.Trim(query or ""))

		local shown, hidden = 0, 0

		for _, item in ipairs(items) do
			if query == "" or string.find(item.search, query, 1, true) then
				if shown >= PICK_LIMIT then
					hidden = hidden + 1
				else
					shown = shown + 1

					local row = list:Add("MRPListItem")
					row:SetLabel(item.label)
					row:SetMeta(item.meta)
					row:SetIcon(item.icon)
					row:SetTall(MRP.S(44))
					row.DoClick = function()
						frame:Close()
						onPick(item)
					end
				end
			end
		end

		if shown == 0 then
			local none = list:Add("MRPEmptyState")
			none:SetTall(MRP.S(220))
			none:SetTitle("Rien de ce nom-là")
			none:SetDescription("Essayez un autre mot, ou la classe exacte.")
			none:SetIcon("search")
		elseif hidden > 0 then
			local more = list:Add("MRPLabel")
			more:SetRole("Small")
			more:SetColor(MRP.Color.TextMuted)
			more:SetText(("… et %d autre(s) : affinez la recherche."):format(hidden))
		end
	end

	search.OnSearch = function(_, text) fill(text) end

	fill("")
	search:RequestFocus()
end

local function pickItem(label, class, model, icon, rank)
	return {
		label = label ~= "" and label or class, meta = class, icon = icon,
		class = class, model = isstring(model) and model ~= "" and model or nil,
		rank = rank or 3, search = string.lower(label .. " " .. class),
	}
end

local function sortItems(out)
	table.sort(out, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end

		return string.lower(a.label) < string.lower(b.label)
	end)

	return out
end

local function phrase(text)
	if not isstring(text) or text == "" then return "" end

	return language.GetPhrase(text)
end

 
local function weaponItems()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName

		if isstring(class) and MRP_NPCStore.WeaponSellable(class) then
			out[#out + 1] = pickItem(phrase(w.PrintName), class, w.WorldModel, "weapon",
				w.Spawnable and 1 or 2)
		end
	end

	return sortItems(out)
end

 
 
 
local function entityItems()
	local out, seen = {}, {}

	local function push(item)
		if seen[item.class] or MRP_NPCStore.IsClassDenied(item.class) then return end
		if string.find(item.class, "base", 1, true) then return end

		seen[item.class] = true
		out[#out + 1] = item
	end

	 
	 
	for _, def in pairs(DarkRPEntities or {}) do
		if istable(def) and isstring(def.ent) then
			push(pickItem(def.name or "", def.ent, def.model, "box", 1))
		end
	end

	for class, stored in pairs(scripted_ents.GetList()) do
		local t = istable(stored) and stored.t or {}

		push(pickItem(phrase(t.PrintName), class, t.Model, "box", t.Spawnable and 2 or 3))
	end

	for class, label in pairs({ item_healthkit = "Trousse de soins", item_healthvial = "Fiole de soins",
		item_battery = "Batterie d'armure", prop_physics = "Objet physique" }) do
		push(pickItem(label, class, nil, "box", 2))
	end

	return sortItems(out)
end

 
 
local FOOD_MODELS = {
	"models/props/cs_italy/bananna.mdl", "models/props/cs_italy/bananna_bunch.mdl",
	"models/props/cs_italy/orange.mdl", "models/props_junk/watermelon01.mdl",
	"models/props_junk/popcan01a.mdl", "models/props_junk/garbage_plasticbottle003a.mdl",
	"models/props_junk/garbage_milkcarton002a.mdl", "models/props_junk/garbage_milkcarton001a.mdl",
	"models/props_junk/glassbottle01a.mdl", "models/props_junk/garbage_glassbottle001a.mdl",
	"models/props_junk/garbage_glassbottle003a.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl",
	"models/props_junk/garbage_bag001a.mdl", "models/props_junk/garbage_metalcan001a.mdl",
	"models/props_junk/garbage_metalcan002a.mdl", "models/props_junk/garbage_plasticbottle001a.mdl",
	"models/props_junk/garbage_plasticbottle002a.mdl", "models/props/cs_office/coffee_mug.mdl",
	"models/props/cs_office/water_bottle.mdl", "models/food/burger.mdl", "models/food/hotdog.mdl",
	"models/props_junk/cardboard_box001a.mdl", "models/props_junk/cardboard_box004a.mdl",
}

 
local function modelItems(draft)
	local out, seen = {}, {}

	local function push(path, rank)
		path = MRP_NPCStore.CleanModel(path)

		if not path or seen[path] or not util.IsValidModel(path) then return end

		seen[path] = true

		local name = string.gsub(string.GetFileFromFilename(path), "%.mdl$", "")

		out[#out + 1] = { label = name, meta = path, icon = "image", model = path,
			rank = rank, search = path }
	end

	for _, category in ipairs(draft and draft.categories or {}) do
		for _, product in ipairs(category.products or {}) do push(product.model, 1) end
	end

	for _, path in ipairs(FOOD_MODELS) do push(path, 2) end

	return sortItems(out)
end

local function productCount(draft)
	local count = 0

	for _, category in ipairs(draft.categories) do
		count = count + #(category.products or {})
	end

	return count
end

 
 
 

 
 
 
local function openProductDialog(product, onSave, draft)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Produit")
	frame:SetSubtitle("Ce que le client voit en rayon, et ce qu'il emporte")
	frame:SetResponsiveSize(0.44, 0.84, 560, 560, 900, 1000)
	frame:Open()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local function title(text)
		local label = list:Add("MRPSectionTitle")
		label:SetText(text)
		label:SetTall(MRP.S(22))

		return label
	end

	 
	 
	local function field(label, value, placeholder, numeric)
		local caption = title(label)

		local entry = list:Add("MRPTextEntry")
		entry:SetPlaceholder(placeholder or "")
		entry:SetValue(value ~= nil and tostring(value) or "")

		if numeric then entry:SetNumeric(true) end

		entry.Caption = caption

		entry.ShowField = function(panel, state)
			panel:SetVisible(state)
			caption:SetVisible(state)
		end

		return entry
	end

	 
	local name = field("Nom", product.name, "Banane, Pack de munitions…")
	local desc = field("Description", product.desc, "Une ligne, pas un roman")

	 
	title("Genre")

	local kind = list:Add("MRPComboBox")
	kind:SetPlaceholder("Choisir…")

	for _, def in ipairs(MRP_NPCStore.Kinds) do
		kind:AddChoice(def.label, def.id, def.id == (product.kind or "food"))
	end

	local kindHelp = list:Add("MRPLabel")
	kindHelp:SetRole("Small")
	kindHelp:SetColor(MRP.Color.TextMuted)
	kindHelp:SetWrap(true)

	 
	local classTitle = title("Classe")

	local classPick = list:Add("MRPButton")
	classPick:SetVariant("secondary")
	classPick:SetIcon("search")
	classPick:SetLabel("Choisir dans la liste")

	local class = list:Add("MRPTextEntry")
	class:SetPlaceholder("ou tapez la classe : money_printer…")
	class:SetValue(product.class or product.ammotype or "")

	local modelTitle = title("Modèle")

	local modelPick = list:Add("MRPButton")
	modelPick:SetVariant("secondary")
	modelPick:SetIcon("image")
	modelPick:SetLabel("Choisir un modèle")

	local model = list:Add("MRPTextEntry")
	model:SetPlaceholder(CFG.FallbackModel)
	model:SetValue(product.model or "")

	local preview = list:Add("DModelPanel")
	preview:SetTall(MRP.S(160))
	preview:SetModel(product.model or CFG.FallbackModel)
	preview.LayoutEntity = function(_, ent)
		ent:SetAngles(Angle(0, RealTime() * 30 % 360, 0))
	end

	local function frameModel()
		local ent = preview:GetEntity()

		if not IsValid(ent) then return end

		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		preview:SetFOV(38)
		preview:SetCamPos(center + Vector(size * 1.6, size * 1.6, size * 1.1))
		preview:SetLookAt(center)
	end

	frameModel()

	local function showModel(path)
		model:SetValue(path)
		preview:SetModel(path)
		frameModel()
	end

	modelPick.DoClick = function()
		openPicker("Modèle", "Ceux du catalogue d'abord, puis ceux du jeu", modelItems(draft),
			function(item) showModel(item.model) end)
	end

	model.OnLoseFocus = function(entry) entry:OnEnter() end
	model.OnEnter = function(entry)
		local path = MRP_NPCStore.CleanModel(entry:GetValue())

		if not path then
			return MRP.Notify("Chemin de modèle refusé.", "danger")
		end

		preview:SetModel(path)
		frameModel()
	end

	 
	local price = field("Prix", product.price or 0, "0", true)
	local amount = field("Quantité par exemplaire", product.amount or 1,
		"Munitions données, chargeur fourni…", true)
	local energy = field("Énergie rendue", product.energy or 0, "0 à 100", true)
	local maxper = field("Maximum par joueur", product.maxper or 0,
		"0 : sans limite", true)

	 
	title("Réservé à certains métiers")

	local jobsNote = list:Add("MRPLabel")
	jobsNote:SetRole("Small")
	jobsNote:SetColor(MRP.Color.TextMuted)
	jobsNote:SetWrap(true)
	jobsNote:SetText("Aucune case cochée : tout le monde peut acheter.")
	jobsNote:SizeToContentsY()

	local chosen = {}

	for _, job in ipairs(product.jobs or {}) do chosen[job] = true end

	local jobsBox = list:Add("MRPCategory")
	jobsBox:SetTitle("Métiers")
	jobsBox:SetCount(table.Count(chosen))
	jobsBox:SetExpanded(table.Count(chosen) > 0, true)

	 
	 
	local jobsStack = jobsBox:Add("MRPColumn")
	jobsStack:SetGap(MRP.Space.XXS)

	for _, job in ipairs(jobList()) do
		local check = jobsStack:Add("MRPCheckBox")
		check:SetLabel(job.name)
		check:SetChecked(chosen[job.command] == true, true)
		check.OnChange = function(_, state)
			chosen[job.command] = state or nil

			jobsBox:SetCount(table.Count(chosen))
		end
	end

	 
	local enabled = list:Add("MRPToggle")
	enabled:SetLabel("En rayon")
	enabled:SetDescription("Décoché, le produit reste dans le catalogue mais " ..
		"n'apparaît plus dans la boutique.")
	enabled:SetChecked(product.enabled ~= false, true)

	 
	local function applyKind()
		local _, id = kind:GetSelected()
		local def = MRP_NPCStore.KindByID[id or "food"]

		if not def then return end

		kindHelp:SetText(def.help)
		kindHelp:SizeToContentsY()

		local wantsClass = def.fields.class or def.fields.ammotype

		classTitle:SetVisible(wantsClass)
		class:SetVisible(wantsClass)
		classPick:SetVisible(wantsClass == true)
		classPick:SetLabel(def.id == "weapon" and "Choisir une arme dans la liste"
			or "Choisir une entité dans la liste")
		classTitle:SetText(def.fields.ammotype and "Type de munition" or "Classe")
		class:SetPlaceholder(def.fields.ammotype and "pistol, smg1, ar2…"
			or "money_printer, weapon_pistol…")

		amount:ShowField(def.fields.ammo == true or def.fields.amount == true)
		energy:ShowField(def.fields.energy == true)

		list:InvalidateLayout(true)
	end

	kind.OnSelect = applyKind

	 
	 
	classPick.DoClick = function()
		local _, id = kind:GetSelected()
		local isWeapon = id == "weapon"

		openPicker(isWeapon and "Choisir une arme" or "Choisir une entité",
			isWeapon and "Toutes les armes installées, TFA comprises"
				or "Celles de DarkRP d'abord, puis tout ce qui est installé",
			isWeapon and weaponItems() or entityItems(), function(item)
				class:SetValue(item.class)

				if string.Trim(name:GetValue() or "") == "" and item.label ~= item.class then
					name:SetValue(item.label)
				end

				if item.model and util.IsValidModel(item.model) then showModel(item.model) end
			end)
	end

	applyKind()

	 
	local actions = vgui.Create("MRPRow", frame.Body)
	actions:Dock(BOTTOM)
	actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	actions:SetAlign("right")

	local cancel = actions:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local save = actions:Add("MRPButton")
	save:SetLabel("Valider")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		local _, kindID = kind:GetSelected()
		local def = MRP_NPCStore.KindByID[kindID or ""]

		if not def then
			return MRP.Notify("Choisissez un genre de produit.", "warning")
		end

		local jobs = {}

		for command in pairs(chosen) do jobs[#jobs + 1] = command end

		local draft = {
			id      = product.id,
			name    = name:GetValue(),
			desc    = desc:GetValue(),
			kind    = def.id,
			price   = tonumber(price:GetValue()) or 0,
			amount  = tonumber(amount:GetValue()) or 1,
			energy  = tonumber(energy:GetValue()) or 0,
			maxper  = tonumber(maxper:GetValue()) or 0,
			model   = model:GetValue(),
			enabled = enabled:GetChecked(),
			jobs    = jobs,
		}

		if def.fields.ammotype then
			draft.ammotype = class:GetValue()
		elseif def.fields.class then
			draft.class = class:GetValue()
		end

		 
		 
		local clean = MRP_NPCStore.CleanProduct(draft)

		if not clean then
			return MRP.Notify("Produit incomplet : nom, genre et classe sont " ..
				"obligatoires.", "danger")
		end

		onSave(clean)

		frame:Close()
	end
end

 
 
 

local ROW = {}

function ROW:Init()
	self:SetTall(MRP.S(76))
	self:SetVariant("elevated")
	self:SetRadius(MRP.Radius.MD)

	self.Buttons = {}

	for _, def in ipairs({
		{ key = "edit", icon = "edit", tip = "Modifier" },
		{ key = "up", icon = "arrowup", tip = "Monter" },
		{ key = "down", icon = "arrowdown", tip = "Descendre" },
		{ key = "remove", icon = "trash", tip = "Supprimer" },
	}) do
		local button = vgui.Create("MRPIconButton", self)
		button:SetIcon(def.icon)
		button:MRPTooltip(def.tip)
		button.DoClick = function() self:OnAction(def.key) end

		self.Buttons[#self.Buttons + 1] = button
	end
end

function ROW:Setup(index, product)
	self.m_index = index
	self.m_product = product

	return self
end

 
function ROW:OnAction(key) end

function ROW:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)
	local size = MRP.S(34)
	local x = w - pad

	for index = #self.Buttons, 1, -1 do
		x = x - size

		self.Buttons[index]:SetSize(size, size)
		self.Buttons[index]:SetPos(x, (h - size) / 2)

		x = x - MRP.S(MRP.Space.XXS)
	end

	self.m_right = x
end

function ROW:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

	local product = self.m_product

	if not product then return end

	local pad = MRP.S(MRP.Space.SM)
	local icon = MRP.S(22)
	local width = (self.m_right or w) - pad * 2 - icon

	local def = MRP_NPCStore.KindByID[product.kind]

	MRP.Icon(def and def.icon or "menu", pad, (h - icon) / 2, icon,
		product.enabled and MRP.Color.Primary or MRP.Color.TextDisabled)

	local left = pad * 2 + icon

	MRP.Draw.Text(MRP.Truncate(product.name, MRP.Font.BodyStrong, width),
		MRP.Font.BodyStrong, left, MRP.S(MRP.Space.SM),
		product.enabled and MRP.Color.Text or MRP.Color.TextDisabled)

	local detail = MRP_NPCStore.Money(product.price)

	if product.class then detail = detail .. " - " .. product.class end
	if product.ammotype then detail = detail .. " - " .. product.ammotype end
	if #product.jobs > 0 then detail = detail .. (" - %d métier(s)"):format(#product.jobs) end
	if not product.enabled then detail = detail .. " - hors rayon" end

	MRP.Draw.Text(MRP.Truncate(detail, MRP.Font.Small, width), MRP.Font.Small,
		left, MRP.S(MRP.Space.SM) + MRP.LineHeight("BodyStrong"), MRP.Color.TextMuted)
end

vgui.Register("MRPStoreProductRow", ROW, "MRPPanel")

 
 
 

function MRP_NPCStore.OpenEditor()
	if IsValid(MRP_NPCStore.Editor) then MRP_NPCStore.Editor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Catalogue de l'épicier")
	frame:SetSubtitle("Rayons, produits, prix et restrictions")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.74, 0.86, 960, 620, 1600, 1040)
	frame:Open()

	MRP_NPCStore.Editor = frame

	local draft = draftFrom(MRP_NPCStore.GetCatalog())
	local shopSel = draft.shops[1] and draft.shops[1].id or nil
	local selected = nil

	 
	 
	local nextTemp = -1

	local refreshCategories, refreshProducts, refreshShops

	 
	local tabs = vgui.Create("MRPTabs", frame.Body)
	tabs:Dock(TOP)
	tabs:AddTab("catalogue", "Catalogue", "menu")
	tabs:AddTab("npcs", "Épiciers", "user")

	 
	 
	 
	 
	local catalogPage = vgui.Create("Panel", frame.Body)
	catalogPage:Dock(FILL)
	catalogPage:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	catalogPage.Paint = function() end

	local npcPage = vgui.Create("Panel", frame.Body)
	npcPage:Dock(FILL)
	npcPage:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	npcPage:SetVisible(false)
	npcPage.Paint = function() end

	tabs.OnTabChanged = function(_, id)
		catalogPage:SetVisible(id == "catalogue")
		npcPage:SetVisible(id == "npcs")

		frame:SetSubtitle(id == "npcs"
			and "Les épiciers posés sur cette map, et leurs horaires"
			or "Rayons, produits, prix et restrictions")

		 
		 
		if id == "npcs" then requestNPCs() end
	end

	 
	 
	tabs:SetMemory("mrp_npcstore.editor")
	tabs:OnTabChanged(tabs:GetActiveTab())

	 
	local shopBar = vgui.Create("Panel", catalogPage)
	shopBar:Dock(TOP)
	shopBar:SetTall(MRP.S(40))
	shopBar:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	shopBar.Paint = function() end

	local shopBox = vgui.Create("MRPComboBox", shopBar)
	shopBox:Dock(LEFT)
	shopBox:SetWide(MRP.S(300))
	shopBox:SetPlaceholder("Boutique")

	local function barButton(label, icon, variant)
		local button = vgui.Create("MRPButton", shopBar)
		button:Dock(LEFT)
		button:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
		button:SetVariant(variant)
		button:SetIcon(icon)
		button:SetLabel(label)
		button:SizeToLabel()

		return button
	end

	local shopSettings = barButton("Réglages de la boutique", "settings", "secondary")
	local shopAdd = barButton("Nouvelle boutique", "plus", "ghost")
	local shopCopy = barButton("Dupliquer", "layers", "ghost")
	local shopRemove = barButton("Supprimer", "trash", "ghost")

	local shopNote = vgui.Create("MRPLabel", shopBar)
	shopNote:Dock(FILL)
	shopNote:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	shopNote:SetRole("Small")
	shopNote:SetColor(MRP.Color.TextMuted)

	 
	local left = vgui.Create("MRPPanel", catalogPage)
	left:Dock(LEFT)
	left:SetWide(MRP.S(260))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local addCategory = vgui.Create("MRPButton", left)
	addCategory:Dock(BOTTOM)
	addCategory:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	addCategory:SetVariant("secondary")
	addCategory:SetIcon("plus")
	addCategory:SetLabel("Ajouter un rayon")

	local categories = vgui.Create("MRPScrollPanel", left)
	categories:Dock(FILL)
	categories:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", catalogPage)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetTitle("Aucun rayon")
	empty:SetDescription("Commencez par en ajouter un : c'est ce qui range la boutique.")
	empty:SetIcon("menu")

	local editor = vgui.Create("Panel", right)
	editor:Dock(FILL)
	editor:SetVisible(false)
	editor.Paint = function() end

	local head = vgui.Create("MRPColumn", editor)
	head:Dock(TOP)
	head:SetGap(MRP.Space.XS)

	local catName = head:Add("MRPTextEntry")
	catName:SetPlaceholder("Nom du rayon")

	local catIcon = head:Add("MRPComboBox")
	catIcon:SetPlaceholder("Icône du rayon")

	for _, name in ipairs(iconNames()) do catIcon:AddChoice(name, name) end

	local catEnabled = head:Add("MRPToggle")
	catEnabled:SetLabel("Rayon ouvert")
	catEnabled:SetDescription("Fermé, le rayon disparaît de la boutique.")

	local productsTitle = vgui.Create("MRPSectionTitle", editor)
	productsTitle:Dock(TOP)
	productsTitle:SetTall(MRP.S(30))
	productsTitle:SetText("Produits")

	local footer = vgui.Create("MRPRow", editor)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("between")
	footer:SetTall(MRP.S(54))

	local products = vgui.Create("MRPScrollPanel", editor)
	products:Dock(FILL)
	products:SetItemSpacing(MRP.Space.XS)

	 
	local function currentShop()
		for _, shop in ipairs(draft.shops) do
			if shop.id == shopSel then return shop end
		end

		return nil
	end

	local function current()
		local category = selected and draft.categories[selected] or nil

		 
		if category and category.shop ~= shopSel then return nil end

		return category
	end

	 
	local function shopCategories()
		local out = {}

		for index, category in ipairs(draft.categories) do
			if category.shop == shopSel then out[#out + 1] = index end
		end

		return out
	end

	 
	local function collect()
		local category = current()

		if not category then return end

		category.name = catName:GetValue()
		category.enabled = catEnabled:GetChecked()

		local _, icon = catIcon:GetSelected()

		if icon then category.icon = icon end
	end

	function refreshProducts()
		products:Clear()

		local category = current()

		if not category then return end

		category.products = category.products or {}

		if #category.products == 0 then
			local none = products:Add("MRPEmptyState")
			none:SetTall(MRP.S(220))
			none:SetTitle("Rayon vide")
			none:SetDescription("Ajoutez un premier produit.")
			none:SetIcon("info")

			return
		end

		for index, product in ipairs(category.products) do
			local row = products:Add("MRPStoreProductRow")
			row:Setup(index, product)
			row.OnAction = function(_, key)
				if key == "edit" then
					return openProductDialog(table.Copy(product), function(updated)
						category.products[index] = updated

						refreshProducts()
					end, draft)
				end

				if key == "remove" then
					return MRP.Confirm("Supprimer le produit",
						("« %s » sera retiré du rayon."):format(product.name), function()
							table.remove(category.products, index)

							refreshProducts()
							refreshCategories()
						end)
				end

				local target = key == "up" and index - 1 or index + 1

				if target < 1 or target > #category.products then return end

				category.products[index], category.products[target] =
					category.products[target], category.products[index]

				refreshProducts()
			end
		end
	end

	local function loadCategory(index)
		collect()

		if index and (not draft.categories[index] or draft.categories[index].shop ~= shopSel) then
			index = nil
		end

		selected = index or shopCategories()[1]

		local category = current()

		if not category then
			empty:SetVisible(true)
			editor:SetVisible(false)

			return
		end

		empty:SetVisible(false)
		editor:SetVisible(true)

		catName:SetValue(category.name or "")
		catEnabled:SetChecked(category.enabled ~= false, true)
		catIcon:ChooseByData(category.icon or "menu", true)

		refreshCategories()
		refreshProducts()
	end

	function refreshCategories()
		categories:Clear()

		local mine = shopCategories()

		for position, index in ipairs(mine) do
			local category = draft.categories[index]
			local row = categories:Add("MRPListItem")
			row:SetLabel(category.name ~= "" and category.name or "Sans nom")
			row:SetIcon(category.icon or "menu")
			row:SetMeta(tostring(#(category.products or {})))
			row:SetMuted(category.enabled == false)
			row:SetSelected(selected == index)
			row.DoClick = function() loadCategory(index) end

			row.DoRightClick = function()
				local menu = DermaMenu()

				 
				 
				local function swap(other)
					if not other then return end

					collect()

					draft.categories[index], draft.categories[other] =
						draft.categories[other], draft.categories[index]

					 
					 
					selected = nil

					loadCategory(other)
				end

				menu:AddOption("Monter", function() swap(mine[position - 1]) end)
				menu:AddOption("Descendre", function() swap(mine[position + 1]) end)

				menu:AddOption("Supprimer", function()
					MRP.Confirm("Supprimer le rayon",
						("« %s » et ses %d produit(s) seront effacés.")
							:format(category.name, #(category.products or {})), function()
							table.remove(draft.categories, index)

							selected = nil

							loadCategory(nil)
						end)
				end)

				menu:Open()
			end
		end

		empty:SetVisible(#mine == 0)
		editor:SetVisible(#mine > 0 and current() ~= nil)
	end

	 
	local function shopLabel(shop)
		return shop.enabled == false and (shop.name .. " (fermée)") or shop.name
	end

	function refreshShops()
		shopBox:Clear()

		for _, shop in ipairs(draft.shops) do
			shopBox:AddChoice(shopLabel(shop), shop.id, shop.id == shopSel)
		end

		local shop = currentShop()

		 
		 
		 
		shopNote:SetText(shop and ("%sdépose %d u devant, %d u de haut")
			:format(shop.enabled == false and "Fermée - " or "",
				shop.dropDist or CFG.DropDistance.default, shop.dropHeight or CFG.DropHeight.default) or "")

		shopRemove:SetEnabled(#draft.shops > 1)
	end

	local function selectShop(id)
		collect()

		shopSel = id
		selected = nil

		refreshShops()
		loadCategory(nil)
	end

	shopBox.OnSelect = function(_, _, id) selectShop(id) end

	 
	 
	 
	 
	local function openShopDialog(shop, onDone)
		local dialog = vgui.Create("MRPFrame")
		dialog:SetTitle(shop.name ~= "" and shop.name or "Nouvelle boutique")
		dialog:SetSubtitle("Pris en compte à l'enregistrement du catalogue")
		dialog:SetResponsiveSize(0.3, 0.6, 460, 480, 640, 640)
		dialog:Open()

		local body = vgui.Create("MRPScrollPanel", dialog.Body)
		body:Dock(FILL)
		body:SetItemSpacing(MRP.Space.XS)

		local function caption(text)
			local label = body:Add("MRPSectionTitle")
			label:SetText(text)
			label:SetTall(MRP.S(22))
		end

		caption("Nom")
		local nameEntry = body:Add("MRPTextEntry")
		nameEntry:SetPlaceholder("Épicerie, Tabac, Quincaillerie…")
		nameEntry:SetValue(shop.name or "")

		local open = body:Add("MRPToggle")
		open:SetLabel("Boutique ouverte")
		open:SetDescription("Fermée, ses épiciers restent en place mais ne vendent plus rien.")
		open:SetChecked(shop.enabled ~= false, true)

		local dist, height = CFG.DropDistance, CFG.DropHeight

		caption(("Distance de dépose (%d à %d u)"):format(dist.min, dist.max))
		local distEntry = body:Add("MRPTextEntry")
		distEntry:SetNumeric(true)
		distEntry:SetValue(tostring(shop.dropDist or dist.default))

		caption(("Hauteur de dépose (%d à %d u)"):format(height.min, height.max))
		local heightEntry = body:Add("MRPTextEntry")
		heightEntry:SetNumeric(true)
		heightEntry:SetValue(tostring(shop.dropHeight or height.default))

		local note = body:Add("MRPLabel")
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted)
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetText("L'article acheté est posé devant l'épicier, à cette distance et à cette " ..
			"hauteur depuis ses pieds. 46 u le pose sur un comptoir ; sans comptoir, il tombe au sol.")

		local actions = vgui.Create("MRPRow", dialog.Body)
		actions:Dock(BOTTOM)
		actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		actions:SetAlign("right")

		local cancel = actions:Add("MRPButton")
		cancel:SetVariant("ghost")
		cancel:SetLabel("Annuler")
		cancel:SizeToLabel()
		cancel.DoClick = function() dialog:Close() end

		local ok = actions:Add("MRPButton")
		ok:SetLabel("Valider")
		ok:SetIcon("check")
		ok:SizeToLabel()
		ok.DoClick = function()
			local clean = MRP_NPCStore.CleanShop({
				id = shop.id, name = nameEntry:GetValue(), enabled = open:GetChecked(),
				dropDist = tonumber(distEntry:GetValue()), dropHeight = tonumber(heightEntry:GetValue()),
			})

			if not clean then
				return MRP.Notify("Donnez un nom à la boutique.", "warning")
			end

			clean.id = shop.id

			dialog:Close()
			onDone(clean)
		end
	end

	shopSettings.DoClick = function()
		local shop = currentShop()

		if not shop then return end

		openShopDialog(shop, function(clean)
			for index, other in ipairs(draft.shops) do
				if other == shop then draft.shops[index] = clean end
			end

			refreshShops()
		end)
	end

	shopAdd.DoClick = function()
		if #draft.shops >= CFG.MaxShops then
			return MRP.Notify(("Maximum %d boutiques."):format(CFG.MaxShops), "warning")
		end

		openShopDialog({ id = nextTemp, name = "", enabled = true }, function(clean)
			nextTemp = nextTemp - 1

			draft.shops[#draft.shops + 1] = clean

			selectShop(clean.id)
		end)
	end

	 
	 
	 
	 
	 
	 
	shopCopy.DoClick = function()
		local shop = currentShop()

		if not shop then return end

		if #draft.shops >= CFG.MaxShops then
			return MRP.Notify(("Maximum %d boutiques."):format(CFG.MaxShops), "warning")
		end

		collect()

		local mine = shopCategories()
		local products = 0

		for _, index in ipairs(mine) do
			products = products + #(draft.categories[index].products or {})
		end

		if #draft.categories + #mine > CFG.MaxCategories then
			return MRP.Notify(("Maximum %d rayons : la copie en ajouterait %d."):format(CFG.MaxCategories, #mine), "warning")
		end

		if productCount(draft) + products > CFG.MaxProducts then
			return MRP.Notify(("Maximum %d produits au total : la copie en ajouterait %d."):format(CFG.MaxProducts, products), "warning")
		end

		local copy = MRP_NPCStore.CleanShop({
			name = shop.name .. " (copie)", enabled = shop.enabled,
			dropDist = shop.dropDist, dropHeight = shop.dropHeight,
		})

		if not copy then return end

		copy.id = nextTemp
		nextTemp = nextTemp - 1

		 
		for index, other in ipairs(draft.shops) do
			if other == shop then table.insert(draft.shops, index + 1, copy) break end
		end

		 
		 
		for _, index in ipairs(mine) do
			local category = table.Copy(draft.categories[index])

			category.id = 0
			category.shop = copy.id

			for _, product in ipairs(category.products or {}) do product.id = 0 end

			draft.categories[#draft.categories + 1] = category
		end

		selectShop(copy.id)

		MRP.Notify(("« %s » dupliquée : %d rayon(s), %d produit(s). Renommez-la si besoin, puis enregistrez.")
			:format(shop.name, #mine, products), "success")
	end

	shopRemove.DoClick = function()
		local shop = currentShop()

		if not shop or #draft.shops <= 1 then return end

		local mine = shopCategories()
		local heir = nil

		for _, other in ipairs(draft.shops) do
			if other ~= shop then heir = heir or other end
		end

		MRP.Confirm("Supprimer la boutique",
			("« %s », ses %d rayon(s) et leurs produits seront effacés à l'enregistrement. " ..
				"Ses épiciers passeront à « %s »."):format(shop.name, #mine, heir.name), function()
				for i = #draft.categories, 1, -1 do
					if draft.categories[i].shop == shop.id then table.remove(draft.categories, i) end
				end

				for index, other in ipairs(draft.shops) do
					if other == shop then table.remove(draft.shops, index) break end
				end

				selectShop(heir.id)
			end)
	end

	addCategory.DoClick = function()
		if #draft.categories >= CFG.MaxCategories then
			return MRP.Notify(("Maximum %d rayons."):format(CFG.MaxCategories), "warning")
		end

		collect()

		draft.categories[#draft.categories + 1] = {
			id = 0, shop = shopSel, name = "Nouveau rayon", desc = "", icon = "menu",
			enabled = true, products = {},
		}

		loadCategory(#draft.categories)
	end

	 
	local addProduct = footer:Add("MRPButton")
	addProduct:SetVariant("secondary")
	addProduct:SetIcon("plus")
	addProduct:SetLabel("Ajouter un produit")
	addProduct:SizeToLabel()
	addProduct.DoClick = function()
		local category = current()

		if not category then return end

		if productCount(draft) >= CFG.MaxProducts then
			return MRP.Notify(("Maximum %d produits au total."):format(CFG.MaxProducts),
				"warning")
		end

		openProductDialog({
			id = 0, name = "", desc = "", kind = "food", price = 10,
			amount = 1, energy = 10, maxper = 0, enabled = true, jobs = {},
		}, function(product)
			category.products = category.products or {}
			category.products[#category.products + 1] = product

			refreshProducts()
			refreshCategories()
		end, draft)
	end

	local tools = footer:Add("MRPRow")
	tools:SetGap(MRP.Space.XS)

	local reset = tools:Add("MRPButton")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SetLabel("Annuler les modifications")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP.Confirm("Annuler les modifications",
			"Le brouillon sera remplacé par le catalogue enregistré.", function()
				draft = draftFrom(MRP_NPCStore.GetCatalog())

				if not currentShop() then shopSel = draft.shops[1] and draft.shops[1].id end

				selected = nil

				refreshShops()
				loadCategory(nil)
			end)
	end

	local save = tools:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		collect()

		net.Start("mrp_npcstore.Save")

		if not MRP.Net.WriteTable(draft) then
			net.SendToServer()    

			return MRP.Notify("Catalogue trop volumineux : retirez des produits " ..
				"ou raccourcissez les descriptions.", "danger")
		end

		net.SendToServer()
	end

	 
	 
	local wide = 0

	for index, child in ipairs(tools:GetChildren()) do
		wide = wide + child:GetWide()

		if index > 1 then wide = wide + MRP.S(MRP.Space.XS) end
	end

	tools:SetWide(wide)
	tools:SizeToChildren()
	footer:InvalidateLayout()

	 
	local npcIntro = vgui.Create("MRPLabel", npcPage)
	npcIntro:Dock(TOP)
	npcIntro:SetRole("Small")
	npcIntro:SetColor(MRP.Color.TextMuted)
	npcIntro:SetWrap(true)

	 
	 
	npcIntro:SetAutoHeight(true)
	npcIntro:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local npcList = vgui.Create("MRPScrollPanel", npcPage)
	npcList:Dock(FILL)
	npcList:SetItemSpacing(MRP.Space.SM)

	local npcEmpty = vgui.Create("MRPEmptyState", npcPage)
	npcEmpty:Dock(FILL)
	npcEmpty:SetTitle("Aucun épicier sur cette map")
	npcEmpty:SetDescription("Posez-en un avec mrp_npcstore_place, ou le bouton " ..
		"« Poser ici » de mrp_config.")
	npcEmpty:SetIcon("user")
	npcEmpty:SetVisible(false)

	 
	 
	 
	 
	 
	 
	local function pushHours(id, enabled, text)
		net.Start("mrp_npcstore.NPCHours")
			net.WriteUInt(id, 32)
			net.WriteBool(enabled)
			MRP.Net.WriteString(text or "", 32)
		net.SendToServer()
	end

	 
	 
	 
	local function buildNPCRow(npc)
		local block = npcList:Add("MRPColumn")
		block:SetGap(MRP.Space.XXS)

		local own = npc.from ~= nil and npc.to ~= nil

		local toggle = block:Add("MRPToggle")
		toggle:SetLabel(npc.shop and (npc.title .. " - " .. npc.shop) or npc.title)

		local range = block:Add("MRPTextEntry")
		range:SetPlaceholder("08:00-22:00")
		range:SetIcon("clock")
		range:SetValue(own and MRP.Time and MRP.Time.RangeLabel(npc.from, npc.to) or "")
		range:SetVisible(own)

		 
		 
		 
		local function describe(checked)
			toggle:SetDescription(checked
				and "Ces horaires-là l'emportent sur le réglage général."
				or ("Suit le réglage général (" .. defaultHoursText() .. ")."))
		end

		toggle:SetChecked(own, true)
		describe(own)

		toggle.OnChange = function(_, checked)
			range:SetVisible(checked)
			describe(checked)
			block:InvalidateLayout()

			if not checked then
				return pushHours(npc.id, false, "")
			end

			 
			 
			local value = string.Trim(range:GetValue() or "")

			if value ~= "" then pushHours(npc.id, true, value) end

			range:RequestFocus()
		end

		







		local function commit()
			if not toggle:GetChecked() then return end

			local value = string.Trim(range:GetValue() or "")

			if value == "" then return end

			if MRP.Time and isfunction(MRP.Time.ParseRange)
				and MRP.Time.ParseRange(value) == nil
			then
				return MRP.Notify("Horaires illisibles. Par exemple 08:00-22:00, " ..
					"22h-6h, ou 24/24.", "danger", 8)
			end

			pushHours(npc.id, true, value)
		end

		range.OnEnter = commit
		range.OnLoseFocus = commit
	end

	






	function MRP_NPCStore.RefreshNPCPage()
		if not IsValid(frame) or not IsValid(npcList) then return end

		npcList:GetCanvas():Clear()

		local list = MRP_NPCStore.NPCList or {}
		local any = #list > 0

		npcList:SetVisible(any)
		npcEmpty:SetVisible(not any)

		npcIntro:SetText(("%d épicier(s) sur %s, chacun suivi de sa boutique (elle se " ..
			"change dans sa fiche de l'éditeur de pose, {touche:@mrp_pose}). Sans horaires à lui, un épicier suit le réglage général (%s).")
			:format(#list, game.GetMap(), defaultHoursText()))

		for _, npc in ipairs(list) do buildNPCRow(npc) end
	end

	 
	 
	 
	MRP.Sync.OnChange(MRP_NPCStore.SyncKey, "editor", function()
		if not IsValid(frame) then return end

		 
		 
		local position = 1

		for index, shop in ipairs(draft.shops) do
			if shop.id == shopSel then position = index end
		end

		draft = draftFrom(MRP_NPCStore.GetCatalog())

		local shop = draft.shops[position] or draft.shops[1]

		shopSel = shop and shop.id or nil

		if selected and not current() then selected = nil end

		refreshShops()
		loadCategory(selected)
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_NPCStore.SyncKey, "editor")

		 
		 
		MRP_NPCStore.RefreshNPCPage = nil
		MRP_NPCStore.Editor = nil
	end

	refreshShops()
	loadCategory(nil)

	 
	 
	MRP_NPCStore.RefreshNPCPage()
	requestNPCs()
end

concommand.Add("mrp_npcstore_editor", function()
	MRP_NPCStore.OpenEditor()
end, nil, "Ouvre l'editeur de catalogue (le serveur refusera d'enregistrer sans le privilege)")

net.Receive("mrp_npcstore.OpenEditor", function()
	MRP_NPCStore.OpenEditor()
end)

