-- Bot Commander (EXPERIMENTAL - lightly tested): a control panel for the LoA-Pandaria-Playerbots module (MoP 5.4.8 client, interface 50400).
--
-- It only sends chat the server already understands, so it needs no server changes:
--   * ".playerbots bot addclass <class>" / "add <name>" / "remove <name>" as a SAY command (the server eats it).
--   * Group orders ("follow", "stay", "attack", ...) in party/raid chat: every bot in the group obeys its master.
--   * Per-bot orders, including "talents spec <name>", as a whisper to that bot.
--   * ".playerbots bot init=auto <name>" re-levels a bot to you with gear matched to your gear score, keeping its spec.
-- Bots ignore addon-channel messages (PlayerbotAI skips CHAT_MSG_ADDON), which is why plain chat is used.
--
-- Saved bots: "Save" puts a bot on your friends list and in BotCommanderDB.saved, so it can be called back later
-- from the Saved bots panel (".playerbots bot add <name>"; a class bot more than 3 levels off is re-geared on add).

local ADDON = ...
BotCommanderDB = BotCommanderDB or {}

-- addclass names (PlayerbotMgr.cpp) per class token, in the order the buttons are shown.
local CLASSES = {
    { token = "WARRIOR",     cmd = "warrior", label = "Warrior" },
    { token = "PALADIN",     cmd = "paladin", label = "Paladin" },
    { token = "HUNTER",      cmd = "hunter",  label = "Hunter" },
    { token = "ROGUE",       cmd = "rogue",   label = "Rogue" },
    { token = "PRIEST",      cmd = "priest",  label = "Priest" },
    { token = "DEATHKNIGHT", cmd = "dk",      label = "DK" },
    { token = "SHAMAN",      cmd = "shaman",  label = "Shaman" },
    { token = "MAGE",        cmd = "mage",    label = "Mage" },
    { token = "WARLOCK",     cmd = "warlock", label = "Warlock" },
    { token = "MONK",        cmd = "monk",    label = "Monk" },
    { token = "DRUID",       cmd = "druid",   label = "Druid" },
}

-- AiPlayerbot.PremadeSpecName.<class>.<n> from playerbots.conf: { menu label, spec name the bot expects }.
local SPECS = {
    WARRIOR     = { { "Arms", "arms pve" }, { "Fury", "fury pve" }, { "Protection", "prot pve" } },
    PALADIN     = { { "Holy", "holy pve" }, { "Protection", "prot pve" }, { "Retribution", "ret pve" } },
    HUNTER      = { { "Beast Mastery", "bm pve" }, { "Marksmanship", "mm pve" }, { "Survival", "surv pve" } },
    ROGUE       = { { "Assassination", "as pve" }, { "Combat", "combat pve" }, { "Subtlety", "subtlety pve" } },
    PRIEST      = { { "Discipline", "disc pve" }, { "Holy", "holy pve" }, { "Shadow", "shadow pve" } },
    DEATHKNIGHT = { { "Blood", "blood pve" }, { "Frost", "frost pve" }, { "Unholy", "unholy pve" } },
    SHAMAN      = { { "Elemental", "ele pve" }, { "Enhancement", "enh pve" }, { "Restoration", "resto pve" } },
    MAGE        = { { "Arcane", "arcane pve" }, { "Fire", "fire pve" }, { "Frost", "frost pve" } },
    WARLOCK     = { { "Affliction", "affli pve" }, { "Demonology", "demo pve" }, { "Destruction", "destro pve" } },
    MONK        = { { "Brewmaster", "brewmaster pve" }, { "Mistweaver", "mistweaver pve" }, { "Windwalker", "windwalker pve" } },
    DRUID       = { { "Balance", "balance pve" }, { "Feral", "feral pve" }, { "Guardian", "guardian pve" }, { "Restoration", "restoration pve" } },
}

-- Group orders, sent to party/raid chat. { button label, bot command, tooltip }.
local GROUP_ORDERS = {
    { "Follow",   "follow",       "All bots follow you." },
    { "Stay",     "stay",         "All bots hold their position." },
    { "Attack",   "attack",       "All bots attack your target." },
    { "Tank",     "tank attack",  "Tanks attack your target." },
    { "Max DPS",  "max dps",      "Bots use their full damage rotation." },
    { "Flee",     "flee",         "All bots run away from combat with you." },
    { "Summon",   "summon",       "Bots teleport to you." },
    { "Revive",   "revive",       "Dead bots release and revive." },
}

local WIDTH = 420
local COMPACT_WIDTH = 370 -- wide enough for the 4-per-row group orders
local SAVED_WIDTH = 250
local MAX_SAVED_ROWS = 30
local ROW_HEIGHT = 22
local MAX_ROWS = 10

---------------------------------------------------------------------------------------------------------------------
-- Sending

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99Bot Commander|r: " .. msg)
end

local function ServerCommand(cmd)
    SendChatMessage(".playerbots bot " .. cmd, "SAY")
end

local function GroupChannel()
    -- A dungeon finder group is an instance group: its chat is INSTANCE_CHAT, not PARTY/RAID.
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        return "INSTANCE_CHAT"
    elseif IsInRaid() then
        return "RAID"
    elseif GetNumGroupMembers() > 0 then
        return "PARTY"
    end
end

local function GroupOrder(cmd)
    local channel = GroupChannel()
    if not channel then
        Print("you are not in a group.")
        return
    end
    SendChatMessage(cmd, channel)
end

local function Whisper(name, cmd)
    SendChatMessage(cmd, "WHISPER", nil, name)
end

local function LevelToMe(name)
    ServerCommand("init=auto " .. name)
end

local RefreshSaved -- defined with the Saved bots panel

local function SaveBot(member)
    BotCommanderDB.saved = BotCommanderDB.saved or {}
    BotCommanderDB.saved[member.name] = { class = member.class }
    if GetNumFriends() < 100 then
        AddFriend(member.name)
    end
    Print("saved " .. member.name .. ".")
    if RefreshSaved then RefreshSaved() end
end

local function ForgetBot(name)
    if BotCommanderDB.saved then
        BotCommanderDB.saved[name] = nil
    end
    RemoveFriend(name)
    if RefreshSaved then RefreshSaved() end
end

---------------------------------------------------------------------------------------------------------------------
-- Group members (everyone in the group but you; real players simply ignore the whispers)

local function GetMembers()
    local members = {}
    local raid = IsInRaid()
    local count = raid and GetNumGroupMembers() or GetNumSubgroupMembers()
    for i = 1, count do
        local unit = (raid and "raid" or "party") .. i
        if UnitExists(unit) and not UnitIsUnit(unit, "player") then
            local name, realm = UnitName(unit)
            if name then
                if realm and realm ~= "" then
                    name = name .. "-" .. realm
                end
                local _, token = UnitClass(unit)
                table.insert(members, { name = name, class = token, unit = unit })
            end
        end
    end
    return members
end

---------------------------------------------------------------------------------------------------------------------
-- UI helpers

local frame = CreateFrame("Frame", "BotCommanderFrame", UIParent)
frame:SetSize(WIDTH, 200)
frame:SetPoint("CENTER")
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetClampedToScreen(true)
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    BotCommanderDB.pos = { point, relPoint, x, y }
end)
frame:Hide()
tinsert(UISpecialFrames, "BotCommanderFrame") -- Escape closes it

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetText("Bot Commander")

local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -6, -6)

local SetCompact -- defined after every section exists

local function Label(text, anchor, yOffset)
    local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yOffset)
    fs:SetText(text)
    return fs
end

local function Button(parent, text, width, onClick, tooltip)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 20)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    if tooltip then
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", GameTooltip_Hide)
    end
    return b
end

local function ColorButtonText(button, classToken)
    local color = RAID_CLASS_COLORS[classToken]
    if color then
        button:GetFontString():SetTextColor(color.r, color.g, color.b)
    end
end

local compactToggle = Button(frame, "Compact", 64, function() SetCompact(not BotCommanderDB.compact) end,
    "Compact: show only the bot orders (for encounters). Full: show everything, including adding bots.")
compactToggle:SetPoint("TOPLEFT", 14, -14)

-- Lays buttons out in a grid under `anchor`; returns the last row's first button for further anchoring.
local function Grid(buttons, anchor, perRow, width, yOffset)
    local rowStart
    for i, b in ipairs(buttons) do
        local col = (i - 1) % perRow
        if col == 0 then
            if rowStart then
                b:SetPoint("TOPLEFT", rowStart, "BOTTOMLEFT", 0, -2)
            else
                b:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yOffset)
            end
            rowStart = b
        else
            b:SetPoint("LEFT", buttons[i - 1], "RIGHT", 2, 0)
        end
    end
    return rowStart
end

---------------------------------------------------------------------------------------------------------------------
-- Section 1: add bots

local topAnchor = CreateFrame("Frame", nil, frame)
topAnchor:SetSize(1, 1)
topAnchor:SetPoint("TOPLEFT", 18, -36)

local addLabel = Label("Add a bot by class:", topAnchor, 0)

local classButtons = {}
for _, c in ipairs(CLASSES) do
    local b = Button(frame, c.label, 65, function() ServerCommand("addclass " .. c.cmd) end,
        "Add a " .. c.label .. " bot to your group.")
    ColorButtonText(b, c.token)
    table.insert(classButtons, b)
end
local lastClassRow = Grid(classButtons, addLabel, 5, 65, -4)

local nameLabel = Label("Add or remove by name:", lastClassRow, -8)

local nameBox = CreateFrame("EditBox", "BotCommanderNameBox", frame, "InputBoxTemplate")
nameBox:SetSize(150, 20)
nameBox:SetPoint("TOPLEFT", nameLabel, "BOTTOMLEFT", 6, -2)
nameBox:SetAutoFocus(false)
nameBox:SetScript("OnEscapePressed", nameBox.ClearFocus)

local function NameFromBox()
    local name = strtrim(nameBox:GetText() or "")
    if name == "" then
        Print("type a character name first.")
        return
    end
    return name
end

local addByName = Button(frame, "Add", 60, function()
    local name = NameFromBox()
    if name then ServerCommand("add " .. name) end
end, "Log in one of your own characters (or a bot) by name as a bot.")
addByName:SetPoint("LEFT", nameBox, "RIGHT", 4, 0)
nameBox:SetScript("OnEnterPressed", function() addByName:Click() end)

local removeByName = Button(frame, "Remove", 66, function()
    local name = NameFromBox()
    if name then ServerCommand("remove " .. name) end
end, "Log that bot out.")
removeByName:SetPoint("LEFT", addByName, "RIGHT", 2, 0)

---------------------------------------------------------------------------------------------------------------------
-- Section 2: group orders

local orderLabel = Label("Orders to the whole group:", nameBox, -8)
orderLabel:SetPoint("TOPLEFT", nameBox, "BOTTOMLEFT", -6, -8)

-- The add-bot section, hidden in compact mode.
local addWidgets = { addLabel, nameLabel, nameBox, addByName, removeByName }
for _, b in ipairs(classButtons) do table.insert(addWidgets, b) end

local orderButtons = {}
for _, o in ipairs(GROUP_ORDERS) do
    table.insert(orderButtons, Button(frame, o[1], 82, function() GroupOrder(o[2]) end, o[3]))
end
local lastOrderRow = Grid(orderButtons, orderLabel, 4, 82, -4)

---------------------------------------------------------------------------------------------------------------------
-- Section 3: one row per group member

local membersLabel = Label("Group members:", lastOrderRow, -8)

local removeAll = Button(frame, "Remove all", 80, function()
    for _, m in ipairs(GetMembers()) do
        ServerCommand("remove " .. m.name)
    end
end, "Log out every bot in your group.")
removeAll:SetPoint("TOPRIGHT", lastOrderRow, "BOTTOMLEFT", WIDTH - 36, -4)

local levelAll = Button(frame, "Level all", 80, function()
    for _, m in ipairs(GetMembers()) do
        LevelToMe(m.name)
    end
end, "Bring every bot in your group to your level, with gear near your gear score. Each bot keeps its spec.")
levelAll:SetPoint("RIGHT", removeAll, "LEFT", -2, 0)

local savedToggle = Button(frame, "Saved bots", 80, function()
    BotCommanderSavedFrame:SetShown(not BotCommanderSavedFrame:IsShown())
end, "Show the bots you saved, to call them back.")
savedToggle:SetPoint("RIGHT", levelAll, "LEFT", -2, 0)

local specMenu = CreateFrame("Frame", "BotCommanderSpecMenu", UIParent, "UIDropDownMenuTemplate")
local specMenuTarget

UIDropDownMenu_Initialize(specMenu, function(self, level)
    if not specMenuTarget then return end
    local info = UIDropDownMenu_CreateInfo()
    info.text = specMenuTarget.name
    info.isTitle = true
    info.notCheckable = true
    UIDropDownMenu_AddButton(info, level)

    for _, spec in ipairs(SPECS[specMenuTarget.class] or {}) do
        info = UIDropDownMenu_CreateInfo()
        info.text = spec[1]
        info.notCheckable = true
        info.func = function() Whisper(specMenuTarget.name, "talents spec " .. spec[2]) end
        UIDropDownMenu_AddButton(info, level)
    end

    info = UIDropDownMenu_CreateInfo()
    info.text = "Auto-pick talents"
    info.notCheckable = true
    info.func = function() Whisper(specMenuTarget.name, "talents autopick") end
    UIDropDownMenu_AddButton(info, level)
end, "MENU")

local rows = {}

local function CreateRow(i)
    local row = CreateFrame("Frame", nil, frame)
    row:SetSize(WIDTH - 36, ROW_HEIGHT)
    if i == 1 then
        row:SetPoint("TOPLEFT", membersLabel, "BOTTOMLEFT", 0, -8)
    else
        row:SetPoint("TOPLEFT", rows[i - 1], "BOTTOMLEFT", 0, 0)
    end

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", 0, 0)
    row.name:SetWidth(100)
    row.name:SetJustifyH("LEFT")

    row.spec = Button(row, "Spec", 46, function(self)
        specMenuTarget = row.member
        ToggleDropDownMenu(1, nil, specMenu, self, 0, 0)
    end, "Change this bot's specialization.")
    row.spec:SetPoint("LEFT", row.name, "RIGHT", 2, 0)

    row.follow = Button(row, "Follow", 54, function() Whisper(row.member.name, "follow") end)
    row.follow:SetPoint("LEFT", row.spec, "RIGHT", 2, 0)

    row.stay = Button(row, "Stay", 42, function() Whisper(row.member.name, "stay") end)
    row.stay:SetPoint("LEFT", row.follow, "RIGHT", 2, 0)

    row.level = Button(row, "Level", 46, function() LevelToMe(row.member.name) end,
        "Bring this bot to your level, with gear near your gear score. It keeps its spec.")
    row.level:SetPoint("LEFT", row.stay, "RIGHT", 2, 0)

    row.save = Button(row, "Save", 42, function() SaveBot(row.member) end,
        "Add this bot to your friends list and the Saved bots panel, to call it back later.")
    row.save:SetPoint("LEFT", row.level, "RIGHT", 2, 0)

    row.remove = Button(row, "X", 24, function() ServerCommand("remove " .. row.member.name) end, "Log this bot out.")
    row.remove:SetPoint("LEFT", row.save, "RIGHT", 2, 0)

    rows[i] = row
    return row
end

-- Compact rows keep only the orders: name, Follow, Stay.
local function ApplyRowMode(row)
    local compact = BotCommanderDB.compact
    row:SetWidth((compact and COMPACT_WIDTH or WIDTH) - 36)
    row.spec:SetShown(not compact)
    row.level:SetShown(not compact)
    row.save:SetShown(not compact)
    row.remove:SetShown(not compact)
    row.follow:ClearAllPoints()
    row.follow:SetPoint("LEFT", compact and row.name or row.spec, "RIGHT", 2, 0)
end

local emptyText = frame:CreateFontString(nil, "OVERLAY", "GameFontDisable")
emptyText:SetPoint("TOPLEFT", membersLabel, "BOTTOMLEFT", 0, -10)
emptyText:SetText("No one in your group yet.")

local function Refresh()
    local members = GetMembers()
    local shown = math.min(#members, MAX_ROWS)

    for i = 1, shown do
        local row = rows[i] or CreateRow(i)
        local m = members[i]
        row.member = m
        ApplyRowMode(row)
        row.name:SetText(m.name)
        local color = RAID_CLASS_COLORS[m.class]
        if color then
            row.name:SetTextColor(color.r, color.g, color.b)
        else
            row.name:SetTextColor(1, 1, 1)
        end
        row:Show()
    end
    for i = shown + 1, #rows do
        rows[i]:Hide()
    end
    emptyText:SetShown(shown == 0)

    -- Height: everything above the member rows, plus the rows (or the "empty" line).
    local top = frame:GetTop()
    local listTop = membersLabel:GetBottom()
    if top and listTop then
        frame:SetHeight((top - listTop) + 8 + math.max(shown, 1) * ROW_HEIGHT + 18)
    end
end

---------------------------------------------------------------------------------------------------------------------
-- Saved bots panel (to the right of the main frame)

local saved = CreateFrame("Frame", "BotCommanderSavedFrame", frame)
saved:SetSize(SAVED_WIDTH, 100)
saved:SetPoint("TOPLEFT", frame, "TOPRIGHT", -4, 0)
saved:SetBackdrop(frame:GetBackdrop())
saved:Hide()

local savedTitle = saved:CreateFontString(nil, "OVERLAY", "GameFontNormal")
savedTitle:SetPoint("TOP", 0, -16)
savedTitle:SetText("Saved bots")

local savedClose = CreateFrame("Button", nil, saved, "UIPanelCloseButton")
savedClose:SetPoint("TOPRIGHT", -6, -6)

local savedEmpty = saved:CreateFontString(nil, "OVERLAY", "GameFontDisable")
savedEmpty:SetPoint("TOPLEFT", 18, -40)
savedEmpty:SetWidth(SAVED_WIDTH - 36)
savedEmpty:SetJustifyH("LEFT")
savedEmpty:SetText("No saved bots. Use Save on a bot in your group.")

local savedRows = {}

local function CreateSavedRow(i)
    local row = CreateFrame("Frame", nil, saved)
    row:SetSize(SAVED_WIDTH - 36, ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 18, -38 - (i - 1) * ROW_HEIGHT)

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", 0, 0)
    row.name:SetWidth(110)
    row.name:SetJustifyH("LEFT")

    row.call = Button(row, "Call", 44, function() ServerCommand("add " .. row.botName) end,
        "Log this bot in and bring it to your group.")
    row.call:SetPoint("LEFT", row.name, "RIGHT", 2, 0)

    row.forget = Button(row, "Forget", 52, function() ForgetBot(row.botName) end,
        "Remove from Saved bots and your friends list.")
    row.forget:SetPoint("LEFT", row.call, "RIGHT", 2, 0)

    savedRows[i] = row
    return row
end

RefreshSaved = function()
    local names = {}
    for name in pairs(BotCommanderDB.saved or {}) do
        table.insert(names, name)
    end
    table.sort(names)

    local shown = math.min(#names, MAX_SAVED_ROWS)
    for i = 1, shown do
        local row = savedRows[i] or CreateSavedRow(i)
        local name = names[i]
        row.botName = name
        row.name:SetText(name)
        local color = RAID_CLASS_COLORS[BotCommanderDB.saved[name].class]
        if color then
            row.name:SetTextColor(color.r, color.g, color.b)
        else
            row.name:SetTextColor(1, 1, 1)
        end
        row:Show()
    end
    for i = shown + 1, #savedRows do
        savedRows[i]:Hide()
    end
    savedEmpty:SetShown(shown == 0)
    saved:SetHeight(38 + math.max(shown, 2) * ROW_HEIGHT + 18)
end

saved:SetScript("OnShow", RefreshSaved)

---------------------------------------------------------------------------------------------------------------------
-- Compact mode: only the group orders and each bot's Follow/Stay, to keep the panel small during an encounter.

-- The frame's height is measured from its anchors, which the client lays out on the next frame: refresh again then.
local relayout = CreateFrame("Frame")
relayout:Hide()
relayout:SetScript("OnUpdate", function(self)
    self:Hide()
    if frame:IsShown() then Refresh() end
end)

SetCompact = function(compact)
    BotCommanderDB.compact = compact and true or nil
    for _, w in ipairs(addWidgets) do
        w:SetShown(not compact)
    end
    if compact then nameBox:ClearFocus() end
    removeAll:SetShown(not compact)
    levelAll:SetShown(not compact)
    savedToggle:SetShown(not compact)
    if compact then saved:Hide() end

    orderLabel:ClearAllPoints()
    if compact then
        orderLabel:SetPoint("TOPLEFT", topAnchor, "BOTTOMLEFT", 0, -4)
    else
        orderLabel:SetPoint("TOPLEFT", nameBox, "BOTTOMLEFT", -6, -8)
    end

    frame:SetWidth(compact and COMPACT_WIDTH or WIDTH)
    compactToggle:SetText(compact and "Full" or "Compact")
    for _, row in ipairs(rows) do ApplyRowMode(row) end
    if frame:IsShown() then Refresh() end
    relayout:Show()
end

---------------------------------------------------------------------------------------------------------------------
-- Minimap button: left-click opens/closes the panel, right-click the Saved bots panel, drag to move it around the map.

local minimapButton = CreateFrame("Button", "BotCommanderMinimapButton", Minimap)
minimapButton:SetSize(31, 31)
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetFrameLevel(8)
minimapButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
minimapButton:RegisterForDrag("LeftButton")
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local mmBackground = minimapButton:CreateTexture(nil, "BACKGROUND")
mmBackground:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
mmBackground:SetSize(20, 20)
mmBackground:SetPoint("TOPLEFT", 7, -5)

local mmIcon = minimapButton:CreateTexture(nil, "ARTWORK")
mmIcon:SetTexture("Interface\\Icons\\INV_Misc_GroupNeedMore")
mmIcon:SetSize(20, 20)
mmIcon:SetPoint("TOPLEFT", 6, -5)
mmIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local mmBorder = minimapButton:CreateTexture(nil, "OVERLAY")
mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
mmBorder:SetSize(53, 53)
mmBorder:SetPoint("TOPLEFT")

local function PlaceMinimapButton()
    local angle = math.rad((BotCommanderDB.minimap and BotCommanderDB.minimap.angle) or 225)
    local radius = (Minimap:GetWidth() / 2) + 10
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function DragMinimapButton()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    BotCommanderDB.minimap = BotCommanderDB.minimap or {}
    BotCommanderDB.minimap.angle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
    PlaceMinimapButton()
end

local function SetMinimapButtonShown(show)
    BotCommanderDB.minimap = BotCommanderDB.minimap or {}
    BotCommanderDB.minimap.hide = not show
    minimapButton:SetShown(show)
end

minimapButton:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", DragMinimapButton)
end)
minimapButton:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
end)
minimapButton:SetScript("OnClick", function(self, mouseButton)
    if mouseButton == "LeftButton" and IsShiftKeyDown() then
        SetCompact(not BotCommanderDB.compact)
        frame:Show()
    elseif mouseButton == "RightButton" then
        if not frame:IsShown() then frame:Show() end
        if BotCommanderDB.compact then SetCompact(false) end -- Saved bots is a full-mode panel
        saved:SetShown(not saved:IsShown())
    else
        frame:SetShown(not frame:IsShown())
    end
end)
minimapButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Bot Commander")
    GameTooltip:AddLine("Left-click: open or close the panel", 1, 1, 1)
    GameTooltip:AddLine("Shift-click: compact (orders only) or full panel", 1, 1, 1)
    GameTooltip:AddLine("Right-click: Saved bots", 1, 1, 1)
    GameTooltip:AddLine("Drag: move this button", 1, 1, 1)
    GameTooltip:Show()
end)
minimapButton:SetScript("OnLeave", GameTooltip_Hide)

---------------------------------------------------------------------------------------------------------------------
-- Events and slash command

frame:SetScript("OnShow", Refresh)
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        local pos = BotCommanderDB.pos
        if pos then
            self:ClearAllPoints()
            self:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
        end
        PlaceMinimapButton()
        minimapButton:SetShown(not (BotCommanderDB.minimap and BotCommanderDB.minimap.hide))
        SetCompact(BotCommanderDB.compact)
    elseif event == "GROUP_ROSTER_UPDATE" and self:IsShown() then
        Refresh()
    end
end)

SLASH_BOTCOMMANDER1 = "/botc"
SLASH_BOTCOMMANDER2 = "/botcommander"
SlashCmdList.BOTCOMMANDER = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "minimap" then
        SetMinimapButtonShown(not minimapButton:IsShown())
        Print("minimap button " .. (minimapButton:IsShown() and "shown." or "hidden. Type /botc minimap to show it again."))
    elseif msg == "compact" or msg == "full" then
        SetCompact(msg == "compact")
        frame:Show()
    else
        frame:SetShown(not frame:IsShown())
    end
end
