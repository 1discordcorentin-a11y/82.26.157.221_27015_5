-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_slug/cl_init.lua
include("shared.lua")

local base = baseclass.Get("mw2tfa_bullet")

 
function ENT:DrawTracer()
	if GetViewEntity() == self:GetOwner() then
		base.DrawTracer(self)
	end
end

