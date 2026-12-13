-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/effects/mw2tfa_shelleject_comp.lua
 
AddCSLuaFile()
include("mw2tfa_shelleject.lua")

local baseInit = EFFECT.Init

function EFFECT:Init(data)
	local ent = data:GetEntity()
	local shell = IsValid(ent) and (ent.MW and ent.MW.Shell or ent.Shell) or nil

	if istable(shell) then
		self.Model = shell.Model or self.Model
		self.Force = shell.Force or self.Force
		self.Scale = shell.Scale or self.Scale
		self.Offset = shell.Offset or Vector()
		self.m_TouchSound = shell.Sound
	end

	baseInit(self, data)
end

function EFFECT:EmitSurfaceSound(tr)
	if self.m_TouchSound then
		self:EmitSound(self.m_TouchSound)
	end
end

