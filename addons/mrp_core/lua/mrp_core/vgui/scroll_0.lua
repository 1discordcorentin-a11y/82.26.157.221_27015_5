-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/scroll.lua
















local PANEL = {}

 
 
 
local function barHover(bar)
	local grip = bar.btnGrip

	return (bar:IsHovered() or bar.Dragging or (IsValid(grip) and grip:IsHovered())) and 1 or 0
end

local function paintTrack(bar, w, h)
	bar.m_hover = MRP.Motion(bar, "hover", barHover(bar), MRP.Speed.Fast)

	local width = MRP.S(3) + bar.m_hover * MRP.S(3)

	MRP.Draw.RoundedBox(w - width - MRP.S(2), 0, width, h, width / 2,
		MRP.Alpha(MRP.Color.BorderStrong, 70 + bar.m_hover * 60))
end

local function paintGrip(grip, w, h)
	local bar = grip:GetParent()
	local hover = (IsValid(bar) and bar.m_hover) or 0

	local width = MRP.S(3) + hover * MRP.S(3)
	local x = w - width - MRP.S(2)

	 
	MRP.Draw.RoundedBox(x, 0, width, h, width / 2,
		MRP.Mix(MRP.Alpha(MRP.Color.TextDisabled, 210), MRP.Color.TextMuted, hover))
end

function PANEL:Init()
	 
	 
	 
	 
	local bar = self.VBar

	bar:SetHideButtons(true)
	bar:SetWide(MRP.S(9))

	bar.m_hover = 0
	bar.Paint = paintTrack

	bar.btnUp.Paint = function() end
	bar.btnDown.Paint = function() end
	bar.btnGrip.Paint = paintGrip

	self.m_spacing = nil
end

 
function PANEL:SetItemSpacing(space)
	self.m_spacing = MRP.S(space)

	return self
end

 
 
 
 
 
 
 
 
 
 
function PANEL:Add(class)
	local panel = isstring(class) and vgui.Create(class, self:GetCanvas()) or class

	panel:SetParent(self:GetCanvas())
	panel:Dock(TOP)

	if self.m_spacing then
		panel:DockMargin(0, 0, 0, self.m_spacing)
	end

	return panel
end

function PANEL:Paint() end














MRP.ScrollMemory = MRP.ScrollMemory or {}

local RESTORE_FOR = 0.6    

 
 
function PANEL:SetMemory(key)
	self.m_memory = key
	self.m_restore = nil

	local want = key and MRP.ScrollMemory[key]

	if want and want > 0 then
		self.m_restore = { value = want, untilT = RealTime() + RESTORE_FOR }
	end

	return self
end

function PANEL:GetMemory() return self.m_memory end

 
function PANEL:StopRestore()
	self.m_restore = nil
end

function PANEL:Think()
	local key = self.m_memory
	if not key then return end

	local bar = self.VBar
	local r = self.m_restore

	if not r then
		MRP.ScrollMemory[key] = bar:GetScroll()
		return
	end

	 
	if RealTime() > r.untilT or (r.set and math.abs(bar:GetScroll() - r.set) > 1) then
		self.m_restore = nil
		return
	end

	bar:SetScroll(r.value)
	r.set = bar:GetScroll()
end

vgui.Register("MRPScrollPanel", PANEL, "DScrollPanel")

