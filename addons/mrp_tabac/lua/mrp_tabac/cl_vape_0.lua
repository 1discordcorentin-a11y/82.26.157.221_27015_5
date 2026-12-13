-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_vape.lua








local T = MRP_Tabac
local V = T.Vape
local FX = T.Fumee

 

 
function V.ApplyModel(ent, has, liquid, detached)
	local level = math.Clamp(liquid / T.Num("vape_capacite"), 0, 1)

	 
	local now = RealTime()
	local dt = math.Clamp(now - (ent.IVFillAt or now), 0, 0.1)
	ent.IVFillAt = now
	ent.IVFill = (ent.IVFill or level) + (level - (ent.IVFill or level)) * (1 - math.exp(-dt * 8))
	level = ent.IVFill

	local fill = level > 0.0001 and 1 or 0
	local cotton = math.Clamp(math.floor((1 - level) * 4), 0, 4)

	ent:SetSequence("liquid")
	ent:SetCycle(0)
	ent:SetPoseParameter("fill", level)

	if detached then
		ent:SetBodygroup(1, fill)
		ent:SetBodygroup(2, cotton)
	else
		ent:SetBodygroup(1, has and 1 or 0)
		ent:SetBodygroup(2, has and fill or 0)
		ent:SetBodygroup(3, has and cotton + 1 or 0)
	end

	return level
end

local cottonMaterials, cottonShaders = {}, {}

 
function V.CottonMaterial(wear)
	local step = math.Clamp(math.floor(wear * 2 + 0.5), 0, 200)
	if cottonMaterials[step] then return cottonMaterials[step], cottonShaders[step] end

	local colors = { { 1, 0.96, 0.85 }, { 0.64, 0.48, 0.30 }, { 0.36, 0.22, 0.10 }, { 0.18, 0.10, 0.04 }, { 0.08, 0.045, 0.02 } }
	local level = step / 50
	local i = math.min(4, math.floor(level) + 1)
	local t = level - (i - 1)
	local a, b = colors[i], colors[i + 1]
	local name = "mrp_tabac/meche_" .. step

	cottonShaders[step] = CreateMaterial(name, "VertexLitGeneric", {
		["$basetexture"] = "models/debug/debugwhite",
		["$color2"] = string.format("[%.5f %.5f %.5f]", a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t),
		["$phong"] = "1",
	})
	cottonMaterials[step] = "!" .. name

	return cottonMaterials[step], cottonShaders[step]
end

 
function V.Indicator(level)
	if level <= 0 then return "red_empty" end
	if level <= 0.2 then return "red" end
	if level <= 0.5 then return "orange" end
	if level <= 0.7 then return "blue" end
	return "green"
end

local function slots(m, key, test)
	if m[key] == nil then
		m[key] = {}

		for i, mat in ipairs(m:GetMaterials()) do
			if test(mat) then table.insert(m[key], i - 1) end
		end
	end

	return m[key]
end

 
 
 
function V.DrawModel(m, has, liquid, detached, led)
	local level = V.ApplyModel(m, has, liquid, detached)
	local cotton = slots(m, "IVCottonSlots", function(mat) return string.find(mat, "/cotton", 1, true) end)

	if #cotton > 0 then
		local material, shader = V.CottonMaterial((1 - level) * 100)
		m.IVCottonMaterial = shader
		for _, slot in ipairs(cotton) do m:SetSubMaterial(slot, material) end
	end

	if not detached and led ~= nil then
		local leds = slots(m, "IVLedSlots", function(mat)
			return string.find(mat, "xros_material_009", 1, true) or string.find(mat, "xros_circle", 1, true)
		end)

		for _, slot in ipairs(leds) do
			m:SetSubMaterial(slot, "interactive_vape/led_" .. (led and V.Indicator(level) or "off"))
		end
	end

	m:InvalidateBoneCache()
	m:SetupBones()

	for _, slot in ipairs(cotton) do render.MaterialOverrideByIndex(slot, m.IVCottonMaterial) end
	m:DrawModel()
	for _, slot in ipairs(cotton) do render.MaterialOverrideByIndex(slot) end

	if not has then return end

	 
	if not IsValid(m.IVGlass) then
		m.IVGlass = ClientsideModel(detached and "models/interactive_vape/cartridge_glass.mdl" or "models/interactive_vape/glass.mdl", RENDERGROUP_TRANSLUCENT)
		if IsValid(m.IVGlass) then m.IVGlass:SetNoDraw(true) end
	end

	local glass = m.IVGlass
	if not IsValid(glass) then return end

	glass:SetPos(m.GetRenderOrigin and m:GetRenderOrigin() or m:GetPos())
	glass:SetAngles(m.GetRenderAngles and m:GetRenderAngles() or m:GetAngles())
	glass:SetModelScale(m:GetModelScale(), 0)
	glass:SetupBones()
	glass:DrawModel()
end

hook.Add("EntityRemoved", "mrp_tabac.Verre", function(e)
	if IsValid(e.IVGlass) then e.IVGlass:Remove() end
end)

 

 
V.MouthProfiles = {
	["models/player/charple.mdl"] = { mouthForward = -2, mouthDown = 0.3 },
	["models/player/soldier_stripped.mdl"] = { mouthForward = -0.85, mouthDown = 0.25 },
	["models/player/skeleton.mdl"] = { mouthForward = -0.35, mouthDown = -1.65 },
	["models/player/combine_soldier.mdl"] = { down = 2.2, forward = 2.8 },
	["models/player/combine_soldier_prisonguard.mdl"] = { down = 2.2, forward = 2.8 },
	["models/player/combine_super_soldier.mdl"] = { down = 4, forward = 2.1 },
	["models/player/gasmask.mdl"] = { down = 3, forward = 2.8 },
	["models/player/ct_sas.mdl"] = { down = 3, forward = 2.8 },
	["models/player/police.mdl"] = { down = 3, forward = 3.1 },
	["models/player/police_fem.mdl"] = { down = 4.2, forward = 1.1 },
}

 
function V.MouthSocket(p)
	local profile = V.MouthProfiles[string.lower(p:GetModel() or "")]

	local mouthID = p:LookupAttachment("mouth")
	local mouth = mouthID and mouthID > 0 and p:GetAttachment(mouthID)

	if mouth and (not profile or profile.mouthForward) then
		return mouth.Pos + mouth.Ang:Forward() * (profile and profile.mouthForward or 0)
			- mouth.Ang:Up() * (profile and profile.mouthDown or 0), mouth.Ang:Forward(), mouth.Ang:Up()
	end

	local id = p:LookupAttachment("eyes")
	local eyes = id and id > 0 and p:GetAttachment(id)

	if eyes then
		return eyes.Pos - eyes.Ang:Up() * (profile and profile.down or 2.9)
			+ eyes.Ang:Forward() * (profile and profile.forward or 0.55), eyes.Ang:Forward(), eyes.Ang:Up()
	end

	 
	local head = p:LookupBone("ValveBiped.Bip01_Head1")
	local matrix = head and p:GetBoneMatrix(head)

	if matrix then
		local forward = matrix:GetRight() * 0.98480775 + matrix:GetForward() * 0.17364818
		local up = matrix:GetForward() * 0.98480775 - matrix:GetRight() * 0.17364818
		return matrix * Vector(3.6662, -4.3179, 0.0031) - up * (profile and profile.down or 2.9)
			+ forward * (profile and profile.forward or 0.55), forward, up
	end

	local a = p:EyeAngles()
	return p:GetShootPos() - a:Up() * 2.6 + a:Forward() * 1.1, a:Forward(), a:Up()
end

function V.ExhaleSocket(p)
	if p == LocalPlayer() and GetViewEntity() == p and not p:ShouldDrawLocalPlayer() then
		local a = EyeAngles()
		return EyePos() + a:Forward() * 3 - a:Up() * 2.5, a:Forward()
	end

	return V.MouthSocket(p)
end

 
function V.MouthDevicePose(p, firstPerson)
	local lips, forward, up

	if firstPerson then
		local camera = EyeAngles()
		forward, up = camera:Forward(), camera:Up()
		lips = EyePos() + forward * 4 - up * 1.8 + camera:Right() * 0.7
	else
		lips, forward, up = V.MouthSocket(p)
		up = up or p:EyeAngles():Up()
	end

	local axis = (firstPerson and (forward * -0.995 + up * 0.1) or (forward * -1)):GetNormalized()
	local side = forward:Cross(up):GetNormalized()

	 
	return lips - axis * (5.01 * V.HandScale), (side * -1):AngleEx(axis)
end

local function drawMouthVape(p, w)
	if V.IsWeapon(w) and w:GetOwner() == p and not T.HorsJeu(p) and p:GetActiveWeapon() ~= w then
		local _, attached = V.MouthState(w)

		if attached and (p ~= LocalPlayer() or p:ShouldDrawLocalPlayer()) then
			local pos, ang = V.MouthDevicePose(p, false)
			w:DrawProp(pos, ang, V.HandScale, nil, false, true)
		end
	end
end

hook.Add("PostDrawOpaqueRenderables", "mrp_tabac.VapeBouche", function(depth, sky)
	if depth or sky then return end

	 
	 
	 
	if MRP and MRP.EachWith then
		for _, w in MRP.EachWith("MRPVape") do
			local p = w:GetOwner()
			if IsValid(p) and p:IsPlayer() and p:GetNWEntity("mrp_tabac.Vape") == w then drawMouthVape(p, w) end
		end

		return
	end

	for _, p in player.Iterator() do
		drawMouthVape(p, p:GetNWEntity("mrp_tabac.Vape"))
	end
end)

 
 
hook.Add("StartCommand", "mrp_tabac.Vape", function(p, cmd)
	local w = p:GetNWEntity("mrp_tabac.Vape")
	if not V.IsWeapon(w) then w = p:GetActiveWeapon() end
	if not V.IsWeapon(w) or not cmd:KeyDown(IN_WALK) then return end

	if cmd:KeyDown(IN_USE) then
		cmd:AddKey(IN_GRENADE1)
		cmd:RemoveKey(IN_USE)
	end

	if w:GetInMouth() and p:GetActiveWeapon() ~= w and cmd:KeyDown(IN_ATTACK) then
		cmd:AddKey(IN_BULLRUSH)
		cmd:RemoveKey(IN_ATTACK)
	end
end)

hook.Add("Think", "mrp_tabac.VapeSon", function()
	local p = LocalPlayer()
	if not IsValid(p) then return end

	local w = p:GetNWEntity("mrp_tabac.Vape")

	if V.IsWeapon(w) and p:GetActiveWeapon() ~= w then
		w:UpdateLocalInhale(1, p:Alive() and w:GetInMouth() and w:GetDrawing())
	end
end)

 

local streams = {}

 
function V.Souffle(w, kind, duration)
	local p = w:GetOwner()
	if not IsValid(p) or not p:IsPlayer() then return end

	local pos, forward = V.ExhaleSocket(p)
	if pos:DistToSqr(EyePos()) > T.Num("effets_distance") ^ 2 then return end

	if streams[p] then streams[p].fx:Finish() end

	local fx = FX.New(pos, "vapeur")
	local power = math.Clamp(duration / 4, 0, 1)

	if kind == T.TOUX then
		fx:Cough(pos, p:GetVelocity(), forward, power)
		if p == LocalPlayer() then T.Flou() end
	elseif kind == T.RONDS then
		fx:Rings(pos, p:GetVelocity(), forward, power)
	else
		fx:Smoke(pos, p:GetVelocity(), forward, power)
	end

	streams[p] = { fx = fx, expires = CurTime() + 5 }
end

hook.Add("Think", "mrp_tabac.Vapeur", function()
	for p, s in pairs(streams) do
		if not IsValid(p) or not p:Alive() or CurTime() > s.expires then
			s.fx:Finish()
			streams[p] = nil
		else
			local pos, forward = V.ExhaleSocket(p)
			s.fx:Update(pos, p:GetVelocity(), forward)
		end
	end
end)

hook.Add("ShutDown", "mrp_tabac.Vapeur", function()
	for _, s in pairs(streams) do s.fx:Finish() end
end)

