-- Exercise both light battle outcomes and the dark battle text hook.
local function noop() end
Object = {}
function Class() return {} end
local Battle = dofile("scripts/globals/LightBattle.lua")
local Light = dofile("scripts/globals/LightBattle/LightEncounter.lua")
HookSystem = { hookScript = function()
    return {}, { getVictoryText = function(_, text) return text end }
end }
local Dark = dofile("scripts/hooks/Battle/Encounter.lua")
Kristal = { getLibConfig = function() return false end }
TableUtils = { removeDuplicates = function(t) return t end }
Assets = { playSound = noop }

local function check(default, override, violent, xp, fleeing)
    local config = { growStronger = default, darkCurrencyShort = "D$" }
    local expected = default
    if override ~= nil then expected = override end
    expected = violent and expected
    local encounter = setmetatable({ getFleeMessage = function() return "fled" end }, { __index = Light })
    if override ~= nil then
        function encounter:shouldGrowStronger() return override end
    end
    local text
    local battle = setmetatable({
        encounter = encounter, used_violence = violent, fled = fleeing,
        money = 0, xp = xp, party = {}, music = { stop = noop },
        timer = { after = noop }, soul = { y = 0, sprite = { setAnimation = noop }, physics = {} },
        resetParty = noop, toggleSoul = noop, setSubState = noop,
        battleText = function(_, value) text = value end,
    }, { __index = Battle })
    Game = {
        battle = battle, money = 0, xp = 0, level_up_count = 0,
        isLight = function() return false end,
        getConfig = function(_, key) return config[key] end,
    }
    if fleeing then
        battle:onFleeingState()
        text = encounter.used_flee_message
    else
        battle:onVictory()
    end
    assert(Game.level_up_count == (expected and 1 or 0), "incorrect growth count")
    assert((text:find("became stronger", 1, true) ~= nil) == expected, text)
    local dark = setmetatable({
        shouldGrowStronger = function() return override end,
        getFleeMessage = function() return "fled" end,
    }, { __index = Dark })
    if override == nil then dark.shouldGrowStronger = function() return default end end
    local original = expected and "became stronger" or "won"
    local result = dark:getVictoryText(original, 0, xp)
    assert((result:find("became stronger", 1, true) ~= nil) == expected, result)
    if fleeing and xp == 0 and not expected then assert(result == "fled") end
end

for _, default in ipairs({true, false}) do
    for _, fleeing in ipairs({true, false}) do
        for _, xp in ipairs({0, 5}) do
            check(default, nil, true, xp, fleeing)
            check(default, not default, true, xp, fleeing)
            check(default, true, false, xp, fleeing)
        end
    end
end
print("encounter growth: PASS")
