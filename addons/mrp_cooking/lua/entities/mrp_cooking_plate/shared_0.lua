-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_plate/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Assiette"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true














function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Customer")

	self:NetworkVar("String", 0, "Container")
	self:NetworkVar("String", 1, "Layers")
	self:NetworkVar("String", 2, "DishID")
	self:NetworkVar("String", 3, "Shape")

	self:NetworkVar("Entity", 2, "Oven")

	self:NetworkVar("Bool", 0, "Served")

	self:NetworkVar("Int", 0, "Stars")
	self:NetworkVar("Int", 1, "Energy")
	self:NetworkVar("Int", 2, "Price")
	self:NetworkVar("Int", 3, "Ticket")

	self:NetworkVar("Float", 0, "Born")
	self:NetworkVar("Float", 1, "ServedAt")
	self:NetworkVar("Float", 2, "LastLayer")
	self:NetworkVar("Float", 3, "Gone")
	self:NetworkVar("Float", 4, "Bake")
	self:NetworkVar("Float", 5, "MoveAt")

	self:NetworkVar("Vector", 0, "MoveFrom")
end

 
function ENT:GetSauce() return self:GetNW2String("MRPCooking.Sauce", "") end
function ENT:SetSauce(v) self:SetNW2String("MRPCooking.Sauce", v) end

 
function ENT:LayerList()
	local out = {}
	for part in string.gmatch(self:GetLayers(), "[^;]+") do
		 
		 
		local food, form, cooked, q, skin = part:match("^([%w_]+):([%w_]*):(%d):(%d+):?(%d*)$")
		if food then
			out[#out + 1] = { food = food, form = form ~= "" and form or nil, cooked = cooked == "1", q = tonumber(q) / 100, skin = tonumber(skin) }
		end
	end
	return out
end

