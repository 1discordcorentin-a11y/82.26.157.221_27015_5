-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/cl_armory.lua














local A = MRP_Armory

 
 
 
















local VIEW = {}

function VIEW:Init()
	self:SetMouseInputEnabled(false)
	self.m_yaw = 0
end











local queue = {}

local function mount(view)
	local class = view.m_class

	if class and class ~= "" and MRP.Weapon and MRP.Weapon.Display then
		view.m_display = MRP.Weapon.Display(class)
	end

	 
	if view.m_display and view.m_pendingAtts then
		local atts = view.m_pendingAtts
		view.m_pendingAtts = nil
		view:SetAttachments(atts)
	end
end

hook.Add("Think", "mrp_armory.MountViews", function()
	while #queue > 0 do
		local view = table.remove(queue, 1)

		if IsValid(view) and view.m_queued then
			view.m_queued = nil
			mount(view)

			return
		end
	end
end)

 
function VIEW:SetDeferred(on)
	self.m_deferred = on and true or nil
end

function VIEW:SetWeapon(class)
	if self.m_class == class then return end

	self.m_class = class

	if self.m_display then self.m_display:Remove() self.m_display = nil end

	self.m_attSig = nil

	if not class or class == "" then
		self.m_queued = nil
		return
	end

	if self.m_deferred then
		if not self.m_queued then
			self.m_queued = true
			queue[#queue + 1] = self
		end

		return
	end

	mount(self)
end

 
 
function VIEW:SetAttachments(atts)
	atts = istable(atts) and atts or {}

	if self.m_queued then self.m_pendingAtts = atts return end

	local sig = table.concat(atts, ",")

	if self.m_attSig == sig or not self.m_display then return end

	self.m_attSig = sig
	self.m_display:SetAttachments(atts)
end

 
 
function VIEW:Highlight(atts, color, life)
	local display = self.m_display
	if not display then return end

	local names = {}

	for _, a in ipairs(atts or {}) do
		for _, name in ipairs(MRP.Weapon.AttElements(self.m_class, a) or {}) do names[#names + 1] = name end
	end

	if #names == 0 then
		display:ClearHighlight()
	else
		display:SetHighlight(names, color, life)
	end
end

 
function VIEW:ShouldSpin() return false end

 
local function visibleRect(panel) return MRP.VisibleRect(panel) end

 
local function framing(self, display, w, h)
	local mins, maxs = display:Bounds()
	if not mins then return nil end

	 
	local ang = Angle(0, self.m_yaw, 0)
	local center = (mins + maxs) / 2
	center:Rotate(ang)

	display:SetTransform(-center, ang, 1)

	 
	 
	 
	 
	local size = display:Size()
	local aspect = w / math.max(h, 1)
	local dist = math.max(size * 0.95, size * 0.55 * aspect) / (2 * math.tan(math.rad(15)))

	return Vector(dist * 0.12, dist, dist * 0.18), dist
end

 
local function drawLit(display) return MRP.Weapon.DrawLit(display) end

function VIEW:Paint(w, h)
	local display = self.m_display
	if not display then return end

	local mins = display:Bounds()
	if not mins then return end

	local cx, cy, cx2, cy2 = visibleRect(self)
	if cx2 <= cx or cy2 <= cy then return end

	if self:ShouldSpin() then self.m_yaw = (self.m_yaw + FrameTime() * 40) % 360 end

	local camPos, dist = framing(self, display, w, h)
	local x, y = self:LocalToScreen(0, 0)

	render.SetScissorRect(cx, cy, cx2, cy2, true)
	cam.Start3D(camPos, (-camPos):Angle(), 30, x, y, w, h, 1, dist * 4)
		drawLit(display)
	cam.End3D()
	render.SetScissorRect(0, 0, 0, 0, false)
end

 
 
 
function VIEW:PhotoScene(rtw, rth, w, h)
	local display = self.m_display
	if not display then return end

	local camPos, dist = framing(self, display, w, h)
	if not camPos then return end

	cam.Start({ type = "3D", origin = camPos, angles = (-camPos):Angle(), fov = 30,
		x = 0, y = 0, w = rtw, h = rth, aspect = w / math.max(h, 1), znear = 1, zfar = dist * 4 })
		drawLit(display)
	cam.End3D()
end

 
function VIEW:PhotoReady()
	local d = self.m_display

	return d ~= nil and d.linked and (d.measureLeft or 0) <= 0
end

function VIEW:OnRemove()
	if self.m_display then self.m_display:Remove() self.m_display = nil end
end

vgui.Register("MRPArmoryWeaponView", VIEW, "Panel")

 
 
 

local CARD = {}

function CARD:Init()
	 
	 
	 
	self.Model = vgui.Create("MRPArmoryWeaponView", self)
	self.Model:SetDeferred(true)
	self.Model.ShouldSpin = function() return self:IsHovered() or self.Button:IsHovered() end

	if MRP.Photo then
		MRP.Photo.Wrap(self.Model, {
			live = function(view) return view:ShouldSpin() end,
			ready = function(view) return view:PhotoReady() end,
			scene = function(view, rtw, rth, w, h) view:PhotoScene(rtw, rth, w, h) end,
			signature = function(view) return view.m_class end,
		})
	end

	self.Button = vgui.Create("MRPButton", self)
	self.Button:SetButtonSize("sm")
end

function CARD:Setup(item, armory)
	self.m_item = item
	self.m_armory = armory

	self.Model:SetWeapon(item.class)

	self:Refresh()

	return self
end

 
function CARD:Refresh()
	local item = self.m_item
	if not item then return end

	local ply = LocalPlayer()
	local loans = A.LoansOf(ply)
	local lent = loans[item.id] ~= nil

	self.m_lent = lent
	self.m_stock = A.StockOf(item.id)

	local b = self.Button

	if item.issue then
		 
		self.m_reason = nil
		b:SetVariant("ghost")
		b:SetLabel(lent and "Remise avec le service" or "À la prise de service")
		b:SetIcon("shield")
		b:SetEnabled(false)
		b.DoClick = function() end
	elseif lent then
		self.m_reason = nil
		b:SetVariant("secondary")
		b:SetLabel("Rendre")
		b:SetIcon("refresh")
		b:SetEnabled(true)
		b.DoClick = function()
			net.Start(A.Net.Return)
				net.WriteEntity(self.m_armory)
				MRP.Net.WriteString(item.id, 32)
			net.SendToServer()
		end
	else
		local ok, why = A.CanLoan(ply, item)

		self.m_reason = not ok and why or nil
		b:SetVariant("primary")
		b:SetLabel("Sortir")
		b:SetIcon("weapon")
		b:SetEnabled(ok)
		b.DoClick = function()
			net.Start(A.Net.Loan)
				net.WriteEntity(self.m_armory)
				MRP.Net.WriteString(item.id, 32)
			net.SendToServer()
		end
	end

	 
	local tags = {}

	if item.issue then tags[#tags + 1] = "Dotation" end
	if item.gear then tags[#tags + 1] = "Équipement" end
	if item.heavy then tags[#tags + 1] = "Lourde" end

	local need = A.RankFor(ply, item)
	if need > 0 then tags[#tags + 1] = A.RankName(ply, need) end
	if #item.jobs > 0 then tags[#tags + 1] = "Métiers restreints" end

	self.m_tags = table.concat(tags, ", ")

	 
	local kit = {}
	local names = {}
	for _, st in ipairs(A.UnlockedFor(ply, item)) do names[st.a] = st.n end
	for _, a in ipairs(A.ChosenKit(ply, item, A.PrefOf and A.PrefOf(ply, item.id) or nil)) do kit[#kit + 1] = names[a] or a end

	self.m_kit = #kit > 0 and ("Montage : " .. table.concat(kit, ", ")) or nil

	local nextRank, nextNames = A.NextKit(ply, item)
	self.m_next = nextRank and ("%s : %s"):format(A.RankName(ply, nextRank), table.concat(nextNames, ", ")) or nil

	local tip = {}
	if self.m_kit then tip[#tip + 1] = self.m_kit end
	if self.m_next then tip[#tip + 1] = "Prochain grade, " .. self.m_next end

	if #tip > 0 and b.MRPTooltip then b:MRPTooltip(table.concat(tip, "\n")) end
end

function CARD:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)
	local bh = self.Button:GetTall()

	self.Button:SetPos(pad, h - pad - bh)
	self.Button:SetWide(w - pad * 2)

	 
	self.m_textY = h - pad - bh - MRP.S(MRP.Space.SM) - MRP.S(100)

	self.Model:SetPos(pad, pad)
	self.Model:SetSize(w - pad * 2, math.max(MRP.S(40), self.m_textY - pad * 2))
end

function CARD:Paint(w, h)
	local item = self.m_item
	local radius = MRP.S(MRP.Radius.MD)

	MRP.Draw.Shadow(0, 0, w, h, radius, MRP.Elevation.Low)
	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Color.Elevated)

	 
	if self.m_lent then
		MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	end

	if not item then return end

	local pad = MRP.S(MRP.Space.SM)
	local y = self.m_textY or h * 0.6

	draw.SimpleText(MRP.Truncate(item.name, MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong, pad, y, MRP.Color.Text)

	 
	 
	local stockText = self.m_lent and (item.gear and "Prêté à vous" or "Prêtée à vous")
		or (item.stock >= A.Limits.stock and (self.m_stock or 0) > 0 and "Disponible")
		or ("%d / %d en stock"):format(self.m_stock or 0, item.stock)
	local stockCol = self.m_lent and MRP.Color.Info or (self.m_stock or 0) > 0 and MRP.Color.TextSoft or MRP.Color.Danger

	draw.SimpleText(stockText, MRP.Font.Small, pad, y + MRP.S(22), stockCol)

	local line = self.m_reason or self.m_tags

	if line and line ~= "" then
		draw.SimpleText(MRP.Truncate(line, MRP.Font.Caption, w - pad * 2), MRP.Font.Caption, pad, y + MRP.S(42),
			self.m_reason and MRP.Color.Warning or MRP.Color.TextMuted)
	end

	 
	if self.m_kit then
		draw.SimpleText(MRP.Truncate(self.m_kit, MRP.Font.Caption, w - pad * 2), MRP.Font.Caption, pad, y + MRP.S(60), MRP.Color.TextSoft)
	end

	if self.m_next then
		draw.SimpleText(MRP.Truncate("Ensuite, " .. self.m_next, MRP.Font.Caption, w - pad * 2), MRP.Font.Caption, pad, y + MRP.S(78), MRP.Color.TextMuted)
	end
end

vgui.Register("MRPArmoryCard", CARD, "Panel")

 
 
 

local function subtitle(convoy)
	local ply = LocalPlayer()
	local n = A.WeaponLoanCount(ply)
	local parts = { ("%d / %d armes prêtées"):format(n, A.MaxLoans()) }

	if A.AlertActive() and not convoy then
		local left = math.max(0, math.ceil(A.State().alertUntil - CurTime()))
		parts[#parts + 1] = ("code rouge, encore %s"):format(MRP.FormatDuration(left))
	end

	return table.concat(parts, ", ")
end







local AMMO_NET = A.Net.Ammo or "mrp_armory.Ammo"

local function buildAmmo(parent, armory)
	local list = vgui.Create("MRPScrollPanel", parent)
	list:Dock(FILL)

	local sig

	local function rebuild()
		if not IsValid(list) then return end

		local ply = LocalPlayer()
		local rows = A.RefillableWeapons and A.RefillableWeapons(ply) or {}
		local parts = {}

		for _, r in ipairs(rows) do parts[#parts + 1] = r.class .. ":" .. r.have .. "/" .. r.max end

		local now = table.concat(parts, ",") .. tostring(A.AmmoRefill and A.AmmoRefill())
		if now == sig then return end
		sig = now

		list:GetCanvas():Clear()

		if A.AmmoRefill and not A.AmmoRefill() then
			local e = list:Add("MRPEmptyState")
			e:Dock(TOP)
			e:SetIcon("ammo")
			e:SetTitle("Reprise de munitions fermée")
			e:SetDescription("Le staff la règle dans mrp_config, onglet Armurerie.")
			return
		end

		if #rows == 0 then
			local e = list:Add("MRPEmptyState")
			e:Dock(TOP)
			e:SetIcon("ammo")
			e:SetTitle("Aucune arme à recharger")
			e:SetDescription("Les armes de service que vous portez (prêts, armes du métier, taser) apparaissent ici.")
			return
		end

		for _, r in ipairs(rows) do
			local row = list:Add("MRPPanel")
			row:Dock(TOP)
			row:SetTall(MRP.S(56))
			row:DockMargin(0, 0, 0, MRP.S(6))

			local full = r.have >= r.max

			local btn = row:Add("MRPButton")
			btn:Dock(RIGHT)
			btn:DockMargin(0, MRP.S(8), MRP.S(8), MRP.S(8))
			btn:SetVariant(full and "ghost" or "secondary")
			btn:SetIcon("ammo")
			btn:SetLabel(full and "Plein" or "Reprendre des munitions")
			btn:SizeToLabel()
			btn:SetEnabled(not full)
			btn.DoClick = function()
				net.Start(AMMO_NET)
					net.WriteEntity(armory)
					MRP.Net.WriteString(r.class, 64)
				net.SendToServer()
			end

			row.Paint = function(_, w, h)
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Elevated)
				MRP.Draw.Text(MRP.Truncate(tostring(r.name), MRP.Font.BodyStrong, w * 0.5), MRP.Font.BodyStrong,
					MRP.S(14), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				MRP.Draw.Text(("%d / %d"):format(r.have, r.max), MRP.Font.Body, w * 0.5 + MRP.S(14), h / 2,
					full and MRP.Color.Success or MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	local nextCheck = 0

	list.Think = function()
		if RealTime() < nextCheck then return end
		nextCheck = RealTime() + 0.5

		rebuild()
	end

	return function() sig = nil rebuild() end
end

function A.OpenArmory(armory)
	if not IsValid(armory) then return end
	if IsValid(A.Window) then A.Window:Remove() end

	 
	 
	local dedie = A.Profiles[A.ProfileOf(armory)]
	local convoy = dedie ~= nil
	local kindLabel = dedie and dedie.fenetre or "Armurerie de la police"

	local f = vgui.Create("MRPFrame")
	f:SetTitle(armory:GetLabel())
	f:SetSubtitle(kindLabel)
	f:SetResponsiveSize(0.6, 0.78, 820, 560, 1280, 920)
	f:Open()

	A.Window = f

	 
	 
	 
	f:SetSubtitle(kindLabel .. ", " .. subtitle(convoy))

	 
	local bar = vgui.Create("MRPRow", f.Body)
	bar:Dock(TOP)
	bar:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	bar:SetGap(MRP.Space.SM)

	local supply = bar:Add("MRPButton")
	supply:SetVariant("secondary")
	supply:SetLabel("Ravitaillement")
	supply:SetIcon("ammo")
	supply:SizeToLabel()
	supply:MRPTooltip("Munitions des armes prêtées remises à leur dotation, gilet complété")
	supply.DoClick = function()
		net.Start(A.Net.Supply)
			net.WriteEntity(armory)
		net.SendToServer()
	end

	 
	 
	local tenues = (not dedie or dedie.service) and MRP_Tenues and MRP_Tenues.Equipable and MRP_Tenues.Equipable(LocalPlayer())

	 
	local civil = tenues and MRP_Tenues.EnCivil and MRP_Tenues.EnCivil(LocalPlayer())

	if tenues and not civil then
		local tenue = bar:Add("MRPButton")
		tenue:SetVariant("secondary")
		tenue:SetLabel("Ma tenue")
		tenue:SetIcon("shield")
		tenue:SizeToLabel()
		tenue:MRPTooltip("Changer sa tenue d'opération, dans la limite de son grade")
		tenue.DoClick = function()
			f:Close()
			MRP_Tenues.OuvrirEquipement()
		end
	end

	 
	if not convoy and MRP_Agent and MRP_Agent.EstInstructeur and MRP_Agent.EstInstructeur(LocalPlayer()) then
		local form = bar:Add("MRPButton")
		form:SetVariant("secondary")
		form:SetLabel("Formations")
		form:SetIcon("edit")
		form:SizeToLabel()
		form:MRPTooltip("Former les agents aux armes qui le demandent")
		form.DoClick = function()
			f:Close()
			MRP_Agent.DemanderFormations()
		end
	end

	local giveBack = bar:Add("MRPButton")
	giveBack:SetVariant("ghost")
	giveBack:SetLabel("Tout rendre")
	giveBack:SetIcon("refresh")
	giveBack:SizeToLabel()
	giveBack.DoClick = function()
		net.Start(A.Net.Return)
			net.WriteEntity(armory)
			MRP.Net.WriteString("", 32)
		net.SendToServer()
	end

	if tenues and MRP_Tenues.QuitterOperation then
		local fin = bar:Add("MRPButton")
		fin:SetVariant("ghost")
		fin:SetLabel("Fin de service")
		fin:SetIcon("arrowleft")
		fin:SizeToLabel()
		fin:MRPTooltip("Rendre toutes les armes et reprendre la tenue de service")
		fin.DoClick = function()
			MRP_Tenues.QuitterOperation(function() if IsValid(f) then f:Close() end end)
		end
	end

	local alert

	if not convoy and A.CanDeclareAlert(LocalPlayer()) then
		alert = bar:Add("MRPButton")
		alert:SetVariant("danger")
		alert:SetIcon("warning")
		alert:SetLabel(A.AlertActive() and "Lever le code rouge" or "Code rouge")
		alert:SizeToLabel()
		alert.DoClick = function()
			local active = A.AlertActive()

			MRP.Confirm(active and "Lever le code rouge ?" or "Déclarer le code rouge ?",
				active and "Les armes lourdes ne sortiront plus."
					or ("Les armes lourdes seront disponibles pour toute la police pendant %s."):format(MRP.FormatDuration(A.AlertDuration())),
				function()
					net.Start(A.Net.Alert)
					net.SendToServer()
				end, { variant = "danger", confirmLabel = active and "Lever" or "Déclarer" })
		end
	end

	





	bar.PerformLayout = function(self, w)
		local gap = MRP.S(MRP.Space.SM)
		local x, y, line = 0, 0, 0

		for _, child in ipairs(self:GetChildren()) do
			if child:IsVisible() then
				local cw, ch = child:GetSize()

				if x > 0 and x + cw > w then
					x, y, line = 0, y + line + gap, 0
				end

				child:SetPos(x, y)

				x = x + cw + gap
				line = math.max(line, ch)
			end
		end

		local tall = y + line

		if tall > 0 and self:GetTall() ~= tall then
			self:SetTall(tall)
			self:InvalidateParent()
		end
	end

	 
	 
	 
	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	tabs:AddTab("armes", "Armes", "weapon")
	tabs:AddTab("pieces", "Accessoires", "tool")

	 
	local ammoPage, refreshAmmo

	if A.RefillableWeapons then
		tabs:AddTab("munitions", "Munitions", "ammo")

		ammoPage = vgui.Create("Panel", f.Body)
		ammoPage:Dock(FILL)

		refreshAmmo = buildAmmo(ammoPage, armory)
	end

	local piecesPage = vgui.Create("Panel", f.Body)
	piecesPage:Dock(FILL)

	local refreshPieces = A.BuildPieces and A.BuildPieces(piecesPage, armory)

	 
	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	tabs.OnTabChanged = function(_, id)
		scroll:SetVisible(id ~= "pieces" and id ~= "munitions")
		piecesPage:SetVisible(id == "pieces")
		if IsValid(ammoPage) then ammoPage:SetVisible(id == "munitions") end
		if id == "pieces" and refreshPieces then refreshPieces() end
		if id == "munitions" and refreshAmmo then refreshAmmo() end
		f.Body:InvalidateLayout()
	end

	tabs:SetMemory("mrp_armory.window")
	tabs:OnTabChanged(tabs:GetActiveTab())

	local cards = {}

	local function rebuild()
		scroll:GetCanvas():Clear()
		cards = {}

		local items = {}

		for _, item in ipairs(A.Catalog()) do
			if A.InProfile(item, A.ProfileOf(armory)) then items[#items + 1] = item end
		end

		if #items == 0 then
			local e = scroll:Add("MRPEmptyState")
			e:Dock(TOP)
			e:SetIcon("shield")
			e:SetTitle("Armurerie vide")
			e:SetDescription("Aucune arme au catalogue. Le staff l'édite dans mrp_config, onglet Armurerie.")
			return
		end

		local grid = scroll:Add("MRPGrid")
		grid:Dock(TOP)
		grid:SetMinColumn(210)
		grid:SetGap(MRP.Space.SM)
		grid:SetRowHeight(300)

		for _, item in ipairs(items) do
			cards[#cards + 1] = grid:Add("MRPArmoryCard"):Setup(item, armory)
		end
	end

	local function refresh()
		if not IsValid(f) then return end

		for _, card in ipairs(cards) do
			if IsValid(card) then card:Refresh() end
		end

		f:SetSubtitle(kindLabel .. ", " .. subtitle(convoy))

		if IsValid(alert) then
			alert:SetLabel(A.AlertActive() and "Lever le code rouge" or "Code rouge")
			alert:SizeToLabel()
			bar:InvalidateLayout()
		end
	end

	rebuild()

	MRP.Sync.OnChange(A.SyncCatalog, "mrp_armory.window", function()
		if not IsValid(f) then return end
		rebuild()
		if refreshPieces then refreshPieces() end
	end)
	MRP.Sync.OnChange(A.SyncState, "mrp_armory.window", refresh)
	hook.Add("MRP_Armory.PrefsChanged", scroll, function() refresh() end)

	 
	 
	local lastSig, nextCheck = "", 0

	 
	 
	local baseThink = f.Think

	f.Think = function(self)
		baseThink(self)

		if self.m_closing then return end

		if not IsValid(armory) or armory:GetState() ~= armory.STATE_CLOSED
			or LocalPlayer():GetPos():DistToSqr(armory:GetPos()) > (A.UseRange + 60) ^ 2
			or not A.CanUseArmory(LocalPlayer(), armory) then
			self:Close()
			return
		end

		if RealTime() < nextCheck then return end
		nextCheck = RealTime() + 0.3

		local ids = {}
		for id in pairs(A.LoansOf(LocalPlayer())) do ids[#ids + 1] = id end
		table.sort(ids)

		 
		 
		local sig = table.concat(ids, ",") .. (A.OnDuty(LocalPlayer()) and "|service" or "")
			.. "|" .. tostring(A.RankOf(LocalPlayer()))

		if sig ~= lastSig or A.AlertActive() then
			lastSig = sig
			refresh()
		end
	end

	f.OnClose = function()
		MRP.Sync.StopListening(A.SyncCatalog, "mrp_armory.window")
		MRP.Sync.StopListening(A.SyncState, "mrp_armory.window")
	end
end

 
 
net.Receive(A.Net.Open, function()
	local armory = net.ReadEntity()
	local needsService = net.ReadBool()

	if needsService and MRP_Tenues and MRP_Tenues.OuvrirEquipement then
		if IsValid(A.Window) then A.Window:Remove() end

		MRP_Tenues.OuvrirEquipement()
		return
	end

	A.OpenArmory(armory)
end)

