TITAN_REAGENTS_ID = "Reagents";

local TITAN_REAGENTS_LOW_COLOR = { r = 1, g = 0.82, b = 0 };
local TITAN_REAGENTS_THRESHOLDS = { 3, 5, 10, 20 };

local TITAN_REAGENTS_FALLBACK_LIST = {
	{ id = 14530, name = "Heavy Runecloth Bandage", short = "Bnd" },
	{ id = 13446, name = "Major Healing Potion", short = "HP" },
	{ id = 13444, name = "Major Mana Potion", short = "MP" },
};

local TITAN_REAGENTS_BY_CLASS = {
	MAGE = {
		{ id = 17031, name = "Rune of Teleportation", short = "TP" },
		{ id = 17032, name = "Rune of Portals", short = "Port" },
		{ id = 17020, name = "Arcane Powder", short = "Arc" },
		{ id = 17056, name = "Light Feather", short = "Fthr" },
	},
	PRIEST = {
		{ id = 17029, name = "Sacred Candle", short = "Sac" },
		{ id = 17028, name = "Holy Candle", short = "Holy" },
		{ id = 17056, name = "Light Feather", short = "Fthr" },
	},
	PALADIN = {
		{ id = 17033, name = "Symbol of Divinity", short = "Div" },
		{ id = 21177, name = "Symbol of Kings", short = "King" },
	},
	DRUID = {
		{ id = 17038, name = "Ironwood Seed", short = "Iron" },
		{ id = 17037, name = "Hornbeam Seed", short = "Horn" },
		{ id = 17036, name = "Ashwood Seed", short = "Ash" },
		{ id = 17035, name = "Stranglethorn Seed", short = "Str" },
		{ id = 17034, name = "Maple Seed", short = "Map" },
		{ id = 17026, name = "Wild Thornroot", short = "Thrn" },
		{ id = 17021, name = "Wild Berries", short = "Berr" },
	},
	SHAMAN = {
		{ id = 17030, name = "Ankh", short = "Ankh" },
		{ id = 17057, name = "Shiny Fish Scales", short = "Scl" },
		{ id = 17058, name = "Fish Oil", short = "Oil" },
	},
	WARLOCK = {
		{ id = 6265, name = "Soul Shard", short = "Shd" },
		{ id = 5565, name = "Infernal Stone", short = "Inf" },
		{ id = 16583, name = "Demonic Figurine", short = "Fig" },
	},
	ROGUE = {
		{ id = 5140, name = "Flash Powder", short = "Flsh" },
		{ id = 5530, name = "Blinding Powder", short = "Blnd" },
		{ id = 7676, name = "Thistle Tea", short = "Tea" },
		{ id = 8928, name = "Instant Poison VI", short = "Inst" },
		{ id = 20844, name = "Deadly Poison V", short = "Dead" },
		{ id = 3776, name = "Crippling Poison II", short = "Crip" },
		{ id = 9186, name = "Mind-numbing Poison III", short = "Mind" },
		{ id = 10922, name = "Wound Poison IV", short = "Wnd" },
	},
	HUNTER = TITAN_REAGENTS_FALLBACK_LIST,
	WARRIOR = TITAN_REAGENTS_FALLBACK_LIST,
};

local reagentCounts = {};

local function TitanPanelReagents_GetClassReagents()
	local _, englishClass = UnitClass("player");
	if (englishClass and TITAN_REAGENTS_BY_CLASS[englishClass]) then
		return TITAN_REAGENTS_BY_CLASS[englishClass];
	end
	return TITAN_REAGENTS_FALLBACK_LIST;
end

local function TitanPanelReagents_GetEntryName(entry)
	if (GetItemInfo) then
		local itemName = GetItemInfo(entry.id);
		if (itemName) then
			return itemName;
		end
	end
	return entry.name;
end

local function TitanPanelReagents_FindPinnedEntry(reagents, pinnedId)
	if (not pinnedId) then
		return nil;
	end
	local i;
	for i = 1, table.getn(reagents) do
		if (reagents[i].id == pinnedId) then
			return reagents[i];
		end
	end
	return nil;
end

local function TitanPanelReagents_GetCount(itemId)
	return reagentCounts[itemId] or 0;
end

local function TitanPanelReagents_FormatCountText(text, count, threshold, forceColor)
	if (not forceColor and not TitanGetVar(TITAN_REAGENTS_ID, "ShowColoredText")) then
		return TitanUtils_GetHighlightText(text);
	end
	if (count == 0) then
		return TitanUtils_GetRedText(text);
	elseif (count <= threshold) then
		return TitanUtils_GetColoredText(text, TITAN_REAGENTS_LOW_COLOR);
	else
		return TitanUtils_GetGreenText(text);
	end
end

function TitanPanelReagents_ScanBags()
	local counts = {};
	local bag;
	for bag = 0, 4 do
		local numSlots = GetContainerNumSlots(bag) or 0;
		local slot;
		for slot = 1, numSlots do
			local link = GetContainerItemLink(bag, slot);
			if (link) then
				local _, _, itemIdStr = string.find(link, "item:(%d+)");
				if (itemIdStr) then
					local itemId = tonumber(itemIdStr);
					if (itemId) then
						local _, count = GetContainerItemInfo(bag, slot);
						counts[itemId] = (counts[itemId] or 0) + (count or 1);
					end
				end
			end
		end
	end
	reagentCounts = counts;
end

function TitanPanelReagentsButton_OnLoad()
	this.registry = {
		id = TITAN_REAGENTS_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = "Reagents",
		buttonTextFunction = "TitanPanelReagentsButton_GetButtonText",
		tooltipTitle = "Reagents",
		tooltipTextFunction = "TitanPanelReagentsButton_GetTooltipText",
		icon = "Interface\\Icons\\INV_Misc_Dust_02",
		iconWidth = 16,
		savedVariables = {
			ShowIcon = 1,
			ShowLabelText = 1,
			ShowColoredText = 1,
			ShowZeroCount = 1,
			LowThreshold = 5,
			PinnedReagent = TITAN_NIL,
		},
		onEnable = TitanPanelReagentsButton_OnEnable,
		onDisable = TitanPanelReagentsButton_OnDisable,
	};
end

function TitanPanelReagentsButton_OnEnable()
	TitanPanelReagentsButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelReagentsButton:RegisterEvent("BAG_UPDATE");
	TitanPanelReagents_ScanBags();
	TitanPanelButton_UpdateButton(TITAN_REAGENTS_ID, 1);
end

function TitanPanelReagentsButton_OnDisable()
	TitanPanelReagentsButton:UnregisterAllEvents();
	reagentCounts = {};
end

function TitanPanelReagentsButton_OnEvent()
	if (event == "PLAYER_ENTERING_WORLD" or event == "BAG_UPDATE") then
		TitanPanelReagents_ScanBags();
		TitanPanelButton_UpdateButton(TITAN_REAGENTS_ID, 1);
	end
end

function TitanPanelReagentsButton_OnClick(button)
	if (button == "LeftButton" and not IsShiftKeyDown()) then
		ToggleBackpack();
	end
end

function TitanPanelReagentsButton_GetButtonText(id)
	local reagents = TitanPanelReagents_GetClassReagents();
	local threshold = TitanGetVar(TITAN_REAGENTS_ID, "LowThreshold") or 5;
	local pinnedId = TitanGetVar(TITAN_REAGENTS_ID, "PinnedReagent");
	local pinnedEntry = TitanPanelReagents_FindPinnedEntry(reagents, pinnedId);

	if (pinnedEntry) then
		local count = TitanPanelReagents_GetCount(pinnedEntry.id);
		return pinnedEntry.short .. ": ", TitanPanelReagents_FormatCountText(tostring(count), count, threshold, false);
	end

	local showZero = TitanGetVar(TITAN_REAGENTS_ID, "ShowZeroCount");
	local parts = {};
	local i;
	for i = 1, table.getn(reagents) do
		local count = TitanPanelReagents_GetCount(reagents[i].id);
		if (showZero or count > 0) then
			table.insert(parts, TitanPanelReagents_FormatCountText(tostring(count), count, threshold, false));
		end
	end

	if (table.getn(parts) == 0) then
		return "Reagents: ", TitanPanelReagents_FormatCountText("0", 0, threshold, false);
	end

	return "Reagents: ", table.concat(parts, "/");
end

function TitanPanelReagentsButton_GetTooltipText()
	local reagents = TitanPanelReagents_GetClassReagents();
	local threshold = TitanGetVar(TITAN_REAGENTS_ID, "LowThreshold") or 5;
	local lines = {};
	local i;
	for i = 1, table.getn(reagents) do
		local entry = reagents[i];
		local count = TitanPanelReagents_GetCount(entry.id);
		local name = TitanPanelReagents_GetEntryName(entry);
		local text = tostring(count);
		if (count <= threshold) then
			text = text .. " (Low)";
		end
		table.insert(lines, name .. "\t" .. TitanPanelReagents_FormatCountText(text, count, threshold, true));
	end
	table.insert(lines, "");
	table.insert(lines, TitanUtils_GetGreenText("Hint: Left-click to open Backpack."));
	return table.concat(lines, "\n");
end

function TitanPanelReagents_SetPinnedReagent()
	if (not this.value or this.value == TITAN_NIL) then
		TitanSetVar(TITAN_REAGENTS_ID, "PinnedReagent", nil);
	else
		TitanSetVar(TITAN_REAGENTS_ID, "PinnedReagent", this.value);
	end
	TitanPanelButton_UpdateButton(TITAN_REAGENTS_ID, 1);
	TitanPanelRightClickMenu_Close();
end

function TitanPanelReagents_SetLowThreshold()
	if (this.value) then
		TitanSetVar(TITAN_REAGENTS_ID, "LowThreshold", this.value);
		TitanPanelButton_UpdateButton(TITAN_REAGENTS_ID, 1);
	end
	TitanPanelRightClickMenu_Close();
end

function TitanPanelRightClickMenu_PrepareReagentsMenu()
	if (UIDROPDOWNMENU_MENU_LEVEL == 2) then
		if (UIDROPDOWNMENU_MENU_VALUE == "PinReagent") then
			TitanPanelRightClickMenu_AddTitle("Pin Reagent", UIDROPDOWNMENU_MENU_LEVEL);
			local pinned = TitanGetVar(TITAN_REAGENTS_ID, "PinnedReagent");

			local info = {};
			info.text = "All Tracked";
			info.value = TITAN_NIL;
			info.func = TitanPanelReagents_SetPinnedReagent;
			info.checked = (not pinned);
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

			TitanPanelRightClickMenu_AddSpacer(UIDROPDOWNMENU_MENU_LEVEL);

			local reagents = TitanPanelReagents_GetClassReagents();
			local i;
			for i = 1, table.getn(reagents) do
				local entry = reagents[i];
				info = {};
				info.text = TitanPanelReagents_GetEntryName(entry);
				info.value = entry.id;
				info.func = TitanPanelReagents_SetPinnedReagent;
				info.checked = (pinned == entry.id);
				UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			end
		elseif (UIDROPDOWNMENU_MENU_VALUE == "LowThreshold") then
			TitanPanelRightClickMenu_AddTitle("Low Stock Threshold", UIDROPDOWNMENU_MENU_LEVEL);
			local current = TitanGetVar(TITAN_REAGENTS_ID, "LowThreshold") or 5;
			local i;
			for i = 1, table.getn(TITAN_REAGENTS_THRESHOLDS) do
				local val = TITAN_REAGENTS_THRESHOLDS[i];
				local info = {};
				info.text = tostring(val);
				info.value = val;
				info.func = TitanPanelReagents_SetLowThreshold;
				info.checked = (current == val);
				UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			end
		end
		return;
	end

	TitanPanelRightClickMenu_AddTitle(TitanPlugins[TITAN_REAGENTS_ID].menuText);

	local info = {};
	info.text = "Pin Reagent";
	info.hasArrow = 1;
	info.value = "PinReagent";
	UIDropDownMenu_AddButton(info);

	info = {};
	info.text = "Low Stock Threshold";
	info.hasArrow = 1;
	info.value = "LowThreshold";
	UIDropDownMenu_AddButton(info);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleVar("Show Zero Counts", TITAN_REAGENTS_ID, "ShowZeroCount");
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddToggleColoredText(TITAN_REAGENTS_ID);
	TitanPanelRightClickMenu_AddToggleLabelText(TITAN_REAGENTS_ID);
	TitanPanelRightClickMenu_AddToggleIcon(TITAN_REAGENTS_ID);
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_REAGENTS_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
