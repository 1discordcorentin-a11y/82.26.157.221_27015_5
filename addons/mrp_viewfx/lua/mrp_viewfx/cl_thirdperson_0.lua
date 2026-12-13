-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_thirdperson.lua

































MRP_ViewFX = MRP_ViewFX or {}

local Get = MRP_ViewFX.Get
local Pref = MRP_ViewFX.Pref
local smooth = MRP_ViewFX.Smooth

local TP = MRP_ViewFX.ThirdPerson or {}
MRP_ViewFX.ThirdPerson = TP

local cvKey = CreateClientConVar("mrp_viewfx_tp_key", "0", true, false,
	"Code de la touche de vue a la troisieme personne (BUTTON_CODE, 0 = aucune)")

 

 
 
local HULL = 6

 
 
local BODY_MIN = 20

 
 
local LIFT = 34

 
local SWITCH_RATE, ADS_RATE = 10, 18

 
 
local PEEK_NEAR = 90
local PEEK_EVERY = 0.1

 
 
 
local PEEK_FAR = 1000
local PEEK_EVERY_FAR = 0.3

 
 
 
 
 
local PEEK_GRACE = 0.5

 

TP.wanted = TP.wanted or false    
TP.frac = TP.frac or 0             
TP.len = TP.len or 0               
TP.side = TP.side or 0             
TP.applied = TP.applied or -10     
TP.body = TP.body or false         

local frameStep = -1

 
 
 

local function firearm(wep)
	if not IsValid(wep) then return false end
	if wep.IsTFAWeapon or wep.MW ~= nil then return true end

	return isfunction(wep.GetMaxClip1) and wep:GetMaxClip1() > 0
end

local function aiming(ply, wep)
	if IsValid(wep) and isfunction(wep.GetIronSights) and wep:GetIronSights() then return true end

	return MRP_ViewFX.Aiming(ply) > 0.02
end

 
function TP.Allowed(ply)
	if not Get("tp_enabled") then return false end
	if not IsValid(ply) or not ply:Alive() then return false end
	if ply:InVehicle() or ply:GetObserverMode() ~= OBS_MODE_NONE then return false end
	if GetViewEntity() ~= ply then return false end

	local wep = ply:GetActiveWeapon()

	if firearm(wep) then
		local mode = Get("tp_firearm") or "ads"

		if mode == "forbid" then return false end
		if mode == "ads" and aiming(ply, wep) then return false end
	end

	return true
end

 
 
 
function TP.Step(ply)
	local frame = FrameNumber()
	if frame == frameStep then return TP.frac end

	frameStep = frame

	local dt = math.min(FrameTime(), 0.05)
	local target = (TP.wanted and TP.Allowed(ply)) and 1 or 0

	 
	local rate = (target == 0 and TP.wanted) and ADS_RATE or SWITCH_RATE

	TP.frac = smooth(TP.frac, target, dt, rate)

	if target == 0 and TP.frac < 0.01 then TP.frac = 0 end
	if target == 1 and TP.frac > 0.995 then TP.frac = 1 end

	local side = Pref("tp_left") and -1 or 1
	TP.side = smooth(TP.side, side, dt, 6)

	return TP.frac
end

 
 
 

local hullMins, hullMaxs = Vector(-HULL, -HULL, -HULL), Vector(HULL, HULL, HULL)

local trace = { mins = hullMins, maxs = hullMaxs, mask = MASK_SOLID }






local function blocks(ent)
	if not IsValid(ent) then return true end
	if ent:IsPlayer() or ent:IsWeapon() or ent:IsNPC() then return false end

	return true
end

local function cast(from, to)
	trace.start, trace.endpos, trace.filter = from, to, blocks

	return util.TraceHull(trace)
end

 
 
 
function TP.Apply(ply, eye, view)
	local frac = TP.frac
	local ang = view.angles

	local dist = Get("tp_distance")
	local up = Get("tp_up")
	local side = Get("tp_side") * TP.side

	local flat = Angle(0, ang.y, 0)
	local right = flat:Right()

	 
	local shoulderWant = eye + right * side + Vector(0, 0, up)
	local tr1 = cast(eye, shoulderWant)
	local shoulder = tr1.StartSolid and eye or tr1.HitPos

	








	local s = math.sin(math.rad(math.max(ang.p, 0)))
	local radius = (s * dist > LIFT) and LIFT / s or dist
	local want = shoulder - Angle(ang.p, ang.y, 0):Forward() * radius

	local tr2 = cast(shoulder, want)
	local full = shoulder:Distance(want)
	local allowed = tr2.StartSolid and 0 or full * tr2.Fraction

	 
	 
	local dt = math.min(FrameTime(), 0.05)

	if allowed < TP.len then
		TP.len = allowed
	else
		TP.len = smooth(TP.len, allowed, dt, 5)
	end

	local dir = full > 0.01 and (want - shoulder) / full or vector_origin
	local cam = shoulder + dir * TP.len

	view.origin = LerpVector(frac, view.origin, cam)

	TP.body = frac > 0.3 and view.origin:Distance(eye) > BODY_MIN
	TP.applied = FrameNumber()

	view.drawviewer = TP.body

	return view
end

 
function TP.Active()
	return TP.frac > 0 and FrameNumber() - TP.applied <= 1
end

 
hook.Add("ShouldDrawLocalPlayer", "MRP_ViewFX.ThirdPerson", function(ply)
	if TP.body and TP.Active() then return true end
end)

 
 
 































local GLASS = { func_breakable_surf = true, func_breakable = true }

local seen = {}      
local hidden = {}    

local losOut = {}
local los = { mask = MASK_OPAQUE, output = losOut }
local losTarget

local function losBlocks(ent)
	if not IsValid(ent) then return true end
	if ent:IsPlayer() or ent:IsWeapon() then return false end
	if GLASS[ent:GetClass()] then return false end

	 
	if IsValid(losTarget) and losTarget:InVehicle() then
		local veh = losTarget:GetVehicle()

		if ent == veh or ent == veh:GetParent() then return false end
	end

	return true
end

 
 
 
 
local filterList, filterFrame = {}, -1
local glassList, glassAt = {}, -math.huge

local function tableFilter()
	local frame = FrameNumber()
	if filterFrame == frame then return filterList end

	filterFrame = frame

	local now = RealTime()

	if now - glassAt > 5 then
		glassAt = now

		local n = 0

		for class in pairs(GLASS) do
			for _, e in MRP.EachOfClass(class) do
				n = n + 1
				glassList[n] = e
			end
		end

		for i = #glassList, n + 1, -1 do glassList[i] = nil end
	end

	local n = 0

	for _, ply in player.Iterator() do
		n = n + 1
		filterList[n] = ply
	end

	for i = 1, #glassList do
		local e = glassList[i]

		if IsValid(e) then
			n = n + 1
			filterList[n] = e
		end
	end

	for i = #filterList, n + 1, -1 do filterList[i] = nil end

	return filterList
end

 
 
local ROWS = { 0.94, 0.72, 0.45, 0.12 }
local COLS = { 0, -13, 13 }

 
local PRONE_ROWS = { 14, 6 }
local PRONE_COLS = { 0, 30, -30 }

 
local point = Vector()

local function clear(x, y, z)
	point:SetUnpacked(x, y, z)
	los.endpos = point

	util.TraceLine(los)

	return not losOut.Hit
end

local function silhouetteSeen(eye, target)
	local bx, by, bz = target:GetPos():Unpack()
	local scale = target:GetModelScale()

	if MRP_Prone and MRP_Prone.IsProne(target) then
		local yaw = math.rad(target:EyeAngles().y)
		local ax, ay = math.cos(yaw), math.sin(yaw)

		for i = 1, #PRONE_ROWS do
			local z = bz + PRONE_ROWS[i]

			for j = 1, #PRONE_COLS do
				local d = PRONE_COLS[j] * scale

				if clear(bx + ax * d, by + ay * d, z) then return true end
			end
		end

		return false
	end

	local tall = (target:Crouching() and 36 or 72) * scale

	 
	local ex, ey = eye:Unpack()
	local tx, ty = bx - ex, by - ey
	local len = math.sqrt(tx * tx + ty * ty)

	if len > 0 then tx, ty = tx / len, ty / len end

	for j = 1, #COLS do
		local c = COLS[j] * scale
		local ox, oy = -ty * c, tx * c

		for i = 1, #ROWS do
			if clear(bx + ox, by + oy, bz + tall * ROWS[i]) then return true end
		end
	end

	return false
end

local function visible(lp, target)
	local now = RealTime()
	local c = seen[target]

	if c and now < c.t then return c.ok end

	local eye = lp:EyePos()
	local d2 = eye:DistToSqr(target:WorldSpaceCenter())
	local ok = d2 < PEEK_NEAR * PEEK_NEAR

	if not ok then
		losTarget = target
		 
		los.start, los.filter = eye, target:InVehicle() and losBlocks or tableFilter()

		ok = silhouetteSeen(eye, target)

		losTarget = nil
		los.filter = nil
	end

	local last = ok and now or (c and c.last) or 0
	local shown = ok or now - last < PEEK_GRACE
	local every = d2 > PEEK_FAR * PEEK_FAR and PEEK_EVERY_FAR or PEEK_EVERY

	 
	c = c or {}
	c.ok, c.last, c.t = shown, last, now + every * (0.8 + math.random() * 0.4)
	seen[target] = c

	return shown
end

 
 
local function otherView()
	return render.GetRenderTarget() ~= nil
end

 
 
local function noop(wep, flags)
	if not otherView() then return end

	local h = hidden[wep:GetOwner()]
	if h and h.override then return h.override(wep, flags) end

	if wep.DrawWorldModel then wep:DrawWorldModel(flags) else wep:DrawModel(flags) end
end

local function hide(target)
	local h = hidden[target]
	local wep = target:GetActiveWeapon()

	if h and h.wep ~= wep and IsValid(h.wep) then
		h.wep.RenderOverride = h.override
		h = nil
	end

	if not h then
		h = { wep = wep, override = IsValid(wep) and wep.RenderOverride or nil }
		hidden[target] = h

		target:DrawShadow(false)
	end

	if IsValid(wep) then wep.RenderOverride = noop end
end

local function show(target)
	local h = hidden[target]
	if not h then return end

	hidden[target] = nil

	if IsValid(h.wep) then h.wep.RenderOverride = h.override end
	if IsValid(target) then target:DrawShadow(true) end
end

local function showAll()
	for target in pairs(hidden) do show(target) end
end

hook.Add("PrePlayerDraw", "MRP_ViewFX.AntiPeek", function(target)
	local lp = LocalPlayer()
	if target == lp then return end

	if not TP.Active() or not Get("tp_antipeek") then
		if hidden[target] then show(target) end
		return
	end

	if target:GetNoDraw() or visible(lp, target) then
		show(target)
		return
	end

	hide(target)

	if otherView() then return end

	return true
end)

 
hook.Add("Think", "MRP_ViewFX.AntiPeek", function()
	if next(hidden) == nil then return end

	if not TP.Active() or not Get("tp_antipeek") then
		showAll()
		return
	end

	for target, h in pairs(hidden) do
		if not IsValid(target) then
			if IsValid(h.wep) then h.wep.RenderOverride = h.override end
			hidden[target] = nil
		end
	end
end)

hook.Add("EntityRemoved", "MRP_ViewFX.AntiPeek", function(ent)
	seen[ent] = nil
end)

 
 
 

if MRP and MRP.Keys then
	MRP.Keys.Register({
		id = "viewfx_thirdperson", group = "Vue", order = 5,
		label = "Vue à la troisième personne",
		help = "Appuyer pour passer derrière l'épaule, et encore pour revenir",
		convar = "mrp_viewfx_tp_key",
	})
end

local function keyCode()
	if MRP and MRP.Keys and MRP.Keys.Entries and MRP.Keys.Entries.viewfx_thirdperson then
		return MRP.Keys.Get("viewfx_thirdperson")
	end

	return math.max(cvKey:GetInt(), 0)
end

function TP.Toggle()
	if not Get("tp_enabled") then
		TP.wanted = false
		return
	end

	TP.wanted = not TP.wanted

	if TP.wanted then TP.len = 0 end
end

concommand.Add("mrp_vue3p", function() TP.Toggle() end, nil,
	"Passer en vue a la troisieme personne, ou revenir aux yeux")

local function busy(ply)
	if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() or vgui.CursorVisible() then return true end

	return ply.IsTyping ~= nil and ply:IsTyping()
end

local wasDown = false

hook.Add("Think", "MRP_ViewFX.ThirdPersonKey", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local code = keyCode()
	local down = code > 0 and not busy(ply) and input.IsButtonDown(code)

	if down and not wasDown then TP.Toggle() end

	wasDown = down

	 
	if TP.wanted and not Get("tp_enabled") then TP.wanted = false end
end)

 
 
 
















local SEAT_WALL = 4
local seatPly
local seatTrace = {
	mins = Vector(-SEAT_WALL, -SEAT_WALL, -SEAT_WALL),
	maxs = Vector(SEAT_WALL, SEAT_WALL, SEAT_WALL),
	filter = function(e)
		if e == seatPly then return false end

		 
		local c = e:GetClass()

		return not c:StartsWith("prop_physics") and not c:StartsWith("prop_dynamic")
			and not c:StartsWith("phys_bone_follower") and not c:StartsWith("prop_ragdoll")
			and not e:IsVehicle() and not c:StartsWith("gmod_")
	end,
}

hook.Add("CalcVehicleView", "MRP_ViewFX.SitSeat", function(veh, ply, view)
	if not veh:GetNWBool("playerdynseat") then return end
	if veh.GetThirdPersonMode == nil or ply:GetViewEntity() ~= ply then return end
	if not veh:GetThirdPersonMode() then return end

	local mn, mx = veh:GetRenderBounds()
	local radius = (mn - mx):Length()
	radius = radius + radius * veh:GetCameraDistance()

	seatPly = ply
	seatTrace.start = view.origin
	seatTrace.endpos = view.origin - view.angles:Forward() * radius

	local tr = util.TraceHull(seatTrace)

	seatPly = nil

	view.origin = tr.HitPos
	view.drawviewer = true

	if tr.Hit and not tr.StartSolid then
		view.origin = view.origin + tr.HitNormal * SEAT_WALL
	end

	return view
end)

