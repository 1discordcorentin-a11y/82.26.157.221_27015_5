-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/cl_menu.lua









MRP_Lean = MRP_Lean or {}

local GROUP = "Combat"

local function register()
	if not MRP.Keys then return end

	MRP.Keys.Register({
		id = "lean_left", group = GROUP, order = 10,
		label = "Pencher à gauche", help = "Arme à feu en main",
		convar = MRP_Lean.KeyConVar("left"),
	})

	MRP.Keys.Register({
		id = "lean_right", group = GROUP, order = 20,
		label = "Pencher à droite", help = "Arme à feu en main",
		convar = MRP_Lean.KeyConVar("right"),
	})

	MRP.Keys.Option({
		id = "lean_toggle", group = GROUP, order = 30,
		label = "Pencher : mode bascule",
		help = "Une pression penche, la suivante redresse",
		convar = "mrp_lean_toggle",
	})
end

register()

 
function MRP_Lean.KeyName(code)
	if MRP.Keys then return MRP.Keys.Name(code) end

	return string.upper(input.GetKeyName(code) or tostring(code))
end

function MRP_Lean.OpenMenu()
	if MRP.Keys then MRP.Keys.Open(GROUP) end
end

concommand.Add("mrp_lean", MRP_Lean.OpenMenu)

