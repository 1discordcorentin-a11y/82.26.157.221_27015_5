-- oink.industries
-- lua source: addons/mrp_incendie/lua/effects/fire_effect/init.lua





local LIFT = Vector(0, 0, 5)

function EFFECT:Init(data)
	local pos = data:GetOrigin() - LIFT
	local open = not util.TraceLine({ start = pos, endpos = pos + Vector(0, 0, 500) }).Hit

	local emitter = ParticleEmitter(pos)
	local p = emitter:Add("effects/flame", pos)

	if p then
		 
		if open then
			p:SetVelocity(Vector(math.random(-30, -20), math.random(20, 30), math.random(0, 70)))
		else
			p:SetVelocity(Vector(math.random(-30, 30), math.random(-30, 30), math.random(0, 70)))
		end

		p:SetDieTime(math.Rand(2, 3))
		p:SetStartAlpha(230)
		p:SetEndAlpha(0)
		p:SetStartSize(math.random(70, 80))
		p:SetEndSize(10)
		p:SetRoll(math.random(0, 10))
		p:SetRollDelta(math.Rand(-0.2, 0.2))
	end

	emitter:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

