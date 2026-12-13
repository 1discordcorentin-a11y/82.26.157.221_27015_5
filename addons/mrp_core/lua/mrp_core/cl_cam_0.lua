-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_cam.lua





























MRP = MRP or {}
MRP.Cam = MRP.Cam or {}

local Cam = MRP.Cam

local Clamp = math.Clamp
local AngleDifference = math.AngleDifference

 
 
local state = nil

 
 
 

 
 
 
 
 
 
 
local function lerpAngle(t, from, to)
	return Angle(
		from.p + AngleDifference(to.p, from.p) * t,
		from.y + AngleDifference(to.y, from.y) * t,
		from.r + AngleDifference(to.r, from.r) * t
	)
end

 
local function progress()
	if not state or state.duration <= 0 then return 1 end

	local raw = Clamp((SysTime() - state.start) / state.duration, 0, 1)

	return state.ease(raw), raw
end

 
 
 

 
 
 
 
local function currentFrame()
	if not state then return nil end

	local t = progress()

	return {
		pos = LerpVector(t, state.from.pos, state.to.pos),
		ang = lerpAngle(t, state.from.ang, state.to.ang),
		fov = Lerp(t, state.from.fov, state.to.fov),
	}
end

 
 
 
 
 
 
 
 
 
function Cam.Take(opts)
	if not istable(opts) then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	 
	 
	local from = currentFrame() or {
		pos = ply:EyePos(),
		ang = ply:EyeAngles(),
		fov = opts.fov or 75,
	}

	state = {
		from = from,
		to = {
			pos = opts.pos or from.pos,
			ang = opts.ang or from.ang,
			fov = opts.fov or from.fov,
		},
		start = SysTime(),
		duration = opts.duration or MRP.Duration.Slow,
		ease = opts.ease or MRP.Ease.InOutCubic,
		drawviewer = opts.drawviewer ~= false,
		hidePlayers = opts.hidePlayers == true,
		showSelf = opts.showSelf == true,
		onRelease = opts.onRelease,
		returning = false,
	}
end

 
 
 
 
 
function Cam.MoveTo(opts)
	if not istable(opts) then return end
	if not state then return Cam.Take(opts) end

	local from = currentFrame()

	state.from = from
	state.to = {
		pos = opts.pos or state.to.pos,
		ang = opts.ang or state.to.ang,
		fov = opts.fov or state.to.fov,
	}
	state.start = SysTime()
	state.duration = opts.duration or MRP.Duration.Slow
	state.ease = opts.ease or MRP.Ease.InOutCubic
	state.returning = false
end

 
 
 
 
function Cam.Release(opts)
	if not state then return end

	opts = istable(opts) and opts or {}

	local onRelease = state.onRelease

	if opts.instant then
		state = nil
		if onRelease then onRelease() end
		if opts.onDone then opts.onDone() end

		return
	end

	state.from = currentFrame()
	state.start = SysTime()
	state.duration = opts.duration or MRP.Duration.Base
	state.ease = opts.ease or MRP.Ease.OutCubic
	state.returning = true
	state.onDone = opts.onDone
end

 
function Cam.Active()
	return state ~= nil
end

 
 
function Cam.HidesPlayers()
	return state ~= nil and state.hidePlayers == true
end

 
function Cam.Moving()
	if not state then return false end

	local _, raw = progress()

	return raw < 1
end

 
 
 

hook.Add("CalcView", "MRP.Cam", function(ply, origin, angles, fov)
	if not state then return end

	 
	 
	 
	if not IsValid(ply) or not ply:Alive() then
		local onRelease = state.onRelease
		state = nil
		if onRelease then onRelease() end

		return
	end

	local t, raw = progress()

	if state.returning then
		 
		 
		local view = {
			origin = LerpVector(t, state.from.pos, origin),
			angles = lerpAngle(t, state.from.ang, angles),
			fov = Lerp(t, state.from.fov, fov),
			drawviewer = state.drawviewer,
		}

		if raw >= 1 then
			local onRelease, onDone = state.onRelease, state.onDone
			state = nil
			if onRelease then onRelease() end
			if onDone then onDone() end

			return
		end

		return view
	end

	return {
		origin = LerpVector(t, state.from.pos, state.to.pos),
		angles = lerpAngle(t, state.from.ang, state.to.ang),
		fov = Lerp(t, state.from.fov, state.to.fov),
		drawviewer = state.drawviewer,
	}
end)

 
 
 

 
 
 
local hiddenWeapons = {}

hook.Add("PrePlayerDraw", "MRP.Cam.HidePlayers", function()
	if state and state.hidePlayers then return true end
end)

hook.Add("Think", "MRP.Cam.HidePlayers", function()
	if state and state.hidePlayers then
		for _, ply in ipairs(player.GetAll()) do
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) and not hiddenWeapons[wep] and not wep:GetNoDraw() then
				wep:SetNoDraw(true)
				hiddenWeapons[wep] = true
			end
		end
	elseif next(hiddenWeapons) then
		for wep in pairs(hiddenWeapons) do
			if IsValid(wep) then wep:SetNoDraw(false) end
		end
		hiddenWeapons = {}
	end
end)

 
 
 



































 
 
Cam.SelfKeys = Cam.SelfKeys or {}
Cam.SelfWhen = Cam.SelfWhen or {}
Cam.SelfWhenBody = Cam.SelfWhenBody or {}
Cam.SelfHidden = Cam.SelfHidden or {}

local selfKeys, selfWhen, selfHidden = Cam.SelfKeys, Cam.SelfWhen, Cam.SelfHidden
local selfWhenBody = Cam.SelfWhenBody

 
local CORPS = "corps"

 
 
function MRP.HideSelf(key, on, corps)
	if key == nil then return end
	selfKeys[key] = on and (corps and CORPS or true) or nil
end

 
 
function MRP.HideSelfWhen(key, fn, corps)
	if key == nil then return end
	selfWhen[key] = isfunction(fn) and fn or nil
	selfWhenBody[key] = (isfunction(fn) and corps) and true or nil
end

 
 
 
local selfFrame, selfValue, selfView = -1, false, false

local function computeSelfHidden()
	if state and not state.showSelf then return true, true end

	local hidden = false

	for _, v in pairs(selfKeys) do
		if v ~= CORPS then return true, true end
		hidden = true
	end

	for key, fn in pairs(selfWhen) do
		local ok, res = pcall(fn)

		if not ok then
			 
			 
			selfWhen[key] = nil
			selfWhenBody[key] = nil
			ErrorNoHalt("[mrp_core] MRP.HideSelfWhen(" .. tostring(key) .. ") : " .. tostring(res) .. "\n")
		elseif res then
			if not selfWhenBody[key] then return true, true end
			hidden = true
		end
	end

	return hidden, false
end

local function refreshSelf()
	local frame = FrameNumber()

	if frame ~= selfFrame then
		selfFrame = frame
		selfValue, selfView = computeSelfHidden()
	end
end

 
function MRP.SelfHidden()
	refreshSelf()
	return selfValue
end

 
function MRP.SelfViewHidden()
	refreshSelf()
	return selfView
end

hook.Add("PrePlayerDraw", "MRP.HideSelf", function(ply)
	if ply == LocalPlayer() and MRP.SelfHidden() then return true end
end)

hook.Add("PreDrawViewModel", "MRP.HideSelf", function()
	if MRP.SelfViewHidden() then return true end
end)

hook.Add("PreDrawPlayerHands", "MRP.HideSelf", function()
	if MRP.SelfViewHidden() then return true end
end)

hook.Add("HUDShouldDraw", "MRP.HideSelf", function(name)
	if name == "CHudCrosshair" and MRP.SelfViewHidden() then return false end
end)

 
 
 
 
 
 
local function isView(ply, ent)
	if ent == ply:GetHands() then return true end

	for i = 0, 2 do
		if ent == ply:GetViewModel(i) then return true end
	end

	return false
end

local function hideAttached(ply, keepView)
	local function hide(ent)
		if not IsValid(ent) then return end
		if keepView and isView(ply, ent) then return end

		if not selfHidden[ent] then
			if ent:GetNoDraw() then return end
			selfHidden[ent] = true
		end

		if not ent:GetNoDraw() then ent:SetNoDraw(true) end
	end

	 
	if keepView then
		for ent in pairs(selfHidden) do
			if IsValid(ent) and isView(ply, ent) then
				ent:SetNoDraw(false)
				selfHidden[ent] = nil
			end
		end
	end

	for _, child in ipairs(ply:GetChildren()) do hide(child) end
	hide(ply:GetActiveWeapon())
end

local nextScan = 0

hook.Add("Think", "MRP.HideSelf", function()
	local ply = LocalPlayer()

	if IsValid(ply) and MRP.SelfHidden() then
		 
		 
		local now = RealTime()

		if not next(selfHidden) or now >= nextScan then
			nextScan = now + 0.1
			hideAttached(ply, not MRP.SelfViewHidden())
		end
	elseif next(selfHidden) then
		for ent in pairs(selfHidden) do
			if IsValid(ent) then ent:SetNoDraw(false) end
		end

		table.Empty(selfHidden)
	end
end)

