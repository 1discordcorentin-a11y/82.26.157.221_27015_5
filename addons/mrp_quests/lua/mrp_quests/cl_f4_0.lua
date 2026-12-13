-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_f4.lua


















MRP_Quests = MRP_Quests or {}

local PANEL = {}

function PANEL:Init()
	 
	 
	MRP_Quests.Ask()

	local head = vgui.Create("MRPColumn", self)
	head:Dock(TOP)
	head:SetGap(0)

	MRP_Quests.UI.Header(head)

	self.Tabs = vgui.Create("MRPTabs", self)
	self.Tabs:Dock(TOP)

	self.m_tabs = {}

	for _, kind in ipairs(MRP_Quests.KindOrder) do
		local info = MRP_Quests.Kinds[kind]

		self.m_tabs[kind] = self.Tabs:AddTab(kind, info.plural, info.icon)
	end

	self.Content = vgui.Create("MRPScrollPanel", self)
	self.Content:Dock(FILL)
	self.Content:SetItemSpacing(MRP.Space.XS)

	self.Tabs.OnTabChanged = function() self:Rebuild() end

	 
	 
	 
	 
	self.Tabs.Think = function()
		for kind, tab in pairs(self.m_tabs) do
			local done, total = MRP_Quests.Tally(kind)

			tab.label = total > 0
				and ("%s  %d/%d"):format(MRP_Quests.Kinds[kind].plural, done, total)
				or MRP_Quests.Kinds[kind].plural
		end
	end

	 
	 
	hook.Add("MRP_Quests.StateChanged", self, function()
		if IsValid(self) then self:Rebuild() end
	end)

	hook.Add("MRP_Quests.CatalogChanged", self, function()
		if IsValid(self) then self:Rebuild() end
	end)

	self:Rebuild()
end

function PANEL:Rebuild()
	if not IsValid(self.Content) then return end

	MRP_Quests.UI.Page(self.Content, self.Tabs:GetActiveTab())
end

vgui.Register("MRPQuestsTab", PANEL, "EditablePanel")

hook.Add("Initialize", "mrp_quests.f4", function()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id    = "quests",
		label = "Quêtes",
		icon  = "star",
		class = "MRPQuestsTab",
		order = 4,
	})
end)

 
if MRP_F4 and MRP_F4.AddTab then
	MRP_F4.AddTab({
		id    = "quests",
		label = "Quêtes",
		icon  = "star",
		class = "MRPQuestsTab",
		order = 4,
	})
end

