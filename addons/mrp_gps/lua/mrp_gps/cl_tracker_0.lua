-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_tracker.lua











local TR = MRP_GPS.Tracker

 
 
 

local function aimedVehicle()
	local me = LocalPlayer()

	if not IsValid(me) or not me:Alive() or me:InVehicle() then return nil end

	local tr = me:GetEyeTrace()

	if not tr.Hit or tr.HitPos:Distance(me:EyePos()) > TR.Reach then return nil end

	return TR.VehicleOf(tr.Entity)
end

local function provide()
	if not (MRP_Context and MRP_Context.Provide) then return end

	MRP_Context.Provide("mrp_gps.search", {
		label = "Fouiller",
		icon = "search",
		order = 30,
		canSee = function() return aimedVehicle() ~= nil end,
		run = function() RunConsoleCommand("mrp_gps_search") end,
	})
end

 
hook.Add("Initialize", "mrp_gps.Tracker", function() timer.Simple(0, provide) end)

if MRP_Context then provide() end






local searchSeen = 0

local function paintSearchSticker(title, frac, x, y, w)
	local St = MRP.Sticker
	local d = MRP.SH(30)
	local gap = MRP.SH(10)
	local cx, cy = x - gap - d / 2, y - MRP.SH(8)

	local age = St.Since("mrp_gps.search")
	local pushed = St.Push(cx, cy, 1 + 0.4 * St.Bounce(age, 0.35))

	St.Icon("search", cx, cy, d, MRP.Color.Primary)

	St.Pop(pushed)

	St.Text(title, MRP.Font.HudStrong, x, y - MRP.SH(6), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	St.Bar(x, y, w, MRP.SH(10), frac, MRP.Color.OverlayText)
end

 
hook.Add("HUDPaint", "mrp_gps.Search", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local finish = me:GetNW2Float("MRPGPSSearchEnd", 0)
	if finish <= 0 or finish < CurTime() then return end

	local len = math.max(me:GetNW2Float("MRPGPSSearchLen", 1), 0.01)
	local frac = math.Clamp(1 - (finish - CurTime()) / len, 0, 1)
	local w, h = MRP.SH(240), MRP.SH(8)
	local x, y = (ScrW() - w) / 2, ScrH() / 2 + MRP.SH(60)

	 
	if MRP.Sticker and MRP.Draw.Screen then
		if finish ~= searchSeen then
			searchSeen = finish
			MRP.Sticker.Mark("mrp_gps.search")
		end

		local d = MRP.SH(30) + MRP.SH(10)
		MRP.Draw.Screen(paintSearchSticker, TR.IsMechanic(me) and "Inspection du véhicule…" or "Fouille du véhicule…",
			frac, x + d / 2, y, w - d / 2)
		return
	end

	MRP.Draw.Text(TR.IsMechanic(me) and "Inspection du véhicule…" or "Fouille du véhicule…",
		MRP.Font.HudStrong, ScrW() / 2, y - MRP.SH(8), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	MRP.Draw.RoundedBox(x, y, w * frac, h, h / 2, MRP.Color.OverlayText)
end)

 
 
 

TR.Tracked = TR.Tracked or {}

 
function MRP_GPS.SetTracked(list)
	local out = {}

	for _, t in ipairs(istable(list) and list or {}) do
		if istable(t) and isnumber(t.x) and isnumber(t.y) then out[#out + 1] = t end
	end

	TR.Tracked = out
	TR.TrackedAt = RealTime()
end

function MRP_GPS.Tracked() return TR.Tracked end

hook.Add("MRP_GPS.MapMarkers", "mrp_gps.Tracker", function(add)
	 
	if not TR.TrackedAt or RealTime() - TR.TrackedAt > 30 then return end

	for _, t in ipairs(TR.Tracked) do
		local age = (t.age or 0) + math.floor(RealTime() - TR.TrackedAt)
		local label = t.label or "Véhicule"

		if t.police then label = label .. " (police)" end
		if age >= 3 then label = label .. (", il y a %d s"):format(age) end

		add({
			pos = Vector(t.x, t.y, t.z or 0),
			label = label,
			icon = t.police and "target" or "key",
			col = t.police and MRP.Color.Info or MRP.Color.Warning,
			showLabel = true,
			ptypeLabel = t.police and "Traceur police" or "Traceur",
			tracker = t,
		})
	end
end)

 
 
 








local PUFF = {}

function PUFF:Init(data)
	local wep = data:GetEntity()
	if not IsValid(wep) or not wep.MRPMuzzle then return end

	local pos, dir = wep:MRPMuzzle()
	local em = pos and ParticleEmitter(pos)
	if not em then return end

	for _ = 1, 7 do
		local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos + dir * math.Rand(0, 3))

		if p then
			p:SetVelocity(dir * math.Rand(30, 110) + VectorRand() * 12)
			p:SetAirResistance(140)
			p:SetGravity(Vector(0, 0, 6))
			p:SetDieTime(math.Rand(0.5, 1.1))
			p:SetStartAlpha(math.random(55, 85))
			p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(1.2, 2.2))
			p:SetEndSize(math.Rand(7, 12))
			p:SetRoll(math.Rand(0, 360))
			p:SetRollDelta(math.Rand(-1.5, 1.5))
			p:SetColor(235, 238, 240)
		end
	end

	em:Finish()
end

function PUFF:Think() return false end
function PUFF:Render() end

effects.Register(PUFF, "mrp_gps_puff")

