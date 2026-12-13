-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/cl_scene.lua





























MRP_GunShop = MRP_GunShop or {}

local CFG = MRP_GunShop.Config

 
local WINDOW = 3





















local REF = 56           

local RISE_REF  = 6      
local FLOAT_REF = 1.1    
local FLAT_ELEV = 55     
local BASE_ELEV = 9      

local FILL = 0.78        
local FILL_MIN = 0.4     
local FOCUS_FILL = 0.6   
local FOCUS_HALF = 0.14  

local CAM_FOV = 52

local ADAPT_DEFAULT = 0.75

 
 
 
local function tuning()
	local get = MRP.Settings and MRP.Settings.Get

	if not get then return 1, ADAPT_DEFAULT end

	local zoom = tonumber(get("mrp_gunshop", "cam_distance")) or 1
	local adapt = tonumber(get("mrp_gunshop", "cam_adapt")) or ADAPT_DEFAULT

	return math.Clamp(zoom, 0.4, 2.5), math.Clamp(adapt, 0, 1)
end

 
 
local SIZE_MIN = 9
local SIZE_MAX = 140

 
 
local ZOOM_MIN = 0.45
local ZOOM_MAX = 1.8
local ZOOM_STEP = 0.12

 
local FOCUS_TIME = 2.6

 
local FLOAT_RATE = 1.15

 
 
local ORBIT_YAW = 42
local ORBIT_PITCH = 26
local ORBIT_SENS = 0.28

local scene = nil

 
 
 

 
 
 
 
 
MRP_GunShop.Catalog = MRP_GunShop.Catalog or { weapons = {} }







function MRP_GunShop.PullCatalog()
	local c = MRP.Sync.Get(MRP_GunShop.SyncKey)

	MRP_GunShop.Catalog = (istable(c) and istable(c.weapons)) and c or { weapons = {} }
end

local pullCatalog = MRP_GunShop.PullCatalog

pullCatalog()

MRP.Sync.OnChange(MRP_GunShop.SyncKey, "mrp_gunshop", function()
	pullCatalog()

	 
	 
	if MRP_GunShop.IsOpen() then MRP_GunShop.RefreshUI() end
end)

 
 
 
 
 
 
 
local function displays()
	 
	 
	 
	 
	local key = MRP_GunShop.DisplayKey or "mrp_gunshop.displays"
	local raw = MRP.Sync.Get(key)
	local out = {}

	 
	 
	 
	local shop = MRP_GunShop.OpenShop or "default"

	for _, display in ipairs(istable(raw) and raw or {}) do
		local weapon = MRP_GunShop.WeaponByID(display.weapon)

		 
		 
		if weapon and weapon.enabled and weapon.shop == shop
			and MRP_GunShop.OrgLineVisible(LocalPlayer(), weapon) then
			out[#out + 1] = {
				id = display.id,
				pos = display.pos,
				ang = display.ang,
				weapon = weapon,
			}
		end
	end

	 
	 
	 
	 
	if #out > 0 then return out end

	if not istable(raw) then
		return out, "Les données de la boutique ne sont pas arrivées (réessayez, ou retry)"
	end

	if #raw == 0 then
		return out, "Aucune vitrine posée ici"
	end

	return out, ("Aucune vitrine de « %s » n'est posée ici")
		:format(MRP_GunShop.ShopLabel(shop))
end

 
 
 

















 
 
local slotMaps = {}

 
local function slotKeyOf(class, att)
	local map = slotMaps[class]

	if not map then
		map = {}

		for _, group in ipairs(MRP.Weapon.Slots(class)) do
			for _, id in ipairs(group.atts) do map[id] = group.key end
		end

		slotMaps[class] = map
	end

	return map[att]
end

 
 
 
 
 
 
local function compose(class, real, cart)
	if not cart or #cart == 0 then return real end

	local taken = {}

	for _, att in ipairs(cart) do
		local key = slotKeyOf(class, att)

		if key ~= nil then taken[key] = true end
	end

	local out = {}

	for _, att in ipairs(real) do
		local key = slotKeyOf(class, att)

		if key == nil or not taken[key] then out[#out + 1] = att end
	end

	for _, att in ipairs(cart) do out[#out + 1] = att end

	return out
end

 
 
 
 
 
 
 
 
local function pruneCart(slot, held)
	local cart = slot.cart

	if not cart or #cart == 0 then return end

	local kept = {}

	slot.cartOwned = slot.cartOwned or {}

	for _, att in ipairs(cart) do
		local drop = false

		if MRP_Weapons.Allows(held, att) then
			slot.cartOwned[att] = slot.cartOwned[att] or RealTime()

			drop = MRP_Weapons.IsMounted(held, att)
				or RealTime() - slot.cartOwned[att] > 1
		end

		if drop then
			slot.cartOwned[att] = nil
		else
			kept[#kept + 1] = att
		end
	end

	slot.cart = kept
end

 
 
 









local ARMOR = {}
ARMOR.__index = ARMOR

function MRP_GunShop.ArmorDisplay(model)
	if not isstring(model) or model == "" then return nil end

	local root = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(root) then return nil end

	root:SetNoDraw(true)

	return setmetatable({
		model = model, root = root, parts = {}, atts = {},
		pos = Vector(), ang = Angle(), scale = 1,
	}, ARMOR)
end

function ARMOR:GetName() return MRP_GunShop.ArmorName end
function ARMOR:SetAttachments() end
function ARMOR:GetAttachments() return self.atts end
function ARMOR:SetSkin() end
function ARMOR:SetHighlight() end
function ARMOR:ClearHighlight() end
function ARMOR:PartPos() return nil end
function ARMOR:PartsCenter() return nil end
function ARMOR:RootAngles() return self.ang end

function ARMOR:Bounds()
	if self.boundsMin then return self.boundsMin, self.boundsMax end

	local root = self.root
	if not IsValid(root) then return nil end

	 
	 
	 
	local mins, maxs = root:GetModelBounds()
	local rmins, rmaxs = root:GetRenderBounds()

	local function volume(a, b)
		if not a or not b then return 0 end
		local d = b - a
		return math.abs(d.x * d.y * d.z)
	end

	if volume(rmins, rmaxs) > volume(mins, maxs) then
		mins, maxs = rmins, rmaxs
	end

	if not mins or not maxs or (maxs - mins):Length() < 1 then return nil end

	self.boundsMin, self.boundsMax = mins, maxs

	 
	self.tightMin, self.tightMax = mins, maxs

	return mins, maxs
end

function ARMOR:TightBounds() return self:Bounds() end

function ARMOR:Size()
	local mins, maxs = self:Bounds()

	return mins and (maxs - mins):Length() or 0
end

function ARMOR:SetTransform(pos, ang, scale)
	if pos then self.pos = pos end
	if ang then self.ang = ang end

	if scale and scale ~= self.scale then
		self.scale = scale
		if IsValid(self.root) then self.root:SetModelScale(scale, 0) end
	end

	return self
end

function ARMOR:Draw()
	local root = self.root
	if not IsValid(root) then return end

	root:SetPos(self.pos)
	root:SetAngles(self.ang)
	root:SetupBones()
	root:DrawModel()
end

function ARMOR:Remove()
	if IsValid(self.root) then self.root:Remove() end

	self.root = nil
end

 
 
 
function MRP_GunShop.MakeDisplay(line)
	if not istable(line) then return nil end
	if MRP_GunShop.IsArmor(line) then return MRP_GunShop.ArmorDisplay(line.model) end

	return MRP.Weapon.Display(line.class)
end

 
local function ensureModel(slot)
	if slot.display then return slot.display end

	slot.display = MRP_GunShop.MakeDisplay(slot.weapon)

	if slot.display then
		slot.display:SetAttachments(slot.atts or {})
	end

	return slot.display
end

 
local function trimModels()
	if not scene then return end

	for index, slot in ipairs(scene.slots) do
		local near = math.abs(index - scene.index) <= WINDOW

		if near then
			ensureModel(slot)
		elseif slot.display then
			slot.display:Remove()
			slot.display = nil
		end
	end
end

 
 
 

 
 
 
 
 
 
 
function MRP_GunShop.SlotSize(slot)
	local display = slot and slot.display
	local size = 0

	 
	if display and display.tightMin then
		size = (display.tightMax - display.tightMin):Length()
	elseif display and display.Size then
		size = display:Size()
	end

	if size <= 0 then return REF end

	return math.Clamp(size, SIZE_MIN, SIZE_MAX)
end

 
 
 
 
 
function MRP_GunShop.SlotRatio(slot)
	local _, adapt = tuning()

	return (MRP_GunShop.SlotSize(slot) / REF) ^ adapt
end

 
local function drawnTransform(slot)
	return slot.pos + slot.ang:Up() * (RISE_REF * MRP_GunShop.SlotRatio(slot)), slot.ang
end

 
local function worldCorners(mins, maxs, pos, ang)
	local out = {}

	for _, x in ipairs({ mins.x, maxs.x }) do
		for _, y in ipairs({ mins.y, maxs.y }) do
			for _, z in ipairs({ mins.z, maxs.z }) do
				out[#out + 1] = LocalToWorld(Vector(x, y, z), angle_zero, pos, ang)
			end
		end
	end

	return out
end

 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.FitCamera(points, dir, fill, rect)
	local sw, sh = ScrW(), ScrH()
	local x0, y0, x1, y1 = 0, 0, sw, sh

	if rect then x0, y0, x1, y1 = rect[1], rect[2], rect[3], rect[4] end

	 
	local nx0, nx1 = x0 / sw * 2 - 1, x1 / sw * 2 - 1
	local ny0, ny1 = 1 - y1 / sh * 2, 1 - y0 / sh * 2
	local cx, cy = (nx0 + nx1) / 2, (ny0 + ny1) / 2
	local hx, hy = math.max((nx1 - nx0) / 2, 0.05), math.max((ny1 - ny0) / 2, 0.05)

	local tanV = math.tan(math.rad(CAM_FOV / 2)) * 0.75
	local tanH = tanV * (sw / math.max(sh, 1))

	local forward = -dir
	local ang = forward:Angle()
	local right, up = ang:Right(), ang:Up()

	local center, radius = Vector(0, 0, 0), 0

	for _, p in ipairs(points) do center = center + p end

	center = center / math.max(#points, 1)

	for _, p in ipairs(points) do radius = math.max(radius, p:Distance(center)) end

	radius = math.max(radius, 1)

	local dist = radius / tanV / math.max(fill, 0.05)
	local sx, sy = 0, 0
	local pos = center + dir * dist

	for _ = 1, 8 do
		pos = center + dir * dist + right * sx + up * sy

		local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge

		for _, p in ipairs(points) do
			local v = p - pos
			local z = math.max(v:Dot(forward), 0.5)
			local x, y = v:Dot(right) / (z * tanH), v:Dot(up) / (z * tanV)

			minX, maxX = math.min(minX, x), math.max(maxX, x)
			minY, maxY = math.min(minY, y), math.max(maxY, y)
		end

		local zc = math.max((center - pos):Dot(forward), 1)

		 
		 
		sx = sx + ((minX + maxX) / 2 - cx) * zc * tanH
		sy = sy + ((minY + maxY) / 2 - cy) * zc * tanV

		 
		local extent = math.max((maxX - minX) / (2 * hx), (maxY - minY) / (2 * hy))

		dist = math.Clamp(dist * extent / fill, radius * 1.15 + 2, 4000)
	end

	return center + dir * dist + right * sx + up * sy, ang
end

 
 
 
 
 
 
 
 
 
local function frameOf(slot, focus)
	local display = slot.display
	local pos, ang = drawnTransform(slot)
	local mins, maxs

	if display and display.TightBounds then mins, maxs = display:TightBounds() end

	if not mins then
		mins, maxs = Vector(-REF / 2, -2, -4), Vector(REF / 2, 2, 4)
	end

	local size = math.Clamp((maxs - mins):Length(), SIZE_MIN, SIZE_MAX)
	local distMul, adapt = tuning()
	local zoom = scene and scene.zoom or 1

	local lying = slot.ang:Right().z > 0.5
	local eye = Angle(-math.Clamp((lying and FLAT_ELEV or BASE_ELEV)
			+ (scene and scene.orbit.pitch or 0), -80, 85),
		slot.ang.y - 90 + (scene and scene.orbit.yaw or 0), 0)

	local points, fill

	if focus then
		 
		 
		local half = math.max(size * FOCUS_HALF, 1.5)
		local extent = Vector(half, half, half)

		points = worldCorners(focus - extent, focus + extent, vector_origin, angle_zero)
		fill = FOCUS_FILL
	else
		points = worldCorners(mins, maxs, pos, ang)
		fill = math.Clamp(FILL * (size / REF) ^ (1 - adapt), FILL_MIN, FILL)
	end

	 
	 
	fill = fill / (distMul * zoom)

	local rect = MRP_GunShop.FreeRect and { MRP_GunShop.FreeRect() } or nil

	return MRP_GunShop.FitCamera(points, eye:Forward(), fill, rect)
end

 
local function boxSignature(display)
	if not display or not display.tightMin then return "" end

	local a, b = display.tightMin, display.tightMax

	return ("%.1f %.1f %.1f %.1f %.1f %.1f"):format(a.x, a.y, a.z, b.x, b.y, b.z)
end

 
 
 
 
local function lookAtCurrent(mode)
	local slot = scene.slots[scene.index]
	if not slot then return end

	 
	if scene.panel then return end

	 
	 
	local focus = scene.focus and RealTime() < scene.focus.until_ and scene.focus.pos or nil

	local pos, ang = frameOf(slot, focus)

	 
	 
	scene.framedDisplay = slot.display
	scene.framedSig = boxSignature(slot.display)

	if mode == "instant" then
		return MRP.Cam.Take({ pos = pos, ang = ang, fov = CAM_FOV,
			duration = MRP.Duration.Slow, ease = MRP.Ease.OutCubic })
	end

	 
	 
	if mode == "orbit" then
		return MRP.Cam.MoveTo({ pos = pos, ang = ang, fov = CAM_FOV,
			duration = 0.06, ease = MRP.Ease.Linear })
	end

	if mode == "zoom" then
		return MRP.Cam.MoveTo({ pos = pos, ang = ang, fov = CAM_FOV,
			duration = 0.14, ease = MRP.Ease.OutCubic })
	end

	MRP.Cam.MoveTo({ pos = pos, ang = ang, fov = CAM_FOV,
		duration = 0.55, ease = MRP.Ease.InOutCubic })
end

 
function MRP_GunShop.Reframe()
	if scene then lookAtCurrent("zoom") end
end

 
 
 

 
function MRP_GunShop.IsOpen()
	return scene ~= nil
end

 
function MRP_GunShop.Index()
	return scene and scene.index or 0
end

 
function MRP_GunShop.Count()
	return scene and #scene.slots or 0
end

 
function MRP_GunShop.Slots()
	return scene and scene.slots or {}
end

 
function MRP_GunShop.IsPanel()
	return scene ~= nil and scene.panel == true
end

 
function MRP_GunShop.TakePendingFocus()
	if not scene or not scene.pendingFocus then return nil end

	local att = scene.pendingFocus

	scene.pendingFocus = nil

	return att
end







local function panelSlots()
	local shop = MRP_GunShop.OpenShop or "default"
	local here = IsValid(LocalPlayer()) and LocalPlayer():EyePos() or vector_origin
	local out = {}

	for _, weapon in ipairs(MRP_GunShop.WeaponsOf(shop)) do
		if weapon.enabled and MRP_GunShop.LineAvailable(weapon)
			and MRP_GunShop.OrgLineVisible(LocalPlayer(), weapon) then
			out[#out + 1] = { id = weapon.id, pos = here, ang = Angle(0, 0, 0), weapon = weapon }
		end
	end

	return out
end

 
function MRP_GunShop.Current()
	if not scene then return nil end

	return scene.slots[scene.index]
end









function MRP_GunShop.Packs()
	local slot = MRP_GunShop.Current()
	if not slot then return 0 end

	return MRP_GunShop.AmmoPacks(slot.weapon, slot.packs)
end

 
 
 
 
function MRP_GunShop.AddPacks(delta)
	local slot = MRP_GunShop.Current()
	if not slot then return end

	local max = MRP_GunShop.Config.MaxAmmoPacks
	local now = MRP_GunShop.AmmoPacks(slot.weapon, slot.packs) + delta

	if now < 0 then
		now = max
	elseif now > max then
		now = 0
	end

	slot.packs = now

	MRP.Play("Select")
end

function MRP_GunShop.CloseScene()
	if not scene then return end

	hook.Remove("PostDrawOpaqueRenderables", "MRP.GunShop")
	hook.Remove("HUDPaint", "MRP.GunShop.Veil")
	hook.Remove("PlayerBindPress", "MRP.GunShop")
	hook.Remove("Think", "MRP.GunShop")
	hook.Remove("OnPauseMenuShow", "MRP.GunShop")

	for _, slot in ipairs(scene.slots) do
		if slot.display then slot.display:Remove() end
	end

	local panel = scene.panel

	scene = nil

	if not panel then MRP.Cam.Release({ duration = MRP.Duration.Base }) end
	gui.EnableScreenClicker(false)

	 
	 
	 
	MRP.Overlay.Leave("mrp_gunshop")

	MRP_GunShop.CloseUI()
end

 
 
 
function MRP_GunShop.OpenScene()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end

	MRP_GunShop.CloseScene()

	




	local slots, why = displays()
	local panel = MRP_GunShop.ShopPanel(MRP_GunShop.OpenShop or "default") or #slots == 0

	if panel then
		slots = panelSlots()

		 
		 
		local listed = #MRP_GunShop.WeaponsOf(MRP_GunShop.OpenShop or "default")

		why = listed > 0
			and ("Rien en rayon : les %d arme(s) de cette armurerie ont « En rayon » décoché"):format(listed)
			or "Cette armurerie n'a rien en rayon"
	end

	if #slots == 0 then
		return false, why or "Aucune arme en vitrine ici"
	end

	scene = {
		panel = panel,
		slots = slots,
		 
		 
		 
		index = 1,
		veil = 0,

		 
		 
		 
		orbit = { yaw = 0, pitch = 0 },

		 
		zoom = 1,

		 
		focus = nil,
	}

	for _, slot in ipairs(scene.slots) do
		 
		 
		 
		 
		 
		slot.atts = MRP_GunShop.BaseAtts(slot.weapon)
		slot.cart = {}
	end

	trimModels()
	lookAtCurrent("instant")

	gui.EnableScreenClicker(true)

	 
	 
	 
	 
	 
	 
	if not panel then MRP.Overlay.Enter("mrp_gunshop") end

	hook.Add("PostDrawOpaqueRenderables", "MRP.GunShop", function()
		if not scene or scene.panel then return end

		for index, slot in ipairs(scene.slots) do
			if slot.display then
				local ratio = MRP_GunShop.SlotRatio(slot)

				 
				 
				 
				local ang = Angle(slot.ang.p, slot.ang.y, slot.ang.r)
				local pos = slot.pos + slot.ang:Up() * (RISE_REF * ratio)

				 
				 
				 
				if index == scene.index then
					pos = pos + slot.ang:Up()
						* (math.sin(RealTime() * FLOAT_RATE) * FLOAT_REF * ratio)
				end

				slot.display:SetTransform(pos, ang, 1)
				slot.display:Draw()

				 
				 
				if index == scene.index and scene.pendingFocus then
					local att = scene.pendingFocus

					scene.pendingFocus = nil

					MRP_GunShop.FocusAtt(att)
				end
			end
		end
	end)

	 
	 
	 

	 
	 
	hook.Add("PlayerBindPress", "MRP.GunShop", function(_, bind, pressed)
		if not scene or not pressed then return end

		if string.find(bind, "cancelselect") then
			MRP_GunShop.CloseScene()

			return true
		end

		 
		 
		 
		 
		 
		 
		 
		if string.find(bind, "invnext") then
			MRP_GunShop.Zoom(-1)

			return true
		end

		if string.find(bind, "invprev") then
			MRP_GunShop.Zoom(1)

			return true
		end
	end)

	 
	 
	 
	hook.Add("OnPauseMenuShow", "MRP.GunShop", function()
		if not scene then return end

		MRP_GunShop.CloseScene()

		return false
	end)

	 
	 
	 
	hook.Add("Think", "MRP.GunShop", function()
		if not scene then return end

		local me = LocalPlayer()

		if not IsValid(me) or not me:Alive() then
			return MRP_GunShop.CloseScene()
		end

		





		local held = MRP_GunShop.Held()

		if IsValid(held) and MRP_Weapons then
			local slot = scene.slots[scene.index]

			pruneCart(slot, held)

			 
			 
			local shown = compose(slot.weapon.class, MRP_Weapons.MountedOn(held), slot.cart)

			if table.concat(shown, ",") ~= table.concat(slot.atts or {}, ",") then
				slot.atts = shown

				if slot.display then slot.display:SetAttachments(shown) end

				MRP_GunShop.RefreshUI()
			end
		end

		 
		 
		if scene.focus and RealTime() >= scene.focus.until_ then
			scene.focus = nil

			lookAtCurrent()
		end

		





		local current = scene.slots[scene.index]
		local shown = current and current.display

		if shown and not scene.panel and not scene.focus
			and (scene.framedDisplay ~= shown or scene.framedSig ~= boxSignature(shown)) then
			lookAtCurrent("zoom")
		end

		 
		 
		 
		 
		if not scene.panel and not MRP.Cam.Active() then
			return MRP_GunShop.CloseScene()
		end

		 
		 
		 
		 
		 
		if gui.IsGameUIVisible() then
			gui.HideGameUI()

			MRP_GunShop.CloseScene()
		end
	end)

	if panel then
		MRP_GunShop.OpenPanelUI()
	else
		MRP_GunShop.OpenUI()
	end

	return true
end

 
 
 

 
function MRP_GunShop.Step(delta)
	if not scene or #scene.slots < 2 then return end

	scene.index = ((scene.index - 1 + delta) % #scene.slots) + 1
	scene.orbit.yaw, scene.orbit.pitch = 0, 0
	scene.zoom = 1
	scene.focus = nil
	scene.pendingFocus = nil

	trimModels()
	lookAtCurrent()

	MRP_GunShop.RefreshUI()
end

 
function MRP_GunShop.GoTo(index)
	if not scene or not scene.slots[index] then return end
	if index == scene.index then return end

	scene.index = index
	scene.orbit.yaw, scene.orbit.pitch = 0, 0
	scene.zoom = 1
	scene.focus = nil
	scene.pendingFocus = nil

	trimModels()
	lookAtCurrent()

	MRP_GunShop.RefreshUI()
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_GunShop.Orbit(dx, dy)
	if not scene then return end

	scene.orbit.yaw = math.Clamp(scene.orbit.yaw + dx * ORBIT_SENS,
		-ORBIT_YAW, ORBIT_YAW)
	scene.orbit.pitch = math.Clamp(scene.orbit.pitch - dy * ORBIT_SENS,
		-ORBIT_PITCH, ORBIT_PITCH)

	 
	scene.focus = nil

	lookAtCurrent("orbit")
end

 
 
 
function MRP_GunShop.Zoom(dir)
	if not scene then return end

	scene.zoom = math.Clamp(scene.zoom - dir * ZOOM_STEP, ZOOM_MIN, ZOOM_MAX)

	 
	 
	lookAtCurrent("zoom")
end

 
 
 
 
 
 
 
function MRP_GunShop.FocusAtt(att)
	local slot = MRP_GunShop.Current()
	if not slot or not slot.display then return end

	local names = MRP.Weapon.AttElements(slot.weapon.class, att)

	 
	 
	if #names == 0 then return end

	 
	 
	slot.display:SetHighlight(names, MRP.Color.Primary, FOCUS_TIME)

	local center = slot.display:PartsCenter(names)

	 
	 
	if not center then return end

	scene.focus = { pos = center, until_ = RealTime() + FOCUS_TIME }

	lookAtCurrent()
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_GunShop.Held()
	local slot = MRP_GunShop.Current()
	if not slot then return nil end

	return MRP_GunShop.HeldWeapon(LocalPlayer(), slot.weapon)
end

function MRP_GunShop.Toggle(att)
	local slot = MRP_GunShop.Current()
	if not slot then return end

	




	







	local function trace(text)
		MsgC(MRP.Color.Primary, "[mrp_gunshop] ", color_white,
			att .. " : " .. text .. "\n")
	end

	local held = MRP_GunShop.Held()

	





	if slot.weapon.perma and not IsValid(held)
		and MRP_GunShop.PermaOwnsAtt(LocalPlayer(), slot.weapon.class, att) then
		trace("acquis a vie, arme pas en main")

		MRP_GunShop.Say("Option déjà acquise : portez l'arme pour la monter ou la démonter.", "info", 6)

		return
	end

	if IsValid(held) and MRP_Weapons and MRP_Weapons.Allows(held, att) then
		local mount = not MRP_Weapons.IsMounted(held, att)

		trace(mount and "deja acquis, montage demande au serveur"
			or "deja acquis, demontage demande au serveur")

		net.Start("mrp_gunshop.Equip")
			net.WriteUInt(slot.weapon.id, 16)
			MRP.Net.WriteString(att, 64)
			net.WriteBool(mount)
		net.SendToServer()

		 
		 
		if mount and slot.cart and #slot.cart > 0 then
			local key = slotKeyOf(slot.weapon.class, att)
			local kept = {}

			for _, id in ipairs(slot.cart) do
				if slotKeyOf(slot.weapon.class, id) ~= key then kept[#kept + 1] = id end
			end

			slot.cart = kept
		end

		 
		 
		return
	end

	local wanted, removing, cart

	if IsValid(held) and MRP_Weapons then
		




		cart = {}

		for _, id in ipairs(slot.cart or {}) do
			if id ~= att then cart[#cart + 1] = id end
		end

		removing = #cart ~= #(slot.cart or {})

		if not removing then
			local key = slotKeyOf(slot.weapon.class, att)
			local kept = {}

			for _, id in ipairs(cart) do
				if key == nil or slotKeyOf(slot.weapon.class, id) ~= key then
					kept[#kept + 1] = id
				end
			end

			cart = kept
			cart[#cart + 1] = att
		end

		wanted = compose(slot.weapon.class, MRP_Weapons.MountedOn(held), cart)
	else
		wanted = {}

		for _, id in ipairs(slot.atts) do
			if id ~= att then wanted[#wanted + 1] = id end
		end

		removing = #wanted ~= #slot.atts

		if not removing then
			 
			local slotKey

			for _, group in ipairs(MRP.Weapon.Slots(slot.weapon.class)) do
				for _, id in ipairs(group.atts) do
					if id == att then slotKey = group.key break end
				end

				if slotKey then break end
			end

			 
			if slotKey then
				local kept = {}

				for _, id in ipairs(wanted) do
					local same = false

					for _, group in ipairs(MRP.Weapon.Slots(slot.weapon.class)) do
						if group.key == slotKey then
							for _, other in ipairs(group.atts) do
								if other == id then same = true break end
							end
						end
					end

					if not same then kept[#kept + 1] = id end
				end

				wanted = kept
			end

			wanted[#wanted + 1] = att
		end
	end

	 
	 
	if not MRP.Weapon.Validate(slot.weapon.class, wanted) then
		trace("combinaison refusee par TFA")

		MRP_GunShop.Say("Ces accessoires ne vont pas ensemble", "warning")

		return
	end

	if cart then slot.cart = cart end

	slot.atts = wanted

	trace(removing and "retire du panier" or ("au panier (%d piece(s))"):format(#wanted))

	




	 
	 
	 
	if not removing and slot.display then
		for _, name in ipairs(MRP.Weapon.AttElements(slot.weapon.class, att)) do
			local part = slot.display.parts and slot.display.parts[name]

			trace(("element %s : modele %s, os %s"):format(name,
				(part and IsValid(part.model)) and "cree" or "ABSENT",
				tostring(part and part.element and part.element.bone)))
		end
	end

	if not removing and #MRP.Weapon.AttElements(slot.weapon.class, att) == 0 then
		trace("aucun modele : cette piece ne se voit pas sur l'arme")

		MRP_GunShop.Say("Cette pièce ne se voit pas sur l'arme : elle change ce "
			.. "qu'elle tire, pas son allure.", "info", 6)
	end

	if slot.display then slot.display:SetAttachments(wanted) end

	 
	 
	 
	 
	 
	 
	 
	if removing then
		 
		 
		 
		 
		if scene.focus or scene.pendingFocus then
			scene.focus = nil
			scene.pendingFocus = nil

			if slot.display then slot.display:ClearHighlight() end

			lookAtCurrent()
		end
	else
		scene.pendingFocus = att
	end

	MRP_GunShop.RefreshUI()
end

 
function MRP_GunShop.IsMounted(att)
	local slot = MRP_GunShop.Current()
	if not slot then return false end

	for _, id in ipairs(slot.atts) do
		if id == att then return true end
	end

	return false
end

 
 
 






concommand.Add("mrp_gunshop_diag", function()
	local cat = MRP_GunShop.Catalog or {}
	local key = MRP_GunShop.DisplayKey
	local raw = MRP.Sync.Get(key or "mrp_gunshop.displays")

	MsgC(MRP.Color.Primary, "[mrp_gunshop] ", color_white, "état du client\n")

	print("  SyncKey      : " .. tostring(MRP_GunShop.SyncKey))
	print("  DisplayKey   : " .. tostring(key)
		.. (key and "" or "   <-- ABSENT : sh_config.lua n'est pas a jour, faites retry"))
	print("  catalogue    : " .. #(cat.weapons or {}) .. " arme(s)")
	print("  vitrines     : " .. (istable(raw) and #raw or "aucune donnee recue"))
	print("  MRP.Overlay  : " .. type(MRP.Overlay)
		.. (MRP.Overlay and "" or "   <-- ABSENT : mrp_core n'est pas a jour"))
	print("  scene ouverte: " .. tostring(MRP_GunShop.IsOpen()))

	for _, d in ipairs(istable(raw) and raw or {}) do
		local w = MRP_GunShop.WeaponByID(d.weapon)

		print(("    vitrine %s -> arme %s  %s  pose %s"):format(tostring(d.id),
			tostring(d.weapon),
			w and ("(" .. MRP_GunShop.DisplayName(w) .. ")") or "<-- ARME ABSENTE DU CATALOGUE",
			(d.ang and math.abs(math.NormalizeAngle(d.ang.r)) > 45) and "a plat" or "debout"))
	end

	







	local slot = MRP_GunShop.Current()

	if not slot then
		print("  (aucune vitrine regardee : ouvrez la boutique avant)")

		return
	end

	print(("  regardee     : %s  (%d piece(s) affichee(s))"):format(
		MRP_GunShop.DisplayName(slot.weapon), #(slot.atts or {})))

	 
	 
	 
	local held = MRP_GunShop.Held()

	if IsValid(held) and MRP_Weapons then
		print("  arme portee  : oui")
		print("    coffret    : " .. table.concat(MRP_Weapons.KitList(held), ", "))
		print("    monte      : " .. table.concat(MRP_Weapons.MountedOn(held), ", "))
		print("    panier     : " .. table.concat(slot.cart or {}, ", "))
	else
		print("  arme portee  : non (mode achat)")
	end

	local display = slot.display

	if not display then
		print("  <-- AUCUNE VITRINE CONSTRUITE : le modele n'a pas pu etre cree")

		return
	end

	print(("  taille       : %.1f unites"):format(display:Size()))

	for _, att in ipairs(slot.atts or {}) do
		local names = MRP.Weapon.AttElements(slot.weapon.class, att)

		if #names == 0 then
			print(("    %-24s aucun element : piece sans modele (munition, "
				.. "apparence)"):format(att))
		end

		for _, name in ipairs(names) do
			local part = display.parts and display.parts[name]
			local model = part and part.model

			print(("    %-24s element %-18s modele=%s os=%s pos=%s"):format(att, name,
				IsValid(model) and "cree" or "ABSENT",
				tostring(part and part.element and part.element.bone),
				tostring(display:PartPos(name))))
		end
	end
end)







hook.Add("MRP.SettingChanged", "mrp_gunshop.Camera", function(addon, key)
	if addon ~= "mrp_gunshop" then return end
	if not MRP_GunShop.IsOpen() then return end

	if key == "cam_distance" or key == "cam_adapt" then
		MRP_GunShop.Reframe()
	end
end)

