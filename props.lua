propsConfig = {
    -- ===== 用钱买的 =====
    ['FlipLoss'] = {
        ['descKey'] = 'desc_FlipLoss',
        effect = function(player) player.hasFlipLoss = true end,
        getPrice = function(level) return math.random(60) + 30 + level * 3 end,
    },
    ['LuckyClover'] = {
        ['descKey'] = 'desc_LuckyClover',
        effect = function(player) player.hasLuckyClover = true end,
        getPrice = function(level) return math.random(level * 50) + 1 + level * 2 end,
    },
    ['Midas'] = {
        ['descKey'] = 'desc_Midas',
        effect = function(player) player.hasMidas = true end,
        getPrice = function(level) return math.random(80) + 60 + level * 5 end,
    },
    ['Dynamite'] = {
        ['descKey'] = 'desc_Dynamite',
        effect = function(player) player:addDynamite() end,
        getPrice = function(level) return math.random(300) + 1 + level * 2 end,
        -- HUD 上炸药数量图标的位置（最多 12 个）
        ['uiPos'] = {
            { x = 195, y = 22 }, { x = 200, y = 22 }, { x = 205, y = 22 },
            { x = 210, y = 22 }, { x = 215, y = 22 }, { x = 220, y = 22 },
            { x = 195, y = 12 }, { x = 200, y = 12 }, { x = 205, y = 12 },
            { x = 210, y = 12 }, { x = 215, y = 12 }, { x = 220, y = 12 },
        },
    },
    ['Clock'] = {
        ['descKey'] = 'desc_Clock',
        effect = function(player) player.extraTime = 10 end,
        getPrice = function(level) return math.random(120) + 60 + level * 8 end,
    },
    ['StableDynamite'] = {
        ['descKey'] = 'desc_StableDynamite',
        effect = function(player) player.hasStableDynamite = true end,
        getPrice = function(level) return math.random(100) + 150 + level * 8 end,
    },
    ['CrystalBone'] = {
        ['descKey'] = 'desc_CrystalBone',
        effect = function(player) player.hasCrystalBone = true end,
        getPrice = function(level) return math.random(200) + 800 + level * 30 end,
    },
    ['GemPolish'] = {
        ['descKey'] = 'desc_GemPolish',
        effect = function(player) player.hasGemPolish = true end,
        getPrice = function(level) return math.random(level * 100) + 201 end,
    },
    ['Scanner'] = {
        ['descKey'] = 'desc_Scanner',
        effect = function(player) player.hasScanner = true end,
        getPrice = function(level) return math.random(200) + 500 + level * 10 end,
    },

    -- ===== 用材料换的 =====
    ['DynamiteCoal'] = {
        ['descKey'] = 'desc_DynamiteCoal',
        effect = function(player) player:addDynamite() end,
        ['cost'] = { kind = 'coal', amount = 2 },
    },
    ['HookUpgrade'] = {
        ['descKey'] = 'desc_HookUpgrade',
        effect = function(player) player:upgradeHook() end,
        ['cost'] = { kind = 'iron', amount = 1 },
    },
    ['Freezer'] = {
        ['description'] = L('desc_Freezer'),
        effect = function(player) player.freezeCharges = (player.freezeCharges or 0) + 1 end,
        ['cost'] = { kind = 'copper', amount = 1 },
    },
    ['Discount'] = {
        ['descKey'] = 'desc_Discount',
        effect = function(player) player.hasDiscount = true end,
        ['cost'] = { kind = 'copper', amount = 1 },
    },

    -- 第 5 格固定服务（不在 props 池里，不会随机上架）
    ['Reroll'] = {
        ['descKey'] = 'desc_Reroll',
        effect = function(player) end,
        getPrice = function(level) return 200 end,
    },
}

props = {
    'FlipLoss', 'LuckyClover', 'Midas', 'Dynamite', 'Clock', 'StableDynamite',
    'DynamiteCoal', 'HookUpgrade', 'Freezer', 'Discount', 'GemPolish', 'CrystalBone', 'Scanner',
}
