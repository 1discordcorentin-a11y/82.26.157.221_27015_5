-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_visuals.lua
































local Shop = MRP_Shop

Shop.Visuals = Shop.Visuals or {}

local V = Shop.Visuals

 
 
 

local function visibleRect(panel) return MRP.VisibleRect(panel) end

Shop.VisibleRect = visibleRect

 
local function wholly(panel)
	local x, y, x2, y2 = visibleRect(panel)
	local sx, sy = panel:LocalToScreen(0, 0)

	return x <= sx + 1 and y <= sy + 1 and x2 >= sx + panel:GetWide() - 1 and y2 >= sy + panel:GetTall() - 1
end














local SHOT_W, SHOT_H, SHOT_POOL = 512, 320, 48
local shots = {}
local lastShotFrame = -1

local function shotFor(panel)
	local s = panel.m_shotSlot and shots[panel.m_shotSlot]
	if s and s.owner == panel then return s end

	for i = 1, SHOT_POOL do
		s = shots[i]

		if not s then
			local name = "mrp_shop_shot_" .. i
			 
			local rt = GetRenderTargetEx(name, SHOT_W, SHOT_H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
				bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)

			s = { rt = rt, mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
				["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
			}) }
			shots[i] = s
		end

		if not IsValid(s.owner) or s.owner == panel then
			s.owner = panel
			panel.m_shotSlot = i
			panel.m_shots = 0

			return s
		end
	end
end

 
local function shoot(self, s, w, h)
	local ent = self.Entity
	local ang = self.aLookAngle or (self.vLookatPos - self.vCamPos):Angle()

	 
	 
	 
	local clip = DisableClipping(true)
	render.PushRenderTarget(s.rt)
	render.SetWriteDepthToDestAlpha(false)

	local started = false
	local ok, err = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)

		cam.Start({ type = "3D", origin = self.vCamPos, angles = ang, fov = self.fFOV,
			x = 0, y = 0, w = SHOT_W, h = SHOT_H, aspect = w / math.max(h, 1), znear = 5, zfar = self.FarZ })
		started = true

		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(ent:GetPos())

		local amb = self.colAmbientLight
		render.ResetModelLighting(amb.r / 255, amb.g / 255, amb.b / 255)

		local col = self.colColor
		render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
		render.SetBlend(1)

		for i = 0, 6 do
			local d = self.DirectionalLight[i]
			if d then render.SetModelLighting(i, d.r / 255, d.g / 255, d.b / 255) end
		end

		if self:PreDrawModel(ent) ~= false then
			ent:DrawModel()
			self:PostDrawModel(ent)
		end
	end)

	render.SuppressEngineLighting(false)
	if started then cam.End3D() end
	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(clip)

	if not ok then ErrorNoHalt("[mrp_shop] photo d'une carte : " .. tostring(err) .. "\n") end

	return ok
end

local function hovered(panel)
	local card = panel.m_card
	return IsValid(card) and card:IsHovered()
end

 
 
 
 
 
local function clipPaint(panel, big, still)
	local paint = panel.Paint

	if panel.DrawModel then
		panel.DrawModel = function(self)
			if not self.m_live then return end

			local x, y, x2, y2 = visibleRect(self)
			if x2 <= x or y2 <= y then return end

			render.ClearDepth(false)
			render.SetScissorRect(x, y, x2, y2, true)

			local ent = self.Entity
			if IsValid(ent) and self:PreDrawModel(ent) ~= false then
				ent:DrawModel()
				self:PostDrawModel(ent)
			end

			render.SetScissorRect(0, 0, 0, 0, false)
		end
	end

	panel.Paint = function(self, w, h)
		local x, y, x2, y2 = visibleRect(self)
		if x2 <= x or y2 <= y then return end

		 
		 
		self.m_live = big or (wholly(self) and (self.m_shotBroken or (not still and hovered(self))))

		render.SetScissorRect(x, y, x2, y2, true)
		local ok, err = pcall(paint, self, w, h)
		render.SetScissorRect(0, 0, 0, 0, false)

		if not ok then ErrorNoHalt("[mrp_shop] visuel : " .. tostring(err) .. "\n") end
		if self.m_live or self.m_shotBroken or not IsValid(self.Entity) or w < 8 or h < 8 then return end

		local s = shotFor(self)
		if not s then self.m_shotBroken = true return end

		 
		 
		local now = RealTime()
		self.m_shotBorn = self.m_shotBorn or now

		local n, age = self.m_shots or 0, now - self.m_shotBorn
		local due = n < 1 or (n < 2 and age > 0.6) or (n < 3 and age > 2.5)

		if due and lastShotFrame ~= FrameNumber() then
			lastShotFrame = FrameNumber()

			if shoot(self, s, w, h) then self.m_shots = n + 1 else self.m_shotBroken = true end
		end

		if (self.m_shots or 0) > 0 then
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(s.mat)
			surface.DrawTexturedRect(0, 0, w, h)
		end
	end

	return panel
end

 
local function wholeOnly(panel)
	local paint = panel.Paint

	panel.Paint = function(self, w, h)
		if not wholly(self) then return end

		return paint(self, w, h)
	end

	return panel
end







local function frozenUnlessHovered(p)
	local function wrap(fn)
		if not fn then return nil end

		return function(self, ...)
			if hovered(self) then
				self.m_frozenAt = nil
				return fn(self, ...)
			end

			if not self.m_frozenAt then
				self.t0 = RealTime()
				self.m_frozenAt = self.t0
			end

			local real, at = RealTime, self.m_frozenAt
			RealTime = function() return at end
			local ok, a, b = pcall(fn, self, ...)
			RealTime = real

			if not ok then ErrorNoHalt("[mrp_shop] visuel fige : " .. tostring(a) .. "\n") end

			return a, b
		end
	end

	p.Think = wrap(p.Think)
	p.Paint = wrap(p.Paint)

	return p
end

 
 
 

local function iconTile(parent, icon, big)
	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(self, w, h)
		local hov = MRP.Motion(self, "hov", hovered(self) and 1 or 0)
		local is = math.min(w, h) * (big and 0.32 or 0.42)

		MRP.Icon(icon, (w - is) / 2, (h - is) / 2, is, MRP.Mix(MRP.Color.TextSoft, MRP.Color.Accent, big and 1 or hov))
	end

	return p
end

V.icon = function(parent, l, big) return iconTile(parent, l[2] or "bag", big) end

 
V.plaque = function(parent, l, big)
	if not (MRP_Plaque and MRP_Plaque.DrawPlate2D) then return iconTile(parent, "key", big) end

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(self, w, h)
		local hov = MRP.Motion(self, "hov", hovered(self) and 1 or 0)
		local pw = math.min(w * (big and 0.7 or 0.78), h * 1.6) * (1 + 0.03 * hov)
		local ph = pw * (MRP_Plaque.RATIO or 0.5)

		MRP_Plaque.DrawPlate2D((w - pw) / 2, (h - ph) / 2, pw, ph, tostring(l[2] or "MRP"))
	end

	return p
end

 
V.ultra = function(parent, _, big)
	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(_, w, h)
		local r = MRP.S(MRP.Radius.MD)
		MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Rarity[5], 45)

		local size = math.min(w, h) * (big and 0.36 or 0.42)
		local cy = h * (big and 0.42 or 0.4)

		if MRP.Logo and MRP.Logo.DrawMark then
			local mw = size * (MRP.Logo.MarkRatio or 1)
			MRP.Logo.DrawMark(w / 2 - mw / 2, cy - size / 2, size, MRP.Color.Ink)
		else
			MRP.Icon("vip", w / 2 - size / 2, cy - size / 2, size, MRP.Color.Ink)
		end

		local font = big and MRP.Font.Display or MRP.Font.H3
		MRP.Draw.Text("ULTRA", font, w / 2, cy + size / 2 + MRP.S(big and MRP.Space.LG or MRP.Space.XS),
			MRP.Color.Ink, TEXT_ALIGN_CENTER)
	end

	return p
end

 
V.img = function(parent, l)
	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	local mat = Material(l[2] or "", "smooth mips")

	p.Paint = function(_, w, h)
		if not mat or mat:IsError() then
			local is = math.min(w, h) * 0.4
			return MRP.Icon("plan", (w - is) / 2, (h - is) / 2, is, MRP.Color.TextSoft)
		end

		MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.MD), function()
			MRP.Draw.Box(0, 0, w, h, MRP.Color.Paper)

			 
			local iw, ih = mat:Width(), mat:Height()
			local s = math.max(w / iw, h / ih)
			local dw, dh = iw * s, ih * s

			surface.SetDrawColor(255, 255, 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect((w - dw) / 2, (h - dh) / 2, dw, dh)
		end)
	end

	return p
end

 
 
 
V.photo = function(parent, l)
	local src = l[2] or ""
	local remote = string.StartWith(src, "https://")
	local local_ = (not remote) and Material(src, "smooth") or nil

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(_, w, h)
		local mat = remote and MRP.Image and MRP.Image(src) or local_
		local r = MRP.S(MRP.Radius.LG)

		if not mat or mat:IsError() then
			local failed = remote and MRP.ImageState and MRP.ImageState(src) == "error" or (not remote)
			local is = math.min(w, h) * 0.3
			MRP.Icon(failed and "image" or "refresh", (w - is) / 2, (h - is) / 2, is, MRP.Color.TextDisabled)
			return
		end

		MRP.Draw.Clip(0, 0, w, h, r, function()
			local iw, ih = mat:Width(), mat:Height()
			local s = math.max(w / iw, h / ih)
			local dw, dh = iw * s, ih * s

			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect((w - dw) / 2, (h - dh) / 2, dw, dh)
		end)
	end

	return p
end

 
 
 

local function coverMat(mat, w, h)
	local iw, ih = mat:Width(), mat:Height()
	local s = math.max(w / iw, h / ih)
	local dw, dh = iw * s, ih * s

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect((w - dw) / 2, (h - dh) / 2, dw, dh)
end

V.apt = function(parent, l, big)
	local SC = AptInst and AptInst.Showcase
	if not SC then return iconTile(parent, "home", big) end

	local style = l[2]
	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(big == true)
	p.m_state = {}

	p.Paint = function(self, w, h)
		MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.MD), function()
			if big and SC.DrawSlides and SC.Photos then
				local mats = SC.Photos(style)

				if mats and #mats > 0 then return SC.DrawSlides(mats, self.m_state, 0, 0, w, h) end
			end

			local thumb = SC.Thumb and SC.Thumb(style)

			if thumb and not thumb:IsError() then
				coverMat(thumb, w, h)
			else
				local is = math.min(w, h) * 0.3
				MRP.Icon("home", (w - is) / 2, (h - is) / 2, is, MRP.Color.TextSoft)
			end
		end)

		if big then
			MRP.Draw.Text("Cliquez pour la photo suivante", MRP.Font.Small, w - MRP.S(MRP.Space.MD), h - MRP.S(MRP.Space.MD),
				MRP.Color.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
	end

	if big then
		p:SetCursor("hand")
		p.OnMousePressed = function(self)
			if SC.Next and SC.Photos then SC.Next(self.m_state, #(SC.Photos(style) or {})) end
		end
	end

	return p
end

 
 
 

 
V.acc = function(parent, l, big)
	local A = MRP_Accessories
	local def = A and A.Get and A.Get(l[2])

	if not (def and def.model and vgui.GetControlTable("MRPAccIcon")) then return iconTile(parent, "hat", big) end

	local p = vgui.Create("MRPAccIcon", parent)
	p:SetItem(def)

	 
	 
	local layout = p.LayoutEntity
	local back = big and 1.55 or 1.35

	p.LayoutEntity = function(self, ent)
		if self.SetSpinning then self:SetSpinning(big or hovered(self)) end

		layout(self, ent)

		local look, cam = self:GetLookAt(), self:GetCamPos()
		self:SetCamPos(look + (cam - look) * back)
	end

	return clipPaint(p, big)
end

 
local function faceFor(sex)
	local C = MRP_Char
	local worn = C.Worn and C.Worn.face

	if worn and C.Faces[worn] and C.Faces[worn].sex == sex then return worn end

	for _, id in ipairs(C.FaceOrder or {}) do
		if C.Faces[id] and C.Faces[id].sex == sex then return id end
	end
end

V.cloth = function(parent, l, big)
	local C = MRP_Char
	local it = C and C.Item and C.Item(tonumber(l[2]))
	local face = it and C.Faces and faceFor(it.sex)

	if not (face and vgui.GetControlTable("MRPCharLive")) then return iconTile(parent, "user", big) end

	local p = vgui.Create("MRPCharLive", parent)
	p:SetGarment(face, it)
	p:SetMouseInputEnabled(false)

	if p.SetSpinning then
		p:SetSpinning(big == true)

		if not big then
			local think = p.Think
			p.Think = function(self)
				self:SetSpinning(hovered(self))
				if think then think(self) end
			end
		end
	end

	return clipPaint(p, big)
end













local function premiumSex(l)
	if l[5] == "m" or l[5] == "f" then return l[5] end

	local C = MRP_Char
	local worn = C and C.Worn and C.Worn.face
	local f = worn and C.Faces and C.Faces[worn]

	return f and f.sex or "m"
end

 
local function premiumItem(l, sex)
	local C = MRP_Char
	local id = sex == "f" and l[4] or l[3]

	return C and C.Item and C.Item(tonumber(id)) or nil
end

Shop.PremiumSex = premiumSex






local function copyTints(ent, ply, face, outfit, skipSlot)
	local C = MRP_Char
	local f = C.Faces[face]
	local fm = C.FaceMat and C.FaceMat[face]

	if not (fm and f and IsValid(ply) and ply:GetModel() == f.model) then return end

	local prefix = C.TintPrefix or "!mrpct_"

	for _, slot in ipairs(C.Slots or {}) do
		if slot ~= skipSlot and outfit[slot] then
			for k = 1, 6 do
				local idx = fm[slot .. "_" .. k]
				local sub = idx and ply:GetSubMaterial(idx)

				if sub and string.sub(sub, 1, #prefix) == prefix then ent:SetSubMaterial(idx, sub) end
			end
		end
	end
end

local function premiumOnMe(parent, l, it)
	local C = MRP_Char
	local sex = it.sex
	local worn = C.Worn or {}
	local mine = worn.has and worn.face and C.Faces[worn.face] and C.Faces[worn.face].sex == sex
	local face = mine and worn.face or faceFor(sex)

	if not (face and vgui.GetControlTable("MRPCharPreview")) then return nil end

	local outfit = {}
	if mine then for slot, id in pairs(worn.outfit or {}) do outfit[slot] = id end end

	outfit[it.slot] = it.id

	local p = vgui.Create("MRPCharPreview", parent)
	p:SetCharacter(face, outfit)
	p:SetFraming(it.slot == "bas" and "jambes" or "corps")

	if mine then
		local ply = LocalPlayer()
		local cm = C.NW_HEIGHT and IsValid(ply) and ply:GetNW2Int(C.NW_HEIGHT, 0) or 0
		if cm > 0 and p.SetHeight then p:SetHeight(cm) end

		local ok, err = pcall(copyTints, p.Entity, ply, face, outfit, it.slot)
		if not ok then ErrorNoHalt("[mrp_shop] couleurs portees : " .. tostring(err) .. "\n") end
	end

	p.m_premiumMine = mine

	return clipPaint(p, true)
end

V.premium = function(parent, l, big)
	local C = MRP_Char
	local sex = premiumSex(l)
	local it = premiumItem(l, sex) or premiumItem(l, sex == "m" and "f" or "m")

	if not (it and C.Faces) then return iconTile(parent, "sparkle", big) end

	if big then
		local p = premiumOnMe(parent, l, it)
		if IsValid(p) then return p end
	end

	return V.cloth(parent, { "cloth", it.id }, big)
end







local function dressLike(ent, ply)
	if not IsValid(ent) or not IsValid(ply) then return end

	ent:SetSkin(ply:GetSkin())

	for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end

	for i = 0, 31 do
		local sub = ply:GetSubMaterial(i)
		if sub and sub ~= "" then ent:SetSubMaterial(i, sub) end
	end

	ent:SetMaterial(ply:GetMaterial())

	local col = ply:GetPlayerColor()
	ent.GetPlayerColor = function() return col end
end

Shop.DressLike = dressLike

local function modelPanel(parent, model, fov, cam, look)
	local p = vgui.Create("DModelPanel", parent)
	p:SetModel(model)

	 
	 
	p:SetAmbientLight(Color(70, 70, 80))
	p:SetDirectionalLight(BOX_TOP, Color(190, 190, 195))
	p:SetDirectionalLight(BOX_FRONT, Color(150, 150, 160))
	p:SetFOV(fov)
	p:SetCamPos(cam)
	p:SetLookAt(look)
	p:SetAnimated(true)
	p:SetMouseInputEnabled(false)

	return p
end

 
 





 
 
 
local DANSEUR_NEUTRE = "models/player/group01/male_07.mdl"

local function danseur()
	local ply = LocalPlayer()
	if Shop.EnPhoto or not IsValid(ply) then return DANSEUR_NEUTRE, nil end
	return ply:GetModel(), ply
end

local function posePreview(parent, pose, big)
	local E = MRP_Emotes
	local model, ply = danseur()
	local p = modelPanel(parent, model, big and 32 or 30,
		big and Vector(165, 0, 40) or Vector(245, 0, 38), Vector(0, 0, 36))

	local ent = p:GetEntity()

	if IsValid(ent) then
		ent:ResetSequence(ent:LookupSequence("idle_all_01"))
		dressLike(ent, ply)
	end

	local buf, angs, ids = {}, {}, {}

	if IsValid(ent) then
		for i = 1, pose.count or 0 do
			ids[i] = ent:LookupBone(pose.bones_[i]) or false
			angs[i] = Angle(0, 0, 0)
		end
	end

	p.m_start = nil

	p.LayoutEntity = function(self, e)
		local want = big or hovered(self)

		if want then self:RunAnimation() end
		if want and not self.m_start then self.m_start = SysTime() end
		if not want then self.m_start = nil end

		local t = self.m_start and (SysTime() - self.m_start) or 0

		E.Sample(pose, t, buf)

		for i = 1, pose.count or 0 do
			if ids[i] then
				local o = (i - 1) * 3
				angs[i]:SetUnpacked(buf[o + 1] or 0, buf[o + 2] or 0, buf[o + 3] or 0)
				e:ManipulateBoneAngles(ids[i], angs[i])
			end
		end
	end

	return clipPaint(p, big)
end

V.dance = function(parent, l, big)
	local E = MRP_Emotes
	local pose = E and E.Find and E.Find(l[2])

	if pose and E.IsDance and not E.IsDance(pose) and E.Sample then return posePreview(parent, pose, big) end

	if not (pose and E.DanceStart) then return iconTile(parent, "smiley", big) end

	local model, ply = danseur()
	 
	 
	local p = modelPanel(parent, model, big and 32 or 30,
		big and Vector(165, 0, 40) or Vector(245, 0, 38), Vector(0, 0, 36))

	local ent = p:GetEntity()

	if IsValid(ent) then
		ent:ResetSequence(ent:LookupSequence("idle_all_01"))
		dressLike(ent, ply)
	end

	p.m_dancing = false

	p.LayoutEntity = function(self, e)
		local want = big or hovered(self)

		 
		 
		if want then self:RunAnimation() end

		if want and not self.m_dancing then
			self.m_dancing = E.DanceStart(e, pose, SysTime(), { sys = true, follow = true }) ~= false
		elseif not want and self.m_dancing then
			self.m_dancing = false
			if E.DanceRemove then E.DanceRemove(e) end
			e:SetCycle(0)
		end
	end

	local remove = p.OnRemove
	p.OnRemove = function(self)
		local e = self:GetEntity()
		if IsValid(e) and E.DanceRemove then E.DanceRemove(e) end
		if remove then remove(self) end
	end

	return clipPaint(p, big)
end

 
local tatMats = {}

V.tat = function(parent, l, big)
	local T = MRP_Tat
	local tex = T and T.DesignTexture and T.DesignTexture(l[2])

	if not tex then return iconTile(parent, "palette", big) end

	local id = tostring(l[2])
	local mat = tatMats[id] or CreateMaterial("mrp_shop_tat_" .. id, "UnlitGeneric",
		{ ["$basetexture"] = tex:GetName(), ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 })
	tatMats[id] = mat

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(_, w, h)
		local side = math.min(w, h) * (big and 0.7 or 0.82)
		local x, y = (w - side) / 2, (h - side) / 2

		MRP.Draw.RoundedBox(x, y, side, side, MRP.S(MRP.Radius.MD), MRP.Brand.Peach)

		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x + side * 0.08, y + side * 0.08, side * 0.84, side * 0.84)
	end

	return p
end

 
local PET_FRAME = {
	cat = { cam = Vector(70, 40, 30),  look = Vector(0, 0, 12), seq = "sitting01" },
	dog = { cam = Vector(118, 68, 48), look = Vector(0, 0, 22), seq = "idle_happypant" },
}

V.pet = function(parent, l, big)
	local C = MRP_Pets and MRP_Pets.Config
	local def = C and C.Species and C.Species[l[2]]
	local frame = PET_FRAME[l[2]]

	if not (def and def.model and frame) then return iconTile(parent, "paw", big) end

	local p = modelPanel(parent, def.model, 32, frame.cam, frame.look)
	local ent = p:GetEntity()

	if IsValid(ent) then
		local seq = ent:LookupSequence(frame.seq)
		if seq and seq >= 0 then ent:ResetSequence(seq) end
		ent:SetModelScale(def.scale or 1)
	end

	p.LayoutEntity = function(self, e)
		local spin = big or hovered(self)
		if spin then self:RunAnimation() end

		self.m_yaw = (self.m_yaw or 0) + (spin and FrameTime() * 22 or 0)
		e:SetAngles(Angle(0, self.m_yaw % 360, 0))
	end

	return clipPaint(p, big)
end

 
V.wep = function(parent, l, big)
	if not vgui.GetControlTable("MRPWeaponView") then return iconTile(parent, "weapon", big) end

	local p = vgui.Create("MRPWeaponView", parent)
	p:SetWeapon(l[2])
	p:SetMouseInputEnabled(false)

	if big then
		 
		 
		p:SetSpin(true)
		if p.SetInteractive then p:SetInteractive(true) end
	else
		local think = p.Think
		p.Think = function(self)
			self:SetSpin(hovered(self))
			if think then think(self) end
		end
	end

	 
	p.ShowAttachments = function(self, atts)
		local d = self.m_display
		if d and d.SetAttachments then pcall(d.SetAttachments, d, atts or {}) end
		 
		 
		self.m_attsKey = table.concat(atts or {}, ",")
	end

	





	if not big and MRP.Photo and p.PhotoScene then
		local paint = p.Paint

		p.Paint = function(self, w, h)
			if wholly(self) then return paint(self, w, h) end
		end

		return MRP.Photo.Wrap(p, {
			live = function(self) return self.m_spin and wholly(self) end,
			ready = function(self) return self:PhotoReady() end,
			scene = function(self, rtw, rth, w, h) self:PhotoScene(rtw, rth, w, h) end,
			signature = function(self) return self.m_class, self.m_display, self.m_attsKey end,
		})
	end

	return wholeOnly(p)
end

 
 
 
 
V.skin = function(parent, l, big)
	 
	if (big or l[5]) and vgui.GetControlTable("MRPWeaponView") then
		if not big then
			local p = V.wep(parent, { "wep", l[2] }, false)
			if IsValid(p) and p.ShowAttachments then
				timer.Simple(0, function() if IsValid(p) then p:ShowAttachments({ l[3] }) end end)
			end
			return p
		end

		local p = V.wep(parent, { "wep", l[2] }, true)
		if IsValid(p) and p.ShowAttachments then
			timer.Simple(0, function() if IsValid(p) then p:ShowAttachments({ l[3] }) end end)
		end
		return p
	end

	local mat = isstring(l[4]) and l[4] ~= "" and Material(l[4], "smooth mips") or nil
	if not mat or mat:IsError() then return iconTile(parent, "palette", big) end

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)
	p.Paint = function(_, w, h)
		 
		local iw, ih = mat:Width(), mat:Height()
		local sc = math.min(w / iw, h / ih) * 0.9
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect((w - iw * sc) / 2, (h - ih * sc) / 2, iw * sc, ih * sc)
	end

	return p
end

 
 
 
 
 
 
 
 
V.model = function(parent, l, big)
	local path = l[2]
	if not (isstring(path) and file.Exists(path, "GAME")) then return iconTile(parent, "box", big) end

	local opts = istable(l[3]) and l[3] or {}
	local stored = isstring(opts.ent) and scripted_ents.GetStored(opts.ent)
	local animate = stored and istable(stored.t) and isfunction(stored.t.PreviewAnimate) and stored.t.PreviewAnimate or nil

	local p = vgui.Create("DModelPanel", parent)
	p:SetModel(path)
	p:SetAmbientLight(Color(70, 70, 80))
	p:SetDirectionalLight(BOX_TOP, Color(200, 200, 205))
	p:SetDirectionalLight(BOX_FRONT, Color(160, 160, 170))
	p:SetFOV(30)
	p:SetMouseInputEnabled(false)

	local ent = p:GetEntity()
	if not IsValid(ent) then p:Remove() return iconTile(parent, "box", big) end

	if isnumber(opts.skin) then ent:SetSkin(opts.skin) end

	local mins, maxs = ent:GetRenderBounds()
	local center = (mins + maxs) * 0.5
	local radius = math.max((maxs - mins):Length() * 0.5, 1)
	local dir = Vector(1, -0.55, 0.45)
	dir:Normalize()

	p:SetLookAt(center)
	p:SetCamPos(center + dir * radius / math.sin(math.rad(15)) * (big and 1.05 or 0.95))

	p.m_yaw = 25
	p.LayoutEntity = function(self, e)
		if big or hovered(self) then
			self.m_yaw = self.m_yaw + FrameTime() * 35
			if animate then pcall(animate, e) end
		end
		e:SetAngles(Angle(0, self.m_yaw % 360, 0))
	end

	return clipPaint(p, big)
end

 
 
V.stat = function(parent, l, big)
	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(self, w, h)
		local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
		local font = big and MRP.Font.Hero or MRP.Font.Display
		local hov = MRP.Motion(self, "hov", hovered(self) and 1 or 0)

		MRP.Draw.Text(l[2] or "", font, w / 2, h / 2 - MRP.S(10) - hov * MRP.S(4), gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Upper(l[3] or ""), MRP.Font.Label, w / 2, h / 2 + MRP.S(big and 56 or 34), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return p
end

 
local function compGrade()
	return MRP_Tuning and MRP_Tuning.GOLD_GRADE or 5
end

local function compColor()
	return MRP.Color.Rarity and MRP.Color.Rarity[compGrade()] or MRP.Color.Accent
end

local function compGrad()
	return MRP.Grad.Rarity and MRP.Grad.Rarity[compGrade()] or MRP.Grad.Brand
end






 
local function compEffects(text)
	local rows = {}
	local body, note = string.match(text or "", "^(.-)%. (.+)$")
	body = body or text or ""

	for part in string.gmatch(body, "[^,]+") do
		part = string.Trim(part)

		local v, t = string.match(part, "^(.-%%)%s+(.+)$")
		if v then rows[#rows + 1] = { v = v, t = t } elseif part ~= "" then note = note and (part .. ". " .. note) or part end
	end

	return rows, note
end

local function compTile(parent, slotId, icon, big)
	local T = MRP_Tuning
	local slot = T and T.SlotByID and T.SlotByID[slotId]
	if not slot then return nil end

	local glyph = T.SlotIcon and T.SlotIcon(slot) or icon or "gauge"
	local grade = compGrade()
	local name = T.PartName and T.PartName(slot, grade) or slot.name or ""
	local rows, note = compEffects(T.DescribeOption and T.DescribeOption(slot, grade) or "")

	 
	local below = {}
	local belowName = T.GradeName and T.GradeName(grade - 1) or nil

	if belowName and T.DescribeOption and slot.kind ~= "choice" then
		for _, r in ipairs((compEffects(T.DescribeOption(slot, grade - 1)))) do below[r.t] = r.v end
	end

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(self, w, h)
		local hov = MRP.Motion(self, "hov", hovered(self) and 1 or 0)
		local col = compColor()

		if not big then
			local is = math.min(w, h) * 0.42
			local strip = MRP.S(4)

			MRP.Draw.GradientRounded(w / 2 - is * 0.5 - strip * 3, h / 2 - is * 0.4, strip, is * 0.8, strip * 0.5, compGrad(), 90)
			MRP.Icon(glyph, (w - is) / 2, h / 2 - is / 2 - hov * MRP.S(3), is, col)

			return
		end

		 
		local rowH, gap = MRP.S(64), MRP.S(MRP.Space.SM)
		local noteLines = note and MRP.WrapText(note, MRP.Font.Body, math.min(w * 0.8, MRP.S(620))) or {}
		local is = math.min(MRP.S(120), h * 0.2)
		local total = is + MRP.S(MRP.Space.MD) + MRP.LineHeight("H3") + MRP.S(MRP.Space.LG)
			+ #rows * (rowH + gap) + #noteLines * MRP.LineHeight("Body")
		local y = math.max(MRP.S(MRP.Space.MD), (h - total) / 2)

		MRP.Icon(glyph, (w - is) / 2, y, is, col)
		y = y + is + MRP.S(MRP.Space.MD)

		MRP.Draw.Text(name, MRP.Font.H3, w / 2, y, col, TEXT_ALIGN_CENTER)
		y = y + MRP.LineHeight("H3") + MRP.S(MRP.Space.LG)

		local rw = math.min(w * 0.8, MRP.S(620))
		local rx = (w - rw) / 2
		local pad = MRP.S(MRP.Space.MD)
		local strip = MRP.S(5)

		for _, r in ipairs(rows) do
			MRP.Draw.RoundedBox(rx, y, rw, rowH, MRP.S(MRP.Radius.MD), MRP.Color.ControlBg)
			MRP.Draw.GradientRounded(rx + pad * 0.5, y + pad * 0.6, strip, rowH - pad * 1.2, strip * 0.5, compGrad(), 90)

			local tx = rx + pad + strip + pad * 0.5
			MRP.Draw.Text(r.v, MRP.Font.H3, tx, y + rowH / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetFont(MRP.Font.H3)
			tx = tx + math.max(surface.GetTextSize(r.v), MRP.S(96)) + pad

			local was = below[r.t]
			local right = was and (belowName .. " : " .. was) or (belowName and "nouveau à ce cran" or "")
			surface.SetFont(MRP.Font.Small)
			local rightW = surface.GetTextSize(right)

			MRP.Draw.Text(MRP.Truncate(r.t, MRP.Font.BodyStrong, rx + rw - pad - rightW - pad - tx), MRP.Font.BodyStrong,
				tx, y + rowH / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(right, MRP.Font.Small, rx + rw - pad, y + rowH / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			y = y + rowH + gap
		end

		for _, line in ipairs(noteLines) do
			MRP.Draw.Text(line, MRP.Font.Body, w / 2, y, MRP.Color.TextSoft, TEXT_ALIGN_CENTER)
			y = y + MRP.LineHeight("Body")
		end
	end

	return p
end

 
 
V.tunelogos = function(parent, l, big)
	local T = MRP_Tuning
	local icons = {}

	for _, slot in ipairs(T and T.Slots or {}) do
		local sold = T.IsCompSlot and T.IsCompSlot(slot) or (slot.kind == "tier" and (slot.prices and (slot.prices[4] or 0) > 0))
		if sold and slot.icon and #icons < 8 then icons[#icons + 1] = slot.icon end
	end

	if #icons == 0 then return iconTile(parent, "gauge", big) end

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	p.Paint = function(self, w, h)
		local cols = 4
		local rows = math.ceil(#icons / cols)
		local cell = math.min(w / cols, h / rows) * 0.82
		local gap = cell * 0.12
		local gw, gh = cols * cell + (cols - 1) * gap, rows * cell + (rows - 1) * gap
		local x0, y0 = (w - gw) / 2, (h - gh) / 2
		local hov = MRP.Motion(self, "hov", hovered(self) and 1 or 0)

		for i, icon in ipairs(icons) do
			local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
			local x, y = x0 + c * (cell + gap), y0 + r * (cell + gap)
			local is = cell * 0.56

			 
			 
			local strip = math.max(MRP.S(3), cell * 0.05)

			 
			 
			local tr = MRP.S(MRP.Radius.LG)
			MRP.Draw.RoundedBox(x, y, cell, cell, tr, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
			MRP.Draw.EdgeBar(x, y, cell, cell, tr, strip, compColor(), "left")
			MRP.Icon(icon, x + (cell - is) / 2 + strip / 2, y + (cell - is) / 2, is, compColor())
		end
	end

	return p
end

 
V.super = function(parent, l, big)
	local M = MRP_Combat
	local sup = M and M.SuperById and M.SuperById[l[2]]

	if not (sup and vgui.GetControlTable("MRPCombatStage")) then return iconTile(parent, "fist", big) end

	local p = vgui.Create("MRPCombatStage", parent)
	p:SetSuper(sup)
	p:SetMouseInputEnabled(big == true)

	if big then return wholeOnly(p) end

	frozenUnlessHovered(p)

	





	if MRP.Photo and p.PhotoScene then
		local scene = p.PaintScene

		p.PaintScene = function(self, w, h)
			if wholly(self) then return scene(self, w, h) end
		end

		MRP.Photo.Wrap(p, {
			method = "PaintScene",
			live = hovered,
			ready = function(self) return self:PhotoReady() end,
			scene = function(self, rtw, rth, w, h) self:PhotoScene(rtw, rth, w, h) end,
			 
			signature = function(self)
				local C = MRP.Color
				local a, b, m = C.Surface, C.Border, C.TextMuted

				return self.sup or self.tech, ((a.r * 256 + a.g) * 256 + a.b) * 16777216 + (b.r * 256 + b.g) * 256 + b.b,
					(m.r * 256 + m.g) * 256 + m.b
			end,
		})

		return p
	end

	return wholeOnly(p)
end

 
 
V.tune = function(parent, l, big)
	local icon, class, view = l[2] or "gauge", l[3], l[4]

	 
	 
	local tile = l[5] and compTile(parent, l[5], icon, big)
	if tile then return tile end

	if big and class and vgui.GetControlTable("MRPTuningViewer") then
		local p = vgui.Create("MRPTuningViewer", parent)

		if p:SetVehicleClass(class) ~= false then
			if p.SetFraming then p:SetFraming(1.35) end
			if p.SetView then p:SetView(view or "overview", true) end
			 
			if l[5] and p.SetMarkers then
				local slot = MRP_Tuning.SlotByID and MRP_Tuning.SlotByID[l[5]]
				p:SetMarkers({ { slot = l[5], name = slot and slot.name, focus = true } })
			end
			return clipPaint(p, big)
		end

		p:Remove()
	end

	return iconTile(parent, icon, big)
end














local function hexColor(h, mul)
	local c = MRP_Tuning.HexRGB and MRP_Tuning.HexRGB(h)
	if not c then return MRP.Color.TextSoft end

	mul = mul or 1

	return Color(math.Clamp(c[1] * mul, 0, 255), math.Clamp(c[2] * mul, 0, 255), math.Clamp(c[3] * mul, 0, 255))
end

local function stop(col, pos) return { col = col, pos = pos } end

local function tileGrad(it)
	local spec = MRP_Tuning.ParsePaint(it.layer, it.code)
	if not spec then return nil end

	if spec.b then
		return { angle = 45, stop(hexColor(spec.a), 0), stop(hexColor(spec.b), 1) }
	end

	 
	return { angle = 90, stop(MRP.Mix(hexColor(spec.a), MRP.Color.White, 0.65), 0),
		stop(hexColor(spec.a), 0.45), stop(hexColor(spec.a, 0.35), 1) }
end

 
 
local function anyCarClass(class)
	if isstring(class) and scripted_ents.GetStored(class) then return class end

	for _, it in ipairs(Shop.Data and Shop.Data.items or {}) do
		local l = it.l
		if istable(l) and (l[1] == "dealer" or l[1] == "car") and isstring(l[2]) and scripted_ents.GetStored(l[2]) then return l[2] end
	end
end








local function smokeDemo(parent, class)
	local T = MRP_Tuning
	class = anyCarClass(class)

	if not (class and T.SmokeRainbowCode and vgui.GetControlTable("MRPTuningViewer")) then return nil end

	local v = vgui.Create("MRPTuningViewer", parent)

	if not (v.SetStudio and v.SetLivePaint and v.SetFocusLayer) or v:SetVehicleClass(class) == false then
		v:Remove()
		return nil
	end

	v:SetMouseInputEnabled(false)
	v.m_touched = true
	v:SetStudio(true)
	 
	 
	if v.SetLighting then v:SetLighting("night") end
	if v.SetView then v:SetView("smoke", true) end
	v:SetFocusLayer("smoke")
	 
	if v.SetSmokeShowcase then v:SetSmokeShowcase(true) end

	 
	 
	local shown
	local think = v.Think

	v.Think = function(self)
		local rainbow = (RealTime() - (self.m_demoStart or 0)) % 9 < 6

		if rainbow ~= shown then
			shown = rainbow
			self:SetLivePaint({ smoke = rainbow and T.SmokeRainbowCode or "xffffff" })

			if self.SetBanner then
				self:SetBanner(rainbow and "Fumée multicolore" or "Fumée blanche d'origine",
					rainbow and "Ce que vous débloquez" or "Pour comparer")
			end
		end

		if think then return think(self) end
	end
	v.m_demoStart = RealTime()

	return v
end









local FAMILY_STEP = 3  
local FAMILY_ORBIT = 14  

local function familyDemo(parent, cat, class)
	local T = MRP_Tuning
	class = anyCarClass(class)

	local items = T.UnlockItems(cat.id)

	if not (class and items[1] and vgui.GetControlTable("MRPTuningViewer")) then return nil end

	local v = vgui.Create("MRPTuningViewer", parent)

	if not (v.SetStudio and v.SetLivePaint) or v:SetVehicleClass(class) == false then
		v:Remove()
		return nil
	end

	v:SetStudio(true)
	if v.SetLighting then v:SetLighting("studio") end
	if v.SetView then v:SetView("overview", true) end

	local shown
	local think = v.Think

	v.Think = function(self)
		local i = math.floor((RealTime() - self.m_demoStart) / FAMILY_STEP) % #items + 1

		if i ~= shown then
			shown = i
			self:SetLivePaint({ primary = items[i].code })

			if self.SetBanner then self:SetBanner(items[i].name, cat.name) end
		end

		local to = self.m_to

		if not self.m_touched and not self.m_drag and istable(to) and to.yaw then
			to.yaw = to.yaw + FAMILY_ORBIT * FrameTime()
			self.m_from = to
		end

		if think then return think(self) end
	end
	v.m_demoStart = RealTime()

	return v
end

V.tunepaint = function(parent, l, big)
	local T = MRP_Tuning
	local cat = T and T.UnlockByID and T.UnlockByID[l[2]]

	if not cat or not isfunction(T.UnlockItems) then return iconTile(parent, "palette", big) end

	 
	if big and cat.kind == "smoke" then
		local ok, v = pcall(smokeDemo, parent, l[3])
		if ok and IsValid(v) then return v end
	elseif big and cat.kind == "family" then
		local ok, v = pcall(familyDemo, parent, cat, l[3])
		if ok and IsValid(v) then return v end
	end

	local items = T.UnlockItems(cat.id)
	local grads = {}

	for i, it in ipairs(items) do
		if it.layer == "primary" then grads[i] = tileGrad(it) end
	end

	local p = vgui.Create("Panel", parent)
	p:SetMouseInputEnabled(false)

	 
	 
	local function bands(w, h, shift)
		local n = 24
		local bw = w / n

		for i = 0, n - 1 do
			MRP.Draw.Box(math.floor(i * bw), 0, math.ceil(bw) + 1, h, HSVToColor((i / n * 360 + shift) % 360, 0.75, 0.95))
		end
	end

	local function pattern(mat, x, y, tw, th)
		MRP.Draw.Box(x, y, tw, th, MRP.Color.Surface)
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(mat)

		 
		local s = math.max(tw, th)
		surface.DrawTexturedRect(x + (tw - s) / 2, y + (th - s) / 2, s, s)
	end

	 
	 
	if cat.kind == "smoke" and not big then
		p.Think = function(self)
			local want = hovered(self) and wholly(self)

			if want and not IsValid(self.m_demo) and not self.m_demoFailed then
				local ok, v = pcall(smokeDemo, self, l[3])

				if ok and IsValid(v) then
					v:Dock(FILL)
					self.m_demo = v
				else
					self.m_demoFailed = true
				end
			elseif not want and IsValid(self.m_demo) then
				self.m_demo:Remove()
				self.m_demo = nil
			end
		end
	end

	p.Paint = function(self, w, h)
		local r = MRP.S(MRP.Radius.MD)

		 
		if cat.kind == "smoke" then
			if IsValid(self.m_demo) then return end

			local shift = (big or hovered(self)) and (RealTime() * 40) % 360 or 0

			return MRP.Draw.Clip(0, 0, w, h, r, bands, w, h, shift)
		end

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Sunken)

		local n = math.max(#items, 1)
		local pad = MRP.S(big and MRP.Space.MD or MRP.Space.XS)
		local gap = MRP.S(MRP.Space.XS)
		local cols = math.max(1, math.ceil(math.sqrt(n * (w / math.max(h, 1)))))
		local rows = math.ceil(n / cols)
		local tw = (w - pad * 2 - gap * (cols - 1)) / cols
		local th = (h - pad * 2 - gap * (rows - 1)) / rows
		local tr = MRP.S(MRP.Radius.XS)

		for i, it in ipairs(items) do
			local x = pad + ((i - 1) % cols) * (tw + gap)
			local y = pad + math.floor((i - 1) / cols) * (th + gap)

			if grads[i] then
				MRP.Draw.GradientRounded(x, y, tw, th, tr, grads[i])
			elseif it.layer == "pattern" and isfunction(T.PatternPreviewMaterial) then
				MRP.Draw.Clip(x, y, tw, th, tr, pattern, T.PatternPreviewMaterial(string.sub(it.code, 2)), x, y, tw, th)
			else
				MRP.Draw.RoundedBox(x, y, tw, th, tr, MRP.Color.Surface)
			end
		end
	end

	return p
end

 
 
V.car = function(parent, l, big)
	if not vgui.GetControlTable("MRPTuningViewer") then return iconTile(parent, "gauge", big) end

	local p = vgui.Create("MRPTuningViewer", parent)

	if p:SetVehicleClass(l[2]) == false then
		p:Remove()
		return iconTile(parent, "gauge", big)
	end

	p:SetMouseInputEnabled(big == true)
	 
	if not big then p.m_touched = true end
	 
	if big and p.SetFraming then p:SetFraming(1.35) end
	if p.SetView then p:SetView("overview", true) end

	return clipPaint(p, big, true)
end

 
 
 
 
 
local function studioCar(parent, class)
	if not vgui.GetControlTable("MRPTuningViewer") then return nil end

	local p = vgui.Create("MRPTuningViewer", parent)

	if not p.SetStudio or p:SetVehicleClass(class) == false then
		p:Remove()
		return nil
	end

	p:SetStudio(true)
	if p.SetLighting then p:SetLighting("studio") end
	if p.SetView then p:SetView("overview", true) end
	p:SetMouseInputEnabled(true)

	return p
end

V.dealer = function(parent, l, big)
	if big then
		local ok, p = pcall(studioCar, parent, l[2])
		if ok and IsValid(p) then return p end
	end

	local data = MRP.Sync and MRP.Sync.Get("mrp_concession.catalog")
	local view

	for _, v in ipairs(istable(data) and istable(data.vehicles) and data.vehicles or {}) do
		if v.class == l[2] then view = v.view end
	end

	if not (view and vgui.GetControlTable("MRPConcessionViewer")) then return V.car(parent, l, big) end

	local p = vgui.Create("MRPConcessionViewer", parent)
	p:SetVehicle(view)
	p:SetPaint(color_white)
	p:SetMouseInputEnabled(big == true)
	 
	if not big and p.SetStatic then p:SetStatic(true) end

	return clipPaint(p, big, true)
end

 
 
 

 
 
 
function Shop.MakeVisual(parent, item, big, card)
	local l = istable(item.l) and item.l or { "icon", "bag" }
	local make = V[l[1]] or V.icon

	local ok, p = pcall(make, parent, l, big)

	if not ok or not IsValid(p) then
		if not ok then ErrorNoHalt("[mrp_shop] visuel " .. tostring(l[1]) .. " : " .. tostring(p) .. "\n") end
		p = iconTile(parent, (Shop.SectionById[item.s] or {}).icon or "bag", big)
	end

	p.m_card = card

	return p
end

