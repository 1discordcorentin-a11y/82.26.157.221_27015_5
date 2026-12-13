-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_dryline/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
	zgo2.Dryline.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Draw()
	self:DrawModel()
end

function ENT:Think()
	zgo2.Dryline.OnThink(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:OnRemove()
	zgo2.Dryline.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

