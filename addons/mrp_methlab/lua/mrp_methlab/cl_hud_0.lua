-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_hud.lua












local Draw = MRP.Draw

local function DrawIndicator()
	local ply = LocalPlayer()
	local ind = zmlab2.Dropoff.Indicator

	if not (IsValid(ply) and ply:Alive() and ind and ind.pos and ind.created) then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local cfg = zmlab2.config.DropOffPoint
	local reste = (ind.created + cfg.DeliverTime) - CurTime()

	 
	if reste <= 0 then
		zmlab2.Dropoff.Indicator = nil
		zclib.Hook.Remove("HUDPaint", "zmlab2_Indicator")
		return
	end

	 
	if zclib.util.InDistance(ply:GetPos(), ind.pos, 100) then return end

	local sc = ind.pos:ToScreen()
	local w, h = MRP.SH(210), MRP.SH(58)
	local m = MRP.SH(MRP.Space.LG)

	 
	local x, y = sc.x - w / 2, sc.y - h - MRP.SH(18)
	if not sc.visible then y = ScrH() - h - m end
	x = math.Clamp(x, m, ScrW() - w - m)
	y = math.Clamp(y, m, ScrH() - h - m)

	local r = MRP.SH(MRP.Radius.LG)
	local pad = MRP.SH(10)
	local box = h - pad * 2

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	if cfg.Draw_Icon ~= false then
		Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), MRP.Color.Primary)
		local ic = MRP.SH(18)
		MRP.Icon("pin", x + pad + (box - ic) / 2, y + pad + (box - ic) / 2, ic, MRP.Color.OverlayInk)
	end

	local tx = x + pad + (cfg.Draw_Icon ~= false and box + MRP.SH(10) or 0)
	local dist = math.Round(ply:GetPos():Distance(ind.pos) * 0.01905)

	Draw.Text("Point de livraison", MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local sous = dist .. " m"
	if cfg.Draw_Time ~= false then sous = sous .. ", " .. string.FormattedTime(math.Round(reste), "%02i:%02i") end

	Draw.Text(sous, MRP.Font.HudText, tx, y + h - pad, reste < 30 and MRP.Color.Warning or MRP.Color.OverlayMuted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	 
	if sc.visible then
		Draw.Circle(sc.x, sc.y, MRP.SH(5), MRP.Color.OverlayBg)
		Draw.Circle(sc.x, sc.y, MRP.SH(3), MRP.Color.Primary)
	end
end

function MRP_METHLAB.PoserHUD()
	MRP_METHLAB.Remplacer("Dropoff.DrawIndicator", zmlab2.Dropoff, "DrawIndicator", DrawIndicator)

	 
	 
	if zmlab2.Dropoff.Indicator then
		zclib.Hook.Add("HUDPaint", "zmlab2_Indicator", DrawIndicator)
	end
end

