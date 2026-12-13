-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_hooks.lua














hook.Add("zgo2.Shop.CanBuy","zgo2.Shop.CanBuy.test",function(ply,item_data)
	 
	 
end)




hook.Add("zgo2.Shop.OverwriteSpawnLimit","zgo2.Shop.OverwriteSpawnLimit.test",function(ply,item_data,spawnlimit)
	 
	 
end)

if SERVER then
	


	hook.Add("zgo2.Marketplace.OnCargoSold","zgo2.Marketplace.OnCargoSold.test",function(ply,MarketplaceID,cargo_name,cargo_amount,cargo_value,cargo_data)

	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	


	hook.Add("zgo2.NPC.OnQuickSell","zgo2.NPC.OnQuickSell.test",function(ply,weed_id,weed_amount,weed_value)

	end)

	


	hook.Add("zgo2.Shop.OnPurchase","zgo2.Shop.OnPurchase.test",function(ply,data)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	end)

	


	hook.Add("zgo2.Shop.OnSell","zgo2.Shop.OnSell.test",function(ply,data,price)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	end)

	


	hook.Add("zgo2.SplicedPlant.PreventDeletion","zgo2.SplicedPlant.PreventDeletion.test",function(id)
		












	end)

	




	hook.Add("zgo2.Backpack.AllowPickup","zgo2.Backpack.AllowPickup.test",function(ply,ent)

		




	end)
end

if CLIENT then
	


	hook.Add("zgo2.Marketplace.OnCargoUpdate","zgo2.Marketplace.OnCargoUpdate.Test",function(MarketplaceID)

	end)

	


	hook.Add("zgo2.Marketplace.OnTransferCreated","zgo2.Marketplace.OnTransferCreated.Test",function(TransferID)
                                                                                                                                                                                                                                                                                                                                                                                                                                                        

	end)
end

