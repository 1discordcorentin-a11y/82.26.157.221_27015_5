-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_oven/cl_init.lua





include("shared.lua")

function ENT:Initialize()
	zgo2.Oven.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Draw()
	self:DrawModel()
	zgo2.Oven.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
	zgo2.Oven.Think(self)
	self:SetNextClientThink(CurTime())
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:OnRemove()
	zgo2.Oven.OnRemove(self)
end

