-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/sh_vape.lua








local T = MRP_Tabac
local V = T.Vape

V.PodBase = 3.37             
V.InsertSeconds = 2.2        
V.SeatSeconds = 1.4          
V.HandScale = 0.85
V.HandFOV = 65
V.InhaleSound = "interactive_vape/inhale_contact_v34.wav"
V.InhaleContact = 0.75       
V.ButtonSeconds = 0.20

V.MouthReach = 0.8
V.MouthGrab = 0.6
V.MouthTransitionSeconds = 1.7

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * t * (t * (t * 6 - 15) + 10)
end

function V.IsWeapon(w)
	return IsValid(w) and w.MRPVape == true
end

 
function V.Level(w)
	return math.Clamp((w:GetLiquid() or 0) / T.Num("vape_capacite"), 0, 1)
end

 
function V.HandMotion(button, lift, want, dt)
	dt = math.Clamp(dt, 0, 0.1)

	if want then
		if button < 1 then button = math.min(1, button + dt / V.ButtonSeconds)
		else lift = math.min(1, lift + dt / 0.8) end
	else
		if lift > 0 then lift = math.max(0, lift - dt / 0.65)
		else button = math.max(0, button - dt / V.ButtonSeconds) end
	end

	return button, lift
end

 
function V.PodMotion(w, now)
	if not w:GetInserting() then return 0, 0, false end

	local elapsed = (now or CurTime()) - w:GetInsertAt()
	return 0.6 * (1 - ease((elapsed - 0.95) / 0.45)), 4 * (1 - ease(elapsed / 0.7)), elapsed < 1.5
end

function V.StepBob(state, speed, grounded, dt)
	dt = math.Clamp(dt, 0, 0.05)

	local target = grounded and math.Clamp(speed / 180, 0, 1.3) or 0
	state.amount = (state.amount or 0) + (target - (state.amount or 0)) * (1 - math.exp(-dt * 9))
	state.phase = (state.phase or 0) + (grounded and speed > 5 and dt * math.min(12, 7 + speed * 0.02) or 0)

	local a, t = state.amount, state.phase

	return {
		x = 0.05 * math.sin(t * 2) * a, y = 0.09 * math.sin(t) * a, z = 0.09 * (1 - math.cos(t * 2)) * a,
		pitch = 0.6 * math.sin(t * 2) * a, yaw = 0.3 * math.sin(t) * a, roll = math.sin(t) * a,
	}
end

 
 
 
function V.WorldHandsFrame(p)
	local look = p:IsPlayer() and p:EyeAngles() or p:GetAngles()
	local angles = Angle(0, look.y, 0)
	return p:GetShootPos() - Vector(0, 0, 8.95) - angles:Forward() * 7.5, angles
end

 
 
 
function V.MouthState(w, now)
	if not w.GetInMouth then return end

	local t = math.max(0, (now or CurTime()) - (w:GetMouthAt() or -100))

	if w:GetInMouth() then
		if t < V.MouthReach then return math.Clamp(t / V.MouthReach, 0, 1), false, true, 0 end

		local lower = math.Clamp((t - 1.05) / 0.65, 0, 1)
		return 1 - lower, true, lower < 1, lower
	elseif t < V.MouthTransitionSeconds then
		if t < V.MouthGrab then
			local reach = math.Clamp(t / V.MouthGrab, 0, 1)
			return reach, true, true, 1 - reach
		end

		return 1 - math.Clamp((t - V.MouthGrab) / 0.65, 0, 1), false, true, 0
	end
end

 
function V.MouthTransferBlend(w, now)
	if not w.GetInMouth then return end

	local t = (now or CurTime()) - (w:GetMouthAt() or -100)
	if w:GetInMouth() then return ease(t / V.MouthReach) end
	if t < V.MouthTransitionSeconds then return 1 - ease((t - V.MouthGrab) / 0.65) end
end

function V.MouthBusy(w)
	return w.GetMouthAt and CurTime() - (w:GetMouthAt() or -100) < V.MouthTransitionSeconds
end

function V.ActionBusy(w)
	return w:GetInserting() or V.MouthBusy(w)
end

 

 
 
 
 
function T.EnMain(p, w)
	if not IsValid(w) or p:GetActiveWeapon() ~= w then return false end
	if not p:InVehicle() then return true end

	local veh = p.GlideGetVehicle and p:GlideGetVehicle()
	return IsValid(veh)
end

 
 
 
 
function T.HorsJeu(p)
	if not p:Alive() then return true end
	return MRP_Medic ~= nil and MRP_Medic.IsDown ~= nil and MRP_Medic.IsDown(p) == true
end

 
function T.EnMainABord(p, w)
	return p:InVehicle() and T.EnMain(p, w)
end

 
function T.AMoto(p)
	local veh = p.GlideGetVehicle and p:GlideGetVehicle()
	return IsValid(veh) and veh.VehicleType == 2
end

 
 
 

 
function T.VapeALaBouche(p)
	local w = p:GetNWEntity("mrp_tabac.Vape")
	return V.IsWeapon(w) and w:GetOwner() == p and (w:GetInMouth() or V.MouthBusy(w))
end

 
 
 
function T.BouchePrise(p, w)
	local mouthVape = p:GetNWEntity("mrp_tabac.Vape")
	if mouthVape ~= w and T.VapeALaBouche(p) then return true end

	local cig = T.Cig.Class and p:GetWeapon(T.Cig.Class)
	return IsValid(cig) and cig ~= w and T.CigaretteALaBouche(p)
end

 
function T.CigaretteALaBouche(p)
	local IC = T.Cig
	local w = IC.Class and p:GetWeapon(IC.Class)
	if not IsValid(w) then return false end

	if w:GetSmokeState() == IC.DISCARD then return w:GetDiscardFromMouth() end
	return w:GetInMouth() or CurTime() - w:GetMouthAt() < IC.Transition
end

