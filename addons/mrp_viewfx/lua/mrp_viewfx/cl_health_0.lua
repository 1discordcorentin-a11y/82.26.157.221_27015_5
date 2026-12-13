-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_health.lua













MRP_ViewFX = MRP_ViewFX or {}

local Get, Pref, Smooth = MRP_ViewFX.Get, MRP_ViewFX.Pref, MRP_ViewFX.Smooth

local Clamp = math.Clamp

 

MRP_ViewFX.Health = MRP_ViewFX.Health or {}

local st = MRP_ViewFX.Health

st.level = st.level or 0    
st.beat = st.beat or 0      

 
local function depth(ply)
	if not ply:Alive() then return 0 end

	local maxHp = math.max(ply:GetMaxHealth(), 1)
	local pct = ply:Health() / maxHp * 100
	local thr = Get("low_threshold")

	return Clamp((thr - pct) / thr, 0, 1)
end






local heart
local nextSound = 0

local function stopHeart()
	if heart then heart:Stop() heart = nil end
end

hook.Add("Think", "MRP_ViewFX.Health", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local dt = math.min(FrameTime(), 0.05)
	local target = Pref("lowhealth") and depth(me) or 0

	 
	if (st.previewUntil or 0) > CurTime() and me:Alive() then target = math.max(target, 0.85) end

	 
	st.level = Smooth(st.level, target, dt, target > st.level and 4 or 1)
	if st.level < 0.005 then st.level = 0 end

	 
	local bpm = 70 + 70 * st.level
	st.beat = (st.beat + bpm / 60 * dt) % 1

	 
	 
	if CurTime() < nextSound then return end
	nextSound = CurTime() + 0.5

	local want = st.level > 0.05 and me:Alive() and Get("low_heartbeat")

	if not want then stopHeart() return end

	if not heart then
		heart = CreateSound(me, "player/heartbeat1.wav")
		heart:PlayEx(0, 100)
	end

	if not heart:IsPlaying() then heart:PlayEx(0, 100) end

	heart:ChangeVolume(0.25 + 0.5 * st.level, 0.5)
	heart:ChangePitch(90 + 45 * st.level, 0.5)
end)

 
stopHeart()

 

hook.Add("RenderScreenspaceEffects", "MRP_ViewFX.Health", function()
	local l = st.level
	if l <= 0 then return end

	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
		["$pp_colour_brightness"] = -0.03 * l,
		["$pp_colour_contrast"] = 1 + 0.06 * l,
		["$pp_colour_colour"] = 1 - Get("low_desat") * l,
	})
end)

local grad = {
	u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"),
	l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r"),
}

hook.Add("HUDPaintBackground", "MRP_ViewFX.Health", function()
	local l = st.level
	if l <= 0 then return end

	 
	local pulse = 0.7 + 0.3 * math.exp(-st.beat * 6)

	local w, h = ScrW(), ScrH()
	local a = 220 * l * pulse
	local bw, bh = w * (0.15 + 0.15 * l), h * (0.18 + 0.18 * l)

	surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, a))
	surface.SetMaterial(grad.u) surface.DrawTexturedRect(0, 0, w, bh)
	surface.SetMaterial(grad.d) surface.DrawTexturedRect(0, h - bh, w, bh)
	surface.SetMaterial(grad.l) surface.DrawTexturedRect(0, 0, bw, h)
	surface.SetMaterial(grad.r) surface.DrawTexturedRect(w - bw, 0, bw, h)
end)

