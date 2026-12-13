-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/cl_preview.lua





























local T = MRP_Tat

local PREVIEW = {}

local REST_YAW = 25
local REST_PITCH = 3
local REST_DIST = 150
local CLICK_SLOP = 5    
local liveSerial = 0

function PREVIEW:Init()
	self:SetFOV(30)
	self:SetAnimated(true)
	self:SetCursor("hand")

	self.m_yaw = REST_YAW
	self.m_wantYaw = REST_YAW
	self.m_pitch = REST_PITCH
	self.m_zoom = 1
	self.m_look = Vector(0, 0, 40)
	self.m_dist = REST_DIST
	self.m_wantDist = REST_DIST
	self.m_pan = Vector(0, 0, 0)
	self.m_list = {}

	liveSerial = liveSerial + 1
	self.m_live = "prev" .. liveSerial
end

local function prepare(self, model)
	self:SetModel(model)

	local ent = self.Entity
	if not IsValid(ent) then return nil end

	local seq = ent:LookupSequence("idle_all_01")
	if seq and seq >= 0 then ent:ResetSequence(seq) end

	self.m_key = nil

	return ent
end

function PREVIEW:CopyPlayer(ply)
	if not IsValid(ply) then return end

	self.m_ply = ply

	local ent = prepare(self, ply:GetModel())
	if not ent then return end

	ent:SetSkin(ply:GetSkin())

	for g = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(g, ply:GetBodygroup(g)) end

	 
	 
	ent.mrpTatSkin = {}

	for i = 0, 31 do
		local sub = ply:GetSubMaterial(i)

		 
		if sub ~= "" and sub:sub(1, 8) ~= "!mrptat_" then
			ent:SetSubMaterial(i, sub)
			ent.mrpTatSkin[i] = sub
		end
	end

	local col = ply:GetPlayerColor()
	ent.GetPlayerColor = function() return col end

	if self.m_naked then self:SetNaked(true) end
end

 
 
 
function PREVIEW:SetNaked(on)
	self.m_naked = on and true or false

	local ent = self.Entity
	if not IsValid(ent) then return false end

	if not on then
		self:CopyPlayer(self.m_ply or LocalPlayer())
		return true
	end

	 
	 
	local face = MRP_Char and MRP_Char.FaceOfEntity and MRP_Char.FaceOfEntity(ent)
	if not face or not MRP_Char.Apply then return false end

	 
	 
	local ok, r = MRP_Char.Apply(ent, face, { haut = 0, dessous = 0, bas = 0 })
	if ok and r then ent.mrpTatSkin = table.Copy(r.sub) end

	self.m_key = nil

	return ok == true
end

function PREVIEW:IsNaked() return self.m_naked == true end

 
function PREVIEW:SetTattoos(list)
	self.m_list = list or {}
	self.m_key = nil
end

 
 
 
 
function PREVIEW:FocusPoint(pos, dist)
	local ent = self.Entity
	if not IsValid(ent) or not pos then return end

	self.m_target = WorldToLocal(pos, Angle(), ent:GetPos(), ent:GetAngles())
	self.m_pan = Vector(0, 0, 0)
	self.m_zoom = 1
	self.m_wantDist = dist or 45
end

 
function PREVIEW:FocusItem(it)
	local ent = self.Entity
	if not it or not IsValid(ent) then return end

	local bind = T.Bind(ent, T.BodyMask(ent))
	local z = bind and T.ItemZone(bind, it)
	local b = z and ent:LookupBone("ValveBiped.Bip01_" .. z.bone)
	local p = b and ent:GetBonePosition(b)

	if p then self:FocusPoint(p, math.Clamp(z.size * 9, 34, 90)) end
end

 
function PREVIEW:Overview()
	self.m_target = nil
	self.m_pan = Vector(0, 0, 0)
	self.m_zoom = 1
	self.m_wantDist = REST_DIST
	self.m_wantYaw = REST_YAW
	self.m_pitch = REST_PITCH
end

 
function PREVIEW:PickAt(x, y)
	local ent = self.Entity
	if not IsValid(ent) then return nil end

	local w, h = self:GetSize()
	local cam = self:GetCamPos()
	local dir = util.AimVector((self:GetLookAt() - cam):Angle(), self:GetFOV(), x, y, w, h)

	ent:InvalidateBoneCache()
	ent:SetupBones()

	return T.Pick(ent, cam, dir)
end

function PREVIEW:OnMousePressed(code)
	local x, y = gui.MouseX(), gui.MouseY()

	if code == MOUSE_LEFT and input.IsShiftDown() and self.OnTattooDrag then
		self.m_drag = { mode = "tattoo", x = x, y = y }
		self:SetCursor("sizeall")
	elseif code == MOUSE_LEFT then
		self.m_drag = { mode = "orbit", x = x, y = y, sx = x, sy = y }
	elseif code == MOUSE_RIGHT then
		self.m_drag = { mode = "pan", x = x, y = y }
		self:SetCursor("sizeall")
	else
		return
	end

	self:MouseCapture(true)
end

function PREVIEW:OnMouseReleased(code)
	local d = self.m_drag

	self.m_drag = nil
	self:MouseCapture(false)
	self:SetCursor("hand")

	 
	if code == MOUSE_LEFT and d and d.mode == "orbit" and self.OnPick
		and math.abs(gui.MouseX() - d.sx) + math.abs(gui.MouseY() - d.sy) <= CLICK_SLOP then
		local x, y = self:CursorPos()
		local hit = self:PickAt(x, y)

		if hit then self:OnPick(hit) end
	end
end

function PREVIEW:OnMouseWheeled(delta)
	if input.IsShiftDown() and self.OnTattooScale then
		self:OnTattooScale(delta)
		return true
	end

	if input.IsControlDown() and self.OnTattooRotate then
		self:OnTattooRotate(delta)
		return true
	end

	self.m_zoom = math.Clamp(self.m_zoom - delta * 0.1, 0.25, 2.4)
	return true
end

 
function PREVIEW:Drag()
	local d = self.m_drag
	if not d then return end

	local mx, my = gui.MouseX(), gui.MouseY()
	local dx, dy = mx - d.x, my - d.y
	if dx == 0 and dy == 0 then return end

	d.x, d.y = mx, my

	local unitsPerPixel = self.m_dist * math.tan(math.rad(self:GetFOV() / 2)) * 2 / math.max(1, self:GetTall())

	if d.mode == "orbit" then
		self.m_yaw = self.m_yaw + dx / math.max(1, self:GetWide()) * 300
		self.m_wantYaw = self.m_yaw
		self.m_pitch = math.Clamp(self.m_pitch + dy / math.max(1, self:GetTall()) * 120, -60, 70)
	elseif d.mode == "pan" then
		local ang = (self.m_look - self:GetCamPos()):Angle()
		self.m_pan = self.m_pan - ang:Right() * dx * unitsPerPixel + ang:Up() * dy * unitsPerPixel
	elseif d.mode == "tattoo" and self.OnTattooDrag then
		self:OnTattooDrag(dx * unitsPerPixel, -dy * unitsPerPixel)
	end
end

local function listKey(list)
	local parts = {}

	for _, t in ipairs(list) do
		parts[#parts + 1] = ("%s:%s:%d:%d:%d:%d:%d:%d:%d:%d"):format(t.region, t.design, t.t, t.around, t.size,
			t.rot, t.flip or 0, t.sw or 100, t.sh or 100, t.op or 100)
	end

	return table.concat(parts, ";")
end

function PREVIEW:LayoutEntity(ent)
	self:Drag()

	if not self.m_drag or self.m_drag.mode ~= "orbit" then
		self.m_yaw = Lerp(math.min(1, FrameTime() * 6), self.m_yaw,
			self.m_yaw + math.AngleDifference(self.m_wantYaw, self.m_yaw))
	end

	ent:SetAngles(Angle(0, self.m_yaw, 0))
	self:RunAnimation()

	 
	local key = listKey(self.m_list)

	if key ~= self.m_key then
		local subs = T.Compose(ent, self.m_list, self.m_live)

		if subs then
			T.ApplySubs(ent, subs)
			self.m_key = key
		end
	end

	 
	 
	local target = Vector(0, 0, 40)

	if self.m_target then
		target = LocalToWorld(self.m_target, Angle(), ent:GetPos(), ent:GetAngles()) - ent:GetPos()
	end

	target = target + self.m_pan

	local k = math.min(1, FrameTime() * 6)

	self.m_look = LerpVector(k, self.m_look, target)
	self.m_dist = Lerp(k, self.m_dist, self.m_wantDist * self.m_zoom)

	local p = math.rad(self.m_pitch)

	self:SetLookAt(self.m_look)
	self:SetCamPos(self.m_look + Vector(math.cos(p), 0, math.sin(p)) * self.m_dist)
end

 
 
function PREVIEW:PreDrawModel(ent) T.SwapBegin(ent) end
function PREVIEW:PostDrawModel() T.SwapEnd() end

function PREVIEW:OnRemove()
	if IsValid(self.Entity) then self.Entity:Remove() end
end

vgui.Register("MRPTatPreview", PREVIEW, "DModelPanel")

 
 
 

 
 
 
 
function T.BuildStage(parent, opts)
	opts = opts or {}

	local stage = parent:Add("MRPPanel")
	stage:Dock(FILL)
	stage:SetVariant("sunken")
	stage:SetRadius(MRP.Radius.XL)

	 
	 
	local preview = hook.Run("MRP_Tat.Cabine", stage, parent)

	if not IsValid(preview) then
		preview = vgui.Create("MRPTatPreview", stage)
		preview:Dock(FILL)
	end

	preview:CopyPlayer(LocalPlayer())

	local bar = vgui.Create("MRPRow", stage)
	bar:SetGap(MRP.Space.XS)
	stage.Bar = bar

	 
	if opts.tools then opts.tools(bar) end

	local naked = bar:Add("MRPButton")
	naked:SetVariant("secondary")
	naked:SetIcon("user")
	naked:SetLabel("Sans vêtements")
	naked:SizeToLabel()
	naked.DoClick = function()
		local on = not preview:IsNaked()

		if on and not preview:SetNaked(true) then
			MRP.Notify("Ce personnage n'a pas de corps sans vêtements.", "warning")
			return
		elseif not on then
			preview:SetNaked(false)
		end

		naked:SetLabel(on and "Avec vêtements" or "Sans vêtements")
		naked:SizeToLabel()
		if opts.onNaked then opts.onNaked(on) end
	end

	local function iconButton(icon, tip, fn)
		local b = bar:Add("MRPIconButton")
		b:SetIcon(icon)
		b:SetSize(MRP.S(38), MRP.S(38))
		if b.MRPTooltip then b:MRPTooltip(tip) end
		b.DoClick = fn
	end

	iconButton("eye", "Vue d'ensemble", function() preview:Overview() end)
	iconButton("refresh", "Revenir sur le tatouage choisi", function()
		if opts.refocus then opts.refocus() end
	end)

	local hint = vgui.Create("MRPLabel", stage)
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetText(opts.hint or "Clic gauche glissé : tourner, clic droit glissé : déplacer la vue, molette : zoomer")

	stage.PerformLayout = function(_, w)
		bar:SetTall(MRP.S(38))
		local bw = 0
		for _, child in ipairs(bar:GetChildren()) do
			if child:IsVisible() then bw = bw + child:GetWide() + MRP.S(MRP.Space.XS) end
		end
		bar:SetWide(math.max(bw - MRP.S(MRP.Space.XS), 0))
		bar:SetPos(w - bar:GetWide() - MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))

		hint:SetWide(w - MRP.S(MRP.Space.MD) * 2)
	end

	stage.Think = function(self)
		hint:SetPos(MRP.S(MRP.Space.MD), self:GetTall() - hint:GetTall() - MRP.S(MRP.Space.SM))
	end

	stage.SetHint = function(_, text) hint:SetText(text) end

	return stage, preview
end

 
 
 

local SWATCH = {}

function SWATCH:Init()
	self:SetText("")
end

function SWATCH:SetDesign(d) self.design = d end





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

function SWATCH:Paint(w, h)
	local d = self.design
	if not d then return end

	local r = MRP.S(MRP.Radius.LG)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local sel = MRP.Motion(self, "sel", self.selected and 1 or 0, MRP.Speed.Fast)

	 
	local card = vif("CardBegin", self, w, h, { selected = self.selected })
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, math.max(hover, sel)))

		if sel > 0.01 then
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Alpha(MRP.Color.Text, 255 * sel))
		end
	end

	 
	local pad = MRP.S(MRP.Space.SM)
	local side = math.min(w - pad * 2, h - MRP.S(52) - pad)
	local x, y = (w - side) / 2, pad

	MRP.Draw.RoundedBox(x, y, side, side, MRP.S(MRP.Radius.MD), MRP.Brand.Peach)

	local tex = T.DesignTexture(d.id)

	if tex then
		self.mat = self.mat or CreateMaterial("mrp_tat_swatch_" .. d.id, "UnlitGeneric",
			{ ["$basetexture"] = tex:GetName(), ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 })
		surface.SetMaterial(self.mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x + side * 0.08, y + side * 0.08, side * 0.84, side * 0.84)
	end

	draw.SimpleText(MRP.Truncate(d.name, MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong,
		pad, h - MRP.S(46), MRP.Color.Text)

	local price = T.Price(d)

	 
	if T.HasUnlock and not T.HasUnlock(d) then
		local is = MRP.S(22)
		MRP.Draw.RoundedBox(x + side - is - MRP.S(10), y + MRP.S(6), is + MRP.S(4), is + MRP.S(4), MRP.S(MRP.Radius.SM),
			MRP.Color.Surface)
		MRP.Icon("lock", x + side - is - MRP.S(8), y + MRP.S(8), is, MRP.Color.Text)

		local g = T.GoldPrice(d)
		local label = g and ("À débloquer pour " .. (MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(g) or "Gold"))
			or "Pas en vente"

		draw.SimpleText(MRP.Truncate(label, MRP.Font.Small, w - pad * 2), MRP.Font.Small, pad, h - MRP.S(22),
			MRP.Color.Accent)
		vif("CardEnd", self, card)
		return
	end

	draw.SimpleText(price and (price == 0 and "Gratuit" or MRP.Money(price)) or "Pas proposé", MRP.Font.Small,
		pad, h - MRP.S(22), price and MRP.Color.TextSoft or MRP.Color.TextMuted)
	vif("CardEnd", self, card)
end

vgui.Register("MRPTatSwatch", SWATCH, "DButton")

