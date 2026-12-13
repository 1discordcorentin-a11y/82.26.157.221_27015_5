-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_mixer/cl_init.lua





include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Initialize()
	zgo2.Mixer.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	zgo2.Mixer.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:Think()
	zgo2.Mixer.Think(self)
	self:SetNextClientThink(CurTime())
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

function ENT:OnRemove()
	zgo2.Mixer.OnRemove(self)
end

