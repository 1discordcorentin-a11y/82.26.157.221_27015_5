-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_fx.lua












local M = MRP_Medic

M.FxEvents = M.FxEvents or {}

local function fx() return MRP.Fx end

local function posOf(ent)
	if not IsValid(ent) then return nil end

	return ent:WorldSpaceCenter() + Vector(0, 0, 14)
end

local function notify(text, kind)
	if MRP.Notify then MRP.Notify(text, kind or "info", 4) end
end

local function float(ent, text, tone)
	local F, pos = fx(), posOf(ent)

	if F and F.FloatText and pos then
		F.FloatText(pos, text, { ton = tone })
		return true
	end
end

local HANDLERS = {}

 
HANDLERS.saved = function(ent)
	M.FxEvents.saved = CurTime()

	local F = fx()

	if F and F.Stamp then
		F.Stamp("Vie sauvée !", "record")
		if F.Burst and posOf(ent) then F.Burst(posOf(ent), "etincelles", { n = 18 }) end
	else
		notify("Vie sauvée !", "success")
	end

	surface.PlaySound(M.Config.Sounds.Saved)
end

HANDLERS.stabilized = function(ent)
	local F = fx()

	if F and F.Stamp then F.Stamp("Stabilisé", "ok") else notify("Patient stabilisé.", "success") end
end

 
 
 
local function mine()
	return RealTime() - (M.FxEvents.inGameAt or -10) < 0.75
end

local function floatScreen(text, tone)
	local F = fx()
	if F and F.FloatText then
		F.FloatText({ x = ScrW() / 2, y = ScrH() * 0.62 }, text, { ton = tone })
		return true
	end
end

HANDLERS.wound = function(ent, n, text)
	local label = n > 0 and ("+%d s"):format(n) or "Soigné"

	if mine() then
		local done = (text ~= "" and text or "Blessure") .. " soignée"
		if not floatScreen(n > 0 and (done .. "  " .. label) or done, "ok") then notify(done .. ".", "success") end
		return
	end

	if not float(ent, label, "ok") then notify(text ~= "" and (text .. " soignée.") or "Blessure soignée.", "success") end
end

HANDLERS.miss = function(ent, n)
	float(ent, n > 0 and ("Raté  -%d s"):format(n) or "Raté", "ko")

	local F = fx()
	if F and F.Shake then F.Shake(1, 0.2) end
end

HANDLERS.shock = function(ent, _, text)
	M.FxEvents.shock = CurTime()

	local F = fx()

	if F then
		if F.FloatText and posOf(ent) then F.FloatText(posOf(ent), text ~= "" and text or "Dégagez !", { ton = "rare", taille = 42 }) end
		if F.Burst and posOf(ent) then F.Burst(posOf(ent), "etincelles", { n = 14, force = 1.2 }) end
		if F.Shake then F.Shake(3, 0.35) end
	end
end

HANDLERS.gain = function(ent, n)
	M.FxEvents.gain = CurTime()
	M.FxEvents.gainN = n

	local F = fx()
	if F and F.FloatText then F.FloatText({ x = ScrW() / 2, y = ScrH() * 0.62 }, ("+%d s"):format(n), { ton = "ok" }) end
end

HANDLERS.step = function(ent, n, text)
	M.FxEvents.step = CurTime()

	if mine() and n > 1 and floatScreen(("Réussi, maintenant : %s"):format(text), "ok") then return end
	if not float(ent, text, "ok") then notify(text, "info") end
end

HANDLERS.mission = function(ent, n, text)
	local F = fx()

	if F and F.Stamp then F.Stamp(text ~= "" and text or "Urgence", "rare") end

	surface.PlaySound(M.Config.Sounds.Beep)
end

HANDLERS.money = function(_, n, text)
	local F = fx()

	if F and F.Money then F.Money(n, { motif = text }) else notify(("%s : %s"):format(text, MRP.Money(n)), "success") end
end

net.Receive("mrp_medic.fx", function()
	local kind = net.ReadString()
	local ent = net.ReadEntity()
	local n = net.ReadFloat()
	local text = net.ReadString()

	local fn = HANDLERS[kind]
	if not fn then return end

	local ok, err = pcall(fn, ent, n, text)
	if not ok then ErrorNoHalt("[mrp_medic] effet " .. kind .. " : " .. tostring(err) .. "\n") end
end)

