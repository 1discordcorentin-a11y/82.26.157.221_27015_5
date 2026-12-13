-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/cl_place.lua







































MRP_GunShop = MRP_GunShop or {}

local REACH = 300           
local MARGIN = 1            
local DRAW_RANGE = 1400     
local PICK_RANGE = 140      
local YAW_STEP = 15

local HANDLE = "mrp_gunshop_handle"
local OP_START, OP_SAVE, OP_STOP, OP_NUMBER = 1, 2, 3, 4

local handleIds

 
 
local mode = nil
local placerSeen = {}    

 
 
for _, event in ipairs({ "PostDrawTranslucentRenderables", "HUDPaint",
	"PlayerBindPress", "Think", "OnPauseMenuShow" }) do
	hook.Remove(event, "mrp_gunshop.Placer")
end

 
 
 

 
local function catalogList()
	local out = {}

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		out[#out + 1] = weapon
	end

	return out
end

 
local function displayList()
	local raw = MRP.Sync.Get(MRP_GunShop.DisplayKey or "mrp_gunshop.displays")

	return istable(raw) and raw or {}
end

 
 
 

 
local function clearModels()
	if not mode then return end

	for _, entry in pairs(mode.models) do
		if entry.display then entry.display:Remove() end
	end

	mode.models = {}

	if mode.ghost then
		mode.ghost:Remove()
		mode.ghost = nil
	end

	mode.ghostClass = nil
end

 
 
 
 
 
 
local function syncModels(origin)
	local wanted = {}

	for _, display in ipairs(displayList()) do
		if origin:DistToSqr(display.pos) <= DRAW_RANGE * DRAW_RANGE then
			wanted[display.id] = display
		end
	end

	for id, entry in pairs(mode.models) do
		local display = wanted[id]

		 
		 
		if not display or display.weapon ~= entry.weapon then
			if entry.display then entry.display:Remove() end

			mode.models[id] = nil
		end
	end

	for id, display in pairs(wanted) do
		if not mode.models[id] then
			local weapon = MRP_GunShop.WeaponByID(display.weapon)
			local built = weapon and MRP_GunShop.MakeDisplay(weapon) or nil

			if built then built:SetTransform(display.pos, display.ang) end

			mode.models[id] = {
				weapon = display.weapon,
				display = built,
				pos = display.pos,
				orphan = weapon == nil,
			}
		end
	end
end

 
local function ghostFor(weapon)
	if not weapon then return nil end

	 
	 
	local key = MRP_GunShop.ModelKey(weapon)

	if mode.ghost and mode.ghostClass == key then return mode.ghost end

	if mode.ghost then mode.ghost:Remove() end

	mode.ghost = MRP_GunShop.MakeDisplay(weapon)
	mode.ghostClass = key

	return mode.ghost
end

 
 
 

 
local function aimSurface()
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end

	local trace = util.TraceLine({
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * REACH,
		filter = ply,
	})

	if not trace.Hit then return nil end

	return trace.HitPos, trace.HitNormal
end

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.RestPos(display, ang, hit, normal)
	






	local mins, maxs, tight

	 
	 
	if display and display.tightMin and display.TightBounds then
		mins, maxs = display:TightBounds()
		tight = true
	elseif display and display.Bounds then
		mins, maxs = display:Bounds()
	end

	if not mins or not maxs then return hit + normal * MARGIN end

	local half = (maxs - mins) / 2
	local center = (mins + maxs) / 2

	 
	 
	 
	local support = math.abs(normal:Dot(ang:Forward())) * half.x
		+ math.abs(normal:Dot(ang:Right())) * half.y
		+ math.abs(normal:Dot(ang:Up())) * half.z

	local offset = LocalToWorld(center, angle_zero, vector_origin, ang):Dot(normal)

	









	local clearance = 0.6

	if tight then return hit + normal * ((support - offset) + MARGIN) end

	if MRP.Settings then
		local value = tonumber(MRP.Settings.Get("mrp_gunshop", "display_clearance"))

		if value and value == value then clearance = math.Clamp(value, 0.1, 1.5) end
	end

	return hit + normal * ((support - offset) * clearance + MARGIN)
end

























 
 
local WALL_Z = 0.5

 
function MRP_GunShop.PoseAngle(hit, normal, from)
	from = from or (IsValid(LocalPlayer()) and LocalPlayer():GetPos()) or nil

	if not isvector(from) or not isvector(normal) or not isvector(hit) then
		return Angle(0, 0, 0)
	end

	if math.abs(normal.z) < WALL_Z and not (mode and mode.flat) then
		local out = Vector(normal.x, normal.y, 0)

		out:Normalize()

		 
		 
		 
		local ang = Angle(0, out:Angle().y + 90, 0)

		 
		ang:RotateAroundAxis(out, mode and mode.yaw or 0)

		return ang
	end

	 
	local base = Angle(0, (from - hit):Angle().y + 90, 0):Forward()

	 
	 
	local forward = base - normal * base:Dot(normal)

	








	if forward:LengthSqr() < 0.0001 then forward = normal:Angle():Right() end

	forward:Normalize()

	local ang = forward:AngleEx(normal)

	ang:RotateAroundAxis(normal, mode and mode.yaw or 0)

	







	if mode and mode.flat and math.abs(normal.z) >= WALL_Z then
		local axis = ang:Forward()

		ang:RotateAroundAxis(axis, 90)

		if ang:Right():Dot(normal) < 0 then ang:RotateAroundAxis(axis, 180) end
	end

	return ang
end



 
local function pickDisplay()
	local spot = aimSurface() or (IsValid(LocalPlayer()) and LocalPlayer():GetPos())
	if not spot then return nil end

	local best, bestDist

	for _, display in ipairs(displayList()) do
		local dist = spot:DistToSqr(display.pos)

		if dist <= PICK_RANGE * PICK_RANGE and (not bestDist or dist < bestDist) then
			best, bestDist = display, dist
		end
	end

	return best
end

 
 
 







do
	local ENT = {}

	ENT.Type = "anim"
	ENT.Base = "base_anim"
	ENT.RenderGroup = RENDERGROUP_OPAQUE

	function ENT:DisplayData()
		local id = self:GetNWInt("mrp_display", 0)

		for _, display in ipairs(displayList()) do
			if display.id == id then return display end
		end
	end

	function ENT:Draw()
		local data = self:DisplayData()
		local weapon = data and MRP_GunShop.WeaponByID(data.weapon)
		local class = weapon and MRP_GunShop.ModelKey(weapon)

		if self.mrpClass ~= class then
			if self.mrpDisplay then self.mrpDisplay:Remove() end

			self.mrpDisplay = weapon and MRP_GunShop.MakeDisplay(weapon) or nil
			self.mrpClass = class
		end

		local mins, maxs = self:GetNWVector("mrp_box_min"), self:GetNWVector("mrp_box_max")

		self:SetRenderBounds(mins, maxs)

		if self.mrpDisplay then
			self.mrpDisplay:SetTransform(self:GetPos(), self:GetAngles())
			self.mrpDisplay:Draw()
		end

		render.DrawWireframeBox(self:GetPos(), self:GetAngles(), mins, maxs,
			MRP.Color.Primary, true)
	end

	function ENT:OnRemove()
		if self.mrpDisplay then self.mrpDisplay:Remove() end
	end

	scripted_ents.Register(ENT, HANDLE)
end

 
handleIds = function()
	local out = {}

	for _, ent in ipairs(ents.FindByClass(HANDLE)) do
		out[ent:GetNWInt("mrp_display", 0)] = ent
	end

	return out
end

 
local function startAdjust()
	local list = displayList()

	net.Start("mrp_gunshop.Adjust")
		net.WriteUInt(OP_START, 3)
		net.WriteUInt(math.min(#list, 127), 7)

		for i = 1, math.min(#list, 127) do
			local display = list[i]
			local entry = mode.models[display.id]
			local built, temp = entry and entry.display, false

			if not built then
				local weapon = MRP_GunShop.WeaponByID(display.weapon)

				built = weapon and MRP_GunShop.MakeDisplay(weapon) or nil
				temp = true
			end

			local mins, maxs

			if built then mins, maxs = (built.TightBounds or built.Bounds)(built) end
			if temp and built then built:Remove() end

			net.WriteUInt(display.id, 16)
			net.WriteVector(mins or Vector(-12, -2, -4))
			net.WriteVector(maxs or Vector(12, 2, 4))
		end
	net.SendToServer()

	mode.adjust = true

	local physgun = LocalPlayer():GetWeapon("weapon_physgun")

	if IsValid(physgun) then
		input.SelectWeapon(physgun)
	else
		MRP.Notify("Prenez le Physic Gun pour déplacer les vitrines.", "warning")
	end
end

local function sendOp(op)
	net.Start("mrp_gunshop.Adjust")
		net.WriteUInt(op, 3)
	net.SendToServer()
end

 
local function renumberAimed()
	local ent = LocalPlayer():GetEyeTrace().Entity
	local id = IsValid(ent) and ent:GetClass() == HANDLE and ent:GetNWInt("mrp_display", 0)

	if not id or id <= 0 then
		local display = pickDisplay()

		id = display and display.id
	end

	if not id then return MRP.Notify("Aucune vitrine à portée.", "warning") end

	local label

	for _, display in ipairs(displayList()) do
		if display.id == id then
			local weapon = MRP_GunShop.WeaponByID(display.weapon)

			label = weapon and MRP_GunShop.DisplayName(weapon)
		end
	end

	MRP.Prompt("Numéro de la vitrine",
		"Le numéro fixe l'ordre dans la boutique. S'il est déjà pris, les deux vitrines échangent.",
		function(value)
			net.Start("mrp_gunshop.Adjust")
				net.WriteUInt(OP_NUMBER, 3)
				net.WriteUInt(id, 16)
				net.WriteUInt(math.Clamp(math.floor(tonumber(value) or id), 1, 999), 16)
			net.SendToServer()
		end, {
			subtitle = ("Vitrine n° %d%s"):format(id, label and (" - " .. label) or ""),
			numeric = true, default = id, min = 1, max = 999,
		})
end

 
 
 

 
function MRP_GunShop.PlacerActive()
	return mode ~= nil
end

function MRP_GunShop.ClosePlacer()
	if not mode then return end

	if mode.adjust then sendOp(OP_STOP) end

	clearModels()

	mode = nil

	hook.Remove("PostDrawTranslucentRenderables", "mrp_gunshop.Placer")
	hook.Remove("HUDPaint", "mrp_gunshop.Placer")
	hook.Remove("PlayerBindPress", "mrp_gunshop.Placer")
	hook.Remove("Think", "mrp_gunshop.Placer")
	hook.Remove("OnPauseMenuShow", "mrp_gunshop.Placer")

	MRP.Notify("Mode pose refermé.", "info")
end

function MRP_GunShop.OpenPlacer()
	if mode then return MRP_GunShop.ClosePlacer() end

	local list = catalogList()

	if #list == 0 then
		return MRP.Notify("Le catalogue est vide : remplissez-le d'abord.", "warning")
	end

	mode = {
		index = 1,
		yaw = 0,

		 
		adjust = false,

		 
		 
		flat = false,

		models = {},
		ghost = nil,
		ghostClass = nil,
	}

	 
	hook.Add("PostDrawTranslucentRenderables", "mrp_gunshop.Placer", function(_, sky)
		if sky or not mode then return end

		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		syncModels(ply:GetPos())

		 
		 
		local held = mode.adjust and handleIds() or {}

		for id, entry in pairs(mode.models) do
			if entry.display and not held[id] then entry.display:Draw() end
		end

		if mode.adjust then return end

		local weapon = catalogList()[mode.index]
		local hit, normal = aimSurface()
		local ghost = weapon and hit and ghostFor(weapon) or nil

		if ghost then
			local ang = MRP_GunShop.PoseAngle(hit, normal)

			ghost:SetTransform(MRP_GunShop.RestPos(ghost, ang, hit, normal), ang)

			 
			 
			 
			render.SetColorModulation(0.45, 0.75, 1)
			render.SetBlend(0.7)

			ghost:Draw()

			render.SetColorModulation(1, 1, 1)
			render.SetBlend(1)
		end
	end)

	 
	local function paintPlacer()
		if not mode or not MRP.Draw then return end
		if MRP.Overlay and MRP.Overlay.Active() then return end

		local weapons = catalogList()
		local weapon = weapons[mode.index]

		





		local key = MRP.Keys.Bind
		local help = mode.adjust and {
			"Physic Gun : déplacer      " .. key("+use") .. " : tourner",
			key("+reload") .. " : sauvegarder les positions",
			key("+menu_context") .. " : changer le numéro de la vitrine visée",
			key("impulse 100") .. " : terminer le réglage      Échap : sortir",
		} or {
			"Clic gauche : poser      Clic droit : retirer",
			"Molette : changer d'arme      Maj + molette : pivoter",
			key("+reload") .. " : face à vous      Échap : sortir",
			mode.flat and key("+use") .. " : à plat (debout sinon)"
				or key("+use") .. " : debout (à plat sinon)",
			key("+menu_context") .. " : numéro de la vitrine      " .. key("impulse 100") .. " : régler au Physic Gun",
		}

		local pad = MRP.SH(MRP.Space.SM)
		local w = MRP.SH(380)
		local h = pad * 2 + MRP.LineHeight("HudMicro") + MRP.LineHeight("HudTitle")
			+ MRP.LineHeight("HudText") * (#help + 1) + MRP.SH(MRP.Space.XS)
		local x, y = MRP.SH(30), (ScrH() - h) / 2
		local radius = MRP.SH(MRP.Radius.LG)

		 
		 
		 
		local St = MRP.Sticker
		local text = MRP.Draw.Text

		if St and St.Icon then
			text = St.Text

			if placerSeen.index ~= mode.index or placerSeen.adjust ~= mode.adjust then
				placerSeen.index, placerSeen.adjust = mode.index, mode.adjust
				St.Mark("mrp_gunshop.placer")
			end

			local d = MRP.SH(34)
			local icx, icy = x + d / 2, y + pad + d / 2
			local age = St.Since("mrp_gunshop.placer")
			local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
			local pushed = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

			St.Icon(mode.adjust and "tool" or "weapon", icx, icy, d, MRP.Color.Primary)

			St.Pop(pushed)

			x = x + d + MRP.SH(10)
			w = w - d - MRP.SH(10)
		else
			MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
			MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.OverlayBg)
			MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(1), MRP.Color.OverlayBorder)
		end

		text(mode.adjust and "Réglage au Physic Gun" or "Pose de vitrines", MRP.Font.HudMicro, x + pad, y + pad,
			MRP.Color.OverlaySoft)

		local line = y + pad + MRP.LineHeight("HudMicro")

		text(MRP.Truncate(weapon and MRP_GunShop.DisplayName(weapon)
			or "Aucune arme", MRP.Font.HudTitle, w - pad * 2), MRP.Font.HudTitle,
			x + pad, line, MRP.Color.OverlayText)

		line = line + MRP.LineHeight("HudTitle")

		text(("%d / %d   %d vitrine(s) ici"):format(mode.index,
			#weapons, #displayList()),
			MRP.Font.HudText, x + pad, line, St and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted)

		line = line + MRP.LineHeight("HudText") + MRP.SH(MRP.Space.XS)

		for _, helpLine in ipairs(help) do
			text(helpLine, MRP.Font.HudText, x + pad, line, MRP.Color.OverlaySoft)

			line = line + MRP.LineHeight("HudText")
		end

		 
		 
		 
		 
		local held = mode.adjust and handleIds() or {}

		for id, entry in pairs(mode.models) do
			local at = IsValid(held[id]) and held[id]:GetPos() or entry.pos
			local screen = (at + Vector(0, 0, 12)):ToScreen()

			if screen.visible then
				local weaponAt = MRP_GunShop.WeaponByID(entry.weapon)
				local label = weaponAt and MRP_GunShop.DisplayName(weaponAt)
					or "arme retirée du catalogue"

				text(("%d  %s"):format(id, label), MRP.Font.HudStrong,
					screen.x, screen.y,
					entry.orphan and MRP.Color.Danger or MRP.Color.OverlayText,
					TEXT_ALIGN_CENTER)
			end
		end
	end

	hook.Add("HUDPaint", "mrp_gunshop.Placer", function()
		 
		if MRP.Sticker and MRP.Draw and MRP.Draw.Screen then
			MRP.Draw.Screen(paintPlacer)
		else
			paintPlacer()
		end
	end)

	 
	hook.Add("PlayerBindPress", "mrp_gunshop.Placer", function(_, bind, pressed)
		if not mode or not pressed then return end

		local weapons = catalogList()

		 
		if string.find(bind, "impulse 100", 1, true) then
			if mode.adjust then
				mode.adjust = false
				sendOp(OP_STOP)
			else
				startAdjust()
			end

			MRP.Play("Select")

			return true
		end

		if bind == "+menu_context" then
			renumberAimed()

			return true
		end

		 
		if mode.adjust then
			 
			 
			if string.find(string.lower(bind), "+reload", 1, true) then
				sendOp(OP_SAVE)

				MRP.Notify("Sauvegarde des positions envoyée…", "info", 2)

				return true
			end

			return
		end

		if bind == "+attack" then
			local weapon = weapons[mode.index]
			local hit, normal = aimSurface()

			if not weapon then
				MRP.Notify("Aucune arme choisie.", "warning")
			elseif not hit then
				MRP.Notify("Visez une surface.", "warning")
			elseif (weapon.id or 0) <= 0 then
				 
				 
				MRP.Notify("Enregistrez le catalogue avant de poser cette arme.",
					"warning")
			else
				local ang = MRP_GunShop.PoseAngle(hit, normal)

				net.Start("mrp_gunshop.Display")
					net.WriteBool(false)
					net.WriteUInt(weapon.id, 16)
					net.WriteVector(MRP_GunShop.RestPos(mode.ghost, ang, hit, normal))
					net.WriteAngle(ang)
				net.SendToServer()
			end

			return true
		end

		if bind == "+attack2" then
			local display = pickDisplay()

			if not display then
				MRP.Notify("Aucune vitrine à portée.", "warning")
			else
				net.Start("mrp_gunshop.Display")
					net.WriteBool(true)
					net.WriteUInt(display.id, 16)
				net.SendToServer()
			end

			return true
		end

		if bind == "invnext" or bind == "invprev" then
			local step = bind == "invnext" and 1 or -1

			if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT) then
				mode.yaw = math.NormalizeAngle(mode.yaw + step * YAW_STEP)
			elseif #weapons > 0 then
				mode.index = ((mode.index - 1 + step) % #weapons) + 1
			end

			return true
		end

		if bind == "+reload" then
			mode.yaw = 0

			return true
		end

		if bind == "+use" then
			mode.flat = not mode.flat

			MRP.Play("Select")

			return true
		end
	end)

	 
	






	hook.Add("OnPauseMenuShow", "mrp_gunshop.Placer", function()
		if not mode then return end

		MRP_GunShop.ClosePlacer()

		return false
	end)

	 
	hook.Add("Think", "mrp_gunshop.Placer", function()
		if not mode then return end

		if gui.IsGameUIVisible() then
			gui.HideGameUI()

			return MRP_GunShop.ClosePlacer()
		end

		if not IsValid(LocalPlayer()) or not LocalPlayer():Alive() then
			return MRP_GunShop.ClosePlacer()
		end
	end)

	MRP.Notify("Mode pose : clic gauche pour poser, Échap pour sortir.", "info", 8)
end

 
 
MRP.Sync.OnChange(MRP_GunShop.DisplayKey or "mrp_gunshop.displays", "mrp_gunshop.placer",
	function()
		if mode then clearModels() end
	end)

concommand.Add("mrp_gunshop_place", function()
	MRP_GunShop.OpenPlacer()
end, nil, "Entre ou sort du mode pose des vitrines")

