if GetStateMapId() == -1 then return end

local function SendBroadcastWithCheck(playerGUID, message, itemEntry, itemCount, acc)
	local player
	for _, p in ipairs(GetStateMap():GetPlayers()) do
		if p:GetGUIDLow() == GetGUIDLow(playerGUID) then player = p break end
	end
	local oldCount = player:GetItemCount(itemEntry)
	player:AddItem(itemEntry, itemCount)
	
	if not (player:GetItemCount(itemEntry) > oldCount) then
		print("Failed to award currency "..itemEntry.." to player "..player:GetGUIDLow().." acc "..acc)
		return -- Something went wrong - abort!
	end
	
	player:SendBroadcastMessage(message)
	print("Awarding currency "..itemEntry.." quantity "..itemCount.." to acc "..acc)
	player:Data():Set("TokenAwardPending", os.time() + 5) -- Keep the account-wide sync from reconciling against a table that does not include this award yet
	local newCount = player:GetItemCount(itemEntry)
	CharDBExecute("INSERT INTO ycore_yla.accountwide_currency (accountId, currencyId, count) VALUES (" .. acc .. ", " .. itemEntry .. ", " .. newCount .. ") ON DUPLICATE KEY UPDATE count = " .. newCount)
	if itemEntry == 20880 then
		CharDBExecute("UPDATE ycore_yla.account_currencies SET vp = 0 WHERE id = " .. acc)
		player:RegisterEvent(function(_, _, _, player)
			if not player:Data():Get("CurrSave") then
				player:Data():Set("CurrSave")
				player:SaveToDB()
			end
		end, 1000)
	else
		CharDBExecute("UPDATE ycore_yla.account_currencies SET dp = 0 WHERE id = " .. acc)
		player:RegisterEvent(function(_, _, _, player)
			if not player:Data():Get("CurrSave") then
				player:Data():Set("CurrSave")
				player:SaveToDB()
			end
		end, 1500)
	end
end

local function TokensOnLogin(event, player)
    if player:IsBot() then return end
    if player:Data():Get("LoginChecked") then return end
    local acc = player:GetAccountId()
    local playerGUID = player:GetGUID()
    local communitymessage = false
    local votemessage = false
   
    CharDBQueryAsync("SELECT dp, vp FROM ycore_yla.account_currencies WHERE id = " .. acc, function(query)
        local player
        for _, p in ipairs(GetStateMap():GetPlayers()) do
            if p:GetGUIDLow() == GetGUIDLow(playerGUID) then player = p break end
        end
 	    if not player then return end
 	    player:Data():Set("LoginChecked", true)
        if query then
            local dpValue = query:GetInt32(0)
            local vpValue = query:GetInt32(1)
            
            if dpValue and dpValue > 0 then
                CreateLuaEvent(function() 
                    SendBroadcastWithCheck(playerGUID, "You have been awarded " .. dpValue .. " Community Tokens. Thank you for supporting our community!", 19322, dpValue, acc)
                end, 3000, 1)
                communitymessage = true
            end
            
            if vpValue and vpValue > 0 then
                CreateLuaEvent(function() 
                    SendBroadcastWithCheck(playerGUID, "You have been awarded " .. vpValue .. " Vote Tokens, which can be redeemed for XP boosts, transmogs, and vanity items. Thank you for your vote!", 20880, vpValue, acc)
                end, 3000, 1)
                votemessage = true
            end
            
            if not (communitymessage or votemessage) then
                player:SendBroadcastMessage("Please remember to vote on Yggdrasilwow.com. Vote Tokens can be redeemed for XP boosts, transmogs, and vanity items.")
			end
		else
            player:SendBroadcastMessage("Please remember to vote on Yggdrasilwow.com. Vote Tokens can be redeemed for XP boosts, transmogs, and vanity items.")
        end
    end)
end

------------------------------------------------------------------------------------------------
-- Token on login awarder event registrations
------------------------------------------------------------------------------------------------

RegisterPlayerEvent(28, TokensOnLogin)

------------------------------------------------------------------------------------------------
-- End token on login awarder event registrations
------------------------------------------------------------------------------------------------