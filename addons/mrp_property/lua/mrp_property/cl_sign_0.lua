-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_sign.lua













local P = MRP_Property

 
 
 
 
local CW, CH = 320, 200
local WORLD_W = 28
local SHOW_DIST = 1400       
local FADE_DIST = 1000       
local HINT_DIST = P.Limits.UseDist

local function scale()
	return WORLD_W / CW / MRP.S(1)
end

 
local function pill(x, y, text, font, h, grad, bg, fg)
	local w = MRP.TextWidth(text, font) + MRP.S(20)

	if grad then
		MRP.Draw.GradientRounded(x, y, w, h, MRP.S(MRP.Radius.Pill), grad)
	else
		MRP.Draw.RoundedBox(x, y, w, h, MRP.S(MRP.Radius.Pill), bg)
	end

	draw.SimpleText(text, font, x + w / 2, y + h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w
end

 
local function paint(entry, near)
	local S = MRP.S
	local C = MRP.Color
	local w, h = S(CW), S(CH)
	local r = S(MRP.Radius.LG)
	local pad = S(20)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, C.OverlayBg)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), C.OverlayBorder)

	if not entry then
		draw.SimpleText("Propriété", MRP.Font.H1, pad, pad + S(20), C.OverlayText)
		return
	end

	 
	 
	 
	 
	local kicker = P.CategoryLabel(entry.c)

	if entry.z and entry.z ~= P.NoZone then
		kicker = entry.z
	elseif entry.gr and entry.gr ~= "" then
		kicker = entry.gr
	end

	 
	if isstring(entry.ad) and entry.ad ~= "" then kicker = entry.ad end

	MRP.Icon("home", pad, pad + S(1), S(20), C.OverlaySoft)
	draw.SimpleText(MRP.Truncate(MRP.Upper(kicker), MRP.Font.SmallStrong, w - pad * 2 - S(28) - (entry.a and S(30) or 0)),
		MRP.Font.SmallStrong, pad + S(28), pad + S(11), C.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if entry.a then
		MRP.Icon("shield", w - pad - S(22), pad, S(22), MRP.Brand.Peach)
	end

	 
	 
	 
	local name, room = entry.n or "", w - pad * 2
	local drawn = false

	for _, font in ipairs({ MRP.Font.H1, MRP.Font.H2, MRP.Font.H3 }) do
		if MRP.TextWidth(name, font) <= room then
			draw.SimpleText(name, font, pad, pad + S(32), C.OverlayText)
			drawn = true
			break
		end
	end

	if not drawn then
		for _, font in ipairs({ MRP.Font.H3, MRP.Font.BodyStrong }) do
			local lines = MRP.WrapText(name, font, room)
			local fh = draw.GetFontHeight(font)
			local last = font == MRP.Font.BodyStrong

			if last or (#lines <= 2 and fh * 2 <= S(58)) then
				for i = 1, math.min(#lines, 2) do
					local line = lines[i]

					if i == 2 and #lines > 2 then line = MRP.Truncate(line .. " " .. lines[3], font, room) end

					draw.SimpleText(line, font, pad, pad + S(30) + (i - 1) * fh, C.OverlayText)
				end

				break
			end
		end
	end

	 
	local y = pad + S(92)

	local guard = P.GuardLeftOf(entry)

	if guard > 0 then
		 
		local pw = pill(pad, y, MRP.Upper("Installation"), MRP.Font.BodyStrong, S(34), nil,
			C.OverlayRaise, C.OverlayText)

		draw.SimpleText(P.FormatCountdown(guard), MRP.Font.H2, pad + pw + S(12), y + S(17),
			C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	elseif entry.o then
		pill(pad, y, MRP.Upper("Occupée"), MRP.Font.BodyStrong, S(34), nil, C.OverlayRaise, C.OverlayText)
	else
		local pw = pill(pad, y, MRP.Upper("À vendre"), MRP.Font.BodyStrong, S(34), MRP.Grad.Action, nil,
			C.TextOnBrand)

		draw.SimpleText(MRP.Money(entry.p or 0), MRP.Font.H2, pad + pw + S(12), y + S(17),
			C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	if near then
		local key = MRP.Upper(MRP.Keys.Bind("+use"))
		local ky = h - pad - S(28)
		local kw = MRP.TextWidth(key, MRP.Font.SmallStrong) + S(16)

		MRP.Draw.RoundedBox(pad, ky, kw, S(28), S(MRP.Radius.SM), C.OverlayRaise)
		MRP.Draw.Outline(pad, ky, kw, S(28), S(MRP.Radius.SM), S(MRP.Stroke.Hair), C.OverlayBorder)
		draw.SimpleText(key, MRP.Font.SmallStrong, pad + kw / 2, ky + S(14), C.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(entry.o and "Sonner, gérer" or "Voir l'offre", MRP.Font.Body,
			pad + kw + S(10), ky + S(14), C.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
 
 
 
function P.DrawSignAt(pos, ang, entry, alpha, near)
	local fwd, right = ang:Forward(), ang:Right()
	local halfW = WORLD_W / 2
	local halfH = WORLD_W * CH / CW / 2
	local origin = pos + ang:Up() * 1.2 - fwd * halfW - right * halfH

	surface.SetAlphaMultiplier(alpha or 1)

	cam.Start3D2D(origin, ang, scale())
		paint(entry, near)
	cam.End3D2D()

	surface.SetAlphaMultiplier(1)
end

function P.DrawSign(ent)
	local eye = EyePos()
	local pos = ent:GetPos()
	local dist = eye:Distance(pos)

	if dist > SHOW_DIST then return end

	 
	local ang = ent:GetAngles()

	if (eye - pos):Dot(ang:Up()) < 0 then return end

	local alpha = dist > FADE_DIST and 1 - (dist - FADE_DIST) / (SHOW_DIST - FADE_DIST) or 1

	P.DrawSignAt(pos, ang, P.OfBoard(ent), alpha, dist < HINT_DIST)
end

