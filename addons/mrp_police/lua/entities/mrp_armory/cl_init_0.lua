-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_armory/cl_init.lua
include("shared.lua")







local function subtitle(ent)
	local state = ent:GetState()

	if state == ent.STATE_HOLDUP then return "Tenu en joue", "danger" end

	if state == ent.STATE_FORCED then
		local left = math.max(0, math.ceil(ent:GetStateUntil() - CurTime()))
		return ("Réserve ouverte, encore %s"):format(MRP.FormatDuration(left)), "danger"
	end

	local ply = LocalPlayer()
	local A = MRP_Armory

	 
	 
	local dedie = A and A.Booted and A.Profiles and A.Profiles[A.ProfileOf(ent)]
	if dedie then
		if A.CanUseArmory(ply, ent) then return "Appuyez sur utiliser", "default" end

		return (string.gsub(dedie.refus, "%.$", "")), "default"
	end

	if A and A.Booted and A.IsPolice(ply) then
		return A.AlertActive() and "Code rouge : armes lourdes disponibles" or "Appuyez sur utiliser", A.AlertActive() and "warning" or "default"
	end

	return "Accès réservé à la police", "default"
end

function ENT:Initialize()
	if not MRP or not MRP.World then return end

	MRP.World.Attach(self, {
		icon = "shield",
		offset = 6,
		maxDist = 220,
		update = function(plate, ent)
			plate.title = ent:GetLabel()
			plate.subtitle, plate.tone = subtitle(ent)

			if ent:GetState() == ent.STATE_HOLDUP then
				local total = math.max(0.1, ent:GetStateUntil() - ent:GetStateStart())
				plate.progress = math.Clamp((CurTime() - ent:GetStateStart()) / total, 0, 1)
			else
				plate.progress = nil
			end
		end,
	})
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end

