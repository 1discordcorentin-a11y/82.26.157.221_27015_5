-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/cl_input.lua




















MRP_Lean = MRP_Lean or {}

local C = MRP_Lean.Config






function MRP_Lean.KeyConVar(side)
	return "mrp_lean_key_" .. side
end

CreateClientConVar(MRP_Lean.KeyConVar("left"), tostring(C.DefaultLeft), true, false,
	"Code de la touche pour se pencher à gauche (BUTTON_CODE, 0 = aucune)")
CreateClientConVar(MRP_Lean.KeyConVar("right"), tostring(C.DefaultRight), true, false,
	"Code de la touche pour se pencher à droite (BUTTON_CODE, 0 = aucune)")
CreateClientConVar("mrp_lean_toggle", "0", true, false,
	"1 : une pression penche, la suivante redresse. 0 : maintenir la touche.")
 
 
CreateClientConVar("mrp_lean_hint_keys", "0", true, false,
	"1 une fois l'astuce de premiere prise en main affichee")

 
function MRP_Lean.GetKey(side)
	if MRP.Keys and MRP.Keys.Entries["lean_" .. side] then return MRP.Keys.Get("lean_" .. side) end

	local cv = GetConVar(MRP_Lean.KeyConVar(side))
	local code = cv and cv:GetInt() or 0

	if code <= 0 or C.Forbidden[code] then return 0 end

	return code
end

 
 
 
 
function MRP_Lean.Busy()
	if gui.IsGameUIVisible() then return true end
	if vgui.GetKeyboardFocus() then return true end
	if vgui.CursorVisible() then return true end

	local ply = LocalPlayer()
	if not IsValid(ply) then return true end
	if ply.IsTyping and ply:IsTyping() then return true end

	return false
end

local busy = MRP_Lean.Busy

local function held(side)
	local code = MRP_Lean.GetKey(side)

	return code > 0 and input.IsButtonDown(code)
end

local toggled = 0          
local wasLeft, wasRight = false, false

 
 
 
 
 
local function wanted()
	local ply = LocalPlayer()

	local left, right = false, false

	if not busy() then
		left, right = held("left"), held("right")
	end

	local pressedLeft, pressedRight = left and not wasLeft, right and not wasRight

	wasLeft, wasRight = left, right

	if not GetConVar("mrp_lean_toggle"):GetBool() then
		toggled = 0

		if left == right then return 0 end

		return left and -1 or 1
	end

	if not MRP_Lean.WeaponAllowed(ply:GetActiveWeapon()) or not ply:Alive() then
		toggled = 0

		return 0
	end

	if pressedLeft and not pressedRight then
		toggled = toggled == -1 and 0 or -1
	elseif pressedRight and not pressedLeft then
		toggled = toggled == 1 and 0 or 1
	end

	return toggled
end







local dir = 0

hook.Add("CreateMove", "MRP_Lean.Input", function(cmd)
	dir = wanted()

	if cmd:CommandNumber() == 0 then return end

	if dir < 0 then
		cmd:AddKey(C.InLeft)
	elseif dir > 0 then
		cmd:AddKey(C.InRight)
	end
end)











hook.Add("PlayerBindPress", "MRP_Lean.Keys", function(ply, bind, pressed, code)
	if not pressed or not code or code <= 0 then return end
	if code ~= MRP_Lean.GetKey("left") and code ~= MRP_Lean.GetKey("right") then return end
	if not MRP_Lean.Enabled() or not MRP_Lean.WeaponAllowed(ply:GetActiveWeapon()) then return end

	return true
end)

 






local function keyLabel(side)
	local code = MRP_Lean.GetKey(side)

	return code > 0 and MRP_Lean.KeyName(code) or nil
end

timer.Create("MRP_Lean.Hint", 2, 0, function()
	local cv = GetConVar("mrp_lean_hint_keys")
	if not cv or cv:GetBool() then return timer.Remove("MRP_Lean.Hint") end

	local ply = LocalPlayer()
	if not IsValid(ply) or not MRP_Lean.Enabled() then return end
	if not MRP_Lean.WeaponAllowed(ply:GetActiveWeapon()) then return end

	local l, r = keyLabel("left"), keyLabel("right")
	local text

	if l and r then
		text = ("Se pencher : %s à gauche, %s à droite. Pour changer de touches : {touche:gm_showspare2}, puis « Touches »."):format(l, r)
	else
		text = "Pour vous pencher derrière un angle, choisissez vos touches : {touche:gm_showspare2}, puis « Touches » (ou le menu {touche:+menu_context})."
	end

	MRP.Notify({ title = "Se pencher", text = text, kind = "info", icon = "eye", life = 10 })

	RunConsoleCommand("mrp_lean_hint_keys", "1")
	timer.Remove("MRP_Lean.Hint")
end)

