-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/cl_shop.lua





























MRP_GunShop = MRP_GunShop or {}

local ui = nil
local pui = nil    

 
 
 
local ROW_H   = 46
local SIDE_W  = 360
local FOOT_H  = 206      
local NAV_W   = 230
local BILL_W  = 420
local PAY_W   = 250
local BUY_W   = 260
local MARGIN  = 44
local GAP     = 34       

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function gold()
	return MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Warning
end

local function goldGrad()
	return MRP.Grad.Rarity and MRP.Grad.Rarity[5] or MRP.Grad.Warning
end

 
local function permaSlot()
	local slot = MRP_GunShop.Current()

	return slot ~= nil and slot.weapon.perma == true
end

 
 
 
 
 
 
 
local function editionPill(perma, x, y, h, org)
	local label = MRP.Upper((perma and org and "Arme d'organisation") or (perma and "Arme à vie") or "Prix en $")
	local icon = perma and "gold" or "money"
	local iconS = MRP.S(18)

	surface.SetFont(MRP.Font.SmallStrong)

	local tw = surface.GetTextSize(label)
	local w = MRP.S(14) + iconS + MRP.S(8) + tw + MRP.S(16)
	local r = h / 2

	if perma then
		MRP.Draw.GradientRounded(x, y, w, h, r, goldGrad())

		 
		local cycle = (RealTime() % 3) / 3
		local band = MRP.S(26)
		local bx = x - band + (w + band * 2) * math.min(cycle * 1.6, 1)

		MRP.Draw.Clip(x, y, w, h, r, function()
			MRP.Draw.Box(bx, y, band, h, MRP.Alpha(MRP.Color.White, 70))
			MRP.Draw.Box(bx + band * 0.35, y, band * 0.3, h, MRP.Alpha(MRP.Color.White, 60))
		end)

		MRP.Icon(icon, x + MRP.S(14), y + (h - iconS) / 2, iconS, MRP.Color.Ink)
		draw.SimpleText(label, MRP.Font.SmallStrong, x + MRP.S(14) + iconS + MRP.S(8), y + h / 2,
			MRP.Color.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayRaise)
		MRP.Draw.Outline(x, y, w, h, r, 1, MRP.Color.OverlayBorder)

		MRP.Icon(icon, x + MRP.S(14), y + (h - iconS) / 2, iconS, MRP.Color.OverlaySoft)
		draw.SimpleText(label, MRP.Font.SmallStrong, x + MRP.S(14) + iconS + MRP.S(8), y + h / 2,
			MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return w
end

 
 
 

 
 
 
 
 
 
 
 
 
local function owns(weapon, att)
	if weapon.perma then
		return MRP_GunShop.PermaOwnsAtt(LocalPlayer(), weapon.class, att)
	end

	local held = MRP_GunShop.Held()

	if not IsValid(held) or not MRP_Weapons then return false end

	return MRP_Weapons.Allows(held, att)
end

 
local function ownsWeapon(weapon)
	if weapon.perma then return MRP_GunShop.PermaOwns(LocalPlayer(), weapon.class) end

	return IsValid(MRP_GunShop.Held())
end

 
 
 
 
local function orgPickable(weapon)
	return weapon ~= nil and weapon.org == true and ownsWeapon(weapon)
		and MRP_Perma ~= nil and isfunction(MRP_Perma.OrgSleepOf)
		and MRP_Perma.OrgSleepOf(weapon.class) == "org_max"
end

 
 
 
 
local ORG_LINE = "Pour votre organisation : chaque membre achète la sienne"

 
local function wallet()
	local ply = LocalPlayer()
	if not IsValid(ply) or not isfunction(ply.getDarkRPVar) then return nil end

	local cash = tonumber(ply:getDarkRPVar("money"))
	if not cash then return nil end

	 
	return cash + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0)
end

 
 
 
 
 
 
local function goldWallet()
	local mine = MRP_Gold and MRP_Gold.Mien and MRP_Gold.Mien()

	if not mine or not mine.ok then
		if MRP_Gold and MRP_Gold.DemanderSiVide then MRP_Gold.DemanderSiVide() end

		return nil
	end

	return math.max(mine.coffre or 0, mine.poche or 0), mine
end





local function goldShort(slot, total, empty)
	if empty or not slot or slot.weapon.perma ~= true or ownsWeapon(slot.weapon) then return nil end
	if not (MRP_Gold and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir()) then return nil end

	local have = goldWallet()
	if not have or have >= total then return nil end

	return total - have
end

local function buyClick(self)
	if self.m_obtenir then return MRP_Gold.Obtenir("armurier", self.m_obtenir) end

	MRP_GunShop.Buy()
end


 
local function quote()
	local slot = MRP_GunShop.Current()
	if not slot then return 0, {}, 0 end

	 
	 
	return MRP_GunShop.Quote(MRP_GunShop.Held(), slot.weapon, slot.atts,
		MRP_GunShop.Packs(), LocalPlayer())
end

 
local function price(weapon, value)
	return MRP_GunShop.PriceText(weapon, value)
end

 
 
 

local function buildRow(parent, weapon, line)
	local info = MRP.Weapon.AttInfo(line.att)

	local row = parent:Add("MRPPanel")
	row:Dock(TOP)
	row:SetTall(MRP.S(ROW_H))
	row:DockMargin(0, 0, 0, MRP.S(6))
	row:SetCursor("hand")

	local icon = info and info.icon and MRP.Draw.Mat(info.icon) or nil

	row.Paint = function(self, w, h)
		local mounted = MRP_GunShop.IsMounted(line.att)
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0)

		local bg = mounted and MRP.Color.OverlayRaise or MRP.Color.OverlayGlass
		local perma = weapon.perma == true

		MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD,
			MRP.Mix(bg, MRP.Color.OverlayRaise, hover * 0.5))

		 
		 
		if perma then
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD, MRP.Alpha(gold(), 14 + hover * 16))
			MRP.Draw.RoundedBox(0, MRP.S(8), MRP.S(3), h - MRP.S(16), MRP.S(2), gold())
		end

		 
		 
		 
		if mounted then
			MRP.Draw.Outline(0, 0, w, h, MRP.Radius.MD, MRP.S(MRP.Stroke.Thin),
				perma and gold() or MRP.Color.OverlayText)
		end

		local x = MRP.S(12)

		if icon and not icon:IsError() then
			surface.SetDrawColor(MRP.Alpha(MRP.Color.White, mounted and 255 or 200))
			surface.SetMaterial(icon)
			surface.DrawTexturedRect(x, (h - MRP.S(26)) / 2, MRP.S(26), MRP.S(26))
		end

		x = x + MRP.S(38)

		draw.SimpleText(MRP_GunShop.AttName(weapon, line.att), MRP.Font.Small,
			x, h / 2 - MRP.S(9), MRP.Color.OverlayText)

		 
		 
		local owned = owns(weapon, line.att)

		if perma then
			 
			 
			local tag = owned and "acquis à vie"
				or (line.base and "d'origine")
				or (line.price <= 0 and "inclus")
				or price(weapon, line.price)
			local col = owned and MRP.Color.Success or gold()

			surface.SetFont(MRP.Font.SmallStrong)

			local tw = surface.GetTextSize(tag)
			local right = w - MRP.S(12)

			draw.SimpleText(tag, MRP.Font.SmallStrong, right, h / 2,
				col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			if not owned and line.price > 0 and not line.base then
				MRP.Icon("gold", right - tw - MRP.S(22), h / 2 - MRP.S(8), MRP.S(16), gold())
			end
		else
			local tag = owned and "possédé" or price(weapon, line.price)

			draw.SimpleText(tag, MRP.Font.Small,
				w - MRP.S(12), h / 2 - MRP.S(9),
				owned and MRP.Color.Success or MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
		end
	end

	row.OnMousePressed = function()
		MRP.Play("Select")
		MRP_GunShop.Toggle(line.att)
	end

	 
	 
	 
	if info and istable(info.description) then
		row.OnCursorEntered = function() MRP_GunShop.SetHint(info) end
		row.OnCursorExited = function() MRP_GunShop.SetHint(nil) end
	end

	return row
end

 
 
 
 
 
 
 
 
 
 
 
 
local function reserve(class)
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end

	local ammoType = MRP_GunShop.AmmoTypeOf(MRP_GunShop.Held(), class)

	if not ammoType then return nil end

	return ply:GetAmmoCount(ammoType)
end

local function buildAmmoRow(parent, weapon)
	local row = parent:Add("MRPPanel")
	row:Dock(TOP)
	row:SetTall(MRP.S(60))
	row:DockMargin(0, 0, 0, MRP.S(6))
	row:SetCursor("hand")

	row.Paint = function(self, w, h)
		local packs = MRP_GunShop.Packs()
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0)

		









		if packs > 0 then
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD, MRP.Color.OverlayRaise)
			MRP.Draw.Outline(0, 0, w, h, MRP.Radius.MD, MRP.S(MRP.Stroke.Thin), MRP.Color.OverlayText)
		else
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD,
				MRP.Mix(MRP.Color.OverlayGlass, MRP.Color.OverlayRaise, hover))
			MRP.Draw.Outline(0, 0, w, h, MRP.Radius.MD, 1, MRP.Color.Primary)
		end

		local x = MRP.S(12)
		local top = MRP.S(10)

		MRP.Icon("ammo", x, top + MRP.S(1), MRP.S(24), MRP.Color.OverlayText)

		x = x + MRP.S(36)

		draw.SimpleText(packs > 0
			and ("Munitions   %d x %d"):format(packs, weapon.ammo)
			or "Munitions", MRP.Font.Small, x, top, MRP.Color.OverlayText)

		 
		 
		 
		local have = reserve(weapon.class)

		draw.SimpleText(have
			and ("%d cartouches par recharge, %d en réserve"):format(weapon.ammo, have)
			or ("%d cartouches par recharge"):format(weapon.ammo),
			MRP.Font.Small, x, top + MRP.S(20),
			packs > 0 and MRP.Color.OverlayText or MRP.Color.OverlaySoft)

		draw.SimpleText(MRP.Money(weapon.ammoPrice * math.max(packs, 1)),
			MRP.Font.BodyStrong, w - MRP.S(12), h / 2 - MRP.S(11),
			MRP.Color.OverlayText, TEXT_ALIGN_RIGHT)
	end

	row.OnMousePressed = function(_, code)
		MRP_GunShop.AddPacks(code == MOUSE_RIGHT and -1 or 1)
	end

	row.OnCursorEntered = function()
		MRP_GunShop.SetHint({
			name = "Munitions",
			description = {
				"Clic gauche : une recharge de plus.",
				"Clic droit : une de moins.",
			},
		})
	end

	row.OnCursorExited = function() MRP_GunShop.SetHint(nil) end

	return row
end

 
 
 

















local NOTICE_MAX_W = 460      
local NOTICE_MIN_W = 280
local NOTICE_TILE = 42        
local NOTICE_ICON = 22
local NOTICE_MAX = 4
local NOTICE_LINES = 3

local notices = {}

 
local function noticeType(tone)
	local types = MRP.NotifyTypes or {}

	return types[tone] or types.info or {
		icon = "info", color = "Info", grad = "Action", title = "Information",
	}
end

 
 
 
 
 
 
function MRP_GunShop.Notice(text, tone, life)
	if not isstring(text) or text == "" then return end

	local def = noticeType(tone)

	 
	 
	local last = notices[#notices]

	if last and last.text == text and RealTime() < last.until_ then
		last.count = last.count + 1
		last.until_ = RealTime() + (tonumber(life) or 5)
		last.pop = 1

		return
	end

	notices[#notices + 1] = {
		text = text,
		def = def,
		count = 1,
		born = RealTime(),
		until_ = RealTime() + (tonumber(life) or 5),
		appear = 0,
		pop = 1,
	}

	while #notices > NOTICE_MAX do table.remove(notices, 1) end

	 
	if MRP.Play and def.sound and (not MRP.Settings
		or MRP.Settings.Get("mrp_core", "notify_sound") ~= false) then
		MRP.Play(def.sound, true)
	end
end

 
function MRP_GunShop.ClearNotices()
	notices = {}
end

 
 
 
 
function MRP_GunShop.Say(text, tone, life)
	 
	if MRP_GunShop.IsOpen() and not MRP_GunShop.IsPanel() then
		return MRP_GunShop.Notice(text, tone, life)
	end

	if MRP.Notify then MRP.Notify(text, tone, life) end
end

 
local function measureNotice(notice)
	local padX, padY = MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM)
	local tile, gap = MRP.S(NOTICE_TILE), MRP.S(MRP.Space.SM)

	local maxText = MRP.S(NOTICE_MAX_W) - padX * 2 - tile - gap
	local lines = MRP.WrapText(notice.text, MRP.Font.Small, maxText)

	while #lines > NOTICE_LINES do table.remove(lines) end

	surface.SetFont(MRP.Font.Small)

	local widest = 0

	for _, line in ipairs(lines) do
		widest = math.max(widest, (surface.GetTextSize(line)))
	end

	surface.SetFont(MRP.Font.SmallStrong)

	local titleW = (surface.GetTextSize(MRP.Upper(notice.def.title or "")))
		+ (notice.count > 1 and MRP.S(34) or 0)

	local width = math.Clamp(padX * 2 + tile + gap + math.max(widest, titleW),
		MRP.S(NOTICE_MIN_W), MRP.S(NOTICE_MAX_W))

	local height = padY * 2 + MRP.LineHeight("SmallStrong")
		+ #lines * MRP.LineHeight("Small")

	return width, math.max(height, tile + padY * 2), lines
end

 
local function paintNotice(notice, x, top)
	local width, height, lines = measureNotice(notice)

	notice.appear = MRP.Approach(notice.appear, 1, MRP.Speed.Base)
	notice.pop = MRP.Approach(notice.pop, 0, MRP.Speed.Snap)

	local leaving = math.Clamp((notice.until_ - RealTime()) / 0.35, 0, 1)
	local ease = MRP.Ease.OutCubic(notice.appear)
	local alpha = ease * leaving ^ 1.6

	if alpha < 0.01 then return height end

	 
	 
	local slide = (1 - ease) * width * 0.3 + (1 - leaving) * width * 0.45

	x = x - slide

	local radius = MRP.S(MRP.Radius.MD)
	local col = MRP.Color[notice.def.color] or MRP.Color.Primary

	MRP.Draw.Shadow(x, top, width, height, radius, MRP.Elevation.World)

	 
	 

	MRP.Draw.RoundedBox(x, top, width, height, radius,
		MRP.Alpha(MRP.Color.OverlayGlass, 212 * alpha))
	MRP.Draw.Outline(x, top, width, height, radius, MRP.S(MRP.Stroke.Hair),
		MRP.Alpha(MRP.Mix(MRP.Color.OverlayBorder, col, 0.45), 95 * alpha))

	local padX, padY = MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM)
	local tile, gap = MRP.S(NOTICE_TILE), MRP.S(MRP.Space.SM)
	local iconS = MRP.S(NOTICE_ICON)

	local tx, ty = x + padX, top + (height - tile) / 2

	 
	MRP.Draw.RoundedBox(tx, ty, tile, tile, MRP.S(MRP.Radius.SM), MRP.Alpha(col, 40 * alpha))
	MRP.Icon(notice.def.icon, tx + (tile - iconS) / 2, ty + (tile - iconS) / 2, iconS,
		MRP.Alpha(col, 255 * alpha))

	local textX = tx + tile + gap
	local lineY = top + padY

	MRP.Draw.Text(MRP.Upper(notice.def.title or ""), MRP.Font.SmallStrong, textX, lineY,
		MRP.Alpha(col, 255 * alpha))

	if notice.count > 1 then
		MRP.Draw.Text("x" .. notice.count, MRP.Font.SmallStrong,
			x + width - padX, lineY, MRP.Alpha(MRP.Color.OverlayMuted, 255 * alpha),
			TEXT_ALIGN_RIGHT)
	end

	lineY = lineY + MRP.LineHeight("SmallStrong")

	for _, line in ipairs(lines) do
		MRP.Draw.Text(line, MRP.Font.Small, textX, lineY,
			MRP.Alpha(MRP.Color.OverlayText, 255 * alpha))

		lineY = lineY + MRP.LineHeight("Small")
	end

	 
	 
	local barH = MRP.S(3)
	local left = math.Clamp((notice.until_ - RealTime())
		/ math.max(notice.until_ - notice.born, 0.01), 0, 1)

	if left > 0 and height > radius then
		local inset = radius * 0.7
		local full = width - inset * 2
		local by = top + height - barH - MRP.S(2)

		MRP.Draw.RoundedBox(x + inset, by, full * left, barH, barH / 2, MRP.Alpha(col, 255 * alpha))
	end

	return height
end

 
 
local function paintNotices(sh, x, bottom)
	x = x or MRP.S(MARGIN)
	bottom = bottom or (sh - MRP.S(FOOT_H) - MRP.S(28))

	for index = #notices, 1, -1 do
		local notice = notices[index]

		if RealTime() > notice.until_ + 0.4 then
			table.remove(notices, index)

			continue
		end

		local _, height = measureNotice(notice)

		bottom = bottom - height

		paintNotice(notice, x, bottom)

		bottom = bottom - MRP.S(MRP.Space.XS)
	end
end

 
 
 

local hint = nil

 
function MRP_GunShop.SetHint(info)
	hint = info
end

 
 
 
 
local function paintHint(x, y, maxW)
	if not hint or not istable(hint.description) then return end

	draw.SimpleText(hint.name or "", MRP.Font.SmallStrong, x, y, MRP.Color.OverlayText)

	local line = y + MRP.S(22)
	local col = MRP.Color.OverlaySoft

	for _, part in ipairs(hint.description) do
		if IsColor(part) then
			col = part
		elseif isstring(part) then
			draw.SimpleText(MRP.Cut(part, 46), MRP.Font.Small, x, line, col)

			line = line + MRP.S(17)
			col = MRP.Color.OverlaySoft
		end
	end
end

 
 
 

 
local function ownedCount(weapon)
	local owned, total = 0, 0

	for _, line in ipairs(weapon.atts or {}) do
		total = total + 1

		if owns(weapon, line.att) then owned = owned + 1 end
	end

	return owned, total
end

 
 
 
 
 
 
 
local function paintArmorGauge(weapon, x, y, w, h)
	local gain, current, cap = MRP_GunShop.ArmorGain(LocalPlayer(), weapon)
	local r = h / 2

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayTrack)

	local have = math.Clamp(current / cap, 0, 1) * w
	local add = math.Clamp(gain / cap, 0, 1) * w

	if have + add > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(have + add, h), h, r, MRP.Color.Primary)
	end

	if have > 0 then
		MRP.Draw.RoundedBox(x, y, math.max(have, h), h, r, MRP.Color.OverlayText)
	end

	return gain, current, cap
end

 
local function column(x, y, h)
	MRP.Draw.Box(x, y, 1, h, MRP.Color.OverlayBorder)
end

 
local function heading(text, x, y)
	draw.SimpleText(string.upper(text), MRP.Font.SmallStrong, x, y,
		MRP.Color.OverlaySoft)
end

 
 
 
 
 
 
 
 
local function pill(weapon, att, x, y, h)
	local info = MRP.Weapon.AttInfo(att)
	local name = MRP.Cut(MRP_GunShop.AttName(weapon, att, true), 18)
	local icon = info and info.icon and MRP.Draw.Mat(info.icon) or nil

	surface.SetFont(MRP.Font.Body)

	local tw = surface.GetTextSize(name)
	local iconW = (icon and not icon:IsError()) and MRP.S(28) or 0
	local w = MRP.S(26) + iconW + tw

	MRP.Draw.RoundedBox(x, y, w, h, MRP.Radius.Pill, MRP.Color.OverlayRaise)
	MRP.Draw.Outline(x, y, w, h, MRP.Radius.Pill, 1, MRP.Color.OverlayBorder)

	local tx = x + MRP.S(13)

	if iconW > 0 then
		surface.SetDrawColor(MRP.Color.White)
		surface.SetMaterial(icon)
		surface.DrawTexturedRect(tx, y + (h - MRP.S(23)) / 2, MRP.S(23), MRP.S(23))

		tx = tx + iconW
	end

	draw.SimpleText(name, MRP.Font.Body, tx, y + h / 2 - MRP.S(11),
		MRP.Color.OverlayText)

	return w
end

 
 
 

 
 
 
 
 
function MRP_GunShop.FreeRect()
	local sw, sh = ScrW(), ScrH()
	local margin = MRP.S(MARGIN)

	return margin,
		MRP.S(48) + MRP.S(110),
		sw - MRP.S(SIDE_W) - margin * 2,
		sh - MRP.S(FOOT_H) - MRP.S(28)
end

function MRP_GunShop.CloseUI()
	if IsValid(ui) then ui:Remove() end

	if IsValid(pui) then
		pui.m_shopClosing = true
		pui:Remove()
	end

	ui = nil
	pui = nil
	hint = nil

	MRP_GunShop.ClearNotices()
end

function MRP_GunShop.OpenUI()
	MRP_GunShop.CloseUI()

	local sw, sh = ScrW(), ScrH()
	local footH = MRP.S(FOOT_H)

	ui = vgui.Create("MRPPanel")
	ui:SetSize(sw, sh)
	ui:SetPos(0, 0)
	ui:MakePopup()

	 
	 
	ui:SetKeyboardInputEnabled(false)

	 
	 
	ui.Paint = function(self, w, h)
		






		local k = MRP.Motion(self, "gold", permaSlot() and 1 or 0)

		if k > 0.01 then
			local inset = MRP.S(10)

			surface.SetAlphaMultiplier(k)

			MRP.Draw.GradientOutline(inset, inset, w - inset * 2, h - inset * 2,
				MRP.S(MRP.Radius.XXL), MRP.S(MRP.Stroke.Medium), goldGrad())

			surface.SetAlphaMultiplier(1)
		end

		paintNotices(h)
	end

	







	ui.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end

		self.dragging = true
		self.dragX, self.dragY = gui.MousePos()
	end

	ui.OnMouseReleased = function(self)
		self.dragging = false
	end

	











	ui.OnMouseWheeled = function(_, delta)
		MRP_GunShop.Zoom(delta)

		return true
	end

	ui.Think = function(self)
		if not self.dragging then return end

		 
		 
		 
		if not input.IsMouseDown(MOUSE_LEFT) then
			self.dragging = false

			return
		end

		local mx, my = gui.MousePos()
		local dx, dy = mx - self.dragX, my - self.dragY

		if dx == 0 and dy == 0 then return end

		self.dragX, self.dragY = mx, my

		MRP_GunShop.Orbit(dx, dy)
	end

	 
	ui.Head = ui:Add("MRPPanel")
	ui.Head:SetPos(MRP.S(MARGIN), MRP.S(48))
	ui.Head:SetSize(sw - MRP.S(SIDE_W) - MRP.S(MARGIN * 3), MRP.S(110))
	ui.Head:SetMouseInputEnabled(false)
	ui.Head.Paint = function(_, w, h)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		local perma = slot.weapon.perma == true

		draw.SimpleText(MRP_GunShop.DisplayName(slot.weapon), MRP.Font.H1,
			0, 0, MRP.Color.OverlayText)

		




		local pillH = MRP.S(30)
		local y = MRP.S(50)
		local org = slot.weapon.org == true
		local x = editionPill(perma, 0, y + MRP.S(4), pillH, org) + MRP.S(16)

		if perma then
			local owned = ownsWeapon(slot.weapon)
			 
			local wprice = MRP_GunShop.WeaponPrice(slot.weapon, true)
			local text = (owned and (org and "Possédée" or "Possédée à vie"))
				or (wprice and price(slot.weapon, wprice))
				or "Retirée de la vente"
			local iconS = MRP.S(30)

			MRP.Icon("gold", x, y + MRP.S(4), iconS, gold())

			MRP.Draw.TextGradient(text, MRP.Font.MoneyMedium, x + iconS + MRP.S(10), y,
				goldGrad())

			 
			 
			local need = MRP_GunShop.LineLevel(slot.weapon)
			local short = MRP_GunShop.LevelShort(LocalPlayer(), slot.weapon) ~= nil

			if need > 0 and (short or not owned) then
				surface.SetFont(MRP.Font.MoneyMedium)

				local tw, th = surface.GetTextSize(text)

				draw.SimpleText(("Niveau %d requis"):format(need), MRP.Font.SmallStrong,
					x + iconS + MRP.S(10) + tw + MRP.S(16), y + th / 2,
					short and MRP.Color.Danger or MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			draw.SimpleText(MRP.Money(slot.weapon.price), MRP.Font.MoneyMedium,
				x, y, MRP.Color.OverlaySoft)
		end

		 
		 
		 
		paintHint(0, MRP.S(94), w)

		if org and perma and not (hint and istable(hint.description)) then
			draw.SimpleText(MRP.Truncate(ORG_LINE, MRP.Font.Small, w), MRP.Font.Small,
				0, MRP.S(94), MRP.Color.OverlaySoft)
		end
	end

	 
	ui.Side = ui:Add("MRPScrollPanel")
	ui.Side:SetPos(sw - MRP.S(SIDE_W) - MRP.S(MARGIN), MRP.S(48))
	ui.Side:SetSize(MRP.S(SIDE_W), sh - footH - MRP.S(80))

	 
	









	local navX = MRP.S(MARGIN)
	local navW = MRP.S(NAV_W)
	local payX = sw - MRP.S(BUY_W + MARGIN) - MRP.S(PAY_W) - MRP.S(GAP)
	local billX = payX - MRP.S(BILL_W) - MRP.S(GAP)
	local confX = navX + navW + MRP.S(GAP)
	local confW = billX - confX - MRP.S(GAP)

	ui.Foot = ui:Add("MRPPanel")
	ui.Foot:SetSize(sw, footH)
	ui.Foot:SetPos(0, sh - footH)
	ui.Foot.Paint = function(_, w, h)
		MRP.Draw.Box(0, 0, w, h, MRP.Alpha(MRP.Color.OverlayBg, 232))

		 
		 
		 
		if permaSlot() then
			MRP.Draw.GradientBox(0, 0, w, MRP.S(3), goldGrad(), 0)
		else
			MRP.Draw.Box(0, 0, w, math.max(1, MRP.S(1)), MRP.Color.OverlayBorder)
		end

		local top, tall = MRP.S(24), h - MRP.S(48)

		column(confX - MRP.S(GAP) / 2, top, tall)
		column(billX - MRP.S(GAP) / 2, top, tall)
		column(payX - MRP.S(GAP) / 2, top, tall)
	end

	 
	ui.Prev = ui.Foot:Add("MRPButton")
	ui.Prev:SetSize(MRP.S(54), MRP.S(54))
	ui.Prev:SetPos(navX, MRP.S(52))
	ui.Prev:SetVariant("ghost")
	ui.Prev:SetIcon("chevronleft")
	ui.Prev:SetLabel("")
	ui.Prev.DoClick = function() MRP_GunShop.Step(-1) end

	ui.Next = ui.Foot:Add("MRPButton")
	ui.Next:SetSize(MRP.S(54), MRP.S(54))
	ui.Next:SetPos(navX + navW - MRP.S(54), MRP.S(52))
	ui.Next:SetVariant("ghost")
	ui.Next:SetIcon("chevronright")
	ui.Next:SetLabel("")
	ui.Next.DoClick = function() MRP_GunShop.Step(1) end

	ui.Nav = ui.Foot:Add("MRPPanel")
	ui.Nav:SetPos(navX + MRP.S(54), MRP.S(50))
	ui.Nav:SetSize(navW - MRP.S(108), MRP.S(60))
	ui.Nav:SetMouseInputEnabled(false)
	ui.Nav.Paint = function(_, w, h)
		draw.SimpleText(("%d / %d"):format(MRP_GunShop.Index(), MRP_GunShop.Count()),
			MRP.Font.H2, w / 2, 0, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)

		local perma = permaSlot()

		draw.SimpleText(perma and "vitrine à vie" or "vitrine", MRP.Font.Small, w / 2, MRP.S(36),
			perma and gold() or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
	end

	















	local robbable = MRP.Vendor and MRP.Vendor.RobEnabled and MRP.Vendor.RobEnabled()
		and not (MRP_GunShop.IsUnderground and MRP_GunShop.IsUnderground(MRP_GunShop.OpenShop))

	ui.Quit = ui.Foot:Add("MRPButton")
	ui.Quit:SetVariant("ghost")
	ui.Quit:SetLabel("Quitter")
	ui.Quit.DoClick = function() MRP_GunShop.CloseScene() end

	if robbable then
		local gap = MRP.S(MRP.Space.XS)
		local half = (navW - gap) / 2

		ui.Quit:SetButtonSize("sm")
		ui.Quit:SetSize(half, MRP.S(42))
		ui.Quit:SetPos(navX, MRP.S(120))

		ui.Rob = ui.Foot:Add("MRPButton")
		ui.Rob:SetVariant("danger")
		ui.Rob:SetLabel("Braquer")
		ui.Rob:SetButtonSize("sm")
		ui.Rob:SetSize(half, MRP.S(42))
		ui.Rob:SetPos(navX + half + gap, MRP.S(120))
		ui.Rob:MRPTooltip("Le serveur vérifiera que vous êtes en état de le faire")
		ui.Rob.DoClick = function()
			MRP.Vendor.AskRob(function() MRP_GunShop.CloseScene() end)
		end
	else
		ui.Quit:SetIcon("close")
		ui.Quit:SetSize(MRP.S(140), MRP.S(40))
		ui.Quit:SetPos(navX, MRP.S(122))
		ui.Quit:SizeToLabel()
	end

	ui.Hint = ui.Foot:Add("MRPPanel")
	ui.Hint:SetPos(navX, MRP.S(170))
	ui.Hint:SetSize(navW + MRP.S(220), MRP.S(22))
	ui.Hint:SetMouseInputEnabled(false)
	ui.Hint.Paint = function(_, w, h)
		draw.SimpleText("Molette pour zoomer, clic glissé pour tourner",
			MRP.Font.Small, 0, 0, MRP.Color.OverlayMuted)
	end

	 
	ui.Conf = ui.Foot:Add("MRPPanel")
	ui.Conf:SetPos(confX, MRP.S(26))
	ui.Conf:SetSize(confW, footH - MRP.S(52))
	ui.Conf:SetMouseInputEnabled(false)
	ui.Conf.Paint = function(self, w, h)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		 
		if MRP_GunShop.IsArmor(slot.weapon) then
			heading("Protection", 0, 0)

			local gain, current, cap = paintArmorGauge(slot.weapon,
				0, MRP.S(84), math.min(w, MRP.S(360)), MRP.S(12))

			draw.SimpleText(("+%d points d'armure"):format(slot.weapon.armor),
				MRP.Font.H2, 0, MRP.S(30), MRP.Color.OverlayText)

			draw.SimpleText(gain <= 0
					and ("Armure pleine : %d sur %d"):format(current, cap)
					or (gain < slot.weapon.armor
						and ("Vous en avez %d : l'achat en ajoute %d (plafond %d)"):format(current, gain, cap)
						or ("Vous en avez %d sur %d"):format(current, cap)),
				MRP.Font.Small, 0, MRP.S(106),
				gain <= 0 and MRP.Color.Danger or MRP.Color.OverlaySoft)

			return
		end

		heading("Configuration", 0, 0)

		 
		 
		local x, y = 0, MRP.S(30)
		local ph = MRP.S(38)

		if #slot.atts == 0 then
			 
			 
			MRP.Draw.Slot(0, y, math.min(w, MRP.S(460)), MRP.S(60), "tool", "Arme nue",
				"Choisissez vos accessoires à droite", true)
		else
			for _, att in ipairs(slot.atts) do
				local pw = pill(slot.weapon, att, x, y, ph)

				x = x + pw + MRP.S(10)

				if x > w - MRP.S(110) then
					x, y = 0, y + ph + MRP.S(10)

					if y > h - ph - MRP.S(34) then break end
				end
			end
		end

		 
		 
		 
		local owned, total = ownedCount(slot.weapon)

		if total > 0 then
			local by = h - MRP.S(12)
			local bw = math.min(w, MRP.S(300))

			draw.SimpleText(("%d des %d accessoires possédés"):format(owned, total),
				MRP.Font.Small, 0, by - MRP.S(26), MRP.Color.OverlaySoft)

			







			local gap = MRP.S(4)

			 
			 
			 
			if total > 30 then
				gap = math.max(1, MRP.S(1))
				bw = w
			end

			local seg = math.max(1, (bw - gap * (total - 1)) / total)
			local segH = MRP.S(9)

			for index = 1, total do
				local x = (index - 1) * (seg + gap)

				if index <= owned then
					MRP.Draw.RoundedBox(x, by, seg, segH, segH / 2,
						MRP.Color.OverlayText)
				else
					MRP.Draw.RoundedBox(x, by, seg, segH, segH / 2,
						MRP.Color.OverlayTrack)
				end
			end
		end
	end

	 
	ui.Bill = ui.Foot:Add("MRPPanel")
	ui.Bill:SetPos(billX, MRP.S(26))
	ui.Bill:SetSize(MRP.S(BILL_W), footH - MRP.S(52))
	ui.Bill:SetMouseInputEnabled(false)
	ui.Bill.Paint = function(_, w, h)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		heading("Panier", 0, 0)

		local _, detail = quote()
		local y = MRP.S(30)

		 
		 
		 
		local held = ownsWeapon(slot.weapon)

		draw.SimpleText(MRP.Cut(MRP_GunShop.DisplayName(slot.weapon), 24),
			MRP.Font.BodyStrong, 0, y, MRP.Color.OverlayText)

		local wprice = MRP_GunShop.WeaponPrice(slot.weapon, true)

		draw.SimpleText(held and ((slot.weapon.org and "possédée") or (slot.weapon.perma and "à vie") or "possédée")
				or (wprice and price(slot.weapon, wprice)) or "retirée",
			MRP.Font.BodyStrong, w, y,
			(slot.weapon.perma and gold()) or (held and MRP.Color.Success) or MRP.Color.OverlayText,
			TEXT_ALIGN_RIGHT)

		y = y + MRP.S(28)

		for _, entry in ipairs(detail) do
			 
			 
			if y > h - MRP.S(24) then
				local rest = #detail - (y - MRP.S(58)) / MRP.S(24)

				draw.SimpleText(("et %d de plus"):format(math.max(math.floor(rest), 1)),
					MRP.Font.Small, MRP.S(16), y, MRP.Color.OverlayMuted)

				return
			end

			local label = entry.ammo
				and ("Munitions   %d cartouches"):format(entry.rounds)
				or MRP.Cut(MRP_GunShop.AttName(slot.weapon, entry.att), 26)

			draw.SimpleText(label, MRP.Font.Body, MRP.S(16), y, MRP.Color.OverlaySoft)

			local goldLine = slot.weapon.perma and not entry.cash and not entry.owned

			draw.SimpleText(entry.owned and "possédé"
					or (entry.cash and MRP.Money(entry.price))
					or (entry.base and "d'origine")
					or (slot.weapon.perma and entry.price <= 0 and "inclus")
					or price(slot.weapon, entry.price),
				MRP.Font.Body, w, y,
				entry.owned and MRP.Color.Success or (goldLine and gold()) or MRP.Color.OverlayText,
				TEXT_ALIGN_RIGHT)

			y = y + MRP.S(24)
		end
	end

	 
	ui.Total = ui.Foot:Add("MRPPanel")
	ui.Total:SetPos(payX, MRP.S(26))
	ui.Total:SetSize(MRP.S(PAY_W), footH - MRP.S(52))
	ui.Total:SetMouseInputEnabled(false)
	ui.Total.m_shown = 0
	ui.Total.Paint = function(self, w, h)
		local slot = MRP_GunShop.Current()
		local total, _, cash = quote()
		local perma = slot and slot.weapon.perma

		 
		 
		 
		 
		if self.m_perma ~= perma then
			self.m_perma = perma
			self.m_shown = total
		end

		 
		 
		if perma then
			self.m_shown = total
		else
			self.m_shown = MRP.Approach(self.m_shown, total, MRP.Speed.Fast)

			if math.abs(self.m_shown - total) < 1 then self.m_shown = total end
		end

		heading("Total", 0, 0)

		if not perma then
			local cash = wallet()
			local short = cash ~= nil and cash < total

			draw.SimpleText(MRP.Money(math.Round(self.m_shown)), MRP.Font.MoneyLarge,
				0, MRP.S(28), short and MRP.Color.Danger or MRP.Color.OverlayText)

			if cash then
				draw.SimpleText(short
						and ("il manque " .. MRP.Money(total - cash))
						or ("en poche " .. MRP.Money(cash)),
					MRP.Font.BodyStrong, 0, MRP.S(86),
					short and MRP.Color.Danger or MRP.Color.OverlaySoft)
			end

			return
		end

		






		local have, mine = goldWallet()
		local money = wallet()
		local shortGold = have ~= nil and have < total
		local shortCash = money ~= nil and money < cash

		 
		local iconS = MRP.S(34)

		MRP.Icon("gold", 0, MRP.S(36), iconS, shortGold and MRP.Color.Danger or gold())

		if shortGold then
			draw.SimpleText(price(slot.weapon, total), MRP.Font.MoneyLarge,
				iconS + MRP.S(10), MRP.S(28), MRP.Color.Danger)
		else
			MRP.Draw.TextGradient(price(slot.weapon, total), MRP.Font.MoneyLarge,
				iconS + MRP.S(10), MRP.S(28), goldGrad())
		end

		local line

		if cash > 0 then
			line = { "+ " .. MRP.Money(cash) .. " de munitions", shortCash }
		elseif not mine then
			line = { "Gold indisponible", true }
		elseif shortGold then
			line = { "il manque " .. price(slot.weapon, total - have), true }
		else
			line = { "coffre " .. price(slot.weapon, mine.coffre or 0)
				.. "   poche " .. price(slot.weapon, mine.poche or 0), false }
		end

		draw.SimpleText(line[1], MRP.Font.BodyStrong, 0, MRP.S(86),
			line[2] and MRP.Color.Danger or MRP.Color.OverlaySoft)
	end

	ui.Buy = ui.Foot:Add("MRPButton")
	ui.Buy:SetSize(MRP.S(BUY_W), MRP.S(68))
	ui.Buy:SetPos(sw - MRP.S(BUY_W + MARGIN), MRP.S(58))
	ui.Buy:SetLabel("Acheter")
	ui.Buy:SetIcon("money")
	ui.Buy.DoClick = buyClick

	






	ui.Buy.Think = function(self)
		local slot = MRP_GunShop.Current()
		local total, _, cash, retired = quote()
		local armor = slot ~= nil and MRP_GunShop.IsArmor(slot.weapon)

		 
		 
		local full = armor and MRP_GunShop.ArmorGain(LocalPlayer(), slot.weapon) <= 0
		 
		 
		local need = slot ~= nil and not ownsWeapon(slot.weapon)
			and MRP_GunShop.LevelShort(LocalPlayer(), slot.weapon) or nil
		 
		 
		local orgNo = slot ~= nil and not ownsWeapon(slot.weapon)
			and MRP_GunShop.OrgShort(LocalPlayer(), slot.weapon) or nil
		 
		 
		local pick = slot ~= nil and orgPickable(slot.weapon) and total <= 0 and cash <= 0
		local empty = not pick and (need ~= nil or orgNo ~= nil or full or retired or (not armor and total <= 0 and cash <= 0))

		 
		 
		 
		local label = (pick and "Porter celle-ci") or (need and ("Niveau %d requis"):format(need)) or orgNo
			or (full and "Armure pleine") or (retired and "Retirée de la vente")
			or (empty and "Rien à acheter")
			or (slot and slot.weapon.perma and not ownsWeapon(slot.weapon)
				and (slot.weapon.org and "Acheter en Gold" or "Acheter à vie"))
			or "Acheter"

		local perma = slot ~= nil and slot.weapon.perma == true
		local short = goldShort(slot, total, empty)

		self.m_obtenir = short
		if short then label = "Obtenir du Gold" end

		if self.m_label == label and self.m_perma == perma then return end

		self.m_label = label
		self.m_perma = perma

		self:SetEnabled(not empty)
		self:SetLabel(label)

		 
		 
		self:SetGradient(perma and goldGrad() or nil)
		self:SetIcon(perma and "gold" or "money")
	end

	MRP_GunShop.RefreshUI()
end

 
 
 
 
 
 
local function fillSide(side, slot)
	side:Clear()
	hint = nil

	local shown = 0

	




	if MRP_GunShop.IsArmor(slot.weapon) then
		local title = side:Add("MRPLabel")
		title:Dock(TOP)
		title:DockMargin(0, 0, 0, MRP.S(8))
		title:SetRole("Label")
		title:SetUppercase(true)
		title:SetColor(MRP.Color.OverlayMuted)
		title:SetText("Armure")

		local card = side:Add("MRPPanel")
		card:Dock(TOP)
		card:SetTall(MRP.S(150))
		card:SetMouseInputEnabled(false)
		card.Paint = function(_, w, h)
			local r = MRP.S(MRP.Radius.LG)
			local pad = MRP.S(14)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayGlass)
			MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Color.OverlayBorder)

			MRP.Icon("shield", pad, pad, MRP.S(28), MRP.Color.OverlayText)

			draw.SimpleText(("+%d points"):format(slot.weapon.armor), MRP.Font.H2,
				pad + MRP.S(40), pad - MRP.S(2), MRP.Color.OverlayText)

			local gain, current, cap = paintArmorGauge(slot.weapon, pad, pad + MRP.S(50),
				w - pad * 2, MRP.S(10))

			draw.SimpleText(("Vous portez %d sur %d"):format(current, cap), MRP.Font.Small,
				pad, pad + MRP.S(70), MRP.Color.OverlaySoft)

			draw.SimpleText(gain <= 0 and "Déjà au plafond : rien à ajouter."
					or ("Cet achat ajoute %d point(s)."):format(gain),
				MRP.Font.SmallStrong, pad, pad + MRP.S(92),
				gain <= 0 and MRP.Color.Danger or MRP.Color.OverlayText)
		end

		local note = side:Add("MRPLabel")
		note:Dock(TOP)
		note:DockMargin(0, MRP.S(10), 0, 0)
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetColor(MRP.Color.OverlayMuted)
		note:SetText(("L'armurier ne monte jamais au-delà de %d points. Un gilet acheté "
			.. "presque plein n'ajoute que ce qui manque, au même prix."):format(MRP_GunShop.ArmorCap()))

		return
	end

	




	if slot.weapon.perma then
		local org = slot.weapon.org == true
		local card = side:Add("MRPPanel")
		card:Dock(TOP)
		card:SetTall(MRP.S(org and 124 or 104))
		card:DockMargin(0, 0, 0, MRP.S(16))
		card:SetMouseInputEnabled(false)
		card.Paint = function(_, w, h)
			local r = MRP.S(MRP.Radius.LG)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(gold(), 30))
			MRP.Draw.GradientOutline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), goldGrad())

			local tile = MRP.S(44)
			local pad = MRP.S(14)

			MRP.Draw.GradientRounded(pad, pad, tile, tile, MRP.S(MRP.Radius.MD), goldGrad())
			MRP.Icon(org and "users" or "gold", pad + MRP.S(10), pad + MRP.S(10), tile - MRP.S(20),
				MRP.Color.Ink)

			local tx = pad + tile + MRP.S(12)

			 
			 
			draw.SimpleText(MRP.Upper(org and "Édition d'organisation" or "Édition à vie"),
				MRP.Font.SmallStrong, tx, pad, gold())
			draw.SimpleText(org and "Payée une fois en Gold, par vous," or "Payée une fois en Gold,",
				MRP.Font.Small, tx, pad + MRP.S(22), MRP.Color.OverlayText)
			draw.SimpleText(org and "portée tant que vous êtes membre." or "elle revient à chaque apparition.",
				MRP.Font.Small, tx, pad + MRP.S(40), MRP.Color.OverlayText)

			if org then
				draw.SimpleText("Saisie par la police : rendue à la réapparition.", MRP.Font.Small,
					pad, h - pad - MRP.S(36), MRP.Color.OverlaySoft)
			end

			draw.SimpleText("Options acquises à vie, interchangeables ici.", MRP.Font.Small,
				pad, h - pad - MRP.S(16), MRP.Color.OverlaySoft)
		end
	end

	 
	 
	if MRP_GunShop.AmmoPacks(slot.weapon, 1) > 0 then
		local title = side:Add("MRPLabel")
		title:Dock(TOP)
		title:DockMargin(0, 0, 0, MRP.S(8))
		title:SetRole("Label")
		title:SetUppercase(true)
		title:SetColor(MRP.Color.OverlayMuted)
		title:SetText("Recharges")

		buildAmmoRow(side, slot.weapon)

		shown = shown + 1
	end

	for _, group in ipairs(MRP.Weapon.Slots(slot.weapon.class)) do
		 
		 
		local lines = {}

		for _, att in ipairs(group.atts) do
			local line = MRP_GunShop.AttOf(slot.weapon, att)

			if line then lines[#lines + 1] = line end
		end

		if #lines > 0 then
			local title = side:Add("MRPLabel")
			title:Dock(TOP)
			title:DockMargin(0, shown > 0 and MRP.S(16) or 0, 0, MRP.S(8))
			title:SetRole("Label")
			title:SetUppercase(true)
			title:SetColor(MRP.Color.OverlayMuted)

			 
			 
			title:SetText(MRP.Weapon.SlotLabel(slot.weapon.class, group))

			for _, line in ipairs(lines) do
				buildRow(side, slot.weapon, line)
				shown = shown + 1
			end
		end
	end

	if shown == 0 then
		local empty = side:Add("MRPPlaceholder")
		empty:Dock(TOP)
		empty:SetOverlay(true)
		empty:SetIcon("tool")
		empty:SetTitle("Aucun accessoire")
		empty:SetText("Cette arme se vend telle quelle")
	end
end

function MRP_GunShop.RefreshUI()
	local slot = MRP_GunShop.Current()
	if not slot then return end

	if IsValid(ui) then fillSide(ui.Side, slot) end

	if IsValid(pui) then
		fillSide(pui.Side, slot)

		if pui.OnSlotChanged then pui:OnSlotChanged() end
	end
end

 
 
 
 
 
 
 
 
 
 
 
 

local P_LIST_W = 340
local P_SIDE_W = 390
local P_ROW_H  = 66

 
local TYPES = {
	{ "pistol", "Pistolets" }, { "revolver", "Pistolets" },
	{ "submachine", "Pistolets-mitrailleurs" }, { "smg", "Pistolets-mitrailleurs" },
	{ "pdw", "Pistolets-mitrailleurs" },
	{ "shotgun", "Fusils à pompe" },
	{ "sniper", "Précision" }, { "marksman", "Précision" }, { "dmr", "Précision" },
	{ "machine gun", "Mitrailleuses" }, { "lmg", "Mitrailleuses" },
	{ "rifle", "Fusils" }, { "carbine", "Fusils" },
}

local typeCache = {}

local function weaponType(class)
	if typeCache[class] then return typeCache[class] end
	if class == MRP_GunShop.ArmorClass then return "Protection" end

	local swep = weapons.Get(class)
	local raw = string.lower(tostring(swep and (swep.Type or swep.Category) or ""))
	local label = "Autres"

	for _, t in ipairs(TYPES) do
		if string.find(raw, t[1], 1, true) then label = t[2] break end
	end

	typeCache[class] = label

	return label
end

 
 
local function weaponFacts(class)
	local swep = weapons.Get(class)
	local p = swep and swep.Primary
	if not istable(p) then return {} end

	local out = {}
	local dmg, shots = tonumber(p.Damage), tonumber(p.NumShots) or 1

	if dmg and dmg > 0 then
		out[#out + 1] = { "Dégâts", shots > 1 and ("%d × %d"):format(dmg, shots) or tostring(math.Round(dmg)) }
	end

	local rpm = tonumber(p.RPM)
	if rpm and rpm > 0 then out[#out + 1] = { "Cadence", ("%d coups/min"):format(rpm) } end

	local clip = tonumber(p.ClipSize)
	if clip and clip > 0 then out[#out + 1] = { "Chargeur", ("%d"):format(clip) } end

	local range = tonumber(p.Range)
	if range and range > 0 then out[#out + 1] = { "Portée", ("%d m"):format(math.Round(range * 0.01905)) } end

	return out
end

 
local function armorFacts(line)
	local _, current, cap = MRP_GunShop.ArmorGain(LocalPlayer(), line)

	return {
		{ "Armure", ("+%d points"):format(line.armor or 0) },
		{ "Plafond", ("%d points"):format(cap) },
		{ "Vous portez", tostring(current) },
	}
end

 
local function listPrice(weapon)
	local value = MRP_GunShop.WeaponPrice(weapon, true)

	if not value then return "retirée" end

	return price(weapon, value)
end

 
local function visibleRect(panel) return MRP.VisibleRect(panel) end

 
 
 
 
local function buildViewer(parent)
	local view = vgui.Create("Panel", parent)
	view:SetCursor("sizeall")
	view.m_yaw, view.m_pitch, view.m_zoom = -20, 12, 1

	view.Recenter = function(self)
		self.m_yaw, self.m_pitch, self.m_zoom = -20, 12, 1
	end

	view.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end

		self.m_drag = true
		self.m_mx, self.m_my = gui.MousePos()
	end

	view.OnMouseReleased = function(self) self.m_drag = false end

	view.OnMouseWheeled = function(self, delta)
		self.m_zoom = math.Clamp(self.m_zoom * (1 - delta * 0.1), 0.45, 1.8)

		return true
	end

	view.Think = function(self)
		if not self.m_drag then return end

		if not input.IsMouseDown(MOUSE_LEFT) then self.m_drag = false return end

		local mx, my = gui.MousePos()

		self.m_yaw = (self.m_yaw - (mx - self.m_mx) * 0.4) % 360
		self.m_pitch = math.Clamp(self.m_pitch + (my - self.m_my) * 0.3, -60, 75)
		self.m_mx, self.m_my = mx, my
	end

	view.Paint = function(self, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.Sunken)

		local slot = MRP_GunShop.Current()
		local display = slot and slot.display
		if not display then return end

		local mins, maxs = display:TightBounds()
		if not mins then return end

		local cx, cy, cx2, cy2 = visibleRect(self)
		if cx2 <= cx or cy2 <= cy then return end

		 
		 
		local ang = Angle(0, 180, 0)
		local center = LocalToWorld((mins + maxs) / 2, angle_zero, vector_origin, ang)

		display:SetTransform(-center, ang, 1)

		local size = math.max((maxs - mins):Length(), 4)
		local aspect = w / math.max(h, 1)
		local dist = math.max(size * 0.95, size * 0.55 * aspect) / (2 * math.tan(math.rad(15)))
			* self.m_zoom

		local camPos = Angle(-self.m_pitch, 90 + self.m_yaw, 0):Forward() * dist
		local x, y = self:LocalToScreen(0, 0)

		render.SetScissorRect(cx, cy, cx2, cy2, true)
		cam.Start3D(camPos, (-camPos):Angle(), 30, x, y, w, h, 1, dist * 4)
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(0.55, 0.55, 0.6)
			render.SetModelLighting(BOX_TOP, 1, 1, 1)
			render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.9)

			 
			 
			pcall(display.Draw, display)

			render.SuppressEngineLighting(false)
		cam.End3D()
		render.SetScissorRect(0, 0, 0, 0, false)

		 
		local att = MRP_GunShop.TakePendingFocus()

		if att then MRP_GunShop.FocusAtt(att) end

		 
		if hint and istable(hint.description) then
			local pad = MRP.S(MRP.Space.SM)
			local lines = 1

			for _, part in ipairs(hint.description) do
				if isstring(part) then lines = lines + 1 end
			end

			local bh = pad * 2 + MRP.S(22) + MRP.S(17) * (lines - 1)
			local bw = math.min(w - pad * 2, MRP.S(440))

			MRP.Draw.RoundedBox(pad, h - bh - pad, bw, bh, MRP.S(MRP.Radius.MD),
				MRP.Alpha(MRP.Color.OverlayBg, 235))

			paintHint(pad * 2, h - bh, bw - pad * 2)
		end
	end

	return view
end

 




local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end














local THUMB_W, THUMB_H = 92, 56           
local THUMB_RT_W, THUMB_RT_H = 256, 156    
local THUMB_TIMEOUT = 4                    

MRP_GunShop.Thumbs = MRP_GunShop.Thumbs or {}    

local thumbQueue, thumbQueued, thumbJob = {}, {}, nil

 
function MRP_GunShop.QueueThumb(class, first)
	if not isstring(class) or MRP_GunShop.Thumbs[class] or class == MRP_GunShop.ArmorClass then return end
	if thumbJob and thumbJob.class == class then return end

	if thumbQueued[class] then
		if not first then return end

		for i, c in ipairs(thumbQueue) do
			if c == class then table.remove(thumbQueue, i) break end
		end
	end

	thumbQueued[class] = true

	if first then table.insert(thumbQueue, 1, class) else thumbQueue[#thumbQueue + 1] = class end
end

local function thumbTarget(class)
	local name = "mrp_gunshop_vignette_" .. class
	local rt = GetRenderTargetEx(name, THUMB_RT_W, THUMB_RT_H, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE, bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)

	return rt, CreateMaterial(name .. "_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
	})
end

local function thumbShoot(job)
	render.PushRenderTarget(job.rt)
	render.SetWriteDepthToDestAlpha(false)

	local ok = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)

		job.view:PhotoScene(THUMB_RT_W, THUMB_RT_H, THUMB_W, THUMB_H)
	end)

	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()

	return ok
end

local function thumbEnd(job, mat)
	if IsValid(job.view) then job.view:Remove() end

	MRP_GunShop.Thumbs[job.class] = mat and { mat = mat } or { failed = true }
	thumbJob = nil
end

 
 
 
hook.Add("PostRender", "mrp_gunshop.Vignettes", function()
	if not thumbJob then
		local class = table.remove(thumbQueue, 1)
		if not class then return end

		thumbQueued[class] = nil

		if MRP_GunShop.Thumbs[class] then return end

		local view = vgui.GetControlTable("MRPWeaponView") and vgui.Create("MRPWeaponView")
		if not IsValid(view) then MRP_GunShop.Thumbs[class] = { failed = true } return end

		view:SetVisible(false)
		view:SetSize(THUMB_W, THUMB_H)
		view:SetWeapon(class)

		if not view:HasWeapon() then view:Remove() MRP_GunShop.Thumbs[class] = { failed = true } return end

		local rt, mat = thumbTarget(class)

		thumbJob = { class = class, view = view, rt = rt, mat = mat, started = SysTime(), after = 0 }

		return
	end

	local job = thumbJob

	if not IsValid(job.view) then return thumbEnd(job) end
	if not thumbShoot(job) then return thumbEnd(job) end

	 
	if job.view:PhotoReady() then
		job.after = job.after + 1

		if job.after >= 3 then return thumbEnd(job, job.mat) end
	elseif SysTime() - job.started > THUMB_TIMEOUT then
		return thumbEnd(job)
	end
end)

 
local function warmThumbs()
	if MRP_GunShop.PullCatalog then MRP_GunShop.PullCatalog() end

	for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
		if not MRP_GunShop.IsArmor(weapon) then MRP_GunShop.QueueThumb(weapon.class) end
	end
end

hook.Add("InitPostEntity", "mrp_gunshop.Vignettes", function()
	timer.Simple(20, warmThumbs)
end)

 
if IsValid(LocalPlayer()) then timer.Simple(1, warmThumbs) end

local THUMB = {}

function THUMB:Init()
	self:SetMouseInputEnabled(false)
end

function THUMB:SetWeapon(class)
	self.m_class = class
	MRP_GunShop.QueueThumb(class, true)
end

function THUMB:Paint(w, h)
	local t = MRP_GunShop.Thumbs[self.m_class]

	if t and t.mat then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(t.mat)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		 
		if not t then MRP_GunShop.QueueThumb(self.m_class, true) end

		local ic = math.min(w, h) * 0.5
		MRP.Icon("shield", (w - ic) / 2, (h - ic) / 2, ic, MRP.Color.TextMuted)
	end
end

vgui.Register("MRPGunShopThumb", THUMB, "Panel")

local function buildListRow(parent, slot, index)
	local row = parent:Add("DButton")
	row:Dock(TOP)
	row:SetTall(MRP.S(P_ROW_H))
	row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XXS))
	row:SetText("")
	row.m_slot, row.m_index = slot, index

	local thumbW = MRP.S(92)

	if MRP_GunShop.IsArmor(slot.weapon) then
		 
		local thumb = vgui.Create("ModelImage", row)
		thumb:SetPos(MRP.S(6), MRP.S(5))
		thumb:SetSize(math.min(thumbW, MRP.S(P_ROW_H) - MRP.S(10)), MRP.S(P_ROW_H) - MRP.S(10))
		thumb:SetModel(slot.weapon.model)
		thumb:SetMouseInputEnabled(false)
	else
		 
		local thumb = vgui.Create("MRPGunShopThumb", row)
		thumb:SetPos(MRP.S(6), MRP.S(5))
		thumb:SetSize(thumbW, MRP.S(P_ROW_H) - MRP.S(10))
		thumb:SetWeapon(slot.weapon.class)
	end

	row.Paint = function(self, w, h)
		local selected = MRP_GunShop.Index() == self.m_index
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0)
		local r = MRP.S(MRP.Radius.MD)

		 
		local card = vif("CardBegin", self, w, h, { selected = selected, radius = MRP.Radius.MD })
		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, r,
				selected and MRP.Color.Elevated or MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))

			if selected then
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
			end
		end

		local tx = thumbW + MRP.S(16)
		local weapon = self.m_slot.weapon

		draw.SimpleText(MRP.Cut(MRP_GunShop.DisplayName(weapon), 22), MRP.Font.BodyStrong,
			tx, h / 2 - MRP.S(20), MRP.Color.Text)
		 
		 
		local org = weapon.perma == true and weapon.org == true

		draw.SimpleText(org and "Organisation" or weaponType(weapon.class), MRP.Font.Small, tx,
			h / 2 + MRP.S(2), org and gold() or MRP.Color.TextMuted)
		draw.SimpleText(listPrice(weapon), MRP.Font.SmallStrong, w - MRP.S(12), h / 2 + MRP.S(2),
			weapon.perma and gold() or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT)
		vif("CardEnd", self, card)
	end

	row.DoClick = function(self)
		MRP.Play("Select")
		MRP_GunShop.GoTo(self.m_index)
	end

	return row
end

local SORTS = {
	{ "Ordre de l'armurerie", nil },
	{ "Prix croissant", function(a, b)
		return (MRP_GunShop.WeaponPrice(a.weapon, true) or 0) < (MRP_GunShop.WeaponPrice(b.weapon, true) or 0) end },
	{ "Prix décroissant", function(a, b)
		return (MRP_GunShop.WeaponPrice(a.weapon, true) or 0) > (MRP_GunShop.WeaponPrice(b.weapon, true) or 0) end },
	{ "Nom", function(a, b)
		return string.lower(MRP_GunShop.DisplayName(a.weapon)) < string.lower(MRP_GunShop.DisplayName(b.weapon)) end },
}







local SUBTITLE = "Choisissez une arme, montez vos accessoires"

function MRP_GunShop.LeaveText()
	local npc = MRP_GunShop.OpenNPC
	local T = MRP.Time

	if not (IsValid(npc) and npc.GetOpenTo and T and T.Hours and T.Rate) then return nil end

	local to, now, rate = npc:GetOpenTo(), T.Hours(), T.Rate()

	if not to or to < 0 or not now or not rate or rate <= 0 then return nil end

	local minutes = math.ceil(((to - now) % 24) / rate / 60)
	local verb = MRP_GunShop.OpenMoves and "Change de place" or "Ferme"

	if minutes <= 1 then return verb .. " dans moins d'une minute" end
	if minutes >= 120 then return nil end

	return ("%s dans %d min"):format(verb, minutes)
end

function MRP_GunShop.OpenPanelUI()
	MRP_GunShop.CloseUI()

	local f = vgui.Create("MRPFrame")
	f:SetTitle(MRP_GunShop.ShopLabel(MRP_GunShop.OpenShop or "default"))
	f:SetSubtitle(SUBTITLE)

	 
	local nextLeave = 0
	local baseThink = f.Think

	f.Think = function(self, ...)
		if baseThink then baseThink(self, ...) end

		if RealTime() < nextLeave then return end
		nextLeave = RealTime() + 1

		local leave = MRP_GunShop.LeaveText()
		local text = leave and (SUBTITLE .. "  -  " .. leave) or SUBTITLE

		if self.m_leaveText ~= text then
			self.m_leaveText = text
			self:SetSubtitle(text)
		end
	end
	f:SetShowLogo(true)
	f:SetResponsiveSize(0.8, 0.82, 1100, 640, 1760, 980)
	f:Open()

	pui = f

	 
	 
	f.OnClose = function(self)
		if self.m_shopClosing then return end

		self.m_shopClosing = true

		MRP_GunShop.CloseScene()
	end

	 
	local left = vgui.Create("Panel", f.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(P_LIST_W))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)

	local search = vgui.Create("MRPTextEntry", left)
	search:Dock(TOP)
	search:SetIcon("search")
	search:SetPlaceholder("Rechercher une arme")
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

	local filters = vgui.Create("Panel", left)
	filters:Dock(TOP)
	filters:SetTall(MRP.S(40))
	filters:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local typeBox = vgui.Create("MRPComboBox", filters)
	typeBox:Dock(LEFT)
	typeBox:SetWide(MRP.S((P_LIST_W - 8) / 2))

	local sortBox = vgui.Create("MRPComboBox", filters)
	sortBox:Dock(FILL)
	sortBox:DockMargin(MRP.S(8), 0, 0, 0)

	 
	 
	hook.Run("MRP_GunShop.PanelUI", f, left, MRP_GunShop.OpenShop or "default")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)

	local filterType, sortIndex = nil, 1

	 
	local seen, types = {}, {}

	for _, slot in ipairs(MRP_GunShop.Slots()) do
		local t = weaponType(slot.weapon.class)

		if not seen[t] then seen[t] = true types[#types + 1] = t end
	end

	table.sort(types)

	typeBox:AddChoice("Tous les types", false, true)

	for _, t in ipairs(types) do typeBox:AddChoice(t, t) end

	for i, s in ipairs(SORTS) do sortBox:AddChoice(s[1], i, i == 1) end

	local function fillList()
		list:Clear()

		local needle = string.lower(string.Trim(search:GetValue() or ""))
		local items = {}

		for index, slot in ipairs(MRP_GunShop.Slots()) do
			local name = string.lower(MRP_GunShop.DisplayName(slot.weapon))

			if (needle == "" or string.find(name, needle, 1, true))
				and (not filterType or weaponType(slot.weapon.class) == filterType) then
				items[#items + 1] = { slot = slot, weapon = slot.weapon, index = index }
			end
		end

		local sorter = SORTS[sortIndex] and SORTS[sortIndex][2]

		if sorter then table.sort(items, sorter) end

		for _, item in ipairs(items) do buildListRow(list, item.slot, item.index) end

		if #items == 0 then
			local empty = list:Add("MRPPlaceholder")
			empty:Dock(TOP)
			empty:SetIcon("search")
			empty:SetTitle("Aucune arme")
			empty:SetText("Rien ne correspond à cette recherche ou à ce type")
		end
	end

	search.OnChange = function() fillList() end
	search.OnValueChange = search.OnChange
	typeBox.OnSelect = function(_, _, data) filterType = data or nil fillList() end
	sortBox.OnSelect = function(_, _, data) sortIndex = tonumber(data) or 1 fillList() end

	 
	local right = vgui.Create("Panel", f.Body)
	right:Dock(RIGHT)
	right:SetWide(MRP.S(P_SIDE_W))
	right:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	 
	local pay = vgui.Create("Panel", right)
	pay:Dock(BOTTOM)
	pay:SetTall(MRP.S(170))
	pay:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	pay.m_shown = 0
	pay.Paint = function(self, w)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		local total, _, cash = quote()
		local perma = slot.weapon.perma == true

		if perma then
			self.m_shown = total
		else
			self.m_shown = MRP.Approach(self.m_shown, total, MRP.Speed.Fast)

			if math.abs(self.m_shown - total) < 1 then self.m_shown = total end
		end

		draw.SimpleText(string.upper("Total"), MRP.Font.SmallStrong, 0, 0, MRP.Color.TextMuted)

		if perma then
			local have = goldWallet()
			local short = have ~= nil and have < total

			draw.SimpleText(price(slot.weapon, total), MRP.Font.MoneyLarge, 0, MRP.S(20),
				short and MRP.Color.Danger or gold())

			if cash > 0 then
				draw.SimpleText("+ " .. MRP.Money(cash) .. " de munitions", MRP.Font.Small,
					0, MRP.S(74), MRP.Color.TextSoft)
			end

			return
		end

		local money = wallet()
		local short = money ~= nil and money < total

		draw.SimpleText(MRP.Money(math.Round(self.m_shown)), MRP.Font.MoneyLarge, 0, MRP.S(20),
			short and MRP.Color.Danger or MRP.Color.Text)

		if money then
			draw.SimpleText(short and ("il manque " .. MRP.Money(total - money))
					or ("en poche " .. MRP.Money(money)),
				MRP.Font.Small, 0, MRP.S(74), short and MRP.Color.Danger or MRP.Color.TextSoft)
		end
	end

	local buy = vgui.Create("MRPButton", pay)
	buy:Dock(BOTTOM)
	buy:SetTall(MRP.S(56))
	buy:SetLabel("Acheter")
	buy:SetIcon("money")
	buy.DoClick = buyClick

	 
	 
	buy.Think = function(self)
		local slot = MRP_GunShop.Current()
		local total, _, cash, retired = quote()
		local armor = slot ~= nil and MRP_GunShop.IsArmor(slot.weapon)
		local full = armor and MRP_GunShop.ArmorGain(LocalPlayer(), slot.weapon) <= 0
		local need = slot ~= nil and not ownsWeapon(slot.weapon)
			and MRP_GunShop.LevelShort(LocalPlayer(), slot.weapon) or nil
		 
		 
		local orgNo = slot ~= nil and not ownsWeapon(slot.weapon)
			and MRP_GunShop.OrgShort(LocalPlayer(), slot.weapon) or nil
		local pick = slot ~= nil and orgPickable(slot.weapon) and total <= 0 and cash <= 0
		local empty = not pick and (need ~= nil or orgNo ~= nil or full or retired or (not armor and total <= 0 and cash <= 0))
		local perma = slot ~= nil and slot.weapon.perma == true
		local label = (pick and "Porter celle-ci") or (need and ("Niveau %d requis"):format(need)) or orgNo
			or (full and "Armure pleine") or (retired and "Retirée de la vente")
			or (empty and "Rien à acheter")
			or (perma and not ownsWeapon(slot.weapon)
				and (slot.weapon.org and "Acheter en Gold" or "Acheter à vie")) or "Acheter"
		local short = goldShort(slot, total, empty)

		self.m_obtenir = short
		if short then label = "Obtenir du Gold" end

		if self.m_label == label and self.m_perma == perma then return end

		self.m_label, self.m_perma = label, perma

		self:SetEnabled(not empty)
		self:SetLabel(label)
		self:SetGradient(perma and goldGrad() or nil)
		self:SetIcon(perma and "gold" or "money")
	end

	local robbable = MRP.Vendor and MRP.Vendor.RobEnabled and MRP.Vendor.RobEnabled()
		and not (MRP_GunShop.IsUnderground and MRP_GunShop.IsUnderground(MRP_GunShop.OpenShop))

	if robbable then
		local rob = vgui.Create("MRPButton", pay)
		rob:Dock(BOTTOM)
		rob:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		rob:SetButtonSize("sm")
		rob:SetVariant("danger")
		rob:SetLabel("Braquer")
		rob:MRPTooltip("Le serveur vérifiera que vous êtes en état de le faire")
		rob.DoClick = function()
			MRP.Vendor.AskRob(function() MRP_GunShop.CloseScene() end)
		end
	end

	 
	 
	local sideBox = vgui.Create("Panel", right)
	sideBox:Dock(FILL)
	sideBox:DockPadding(MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
	sideBox.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.OverlayBg)
	end

	f.Side = vgui.Create("MRPScrollPanel", sideBox)
	f.Side:Dock(FILL)

	 
	local center = vgui.Create("Panel", f.Body)
	center:Dock(FILL)

	local head = vgui.Create("Panel", center)
	head:Dock(TOP)
	head:SetTall(MRP.S(78))

	 
	head.Think = function(self)
		local slot = MRP_GunShop.Current()
		local want = MRP.S((slot and slot.weapon.perma and slot.weapon.org) and 100 or 78)

		if self:GetTall() ~= want then
			self:SetTall(want)
			self:GetParent():InvalidateLayout()
		end
	end

	head.Paint = function(_, w)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		local org = slot.weapon.perma == true and slot.weapon.org == true

		draw.SimpleText(org and "ARME D'ORGANISATION" or string.upper(weaponType(slot.weapon.class)),
			MRP.Font.Caption, 0, 0, org and gold() or MRP.Color.Accent)

		if org then
			draw.SimpleText(MRP.Truncate(ORG_LINE, MRP.Font.Small, w), MRP.Font.Small, 0, MRP.S(78),
				MRP.Color.TextSoft)
		end
		draw.SimpleText(MRP_GunShop.DisplayName(slot.weapon), MRP.Font.H1, 0, MRP.S(22),
			MRP.Color.Text)

		local wprice = MRP_GunShop.WeaponPrice(slot.weapon, true)

		local need = MRP_GunShop.LineLevel(slot.weapon)
		local short = MRP_GunShop.LevelShort(LocalPlayer(), slot.weapon) ~= nil

		if need > 0 and (short or not ownsWeapon(slot.weapon)) then
			draw.SimpleText(string.upper(("Niveau %d requis"):format(need)), MRP.Font.Caption, w, 0,
				short and MRP.Color.Danger or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT)
		end

		draw.SimpleText(ownsWeapon(slot.weapon)
				and ((org and "possédée") or (slot.weapon.perma and "possédée à vie") or "en main")
				or (wprice and price(slot.weapon, wprice)) or "retirée de la vente",
			MRP.Font.MoneyMedium, w, MRP.S(26),
			slot.weapon.perma and gold() or MRP.Color.TextSoft, TEXT_ALIGN_RIGHT)
	end

	 
	local foot = vgui.Create("Panel", center)
	foot:Dock(BOTTOM)
	foot:SetTall(MRP.S(64))
	foot:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	foot.Paint = function(_, w, h)
		local slot = MRP_GunShop.Current()
		if not slot then return end

		local facts = MRP_GunShop.IsArmor(slot.weapon) and armorFacts(slot.weapon)
			or weaponFacts(slot.weapon.class)
		local colW = MRP.S(150)

		for i, fact in ipairs(facts) do
			local x = (i - 1) * colW

			draw.SimpleText(string.upper(fact[1]), MRP.Font.SmallStrong, x, MRP.S(8), MRP.Color.TextMuted)
			draw.SimpleText(fact[2], MRP.Font.BodyStrong, x, MRP.S(30), MRP.Color.Text)
		end
	end

	local viewer = buildViewer(center)
	viewer:Dock(FILL)

	 
	f.OnSlotChanged = function()
		local index = MRP_GunShop.Index()

		if f.m_index ~= index then
			f.m_index = index

			viewer:Recenter()
		end
	end

	fillList()
	MRP_GunShop.RefreshUI()
end







hook.Add("MRP.NotifyOverlay", "mrp_gunshop", function(data)
	if not MRP_GunShop.IsOpen() or MRP_GunShop.IsPanel() then return end

	local text = tostring(data.text or "")

	if text == "" then text = tostring(data.title or "") end
	if text == "" then return end

	MRP_GunShop.Notice(text, data.kind, data.life)

	return true
end)

 
 
 

 
function MRP_GunShop.Buy()
	local slot = MRP_GunShop.Current()
	if not slot then return end

	local count = math.min(#slot.atts, MRP_GunShop.Config.MaxAttsPerBuy)

	net.Start("mrp_gunshop.Buy")
		net.WriteUInt(slot.weapon.id, 16)
		net.WriteUInt(count, 8)

		for i = 1, count do
			MRP.Net.WriteString(slot.atts[i], 64)
		end

		net.WriteUInt(MRP_GunShop.Packs(), 4)
	net.SendToServer()
end

 
 
 

net.Receive("mrp_gunshop.Open", function()
	net.ReadUInt(16)    

	 
	MRP_GunShop.OpenShop = MRP.Net.ReadString(32)

	 
	MRP_GunShop.OpenNPC = net.ReadEntity()
	MRP_GunShop.OpenMoves = net.ReadBool()

	local opened, why = MRP_GunShop.OpenScene()

	if not opened and why then MRP_GunShop.Say(why, "warning") end
end)

net.Receive("mrp_gunshop.Bought", function()
	local ok = net.ReadBool()

	if not ok then
		local reason = MRP.Net.ReadString(120)

		MRP_GunShop.Say(reason, "danger")

		return
	end

	local name = MRP.Net.ReadString(120)
	local total = net.ReadUInt(32)
	local perma = net.ReadBool()

	if perma then
		local goldPaid = net.ReadUInt(32)
		local newWeapon = net.ReadBool()

		local paid = {}

		if goldPaid > 0 then paid[#paid + 1] = MRP_GunShop.PriceText({ perma = true }, goldPaid) end
		if total > 0 then paid[#paid + 1] = MRP.Money(total) end

		MRP_GunShop.Say(("%s pour %s"):format(newWeapon
			and (name .. " : elle est à vous, à vie,")
			or ("Options de " .. name .. " achetées"), table.concat(paid, " et ")), "success", 7)
	elseif MRP.Notify then
		MRP_GunShop.Say(("%s acheté pour %s"):format(name, MRP.Money(total)), "success")
	end

	 
	 
	 
	timer.Simple(0.15, function()
		if MRP_GunShop.IsOpen() then MRP_GunShop.RefreshUI() end
	end)
end)

