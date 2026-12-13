-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_afk.lua






















MRP.AFK = MRP.AFK or {}

local NET_GESTE = "mrp_core.afk_geste"

local GESTE_ENTREE, GESTE_VOIX = 1, 2

local SILENCE = 20    
local PAS = 0.2       

local KEY_MAX = KEY_LAST or 106

local mouseX, mouseY
local nextSend = 0
local speaking = false

hook.Add("PlayerStartVoice", "MRP.AFK", function(ply)
	if ply == LocalPlayer() then speaking = true end
end)

hook.Add("PlayerEndVoice", "MRP.AFK", function(ply)
	if ply == LocalPlayer() then speaking = false end
end)

local function entree()
	local x, y = gui.MousePos()
	local moved = mouseX ~= nil and (x ~= mouseX or y ~= mouseY)

	mouseX, mouseY = x, y

	if moved and vgui.CursorVisible() then return true end

	if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) or input.IsMouseDown(MOUSE_MIDDLE) then
		return true
	end

	for key = 1, KEY_MAX do
		if input.IsKeyDown(key) then return true end
	end

	return false
end

timer.Create("MRP.AFK.Geste", PAS, 0, function()
	if not system.HasFocus() then
		mouseX = nil
		return
	end

	 
	 
	local vu = entree() and GESTE_ENTREE or 0

	if CurTime() < nextSend then return end

	if speaking then vu = bit.bor(vu, GESTE_VOIX) end
	if vu == 0 then return end

	nextSend = CurTime() + SILENCE

	net.Start(NET_GESTE)
		net.WriteUInt(vu, 2)
	net.SendToServer()
end)

