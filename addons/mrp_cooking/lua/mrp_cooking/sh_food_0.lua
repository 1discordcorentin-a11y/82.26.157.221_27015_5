-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_food.lua



































local C = MRP_Cooking
local M = C.FoodMdl

C.Foods = {
	tomate = {
		name = "Tomate", model = M("tomate"), units = 1, stack = 2.3,
		forms = {
			{ id = "rondelles", name = "Tomate en rondelles", verb = "Trancher", cuts = 6, portions = 3,
			  portion = M("tomate_rondelle"), stack = 0.25, portionName = "Rondelles de tomate" },
		},
	},
	oignon = {
		name = "Oignon rouge", model = M("oignon"), units = 1, stack = 2.3,
		forms = {
			{ id = "emince", name = "Oignon émincé", verb = "Émincer", cuts = 8, portions = 4,
			  portion = M("oignon_emince"), stack = 0.33, portionName = "Oignon émincé" },
		},
	},
	laitue = {
		name = "Laitue", model = M("laitue"), units = 1, stack = 5,
		forms = {
			{ id = "emince", name = "Laitue émincée", verb = "Émincer", cuts = 7, portions = 4,
			  portion = M("laitue_emincee"), stack = 0.062, portionName = "Laitue émincée" },
		},
	},
	steak = {
		name = "Steak haché", model = M("steak"), units = 2, stack = 0.78,
		 
		cook = { perSecond = 1 / 20 },
	},
	 
	 
	pain_bas = { name = "Pain (base)", model = M("pain_bas"), units = 0, stack = 0.87 },
	pain_haut = { name = "Pain (chapeau)", model = M("pain_haut"), units = 1, stack = 1.9 },
	 
	cheddar = { name = "Cheddar", model = M("cheddar"), units = 1, stack = 0.12, melts = true, melted = M("cheddar_fondu") },

	 
	pate_pizza = {
		name = "Pâte à pizza", model = M("pate_pizza"), units = 1, stack = 1, roll = true,
		look = { kind = "ball", r = 2.1, color = Color(236, 214, 170) },
	},
	sauce_tomate = {
		name = "Sauce tomate", model = M("sauce_tomate"), units = 1, stack = 0.1,
		forms = {
			{ id = "nappe", name = "Sauce tomate nappée", pour = true, portions = 1, stack = 0.1, portionName = "Sauce tomate nappée" },
		},
	},
	mozzarella = {
		name = "Mozzarella", model = M("mozzarella"), units = 1, stack = 1.5,
		look = { kind = "block", size = Vector(2.78, 2.48, 1.8), color = Color(246, 244, 236) },
		forms = {
			{ id = "des", name = "Mozzarella en dés", verb = "Couper", cuts = 5, portions = 4,
			  portion = M("mozzarella_des"), stack = 0.45, portionName = "Mozzarella en dés",
			  look = { kind = "cubes", n = 7, size = 0.55, spread = 1.3, color = Color(246, 244, 236) } },
		},
	},

	 
	pates = {
		name = "Pâtes sèches", model = M("pates_seches"), units = 1, stack = 1,
		look = { kind = "sticks", n = 16, length = 9, r = 0.9, color = Color(238, 206, 120) },
		 
		 
		boil = { perSecond = 1 / 24, stick = 1 / 8 },
		forms = {
			{ id = "cuites", name = "Pâtes cuites", cooked = true, portions = 1, portion = M("pates_cuites"), stack = 1.2,
			  portionName = "Pâtes cuites", look = { kind = "nest", r = 2.4, h = 1.2, color = Color(242, 214, 140) } },
		},
	},
	viande_hachee = {
		name = "Viande hachée", model = M("viande_hachee"), units = 2, stack = 0.8,
		look = { kind = "mince", r = 2.2, h = 1.1, color = Color(196, 86, 96) },
		 
		 
		cook = { perSecond = 1 / 18, mode = "stir", stick = 1 / 7 },
		forms = {
			{ id = "bolo", name = "Sauce bolognaise", cooked = true, portions = 1, portion = M("sauce_bolo"), stack = 0.9,
			  portionName = "Sauce bolognaise", look = { kind = "dome", r = 2, h = 0.9, color = Color(150, 52, 34) } },
		},
	},
}

 
C.PizzaLook = {
	dough = Color(236, 214, 170), baked = Color(214, 160, 84), burnt = Color(70, 46, 30),
	sauce = Color(178, 36, 26), peel = Color(168, 124, 76),
}






C.FridgeItems = {
	{ id = "tomate", name = "Tomate", foods = { "tomate" }, units = 1 },
	{ id = "oignon", name = "Oignon", foods = { "oignon" }, units = 1 },
	{ id = "laitue", name = "Laitue", foods = { "laitue" }, units = 1 },
	{ id = "steak", name = "Steak haché", foods = { "steak" }, units = 2 },
	{ id = "pain", name = "Pain à burger", foods = { "pain_bas", "pain_haut" }, units = 1 },
	{ id = "cheddar", name = "Cheddar", foods = { "cheddar" }, units = 1 },
	{ id = "pate_pizza", name = "Pâte à pizza", foods = { "pate_pizza" }, units = 1 },
	{ id = "sauce_tomate", name = "Sauce tomate", foods = { "sauce_tomate" }, units = 1 },
	{ id = "mozzarella", name = "Mozzarella", foods = { "mozzarella" }, units = 1 },
	{ id = "pates", name = "Pâtes sèches", foods = { "pates" }, units = 1 },
	{ id = "viande_hachee", name = "Viande hachée", foods = { "viande_hachee" }, units = 2 },
}

function C.Food(id) return C.Foods[id] end

 
function C.FoodForm(id, formId)
	local f = C.Foods[id]
	if not f or not f.forms then return nil end
	for i, form in ipairs(f.forms) do
		if form.id == formId then return form, i end
	end
end

 
function C.Cuttable(id)
	local f = C.Foods[id]
	if not f or not f.forms then return false end
	for _, form in ipairs(f.forms) do
		if form.cuts then return true end
	end
	return false
end

 
function C.CutForm(id)
	local f = C.Foods[id]
	for i, form in ipairs(f and f.forms or {}) do
		if form.cuts then return form, i end
	end
end

 
function C.Cookable(id)
	local f = C.Foods[id]
	return f ~= nil and (f.cook ~= nil or f.boil ~= nil)
end

 
 
 
local delivered = {}






function C.FoodModel(id, formId, portion)
	local f = C.Foods[id]
	if not f then return nil end

	local form = formId and formId ~= "" and C.FoodForm(id, formId)
	local model, look = f.model, f.look

	if portion and form and form.portion then model, look = form.portion, form.look end

	if delivered[model] then return model, nil end
	if not file.Exists(model, "GAME") then return model, look end

	delivered[model] = true
	return model, nil
end

 
function C.MeltedModel(id)
	local f = C.Foods[id]
	local model = f and f.melted
	if not model then return nil end
	if delivered[model] then return model end
	if not file.Exists(model, "GAME") then return nil end

	delivered[model] = true
	return model
end

 
function C.FoodLabel(id, formId, portion)
	local f = C.Foods[id]
	if not f then return id end
	local form = formId ~= "" and C.FoodForm(id, formId)
	if form then return portion and (form.portionName or form.name) or form.name end
	return f.name
end

 
function C.StackHeight(id, formId)
	local form = formId ~= "" and C.FoodForm(id, formId)
	if form then return form.stack end
	local f = C.Foods[id]
	return f and f.stack or 1
end

 
function C.LookBounds(look)
	if not look then return Vector(-2, -2, 0), Vector(2, 2, 2) end
	local k = look.kind
	if k == "ball" then return Vector(-look.r, -look.r, 0), Vector(look.r, look.r, look.r * 1.7) end
	if k == "block" then return Vector(-look.size.x / 2, -look.size.y / 2, 0), Vector(look.size.x / 2, look.size.y / 2, look.size.z) end
	if k == "cubes" then local e = look.spread + look.size return Vector(-e, -e, 0), Vector(e, e, look.size * 1.6) end
	if k == "sticks" then return Vector(-look.length / 2, -look.r * 1.2, 0), Vector(look.length / 2, look.r * 1.2, look.r * 2.2) end
	if k == "nest" or k == "dome" then return Vector(-look.r, -look.r, 0), Vector(look.r, look.r, look.h + 0.3) end
	if k == "mince" then return Vector(-look.r, -look.r, 0), Vector(look.r, look.r, look.h + 0.4) end
	return Vector(-2, -2, 0), Vector(2, 2, 2)
end

 
function C.PortionModel(id, formId)
	return C.FoodModel(id, formId, true)
end

