-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_tooltip.lua








local PANEL_META = FindMetaTable("Panel")

local tip = {
	panel = nil,       
	text = nil,
	shown = 0,         
	delay = 0.35,      
	since = 0,
}

 
 
 
function PANEL_META:MRPTooltip(text, position)
	self.MRPTooltipText = text
	self.MRPTooltipPos = position or "top"

	return self
end

local function findTooltip()
	local hovered = vgui.GetHoveredPanel()

	while IsValid(hovered) do
		if hovered.MRPTooltipText then return hovered end

		hovered = hovered:GetParent()
	end
end

hook.Add("Think", "MRP.Tooltip", function()
	local found = findTooltip()

	if found ~= tip.panel then
		tip.panel = found
		tip.since = SysTime()
		tip.shown = 0
	end
end)

local function paintTooltip()
	local panel = tip.panel

	local target = (IsValid(panel) and (SysTime() - tip.since) > tip.delay) and 1 or 0

	tip.shown = MRP.Approach(tip.shown, target, MRP.Speed.Fast)

	if tip.shown < 0.01 or not IsValid(panel) then return end

	local text = panel.MRPTooltipText

	 
	 
	if not isstring(text) or text == "" then return end

	local font = MRP.Font.Small

	surface.SetFont(font)

	local tw, th = surface.GetTextSize(text)
	local padX, padY = MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM)

	local w, h = tw + padX * 2, th + padY * 2

	local px, py = panel:LocalToScreen(0, 0)
	local pw, ph = panel:GetSize()

	 
	 
	local x = px + (panel.MRPTooltipAnchorX or pw / 2) - w / 2
	local y = panel.MRPTooltipPos == "bottom" and (py + ph + MRP.S(8)) or (py - h - MRP.S(8))

	 
	x = math.Clamp(x, MRP.S(4), ScrW() - w - MRP.S(4))
	y = math.Clamp(y, MRP.S(4), ScrH() - h - MRP.S(4))

	 
	y = y + (1 - tip.shown) * MRP.S(4) * (panel.MRPTooltipPos == "bottom" and -1 or 1)

	local alpha = tip.shown * 255
	local r = MRP.S(MRP.Radius.SM)

	MRP.Draw.Shadow(x, y, w, h, r, MRP.Elevation.Medium)
	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(MRP.Color.Overlay, alpha))
	MRP.Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Alpha(MRP.Color.BorderStrong, alpha))

	MRP.Draw.Text(text, font, x + padX, y + h / 2, MRP.Alpha(MRP.Color.Text, alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
hook.Add("DrawOverlay", "MRP.Tooltip", function() MRP.Draw.Screen(paintTooltip) end)

