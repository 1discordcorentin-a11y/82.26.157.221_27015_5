-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_terrasse.lua












local B = MRP_BTP
local Draw = MRP.Draw

 
 
 

local PILE_Z = 2.4    

function B.DrawTas(ent)
	local total = math.max(1, ent:GetTotal())
	local frac = ent:GetState() == B.S_ORDERED and ent:GetRemaining() / total or 1
	local k = 0.35 + 0.65 * frac

	local m = Matrix()
	m:Scale(Vector(k, k, PILE_Z * k))
	ent:EnableMatrix("RenderMultiply", m)
	ent:DrawModel()
end

 
 
 

local props = {}

local function prop(key, model, sx, sy, sz)
	if IsValid(props[key]) then return props[key] end

	local p = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(p) then return nil end

	p:SetNoDraw(true)
	local m = Matrix()
	m:Scale(Vector(sx, sy, sz))
	p:EnableMatrix("RenderMultiply", m)

	props[key] = p
	return p
end

local fleet = {}

timer.Create("MRP_BTP.FleetScan", 1, 0, function()
	fleet = {}
	for class in pairs(B.Engins) do
		for _, e in MRP.EachOfClass(class) do
			if e:GetNW2Bool(B.NW_ENGIN) then
				fleet[#fleet + 1] = e
				if not e.mrpBTPPlate and B.AttachEnginPlate then
					e.mrpBTPPlate = true
					B.AttachEnginPlate(e)
				end
			end
		end
	end
end)

local function armOf(veh)
	return veh.tdArm or veh:GetArmAngle()
end

local function toolOf(veh)
	return veh.tdTool or (veh.GetToolValue and veh:GetToolValue()) or 0
end

 
 
 
 

local STONES = { "models/props_junk/rock001a.mdl", "models/props_debris/concrete_chunk05g.mdl", "models/props_debris/concrete_chunk09a.mdl" }
local GRAVITY = 600

 
 
local function stones(from, target, count, spread)
	for k = 1, count do
		local p = ents.CreateClientProp(STONES[k % #STONES + 1])
		if IsValid(p) then
			p:SetPos(from + VectorRand() * (spread or 10))
			p:SetAngles(AngleRand())
			p:Spawn()
			p:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			if k % 3 == 0 then p:SetModelScale(1.6, 0) end

			local phys = p:GetPhysicsObject()
			if IsValid(phys) then
				local vel
				if target then
					local t = math.Rand(0.45, 0.7)
					vel = (target + VectorRand() * 18 - from) / t + Vector(0, 0, 0.5 * GRAVITY * t)
				else
					vel = VectorRand() * 40 + Vector(0, 0, math.Rand(-20, 30))
				end
				phys:SetVelocity(vel)
				phys:AddAngleVelocity(VectorRand() * 400)
			end

			SafeRemoveEntityDelayed(p, 2.2 + k * 0.05)
		end
	end
end

local function play(pos, list, level, pitch)
	local snd = istable(list) and list[math.random(#list)] or list
	sound.Play(snd, pos, level or 80, pitch or math.random(92, 108), 1)
end

local function truckFor(pos)
	for _, veh in ipairs(fleet) do
		if IsValid(veh) and B.EnginRole(veh) == "tipper" and veh:GetPos():DistToSqr(pos) < 500 * 500 and B.OverBed(veh, pos) then return veh end
	end
end

local function bedCenter(truck)
	local bed = B.Engins[truck:GetClass()].bed
	return truck:LocalToWorld(B.BedLocal(truck, (bed.xmin + bed.xmax) / 2, bed.floor + 10, 0, armOf(truck)))
end

local function heapWorld(veh)
	local lpos = B.HeapLocal(veh, armOf(veh), toolOf(veh))
	return veh:LocalToWorld(lpos)
end

local function onLoadChange(veh, before, after)
	local role = B.EnginRole(veh)

	if role == "loader" then
		local at = heapWorld(veh)
		if after > before then
			 
			play(at, B.Sounds.scoop, 78)
			play(at, B.Sounds.rockfall, 72, math.random(110, 125))
			stones(at + Vector(0, 0, 10), nil, 4, 16)
		else
			 
			local truck = truckFor(at)
			play(at, B.Sounds.rockfall, 82)
			if truck then
				stones(at, bedCenter(truck), 10, 12)
			else
				stones(at, nil, 10, 14)
				play(at - Vector(0, 0, 60), B.Sounds.pour, 80)
			end
		end
	elseif role == "tipper" then
		local def = B.Engins[veh:GetClass()]
		if after > before then
			play(bedCenter(veh), B.Sounds.pour, 82, math.random(80, 95))
		elseif after < before then
			 
			local tail = veh:LocalToWorld(B.BedLocal(veh, def.bed.xmin + 10, def.bed.floor + 20, 0, armOf(veh)))
			local out = veh:LocalToWorld(Vector(def.bed.xmin - 140, 0, def.bed.floor - 40))
			play(tail, B.Sounds.deliver, 85)
			play(tail, B.Sounds.rockfall, 85, math.random(80, 95))
			stones(tail, out, 14, 24)
		end
	end
end

hook.Add("Think", "MRP_BTP.LoadEvents", function()
	local eye = EyePos()
	for _, veh in ipairs(fleet) do
		if IsValid(veh) then
			local now = veh:GetNW2Int(B.NW_LOAD, 0)
			local before = veh.mrpBTPSeenLoad
			veh.mrpBTPSeenLoad = now
			if before and before ~= now and veh:GetPos():DistToSqr(eye) < 2500 * 2500 then onLoadChange(veh, before, now) end
		end
	end
end)

 
 
 

hook.Add("PostDrawOpaqueRenderables", "MRP_BTP.Loads", function(depth, sky)
	if depth or sky then return end

	local eye = EyePos()

	for _, veh in ipairs(fleet) do
		if IsValid(veh) and not veh:IsDormant() and veh:GetPos():DistToSqr(eye) < 3000 * 3000 then
			local load = veh:GetNW2Int(B.NW_LOAD, 0)
			local def = B.Engins[veh:GetClass()]

			if load > 0 and def.role == "loader" then
				 
				local p = prop("scoop", B.Models.scoop, 0.45, 0.72, 2.2)
				if p then
					local lpos, pitch = B.HeapLocal(veh, armOf(veh), toolOf(veh))
					p:SetPos(veh:LocalToWorld(lpos))
					p:SetAngles(veh:LocalToWorldAngles(Angle(-pitch, 0, 0)))
					p:SetupBones()
					p:DrawModel()
				end
			elseif load > 0 and def.role == "tipper" then
				local p = prop("load", B.Models.load, 0.75, 0.8, 1.8)
				if p then
					local arm = armOf(veh)
					local bed = def.bed
					local cap = math.max(load, B.Int("benne_godets"))
					local ang = veh:LocalToWorldAngles(Angle(-arm, 0, 0))

					for k = 1, load do
						 
						local bx = bed.xmax - (bed.xmax - bed.xmin) * (k - 0.5) / cap
						p:SetPos(veh:LocalToWorld(B.BedLocal(veh, bx, bed.floor + 6, 0, arm)))
						p:SetAngles(ang)
						p:SetupBones()
						p:DrawModel()
					end
				end
			end
		end
	end
end)

 
 
 







local activeUntil, active = 0, false

function B.DechargeActive()
	if CurTime() < activeUntil then return active end
	activeUntil = CurTime() + 0.5
	active = false

	for _, t in MRP.EachOfClass(B.Classes.tas) do
		if t:GetState() == B.S_ORDERED then active = true return true end
	end

	for class, def in pairs(B.Engins) do
		if def.role == "tipper" then
			for _, v in MRP.EachOfClass(class) do
				if v:GetNW2Int(B.NW_LOAD, 0) > 0 then active = true return true end
			end
		end
	end

	return false
end

 
 
function B.DrawDecharge(ent)
	if not B.DechargeActive() then return end
	if EyePos():DistToSqr(ent:GetPos()) > 3000 * 3000 then return end

	local r = B.Num("decharge_radius")
	local scale = 1
	local tr = util.TraceLine({ start = ent:GetPos() + Vector(0, 0, 20), endpos = ent:GetPos() - Vector(0, 0, 200), filter = ent, mask = MASK_SOLID_BRUSHONLY })
	local pos = (tr.Hit and tr.HitPos or ent:GetPos()) + Vector(0, 0, 1)
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 2.5)

	cam.Start3D2D(pos, Angle(0, 0, 0), scale)
		Draw.Arc(0, 0, r, 6, 0, 360, MRP.Alpha(MRP.Color.Warning, 45 + 30 * pulse))
		Draw.Circle(0, 0, r - 3, MRP.Alpha(MRP.Color.Warning, 6))
	cam.End3D2D()
end

 
 
 

function B.AttachEnginPlate(veh)
	local def = B.Engins[veh:GetClass()]

	MRP.World.Attach(veh, {
		icon = "key",
		maxDist = 500,
		 
		relevant = false,
		update = function(p, e)
			p.title = def.name .. " du chantier"
			p.tone = "default"
			p.progress, p.progressLabel = nil, nil

			local load = e:GetNW2Int(B.NW_LOAD, 0)
			if def.role == "forklift" then
				p.subtitle = "Fourches ↑↓ - palettes de parpaings"
			elseif def.role == "loader" then
				p.subtitle = load > 0 and "Godet plein : videz-le dans une benne" or "Bras ↑↓, godet : clic gauche / droit"
				if load > 0 then p.tone = "warning" end
			else
				local cap = B.Int("benne_godets")
				p.subtitle = ("Benne %d/%d"):format(load, cap) .. (load > 0 and " : basculez-la à la décharge (↑)" or "")
				if load > 0 then
					p.progress = load / cap
					p.progressLabel = ("%d/%d"):format(load, cap)
					p.tone = "warning"
				end
			end

			if not B.IsWorker(LocalPlayer()) then p.subtitle = "Réservé aux ouvriers" end
		end,
	})
end

hook.Add("EntityRemoved", "MRP_BTP.EnginPlate", function(ent)
	if ent.mrpBTPPlate then MRP.World.Detach(ent) end
end)

 
 
 
 
 
 
 

local function carriedPalette(veh)
	for _, p in MRP.EachOfClass(B.Classes.palette) do
		if p:GetParent() == veh then return p end
	end
end

local function hintFor(veh)
	local def = B.Engins[veh:GetClass()]
	local load = veh:GetNW2Int(B.NW_LOAD, 0)

	if def.role == "forklift" then
		local pal = carriedPalette(veh)
		if not IsValid(pal) then return "Fourches baissées, avancez sous une palette : elle s'accroche", false end
		if veh:GetArmAngle() < 10 then return "Palette accrochée : levez les fourches (↑) pour rouler", true end
		return "Posez-la au pied du mur : baissez les fourches à fond (↓)", true
	end

	if def.role == "loader" then
		if load > 0 then return "Godet plein : bras levé (↑) au-dessus d'une benne, puis clic droit pour vider", true end
		return "Bras baissé (↓), roulez dans le tas : le godet se remplit tout seul", false
	end

	local cap = B.Int("benne_godets")
	if load >= cap then return ("Benne pleine %d/%d : à la décharge, levez la benne (↑)"):format(load, cap), true end
	if load > 0 then return ("Benne %d/%d : encore un godet, ou direction la décharge (↑ pour vider)"):format(load, cap), true end
	return "Garez la benne à côté de la chargeuse : elle y vide son godet", false
end






local SK_HINT = "mrp_btp.driver"
local driver = { text = nil, tenth = -1, label = "" }

local function stickerDriver(veh)
	local St = MRP.Sticker
	local SH = MRP.SH
	local cx = math.floor(ScrW() / 2)
	local y = math.floor(ScrH() * 0.7)
	local f = MRP.Font.HudStrong

	local outAt = veh:GetNW2Float(B.NW_OUT, 0)
	if outAt > CurTime() then
		local left = outAt - CurTime()
		local total = math.max(0.1, B.Num("engin_out_time"))
		local tenth = math.floor(left * 10)
		if tenth ~= driver.tenth then
			driver.tenth = tenth
			driver.label = ("Hors de la zone de chantier : retour au parc dans %.1f s"):format(tenth / 10)
		end

		local lw = MRP.TextWidth(driver.label, f)
		local by = y - SH(18)
		St.Bar(cx - lw / 2, by, lw, SH(8), left / total, MRP.Color.Warning)
		St.Text(driver.label, f, cx, by - SH(6), MRP.Color.Warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end

	local text, strong = hintFor(veh)
	if text ~= driver.text then
		if driver.text then St.Mark(SK_HINT) end
		driver.text = text
	end

	local p = St.Push(cx, y + SH(8), 1 + 0.15 * St.Bounce(St.Since(SK_HINT), 0.3))
	St.Text(text, f, cx, y, strong and MRP.Color.Warning or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	St.Pop(p)
end

hook.Add("HUDPaint", "MRP_BTP.DriverHint", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me.GlideGetVehicle then return end

	local veh = me:GlideGetVehicle()
	if not IsValid(veh) or not veh:GetNW2Bool(B.NW_ENGIN) or not B.Engins[veh:GetClass()] then return end
	if me.GlideGetSeatIndex and me:GlideGetSeatIndex() ~= 1 then return end

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerDriver, veh)
		return
	end

	 
	local outAt = veh:GetNW2Float(B.NW_OUT, 0)
	if outAt > CurTime() then
		local left = outAt - CurTime()
		local total = math.max(0.1, B.Num("engin_out_time"))
		local label = ("Hors de la zone de chantier : retour au parc dans %.1f s"):format(left)
		local f = MRP.Font.HudStrong
		local lw, lh = MRP.TextSize(label, f)
		local px, py = MRP.SH(12), MRP.SH(7)
		local bh = MRP.SH(3)
		local bw = lw + px * 2
		local bx = math.floor((ScrW() - bw) / 2)
		local by = math.floor(ScrH() * 0.7) - lh - py * 2 - bh - MRP.SH(10)

		Draw.RoundedBox(bx, by, bw, lh + py * 2 + bh + MRP.SH(4), MRP.SH(MRP.Radius.MD), MRP.Alpha(MRP.Color.Surface, 235))
		Draw.Text(label, f, bx + px, by + py, MRP.Color.Warning)
		local track = bw - px * 2
		Draw.RoundedBox(bx + px, by + py + lh + MRP.SH(3), track, bh, bh / 2, MRP.Color.ControlBgHover)
		Draw.RoundedBox(bx + px, by + py + lh + MRP.SH(3), math.max(bh, track * left / total), bh, bh / 2, MRP.Color.Warning)
	end

	local text, strong = hintFor(veh)
	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * 0.7)

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, strong and MRP.Color.Warning or MRP.Color.Text)
end)

 
 
 

hook.Add("PostDrawTranslucentRenderables", "MRP_BTP.Zone", function(depth, sky)
	if depth or sky then return end
	if GetGlobal2Float("mrpBTPZoneShow", 0) < CurTime() or not GetGlobal2Bool("mrpBTPZone") then return end
	if not LocalPlayer():IsSuperAdmin() then return end

	local a, b = GetGlobal2Vector("mrpBTPZonea"), GetGlobal2Vector("mrpBTPZoneb")
	local z0, z1 = math.min(a.z, b.z) - 20, math.max(a.z, b.z) + 300
	local x0, x1 = math.min(a.x, b.x), math.max(a.x, b.x)
	local y0, y1 = math.min(a.y, b.y), math.max(a.y, b.y)
	local col = MRP.Color.Warning

	local corners = { Vector(x0, y0, 0), Vector(x1, y0, 0), Vector(x1, y1, 0), Vector(x0, y1, 0) }
	for i, c in ipairs(corners) do
		local n = corners[i % 4 + 1]
		render.DrawLine(Vector(c.x, c.y, z0), Vector(n.x, n.y, z0), col, false)
		render.DrawLine(Vector(c.x, c.y, z1), Vector(n.x, n.y, z1), col, false)
		render.DrawLine(Vector(c.x, c.y, z0), Vector(c.x, c.y, z1), col, false)
	end
end)

