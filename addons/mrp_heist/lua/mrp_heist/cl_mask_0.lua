-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/cl_mask.lua









MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local shown = 0
local wasMasked = false

 
 
 
 
function H.TopPillY()
	local clock = MRP_HUD and MRP_HUD.ClockRect

	if clock and clock.visible and clock.h > 0 then
		return clock.y + clock.h + MRP.SH(MRP.Space.XS)
	end

	return MRP.SH(MRP.Space.MD)
end

 
H.PillHeight = 19

local function paintMaskView()
	if not MRP.Draw then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local masked = H.IsMasked(me) and me:Alive() or false

	 
	if masked ~= wasMasked then
		wasMasked = masked
		if masked and MRP.Sticker then MRP.Sticker.Mark("mrp_heist.mask") end
	end

	shown = MRP.Approach(shown, masked and 1 or 0, MRP.Speed.Base)

	if shown < 0.01 then return end

	local w = ScrW()

	 
	 
	local text = "Visage caché"
	local ph = MRP.SH(H.PillHeight)
	local icon = MRP.SH(10)
	local pad = MRP.SH(8)
	local pw = MRP.TextWidth(text, MRP.Font.HudStrong) + icon + MRP.SH(4.5) + pad * 2
	local x, y

	if MRP_HUD and MRP_HUD.Slot then
		x, y = MRP_HUD.Slot("masque", 50, pw, ph, ph * shown)
	else
		x, y = (w - pw) / 2, H.TopPillY()
	end

	 
	local St = MRP.Sticker

	if St and St.Pill then
		local pushed = St.Push(x + pw / 2, y + ph / 2, 1 + 0.3 * St.Bounce(St.Since("mrp_heist.mask"), 0.35))

		St.Pill(x, y, pw, ph, MRP.Color.OverlayBg, shown)
		MRP.Icon("user", x + pad, y + (ph - icon) / 2, icon, MRP.Fade(MRP.Color.OverlaySoft, shown))
		MRP.Draw.Text(text, MRP.Font.HudStrong, math.Round(x + pw - pad), math.Round(y + ph / 2),
			MRP.Fade(MRP.Color.OverlayText, shown), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	MRP.Draw.RoundedBox(x, y, pw, ph, ph / 2, MRP.Alpha(MRP.Color.OverlayBg, 220 * shown))
	MRP.Draw.Outline(x, y, pw, ph, ph / 2, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, shown))
	MRP.Icon("user", x + pad, y + (ph - icon) / 2, icon, MRP.Alpha(MRP.Color.OverlayMuted, 255 * shown))
	MRP.Draw.Text(text, MRP.Font.HudStrong, x + pw - pad, y + ph / 2,
		MRP.Alpha(MRP.Color.OverlayText, 255 * shown), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

 
hook.Add("HUDPaint", "MRP_Heist.MaskView", function()
	local screen = MRP.Draw and MRP.Draw.Screen

	if screen then screen(paintMaskView) else paintMaskView() end
end)

