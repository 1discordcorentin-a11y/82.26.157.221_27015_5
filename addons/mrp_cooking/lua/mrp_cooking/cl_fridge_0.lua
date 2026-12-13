-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_fridge.lua












local C = MRP_Cooking
local V = C.View






local previews = {}

local function preview(model)
	local e = previews[model]
	if IsValid(e) then return e end
	e = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	previews[model] = e
	return e
end

local function freePreviews()
	for _, e in pairs(previews) do if IsValid(e) then e:Remove() end end
	previews = {}
end

local function drawFood(item, x, y, w, h, hover, ok)
	local foodId = item.foods[#item.foods]
	local model = C.FoodModel(foodId, "", false)
	local e = preview(model)
	if not e then return end

	local mn, mx = e:GetModelBounds()
	local c = (mn + mx) / 2
	local r = math.max((mx - mn):Length() / 2, 0.5)

	e:SetPos(-c)
	e:SetAngles(Angle(0, hover and (RealTime() * 60) % 360 or 20, 0))
	e:SetupBones()

	 
	local ang = Angle(30, 200, 0)
	local camPos = -ang:Forward() * r * 3.2

	cam.Start3D(camPos, ang, 36, x, y, w, h, 0.5, r * 8)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(0.55, 0.55, 0.6)
		render.SetModelLighting(BOX_TOP, 1.3, 1.3, 1.25)
		render.SetModelLighting(BOX_FRONT, 1, 1, 1)
		render.SetModelLighting(BOX_BACK, 0.45, 0.5, 0.6)
		if not ok then render.SetBlend(0.35) end
		e:DrawModel()
		render.SetBlend(1)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

local function openFridge(fridge)
	local mins, maxs = fridge:OBBMins(), fridge:OBBMaxs()
	local face = fridge:LocalToWorld(Vector(maxs.x, 0, maxs.z * 0.6))
	local camPos = face + fridge:GetForward() * 34 + Vector(0, 0, 4)

	local cards = {}
	local mx, my = ScrW() / 2, ScrH() / 2

	V.Open({
		kind = "fridge", ent = fridge, reach = 170,
		pos = camPos, ang = (face - camPos):Angle(), fov = 60,

		press = function(code, x, y)
			if code == MOUSE_RIGHT then return V.Close() end
			if code ~= MOUSE_LEFT then return end

			for _, c in ipairs(cards) do
				if c.ok and x >= c.x and y >= c.y and x <= c.x + c.w and y <= c.y + c.h then
					C.Send(fridge, "take", c.index)
					return V.Close()
				end
			end
		end,

		move = function(x, y) mx, my = x, y end,

		 
		onClose = function()
			freePreviews()
			if IsValid(fridge) then C.Send(fridge, "close") end
		end,

		paint = function(w, h)
			 
			 
			local n = fridge:GetUnits()
			V.Title(w, "Réfrigérateur", ("Stock : %d / %d produits (un carton en apporte %d)"):format(n, C.FridgeCapacity(), C.CrateUnits()))

			 
			local items = C.FridgeItems
			local cols = math.min(#items, 4)
			local cw, ch, gap = MRP.S(250), MRP.S(190), MRP.S(18)
			local rows = math.ceil(#items / cols)
			local total = cols * cw + (cols - 1) * gap
			local x0 = (w - total) / 2
			local y0 = h / 2 - (rows * ch + (rows - 1) * gap) / 2

			cards = {}

			for i, item in ipairs(items) do
				local col = (i - 1) % cols
				local row = math.floor((i - 1) / cols)
				local x, y = x0 + col * (cw + gap), y0 + row * (ch + gap)
				local ok = n >= item.units
				local hover = ok and mx >= x and my >= y and mx <= x + cw and my <= y + ch

				cards[#cards + 1] = { x = x, y = y, w = cw, h = ch, ok = ok, index = i }

				MRP.Draw.RoundedBox(x, y, cw, ch, MRP.S(MRP.Radius.LG), hover and MRP.Color.OverlayRaise or MRP.Color.OverlayBg)
				if hover then
					 
					MRP.Draw.Outline(x, y, cw, ch, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Thin), MRP.Color.Primary)
				end

				drawFood(item, math.floor(x + MRP.S(20)), math.floor(y + MRP.S(8)), math.floor(cw - MRP.S(40)), math.floor(MRP.S(112)), hover, ok)
				MRP.Draw.Text(item.name, MRP.Font.BodyStrong, x + cw / 2, y + MRP.S(136),
					ok and MRP.Color.OverlayText or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				local can = math.floor(n / item.units)
				MRP.Draw.Text(ok and (can .. " disponible" .. (can > 1 and "s" or "") .. (item.units > 1 and (", " .. item.units .. " produits l'unité") or "")) or "Stock insuffisant",
					MRP.Font.Small, x + cw / 2, y + MRP.S(162), ok and MRP.Color.OverlaySoft or MRP.Color.Warning,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			V.Hint(w, h, n > 0 and "Cliquez un aliment pour le prendre en main ; lâchez un aliment intact contre le frigo pour le ranger ; {touche:+jump} : refermer"
				or "Le frigo est vide : faites-vous livrer depuis la passe, puis amenez le carton contre le frigo")
			V.Cursor(mx, my, false)
		end,
	})
end

net.Receive(C.Net.FridgeView, function()
	local fridge = net.ReadEntity()
	if IsValid(fridge) then openFridge(fridge) end
end)

