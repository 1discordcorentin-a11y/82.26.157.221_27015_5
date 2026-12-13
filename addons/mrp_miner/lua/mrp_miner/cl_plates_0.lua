-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_plates.lua







local M = MRP_Miner

local function oreName(index)
	local o = M.Ores[index]
	return o and string.lower(o.name) or "?"
end

local function counts(ent, getter)
	local parts, total = {}, 0
	for i, o in ipairs(M.Ores) do
		local n = ent[getter](ent, i)
		if n > 0 then
			parts[#parts + 1] = o.name .. " " .. n
			total = total + n
		end
	end
	return table.concat(parts, ", "), total
end

local function act(id, label, icon, tone, enabled)
	return {
		label = label, icon = icon, tone = tone,
		enabled = enabled,
		onUse = function(ent) M.Send(ent, id) end,
	}
end

local Describe = {}

function Describe.rock(p, e)
	local index = e:GetOre()
	local stone = index == M.STONE
	if not stone and index ~= M.COAL and not M.Ores[index] then return end

	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if e:GetState() == M.R_DEPLETED then
		p.title = stone and "Rocher effondré" or "Gisement épuisé"
		p.subtitle = (stone and "" or (M.OreName(index) .. " - ")) .. "revient dans " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
		return
	end

	p.title = stone and "Rocher" or ("Gisement de " .. string.lower(M.OreName(index)))
	if e:GetRich() then
		p.title = p.title .. " - veine riche"
		p.tone = "success"
	end

	local need = M.RockLevel(index)
	if M.MyLevel() < need then
		p.subtitle = ("Mineur niveau %d requis"):format(need)
		p.tone = "warning"
		return
	end

	p.subtitle = index == M.COAL and ("%d extractions restantes - combustible de la centrale"):format(e:GetReserve())
		or ("%d minerais restants"):format(e:GetReserve())

	if stone then
		p.subtitle = "Frappez-le : il se fend et découvre des filons. Le plus haut niveau présent décide du métal"
	end
	if e:GetProgress() > 0 then
		p.progress = e:GetProgress()
		p.progressLabel = "Extraction"
	end
end

function Describe.crusher(p, e)
	local waiting, inTotal = counts(e, "GetHopper")
	local out, outTotal = counts(e, "GetOutput")

	p.title = "Concasseur"
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	 
	 
	local parts = {}
	if e:GetState() == M.S_WORKING then
		local a, b = e:GetProcStart(), e:GetProcEnd()
		parts[#parts + 1] = "En cours : " .. oreName(e:GetOre())
		p.progress = math.Clamp((CurTime() - a) / math.max(b - a, 0.01), 0, 1)
		p.progressLabel = "Concassage"
		p.tone = "warning"
	end
	if inTotal > 0 then parts[#parts + 1] = "En attente : " .. waiting end
	if outTotal > 0 then
		parts[#parts + 1] = "Prêt : " .. out
		if e:GetState() ~= M.S_WORKING then p.tone = "success" end
	end
	p.subtitle = #parts > 0 and table.concat(parts, " - ") or "Le minerai brut se concasse ici avant la fonderie"
end

function Describe.splitter(p, e)
	p.title = "Répartiteur"
	p.subtitle = "Une sortie par minerai, un geste la change"
	p.tone = "default"

	 
	for i = 1, M.SLOTS do
		local o = M.Slot(i)
		local a = p.actions and p.actions[i]
		if a then
			local out = e:GetRoute(i)
			a.label = o.name .. " : " .. (M.SplitName[out] or "tout droit")
			a.tone = out == 0 and "danger" or nil
		end
	end
end

function Describe.smelter(p, e)
	local hopper, total = counts(e, "GetHopper")
	local state = e:GetState()

	p.title = "Fonderie"
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if state == M.S_WORKING then
		local a, b = e:GetProcStart(), e:GetProcEnd()
		p.subtitle = "Fonte : " .. oreName(e:GetOre())
		p.progress = math.Clamp((CurTime() - a) / math.max(b - a, 0.01), 0, 1)
		p.progressLabel = MRP.Clock(math.max(0, b - CurTime()))
		p.tone = "warning"
	elseif state == M.S_READY then
		p.subtitle = "Creuset de " .. oreName(e:GetOre()) .. " prêt"
		p.tone = "success"
	else
		p.subtitle = ("%d concassés du même métal font un creuset"):format(M.Int("smelt_batch"))
	end

	if total > 0 then p.subtitle = p.subtitle .. ", en attente : " .. hopper end
end

function Describe.press(p, e)
	p.title = "Presse à lingots"
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if not e.MouldPhase then return end

	local parts, busy = {}, false
	for i = 1, M.MOULDS do
		local phase, heat = e:MouldPhase(i)
		if phase ~= "empty" then
			busy = true
			local name = M.OreName(e:GetMould(i))
			local _, _, frac = e:MouldPhase(i)
			if phase == "pour" then
				parts[#parts + 1] = name .. " : coulée"
				p.progress, p.progressLabel = math.max(p.progress or 0, frac or 0), "Coulée"
				p.tone = "warning"
			elseif phase == "press" then
				parts[#parts + 1] = name .. " : frappe"
				p.progress, p.progressLabel = math.max(p.progress or 0, frac or 0), "Frappe"
				p.tone = "warning"
			elseif phase == "cool" then
				parts[#parts + 1] = ("%s : durcit, %s"):format(name, MRP.Clock(heat * (e.MouldTimes and select(2, e:MouldTimes(i)) or M.Num("ingot_cool"))))
				p.progress, p.progressLabel = math.max(p.progress or 0, frac or 0), "Durcissement"
				if p.tone == "default" then p.tone = "warning" end
			else
				parts[#parts + 1] = name .. " : à démouler"
				if p.tone == "default" then p.tone = "success" end
			end
		end
	end

	p.subtitle = busy and table.concat(parts, " - ") or "Trois moules vides : amenez un creuset contre la presse"
end

function Describe.hub(p, e)
	local parts, total = {}, 0
	for i = 1, M.SLOTS do
		local o = M.Slot(i)
		local n = e:GetStock(i)
		if n > 0 then parts[#parts + 1] = o.name .. " " .. n; total = total + n end
	end
	p.title = "Centrale de tri"
	p.subtitle = total > 0 and ("En stock : " .. table.concat(parts, ", ")) or "Videz-y votre minerai brut : il part vers les concasseurs"
	p.tone = total > 0 and "warning" or "default"
end

function Describe.filon(p, e)
	local ore = e:GetOre()
	p.title = "Filon de " .. string.lower(M.OreName(ore))
	p.tone = "brand"
	p.progress, p.progressLabel = nil, nil
	local need = M.OreNum("level", ore)
	if M.MyLevel() < need then
		p.subtitle = ("Mineur niveau %d requis"):format(need)
		p.tone = "warning"
	else
		p.subtitle = ("%d minerais - %d coups"):format(M.Int("filon_yield"), math.max(0, e:GetHitsMax() - e:GetHits()))
		if e:GetHits() > 0 then
			p.progress = e:GetHits() / math.max(e:GetHitsMax(), 1)
			p.progressLabel = "Extraction"
		end
	end
end

function Describe.ingot(p, e)
	p.title = "Lingot de " .. string.lower(M.OreName(e:GetOre()))
	p.subtitle = MRP.Money(math.floor(M.IngotPrice(e:GetOre()))) .. " chez le négociant, se range dans l'inventaire"
	p.tone = "default"
end

function Describe.crucible(p, e)
	local left = math.max(0, e:GetCoolEnd() - CurTime())
	p.title = "Creuset de " .. oreName(e:GetOre())
	p.subtitle = "Fige dans " .. MRP.Clock(left) .. ", à verser dans une presse"
	p.tone = left < 30 and "danger" or "warning"
end

function Describe.buyer(p, e)
	local left = math.max(0, GetGlobal2Float("mrpMinerMarketEnd", 0) - CurTime())
	local value = M.BagValue()

	p.title = "Négociant en métaux"
	p.subtitle = ("%s : parler - %s - cours %s"):format(MRP.Keys.Bind("+use"),
		value > 0 and ("votre sac vaut " .. MRP.Money(value)) or "vente et contrats", MRP.Clock(left))
	p.tone = "default"
end

function Describe.crate(p, e)
	local parts = {}
	for i, o in ipairs(M.Ores) do
		local n = e:GetCount(i)
		if n > 0 then parts[#parts + 1] = o.name .. " " .. n end
	end
	p.title = ("Caisse de lingots - %d / %d"):format(e:Total(), e.CrateCap and e:CrateCap() or M.Int("crate_size"))
	p.subtitle = (#parts > 0 and table.concat(parts, ", ") or "Vide") .. " - " .. MRP.Keys.Bind("+use") .. " : ouvrir"
	p.tone = "default"
end

function Describe.sack(p, e)
	local name = e:GetOwnerName()
	p.title = name ~= "" and ("Sac de " .. name) or "Sac de minerai"
	p.subtitle = ("%d pièces"):format(e:GetCount())
	p.tone = "default"
end

local OPTS = {
	rock     = { icon = "tool",  maxDist = 240 },
	crusher  = { icon = "tool",  maxDist = 260, speed = 9, side = true },
	splitter = { icon = "filter", maxDist = 240, speed = 9, side = true },
	smelter  = { icon = "gauge", maxDist = 260, speed = 9, side = true },
	press    = { icon = "layers", maxDist = 260, speed = 9, side = true },
	crucible = { icon = "warning", maxDist = 180, speed = 9 },
	ingot    = { icon = "gold",  maxDist = 150 },
	hub      = { icon = "filter", maxDist = 320, speed = 9, side = true },
	filon    = { icon = "sparkle", maxDist = 200 },
	buyer    = { icon = "money", maxDist = 400, speed = 9 },
	sack     = { icon = "bag",   maxDist = 200, speed = 9 },
	crate    = { icon = "box",   maxDist = 200, speed = 9 },
}

local function actionsFor(kind)
	if kind == "hub" then
		return {
			act("load", "Vider mon minerai brut et mon charbon", "plus", "success", function() return M.BagTotal("raw") > 0 or (M.Bag.coal or 0) > 0 end),
			{ label = "Tableau de tri", icon = "layers", onUse = function(e) M.OpenHub(e) end },
		}
	elseif kind == "splitter" then
		local out = {}
		for i = 1, M.SLOTS do out[i] = act("r" .. i, M.Slot(i).name, "arrow") end
		return out
	elseif kind == "crusher" then
		return {
			act("collect", "Ramasser le concassé", "check", "success", function(e)
				for i = 1, M.ORES do if e:GetOutput(i) > 0 then return true end end
				return false
			end),
			act("load", "Charger tout mon minerai brut", "plus", nil, function() return M.BagTotal("raw") > 0 end),
			act("unload", "Reprendre le minerai en attente", "minus", nil, function(e)
				for i = 1, M.ORES do if e:GetHopper(i) > 0 then return true end end
				return false
			end),
			{ label = "Choisir quoi charger", icon = "bag", enabled = function() return M.BagTotal("raw") > 0 end,
			  onUse = function(e) M.OpenBag(e) end },
		}
	elseif kind == "smelter" then
		return {
			act("take", "Sortir le creuset", "check", "success", function(e) return e:GetState() == M.S_READY end),
			act("load", "Charger mon concassé", "plus", nil, function()
				return M.BagTotal("crushed") > 0 or (MRP.Settings.Get(M.SettingsID, "smelt_raw") == true and M.BagTotal("raw") > 0)
			end),
			act("unload", "Reprendre le minerai en attente", "minus", nil, function(e)
				for i = 1, M.ORES do if e:GetHopper(i) > 0 then return true end end
				return false
			end),
		}
	elseif kind == "press" then
		return {
			act("collect", "Démouler les lingots froids", "check", "success", function(e)
				if not e.MouldPhase then return false end
				for i = 1, M.MOULDS do if e:MouldPhase(i) == "done" then return true end end
				return false
			end),
			act("pour", "Verser le creuset le plus proche", "plus"),
		}
	elseif kind == "packer" then
		return {
			act("eject", "Sortir la caisse", "box", "success", function(e)
				if not (e.Total and e:Total() > 0) then return false end
				 
				 
				local owner = e:GetNW2Entity("mrpMinerOwner")
				if not IsValid(owner) or owner == LocalPlayer() then return true end
				return string.find("," .. owner:GetNW2String("mrpMinerAllow", "") .. ",", "," .. LocalPlayer():SteamID64() .. ",", 1, true) ~= nil
			end),
		}
	elseif kind == "plant" then
		return {
			act("start", "Démarrer la centrale", "check", "success", function(e) return not e:GetOn() and e:GetFuel() > 0 end),
			act("stop", "Arrêter la centrale", "close", nil, function(e) return e:GetOn() end),
			act("load", "Verser tout mon charbon", "plus", nil, function(e) return (M.Bag.coal or 0) > 0 and e:GetFuel() < M.Int("power_fuel") end),
			act("load10", "Verser 10 morceaux", "plus", nil, function(e) return (M.Bag.coal or 0) > 0 and e:GetFuel() < M.Int("power_fuel") end),
			{
				icon = "star",
				labelOf = function(e)
					local tier = M.PlantTier(e)
					if tier >= M.PLANT_TIERS then return ("Palier %d : au maximum"):format(tier) end
					return ("Améliorer : %d kW (%s)"):format(math.floor(M.TierOutput(tier + 1) + 0.5), DarkRP.formatMoney(M.TierPrice(tier + 1)))
				end,
				enabled = function(e) return M.PlantTier(e) < M.PLANT_TIERS end,
				onUse = function(e) M.Send(e, "upgrade") end,
			},
		}
	elseif kind == "buyer" then
		 
		 
		return nil
	elseif kind == "sack" then
		return { act("loot", "Ramasser", "bag", "success") }
	end
end

 
 
M.MachineActions = actionsFor

 
local SCREEN_KINDS = { crusher = true, smelter = true, press = true, hub = true, splitter = true, packer = true, plant = true }

function M.AttachPlate(ent, kind)
	local o = OPTS[kind]
	if not o or not MRP or not MRP.World then return end
	if SCREEN_KINDS[kind] then return end

	MRP.World.Attach(ent, {
		icon = o.icon,
		maxDist = o.maxDist,
		speed = o.speed,
		actions = actionsFor(kind),
		update = function(plate, e) Describe[kind](plate, e) end,
		 
		side = o.side,
	})
end

