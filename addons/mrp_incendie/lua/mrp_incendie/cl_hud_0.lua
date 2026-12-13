-- oink.industries
-- lua source: addons/mrp_incendie/lua/mrp_incendie/cl_hud.lua














local I = MRP_Incendie
local Draw = MRP.Draw

local METRE = 0.01905

local function hidden() return MRP.Overlay and MRP.Overlay.Active() end

 
 
 

I.ZoneList = I.ZoneList or {}

net.Receive("mrp_incendie.Zones", function()
	local list = {}
	local n = net.ReadUInt(6)

	for i = 1, n do
		list[i] = { name = MRP.Net.ReadString(48), pos = net.ReadVector(), count = net.ReadUInt(8) }
	end

	 
	for i = 1, n do
		if net.BytesLeft and net.BytesLeft() <= 0 then break end
		local z = list[i]
		z.nature = (I.NatureOrder or {})[net.ReadUInt(3)] or "ordinaire"
		z.needCut = net.ReadBool()
		z.cutEnt = net.ReadUInt(14)
		z.braises = net.ReadUInt(8)
	end

	I.ZoneList = list
	if I.SyncCuts then I.SyncCuts() end
end)

local function anchor(pos, w, h, m)
	local sp = pos:ToScreen()
	local x, y = sp.x, sp.y
	local inside = sp.visible and x >= m and y >= m and x <= ScrW() - m and y <= ScrH() - m

	if not sp.visible then x, y = ScrW() - x, ScrH() - m - h end

	x = math.Clamp(x - w / 2, m, ScrW() - m - w)
	y = math.Clamp(y - h, m, ScrH() - m - h)

	return x, y, inside
end

hook.Add("HUDPaint", "MRP_Incendie.Markers", function()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or hidden() or #I.ZoneList == 0 then return end

	 
	if not I.IsPompier(me) then
		I.ZoneList = {}
		if I.SyncCuts then I.SyncCuts() end
		return
	end

	local margin = MRP.S(MRP.Space.LG)

	for _, z in ipairs(I.ZoneList) do
		local metres = math.floor(me:GetPos():Distance(z.pos) * METRE)
		local braises = z.braises or 0
		local flames = z.count - braises
		local parts = {}

		local nat = I.Natures and I.Natures[z.nature or ""]
		if nat and z.nature ~= "ordinaire" then
			parts[#parts + 1] = z.needCut and (nat.label .. ", " .. nat.pending) or nat.label
		end

		if flames > 0 then parts[#parts + 1] = ("%d foyer%s"):format(flames, flames > 1 and "s" or "") end
		if braises > 0 then parts[#parts + 1] = ("%d en braises"):format(braises) end
		parts[#parts + 1] = metres <= 5 and "sur place" or (metres .. " m")

		local opts = {
			title = z.name,
			subtitle = table.concat(parts, ", "),
			icon = "warning",
			tone = z.needCut and "danger" or nil,
			maxWidth = 360,
		}

		local w = MRP.World.PlateWidth(opts)
		local h = MRP.World.PlateHeight(opts)
		local x, y, inside = anchor(z.pos + Vector(0, 0, 90), w, h, margin)

		MRP.World.DrawPlate(x, y, opts, inside and 255 or 190)
	end
end)

 
 
 

local state = {}

local function fade(col, a) return ColorAlpha(col, col.a * a) end

local function arc(cx, cy, r, th, a0, a1, col)
	local seg = math.max(3, math.ceil(math.abs(a1 - a0) / 360 * math.Clamp(r * 0.8, 16, 64)))
	Draw.ArcRaw(cx, cy, r + 0.5, th + 1, a0, a1, col, 0.35, seg)
	Draw.ArcRaw(cx, cy, r, th, a0, a1, col, 1, seg)
end

 
local function reading(wep)
	if wep.MRPWaterTool == "extinguisher" then
		local c = wep.GetCharge and wep:GetCharge() or 0
		return c, ("%d %%"):format(math.Round(c * 100)), "extincteur"
	end

	local source = wep.GetSource and wep:GetSource()

	if not IsValid(source) then return 0, "-", "pas d'eau" end
	if source:GetClass() == "mrp_incendie_borne" then return nil, "Borne", "illimitée" end

	local w = I.Water(source)
	return w, ("%d %%"):format(math.Round(w * 100)), "citerne"
end

hook.Add("HUDPaint", "MRP_Incendie.Gauge", function()
	local me = LocalPlayer()
	local wep = IsValid(me) and me:Alive() and me:GetActiveWeapon()
	local show = IsValid(wep) and wep.MRPWaterTool ~= nil and not hidden()

	local alpha = MRP.Motion(state, "show", show and 1 or 0, MRP.Speed.Base)
	if alpha < 0.01 or not IsValid(wep) or not wep.MRPWaterTool then return end

	local C = MRP.Color
	local frac, value, legend = reading(wep)
	local shown = MRP.Motion(state, "frac", frac or 1, MRP.Speed.Base)
	local low = frac ~= nil and frac < 0.15

	local d = MRP.SH(84)
	local thick = MRP.SH(5)
	local radius = d / 2 - MRP.SH(5)
	local cx = ScrW() / 2
	local cy = ScrH() - MRP.SH(28) - MRP.SH(12) - d / 2 + MRP.SH(14) * (1 - MRP.Ease.OutCubic(alpha))

	Draw.Circle(cx, cy, d / 2, fade(C.OverlayBg, alpha))
	arc(cx, cy, radius, thick, 0, 360, fade(C.OverlayTrack, alpha))

	if shown > 0.003 then
		arc(cx, cy, radius, thick, -90, -90 + 360 * shown, fade(low and C.Danger or C.Primary, alpha))
	end

	local col = fade(low and C.Danger or C.OverlayText, alpha)
	Draw.Text(value, MRP.Font.HudValue, cx, cy - MRP.SH(4), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Draw.Text(legend, MRP.Font.HudMicro, cx, cy + MRP.SH(16), fade(C.OverlayMuted, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

 
 
 

local cuts = {}    

local function cutPlate(ent, natureId)
	local nat = I.Natures and I.Natures[natureId]
	if not nat then return end

	local opts = {
		title = nat.cutTitle, icon = "warning", tone = "danger", center = true, speed = 9,
		update = function(plate, e)
			local done = e:GetNW2Bool("mrpCutDone", false)
			local prog = e:GetNW2Float("mrpCutProg", 0)

			plate.tone = done and "success" or "danger"
			plate.subtitle = done and nat.cutDone
				or ("Maintenir %s : %s"):format(MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind("+use") or "E", string.lower(nat.cutVerb))
			plate.progress = (not done and prog > 0) and prog or nil
		end,
	}

	MRP.World.Attach(ent, opts)
	cuts[ent] = natureId
end

 
function I.SyncCuts()
	local want = {}

	for _, z in ipairs(I.ZoneList) do
		local ent = (z.cutEnt or 0) > 0 and Entity(z.cutEnt) or NULL
		if IsValid(ent) then want[ent] = z.nature end
	end

	for ent in pairs(cuts) do
		if not want[ent] then
			if IsValid(ent) then MRP.World.Detach(ent) end
			cuts[ent] = nil
		end
	end

	for ent, natureId in pairs(want) do
		if not cuts[ent] then cutPlate(ent, natureId) end
	end
end

 
timer.Create("MRP_Incendie.Cuts", 2, 0, function()
	if #I.ZoneList > 0 then I.SyncCuts() end
end)

 
if MRP.Hints and MRP.Hints.Provide then
	MRP.Hints.Provide("mrp_incendie.coupure", function(ply)
		if next(cuts) == nil then return nil end

		local ent = ply:GetEyeTrace().Entity
		local natureId = IsValid(ent) and cuts[ent]
		if not natureId or ent:GetNW2Bool("mrpCutDone", false) then return nil end
		if ply:EyePos():DistToSqr(ent:WorldSpaceCenter()) > 150 * 150 then return nil end

		local nat = I.Natures[natureId]
		return { { bind = "+use", text = nat.cutVerb .. " (maintenir)" } }
	end)
end

 
hook.Add("MRP_GPS.MapMarkers", "MRP_Incendie.Zones", function(add)
	local me = LocalPlayer()
	if not (IsValid(me) and I.IsPompier(me)) then return end

	for _, z in ipairs(I.ZoneList) do
		local nat = I.Natures and I.Natures[z.nature or ""]
		local label = (nat and z.nature ~= "ordinaire") and (nat.label .. ", " .. z.name) or ("Incendie, " .. z.name)
		add({ pos = z.pos, icon = "warning", col = MRP.Color.Danger, label = label, showLabel = true })
	end
end)

