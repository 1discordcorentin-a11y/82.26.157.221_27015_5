-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_tablet.lua














































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local function S(v) return MRP.S(v) end

 
 
 










local G = {
	W        = 720,    
	H        = 440,
	Bezel    = 12,     
	Status   = 20,     
	AppBar   = 34,     
	Pad      = 10,     
	Bottom   = 18,     
	Rise     = 40,     
	Tile     = 62,     
	Stock    = 46,     
	HistRow  = 30,     
	Tariff   = 56,     
	Card     = 100,    
	CardView = 58,     
	Detail   = 0.38,   
	Row      = 46,     
	RowBar   = 62,     
	RowIcon  = 26,     
	Btn      = 28,     
	BtnTrim  = 9,      
	IconBtn  = 26,     
	Chips    = 26,     
	Gap      = MRP.Space.XS,    
}

 
local RETURN_LIFE = 180

 
 
 
 
 
local MODEL_WAIT = 1.6

 
 
local SAVE_GAP = 0.45

 
 
local function compact(b)
	b:SetTall(S(G.Btn))
	b:SizeToLabel(-G.BtnTrim * 2)

	return b
end

 
 
 

local function tabletClass() return T.TabletClass or "mrp_tuning_tablet" end

local function holdsTablet()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return false end

	local w = me:GetActiveWeapon()

	return IsValid(w) and w:GetClass() == tabletClass()
end

local function isMechanic()
	local me = LocalPlayer()

	return IsValid(me) and T.IsMechanic and T.IsMechanic(me) or false
end

local function isTower()
	local me = LocalPlayer()

	return IsValid(me) and T.IsTower and T.IsTower(me) or false
end






local function appAllowed(def)
	local mech, tower = isMechanic(), isTower()

	if def.tower then return tower or not mech end

	return mech or not tower
end

 
local function placing()
	if isfunction(T.GarageIsPlacing) then return T.GarageIsPlacing() and true or false end

	return istable(T.GaragePlacement)
end

local function money(n)
	return MRP.Money(math.floor(tonumber(n) or 0))
end

local function meters(pos)
	local me = LocalPlayer()
	if not IsValid(me) or not isvector(pos) then return nil end

	return math.floor(me:GetPos():Distance(pos) * 0.0254 + 0.5)
end

 
local function ago(at)
	at = tonumber(at)
	if not at then return nil end

	local now = at > 1e8 and os.time() or CurTime()
	local s = math.max(0, now - at)

	if s < 60 then return "à l'instant" end

	return ("il y a %d min"):format(math.floor(s / 60))
end

 

local function garage()
	return istable(T.Garage) and T.Garage or {}
end

local function garageItems()
	return istable(T.GarageItems) and T.GarageItems or {}
end

local function itemDef(id)
	return istable(T.GarageItemByID) and T.GarageItemByID[id] or nil
end

local function priceOf(id)
	if isfunction(T.GaragePrice) then return math.max(0, tonumber(T.GaragePrice(id)) or 0) end

	local def = itemDef(id)

	return def and math.max(0, tonumber(def.price) or 0) or 0
end

local function maxOf(id)
	if isfunction(T.GarageMax) then return math.max(0, math.floor(tonumber(T.GarageMax(id)) or 0)) end

	local def = itemDef(id)

	return def and math.max(0, math.floor(tonumber(def.max) or 0)) or 0
end

 
local function resaleRate()
	local r = isfunction(T.GarageResale) and tonumber(T.GarageResale()) or 0.5
	r = r or 0.5

	if r > 1 then r = r / 100 end

	return math.Clamp(r, 0, 1)
end

local function resaleOf(id)
	if isfunction(T.GarageResalePrice) then return math.max(0, math.floor(tonumber(T.GarageResalePrice(id)) or 0)) end

	return math.floor(priceOf(id) * resaleRate())
end

 
local function modelOf(def)
	if isfunction(T.GarageModel) then
		local m = T.GarageModel(def.id)

		if isstring(m) and m ~= "" then return m end
	end

	return def.model
end

local function placedOf(id)
	local n = 0

	for _, row in ipairs(garage().placed or {}) do
		if istable(row) and row.id == id and IsValid(row.ent) then n = n + 1 end
	end

	return n
end

local function storedOf(id)
	return math.max(0, math.floor(tonumber((garage().stored or {})[id]) or 0))
end

local function consumableOf(id)
	return math.max(0, math.floor(tonumber((garage().consumables or {})[id]) or 0))
end

 
local function ownedOf(id)
	local owned = garage().owned

	if istable(owned) and owned[id] ~= nil then return math.max(0, math.floor(tonumber(owned[id]) or 0)) end

	return placedOf(id) + storedOf(id)
end

 
 
local function garageCategories()
	local out, seen = {}, {}

	local function add(id, name, icon, order)
		if id == nil or seen[id] then return end

		seen[id] = true
		out[#out + 1] = { id = id, name = tostring(name or id), icon = icon, order = tonumber(order) or (#out + 1) }
	end

	local src = T.GarageCategories

	if istable(src) then
		if #src > 0 then
			for i, c in ipairs(src) do
				if istable(c) then
					add(c.id or c.name, c.name or c.label or c.id, c.icon, c.order or i)
				else
					add(c, c, nil, i)
				end
			end
		else
			for k, v in pairs(src) do
				if istable(v) then
					add(v.id or k, v.name or v.label or k, v.icon, v.order)
				else
					add(k, v)
				end
			end
		end
	end

	table.sort(out, function(a, b)
		if a.order == b.order then return tostring(a.name) < tostring(b.name) end

		return a.order < b.order
	end)

	 
	 
	for _, it in ipairs(garageItems()) do
		if it.category ~= nil then add(it.category, it.category, nil, 1e6) end
	end

	return out
end

 
local function buyState(id)
	local def = itemDef(id)
	if not def then return false, "Article inconnu" end
	if not isfunction(T.GarageBuy) then return false, "Magasin indisponible" end
	if garage().ready == false then return false, "Inventaire en chargement" end

	local max = maxOf(id)

	if def.kind == "entity" and max > 0 and ownedOf(id) >= max then
		return false, "Maximum atteint"
	end

	if def.kind == "consumable" and max > 0 and consumableOf(id) >= max then
		return false, "Stock plein"
	end

	local me = LocalPlayer()
	local cash = IsValid(me) and me.getDarkRPVar and tonumber(me:getDarkRPVar("money"))
	if cash then cash = cash + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0) end    

	if cash and cash < priceOf(id) then return false, "Fonds insuffisants" end

	return true
end

 
 
local function lowMark(id)
	local max = maxOf(id)

	return max > 0 and math.max(1, math.ceil(max * 0.2)) or 2
end







local SUPPLY_HOME = { paint = "shelf", repairkit = "shelf", tyre = "tyrerack" }

local function supplyHome(def)
	local id = isstring(def.storage) and def.storage or SUPPLY_HOME[def.id]
	local home = id and itemDef(id)

	return home and home.kind == "entity" and id or nil
end

 

 
local function stats()
	return istable(T.GarageStats) and T.GarageStats or nil
end

 
local function askStats()
	if not isfunction(T.StatsRequest) or not isMechanic() then return end
	if util.NetworkStringToID("mrp_tuning.StatsAsk") == 0 then return end

	T.StatsRequest()
end

local function tariffsReady()
	return istable(T.TariffKinds) and #T.TariffKinds > 0 and isfunction(T.TariffBounds) and isfunction(T.TariffOf)
		and util.NetworkStringToID("mrp_tuning.SetTariff") ~= 0
end

 
local function sendTariff(kind, amount)
	if isfunction(T.TariffSet) then return T.TariffSet(kind, amount) end

	net.Start("mrp_tuning.SetTariff")
		MRP.Net.WriteString(kind, 16)
		net.WriteUInt(math.Clamp(math.floor(tonumber(amount) or 0), 0, 100000000), 32)
	net.SendToServer()
end

 

local function calls()
	return istable(T.Calls) and T.Calls or {}
end

local function takerName(c)
	local t = c.taker

	if isentity(t) then return IsValid(t) and t:Nick() or nil end
	if isstring(t) and t ~= "" then return t end

	return nil
end

local function callIsMine(c)
	if c.status ~= "taken" then return false end
	if c.mine ~= nil then return c.mine and true or false end

	local me = LocalPlayer()
	local t = c.taker

	return IsValid(me) and (t == me or (isstring(t) and t == me:Nick()))
end

local function openCalls()
	local n = 0

	for _, c in ipairs(calls()) do
		if c.status == "open" then n = n + 1 end
	end

	return n
end

 

local NW = T.NW or {}

local function sessionKey() return T.NW_SESSION or "mrp_tuning.session" end












local function myJobs()
	local me = LocalPlayer()
	local out, seen = {}, {}

	if not IsValid(me) then return out end

	 
	 
	for _, r in ipairs(T.ClientRequests or {}) do
		out[#out + 1] = { kind = "request", req = r, idx = r.ent, label = tostring(r.id) }
	end

	for _, car in ipairs(T.Nearby and T.Nearby.list or {}) do
		local idx = tonumber(car.idx) or 0
		local ent = Entity(idx)

		if car.order and car.order.mine then
			seen[idx] = true
			out[#out + 1] = {
				kind = "order", idx = idx, ent = ent, name = car.name, owner = car.owner,
				label = car.order.label, slot = car.order.slot, rarity = car.order.rarity,
				progress = car.order.progress,
			}
		elseif istable(car.quote) and car.quote.mine ~= false then
			seen[idx] = true
			out[#out + 1] = {
				kind = "quote", idx = idx, ent = ent, name = car.name, owner = car.owner,
				label = car.quote.label, left = tonumber(car.quote.left),
				at = CurTime(),
			}
		end
	end

	local nick = me:Nick()

	for _, e in MRP.EachWith("IsGlideVehicle") do
		local idx = e:EntIndex()

		if not seen[idx] and NW.Mech and e:GetNW2Entity(NW.Mech) == me and e:GetNW2String(NW.Label, "") ~= "" then
			seen[idx] = true
			out[#out + 1] = {
				kind = "order", idx = idx, ent = e, name = e.PrintName or "Voiture",
				label = e:GetNW2String(NW.Label, ""), slot = e:GetNW2String(NW.Slot, ""),
				rarity = e:GetNW2Int(NW.Rarity, 1),
			}
		end

		if e:GetNW2String(sessionKey(), "") == nick then
			local owner = e:GetNW2Entity(T.NW_SESSION_OWNER or "mrp_tuning.sessionowner")

			out[#out + 1] = {
				kind = "session", idx = idx, ent = e, name = e.PrintName or "Voiture",
				owner = IsValid(owner) and owner:Nick() or nil,
			}
		end
	end

	for _, c in ipairs(calls()) do
		if callIsMine(c) then out[#out + 1] = { kind = "call", call = c } end
	end

	return out
end

 
 
 





















local VIEW = {}

function VIEW:Init()
	self:SetFOV(30)
	self:SetMouseInputEnabled(false)

	 
	 
	self:SetAmbientLight(MRP.Mix(MRP.Brand.Ink, MRP.Brand.Paper, 0.38))
	self:SetDirectionalLight(BOX_TOP, MRP.Brand.Paper)
	self:SetDirectionalLight(BOX_FRONT, MRP.Mix(MRP.Brand.Paper, MRP.Brand.Peach, 0.3))

	self.m_yaw = math.random(0, 359)
	self.m_center = Vector(0, 0, 0)
	self.m_half = Vector(10, 10, 10)
	self.m_dist = 60
	self.m_missing = true
	self.m_icon = "box"
	self.m_fast = false
end

function VIEW:SetItem(def)
	self.m_icon = def and def.icon or (def and def.kind == "consumable" and "box" or "tool")

	local mdl = def and modelOf(def)

	if not isstring(mdl) or mdl == "" or not util.IsValidModel(mdl) then
		self.m_missing = true

		return
	end

	self:SetModel(mdl)

	local ent = self.Entity

	if not IsValid(ent) then
		self.m_missing = true

		return
	end

	self.m_missing = false

	local mn, mx = ent:GetRenderBounds()

	self.m_center = (mn + mx) * 0.5
	self.m_half = (mx - mn) * 0.5
	self.m_fitW = nil    
end

 
 
local VIEW_PITCH = 22

 
function VIEW:Fit(w, h)
	local half = self.m_half
	local ground = math.max(math.sqrt(half.x * half.x + half.y * half.y), 1)
	local pitch = math.rad(VIEW_PITCH)

	local tanH = math.tan(math.rad(self:GetFOV() * 0.5))
	local tanV = tanH * math.max(h, 1) / math.max(w, 1)
	local tall = half.z * math.cos(pitch) + ground * math.sin(pitch)

	 
	 
	self.m_dist = math.max(ground / tanH, tall / tanV) + ground * 0.3
	self.FarZ = math.max(4096, self.m_dist + ground * 4)
end

function VIEW:LayoutEntity(ent)
	local w, h = self:GetSize()

	if self.m_fitW ~= w or self.m_fitH ~= h then
		self.m_fitW, self.m_fitH = w, h
		self:Fit(w, h)
	end

	self.m_yaw = (self.m_yaw + FrameTime() * (self.m_fast and 50 or 16)) % 360

	self:SetCamPos(self.m_center - Angle(VIEW_PITCH, self.m_yaw, 0):Forward() * self.m_dist)
	self:SetLookAt(self.m_center)
	ent:SetAngles(angle_zero)
end

function VIEW:Paint(w, h)
	if self.m_missing then
		local size = math.min(w, h) * 0.42

		MRP.Draw.RoundedBox((w - size * 1.6) / 2, (h - size * 1.6) / 2, size * 1.6, size * 1.6,
			S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Accent, 30))
		MRP.Icon(self.m_icon, (w - size) / 2, (h - size) / 2, size, MRP.Color.Accent)

		return
	end

	local base = baseclass.Get("DModelPanel")

	if base and base.Paint then base.Paint(self, w, h) end
end

vgui.Register("MRPTuningTabletView", VIEW, "DModelPanel")

 
 
 






local ROW = {}

function ROW:Init()
	self.m_buttons = {}
	self.m_icon = "box"
	self.m_title = ""
	self.m_sub = nil
	self.m_badge = nil
	self.m_progress = nil
	self.m_tint = nil

	self:SetTall(S(G.Row))
end

 
 
 
function ROW:Setup(def)
	self.m_iconCol = def.iconColor
	self.m_icon = def.icon or "box"
	self.m_title = tostring(def.title or "")
	self.m_sub = def.sub
	self.m_badge = def.badge
	self.m_progress = def.progress
	self.m_progressLabel = def.progressLabel
	self.m_tint = def.tint
	self.m_grad = def.grad

	self:SetTall(S(def.progress ~= nil and G.RowBar or G.Row))

	return self
end

 
function ROW:AddButton(label, icon, variant, fn, tip)
	local b = vgui.Create("MRPButton", self)
	b:SetLabel(label)
	b:SetIcon(icon)
	b:SetVariant(variant or "secondary")
	b:SetButtonSize("sm")
	compact(b)
	b.DoClick = function()
		MRP.Play("Click")
		fn()
	end

	if tip then b:MRPTooltip(tip) end

	self.m_buttons[#self.m_buttons + 1] = b

	return b
end

function ROW:PerformLayout(w, h)
	local pad = S(MRP.Space.XS)
	local x = w - pad

	 
	 
	for _, b in ipairs(self.m_buttons) do
		x = x - b:GetWide()
		b:SetPos(x, self.m_progress ~= nil and pad or (h - b:GetTall()) / 2)
		x = x - S(MRP.Space.XS)
	end

	self.m_textRight = x
end

function ROW:Paint(w, h)
	local pad = S(MRP.Space.XS)
	local r = S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
	MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Color.BorderSoft)

	local tile = S(G.RowIcon)
	local tx0 = S(MRP.Space.SM)
	local ty = (h - tile) / 2

	if self.m_progress ~= nil then ty = S(MRP.Space.SM) end

	if self.m_grad then
		MRP.Draw.GradientRounded(tx0, ty, tile, tile, S(MRP.Radius.SM), self.m_grad, 20)
		MRP.Icon(self.m_icon, tx0 + tile * 0.2, ty + tile * 0.2, tile * 0.6, MRP.Color.White)
	else
		local col = self.m_iconCol or MRP.Color.Accent

		MRP.Draw.RoundedBox(tx0, ty, tile, tile, S(MRP.Radius.SM), MRP.Alpha(col, 40))
		MRP.Icon(self.m_icon, tx0 + tile * 0.2, ty + tile * 0.2, tile * 0.6, col)
	end

	local tx = tx0 + tile + S(MRP.Space.SM)
	local right = (self.m_textRight or (w - pad)) - S(MRP.Space.XS)
	local textW = math.max(S(30), right - tx)
	local twoLines = self.m_sub ~= nil or self.m_badge ~= nil
	local top = self.m_progress ~= nil and S(MRP.Space.XS) or (h / 2 - S(twoLines and 20 or 10))

	MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font.SmallStrong, textW), MRP.Font.SmallStrong,
		tx, top, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local subY = top + S(20)
	local subX = tx

	 
	 
	if self.m_badge then
		local variant = self.m_badge.variant or "neutral"
		local fg = ({ success = MRP.Color.Success, warning = MRP.Color.Warning, danger = MRP.Color.Danger,
			info = MRP.Color.Info, brand = MRP.Color.Accent })[variant] or MRP.Color.TextSoft
		local bg = ({ success = MRP.Color.SuccessSoft, warning = MRP.Color.WarningSoft, danger = MRP.Color.DangerSoft,
			info = MRP.Color.InfoSoft, brand = MRP.Color.PrimarySoft })[variant] or MRP.Color.ControlBg
		local text = MRP.Truncate(tostring(self.m_badge.text or ""), MRP.Font.Micro, math.max(S(30), right - subX - S(10)))
		local bw = MRP.TextWidth(text, MRP.Font.Micro) + S(10)
		local bh = S(18)

		MRP.Draw.RoundedBox(subX, subY + S(1), bw, bh, S(MRP.Radius.XS), bg)
		MRP.Draw.Text(text, MRP.Font.Micro, subX + bw / 2, subY + S(1) + bh / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		subX = subX + bw + S(MRP.Space.XS)
	end

	if self.m_sub and self.m_sub ~= "" and right - subX > S(20) then
		MRP.Draw.Text(MRP.Truncate(tostring(self.m_sub), MRP.Font.Caption, right - subX),
			MRP.Font.Caption, subX, subY, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	if self.m_progress ~= nil then
		local frac = self.m_progress

		if isfunction(frac) then frac = frac() end

		frac = math.Clamp(tonumber(frac) or 0, 0, 1)

		 
		local barH = S(4)
		local by = h - S(MRP.Space.SM) - barH / 2
		local label = ("%d %%"):format(math.floor(frac * 100))

		if self.m_progressLabel and self.m_progressLabel ~= "" then
			label = ("%s  %s"):format(self.m_progressLabel, label)
		end

		local lw = math.min(MRP.TextWidth(label, MRP.Font.Micro), math.floor((w - tx) * 0.5))
		local bw = math.max(S(40), w - S(MRP.Space.SM) - lw - S(MRP.Space.SM) - tx)

		MRP.Draw.RoundedBox(tx, by - barH / 2, bw, barH, MRP.Radius.Pill, MRP.Color.ControlBg)

		if frac * bw >= barH then
			MRP.Draw.RoundedBox(tx, by - barH / 2, frac * bw, barH, MRP.Radius.Pill, self.m_tint or MRP.Color.Accent)
		end

		MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Micro, lw), MRP.Font.Micro, tx + bw + S(MRP.Space.SM), by,
			MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPTuningTabletRow", ROW, "EditablePanel")

 

local function scrollIn(parent)
	local list = vgui.Create("MRPScrollPanel", parent)
	list:Dock(FILL)

	return list, list:GetCanvas()
end

local function section(canvas, text, first)
	local l = vgui.Create("MRPLabel", canvas)
	l:Dock(TOP)
	l:SetRole("Label")
	l:SetColor(MRP.Color.TextMuted)
	l:SetText(text)
	l:DockMargin(0, first and 0 or S(MRP.Space.SM), 0, S(MRP.Space.XXS))

	return l
end

 
local function note(canvas, text)
	local l = vgui.Create("MRPLabel", canvas)
	l:Dock(TOP)
	l:SetRole("Caption")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	l:DockMargin(0, 0, 0, S(MRP.Space.XS))

	return l
end

local function row(canvas)
	local r = vgui.Create("MRPTuningTabletRow", canvas)
	r:Dock(TOP)
	r:DockMargin(0, 0, 0, S(G.Gap))

	return r
end






local EMPTY = {}

function EMPTY:Setup(icon, title, text)
	self.m_icon, self.m_title, self.m_text = icon or "box", tostring(title or ""), tostring(text or "")
	self.m_wrapW = nil
	self:InvalidateLayout()

	return self
end

function EMPTY:PerformLayout(w)
	local tw = math.min(w - S(MRP.Space.LG) * 2, S(400))

	if self.m_wrapW ~= tw then
		self.m_wrapW = tw
		self.m_lines = self.m_text ~= "" and MRP.WrapText(self.m_text, MRP.Font.Caption, tw) or {}
	end

	local tall = S(MRP.Space.LG) + S(32) + S(MRP.Space.SM) + S(22) + #self.m_lines * S(20) + S(MRP.Space.LG)

	if self:GetTall() ~= tall then self:SetTall(tall) end
end

function EMPTY:Paint(w, h)
	local size = S(32)
	local y = S(MRP.Space.LG)

	MRP.Draw.RoundedBox((w - size) / 2, y, size, size, S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Accent, 40))
	MRP.Icon(self.m_icon, (w - size) / 2 + size * 0.22, y + size * 0.22, size * 0.56, MRP.Color.Accent)
	y = y + size + S(MRP.Space.SM)

	MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font.SmallStrong, w - S(MRP.Space.SM) * 2), MRP.Font.SmallStrong,
		w / 2, y, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	y = y + S(22)

	for _, line in ipairs(self.m_lines or {}) do
		MRP.Draw.Text(line, MRP.Font.Caption, w / 2, y, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		y = y + S(20)
	end
end

vgui.Register("MRPTuningTabletEmpty", EMPTY, "Panel")

local function empty(canvas, icon, title, text)
	local e = vgui.Create("MRPTuningTabletEmpty", canvas)
	e:Dock(TOP)
	e:Setup(icon, title, text)

	return e
end







local SLOT = {}

function SLOT:Setup(icon, title, text)
	self.m_icon, self.m_title, self.m_text = icon or "box", tostring(title or ""), text and tostring(text)
	self:SetTall(S(G.Row))

	return self
end

function SLOT:Paint(w, h)
	local pad = S(MRP.Space.SM)
	local tile = S(G.RowIcon)

	MRP.Draw.Dashed(0, 0, w, h, S(MRP.Radius.MD))
	MRP.Draw.IconTile(self.m_icon, pad, (h - tile) / 2, tile, true)

	local x = pad + tile + pad
	local room = w - pad - x

	if self.m_text then
		MRP.Draw.Text(MRP.Truncate(MRP.Upper(self.m_title), MRP.Font.Micro, room), MRP.Font.Micro,
			x, h / 2 - S(8), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(self.m_text, MRP.Font.Caption, room), MRP.Font.Caption,
			x, h / 2 + S(9), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.Text(MRP.Truncate(MRP.Upper(self.m_title), MRP.Font.Micro, room), MRP.Font.Micro,
			x, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPTuningTabletSlot", SLOT, "Panel")

local function placeholder(canvas, icon, title, text)
	local p = vgui.Create("MRPTuningTabletSlot", canvas)
	p:Dock(TOP)
	p:DockMargin(0, 0, 0, S(G.Gap))
	p:Setup(icon, title, text)

	return p
end

 
local function actionBar(parent)
	local bar = vgui.Create("EditablePanel", parent)
	bar:Dock(TOP)
	bar:SetTall(S(G.Btn))
	bar:DockMargin(0, 0, 0, S(MRP.Space.XS))

	bar.Add = function(_, label, icon, fn, variant)
		local b = vgui.Create("MRPButton", bar)
		b:SetLabel(label)
		b:SetIcon(icon)
		b:SetVariant(variant or "secondary")
		b:SetButtonSize("sm")
		compact(b)
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(MRP.Space.XS), 0)
		b.DoClick = function()
			MRP.Play("Click")
			fn(b)
		end

		return b
	end

	return bar
end

 
 
local function changed(panel, sig)
	if panel.m_sig == sig then return false end

	panel.m_sig = sig

	return true
end

 
 
 

local tablet             
local lastApp = "home"   
local lastToggle = 0     
local lockUntil = 0      
local pending            
local waitRelease = false   
local returnTo           

local close, open

 
local function leaveThen(fn)
	close(true)

	if fn then fn() end
end

 
local function placeThen(app, fn)
	returnTo = { app = app, untilT = RealTime() + RETURN_LIFE }

	leaveThen(fn)

	 
	 
	if not placing() then
		returnTo = nil

		open(app)
	end
end

 
 
 

local APPS = {}
local APP_BY_ID = {}

local function app(def)
	APPS[#APPS + 1] = def
	APP_BY_ID[def.id] = def
end

 

app({
	id = "atelier", label = "Atelier", icon = "tool",
	subtitle = "Les voitures autour de vous",

	build = function(view)
		local bar = actionBar(view)

		bar:Add("Voiture visée", "target", function()
			leaveThen(function() T.OpenBenchOn() end)
		end)

		local _, canvas = scrollIn(view)

		view.Refresh = function()
			local list = T.Nearby and T.Nearby.list or {}

			if not changed(view, util.TableToJSON(list) or "") then return end

			canvas:Clear()

			if #list == 0 then
				empty(canvas, "tool", "Aucune voiture à proximité",
					"Rapprochez-vous de la voiture d'un client, sortie du concessionnaire.")

				return
			end

			 
			 
			 
			for _, car in ipairs(list) do
				local idx = car.idx
				local order = car.order
				local rarity = order and (order.rarity or 1)
				local m = math.floor((tonumber(car.dist) or 0) * 0.0254 + 0.5)
				local who = car.mine and "Votre voiture" or ("À %s"):format(car.owner or "?")
				local line = row(canvas)
				local label

				if order then
					label = order.label or ""

					if not order.mine then label = label .. " (un autre mécanicien)" end
				end

				line:Setup({
					icon = order and T.SlotIcon and T.SlotIcon(order.slot) or "tool",
					grad = rarity and MRP.Grad.Rarity[rarity] or nil,
					title = car.name or "Voiture",
					sub = ("%s, à %d m"):format(who, m),
					 
					badge = car.why and { text = car.why, variant = "warning" } or nil,
					progress = order and math.Clamp(tonumber(order.progress) or 0, 0, 1) or nil,
					progressLabel = label,
					tint = rarity and MRP.Color.Rarity and MRP.Color.Rarity[rarity] or nil,
				})

				local bench = line:AddButton(order and order.mine and "Voir l'atelier" or "Atelier", "tool", "secondary",
					function() leaveThen(function() T.OpenBenchOn(idx) end) end)

				bench:SetEnabled(car.why == nil)

				if T.StudioByCar and T.StudioByCar() and T.OpenStudioOn then
					local studio = line:AddButton("Studio", "palette", "secondary",
						function() leaveThen(function() T.OpenStudioOn(idx) end) end,
						"Composer la carrosserie avec le client, en direct")

					studio:SetEnabled(car.why == nil)
				end
			end
		end

		view.Think = function()
			if CurTime() - (T.Nearby.asked or 0) > 2 then T.AskNearby() end
		end

		hook.Add("MRP_Tuning.Nearby", view, function() view:Refresh() end)

		view:Refresh()
		T.AskNearby()
	end,
})

 







local CARD = {}

function CARD:Init()
	self:SetText("")
	self.m_id = nil

	self.View = vgui.Create("MRPTuningTabletView", self)
end

function CARD:SetItem(def)
	self.m_id = def.id
	self.m_def = def
	self.View:SetItem(def)
end

function CARD:PerformLayout(w, h)
	local pad = S(MRP.Space.XXS)

	self.View:SetPos(pad, pad)
	self.View:SetSize(w - pad * 2, S(G.CardView))
end

function CARD:Think()
	self.View.m_fast = self:IsHovered() or self.m_selected
end

function CARD:Paint(w, h)
	local def = self.m_def or {}
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.MD)
	local pad = S(MRP.Space.XS)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Elevated, MRP.Color.SurfaceHover, hover))
	MRP.Draw.Outline(0, 0, w, h, r, S(self.m_selected and MRP.Stroke.Thin or MRP.Stroke.Hair),
		self.m_selected and MRP.Color.Primary or MRP.Color.BorderSoft)

	local y = S(G.CardView) + S(MRP.Space.XXS) + S(MRP.Space.XS)
	local ok = buyState(def.id)

	MRP.Draw.Text(MRP.Truncate(def.name or "?", MRP.Font.SmallStrong, w - pad * 2), MRP.Font.SmallStrong,
		pad, y, ok and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local line = money(priceOf(def.id))
	local max = maxOf(def.id)

	if def.kind == "entity" and max > 0 then
		line = ("%s - %d/%d"):format(line, ownedOf(def.id), max)
	elseif def.kind == "consumable" then
		line = max > 0 and ("%s - %d/%d"):format(line, consumableOf(def.id), max)
			or ("%s - %d"):format(line, consumableOf(def.id))
	end

	MRP.Draw.Text(MRP.Truncate(line, MRP.Font.Micro, w - pad * 2), MRP.Font.Micro, pad, y + S(19),
		MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if not ok then
		local ic = S(13)

		MRP.Icon("lock", w - pad - ic, pad, ic, MRP.Color.TextMuted)
	end
end

vgui.Register("MRPTuningStoreCard", CARD, "DButton")

 
local DETAIL = {}

function DETAIL:Init()
	self.m_id = nil

	self.View = vgui.Create("MRPTuningTabletView", self)
	self.View.m_fast = false

	self.Buy = vgui.Create("MRPButton", self)
	self.Buy:SetLabel("Acheter")
	self.Buy:SetIcon("wallet")
	self.Buy:SetButtonSize("sm")
	self.Buy:SetTall(S(G.Btn + 2))
	self.Buy.DoClick = function()
		local id = self.m_id
		local def = id and itemDef(id)
		if not def then return end

		if not buyState(id) then return MRP.Play("Warning") end

		MRP.Play("Click")

		if def.kind == "entity" then
			 
			 
			placeThen("store", function() T.GarageBuy(id) end)
		else
			T.GarageBuy(id)
		end
	end
end

function DETAIL:SetItem(id)
	self.m_id = id

	local def = id and itemDef(id)

	if def then self.View:SetItem(def) end

	self:InvalidateLayout()
end

function DETAIL:PerformLayout(w, h)
	local pad = S(MRP.Space.XS)

	self.View:SetPos(pad, pad)
	self.View:SetSize(w - pad * 2, math.floor(h * 0.3))

	self.Buy:SetWide(w - pad * 2)
	self.Buy:SetPos(pad, h - pad - self.Buy:GetTall())
end

function DETAIL:Think()
	local id = self.m_id
	local ok, why = false, nil

	if id then ok, why = buyState(id) end

	self.Buy:SetEnabled(ok)
	self.m_why = why

	local def = id and itemDef(id)
	local label = def and def.kind == "entity" and "Acheter et poser" or "Acheter"

	if self.Buy:GetLabel() ~= label then self.Buy:SetLabel(label) end
end

function DETAIL:Paint(w, h)
	local r = S(MRP.Radius.MD)
	local pad = S(MRP.Space.SM)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Color.BorderSoft)

	local id = self.m_id
	local def = id and itemDef(id)

	if not def then
		MRP.Draw.Text("Choisissez un article", MRP.Font.Caption, w / 2, h / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	local tw = w - pad * 2
	local y = S(MRP.Space.XS) + math.floor(h * 0.3) + S(MRP.Space.XS)

	MRP.Draw.Text(MRP.Truncate(def.name or "?", MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, pad, y,
		MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	y = y + S(25)

	 
	local facts = { { "Prix", money(priceOf(id)) } }
	local max = maxOf(id)

	if def.kind == "entity" then
		if max > 0 then
			facts[#facts + 1] = { "Posés", ("%d / %d"):format(ownedOf(id), max) }
		end

		facts[#facts + 1] = { "Revente", ("%d %% (%s)"):format(math.floor(resaleRate() * 100 + 0.5), money(resaleOf(id))) }
	else
		facts[#facts + 1] = { "En stock", max > 0 and ("%d / %d"):format(consumableOf(id), max) or tostring(consumableOf(id)) }
	end

	for _, f in ipairs(facts) do
		MRP.Draw.Text(f[1], MRP.Font.Caption, pad, y, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.Text(f[2], MRP.Font.Micro, w - pad, y, MRP.Color.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		y = y + S(20)
	end

	y = y + S(MRP.Space.XXS)

	 
	 
	local bottom = self.Buy:GetY() - S(MRP.Space.XS) - (self.m_why and S(20) or 0)
	local lineH = S(19)

	if def.help and def.help ~= "" then
		if self.m_wrapW ~= tw or self.m_wrapText ~= def.help then
			self.m_wrapW, self.m_wrapText = tw, def.help
			self.m_lines = MRP.WrapText(def.help, MRP.Font.Caption, tw)
		end

		for _, line in ipairs(self.m_lines or {}) do
			if y + lineH > bottom then break end

			MRP.Draw.Text(line, MRP.Font.Caption, pad, y, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + lineH
		end
	end

	if self.m_why then
		MRP.Draw.Text(self.m_why, MRP.Font.Micro, w / 2, self.Buy:GetY() - S(MRP.Space.XS),
			MRP.Color.Warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

vgui.Register("MRPTuningStoreDetail", DETAIL, "EditablePanel")

 
local CHIPS = {}

function CHIPS:Init()
	self.m_items = {}
	self.m_active = nil
	self:SetTall(S(G.Chips))
end

function CHIPS:SetChoices(list, active)
	self.m_items = list
	self.m_active = active
	self.m_geo = nil
end

function CHIPS:Geometry()
	local geo, x = {}, 0
	local gap = S(MRP.Space.XS)

	for i, c in ipairs(self.m_items) do
		local w = MRP.TextWidth(c.name, MRP.Font.Micro) + S(18)

		geo[i] = { x = x, w = w }
		x = x + w + gap
	end

	return geo
end

function CHIPS:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx = self:CursorPos()

	for i, g in ipairs(self:Geometry()) do
		if mx >= g.x and mx < g.x + g.w then
			local c = self.m_items[i]

			if c and c.id ~= self.m_active then
				MRP.Play("Tab")
				self.m_active = c.id

				if self.OnPick then self:OnPick(c.id) end
			end

			return
		end
	end
end

function CHIPS:Paint(w, h)
	local mx, my = self:CursorPos()
	local inside = self:IsHovered() and my >= 0 and my <= h

	for i, g in ipairs(self:Geometry()) do
		local c = self.m_items[i]
		local active = c.id == self.m_active
		local hover = inside and mx >= g.x and mx < g.x + g.w

		local bg = active and MRP.Color.PrimarySoft or (hover and MRP.Color.ControlBgHover or MRP.Color.ControlBg)
		local fg = active and MRP.Color.Accent or (hover and MRP.Color.Text or MRP.Color.TextSoft)

		MRP.Draw.RoundedBox(g.x, 0, g.w, h, S(MRP.Radius.SM), bg)
		MRP.Draw.Text(c.name, MRP.Font.Micro, g.x + g.w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPTuningTabletChips", CHIPS, "Panel")

local storeCategory = "*"    
local storeChoice            

app({
	id = "store", label = "Magasin", icon = "bag",
	subtitle = "Le matériel du garage",

	build = function(view)
		local chips = vgui.Create("MRPTuningTabletChips", view)
		chips:Dock(TOP)
		chips:DockMargin(0, 0, 0, S(MRP.Space.XS))

		local detail = vgui.Create("MRPTuningStoreDetail", view)
		detail:Dock(RIGHT)
		detail:DockMargin(S(MRP.Space.XS), 0, 0, 0)

		view.PerformLayout = function(_, w)
			local dw = math.floor(w * G.Detail)

			if detail:GetWide() ~= dw then detail:SetWide(dw) end
		end

		local _, canvas = scrollIn(view)

		local grid = vgui.Create("MRPGrid", canvas)
		grid:Dock(TOP)
		grid:SetColumns(3)
		grid:SetGap(G.Gap)

		local cards = {}

		local function select(id)
			storeChoice = id
			detail:SetItem(id)

			for _, c in ipairs(cards) do c.m_selected = c.m_id == id end
		end

		local function fill()
			grid:Clear()
			cards = {}

			if IsValid(view.m_empty) then view.m_empty:Remove() end

			local first, keep

			for _, def in ipairs(garageItems()) do
				if storeCategory == "*" or def.category == storeCategory then
					local card = vgui.Create("MRPTuningStoreCard", grid)
					card:SetTall(S(G.Card))
					card:SetItem(def)
					card.DoClick = function()
						MRP.Play("Click")
						select(def.id)
					end

					cards[#cards + 1] = card
					first = first or def.id

					if def.id == storeChoice then keep = def.id end
				end
			end

			grid:InvalidateLayout()

			if #cards == 0 then
				view.m_empty = empty(canvas, "bag", "Rien dans ce rayon", "Le catalogue du garage arrive avec le métier.")
			end

			select(keep or first)
		end

		view.Refresh = function()
			local cats = garageCategories()
			local choices = { { id = "*", name = "Tout" } }

			for _, c in ipairs(cats) do choices[#choices + 1] = c end

			local valid = storeCategory == "*"

			for _, c in ipairs(cats) do
				if c.id == storeCategory then valid = true end
			end

			if not valid then storeCategory = "*" end

			chips:SetChoices(choices, storeCategory)

			local ids = {}

			for _, def in ipairs(garageItems()) do ids[#ids + 1] = tostring(def.id) end

			 
			 
			if changed(view, storeCategory .. "|" .. table.concat(ids, ",")) then fill() end
		end

		chips.OnPick = function(_, id)
			storeCategory = id
			view:Refresh()
		end

		hook.Add("MRP_Tuning.Garage", view, function() view:Refresh() end)

		view:Refresh()
	end,
})

 

local function confirmSell(name, amount, fn)
	MRP.Confirm("Revendre", ("Revendre « %s » pour %s ? L'objet est perdu."):format(name, money(amount)), fn, {
		confirmLabel = "Revendre",
		variant = "danger",
	})
end

local function itemName(id)
	local def = itemDef(id)

	return def and def.name or tostring(id)
end

app({
	id = "objects", label = "Mes objets", icon = "inventory",
	subtitle = "Posé, rangé dans la tablette, consommables",

	build = function(view)
		local _, canvas = scrollIn(view)

		local function placedRows()
			local out = {}

			for _, r in ipairs(garage().placed or {}) do
				if istable(r) and IsValid(r.ent) then out[#out + 1] = r end
			end

			return out
		end

		view.Refresh = function()
			local placed = placedRows()
			local parts = {}

			for _, r in ipairs(placed) do parts[#parts + 1] = r.id .. "@" .. r.ent:EntIndex() end

			parts[#parts + 1] = util.TableToJSON(garage().stored or {}) or ""
			parts[#parts + 1] = util.TableToJSON(garage().consumables or {}) or ""
			parts[#parts + 1] = tostring(#garageItems())

			if not changed(view, table.concat(parts, "|")) then return end

			canvas:Clear()

			 
			section(canvas, "Posé dans le garage", true)

			if #placed == 0 then
				placeholder(canvas, "pin", "Rien de posé", "Le matériel acheté se pose depuis le magasin")
			end

			for _, r in ipairs(placed) do
				local ent, id = r.ent, r.id
				local line = row(canvas)
				local value = resaleOf(id)

				local def = itemDef(id)

				line:Setup({ icon = def and def.icon or "tool", title = itemName(id), sub = "" })

				 
				 
				line.Think = function(s)
					local m = IsValid(ent) and meters(ent:GetPos())

					s.m_sub = m and ("à %d m"):format(m) or "hors de portée"
				end

				line:AddButton(("Revendre  +%s"):format(money(value)), "money", "ghost", function()
					confirmSell(itemName(id), value, function()
						if IsValid(ent) and isfunction(T.GarageSell) then T.GarageSell(ent) end
					end)
				end)

				line:AddButton("Ranger", "inventory", "secondary", function()
					if IsValid(ent) and isfunction(T.GarageStore) then T.GarageStore(ent) end
				end, "Retour gratuit dans la tablette, sans perte")
			end

			 
			section(canvas, "Rangé dans la tablette")

			local anyStored = false

			for _, def in ipairs(garageItems()) do
				local n = def.kind == "entity" and storedOf(def.id) or 0

				if n > 0 then
					anyStored = true

					local id = def.id
					local value = resaleOf(id)
					local line = row(canvas)

					line:Setup({
						icon = def.icon or "inventory",
						title = n > 1 and ("%s  ×%d"):format(def.name or id, n) or (def.name or id),
						sub = "Prêt à reposer",
					})

					line:AddButton(("Revendre  +%s"):format(money(value)), "money", "ghost", function()
						confirmSell(def.name or id, value, function()
							if isfunction(T.GarageSell) then T.GarageSell(id) end
						end)
					end)

					line:AddButton("Reposer", "pin", "secondary", function()
						if not isfunction(T.GaragePlaceStored) then return end

						placeThen("objects", function() T.GaragePlaceStored(id) end)
					end)
				end
			end

			if not anyStored then
				placeholder(canvas, "inventory", "Rien de rangé", "« Ranger » un objet posé le remet ici, gratuitement")
			end

			 
			local consumables = {}

			for _, def in ipairs(garageItems()) do
				if def.kind == "consumable" then consumables[#consumables + 1] = def end
			end

			if #consumables > 0 then section(canvas, "Consommables") end

			for _, def in ipairs(consumables) do
				local id = def.id
				local n = consumableOf(id)
				local line = row(canvas)

				line:Setup({
					icon = def.icon or "box",
					title = def.name or id,
					sub = def.help,
					badge = { text = ("× %d"):format(n), variant = n > 0 and "success" or "warning" },
				})

				line:AddButton(("Acheter  %s"):format(money(priceOf(id))), "plus", "secondary", function()
					if isfunction(T.GarageBuy) then T.GarageBuy(id) end
				end)
			end

			if #garageItems() == 0 then
				empty(canvas, "inventory", "Le garage est vide", "Le catalogue du garage n'est pas encore arrivé.")
			end
		end

		hook.Add("MRP_Tuning.Garage", view, function() view:Refresh() end)

		 
		 
		view.Think = function()
			if RealTime() < (view.m_nextCheck or 0) then return end

			view.m_nextCheck = RealTime() + 1
			view:Refresh()
		end

		view:Refresh()
	end,
})

 

app({
	id = "jobs", label = "Interventions", icon = "gauge",
	subtitle = "Devis, travaux, cabine de peinture et dépannages en cours",

	build = function(view)
		local _, canvas = scrollIn(view)

		view.Refresh = function()
			local jobs = myJobs()
			local parts = {}

			for _, j in ipairs(jobs) do
				parts[#parts + 1] = table.concat({ j.kind, tostring(j.idx or ""), tostring(j.label or ""),
					tostring(j.owner or ""), j.call and tostring(j.call.id) or "" }, ":")
			end

			if not changed(view, table.concat(parts, "|")) then return end

			canvas:Clear()

			if #jobs == 0 then
				empty(canvas, "gauge", "Rien en cours",
					"Ouvrez l'atelier sur la voiture d'un client : le devis accepté devient une intervention, suivie ici.")

				return
			end

			for _, j in ipairs(jobs) do
				local line = row(canvas)

				if j.kind == "request" then
					local r = j.req
					local n = #(r.lines or {})

					line:Setup({
						icon = "message",
						title = "Demande de devis",
						sub = ("%s - %s - %d ligne%s - %s"):format(r.client or "Client", r.car or "Voiture", n, n > 1 and "s" or "",
							T.Money(tonumber(r.total) or 0)),
						badge = { text = "À traiter", variant = "info" },
					})

					line:AddButton("Détail", "menu", "secondary", function()
						if T.RequestDetail then T.RequestDetail(r) end
					end)

					line:AddButton("Clore", "close", "ghost", function()
						net.Start("mrp_tuning.RequestClose")
							net.WriteUInt(tonumber(r.id) or 0, 32)
						net.SendToServer()
					end)

				elseif j.kind == "order" then
					local ent, idx = j.ent, j.idx
					local rarity = tonumber(j.rarity) or 1

					line:Setup({
						icon = T.SlotIcon and T.SlotIcon(j.slot) or "tool",
						grad = MRP.Grad.Rarity[rarity],
						title = j.label or "Intervention",
						sub = (j.owner and ("%s - %s"):format(j.name or "Voiture", j.owner)) or j.name,
						badge = { text = "En cours", variant = "brand" },
						 
						progress = function()
							if IsValid(ent) and NW.Progress then return ent:GetNW2Float(NW.Progress, j.progress or 0) end

							return j.progress or 0
						end,
					})

					line:AddButton("Atelier", "tool", "secondary", function()
						leaveThen(function() T.OpenBenchOn(idx) end)
					end)

					 
					 
					if isfunction(T.GarageUseKit) and NW.Repair and IsValid(ent) and ent:GetNW2Bool(NW.Repair, false) then
						local kit = line:AddButton("Kit rapide", "medkit", "secondary", function()
							if IsValid(ent) then T.GarageUseKit(ent) end
						end, "Termine d'un coup le plus long poste de la réparation")

						kit.Think = function(b)
							local n = consumableOf("repairkit")

							b:SetEnabled(n > 0)

							local label = ("Kit rapide  ×%d"):format(n)

							if b:GetLabel() ~= label then
								b:SetLabel(label)
								compact(b)
								line:InvalidateLayout()
							end
						end
					end

				elseif j.kind == "quote" then
					local born, left = j.at, j.left

					line:Setup({
						icon = "wallet",
						title = j.label or "Devis",
						sub = (j.owner and ("%s - %s"):format(j.name or "Voiture", j.owner)) or j.name,
						badge = { text = "Devis envoyé", variant = "warning" },
					})

					if left then
						line.Think = function(s)
							local rest = math.max(0, math.floor(left - (CurTime() - born)))

							s.m_sub = ("%s - réponse attendue, %d s"):format(j.name or "Voiture", rest)
						end
					end

				elseif j.kind == "session" then
					local idx = j.idx

					line:Setup({
						icon = "palette",
						title = "Cabine de peinture partagée",
						sub = (j.owner and ("%s - %s"):format(j.name or "Voiture", j.owner)) or j.name,
						badge = { text = "Ouvert", variant = "info" },
					})

					if T.StudioByCar and T.StudioByCar() then
						line:AddButton("Reprendre", "palette", "secondary", function()
							leaveThen(function() T.OpenStudioOn(idx) end)
						end)
					end

				elseif j.kind == "call" then
					local c = j.call

					local reason = isstring(c.reason) and c.reason ~= "" and c.reason or "Dépannage"

					line:Setup({
						icon = "phone",
						title = reason,
						sub = nil,
						badge = { text = "Pris", variant = "success" },
					})

					line.Think = function(s)
						local m = isfunction(T.CallDistance) and tonumber(T.CallDistance(c)) or meters(c.pos)
						local place = isstring(c.place) and c.place ~= "" and c.place or nil

						s.m_sub = m and (place and ("%s, à %d m"):format(place, math.floor(m)) or ("à %d m"):format(math.floor(m)))
							or place
					end

					if isfunction(T.CallWaypoint) then
						line:AddButton("Repère", "pin", "secondary", function() T.CallWaypoint(c.id) end)
					end
				end
			end
		end

		hook.Add("MRP_Tuning.Nearby", view, function() view:Refresh() end)
		hook.Add("MRP_Tuning.Calls", view, function() view:Refresh() end)
		hook.Add("MRP_Tuning.Requests", view, function() view:Refresh() end)

		 
		if T.AskRequests then T.AskRequests() end

		view.Think = function()
			if CurTime() - (T.Nearby.asked or 0) > 2 then T.AskNearby() end

			if RealTime() >= (view.m_nextCheck or 0) then
				view.m_nextCheck = RealTime() + 1
				view:Refresh()
			end
		end

		view:Refresh()
		T.AskNearby()
	end,
})

 

app({
	id = "calls", label = "Appels", icon = "phone",
	subtitle = "Les joueurs qui demandent un dépanneur",
	tower = true,

	build = function(view)
		local _, canvas = scrollIn(view)

		view.Refresh = function()
			local list = {}

			for _, c in ipairs(calls()) do
				if istable(c) and c.id ~= nil then list[#list + 1] = c end
			end

			 
			 
			local function rank(c)
				if callIsMine(c) then return 0 end
				if c.status == "open" then return 1 end

				return 2
			end

			table.sort(list, function(a, b)
				local ra, rb = rank(a), rank(b)
				if ra ~= rb then return ra < rb end

				return (tonumber(a.at) or 0) > (tonumber(b.at) or 0)
			end)

			local parts = {}

			for _, c in ipairs(list) do
				parts[#parts + 1] = table.concat({ tostring(c.id), tostring(c.status), tostring(takerName(c) or ""),
					tostring(callIsMine(c)) }, ":")
			end

			if not changed(view, table.concat(parts, "|")) then return end

			canvas:Clear()

			if #list == 0 then
				empty(canvas, "phone", "Aucun appel",
					"Les joueurs appellent un mécanicien depuis leur barre {touche:+menu_context} : l'appel arrive ici, avec la position.")

				return
			end

			for _, c in ipairs(list) do
				local line = row(canvas)
				local mine = callIsMine(c)
				local badge

				if mine then
					badge = { text = "Pris par vous", variant = "success" }
				elseif c.status == "open" then
					badge = { text = "En attente", variant = "warning" }
				else
					 
					local who = takerName(c)

					who = who and (who:sub(1, 1):lower() .. who:sub(2)) or "un autre"
					badge = { text = ("Pris par %s"):format(who), variant = "neutral" }
				end

				 
				local reason = isstring(c.reason) and c.reason ~= "" and c.reason or "Dépannage"

				line:Setup({ icon = "phone", title = reason, badge = badge })

				 
				 
				line.Think = function(s)
					local bits = {}

					if isstring(c.caller) and c.caller ~= "" then bits[#bits + 1] = c.caller end
					if isstring(c.place) and c.place ~= "" then bits[#bits + 1] = c.place end
					if isstring(c.car) and c.car ~= "" then bits[#bits + 1] = c.car end

					local m = isfunction(T.CallDistance) and tonumber(T.CallDistance(c)) or meters(c.pos)

					if m then bits[#bits + 1] = ("à %d m"):format(math.floor(m)) end

					local a = isfunction(T.CallAgeText) and T.CallAgeText(c) or ago(c.at)

					if isstring(a) and a ~= "" then bits[#bits + 1] = a end

					s.m_sub = #bits > 0 and table.concat(bits, " - ") or nil
				end

				if mine then
					if isfunction(T.CallClose) then
						line:AddButton("Clore", "check", "secondary", function() T.CallClose(c.id) end,
							"Le dépannage est fini")
					end

					if isfunction(T.CallWaypoint) then
						line:AddButton("Repère", "pin", "secondary", function() T.CallWaypoint(c.id) end,
							"Afficher la position de l'appel")
					end
				elseif c.status == "open" and isfunction(T.CallTake) then
					line:AddButton("Prendre", "check", "success", function() T.CallTake(c.id) end,
						"Vous prenez l'appel : le joueur est prévenu")
				end
			end
		end

		hook.Add("MRP_Tuning.Calls", view, function() view:Refresh() end)

		view:Refresh()
	end,
})

 











local HIST = {}

function HIST:Init()
	self.m_entry = nil
	self.m_header = false
	self.m_odd = false
	self.m_ago = ""
	self.m_next = 0

	self:SetTall(S(G.HistRow))
end

function HIST:Setup(entry, odd)
	self.m_entry = entry
	self.m_odd = odd
	self.m_amount = entry and (entry.montant > 0 and ("+ %s"):format(money(entry.montant)) or "-") or nil
	self.m_cutW = nil

	return self
end

function HIST:SetHeader()
	self.m_header = true
	self:SetTall(S(22))

	return self
end

 
function HIST:Columns(w)
	local pad = S(MRP.Space.SM)
	local xWho = pad + math.floor(w * 0.19)
	local xWork = xWho + math.floor(w * 0.25)
	local xAmount = w - pad

	return pad, xWho, xWork, math.max(S(30), xAmount - S(96) - xWork), xAmount
end

function HIST:PerformLayout(w)
	if self.m_header or not self.m_entry or self.m_cutW == w then return end

	self.m_cutW = w

	local _, xWho, xWork, workW = self:Columns(w)

	self.m_client = MRP.Truncate(self.m_entry.client ~= "" and self.m_entry.client or "-", MRP.Font.SmallStrong,
		xWork - xWho - S(MRP.Space.SM))
	self.m_work = MRP.Truncate(self.m_entry.travail ~= "" and self.m_entry.travail or "-", MRP.Font.Caption, workW)
end

function HIST:Think()
	if self.m_header or RealTime() < self.m_next then return end

	self.m_next = RealTime() + 5
	self.m_ago = isfunction(T.StatsAgo) and T.StatsAgo(self.m_entry) or ""
end

function HIST:Paint(w, h)
	local x0, xWho, xWork, _, xAmount = self:Columns(w)

	if self.m_header then
		local col = MRP.Color.TextMuted

		MRP.Draw.Text("Quand", MRP.Font.Micro, x0, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text("Client", MRP.Font.Micro, xWho, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text("Travail", MRP.Font.Micro, xWork, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text("Montant", MRP.Font.Micro, xAmount, h / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		MRP.Draw.Box(0, h - S(1), w, S(1), MRP.Color.Border)

		return
	end

	 
	if self.m_odd then MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.SM), MRP.Color.Elevated) end

	local e = self.m_entry
	if not e then return end

	MRP.Draw.Text(self.m_ago, MRP.Font.Caption, x0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(self.m_client or "", MRP.Font.SmallStrong, xWho, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	MRP.Draw.Text(self.m_work or "", MRP.Font.Caption, xWork, h / 2, MRP.Color.TextSoft, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	MRP.Draw.Text(self.m_amount or "", MRP.Font.SmallStrong, xAmount, h / 2,
		e.montant > 0 and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPTuningTabletHistory", HIST, "Panel")

 
local function interventions(n)
	n = math.max(0, math.floor(tonumber(n) or 0))

	if n == 0 then return "aucune intervention" end

	return ("%d intervention%s"):format(n, n > 1 and "s" or "")
end

app({
	id = "history", label = "Historique", icon = "clock",
	subtitle = "Vos trente dernières interventions",

	build = function(view)
		local _, canvas = scrollIn(view)

		view.Refresh = function()
			local st = stats()
			local log = st and st.ready and istable(st.historique) and st.historique or {}
			local first = log[1]
			local sig = not st and "absent" or not st.ready and "attente" or table.concat({
				#log, first and first.quand or 0, first and first.montant or 0, st.gains or 0, st.total or 0,
			}, ":")

			if not changed(view, sig) then return end

			canvas:Clear()

			if not st then
				empty(canvas, "clock", "Bientôt",
					"L'historique des interventions arrive avec la prochaine mise à jour de l'atelier.")

				return
			end

			if not st.ready then
				if isMechanic() then
					empty(canvas, "clock", "Chargement", "L'historique arrive du serveur.")
				else
					empty(canvas, "clock", "Réservé au mécanicien",
						"Prenez le métier de mécanicien : vos interventions s'inscrivent ici.")
				end

				return
			end

			section(canvas, "En résumé", true)
			note(canvas, ("Aujourd'hui : %s, %s. Depuis vos débuts : %s, %s."):format(
				money(st.gains), interventions(st.interventions), money(st.total), interventions(st.totalInterventions)))

			if #log == 0 then
				empty(canvas, "clock", "Aucune intervention",
					"Une intervention terminée et encaissée s'inscrit ici : quand, pour qui, quoi, combien.")

				return
			end

			local head = vgui.Create("MRPTuningTabletHistory", canvas)
			head:Dock(TOP)
			head:SetHeader()
			head:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.XXS))

			for i, e in ipairs(log) do
				local line = vgui.Create("MRPTuningTabletHistory", canvas)
				line:Dock(TOP)
				line:Setup(e, i % 2 == 1)
			end
		end

		hook.Add("MRP_Tuning.Stats", view, function() view:Refresh() end)

		view:Refresh()
		askStats()
	end,
})

 














local TARIFF = {}

function TARIFF:Init()
	self.m_def = nil
	self.m_lo, self.m_hi = 0, 0
	self.m_dirty = false
	self.m_can = true

	self:SetTall(S(G.Tariff))

	self.Slider = vgui.Create("MRPSlider", self)
	self.Slider:SetTall(S(36))
	self.Slider:SetDecimals(0)
	self.Slider.OnValueChanged = function(sl, v)
		 
		local step = math.Clamp(math.Round(v / 10) * 10, sl:GetMin(), sl:GetMax())

		if step ~= v then sl:SetValue(step, true) end

		self:SyncText()

		if self.OnDraft then self:OnDraft(sl:GetValue()) end
	end
end

function TARIFF:Setup(def, lo, hi, value)
	self.m_def = def
	self:SetBounds(lo, hi)
	self:SetDraft(value)

	return self
end

function TARIFF:SetBounds(lo, hi)
	self.m_lo, self.m_hi = lo, hi
	self.Slider:SetMin(lo)
	self.Slider:SetMax(math.max(lo, hi))
	self.Slider:SetEnabled(self.m_can and hi > lo)

	local def = self.m_def or {}

	self.m_sub = ("%s - %s à %s"):format(def.unit or "", money(lo), money(hi))
	self:InvalidateLayout()

	 
	self:SetDraft(self.Slider:GetValue())
end

 
function TARIFF:SetDraft(v)
	self.Slider:SetValue(math.Clamp(tonumber(v) or self.m_lo, self.m_lo, math.max(self.m_lo, self.m_hi)), true)
	self:SyncText()
end

function TARIFF:GetDraft()
	return self.Slider:GetValue()
end

function TARIFF:SetCan(can)
	if self.m_can == can then return end

	self.m_can = can
	self.Slider:SetEnabled(can and self.m_hi > self.m_lo)
end

function TARIFF:SyncText()
	self.m_value = money(self.Slider:GetValue())
end

function TARIFF:PerformLayout(w, h)
	local sx = math.floor(w * 0.47)
	local valueW = S(104)

	self.Slider:SetPos(sx, math.floor((h - self.Slider:GetTall()) / 2))
	self.Slider:SetWide(math.max(S(60), w - sx - valueW))

	local def = self.m_def or {}
	local tx = S(MRP.Space.SM) + S(G.RowIcon) + S(MRP.Space.SM)
	local textW = sx - tx - S(MRP.Space.SM)

	self.m_name = MRP.Truncate(def.name or def.id or "?", MRP.Font.SmallStrong, textW)
	self.m_subCut = MRP.Truncate(self.m_sub or "", MRP.Font.Caption, textW)
end

function TARIFF:Paint(w, h)
	local r = S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
	MRP.Draw.Outline(0, 0, w, h, r, 1, self.m_dirty and MRP.Color.Primary or MRP.Color.BorderSoft)

	local tile = S(G.RowIcon)
	local tx0 = S(MRP.Space.SM)
	local ty = (h - tile) / 2
	local def = self.m_def or {}

	MRP.Draw.RoundedBox(tx0, ty, tile, tile, S(MRP.Radius.SM), MRP.Alpha(MRP.Color.Accent, 40))
	MRP.Icon(def.icon or "money", tx0 + tile * 0.2, ty + tile * 0.2, tile * 0.6, MRP.Color.Accent)

	local tx = tx0 + tile + S(MRP.Space.SM)

	MRP.Draw.Text(self.m_name or "", MRP.Font.SmallStrong, tx, h / 2 - S(1), MRP.Color.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM)
	MRP.Draw.Text(self.m_subCut or "", MRP.Font.Caption, tx, h / 2 + S(1), MRP.Color.TextMuted, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_TOP)

	local vx = w - S(MRP.Space.SM)

	MRP.Draw.Text(self.m_value or "", MRP.Font.SmallStrong, vx, h / 2 - S(1), MRP.Color.Text, TEXT_ALIGN_RIGHT,
		self.m_dirty and TEXT_ALIGN_BOTTOM or TEXT_ALIGN_CENTER)

	if self.m_dirty then
		MRP.Draw.Text("à enregistrer", MRP.Font.Micro, vx, h / 2 + S(1), MRP.Color.Accent, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_TOP)
	end
end

vgui.Register("MRPTuningTabletTariff", TARIFF, "EditablePanel")

app({
	id = "tariffs", label = "Tarifs", icon = "money",
	subtitle = "Votre main-d'œuvre, par type de travail",

	build = function(view)
		if not tariffsReady() then
			local _, canvas = scrollIn(view)

			empty(canvas, "money", "Bientôt",
				"Le réglage de vos tarifs arrive avec la prochaine mise à jour de l'atelier.")

			return
		end

		local me = LocalPlayer()
		local rows, order = {}, {}
		local seen = {}        
		local saving = false
		local status = ""

		local function server(id) return math.floor(tonumber(T.TariffOf(me, id)) or 0) end

		local function reference(id)
			if isfunction(T.TariffRef) then return T.TariffRef(id) end

			local lo, hi = T.TariffBounds(id)

			return math.floor((lo + hi) / 20 + 0.5) * 10
		end

		 
		local foot = vgui.Create("EditablePanel", view)
		foot:Dock(BOTTOM)
		foot:SetTall(S(G.Btn + 2))
		foot:DockMargin(0, S(MRP.Space.XS), 0, 0)
		foot.Paint = function(_, w, h)
			MRP.Draw.Text(MRP.Truncate(status, MRP.Font.Caption, math.max(S(40), w * 0.45)), MRP.Font.Caption, 0, h / 2,
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		 
		local save = vgui.Create("MRPButton", foot)
		save:SetLabel("Enregistrer")
		save:SetIcon("check")
		save:SetButtonSize("sm")
		compact(save)
		save:SetTall(S(G.Btn + 2))
		save:Dock(RIGHT)

		local ref = vgui.Create("MRPButton", foot)
		ref:SetLabel("Tarifs de référence")
		ref:SetIcon("refresh")
		ref:SetVariant("secondary")
		ref:SetButtonSize("sm")
		compact(ref)
		ref:SetTall(S(G.Btn + 2))
		ref:Dock(RIGHT)
		ref:DockMargin(0, 0, S(MRP.Space.XS), 0)
		ref:MRPTooltip("Le milieu de chaque fourchette : à enregistrer ensuite")

		local _, canvas = scrollIn(view)

		note(canvas, "Vos devis partent de ces tarifs. L'équipe fixe la fourchette de chaque travail : "
			.. "un tarif bas attire les clients, un tarif haut rapporte davantage. Ils valent pour une voiture "
			.. "ordinaire : sur une sportive ou une supercar, le devis les relève de lui-même.")

		for _, def in ipairs(T.TariffKinds) do
			if istable(def) and isstring(def.id) and not rows[def.id] then
				local id = def.id
				local lo, hi = T.TariffBounds(id)
				local line = vgui.Create("MRPTuningTabletTariff", canvas)

				line:Dock(TOP)
				line:DockMargin(0, 0, 0, S(G.Gap))
				line:Setup(def, lo, hi, server(id))

				seen[id] = server(id)
				rows[id] = line
				order[#order + 1] = id
			end
		end

		ref.DoClick = function()
			MRP.Play("Click")

			for _, id in ipairs(order) do rows[id]:SetDraft(reference(id)) end
		end

		save.DoClick = function()
			if saving or not isMechanic() then return MRP.Play("Warning") end

			local queue = {}

			for _, id in ipairs(order) do
				if rows[id]:GetDraft() ~= server(id) then queue[#queue + 1] = id end
			end

			if #queue == 0 then return end

			MRP.Play("Click")
			saving = true

			for i, id in ipairs(queue) do
				local amount = rows[id]:GetDraft()

				timer.Simple((i - 1) * SAVE_GAP, function()
					if IsValid(view) then sendTariff(id, amount) end
				end)
			end

			 
			timer.Simple(#queue * SAVE_GAP + 0.6, function() saving = false end)
		end

		view.Think = function()
			if RealTime() < (view.m_next or 0) then return end

			view.m_next = RealTime() + 0.2

			local can = isMechanic()
			local dirty = 0

			for _, id in ipairs(order) do
				local line = rows[id]
				local lo, hi = T.TariffBounds(id)
				local cur = server(id)

				if lo ~= line.m_lo or hi ~= line.m_hi then line:SetBounds(lo, hi) end

				 
				 
				if cur ~= seen[id] then
					seen[id] = cur

					if not line.Slider:IsDragging() then line:SetDraft(cur) end
				end

				line:SetCan(can and not saving)
				line.m_dirty = line:GetDraft() ~= cur

				if line.m_dirty then dirty = dirty + 1 end
			end

			save:SetEnabled(can and not saving and dirty > 0)
			ref:SetEnabled(can and not saving)

			if not can then
				status = "Réservé au mécanicien en service."
			elseif saving then
				status = "Enregistrement…"
			elseif dirty > 0 then
				status = dirty > 1 and ("%d tarifs à enregistrer"):format(dirty) or "1 tarif à enregistrer"
			else
				status = "Vos tarifs sont à jour."
			end
		end
	end,
})

 
 
 

 
local badgeCache = { at = -1, jobs = 0, calls = 0 }

local function appBadge(id)
	if RealTime() - badgeCache.at > 1 then
		badgeCache.at = RealTime()
		badgeCache.calls = openCalls()
		badgeCache.jobs = #myJobs()
	end

	if id == "calls" then return badgeCache.calls > 0 and badgeCache.calls or nil end
	if id == "jobs" then return badgeCache.jobs > 0 and badgeCache.jobs or nil end

	return nil
end

local TILE = {}

function TILE:Init()
	self:SetText("")
	self.m_app = nil
end





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

function TILE:Paint(w, h)
	local def = self.m_app
	if not def then return end

	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.LG)

	 
	local card = vif("CardBegin", self, w, h, {})
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))
		MRP.Draw.Outline(0, 0, w, h, r, 1, hover > 0.5 and MRP.Color.BorderStrong or MRP.Color.BorderSoft)
	end

	local size = S(26)
	local x, y = (w - size) / 2, S(MRP.Space.XS)

	 
	MRP.Draw.RoundedBox(x, y, size, size, S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Accent, 40 + 30 * hover))
	MRP.Icon(def.icon, x + size * 0.2, y + size * 0.2, size * 0.6, MRP.Color.Accent)

	MRP.Draw.Text(MRP.Truncate(def.label, MRP.Font.Micro, w - S(8)), MRP.Font.Micro,
		w / 2, h - S(MRP.Space.XS), MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

	local n = appBadge(def.id)

	if n then
		local text = n > 9 and "9+" or tostring(n)
		local bh = S(18)
		local bw = math.max(bh, MRP.TextWidth(text, MRP.Font.Micro) + S(10))

		 
		local col = def.id == "calls" and MRP.Color.Danger or MRP.Color.Primary

		MRP.Draw.RoundedBox(x + size - bw * 0.6, y - bh * 0.4, bw, bh, MRP.Radius.Pill, col)
		MRP.Draw.Text(text, MRP.Font.Micro, x + size - bw * 0.6 + bw / 2, y - bh * 0.4 + bh / 2,
			MRP.Color.TextOnBrand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vif("CardEnd", self, card)
end

vgui.Register("MRPTuningTabletTile", TILE, "DButton")






local STOCK = {}

function STOCK:Init()
	self:SetText("")
	self.m_def = nil
end

function STOCK:Paint(w, h)
	local def = self.m_def
	if not def then return end

	local id = def.id
	local n, max = consumableOf(id), maxOf(id)
	local low = n <= lowMark(id)
	local col = n <= 0 and MRP.Color.Danger or (low and MRP.Color.Warning or MRP.Color.Success)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.MD)
	local pad = S(MRP.Space.XS)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Elevated, MRP.Color.SurfaceHover, hover))
	MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Color.BorderSoft)

	 
	 
	 
	if self.m_stockCutW ~= w then
		self.m_stockCutW = w
		self.m_stockName = MRP.Truncate(def.name or id, MRP.Font.Micro, w - pad * 2)
	end

	if self.m_stockN ~= n or self.m_stockMax ~= max then
		self.m_stockN, self.m_stockMax = n, max
		self.m_stockText = max > 0 and ("%d / %d"):format(n, max) or tostring(n)
	end

	MRP.Draw.Text(self.m_stockName, MRP.Font.Micro, pad, pad, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text(self.m_stockText, MRP.Font.SmallStrong, pad, pad + S(16), MRP.Color.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_TOP)

	if low then
		MRP.Draw.Text(n <= 0 and "Épuisé" or "Bas", MRP.Font.Micro, w - pad, pad + S(17), col, TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_TOP)
	end

	 
	local barH = S(3)
	local bw = w - pad * 2
	local by = h - pad - barH
	local frac = max > 0 and math.Clamp(n / max, 0, 1) or (n > 0 and 1 or 0)

	MRP.Draw.RoundedBox(pad, by, bw, barH, MRP.Radius.Pill, MRP.Color.ControlBg)

	if frac * bw >= barH then MRP.Draw.RoundedBox(pad, by, frac * bw, barH, MRP.Radius.Pill, col) end
end

vgui.Register("MRPTuningTabletStock", STOCK, "DButton")






local FURNITURE = {
	{ id = "lift", title = "Pas de pont élévateur", sub = "La mécanique et la carrosserie se font sur le pont." },
	{ id = "compressor", title = "Pas de compresseur", sub = "Le pistolet à peinture s'y branche." },
	{ id = "shelf", title = "Pas d'étagère d'atelier",
		sub = "Sans étagère à portée, les pots de peinture et les kits ne servent pas." },
	{ id = "tyrerack", title = "Pas de rack à pneus", sub = "Sans rack à portée, les pneus neufs ne servent pas." },
}







 
 
 
 
local function placedOnServer(id)
	if isfunction(T.GaragePlacedCount) then return T.GaragePlacedCount(id) end

	return placedOf(id)
end

 
local function callAlerts(out)
	local waiting = openCalls()

	if waiting > 0 then
		out[#out + 1] = {
			key = "calls:" .. waiting, icon = "phone", color = MRP.Color.Info,
			title = waiting > 1 and ("%d appels de dépannage en attente"):format(waiting) or "Un appel de dépannage en attente",
			sub = "Un joueur attend un dépanneur.",
			action = { label = "Voir", icon = "phone", fn = function(tab) tab:Go("calls") end },
		}
	end

	return out
end

local function homeAlerts()
	local out = {}

	 
	if isTower() and not isMechanic() then return callAlerts(out) end

	if garage().ready == false then
		out[1] = { key = "load", icon = "refresh", color = MRP.Color.TextMuted, title = "Inventaire en chargement",
			sub = "Le stock du garage arrive du serveur." }

		return out
	end

	 
	local low = {}

	for _, def in ipairs(garageItems()) do
		if def.kind == "consumable" then
			local id = def.id
			local n = consumableOf(id)

			if n <= lowMark(id) then
				local entry = {
					key = ("stock:%s:%d"):format(id, n), icon = def.icon or "box",
					color = n <= 0 and MRP.Color.Danger or MRP.Color.Warning,
					title = n <= 0 and ("%s : stock épuisé"):format(def.name or id)
						or ("%s : plus que %d"):format(def.name or id, n),
					sub = def.help,
					action = { label = ("Acheter  %s"):format(money(priceOf(id))), icon = "plus", fn = function()
						if not buyState(id) or not isfunction(T.GarageBuy) then return MRP.Play("Warning") end

						T.GarageBuy(id)
					end },
				}

				if n <= 0 then out[#out + 1] = entry else low[#low + 1] = entry end
			end
		end
	end

	for _, e in ipairs(low) do out[#out + 1] = e end

	 
	for _, f in ipairs(FURNITURE) do
		local def = itemDef(f.id)

		if def and def.kind == "entity" and placedOnServer(f.id) == 0 then
			local stored = storedOf(f.id) > 0
			local id = f.id

			out[#out + 1] = {
				key = ("need:%s:%s"):format(id, stored and 1 or 0), icon = def.icon or "tool", color = MRP.Color.Warning,
				title = f.title, sub = stored and ("%s Il est rangé dans la tablette."):format(f.sub) or f.sub,
				action = stored and { label = "Reposer", icon = "pin", fn = function()
					if isfunction(T.GaragePlaceStored) then placeThen("home", function() T.GaragePlaceStored(id) end) end
				end } or { label = "Magasin", icon = "bag", fn = function(tab)
					storeCategory, storeChoice = "*", id
					tab:Go("store")
				end },
			}
		end
	end

	 
	 
	if isfunction(T.GarageSupplyUsable) then
		for _, def in ipairs(garageItems()) do
			if def.kind == "consumable" and consumableOf(def.id) > 0 then
				local ok, why = T.GarageSupplyUsable(def.id)
				local home = supplyHome(def)

				if ok == false and not (home and placedOnServer(home) == 0) then
					out[#out + 1] = {
						key = "far:" .. def.id, icon = def.icon or "box", color = MRP.Color.Warning,
						title = ("%s : hors de portée"):format(def.name or def.id),
						sub = isstring(why) and why or "Rapprochez le meuble qui la range de votre poste de travail.",
					}
				end
			end
		end
	end

	 
	if isTower() then callAlerts(out) end

	return out
end








local function buildHome(view, tab)
	local side = vgui.Create("EditablePanel", view)
	side:Dock(LEFT)
	side:DockMargin(0, 0, S(MRP.Space.MD), 0)

	 
	local day = { gains = "-", count = "", total = "", font = MRP.Font.H2 }

	side.Paint = function(_, w, h)
		local me = LocalPlayer()
		local hello = IsValid(me) and ("Bonjour, %s"):format(me:Nick()) or "Bonjour"
		local mech = isMechanic()
		local on = mech or isTower()

		MRP.Draw.Text(MRP.Truncate(hello, MRP.Font.SmallStrong, w), MRP.Font.SmallStrong, 0, 0,
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.Text(on and (mech and "Mécanicien en service" or "Dépanneur en service") or "Hors service",
			MRP.Font.Caption, 0, S(21),
			on and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		MRP.Draw.Text((mech or not on) and "Gains du jour" or "Appels de panne", MRP.Font.Micro, 0, S(56), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.TextGradient(day.gains, day.font, 0, S(74), MRP.Grad.Brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.Text(MRP.Truncate(day.count, MRP.Font.Caption, w), MRP.Font.Caption, 0, S(110), MRP.Color.TextSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		MRP.Draw.Text(MRP.Truncate(day.total, MRP.Font.Micro, w), MRP.Font.Micro, 0, S(131), MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		 
		local size = S(MRP.LogoSize.Min)

		if h - size > S(150) then MRP.Logo.DrawWord(0, h - size, size) end
	end

	local scroll, canvas = scrollIn(view)

	 
	local grid = vgui.Create("MRPGrid", canvas)
	grid:Dock(TOP)
	grid:SetColumns(4)
	grid:SetGap(G.Gap)

	for _, def in ipairs(APPS) do
		if not appAllowed(def) then continue end

		local t = vgui.Create("MRPTuningTabletTile", grid)
		t:SetTall(S(G.Tile))
		t.m_app = def
		t.DoClick = function()
			MRP.Play("Click")
			tab:Go(def.id)
		end
	end

	 
	local supplies = {}

	for _, def in ipairs(garageItems()) do
		if def.kind == "consumable" then supplies[#supplies + 1] = def end
	end

	if #supplies > 0 and (isMechanic() or not isTower()) then
		section(canvas, "Fournitures")

		local stock = vgui.Create("MRPGrid", canvas)
		stock:Dock(TOP)
		stock:SetColumns(math.min(#supplies, 3))
		stock:SetGap(G.Gap)

		for _, def in ipairs(supplies) do
			local cell = vgui.Create("MRPTuningTabletStock", stock)
			cell:SetTall(S(G.Stock))
			cell.m_def = def
			cell.DoClick = function()
				MRP.Play("Click")
				storeCategory, storeChoice = "*", def.id
				tab:Go("store")
			end
		end
	end

	section(canvas, "À surveiller")

	local lines = {}

	view.Refresh = function()
		local width = math.max(S(60), side:GetWide())
		local st = stats()

		if isTower() and not isMechanic() then
			local waiting = openCalls()
			day.gains = tostring(waiting)
			day.count = waiting > 1 and "appels en attente" or "appel en attente"
			day.total = "Les pannes arrivent dans Appels"
		elseif not st then
			day.gains, day.count, day.total = "-", "Bientôt sur la tablette", ""
		elseif not st.ready then
			day.gains, day.count, day.total = "-", isMechanic() and "Chargement…" or "Réservé au mécanicien", ""
		else
			day.gains = money(st.gains)
			day.count = ("%s aujourd'hui"):format(interventions(st.interventions))
			day.total = ("Depuis vos débuts : %s"):format(money(st.total))
		end

		 
		day.font = MRP.TextWidth(day.gains, MRP.Font.H2) <= width and MRP.Font.H2 or MRP.Font.H3

		local alerts = homeAlerts()
		local keys = {}

		for _, a in ipairs(alerts) do keys[#keys + 1] = a.key end

		if not changed(view, table.concat(keys, "|")) then return end

		for _, l in ipairs(lines) do
			if IsValid(l) then l:Remove() end
		end

		lines = {}

		if #alerts == 0 then
			lines[1] = note(canvas, "Tout est en ordre : stock suffisant, garage équipé, aucun appel en attente.")
		end

		for _, a in ipairs(alerts) do
			local line = row(canvas)

			line:Setup({ icon = a.icon, iconColor = a.color, title = a.title, sub = a.sub })

			if a.action then
				line:AddButton(a.action.label, a.action.icon, "secondary", function() a.action.fn(tab) end)
			end

			lines[#lines + 1] = line
		end

		 
		scroll:InvalidateLayout()
	end

	view.PerformLayout = function(_, w)
		local sw = math.floor(w * 0.3)

		if side:GetWide() ~= sw then side:SetWide(sw) end
	end

	 
	 
	 
	view.Think = function()
		if RealTime() < (view.m_nextCheck or 0) then return end

		view.m_nextCheck = RealTime() + 1
		view:Refresh()
	end

	hook.Add("MRP_Tuning.Garage", view, function() view:Refresh() end)
	hook.Add("MRP_Tuning.Calls", view, function() view:Refresh() end)
	hook.Add("MRP_Tuning.Stats", view, function() view:Refresh() end)

	view:Refresh()
	askStats()
end

 
 
 














local PANEL = {}

function PANEL:Init()
	self.m_app = "home"
	self.m_rise = 0
	self.m_held = false
	self.m_3d = false
	self.m_shown = false
	self.m_openedAt = RealTime()

	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)

	 
	self.Screen = vgui.Create("EditablePanel", self)
	self.Screen.Paint = function(_, w, h) self:PaintScreen(w, h) end
	self.Screen.PerformLayout = function(_, w, h) self:LayoutScreen(w, h) end

	 
	self.Bar = vgui.Create("Panel", self.Screen)
	self.Bar.Paint = function(_, w, h) self:PaintBar(w, h) end

	self.Back = vgui.Create("MRPIconButton", self.Bar)
	self.Back:SetIcon("chevronleft")
	self.Back:SetButtonSize(G.IconBtn)
	self.Back:MRPTooltip("Accueil")
	self.Back.DoClick = function()
		MRP.Play("Click")
		self:Go("home")
	end

	self.CloseBtn = vgui.Create("MRPIconButton", self.Bar)
	self.CloseBtn:SetIcon("close")
	self.CloseBtn:SetButtonSize(G.IconBtn)
	self.CloseBtn.DoClick = function() close() end

	self.Content = vgui.Create("Panel", self.Screen)
	self.Content.Paint = function() end

	self:SetSize(self:TargetSize())
	self:Anchor()
end

 
function PANEL:Start(onModel)
	self.m_openedAt = RealTime()

	if not onModel then return self:ShowClassic() end

	self.m_3d = true
	self.m_shown = false
	self:SetAlpha(0)
	self:SetMouseInputEnabled(false)
	self:InvalidateLayout()
end

 
function PANEL:ShowClassic()
	self.m_3d = false
	self.m_shown = true
	self.m_rise = 0

	self:SetMouseInputEnabled(true)
	self:SetSize(self:TargetSize())
	self:Anchor()
	self:InvalidateLayout(true)
	self:MRPFadeIn()

	MRP.Tween(MRP.Duration.Slow, MRP.Ease.OutExpo, function(v)
		if IsValid(self) then self.m_rise = v end
	end, nil, self)
end








function PANEL:FollowModel()
	local R = T.Tablet3D
	local x, y, w, h

	if R and R.Enabled() then x, y, w, h = R.Rect() end

	if x then
		if w ~= self:GetWide() or h ~= self:GetTall() then self:SetSize(w, h) end
		if x ~= self:GetX() or y ~= self:GetY() then self:SetPos(x, y) end

		if not self.m_shown then
			self.m_shown = true
			self:SetMouseInputEnabled(true)
			self:MRPFadeIn(MRP.Duration.Fast)
		end

		return
	end

	if not R or not R.Enabled() then return self:ShowClassic() end

	if not self.m_shown then
		if RealTime() - self.m_openedAt > MODEL_WAIT then self:ShowClassic() end
	elseif not R.Alive() then
		self:ShowClassic()
	end
end

 
function PANEL:TargetSize()
	return math.min(S(G.W), ScrW() - S(32)), math.min(S(G.H), math.floor(ScrH() * 0.66))
end

 
function PANEL:Anchor()
	local w, h = self:GetSize()
	local x = math.floor((ScrW() - w) / 2)
	local y = ScrH() - h - S(G.Bottom) + math.floor((1 - self.m_rise) * S(G.Rise))

	if self:GetX() ~= x or self:GetY() ~= y then self:SetPos(x, y) end
end

function PANEL:Think()
	if self.m_3d then return self:FollowModel() end

	local w, h = self:TargetSize()

	if w ~= self:GetWide() or h ~= self:GetTall() then self:SetSize(w, h) end

	self:Anchor()
end

 
function PANEL:Go(id)
	if id ~= "home" and not (APP_BY_ID[id] and appAllowed(APP_BY_ID[id])) then id = "home" end

	self.m_app = id
	lastApp = id

	self.Content:Clear()

	local view = vgui.Create("EditablePanel", self.Content)
	view:Dock(FILL)
	view.Paint = function() end

	if id == "home" then
		buildHome(view, self)
	else
		APP_BY_ID[id].build(view, self)
	end

	self.View = view
	self.Back:SetVisible(id ~= "home")
	self:InvalidateLayout(true)
	self.Screen:InvalidateLayout(true)
end

function PANEL:PerformLayout(w, h)
	 
	local b = self.m_3d and 0 or S(G.Bezel)

	self.Screen:SetPos(b, b)
	self.Screen:SetSize(w - b * 2, h - b * 2)
end

function PANEL:LayoutScreen(w, h)
	local status, barH, pad = S(G.Status), S(G.AppBar), S(G.Pad)

	self.Bar:SetPos(0, status)
	self.Bar:SetSize(w, barH)

	local size = self.CloseBtn:GetWide()

	self.Back:SetPos(S(MRP.Space.XS), (barH - size) / 2)
	self.CloseBtn:SetPos(w - size - S(MRP.Space.XS), (barH - size) / 2)

	self.Content:SetPos(pad, status + barH + S(MRP.Space.XS))
	self.Content:SetSize(w - pad * 2, h - status - barH - S(MRP.Space.XS) - pad)
end

 
function PANEL:OnMousePressed(code)
	local _, my = self:CursorPos()

	if code == MOUSE_LEFT and not self.m_3d and my > self:GetTall() - S(G.Bezel) and self.m_app ~= "home" then
		MRP.Play("Click")
		self:Go("home")
	elseif code == MOUSE_RIGHT then
		close()
	end
end

function PANEL:Paint(w, h)
	 
	if self.m_3d then return end

	local r = S(MRP.Radius.XL)
	local b = S(G.Bezel)

	 
	 
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Brand.Ink)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Alpha(MRP.Brand.Peach, 80))

	 
	local cam = S(5)

	MRP.Draw.Circle(w / 2, b / 2, cam / 2, MRP.Alpha(MRP.Brand.Paper, 40))

	 
	local hw = S(80)

	MRP.Draw.RoundedBox((w - hw) / 2, h - b / 2 - S(1.5), hw, S(3), MRP.Radius.Pill,
		MRP.Alpha(MRP.Brand.Paper, self.m_app ~= "home" and 110 or 50))

	 
	 
	MRP.Draw.Spark(0, 0)
end

function PANEL:PaintScreen(w, h)
	local r = S(MRP.Radius.MD)
	local status = S(G.Status)
	local pad = S(G.Pad)

	 
	if self.m_3d then
		MRP.Draw.Box(0, 0, w, h, MRP.Color.Base)
	else
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Base)
	end

	 
	local cy = status / 2 + S(1)

	MRP.Draw.Text((MRP.Time and MRP.Time.Now and MRP.Time.Now()) or os.date("%H:%M"), MRP.Font.Micro, pad, cy, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local bw, bh = S(18), S(9)
	local bx = w - pad - bw

	MRP.Draw.Outline(bx, cy - bh / 2, bw, bh, S(MRP.Radius.XS), S(MRP.Stroke.Hair), MRP.Color.TextSoft)
	MRP.Draw.Box(bx + bw, cy - S(1.5), S(2), S(3), MRP.Color.TextSoft)
	MRP.Draw.RoundedBox(bx + S(2), cy - bh / 2 + S(2), (bw - S(4)) * 0.8, bh - S(4), S(1), MRP.Color.Success)

	MRP.Draw.Text("Atelier auto", MRP.Font.Micro, bx - S(MRP.Space.SM), cy, MRP.Color.TextMuted,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:PaintBar(w, h)
	local id = self.m_app
	local def = APP_BY_ID[id]
	local x = id == "home" and S(G.Pad) or (self.Back:GetX() + self.Back:GetWide() + S(MRP.Space.XS))
	local maxW = self.CloseBtn:GetX() - x - S(MRP.Space.SM)

	 
	 
	local title = def and def.label or "Tableau de bord"

	MRP.Draw.Text(title, MRP.Font.BodyStrong, x, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if def and def.subtitle and def.subtitle ~= "" then
		local sx = x + MRP.TextWidth(title, MRP.Font.BodyStrong) + S(MRP.Space.SM)

		if maxW - (sx - x) > S(40) then
			MRP.Draw.Text(MRP.Truncate(def.subtitle, MRP.Font.Caption, maxW - (sx - x)), MRP.Font.Caption, sx, h / 2 + S(1),
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	MRP.Draw.Box(0, h - S(1), w, S(1), MRP.Color.Border)
end

vgui.Register("MRPTuningTablet", PANEL, "EditablePanel")

 
 
 






local function onModel()
	local R = T.Tablet3D
	if not R or not isfunction(R.Enabled) or not R.Enabled() then return false end
	if not holdsTablet() then return false end

	local me = LocalPlayer()

	if me:ShouldDrawLocalPlayer() or me:InVehicle() then return false end

	local cv = GetConVar("r_drawviewmodel")

	return cv == nil or cv:GetBool()
end

close = function(silent)
	pending = nil

	 
	 
	if not IsValid(tablet) then return end

	local p = tablet
	tablet = nil

	 
	 
	lockUntil = RealTime() + 0.4

	p:SetMouseInputEnabled(false)
	p:MRPFadeOut(MRP.Duration.Fast, function() if IsValid(p) then p:Remove() end end)

	T.TabletPanel = nil
	gui.EnableScreenClicker(false)

	if not silent then MRP.Play("Close") end
end

open = function(id)
	id = id or lastApp or "home"

	if IsValid(tablet) then
		if id ~= tablet.m_app then tablet:Go(id) end

		return tablet
	end

	tablet = vgui.Create("MRPTuningTablet")
	tablet.m_held = holdsTablet()
	tablet:Start(onModel())
	tablet:Go(id)

	T.TabletPanel = tablet

	 
	 
	lastToggle = RealTime()

	 
	gui.EnableScreenClicker(true)
	MRP.Play("Open")

	return tablet
end

 
local function canUse()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return false end

	return isMechanic() or isTower() or holdsTablet()
end

 
local function reloadHeld()
	local key = input.LookupBinding("+reload")
	if not isstring(key) then return false end

	local code = input.GetKeyCode(key)

	return isnumber(code) and code > 0 and input.IsKeyDown(code) or false
end

 
 
 
 
 
 
 
 
 
 
 
function T.OpenTablet(id)
	if placing() then return end

	if id == nil then
		if IsValid(tablet) then return tablet end

		 
		if RealTime() - lastToggle < 0.3 then return nil end
		if RealTime() < lockUntil then return nil end
		if waitRelease and reloadHeld() then return nil end

		lastToggle = RealTime()
	end

	if not canUse() then return nil end

	return open(id)
end

 
 
 
function T.TabletPullOut(id)
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local wep = me:GetWeapon(tabletClass())

	if IsValid(wep) and me:GetActiveWeapon() ~= wep then
		pending = { app = id, untilT = RealTime() + 1.5 }
		input.SelectWeapon(wep)

		return
	end

	if placing() then return end
	if not canUse() then return end

	open(id)
end

function T.TabletClose()
	close()
end

function T.TabletIsOpen()
	return IsValid(tablet)
end

 
 
function T.TabletOnModel()
	return IsValid(tablet) and tablet.m_3d == true
end

 
 
function T.TabletCovers()
	return IsValid(tablet) and tablet.m_3d == true and tablet.m_shown == true and tablet:GetAlpha() >= 250
end

 
local function comeBack()
	local back = returnTo
	if not back then return end

	returnTo = nil

	if RealTime() > back.untilT or IsValid(tablet) then return end

	 
	 
	timer.Simple(0.15, function()
		if IsValid(tablet) or placing() or not holdsTablet() then return end

		open(back.app)
	end)
end

 
hook.Add("MRP_Tuning.PlacementEnd", "mrp_tuning.Tablet", function()
	comeBack()
end)

 
 
hook.Add("MRP_Tuning.GaragePlacement", "mrp_tuning.Tablet", function()
	if not IsValid(tablet) then return end

	returnTo = returnTo or { app = lastApp, untilT = RealTime() + RETURN_LIFE }

	close(true)
end)

 
 
hook.Add("MRP_Tuning.Garage", "mrp_tuning.Tablet", function()
	if returnTo and isfunction(T.GarageIsPlacing) and not T.GarageIsPlacing() then comeBack() end
end)

 
 
hook.Add("PlayerBindPress", "mrp_tuning.Tablet", function(_, bind, pressed)
	if not IsValid(tablet) or not pressed then return end

	if bind == "invnext" or bind == "invprev" then return true end

	if string.find(bind, "+reload", 1, true) then
		close()
		waitRelease = true

		return true
	end
end)

 
hook.Add("GUIMousePressed", "mrp_tuning.Tablet", function(code)
	if IsValid(tablet) and code == MOUSE_RIGHT then close() end
end)

 
 
hook.Add("VGUIMousePressed", "mrp_tuning.Tablet", function(pnl, code)
	if code ~= MOUSE_RIGHT or not IsValid(tablet) or not IsValid(pnl) then return end

	if pnl == tablet or pnl:HasParent(tablet) then close() end
end)

 
 
hook.Add("PlayerSwitchWeapon", "mrp_tuning.Tablet", function(ply, _, new)
	if ply ~= LocalPlayer() or not IsValid(tablet) or not tablet.m_held then return end

	if not IsValid(new) or new:GetClass() ~= tabletClass() then close() end
end)

 
 
hook.Add("Think", "mrp_tuning.Tablet", function()
	if waitRelease and not reloadHeld() then waitRelease = false end

	if pending then
		if holdsTablet() then
			local id = pending.app

			pending = nil

			if not placing() then open(id) end
		elseif RealTime() > pending.untilT then
			pending = nil
		end
	end

	if not IsValid(tablet) then return end

	local me = LocalPlayer()

	if gui.IsGameUIVisible() or not IsValid(me) or not me:Alive() then
		close(true)

		return
	end

	if tablet.m_held then
		if not holdsTablet() then close(true) end
	elseif holdsTablet() then
		 
		tablet.m_held = true
	end
end)

 
 
if IsValid(T.TabletPanel) then
	T.TabletPanel:Remove()
	T.TabletPanel = nil
	gui.EnableScreenClicker(false)
end

