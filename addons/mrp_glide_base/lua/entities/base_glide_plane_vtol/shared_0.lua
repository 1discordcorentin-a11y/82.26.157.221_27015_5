-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_plane_vtol/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide_plane"

ENT.PrintName = "Glide VTOL Plane"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true

 
ENT.VTOLTransitionTime = 4

DEFINE_BASECLASS( "base_glide_plane" )

 
function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "VerticalFlight" )
end

if SERVER then
    ENT.CollisionDamageMultiplier = 6

     
    ENT.VTOLStateSounds = {
         
        [0] = { "physics/metal/metal_barrel_impact_soft4.wav", 1.0, 40 },
        [1] = { "glide/aircraft/gear_down.wav", 0.9, 50 },
        [2] = { "physics/metal/metal_barrel_impact_soft4.wav", 0.9, 38 },
        [3] = { "glide/aircraft/gear_down.wav", 0.9, 45 }
    }

     
     
     
    ENT.HelicopterParams = {
        drag = Vector( 0.3, 0.5, 0.5 ),      
        maxForwardDrag = 200,                
        maxSideDrag = 300,                   

        turbulanceForce = 50,    
        pushUpForce = 250,       
        pitchForce = 700,        
        yawForce = 700,          
        rollForce = 700,         

        pushForwardForce = 10,   
        maxSpeed = 2000,         

        uprightForce = 1000,     
        maxPitch = 70,           
         
    }

     
    function ENT:UpdateRotorPositions( _verticalTransition ) end
end

