-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_hitbox.lua











local M = MRP_Combat

local function animated(ply)
	return ply:Alive() and not ply:GetNoDraw() and not M.KnockedOut(ply)
		and M.BuildLayers(ply, CurTime()) ~= nil
end

hook.Add("PostEntityFireBullets", "MRP_Combat.Hitbox", function(ent, data)
	local tr = data and data.Trace
	local v = tr and tr.Entity
	if not (IsValid(v) and v:IsPlayer()) or v == LocalPlayer() then return end

	local att = IsValid(data.Attacker) and data.Attacker or ent
	if att ~= LocalPlayer() then return end
	if not animated(v) then return end

	local w = ent:IsPlayer() and ent:GetActiveWeapon() or ent
	if IsFirstTimePredicted() and IsValid(w) and w.MW_FireTracer then w:MW_FireTracer(tr.HitPos) end

	return false
end, HOOK_LOW)

