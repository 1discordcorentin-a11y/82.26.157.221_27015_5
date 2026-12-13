-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_state.lua













local P = MRP_Police

local NW_CUFFED = "MRPPol.Menotte"
local NW_ESCORT = "MRPPol.Escorte"
local NW_SINCE  = "MRPPol.Depuis"
local NW_LEADS  = "MRPPol.Escortant"    

P.NW = { Cuffed = NW_CUFFED, Escort = NW_ESCORT, Since = NW_SINCE, Leads = NW_LEADS, Fin = "MRPPol.FinPeine" }

 
 
 

 
 
 
 
 
 
 
 
 
hook.Add("MRP.Serves", "MRP_Police.Poste", function(ply, ent)
	if ent:GetClass() == "mrp_police_pc" then return P.EstAgent(ply) end
end)

function P.EstAgent(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local verdict = hook.Run("MRP.Police.EstAgent", ply)

	if verdict ~= nil then return verdict == true end

	return ply.isCP ~= nil and ply:isCP() == true
end












function P.EstMenotte(ply)
	if not IsValid(ply) or not ply:GetNW2Bool(NW_CUFFED, false) then return false end
	if CLIENT and ply ~= LocalPlayer() then
		local wep = ply:GetActiveWeapon()
		return IsValid(wep) and wep:GetClass() == P.Config.CuffedHold
	end
	return true
end

 
function P.EscorteDe(ply)
	if not P.EstMenotte(ply) then return nil end

	local officer = ply:GetNW2Entity(NW_ESCORT)

	if IsValid(officer) and officer:IsPlayer() and officer:Alive() then return officer end

	return nil
end

 
 
function P.EscorteParAgent(officer)
	if not IsValid(officer) then return nil end

	local ply = officer:GetNW2Entity(NW_LEADS)

	if IsValid(ply) and P.EstMenotte(ply) and ply:GetNW2Entity(NW_ESCORT) == officer then
		return ply
	end

	return nil
end

 
function P.VehiculeDe(ent)
	if not IsValid(ent) then return nil end
	if ent.IsGlideVehicle then return ent end

	local parent = ent:GetParent()

	if IsValid(parent) and parent.IsGlideVehicle then return parent end

	return nil
end

 
 
 

local BLOCKED = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_USE, IN_JUMP, IN_SPEED)

 
 
 
 
hook.Add("StartCommand", "MRP_Police.Cuffed", function(ply, cmd)
	if P.EstMenotte(ply) then
		cmd:RemoveKey(BLOCKED)
		return
	end

	 
	if IsValid(ply:GetNW2Entity(NW_LEADS)) then
		cmd:RemoveKey(IN_SPEED)
	end
end)

hook.Add("SetupMove", "MRP_Police.Cuffed", function(ply, mv)
	if not P.EstMenotte(ply) then return end

	mv:SetUpSpeed(0)

	local officer = P.EscorteDe(ply)

	if not officer then
		local walk = ply:GetWalkSpeed() * P.CuffedSpeed()

		mv:SetMaxClientSpeed(walk)
		mv:SetMaxSpeed(walk)
		return
	end

	 
	 
	local to = officer:GetPos() - ply:GetPos()
	to.z = 0

	local dist = to:Length()
	local gap = P.EscortGap()

	if dist <= gap then
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		return
	end

	 
	local speed = math.Clamp(officer:GetVelocity():Length2D() + (dist - gap) * 4, 60, officer:GetRunSpeed())

	mv:SetMoveAngles(Angle(0, to:Angle().y, 0))
	mv:SetForwardSpeed(speed)
	mv:SetSideSpeed(0)
	mv:SetMaxClientSpeed(speed)
	mv:SetMaxSpeed(speed)
end)

