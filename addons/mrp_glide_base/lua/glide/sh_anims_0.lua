-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_anims.lua
local IsValid = IsValid
local LocalPlayer = LocalPlayer
local NormalizeAngle = math.NormalizeAngle

hook.Add( "UpdateAnimation", "Glide.OverridePlayerAnim", function( ply )
    local vehicle = ply:GlideGetVehicle()
    if not IsValid( vehicle ) then return end
    if not vehicle.UpdatePlayerPoseParameters then return end

     
    if CLIENT then
        local parent = ply:GetParent()

        if IsValid( parent ) then
            local ang = parent:WorldToLocalAngles( ply:EyeAngles() )

             
             
            if ply ~= LocalPlayer() then
                ang = parent:WorldToLocalAngles( ang )
            end

            ang[2] = NormalizeAngle( ang[2] - 90 )

            ply:SetPoseParameter( "head_pitch", ang[1] )
            ply:SetPoseParameter( "head_yaw", ang[2] )
        end
    end

    local updated = vehicle:UpdatePlayerPoseParameters( ply )

    if updated then
        GAMEMODE:GrabEarAnimation( ply )

        if CLIENT then
            GAMEMODE:MouthMoveAnimation( ply )
        end
    end

    return false
end )

local holdTypeSequences = {
    ["pistol"] = "sit_pistol",
    ["smg"] = "sit_smg1",
    ["grenade"] = "sit_grenade",
    ["ar2"] = "sit_ar2",
    ["shotgun"] = "sit_shotgun",
    ["rpg"] = "sit_rpg",
    ["physgun"] = "sit_physgun",
    ["crossbow"] = "sit_crossbow",
    ["melee"] = "sit_melee",
    ["slam"] = "sit_slam",
    ["fist"] = "sit_fist",
    ["camera"] = "sit_camera",
    ["passive"] = "sit_passive"
}

local GetTable = FindMetaTable( "Entity" ).GetTable

hook.Add( "CalcMainActivity", "Glide.OverridePlayerActivity", function( ply )
    local vehicle = ply:GlideGetVehicle()

    local vehTbl = GetTable( vehicle )
    if not vehTbl then return end
    if not vehTbl.GetPlayerSitSequence then return end

    local plyTbl = GetTable( ply )
    if plyTbl.m_bWasNoclipping then
        plyTbl.m_bWasNoclipping = nil
        ply:AnimResetGestureSlot( 6 )  

        if CLIENT then
            ply:SetIK( true )
        end
    end

    local anim = vehicle:GetPlayerSitSequence( ply:GlideGetSeatIndex() )

    plyTbl.CalcIdeal = 47  
    plyTbl.CalcSeqOverride = ply:LookupSequence( anim )

     
    if anim == "sit" and ply:GetAllowWeaponsInVehicle() then
        local activeWep = ply:GetActiveWeapon()

        if not IsValid( activeWep ) then
            return plyTbl.CalcIdeal, plyTbl.CalcSeqOverride
        end

        local holdType = activeWep:GetHoldType()
        local sitSequence = holdTypeSequences[holdType]

         
        if sitSequence then
            local sequenceID = ply:LookupSequence( sitSequence )

            if sequenceID ~= -1 then
                plyTbl.CalcIdeal = 1970  
                plyTbl.CalcSeqOverride = sequenceID
            end
        end
    end

    return plyTbl.CalcIdeal, plyTbl.CalcSeqOverride
end )

if not CLIENT then return end

 
 
 
 
 
 
 
 
local poseBones = setmetatable( {}, { __mode = "k" } )

local function ResolvePoseBones( ply, pose )
    local byModel = poseBones[pose]

    if not byModel then
        byModel = {}
        poseBones[pose] = byModel
    end

    local model = ply:GetModel()
    local list = byModel[model]
    if list then return list end

    list = {}

    for i = 0, ply:GetBoneCount() - 1 do
        local name = ply:GetBoneName( i )

        if name and pose[name] then
            list[#list + 1] = { i, name }
        end
    end

     
    if #list > 0 then
        byModel[model] = list
    end

    return list
end











local zeroAng = Angle()

local function forget( ply, touched )
    for idx in pairs( touched.bones ) do
        ply:ManipulateBoneAngles( idx, zeroAng, false )
    end
end

function Glide.ApplyBoneManipulations( ply, pose )
    local list = ResolvePoseBones( ply, pose )

     
    if #list == 0 then return end

    local model = ply:GetModel()
    local touched = ply.GlideTouched

     
    if touched and touched.model ~= model then
        forget( ply, touched )
        touched = nil
    end

    if not touched then
        touched = { model = model, bones = {} }
        ply.GlideTouched = touched
    end

    local current = {}
    local bone

    for k = 1, #list do
        bone = list[k]
        current[bone[1]] = true
        touched.bones[bone[1]] = true
        ply:ManipulateBoneAngles( bone[1], pose[bone[2]], false )
    end

     
    for idx in pairs( touched.bones ) do
        if not current[idx] then
            ply:ManipulateBoneAngles( idx, zeroAng, false )
            touched.bones[idx] = nil
        end
    end

    ply.GlideHasPose = list
end

function Glide.ResetBoneManipulations( ply )
    local list = ply.GlideHasPose
    local touched = ply.GlideTouched

    if istable( list ) then
        for k = 1, #list do
            ply:ManipulateBoneAngles( list[k][1], zeroAng, false )
        end
    end

    if touched then forget( ply, touched ) end

    ply.GlideHasPose = nil
    ply.GlideTouched = nil
end

local ApplyBoneManipulations = Glide.ApplyBoneManipulations

hook.Add( "PrePlayerDraw", "Glide.ManipulatePlayerBones", function( ply )
    local vehicle = ply:GlideGetVehicle()

    if IsValid( vehicle ) and vehicle.GetSeatBoneManipulations then
         
         
         
         
         
         
         
         
         
        local rf = vehicle.rfMisc
        local pose

        if rf and rf.isActive then
            local ok, res = pcall( vehicle.GetSeatBoneManipulations, vehicle, ply:GlideGetSeatIndex() )

            if ok then
                pose = res
            elseif not vehicle.mrpPoseReported then
                 
                vehicle.mrpPoseReported = true
                ErrorNoHalt( ( "[mrp_glide_base] pose de %s en echec (une fois par vehicule) : %s\n" ):format( vehicle:GetClass(), tostring( res ) ) )
            end
        end

        if pose then
            ApplyBoneManipulations( ply, pose )
        elseif ply.GlideHasPose or ply.GlideTouched then
             
             
            Glide.ResetBoneManipulations( ply )
        end

    elseif ply.GlideHasPose or ply.GlideTouched then
        Glide.ResetBoneManipulations( ply )
    end
end )







if CLIENT then
    timer.Create( "Glide.ResetStalePoses", 0.5, 0, function()
        for _, ply in player.Iterator() do
            if ( ply.GlideHasPose or ply.GlideTouched ) and not IsValid( ply:GlideGetVehicle() ) then
                Glide.ResetBoneManipulations( ply )
            end
        end
    end )
end

