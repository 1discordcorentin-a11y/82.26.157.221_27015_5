-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_tow.lua
















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local CFG = T.TowConfig
local Draw = MRP.Draw








local CABLE_MAT = CreateMaterial("mrp_tuning_tow_cable", "UnlitGeneric", {
	["$basetexture"] = "models/towtruck/metal_brosse",
	["$vertexcolor"] = "1",
	["$nocull"] = "1",
})

 
 
local STEEL = Vector(0.78, 0.8, 0.84)
local STEEL_FLOOR = 0.06

 
 
 

local trucks = {}
local nextScan = 0

local function scan()
	if CurTime() < nextScan then return trucks end
	nextScan = CurTime() + 0.5

	trucks = {}

	 
	for _, e in MRP.EachWith("IsGlideVehicle") do
		if T.IsTowTruck(e) then
			trucks[#trucks + 1] = e
			if T.TowProfile(e) and not e.mrpTowAnim then T.TowHookAnimations(e) end
		end
	end

	return trucks
end

function T.MyTowTruck()
	local me = LocalPlayer()

	for _, truck in ipairs(scan()) do
		if IsValid(truck) and truck:GetNW2Entity(T.NW_TOW_OWNER) == me then return truck end
	end
end







local function applyLift(truck)
	local prof = T.TowProfile(truck)
	if not prof then return end

	local lift = T.TowLift(truck)

	if truck.mrpTowLastLift ~= lift then
		truck.mrpTowLastLift = lift
		truck:SetPoseParameter(prof.pose, lift)
		truck:InvalidateBoneCache()
	end
end

function T.TowHookAnimations(truck)
	local base = truck.OnUpdateAnimations

	truck.mrpTowAnim = true
	truck.OnUpdateAnimations = function(self, ...)
		if base then base(self, ...) end

		self.mrpTowLastLift = nil
		applyLift(self)
	end
end

 
hook.Add("Think", "mrp_tuning.TowLift", function()
	for _, truck in ipairs(trucks) do
		if IsValid(truck) and not truck:IsDormant() then applyLift(truck) end
	end
end)

 
 
 

local SIDES = 6
local UP = Vector(0, 0, 1)

 
 
local function lightFor(n, top, bottom, side)
	local l = n.z >= 0 and LerpVector(n.z, side, top) or LerpVector(-n.z, side, bottom)

	return math.Clamp(l.x * STEEL.x + STEEL_FLOOR, 0, 1) * 255,
		math.Clamp(l.y * STEEL.y + STEEL_FLOOR, 0, 1) * 255,
		math.Clamp(l.z * STEEL.z + STEEL_FLOOR, 0, 1) * 255
end

 
local function drawCable(a, b, sag, radius)
	local len = a:Distance(b)
	if len < 1 then return end

	local n = sag > 0.5 and 10 or math.max(2, math.ceil(len / 40))
	local rings = {}

	for i = 0, n do
		local t = i / n
		local p = LerpVector(t, a, b)
		p.z = p.z - sag * 4 * t * (1 - t)
		rings[i] = p
	end

	render.SetMaterial(CABLE_MAT)
	mesh.Begin(MATERIAL_QUADS, n * SIDES)

	local okMesh = pcall(function()
		local prevPts, prevCols

		for i = 0, n do
			local p = rings[i]
			local dir = (rings[math.min(i + 1, n)] - rings[math.max(i - 1, 0)]):GetNormalized()
			local u = dir:Cross(UP)
			if u:LengthSqr() < 0.01 then u = Vector(1, 0, 0) end
			u:Normalize()
			local v = u:Cross(dir)

			local top = render.ComputeLighting(p, UP)
			local bottom = render.ComputeLighting(p, -UP)
			local side = render.ComputeLighting(p, u)

			local pts, cols = {}, {}

			for k = 0, SIDES do
				local ang = k / SIDES * math.pi * 2
				local normal = u * math.cos(ang) + v * math.sin(ang)

				pts[k] = p + normal * radius
				cols[k] = { lightFor(normal, top, bottom, side) }
			end

			if prevPts then
				local v0, v1 = (i - 1) / n * len / 6, i / n * len / 6

				for k = 0, SIDES - 1 do
					 
					local u0, u1 = k / SIDES + v0 * 0.5, (k + 1) / SIDES + v0 * 0.5
					local w0, w1 = k / SIDES + v1 * 0.5, (k + 1) / SIDES + v1 * 0.5
					local quad = {
						{ prevPts[k], prevCols[k], u0, v0 },
						{ prevPts[k + 1], prevCols[k + 1], u1, v0 },
						{ pts[k + 1], cols[k + 1], w1, v1 },
						{ pts[k], cols[k], w0, v1 },
					}

					for _, q in ipairs(quad) do
						mesh.Position(q[1])
						mesh.Color(q[2][1], q[2][2], q[2][3], 255)
						mesh.TexCoord(0, q[3], q[4])
						mesh.AdvanceVertex()
					end
				end
			end

			prevPts, prevCols = pts, cols
		end
	end)

	mesh.End()

	return okMesh
end

local hookModels = {}

local function hookModel(truck)
	local m = hookModels[truck]

	if not IsValid(m) then
		if not util.IsValidModel(T.TowHookModel) then return end

		m = ClientsideModel(T.TowHookModel, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end

		m:SetNoDraw(true)
		hookModels[truck] = m
	end

	return m
end

 
local function drawHookAt(truck, head, yaw)
	local m = hookModel(truck)
	if not m then return end

	m:SetPos(head)
	m:SetAngles(Angle(0, yaw, 0))
	m:SetupBones()
	m:DrawModel()
end

 
local function handPos(ply)
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local ang = EyeAngles()

		return EyePos() + ang:Forward() * 20 + ang:Right() * 9 - ang:Up() * 9
	end

	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = bone and ply:GetBoneMatrix(bone)

	return m and m:GetTranslation() or ply:GetShootPos()
end

local REST_DROP = 46     
local RADIUS = 0.9       

hook.Add("PostDrawOpaqueRenderables", "mrp_tuning.Tow", function(depth, sky)
	if depth or sky then return end

	local eye = EyePos()

	for _, truck in ipairs(scan()) do
		if IsValid(truck) and not truck:IsDormant() and eye:DistToSqr(truck:GetPos()) < 3000 * 3000 then
			local tip = T.TowBoomPos(truck)
			local car = T.TowedCar(truck)
			local holder = T.TowHolder(truck)

			if IsValid(car) then
				 
				local attach = car:LocalToWorld(car:GetNW2Vector(T.NW_TOW_ATTACH, Vector(car:OBBMaxs().x - 6, 0, 10)))
				 
				local yaw = car:GetAngles().y + 180
				local throat = Vector(T.TowHookThroat)
				throat:Rotate(Angle(0, yaw, 0))
				local head = attach - throat

				drawCable(tip, head, 0, RADIUS)
				drawHookAt(truck, head, yaw)

				 
				if not T.TowProfile(truck) then drawCable(tip, attach, 0, 2.5) end
			elseif IsValid(holder) then
				local hand = handPos(holder)
				local slack = math.max(0, T.TowCable() - tip:Distance(hand))

				drawCable(tip, hand, math.Clamp(slack * 0.12, 3, 40), RADIUS)
				drawHookAt(truck, hand, holder:EyeAngles().y + 90)
			else
				local head = tip - UP * REST_DROP

				drawCable(tip, head, 0, RADIUS)
				drawHookAt(truck, head, truck:GetAngles().y)
			end
		end
	end
end)

hook.Add("EntityRemoved", "mrp_tuning.Tow", function(ent)
	local m = hookModels[ent]

	if IsValid(m) then m:Remove() end

	hookModels[ent] = nil
end)

 
 
 

local function useKey()
	return MRP.World and MRP.World.UseKey and MRP.World.UseKey() or "E"
end






local stHint = { key = "tuning.tow.hint", seen = 0 }
local stSplit, stSplitN = {}, 0

 
local function stSplitKey(text)
	local c = stSplit[text]

	if c == nil then
		local i = string.find(text, " : ", 1, true)
		c = (i and i <= 14) and { string.sub(text, 1, i - 1), string.sub(text, i + 4) } or false
		if stSplitN >= 64 then stSplit, stSplitN = {}, 0 end
		stSplit[text], stSplitN = c, stSplitN + 1
	end

	return c
end

local function stPaintHint(St, text, strong, sub, y)
	local now = RealTime()
	if text ~= stHint.text or now - stHint.seen > 0.3 then St.Mark(stHint.key) end
	stHint.text, stHint.seen = text, now

	local font = MRP.Font.HudStrong
	local split = strong and stSplitKey(text)
	local key, label = split and split[1], split and split[2] or text
	local gap = MRP.SH(8)
	local kw = key and (MRP.TextWidth(key, font) + MRP.SH(12)) or 0
	local tw, th = MRP.TextSize(label, font)
	local rowH = math.max(th, MRP.SH(18))
	local x = (ScrW() - (kw + (key and gap or 0) + tw)) / 2
	local cy = y + rowH / 2

	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since(stHint.key), 0.3))

	if key then
		St.Key(key, x, cy, true, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(label, font, x, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Pop(pushed)

	if sub then
		St.Text(sub, MRP.Font.HudText, ScrW() / 2, y + rowH + MRP.SH(6), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
local function stickerHint(text, strong, sub, y)
	local St = MRP.Sticker
	if not (St and St.Key) then return false end

	if MRP.Draw.Screen then
		MRP.Draw.Screen(stPaintHint, St, text, strong, sub, y)
	else
		stPaintHint(St, text, strong, sub, y)
	end

	return true
end

local function drawHint(text, strong, sub)
	if stickerHint(text, strong, sub, math.floor(ScrH() * 0.7)) then return end

	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * 0.7)

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, strong and MRP.Color.Warning or MRP.Color.Text)

	if sub then
		Draw.Text(sub, MRP.Font.HudText, ScrW() / 2, y + h + padY * 2 + MRP.SH(6), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
local function aimedCar(me, truck)
	local tr = util.TraceLine({
		start = me:GetShootPos(),
		endpos = me:GetShootPos() + me:GetAimVector() * CFG.HandReach,
		filter = me,
		mask = MASK_SHOT,
	})

	local car = T.TowVehicleOf(tr.Entity)
	if not car then return nil end

	local why = T.TowRefusal(car, truck)
	if why then return car, why end

	local lp = car:WorldToLocal(tr.HitPos)
	local mins, maxs = car:OBBMins(), car:OBBMaxs()

	if lp.x < maxs.x - (maxs.x - mins.x) * CFG.FrontShare then
		return car, "Visez le pare-chocs avant"
	end

	if tr.HitPos:Distance(T.TowBoomPos(truck)) > T.TowCable() then
		return car, "Le câble ne va pas jusque-là"
	end

	return car
end

local function carName(car)
	return car.PrintName or "la voiture"
end

 
function T.DrawTowHookHUD()
	local me = LocalPlayer()
	local truck

	for _, t in ipairs(scan()) do
		if IsValid(t) and T.TowHolder(t) == me then truck = t break end
	end

	if not truck then return end

	local dist = T.TowBoomPos(truck):Distance(me:GetShootPos())
	local cable = ("Câble : %d / %d, clic droit : ranger le crochet"):format(math.Round(dist), T.TowCable())
	local car, why = aimedCar(me, truck)

	if car and not why then
		drawHint("Clic gauche : accrocher " .. carName(car), true, cable)
	elseif car then
		drawHint(why, false, cable)
	else
		drawHint("Visez le pare-chocs avant d'une voiture", false, cable)
	end
end

hook.Add("HUDPaint", "mrp_tuning.TowHint", function()
	if MRP and MRP.Overlay and MRP.Overlay.Active() then return end   
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end
	if not T.IsTower or not T.IsTower(me) then return end

	 
	local veh = me.GlideGetVehicle and me:GlideGetVehicle()

	if IsValid(veh) then
		if T.IsTowTruck(veh) and T.TowedCar(veh) and (not me.GlideGetSeatIndex or me:GlideGetSeatIndex() == 1) then
			drawHint("Voiture en remorque : au garage, descendez et " .. useKey() .. " à l'arrière pour la déposer", false)
		end

		return
	end

	local wep = me:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == T.TowHookClass then return end

	 
	for _, truck in ipairs(scan()) do
		if IsValid(truck) and T.IsBehindTruck(truck, me:GetPos())
			and me:GetShootPos():Distance(T.TowBoomPos(truck)) < CFG.TakeReach + 40 then
			local holder = T.TowHolder(truck)
			local key = useKey()

			if T.TowedCar(truck) then
				drawHint(key .. " : déposer la voiture", true)
			elseif holder and holder ~= me then
				drawHint(holder:Nick() .. " tient le crochet", false)
			else
				drawHint(key .. " : prendre le crochet", true)
			end

			return
		end
	end
end)

