-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/sh_state.lua







local L = MRP_Legiste
local NW = L.NW

function L.Actif() return L.Get("actif") ~= false end

 
function L.EstLegiste(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local verdict = hook.Run("MRP_Legiste.EstLegiste", ply)
	if verdict ~= nil then return verdict == true end

	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == L.JobCommand
end

 
function L.EnService(ply)
	if not L.EstLegiste(ply) or not ply:Alive() then return false end
	if MRP_Medic and MRP_Medic.IsDown and MRP_Medic.IsDown(ply) then return false end
	return true
end







hook.Add("SetupMove", "MRP_Legiste.Porte", function(ply, mv)
	if not IsValid(ply:GetNW2Entity(NW.Porte)) then return end

	local marche = ply:GetWalkSpeed()

	if mv:GetMaxClientSpeed() > marche then mv:SetMaxClientSpeed(marche) end
	if mv:GetMaxSpeed() > marche then mv:SetMaxSpeed(marche) end
end)

 
function L.PeutAppeler(ply)
	if not IsValid(ply) or not ply:Alive() then return false end
	if MRP_Police and MRP_Police.EstAgent and MRP_Police.EstAgent(ply) then return true end
	if MRP_Medic and MRP_Medic.IsMedic and MRP_Medic.IsMedic(ply) then return true end
	return false
end

 
function L.EstIndice(ent)
	return IsValid(ent) and ent:GetClass() == "mrp_legiste_indice"
end

 
function L.OutilEnMain(ply)
	local w = IsValid(ply) and ply:GetActiveWeapon()
	local c = IsValid(w) and w:GetClass()
	return c and L.Outils[c] and c or nil
end

 
function L.MalletteEnMain(ply) return L.OutilEnMain(ply) ~= nil end

 
 
 
 
function L.IndiceVise(ply, portee)
	if not IsValid(ply) then return nil end

	portee = portee or L.Portee
	local eye = ply:EyePos()
	local dir = ply:GetAimVector()
	local best, bestDot = nil, -1

	for _, ent in ipairs(ents.FindInSphere(eye, portee + 40)) do
		if L.EstIndice(ent) and L.GesteIndice(ent) then
			 
			 
			local c = ent:GetPos() + Vector(0, 0, 4)
			local to = c - eye
			local d = to:Length()

			if d <= portee then
				local dot = dir:Dot(to:GetNormalized())

				 
				local seuil = math.max(0.80, 0.97 - (portee - d) / portee * 0.15)

				if dot > seuil and dot > bestDot then
					local tr = util.TraceLine({ start = eye, endpos = c, filter = { ply, ent }, mask = MASK_SOLID_BRUSHONLY })
					if not tr.Hit then best, bestDot = ent, dot end
				end
			end
		end
	end

	return best
end

 
function L.Minuscule(texte)
	texte = tostring(texte or "")
	if texte:match("^%u%u") then return texte end
	return texte:sub(1, 1):lower() .. texte:sub(2)
end

