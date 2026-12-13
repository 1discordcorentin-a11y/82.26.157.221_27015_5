-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_tab_jobs.lua




















local CFG = MRP_F4.Config
local L = MRP_F4.L

local ALL, FAVS = "__all", "__favs"

 
 
MRP_F4.JobsMemory = MRP_F4.JobsMemory or { search = "", scroll = 0 }

local memory = MRP_F4.JobsMemory

 
local M = {
	Head     = 58,      
	Search   = 320,
	Detail   = 0.34,    
	DetailMin = 380,
	DetailMax = 520,
}

 
local function slots(job, reason)
	if reason then return reason, MRP.Color.Danger end

	local max = job.max or 0
	local count = job.team and #team.GetPlayers(job.team) or 0

	if max <= 0 then return L.Unlimited, MRP.Color.TextSoft end

	return ("%d/%d"):format(count, max), count >= max and MRP.Color.Danger or MRP.Color.TextSoft
end

 
 
 
 
 
 
 
 
 

local CVAR = CreateClientConVar("mrp_f4_hint_citizen", "1", true, false,
	"Affiche le bandeau « activites illegales en Citoyen » du menu F4")

 
local HM = {
	Pad   = 16,
	Icon  = 26,
	Check = 210,    
	Delay = 0.45,   
}

function MRP_F4.HintVisible()
	return CVAR:GetBool()
end

 
local function message()
	local default = GAMEMODE and GAMEMODE.DefaultTeam
	local job = default and RPExtraTeams and RPExtraTeams[default]

	return MRP_F4.T("CitizenHint", { job = job and job.name or "Citoyen" })
end

local HINT = {}

function HINT:Init()
	self.m_lines = {}

	self.Check = self:Add("MRPCheckBox")
	self.Check:SetLabel(L.DontShowAgain)
	self.Check.OnChange = function(_, checked)
		if not checked then return end

		RunConsoleCommand("mrp_f4_hint_citizen", "0")
		self.m_closeAt = RealTime() + HM.Delay
	end
end

 
function HINT:OnDismiss() end

function HINT:Think()
	if self.m_closeAt and RealTime() >= self.m_closeAt then
		self.m_closeAt = nil
		self:SetVisible(false)
		self:OnDismiss()
	end
end

function HINT:PerformLayout(w, h)
	local pad = MRP.S(HM.Pad)
	local checkW = MRP.S(HM.Check)
	local textX = pad + MRP.S(HM.Icon) + MRP.S(MRP.Space.MD)
	local textW = w - textX - checkW - MRP.S(MRP.Space.LG) - pad

	self.m_textX = textX
	self.m_lines = MRP.WrapText(message(), MRP.Font.Body, textW)

	local lineH = MRP.LineHeight("Body", 1.35)
	local tall = math.max(#self.m_lines * lineH, self.Check:GetTall()) + pad * 2

	self.m_lineH = lineH

	if math.abs(tall - h) >= 1 then self:SetTall(tall) end

	self.Check:SetSize(checkW, self.Check:GetTall())
	self.Check:SetPos(w - pad - checkW, (self:GetTall() - self.Check:GetTall()) / 2)
end

function HINT:Paint(w, h)
	local r = MRP.S(MRP.Radius.LG)
	local pad = MRP.S(HM.Pad)
	local icon = MRP.S(HM.Icon)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.PrimarySoft)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.PrimaryEdge)

	MRP.Icon("info", pad, (h - icon) / 2, icon, MRP.Color.Primary)

	local lineH = self.m_lineH or 0
	local y = (h - #self.m_lines * lineH) / 2

	for i, line in ipairs(self.m_lines) do
		MRP.Draw.Text(line, MRP.Font.Body, self.m_textX or 0, y + (i - 0.5) * lineH,
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPF4Hint", HINT, "Panel")

 
 
 

local PANEL = {}

function PANEL:Init()
	self.m_filter = memory.filter or ALL
	self.m_selectedCmd = memory.selected
	self.m_cards = {}

	 
	self.Detail = self:Add("MRPF4JobPreview")
	self.Detail:Dock(RIGHT)
	self.Detail:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	self.Detail.OnFavoriteChanged = function() self:Reload() end
	self.Detail.OnTaken = function() end

	 
	self.Head = self:Add("Panel")
	self.Head:Dock(TOP)
	self.Head:SetTall(MRP.S(M.Head))
	self.Head.Paint = function(_, w, h)
		MRP.Draw.Text(L.ChooseJob, MRP.Font.H1, 0, h / 2, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	self.Search = self.Head:Add("MRPSearch")
	self.Search:SetPlaceholder(L.SearchJob)
	self.Search.OnSearch = function(_, text)
		memory.search = text
		self:Filter(text)
	end
	self.Head.PerformLayout = function(panel, w, h)
		local sw = math.min(MRP.S(M.Search), w * 0.45)

		self.Search:SetSize(sw, MRP.S(48))
		self.Search:SetPos(w - sw, (h - self.Search:GetTall()) / 2)
	end

	 
	self.Chips = self:Add("Panel")
	self.Chips:Dock(TOP)
	self.Chips:SetTall(MRP.S(MRP_F4.ChipHeight))
	self.Chips:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.LG))
	self.Chips.PerformLayout = MRP_F4.LayoutChips

	 
	if MRP_F4.HintVisible() then
		self.Hint = self:Add("MRPF4Hint")
		self.Hint:Dock(TOP)
		self.Hint:DockMargin(0, 0, 0, MRP.S(MRP.Space.LG))
		self.Hint.OnDismiss = function() self:InvalidateLayout() end
	end

	 
	 
	self.List = self:Add("MRPScrollPanel")
	self.List:Dock(FILL)

	 
	 
	 
	local canvas = self.List:GetCanvas()
	canvas:DockPadding(0, 0, MRP.S(14), 0)
	canvas.PaintOver = function(panel)
		local badges = MRP_F4.Badges
		if badges and badges.PaintOver then badges.PaintOver(panel, self.m_cards) end
	end

	self.m_groups = {}
	self.m_cols = 0

	self.Empty = self:Add("MRPEmptyState")
	self.Empty:SetIcon("search")
	self.Empty:SetTitle(L.NoJob)
	self.Empty:SetDescription(L.NoJobDesc)
	self.Empty:SetVisible(false)

	 
	self.Search:SetValue(memory.search or "")
	self:Reload()
	MRP_F4.RestoreScroll(self.List, memory.scroll)
end

function PANEL:Think()
	MRP_F4.StepScroll(self.List)
end

function PANEL:OnRemove()
	memory.scroll = MRP_F4.ScrollOf(self.List)
end

function PANEL:PerformLayout(w, h)
	local dw = math.Clamp(math.floor(w * M.Detail), MRP.S(M.DetailMin), MRP.S(M.DetailMax))

	self.Detail:SetWide(dw)

	local listW = w - dw - MRP.S(MRP.Space.LG)

	self.m_cols = MRP_F4.SectionColumns(self.m_groups, listW, self.m_cols)

	local top = self.Head:GetTall() + self.Chips:GetTall() + MRP.S(MRP.Space.SM + MRP.Space.LG)

	if IsValid(self.Hint) and self.Hint:IsVisible() then
		top = top + self.Hint:GetTall() + MRP.S(MRP.Space.LG)
	end

	self.Empty:SetPos(0, top)
	self.Empty:SetSize(math.max(0, listW), math.max(0, h - top))
end

 
 
 

 
function PANEL:Groups()
	if self.m_filter == FAVS then
		local favs = MRP_F4.FavoriteJobs()
		return #favs > 0 and { { name = L.Favorites, members = favs } } or {}
	end

	local out = {}

	for _, cat in ipairs(self.m_categories or {}) do
		if self.m_filter == ALL or self.m_filter == cat.name then
			out[#out + 1] = cat
		end
	end

	return out
end

function PANEL:BuildChips()
	self.Chips:Clear()

	local function add(id, label)
		local chip = self.Chips:Add("MRPF4Chip")

		chip:Setup(label, self.m_filter == id)
		chip.DoClick = function()
			if self.m_filter == id then return end

			MRP.Play("Tab")
			self.m_filter = id
			memory.filter = id
			self:Reload()
		end
	end

	add(ALL, L.All)

	for _, cat in ipairs(self.m_categories) do add(cat.name, cat.name) end

	add(FAVS, L.Favorites)
end

 
function PANEL:AddCard(grid, entry)
	local job, reason, bypass = entry.job, entry.reason, entry.bypass
	local card = grid:Add("MRPF4Card")
	local salary = MRP_F4.Money(job.salary or 0)

	card:SetCompact(true)
	 
	 
	local look = MRP.Look and job.team and MRP.Look.Of(LocalPlayer(), job.team)

	if look then card:SetLook(look) else card:SetModel(MRP_F4.FirstModel(job)) end
	card.m_job, card.m_reason, card.m_bypass = job, reason, bypass
	card.m_title = job.name or ""
	card.m_muted = reason ~= nil
	card.m_search = string.lower(job.name or "")
	card.MRPGuide = "f4.job:" .. tostring(job.command)    
	card.DoClick = function() self:Select(job, reason, bypass) end

	 
	card.m_next = 0
	card.Think = function(panel)
		if panel.m_next > CurTime() then return end
		panel.m_next = CurTime() + 0.5

		local text, col = slots(job, reason)

		if reason then
			panel.m_line, panel.m_lineColor = text, col
		else
			panel.m_line = salary .. " - " .. text
			panel.m_lineColor = col == MRP.Color.Danger and col or MRP.Color.TextMuted
		end
	end
	card:Think()

	self.m_cards[#self.m_cards + 1] = card

	return card
end

function PANEL:Reload()
	self.m_categories = MRP_F4.JobCategories()

	if not MRP_F4.KnownFilter(self.m_filter, self.m_categories, ALL, FAVS) then
		self.m_filter = ALL
	end

	self:BuildChips()

	self.List:Clear()
	self.m_cards = {}
	self.m_groups = {}

	for gi, cat in ipairs(self:Groups()) do
		local group = MRP_F4.AddSection(self.List, cat.name, gi == 1, self.m_cols)
		self.m_groups[#self.m_groups + 1] = group

		for _, entry in ipairs(cat.members) do
			group.cards[#group.cards + 1] = self:AddCard(group.grid, entry)
		end
	end

	self:Filter(self.Search:GetValue())

	 
	 
	 
	local keep, current, first

	for _, card in ipairs(self.m_cards) do
		local job = card.m_job

		if self.m_selectedCmd and job.command == self.m_selectedCmd then keep = card end
		if job.team == LocalPlayer():Team() then current = card end
		if not first and card:IsVisible() then first = card end
	end

	local pick = keep or current or first

	if pick then
		self:Select(pick.m_job, pick.m_reason, pick.m_bypass)
	else
		self.Detail:Clear()
	end
end

 
function PANEL:Select(job, reason, bypass)
	self.m_selectedCmd = job.command
	memory.selected = job.command

	for _, card in ipairs(self.m_cards) do
		card:SetSelected(card.m_job == job)
	end

	self.Detail:SetupJob(job, reason, bypass)
end

 
 
 

function PANEL:Filter(text)
	local shown = MRP_F4.FilterSections(self.m_groups, text)

	self.List:InvalidateLayout()

	self.Empty:SetVisible(shown == 0)
	self.List:SetVisible(shown > 0)
end

vgui.Register("MRPF4Jobs", PANEL, "Panel")

