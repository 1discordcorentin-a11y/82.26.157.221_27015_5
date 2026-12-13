-- oink.industries
-- lua source: addons/mrp_colonne/lua/mrp_colonne/cl_hud.lua











local C = MRP_Colonne

local GO_LIFE = 1.2

local goAt = nil
local holdFrom = nil
local hintAnim = 0
local lastText = nil

net.Receive("mrp_colonne.Go", function()
	goAt = CurTime()
	holdFrom = nil
end)

local function screenTaken()
	if MRP.Overlay and MRP.Overlay.Active() then return true end
	return vgui.CursorVisible()
end

 
local function drawHint(alpha, label, fill)
	local key = MRP.Upper(MRP.Keys.Bind("+use"))

	local pad = MRP.SH(4.5)
	local kh = MRP.SH(18)
	local kw = math.max(kh, MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(9))
	local tw = MRP.TextWidth(label, MRP.Font.HudText)
	local w = pad + kw + MRP.SH(4.5) + tw + pad * 2
	local h = kh + pad * 2

	local x = math.floor(ScrW() / 2 - w / 2)
	local y = math.floor(ScrH() / 2 + MRP.SH(33) + (1 - alpha / 255) * MRP.SH(4.5))

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.85))

	local kx, ky = x + pad, y + pad
	local r = MRP.SH(MRP.Radius.SM)

	MRP.Draw.RoundedBox(kx, ky, kw, kh, r, MRP.Fade(MRP.Color.OverlayTrack, alpha / 255))

	if fill and fill > 0 then
		MRP.Draw.Clip(kx, ky, kw * math.min(fill, 1), kh, 0, function()
			MRP.Draw.RoundedBox(kx, ky, kw, kh, r, MRP.Alpha(MRP.Color.Primary, alpha))
		end)
	end

	MRP.Draw.Outline(kx, ky, kw, kh, r, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha / 255))
	MRP.Draw.Text(key, MRP.Font.HudStrong, kx + kw / 2, ky + kh / 2,
		MRP.Alpha(fill and fill > 0.5 and MRP.Color.TextOnBrand or MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	MRP.Draw.Text(label, MRP.Font.HudText, kx + kw + MRP.SH(4.5), y + h / 2,
		MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local function drawGo(now)
	local t = (now - goAt) / GO_LIFE
	if t >= 1 then goAt = nil return end

	local alpha = t < 0.75 and 1 or 1 - (t - 0.75) / 0.25
	local pop = 1 + 0.25 * math.max(0, 1 - t * 6)

	local text = "GO"
	local font = MRP.Font.HudNumber
	local tw, th = MRP.TextSize(text, font)
	local pad = MRP.SH(10)
	local w, h = (tw + pad * 2) * pop, (th + MRP.SH(4)) * pop
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - MRP.SH(70) - h / 2

	surface.SetAlphaMultiplier(alpha)
	MRP.Draw.GradientRounded(x, y, w, h, MRP.SH(MRP.Radius.MD), MRP.Grad.Ruban, 0)
	MRP.Draw.Text(text, font, ScrW() / 2, y + h / 2, MRP.Color.TextOnBrand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "MRP_Colonne.Hud", function()
	if not MRP.Draw then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local now = CurTime()

	if goAt then drawGo(now) end

	local text, fill

	if C.IsLeading(me) then
		if me:KeyDown(IN_USE) then
			holdFrom = holdFrom or now
			fill = (now - holdFrom) / C.GoHold()
		else
			holdFrom = nil
		end

		text = ("Maintenir : Go  -  colonne %d"):format(C.Count(me))
	else
		holdFrom = nil

		if C.IsFollower(me) then
			text = "Quitter la colonne"
		elseif C.CanJoinAimed(me) then
			text = "Rejoindre la colonne"
		end
	end

	if screenTaken() then text = nil end

	if text then lastText = text end
	hintAnim = MRP.Approach(hintAnim, text and 1 or 0, text and 6 or 10)

	if hintAnim > 0.01 and lastText then
		drawHint(255 * MRP.Ease.InOutQuad(hintAnim), lastText, fill)
	end
end)

