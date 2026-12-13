-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/cl_shop.lua















local S = MRP_Style

local ui

local TIER_BADGE = { classique = "neutral", signature = "brand" }

 
local ORIGIN = {
	walk = { id = "", kind = "walk", name = "D'origine", desc = "La démarche de tout le monde." },
	run = { id = "", kind = "run", name = "D'origine", desc = "La course de tout le monde." },
	idle = { id = "", kind = "idle", name = "D'origine", desc = "La façon de se tenir de tout le monde." },
	face = { id = "", kind = "face", name = "Neutre", desc = "Le visage au repos." },
}

local function nameOf(item)
	return item.id == "" and item.name or S.Name(item)
end

local function isWorn(item)
	return S.MyWorn(item.kind) == item.id
end

 
 
 

local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetTall(MRP.S(92))
end

function CARD:SetItem(item) self.item = item end





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

function CARD:Paint(w, h)
	local item = self.item
	if not item then return end

	local r = MRP.S(MRP.Radius.LG)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local selected = ui and ui.selected == item
	local sel = MRP.Motion(self, "sel", selected and 1 or 0, MRP.Speed.Fast)

	 
	local card = vif("CardBegin", self, w, h, { selected = selected })
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, math.max(hover, sel)))

		if sel > 0.01 then
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Alpha(MRP.Color.Text, 255 * sel))
		end
	end

	local pad = MRP.S(MRP.Space.SM)
	local kind = S.KindById[item.kind]
	local icon = MRP.S(20)

	MRP.Icon(kind and kind.icon or "star", pad, pad + MRP.S(2), icon,
		item.tier == "signature" and MRP.Color.Accent or MRP.Color.TextMuted)

	draw.SimpleText(MRP.Truncate(nameOf(item), MRP.Font.BodyStrong, w - pad * 3 - icon), MRP.Font.BodyStrong,
		pad * 2 + icon, pad, MRP.Color.Text)

	local line, col

	if isWorn(item) then
		line, col = "Porté", MRP.Color.Success
	elseif S.IsMine(item.id) then
		line, col = "Possédé", MRP.Color.Success
	else
		local price = S.PriceFor(LocalPlayer(), item)
		line = price and (price == 0 and "Gratuit" or MRP.Money(price)) or "Pas en vente"
		col = price and MRP.Color.TextSoft or MRP.Color.TextMuted
	end

	draw.SimpleText(line, MRP.Font.Small, pad, h - pad - MRP.S(20), col)

	if isWorn(item) then
		MRP.Icon("check", w - pad - MRP.S(18), h - pad - MRP.S(19), MRP.S(18), MRP.Color.Success)
	elseif item.tier == "signature" then
		draw.SimpleText("Signature", MRP.Font.Caption or MRP.Font.Small, w - pad, h - pad - MRP.S(18),
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	end
	vif("CardEnd", self, card)
end

function CARD:DoClick()
	if not ui or not self.item then return end

	MRP.Play("Select")
	S.ShopSelect(self.item)
end

vgui.Register("MRPStyleCard", CARD, "DButton")

 
 
 

local function visible(item)
	if item.id == "" then return true end

	if ui.mode == "wardrobe" then return S.IsMine(item.id) end

	 
	return S.Price(item) ~= nil or S.IsMine(item.id)
end

local function listFor(kind)
	local out = { ORIGIN[kind] }

	for _, item in ipairs(S.OfKind(kind)) do
		if visible(item) then out[#out + 1] = item end
	end

	return out
end

local function refreshGrid()
	if not ui or not IsValid(ui.grid) then return end

	ui.grid:Clear()

	for _, item in ipairs(listFor(ui.kind)) do
		local card = vgui.Create("MRPStyleCard", ui.grid)
		card:SetItem(item)
	end

	ui.grid:InvalidateLayout(true)

	local kind = S.KindById[ui.kind]

	if IsValid(ui.kindTitle) then ui.kindTitle:SetText(kind.name) end
	if IsValid(ui.kindHelp) then ui.kindHelp:SetText(kind.help) end

	if IsValid(ui.empty) then
		ui.empty:SetVisible(ui.mode == "wardrobe" and #listFor(ui.kind) <= 1)
	end
end

local function refreshRail()
	if not ui then return end

	for id, row in pairs(ui.rail or {}) do
		if IsValid(row) then
			row:SetSelected(ui.kind == id)

			local worn = S.Get(S.MyWorn(id))
			row:SetMeta(worn and S.Name(worn) or nil)
		end
	end
end

 
 
 

local function addButton(row, label, variant, icon, fn)
	local b = row:Add("MRPButton")
	b:SetLabel(label)
	b:SetVariant(variant)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel()
	b.DoClick = fn

	return b
end

local function note(host, text)
	local l = host:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	return l
end

local function buildDetails()
	if not ui or not IsValid(ui.details) then return end

	local host = ui.details
	host:Clear()

	local item = ui.selected

	if not item then
		note(host, ui.mode == "wardrobe"
			and "Choisissez un style : votre personnage le montre tout de suite. Seuls ceux que vous possédez sont listés."
			or "Choisissez un style pour l'essayer. Rien n'est payé tant que vous n'achetez pas.")
		return
	end

	local head = host:Add("MRPRow")
	head:SetGap(MRP.Space.SM)
	head:SetAlign("between")

	local name = head:Add("MRPLabel")
	name:SetRole("H3")
	name:SetText(nameOf(item))
	name:SizeToContentsX()

	if item.tier then
		local tier = S.Tiers[item.tier] or S.Tiers.classique
		local badge = head:Add("MRPBadge")
		badge:SetVariant(TIER_BADGE[item.tier] or "neutral")
		badge:SetLabel(tier.name)
		badge:SizeToLabel()
	end

	local desc = host:Add("MRPLabel")
	desc:SetRole("Body")
	desc:SetWrap(true)
	desc:SetAutoHeight(true)
	desc:SetColor(MRP.Color.TextSoft)
	desc:SetText(item.desc or "")

	local row = host:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	local owned = S.IsMine(item.id)

	if isWorn(item) then
		local l = row:Add("MRPLabel")
		l:SetRole("Small")
		l:SetColor(MRP.Color.Success)
		l:SetText("C'est votre " .. S.KindById[item.kind].one .. " actuelle.")
		l:SizeToContentsX()

		if item.id ~= "" then
			addButton(row, "Revenir à l'origine", "ghost", "refresh", function()
				MRP.Play("Click")
				S.SendWear(item.kind, "")
			end)
		end
	elseif owned then
		addButton(row, "Choisir", "primary", "check", function()
			MRP.Play("Click")
			S.SendWear(item.kind, item.id)
		end)
	elseif ui.mode == "shop" and ui.kinds[item.kind] then
		local price = S.PriceFor(LocalPlayer(), item)

		if price then
			addButton(row, price == 0 and "Prendre" or ("Acheter " .. MRP.Money(price)), "primary", "money", function()
				MRP.Confirm("Acheter « " .. nameOf(item) .. " »",
					("%s pour %s. À vous sur tous vos personnages, et adoptée tout de suite par celui-ci.")
						:format(nameOf(item), price == 0 and "rien" or MRP.Money(price)),
					function() S.SendBuy(item) end,
					{ confirmLabel = "Acheter", variant = "primary" })
			end)
		else
			note(host, "Plus en vente pour le moment.")
		end
	else
		note(host, item.kind == "face"
			and "Les expressions s'achètent chez le chirurgien."
			or "Les démarches, courses et postures s'achètent chez un coach.")
	end

	if item.kind == "walk" and item.id ~= "" then
		note(host, "Se voit au pas normal, mains vides. En sprint, avec une arme en main ou accroupi, "
			.. "on reprend l'allure d'origine.")
	elseif item.kind == "run" and item.id ~= "" then
		note(host, "Se voit en sprint ({touche:+speed}), mains vides. Elle se combine avec votre démarche.")
	elseif item.kind == "idle" and item.id ~= "" then
		note(host, "Se voit à l'arrêt, mains vides.")
	end
end

 
 
 

local SHOW_FOR = { walk = "walk", run = "run", idle = "idle", face = "face" }

local function refreshPreview()
	if not ui or not IsValid(ui.preview) then return end

	local try = {}
	local item = ui.selected

	if item then try[item.kind] = item.id == "" and false or item end

	ui.preview:SetShow(SHOW_FOR[ui.kind] or "idle", try)
end

function S.ShopSelect(item)
	if not ui then return end

	ui.selected = item
	refreshPreview()
	buildDetails()
end

local function selectKind(kind)
	ui.kind = kind
	ui.selected = nil

	refreshRail()
	refreshGrid()
	refreshPreview()
	buildDetails()
end

 
 
 

local function buildRail(parent)
	local rail = parent:Add("MRPColumn")
	rail:Dock(TOP)
	rail:SetGap(MRP.Space.XXS)

	ui.rail = {}

	for _, kind in ipairs(S.Kinds) do
		if ui.mode == "wardrobe" or ui.kinds[kind.id] then
			local r = rail:Add("MRPListItem")
			r:SetLabel(kind.name)
			r:SetIcon(kind.icon)
			r.DoClick = function()
				MRP.Play("Tab")
				selectKind(kind.id)
			end

			ui.rail[kind.id] = r
		end
	end

	 
	 
	 
	if ui.mode == "shop" and ui.kinds.face and MRP_Tat and MRP_Tat.OpenShop then
		local r = rail:Add("MRPListItem")
		r:SetLabel("Cicatrices")
		r:SetIcon("edit")
		r.DoClick = function()
			MRP.Play("Tab")
			S.CloseShop()
			net.Start("mrp_tatouage.Clinic")
			net.SendToServer()
		end
	end

	 
	 
	 
	if ui.mode == "shop" and ui.kinds.face then
		hook.Run("MRP_Style.ClinicRail", function(label, icon, open)
			local r = rail:Add("MRPListItem")
			r:SetLabel(label)
			r:SetIcon(icon)
			r.DoClick = function()
				MRP.Play("Tab")
				S.CloseShop()
				open()
			end
		end)
	end
end

local function buildCenter(parent)
	ui.kindTitle = parent:Add("MRPLabel")
	ui.kindTitle:Dock(TOP)
	ui.kindTitle:SetRole("H2")
	ui.kindTitle:SetAutoHeight(true)

	ui.kindHelp = parent:Add("MRPLabel")
	ui.kindHelp:Dock(TOP)
	ui.kindHelp:DockMargin(0, MRP.S(MRP.Space.XXS), 0, MRP.S(MRP.Space.SM))
	ui.kindHelp:SetRole("Small")
	ui.kindHelp:SetColor(MRP.Color.TextMuted)
	ui.kindHelp:SetWrap(true)
	ui.kindHelp:SetAutoHeight(true)

	local scroll = parent:Add("MRPScrollPanel")
	scroll:Dock(FILL)

	ui.grid = scroll:Add("MRPGrid")
	ui.grid:SetMinColumn(210)
	ui.grid:SetGap(MRP.Space.SM)

	ui.empty = scroll:Add("MRPEmptyState")
	ui.empty:SetTall(MRP.S(200))
	ui.empty:SetTitle("Rien d'autre pour l'instant")
	ui.empty:SetDescription("Les démarches et postures s'achètent chez un coach, les expressions chez le chirurgien.")
	ui.empty:SetIcon("smiley")
	ui.empty:SetVisible(false)
end

local function buildStage(parent)
	local stage = parent:Add("MRPPanel")
	stage:Dock(FILL)
	stage:SetVariant("sunken")
	stage:SetRadius(MRP.Radius.XL)

	 
	 
	 
	local imm = hook.Run("MRP_Style.Cabine", stage)

	if IsValid(imm) then
		ui.preview = imm
	else
		ui.preview = vgui.Create("MRPStylePreview", stage)
		ui.preview:Dock(FILL)
		ui.preview:CopyPlayer(LocalPlayer())
	end

	local bar = vgui.Create("MRPRow", stage)
	bar:SetGap(MRP.Space.XS)

	local function viewButton(icon, tip, fn)
		local b = bar:Add("MRPIconButton")
		b:SetIcon(icon)
		b:SetSize(MRP.S(38), MRP.S(38))
		if b.MRPTooltip then b:MRPTooltip(tip) end
		b.DoClick = fn

		return b
	end

	viewButton("arrowright", "Le voir marcher", function()
		local try = ui.preview.m_try
		ui.preview:SetShow("walk", try)
	end)
	viewButton("user", "Le voir au repos", function()
		local try = ui.preview.m_try
		ui.preview:SetShow("idle", try)
	end)
	viewButton("smiley", "Voir le visage", function()
		local try = ui.preview.m_try
		ui.preview:SetShow("face", try)
	end)
	viewButton("refresh", "Remettre de face", function() ui.preview.m_yaw = 25 end)

	stage.PerformLayout = function(_, w)
		bar:SetSize(MRP.S(38) * 4 + MRP.S(MRP.Space.XS) * 3, MRP.S(38))
		bar:SetPos(w - bar:GetWide() - MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
	end

	local hint = vgui.Create("MRPLabel", stage)
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Glisser pour tourner, molette pour zoomer")
	hint:SizeToContentsX()
	hint:SizeToContentsY()

	stage.Think = function(self)
		hint:SetPos(MRP.S(MRP.Space.MD), self:GetTall() - hint:GetTall() - MRP.S(MRP.Space.SM))
	end
end

local function buildDetailsHost(parent)
	local card = parent:Add("MRPPanel")
	card:Dock(BOTTOM)
	card:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	local details = card:Add("MRPColumn")
	details:Dock(TOP)
	details:SetGap(MRP.Space.SM)
	ui.details = details

	card.Think = function(self)
		local want = details:GetTall() + MRP.S(MRP.Space.MD) * 2
		if math.abs(self:GetTall() - want) > 1 then self:SetTall(want) end
	end
end

function S.CloseShop()
	if ui and IsValid(ui.frame) then ui.frame:Close() end
end

 
 
 
function S.OpenShop(mode, kinds, title)
	if ui and IsValid(ui.frame) then ui.frame:Close() end

	kinds = kinds or {}

	local first

	for _, k in ipairs(S.Kinds) do
		if mode == "wardrobe" or kinds[k.id] then
			first = k.id
			break
		end
	end

	if not first then return end

	ui = { mode = mode, kinds = kinds, kind = first }

	local f = vgui.Create("MRPFrame")

	if mode == "shop" then
		local only = kinds.face and not kinds.walk and not kinds.idle and not kinds.run

		f:SetTitle(title ~= "" and title or (only and "Chirurgie esthétique" or "Coach en attitude"))
		f:SetSubtitle("Tout s'essaie sur vous avant de payer. Ce que vous achetez est à vous sur tous vos personnages.")
	else
		f:SetTitle("Mon style")
		f:SetSubtitle("Démarche, posture et expression de ce personnage, parmi ce que vous possédez.")
	end

	f:SetResponsiveSize(0.78, 0.82, 1040, 640, 1640, 980)
	ui.frame = f

	local body = f.Body

	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(220))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)
	buildRail(left)

	local right = vgui.Create("Panel", body)
	right:Dock(RIGHT)
	right:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	body.PerformLayout = function(_, w)
		right:SetWide(math.floor(w * 0.4))
	end

	buildDetailsHost(right)
	buildStage(right)

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)
	buildCenter(center)

	f.OnClose = function()
		ui = nil
	end

	f:Open()

	selectKind(first)
end

 
 
 

hook.Add("MRP_Style.MineChanged", "MRP_Style.Shop", function()
	if not ui then return end

	refreshGrid()
	buildDetails()
end)

 
local lastWorn = {}

hook.Add("Think", "MRP_Style.ShopWorn", function()
	if not ui then return end

	local changed = false

	for kind in pairs(S.NW) do
		local id = S.MyWorn(kind)

		if lastWorn[kind] ~= id then
			lastWorn[kind] = id
			changed = true
		end
	end

	if changed then
		refreshRail()
		buildDetails()
	end
end)

