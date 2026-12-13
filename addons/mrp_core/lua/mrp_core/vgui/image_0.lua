-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/image.lua
















local PANEL = {}

AccessorFunc(PANEL, "m_radius",   "Radius")
AccessorFunc(PANEL, "m_fit",      "Fit")         
AccessorFunc(PANEL, "m_veil",     "Veil")        
AccessorFunc(PANEL, "m_icon",     "Icon")        
AccessorFunc(PANEL, "m_ratio",    "Ratio")
AccessorFunc(PANEL, "m_bgColor",  "BackgroundColor")

function PANEL:Init()
	self.m_radius = MRP.Radius.LG
	self.m_fit = "cover"
	self.m_veil = false
	self.m_icon = "star"
	self.m_ratio = nil
	self.m_bgColor = nil

	self.m_mat = nil
	self.m_url = nil
	self.m_state = "empty"
	self.m_fade = 0

	self:SetMouseInputEnabled(false)
end

 
 
 
function PANEL:SetURL(url)
	if url == self.m_url then return self end

	self.m_url = url
	self.m_mat = nil
	self.m_fade = 0

	if not url or url == "" then
		self.m_state = "empty"
		return self
	end

	if not MRP.Img.IsValidURL(url) then
		self.m_state = "error"
		return self
	end

	self.m_state = "loading"

	local mat = MRP.Image(url, function(loaded, state)
		if not IsValid(self) then return end
		if self.m_url ~= url then return end    

		self.m_mat = loaded
		self.m_state = state
	end)

	if mat then
		self.m_mat = mat
		self.m_state = "ok"
		self.m_fade = 1    
	end

	return self
end

function PANEL:GetURL() return self.m_url end

 
function PANEL:SetMaterial(mat)
	self.m_url = nil
	self.m_mat = isstring(mat) and MRP.Draw.Mat(mat) or mat
	self.m_state = self.m_mat and "ok" or "empty"
	self.m_fade = 1

	return self
end

 
function PANEL:GetState() return self.m_state end

 
 
 
function PANEL:SetRatio(ratio)
	self.m_ratio = ratio

	if ratio and self:GetWide() > 0 then
		self:SetTall(math.floor(self:GetWide() / ratio))
	end

	return self
end

function PANEL:PerformLayout(w)
	if self.m_ratio and w > 0 then
		self:SetTall(math.floor(w / self.m_ratio))
	end
end

 
 
function PANEL:ImageRect(w, h)
	local mat = self.m_mat
	local iw, ih = mat:Width(), mat:Height()

	if iw <= 0 or ih <= 0 then return 0, 0, w, h end

	local scale = self.m_fit == "contain"
		and math.min(w / iw, h / ih)
		or math.max(w / iw, h / ih)

	local dw, dh = iw * scale, ih * scale

	return (w - dw) / 2, (h - dh) / 2, dw, dh
end

function PANEL:Paint(w, h)
	local r = MRP.S(self.m_radius)

	MRP.Draw.RoundedBox(0, 0, w, h, r, self.m_bgColor or MRP.Color.Sunken)

	if self.m_state == "ok" and self.m_mat then
		self.m_fade = MRP.Approach(self.m_fade, 1, MRP.Speed.Base)

		local x, y, dw, dh = self:ImageRect(w, h)

		MRP.Draw.MaskStart()
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.White)
		MRP.Draw.MaskContent()
			MRP.Draw.Image(self.m_mat, x, y, dw, dh, MRP.Alpha(MRP.Color.White, 255 * self.m_fade))

			if self.m_veil then
				MRP.Draw.PaintGradient(0, h / 2, w, h / 2, MRP.Grad.Veil, 90)
			end
		MRP.Draw.MaskEnd()

		return
	end

	if self.m_state == "loading" then
		 
		 
		local size = math.min(w, h) * 0.18
		local ang = CurTime() * 220 % 360

		MRP.Draw.Arc(w / 2, h / 2, size, MRP.S(3), ang, ang + 90,
			MRP.Alpha(MRP.Color.Primary, 200))
		MRP.Draw.Arc(w / 2, h / 2, size, MRP.S(3), ang + 180, ang + 250,
			MRP.Alpha(MRP.Color.Primary, 70))

		return
	end

	 
	local size = math.min(w, h) * 0.22
	local icon = self.m_state == "error" and "error" or self.m_icon

	if MRP.HasIcon(icon) then
		MRP.Icon(icon, (w - size) / 2, (h - size) / 2, size,
			MRP.Alpha(MRP.Color.TextDisabled, 140))
	end
end

vgui.Register("MRPImage", PANEL, "Panel")

