-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_screen.lua




















local C = MRP_Cooking
local G = C.Game
local S = MRP.Screen
local Col = S.Col

local W, H = 640, 400
local PAD = 20
local TOP = 66

local ctx = {}

local function tone(key) return MRP.Color[key] or Col("Text") end

 
 
 






local function eye(x, y)
	local on = S.Focused(ctx.ent)
	if S.IconButton("eye", x, y, 36, 36, "eye", { active = on }) then
		S.ToggleFocus(ctx.ent, ctx.surf)
	end
end

local function frame(w, h, title, status, statusTone)
	 
	 
	 
	 
	S.Rect(0, 0, w, h, 0, Col("Bg"))
	S.Text(S.Fit(title, MRP.Font.H3, w - PAD * 2 - 230), MRP.Font.H3, PAD, 34, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	eye(w - PAD - 36, 16)

	if status then
		local col = tone(statusTone or "TextMuted")
		local font = MRP.Font.Micro
		local tw = S.TextW(status, font) + 28
		local right = w - PAD - 44 - (ctx.headerRight or 0)
		S.Rect(right - tw, 22, tw, 24, MRP.Radius.Pill, MRP.Alpha(col, 38))
		S.Circle(right - tw + 11, 34, 3.5, col)
		S.Text(status, font, right - tw + 19, 34, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function section(text, x, y)
	S.Text(string.upper(text), MRP.Font.Label, x, y, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function farView(w, h, title, line, lineTone)
	S.Rect(0, 0, w, h, 0, Col("Bg"))
	S.Rect(PAD, h / 2 - 40, 6, 80, 3, MRP.Color.Primary)
	S.Text(S.Fit(title, MRP.Font.H2, w - PAD * 3), MRP.Font.H2, PAD + 22, h / 2 - 16, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(line or "", MRP.Font.BodyStrong, w - PAD * 3), MRP.Font.BodyStrong, PAD + 22, h / 2 + 22,
		tone(lineTone or "TextMuted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function empty(w, text, sub, y)
	y = y or TOP + 70
	S.Icon("food", w / 2 - 22, y, 44, Col("Muted"))
	S.Text(text, MRP.Font.BodyStrong, w / 2, y + 70, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if sub then S.Wrap(sub, MRP.Font.Small, PAD * 2, y + 92, w - PAD * 4, Col("Muted"), 4) end
end

local function button(id, x, y, w, h, label, opts)
	opts = opts or {}
	if not ctx.canAct then opts.disabled = true end
	return S.Button(id, x, y, w, h, label, opts)
end

 
 
 

 
local function demand(st)
	local out, order = {}, {}
	for _, t in ipairs(st and st.tickets or {}) do
		local d = C.Dish(t.dish)
		for _, p in ipairs(d and d.parts or {}) do
			if p.form then
				local key = p.food .. ":" .. p.form
				if not out[key] then
					out[key] = { food = p.food, form = p.form, n = 0 }
					order[#order + 1] = key
				end
				out[key].n = out[key].n + 1
			end
		end
	end
	return out, order
end

local function drawBoard(ent)
	local bins = C.BinsOf(ent)
	local st = C.StateOf(ent)
	local n = st and #st.tickets or 0

	frame(W, H, "Plan de travail", n .. (n > 1 and " tickets" or " ticket"), "Info")
	section("Mise en place", PAD, TOP + 6)

	local have = {}
	for i = 1, C.BinSlots do
		local b = bins[i]
		local y = TOP + 22 + (i - 1) * 50

		S.Rect(PAD, y, 330, 44, MRP.Radius.MD, Col("Raise"))
		S.Text(("Bac %d"):format(i), MRP.Font.Micro, PAD + 12, y + 22, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if b then
			local key = b.food .. ":" .. b.form
			have[key] = (have[key] or 0) + b.n
			S.Text(S.Fit(C.FoodLabel(b.food, b.form, true), MRP.Font.BodyStrong, 170), MRP.Font.BodyStrong, PAD + 64, y + 22,
				Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			S.Text(("%d, %d %%"):format(b.n, math.floor(b.q * 100 + 0.5)), MRP.Font.SmallStrong, PAD + 318, y + 22,
				b.n >= C.BinCapacity and MRP.Color.Warning or Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		else
			S.Text("Vide", MRP.Font.Small, PAD + 64, y + 22, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local rx, rw = PAD + 348, W - PAD * 2 - 348
	section("Demandé", rx, TOP + 6)

	local need, order = demand(st)
	if #order == 0 then
		S.Wrap("Aucun ticket en attente de préparation.", MRP.Font.Small, rx, TOP + 24, rw, Col("Muted"), 3)
	end

	for i = 1, math.min(#order, 6) do
		local d = need[order[i]]
		local ok = (have[order[i]] or 0) >= d.n
		local y = TOP + 22 + (i - 1) * 32
		S.Text(S.Fit(C.FoodLabel(d.food, d.form, true), MRP.Font.Small, rw - 50), MRP.Font.Small, rx, y + 12, Col("Text"),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(("%d/%d"):format(have[order[i]] or 0, d.n), MRP.Font.SmallStrong, rx + rw, y + 12,
			ok and MRP.Color.Success or MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	S.Wrap("Posez un ingrédient entier sur la planche, clic gauche au couteau pour le couper, puis versez-le dans un bac.",
		MRP.Font.Small, PAD, H - PAD - 34, W - PAD * 2, Col("Muted"), 2)
end

 
 
 

local HEAT_WORDS = { [0] = "Éteint", "Doux", "Moyen", "Vif" }

local function cookBar(x, y, w, value, label)
	local h = 14
	S.Rect(x, y, w, h, h / 2, Col("Track"))
	S.Rect(x + G.PullLow / C.Burn * w, y, (G.PullHigh - G.PullLow) / C.Burn * w, h, 3, MRP.Alpha(MRP.Color.Success, 100))
	S.Bar(x, y, w, h, math.min(value, C.Burn) / C.Burn, value >= C.Burn and MRP.Color.Danger or MRP.Color.Warning, MRP.Color.Transparent)
	local word, key = G.CookState(value)
	S.Text(label, MRP.Font.Micro, x, y - 10, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(word, MRP.Font.Micro, x + w, y - 10, tone(key), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawStove(ent)
	local busy = 0
	for slot = 1, C.Slots do if IsValid(ent["GetPan" .. slot](ent)) then busy = busy + 1 end end

	frame(W, H, "Fourneau", busy > 0 and (busy .. " en cuisson") or "Au repos", busy > 0 and "Warning" or "TextMuted")

	local gap = 14
	local cw = (W - PAD * 2 - gap) / 2

	for slot = 1, C.Slots do
		local x, y, h = PAD + (slot - 1) * (cw + gap), TOP, H - TOP - PAD - 30
		local food = ent["GetPan" .. slot](ent)
		local heat = ent["GetHeat" .. slot](ent)

		S.Rect(x, y, cw, h, MRP.Radius.LG, Col("Raise"))
		section(("Feu %d, %s"):format(slot, HEAT_WORDS[heat]), x + 14, y + 18)

		for k = 1, C.HeatLevels do
			S.Rect(x + cw - 14 - (C.HeatLevels - k + 1) * 16, y + 11, 12, 14, 3, k <= heat and MRP.Color.Info or Col("Track"))
		end

		local pot = ent["GetTool" .. slot](ent) == 1
		local def = IsValid(food) and C.Foods[food:GetFoodID()]
		local stirs = pot or (def and def.cook and def.cook.mode == "stir")

		if pot then
			local water = ent["GetWater" .. slot](ent)
			S.Text(water >= 1 and "L'eau bout" or (water > 0.05 and "L'eau chauffe" or "Eau froide"), MRP.Font.Micro, x + cw - 14, y + 50,
				water >= 1 and MRP.Color.Success or Col("Muted"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		if IsValid(food) then
			S.Text(C.FoodLabel(food:GetFoodID(), food:GetForm(), false), MRP.Font.BodyStrong, x + 14, y + 50, Col("Text"),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if stirs then
				cookBar(x + 14, y + 96, cw - 28, food:GetCookA(), "Cuisson")
				local b = food:GetCookB()
				S.Text(b >= 0.6 and "Ça attache : remuez !" or "Remuez de temps en temps", MRP.Font.SmallStrong, x + cw / 2, y + 146,
					b >= 0.6 and MRP.Color.Warning or Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				cookBar(x + 14, y + 96, cw - 28, food:GetCookA(), "Dessous")
				cookBar(x + 14, y + 146, cw - 28, food:GetCookB(), "Dessus")
			end

			local done = stirs and food:GetCookA() >= G.PullLow or (not stirs and G.Cooked(food:GetCookA(), food:GetCookB()))
			S.Text(done and (pot and "Prêtes à égoutter" or "Prêt à retirer") or (stirs and "Visez-la pour remuer" or "Faites sauter à mi-cuisson"),
				MRP.Font.SmallStrong, x + cw / 2, y + h - 26, done and MRP.Color.Success or Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			S.Wrap(pot and "Casserole d'eau. Allumez, attendez l'ébullition, puis lâchez-y les pâtes."
				or "Poêle vide. Posez-y la viande, puis visez-la pour cuisiner.", MRP.Font.Small, x + 14, y + 66, cw - 28, Col("Muted"), 3)
		end
	end

	S.Text("Visez une manette : allumer le feu ; visez une poêle : cuisiner", MRP.Font.Small, W / 2, H - PAD - 10, Col("Muted"),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawOven(ent)
	local busy = 0
	for slot = 1, #C.Anchor.oven do if IsValid(ent["GetPan" .. slot](ent)) then busy = busy + 1 end end

	frame(W, H, "Four", busy > 0 and (busy .. " en cuisson") or "Au repos", busy > 0 and "Warning" or "TextMuted")

	local gap = 14
	local cw = (W - PAD * 2 - gap) / 2

	 
	for k, slot in ipairs({ 2, 1 }) do
		local x, y, h = PAD + (k - 1) * (cw + gap), TOP, H - TOP - PAD - 30
		local plate = ent["GetPan" .. slot](ent)
		local heat = ent["GetHeat" .. slot](ent)

		S.Rect(x, y, cw, h, MRP.Radius.LG, Col("Raise"))
		section(("Étage %s, %s"):format(slot == 2 and "du haut" or "du bas", HEAT_WORDS[heat]), x + 14, y + 18)

		for n = 1, C.HeatLevels do
			S.Rect(x + cw - 14 - (C.HeatLevels - n + 1) * 16, y + 11, 12, 14, 3, n <= heat and MRP.Color.Warning or Col("Track"))
		end

		if IsValid(plate) then
			local dish = C.Dish(plate:GetDishID())
			S.Text(dish and dish.name or "Pizza", MRP.Font.BodyStrong, x + 14, y + 50, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			cookBar(x + 14, y + 96, cw - 28, plate:GetBake(), "Cuisson")

			local b = plate:GetBake()
			local line, col = "Surveillez par le hublot", Col("Soft")
			if heat == 0 then line, col = "Four éteint : allumez l'étage", MRP.Color.Warning
			elseif b >= C.Burn then line, col = "Ça brûle ! Sortez-la", MRP.Color.Danger
			elseif b >= G.PullLow then line, col = "À point : sortez-la", MRP.Color.Success end
			S.Text(line, MRP.Font.SmallStrong, x + cw / 2, y + h - 26, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			S.Wrap("Libre. Lâchez une pizza devant la porte pour l'enfourner.", MRP.Font.Small, x + 14, y + 44, cw - 28, Col("Muted"), 3)
		end
	end

	S.Text("Visez une manette : régler l'étage ; visez une porte : le hublot", MRP.Font.Small, W / 2, H - PAD - 10, Col("Muted"),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 

local KIND_LABEL = { player = "Sur place", cook = "Comptoir" }

local function drawTicket(ent, t, x, y, w, h)
	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Raise"))
	S.Text("N° " .. t.id, MRP.Font.BodyStrong, x + 12, y + 20, MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(KIND_LABEL[t.kind] or "", MRP.Font.Micro, x + 12, y + 42, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if S.IconButton("cancel" .. t.id, x + w - 32, y + 6, 26, 26, "close", { disabled = not ctx.canAct, size = 0.45 }) and ctx.canAct then
		C.Send(ent, "cancel", t.id)
	end

	local dish = C.Dish(t.dish)
	S.Text(S.Fit(dish and dish.name or t.dish, MRP.Font.BodyStrong, w - 24), MRP.Font.BodyStrong, x + 12, y + 68,
		Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(t.who, MRP.Font.Small, w - 70), MRP.Font.Small, x + 12, y + 90, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if t.expires > 0 then
		local left = math.max(0, math.floor(t.expires - CurTime()))
		S.Text(("%d:%02d"):format(math.floor(left / 60), left % 60), MRP.Font.Micro, x + w - 12, y + 90,
			left < 60 and MRP.Color.Warning or Col("Muted"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
local function drawRecipes(ent)
	local dishes = C.Dishes()
	local pages = math.max(1, math.ceil(#dishes / 2))
	local page = math.Clamp(ent.mrpRecipePage or 1, 1, pages)
	local gap = 14
	local cw = (W - PAD * 2 - gap) / 2

	for k = 1, 2 do
		local d = dishes[(page - 1) * 2 + k]
		if not d then break end

		local x, y, h = PAD + (k - 1) * (cw + gap), TOP, H - TOP - PAD - (pages > 1 and 40 or 0)
		local cont = C.ContainerByID[d.container]

		S.Rect(x, y, cw, h, MRP.Radius.LG, Col("Raise"))
		S.Text(S.Fit(d.name, MRP.Font.BodyStrong, cw - 24), MRP.Font.BodyStrong, x + 12, y + 20, Col("Text"),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(("%s, %s"):format(cont and (cont.rolled and "Pâte étalée au rouleau" or ("Sur : " .. cont.name)) or d.container,
			d.ordered and "dans cet ordre, de bas en haut" or "dans n'importe quel ordre"),
			MRP.Font.Micro, x + 12, y + 42, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		for i, part in ipairs(d.parts) do
			local ly = y + 62 + (i - 1) * 30
			S.Circle(x + 22, ly + 10, 10, MRP.Alpha(MRP.Color.Accent, 40))
			S.Text(tostring(d.ordered and i or "•"), MRP.Font.Micro, x + 22, ly + 10, MRP.Color.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			S.Text(S.Fit(C.PartLabel(part), MRP.Font.Small, cw - 60), MRP.Font.Small, x + 42, ly + 10, Col("Text"),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if d.baked then
			local ly = y + 62 + #d.parts * 30
			S.Circle(x + 22, ly + 10, 10, MRP.Alpha(MRP.Color.Warning, 40))
			S.Icon("clock", x + 15, ly + 3, 14, MRP.Color.Warning)
			S.Text("Au four, jusqu'à ce qu'elle dore", MRP.Font.Small, x + 42, ly + 10, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if pages > 1 then
		local y = H - PAD - 32
		if S.Arrow("rprev", PAD, y, 40, 30, "left", page <= 1) then ent.mrpRecipePage = page - 1 end
		S.Dots(W / 2, y + 15, page, pages)
		if S.Arrow("rnext", W - PAD - 40, y, 40, 30, "right", page >= pages) then ent.mrpRecipePage = page + 1 end
	end
end

local function drawPassKitchen(ent)
	local st = C.StateOf(ent)
	local tickets = st and st.tickets or {}
	local open = st == nil or st.open

	ctx.headerRight = 88
	frame(W, H, ent.mrpRecipes and "Passe : recettes" or "Passe : cuisine",
		open and (#tickets .. (#tickets > 1 and " tickets" or " ticket")) or "Fermée", open and "Success" or "Warning")
	ctx.headerRight = nil

	if S.IconButton("manage", W - PAD - 80, 16, 36, 36, "settings", { disabled = not ctx.canAct }) and ctx.canAct then
		if C.OpenManage then C.OpenManage(ent) end
	end

	 
	if S.IconButton("recipes", W - PAD - 124, 16, 36, 36, "layers", { active = ent.mrpRecipes }) then
		ent.mrpRecipes = not ent.mrpRecipes
	end

	if ent.mrpRecipes then return drawRecipes(ent) end

	 
	local conts = C.PassContainers()
	local bw = (W - PAD * 2 - 8 * (#conts - 1)) / #conts
	for k, cont in ipairs(conts) do
		if button("plate" .. cont.index, PAD + (k - 1) * (bw + 8), H - PAD - 44, bw, 44, "Prendre : " .. cont.name,
			{ variant = "ghost", font = MRP.Font.SmallStrong }) then
			C.Send(ent, "plate", cont.index)
		end
	end

	if #tickets == 0 then
		return empty(W, "Aucune commande", "Les clients commandent à la borne ou de l'autre côté de la passe.", TOP + 10)
	end

	local gap = 12
	local cw = (W - PAD * 2 - gap * 2) / 3
	local ch = H - TOP - PAD - 60

	for i = 1, math.min(#tickets, 3) do
		drawTicket(ent, tickets[i], PAD + (i - 1) * (cw + gap), TOP, cw, ch)
	end

	if #tickets > 3 then
		S.Text(("+ %d autres sur le comptoir"):format(#tickets - 3), MRP.Font.Micro, W - PAD, TOP - 8, Col("Muted"),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end









local function serving(owner, st)
	return st ~= nil and st.open and owner ~= nil and C.IsCook(owner)
end

 
 
 
local function drawMenu(ent, w, top, rows, rowH)
	local owner = C.OwnerOf(ent)
	local st = C.StateOf(ent)
	local me = LocalPlayer()

	local list = {}
	for _, d in ipairs(C.Dishes()) do
		local m = st and st.menu[d.id]
		if m and m.on then list[#list + 1] = { dish = d, price = m.price } end
	end

	if #list == 0 then return empty(w, "Rien à la carte pour l'instant", nil, top + 20) end

	local pages = math.max(1, math.ceil(#list / rows))
	local page = math.Clamp(ent.mrpMenuPage or 1, 1, pages)
	local isOwner = owner == me
	local ordered = false

	for r = 1, rows do
		local item = list[(page - 1) * rows + r]
		if not item then break end

		local d = item.dish
		local y = top + (r - 1) * (rowH + 8)

		S.Rect(PAD, y, w - PAD * 2, rowH, MRP.Radius.MD, Col("Raise"))
		S.Text(S.Fit(d.name, MRP.Font.BodyStrong, w - PAD * 2 - 190), MRP.Font.BodyStrong, PAD + 14, y + rowH / 2 - 10,
			Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(("%s, nourrit jusqu'à %d %%"):format(MRP.Money(item.price), d.energy), MRP.Font.Small, PAD + 14, y + rowH / 2 + 12,
			Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if S.Button("order" .. d.id, w - PAD - 150, y + (rowH - 40) / 2, 140, 40, "Commander",
			{ variant = "ghost", disabled = isOwner, font = MRP.Font.SmallStrong }) then
			C.Send(ent, "order", C.DishIndex(d.id))
			ordered = true
		end
	end

	if pages > 1 then
		local y = top + rows * (rowH + 8)
		if S.Arrow("mprev", PAD, y, 40, 30, "left", page <= 1) then ent.mrpMenuPage = page - 1 end
		if S.Arrow("mnext", PAD + 48, y, 40, 30, "right", page >= pages) then ent.mrpMenuPage = page + 1 end
	end

	return ordered
end

 
local function mine(ent)
	local st = C.StateOf(ent)
	local out = {}
	for _, t in ipairs(st and st.tickets or {}) do
		if t.customer == LocalPlayer() then out[#out + 1] = t end
	end
	return out
end

local function drawPassCustomer(ent)
	local owner = C.OwnerOf(ent)
	local st = C.StateOf(ent)
	local open = serving(owner, st)

	frame(W, H, owner and ("Chez " .. owner:Nick()) or "Comptoir", open and "Ouvert" or "Fermé", open and "Success" or "Warning")

	if not open then return empty(W, "La cuisine est fermée", "Revenez quand le cuisinier sera en service.") end

	drawMenu(ent, W, TOP + 8, 4, 56)

	local list = mine(ent)
	if #list > 0 then
		S.Text(("Votre commande n° %d est en préparation"):format(list[1].id), MRP.Font.SmallStrong,
			W - PAD, H - PAD - 10, MRP.Color.Accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local KW, KH = 480, 810

local ORDER_WAIT = 4       
local THANKS = 8           

 
 
 
 
 
local function thanks(ent, list)
	local o = ent.mrpOrder
	if not o then return nil end

	if not o.id then
		if CurTime() - o.at > ORDER_WAIT then
			ent.mrpOrder = nil
			return nil
		end

		for _, t in ipairs(list) do
			if not o.had[t.id] then o.id = t.id end
		end
		if not o.id then return nil end

		 
		o.at = CurTime()
	elseif CurTime() - o.at > THANKS then
		ent.mrpOrder = nil
		return nil
	end

	return o.id
end

local function drawKiosk(ent)
	local owner = C.OwnerOf(ent)
	local st = C.StateOf(ent)
	local open = serving(owner, st)

	 
	 
	S.Rect(0, 0, KW, KH, 0, Col("Bg"))
	S.Rect(0, 0, KW, 150, 0, Col("Raise"))
	S.Text("Commandez ici", MRP.Font.H1, KW / 2, 58, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	S.Text(owner and ("Cuisine de " .. owner:Nick()) or "Borne hors service", MRP.Font.BodyStrong, KW / 2, 104,
		Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	eye(KW - PAD - 36, PAD)

	if not open then
		return empty(KW, "Fermé pour le moment", "Revenez quand le cuisinier sera en service.", 260)
	end

	 
	local list = mine(ent)
	local number = thanks(ent, list)
	if number then
		S.Text("Merci !", MRP.Font.H2, KW / 2, 230, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Text("Votre numéro", MRP.Font.BodyStrong, KW / 2, 290, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.TextGrad(tostring(number), MRP.Font.Hero, KW / 2, 380, MRP.Grad.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Wrap("Nous vous prévenons quand il est prêt. Récupérez-le à la passe.", MRP.Font.Body, 60, 470, KW - 120, Col("Soft"), 3)
		return
	end

	S.Text(string.upper("La carte"), MRP.Font.Label, PAD, 186, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if drawMenu(ent, KW, 204, 6, 70) then
		 
		local had = {}
		for _, t in ipairs(list) do had[t.id] = true end
		ent.mrpOrder = { at = CurTime(), had = had }
	end

	 
	local y = KH - 120
	S.Rect(PAD, y, KW - PAD * 2, 100, MRP.Radius.LG, Col("Raise"))
	S.Text("EN PRÉPARATION", MRP.Font.Label, PAD + 16, y + 20, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local nums = {}
	for _, t in ipairs(st.tickets) do
		if t.kind == "player" then nums[#nums + 1] = tostring(t.id) end
	end
	S.Text(#nums > 0 and table.concat(nums, "   ") or "Aucune", MRP.Font.H3, PAD + 16, y + 60,
		#list > 0 and MRP.Color.Accent or Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 

local DRAW = {
	board = function(ent) drawBoard(ent) end,
	stove = function(ent) drawStove(ent) end,
	oven = function(ent) drawOven(ent) end,
	pass = function(ent, side)
		if side == "front" then drawPassKitchen(ent) else drawPassCustomer(ent) end
	end,
	kiosk = function(ent) drawKiosk(ent) end,
}

local function farLine(ent, side)
	if ent.Kind == "stove" then
		for slot = 1, C.Slots do
			local f = ent["GetPan" .. slot](ent)
			if IsValid(f) and ent["GetTool" .. slot](ent) ~= 1 and C.FoodBurnt and C.FoodBurnt(f) then return "Ça brûle !", "Danger" end
		end
		for slot = 1, C.Slots do
			if IsValid(ent["GetPan" .. slot](ent)) then return "En cuisson", "Warning" end
		end
		return "Au repos"
	end

	if ent.Kind == "oven" then
		for slot = 1, #C.Anchor.oven do
			local p = ent["GetPan" .. slot](ent)
			if IsValid(p) and p:GetBake() >= C.Burn then return "Ça brûle !", "Danger" end
			if IsValid(p) and p:GetBake() >= G.PullLow then return "Pizza à point", "Success" end
		end
		for slot = 1, #C.Anchor.oven do
			if IsValid(ent["GetPan" .. slot](ent)) then return "En cuisson", "Warning" end
		end
		return "Au repos"
	end

	local st = C.StateOf(ent)
	if (ent.Kind == "pass" and side == "back") or ent.Kind == "kiosk" then
		local open = serving(C.OwnerOf(ent), st)
		return open and "Ouvert : venez commander" or "Fermé", open and "Success" or "Warning"
	end

	local n = st and #st.tickets or 0
	return n > 0 and (n .. (n > 1 and " commandes" or " commande")) or "Aucune commande"
end

local function drawSide(ent, surf, side)
	local D = MRP.Device
	local w = ent.Kind == "kiosk" and KW or W
	local h = ent.Kind == "kiosk" and KH or H

	local o, ang, right, down, normal = S.Place(ent, surf)
	local eye = EyePos()

	if (eye - o):Dot(normal) <= 0 then return end

	local near = eye:DistToSqr(o) < D.FullDist * D.FullDist

	local cx, cy
	if near and not (C.View and C.View.current) then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, w, h) end

	local tier = S.Resolution and S.Resolution(ent, o, right, surf.width, w) or 1

	local owner = C.OwnerOf(ent)
	local me = LocalPlayer()
	ctx.canAct = owner == me and C.IsCook(me)
	ctx.ent, ctx.surf = ent, surf

	cam.Start3D2D(o, ang, S.Scale(surf.width, w, tier))
		S.Begin(ent, cx, cy, tier)

		local public = ent.Kind == "kiosk" or (ent.Kind == "pass" and side == "back")
		local closed = not owner or not C.IsCook(owner)
		local title = C.Stations[ent.Kind].name

		if not near then
			farView(w, h, title, farLine(ent, side))
		elseif closed and not public then
			farView(w, h, title, owner and "Le cuisinier n'est pas en service" or "Sans propriétaire", "Warning")
		else
			DRAW[ent.Kind](ent, side)
		end

		S.End()
	cam.End3D2D()
end

function C.DrawStation(ent)
	local D = MRP.Device
	if EyePos():DistToSqr(ent:GetPos()) > D.DrawDist * D.DrawDist then return end

	local surfs = C.ScreensOf(ent)
	if not surfs or not DRAW[ent.Kind] then return end

	for side, surf in pairs(surfs) do drawSide(ent, surf, side) end
end

