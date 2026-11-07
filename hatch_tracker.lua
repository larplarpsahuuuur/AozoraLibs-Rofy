--[[
    Larphub · Hatch Tracker HUD
    main.lua から loadstring で読み込むモジュール。
    return されるのは「ctx を受け取って hud を作る関数」。

    ctx に入れてもらうもの (main.lua 側で用意):
      Aozora, Acon, Window, tracker (= hatchTracker)
      RARITY_ORDER, RARITY_COLORS, rarityRank
      getRarityBucket, getHatchSpeed, getEggForecast, getSecretPity, getBestAffordableEgg
      formatNumber, setPetIcon, clearPetIcon, petIconReady, resetHatchTracker, notify
      isHatching(), hatchMode(), selectedEgg(), hatchCount()   -- 実行中に変わる値
]]
return function(ctx)
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local HttpService = game:GetService("HttpService")

    local Aozora, Acon, Window = ctx.Aozora, ctx.Acon, ctx.Window
    local hatchTracker = ctx.tracker
    local RARITY_ORDER, RARITY_COLORS, rarityRank = ctx.RARITY_ORDER, ctx.RARITY_COLORS, ctx.rarityRank
    local getRarityBucket, getHatchSpeed = ctx.getRarityBucket, ctx.getHatchSpeed
    local getEggForecast, getSecretPity = ctx.getEggForecast, ctx.getSecretPity
    local getBestAffordableEgg, formatNumber = ctx.getBestAffordableEgg, ctx.formatNumber
    local setPetIcon, clearPetIcon, petIconReady = ctx.setPetIcon, ctx.clearPetIcon, ctx.petIconReady
    local resetHatchTracker, notify = ctx.resetHatchTracker, ctx.notify

    local Theme, Fonts, Colors = Aozora.Theme, Aozora.Fonts, Aozora.Colors
    local W, PAD, HEADER = 300, 14, 44
    local INNER = W - PAD * 2
    local TILE, PER_ROW, MAX_TILES = 40, 6, 12
    local GAP = (INNER - PER_ROW * TILE) / (PER_ROW - 1)
    local TX = 64 + 12 -- 最新ハッチの文字の左端
    local SAVE_FOLDER, SAVE_FILE = "Larphub", "Larphub/hatch_tracker.json"
    local WHITE = Color3.new(1, 1, 1)
    local SHORT = { Common = "common", Rare = "rare", Epic = "epic", Legendary = "leg", Mythical = "myth", Godly = "godly", Secret = "secret" }

    local hud = {}
    local conns = {}
    local destroyed = false

    -- ---- helpers ------------------------------------------------------------
    -- アニメーション速度は Aozora の UI 設定 (AnimScale) に合わせる
    local function animScale()
        return (Aozora and tonumber(Aozora.AnimScale)) or 1
    end

    local function damp(a, b, speed, dt)
        local s = animScale()
        if s <= 0 then return b end
        return a + (b - a) * (1 - math.exp(-(speed / s) * dt))
    end

    local function tween(obj, props, t, style)
        t = (t or 0.3) * animScale()
        if t <= 0 then
            for k, v in pairs(props) do obj[k] = v end
            return
        end
        TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), props):Play()
    end

    local function new(class, props)
        local o = Instance.new(class)
        local parent = nil
        for k, v in pairs(props or {}) do
            if k == "Parent" then parent = v else o[k] = v end
        end
        if parent then o.Parent = parent end
        return o
    end

    local function corner(p, r)
        return new("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r or 8), Parent = p })
    end

    local function stroke(p, color, transparency)
        return new("UIStroke", {
            Color = color or Theme.Stroke, Transparency = transparency or 0, Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p,
        })
    end

    local function padding(p, l, r)
        return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r), Parent = p })
    end

    local function hlist(p, gap)
        return new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, gap or 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = p,
        })
    end

    local function label(props)
        local o = new("TextLabel", {
            BackgroundTransparency = 1, FontFace = Fonts.Medium, TextColor3 = Theme.Text, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
        })
        for k, v in pairs(props) do
            if k ~= "Parent" then o[k] = v end
        end
        o.Parent = props.Parent
        return o
    end

    local function pillLabel(props)
        local o = label(props)
        o.Size = UDim2.fromOffset(0, 18)
        o.AutomaticSize = Enum.AutomaticSize.X
        o.TextTruncate = Enum.TextTruncate.None
        o.FontFace = Fonts.Bold
        o.TextSize = 10
        o.BackgroundTransparency = 0.84
        corner(o, UDim.new(1, 0))
        padding(o, 8, 8)
        return o
    end

    local function glyph(parent, name, size, color, props)
        local img = new("ImageLabel", {
            BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), ScaleType = Enum.ScaleType.Fit,
            ImageColor3 = color or Theme.Muted, Image = "",
        })
        pcall(function()
            local id = Acon and Acon:Get(name)
            if id then img.Image = id end
        end)
        for k, v in pairs(props or {}) do img[k] = v end
        img.Parent = parent
        return img
    end

    local function petHolder(parent, size)
        return new("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = parent,
        })
    end

    local function centered(extra)
        local t = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
        for k, v in pairs(extra or {}) do t[k] = v end
        return t
    end

    -- 同じ文字なら代入しない (毎フレーム書き換えても再計算が起きないように)
    local function setText(lbl, s)
        if lbl.Text ~= s then lbl.Text = s end
    end

    local function hex(c)
        return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end
    local MUTED = hex(Theme.Muted)

    local function esc(s)
        s = tostring(s or "")
        s = string.gsub(s, "&", "&amp;")
        s = string.gsub(s, "<", "&lt;")
        s = string.gsub(s, ">", "&gt;")
        return s
    end

    local function rarityColor(r)
        return RARITY_COLORS[getRarityBucket(r)] or Theme.Muted
    end

    local function fmtCount(n)
        n = tonumber(n) or 0
        if n < 1000 then return tostring(math.floor(n + 0.5)) end
        return formatNumber(n)
    end

    local function fmtClock(sec)
        sec = math.max(0, math.floor(sec))
        local h, m, s = math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60
        if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
        return string.format("%d:%02d", m, s)
    end

    local function fmtEta(sec)
        if not sec or sec ~= sec or sec >= math.huge then return "--" end
        sec = math.max(0, math.floor(sec))
        if sec < 60 then return string.format("~%ds", sec) end
        if sec < 3600 then return string.format("~%dm", math.floor(sec / 60)) end
        if sec < 86400 then return string.format("~%dh %dm", math.floor(sec / 3600), math.floor(sec % 3600 / 60)) end
        return string.format("~%dd", math.floor(sec / 86400))
    end

    local function fmtAgo(sec)
        sec = math.max(0, math.floor(sec))
        if sec < 2 then return "just now" end
        if sec < 60 then return sec .. "s ago" end
        if sec < 3600 then return math.floor(sec / 60) .. "m ago" end
        return math.floor(sec / 3600) .. "h ago"
    end

    local function isClick(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end

    local function isMove(i)
        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
    end

    local function viewport()
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(1280, 720)
    end

    local function defaultPos()
        return Vector2.new(16, math.max(60, math.floor(viewport().Y * 0.5 - 190)))
    end

    -- ---- state --------------------------------------------------------------
    local state = {
        want = true, ready = false, alpha = 0, scale = 1,
        collapsed = false, collapseAmt = 0, bodyH = 0,
        pos = defaultPos(), posTarget = defaultPos(), dragging = false, overButton = false,
        hero = nil, heroKey = nil, heroHoldUntil = 0, pending = nil,
        bestKey = nil, mode = nil, resetArmedUntil = 0,
        nums = { speed = 0, total = 0, spent = 0 },
        targets = { speed = 0, total = 0, spent = 0 },
        nextRefresh = 0, bestEggName = nil, bestEggAt = -10,
        hoverTile = nil, speciesCount = 0, petsTotal = 0,
    }

    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            local d = HttpService:JSONDecode(readfile(SAVE_FILE))
            if type(d) == "table" then
                if tonumber(d.x) and tonumber(d.y) then
                    state.posTarget = Vector2.new(tonumber(d.x), tonumber(d.y))
                    state.pos = state.posTarget
                end
                state.collapsed = d.collapsed == true
                state.collapseAmt = state.collapsed and 1 or 0
            end
        end
    end)

    local function save()
        if type(writefile) ~= "function" then return end
        pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(SAVE_FOLDER) then
                makefolder(SAVE_FOLDER)
            end
            writefile(SAVE_FILE, HttpService:JSONEncode({
                x = math.floor(state.posTarget.X), y = math.floor(state.posTarget.Y), collapsed = state.collapsed,
            }))
        end)
    end

    -- ---- panel --------------------------------------------------------------
    -- holder: 位置と大きさ / fader: フェード中だけ使う CanvasGroup / panel: 見た目
    -- (止まっている時は CanvasGroup の外に出して、文字と 3D アイコンをくっきりさせる)
    local holder = new("Frame", {
        Name = "LarphubHatchTracker", Size = UDim2.fromOffset(W, HEADER), BackgroundTransparency = 1,
        Position = UDim2.fromOffset(state.pos.X, state.pos.Y), Visible = false, ZIndex = 0, Parent = Window.Gui,
    })
    local uiScale = new("UIScale", { Parent = holder })
    local fader = new("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = holder,
    })
    local panel = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.04,
        Active = true, ClipsDescendants = true, Parent = fader,
    })
    corner(panel, 18)
    local panelStroke = stroke(panel, WHITE, 0.9)
    new("UIGradient", { Color = ColorSequence.new(WHITE, Color3.fromRGB(226, 226, 232)), Rotation = 90, Parent = panel })

    -- ---- header -------------------------------------------------------------
    local header = new("Frame", { Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Parent = panel })
    local badge = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, PAD, 0.5, 0), Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Colors.orange, Parent = header,
    })
    corner(badge, 8)
    new("UIGradient", { Color = ColorSequence.new(WHITE, Color3.fromRGB(214, 214, 214)), Rotation = 90, Parent = badge })
    glyph(badge, "egg", 15, WHITE, centered())

    local TITLE_X = PAD + 36
    local title = label({
        Position = UDim2.fromOffset(TITLE_X, 0), Size = UDim2.new(1, -(TITLE_X + 112), 1, 0),
        Text = "Hatch Tracker", FontFace = Fonts.Display, TextSize = 15, Parent = header,
    })
    local summary = label({
        Position = UDim2.fromOffset(TITLE_X, 0), Size = UDim2.new(1, -(TITLE_X + 112), 1, 0), RichText = true,
        FontFace = Fonts.Medium, TextSize = 12, TextTransparency = 1, Parent = header,
    })

    local cluster = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(PAD - 4), 0.5, 0), Size = UDim2.fromOffset(180, 26),
        BackgroundTransparency = 1, Parent = header,
    })
    local clusterList = hlist(cluster, 4)
    clusterList.HorizontalAlignment = Enum.HorizontalAlignment.Right

    -- 状態: live (ハッチ中) / idle / secret! (シークレットが出た)
    local pill = new("Frame", {
        Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Muted,
        BackgroundTransparency = 0.85, LayoutOrder = 1, Parent = cluster,
    })
    corner(pill, UDim.new(1, 0))
    padding(pill, 8, 9)
    hlist(pill, 5)
    local dot = new("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Theme.Muted, LayoutOrder = 1, Parent = pill })
    corner(dot, UDim.new(1, 0))
    local pillText = label({
        Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, TextTruncate = Enum.TextTruncate.None,
        Text = "idle", FontFace = Fonts.Bold, TextSize = 10, TextColor3 = Theme.Muted, LayoutOrder = 2, Parent = pill,
    })
    new("Frame", { Size = UDim2.fromOffset(2, 1), BackgroundTransparency = 1, LayoutOrder = 2, Parent = cluster })

    local function headerButton(iconName, order)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Theme.Surface3, BackgroundTransparency = 1,
            AutoButtonColor = false, Text = "", ClipsDescendants = true, LayoutOrder = order, Parent = cluster,
        })
        corner(b, 8)
        local g = glyph(b, iconName, 14, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
        local sc = new("UIScale", { Parent = b })
        b.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.88 }, 0.12) end)
        b.MouseButton1Up:Connect(function() tween(sc, { Scale = 1 }, 0.4, Enum.EasingStyle.Back) end)
        b.MouseLeave:Connect(function() tween(sc, { Scale = 1 }, 0.3) end)
        return b, g
    end

    -- リセット: 1 回目で「reset」に伸びて赤くなり、2.5 秒以内にもう一度押すと消える
    local resetBtn, resetGlyph = headerButton("rotate-ccw", 3)
    local resetText = label({
        Position = UDim2.fromOffset(23, 0), Size = UDim2.fromOffset(34, 24), Text = "reset", FontFace = Fonts.Bold,
        TextSize = 11, TextColor3 = Theme.Error, TextTransparency = 1, TextTruncate = Enum.TextTruncate.None, Parent = resetBtn,
    })
    local collapseBtn, collapseGlyph = headerButton("chevron-up", 4)

    local hoverReset, hoverCollapse = false, false
    local function paintButtons()
        local armed = os.clock() < state.resetArmedUntil
        state.overButton = hoverReset or hoverCollapse
        tween(resetBtn, {
            Size = UDim2.fromOffset(armed and 60 or 24, 24),
            BackgroundColor3 = armed and Theme.Error or Theme.Surface3,
            BackgroundTransparency = armed and 0.82 or (hoverReset and 0.4 or 1),
        }, 0.3)
        tween(resetGlyph, { ImageColor3 = armed and Theme.Error or (hoverReset and Theme.Text or Theme.Muted) }, 0.2)
        tween(resetText, { TextTransparency = armed and 0 or 1 }, 0.2)
        tween(collapseBtn, { BackgroundTransparency = hoverCollapse and 0.4 or 1 }, 0.2)
        tween(collapseGlyph, { ImageColor3 = hoverCollapse and Theme.Text or Theme.Muted }, 0.2)
    end

    resetBtn.MouseEnter:Connect(function()
        hoverReset = true
        paintButtons()
    end)
    resetBtn.MouseLeave:Connect(function()
        hoverReset = false
        paintButtons()
    end)
    collapseBtn.MouseEnter:Connect(function()
        hoverCollapse = true
        paintButtons()
    end)
    collapseBtn.MouseLeave:Connect(function()
        hoverCollapse = false
        paintButtons()
    end)

    resetBtn.MouseButton1Click:Connect(function()
        if os.clock() < state.resetArmedUntil then
            state.resetArmedUntil = 0
            resetHatchTracker()
            notify({ Title = "Hatch Tracker", Content = "Session stats cleared", Type = "Info", Duration = 2 })
        else
            state.resetArmedUntil = os.clock() + 2.5
        end
        paintButtons()
    end)

    collapseBtn.MouseButton1Click:Connect(function()
        state.collapsed = not state.collapsed
        save()
    end)

    local headerLine = new("Frame", {
        Position = UDim2.fromOffset(PAD, HEADER - 1), Size = UDim2.new(1, -PAD * 2, 0, 1),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = panel,
    })

    -- ---- body: 縦に並ぶセクション (出入りは高さが伸び縮みする) ----------------
    local body = new("Frame", {
        Position = UDim2.fromOffset(0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = panel,
    })

    local sections = {}
    -- clip: 伸び縮みの時にはみ出しを切る枠 / frame: 中身を置く所
    -- clip は中身より CLIP_M だけ大きくして、縁取りやバッジ、跳ねるアニメーションが端で切れないようにする
    local CLIP_M = 6
    local function section(height, gap, visible)
        local clip = new("Frame", {
            Position = UDim2.fromOffset(PAD - CLIP_M, 0), Size = UDim2.fromOffset(INNER + CLIP_M * 2, height + CLIP_M * 2),
            BackgroundTransparency = 1, ClipsDescendants = true, Parent = body,
        })
        local f = new("Frame", {
            Position = UDim2.fromOffset(CLIP_M, CLIP_M), Size = UDim2.fromOffset(INNER, height),
            BackgroundTransparency = 1, Parent = clip,
        })
        local s = {
            clip = clip, frame = f, height = height, gap = gap, want = visible ~= false,
            cur = visible ~= false and height or 0, gapCur = visible ~= false and gap or 0,
        }
        table.insert(sections, s)
        return s
    end

    -- 1. 最新ハッチ
    local hero = section(64, 12, true)
    local heroBox = new("Frame", { Size = UDim2.fromOffset(64, 64), BackgroundColor3 = Theme.Surface2, Parent = hero.frame })
    corner(heroBox, 16)
    local heroStroke = stroke(heroBox, Theme.Stroke, 0)
    local heroEgg = glyph(heroBox, "egg", 24, Theme.Muted, centered({ ImageTransparency = 0.45 }))
    local heroPet = petHolder(heroBox, 58)
    heroPet.Name = "HeroPet"
    local heroScale = new("UIScale", { Parent = heroPet })
    local shine = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Visible = false, ZIndex = 3, Parent = heroBox,
    })
    corner(shine, 16)
    local shineGrad = new("UIGradient", {
        Rotation = 20, Offset = Vector2.new(-1, 0), Parent = shine,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.55),
            NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
        }),
    })

    local heroName = label({
        Position = UDim2.fromOffset(TX, 3), Size = UDim2.new(1, -TX, 0, 22), FontFace = Fonts.Bold, TextSize = 17, Parent = hero.frame,
    })
    local chipRow = new("Frame", {
        Position = UDim2.fromOffset(TX, 27), Size = UDim2.new(1, -TX, 0, 18), BackgroundTransparency = 1, Parent = hero.frame,
    })
    hlist(chipRow, 6)
    local heroChip = pillLabel({ BackgroundColor3 = Theme.Muted, TextColor3 = Theme.Muted, LayoutOrder = 1, Parent = chipRow })
    local heroTags = label({
        Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, TextTruncate = Enum.TextTruncate.None,
        FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted, LayoutOrder = 2, Parent = chipRow,
    })
    local heroMeta = label({
        Position = UDim2.fromOffset(TX, 48), Size = UDim2.new(1, -TX, 0, 14), FontFace = Fonts.Regular,
        TextSize = 11, TextColor3 = Theme.Muted, Parent = hero.frame,
    })

    -- 2. セッションのドロップ (種類ごとのタイル + 個数)
    local drops = section(22 + TILE + 4, 12, false)
    local dropsTitle = label({
        Size = UDim2.new(0.62, 0, 0, 14), Text = "session drops", FontFace = Fonts.Medium, TextSize = 11,
        TextColor3 = Theme.Muted, Parent = drops.frame,
    })
    local dropsInfo = label({
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.38, 0, 0, 14),
        TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted,
        Parent = drops.frame,
    })
    local grid = new("Frame", {
        Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 1, -22), BackgroundTransparency = 1, Parent = drops.frame,
    })
    local tiles = {}

    local function makeTile(info)
        local col = rarityColor(info.Rarity)
        local t = { name = info.Name, count = 0, index = 1, want = true, bumpAt = 0 }
        t.frame = new("Frame", { Size = UDim2.fromOffset(TILE, TILE), BackgroundColor3 = Theme.Surface2:Lerp(col, 0.1), Parent = grid })
        corner(t.frame, 12)
        t.stroke = stroke(t.frame, col, 0.6)
        t.scale = new("UIScale", { Scale = 0.5, Parent = t.frame })
        t.egg = glyph(t.frame, "egg", 16, Theme.Muted, centered({ ImageTransparency = 0.5 }))
        t.pet = petHolder(t.frame, 34)
        t.badge = new("TextLabel", {
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 3, 1, 3), Size = UDim2.fromOffset(0, 14),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.05,
            FontFace = Fonts.Bold, TextSize = 9, TextColor3 = Theme.Text, Text = "0", ZIndex = 4, Parent = t.frame,
        })
        corner(t.badge, UDim.new(1, 0))
        padding(t.badge, 4, 4)
        stroke(t.badge, Theme.Stroke, 0)
        new("UISizeConstraint", { MinSize = Vector2.new(14, 14), Parent = t.badge })
        t.badgeScale = new("UIScale", { Parent = t.badge })

        local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = t.frame })
        hit.MouseEnter:Connect(function()
            state.hoverTile = t
            state.nextRefresh = 0
            tween(t.stroke, { Transparency = 0.1 }, 0.15)
        end)
        hit.MouseLeave:Connect(function()
            if state.hoverTile == t then state.hoverTile = nil end
            state.nextRefresh = 0
            tween(t.stroke, { Transparency = 0.6 }, 0.25)
        end)

        tween(t.scale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
        setPetIcon(t.pet, info.Name)
        return t
    end

    -- 3. 数字 (速度 / 合計 / 使ったコイン / 経過時間)
    local stats = section(48, 12, true)
    local CELL_GAP = 6
    local cellW = math.floor((INNER - CELL_GAP * 3) / 4)
    local statValue = {}
    for i, def in ipairs({ { "speed", "eggs/min" }, { "total", "hatched" }, { "spent", "spent" }, { "time", "session" } }) do
        local cell = new("Frame", {
            Position = UDim2.fromOffset((i - 1) * (cellW + CELL_GAP), 0), Size = UDim2.fromOffset(cellW, 48),
            BackgroundColor3 = Theme.Surface, Parent = stats.frame,
        })
        corner(cell, 12)
        statValue[def[1]] = label({
            Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -14, 0, 18), Text = "0",
            FontFace = Fonts.Bold, TextSize = 16, Parent = cell,
        })
        label({
            Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -12, 0, 12), Text = def[2],
            FontFace = Fonts.Medium, TextSize = 10, TextColor3 = Theme.Muted, Parent = cell,
        })
    end

    -- 4. 確率予測: 一番レアな通常ペットまでの進み具合 / シークレットの天井
    local function forecastRow(gap)
        local s = section(28, gap, false)
        local row = { s = s, value = 0, target = 0, color = nil }
        row.dot = new("Frame", { Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Theme.Muted, Parent = s.frame })
        corner(row.dot, UDim.new(1, 0))
        row.name = label({
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.6, -12, 0, 14), RichText = true,
            FontFace = Fonts.Medium, TextSize = 12, Parent = s.frame,
        })
        row.info = label({
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.4, 0, 0, 14),
            TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted,
            Parent = s.frame,
        })
        local bar = new("Frame", {
            Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.3, Parent = s.frame,
        })
        corner(bar, UDim.new(1, 0))
        row.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, Visible = false, Parent = bar })
        corner(row.fill, UDim.new(1, 0))
        new("UISizeConstraint", { MinSize = Vector2.new(6, 0), Parent = row.fill })
        return row
    end
    local chase = forecastRow(10)
    local secret = forecastRow(12)

    -- 5. レア度の内訳 (区切られたバー + 上位 4 つの数)
    local rarity = section(28, 12, false)
    local rTrack = new("Frame", { Size = UDim2.new(1, 0, 0, 6), BackgroundTransparency = 1, Parent = rarity.frame })
    local segs = {}
    for _, key in ipairs(RARITY_ORDER) do
        local f = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = RARITY_COLORS[key], BorderSizePixel = 0, Visible = false, Parent = rTrack })
        corner(f, UDim.new(1, 0))
        segs[key] = { frame = f, x = 0, w = 0, tx = 0, tw = 0 }
    end
    local legend = new("Frame", { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Parent = rarity.frame })
    hlist(legend, 10)
    local legendItems = {}
    for i, key in ipairs(RARITY_ORDER) do
        local item = new("Frame", {
            Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
            LayoutOrder = #RARITY_ORDER - i, Visible = false, Parent = legend,
        })
        hlist(item, 4)
        local d = new("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = RARITY_COLORS[key], LayoutOrder = 1, Parent = item })
        corner(d, UDim.new(1, 0))
        legendItems[key] = {
            frame = item,
            text = label({
                Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, TextTruncate = Enum.TextTruncate.None,
                RichText = true, FontFace = Fonts.Medium, TextSize = 10, LayoutOrder = 2, Parent = item,
            }),
        }
    end

    -- 6. ベスト (セッションで一番レアなペット)
    local best = section(28, 12, false)
    local bestBox = new("Frame", { Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Theme.Surface2, Parent = best.frame })
    corner(bestBox, 9)
    local bestStroke = stroke(bestBox, Theme.Stroke, 0.4)
    local bestIcon = glyph(bestBox, "trophy", 13, Theme.Muted, centered({ ImageTransparency = 0.4 }))
    local bestPet = petHolder(bestBox, 24)
    local bestName = label({
        Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -116, 0, 15), FontFace = Fonts.Medium, TextSize = 12, Parent = best.frame,
    })
    local bestMeta = label({
        Position = UDim2.fromOffset(38, 15), Size = UDim2.new(1, -116, 0, 13), FontFace = Fonts.Regular,
        TextSize = 10, TextColor3 = Theme.Muted, Text = "best pull", Parent = best.frame,
    })
    local bestChip = pillLabel({ BackgroundColor3 = Theme.Muted, TextColor3 = Theme.Muted, Parent = best.frame })
    bestChip.AnchorPoint = Vector2.new(1, 0.5)
    bestChip.Position = UDim2.new(1, 0, 0.5, 0)

    -- ---- hero ---------------------------------------------------------------
    local function heroEmpty()
        state.hero, state.heroKey, state.pending, state.heroHoldUntil = nil, nil, nil, 0
        clearPetIcon(heroPet)
        heroName.Text = "No hatches yet"
        heroChip.Text = "ready"
        heroTags.Text = ""
        heroMeta.Text = "turn on Auto Hatch (H) to start"
        tween(heroChip, { BackgroundColor3 = Theme.Muted, TextColor3 = Theme.Muted }, 0.3)
        tween(heroBox, { BackgroundColor3 = Theme.Surface2 }, 0.3)
        tween(heroStroke, { Color = Theme.Stroke, Transparency = 0 }, 0.3)
    end

    -- レアが出た時: パネルの縁がその色に光り、アイコンに光の筋が走る
    local function flash(col, strong)
        panelStroke.Color = col
        panelStroke.Transparency = strong and 0 or 0.3
        tween(panelStroke, { Color = WHITE, Transparency = 0.9 }, strong and 2.4 or 1.4)
        shine.Visible = true
        shineGrad.Offset = Vector2.new(-1, 0)
        tween(shineGrad, { Offset = Vector2.new(1, 0) }, 0.9, Enum.EasingStyle.Sine)
        task.delay(0.95 * animScale(), function()
            if not destroyed then shine.Visible = false end
        end)
    end

    local function showHero(p)
        local now = os.clock()
        local col = rarityColor(p.Rarity)
        local key = p.Name .. "|" .. tostring(p.Tier)
        local changed = state.heroKey ~= key
        state.hero = p
        state.heroKey = key
        -- レジェンダリー以上は少し長く見せる (すぐ次のペットに上書きされないように)
        state.heroHoldUntil = now + ((p.Rank or 0) >= rarityRank.Legendary and 2.5 or 0.9)

        if changed then
            setPetIcon(heroPet, p.Name, { Animated = true, Tier = p.Tier, Mutation = p.Mutation })
            heroScale.Scale = 0.55
            tween(heroScale, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
            heroName.TextTransparency = 1
            heroName.Position = UDim2.fromOffset(TX, 9)
            tween(heroName, { TextTransparency = 0, Position = UDim2.fromOffset(TX, 3) }, 0.45)
        else
            heroScale.Scale = 0.92
            tween(heroScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
        end

        setText(heroName, p.Name)
        heroChip.Text = string.lower(tostring(p.Rarity))
        tween(heroChip, { BackgroundColor3 = col, TextColor3 = col }, 0.3)
        local tags = {}
        if p.Tier and p.Tier ~= "Normal" then table.insert(tags, string.lower(tostring(p.Tier))) end
        if p.Mutation and p.Mutation ~= "Normal" and p.Mutation ~= "" then table.insert(tags, string.lower(tostring(p.Mutation))) end
        setText(heroTags, table.concat(tags, " · "))
        setText(heroMeta, string.format("%s egg · just now", tostring(p.Egg or "?")))
        tween(heroBox, { BackgroundColor3 = Theme.Surface2:Lerp(col, 0.14) }, 0.4)
        tween(heroStroke, { Color = col, Transparency = 0.55 }, 0.4)
    end

    -- ---- data -> UI (0.25 秒ごと) ---------------------------------------------
    local function syncTiles(now)
        local list = {}
        local petsTotal = 0
        for _, info in pairs(hatchTracker.species) do
            table.insert(list, info)
            petsTotal = petsTotal + info.Count
        end
        table.sort(list, function(a, b)
            if a.Rank ~= b.Rank then return a.Rank > b.Rank end
            if a.Count ~= b.Count then return a.Count > b.Count end
            return a.Name < b.Name
        end)

        local shownNames = {}
        for i, info in ipairs(list) do
            if i > MAX_TILES then break end
            local t = tiles[info.Name]
            if not t then
                t = makeTile(info)
                tiles[info.Name] = t
            end
            shownNames[info.Name] = true
            t.index = i
            if t.count ~= info.Count then
                local grew = t.count > 0
                t.count = info.Count
                setText(t.badge, fmtCount(info.Count))
                -- 増えた時に数字が軽く跳ねる (同じタイルは 1.2 秒に 1 回まで)
                if grew and now >= t.bumpAt then
                    t.bumpAt = now + 1.2
                    t.badgeScale.Scale = 1.2
                    tween(t.badgeScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
                end
            end
        end
        for name, t in pairs(tiles) do
            t.want = shownNames[name] == true
            t.egg.Visible = not petIconReady(t.pet)
        end

        state.speciesCount = #list
        state.petsTotal = petsTotal
        local rows = math.max(1, math.ceil(math.min(#list, MAX_TILES) / PER_ROW))
        drops.height = 22 + rows * TILE + (rows - 1) * GAP + 4
        drops.want = #list > 0
    end

    local function currentEgg(now)
        if ctx.isHatching() and hatchTracker.targetEgg then
            return hatchTracker.targetEgg
        end
        if ctx.hatchMode() == "Selected Egg" then
            return ctx.selectedEgg()
        end
        -- Auto Best で止まっている時は「次に孵化する卵」を出す (計算は 3 秒に 1 回)
        if now - state.bestEggAt > 3 then
            state.bestEggAt = now
            local ok, egg = pcall(getBestAffordableEgg, ctx.hatchCount())
            if ok and egg then state.bestEggName = egg.Name end
        end
        return state.bestEggName or hatchTracker.targetEgg or ctx.selectedEgg()
    end

    local function paintRowColor(row, fillColor, dotColor)
        if row.color ~= fillColor then
            row.color = fillColor
            tween(row.fill, { BackgroundColor3 = fillColor }, 0.4)
            tween(row.dot, { BackgroundColor3 = dotColor }, 0.4)
        end
    end

    local function refresh(now)
        local _, epm = getHatchSpeed()

        -- 状態のカプセル
        local mode = (now < (hatchTracker.secretAlertUntil or 0)) and "secret" or (ctx.isHatching() and "live" or "idle")
        if mode ~= state.mode then
            state.mode = mode
            local col = mode == "secret" and Colors.pink or (mode == "live" and Theme.Success or Theme.Muted)
            pillText.Text = mode == "secret" and "secret!" or mode
            tween(pill, { BackgroundColor3 = col }, 0.3)
            tween(pillText, { TextColor3 = col }, 0.3)
            tween(dot, { BackgroundColor3 = col }, 0.3)
        end

        -- 数字 (表示はフレームごとに目標へ近づける)
        state.targets.speed = epm
        state.targets.total = hatchTracker.totalHatched
        state.targets.spent = hatchTracker.totalCoinsSpent
        setText(statValue.time, hatchTracker.sessionStartTime and fmtClock(now - hatchTracker.sessionStartTime) or "0:00")

        -- 最新ハッチ
        local h = state.hero
        if h then
            setText(heroMeta, string.format("%s egg · %s", tostring(h.Egg or "?"), fmtAgo(now - h.Time)))
        end
        heroEgg.Visible = not petIconReady(heroPet)

        -- ドロップ
        syncTiles(now)
        local hov = state.hoverTile
        local sp = hov and hatchTracker.species[hov.name]
        if sp then
            setText(dropsTitle, sp.Name)
            dropsTitle.TextColor3 = Theme.Text
            local pct = state.petsTotal > 0 and sp.Count / state.petsTotal * 100 or 0
            setText(dropsInfo, string.format("×%s · %.1f%%", fmtCount(sp.Count), pct))
        else
            setText(dropsTitle, "session drops")
            dropsTitle.TextColor3 = Theme.Muted
            setText(dropsInfo, state.speciesCount == 1 and "1 species" or string.format("%d species", state.speciesCount))
        end

        -- 確率予測
        local egg = currentEgg(now)
        local fc = getEggForecast(egg)
        local c = fc and fc.Chase
        chase.s.want = c ~= nil
        if c then
            local streak = hatchTracker.eggStreak[egg] or 0
            local ratio = streak / c.Expected
            chase.target = math.min(ratio, 1)
            paintRowColor(chase, ratio >= 1 and Theme.Warning or rarityColor(c.Rarity), rarityColor(c.Rarity))
            setText(chase.name, string.format('%s <font color="%s">1 in %s</font>', esc(c.Name), MUTED, fmtCount(c.Expected)))
            if ratio >= 1 then
                setText(chase.info, string.format("%s · overdue", fmtCount(streak)))
            else
                local eta = epm > 0 and (c.Expected - streak) / epm * 60 or nil
                setText(chase.info, string.format("%s/%s · %s", fmtCount(streak), fmtCount(c.Expected), fmtEta(eta)))
            end
        end

        local s = fc and fc.Secret
        secret.s.want = s ~= nil
        if s then
            local pity = getSecretPity(egg)
            secret.target = pity or 0
            paintRowColor(secret, Colors.pink, RARITY_COLORS.Secret)
            setText(secret.name, string.format('%s <font color="%s">1 in %s</font>', esc(s.Name), MUTED, fmtCount(s.Expected)))
            setText(secret.info, pity and string.format("pity %.1f%%", pity * 100) or "pity --")
        end

        -- レア度の内訳 (少ないものも見えるよう最低 3% の幅を取る)
        local counts = hatchTracker.rarityCounts
        local total = 0
        for _, k in ipairs(RARITY_ORDER) do total = total + (counts[k] or 0) end
        rarity.want = total > 0
        if total > 0 then
            local fr, sum = {}, 0
            for _, k in ipairs(RARITY_ORDER) do
                local n = counts[k] or 0
                fr[k] = n > 0 and math.max(n / total, 0.03) or 0
                sum = sum + fr[k]
            end
            local x = 0
            for _, k in ipairs(RARITY_ORDER) do
                local seg = segs[k]
                seg.tx, seg.tw = x, fr[k] / sum
                x = x + seg.tw
            end
            local shown = 0
            for i = #RARITY_ORDER, 1, -1 do
                local k = RARITY_ORDER[i]
                local n = counts[k] or 0
                local item = legendItems[k]
                local vis = n > 0 and shown < 4
                if vis then
                    shown = shown + 1
                    setText(item.text, string.format('%s <font color="%s">%s</font>', fmtCount(n), MUTED, SHORT[k]))
                end
                item.frame.Visible = vis
            end
        end

        -- ベスト
        local bp = hatchTracker.bestPet
        best.want = bp ~= nil
        if bp then
            local key = bp.Name .. "|" .. tostring(bp.Tier)
            if state.bestKey ~= key then
                state.bestKey = key
                local col = rarityColor(bp.Rarity)
                setPetIcon(bestPet, bp.Name, { Tier = bp.Tier, Mutation = bp.Mutation })
                setText(bestName, bp.Name)
                bestChip.Text = string.lower(tostring(bp.Rarity))
                tween(bestChip, { BackgroundColor3 = col, TextColor3 = col }, 0.3)
                tween(bestStroke, { Color = col }, 0.3)
                tween(bestBox, { BackgroundColor3 = Theme.Surface2:Lerp(col, 0.12) }, 0.3)
            end
            setText(bestMeta, "best pull · " .. fmtAgo(now - bp.Time))
            bestIcon.Visible = not petIconReady(bestPet)
        end

        -- 折りたたみ時の 1 行サマリー
        setText(summary, string.format('%s<font color="%s"> /min</font><font color="%s">  ·  </font>%s<font color="%s"> hatched</font>',
            fmtCount(epm), MUTED, MUTED, fmtCount(hatchTracker.totalHatched), MUTED))

        if state.resetArmedUntil > 0 and now >= state.resetArmedUntil then
            state.resetArmedUntil = 0
            paintButtons()
        end
    end

    -- ---- frame step ---------------------------------------------------------
    local function step(dt)
        if destroyed then return end
        if not holder.Parent then
            hud:Destroy()
            return
        end
        dt = math.min(dt, 0.1)
        local now = os.clock()

        -- 表示 / 非表示 (フェード + 少し縮む)
        local goal = (state.want and state.ready) and 1 or 0
        state.alpha = damp(state.alpha, goal, 12, dt)
        if math.abs(state.alpha - goal) < 0.003 then state.alpha = goal end
        holder.Visible = state.alpha > 0.003
        if not holder.Visible then return end
        if state.alpha >= 1 then
            if panel.Parent ~= holder then panel.Parent = holder end
        else
            if panel.Parent ~= fader then panel.Parent = fader end
            fader.GroupTransparency = 1 - state.alpha
        end
        uiScale.Scale = state.scale * (0.94 + 0.06 * state.alpha)

        if now >= state.nextRefresh then
            state.nextRefresh = now + 0.25
            refresh(now)
        end
        if state.pending and now >= state.heroHoldUntil then
            local p = state.pending
            state.pending = nil
            showHero(p)
        end

        -- 数字はカウントアップ
        for k, target in pairs(state.targets) do
            local v = damp(state.nums[k], target, 7, dt)
            if math.abs(v - target) <= math.max(0.5, math.abs(target) * 0.001) then v = target end
            state.nums[k] = v
        end
        setText(statValue.speed, fmtCount(state.nums.speed))
        setText(statValue.total, fmtCount(state.nums.total))
        setText(statValue.spent, fmtCount(state.nums.spent))

        -- セクションの高さ
        local y = 12
        for _, s in ipairs(sections) do
            local goalH = s.want and s.height or 0
            local goalG = s.want and s.gap or 0
            s.cur = damp(s.cur, goalH, 14, dt)
            s.gapCur = damp(s.gapCur, goalG, 14, dt)
            if math.abs(s.cur - goalH) < 0.3 then s.cur = goalH end
            if math.abs(s.gapCur - goalG) < 0.3 then s.gapCur = goalG end
            -- 余白 (CLIP_M) も開き具合に合わせて伸ばす (閉じている時は 0)
            local open = s.height > 0 and math.clamp(s.cur / s.height, 0, 1) or 0
            local m = CLIP_M * open
            s.clip.Visible = s.cur > 0.5
            s.clip.Position = UDim2.fromOffset(PAD - CLIP_M, math.floor(y - m + 0.5))
            s.clip.Size = UDim2.fromOffset(INNER + CLIP_M * 2, math.floor(s.cur + m * 2 + 0.5))
            s.frame.Position = UDim2.fromOffset(CLIP_M, math.floor(m + 0.5))
            s.frame.Size = UDim2.fromOffset(INNER, s.height)
            y = y + s.cur + s.gapCur
        end

        -- 折りたたみ (タイトル ⇄ サマリーが入れ替わる)
        state.collapseAmt = damp(state.collapseAmt, state.collapsed and 1 or 0, 14, dt)
        local amt = state.collapseAmt
        title.TextTransparency = amt
        summary.TextTransparency = 1 - amt
        collapseGlyph.Rotation = 180 * amt
        local bodyGoal = state.collapsed and 0 or y
        state.bodyH = damp(state.bodyH, bodyGoal, 14, dt)
        if math.abs(state.bodyH - bodyGoal) < 0.3 then state.bodyH = bodyGoal end
        headerLine.BackgroundTransparency = 1 - math.clamp(state.bodyH / 12, 0, 1)
        local height = HEADER + state.bodyH
        holder.Size = UDim2.fromOffset(W, math.floor(height + 0.5))

        -- タイルの並び替えはすべるように
        for _, t in pairs(tiles) do
            t.frame.Visible = t.want
            if t.want then
                local i = t.index - 1
                local gx = (i % PER_ROW) * (TILE + GAP)
                local gy = math.floor(i / PER_ROW) * (TILE + GAP)
                t.x = t.x and damp(t.x, gx, 16, dt) or gx
                t.y = t.y and damp(t.y, gy, 16, dt) or gy
                t.frame.Position = UDim2.fromOffset(math.floor(t.x + 0.5), math.floor(t.y + 0.5))
            end
        end

        for _, row in ipairs({ chase, secret }) do
            row.value = damp(row.value, row.target, 6, dt)
            row.fill.Visible = row.value > 0.005
            row.fill.Size = UDim2.new(math.clamp(row.value, 0, 1), 0, 1, 0)
        end

        for _, k in ipairs(RARITY_ORDER) do
            local seg = segs[k]
            seg.x = damp(seg.x, seg.tx, 10, dt)
            seg.w = damp(seg.w, seg.tw, 10, dt)
            seg.frame.Visible = seg.w * INNER > 2.5
            seg.frame.Position = UDim2.new(seg.x, 0, 0, 0)
            seg.frame.Size = UDim2.new(seg.w, -2, 1, 0)
        end

        -- 状態の点: live はゆっくり点滅、secret は速く
        if state.mode == "live" then
            dot.BackgroundTransparency = 0.25 + 0.25 * math.sin(now * 4.5)
            pill.BackgroundTransparency = 0.85
        elseif state.mode == "secret" then
            local p = 0.5 + 0.5 * math.sin(now * 8)
            dot.BackgroundTransparency = 0.6 * p
            pill.BackgroundTransparency = 0.7 + 0.15 * p
        else
            dot.BackgroundTransparency = 0
            pill.BackgroundTransparency = 0.85
        end

        -- 画面の外に出ないようにしながら、すっと付いてくる
        local vp = viewport()
        local sc = uiScale.Scale
        state.posTarget = Vector2.new(
            math.clamp(state.posTarget.X, 6, math.max(6, vp.X - W * sc - 6)),
            math.clamp(state.posTarget.Y, 6, math.max(6, vp.Y - height * sc - 6)))
        state.pos = Vector2.new(damp(state.pos.X, state.posTarget.X, 24, dt), damp(state.pos.Y, state.posTarget.Y, 24, dt))
        holder.Position = UDim2.fromOffset(math.floor(state.pos.X + 0.5), math.floor(state.pos.Y + 0.5))
    end

    -- ---- drag (ヘッダー) ------------------------------------------------------
    local dragStart, dragFrom = nil, nil
    header.InputBegan:Connect(function(input)
        if not isClick(input) or state.overButton then return end
        state.dragging = true
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        dragFrom = state.posTarget
    end)
    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if state.dragging and isMove(input) and dragStart then
            state.posTarget = dragFrom + (Vector2.new(input.Position.X, input.Position.Y) - dragStart)
        end
    end))
    table.insert(conns, UserInputService.InputEnded:Connect(function(input)
        if state.dragging and isClick(input) then
            state.dragging = false
            save()
        end
    end))

    local errors = 0
    table.insert(conns, RunService.RenderStepped:Connect(function(dt)
        local ok, err = xpcall(step, debug.traceback, dt)
        if not ok then
            errors = errors + 1
            if errors <= 3 then warn("[Larphub] hatch tracker (frame): " .. tostring(err)) end
        end
    end))

    -- ---- API ----------------------------------------------------------------
    function hud:Push(eggName, batch)
        if destroyed or type(batch) ~= "table" or #batch == 0 then return end
        local top = batch[1]
        for _, p in ipairs(batch) do
            if p.Rank > top.Rank then top = p end
        end
        local now = os.clock()
        local shownRank = state.hero and state.hero.Rank or -1
        if not state.hero or top.Rank > shownRank or now >= state.heroHoldUntil then
            state.pending = nil
            showHero(top)
        elseif not state.pending or top.Rank >= state.pending.Rank then
            state.pending = top
        end
        if top.Rank >= rarityRank.Legendary then
            flash(rarityColor(top.Rarity), top.Rank >= rarityRank.Secret)
        end
        state.nextRefresh = 0
    end

    function hud:Reset()
        for _, t in pairs(tiles) do
            clearPetIcon(t.pet)
            t.frame:Destroy()
        end
        table.clear(tiles)
        state.hoverTile = nil
        state.bestKey = nil
        clearPetIcon(bestPet)
        heroEmpty()
        for k in pairs(state.nums) do
            state.nums[k] = 0
            state.targets[k] = 0
        end
        state.nextRefresh = 0
    end

    function hud:SetVisible(v)
        state.want = v ~= false
    end

    function hud:IsVisible()
        return state.want
    end

    function hud:SetScale(s)
        state.scale = math.clamp(tonumber(s) or 1, 0.6, 1.6)
    end

    function hud:ResetPosition()
        state.posTarget = defaultPos()
        save()
    end

    function hud:Destroy()
        if destroyed then return end
        destroyed = true
        for _, c in ipairs(conns) do
            pcall(function() c:Disconnect() end)
        end
        pcall(function()
            for _, t in pairs(tiles) do clearPetIcon(t.pet) end
            clearPetIcon(heroPet)
            clearPetIcon(bestPet)
        end)
        pcall(function() holder:Destroy() end)
    end

    heroEmpty()
    -- ウィンドウの読み込み演出が終わってから出す
    task.delay(1.1, function() state.ready = true end)
    return hud
end
