-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/cl_clerk.lua





















MRP_NPCStore = MRP_NPCStore or {}

local K = MRP_NPCStore.Clerk

 
 
 

local layout = {}
local reserves = {}

local function rebuild()
	layout = {}
	reserves = {}

	local data = MRP.Sync.Get(K.LayoutKey)

	for _, row in ipairs(data and data.reserves or {}) do
		if row.mins and row.maxs then
			reserves[#reserves + 1] = {
				id = row.id, npc = tonumber(row.npc) or 0,
				mins = Vector(row.mins.x, row.mins.y, row.mins.z),
				maxs = Vector(row.maxs.x, row.maxs.y, row.maxs.z),
			}
		end
	end

	for _, row in ipairs(data and data.etalages or {}) do
		if row.mins and row.maxs then
			layout[#layout + 1] = {
				id = row.id, name = row.name or "Rayon", npc = tonumber(row.npc) or 0,
				mins = Vector(row.mins.x, row.mins.y, row.mins.z),
				maxs = Vector(row.maxs.x, row.maxs.y, row.maxs.z),
			}
		end
	end
end

hook.Add("InitPostEntity", "MRP_NPCStore.ClerkLayout", function()
	MRP.Sync.OnChange(K.LayoutKey, "clerk", rebuild)
	rebuild()
end)

if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(K.LayoutKey, "clerk", rebuild)
	rebuild()
end

local aimed, nextAim = nil, 0
local REACH = 120

 
 
local function usable(row)
	local npc = Entity(row.npc or 0)

	return IsValid(npc) and npc:GetNW2Bool("mrp_npcstore_held", false)
end

local function onDuty(ply)
	for _, caisse in MRP.EachOfClass("mrp_npcstore_caisse") do
		if caisse:GetClerk() == ply then return true end
	end

	return false
end

local function findAimed()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() or #layout == 0 then return nil end
	if onDuty(ply) then return nil end

	local eye = ply:EyePos()
	local dir = ply:GetAimVector()
	local best, bestDist

	for _, row in ipairs(layout) do
		local hit = usable(row) and util.IntersectRayWithOBB(eye, dir * REACH, vector_origin, angle_zero, row.mins, row.maxs)

		if hit then
			local d = eye:DistToSqr(hit)

			if not bestDist or d < bestDist then best, bestDist = row, d end
		end
	end

	return best
end

 
 
 

local cart = nil









local function sticker() return MRP.Sticker and MRP.Sticker.Key and MRP.Sticker end

local function screen(fn, ...)
	if MRP.Draw.Screen then return MRP.Draw.Screen(fn, ...) end
	return fn(...)
end

local K_AIM, K_CART = "npcstore.aim", "npcstore.cart"

local function useKey() return MRP.Upper(MRP.Keys.Bind("+use")) end
local aimSeen

 
 
local function stPrompt(St, key, text, font, cx, cy, col, age, tail)
	local gap = MRP.SH(8)
	local kw = key and (MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(12)) or 0
	local tw, th = MRP.TextSize(text, font)
	local tlw = tail and (MRP.TextWidth(useKey(), MRP.Font.HudStrong) + MRP.SH(12) + MRP.SH(6) + MRP.TextWidth(tail, MRP.Font.HudText) + gap) or 0
	local w = kw + (key and gap or 0) + tw + tlw
	local x = cx - w / 2

	local pushed = St.Push(cx, cy, 1 + 0.2 * St.Bounce(age or 99, 0.3))

	if key then
		St.Key(key, x, cy, true, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(text, font, x, cy, col or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	if tail then
		x = x + tw + gap
		x = x + St.Key(useKey(), x, cy, false) + MRP.SH(6)
		St.Text(tail, MRP.Font.HudText, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	St.Pop(pushed)

	return w, math.max(th, MRP.SH(18))
end

 
local function stTag(St, icon, tone, text, font, cx, cy)
	local tw = MRP.TextWidth(text, font)
	local d = MRP.SH(22)
	local x = cx - (d + MRP.SH(6) + tw) / 2

	St.Icon(icon, x + d / 2, cy, d, tone)
	St.Text(text, font, x + d + MRP.SH(6), cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
local function cartTop()
	local y = ScrH() * 0.3
	local q = MRP_Quests and MRP_Quests.HudBox

	if istable(q) and FrameNumber() - (q.frame or 0) <= 2 then
		y = math.max(y, q.bottom + MRP.SH(16))
	end

	return y
end

local function stCart(St, pad)
	local SH = MRP.SH
	local lineH = MRP.LineHeight("HudText")
	local shown = math.min(#cart.items, 6)
	local w = SH(280)
	local x, y = ScrW() - w - SH(24), cartTop()
	local d = SH(34)
	local titleH = MRP.LineHeight("HudTitle")

	 
	local age = St.Since(K_CART)
	local pushed = St.Push(x + d / 2, y + d / 2, 1 + 0.3 * St.Bounce(age, 0.35),
		age < 0.45 and 10 * math.sin(age * 32) * (1 - age / 0.45) or 0)

	St.Icon("bag", x + d / 2, y + d / 2, d, MRP.Color.Primary)
	St.Pop(pushed)

	local tx = x + d + SH(10)

	St.Text(MRP.Truncate("Panier - " .. (cart.store or ""), MRP.Font.HudTitle, x + w - tx), MRP.Font.HudTitle,
		tx, y + d / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local cy = y + math.max(d, titleH) + SH(6)

	for i = 1, shown do
		local item = cart.items[i]

		St.Text(("%d × %s"):format(item.qty, item.name), MRP.Font.HudText, tx, cy, MRP.Color.OverlaySoft)
		St.Text(MRP_NPCStore.Money(item.price * item.qty), MRP.Font.HudText, x + w, cy,
			MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
		cy = cy + lineH
	end

	if #cart.items > shown then
		St.Text(("+ %d autres"):format(#cart.items - shown), MRP.Font.HudMicro, tx, cy, MRP.Color.OverlayMuted)
	end

	cy = cy + lineH

	St.Text("Passez en caisse", MRP.Font.HudMicro, tx, cy, MRP.Color.OverlayMuted)
	St.Text(MRP_NPCStore.Money(cart.total or 0), MRP.Font.HudTitle, x + w, cy, MRP.Color.Money, TEXT_ALIGN_RIGHT)
end

local function stClerk(St, pad)
	local SH = MRP.SH

	if aimed and not IsValid(vgui.GetHoveredPanel()) then
		if aimed ~= aimSeen then St.Mark(K_AIM) aimSeen = aimed end
		stPrompt(St, useKey(), aimed.name, MRP.Font.HudTitle, ScrW() / 2, ScrH() / 2 + SH(40) + SH(16), nil, St.Since(K_AIM))
	else
		aimSeen = nil
	end

	if not cart or (cart.n or 0) <= 0 then return end

	stCart(St, pad)
end

local function hudBox(x, y, w, h)
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(1), MRP.Color.OverlayBorder)
end

hook.Add("HUDPaint", "MRP_NPCStore.ClerkHUD", function()
	if not MRP or not MRP.Draw or not MRP.SH then return end

	local SH = MRP.SH
	local pad = SH(MRP.Space.SM)

	if CurTime() >= nextAim then
		nextAim = CurTime() + 0.15
		aimed = findAimed()
	end

	local St = sticker()
	if St then return screen(stClerk, St, pad) end

	if aimed and not IsValid(vgui.GetHoveredPanel()) then
		local text = MRP.Keys.Bind("+use") .. " : " .. aimed.name
		surface.SetFont(MRP.Font.HudTitle)

		local tw = surface.GetTextSize(text)
		local w, h = tw + pad * 2, MRP.LineHeight("HudTitle") + pad
		local x, y = (ScrW() - w) / 2, ScrH() / 2 + SH(40)

		hudBox(x, y, w, h)
		MRP.Draw.Text(text, MRP.Font.HudTitle, x + w / 2, y + h / 2, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if not cart or (cart.n or 0) <= 0 then return end

	local lineH = MRP.LineHeight("HudText")
	local shown = math.min(#cart.items, 6)
	local w = SH(280)
	local h = pad * 2 + MRP.LineHeight("HudTitle") + lineH * (shown + 2)
	local x, y = ScrW() - w - SH(24), cartTop()

	hudBox(x, y, w, h)

	MRP.Draw.Text("Panier - " .. (cart.store or ""), MRP.Font.HudTitle, x + pad, y + pad, MRP.Color.OverlayText)

	local cy = y + pad + MRP.LineHeight("HudTitle")

	for i = 1, shown do
		local item = cart.items[i]

		MRP.Draw.Text(("%d × %s"):format(item.qty, item.name), MRP.Font.HudText, x + pad, cy, MRP.Color.OverlaySoft)
		MRP.Draw.Text(MRP_NPCStore.Money(item.price * item.qty), MRP.Font.HudText, x + w - pad, cy,
			MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
		cy = cy + lineH
	end

	if #cart.items > shown then
		MRP.Draw.Text(("+ %d autres"):format(#cart.items - shown), MRP.Font.HudMicro, x + pad, cy, MRP.Color.OverlayMuted)
	end

	cy = cy + lineH

	MRP.Draw.Text("Passez en caisse", MRP.Font.HudMicro, x + pad, cy, MRP.Color.OverlayMuted)
	MRP.Draw.Text(MRP_NPCStore.Money(cart.total or 0), MRP.Font.HudTitle, x + w - pad, cy, MRP.Color.Money, TEXT_ALIGN_RIGHT)
end)

net.Receive("mrp_npcstore.Cart", function()
	cart = MRP.Net.ReadTable()

	 
	if MRP.Sticker and MRP.Sticker.Mark then MRP.Sticker.Mark(K_CART) end
end)

 
 
 

local function closeFrame(name)
	if IsValid(MRP_NPCStore[name]) then MRP_NPCStore[name]:Close() end
end

net.Receive("mrp_npcstore.Etalage", function()
	local data = MRP.Net.ReadTable()

	if not istable(data) then return end

	closeFrame("EtalageFrame")

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(data.name or "Rayon")
	frame:SetSubtitle((data.store or "") .. " - servez-vous, payez en caisse par carte")
	frame:SetBodyPadding(MRP.Space.MD)
	 
	frame:SetSize(math.min(MRP.S(760), ScrW() * 0.9), math.min(MRP.S(720), ScrH() * 0.88))
	frame:Open()

	MRP_NPCStore.EtalageFrame = frame

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")

	local clear = footer:Add("MRPButton")
	clear:SetVariant("ghost")
	clear:SetLabel("Vider le panier")
	clear:SizeToLabel()
	clear.DoClick = function()
		net.Start("mrp_npcstore.CartClear")
		net.SendToServer()
	end

	local done = footer:Add("MRPButton")
	done:SetLabel("Terminé")
	done:SetIcon("check")
	done:SizeToLabel()
	done.DoClick = function() frame:Close() end

	footer:SetWide(clear:GetWide() + MRP.S(footer:GetGap()) + done:GetWide())
	footer:SizeToChildren()

	 
	 
	 
	local shelf = vgui.Create("MRPScrollPanel", frame.Body)
	shelf:Dock(FILL)

	local grid = shelf:Add("MRPGrid")
	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.SM)
	grid:SetRowHeight(280)

	local function addToCart(product, qty)
		net.Start("mrp_npcstore.CartAdd")
			net.WriteUInt(product.id, 32)
			net.WriteUInt(math.Clamp(math.floor(qty or 1), 1, 255), 8)
		net.SendToServer()
	end

	local cards = {}

	for _, sent in ipairs(data.products or {}) do
		 
		 
		local base = MRP_NPCStore.FindProduct(sent.id)
		local product = table.Copy(base or {})

		product.id = sent.id
		product.name = sent.name or product.name or ""
		product.model = sent.model or product.model
		product.desc = sent.desc or product.desc or ""
		product.kind = sent.kind or product.kind
		product.price = sent.price or product.price or 0
		product.jobs = product.jobs or {}

		local card = grid:Add("MRPStoreCard")
		card:Setup(product)
		card.Buy:SetLabel(sent.allowed == false and "Réservé" or "Au panier")
		card.Buy:SetEnabled(sent.allowed ~= false)
		card.OnBuy = function() addToCart(product, 1) end
		card.DoClick = function()
			if sent.allowed == false then
				return MRP.Notify("Votre métier ne donne pas droit à ce produit.", "warning")
			end

			if MRP_NPCStore.OpenDetail then
				MRP_NPCStore.OpenDetail(product, function(qty) addToCart(product, qty) end,
					{ label = "Ajouter au panier", icon = "plus" })
			else
				addToCart(product, 1)
			end
		end

		cards[#cards + 1] = card
	end

	if MRP.StaggerIn then MRP.StaggerIn(cards, 0.02) end
end)

 
 
 

local STEP = 5

net.Receive("mrp_npcstore.Prices", function()
	local data = MRP.Net.ReadTable()

	if not istable(data) then return end

	local frame = MRP_NPCStore.PricesFrame

	if not IsValid(frame) then
		frame = vgui.Create("MRPFrame")
		frame:SetTitle("Prix des rayons")
		frame:SetBodyPadding(MRP.Space.MD)
		frame:SetSize(math.min(MRP.S(520), ScrW() * 0.9), math.min(MRP.S(560), ScrH() * 0.85))
		frame:Open()

		MRP_NPCStore.PricesFrame = frame
	end

	frame:SetSubtitle(("Entre %d %% et +%d %%. Plus cher : moins de clients."):format(data.min or -20, data.max or 20))
	frame.Body:Clear()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)

	for _, rayon in ipairs(data.rayons or {}) do
		local row = vgui.Create("MRPPanel", list)
		row:Dock(TOP)
		row:SetTall(MRP.S(52))
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		row.Paint = function(panel, w, h)
			MRP.PaintSurface(panel, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

			local pad = MRP.S(MRP.Space.SM)

			MRP.Draw.Text(rayon.name or "", MRP.Font.BodyStrong, pad, h / 2, MRP.Color.Text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local pct = rayon.pct or 0
			local col = pct > 0 and MRP.Color.Warning or (pct < 0 and MRP.Color.Success or MRP.Color.TextMuted)

			MRP.Draw.Text(("%+d %%"):format(pct), MRP.Font.BodyStrong, w - MRP.S(150), h / 2, col,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		local function button(label, delta)
			local b = vgui.Create("MRPButton", row)
			b:SetVariant("ghost")
			b:SetLabel(label)
			b:SizeToLabel()
			b:Dock(RIGHT)
			b:DockMargin(0, MRP.S(MRP.Space.XS), MRP.S(MRP.Space.XS), MRP.S(MRP.Space.XS))
			b.DoClick = function()
				net.Start("mrp_npcstore.SetPrice")
					net.WriteUInt(rayon.id, 32)
					net.WriteInt(math.Clamp((rayon.pct or 0) + delta, -100, 100), 8)
				net.SendToServer()
			end
		end

		button("+" .. STEP, STEP)
		button("-" .. STEP, -STEP)
	end
end)

 
 
 

local DUTY_TAKE, DUTY_LEAVE = 1, 2
local dutyFrame

net.Receive("mrp_npcstore.Duty", function()
	local id = net.ReadUInt(32)
	local mode = net.ReadUInt(2)
	local store = net.ReadString()
	local selling = net.ReadBool()

	if IsValid(dutyFrame) then dutyFrame:Close() end

	local function answer()
		net.Start("mrp_npcstore.Duty")
			net.WriteUInt(id, 32)
			net.WriteUInt(mode, 2)
		net.SendToServer()
	end

	if mode == DUTY_TAKE then
		dutyFrame = MRP.Confirm("Prendre votre poste ?",
			("Vous tenez la caisse%s jusqu'à ce que vous la rendiez. L'épicier vous laisse la place.")
				:format(store ~= "" and (" de " .. store) or ""),
			answer, { confirmLabel = "Prendre le poste", cancelLabel = "Pas maintenant" })
	elseif mode == DUTY_LEAVE then
		dutyFrame = MRP.Confirm("Quitter votre poste ?",
			"L'épicier reprend la boutique et les clients en attente s'en vont."
				.. (selling and " La vente en cours sera annulée." or ""),
			answer, { confirmLabel = "Quitter le poste", cancelLabel = "Rester en caisse", variant = "danger" })
	end
end)

 
 
 

local stock = {}    

net.Receive("mrp_npcstore.Stock", function()
	for _ = 1, net.ReadUInt(8) do
		local id = net.ReadUInt(16)
		local n, cap = net.ReadUInt(16), net.ReadUInt(16)

		stock[id] = { n = n, cap = cap }
	end
end)

 
local function myCaisse(ply)
	for _, caisse in MRP.EachOfClass("mrp_npcstore_caisse") do
		if caisse:GetClerk() == ply then return caisse end
	end
end

local function aimedIn(list, npc)
	local ply = LocalPlayer()
	local eye, dir = ply:EyePos(), ply:GetAimVector()
	local best, bestDist

	for _, row in ipairs(list) do
		if row.npc == npc then
			local hit = util.IntersectRayWithOBB(eye, dir * REACH, vector_origin, angle_zero, row.mins, row.maxs)
			local d = eye:WithinAABox(row.mins, row.maxs) and 0 or (hit and eye:DistToSqr(hit))

			if d and (not bestDist or d < bestDist) then best, bestDist = row, d end
		end
	end

	return best
end

local duty, nextDuty = nil, 0

local function pill(text, font, x, y, col)
	local SH = MRP.SH
	local pad = SH(MRP.Space.SM)

	surface.SetFont(font)

	local tw, th = surface.GetTextSize(text)
	local w, h = tw + pad * 2, th + pad

	hudBox(x - w / 2, y - h / 2, w, h)
	MRP.Draw.Text(text, font, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w, h
end

local K_ROW = "npcstore.row"
local rowSeen

 
local function stStock(St, ply, carton, cx, cy)
	local SH = MRP.SH
	local reserve = carton <= 0 and aimedIn(reserves, duty)

	if reserve then
		if rowSeen ~= reserve then St.Mark(K_ROW) rowSeen = reserve end
		stPrompt(St, useKey(), "prendre un carton", MRP.Font.HudTitle, cx, cy, nil, St.Since(K_ROW))
	else
		local row = aimedIn(layout, duty)
		local st = row and stock[row.id]

		if row ~= rowSeen then
			if row then St.Mark(K_ROW) end
			rowSeen = row
		end

		if row and st then
			local filling = carton > 0 and ply:GetNW2Int("mrp_npcstore_fill", 0) == row.id
			local text = ("%s - %d / %d"):format(row.name, st.n, st.cap)
			local tail = carton > 0 and st.n < st.cap and not filling and "maintenu : remplir" or nil

			local _, h = stPrompt(St, nil, text, MRP.Font.HudTitle, cx, cy, nil, St.Since(K_ROW), tail)

			if filling then
				local step = K.Limits.RestockStep
				local left = ply:GetNW2Float("mrp_npcstore_fill_at", 0) - CurTime()
				local part = math.Clamp(1 - left / step, 0, 1)
				local frac = math.Clamp((st.n + part) / math.max(st.cap, 1), 0, 1)
				local w, bh = SH(220), SH(10)

				St.Bar(cx - w / 2, cy + h / 2 + SH(8), w, bh, frac, MRP.Brand.Coral)
			end
		end
	end

	 
	if carton > 0 then
		local wep = ply:GetActiveWeapon()

		if IsValid(wep) and wep:GetClass() == K.CartonClass then
			stTag(St, "box", MRP.Color.OverlayBg, ("Carton - %d article%s"):format(carton, carton > 1 and "s" or ""),
				MRP.Font.HudText, cx, ScrH() - SH(140))
		end
	end
end

local function stockHUD()
	if not MRP or not MRP.Draw or not MRP.SH then return end

	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	 
	if CurTime() >= nextDuty then
		nextDuty = CurTime() + 0.25

		local caisse = myCaisse(ply)
		local npc = IsValid(caisse) and caisse:GetStoreNPC()

		duty = IsValid(npc) and npc:EntIndex() or nil
	end

	if not duty or not ply:Alive() then return end

	 
	local hasReserve = false

	for _, r in ipairs(reserves) do
		if r.npc == duty then hasReserve = true break end
	end

	if not hasReserve then return end

	local SH = MRP.SH
	local eyePos = ply:EyePos()

	 
	for _, row in ipairs(layout) do
		local st = row.npc == duty and stock[row.id]

		if st and st.cap > 0 and st.n <= st.cap * 0.3 then
			local top = Vector((row.mins.x + row.maxs.x) / 2, (row.mins.y + row.maxs.y) / 2, row.maxs.z + 8)

			if eyePos:DistToSqr(top) < 600 * 600 then
				local sc = top:ToScreen()

				 
				if sc.visible and (not (MRP.World and MRP.World.Visible) or MRP.World.Visible(top, nil, row)) then
					local St = sticker()

					if St then
						stTag(St, "box", st.n <= 0 and MRP.Color.Danger or MRP.Color.Warning, st.n <= 0 and "Vide" or "Stock bas",
							MRP.Font.HudMicro, sc.x, sc.y)
					else
						pill(st.n <= 0 and "Vide" or "Stock bas", MRP.Font.HudMicro, sc.x, sc.y,
							st.n <= 0 and MRP.Color.Danger or MRP.Color.Warning)
					end
				end
			end
		end
	end

	if IsValid(vgui.GetHoveredPanel()) then return end

	local carton = ply:GetNW2Int("mrp_npcstore_carton", 0)
	local cx, cy = ScrW() / 2, ScrH() / 2 + SH(40)

	local St = sticker()
	if St then return stStock(St, ply, carton, cx, cy + SH(16)) end

	 
	local reserve = carton <= 0 and aimedIn(reserves, duty)

	if reserve then
		pill(MRP.Keys.Bind("+use") .. " : prendre un carton", MRP.Font.HudTitle, cx, cy, MRP.Color.OverlayText)
	else
		local row = aimedIn(layout, duty)
		local st = row and stock[row.id]

		if row and st then
			local filling = carton > 0 and ply:GetNW2Int("mrp_npcstore_fill", 0) == row.id
			local text = ("%s - %d / %d"):format(row.name, st.n, st.cap)

			if carton > 0 and st.n < st.cap and not filling then text = text .. " - " .. MRP.Keys.Bind("+use") .. " maintenu : remplir" end

			local _, h = pill(text, MRP.Font.HudTitle, cx, cy, MRP.Color.OverlayText)

			if filling then
				local step = K.Limits.RestockStep
				local left = ply:GetNW2Float("mrp_npcstore_fill_at", 0) - CurTime()
				local part = math.Clamp(1 - left / step, 0, 1)
				local frac = math.Clamp((st.n + part) / math.max(st.cap, 1), 0, 1)
				local w, bh = SH(220), SH(8)
				local x, y = cx - w / 2, cy + h / 2 + SH(8)
				local r = SH(MRP.Radius.SM)

				MRP.Draw.RoundedBox(x, y, w, bh, r, MRP.Color.OverlayBg)

				if frac > 0 then MRP.Draw.GradientRounded(x, y, math.max(w * frac, bh), bh, r, MRP.Grad.Ruban) end
			end
		end
	end

	 
	if carton > 0 then
		local wep = ply:GetActiveWeapon()

		if IsValid(wep) and wep:GetClass() == K.CartonClass then
			pill(("Carton - %d article%s"):format(carton, carton > 1 and "s" or ""), MRP.Font.HudText,
				cx, ScrH() - SH(140), MRP.Color.OverlaySoft)
		end
	end
end

hook.Add("HUDPaint", "MRP_NPCStore.StockHUD", function() screen(stockHUD) end)

 
 
 

 
 
 
 
net.Receive("mrp_npcstore.Tpe", function()
	local frame = MRP.Prompt("Terminal de paiement", "Tapez le montant affiché sur l'écran de la caisse.", function(value)
		net.Start("mrp_npcstore.Tpe")
			net.WriteString(string.sub(tostring(value or ""), 1, 12))
		net.SendToServer()
	end, { numeric = true, placeholder = "Montant en $" })

	if IsValid(frame) then
		frame:SetPos((ScrW() - frame:GetWide()) / 2, ScrH() - frame:GetTall() - MRP.S(MRP.Space.Huge))
	end
end)

net.Receive("mrp_npcstore.Code", function()
	local name = net.ReadString()
	local code = net.ReadString()

	MRP.Prompt("Code-barres abîmé", ("%s : tapez le code %s"):format(name, code), function(value)
		net.Start("mrp_npcstore.Code")
			net.WriteString(string.sub(tostring(value or ""), 1, 8))
		net.SendToServer()
	end, { numeric = true, placeholder = code })
end)

 
 
 

local ticket, ticketEnd = nil, 0
local TICKET_LIFE = 6

net.Receive("mrp_npcstore.Ticket", function()
	ticket = MRP.Net.ReadTable()
	ticketEnd = CurTime() + TICKET_LIFE
end)

hook.Add("HUDPaint", "MRP_NPCStore.Ticket", function()
	if not ticket or CurTime() > ticketEnd or not MRP or not MRP.Draw then return end

	local SH = MRP.SH
	local pad = SH(MRP.Space.SM)
	local lineH = MRP.LineHeight("HudText")
	local lines = ticket.lines or {}
	local shown = math.min(#lines, 8)
	local extra = ticket.commission and 1 or 0
	local w = SH(240)
	local h = pad * 2 + MRP.LineHeight("HudTitle") + lineH * (shown + 2 + extra)
	local x, y = SH(24), ScrH() * 0.3

	 
	 
	local radius = SH(MRP.Radius.SM)
	local St = MRP.Sticker
	local pushed = St and St.Push(x + w / 2, y, 1 + 0.15 * St.Bounce(CurTime() - (ticketEnd - TICKET_LIFE), 0.3))

	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Color.Paper)

	MRP.Draw.Text(ticket.store or "Ticket", MRP.Font.HudTitle, x + w / 2, y + pad, MRP.Color.Ink, TEXT_ALIGN_CENTER)

	local cy = y + pad + MRP.LineHeight("HudTitle")

	for i = 1, shown do
		local line = lines[i]

		MRP.Draw.Text(("%d × %s"):format(line.qty, line.name), MRP.Font.HudText, x + pad, cy, MRP.Color.Ink)
		MRP.Draw.Text(MRP_NPCStore.Money(line.total), MRP.Font.HudText, x + w - pad, cy, MRP.Color.Ink, TEXT_ALIGN_RIGHT)
		cy = cy + lineH
	end

	cy = cy + lineH * 0.3

	MRP.Draw.Text("TOTAL - " .. (ticket.paid or ""), MRP.Font.HudStrong, x + pad, cy, MRP.Color.Ink)
	MRP.Draw.Text(MRP_NPCStore.Money(ticket.total or 0), MRP.Font.HudStrong, x + w - pad, cy, MRP.Color.Ink, TEXT_ALIGN_RIGHT)

	if ticket.commission then
		cy = cy + lineH

		MRP.Draw.Text("Votre part", MRP.Font.HudText, x + pad, cy, MRP.Color.Ink)
		MRP.Draw.Text("+" .. MRP_NPCStore.Money(ticket.commission), MRP.Font.HudStrong, x + w - pad, cy,
			MRP.Color.Money, TEXT_ALIGN_RIGHT)
	end

	if St then St.Pop(pushed) end
end)

