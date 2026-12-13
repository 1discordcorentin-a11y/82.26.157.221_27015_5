-- oink.industries
-- lua source: addons/mrp_vendor/lua/mrp_vendor/cl_robbery.lua

















MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}

local Vendor = MRP.Vendor

 
 
 

 
 
 
 
 
function Vendor.AskRob(onSent)
	local seconds = Vendor.Duration(Vendor.RobDuration())

	MRP.Confirm("Braquer la caisse",
		("Vous devrez rester sur place %s, et la police sera prévenue."):format(seconds),
		function()
			net.Start("mrp_vendor.Rob")
			net.SendToServer()

			if onSent then onSent() end
		end)
end

 
 
 

 
 
local current, nextScan = nil, 0

local function scan()
	local ply = LocalPlayer()

	if not IsValid(ply) then return nil end

	for _, npc in MRP.EachOfClass("mrp_vendor_npc") do
		if npc:GetVendorState() == npc.STATE_ROBBED and npc:GetRobber() == ply then
			return npc
		end
	end

	return nil
end







local robCard = { icon = "warning", title = "Braquage en cours", sub = "Restez près de la caisse" }

local function stickerRob(St, remaining, frac, x, y, w)
	local font = MRP.Font.HudTitle
	local tw = MRP.TextWidth(remaining, font)
	local gap = MRP.SH(12)

	robCard.tone, robCard.fracCol, robCard.frac = MRP.Color.Danger, MRP.Color.Danger, frac

	local ch = St.Card("mrp_vendor.rob", x, y, w - tw - gap, robCard)

	St.Text(remaining, font, x + w, y + math.min(ch, MRP.SH(34)) / 2, MRP.Color.Danger, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function paintRob()
	if not MRP.Draw then return end

	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if CurTime() >= nextScan then
		nextScan = CurTime() + 0.5
		current = scan()
	end

	local npc = current

	if not IsValid(npc) or npc:GetVendorState() ~= npc.STATE_ROBBED then return end

	 
	local w, h = MRP.SH(311), MRP.SH(68)
	local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(89)
	local radius = MRP.SH(MRP.Radius.MD)
	local pad = MRP.SH(8)

	local St = MRP.Sticker

	if St and St.Card then
		return stickerRob(St, Vendor.Duration(npc:StateRemaining()), math.Clamp(npc:StateFraction(), 0, 1), x, y, w)
	end

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	MRP.Draw.Text("Braquage en cours", MRP.Font.HudTitle, x + pad, y + pad,
		MRP.Color.OverlayText)

	MRP.Draw.Text(Vendor.Duration(npc:StateRemaining()), MRP.Font.HudTitle,
		x + w - pad, y + pad, MRP.Color.Danger, TEXT_ALIGN_RIGHT)

	local barY = y + pad + MRP.LineHeight("HudTitle") + MRP.SH(4.5)
	local barH = MRP.SH(9)
	local barW = w - pad * 2
	local frac = math.Clamp(npc:StateFraction(), 0, 1)

	 
	MRP.Draw.RoundedBox(x + pad, barY, barW, barH, barH / 2, MRP.Color.OverlayTrack)

	if frac > 0 then
		MRP.Draw.RoundedBox(x + pad, barY, math.max(barH, barW * frac), barH, barH / 2, MRP.Color.Danger)
	end

	MRP.Draw.Text("Restez près de la caisse", MRP.Font.HudText, x + pad,
		barY + barH + MRP.SH(2), MRP.Color.OverlayMuted)
end

hook.Add("HUDPaint", "MRP.Vendor.RobHUD", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paintRob) else paintRob() end
end)

