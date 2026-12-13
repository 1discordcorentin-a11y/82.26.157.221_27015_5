-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_world.lua













 
 
 

local NEXT_SCAN = 0
local VISIBLE = {}

 
local function scan()
	local me = LocalPlayer()

	if not IsValid(me) then return end

	local range = MRP_Gang.WorldRange()
	local rangeSqr = range * range
	local eyes = EyePos()

	VISIBLE = {}

	for _, ply in ipairs(player.GetAll()) do
		 
		 
		local plate = not MRP_ID or not MRP_ID.PlateShown or MRP_ID.PlateShown(ply)

		if ply ~= me and ply:Alive() and not ply:GetNoDraw() and plate then
			local pos = ply:EyePos()

			if pos:DistToSqr(eyes) <= rangeSqr then
				local tag, color, name, mate = MRP_Gang.TagOf(ply)

				





				if tag and mate then
					VISIBLE[#VISIBLE + 1] = { ply = ply, tag = tag, color = color, text = "[" .. tag .. "]" }
				end
			end
		end
	end
end

local function paintWorldTags()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if not MRP_Gang.WorldTags() then return end

	local now = CurTime()

	 
	 
	 
	if now > NEXT_SCAN then
		NEXT_SCAN = now + 0.5
		scan()
	end

	local eyes = EyePos()
	local range = MRP_Gang.WorldRange()

	for _, entry in ipairs(VISIBLE) do
		local ply = entry.ply

		





		local plate = not MRP_ID or not MRP_ID.PlateShown or MRP_ID.PlateShown(ply)
		local aimed = IsValid(ply) and plate and MRP.World.AimedPlayer(ply, range) or 0

		if aimed > 0 then
			local head = ply:EyePos()

			head.z = head.z + 14

			 
			 
			if not hook.Run("MRP.SightBlocked", eyes, head) then
				local screen = head:ToScreen()

				if screen.visible then
					local fade = math.Clamp(1 - (eyes:Distance(head) / range), 0, 1)
					local alpha = (90 + fade * 165) * aimed

					 
					 
					 
					 
					MRP.Draw.TextShadow(entry.text, MRP.Font.HudMicro,
						screen.x, screen.y, MRP.Alpha(entry.color, alpha),
						TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, MRP.SH(1))
				end
			end
		end
	end
end

 
hook.Add("HUDPaint", "mrp_gang.WorldTags", function()
	local screen = MRP.Draw and MRP.Draw.Screen

	if screen then screen(paintWorldTags) else paintWorldTags() end
end)

 
 
 

local emblemMat

 
local seen = {}
local POP_KEY = "mrp_gang.hud"








local function paintStickers(St, state, color, name, tag, sub, asleep, left, top)
	local iconD = MRP.SH(34)
	local gap = MRP.SH(MRP.Space.SM)
	local titleFont, subFont = MRP.Font.HudTitle, MRP.Font.HudText
	local nameW, nameH = MRP.TextSize(name, titleFont)
	local _, subH = MRP.TextSize(sub, subFont)
	local textH = nameH + MRP.SH(2) + subH
	local h = math.max(iconD, textH)

	 
	if seen.name ~= name or seen.tag ~= tag or seen.sub ~= sub then
		if seen.name ~= nil then St.Mark(POP_KEY) end
		seen.name, seen.tag, seen.sub = name, tag, sub
	end

	local age = St.Since(POP_KEY)
	local icx, icy = left + iconD / 2, top + h / 2
	local wiggle = age < 0.45 and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local ip = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	if emblemMat then
		St.Circle(icx, icy, iconD / 2, color)

		local g = iconD * 0.62
		MRP.Draw.ImageFit(emblemMat, icx - g / 2, icy - g / 2, g, g, 1, MRP.Color.White)
	else
		St.Icon("shield", icx, icy, iconD, color)
	end

	St.Pop(ip)

	if age < 0.5 and MRP.Vif and MRP.Vif.Burst then
		MRP.Vif.Burst(icx, icy, age / 0.5, iconD * 0.75, color, 7)
	end

	local x = left + iconD + gap
	local y = top + (h - textH) / 2

	St.Text(name, titleFont, x, y, MRP.Color.OverlayText)

	if tag then
		local th = MRP.SH(18)
		local tagW = MRP.TextWidth(tag, MRP.Font.HudMicro) + MRP.SH(MRP.Space.XS) * 2
		local px = x + nameW + MRP.SH(MRP.Space.XS)
		local py = math.Round(y + (nameH - th) / 2)

		St.Pill(px, py, tagW, th, color)
		MRP.Draw.Text(tag, MRP.Font.HudMicro, math.Round(px + tagW / 2), math.Round(py + th / 2),
			St.InkOn(color), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	St.Text(sub, subFont, x, y + nameH + MRP.SH(2), asleep and MRP.Color.Warning or MRP.Color.OverlaySoft)

	return h
end

local function paintGangHUD()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if MRP_Gang.HUDRect then MRP_Gang.HUDRect.visible = false end

	if not MRP_Gang.ShowHUD() then return end

	local state = MRP_Gang.Mine()

	if not state then return end

	







	local top = MRP_HUD and MRP_HUD.TopLeftY and MRP_HUD.TopLeftY() or MRP.SH(12)
	local left = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(12)
	local color = MRP_Gang.Color(state.color)
	local rank = MRP_Gang.MyRank()
	local asleep = MRP_Gang.Asleep()

	local h = MRP.SH(52)
	local pad = MRP.SH(8)
	local tile = h - pad * 2
	local gap = MRP.SH(MRP.Space.SM)

	local name = state.name or ""
	local tag = state.tag and state.tag ~= "" and state.tag or nil
	local sub = asleep and "En sommeil, en uniforme" or (rank and rank.name or "Membre")

	local tagW = tag and (MRP.TextWidth(tag, MRP.Font.HudMicro) + MRP.SH(MRP.Space.XS) * 2) or 0
	local textW = math.max(MRP.TextWidth(name, MRP.Font.HudTitle) + (tag and tagW + MRP.SH(MRP.Space.XS) or 0),
		MRP.TextWidth(sub, MRP.Font.HudText))
	local w = pad + tile + gap + textW + MRP.SH(MRP.Space.MD)

	MRP_Gang.HUDRect = MRP_Gang.HUDRect or {}
	local rect = MRP_Gang.HUDRect
	rect.x, rect.y, rect.w, rect.h, rect.visible = left, top, w, h, true

	if MRP_HUD and MRP_HUD.TopLeftColumn then MRP_HUD.TopLeftColumn.gang = rect end

	 
	surface.SetAlphaMultiplier(asleep and 0.55 or 1)

	if state.emblem and state.emblem ~= "" then
		emblemMat = MRP.Image(state.emblem)
	else
		emblemMat = nil
	end

	 
	local St = MRP.Sticker

	if St and St.Pill and St.Since then
		rect.h = paintStickers(St, state, color, name, tag, sub, asleep, left, top)
		rect.w = MRP.SH(34) + gap + textW

		surface.SetAlphaMultiplier(1)
		return
	end

	local r = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(left, top, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(left, top, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	 
	local tx, ty = left + pad, top + pad

	MRP.Draw.RoundedBox(tx, ty, tile, tile, MRP.SH(MRP.Radius.MD), MRP.Alpha(color, 46))

	if emblemMat then
		MRP.Draw.ImageFit(emblemMat, tx + MRP.SH(3), ty + MRP.SH(3), tile - MRP.SH(6), tile - MRP.SH(6), 1, MRP.Color.White)
	else
		local is = MRP.SH(18)

		MRP.Icon("shield", tx + (tile - is) / 2, ty + (tile - is) / 2, is, color)
	end

	 
	local x = tx + tile + gap
	local nameH = select(2, MRP.TextSize(name, MRP.Font.HudTitle))
	local subH = select(2, MRP.TextSize(sub, MRP.Font.HudText))
	local y = top + (h - nameH - subH) / 2

	MRP.Draw.Text(name, MRP.Font.HudTitle, x, y, MRP.Color.OverlayText)

	if tag then
		local th = MRP.SH(18)
		local px = x + MRP.TextWidth(name, MRP.Font.HudTitle) + MRP.SH(MRP.Space.XS)

		MRP.Draw.RoundedBox(px, y + (nameH - th) / 2, tagW, th, MRP.SH(MRP.Radius.XS), MRP.Alpha(color, 52))
		MRP.Draw.Text(tag, MRP.Font.HudMicro, px + tagW / 2, y + nameH / 2, color,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.Text(sub, MRP.Font.HudText, x, y + nameH,
		asleep and MRP.Color.Warning or MRP.Color.OverlayMuted)

	surface.SetAlphaMultiplier(1)
end

 
hook.Add("HUDPaint", "mrp_gang.HUD", function()
	local screen = MRP.Draw and MRP.Draw.Screen

	if screen then screen(paintGangHUD) else paintGangHUD() end
end)

 
 
 

 
 
 
 
 
 
hook.Add("OnPlayerChat", "mrp_gang.Chat", function(ply, text, teamChat, isDead)
	if not MRP_Gang.ChatTag() then return end
	if not IsValid(ply) or not ply:IsPlayer() then return end

	local tag, color = MRP_Gang.TagOf(ply)

	if not tag then return end

	local parts = {}

	 
	 
	if isDead then
		parts[#parts + 1] = MRP.Color.Danger
		parts[#parts + 1] = "*MORT* "
	end

	if teamChat then
		parts[#parts + 1] = MRP.Color.Success
		parts[#parts + 1] = "(ÉQUIPE) "
	end

	parts[#parts + 1] = color
	parts[#parts + 1] = "[" .. tag .. "] "
	parts[#parts + 1] = MRP.JobColor and MRP.JobColor(ply) or MRP.Color.OverlayText
	parts[#parts + 1] = ply:Nick()
	parts[#parts + 1] = MRP.Color.OverlayText
	parts[#parts + 1] = ": " .. text

	chat.AddText(unpack(parts))

	return true
end)

 
 
 
 
 
 
 
 

 
function MRP_Gang.ChatChannelOpen()
	return MRP_Gang.ChatChannel() and MRP_Gang.Mine() ~= nil and not MRP_Gang.Asleep()
end

net.Receive("mrp_gang.Chat", function()
	local ply = net.ReadEntity()
	local text = MRP.Net.ReadString(MRP_Gang.Limits.ChatMax * 4)

	if not IsValid(ply) or not ply:IsPlayer() or text == "" then return end

	local state = MRP_Gang.Mine()
	local color = MRP_Gang.Color(state and state.color)
	local tag = state and state.tag ~= "" and state.tag or nil

	 
	if MRP_Chat and MRP_Chat.SetContext then MRP_Chat.SetContext(ply, text) end

	chat.AddText(color, "(ORGA)" .. (tag and (" [" .. tag .. "]") or "") .. " ",
		color, ply:Nick(),
		MRP.Color.OverlayText, ": " .. text)

	chat.PlaySound()
end)

 
local function declareHearing()
	if not (DarkRP and DarkRP.addChatReceiver) then return end

	DarkRP.addChatReceiver("/" .. MRP_Gang.ChatCommand, "parler à votre organisation", function(ply)
		return MRP_Gang.ChatChannelOpen() and MRP_Gang.IsMate(ply)
	end)
end

hook.Add("InitPostEntity", "mrp_gang.ChatHear", function()
	declareHearing()
end)

 
 
hook.Add("DarkRPFinishedLoading", "mrp_gang.ChatHear", function()
	timer.Simple(0, declareHearing)
end)

if IsValid(LocalPlayer()) then declareHearing() end

 
hook.Add("MRP_Chat.ModeAvailable", "mrp_gang.Chat", function(mode)
	if mode.command == MRP_Gang.ChatCommand and not MRP_Gang.ChatChannelOpen() then return false end
end)

