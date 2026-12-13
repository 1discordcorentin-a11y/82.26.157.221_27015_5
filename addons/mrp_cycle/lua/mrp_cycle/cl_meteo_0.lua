-- oink.industries
-- lua source: addons/mrp_cycle/lua/mrp_cycle/cl_meteo.lua






























local C = MRP_Cycle
local M = C.Meteo

local CvFlakes = CreateClientConVar("mrp_meteo_flocons", "1", true, false,
	"Flocons de neige : 1 = tous, 0.5 = moitie, 0 = aucun (le sol blanchit quand meme).", 0, 1)

 
 
local function flakesOption()
	if not (MRP_Pause and MRP_Pause.AddOption) then return end

	MRP_Pause.AddOption({
		id = "meteo_flocons", section = "jeu", convar = "mrp_meteo_flocons", order = 80,
		label = "Flocons de neige",
		help = "La neige qui tombe. Coupée, le sol reste blanc.",
	})
end

flakesOption()
hook.Add("InitPostEntity", "MRP_Cycle.FlakesOption", flakesOption)

 
 
 

 
M.Orig = M.Orig or {}      
M.Info = M.Info            

 
if M.InfoForm ~= 2 then M.Info, M.InfoForm = nil, 2 end

local function lower(s) return string.lower(tostring(s or "")) end

 
local function worldInfo()
	if M.Info then return M.Info end

	local world = game.GetWorld()
	if not world or not world.GetMaterials then return {} end

	local list = {}

	for _, name in ipairs(world:GetMaterials() or {}) do
		local mat = Material(name)

		if mat and not mat:IsError() then
			local orig = M.Orig[lower(name)]

			





			local ref, base = mat, string.match(lower(name), "^maps/[^/]+/(.+)_wvt_patch$")

			if base then
				local b = Material(base)

				if b and not b:IsError() then ref = b end
			else
				 
				 
				 
				base = string.match(lower(name), "^maps/[^/]+/(.+)_%-?%d+_%-?%d+_%-?%d+$")
			end

			local t1 = orig and orig.t1 or ref:GetTexture("$basetexture")

			 
			 
			local blend = string.find(lower(ref:GetShader()), "worldvertextransition", 1, true) ~= nil
			local t2 = blend and (orig and orig.t2 or ref:GetTexture("$basetexture2")) or nil

			list[#list + 1] = {
				name = lower(name),
				base = base,
				prop = lower(ref:GetString("$surfaceprop")),
				prop2 = lower(ref:GetString("$surfaceprop2")),
				tex1 = t1 and not t1:IsError() and lower(t1:GetName()) or nil,
				tex2 = t2 and not t2:IsError() and lower(t2:GetName()) or nil,
			}
		end
	end

	 
	if #list > 0 then M.Info = list end

	return list
end

local function hasWord(text, list)
	for _, w in ipairs(list) do
		if string.find(text, w, 1, true) then return true end
	end

	return false
end

local function asSet(list)
	local set = {}
	for _, w in ipairs(list) do set[w] = true end
	return set
end

 
local OPEN_NEVER = { "water", "glass", "tools/", "carpet", "ceiling", "interior", "skybox", "nodraw" }

 
 
 
local function judge(info, rules)
	local forced = rules.overrides[info.name]

	if forced == nil and info.base then forced = rules.overrides[info.base] end

	if forced ~= nil then return forced and info.tex1 ~= nil, forced and info.tex2 ~= nil end

	local open = rules.open and rules.open[info.name]

	 
	local function layer(text, prop)
		if not text then return false end

		if open and not hasWord(text, OPEN_NEVER) then
			if not hasWord(text, rules.roads) then return true end
			if rules.roadMode == "traces" then return "route" end
			if rules.roadMode == "neige" then return true end
			return false
		end

		if hasWord(text, rules.spare) then return false end

		return rules.props[prop] == true or hasWord(text, rules.words)
	end

	if info.tex2 then
		return layer(info.tex1, info.prop), layer(info.tex2, info.prop2 ~= "" and info.prop2 or info.prop)
	end

	return layer((info.base or info.name) .. " " .. (info.tex1 or ""), info.prop), false
end

local function currentRules()
	return {
		overrides = M.Overrides(),
		props = asSet(M.Props()),
		words = M.Words(),
		spare = M.Spare(),
		open = M.OpenAir() and M.Open or nil,
		roads = M.RoadWords(),
		roadMode = M.RoadMode(),
	}
end

 
function M.RestoreGround()
	for _, o in pairs(M.Orig) do
		if o.mat then
			if o.t1 then o.mat:SetTexture("$basetexture", o.t1) end
			if o.t2 then o.mat:SetTexture("$basetexture2", o.t2) end
			if o.detail then o.mat:SetFloat("$detailblendfactor", o.detail) end
		end
	end

	M.Orig = {}
	M.Snowed = 0
end

 
function M.ApplyGround()
	M.RestoreGround()

	local snow = Material(M.SnowTexture()):GetTexture("$basetexture")

	if not snow or snow:IsError() then return end

	local tracks = Material(M.RoadTracks):GetTexture("$basetexture")

	if not tracks or tracks:IsError() then tracks = snow end

	local rules = currentRules()
	local count = 0

	for _, info in ipairs(worldInfo()) do
		local b1, b2 = judge(info, rules)

		if b1 or b2 then
			local mat = Material(info.name)
			local o = { mat = mat }

			if b1 then
				o.t1 = mat:GetTexture("$basetexture")
				mat:SetTexture("$basetexture", b1 == "route" and tracks or snow)
			end

			if b2 then
				o.t2 = mat:GetTexture("$basetexture2")
				mat:SetTexture("$basetexture2", b2 == "route" and tracks or snow)
			end

			 
			local detail = mat:GetTexture("$detail")

			if detail and not detail:IsError() then
				o.detail = mat:GetFloat("$detailblendfactor") or 1
				mat:SetFloat("$detailblendfactor", 0)
			end

			M.Orig[info.name] = o
			count = count + 1
		end
	end

	M.Snowed = count
end

local groundShown = false

local startOpenJob

local function syncGround(force)
	local want = M.Enabled() and M.GroundOn()

	 
	if want and M.OpenAir() and not M.Open then startOpenJob() end

	if want == groundShown and not force then return end

	groundShown = want

	if want then M.ApplyGround() else M.RestoreGround() end
end









M.Open = (M.OpenMap == game.GetMap()) and M.Open or nil

local OPEN_RATIO = 0.45     
local OPEN_NZ = 0.6
local FACES_PER_STEP = 300

local openCo
local trSky = { mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector() }
local probe = Vector()

local function seesSky(x, y, z)
	trSky.start:SetUnpacked(x, y, z)
	trSky.endpos:SetUnpacked(x, y, z + 32768)

	local tr = util.TraceLine(trSky)

	return tr.HitSky and not tr.StartSolid
end

local function scanFaces()
	local world = game.GetWorld()
	local surfs = world and world.GetBrushSurfaces and world:GetBrushSurfaces() or {}
	local total, open = {}, {}

	for i, surf in ipairs(surfs) do
		if not surf:IsSky() and not surf:IsNoDraw() and not surf:IsWater() then
			local mat = surf:GetMaterial()
			local verts = surf:GetVertices()
			local n = verts and #verts or 0

			if mat and n >= 3 then
				local name = lower(mat:GetName())

				 
				local nx, ny, nz, cx, cy, cz = 0, 0, 0, 0, 0, 0

				for k = 1, n do
					local a, b = verts[k], verts[k % n + 1]
					nx = nx + (a.y - b.y) * (a.z + b.z)
					ny = ny + (a.z - b.z) * (a.x + b.x)
					nz = nz + (a.x - b.x) * (a.y + b.y)
					cx, cy, cz = cx + a.x, cy + a.y, cz + a.z
				end

				local len = math.sqrt(nx * nx + ny * ny + nz * nz)

				if len > 1e-3 then
					local area = len * 0.5

					nx, ny, nz = nx / len, ny / len, nz / len
					cx, cy, cz = cx / n, cy / n, cz / n
					total[name] = (total[name] or 0) + area

					if math.abs(nz) > OPEN_NZ then
						 
						probe:SetUnpacked(cx + nx * 2, cy + ny * 2, cz + nz * 2)

						if bit.band(util.PointContents(probe), CONTENTS_SOLID) ~= 0 then nx, ny, nz = -nx, -ny, -nz end

						if nz > OPEN_NZ then
							local hits, tries = seesSky(cx, cy, cz + 4) and 1 or 0, 1

							if area > 128 * 128 and n >= 4 then
								for k = 1, 4 do
									local v = verts[math.floor((k - 1) * n / 4) + 1]
									tries = tries + 1
									if seesSky(v.x * 0.8 + cx * 0.2, v.y * 0.8 + cy * 0.2, v.z * 0.8 + cz * 0.2 + 4) then hits = hits + 1 end
								end
							end

							open[name] = (open[name] or 0) + area * hits / tries
						end
					end
				end
			end
		end

		if i % FACES_PER_STEP == 0 then coroutine.yield() end
	end

	local out, count = {}, 0

	for name, a in pairs(open) do
		if a >= (total[name] or a) * OPEN_RATIO then
			out[name] = true
			count = count + 1
		end
	end

	return out, count, #surfs
end

function startOpenJob()
	 
	if openCo or not IsValid(LocalPlayer()) then return end

	openCo = coroutine.create(scanFaces)

	local started = SysTime()

	hook.Add("Think", "MRP_Cycle.SolsOuverts", function()
		local ok, out, count, faces = coroutine.resume(openCo)

		if not ok then
			hook.Remove("Think", "MRP_Cycle.SolsOuverts")
			ErrorNoHalt("[mrp_cycle] sols a ciel ouvert : " .. tostring(out) .. "\n")
			M.Open = {}
			return
		end

		if coroutine.status(openCo) ~= "dead" then return end

		hook.Remove("Think", "MRP_Cycle.SolsOuverts")
		openCo = nil

		 
		if (faces or 0) == 0 then return end

		M.Open, M.OpenMap = out or {}, game.GetMap()

		print(("[mrp_cycle] sols a ciel ouvert : %d texture(s) sur %d faces, %.1f s"):format(
			count or 0, faces or 0, SysTime() - started))

		if groundShown then syncGround(true) end
	end)
end






local NATURAL = { grass = true, dirt = true, gravel = true, sand = true, rock = true, mud = true, snow = true }

function M.Candidates()
	local rules = currentRules()
	local out = {}

	for _, info in ipairs(worldInfo()) do
		local b1, b2 = judge(info, rules)

		if b1 or b2 or info.tex2 or NATURAL[info.prop] or NATURAL[info.prop2] then
			local short = string.match(info.name, "([^/]+)$") or info.name

			out[#out + 1] = {
				value = info.name,
				label = ("%s%s"):format(short, (b1 or b2) and " (blanchit)" or ""),
			}
		end
	end

	table.SortByMember(out, "label", true)

	return out
end

 
 
function M.OfProp(prop)
	local rules = currentRules()
	local out, seen = {}, {}

	for _, info in ipairs(worldInfo()) do
		local key = info.base or info.name

		if not seen[key] and (info.prop == prop or info.prop2 == prop) then
			seen[key] = true

			local b1, b2 = judge(info, rules)
			local short = string.match(key, "([^/]+)$") or key

			out[#out + 1] = {
				label = ("%s%s"):format(short, (b1 or b2) and " (blanchit)" or ""),
				data = key, snow = (b1 or b2) and 0 or 1,
			}
		end
	end

	table.SortByMember(out, "snow", true)

	return out
end

 
local RULE_KEYS = {
	neige_textures = true, neige_matieres = true, neige_mots = true,
	neige_epargne = true, neige_texture = true, neige_on = true,
	neige_dehors = true, neige_routes = true, neige_routes_mots = true,
}

hook.Add("MRP.SettingChanged", "MRP_Cycle.Meteo", function(addon, key)
	if addon ~= "mrp_cycle" or not RULE_KEYS[key] then return end

	timer.Create("MRP_Cycle.MeteoRules", 0.5, 1, function()
		if groundShown then syncGround(true) else syncGround() end
	end)
end)

 
 
 

local FLAKE = Material("particle/snow")

 
local RADIUS, NEAR, SIZE_MIN, SIZE_MAX = 650, 45, 0.9, 1.6
local STEP = 1 / 20

local level = 0            
local emitter
local nextStep, lastStep = 0, 0
local carry = 0






local camPos, camAt = nil, 0
local camVel = Vector()

hook.Add("RenderScene", "MRP_Cycle.Flocons", function(pos)
	local now = RealTime()
	local dt = now - camAt

	if camPos and dt > 0.001 and dt < 0.5 then
		local v = (pos - camPos) / dt

		if v:LengthSqr() > 4000 * 4000 then v = Vector() end

		camVel = LerpVector(math.min(dt * 6, 1), camVel, v)
	else
		camVel = Vector()
	end

	camPos, camAt = Vector(pos), now
end)

local maxLife = 9

 
local trUp = { mask = MASK_SOLID_BRUSHONLY, output = {}, start = Vector(), endpos = Vector() }
local trDown = { mask = MASK_SOLID_BRUSHONLY, output = {}, start = Vector(), endpos = Vector() }

local function spawnFlake(origin, light, wind, cam)
	 
	local r = RADIUS * math.random() ^ 1.4
	local a = math.random() * 6.2832
	local x = origin.x + math.cos(a) * r
	local y = origin.y + math.sin(a) * r

	local dx, dy = x - cam.x, y - cam.y

	local d2 = dx * dx + dy * dy

	if d2 < NEAR * NEAR then return end
	local z = origin.z + 48

	 
	trUp.start:SetUnpacked(x, y, z)
	trUp.endpos:SetUnpacked(x, y, z + 4000)

	local up = util.TraceLine(trUp)

	if up.StartSolid or not up.HitSky then return end

	local top = math.min(up.HitPos.z - 16, origin.z + math.Rand(150, 320))

	if top < z then top = z end

	 
	trDown.start:SetUnpacked(x, y, top)
	trDown.endpos:SetUnpacked(x, y, top - 3000)

	local down = util.TraceLine(trDown)
	local ground = down.Hit and down.HitPos.z or (top - 1500)

	 
	 
	local low = math.max(ground + 4, math.min(cam.z - 80, top))
	local zs = math.Rand(low, top)

	local speed = math.Rand(60, 100)
	local life = math.Clamp((zs - ground) / speed, 0.3, maxLife)

	local p = emitter:Add(FLAKE, Vector(x, y, zs))
	if not p then return end

	 
	 
	local size = math.Rand(SIZE_MIN, SIZE_MAX) * math.Clamp(math.sqrt(d2) / 250, 0.5, 1)

	p:SetVelocity(Vector(wind.x + math.Rand(-5, 5), wind.y + math.Rand(-5, 5), -speed))
	p:SetDieTime(life)
	p:SetStartAlpha(210)
	p:SetEndAlpha(180)
	p:SetStartSize(size)
	p:SetEndSize(size)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-1, 1))
	p:SetColor(light, light, light)
	p:SetAirResistance(0)
	p:SetGravity(vector_origin)
	p:SetCollide(false)
end

local function stopFlakes()
	if emitter then
		emitter:Finish()
		emitter = nil
	end
end

hook.Add("Think", "MRP_Cycle.Flocons", function()
	 
	if not M.FlakeRadius then return end

	local now = RealTime()

	if now < nextStep then return end

	local dt = math.min(now - lastStep, 0.25)

	lastStep, nextStep = now, now + STEP

	 
	 
	local target = M.Enabled() and math.max(M.FallTarget(), M.BgTarget and M.BgTarget() or 0) or 0

	level = math.Approach(level, target, dt / 20)

	local amount = level * CvFlakes:GetFloat()

	if amount <= 0.01 then
		if emitter and level <= 0 then stopFlakes() end
		return
	end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	





	if ply:GetNW2Int("AptInstID", 0) ~= 0 then
		stopFlakes()
		return
	end

	 
	local cam = (camPos and RealTime() - camAt < 1) and camPos or ply:EyePos()
	local origin = cam

	 
	 
	 
	local vel = Vector(camVel.x, camVel.y, 0)
	local spd = vel:Length()
	local fast = math.Clamp(spd / 1200, 0, 1)

	origin = origin + vel * 0.5
	maxLife = Lerp(fast, 9, 2)

	if not emitter then emitter = ParticleEmitter(origin, false) end
	if not emitter then return end

	emitter:SetPos(origin)

	 
	local day = C.Running and C.Running() and (C.GetFactors()) or 1
	local light = math.Round(255 * (0.22 + 0.78 * day))

	 
	 
	local t = CurTime() / 90
	local wind = Vector(math.sin(t) * 10, math.cos(t * 0.7) * 10, 0)

	RADIUS, NEAR = M.FlakeRadius(), M.FlakeNear()
	SIZE_MIN, SIZE_MAX = M.FlakeSize()

	carry = carry + M.FlakeRate() * amount * dt * (1 + 3 * fast)

	local n = math.min(math.floor(carry), 80)

	carry = carry - n

	local room = math.floor(M.FlakeCap() * CvFlakes:GetFloat()) - emitter:GetNumActiveParticles()

	if n > room then n = math.max(room, 0) end

	for _ = 1, n do spawnFlake(origin, light, wind, cam) end
end)

 
 
 

timer.Create("MRP_Cycle.MeteoSol", 1, 0, function()
	local ok, err = pcall(syncGround)

	if not ok then ErrorNoHalt("[mrp_cycle] meteo : " .. tostring(err) .. "\n") end
end)

 
if next(M.Orig) then
	groundShown = true
	timer.Simple(0, function() syncGround(true) end)
end

net.Receive(M.NetStatus, function()
	local text = MRP.Net.ReadString(2000)

	text = text .. ("\nSur ton écran : %d texture(s) blanchie(s), flocons à %d %%."):format(
		M.Snowed or 0, math.Round(level * CvFlakes:GetFloat() * 100))

	if M.OpenAir() then
		text = text .. (M.Open and ("\nSols à ciel ouvert : %d texture(s) de la carte."):format(table.Count(M.Open))
			or "\nSols à ciel ouvert : pas encore lus (au premier sol blanc).")
	end

	MRP.Confirm("État de la météo", text, nil, { confirmLabel = "Fermer", cancelLabel = "Retour" })
end)

