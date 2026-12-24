-- Run these first:

-- CHAR DB
--CREATE TABLE ycore_yla.character_gift_events (
--    guid INT NOT NULL,
--    EVENT VARCHAR(255) NOT NULL,
--    awarded BOOLEAN NOT NULL,
--    DATE DATETIME NOT NULL
--);


-- WORLD DB
--replace into `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`) values('41404','15','0','-1','Yggdrasil\'s Winter Veil Wish List','12333','4','0','0','1','0','0','0','-1','-1','70','0','0','0','0','0','0','0','0','1','1','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','32783','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','1','Yggdrasil\'s Grandfather Winter wishes you a happy Winter Veil! Use this item to select your Winter Veil present.','0','0','0','0','0','-1','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','-1','0','0','0','0','','0','0','0','0','0','1');

--DELETE FROM spell_linked_spell WHERE spell_trigger = 24707;

--replace into `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`) values('1072','0','5','-1','Sap of Yggdrasil','33681','4','134217728','0','1','0','0','0','32767','-1','65','1','0','0','0','0','0','0','0','0','20','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','24707','0','0','-1','0','11','1000','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','0','0','0','0','-1','0','-1','1','The sweet sap of Yggdrasil has an extraordinary ability to energize you. The sap is never fully consumed.','0','0','0','0','0','-1','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','-1','0','0','0','0','','0','0','0','0','0','12340');

local christmasGiftID = 41404
-- Async re-resolve: login (3) fires in the world state, but the DB callback
-- may land anywhere, and the player may have logged off meanwhile.
local function ResolveWinterPlayer(name)
    if not name then
        return nil
    end
    if GetStateMapId() == -1 then
        return GetPlayerByName(name)
    end
    for _, pl in pairs(GetStateMap():GetPlayers()) do
        if pl:GetName() == name then
            return pl
        end
    end
end


local function ShowWinterVeilMenu(player)
   player:GossipClearMenu()
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_misc_gift_01:32:32:-22:0|tGreetings, "..player:GetName().."!\n \nYggdrasil's Grandfather Winter has a few gifts you can choose between. Which gift would you like to receive?\n \n ", 0, 0)
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_potion_76:32:32:-22:0|tTwiggy's Tonic\n \nAn infinitely reusable 500 haste potion. Tastes a little like mulled wine.\n \n ", 0, 1, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/inv_potion_76:32:32:-22:0|tTwiggy's Tonic")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_scroll_05:32:32:-22:0|tTwiggy's Scroll of Wisdom\n \nGive you and your party infinite scroll buffs.\n \n ", 0, 2, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/inv_scroll_05:32:32:-22:0|tTwiggy's Scroll of Wisdom")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_drink_11:32:32:-22:0|tSap of Yggdrasil\n \nRestores 3% of your health and mana per second for 25 sec. Binds to account. Can be consumed infinitely.\n \n ", 0, 3, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/inv_drink_11:32:32:-22:0|tSap of Yggdrasil")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_feather_13:32:32:-22:0|tFeathers of Azeroth\n \nWrap any mount in the Feathers of Azeroth, permitting its flight in old world areas.\n \n ", 0, 4, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_Feather_01:32:32:-22:0|tFeathers of Azeroth")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_misc_coin_01:32:32:-22:0|t100 Gold\n \nA generous gift of gold to help you on your adventures.\n \n ", 0, 5, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/inv_misc_coin_01:32:32:-22:0|t100 Gold")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_scroll_05:32:32:-22:0|t5x Scroll of Limitless Enchanting\n \nUse these scrolls to choose new enchants for your items. Consumed on use.\n \n ", 0, 6, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/inv_scroll_05:32:32:-22:0|t5x Scroll of Limitless Enchanting")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_misc_toy_10:32:32:-22:0|tToy Train Set\n \nAll Aboard! Places a toy train set on the ground.\n \n ", 0, 7, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_ToysTrainset_01:32:32:-22:0|tToy Train Set")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_misc_head_clockworkgnome_01:32:32:-22:0|tWind-Up Train Wrecker\n \nPlaces a wrecked toy train on the ground.\n \n ", 0, 8, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_TrainWrecker_01:32:32:-22:0|tWind-Up Train Wrecker")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/INV_Misc_Toy_01:32:32:-22:0|tSteam Tonk Controller\n \nSummons a Steam Tonk.\n \n ", 0, 9, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_Toy_01:32:32:-22:0|tSteam Tonk Controller")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/INV_Misc_Idol_01:32:32:-22:0|tCarved Ogre Idol\n \nPlace the idol and dance.\n \n ", 0, 10, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_Idol_01:32:32:-22:0|tCarved Ogre Idol")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/inv_misc_head_murloc_01:32:32:-22:0|tMurloc Costume\n \nTurns you into a murloc.\n \n ", 0, 11, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_Costume_Murloc_01:32:32:-22:0|tMurloc Costume")
   player:GossipMenuAddItem(0, "|TInterface/ICONS/INV_Misc_DiscoBall_01:32:32:-22:0|tD.I.S.C.O.\n \nDancer's Integrated Sonic Celebration Oscillator.\n \n ", 0, 12, false, "Are you sure you want to select the following Winter Veil gift?\n\nThis will consume your wish list.\n \n|TInterface/ICONS/INV_Misc_DiscoBall_01:32:32:-22:0|tD.I.S.C.O.")
   player:GossipSendMenu(12, player, 1035980)
end

local function OnUseItem(event, player, item, target)
   ShowWinterVeilMenu(player)
   return false
end

local function OnGossipSelect(event, player, object, sender, intid, code, menu_id)
   if intid == 0 then
       ShowWinterVeilMenu(player)
       return false
   elseif intid == 1 then
       if player:GetLevel() < 70 then
           player:SendAreaTriggerMessage("You must be at least level 70 to receive this gift.")
           player:GossipComplete()
           return false
       end
       if player:HasItem(23578, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(23578, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 2 then
       if player:GetLevel() < 70 then
           player:SendAreaTriggerMessage("You must be at least level 70 to receive this gift.")
           player:GossipComplete()
           return false
       end
       if player:HasItem(41415, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(41415, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 3 then
       player:AddItem(1072, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 4 then
       if not (player:HasSpell(34091) or player:HasSpell(34090)) then
           player:SendAreaTriggerMessage("You must know how to fly (150% flying speed or faster) to receive this gift.")
           player:GossipComplete()
           return false
       end
       player:AddItem(20739, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 5 then
       player:ModifyMoney(1000000)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 6 then
       player:AddItem(4427, 5)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 7 then
       if player:HasItem(44606, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(44606, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 8 then
       if player:HasItem(45057, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(45057, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 9 then
       if player:HasItem(22728, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(22728, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 10 then
       if player:HasItem(49704, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(49704, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 11 then
       if player:HasItem(33079, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(33079, 1)
       player:RemoveItem(christmasGiftID, 1)
   elseif intid == 12 then
       if player:HasItem(38301, 1, true) then
           player:SendAreaTriggerMessage("You already have this item!")
           player:GossipComplete()
           return false
       end
       player:AddItem(38301, 1)
       player:RemoveItem(christmasGiftID, 1)
   end
   player:GossipComplete()
end

local function OnLogin(event, player)
    local name = player:GetName()
    local currentYear = tonumber(os.date("%Y"))
    local currentMonth = tonumber(os.date("%m"))
    local currentDay = tonumber(os.date("%d"))
    
    local isInRange = false
    if (currentYear == 2026 and currentMonth == 12 and currentDay >= 24)
        or (currentYear == 2027 and currentMonth == 1 and currentDay <= 24) then
        isInRange = true
    end
    
    if isInRange then
        local guid = player:GetGUIDLow()
        
        CharDBQueryAsync(string.format("SELECT guid FROM ycore_yla.character_gift_events WHERE guid = %d AND event = 'Veil2026'", guid), function(result)
            if not result then
                local player = ResolveWinterPlayer(name)
                if not player then return end
                if not player:HasItem(41404, 1, true) then
                    player:AddItem(41404, 1)
                end
                if player:HasItem(41404, 1) then
                    CharDBExecute(string.format("INSERT INTO ycore_yla.character_gift_events (guid, event, awarded, date) VALUES (%d, 'Veil2026', 1, '%s')", guid, os.date("%Y-%m-%d %H:%M:%S")))
                end
            end
        end)
    end
end

RegisterPlayerEvent(3, OnLogin)
RegisterItemEvent(christmasGiftID, 2, OnUseItem)
RegisterPlayerGossipEvent(1035980, 2, OnGossipSelect)