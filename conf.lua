LANG = 'zh'      -- 'zh' 中文 / 'en' 英文
-- 难度：casual 宽松 / normal 标准 / hard 硬核
-- 只影响「每关目标的增长步长」，数值越大越难；标题界面可切换
DIFFICULTY_ORDER = { 'casual', 'normal', 'hard' }
local _GOAL_STEPS = { casual = 280, normal = 348, hard = 400 }
DIFFICULTY = DIFFICULTY or 'normal'
GOAL_STEP = _GOAL_STEPS[DIFFICULTY] or 348

function setDifficulty(name)
    if _GOAL_STEPS[name] then
        DIFFICULTY = name
        GOAL_STEP = _GOAL_STEPS[name]
    end
end

-- 步长 → 中文/英文名
DIFFICULTY_LABEL = {
    casual = { zh = '宽松', en = 'Casual' },
    normal = { zh = '标准', en = 'Normal' },
    hard   = { zh = '硬核', en = 'Hard' },
}

VIRTUAL_WIDTH = 320
VIRTUAL_HEIGHT = 240

PLAYER_WIDTH = 32
PLAYER_HEIGHT = 40

SHOPKEEPER_WIDTH = 80
SHOPKEEPER_HEIGHT = 80
SHOP_ITEM_PADDING = 42
SHOP_SLOTS = 5

HOOK_WIDTH = 13
HOOK_HEIGHT = 15
HOOK_MIN_ANGLE = -75
HOOK_MAX_ANGLE = 75
HOOK_ROTATE_SPEED = 65
HOOK_MAX_LENGTH = 230
HOOK_GRAB_SPEED = 100

MOLE_WIDTH = 18
MOLE_HEIGHT = 13

BIG_GOLD_FX_WIDTH = 54
BIG_GOLD_FX_HEIGHT = 54

EXPLOSIVE_FX_WIDTH = 64
EXPLOSIVE_FX_HEIGHT = 64

BIGGER_EXPLOSIVE_FX_WIDTH = 100
BIGGER_EXPLOSIVE_FX_HEIGHT = 100

COLOR_BLACK = {0, 0, 0}
COLOR_YELLOW = {255/255, 214/255, 33/255}
COLOR_ORANGE = {239/255, 108/255, 0/255}
COLOR_DEEP_ORANGE = {194/255, 136/255, 4/255}
COLOR_GREEN = {67/255, 160/255, 71/255}

DEBUG_MODE = false
SHOW_BOUNDING_VOLUME = false
TEST_LEVEL = false

function love.conf(t)
    t.identity = 'goldminer-rebirth'
    t.version = "11.1"                      -- The LÖVE version this game was made for (string)
    t.window.title = "GoldMiner-GameShell"  -- The window title (string)
    t.window.icon = "images/icon.png"       -- Filepath to an image to use as the window's icon (string)
    t.window.borderless = false             -- Remove all border visuals from the window (boolean)
    t.window.resizable = false              -- Let the window be user-resizable (boolean)
    t.window.fullscreen = false             -- Enable fullscreen (boolean)
    t.window.width = 640                    -- Desktop build: 2x of the 320x240 virtual canvas
    t.window.height = 480
    t.window.highdpi = false                -- Keep getWidth() in window pixels so push scales 1:1
    -- t.console = true                        -- Debug only
end