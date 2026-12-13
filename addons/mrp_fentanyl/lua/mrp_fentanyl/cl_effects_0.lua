-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_effects.lua














local F = MRP_Fentanyl

local function ramp(c, a, b) return math.Clamp((c - a) / (b - a), 0, 1) end

local cm = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local function current()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return 0 end
	return F.ChargeOf(me)
end

hook.Add("RenderScreenspaceEffects", "MRP_Fentanyl.Charge", function()
	local c = current()
	if c < 5 then return end

	local eu = ramp(c, 5, 35) * (1 - ramp(c, 55, 80))    
	local low = ramp(c, 50, 80)                           
	local edge = ramp(c, 80, 100)                         

	local pulse = 0.5 + 0.5 * math.sin(CurTime() * (1.2 + edge * 1.8))

	cm["$pp_colour_addr"] = 0.03 * eu
	cm["$pp_colour_addb"] = -0.01 * eu
	cm["$pp_colour_colour"] = 1 + 0.35 * eu - 0.6 * low
	cm["$pp_colour_contrast"] = 1 + 0.08 * eu - 0.1 * low
	cm["$pp_colour_brightness"] = -0.02 * low - 0.1 * edge * pulse
	DrawColorModify(cm)

	if eu > 0.05 then DrawBloom(0.7, 0.9 * eu, 6, 6, 1, 1, 1, 0.9, 0.8) end
	if low > 0.05 then DrawMotionBlur(0.12, 0.35 + 0.4 * low, 0.01) end
	if edge > 0.05 then DrawSharpen(0.6 * edge * pulse, 1.2) end
end)

 
 
 

local grad = {
	u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"),
	l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r"),
}

hook.Add("HUDPaintBackground", "MRP_Fentanyl.Vignette", function()
	local c = current()
	local edge = ramp(c, 70, 100)
	if edge <= 0 or F.InOverdose(LocalPlayer()) then return end

	local w, h = ScrW(), ScrH()
	local pulse = 0.75 + 0.25 * math.sin(CurTime() * 3)
	local a = 235 * edge * pulse
	local bw, bh = w * (0.18 + 0.2 * edge), h * (0.2 + 0.22 * edge)

	surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, a))
	surface.SetMaterial(grad.u) surface.DrawTexturedRect(0, 0, w, bh)
	surface.SetMaterial(grad.d) surface.DrawTexturedRect(0, h - bh, w, bh)
	surface.SetMaterial(grad.l) surface.DrawTexturedRect(0, 0, bw, h)
	surface.SetMaterial(grad.r) surface.DrawTexturedRect(w - bw, 0, bw, h)
end)

 
 
 

 
 
 
local S = F.ClientState or {}
F.ClientState = S

local nextCheck = 0

hook.Add("Think", "MRP_Fentanyl.Heart", function()
	if CurTime() < nextCheck then return end
	nextCheck = CurTime() + 0.5

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local c = current()
	local want = me:Alive() and (c >= 80 or F.InOverdose(me))

	 
	 
	if want and not S.beating then
		S.beat = S.beat or CreateSound(me, "player/heartbeat1.wav")
		S.beat:PlayEx(0.5, 100)
		S.beating = true
	elseif not want and S.beating then
		S.beat:Stop()
		S.beating = false
	end

	local beat = S.beat
	if S.beating then
		 
		if not beat:IsPlaying() then beat:PlayEx(0.5, 100) end
		beat:ChangeVolume(0.35 + 0.45 * ramp(c, 80, 100), 0.4)
		beat:ChangePitch(F.InOverdose(me) and 70 or (95 + 20 * ramp(c, 80, 100)), 0.4)
	end
end)

