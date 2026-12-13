-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/cl_context.lua











local L = MRP_Legiste

local function indiceProche(ply, rayon)
	for _, e in ipairs(ents.FindInSphere(ply:GetPos(), rayon)) do
		if e:GetClass() == "mrp_legiste_indice" or e:GetClass() == "mrp_legiste_scene" then return e end
	end
end

local function envoyer(quoi)
	net.Start(L.Net.Appel)
		net.WriteUInt(quoi, 2)
	net.SendToServer()
end

local function vehiculeProche(ply)
	for _, e in ipairs(ents.FindInSphere(ply:GetPos(), 260)) do
		if e.IsGlideVehicle or (e:IsVehicle() and not IsValid(e:GetParent())) then return e end
	end
end

local function fournir()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_legiste.appel", {
		label = "Appeler le légiste", icon = "phone", order = 40,
		canSee = function(ply)
			return L.Actif() and not L.EstLegiste(ply) and L.PeutAppeler(ply) and indiceProche(ply, 650) ~= nil
		end,
		run = function() envoyer(1) end,
	})

	 
	MRP_Context.Provide("mrp_legiste.housse", {
		label = "Prendre une housse", icon = "user", order = 39,
		canSee = function(ply)
			return L.Actif() and L.EstLegiste(ply) and not ply:InVehicle() and not ply:HasWeapon(L.Housse)
				and vehiculeProche(ply) ~= nil
		end,
		run = function()
			net.Start("mrp_legiste.Housse")
			net.SendToServer()
		end,
	})

	MRP_Context.Provide("mrp_legiste.ruban", {
		label = "Ruban de scène", icon = "flag", order = 41,
		canSee = function(ply)
			return L.Actif() and (L.EstLegiste(ply) or L.PeutAppeler(ply)) and indiceProche(ply, 550) ~= nil
		end,
		run = function() envoyer(2) end,
	})
end

timer.Simple(1, fournir)
fournir()

