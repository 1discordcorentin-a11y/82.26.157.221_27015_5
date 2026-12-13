-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_nitro.lua












MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local SND_START = "modernlyrp/tuning/nitro_depart.ogg"
local SND_LOOP = "modernlyrp/tuning/nitro_souffle.wav"
local SND_END = "modernlyrp/tuning/nitro_fin.ogg"

 
 
local FLAME_RANGE = 1500 * 1500

 
 
local FLAME_COLOR = Color(35, 204, 255)
local SMOKE_COLOR = Color(40, 40, 40, 60)

local BEAM = Material("effects/laser_tracer")
local GLOW = Material("sprites/light_glow02_add")
local FLAMES = {}

for i = 1, 5 do FLAMES[i] = Material("modernlyrp/tuning/nitro/flamelet" .. i) end

 
 
 

 
T.NitroTracked = T.NitroTracked or {}
local tracked = T.NitroTracked

 
 
 
timer.Create("mrp_tuning.NitroScan", 0.25, 0, function()
	for _, e in MRP.EachWith("IsGlideVehicle") do
		if not tracked[e] and T.HasNitro(e) then
			tracked[e] = { on = false }
		end
	end
end)

local function stopLoop(data)
	if data.loop then
		data.loop:Stop()
		data.loop = nil
	end
end

local function setOn(ent, data, on)
	if data.on == on then return end

	data.on = on

	local vol = MRP_Tuning.PlayerVehicleVolume and MRP_Tuning.PlayerVehicleVolume("carVolume") or 1

	if on then
		ent:EmitSound(SND_START, 75, 100, vol)

		data.loop = CreateSound(ent, SND_LOOP)
		data.loop:SetSoundLevel(70)
		data.loop:PlayEx(0.8 * vol, 100)
	else
		stopLoop(data)
		ent:EmitSound(SND_END, 70, 100, 0.8 * vol)
	end
end

hook.Add("Think", "mrp_tuning.Nitro", function()
	for ent, data in pairs(tracked) do
		if not IsValid(ent) then
			stopLoop(data)
			tracked[ent] = nil
		elseif not T.HasNitro(ent) then
			setOn(ent, data, false)
			tracked[ent] = nil
		else
			 
			 
			setOn(ent, data, ent:GetNW2Bool(T.NW_NITRO_ON, false) and not ent:IsDormant())
		end
	end
end)

 
 
 

 
 
 
local function tipsOf(ent)
	if ent.mrpNitroTips then return ent.mrpNitroTips end

	local out = {}
	local measured = T.ExhaustAnchors and T.ExhaustAnchors[ent:GetClass()]

	if measured and istable(measured.tips) and #measured.tips > 0 then
		for _, e in ipairs(measured.tips) do
			out[#out + 1] = { pos = e.pos, dir = Vector(-1, 0, 0) }
		end
	else
		for _, v in ipairs(istable(ent.ExhaustOffsets) and ent.ExhaustOffsets or {}) do
			if isvector(v.pos) then
				local ang = v.ang or v.angle or angle_zero
				out[#out + 1] = { pos = v.pos, dir = ang:Forward(), group = v.ifBodygroupId, sub = v.ifSubModelId }
			end
		end
	end

	ent.mrpNitroTips = out

	return out
end

local function drawFlames(ent, eye)
	if ent:GetPos():DistToSqr(eye) > FLAME_RANGE then return end

	local flicker = math.Rand(0.8, 1.2)
	local len = 22 * flicker + math.min(ent:GetVelocity():Length() * 0.02, 18)

	for _, tip in ipairs(tipsOf(ent)) do
		if not tip.group or ent:GetBodygroup(tip.group) == (tip.sub or 0) then
			local pos = ent:LocalToWorld(tip.pos)
			local dir = ent:LocalToWorldAngles(tip.dir:Angle()):Forward()
			local tail = pos + dir * len

			render.SetMaterial(BEAM)
			render.DrawBeam(pos, tail + dir * 12, 40, 1, 0, SMOKE_COLOR)
			render.DrawBeam(pos, tail, 9 * flicker, 1, 0, FLAME_COLOR)

			render.SetMaterial(FLAMES[math.random(5)])
			render.DrawSprite(pos + dir * 4, 12 * flicker, 12 * flicker, FLAME_COLOR)

			render.SetMaterial(GLOW)
			render.DrawSprite(pos, 26, 26, FLAME_COLOR)
		end
	end
end

hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.Nitro", function(depth, skybox)
	if depth or skybox then return end
	if next(tracked) == nil then return end

	local eye = EyePos()

	for ent, data in pairs(tracked) do
		if data.on and IsValid(ent) then drawFlames(ent, eye) end
	end
end)

 
 
 

 
function T.NitroKey()
	return MRP.Keys and MRP.Keys.Entries["glide_mrp_nitro"] and MRP.Keys.Get("glide_mrp_nitro") or 0
end

local told = setmetatable({}, { __mode = "k" })

timer.Create("mrp_tuning.NitroHint", 1, 0, function()
	local veh = Glide and Glide.currentVehicle
	if not IsValid(veh) or told[veh] or not T.HasNitro(veh) then return end

	local ply = LocalPlayer()
	if not (isfunction(ply.GlideGetSeatIndex) and ply:GlideGetSeatIndex() == 1) then return end

	told[veh] = true

	local key = T.NitroKey()

	if key > 0 then
		MRP.Notify(("Nitro équipée : maintenez %s pour pousser."):format(MRP.Keys.Name(key)), "info")
	else
		MRP.Notify("Nitro équipée : choisissez sa touche dans Touches ({touche:gm_showspare2}), section Véhicules.", "info")
	end
end)

