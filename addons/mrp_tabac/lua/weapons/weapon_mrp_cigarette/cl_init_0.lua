-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_cigarette/cl_init.lua








include("shared.lua")

local T = MRP_Tabac
local IC = T.Cig
local FX = T.Fumee

if IC.CleanupClient then IC.CleanupClient() end

local instances, predicted, butts = {}, {}, {}
local glow = Material("sprites/light_glow02_add")
local ember = CreateMaterial("mrp_tabac.Braise", "VertexLitGeneric", {
	["$basetexture"] = "interactive_cigarette/fbx_base", ["$selfillum"] = "1",
	["$selfillumtint"] = "[0.1 0.1 0.1]", ["$phong"] = "0",
})

local function near(pos)
	return pos:DistToSqr(EyePos()) <= T.Num("effets_distance") ^ 2
end

local function ensure(w)
	if not instances[w] then instances[w] = { fx = FX.New(w:GetPos(), "fumee"), nextTrail = 0 } end
	return instances[w]
end

 
 
local function firstPerson(ply)
	return ply == LocalPlayer() and GetViewEntity() == ply and not ply:ShouldDrawLocalPlayer()
end

 
 
 
 
 
local smokers, smokersFrame = {}, -1

function IC.Fumeurs()
	local frame = FrameNumber()
	if frame == smokersFrame then return smokers end
	smokersFrame = frame

	for ply in pairs(smokers) do smokers[ply] = nil end

	if MRP and MRP.EachOfClass then
		for _, w in MRP.EachOfClass(IC.Class) do
			local ply = w:GetOwner()
			if IsValid(ply) and ply:IsPlayer() and ply:GetWeapon(IC.Class) == w then smokers[ply] = w end
		end
	else
		for _, ply in player.Iterator() do
			local w = ply:GetWeapon(IC.Class)
			if IsValid(w) then smokers[ply] = w end
		end
	end

	return smokers
end

local function dispose(w)
	local v = instances[w]

	if v then
		v.fx:Finish()
		if v.sound then v.sound:Stop() end
		if IsValid(v.model) then v.model:Remove() end
		instances[w] = nil
	end

	predicted[w] = nil
end

 
 
 
function IC.Event(w, kind, duration, number, localPrediction, serverPos)
	if not IsValid(w) then return end

	local ply = w:GetOwner()
	if not IsValid(ply) then return end

	local key = tostring(number) .. ":" .. tostring(kind)

	if localPrediction then
		local cache = predicted[w] or {}
		predicted[w] = cache
		cache[key] = CurTime() + 8
	elseif predicted[w] and predicted[w][key] then
		predicted[w][key] = nil
		return
	end

	local fp = firstPerson(ply)

	if kind == T.TOUX and ply == LocalPlayer() then T.Flou() end

	if kind == T.PUFF or kind == T.RONDS then
		local strength = math.Clamp(duration / 4, 0, 1)
		ply:EmitSound("interactive_cigarette/exhale.wav", 55, 100 - strength * 5, 0.18 + strength * 0.22, CHAN_AUTO)
	end

	 
	if kind == T.CENDRE then return end

	 
	local pos, forward = IC.ExhaleSocket(ply, fp)
	if not near(pos) then return end

	local strength = math.Clamp(duration / 4, 0, 1)
	local fx = ensure(w).fx

	if kind == T.RONDS then
		fx:Rings(pos, ply:GetVelocity(), forward, strength)
	elseif kind == T.TOUX then
		fx:Cough(pos, ply:GetVelocity(), forward, strength)
	else
		fx:Smoke(pos, ply:GetVelocity(), forward, strength)
	end
end

 
 
 

local function releaseVisual(prop)
	local data = prop.ICThrow

	if data and IsValid(data.real) and data.real.RenderOverride == data.hideReal then
		data.real.RenderOverride = data.previousOverride
	end

	if IsValid(prop) then prop:Remove() end
end

local function throwProxy(w)
	local ply = w:GetOwner()
	if not IsValid(ply) then return end

	local pos, ang = IC.Pose(w, firstPerson(ply))

	 
	 
	local visible = w.ICLastVisible
	if firstPerson(ply) and visible and CurTime() - visible.at < 0.15 then pos, ang = visible.pos, visible.ang end

	local body = w:GetThrowBody()
	if body < 0 or body > IC.BurnStages + 1 then return end

	if #butts >= 16 then releaseVisual(table.remove(butts, 1)) end

	local prop = ClientsideModel(IC.Model, RENDERGROUP_OPAQUE)
	if not IsValid(prop) then return end

	prop:SetNoDraw(true)
	prop:SetPos(pos)
	prop:SetAngles(ang)
	prop:SetModelScale(IC.WorldScale, 0)
	prop:SetBodygroup(0, body)
	prop.ICThrow = {
		owner = ply, weapon = w, throwAt = w:GetDiscardAt(), origin = pos, angles = ang, started = CurTime(),
		velocity = IC.ThrowVelocity(ply), gravity = physenv.GetGravity(),
		position = pos, rotation = ang, lastStep = CurTime(),
	}

	butts[#butts + 1] = prop
	return prop
end

function IC.UpdateThrow(w)
	if w:GetSmokeState() ~= IC.DISCARD then
		w.ICThrowVisible = nil
		w.ICDiscardClock = nil

		local v = instances[w]
		if v then v.throwProxy = nil v.throwFinished = nil end
		return
	end

	local _, release = IC.DiscardTiming(w)
	if IC.DiscardVisualElapsed(w) < release then return end

	local v = ensure(w)

	if not v.throwFinished then
		v.throwProxy = throwProxy(w)
		v.throwFinished = IsValid(v.throwProxy)
	end

	 
	if IsValid(v.throwProxy) then w.ICThrowVisible = v.throwProxy.ICThrow.drawn == true end
end

local function bindButt(data, real)
	if IsValid(data.real) or not IsValid(real) then return end

	data.real = real
	data.arrived = CurTime()
	data.previousOverride = real.RenderOverride
	data.hideReal = function() end
	real.RenderOverride = data.hideReal
end

local function sameThrow(data, real)
	return data.owner == real:GetThrower() and math.abs(data.throwAt - real:GetThrownAt()) < 0.35
end

function IC.PhysicalButtHasVisual(real)
	if not IsValid(real) then return false end

	 
	 
	local owner = real:GetThrower()
	local held = IsValid(owner) and owner:GetWeapon(IC.Class)

	if IsValid(held) and held:GetSmokeState() == IC.DISCARD and not held.ICThrowVisible
		and math.abs(held:GetDiscardAt() - real:GetThrownAt()) < 0.35 then return true end

	for _, prop in ipairs(butts) do
		local data = IsValid(prop) and prop.ICThrow
		if data and sameThrow(data, real) then return true end
	end

	return false
end

function IC.RegisterPhysicalButt(real)
	if not IsValid(real) then return false end

	for _, prop in ipairs(butts) do
		local data = IsValid(prop) and prop.ICThrow

		if data and sameThrow(data, real) then
			bindButt(data, real)
			return true
		end
	end

	return false
end

local function flightFilter(data, prop)
	local filter = { data.owner, prop }
	if IsValid(data.weapon) then filter[#filter + 1] = data.weapon end
	if IsValid(data.real) then filter[#filter + 1] = data.real end
	return filter
end

local function advanceFlight(data, prop, now)
	 
	 
	local remaining = math.Clamp(now - (data.lastStep or now), 0, 0.25)
	data.lastStep = now
	if data.landed then return end

	local filter = flightFilter(data, prop)

	while remaining > 0.00001 do
		local dt = math.min(remaining, 1 / 120)
		remaining = remaining - dt

		local destination = data.position + data.velocity * dt + data.gravity * (0.5 * dt * dt)
		local tr = util.TraceHull({
			start = data.position, endpos = destination,
			mins = Vector(-0.35, -0.35, -0.35), maxs = Vector(0.35, 0.35, 0.35),
			filter = filter, mask = MASK_SOLID,
		})

		data.velocity = data.velocity + data.gravity * dt

		if tr.Hit then
			data.position = tr.HitPos + tr.HitNormal * 0.05

			local normalSpeed = data.velocity:Dot(tr.HitNormal)
			if normalSpeed < 0 then data.velocity = (data.velocity - tr.HitNormal * (1.18 * normalSpeed)) * 0.65 end

			 
			data.contacts = (data.contacts or 0) + 1

			if tr.StartSolid or (tr.HitNormal.z > 0.45 and (math.abs(normalSpeed) < 45 or data.contacts >= 2)) then
				data.landed = now
				break
			end
		else
			data.position = destination
		end
	end
end

function IC.UpdateDetachedThrows()
	for i = #butts, 1, -1 do
		local prop = butts[i]
		local data = IsValid(prop) and prop.ICThrow

		if not data then
			table.remove(butts, i)
		else
			local now = CurTime()
			local age = math.max(0, now - data.started)

			if age >= 12 then
				releaseVisual(prop)
				table.remove(butts, i)
			else
				if not IsValid(data.real) and IsValid(data.weapon) then
					local real = data.weapon:GetReleasedButt()
					if IsValid(real) then bindButt(data, real) end
				end

				advanceFlight(data, prop, now)

				local position = data.position
				local rotation = data.landed and data.rotation
					or Angle(data.angles.p, data.angles.y + 180 * age, data.angles.r + 90 * age)

				if IsValid(data.real) and (data.landed or age >= 3) then
					 
					if not data.reconcileAt then
						data.reconcileAt = now
						data.reconcilePos = position
						data.reconcileAng = data.rotation
					end

					local t = math.Clamp((now - data.reconcileAt) / IC.ThrowBlendSeconds, 0, 1)
					local blend = t * t * t * (t * (t * 6 - 15) + 10)

					position = LerpVector(blend, data.reconcilePos, data.real:GetPos())
					rotation = LerpAngle(blend, data.reconcileAng, data.real:GetAngles())

					 
					 
					if t >= 1 and data.reconciledDrawn then
						releaseVisual(prop)
						table.remove(butts, i)
						data = nil
					else
						data.reconciled = t >= 1
					end
				end

				if data then data.position = position data.rotation = rotation end
			end
		end
	end
end

function IC.DrawDetachedThrows(fp)
	for _, prop in ipairs(butts) do
		local data = IsValid(prop) and prop.ICThrow

		if data and firstPerson(data.owner) == fp then
			if fp and not data.drawn and IsValid(data.weapon) then
				local visible = data.weapon.ICLastVisible

				if visible and CurTime() - visible.at < 0.15 then
					 
					 
					data.origin, data.angles = visible.pos, visible.ang
					data.position, data.rotation = visible.pos, visible.ang
					if visible.frame == FrameNumber() then data.heldFrame = visible.frame end
					data.started = CurTime()
					data.lastStep = CurTime()
					if data.arrived then data.arrived = CurTime() end
				end
			end

			local rendered = data.heldFrame == FrameNumber()

			if not rendered then
				prop:SetPos(data.position)
				prop:SetAngles(data.rotation)
				prop:SetRenderOrigin(data.position)
				prop:SetRenderAngles(data.rotation)
				prop:InvalidateBoneCache()
				prop:SetupBones()

				 
				 
				local occluded = false

				if fp then
					local tr = util.TraceLine({ start = EyePos(), endpos = data.position, filter = flightFilter(data, prop), mask = MASK_SOLID })
					occluded = tr.Hit and tr.Fraction < 0.995
					cam.IgnoreZ(true)
				end

				if not occluded then prop:DrawModel() rendered = true end
				if fp then cam.IgnoreZ(false) end

				prop:SetRenderOrigin(nil)
				prop:SetRenderAngles(nil)
			end

			data.drawn = true
			if data.reconciled and rendered then data.reconciledDrawn = true end
			if IsValid(data.weapon) then data.weapon.ICThrowVisible = true end
		end
	end
end

hook.Add("PostDrawOpaqueRenderables", "mrp_tabac.MegotMonde", function(depth, sky)
	if not depth and not sky then IC.DrawDetachedThrows(false) end
end)

hook.Add("PreDrawEffects", "mrp_tabac.MegotVue", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not firstPerson(ply) then return end

	cam.Start3D(EyePos(), EyeAngles(), ply:GetFOV(), 0, 0, ScrW(), ScrH(), 0.1, 4096)
	IC.DrawDetachedThrows(true)
	cam.End3D()
end)

 

hook.Add("Think", "mrp_tabac.Cigarette", function()
	local now, me = CurTime(), LocalPlayer()
	if not IsValid(me) then return end

	for ply, w in pairs(IC.Fumeurs()) do
		if IsValid(w) then
			 
			 
			if ply == me and not w:GetPredictable() then w:SetPredictable(true) end

			local visible = ply:Alive() and (w:GetInMouth() or ply:GetActiveWeapon() == w)
				and near(ply:GetPos()) and not w:IsDormant()

			if visible then
				IC.UpdateThrow(w)

				local v = ensure(w)
				local dragging = w:GetLit() and w:GetSmokeState() == IC.DRAG

				if dragging and not v.sound then
					v.sound = CreateSound(w, "ambient/fire/fire_small_loop1.wav")
					if v.sound then v.sound:PlayEx(0.25, 115) end
				elseif not dragging and v.sound then
					v.sound:Stop()
					v.sound = nil
				end

				if v.fx.pending then
					local p, forward = IC.ExhaleSocket(ply, firstPerson(ply))
					v.fx:Update(p, ply:GetVelocity(), forward)
				end

				if w:GetLit() and now >= v.nextTrail then
					v.nextTrail = now + 0.16

					local fp = firstPerson(ply)
					local _, a = IC.Pose(w, fp)
					v.fx:Trail(IC.EmissionPosition(w, fp), ply:GetVelocity(), a:Up())
				end
			else
				dispose(w)
			end
		end
	end

	for w in pairs(instances) do if not IsValid(w) then dispose(w) end end

	for w, cache in pairs(predicted) do
		if not IsValid(w) then
			predicted[w] = nil
		else
			for key, expiry in pairs(cache) do if now > expiry then cache[key] = nil end end
		end
	end

	IC.UpdateDetachedThrows()
end)

hook.Add("NotifyShouldTransmit", "mrp_tabac.Cigarette", function(ent, transmitting)
	if ent:GetClass() ~= IC.Class then return end

	if transmitting and ent:GetOwner() == LocalPlayer() and not ent:GetPredictable() then
		ent:SetPredictable(true)
	elseif not transmitting then
		dispose(ent)
	end
end)

 

local function heat(w)
	if not w:GetLit() then return 0 end
	return w:GetSmokeState() == IC.DRAG and math.Clamp((CurTime() - w:GetDragStart()) / 1.5, 0, 1) or 0.1
end

local function prepareModel(w, model)
	if not IsValid(model) then return end

	local body = IC.ModelBody(w)

	if model.ICBurnBody ~= body then
		model:SetBodygroup(0, body)
		model.ICBurnBody = body
	end

	if model.ICEmberIndex == nil then
		model.ICEmberIndex = -1

		for i, name in ipairs(model:GetMaterials()) do
			if name == "interactive_cigarette/fbx_cigarette" then model.ICEmberIndex = i - 1 break end
		end
	end

	if model.ICEmberIndex >= 0 then
		 
		 
		local h = heat(w)
		local intensity = h > 0 and (0.15 + h * 1.85) or 0

		ember:SetVector("$selfillumtint", Vector(intensity, intensity, intensity))
		model:SetSubMaterial(model.ICEmberIndex, "!mrp_tabac.Braise")
	end
end

function IC.Draw(w, fp, drawPos, drawAng)
	 
	 
	if IC.DiscardHidden(w) then return end

	local v = ensure(w)

	if not IsValid(v.model) then
		v.model = ClientsideModel(IC.Model, RENDERGROUP_OPAQUE)
		if IsValid(v.model) then v.model:SetNoDraw(true) end
	end

	if not IsValid(v.model) then return end

	local p, a = IC.Pose(w, fp)
	p, a = drawPos or p, drawAng or a

	local scale = fp and IC.ViewScale or IC.WorldScale

	v.model:SetModelScale(scale, 0)
	v.model:SetPos(p)
	v.model:SetAngles(a)
	v.model:SetRenderOrigin(p)
	v.model:SetRenderAngles(a)
	prepareModel(w, v.model)
	v.model:SetupBones()

	 
	local mouthClip = fp and (IC.MouthAttached(w) or w:GetSmokeState() == IC.DRAG and CurTime() - w:GetDragStart() >= IC.RaiseTime)
	local previousClipping

	if mouthClip then
		local normal = a:Forward()
		previousClipping = render.EnableClipping(true)
		render.PushCustomClipPlane(normal, normal:Dot(p + normal * (-IC.ModelHalfLength + 0.25) * IC.ViewScale))
	end

	v.model:DrawModel()

	if fp then
		local ply = w:GetOwner()

		if IsValid(ply) then
			w.ICLastVisible = {
				pos = IC.ViewToWorld(p, w.ViewModelFOV, ply:GetFOV()),
				ang = Angle(a.p, a.y, a.r), at = CurTime(), frame = FrameNumber(),
			}
		end
	end

	if mouthClip then
		render.PopCustomClipPlane()
		render.EnableClipping(previousClipping)
	end

	if w:GetLit() then
		local h = heat(w)
		render.SetMaterial(glow)
		render.DrawSprite(p + a:Forward() * (IC.TipOffset(fp, w) - 0.02 * scale), (0.6 + h) * scale, (0.6 + h) * scale, Color(255, 75, 15, 90 + h * 130))
	end
end

function SWEP:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
	 
	return pos, ang
end

function IC.DrawViewHands(w, vm, ply, flags)
	if IsValid(ply) then
		w:UpdateViewAnimation(vm)

		local hands = ply:GetHands()

		if IsValid(hands) and hands:GetParent() == vm
			and (w:GetSmokeState() == IC.DISCARD or not w:GetInMouth() or CurTime() - w:GetMouthAt() < IC.Transition) then
			 
			vm:SetupBones()
			hands:InvalidateBoneCache()
			hands:SetupBones()
			hands:DrawModel(flags)
		end

		if IC.MouthAttached(w) then
			local p, a = IC.ViewMouthSocket()
			IC.Draw(w, true, p, a)
		else
			vm:SetupBones()
			local p, a = IC.ViewHandSocket(vm)
			IC.Draw(w, true, p, a)
		end
	end

	 
	return true
end

function SWEP:PreDrawViewModel(vm, weapon, ply, flags)
	return IC.DrawViewHands(self, vm, ply or self:GetOwner(), flags)
end

function SWEP:PostDrawViewModel() end
function SWEP:ViewModelDrawn() end

hook.Add("PreDrawViewModel", "mrp_tabac.Cigarette", function(vm, ply, wep, flags)
	if IsValid(wep) and wep:GetClass() == IC.Class then return IC.DrawViewHands(wep, vm, ply, flags) end
end)

function SWEP:DrawWorldModel()
	if not IsValid(self:GetOwner()) then
		prepareModel(self, self)
		self:DrawModel()
	end
end

 
hook.Add("PostPlayerDraw", "mrp_tabac.Cigarette", function(ply)
	local w = IC.Fumeurs()[ply]

	if IsValid(w) and not T.HorsJeu(ply) and not w:IsDormant()
		and (w:GetInMouth() or ply:GetActiveWeapon() == w) and near(ply:GetPos()) then
		IC.Draw(w, false)
		ensure(w).bodyFrame = FrameNumber()
	end
end)

 
hook.Add("PostDrawOpaqueRenderables", "mrp_tabac.CigaretteVehicule", function(depth, sky)
	if depth or sky then return end

	for ply, w in pairs(IC.Fumeurs()) do
		if ply:InVehicle() and not T.HorsJeu(ply) and IsValid(w) and w:GetInMouth()
			and not w:IsDormant() and not firstPerson(ply) and near(ply:GetPos())
			and (not instances[w] or instances[w].bodyFrame ~= FrameNumber()) then
			IC.Draw(w, false)
		end
	end
end)

 
hook.Add("PreDrawEffects", "mrp_tabac.CigaretteBouche", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or T.HorsJeu(ply) or not firstPerson(ply) then return end

	local w = ply:GetWeapon(IC.Class)
	if not IsValid(w) or not IC.MouthAttached(w) or T.EnMain(ply, w) then return end

	 
	cam.Start3D(EyePos(), EyeAngles(), w.ViewModelFOV, 0, 0, ScrW(), ScrH(), 1, 4096)
	cam.IgnoreZ(true)

	local p, a = IC.ViewMouthSocket()
	IC.Draw(w, true, p, a)

	cam.IgnoreZ(false)
	cam.End3D()
end)

function SWEP:OnRemove() dispose(self) end

IC.CleanupClient = function()
	if IC.CleanupWorldPose then IC.CleanupWorldPose() end
	for w in pairs(instances) do dispose(w) end
	for _, prop in ipairs(butts) do if IsValid(prop) then releaseVisual(prop) end end
end

hook.Add("ShutDown", "mrp_tabac.Cigarette", IC.CleanupClient)

