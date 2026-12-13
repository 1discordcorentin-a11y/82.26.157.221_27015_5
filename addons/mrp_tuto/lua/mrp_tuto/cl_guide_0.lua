-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/cl_guide.lua























MRP_Tuto = MRP_Tuto or {}

local CFG = MRP_Tuto.Config

local cvOpen = CreateClientConVar("mrp_tuto_guide_open", "1", true, false,
	"Carte du parcours guidé dépliée")

 
 
 

 
MRP_Tuto.GuideState = MRP_Tuto.GuideState or nil
MRP_Tuto.GuideDone = MRP_Tuto.GuideDone or {}

local motion = {}

 
function MRP_Tuto.CurrentGuide()
	local state = MRP_Tuto.GuideState

	if not state then return nil end

	local entry = MRP_Tuto.Get(state.job)
	local guide = entry and MRP_Tuto.FindGuide(entry, state.guide)
	local step = guide and guide.steps[state.step]

	if not step then return nil end

	return step, guide, state
end

 
function MRP_Tuto.GuideFinished(job, id)
	return MRP_Tuto.GuideDone[job .. ":" .. id] == true
end

 
function MRP_Tuto.StartGuide(job, id)
	net.Start("mrp_tuto.GuideStart")
		net.WriteString(job)
		net.WriteString(id)
	net.SendToServer()
end

net.Receive("mrp_tuto.Guide", function()
	local job = net.ReadString()
	local id = net.ReadString()
	local step = net.ReadUInt(8)
	local finished = net.ReadBool()
	local done = net.ReadBool()
	local pos = net.ReadBool() and net.ReadVector() or nil
	local entIndex = net.ReadUInt(16)

	local before = MRP_Tuto.GuideState

	 
	 
	if done and before and not finished then
		local entry = MRP_Tuto.Get(before.job)
		local guide = entry and MRP_Tuto.FindGuide(entry, before.guide)
		local old = guide and guide.steps[before.step]

		MRP.Notify("Étape réussie" .. (old and old.title ~= "" and (" : " .. old.title) or "") .. ".", "success")
	end

	if finished and before then
		local entry = MRP_Tuto.Get(before.job)
		local guide = entry and MRP_Tuto.FindGuide(entry, before.guide)

		MRP.Notify("Parcours terminé : " .. (guide and guide.title or "bravo") .. ".", "success")
	end

	if job == "" or step == 0 then
		MRP_Tuto.GuideState = nil

		return
	end

	local same = before and before.job == job and before.guide == id and before.step == step

	MRP_Tuto.GuideState = {
		job = job, guide = id, step = step, pos = pos, ent = entIndex,
		since = same and before.since or RealTime(),
		reported = same and before.reported or nil,
		 
		flash = done and RealTime() + 1.6 or (same and before.flash or nil),
	}

	 
	 
	if not same and not cvOpen:GetBool() then RunConsoleCommand("mrp_tuto_guide_open", "1") end
end)

net.Receive("mrp_tuto.GuideDone", function()
	local done = {}

	for _ = 1, net.ReadUInt(8) do done[net.ReadString()] = true end

	MRP_Tuto.GuideDone = done
end)

local function send(name, verb)
	net.Start(name)

	if verb then net.WriteString(verb) end

	net.SendToServer()
end

 
 
 
 
 
 

local lastHealth, hurtUntil = nil, 0

local function quiet()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return true end
	if not GetConVar("cl_drawhud"):GetBool() then return true end
	if MRP.Overlay and MRP.Overlay.Active() then return true end

	local health = ply:Health()

	if lastHealth and health < lastHealth then hurtUntil = RealTime() + 8 end

	lastHealth = health

	if hurtUntil > RealTime() then return true end
	if ply.getDarkRPVar and ply:getDarkRPVar("wanted") then return true end

	local vehicle = ply:GetVehicle()

	if IsValid(vehicle) then
		local base = IsValid(vehicle:GetParent()) and vehicle:GetParent() or vehicle

		if base:GetVelocity():Length() > 350 then return true end
	end

	return false
end

 
 
 

local cache = { at = 0 }

 
 
 
local function targetPos(step, state)
	if not step.target or step.target.kind == "f4" then return nil end

	if cache.at > RealTime() and cache.step == step then return cache.pos end

	local pos

	 
	 
	 
	 
	local chosen = state.ent and state.ent > 0 and Entity(state.ent)

	if IsValid(chosen) then
		pos = chosen:GetPos() + Vector(0, 0, chosen:OBBMaxs().z)
	elseif not state.pos and step.target.kind ~= "vendor" then
		local _
		_, pos = MRP_Tuto.FindTarget(LocalPlayer(), step.target)
	end

	cache.at = RealTime() + 0.25
	cache.step = step
	cache.pos = pos or state.pos

	return cache.pos
end

local function metres(units)
	local m = units * 0.01905

	if m >= 1000 then return (string.gsub(("%.1f km"):format(m / 1000), "%.", ",")) end

	return ("%d m"):format(math.max(1, math.Round(m)))
end

 
 
 
 
 
 
 
 

local anchors, anchorsAt = {}, 0

local function visibleRect(panel)
	local x, y = panel:LocalToScreen(0, 0)
	local w, h = panel:GetSize()
	local x2, y2 = x + w, y + h

	 
	 
	local parent = panel:GetParent()

	while IsValid(parent) and parent ~= vgui.GetWorldPanel() do
		if not parent:IsVisible() then return nil end

		local px, py = parent:LocalToScreen(0, 0)
		local pw, ph = parent:GetSize()

		x, y = math.max(x, px), math.max(y, py)
		x2, y2 = math.min(x2, px + pw), math.min(y2, py + ph)

		parent = parent:GetParent()
	end

	if x2 - x < 4 or y2 - y < 4 then return nil end

	return x, y, x2 - x, y2 - y
end

local function scan(panel, depth, out)
	if depth > 30 or not panel:IsVisible() then return end

	local name = panel.MRPGuide
	local px, py, pw, ph

	if isstring(name) and not out[name] then
		px, py, pw, ph = visibleRect(panel)

		if px then out[name] = { x = px, y = py, w = pw, h = ph } end
	end

	 
	 
	if isfunction(panel.MRPGuideRects) then
		if not px then px, py, pw, ph = visibleRect(panel) end

		local rects = px and panel:MRPGuideRects()

		if rects then
			local ox, oy = panel:LocalToScreen(0, 0)

			for key, r in pairs(rects) do
				local x, y = math.max(ox + r.x, px), math.max(oy + r.y, py)
				local x2, y2 = math.min(ox + r.x + r.w, px + pw), math.min(oy + r.y + r.h, py + ph)

				if not out[key] and x2 - x >= 4 and y2 - y >= 4 then
					out[key] = { x = x, y = y, w = x2 - x, h = y2 - y }
				end
			end
		end
	end

	for _, child in ipairs(panel:GetChildren()) do scan(child, depth + 1, out) end
end

local function findAnchors()
	if anchorsAt > RealTime() then return anchors end

	anchorsAt = RealTime() + 0.2
	anchors = {}

	for _, root in ipairs(vgui.GetWorldPanel():GetChildren()) do scan(root, 0, anchors) end

	return anchors
end

 
 
local function tabLabel(id)
	local defs = MRP_F4 and MRP_F4.SortedTabs and MRP_F4.SortedTabs(LocalPlayer()) or {}

	for _, def in ipairs(defs) do
		if def.id == id then return def.label end
	end

	return nil
end

 
local function sectionLabel(id)
	local def = id and MRP_F4 and MRP_F4.ShopSection and MRP_F4.ShopSection(id)

	return def and def.label or nil
end

 
 
 
 
 
 
 
 
 
 
local function f4Chain(value)
	local kind, rest = string.match(value, "^(%a+):(.+)$")

	local function tab(id)
		local label = tabLabel(id)

		return {
			{ "f4.tab:" .. id, label and ("Onglet " .. label) or "Cet onglet" },
			{ "f4.tabs", label and ("Onglet " .. label) or nil },
		}
	end

	local chain

	if kind == "tab" then
		chain = { { "f4.page:" .. rest, nil, true } }

		for _, c in ipairs(tab(rest)) do chain[#chain + 1] = c end
	elseif kind == "job" then
		chain = {
			{ "f4.take:" .. rest, "Ici", true },
			{ "f4.job:" .. rest, "Ici", true },
		}

		for _, c in ipairs(tab("jobs")) do chain[#chain + 1] = c end
	else
		local section = string.match(value, "^([%w_]+):")
		local label = sectionLabel(section)

		chain = {
			{ "f4.buy:" .. value, "Ici", true },
			{ "f4.item:" .. value, "Ici", true },
			{ "f4.section:" .. tostring(section), label and ("Rayon " .. label) or nil },
		}

		for _, c in ipairs(tab("shop")) do chain[#chain + 1] = c end
	end

	return chain
end

 
 
 
 
local function f4Hint(step)
	local found = findAnchors()
	local value = step.target.value or ""

	if not found.f4 then return nil, nil, false end
	if value == "" then return found.f4, "Ici", true end

	for _, c in ipairs(f4Chain(value)) do
		local rect = found[c[1]]

		if rect then
			 
			if c[3] and not c[2] then return nil, nil, true end

			return rect, c[2], c[3] == true
		end
	end

	return nil, nil, false
end

 
 
 

local CARD_W = 236

local function stepLines(step, width)
	if not step.text or step.text == "" then return {} end

	local lines = MRP.WrapText(step.text, MRP.Font.HudText, width)

	while #lines > 3 do table.remove(lines) end

	return lines
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function toggleCard()
	RunConsoleCommand("mrp_tuto_guide_open", cvOpen:GetBool() and "0" or "1")
end

local function stopGuide()
	MRP.Confirm("Arrêter le guide",
		"Vous pourrez le reprendre plus tard avec /" .. (CFG.GuideCommands or { "guide" })[1] .. ".",
		function() send("mrp_tuto.GuideStop") end)
end

 
local function doneLabel(guide, state)
	return state.step >= #guide.steps and "Terminer" or "C'est fait"
end

local function primary()
	local step, guide, state = MRP_Tuto.CurrentGuide()

	if not step then return end

	if step.verb == "tuto.manual" then return send("mrp_tuto.GuideReport", "tuto.manual") end

	toggleCard()
end

local function pills()
	local step, guide, state = MRP_Tuto.CurrentGuide()

	if not step then return {} end

	local out = {}

	if step.verb == "tuto.manual" then
		out[#out + 1] = { label = doneLabel(guide, state), icon = "check",
			run = function() send("mrp_tuto.GuideReport", "tuto.manual") end }
	end

	 
	 
	if not (step.verb == "tuto.manual" and state.step >= #guide.steps) then
		out[#out + 1] = { label = "Passer l'étape", icon = "chevronright",
			run = function() send("mrp_tuto.GuideSkip") end }
	end

	out[#out + 1] = { label = cvOpen:GetBool() and "Masquer" or "Afficher", icon = "eye", run = toggleCard }
	out[#out + 1] = { label = "Arrêter", icon = "close", run = stopGuide }

	return out
end

local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_tuto.guide", {
		label = "Guide",
		icon = "flag",
		order = 5,
		canSee = function() return MRP_Tuto.CurrentGuide() ~= nil end,
		run = primary,
		pills = pills,
	})
end

 
hook.Add("Initialize", "MRP_Tuto.Context", function() timer.Simple(0, provide) end)
provide()

 
 
 
 
 
 
 
 
local function hintOf(step, guide, state)
	if step.verb == "tuto.manual" then
		return "Touche " .. MRP.Keys.Bind("+menu_context") .. ", puis « Guide » : " .. string.lower(doneLabel(guide, state)), true
	end

	if RealTime() - state.since < 15 then
		return "Touche " .. MRP.Keys.Bind("+menu_context") .. ", puis « Guide » : passer, masquer", false
	end

	return nil
end

local CARD = {}

function CARD:Init()
	 
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	 
	 
	 
	self:SetPaintedManually(true)
end

 
 
 
function CARD:Layout(step, guide, state)
	local pad = MRP.SH(9)
	local w = MRP.SH(CARD_W)
	local inner = w - pad * 2
	local open = cvOpen:GetBool()
	local h

	if open then
		self.m_lines = stepLines(step, inner)

		h = pad + MRP.SH(14) + MRP.SH(17) + #self.m_lines * MRP.SH(14) + pad

		if hintOf(step, guide, state) then h = h + MRP.SH(MRP.Sticker and 20 or 14) end
	else
		self.m_lines = {}

		h = MRP.SH(30)
		w = MRP.SH(170)
	end

	self:SetPos(ScrW() - w - MRP.SH(18), math.Round(ScrH() * 0.56))
	self:SetSize(w, h)

	self.m_open = open
end










local hintRest = {}

 
local function hintAfterKey(hint)
	local rest = hintRest[hint]

	if rest == nil then
		rest = string.match(hint, "^Touche [^,]+, (.+)$") or false
		hintRest[hint] = rest
	end

	return rest or nil
end

 
local function stickerFlag(St, sx, sy, cx, cy, iconD, age)
	local clipped = DisableClipping(true)
	local wiggle = (age >= 0 and age < 0.45) and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local p = St.Push(sx + cx, sy + cy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	St.Icon("flag", cx, cy, iconD, MRP.Color.Primary)

	St.Pop(p)

	if age >= 0 and age < 0.5 and MRP.Vif and MRP.Vif.Burst then
		MRP.Vif.Burst(cx, cy, age / 0.5, iconD * 0.75, MRP.Color.Primary, 7)
	end

	DisableClipping(clipped)
end

function CARD:PaintStickers(St, w, h, step, guide, state)
	local pad = MRP.SH(9)
	local iconD = MRP.SH(self.m_open and 20 or 22)
	local count = ("%d/%d"):format(state.step, #guide.steps)
	local sx, sy = self:LocalToScreen(0, 0)

	 
	if self.m_lastStep ~= state.step then
		if self.m_lastStep then St.Mark("mrp_tuto.guide") end
		self.m_lastStep = state.step
	end

	 
	local age = St.Since("mrp_tuto.guide")
	if state.flash then age = math.min(age, 1.6 - (state.flash - RealTime())) end

	if not self.m_open then
		stickerFlag(St, sx, sy, pad + iconD / 2, h / 2, iconD, age)

		St.Text(MRP.Truncate(step.title, MRP.Font.HudStrong, w - pad * 3 - MRP.SH(40)),
			MRP.Font.HudStrong, pad + iconD + MRP.SH(6), h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		St.Text(count, MRP.Font.HudMicro, w - pad, h / 2, MRP.Color.OverlaySoft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		return
	end

	 
	local y = pad

	stickerFlag(St, sx, sy, pad + iconD / 2, y + MRP.SH(6), iconD, age)

	local hx = pad + iconD + MRP.SH(6)

	St.Text(MRP.Truncate(string.upper(guide.title), MRP.Font.HudMicro, w - hx - pad - MRP.SH(50)),
		MRP.Font.HudMicro, hx, y + MRP.SH(1.5), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	St.Text("Étape " .. count, MRP.Font.HudMicro, w - pad, y + MRP.SH(1.5),
		MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	y = y + MRP.SH(14)

	 
	local tail = self.m_tail
	local tailW = tail and (MRP.TextWidth(tail, MRP.Font.HudMicro) + MRP.SH(8)) or 0

	St.Text(MRP.Truncate(step.title, MRP.Font.HudStrong, w - pad * 2 - tailW),
		MRP.Font.HudStrong, pad, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if tail then
		St.Text(tail, MRP.Font.HudMicro, w - pad, y + MRP.SH(1),
			MRP.Color.Primary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	y = y + MRP.SH(17)

	for _, line in ipairs(self.m_lines or {}) do
		St.Text(line, MRP.Font.HudText, pad, y, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		y = y + MRP.SH(14)
	end

	 
	 
	local hint, action = hintOf(step, guide, state)

	if hint then
		local rest = St.Key and hintAfterKey(hint)
		local col = action and MRP.Color.Primary or MRP.Color.OverlaySoft

		if rest then
			local _, lh = MRP.TextSize("Ag", MRP.Font.HudMicro)
			local kw = St.Key(MRP.Upper(MRP.Keys.Bind("+menu_context")), pad, y + lh / 2, action, MRP.Color.Primary)

			St.Text(rest, MRP.Font.HudMicro, pad + kw + MRP.SH(5), y + lh / 2, col,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			St.Text(hint, MRP.Font.HudMicro, pad, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
end

function CARD:Paint(w, h)
	local step, guide, state = MRP_Tuto.CurrentGuide()

	if not step then return end

	 
	local St = MRP.Sticker

	if St and St.Icon and St.Text and St.Since then return self:PaintStickers(St, w, h, step, guide, state) end

	local pad = MRP.SH(9)
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(0, 0, w, h, radius, MRP.Color.OverlayBg)
	MRP.Draw.Outline(0, 0, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	 
	local flash = state.flash and (state.flash - RealTime()) / 1.6

	if flash and flash > 0 then
		MRP.Draw.Outline(0, 0, w, h, radius, MRP.SH(2), MRP.Alpha(MRP.Color.Primary, 255 * flash))
	end

	local count = ("%d/%d"):format(state.step, #guide.steps)

	if not self.m_open then
		MRP.Icon("flag", pad, h / 2 - MRP.SH(6), MRP.SH(12), MRP.Color.Primary)

		draw.SimpleText(MRP.Truncate(step.title, MRP.Font.HudStrong, w - pad * 3 - MRP.SH(40)),
			MRP.Font.HudStrong, pad + MRP.SH(17), h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		draw.SimpleText(count, MRP.Font.HudMicro, w - pad, h / 2, MRP.Color.OverlayMuted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		return
	end

	 
	local y = pad

	MRP.Icon("flag", pad, y + MRP.SH(1), MRP.SH(11), MRP.Color.Primary)

	draw.SimpleText(MRP.Truncate(string.upper(guide.title), MRP.Font.HudMicro, w - pad * 3 - MRP.SH(50)),
		MRP.Font.HudMicro, pad + MRP.SH(15.5), y + MRP.SH(1.5), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText("Étape " .. count, MRP.Font.HudMicro, w - pad, y + MRP.SH(1.5),
		MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	y = y + MRP.SH(14)

	 
	local tail = self.m_tail

	local tailW = tail and (MRP.TextWidth(tail, MRP.Font.HudMicro) + MRP.SH(8)) or 0

	draw.SimpleText(MRP.Truncate(step.title, MRP.Font.HudStrong, w - pad * 2 - tailW),
		MRP.Font.HudStrong, pad, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if tail then
		draw.SimpleText(tail, MRP.Font.HudMicro, w - pad, y + MRP.SH(1),
			MRP.Color.Primary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	y = y + MRP.SH(17)

	for _, line in ipairs(self.m_lines or {}) do
		draw.SimpleText(line, MRP.Font.HudText, pad, y, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		y = y + MRP.SH(14)
	end

	 
	 
	local hint, action = hintOf(step, guide, state)

	if hint then
		draw.SimpleText(hint, MRP.Font.HudMicro, pad, y,
			action and MRP.Color.Primary or MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

vgui.Register("MRPTutoGuideCard", CARD, "Panel")

 
 
 

local function drawPin(x, y, alpha, label)
	local r = MRP.SH(11)

	 
	 
	local St = MRP.Sticker

	if St and St.Icon and St.Text then
		St.Icon("pin", x, y, r * 2, MRP.Color.Primary, alpha)

		if label then
			St.Text(label, MRP.Font.HudMicro, x, y + r + MRP.SH(4),
				MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end

		return
	end

	MRP.Draw.Circle(x, y, r, MRP.Alpha(MRP.Color.Primary, 235 * alpha))
	MRP.Icon("pin", x - MRP.SH(6.5), y - MRP.SH(6.5), MRP.SH(13), MRP.Alpha(MRP.Color.OverlayInk, 255 * alpha))

	if label then
		local tw = MRP.TextWidth(label, MRP.Font.HudMicro) + MRP.SH(12)
		local th = MRP.SH(17)

		MRP.Draw.RoundedBox(x - tw / 2, y + r + MRP.SH(4), tw, th, th / 2,
			MRP.Alpha(MRP.Color.OverlayBg, 230 * alpha))

		draw.SimpleText(label, MRP.Font.HudMicro, x, y + r + MRP.SH(4) + th / 2,
			MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function drawWorldHint(pos)
	local ply = LocalPlayer()
	local eye = ply:EyePos()
	local dist = eye:Distance(pos)

	 
	local alpha = math.Clamp((dist - 60) / 120, 0, 1)

	if alpha <= 0 then return end

	local label = metres(dist)
	local screen = (pos + Vector(0, 0, 14)):ToScreen()
	local margin = MRP.SH(40)
	local onScreen = screen.visible and screen.x > margin and screen.x < ScrW() - margin
		and screen.y > margin and screen.y < ScrH() - margin

	 
	 
	if onScreen then return drawPin(screen.x, screen.y, alpha, label) end
end

local function drawF4Hint(rect, label)
	local stroke = MRP.SH(2)
	local r = MRP.SH(MRP.Radius.MD)
	local beat = 0.65 + 0.35 * math.abs(math.sin(RealTime() * 2.5))

	MRP.Draw.Outline(rect.x - stroke, rect.y - stroke, rect.w + stroke * 2, rect.h + stroke * 2,
		r, stroke, MRP.Alpha(MRP.Color.Primary, 255 * beat))

	if not label then return end

	local tw = MRP.TextWidth(label, MRP.Font.HudMicro) + MRP.SH(14)
	local th = MRP.SH(19)
	local bx = math.Clamp(rect.x + rect.w / 2 - tw / 2, 4, ScrW() - tw - 4)
	local by = rect.y - th - MRP.SH(6)

	if by < 4 then by = rect.y + rect.h + MRP.SH(6) end

	 
	local St = MRP.Sticker

	if St and St.Pill then
		St.Pill(bx, by, tw, th, MRP.Color.Primary)
	else
		MRP.Draw.RoundedBox(bx, by, tw, th, th / 2, MRP.Color.Primary)
	end

	draw.SimpleText(label, MRP.Font.HudMicro, bx + tw / 2, by + th / 2, MRP.Color.OverlayInk,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 

local function card()
	if not IsValid(MRP_Tuto.GuideCard) then
		MRP_Tuto.GuideCard = vgui.Create("MRPTutoGuideCard")
	end

	return MRP_Tuto.GuideCard
end

hook.Add("Think", "MRP_Tuto.GuideCard", function()
	local step, guide, state = MRP_Tuto.CurrentGuide()
	local panel = MRP_Tuto.GuideCard

	if not step or quiet() then
		if IsValid(panel) then panel:SetVisible(false) end

		return
	end

	panel = card()

	 
	local tail

	if step.target and step.target.kind == "f4" then
		tail = not findAnchors().f4 and ("Touche " .. MRP.Keys.Bind("gm_showspare2")) or nil
	else
		local pos = targetPos(step, state)

		tail = pos and metres(LocalPlayer():EyePos():Distance(pos)) or nil
	end

	panel.m_tail = tail
	panel:Layout(step, guide, state)
	panel:SetVisible(true)
end)









local BALISE = "mrp_tuto.guide"
local balise = {}

local function gpsBalise() return MRP_GPS and MRP_GPS.SetBalise and MRP_GPS end

hook.Add("HUDPaint", "MRP_Tuto.GuideWorld", function()
	local step, _, state = MRP_Tuto.CurrentGuide()
	local G = gpsBalise()

	if not step or not step.target then
		if balise.step and G then G.ClearBalise(BALISE) end
		balise.step = nil
		return
	end

	local pos = targetPos(step, state)

	if G then
		if not pos then return end

		local mine = G.Balise and G.Balise()
		mine = mine and mine.id == BALISE and mine or nil

		if balise.step ~= step then
			balise.step = step
			balise.pos = pos
			if LocalPlayer():GetPos():Distance(pos) > 200 then
				G.SetBalise(pos, step.title, BALISE, { quiet = true, radius = 120 })
			end
		elseif mine and pos:DistToSqr(balise.pos) > 64 * 64 then
			balise.pos = pos
			G.SetBalise(pos, step.title, BALISE, { quiet = true, radius = 120 })
		end

		return
	end

	if quiet() or not pos then return end

	 
	local screen = MRP.Draw.Screen

	if screen then screen(drawWorldHint, pos) else drawWorldHint(pos) end
end)

hook.Add("DrawOverlay", "MRP_Tuto.GuideCardPaint", function()
	local panel = MRP_Tuto.GuideCard

	if not IsValid(panel) or not panel:IsVisible() then return end
	if gui.IsGameUIVisible() then return end

	panel:PaintManual()
end)

 
hook.Add("DrawOverlay", "MRP_Tuto.GuideUI", function()
	local step, _, state = MRP_Tuto.CurrentGuide()

	if not step or not step.target or step.target.kind ~= "f4" then return end
	if not vgui.CursorVisible() then return end

	local rect, label, reached = f4Hint(step)

	if rect then drawF4Hint(rect, label) end

	if reached and step.verb == "tuto.ui" and not state.reported then
		state.reported = true

		send("mrp_tuto.GuideReport", "tuto.ui")
	end
end)

 
hook.Add("MRP_GPS.MapMarkers", "MRP_Tuto.Guide", function(add)
	local step, guide, state = MRP_Tuto.CurrentGuide()

	if not step then return end

	local pos = targetPos(step, state)

	if not pos then return end

	add({
		pos = pos,
		label = step.title,
		icon = "flag",
		col = MRP.Color.Primary,
		showLabel = true,
		ptypeLabel = guide.title,
	})
end)

 
 
 

 
 
function MRP_Tuto.OpenGuideMenu(job)
	local entry = MRP_Tuto.Get(job)
	local choices = {}

	for _, guide in ipairs(entry and entry.guides or {}) do
		if #guide.steps > 0 then
			choices[#choices + 1] = {
				label = guide.title .. (MRP_Tuto.GuideFinished(job, guide.id) and " - déjà fait" or ""),
				data = guide.id,
				icon = guide.icon or "flag",
			}
		end
	end

	if #choices == 0 then return MRP.Notify("Aucun parcours guidé pour ce métier.", "info") end

	 
	MRP.Choose("Me guider", choices, function(_, _, id)
		MRP_Tuto.StartGuide(job, id)
	end, { subtitle = "Choisissez ce que vous voulez apprendre" })
end

net.Receive("mrp_tuto.GuideMenu", function()
	MRP_Tuto.OpenGuideMenu(net.ReadString())
end)

