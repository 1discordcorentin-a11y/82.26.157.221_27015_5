-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_compressor.lua

















































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.CompressorClass = "mrp_tuning_compressor"
 
 
T.CompressorModel = "models/modernlyrp/tuning/compresseur_01.mdl"

 
 
 
T.CompressorRange = 600

if SERVER then util.PrecacheModel(T.CompressorModel) end





T.CompressorAnchors = {
	hoseOut = Vector(-16.535, 0, 28.74),      
	hoseDir = Vector(-0.9889, 0, 0.1483),     
	lamp = Vector(10.157, 3.524, 19.921),     
	lampNormal = Vector(0, 1, 0),
}

T.CompressorConfig = {
	 
	SpinUp = 1.0,
	SpinDown = 1.6,
	 
	 
	Pmax = 8,
	FillTau = 3.5,
	LeakTau = 400,
	 
	 
	IdleOff = 300,
	 
	UseReach = 110,
}

 
 
 

function T.IsCompressor(ent)
	return IsValid(ent) and ent:GetClass() == T.CompressorClass
end

 
function T.CompressorRunning(ent)
	return T.IsCompressor(ent) and ent.GetOn ~= nil and ent:GetOn() == true
end

 
function T.CompressorRangeNow()
	local v = MRP and MRP.Settings and MRP.Settings.Get and tonumber(MRP.Settings.Get("mrp_tuning", "compressor_range"))

	if not v or v ~= v then return T.CompressorRange end

	return math.Clamp(v, 150, 2000)
end









local list, nextScan = {}, 0

function T.Compressors()
	local now = CurTime()

	if now >= nextScan or now < nextScan - 1 then
		nextScan = now + 0.5
		list = MRP.EntsOfClass(T.CompressorClass)

		for _, b in MRP.EachOfClass(T.BoothClass or "mrp_tuning_booth") do list[#list + 1] = b end
	end

	return list
end

local function isBooth(ent)
	return T.IsBooth ~= nil and T.IsBooth(ent)
end

 
 
function T.CompressorHosePos(ent)
	if isBooth(ent) then return ent:LocalToWorld(T.BoothAnchors.hoseOut) end

	return ent:LocalToWorld(T.CompressorAnchors.hoseOut)
end

 
function T.CompressorHoseDir(ent)
	local d = isBooth(ent) and T.BoothAnchors.hoseDir or T.CompressorAnchors.hoseDir

	return ent:LocalToWorld(d) - ent:GetPos()
end

 
 
 
 
 
function T.CompressorFor(ply)
	if not IsValid(ply) then return nil end

	local range = T.CompressorRangeNow()
	local best, bestD = nil, range * range
	local pos = ply:GetPos()

	for _, ent in ipairs(T.Compressors()) do
		if IsValid(ent) and ent.GetOn and ent:GetOn() and not (CLIENT and ent:IsDormant()) then
			if isBooth(ent) then
				 
				if T.BoothAround(ent, ply) then return ent end
			else
				local d = T.CompressorHosePos(ent):DistToSqr(pos)

				if d <= bestD then best, bestD = ent, d end
			end
		end
	end

	return best
end

 
 
 
function T.CompressorSpin(ent, at)
	local C = T.CompressorConfig
	at = at or CurTime()

	local on, off = ent:GetOnSince(), ent:GetOffSince()

	if ent:GetOn() then
		local k = math.Clamp((at - on) / C.SpinUp, 0, 1)

		return k * k * (3 - 2 * k)
	end

	if off <= 0 or off < on then return 0 end

	local k = 1 - math.Clamp((at - off) / C.SpinDown, 0, 1)

	return k * k
end

 
function T.CompressorPressure(ent, at)
	local C = T.CompressorConfig
	at = at or CurTime()

	local on, off = ent:GetOnSince(), ent:GetOffSince()

	if on <= 0 then return 0 end

	if ent:GetOn() then
		return C.Pmax * (1 - math.exp(-(at - on) / C.FillTau))
	end

	 
	local reached = C.Pmax * (1 - math.exp(-math.max(0, off - on) / C.FillTau))

	return reached * math.exp(-math.max(0, at - off) / C.LeakTau)
end

 
 
 

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Compresseur"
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
	self:SetModel(T.CompressorModel)

	if SERVER then
		if T.CompressorInitServer then T.CompressorInitServer(self) end
	elseif T.CompressorInitClient then
		T.CompressorInitClient(self)
	end
end

if SERVER then
	function ENT:Use(activator)
		if T.CompressorUse then T.CompressorUse(self, activator) end
	end

	function ENT:Think()
		local wait = T.CompressorThink and T.CompressorThink(self) or 2

		self:NextThink(CurTime() + wait)

		return true
	end

	function ENT:OnRemove()
		if T.CompressorRemoved then T.CompressorRemoved(self) end
	end
else
	function ENT:Draw(flags)
		if T.CompressorDraw then T.CompressorDraw(self, flags) else self:DrawModel(flags) end
	end

	function ENT:DrawTranslucent()
		if T.CompressorDrawLamp then T.CompressorDrawLamp(self) end
	end

	function ENT:OnRemove(fullUpdate)
		if T.CompressorRemovedClient then T.CompressorRemovedClient(self, fullUpdate) end
	end
end

scripted_ents.Register(ENT, T.CompressorClass)

