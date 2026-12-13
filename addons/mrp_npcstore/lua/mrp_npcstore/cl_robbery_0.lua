-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/cl_robbery.lua













MRP_NPCStore = MRP_NPCStore or {}

 
 
local current, nextScan = nil, 0

local function scan()
	local ply = LocalPlayer()

	if not IsValid(ply) then return nil end

	for _, npc in MRP.EachOfClass("mrp_npc_store") do
		if npc:GetStoreState() == npc.STATE_ROBBED and npc:GetRobber() == ply then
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

	local ch = St.Card("mrp_npcstore.rob", x, y, w - tw - gap, robCard)

	St.Text(remaining, font, x + w, y + math.min(ch, MRP.SH(34)) / 2, MRP.Color.Danger, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function paintRob()
	if not MRP or not MRP.Draw then return end

	if CurTime() >= nextScan then
		nextScan = CurTime() + 0.5
		current = scan()
	end

	local npc = current

	if not IsValid(npc) or npc:GetStoreState() ~= npc.STATE_ROBBED then return end

	 
	 
	local SH = MRP.SH
	local w, h = SH(312), SH(68)
	local x, y = (ScrW() - w) / 2, ScrH() - h - SH(90)
	local radius = SH(MRP.Radius.LG)
	local pad = SH(MRP.Space.SM)

	local St = MRP.Sticker

	if St and St.Card then
		return stickerRob(St, MRP_NPCStore.Duration(npc:StateRemaining()), math.Clamp(npc:StateFraction(), 0, 1), x, y, w)
	end

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, radius, SH(1), MRP.Color.OverlayBorder)

	MRP.Draw.Text("Braquage en cours", MRP.Font.HudTitle, x + pad, y + pad,
		MRP.Color.OverlayText)

	MRP.Draw.Text(MRP_NPCStore.Duration(npc:StateRemaining()), MRP.Font.HudTitle,
		x + w - pad, y + pad, MRP.Color.Danger, TEXT_ALIGN_RIGHT)

	local barY = y + pad + MRP.LineHeight("HudTitle") + SH(MRP.Space.XXS)
	local barH = SH(8)
	local barW = w - pad * 2

	MRP.Draw.RoundedBox(x + pad, barY, barW, barH, barH / 2, MRP.Color.OverlayTrack)
	MRP.Draw.RoundedBox(x + pad, barY, math.max(barH, barW * npc:StateFraction()), barH, barH / 2,
		MRP.Color.Danger)

	MRP.Draw.Text("Restez près de la caisse", MRP.Font.HudText, x + pad,
		barY + barH + SH(MRP.Space.XXS), MRP.Color.OverlayMuted)
end

hook.Add("HUDPaint", "MRP_NPCStore.RobHUD", function()
	if MRP and MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paintRob) else paintRob() end
end)

