-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_plaques.lua




















MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI
local P = {}
MRP_GROWOP.Plaques = P

local NB = function() return MRP_GROWOP.NB end

 
 
 

 
 
function P.Pot(plate, Pot)
	local plante = Pot.GetPlant and Pot:GetPlant()
	local limite = zgo2.Pot.GetWaterLimit(Pot) or 1
	local eau = Pot:GetWater() or 0
	local texteEau = "Eau" .. NB() .. ": " .. MRP.Number(eau) .. NB() .. "/" .. NB() .. MRP.Number(limite)

	plate.progressLabel = nil

	if not IsValid(plante) then
		plate.icon = "layers"
		plate.title = Pot:GetHasSoil() and "Pot prêt à semer" or "Pot sans terreau"
		plate.subtitle = texteEau
		plate.tone = "default"
		plate.progress = eau / math.max(1, limite)
		return
	end

	local id = plante:GetPlantID()
	local data = zgo2.Plant.GetData(id)
	plate.icon = "sparkle"
	plate.title = data and data.name or "Plante"

	if zgo2.Plant.HarvestReady(plante) then
		local extra = CurTime() - (plante:GetGrowCompletedTime() or CurTime())
		local boost = zgo2.config.Plant.thc_bonus_boost or 10
		local duree = zgo2.config.Plant.thc_bonus_time or 300
		local thc = (data and data.weed and data.weed.thc or 0) + math.Round(math.Clamp((boost / duree) * extra, 0, boost))
		plate.tone = "success"
		plate.subtitle = U.L("Harvest Ready", "Prête à récolter") .. " - THC " .. U.Pourcent(thc)
		plate.progress = nil
		return
	end

	local temps = zgo2.Plant.GetGrowTime(id, plante) or 1
	plate.progress = (plante:GetGrowProgress() or 0) / math.max(1, temps)
	plate.progressLabel = "Croissance " .. U.Pourcent(plate.progress * 100)

	local niveau = plante:GetLightLevel()
	local besoin = (zgo2.Plant.GetWaterNeed(id) or 0) / math.max(1, temps)

	if niveau == 0 then
		plate.tone, plate.subtitle = "danger", U.L("Missing Light!", "Manque de lumière")
	elseif niveau == 3 then
		plate.tone, plate.subtitle = "warning", U.L("Wrong Color!", "Mauvaise couleur de lumière")
	elseif niveau == 2 then
		plate.tone, plate.subtitle = "danger", U.L("Overheat!", "Surchauffe")
	elseif Pot:GetIsCramped() then
		plate.tone, plate.subtitle = "warning", U.L("Is cramped!", "Trop serrée")
	elseif eau < besoin then
		plate.tone, plate.subtitle = "danger", U.L("Missing Water!", "Manque d'eau")
	else
		plate.tone, plate.subtitle = "default", texteEau
	end
end

function P.Cuve(plate, ent)
	local cap = zgo2.Watertank.GetCapacity(ent) or 1
	local eau = ent:GetWater() or 0
	plate.icon = "gauge"
	plate.title = ent.PrintName or "Cuve d'eau"
	plate.subtitle = MRP.Number(eau) .. NB() .. "/" .. NB() .. MRP.Number(cap)
	plate.progress = eau / math.max(1, cap)
	plate.tone = eau <= 0 and "warning" or "default"
end

 
local function herbe(plate, ent, vide)
	local id = ent:GetWeedID()
	if not id or id <= 0 then
		plate.title = vide
		plate.subtitle = nil
		return
	end
	plate.title = zgo2.Plant.GetName(id) or vide
	plate.subtitle = U.Grammes(ent:GetWeedAmount()) .. " - THC " .. U.Pourcent(ent:GetWeedTHC())
end

function P.Bocal(plate, ent) plate.icon = "box" herbe(plate, ent, "Bocal vide") end
function P.Sachet(plate, ent) plate.icon = "bag" herbe(plate, ent, "Sachet vide") end

function P.Bloc(plate, ent)
	plate.icon = "box"
	local id = ent:GetWeedID()
	plate.title = (id and id > 0) and (zgo2.Plant.GetName(id) or "Bloc d'herbe") or "Bloc d'herbe"
	plate.subtitle = U.Grammes(zgo2.config.Packer.Capacity)
	local p = ent.GetProgress and ent:GetProgress() or 0
	plate.progress = p > 0 and math.Clamp(p / 100, 0, 1) or nil
	plate.progressLabel = p > 0 and "Découpe" or nil
end

function P.Graines(plate, ent)
	plate.icon = "sparkle"
	plate.title = zgo2.Plant.GetName(ent:GetPlantID()) or "Graines"
	plate.subtitle = MRP.Number(ent:GetCount() or 0) .. NB() .. "graines sur" .. NB() .. (zgo2.config.Seedbox.Count or 10)
end

 
function P.Recette(plate, ent)
	plate.icon = "food"
	local recette = ent:GetEdibleID()
	plate.title = (recette and recette > 0) and (zgo2.Edible.GetName(recette) or "Préparation") or "Préparation"
	local id = ent.GetWeedID and ent:GetWeedID()
	if id and id > 0 then
		plate.subtitle = (zgo2.Plant.GetName(id) or "") .. " - " .. U.Grammes(ent:GetWeedAmount()) .. " - THC " .. U.Pourcent(ent:GetWeedTHC())
	else
		plate.subtitle = "Sans herbe"
	end
end

 
 
function P.Revendeur(plate, ent)
	plate.icon = "money"
	plate.title = ent.MRPTitre or U.L("Weed Dealer", "Revendeur")
	plate.subtitle = ent.MRPSousTitre or "Bongs, vente rapide"
end

function P.Exportateur(plate, ent)
	plate.icon = "layers"
	plate.title = ent.MRPTitre or U.L("Export Manager", "Exportateur")
	plate.subtitle = ent.MRPSousTitre or "Marchés à l'étranger"
end

function P.Carnet(plate)
	plate.icon = "calendar"
	plate.title = "Carnet de comptes"
	plate.subtitle = "Recettes et dépenses"
end

 
P.CLASSES = {
	zgo2_pot = P.Pot,
	zgo2_watertank = P.Cuve,
	zgo2_jar = P.Bocal,
	zgo2_baggy = P.Sachet,
	zgo2_weedblock = P.Bloc,
	zgo2_seed = P.Graines,
	zgo2_edible = P.Recette,
	zgo2_mixerbowl = P.Recette,
	zgo2_npc = P.Revendeur,
	zgo2_npc_export = P.Exportateur,
	zgo2_logbook = P.Carnet,
}

 
 
 

function P.Attacher(ent)
	if not IsValid(ent) or not MRP or not MRP.World then return end
	local fn = P.CLASSES[ent:GetClass()]
	if not fn then return end

	local plate = {
		title = "", icon = "info",
		update = function(plate, e)
			local ok, err = pcall(fn, plate, e)
			if not ok then plate.title, plate.subtitle = ent.PrintName or "", nil end
		end,
	}

	 
	if ent:GetClass() == "zgo2_npc" or ent:GetClass() == "zgo2_npc_export" then plate.maxDist = 260 end

	MRP.World.Attach(ent, plate)
end

hook.Add("OnEntityCreated", "MRP_GROWOP.Plaques", function(ent)
	if not MRP_GROWOP.InterfacePosee then return end
	timer.Simple(0, function() P.Attacher(ent) end)
end)

hook.Add("EntityRemoved", "MRP_GROWOP.Plaques", function(ent, fullUpdate)
	if fullUpdate then return end
	if MRP and MRP.World and P.CLASSES[ent:GetClass() or ""] then MRP.World.Detach(ent) end
end)

 
 
 

local function rien() end

function MRP_GROWOP.PoserPlaques()
	 
	zgo2.Pot.OnDraw = function(Pot) Pot:DrawModel() end
	 
	zgo2.Edible.Draw = function(Edible) Edible:DrawModel() end

	 
	zgo2.Watertank.OnDraw = rien
	zgo2.Jar.Draw = rien
	zgo2.Baggy.Draw = rien
	zgo2.Seed.Draw = rien
	zgo2.NPC.Draw = rien
	zgo2.MixerBowl.DrawInfo = rien

	 
	 
	zgo2.Weedblock.Draw = function(Weedblock)
		if (Weedblock:GetProgress() or 0) <= 0 then return end
		if Weedblock.NextSound == nil or CurTime() > Weedblock.NextSound then
			zclib.Sound.EmitFromEntity("zgo2_plant_cut", Weedblock)
			Weedblock.NextSound = CurTime() + math.Rand(0.5, 0.7)
		end
	end

	local carnet = scripted_ents.GetStored("zgo2_logbook")
	if carnet and carnet.t then
		carnet.t.Draw = function(self) self:DrawModel() end
	end

	MRP_GROWOP.InterfacePosee = true

	for classe in pairs(P.CLASSES) do
		for _, ent in ipairs(ents.FindByClass(classe)) do P.Attacher(ent) end
	end

	return true
end

