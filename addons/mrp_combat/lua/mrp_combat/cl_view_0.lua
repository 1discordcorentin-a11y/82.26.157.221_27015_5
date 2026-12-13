-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_view.lua



















local M = MRP_Combat

local V = M.View or {}
M.View = V

local cvView = CreateClientConVar("mrp_combat_vue", "1", true, false,
	"Combat : 1 = camera au-dessus de l'epaule poings en main, 0 = premiere personne")

local HULL = 6
local hullMins, hullMaxs = Vector(-HULL, -HULL, -HULL), Vector(HULL, HULL, HULL)

 
local CAM = { back = 74, side = 17, up = 10 }
local CAM_SX = { back = 128, side = 0, up = 30 }

 
local LIFT, LIFT_SX = 34, 60

V.frac = V.frac or 0        
V.sx = V.sx or 0            
V.len = V.len or 0          
V.applied = V.applied or -10
V.body = V.body or false

local function blocks(ent)
	if not IsValid(ent) then return true end
	if ent:IsPlayer() or ent:IsWeapon() or ent:IsNPC() then return false end

	return true
end

local trace = { mins = hullMins, maxs = hullMaxs, mask = MASK_SOLID, filter = blocks }

local function cast(from, to)
	trace.start, trace.endpos = from, to

	return util.TraceHull(trace)
end

 
 
 
local function wanted(ply)
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
	if GetViewEntity() ~= ply then return false end
	if MRP and MRP.Cam and MRP.Cam.Active and MRP.Cam.Active() then return false end
	if MRP_Emotes and MRP_Emotes.Current and MRP_Emotes.Current(ply) then return false end

	 
	 
	if M.InSuplex(ply) then return ply:GetNW2Int("mrp_combat.sx", 0) == 1, true end
	if not M.Bool("tp") or not cvView:GetBool() then return false end

	return M.Holding(ply) ~= nil
end















local EYES = {}

local function eyesOffset(model)
	local o = EYES[model]
	if o ~= nil then return o or nil end

	local ref = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(ref) then return nil end

	ref:SetNoDraw(true)
	ref:SetupBones()

	local head = ref:LookupBone("ValveBiped.Bip01_Head1")
	local id = ref:LookupAttachment("eyes")
	local m = head and ref:GetBoneMatrix(head)
	local att = id and id > 0 and ref:GetAttachment(id)

	if m and att then
		local lp, la = WorldToLocal(att.Pos, att.Ang, m:GetTranslation(), m:GetAngles())
		o = { pos = lp, ang = la }
	end

	ref:Remove()
	EYES[model] = o or false

	return o
end

local BLEND_BACK = 0.35

local function smoothTo(pos, ang)
	local k = 1 - math.exp(-28 * FrameTime())

	V.eyePos = V.eyePos and LerpVector(k, V.eyePos, pos) or pos
	V.eyeAng = V.eyeAng and LerpAngle(k, V.eyeAng, ang) or ang

	V.victimFrame = FrameNumber()
	V.applied = FrameNumber()
	V.body = false

	 
	V.frac, V.len = 0, 0

	return { origin = V.eyePos, angles = V.eyeAng, fov = nil, drawviewer = false, znear = 1 }
end

 
local function knockedView(ply, rag, fov)
	V.koRag = rag
	if not rag.mrpHeads then rag.mrpHeads = M.HeadBones and M.HeadBones(rag) end

	 
	rag:InvalidateBoneCache()
	rag:SetupBones()

	local off = eyesOffset(rag:GetModel())
	local hp, ha = rag.mrpHeadPos, rag.mrpHeadAng

	if not (off and hp and ha) then
		local id = rag:LookupAttachment("eyes")
		local att = id and id > 0 and rag:GetAttachment(id)
		if not att then return nil end
		hp, ha = att.Pos, att.Ang
		off = { pos = vector_origin, ang = angle_zero }
	end

	local pos, ang = LocalToWorld(off.pos, off.ang, hp, ha)
	local t = smoothTo(pos, ang)
	t.fov = fov

	return t
end








local ORBIT = { dist = 90, up = 18 }

local function orbitView(ply, rag, angles, fov)
	local b = rag:LookupBone("ValveBiped.Bip01_Pelvis")
	local p = b and rag:GetBonePosition(b) or rag:GetPos()
	local pivot = p + Vector(0, 0, ORBIT.up)
	local a = Angle(angles.p, angles.y, 0)

	 
	local tr = util.TraceHull({
		start = pivot, endpos = pivot - a:Forward() * ORBIT.dist,
		mins = hullMins, maxs = hullMaxs, mask = MASK_SOLID,
		filter = function(ent) return ent ~= rag and blocks(ent) end,
	})
	local cam = tr.StartSolid and pivot or tr.HitPos

	local t = smoothTo(cam, a)
	t.fov = fov
	t.drawviewer = false

	 
	V.koRag = nil

	return t
end

 
local function animatedView(ply, fov)
	local id = ply:LookupAttachment("eyes")
	if not id or id <= 0 then return nil end

	ply:InvalidateBoneCache()
	ply:SetupBones()

	local att = ply:GetAttachment(id)
	if not att then return nil end

	local t = smoothTo(att.Pos, att.Ang)
	t.fov = fov

	return t
end

 
function V.Victim()
	return V.victimFrame ~= nil and FrameNumber() - V.victimFrame <= 1
end

 
hook.Add("PreDrawPlayerHands", "MRP_Combat.Victim", function()
	if V.Victim() then return true end
end)

hook.Add("CalcView", "MRP_Combat.View", function(ply, origin, angles, fov)
	local rag = IsValid(ply) and M.KnockedOut(ply)
	local view

	if rag then
		if rag:GetNW2Bool("mrp_combat.free") and M.Bool("tp") and cvView:GetBool() then
			view = orbitView(ply, rag, angles, fov)
		else
			view = knockedView(ply, rag, fov)
		end
	elseif IsValid(ply) and ply:Alive() and GetViewEntity() == ply then
		local role, _, clip = M.SuplexState(ply)
		if role == 2 and not clip.stub then view = animatedView(ply, fov) end
	end

	if view then
		V.backFrom = nil
		return view
	end

	V.koRag = nil

	 
	if V.eyePos then
		V.backFrom = { pos = V.eyePos, ang = V.eyeAng, t = RealTime() }
		V.eyePos, V.eyeAng = nil, nil
	end

	if V.backFrom then
		local u = (RealTime() - V.backFrom.t) / BLEND_BACK

		if u < 1 then
			u = u * u * (3 - 2 * u)
			return { origin = LerpVector(u, V.backFrom.pos, origin), angles = LerpAngle(u, V.backFrom.ang, angles), fov = fov }
		end

		V.backFrom = nil
	end

	local want, sx = wanted(ply)

	V.frac = MRP.Approach(V.frac, want and 1 or 0, want and 7 or 10)
	V.sx = MRP.Approach(V.sx, sx and 1 or 0, sx and 5 or 3)

	if V.frac <= 0.002 then
		V.frac, V.len, V.focus = 0, 0, nil

		 
		 
		return M.Legs and M.Legs.View(ply, origin, angles, fov) or nil
	end

	 
	local focus = origin

	if V.sx > 0.001 then
		local b = ply:LookupBone("ValveBiped.Bip01_Pelvis")
		local p = b and ply:GetBonePosition(b)

		if p then
			p = p + Vector(0, 0, 16)
			V.focus = V.focus and LerpVector(1 - math.exp(-12 * FrameTime()), V.focus, p) or p
			focus = LerpVector(V.sx, origin, V.focus)
		end
	else
		V.focus = nil
	end

	local back = Lerp(V.sx, CAM.back, CAM_SX.back)
	local side = Lerp(V.sx, CAM.side, CAM_SX.side)
	local up = Lerp(V.sx, CAM.up, CAM_SX.up)

	local flat = Angle(0, angles.y, 0)

	 
	local tr1 = cast(focus, focus + flat:Right() * side + Vector(0, 0, up))
	local shoulder = tr1.StartSolid and focus or tr1.HitPos

	







	local view3 = Angle(angles.p, angles.y, 0)
	local lift = Lerp(V.sx, LIFT, LIFT_SX)
	local s = math.sin(math.rad(math.max(angles.p, 0)))
	local radius = (s * back > lift) and lift / s or back
	local want_ = shoulder - view3:Forward() * radius

	local tr2 = cast(shoulder, want_)
	local full = shoulder:Distance(want_)
	local allowed = tr2.StartSolid and 0 or full * tr2.Fraction

	if allowed < V.len then
		V.len = allowed
	else
		V.len = MRP.Approach(V.len, allowed, 5)
	end

	local dir = full > 0.01 and (want_ - shoulder) / full or vector_origin
	local cam = shoulder + dir * V.len
	local final = LerpVector(V.frac, origin, cam)

	V.applied = FrameNumber()
	V.body = V.frac > 0.3 and final:Distance(origin) > 20

	return { origin = final, angles = angles, fov = fov, drawviewer = V.body }
end)

 
function V.Active()
	return V.body and V.frac > 0.3 and FrameNumber() - V.applied <= 1
end

 













local KEYS = {
	{ id = "combat_suplex", label = "Combat : suplex", default = KEY_G, order = 45,
	  convar = "mrp_combat_key_suplex", help = "Poings en main, jauge pleine, adversaire devant soi" },
	{ id = "combat_super_choix", label = "Combat : finishers", default = KEY_H, order = 47,
	  convar = "mrp_combat_key_choix", help = "Choisir, essayer et acheter son finisher (suplex, balayette, uppercut du dragon…)" },
	{ id = "combat_vue", label = "Combat : changer de vue", default = KEY_B, order = 50,
	  convar = "mrp_combat_key_vue", help = "Poings en main : au-dessus de l'épaule, ou à la première personne" },
}

if MRP and MRP.Keys then
	for _, k in ipairs(KEYS) do
		MRP.Keys.Register({
			id = k.id, group = "Combat", order = k.order, label = k.label, help = k.help,
			convar = k.convar, default = k.default,
		})
	end
end

 
function V.Key(id)
	if MRP and MRP.Keys and MRP.Keys.Entries and MRP.Keys.Entries[id] then
		return MRP.Keys.Get(id)
	end

	for _, k in ipairs(KEYS) do
		if k.id == id then
			local cv = GetConVar(k.convar)
			return cv and cv:GetInt() or k.default
		end
	end

	return 0
end

 
function V.KeyName(id)
	local code = V.Key(id)
	if code <= 0 then return nil end

	if MRP and MRP.Keys and MRP.Keys.Name then return MRP.Keys.Name(code) end

	return string.upper(input.GetKeyName(code) or "?")
end

local function busy(ply)
	return gui.IsGameUIVisible() or vgui.GetKeyboardFocus() or vgui.CursorVisible()
		or (ply.IsTyping and ply:IsTyping())
end

local function held(ply, id)
	local code = V.Key(id)
	return code > 0 and not busy(ply) and input.IsButtonDown(code)
end

hook.Add("CreateMove", "MRP_Combat.Keys", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) or not M.Holding(ply) then return end

	if held(ply, "combat_suplex") then cmd:AddKey(M.InSuplexKey) end
end)

 

 
local cvSuper = CreateClientConVar("mrp_combat_super", "suplex", true, true,
	"Combat : le super declenche par la touche des supers (suplex, balayette, dragon, retourne, groundpound, gifle)")

 
function M.MySuper()
	local sup = M.SuperById[cvSuper:GetString()]

	if not sup or (M.OwnsSuper and not M.OwnsSuper(nil, sup)) then return M.Supers[1] end

	return sup
end

 
function V.ChooseSuper()
	if M.OpenSupers then M.OpenSupers() end
end

concommand.Add("mrp_combat_super_choix", function() V.ChooseSuper() end, nil, "Combat : choisir son super")

function V.Toggle()
	RunConsoleCommand("mrp_combat_vue", cvView:GetBool() and "0" or "1")
end

concommand.Add("mrp_combat_vue_toggle", function() V.Toggle() end, nil,
	"Combat : passer de la camera au-dessus de l'epaule a la premiere personne, et retour")

local wasDown = false

hook.Add("Think", "MRP_Combat.ViewKey", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local choose = held(ply, "combat_super_choix")

	if choose and not V.wasChoose and M.Holding(ply) then V.ChooseSuper() end
	V.wasChoose = choose

	local down = held(ply, "combat_vue")

	if down and not wasDown and M.Holding(ply) then
		V.Toggle()
		if MRP and MRP.Notify then
			MRP.Notify(cvView:GetBool() and "Vue de combat : première personne" or "Vue de combat : au-dessus de l'épaule", "info", 2)
		end
	end

	wasDown = down
end)

