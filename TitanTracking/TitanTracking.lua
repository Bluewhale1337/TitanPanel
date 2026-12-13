TITAN_TRACKING_ID = "Tracking";
TITAN_TRACKING_DEFAULT_ICON = "Interface\\Icons\\Ability_Tracking";

local TITAN_TRACKING_WHITELIST = {
	["Find Herbs"] = true,
	["Find Minerals"] = true,
	["Find Treasure"] = true,
	["Track Beasts"] = true,
	["Track Humanoids"] = true,
	["Track Undead"] = true,
	["Track Hidden"] = true,
	["Track Elementals"] = true,
	["Track Demons"] = true,
	["Track Giants"] = true,
	["Track Dragonkin"] = true,
	["Sense Undead"] = true,
	["Sense Demons"] = true,
};

TitanTracking_Spells = {};
local TitanTracking_Scanned = false;

function TitanPanelTrackingButton_OnLoad()
	this.registry = {
		id = TITAN_TRACKING_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = "Tracking",
		buttonTextFunction = "TitanPanelTrackingButton_GetButtonText",
		tooltipTitle = "Tracking",
		tooltipTextFunction = "TitanPanelTrackingButton_GetTooltipText",
		icon = TITAN_TRACKING_DEFAULT_ICON,
		iconWidth = 16,
		savedVariables = {
			ShowIcon = 1,
			ShowLabelText = 1,
			ShowColoredText = 1,
			HideMinimapTracking = TITAN_NIL,
		},
		onEnable = TitanPanelTrackingButton_OnEnable,
		onDisable = TitanPanelTrackingButton_OnDisable,
	};
end

function TitanPanelTrackingButton_OnEnable()
	TitanPanelTrackingButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelTrackingButton:RegisterEvent("PLAYER_AURAS_CHANGED");
	TitanPanelTrackingButton:RegisterEvent("SPELLS_CHANGED");
	TitanPanelTrackingButton:RegisterEvent("LEARNED_SPELL_IN_TAB");
	TitanPanelTracking_ScanSpells();
	TitanPanelTracking_Refresh();
	TitanPanelTracking_UpdateMinimapFrame();
end

function TitanPanelTrackingButton_OnDisable()
	TitanPanelTrackingButton:UnregisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelTrackingButton:UnregisterEvent("PLAYER_AURAS_CHANGED");
	TitanPanelTrackingButton:UnregisterEvent("SPELLS_CHANGED");
	TitanPanelTrackingButton:UnregisterEvent("LEARNED_SPELL_IN_TAB");
	if (MiniMapTrackingFrame and GetTrackingTexture()) then
		MiniMapTrackingFrame:Show();
	end
end

function TitanPanelTracking_ScanSpells()
	TitanTracking_Spells = {};
	local seen = {};
	local numTabs = GetNumSpellTabs() or 0;
	local tab;
	for tab = 1, numTabs do
		local _, _, offset, numSpells = GetSpellTabInfo(tab);
		if (offset and numSpells and numSpells > 0) then
			local i;
			for i = offset + 1, offset + numSpells do
				local name = GetSpellName(i, BOOKTYPE_SPELL);
				if (name and TITAN_TRACKING_WHITELIST[name] and not seen[name]) then
					seen[name] = true;
					table.insert(TitanTracking_Spells, {
						index = i,
						name = name,
						texture = GetSpellTexture(i, BOOKTYPE_SPELL),
					});
				end
			end
		end
	end
	TitanTracking_Scanned = true;
end

function TitanPanelTracking_GetActiveName(activeTex)
	if (not activeTex) then
		return "None", false;
	end
	if (not TitanTracking_Scanned) then
		TitanPanelTracking_ScanSpells();
	end
	local count = table.getn(TitanTracking_Spells);
	local i;
	for i = 1, count do
		local spell = TitanTracking_Spells[i];
		if (spell.texture == activeTex) then
			return spell.name, true;
		end
	end
	return "Active", true;
end

function TitanPanelTracking_UpdateMinimapFrame()
	if (not MiniMapTrackingFrame) then
		return;
	end
	if (TitanModule_IsEnabled(TITAN_TRACKING_ID) and TitanGetVar(TITAN_TRACKING_ID, "HideMinimapTracking")) then
		MiniMapTrackingFrame:Hide();
	elseif (GetTrackingTexture()) then
		MiniMapTrackingFrame:Show();
	end
end

function TitanPanelTracking_Refresh()
	local activeTex = GetTrackingTexture();
	if (TitanPlugins and TitanPlugins[TITAN_TRACKING_ID]) then
		TitanPlugins[TITAN_TRACKING_ID].icon = activeTex or TITAN_TRACKING_DEFAULT_ICON;
	end
	TitanPanelButton_UpdateButton(TITAN_TRACKING_ID, 1);
end

function TitanPanelTrackingButton_OnEvent()
	if (event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB") then
		TitanPanelTracking_ScanSpells();
		TitanPanelTracking_Refresh();
	elseif (event == "PLAYER_ENTERING_WORLD") then
		TitanPanelTracking_ScanSpells();
		TitanPanelTracking_Refresh();
		TitanPanelTracking_UpdateMinimapFrame();
	elseif (event == "PLAYER_AURAS_CHANGED") then
		TitanPanelTracking_Refresh();
		TitanPanelTracking_UpdateMinimapFrame();
	end
end

function TitanPanelTrackingButton_OnClick(button)
	if (button == "LeftButton") then
		if (IsShiftKeyDown()) then
			CancelTrackingBuff();
		else
			TitanUtils_CloseAllControlFrames();
			if (TitanPanelRightClickMenu_IsVisible()) then
				TitanPanelRightClickMenu_Close();
			else
				TitanPanelRightClickMenu_Toggle();
			end
			GameTooltip:Hide();
		end
	end
end

function TitanPanelTrackingButton_GetButtonText(id)
	local activeTex = GetTrackingTexture();
	local activeName, isActive = TitanPanelTracking_GetActiveName(activeTex);
	local valueText;
	if (isActive) then
		if (TitanGetVar(TITAN_TRACKING_ID, "ShowColoredText")) then
			valueText = TitanUtils_GetGreenText(activeName);
		else
			valueText = TitanUtils_GetHighlightText(activeName);
		end
	else
		valueText = TitanUtils_GetNormalText(activeName);
	end
	return "Tracking: ", valueText;
end

function TitanPanelTrackingButton_GetTooltipText()
	if (not TitanTracking_Scanned) then
		TitanPanelTracking_ScanSpells();
	end

	local activeTex = GetTrackingTexture();
	local activeName, isActive = TitanPanelTracking_GetActiveName(activeTex);
	local activeText;
	if (isActive) then
		activeText = TitanUtils_GetGreenText(activeName);
	else
		activeText = TitanUtils_GetNormalText(activeName);
	end

	local text = "Active:\t" .. activeText .. "\n\n" ..
		TitanUtils_GetNormalText("Learned Tracking:") .. "\n";

	local count = table.getn(TitanTracking_Spells);
	if (count == 0) then
		text = text .. "  " .. TitanUtils_GetNormalText("None") .. "\n";
	else
		local i;
		for i = 1, count do
			local spell = TitanTracking_Spells[i];
			if (activeTex and spell.texture == activeTex) then
				text = text .. "  " .. TitanUtils_GetGreenText(spell.name .. " (Active)") .. "\n";
			else
				text = text .. "  " .. TitanUtils_GetHighlightText(spell.name) .. "\n";
			end
		end
	end

	text = text .. "\n" ..
		TitanUtils_GetGreenText("Hint: Left-click to switch tracking.") .. "\n" ..
		TitanUtils_GetGreenText("Hint: Shift+Left-click to cancel tracking.");

	return text;
end

function TitanPanelTracking_SelectSpell()
	if (this.value) then
		CastSpell(this.value, BOOKTYPE_SPELL);
	end
	TitanPanelRightClickMenu_Close();
end

function TitanPanelTracking_CancelTracking()
	CancelTrackingBuff();
	TitanPanelRightClickMenu_Close();
end

function TitanPanelTracking_ToggleHideMinimap()
	TitanToggleVar(TITAN_TRACKING_ID, "HideMinimapTracking");
	TitanPanelTracking_UpdateMinimapFrame();
	TitanPanelButton_UpdateButton(TITAN_TRACKING_ID, 1);
end

function TitanPanelRightClickMenu_PrepareTrackingMenu()
	if (not TitanTracking_Scanned) then
		TitanPanelTracking_ScanSpells();
	end

	TitanPanelRightClickMenu_AddTitle(TitanPlugins[TITAN_TRACKING_ID].menuText);

	local activeTex = GetTrackingTexture();
	local count = table.getn(TitanTracking_Spells);
	local info;
	if (count > 0) then
		local i;
		for i = 1, count do
			local spell = TitanTracking_Spells[i];
			info = {};
			info.text = spell.name;
			info.value = spell.index;
			info.func = TitanPanelTracking_SelectSpell;
			info.checked = (activeTex and spell.texture == activeTex);
			UIDropDownMenu_AddButton(info);
		end
	else
		info = {};
		info.text = "No tracking spells learned";
		info.disabled = 1;
		info.notCheckable = 1;
		UIDropDownMenu_AddButton(info);
	end

	info = {};
	info.text = "Cancel Tracking";
	info.func = TitanPanelTracking_CancelTracking;
	info.disabled = (not activeTex);
	info.notCheckable = 1;
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();

	info = {};
	info.text = "Hide Minimap Tracking";
	info.func = TitanPanelTracking_ToggleHideMinimap;
	info.checked = TitanGetVar(TITAN_TRACKING_ID, "HideMinimapTracking");
	info.keepShownOnClick = 1;
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleColoredText(TITAN_TRACKING_ID);
	TitanPanelRightClickMenu_AddToggleLabelText(TITAN_TRACKING_ID);
	TitanPanelRightClickMenu_AddToggleIcon(TITAN_TRACKING_ID);
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_TRACKING_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
