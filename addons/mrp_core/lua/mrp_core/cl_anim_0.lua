-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_anim.lua















local exp, sin, cos, pi, abs = math.exp, math.sin, math.cos, math.pi, math.abs
local Clamp = math.Clamp

 
 
 

MRP.Ease = {
	Linear = function(t) return t end,

	InQuad  = function(t) return t * t end,
	OutQuad = function(t) return 1 - (1 - t) * (1 - t) end,
	InOutQuad = function(t)
		return t < 0.5 and 2 * t * t or 1 - ((-2 * t + 2) ^ 2) / 2
	end,

	OutCubic = function(t) return 1 - (1 - t) ^ 3 end,
	InOutCubic = function(t)
		return t < 0.5 and 4 * t * t * t or 1 - ((-2 * t + 2) ^ 3) / 2
	end,

	OutQuart = function(t) return 1 - (1 - t) ^ 4 end,

	 
	 
	OutExpo = function(t)
		return t >= 1 and 1 or 1 - 2 ^ (-10 * t)
	end,

	 
	OutBack = function(t)
		local c1, c3 = 1.70158, 2.70158
		return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
	end,

	InOutBack = function(t)
		local c2 = 2.5949095

		return t < 0.5
			and ((2 * t) ^ 2 * ((c2 + 1) * 2 * t - c2)) / 2
			or ((2 * t - 2) ^ 2 * ((c2 + 1) * (t * 2 - 2) + c2) + 2) / 2
	end,

	 
	OutElastic = function(t)
		if t == 0 or t == 1 then return t end
		return 2 ^ (-10 * t) * sin((t * 10 - 0.75) * (2 * pi / 3)) + 1
	end,
}

 
 
 

 
 
 
 
 
function MRP.Approach(current, target, speed)
	local diff = target - current
	if abs(diff) < 0.0005 then return target end

	return current + diff * (1 - exp(-(speed or MRP.Speed.Base) * FrameTime()))
end

 
 
 
 
 
 
 
 
 
 
function MRP.Motion(panel, key, target, speed)
	local store = panel.MRPMotion

	if not store then
		store = {}
		panel.MRPMotion = store
	end

	local current = store[key]

	if current == nil then
		store[key] = target
		return target
	end

	current = MRP.Approach(current, target, speed)
	store[key] = current

	return current
end

 
 
 
 
 
 
 
function MRP.MotionHover(panel, key, on, speed)
	if not on then
		MRP.MotionSet(panel, key, 0)
		return 0
	end

	return MRP.Motion(panel, key, 1, speed)
end

 
function MRP.MotionSet(panel, key, value)
	panel.MRPMotion = panel.MRPMotion or {}
	panel.MRPMotion[key] = value
end

 
 
function MRP.MotionColor(panel, key, from, to, active, speed)
	return MRP.Mix(from, to, MRP.Motion(panel, key, active and 1 or 0, speed))
end

 
 
 

local tweens = {}
local tweenCount = 0

 
 
 
 
 
 
 
 
 
function MRP.Tween(duration, ease, onUpdate, onDone, panel, delay)
	local t = {
		start = SysTime() + (delay or 0),
		duration = duration,
		ease = ease or MRP.Ease.OutCubic,
		update = onUpdate,
		done = onDone,
		panel = panel,
	}

	tweenCount = tweenCount + 1
	tweens[t] = true

	return t
end

 
function MRP.TweenCancel(handle)
	if tweens[handle] then
		tweens[handle] = nil
		tweenCount = tweenCount - 1
	end
end

hook.Add("Think", "MRP.Tweens", function()
	if tweenCount == 0 then return end

	local now = SysTime()

	for t in pairs(tweens) do
		if t.panel and not IsValid(t.panel) then
			tweens[t] = nil
			tweenCount = tweenCount - 1
		elseif now >= t.start then
			local progress = Clamp((now - t.start) / t.duration, 0, 1)

			t.update(t.ease(progress), progress)

			if progress >= 1 then
				tweens[t] = nil
				tweenCount = tweenCount - 1

				if t.done then t.done() end
			end
		end
	end
end)

 
 
 
 
 
 
 
 
 
function MRP.StaggerIn(panels, step, duration)
	step = step or 0.035
	duration = duration or MRP.Duration.Base

	local maxDelay = 0.3

	for i, panel in ipairs(panels) do
		if IsValid(panel) then
			panel:SetAlpha(0)

			MRP.Tween(duration, MRP.Ease.OutCubic, function(v)
				if IsValid(panel) then panel:SetAlpha(v * 255) end
			end, nil, panel, math.min((i - 1) * step, maxDelay))
		end
	end
end

 
 
 

local PANEL_META = FindMetaTable("Panel")

 
function PANEL_META:MRPFadeIn(duration, ease)
	self:SetAlpha(0)

	MRP.Tween(duration or MRP.Duration.Base, ease or MRP.Ease.OutCubic, function(v)
		if IsValid(self) then self:SetAlpha(v * 255) end
	end, nil, self)

	return self
end

 
function PANEL_META:MRPFadeOut(duration, onDone)
	local from = self:GetAlpha()

	MRP.Tween(duration or MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(self) then self:SetAlpha(from * (1 - v)) end
	end, function()
		if IsValid(self) then self:Remove() end
		if onDone then onDone() end
	end, self)

	return self
end

