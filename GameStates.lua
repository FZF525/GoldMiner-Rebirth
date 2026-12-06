levels = require 'levels'
require 'props'

menu = {}
showHighScore = {}
showNewHighScore = {}
showNextGoal = {}
showMadeGoal = {}
shop = {}
game = {}
gameOver = {}

local start = 0
local difficulty = 1
local highScore = 2

function menu:init()
    self.arrowPos = {
        x = 0,
        y = 0
    }
    self.rows = {}
    self.rowIndex = 1
    -- Init persistentData
    persistentData = {}
    persistentData.highScore = 0
    persistentData.highLevel = 1

    -- Load saved data to persistentData if file exists.
    if love.filesystem.getInfo("savedata.txt") then
        file = love.filesystem.read("savedata.txt")
        persistentData = lume.deserialize(file)
    end

end

function savePersistent()
    love.filesystem.write("savedata.txt", lume.serialize(persistentData))
end

-- 自动存档：每关结束进商店时保存一次（关卡、钱、材料、升级、难度）
function saveRun()
    if not player then return end
    persistentData.run = {
        level = player.level,
        realLevelStr = player.realLevelStr,
        money = player.money,
        goal = player.goal,
        goalAddOn = player.goalAddOn,
        materials = {
            iron = player.materials.iron,
            copper = player.materials.copper,
            coal = player.materials.coal,
        },
        hookLevel = player.hookLevel,
        hasScanner = player.hasScanner,
        difficulty = DIFFICULTY,
    }
    savePersistent()
end

function clearRun()
    persistentData.run = nil
    savePersistent()
end

function hasRun()
    return persistentData.run ~= nil
end

local MENU_TOP = 126
local MENU_STEP = 22

function menu:buildRows()
    self.rows = {}
    if hasRun() then
        self.rows[#self.rows + 1] = { id = 'continue' }
    end
    self.rows[#self.rows + 1] = { id = 'start' }
    self.rows[#self.rows + 1] = { id = 'difficulty' }
    self.rows[#self.rows + 1] = { id = 'language' }
    self.rows[#self.rows + 1] = { id = 'score' }
    for i, row in ipairs(self.rows) do
        row.y = MENU_TOP + (i - 1) * MENU_STEP
    end
    if not self.rowIndex or self.rowIndex > #self.rows then
        self.rowIndex = hasRun() and 1 or 1
    end
end

function menu:currentRow()
    return self.rows[self.rowIndex]
end

function menu:resumeRun()
    local r = persistentData.run
    if not r then return end
    player = Player(idleAnimation)
    player.level = r.level or 1
    player.realLevelStr = r.realLevelStr or 'L1_1'
    player.money = r.money or 0
    player.money4View = r.money or 0
    player.goal = r.goal or 435
    player.goalAddOn = r.goalAddOn or 319
    if r.materials then
        player.materials = {
            iron = r.materials.iron or 0,
            copper = r.materials.copper or 0,
            coal = r.materials.coal or 0,
        }
    end
    player.hookLevel = r.hookLevel or 0
    player.strength = 1 + player.hookLevel
    player.hasScanner = r.hasScanner or false
    setDifficulty(r.difficulty or DIFFICULTY)
    Gamestate.switch(shop)
end

function menu:enter()
    player = Player(idleAnimation)
    self.rowIndex = 1
    self:buildRows()
end 

function menu:cycleDifficulty(dir)
    local idx = 1
    for i, name in ipairs(DIFFICULTY_ORDER) do
        if name == DIFFICULTY then idx = i end
    end
    idx = (idx - 1 + dir) % #DIFFICULTY_ORDER + 1
    setDifficulty(DIFFICULTY_ORDER[idx])
end

function menu:keypressed(key)
    local row = self:currentRow()
    if key == 'up' then
        self.rowIndex = math.max(1, self.rowIndex - 1)
    elseif key == 'down' then
        self.rowIndex = math.min(#self.rows, self.rowIndex + 1)
    elseif key == 'left' then
        if row and row.id == 'difficulty' then self:cycleDifficulty(-1)
        elseif row and row.id == 'language' then toggleLanguage() end
    elseif key == 'right' then
        if row and row.id == 'difficulty' then self:cycleDifficulty(1)
        elseif row and row.id == 'language' then toggleLanguage() end
    elseif key == 'return' or key == 'enter' or key == 'j' or key == 'k' then
        if not row then return end
        if row.id == 'continue' then
            self:resumeRun()
        elseif row.id == 'start' then
            clearRun()
            Gamestate.switch(showNextGoal)
        elseif row.id == 'difficulty' then
            self:cycleDifficulty(1)
        elseif row.id == 'language' then
            toggleLanguage()
        elseif row.id == 'score' then
            Gamestate.switch(showHighScore)
        end
    end
end

function menu.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        if button == 'dpup' then self.rowIndex = math.max(1, self.rowIndex - 1)
        elseif button == 'dpdown' then self.rowIndex = math.min(#self.rows, self.rowIndex + 1)
        elseif button == 'start' or button == 'a' or button == 'b' then
            self:keypressed('return')
        end
    end
end

function menu:update()
    local row = self:currentRow()
    if row then
        self.arrowPos = { x = 5, y = row.y }
    end
end

function menu:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Menu'])

    -- Draw menu text
    local f = titleFontFor(uiFont)
    local label = DIFFICULTY_LABEL[DIFFICULTY]
    local diffName = label and label[LANG] or DIFFICULTY
    for _, row in ipairs(self.rows) do
        local content
        if row.id == 'continue' then
            local lv = (persistentData.run and persistentData.run.level) or 1
            content = {COLOR_GREEN, L('menu_continue'), COLOR_YELLOW, '  ' .. L('menu_level') .. ' ' .. lv}
        elseif row.id == 'start' then
            content = {COLOR_YELLOW, L('menu_start')}
        elseif row.id == 'difficulty' then
            content = {COLOR_YELLOW, L('menu_diff'), COLOR_GREEN, diffName}
        elseif row.id == 'language' then
            content = {COLOR_YELLOW, L('menu_lang'), COLOR_GREEN, L('lang_name')}
        else
            content = {COLOR_YELLOW, L('menu_score')}
        end
        love.graphics.draw(love.graphics.newText(f, content), 30, row.y)
    end


    -- Draw arrow
    love.graphics.draw(sprites['MenuArrow'], self.arrowPos.x, self.arrowPos.y)
    push:finish()
end

function showHighScore:keypressed(key)
    Gamestate.switch(menu)
end

function showHighScore.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        Gamestate.switch(menu)
    end
end

function showHighScore:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Goal'])

    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 20)

    -- Draw panel
    love.graphics.draw(sprites['Panel'], VIRTUAL_WIDTH / 2 - sprites['Panel']:getWidth() / 2, 80)

    -- Draw high score text
    local highScoreText = love.graphics.newText(uiFont, {COLOR_YELLOW, 'High Score:', COLOR_GREEN, '\n\n$' .. persistentData.highScore, COLOR_YELLOW, ' at Level' .. persistentData.highLevel })
    love.graphics.draw(highScoreText, 70, 100)
    local devInfoText = love.graphics.newText(infoFont, {COLOR_YELLOW, 'Made with LÖVE. Developed by Lazy_V.'})
    love.graphics.draw(devInfoText, 75, 224)
    push:finish()
end

function showNewHighScore:keypressed(key)
    Gamestate.switch(menu)
end

function showNewHighScore.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        Gamestate.switch(menu)
    end
end

function showNewHighScore:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Goal'])
    
    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 20)
    
    -- Draw panel
    love.graphics.draw(sprites['Panel'], VIRTUAL_WIDTH / 2 - sprites['Panel']:getWidth() / 2, 80)
    
    -- Draw high score text
    local newHighScoreText = love.graphics.newText(uiFont, {COLOR_YELLOW, 'New High Score:', COLOR_GREEN, '\n\n$' .. persistentData.highScore, COLOR_YELLOW, ' at Level' .. persistentData.highLevel })
    love.graphics.draw(newHighScoreText, 70, 100)
    push:finish()
end

function showNextGoal:init()
    self.firstInit = true
end

function showNextGoal:enter()
    -- Set goal text
    if self.firstInit then 
        self.goalTextContent = L('goal_first')
        self.firstInit = false
    else 
        self.goalTextContent = L('goal_next')
    end

    player:updateGoal()

    -- Play goal bgm
    musics['Goal']:play()
end 

function showNextGoal:update()
    if not musics['Goal']:isPlaying() then
		Gamestate.switch(game)
	end
end 

function showNextGoal:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Goal'])

    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 20)

    -- Draw panel
    love.graphics.draw(sprites['Panel'], VIRTUAL_WIDTH / 2 - sprites['Panel']:getWidth() / 2, 80)

    -- Draw next goal text
    local nextGoalText = love.graphics.newText(titleFontFor(uiFont), {COLOR_YELLOW, self.goalTextContent, COLOR_GREEN, L('goal_sep') .. '$' .. player.goal})
    if LANG == 'zh' then
        local w = nextGoalText:getWidth() * 2
        love.graphics.push()
        love.graphics.translate(math.floor((VIRTUAL_WIDTH - w) / 2), 92)
        love.graphics.scale(2, 2)
        love.graphics.draw(nextGoalText, 0, 0)
        love.graphics.pop()
    else
        love.graphics.draw(nextGoalText, math.floor((VIRTUAL_WIDTH - nextGoalText:getWidth()) / 2), 100)
    end
    push:finish()
end

function showMadeGoal:enter()
    -- Persist materials earned this level
    savePersistent()
    -- Init timer
    self.timer = 0.5
    -- Increase player level
    player.level = player.level + 1
    local realLevel = 0
    if player.level <= 10 then
        -- 1..10 关固定
        realLevel = player.level
    else
        -- 11 关起完全随机（3..10）；L11 是彩蛋关，权重 4%
        if math.random(100) <= 4 then
            realLevel = 11
        else
            realLevel = math.random(3, 10)
        end
    end
    player.realLevelStr = 'L' .. realLevel .. '_' .. math.random(1, 3)
    -- Init goal text
    self.goalTextContent = L('goal_made')
    -- Play goal bgm
    musics['MadeGoal']:play()
end 

function showMadeGoal:update(dt)
    if not musics['MadeGoal']:isPlaying() then
        self.timer = self.timer - dt
	end

    if self.timer <= 0 then
        Gamestate.switch(shop)
    end
end

function showMadeGoal:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Goal'])

    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 20)

    -- Draw panel
    love.graphics.draw(sprites['Panel'], VIRTUAL_WIDTH / 2 - sprites['Panel']:getWidth() / 2, 80)

    -- Draw made goal text
    local madeGoalText = love.graphics.newText(titleFontFor(uiFont), {COLOR_YELLOW, self.goalTextContent})
    if LANG == 'zh' then
        local w = madeGoalText:getWidth() * 2
        love.graphics.push()
        love.graphics.translate(math.floor((VIRTUAL_WIDTH - w) / 2), 100)
        love.graphics.scale(2, 2)
        love.graphics.draw(madeGoalText, 0, 0)
        love.graphics.pop()
    else
        love.graphics.draw(madeGoalText, math.floor((VIRTUAL_WIDTH - madeGoalText:getWidth()) / 2), 110)
    end
    push:finish()
end 

function shop:enter()
    saveRun()
    -- Init items and start pos
    self.items = {}
    self.itemsStartBottomPos = vector(30, 176)

    -- Init selector
    self.selectorInfo = {}
    self.selectorIndex = 1

    -- "Next shop 10% off" is consumed here
    self.discount = player.hasDiscount and 0.9 or 1.0
    player.hasDiscount = false

    -- 刷新价格：200 / 400 / 900，每次进店重置
    self.rerollCount = 0
    self.rerollPrices = { 200, 400, 900 }

    shop:rollSlots()

    -- Init shopkeeper's animation state
    self.shopkeeperAnimation = shopkeeperIdleAnimation

    -- Init dialogue text
    self.defaultDialogueTextContent = L('shopHint')
    self.dialogueTextContent = self.defaultDialogueTextContent

    -- Init finish shopping timer
    self.finishShoppingTimer = 1.5

    -- Init misc state
    self.isPlayerFinishShopping = false
    self.isPlayerBought = false
end

function shop:keypressed(key)
    if key == 'space' then
        -- Finish shopping
        self.isPlayerFinishShopping = true
    elseif key == 'j' or key == 'k' or key == 'return' or key == 'enter' then
        -- Buy prop
        local prop = self.items[self.selectorIndex]
        if prop  ~= nil and not self.isPlayerFinishShopping then
            if self:canAfford(prop) then
                self:buy(prop)
            else
                self.dialogueTextContent = L('shopPoor')
            end
        end
    elseif key == 'left' then
        self.selectorIndex = math.max(1, self.selectorIndex -1) 
    elseif key == 'right' then
        self.selectorIndex = math.min(self.selectorIndex + 1, #self.items)
    end
end

function shop.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        if button == 'back' then
            -- Finish shopping
            self.isPlayerFinishShopping = true
        elseif button == 'start' or button == 'a' or button == 'b' then
            -- Buy prop
            local prop = self.items[self.selectorIndex]
            if prop  ~= nil and not self.isPlayerFinishShopping then
                if self:canAfford(prop) then
                    self:buy(prop)
                else
                    self.dialogueTextContent = L('shopPoor')
                end
            end
        elseif button == 'dpleft' then
            self.selectorIndex = math.max(1, self.selectorIndex -1) 
        elseif button == 'dpright' then
            self.selectorIndex = math.min(self.selectorIndex + 1, #self.items)
        end
    end
end

function shop:nextLevelTags()
    local lv = levels[player.realLevelStr]
    if not lv then return '' end
    local has = {}
    for _, e in ipairs(lv.entities) do has[e.type] = true end
    local t = {}
    if has['Shopkeeper'] then t[#t + 1] = L('tag_boss') end
    if has['Diamond'] then t[#t + 1] = L('tag_gem') end
    if has['TNT'] then t[#t + 1] = L('tag_tnt') end
    if has['Mole'] or has['MoleWithDiamond'] then t[#t + 1] = L('tag_mole') end
    if has['IOU'] then t[#t + 1] = L('tag_iou') end
    if has['IronOre'] then t[#t + 1] = L('tag_iron') end
    if has['CopperOre'] then t[#t + 1] = L('tag_copper') end
    if has['Coal'] then t[#t + 1] = L('tag_coal') end
    if has['Bone'] or has['Skull'] then t[#t + 1] = L('tag_bone') end
    return table.concat(t, ' ')
end

-- 重掷前 4 格商品，第 5 格永久留给「刷新」
function shop:rollSlots()
    self.items = {}
    self.selectorInfo = {}
    self.selectorIndex = 1

    local pool = {}
    for i, p in ipairs(props) do
        -- 勘探器是一次性永久升级，买过就不再上架
        if not (p == 'Scanner' and player.hasScanner) then
            pool[#pool + 1] = p
        end
    end
    for i = #pool, 2, -1 do
        local j = math.random(i)
        pool[i], pool[j] = pool[j], pool[i]
    end

    local slots = math.min(SHOP_SLOTS - 1, #pool)
    for slot = 1, slots do
        local prop = pool[slot]
        local cfg = propsConfig[prop]
        cfg.pos = self.itemsStartBottomPos + vector((slot - 1) * SHOP_ITEM_PADDING, 0)
        if cfg.cost then
            cfg.priceKind = cfg.cost.kind
            cfg.price = cfg.cost.amount
        else
            cfg.priceKind = 'money'
            cfg.price = math.max(1, math.floor(cfg.getPrice(player.level) * (self.discount or 1)))
        end
        -- 12 件商品足够多，货架不再随机留空
        self.selectorInfo[#self.selectorInfo + 1] = prop
        self.items[#self.items + 1] = prop
    end

    -- 第 5 格：刷新
    local rc = propsConfig['Reroll']
    rc.pos = self.itemsStartBottomPos + vector((SHOP_SLOTS - 1) * SHOP_ITEM_PADDING, 0)
    rc.priceKind = 'money'
    rc.soldOut = self.rerollCount >= #self.rerollPrices
    rc.price = rc.soldOut and 0 or self.rerollPrices[self.rerollCount + 1]
    self.selectorInfo[#self.selectorInfo + 1] = 'Reroll'
    self.items[#self.items + 1] = 'Reroll'
end

function shop:canAfford(prop)
    local cfg = propsConfig[prop]
    if cfg.priceKind == 'money' then
        return player.money >= cfg.price
    end
    return (player.materials[cfg.priceKind] or 0) >= cfg.price
end

function shop:buy(prop)
    if prop == 'Reroll' and self.rerollCount >= #self.rerollPrices then
        self.dialogueTextContent = L('rerollMax')
        return false
    end
    if not self:canAfford(prop) then
        return false
    end
    local cfg = propsConfig[prop]
    if cfg.priceKind == 'money' then
        player.money = player.money - cfg.price
        player.money4View = player.money4View - cfg.price
    else
        player.materials[cfg.priceKind] = player.materials[cfg.priceKind] - cfg.price
        savePersistent()
    end
    if prop == 'Reroll' then
        self.rerollCount = self.rerollCount + 1
        self.isPlayerBought = true
        if sounds['Money']:isPlaying() then sounds['Money']:stop() end
        sounds['Money']:play()
        shop:rollSlots()
        return true
    end

    cfg.effect(player)
    table.remove(self.items, self.selectorIndex)
    table.remove(self.selectorInfo, self.selectorIndex)
    self.selectorIndex = 1
    self.isPlayerBought = true
    if sounds['Money']:isPlaying() then
        sounds['Money']:stop()
    end
    sounds['Money']:play()
end

function shop:update(dt)
    self.shopkeeperAnimation:update(dt)

    local buyable = 0
    for _, it in ipairs(self.items) do
        if not (it == 'Reroll' and propsConfig['Reroll'].soldOut) then
            buyable = buyable + 1
        end
    end
    if buyable <= 0 then
        self.isPlayerFinishShopping = true
    end

    if self.isPlayerFinishShopping then
        if not self.isPlayerBought then
            self.dialogueTextContent = L('shopSad')
            self.shopkeeperAnimation = shopkeeperSadAnimation
        else
            self.dialogueTextContent = L('shopThanks')
        end
        -- Start timer
        self.finishShoppingTimer = self.finishShoppingTimer - dt

        -- Times up, then switch to ShowNextGoal state.
        if self.finishShoppingTimer <= 0 then
            Gamestate.switch(showNextGoal)
        end
    end 
end 

function shop:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Shop'])

    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 5)

    -- Scanner: show which level comes next
    if player.hasScanner then
        local hint = love.graphics.newText(uiFontFor(gameFont), {COLOR_YELLOW,
            L('next') .. player.realLevelStr .. '  ', {1, 1, 1}, self:nextLevelTags()})
        love.graphics.draw(hint, 25, 54)
    end

    -- Draw dialogue bubble and texts
    love.graphics.draw(sprites['DialogueBubble'], 25, 70)
    local dialogueText = love.graphics.newText(uiFontFor(gameFont), {COLOR_BLACK, self.dialogueTextContent})
    love.graphics.draw(dialogueText, 30, 75)

    -- Draw Shopkeeper
    love.graphics.draw(shopkeeperSheet, shopkeeperQuads[self.shopkeeperAnimation:getCurrentFrame()], 220, 100)

    -- Draw Table
    love.graphics.draw(sprites['Table'], 7, 176)

    -- Draw shop items
    for itemIndex, item in ipairs(self.items) do 
        love.graphics.draw(sprites[item], propsConfig[item].pos.x, propsConfig[item].pos.y, 0, 1, 1, sprites[item]:getWidth() / 2, sprites[item]:getHeight())
        local cfg = propsConfig[item]
        local priceStr
        if cfg.soldOut then
            priceStr = '--'
        elseif cfg.priceKind == 'money' then
            priceStr = '$' .. cfg.price
        else
            local short = ({ iron = 'Fe', copper = 'Cu', coal = 'C' })[cfg.priceKind]
            priceStr = cfg.price .. (short or cfg.priceKind)
        end
        local itemPriceText = love.graphics.newText(gameFont, {COLOR_GREEN, priceStr})
        love.graphics.draw(itemPriceText, tointeger(propsConfig[item].pos.x - sprites[item]:getWidth() / 2), propsConfig[item].pos.y + 3)
    end

    -- Draw selector and description
    if self.selectorInfo[self.selectorIndex] ~= nil and not self.isPlayerFinishShopping then
        local prop = propsConfig[self.selectorInfo[self.selectorIndex]]
        love.graphics.draw(sprites['Selector'], prop.pos.x, 130, 0, 1, 1, sprites['Selector']:getWidth() / 2, sprites['Selector']:getHeight())
        local propDescriptionText = love.graphics.newText(uiFontFor(infoFont), {COLOR_YELLOW, prop.descKey and L(prop.descKey) or prop.description})
        love.graphics.draw(propDescriptionText, 25, 190)
    end
    push:finish()
end

function game:enter()
    -- Init entities
    self.entities = {}
    
    -- Init timers
    self.timer = 61 + (player.extraTime or 0)

    -- Init hook
    hook = Hook()

    -- Reset player animation
    player.currentAnimation = playerIdleAnimation

    -- Sync player state
    player:syncView()

    -- Load level
    levels.loadLevel(player.realLevelStr, self.entities)

    -- Init misc
    self.isShowBonus = false
    self.isShowStrength = false
    self.showBonusTimer = 1
    self.showStrengthTimer = 1
end

function game:leave()
    player:reset()
end 

function game:keypressed(key)
    if key == 'down' or key == 'j' or key == 'k' then
        if not hook.isShowBonus and not hook.isGrabing then
            hook.isGrabing = true
            sounds['GrabStart']:play()
        end
    elseif key == 'f' then
        -- 冷冻箱：冻结场上所有会跑的物件
        if (player.freezeCharges or 0) > 0 then
            player.freezeCharges = player.freezeCharges - 1
            for _, e in ipairs(self.entities) do
                if entityConfig[e.type] and entityConfig[e.type].type == 'MoveAround' then
                    e.frozenTimer = 6
                end
            end
            sounds['High']:play()
        end
    elseif key == 'up' or key == 'u' or key == 'i' then
        player:tryUseDynamite()
    elseif key == 'space' then
        if player:reachGoal()  then
            Gamestate.switch(showMadeGoal)
        elseif DEBUG_MODE then
            Gamestate.switch(gameOver)
        end
    -- Cheat
    elseif DEBUG_MODE then
        if key == 'v' then
            player.money4View = player.goal
            player.money = player.goal
        elseif key == '1' then
            player:addDynamite()
        elseif key == '2' then
            player.hasStrengthDrink = not player.hasStrengthDrink
        elseif key == '3' then
            player.hasLuckyClover = not player.hasLuckyClover
        elseif key == '4' then
            player.hasRockCollectorsBook = not player.hasRockCollectorsBook
        elseif key == '5' then
            player.hasGemPolish = not player.hasGemPolish
        elseif key == 'c' then
            persistentData.highScore = 0
            persistentData.highLevel = 1
            love.filesystem.remove("savedata.txt")
        end
    end
end

function game.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        if button == 'dpdown' or button == 'a' or button == 'b' then
            if not hook.isShowBonus and not hook.isGrabing then
                hook.isGrabing = true
                sounds['GrabStart']:play()
            end
        elseif button == 'dpup' or button == 'x' or button == 'y' then
            player:tryUseDynamite()
        elseif button == 'back' then
            if player:reachGoal()  then
                Gamestate.switch(showMadeGoal)
            end
        end
    end
end

function game:update(dt)
    -- Update player
    player:update(dt)

    -- Update hook
    hook:update(dt)

    -- Update entities
    for entityIndex, entity in ipairs(self.entities) do
        entity:update(dt)
    end 

    -- Update timer
    self.timer = self.timer - dt
    if self.timer <= 0 then
        self.timer = 0
        -- Times up, if player doesn't reach goal, then game over.
        -- Otherwise player reaches goal, switch to ShowMadeGoal state.
        if player:reachGoal() then
            Gamestate.switch(showMadeGoal)
        else
            Gamestate.switch(gameOver)
        end
    end

    if self.isShowBonus then
        self.showBonusTimer = self.showBonusTimer - dt
        if self.showBonusTimer <= 0 then
            self.showBonusTimer = 1
            self.isShowBonus = false
        end
    end

    if self.isShowStrength then
        player.currentAnimation = playerStrengthenAnimation
        self.showStrengthTimer = self.showStrengthTimer - dt
        if self.showStrengthTimer <= 0 then
            self.showStrengthTimer = 1
            self.isShowStrength = false
            player.currentAnimation = playerIdleAnimation
        end
    end
end

function game:draw()
    push:start()
    -- Draw BGs
    love.graphics.draw(backgrounds['LevelCommonTop'])
    love.graphics.draw(backgrounds[levels[player.realLevelStr].type], 0, 40)

    -- Draw UI texts
    if LANG == 'zh' then
        local hud1 = love.graphics.newText(zhFont, {
            COLOR_DEEP_ORANGE, L('money'), COLOR_GREEN, ' $' .. player.money4View,
            COLOR_DEEP_ORANGE, '   ' .. L('goal'), COLOR_GREEN, ' $' .. player.goal})
        love.graphics.draw(hud1, 5, 2)
        local hud2 = love.graphics.newText(zhFont, {
            COLOR_DEEP_ORANGE, L('iron'), COLOR_GREEN, ' ' .. tostring(player.materials.iron),
            COLOR_DEEP_ORANGE, ' ' .. L('copper'), COLOR_GREEN, ' ' .. tostring(player.materials.copper),
            COLOR_DEEP_ORANGE, ' ' .. L('coal'), COLOR_GREEN, ' ' .. tostring(player.materials.coal),
            (player.freezeCharges or 0) > 0 and COLOR_DEEP_ORANGE or COLOR_GREEN,
            (player.freezeCharges or 0) > 0 and ('  ' .. L('hud_freeze') .. ' ' .. tostring(player.freezeCharges)) or ''})
        love.graphics.draw(hud2, 5, 16)
        local timeText = love.graphics.newText(zhFont, {COLOR_DEEP_ORANGE, L('time'), COLOR_ORANGE, tointeger(self.timer)})
        love.graphics.draw(timeText, 252, 2)
        local levelText = love.graphics.newText(zhFont, {COLOR_DEEP_ORANGE, L('level'), COLOR_ORANGE, player.level})
        love.graphics.draw(levelText, 252, 16)
    else
        local moneyText = love.graphics.newText(gameFont, {COLOR_DEEP_ORANGE, L('money'), COLOR_GREEN, ' $' .. player.money4View})
        love.graphics.draw(moneyText, 5, 5)
        local goalText = love.graphics.newText(gameFont, {COLOR_DEEP_ORANGE, L('goal'), COLOR_GREEN, ' $' .. player.goal})
        love.graphics.draw(goalText, 11, 15)
        local matText = love.graphics.newText(gameFont, {
            COLOR_DEEP_ORANGE, L('iron'), COLOR_GREEN, ' ' .. tostring(player.materials.iron),
            COLOR_DEEP_ORANGE, '  ' .. L('copper'), COLOR_GREEN, ' ' .. tostring(player.materials.copper),
            COLOR_DEEP_ORANGE, '  ' .. L('coal'), COLOR_GREEN, ' ' .. tostring(player.materials.coal)})
        love.graphics.draw(matText, 5, 25)
        local timeText = love.graphics.newText(gameFont, {COLOR_DEEP_ORANGE, L('time'), COLOR_ORANGE, tointeger(self.timer)})
        love.graphics.draw(timeText, 260, 15)
        local levelText = love.graphics.newText(gameFont, {COLOR_DEEP_ORANGE, L('level'), COLOR_ORANGE, player.level})
        love.graphics.draw(levelText, 250, 25)
    end
    if player:reachGoal() then
        local reachGoalTipText = love.graphics.newText(uiFontFor(gameFont), {COLOR_ORANGE, L('skip')})
        love.graphics.draw(reachGoalTipText, LANG == 'zh' and 190 or 200, LANG == 'zh' and 2 or 5)
    end
    if self.isShowBonus then
        local bonusText = love.graphics.newText(gameFontBig, {COLOR_GREEN, '$' .. player.currentBonus})
        love.graphics.draw(bonusText, 90, 18)
    end
    if self.isShowStrength then
        love.graphics.draw(sprites['Strength!'], 80, 10)
    end
    -- Render player
    player:render()

    -- Render entities
    for entityIndex, entity in ipairs(self.entities) do
        entity:render()
    end 

    -- Render dynamites
    if player.dynamiteCount >= 1 then
        for i = 1, player.dynamiteCount do
            love.graphics.draw(sprites['DynamiteUI'], propsConfig['Dynamite'].uiPos[i].x, propsConfig['Dynamite'].uiPos[i].y)
        end
    end

    -- Render hook
    hook:render()
    push:finish()
end

function gameOver:enter()
    clearRun()
    -- Init game over text
    self.gameOverTextContent = "You didn't reach the goal!"
end 

function gameOver:keypressed(key)
    if player.money > persistentData.highScore then
        persistentData.highScore = player.money
        persistentData.highLevel = player.level
        serialized = lume.serialize(persistentData)
        love.filesystem.write("savedata.txt", serialized)
        Gamestate.switch(showNewHighScore)
    else
        Gamestate.switch(menu)
    end
end

function gameOver.gamepadpressed(self, joystick, button)
    if joystick == gamepad.joystick then
        if player.money > persistentData.highScore then
            persistentData.highScore = player.money
            persistentData.highLevel = player.level
            serialized = lume.serialize(persistentData)
            love.filesystem.write("savedata.txt", serialized)
            Gamestate.switch(showNewHighScore)
        else
            Gamestate.switch(menu)
        end
    end
end

function gameOver:draw()
    push:start()
    -- Draw BG
    love.graphics.draw(backgrounds['Goal'])

    -- Draw title
    love.graphics.draw(sprites['Title'], VIRTUAL_WIDTH / 2 - sprites['Title']:getWidth() / 2, 20)

    -- Draw panel
    love.graphics.draw(sprites['Panel'], VIRTUAL_WIDTH / 2 - sprites['Panel']:getWidth() / 2, 80)

    -- Draw gameOver text
    local gameOverText = love.graphics.newText(uiFont, {COLOR_YELLOW, self.gameOverTextContent})
    love.graphics.draw(gameOverText, 50, 130)
    push:finish()
end 