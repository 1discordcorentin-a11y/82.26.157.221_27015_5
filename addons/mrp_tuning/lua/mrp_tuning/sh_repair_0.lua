-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_repair.lua













































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.RepairKinds = {
	{
		id = "body", name = "Carrosserie", icon = "tuning_armor",
		help = "Les chocs redressés à la clé, là où la voiture a pris les coups.",
	},
	{
		id = "engine", name = "Moteur", icon = "gauge",
		help = "Le moteur remis en état : il redémarre franchement et ne broute plus.",
	},
	{
		id = "tyres", name = "Pneus crevés", icon = "tuning_tyres",
		help = "Chaque pneu crevé remplacé sur sa jante.",
	},
}

T.RepairByID = {}
for _, k in ipairs(T.RepairKinds) do T.RepairByID[k.id] = k end

 
 
T.RepairThreshold = 0.005

 
T.RepairWork = { body = 1.5, engine = 2, tyres = 5, min = 4 }

 
T.WreckChassis = 0.1

local function tranches(missing)
	if missing <= T.RepairThreshold then return 0 end

	return math.ceil(missing * 10 - 1e-6)
end

 
T.NPCRepairEdge = 1.05

 
 
 
 
 
 
 
 
function T.MechanicRefCost(id, parts, units)
	local ref = T.TariffRef and T.TariffRef(id) or 0

	return parts + ref * math.max(1, math.floor(tonumber(units) or 1))
end

 
 
 
 
 
 
 
 
 
 
 
 
function T.RepairQuote(cond, kinds, factor, class)
	cond = cond or {}
	factor = tonumber(factor) or 1

	local out = { lines = {}, price = 0, work = 0 }

	local function add(id, detail, price, work, units)
		if kinds and not kinds[id] then return end

		local def = T.RepairByID[id]
		local parts = price

		price = math.floor(parts * factor + 0.5)

		if factor > 1 then
			price = math.max(price, math.ceil(T.MechanicRefCost(id, parts, units) * T.NPCRepairEdge))
		end

		out.lines[#out.lines + 1] = { id = id, name = def.name, icon = def.icon, detail = detail, price = price, work = work }
		out.price = out.price + price
		out.work = out.work + work
	end

	local body = tranches(1 - math.Clamp(tonumber(cond.chassis) or 1, 0, 1))

	if body > 0 then
		add("body", ("%d %% à reprendre"):format(math.floor((1 - cond.chassis) * 100 + 0.5)),
			body * T.RepairPrice("body", class), math.max(T.RepairWork.min, body * T.RepairWork.body))
	end

	local engine = tranches(1 - math.Clamp(tonumber(cond.engine) or 1, 0, 1))

	if engine > 0 then
		add("engine", cond.engine <= 0 and "Ne démarre plus"
			or ("%d %% à reprendre"):format(math.floor((1 - cond.engine) * 100 + 0.5)),
			engine * T.RepairPrice("engine", class), math.max(T.RepairWork.min, engine * T.RepairWork.engine))
	end

	local tyres = istable(cond.tyres) and #cond.tyres or 0

	if tyres > 0 then
		add("tyres", ("%d pneu%s"):format(tyres, tyres > 1 and "s" or ""),
			tyres * T.RepairPrice("tyres"), tyres * T.RepairWork.tyres, tyres)
	end

	return out
end

 
function T.NeedsRepair(cond)
	return #T.RepairQuote(cond).lines > 0
end

 
function T.DescribeCondition(cond)
	if not cond then return "État inconnu" end
	if cond.wreck then return "Épave : elle ressortira moteur mort" end

	local parts = {
		("Carrosserie %d %%"):format(math.floor((cond.chassis or 1) * 100 + 0.5)),
		("moteur %d %%"):format(math.floor((cond.engine or 1) * 100 + 0.5)),
	}

	local n = istable(cond.tyres) and #cond.tyres or 0
	if n > 0 then parts[#parts + 1] = ("%d pneu%s crevé%s"):format(n, n > 1 and "s" or "", n > 1 and "s" or "") end

	return table.concat(parts, ", ")
end

 
 
 
function T.ReadCondition(car)
	if not IsValid(car) or not car.GetChassisHealth then return nil end

	local max = tonumber(car.MaxChassisHealth) or 1000
	local tyres = {}

	 
	local wheels = {}

	for _, w in ipairs(car.wheels or {}) do
		if IsValid(w) then wheels[#wheels + 1] = w end
	end

	if #wheels == 0 then
		for _, w in ipairs(car:GetChildren()) do
			if w:GetClass() == "glide_wheel" then wheels[#wheels + 1] = w end
		end
	end

	table.sort(wheels, function(a, b)
		local pa, pb = car:WorldToLocal(a:GetPos()), car:WorldToLocal(b:GetPos())

		if math.abs(pa.x - pb.x) > 10 then return pa.x > pb.x end

		return pa.y > pb.y
	end)

	for i, w in ipairs(wheels) do
		if w.IsBlown and w:IsBlown() then tyres[#tyres + 1] = i end
	end

	return {
		chassis = math.Clamp(car:GetChassisHealth() / max, 0, 1),
		engine = math.Clamp(car:GetEngineHealth(), 0, 1),
		tyres = tyres,
	}
end

