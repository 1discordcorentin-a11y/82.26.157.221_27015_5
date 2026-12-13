-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_convoy.lua
















MRP_Bank.Needy = MRP_Bank.Needy or {}    

local WAYPOINT_ID = "mrp_bank.convoy"

local function me() return LocalPlayer() end

net.Receive(MRP_Bank.NET.Convoy, function()
	local n = net.ReadUInt(6)
	local list = {}

	for i = 1, n do
		list[i] = { idx = net.ReadUInt(13), pos = net.ReadVector() }
	end

	MRP_Bank.Needy = list
end)

 
 
 

local function atmPlate()
	return {
		icon = "money", title = "Cassette attendue", tone = "warning",
		subtitle = "Posez la cassette contre la façade",
		center = true, maxDist = 320, relevant = true,
	}
end

local function vanCount(van) return van:GetNW2Int("MRPBankCassettes", 0) end
local function vanBags(van) return math.min(van:GetNW2Int("MRPBankBags", 0), vanCount(van)) end

 
local function loadText(van)
	local bags = vanBags(van)
	local cas = vanCount(van) - bags
	local parts = {}

	if cas > 0 then parts[#parts + 1] = ("%d cassette%s"):format(cas, cas > 1 and "s" or "") end
	if bags > 0 then parts[#parts + 1] = ("%d sac%s"):format(bags, bags > 1 and "s" or "") end

	return #parts > 0 and table.concat(parts, ", ") or "Vide"
end

local function vanPlate()
	return {
		icon = "bank", title = "Fourgon blindé", center = true, offset = 50,
		maxDist = 280, speed = 9, select = true,
		update = function(plate, van)
			local ends = van:GetNW2Float("MRPBankVanCrackEnds", 0)

			plate.subtitle = ("%s (%d / %d)"):format(loadText(van), vanCount(van), MRP_Bank.VanCapacity())

			if ends > CurTime() then
				local start = van:GetNW2Float("MRPBankVanCrackStart", 0)

				plate.tone = "danger"
				plate.subtitle = "Portes forcées !"
				plate.progress = math.Clamp((CurTime() - start) / math.max(0.1, ends - start), 0, 1)
				plate.progressLabel = MRP.Clock(ends - CurTime())
			else
				plate.tone = "default"
				plate.progress = nil
				plate.progressLabel = nil
			end
		end,
		actions = {
			{
				label = "Ranger la charge", icon = "arrowdown",
				enabled = function(van) return vanCount(van) < MRP_Bank.VanCapacity() end,
				why = function() return "Le fourgon est plein." end,
				onUse = function(van) MRP_Bank.Send({ a = "van_load", ent = van:EntIndex() }) end,
			},
			{
				label = "Sortir du fourgon", icon = "arrowup",
				enabled = function(van) return vanCount(van) > 0 end,
				why = function() return "Le fourgon est vide." end,
				onUse = function(van) MRP_Bank.Send({ a = "van_take", ent = van:EntIndex() }) end,
			},
		},
	}
end

 
local plated = {}    

local function setPlate(ent, key, make)
	if plated[ent] == key then return end
	plated[ent] = key
	MRP.World.Attach(ent, make())
end

local function dropPlate(ent)
	if plated[ent] == nil then return end
	plated[ent] = nil
	if IsValid(ent) then MRP.World.Detach(ent) end
end

 
 
 
 
 
local function updateWaypoint(ply, convoy)
	local P = MRP_Phone
	if not (P and P.SetWaypoint) then return end

	local wp = P.Waypoint
	local ours = wp and wp.id == WAYPOINT_ID

	if wp and not ours then return end

	local pos, name

	if convoy and MRP_Bank.ConvoyTarget then pos, name = MRP_Bank.ConvoyTarget(ply) end

	if not pos then
		if ours then P.SetWaypoint(nil) end
		return
	end

	 
	 
	if ply:GetPos():DistToSqr(pos) < 400 * 400 then return end

	if not ours or wp.pos:DistToSqr(pos) > 1 or wp.label ~= name then
		P.SetWaypoint(pos, name, WAYPOINT_ID, { job = true })
	end
end

timer.Create("MRP_Bank.ConvoyPlates", 0.25, 0, function()
	local ply = me()
	if not IsValid(ply) or not MRP.World then return end

	local convoy = MRP_Bank.IsConvoy(ply)
	local seen = {}

	if convoy then
		for _, n in ipairs(MRP_Bank.Needy) do
			local atm = Entity(n.idx)

			if IsValid(atm) and atm:GetClass() == MRP_Bank.Class.ATM then
				seen[atm] = true
				setPlate(atm, "atm", atmPlate)
			end
		end

		if not ply:InVehicle() then
			for _, ent in ipairs(ents.FindInSphere(ply:GetPos(), 600)) do
				if ent.IsGlideVehicle and MRP_Bank.IsVan(ent) then
					seen[ent] = true
					setPlate(ent, "van", vanPlate)
				end
			end
		end
	end

	for ent in pairs(plated) do
		if not seen[ent] then dropPlate(ent) end
	end

	updateWaypoint(ply, convoy)
end)






local missionsRaw, missionsList = nil, {}

local function vec(t) return istable(t) and Vector(t[1] or 0, t[2] or 0, t[3] or 0) or nil end

function MRP_Bank.MissionsCL()
	local raw = GetGlobal2String("MRPBankMissions", "")

	if raw ~= missionsRaw then
		missionsRaw = raw

		local list = util.JSONToTable(raw ~= "" and raw or "[]") or {}

		for _, m in ipairs(list) do m.toPos, m.fromPos = vec(m.to), vec(m.from) end

		missionsList = list
	end

	return missionsList
end

 
local function carriedBag(ply)
	local best, bestD = nil, 110 * 110

	for _, e in ipairs(ents.FindInSphere(ply:GetShootPos(), 110)) do
		if e:GetClass() == MRP_Bank.Class.FundBag then
			local d = e:GetPos():DistToSqr(ply:GetShootPos())
			if d < bestD then best, bestD = e, d end
		end
	end

	return best
end

 
local function bagTarget(ply)
	local list = MRP_Bank.MissionsCL()
	local bag = carriedBag(ply)
	local to = IsValid(bag) and bag:GetNW2String("MRPBankBagTo", "") or ""

	for _, m in ipairs(list) do
		if m.toPos and (to == "" or m.toLabel == to) then return m.toPos, m.toLabel end
	end

	 
	local pos = GetGlobal2Vector("MRPBankVaultPos", vector_origin)
	if GetGlobal2Int("MRPBankVaultNeed", 0) > 0 and pos ~= vector_origin then return pos, "Coffre de la banque" end

	return nil
end

 
 
 
 
 
 
 
function MRP_Bank.ConvoyTarget(ply)
	if ply:GetNW2Bool("MRPBankHeavy", false) then
		local pos, name = bagTarget(ply)
		if pos then return pos, name end
	end

	local best, bestName, bestD
	local from = ply:GetPos()

	local function consider(pos, name)
		if not pos then return end
		local d = from:DistToSqr(pos)
		if not bestD or d < bestD then best, bestName, bestD = pos, name, d end
	end

	for _, n in ipairs(MRP_Bank.Needy) do consider(n.pos, "Distributeur à recharger") end

	for _, m in ipairs(MRP_Bank.MissionsCL()) do
		if m.kind == "collecte" and (m.done or 0) + (m.out or 0) < (m.need or 0) then
			consider(m.fromPos, m.fromLabel .. " : recettes")
		else
			consider(m.toPos, m.toLabel)
		end
	end

	return best, bestName
end

 
 
timer.Remove("MRP_Bank.VaultWaypoint")
do
	local P = MRP_Phone
	if P and P.Waypoint and P.Waypoint.id == "mrp_bank.vault" and P.SetWaypoint then P.SetWaypoint(nil) end
end

 
hook.Add("MRP_GPS.MapMarkers", "MRP_Bank.Convoy", function(add)
	if not MRP_Bank.IsConvoy(me()) then return end

	for _, n in ipairs(MRP_Bank.Needy) do
		add({ pos = n.pos, icon = "money", col = MRP.Color.Warning, label = "Distributeur à recharger", showLabel = true })
	end

	local list = MRP_Bank.MissionsCL()
	local seen = {}

	for _, m in ipairs(list) do
		if m.kind == "collecte" and m.fromPos and not seen[m.fromLabel] then
			seen[m.fromLabel] = true
			add({ pos = m.fromPos, icon = "money", col = MRP.Color.Warning, label = m.fromLabel .. " : recettes", showLabel = true })
		end

		if m.toPos and not seen[m.toLabel] then
			seen[m.toLabel] = true
			add({ pos = m.toPos, icon = "bank", col = MRP.Color.Warning, label = m.toLabel, showLabel = true })
		end
	end

	local vault = GetGlobal2Vector("MRPBankVaultPos", vector_origin)

	if #list == 0 and GetGlobal2Int("MRPBankVaultNeed", 0) > 0 and vault ~= vector_origin then
		add({ pos = vault, icon = "bank", col = MRP.Color.Warning, label = "Coffre de la banque", showLabel = true })
	end
end)

 
hook.Remove("HUDPaint", "MRP_Bank.Convoy")

 
function MRP_Bank.DrawFundBag(ent)
	local to = ent:GetNW2String("MRPBankBagTo", "")

	MRP_Bank.DrawCassette(ent, to ~= "" and ("Sac pour le " .. string.lower(to)) or "Sac de fonds")
end

function MRP_Bank.DrawCassette(ent, title)
	local eye = EyePos()
	if eye:DistToSqr(ent:GetPos()) > 350 * 350 then return end

	local pos = ent:WorldSpaceCenter() + Vector(0, 0, 16)
	local ang = (eye - pos):Angle()
	ang = Angle(0, ang.y + 90, 90)    

	local K = MRP.S(1)
	local banker = ent:GetBanker()
	local crackEnds, crackStart = ent:GetCrackEnds(), ent:GetCrackStart()

	cam.Start3D2D(pos, ang, 0.06 / K)
		local w, h = 260 * K, (crackEnds > 0 and 96 or 70) * K

		 
		local r = MRP.Radius.LG * K

		MRP.Draw.RoundedBox(-w / 2, -h / 2, w, h, r, MRP.Color.OverlayBg)
		MRP.Draw.Outline(-w / 2, -h / 2, w, h, r, math.max(1, K), MRP.Color.OverlayBorder)
		MRP.Draw.Text((title or "Cassette") .. " " .. MRP.Money(ent:GetAmount()), MRP.Font.BodyStrong, 0, -h / 2 + 22 * K, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(IsValid(banker) and ("Convoyeur : " .. banker:Nick()) or "Banque", MRP.Font.Caption,
			0, -h / 2 + 48 * K, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if crackEnds > 0 then
			local frac = math.Clamp((CurTime() - crackStart) / math.max(0.1, crackEnds - crackStart), 0, 1)

			MRP.Draw.RoundedBox(-w / 2 + 18 * K, h / 2 - 26 * K, w - 36 * K, 10 * K, MRP.Radius.Pill, MRP.Color.OverlayTrack)
			MRP.Draw.RoundedBox(-w / 2 + 18 * K, h / 2 - 26 * K, (w - 36 * K) * frac, 10 * K, MRP.Radius.Pill, MRP.Color.Danger)
		end
	cam.End3D2D()
end

 
 
 

 
 
 
 
local function provideVanHint()
	if not (MRP.Hints and MRP.Hints.Provide) then return end

	MRP.Hints.Provide("mrp_bank.fourgon", function(ply)
		if not MRP_Bank.IsConvoy(ply) then return nil end

		local van = ply.GlideGetVehicle and ply:GlideGetVehicle()
		if not IsValid(van) or not MRP_Bank.IsVan(van) then return nil end

		if van:GetNW2Float("MRPBankVanCrackEnds", 0) > CurTime() then
			return { { keyText = "!", text = "Portes forcées" } }
		end

		local n = vanCount(van)

		return { {
			keyText = ("%d / %d"):format(n, MRP_Bank.VanCapacity()),
			text = n == 0 and "Coffre vide" or (loadText(van) .. " à bord"),
		} }
	end, { vehicle = true, priority = 1 })
end

 
 
if MRP.Hints then provideVanHint() else hook.Add("InitPostEntity", "MRP_Bank.FourgonHints", provideVanHint) end

 
 
 










local choice    

local CHOICE_TTL = 8
local CHOICE_REACH = 220

local function closeChoice()
	if not choice then return end
	choice = nil
	gui.EnableScreenClicker(false)
end

local function pick(i)
	local c = choice
	local t = c and c.tiles[i]
	if not t then return end

	MRP.Play("Select")
	MRP_Bank.Send({ a = "van_take", ent = c.van:EntIndex(), kind = t.kind })
	closeChoice()
end

net.Receive(MRP_Bank.NET.VanChoice or "MRP_Bank.VanChoice", function()
	local van = Entity(net.ReadUInt(13))
	local cas, bags = net.ReadUInt(6), net.ReadUInt(6)

	if not IsValid(van) then return end

	choice = {
		van = van, opened = RealTime(),
		tiles = {
			{ kind = "cassette", label = "Cassette", sub = ("%d à bord"):format(cas), icon = "money" },
			{ kind = "bag",      label = "Sac de fonds", sub = ("%d à bord"):format(bags), icon = "bag" },
		},
	}

	gui.EnableScreenClicker(true)
	MRP.Play("Open")
end)

local function tileRects()
	local tw, th, gap = MRP.S(190), MRP.S(64), MRP.S(MRP.Space.SM)
	local pad = MRP.S(MRP.Space.MD)
	local head = MRP.S(26)
	local w = pad * 2 + tw * 2 + gap
	local h = pad * 2 + head + th
	local x = math.floor((ScrW() - w) / 2)
	local y = ScrH() - h - MRP.S(150)

	local rects = {}
	for i = 1, 2 do
		rects[i] = { x = x + pad + (i - 1) * (tw + gap), y = y + pad + head, w = tw, h = th }
	end

	return x, y, w, h, rects
end

local function inRect(r, mx, my)
	return mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
end

hook.Add("HUDPaint", "MRP_Bank.VanChoice", function()
	local c = choice
	if not c then return end

	local ply = me()

	if not IsValid(c.van) or not IsValid(ply) or not ply:Alive() or ply:InVehicle()
		or RealTime() - c.opened > CHOICE_TTL
		or ply:GetPos():Distance(c.van:NearestPoint(ply:GetPos())) > CHOICE_REACH then
		return closeChoice()
	end

	local x, y, w, h, rects = tileRects()
	local r = MRP.S(MRP.Radius.LG)
	local mx, my = input.GetCursorPos()

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text("Sortir du fourgon", MRP.Font.SmallStrong, x + MRP.S(MRP.Space.MD), y + MRP.S(MRP.Space.MD),
		MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text("Clic droit : fermer", MRP.Font.Micro, x + w - MRP.S(MRP.Space.MD), y + MRP.S(MRP.Space.MD) + MRP.S(2),
		MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	for i, t in ipairs(c.tiles) do
		local b = rects[i]
		local over = inRect(b, mx, my)
		local br = MRP.S(MRP.Radius.MD)

		MRP.Draw.RoundedBox(b.x, b.y, b.w, b.h, br, over and MRP.Color.OverlayTrack or MRP.Color.OverlayRaise)

		 
		local kx, ky, ks = b.x + MRP.S(12), b.y + (b.h - MRP.S(22)) / 2, MRP.S(22)
		MRP.Draw.RoundedBox(kx, ky, ks, ks, MRP.S(MRP.Radius.SM), MRP.Color.OverlayBorder)
		MRP.Draw.Text(tostring(i), MRP.Font.SmallStrong, kx + ks / 2, ky + ks / 2, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local isz = MRP.S(26)
		MRP.Icon(t.icon, kx + ks + MRP.S(12), b.y + (b.h - isz) / 2, isz, MRP.Color.OverlayText)

		local tx = kx + ks + MRP.S(12) + isz + MRP.S(10)
		MRP.Draw.Text(t.label, MRP.Font.SmallStrong, tx, b.y + b.h / 2 - MRP.S(2), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(t.sub, MRP.Font.Micro, tx, b.y + b.h / 2 + MRP.S(2), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end)

hook.Add("GUIMousePressed", "MRP_Bank.VanChoice", function(code)
	if not choice then return end

	if code == MOUSE_RIGHT then closeChoice() return end
	if code ~= MOUSE_LEFT then return end

	local _, _, _, _, rects = tileRects()
	local mx, my = input.GetCursorPos()

	for i, b in ipairs(rects) do
		if inRect(b, mx, my) then return pick(i) end
	end
end)

 
 
hook.Add("PlayerBindPress", "MRP_Bank.VanChoice", function(_, bind, pressed)
	if not choice or not pressed then return end

	if bind == "slot1" then pick(1) return true end
	if bind == "slot2" then pick(2) return true end
end)






hook.Add("MRP_Mairie.CoffrePlate", "MRP_Bank.Mission", function(ent, plate)
	if ent.GetOuvert and ent:GetOuvert() then return end
	if not MRP_Bank.IsConvoy(LocalPlayer()) then return end

	for _, m in ipairs(MRP_Bank.MissionsCL()) do
		if m.key == "collecte:mairie" and (m.done or 0) + (m.out or 0) < (m.need or 0) then
			plate.subtitle = (MRP.Keys and MRP.Keys.Fill or tostring)("Brinks - tenez {touche:+use} pour les recettes")
			return
		end
	end

	for _, m in ipairs(MRP_Bank.MissionsCL()) do
		if m.key == "ravitaillement:mairie" then
			plate.subtitle = "Brinks - posez le sac contre le coffre"
			return
		end
	end
end)

