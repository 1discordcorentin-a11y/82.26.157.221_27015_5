-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_zones.lua
















local Pages = MRP_Gang.Pages

MRP_Gang.ZoneList = {}

net.Receive("mrp_gang.Zones", function()
	local zones = MRP.Net.ReadTable(60000)

	if not istable(zones) then return end

	table.sort(zones, function(a, b) return (a.name or "") < (b.name or "") end)

	MRP_Gang.ZoneList = zones
	MRP_Gang.ZoneStamp = CurTime()
end)

 
 
 
function MRP_Gang.ZoneLeft(value)
	if not value then return 0 end

	return math.max(0, value - (CurTime() - (MRP_Gang.ZoneStamp or CurTime())))
end

 
local function clock(seconds)
	seconds = math.ceil(seconds)

	return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

 
 
 
 
function MRP_Gang.CanRaid(zone)
	local mine = MRP_Gang.Mine()

	if not zone or not mine or not MRP_Gang.Can("TERRITORY") then return false end
	if zone.raid or zone.owner == mine.id then return false end
	if MRP_Gang.ZoneLeft(zone.shieldLeft) > 0 then return false end
	if zone.blocked and MRP_Gang.ZoneLeft(zone.blocked[mine.id]) > 0 then return false end

	return true
end

 
function MRP_Gang.LaunchRaid()
	MRP_Gang.Send("raid")
end

 
local function raidLabel(zone)
	if zone.contested then return "Défendu" end
	if (zone.short or 0) > 0 then return "Trop peu d'attaquants" end

	return ("Prise %d %%"):format(math.floor((zone.progress or 0) * 100))
end

 
function MRP_Gang.ZoneAt(pos)
	for _, zone in ipairs(MRP_Gang.ZoneList) do
		if zone.pos and pos:DistToSqr(zone.pos) <= zone.radius * zone.radius then
			return zone
		end
	end

	return nil
end

 
local function zoneColor(zone)
	if zone.owner and zone.owner > 0 and zone.ownerColor then
		return MRP_Gang.Color(zone.ownerColor)
	end

	return MRP.Color.TextSoft
end

 
 
 

hook.Add("HUDPaint", "mrp_gang.ZonePlates", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if #MRP_Gang.ZoneList == 0 then return end

	local eyes = EyePos()

	for _, zone in ipairs(MRP_Gang.ZoneList) do
		if zone.pos then
			local head = Vector(zone.pos.x, zone.pos.y, zone.pos.z + 90)
			local dist = eyes:Distance(head)

			 
			 
			 
			local range = zone.radius + 900

			if dist <= range then
				local screen = head:ToScreen()

				if screen.visible then
					local fade = math.Clamp(1 - (dist / range), 0, 1)
					local alpha = math.Clamp(0.35 + fade, 0, 1)

					local opts = {
						title = zone.name,
						icon = "shield",
						subtitle = zone.ownerName
							and ("[%s] %s"):format(zone.ownerTag, zone.ownerName)
							or "Territoire libre",
						tone = zone.raid and "danger"
							or (zone.owner > 0 and "info" or "default"),
					}

					if zone.raid then
						opts.progress = math.max(zone.progress or 0, 0.001)
						opts.progressLabel = raidLabel(zone)
					end

					local w = MRP.World.PlateWidth(opts)

					MRP.World.DrawPlate(screen.x - w / 2, screen.y, opts, alpha)
				end
			end
		end
	end
end)

 
 
 
 
 
 
local function bannerPos(w, h)
	if MRP_HUD and MRP_HUD.Slot then return MRP_HUD.Slot("territoire", 40, w, h) end

	return (ScrW() - w) / 2, MRP.SH(18)
end








local banner = MRP_Gang.Banner or { a = 0, at = 0, prog = 0 }
MRP_Gang.Banner = banner

local function paintBanner()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	 
	if not MRP_Gang.RaidMin then return end

	local me = LocalPlayer()

	if not IsValid(me) then return end

	local zone = MRP_Gang.ZoneAt(me:GetPos())

	if zone then
		local key = zone.id or zone.name

		if banner.key ~= key then
			banner.key, banner.at, banner.prog = key, RealTime(), zone.progress or 0
		end

		 
		if zone.raid and not banner.raid and MRP_HUD and MRP_HUD.Mark then MRP_HUD.Mark("gang.raid") end

		banner.raid = zone.raid
		banner.zone = zone
	end

	banner.a = MRP.Approach(banner.a, zone and 1 or 0, MRP.Speed.Base)

	if banner.a < 0.01 then
		banner.zone, banner.key, banner.raid = nil, nil, nil
		return
	end

	 
	zone = zone or banner.zone
	if not zone then return end

	 
	 
	local w = MRP.SH(237)
	local h = MRP.SH(40)
	local x, y = bannerPos(w, h)
	local color = zoneColor(zone)
	local r = MRP.SH(MRP.Radius.MD)

	 
	local ease = MRP.Ease.OutCubic(banner.a)
	local enter = math.Clamp((RealTime() - banner.at) / 0.35, 0, 1)
	local pop = MRP.Vif and (0.75 + 0.25 * MRP.Vif.Ease.pop(enter)) or 1
	local raidAge = MRP_HUD and MRP_HUD.Since and MRP_HUD.Since("gang.raid") or 99
	local shake = raidAge < 0.4 and math.sin(raidAge * 60) * MRP.SH(4) * (1 - raidAge / 0.4) or 0

	x = x + (1 - ease) * MRP.SH(28)

	local pushed = MRP_HUD and MRP_HUD.PushAt and MRP_HUD.PushAt(x + w, y + h / 2, pop, 0, shake, 0)
	local baseAlpha = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(baseAlpha * banner.a)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Alpha(MRP.Color.OverlayBg, 235))
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.EdgeBar(x, y, w, h, r, MRP.SH(3), color, "left")

	local pad = MRP.SH(8)

	MRP.Draw.Text(zone.name, MRP.Font.HudTitle, x + pad + MRP.SH(3), y + MRP.SH(5),
		MRP.Color.OverlayText)

	local status, alert

	if zone.raid then
		alert = true
		status = zone.contested and "Prise bloquée par la défense"
			or (zone.short or 0) > 0 and ("Il faut %d attaquants armés (%d s)")
				:format(MRP_Gang.RaidMin(), math.max(0, MRP_Gang.RaidGrace() - zone.short))
			or ("Prise par [%s]"):format(zone.claimerTag or "?")
	else
		status = zone.ownerName and ("Tenu par [%s] %s"):format(zone.ownerTag, zone.ownerName)
			or "Territoire libre"
	end

	MRP.Draw.Text(status, MRP.Font.HudText, x + pad + MRP.SH(3), y + MRP.SH(22),
		alert and MRP.Color.Danger or MRP.Color.OverlayMuted)

	 
	 
	 
	local corner

	if zone.raid then
		corner = clock(MRP_Gang.ZoneLeft(zone.raidLeft))
	elseif MRP_Gang.ZoneLeft(zone.shieldLeft) > 0 then
		corner = "Protégé " .. clock(MRP_Gang.ZoneLeft(zone.shieldLeft))
	elseif MRP_Gang.CanRaid(zone) then
		corner = MRP.Keys.Bind("+menu_context") .. " : lancer une prise"
	end

	if corner then
		MRP.Draw.Text(corner, MRP.Font.HudMicro, x + w - pad, y + MRP.SH(6),
			MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	end

	 
	 
	if zone.raid then
		local barW = MRP.SH(89)
		local barH = MRP.SH(4)
		local barX = x + w - barW - pad
		local barY = y + h - MRP.SH(12)

		banner.prog = MRP.Approach(banner.prog, zone.progress or 0, MRP.Speed.Base)

		MRP.Draw.RoundedBox(barX, barY, barW, barH, barH / 2,
			MRP.Alpha(MRP.Color.OverlayTrack, 220))
		MRP.Draw.RoundedBox(barX, barY, math.max(barH, barW * banner.prog), barH, barH / 2,
			zone.contested and MRP.Color.Danger or color)

		MRP.Draw.Text(zone.contested and "Bloquée"
			or ("%d %%"):format(math.floor(zone.progress * 100)),
			MRP.Font.HudMicro, barX + barW, barY - MRP.SH(13),
			MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	end
	surface.SetAlphaMultiplier(baseAlpha)

	if pushed then MRP_HUD.PopAt(pushed) end
end

hook.Add("HUDPaint", "mrp_gang.ZoneBanner", function()
	local screen = MRP.Draw and MRP.Draw.Screen

	if screen then screen(paintBanner) else paintBanner() end
end)







local function provideRaid()
	if not (MRP_Context and MRP_Context.Provide) then return end

	MRP_Context.Provide("mrp_gang.raid", {
		label = "Lancer une prise", icon = "flag", order = 30,
		canSee = function(ply)
			return IsValid(ply) and ply:Alive() and MRP_Gang.CanRaid(MRP_Gang.ZoneAt(ply:GetPos()))
		end,
		run = MRP_Gang.LaunchRaid,
	})
end

provideRaid()
hook.Add("Initialize", "mrp_gang.RaidContext", function() timer.Simple(0, provideRaid) end)

 
 
 

function Pages.zones(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	local zones = MRP_Gang.ZoneList
	local mine = 0

	for _, zone in ipairs(zones) do
		if zone.owner == state.id then mine = mine + 1 end
	end

	if #zones == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("pin")
		empty:SetTitle("Aucun territoire sur cette carte")
		empty:SetDescription("L'administration n'en a pas encore posé. Rien à " ..
			"conquérir pour l'instant.")

		return
	end

	local head = column:Add("MRPPanel")
	head:SetVariant("surface")
	head:SetTall(MRP.S(70))
	head.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.SM)
		 
		local max = tonumber(state.maxZones) or MRP_Gang.MaxZones()

		MRP.Icon("pin", pad, pad, MRP.S(20), MRP.Color.TextSoft)
		draw.SimpleText(MRP.Upper("Vos territoires"), MRP.Font.Caption,
			pad + MRP.S(28), pad + MRP.S(3), MRP.Color.TextSoft)
		draw.SimpleText(max > 0 and ("%d / %d"):format(mine, max) or tostring(mine),
			MRP.Font.H3, pad, h - pad - MRP.S(26), MRP.Color.Text)

		local income = 0

		for _, zone in ipairs(zones) do
			if zone.owner == state.id then income = income + (zone.income or 0) end
		end

		draw.SimpleText(("%s toutes les %s"):format(MRP.Money(income),
			MRP.FormatDuration(MRP_Gang.IncomePeriod())),
			MRP.Font.Small, w - MRP.S(MRP.Space.SM), h - MRP.S(MRP.Space.SM) - MRP.S(16),
			MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	end

	 
	 
	local here = IsValid(LocalPlayer()) and MRP_Gang.ZoneAt(LocalPlayer():GetPos())

	if here and MRP_Gang.CanRaid(here) then
		local launch = column:Add("MRPButton")
		launch:SetVariant("primary")
		launch:SetIcon("flag")
		launch:SetLabel(("Lancer la prise de %s"):format(here.name))
		launch:SetButtonSize("lg")
		launch.DoClick = function()
			MRP.Confirm(("Lancer la prise de %s ?"):format(here.name),
				("Il faut %d membres armés sur place, hors des bâtiments. %s"):format(
					MRP_Gang.RaidMin(), here.ownerName
						and ("[%s] %s sera prévenu tout de suite."):format(here.ownerTag, here.ownerName)
						or "Le territoire est libre."),
				MRP_Gang.LaunchRaid, { confirmLabel = "Lancer la prise" })
		end
	end

	for _, zone in ipairs(zones) do
		local owned = zone.owner == state.id
		local row = column:Add("MRPListItem")
		row:SetTall(MRP.S(58))
		row:SetIcon(owned and "star" or "pin")
		row:SetLabel(zone.name)
		row:SetCursor("arrow")

		if zone.raid then
			row:SetMeta(zone.claimer == state.id and "prise en cours"
				or owned and "attaqué" or "prise en cours")
			row:SetMetaColor(MRP.Color.Danger)
		elseif owned then
			row:SetMeta("à vous")
			row:SetMetaColor(MRP.Color.Success)
		elseif zone.ownerName then
			row:SetMeta("[" .. zone.ownerTag .. "]")
			row:SetMetaColor(MRP_Gang.Color(zone.ownerColor))
		else
			row:SetMeta("libre")
		end
	end

	local help = column:Add("MRPLabel")
	help:SetRole("Small")
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetColor(MRP.Color.TextMuted)
	help:SetText(("Une prise se lance sur place, depuis la roue (" .. MRP.Keys.Bind("+menu_context") .. ") ou ce menu, " ..
		"par un rang qui en a le droit. Il faut %d membres armés sur le territoire, " ..
		"hors des bâtiments ; venir à plus accélère. Les défenseurs armés présents " ..
		"bloquent la prise et suspendent le revenu. Moins de %d attaquants pendant " ..
		"%d s, plus aucun attaquant debout, ou %s sans aboutir : la prise échoue. " ..
		"Les vôtres versent au coffre tant qu'au moins un membre est connecté.")
		:format(MRP_Gang.RaidMin(), MRP_Gang.RaidMin(), MRP_Gang.RaidGrace(),
			MRP.FormatDuration(MRP_Gang.RaidMaxTime())))
end

 
 
 

local function sendEdit(id, field, value)
	net.Start("mrp_gang.Zone")
		net.WriteUInt(id, 32)
		MRP.Net.WriteString(field, 16)
		MRP.Net.WriteString(tostring(value), 64)
	net.SendToServer()
end

function MRP_Gang.ZoneEditor()
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Territoires")
	frame:SetSubtitle(("Carte %s : posés dans l'éditeur de pose (%s)"):format(game.GetMap(), MRP.Keys.Of("mrp_pose")))
	frame:SetResponsiveSize(0.46, 0.62, 560, 420, 900, 760)
	frame:Open()

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	if #MRP_Gang.ZoneList == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("pin")
		empty:SetTitle("Aucune zone sur cette carte")
		empty:SetDescription("Posez-les dans l'éditeur de pose (" .. MRP.Keys.Of("mrp_pose") .. ", onglet Organisations) : " ..
			"poser un territoire est un geste de terrain, aucun formulaire ne " ..
			"remplace le fait d'être sur place.")

		return
	end

	for _, zone in ipairs(MRP_Gang.ZoneList) do
		local card = column:Add("MRPCategory")
		card:SetTitle(zone.name)
		card:SetCount(zone.owner > 0 and 1 or 0)

		local body = card:Add("MRPColumn")
		body:SetGap(MRP.Space.XS)

		local function field(label, key, value, suffix)
			local row = body:Add("MRPRow")
			row:SetAlign("between")

			local name = row:Add("MRPLabel")
			name:SetRole("Small")
			name:SetText(label)
			name:SizeToContentsX()

			local button = row:Add("MRPButton")
			button:SetVariant("secondary")
			button:SetButtonSize("sm")
			button:SetLabel(tostring(value) .. (suffix or ""))
			button:SizeToLabel(MRP.Space.MD)
			button.DoClick = function()
				MRP.Prompt(zone.name, label, function(entry)
					sendEdit(zone.id, key, entry)
					frame:Close()

					timer.Simple(0.4, MRP_Gang.ZoneEditor)
				end, {
					numeric = key ~= "name",
					default = value,
					confirmLabel = "Enregistrer",
				})
			end
		end

		field("Nom", "name", zone.name)
		field("Rayon", "radius", zone.radius, " u")
		field("Revenu", "income", zone.income, " $")
		field("Capture", "capture", zone.capture, " s")

		local where = body:Add("MRPLabel")
		where:SetRole("Small")
		where:SetColor(MRP.Color.TextSoft)
		where:SetText(zone.ownerName
			and ("Tenu par %s depuis %s"):format(zone.ownerName,
				os.date("%d/%m à %H:%M", zone.since))
			or "Territoire libre")
	end
end

concommand.Add("mrp_gang_zones", function()
	MRP_Gang.ZoneEditor()
end)

