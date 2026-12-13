-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/cl_trial.lua














MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

local Draw = MRP.Draw

local function S(n) return MRP.S(n) end

local KMH = GC.KMH_PER_UPS

 
local M = { phase = "idle" }

local function trialVehicle()
	local st = GC.TrialState
	if not st then return nil end

	local ply = LocalPlayer()
	local veh = IsValid(ply) and ply.GlideGetVehicle and ply:GlideGetVehicle()

	if not IsValid(veh) or veh:EntIndex() ~= st.ent then return nil end

	return veh, st
end

local function fr(n, d) return (string.gsub(string.format("%." .. d .. "f", n), "%.", ",")) end

hook.Add("Think", "MRP_GlideConfig.Trial", function()
	local veh = trialVehicle()

	if not veh then
		M.phase, M.veh = "idle", nil
		return
	end

	if M.veh ~= veh then
		M = { phase = "idle", veh = veh, vmax = 0 }
	end

	local now = RealTime()
	local speed = veh:GetVelocity():Dot(veh:GetForward()) * KMH
	local dt = now - (M.last or now)
	local decel = dt > 0 and ((M.lastSpeed or speed) - speed) / dt or 0

	M.last, M.lastSpeed = now, speed
	M.vmax = math.max(M.vmax or 0, speed)

	 
	 
	if M.phase == "idle" and speed > 1.5 and speed < 10 then
		M.phase, M.t0 = "accel", now
	elseif M.phase == "accel" then
		if speed >= 100 then
			M.t100 = now - M.t0
			M.phase = "rolling"
		elseif speed < 0.5 then
			M.phase = "idle"
		end
	end

	if M.phase == "rolling" and speed < 0.5 then M.phase = "idle" end

	 
	 
	 
	if not M.braking and speed > 60 and decel > 12 then
		M.braking = { from = speed, pos = veh:GetPos() }
	elseif M.braking then
		if speed < 0.5 then
			local d = (veh:GetPos() - M.braking.pos):Length2D() * GC.M_PER_UNIT
			M.lastBrake = { from = M.braking.from, meters = d, at100 = d * (100 / M.braking.from) ^ 2 }
			M.braking = nil
		elseif decel < -5 then
			 
			M.braking = nil
		end
	end
end)







local stick = false
local gearSeen = nil

local function T(str, font, x, y, col, ax, ay)
	if stick then return MRP.Sticker.Text(str, font, x, y, col, ax, ay) end

	return Draw.Text(str, font, x, y, col, ax, ay)
end

local function paintTrial(veh, st)

	local spec = st.spec

	local w, h = S(360), S(236)
	local x, y = S(24), math.floor(ScrH() * 0.3)
	local p = S(MRP.Space.MD)
	local r = S(MRP.Radius.XL)

	if not stick then
		Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
		Draw.Outline(x, y, w, h, r, S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end

	T("ESSAI · RÉGLAGE NON ENREGISTRÉ", MRP.Font.HudMicro, x + p, y + p, stick and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted)

	local gear = veh:GetGear()
	local gearText = gear == -1 and "R" or gear == 0 and "N" or tostring(gear)
	local speed = math.abs(veh:GetVelocity():Dot(veh:GetForward()) * KMH)

	if stick then
		local St = MRP.Sticker

		if gearSeen ~= gear then
			if gearSeen ~= nil then St.Mark("mrp_glideconfig.gear") end
			gearSeen = gear
		end

		local d = S(48)
		local gcx, gcy = x + p + d / 2, y + p + S(22) + d / 2
		local age = St.Since("mrp_glideconfig.gear")
		local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
		local pushed = St.Push(gcx, gcy, 1 + 0.4 * St.Bounce(age, 0.3), wiggle)
		local fill = gear == -1 and MRP.Color.Danger or MRP.Color.OverlayBg

		St.Circle(gcx, gcy, d / 2, fill)
		Draw.Text(gearText, MRP.Font.HudNumber, math.Round(gcx), math.Round(gcy),
			gear == -1 and St.InkOn(fill) or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
	else
		Draw.Text(gearText, MRP.Font.HudNumber, x + p, y + p + S(22), MRP.Color.OverlayText)
	end

	T(("%d km/h"):format(math.Round(speed)), MRP.Font.HudValue, x + w - p, y + p + S(28),
		MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)

	 
	local rpm = veh:GetEngineRPM()
	local minR = spec and spec.v.minRPM or 0
	local maxR = spec and spec.v.maxRPM or math.max(rpm, 1)

	local bx, by, bw, bh = x + p, y + S(104), w - p * 2, S(12)

	local frac = math.Clamp((rpm - minR) / math.max(maxR - minR, 1), 0, 1)

	if stick then
		MRP.Sticker.Bar(bx, by, bw, bh, frac, veh:GetIsRedlining() and MRP.Color.Danger or MRP.Color.OverlayText)
	else
		Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
		Draw.RoundedBox(bx, by, math.max(bw * frac, bh), bh, bh / 2,
			veh:GetIsRedlining() and MRP.Color.Danger or MRP.Color.OverlayText)
	end

	if spec and gear >= 1 then
		local up, down = GC.ShiftPoints(spec)

		local function mark(v, col)
			if not v then return end
			local mx = bx + bw * math.Clamp((v - minR) / math.max(maxR - minR, 1), 0, 1)
			Draw.Box(mx - 1, by - S(5), S(2), bh + S(10), col)
		end

		mark(up[gear], MRP.Color.Primary)
		mark(down[gear], MRP.Color.Warning)
	end

	T(("%s tr/min"):format(MRP.Number(math.Round(rpm, -1))), MRP.Font.HudMicro, bx, by + bh + S(6),
		MRP.Color.OverlaySoft)
	T("passage", MRP.Font.HudMicro, bx + bw, by + bh + S(6), MRP.Color.Primary, TEXT_ALIGN_RIGHT)

	 
	local lines = {}

	if M.phase == "accel" then
		lines[#lines + 1] = { "0 à 100 km/h", fr(RealTime() - M.t0, 1) .. " s…", MRP.Color.OverlayText }
	elseif M.t100 then
		lines[#lines + 1] = { "0 à 100 km/h", fr(M.t100, 2) .. " s", MRP.Color.OverlayText }
	else
		lines[#lines + 1] = { "0 à 100 km/h", "partez de l'arrêt", MRP.Color.OverlayMuted }
	end

	if M.lastBrake then
		lines[#lines + 1] = { "Arrêt", ("%s m depuis %d (≈ %s m depuis 100)"):format(
			fr(M.lastBrake.meters, 1), M.lastBrake.from, fr(M.lastBrake.at100, 1)), MRP.Color.OverlayText }
	else
		lines[#lines + 1] = { "Arrêt", "freinez fort au-dessus de 60 km/h", MRP.Color.OverlayMuted }
	end

	lines[#lines + 1] = { "Vitesse atteinte", ("%d km/h"):format(math.Round(M.vmax or 0)), MRP.Color.OverlayText }

	for i, l in ipairs(lines) do
		local ly = y + S(146) + (i - 1) * S(26)
		T(l[1], MRP.Font.HudMicro, x + p, ly, stick and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted)
		T(l[2], MRP.Font.HudText, x + w - p, ly - S(2), l[3], TEXT_ALIGN_RIGHT)
	end
end

hook.Add("HUDPaint", "MRP_GlideConfig.Trial", function()
	if MRP.Settings.Get(GC.ID, "trial_hud") == false then return end

	local veh, st = trialVehicle()
	if not veh then
		gearSeen = nil
		return
	end

	stick = MRP.Sticker ~= nil and MRP.Sticker.Bar ~= nil and Draw.Screen ~= nil

	if stick then
		Draw.Screen(paintTrial, veh, st)
		stick = false
	else
		paintTrial(veh, st)
	end
end)

