-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_shelf.lua


















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local Draw = MRP.Draw

local STOCK_DIST = { 600, 1000, 1600 }    
local HINT_REACH = 160

local function quality()
	local cv = GetConVar("mrp_tuning_paint_quality")

	return math.Clamp(cv and cv:GetInt() or 1, 0, 2)
end

 
 
 







local props = {}

local function prop(model)
	local p = props[model]

	if p == nil then
		p = false

		if util.IsValidModel(model) then
			local m = ClientsideModel(model, RENDERGROUP_OPAQUE)

			if IsValid(m) then
				m:SetNoDraw(true)
				m:DrawShadow(false)
				p = m
			end
		end

		props[model] = p
	end

	if p and not IsValid(p) then
		props[model] = nil
		return nil
	end

	return p or nil
end

 
 
 





local function rebuild(ent)
	local stock = ent:GetStock()
	local pos, ang = ent:GetPos(), ent:GetAngles()
	local slots = ent.mrpSlots or { at = {}, an = {}, model = {} }
	local n = 0

	local function add(model, lp)
		n = n + 1
		slots.model[n] = model
		slots.at[n] = LocalToWorld(lp, angle_zero, pos, ang)
		slots.an[n] = Angle(ang.p, ang.y, ang.r)
	end

	if T.IsShelf(ent) then
		local pots, kits = T.ShelfShown(ent)
		local A = T.ShelfAnchors

		for i = 1, math.min(pots, #A.pots) do add(T.PotModel, A.pots[i]) end
		for i = 1, math.min(kits, #A.kits) do add(T.KitBoxModel, A.kits[i]) end
	else
		local tyres = T.ShelfShown(ent)
		local R = T.TyreRackAnchors

		for i = 1, math.min(tyres, #R.tyres) do add(T.TyreModel, R.tyres[i]) end
	end

	for i = n + 1, #slots.model do
		slots.model[i], slots.at[i], slots.an[i] = nil, nil, nil
	end

	slots.n, slots.stock, slots.pos, slots.ang = n, stock, pos, ang
	ent.mrpSlots = slots
end

local furniture = {}    

timer.Create("mrp_tuning.ShelfNear", 0.25, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local eye = me:EyePos()
	local d = STOCK_DIST[quality() + 1]
	local d2 = d * d

	furniture = ents.FindByClass(T.ShelfClass)
	for _, e in ipairs(ents.FindByClass(T.TyreRackClass)) do furniture[#furniture + 1] = e end

	for _, ent in ipairs(furniture) do
		if IsValid(ent) and ent.GetStock then
			local near = not ent:IsDormant() and eye:DistToSqr(ent:GetPos()) <= d2

			ent.mrpNear = near

			if near then
				local s = ent.mrpSlots

				if not s or s.stock ~= ent:GetStock() or s.pos ~= ent:GetPos() or s.ang ~= ent:GetAngles() then
					rebuild(ent)
				end
			end
		end
	end
end)

 
 
 

function T.ShelfInitClient(ent)
	ent.mrpNear = false
end

function T.ShelfDraw(ent, flags)
	ent:DrawModel(flags)

	local s = ent.mrpNear and ent.mrpSlots
	if not s or s.n == 0 then return end

	for i = 1, s.n do
		local m = prop(s.model[i])

		if m then
			m:SetPos(s.at[i])
			m:SetAngles(s.an[i])
			m:SetupBones()
			m:DrawModel()
		end
	end
end

 
 
 






local stHint = { key = "tuning.shelf.hint", seen = 0 }
local stSplit, stSplitN = {}, 0

 
local function stSplitKey(text)
	local c = stSplit[text]

	if c == nil then
		local i = string.find(text, " : ", 1, true)
		c = (i and i <= 14) and { string.sub(text, 1, i - 1), string.sub(text, i + 4) } or false
		if stSplitN >= 64 then stSplit, stSplitN = {}, 0 end
		stSplit[text], stSplitN = c, stSplitN + 1
	end

	return c
end

local function stPaintHint(St, text, strong, sub, y)
	local now = RealTime()
	if text ~= stHint.text or now - stHint.seen > 0.3 then St.Mark(stHint.key) end
	stHint.text, stHint.seen = text, now

	local font = MRP.Font.HudStrong
	local split = strong and stSplitKey(text)
	local key, label = split and split[1], split and split[2] or text
	local gap = MRP.SH(8)
	local kw = key and (MRP.TextWidth(key, font) + MRP.SH(12)) or 0
	local tw, th = MRP.TextSize(label, font)
	local rowH = math.max(th, MRP.SH(18))
	local x = (ScrW() - (kw + (key and gap or 0) + tw)) / 2
	local cy = y + rowH / 2

	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since(stHint.key), 0.3))

	if key then
		St.Key(key, x, cy, true, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(label, font, x, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Pop(pushed)

	if sub then
		St.Text(sub, MRP.Font.HudText, ScrW() / 2, y + rowH + MRP.SH(6), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
local function stickerHint(text, strong, sub, y)
	local St = MRP.Sticker
	if not (St and St.Key) then return false end

	if MRP.Draw.Screen then
		MRP.Draw.Screen(stPaintHint, St, text, strong, sub, y)
	else
		stPaintHint(St, text, strong, sub, y)
	end

	return true
end

local function drawHint(text, sub)
	if stickerHint(text, false, sub, math.floor(ScrH() * 0.7)) then return end

	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * 0.7)

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, MRP.Color.Text)

	if sub then
		Draw.Text(sub, MRP.Font.HudText, ScrW() / 2, y + h + padY * 2 + MRP.SH(6), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

local function plural(n, one, many)
	return ("%d %s"):format(n, n > 1 and many or one)
end

 
local hintEnt, hintStock, hintText, hintSub

hook.Add("HUDPaint", "mrp_tuning.ShelfHint", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or me:InVehicle() then return end

	local tr = me:GetEyeTrace()
	local ent = tr.Entity

	if not (T.IsShelf(ent) or T.IsTyreRack(ent)) then return end
	if tr.HitPos:DistToSqr(me:GetShootPos()) > HINT_REACH * HINT_REACH then return end

	local stock = ent:GetStock()

	if ent ~= hintEnt or stock ~= hintStock then
		hintEnt, hintStock = ent, stock

		local a, b = T.ShelfShown(ent)
		local mine = ent:Getowning_ent() == me

		if T.IsShelf(ent) then
			hintText = "Étagère d'atelier"
			hintSub = (a + b == 0) and "Vide : pots de peinture et kits de réparation s'y rangent"
				or (plural(a, "pot de peinture", "pots de peinture") .. ", " .. plural(b, "kit de réparation", "kits de réparation"))
		else
			hintText = "Rack à pneus"
			hintSub = a == 0 and "Vide : les pneus neufs s'y rangent" or plural(a, "pneu neuf", "pneus neufs")
		end

		if mine then hintSub = hintSub .. " (le Magasin de la tablette le remplit)" end
	end

	drawHint(hintText, hintSub)
end)

