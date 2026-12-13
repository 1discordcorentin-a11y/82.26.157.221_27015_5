-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/cl_view.lua








MRP_Lean = MRP_Lean or {}

local C = MRP_Lean.Config

 
 
 










hook.Add("PrePlayerDraw", "MRP_Lean.Bones", function(ply)
	local frac = MRP_Lean.Fraction(ply, CurTime())

	if frac == 0 and ply.mrpLeanStraight then return end

	ply.mrpLeanStraight = frac == 0

	MRP_Lean.ApplyBones(ply, frac)
end)

 
 
 

 
local function aiming(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return 0 end

	local k = wep.IronSightsProgressUnpredicted

	if not isnumber(k) and isfunction(wep.GetIronSightsProgress) then
		k = wep:GetIronSightsProgress()
	end

	return isnumber(k) and math.Clamp(k, 0, 1) or 0
end

 
 
local function roll()
	local ply = LocalPlayer()
	if not IsValid(ply) then return 0 end

	local frac = MRP_Lean.Fraction(ply, CurTime())
	if frac == 0 then return 0 end

	return frac * C.CameraRoll * Lerp(aiming(ply), 1, C.CameraRollADS)
end












MRP_Lean.Originals = MRP_Lean.Originals or {}

local O = MRP_Lean.Originals

local function wrap()
	local GM = GAMEMODE or GM
	if not GM then return end

	O.CalcView = O.CalcView or GM.CalcView
	O.CalcViewModelView = O.CalcViewModelView or GM.CalcViewModelView

	if not O.CalcView or not O.CalcViewModelView then return end

	function GM:CalcView(ply, origin, angles, fov, znear, zfar)
		local view = O.CalcView(self, ply, origin, angles, fov, znear, zfar)
		local r = roll()

		if r ~= 0 and istable(view) and view.angles and not ply:ShouldDrawLocalPlayer() then
			view.angles = Angle(view.angles.p, view.angles.y, view.angles.r + r)
		end

		return view
	end

	









	function GM:CalcViewModelView(wep, vm, oldPos, oldAng, pos, ang)
		local p, a = O.CalcViewModelView(self, wep, vm, oldPos, oldAng, pos, ang)
		local r = roll()

		if r ~= 0 and p and a and oldPos and oldAng then
			local lp, la = WorldToLocal(p, a, oldPos, oldAng)

			p, a = LocalToWorld(lp, la, oldPos, Angle(oldAng.p, oldAng.y, oldAng.r + r))
		end

		return p, a
	end
end

hook.Add("Initialize", "MRP_Lean.View", wrap)

 
if GAMEMODE then wrap() end

 
 
 










local function report(ply, text)
	net.Start("mrp_lean.report")
		net.WriteEntity(ply)
		net.WriteString(text)
	net.SendToServer()
end

net.Receive("mrp_lean.state", function()
	local sent = net.ReadUInt(32)
	local want = {}

	for _ = 1, net.ReadUInt(8) do
		local idx = net.ReadUInt(8)

		want[idx] = { to = net.ReadInt(3), from = net.ReadFloat(), at = net.ReadUInt(32) }
	end

	local margin = math.ceil(0.5 / engine.TickInterval())
	local me = LocalPlayer()

	for _, ply in player.Iterator() do
		if ply ~= me and not ply:IsDormant() then
			local to, at = ply:GetNW2Int("mrp_lean.to", 0), ply:GetNW2Int("mrp_lean.at", 0)
			local w = want[ply:EntIndex()]

			if w then
				if (to ~= w.to or at ~= w.at) and at < w.at then
					 
					 
					if w.at - at > margin then
						report(ply, ("etat %d@%d au lieu de %d@%d, repris"):format(to, at, w.to, w.at))
					end
					ply:SetNW2Float("mrp_lean.from", w.from)
					ply:SetNW2Int("mrp_lean.at", w.at)
					ply:SetNW2Int("mrp_lean.to", w.to)
				end
			elseif at < sent - margin and (to ~= 0 or MRP_Lean.Fraction(ply, CurTime()) ~= 0) then
				report(ply, ("etat %d@%d au lieu de droit, repris"):format(to, at))
				ply:SetNW2Float("mrp_lean.from", 0)
				ply:SetNW2Int("mrp_lean.to", 0)
			end
		end
	end
end)

