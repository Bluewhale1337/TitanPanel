TITAN_DOTS_ID = "DoTs";
TITAN_DOTS_ICON_SIZE = 16;
TITAN_DOTS_ICON_GAP = 3;
TITAN_DOTS_UPDATE_INTERVAL = 0.1;
TITAN_DOTS_BLINK_THRESHOLD = 3;
TITAN_DOTS_BAR_ROW_HEIGHT = 20;

local activeTimers = {};
local pendingCast = nil;
local talentBonuses = {};
local hooksInstalled = false;
local testMode = false;

local inlineSlots = {};
local activeInlineSlots = 0;
local barRows = {};
local updateTimer = 0;
local blinkAlpha = 1.0;
local blinkDir = -1;

local origCastSpell = nil;
local origCastSpellByName = nil;
local origUseAction = nil;

local function TitanDoTs_ParseRank(rankStr)
	if (not rankStr) then
		return nil;
	end
	local _, _, num = string.find(rankStr, "(%d+)");
	if (num) then
		return tonumber(num);
	end
	return nil;
end

local function TitanDoTs_ScanTalents()
	talentBonuses = {};
	local _, classFile = UnitClass("player");
	local classMods = classFile and TITAN_DOTS_TALENT_MODIFIERS[classFile];
	if (not classMods) then
		return;
	end

	local numTabs = GetNumTalentTabs();
	for t = 1, numTabs do
		local numTalents = GetNumTalents(t);
		for i = 1, numTalents do
			local name, _, _, _, rank = GetTalentInfo(t, i);
			if (name and rank and rank > 0 and classMods[name]) then
				local mod = classMods[name];
				local bonus = rank * (mod.perRank or 0);
				if (mod.spell) then
					talentBonuses[mod.spell] = (talentBonuses[mod.spell] or 0) + bonus;
				elseif (mod.spells) then
					for s = 1, getn(mod.spells) do
						local sp = mod.spells[s];
						talentBonuses[sp] = (talentBonuses[sp] or 0) + bonus;
					end
				end
			end
		end
	end
end

local function TitanDoTs_ApplyTimer(castInfo)
	if (not castInfo or not castInfo.spell or not castInfo.target or not castInfo.duration or castInfo.duration <= 0) then
		return;
	end
	local now = GetTime();
	for i = 1, getn(activeTimers) do
		local t = activeTimers[i];
		if (t.spell == castInfo.spell and t.target == castInfo.target) then
			t.icon = castInfo.icon;
			t.startTime = now;
			t.duration = castInfo.duration;
			t.endTime = now + castInfo.duration;
			t.isDot = castInfo.isDot;
			t.color = castInfo.color;
			castInfo.appliedAt = now;
			TitanDoTs_UpdateAll();
			return;
		end
	end

	table.insert(activeTimers, {
		spell = castInfo.spell,
		target = castInfo.target,
		icon = castInfo.icon,
		startTime = now,
		duration = castInfo.duration,
		endTime = now + castInfo.duration,
		isDot = castInfo.isDot,
		color = castInfo.color,
	});
	castInfo.appliedAt = now;
	TitanDoTs_UpdateAll();
end

local function TitanDoTs_RemoveTimer(spellName, targetName, maxAge)
	local now = GetTime();
	for i = getn(activeTimers), 1, -1 do
		local t = activeTimers[i];
		local matchSpell = (not spellName) or (t.spell == spellName);
		local matchTarget = (not targetName) or (t.target == targetName);
		local matchAge = (not maxAge) or ((now - t.startTime) <= maxAge);
		if (matchSpell and matchTarget and matchAge) then
			table.remove(activeTimers, i);
		end
	end
end

local function TitanDoTs_OnSpellCastAttempt(spellName, rank, iconTexture)
	if (not TitanModule_IsEnabled(TITAN_DOTS_ID)) then
		return;
	end
	if (not spellName) then
		return;
	end
	local info = TITAN_DOTS_SPELLS[spellName];
	if (not info) then
		return;
	end
	if (not UnitExists("target") or UnitIsDead("target") or not UnitCanAttack("player", "target")) then
		return;
	end

	local targetName = UnitName("target");
	if (not targetName) then
		return;
	end

	local combo = GetComboPoints();
	local duration = TitanDoTs_GetSpellDuration(spellName, rank, combo, talentBonuses);
	if (duration <= 0) then
		return;
	end

	local icon = iconTexture or info.icon or "Interface\\Icons\\INV_Misc_QuestionMark";
	pendingCast = {
		spell = spellName,
		rank = rank,
		target = targetName,
		icon = icon,
		duration = duration,
		isDot = info.isDot,
		color = info.color,
		castTime = info.castTime,
		timestamp = GetTime(),
		casting = false,
		appliedAt = nil,
	};

	if (not info.castTime) then
		TitanDoTs_ApplyTimer(pendingCast);
	end
end

local function TitanDoTs_HookCastSpell(id, bookType)
	if (TitanModule_IsEnabled(TITAN_DOTS_ID) and id and bookType) then
		local spellName, rankStr = GetSpellName(id, bookType);
		if (spellName) then
			local rank = TitanDoTs_ParseRank(rankStr);
			local icon = GetSpellTexture(id, bookType);
			TitanDoTs_OnSpellCastAttempt(spellName, rank, icon);
		end
	end
	return origCastSpell(id, bookType);
end

local function TitanDoTs_HookCastSpellByName(spellStr, onSelf)
	if (TitanModule_IsEnabled(TITAN_DOTS_ID) and spellStr) then
		local _, _, name, rankNum = string.find(spellStr, "^(.-)%s*%(%s*Rank%s*(%d+)%s*%)$");
		if (not name) then
			name = spellStr;
		end
		local rank = rankNum and tonumber(rankNum) or nil;
		TitanDoTs_OnSpellCastAttempt(name, rank, nil);
	end
	return origCastSpellByName(spellStr, onSelf);
end

local function TitanDoTs_HookUseAction(slot, checkCursor, onSelf)
	if (TitanModule_IsEnabled(TITAN_DOTS_ID) and slot and not IsConsumableAction(slot)) then
		TitanDoTsScanTooltip:SetOwner(UIParent, "ANCHOR_NONE");
		TitanDoTsScanTooltip:ClearLines();
		TitanDoTsScanTooltip:SetAction(slot);
		local spellName = TitanDoTsScanTooltipTextLeft1 and TitanDoTsScanTooltipTextLeft1:GetText();
		local rankStr = TitanDoTsScanTooltipTextRight1 and TitanDoTsScanTooltipTextRight1:GetText();
		if (spellName and TITAN_DOTS_SPELLS[spellName]) then
			local rank = TitanDoTs_ParseRank(rankStr);
			local icon = GetActionTexture(slot);
			TitanDoTs_OnSpellCastAttempt(spellName, rank, icon);
		end
	end
	return origUseAction(slot, checkCursor, onSelf);
end

function TitanDoTs_InstallHooks()
	if (hooksInstalled) then
		return;
	end
	origCastSpell = CastSpell;
	CastSpell = TitanDoTs_HookCastSpell;

	origCastSpellByName = CastSpellByName;
	CastSpellByName = TitanDoTs_HookCastSpellByName;

	origUseAction = UseAction;
	UseAction = TitanDoTs_HookUseAction;

	hooksInstalled = true;
end

function TitanPanelDoTsButton_OnLoad()
	this.registry = {
		id = TITAN_DOTS_ID,
		builtIn = 1,
		version = TITAN_VERSION,
		menuText = TITAN_DOTS_MENU_TEXT,
		tooltipTitle = TITAN_DOTS_TOOLTIP_TITLE,
		tooltipTextFunction = "TitanPanelDoTsButton_GetTooltipText",
		onEnable = TitanPanelDoTsButton_OnEnable,
		onDisable = TitanPanelDoTsButton_OnDisable,
		savedVariables = {
			ShowInlineIcons = 1,
			ShowFloatingBars = 1,
			LockFloating = TITAN_NIL,
			TargetOnly = 1,
			ShowTimers = 1,
			DotsOnly = TITAN_NIL,
			FloatPoint = "CENTER",
			FloatX = 0,
			FloatY = -120,
		}
	};
end

function TitanDoTs_RestoreFloatingPosition()
	local point = TitanGetVar(TITAN_DOTS_ID, "FloatPoint") or "CENTER";
	local x = TitanGetVar(TITAN_DOTS_ID, "FloatX") or 0;
	local y = TitanGetVar(TITAN_DOTS_ID, "FloatY") or -120;
	TitanDoTsFloatingFrame:ClearAllPoints();
	TitanDoTsFloatingFrame:SetPoint(point, UIParent, point, x, y);
end

function TitanPanelDoTsButton_OnEnable()
	TitanDoTs_InstallHooks();
	TitanPanelDoTsButton:RegisterEvent("PLAYER_ENTERING_WORLD");
	TitanPanelDoTsButton:RegisterEvent("CHARACTER_POINTS_CHANGED");
	TitanPanelDoTsButton:RegisterEvent("PLAYER_TARGET_CHANGED");
	TitanPanelDoTsButton:RegisterEvent("UNIT_AURA");
	TitanPanelDoTsButton:RegisterEvent("SPELLCAST_START");
	TitanPanelDoTsButton:RegisterEvent("SPELLCAST_STOP");
	TitanPanelDoTsButton:RegisterEvent("SPELLCAST_FAILED");
	TitanPanelDoTsButton:RegisterEvent("SPELLCAST_INTERRUPTED");
	TitanPanelDoTsButton:RegisterEvent("UI_ERROR_MESSAGE");
	TitanPanelDoTsButton:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE");
	TitanPanelDoTsButton:RegisterEvent("CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF");
	TitanPanelDoTsButton:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER");
	TitanPanelDoTsButton:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH");
	TitanPanelDoTsButton:RegisterEvent("PLAYER_REGEN_ENABLED");
	TitanDoTs_ScanTalents();
	TitanDoTs_RestoreFloatingPosition();
	TitanDoTs_UpdateAll();
end

function TitanPanelDoTsButton_OnDisable()
	TitanPanelDoTsButton:UnregisterAllEvents();
	activeTimers = {};
	pendingCast = nil;
	testMode = false;
	for i = 1, getn(inlineSlots) do
		inlineSlots[i]:Hide();
	end
	activeInlineSlots = 0;
	for i = 1, getn(barRows) do
		barRows[i]:Hide();
	end
	TitanDoTsFloatingFrame:Hide();
end

function TitanPanelDoTsButton_OnShow()
	TitanDoTs_RestoreFloatingPosition();
	TitanDoTs_UpdateAll();
end

function TitanPanelDoTsButton_OnHide()
	TitanDoTsFloatingFrame:Hide();
end

local function TitanDoTs_PruneExpired()
	local now = GetTime();
	local changed = false;
	for i = getn(activeTimers), 1, -1 do
		if (activeTimers[i].endTime <= now) then
			table.remove(activeTimers, i);
			changed = true;
		end
	end
	return changed;
end

function TitanPanelDoTsButton_OnEvent()
	if (event == "PLAYER_ENTERING_WORLD" or event == "CHARACTER_POINTS_CHANGED") then
		TitanDoTs_ScanTalents();
		if (event == "PLAYER_ENTERING_WORLD") then
			TitanDoTs_RestoreFloatingPosition();
		end
		TitanDoTs_UpdateAll();
		return;
	end

	if (event == "SPELLCAST_START") then
		if (pendingCast and arg1 and pendingCast.spell == arg1) then
			pendingCast.casting = true;
		end
		return;
	end

	if (event == "SPELLCAST_STOP") then
		if (pendingCast and pendingCast.castTime and not pendingCast.appliedAt) then
			TitanDoTs_ApplyTimer(pendingCast);
		end
		return;
	end

	if (event == "SPELLCAST_FAILED" or event == "SPELLCAST_INTERRUPTED") then
		if (pendingCast and (GetTime() - pendingCast.timestamp) < 0.8) then
			if (pendingCast.appliedAt) then
				TitanDoTs_RemoveTimer(pendingCast.spell, pendingCast.target, 0.8);
				TitanDoTs_UpdateAll();
			end
			pendingCast = nil;
		end
		return;
	end

	if (event == "UI_ERROR_MESSAGE") then
		if (pendingCast and pendingCast.appliedAt and (GetTime() - pendingCast.appliedAt) < 0.25) then
			TitanDoTs_RemoveTimer(pendingCast.spell, pendingCast.target, 0.3);
			pendingCast = nil;
			TitanDoTs_UpdateAll();
		end
		return;
	end

	if (event == "CHAT_MSG_SPELL_SELF_DAMAGE" or event == "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF") then
		if (arg1) then
			for i = 1, getn(TITAN_DOTS_FAIL_PATTERNS) do
				local _, _, spellName, targetName = string.find(arg1, TITAN_DOTS_FAIL_PATTERNS[i]);
				if (spellName and targetName) then
					TitanDoTs_RemoveTimer(spellName, targetName, 1.5);
					TitanDoTs_UpdateAll();
					return;
				end
			end
		end
		return;
	end

	if (event == "CHAT_MSG_SPELL_AURA_GONE_OTHER") then
		if (arg1) then
			local _, _, spellName, targetName = string.find(arg1, TITAN_DOTS_PATTERN_FADE);
			if (spellName and targetName) then
				TitanDoTs_RemoveTimer(spellName, targetName, nil);
				TitanDoTs_UpdateAll();
			end
		end
		return;
	end

	if (event == "CHAT_MSG_COMBAT_HOSTILE_DEATH") then
		if (arg1) then
			local _, _, targetName = string.find(arg1, TITAN_DOTS_PATTERN_DEATH);
			if (targetName) then
				TitanDoTs_RemoveTimer(nil, targetName, nil);
				TitanDoTs_UpdateAll();
			end
		end
		return;
	end

	if (event == "UNIT_AURA" and arg1 == "target") then
		if (UnitExists("target")) then
			local targetName = UnitName("target");
			local presentTextures = {};
			for i = 1, 16 do
				local tex = UnitDebuff("target", i);
				if (not tex) then
					break;
				end
				presentTextures[tex] = true;
			end
			local now = GetTime();
			local changed = false;
			for i = getn(activeTimers), 1, -1 do
				local t = activeTimers[i];
				if (t.target == targetName and (now - t.startTime) > 1.2) then
					if (t.icon and not presentTextures[t.icon]) then
						table.remove(activeTimers, i);
						changed = true;
					end
				end
			end
			if (changed) then
				TitanDoTs_UpdateAll();
			end
		end
		return;
	end

	if (event == "PLAYER_TARGET_CHANGED") then
		TitanDoTs_UpdateAll();
		return;
	end

	if (event == "PLAYER_REGEN_ENABLED") then
		if (TitanDoTs_PruneExpired()) then
			TitanDoTs_UpdateAll();
		end
	end
end

local function TitanDoTs_FormatDuration(seconds)
	if (not seconds or seconds <= 0) then
		return "0s";
	end
	if (seconds >= 60) then
		return math.floor(seconds / 60) .. "m";
	elseif (seconds < 5) then
		return string.format("%.1fs", seconds);
	else
		return math.floor(seconds) .. "s";
	end
end

local function TitanDoTs_GetVisibleTimers()
	local now = GetTime();
	if (testMode) then
		return {
			{
				spell = "Corruption",
				target = "Training Dummy",
				icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion",
				duration = 18,
				endTime = now + 14.2,
				isDot = true,
				color = { r = 0.58, g = 0.51, b = 0.79 },
			},
			{
				spell = "Curse of Agony",
				target = "Training Dummy",
				icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras",
				duration = 24,
				endTime = now + 8.5,
				isDot = true,
				color = { r = 0.58, g = 0.51, b = 0.79 },
			},
			{
				spell = "Immolate",
				target = "Training Dummy",
				icon = "Interface\\Icons\\Spell_Fire_Immolation",
				duration = 15,
				endTime = now + 2.3,
				isDot = true,
				color = { r = 0.90, g = 0.40, b = 0.15 },
			},
		};
	end

	TitanDoTs_PruneExpired();

	local dotsOnly = TitanGetVar(TITAN_DOTS_ID, "DotsOnly");
	local targetOnly = TitanGetVar(TITAN_DOTS_ID, "TargetOnly");
	local currentTarget = UnitExists("target") and UnitName("target") or nil;

	local list = {};
	for i = 1, getn(activeTimers) do
		local t = activeTimers[i];
		if ((not dotsOnly or t.isDot) and (not targetOnly or (currentTarget and t.target == currentTarget))) then
			table.insert(list, t);
		end
	end

	table.sort(list, function(a, b)
		return a.endTime < b.endTime;
	end);

	return list;
end

local function TitanDoTs_GetInlineSlot(index)
	if (not inlineSlots[index]) then
		local slot = CreateFrame("Button", "TitanPanelDoTsSlot" .. index, TitanPanelDoTsButton, "TitanDoTsIconTemplate");
		inlineSlots[index] = slot;
	end
	return inlineSlots[index];
end

local function TitanDoTs_GetBarRow(index)
	if (not barRows[index]) then
		local row = CreateFrame("Frame", "TitanDoTsBarRow" .. index, TitanDoTsFloatingFrame, "TitanDoTsBarRowTemplate");
		barRows[index] = row;
	end
	return barRows[index];
end

local function TitanDoTs_UpdateInline(visible)
	local showInline = TitanGetVar(TITAN_DOTS_ID, "ShowInlineIcons");
	local showTimers = TitanGetVar(TITAN_DOTS_ID, "ShowTimers");
	local textObj = getglobal("TitanPanelDoTsButtonText");
	local count = getn(visible);
	local now = GetTime();

	if (showInline and count > 0) then
		textObj:Hide();
		local xOffset = 0;
		for i = 1, count do
			local item = visible[i];
			local remaining = item.endTime - now;
			local slot = TitanDoTs_GetInlineSlot(i);
			local slotName = slot:GetName();
			local icon = getglobal(slotName .. "Icon");
			local border = getglobal(slotName .. "Border");
			local durationText = getglobal(slotName .. "Duration");

			slot.timerItem = item;
			slot.timeLeft = remaining;

			icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark");
			if (remaining < TITAN_DOTS_BLINK_THRESHOLD) then
				border:SetVertexColor(1.0, 0.15, 0.15);
				border:Show();
			else
				border:Hide();
			end

			local slotWidth = TITAN_DOTS_ICON_SIZE;
			if (showTimers) then
				durationText:SetText(TitanDoTs_FormatDuration(remaining));
				if (remaining < TITAN_DOTS_BLINK_THRESHOLD) then
					durationText:SetTextColor(1.0, 0.25, 0.25);
				else
					durationText:SetTextColor(1.0, 1.0, 1.0);
				end
				durationText:Show();
				slotWidth = TITAN_DOTS_ICON_SIZE + 2 + durationText:GetStringWidth();
			else
				durationText:SetText("");
				durationText:Hide();
			end

			slot:ClearAllPoints();
			slot:SetPoint("LEFT", TitanPanelDoTsButton, "LEFT", xOffset, 0);
			slot:SetWidth(slotWidth);
			slot:SetHeight(TITAN_DOTS_ICON_SIZE);
			slot:Show();

			xOffset = xOffset + slotWidth + TITAN_DOTS_ICON_GAP;
		end

		for i = count + 1, getn(inlineSlots) do
			inlineSlots[i]:Hide();
		end
		activeInlineSlots = count;

		local totalWidth = math.max(16, xOffset - TITAN_DOTS_ICON_GAP);
		local currentWidth = TitanPanelDoTsButton:GetWidth() or 0;
		if (math.abs(currentWidth - totalWidth) > 1) then
			TitanPanelDoTsButton:SetWidth(totalWidth);
			TitanPanelButton_Justify();
		end
	else
		for i = 1, getn(inlineSlots) do
			inlineSlots[i]:Hide();
		end
		activeInlineSlots = 0;

		if (count > 0) then
			textObj:SetText(TITAN_DOTS_EMPTY_TEXT .. ": " .. count);
		else
			textObj:SetText(TITAN_DOTS_EMPTY_TEXT);
		end
		textObj:Show();

		local totalWidth = math.max(36, textObj:GetStringWidth() + 4);
		local currentWidth = TitanPanelDoTsButton:GetWidth() or 0;
		if (math.abs(currentWidth - totalWidth) > 1) then
			TitanPanelDoTsButton:SetWidth(totalWidth);
			TitanPanelButton_Justify();
		end
	end
end

local function TitanDoTs_UpdateFloating(visible)
	local showFloating = TitanGetVar(TITAN_DOTS_ID, "ShowFloatingBars");
	local lockFloating = TitanGetVar(TITAN_DOTS_ID, "LockFloating");
	local targetOnly = TitanGetVar(TITAN_DOTS_ID, "TargetOnly");
	local count = getn(visible);

	if (not showFloating or (count == 0 and lockFloating and not testMode)) then
		TitanDoTsFloatingFrame:Hide();
		return;
	end

	TitanDoTsFloatingFrame:Show();
	local header = getglobal("TitanDoTsFloatingFrameHeader");
	local yStart = -2;
	if (not lockFloating or testMode) then
		header:Show();
		yStart = -18;
	else
		header:Hide();
	end

	local now = GetTime();
	for i = 1, count do
		local item = visible[i];
		local remaining = math.max(0, item.endTime - now);
		local row = TitanDoTs_GetBarRow(i);
		local rowName = row:GetName();
		local icon = getglobal(rowName .. "Icon");
		local bar = getglobal(rowName .. "Bar");
		local text = getglobal(rowName .. "BarText");
		local timeText = getglobal(rowName .. "BarTime");

		icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark");
		bar:SetMinMaxValues(0, item.duration);
		bar:SetValue(remaining);

		if (remaining < TITAN_DOTS_BLINK_THRESHOLD) then
			bar:SetStatusBarColor(0.95, 0.20, 0.20);
		elseif (item.color) then
			bar:SetStatusBarColor(item.color.r, item.color.g, item.color.b);
		else
			bar:SetStatusBarColor(0.80, 0.40, 0.80);
		end

		if (targetOnly) then
			text:SetText(item.spell);
		else
			text:SetText(item.spell .. " - " .. item.target);
		end
		timeText:SetText(TitanDoTs_FormatDuration(remaining));

		row:ClearAllPoints();
		row:SetPoint("TOPLEFT", TitanDoTsFloatingFrame, "TOPLEFT", 2, yStart - (i - 1) * TITAN_DOTS_BAR_ROW_HEIGHT);
		row:Show();
	end

	for i = count + 1, getn(barRows) do
		barRows[i]:Hide();
	end

	local totalHeight = math.abs(yStart) + math.max(1, count) * TITAN_DOTS_BAR_ROW_HEIGHT + 2;
	TitanDoTsFloatingFrame:SetHeight(totalHeight);
end

function TitanDoTs_UpdateAll()
	if (not TitanModule_IsEnabled(TITAN_DOTS_ID) or not TitanPanelDoTsButton:IsVisible()) then
		return;
	end
	local visible = TitanDoTs_GetVisibleTimers();
	TitanDoTs_UpdateInline(visible);
	TitanDoTs_UpdateFloating(visible);
end

function TitanPanelDoTsButton_OnUpdate(elapsed)
	if (not TitanModule_IsEnabled(TITAN_DOTS_ID) or not TitanPanelDoTsButton:IsVisible()) then
		return;
	end

	blinkAlpha = blinkAlpha + blinkDir * elapsed * 2.2;
	if (blinkAlpha <= 0.35) then
		blinkAlpha = 0.35;
		blinkDir = 1;
	elseif (blinkAlpha >= 1.0) then
		blinkAlpha = 1.0;
		blinkDir = -1;
	end

	for i = 1, activeInlineSlots do
		local slot = inlineSlots[i];
		if (slot.timeLeft and slot.timeLeft > 0 and slot.timeLeft < TITAN_DOTS_BLINK_THRESHOLD) then
			slot:SetAlpha(blinkAlpha);
		else
			slot:SetAlpha(1.0);
		end
	end

	updateTimer = updateTimer + elapsed;
	if (updateTimer >= TITAN_DOTS_UPDATE_INTERVAL) then
		updateTimer = 0;
		TitanDoTs_UpdateAll();
	end
end

function TitanDoTsFloating_OnDragStart()
	if (not TitanGetVar(TITAN_DOTS_ID, "LockFloating") and arg1 == "LeftButton") then
		TitanDoTsFloatingFrame:StartMoving();
	end
end

function TitanDoTsFloating_OnDragStop()
	TitanDoTsFloatingFrame:StopMovingOrSizing();
	local point, _, _, x, y = TitanDoTsFloatingFrame:GetPoint();
	if (point) then
		TitanSetVar(TITAN_DOTS_ID, "FloatPoint", point);
		TitanSetVar(TITAN_DOTS_ID, "FloatX", x or 0);
		TitanSetVar(TITAN_DOTS_ID, "FloatY", y or -120);
	end
end

function TitanPanelDoTsButton_GetTooltipText()
	TitanDoTs_PruneExpired();
	if (getn(activeTimers) == 0) then
		return TITAN_DOTS_TOOLTIP_EMPTY;
	end

	local now = GetTime();
	local byTarget = {};
	local order = {};
	for i = 1, getn(activeTimers) do
		local t = activeTimers[i];
		if (not byTarget[t.target]) then
			byTarget[t.target] = {};
			table.insert(order, t.target);
		end
		table.insert(byTarget[t.target], t);
	end

	local lines = {};
	for i = 1, getn(order) do
		local targetName = order[i];
		table.insert(lines, TitanUtils_GetHighlightText(targetName));
		local list = byTarget[targetName];
		for j = 1, getn(list) do
			local t = list[j];
			local rem = math.max(0, t.endTime - now);
			table.insert(lines, "  " .. t.spell .. "\t" .. TitanUtils_GetGreenText(TitanDoTs_FormatDuration(rem)));
		end
	end

	table.insert(lines, "\n" .. TitanUtils_GetGreenText(TITAN_DOTS_TOOLTIP_HINT));
	return table.concat(lines, "\n");
end

function TitanPanelDoTsIcon_OnEnter()
	TitanUtils_StopAutoHideCounting(this:GetName());
	local pos = TitanUtils_GetRealPosition(TITAN_DOTS_ID);
	local anchor = "ANCHOR_BOTTOMLEFT";
	if (pos == TITAN_PANEL_PLACE_BOTTOM) then
		anchor = "ANCHOR_TOPLEFT";
	end
	GameTooltip:SetOwner(this, anchor);
	if (this.timerItem) then
		GameTooltip:SetText(this.timerItem.spell, 1, 1, 1);
		GameTooltip:AddLine(this.timerItem.target .. " - " .. TitanDoTs_FormatDuration(this.timeLeft or 0), 0.8, 0.8, 0.8);
	else
		GameTooltip:SetText(TITAN_DOTS_TOOLTIP_TITLE, 1, 1, 1);
	end
	GameTooltip:Show();
end

function TitanPanelDoTsIcon_OnLeave()
	TitanUtils_StartAutoHideCounting();
	GameTooltip:Hide();
end

function TitanPanelDoTsIcon_OnClick(button)
	if (button == "RightButton") then
		TitanUtils_CloseAllControlFrames();
		if (TitanPanelRightClickMenu_IsVisible()) then
			TitanPanelRightClickMenu_Close();
		end
		ToggleDropDownMenu(1, nil, TitanPanelDoTsButtonRightClickMenu, this, 0, 0);
	end
end

function TitanPanelDoTs_ToggleVar()
	local var = this.value;
	if (not var) then
		return;
	end
	TitanToggleVar(TITAN_DOTS_ID, var);
	TitanDoTs_UpdateAll();
end

function TitanPanelDoTs_ToggleTest()
	testMode = not testMode;
	TitanDoTs_UpdateAll();
end

function TitanPanelDoTs_ResetPos()
	TitanSetVar(TITAN_DOTS_ID, "FloatPoint", "CENTER");
	TitanSetVar(TITAN_DOTS_ID, "FloatX", 0);
	TitanSetVar(TITAN_DOTS_ID, "FloatY", -120);
	TitanDoTs_RestoreFloatingPosition();
	TitanDoTs_UpdateAll();
end

local function TitanPanelDoTs_AddMenuToggle(text, var)
	local info = {};
	info.text = text;
	info.value = var;
	info.func = TitanPanelDoTs_ToggleVar;
	info.checked = TitanGetVar(TITAN_DOTS_ID, var);
	info.keepShownOnClick = 1;
	UIDropDownMenu_AddButton(info);
end

function TitanPanelRightClickMenu_PrepareDoTsMenu()
	TitanPanelRightClickMenu_AddTitle(TITAN_DOTS_MENU_TEXT);
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_SHOW_INLINE, "ShowInlineIcons");
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_SHOW_FLOATING, "ShowFloatingBars");
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_LOCK_FLOATING, "LockFloating");
	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_TARGET_ONLY, "TargetOnly");
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_SHOW_TIMERS, "ShowTimers");
	TitanPanelDoTs_AddMenuToggle(TITAN_DOTS_MENU_DOTS_ONLY, "DotsOnly");
	TitanPanelRightClickMenu_AddSpacer();

	local testInfo = {};
	testInfo.text = TITAN_DOTS_MENU_TEST_FLOATING;
	testInfo.func = TitanPanelDoTs_ToggleTest;
	testInfo.checked = testMode;
	testInfo.keepShownOnClick = 1;
	UIDropDownMenu_AddButton(testInfo);

	local resetInfo = {};
	resetInfo.text = TITAN_DOTS_MENU_RESET_POS;
	resetInfo.func = TitanPanelDoTs_ResetPos;
	UIDropDownMenu_AddButton(resetInfo);

	TitanPanelRightClickMenu_AddSpacer();
	TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE, TITAN_DOTS_ID, TITAN_PANEL_MENU_FUNC_HIDE);
end
