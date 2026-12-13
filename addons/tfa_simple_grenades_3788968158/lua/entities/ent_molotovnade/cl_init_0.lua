-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_molotovnade/cl_init.lua
include("shared.lua")

 
 
function ENT:Think()
	local burnEnd = self:GetBurnEnd()
	local burning = burnEnd > CurTime()
	if not burning and burnEnd > 0 then return end

	local dl = DynamicLight(self:EntIndex())
	if dl then
		dl.pos = self:GetPos() + Vector(0, 0, 16)
		dl.r, dl.g, dl.b = 255, 120, 40
		dl.brightness = burning and 2 or 1
		dl.size = (burning and 260 or 120) + math.sin(CurTime() * 18) * 20
		dl.decay = 600
		dl.dietime = CurTime() + 0.2
	end
end

