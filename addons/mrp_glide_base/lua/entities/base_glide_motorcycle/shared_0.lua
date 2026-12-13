-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide_motorcycle/shared.lua
ENT.Type = "anim"
ENT.Base = "base_glide_car"

ENT.PrintName = "Glide Motorcycle"
ENT.Author = "ModernlyRP"  
ENT.AdminOnly = false

 
ENT.VehicleType = Glide.VEHICLE_TYPE.MOTORCYCLE

ENT.MaxChassisHealth = 600

ENT.UneditableNWVars = {
    WheelRadius = true,
    SuspensionLength = true,
    PowerDistribution = true,
    ForwardTractionBias = true
}

 
function ENT:GetPlayerSitSequence( seatIndex )
    return seatIndex > 1 and "sit" or "drive_airboat"
end

if CLIENT then
    ENT.EngineSmokeMaxZVel = 20
    ENT.WheelSkidmarkScale = 0.3

     
    ENT.StartSound = "Glide.Engine.BikeStart1"
    ENT.HornSound = "glide/horns/car_horn_light_1.wav"
    ENT.ExternalGearSwitchSound = ""
    ENT.InternalGearSwitchSound = ""
end

if SERVER then
     
    ENT.ChassisMass = 300
    ENT.AngularDrag = Vector( 0, -2, -6 )  

    ENT.FallOnCollision = true
    ENT.FallWhileUnderWater = true

    ENT.SuspensionHeavySound = "Glide.Suspension.CompressBike"
    ENT.SuspensionLandFromFall = "Glide.OnLand.Bike"

    ENT.AirControlForce = Vector( 0.8, 3, 1.5 )  
    ENT.AirMaxAngularVelocity = Vector( 600, 600, 500 )  

     
    ENT.TiltForce = 550
    ENT.KeepUprightForce = 1500
    ENT.KeepUprightDrag = -3

    ENT.WheelieMaxAng = 45
    ENT.WheelieDrag = -15
    ENT.WheelieForce = 550

     
    function ENT:GetAirInputs()
        return 0, self:GetInputFloat( 1, "lean_pitch" ), -self:GetInputFloat( 1, "steer" )
    end

     
    function ENT:GetGears()
        return {
            [0] = 0,  
            [1] = 3.0,
            [2] = 1.55,
            [3] = 1.1,
            [4] = 0.9,
            [5] = 0.75,
            [6] = 0.68
        }
    end
end

