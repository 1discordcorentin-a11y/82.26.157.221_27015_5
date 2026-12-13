-- oink.industries
-- lua source: addons/mrp_colonne/lua/mrp_colonne/sh_colonne.lua















local C = MRP_Colonne

local NW_FRONT  = "MRPCol.Devant"
local NW_LEADER = "MRPCol.Meneur"
local NW_RANK   = "MRPCol.Rang"
local NW_COUNT  = "MRPCol.Suiveurs"

C.NW = { Front = NW_FRONT, Leader = NW_LEADER, Rank = NW_RANK, Count = NW_COUNT, Active = "MRPCol.Actif" }

local IsValid = IsValid









local NW_ACTIVE = "MRPCol.Actif"

function C.Active()
	if SERVER then
		local cols, ghosts = C.Columns, C.Ghosts
		if not cols or not ghosts then return true end
		return next(cols) ~= nil or next(ghosts) ~= nil
	end

	return GetGlobal2Int(NW_ACTIVE, -1) ~= 0
end

 
 
 

local function alivePlayer(ent)
	return IsValid(ent) and ent:IsPlayer() and ent:Alive()
end

 
function C.LeaderOfFollower(ply)
	if not IsValid(ply) then return nil end
	local l = ply:GetNW2Entity(NW_LEADER)
	return alivePlayer(l) and l or nil
end

 
function C.FrontOf(ply)
	if not IsValid(ply) then return nil end
	local f = ply:GetNW2Entity(NW_FRONT)
	return alivePlayer(f) and f or nil
end

function C.IsFollower(ply)
	return C.FrontOf(ply) ~= nil and C.LeaderOfFollower(ply) ~= nil
end

function C.Count(ply)
	return IsValid(ply) and ply:GetNW2Int(NW_COUNT, 0) or 0
end

function C.IsLeading(ply)
	return C.Count(ply) > 0
end

function C.Rank(ply)
	return IsValid(ply) and ply:GetNW2Int(NW_RANK, 0) or 0
end

 
function C.LeaderOf(ply)
	if C.IsLeading(ply) then return ply end
	if C.IsFollower(ply) then return C.LeaderOfFollower(ply) end
	return nil
end

function C.InColumn(ply)
	return C.LeaderOf(ply) ~= nil
end

 
 
 

 
function C.JobOK(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local cmd = job and job.command
	return cmd ~= nil and C.Jobs()[string.lower(cmd)] == true
end

 
function C.IsFirearm(wep)
	if not IsValid(wep) then return false end
	if wep.IsMW2TFAShield then return false end
	return weapons.IsBasedOn(wep:GetClass(), "tfa_mw19_base") == true
end

 
function C.ShieldOf(ply)
	local S = MW2TFA and MW2TFA.Shield
	return S and S.GetActiveShield and S.GetActiveShield(ply) or nil
end

function C.Cuffed(ply)
	return MRP_Police ~= nil and MRP_Police.EstMenotte ~= nil and MRP_Police.EstMenotte(ply) == true
end

 
function C.Unable(ply)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return "mort" end
	if ply:InVehicle() then return "véhicule" end
	if C.Cuffed(ply) then return "menotté" end
	if not C.JobOK(ply) then return "métier" end
	return nil
end

 
function C.AimedPlayer(ply)
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if not IsValid(ent) or not ent:IsPlayer() then return nil end
	if tr.StartPos:DistToSqr(tr.HitPos) > C.JoinRange() ^ 2 then return nil end
	return ent
end

 
 
 
function C.JoinLeader(ply, target)
	if not C.Enabled() or not IsValid(target) or target == ply then return nil end
	if C.InColumn(ply) or C.Unable(ply) then return nil end
	if not C.IsFirearm(ply:GetActiveWeapon()) then return nil end

	local leader = C.LeaderOf(target) or target
	if leader == ply or C.IsFollower(leader) then return nil end
	if C.Unable(leader) or not C.ShieldOf(leader) then return nil end
	if C.Count(leader) >= C.MaxFollowers() then return nil end

	return leader
end

function C.CanJoinAimed(ply)
	if not C.Enabled() or not IsValid(ply) or C.InColumn(ply) then return nil end
	if not C.JobOK(ply) or not C.IsFirearm(ply:GetActiveWeapon()) then return nil end

	local target = C.AimedPlayer(ply)
	return target and C.JoinLeader(ply, target) or nil
end

 
 
 
 
 
 
 
 

local TRAIL_STEP = 6
local TRAIL_MAX = 80
local STILL_SPEED = 8
local STILL_DELAY = 0.5

local trails = {}    
local still = {}     

C.Trails = trails

hook.Add("Tick", "MRP_Colonne.Trails", function()
	 
	if not C.Active() then
		if next(trails) ~= nil then for ply in pairs(trails) do trails[ply] = nil end end
		if next(still) ~= nil then for ply in pairs(still) do still[ply] = nil end end
		return
	end

	local now = CurTime()

	for ply, pts in pairs(trails) do
		if not IsValid(ply) or not C.InColumn(ply) then trails[ply] = nil end
	end

	for ply in pairs(still) do
		if not IsValid(ply) or not C.IsLeading(ply) then still[ply] = nil end
	end

	for _, ply in player.Iterator() do
		if C.InColumn(ply) then
			local pts = trails[ply]
			local pos = ply:GetPos()

			if not pts then
				trails[ply] = { pos }
			elseif pts[#pts]:DistToSqr(pos) >= TRAIL_STEP * TRAIL_STEP then
				 
				 
				while #pts >= 2 and pos:DistToSqr(pts[#pts - 1]) < pts[#pts]:DistToSqr(pts[#pts - 1]) do
					pts[#pts] = nil
				end

				pts[#pts + 1] = pos
				if #pts > TRAIL_MAX then table.remove(pts, 1) end
			end

			if C.IsLeading(ply) then
				if ply:GetVelocity():Length2DSqr() > STILL_SPEED * STILL_SPEED then
					still[ply] = nil
				else
					still[ply] = still[ply] or now
				end
			end
		end
	end
end)

 
 
 
 
local function pathPoint(front, dist)
	local pts = trails[front]
	if not pts or #pts == 0 then return nil end

	local fp = front:GetPos()

	local k, best = #pts, math.huge
	for i = #pts, math.max(1, #pts - 30), -1 do
		local d = pts[i]:DistToSqr(fp)
		if d < best then best, k = d, i end
	end

	 
	if k > 1 and (pts[k] - pts[k - 1]):Dot(fp - pts[k]) < 0 then k = k - 1 end

	local prev = fp
	local left = dist

	for i = k, 1, -1 do
		local seg = pts[i] - prev
		local len = seg:Length()

		if len >= left and len > 0 then
			return prev + seg * (left / len), -seg / len
		end

		left = left - len
		prev = pts[i]
	end

	return nil
end

local HULL_MIN, HULL_MAX = Vector(-8, -8, 12), Vector(8, 8, 56)

 
 
C.SideOffset = 3

 
function C.LeaderStill(leader)
	local t = still[leader]
	return t ~= nil and CurTime() - t >= STILL_DELAY
end

 
function C.Target(ply)
	local front, leader = C.FrontOf(ply), C.LeaderOfFollower(ply)
	if not front or not leader then return nil end

	local gap = C.Gap()

	if C.LeaderStill(leader) then
		local lp = leader:GetPos()
		local back = Angle(0, leader:EyeAngles().y, 0)
		local slot = lp - back:Forward() * (gap * math.max(C.Rank(ply), 1)) + back:Right() * C.SideOffset

		local tr = util.TraceHull({
			start = lp, endpos = slot, mins = HULL_MIN, maxs = HULL_MAX,
			mask = MASK_PLAYERSOLID,
			filter = function(ent) return not (ent:IsPlayer() and C.LeaderOf(ent) == leader) end,
		})

		if not tr.Hit then return slot end
	end

	local p, dir = pathPoint(front, gap)
	if p then
		dir.z = 0
		return p + dir:Cross(Vector(0, 0, 1)):GetNormalized() * C.SideOffset
	end

	 
	local away = ply:GetPos() - front:GetPos()
	away.z = 0
	if away:LengthSqr() < 1 then away = -Angle(0, front:EyeAngles().y, 0):Forward() end

	return front:GetPos() + away:GetNormalized() * gap
end

 
 
 

local band, bnot, bor = bit.band, bit.bnot, bit.bor

 
 
 
hook.Add("StartCommand", "MRP_Colonne.Command", function(ply, cmd)
	if SERVER and not C.Active() then return end

	 
	 
	 
	if C.IsLeading(ply) then
		cmd:RemoveKey(IN_SPEED)

		local fwd, side = cmd:GetForwardMove(), cmd:GetSideMove()
		local len = math.sqrt(fwd * fwd + side * side)
		local max = C.Speed()

		if len > max then
			cmd:SetForwardMove(fwd * max / len)
			cmd:SetSideMove(side * max / len)
		end
		return
	end

	if not C.IsFollower(ply) then return end

	cmd:RemoveKey(IN_SPEED)

	 
	local leader = C.LeaderOfFollower(ply)
	if leader:Crouching() then cmd:AddKey(IN_DUCK) else cmd:RemoveKey(IN_DUCK) end
end)

hook.Add("SetupMove", "MRP_Colonne.Follow", function(ply, mv)
	if SERVER and not C.Active() then return end
	if not C.IsFollower(ply) then return end

	 
	mv:SetButtons(band(mv:GetButtons(), bnot(IN_JUMP)))
	mv:SetUpSpeed(0)

	 
	 
	 
	 
	if SERVER then ply:LagCompensation(true) end
	local target = C.Target(ply)
	if SERVER then ply:LagCompensation(false) end
	if not target then return end

	local to = target - ply:GetPos()
	to.z = 0

	local dist = to:Length()

	if dist < 2.5 then
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		return
	end

	 
	 
	local front = C.FrontOf(ply)
	local pace = front:GetVelocity():Length2D()
	local speed = math.Clamp(pace + dist * 4.5, 0, ply:GetRunSpeed())

	mv:SetMoveAngles(Angle(0, to:Angle().y, 0))
	mv:SetForwardSpeed(speed)
	mv:SetSideSpeed(0)
	mv:SetMaxClientSpeed(speed)
	mv:SetMaxSpeed(speed)
end)

 
 
 
 
 
 

hook.Add("PlayerSwitchWeapon", "MRP_Colonne.Weapons", function(ply, old, new)
	if SERVER and not C.Active() then return end
	if C.IsLeading(ply) then return true end
	if C.IsFollower(ply) and not C.IsFirearm(new) then return true end
end)

 
 
 
 
 
 
 
 
 
 

local NW_GHOST = "MRPCol.Fantome"
C.NW.Ghost = NW_GHOST

 
 
 
function C.CollisionKey(ply)
	local l = C.LeaderOf(ply)
	if l then return l end

	local g = ply:GetNW2Entity(NW_GHOST)
	return IsValid(g) and g or nil
end

hook.Add("ShouldCollide", "MRP_Colonne.NoCollide", function(a, b)
	if SERVER and not C.Active() then return end
	if not a:IsPlayer() or not b:IsPlayer() then return end

	local ka = C.CollisionKey(a)
	if ka and ka == C.CollisionKey(b) then return false end
end)

local member = {}

 
C.CollisionFlagged = C.CollisionFlagged or {}
local flagged = C.CollisionFlagged

timer.Create("MRP_Colonne.Collisions", 0.2, 0, function()
	if next(member) == nil and not C.Active() then return end

	for _, ply in player.Iterator() do
		local leader = C.CollisionKey(ply)

		if member[ply] ~= leader then
			member[ply] = leader

			if leader and not ply:GetCustomCollisionCheck() then
				ply:SetCustomCollisionCheck(true)
				flagged[ply] = true
			elseif not leader and flagged[ply] then
				ply:SetCustomCollisionCheck(false)
				flagged[ply] = nil
			end

			ply:CollisionRulesChanged()
		end
	end

	for ply in pairs(flagged) do
		if not IsValid(ply) then flagged[ply] = nil end
	end

	for ply in pairs(member) do
		if not IsValid(ply) then member[ply] = nil end
	end
end)

 
 
 

hook.Add("MRP_ID.Blocked", "MRP_Colonne", function(ply)
	if C.InColumn(ply) or C.CanJoinAimed(ply) then return true end
end)

