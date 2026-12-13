-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_atelier.lua


















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local rimMissing    

 
 
 

local EFFECT_LABELS = {
	minTorque = "couple à bas régime",
	maxTorque = "couple à haut régime",
	maxRPM = "régime maximal",
	transmissionEfficiency = "rendement de transmission",
	differentialRatio = "rapport de pont",
	springDamper = "amortissement",
	springStrength = "raideur des ressorts",
	chassisMass = "masse",
	maxSteerAngle = "angle de braquage",
	counterSteer = "contre-braquage",
	forwardTractionMax = "adhérence en ligne",
	sideTractionMax = "adhérence en courbe",
	brakePower = "puissance de freinage",
	lockpick = "durée de crochetage",
	armor = "dégâts encaissés",
}

local function signed(fraction)
	local p = math.Round(fraction * 100)

	return (p >= 0 and "+" or "−") .. math.abs(p) .. " %"
end

 
function T.DescribeOption(slot, option)
	if option == 1 then return "L'état d'usine." end

	local parts = {}

	if slot.kind == "choice" then
		local opt = T.OptionOf(slot, option)

		return opt and opt.help or ""
	end

	local scale = T.Scale(slot.id)

	for key, gains in SortedPairs(slot.effects) do
		local gain = (gains[option - 1] or 0) * scale

		if gain ~= 0 then
			 
			local shown = key == "armor" and -gain or gain

			parts[#parts + 1] = signed(shown) .. " " .. (EFFECT_LABELS[key] or key)
		end
	end

	if slot.id == "alarm" then
		return ({ "", "Vous prévient.", "Vous prévient, et la voiture hurle.",
			"Vous prévient, hurle, et la police est prévenue." })[option] or ""
	end

	local note = slot.notes and slot.notes[option]

	if #parts == 0 then return note or slot.help or "" end

	local text = table.concat(parts, ", ")

	return note and (text .. ". " .. note) or text
end

 
 
 

local GAUGE = {}

 
 
 
local GAUGE_BAR = 8
local GAUGE_TICK = 2

function GAUGE:Init()
	self.m_name = ""
	self.m_before = 1
	self.m_after = 1
	self.m_lower = false

	self:SetTall(MRP.LineHeight("Small") + MRP.S(MRP.Space.XS) + MRP.S(GAUGE_BAR) + MRP.S(GAUGE_TICK))
	self:SetValues(1, 1)
end

function GAUGE:Setup(name, lower)
	self.m_name = name
	self.m_lower = lower == true

	 
	self.m_valueText = nil
	self:SetValues(self.m_before, self.m_after)
end

 
 
function GAUGE:SetValues(before, after)
	before, after = before or 1, after or 1
	if before == self.m_before and after == self.m_after and self.m_valueText then return end

	self.m_before = before
	self.m_after = after

	local changed = math.abs(after - before) > 0.0005
	local better = (after > before) ~= self.m_lower

	self.m_valueCol = changed and (better and MRP.Color.Success or MRP.Color.Danger) or nil
	self.m_valueText = changed and (T.Percent(before) .. "  →  " .. T.Percent(after)) or T.Percent(after)
	self.m_nameW = nil
end

 
 
function GAUGE:Fraction(ratio)
	local delta = self.m_lower and (1 - ratio) or (ratio - 1)

	return math.Clamp(0.5 + delta * 2.5, 0.04, 1)
end

function GAUGE:Paint(w, h)
	local tick = MRP.S(GAUGE_TICK)
	local barH = MRP.S(GAUGE_BAR)
	local barY = h - tick - barH
	local r = barH * 0.5

	 
	 
	 
	if self.m_nameW ~= w then
		self.m_nameW = w

		local room = w - MRP.TextWidth(self.m_valueText, MRP.Font.SmallStrong) - MRP.S(MRP.Space.SM)

		self.m_nameShown = MRP.Truncate(self.m_name, MRP.Font.Small, math.max(0, room))
	end

	MRP.Draw.Text(self.m_nameShown, MRP.Font.Small, 0, 0, MRP.Color.TextSoft)
	MRP.Draw.Text(self.m_valueText, MRP.Font.SmallStrong, w, 0, self.m_valueCol or MRP.Color.Text, TEXT_ALIGN_RIGHT)

	MRP.Draw.RoundedBox(0, barY, w, barH, r, MRP.Color.ControlBg)

	local before = self:Fraction(self.m_before)
	local after = self:Fraction(self.m_after)

	 
	MRP.Draw.RoundedBox(0, barY, math.floor(w * before), barH, r, MRP.Color.BorderStrong)

	 
	 
	if after > 0 then
		MRP.Draw.RoundedBox(0, barY, math.floor(w * after), barH, r, self.m_valueCol or MRP.Color.Text)
	end

	 
	 
	MRP.Draw.Box(math.floor(w * 0.5), barY - tick, tick, barH + tick * 2, MRP.Color.TextMuted)
end

vgui.Register("MRPTuningGauge", GAUGE, "Panel")

 
 
 

local OPTION = {}

local OPTION_STRIP = 5    

function OPTION:Init()
	self:SetText("")
	self.m_title = ""
	self.m_sub = ""
	self.m_meta = ""
	self.m_rarity = nil
	self.m_selected = false
	self.m_fitted = false

	self:SetTall(MRP.S(MRP.Space.SM) * 2 + MRP.LineHeight("BodyStrong") + MRP.LineHeight("Small"))
end

function OPTION:Setup(title, sub, meta, rarity, fitted, icon)
	self.m_title = title
	self.m_sub = sub
	self.m_meta = meta
	self.m_rarity = rarity
	self.m_fitted = fitted
	self.m_icon = icon
	self.m_cutW = nil
end

function OPTION:SetSelected(state) self.m_selected = state end

 
 
function OPTION:SetSwatch(rgb)
	self.m_swatch = istable(rgb) and Color(rgb[1], rgb[2], rgb[3]) or nil
end

 
function OPTION:SetGradient(look)
	self.m_gradient = istable(look) and T.GradientSwatch(look) or nil
end

function OPTION:Paint(w, h)
	local r = MRP.S(MRP.Radius.MD)
	local hover = self:IsHovered()

	 
	 
	if self.m_selected then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.SurfaceHover)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	else
		MRP.PaintSurface(self, 0, 0, w, h, hover and "elevated" or "surface", r)
	end

	local pad = MRP.S(MRP.Space.SM)
	local x = pad

	 
	 
	 
	if self.m_rarity then
		local strip = MRP.S(OPTION_STRIP)

		MRP.Draw.GradientRounded(pad, pad, strip, h - pad * 2, strip * 0.5, MRP.Grad.Rarity[self.m_rarity], 90)

		x = pad + strip + MRP.S(MRP.Space.SM)
	end

	local titleCol = self.m_rarity and self.m_rarity > 1 and MRP.Color.Rarity[self.m_rarity] or MRP.Color.Text

	 
	 
	if self.m_gradient then
		local size = h - pad * 2

		MRP.Draw.GradientRounded(x, pad, size, size, MRP.S(MRP.Radius.SM), self.m_gradient, self.m_gradient.angle)
		MRP.Draw.Outline(x, pad, size, size, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Thin), MRP.Color.Border)

		x = x + size + MRP.S(MRP.Space.SM)
	elseif self.m_swatch then
		local size = h - pad * 2

		MRP.Draw.RoundedBox(x, pad, size, size, MRP.S(MRP.Radius.SM), self.m_swatch)
		MRP.Draw.Outline(x, pad, size, size, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Thin), MRP.Color.Border)

		x = x + size + MRP.S(MRP.Space.SM)
	elseif self.m_icon then
		local size = h - pad * 2

		MRP.Icon(self.m_icon, x, pad, size, self.m_rarity and self.m_rarity > 1 and titleCol or MRP.Color.TextMuted)

		x = x + size + MRP.S(MRP.Space.SM)
	end

	 
	 
	 
	if self.m_cutW ~= w or self.m_cutX ~= x then
		self.m_cutW, self.m_cutX = w, x

		local metaW = self.m_meta ~= "" and (MRP.TextWidth(self.m_meta, MRP.Font.SmallStrong) + MRP.S(MRP.Space.SM)) or 0

		 
		 
		self.m_titleShown = MRP.Truncate(self.m_title, MRP.Font.BodyStrong, w - x - pad - metaW)
		self.m_subShown = MRP.Truncate(self.m_sub, MRP.Font.Small, w - x - pad)
	end

	 
	 
	local titleY = pad + MRP.LineHeight("BodyStrong") / 2

	if self.m_meta ~= "" then
		MRP.Draw.Text(self.m_meta, MRP.Font.SmallStrong, w - pad, titleY,
			self.m_fitted and MRP.Color.Success or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.Text(self.m_titleShown, MRP.Font.BodyStrong, x, titleY, titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(self.m_subShown, MRP.Font.Small, x, pad + MRP.LineHeight("BodyStrong"), MRP.Color.TextMuted)
end

vgui.Register("MRPTuningOption", OPTION, "DButton")

 
 
 










local WALLET = {}

function WALLET:Init()
	self:SetTall(MRP.S(MRP.Space.SM) * 2 + MRP.LineHeight("Small") + MRP.LineHeight("BodyStrong"))
	self.m_nextAsk = 0
	self.m_values = {}    
	self.m_texts = {}     
end

function WALLET:Think()
	 
	if MRP_Gold and MRP_Gold.DemanderSiVide and RealTime() > self.m_nextAsk then
		self.m_nextAsk = RealTime() + 2
		MRP_Gold.DemanderSiVide()
	end
end

 
 
 
local CHIP_ICON = 28

local function chip(x, y, w, h, icon, iconCol, label, value)
	local pad = MRP.S(MRP.Space.SM)
	local size = MRP.S(CHIP_ICON)

	MRP.PaintSurface(nil, x, y, w, h, "elevated", MRP.S(MRP.Radius.MD))
	MRP.Icon(icon, x + pad, y + (h - size) / 2, size, iconCol)

	local tx = x + pad * 2 + size
	local room = x + w - tx - pad

	MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Small, room), MRP.Font.Small, tx, y + pad, MRP.Color.TextMuted)
	MRP.Draw.Text(MRP.Truncate(value, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
		tx, y + pad + MRP.LineHeight("Small"), MRP.Color.Text)
end

 
 
local function shown(self, key, value, format)
	local values, texts = self.m_values, self.m_texts

	if values[key] ~= value then
		values[key] = value
		texts[key] = format(value)
	end

	return texts[key]
end

local function goldText(amount) return T.FormatPrice(amount, "gold") end

function WALLET:Paint(w, h)
	local gap = MRP.S(MRP.Space.SM)
	local cw = math.floor((w - gap * 2) / 3)
	local ply = LocalPlayer()

	local money = IsValid(ply) and ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
	local gold = MRP_Gold and MRP_Gold.Mien and MRP_Gold.Mien() or nil
	local known = gold and gold.ok
	local goldCol = MRP.Color.Rarity[T.GOLD_GRADE]

	chip(0, 0, cw, h, "wallet", MRP.Color.Money, "Dollars", shown(self, "money", tonumber(money) or 0, T.Money))
	chip(cw + gap, 0, cw, h, "gold", goldCol, "Gold au coffre",
		known and shown(self, "coffre", tonumber(gold.coffre) or 0, goldText) or "…")
	chip((cw + gap) * 2, 0, w - (cw + gap) * 2, h, "gold", goldCol, "Gold en poche",
		known and shown(self, "poche", tonumber(gold.poche) or 0, goldText) or "…")
end

vgui.Register("MRPTuningWallet", WALLET, "Panel")

 
 
 

local ATELIER = {}

function ATELIER:Init()
	self.m_vehicle = nil      
	self.m_slot = nil         
	self.m_preview = nil      
	self.m_cart = {}          
	self.m_cartVehicle = nil  
	self.m_paintReq = nil     
end








function ATELIER:Mode()
	local m = T.Client.extra.mode

	return (m == "mechanic" or m == "request") and m or "npc"
end

function ATELIER:Vehicle()
	for _, v in ipairs(T.Client.vehicles) do
		if v.id == self.m_vehicle then return v end
	end
end

function ATELIER:Fitted()
	return self.m_vehicle and T.ClientFitted(self.m_vehicle) or {}
end

 
 
function ATELIER:Build()
	local body = self.Body

	 
	if self:Mode() == "npc" then
		local left = vgui.Create("MRPPanel", body)
		left:Dock(LEFT)
		left:SetWide(MRP.S(270))
		left:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)
		left:SetVariant("ghost")

		local title = vgui.Create("MRPSectionTitle", left)
		title:Dock(TOP)
		title:SetText("Vos voitures")

		self.VehicleList = vgui.Create("MRPScrollPanel", left)
		self.VehicleList:Dock(FILL)
		self.VehicleList:SetItemSpacing(MRP.Space.XXS)
	end

	local outer = vgui.Create("MRPPanel", body)
	outer:Dock(RIGHT)
	outer:SetWide(MRP.S(440))
	outer:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	outer:SetVariant("ghost")

	 
	 
	self.CartBar = vgui.Create("Panel", outer)
	self.CartBar:Dock(BOTTOM)
	self.CartBar:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local right = vgui.Create("Panel", outer)
	right:Dock(FILL)
	self.Right = right

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)

	self.Gauges = vgui.Create("MRPGrid", center)
	self.Gauges:Dock(BOTTOM)
	self.Gauges:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	self.Gauges:SetColumns(2)
	self.Gauges:SetGap(MRP.Space.SM)

	self.GaugePanels = {}

	for _, def in ipairs(T.GaugeDefs) do
		local g = self.Gauges:Add("MRPTuningGauge")
		g:Setup(def.name, def.lower)
		self.GaugePanels[def.id] = g
	end

	self.Wallet = vgui.Create("MRPTuningWallet", center)
	self.Wallet:Dock(TOP)
	self.Wallet:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))

	 
	 
	 
	self.Viewer = vgui.Create("MRPTuningViewer", center)
	self.Viewer:Dock(FILL)
	self.Viewer:SetStudio(true)
	self.Viewer:SetLighting("studio")
end

 
 
function ATELIER:Refresh()
	local vehicles = T.Client.vehicles

	 
	if not self:Vehicle() then
		self.m_vehicle = vehicles[1] and vehicles[1].id or nil
		self.m_slot = nil
		self.m_preview = nil
		self.m_class = nil
	end

	local vehicle = self:Vehicle()

	 
	if self.m_cartVehicle ~= self.m_vehicle then
		self.m_cart = {}
		self.m_paintReq = nil
		self.m_cartVehicle = self.m_vehicle
	end

	if self:Mode() == "mechanic" then
		self:SetTitle("Pont du mécanicien")
		 
		 
		self:SetSubtitle(vehicle and ("%s de %s"):format(vehicle.name, T.Client.extra.owner or "?") or nil)
	elseif self:Mode() == "request" then
		self:SetTitle("Ma demande au garage")
		self:SetSubtitle(("Préparée pour %s : rien n'est payé ni monté, %s vous enverra le devis.")
			:format(vehicle and vehicle.name or "votre voiture", T.Client.extra.mech or "le mécanicien"))
	else
		self:SetTitle("Atelier de préparation")
		self:SetSubtitle("Main-d'œuvre : " .. T.Money(tonumber(T.Client.extra.labour) or 0) .. " par pièce")
	end

	if self.VehicleList then self:BuildVehicles() end

	if vehicle and vehicle.class ~= self.m_class then
		self.m_class = vehicle.class
		self.Viewer:SetVehicleClass(vehicle.class)
	end

	 
	 
	if vehicle and self.Viewer.SetKeptSkin and T.VehicleKeptSkin then self.Viewer:SetKeptSkin(T.VehicleKeptSkin(vehicle)) end
	 
	if vehicle and self.Viewer.SetKeptGroups and T.VehicleKeptGroups then self.Viewer:SetKeptGroups(T.VehicleKeptGroups(vehicle)) end

	self:BuildRight()
	self:BuildCartBar()
	self:UpdateGauges()
end

function ATELIER:BuildVehicles()
	local list = self.VehicleList
	list:GetCanvas():Clear()

	if #T.Client.vehicles == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:SetTall(MRP.S(260))
		empty:SetIcon("key")
		empty:SetTitle("Aucune voiture garée ici")
		empty:SetDescription(self:Mode() == "npc"
			and "Sortez votre voiture et garez-la dans l'atelier, puis revenez me voir."
			or "Les voitures achetées chez le concessionnaire apparaissent ici.")

		return
	end

	for _, v in ipairs(T.Client.vehicles) do
		local count = table.Count(T.ClientFitted(v.id))

		local row = list:Add("MRPListItem")
		row:SetLabel(v.name)
		row:SetIcon("key")
		row:SetMeta(count > 0 and (count .. " pièce" .. (count > 1 and "s" or "")) or "Origine")
		row:SetSelected(v.id == self.m_vehicle)
		row.DoClick = function()
			if self.m_vehicle == v.id then return end

			self.m_vehicle = v.id
			self.m_preview = nil
			self:Refresh()
		end
	end
end

 
 
 

 
 
 
local function inert(row)
	row:SetCursor("arrow")
	row:SetMouseInputEnabled(false)

	return row
end

function ATELIER:BuildRight()
	self.Right:Clear()

	if not self:Vehicle() then return end

	if self.m_slot then return self:BuildSlot(T.SlotByID[self.m_slot]) end

	self.Viewer:SetView("overview")

	local list = vgui.Create("MRPScrollPanel", self.Right)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)
	self.PartList = list

	self:RestoreListScroll(list)

	 
	 
	 
	self:BuildBoothCard(list)

	 
	if self:Mode() ~= "request" then self:BuildRepairs(list) end

	local fitted = self:Fitted()
	local effective = T.Effective(fitted)

	for _, fam in ipairs(T.Families) do
		 
		if fam.id == T.BODYKIT_FAMILY then
			self:BuildBodyKitRows(list, fitted)
			continue
		end

		 
		 
		local slots = {}

		for _, slot in ipairs(T.SlotsOf(fam.id)) do
			if not slot.studio and not slot.legacy then slots[#slots + 1] = slot end
		end

		 
		 
		if #slots == 0 then continue end

		local cat = list:Add("MRPCategory")
		cat:SetTitle(fam.name)
		cat:SetCount(#slots)

		local col = cat:Add("MRPColumn")
		col:SetGap(MRP.Space.XXS)

		for _, slot in ipairs(slots) do
			local option = fitted[slot.id] or 1
			local entry = effective[slot.id]
			local rarity = T.Rarity(slot, option)

			local row = col:Add("MRPListItem")
			row:SetLabel(slot.name)
			row:SetIcon(T.SlotIcon(slot))

			local inCart = self.m_cart[slot.id]
			local asked = self:Mode() == "mechanic" and istable(T.Client.extra.request) and T.Client.extra.request[slot.id]

			if inCart ~= nil then
				row:SetMeta("Au panier : " .. T.PartName(slot, inCart))
				row:SetMetaColor(MRP.Color.Info)
			elseif asked then
				row:SetMeta("Demandé : " .. T.PartName(slot, asked))
				row:SetMetaColor(MRP.Color.Warning)
			elseif option == 1 then
				row:SetMeta("Origine")
			elseif slot.kind == "choice" then
				row:SetMeta(T.PartName(slot, option))
				row:SetMetaColor(MRP.Color.Primary)
			else
				row:SetMeta(T.Grades[option].short .. ((entry and entry.cappedBy) and " (bridé)" or ""))
				row:SetMetaColor((entry and entry.cappedBy) and MRP.Color.Warning or MRP.Color.Rarity[rarity])
			end

			row.DoClick = function()
				 
				self.m_listScroll = list:GetVBar():GetScroll()
				self.m_slot = slot.id
				self.m_preview = nil
				self:BuildRight()
				self:UpdateGauges()
			end
		end
	end
end

 
 
 










 
local function variantName(g, option)
	if option == nil or tostring(option) == "1" then return "Origine" end

	local v = tonumber(string.match(tostring(option), "_(%d+)$"))

	return v and g.variants[v] or "?"
end

 
function rimMissing(slot, option)
	local opt = option ~= 1 and slot.kind == "choice" and T.OptionOf(slot, option)
	local rim = opt and opt.effects and opt.effects.rimModel and opt.effects.rimModel.value

	return isstring(rim) and not file.Exists(rim, "GAME")
end

 
function ATELIER:BodyKitWhy(slot)
	local g = T.BodyKitGroup(self.m_class, slot.bodykitIndex)

	if not (g and g.on) then return "Cette pièce n'est plus vendue" end

	 
	if self:Mode() ~= "mechanic" and g.vip and not T.Client.vip then
		return "Pièce réservée " .. T.UltraName()
	end

	return nil
end

local function categoryRank(cat)
	for i, c in ipairs(T.BodyKitCategories or {}) do
		if c == cat then return i end
	end

	return 1000
end

function ATELIER:BuildBodyKitRows(list, fitted)
	local class = self.m_class
	if not class or (T.IsServiceClass and T.IsServiceClass(class)) then return end

	local byCat, cats = {}, {}

	for _, g in ipairs(T.BodyKitGroups(class)) do
		local slot = T.SlotByID["bodykit_" .. g.index]

		 
		if slot and (g.on or fitted[slot.id] ~= nil or self.m_cart[slot.id] ~= nil) then
			if not byCat[g.cat] then
				byCat[g.cat] = {}
				cats[#cats + 1] = g.cat
			end

			table.insert(byCat[g.cat], { g = g, slot = slot })
		end
	end

	table.sort(cats, function(a, b)
		local ra, rb = categoryRank(a), categoryRank(b)
		if ra ~= rb then return ra < rb end

		return a < b
	end)

	for _, cat in ipairs(cats) do
		local items = byCat[cat]
		table.sort(items, function(a, b) return a.g.name < b.g.name end)

		local c = list:Add("MRPCategory")
		c:SetTitle("Kit carrosserie - " .. cat)
		c:SetCount(#items)

		local col = c:Add("MRPColumn")
		col:SetGap(MRP.Space.XXS)

		for _, it in ipairs(items) do
			local slot, g = it.slot, it.g
			local option = fitted[slot.id] or 1

			local row = col:Add("MRPListItem")
			row:SetLabel(g.name)
			row:SetIcon(T.SlotIcon(slot))

			local inCart = self.m_cart[slot.id]
			local asked = self:Mode() == "mechanic" and istable(T.Client.extra.request) and T.Client.extra.request[slot.id]

			if inCart ~= nil then
				row:SetMeta("Au panier : " .. variantName(g, inCart))
				row:SetMetaColor(MRP.Color.Info)
			elseif asked then
				row:SetMeta("Demandé : " .. variantName(g, asked))
				row:SetMetaColor(MRP.Color.Warning)
			elseif option == 1 then
				row:SetMeta("Origine")
			else
				row:SetMeta(variantName(g, option))
				row:SetMetaColor(MRP.Color.Primary)
			end

			row.DoClick = function()
				self.m_listScroll = list:GetVBar():GetScroll()
				self.m_slot = slot.id
				self.m_preview = nil
				self:BuildRight()
				self:UpdateGauges()
			end
		end
	end
end

function ATELIER:BuildBodyKitSlot(slot)
	local class = self.m_class
	local g = class and T.BodyKitGroup(class, slot.bodykitIndex)

	if not g then
		self.m_slot = nil

		return self:BuildRight()
	end

	self.Viewer:SetView(g.view or "overview")

	local fitted = self:Fitted()
	local current = fitted[slot.id] or 1

	local nav = vgui.Create("Panel", self.Right)
	nav:Dock(TOP)

	local back = vgui.Create("MRPButton", nav)
	back:Dock(LEFT)
	back:SetButtonSize("sm")
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Toutes les pièces")
	back:SizeToLabel()
	nav:SetTall(back:GetTall())
	back.DoClick = function()
		self.m_slot = nil
		self.m_preview = nil
		self:BuildRight()
		self:UpdateGauges()
	end

	local title = vgui.Create("MRPLabel", self.Right)
	title:Dock(TOP)
	title:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	title:SetRole("H3")
	title:SetText(g.name)

	local help = vgui.Create("MRPLabel", self.Right)
	help:Dock(TOP)
	help:SetRole("Small")
	help:SetColor(MRP.Color.TextSoft)
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText(("%s : %d variantes. Survolez une carte pour l'essayer sur la voiture. Ne change rien à la conduite ; démontée, la pièce revient au stock.")
		:format(g.cat, g.count))

	local action = vgui.Create("MRPButton", self.Right)
	action:Dock(BOTTOM)
	action:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	action:SetFullWidth(true)
	self.Action = action

	local scroll = vgui.Create("MRPScrollPanel", self.Right)
	scroll:Dock(FILL)
	scroll:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local grid = scroll:Add("MRPGrid")
	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.XS)
	grid:SetRowHeight(170)

	self.OptionPanels = {}

	 
	local kept = T.VehicleKeptGroups and T.VehicleKeptGroups(self:Vehicle()) or {}
	local keptV = kept[g.index] or 0
	local _, _, equip = T.Compose(self:CartFitted())
	local base = {}

	for k, v in pairs(kept) do base[k] = v end
	for k, v in pairs(equip.bodygroups or {}) do base[k] = v end

	local ent = self.Viewer:GetEntity()
	local skin = IsValid(ent) and ent:GetSkin() or 0
	local model = T.BodyKitModelOf(class)

	local options = { 1 }
	for v = 0, g.count - 1 do
		if v ~= keptV then options[#options + 1] = T.BodyKitCode(class, v) end
	end

	local why = self:BodyKitWhy(slot)

	for _, option in ipairs(options) do
		local variant = option == 1 and keptV or tonumber(string.match(option, "_(%d+)$"))
		local isCurrent = tostring(option) == tostring(current)
		local stock = option ~= 1 and T.Stock(slot.id, option) or 0
		local price, currency = T.PriceFor(T.Client.vip == true, slot, option, class)

		local meta
		if self.m_cart[slot.id] ~= nil and tostring(self.m_cart[slot.id]) == tostring(option) then
			meta = "Au panier"
		elseif isCurrent then
			meta = "Montée"
		elseif option == 1 then
			meta = "D'origine"
		elseif stock > 0 then
			meta = "En stock ×" .. stock
		elseif why then
			meta = why
		else
			meta = T.FormatPrice(price, currency)
		end

		local label = option == 1 and ("D'origine - " .. (g.variants[keptV] or "?")) or (g.variants[variant] or "?")
		local look = { label = label, price = meta, card = true,
			tip = g.name .. " : " .. label .. ", " .. meta .. "." }

		local sw = grid:Add("MRPTuningSwatch")
		sw:Setup(look)
		sw:SetTall(MRP.S(170))

		if model and T.CarThumb then
			local groups = table.Copy(base)
			groups[g.index] = variant

			T.CarThumb(sw, model, { skin = skin, groups = groups, view = g.view })
		end

		sw.OnCursorEntered = function() self:Preview(slot, option, true) end
		sw.OnCursorExited = function() self:Preview(slot, self.m_preview, true) end
		sw.DoClick = function() self:Preview(slot, option) end

		self.OptionPanels[tostring(option)] = sw
	end

	self:Preview(slot, self.m_preview or current)
end

 
 
 









local BOOTH_DOTS = { "primary", "secondary", "pearl", "rims", "seats", "pattern", "neon", "headlight", "smoke" }

function ATELIER:BuildBoothCard(list)
	if not T.PaintLayers or not T.OpenPaintStudio then return end

	local fitted = self:Fitted()
	local dots, names, stickers = {}, {}, 0

	for _, id in ipairs(BOOTH_DOTS) do
		local layer = T.PaintLayerByID[id]
		local code = layer and fitted[layer.slot]

		if code and code ~= 1 then
			local spec = T.ParsePaint(id, tostring(code))
			local h = spec and (spec.a or spec.hex)
			local c = isstring(h) and T.HexRGB(h)

			if c then dots[#dots + 1] = Color(c[1], c[2], c[3]) end
			if #names < 2 then names[#names + 1] = T.PaintName(id, tostring(code)) end
		end
	end

	for _, layer in ipairs(T.StickerLayers or {}) do
		local v = fitted[layer.slot]
		if v and v ~= 1 then stickers = stickers + 1 end
	end

	local summary = #names > 0 and table.concat(names, ", ") or "Peinture d'origine"
	if stickers > 0 then summary = summary .. (", %d sticker%s"):format(stickers, stickers > 1 and "s" or "") end

	local S = MRP.S
	local pad = S(MRP.Space.MD)
	local titleH = draw.GetFontHeight(MRP.Font.H3)
	local lineH = draw.GetFontHeight(MRP.Font.Body)
	local btnH = S(52)

	local card = list:Add("Panel")
	card:SetTall(pad * 2 + titleH + S(MRP.Space.XS) + lineH + S(MRP.Space.SM) + btnH)
	card:DockPadding(pad, pad, pad, pad)

	card.Paint = function(_, w, h)
		local r = S(MRP.Radius.LG)

		MRP.PaintSurface(nil, 0, 0, w, h, "elevated", r)
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.PrimaryEdge)

		local ic = S(26)
		MRP.Icon("palette", pad, pad + (titleH - ic) / 2, ic, MRP.Color.Primary)
		MRP.Draw.Text("Cabine de peinture", MRP.Font.H3, pad + ic + S(MRP.Space.SM), pad, MRP.Color.Text)

		 
		local y = pad + titleH + S(MRP.Space.XS)
		local x = pad
		local d = math.floor(lineH * 0.8)

		for _, c in ipairs(dots) do
			MRP.Draw.RoundedBox(x, y + (lineH - d) / 2, d, d, d / 2, c)
			MRP.Draw.Outline(x, y + (lineH - d) / 2, d, d, d / 2, S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			x = x + d + S(MRP.Space.XXS)
		end

		if #dots > 0 then x = x + S(MRP.Space.XS) end

		MRP.Draw.Text(MRP.Truncate(summary, MRP.Font.Body, w - x - pad), MRP.Font.Body, x, y, MRP.Color.TextSoft)
	end

	local open = vgui.Create("MRPButton", card)
	open:Dock(BOTTOM)
	open:SetTall(btnH)
	open:SetFullWidth(true)
	open:SetVariant("secondary")
	open:SetIcon("chevronright")
	open:SetIconRight(true)
	open:SetLabel(self:Mode() == "mechanic" and "Ouvrir la cabine avec le client" or "Ouvrir la cabine de peinture")
	open:MRPTooltip("Couleurs, finitions, jantes, motifs, stickers, vitres, néons, phares et fumée : tout s'essaie sur la voiture avant de payer.")
	open.DoClick = function() T.OpenPaintStudio(self) end
end

 
 
 








local function nitroState(self, slot)
	if not slot.ultraKey or self:Mode() == "mechanic" or not T.NitroAllowed then return nil end

	local ok, why, kind = T.NitroAllowed(LocalPlayer())

	return ok and "ready" or kind, why
end

 
 
 

 
 
function ATELIER:Condition()
	if self:Mode() == "mechanic" then
		local car = Entity(tonumber(T.Client.extra.ent) or 0)
		local live = IsValid(car) and T.ReadCondition(car)

		if live then return live end
	end

	return T.Client.conditions and T.Client.conditions[self.m_vehicle] or nil
end










function ATELIER:BuildRepairs(list)
	local cond = self:Condition()
	local mechanic = self:Mode() == "mechanic"
	local factor = mechanic and 1 or T.NPCRepairFactor()
	local quote = T.RepairQuote(cond and (cond.wreck and { chassis = 0, engine = 0, tyres = cond.tyres } or cond) or nil, nil, factor,
		self.m_class)

	local cat = list:Add("MRPCategory")
	cat:SetTitle("État de la voiture")
	cat:SetCount(#quote.lines)

	local col = cat:Add("MRPColumn")
	col:SetGap(MRP.Space.XXS)

	 
	 
	if not mechanic and T.KitShopOpen then
		local kits = col:Add("MRPButton")
		kits:SetFullWidth(true)
		kits:SetVariant("secondary")
		kits:SetIcon("tool")
		kits:SetLabel("Kit de réparation et roue de secours")
		kits.DoClick = function() T.KitShopOpen() end
	end

	if #quote.lines == 0 then
		local row = col:Add("MRPListItem")
		row:SetLabel(cond and cond.ready and "En réparation à l'atelier" or "En parfait état")
		row:SetIcon(cond and cond.ready and "clock" or "check")
		row:SetMeta(cond and cond.ready and ("Prête dans %d min"):format(math.ceil(cond.ready / 60)) or nil)
		inert(row)

		return
	end

	local function propose(mask)
		local send = function(labour, margin)
			net.Start("mrp_tuning.RepairQuote")
				net.WriteUInt(mask, 3)
				net.WriteUInt(math.max(0, math.floor(tonumber(labour) or 0)), 32)
				net.WriteUInt(math.Clamp(math.floor(tonumber(margin) or 0), 0, 255), 8)
			net.SendToServer()
		end

		 
		local cost = 0

		for _, line in ipairs(quote.lines) do
			if mask == 0 or (mask == 1 and line.id == "body") or (mask == 2 and line.id == "engine")
				or (mask == 4 and line.id == "tyres") then
				cost = cost + line.price
			end
		end

		 
		local kinds = {}

		for _, line in ipairs(quote.lines) do
			if mask == 0 or (mask == 1 and line.id == "body") or (mask == 2 and line.id == "engine")
				or (mask == 4 and line.id == "tyres") then
				kinds[line.id] = true
			end
		end

		local tariff = T.TariffLabour and T.TariffRepairUnits
			and (T.TariffLabour(LocalPlayer(), T.TariffRepairUnits(kinds, cond), self.m_class))

		T.AskLabour({
			title = mask == 0 and "Tout réparer" or "Réparer un poste",
			costLabel = "Réparations",
			cost = cost,
			currency = "money",
			self = T.Client.extra.self,
			max = T.Client.extra.labourMax,
			tariff = tariff or nil,
			tariffText = "Main-d'œuvre de la réparation",
			tariffNote = T.LabourCoefNote and T.LabourCoefNote(self.m_class) or nil,
		}, send)
	end

	local BIT = { body = 1, engine = 2, tyres = 4 }

	for _, line in ipairs(quote.lines) do
		local row = col:Add("MRPListItem")
		row:SetLabel(("%s : %s"):format(line.name, line.detail))
		row:SetIcon(line.icon)
		row:SetMeta(T.Money(line.price))
		row:SetMetaColor(MRP.Color.Warning)

		if mechanic then
			row.DoClick = function() propose(BIT[line.id]) end
		else
			inert(row)
		end
	end

	 
	 
	local action = col:Add("MRPButton")
	local _, _, _, gapBottom = action:GetDockMargin()
	action:DockMargin(0, MRP.S(MRP.Space.XS), 0, gapBottom)
	action:SetFullWidth(true)
	 
	action:SetIcon(mechanic and "message" or "tool")

	if mechanic then
		 
		 
		action:SetLabel(("Tout réparer : %s"):format(T.Money(quote.price)))
		action.DoClick = function() propose(0) end

		return
	end

	local labour = tonumber(T.Client.extra.labour) or 0

	do
		local total = quote.price + labour

		action:SetLabel(("Tout réparer : %s"):format(T.Money(total)))
		action.DoClick = function()
			MRP.Confirm("Réparation à l'atelier", ("Tout réparer pour %s, main-d'œuvre comprise. Laissez la voiture "
				.. "garée ici, personne au volant, le temps du travail."):format(T.Money(total)), function()
				net.Start("mrp_tuning.NpcRepair")
					net.WriteUInt(self.m_vehicle, 32)
				net.SendToServer()
			end, { confirmLabel = "Faire réparer" })
		end
	end
end









function ATELIER:RestoreListScroll(list)
	local target = self.m_listScroll
	if not target or target <= 0 then return end

	local tries = 0

	list.Think = function(pnl)
		tries = tries + 1

		local bar = pnl:GetVBar()
		bar:SetScroll(target)

		if math.abs(bar:GetScroll() - target) < 1 or tries > 30 then pnl.Think = nil end
	end
end

 
 
 
 
local function optionsOf(slot, current, draft)
	local out = { 1 }

	if slot.dynamic then
		local seen = {}
		local function add(id)
			if id and id ~= 1 and not seen[id] and T.NormOption(slot, id) then
				seen[id] = true
				out[#out + 1] = id
			end
		end

		add(current)

		local stock = {}

		for key in pairs(T.Client.parts or {}) do
			local s, opt = T.ParsePart(key)
			if s == slot then stock[#stock + 1] = opt end
		end

		table.sort(stock)
		for _, id in ipairs(stock) do add(id) end

		add(draft)
	elseif slot.kind == "choice" then
		for _, opt in ipairs(slot.options) do out[#out + 1] = opt.id end
	else
		for grade = 2, slot.maxGrade do out[#out + 1] = grade end
	end

	return out
end

function ATELIER:BuildSlot(slot)
	if not slot then
		self.m_slot = nil

		return self:BuildRight()
	end

	if slot.bodykitIndex then return self:BuildBodyKitSlot(slot) end

	local fam = T.FamilyByID[slot.family]
	self.Viewer:SetView(slot.view or (fam and fam.view) or "overview")

	local fitted = self:Fitted()
	local current = fitted[slot.id] or 1
	local entry = T.Effective(fitted)[slot.id]

	 
	 
	 
	local nav = vgui.Create("Panel", self.Right)
	nav:Dock(TOP)

	local back = vgui.Create("MRPButton", nav)
	back:Dock(LEFT)
	back:SetButtonSize("sm")
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Toutes les pièces")
	back:SizeToLabel()
	nav:SetTall(back:GetTall())
	back.DoClick = function()
		self.m_slot = nil
		self.m_preview = nil
		self:BuildRight()
		self:UpdateGauges()
	end

	local title = vgui.Create("MRPLabel", self.Right)
	title:Dock(TOP)
	title:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	title:SetRole("H3")
	title:SetText(slot.name)

	local help = vgui.Create("MRPLabel", self.Right)
	help:Dock(TOP)
	help:SetRole("Small")
	help:SetColor(MRP.Color.TextSoft)
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText(slot.help or "")

	 
	if entry and entry.cappedBy then
		local req = T.SlotByID[entry.cappedBy]

		local warn = vgui.Create("MRPLabel", self.Right)
		warn:Dock(TOP)
		warn:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		warn:SetRole("SmallStrong")
		warn:SetColor(MRP.Color.Warning)
		warn:SetWrap(true)
		warn:SetAutoHeight(true)
		warn:SetText(("Bridé au niveau %s : %s ne suit pas. Améliorez-le pour libérer la pièce.")
			:format(T.GradeName(entry.effective), string.lower(req and req.name or "?")))
	elseif slot.requires then
		local req = T.SlotByID[slot.requires.slot]

		local note = vgui.Create("MRPLabel", self.Right)
		note:Dock(TOP)
		note:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted)
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetText(("Ne rend pas plus d'un niveau au-dessus de : %s."):format(string.lower(req and req.name or "?")))
	end

	 
	if slot.dynamic then
		local compose = vgui.Create("MRPButton", self.Right)
		compose:Dock(TOP)
		compose:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		compose:SetFullWidth(true)
		compose:SetVariant("outline")
		compose:SetIcon("edit")
		compose:SetLabel("Composer un dégradé")
		compose.DoClick = function()
			local start = self.m_preview ~= nil and self.m_preview ~= 1 and T.ParseGradient(tostring(self.m_preview)) or nil

			self.Viewer:SetView("overview")

			T.OpenGradientComposer(start, function(code)
				if not IsValid(self) then return end

				self.m_customDraft = code
				self.m_preview = code
				self:BuildRight()
			end, {
				anchor = self.Right,
				 
				onChange = function(look)
					if IsValid(self.Viewer) then self.Viewer:SetLiveGradient(look) end
				end,
				onCancel = function()
					if IsValid(self.Viewer) then self.Viewer:SetLiveGradient(nil) end
				end,
			})
		end
	end

	 
	local action = vgui.Create("MRPButton", self.Right)
	action:Dock(BOTTOM)
	action:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	action:SetFullWidth(true)
	self.Action = action

	local list = vgui.Create("MRPScrollPanel", self.Right)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XS)

	self.OptionPanels = {}

	for _, option in ipairs(optionsOf(slot, current, self.m_customDraft)) do
		local stock = option ~= 1 and T.Stock(slot.id, option) or 0
		local isCurrent = tostring(option) == tostring(current)
		local price, currency = T.PriceFor(T.Client.vip == true, slot, option, self.m_class)

		 
		 
		 
		local comp = slot.kind == "tier" and tonumber(option) == T.GOLD_GRADE and T.IsCompSlot and T.IsCompSlot(slot)
		local compLocked = comp and stock == 0 and self:Mode() ~= "mechanic" and not T.CompUnlocked(LocalPlayer(), slot)
		if comp and self:Mode() ~= "mechanic" then price = T.CompMountPrice(LocalPlayer(), slot) end
		 
		local compOff = compLocked and T.CompOnSale ~= nil and not T.CompOnSale(slot)

		local nstate = option ~= 1 and nitroState(self, slot) or nil

		local meta
		if self.m_cart[slot.id] ~= nil and tostring(self.m_cart[slot.id]) == tostring(option) then
			meta = "Au panier"
		elseif isCurrent then
			meta = "Montée"
		elseif option == 1 then
			meta = ""
		elseif nstate then
			meta = nstate == "ready" and "Débloquée" or nstate == "ultra" and ("Réservée " .. T.UltraName())
				or nstate == "locked" and "À débloquer : Boutique" or nstate == "off" and "Désactivée" or "…"
		elseif rimMissing(slot, option) then
			meta = "Modèle absent du serveur"
		elseif stock > 0 then
			meta = "En stock ×" .. stock
		elseif not T.Enabled(slot.id) or compOff then
			meta = "Plus vendue"
		elseif compLocked then
			meta = "À débloquer : Boutique"
		else
			meta = T.FormatPrice(price, currency)
		end

		local card = list:Add("MRPTuningOption")
		card:Setup(T.PartName(slot, option), T.DescribeOption(slot, option), meta,
			T.Rarity(slot, option), isCurrent, T.SlotIcon(slot))

		local opt = option ~= 1 and T.OptionOf(slot, option)
		if opt and opt.swatch then card:SetSwatch(opt.swatch) end
		if opt and opt.gradient then card:SetGradient(opt.gradient) end
		card.OnCursorEntered = function() self:Preview(slot, option, true) end
		card.OnCursorExited = function() self:Preview(slot, self.m_preview, true) end
		card.DoClick = function() self:Preview(slot, option) end

		 
		if slot.id == "horn" and T.HornPreview then
			card.OnCursorEntered = function()
				self:Preview(slot, option, true)
				T.HornPreview(option ~= 1 and option or nil)
			end
			card.DoClick = function()
				self:Preview(slot, option)
				T.HornPreview(option ~= 1 and option or nil)
			end
		end

		self.OptionPanels[tostring(option)] = card
	end

	self:Preview(slot, self.m_preview or current)
end

 
 
 
 
 
 
function ATELIER:Preview(slot, option, hover)
	if option == nil then option = self:Fitted()[slot.id] or 1 end

	self:UpdateGauges(slot.id, option)

	if hover then return end

	self.m_preview = option

	for key, card in pairs(self.OptionPanels or {}) do
		card:SetSelected(key == tostring(option))
	end

	self:UpdateAction(slot, option)
end

 
 
 
 
 
 
 
 
function ATELIER:ShowcaseFor(slotID, option, equip)
	local slot = slotID and T.SlotByID[slotID]
	if not slot then return nil end

	if slot.showcase then return slot.showcase[option] end

	local look = slot.looks and slot.looks[option]

	if look and #T.ExhaustPlacements(look, self.m_class) == 0 then return look end

	return nil
end

function ATELIER:UpdateGauges(slotID, option)
	local fitted = self:Fitted()
	 
	local withCart = self:CartFitted()
	local preview = slotID and T.With(withCart, slotID, option) or withCart
	local before = T.Gauges(fitted)
	local after = T.Gauges(preview)

	 
	 
	if IsValid(self.Viewer) and self.Viewer.SetLooks then
		local mods, _, equip = T.Compose(preview)
		self.Viewer:SetLooks(equip.exhaustLook, equip.wheelScale, self:ShowcaseFor(slotID, option, equip), mods,
			equip.paint, equip.rimModel, equip.paintjob)

		 
		if self.Viewer.SetKitGroups then self.Viewer:SetKitGroups(equip.bodygroups or {}) end
	end

	for _, def in ipairs(T.GaugeDefs) do
		local g = self.GaugePanels[def.id]

		if IsValid(g) then g:SetValues(before[def.id], after[def.id]) end
	end
end

 
 
 

function ATELIER:UpdateAction(slot, option)
	local action = self.Action
	if not IsValid(action) then return end

	local current = self:Fitted()[slot.id] or 1
	local stock = option ~= 1 and T.Stock(slot.id, option) or 0
	local price, currency = T.PriceFor(T.Client.vip == true, slot, option, self.m_class)
	local mechanic = self:Mode() == "mechanic"

	local comp = slot.kind == "tier" and tonumber(option) == T.GOLD_GRADE and T.IsCompSlot and T.IsCompSlot(slot)
	local compLocked = comp and stock == 0 and not mechanic and not T.CompUnlocked(LocalPlayer(), slot)
	if comp and not mechanic then price = T.CompMountPrice(LocalPlayer(), slot) end
	local compOff = compLocked and T.CompOnSale ~= nil and not T.CompOnSale(slot)
	local labour = mechanic and 0 or (tonumber(T.Client.extra.labour) or 0)

	action.DoClick = nil
	action:SetEnabled(true)
	action:SetVariant("primary")
	action:SetIcon(mechanic and "message" or "tool")

	if tostring(option) == tostring(current) then
		action:SetLabel(option == 1 and "Pièce d'origine" or "Déjà montée")
		action:SetEnabled(false)

		return
	end

	local label, confirm
	local nstate, nwhy = option ~= 1 and nitroState(self, slot) or nil

	if nstate and nstate ~= "ready" then
		 
		if (nstate == "locked" or nstate == "ultra") and MRP_Shop and isfunction(MRP_Shop.Open) then
			local price = T.NitroUnlockPrice and T.NitroUnlockPrice()

			action:SetVariant("secondary")
			action:SetIcon(nstate == "ultra" and "vip" or "bag")
			action:SetLabel(nstate == "ultra" and ("Devenir " .. T.UltraName() .. " dans la Boutique")
				or ("Débloquer dans la Boutique" .. (price and (" : " .. T.FormatPrice(price, "gold")) or "")))
			action:MRPTooltip(nwhy or "")
			action.DoClick = function()
				MRP_Shop.Open(nstate == "ultra" and { cat = "vip" } or { key = "nitro:nitro" })
			end
		else
			action:SetLabel(nwhy or "Indisponible")
			action:SetEnabled(false)
		end

		return
	end

	if option == 1 then
		label = "Déposer"
		confirm = ("%s retournera dans votre stock."):format(T.PartName(slot, current))
	elseif nstate == "ready" or (slot.ultraKey and mechanic) then
		label = "Monter"
		confirm = ("Monter %s : la main-d'œuvre seule."):format(T.PartName(slot, option))
	elseif stock > 0 then
		label = "Monter depuis le stock"
		confirm = ("Monter %s, prise dans votre stock."):format(T.PartName(slot, option))
	elseif not T.Enabled(slot.id) then
		action:SetLabel("Cette pièce n'est plus vendue")
		action:SetEnabled(false)

		return
	elseif slot.bodykitIndex and self:BodyKitWhy(slot) then
		action:SetLabel(self:BodyKitWhy(slot))
		action:SetEnabled(false)

		return
	elseif rimMissing(slot, option) then
		action:SetLabel("Modèle de jante absent du serveur")
		action:SetEnabled(false)

		return
	elseif compLocked then
		 
		 
		local fiche = not compOff and MRP_Shop and isfunction(MRP_Shop.Open)

		action:SetLabel(compOff and "Plus vendue en Gold" or (fiche and "Débloquer dans la Boutique" or "À débloquer en boutique Gold"))
		action:SetEnabled(fiche == true)

		if fiche then
			action:SetIcon("gold")
			action.DoClick = function() MRP_Shop.Open({ key = "competition:" .. tostring(slot.id) }) end
		end

		return
	else
		label = "Acheter et monter : " .. T.FormatPrice(price, currency)
		confirm = ("Acheter %s pour %s et la monter."):format(T.PartName(slot, option),
			T.FormatPrice(price, currency))

		if currency == "gold" then
			confirm = confirm .. " Le Gold est pris dans votre coffre, sinon dans votre poche."
		end
	end

	if mechanic then
		local asked = istable(T.Client.extra.request) and T.Client.extra.request[slot.id]

		action:SetLabel(asked and tostring(asked) == tostring(option) and "Proposer au client (sa demande)" or "Proposer au client")
		action.DoClick = function() self:AskQuote(slot, option) end

		return
	end

	






	local inCart = self.m_cart[slot.id]

	if inCart ~= nil and tostring(inCart) == tostring(option) then
		action:SetVariant("outline")
		action:SetIcon("close")
		action:SetLabel("Retirer du panier")
		action.DoClick = function()
			self.m_cart[slot.id] = nil
			self:CartChanged(slot, option)
		end

		return
	end

	local priceText = option == 1 and "dépose" or slot.ultraKey and "main-d'œuvre seule" or stock > 0 and "en stock"
		or T.FormatPrice(price, currency)

	action:SetIcon("plus")
	action:SetLabel((inCart ~= nil and "Remplacer au panier : " or "Ajouter au panier : ") .. priceText)
	action.DoClick = function()
		self.m_cart[slot.id] = option
		self:CartChanged(slot, option)
	end
end

 
function ATELIER:CartChanged(slot, option)
	if slot and self.m_slot == slot.id then
		self:BuildRight()
	end

	self:BuildCartBar()
	self:UpdateGauges(slot and slot.id, option)
end

 
function ATELIER:CartFitted()
	local fitted = self:Fitted()

	for slotID, option in pairs(self.m_cart or {}) do
		fitted = T.With(fitted, slotID, option)
	end

	return fitted
end

 
 
 
function ATELIER:LinePrice(slot, option)
	if tostring(option) == "1" then return 0, "money", "Dépose" end

	 
	if slot.ultraKey then return 0, "money", "Débloquée" end

	local stock = T.Stock(slot.id, option)
	if stock > 0 then return 0, "money", "En stock" end

	local price, currency = T.PriceFor(T.Client.vip == true, slot, option, self.m_class)

	local comp = slot.kind == "tier" and tonumber(option) == T.GOLD_GRADE and T.IsCompSlot and T.IsCompSlot(slot)
	if comp then price = T.CompMountPrice(LocalPlayer(), slot) end

	return price, currency, T.FormatPrice(price, currency)
end

 
function ATELIER:CartLines()
	local lines, money, gold = {}, 0, 0

	for _, slot in ipairs(T.Slots) do
		local option = self.m_cart[slot.id]

		if option ~= nil then
			local price, currency, text = self:LinePrice(slot, option)

			lines[#lines + 1] = { slot = slot, option = option, price = price, currency = currency, text = text }

			if currency == "gold" then gold = gold + price else money = money + price end
		end
	end

	return lines, money, gold
end

 
 
function ATELIER:BuildCartBar()
	local bar = self.CartBar
	if not IsValid(bar) then return end

	bar:Clear()

	 
	 
	bar.PerformLayout = function(pnl) pnl:SizeToChildren(false, true) end
	bar:InvalidateLayout()

	local S = MRP.S
	local mode = self:Mode()

	if mode == "mechanic" then
		if T.Client.extra.self then bar:SetTall(0) return end

		local asked = istable(T.Client.extra.request) and table.Count(T.Client.extra.request) or 0

		local note = vgui.Create("MRPLabel", bar)
		note:Dock(TOP)
		note:SetRole("Small")
		note:SetColor(asked > 0 and MRP.Color.Warning or MRP.Color.TextSoft)
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetText(asked > 0 and ("Le client a demandé %d pièce%s (« Demandé » dans la liste) : proposez-les une à une.")
			:format(asked, asked > 1 and "s" or "")
			or "Le client peut préparer sa demande lui-même, sans vous : pièces et carrosserie, qu'il vous envoie.")

		local open = vgui.Create("MRPButton", bar)
		open:Dock(TOP)
		open:DockMargin(0, S(MRP.Space.XS), 0, 0)
		open:SetFullWidth(true)
		open:SetVariant("secondary")
		open:SetIcon("users")
		open:SetLabel("Ouvrir l'atelier au client")
		open:MRPTooltip("Il prépare sa demande de chez lui pendant 30 minutes ; elle arrive dans votre tablette, Interventions.")
		open.DoClick = function()
			net.Start("mrp_tuning.StudioPass")
			net.SendToServer()
		end

		return
	end

	local lines, money, gold = self:CartLines()
	local paint = self.m_paintReq and #self.m_paintReq or 0
	local request = mode == "request"
	local labour = tonumber(T.Client.extra.labour) or 0

	local title = vgui.Create("MRPLabel", bar)
	title:Dock(TOP)
	title:SetRole("BodyStrong")

	local count = #lines
	local parts = count .. " pièce" .. (count > 1 and "s" or "")
	if request and paint > 0 then parts = parts .. ", " .. paint .. " couche" .. (paint > 1 and "s" or "") end

	title:SetText((request and "Ma demande : " or "Panier : ") .. parts)

	local sum = vgui.Create("MRPLabel", bar)
	sum:Dock(TOP)
	sum:SetRole("Small")
	sum:SetColor(MRP.Color.TextSoft)
	sum:SetWrap(true)
	sum:SetAutoHeight(true)

	local total = T.Money(money) .. (gold > 0 and (" + " .. T.FormatPrice(gold, "gold")) or "")

	if count == 0 and paint == 0 then
		sum:SetText(request and "Ajoutez des pièces, et la carrosserie à la cabine de peinture, puis envoyez votre demande."
			or "Choisissez une pièce et un cran, puis « Ajouter au panier ».")
	elseif request then
		sum:SetText(("Pièces : %s (prix indicatif)%s. La main-d'œuvre est celle du mécanicien.")
			:format(total, paint > 0 and ", carrosserie à la cabine" or ""))
	else
		sum:SetText(("Pièces : %s, main-d'œuvre : %s, total : %s"):format(total, T.Money(labour * count),
			T.Money(money + labour * count) .. (gold > 0 and (" + " .. T.FormatPrice(gold, "gold")) or "")))
	end

	local row = vgui.Create("Panel", bar)
	row:Dock(TOP)
	row:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local go = vgui.Create("MRPButton", row)
	go:Dock(RIGHT)
	go:SetVariant("primary")
	go:SetIcon(request and "message" or "check")
	go:SetLabel(request and "Envoyer ma demande" or "Valider le panier")
	go:SizeToLabel()
	go:SetEnabled(count > 0 or paint > 0)
	go.DoClick = function() if request then self:SendRequest() else self:ValidateCart() end end

	local detail = vgui.Create("MRPButton", row)
	detail:Dock(LEFT)
	detail:SetVariant("ghost")
	detail:SetIcon("menu")
	detail:SetLabel("Détail")
	detail:SizeToLabel()
	detail:SetEnabled(count > 0 or paint > 0)
	detail.DoClick = function() self:OpenCartDetail() end

	row:SetTall(go:GetTall())
end

 
function ATELIER:OpenCartDetail()
	if IsValid(self.m_cartDetail) then self.m_cartDetail:Remove() end

	local S = MRP.S
	local request = self:Mode() == "request"
	local lines, money, gold = self:CartLines()
	local labour = request and 0 or (tonumber(T.Client.extra.labour) or 0)

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(request and "Ma demande" or "Le panier")
	frame:SetSubtitle("Cliquez une ligne pour la retirer")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetSize(S(560), S(560))
	frame:Center()
	frame:MakePopup()
	self.m_cartDetail = frame

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	for _, l in ipairs(lines) do
		local item = list:Add("MRPListItem")
		item:SetLabel(l.slot.name .. " - " .. T.PartName(l.slot, l.option))
		item:SetIcon(T.SlotIcon(l.slot))
		item:SetMeta(l.text)
		item:MRPTooltip("Retirer du panier")
		item.DoClick = function()
			self.m_cart[l.slot.id] = nil
			self:CartChanged(l.slot, nil)
			self:OpenCartDetail()
		end
	end

	for i, it in ipairs(self.m_paintReq or {}) do
		local layer = T.PaintLayerByID[it[1]]
		local item = list:Add("MRPListItem")
		item:SetLabel((layer and layer.name or it[1]) .. " - " .. T.PaintName(it[1], it[2]))
		item:SetIcon("palette")
		item:SetMeta(T.FormatPrice(T.PaintPrice(it[1], it[2], self.m_class) or 0, "money"))
		item:MRPTooltip("Retirer de la demande")
		item.DoClick = function()
			table.remove(self.m_paintReq, i)
			if #self.m_paintReq == 0 then self.m_paintReq = nil end
			self:BuildCartBar()
			self:OpenCartDetail()
		end
	end

	local foot = vgui.Create("MRPLabel", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)
	foot:SetRole("BodyStrong")
	foot:SetText(request and ("Pièces : %s (indicatif)"):format(T.Money(money))
		or ("Total : %s%s (main-d'œuvre %s comprise)"):format(T.Money(money + labour * #lines),
			gold > 0 and (" + " .. T.FormatPrice(gold, "gold")) or "", T.Money(labour * #lines)))
end

 
function ATELIER:ValidateCart()
	local lines, money, gold = self:CartLines()
	if #lines == 0 then return end

	local labour = (tonumber(T.Client.extra.labour) or 0) * #lines
	local text = ("%d pièce%s : %s de pièces, %s de main-d'œuvre, soit %s%s. Elles sont achetées et montées dans l'ordre ; si l'une ne passe pas, le reste n'est pas touché.")
		:format(#lines, #lines > 1 and "s" or "", T.Money(money), T.Money(labour), T.Money(money + labour),
			gold > 0 and (" et " .. T.FormatPrice(gold, "gold")) or "")

	MRP.Confirm("Valider le panier", text, function()
		net.Start("mrp_tuning.DoCart")
			net.WriteUInt(self.m_vehicle, 32)
			net.WriteUInt(math.min(#lines, 24), 5)

			for i = 1, math.min(#lines, 24) do
				MRP.Net.WriteString(lines[i].slot.id, 32)
				MRP.Net.WriteString(tostring(lines[i].option), 16)
			end
		net.SendToServer()

		if not IsValid(self) then return end

		self.m_cart = {}
		self.m_slot = nil
		self:BuildRight()
		self:BuildCartBar()
		self:UpdateGauges()
	end, { confirmLabel = "Acheter et monter" })
end

 
function ATELIER:SendRequest()
	local lines = self:CartLines()
	local paint = self.m_paintReq or {}
	if #lines + #paint == 0 then return end

	MRP.Confirm("Envoyer ma demande", ("%d pièce%s et %d couche%s de carrosserie. Le mécanicien vous enverra le devis : vous l'accepterez ou non.")
		:format(#lines, #lines > 1 and "s" or "", #paint, #paint > 1 and "s" or ""), function()
		net.Start("mrp_tuning.RequestSend")
			net.WriteUInt(self.m_vehicle, 32)
			net.WriteUInt(math.min(#lines, 24), 5)

			for i = 1, math.min(#lines, 24) do
				MRP.Net.WriteString(lines[i].slot.id, 32)
				MRP.Net.WriteString(tostring(lines[i].option), 16)
			end

			net.WriteUInt(math.min(#paint, 24), 5)

			for i = 1, math.min(#paint, 24) do
				MRP.Net.WriteString(paint[i][1], 16)
				MRP.Net.WriteString(paint[i][2], 16)
			end
		net.SendToServer()

		if not IsValid(self) then return end

		self.m_cart = {}
		self.m_paintReq = nil
		self:Close()
	end, { confirmLabel = "Envoyer" })
end

 
function ATELIER:AskQuote(slot, option)
	local send = function(labour, margin)
		net.Start("mrp_tuning.Quote")
			MRP.Net.WriteString(slot.id, 32)
			MRP.Net.WriteString(tostring(option), 16)
			net.WriteUInt(math.max(0, math.floor(tonumber(labour) or 0)), 32)
			net.WriteUInt(math.Clamp(math.floor(tonumber(margin) or 0), 0, 255), 8)
		net.SendToServer()
	end

	local removal = option == 1
	local stock = not removal and T.Stock(slot.id, option) > 0
	local price, currency = T.PriceFor(T.Client.vip == true, slot, option, self.m_class)

	T.AskLabour({
		title = removal and ("Déposer : " .. T.PartName(slot, self:Fitted()[slot.id] or 1)) or T.PartName(slot, option),
		costLabel = "Pièce",
		cost = (removal or stock) and 0 or price,
		costText = removal and "Aucune (dépose)" or stock and "Dans le stock du client" or nil,
		currency = currency,
		self = T.Client.extra.self,
		max = T.Client.extra.labourMax,
		 
		tariff = T.TariffLabour and (T.TariffLabour(LocalPlayer(), { part = 1 }, self.m_class)) or nil,
		tariffNote = T.LabourCoefNote and T.LabourCoefNote(self.m_class) or nil,
		tariffText = removal and "Dépose de la pièce" or "Pose de la pièce",
	}, send)
end

 
function ATELIER:Reveal()
	self.m_underStudio = nil
	self:SetVisible(true)
	if IsValid(self.m_backdrop) then self.m_backdrop:SetVisible(true) end
	self:MoveToFront()
	self:RequestFocus()
end

 
 
 
 
function ATELIER:OnRemove()
	if IsValid(self.m_cartDetail) then self.m_cartDetail:Remove() end

	local base = baseclass.Get("MRPFrame")
	if base and base.OnRemove then base.OnRemove(self) end
end

vgui.Register("MRPTuningAtelier", ATELIER, "MRPFrame")

 
 
 

function T.OpenAtelierUI()
	 
	 
	if IsValid(T.UI) and T.UI.m_mode == T.Client.extra.mode then
		 
		 
		if T.UI.m_underStudio and not IsValid(T.StudioUI) then T.UI:Reveal() end

		T.UI:Refresh()

		return
	end

	if IsValid(T.UI) then T.UI:Remove() end

	 
	if IsValid(T.StudioUI) and T.StudioUI.m_atelier then T.StudioUI:Remove() end

	local frame = vgui.Create("MRPTuningAtelier")
	frame.m_mode = T.Client.extra.mode
	frame:SetShowLogo(true)

	if frame.m_mode == "mechanic" then
		 
		frame:SetResponsiveSize(0.8, 0.82, 980, 620, 1640, 1000)
	else
		 
		 
		frame:SetSize(ScrW(), ScrH())
		frame:SetRadius(0)
		frame:SetDraggable(false)
		frame.m_noWorld = true
	end

	frame:Build()
	frame:Open()
	frame:Refresh()

	frame.OnClose = function() T.UI = nil end

	T.UI = frame
end








local NO_WORLD = CreateClientConVar("mrp_tuning_atelier_noworld", "1", true, false,
	"Atelier de préparation : ne pas dessiner le monde derrière la fenêtre (0 : le dessiner).", 0, 1)

hook.Add("RenderScene", "mrp_tuning.Atelier", function()
	local f = T.UI
	if not (IsValid(f) and f.m_noWorld) or f.m_closing or not NO_WORLD:GetBool() then return end

	 
	 
	if not f:IsVisible() and not (f.m_underStudio and IsValid(T.StudioUI)) then return end

	local c = MRP.Color.Base
	render.Clear(c.r, c.g, c.b, 255, true, true)

	return true
end)

hook.Add("MRP_Tuning.State", "mrp_tuning.UI", function()
	if IsValid(T.UI) and not T.Client.extra.open then T.UI:Refresh() end
end)

hook.Add("MRP_Tuning.Catalog", "mrp_tuning.UI", function()
	if IsValid(T.UI) then T.UI:Refresh() end
end)

