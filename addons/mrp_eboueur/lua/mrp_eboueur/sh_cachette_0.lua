-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/sh_cachette.lua





















local E = MRP_Eboueur

local C = E.Cachette or {}
E.Cachette = C

C.NW = {
	ent = "MRPCacheEnt",     
	mode = "MRPCacheMode",   
	t0 = "MRPCacheT0",       
	a = "MRPCacheA",
	l = "MRPCacheL",
	k = "MRPCacheK",
	b = "MRPCacheB",
	yaw = "MRPCacheYaw",     
	fin = "MRPCacheFin",     
}

C.NONE, C.IN, C.HIDDEN, C.OUT = 0, 1, 2, 3

 
C.Duree = { [1] = 1.05, [3] = 0.9 }
C.Elan = 0.28

 
C.Moment = { decolle = 0.3, impact = 0.8, sortie = 0.12 }

local Clamp = math.Clamp















local GRACE = 1

local function stale(ply, mode)
	local d = C.Duree[mode]
	if d then return CurTime() - ply:GetNW2Float(C.NW.t0, 0) > d + GRACE end

	 
	if ply:GetNoDraw() or ply:IsDormant() then
		ply.mrpCacheVu = nil
		return false
	end
	local since = ply.mrpCacheVu
	if not since then
		ply.mrpCacheVu = CurTime()
		return false
	end
	return CurTime() - since > GRACE
end

function C.Mode(ply)
	if not IsValid(ply) then return 0 end
	local mode = ply:GetNW2Int(C.NW.mode, 0)
	if CLIENT and mode ~= 0 and ply ~= LocalPlayer() and stale(ply, mode) then return 0 end
	return mode
end

function C.Container(ply)
	local e = ply:GetNW2Entity(C.NW.ent)
	return IsValid(e) and e or nil
end

 
function C.Progress(ply)
	local d = C.Duree[C.Mode(ply)]
	if not d then return 1 end
	return Clamp((CurTime() - ply:GetNW2Float(C.NW.t0, 0)) / d, 0, 1)
end

local function bezier(a, k, b, u)
	local v = 1 - u
	return a * (v * v) + k * (2 * u * v) + b * (u * u)
end

local function smooth(u) u = Clamp(u, 0, 1) return u * u * (3 - 2 * u) end
C.Smooth = smooth

 
function C.Path(ply, t)
	local mode = C.Mode(ply)
	local nw = C.NW

	if mode == C.IN then
		local A, L = ply:GetNW2Vector(nw.a), ply:GetNW2Vector(nw.l)
		if t < C.Elan then return LerpVector(smooth(t / C.Elan), A, L) end

		 
		local u = (t - C.Elan) / (1 - C.Elan)
		return bezier(L, ply:GetNW2Vector(nw.k), ply:GetNW2Vector(nw.b), u ^ 1.15)
	elseif mode == C.OUT then
		local u = 1 - (1 - t) ^ 1.25
		return bezier(ply:GetNW2Vector(nw.a), ply:GetNW2Vector(nw.k), ply:GetNW2Vector(nw.b), u)
	end
end






function C.Pose(ply, t)
	local mode = C.Mode(ply)

	if mode == C.IN then
		if t < C.Elan then
			return "zombie_leap_start", Clamp(t / C.Elan, 0, 1) * 0.95, 0
		end
		 
		 
		local u = (t - C.Elan) / (1 - C.Elan)
		return "zombie_leap_mid", Clamp(u * 1.3, 0, 1), 80 * smooth(u / 0.8)
	elseif mode == C.OUT then
		return "jump_passive", 0.12 + 0.7 * t, 22 * math.sin(math.pi * t)
	end

	return "cidle_all", 0, 0
end

 
 
 

hook.Add("Move", "MRP_Eboueur.Cachette", function(ply, mv)
	local mode = C.Mode(ply)
	if mode == C.NONE then return end

	mv:SetVelocity(vector_origin)

	 
	 
	if mode ~= C.HIDDEN then
		local pos = C.Path(ply, C.Progress(ply))
		if pos then mv:SetOrigin(pos) end
	end

	return true
end)

 
local KEEP = bit.bor(IN_JUMP, IN_USE)

hook.Add("StartCommand", "MRP_Eboueur.Cachette", function(ply, cmd)
	if C.Mode(ply) == C.NONE then return end

	cmd:SetButtons(bit.band(cmd:GetButtons(), KEEP))
	cmd:ClearMovement()
	cmd:SetImpulse(0)
end)

hook.Add("CalcMainActivity", "MRP_Eboueur.Cachette", function(ply)
	if C.Mode(ply) == C.NONE then return end

	local name, cycle = C.Pose(ply, C.Progress(ply))
	local seq = ply:LookupSequence(name)
	if not seq or seq < 0 then return end

	ply.mrpCacheCycle = cycle
	return ACT_MP_JUMP, seq
end)

hook.Add("UpdateAnimation", "MRP_Eboueur.Cachette", function(ply)
	if C.Mode(ply) == C.NONE or not ply.mrpCacheCycle then return end

	 
	if CLIENT then ply:SetRenderAngles(Angle(0, ply:GetNW2Float(C.NW.yaw, 0), 0)) end
	ply:SetCycle(ply.mrpCacheCycle)
	ply:SetPlaybackRate(0)
	return true
end)

hook.Add("PlayerSwitchWeapon", "MRP_Eboueur.Cachette", function(ply)
	if C.Mode(ply) ~= C.NONE then return true end
end)

