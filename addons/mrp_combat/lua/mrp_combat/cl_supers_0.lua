-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/cl_supers.lua
















local M = MRP_Combat

local function S(n) return MRP.S(n) end

 
 
 

M.MyOwned = M.MyOwned or {}
M.MyAll = M.MyAll or false

 
function M.OwnsSuper(_, sup)
	if not sup then return false end
	if M.FreeSuper(sup) or M.MyAll then return true end

	return M.MyOwned[sup.id] == true
end

net.Receive("mrp_combat.Owned", function()
	M.MyAll = net.ReadBool()
	table.Empty(M.MyOwned)

	for _ = 1, net.ReadUInt(5) do
		local sup = M.Supers[net.ReadUInt(5)]
		if sup then M.MyOwned[sup.id] = true end
	end

	hook.Run("MRP_Combat.OwnedChanged")
end)

local function formatGold(ug)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end

	return ("%.4f G"):format(ug / 1e6)
end

local function buy(sup, gold)
	local price = M.Price(sup, gold and "gold" or "money")
	if not price then return end

	local label = gold and formatGold(price) or MRP.Money(price)

	MRP.Confirm(("Acheter « %s »"):format(sup.name),
		("%s pour %s. Acheté une fois, il est à vous sur tous vos personnages."):format(sup.name, label),
		function()
			net.Start("mrp_combat.Buy")
				net.WriteUInt(sup.index, 5)
				net.WriteBool(gold)
				net.WriteUInt(price, 32)
			net.SendToServer()
		end, { confirmLabel = "Acheter" })
end

 
local function buyTech(tech)
	local price = M.TechPrice(tech)
	if not price then return end

	MRP.Confirm(("Apprendre « %s »"):format(tech.name),
		("%s pour %s. Appris par ce personnage seulement : un autre personnage devra l'apprendre à son tour.")
			:format(tech.name, MRP.Money(price)),
		function()
			net.Start("mrp_combat.BuyTech")
				net.WriteUInt(tech.index, 4)
				net.WriteUInt(price, 32)
			net.SendToServer()
		end, { confirmLabel = "Apprendre" })
end






local reminded = {}

function M.TechReminder(id)
	local tech = M.TechById[id]
	if not tech then return end

	local now = RealTime()
	if (reminded[id] or 0) > now then return end
	reminded[id] = now + 60

	local key = (M.View and M.View.KeyName and M.View.KeyName("combat_super_choix")) or "touche non assignée"
	MRP.Notify(("%s : à apprendre dans la fenêtre des finishers (%s, onglet Coups)."):format(tech.name, key), "info", 4)
end

local function equip(sup)
	RunConsoleCommand("mrp_combat_super", sup.id)
	MRP.Play("Select")
	MRP.Notify(("%s équipé : %s le déclenche, jauge suffisante, face à l'adversaire."):format(sup.name,
		(M.View and M.View.KeyName and M.View.KeyName("combat_suplex")) or "la touche des supers"), "brand", 5)
end

 
local function tierColor(sup)
	local tier = M.TierById[M.TierOf(sup)]
	local rank = tier and tier.rank or 1

	return rank == 1 and MRP.Color.TextMuted or MRP.Color.Rarity[rank == 2 and 3 or 5]
end

local SPACE_TEXT = {
	behind = "Il faut de la place derrière vous",
	front = "Il faut de la place devant vous",
	up = "Il faut de la hauteur",
}

 
 
 

local VICTIM_MODEL = "models/player/group01/male_07.mdl"
local IDLE = 0.6      
local HOLD = 0.9      
local GRAVITY = -700  

local SO, SN = M.NewPose(), M.NewPose()
local smat = Matrix()
local qmul, qrot = M.Q.mul, M.Q.rot






local function stageBuild(ent, count)
	local st = ent.mrpStage
	if not IsValid(st) then return end

	local L, rigid = st:LayersFor(ent)
	if not L then return end

	local r = M.Rigs[M.RigKey(ent)]
	if not r or r.n ~= ent:GetBoneCount() then return end

	local n = M.ReadPose(ent, r, SO, count)
	M.Compose(r, SO, L, nil, SN)

	for i = 0, n - 1 do
		if SO.ok[i] and (SN.changed[i] or rigid) then
			local qx, qy, qz, qw = SN.qx[i], SN.qy[i], SN.qz[i], SN.qw[i]
			local px, py, pz = SN.px[i], SN.py[i], SN.pz[i]

			if rigid then
				local rx, ry, rz = qrot(rigid.qx, rigid.qy, rigid.qz, rigid.qw, px - rigid.cx, py - rigid.cy, pz - rigid.cz)
				px, py, pz = rigid.cx + rx + rigid.dx, rigid.cy + ry + rigid.dy, rigid.cz + rz + rigid.dz
				qx, qy, qz, qw = qmul(rigid.qx, rigid.qy, rigid.qz, rigid.qw, qx, qy, qz, qw)
			end

			ent:SetBoneMatrix(i, M.ToMatrix(smat, qx, qy, qz, qw, px, py, pz, SN.s[i]))
		end
	end
end

local function dress(ent, ply)
	if not IsValid(ply) then return end

	ent:SetSkin(ply:GetSkin())
	for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
	for i = 0, 31 do
		local s = ply:GetSubMaterial(i)
		if s and s ~= "" then ent:SetSubMaterial(i, s) end
	end
	ent:SetMaterial(ply:GetMaterial())
	ent:SetModelScale(ply:GetModelScale(), 0)

	local col = ply:GetPlayerColor()
	ent.GetPlayerColor = function() return col end
end

local function makeModel(model, stage)
	local ent = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)

	local seq = ent:LookupSequence("idle_fist")
	if not seq or seq < 0 then seq = ent:LookupSequence("idle_all_01") end
	if seq and seq >= 0 then ent:ResetSequence(seq) end

	ent.mrpStage = stage
	ent:AddCallback("BuildBonePositions", stageBuild)

	return ent
end

 
local setLayer

local STAGE = {}

function STAGE:Init()
	self.yaw = 32
	self.t0 = RealTime()
	self.LA = { {}, {} }
	self.LV = { {}, {} }
	self.rigid = { qx = 0, qy = 0, qz = 0, qw = 1, cx = 0, cy = 0, cz = 0, dx = 0, dy = 0, dz = 0 }
	self:SetCursor("sizewe")

	local ply = LocalPlayer()
	local model = IsValid(ply) and ply:GetModel() or VICTIM_MODEL
	if not util.IsValidModel(model) then model = VICTIM_MODEL end

	self.a = makeModel(model, self)
	if IsValid(self.a) then dress(self.a, ply) end

	self.v = makeModel(util.IsValidModel(VICTIM_MODEL) and VICTIM_MODEL or model, self)
end

function STAGE:OnRemove()
	if IsValid(self.a) then self.a:Remove() end
	if IsValid(self.v) then self.v:Remove() end
end

function STAGE:SetSuper(sup)
	if self.sup == sup and not self.tech then return end

	self.sup, self.tech = sup, nil
	self.t0 = RealTime()
	self.cycle = nil
end

 
function STAGE:SetTech(tech)
	if self.tech == tech then return end

	self.tech, self.sup = tech, nil
	self.t0 = RealTime()
	self.cycle = nil
end

 
local TECH_GAP = 40

function STAGE:TechLayers(ent)
	local garde = M.Clips.garde
	local clip = M.Clip(self.tech.clip)
	if not (garde and clip) then return nil end

	self.cycle = self.cycle or (IDLE + clip.dur + HOLD)

	local now = RealTime()
	local st = (now - self.t0) % self.cycle - IDLE

	if ent == self.a then
		local L = self.LA
		local list = { setLayer(L[1], garde, now, 1, 0, 0, ent:GetModelScale()) }

		if st >= 0 and st < clip.dur then
			local l2 = setLayer(L[2], clip, st, M.Fade(st, clip.dur, 0.08, 0.2), 0, 0, ent:GetModelScale())
			l2.parts = clip.kind == "full" and "full" or "upper"
			list[2] = l2
		end

		return list
	end

	if ent ~= self.v then return nil end

	return { setLayer(self.LV[1], garde, now + 0.4, 1, 180, TECH_GAP) }
end

function STAGE:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	self.drag = gui.MouseX()
	self:MouseCapture(true)
end

function STAGE:OnMouseReleased()
	self.drag = nil
	self:MouseCapture(false)
end







function STAGE:Flight(sup, t)
	local R = self.rigid
	local launch = sup.launch or Vector(300, 0, 150)

	 
	local vx, vy, vz = launch.x * 0.45, launch.y * 0.45, math.max(launch.z, 90)
	local g = -GRAVITY
	local tland = (vz + math.sqrt(vz * vz + 2 * g * 30)) / g
	local u = math.min(t / tland, 1)
	local tt = math.min(t, tland)

	local dx, dy = vx * tt, vy * tt
	local len = math.sqrt(dx * dx + dy * dy)
	if len > 110 then dx, dy = dx * 110 / len, dy * 110 / len end

	 
	if sup.pinAt and u >= 1 then
		local want = sup.pinAt - (sup.start or 34)
		dx = Lerp(math.min((t - tland) / 0.2, 1), dx, want)
	end

	R.dx, R.dy, R.dz = dx, dy, vz * tt - 0.5 * g * tt * tt

	 
	local a = math.rad(90 * u * u * (3 - 2 * u)) * 0.5
	local fx, fy, fz, fw = 0, math.sin(a), 0, math.cos(a)

	 
	local spin = sup.spin and sup.spin.z or 0
	local b = (spin * 0.35 * tt) * 0.5
	local sx, sy, sz, sw = 0, 0, math.sin(b), math.cos(b)

	R.qx, R.qy, R.qz, R.qw = qmul(sx, sy, sz, sw, fx, fy, fz, fw)
	R.cx, R.cy, R.cz = sup.start or 34, 0, 36

	return R
end

function setLayer(L, clip, t, w, yaw, ox, scale)
	L.clip, L.t, L.w, L.parts = clip, t, w, "full"
	L.yaw, L.pitch = yaw, 0
	L.ox, L.oy, L.oz, L.scale = ox, 0, 0, scale or 1

	return L
end

 
function STAGE:LayersFor(ent)
	if self.tech then return self:TechLayers(ent) end

	local sup = self.sup
	local garde = M.Clips.garde
	if not (sup and garde) then return nil end

	local clipA = M.SuperClip(sup, 1)
	if not clipA then return nil end

	local ev = clipA.events or {}
	local impact = ev.impact or ev.ragdoll or 0.3

	if not self.cycle then
		local tail = clipA.dur

		if not sup.clipV then
			local launch = sup.launch or Vector(0, 0, 150)
			local vz = math.max(launch.z, 90)
			tail = math.max(tail, impact + (vz + math.sqrt(vz * vz - 2 * GRAVITY * 30)) / -GRAVITY + 0.5)
		end

		self.cycle = IDLE + tail + HOLD
	end

	local t = (RealTime() - self.t0) % self.cycle
	local st = t - IDLE
	local now = RealTime()

	if ent == self.a then
		local L = self.LA
		local list = { setLayer(L[1], garde, now, 1, 0, 0, ent:GetModelScale()) }

		if st >= 0 and st < clipA.dur then
			list[2] = setLayer(L[2], clipA, st, M.Fade(st, clipA.dur, 0.12, 0.35), 0, 0, ent:GetModelScale())
		end

		return list
	end

	if ent ~= self.v then return nil end

	local L = self.LV
	local start = sup.start or M.SuplexStart

	 
	if sup.clipV then
		local clipV = M.Clip(sup.clipV)

		if clipV and st >= 0 then
			return { setLayer(L[1], clipV, math.min(st, clipV.dur), 1, 0, 0) }
		end

		return { setLayer(L[1], garde, now + 0.4, 1, 180, start) }
	end

	 
	local base = setLayer(L[1], garde, st >= impact and IDLE + impact or now + 0.4, 1, 180, start)

	if st >= impact then
		return { base }, self:Flight(sup, st - impact)
	end

	return { base }
end

function STAGE:Think()
	if self.drag then
		local x = gui.MouseX()
		self.yaw = self.yaw + (x - self.drag) * 0.45
		self.drag = x
	end

	 
	for _, ent in ipairs({ self.a, self.v }) do
		if IsValid(ent) and M.Rigs[M.RigKey(ent)] == nil then M.RigFor(ent) end
	end
end

local FOCUS = Vector(26, 0, 30)
local MANNEQUIN = Material("models/debug/debugwhite")

 
local function stageCamera(self)
	local ang = Angle(11, 180 + self.yaw, 0)
	local dist = 235
	 
	local eye = FOCUS - ang:Forward() * dist - ang:Right() * 38

	return eye, ang
end






local function drawStage(self, l, t, w, h)
	local C = MRP.Color

	 
	render.SetColorMaterial()
	local mat = Color(C.Border.r, C.Border.g, C.Border.b, 255)
	render.DrawQuadEasy(Vector(30, 0, 0.2), Vector(0, 0, 1), 250, 170, mat, 0)
	render.DrawQuadEasy(Vector(30, 0, 0.4), Vector(0, 0, 1), 230, 150, Color(C.Surface.r, C.Surface.g, C.Surface.b, 255), 0)

	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(FOCUS)
	render.ResetModelLighting(0.32, 0.32, 0.36)
	render.SetModelLighting(BOX_TOP, 1, 0.98, 0.94)
	render.SetModelLighting(BOX_FRONT, 0.62, 0.64, 0.7)
	render.SetModelLighting(BOX_RIGHT, 0.45, 0.42, 0.4)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)

	if l then render.SetScissorRect(l, t, l + w, t + h, true) end

	self.a:InvalidateBoneCache()
	self.a:SetupBones()
	self.a:DrawModel()

	 
	local m = C.TextMuted
	render.MaterialOverride(MANNEQUIN)
	render.SetColorModulation(m.r / 255 * 0.8, m.g / 255 * 0.8, m.b / 255 * 0.8)
	self.v:InvalidateBoneCache()
	self.v:SetupBones()
	self.v:DrawModel()
	render.MaterialOverride(nil)
	render.SetColorModulation(1, 1, 1)

	if l then render.SetScissorRect(0, 0, 0, 0, false) end
	render.SuppressEngineLighting(false)
end

 
function STAGE:PaintScene(w, h)
	local x, y = self:LocalToScreen(0, 0)
	local eye, ang = stageCamera(self)

	cam.Start3D(eye, ang, 42, x, y, w, h, 5, 4096)
		drawStage(self, x, y, w, h)
	cam.End3D()
end

 
 
 
 
function STAGE:PhotoScene(rtw, rth, w, h)
	local eye, ang = stageCamera(self)

	cam.Start({ type = "3D", origin = eye, angles = ang, fov = 42,
		x = 0, y = 0, w = rtw, h = rth, aspect = w / math.max(h, 1), znear = 5, zfar = 4096 })

	local ok, err = pcall(drawStage, self)

	 
	render.MaterialOverride(nil)
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
	cam.End3D()

	if not ok then error(err, 0) end
end

 
function STAGE:PhotoReady()
	return IsValid(self.a) and IsValid(self.v) and M.Clips.garde ~= nil
		and M.Rigs[M.RigKey(self.a)] ~= nil and M.Rigs[M.RigKey(self.v)] ~= nil
end

function STAGE:Paint(w, h)
	local C = MRP.Color
	MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), C.Sunken)

	if not (IsValid(self.a) and IsValid(self.v) and (self.sup or self.tech)) then return end

	if not M.Clips.garde then
		draw.SimpleText("Animations en chargement…", MRP.Font.Small, w / 2, h / 2, C.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	self:PaintScene(w, h)

	draw.SimpleText("Glisser pour tourner", MRP.Font.Micro, w - S(14), h - S(12), C.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

vgui.Register("MRPCombatStage", STAGE, "Panel")

 
 
 

local CARD = {}

function CARD:Init()
	self:SetTall(S(96))
	self:SetCursor("hand")
	self.hoverT = 0
end

function CARD:Setup(sup, window)
	self.sup, self.window = sup, window
end

function CARD:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	MRP.Play("Select")
	self.window:Select(self.sup)
end

function CARD:OnCursorEntered()
	MRP.Play("Hover")
end

function CARD:Paint(w, h)
	local C = MRP.Color
	local sup = self.sup
	local selected = self.window.sel == sup
	local owned = M.OwnsSuper(nil, sup)
	local equipped = M.MySuper() == sup

	self.hoverT = MRP.Approach(self.hoverT, self:IsHovered() and 1 or 0, 10)

	local r = S(MRP.Radius.MD)
	MRP.Draw.RoundedBox(0, 0, w, h, r, (selected or self.hoverT > 0.5) and C.SurfaceHover or C.Surface)

	if selected then
		MRP.Draw.RoundedBox(0, 0, w, h, r, C.PrimaryEdge)
		MRP.Draw.RoundedBox(S(2), S(2), w - S(4), h - S(4), math.max(r - S(2), 0), C.SurfaceHover)
	end

	 
	local tc = tierColor(sup)
	MRP.Draw.RoundedBox(S(10), S(14), S(4), h - S(28), S(2), tc)

	local x = S(26)
	draw.SimpleText(sup.name, MRP.Font.Title, x, S(14), owned and C.Text or C.TextSoft)

	local tier = M.TierById[M.TierOf(sup)]
	draw.SimpleText(MRP.Upper(tier and tier.name or ""), MRP.Font.Micro, x, S(44), tc)

	local stats = ("%d %% d'élan, %s dégâts"):format(M.Num(sup.id .. "_cost"), M.SuperDamageText(sup))
	draw.SimpleText(stats, MRP.Font.Small, x, S(66), C.TextMuted)

	 
	local rx = w - S(16)

	if equipped then
		draw.SimpleText("Équipé", MRP.Font.SmallStrong, rx, S(18), C.Success, TEXT_ALIGN_RIGHT)
	elseif owned then
		draw.SimpleText(M.FreeSuper(sup) and "Offert" or "Possédé", MRP.Font.SmallStrong, rx, S(18), C.TextSoft, TEXT_ALIGN_RIGHT)
	else
		local money, gold = M.Price(sup, "money"), M.Price(sup, "gold")
		local ly, widest = S(14), 0

		if money then
			draw.SimpleText(MRP.Money(money), MRP.Font.SmallStrong, rx, ly, C.Text, TEXT_ALIGN_RIGHT)
			widest = MRP.TextWidth(MRP.Money(money), MRP.Font.SmallStrong)
			ly = ly + S(24)
		end

		if gold then
			draw.SimpleText(formatGold(gold), MRP.Font.SmallStrong, rx, ly, C.Accent, TEXT_ALIGN_RIGHT)
			widest = math.max(widest, MRP.TextWidth(formatGold(gold), MRP.Font.SmallStrong))
		end

		 
		local ic = S(18)
		MRP.Icon("lock", rx - widest - S(10) - ic, S(14) + (money and gold and S(12) or 0), ic, C.TextMuted)
	end

	 
	local bw = S(90)
	local bx, by = rx - bw, h - S(16)
	MRP.Draw.RoundedBox(bx, by, bw, S(4), S(2), C.Border)
	MRP.Draw.RoundedBox(bx, by, math.max(S(4), bw * M.Num(sup.id .. "_cost") / 100), S(4), S(2), C.TextSoft)
end

vgui.Register("MRPCombatSuperCard", CARD, "Panel")

 
 
 

 
local function techStats(tech)
	local id = tech.stat
	local lo, hi = M.DmgRange(id .. "_damage")
	local dmg = hi - lo < 0.5 and ("%d"):format(hi) or ("%d à %d"):format(lo, hi)

	if M.NumDef[id .. "_range"] then
		return dmg, ("portée %d"):format(M.Num(id .. "_range")), hi
	end

	return dmg, ("%d %% d'élan"):format(M.Num(id .. "_cost")), hi
end

M.TechStats = techStats

local TCARD = {}

function TCARD:Init()
	self:SetTall(S(96))
	self:SetCursor("hand")
	self.hoverT = 0
end

function TCARD:Setup(tech, window)
	self.tech, self.window = tech, window
end

function TCARD:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	MRP.Play("Select")
	self.window:Select(self.tech)
end

function TCARD:OnCursorEntered()
	MRP.Play("Hover")
end

function TCARD:Paint(w, h)
	local C = MRP.Color
	local tech = self.tech
	local selected = self.window.sel == tech
	local owned = M.HasTech(LocalPlayer(), tech)

	self.hoverT = MRP.Approach(self.hoverT, self:IsHovered() and 1 or 0, 10)

	local r = S(MRP.Radius.MD)
	MRP.Draw.RoundedBox(0, 0, w, h, r, (selected or self.hoverT > 0.5) and C.SurfaceHover or C.Surface)

	if selected then
		MRP.Draw.RoundedBox(0, 0, w, h, r, C.PrimaryEdge)
		MRP.Draw.RoundedBox(S(2), S(2), w - S(4), h - S(4), math.max(r - S(2), 0), C.SurfaceHover)
	end

	 
	MRP.Draw.RoundedBox(S(10), S(14), S(4), h - S(28), S(2), owned and C.TextSoft or C.Border)

	local x = S(26)
	draw.SimpleText(tech.name, MRP.Font.Title, x, S(14), owned and C.Text or C.TextSoft)
	draw.SimpleText(MRP.Upper(tech.key), MRP.Font.Micro, x, S(44), C.TextMuted)

	local dmg, second = techStats(tech)
	draw.SimpleText(("%s dégâts - %s"):format(dmg, second), MRP.Font.Small, x, S(66), C.TextMuted)

	local rx = w - S(16)

	if tech.free then
		draw.SimpleText("Offert", MRP.Font.SmallStrong, rx, S(18), C.TextSoft, TEXT_ALIGN_RIGHT)
	elseif owned then
		draw.SimpleText("Appris", MRP.Font.SmallStrong, rx, S(18), C.Success, TEXT_ALIGN_RIGHT)
	else
		local price = M.TechPrice(tech)
		local text = price and MRP.Money(price) or "Pas en vente"
		draw.SimpleText(text, MRP.Font.SmallStrong, rx, S(14), price and C.Text or C.TextMuted, TEXT_ALIGN_RIGHT)

		local ic = S(18)
		MRP.Icon("lock", rx - MRP.TextWidth(text, MRP.Font.SmallStrong) - S(10) - ic, S(14), ic, C.TextMuted)
	end
end

vgui.Register("MRPCombatTechCard", TCARD, "Panel")

 
 
 

local function statBar(parent, label)
	local p = parent:Add("Panel")
	p:Dock(TOP)
	p:SetTall(S(30))
	p:DockMargin(0, 0, 0, S(4))
	p.value, p.max, p.text, p.label = 0, 1, "", label

	function p:Paint(w, h)
		local C = MRP.Color
		draw.SimpleText(self.label, MRP.Font.Small, 0, h / 2, C.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self.text, MRP.Font.SmallStrong, w, h / 2, C.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		local bx, bw = S(118), w - S(118) - S(70)
		local bh = S(6)
		MRP.Draw.RoundedBox(bx, h / 2 - bh / 2, bw, bh, S(3), C.Border)
		MRP.Draw.RoundedBox(bx, h / 2 - bh / 2, math.max(bh, bw * math.Clamp(self.value / self.max, 0, 1)), bh, S(3), C.TextSoft)
	end

	return p
end

function M.OpenSupers()
	if IsValid(M.SupersFrame) then M.SupersFrame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Finishers et coups")
	f:SetSubtitle(("Le coup qui termine un combat. %s le déclenche quand la jauge d'élan suffit, face à l'adversaire.")
		:format((M.View and M.View.KeyName and M.View.KeyName("combat_suplex")) or "La touche des supers"))
	f:SetResponsiveSize(0.68, 0.74, 940, 620, 1360, 860)
	M.SupersFrame = f

	local body = f.Body

	 
	local tabs = body:Add("MRPTabs")
	tabs:Dock(TOP)
	tabs:SetTall(S(44))
	tabs:DockMargin(0, 0, 0, S(12))
	tabs:AddTab("finishers", "Finishers", "star")
	tabs:AddTab("coups", "Coups", "fist")

	 
	local left = body:Add("MRPScrollPanel")
	left:Dock(LEFT)
	left:SetWide(math.floor(f:GetWide() * 0.36))
	left:DockMargin(0, 0, S(16), 0)
	left:SetItemSpacing(S(8))

	local function fill(mode)
		left:Clear()
		f.mode = mode

		if mode == "coups" then
			for _, tech in ipairs(M.Techniques) do
				left:Add("MRPCombatTechCard"):Setup(tech, f)
			end
		else
			for _, sup in ipairs(M.Supers) do
				left:Add("MRPCombatSuperCard"):Setup(sup, f)
			end
		end
	end

	 
	local right = body:Add("Panel")
	right:Dock(FILL)

	local actions = right:Add("Panel")
	actions:Dock(BOTTOM)
	actions:SetTall(S(48))
	actions:DockMargin(0, S(14), 0, 0)

	local info = right:Add("Panel")
	info:Dock(BOTTOM)
	info:SetTall(S(150))
	info:DockMargin(0, S(14), 0, 0)

	local stage = right:Add("MRPCombatStage")
	stage:Dock(FILL)
	f.stage = stage

	 
	local head = stage:Add("Panel")
	head:Dock(TOP)
	head:DockMargin(S(18), S(16), S(18), 0)
	head:SetTall(S(110))
	head:SetMouseInputEnabled(false)

	function head:Paint(w, h)
		local sup = f.sel
		if not sup then return end

		local C = MRP.Color

		if f.mode == "coups" then
			draw.SimpleText(MRP.Upper(sup.key), MRP.Font.Label, 0, 0, C.TextMuted)
		else
			local tier = M.TierById[M.TierOf(sup)]
			draw.SimpleText(MRP.Upper(tier and tier.name or ""), MRP.Font.Label, 0, 0, tierColor(sup))
		end
		draw.SimpleText(sup.name, MRP.Font.H2, 0, S(22), C.Text)

		local lines = MRP.WrapText(sup.desc or "", MRP.Font.Body, w * 0.62)
		for i, line in ipairs(lines) do
			draw.SimpleText(line, MRP.Font.Body, 0, S(62) + (i - 1) * S(24), C.TextSoft)
		end
	end

	 
	local dmg = statBar(info, "Dégâts")
	local cost = statBar(info, "Prix en élan")
	local note = info:Add("MRPLabel")
	note:Dock(TOP)
	note:DockMargin(0, S(6), 0, 0)
	note:SetRole("Small")
	note:SetColor(MRP.Color.TextMuted)
	note:SetWrap(true)
	note:SetAutoHeight(true)

	local primary = actions:Add("MRPButton")
	primary:Dock(LEFT)
	primary:SetVariant("primary")

	local secondary = actions:Add("MRPButton")
	secondary:Dock(LEFT)
	secondary:DockMargin(S(10), 0, 0, 0)
	secondary:SetVariant("secondary")

	local function refreshTech(tech)
		stage:SetTech(tech)

		local dmgText, _, hi = techStats(tech)
		dmg.label, dmg.value, dmg.max, dmg.text = "Dégâts", hi, 40, dmgText

		if M.NumDef[tech.stat .. "_range"] then
			local r = M.Num(tech.stat .. "_range")
			cost.label, cost.value, cost.max, cost.text = "Portée", r, 60, ("%d u"):format(r)
		else
			local c = M.Num(tech.stat .. "_cost")
			cost.label, cost.value, cost.max, cost.text = "Prix en élan", c, 100, ("%d %%"):format(c)
		end

		local gain = M.NumDef[tech.stat .. "_gain"] and M.Num(tech.stat .. "_gain")
		note:SetText(("Touche : %s.%s%s"):format(tech.key,
			gain and (" Rapporte %d %% d'élan quand il touche."):format(gain) or "",
			tech.free and " Offert à tous." or " Un coup s'apprend par personnage."))

		local owned = M.HasTech(LocalPlayer(), tech)
		local price = M.TechPrice(tech)

		secondary:SetVisible(false)

		if tech.free or owned then
			primary:SetLabel(tech.free and "Offert" or "Appris")
			primary:SetIcon("check")
			primary:SetEnabled(false)
		elseif price then
			primary:SetLabel(("Apprendre - %s"):format(MRP.Money(price)))
			primary:SetIcon("money")
			primary:SetEnabled(true)
			primary.DoClick = function() buyTech(tech) end
		else
			primary:SetLabel("Pas en vente")
			primary:SetIcon(nil)
			primary:SetEnabled(false)
		end

		primary:SizeToLabel(S(36))
		actions:InvalidateLayout()
	end

	local function refresh()
		local sup = f.sel
		if not sup then return end

		if f.mode == "coups" then return refreshTech(sup) end

		stage:SetSuper(sup)
		dmg.label, cost.label = "Dégâts", "Prix en élan"

		local d = M.SuperDamage(sup)
		dmg.value, dmg.max, dmg.text = d, 40, M.SuperDamageText(sup)

		local c = M.Num(sup.id .. "_cost")
		cost.value, cost.max, cost.text = c, 100, ("%d %%"):format(c)

		local bits = {}
		if SPACE_TEXT[sup.space] then bits[#bits + 1] = SPACE_TEXT[sup.space] end
		bits[#bits + 1] = "la victime part au sol et se relève au bout de quelques secondes ; un finisher ne tue pas"
		note:SetText(table.concat(bits, " ; ") .. ".")

		local owned = M.OwnsSuper(nil, sup)
		local equipped = M.MySuper() == sup
		local money, gold = M.Price(sup, "money"), M.Price(sup, "gold")

		secondary:SetVisible(false)

		if owned then
			primary:SetLabel(equipped and "Équipé" or "Équiper")
			primary:SetIcon(equipped and "check" or nil)
			primary:SetEnabled(not equipped)
			primary.DoClick = function() equip(sup) refresh() end
		elseif money or gold then
			 
			 
			local goldFirst = money == nil
			primary:SetLabel(("Acheter - %s"):format(goldFirst and formatGold(gold) or MRP.Money(money)))
			primary:SetIcon(goldFirst and "gold" or "money")
			primary:SetEnabled(true)
			primary.DoClick = function() buy(sup, goldFirst) end

			if money and gold then
				secondary:SetVisible(true)
				secondary:SetLabel(("Acheter - %s"):format(formatGold(gold)))
				secondary:SetIcon("gold")
				secondary:SizeToLabel(S(36))
				secondary.DoClick = function() buy(sup, true) end
			end
		else
			primary:SetLabel("Pas en vente")
			primary:SetIcon(nil)
			primary:SetEnabled(false)
		end

		primary:SizeToLabel(S(36))
		actions:InvalidateLayout()
	end

	function f:Select(sup)
		self.sel = sup
		refresh()
	end

	hook.Add("MRP_Combat.OwnedChanged", f, function() refresh() end)

	 
	 
	local lastBits = -1
	local watch = body:Add("Panel")
	watch:SetSize(0, 0)
	watch:SetMouseInputEnabled(false)

	function watch:Think()
		local me = LocalPlayer()
		local bits = IsValid(me) and me:GetNW2Int("mrp_combat.tech", 0) or 0

		if bits ~= lastBits then
			if lastBits >= 0 and f.mode == "coups" then refresh() end
			lastBits = bits
		end
	end

	function tabs:OnTabChanged(id)
		fill(id)
		f:Select(id == "coups" and M.Techniques[1] or M.MySuper())
	end

	fill("finishers")

	f:Open()
	f:Select(M.MySuper())
end

concommand.Add("mrp_combat_finishers", function() M.OpenSupers() end, nil, "Combat : la fenêtre des finishers")

