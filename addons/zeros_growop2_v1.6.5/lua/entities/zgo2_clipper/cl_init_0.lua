-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_clipper/cl_init.lua





include("shared.lua")

function ENT:Initialize()
	zgo2.Clipper.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Draw()
	self:DrawModel()
	zgo2.Clipper.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
	zgo2.Clipper.OnThink(self)
	self:SetNextClientThink(CurTime())
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:OnRemove()
	zgo2.Clipper.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

