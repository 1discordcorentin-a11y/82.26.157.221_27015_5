-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_booth.lua








































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.BoothClass = "mrp_tuning_booth"
 
T.BoothModel = "models/modernlyrp/tuning/cabine_peinture_01.mdl"

if SERVER then util.PrecacheModel(T.BoothModel) end

T.BoothAnchors = {
	innerMin = Vector(-332, -142, 0),
	innerMax = Vector(332, 142, 248),
	hoseOut = Vector(-172.8, 145.7, 144),      
	hoseDir = Vector(0, 0, -1),
	controlBox = Vector(-136.667, 163, 137),   
	compressor = Vector(-157, 188.85, 51.75),  
	lamp = Vector(-127.33, 199.027, 58.19),    
	lampNormal = Vector(0, 1, 0),
	light = Vector(0, 0, 200),                 
}

T.BoothConfig = {
	 
	UseReach = 130,
	 
	 
	AirMargin = 120,
	 
	 
	IdleOff = 300,
	 
	 
	CarSlackZ = 24,
}

 
 
 

if false and MRP.Settings then
	MRP.Settings.Register("mrp_tuning", {
		key = "garage_booth_required", type = "bool", default = true,
		label = "La carrosserie exige une cabine de peinture",
		help = "Un devis de carrosserie ne s'envoie et ne se peint que voiture dans une cabine de peinture posée "
			.. "(celle de n'importe quel mécanicien). Décoché : partout, pour une carte sans la place "
			.. "(décochez aussi « Le pistolet à peinture exige un compresseur »).",
	})
end

 
 
 
function T.BoothRequired()
	return false
end

 
 
 

function T.IsBooth(ent)
	return IsValid(ent) and ent:GetClass() == T.BoothClass
end






local list, nextScan = {}, 0

function T.Booths()
	local now = CurTime()

	if now >= nextScan or now < nextScan - 1 then
		nextScan = now + 0.5
		list = MRP.EntsOfClass(T.BoothClass)
	end

	return list
end

 
 
function T.BoothContains(booth, pos, margin, slackZ)
	local A = T.BoothAnchors
	local lp = booth:WorldToLocal(pos)
	local m = margin or 0

	return lp.x >= A.innerMin.x - m and lp.x <= A.innerMax.x + m
		and lp.y >= A.innerMin.y - m and lp.y <= A.innerMax.y + m
		and lp.z >= A.innerMin.z - (slackZ or 0) - 8 and lp.z <= A.innerMax.z + m
end

 
 
 
function T.BoothFor(car)
	if not IsValid(car) then return nil end

	local c = car:WorldSpaceCenter()

	for _, b in ipairs(T.Booths()) do
		if IsValid(b) and T.BoothContains(b, c, 0, T.BoothConfig.CarSlackZ) then return b end
	end

	return nil
end

 
function T.BoothAround(booth, ply)
	return T.BoothContains(booth, ply:GetPos(), T.BoothConfig.AirMargin, 0)
end

 
function T.BoothControls(booth)
	local A = T.BoothAnchors

	return booth:LocalToWorld(A.controlBox), booth:LocalToWorld(A.compressor)
end

 
function T.BoothAtControls(booth, ply)
	local eye = ply:GetShootPos()
	local box, cmp = T.BoothControls(booth)
	local r2 = T.BoothConfig.UseReach ^ 2

	return eye:DistToSqr(box) <= r2 or eye:DistToSqr(cmp) <= r2 * 1.4
end

 
 
 

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cabine de peinture"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
 
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	 
	self:NetworkVar("Bool", 0, "On")
	self:NetworkVar("Float", 0, "OnSince")
	self:NetworkVar("Float", 1, "OffSince")
end

function ENT:Initialize()
	self:SetModel(T.BoothModel)

	if SERVER then
		if T.BoothInitServer then T.BoothInitServer(self) end
	end
end

if SERVER then
	function ENT:Use(activator)
		if T.BoothUse then T.BoothUse(self, activator) end
	end

	function ENT:OnRemove()
		if T.BoothRemoved then T.BoothRemoved(self) end
	end
else
	function ENT:Draw(flags)
		self:DrawModel(flags)
	end

	function ENT:DrawTranslucent(flags)
		self:DrawModel(flags)

		if T.BoothDrawLamp then T.BoothDrawLamp(self) end
	end
end

scripted_ents.Register(ENT, T.BoothClass)

