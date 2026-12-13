-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_panels.lua















local M = MRP_Miner

 
 
 
 
 
 
local SCREENS = {
	[M.Classes.crusher]  = { kind = "crusher",  name = "Concasseur",       pos = Vector(12.62, -31, 43.4),  normal = Vector(1, 0, 0),  w = 9.4,  h = 15 },
	[M.Classes.press]    = { kind = "press",    name = "Presse à lingots", pos = Vector(14.62, -29, 47.4),  normal = Vector(1, 0, 0),  w = 9.4,  h = 15 },
	[M.Classes.smelter]  = { kind = "smelter",  name = "Fonderie",         pos = Vector(12.62, 30, 34.4),   normal = Vector(1, 0, 0),  w = 9.4,  h = 15 },
	[M.Classes.hub]      = { kind = "hub",      name = "Centrale de tri",  pos = Vector(0, -34.5, 30.5),   normal = Vector(0, -1, 0), w = 17.6, h = 12.6 },
	[M.Classes.packer]   = { kind = "packer",   name = "Emballeur",        pos = Vector(23.42, 18.5, 34.4), normal = Vector(1, 0, 0),  w = 9.4,  h = 15 },
	[M.Classes.splitter] = { kind = "splitter", name = "Répartiteur",      pos = Vector(13.3, -24.25, 26.5), normal = Vector(0, -1, 0), w = 9.4, h = 9.8 },
	[M.Classes.plant]    = { kind = "plant",    name = "Centrale à charbon", pos = Vector(52, 0, 48.4),     normal = Vector(1, 0, 0),  w = 9.4,  h = 15 },
}
M.MachineScreens = SCREENS

 
 
local function applyAnchors()
	for _, def in pairs(SCREENS) do
		local a = M.Anchors and M.Anchors[def.kind]
		local s = a and a.screen
		if s and s.center and s.normal then
			def.pos, def.normal = s.center, s.normal
			def.w, def.h = s.w or def.w, s.h or def.h
		end
	end
end
applyAnchors()

local SCALE = 0.03
local DRAW_DIST = 650

local function stateOf(e)
	 
	if e.MRPMinerKind == "plant" then
		if not e:GetOn() then return "À l'arrêt", MRP.Color.TextMuted end
		if e:GetFuel() <= 0 then return "Plus de charbon", MRP.Color.Danger end
		if e:GetLoad() > 1.001 then return "En surcharge", MRP.Color.Danger end
		if e:GetLoad() > 0 then return "En charge", MRP.Color.Warning end
		return "À vide", MRP.Color.Success
	end

	 
	local power = M.PowerOf and M.PowerOf(e) or 1
	if power <= 0 then return "Sans courant", MRP.Color.Danger end

	local s = e.GetState and e:GetState() or M.S_OFF
	if s == M.S_WORKING then
		if power < 0.999 then return ("Sous-alimenté (%d %%)"):format(math.floor(power * 100 + 0.5)), MRP.Color.Warning end
		return "En marche", MRP.Color.Warning
	end
	if s == M.S_READY then return "Prêt", MRP.Color.Success end
	return "À l'arrêt", MRP.Color.TextMuted
end

local function sum(e, getter)
	local n = 0
	for i = 1, M.ORES do n = n + (e[getter] and e[getter](e, i) or 0) end
	return n
end

local function procFrac(e)
	local a, b = e:GetProcStart(), e:GetProcEnd()
	return b > a and math.Clamp((CurTime() - a) / (b - a), 0, 1) or 0
end

local function listOf(e, getter)
	local parts = {}
	for i, o in ipairs(M.Ores) do
		local n = e[getter](e, i)
		if n > 0 then parts[#parts + 1] = o.name .. " " .. n end
	end
	return #parts > 0 and table.concat(parts, ", ") or "-"
end

 
 
 

 
local Info = {}

function Info.crusher(e, full)
	local out = { lines = {} }
	if e:GetState() == M.S_WORKING then
		out.bar, out.barLabel = procFrac(e), "Concasse : " .. M.OreName(e:GetOre())
	end
	out.lines[#out.lines + 1] = { "En attente : " .. sum(e, "GetHopper") }
	out.lines[#out.lines + 1] = { "Prêt à ramasser : " .. sum(e, "GetOutput"), sum(e, "GetOutput") > 0 and MRP.Color.Success or nil }
	if full then
		out.lines[#out.lines + 1] = { "Attente : " .. listOf(e, "GetHopper") }
		out.lines[#out.lines + 1] = { "Concassé : " .. listOf(e, "GetOutput") }
	end
	return out
end

function Info.smelter(e, full)
	local out = { lines = {} }
	local st = e:GetState()
	if st == M.S_WORKING then
		out.bar, out.barLabel = procFrac(e), "Fond : " .. M.OreName(e:GetOre())
	elseif st == M.S_READY then
		out.lines[#out.lines + 1] = { "Creuset de " .. string.lower(M.OreName(e:GetOre())) .. " prêt", MRP.Color.Success }
	end
	out.lines[#out.lines + 1] = { ("De côté : %d / %d par creuset"):format(sum(e, "GetHopper"), M.Int("smelt_batch")) }
	if full then out.lines[#out.lines + 1] = { "Trémie : " .. listOf(e, "GetHopper") } end
	return out
end

function Info.press(e)
	local out = { lines = {} }
	if not e.MouldPhase then return out end
	local names = { pour = "coulée", cool = "durcit", press = "frappe", done = "à démouler" }
	for i = 1, M.MOULDS do
		local phase, _, frac = e:MouldPhase(i)
		if phase == "empty" then
			out.lines[#out.lines + 1] = { ("Moule %d : vide"):format(i), MRP.Color.TextMuted }
		else
			local pct = phase == "done" and "" or (" %d %%"):format(math.floor((frac or 0) * 100))
			out.lines[#out.lines + 1] = { ("Moule %d : %s, %s%s"):format(i, M.OreName(e:GetMould(i)), names[phase] or phase, pct), phase == "done" and MRP.Color.Success or nil }
		end
	end
	return out
end

function Info.hub(e, full)
	local out = { lines = {} }
	local total = 0
	for i = 1, M.SLOTS do total = total + e:GetStock(i) end
	out.lines[#out.lines + 1] = { ("En stock : %d / %d"):format(total, M.Int("hub_cap")) }
	if full or total > 0 then out.lines[#out.lines + 1] = { listOf(e, "GetStock") } end
	return out
end

function Info.packer(e, full)
	local out = { lines = {} }
	local total, cap = e:Total(), e.CrateCap and e:CrateCap() or M.Int("crate_size")
	out.bar, out.barLabel = total / math.max(cap, 1), ("Caisse : %d / %d"):format(total, cap)
	if full or total > 0 then out.lines[#out.lines + 1] = { listOf(e, "GetCount") } end
	return out
end

function Info.plant(e, full)
	local out = { lines = {} }
	local fuel, cap = e:GetFuel(), M.Int("power_fuel")
	out.bar, out.barLabel = fuel / math.max(cap, 1), ("Charbon : %d / %d"):format(fuel, cap)

	local output, demand = e:GetOutput(), e:GetDemand()
	if e:Running() then
		out.lines[#out.lines + 1] = { ("Fournit %d / %d kW"):format(math.floor(math.min(demand, output * math.max(1, e:GetLoad())) + 0.5), math.floor(output + 0.5)),
			demand > output and MRP.Color.Warning or nil }
		local burn = e:GetBurn()
		out.lines[#out.lines + 1] = { burn > 0 and ("Autonomie : " .. MRP.Clock(fuel * burn)) or "Autonomie : sans limite (elle ne brûle rien à vide)" }
	else
		out.lines[#out.lines + 1] = { ("Puissance : %d kW"):format(math.floor(output + 0.5)), MRP.Color.TextMuted }
	end
	out.lines[#out.lines + 1] = { ("Machines reliées : %d"):format(e:GetMachines()) }
	out.lines[#out.lines + 1] = { ("Palier %d / %d"):format(M.PlantTier(e), M.PLANT_TIERS), MRP.Color.TextMuted }
	if full then
		if demand > output and e:Running() then
			out.lines[#out.lines + 1] = { ("Le réseau demande %d kW : les machines tournent au ralenti. Une deuxième centrale ou moins de machines en même temps."):format(math.floor(demand + 0.5)), MRP.Color.Warning }
		end
		out.lines[#out.lines + 1] = { "Les poteaux à portée de câble se relient d'eux-mêmes ; une machine dans le rayon d'un poteau relié a du courant.", MRP.Color.TextMuted }
	end
	return out
end

function Info.splitter(e)
	local out = { lines = {} }
	for i, o in ipairs(M.Ores) do
		out.lines[#out.lines + 1] = { o.name .. " : " .. (M.SplitName[e:GetRoute(i)] or "?") }
	end
	return out
end

 
 
 

local function screenFrame(e, def)
	local ang = e:LocalToWorldAngles(def.normal:Angle())
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local center = e:LocalToWorld(def.pos + def.normal * 0.15)
	local origin = center - ang:Forward() * (def.w / 2) - ang:Right() * (def.h / 2)
	return origin, ang, center
end

local machines = {}

 
 
 
 
function M.MachineInfo(e, full)
	local fn = IsValid(e) and Info[e.MRPMinerKind]
	if not fn then return nil end
	local ok, info = pcall(fn, e, full)
	if not ok or not info then return nil end
	local state, col = stateOf(e)
	return info, state, col
end

local function aimedScreen()
	local me = LocalPlayer()
	if not IsValid(me) then return nil end
	local eye, dir = me:EyePos(), me:GetAimVector()
	local reach = M.UseRange + 30
	local best, bestDef, bestT

	for _, e in ipairs(machines) do
		local def = IsValid(e) and SCREENS[e:GetClass()]
		if def and e:GetPos():DistToSqr(eye) < (reach + 80) ^ 2 then
			local _, ang, center = screenFrame(e, def)
			local n = ang:Up()
			local d = dir:Dot(n)
			if d < -0.05 then
				local t = (center - eye):Dot(n) / d
				if t > 0 and t < reach and (not bestT or t < bestT) then
					local off = eye + dir * t - center
					if math.abs(off:Dot(ang:Forward())) <= def.w / 2 + 0.5 and math.abs(off:Dot(ang:Right())) <= def.h / 2 + 0.5 then
						local tr = util.TraceLine({ start = eye, endpos = eye + dir * (t - 1), filter = me })
						if not tr.Hit or tr.Entity == e or (IsValid(tr.Entity) and tr.Entity:GetParent() == e) then
							best, bestDef, bestT = e, def, t
						end
					end
				end
			end
		end
	end
	return best, bestDef
end

timer.Create("MRP_Miner.ScreenList", 1, 0, function()
	applyAnchors()
	machines = {}
	for class in pairs(SCREENS) do
		for _, e in MRP.EachOfClass(class) do machines[#machines + 1] = e end
	end
end)

hook.Add("PostDrawOpaqueRenderables", "MRP_Miner.Screens", function(_, sky)
	if sky then return end
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local eye = me:EyePos()
	local aimed = aimedScreen()
	local C = MRP.Color

	for _, e in ipairs(machines) do
		local def = IsValid(e) and SCREENS[e:GetClass()]
		if def and e:GetPos():DistToSqr(eye) < DRAW_DIST * DRAW_DIST then
			local origin, ang, center = screenFrame(e, def)
			 
			if (eye - center):Dot(ang:Up()) > 0 then
				local W, H = def.w / SCALE, def.h / SCALE
				local label, tone = stateOf(e)
				local info = Info[def.kind](e, false)
				local hover = aimed == e

				cam.Start3D2D(origin, ang, SCALE)
					MRP.Draw.RoundedBox(0, 0, W, H, 18, C.Ink or Color(15, 15, 20))
					MRP.Draw.RoundedBox(6, 6, W - 12, H - 12, 14, MRP.Color.OverlayRaise)
					 
					 
					 
					MRP.Draw.RoundedBox(6, 6, W - 12, 72, 14, MRP.Alpha(tone, 50))
					MRP.Draw.Text(def.name, MRP.Font.BodyStrong, 20, 12, C.Paper or color_white)
					MRP.Draw.Circle(26, 55, 6, tone)
					MRP.Draw.Text(label, MRP.Font.Small, 40, 44, tone)

					local y = 92
					if info.bar then
						MRP.Draw.Text(info.barLabel or "", MRP.Font.Small, 18, y, C.Paper or color_white)
						y = y + 26
						MRP.Draw.RoundedBox(18, y, W - 36, 10, 5, MRP.Color.OverlayTrack)
						MRP.Draw.RoundedBox(18, y, (W - 36) * info.bar, 10, 5, C.Primary)
						y = y + 22
					end
					for _, l in ipairs(info.lines) do
						if y > H - 74 then break end
						local txt = l[1]
						surface.SetFont(MRP.Font.Small)
						while #txt > 4 and surface.GetTextSize(txt) > W - 36 do txt = string.sub(txt, 1, -2) end
						if txt ~= l[1] then txt = txt .. "…" end
						MRP.Draw.Text(txt, MRP.Font.Small, 18, y, l[2] or MRP.Color.OverlaySoft)
						y = y + 28
					end

					 
					local hint = (hover and "%s : ouvrir" or "%s : détails"):format(MRP.Keys.Bind("+use"))
					MRP.Draw.RoundedBox(6, H - 44, W - 12, 38, 12, hover and C.Primary or MRP.Alpha(MRP.Color.OverlayText, 18))
					MRP.Draw.Text(hint, MRP.Font.SmallStrong, W / 2, H - 25, hover and (C.TextOnBrand or color_black) or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				cam.End3D2D()
			end
		end
	end
end)

 
 
 

function M.OpenMachine(e)
	local def = IsValid(e) and SCREENS[e:GetClass()]
	if not def then return end
	if IsValid(M.MachineFrame) then M.MachineFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(def.name)
	f:SetVeil(false)
	 
	 
	local acts = M.MachineActions and M.MachineActions(def.kind) or {}
	local btnH = MRP.S(54) + MRP.S(6)
	local w = math.min(MRP.S(480), ScrW() * 0.34)
	local h = math.min(f:HeaderHeight() + f:BodyPadding() * 2 + MRP.S(260) + #acts * btnH, ScrH() - MRP.S(80))
	f:SetSize(w, h)
	f:Open()
	 
	f:SetPos(ScrW() - w - MRP.S(40), (ScrH() - h) / 2)
	M.MachineFrame = f

	local lines = vgui.Create("Panel", f.Body)
	lines:Dock(FILL)
	function lines:Paint(pw, ph)
		if not IsValid(e) then return end
		local C = MRP.Color
		local label, tone = stateOf(e)
		local info = Info[def.kind](e, true)
		local y = 0
		MRP.Draw.Circle(MRP.S(8), y + MRP.S(12), MRP.S(6), tone)
		MRP.Draw.Text(label, MRP.Font.BodyStrong, MRP.S(22), y + MRP.S(12), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		y = y + MRP.S(34)
		if info.bar then
			MRP.Draw.Text(info.barLabel or "", MRP.Font.Body, 0, y, C.Text)
			y = y + MRP.S(28)
			MRP.Draw.RoundedBox(0, y, pw, MRP.S(8), MRP.S(4), C.Sunken)
			MRP.Draw.RoundedBox(0, y, pw * info.bar, MRP.S(8), MRP.S(4), C.Primary)
			y = y + MRP.S(22)
		end
		for _, l in ipairs(info.lines) do
			for _, s in ipairs(MRP.WrapText(l[1], MRP.Font.Body, pw)) do
				MRP.Draw.Text(s, MRP.Font.Body, 0, y, l[2] or C.Text)
				y = y + MRP.S(26)
			end
		end
	end

	 
	local col = vgui.Create("Panel", f.Body)
	col:Dock(BOTTOM)
	col:SetTall(#acts * btnH)
	for _, a in ipairs(acts) do
		local b = vgui.Create("MRPButton", col)
		b:Dock(TOP)
		b:DockMargin(0, MRP.S(6), 0, 0)
		b:SetLabel(a.labelOf and a.labelOf(e) or a.label)
		if a.icon then b:SetIcon(a.icon) end
		b:SetVariant(a.tone == "success" and "primary" or "secondary")
		b.DoClick = function() if IsValid(e) and a.onUse then a.onUse(e) end end
		b.Think = function(self)
			self:SetEnabled(IsValid(e) and (not a.enabled or a.enabled(e) ~= false))
			 
			if a.labelOf and IsValid(e) then
				local l = a.labelOf(e)
				if l ~= self.mrpLabel then self.mrpLabel = l self:SetLabel(l) end
			end
		end
	end

	 
	 
	if def.kind == "hub" then
		local ROW = MRP.S(46)
		local pick = vgui.Create("Panel", f.Body)
		pick:Dock(BOTTOM)
		pick:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

		local title = vgui.Create("MRPLabel", pick)
		title:Dock(TOP)
		title:SetRole("Small")
		title:SetColor(MRP.Color.TextMuted)
		title:SetText("Choisir quoi verser")
		title:SetTall(MRP.S(24))

		local list = vgui.Create("MRPScrollPanel", pick)
		list:Dock(FILL)

		local function carried(i)
			if i == M.COAL_SLOT then return M.Bag.coal or 0 end
			return M.Bag.raw and M.Bag.raw[i] or 0
		end

		local function fill()
			if not IsValid(pick) then return end
			list:Clear()
			local n = 0
			for i = 1, M.COAL_SLOT do
				local slot = M.Slot(i)
				if slot and carried(i) > 0 then
					n = n + 1
					local row = list:Add("Panel")
					row:Dock(TOP)
					row:SetTall(ROW)
					row:DockMargin(0, 0, 0, MRP.S(6))
					function row:Paint(w, h)
						MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Surface)
						MRP.Draw.Circle(MRP.S(18), h / 2, MRP.S(6), slot.color)
						local label = i == M.COAL_SLOT and "Charbon" or (slot.name .. " brut")
						MRP.Draw.Text(("%s - %d"):format(label, carried(i)), MRP.Font.BodyStrong, MRP.S(34), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
					for _, b in ipairs({ { "Tout", "a" }, { "+1", "1" } }) do
						local btn = vgui.Create("MRPButton", row)
						btn:Dock(RIGHT)
						btn:DockMargin(MRP.S(4), MRP.S(7), MRP.S(8), MRP.S(7))
						btn:SetVariant("ghost")
						btn:SetButtonSize("sm")
						btn:SetLabel(b[1])
						btn:SizeToLabel()
						btn.DoClick = function() if IsValid(e) then M.Send(e, "ld" .. i .. b[2]) end end
					end
				end
			end
			if n == 0 then
				local empty = list:Add("MRPLabel")
				empty:Dock(TOP)
				empty:SetRole("Small")
				empty:SetColor(MRP.Color.TextMuted)
				empty:SetText("Ni minerai brut ni charbon dans votre sac.")
				empty:SetTall(MRP.S(24))
				n = 0.6
			end
			 
			pick:SetTall(MRP.S(24) + math.min(n, 4) * (ROW + MRP.S(6)))
		end
		fill()
		hook.Add("MRP_Miner.BagChanged", pick, fill)

		 
		local _, fh = f:GetSize()
		local nh = math.min(fh + MRP.S(24) + 4 * (ROW + MRP.S(6)) + MRP.S(MRP.Space.MD), ScrH() - MRP.S(80))
		f:SetTall(nh)
		f:SetPos(ScrW() - w - MRP.S(40), (ScrH() - nh) / 2)
	end

	f.Think = function()
		local me = LocalPlayer()
		if not IsValid(e) or not IsValid(me) or me:GetPos():DistToSqr(e:GetPos()) > 260 * 260 then f:Close() end
	end
end

 
hook.Add("PlayerBindPress", "MRP_Miner.Screens", function(ply, bind, pressed)
	if not pressed or not string.find(string.lower(bind), "+use", 1, true) then return end
	if M.EditorActive and M.EditorActive() then return end
	local e = aimedScreen()
	if not e then return end
	M.OpenMachine(e)
	return true
end)

 
if MRP and MRP.World then
	for class in pairs(SCREENS) do
		for _, e in ipairs(ents.FindByClass(class)) do MRP.World.Detach(e) end
	end
end

 
 
 

net.Receive("mrp_miner.Crate", function()
	local crate = net.ReadEntity()
	if not IsValid(crate) then return end
	if IsValid(M.CrateFrame) then M.CrateFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Caisse de lingots")
	f:SetVeil(false)
	f:SetSize(math.min(MRP.S(440), ScrW() * 0.3), math.min(MRP.S(480), ScrH() * 0.6))
	f:Center()
	f:Open()
	M.CrateFrame = f

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)

	 
	 
	 
	local function alive() return IsValid(crate) and crate.GetCount ~= nil and crate:GetClass() == M.Classes.crate end

	local function fill()
		if not alive() then return f:Close() end
		f:SetSubtitle(("%d / %d lingots, ils vont dans votre sac"):format(crate:Total(), crate.CrateCap and crate:CrateCap() or M.Int("crate_size")))
		list:Clear()
		for i, o in ipairs(M.Ores) do
			local n = crate:GetCount(i)
			if n > 0 then
				local row = list:Add("Panel")
				row:Dock(TOP)
				row:SetTall(MRP.S(48))
				row:DockMargin(0, 0, 0, MRP.S(6))
				function row:Paint(w, h)
					MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD, MRP.Color.Surface)
					MRP.Draw.Circle(MRP.S(18), h / 2, MRP.S(6), o.color)
					MRP.Draw.Text(("Lingots de %s - %d"):format(string.lower(o.name), alive() and crate:GetCount(i) or 0), MRP.Font.BodyStrong, MRP.S(34), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				for _, b in ipairs({ { "Tout", true }, { "+1", false } }) do
					local btn = vgui.Create("MRPButton", row)
					btn:Dock(RIGHT)
					btn:DockMargin(MRP.S(4), MRP.S(8), MRP.S(8), MRP.S(8))
					btn:SetVariant(b[2] and "primary" or "ghost")
					btn:SetButtonSize("sm")
					btn:SetLabel(b[1])
					btn:SizeToLabel()
					btn.DoClick = function()
						net.Start("mrp_miner.CrateAct")
							net.WriteEntity(crate)
							net.WriteUInt(i, 3)
							net.WriteBool(b[2])
						net.SendToServer()
						timer.Simple(0.3, function() if IsValid(f) then fill() end end)
					end
				end
			end
		end
	end
	fill()

	f.Think = function()
		local me = LocalPlayer()
		if not alive() or not IsValid(me) or me:GetPos():DistToSqr(crate:GetPos()) > 200 * 200 then f:Close() end
	end
end)

