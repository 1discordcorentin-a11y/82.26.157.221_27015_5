-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_prefa.lua














local B = MRP_BTP

 
 
 

local function send(ent, id)
	net.Start("mrp_btp.Prefa")
		net.WriteEntity(ent)
		MRP.Net.WriteString(id, 12)
	net.SendToServer()
end

local function action(label, icon, id, tone)
	return { label = label, icon = icon, tone = tone, onUse = function(ent) send(ent, id) end }
end

local ACT_POUR = {
	action("Verser le sable", "box", "sable"),
	action("Verser le ciment", "box", "ciment"),
	action("Verser l'eau", "box", "eau"),
}
local ACT_MIX = { action("Arrêter le malaxage", "check", "stop", "success") }
local ACT_READY = { action("Couler dans le moule", "layers", "cast", "success") }

local function inZone(n) return n >= 1 - B.Num("prefa_zone") / 100 end

 
 
 

local function describe(p, e)
	local s = e:GetState()
	local worker = B.IsWorker(LocalPlayer())
	local cap = B.Int("palette_blocks")

	p.title = B.PostName(e)
	p.progress, p.progressLabel, p.actions = nil, nil, nil
	p.tone = "default"

	if s == B.S_DONE then
		p.subtitle = "Palette prête : au chariot élévateur, jusqu'au pied d'un mur - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
		return
	elseif s ~= B.S_ORDERED then
		p.subtitle = "Pas de commande"
		return
	end

	p.title = ("%s - %d/%d parpaings - %s"):format(B.PostName(e), e:GetMade(), cap, MRP.Money(e:GetPrime()))
	p.tone = "warning"

	local phase = e:GetPhase()

	if phase == B.P_POUR then
		local recipe = B.Recipes[e:GetRecipe()] or B.Recipes[1]
		local left = {}
		for k = e:GetStep() + 1, 3 do left[#left + 1] = B.Ingredients[recipe[k]].name end
		p.subtitle = "À verser, dans l'ordre : " .. table.concat(left, " → ")
		if worker then p.actions = ACT_POUR end
	elseif phase == B.P_MIX then
		local n = B.MixNeedle(e:GetMixStart(), CurTime(), B.Num("prefa_speed"))
		p.subtitle = "Malaxage : arrêtez quand la jauge est dans le vert"
		p.progress = n
		p.progressLabel = inZone(n) and "Maintenant !" or "Malaxage"
		p.tone = inZone(n) and "success" or "warning"
		if worker then p.actions = ACT_MIX end
	elseif phase == B.P_READY then
		p.subtitle = "Béton prêt : coulez-le dans le moule"
		p.tone = "success"
		if worker then p.actions = ACT_READY end
	elseif phase == B.P_SET then
		local total = math.max(0.1, B.Num("prefa_set"))
		p.subtitle = "Prise du béton…"
		p.progress = math.Clamp(1 - (e:GetSetEnd() - CurTime()) / total, 0, 1)
		p.progressLabel = MRP.Clock(math.max(0, e:GetSetEnd() - CurTime()))
	elseif phase == B.P_DEMOULD then
		p.subtitle = "Béton pris : démoulez au marteau"
		p.tone = "success"
	end
end

function B.AttachPrefaPlate(ent)
	MRP.World.Attach(ent, {
		icon = "box",
		maxDist = 300,
		speed = 12,
		relevant = function(e) return B.IsWorker(LocalPlayer()) and e:GetState() == B.S_ORDERED end,
		update = describe,
	})
end

 
 
 

local mdl = {}

local function model(key, path, scale, material)
	if IsValid(mdl[key]) then return mdl[key] end
	local m = ClientsideModel(path, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	if material then m:SetMaterial(material) end
	if scale then
		local mat = Matrix()
		mat:Scale(scale)
		m:EnableMatrix("RenderMultiply", mat)
	end
	mdl[key] = m
	return m
end

 
 
 
local hasFile = {}

local function present(path)
	if hasFile[path] == nil then hasFile[path] = file.Exists(path, "GAME") end
	return hasFile[path]
end







local PLANK_LONG = "models/gta4/props/roadside/rubbish/bm_plank01.mdl"    
local PLANK_SHORT = "models/gta4/props/roadside/rubbish/bm_plank04.mdl"   

local MOULD = {
	pallet = Vector(0, 0, -4.03),        
	inner = Vector(20, 36.5, 0),         
	plankW = 9.07,
}

local COFFRAGE = {}
for row = 0, 1 do
	local z = MOULD.plankW * (row + 0.5)
	 
	COFFRAGE[#COFFRAGE + 1] = { key = "plankL", pos = Vector(MOULD.inner.x + 1, 0, z), yaw = 0, len = (MOULD.inner.y * 2 + 4) / 95.6 }
	COFFRAGE[#COFFRAGE + 1] = { key = "plankL", pos = Vector(-MOULD.inner.x - 1, 0, z), yaw = 0, len = (MOULD.inner.y * 2 + 4) / 95.6 }
	 
	COFFRAGE[#COFFRAGE + 1] = { key = "plankS", pos = Vector(0, MOULD.inner.y + 1, z), yaw = 90, len = (MOULD.inner.x * 2) / 59.5 }
	COFFRAGE[#COFFRAGE + 1] = { key = "plankS", pos = Vector(0, -MOULD.inner.y - 1, z), yaw = 90, len = (MOULD.inner.x * 2) / 59.5 }
end

local function plank(key, path, len)
	local m = model(key .. len, path)
	if not m then return end
	if m.mrpLen ~= len then
		local mat = Matrix()
		mat:Scale(Vector(1, 1, len))
		m:EnableMatrix("RenderMultiply", mat)
		m.mrpLen = len
	end
	return m
end

local function put(m, pos, ang)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end

local function mixSound(ent, on)
	if on then
		ent.mrpBTPMix = ent.mrpBTPMix or CreateSound(ent, B.Sounds.mixLoop)
		if not ent.mrpBTPMix:IsPlaying() then ent.mrpBTPMix:PlayEx(0.5, 70) end
	elseif ent.mrpBTPMix and ent.mrpBTPMix:IsPlaying() then
		ent.mrpBTPMix:FadeOut(0.4)
	end
end

function B.PrefaCleanup(ent)
	if ent.mrpBTPMix then ent.mrpBTPMix:Stop() end
end

function B.DrawPrefa(ent)
	local far = EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500
	local phase = ent:GetState() == B.S_ORDERED and ent:GetPhase() or -1
	mixSound(ent, not far and phase == B.P_MIX)
	if far then return end

	local base = ent:GetAngles()
	ent.mrpBTPSpin = (ent.mrpBTPSpin or 0) + (phase == B.P_MIX and FrameTime() * 220 or 0)

	if present(B.Models.mixer) and present(B.Models.mixerDrum) then
		 
		local chassis = model("mixer", B.Models.mixer)
		if chassis then put(chassis, ent:LocalToWorld(B.PrefaMixer), base) end

		local drum = model("mixerDrum", B.Models.mixerDrum)
		if drum then
			local a = Angle(base.p, base.y, base.r)
			a:RotateAroundAxis(ent:GetUp(), ent.mrpBTPSpin % 360)
			put(drum, ent:LocalToWorld(B.PrefaDrum), a)
		end
	else
		 
		local whole = model("mixerWhole", B.Models.mixerWhole)
		if whole then put(whole, ent:LocalToWorld(B.PrefaMixer), base) end
	end

	 
	local mouldBase = B.PrefaMould + Vector(0, 0, -0.6)
	local pallet = model("mouldPallet", B.Models.palette)
	if pallet then put(pallet, ent:LocalToWorld(mouldBase + MOULD.pallet), base) end

	for _, p in ipairs(COFFRAGE) do
		local m = plank(p.key, p.key == "plankL" and PLANK_LONG or PLANK_SHORT, p.len)
		if m then
			local _, a = LocalToWorld(vector_origin, Angle(0, p.yaw, 90), vector_origin, base)
			put(m, ent:LocalToWorld(mouldBase + p.pos), a)
		end
	end

	 
	if phase == B.P_SET or phase == B.P_DEMOULD then
		local block = model("block", B.Models.block, Vector(B.BlockScale, B.BlockScale, B.BlockScale), B.Materials.dalle)
		if block then
			local wet = phase == B.P_SET and 0.55 or 0.95
			render.SetColorModulation(wet, wet, wet * 1.02)
			for _, off in ipairs({ Vector(-10, -18, 0), Vector(10, -18, 0), Vector(-10, 18, 0), Vector(10, 18, 0) }) do
				local center = ent:LocalToWorld(B.PrefaMould + off + Vector(0, 0, 12 - B.Block.H / 2 + 4))
				put(block, LocalToWorld(-B.BlockCenter, angle_zero, center, base), base)
			end
			render.SetColorModulation(1, 1, 1)
		end
	end
end

