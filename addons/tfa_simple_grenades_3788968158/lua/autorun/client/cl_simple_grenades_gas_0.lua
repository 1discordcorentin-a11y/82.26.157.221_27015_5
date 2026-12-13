-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/autorun/client/cl_simple_grenades_gas.lua
 
 
 

local blur = Material("pp/blurscreen")
local shown = 0

hook.Add("RenderScreenspaceEffects", "SimpleGrenades.Gas", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	 
	local target = ply:Alive() and ply:GetNW2Float("SGGas", 0) or 0
	shown = Lerp(math.min(1, FrameTime() * 4), shown, target)
	if shown < 0.01 then return end

	local k = shown
	local t = CurTime()

	 
	local pulse = 0.75 + 0.25 * math.sin(t * 2.3) * math.sin(t * 0.9)

	DrawColorModify({
		["$pp_colour_addr"] = 0.05 * k,
		["$pp_colour_addg"] = 0.02 * k,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = 0.03 * k,
		["$pp_colour_contrast"] = 1 - 0.18 * k,
		["$pp_colour_colour"] = 1 - 0.35 * k,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	})

	DrawMotionBlur(0.12, 0.75 * k, 0.01)

	if k > 0.15 then
		DrawMaterialOverlay("effects/water_warp01", 0.06 * k * pulse)
	end

	surface.SetMaterial(blur)
	surface.SetDrawColor(255, 255, 255, 255)
	local passes = math.ceil(3 * k)
	for i = 1, passes do
		blur:SetFloat("$blur", (i / passes) * 6 * k * pulse)
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	end
end)

 
 
 
 
 
 

local NO_DRAW = 4  

local function retirer()
	local mat = Material("particle/particle_flares/particle_flare_004b_mod_ob")
	if mat:IsError() then return end
	mat:SetInt("$flags", bit.bor(mat:GetInt("$flags") or 0, NO_DRAW))
	mat:Recompute()
end

retirer()
hook.Add("InitPostEntity", "SimpleGrenades.CorrectifFlash", function() retirer() end)

