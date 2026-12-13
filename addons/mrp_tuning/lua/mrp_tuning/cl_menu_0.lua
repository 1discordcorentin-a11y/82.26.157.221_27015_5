-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_menu.lua


























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

local TAB_ID = "tuning_mechanic"

local function S(v) return MRP.S(v) end

local function isMechanic()
	local me = LocalPlayer()

	return IsValid(me) and T.IsMechanic and T.IsMechanic(me) or false
end

 
 
 

T.Nearby = T.Nearby or { list = {}, at = 0 }

function T.AskNearby()
	if CurTime() - (T.Nearby.asked or 0) < 1.05 then return end

	T.Nearby.asked = CurTime()

	net.Start("mrp_tuning.Nearby")
	net.SendToServer()
end

net.Receive("mrp_tuning.Nearby", function()
	local data = MRP.Net.ReadTable(20000)

	T.Nearby.list = istable(data) and data or {}
	T.Nearby.at = CurTime()

	hook.Run("MRP_Tuning.Nearby", T.Nearby.list)
end)

 
function T.OpenBenchOn(idx)
	if idx then
		RunConsoleCommand("mrp_tuning_bench", tostring(math.floor(idx)))
	else
		RunConsoleCommand("mrp_tuning_bench")
	end
end

 
 
 
 
 
 
function T.StudioByCar()
	local fn = T.SessionStartRequest
	if not isfunction(fn) then return false end

	local info = debug.getinfo(fn, "u")

	return info ~= nil and ((info.nparams or 0) > 0 or info.isvararg == true)
end

 
 
 
 
 
 
function T.OpenStudioOn(idx)
	if not T.StudioByCar() then return false end

	local car = idx and Entity(math.floor(idx)) or NULL

	T.SessionStartRequest(IsValid(car) and car or nil)

	return true
end

 
function T.CarAround()
	local me = LocalPlayer()
	if not IsValid(me) then return nil end

	local tr = me:GetEyeTrace()
	local ent = tr.Entity

	for _ = 1, 3 do
		if not IsValid(ent) then break end
		if ent.IsGlideVehicle then return ent end

		ent = ent:GetParent()
	end

	local reach = T.Config and T.Config.MechanicReach or 260
	local best, bestD = nil, reach * reach

	for _, e in ents.Iterator() do
		if e.IsGlideVehicle then
			local d = me:GetPos():DistToSqr(e:GetPos())

			if d < bestD then best, bestD = e, d end
		end
	end

	return best
end

 
local function leaveMenus()
	if T.TabletClose then T.TabletClose() end
	if MRP_F4 and MRP_F4.Close then MRP_F4.Close() end
end

 
 
 









local ROW = {}

function ROW:Init()
	self.m_car = {}

	 
	 
	self.Button = vgui.Create("MRPButton", self)
	self.Button:SetLabel("Atelier")
	self.Button:SetIcon("tool")
	self.Button:SetVariant("secondary")
	self.Button:SetButtonSize("sm")
	self.Button:SizeToLabel()
	self.Button.DoClick = function()
		MRP.Play("Click")
		leaveMenus()
		T.OpenBenchOn(self.m_car.idx)
	end

	 
	 
	if T.StudioByCar() then
		self.Studio = vgui.Create("MRPButton", self)
		self.Studio:SetLabel("Studio")
		self.Studio:SetIcon("palette")
		self.Studio:SetVariant("secondary")
		self.Studio:SetButtonSize("sm")
		self.Studio:SizeToLabel()
		self.Studio:MRPTooltip("Composer la carrosserie avec le client, en direct")
		self.Studio.DoClick = function()
			MRP.Play("Click")
			leaveMenus()
			T.OpenStudioOn(self.m_car.idx)
		end
	end
end

function ROW:SetCar(car)
	self.m_car = car

	 
	 
	self.Button:SetEnabled(car.why == nil)
	self.Button:SetLabel(car.order and car.order.mine and "Voir l'atelier" or "Atelier")
	self.Button:SizeToLabel()

	if IsValid(self.Studio) then self.Studio:SetEnabled(car.why == nil) end

	 
	 
	 
	self:SetTall(S((car.order or car.why) and 96 or 72))
	self:InvalidateLayout()
end

function ROW:PerformLayout(w, h)
	local pad = S(MRP.Space.MD)
	local x = w - pad - self.Button:GetWide()

	self.Button:SetPos(x, S(MRP.Space.MD))

	if IsValid(self.Studio) then
		self.Studio:SetPos(x - S(MRP.Space.XS) - self.Studio:GetWide(), S(MRP.Space.MD))
	end
end

 
function ROW:ButtonsLeft()
	local left = self.Button:GetX()

	if IsValid(self.Studio) then left = math.min(left, self.Studio:GetX()) end

	return left
end

function ROW:Paint(w, h)
	local car = self.m_car
	local pad = S(MRP.Space.MD)
	local r = S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
	MRP.Draw.Outline(0, 0, w, h, r, math.max(1, S(MRP.Stroke.Hair)), MRP.Color.BorderSoft)

	 
	 
	local tile = S(40)
	local order = car.order
	local rarity = order and (order.rarity or 1)
	local grad = rarity and MRP.Grad.Rarity[rarity]
	local tint = rarity and MRP.Color.Rarity[rarity] or MRP.Color.Text

	if grad then
		MRP.Draw.GradientRounded(pad, pad, tile, tile, S(MRP.Radius.SM), grad, 20)
		MRP.Icon(T.SlotIcon(order.slot), pad + tile * 0.22, pad + tile * 0.22, tile * 0.56, MRP.Color.White)
	else
		MRP.Draw.RoundedBox(pad, pad, tile, tile, S(MRP.Radius.SM), MRP.Alpha(MRP.Color.Accent, 40))
		MRP.Icon(order and T.SlotIcon(order.slot) or "tool", pad + tile * 0.22, pad + tile * 0.22, tile * 0.56, MRP.Color.Accent)
	end

	local tx = pad + tile + S(MRP.Space.SM)
	local textW = math.max(S(40), self:ButtonsLeft() - tx - S(MRP.Space.SM))

	MRP.Draw.Text(MRP.Truncate(car.name or "Voiture", MRP.Font.BodyStrong, textW), MRP.Font.BodyStrong,
		tx, pad - S(1), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local meters = math.floor((car.dist or 0) * 0.0254 + 0.5)
	local who = car.mine and "Votre voiture" or ("À %s"):format(car.owner or "?")
	local line = ("%s, à %d m"):format(who, meters)

	MRP.Draw.Text(MRP.Truncate(line, MRP.Font.Small, textW), MRP.Font.Small, tx, pad + S(22),
		MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	 
	local thirdY = h - pad - S(3)
	local whyW = 0

	 
	 
	 
	if car.why then
		if order then
			local why = MRP.Truncate(car.why, MRP.Font.Small, w * 0.4)

			MRP.Draw.Text(why, MRP.Font.Small, w - pad, thirdY, MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			whyW = MRP.TextWidth(why, MRP.Font.Small) + S(MRP.Space.SM)
		else
			MRP.Draw.Text(MRP.Truncate(car.why, MRP.Font.Small, w - tx - pad), MRP.Font.Small, tx, thirdY,
				MRP.Color.Warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if order then
		local by = h - pad - S(6)
		local bw = S(180)
		local frac = math.Clamp(order.progress or 0, 0, 1)

		MRP.Draw.RoundedBox(tx, by, bw, S(6), MRP.Radius.Pill, MRP.Color.ControlBg)

		 
		if frac * bw >= S(6) then
			MRP.Draw.RoundedBox(tx, by, frac * bw, S(6), MRP.Radius.Pill, tint)
		end

		local label = ("%s  %d %%"):format(order.label or "", math.floor(frac * 100))

		if not order.mine then label = label .. "  (un autre mécanicien)" end

		local lx = tx + bw + S(MRP.Space.SM)

		MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Small, math.max(0, w - lx - pad - whyW)), MRP.Font.Small, lx, thirdY,
			MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPTuningCarRow", ROW, "EditablePanel")

 
 
 

local STEPS = {
	{ icon = "mobile",  title = "Sortir la tablette",    text = "Touche {touche:+menu_context}, ou le bouton ci-dessus." },
	{ icon = "wallet",  title = "Envoyer le devis",      text = "Atelier ou cabine de peinture : le client accepte ou non." },
	{ icon = "gauge",   title = "Faire le travail",      text = "Clé, pistolet, clé anglaise : clic gauche maintenu." },
}

local STEP_BADGE = 24    
local STEP_LINES = 2     

local TAB = {}

function TAB:Init()
	local head = vgui.Create("MRPColumn", self)
	head:Dock(TOP)
	head:SetGap(MRP.Space.XXS)
	head:DockMargin(0, 0, 0, S(MRP.Space.MD))

	local title = head:Add("MRPLabel")
	title:SetRole("H2")
	title:SetText("Atelier")

	local sub = head:Add("MRPLabel")
	sub:SetRole("Body")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetWrap(true)
	sub:SetAutoHeight(true)
	sub:SetText("L'atelier est sur votre tablette : les voitures autour, le magasin du garage, "
		.. "vos interventions et les appels de dépannage.")

	 
	 
	local row = head:Add("EditablePanel")
	local _, _, _, bottom = row:GetDockMargin()
	row:DockMargin(0, S(MRP.Space.SM), 0, bottom)

	 
	local open = vgui.Create("MRPButton", row)
	open:SetLabel("Ouvrir la tablette")
	open:SetIcon("mobile")
	open:Dock(LEFT)
	open:SizeToLabel()
	open.DoClick = function()
		MRP.Play("Click")

		if MRP_F4 and MRP_F4.Close then MRP_F4.Close() end

		if T.TabletPullOut then T.TabletPullOut() end
	end

	row:SetTall(open:GetTall())

	 
	 
	 
	 
	 
	 
	 
	local badge = S(STEP_BADGE)
	local lineH = MRP.LineHeight("Caption")
	local steps = vgui.Create("EditablePanel", self)
	steps:Dock(TOP)
	steps:SetTall(S(MRP.Space.SM) * 2 + badge + S(MRP.Space.XS) + lineH * STEP_LINES)
	steps:DockMargin(0, 0, 0, S(MRP.Space.LG))

	local wrapW, wrapped = nil, {}

	steps.Paint = function(_, w, h)
		local gap = S(MRP.Space.SM)
		local cw = (w - gap * (#STEPS - 1)) / #STEPS
		local pad = S(MRP.Space.SM)
		local r = S(MRP.Radius.MD)

		if wrapW ~= cw then
			wrapW = cw

			for i, step in ipairs(STEPS) do
				local lines = MRP.WrapText(step.text, MRP.Font.Caption, cw - pad * 2)

				 
				if #lines > STEP_LINES then
					lines[STEP_LINES] = MRP.Truncate(table.concat(lines, " ", STEP_LINES), MRP.Font.Caption, cw - pad * 2)
					for k = #lines, STEP_LINES + 1, -1 do lines[k] = nil end
				end

				wrapped[i] = lines
			end
		end

		for i, step in ipairs(STEPS) do
			local x = (i - 1) * (cw + gap)

			MRP.Draw.RoundedBox(x, 0, cw, h, r, MRP.Color.Sunken)

			 
			MRP.Draw.RoundedBox(x + pad, pad, badge, badge, MRP.Radius.Pill, MRP.Alpha(MRP.Color.Accent, 40))
			MRP.Draw.Text(tostring(i), MRP.Font.SmallStrong, x + pad + badge / 2, pad + badge / 2,
				MRP.Color.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(step.title, MRP.Font.BodyStrong, x + pad + badge + S(MRP.Space.XS), pad + badge / 2,
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local ty = pad + badge + S(MRP.Space.XS)

			for k, line in ipairs(wrapped[i] or {}) do
				MRP.Draw.Text(line, MRP.Font.Caption, x + pad, ty + (k - 1) * lineH, MRP.Color.TextMuted)
			end
		end
	end
end

vgui.Register("MRPTuningMechanicTab", TAB, "EditablePanel")

local function registerTab()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id    = TAB_ID,
		label = "Atelier",
		icon  = "tool",
		class = "MRPTuningMechanicTab",
		order = 5,
		canSee = function() return isMechanic() end,
	})
end

 
function T.OpenMechanicTab()
	if not MRP_F4 or not MRP_F4.Open then return end

	local frame = MRP_F4.Open()

	if IsValid(frame) and frame.Tabs and frame.m_tabDefs and frame.m_tabDefs[TAB_ID] then
		frame.Tabs:SetActiveTab(TAB_ID)
		frame:ShowTab(TAB_ID)
	end
end

 
 
 

local function registerTile()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_tuning.bench", {
		label = "Tablette",
		icon  = "mobile",
		order = 10,
		canSee = function()
			local me = LocalPlayer()

			return isMechanic() or (IsValid(me) and T.IsTower and T.IsTower(me) or false)
		end,
		run = function()
			if T.TabletPullOut then
				T.TabletPullOut()
			else
				 
				local car = T.CarAround()

				if IsValid(car) then T.OpenBenchOn(car:EntIndex()) end
			end
		end,
	})
end

 
 
 
hook.Add("Initialize", "mrp_tuning.Menus", function()
	timer.Simple(0, function()
		registerTab()
		registerTile()
	end)
end)

 
registerTab()
registerTile()

