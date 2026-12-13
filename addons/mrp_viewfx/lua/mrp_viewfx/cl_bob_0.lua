-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_bob.lua





























MRP_ViewFX = MRP_ViewFX or {}

local Get = MRP_ViewFX.Get
local Pref = MRP_ViewFX.Pref
local smooth = MRP_ViewFX.Smooth

local sin, abs, max, min, sqrt, pi = math.sin, math.abs, math.max, math.min, math.sqrt, math.pi
local Clamp, Approach, AngleDifference = math.Clamp, math.Approach, math.AngleDifference

 

local AMPLITUDE = 0.3 * 7      
local MIN_FOCUS = 128          
local MAX_TURN = 2             
local AIR_SCALE = 0.2          

 

MRP_ViewFX.Bob = MRP_ViewFX.Bob or {}

local st = MRP_ViewFX.Bob

st.time = st.time or 0         
st.focus = st.focus or 512     

local function rest()
	st.focus = 512
end

 
 
local function sliding(ply)
	return isfunction(ply.IsSliding) and ply:IsSliding()
end






local function focusDistance(ply, pos, ang)
	local tr = ply:GetEyeTraceNoCursor()
	if not tr or not tr.HitPos then return nil end

	local d = tr.HitPos:Distance(pos)

	if d <= 0 then
		local ent = tr.Entity
		if not (IsValid(ent) and not ent:IsWorld()) then ent = nil end

		local tr2 = util.TraceLine({
			start = pos,
			endpos = pos + ang:Forward() * 32768,
			filter = { ply, ent },
		})

		d = tr2.HitPos:Distance(pos)
	end

	return max(d, MIN_FOCUS)
end

 

MRP_ViewFX.Layer("bob", function(ply, off, dt, active)
	if not active or not Get("bob_enabled") or not Pref("bob") or sliding(ply) then
		rest()
		return
	end

	local scale = Get("bob_intensity") * (Pref("bob_reduced") and 0.5 or 1)
	if scale <= 0 then rest() return end

	if dt <= 0 then return end

	 

	local vel = ply:GetVelocity()
	local run = max(ply:GetRunSpeed(), 1)
	local air = ply:IsFlagSet(FL_ONGROUND) and 1 or AIR_SCALE
	local frac = max(vel:Length2D() * air - vel.z * 0.5, 0) / run

	local rate = Clamp(sqrt(frac) * 1.75, 0.15, 2)

	st.time = (st.time + dt * rate * Get("bob_rate")) % 1

	 
	local keep = Lerp(MRP_ViewFX.Aiming(ply), 1, Get("bob_ads"))
	local amp = (0.15 + frac) * scale * keep * AMPLITUDE

	 

	local pos = ply:EyePos()
	local ang = ply:EyeAngles()
	ang:Normalize()

	local t = st.time + 0.5
	local d = ang:Up() * (-amp * sin(t * 4 * pi))
		+ ang:Right() * (-amp * sin(t * 2 * pi))

	 

	local focus = focusDistance(ply, pos, ang)

	if focus then
		local k = min(dt, 1 / 30) * 5
		st.focus = Approach(st.focus, focus, (focus - st.focus) * k)
	end

	local target = pos + ang:Forward() * st.focus
	local look = (target - (pos + d)):Angle()
	look:Normalize()

	 
	local fac = Clamp(1 - (abs(ang.p) / 90) ^ 3, 0, 1) * Get("bob_compensation")

	local turnY = Clamp(AngleDifference(ang.y, look.y), -MAX_TURN, MAX_TURN) * fac
	local turnP = Clamp(AngleDifference(ang.p, look.p), -MAX_TURN, MAX_TURN) * fac

	 

	 
	 
	local flat = Angle(0, ang.y, 0)

	off.up = off.up + d.z
	off.right = off.right + d:Dot(flat:Right())
	off.forward = off.forward + d:Dot(flat:Forward())

	off.p = off.p - turnP
	off.y = off.y - turnY
end)

 












local mwScale, mwFrame = 1, -1

hook.Add("MW2TFA_CameraAnimScale", "MRP_ViewFX.Bob", function(wep, ply)
	local frame = FrameNumber()
	if frame == mwFrame then return mwScale end

	mwFrame = frame

	local idle = TFA and TFA.Enum and isfunction(wep.GetStatus)
		and wep:GetStatus() == TFA.Enum.STATUS_IDLE

	local target = 1

	if idle then
		 
		target = Pref("bob") and (Get("mw_walk_cam") or 0) or 0
	end

	mwScale = smooth(mwScale, target, math.min(FrameTime(), 0.05), 8)

	return mwScale
end)

