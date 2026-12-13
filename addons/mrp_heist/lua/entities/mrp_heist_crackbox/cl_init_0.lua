-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_crackbox/cl_init.lua
include("shared.lua")










function ENT:Draw()
	 
	 
	local skin = self:GetDoneAt() > 0 and 2 or (CurTime() - self:GetMissAt() < 0.6 and 1 or 0)
	if self:GetSkin() ~= skin then self:SetSkin(skin) end

	self:DrawModel()

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 400 * 400 then return end

	 
	 
	local out, right = self:GetUp(), -self:GetRight()
	local ang = right:AngleEx(out)

	local s = MRP.S(1)
	local scale = 0.05 / s
	local w, h = self.ScreenW / 0.05 * s, self.ScreenH / 0.05 * s
	local origin = self:LocalToWorld(self.ScreenCorner)

	cam.Start3D2D(origin, ang, scale)
		self:DrawScreen(w, h)
	cam.End3D2D()
end

function ENT:DrawScreen(w, h)
	local now = CurTime()
	local total = math.max(1, self:GetTotal())
	local solved = self:GetSolved()
	local code = self:GetCode()
	local done = self:GetDoneAt() > 0
	local miss = math.Clamp(1 - (now - self:GetMissAt()) / 0.6, 0, 1)

	local r = MRP.S(MRP.Radius.SM)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayInk)

	local edge = done and MRP.Color.Success or (miss > 0 and MRP.Color.Danger) or MRP.Color.OverlayBorder
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), edge)

	local pad = MRP.S(8)
	local gap = MRP.S(5)
	local cellW = (w - pad * 2 - gap * (total - 1)) / total
	local cellH = h - pad * 2

	for i = 1, total do
		local x = pad + (i - 1) * (cellW + gap)
		local y = pad
		local text, col
		local cellCol = MRP.Color.OverlayRaise

		if i <= solved then
			text, col = code:sub(i, i), MRP.Color.Success
		elseif i == solved + 1 and not done then
			 
			 
			text = tostring(math.floor(self:Reel(now)))
			col = miss > 0 and MRP.Color.Danger or MRP.Brand.Peach
			cellCol = MRP.Alpha(MRP.Brand.Peach, 40)
		else
			text, col = "_", MRP.Color.OverlayMuted
		end

		MRP.Draw.RoundedBox(x, y, cellW, cellH, MRP.S(MRP.Radius.XS), cellCol)
		MRP.Draw.Text(text, MRP.Font.MoneyMedium, x + cellW / 2, y + cellH / 2, col,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

