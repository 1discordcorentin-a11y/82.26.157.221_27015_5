-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_packer/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
	zgo2.Packer.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Draw()
	self:DrawModel()
	zgo2.Packer.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
	zgo2.Packer.OnThink(self)
	self:SetNextClientThink(CurTime())
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:OnRemove()
	zgo2.Packer.OnRemove(self)
end

