-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_frame.lua



















local CFG = MRP_F4.Config

 
 
local lastTab

local MORE = "__more"

 
local M = {
	Header  = 92,
	TabH    = 48,
	Control = 48,      
	Gap     = MRP.Space.MD,
	Avatar  = 36,
}

local PANEL = {}

function PANEL:Init()
	 
	 
	MRP_F4.Frame = self

	 
	 
	self.MRPGuide = "f4"

	 
	self:SetTitle("")
	self:SetShowLogo(false)
	self.Header:SetTall(self:HeaderHeight())
	self:SetBodyPadding(MRP.Space.LG)

	self.m_pages = {}
	self.m_job = LocalPlayer():Team()
	self.m_key = MRP_F4.OpenKey()

	self:BuildTabs()
	self:BuildControls()
end

function PANEL:HeaderHeight()
	return MRP.S(M.Header)
end

 
 
 

function PANEL:BuildControls()
	local ply = LocalPlayer()

	 
	self.Wallet = vgui.Create("Panel", self.Header)
	self.Wallet:SetMouseInputEnabled(false)
	self.Wallet:SetTall(MRP.S(M.Control))

	self.Avatar = vgui.Create("MRPAvatar", self.Wallet)
	self.Avatar:SetPlayer(ply, 64)
	self.Avatar:SetSize(MRP.S(M.Avatar), MRP.S(M.Avatar))

	self.Wallet.Paint = function(panel, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.ControlBg)

		MRP.Draw.Text(MRP_F4.Money(MRP_F4.Wallet()), MRP.Font.BodyStrong,
			panel.m_textX or 0, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	self.Wallet.Measure = function(panel)
		local pad = MRP.S(MRP.Space.XS)
		local s = self.Avatar:GetWide()

		panel.m_textX = pad + s + MRP.S(MRP.Space.SM)

		return panel.m_textX + MRP.TextWidth(MRP_F4.Money(MRP_F4.Wallet()), MRP.Font.BodyStrong)
			+ MRP.S(MRP.Space.MD)
	end

	 
	 
	self.Links = {}

	local links = {}

	for _, n in ipairs(MRP_Pause and MRP_Pause.Networks and MRP_Pause.Networks() or {}) do
		links[#links + 1] = { label = n.label, icon = n.icon, url = n.url }
	end

	local rules = string.Trim(tostring(MRP_F4.Opt("reglement_url", "") or ""))
	if string.match(rules, "^https://") then links[#links + 1] = { label = "Règlement", icon = "shield", url = rules } end

	for _, link in ipairs(links) do
		local url = (link.url or ""):Trim()

		if url ~= "" then
			local btn = vgui.Create("MRPIconButton", self.Header)

			btn:SetIcon(link.icon or "external")
			btn:SetButtonSize(M.Control)
			btn:SetFilled(true)
			btn:SetRadius(MRP.Radius.MD)
			btn:MRPTooltip(link.label)
			btn.DoClick = function()
				gui.OpenURL(url)
				self:Close()
			end

			self.Links[#self.Links + 1] = btn
		end
	end

	 
	self.CloseButton:SetFilled(true)
	self.CloseButton:SetRadius(MRP.Radius.MD)
end

function PANEL:BuildTabs()
	local ply = LocalPlayer()

	self.m_tabDefs = {}
	self.m_tabOrder = MRP_F4.SortedTabs(ply)

	for _, def in ipairs(self.m_tabOrder) do
		self.m_tabDefs[def.id] = def
	end

	self.Tabs = vgui.Create("MRPTabs", self.Header)
	self.Tabs:SetTall(MRP.S(M.TabH))
	self.Tabs.MRPGuide = "f4.tabs"
	self.Tabs.MRPGuideTabs = "f4.tab"      
	self.Tabs.OnTabChanged = function(_, id) self:OnTabPicked(id) end
	 
	self.Tabs.OnActiveClicked = function(_, id) if id == MORE then self:OnTabPicked(id) end end

	self.m_overflow = {}
	self.m_tabsFor = nil
end

 
 
 
function PANEL:FillTabs(room)
	if self.m_tabsFor == room then return end
	self.m_tabsFor = room

	local pad = MRP.S(MRP.Space.LG) * 2
	local more = MRP.TextWidth("Plus", MRP.Font.BodyStrong) + pad + MRP.S(22) + MRP.S(MRP.Space.SM)
	local used = 0

	self.Tabs:Clear()
	self.m_overflow = {}

	local all = self.m_tabOrder

	for i, def in ipairs(all) do
		local w = MRP.TextWidth(def.label, MRP.Font.BodyStrong) + pad
		local rest = i < #all and more or 0

		if #self.m_overflow == 0 and used + w + rest <= room then
			self.Tabs:AddTab(def.id, def.label)
			used = used + w
		else
			self.m_overflow[#self.m_overflow + 1] = def
		end
	end

	if #self.m_overflow > 0 then
		self.Tabs:AddTab(MORE, "Plus", "chevrondown")
	end

	local start = self.m_current
		or (lastTab and self.m_tabDefs[lastTab] and lastTab)
		or (all[1] and all[1].id)

	if start then self:ShowTab(start) end
end

 
function PANEL:OnTabPicked(id)
	if id ~= MORE then
		self:ShowTab(id)
		return
	end

	 
	 
	local items = {}

	for _, def in ipairs(self.m_overflow) do
		items[#items + 1] = {
			label = def.label, icon = def.icon,
			onClick = function() if IsValid(self) then self:ShowTab(def.id) end end,
		}
	end

	local x, y = self.Tabs:LocalToScreen(self.Tabs:GetWide(), self.Tabs:GetTall())

	MRP.Menu(items, x - MRP.S(200), y + MRP.S(MRP.Space.XS))
	self:SyncTabs()
end

 
function PANEL:SyncTabs()
	local id = self.m_current
	if not id then return end

	local inBar = false

	for _, tab in ipairs(self.Tabs:VisibleTabs()) do
		if tab.id == id then inBar = true break end
	end

	self.Tabs:SetActiveTab(inBar and id or MORE, true)
end

function PANEL:PerformLayout(w, h)
	 
	self.BaseClass.PerformLayout(self, w, h)

	local hh = self:HeaderHeight()
	local pad = MRP.S(MRP.Space.XL)
	local gap = MRP.S(M.Gap)
	local ctl = MRP.S(M.Control)

	local right = self.CloseButton:GetPos() - gap

	 
	for i = #self.Links, 1, -1 do
		local btn = self.Links[i]

		btn:SetPos(right - btn:GetWide(), (hh - btn:GetTall()) / 2)
		right = right - btn:GetWide() - MRP.S(MRP.Space.XS)
	end

	local ww = self.Wallet:Measure()

	self.Wallet:SetSize(ww, ctl)
	self.Wallet:SetPos(right - ww, (hh - ctl) / 2)
	self.Avatar:SetPos(MRP.S(MRP.Space.XS), (ctl - self.Avatar:GetTall()) / 2)
	right = right - ww - gap * 1.5

	 
	local left = pad + MRP.Logo.WordWidth(self:LogoHeight()) + MRP.S(MRP.Space.LG)

	self.Tabs:SetPos(left, (hh - self.Tabs:GetTall()) / 2)
	self.Tabs:SetWide(math.max(0, right - left))
	self:FillTabs(math.max(0, right - left - MRP.S(8)))

	 
	local n = #self.Tabs:VisibleTabs()

	if n > 0 then
		local tx, _, tw = self.Tabs:TabGeometry(n)
		self.Tabs:SetWide(tx + tw)
	end
end

 
function PANEL:LogoHeight()
	return math.min(MRP.S(MRP.LogoSize.Menu), self:HeaderHeight() - MRP.S(MRP.Space.LG))
end

function PANEL:PaintHeader(x, y, w, h)
	local lh = self:LogoHeight()

	MRP.Logo.DrawWord(x + MRP.S(MRP.Space.XL), y + (h - lh) / 2, lh)

	MRP.Draw.Box(x, y + h - MRP.S(1), w, MRP.S(1), MRP.Color.Border)
end

 
 
 

function PANEL:ShowTab(id)
	local def = self.m_tabDefs[id]
	if not def then return end

	lastTab = id
	self.m_current = id
	self:SyncTabs()

	for pageID, page in pairs(self.m_pages) do
		page:SetVisible(pageID == id)
	end

	if self.m_pages[id] then return end

	local page = vgui.Create(def.class, self.Body)

	 
	 
	if not IsValid(page) then
		ErrorNoHalt(("[mrp_f4] onglet '%s' : classe '%s' introuvable\n")
			:format(id, tostring(def.class)))
		return
	end

	page:Dock(FILL)
	page:MRPFadeIn()
	page.MRPGuide = "f4.page:" .. id

	self.m_pages[id] = page
end

 
 
 












function PANEL:PollCloseKey()
	if not self.m_key then return end

	local down = input.IsKeyDown(self.m_key)

	if self.m_keyDown == nil then
		self.m_keyDown = down
		return
	end

	if down == self.m_keyDown then return end

	self.m_keyDown = down

	if down then self:Close() end
end







function PANEL:Open()
	self.BaseClass.Open(self)
	self:SetKeyboardInputEnabled(false)

	return self
end

local function ownField(panel)
	local f = MRP_F4.Frame

	return IsValid(f) and not f.m_closing and IsValid(panel) and panel:HasParent(f) and f or nil
end

hook.Add("OnTextEntryGetFocus", "MRP_F4.Walk", function(panel)
	local f = ownField(panel)
	if f then f:SetKeyboardInputEnabled(true) end
end)

hook.Add("OnTextEntryLoseFocus", "MRP_F4.Walk", function(panel)
	local f = ownField(panel)
	if f then f:SetKeyboardInputEnabled(false) end
end)

 
hook.Add("OnPauseMenuShow", "MRP_F4.Escape", function()
	local f = MRP_F4.Frame

	if IsValid(f) and not f.m_closing then
		f:Close()
		return false
	end
end)

function PANEL:Think()
	 
	 
	self.BaseClass.Think(self)

	self:PollCloseKey()

	 
	 
	 
	if MRP_F4.Opt("fermer_au_changement", true) and self.m_job ~= LocalPlayer():Team() then
		self.m_job = LocalPlayer():Team()
		self:Close()
	end
end

function PANEL:OnRemove()
	if MRP_F4.Frame == self then MRP_F4.Frame = nil end

	 
	 
	self.BaseClass.OnRemove(self)
end

vgui.Register("MRPF4Frame", PANEL, "MRPFrame")

