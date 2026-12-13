-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_booth.lua



















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local Draw = MRP.Draw

local NEAR_LAMP = 1500 * 1500
local LIGHT_INDEX = 0x4D525442    

 
 
 

 
local LIGHT_COL = MRP.Brand and MRP.Brand.Paper or color_white

timer.Create("mrp_tuning.BoothLight", 0.25, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) or not T.Booths then return end

	local eye = me:EyePos()
	local lit = false

	for _, b in ipairs(T.Booths()) do
		 
		if IsValid(b) then
			b.mrpLamp = b:LocalToWorld(T.BoothAnchors.lamp)
			b.mrpLampNear = eye:DistToSqr(b.mrpLamp) <= NEAR_LAMP
		end

		if not lit and IsValid(b) and not b:IsDormant() and b.GetOn and b:GetOn() and T.BoothContains(b, eye, 0, 0) then
			lit = true

			local dl = DynamicLight(LIGHT_INDEX)

			if dl then
				dl.pos = b:LocalToWorld(T.BoothAnchors.light)
				dl.r, dl.g, dl.b = LIGHT_COL.r, LIGHT_COL.g, LIGHT_COL.b
				dl.brightness = 1.2
				 
				dl.decay = 0
				dl.size = 520
				dl.dietime = CurTime() + 0.5
			end
		end
	end
end)

 
 
 

local GLOW = Material("sprites/light_glow02_add")
local LAMP = Color(MRP.Brand.Coral.r, MRP.Brand.Coral.g, MRP.Brand.Coral.b, 255)

function T.BoothDrawLamp(ent)
	if not ent:GetOn() or not ent.mrpLampNear or not ent.mrpLamp then return end

	local k = T.CompressorSpin and T.CompressorSpin(ent) or 1
	LAMP.a = k < 1 and (140 + 115 * math.abs(math.sin(CurTime() * 8))) or 230

	render.SetMaterial(GLOW)
	render.DrawSprite(ent.mrpLamp, 6, 6, LAMP)
end

 
 
 

local function useKey()
	return MRP.World and MRP.World.UseKey and MRP.World.UseKey() or "E"
end






local stHint = { key = "tuning.booth.hint", seen = 0 }
local stSplit, stSplitN = {}, 0

 
local function stSplitKey(text)
	local c = stSplit[text]

	if c == nil then
		local i = string.find(text, " : ", 1, true)
		c = (i and i <= 14) and { string.sub(text, 1, i - 1), string.sub(text, i + 4) } or false
		if stSplitN >= 64 then stSplit, stSplitN = {}, 0 end
		stSplit[text], stSplitN = c, stSplitN + 1
	end

	return c
end

local function stPaintHint(St, text, strong, sub, y)
	local now = RealTime()
	if text ~= stHint.text or now - stHint.seen > 0.3 then St.Mark(stHint.key) end
	stHint.text, stHint.seen = text, now

	local font = MRP.Font.HudStrong
	local split = strong and stSplitKey(text)
	local key, label = split and split[1], split and split[2] or text
	local gap = MRP.SH(8)
	local kw = key and (MRP.TextWidth(key, font) + MRP.SH(12)) or 0
	local tw, th = MRP.TextSize(label, font)
	local rowH = math.max(th, MRP.SH(18))
	local x = (ScrW() - (kw + (key and gap or 0) + tw)) / 2
	local cy = y + rowH / 2

	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since(stHint.key), 0.3))

	if key then
		St.Key(key, x, cy, true, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(label, font, x, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Pop(pushed)

	if sub then
		St.Text(sub, MRP.Font.HudText, ScrW() / 2, y + rowH + MRP.SH(6), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
local function stickerHint(text, strong, sub, y)
	local St = MRP.Sticker
	if not (St and St.Key) then return false end

	if MRP.Draw.Screen then
		MRP.Draw.Screen(stPaintHint, St, text, strong, sub, y)
	else
		stPaintHint(St, text, strong, sub, y)
	end

	return true
end

local function drawHint(text, strong, sub)
	if stickerHint(text, strong, sub, math.floor(ScrH() * 0.7)) then return end

	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * 0.7)

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, strong and MRP.Color.Warning or MRP.Color.Text)

	if sub then
		Draw.Text(sub, MRP.Font.HudText, ScrW() / 2, y + h + padY * 2 + MRP.SH(6), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

hook.Add("HUDPaint", "mrp_tuning.BoothHint", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or me:InVehicle() then return end

	local tr = me:GetEyeTrace()
	local ent = tr.Entity

	if not T.IsBooth(ent) then return end
	if tr.HitPos:DistToSqr(me:GetShootPos()) > 300 * 300 then return end

	local on = ent:GetOn()

	if T.BoothAtControls(ent, me) then
		local sub = on and "Ventilation, éclairage et air du pistolet en marche" or "Ventilation, éclairage et air du pistolet à l'arrêt"

		if ent:Getowning_ent() ~= me and not T.IsMechanic(me) then
			return drawHint(on and "Cabine de peinture en marche" or "Cabine de peinture à l'arrêt", false, sub)
		end

		return drawHint(useKey() .. (on and " : arrêter la cabine" or " : mettre la cabine en marche"), true, sub)
	end

	 
	 
	if T.IsMechanic(me) and not T.BoothContains(ent, me:GetPos(), 0, 0) then
		drawHint(on and "Cabine de peinture en marche" or "Cabine de peinture à l'arrêt", false,
			"La voiture entre par l'enseigne ; le coffret de commande est sur le flanc du compresseur")
	end
end)

