-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/cl_tuto.lua














MRP_Tuto = MRP_Tuto or {}

local CFG = MRP_Tuto.Config

 
function MRP_Tuto.Get(job)
	local all = MRP.Sync.Get(MRP_Tuto.SyncKey)

	return all and all[job] or nil
end

 
function MRP_Tuto.All()
	return MRP.Sync.Get(MRP_Tuto.SyncKey) or {}
end

 
 
function MRP_Tuto.JobName(job)
	if MRP_Tuto.Topics[job] then return MRP_Tuto.Topics[job].name end

	for _, team in pairs(RPExtraTeams or {}) do
		if team.command == job then return team.name end
	end

	return job
end

 
 
 
 
 
 
 

local OFFER = {}

function OFFER:Init()
	self:SetTall(MRP.S(92))

	self.Button = vgui.Create("MRPButton", self)
	self.Button:SetVariant("secondary")
	self.Button:SetIcon("flag")
	self.Button:SetLabel("Me guider")
	self.Button:SizeToLabel()
	self.Button.DoClick = function() self:OnStart() end
end

function OFFER:Setup(guide, done)
	self.m_guide, self.m_done = guide, done

	if done then self.Button:SetLabel("Revoir") self.Button:SizeToLabel() end

	return self
end

function OFFER:OnStart() end

function OFFER:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)

	self.Button:SetPos(w - pad - self.Button:GetWide(), (h - self.Button:GetTall()) / 2)
end

function OFFER:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

	local guide = self.m_guide
	if not guide then return end

	local pad = MRP.S(MRP.Space.SM)
	local tile = h - pad * 2

	MRP.Draw.RoundedBox(pad, pad, tile, tile, MRP.S(MRP.Radius.SM), MRP.Color.Sunken)
	MRP.Icon(self.m_done and "check" or (guide.icon or "flag"), pad + tile * 0.28, pad + tile * 0.28,
		tile * 0.44, self.m_done and MRP.Color.Success or MRP.Color.TextSoft)

	local left = pad * 2 + tile
	local width = w - left - self.Button:GetWide() - pad * 3
	local y = pad + MRP.S(2)

	MRP.Draw.Text(MRP.Truncate(guide.title, MRP.Font.BodyStrong, width), MRP.Font.BodyStrong, left, y, MRP.Color.Text)

	y = y + MRP.LineHeight("BodyStrong")

	local meta = ("Guide - %d étape%s"):format(#guide.steps, #guide.steps > 1 and "s" or "")
		.. (self.m_done and " - déjà suivi" or "")

	MRP.Draw.Text(meta, MRP.Font.Caption, left, y, MRP.Color.Accent)

	y = y + MRP.LineHeight("Caption")

	if guide.desc and guide.desc ~= "" then
		MRP.Draw.Text(MRP.Truncate(guide.desc, MRP.Font.Small, width), MRP.Font.Small, left, y, MRP.Color.TextMuted)
	end
end

vgui.Register("MRPTutoGuideOffer", OFFER, "Panel")

 
 
 

 
 
 
 
 
 
 
function MRP_Tuto.OpenWindow(job, replay, preview)
	local entry = preview or MRP_Tuto.Get(job)

	if not entry or not istable(entry.steps) or #entry.steps == 0 then
		return MRP.Notify("Aucun tutoriel pour ce métier.", "info")
	end

	if IsValid(MRP_Tuto.Frame) then MRP_Tuto.Frame:Remove() end

	local count = #entry.steps
	local subtitle = entry.subtitle

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(entry.title ~= "" and entry.title or MRP_Tuto.JobName(job))
	frame:SetShowLogo(true)
	 
	 
	frame:SetDim(true)
	frame:SetResponsiveSize(0.48, 0.74, 620, 520, 1000, 900)
	frame:Open()

	MRP_Tuto.Frame = frame

	local wizard = vgui.Create("MRPWizard", frame.Body)
	wizard:Dock(FILL)
	wizard:SetSkipLabel(count > 1 and "Passer" or nil)

	if not preview then
		wizard:SetOptOutLabel("Ne plus afficher ce tutoriel")
	end

	 
	 
	wizard.OnStep = function(_, index)
		frame:SetSubtitle(("Étape %d sur %d"):format(index, count)
			.. (subtitle and subtitle ~= "" and " - " .. subtitle or ""))
	end

	 
	 
	 
	 
	 
	local steps = entry.steps
	local guides = {}

	for _, guide in ipairs(entry.guides or {}) do
		if #(guide.steps or {}) > 0 then guides[#guides + 1] = guide end
	end

	local startGuide

	 
	 
	if not MRP_Tuto.StartGuide then guides = {} end

	if #guides > 0 then
		steps = {}

		for i, step in ipairs(entry.steps) do steps[i] = step end

		steps[#steps + 1] = {
			caption = "Facultatif",
			title = "Besoin d'un coup de main ?",
			text = "Rien d'obligatoire, et rien de définitif : un guide vous montre " ..
				"simplement où aller pour découvrir une activité. Suivez-en un, puis " ..
				"un autre si l'envie vous prend, arrêtez quand vous voulez. Ils " ..
				"restent disponibles à tout moment avec /" .. (CFG.GuideCommands or { "guide" })[1] .. ".",
			build = function(list)
				for _, guide in ipairs(guides) do
					local offer = list:Add("MRPTutoGuideOffer")
					offer:Setup(guide, not preview and MRP_Tuto.GuideFinished(job, guide.id))
					offer.OnStart = function() startGuide(guide.id) end
				end
			end,
		}
	end

	count = #steps

	wizard:SetSteps(steps)
	wizard:BindKeys(frame)

	 
	local answered = false

	local function answer(optout)
		if answered or preview then return end

		answered = true

		 
		 
		 
		if replay and not optout then return end

		net.Start("mrp_tuto.Done")
			net.WriteString(job)
			net.WriteBool(optout == true)
		net.SendToServer()
	end

	startGuide = function(id)
		if preview then
			return MRP.Notify("Aperçu : le parcours ne démarre pas depuis l'éditeur.", "info")
		end

		answer(wizard:GetOptOut())

		frame:Close()

		MRP_Tuto.StartGuide(job, id)
	end

	wizard.OnFinish = function(_, optout)
		answer(optout)

		frame:Close()

		if not preview then
			MRP.Notify("Tutoriel terminé. Tapez /" .. CFG.ChatCommands[1] .. " pour le revoir.", "success")
		end
	end

	wizard.OnSkip = function(_, optout)
		answer(optout)

		frame:Close()
	end

	 
	 
	frame.OnClose = function()
		answer(wizard:GetOptOut())
	end

	return frame
end

 
 
 

















local CALM = 2        
local STEP = 0.5

MRP_Tuto.Pending = MRP_Tuto.Pending or nil

 
function MRP_Tuto.Free()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return false end
	if MRP.Overlay and MRP.Overlay.Active() then return false end
	if MRP_Intro and MRP_Intro.Playing and MRP_Intro.Playing() then return false end
	if MRP_Char and MRP_Char.Screen and MRP_Char.Screen.IsOpen and MRP_Char.Screen.IsOpen() then return false end
	if IsValid(ACC2Container) then return false end
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end

	return true
end

 
 
 
function MRP_Tuto.Busy()
	return IsValid(MRP_Tuto.Frame) or MRP_Tuto.Pending ~= nil
end

local calm = 0

timer.Create("MRP_Tuto.Pending", STEP, 0, function()
	local pending = MRP_Tuto.Pending

	if not pending then
		calm = 0
		return
	end

	if IsValid(MRP_Tuto.Frame) or not MRP_Tuto.Free() then
		calm = 0
		return
	end

	calm = calm + STEP

	if calm < CALM then return end

	calm = 0
	MRP_Tuto.Pending = nil

	MRP_Tuto.OpenWindow(pending.job, false)
end)

net.Receive("mrp_tuto.Open", function()
	local job = net.ReadString()
	local replay = net.ReadBool()

	if replay then
		MRP_Tuto.Pending = nil

		return MRP_Tuto.OpenWindow(job, true)
	end

	if IsValid(MRP_Tuto.Frame) then return end

	 
	 
	MRP_Tuto.Pending = { job = job }
end)

 
 
 

concommand.Add("mrp_tuto_open", function(_, _, args)
	local job = args[1]

	if not job or job == "" then
		local team = RPExtraTeams and RPExtraTeams[LocalPlayer():Team()]

		job = team and team.command
	end

	if not job then return end

	MRP_Tuto.OpenWindow(MRP_Tuto.TopicKey(job) or job, true)
end, nil, "Ouvre le tutoriel d'un metier sans passer par le serveur")

concommand.Add("mrp_tuto_list", function()
	local all = MRP_Tuto.All()
	local n = 0

	for job, entry in SortedPairs(all) do
		n = n + 1

		MsgC(MRP.Brand.Sky, ("  %-14s "):format(job), color_white,
			("%s : %d étape(s), révision %d%s\n"):format(
				entry.title or "?", #(entry.steps or {}), entry.revision or 0,
				entry.enabled == false and " (désactivé)" or ""))
	end

	MsgC(MRP.Brand.Deep, "[mrp_tuto] ", color_white, n .. " tutoriel(s) reçu(s) du serveur\n")
end, nil, "Liste les tutoriels repliques par le serveur")

