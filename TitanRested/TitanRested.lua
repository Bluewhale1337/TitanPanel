TITAN_RESTED_ID = "Rested";
TITAN_RESTED_FREQUENCY = 60;
TITAN_RESTED_MAX_LEVEL = 60;
TITAN_RESTED_RATE_RESTING = 5 / 28800;
TITAN_RESTED_RATE_WILD = 5 / 115200;

local TITAN_RESTED_COLOR_YELLOW = { r = 1, g = 0.82, b = 0 };
local TITAN_RESTED_COLOR_ORANGE = { r = 1, g = 0.5, b = 0 };
local TITAN_RESTED_COLOR_RESTING = { r = 0.5, g = 0.8, b = 1 };

function TitanPanelRestedButton_OnLoad()
	this.registry = {
		id = TITAN_RESTED_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = "Rested",
		buttonTextFunction = "TitanPanelRestedButton_GetButtonText",
		tooltipTitle = "Rested XP",
		tooltipTextFunction = "TitanPanelRestedButton_GetTooltipText",
		icon = "Interface\\Icons\\Spell_Nature_Sleep",
		iconWidth = 16,
		frequency = TITAN_RESTED_FREQUENCY,
		savedVariables = {
			ShowIcon = 1,
			ShowLabelText = 1,
			ShowColoredText = 1,
			RestedCap = 112,
			ShowRestingTag = 1,
			ShowCappedAltCount = 1,
			ShowMaxLevel = TITAN_NIL,
			ShowAllRealms = TITAN_NIL,
		},
		onEnable = TitanPanelRestedButton_OnEnable,
		onDisable = TitanPanelRestedButton_OnDisable,
	};
end

function TitanPanelRestedButton_OnEnable()
	TitanPanelRestedButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelRestedButton:RegisterEvent("PLAYER_UPDATE_RESTING");
	TitanPanelRestedButton:RegisterEvent("UPDATE_EXHAUSTION");
	TitanPanelRestedButton:RegisterEvent("PLAYER_XP_UPDATE");
	TitanPanelRestedButton:RegisterEvent("PLAYER_LEVEL_UP");
	TitanPanelRestedButton:RegisterEvent("PLAYER_LOGOUT");
	TitanPanelRested_SaveCurrentChar();
end

function TitanPanelRestedButton_OnDisable()
	TitanPanelRestedButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelRestedButton:RegisterEvent("PLAYER_LOGOUT");
	TitanPanelRested_SaveCurrentChar();
end

function TitanPanelRestedButton_OnEvent()
	if (event == "PLAYER_LOGOUT") then
		TitanPanelRested_SaveCurrentChar();
		return;
	end
	if (event == "PLAYER_ENTERING_WORLD" or
			event == "PLAYER_UPDATE_RESTING" or
			event == "UPDATE_EXHAUSTION" or
			event == "PLAYER_XP_UPDATE" or
			event == "PLAYER_LEVEL_UP") then
		TitanPanelRested_SaveCurrentChar();
		if (TitanModule_IsEnabled(TITAN_RESTED_ID)) then
			TitanPanelButton_UpdateButton(TITAN_RESTED_ID, 1);
		end
	end
end

function TitanPanelRested_GetCap()
	return TitanGetVar(TITAN_RESTED_ID, "RestedCap") or 112;
end

function TitanPanelRested_GetCurrentCharKey()
	local playerName = UnitName("player");
	local realmName = GetRealmName();
	if (not playerName or playerName == "" or playerName == UNKNOWNOBJECT or playerName == UKNOWNBEING) then
		return nil, nil, nil;
	end
	if (not realmName or realmName == "") then
		return nil, nil, nil;
	end
	return playerName .. "@" .. realmName, playerName, realmName;
end

function TitanPanelRested_SaveCurrentChar()
	if (not TitanSettings) then
		return;
	end
	local charKey, playerName, realmName = TitanPanelRested_GetCurrentCharKey();
	if (not charKey) then
		return;
	end
	if (type(TitanSettings.Rested) ~= "table") then
		TitanSettings.Rested = {};
	end

	local _, englishClass = UnitClass("player");
	local level = UnitLevel("player") or 1;
	if (event == "PLAYER_LEVEL_UP" and arg1) then
		local newLevel = tonumber(arg1);
		if (newLevel and newLevel > level) then
			level = newLevel;
		end
	end
	local xp = UnitXP("player") or 0;
	local maxXP = UnitXPMax("player") or 0;
	local restedXP = GetXPExhaustion() or 0;
	local restedPct = 0;
	if (level < TITAN_RESTED_MAX_LEVEL and maxXP > 0) then
		restedPct = (restedXP / maxXP) * 100;
	end
	local isResting = IsResting();

	TitanSettings.Rested[charKey] = {
		name = playerName,
		realm = realmName,
		class = englishClass,
		level = level,
		xp = xp,
		maxXP = maxXP,
		restedXP = restedXP,
		restedPct = restedPct,
		isResting = isResting and 1 or nil,
		zone = GetZoneText() or "",
		savedAt = time(),
	};
end

function TitanPanelRested_GetLiveStatus(cap)
	local level = UnitLevel("player") or 1;
	local xp = UnitXP("player") or 0;
	local maxXP = UnitXPMax("player") or 0;
	local restedXP = GetXPExhaustion() or 0;
	local isResting = IsResting();
	local isMax = (level >= TITAN_RESTED_MAX_LEVEL) or (maxXP <= 0);
	local livePct = 0;
	local etaSeconds = 0;

	if (not isMax) then
		livePct = (restedXP / maxXP) * 100;
		if (livePct > cap) then
			livePct = cap;
		elseif (livePct < 0) then
			livePct = 0;
		end
		local rate = isResting and TITAN_RESTED_RATE_RESTING or TITAN_RESTED_RATE_WILD;
		if (livePct < cap) then
			etaSeconds = (cap - livePct) / rate;
		end
	end

	return level, xp, maxXP, restedXP, livePct, isResting, isMax, etaSeconds;
end

function TitanPanelRested_GetProjectedEntry(entry, cap, now)
	local level = entry.level or 1;
	local maxXP = entry.maxXP or 0;
	local isMax = (level >= TITAN_RESTED_MAX_LEVEL) or (maxXP <= 0);
	if (isMax) then
		return true, 0, 0;
	end

	local elapsed = max(0, now - (entry.savedAt or now));
	local rate = entry.isResting and TITAN_RESTED_RATE_RESTING or TITAN_RESTED_RATE_WILD;
	local projectedPct = min(cap, (entry.restedPct or 0) + elapsed * rate);
	if (projectedPct < 0) then
		projectedPct = 0;
	end
	local etaSeconds = (projectedPct >= cap) and 0 or ((cap - projectedPct) / rate);
	return false, projectedPct, etaSeconds;
end

function TitanPanelRested_ColorPctText(text, pct, cap)
	if (pct >= cap or pct >= 75) then
		return TitanUtils_GetGreenText(text);
	elseif (pct >= 25) then
		return TitanUtils_GetColoredText(text, TITAN_RESTED_COLOR_YELLOW);
	elseif (pct > 0) then
		return TitanUtils_GetColoredText(text, TITAN_RESTED_COLOR_ORANGE);
	else
		return TitanUtils_GetColoredText(text, GRAY_FONT_COLOR);
	end
end

function TitanPanelRested_GetCappedAltCount(cap, now)
	if (not TitanSettings or type(TitanSettings.Rested) ~= "table") then
		return 0;
	end
	local currentKey, _, currentRealm = TitanPanelRested_GetCurrentCharKey();
	local showAllRealms = TitanGetVar(TITAN_RESTED_ID, "ShowAllRealms");
	local count = 0;

	for key, entry in TitanSettings.Rested do
		if (key ~= currentKey and type(entry) == "table") then
			if (showAllRealms or entry.realm == currentRealm) then
				local isMax, projectedPct = TitanPanelRested_GetProjectedEntry(entry, cap, now);
				if (not isMax and projectedPct >= cap) then
					count = count + 1;
				end
			end
		end
	end
	return count;
end

function TitanPanelRestedButton_GetButtonText(id)
	local cap = TitanPanelRested_GetCap();
	local now = time();
	local _, _, _, _, livePct, isResting, isMax = TitanPanelRested_GetLiveStatus(cap);
	local showColored = TitanGetVar(TITAN_RESTED_ID, "ShowColoredText");
	local cappedAlts = 0;
	if (TitanGetVar(TITAN_RESTED_ID, "ShowCappedAltCount")) then
		cappedAlts = TitanPanelRested_GetCappedAltCount(cap, now);
	end

	local valueText;
	if (isMax) then
		if (showColored) then
			valueText = TitanUtils_GetColoredText("Max", GRAY_FONT_COLOR);
		else
			valueText = TitanUtils_GetHighlightText("Max");
		end
	else
		local pctStr = format("%.0f%%", livePct);
		if (livePct >= cap) then
			pctStr = pctStr .. " (Cap)";
		end
		if (showColored) then
			valueText = TitanPanelRested_ColorPctText(pctStr, livePct, cap);
		else
			valueText = TitanUtils_GetHighlightText(pctStr);
		end
		if (TitanGetVar(TITAN_RESTED_ID, "ShowRestingTag") and isResting) then
			if (showColored) then
				valueText = valueText .. TitanUtils_GetColoredText(" zzz", TITAN_RESTED_COLOR_RESTING);
			else
				valueText = valueText .. " zzz";
			end
		end
	end

	if (cappedAlts > 0) then
		local badge = " [" .. cappedAlts .. " Cap]";
		if (showColored) then
			valueText = valueText .. TitanUtils_GetGreenText(badge);
		else
			valueText = valueText .. TitanUtils_GetHighlightText(badge);
		end
	end

	return "Rested: ", valueText;
end

local function TitanPanelRested_FormatClassName(name, englishClass)
	if (RAID_CLASS_COLORS and englishClass and RAID_CLASS_COLORS[englishClass]) then
		return TitanUtils_GetColoredText(name, RAID_CLASS_COLORS[englishClass]);
	end
	return TitanUtils_GetHighlightText(name);
end

function TitanPanelRestedButton_GetTooltipText()
	local cap = TitanPanelRested_GetCap();
	local now = time();
	local level, xp, maxXP, restedXP, livePct, isResting, isMax, etaSeconds = TitanPanelRested_GetLiveStatus(cap);
	local currentKey, _, currentRealm = TitanPanelRested_GetCurrentCharKey();

	local levelLine;
	local restedLine;
	local statusLine = "Status:\t" .. (isResting and TitanUtils_GetGreenText("Resting (Inn/City)") or TitanUtils_GetNormalText("Not Resting"));
	local etaLine;

	if (isMax) then
		levelLine = "Level:\t" .. TitanUtils_GetHighlightText(level .. " (Max)");
		restedLine = "Rested XP:\t" .. TitanUtils_GetColoredText("Max Level", GRAY_FONT_COLOR);
		etaLine = "Cap (" .. cap .. "%):\t" .. TitanUtils_GetColoredText("N/A", GRAY_FONT_COLOR);
	else
		local xpPct = (xp / maxXP) * 100;
		levelLine = "Level:\t" .. TitanUtils_GetHighlightText(format("%d (%.1f%% XP)", level, xpPct));
		restedLine = "Rested XP:\t" .. TitanPanelRested_ColorPctText(format("%d / %d (%.1f%%)", restedXP, maxXP, livePct), livePct, cap);
		if (livePct >= cap) then
			etaLine = "Cap (" .. cap .. "%):\t" .. TitanUtils_GetGreenText("Capped");
		else
			etaLine = "Cap (" .. cap .. "%):\t" .. TitanUtils_GetHighlightText(TitanUtils_GetAbbrTimeText(floor(etaSeconds)));
		end
	end

	local lines = {
		levelLine,
		restedLine,
		statusLine,
		etaLine,
	};

	if (TitanSettings and type(TitanSettings.Rested) == "table") then
		local showAllRealms = TitanGetVar(TITAN_RESTED_ID, "ShowAllRealms");
		local showMaxLevel = TitanGetVar(TITAN_RESTED_ID, "ShowMaxLevel");
		local rows = {};

		for key, entry in TitanSettings.Rested do
			if (type(entry) == "table" and (showAllRealms or entry.realm == currentRealm)) then
				local rowMax, rowPct, rowEta, rowLevel, rowResting;
				if (key == currentKey) then
					rowMax = isMax;
					rowPct = livePct;
					rowEta = etaSeconds;
					rowLevel = level;
					rowResting = isResting;
				else
					rowMax, rowPct, rowEta = TitanPanelRested_GetProjectedEntry(entry, cap, now);
					rowLevel = entry.level or 1;
					rowResting = entry.isResting;
				end

				if (not rowMax or showMaxLevel) then
					table.insert(rows, {
						key = key,
						name = entry.name or key,
						realm = entry.realm or "",
						class = entry.class,
						level = rowLevel,
						isMax = rowMax,
						pct = rowPct,
						eta = rowEta,
						isResting = rowResting,
						sortPct = rowMax and -1 or rowPct,
					});
				end
			end
		end

		if (table.getn(rows) > 0) then
			table.sort(rows, function(a, b)
				if (a.sortPct ~= b.sortPct) then
					return a.sortPct > b.sortPct;
				end
				return a.name < b.name;
			end);

			table.insert(lines, "");
			table.insert(lines, TitanUtils_GetNormalText("Characters"));

			local i;
			for i = 1, table.getn(rows) do
				local row = rows[i];
				local leftText = TitanPanelRested_FormatClassName(row.name, row.class) ..
					TitanUtils_GetNormalText(" (Lvl " .. row.level .. ")");
				if (showAllRealms and row.realm ~= "" and row.realm ~= currentRealm) then
					leftText = leftText .. TitanUtils_GetColoredText(" [" .. row.realm .. "]", GRAY_FONT_COLOR);
				end
				if (row.isResting and not row.isMax) then
					leftText = leftText .. TitanUtils_GetColoredText(" (zzz)", TITAN_RESTED_COLOR_RESTING);
				end

				local rightText;
				if (row.isMax) then
					rightText = TitanUtils_GetColoredText("Max", GRAY_FONT_COLOR);
				else
					local pctText = TitanPanelRested_ColorPctText(format("%.0f%%", row.pct), row.pct, cap);
					if (row.pct >= cap) then
						rightText = pctText .. " " .. TitanUtils_GetGreenText("[Capped]");
					else
						rightText = pctText .. " " .. TitanUtils_GetNormalText("(" .. TitanUtils_GetAbbrTimeText(floor(row.eta)) .. ")");
					end
				end

				table.insert(lines, leftText .. "\t" .. rightText);
			end
		end
	end

	return table.concat(lines, "\n");
end

function TitanPanelRested_SetCap()
	if (this.value) then
		TitanSetVar(TITAN_RESTED_ID, "RestedCap", this.value);
		TitanPanelButton_UpdateButton(TITAN_RESTED_ID, 1);
	end
	TitanPanelRightClickMenu_Close();
end

function TitanPanelRested_RemoveChar()
	if (this.value and TitanSettings and type(TitanSettings.Rested) == "table") then
		TitanSettings.Rested[this.value] = nil;
		TitanPanelButton_UpdateButton(TITAN_RESTED_ID, 1);
	end
	TitanPanelRightClickMenu_Close();
end

function TitanPanelRightClickMenu_PrepareRestedMenu()
	if (UIDROPDOWNMENU_MENU_LEVEL == 2) then
		if (UIDROPDOWNMENU_MENU_VALUE == "RestedCap") then
			TitanPanelRightClickMenu_AddTitle("Rested Cap", UIDROPDOWNMENU_MENU_LEVEL);
			local cap = TitanPanelRested_GetCap();

			local info = {};
			info.text = "112% (Default)";
			info.value = 112;
			info.func = TitanPanelRested_SetCap;
			info.checked = (cap == 112);
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

			info = {};
			info.text = "150% (Standard)";
			info.value = 150;
			info.func = TitanPanelRested_SetCap;
			info.checked = (cap == 150);
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
		elseif (UIDROPDOWNMENU_MENU_VALUE == "RemoveCharacter") then
			TitanPanelRightClickMenu_AddTitle("Remove Character", UIDROPDOWNMENU_MENU_LEVEL);
			local keys = {};
			if (TitanSettings and type(TitanSettings.Rested) == "table") then
				for key in TitanSettings.Rested do
					table.insert(keys, key);
				end
			end
			table.sort(keys);

			if (table.getn(keys) == 0) then
				local info = {};
				info.text = "No saved characters";
				info.disabled = 1;
				info.notCheckable = 1;
				UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			else
				local i;
				for i = 1, table.getn(keys) do
					local key = keys[i];
					local info = {};
					info.text = key;
					info.value = key;
					info.func = TitanPanelRested_RemoveChar;
					info.notCheckable = 1;
					UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
				end
			end
		end
		return;
	end

	TitanPanelRightClickMenu_AddTitle(TitanPlugins[TITAN_RESTED_ID].menuText);

	local info = {};
	info.text = "Rested Cap";
	info.hasArrow = 1;
	info.value = "RestedCap";
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleVar("Show Resting Tag (zzz)", TITAN_RESTED_ID, "ShowRestingTag");
	TitanPanelRightClickMenu_AddToggleVar("Show Capped Alts on Bar", TITAN_RESTED_ID, "ShowCappedAltCount");
	TitanPanelRightClickMenu_AddToggleVar("Show Max-Level Alts", TITAN_RESTED_ID, "ShowMaxLevel");
	TitanPanelRightClickMenu_AddToggleVar("Show All Realms", TITAN_RESTED_ID, "ShowAllRealms");
	TitanPanelRightClickMenu_AddSpacer();

	info = {};
	info.text = "Remove Character";
	info.hasArrow = 1;
	info.value = "RemoveCharacter";
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleColoredText(TITAN_RESTED_ID);
	TitanPanelRightClickMenu_AddToggleLabelText(TITAN_RESTED_ID);
	TitanPanelRightClickMenu_AddToggleIcon(TITAN_RESTED_ID);
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_RESTED_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
