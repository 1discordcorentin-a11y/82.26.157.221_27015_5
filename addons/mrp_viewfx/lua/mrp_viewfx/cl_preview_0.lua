-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_preview.lua

















MRP_ViewFX = MRP_ViewFX or {}

local DELAY = 0.5

 
local function around(forward, right, up)
	local me = LocalPlayer()
	local flat = Angle(0, me:EyeAngles().y, 0)

	return me:EyePos() + flat:Forward() * forward + flat:Right() * right + Vector(0, 0, up or 0)
end

local TRIALS = {
	 
	coup = function()
		MRP_ViewFX.PlayHit(around(0, 400), 25, false, true)
	end,

	 
	explosion = function()
		MRP_ViewFX.PlayHit(around(300, 0), 80, true, true)
	end,

	 
	frolement = function()
		MRP_ViewFX.PlayNear(around(30, -20), 0.7, true)
	end,

	 
	 
	rafale = function()
		for i = 0, 7 do
			timer.Simple(i * 0.08, function()
				if not IsValid(LocalPlayer()) then return end

				local side = (i % 2 == 0) and 1 or -1
				MRP_ViewFX.PlayNear(around(40, side * math.Rand(15, 45), math.Rand(-10, 10)), math.Rand(0.4, 0.9), true)
			end)
		end
	end,

	 
	salve = function()
		MRP_ViewFX.Fire.previewUntil = CurTime() + 3
	end,

	 
	kill = function()
		MRP_ViewFX.PlayKill({ { "Triple kill", "record" }, { "Headshot", "ko" }, { "Revanche", "ok" } }, true)
	end,

	 
	sante = function()
		MRP_ViewFX.Health.previewUntil = CurTime() + 4
	end,
}

 
 
function MRP_ViewFX.Preview(name)
	local fn = TRIALS[name]
	if not fn then return false end

	timer.Simple(DELAY, function()
		local me = LocalPlayer()
		if IsValid(me) and me:Alive() then fn() end
	end)

	return true
end

concommand.Add("mrp_viewfx_essai", function(_, _, args)
	if not MRP_ViewFX.Preview(args[1] or "") then
		MsgN("mrp_viewfx_essai coup | explosion | frolement | rafale | salve | kill | sante")
	end
end, function(cmd)
	local out = {}

	for name in SortedPairs(TRIALS) do out[#out + 1] = cmd .. " " .. name end

	return out
end, "Joue un effet de camera sur votre ecran, pour le regler")

