-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_fire.lua


















MRP_ViewFX = MRP_ViewFX or {}

local Get, Pref, Smooth = MRP_ViewFX.Get, MRP_ViewFX.Pref, MRP_ViewFX.Smooth

 
 
 
local function GetOr(key, default)
	local v = MRP_ViewFX.Get and MRP_ViewFX.Get(key)
	if v == nil then return default end
	return v
end

 

 
local REF_DAMAGE = 30

 
 
local MAX_POWER = 3

 
local KICK_K, KICK_ZETA = 420, 1

 
 
local SHAKE_K, SHAKE_ZETA = 700, 0.9

 
local BURST_GAP = 0.33

 

MRP_ViewFX.Fire = MRP_ViewFX.Fire or {}

local st = MRP_ViewFX.Fire

st.kick = MRP_ViewFX.Spring(KICK_K, KICK_ZETA)
st.shakeP = MRP_ViewFX.Spring(SHAKE_K, SHAKE_ZETA)
st.shakeY = MRP_ViewFX.Spring(SHAKE_K, SHAKE_ZETA)
st.shakeR = MRP_ViewFX.Spring(SHAKE_K, SHAKE_ZETA)
st.pending = 0       
st.sprint = st.sprint or 0
st.focus = st.focus or 0      
st.burstShots = st.burstShots or 0

 

hook.Add("PostEntityFireBullets", "MRP_ViewFX.Fire", function(ent, data)
	if ent ~= LocalPlayer() or not IsFirstTimePredicted() then return end

	local wep = ent:GetActiveWeapon()

	 
	if IsValid(wep) and wep.IsMelee then return end

	local dmg = istable(data) and tonumber(data.Damage) or 0

	st.pending = st.pending + (dmg > 0 and dmg or REF_DAMAGE)

	 
	 
	local now = RealTime()

	if now - (st.lastShot or 0) > BURST_GAP then st.burstShots = 0 end
	st.burstShots = (st.burstShots or 0) + 1
	st.lastShot = now

	 
end)

 

local rand = math.Rand

MRP_ViewFX.Layer("fire", function(ply, off, dt, active)
	local shot = st.pending
	st.pending = 0

	 
	if not active or not Pref("fire") or MRP_ViewFX.WeaponCamera(ply) then
		st.kick:Reset() st.shakeP:Reset() st.shakeY:Reset() st.shakeR:Reset()
	else
		local aim = Lerp(MRP_ViewFX.Aiming(ply), 1, Get("fire_ads"))

		if shot > 0 then
			 
			 
			local power = math.min(math.sqrt(shot / REF_DAMAGE), MAX_POWER) * aim

			 
			 
			st.kick:Kick(MRP_ViewFX.KickFor(st.kick, Get("fire_kick") * power))

			local shake = MRP_ViewFX.KickFor(st.shakeR, Get("fire_shake") * power)

			st.shakeR:Kick(shake * rand(-1, 1))
			st.shakeP:Kick(shake * rand(-0.5, 0.1))    
			st.shakeY:Kick(shake * rand(-0.35, 0.35))
		end

		st.kick:Step(dt)
		st.shakeP:Step(dt) st.shakeY:Step(dt) st.shakeR:Step(dt)

		off.fov = off.fov + st.kick.x
		off.p = off.p + st.shakeP.x
		off.y = off.y + st.shakeY.x
		off.r = off.r + st.shakeR.x
	end

	




	local target = 0

	if active and Pref("sprint") and ply:IsOnGround() and ply:KeyDown(IN_SPEED) then
		local rel = ply:GetVelocity():Length2D() / math.max(ply:GetWalkSpeed(), 1)

		target = math.Clamp((rel - 1.05) / 0.35, 0, 1) * (1 - MRP_ViewFX.Aiming(ply))
	end

	 
	st.sprint = Smooth(st.sprint, target, dt, target > st.sprint and 6 or 9)

	off.fov = off.fov + st.sprint * Get("sprint_fov")

	






	local want = 0
	local now = RealTime()

	 
	 
	if active and MRP_ViewFX.Pref("focus") and ply:Alive() then
		if now - (st.lastShot or 0) <= BURST_GAP then
			local a, b = GetOr("focus_start", 5), math.max(GetOr("focus_full", 25), GetOr("focus_start", 5) + 1)
			want = math.Clamp((st.burstShots - a) / (b - a), 0, 1)
		end
		if (st.previewUntil or 0) > CurTime() then
			want = math.Clamp(1 - (st.previewUntil - CurTime()) / 3 + 0.15, 0, 1)
		end
	end

	 
	 
	local fall = 3 / math.max(GetOr("focus_fall", 1.2), 0.1)

	st.focus = Smooth(st.focus, want, dt, want > st.focus and 5 or fall)
	if st.focus < 0.002 then st.focus = 0 end

	 
	local f = st.focus * st.focus * (3 - 2 * st.focus)

	off.fov = off.fov - f * GetOr("focus_zoom", 10) * Lerp(MRP_ViewFX.Aiming(ply), 1, 0.33)
end)

 

local grad = {
	u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"),
	l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r"),
}








 
local function focusEase()
	local f = st.focus or 0
	if f <= 0 then return 0 end
	return f * f * (3 - 2 * f)
end

hook.Add("RenderScreenspaceEffects", "MRP_ViewFX.Focus", function()
	local l = focusEase() * GetOr("focus_dim", 0.6)
	if l <= 0 then return end

	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
		["$pp_colour_brightness"] = -0.06 * l,
		["$pp_colour_contrast"] = 1 + 0.12 * l,
		["$pp_colour_colour"] = 1 - 0.3 * l,
	})
end)

hook.Add("HUDPaintBackground", "MRP_ViewFX.Focus", function()
	local e = focusEase()
	local dark = e * GetOr("focus_dark", 0.6)
	if dark <= 0 then return end

	 
	 
	local w, h = ScrW(), ScrH()
	local reach = GetOr("focus_tunnel", 24) / 100 * (0.5 + 0.5 * e)
	local bw, bh = w * reach, h * reach * 1.18

	surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, 245 * dark))
	surface.SetMaterial(grad.u) surface.DrawTexturedRect(0, 0, w, bh)
	surface.SetMaterial(grad.d) surface.DrawTexturedRect(0, h - bh, w, bh)
	surface.SetMaterial(grad.l) surface.DrawTexturedRect(0, 0, bw, h)
	surface.SetMaterial(grad.r) surface.DrawTexturedRect(w - bw, 0, bw, h)
end)

