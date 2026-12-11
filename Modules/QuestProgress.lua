local _, ns = ...
local P = {}
ns.Progress = P
local data = ns.ProgressData

local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok and not (issecretvalue and issecretvalue(value)) then return value end
    return nil
end

local function num(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return type(value) == "number" and value or nil
end

local function text(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return type(value) == "string" and value ~= "" and value or nil
end

local function L(key) return ns:L("PROGRESS_" .. key) end
local function format(key, ...) return string.format(L(key), ...) end
local function ko() return ns:L("PROGRESS_LANGUAGE") == "ko" end
local function localized(korean, english) return ko() and korean or english end

local function inLog(id)
    return call(C_QuestLog and C_QuestLog.IsOnQuest, id) == true
end

local function done(id)
    return call(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id) == true
end

local function questState(id)
    if inLog(id) then
        return call(C_QuestLog.IsComplete, id) == true and "TURN_IN" or "ACTIVE"
    end
    return done(id) and "DONE" or "ACCEPT"
end

local function mapName(kind, id)
    local translations = ns.MapTranslations()
    local names = translations and translations[ns:GetActiveLocaleCode()]
    local entries = names and names[kind]
    return entries and text(entries[id])
end

local requestedTitles = {}
local function questTitle(id)
    local name = mapName("quest", id) or text(call(C_QuestLog and C_QuestLog.GetTitleForQuestID, id))
    if name then return name end
    local weekly = data.weekly[id]
    if weekly then return localized(weekly[1], weekly[2]) end
    if not requestedTitles[id] and C_QuestLog and type(C_QuestLog.RequestLoadQuestByID) == "function" then
        requestedTitles[id] = true
        call(C_QuestLog.RequestLoadQuestByID, id)
    end
    return "#" .. tostring(id)
end

local requestedItems = {}
local function itemName(id)
    local name = mapName("item", id) or text(call(C_Item and C_Item.GetItemNameByID, id))
    if name then return name end
    if not requestedItems[id] then
        requestedItems[id] = true
        call(C_Item and C_Item.RequestLoadItemDataByID, id)
    end
    return "#" .. tostring(id)
end

local function itemCount(id, bank)
    return num(call(C_Item and C_Item.GetItemCount, id, bank == true)) or 0
end

local function level()
    return num(call(UnitLevel, "player")) or 0
end

local function faction()
    return text(call(UnitFactionGroup, "player"))
end

local function questData()
    return ns.QuestData() or {}
end

local function recordFor(id)
    local records = questData().quests
    return records and records[id]
end

local function objectives(id)
    local values = call(C_QuestLog and C_QuestLog.GetQuestObjectives, id)
    return type(values) == "table" and values or {}
end

local function objectiveText(objective)
    local label = text(objective.text)
    local current, total = num(objective.numFulfilled), num(objective.numRequired)
    if label and current and total and total > 1 and not label:find("%d+%s*/%s*%d+") then
        return label .. " · " .. current .. "/" .. total
    end
    return label
end

local function currency(id)
    local info = call(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, id)
    return type(info) == "table" and num(info.quantity) or nil
end

local function rep(id)
    local info = call(C_Reputation and C_Reputation.GetFactionDataByID, id)
    return type(info) == "table" and info or nil
end

local function repLabel(info)
    if not info then return L("UNKNOWN") end
    local standing = num(info.currentStanding)
    local floor = num(info.currentReactionThreshold)
    local cap = num(info.nextReactionThreshold)
    local reaction = num(info.reaction)
    local label = reaction and _G["FACTION_STANDING_LABEL" .. reaction] or text(info.name) or L("UNKNOWN")
    if standing and floor and cap and cap > floor then
        label = label .. " · " .. (standing - floor) .. "/" .. (cap - floor)
    end
    return label
end

local function add(lines, value)
    if value and value ~= "" then lines[#lines + 1] = value end
end

local function questLocation(lines, id, state)
    local q = questData()
    local rows = state == "TURN_IN" and q.turnIns or q.givers
    local row = rows and rows[id]
    if type(row) == "table" and row[1] == "npc" and type(row[2]) == "number" then
        local name = mapName("npc", row[2])
        if name then add(lines, format("NPC", name)) end
    end
end

local function showQuest(lines, id, state)
    local record = recordFor(id)
    add(lines, L(state) .. " · " .. questTitle(id))
    if state == "ACCEPT" and record and type(record.min) == "number" and level() < record.min then
        add(lines, format("LEVEL_NEEDED", record.min))
    end
    if state == "TURN_IN" or state == "ACCEPT" then questLocation(lines, id, state) end
    if state == "ACTIVE" then
        for _, objective in ipairs(objectives(id)) do
            if not objective.finished then add(lines, objectiveText(objective)) end
        end
    end
end

local weeklyOrder = { 96075, 96076, 96087, 96088 }

local function weeklyReset()
    local seconds = num(call(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset))
    local now = num(call(GetServerTime))
    if not seconds or seconds <= 0 or seconds > 8 * 86400 then return end
    return now and now + seconds, seconds
end

local resetWeekdays = {
    ko = {"일", "월", "화", "수", "목", "금", "토"},
    en = {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"},
}

local function weeklyResetDisplay()
    local reset, seconds = weeklyReset()
    local display = {}
    local deadline = reset and call(date, "*t", math.ceil(reset))
    if type(deadline) == "table" then
        local weekdays = resetWeekdays[ko() and "ko" or "en"]
        display.when = format("RESET_DATE", deadline.year, deadline.month, deadline.day,
            weekdays[deadline.wday], deadline.hour, deadline.min)
    end
    if seconds then
        local minutes = math.ceil(seconds / 60)
        local hours = math.floor(minutes / 60)
        if hours >= 24 then
            display.remaining = format("RESET_REMAINING_DAYS", math.floor(hours / 24), hours % 24, minutes % 60)
        else
            display.remaining = format("RESET_REMAINING", hours, minutes % 60)
        end
    end
    return display
end

local function characterWeek()
    local guid = text(call(UnitGUID, "player"))
    local reset = weeklyReset()
    if not guid or not reset then return nil end
    local db = ns:InitializeDatabase()
    db.progressWeeks = db.progressWeeks or {}
    local week = db.progressWeeks[guid]
    if type(week) ~= "table" or type(week.reset) ~= "number" or math.abs(week.reset - reset) > 120 then
        week = { reset = reset }
        db.progressWeeks[guid] = week
    end
    return week
end

local function isWeeklyNPC()
    local guid = text(call(UnitGUID, "npc"))
    if not guid then return false end
    local kind, npcID = guid:match("^([^-]+)%-[^%-]+%-[^%-]+%-[^%-]+%-[^%-]+%-(%d+)%-")
    return kind == "Creature" and tonumber(npcID) == data.weeklyNPC
end

function P.ObserveWeekly()
    if not isWeeklyNPC() then return end
    local offers = call(C_GossipInfo and C_GossipInfo.GetAvailableQuests)
    if type(offers) ~= "table" then return end
    local week = characterWeek()
    if not week then return end
    week.offer = nil
    for _, offer in ipairs(offers) do
        local id = num(offer.questID)
        if id and data.weekly[id] then week.offer = id; return end
    end
end

function P.MarkWeeklyTurnIn(id)
    if not id or not data.weekly[id] then return end
    local week = characterWeek()
    if week then week.done = id; week.offer = nil end
end

function P.Weekly()
    local lines = {}
    local where = L("WEEKLY_LOCATION")
    if level() > 0 and level() < 60 then return { format("LEVEL_NEEDED", 60), where }, nil, "PREPARE" end
    for _, id in ipairs(weeklyOrder) do
        if inLog(id) then
            local state = questState(id)
            add(lines, L(state) .. " · " .. questTitle(id))
            local rows = data.weekly[id][3]
            if state == "TURN_IN" then
                return { lines[1], where, L("WEEKLY_REWARD") }, id, state, {count = #rows, total = #rows}
            end
            local live, completed = objectives(id), 0
            for index, row in ipairs(rows) do
                local entry = live[index]
                local count = entry and num(entry.numFulfilled) or itemCount(row[1])
                local total = entry and num(entry.numRequired) or 1
                local label = localized(row[2], row[3])
                if count >= total then completed = completed + 1 end
                add(lines, label .. " · " .. math.min(count, total) .. "/" .. total)
            end
            add(lines, L("WEEKLY_REWARD"))
            return lines, id, state, {count = completed, total = #rows}
        end
    end
    local week = characterWeek()
    if week and week.done and data.weekly[week.done] then
        return { L("WEEK_DONE"), questTitle(week.done) }, week.done, "DONE"
    end
    if week and week.offer and data.weekly[week.offer] then
        return { L("ACCEPT") .. " · " .. questTitle(week.offer), where, L("WEEKLY_REWARD") }, week.offer, "ACCEPT"
    end
    return { L("WEEKLY_CHECK"), where, L("WEEKLY_REWARD") }, nil, "CHECK"
end

local function calendarDate(value)
    if type(value) ~= "table" then return nil end
    local year, month, day = num(value.year), num(value.month), num(value.monthDay)
    if not (year and month and day) then return nil end
    return year * 100000000 + month * 1000000 + day * 10000 + (num(value.hour) or 0) * 100 + (num(value.minute) or 0)
end

local holidayNames = { "darkmoon faire", "다크문 축제", "dunkelmond", "foire de sombrelune",
    "feria de la luna negra", "ярмарка новолуния", "暗月马戏团", "暗月馬戲團" }

local function darkmoonTitle(event)
    if event.calendarType ~= "HOLIDAY" then return false end
    local title = text(event.title)
    if not title then return false end
    title = string.lower(title)
    for _, name in ipairs(holidayNames) do
        if string.find(title, name, 1, true) then return true end
    end
    return false
end

local calendarCache
local function darkmoonEvent()
    local calendar, clock = C_Calendar, C_DateAndTime
    if not (calendar and clock) then return nil end
    local today = call(clock.GetCurrentCalendarTime)
    local month = call(calendar.GetMonthInfo, 0)
    local now = calendarDate(today)
    if not (now and type(month) == "table" and num(month.month) and num(month.year)) then return nil end
    if calendarCache and calendarCache.now == now then return calendarCache.event end
    for delta = 0, 14 do
        local day = delta == 0 and today or call(clock.AdjustTimeByDays, today, delta)
        if calendarDate(day) then
            local offset = (day.year - month.year) * 12 + day.month - month.month
            local count = num(call(calendar.GetNumDayEvents, offset, day.monthDay)) or 0
            for index = 1, count do
                local event = call(calendar.GetDayEvent, offset, day.monthDay, index)
                if type(event) == "table" and darkmoonTitle(event) then
                    local startAt, endAt = calendarDate(event.startTime), calendarDate(event.endTime)
                    if startAt and endAt and now <= endAt then
                        local view = { active = startAt <= now, date = event.startTime, title = event.title }
                        local holiday = call(calendar.GetHolidayInfo, offset, day.monthDay, index)
                        if type(holiday) == "table" then view.description = text(holiday.description) end
                        calendarCache = { now = now, event = view }
                        return view
                    end
                end
            end
        end
    end
    calendarCache = { now = now }
    return nil
end

local function darkmoonVenue(event)
    local description = string.lower((text(event.title) or "") .. " " .. (event.description or ""))
    if description:find("mulgore", 1, true) or description:find("멀고어", 1, true) then return L("MULGORE") end
    if description:find("elwynn", 1, true) or description:find("엘윈", 1, true) then return L("ELWYNN") end
    return nil
end

local function eligibleDarkmoonTurnIns()
    local info = rep(909)
    local reaction = info and num(info.reaction)
    local standing = info and num(info.currentStanding)
    local rows = {}
    if not standing or (reaction ~= 4 and reaction ~= 5) then return rows end
    local neutralBase = (num(info.currentReactionThreshold) or (reaction == 5 and 3000 or 0))
        - (reaction == 5 and 3000 or 0)
    local progress = standing - neutralBase
    local playerLevel, vendor = level(), 1
    for index, row in ipairs(data.darkmoonItems) do
        local tier = data.darkmoonTiers[row[3]]
        local supplier = data.darkmoonVendors[vendor]
        if playerLevel >= tier[1] and progress < tier[2] then
            rows[#rows + 1] = {item=row[1], needed=row[2], count=itemCount(row[1]),
                vendor=localized(supplier[2], supplier[3]), tickets=tier[3]}
        end
        if index == supplier[1] then vendor = vendor + 1 end
    end
    return rows
end

local function bestDarkmoonTurnIn(options)
    local best, deficiency
    for _, option in ipairs(options) do
        local missing = math.max(0, option.needed - option.count)
        if option.count > 0 and (not deficiency or missing < deficiency) then
            best, deficiency = option, missing
        end
    end
    return best, deficiency
end

function P.Darkmoon()
    local lines = {}
    local event = darkmoonEvent()
    if event then
        add(lines, event.active and L("FAIRE_OPEN") or format("FAIRE_NEXT", event.date.month, event.date.monthDay))
        add(lines, darkmoonVenue(event) or L("FAIRE_LOCATION"))
    else
        add(lines, L("FAIRE_CALENDAR"))
    end
    local info = rep(909)
    add(lines, format("TICKETS", currency(515) or L("UNKNOWN"), repLabel(info)))
    local state = event and (event.active and "ACTIVE" or "PREPARE") or "CHECK"
    local best, deficiency = bestDarkmoonTurnIn(eligibleDarkmoonTurnIns())
    if best then
        add(lines, format(deficiency == 0 and "MATERIALS_READY" or "MATERIALS_NEEDED",
            itemName(best.item), best.count, best.needed))
        if event and event.active and deficiency == 0 then state = "TURN_IN" end
    else
        add(lines, L("FAIRE_TURN_INS"))
    end
    return lines, nil, state
end

function P.Favor()
    local goals = data.favorFactions[faction()]
    if not goals then return { L("UNKNOWN") } end
    local lines = {
        format("FAVOR_AMOUNT", currency(3402) or L("UNKNOWN"), repLabel(rep(goals[1]))),
        localized(goals[2], goals[3]),
    }
    local provider = _G.EzWoW_ProfessionRecipes
    local crates = provider and provider.FavorCrates and provider.FavorCrates.crates
    local filled, checked, pending = {}, {}, nil
    for _, crate in ipairs(crates or {}) do
        local sealed = crate[3]
        if not checked[sealed] then
            checked[sealed] = true
            local count = itemCount(sealed)
            if count > 0 then
                add(lines, format("FAVOR_RETURN", itemName(sealed), count))
                filled[#filled + 1] = {id = sealed, count = count}
            end
        end
        if not pending and itemCount(crate[1]) > 0 then pending = crate end
    end
    local found = #filled > 0
    if not found and pending then
        add(lines, format("FAVOR_FILL", itemName(pending[1])))
        local bundle, held, missing
        for _, group in ipairs(pending[7]) do
            local count = itemCount(group[1])
            local deficit = math.max(0, group[2] - count)
            if not missing or deficit < missing then
                bundle, held, missing = group, count, deficit
            end
        end
        if bundle then
            add(lines, format(missing == 0 and "MATERIALS_READY" or "MATERIALS_NEEDED",
                localized(bundle[3], bundle[4]), held, bundle[2]))
        end
    elseif not found then
        add(lines, L("FAVOR_CRATES"))
    end
    local id = inLog(goals[4]) and goals[4] or nil
    local state = id and questState(id) or (found and "TURN_IN" or "PREPARE")
    if id then showQuest(lines, id, state) end
    add(lines, L("FAVOR_WRITS"))
    return lines, id, state, nil, {filled = filled, pending = pending}
end

-- Resolve backward through the known requirements. When there are multiple valid
-- branches, show the choice unless game progress identifies the one being pursued.
function P.ResolvePrerequisite(id, requirements)
    local visiting = {}
    local function find(target)
        if visiting[target] then return target, nil, true end
        if inLog(target) or done(target) then return target end
        visiting[target] = true
        local row = requirements and requirements[target] or {}
        for _, previous in ipairs(row[8] or {}) do
            if done(previous) or inLog(previous) then return target, nil, true end
        end
        for _, previous in ipairs(row[5] or {}) do
            if not done(previous) then return find(previous) end
        end
        for slot = 6, 7 do
            local choices, satisfied, active = {}, false, nil
            for _, previous in ipairs(row[slot] or {}) do
                if (slot == 6 and done(previous)) or (slot == 7 and inLog(previous)) then
                    satisfied = true
                    break
                end
                if slot == 6 and inLog(previous) then active = previous end
                choices[#choices + 1] = previous
            end
            if not satisfied and active then return active end
            if not satisfied and #choices == 1 then return find(choices[1]) end
            if not satisfied and #choices > 1 then return target, choices end
        end
        return target
    end
    return find(id)
end

function P.SelectedQuest()
    local selected = num(call(C_QuestLog and C_QuestLog.GetSelectedQuest))
    if selected and selected > 0 then return selected end
    local tracked = num(call(C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID))
    if tracked and tracked > 0 then return tracked end
end

local linkedQuests

local function nextQuest(id)
    local row = recordFor(id)
    if row and type(row.next) == "number" and row.next > 0 and row.next ~= id then return row.next end
    local _, successors = linkedQuests()
    local found, count, active
    for candidate, relation in pairs(successors[id] or {}) do
        if inLog(candidate) then
            if active then return nil end
            active = candidate
        end
        found, count = candidate, (count or 0) + 1
        if relation ~= 5 then found = nil end
    end
    return active or (count == 1 and found or nil)
end

function P.Chain(target)
    if not target then return { L("CHAIN_PICK") }, nil, "CHECK" end
    if not inLog(target) and not done(target) and not recordFor(target)
        and not (ns.QuestRequirements() or {})[target]
        and not text(call(C_QuestLog and C_QuestLog.GetTitleForQuestID, target)) then
        return { L("CHAIN_DATA_UNKNOWN") }, nil, "CHECK"
    end
    local visited = {}
    local steps = 0
    while done(target) and not inLog(target) and not visited[target] do
        visited[target] = true
        local following = nextQuest(target)
        if not following or visited[following] then break end
        target = following
        steps = steps + 1
    end
    local lines = { format("CHAIN_TARGET", questTitle(target)) }
    local id, choices, blocked = P.ResolvePrerequisite(target, ns.QuestRequirements())
    if blocked then
        add(lines, L("CHAIN_BLOCKED"))
        return lines, nil, "PREPARE"
    end
    if choices then
        add(lines, L("CHAIN_ALTERNATIVES"))
        for _, choice in ipairs(choices) do add(lines, questTitle(choice)) end
        return lines, nil, "PREPARE"
    end
    local state = questState(id)
    showQuest(lines, id, state)
    if steps > 0 then add(lines, format("CHAIN_STEPS_DONE", steps)) end
    return lines, id, state
end

local function onyxiaStep(step)
    if type(step) == "number" then return step, questState(step) end
    local pending, active, turnIn, completed
    for _, id in ipairs(step.any or step.all) do
        local state = questState(id)
        if state == "DONE" then completed = id
        elseif state == "TURN_IN" then turnIn = turnIn or id
        elseif state == "ACTIVE" then active = active or id
        else pending = pending or id end
    end
    if step.any and completed then return completed, "DONE" end
    if turnIn then return turnIn, "TURN_IN" end
    if active then return active, "ACTIVE" end
    if pending then return pending, "ACCEPT" end
    return completed, "DONE"
end

function P.Onyxia()
    local chain = data.onyxia[faction()]
    local inBag, includingBank = itemCount(16309), itemCount(16309, true)
    local lines = { L("ONYXIA_AMULET") .. " · " .. (inBag > 0 and L("IN_BAG")
        or (includingBank > 0 and L("IN_BANK") or L("MISSING"))) }
    if level() > 0 and level() < 60 then add(lines, format("LEVEL_NEEDED", 60)) end
    local progress = chain and {count=0, total=#chain}
    if inBag > 0 or includingBank > 0 then
        if progress then progress.count = progress.total end
        if inBag > 0 then return lines, nil, level() >= 60 and "DONE" or "PREPARE", progress end
        add(lines, L("ONYXIA_BANK"))
        return lines, nil, "PREPARE", progress
    end
    if not chain then return lines, nil, "CHECK" end

    local latestDone, active, activeIndex, activeState = 0
    for index, step in ipairs(chain) do
        local id, state = onyxiaStep(step)
        if state == "DONE" then
            latestDone = index
        elseif state == "ACTIVE" or state == "TURN_IN" then
            active, activeIndex, activeState = id, index, state
        end
    end
    -- A later step proves the earlier stages of this chain were passed, including old IDs.
    if latestDone == #chain then
        progress.count = progress.total
        add(lines, L("ONYXIA_RESTORE"))
        return lines, nil, "PREPARE", progress
    end
    if not activeIndex or activeIndex <= latestDone then
        activeIndex = latestDone + 1
        active, activeState = onyxiaStep(chain[activeIndex])
    end
    progress.count, progress.stage = activeIndex - 1, activeIndex
    showQuest(lines, active, activeState)
    return lines, active, activeState, progress
end

function P.Blackmaw()
    local active, pending, completed = nil, nil, 0
    for _, row in ipairs(data.blackmaw) do
        local state = questState(row[1])
        if state == "DONE" then completed = completed + 1
        elseif state == "ACTIVE" or state == "TURN_IN" then active = row
        elseif not pending then pending = row end
    end
    local total = #data.blackmaw
    local progress = {count = completed, total = total}
    local final = data.blackmaw[total]
    if done(final[1]) and not inLog(final[1]) then
        return { L("BLACKMAW_DONE") }, final[1], "DONE", {count = total, total = total}
    end
    local row = active or pending
    if not active and completed == 0 then
        for _, intro in ipairs(data.blackmawIntro) do
            if questState(intro[1]) ~= "DONE" then
                row = intro
                break
            end
        end
    end
    if not row then return { L("BLACKMAW_DONE") }, final[1], "DONE", progress end
    local id, state = row[1], questState(row[1])
    local lines = {localized(row[2], row[3])}
    if state == "ACCEPT" and level() < 47 then
        add(lines, format("LEVEL_NEEDED", 47))
        return lines, id, "PREPARE", progress
    end
    if state == "ACCEPT" then
        add(lines, localized(row[4], row[5]))
    else
        showQuest(lines, id, state)
    end
    if id == final[1] then add(lines, L("BLACKMAW_OBJECTIVE")) end
    return lines, id, state, progress
end

function P.Undermine()
    local info = call(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, data.undermine.currencyID)
    local count = type(info) == "table" and num(info.quantity) or nil
    local cap = type(info) == "table" and num(info.maxQuantity) or nil
    if not cap or cap <= 0 then cap = data.undermine.cap end
    local summary = count and format("REAL_WALLET", count, cap) or L("REAL_UNKNOWN")
    local lines = {summary, L("WEEKLY_LOCATION")}
    if count and count >= cap then add(lines, L("REAL_AT_CAP")) end
    local canSpend = count and (count >= cap or (level() >= 60 and count >= 75))
    local state = count and (canSpend and "READY" or "PREPARE") or "CHECK"
    return lines, nil, state, count and {count = count, total = cap}
end

local raidInfoLoaded
local function savedRaid(index)
    if type(GetSavedInstanceInfo) ~= "function" then return end
    local ok, name, _, reset, _, locked, _, _, isRaid, _, _, total, killed = pcall(GetSavedInstanceInfo, index)
    if ok and text(name) and not (issecretvalue and (issecretvalue(locked) or issecretvalue(isRaid)))
        and locked and isRaid then
        return name, num(reset), num(total), num(killed)
    end
end

function P.RequestRaidInfo()
    call(RequestRaidInfo)
end

function P.Raids()
    local now = num(call(GetServerTime))
    local state = "CHECK"
    local lines = {}
    if now and now < data.raidOpening then
        local left = math.max(1, math.ceil((data.raidOpening - now) / 60))
        add(lines, format("RAID_OPENS_IN", math.floor(left / 60), left % 60))
        state = "UPCOMING"
    elseif now then
        add(lines, L("RAID_OPEN"))
        state = level() >= 60 and "READY" or "PREPARE"
    else
        add(lines, L("RAID_OPEN_DATE"))
    end
    add(lines, format("LEVEL_NEEDED", 60))
    add(lines, L("RAID_LOCKOUTS"))
    local hasSavedRaid
    local instances = num(call(GetNumSavedInstances)) or 0
    for index = 1, instances do
        local name, reset, total, killed = savedRaid(index)
        if name then
            hasSavedRaid = true
            local progress = total and killed and (" · " .. killed .. "/" .. total) or ""
            local time = reset and reset > 0 and (" · " .. format("RAID_RESET_IN",
                math.floor(reset / 3600), math.floor(reset / 60) % 60)) or ""
            add(lines, name .. progress .. time)
        end
    end
    if not hasSavedRaid then add(lines, L(raidInfoLoaded and "RAID_NO_LOCKOUT" or "RAID_CHECKING")) end
    return lines, nil, state
end

local function supplyRows(lines, items)
    for _, row in ipairs(items or {}) do
        local count = itemCount(row[1])
        local line = format("SUPPLY_COUNT", itemName(row[1]), count, row[2])
        add(lines, row[3] and (line .. " · " .. L(row[3])) or line)
    end
end

local function dungeonKey(key)
    local info = data.dungeonKeys[key]
    local item = itemName(info.reward)
    local carried = itemCount(info.reward) > 0 or call(IsEquippedItem, info.reward) == true
    if carried then
        return { format("KEY_CARRIED", item), L(info.usage) }, nil, "DONE"
    end
    if itemCount(info.reward, true) > 0 then
        return { format("KEY_BANK", item), L(info.usage) }, nil, "PREPARE"
    end
    local steps = info.steps
    local last = steps[#steps]
    if done(last.id) and not inLog(last.id) then
        return { format("KEY_CHECK_BAGS", item), L(info.usage) }, nil, "CHECK"
    end
    local firstPending, current, completed = nil, nil, 0
    for _, step in ipairs(steps) do
        if inLog(step.id) then current = step
        elseif done(step.id) then completed = completed + 1
        elseif not firstPending then firstPending = step end
    end
    current = current or firstPending or steps[1]
    local progress = { count = completed, total = #steps }
    local id, state = current.id, questState(current.id)
    if state == "ACCEPT" and level() < info.minimum then
        return { format("LEVEL_NEEDED", info.minimum), L(info.place) }, id, "PREPARE", progress
    end
    if key == "seal" and id == steps[1].id and state == "ACCEPT" and itemCount(12219) == 0 then
        return { L("SEAL_GET_BASE"), L(info.place) }, id, "PREPARE", progress
    end
    local lines = {}
    showQuest(lines, id, state)
    add(lines, L(info.place))
    add(lines, L(current.note))
    if state ~= "TURN_IN" then supplyRows(lines, current.items) end
    return lines, id, state, progress
end

local function argentCamp()
    return data.argent.camps[faction()] or data.argent.camps.neutral
end

local function argentDawn()
    local info, camp = data.argent, argentCamp()
    local lines = {format("ARGENT_STANDING", repLabel(rep(info.faction))), L(camp[5])}
    if level() < 50 then
        return {format("LEVEL_NEEDED", 50), L(camp[5])}, nil, "PREPARE"
    end
    local equipped, owned, introduction, introComplete
    for _, id in ipairs(info.trinkets) do
        equipped = equipped or call(IsEquippedItem, id) == true
        owned = owned or itemCount(id) > 0
    end
    for _, site in pairs(info.camps) do
        if inLog(site[1]) then introduction = site[1] end
        if done(site[1]) then introComplete = true end
    end
    local state = "PREPARE"
    if introduction then
        showQuest(lines, introduction, questState(introduction))
        state = questState(introduction)
    elseif not (owned or equipped or introComplete) then
        add(lines, L("ARGENT_ASK"))
        introduction, state = camp[1], "ACCEPT"
    else
        add(lines, L(equipped and "ARGENT_EQUIPPED" or (owned and "ARGENT_EQUIP" or "ARGENT_REPLACE")))
        for _, stone in ipairs(info.stones) do
            if itemCount(stone[1]) >= stone[2] then state = "TURN_IN"; break end
        end
    end
    supplyRows(lines, info.stones)
    return lines, introduction, state
end

local function gearProvider()
    local provider = _G.EzWoW_BestGearFinder
    if type(provider) == "table" and type(provider.GetSpecList) == "function"
        and type(provider.EvaluateAllSlotCandidates) == "function" then return provider end
end

function P.GearRoles()
    local provider = gearProvider()
    return provider and not provider.viewClass and call(provider.GetSpecList, provider) or {}
end

function P.ScanGear()
    local provider = gearProvider()
    if not provider then return "GEAR_ADDON_MISSING" end
    if provider.viewClass then return "GEAR_OWN_CLASS" end
    if call(InCombatLockdown) then return "GEAR_COMBAT" end
    if provider.indexState == "empty" then return "GEAR_NO_DATA" end
    if provider.indexState ~= "done" then
        call(provider.EnsureIndex, provider)
        return "GEAR_LOADING"
    end
    local ok, pending = pcall(provider.EvaluateAllSlotCandidates, provider)
    if not ok or type(provider.views) ~= "table" then return "GEAR_NO_DATA" end
    return "GEAR_SORTED", num(pending)
end

local function gearSource(provider, record)
    local function eligible(source)
        if source.kind == "unknown" or not call(provider.IsDropSourceCategoryAllowed, source) then return false end
        if source.contentGate == "firstRaid" and (num(call(GetServerTime)) or 0) < data.raidOpening then return false end
        return source.kind ~= "quest" or (source.qid and not done(source.qid) and level() >= (num(source.ml) or 0))
    end
    local preferred = call(provider.PrimarySource, provider, record)
    if preferred and eligible(preferred) then return preferred end
    for _, source in ipairs(record.src or {}) do
        if eligible(source) then return source end
    end
end

function P.GearUpgrades(role)
    local provider = gearProvider()
    if not provider or provider.viewClass then return {} end
    local comparison = provider.views and provider.views[role]
    local ranked = provider.rankedLists and provider.rankedLists[role]
    if not comparison and not ranked then return {} end
    local rows, seen = {}, {}
    local playerLevel = level()
    for _, group in ipairs(provider.GROUPS or {}) do
        local candidates = comparison and comparison[group.key] or {}
        local base = candidates[1]
        local owned, toAcquire
        local function consider(candidate)
            if not candidate.upgrade or candidate.worn or seen[candidate.id]
                or (num(candidate.req) or 0) > playerLevel then return end
            local record = candidate.rec
            if type(record) ~= "table" or not call(provider.IsItemUsableByActiveClass, provider, record, candidate.id) then return end
            local source = gearSource(provider, record)
            local inBag = itemCount(candidate.id) > 0
            if not source and not inBag then return end
            local current = candidate.baseLink or (base and base.baseLink)
            local baseScore = num(candidate.baseScore) or (base and num(base.baseScore))
            local score = num(candidate.score)
            local delta = score and baseScore and score - baseScore
            local best = inBag and owned or (not inBag and toAcquire)
            if best and (score or 0) <= best.score then return end
            local entry = {
                id = candidate.id, link = text(candidate.link), current = text(current),
                slot = group.label, source = source, inBag = inBag, score = score or 0,
                compareNote = candidate.compareNote or (base and base.compareNote),
                delta = delta, relic = candidate.relic, weights = candidate.weights or (base and base.weights),
            }
            if inBag then owned = entry else toAcquire = entry end
        end
        for _, candidate in ipairs(candidates) do consider(candidate) end
        for _, candidate in ipairs(ranked and ranked[group.key] or {}) do consider(candidate) end
        for _, entry in ipairs({owned or false, toAcquire or false}) do
            if entry then
                if entry.weights and entry.link then
                    entry.stats = call(provider.FormatStatComparisonDelta, entry.link, entry.current, entry.weights, 3)
                end
                if entry.source then entry.acquisition = text(call(provider.FormatDetailedDropSource, provider, entry.source)) end
                rows[#rows + 1] = entry
                seen[entry.id] = true
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.inBag ~= b.inBag then return a.inBag end
        if (a.delta or 0) ~= (b.delta or 0) then return (a.delta or 0) > (b.delta or 0) end
        return a.id < b.id
    end)
    return rows
end

function P.OpenGearSource(row)
    local provider = gearProvider()
    if provider and row.source and not row.inBag then
        return call(provider.OpenInMapFinder, provider, row.id, {src = {row.source}}, row.link)
    end
end

function P.OpenGearAdvisor()
    local provider = gearProvider()
    if not provider then return false end
    if not provider.frame or not provider.frame:IsShown() then call(provider.ToggleMainGearWindow, provider) end
    return provider.frame and provider.frame:IsShown() or false
end

local function gearGoal()
    return {L("GEAR_HOME"), L("GEAR_PICK_ROLE")}, nil, "CHECK"
end


local sections = {
    { key = "weekly", label = "WEEKLY", read = P.Weekly, icon = "INV_Misc_ScrollUnrolled01", category = "dungeons" },
    { key = "darkmoon", label = "DARKMOON", read = P.Darkmoon, icon = "INV_Misc_Ticket_Tarot_Maelstrom_01", category = "events" },
    { key = "favor", label = "FAVOR", read = P.Favor, icon = "INV_Crate_01", category = "events" },
    { key = "onyxia", label = "ONYXIA", read = P.Onyxia, icon = "INV_Jewelry_Talisman_08", category = "dungeons" },
    { key = "blackmaw", label = "BLACKMAW", read = P.Blackmaw, icon = "Ability_Druid_Maul", category = "dungeons" },
    { key = "undermine", label = "UNDERMINE", read = P.Undermine, icon = "INV_Misc_Coin_02", category = "dungeons" },
    { key = "raids", label = "RAIDS", read = P.Raids, icon = "INV_Sword_27", category = "dungeons" },
    { key = "seal", label = "SEAL", read = function() return dungeonKey("seal") end, icon = "INV_Jewelry_Ring_27", category = "dungeons" },
    { key = "shadowforge", label = "SHADOWFORGE", read = function() return dungeonKey("shadowforge") end, icon = "INV_Misc_Key_08", category = "dungeons" },
    { key = "argent", label = "ARGENT", read = argentDawn, icon = "INV_Jewelry_Talisman_07", category = "events" },
    { key = "gear", label = "GEAR", read = gearGoal, icon = "INV_Chest_Plate01" },
    { key = "chain", label = "CHAIN", read = P.Chain, icon = "INV_Misc_Map_01" },
}
P.Sections = sections

local function characterPreferences()
    local guid = text(call(UnitGUID, "player"))
    if not guid then return nil end
    local db = ns:InitializeDatabase()
    db.today = db.today or {}
    db.today[guid] = db.today[guid] or {}
    return db.today[guid]
end

function P.FollowedChain()
    local preferences = characterPreferences()
    return preferences and preferences.chain or nil
end

function P.StopFollowing()
    local preferences = characterPreferences()
    if preferences then preferences.chain = nil end
end

function P.IsFavorite(key)
    local preferences = characterPreferences()
    return preferences and preferences.favorites and preferences.favorites[key] == true or false
end

function P.ToggleFavorite(key)
    local preferences = characterPreferences()
    if not preferences then return end
    preferences.favorites = preferences.favorites or {}
    preferences.favorites[key] = not preferences.favorites[key] or nil
end

function P.IsPlanned(key, target)
    local preferences = characterPreferences()
    local plan = preferences and preferences.plan
    if not plan then return false end
    if key == "chain" then return target ~= nil and plan.chains and plan.chains[target] == true or false end
    return plan[key] == true
end

function P.TogglePlan(key, target)
    for _, section in ipairs(sections) do
        if section.key == key then
            local preferences = characterPreferences()
            if not preferences or (key == "chain" and not (num(target) and target > 0 and target % 1 == 0)) then return end
            preferences.plan = preferences.plan or {}
            local plan = preferences.plan
            if key == "chain" then
                plan.chains = plan.chains or {}
                plan.chains[target] = not plan.chains[target] or nil
            else
                plan[key] = not plan[key] or nil
            end
            return
        end
    end
end

local function questLogCapacity()
    local log = C_QuestLog
    if not (log and type(log.GetNumQuestLogEntries) == "function") then return end
    local limit = num(call(log.GetMaxNumQuestsCanAccept)) or num(_G.MAX_QUESTS)
    if not limit or limit <= 0 then return end
    local ok, _, quantity = pcall(log.GetNumQuestLogEntries)
    quantity = ok and num(quantity)
    if quantity then return quantity, limit end
end

function P.Goal(key, target)
    for index, section in ipairs(sections) do
        if section.key == key then
            local lines, id, state, progress, supplies = section.read(target)
            local record = id and recordFor(id)
            if state == "ACCEPT" then
                if record and type(record.min) == "number" and level() < record.min then
                    state = "PREPARE"
                else
                    local count, limit = questLogCapacity()
                    if count and count >= limit then
                        state = "LOG_FULL"
                        add(lines, format("ACTION_LOG_COUNT", count, limit))
                    end
                end
            end
            return { key = key, label = section.label, lines = lines, quest = id,
                state = state or "CHECK", target = target, order = index, icon = section.icon,
                progress = progress, supplies = supplies, favorite = P.IsFavorite(key), category = section.category,
                planned = P.IsPlanned(key, target),
                title = key == "chain" and target and questTitle(target) or nil,
                reset = key == "weekly" and weeklyResetDisplay() or nil }
        end
    end
end

local priority = { TURN_IN = 1, ACTIVE = 2, READY = 3, ACCEPT = 4, LOG_FULL = 5, PREPARE = 6,
    UPCOMING = 7, CHECK = 8, DONE = 9 }

function P.IsActionable(goal)
    return priority[goal.state] <= priority.ACCEPT
end

function P.InActivityFilter(goal, filter)
    return not filter or filter == "all" or filter == goal.category
        or (filter == "action" and P.IsActionable(goal)) or (filter == "favorites" and goal.favorite)
        or (filter == "plan" and goal.planned)
end

function P.MatchesActivity(goal, query)
    if not query or query == "" then return true end
    local function contains(value)
        return value and string.find(string.lower(value), query, 1, true) ~= nil
    end
    if contains(L(goal.label)) or contains(goal.title) then return true end
    for _, line in ipairs(goal.lines) do
        if contains(line) then return true end
    end
    local action, where = P.NextAction(goal)
    return contains(action) or contains(where)
end

function P.Today(target, filter)
    local goals = {}
    local planned = filter == "plan"
    local preferences = planned and characterPreferences()
    local plan = preferences and preferences.plan
    if planned and not plan then return goals end
    for _, section in ipairs(sections) do
        if planned and section.key == "chain" then
            for id, saved in pairs(plan.chains or {}) do
                if saved and num(id) and id > 0 then goals[#goals + 1] = P.Goal("chain", id) end
            end
        elseif not planned or plan[section.key] then
            local goal = P.Goal(section.key, target)
            if P.InActivityFilter(goal, filter) then goals[#goals + 1] = goal end
        end
    end
    table.sort(goals, function(a, b)
        local left, right = priority[a.state], priority[b.state]
        if left ~= right then return left < right end
        if a.order ~= b.order then return a.order < b.order end
        return (a.target or 0) < (b.target or 0)
    end)
    return goals
end

local emptyLinks = {}
local linkRules, linkRecords, predecessors, successors

linkedQuests = function()
    local requirements = ns.QuestRequirements() or emptyLinks
    local records = questData().quests or emptyLinks
    if requirements == linkRules and records == linkRecords then return predecessors, successors end
    linkRules, linkRecords = requirements, records
    predecessors, successors = {}, {}
    local function edge(previous, id, relation)
        if type(previous) ~= "number" or previous <= 0 or type(id) ~= "number" or id <= 0 or previous == id then return end
        predecessors[id] = predecessors[id] or {}
        successors[previous] = successors[previous] or {}
        if not predecessors[id][previous] or relation < predecessors[id][previous] then
            predecessors[id][previous] = relation
            successors[previous][id] = relation
        end
    end
    for id, row in pairs(requirements) do
        if type(row) == "table" then
            for slot = 5, 7 do
                for _, previous in ipairs(row[slot] or emptyLinks) do edge(previous, id, slot) end
            end
        end
    end
    for id, row in pairs(records) do
        if type(row) == "table" then edge(id, row.next, 8) end
    end
    return predecessors, successors
end

local function orderedLinks(links)
    local ids = {}
    for id in pairs(links or emptyLinks) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function questChain(target)
    local backward, forward = linkedQuests()
    local order, visited, relations = {}, {}, {}
    local upcoming, reached = {target}, {[target] = true}
    local index = 1
    while index <= #upcoming do
        for _, id in ipairs(orderedLinks(forward[upcoming[index]])) do
            if not reached[id] then
                reached[id] = true
                upcoming[#upcoming + 1] = id
            end
        end
        index = index + 1
    end
    for _, id in ipairs(upcoming) do
        local stack = {{id=id}}
        while #stack > 0 do
            local entry = table.remove(stack)
            local quest = entry.id
            if entry.exiting then
                order[#order + 1] = quest
            elseif not visited[quest] then
                visited[quest] = true
                stack[#stack + 1] = {id=quest, exiting=true}
                local incoming = backward[quest]
                local before = orderedLinks(incoming)
                for pos = #before, 1, -1 do
                    local previous = before[pos]
                    local relation = incoming[previous]
                    if relation == 6 or relation == 7 then relations[previous] = relations[previous] or relation end
                    stack[#stack + 1] = {id=previous}
                end
            end
        end
    end
    return order, relations
end

local function stepState(id, goal)
    local state = questState(id)
    if id == goal.quest then return goal.state end
    return state == "ACCEPT" and "PENDING" or state
end

function P.HasSteps(key)
    return key == "chain" or key == "blackmaw" or key == "onyxia" or data.dungeonKeys[key] ~= nil
end

function P.Steps(goal)
    local steps = {}
    local function append(id, number, relation, row, group, unused)
        local state = unused and "ALTERNATE" or stepState(id, goal)
        steps[#steps + 1] = {id=id, number=number, relation=relation, row=row, group=group, state=state,
            current=goal.quest == id and state ~= "DONE"}
    end
    if goal.key == "blackmaw" then
        for index, row in ipairs(data.blackmawIntro) do
            append(row[1], index, nil, row, index == 1 and "BLACKMAW_INTRO")
        end
        for index, row in ipairs(data.blackmaw) do
            append(row[1], index, nil, row, index == 1 and "BLACKMAW_CHAIN_STEPS")
        end
    elseif goal.key == "onyxia" then
        for index, stage in ipairs(data.onyxia[faction()] or emptyLinks) do
            if type(stage) == "table" then
                local _, stageState = onyxiaStep(stage)
                for _, id in ipairs(stage.any or stage.all) do
                    append(id, index, stage.any and "STEP_EITHER" or "STEP_ALL", nil, nil,
                        stage.any and stageState == "DONE" and questState(id) == "ACCEPT")
                end
            else
                append(stage, index)
            end
        end
        local progress = goal.progress
        if progress then
            for _, step in ipairs(steps) do
                if step.number <= progress.count and step.state == "PENDING" then
                    step.state = step.relation == "STEP_EITHER" and "ALTERNATE" or "DONE"
                end
            end
        end
    elseif data.dungeonKeys[goal.key] then
        for index, step in ipairs(data.dungeonKeys[goal.key].steps) do
            append(step.id, index)
            steps[#steps].note = step.note
        end
    elseif goal.key == "chain" and goal.target and goal.state ~= "CHECK" then
        local order, alternatives = questChain(goal.target)
        for index, id in ipairs(order) do
            local relation = alternatives[id]
            append(id, index, relation == 6 and "STEP_EITHER" or (relation == 7 and "STEP_EITHER_ACTIVE"))
        end
    end
    return steps
end

local function mapLocation(mapID, x, y, name)
    if not (mapID and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1) then return end
    local info = call(C_Map and C_Map.GetMapInfo, mapID)
    local zone = type(info) == "table" and text(info.name) or nil
    local coords = string.format("%.1f, %.1f", x * 100, y * 100)
    return {mapID=mapID, x=x, y=y, label=name or ((zone and zone .. " · " or "") .. coords)}
end

local function staticStep(row)
    local point = row and row[6]
    if point then return mapLocation(point[1], point[2], point[3], localized(row[4], row[5])) end
end

local function projectSpot(spot, name)
    if type(spot) ~= "table" then return end
    local project = ns.MapProjector and ns.MapProjector()
    if not project then return end
    local ok, mapID, x, y = pcall(project, spot, nil)
    if ok then
        local location = mapLocation(num(mapID), num(x), num(y))
        if location and name then location.label = name .. " · " .. location.label end
        return location
    end
end

local function questPoint(id, turnIn)
    local pins = ns.QuestLogPins
    if turnIn and pins and type(pins.turnInSpotsForQuest) == "function" then
        local ok, spots, names = pcall(pins.turnInSpotsForQuest, id)
        if ok and type(spots) == "table" and spots[1] then
            local name = text(call(pins.turnInNameAt, spots[1], names))
            local point = projectSpot(spots[1], name)
            if point then return point end
        end
    elseif not turnIn and ns.DB and type(ns.DB.questGivers) == "table" then
        local learned = ns.DB.questGivers[id]
        if type(learned) == "table" then
            local key = text(learned.key)
            local kind, entity
            if key then kind, entity = key:match("^(%a+):(%d+)$") end
            local point = projectSpot(learned.spot, entity and mapName(kind, tonumber(entity)))
            if point then return point end
        end
    end
    local q = questData()
    local locations = q.givers
    if turnIn then locations = q.turnIns end
    local row = locations and locations[id]
    if type(row) == "table" then
        return projectSpot({row[3], row[4], row[5]}, mapName(row[1], row[2]))
    end
end

local function dungeonKeyNote(id)
    for _, key in pairs(data.dungeonKeys) do
        for _, step in ipairs(key.steps) do
            if step.id == id then return step.note end
        end
    end
end

local function onyxiaInstruction(lines, id, state, showAll)
    local guide = data.onyxiaGuide[id]
    if not guide then return end
    if showAll or state == "ACCEPT" or state == "LOG_FULL" or state == "PREPARE" then
        if id == 99435 and not showAll then
            add(lines, L("ONYXIA_MARCH_CHOICE"))
        else
            add(lines, format("GUIDE_PICKUP_AT", localized(guide[1][1], guide[1][2])))
        end
    end
    if showAll or state ~= "TURN_IN" then
        add(lines, format("GUIDE_DO", localized(guide[2][1], guide[2][2])))
    end
    add(lines, format("GUIDE_HAND_IN_AT", localized(guide[3][1], guide[3][2])))
end

function P.StepDetails(step)
    local id, state = step.id, step.state
    local name = step.row and localized(step.row[2], step.row[3]) or questTitle(id)
    local turnIn = (state == "TURN_IN" or state == "DONE") and questPoint(id, true)
    local location = turnIn or staticStep(step.row) or questPoint(id, false)
    local info = {}
    if step.relation then add(info, L(step.relation)) end
    local note = step.note or dungeonKeyNote(id)
    if note then add(info, L(note)) end
    if data.onyxiaGuide[id] then
        onyxiaInstruction(info, id, state, true)
    elseif location then
        add(info, format(turnIn and "LOCATION_TURN_IN_AT" or "LOCATION_ACCEPT_AT", location.label))
    else
        questLocation(info, id, state == "TURN_IN" and state or "ACCEPT")
    end
    if state == "ACTIVE" then
        for _, objective in ipairs(objectives(id)) do
            if not objective.finished then add(info, objectiveText(objective)) end
        end
    end
    return name, table.concat(info, "\n")
end

local function findBlackmawRow(id)
    for _, group in ipairs({data.blackmawIntro, data.blackmaw}) do
        for _, row in ipairs(group) do if row[1] == id then return row end end
    end
end

local function activityPoint(goal, step)
    local id = step and step.id or goal.quest
    local state = step and step.state or goal.state
    if not step and (goal.key == "weekly" or goal.key == "undermine") then
        if goal.key == "undermine" or state ~= "ACTIVE" then
            return mapLocation(1434, .285, .758, L("WEEKLY_LOCATION"))
        end
    end
    if not step and goal.key == "argent" then
        local camp = argentCamp()
        for _, site in pairs(data.argent.camps) do
            if goal.quest == site[1] then camp = site; break end
        end
        return mapLocation(camp[2], camp[3], camp[4], L(camp[5]))
    end
    if not step and goal.key == "darkmoon" then
        local event = darkmoonEvent()
        local venue = event and darkmoonVenue(event)
        if venue == L("MULGORE") then return mapLocation(1412, .37, .38, venue) end
        if venue == L("ELWYNN") then return mapLocation(1429, .42, .70, venue) end
    end
    if not id then return end
    if state == "TURN_IN" or state == "DONE" then return questPoint(id, true) end
    local row = step and step.row or (goal.key == "blackmaw" and findBlackmawRow(id))
    return staticStep(row) or questPoint(id, false)
end

function P.CanShowLocation(goal, step)
    local id = step and step.id or goal.quest
    local state = step and step.state or goal.state
    local guide = id and ns.QuestObjectivePins and type(ns.QuestObjectivePins.guideTo) == "function"
    if state == "ACTIVE" then return guide == true end
    return (state == "TURN_IN" and guide == true) or activityPoint(goal, step) ~= nil
end

function P.StatusLabel(state)
    return L(state == "PREPARE" and "STATUS_PREPARE" or state)
end

local actionKeys = {
    weekly = "ACTION_WEEKLY", darkmoon = "ACTION_DARKMOON", favor = "ACTION_FAVOR",
    undermine = "ACTION_UNDERMINE", raids = "ACTION_RAIDS",
}

function P.NextAction(goal)
    local id, state = goal.quest, goal.state
    local location = state ~= "ACTIVE" and activityPoint(goal)
    if state == "LOG_FULL" then
        return L("ACTION_LOG_FULL"), questTitle(id)
    end
    if id and (state == "TURN_IN" or state == "ACTIVE" or state == "ACCEPT") then
        local row = goal.key == "blackmaw" and findBlackmawRow(id)
        local name = row and localized(row[2], row[3]) or questTitle(id)
        local detail = location and location.label
        if not detail and state ~= "ACTIVE" then
            local lines = {}
            questLocation(lines, id, state)
            detail = lines[1]
        end
        if state == "ACTIVE" then
            for _, objective in ipairs(objectives(id)) do
                local label = not objective.finished and objectiveText(objective)
                if label then
                    detail = label
                    break
                end
            end
        end
        if not detail and data.onyxiaGuide[id] then
            local guide = data.onyxiaGuide[id][state == "TURN_IN" and 3 or (state == "ACTIVE" and 2 or 1)]
            detail = localized(guide[1], guide[2])
        end
        local action = state == "TURN_IN" and "ACTION_TURN_IN" or (state == "ACTIVE" and "ACTION_ACTIVE" or "ACTION_ACCEPT")
        return format(action, name), detail
    end
    if goal.key == "argent" then
        if level() < 50 then return goal.lines[1], goal.lines[2] end
        return L(state == "TURN_IN" and "ARGENT_TURN_IN" or "ARGENT_FARM"), location and location.label
    end
    if goal.key == "undermine" and state == "READY" then
        return L("ACTION_UNDERMINE_READY"), (location and location.label) or goal.lines[1]
    end
    if actionKeys[goal.key] and state ~= "DONE" then
        return L(actionKeys[goal.key]), goal.lines[1]
    end
    return goal.lines[1], goal.lines[2]
end

local function followingStep(goal)
    if goal.key == "onyxia" then
        local chain = data.onyxia[faction()]
        for index, stage in ipairs(chain or {}) do
            local current = stage == goal.quest
            if type(stage) == "table" then
                for _, id in ipairs(stage.any or stage.all) do
                    if id == goal.quest then current = true; break end
                end
            end
            if current then
                if type(stage) == "table" and stage.all then
                    local remaining
                    for _, id in ipairs(stage.all) do
                        if id ~= goal.quest and not done(id) then
                            if remaining then return end
                            remaining = id
                        end
                    end
                    if remaining then return remaining end
                end
                for nextIndex = index + 1, #chain do
                    local following = chain[nextIndex]
                    local id, state = onyxiaStep(following)
                    if state ~= "DONE" then
                        if type(following) == "number" or state == "ACTIVE" or state == "TURN_IN" then return id end
                        return
                    end
                end
                return
            end
        end
    elseif goal.key == "blackmaw" then
        for _, chain in ipairs({data.blackmawIntro, data.blackmaw}) do
            for index, stage in ipairs(chain) do
                if stage[1] == goal.quest then
                    local following = chain[index + 1] or (chain == data.blackmawIntro and data.blackmaw[1])
                    if following then return following[1] end
                end
            end
        end
    elseif data.dungeonKeys[goal.key] then
        local steps = data.dungeonKeys[goal.key].steps
        if goal.quest == steps[1].id then return steps[2].id end
    elseif goal.key == "chain" then
        return nextQuest(goal.quest)
    end
end

local function raidEntryNotes(lines)
    for _, key in ipairs({"RAID_DEEPS_ENTRY", "RAID_DEEPS_FRAGMENTS", "RAID_DEEPS_DOOR",
        "RAID_DEEPS_SIDE", "RAID_HYJAL_ENTRY", "RAID_HYJAL_WINGS", "ONYXIA_ENTRY_STEP", "RAID_UPPER_SPIRE"}) do
        add(lines, L(key))
    end
end

function P.ProceedNotes(goal, showsNextStep)
    local lines = {}
    if goal.key == "onyxia" and goal.progress and goal.progress.stage then
        add(lines, format("CURRENT_CHAIN_STAGE", goal.progress.stage, goal.progress.total))
    elseif goal.key == "chain" and goal.quest then
        local steps = P.Steps(goal)
        for _, step in ipairs(steps) do
            if step.current then
                add(lines, format("CURRENT_CHAIN_STAGE", step.number, #steps))
                break
            end
        end
    end
    for _, line in ipairs(goal.lines) do add(lines, line) end
    if goal.quest and (goal.key == "onyxia" or goal.key == "chain") then
        onyxiaInstruction(lines, goal.quest, goal.state)
        local note = goal.key == "chain" and dungeonKeyNote(goal.quest)
        if note then add(lines, L(note)) end
        if goal.quest == 6402 then add(lines, L("ONYXIA_MARCH_CHOICE")) end
        if goal.quest == 6570 then add(lines, L("ONYXIA_SKULLS_NEXT")) end
    elseif goal.key == "raids" then
        raidEntryNotes(lines)
    end
    if goal.state == "TURN_IN" and P.HasSteps(goal.key) then
        local onyxia = goal.key == "onyxia" and data.onyxia[faction()]
        local following = followingStep(goal)
        if onyxia and goal.quest == onyxia[#onyxia] then
            add(lines, L("ACTION_ONYXIA_AFTER"))
        elseif following then
            if not showsNextStep then
                local key = data.dungeonKeys[goal.key]
                if key then add(lines, L(key.steps[2].note))
                else add(lines, format("ACTION_FOLLOWING_QUEST", questTitle(following))) end
            end
        elseif data.dungeonKeys[goal.key] then
            add(lines, L(data.dungeonKeys[goal.key].usage))
        else
            add(lines, L("ACTION_CHAIN_AFTER"))
        end
    elseif goal.key == "weekly" and goal.state == "CHECK" then
        add(lines, L("WEEKLY_ACCEPT_FIRST"))
    elseif goal.key == "undermine" then
        add(lines, L("REAL_LEVEL"))
        add(lines, L("ACTION_UNDERMINE_PRICE_HINT"))
    elseif goal.key == "chain" and not goal.target then
        add(lines, L("ACTION_CHAIN_PICK_HINT"))
    end
    return lines
end

function P.ShowLocation(goal, step)
    if call(InCombatLockdown) then return L("LOCATION_COMBAT") end
    local id = step and step.id or goal.quest
    local state = step and step.state or goal.state
    local guide = ns.QuestObjectivePins and ns.QuestObjectivePins.guideTo
    if id and (state == "ACTIVE" or state == "TURN_IN") and call(guide, id) then return L("LOCATION_MARKED"), true end
    if state == "ACTIVE" then return L("LOCATION_UNKNOWN") end
    local location = activityPoint(goal, step)
    if not (location and C_Map and UiMapPoint and type(C_Map.SetUserWaypoint) == "function") then
        return L("LOCATION_UNKNOWN")
    end
    local allowed = not C_Map.CanSetUserWaypointOnMap or call(C_Map.CanSetUserWaypointOnMap, location.mapID)
    local point = allowed and call(UiMapPoint.CreateFromCoordinates, location.mapID, location.x, location.y)
    if not point or not pcall(C_Map.SetUserWaypoint, point) then return L("LOCATION_UNKNOWN") end
    call(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    call(ns.SetWaypointArrowLabel, location.label)
    if WorldMapFrame and type(WorldMapFrame.SetMapID) == "function" then
        pcall(WorldMapFrame.SetMapID, WorldMapFrame, location.mapID)
        if type(WorldMapFrame.Show) == "function" then pcall(WorldMapFrame.Show, WorldMapFrame) end
    end
    return L("LOCATION_MARKED"), true
end


local function route(lines, ...)
    for index = 1, select("#", ...) do
        local step = select(index, ...)
        add(lines, index .. ". " .. step)
    end
end

local relatedActivities = {
    weekly = { "undermine", "gear" },
    undermine = { "weekly", "gear" },
    raids = { "onyxia", "blackmaw", "gear" },
    onyxia = { "raids", "seal" },
    blackmaw = { "raids" },
    seal = { "weekly", "gear" },
    shadowforge = { "weekly", "gear" },
    darkmoon = { "gear" },
    favor = { "gear" },
    argent = { "gear" },
    gear = { "weekly", "undermine", "raids" },
}

function P.RelatedActivities(goal)
    return relatedActivities[goal.key] or {}
end

function P.Prepare(goal, compact)
    local lines = {}
    local key = data.dungeonKeys[goal.key]
    if key then
        add(lines, format("LEVEL_NEEDED", key.minimum))
        add(lines, L(key.place))
        for index, step in ipairs(key.steps) do
            add(lines, index .. ". " .. L(step.note))
            if not compact and not done(step.id) then supplyRows(lines, step.items) end
        end
    elseif goal.key == "argent" then
        route(lines, L("ARGENT_ASK"), L("ARGENT_FARM"), L("ARGENT_TURN_IN"))
        add(lines, L(argentCamp()[5]))
        if not compact then supplyRows(lines, data.argent.stones) end
    elseif goal.key == "blackmaw" then
        add(lines, format("LEVEL_NEEDED", 47))
        local function addSteps(header, steps)
            add(lines, L(header))
            for index, row in ipairs(steps) do
                local state = questState(row[1])
                local label = state == "DONE" and L("DONE") or (goal.quest == row[1] and L(goal.state))
                add(lines, index .. ". " .. localized(row[2], row[3]) .. (label and (" · " .. label) or ""))
                add(lines, localized(row[4], row[5]))
            end
        end
        if not compact then addSteps("BLACKMAW_INTRO", data.blackmawIntro) end
        add(lines, L("BLACKMAW_START_HINT"))
        if not compact then addSteps("BLACKMAW_CHAIN_STEPS", data.blackmaw) end
        add(lines, L("BLACKMAW_OBJECTIVE"))
    elseif goal.key == "undermine" then
        route(lines, L("REAL_STEP_DUNGEON"), L("REAL_STEP_BOSSES"), L("WEEKLY_LOCATION"))
        add(lines, L("REAL_LEVEL"))
        add(lines, goal.lines[1])
    elseif goal.key == "raids" then
        add(lines, format("LEVEL_NEEDED", 60))
        raidEntryNotes(lines)
        add(lines, L("RAID_OPEN_DATE"))
        add(lines, L("RAID_RESET_REGION"))
    elseif goal.key == "weekly" then
        route(lines, L("WEEKLY_LOCATION"), L("WEEKLY_ACCEPT_FIRST"), L("WEEKLY_RETURN_FIRST"))
        add(lines, format("LEVEL_NEEDED", 60))
        if not compact and goal.reset then
            add(lines, goal.reset.when)
            add(lines, goal.reset.remaining)
        end
        local weekly = goal.quest and data.weekly[goal.quest]
        if weekly and not compact then
            for _, row in ipairs(weekly[3]) do
                add(lines, localized(row[2], row[3]) .. " · " .. itemName(row[1]))
            end
        end
    elseif goal.key == "darkmoon" then
        route(lines, L("FAIRE_FIRST"), L("FAIRE_REAGENT_STEP"), L("FAIRE_REDEEM_STEP"))
        for _, line in ipairs(goal.lines) do add(lines, line) end
        if not compact then
            for _, option in ipairs(eligibleDarkmoonTurnIns()) do
                add(lines, format("FAIRE_TURN_IN_OPTION", option.vendor, itemName(option.item),
                    option.count, option.needed, option.tickets))
            end
        end
    elseif goal.key == "favor" then
        route(lines, L("FAVOR_SHIPPING_STEP"), L("FAVOR_CRATES_STEP"), L("FAVOR_WRITS_STEP"))
        for _, line in ipairs(goal.lines) do add(lines, line) end
    elseif goal.key == "onyxia" then
        route(lines, L("ONYXIA_CHAIN_STEP"), L("ONYXIA_BLOOD_STEP"), L("ONYXIA_ENTRY_STEP"))
        add(lines, format("LEVEL_NEEDED", 60))
        for _, line in ipairs(goal.lines) do add(lines, line) end
        local stages = data.onyxia[faction()]
        if stages and not compact then
            add(lines, L("ONYXIA_STEPS"))
            for index, stage in ipairs(stages) do
                local id, state = onyxiaStep(stage)
                local title = questTitle(id)
                if type(stage) == "table" and stage.all then
                    local parts = {}
                    for _, quest in ipairs(stage.all) do
                        parts[#parts + 1] = questTitle(quest) .. " (" .. L(questState(quest)) .. ")"
                    end
                    title = table.concat(parts, " / ")
                end
                local status = state == "DONE" and L("DONE") or (goal.quest == id and L(state) or nil)
                add(lines, index .. ". " .. title .. (status and (" · " .. status) or ""))
            end
        end
    else
        for _, line in ipairs(goal.lines) do add(lines, line) end
    end
    if not compact and (goal.key == "chain" or goal.key == "onyxia") and goal.quest then
        local record = recordFor(goal.quest)
        if record and type(record.obj) == "table" then
            for _, material in ipairs(record.obj) do
                if material[1] == "item" and type(material[2]) == "number" and type(material[3]) == "number" then
                    add(lines, itemName(material[2]) .. " · " .. itemCount(material[2]) .. "/" .. material[3])
                end
            end
        end
    end
    return lines
end

local function rewardRows(lines, id)
    local rewards = ns.ReadQuestRewards and ns.ReadQuestRewards(id, true)
    if rewards then
        if rewards.xp > 0 then add(lines, ns:L("TRACKER_TT_REWARD_XP") .. " " .. rewards.xp) end
        if rewards.money > 0 then
            local coins = text(call(GetCoinTextureString, rewards.money)) or text(call(GetMoneyString, rewards.money, true))
            if coins then add(lines, coins) end
        end
        for _, line in ipairs(rewards.items) do add(lines, line) end
        if #rewards.choices > 0 then
            add(lines, ns:L("TRACKER_TT_REWARD_CHOICE"))
            for _, line in ipairs(rewards.choices) do add(lines, line) end
        end
    end
    local currencies = call(C_QuestLog and C_QuestLog.GetQuestRewardCurrencies, id)
    if type(currencies) == "table" then
        for _, reward in ipairs(currencies) do
            local name = text(reward.name)
            local amount = num(reward.totalRewardAmount) or num(reward.baseRewardAmount)
            if name and amount and amount > 0 then add(lines, name .. " ×" .. amount) end
        end
    end
end

function P.Rewards(goal)
    local lines = {}
    local key = data.dungeonKeys[goal.key]
    if key then
        add(lines, format("FINAL_REWARD", itemName(key.reward)))
        add(lines, L(key.usage))
    elseif goal.key == "argent" then
        add(lines, L("ARGENT_TOKEN"))
        add(lines, L("ARGENT_REWARD_USE"))
    elseif goal.key == "gear" then
        add(lines, L("GEAR_ROUTE_DUNGEON"))
        add(lines, L("GEAR_ROUTE_QUEST"))
        add(lines, L("GEAR_ROUTE_CRAFT"))
        add(lines, L("GEAR_ROUTE_REAL"))
        add(lines, L("GEAR_ROUTE_PVP"))
        local now = num(call(GetServerTime))
        if now and now < data.raidOpening then
            add(lines, L("RAID_OPEN_DATE"))
        else
            add(lines, L("GEAR_ROUTE_RAID"))
        end
    elseif goal.key == "undermine" then
        add(lines, goal.lines[1])
        local count = goal.progress and goal.progress.count
        for _, row in ipairs(data.undermine.prices) do
            local name, price = L(row[1]), row[2]
            local detail = count and (count >= price and L("REAL_AFFORD") or format("REAL_SHORT", price - count))
            add(lines, format("REAL_PRICE", name, price) .. (detail and (" · " .. detail) or ""))
        end
        add(lines, L("REAL_LEVEL"))
        add(lines, L("WEEKLY_LOCATION"))
    elseif goal.key == "raids" then
        add(lines, L("RAID_DEEPS"))
        add(lines, L("RAID_HYJAL"))
        add(lines, L("RAID_LOOT"))
    elseif goal.key == "weekly" then
        add(lines, L("WEEKLY_REWARD"))
        add(lines, L("WEEKLY_REWARD_CONTENTS"))
    elseif goal.key == "darkmoon" then
        add(lines, L("FAIRE_REDEEM_STEP"))
        add(lines, L("FAIRE_REWARD_BOX"))
        add(lines, L("FAIRE_REWARD_JEWELRY"))
        add(lines, format("TICKETS", currency(515) or L("UNKNOWN"), repLabel(rep(909))))
    elseif goal.key == "favor" then
        add(lines, L("FAVOR_REWARDS_CURRENCY"))
        add(lines, L("FAVOR_REWARDS_REPUTATION"))
        add(lines, L("FAVOR_DELIVERY_REWARDS"))
        add(lines, L("FAVOR_REWARDS_VENDOR"))
    elseif goal.key == "onyxia" then
        add(lines, format("FINAL_REWARD", L("ONYXIA_AMULET")))
        local chain = data.onyxia[faction()]
        if chain then add(lines, format("FINAL_REWARD_STEP", questTitle(chain[#chain]))) end
        add(lines, L("ONYXIA_ENTRY_STEP"))
    end
    if goal.quest and goal.key ~= "weekly" then
        local questLines = {}
        rewardRows(questLines, goal.quest)
        if #questLines > 0 then
            add(lines, questTitle(goal.quest))
            for _, line in ipairs(questLines) do add(lines, line) end
        end
    end
    if #lines == 0 then add(lines, L("REWARDS_UNKNOWN")) end
    return lines
end

local function checkedItem(rows, id, required, hint, count)
    count = count or itemCount(id)
    rows[#rows + 1] = {
        title = itemName(id), hint = hint, count = count, required = required, ready = count >= required,
    }
end

local function checkedCondition(rows, name, ready, hint)
    rows[#rows + 1] = {title = name, ready = ready, hint = hint}
end

function P.Checklist(goal, preparing)
    local rows, key, id = {}, goal.key, goal.quest
    local note
    local unlock = data.dungeonKeys[key]
    local requiredLevel = unlock and unlock.minimum
    if key == "weekly" or key == "onyxia" or key == "raids" then requiredLevel = 60 end
    if key == "argent" then requiredLevel = 50 end
    if key == "blackmaw" then requiredLevel = 47 end
    local record = id and recordFor(id)
    if record and num(record.min) then requiredLevel = math.max(requiredLevel or 0, record.min) end
    local playerLevel = level()
    if requiredLevel and requiredLevel > 0 and playerLevel > 0 then
        checkedCondition(rows, format("LEVEL_NEEDED", requiredLevel), playerLevel >= requiredLevel,
            format("CHECK_LEVEL", playerLevel))
    end

    if key == "weekly" and id and data.weekly[id] then
        local live = objectives(id)
        for index, item in ipairs(data.weekly[id][3]) do
            local entry = live[index]
            local required = entry and num(entry.numRequired) or 1
            local count = (goal.state == "TURN_IN" or goal.state == "DONE") and required
                or (entry and num(entry.numFulfilled))
            checkedItem(rows, item[1], required, localized(item[2], item[3]), count)
        end
    elseif unlock and goal.state ~= "DONE" and id then
        for _, step in ipairs(unlock.steps) do
            if step.id == id then
                for _, item in ipairs(step.items or {}) do
                    local hint = item[3] and L(item[3]) or nil
                    local count = goal.state == "TURN_IN" and item[2] or nil
                    checkedItem(rows, item[1], item[2], hint, count)
                end
                break
            end
        end
    elseif key == "onyxia" then
        local held = itemCount(16309)
        local bankHint = held == 0 and itemCount(16309, true) > 0 and L("ONYXIA_BANK") or nil
        checkedItem(rows, 16309, 1, bankHint, held)
    elseif key == "argent" and playerLevel >= 50 then
        local equipped, owned = false, false
        for _, item in ipairs(data.argent.trinkets) do
            equipped = equipped or call(IsEquippedItem, item) == true
            owned = owned or itemCount(item) > 0
        end
        local hint = not equipped and L(owned and "ARGENT_EQUIP" or "ARGENT_REPLACE") or nil
        checkedCondition(rows, L("CHECK_ARGENT_TRINKET"), equipped, hint)
        for _, item in ipairs(data.argent.stones) do checkedItem(rows, item[1], item[2], nil) end
        note = L("CHECK_ARGENT_ONE_BUNDLE")
    elseif key == "darkmoon" then
        local event = darkmoonEvent()
        checkedCondition(rows, L("CHECK_FAIRE"), event and event.active == true, goal.lines[1])
        local choices = eligibleDarkmoonTurnIns()
        if not preparing then
            local best = bestDarkmoonTurnIn(choices)
            choices = best and {best} or {}
        end
        for _, option in ipairs(choices) do
            checkedItem(rows, option.item, option.needed,
                format("CHECK_FAIRE_VENDOR", option.vendor, option.tickets), option.count)
        end
        if #choices > 0 then note = L(preparing and "CHECK_FAIRE_ONE_BUNDLE" or "CHECK_FAIRE_MORE") end
    elseif key == "favor" and goal.supplies then
        local supplies = goal.supplies
        for _, crate in ipairs(supplies.filled) do
            checkedItem(rows, crate.id, 1, goal.lines[2], crate.count)
        end
        if #supplies.filled == 0 and supplies.pending then
            local crate = supplies.pending
            checkedCondition(rows, itemName(crate[1]), true, L("CHECK_FAVOR_CRATE"))
            for _, option in ipairs(crate[7]) do checkedItem(rows, option[1], option[2], nil) end
            note = L("CHECK_FAVOR_ONE_BUNDLE")
        end
    elseif id and goal.state == "ACTIVE" then
        for _, objective in ipairs(objectives(id)) do
            local name = text(objective.text)
            if name then
                local count, required = num(objective.numFulfilled), num(objective.numRequired)
                local ready = objective.finished == true or (count and required and count >= required)
                checkedCondition(rows, name, ready == true)
            end
        end
    end
    if record and (key == "onyxia" or key == "chain") and goal.state ~= "DONE" and goal.state ~= "TURN_IN" then
        for _, material in ipairs(type(record.obj) == "table" and record.obj or {}) do
            if material[1] == "item" and num(material[2]) and num(material[3]) then
                checkedItem(rows, material[2], material[3], nil)
            end
        end
    end
    return rows, note
end

function P.NextStep(goal)
    if not goal.quest or (goal.state ~= "TURN_IN" and goal.state ~= "ACTIVE") then return end
    local id = followingStep(goal)
    if not id or id == goal.quest or done(id) then return end
    local step = {id=id, state="PENDING"}
    if goal.key == "blackmaw" then step.row = findBlackmawRow(id) end
    local unlock = data.dungeonKeys[goal.key]
    if unlock then step.note = unlock.steps[2].note end
    local name, detail = P.StepDetails(step)
    if unlock and not activityPoint(goal, step) then detail = L(unlock.place) .. "\n" .. detail end
    return { step = step, name = name, detail = detail }
end

function P.RewardPreview(goal)
    local unlock = data.dungeonKeys[goal.key]
    if unlock then
        return {item = unlock.reward, name = itemName(unlock.reward), use = L(unlock.usage)}
    end
    if goal.key == "onyxia" then
        return {item = 16309, name = L("ONYXIA_AMULET"), use = L("ONYXIA_ENTRY_STEP")}
    end
end

local function watchQuest(id, focus)
    if not id or not inLog(id) or call(InCombatLockdown) then return false end
    if not call(C_QuestLog.GetQuestWatchType, id) and not call(C_QuestLog.AddQuestWatch, id)
        and not call(C_QuestLog.GetQuestWatchType, id) then return false end
    if focus and C_SuperTrack then call(C_SuperTrack.SetSuperTrackedQuestID, id) end
    return true
end

function P.Proceed(goal)
    if goal.key == "chain" and goal.target then
        local preferences = characterPreferences()
        if preferences then preferences.chain = goal.target end
    end
    if watchQuest(goal.quest, true) then return L("NOW_TRACKED") end
    if goal.key == "chain" and goal.target then return L("CHAIN_FOLLOW_ENABLED") end
end

local function continueTrackedChain(accepted)
    local target = P.FollowedChain()
    if not target then return end
    local _, id, state = P.Chain(target)
    if (not accepted or accepted == id) and (state == "ACTIVE" or state == "TURN_IN") then
        watchQuest(id, false)
    end
end


function P.GameEvent(event, id)
    if event == "GOSSIP_SHOW" then
        P.ObserveWeekly()
    elseif event == "QUEST_TURNED_IN" or event == "QUEST_ACCEPTED" then
        if event == "QUEST_TURNED_IN" then P.MarkWeeklyTurnIn(num(id)) end
        if P.FollowedChain() then
            local accepted = event == "QUEST_ACCEPTED" and num(id)
            if C_Timer and C_Timer.After then
                C_Timer.After(.2, function() continueTrackedChain(accepted) end)
            else
                continueTrackedChain(accepted)
            end
        end
    elseif event == "UPDATE_INSTANCE_INFO" then
        raidInfoLoaded = true
    elseif event == "CALENDAR_UPDATE_EVENT_LIST" then
        calendarCache = nil
    end
end
