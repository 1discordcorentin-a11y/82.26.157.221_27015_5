-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_model.lua



















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
T.Catalog = T.Catalog or { slots = {} }

 
 
 

 
 
function T.PartKey(slotID, option)
	return tostring(slotID) .. ":" .. tostring(option)
end

 
 
 
 
 
 
function T.NormOption(slot, option)
	if not slot then return nil end

	if slot.kind == "choice" then
		option = tostring(option or "")

		 
		 
		if slot.dynamic then
			local opt = slot.parse(option)

			return opt and opt.id or nil
		end

		return slot.optionByID[option] and option or nil
	end

	local grade = tonumber(option)
	if not grade or grade ~= math.floor(grade) then return nil end
	if grade < 2 or grade > slot.maxGrade then return nil end

	return grade
end

 
 
function T.OptionOf(slot, option)
	if isstring(slot) then slot = T.SlotByID[slot] end
	if not slot or slot.kind ~= "choice" then return nil end

	option = tostring(option or "")

	if slot.dynamic then return slot.parse(option) end

	return slot.optionByID[option]
end

 
function T.ParsePart(key)
	if not isstring(key) then return nil end

	local slotID, option = string.match(key, "^([%w_]+):([%w_]+)$")
	local slot = slotID and T.SlotByID[slotID]
	local norm = slot and T.NormOption(slot, option)

	if norm == nil then return nil end

	return slot, norm
end

 
function T.PartName(slot, option)
	if isstring(slot) then slot = T.SlotByID[slot] end
	if not slot then return "?" end

	if option == nil or option == 1 then return slot.name .. " d'origine" end

	if slot.kind == "choice" then
		local opt = T.OptionOf(slot, option)

		return opt and opt.name or slot.name
	end

	return slot.name .. " " .. T.GradeName(option)
end

 
function T.Rarity(slot, option)
	if not slot or slot.kind == "choice" then return nil end

	return tonumber(option) or 1
end

 
 
 

local function override(slotID)
	local slots = T.Catalog and T.Catalog.slots

	return istable(slots) and slots[slotID] or nil
end

 
 
function T.Enabled(slotID)
	local o = override(slotID)

	return not (o and o.enabled == false)
end

 
function T.Scale(slotID)
	local o = override(slotID)
	local s = o and tonumber(o.scale)

	if not s or s ~= s then return 1 end

	return math.Clamp(s, 0, 2)
end










function T.VehiclePrice(class)
	if not isstring(class) then return 0 end

	if SERVER then
		local line = MRP_Concession and MRP_Concession.Catalog and MRP_Concession.Catalog[class]

		return line and tonumber(line.price) or 0
	end

	local data = MRP.Sync and MRP.Sync.Get("mrp_concession.catalog")

	for _, v in ipairs(istable(data) and istable(data.vehicles) and data.vehicles or {}) do
		if v.class == class then return tonumber(v.price) or 0 end
	end

	return 0
end

 
local CAR_RATES = {
	[2] = { "adaptable_rate", 7 },
	[3] = { "sport_rate", 10 },
	[4] = { "prepa_rate", 13 },
}

 
function T.GradeRate(grade)
	local def = CAR_RATES[tonumber(grade) or 0]
	if not def then return 0 end

	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", def[1]))
	if v == nil then return def[2] end

	return math.Clamp(v, 0, 50)
end

 
 
 
 
 
function T.Price(slot, option, class)
	if isstring(slot) then slot = T.SlotByID[slot] end
	if not slot then return 0, "money" end

	local o = override(slot.id)
	local prices = o and istable(o.prices) and o.prices or nil

	 
	 
	if slot.paintLayer then return T.PaintPrice(slot.paintLayer, option, class) end

	 
	 
	if slot.bodykitIndex then
		local opt = T.OptionOf(slot, option)

		return opt and opt.kit and T.BodyKitPrice(opt.kit.class, slot.bodykitIndex) or 0, "money"
	end

	if slot.kind == "choice" then
		local opt = T.OptionOf(slot, option)

		 
		local key = opt and opt.priceKey or tostring(option)
		local base = opt and (opt.price or (slot.optionByID[key] and slot.optionByID[key].price))
		local custom = prices and tonumber(prices[key])
		local price = math.max(0, math.floor(custom or base or 0))

		 
		 
		if slot.carScaled and class and price > 0 and T.CarFactor then
			price = math.floor(price * T.CarFactor(class) + 0.5)
		end

		return price, "money"
	end

	local grade = tonumber(option) or 1
	if grade < 2 then return 0, "money" end

	






	if grade == T.GOLD_GRADE then
		local unlock = T.GradeAmount(slot, grade) or 0
		if unlock <= 0 then return 0, "gold" end

		return math.max(0, math.floor(T.GradeAmount(slot, grade - 1) or 0)), "money"
	end

	local car, rate = T.VehiclePrice(class), T.GradeRate(grade)

	if car > 0 and rate > 0 then return math.floor(car * rate / 100), "money" end

	local custom = prices and tonumber(prices[tostring(grade)])
	local amount = custom or slot.prices[grade - 1] or 0

	return math.max(0, math.floor(amount)), "money"
end

 
 
 
 
function T.IsCosmeticSlot(slot)
	if isstring(slot) then slot = T.SlotByID[slot] end

	return slot ~= nil and (slot.paintLayer ~= nil or slot.carScaled == true or slot.bodykitIndex ~= nil)
end

 
 
 
 
function T.PriceFor(isVIP, slot, option, class)
	if isstring(slot) then slot = T.SlotByID[slot] end

	local price, currency = T.Price(slot, option, class)

	if isVIP and currency == "money" and price > 0 and T.IsCosmeticSlot(slot) and T.PaintVIPDiscount then
		price = math.floor(price * (1 - T.PaintVIPDiscount()))
	end

	return price, currency
end

 
 
 
function T.GradeAmount(slot, grade, customOnly)
	if isstring(slot) then slot = T.SlotByID[slot] end
	if not (slot and slot.prices) then return nil end

	local o = override(slot.id)
	local prices = o and istable(o.prices) and o.prices or nil
	local custom = prices and tonumber(prices[tostring(grade)])

	if customOnly then return custom end

	return custom or slot.prices[grade - 1] or 0
end

 
 
 

 
 
 
 
 
 
 
 
function T.Effective(fitted)
	fitted = fitted or {}

	local out = {}

	for _, slot in ipairs(T.Slots) do
		local option = T.NormOption(slot, fitted[slot.id])

		if option ~= nil then
			local entry = { option = option, effective = option }

			if slot.kind == "tier" and slot.requires then
				local req = T.SlotByID[slot.requires.slot]
				local reqGrade = req and T.NormOption(req, fitted[req.id]) or 1
				local cap = reqGrade + (slot.requires.slack or 0)

				if option > cap then
					entry.effective = cap
					entry.cappedBy = req and req.id or nil
				end
			end

			out[slot.id] = entry
		end
	end

	return out
end

 
 
 

 
 
T.EquipKeys = { lockpick = true, armor = true, wheelScale = true, paint = true, rimModel = true,
	gradient = true, finish = true }

 
 
 
 
 
 
 
 
 
 
 
function T.Compose(fitted)
	local mods, sets, equip = {}, {}, { lockpick = 0, armor = 0, alarm = 1, wheelScale = 1 }

	for slotID, entry in pairs(T.Effective(fitted)) do
		local slot = T.SlotByID[slotID]

		if slot.paintLayer then
			 
			equip.paintjob = equip.paintjob or {}
			equip.paintjob[slot.paintLayer] = entry.option
		elseif slot.kind == "choice" then
			local opt = T.OptionOf(slot, entry.option)

			 
			if opt and opt.horn then equip.horn = opt.id end

			 
			if opt and opt.kit then
				equip.bodygroups = equip.bodygroups or {}
				equip.bodygroups[opt.kit.index] = opt.kit.variant
			end

			for key, eff in pairs(opt and opt.effects or {}) do
				if T.EquipKeys[key] and eff.value ~= nil then
					equip[key] = eff.value
				elseif eff.set ~= nil then
					sets[key] = eff.set
				elseif eff.mul then
					mods[key] = mods[key] or { mul = 1 }
					mods[key].mul = mods[key].mul * eff.mul
				end
			end
		else
			local grade = entry.effective
			local scale = T.Scale(slotID)

			if slotID == "alarm" then equip.alarm = grade end

			 
			 
			if slot.soundRole then equip["sound_" .. slot.soundRole] = entry.option end

			for key, gains in pairs(slot.effects) do
				local gain = (gains[grade - 1] or 0) * scale

				if T.EquipKeys[key] then
					equip[key] = (equip[key] or 0) + gain
				elseif gain ~= 0 then
					mods[key] = mods[key] or { mul = 1 }
					mods[key].mul = mods[key].mul * (1 + gain)
				end
			end
		end
	end

	




	local line, muffler = tonumber(equip.sound_line) or 1, tonumber(equip.sound_muffler) or 1

	if line > 1 or muffler > 1 then equip.exhaustSound = ("e%d%d"):format(line, muffler) end

	return mods, sets, equip
end

 
 
 

local function mul(mods, key)
	local m = mods[key]

	return m and m.mul or 1
end


















T.GaugeDefs = {
	{ id = "power",   name = "Puissance" },
	{ id = "pickup",  name = "Reprise" },
	{ id = "vmax",    name = "Vitesse de pointe" },
	{ id = "grip",    name = "Adhérence" },
	{ id = "braking", name = "Freinage" },
	{ id = "handling", name = "Tenue de caisse" },
	{ id = "mass",    name = "Masse", lower = true },
}

function T.Gauges(fitted)
	local mods, _, equip = T.Compose(fitted)

	local mass = mul(mods, "chassisMass")
	local wheel = equip.wheelScale or 1
	local torqueHigh = mul(mods, "maxTorque") * mul(mods, "transmissionEfficiency")
	local torqueLow = mul(mods, "minTorque") * mul(mods, "transmissionEfficiency")
	local diff = mul(mods, "differentialRatio")

	return {
		power = torqueHigh * mul(mods, "maxRPM"),
		pickup = torqueLow * diff / mass,
		 
		 
		vmax = mul(mods, "maxRPM") * wheel / diff,
		grip = (mul(mods, "forwardTractionMax") + mul(mods, "sideTractionMax")) / 2,
		braking = mul(mods, "brakePower") / mass,
		handling = (mul(mods, "springStrength") + mul(mods, "springDamper")
			+ mul(mods, "maxSteerAngle")) / 3,
		mass = mass,
	}
end

 
 
 
 
 
 
 
 
 
 
 
function T.RideSink(length, mods)
	length = tonumber(length) or 10

	local rest = length * (T.Config.RideRestCompression or 0.5) / mul(mods, "springStrength")

	return math.max(length * mul(mods, "suspensionLength") - rest, 0)
end















function T.WheelLift(radius, scale)
	return math.max((tonumber(radius) or 0) * ((tonumber(scale) or 1) - 1), 0)
end

 
function T.WorkTime(slot, option)
	local C = T.Config

	if tostring(option) == "1" then return C.WorkTimeRemoval or 5 end
	if slot and C.WorkTimeBySlot and C.WorkTimeBySlot[slot.id] then return C.WorkTimeBySlot[slot.id] end
	if slot and slot.kind == "choice" then return C.WorkTimeChoice or 8 end

	return (C.WorkTime and C.WorkTime[tonumber(option) or 2]) or 8
end

 
function T.Money(n)
	return MRP.Money(n)
end

 
function T.FormatPrice(amount, currency)
	if currency == "gold" then
		return MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(amount)
			or (tostring(amount / 1000000) .. " G")
	end

	return T.Money(amount)
end

 
function T.Percent(ratio)
	local p = math.Round(((ratio or 1) - 1) * 100)

	if p == 0 then return "d'origine" end

	return (p > 0 and "+" or "−") .. math.abs(p) .. " %"
end

 
 
 

 
function T.With(fitted, slotID, option)
	local out = table.Copy(fitted or {})

	if option == nil or option == 1 then
		out[slotID] = nil
	else
		out[slotID] = option

		 
		for _, mate in ipairs(T.GroupMates(slotID)) do out[mate.id] = nil end
	end

	return out
end

 
 
 
 
function T.GroupMates(slotID)
	local slot = T.SlotByID[slotID]
	local out = {}

	if not slot then return out end

	if slot.group then
		for _, other in ipairs(T.Slots) do
			if other.group == slot.group and other.id ~= slot.id then out[#out + 1] = other end
		end
	end

	local layer = slot.paintLayer and T.PaintLayerByID and T.PaintLayerByID[slot.paintLayer]

	for _, id in ipairs(layer and layer.evicts or {}) do
		local other = T.SlotByID[id]
		if other then out[#out + 1] = other end
	end

	return out
end























T.RimFitCache = T.RimFitCache or {}

 
local RIM_ANGLES = {
	[1] = { [1] = Angle(0, 90, 0), [-1] = Angle(0, -90, 0) },
	[2] = { [1] = Angle(0, 0, 0), [-1] = Angle(0, 180, 0) },
	[3] = { [1] = Angle(90, 90, 0), [-1] = Angle(90, -90, 0) },
}

function T.RimFit(model)
	if not isstring(model) or model == "" then return nil end

	local cached = T.RimFitCache[model]
	if cached ~= nil then return cached or nil end

	local ok, meshes = pcall(util.GetModelMeshes, model, 0, 0)
	if not ok or not istable(meshes) or #meshes == 0 then
		T.RimFitCache[model] = false

		return nil
	end

	local pts = {}

	for _, m in ipairs(meshes) do
		for _, v in ipairs(m.verticies or m.triangles or {}) do
			if v.pos then pts[#pts + 1] = v.pos end
		end
	end

	if #pts < 3 then
		T.RimFitCache[model] = false

		return nil
	end

	local lo = { math.huge, math.huge, math.huge }
	local hi = { -math.huge, -math.huge, -math.huge }

	for _, p in ipairs(pts) do
		for i = 1, 3 do
			lo[i] = math.min(lo[i], p[i])
			hi[i] = math.max(hi[i], p[i])
		end
	end

	local ext = { hi[1] - lo[1], hi[2] - lo[2], hi[3] - lo[3] }
	local c = { (hi[1] + lo[1]) / 2, (hi[2] + lo[2]) / 2, (hi[3] + lo[3]) / 2 }

	local axle = 1
	for i = 2, 3 do if ext[i] < ext[axle] then axle = i end end

	local diameter = math.max(ext[1], ext[2], ext[3])
	local r = diameter * 0.5 * 0.6

	 
	local sum, n = 0, 0

	for _, p in ipairs(pts) do
		local d2 = 0
		for i = 1, 3 do
			if i ~= axle then d2 = d2 + (p[i] - c[i]) ^ 2 end
		end

		if d2 < r * r then
			sum = sum + (p[axle] - c[axle])
			n = n + 1
		end
	end

	local face = (n > 0 and sum < 0) and -1 or 1

	local fit = {
		angle = RIM_ANGLES[axle][face],
		diameter = math.max(diameter, 0.01),
		center = Vector(c[1], c[2], c[3]),
		 
		 
		mins = Vector(lo[1], lo[2], lo[3]),
		maxs = Vector(hi[1], hi[2], hi[3]),
	}

	T.RimFitCache[model] = fit

	return fit
end


