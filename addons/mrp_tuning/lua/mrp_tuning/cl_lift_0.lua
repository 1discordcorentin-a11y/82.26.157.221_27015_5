-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_lift.lua



















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local G = T.LiftGeom
local Draw = MRP.Draw

 
 
T.LiftsClient = T.LiftsClient or {}

 
 
local RENDER_MINS, RENDER_MAXS = Vector(-190, -86, -2), Vector(136, 87, 160)

function T.LiftInitClient(lift)
	lift:SetRenderBounds(RENDER_MINS, RENDER_MAXS)
	lift.mrpDeckBone = nil
	lift.mrpDeckH = nil
	T.LiftsClient[lift] = true
end

 
 
function T.LiftRemovedClient(lift, fullUpdate)
	if not fullUpdate then T.LiftsClient[lift] = nil end
end

 
 
 

local function deckHeight(lift)
	local h = T.LiftDeck(lift)
	local dur = lift:GetNW2Float(T.NW_LIFT_D, 0)
	if dur <= 0 then return h end

	local car = T.LiftCar(lift)
	if not car or car:IsDormant() then return h end

	local a, b = lift:GetNW2Float(T.NW_LIFT_A, 0), lift:GetNW2Float(T.NW_LIFT_B, 0)
	local z = lift:WorldToLocal(car:GetPos()).z - lift:GetNW2Float(T.NW_LIFT_SEAT, 0)

	return math.Clamp(z, math.min(a, b), math.max(a, b))
end

function T.LiftDraw(lift, flags)
	 
	 
	local bone = lift.mrpDeckBone or lift:LookupBone("deck")

	if bone then
		lift.mrpDeckBone = bone

		local h = deckHeight(lift)

		if lift.mrpDeckH ~= h then
			lift.mrpDeckH = h
			lift:ManipulateBonePosition(bone, Vector(0, 0, h))
		end
	end

	lift:DrawModel(flags)
end

 
 
local GLOW = Material("sprites/light_glow02_add")
local LAMP = Color(237, 107, 82, 255)

function T.LiftDrawLamp(lift)
	if not T.LiftMoving(lift) then return end

	LAMP.a = 120 + 135 * math.abs(math.sin(CurTime() * 6))
	render.SetMaterial(GLOW)
	render.DrawSprite(lift:LocalToWorld(G.Lamp), 9, 9, LAMP)
end

 
 
 

local function useKey()
	return MRP.World and MRP.World.UseKey and MRP.World.UseKey() or "E"
end

local function meters(u)
	return (("%.1f m"):format(u * 0.01905):gsub("%.", ","))
end






local stHint = { key = "tuning.lift.hint", seen = 0 }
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

local function carName(car)
	return car.PrintName or "la voiture"
end

 
local function boxHint(me, lift)
	local car = T.LiftCar(lift)
	local h = T.LiftDeck(lift)
	local sub

	if car then
		sub = ("Voiture calée : %s, plateau à %s"):format(carName(car), meters(h))
	else
		sub = h > 0.5 and ("Plateau vide, à %s"):format(meters(h))
			or "Montez sur les rails en voiture et arrêtez-vous : elle se cale seule."
	end

	if lift:Getowning_ent() ~= me and not T.IsMechanic(me) then
		return drawHint("Boîtier du pont (réservé au mécanicien)", false, sub)
	end

	local key = useKey()

	if T.LiftMoving(lift) then
		drawHint(key .. " : arrêter et repartir dans l'autre sens", true, sub)
	elseif h > 0.5 then
		drawHint(key .. " : descendre le pont", true, sub)
	else
		drawHint(key .. " : monter le pont", true, sub)
	end
end

 
local function driverHint(veh)
	local lift = T.LiftUnder(veh)

	if lift then
		if not T.LiftHolds(veh) then
			drawHint("Voiture calée sur le pont : démarrez pour repartir", false)
		end

		return true
	end

	for l in pairs(T.LiftsClient) do
		if IsValid(l) and not l:IsDormant() then
			local lp = l:WorldToLocal(veh:GetPos())

			if math.abs(lp.x) < G.RunX and math.abs(lp.y) < G.RunOut and lp.z > -10 and lp.z < 60 then
				drawHint("Sur le pont : arrêtez-vous et coupez le moteur, la voiture se cale seule", false)

				return true
			end
		end
	end
end

hook.Add("HUDPaint", "mrp_tuning.LiftHint", function()
	if MRP and MRP.Overlay and MRP.Overlay.Active() then return end   
	if next(T.LiftsClient) == nil then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local veh = me.GlideGetVehicle and me:GlideGetVehicle()

	if IsValid(veh) then
		if not me.GlideGetSeatIndex or me:GlideGetSeatIndex() == 1 then driverHint(veh) end

		return
	end

	local eye = me:GetShootPos()

	for lift in pairs(T.LiftsClient) do
		if not IsValid(lift) then
			T.LiftsClient[lift] = nil
		elseif not lift:IsDormant() and eye:DistToSqr(lift:LocalToWorld(G.Box)) < 22500 and T.LiftAimsBox(lift, me) then
			return boxHint(me, lift)
		end
	end
end)

