-- oink.industries
-- lua source: addons/mrp_trottinette/lua/entities/mrp_trottinette/shared.lua









ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"

ENT.PrintName = "Segway Ninebot MAX"
ENT.Author = "ModernlyRP"
ENT.GlideCategory = "ModernlyRP 8"  
ENT.ChassisModel = "models/modernlyrp/trottinette/ninebot_g30p.mdl"
ENT.IconOverride = "entities/mrp_trottinette.png"

ENT.MaxChassisHealth = 250

 
ENT.MRPElectric = true
ENT.MRPNoLicense = true

 
 
ENT.TrotSteerAxis = Vector( -0.24192, 0, 0.97030 )
ENT.TrotFeet = Vector( -2.0, 0, 7.72 )

DEFINE_BASECLASS( "base_glide_motorcycle" )

 
function ENT:GetPlayerSitSequence( _seatIndex )
	return "idle_all_01"
end

 
function ENT:GetFirstPersonOffset( _seatIndex, _localEyePos )
	local driver = self:GetDriver()
	local scale = IsValid( driver ) and driver:GetModelScale() or 1

	return self.TrotFeet + Vector( 3.5, 0, 64 * scale )
end

