-- oink.industries
-- lua source: addons/mrp_context/lua/mrp_context/cl_bar.lua



































MRP_Context = MRP_Context or {}

local CFG = MRP_Context.Config

 
local OUTER    = 200      
local INNER    = 88       
local HUB_GAP  = 8        
local DEAD     = 40       
local POP      = 12       
local GAP_DEG  = 1.5      
local ICON     = 30
local NOTCH    = 14       
local PILL_GAP  = 6       
local PILL_RING = 78      
local PILL_MAX  = 150     

local deg, atan2, sqrt, floor = math.deg, math.atan2, math.sqrt, math.floor

 
 
 

 
 
 
 
 
 
 
local function runnable(item)
	if item.kind ~= "cmd" then return true end

	local first = string.match(item.value, "^([^%s]+)")

	if not first or not string.StartsWith(first, "mrp_") then return true end

	return concommand.GetTable()[first] ~= nil
end




























MRP_Context.Provided = MRP_Context.Provided or {}

function MRP_Context.Provide(id, def)
	if not isstring(id) or not istable(def) or not isfunction(def.run) then return end

	def.id = id
	def.kind = "fn"
	MRP_Context.Provided[id] = def
end

function MRP_Context.Unprovide(id)
	MRP_Context.Provided[id] = nil
end

 
 
 
 
 
 
 
function MRP_Context.Blocked(item, ply)
	if not istable(item) or not IsValid(ply) then return false end

	if hook.Run("MRP_Context.Hide", item, ply) == true then return true end

	if ply:GetNW2Int("AptInstID", 0) ~= 0 then
		local key = item.kind == "cmd" and string.match(item.value or "", "^([^%s]+)") or item.id

		if key and MRP_Context.BlockedInApartment[key] then return true end
	end

	return false
end

function MRP_Context.List()
	local raw = MRP.Sync.Get(MRP_Context.SyncKey)
	local ply = LocalPlayer()
	local out = {}

	for _, item in ipairs(istable(raw) and raw or {}) do
		 
		 
		if #out >= CFG.MaxItems then break end

		if MRP_Context.CanSee(item, ply) and runnable(item)
			and not MRP_Context.Blocked(item, ply) then
			out[#out + 1] = item
		end
	end

	local provided = {}

	for _, def in pairs(MRP_Context.Provided) do
		local ok, visible = pcall(def.canSee or function() return true end, ply)

		if ok and visible and not MRP_Context.Blocked(def, ply) then
			provided[#provided + 1] = def
		end
	end

	table.sort(provided, function(a, b) return (a.order or 99) < (b.order or 99) end)

	for _, def in ipairs(provided) do
		if #out >= CFG.MaxItems then break end

		out[#out + 1] = def
	end

	return out
end

 
 
 
 
 
 
function MRP_Context.Run(item)
	if not istable(item) then return end

	if item.kind == "cmd" then
		local parts = string.Explode(" ", item.value)
		local cmd = table.remove(parts, 1)

		if not cmd or cmd == "" then return end

		return RunConsoleCommand(cmd, unpack(parts))
	end

	if item.kind == "chat" then
		return RunConsoleCommand("say", item.value)
	end

	if item.kind == "url" then
		return gui.OpenURL(item.value)
	end

	if item.kind == "fn" and isfunction(item.run) then
		return item.run()
	end
end


 
 
 

local PANEL = {}

function PANEL:Init()
	self.Items = {}
	self.m_t0 = SysTime()
	self.m_icons = {}

	 
	 
	self:SetCursor("arrow")
end

 
 
 
function PANEL:Build(items)
	local w, h = ScrW(), ScrH()

	self:SetSize(w, h)
	self:SetPos(0, 0)

	self.Items = items
	self.m_cx, self.m_cy = floor(w / 2), floor(h / 2)
	self.m_step = 360 / math.max(#items, 1)

	for index, item in ipairs(items) do
		 
		 
		self.m_icons[index] = (MRP.Icons and MRP.Icons[item.icon]) and item.icon or "star"
	end

	return #items
end

 
function PANEL:SectorAngle(index)
	return -90 + (index - 1) * self.m_step
end

 
 
function PANEL:SectorAt(x, y)
	local dx, dy = x - self.m_cx, y - self.m_cy

	if sqrt(dx * dx + dy * dy) < MRP.S(DEAD) then return nil end
	if #self.Items == 0 then return nil end

	local rel = (deg(atan2(dy, dx)) + 90 + self.m_step / 2) % 360

	return math.min(floor(rel / self.m_step) + 1, #self.Items)
end

 
 
 
function PANEL:LatchPills(index)
	local item = self.Items[index]

	if not item or not isfunction(item.pills) then return end
	if self.m_pillOwner == index then return end

	local ok, list = pcall(item.pills, LocalPlayer())

	if not ok or not istable(list) or #list == 0 then return end

	self.m_pillOwner = index
	self.m_pills = list
	self.m_pillV = 0
	self.m_pill = nil
	self:LayoutPills()
end

 
function PANEL:DropPills()
	self.m_pillOwner, self.m_pills, self.m_pill = nil
end

 
 
 
function PANEL:LayoutPills()
	local n = #self.m_pills
	local step = math.min(self.m_step, PILL_MAX / n)

	self.m_pillStep = step
	self.m_pillMid = self:SectorAngle(self.m_pillOwner)
	self.m_pillR1 = MRP.S(OUTER + POP + PILL_GAP)
	self.m_pillR2 = self.m_pillR1 + MRP.S(PILL_RING)
end

 
local function angleDiff(a, b)
	return (a - b + 180) % 360 - 180
end

 
 
 
function PANEL:InPillZone(x, y)
	if not self.m_pills then return false end

	local dx, dy = x - self.m_cx, y - self.m_cy
	local dist = sqrt(dx * dx + dy * dy)

	if dist < MRP.S(OUTER) - 1 then return false end

	local half = #self.m_pills * self.m_pillStep / 2

	return math.abs(angleDiff(deg(atan2(dy, dx)), self.m_pillMid)) <= half + 2
end

 
function PANEL:PillAt(x, y)
	if not self:InPillZone(x, y) then return nil end

	local dx, dy = x - self.m_cx, y - self.m_cy

	local dist = sqrt(dx * dx + dy * dy)

	if dist < self.m_pillR1 - 2 or dist > self.m_pillR2 + MRP.S(POP) then return nil end

	local n = #self.m_pills
	local rel = angleDiff(deg(atan2(dy, dx)), self.m_pillMid) + n * self.m_pillStep / 2

	return math.Clamp(floor(rel / self.m_pillStep) + 1, 1, n)
end

 
function PANEL:Appear()
	local t = (SysTime() - self.m_t0) / MRP.Duration.Base

	return MRP.Ease.OutCubic(math.Clamp(t, 0, 1))
end

function PANEL:Select(index)
	if self.m_sel == index then return end

	self.m_sel = index

	if index then MRP.Play("Hover") end
end

 
function PANEL:TriggerPill(index)
	local pill = self.m_pills and self.m_pills[index]

	if not pill then return end

	if pill.disabled or not isfunction(pill.run) then
		return MRP.Play("Danger")
	end

	MRP.Play("Select")
	MRP_Context.Close()

	pill.run()
end

function PANEL:Trigger(index)
	local item = self.Items[index]

	if not item then return end

	 
	 
	if MRP_Context.Blocked(item, LocalPlayer()) then
		MRP_Context.Close()

		return MRP.Notify("Indisponible ici.", "info", 3)
	end

	MRP.Play("Select")

	 
	 
	MRP_Context.Close()

	MRP_Context.Run(item)
end

function PANEL:Think()
	if self.m_closing then return end

	local mx, my = input.GetCursorPos()
	local dx, dy = mx - self.m_cx, my - self.m_cy
	local dist = sqrt(dx * dx + dy * dy)
	local limit = MRP.S(OUTER)

	local inPills = (self.m_pillV or 0) > 0.05 and self:InPillZone(mx, my)

	 
	 
	 
	 
	if inPills and dist > self.m_pillR2 then
		limit = self.m_pillR2
	end

	if dist > limit and (not inPills or dist > self.m_pillR2) then
		mx, my = self.m_cx + dx / dist * limit, self.m_cy + dy / dist * limit
		dist = limit

		input.SetCursorPos(mx, my)
	end

	limit = MRP.S(OUTER)

	 
	local pill = inPills and self.m_pillV > 0.6 and self:PillAt(mx, my) or nil

	if pill ~= self.m_pill then
		self.m_pill = pill

		if pill then MRP.Play("Hover") end
	end

	if inPills and dist >= limit then
		 
		 
		self.m_aim = deg(atan2(dy, dx))
		self:Select(nil)
	else
		self.m_aim = dist >= MRP.S(DEAD) and deg(atan2(dy, dx)) or nil

		local sector = self:SectorAt(mx, my)

		self:Select(sector)

		if sector then self:LatchPills(sector) end
	end

	 
	if self.m_pills then
		local want = self.m_sel == self.m_pillOwner or inPills

		self.m_pillV = MRP.Approach(self.m_pillV or 0, want and 1 or 0, want and MRP.Speed.Base or MRP.Speed.Fast)

		if not want and self.m_pillV < 0.01 then self:DropPills() end
	end
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return MRP_Context.Close() end

	if self.m_pill then return self:TriggerPill(self.m_pill) end
	if self.m_sel then return self:Trigger(self.m_sel) end

	MRP_Context.Close()
end

function PANEL:Paint(w, h)
	local p = self:Appear()
	local scale = 0.86 + 0.14 * p
	local cx, cy = self.m_cx, self.m_cy

	local outer = MRP.S(OUTER) * scale
	local inner = MRP.S(INNER) * scale
	local hub = MRP.S(INNER - HUB_GAP) * scale
	local iconS = MRP.S(ICON)

	for index, item in ipairs(self.Items) do
		local a = MRP.MotionHover(self, "s" .. index, self.m_sel == index, MRP.Speed.Fast)

		local mid = self:SectorAngle(index)
		local a1 = mid - self.m_step / 2 + GAP_DEG / 2
		local a2 = mid + self.m_step / 2 - GAP_DEG / 2

		 
		 
		local r = outer + MRP.S(POP) * a
		local thick = r - inner

		if a > 0.01 then
			 
			 
			 
			 
			 
			MRP.Draw.GradientArc(cx, cy, r, thick, a1, a2, MRP.Grad.Ruban)

			if a < 0.99 then
				MRP.Draw.Arc(cx, cy, r, thick, a1, a2,
					MRP.Fade(MRP.Color.OverlayGlass, 1 - a))
			end
		else
			MRP.Draw.Arc(cx, cy, r, thick, a1, a2, MRP.Color.OverlayGlass)
		end

		local rad = math.rad(mid)
		local ir = (inner + r) / 2

		MRP.Icon(self.m_icons[index],
			cx + math.cos(rad) * ir - iconS / 2,
			cy + math.sin(rad) * ir - iconS / 2,
			iconS, MRP.Mix(MRP.Color.OverlaySoft, MRP.Color.TextOnBrand, a))
	end

	 
	 
	MRP.Draw.Circle(cx, cy, hub, MRP.Color.OverlayBg)

	if self.m_aim then
		MRP.Draw.Arc(cx, cy, hub, MRP.S(MRP.Stroke.Medium),
			self.m_aim - NOTCH, self.m_aim + NOTCH, MRP.Brand.Peach)
	end

	local item = self.m_pill and self.m_pills[self.m_pill] or (self.m_sel and self.Items[self.m_sel])
	local custom = self.m_custom

	if item then
		MRP.Draw.Text(MRP.Truncate(item.label or "", MRP.Font.Title, hub * 1.7),
			MRP.Font.Title, cx, cy, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif custom and isstring(custom.hub) then
		 
		MRP.Draw.Text(MRP.Truncate(custom.hub, MRP.Font.Title, hub * 1.7),
			MRP.Font.Title, cx, cy, MRP.Color.OverlaySoft,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	self:PaintPills(p)

	if custom and isfunction(custom.paint) then
		local ok, err = pcall(custom.paint, self, p)

		if not ok then ErrorNoHalt("[mrp_context] roue de remplacement : " .. tostring(err) .. "\n") end
	end
end

 
function PANEL:PaintPills(appear)
	if not self.m_pills then return end

	local v = (self.m_pillV or 0) * appear

	if v < 0.01 then return end

	local cx, cy = self.m_cx, self.m_cy
	local n = #self.m_pills
	local step = self.m_pillStep
	local r1, r2 = self.m_pillR1, self.m_pillR2
	local iconS = MRP.S(ICON)
	local first = self.m_pillMid - n * step / 2

	for i, pill in ipairs(self.m_pills) do
		 
		 
		local t = MRP.Ease.OutCubic(math.Clamp(v * 1.4 - (i - 1) * 0.13, 0, 1))

		if t > 0.001 then
			local a = MRP.MotionHover(self, "p" .. i, self.m_pill == i and not pill.disabled, MRP.Speed.Fast)
			local a1 = first + (i - 1) * step + GAP_DEG / 2
			local a2 = a1 + step - GAP_DEG
			local r = r1 + (r2 - r1) * t + MRP.S(POP) * 0.6 * a
			local thick = r - r1

			MRP.Draw.Arc(cx, cy, r, thick, a1, a2, MRP.Fade(MRP.Color.OverlayGlass, t))

			if a > 0.01 then
				 
				surface.SetAlphaMultiplier(a * t)
				MRP.Draw.GradientArc(cx, cy, r, thick, a1, a2, MRP.Grad.Ruban)
				surface.SetAlphaMultiplier(1)
			end

			local rad = math.rad((a1 + a2) / 2)
			local ir = (r1 + r) / 2
			local alpha = (pill.disabled and 0.35 or 1) * t
			local col = MRP.Fade(MRP.Mix(MRP.Color.OverlaySoft, MRP.Color.TextOnBrand, a), alpha)

			MRP.Icon(pill.icon or "star", cx + math.cos(rad) * ir - iconS / 2,
				cy + math.sin(rad) * ir - iconS / 2, iconS, col)
		end
	end
end

vgui.Register("MRPContextWheel", PANEL, "EditablePanel")

 
 
 

local wheel
local lastOpen = 0

 
function MRP_Context.IsOpen()
	return IsValid(wheel) and not wheel.m_closing
end

 
function MRP_Context.Panel()
	return MRP_Context.IsOpen() and wheel or nil
end

















local function override()
	local ok, custom = pcall(hook.Run, "MRP_Context.Override", LocalPlayer())

	if not ok or not istable(custom) or not istable(custom.items) or #custom.items == 0 then return nil end

	local items = {}

	for _, def in ipairs(custom.items) do
		if #items >= CFG.MaxItems then break end

		if istable(def) and isfunction(def.run) then
			def.kind = "fn"
			items[#items + 1] = def
		end
	end

	if #items == 0 then return nil end

	return custom, items
end

 
function MRP_Context.Open()
	MRP_Context.Close(true)

	local custom, items = override()

	items = items or MRP_Context.List()

	if #items == 0 then
		return MRP.Notify("Aucune entrée dans le menu contextuel.", "info", 4)
	end

	wheel = vgui.Create("MRPContextWheel")
	wheel.m_custom = custom
	wheel:Build(items)
	wheel:MakePopup()

	 
	 
	 
	wheel:SetKeyboardInputEnabled(false)

	 
	 
	input.SetCursorPos(wheel.m_cx, wheel.m_cy)

	wheel:SetAlpha(0)

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutCubic, function(v)
		if IsValid(wheel) then wheel:SetAlpha(v * 255) end
	end, nil, wheel)

	return wheel
end

 
 
 
function MRP_Context.Close(now)
	if not IsValid(wheel) then return end
	if wheel.m_closing then return end

	local closing = wheel

	closing.m_closing = true

	if closing.m_custom and isfunction(closing.m_custom.onClose) then
		pcall(closing.m_custom.onClose)
	end
	closing:SetMouseInputEnabled(false)
	closing:SetKeyboardInputEnabled(false)

	if now then
		closing:Remove()
		wheel = nil

		return
	end

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(closing) then closing:SetAlpha((1 - v) * 255) end
	end, function()
		if IsValid(closing) then closing:Remove() end
	end, closing)

	wheel = nil
end

 
 
 

local toggleCvar = GetConVar("spawnmenu_toggle")









hook.Add("ContextMenuOpen", "MRP_Context.Open", function()
	if not MRP_Context.Enabled() then return end

	 
	 
	 
	if toggleCvar and toggleCvar:GetBool() and MRP_Context.IsOpen() then
		return false
	end

	lastOpen = SysTime()

	MRP_Context.Open()

	return false
end)





hook.Add("OnContextMenuClose", "MRP_Context.Close", function()
	 
	 
	if toggleCvar and toggleCvar:GetBool() and SysTime() - lastOpen < 0.18 then
		return
	end

	if MRP_Context.IsOpen() and wheel.m_pill then
		return wheel:TriggerPill(wheel.m_pill)
	end

	if MRP_Context.IsOpen() and wheel.m_sel then
		return wheel:Trigger(wheel.m_sel)
	end

	MRP_Context.Close()
end)










hook.Add("PlayerBindPress", "MRP_Context.Keys", function(_, bind, pressed)
	if not pressed or not MRP_Context.IsOpen() then return end

	local slot = tonumber(string.match(bind, "^slot(%d+)$"))

	if slot then
		if slot >= 1 and slot <= 9 then wheel:Trigger(slot) end

		return true
	end
end)

 
 
hook.Add("OnScreenSizeChanged", "MRP_Context.Resize", function()
	if MRP_Context.IsOpen() then MRP_Context.Open() end
end)

concommand.Add("mrp_context", function()
	if MRP_Context.IsOpen() then
		return MRP_Context.Close()
	end

	MRP_Context.Open()
end, nil, "Ouvre le menu contextuel de ModernlyRP")

