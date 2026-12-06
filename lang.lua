-- 极简 i18n 层：LANG 在 conf.lua 里切换 'zh' / 'en'
LANG = LANG or 'zh'

local S = {
    en = {
        money = 'Money', goal = 'Goal', time = 'Time: ', level = 'Level: ',
        iron = 'Fe', copper = 'Cu', coal = 'C',
        next = 'Next: ',
        skip = 'SPACE to skip',
        menu_start = 'Start Game',
        menu_diff = 'Difficulty: ',
        menu_score = 'High Score',
        menu_continue = 'Continue',
        menu_level = 'Lv.',
        menu_lang = 'Language: ',
        lang_name = 'English',
        goal_first = 'Your First Goal is',
        goal_next = 'Your Next Goal is',
        goal_made = 'You made it to\nthe next Level!',
        goal_sep = '\n\n',
        shopHint = 'Left / Right to select.\nEnter to buy, SPACE to leave.',
        shopThanks = 'Thank you for your patronage!\nGood luck!',
        shopSad = '  :(',
        shopPoor = "You don't seem to have enough\n:(",
        desc_FlipLoss = 'Turn a loss into a gain. Next level,\nIOU notes are worth their face value\ninstead of costing you money.',
        desc_LuckyClover = 'Lucky Clover. Grab bags give more money\nand trigger their bonus effect more often\non the next level.',
        desc_Midas = 'Midas touch. Rocks are worth TEN times as\nmuch AND weigh half as much on the\nnext level. Only good for one level.',
        desc_GemPolish = 'Gem Polish. Diamonds and gem-moles are\nworth TWICE as much on the next level.\nOnly good for one level.',
        desc_CrystalBone = 'Crystal Bone. Bones and skulls are worth\n90 TIMES as much on the next level -\n$540 and $990 each.',
        tag_bone = 'BONE',
        desc_Dynamite = 'A stick of dynamite. Press UP while\nreeling something in to blow it up\nand get your hook back fast.',
        desc_Clock = 'Pocket watch. You get 10 extra seconds\non the timer of the next level.\nOnly good for one level.',
        desc_StableDynamite = 'Stabilized dynamite. On the next level\nTNT barrels will NOT explode - you can\ngrab them safely and clear the way.',
        desc_DynamiteCoal = 'Make a stick of dynamite out of coal.\n2 coal per stick.',
        desc_HookUpgrade = 'Reinforce the hook with iron.\nPERMANENT +0.1 strength (max +1.0).\nOnce maxed, iron buys +10 seconds.',
        desc_Discount = 'Bribe the shopkeeper with copper.\nEvery item in the NEXT shop is\n10% cheaper.',
        desc_Freezer = 'Freezer. Freezes every moving mole in the\ncurrent level for 6 seconds -\npress F to use it.',
        desc_Scanner = 'Surveyor kit. Bought ONCE and kept\nforever: the shop then shows which\nlevel comes next and what is in it.',
        desc_Reroll = 'Reroll the shelf. Redraws the other\nfour slots. 200 / 400 / 900,\nthree times per shop.',
        rerollMax = 'No rerolls left this shop.',
        tag_boss = 'BOSS', tag_gem = 'GEM', tag_tnt = 'TNT', tag_mole = 'MOLE', tag_iou = 'IOU',
        tag_iron = 'Fe', tag_copper = 'Cu', tag_coal = 'C',
    },
    zh = {
        money = '金钱', goal = '目标', time = '时间 ', level = '关卡 ',
        iron = '铁', copper = '铜', coal = '煤',
        next = '下关 ',
        skip = '按空格跳过',
        menu_start = '开始游戏',
        menu_diff = '难度：',
        menu_score = '最高分',
        menu_continue = '继续游戏',
        menu_level = '第',
        menu_lang = '语言：',
        lang_name = '中文',
        goal_first = '你的第一个目标是',
        goal_next = '你的下一个目标是',
        goal_made = '过关了！\n进入下一关',
        goal_sep = '\n',
        shopHint = '左右键选择，回车购买\n空格结束购物',
        shopThanks = '谢谢惠顾！\n祝你好运！',
        shopSad = '  :(',
        shopPoor = '你的钱不够\n:(',
        desc_FlipLoss = '反亏为盈\n本关欠条按面值变成收益\n而不是扣你的钱',
        desc_LuckyClover = '四叶草\n袋子金额 ×1.5\n附赠效果也更常触发',
        desc_Midas = '点石成金\n本关石头价值 ×10\n而且石头重量减半',
        desc_GemPolish = '钻石抛光\n本关钻石和带钻鼹鼠价值 ×2\n只持续一关',
        desc_CrystalBone = '水晶骨\n本关骨头和头骨价值 ×90\n（540 和 990）',
        tag_bone = '骨',
        desc_Dynamite = '炸弹\n钩住东西时按上键引爆\n钩爪立刻空手收回',
        desc_Clock = '怀表\n本关计时 +10 秒\n只持续一关',
        desc_StableDynamite = '稳定炸弹\n本关炸弹桶不会爆炸\n可以安全清路',
        desc_DynamiteCoal = '煤炭炸弹\n2 个煤换 1 根炸弹',
        desc_HookUpgrade = '钩爪强化\n永久 +0.1 拉力（上限 +1.0）\n满级后改为每块铁 +10 秒',
        desc_Discount = '九折卡\n下次商店全场 9 折',
        desc_Freezer = '冷冻箱\n本关按 F 冻结所有鼹鼠 6 秒\n用 1 块铜换',
        desc_Scanner = '勘探器\n买一次永久有效\n显示下一关是哪张图',
        desc_Reroll = '刷新货架\n重掷其余 4 格商品\n200 / 400 / 900，最多 3 次',
        rerollMax = '这轮刷新次数用完了',
        tag_boss = '老板', tag_gem = '钻', tag_tnt = '桶', tag_mole = '鼠', tag_iou = '欠条',
        tag_iron = '铁', tag_copper = '铜', tag_coal = '煤',
    },
}

function L(key)
    local t = S[LANG] or S.en
    return t[key] or S.en[key] or key
end

function toggleLanguage()
    LANG = (LANG == 'zh') and 'en' or 'zh'
end

-- 中文用点阵字体，英文沿用原字体
function uiFontFor(latinFont)
    if LANG == 'zh' then return zhFont or latinFont end
    return latinFont
end

-- 目标页用大号中文（24px = 12px 点阵的 2 倍，缩放干净）
function titleFontFor(latinFont)
    if LANG == 'zh' then return zhFontBig or zhFont or latinFont end
    return latinFont
end
