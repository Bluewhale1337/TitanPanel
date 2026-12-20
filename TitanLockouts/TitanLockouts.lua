TITAN_LOCKOUTS_ID = "Lockouts";
TITAN_LOCKOUTS_FREQUENCY = 60;

local function TitanPanelLockouts_GetCharKey()
	local playerName = UnitName("player");
	local realmName = GetRealmName();
	if (not playerName or not realmName or playerName == UNKNOWNOBJECT or playerName == UKNOWNBEING) then
		return nil, nil, nil;
	end
	return playerName .. "@" .. realmName, playerName, realmName;
end

function TitanPanelLockouts_GetActiveInstances(entry, now)
	local active = {};
	if (not entry or not entry.instances) then
		return active;
	end
	local checkTime = now or time();
	local i;
	local n = table.getn(entry.instances);
	for i = 1, n do
		local inst = entry.instances[i];
		if (inst and inst.expiresAt and inst.expiresAt > checkTime) then
			table.insert(active, inst);
		end
	end
	table.sort(active, function(a, b)
		if (a.expiresAt == b.expiresAt) then
			return (a.name or "") < (b.name or "");
		end
		return a.expiresAt < b.expiresAt;
	end);
	return active;
end

function TitanPanelLockouts_FormatTime(secs)
	if (not secs or secs < 0) then
		secs = 0;
	end
	local days = floor(secs / 86400);
	local hours = floor(mod(secs, 86400) / 3600);
	local mins = floor(mod(secs, 3600) / 60);
	if (days > 0) then
		return format("%dd %dh %dm", days, hours, mins);
	elseif (hours > 0) then
		return format("%dh %dm", hours, mins);
	else
		return format("%dm", mins);
	end
end

function TitanPanelLockoutsButton_OnLoad()
	this.registry = {
		id = TITAN_LOCKOUTS_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = "Lockouts",
		buttonTextFunction = "TitanPanelLockoutsButton_GetButtonText",
		tooltipTitle = "Instance Lockouts",
		tooltipTextFunction = "TitanPanelLockoutsButton_GetTooltipText",
		icon = "Interface\\Icons\\INV_Misc_Key_03",
		iconWidth = 16,
		frequency = TITAN_LOCKOUTS_FREQUENCY,
		savedVariables = {
			ShowIcon = 1,
			ShowLabelText = 1,
			ShowColoredText = 1,
			ShowAlts = 1,
			ShowAllRealms = TITAN_NIL,
			ShowInstanceID = 1,
		},
		onEnable = TitanPanelLockoutsButton_OnEnable,
		onDisable = TitanPanelLockoutsButton_OnDisable,
	};
end

function TitanPanelLockoutsButton_OnEnable()
	TitanPanelLockoutsButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelLockoutsButton:RegisterEvent("UPDATE_INSTANCE_INFO");
	RequestRaidInfo();
end

function TitanPanelLockoutsButton_OnDisable()
	TitanPanelLockoutsButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelLockoutsButton:RegisterEvent("UPDATE_INSTANCE_INFO");
	RequestRaidInfo();
end

function TitanPanelLockouts_UpdateData()
	if (not TitanSettings) then
		return;
	end
	local charKey, playerName, realmName = TitanPanelLockouts_GetCharKey();
	if (not charKey) then
		return;
	end
	if (not TitanSettings.Lockouts) then
		TitanSettings.Lockouts = {};
	end

	local _, englishClass = UnitClass("player");
	local now = time();
	local numInstances = GetNumSavedInstances();
	local instances = {};
	local i;
	for i = 1, numInstances do
		local name, id, reset = GetSavedInstanceInfo(i);
		if (name and reset and reset > 0) then
			table.insert(instances, {
				name = name,
				id = id,
				expiresAt = now + reset,
			});
		end
	end

	TitanSettings.Lockouts[charKey] = {
		name = playerName,
		realm = realmName,
		class = englishClass,
		level = UnitLevel("player"),
		updatedAt = now,
		instances = instances,
	};

	if (TitanModule_IsEnabled(TITAN_LOCKOUTS_ID)) then
		TitanPanelButton_UpdateButton(TITAN_LOCKOUTS_ID, 1);
	end
end

function TitanPanelLockoutsButton_OnEvent()
	if (event == "PLAYER_ENTERING_WORLD") then
		RequestRaidInfo();
	elseif (event == "UPDATE_INSTANCE_INFO") then
		TitanPanelLockouts_UpdateData();
	end
end

function TitanPanelLockoutsButton_OnClick(button)
	if (button == "LeftButton" and not IsShiftKeyDown()) then
		RequestRaidInfo();
		ToggleFriendsFrame(4);
	end
end

function TitanPanelLockoutsButton_GetButtonText(id)
	local charKey = TitanPanelLockouts_GetCharKey();
	local count = 0;
	if (TitanSettings and TitanSettings.Lockouts and charKey and TitanSettings.Lockouts[charKey]) then
		local active = TitanPanelLockouts_GetActiveInstances(TitanSettings.Lockouts[charKey], time());
		count = table.getn(active);
	end

	local valueText;
	if (count > 0) then
		if (TitanGetVar(TITAN_LOCKOUTS_ID, "ShowColoredText")) then
			valueText = TitanUtils_GetGreenText(count);
		else
			valueText = TitanUtils_GetHighlightText(count);
		end
	else
		if (TitanGetVar(TITAN_LOCKOUTS_ID, "ShowColoredText")) then
			if (GRAY_FONT_COLOR) then
				valueText = TitanUtils_GetColoredText("None", GRAY_FONT_COLOR);
			else
				valueText = "|cff808080None|r";
			end
		else
			valueText = TitanUtils_GetHighlightText("None");
		end
	end

	return "Lockouts: ", valueText;
end

local function TitanPanelLockouts_FormatInstanceLine(inst, now, showID)
	local label = inst.name or "Unknown";
	if (showID and inst.id) then
		label = label .. " (#" .. inst.id .. ")";
	end
	local remaining = TitanPanelLockouts_FormatTime((inst.expiresAt or now) - now);
	return TitanUtils_GetHighlightText(label) .. "\t" .. TitanUtils_GetGreenText(remaining);
end

function TitanPanelLockoutsButton_GetTooltipText()
	local now = time();
	local charKey, _, currentRealm = TitanPanelLockouts_GetCharKey();
	local showID = TitanGetVar(TITAN_LOCKOUTS_ID, "ShowInstanceID");
	local lines = {};

	local currentActive = {};
	if (TitanSettings and TitanSettings.Lockouts and charKey and TitanSettings.Lockouts[charKey]) then
		currentActive = TitanPanelLockouts_GetActiveInstances(TitanSettings.Lockouts[charKey], now);
	end

	local n = table.getn(currentActive);
	if (n > 0) then
		local i;
		for i = 1, n do
			table.insert(lines, TitanPanelLockouts_FormatInstanceLine(currentActive[i], now, showID));
		end
	else
		table.insert(lines, TitanUtils_GetNormalText("No active lockouts."));
	end

	if (TitanGetVar(TITAN_LOCKOUTS_ID, "ShowAlts") and TitanSettings and TitanSettings.Lockouts) then
		local showAllRealms = TitanGetVar(TITAN_LOCKOUTS_ID, "ShowAllRealms");
		local altList = {};
		local key, entry;
		for key, entry in pairs(TitanSettings.Lockouts) do
			if (key ~= charKey and entry and (showAllRealms or entry.realm == currentRealm)) then
				local active = TitanPanelLockouts_GetActiveInstances(entry, now);
				if (table.getn(active) > 0) then
					table.insert(altList, {
						key = key,
						entry = entry,
						active = active,
					});
				end
			end
		end

		table.sort(altList, function(a, b)
			return a.key < b.key;
		end);

		local numAlts = table.getn(altList);
		local aIdx;
		for aIdx = 1, numAlts do
			local alt = altList[aIdx];
			local entry = alt.entry;
			local headerName = entry.name or alt.key;
			if (showAllRealms and entry.realm) then
				headerName = headerName .. " - " .. entry.realm;
			end
			local color = entry.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class];
			local headerText;
			if (color) then
				headerText = TitanUtils_GetColoredText(headerName, color);
			else
				headerText = TitanUtils_GetHighlightText(headerName);
			end

			table.insert(lines, "");
			table.insert(lines, headerText);

			local instIdx;
			local instCount = table.getn(alt.active);
			for instIdx = 1, instCount do
				table.insert(lines, TitanPanelLockouts_FormatInstanceLine(alt.active[instIdx], now, showID));
			end
		end
	end

	table.insert(lines, "");
	table.insert(lines, TitanUtils_GetGreenText("Hint: Left-click to open Raid Info and refresh."));
	return table.concat(lines, "\n");
end

function TitanPanelLockouts_Refresh()
	RequestRaidInfo();
end

function TitanPanelLockouts_ClearChar()
	if (TitanSettings and TitanSettings.Lockouts and this.value) then
		TitanSettings.Lockouts[this.value] = nil;
	end
	TitanPanelButton_UpdateButton(TITAN_LOCKOUTS_ID, 1);
	TitanPanelRightClickMenu_Close();
end

function TitanPanelLockouts_ClearAll()
	if (TitanSettings) then
		TitanSettings.Lockouts = {};
	end
	TitanPanelButton_UpdateButton(TITAN_LOCKOUTS_ID, 1);
	TitanPanelRightClickMenu_Close();
end

function TitanPanelRightClickMenu_PrepareLockoutsMenu()
	if (UIDROPDOWNMENU_MENU_LEVEL == 2) then
		if (UIDROPDOWNMENU_MENU_VALUE == "ClearCharData") then
			TitanPanelRightClickMenu_AddTitle("Clear Character Data", UIDROPDOWNMENU_MENU_LEVEL);

			local keys = {};
			if (TitanSettings and TitanSettings.Lockouts) then
				local key;
				for key in pairs(TitanSettings.Lockouts) do
					table.insert(keys, key);
				end
			end
			table.sort(keys);

			local n = table.getn(keys);
			local info;
			if (n > 0) then
				local i;
				for i = 1, n do
					info = {};
					info.text = keys[i];
					info.value = keys[i];
					info.func = TitanPanelLockouts_ClearChar;
					info.notCheckable = 1;
					UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
				end
				TitanPanelRightClickMenu_AddSpacer(UIDROPDOWNMENU_MENU_LEVEL);
				info = {};
				info.text = "Clear All";
				info.func = TitanPanelLockouts_ClearAll;
				info.notCheckable = 1;
				UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			else
				info = {};
				info.text = "No saved data";
				info.disabled = 1;
				info.notCheckable = 1;
				UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			end
		end
		return;
	end

	TitanPanelRightClickMenu_AddTitle(TitanPlugins[TITAN_LOCKOUTS_ID].menuText);

	local info = {};
	info.text = "Refresh Lockouts";
	info.func = TitanPanelLockouts_Refresh;
	info.notCheckable = 1;
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleVar("Show Other Characters", TITAN_LOCKOUTS_ID, "ShowAlts");
	TitanPanelRightClickMenu_AddToggleVar("Show All Realms", TITAN_LOCKOUTS_ID, "ShowAllRealms");
	TitanPanelRightClickMenu_AddToggleVar("Show Instance IDs", TITAN_LOCKOUTS_ID, "ShowInstanceID");

	TitanPanelRightClickMenu_AddSpacer();
	info = {};
	info.text = "Clear Character Data";
	info.hasArrow = 1;
	info.value = "ClearCharData";
	info.notCheckable = 1;
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleColoredText(TITAN_LOCKOUTS_ID);
	TitanPanelRightClickMenu_AddToggleLabelText(TITAN_LOCKOUTS_ID);
	TitanPanelRightClickMenu_AddToggleIcon(TITAN_LOCKOUTS_ID);
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_LOCKOUTS_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
