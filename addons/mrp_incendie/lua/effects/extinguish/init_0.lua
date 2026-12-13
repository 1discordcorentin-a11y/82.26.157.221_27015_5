-- oink.industries
-- lua source: addons/mrp_incendie/lua/effects/extinguish/init.lua





function EFFECT:Init(data)
	local ply = data:GetEntity()
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end

	local hose = data:GetFlags() == 1
	local pos = self:GetTracerShootPos(data:GetOrigin(), ply:GetActiveWeapon(), data:GetAttachment())
	local emitter = ParticleEmitter(pos)

	for _ = 1, 10 do
		local p = emitter:Add(hose and "effects/splash1" or "effects/extinguisher", pos)

		if p then
			p:SetVelocity(ply:GetAimVector() * (hose and 1000 or 500))
			p:SetDieTime(1)
			p:SetStartAlpha(0)
			p:SetEndAlpha(100)
			p:SetStartSize(hose and 10 or 5)
			p:SetEndSize(hose and 50 or 40)
			p:SetRoll(math.Rand(0, 10))
			p:SetRollDelta(math.Rand(-0.2, 0.2))
		end
	end

	emitter:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

