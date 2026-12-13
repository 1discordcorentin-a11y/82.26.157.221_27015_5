-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/effects/mw2tfa_rpg_explosion.lua
 
 
 
AddCSLuaFile()

game.AddParticles("particles/generic_explosions_pak.pcf")
PrecacheParticleSystem("Generic_explo_vhigh")

EFFECT.DebrisSounds = {
	[MAT_CONCRETE] = Sound("MW_Physics.Frag.Debris.Concrete"),
	[MAT_DIRT] = Sound("MW_Physics.Frag.Debris.Dirt"),
	[MAT_GLASS] = Sound("MW_Physics.Frag.Debris.Glass"),
	[MAT_TILE] = Sound("MW_Physics.Frag.Debris.Glass"),
	[MAT_GRASS] = Sound("MW_Physics.Frag.Debris.Dirt"),
	[MAT_FOLIAGE] = Sound("MW_Physics.Frag.Debris.Dirt"),
	[MAT_SLOSH] = Sound("MW_Physics.Frag.Debris.Dirt"),
	[MAT_METAL] = Sound("MW_Physics.Frag.Debris.Metal"),
	[MAT_COMPUTER] = Sound("MW_Physics.Frag.Debris.Metal"),
	[MAT_GRATE] = Sound("MW_Physics.Frag.Debris.Metal"),
	[MAT_SAND] = Sound("MW_Physics.Frag.Debris.Sand"),
	[MAT_SNOW] = Sound("MW_Physics.Frag.Debris.Sand"),
	[MAT_VENT] = Sound("MW_Physics.Frag.Debris.Metal"),
	[MAT_WOOD] = Sound("MW_Physics.Frag.Debris.Wood")
}

function EFFECT:Init(data)
	local origin, start = data:GetOrigin(), data:GetStart()
	local dir = origin - start
	if dir:LengthSqr() < 0.001 then dir = Vector(0, 0, -1) end
	dir:Normalize()

	local ent = data:GetEntity()

	local tr = util.TraceLine({
		start = start,
		endpos = start + dir * 10,
		filter = IsValid(ent) and {ent} or nil
	})

	local pos = tr.Hit and tr.HitPos or origin
	local normal = tr.Hit and tr.HitNormal or -dir

	local dlight = DynamicLight(IsValid(ent) and ent:EntIndex() or 0)

	if dlight then
		dlight.pos = pos
		dlight.r = 255
		dlight.g = 75
		dlight.b = 0
		dlight.brightness = 5
		dlight.Decay = 500
		dlight.Size = 512
		dlight.DieTime = CurTime() + 6
	end

	ParticleEffect("Generic_explo_vhigh", pos, (normal * -1):Angle() + Angle(270, 0, 0))

	util.Decal("Scorch", pos + normal, pos - normal, ent)

	local radius = data:GetRadius()
	local shakeRadius = radius * radius
	local startDist = EyePos():DistToSqr(pos) - shakeRadius
	local shakeDelta = 1 - math.min(startDist / math.max(shakeRadius, 1), 1)

	util.ScreenShake(pos, 10 * shakeDelta, 40, 1, radius)

	local ed = EffectData()
	ed:SetScale(5000)
	ed:SetOrigin(pos)
	ed:SetRadius(radius)
	ed:SetMagnitude(1000)
	util.Effect("ShakeRopes", ed)

	if tr.Hit and util.GetSurfaceData(tr.SurfaceProps) ~= nil and not tr.HitSky and not tr.HitNoDraw
		and not (IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot())) then
		sound.Play(self.DebrisSounds[tr.MatType] or self.DebrisSounds[MAT_CONCRETE], pos)
	end

	self:SetNoDraw(true)
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

