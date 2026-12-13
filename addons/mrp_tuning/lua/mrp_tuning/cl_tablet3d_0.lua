-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_tablet3d.lua







































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.Tablet3D = T.Tablet3D or {}

local R = T.Tablet3D

local CLASSIC = CreateClientConVar("mrp_tuning_tablet_classic", "0", true, false,
	"Tablette d'atelier : 1 pour l'ancienne fenêtre en bas de l'écran, 0 pour l'interface sur la tablette levée", 0, 1)
local SIZE = CreateClientConVar("mrp_tuning_tablet_size", "46", true, false,
	"Tablette d'atelier levée : hauteur de l'écran de la tablette, en % de la hauteur de l'écran", 30, 60)
local FIT = CreateClientConVar("mrp_tuning_tablet_fit", "100", true, false,
	"Tablette d'atelier levée : recalage de l'interface sur la dalle, en % (100 : aucun)", 80, 125)

local RAISE_TIME = 0.26     
local MEASURE_EVERY = 0.25  
local MAX_TRIES = 12        
local MAX_BAD = 20          

 
 
local FACE = Angle(-90, 0, 0)

 
 
local BODY_H, BODY_W = 7.3071, 10.6929

local frac = 0              
local stepFrame = -1
local stepAt = 0

local dist, up, left        
local guessKey              
local tries = 0

local rect = { x = 0, y = 0, w = 0, h = 0 }
local rectOk = false
local bad = 0
local drawnAt = 0
local nextMeasure = 0

 
local raisedPos = Vector()
local cornerBR = Vector()

 
 
 
local invFor, invFor2, invPos, invAng

 
function R.Enabled()
	return not CLASSIC:GetBool() and not R.failed
end





local function target()
	local sw, sh = ScrW(), ScrH()
	local sc = T.TabletScreen
	local margin = math.floor(sh * 0.012)

	local h = sh * math.Clamp(SIZE:GetFloat(), 30, 60) / 100
	local w = h * sc.w / sc.h

	 
	local maxW = (sw - margin * 2) * sc.w / BODY_W

	if w > maxW then
		w = maxW
		h = w * sc.h / sc.w
	end

	 
	local cy = sh - margin - BODY_H * (h / sc.h) / 2

	return sw / 2, cy, w, h
end






local function ensureGuess()
	local key = ("%dx%d:%d"):format(ScrW(), ScrH(), math.floor(SIZE:GetFloat() * 10))
	if key == guessKey and dist then return end

	guessKey = key

	local sc = T.TabletScreen
	local _, cy, _, h = target()
	local ppu = h / sc.h    
	local tanV = math.tan(math.rad(62) / 2) * 0.75

	dist = math.Clamp(ScrH() / 2 / (tanV * ppu) + sc.tl.z, 5, 60)
	up = (ScrH() / 2 - cy) / ppu
	left = 0
	tries = 0
	rectOk = false
	nextMeasure = 0
end

 
 
 
 
function R.Step()
	local frame = FrameNumber()
	if frame == stepFrame then return frac end

	local now = RealTime()
	local dt = math.Clamp(now - stepAt, 0, 0.1)

	stepFrame = frame
	stepAt = now

	local want = R.Enabled() and isfunction(T.TabletOnModel) and T.TabletOnModel()

	frac = math.Approach(frac, want and 1 or 0, dt / RAISE_TIME)

	return frac
end

function R.Frac()
	return frac
end

 
function R.Reset()
	if not (isfunction(T.TabletOnModel) and T.TabletOnModel()) then frac = 0 end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function R.Pose(vmPos, vmAng)
	local tune = T.TabletTune.vm

	if frac <= 0 then
		local p, a = LocalToWorld(tune.pos, tune.ang, vmPos, vmAng)

		return p, a, vmPos, vmAng
	end

	ensureGuess()
	raisedPos:SetUnpacked(dist, left, up)

	local fp, fa, lp, la

	if frac >= 1 then
		fp, fa, lp, la = EyePos(), EyeAngles(), raisedPos, FACE
	else
		local e = frac * frac * (3 - 2 * frac)

		fp, fa = LerpVector(e, vmPos, EyePos()), LerpAngle(e, vmAng, EyeAngles())
		lp, la = LerpVector(e, tune.pos, raisedPos), LerpAngle(e, tune.ang, FACE)
	end

	local tp, ta = LocalToWorld(lp, la, fp, fa)

	 
	if invAng == nil or not rawequal(invFor, tune.pos) or not rawequal(invFor2, tune.ang) then
		invFor, invFor2 = tune.pos, tune.ang
		invPos, invAng = WorldToLocal(vector_origin, angle_zero, tune.pos, tune.ang)
	end

	local bp, ba = LocalToWorld(invPos, invAng, tp, ta)

	return tp, ta, bp, ba
end

 
 
 
 
function R.Measure(pos, ang)
	local now = RealTime()

	drawnAt = now

	if not dist then return end
	if rectOk and now < nextMeasure then return end

	nextMeasure = now + MEASURE_EVERY

	local sc = T.TabletScreen

	 
	 
	cornerBR:SetUnpacked(sc.tl.x - sc.h, sc.tl.y - sc.w, sc.tl.z)

	local a = LocalToWorld(sc.tl, angle_zero, pos, ang):ToScreen()
	local b = LocalToWorld(cornerBR, angle_zero, pos, ang):ToScreen()

	local sw, sh = ScrW(), ScrH()
	local mw, mh = b.x - a.x, b.y - a.y

	local sane = a.visible ~= false and b.visible ~= false
		and mw > 64 and mh > 40
		and math.abs(mw / mh - sc.w / sc.h) < 0.08
		and a.x > -sw * 0.25 and b.x < sw * 1.25
		and a.y > -sh * 0.25 and b.y < sh * 1.25

	if not sane then
		bad = bad + 1
		rectOk = false

		 
		if bad >= MAX_BAD then R.failed = true end

		return
	end

	bad = 0

	local tcx, tcy, _, th = target()
	local mcx, mcy = (a.x + b.x) / 2, (a.y + b.y) / 2
	local ppu = mh / sc.h

	 
	 
	if tries < MAX_TRIES then
		if math.abs(mh - th) > 1 then
			local d = math.Clamp(dist * mh / th, 5, 60)

			if d ~= dist then
				tries = tries + 1
				dist = d
				rectOk = false

				return
			end
		elseif math.abs(mcy - tcy) > 1 or math.abs(mcx - tcx) > 1 then
			tries = tries + 1
			up = up + (mcy - tcy) / ppu
			left = left + (mcx - tcx) / ppu
			rectOk = false

			return
		end
	end

	rect.x, rect.y = math.floor(a.x + 0.5), math.floor(a.y + 0.5)
	rect.w, rect.h = math.floor(mw + 0.5), math.floor(mh + 0.5)
	rectOk = true
end

 
 
 
 
 
function R.Rect()
	if frac < 1 or not rectOk then return nil end

	local k = math.Clamp(FIT:GetFloat(), 80, 125) / 100

	if k == 1 then return rect.x, rect.y, rect.w, rect.h end

	local cx, cy = ScrW() / 2, ScrH() / 2

	return math.floor(cx + (rect.x - cx) * k + 0.5), math.floor(cy + (rect.y - cy) * k + 0.5),
		math.floor(rect.w * k + 0.5), math.floor(rect.h * k + 0.5)
end

 
function R.Alive()
	return RealTime() - drawnAt < 0.5
end

 
local function reset()
	guessKey = nil
	rectOk = false
end

cvars.AddChangeCallback("mrp_tuning_tablet_size", reset, "mrp_tuning.Tablet3D")

 
cvars.AddChangeCallback("mrp_tuning_tablet_classic", function()
	R.failed = nil
	bad = 0
	reset()
end, "mrp_tuning.Tablet3D")

