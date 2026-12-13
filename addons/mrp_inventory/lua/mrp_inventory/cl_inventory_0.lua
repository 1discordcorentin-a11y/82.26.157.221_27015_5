-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_inventory.lua













MRP_Inventory = MRP_Inventory or {}

local CFG = MRP_Inventory.Config

 
MRP_Inventory.Bag = MRP_Inventory.Bag or {}
MRP_Inventory.SlotCount = MRP_Inventory.SlotCount or 0

 
 
 

local CARD = {}

function CARD:Init()
	 
	self:SetText("")
	self:SetCursor("hand")

	self.m_actions = {}
end

 
 
 
 
 
 
 
local function weaponClass(item)
	if item.kind ~= "weapon" or not vgui.GetControlTable("MRPWeaponView") then return nil end

	local swep = MRP.Weapon and MRP.Weapon.Get and MRP.Weapon.Get(item.class)
	if not swep or not swep.IsTFAWeapon then return nil end

	return item.class
end

 
function CARD:BuildWeaponView(class, atts)
	local view = vgui.Create("MRPWeaponView", self)
	view:SetWeapon(class)

	local display = view.m_display
	if display and istable(atts) and #atts > 0 then pcall(display.SetAttachments, display, atts) end

	 
	view.Think = function(v) v:SetSpin(self:IsHovered()) end

	 
	 
	if MRP.Photo and view.PhotoScene then
		MRP.Photo.Wrap(view, {
			live = function() return self:IsHovered() end,
			ready = function(v) return v:PhotoReady() end,
			scene = function(v, rtw, rth, w, h) v:PhotoScene(rtw, rth, w, h) end,
			signature = function(v) return v.m_class, v.m_display end,
		})
	end

	return view
end

 
function CARD:BuildModelView()
	local view = vgui.Create("DModelPanel", self)
	view:SetMouseInputEnabled(false)
	view:SetAnimated(false)
	view.LayoutEntity = function(_, ent)
		 
		if not self:IsHovered() then return end

		ent:SetAngles(Angle(0, RealTime() * 40 % 360, 0))
	end

	 
	 
	 
	if MRP.Photo then
		MRP.Photo.Wrap(view, { live = function() return self:IsHovered() end })
	end

	return view
end

 
 
 
 
 
 
function CARD:SetActions(actions)
	self.m_actions = actions or {}

	self:SetCursor(#self.m_actions > 0 and "hand" or "arrow")

	return self
end

function CARD:Setup(item)
	self.m_item = item

	if IsValid(self.View) then self.View:Remove() end

	local class = weaponClass(item)

	if class then
		 
		 
		 
		self.View = self:BuildWeaponView(class, istable(item.mount) and item.mount or item.atts)
		self.Model = nil
	else
		self.View = self:BuildModelView()
		self.Model = self.View
	end

	self:InvalidateLayout()

	local ent

	if self.Model then
		self.Model:SetModel(item.model ~= "" and item.model or CFG.FallbackModel)
		ent = self.Model:GetEntity()
	end

	if IsValid(ent) then
		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		self.Model:SetFOV(38)
		self.Model:SetCamPos(center + Vector(size * 1.6, size * 1.6, size * 1.1))
		self.Model:SetLookAt(center)

		 
		 
		 
		 
		local ok, err = pcall(hook.Run, "MRP.Inventory.CardModel", ent, item)
		if not ok then ErrorNoHalt("[mrp_inventory] CardModel : " .. tostring(err) .. "\n") end

		 
		if MRP.Photo then MRP.Photo.Retake(self.Model) end
	end

	 
	 
	local okDetail, detail = pcall(hook.Run, "MRP.Inventory.ItemDetail", item)
	self.m_detail = (okDetail and isstring(detail) and detail ~= "") and detail or nil

	return self
end

 
 
 
 
 
 
function CARD:ItemName()
	local name = self.m_item and self.m_item.name or ""

	if string.sub(name, 1, 1) == "#" then
		return language.GetPhrase(string.sub(name, 2))
	end

	return name
end

 
function CARD:OpenMenu()
	if #self.m_actions == 0 then return end

	MRP.Menu(self.m_actions)
end

 
 
 
function CARD:OnMousePressed(code)
	if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end

	MRP.Play("Click")

	self:OpenMenu()
end

 
function CARD:TextHeight()
	return MRP.S(38)
end

function CARD:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)

	 
	 
	 
	local textTop = h - pad - self:TextHeight()

	self.m_textY = textTop

	if not IsValid(self.View) then return end

	self.View:SetPos(pad, pad)
	self.View:SetSize(w - pad * 2, math.max(MRP.S(36), textTop - pad * 2))
end

function CARD:Paint(w, h)
	local item = self.m_item
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local radius = MRP.S(MRP.Radius.MD)

	MRP.Draw.Shadow(0, 0, w, h, radius, MRP.Elevation.Low)
	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Color.Elevated)

	if hover > 0.01 then
		 
		 
		 
		MRP.Draw.RoundedBox(0, 0, w, h, radius,
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))

		 
		 
		MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin),
			MRP.Alpha(MRP.Color.Text, 255 * hover))
	end

	if not item then return end

	local pad = MRP.S(MRP.Space.SM)
	local y = self.m_textY or (h * 0.6)

	 
	 
	if #self.m_actions > 0 then
		local s = MRP.S(15)

		MRP.Icon("more", w - s - pad, pad, s,
			MRP.Alpha(MRP.Color.TextMuted, 90 + 165 * hover))
	end

	draw.SimpleText(MRP.Truncate(self:ItemName(), MRP.Font.SmallStrong, w - pad * 2),
		MRP.Font.SmallStrong, pad, y, MRP.Color.Text)

	local qty = istable(item.data) and tonumber(item.data.qty) or 1

	 
	 
	local kind = (self.m_detail or (item.kind == "weapon" and "Arme" or "Objet")) .. (qty > 1 and (" · pile de " .. qty) or "")

	if item.bound then
		kind = item.holderName and ("En main · " .. item.holderName) or "Dotation du véhicule"
	end

	draw.SimpleText(MRP.Truncate(kind, MRP.Font.Caption, w - pad * 2),
		MRP.Font.Caption, pad, y + MRP.S(20), item.bound and MRP.Color.Info or MRP.Color.TextMuted)

	 
	if qty > 1 then
		draw.SimpleText("×" .. qty, MRP.Font.Title, pad, pad, MRP.Color.Text)
	end
end

vgui.Register("MRPInventoryCard", CARD, "DButton")

 
 
 

local SLOT = {}

function SLOT:Paint(w, h)
	local radius = MRP.S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Alpha(MRP.Color.Surface, 120))
	MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin),
		MRP.Alpha(MRP.Color.Border, 140))

	MRP.Icon("plus", w / 2 - MRP.S(8), h / 2 - MRP.S(8), MRP.S(16),
		MRP.Alpha(MRP.Color.TextMuted, 90))
end

vgui.Register("MRPInventorySlot", SLOT, "Panel")

 
 
 

local frame
















local pending = {}













local function carriedWeapons()
	local ply = LocalPlayer()
	local out, kept, service = {}, {}, false

	if not IsValid(ply) then return out, kept, service end

	for _, wep in ipairs(ply:GetWeapons()) do
		if IsValid(wep) then
			local class = wep:GetClass()
			local name = wep.GetPrintName and wep:GetPrintName() or class
			 
			local why
			if MRP_Inventory.WhyKept then
				why = MRP_Inventory.WhyKept(ply, wep)
			elseif hook.Run("MRP.WeaponLocked", ply, wep) or MRP_Inventory.JobIssued(ply, wep)
				or not MRP_Inventory.ClassAllowed("weapon", class) then
				why = { quiet = true }
			end

			if not why then
				out[#out + 1] = {
					class = class,
					name = name,
					allowed = true,
					pending = pending[class] ~= nil,
				}
			elseif why.service then
				service = true
			elseif not why.quiet then
				kept[#kept + 1] = { class = class, name = name, tag = why.tag, reason = why.text }
			end
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)
	table.sort(kept, function(a, b) return a.name < b.name end)

	return out, kept, service
end

 
function MRP_Inventory.AddKeptRows(parent, kept)
	if not kept or #kept == 0 then return end

	local caption = parent:Add("MRPLabel")
	caption:Dock(TOP)
	caption:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	caption:SetRole("Caption")
	caption:SetColor(MRP.Color.TextMuted)
	caption:SetText("Restent sur vous")
	caption:SizeToContentsY()

	for _, entry in ipairs(kept) do
		local row = parent:Add("MRPListItem")
		row:Dock(TOP)
		row:SetLabel(entry.name)
		row:SetIcon("shield")
		row:SetMeta(entry.tag or "Ne se range pas")
		row:SetMetaColor(MRP.Color.TextMuted)
		row:SetMuted(true)
		row:MRPTooltip(entry.reason or "Cette arme ne se range pas.")
	end
end







MRP_Inventory.CarriedWeapons = carriedWeapons

 
function MRP_Inventory.MarkPending(class)
	pending[class] = CurTime() + 2
end

 
 
 
function MRP_Inventory.SweepPending(ply)
	local changed = false

	for class, expiry in pairs(pending) do
		if not IsValid(ply) or not ply:HasWeapon(class) or CurTime() > expiry then
			pending[class] = nil
			changed = true
		end
	end

	return changed
end

 
local function send(message, write)
	net.Start(message)

	if write then write() end

	net.SendToServer()
end

 
local function buildBag(parent)
	local items = MRP_Inventory.Bag
	local slots = math.max(MRP_Inventory.SlotCount, #items)

	if slots == 0 then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("license")
		empty:SetTitle("Inventaire indisponible")
		empty:SetDescription("Le serveur n'a pas encore envoyé votre inventaire.")

		return
	end

	local grid = parent:Add("MRPGrid")
	grid:Dock(TOP)
	 
	 
	grid:SetMinColumn(124)
	grid:SetGap(MRP.Space.XS)
	grid:SetRowHeight(134)

	


	local function dropOn(target, index)
		return function(self, panels, dropped)
			if not dropped then return end
			local src = panels[1]
			if not IsValid(src) or not src.m_item then return end
			local a, b = src.m_item, target and target.m_item
			if b and a.uid ~= b.uid and a.kind == "entity" and a.class == b.class and a.model == b.model then
				send("mrp_inventory.Merge", function() net.WriteUInt(a.uid, 32) net.WriteUInt(b.uid, 32) end)
			elseif not b or a.uid ~= b.uid then
				send("mrp_inventory.Move", function() net.WriteUInt(a.uid, 32) net.WriteUInt(math.Clamp(index, 1, 255), 8) end)
			end
			surface.PlaySound("ui/buttonclick.wav")
		end
	end

	for index = 1, slots do
		local item = items[index]

		if item then
			local card = grid:Add("MRPInventoryCard")
			card:Setup(item)
			if card.Droppable then card:Droppable("mrp_inventory_item") end
			if card.Receiver then card:Receiver("mrp_inventory_item", dropOn(card, index)) end

			local function take(equip)
				send("mrp_inventory.Take", function()
					net.WriteUInt(item.uid, 32)
					net.WriteBool(equip)
				end)
			end

			local actions = {}

			if item.kind == "weapon" then
				actions[#actions + 1] = { label = "Prendre en main", icon = "shield",
					onClick = function() take(true) end }
			end

			actions[#actions + 1] = { label = "Poser au sol", icon = "arrowdown",
				variant = item.kind == "weapon" and "danger" or nil,
				onClick = function() take(false) end }

			card:SetActions(actions)
		else
			local slot = grid:Add("MRPInventorySlot")
			if slot.Receiver then slot:Receiver("mrp_inventory_item", dropOn(nil, index)) end
		end
	end
end

 
local function buildCarried(parent)
	local weapons_, kept, service = carriedWeapons()

	if service then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("shield")
		empty:SetTitle("En service")
		empty:SetDescription("Vos armes ne passent pas par le sac pendant le service : vous n'avez que votre dotation.")

		return
	end

	if #weapons_ == 0 then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("shield")
		empty:SetTitle(#kept > 0 and "Rien à ranger" or "Les mains vides")
		empty:SetDescription(#kept > 0 and "Les armes ci-dessous restent sur vous : survolez-en une pour savoir pourquoi."
			or "Vous ne portez rien qui se range.")

		MRP_Inventory.AddKeptRows(parent, kept)

		return
	end

	for _, entry in ipairs(weapons_) do
		local row = parent:Add("MRPListItem")
		row:Dock(TOP)
		row:SetLabel(entry.name)
		row:SetIcon("shield")

		if entry.pending then
			row:SetMeta("Rangement…")
			row:SetMetaColor(MRP.Color.Info)
			row:SetMuted(true)
		elseif entry.allowed then
			row:SetMeta("Ranger")
			row:SetMetaColor(MRP.Color.Success)

			row.DoClick = function()
				send("mrp_inventory.Store", function()
					MRP.Net.WriteString(entry.class, CFG.MaxClass)
				end)

				 
				 
				MRP_Inventory.MarkPending(entry.class)

				row:SetMeta("Rangement…")
				row:SetMetaColor(MRP.Color.Info)
				row:SetMuted(true)
				row.DoClick = nil
			end
		else
			row:SetMeta("Refusé")
			row:SetMetaColor(MRP.Color.Danger)
			row:SetMuted(true)
			row:MRPTooltip(entry.reason or "Cette arme ne se range pas.")
		end
	end

	MRP_Inventory.AddKeptRows(parent, kept)
end

 
local function rebuild()
	if not IsValid(frame) then return end

	frame:SetSubtitle(("%d/%d emplacements occupés")
		:format(#MRP_Inventory.Bag, MRP_Inventory.SlotCount))

	frame.Content:Clear()

	 
	 
	 
	hook.Run("MRP.Inventory.BagExtra", frame.Content, frame.Tabs:GetActiveTab(), frame)

	if frame.Tabs:GetActiveTab() == "carried" then
		buildCarried(frame.Content)
	else
		buildBag(frame.Content)
	end
end

MRP_Inventory.Rebuild = rebuild

 
function MRP_Inventory.Open()
	if IsValid(frame) then
		frame:Close()
		frame = nil

		return
	end

	 
	 
	send("mrp_inventory.Open")

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Inventaire")
	frame:SetIcon("license")
	frame:SetResponsiveSize(0.46, 0.66, 640, 480, 960, 860)
	frame:SetBodyPadding(MRP.Space.LG)

	 
	 
	 
	frame:SetVeil(false)

	frame:Open()

	frame.Tabs = vgui.Create("MRPTabs", frame.Body)
	frame.Tabs:Dock(TOP)
	frame.Tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	frame.Tabs:AddTab("bag", "Sac", "license")
	frame.Tabs:AddTab("carried", "Sur moi", "shield")
	frame.Tabs.OnTabChanged = function() rebuild() end

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("between")

	local hint = footer:Add("MRPLabel")
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Clic gauche avec l'arme : ranger ce qui est visé.")
	hint:SizeToContentsX()

	local grab = footer:Add("MRPButton")
	grab:SetLabel("Ranger ce que je vise")
	grab:SetIcon("plus")
	grab:SetButtonSize("sm")
	grab:SizeToLabel()
	grab.DoClick = function() send("mrp_inventory.StoreAimed") end

	 
	footer:SizeToChildren()

	frame.Content = vgui.Create("MRPScrollPanel", frame.Body)
	frame.Content:Dock(FILL)
	frame.Content:SetItemSpacing(MRP.Space.XS)

	





	frame.m_nextWatch = 0
	frame.m_signature = nil

	 
	 
	local baseThink = frame.Think

	frame.Think = function(self)
		baseThink(self)

		if self.m_nextWatch > CurTime() then return end

		self.m_nextWatch = CurTime() + 0.25

		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local classes = {}

		for _, wep in ipairs(ply:GetWeapons()) do
			if IsValid(wep) then classes[#classes + 1] = wep:GetClass() end
		end

		table.sort(classes)

		local signature = table.concat(classes, ",")
		local changed = signature ~= self.m_signature

		self.m_signature = signature

		 
		 
		if MRP_Inventory.SweepPending(ply) then changed = true end

		if changed and self.Tabs:GetActiveTab() == "carried" then rebuild() end
	end

	rebuild()
end

 
 
 

net.Receive("mrp_inventory.Sync", function()
	MRP_Inventory.SlotCount = net.ReadUInt(8)

	local items = MRP.Net.ReadTable(48000)

	MRP_Inventory.Bag = istable(items) and items or {}

	rebuild()

	 
	 
	 
	hook.Run("MRP.Inventory.Synced")
end)

concommand.Add("mrp_inventory", function()
	if not MRP_Inventory.AllowCommand() then
		return MRP.Notify("L'inventaire s'ouvre avec l'arme.", "warning")
	end

	MRP_Inventory.Open()
end)

