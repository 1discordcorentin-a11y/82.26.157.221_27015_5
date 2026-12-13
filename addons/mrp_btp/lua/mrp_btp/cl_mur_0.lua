-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_mur.lua













local B = MRP_BTP
local Draw = MRP.Draw

local DEBRIS_LIFE = 3

 
 
 

local blockMdl

local function block()
	if IsValid(blockMdl) then return blockMdl end

	blockMdl = ClientsideModel(B.Models.block, RENDERGROUP_BOTH)
	if not IsValid(blockMdl) then return nil end

	blockMdl:SetNoDraw(true)
	blockMdl:SetMaterial(B.Materials.dalle)

	local m = Matrix()
	m:Scale(Vector(B.BlockScale, B.BlockScale, B.BlockScale))
	blockMdl:EnableMatrix("RenderMultiply", m)

	return blockMdl
end

 
local function drawBlock(center, ang)
	local b = block()
	if not b then return end

	 
	local pos = LocalToWorld(-B.BlockCenter, angle_zero, center, ang)
	b:SetPos(pos)
	b:SetAngles(ang)
	b:SetupBones()
	b:DrawModel()
end

local function hash(ent, i, salt)
	local x = (ent:EntIndex() * 73856093 + i * 19349663 + salt * 83492791) % 2147483647
	x = (x * 1103515245 + 12345) % 2147483648
	return x / 2147483648
end

 
local function slotTransform(ent, i, state)
	local lpos = B.SlotLocal(i)
	local lang = Angle(0, 0, 0)

	if state == B.S_CROOKED then
		lpos = lpos + Vector((hash(ent, i, 1) - 0.5) * 4, (hash(ent, i, 4) - 0.5) * 3, 1.5)
		lang = Angle(0, (hash(ent, i, 2) - 0.5) * 12, (hash(ent, i, 3) - 0.5) * 12)
	end

	return ent:LocalToWorld(lpos), ent:LocalToWorldAngles(lang)
end

 
 
 

local function collapse(ent)
	for i = 0, B.WALL_SLOTS - 1 do
		local pos, ang = slotTransform(ent, i, B.S_ALIGNED)
		local p = ents.CreateClientProp(B.Models.block)
		if IsValid(p) then
			p:SetPos(pos)
			p:SetAngles(ang)
			p:SetMaterial(B.Materials.dalle)
			p:Spawn()
			p:SetModelScale(B.BlockScale, 0)
			p:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

			local phys = p:GetPhysicsObject()
			if IsValid(phys) then
				 
				local row = math.floor(i / B.WALL_COLS)
				phys:SetVelocity(ent:GetForward() * math.Rand(-60, 60) + VectorRand() * 30 + Vector(0, 0, 40 + row * 30))
				phys:AddAngleVelocity(VectorRand() * 300)
			end

			SafeRemoveEntityDelayed(p, DEBRIS_LIFE + i * 0.05)
		end
	end
end

 
 
 

function B.DrawMur(ent)
	local state = ent:GetState()

	if state == B.S_DONE then
		local built = ent:GetBuiltAt()
		local fall = built + B.Num("mur_collapse")

		if CurTime() >= fall then
			if ent.mrpBTPFallen ~= built then
				ent.mrpBTPFallen = built
				if EyePos():DistToSqr(ent:GetPos()) < 2000 * 2000 then collapse(ent) end
			end
			return
		end

		for i = 0, B.WALL_SLOTS - 1 do drawBlock(slotTransform(ent, i, B.S_ALIGNED)) end
		return
	end

	local slots = ent:GetSlots()
	for i = 0, B.WALL_SLOTS - 1 do
		local s = B.TileState(slots, i)
		if s ~= B.S_EMPTY then
			if s == B.S_CROOKED then render.SetColorModulation(0.82, 0.82, 0.85) end
			drawBlock(slotTransform(ent, i, s))
			render.SetColorModulation(1, 1, 1)
		end
	end
end

function B.DrawMurGhost(ent)
	if ent:GetState() ~= B.S_ORDERED then return end
	if EyePos():DistToSqr(ent:GetPos()) > 1500 * 1500 then return end

	local slots = ent:GetSlots()
	local nextSlot = B.NextSlot(slots)
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 6)
	local coral = MRP.Color.Primary

	render.SetColorModulation(coral.r / 255, coral.g / 255, coral.b / 255)

	for i = 0, B.WALL_SLOTS - 1 do
		if B.TileState(slots, i) == B.S_EMPTY then
			render.SetBlend(i == nextSlot and (0.35 + 0.35 * pulse) or 0.08)
			drawBlock(slotTransform(ent, i, B.S_ALIGNED))
		end
	end

	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)

	 
	if B.IsWorker(LocalPlayer()) then
		render.SetColorModulation(1, 0.75, 0.35)
		render.SetBlend(0.25 + 0.25 * pulse)
		for i = 0, B.WALL_SLOTS - 1 do
			if B.TileState(slots, i) == B.S_CROOKED then drawBlock(slotTransform(ent, i, B.S_CROOKED)) end
		end
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
	end
end

function B.MurCleanup(ent) end

 
 
 

function B.DrawPalette(ent)
	local n = ent:GetCount()
	if n <= 0 or EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500 then return end

	for k = 1, n do
		drawBlock(ent:LocalToWorld(B.PalletBlockLocal(k)), ent:GetAngles())
	end
end

 
 
 

hook.Add("PostPlayerDraw", "MRP_BTP.Carry", function(ply)
	if not ply:GetNW2Bool(B.NW_BLOCK) or not ply:Alive() then return end

	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local lbone = ply:LookupBone("ValveBiped.Bip01_L_Hand")
	if not bone or not lbone then return end

	local r, l = ply:GetBonePosition(bone), ply:GetBonePosition(lbone)
	if not r or not l then return end

	 
	local ang = Angle(0, ply:EyeAngles().y, 0)
	drawBlock((r + l) / 2 + ang:Forward() * 6, ang)
end)

hook.Add("PostDrawOpaqueRenderables", "MRP_BTP.CarryView", function(depth, sky)
	if depth or sky then return end
	local me = LocalPlayer()
	if not IsValid(me) or not me:GetNW2Bool(B.NW_BLOCK) or me:ShouldDrawLocalPlayer() or not me:Alive() then return end

	local ang = EyeAngles()
	local flat = Angle(0, ang.y, 0)
	drawBlock(EyePos() + ang:Forward() * 26 + ang:Right() * 5 - ang:Up() * 15, flat)
end)

 
 
 

local function stickerCarry(text, font, w, h, y)
	local St = MRP.Sticker
	local d = MRP.SH(22)
	local gap = MRP.SH(8)
	local x = math.floor((ScrW() - (d + gap + w)) / 2)
	local cy = y + h / 2

	St.Icon("box", x + d / 2, cy, d, MRP.Color.Primary)
	St.Text(text, font, x + d + gap, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_BTP.CarryHint", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or not me:GetNW2Bool(B.NW_BLOCK) then return end

	local text = "Parpaing en main : touche d'usage sur le mur, à l'emplacement qui brille"
	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * 0.7)

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerCarry, text, font, w, h, y + padY)
		return
	end

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, MRP.Color.Text)
end)

 
 
 
 
 
 
 
 

local function murVise(me)
	local tr = util.TraceLine({
		start = me:EyePos(),
		endpos = me:EyePos() + me:GetAimVector() * 120,
		filter = me,
		mask = MASK_SHOT,
	})

	local e = tr.Entity
	if not IsValid(e) or e:GetClass() ~= B.Classes.mur or e:GetState() ~= B.S_ORDERED then return nil end

	local slots = e:GetSlots()
	for i = 0, B.WALL_SLOTS - 1 do
		if B.TileState(slots, i) == B.S_CROOKED then return e end
	end
end

local SK_NIVEAU = "mrp_btp.niveau"
local niveauCentre = false

local function stickerNiveau(x, y, w, h, pad, bulle, tol, centre)
	local St = MRP.Sticker

	St.Pill(x, y, w, h, MRP.Color.OverlayBg)

	local inner = w - h
	local zw = math.max(MRP.SH(6), inner * tol)
	Draw.RoundedBox(x + w / 2 - zw, y + pad, zw * 2, h - pad * 2, (h - pad * 2) / 2,
		centre and MRP.Color.Primary or MRP.Color.OverlayTrack)

	local tick = MRP.SH(2)
	Draw.RoundedBox(x + w / 2 - zw - tick / 2, y - MRP.SH(5), tick, MRP.SH(4), 1, MRP.Color.OverlayText)
	Draw.RoundedBox(x + w / 2 + zw - tick / 2, y - MRP.SH(5), tick, MRP.SH(4), 1, MRP.Color.OverlayText)

	 
	local bs = h - pad * 2
	local bcx = x + w / 2 + bulle * (inner / 2)
	local p = St.Push(bcx, y + h / 2, 1 + 0.45 * St.Bounce(St.Since(SK_NIVEAU), 0.3))
	St.Circle(bcx, y + h / 2, bs / 2 - MRP.SH(0.75), centre and MRP.Color.OverlayInk or MRP.Color.OverlayText)
	St.Pop(p)

	St.Text(centre and "Frappez !" or "Frappez quand la bulle est au centre", centre and MRP.Font.HudStrong or MRP.Font.HudMicro,
		x + w / 2, y + h + MRP.SH(6), centre and MRP.Color.OverlayText or MRP.Color.OverlaySoft,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "MRP_BTP.Niveau", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or not B.IsWorker(me) then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local wep = me:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= B.Tools.hammer then return end

	local wall = murVise(me)
	if not wall then return end

	local bulle = B.Bulle(wall, CurTime(), B.Num("niveau_vitesse"))
	local tol = B.Num("niveau_tolerance") / 100
	local centre = math.abs(bulle) <= tol

	local w, h = MRP.SH(240), MRP.SH(22)
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() * 0.56)
	local pad = MRP.SH(3)

	 
	 
	if MRP.Sticker and MRP.Draw.Screen then
		if centre and not niveauCentre then MRP.Sticker.Mark(SK_NIVEAU) end
		niveauCentre = centre
		MRP.Draw.Screen(stickerNiveau, x, y, w, h, pad, bulle, tol, centre)
		return
	end

	 
	Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local inner = w - h
	local zw = math.max(MRP.SH(6), inner * tol)
	Draw.RoundedBox(x + w / 2 - zw, y + pad, zw * 2, h - pad * 2, (h - pad * 2) / 2,
		centre and MRP.Color.Primary or MRP.Color.OverlayTrack)

	local tick = MRP.SH(2)
	Draw.RoundedBox(x + w / 2 - zw - tick / 2, y - MRP.SH(4), tick, MRP.SH(4), 1, MRP.Color.OverlayMuted)
	Draw.RoundedBox(x + w / 2 + zw - tick / 2, y - MRP.SH(4), tick, MRP.SH(4), 1, MRP.Color.OverlayMuted)

	 
	local bs = h - pad * 2
	local bx = x + w / 2 + bulle * (inner / 2) - bs / 2
	Draw.RoundedBox(bx, y + pad, bs, bs, bs / 2, centre and MRP.Color.OverlayInk or MRP.Color.OverlayText)

	draw.SimpleText(centre and "Frappez !" or "Frappez quand la bulle est au centre", MRP.Font.HudMicro,
		x + w / 2, y + h + MRP.SH(5), centre and MRP.Color.OverlayText or MRP.Color.OverlayMuted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

