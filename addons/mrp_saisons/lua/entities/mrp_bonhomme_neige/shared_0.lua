-- oink.industries
-- lua source: addons/mrp_saisons/lua/entities/mrp_bonhomme_neige/shared.lua
 
 
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bonhomme de neige"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Travail")    
	self:NetworkVar("Bool", 0, "Fini")
	self:NetworkVar("Bool", 1, "Ecrase")    
	self:NetworkVar("Float", 0, "Fonte")    
end

 
function ENT:Avancement()
	local S = MRP_Saisons
	local per = S and S.SnowmenPer and S.SnowmenPer() or 2
	local parts = S and S.SnowmanParts or {}
	local total = math.max(1, #parts * per)
	local work = self:GetTravail()

	return math.floor(work / per), math.Clamp(work / total, 0, 1), #parts
end

 
 
function ENT:TailleVoulue()
	local _, frac = self:Avancement()
	local scale = Lerp(frac, 0.55, 1)

	local melt = self:GetFonte()
	if melt > 0 then scale = scale * math.Clamp(1 - (CurTime() - melt) / 7, 0.05, 1) end

	return scale
end

 
function ENT:AppliquerMorceaux()
	local S = MRP_Saisons
	if not S or not S.SnowmanParts then return end

	local shown = self:GetEcrase() and 0 or self:Avancement()

	for i, part in ipairs(S.SnowmanParts) do
		local id = self:FindBodygroupByName(part.bg)
		if id and id >= 0 then
			local want = i <= shown and 0 or 1
			if self:GetBodygroup(id) ~= want then self:SetBodygroup(id, want) end
		end
	end
end

