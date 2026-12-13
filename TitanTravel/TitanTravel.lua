TITAN_TRAVEL_ID = "Travel";

local TITAN_TRAVEL_HEARTHSTONE_ID = 6948;
local TITAN_TRAVEL_ITEM_NAMES = {
	[18986] = "Ultrasafe Transporter: Gadgetzan",
	[18984] = "Dimensional Ripper - Everlook",
};

local TITAN_TRAVEL_EXACT_SPELLS = {
	["Astral Recall"] = 1,
	["Teleport: Moonglade"] = 1,
	["Ritual of Summoning"] = 1,
};

local TitanTravel_HsBag = nil;
local TitanTravel_HsSlot = nil;
local TitanTravel_Items = {};
local TitanTravel_Spells = {};

function TitanPanelTravelButton_OnLoad()
	this.registry = {
		id = TITAN_TRAVEL_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = "Travel",
		buttonTextFunction = "TitanPanelTravelButton_GetButtonText",
		tooltipTitle = "Travel",
		tooltipTextFunction = "TitanPanelTravelButton_GetTooltipText",
		icon = "Interface\\Icons\\INV_Misc_Rune_01",
		iconWidth = 16,
		frequency = 1,
		updateType = TITAN_PANEL_UPDATE_ALL,
		savedVariables = {
			ShowIcon = 1,
			ShowLabelText = 1,
			ShowColoredText = 1,
			ShowBindLocation = 1,
			ShowCooldown = 1,
		},
		onEnable = TitanPanelTravelButton_OnEnable,
		onDisable = TitanPanelTravelButton_OnDisable,
	};
end

function TitanPanelTravelButton_OnEnable()
	TitanPanelTravelButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelTravelButton:RegisterEvent("BAG_UPDATE");
	TitanPanelTravelButton:RegisterEvent("BAG_UPDATE_COOLDOWN");
	TitanPanelTravelButton:RegisterEvent("SPELLS_CHANGED");
	TitanPanelTravelButton:RegisterEvent("SPELL_UPDATE_COOLDOWN");
	TitanPanelTravelButton:RegisterEvent("ZONE_CHANGED_NEW_AREA");
	TitanPanelTravel_ScanBags();
	TitanPanelTravel_ScanSpells();
end

function TitanPanelTravelButton_OnDisable()
	TitanPanelTravelButton:UnregisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelTravelButton:UnregisterEvent("BAG_UPDATE");
	TitanPanelTravelButton:UnregisterEvent("BAG_UPDATE_COOLDOWN");
	TitanPanelTravelButton:UnregisterEvent("SPELLS_CHANGED");
	TitanPanelTravelButton:UnregisterEvent("SPELL_UPDATE_COOLDOWN");
	TitanPanelTravelButton:UnregisterEvent("ZONE_CHANGED_NEW_AREA");
end

function TitanPanelTravelButton_OnEvent()
	if (event == "PLAYER_ENTERING_WORLD") then
		TitanPanelTravel_ScanBags();
		TitanPanelTravel_ScanSpells();
		TitanPanelButton_UpdateButton(TITAN_TRAVEL_ID, 1);
	elseif (event == "BAG_UPDATE") then
		TitanPanelTravel_ScanBags();
		TitanPanelButton_UpdateButton(TITAN_TRAVEL_ID, 1);
	elseif (event == "SPELLS_CHANGED") then
		TitanPanelTravel_ScanSpells();
		TitanPanelButton_UpdateButton(TITAN_TRAVEL_ID, 1);
	elseif (event == "BAG_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_COOLDOWN" or event == "ZONE_CHANGED_NEW_AREA") then
		TitanPanelButton_UpdateButton(TITAN_TRAVEL_ID, 1);
	end
end

function TitanPanelTravelButton_OnClick(button)
	if (button == "LeftButton" and not IsShiftKeyDown()) then
		TitanPanelTravel_UseHearthstone();
	end
end

function TitanPanelTravel_ScanBags()
	TitanTravel_HsBag = nil;
	TitanTravel_HsSlot = nil;
	TitanTravel_Items = {};

	local bag;
	for bag = 0, 4 do
		local numSlots = GetContainerNumSlots(bag);
		if (numSlots and numSlots > 0) then
			local slot;
			for slot = 1, numSlots do
				local link = GetContainerItemLink(bag, slot);
				if (link) then
					local _, _, itemIdStr = string.find(link, "item:(%d+)");
					local itemId = tonumber(itemIdStr);
					if (itemId) then
						if (itemId == TITAN_TRAVEL_HEARTHSTONE_ID) then
							TitanTravel_HsBag = bag;
							TitanTravel_HsSlot = slot;
						elseif (TITAN_TRAVEL_ITEM_NAMES[itemId]) then
							local _, _, linkName = string.find(link, "%[(.-)%]");
							local itemName = linkName or TITAN_TRAVEL_ITEM_NAMES[itemId];
							table.insert(TitanTravel_Items, {
								id = itemId,
								name = itemName,
								bag = bag,
								slot = slot,
							});
						end
					end
				end
			end
		end
	end
end

function TitanPanelTravel_ScanSpells()
	TitanTravel_Spells = {};

	local numTabs = GetNumSpellTabs();
	if (not numTabs or numTabs == 0) then
		return;
	end

	local seen = {};
	local tab;
	for tab = 1, numTabs do
		local _, _, offset, numSpells = GetSpellTabInfo(tab);
		if (offset and numSpells) then
			local i;
			for i = offset + 1, offset + numSpells do
				local spellName = GetSpellName(i, BOOKTYPE_SPELL);
				if (spellName and not seen[spellName]) then
					if (TITAN_TRAVEL_EXACT_SPELLS[spellName] or
						string.find(spellName, "^Teleport: ") or
						string.find(spellName, "^Portal: ")) then
						seen[spellName] = 1;
						table.insert(TitanTravel_Spells, {
							index = i,
							name = spellName,
						});
					end
				end
			end
		end
	end
end

function TitanPanelTravel_FormatCooldown(start, duration, enable)
	if (not start or start == 0 or not duration or duration <= 1.5) then
		return 0, "Ready";
	end
	local rem = (start + duration) - GetTime();
	if (rem <= 0) then
		return 0, "Ready";
	end
	if (rem >= 3600) then
		local hours = floor(rem / 3600);
		local mins = floor(mod(rem, 3600) / 60);
		return rem, format("%dh %dm", hours, mins);
	end
	local mins = floor(rem / 60);
	local secs = floor(mod(rem, 60));
	return rem, format("%d:%02d", mins, secs);
end

local function TitanPanelTravel_FormatColoredCooldown(rem, cdText, useColor)
	if (not useColor) then
		return TitanUtils_GetHighlightText(cdText);
	end
	if (rem == 0) then
		return TitanUtils_GetGreenText(cdText);
	elseif (rem > 300) then
		return TitanUtils_GetRedText(cdText);
	else
		return "|cffffff00" .. cdText .. FONT_COLOR_CODE_CLOSE;
	end
end

function TitanPanelTravel_SafeUseItem(bag, slot)
	if ((MerchantFrame and MerchantFrame:IsVisible()) or
		(TradeFrame and TradeFrame:IsVisible()) or
		(MailFrame and MailFrame:IsVisible()) or
		(AuctionFrame and AuctionFrame:IsVisible()) or
		(BankFrame and BankFrame:IsVisible())) then
		if (DEFAULT_CHAT_FRAME) then
			DEFAULT_CHAT_FRAME:AddMessage("|cffff0000TitanTravel: Close vendor/trade/mail/bank window before using travel items.|r");
		end
		return;
	end
	if (bag and slot) then
		UseContainerItem(bag, slot);
	end
end

function TitanPanelTravel_UseItemById(targetId)
	TitanPanelTravel_ScanBags();
	if (targetId == TITAN_TRAVEL_HEARTHSTONE_ID) then
		if (TitanTravel_HsBag and TitanTravel_HsSlot) then
			TitanPanelTravel_SafeUseItem(TitanTravel_HsBag, TitanTravel_HsSlot);
		elseif (DEFAULT_CHAT_FRAME) then
			DEFAULT_CHAT_FRAME:AddMessage("|cffff0000TitanTravel: Hearthstone not found in bags.|r");
		end
		return;
	end

	local count = table.getn(TitanTravel_Items);
	local i;
	for i = 1, count do
		if (TitanTravel_Items[i].id == targetId) then
			TitanPanelTravel_SafeUseItem(TitanTravel_Items[i].bag, TitanTravel_Items[i].slot);
			return;
		end
	end
	if (DEFAULT_CHAT_FRAME) then
		DEFAULT_CHAT_FRAME:AddMessage("|cffff0000TitanTravel: Travel item not found in bags.|r");
	end
end

function TitanPanelTravel_UseHearthstone()
	TitanPanelTravel_UseItemById(TITAN_TRAVEL_HEARTHSTONE_ID);
end

function TitanPanelTravelButton_GetButtonText(id)
	local showBind = TitanGetVar(TITAN_TRAVEL_ID, "ShowBindLocation");
	local showCd = TitanGetVar(TITAN_TRAVEL_ID, "ShowCooldown");
	local useColor = TitanGetVar(TITAN_TRAVEL_ID, "ShowColoredText");

	local bindText = "";
	if (showBind) then
		local bindLoc = GetBindLocation() or "Unknown";
		bindText = TitanUtils_GetHighlightText(bindLoc);
	end

	local cdDisplay = "";
	if (showCd) then
		if (TitanTravel_HsBag and TitanTravel_HsSlot) then
			local start, duration, enable = GetContainerItemCooldown(TitanTravel_HsBag, TitanTravel_HsSlot);
			local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
			cdDisplay = TitanPanelTravel_FormatColoredCooldown(rem, cdText, useColor);
		else
			if (useColor) then
				cdDisplay = "|cff9d9d9dNo HS" .. FONT_COLOR_CODE_CLOSE;
			else
				cdDisplay = TitanUtils_GetHighlightText("No HS");
			end
		end
	end

	local valueText = "";
	if (showBind and showCd) then
		valueText = bindText .. " (" .. cdDisplay .. ")";
	elseif (showBind) then
		valueText = bindText;
	elseif (showCd) then
		valueText = cdDisplay;
	end

	if (valueText == "") then
		return "Travel", "";
	end
	return "Travel: ", valueText;
end

function TitanPanelTravelButton_GetTooltipText()
	local bindLoc = GetBindLocation() or "Unknown";
	local lines = {};

	table.insert(lines, "Bound Inn:\t" .. TitanUtils_GetHighlightText(bindLoc));

	if (TitanTravel_HsBag and TitanTravel_HsSlot) then
		local start, duration, enable = GetContainerItemCooldown(TitanTravel_HsBag, TitanTravel_HsSlot);
		local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
		table.insert(lines, "Hearthstone:\t" .. TitanPanelTravel_FormatColoredCooldown(rem, cdText, 1));
	else
		table.insert(lines, "Hearthstone:\t|cff9d9d9dNot in bags" .. FONT_COLOR_CODE_CLOSE);
	end

	local itemCount = table.getn(TitanTravel_Items);
	if (itemCount > 0) then
		table.insert(lines, "");
		table.insert(lines, TitanUtils_GetNormalText("Travel Items:"));
		local i;
		for i = 1, itemCount do
			local item = TitanTravel_Items[i];
			local start, duration, enable = GetContainerItemCooldown(item.bag, item.slot);
			local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
			table.insert(lines, item.name .. ":\t" .. TitanPanelTravel_FormatColoredCooldown(rem, cdText, 1));
		end
	end

	local spellCount = table.getn(TitanTravel_Spells);
	if (spellCount > 0) then
		table.insert(lines, "");
		table.insert(lines, TitanUtils_GetNormalText("Travel Spells:"));
		local i;
		for i = 1, spellCount do
			local spell = TitanTravel_Spells[i];
			local start, duration, enable = GetSpellCooldown(spell.index, BOOKTYPE_SPELL);
			local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
			table.insert(lines, spell.name .. ":\t" .. TitanPanelTravel_FormatColoredCooldown(rem, cdText, 1));
		end
	end

	table.insert(lines, "");
	table.insert(lines, TitanUtils_GetGreenText("Hint: Left-click to use Hearthstone."));
	table.insert(lines, TitanUtils_GetGreenText("Hint: Right-click for teleports & portals."));

	return table.concat(lines, "\n");
end

function TitanPanelTravel_MenuUseItem()
	local itemId = this.value;
	TitanPanelRightClickMenu_Close();
	if (itemId) then
		TitanPanelTravel_UseItemById(itemId);
	end
end

function TitanPanelTravel_MenuCastSpell()
	local spellIndex = this.value;
	TitanPanelRightClickMenu_Close();
	if (spellIndex) then
		CastSpell(spellIndex, BOOKTYPE_SPELL);
	end
end

function TitanPanelRightClickMenu_PrepareTravelMenu()
	TitanPanelTravel_ScanBags();
	TitanPanelTravel_ScanSpells();

	TitanPanelRightClickMenu_AddTitle(TitanPlugins[TITAN_TRAVEL_ID].menuText);

	local hasQuickUse = nil;

	if (TitanTravel_HsBag and TitanTravel_HsSlot) then
		local bindLoc = GetBindLocation() or "Unknown";
		local start, duration, enable = GetContainerItemCooldown(TitanTravel_HsBag, TitanTravel_HsSlot);
		local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
		local label = "Hearthstone (" .. bindLoc .. ")";
		if (rem > 0) then
			label = label .. " [" .. cdText .. "]";
		end
		TitanPanelRightClickMenu_AddCommand(label, TITAN_TRAVEL_HEARTHSTONE_ID, "TitanPanelTravel_MenuUseItem");
		hasQuickUse = 1;
	end

	local itemCount = table.getn(TitanTravel_Items);
	local i;
	for i = 1, itemCount do
		local item = TitanTravel_Items[i];
		local start, duration, enable = GetContainerItemCooldown(item.bag, item.slot);
		local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
		local label = item.name;
		if (rem > 0) then
			label = label .. " [" .. cdText .. "]";
		end
		TitanPanelRightClickMenu_AddCommand(label, item.id, "TitanPanelTravel_MenuUseItem");
		hasQuickUse = 1;
	end

	local spellCount = table.getn(TitanTravel_Spells);
	for i = 1, spellCount do
		local spell = TitanTravel_Spells[i];
		local start, duration, enable = GetSpellCooldown(spell.index, BOOKTYPE_SPELL);
		local rem, cdText = TitanPanelTravel_FormatCooldown(start, duration, enable);
		local label = spell.name;
		if (rem > 0) then
			label = label .. " [" .. cdText .. "]";
		end
		TitanPanelRightClickMenu_AddCommand(label, spell.index, "TitanPanelTravel_MenuCastSpell");
		hasQuickUse = 1;
	end

	if (hasQuickUse) then
		TitanPanelRightClickMenu_AddSpacer();
	end

	TitanPanelRightClickMenu_AddToggleVar("Show Bind Location", TITAN_TRAVEL_ID, "ShowBindLocation");
	TitanPanelRightClickMenu_AddToggleVar("Show Cooldown", TITAN_TRAVEL_ID, "ShowCooldown");
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleColoredText(TITAN_TRAVEL_ID);
	TitanPanelRightClickMenu_AddToggleLabelText(TITAN_TRAVEL_ID);
	TitanPanelRightClickMenu_AddToggleIcon(TITAN_TRAVEL_ID);
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_TRAVEL_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
