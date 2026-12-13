-- oink.industries
-- lua source: addons/mrp_trotloc/lua/mrp_trotloc/cl_hud.lua













local L = MRP_TrotLoc

local anim = 0
local shown = 0           

local function stationName(uid)
	for _, s in ipairs(L.ClientStations or {}) do
		if s.uid == uid then return s.name end
	end
end

local function accent()
	local a = MRP.AccentById and MRP.AccentById.menthe
	return a and a.col or MRP.Color.Money
end

hook.Add("HUDPaint", "mrp_trotloc.Compteur", function()
	if not MRP.Draw then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local on = IsValid(me:GetNW2Entity("mrpTrotVeh")) and me:Alive()
	local hidden = MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active()

	anim = MRP.Approach(anim, (on and not hidden) and 1 or 0, on and 6 or 10)
	if anim < 0.01 then return end

	local alpha = 255 * anim
	local due = me:GetNW2Int("mrpTrotDue", 0)
	shown = math.abs(shown - due) < 1 and due or Lerp(math.min(FrameTime() * 6, 1), shown, due)

	local uid = me:GetNW2Int("mrpTrotIn", 0)
	local inside = uid ~= 0
	 
	 
	local riding = me:GetNWInt("GlideSeatIndex", 0) > 0
	local where = inside and ("Dans la station " .. (stationName(uid) or "")) or
		(riding and ("Hors station, +" .. MRP.Money(L.Num("price_outside")) .. " pour finir ici")
		or ("Hors station : garez-la en station, ou Terminer dans l'appli Trottinettes (+" .. MRP.Money(L.Num("price_outside")) .. ")"))

	local km = L.Km(me:GetNW2Int("mrpTrotM", 0))
	local money = MRP.Money(math.floor(shown + 0.5))

	local fBig, fMid, fSmall = MRP.Font.HudValue, MRP.Font.HudStrong, MRP.Font.HudText
	local pad = MRP.SH(10)
	local gap = MRP.SH(12)
	local ico = MRP.SH(18)
	local hgt = MRP.SH(36)

	local wKm = MRP.TextWidth(km, fBig)
	local wMoney = MRP.TextWidth(money, fMid)
	local wWhere = MRP.TextWidth(where, fSmall)
	local w = pad + ico + gap + wKm + gap * 2 + wMoney + gap * 2 + wWhere + pad + MRP.SH(2)

	local x = math.floor(ScrW() / 2 - w / 2)
	local y = math.floor(ScrH() - MRP.SH(96) - hgt + (1 - anim) * MRP.SH(6))
	local cy = y + hgt / 2

	MRP.Draw.RoundedBox(x, y, w, hgt, MRP.SH(MRP.Radius.MD), MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.85))

	local cx = x + pad
	MRP.Icon("dash_battery", cx, cy - ico / 2, ico, MRP.Alpha(accent(), alpha))
	cx = cx + ico + gap

	MRP.Draw.Text(km, fBig, cx, cy, MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cx = cx + wKm + gap

	 
	local rule = MRP.Alpha(MRP.Color.OverlayTrack, alpha)
	local rh = hgt * 0.45
	MRP.Draw.Box(cx, cy - rh / 2, math.max(1, MRP.SH(1)), rh, rule)
	cx = cx + gap

	MRP.Draw.Text(money, fMid, cx, cy, MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cx = cx + wMoney + gap

	MRP.Draw.Box(cx, cy - rh / 2, math.max(1, MRP.SH(1)), rh, rule)
	cx = cx + gap

	MRP.Draw.Text(where, fSmall, cx, cy, MRP.Alpha(inside and accent() or MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

