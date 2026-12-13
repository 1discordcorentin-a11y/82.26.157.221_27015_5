-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_panel.lua

















local PANEL = {}

local TABS = {
	{ id = "home",     label = "Accueil",     icon = "home" },
	{ id = "members",  label = "Membres",     icon = "users" },
	{ id = "vault",    label = "Coffre",      icon = "bank" },
	{ id = "zones",    label = "Territoires", icon = "pin" },
	{ id = "ranking",  label = "Classement",  icon = "star" },
	{ id = "diplo",    label = "Diplomatie",  icon = "message" },
	{ id = "recruit",  label = "Recrutement", icon = "bell" },
	{ id = "ranks",    label = "Rangs",       icon = "shield" },
	{ id = "log",      label = "Journal",     icon = "clock" },
	{ id = "identity", label = "Identité",    icon = "edit" },
}

 
 
 
if MRP_Gang.Pages and MRP_Gang.Pages.outfit then
	table.insert(TABS, 4, { id = "outfit", label = "Couleurs", icon = "palette" })
end

function PANEL:Init()
	self.m_tab = "home"

	self.Nav = vgui.Create("MRPTabs", self)
	self.Nav:Dock(TOP)
	self.Nav.OnTabChanged = function(_, id)
		self.m_tab = id
		self:Rebuild()
	end

	self.Content = vgui.Create("Panel", self)
	self.Content:Dock(FILL)
	self.Content:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	MRP_Gang.OnChange(self, function()
		if not IsValid(self) then return MRP_Gang.StopListening(self) end

		self:Rebuild()
	end)

	self:Rebuild()
end

function PANEL:OnRemove()
	MRP_Gang.StopListening(self)
end

 
 
 
 
local function editing(panel)
	return IsValid(panel) and panel:HasHierarchicalFocus()
end

function PANEL:Rebuild()
	if not IsValid(self.Content) then return end
	if self.m_holdEdit and editing(self.Content) then return end

	self.Content:Clear()

	local state = MRP_Gang.Mine()

	 
	 
	self.Nav:SetVisible(state ~= nil)
	self.Nav:SetTall(state and MRP.S(56) or 0)

	if not state then
		self.m_holdEdit = false

		return MRP_Gang.Pages.none(self.Content)
	end

	if #self.Nav.m_tabs == 0 then
		for _, tab in ipairs(TABS) do
			self.Nav:AddTab(tab.id, tab.label, tab.icon)
		end

		self.Nav:SetActiveTab(self.m_tab, true)
	end

	local page = MRP_Gang.Pages[self.m_tab] or MRP_Gang.Pages.home

	 
	self.m_holdEdit = self.m_tab == "identity" or self.m_tab == "ranks"

	page(self.Content, state)
end

vgui.Register("MRPGangPanel", PANEL, "Panel")

 
 
 

local frame

function MRP_Gang.Open(tab)
	if IsValid(frame) then
		frame:Close()
		frame = nil

		return
	end

	MRP_Gang.Send("refresh", {})

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Organisation")
	frame:SetSubtitle("Qui vous êtes, et avec qui")
	frame:SetResponsiveSize(0.58, 0.70, 720, 520, 1180, 860)
	frame:Open()

	local panel = vgui.Create("MRPGangPanel", frame.Body)
	panel:Dock(FILL)

	if tab then
		panel.m_tab = tab
		panel:Rebuild()
	end
end

concommand.Add("mrp_gang", function() MRP_Gang.Open() end)

 
 
 

hook.Add("InitPostEntity", "mrp_gang.F4", function()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id = "gang",
		label = "Organisation",
		icon = "shield",
		class = "MRPGangPanel",
		order = 5,
	})
end)

