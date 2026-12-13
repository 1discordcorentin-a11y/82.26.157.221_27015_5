-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_screens.lua

















local F = MRP_Fentanyl

local RANGE    = 600    
 
 
 
local CANVAS_H = 72
local PAD      = MRP.Space.XS

 
local JAR_GRAMS = 100

 
local AMBIENT, SETPOINT = 20, 60
local HEAT_TAU, COOL_TAU = 8, 40

local SLOT_START, SLOT_END = {}, {}
for i = 1, 8 do
	SLOT_START[i], SLOT_END[i] = "GetSlotStart" .. i, "GetSlotEnd" .. i
end

 
 
 

 
 
local function surfaceOf(e, d)
	local c = e.mrpSurf
	if c and c.src == d then return c.surf end

	local surf
	if d.center and d.normal and d.up and (d.w or 0) > 0 and (d.h or 0) > 0 then
		local up = d.up:GetNormalized()
		local right = up:Cross(d.normal:GetNormalized())

		 
		if right:LengthSqr() > 0.5 then
			right:Normalize()
			surf = {
				origin = d.center - right * (d.w / 2) + up * (d.h / 2),
				right = right, down = -up,
				width = d.w, height = d.h,
			}
		end
	end

	e.mrpSurf = { src = d, surf = surf or false }
	return surf or false
end

 
 
 

 
local function fit(S, text, W)
	local font = MRP.Font.HudNumber
	if S.TextW(text, font) > W - 2 * PAD then font = MRP.Font.HudValue end
	if S.TextW(text, font) > W - 2 * PAD then font = MRP.Font.HudStrong end
	return font
end

local Screens = {}







function Screens.scale(e, W, H)
	local S = MRP.Screen
	local C = MRP.Color
	local grams, tare = 0, false

	if e:GetAnimKind() == F.A_POUR then
		 
		local M = F.ManualState and F.ManualState(e) or nil
		grams = JAR_GRAMS * (M and math.min(1, M.amount or 0) or F.PourFrac(e:AnimProgress()))
	else
		local held = e:GetHeld()
		if IsValid(held) then
			if held.Kind == "powder" then grams = JAR_GRAMS else tare = true end

			 
			if tare and e:GetNW2String(F.NW_MPEND, "") ~= "" then
				grams, tare = JAR_GRAMS * math.min(1, e:GetNW2Float(F.NW_MAMT, 0)), false
			end
		end
	end

	local text = ("%.1f g"):format(grams)

	if tare then
		S.Text("TARE", MRP.Font.HudMicro, PAD, PAD, C.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	S.Text(text, fit(S, text, W), W - PAD, H / 2 + (tare and PAD / 2 or 0), C.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end





function Screens.dryer(e, W, H, now)
	local S = MRP.Screen
	local C = MRP.Color

	local soonest, firstStart, lastEnd = nil, nil, 0
	local done = false

	for i = 1, F.DryerSlots do
		local st = e:SlotState(i)
		if st == e.SLOT_RUN then
			local a, b = e[SLOT_START[i]](e), e[SLOT_END[i]](e)
			soonest = math.min(soonest or b, b)
			firstStart = math.min(firstStart or a, a)
		elseif st == e.SLOT_DONE then
			done = true
			lastEnd = math.max(lastEnd, e[SLOT_END[i]](e))
		end
	end

	 
	 
	local warm = 0
	if firstStart then warm = 1 - math.exp(-math.max(0, now - firstStart) / HEAT_TAU) end
	if lastEnd > 0 then warm = math.max(warm, math.exp(-math.max(0, now - lastEnd) / COOL_TAU)) end

	local temp = ("%d °C"):format(math.floor(AMBIENT + (SETPOINT - AMBIENT) * warm + 0.5))

	local right, col = "--:--", C.OverlayMuted
	if done then
		right, col = "PRÊT", C.Success
	elseif soonest then
		right, col = MRP.Clock(math.ceil(soonest - now)), C.OverlayText
	end

	local font = MRP.Font.HudValue
	local both = S.TextW(temp, font) + S.TextW(right, font) + 3 * PAD <= W

	if both then
		S.Text(temp, font, PAD, H / 2, C.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(right, font, W - PAD, H / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	else
		 
		S.Text(right, fit(S, right, W), W / 2, H / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 

 
function F.DrawDisplay(e)
	local page = Screens[e.Kind or ""]
	if not page or not MRP.Screen then return end

	local d = F.Display(e)
	if not d then return end

	local eye = EyePos()
	if eye:DistToSqr(e:GetPos()) > RANGE * RANGE then return end

	local surf = surfaceOf(e, d)
	if not surf then return end

	local S = MRP.Screen
	local o, ang, right, _, normal = S.Place(e, surf)

	 
	if (eye - o):Dot(normal) <= 0 then return end

	local H = CANVAS_H
	local W = H * surf.width / surf.height
	local tier = S.Resolution(e, o, right, surf.width, W)

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(e, nil, nil, tier)
		S.Rect(0, 0, W, H, MRP.Radius.XS, MRP.Color.OverlayBg)
		page(e, W, H, CurTime())
		S.End()
	cam.End3D2D()
end

