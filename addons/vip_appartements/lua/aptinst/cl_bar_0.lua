-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_bar.lua














local C = AptInst.Config
local UI = AptInst.UI
local send = AptInst.Send

 
MRP.IconImage("cocktail", MRP.IconFile("cocktail", "apt_cocktail.png"))
MRP.IconImage("trophy", MRP.IconFile("trophy", "apt_trophy.png"))

 
local PLATE_DIST = { bar = 260, trophy = 320 }
local plated = {}
local nextScan = 0

hook.Add("Think", "AptInst.DecoPlates", function()
	if RealTime() >= nextScan then
		nextScan = RealTime() + 1
		plated = {}
		if LocalPlayer():GetNW2Int("AptInstID", 0) ~= 0 then
			for _, e in ipairs(ents.FindByClass("prop_dynamic")) do
				local kind = e:GetNW2String("AptDecoKind", "")
				if kind ~= "" then
					plated[#plated + 1] = e
					if not MRP.World.Get(e) then
						if kind == "bar" then
							MRP.World.Attach(e, { icon = "cocktail", title = "Bar", offset = 14, maxDist = PLATE_DIST.bar,
								update = function(pl) pl.subtitle = ("[%s] Se servir un verre"):format(MRP.World.UseKey()) end })
						else
							MRP.World.Attach(e, { icon = "trophy", title = "Tableau de chasse", offset = 26, maxDist = PLATE_DIST.trophy,
								update = function(pl, ent) pl.subtitle = ent:GetNW2String("AptTrophyText", "") end })
						end
						MRP.World.Get(e).aptKind = kind
					end
				end
			end
		end
	end

	 
	if #plated == 0 then return end
	local eye = EyePos()
	for _, e in ipairs(plated) do
		local plate = IsValid(e) and MRP.World.Get(e)
		if plate then
			local seen = AptInst.SeenPoint(eye, e:GetPos() + Vector(0, 0, 20))
			plate.maxDist = seen and PLATE_DIST[plate.aptKind or "bar"] or 0.01
		end
	end
end)

hook.Add("EntityRemoved", "AptInst.DecoPlates", function(e)
	if e:GetClass() == "prop_dynamic" and MRP.World.Get(e) and e:GetNW2String("AptDecoKind", "") ~= "" then
		MRP.World.Detach(e)
	end
end)

 
local frame

local function card(column, d, state)
	local c = column:Add("MRPPanel")
	c:SetVariant("surface")
	c:SetRadius(MRP.Radius.MD)
	c:SetTall(MRP.S(104))

	local desc = vgui.Create("MRPLabel", c)
	desc:SetRole("Small")
	desc:SetColor(MRP.Color.TextMuted)
	desc:SetWrap(true)
	desc:SetText(d.desc)

	local drink = vgui.Create("MRPButton", c)
	drink:SetButtonSize("sm")
	drink:SetVariant("primary")
	drink:SetLabel("Prendre")
	drink:SetIcon("cocktail")
	drink:SizeToLabel()
	drink:SetEnabled(state.drinkIn <= 0)
	drink.DoClick = function()
		send("bar_drink", { id = d.id })
		if IsValid(frame) then frame:Close() end
	end

	local round = vgui.Create("MRPButton", c)
	round:SetButtonSize("sm")
	round:SetVariant("secondary")
	round:SetLabel("Offrir une tournée")
	round:SetIcon("users")
	round:SizeToLabel()
	round:SetEnabled(state.roundIn <= 0)
	round.DoClick = function()
		send("bar_drink", { id = d.id, round = true })
		if IsValid(frame) then frame:Close() end
	end

	c.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local gap = MRP.S(MRP.Space.XS)
		local right = math.max(drink:GetWide(), round:GetWide())
		local top = pad + MRP.S(26)
		desc:SetPos(pad + MRP.S(30), top)
		desc:SetSize(w - pad * 3 - MRP.S(30) - right, h - top - pad)
		drink:SetPos(w - pad - drink:GetWide(), h / 2 - drink:GetTall() - gap / 2)
		round:SetPos(w - pad - round:GetWide(), h / 2 + gap / 2)
	end

	c.PaintOver = function(_, w)
		local pad = MRP.S(MRP.Space.MD)
		local s = MRP.S(22)
		 
		MRP.Icon("cocktail", pad, pad, s, d.tint)
		MRP.Draw.Text(d.name, MRP.Font.BodyStrong, pad + MRP.S(30), pad + s / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function open(state)
	if IsValid(frame) then frame:Close() end
	frame = vgui.Create("MRPFrame")
	frame:SetIcon("cocktail")
	frame:SetTitle("Bar")
	frame:SetSubtitle("Servez-vous, ou offrez une tournée à tout l'appartement")
	frame:SetResponsiveSize(0.4, 0.66, 600, 520, 820, 780)

	local column = UI.scroller(frame.Body)
	for _, d in ipairs(C.Drinks) do card(column, d, state) end
	if state.drinkIn > 0 then
		UI.hint(column, ("Votre verre n'est pas fini : encore %d s."):format(state.drinkIn))
	end
	if state.roundIn > 0 then
		UI.hint(column, ("Prochaine tournée possible dans %d s."):format(state.roundIn))
	end
	UI.hint(column, "Offert par la maison. Le verre arrive en main : clic gauche pour boire, clic droit pour trinquer. Une tournée sert tous ceux qui sont dans l'appartement.", MRP.Color.TextSoft)
	frame:Open()
end

net.Receive("AptInst.Bar", function()
	local data = MRP.Net.ReadTable()
	if istable(data) then
		open({ drinkIn = tonumber(data.drinkIn) or 0, roundIn = tonumber(data.roundIn) or 0 })
	end
end)

hook.Add("AptInst.ShellChanged", "AptInst.Bar", function()
	if IsValid(frame) then frame:Close() end
end)

 





local MAX, DECAY = 4, 45
local level, tint, lastDrop = 0, Vector(1, 1, 1), 0

 
net.Receive("AptInst.Drink", function()
	local id, amount = net.ReadString(), net.ReadFloat()
	local def
	for _, d in ipairs(C.Drinks) do if d.id == id then def = d end end
	if not def then return end
	local c = Vector(def.tint.r, def.tint.g, def.tint.b) / 255
	tint = level <= 0 and c or LerpVector(0.35, tint, c)
	level = math.min(MAX, level + math.Clamp(amount, 0, 2))
	lastDrop = CurTime()
end)

hook.Add("RenderScreenspaceEffects", "AptInst.Drink", function()
	if level <= 0 then return end
	local now = CurTime()
	if now - lastDrop >= DECAY then
		level, lastDrop = math.max(level - 1, 0), now
		if level <= 0 then return end
	end
	 
	if LocalPlayer():GetNW2Int("AptInstID", 0) == 0 then return end
	local k = level / MAX
	local wave = 0.5 + 0.5 * math.sin(now * 0.9)
	DrawColorModify({
		["$pp_colour_addr"] = tint.x * 0.035 * k,
		["$pp_colour_addg"] = tint.y * 0.035 * k,
		["$pp_colour_addb"] = tint.z * 0.035 * k,
		["$pp_colour_brightness"] = 0,
		["$pp_colour_contrast"] = 1 + 0.04 * k,
		["$pp_colour_colour"] = 1 + 0.25 * k,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
	if level >= 2 then
		DrawMotionBlur(0.25 + 0.1 * wave, 0.35 * k, 0.01)
	end
end)

