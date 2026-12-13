-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_m84nade/cl_init.lua
include("shared.lua")

 
 
local flash = { start = 0, blind = 0, deafEnd = 0 }

net.Receive("SimpleGrenades.Flash", function()
	local pos = net.ReadVector()
	local blind = net.ReadUInt(8) / 10
	local deaf = net.ReadUInt(8) / 10
	local now = CurTime()

	if blind > 0 then
		local left = math.max(0, flash.start + flash.blind - now)
		flash.start = now
		flash.blind = math.max(blind, left)

		local dl = DynamicLight(0)
		if dl then
			dl.pos = pos
			dl.r, dl.g, dl.b = 255, 255, 255
			dl.brightness = 6
			dl.size = 600
			dl.decay = 3000
			dl.dietime = now + 0.2
		end
	end

	if deaf > 0 then
		flash.deafEnd = math.max(flash.deafEnd, now + deaf)
		 
		LocalPlayer():SetDSP(deaf > 5 and 37 or deaf > 2.5 and 36 or 35, false)
	end
end)

hook.Add("Think", "SimpleGrenades.FlashDeaf", function()
	if flash.deafEnd > 0 and CurTime() >= flash.deafEnd then
		flash.deafEnd = 0
		local ply = LocalPlayer()
		if IsValid(ply) then ply:SetDSP(0, false) end
	end
end)

hook.Add("RenderScreenspaceEffects", "SimpleGrenades.FlashWhiteout", function()
	if flash.blind <= 0 then return end

	local t = (CurTime() - flash.start) / flash.blind
	if t >= 1 or not LocalPlayer():Alive() then
		flash.blind = 0
		return
	end

	 
	local k = t < 0.33 and 1 or 1 - (t - 0.33) / 0.67

	DrawColorModify({
		["$pp_colour_addr"] = 0,
		["$pp_colour_addg"] = 0,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = k * 0.4,
		["$pp_colour_contrast"] = 1 - k * 0.5,
		["$pp_colour_colour"] = 1 - k,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	})
	DrawMotionBlur(0.1, k * 0.9, 0.02)
end)

 
hook.Add("PostDrawHUD", "SimpleGrenades.FlashVeil", function()
	if flash.blind <= 0 then return end

	local t = (CurTime() - flash.start) / flash.blind
	if t >= 1 then return end

	local k = t < 0.33 and 1 or 1 - (t - 0.33) / 0.67
	surface.SetDrawColor(255, 255, 255, 255 * math.min(1, k * 1.15))
	surface.DrawRect(0, 0, ScrW(), ScrH())
end)

