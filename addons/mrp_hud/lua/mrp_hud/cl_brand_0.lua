-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_brand.lua









local alpha = 0







MRP_HUD.BrandRect = MRP_HUD.BrandRect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
function MRP_HUD.TopLeftY(gap)
	local r = MRP_HUD.BrandRect
	local margin = MRP.SH(MRP_HUD.Config.MarginX)

	if not r.visible then return margin end

	return r.y + r.h + (gap or MRP.SH(MRP.Space.MD))
end









MRP_HUD.TopLeftColumn = MRP_HUD.TopLeftColumn or {}
MRP_HUD.TopLeftColumn.brand = MRP_HUD.BrandRect

 
 
 
function MRP_HUD.TopLeftBottom(x0, x1)
	local frame = FrameNumber()
	local bottom

	for _, r in pairs(MRP_HUD.TopLeftColumn) do
		if r.visible and r.h > 0 and (not r.frame or frame - r.frame <= 1)
			and (not x0 or (r.x < x1 and r.x + r.w > x0)) then
			bottom = math.max(bottom or 0, r.y + r.h)
		end
	end

	return bottom
end

hook.Add("HUDPaint", "MRP_HUD.Brand", function()
	local show = MRP_HUD.Opt("show_logo", true)
		and not (MRP.Overlay and MRP.Overlay.Active())
		and MRP_HUD.Source.ShouldDraw(LocalPlayer())

	alpha = MRP.Approach(alpha, show and 1 or 0, MRP.Speed.Base)

	local rect = MRP_HUD.BrandRect
	rect.visible = alpha > 0.01

	if not rect.visible then return end

	local margin = MRP.SH(MRP_HUD.Config.MarginX)
	local h = MRP.S(MRP.LogoSize.Hud)

	surface.SetAlphaMultiplier(alpha)
	local w = MRP.Logo.DrawWord(margin, margin, h, nil, true)
	surface.SetAlphaMultiplier(1)

	rect.x, rect.y, rect.w, rect.h = margin, margin, w, h

	 
	if w <= 0 then rect.visible = false end
end)

