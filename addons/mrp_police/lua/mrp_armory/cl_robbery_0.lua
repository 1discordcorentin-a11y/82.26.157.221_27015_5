-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/cl_robbery.lua












local A = MRP_Armory

local ROW = {}

function ROW:Init()
	self.m_count = 0

	self.Minus = vgui.Create("MRPIconButton", self)
	self.Minus:SetIcon("minus")
	self.Minus:SetButtonSize(38)
	self.Minus.DoClick = function() self:Step(-1) end

	self.Plus = vgui.Create("MRPIconButton", self)
	self.Plus:SetIcon("plus")
	self.Plus:SetButtonSize(38)
	self.Plus.DoClick = function() self:Step(1) end

	self:SetTall(MRP.S(60))
end

function ROW:Setup(item, onChange)
	self.m_item = item
	self.m_onChange = onChange
	return self
end

function ROW:Step(delta)
	local item = self.m_item
	local want = math.Clamp(self.m_count + delta, 0, A.StockOf(item.id))

	if delta > 0 and not self:GetParentWindow().CanAdd(item.weight) then
		MRP.Play("Warning")
		return
	end

	if want ~= self.m_count then
		self.m_count = want
		MRP.Play("Click")
		if self.m_onChange then self.m_onChange() end
	end
end

function ROW:GetParentWindow() return self.m_window end

function ROW:PerformLayout(w, h)
	local s = self.Plus:GetWide()
	local pad = MRP.S(MRP.Space.SM)

	self.Plus:SetPos(w - pad - s, (h - s) / 2)
	self.Minus:SetPos(w - pad - s * 2 - MRP.S(56), (h - s) / 2)
end

function ROW:Paint(w, h)
	local item = self.m_item
	if not item then return end

	local radius = MRP.S(MRP.Radius.MD)
	local pad = MRP.S(MRP.Space.SM)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, radius, self.m_count > 0 and MRP.Color.SurfaceHover or MRP.Color.Surface)

	if self.m_count > 0 then
		MRP.Draw.Outline(0, 0, w, h, radius, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	end

	draw.SimpleText(item.name, MRP.Font.BodyStrong, pad, h / 2 - MRP.S(9), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(("%d en stock, place %d dans le sac"):format(A.StockOf(item.id), item.weight), MRP.Font.Caption,
		pad, h / 2 + MRP.S(11), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local s = self.Plus:GetWide()
	local cx = w - pad - s - MRP.S(28)

	draw.SimpleText(tostring(self.m_count), MRP.Font.Title, cx, h / 2, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPArmoryTakeRow", ROW, "Panel")

function A.OpenRobbery(armory)
	if not IsValid(armory) then return end
	if IsValid(A.RobWindow) then A.RobWindow:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Réserve de l'armurerie")
	f:SetSubtitle(armory:GetLabel())
	f:SetResponsiveSize(0.4, 0.66, 520, 480, 760, 860)
	f:Open()

	A.RobWindow = f

	 
	 
	local H = MRP_Heist
	local bag = H and LocalPlayer():GetWeapon(H.BagClass)
	local already = IsValid(bag) and bag:GetNW2Int("MRPHeistWeight", 0) or 0
	local capacity = math.max(0, (H and H.BagCapacity and H.BagCapacity() or 8) - already)
	local rows = {}

	local function used()
		local n = 0
		for _, row in ipairs(rows) do n = n + row.m_count * row.m_item.weight end
		return n
	end

	f.CanAdd = function(weight) return used() + weight <= capacity end

	 
	local footer = vgui.Create("Panel", f.Body)
	footer:Dock(BOTTOM)
	footer:SetTall(MRP.S(120))
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local gauge = vgui.Create("MRPProgress", footer)
	gauge:Dock(TOP)
	gauge:SetTall(MRP.S(34))

	local take = vgui.Create("MRPButton", footer)
	take:Dock(BOTTOM)
	take:SetLabel("Mettre dans le sac")
	take:SetIcon("bag")
	take:SetEnabled(false)

	local function update()
		local u = used()

		gauge:SetFraction(capacity > 0 and u / capacity or 1)
		gauge:SetLabel(("Place dans le sac : %d / %d"):format(u, capacity))
		take:SetEnabled(u > 0)
	end

	 
	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.S(MRP.Space.XS))

	for _, item in ipairs(A.Catalog()) do
		if A.StockOf(item.id) > 0 and not item.gear then
			local row = list:Add("MRPArmoryTakeRow")
			row:Dock(TOP)
			row.m_window = f
			row:Setup(item, update)
			rows[#rows + 1] = row
		end
	end

	if #rows == 0 then
		local e = list:Add("MRPEmptyState")
		e:Dock(TOP)
		e:SetIcon("bag")
		e:SetTitle("Réserve vide")
		e:SetDescription("Toutes les armes sont sorties : il n'y a rien à prendre.")
	end

	take.DoClick = function()
		local picks = {}

		for _, row in ipairs(rows) do
			if row.m_count > 0 then picks[#picks + 1] = { row.m_item.id, row.m_count } end
		end

		if #picks == 0 then return end

		net.Start(A.Net.Take)
			net.WriteEntity(armory)
			net.WriteUInt(#picks, 6)
			for _, p in ipairs(picks) do
				MRP.Net.WriteString(p[1], 32)
				net.WriteUInt(math.min(p[2], 15), 4)
			end
		net.SendToServer()

		f:Close()
	end

	update()

	 
	 
	 
	local baseThink = f.Think

	f.Think = function(self)
		baseThink(self)

		if self.m_closing then return end

		if not IsValid(armory) or armory:GetState() ~= armory.STATE_FORCED
			or LocalPlayer():GetPos():DistToSqr(armory:GetPos()) > (A.UseRange + 60) ^ 2 then
			self:Close()
			return
		end

		local left = math.max(0, math.ceil(armory:GetStateUntil() - CurTime()))

		if left ~= self.m_left then
			self.m_left = left
			self:SetSubtitle(("%s, la réserve se referme dans %s"):format(armory:GetLabel(), MRP.FormatDuration(left)))
		end
	end
end

net.Receive(A.Net.Rob, function()
	A.OpenRobbery(net.ReadEntity())
end)

