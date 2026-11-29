-- Fury's Tank Tools - taunt list
-- One row per mob you taunted: its name, a bar with the time left on your taunt, the taunt
-- counter (how close it is to taunt immunity) and, when it is immune, how long that lasts.
-- When your taunt drops (runs out, or is lost early) the row flashes red for a few seconds,
-- then goes away. Dead mobs leave the list at once. Written from scratch.
--
-- How it knows: the game sends an event when an effect starts, refreshes or ends on any unit,
-- with that unit's ID and name. We listen only for the Taunt effect you applied, and for the
-- Taunt Counter and Taunt Immunity effects (from anyone), so the cost in a big fight stays small.
-- Numbers (how long a taunt lasts, how many stacks, how long immunity lasts) come from the game
-- each time, never from this file, so a game change needs no update here.

local TT = FurysTankTools

local TAUNT_IDS   = { 38254, 38541 }
local COUNTER_ID  = 52790
local IMMUNE_ID   = 52788
local LOST_SHOW   = 3000      -- ms a dropped taunt stays on the list, flashing red
local DEATH_WAIT  = 700       -- ms to wait after a taunt ends before calling it lost: a dying mob
                              -- loses its taunt a moment before the game says it died
local WARN_AT     = 5000      -- ms left when a bar turns orange
local TICK        = 100
local NAME        = "FurysTankTools_Taunts"
local ROW_H, WIDTH, PAD, BAR_H = 24, 260, 6, 20

local win, box, bg, edge, title
local rowControls = {}       -- index -> controls
local mobs = {}              -- unitId -> { name, endMs, lenMs, lostAt, stacks, immuneEnd, difficulty, seen }
local running = false

local function Now()
    return GetFrameTimeMilliseconds()
end

local function CleanName(name)
    return zo_strformat("<<1>>", name or "")
end

-- How big a mob is, read while it is under the crosshair or in the boss bar. Unknown is 0.
local function Difficulty(name)
    for index = 1, MAX_BOSSES do
        local tag = "boss" .. index
        if DoesUnitExist(tag) and CleanName(GetUnitName(tag)) == name then
            return MONSTER_DIFFICULTY_DEADLY
        end
    end
    if DoesUnitExist("reticleover") and CleanName(GetUnitName("reticleover")) == name then
        return GetUnitDifficulty("reticleover")
    end
    return 0
end

local function Mob(unitId, unitName)
    local mob = mobs[unitId]
    if not mob then
        mob = { name = CleanName(unitName), stacks = 0, immuneEnd = 0, difficulty = 0, endMs = 0, lenMs = 0 }
        mobs[unitId] = mob
    end
    if mob.difficulty == 0 then mob.difficulty = Difficulty(mob.name) end
    return mob
end

------------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------------
local function OnTaunt(_, changeType, _, _, _, beginTime, endTime, _, _, _, _, _, _, unitName, unitId)
    local now = Now()
    if changeType == EFFECT_RESULT_FADED then
        local mob = mobs[unitId]
        if mob and not mob.lostAt and not mob.fadedAt then mob.fadedAt = now end
        return
    end
    local mob = Mob(unitId, unitName)
    mob.endMs = endTime * 1000
    mob.lenMs = (endTime - beginTime) * 1000
    mob.lostAt = nil
    mob.fadedAt = nil
    mob.mine = true
end

local function OnCounter(_, changeType, _, _, _, _, _, stackCount, _, _, _, _, _, unitName, unitId)
    local mob = mobs[unitId]
    if not mob then return end
    if changeType == EFFECT_RESULT_FADED then mob.stacks = 0 else mob.stacks = stackCount end
end

local function OnImmune(_, changeType, _, _, _, _, endTime, _, _, _, _, _, _, unitName, unitId)
    local mob = mobs[unitId]
    if not mob then return end
    if changeType == EFFECT_RESULT_FADED then mob.immuneEnd = 0 else mob.immuneEnd = endTime * 1000 end
end

local function OnDied(_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, targetUnitId)
    mobs[targetUnitId] = nil
end

local function OnCombat(_, inCombat)
    if inCombat then return end
    -- Out of combat for two seconds: the fight is over, empty the list.
    zo_callLater(function()
        if not IsUnitInCombat("player") then mobs = {} end
    end, 2000)
end

------------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------------
local function RowControls(index)
    local row = rowControls[index]
    if row then return row end
    local T = TT.Theme
    local prefix = NAME .. "Row" .. index
    row = {}
    row.back = T.Rect(prefix .. "Back", box, T.STRIPE, DL_BACKGROUND, 2)
    row.back:SetDimensions(WIDTH - 2 * PAD, BAR_H)
    row.fill = T.Rect(prefix .. "Fill", box, T.SELECT, DL_BACKGROUND, 3)
    row.fill:SetHeight(BAR_H)
    row.name = WINDOW_MANAGER:CreateControl(prefix .. "Name", box, CT_LABEL)
    row.name:SetFont("ZoFontGameSmall")
    row.name:SetDrawLayer(DL_TEXT)
    row.info = WINDOW_MANAGER:CreateControl(prefix .. "Info", box, CT_LABEL)
    row.info:SetFont("ZoFontGameBold")
    row.info:SetHorizontalAlignment(TEXT_ALIGN_RIGHT)
    row.info:SetDrawLayer(DL_TEXT)
    local y = PAD + 22 + (index - 1) * ROW_H
    row.back:SetAnchor(TOPLEFT, box, TOPLEFT, PAD, y)
    row.fill:SetAnchor(TOPLEFT, row.back, TOPLEFT, 0, 0)
    row.name:SetAnchor(LEFT, row.back, LEFT, 6, 0)
    row.info:SetAnchor(RIGHT, row.back, RIGHT, -6, 0)
    rowControls[index] = row
    return row
end

local function HideRows(from)
    for index = from, #rowControls do
        local row = rowControls[index]
        row.back:SetHidden(true)
        row.fill:SetHidden(true)
        row.name:SetHidden(true)
        row.info:SetHidden(true)
    end
end

local function ShowRow(index, text, info, fraction, color, textColor)
    local T = TT.Theme
    local row = RowControls(index)
    row.back:SetHidden(false)
    row.name:SetHidden(false)
    row.info:SetHidden(false)
    row.name:SetText(text)
    row.info:SetText(info)
    T.Paint(row.name, textColor or T.TEXT)
    T.Paint(row.info, textColor or T.TEXT)
    local width = (WIDTH - 2 * PAD) * zo_clamp(fraction, 0, 1)
    row.fill:SetHidden(width < 1)
    row.fill:SetWidth(math.max(width, 1))
    T.Paint(row.fill, color)
end

-- The rows to show, most urgent first: dropped taunts, then least time left.
-- Last check before calling a taunt lost: if the mob is under the crosshair or in the boss
-- bar, ask the game whether it is dead.
local function MobLooksDead(mob)
    for index = 1, MAX_BOSSES do
        local tag = "boss" .. index
        if DoesUnitExist(tag) and CleanName(GetUnitName(tag)) == mob.name then
            return IsUnitDead(tag) or GetUnitPower(tag, POWERTYPE_HEALTH) <= 0
        end
    end
    if DoesUnitExist("reticleover") and CleanName(GetUnitName("reticleover")) == mob.name then
        return IsUnitDead("reticleover")
    end
    return false
end

local function Sorted(now)
    local sv = TT.SV()
    local list = {}
    for unitId, mob in pairs(mobs) do
        -- A taunt that ended counts as lost only when the mob did not die right after.
        if mob.fadedAt and now - mob.fadedAt > DEATH_WAIT then
            mob.fadedAt = nil
            if MobLooksDead(mob) then
                mobs[unitId] = nil
            else
                mob.lostAt = now
            end
        end
        if not mobs[unitId] then
            -- removed just above
        elseif mob.lostAt and now - mob.lostAt > LOST_SHOW then
            mobs[unitId] = nil
        elseif mob.mine then
            local big = mob.difficulty >= MONSTER_DIFFICULTY_HARD
            if not sv.listPriority or big then list[#list + 1] = mob end
        end
    end
    table.sort(list, function(a, b)
        if (a.lostAt ~= nil) ~= (b.lostAt ~= nil) then return a.lostAt ~= nil end
        return a.endMs < b.endMs
    end)
    return list
end

local function Update()
    local sv = TT.SV()
    local T = TT.Theme
    local now = Now()

    if sv.moving then
        title:SetHidden(false)
        ShowRow(1, "Example mob", "x3  9s", 0.6, T.SELECT)
        ShowRow(2, "Taunt dropped", "Lost", 1, T.BAD)
        HideRows(3)
        win:SetHeight(PAD * 2 + 22 + 2 * ROW_H)
        box:SetHidden(false)
        return
    end

    local list = Sorted(now)
    local count = math.min(#list, sv.listMax)
    for index = 1, count do
        local mob = list[index]
        local stacks = mob.stacks > 0 and string.format("x%d  ", mob.stacks) or ""
        if mob.immuneEnd > now then
            local left = (mob.immuneEnd - now) / 1000
            ShowRow(index, mob.name, string.format("Immune %ds", zo_ceil(left)), 1, T.EDGE, T.BLUE)
        elseif mob.lostAt then
            -- Flash: the red bar pulses on and off.
            local on = math.floor((now - mob.lostAt) / 250) % 2 == 0
            ShowRow(index, mob.name, stacks .. "Lost", 1, on and T.BAD or T.STRIPE, on and T.TEXT or T.BAD)
        else
            local left = math.max(mob.endMs - now, 0)
            local fraction = mob.lenMs > 0 and left / mob.lenMs or 0
            local color = left <= WARN_AT and T.ORANGE or T.SELECT
            ShowRow(index, mob.name, string.format("%s%ds", stacks, zo_ceil(left / 1000)), fraction, color)
        end
    end
    HideRows(count + 1)
    title:SetHidden(count == 0)
    win:SetHeight(PAD * 2 + 22 + math.max(count, 1) * ROW_H)
    box:SetHidden(count == 0)
end

local function StartLoop()
    if running then return end
    running = true
    EVENT_MANAGER:RegisterForUpdate(NAME, TICK, Update)
end

local function StopLoop()
    if not running then return end
    running = false
    EVENT_MANAGER:UnregisterForUpdate(NAME)
end

------------------------------------------------------------------------------
-- Switching on and off
------------------------------------------------------------------------------
local function Unregister()
    for _, id in ipairs(TAUNT_IDS) do
        EVENT_MANAGER:UnregisterForEvent(NAME .. "Taunt" .. id, EVENT_EFFECT_CHANGED)
    end
    EVENT_MANAGER:UnregisterForEvent(NAME .. "Counter", EVENT_EFFECT_CHANGED)
    EVENT_MANAGER:UnregisterForEvent(NAME .. "Immune", EVENT_EFFECT_CHANGED)
    EVENT_MANAGER:UnregisterForEvent(NAME .. "Died", EVENT_COMBAT_EVENT)
    EVENT_MANAGER:UnregisterForEvent(NAME .. "DiedXP", EVENT_COMBAT_EVENT)
    EVENT_MANAGER:UnregisterForEvent(NAME .. "Killed", EVENT_COMBAT_EVENT)
    EVENT_MANAGER:UnregisterForEvent(NAME .. "Combat", EVENT_PLAYER_COMBAT_STATE)
end

local function Register()
    for _, id in ipairs(TAUNT_IDS) do
        local name = NAME .. "Taunt" .. id
        EVENT_MANAGER:RegisterForEvent(name, EVENT_EFFECT_CHANGED, OnTaunt)
        EVENT_MANAGER:AddFilterForEvent(name, EVENT_EFFECT_CHANGED,
            REGISTER_FILTER_ABILITY_ID, id,
            REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
    end
    EVENT_MANAGER:RegisterForEvent(NAME .. "Counter", EVENT_EFFECT_CHANGED, OnCounter)
    EVENT_MANAGER:AddFilterForEvent(NAME .. "Counter", EVENT_EFFECT_CHANGED, REGISTER_FILTER_ABILITY_ID, COUNTER_ID)
    EVENT_MANAGER:RegisterForEvent(NAME .. "Immune", EVENT_EFFECT_CHANGED, OnImmune)
    EVENT_MANAGER:AddFilterForEvent(NAME .. "Immune", EVENT_EFFECT_CHANGED, REGISTER_FILTER_ABILITY_ID, IMMUNE_ID)
    EVENT_MANAGER:RegisterForEvent(NAME .. "Died", EVENT_COMBAT_EVENT, OnDied)
    EVENT_MANAGER:AddFilterForEvent(NAME .. "Died", EVENT_COMBAT_EVENT, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_DIED)
    EVENT_MANAGER:RegisterForEvent(NAME .. "DiedXP", EVENT_COMBAT_EVENT, OnDied)
    EVENT_MANAGER:AddFilterForEvent(NAME .. "DiedXP", EVENT_COMBAT_EVENT, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_DIED_XP)
    EVENT_MANAGER:RegisterForEvent(NAME .. "Killed", EVENT_COMBAT_EVENT, OnDied)
    EVENT_MANAGER:AddFilterForEvent(NAME .. "Killed", EVENT_COMBAT_EVENT, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_KILLING_BLOW)
    EVENT_MANAGER:RegisterForEvent(NAME .. "Combat", EVENT_PLAYER_COMBAT_STATE, OnCombat)
end

function TT.RefreshTaunts()
    local sv = TT.SV()
    win:ClearAnchors()
    win:SetAnchor(TOPLEFT, GuiRoot, CENTER, sv.listX, sv.listY)
    win:SetMouseEnabled(sv.moving)
    win:SetMovable(sv.moving)
    bg:SetHidden(not sv.meterBg and not sv.moving)
    edge:SetHidden(not sv.moving)

    Unregister()
    if sv.listOn then Register() else mobs = {} end
    if sv.listOn or sv.moving then StartLoop() else StopLoop() end
    if not sv.listOn and not sv.moving then box:SetHidden(true) end
    Update()
end

local function OnMoveStop()
    local sv = TT.SV()
    local cx, cy = GuiRoot:GetCenter()
    sv.listX, sv.listY = zo_round(win:GetLeft() - cx), zo_round(win:GetTop() - cy)
end

function TT.InitTaunts()
    local T = TT.Theme
    win = WINDOW_MANAGER:CreateTopLevelWindow(NAME)
    win:SetClampedToScreen(true)
    win:SetWidth(WIDTH)
    win:SetHandler("OnMoveStop", OnMoveStop)
    box = WINDOW_MANAGER:CreateControl(NAME .. "Box", win, CT_CONTROL)
    box:SetAnchorFill(win)
    edge = T.Rect(NAME .. "Edge", box, T.VIOLET, DL_BACKGROUND, 0)
    edge:SetAnchorFill(box)
    bg = T.Rect(NAME .. "Bg", box, T.PANEL, DL_BACKGROUND, 1)
    bg:SetAnchor(TOPLEFT, box, TOPLEFT, 1, 1)
    bg:SetAnchor(BOTTOMRIGHT, box, BOTTOMRIGHT, -1, -1)
    bg:SetAlpha(0.85)
    title = WINDOW_MANAGER:CreateControl(NAME .. "Title", box, CT_LABEL)
    title:SetFont(T.FONT_HEADER)
    T.Paint(title, T.VIOLET)
    title:SetText("Taunts")
    title:SetAnchor(TOPLEFT, box, TOPLEFT, PAD + 2, PAD)
    box:SetHidden(true)

    -- Only on the game screen (with or without the mouse cursor), never in menus.
    local fragment = ZO_HUDFadeSceneFragment:New(win)
    HUD_SCENE:AddFragment(fragment)
    HUD_UI_SCENE:AddFragment(fragment)

    TT.RefreshTaunts()
end
