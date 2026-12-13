-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_metier.lua

































local G = MRP_GPS
local Geo = G.Geo

local UNIT_M = 0.01905

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_gps", key)
	if v == nil then return fallback end
	return v
end

local function metres(units)
	local m = math.max(1, math.Round(units * UNIT_M))
	if m >= 1000 then return (string.gsub(("%.1f km"):format(m / 1000), "%.", ",")) end
	return m .. " m"
end

local function myJob()
	local me = LocalPlayer()
	local job = IsValid(me) and me.getJobTable and me:getJobTable()
	return istable(job) and job or nil
end

 
 
if MRP_Pause and MRP_Pause.Options then
	for i = #MRP_Pause.Options, 1, -1 do
		local o = MRP_Pause.Options[i]
		if istable(o) and o.id == "gps_reperes" then table.remove(MRP_Pause.Options, i) end
	end
end
hook.Remove("HUDPaint", "MRP_GPS.JobMarks")
timer.Remove("MRP_GPS.JobMarks")

 
 
 

 
 
 
local function autoOff()
	return cookie.GetNumber("mrp_gps_guide_auto_off", 0) == 1 or cookie.GetNumber("mrp_gps_ville_masque", 0) == 1
end

local function setAutoOff(on)
	cookie.Set("mrp_gps_guide_auto_off", on and 1 or 0)
	if not on then cookie.Set("mrp_gps_ville_masque", 0) end
end

 
 
 

local card

 
local function arrivalRadius(poi)
	local z = poi.zone
	if not z then return nil end
	if z.r then return z.r end
	if z.mins and z.maxs then return math.max(z.maxs[1] - z.mins[1], z.maxs[2] - z.mins[2]) / 2 end
	return nil
end

 
function G.GuideGoTo(poi)
	if not G.SetBalise or not istable(poi) or not isvector(poi.pos) then return end
	G.SetBalise(poi.pos, poi.name, "mrp_gps.guide", { radius = arrivalRadius(poi), job = (poi.forJob or not poi.town) })
	MRP.Notify(("Balise posée : %s."):format(poi.name or "le lieu"), "success", 3)
end

local function byDistance(list)
	local me = LocalPlayer()
	local from = IsValid(me) and me:GetPos() or vector_origin
	table.sort(list, function(a, b) return a.pos:DistToSqr(from) < b.pos:DistToSqr(from) end)
	return list
end

 
function G.TownPOIs()
	local out = {}
	for _, p in ipairs(G.POIs()) do
		if p.town and not p.forJob then out[#out + 1] = p end
	end
	return byDistance(out)
end






function G.MyJobGuidePOIs()
	local out = {}
	for _, p in ipairs(G.JobPOIs and G.JobPOIs() or {}) do out[#out + 1] = p end

	local n = #out
	for _, p in ipairs(G.POIs()) do
		if p.town and p.forJob then
			local dup = false
			for i = 1, n do
				if out[i].name == p.name and out[i].pos:DistToSqr(p.pos) < 300 * 300 then dup = true break end
			end
			if not dup then out[#out + 1] = p end
		end
	end

	return byDistance(out)
end






function G.OpenGuide(tab, why)
	if IsValid(card) then card:Close() card = nil end

	local job = myJob()
	local jobList = G.MyJobGuidePOIs()
	local townList = G.TownPOIs()

	if #jobList == 0 and #townList == 0 then
		if not why then MRP.Notify("Aucun lieu à montrer pour l'instant.", "info", 3) end
		return
	end

	if tab ~= "ville" and #jobList == 0 then tab = "ville" end
	if tab == "ville" and #townList == 0 then tab = "metier" end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Où aller")
	f:SetSubtitle(job and job.name or "Rockford")
	f:SetIcon("pin")

	local w, h = MRP.S(520), MRP.S(600)
	f:SetSize(w, h)
	f:Open()

	 
	 
	f:DropBackdrop()
	f:SetKeyboardInputEnabled(false)
	f:SetPos(ScrW() - w - MRP.S(MRP.Space.XL), math.floor((ScrH() - h) / 2))

	card = f

	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	if #jobList > 0 then tabs:AddTab("metier", "Mon métier", "briefcase") end
	if #townList > 0 then tabs:AddTab("ville", "En ville", "pin") end
	tabs:SetActiveTab(tab, true)

	 
	 
	local foot = f.Body:Add("Panel")
	foot:Dock(BOTTOM)
	foot:SetTall(MRP.S(why and 150 or 104))
	foot:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	foot.Paint = function() end

	if why then
		local box = foot:Add("MRPCheckBox")
		box:Dock(TOP)
		box:SetLabel("Ne plus l'ouvrir tout seul")
		box:SetChecked(autoOff(), true)
		box.OnChange = function(_, on) setAutoOff(on == true) end
	end

	local close = foot:Add("MRPButton")
	close:Dock(BOTTOM)
	close:SetVariant("ghost")
	close:SetLabel("Fermer")
	close.DoClick = function() f:Close() end

	local key = MRP.Keys and MRP.Keys.Get and MRP.Keys.Get("gps_ou_aller") or 0
	local again = foot:Add("MRPLabel")
	again:Dock(TOP)
	again:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	again:SetRole("Caption")
	again:SetColor(MRP.Color.TextMuted)
	again:SetWrap(true)
	again:SetAutoHeight(true)
	again:SetText(key > 0 and ("Rouvrir : %s, ou menu C > Où aller."):format(MRP.Keys.Name(key))
		or "Rouvrir : menu C > Où aller, ou une touche dans Échap > Touches.")

	local scroll = f.Body:Add("MRPScrollPanel")
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	local from = LocalPlayer():GetPos()

	local function row(poi)
		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetIcon(poi.zone and "target" or (G.POITypes[poi.ptype] and G.POITypes[poi.ptype].icon) or "pin")
		item:SetLabel(("%s, à %s"):format(poi.name or "Lieu", metres(poi.pos:Distance(from))))

		if G.SetBalise then
			 
			local function meta()
				local on = G.BaliseOn and G.BaliseOn(poi.pos)
				item:SetMeta(on and G.BALISE_OFF_LABEL or "Y aller")
				item:SetMetaColor(on and MRP.Color.TextMuted or MRP.Color.Success)
			end
			meta()
			item.DoClick = function()
				if not G.ToggleBalise then G.GuideGoTo(poi) f:Close() return end
				if G.ToggleBalise(poi.pos, poi.name, "mrp_gps.guide", { radius = arrivalRadius(poi), job = (poi.forJob or not poi.town) }) then f:Close() else meta() end
			end
		end
	end

	local function caption(text)
		local lbl = scroll:Add("MRPLabel")
		lbl:Dock(TOP)
		lbl:SetRole("Small")
		lbl:SetColor(MRP.Color.TextMuted)
		lbl:SetWrap(true)
		lbl:SetAutoHeight(true)
		lbl:SetText(text)
		lbl:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XXS))
	end

	local function fill()
		scroll:Clear()

		if tabs:GetActiveTab() == "ville" then
			caption("Les PNJ ouverts à tous, par catégorie, du plus proche au plus loin. « Y aller » pose un point GPS, qui s'efface à l'arrivée.")

			 
			for _, id in ipairs(G.POIOrder or {}) do
				local first = true

				for _, poi in ipairs(townList) do
					if poi.ptype == id then
						if first then
							local def = G.POITypes[id]
							local head = scroll:Add("MRPLabel")
							head:Dock(TOP)
							head:SetRole("BodyStrong")
							head:SetText(def and def.label or id)
							head:SizeToContentsY()
							head:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XXS))
							first = false
						end

						row(poi)
					end
				end
			end
		else
			caption("Les lieux et les PNJ de votre métier, du plus proche au plus loin. « Y aller » pose un point GPS, qui s'efface à l'arrivée.")
			for i, poi in ipairs(jobList) do
				if i > 40 then break end
				row(poi)
			end
		end
	end

	tabs.OnTabChanged = function() fill() end
	fill()
end

 
function G.OpenJobCard(auto) return G.OpenGuide("metier", auto and "auto" or nil) end

concommand.Add("mrp_ou_aller", function() G.OpenGuide("metier") end)

if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		id = "gps_ou_aller", group = "Métier", label = "Où aller",
		help = "Les lieux et les PNJ de votre métier, et ceux de la ville, avec « Y aller ».",
		convar = "mrp_gps_ou_aller_key", order = 10, groupIcon = "briefcase",
	})
end

hook.Add("PlayerButtonDown", "MRP_GPS.OuAller", function(ply, button)
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() or button == 0 then return end
	if not MRP.Keys or button ~= MRP.Keys.Get("gps_ou_aller") then return end
	if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end

	if IsValid(card) then card:Close() card = nil else G.OpenGuide("metier") end
end)








 
 
local reloaded = G.GuideAuto == nil and timer.Exists("MRP_GPS.OuAller.Char")
local AUTO = G.GuideAuto or {}
G.GuideAuto = AUTO
if reloaded then AUTO.connectionDone = true end

local function openWhenFree(timerName, tab, waitFirst)
	local tries = 0
	timer.Create(timerName, 1, 60, function()
		tries = tries + 1
		if autoOff() then return timer.Remove(timerName) end
		if vgui.CursorVisible() or gui.IsGameUIVisible() or tries < waitFirst then return end

		timer.Remove(timerName)
		if IsValid(card) then return end

		AUTO.lastOpen = RealTime()
		G.OpenGuide(tab, "auto")
	end)
end

local function watch()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	 
	 
	local id = MRP_Char and MRP_Char.GetId and MRP_Char.GetId(me) or (me:Alive() and 0 or nil)
	local team = me:Team()

	if id ~= nil and id ~= AUTO.char then
		AUTO.char = id
		AUTO.team = team
		AUTO.arrived = RealTime()

		if AUTO.connectionDone or autoOff() then return end
		if setting("town_card_on", true) == false then return end

		local name = "mrp_gps_ville_vu_" .. tostring(id)
		local seen = cookie.GetNumber(name, 0)
		local limit = math.Clamp(math.floor(tonumber(setting("town_card_count", 3)) or 3), 1, 20)
		if seen >= limit then return end

		AUTO.connectionDone = true
		cookie.Set(name, seen + 1)
		timer.Remove("MRP_GPS.OuAller.Open")
		openWhenFree("MRP_GPS.OuAller.Ville", "metier", 4)
		return
	end

	if AUTO.team == nil then AUTO.team = team return end
	if team == AUTO.team then return end

	AUTO.team = team

	 
	 
	if AUTO.arrived and RealTime() - AUTO.arrived < 20 then return end
	if setting("job_card_on", true) == false or autoOff() then return end

	local job = myJob()
	if not job then return end

	timer.Remove("MRP_GPS.OuAller.Ville")
	openWhenFree("MRP_GPS.OuAller.Open", "metier", 2)
end

timer.Remove("MRP_GPS.OuAller.Team")
timer.Remove("MRP_GPS.OuAller.Char")
timer.Create("MRP_GPS.OuAller.Watch", 0.5, 0, watch)

 
 
local function entries()
	 
	 
	if MRP_Pause and MRP_Pause.Entries then
		for i = #MRP_Pause.Entries, 1, -1 do
			if MRP_Pause.Entries[i].id == "ou_aller" then table.remove(MRP_Pause.Entries, i) end
		end
	end

	local actions = MRP_F4 and MRP_F4.Config and MRP_F4.Config.Actions
	if istable(actions) then
		for _, a in ipairs(actions) do if a.mrpGps then return end end

		table.insert(actions, 1, {
			category = "Général", label = "Où aller", icon = "pin", mrpGps = true,
			run = function() G.OpenGuide("metier") end,
		})
	end
end

entries()
hook.Add("InitPostEntity", "MRP_GPS.OuAller.Entries", entries)

 
 
 

local function inZone(poi, pos)
	local z = poi.zone
	if not z then return false end

	if z.r then
		local dx, dy = pos.x - poi.pos.x, pos.y - poi.pos.y
		return dx * dx + dy * dy <= z.r * z.r and math.abs(pos.z - poi.pos.z) < 600
	end

	if z.mins and z.maxs then
		return pos.x >= z.mins[1] and pos.x <= z.maxs[1] and pos.y >= z.mins[2] and pos.y <= z.maxs[2]
			and pos.z >= z.mins[3] - 100 and pos.z <= z.maxs[3] + 100
	end

	if z.poly and Geo and Geo.PointInPoly(pos.x, pos.y, z.poly) then
		return (not z.zmin or pos.z >= z.zmin - 100) and (not z.zmax or pos.z <= z.zmax + 100)
	end

	return false
end

 
 
local function reach(poi)
	local z = poi.zone
	if z.r then return z.r end
	if z.mins then return math.max(z.maxs[1] - z.mins[1], z.maxs[2] - z.mins[2]) end
	return 3000
end


 
 
 

 
local function bigZone(poi)
	local min = tonumber(setting("job_zones_min", 250)) or 250
	local z = poi.zone
	if z.r then return z.r * 2 >= min end
	if z.mins then return math.max(z.maxs[1] - z.mins[1], z.maxs[2] - z.mins[2]) >= min end
	return true
end

local zonesNear, inside = {}, {}
local banner

local function refresh()
	zonesNear = {}

	local me = LocalPlayer()
	if not IsValid(me) or not G.JobPOIs then return end
	if setting("job_zones_on", true) == false then return end

	local pos = me:GetPos()
	local list = G.JobPOIs()

	 
	local now = {}
	for _, p in ipairs(list) do
		if p.zone and bigZone(p) and inZone(p, pos) then
			local key = (p.src or "") .. "|" .. (p.name or "")
			now[key] = true
			if not inside[key] then
				banner = { text = ("Vous êtes dans la zone : %s"):format(p.name or "zone de travail"), born = RealTime() }
			end
		end
	end
	inside = now

	for _, p in ipairs(list) do
		if p.zone and bigZone(p) and p.pos:Distance(pos) < reach(p) + 2500 then zonesNear[#zonesNear + 1] = p end
	end
end

timer.Create("MRP_GPS.JobZones", 0.25, 0, refresh)

 
 
 

local function paintBanner()
	if not banner then return end

	local age = RealTime() - banner.born
	if age > 4 then banner = nil return end

	local a = math.Clamp(math.min(age * 4, (4 - age) * 2), 0, 1)
	local font = MRP.Font.HudStrong
	local tw = MRP.TextWidth(banner.text, font)
	local pad = MRP.SH(MRP.Space.MD)
	local h = MRP.LineHeight("HudStrong") + MRP.SH(MRP.Space.SM) * 2
	local x, y = ScrW() / 2 - tw / 2 - pad, ScrH() * 0.16

	MRP.Draw.RoundedBox(x, y, tw + pad * 2, h, h / 2, MRP.Fade(MRP.Color.OverlayBg, a))
	MRP.Draw.Text(banner.text, font, ScrW() / 2, y + h / 2, MRP.Fade(MRP.Color.OverlayText, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_GPS.JobZones", function()
	if not banner then return end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end

	if MRP.Draw.Screen then MRP.Draw.Screen(paintBanner) else paintBanner() end
end)

 
 
local SEG = 48
local UP = Vector(0, 0, 6)

hook.Add("PostDrawTranslucentRenderables", "MRP_GPS.JobZones", function(_, sky)
	if sky or #zonesNear == 0 then return end

	local col = MRP.Alpha(MRP.Color.Primary, 150)

	for _, p in ipairs(zonesNear) do
		local z = p.zone

		if z.r then
			local c = p.pos + UP
			local prev = c + Vector(z.r, 0, 0)

			for i = 1, SEG do
				local a = (i / SEG) * math.pi * 2
				local nxt = c + Vector(math.cos(a) * z.r, math.sin(a) * z.r, 0)
				render.DrawLine(prev, nxt, col, true)
				prev = nxt
			end
		elseif z.mins then
			render.DrawWireframeBox(vector_origin, angle_zero, Vector(z.mins[1], z.mins[2], z.mins[3]),
				Vector(z.maxs[1], z.maxs[2], z.maxs[3]), col, true)
		elseif z.poly then
			local h = (z.zmin or p.pos.z) + 6
			local n = #z.poly

			for i = 1, n do
				local a, b = z.poly[i], z.poly[i % n + 1]
				render.DrawLine(Vector(a[1], a[2], h), Vector(b[1], b[2], h), col, true)
			end
		end
	end
end)


 
 
 

local picker

function G.OpenTownPicker()
	net.Start("mrp_gps.TownListe")
	net.SendToServer()
end

net.Receive("mrp_gps.TownListe", function()
	local n = net.ReadUInt(9)
	local list = {}
	for i = 1, n do
		list[i] = { cle = net.ReadString(), nom = net.ReadString(), cat = net.ReadString(), cache = net.ReadBool(), parType = net.ReadBool() }
	end

	if IsValid(picker) then picker:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("PNJ montrés")
	f:SetSubtitle("Décochez ce qui ne doit pas apparaître sur le GPS ni dans le guide")
	f:SetIcon("pin")
	f:SetSize(MRP.S(560), MRP.S(720))
	f:Open()
	f:Center()
	picker = f

	local scroll = f.Body:Add("MRPScrollPanel")
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	if n == 0 then
		local lbl = scroll:Add("MRPLabel")
		lbl:Dock(TOP)
		lbl:SetText("Aucun PNJ trouvé sur cette carte.")
		return
	end

	local function catNom(id)
		local t = G.POITypes and G.POITypes[id]
		return t and (t.label or t.name) or id
	end

	table.sort(list, function(a, b)
		if a.cat ~= b.cat then return catNom(a.cat) < catNom(b.cat) end
		return a.nom < b.nom
	end)

	local derniere
	for _, e in ipairs(list) do
		if e.cat ~= derniere then
			derniere = e.cat
			local lbl = scroll:Add("MRPLabel")
			lbl:Dock(TOP)
			lbl:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
			lbl:SetRole("BodyStrong")
			lbl:SetText(catNom(e.cat))
		end

		local box = scroll:Add("MRPCheckBox")
		box:Dock(TOP)
		box:SetLabel(e.parType and (e.nom .. " (caché par type)") or e.nom)
		box:SetChecked(not e.cache, true)
		box.OnChange = function(_, on)
			net.Start("mrp_gps.TownCase")
				net.WriteString(e.cle)
				net.WriteBool(on == true)
			net.SendToServer()
		end
	end
end)

