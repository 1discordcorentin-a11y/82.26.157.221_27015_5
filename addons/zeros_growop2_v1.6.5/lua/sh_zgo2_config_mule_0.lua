-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_mule.lua





zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Mules = {}

local function AddMule(data) return table.insert(zgo2.config.Mules,data) end

AddMule({
	 
	name = "Fernando",

	 
	cost = 3,

	 
	spillage = 10,  

	 
	speed = 1,

	 
	img = Material("materials/zerochain/zgo2/mules/Fernando.png", "noclamp smooth"),
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	










})
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

AddMule({
	name = "Emilia",
	cost = 5,
	spillage = 5,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Emilia.png", "noclamp smooth")
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

 
AddMule({
	name = "Frank",
	cost = 15,
	spillage = 1,
	speed = 5,
	img = Material("materials/zerochain/zgo2/mules/Frank.png", "noclamp smooth"),
	jobs = zgo2.config.Jobs.Pro,
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

AddMule({
	name = "High Tony",
	cost = 1,
	spillage = 25,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Tony.png", "noclamp smooth")
})


                                                                                                                                                                                                                                                                                                                                                                                                                                                        


 
if zgo2.config.Marketplace.DisableMules then
	zgo2.config.Mules[ 6666 ] = {
		name = "Generic",
		cost = 0,
		spillage = 0,
		speed = 15,
	}
end

