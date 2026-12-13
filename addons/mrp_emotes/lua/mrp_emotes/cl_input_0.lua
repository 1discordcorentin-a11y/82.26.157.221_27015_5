-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/cl_input.lua




















MRP_Emotes = MRP_Emotes or {}





CreateClientConVar("mrp_emotes_key", tostring(MRP_Emotes.Config.Key), true, false,
	"Code de la touche qui ouvre la roue des émotes (BUTTON_CODE, 0 = aucune)")







local function forgetOldDefault()
	if cookie.GetNumber("mrp_emotes_key_sans_x", 0) == 1 then return end

	cookie.Set("mrp_emotes_key_sans_x", "1")

	local cv = GetConVar("mrp_emotes_key")
	if cv and cv:GetInt() == KEY_X then RunConsoleCommand("mrp_emotes_key", tostring(KEY_NONE)) end
end

hook.Add("InitPostEntity", "MRP_Emotes.SansX", forgetOldDefault)
if IsValid(LocalPlayer()) then forgetOldDefault() end







local function registerKey()
	if not MRP or not MRP.Keys then return end

	MRP.Keys.Register({
		id = "emotes_wheel", group = "Émotes", order = 10,
		label = "Roue des émotes", help = "Tenir pour choisir, ou appuyer une fois",
		convar = "mrp_emotes_key", default = MRP_Emotes.Config.Key,
	})
end

registerKey()
hook.Add("Initialize", "MRP_Emotes.Keys", registerKey)

local down = false       
local since = 0          
local sticky = false     














local attackGrace = 0

 
 
 
function MRP_Emotes.GuardAttack()
	attackGrace = RealTime() + (MRP_Emotes.Config.AttackGrace or 0.3)
end

hook.Add("StartCommand", "MRP_Emotes.Attack", function(ply, cmd)
	if ply ~= LocalPlayer() then return end

	 
	if MRP_Emotes.IsOpen() then
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)

		return
	end

	if RealTime() < attackGrace then
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
	end
end)

 
 
 
 
local function busy()
	if gui.IsGameUIVisible() then return true end
	if vgui.GetKeyboardFocus() then return true end

	local ply = LocalPlayer()
	if not IsValid(ply) then return true end
	if ply.IsTyping and ply:IsTyping() then return true end

	return false
end

hook.Add("Think", "MRP_Emotes.Key", function()
	local open = MRP_Emotes.IsOpen()

	





	if open then
		local ply = LocalPlayer()

		if gui.IsGameUIVisible()
			or not (IsValid(ply) and ply:Alive())
			or not MRP_Emotes.Enabled() then
			MRP_Emotes.Close()

			sticky = false
			open = false
		end
	end

	local cv = GetConVar("mrp_emotes_key")
	local key = cv and cv:GetInt() or MRP_Emotes.Config.Key

	 
	local now = key > KEY_NONE and input.IsButtonDown(key) or false

	if now == down then return end

	down = now

	 
	if now then
		if busy() then return end

		since = SysTime()

		




		if open and sticky then
			MRP_Emotes.Close()

			sticky = false

			return
		end

		sticky = false

		MRP_Emotes.Open()

		return
	end

	 
	if not MRP_Emotes.IsOpen() then return end

	if SysTime() - since < MRP_Emotes.Config.StickyHold then
		 
		 
		sticky = true

		return
	end

	MRP_Emotes.Confirm()

	sticky = false
end)






concommand.Add("mrp_emotes", function()
	if MRP_Emotes.IsOpen() then
		sticky = false

		return MRP_Emotes.Close()
	end

	if busy() then return end

	sticky = true

	MRP_Emotes.Open()
end)





concommand.Add("mrp_emote_stop", function()
	net.Start("mrp_emotes.Play")
		net.WriteUInt(0, MRP_Emotes.Bits)
	net.SendToServer()
end)

