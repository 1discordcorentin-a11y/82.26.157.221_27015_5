-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_station/cl_init.lua
include("shared.lua")






local C = MRP_Cooking

local HEAR = 500






function ENT:Initialize()
	if self.Kind ~= "fridge" then return end

	MRP.World.Attach(self, {
		icon = "food", title = "Réfrigérateur", speed = 9, maxDist = 120,
		update = function(plate, ent)
			local n = ent:GetUnits()
			plate.subtitle = ("Stock : %d / %d produits, %s : ouvrir"):format(n, MRP_Cooking.FridgeCapacity(), MRP.Keys.Bind("+use"))
			plate.tone = n < 6 and "warning" or "default"
		end,
	})
end

local function coldMist(ent)
	local age = CurTime() - ent:GetDoorOpen()
	if ent:GetDoorOpen() <= 0 or age > 1.4 then return end

	ent.Mist = ent.Mist or ParticleEmitter(ent:GetPos())
	if (ent.mrpMistNext or 0) > CurTime() then return end
	ent.mrpMistNext = CurTime() + 0.04

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local p = ent.Mist:Add("particle/smokesprites_0001",
		ent:LocalToWorld(Vector(maxs.x + 1, math.Rand(mins.y * 0.6, maxs.y * 0.6), math.Rand(maxs.z * 0.3, maxs.z * 0.85))))
	if p then
		p:SetVelocity(ent:GetForward() * math.Rand(10, 22) + Vector(0, 0, math.Rand(-14, -4)))
		p:SetDieTime(math.Rand(1.2, 2.0))
		p:SetStartAlpha(60)
		p:SetEndAlpha(0)
		p:SetStartSize(4)
		p:SetEndSize(16)
		p:SetRoll(math.Rand(0, 360))
		p:SetColor(225, 238, 255)
	end
end

function ENT:Draw()
	self:DrawModel()
	if self.Kind == "fridge" then coldMist(self) end
	if C.DrawStationParts then C.DrawStationParts(self) end
end

 
 
 
function ENT:DrawTranslucent(flags)
	local col = self:GetColor()
	if col.a < 255 then
		self:DrawModel(flags)
		render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
		render.SetBlend(col.a / 255)
		if C.DrawStationParts then C.DrawStationParts(self) end
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
	end
	if C.DrawStationGlow then C.DrawStationGlow(self) end
	if C.DrawStation then C.DrawStation(self) end
end

 
local function sizzling(ent)
	for slot = 1, C.Slots do
		local food = ent["GetPan" .. slot](ent)
		if IsValid(food) and ent["GetTool" .. slot](ent) ~= 1 and ent["GetHeat" .. slot](ent) > 0 then return true, food end
	end
	return false
end

 
 
function C.FoodBurnt(food)
	local def = C.Foods[food:GetFoodID()]
	if def and (def.boil or (def.cook and def.cook.mode == "stir")) then return food:GetCookA() >= C.Burn end
	return math.max(food:GetCookA(), food:GetCookB()) >= C.Burn
end

local function burning(ent)
	for slot = 1, C.Slots do
		local food = ent["GetPan" .. slot](ent)
		if IsValid(food) and ent["GetTool" .. slot](ent) ~= 1 and C.FoodBurnt(food) then return food end
	end
end

local function boiling(ent)
	for slot = 1, C.Slots do
		if ent["GetTool" .. slot](ent) == 1 and ent["GetWater" .. slot](ent) >= 0.6 then return true end
	end
	return false
end

local function smoke(ent, pos, burnt, dir)
	ent.Smoke = ent.Smoke or ParticleEmitter(ent:GetPos())
	local p = ent.Smoke:Add("particle/smokesprites_0001", pos + VectorRand() * 1.5)
	if p then
		p:SetVelocity((dir or Vector(0, 0, 1)) * math.Rand(18, 32) + Vector(math.Rand(-4, 4), math.Rand(-4, 4), 0))
		p:SetDieTime(math.Rand(1.2, 2.2))
		p:SetStartAlpha(burnt and 120 or 35)
		p:SetEndAlpha(0)
		p:SetStartSize(2)
		p:SetEndSize(burnt and 18 or 10)
		p:SetRoll(math.Rand(0, 360))
		local g = burnt and 45 or 200
		p:SetColor(g, g, g)
	end
end

 
local function ovenThink(self)
	if EyePos():DistToSqr(self:GetPos()) > HEAR * HEAR then return end
	for slot, a in ipairs(C.Anchor.oven) do
		local p = self["GetPan" .. slot](self)
		if IsValid(p) and p:GetBake() >= C.Burn then
			smoke(self, self:LocalToWorld(a.hinge + Vector(0.5, 0, C.OvenDoor.height)), true, (self:GetForward() * 0.4 + Vector(0, 0, 1)):GetNormalized())
		end
	end
end

function ENT:Think()
	if self.Kind == "oven" then
		ovenThink(self)
		self:SetNextClientThink(CurTime() + 0.15)
		return true
	end

	if self.Kind ~= "stove" then
		self:SetNextClientThink(CurTime() + 1)
		return true
	end

	local near = EyePos():DistToSqr(self:GetPos()) < HEAR * HEAR

	if near and boiling(self) then
		if not self.BoilLoop then
			self.BoilLoop = CreateSound(self, C.BoilLoop)
			self.BoilLoop:SetSoundLevel(58)
			self.BoilLoop:PlayEx(0.4, 100)
		end
	elseif self.BoilLoop then
		self.BoilLoop:Stop()
		self.BoilLoop = nil
	end

	if near and sizzling(self) then
		if not self.Loop then
			self.Loop = CreateSound(self, C.SizzleLoop)
			self.Loop:SetSoundLevel(62)
			self.Loop:PlayEx(0.55, 100)
		end
	elseif self.Loop then
		self.Loop:Stop()
		self.Loop = nil
	end

	 
	 
	local food = near and (burning(self) or select(2, sizzling(self)))
	if IsValid(food) then
		smoke(self, food:GetPos(), C.FoodBurnt(food))
	end

	if near then
		for slot = 1, C.Slots do
			if self["GetTool" .. slot](self) == 1 and self["GetWater" .. slot](self) >= 1 and math.random() < 0.5 then
				smoke(self, self:LocalToWorld(C.Anchor.burners[slot] + Vector(0, 0, 3.5)), false)
			end
		end
	end

	self:SetNextClientThink(CurTime() + 0.12)
	return true
end

function ENT:OnRemove()
	if self.Kind == "fridge" then MRP.World.Detach(self) end
	if self.Mist then self.Mist:Finish() self.Mist = nil end
	if self.Loop then self.Loop:Stop() self.Loop = nil end
	if self.BoilLoop then self.BoilLoop:Stop() self.BoilLoop = nil end
	if self.Smoke then self.Smoke:Finish() self.Smoke = nil end
	C.FreeParts(self)
end

