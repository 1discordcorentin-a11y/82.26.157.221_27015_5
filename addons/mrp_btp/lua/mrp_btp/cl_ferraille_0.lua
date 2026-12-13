-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_ferraille.lua











local B = MRP_BTP
local Draw = MRP.Draw

local rebarMdl

local function rebar()
	if IsValid(rebarMdl) then return rebarMdl end
	rebarMdl = ClientsideModel(B.Models.rebar, RENDERGROUP_OPAQUE)
	if IsValid(rebarMdl) then rebarMdl:SetNoDraw(true) end
	return rebarMdl
end

local function fall(ent, i)
	local mark = ent:LocalToWorld(B.RebarMark(ent, i))
	local p = ents.CreateClientProp(B.Models.rebarCut)
	if not IsValid(p) then return end

	p:SetPos(mark + ent:GetUp() * 17)
	p:SetAngles(ent:GetAngles())
	p:Spawn()
	p:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

	local phys = p:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity(VectorRand() * 40 + ent:GetForward() * math.Rand(-50, 50) + Vector(0, 0, 30))
		phys:AddAngleVelocity(VectorRand() * 300)
	end

	sound.Play(B.Sounds.rebarFall[math.random(#B.Sounds.rebarFall)], mark, 72, math.random(95, 115))
	SafeRemoveEntityDelayed(p, 3)
end

function B.DrawFers(ent)
	if EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500 then return end

	local cut = ent:GetCut()

	 
	local prev = ent.mrpBTPPrevCut
	ent.mrpBTPPrevCut = cut
	if prev and prev ~= cut then
		for i = 0, B.REBARS - 1 do
			if B.BitSet(cut, i) and not B.BitSet(prev, i) then fall(ent, i) end
		end
	end

	local m = rebar()
	if not m then return end

	local up = ent:GetUp()

	for i = 0, B.REBARS - 1 do
		local base = B.RebarBase(i)
		m:SetPos(ent:LocalToWorld(base + Vector(0, 0, B.RebarLength / 2)))
		m:SetAngles(ent:GetAngles())
		m:SetupBones()

		if B.BitSet(cut, i) then
			 
			local mark = ent:LocalToWorld(B.RebarMark(ent, i))
			local old = render.EnableClipping(true)
			render.PushCustomClipPlane(-up, -up:Dot(mark))
			m:DrawModel()
			render.PopCustomClipPlane()
			render.EnableClipping(old)
		else
			m:DrawModel()
		end
	end
end

function B.DrawFersMarks(ent)
	if ent:GetState() ~= B.S_ORDERED then return end
	if EyePos():DistToSqr(ent:GetPos()) > 1200 * 1200 then return end

	local lit, cut = ent:GetLit(), ent:GetCut()
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 6)

	




	local ang = EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	for i = 0, B.REBARS - 1 do
		if B.BitSet(lit, i) and not B.BitSet(cut, i) then
			local mark = ent:LocalToWorld(B.RebarMark(ent, i))
			local prog = ent:GetNW2Float("mrpBTPc" .. i, 0)
			local coral = MRP.Alpha(MRP.Color.Primary, 170 + 85 * pulse)

			cam.Start3D2D(mark, ang, 0.1)
				 
				Draw.Stroke(-75, 0, 75, 0, 10, coral, true)
				 
				Draw.Arc(0, 0, 55 + pulse * 10, 7, 0, 360, MRP.Alpha(MRP.Color.Primary, 90 + 80 * pulse))
				if prog > 0 then
					Draw.Arc(0, 0, 38, 10, -90, -90 + 360 * prog, MRP.Color.Warning)
				end
			cam.End3D2D()
		end
	end
end

