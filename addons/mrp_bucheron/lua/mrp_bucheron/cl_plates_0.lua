-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/cl_plates.lua









local B = MRP_Bucheron

local function pct(q) return ("%d %%"):format(math.floor((q or 0) + 0.5)) end

local function buildActions(kind)
	local out = {}
	for _, def in ipairs(B.Actions[kind] or {}) do
		out[#out + 1] = {
			label = def.label, icon = def.icon, tone = def.tone,
			enabled = function(ent) return (def.ready(ent, LocalPlayer())) == true end,
			why = function(ent) return select(2, def.ready(ent, LocalPlayer())) end,
			onUse = function(ent) B.Send(ent, def.id) end,
		}
	end
	 
	 
	return #out > 0 and out or nil
end

local Describe = {}

function Describe.tree(p, e)
	local t = B.TreeType(e)
	local s = e:GetState()
	local now = CurTime()

	p.title = B.TreeName and B.TreeName(e) or t.name
	 
	p.tone = (B.Rares and B.Rares[e:GetNW2String(B.NW_RARE or "", "")]) and "brand" or "default"
	p.progress, p.progressLabel = nil, nil
	 
	p.offset = 88 - e:OBBMaxs().z

	if s == B.T_STANDING then
		local prog = e:GetProgress()
		if prog > 0 then
			p.subtitle = "Entaille - qualité " .. pct(e:GetQuality())
			p.progress = prog
			p.progressLabel = pct(prog * 100)
			if prog > 0.72 then p.tone = "warning" end
		elseif B.IsLumberjack(LocalPlayer()) then
			p.subtitle = "Outil en main, attaquez le tronc là où ondule la zone"
		else
			p.subtitle = ("%d grumes"):format(t.logs)
		end
	elseif s == B.T_FALLING then
		p.subtitle, p.tone = "Ça tombe !", "danger"
	elseif s == B.T_STUMP then
		p.title = "Souche"
		p.subtitle = "Repousse dans " .. MRP.Clock(math.max(0, e:GetStateEnd() - now))
	elseif s == B.T_GROWING then
		p.title = "Jeune pousse"
		local a, b = e:GetStateStart(), e:GetStateEnd()
		p.subtitle = "Repousse"
		p.progress = math.Clamp((now - a) / math.max(b - a, 0.01), 0, 1)
	end
end

function Describe.log(p, e)
	p.title = "Grume de " .. string.lower(B.TreeType(e).name)
	p.subtitle = "Qualité " .. pct(e:GetQuality()) .. ", à amener contre une scie"
	p.tone = "default"
end

function Describe.trunk(p, e)
	local owner = B.OwnerOf(e)
	p.title = "Fût de " .. string.lower(B.TreeType(e).name)
	if IsValid(owner) and owner ~= LocalPlayer() then p.title = p.title .. " - " .. owner:Nick() end
	p.tone = "default"
	p.progress, p.progressLabel = nil, nil

	local price = MRP.Money(math.floor(B.TrunkPrice(e:GetLogs(), e:GetQuality())))
	if IsValid(e:GetStrapped()) then
		p.subtitle = ("Sanglé : %d grumes, %s chez le négociant"):format(e:GetLogs(), price)
		p.tone = "success"
	else
		p.subtitle = ("%d grumes, qualité %s : %s entier, ou tronçonneuse pour débiter"):format(e:GetLogs(), pct(e:GetQuality()), price)
	end

	if e:GetBuck() > 0 then
		p.progress = e:GetBuck()
		p.progressLabel = "Débitage"
	end
end

function Describe.mill(p, e)
	local mode = B.Products[e:GetMode()]
	p.title = "Scie de tête - " .. (mode and string.lower(mode.name) or "")
	p.progress, p.progressLabel, p.tone = nil, nil, "default"

	local parts = { "Essence " .. pct(e:GetFuel()), ("Trémie %d/%d"):format(e:GetQueue(), B.Int("hopper")) }
	if e:GetBuffer() > 0 then
		local bp = B.Products[e:GetBufferProduct()]
		parts[#parts + 1] = ("Sortie : %d %s"):format(e:GetBuffer(), bp and string.lower(bp.name) or "")
	end
	p.subtitle = table.concat(parts, " - ")

	if not e:GetOn() then
		p.subtitle = "À l'arrêt - " .. p.subtitle
	elseif e:GetBusy() then
		local a, b = e:GetProcStart(), e:GetProcEnd()
		p.progress = math.Clamp((CurTime() - a) / math.max(b - a, 0.01), 0, 1)
		p.progressLabel = "Qualité " .. pct(e:GetCurQuality())
		p.tone = "success"
	elseif e:GetFuel() < B.Num("fuel_per_log") then
		p.tone = "warning"
		p.subtitle = "Plus d'essence - " .. p.subtitle
	elseif e:GetBuffer() > 0 and not IsValid(e:GetOutput()) then
		p.tone = "warning"
	end

	 
	local mine = B.OwnerOf(e) == LocalPlayer()
	if mine ~= p.mrpMine then
		p.mrpMine = mine
		p.actions = mine and buildActions("mill") or nil
	end
end

function Describe.pallet(p, e)
	local prod = B.Products[e:GetProduct()]
	local n = e:GetUnits()
	local owner = B.OwnerOf(e)

	p.title = IsValid(owner) and owner ~= LocalPlayer() and ("Palette de " .. owner:Nick()) or "Palette"
	p.tone = "default"
	p.progress, p.progressLabel = nil, nil

	if n <= 0 or not prod then
		p.subtitle = "Vide : posez-la au bout d'une scie"
	else
		local cap = B.Capacity(e:GetProduct())
		p.subtitle = ("%d %s, qualité %s"):format(n, n > 1 and prod.units or prod.unit, pct(e:GetQuality()))
		p.progress = math.Clamp(n / math.max(cap, 1), 0, 1)
		p.progressLabel = ("%d/%d"):format(n, cap)
		if n >= cap then p.tone = "success" end
	end

	if IsValid(e:GetStrapped()) then
		p.subtitle = (e:GetNoDraw() and "Dans le fourgon - " or "Sanglée - ") .. p.subtitle
	end
end

function Describe.jerrican(p, e)
	p.title = "Jerrican d'essence"
	p.subtitle = "Contre la scie pour la remplir"
	p.progress = math.Clamp(e:GetFuel() / 100, 0, 1)
	p.progressLabel = pct(e:GetFuel())
	p.tone = "default"
end

function Describe.buyer(p, e)
	p.title = "Négociant en bois"
	local parts = {}
	for product, def in SortedPairs(B.Products) do
		parts[#parts + 1] = ("%s %s"):format(def.name, MRP.Money(math.floor(B.UnitPrice(product, 100))))
	end
	parts[#parts + 1] = ("Fût %s la grume"):format(MRP.Money(math.floor(B.TrunkPrice(1, 100))))
	local left = math.max(0, GetGlobal2Float("mrpBucheronMarketEnd", 0) - CurTime())
	p.subtitle = table.concat(parts, ", ") .. " - cours " .. MRP.Clock(left)
	p.tone = "default"
end

local OPTS = {
	tree     = { icon = "tool",  maxDist = 260 },
	log      = { icon = "box",   maxDist = 150 },
	trunk    = { icon = "box",   maxDist = 240, speed = 9, actions = true },
	mill     = { icon = "tool",  maxDist = 220, speed = 9, select = true },
	pallet   = { icon = "layers", maxDist = 220, speed = 9, actions = true },
	jerrican = { icon = "gauge", maxDist = 150, speed = 9, actions = true },
	 
	buyer    = { icon = "money", maxDist = 400, speed = 9, actions = true, select = true },
}

function B.AttachPlate(ent, kind)
	local o = OPTS[kind]
	if not o then return end

	MRP.World.Attach(ent, {
		 
		 
		offset = kind == "tree" and (88 - ent:OBBMaxs().z) or nil,
		icon = o.icon,
		maxDist = o.maxDist,
		speed = o.speed,
		actions = o.actions and buildActions(kind) or nil,
		select = o.select,
		update = function(plate, e)
			Describe[kind](plate, e)

			 
			local f, label = B.MyTaskOn(e)
			if f then
				plate.progress = f
				plate.progressLabel = label
				plate.tone = "info"
			end
		end,
	})
end

