-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_interact.lua


















MRP_Bank.Interact = MRP_Bank.Interact or {}

local Interact = MRP_Bank.Interact
local UI = MRP_Bank.UI

 
if IsValid(MRP_Bank.CapturePanel) then MRP_Bank.CapturePanel:Remove() end
MRP_Bank.CapturePanel = nil

local EASE_OUT = 0.3

local function ease(t) return 1 - (1 - t) ^ 3 end

local atm = nil           
local startedAt = 0
local leavingAt = nil
local from = nil          

function Interact.Active() return atm ~= nil and leavingAt == nil end

function Interact.Machine() return atm end

 
 
 

 
 
 
 
 
local function targetView(ent, fov)
	local def = MRP_Bank.ModelDef(ent:GetModel())
	local mode = UI.CameraMode and UI.CameraMode() or "screen"
	local view = def.view[mode] or def.view.screen

	local vfov = 2 * math.atan(math.tan(math.rad(fov) / 2) * 0.75)
	local dist = (view.height / 2) / math.tan(vfov / 2)

	local target = MRP_Bank.ModelPoint(ent, view.target)
	local pitch = math.rad(view.pitch or 0)
	local dir = ent:GetForward() * math.cos(pitch) + ent:GetUp() * math.sin(pitch)

	local origin = target + dir * dist

	return origin, (target - origin):Angle()
end

 
 
local camO, camA = nil, nil

hook.Add("CalcView", "MRP_Bank.Interact", function(ply, origin, angles, fov)
	if not atm then return end

	if not IsValid(atm) then
		Interact.Stop()
		return
	end

	if leavingAt then
		local t = math.Clamp((RealTime() - leavingAt) / EASE_OUT, 0, 1)

		if t >= 1 then
			atm, leavingAt, camO, camA = nil, nil, nil, nil
			return
		end

		local k = ease(t)

		return {
			origin = LerpVector(k, camO or origin, origin),
			angles = LerpAngle(k, camA or angles, angles),
			fov = fov,
		}
	end

	local toO, toA = targetView(atm, fov)

	camO = camO or from.origin
	camA = camA or from.angles

	local k = 1 - math.exp(-FrameTime() * 7)

	camO = LerpVector(k, camO, toO)
	camA = LerpAngle(k, camA, toA)

	return { origin = camO, angles = camA, fov = fov, drawviewer = false }
end)

 
 
 
if MRP.HideSelfWhen then
	hook.Remove("PreDrawViewModel", "MRP_Bank.Interact")
	hook.Remove("HUDShouldDraw", "MRP_Bank.Interact")

	MRP.HideSelfWhen("MRP_Bank.Interact", function() return atm ~= nil end)
else
	hook.Add("PreDrawViewModel", "MRP_Bank.Interact", function()
		if atm then return true end
	end)

	hook.Add("HUDShouldDraw", "MRP_Bank.Interact", function(name)
		if atm and name == "CHudCrosshair" then return false end
	end)
end

 
 
 

local entry = nil

 
function Interact.SyncEntry()
	if not IsValid(entry) then return end

	local f = UI.Focus and UI.Fields[UI.Focus]
	local value = f and f.value or ""

	entry.mrpSyncing = true
	entry:SetText(value)
	entry:SetCaretPos(#value)
	entry.mrpSyncing = false
	entry.mrpLast = value
end

 
function Interact.PressKey(key)
	local ent = atm
	if not IsValid(ent) then return end

	MRP_Bank.KeyLights[ent] = MRP_Bank.KeyLights[ent] or {}
	MRP_Bank.KeyLights[ent][key] = CurTime()

	 
	 
	local streamer = MRP.Streamer and MRP.Streamer()
	ent:EmitSound("buttons/button16.wav", 50, streamer and 120 or 110 + key * 3, 0.5)

	net.Start(MRP_Bank.NET.Key)
		net.WriteUInt(key, 4)
	net.SendToServer()
end

local function buildCapture()
	local panel = vgui.Create("EditablePanel")
	panel:SetSize(ScrW(), ScrH())
	panel:SetPos(0, 0)
	panel:MakePopup()
	panel:SetKeyboardInputEnabled(true)
	panel:SetMouseInputEnabled(true)
	panel:SetCursor("arrow")

	function panel:Paint() end

	function panel:OnMousePressed(code)
		if code == MOUSE_LEFT then MRP_Bank.PendingClick = true end

		if IsValid(entry) then entry:RequestFocus() end
	end

	function panel:Think()
		 
		if gui.IsGameUIVisible() then
			gui.HideGameUI()
			MRP_Bank.Send({ a = "close" })
			Interact.Stop()
			return
		end

		if IsValid(entry) and not entry:HasFocus() then entry:RequestFocus() end

		if MRP.Streamer and MRP.Streamer() and MRP_Bank.CursorOnKeypad then
			self:SetCursor("blank")
		else
			self:SetCursor(UI.Hot and UI.HotFrame == FrameNumber() and "hand" or "arrow")
		end
	end

	entry = vgui.Create("DTextEntry", panel)
	entry:SetPos(-100, -100)
	entry:SetSize(10, 10)
	entry:SetUpdateOnType(true)
	entry:SetAllowNonAsciiCharacters(true)
	entry.Paint = function() end
	entry.mrpLast = ""

	function entry:OnValueChange(value)
		if self.mrpSyncing then return end

		local f = UI.Focus and UI.Fields[UI.Focus]

		if not f then
			self.mrpSyncing = true
			self:SetText("")
			self.mrpSyncing = false
			return
		end

		local clean = UI.Clean(f, value or "")

		 
		if f.kind ~= "text" and #clean > #self.mrpLast then
			local d = tonumber(clean:sub(-1))
			if d then Interact.PressKey(d) end
		end

		f.value = clean
		self.mrpLast = clean

		if clean ~= value then
			self.mrpSyncing = true
			self:SetText(clean)
			self:SetCaretPos(#clean)
			self.mrpSyncing = false
		end
	end

	function entry:OnEnter()
		if UI.Enter then UI.Enter() end

		Interact.PressKey(12)

		timer.Simple(0, function() if IsValid(self) then self:RequestFocus() end end)
	end

	entry:RequestFocus()

	MRP_Bank.CapturePanel = panel
end

 
 
 

function Interact.Start(ent)
	if not IsValid(ent) then return end

	from = { origin = LocalPlayer():EyePos(), angles = LocalPlayer():EyeAngles() }

	 
	if not leavingAt then camO, camA = nil, nil end

	atm = ent
	startedAt = RealTime()
	leavingAt = nil

	UI.Fields = {}
	UI.Focus = nil
	UI.Toast = nil
	UI.Transfer = nil
	UI.HistWant = nil
	UI.ConfirmOppose = nil

	if IsValid(MRP_Bank.CapturePanel) then MRP_Bank.CapturePanel:Remove() end
	buildCapture()

	MRP.Play("Open")
end

function Interact.Stop()
	if IsValid(MRP_Bank.CapturePanel) then MRP_Bank.CapturePanel:Remove() end

	MRP_Bank.CapturePanel = nil
	entry = nil

	UI.Focus = nil
	UI.Fields = {}

	if atm and not leavingAt then
		leavingAt = RealTime()
		MRP.Play("Close")
	end

	MRP_Bank.State = nil
end

