-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_matraque.lua












local P = MRP_Police

 
local SWAY = 4

local etat = { debut = 0, fin = 0 }

 
local function force()
	local now = CurTime()
	if now >= etat.fin then return 0 end

	local k = (etat.fin - now) / math.max(0.1, etat.fin - etat.debut)

	return k * k
end

net.Receive("mrp_police.Etourdi", function()
	local duree = net.ReadFloat()
	local from = net.ReadVector()

	etat.debut = CurTime()
	etat.fin = CurTime() + duree

	if MRP_ViewFX and MRP_ViewFX.PlayHit then MRP_ViewFX.PlayHit(from, 60, false, true) end
end)

local function couche(_ply, off, _dt, active)
	if not active then return end

	local k = force()
	if k <= 0 then return end

	local t = CurTime() - etat.debut

	off.p = off.p + math.sin(t * 6.1) * SWAY * 0.7 * k
	off.y = off.y + math.cos(t * 3.7) * SWAY * 0.8 * k
	off.r = off.r + math.sin(t * 4.9) * SWAY * 1.4 * k
end

local function poserCouche()
	if MRP_ViewFX and MRP_ViewFX.Layer then MRP_ViewFX.Layer("mrp_police.etourdi", couche) end
end

poserCouche()
hook.Add("InitPostEntity", "MRP_Police.Etourdi", poserCouche)

hook.Add("RenderScreenspaceEffects", "MRP_Police.Etourdi", function()
	local k = force()
	if k <= 0 then return end

	if not LocalPlayer():Alive() then
		etat.fin = 0
		return
	end

	DrawMotionBlur(0.12, 0.85 * k, 0.01)

	DrawColorModify({
		["$pp_colour_addr"] = 0,
		["$pp_colour_addg"] = 0,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = 0.04 * k,
		["$pp_colour_contrast"] = 1 - 0.15 * k,
		["$pp_colour_colour"] = 1 - 0.45 * k,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	})
end)

