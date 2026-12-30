local AIO = require("AIO")

local CustomShop = AIO.AddHandlers("CustomShop", {})

local TOKEN_ITEMS = {
    ["Community Tokens"] = 19322,
    ["Vote Tokens"] = 20880,
    ["Activity Tokens"] = 37742,
}

-- Gift box entries, one per ribbon color. Keep in sync with clientShop.lua.
local GIFT_COLORS = {
    { name = "Red", itemID = 5043 },
    { name = "Blue", itemID = 5044 },
    { name = "Green", itemID = 17305 },
    { name = "Purple", itemID = 17308 },
}

-- Marker stored in the gift item's text so the open hook can recognise it.
local GIFT_MARKER = "yggdrasil-gift"

local GIFT_LETTER_ITEM_ID = 1492
local NOTE_MAX_LENGTH = 200

-- Store spells that only a specific class can use (mirrors PurchaseSpell).
local CLASS_RESTRICTED_SPELLS = {
    [28271] = 8,
    [28272] = 8,
    [61025] = 8,
    [61305] = 8,
    [61721] = 8,
    [61780] = 8,
}

if GetStateMapId() == -1 then -- World state only, avoids concurrent DDL from map states
    CharDBExecute([[
        CREATE TABLE IF NOT EXISTS ycore_yla.store_gifts (
            gift_item_guid INT UNSIGNED NOT NULL,
            item_entry INT UNSIGNED NOT NULL DEFAULT 0,
            item_count INT UNSIGNED NOT NULL DEFAULT 0,
            spell_id INT UNSIGNED NOT NULL DEFAULT 0,
            note TEXT NOT NULL,
            sender_guid INT UNSIGNED NOT NULL DEFAULT 0,
            sender_name VARCHAR(64) NOT NULL DEFAULT '',
            created_at INT UNSIGNED NOT NULL DEFAULT 0,
            claimed_by INT UNSIGNED NOT NULL DEFAULT 0,
            claimed_at INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (gift_item_guid)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])

    WorldDBExecute([[
        REPLACE INTO `item_template` VALUES
        (1492,0,8,-1,'Gift Letter',7798,1,0,0,1,0,0,0,-1,-1,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,-1,0,-1,0,0,0,0,-1,0,-1,0,0,0,0,-1,0,-1,0,0,0,0,-1,0,-1,0,0,0,0,-1,0,-1,0,'A letter accompanying a gift.',0,0,1,0,0,-1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,-1,0,0,0,0,'',0,0,0,0,0,12340);
    ]])
end

local itemsInfo = {
    [0] = {
        -- Home tab
        { id = 1072, name = "Sap of Yggdrasil", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 25 },
        { id = 44728, name = "Potion of Yggdrasil Rejuvenation", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 25 },
        { id = 23578, name = "Twiggy's Tonic", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 25 },
        { id = 41415, name = "Twiggy's Wisdom", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 25 },
        { id = 20739, name = "Feathers of Azeroth", itemType = "item", quantity = "1", costType = "Vote Tokens",    cost = 150 },
        { id = 20739, name = "Feathers of Azeroth", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 15 },
        { id = 17890, name = "Druid Medallion", itemType = "item", quantity = "1", costType = "Vote Tokens",    cost = 50 },
        { id = 17890, name = "Druid Medallion", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 10 },
        { id = 23162, name = "Trunk of Yggdrasil", itemType = "item", quantity = "1", costType = "Vote Tokens",    cost = 100 },
        { id = 23162, name = "Trunk of Yggdrasil", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 15 },
        { id = 5041, name = "Demonic Scroll", itemType = "item", quantity = "1", costType = "Vote Tokens",    cost = 25 },
        { id = 5041, name = "Demonic Scroll", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 5 },
        { id = 4427, name = "Enchant Scroll", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 2 },
        -- Gift wrappers
        { id = 5042, name = "Red Ribboned Wrapping Paper", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 5 },
        { id = 5048, name = "Blue Ribboned Wrapping Paper", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 5 },
        { id = 17304, name = "Green Ribboned Wrapping Paper", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 5 },
        { id = 17307, name = "Purple Ribboned Wrapping Paper", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 5 },
    },
    [1] = {
        --  Spells tab
        { id = 7, name = "Suicide",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 427, name = "Tele Monastery",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 32819, name = "Worgen Form",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 28271, name = "Polymorph: Turtle",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 28272, name = "Polymorph: Pig",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 61025, name = "Polymorph: Snake",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 61305, name = "Polymorph: Black Cat",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 61721, name = "Polymorph: Rabbit",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 61780, name = "Polymorph: Turkey",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 8041, name = "Serpent Form",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 3329, name = "Frog Form",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24717, name = "Costume",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24737, name = "Costume",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24718, name = "Costume",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24719, name = "Costume",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24724, name = "Costume",  itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
    },
    [2] = {
        --  Raid tab
        { id = 49634, name = "Yggdrasil Drums of the Wild", itemType = "item", quantity = "1", costType = "Activity Tokens",    cost = 50 },
        { id = 49633, name = "Yggdrasil Drums of Kings", itemType = "item", quantity = "1", costType = "Activity Tokens",    cost = 50 },
        { id = 29530, name = "Yggdrasil Drums of Speed", itemType = "item", quantity = "1", costType = "Activity Tokens",    cost = 50 },
        { id = 49632, name = "Yggdrasil Runescroll of Fortitude", itemType = "item", quantity = "20", costType = "Activity Tokens",    cost = 50 },
        { id = 25886, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 23771, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 23770, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100},
        { id = 23769, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100},
        { id = 23768, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100},
        { id = 49634, name = "Yggdrasil Drums of the Wild", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 2 },
        { id = 49633, name = "Yggdrasil Drums of Kings", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 2 },
        { id = 29530, name = "Yggdrasil Drums of Speed", itemType = "item", quantity = "1", costType = "Community Tokens",    cost = 2 },
        { id = 49632, name = "Yggdrasil Runescroll of Fortitude", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 2 },
        { id = 25886, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 5 },
        { id = 23771, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 5 },
        { id = 23770, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 5 },
        { id = 23769, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 5 },
        { id = 23768, name = "Raid Flare", itemType = "item", quantity = "20", costType = "Community Tokens",    cost = 5 },
    },
    [3] = {
        -- Toys tab
        { id = 52253, name = "Lamenters",  itemType = "item", quantity = "1", costType = "Community Tokens", cost = 100 },
        { id = 54452, name = "Ethereal Portal",  itemType = "item", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 33223, name = "Fishing Chair",  itemType = "item", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 37710, name = "Crashin' Thrashin'",  itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 25 },
        { id = 54343, name = "Crashin' Thrashin'",  itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 25 },
        { id = 46709, name = "Crashin' Thrashin'",  itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 25 },
        { id = 22728, name = "Crashin' Thrashin'",  itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 25 },
    },
    [4] = {
        -- Mounts tab
        { id = 54860, name = "X-53", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 100 },
        { id = 51960, name = "Frost Wyrm Mount", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 3363, name = "Nether Drake", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 54811, name = "Celestial Steed", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 35226, name = "X-51 X-TREME", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 50 },
        { id = 35225, name = "X-51", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 33225, name = "Swift Spectral Tiger", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 43599, name = "Big Blizzard Bear", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 38576, name = "Big Battle Bear", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 24576, name = "Chromatic Taxi", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 25 },
        { id = 33224, name = "Spectral Tiger", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 32420, name = "Old Crappy McWeaksauce", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 10790, name = "Tiger", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 10788, name = "Leopard", itemType = "spell", quantity = "1", costType = "Community Tokens", cost = 10 },
    },
    [5] = {
        -- Pets tab
        { id = 38050, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 100 },
        { id = 49693, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 13582, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 13583, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 13584, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 25535, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 33816, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 48527, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 20371, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 20651, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 22114, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 46802, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 32233, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 32616, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 32617, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 32622, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 33818, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 35349, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 35350, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 33993, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 34955, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 39656, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 41133, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 43517, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 43698, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49662, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49663, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 45180, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 46767, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49646, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 54847, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 54857, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 56806, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49665, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 21168, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 19055, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 19054, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 18964, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 45942, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 32588, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 34493, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 34492, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 34518, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 34519, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 37297, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 37298, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49343, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 54810, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 38658, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 19450, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 11903, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        { id = 49362, name = "pet", itemType = "item", quantity = "1", costType = "Vote Tokens", cost = 50 },
        -- Community Token pets
        { id = 38050, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 10 },
        { id = 49693, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 13582, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 13583, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 13584, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 25535, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 33816, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 48527, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 20371, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 20651, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 22114, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 46802, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 32233, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 32616, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 32617, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 32622, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 33818, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 35349, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 35350, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 33993, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 34955, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 39656, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 41133, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 43517, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 43698, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49662, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49663, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 45180, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 46767, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49646, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 54847, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 54857, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 56806, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49665, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 21168, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 19055, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 19054, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 18964, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 45942, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 32588, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 34493, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 34492, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 34518, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 34519, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 37297, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 37298, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49343, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 54810, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 38658, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 19450, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 11903, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        { id = 49362, name = "pet", itemType = "item", quantity = "1", costType = "Community Tokens", cost = 5 },
        -- Activity Token pets (common rarity)
        { id = 11903, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 18964, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 19054, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 19055, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 19450, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 21168, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 45942, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
        { id = 49362, name = "pet", itemType = "item", quantity = "1", costType = "Activity Tokens", cost = 250 },
    },
    [6] = { -- example
        { id = 33447,   name = "Super Healing Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 150 },
        { id = 33448,   name = "Super Mana Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 150 },
        { id = 22849,   name = "Armor Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 22839,   name = "China Flame Cap", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 22838,   name = "Haste Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 22837,   name = "Heroic Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 5631,   name = "Rage Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 9036,   name = "Magic Resistance Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 9030,   name = "Restorative Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 2459,   name = "Swiftness Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 3823,   name = "Invis Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 5634,   name = "Free Action Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 5632,   name = "Flee Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 100 },
        { id = 22829,   name = "Super Healing Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 50 },
        { id = 22832,   name = "Super Mana Potion", itemType = "item", quantity = "20", costType = "Activity Tokens", cost = 50 },
        { id = 33447,   name = "Super Healing Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 15 },
        { id = 33448,   name = "Super Mana Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 15 },
        { id = 22849,   name = "Armor Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 22839,   name = "China Flame Cap", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 22838,   name = "Haste Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 22837,   name = "Heroic Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 5631,   name = "Rage Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 9036,   name = "Magic Resistance Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 9030,   name = "Restorative Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 2459,   name = "Swiftness Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 3823,   name = "Invis Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 5634,   name = "Free Action Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 5632,   name = "Flee Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 10 },
        { id = 22829,   name = "Super Healing Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 5 },
        { id = 22832,   name = "Super Mana Potion", itemType = "item", quantity = "20", costType = "Community Tokens", cost = 5 },
    },

}

local STORE_ITEM_NAMES = {}

for _, tabItems in pairs(itemsInfo) do
    for _, entry in ipairs(tabItems) do
        local itemID = tonumber(entry.id)
        if itemID then
            local template = GetItemTemplate(itemID)
            STORE_ITEM_NAMES[tostring(itemID)] = (template and template:GetName()) or entry.name
        end
    end
end

for _, itemID in pairs(TOKEN_ITEMS) do
    itemID = tonumber(itemID)
    if itemID and not STORE_ITEM_NAMES[tostring(itemID)] then
        local template = GetItemTemplate(itemID)
        if template then
            STORE_ITEM_NAMES[tostring(itemID)] = template:GetName()
        end
    end
end

local PURCHASE_COOLDOWN = 2

local purchaseVerification = {}
local purchaseCooldown = {}

local function GetStoreEntry(serviceID)
    local tab, index = tostring(serviceID):match("^(%-?%d+):(%d+)$")
    if not tab then
        return nil
    end

    tab = tonumber(tab)
    index = tonumber(index)

    local tabItems = itemsInfo[tab]
    if not tabItems then
        return nil
    end

    return tabItems[index]
end

local function GetPlayerCurrency(player, costType)
    if costType == "Gold" then
        return player:GetCoinage()
    elseif costType == "Honor Tokens" then
        return player:GetHonorPoints()
    elseif costType == "Arena Tokens" then
        return player:GetArenaPoints()
    end

    local itemID = TOKEN_ITEMS[costType]
    if itemID then
        return player:GetItemCount(itemID)
    end

    return nil
end

local function DeductPlayerCurrency(player, costType, totalCost)
    if costType == "Gold" then
        player:ModifyMoney(-totalCost)
    elseif costType == "Honor Tokens" then
        player:SetHonorPoints(player:GetHonorPoints() - totalCost)
    elseif costType == "Arena Tokens" then
        player:SetArenaPoints(player:GetArenaPoints() - totalCost)
    else
        local itemID = TOKEN_ITEMS[costType]
        if itemID then
            player:RemoveItem(itemID, totalCost)
        end
    end
end

local function IsClassAllowed(player, allowableClass)
    if not allowableClass or allowableClass <= 0 then
        return true
    end

    return bit_and(allowableClass, 2 ^ (player:GetClass() - 1)) ~= 0
end

local CLASS_NAMES = {
    [1] = "Warrior",
    [2] = "Paladin",
    [3] = "Hunter",
    [4] = "Rogue",
    [5] = "Priest",
    [6] = "Death Knight",
    [7] = "Shaman",
    [8] = "Mage",
    [9] = "Warlock",
    [11] = "Druid",
}

local function GetClassName(classID)
    return CLASS_NAMES[classID] or ("class " .. tostring(classID))
end

-- 0 and 0xFFFFFFFF (-1 in the DB) mean all classes.
local function GetAllowableClassNames(allowableClass)
    if not allowableClass or allowableClass == 0 or allowableClass == 4294967295 then
        return nil
    end

    -- Plural names, for "only for Mages" messages.
    local names = {}
    for classID = 1, 11 do
        if CLASS_NAMES[classID] and bit_and(allowableClass, 2 ^ (classID - 1)) ~= 0 then
            table.insert(names, CLASS_NAMES[classID] .. "s")
        end
    end

    if #names == 0 then
        return nil
    end

    return table.concat(names, ", ")
end

local function CreateGift(player, entry, giftColor, giftNote)
    local color = GIFT_COLORS[giftColor]
    if not color then
        return player:SendBroadcastMessage("Invalid gift color.")
    end

    local itemID = tonumber(entry.id)
    local quantity = tonumber(entry.quantity)
    local costType = entry.costType
    local totalCost = tonumber(entry.cost)

    local note = ""
    if giftNote then
        note = string.sub(giftNote, 1, NOTE_MAX_LENGTH)
        if note:gsub("%s", "") == "" then
            note = ""
        end
    end

    local itemEntry, itemCount, spellID = 0, 0, 0
    if entry.itemType == "item" then
        itemEntry = itemID
        itemCount = quantity
    else
        spellID = itemID
    end

    local gift = player:AddItem(color.itemID, 1)
    if not gift or gift:GetCount() ~= 1 then
        return player:SendBroadcastMessage("Unable to add the gift to your inventory.")
    end

    gift:SetText(GIFT_MARKER, false)
    gift:SetGiftCreator(player)

    CharDBExecute(
        "INSERT INTO ycore_yla.store_gifts (gift_item_guid, item_entry, item_count, spell_id, note, sender_guid, sender_name, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        gift:GetGUIDLow(),
        itemEntry,
        itemCount,
        spellID,
        note,
        player:GetGUIDLow(),
        player:GetName(),
        os.time()
    )

    DeductPlayerCurrency(player, costType, totalCost)

    player:SendBroadcastMessage("You created a " .. color.name .. " gift. Send or trade it to someone whenever you like.")
end

local function FormatGold(totalCost)
    local gold = math.floor(totalCost / 10000)
    local silver = math.floor((totalCost - gold * 10000) / 100)
    local copper = totalCost - gold * 10000 - silver * 100
    return gold .. "g " .. silver .. "s " .. copper .. "c"
end

local function PurchaseItem(player, itemID, quantity, totalCost, costType)
    -- Direct purchases are class-restricted; gift purchases skip this function.
    local template = GetItemTemplate(itemID)
    if template and not IsClassAllowed(player, template:GetAllowableClass()) then
        player:SendBroadcastMessage(
            "This item is only for " .. (GetAllowableClassNames(template:GetAllowableClass()) or "another class") .. ". You can still buy it as a gift."
        )
        return
    end

    local guid = player:GetGUIDLow()
    local initialCount = player:GetItemCount(itemID) or 0

    local added = player:AddItem(itemID, quantity)
    if not added then
        player:SendBroadcastMessage("Unable to add this item to your inventory.")
        return
    end

    purchaseVerification[guid] = {
        itemID = itemID,
        initialCount = initialCount,
        expectedCount = initialCount + quantity,
        quantity = quantity,
        totalCost = totalCost,
        costType = costType,
    }

    player:RegisterEvent(function(eventId, delay, repeats, player)
        local data = purchaseVerification[guid]
        purchaseVerification[guid] = nil

        if not data then
            return
        end

        local currentCount = player:GetItemCount(data.itemID) or 0
        if currentCount >= data.expectedCount then
            DeductPlayerCurrency(player, data.costType, data.totalCost)

            local itemLink = GetItemLink(data.itemID) or ("item " .. data.itemID)
            if data.costType == "Gold" then
                player:SendBroadcastMessage(
                    "You have purchased " .. data.quantity .. "x " .. itemLink .. " for " .. FormatGold(data.totalCost)
                )
            else
                player:SendBroadcastMessage(
                    "You have purchased "
                    .. data.quantity
                    .. "x "
                    .. itemLink
                    .. " for "
                    .. data.totalCost
                    .. " "
                    .. data.costType
                    .. "."
                )
            end
        else
            player:SendBroadcastMessage("You can't purchase more of this item.")
        end
    end, 500, 1)
end

local function PurchaseSpell(player, spellID, totalCost, costType)
    if player:HasSpell(spellID) then
        player:SendBroadcastMessage("You already have this spell.")
        return
    end

    if spellID == 28271 or spellID == 28272 or spellID == 61025 or spellID == 61305 or spellID == 61721 or spellID == 61780 then
        if not (player:GetClass() == 8) then
            player:SendBroadcastMessage("This spell is only for Mages. You can still buy it as a gift.")
            return
        end
    end

    DeductPlayerCurrency(player, costType, totalCost)
    player:LearnSpell(spellID)

    if costType == "Gold" then
        player:SendBroadcastMessage("You have purchased a spell for " .. FormatGold(totalCost) .. ".")
    else
        player:SendBroadcastMessage("You have purchased a spell for " .. totalCost .. " " .. costType .. ".")
    end
end

function CustomShop.addItemOrSpell(player, serviceID, giftColor, giftNote)
    local guid = player:GetGUIDLow()
    local now = os.time()

    if purchaseCooldown[guid] and purchaseCooldown[guid] > now then
        return
    end
    purchaseCooldown[guid] = now + PURCHASE_COOLDOWN

    local entry = GetStoreEntry(serviceID)
    if not entry then
        return player:SendBroadcastMessage("Invalid purchase request.")
    end

    local itemID = tonumber(entry.id)
    local itemType = entry.itemType
    local quantity = tonumber(entry.quantity)
    local costType = entry.costType
    local totalCost = tonumber(entry.cost)

    if not itemID or not quantity or not totalCost or quantity < 1 or totalCost < 1 then
        return player:SendBroadcastMessage("Invalid purchase request.")
    end

    if itemType ~= "item" and itemType ~= "spell" then
        return player:SendBroadcastMessage("Invalid purchase request.")
    end

    local playerCurrency = GetPlayerCurrency(player, costType)
    if not playerCurrency or playerCurrency < totalCost then
        return player:SendBroadcastMessage("You don't have enough currency to purchase this item.")
    end

    if giftColor and giftColor > 0 then
        CreateGift(player, entry, giftColor, giftNote)
    elseif itemType == "item" then
        PurchaseItem(player, itemID, quantity, totalCost, costType)
    else
        PurchaseSpell(player, itemID, totalCost, costType)
    end
end

function CustomShop.getStoreNames(player)
    AIO.Handle(player, "CustomShopClient", "StoreNames", STORE_ITEM_NAMES)
end

function CustomShop.openStoreSearch(player, search)
    player:SendAddonMessage("StoreOpenSearch", tostring(search or ""), 7, player)
end

local function BuildGiftLetterText(player, itemEntry, spellID, note, senderName)
    local enclosed
    if itemEntry > 0 then
        local template = GetItemTemplate(itemEntry)
        enclosed = (template and template:GetName()) or ("item " .. itemEntry)
    elseif spellID > 0 then
        local spellInfo = GetSpellInfo(spellID)
        enclosed = (spellInfo and spellInfo:GetName()) or ("spell " .. spellID)
    else
        enclosed = "nothing"
    end

    local text = "Gift from "
        .. ((senderName and senderName ~= "") and senderName or "someone")
        .. " to "
        .. player:GetName()
        .. "\nEnclosed: "
        .. enclosed

    if note ~= "" then
        text = text .. "\n\n" .. note
    end

    return text
end

-- Gifts are wrapped items carrying GIFT_MARKER in their text. Opening one
-- sends CMSG_OPEN_ITEM, which is intercepted here before the core unwraps it.
local function OnOpenItem(event, packet, player)
    if not player then
        return true
    end

    local item = player:GetItemByPos(packet:ReadUByte(), packet:ReadUByte())
    if not item or item:GetText() ~= GIFT_MARKER then
        return true
    end

    local itemGuid = item:GetGUID()
    local giftGuid = item:GetGUIDLow()
    local playerName = player:GetName()

    CharDBQueryAsync(
        "SELECT item_entry, item_count, spell_id, note, sender_name FROM ycore_yla.store_gifts WHERE gift_item_guid = "
            .. giftGuid
            .. " AND claimed_by = 0",
        function(result)
            if not result then
                return
            end

            local itemEntry = result:GetUInt32(0)
            local itemCount = result:GetUInt32(1)
            local spellID = result:GetUInt32(2)
            local note = result:GetString(3)
            local senderName = result:GetString(4)

            local opener = GetPlayerByName(playerName)
            if not opener then
                return
            end

            local gift = opener:GetItemByGUID(itemGuid)
            if not gift then
                return
            end

            if itemEntry > 0 then
                local template = GetItemTemplate(itemEntry)
                if template then
                    if not IsClassAllowed(opener, template:GetAllowableClass()) then
                        opener:SendBroadcastMessage(
                            "This gift is only for " .. (GetAllowableClassNames(template:GetAllowableClass()) or "another class") .. "."
                        )
                        return
                    end

                    local maxCount = template:GetMaxCount()
                    if maxCount and maxCount > 0 and (opener:GetItemCount(itemEntry, true) + itemCount) > maxCount then
                        opener:SendBroadcastMessage("You already have this gift.")
                        return
                    end
                end
            end

            if spellID > 0 then
                if opener:HasSpell(spellID) then
                    opener:SendBroadcastMessage("You already know this gift's spell.")
                    return
                end

                local requiredClass = CLASS_RESTRICTED_SPELLS[spellID]
                if requiredClass and opener:GetClass() ~= requiredClass then
                    opener:SendBroadcastMessage("This gift is only for " .. GetClassName(requiredClass) .. "s.")
                    return
                end
            end

            local playerGuid = opener:GetGUIDLow()
            CharDBExecute(
                "UPDATE ycore_yla.store_gifts SET claimed_by = ?, claimed_at = ? WHERE gift_item_guid = ? AND claimed_by = 0",
                playerGuid,
                os.time(),
                giftGuid
            )

            CharDBQueryAsync(
                "SELECT claimed_by FROM ycore_yla.store_gifts WHERE gift_item_guid = " .. giftGuid,
                function(claim)
                    if not claim or claim:GetUInt32(0) ~= playerGuid then
                        return
                    end

                    local receiver = GetPlayerByName(playerName)
                    if not receiver then
                        CharDBExecute(
                            "UPDATE ycore_yla.store_gifts SET claimed_by = 0, claimed_at = 0 WHERE gift_item_guid = ? AND claimed_by = ?",
                            giftGuid,
                            playerGuid
                        )
                        return
                    end

                    local box = receiver:GetItemByGUID(itemGuid)
                    if not box then
                        CharDBExecute(
                            "UPDATE ycore_yla.store_gifts SET claimed_by = 0, claimed_at = 0 WHERE gift_item_guid = ? AND claimed_by = ?",
                            giftGuid,
                            playerGuid
                        )
                        return
                    end

                    if itemEntry > 0 then
                        local granted = receiver:AddItem(itemEntry, itemCount)
                        if not granted or granted:GetCount() < itemCount then
                            if granted then
                                receiver:RemoveItem(granted, granted:GetCount())
                            end

                            CharDBExecute("UPDATE ycore_yla.store_gifts SET claimed_by = 0, claimed_at = 0 WHERE gift_item_guid = ?", giftGuid)
                            receiver:SendBroadcastMessage("You have no room for this gift.")
                            return
                        end
                    end

                    if spellID > 0 then
                        receiver:LearnSpell(spellID)
                    end

                    local letterText = BuildGiftLetterText(receiver, itemEntry, spellID, note, senderName)
                    local letter = receiver:AddItem(GIFT_LETTER_ITEM_ID, 1)
                    if letter then
                        letter:SetText(letterText)
                    else
                        receiver:SendBroadcastMessage(letterText)
                    end

                    receiver:RemoveItem(box, 1)
                    CharDBExecute("DELETE FROM ycore_yla.store_gifts WHERE gift_item_guid = ?", giftGuid)
                    receiver:SendBroadcastMessage("You opened your gift.")
                end
            )
        end
    )

    return false
end

local function OnGiftRemove(event, player, item)
    if not item or item:GetText() ~= GIFT_MARKER then
        return
    end

    CharDBExecute("DELETE FROM ycore_yla.store_gifts WHERE gift_item_guid = ?", item:GetGUIDLow())
end

if GetStateMapId() == -1 then
    RegisterPacketEvent(0x0AC, 5, OnOpenItem) -- CMSG_OPEN_ITEM, PACKET_EVENT_ON_PACKET_RECEIVE
    CharDBExecute([[
        CREATE TABLE IF NOT EXISTS ycore_yla.store_gifts (
            gift_item_guid INT UNSIGNED NOT NULL,
            item_entry INT UNSIGNED NOT NULL DEFAULT 0,
            item_count INT UNSIGNED NOT NULL DEFAULT 0,
            spell_id INT UNSIGNED NOT NULL DEFAULT 0,
            note TEXT NOT NULL,
            sender_guid INT UNSIGNED NOT NULL DEFAULT 0,
            sender_name VARCHAR(64) NOT NULL DEFAULT '',
            created_at INT UNSIGNED NOT NULL DEFAULT 0,
            claimed_by INT UNSIGNED NOT NULL DEFAULT 0,
            claimed_at INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (gift_item_guid)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
else
    for _, color in ipairs(GIFT_COLORS) do
        RegisterItemEvent(color.itemID, 5, OnGiftRemove) -- ITEM_EVENT_ON_REMOVE
    end
end
