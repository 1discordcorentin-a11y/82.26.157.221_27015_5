-- oink.industries
-- lua source: addons/mrp_incendie/lua/mrp_incendie/sh_core.lua







local I = MRP_Incendie

 
 
function I.IsPompier(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end

	local job = ply:getJobTable()
	return job ~= nil and I.JobSet()[string.lower(job.command or "")] == true
end

 
function I.IsEngine(ent)
	return IsValid(ent) and I.EngineSet()[string.lower(ent:GetClass())] == true
end

 
function I.Water(ent)
	return IsValid(ent) and ent:GetNW2Float("mrpIncendieEau", 1) or 0
end

function I.SprayEffect(ply, hose)
	if CLIENT and not IsFirstTimePredicted() then return end

	local fx = EffectData()
	fx:SetEntity(ply)
	fx:SetAttachment(1)
	fx:SetOrigin(ply:GetShootPos())
	fx:SetNormal(ply:GetAimVector())
	fx:SetFlags(hose and 1 or 0)
	util.Effect("extinguish", fx)
end

 
local PLAYER = FindMetaTable("Player")
function PLAYER:IsFireFighter() return I.IsPompier(self) end

local ENTITY = FindMetaTable("Entity")
function ENTITY:IsFireTruck() return I.IsEngine(self) end








local function unfiltered(ply, fn)
	if SuppressHostEvents and IsValid(ply) and ply:IsPlayer() then
		SuppressHostEvents(NULL)
		fn()
		SuppressHostEvents(ply)
	else
		fn()
	end
end

 
function I.ToolSound(wep, key, level)
	if CLIENT or not IsValid(wep) then return end
	unfiltered(wep:GetOwner(), function() wep:EmitSound(I.Sound(key), level or 75) end)
end

 
function I.LoopStart(wep, key, startKey)
	if CLIENT or wep.mrpLoopOn then return end
	wep.mrpLoopOn = true

	unfiltered(wep:GetOwner(), function()
		if startKey then wep:EmitSound(I.Sound(startKey), 75) end
		if not wep.mrpLoop then wep.mrpLoop = CreateSound(wep, I.Sound(key)) end
		wep.mrpLoop:PlayEx(0.8, 100)
	end)
end

function I.LoopStop(wep, stopKey)
	if CLIENT or not wep.mrpLoopOn then return end
	wep.mrpLoopOn = false

	unfiltered(wep:GetOwner(), function()
		if wep.mrpLoop then wep.mrpLoop:Stop() end
		if stopKey then wep:EmitSound(I.Sound(stopKey), 75) end
	end)
end

