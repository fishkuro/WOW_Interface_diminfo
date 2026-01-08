-- 父级框架
local panel = CreateFrame("Frame", nil, UIParent)

-- 创建信息基本框架
local Stat = CreateFrame("Frame", "social")
Stat:EnableMouse(true)
Stat:SetFrameStrata("BACKGROUND")
Stat:SetFrameLevel(3)
	
-- 创建文字，请到ConfidiminifoG.lua修改字体、大小、位置
local Text  = panel:CreateFontString(nil, "OVERLAY")
Text:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
Text:SetPoint("LEFT", diminfopanel, "RIGHT", -140, 0)
Stat:SetAllPoints(Text)

-- 在线人数	
local function OnEvent()
	local friend = 0
    local friendtotal = GetNumFriends()
	local guildonline, guildtotal = 0, GetNumGuildMembers(true)
	local hasguild = GetGuildInfo("player")
    
	for i=1, friendtotal do
		local friendconnected = select(5, GetFriendInfo(i))
		if friendconnected then
			friend = friend + 1
		end
	end	

	for i = 0, guildtotal do 
		local guildconnected = select(9, GetGuildRosterInfo(i)) 
		if guildconnected then 
			guildonline = guildonline + 1 
		end 
	end

	
	if hasguild then
		Text:SetText(SOCIALS..friend.."/"..guildonline)
	else
		Text:SetText(SOCIALS..friend.."/"..NOT_APPLICABLE)
	end

	this:SetAllPoints(Text)
end

-- 鼠标提示
Stat:SetScript("OnEnter", function()
	local guildName, guildRank = GetGuildInfo("player")
	local guildonline, guildtotal = 0, GetNumGuildMembers(true)
	local guildMotD = GetGuildRosterMOTD()
	local guildinfotext = GetGuildInfoText()
	
	for i = 0, guildtotal do 
		local guildconnected = select(9, GetGuildRosterInfo(i)) 
		if guildconnected then 
			guildonline = guildonline + 1 
		end 
	end
	
	GameTooltip:SetOwner(this, "ANCHOR_BOTTOMRIGHT", 0, -10)	
	GameTooltip:ClearLines()
	GameTooltip:AddLine("社交")
	GameTooltip:AddLine("左键:好友", .3, 1, .6)
	
	if guildName then
		GameTooltip:AddLine("右键:公会", .3, 1, .6)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine("公会："..guildName,nil, nil, nil, 5)		--避免长公会名，最长显示5行
		GameTooltip:AddLine("人数："..guildonline.."/"..guildtotal)
		GameTooltip:AddLine(RANK..": ".."|cffffffff"..guildRank)
		-- 公会今日信息
		if guildMotD ~= "" then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(GUILD_MOTD)
			GameTooltip:AddLine(guildMotD, 0, .8 , 1, 20)			--最长显示20行
		end
		--公会信息
		if guildinfotext ~= "" then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine("公会信息")
			GameTooltip:AddLine(guildinfotext, 0, .8, 1, 30)				--最长显示30行
		end
	else
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine("您还没有公会")
	end
	GameTooltip:Show()
end)
	
Stat:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)

-- 每10秒更新公会在线人数
Stat:SetScript("OnUpdate", function()
    if ( this.tick or 10) > GetTime() then
		return
	else
		this.tick = GetTime() + 10
	end
	
	GuildRoster()
end)

-- 左键点击打开好友列表
Stat:SetScript("OnMouseUp", function()
	if arg1 == "LeftButton" then 
		ToggleFriendsFrame(1)
	else
		if IsInGuild() then
			if not GuildFrame then
				LoadAddOn("Blizzard_GuildUI")
			end
			ToggleFriendsFrame(3)
		end
	end
end)

Stat:RegisterEvent("PLAYER_ENTERING_WORLD")
Stat:RegisterEvent("FRIENDLIST_UPDATE")
Stat:RegisterEvent("GUILD_ROSTER_UPDATE")
Stat:RegisterEvent("PLAYER_GUILD_UPDATE")
Stat:SetScript("OnEvent", OnEvent)