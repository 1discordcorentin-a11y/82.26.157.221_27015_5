-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_ammo_gmolotov.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Molotov Ammo"
ENT.Author = ""
ENT.Spawnable = true
ENT.Category = "Simple grenades ammo"

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/simpnades/w_molotov.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end
end

function ENT:Use(activator, caller)
    if not IsValid(activator) or not activator:IsPlayer() then return end

    local gaveSWEP = false
    if not activator:HasWeapon("weapon_molotovgnade") then
        activator:Give("weapon_molotovgnade")
        gaveSWEP = true
    end

    if not gaveSWEP then
        activator:GiveAmmo(1, "ammo_molotov", true)
    end

    self:EmitSound("items/ammo_pickup.wav")
    self:Remove()
end


function ENT:SpawnFunction(ply, tr)
    if not tr.Hit then return end

    local ent = ents.Create("ent_ammo_gmolotov")
    ent:SetPos(tr.HitPos + tr.HitNormal * 16)
    ent:Spawn()
    ent:Activate()
    return ent
end

