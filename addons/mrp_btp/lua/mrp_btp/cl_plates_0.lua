-- oink.industries
-- lua source: addons/mrp_btp/lua/mrp_btp/cl_plates.lua







local B = MRP_BTP

local Describe = {}

function Describe.dalle(p, e)
	local s = e:GetState()
	p.title = B.PostName(e)
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if s == B.S_ORDERED then
		local kind = B.Kinds.dalle
		p.subtitle = kind.order .. " - " .. MRP.Money(e:GetPrime())
		p.tone = "warning"

		local prog = e:GetProgress()
		if prog > 0 then
			p.progress = prog
			p.progressLabel = ("%d %%"):format(math.floor(prog * 100 + 0.5))
		elseif B.IsWorker(LocalPlayer()) then
			p.subtitle = p.subtitle .. " - " .. kind.verb
		end
	elseif s == B.S_DONE then
		p.subtitle = "On recoule - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pas de commande"
	end
end

function Describe.tas(p, e)
	local s = e:GetState()
	p.title = B.PostName(e)
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if s == B.S_ORDERED then
		local total = e:GetTotal()
		p.subtitle = ("%s - %s - chargés %d/%d"):format(B.Kinds.tas.order, MRP.Money(e:GetPrime()), total - e:GetRemaining(), total)
		p.tone = "warning"
		p.progress = e:GetProgress()
		p.progressLabel = ("livrés %d/%d"):format(e:GetDelivered(), total)
	elseif s == B.S_DONE then
		p.subtitle = "Un camion en rapporte - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pas de commande"
	end
end

function Describe.mur(p, e)
	local s = e:GetState()
	p.title = B.PostName(e)
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if s == B.S_ORDERED then
		local slots, laid, aligned = e:GetSlots(), 0, 0
		for i = 0, B.WALL_SLOTS - 1 do
			local st = B.TileState(slots, i)
			if st ~= B.S_EMPTY then laid = laid + 1 end
			if st == B.S_ALIGNED then aligned = aligned + 1 end
		end
		p.subtitle = ("%s - %s - posés %d/%d - d'aplomb %d"):format(B.Kinds.mur.order, MRP.Money(e:GetPrime()), laid, B.WALL_SLOTS, aligned)
		p.tone = "warning"
		if laid > 0 then
			p.progress = e:GetProgress()
			p.progressLabel = ("%d %%"):format(math.floor(e:GetProgress() * 100 + 0.5))
		end
	elseif s == B.S_DONE then
		p.subtitle = "Démoli pour être refait - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pas de commande"
	end
end

function Describe.ferraille(p, e)
	local s = e:GetState()
	p.title = B.PostName(e)
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if s == B.S_ORDERED then
		local n = math.floor(e:GetProgress() * B.REBARS + 0.5)
		p.subtitle = ("%s - %s - %d/%d"):format(B.Kinds.ferraille.order, MRP.Money(e:GetPrime()), n, B.REBARS)
		p.tone = "warning"
		if n > 0 then
			p.progress = e:GetProgress()
			p.progressLabel = ("%d/%d"):format(n, B.REBARS)
		elseif B.IsWorker(LocalPlayer()) then
			p.subtitle = p.subtitle .. " - " .. B.Kinds.ferraille.verb
		end
	elseif s == B.S_DONE then
		p.subtitle = "Fers neufs en route - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pas de commande"
	end
end

function Describe.tranchee(p, e)
	local s = e:GetState()
	p.title = B.PostName(e)
	p.progress, p.progressLabel = nil, nil
	p.tone = "default"

	if s == B.S_ORDERED then
		p.subtitle = ("%s - %s"):format(B.Kinds.tranchee.order, MRP.Money(e:GetPrime()))
		p.tone = "warning"
		if e:GetProgress() > 0 then
			p.progress = e:GetProgress()
			p.progressLabel = ("%d %%"):format(math.floor(e:GetProgress() * 100 + 0.5))
		elseif B.IsWorker(LocalPlayer()) then
			p.subtitle = p.subtitle .. " - " .. B.Kinds.tranchee.verb
		end
	elseif s == B.S_DONE then
		p.subtitle = "On remblaie - " .. MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pas de commande"
	end
end

function Describe.palette(p, e)
	p.title = "Palette de parpaings"
	local n = e:GetCount()
	p.subtitle = n > 0 and (("%d parpaing%s pour les murs : chariot élévateur pour l'amener, touche d'usage pour en prendre un"):format(n, n > 1 and "s" or "")) or "Vide"
	p.tone = "default"
end

function Describe.stock(p, e)
	p.title = "Stock de matériaux"
	p.subtitle = "Les palettes de parpaings arrivent ici"
	p.tone = "default"
end

function Describe.decharge(p, e)
	p.title = "Décharge du chantier"
	p.subtitle = "Basculez la benne ici (flèche haut)"
	p.tone = "default"
end

local OPTS = {
	dalle    = { icon = "tool", maxDist = 420 },
	tas      = { icon = "box", maxDist = 600 },
	decharge = { icon = "flag", maxDist = 180, dotDist = 240 },    
	mur      = { icon = "layers", maxDist = 600 },
	palette  = { icon = "box", maxDist = 300 },
	stock    = { icon = "box", maxDist = 800 },
	ferraille = { icon = "tool", maxDist = 420 },
	tranchee = { icon = "tool", maxDist = 420 },
}






local RELEVANT = {
	dalle    = function(e) return e:GetState() == B.S_ORDERED end,
	tas      = function(e) return e:GetState() == B.S_ORDERED end,
	mur      = function(e) return e:GetState() == B.S_ORDERED end,
	ferraille = function(e) return e:GetState() == B.S_ORDERED end,
	tranchee = function(e) return e:GetState() == B.S_ORDERED end,
	palette  = function(e) return e:GetCount() > 0 end,
	decharge = function() return B.DechargeActive ~= nil and B.DechargeActive() end,
	stock    = function() return false end,
}

function B.AttachPlate(ent, kind)
	local o = OPTS[kind]
	if not o then return end

	MRP.World.Attach(ent, {
		icon = o.icon,
		maxDist = o.maxDist,
		dotDist = o.dotDist,
		relevant = function(e)
			local fn = RELEVANT[kind]
			return B.IsWorker(LocalPlayer()) and fn ~= nil and fn(e) == true
		end,
		update = function(plate, e) Describe[kind](plate, e) end,
	})
end

