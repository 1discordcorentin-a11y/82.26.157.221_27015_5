-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/cl_events.lua











MRP_Events = MRP_Events or {}

local CFG = MRP_Events.Config

 
 
 

net.Receive("mrp_events.Chat", function()
	local text = MRP.Net.ReadString(CFG.MaxText)

	if text == "" then return end

	 
	 
	chat.AddText(MRP.Brand.Peach, "[Événement] ", MRP.Color.OverlayText, text)
end)

 
 
 
 
 
 

local markers = {}
local until_ = 0

net.Receive("mrp_events.Spots", function()
	local payload = MRP.Net.ReadTable(32000)

	markers = {}

	for _, raw in ipairs(istable(payload) and payload or {}) do
		local spot = MRP_Events.CleanSpot(raw)

		if spot then markers[#markers + 1] = spot end
	end

	until_ = CurTime() + 30

	 
	if MRP.Sticker then MRP.Sticker.Mark("mrp_events.spots") end

	MRP.Notify(("%d lieu(x) affiché(s) pendant 30 s."):format(#markers), "info")
end)






local function paintSpotSticker(spot, x, y, meters, age)
	local St = MRP.Sticker
	local d = MRP.SH(20)
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4))

	St.Icon("pin", x, y, d, MRP.Color.Primary)

	St.Pop(pushed)

	if spot.shownM ~= meters then
		spot.shownM = meters
		spot.shownTxt = meters .. " m"
	end

	local font = MRP.Font.HudStrong
	local ph = MRP.SH(16)
	local pw = MRP.TextWidth(spot.shownTxt, font) + MRP.SH(6) * 2
	local py = y + d / 2 + MRP.SH(5)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg)
	MRP.Draw.Text(spot.shownTxt, font, math.Round(x), math.Round(py + ph / 2), MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local grouped = spot.grp ~= ""
	St.Text(grouped and spot.grp or "sans groupe", MRP.Font.HudText, x, py + ph + MRP.SH(3),
		grouped and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end

local function paintSpots(eye, age)
	for _, spot in ipairs(markers) do
		local screen = (spot.pos + Vector(0, 0, 16)):ToScreen()

		if screen.visible then
			paintSpotSticker(spot, screen.x, screen.y, math.floor(eye:Distance(spot.pos) / 52), age)
		end
	end
end

hook.Add("HUDPaint", "MRP_Events.Spots", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if CurTime() > until_ or #markers == 0 then return end

	local eye = LocalPlayer():EyePos()

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintSpots, eye, MRP.Sticker.Since("mrp_events.spots"))
		return
	end

	for _, spot in ipairs(markers) do
		local screen = (spot.pos + Vector(0, 0, 16)):ToScreen()

		if screen.visible then
			local distance = eye:Distance(spot.pos)
			local label = spot.grp ~= "" and spot.grp or "sans groupe"
			local text = ("%s - %d m"):format(label, math.floor(distance / 52))

			 
			MRP.Draw.Circle(screen.x, screen.y, MRP.SH(4), MRP.Color.OverlayText)

			MRP.Draw.Text(text, MRP.Font.HudText, screen.x, screen.y + MRP.SH(10),
				MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end
end)

