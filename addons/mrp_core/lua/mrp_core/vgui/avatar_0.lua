-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/avatar.lua








local PANEL = {}

AccessorFunc(PANEL, "m_radius", "Radius")
AccessorFunc(PANEL, "m_ring",   "RingColor")
AccessorFunc(PANEL, "m_ringGrad", "RingGradient")

function PANEL:Init()
	self.m_radius = MRP.Radius.Pill
	self.m_ring = nil
	self.m_ringGrad = nil

	self.m_avatar = vgui.Create("AvatarImage", self)
	self.m_avatar:SetPaintedManually(true)

	self:SetSize(MRP.S(54), MRP.S(54))
end











local STEAM_SIZES = { 32, 64, 84, 184 }

local function steamSize(pixels)
	for _, size in ipairs(STEAM_SIZES) do
		if size >= pixels then return size end
	end

	return 184
end

 
 
 
 
function PANEL:SetPlayer(ply, size)
	self.m_subject = ply
	self.m_forced = size
	self.m_asked = size or steamSize(self:GetTall())

	self.m_avatar:SetPlayer(ply, self.m_asked)

	return self
end

function PANEL:SetSteamID(steamID64, size)
	self.m_subject = steamID64
	self.m_forced = size
	self.m_asked = size or steamSize(self:GetTall())

	self.m_avatar:SetSteamID(steamID64, self.m_asked)

	return self
end










function PANEL:PerformLayout(w, h)
	self.m_avatar:SetSize(w, h)

	if self.m_subject == nil or self.m_forced then return end

	local want = steamSize(h)

	if want ~= self.m_asked then
		self.m_asked = want

		if isstring(self.m_subject) then
			self.m_avatar:SetSteamID(self.m_subject, want)
		else
			self.m_avatar:SetPlayer(self.m_subject, want)
		end
	end
end

 
function PANEL:FollowJob(ply)
	if IsValid(ply) then
		self:SetRingColor(MRP.JobColor(ply))
	end

	return self
end

function PANEL:Paint(w, h)
	local r = self.m_radius == MRP.Radius.Pill and w / 2 or MRP.S(self.m_radius)
	local ring = (self.m_ring or self.m_ringGrad) and MRP.S(2) or 0

	if self.m_ringGrad then
		MRP.Draw.GradientRounded(0, 0, w, h, r, self.m_ringGrad)
	elseif self.m_ring then
		MRP.Draw.RoundedBox(0, 0, w, h, r, self.m_ring)
	end

	local inner = ring + MRP.S(ring > 0 and 1 or 0)
	local size = w - inner * 2

	MRP.Draw.MaskStart()
		MRP.Draw.RoundedBox(inner, inner, size, h - inner * 2,
			math.max(0, r - inner), color_white)
	MRP.Draw.MaskContent()
		self.m_avatar:SetPos(inner, inner)
		self.m_avatar:SetSize(size, h - inner * 2)
		self.m_avatar:PaintManual()
	MRP.Draw.MaskEnd()
end

vgui.Register("MRPAvatar", PANEL, "Panel")

