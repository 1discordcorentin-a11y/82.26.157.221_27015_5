-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_death.lua





























local OVERLAY = "mrp_hud.death"

 
 
MRP_HUD.Death = MRP_HUD.Death or { alpha = 0, dead = false }

local state = MRP_HUD.Death

 
 
 

 
local function shouldBlackout()
	if not MRP_HUD.Opt("death_screen", true) then return false end

	local ply = LocalPlayer()
	if not IsValid(ply) then return false end

	 
	 
	if not ply.Alive then return false end

	return not ply:Alive()
end








local function advance()
	local dead = shouldBlackout()
	local target = dead and 1 or 0

	state.dead = dead

	if state.alpha == target then return end

	local fade = MRP_HUD.Opt("death_fade", 0)

	 
	if not isnumber(fade) or fade <= 0.01 then
		state.alpha = target
		return
	end

	local step = FrameTime() / fade

	state.alpha = math.Clamp(state.alpha + (dead and step or -step), 0, 1)
end

 
 
 
function MRP_HUD.IsBlackout()
	return state.alpha > 0.001
end








local function syncOverlay()
	if not MRP.Overlay then return end

	if state.dead then
		if not MRP.Overlay.Has(OVERLAY) then MRP.Overlay.Enter(OVERLAY) end
	elseif MRP.Overlay.Has(OVERLAY) then
		MRP.Overlay.Leave(OVERLAY)
	end
end

hook.Add("Think", "MRP_HUD.Death", function()
	advance()
	syncOverlay()

	 
	 
	if MRP_HUD.SyncDeathSound then MRP_HUD.SyncDeathSound() end
end)

 
 
 

hook.Add("HUDPaint", "MRP_HUD.DeathPaint", function()
	local a = state.alpha
	if a <= 0.001 then return end

	local black = MRP.Color.Black

	surface.SetDrawColor(black.r, black.g, black.b, math.floor(255 * a))
	surface.DrawRect(0, 0, ScrW(), ScrH())
end)












local MOD = {}

hook.Add("RenderScreenspaceEffects", "MRP_HUD.DeathFade", function()
	local a = state.alpha
	if a <= 0.001 then return end

	MOD["$pp_colour_addr"]       = 0
	MOD["$pp_colour_addg"]       = 0
	MOD["$pp_colour_addb"]       = 0
	MOD["$pp_colour_mulr"]       = 0
	MOD["$pp_colour_mulg"]       = 0
	MOD["$pp_colour_mulb"]       = 0
	MOD["$pp_colour_brightness"] = -0.5 * a
	MOD["$pp_colour_contrast"]   = 1 - a
	MOD["$pp_colour_colour"]     = 1 - a

	DrawColorModify(MOD)
end)

 
 
 






























state.muted = state.muted or false









local recent = {}
local RECENT_TTL = 30

 
local function listeners()
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end

	local rag = ply.GetRagdollEntity and ply:GetRagdollEntity()

	return ply, IsValid(rag) and rag or nil, Entity(0)
end

 
local function silenceRunning()
	local ply, rag, world = listeners()
	if not ply then return end

	local now = SysTime()

	for name, at in pairs(recent) do
		if now - at > RECENT_TTL then
			recent[name] = nil
		else
			ply:StopSound(name)

			if rag then rag:StopSound(name) end
			if IsValid(world) then world:StopSound(name) end
		end
	end
end

local function mute()
	if state.muted then return end

	state.muted = true

	silenceRunning()

	




	timer.Simple(0.1, function() if state.muted then silenceRunning() end end)
	timer.Simple(0.4, function() if state.muted then silenceRunning() end end)
end

local function unmute()
	state.muted = false
end

 
local function shouldMute()
	return state.dead and MRP_HUD.Opt("death_mute_sound", true) == true
end






function MRP_HUD.SyncDeathSound()
	if shouldMute() then
		mute()
	elseif state.muted then
		unmute()
	end
end






hook.Add("EntityEmitSound", "MRP_HUD.DeathSilence", function(data)
	if state.muted then return false end

	local name = data and data.SoundName
	if not name then return end

	local ent = data.Entity
	if not IsValid(ent) then return end

	local ply, rag, world = listeners()
	if not ply then return end

	 
	if ent == ply or (rag and ent == rag) or ent == world then
		recent[name] = SysTime()
	end
end)

 
 
 















hook.Add("DrawDeathNotice", "MRP_HUD.DeathNotice", function()
	if not MRP_HUD.Opt("death_notice", false) then return false end
end)

 
hook.Remove("HUDShouldDraw", "MRP_HUD.DeathNotice")

