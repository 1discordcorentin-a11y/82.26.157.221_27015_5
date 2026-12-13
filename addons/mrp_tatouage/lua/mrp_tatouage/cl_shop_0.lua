-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/cl_shop.lua



































local T = MRP_Tat

T.Cart = T.Cart or {}
T.Carts = T.Carts or { tat = T.Cart, scar = {} }

 
 
MRP.IconImage("mirror", MRP.IconFile("mirror", "layers.png"))
MRP.IconImage("symmetry", MRP.IconFile("symmetry", "layers.png"))
T.Symmetry = T.Symmetry or false

local nextPair = 0

local ui

local function kind() return ui and ui.kind or "tat" end
local function K() return T.Kinds[kind()] end

 
local function wornAll()
	local lp = LocalPlayer()

	return T.ParseItems(IsValid(lp) and T.WornText(lp) or "")
end

 
local function worn()
	local out = {}

	for _, it in ipairs(wornAll()) do
		if T.KindOf(it) == kind() then out[#out + 1] = it end
	end

	return out
end

 
local function setCart(list)
	T.Cart = list
	T.Carts[kind()] = list
end

local function cartTotal()
	local total = 0

	for _, it in ipairs(T.Cart) do total = total + (T.PriceFor(LocalPlayer(), T.DesignById[it.design]) or 0) end

	return total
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

local function note(host, text, col)
	local l = host:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(col or MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	return l
end

local function selected()
	if not ui or not ui.sel then return nil end

	if ui.sel.kind == "cart" then return T.Cart[ui.sel.i] end

	return worn()[ui.sel.i]
end

local function itemLabel(it)
	local d, r = T.DesignById[it.design], T.RegionById[it.region]

	return ("%s - %s"):format(d and d.name or it.design, r and r.name:lower() or it.region)
end

 
 
 

local function refreshPreview(focus)
	if not ui or not IsValid(ui.preview) then return end

	local list = {}

	for _, it in ipairs(wornAll()) do list[#list + 1] = it end
	for _, it in ipairs(T.Cart) do list[#list + 1] = it end

	ui.preview:SetTattoos(list)

	 
	if focus == true then ui.preview:FocusItem(selected()) end
end

local function refreshHint()
	if not ui or not IsValid(ui.stage) then return end

	local text

	if ui.armed then
		text = ("Cliquez sur le corps pour poser « %s » ; Échap ou un autre motif pour changer"):format(
			T.DesignById[ui.armed].name)
	elseif ui.sel and ui.sel.kind == "cart" then
		text = "Maj + clic gauche glissé : déplacer " .. K().the .. ", Maj + molette : taille, Ctrl + molette : rotation"
			.. ", clic sur le corps : le poser ailleurs"
	else
		text = "Choisissez " .. (kind() == "scar" and "une cicatrice" or "un motif") .. " à gauche, puis cliquez sur le corps ; clic gauche glissé : tourner"
			.. ", clic droit glissé : déplacer la vue, molette : zoomer"
	end

	ui.stage:SetHint(text)
end

 
 
 

local buildDetails, refreshGrid

local SLIDERS = {
	{ key = "t", label = "Position sur la partie", min = 0, max = 100, scale = 0.1, suffix = " %" },
	{ key = "around", label = "Tour", min = -180, max = 180, suffix = "°" },
	{ key = "size", label = "Taille", min = 0.5, max = 24, scale = 0.1, decimals = 1 },
	{ key = "sw", label = "Largeur", min = 25, max = 400, suffix = " %" },
	{ key = "sh", label = "Hauteur", min = 25, max = 400, suffix = " %" },
	{ key = "rot", label = "Rotation", min = -180, max = 180, suffix = "°" },
	{ key = "op", label = "Opacité", min = 10, max = 100, suffix = " %" },
}

local function syncSliders()
	local it = selected()
	if not ui or not ui.sliders or not it then return end

	for key, sl in pairs(ui.sliders) do
		if IsValid(sl) then sl:SetValue(it[key] * (sl.mrpScale or 1), true) end
	end
end

 
local function twinOf(i)
	local p = T.Cart[i] and T.Cart[i].pair
	if not p then return nil end

	for j, it in ipairs(T.Cart) do
		if j ~= i and it.pair == p then return j end
	end
end

 
 
 
local function replaceInCart(i, new)
	local pair = T.Cart[i] and T.Cart[i].pair
	new.pair = pair
	T.Cart[i] = new

	local j = twinOf(i)
	local m = j and T.MirrorItem(new)

	if m then
		m.pair = pair
		T.Cart[j] = m
	end
end

local function editCart(fn)
	local it = ui and ui.sel and ui.sel.kind == "cart" and T.Cart[ui.sel.i]
	if not it then return end

	local new = T.CleanItem(fn(table.Copy(it)))
	if not new then return end

	replaceInCart(ui.sel.i, new)
	syncSliders()
	refreshPreview()
end

 
local function addTwin(i)
	local it = T.Cart[i]
	local m = it and not twinOf(i) and T.MirrorItem(it)
	if not m then return false end

	if #worn() + #T.Cart >= T.Max(kind()) then
		MRP.Notify(("Pas de place pour le côté symétrique : %d %s au plus."):format(T.Max(kind()), K().many), "warning")
		return false
	end

	nextPair = nextPair + 1
	it.pair = it.pair or ("p%d_%d"):format(os.time(), nextPair)
	m.pair = it.pair
	T.Cart[#T.Cart + 1] = m

	return true
end

local function sectionTitle(host, text)
	local l = host:Add("MRPLabel")
	l:SetRole("Title")
	l:SetText(text)
	l:SetAutoHeight(true)

	return l
end

local function buildSelected(host)
	local it = selected()
	if not it then return end

	local d = T.DesignById[it.design]

	local title = host:Add("MRPLabel")
	title:SetRole("H3")
	title:SetText(itemLabel(it))
	title:SetAutoHeight(true)

	if it.region == "mains" then note(host, ("Sur une main, %s se fait sur les deux mains."):format(K().the)) end

	local ent = IsValid(ui.preview) and ui.preview.Entity

	if IsValid(ent) and not ui.preview:IsNaked() and not T.ItemVisible(ent, it) then
		note(host, "Votre tenue cache cet endroit : « Sans vêtements » pour le voir. " .. K().the:gsub("^%l", string.upper)
			.. " se verra avec une autre tenue.", MRP.Color.Warning)
	end

	if ui.sel.kind == "worn" then
		local price = T.RemovePrice(kind(), d, LocalPlayer())
		local erase = host:Add("MRPButton")
		erase:SetLabel(price > 0 and (K().erase .. " - " .. MRP.Money(price)) or K().erase)
		erase:SetVariant("danger")
		erase:SetIcon("trash")
		erase:SizeToLabel()
		erase.DoClick = function()
			MRP.Confirm(K().eraseTitle, ("%s « %s »%s."):format(K().eraseVerb, itemLabel(it),
				price > 0 and (" pour " .. MRP.Money(price)) or ""), function()
				net.Start("mrp_tatouage.Remove")
					net.WriteUInt(it.id or 0, 32)
					net.WriteUInt(price, 32)
				net.SendToServer()
			end, { confirmLabel = "Effacer", variant = "danger" })
		end

		return
	end

	ui.sliders = {}

	for _, s in ipairs(SLIDERS) do
		local scale = s.scale or 1
		local sl = host:Add("MRPSlider")
		sl:SetLabel(s.label)
		sl:SetMin(s.min)
		sl:SetMax(s.max)
		sl:SetDecimals(s.decimals or 0)
		if s.suffix then sl:SetSuffix(s.suffix) end
		sl.mrpScale = scale
		sl:SetValue(it[s.key] * scale, true)
		sl.OnValueChanged = function(_, v)
			editCart(function(c)
				c[s.key] = math.Round(v / scale)
				return c
			end)
		end

		ui.sliders[s.key] = sl
	end

	local row = host:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	addButton(row, "Miroir", "ghost", "mirror", function()
		editCart(function(c)
			c.flip = 1 - (c.flip or 0)
			return c
		end)
	end)

	addButton(row, "Dupliquer", "ghost", "layers", function()
		if #worn() + #T.Cart >= T.Max(kind()) then
			return MRP.Notify(("Pas plus de %d %s par personnage."):format(T.Max(kind()), K().many), "warning")
		end

		local copy = table.Copy(it)
		copy.t = math.Clamp(copy.t + 80, 0, 1000)
		copy.pair = nil
		T.Cart[#T.Cart + 1] = copy
		ui.sel = { kind = "cart", i = #T.Cart }
		refreshPreview("keep")
		buildDetails()
	end)

	if it.sw ~= 100 or it.sh ~= 100 then
		local reset = addButton(host:Add("MRPRow"), "Proportions d'origine", "ghost", "refresh", function()
			editCart(function(c)
				c.sw, c.sh = 100, 100
				return c
			end)
			buildDetails()
		end)
		reset:InvalidateParent()
	end

	local twin = twinOf(ui.sel.i)

	if twin then
		note(host, "Lié à son vis-à-vis de l'autre côté (symétrie) : il suit chaque réglage.")
	end

	if d then note(host, MRP.Money(T.PriceFor(LocalPlayer(), d) or 0)) end

	 
	local remove = host:Add("MRPButton")
	remove:SetLabel(twin and "Retirer la paire du panier" or "Retirer du panier")
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SizeToLabel()
	remove.DoClick = function()
		local j = twinOf(ui.sel.i)
		table.remove(T.Cart, math.max(ui.sel.i, j or 0))
		if j then table.remove(T.Cart, math.min(ui.sel.i, j)) end
		ui.sel = nil
		refreshPreview()
		buildDetails()
		refreshHint()
	end
end

local function listRow(host, label, meta, sel, fn)
	local r = host:Add("MRPListItem")
	r:SetLabel(label)
	if meta then r:SetMeta(meta) end
	r:SetSelected(sel)
	r.DoClick = function()
		MRP.Play("Select")
		fn()
	end

	return r
end

local function buy()
	local n, total = #T.Cart, cartTotal()

	local k = K()

	 
	 
	local stays = n > 1 and ("Ces %s restent : les effacer coûtera plus cher que leur pose."):format(k.many)
		or ("%s reste : l'effacer coûtera %s."):format((k.the:gsub("^%l", string.upper)),
			MRP.Money(T.RemovePrice(kind(), T.DesignById[T.Cart[1].design], LocalPlayer())))

	MRP.Confirm(k.buyTitle, ("%d %s pour %s, en une fois. %s"):format(n,
		n > 1 and k.many or k.one, MRP.Money(total), stays), function()
		net.Start("mrp_tatouage.Buy")
			net.WriteUInt(n, 5)
			net.WriteUInt(total, 32)
			for _, it in ipairs(T.Cart) do
				MRP.Net.WriteString(it.region, 16)
				MRP.Net.WriteString(it.design, T.MaxDesignId)
				for _, k in ipairs(T.ItemKeys) do net.WriteInt(it[k], 16) end
			end
		net.SendToServer()

		if ui then ui.pendingBuy = true end
	end, { confirmLabel = "Tout acheter", variant = "primary" })
end

 
local function buildFooter()
	if not ui or not IsValid(ui.footer) then return end

	local foot = ui.footer
	foot:Clear()

	if #T.Cart == 0 then
		local slot = foot:Add("MRPPlaceholder")
		slot:SetIcon("bag")
		slot:SetTitle("Panier vide")
		slot:SetText(("%d / %d %s sur ce personnage"):format(#worn(), T.Max(kind()), K().many))
		return
	end

	local total = cartTotal()

	local sum = foot:Add("MRPLabel")
	sum:SetRole("H3")
	sum:SetText(("%d %s - %s"):format(#T.Cart, #T.Cart > 1 and K().many or K().one, MRP.Money(total)))
	sum:SetAutoHeight(true)

	local b = foot:Add("MRPButton")
	b:SetLabel("Tout acheter")
	b:SetVariant("primary")
	b:SetIcon("check")
	b:SizeToLabel()
	b.DoClick = buy

	local row = foot:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	addButton(row, "Vider le panier", "ghost", "trash", function()
		setCart({})
		if ui.sel and ui.sel.kind == "cart" then ui.sel = nil end
		refreshPreview()
		buildDetails()
		refreshHint()
	end)
end

local function pickRow(kind, i)
	ui.armed = nil
	ui.sel = { kind = kind, i = i }
	refreshPreview(true)
	buildDetails()
	refreshHint()
	refreshGrid()
end

function buildDetails()
	if not ui or not IsValid(ui.details) then return end

	local host = ui.details
	host:Clear()
	ui.sliders = nil

	 
	sectionTitle(host, ("Panier (%d)"):format(#T.Cart))

	if #T.Cart == 0 then
		note(host, "Choisissez un motif à gauche, puis cliquez sur le personnage là où vous le voulez. Ajoutez-en "
			.. "autant que vous voulez, sur la même partie du corps ou ailleurs, puis achetez tout d'un coup.")
	end

	for i, it in ipairs(T.Cart) do
		listRow(host, itemLabel(it), MRP.Money(T.PriceFor(LocalPlayer(), T.DesignById[it.design]) or 0),
			ui.sel and ui.sel.kind == "cart" and ui.sel.i == i, function() pickRow("cart", i) end)
	end

	 
	if selected() then
		local div = host:Add("MRPDivider")
		div:SetTall(MRP.S(10))

		sectionTitle(host, ui.sel.kind == "cart" and K().chosen or K().worn)
		buildSelected(host)
	end

	 
	local mine = worn()

	if #mine > 0 then
		local div = host:Add("MRPDivider")
		div:SetTall(MRP.S(10))

		sectionTitle(host, ("%s (%d / %d)"):format(K().mine, #mine, T.Max(kind())))

		for i, it in ipairs(mine) do
			listRow(host, itemLabel(it), nil, ui.sel and ui.sel.kind == "worn" and ui.sel.i == i,
				function() pickRow("worn", i) end)
		end
	end

	buildFooter()
end

 
 
 

local function onPick(hit)
	if hit.legs then
		return MRP.Notify("Les jambes ne se tatouent pas (leur peau est dans les pantalons).", "info")
	end

	if not T.RegionOpen(hit.region) then
		return MRP.Notify(("%s : cette partie n'est pas ouverte."):format(T.RegionById[hit.region].name),
			"warning")
	end

	if ui.armed then
		if #worn() + #T.Cart >= T.Max(kind()) then
			return MRP.Notify(("Pas plus de %d %s par personnage."):format(T.Max(kind()), K().many), "warning")
		end

		local it = T.CleanItem({ region = hit.region, design = ui.armed, t = hit.t, around = hit.around })
		if not it then return end

		T.Cart[#T.Cart + 1] = it
		ui.sel = { kind = "cart", i = #T.Cart }
		ui.armed = nil

		if T.Symmetry then addTwin(#T.Cart) end

		MRP.Play("Click")
	elseif ui.sel and ui.sel.kind == "cart" then
		 
		editCart(function(c)
			c.region, c.t, c.around = hit.region, hit.t, hit.around
			return c
		end)
	else
		return
	end

	refreshPreview()

	 
	local it = selected()
	if it and hit.pos then ui.preview:FocusPoint(hit.pos, math.Clamp(it.size / 10 * 9, 30, 90)) end

	buildDetails()
	refreshHint()
	refreshGrid()
end

local function chainLength(it)
	local ent = ui and IsValid(ui.preview) and ui.preview.Entity
	if not IsValid(ent) then return 20 end

	local _, total = T.ItemZone(T.Bind(ent, T.BodyMask(ent)), it)

	return total or 20
end

 
 
 

refreshGrid = function()
	if not ui then return end

	for _, sw in ipairs(ui.swatches or {}) do
		if IsValid(sw) then
			sw.selected = sw.design and sw.design.id == ui.armed
			sw:SetVisible(ui.cat == "all" or sw.design.cat == ui.cat)
		end
	end

	for id, b in pairs(ui.cats or {}) do
		if IsValid(b) then b:SetVariant(ui.cat == id and "secondary" or "ghost") end
	end

	if IsValid(ui.grid) then ui.grid:InvalidateLayout(true) end
end

local function buildDesigns(parent)
	local title = parent:Add("MRPLabel")
	title:Dock(TOP)
	title:SetRole("H2")
	title:SetText(K().designs)
	title:SetAutoHeight(true)

	 
	 
	local cats = parent:Add("Panel")
	cats:Dock(TOP)
	cats:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.SM))
	cats:SetTall(MRP.S(40))

	cats.PerformLayout = function(self, w)
		local gap = MRP.S(MRP.Space.XS)
		local x, y, rowH = 0, 0, 0

		for _, child in ipairs(self:GetChildren()) do
			local cw, ch = child:GetWide(), child:GetTall()

			if x > 0 and x + cw > w then
				x, y = 0, y + rowH + gap
				rowH = 0
			end

			child:SetPos(x, y)
			x = x + cw + gap
			rowH = math.max(rowH, ch)
		end

		local want = y + rowH

		if want > 0 and self:GetTall() ~= want then
			self:SetTall(want)
			self:GetParent():InvalidateLayout()
		end
	end

	ui.cats = {}

	local function chip(id, label)
		local b = cats:Add("MRPButton")
		b:SetLabel(label)
		b:SetVariant("ghost")
		b:SizeToLabel()
		b.DoClick = function()
			MRP.Play("Tab")
			ui.cat = id
			refreshGrid()
		end

		ui.cats[id] = b
	end

	chip("all", "Tous")
	for _, c in ipairs(T.Categories) do
		if c.kind == kind() then chip(c.id, c.name) end
	end

	local scroll = parent:Add("MRPScrollPanel")
	scroll:Dock(FILL)

	ui.grid = scroll:Add("MRPGrid")
	ui.grid:SetMinColumn(130)
	ui.grid:SetGap(MRP.Space.SM)

	ui.swatches = {}

	for _, d in ipairs(T.Designs) do
		if d.kind == kind() and T.Price(d) then
			local sw = vgui.Create("MRPTatSwatch", ui.grid)
			sw:SetDesign(d)
			sw:SetTall(MRP.S(176))
			sw.DoClick = function()
				 
				if not T.HasUnlock(d) then return T.AskUnlock(d) end

				MRP.Play("Select")
				ui.armed = ui.armed ~= d.id and d.id or nil
				refreshGrid()
				refreshHint()
			end

			ui.swatches[#ui.swatches + 1] = sw
		end
	end
end

 
 
 

local function buildCart(parent)
	local card = parent:Add("MRPPanel")
	card:Dock(FILL)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	 
	local foot = vgui.Create("MRPColumn", card)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	foot:SetGap(MRP.Space.SM)
	ui.footer = foot

	local scroll = vgui.Create("MRPScrollPanel", card)
	scroll:Dock(FILL)

	local details = scroll:Add("MRPColumn")
	details:Dock(TOP)
	details:SetGap(MRP.Space.SM)
	ui.details = details
end

local function buildStage(parent)
	local stage, preview = T.BuildStage(parent, {
		refocus = function() refreshPreview(true) end,
		onNaked = function() buildDetails() end,
		tools = function(bar)
			local sym = bar:Add("MRPButton")

			local function look()
				sym:SetVariant(T.Symmetry and "secondary" or "ghost")
				sym:SetIcon(T.Symmetry and "check" or "symmetry")
				sym:SetLabel(T.Symmetry and "Symétrie activée" or "Symétrie")
				sym:SizeToLabel()
				sym:InvalidateParent()
			end

			sym.DoClick = function()
				T.Symmetry = not T.Symmetry
				MRP.Play("Click")
				look()

				 
				if T.Symmetry and ui.sel and ui.sel.kind == "cart" and addTwin(ui.sel.i) then
					refreshPreview()
					buildDetails()
				end

				refreshHint()
			end

			if sym.MRPTooltip then
				sym:MRPTooltip("Un tatouage posé d'un côté du corps est posé aussi de l'autre, en miroir")
			end

			look()
		end,
	})

	ui.stage, ui.preview = stage, preview

	preview.OnPick = function(_, hit) onPick(hit) end

	preview.OnTattooDrag = function(_, right, up)
		local it = ui.sel and ui.sel.kind == "cart" and T.Cart[ui.sel.i]
		if not it then return end

		local moved = T.DragItem(it, right, up, chainLength(it))
		if not moved then return end

		replaceInCart(ui.sel.i, moved)
		syncSliders()
		refreshPreview()
	end

	preview.OnTattooScale = function(_, delta)
		editCart(function(c)
			c.size = c.size + delta * 3
			return c
		end)
	end

	preview.OnTattooRotate = function(_, delta)
		editCart(function(c)
			c.rot = c.rot + delta * 10
			return c
		end)
	end
end

 
function T.OpenShop(title, which)
	if ui and IsValid(ui.frame) then ui.frame:Close() end

	ui = { cat = "all", kind = T.Kinds[which] and which or "tat" }

	 
	local kept = {}
	for _, it in ipairs(T.Carts[kind()] or {}) do
		local c = T.CleanItem(it)
		if c and T.KindOf(c) == kind() and T.RegionOpen(c.region) and T.Price(T.DesignById[c.design]) then
			c.pair = it.pair
			kept[#kept + 1] = c
		end
	end
	setCart(kept)

	local f = vgui.Create("MRPFrame")
	f:SetTitle(title ~= "" and title or K().title)
	f:SetSubtitle(K().subtitle)
	f:SetResponsiveSize(0.86, 0.9, 1120, 700, 1780, 1080)
	ui.frame = f

	local body = f.Body

	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)

	local right = vgui.Create("Panel", body)
	right:Dock(RIGHT)
	right:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	body.PerformLayout = function(_, w)
		left:SetWide(math.floor(w * 0.32))
		right:SetWide(math.Clamp(math.floor(w * 0.24), MRP.S(320), MRP.S(420)))
	end

	buildDesigns(left)
	buildCart(right)

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)

	buildStage(center)

	f.OnClose = function() ui = nil end
	f.OnKeyCodePressed = function(_, key)
		if key == KEY_ESCAPE and ui and ui.armed then
			ui.armed = nil
			refreshGrid()
			refreshHint()
			return true
		end
	end

	f:Open()

	refreshGrid()
	refreshPreview()
	buildDetails()
	refreshHint()
end

 
 
 

T.MyUnlocks = T.MyUnlocks or {}

 
function T.HasUnlock(d)
	if not T.NeedsUnlock(d) then return true end

	return T.MyUnlocks[d.id] == true
end

net.Receive("mrp_tatouage.Unlocks", function()
	table.Empty(T.MyUnlocks)

	for _ = 1, net.ReadUInt(8) do T.MyUnlocks[MRP.Net.ReadString(T.MaxDesignId)] = true end

	if ui and ui.swatches then
		for _, sw in ipairs(ui.swatches) do if IsValid(sw) then sw:InvalidateLayout() end end
	end
end)

 
function T.AskUnlock(d)
	local g = T.GoldPrice(d)
	MRP.Play("Warning")

	if not g or not (MRP_Shop and MRP_Shop.Open) then
		return MRP.Notify(("« %s » n'est pas en vente pour le moment."):format(d.name), "warning")
	end

	MRP.Confirm(("Débloquer « %s »"):format(d.name),
		("Ce motif se débloque une fois pour toutes, sur tout votre compte, pour %s dans la boutique en jeu. "
			.. "Sa pose au salon se paie ensuite au prix du tatoueur."):format(MRP_Gold.Format(g)),
		function()
			if ui and IsValid(ui.frame) then ui.frame:Close() end
			MRP_Shop.Open({ key = "tattoos:" .. d.id })
		end, { confirmLabel = "Ouvrir la boutique" })
end

net.Receive("mrp_tatouage.Open", function()
	local title = MRP.Net.ReadString(T.MaxTitle)
	T.OpenShop(title, MRP.Net.ReadString(8))
end)

 
local last

hook.Add("Think", "MRP_Tat.Shop", function()
	if not ui then return end

	local lp = LocalPlayer()
	local now = IsValid(lp) and T.WornText(lp) or ""

	if now ~= last then
		last = now

		 
		if ui.pendingBuy then
			setCart({})
			ui.pendingBuy = nil
		end

		ui.sel = nil
		refreshPreview()
		buildDetails()
		refreshHint()
	end
end)

