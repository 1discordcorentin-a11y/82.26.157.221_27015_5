-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_kit.lua






























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
 

 
local hud = {
	alpha = 0,
	show = false,
	title = "", percent = nil, fraction = 0, hint = "", icon = "tool",
	warn = false, done = false,
	nextAim = 0,
	pct = -1, left = -1, kit = nil,
}

local AIM_EVERY = 0.2

local HINTS = {
	repairkit = {
		none = "Visez l'avant d'une voiture, côté capot",
		ok = "Moteur à %d %% : maintenez le clic gauche, sans bouger",
		fine = "Ce moteur n'a rien à réparer",
		aim = "Visez l'avant de la voiture, côté capot",
		fire = "Le moteur est en feu : il faut un mécanicien",
		work = "Ne bougez pas, gardez le clic enfoncé : %d s",
	},
	sparewheel = {
		none = "Visez une roue crevée",
		ok = "Roue crevée : maintenez le clic gauche, sans bouger",
		fine = "Aucun pneu crevé sur cette voiture",
		aim = "Visez la roue crevée",
		work = "Ne bougez pas, gardez le clic enfoncé : %d s",
	},
}

 
local function readAim(wep, kit)
	local texts = HINTS[kit.id]
	local car, tr = wep:TargetVehicle()

	hud.show = car ~= nil
	hud.warn = false

	if not car or not tr then
		hud.hint = texts.none

		return
	end

	local me = LocalPlayer()

	if kit.id == "sparewheel" then
		local wheel, any = T.KitAimedWheel(car, me:GetShootPos(), me:GetAimVector(), T.KitReach)

		hud.hint = wheel and texts.ok or (any and texts.aim or texts.fine)
		hud.fraction = 0

		return
	end

	local engine = car.GetEngineHealth and math.Clamp(car:GetEngineHealth(), 0, 1) or 1

	hud.fraction = engine

	if car.GetIsEngineOnFire and car:GetIsEngineOnFire() then
		hud.hint, hud.warn = texts.fire, true
	elseif engine >= 1 - T.RepairThreshold then
		hud.hint = texts.fine
	elseif not T.KitOnFront(car, tr.HitPos) then
		hud.hint = texts.aim
	else
		hud.hint = texts.ok:format(math.floor(engine * 100 + 0.5))
	end
end

 
 
local function update(wep)
	local kit = T.KitByClass[wep:GetClass()]
	if not kit then return false end

	if hud.kit ~= kit.id then
		hud.kit = kit.id
		hud.pct, hud.left, hud.nextAim = -1, -1, 0
	end

	hud.title = kit.name
	hud.icon = kit.icon

	local now = CurTime()
	local finish = wep:GetKitEnd()

	 
	if finish > 0 then
		local start = wep:GetKitStart()
		local frac = math.Clamp((now - start) / math.max(finish - start, 0.1), 0, 1)
		local pct = math.floor(frac * 100)
		local left = math.max(1, math.ceil(finish - now))

		hud.fraction = frac
		hud.show, hud.warn, hud.done = true, false, false

		if pct ~= hud.pct then
			hud.pct = pct
			hud.percent = pct .. " %"
		end

		if left ~= hud.left then
			hud.left = left
			hud.hint = HINTS[kit.id].work:format(left)
		end

		 
		hud.nextAim = 0

		return true
	end

	hud.pct, hud.left = -1, -1
	hud.percent = nil

	 
	local task = wep:GetTask()

	if task ~= "" then
		hud.show, hud.warn = true, true
		hud.hint = task
		hud.fraction = 0
		hud.nextAim = 0

		return true
	end

	if now >= hud.nextAim then
		hud.nextAim = now + AIM_EVERY

		readAim(wep, kit)
	end

	return hud.show
end






local function draw(a)
	local SH = MRP.SH
	local w, h = SH(312), SH(64)
	local x, y = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() * 0.6)
	local pad = SH(MRP.Space.SM)
	local tile = SH(40)
	local col = hud.warn and MRP.Color.Warning or MRP.Color.OverlayText

	surface.SetAlphaMultiplier(a)

	MRP.Draw.RoundedBox(x, y, w, h, SH(MRP.Radius.LG), MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, SH(MRP.Radius.LG), SH(1), MRP.Color.OverlayBorder)

	local tx, ty = x + pad, y + (h - tile) / 2

	MRP.Draw.RoundedBox(tx, ty, tile, tile, SH(MRP.Radius.MD), MRP.Alpha(col, 40))
	MRP.Icon(hud.icon, tx + tile * 0.2, ty + tile * 0.2, tile * 0.6, col)

	local cx = tx + tile + pad
	local cw = x + w - pad - cx

	MRP.Draw.Text(hud.title, MRP.Font.HudTitle, cx, y + pad - SH(2), MRP.Color.OverlayText,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if hud.percent then
		MRP.Draw.Text(hud.percent, MRP.Font.HudTitle, x + w - pad, y + pad - SH(2), MRP.Color.OverlaySoft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	 
	local bh = SH(6)
	local by = y + h / 2 - bh / 2 + SH(2)

	MRP.Draw.RoundedBox(cx, by, cw, bh, bh / 2, MRP.Color.OverlayTrack)

	local fill = math.Clamp(hud.fraction, 0, 1) * cw

	if fill >= bh then MRP.Draw.RoundedBox(cx, by, fill, bh, bh / 2, col) end

	MRP.Draw.Text(hud.hint, MRP.Font.HudText, cx, y + h - pad + SH(2),
		hud.warn and MRP.Color.Warning or MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	surface.SetAlphaMultiplier(1)
end

 
function T.DrawKitHUD(wep)
	if not MRP or not MRP.Draw or not MRP.SH then return end

	local show = update(wep)

	hud.alpha = math.Approach(hud.alpha, show and 1 or 0, FrameTime() * 6)

	if hud.alpha <= 0 then return end

	draw(hud.alpha)
end

 
 
 

local shop

 
function T.KitOffersNPC()
	local extra = T.Client and T.Client.extra
	local list = extra and extra.kits

	return istable(list) and list or {}
end

local function buy(id)
	net.Start("mrp_tuning.KitBuy")
		MRP.Net.WriteString(id, 16)
	net.SendToServer()
end

local function fillShop(list)
	list:Clear()

	local offers = T.KitOffersNPC()

	if #offers == 0 then
		local empty = list:Add("MRPPlaceholder")
		empty:SetIcon("tool")
		empty:SetTitle("Rien en vente")
		empty:SetText("L'atelier n'a rien à vendre pour le moment")

		return
	end

	for _, offer in ipairs(offers) do
		local kit = istable(offer) and T.KitByID[offer.id]

		if kit then
			local price = math.max(0, math.floor(tonumber(offer.price) or 0))

			local name = list:Add("MRPLabel")
			name:SetRole("BodyStrong")
			name:SetColor(MRP.Color.Text)
			name:SetText(kit.name)
			name:SetTall(MRP.S(26))

			local help = list:Add("MRPLabel")
			help:SetRole("Small")
			help:SetColor(MRP.Color.TextMuted)
			help:SetWrap(true)
			help:SetAutoHeight(true)
			help:SetText(kit.help)

			local btn = list:Add("MRPButton")
			btn:SetTall(MRP.S(38))
			btn:SetIcon(kit.icon)

			if offer.ok then
				btn:SetVariant("secondary")
				btn:SetLabel(("Acheter : %s"):format(T.Money(price)))
				btn.DoClick = function()
					MRP.Confirm(kit.name, ("Acheter pour %s ? L'objet arrive dans vos mains ; "
						.. "il se range dans l'inventaire comme une arme."):format(T.Money(price)),
						function() buy(kit.id) end, { confirmLabel = "Acheter" })
				end
			else
				btn:SetVariant("ghost")
				btn:SetEnabled(false)
				btn:SetLabel(isstring(offer.why) and offer.why or "Indisponible")
			end
		end
	end
end

 
 
 
 
function T.KitShopOpen()
	if IsValid(shop) then shop:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Se dépanner seul")
	f:SetSubtitle("Kit de réparation et roue de secours")
	f:SetResponsiveSize(0.3, 0.5, 440, 400, 600, 620)
	f:Open()

	shop = f

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	fillShop(list)

	 
	hook.Add("MRP_Tuning.State", list, function(panel)
		if IsValid(panel) then fillShop(panel) end
	end)

	return f
end

 
 
 
concommand.Add("mrp_tuning_kits", function() T.KitShopOpen() end)

 
 
 

 
 
local function customerInFront()
	local me = LocalPlayer()
	local tr = me:GetEyeTrace()

	if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:Alive()
		and tr.Entity:GetPos():DistToSqr(me:GetPos()) <= 200 * 200 then
		return tr.Entity
	end

	local best, bestD

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= me and ply:Alive() then
			local d = ply:GetPos():DistToSqr(me:GetPos())

			if d <= 120 * 120 and (not bestD or d < bestD) then best, bestD = ply, d end
		end
	end

	return best
end

local function sendOffer(id, customer, price)
	if not IsValid(customer) then return MRP.Notify("Le joueur n'est plus là.", "warning") end

	net.Start("mrp_tuning.KitOffer")
		MRP.Net.WriteString(id, 16)
		net.WriteEntity(customer)
		net.WriteUInt(math.Clamp(math.floor(tonumber(price) or 0), 0, 100000000), 32)
	net.SendToServer()
end

 
 
 
 
function T.KitSellTo(id, price)
	local kit = T.KitByID[id]
	if not kit then return end

	if not T.IsMechanic(LocalPlayer()) then return MRP.Notify("Réservé au mécanicien.", "warning") end

	local customer = customerInFront()
	if not customer then return MRP.Notify("Mettez-vous face au joueur à qui vous vendez.", "warning") end

	local stock = T.Garage and istable(T.Garage.consumables) and tonumber(T.Garage.consumables[kit.supply]) or 0

	if stock < 1 then
		return MRP.Notify(("Plus de %s en stock : Magasin de la tablette."):format(string.lower(kit.name)), "warning")
	end

	local lo, hi = T.KitResaleBounds(id)

	if tonumber(price) then return sendOffer(id, customer, math.Clamp(tonumber(price), lo, hi)) end

	MRP.Prompt(("Vendre : %s"):format(string.lower(kit.name)),
		("Votre prix, entre %s et %s. Vous encaissez %d %% du prix, le reste part à la ville. "
			.. "Le joueur reçoit votre proposition et l'accepte ou non."):format(
			T.Money(lo), T.Money(hi), math.floor(T.KitMechShare() * 100 + 0.5)),
		function(value) sendOffer(id, customer, value) end,
		{ numeric = true, min = lo, max = hi, default = hi, suffix = " $", confirmLabel = "Proposer" })
end

 
function T.KitSellMenu()
	local choices = {}

	for _, kit in ipairs(T.Kits) do
		local stock = T.Garage and istable(T.Garage.consumables) and tonumber(T.Garage.consumables[kit.supply]) or 0

		choices[#choices + 1] = {
			label = ("%s (%d en stock)"):format(kit.name, stock),
			data = kit.id,
			icon = kit.icon,
		}
	end

	MRP.Choose("Vendre au joueur devant vous", choices, function(_, _, id) T.KitSellTo(id) end)
end

 
concommand.Add("mrp_tuning_kit_sell", function(_, _, args)
	if not args[1] then return T.KitSellMenu() end

	T.KitSellTo(args[1] == "tyre" and "sparewheel" or args[1], tonumber(args[2]))
end)

local function registerTile()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_tuning.kitsell", {
		label = "Vendre un kit",
		icon  = "tool",
		order = 12,
		canSee = function() return T.IsMechanic(LocalPlayer()) end,
		run = function() T.KitSellMenu() end,
	})
end

 
 
hook.Add("Initialize", "mrp_tuning.KitTile", function()
	timer.Simple(0, registerTile)
end)

registerTile()

 
 
 

local function answer(n, accept)
	net.Start("mrp_tuning.KitAnswer")
		net.WriteUInt(n, 32)
		net.WriteBool(accept)
	net.SendToServer()
end

net.Receive("mrp_tuning.KitAsk", function()
	local data = MRP.Net.ReadTable(2000)
	if not istable(data) then return end

	local n = tonumber(data.id)
	local kit = T.KitByID[data.kit]

	if not n or not kit then return end

	local price = math.max(0, math.floor(tonumber(data.price) or 0))
	local mech = isstring(data.mech) and data.mech or "Le mécanicien"

	MRP.Confirm(kit.name,
		("%s vous propose %s pour %s. %s"):format(mech, string.lower(kit.name), T.Money(price), kit.help),
		function() answer(n, true) end,
		{ confirmLabel = "Acheter", cancelLabel = "Refuser", onCancel = function() answer(n, false) end })
end)

