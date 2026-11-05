--[[
    Rofy  v7.0  — Spotify プレイヤー for Roblox

    - すりガラスのカード (アルバムアートをぼかして背景に流す。Frosted / Clear / Dark / Tint)
    - 歌詞の出し方が 4 種類 (設定で切り替え。🎤 ボタンで表示 / 非表示)
        Panel      カードの上に Apple Music 風のスクロール歌詞 (押すとその行へシーク)
        Karaoke    画面の下に大きく 1 行。歌っている所まで左から色が塗られていく
        Island     画面の上の黒い島 (Dynamic Island 風) に 1 行
        Immersive  画面いっぱいにアートを敷いて、真ん中に大きく前後 3 行
    - ミニ表示 (小さな横長のカード) / いいね / 音量 (カードの上でホイールでも変わる)
    - 曲が変わると上に小さくお知らせ / 歌詞の時間のずれを調整 / 設定はファイルに保存
    - Right Shift で表示 / 非表示

    トークン: ⚙ を開いて Spotify の OAuth トークンを貼り「接続」(Rofy/settings.json に保存される)
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local ContextActionService = game:GetService("ContextActionService")
local LocalizationService = game:GetService("LocalizationService")

local LocalPlayer = Players.LocalPlayer

-- 前に読み込んだ Rofy を消す
pcall(function()
    for _, name in ipairs({ "Rofy_3DHalo", "Rofy_V5", "Rofy" }) do
        local a = CoreGui:FindFirstChild(name)
        if a then a:Destroy() end
        local b = LocalPlayer.PlayerGui:FindFirstChild(name)
        if b then b:Destroy() end
    end
    local G = (type(getgenv) == "function" and getgenv()) or _G
    if G.RofyCleanup then pcall(G.RofyCleanup) end
end)

local httpRequest = (syn and syn.request) or (http and http.request) or request or (fluxus and fluxus.request) or http_request

-- 読み込んだら Discord へのお誘い: 招待をコピーして、Discord アプリが開いていればそこで招待を開く
local DISCORD_INVITE = "8ywjTTpqaa"
local function joinDiscord(input)
    -- 招待の URL ごと渡されても、後ろのコードだけを取り出す
    local s = tostring(input or "")
    local code = s:match("discord%.gg/([%w%-]+)") or s:match("discord%.com/invite/([%w%-]+)") or s
    if code == "" then return end
    local link = "https://discord.gg/" .. code

    local copy = setclipboard or toclipboard
    if type(copy) == "function" then pcall(copy, link) end

    -- Discord アプリのローカル RPC に招待を開いてもらう (アプリが無ければ何も起きず、コピーだけ残る)
    if type(httpRequest) == "function" then
        task.spawn(pcall, httpRequest, {
            Url = "http://127.0.0.1:6463/rpc?v=1",
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
            Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = code }, nonce = HttpService:GenerateGUID(false) }),
            Timeout = 2,
        })
    end
end
joinDiscord(DISCORD_INVITE)
local getCustomAsset = getcustomasset or getsynasset

-- ===================================================================
-- 地域 / 言語の自動選択 (住んでいる場所・ロケール判定)
-- ===================================================================
local isJP = false
local userCountry = "US"
local userLang = "en"
pcall(function()
    local loc = (LocalizationService.RobloxLocaleId or LocalizationService.SystemLocaleId or ""):lower()
    if loc:find("^ja") then
        isJP = true
    end
    local okCountry, c = pcall(function()
        return LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
    end)
    if okCountry and type(c) == "string" and c ~= "" then
        userCountry = c
        if c == "JP" then
            isJP = true
        end
    end
end)
if isJP then
    userLang = "ja"
    userCountry = "JP"
end

local SPOTIFY_GENERATOR_URL = "https://spotify-refresh-token-generator.vercel.app/"
local SPOTIFY_REDIRECT_URI = "https://spotify-refresh-token-generator.vercel.app/callback"

local Loc = {
    ja = {
        titleDefault = "Rofy",
        artistNoPlay = "Spotify で曲を再生してください",
        artistNeedConnect = "Spotify につないでください",
        tokenPlaceholderEmpty = "OAuth トークンを貼る",
        tokenPlaceholderSaved = "トークン保存済み (入れ直す時はここに貼る)",
        connectBtn = "接続",
        guideBtn = "📖 接続手順",
        autoConnectNote = "保存すると次からは自動で接続",
        pleasePasteToken = "トークンを貼ってください",
        connected = "接続しました",
        tokenExpired = "トークンの期限切れ (⚙ から入れ直してください)",
        premiumRequired = "この操作には Spotify Premium が必要です",
        noDevice = "再生中の端末が見つかりません (Spotify を開いてください)",
        promptToken = "⚙ から Spotify のトークンを入れてください",
        likeFailed = "いいねできませんでした (トークンに user-library 権限が必要)",
        likeAdded = "ライブラリに追加しました",
        likeRemoved = "ライブラリから外しました",
        noLyricsFound = "この曲の歌詞は見つかりませんでした",
        searchingLyrics = "歌詞を探しています…",
        unSynced = "同期なし",
        noTiming = "この曲の歌詞にはタイミングがありません",
        timingSub = "歌詞が遅れる時は + にする",
        trackBannerSub = "曲が変わったら上に小さく出す",
        wipeSub = "歌っている所まで左から塗られる",
        particlesSub = "光の粒がゆっくり浮かぶ",
        visualizerSub = "再生中に下で揺れるバー (飾り)",
        loadedMsg = "[Rofy] 読み込み完了  —  Right Shift で表示 / 非表示",

        -- ガイド画面
        guideTitle = "Spotify 接続ガイド",
        guideDesc = "推奨ジェネレーターサイトを使ってトークンを取得し、Rofy に接続します。",
        generatorSiteLabel = "推奨トークンジェネレーター:",
        copyLinkBtn = "サイト URL をコピー",
        copiedLink = "URL をコピーしました！",
        step1Title = "Step 1: Spotify 開発者ダッシュボードでアプリ作成",
        step1Desc = "1. Spotify Developer Dashboard で「Create app」を作成\n2. Redirect URIs に以下を追加して「Save」:\n" .. SPOTIFY_REDIRECT_URI .. "\n3. Settings から Client ID と Client Secret を取得します。",
        copyRedirectUriBtn = "Redirect URI をコピー",
        copiedRedirect = "Redirect URI をコピーしました！",
        step2Title = "Step 2: ジェネレーターサイトでトークン発行",
        step2Desc = "1. 推奨サイトを開き、Client ID / Secret を入力\n2. 権限 (Playback State, Library 等) にチェック\n3.「Authenticate」をクリックして Spotify 側で同意します。",
        step3Title = "Step 3: Access Token を Rofy に貼り付け",
        step3Desc = "1. 認証後に表示された「Access Token」をコピー\n2. ⚙ 設定の「OAuth トークンを貼る」欄に貼り付け\n3.「接続」ボタンを押せば完了です！",
        notes = "※ Access Token の有効期限は約1時間です。期限が切れた場合はサイトで再取得してください。\n※ 再生操作には Spotify Premium が必要です。",
        closeBtn = "閉じる",
    },
    en = {
        titleDefault = "Rofy",
        artistNoPlay = "Play a song on Spotify",
        artistNeedConnect = "Please connect Spotify",
        tokenPlaceholderEmpty = "Paste OAuth Token",
        tokenPlaceholderSaved = "Token saved (Paste here to replace)",
        connectBtn = "Connect",
        guideBtn = "📖 Guide",
        autoConnectNote = "Auto-connects once saved",
        pleasePasteToken = "Please paste a token",
        connected = "Connected",
        tokenExpired = "Token expired (Please re-enter in ⚙)",
        premiumRequired = "Spotify Premium is required for this action",
        noDevice = "No active playback device found (Please open Spotify)",
        promptToken = "Enter Spotify token in ⚙",
        likeFailed = "Failed to like (user-library permission required)",
        likeAdded = "Added to your Library",
        likeRemoved = "Removed from your Library",
        noLyricsFound = "No lyrics found for this track",
        searchingLyrics = "Searching lyrics…",
        unSynced = "Unsynced",
        noTiming = "This lyric is not synced",
        timingSub = "Increase if lyrics lag behind",
        trackBannerSub = "Show track toast when song changes",
        wipeSub = "Fill text color from left as sung",
        particlesSub = "Floating ambient light particles",
        visualizerSub = "Bouncing visualizer bars at bottom",
        loadedMsg = "[Rofy] loaded  —  Press Right Shift to toggle",

        -- ガイド画面
        guideTitle = "Spotify Setup Guide",
        guideDesc = "Easily generate your access token using the recommended tool to connect Rofy.",
        generatorSiteLabel = "Recommended Token Generator:",
        copyLinkBtn = "Copy Site URL",
        copiedLink = "URL copied to clipboard!",
        step1Title = "Step 1: Create an App on Spotify Developer Dashboard",
        step1Desc = "1. Go to Spotify Developer Dashboard and click 'Create app'\n2. Add this exact URL to 'Redirect URIs' and save:\n" .. SPOTIFY_REDIRECT_URI .. "\n3. Copy your Client ID and Client Secret from Settings.",
        copyRedirectUriBtn = "Copy Redirect URI",
        copiedRedirect = "Redirect URI copied!",
        step2Title = "Step 2: Generate Token on Generator Site",
        step2Desc = "1. Open the site and paste your Client ID & Secret\n2. Select required scopes (Playback State, Library, etc.)\n3. Click 'Authenticate' and agree to permissions.",
        step3Title = "Step 3: Paste Access Token into Rofy",
        step3Desc = "1. Copy the generated 'Access Token'\n2. Paste it into the input box in ⚙ settings\n3. Click 'Connect' and you're good to go!",
        notes = "* Access Token expires in ~1 hour. Re-authenticate on the site if expired.\n* Playback controls require Spotify Premium.",
        closeBtn = "Close",
    }
}
local T = isJP and Loc.ja or Loc.en

-- ===================================================================
-- 設定 (Rofy/settings.json に保存)
-- ===================================================================
local FOLDER = "Rofy"
local Settings = {
    Token = "",
    Accent = "Spotify",     -- Spotify / Sakura / Sky / Violet / Amber / Mono
    Glass = "Frosted",      -- Frosted / Clear / Dark / Tint
    Lyrics = "Panel",       -- Panel / Karaoke / Island / Immersive
    LyricsOn = false,
    LyricsSize = 2,         -- 1 小 / 2 中 / 3 大
    OffsetMs = 0,           -- 歌詞のずれ (+ で早く出る)
    Ambient = false,        -- 背景を動かす (今は使わない。常に止めておく)
    TrackToast = true,      -- 曲が変わったら上にお知らせ
    Wipe = true,            -- 歌っている所まで左から塗る
    Particles = true,       -- 光の粒が浮かぶ
    Visualizer = true,      -- 揺れるバー
    Scale = 2,              -- 1 小 / 2 中 / 3 大
    Mini = false,
    PosX = 0, PosY = 0,
}

local function canFile() return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" end
local function ensureFolder(p)
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(p) then pcall(makefolder, p) end
end
if canFile() then
    pcall(function()
        local path = FOLDER .. "/settings.json"
        if isfile(path) then
            local data = HttpService:JSONDecode(readfile(path))
            for k, v in pairs(data) do
                if Settings[k] ~= nil and type(v) == type(Settings[k]) then Settings[k] = v end
            end
        end
    end)
end
Settings.Ambient = false -- 前に保存した設定でも、背景は動かさない
local saveAt
local function saveSettings() saveAt = os.clock() + 0.6 end
local function flushSettings()
    if not canFile() then return end
    ensureFolder(FOLDER)
    pcall(writefile, FOLDER .. "/settings.json", HttpService:JSONEncode(Settings))
end

-- ===================================================================
-- 見た目の素材
-- ===================================================================
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE, BLACK = rgb(255, 255, 255), rgb(0, 0, 0)
local C = {
    Text = rgb(255, 255, 255), Sub = rgb(178, 178, 188), Muted = rgb(120, 120, 132),
    Base = rgb(14, 14, 18), Raised = rgb(36, 36, 44), Error = rgb(255, 92, 92),
}
local ACCENTS = {
    { "Spotify", rgb(30, 215, 96) }, { "Sakura", rgb(255, 150, 192) }, { "Sky", rgb(96, 184, 255) },
    { "Violet", rgb(172, 136, 255) }, { "Amber", rgb(255, 186, 76) }, { "Mono", rgb(240, 240, 246) },
}
local function accent()
    for _, a in ipairs(ACCENTS) do if a[1] == Settings.Accent then return a[2] end end
    return ACCENTS[1][2]
end

local function loadFont(weight)
    local ok, f = pcall(Font.new, "rbxasset://fonts/families/BuilderSans.json", weight)
    return ok and f or Font.fromEnum(Enum.Font.GothamMedium)
end
local F = {
    Regular = loadFont(Enum.FontWeight.Regular), Medium = loadFont(Enum.FontWeight.Medium),
    Bold = loadFont(Enum.FontWeight.Bold), Heavy = loadFont(Enum.FontWeight.ExtraBold),
}

-- アイコン (Phosphor。Acon が無くても出るよう ID を持っておく)
local ICON = {
    play = 93085666326277, pause = 120073065058308, next = 71153907341835, prev = 107463153691702,
    shuffle = 139888546456196, ["repeat"] = 80956979555284, repeatOne = 116617309378931,
    mic = 117253903504295, gear = 138683035860008, heart = 84167302580244, heartLine = 71281978271535,
    volHigh = 139417702777388, volLow = 130278447757368, volMute = 108543101101340, close = 92408839668227,
    down = 128645299088496, -- 閉じる: × ではなく「下へしまう」の矢印 (Apple Music の全画面と同じ)
    note = 128564712565201, shrink = 130773244195965, expand = 109706400748630, device = 123704558959159,
    check = 106265403373090, key = 104396136301969,
}
local function img(name) return "rbxassetid://" .. tostring(ICON[name] or ICON.note) end

-- ===================================================================
-- 小さな道具
-- ===================================================================
local function new(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r or 12), Parent = o }) end
local function stroke(o, color, tr, th)
    return new("UIStroke", {
        Color = color or WHITE, Transparency = tr or 0.9, Thickness = th or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o,
    })
end
local function text(props)
    local base = {
        BackgroundTransparency = 1, FontFace = F.Medium, TextColor3 = C.Text, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for k, v in pairs(props) do base[k] = v end
    return new("TextLabel", base)
end
local function tween(o, props, t, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function fmt(ms)
    ms = math.max(ms or 0, 0)
    local s = math.floor(ms / 1000)
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end
local function clamp01(x) return math.clamp(x, 0, 1) end

-- バネ: 毎フレームまとめて進める (speed = 速さ, damp = 1 で行き過ぎない / 小さいほど弾む)
local Springs = {}
local function spring(x, speed, damp)
    local s = { x = x, v = 0, t = x, w = speed or 16, z = damp or 1 }
    table.insert(Springs, s)
    return s
end
local function stepSprings(dt)
    local n = math.max(1, math.ceil(dt * 120))
    local h = dt / n
    for _, s in ipairs(Springs) do
        if s.x ~= s.t or s.v ~= 0 then
            for _ = 1, n do
                local a = s.w * s.w * (s.t - s.x) - 2 * s.z * s.w * s.v
                s.v = s.v + a * h
                s.x = s.x + s.v * h
            end
            if math.abs(s.t - s.x) < 1e-4 and math.abs(s.v) < 1e-3 then s.x, s.v = s.t, 0 end
        end
    end
end

local Steps = {}       -- 毎フレームの処理
local PressedAt = 0    -- ボタンやバーを押した時刻 (その時はカードをドラッグしない)
local AccentHooks = {} -- 色を変えた時の処理
local Conns = {}
local function onStep(fn) table.insert(Steps, fn) end
local function onAccent(fn) table.insert(AccentHooks, fn) fn(accent()) end
local function conn(c) table.insert(Conns, c) return c end

-- 極上の操作感を持つボタンマイクロインタラクション (Apple/macOS 風のキレと上品さ)
local function bounce(btn, target, hoverScale, customSpeed, customDamp)
    target = target or btn
    local sc = target:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = target })
    -- speed: 28〜32 で即座に反応、damp: 0.88 でボヨつきを完全に断ち切ったソリッドなキレ
    local s = spring(1, customSpeed or 28, customDamp or 0.88)
    local hover, down = false, false
    local hScale = hoverScale or 1.025
    local dScale = 0.95
    local function aim() s.t = down and dScale or (hover and hScale or 1) end
    btn.MouseEnter:Connect(function() hover = true aim() end)
    btn.MouseLeave:Connect(function() hover, down = false, false aim() end)
    btn.MouseButton1Down:Connect(function() down = true PressedAt = os.clock() aim() end)
    btn.MouseButton1Up:Connect(function() down = false aim() end)
    onStep(function() sc.Scale = s.x end)
    return s
end

-- 洗練されたモダンガラスボタンの装飾 (上部光沢ハイライト & ホバーグロー)
local function makeGlassButton(btn, isPrimary)
    corner(btn, UDim.new(1, 0))
    local st = stroke(btn, WHITE, isPrimary and 0.45 or 0.82, 1)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, isPrimary and 0.1 or 0.4),
            NumberSequenceKeypoint.new(1, 0.95),
        }),
        Parent = st,
    })
    if isPrimary then
        -- プライマリ: アクセントグラデーション
        local grad = new("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new(WHITE, rgb(210, 210, 220)),
            Parent = btn,
        })
        btn.MouseEnter:Connect(function()
            tween(st, { Transparency = 0.25 }, 0.15)
        end)
        btn.MouseLeave:Connect(function()
            tween(st, { Transparency = 0.45 }, 0.2)
        end)
    else
        -- セカンダリ: すりガラス調
        btn.BackgroundColor3 = WHITE
        btn.BackgroundTransparency = 0.92
        btn.MouseEnter:Connect(function()
            tween(btn, { BackgroundTransparency = 0.82 }, 0.15)
            tween(st, { Transparency = 0.65 }, 0.15)
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, { BackgroundTransparency = 0.92 }, 0.2)
            tween(st, { Transparency = 0.82 }, 0.2)
        end)
    end
    bounce(btn, nil, 1.025)
end

-- ===================================================================
-- 画面
-- ===================================================================
local Gui = new("ScreenGui", { Name = "Rofy", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50 })
pcall(function() Gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui end)
if not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- アートの画像: 大きさごとに使い分ける (大きい絵を小さく出すとギザギザに、小さい絵を大きく出すとドットが見えるため)
--   large 640px = 全画面 / blur 300px = カードとすりガラスの奥 / thumb 64px = ミニ表示・島の小さなアート
local Art = { large = "", blur = "", thumb = "", hooks = {} }
local BLUR_TAPS = 9
local function onArt(fn) table.insert(Art.hooks, fn) end

-- すりガラス: 角を丸めた CanvasGroup の中に、ぼかしたジャケット・色・上のつや を重ねる (背景は動かさない)
-- (中身の文字はこの外に置くので、にじまない)
local Glasses = {}
local function glass(parent, radius)
    local g = new("CanvasGroup", { Name = "Glass", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Parent = parent })
    corner(g, radius)
    local tint = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Base, BorderSizePixel = 0, ZIndex = 1, Parent = g })
    -- ジャケットのぼかし: 中くらいの絵 (300px) を大きく拡大し、2 重の輪に少しずつずらして薄く重ねる
    -- → 細かい模様は消えて、ジャケットの色だけがにじんだ背景になる (曲が変わると一緒に変わる)
    local art = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2.4, 2.4),
        BackgroundTransparency = 1, ZIndex = 2, Parent = g,
    })
    new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width, Parent = art })
    local taps = {}
    local function tap(dx, dy)
        taps[#taps + 1] = new("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + dx, 0.5 + dy),
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Art.blur, ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 1, ZIndex = 2, Parent = art,
        })
    end
    tap(0, 0)
    for _, ring in ipairs({ { r = 0.05, n = 8 }, { r = 0.11, n = 12 } }) do
        for k = 1, ring.n do
            local a = (k / ring.n + ring.r) * math.pi * 2
            tap(math.cos(a) * ring.r, math.sin(a) * ring.r)
        end
    end
    -- 上は少し、下はしっかり暗くして、文字を読みやすく落ち着かせる
    local shade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 3, Parent = g })
    new("UIGradient", { Transparency = NumberSequence.new(0.3, 0), Rotation = 90, Parent = shade })
    local sheen = new("Frame", { Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 4, Parent = g })
    new("UIGradient", { Transparency = NumberSequence.new(0.9, 1), Rotation = 90, Parent = sheen })
    -- 縁の線は外側の枠に付けるので、外側も同じだけ角を丸める (丸めないと四角い線になる)
    local outerCorner = parent:FindFirstChildOfClass("UICorner") or corner(parent, radius)
    local st = stroke(parent, WHITE, 0.86, 1)
    new("UIGradient", { Transparency = NumberSequence.new(0.2, 0.85), Rotation = 90, Parent = st })
    local o = {
        group = g, tint = tint, art = art, taps = taps, shade = shade, sheen = sheen, stroke = st,
        corners = { g:FindFirstChildOfClass("UICorner"), outerCorner },
    }
    table.insert(Glasses, o)
    -- 曲が変わったらジャケットを入れ替え、濃さを合わせ直す (applyGlass は下で決まる)
    onArt(function()
        for _, t in ipairs(taps) do t.Image = Art.blur end
        if o.refresh then o.refresh() end
    end)
    return o
end
-- 角の丸さを変える (ミニ表示へ縮む時に、カードがカプセルへなめらかに変わる)
local function glassRadius(o, r, t)
    for _, c in ipairs(o.corners) do
        if c then tween(c, { CornerRadius = UDim.new(0, r) }, t or 0.45) end
    end
end
-- ガラスの種類 (tint = 地の色の透けぐあい / art = ジャケットの透けぐあい / shade = 下の暗がり / sheen = 上のつや)
local GLASS = {
    Frosted = { tint = 0.2, art = 0.5, shade = true, sheen = 0.93 },
    Clear = { tint = 0.62, art = 1, shade = false, sheen = 0.86 },
    Dark = { tint = 0.03, art = 1, shade = false, sheen = 0.95 },
    Tint = { tint = 0.3, art = 0.5, shade = true, sheen = 0.9, colored = true },
}
if not GLASS[Settings.Glass] then Settings.Glass = "Frosted" end -- 前の版で保存した "Liquid" など
local function applyGlass()
    local g = GLASS[Settings.Glass] or GLASS.Frosted
    for _, o in ipairs(Glasses) do
        local col = g.colored and accent():Lerp(BLACK, 0.72) or C.Base
        tween(o.tint, { BackgroundTransparency = g.tint, BackgroundColor3 = col }, 0.5)
        -- 重ねた全体で g.art の透明度になるよう、1 枚ずつはもっと薄くする
        local total = (Art.blur ~= "" and g.art) or 1
        local per = total >= 1 and 1 or total ^ (1 / #o.taps)
        for _, t in ipairs(o.taps) do tween(t, { ImageTransparency = per }, 0.8, Enum.EasingStyle.Quint) end
        tween(o.shade, { BackgroundTransparency = g.shade and 0 or 1 }, 0.5)
        -- つやの濃さはグラデーションで決める
        local gr = o.sheen:FindFirstChildOfClass("UIGradient")
        if gr then gr.Transparency = NumberSequence.new(g.sheen, 1) end
    end
end

-- 浮いた影: カードの下にやわらかい影を重ねる (ガラスが画面から少し浮いて見える)
local function softShadow(parent, radius, getAlpha)
    local layers = {}
    for i, l in ipairs({ { 6, 0.9 }, { 14, 0.94 }, { 26, 0.965 } }) do
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 6 + i * 2),
            Size = UDim2.new(1, l[1], 1, l[1]), BackgroundColor3 = BLACK, BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 0, Parent = parent,
        })
        layers[i] = { f = f, c = corner(f, radius + l[1] / 2), base = l[2], grow = l[1] / 2 }
    end
    onStep(function()
        local a = getAlpha()
        for _, l in ipairs(layers) do l.f.BackgroundTransparency = 1 - (1 - l.base) * a end
    end)
    return function(r, t)
        for _, l in ipairs(layers) do tween(l.c, { CornerRadius = UDim.new(0, r + l.grow) }, t or 0.45) end
    end
end

-- 開閉の演出: 動いている間だけ中身を CanvasGroup に入れてまとめて薄くする (止まったら外して文字をくっきり)
local function pop(holder, opts)
    opts = opts or {}
    local fader = new("CanvasGroup", { Name = "Fader", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = holder })
    local body = new("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = fader })
    local sc = new("UIScale", { Parent = holder })
    -- キレと吸い付きのある上品なシートアニメーション
    local s = spring(0, opts.speed or 26, opts.damp or 0.88)
    local base = holder.Position
    local p = { holder = holder, body = body, spring = s, open = false }
    function p:Set(open)
        self.open = open
        s.t = open and 1 or 0
    end
    function p:SetBase(pos) base = pos end
    holder.Visible = false
    onStep(function()
        local x = s.x
        local xc = clamp01(x)
        holder.Visible = xc > 0.004
        if not holder.Visible then return end
        local fromScale = opts.from or 0.96
        sc.Scale = fromScale + (1 - fromScale) * x
        holder.Position = base + UDim2.fromOffset(0, (opts.dy or 10) * (1 - x))
        if s.t == 1 and xc >= 0.999 then
            if body.Parent ~= holder then body.Parent = holder end
        else
            if body.Parent ~= fader then body.Parent = fader end
            -- 薄さは S 字で変える (出始めと消え際がなめらか)
            fader.GroupTransparency = 1 - xc * xc * (3 - 2 * xc)
        end
    end)
    return p
end

-- アイコンのボタン (極上すりガラスピル & シャープな反応)
local function iconButton(parent, name, size, props)
    local b = new("ImageButton", {
        Size = UDim2.fromOffset(size + 14, size + 14), BackgroundColor3 = WHITE, BackgroundTransparency = 1,
        Image = "", AutoButtonColor = false, Parent = parent,
    })
    corner(b, UDim.new(1, 0))
    local st = stroke(b, WHITE, 1, 1)
    local ic = new("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1, Image = img(name), ImageColor3 = C.Sub, Parent = b,
    })
    for k, v in pairs(props or {}) do b[k] = v end
    local base = ic.ImageColor3
    b.MouseEnter:Connect(function()
        base = ic.ImageColor3
        tween(b, { BackgroundTransparency = 0.86 }, 0.12)
        tween(st, { Transparency = 0.8 }, 0.12)
        if base == C.Sub then tween(ic, { ImageColor3 = C.Text }, 0.12) end
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundTransparency = 1 }, 0.18)
        tween(st, { Transparency = 1 }, 0.18)
        if ic.ImageColor3 == C.Text and base == C.Sub then tween(ic, { ImageColor3 = C.Sub }, 0.18) end
    end)
    bounce(b, nil, 1.04, 32, 0.86)
    return b, ic
end

-- ===================================================================
-- 状態
-- ===================================================================
local State = {
    Playing = false, Title = T.titleDefault, Artist = (Settings.Token ~= "" and T.artistNoPlay or T.artistNeedConnect), Device = "",
    TrackId = "", DurationMs = 1, ProgressMs = 0, Shuffle = false, RepeatMode = "off",
    Volume = 50, Liked = false, Seeking = false, Lines = {}, Synced = true, Source = "",
    LyricIdx = 0, LyricsFor = "", Shown = true,
}
local LyricsCache = {}
local SetPop -- 設定のパネル (下で作る)

-- 再生位置は「最後に合わせた位置 + そこからの経過時間 (os.clock)」で出す。
-- (フレームごとの時間を足していくと、重い時にフレーム時間を切り詰めた分だけ遅れて、歌詞がずれていく)
local Clock = { ms = 0, at = os.clock(), guardUntil = 0, modeGuard = 0 }
local function progressNow()
    local ms = Clock.ms
    if State.Playing then ms = ms + (os.clock() - Clock.at) * 1000 end
    return math.clamp(ms, 0, State.DurationMs)
end
local function setProgress(ms)
    Clock.ms, Clock.at = ms, os.clock()
    State.ProgressMs = math.clamp(ms, 0, State.DurationMs)
end

-- ===================================================================
-- プレイヤーのカード
-- ===================================================================
local FULL = Vector2.new(380, 200)
local MINI = Vector2.new(320, 64)
local SCALES = { 0.85, 1, 1.15 }

local Root = new("Frame", {
    Name = "Root", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, Settings.PosX, 1, -28 + Settings.PosY),
    Size = UDim2.fromOffset(FULL.X, FULL.Y), BackgroundTransparency = 1, Parent = Gui,
})
local RootScale = new("UIScale", { Scale = SCALES[Settings.Scale] or 1, Parent = Root })
-- (UIScale は AnchorPoint を中心に縮むので、開閉の演出をする枠は真ん中を基準にする)
local CardPop = pop(new("Frame", {
    Name = "CardHolder", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Root,
}), { dy = 24, from = 0.93, speed = 12, damp = 0.9 })
local Card = new("Frame", { Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = CardPop.body })
local RADIUS_FULL, RADIUS_MINI = 28, 32 -- ミニは高さの半分 = カプセル
local CardGlass = glass(Card, Settings.Mini and RADIUS_MINI or RADIUS_FULL)
-- 影はカードの外 (Root) に置く (CardPop の中だと開閉の間 CanvasGroup に切り取られる)
local cardShadowRadius = softShadow(Root, Settings.Mini and RADIUS_MINI or RADIUS_FULL, function() return clamp01(CardPop.spring.x) end)

local sizeW, sizeH = spring(FULL.X, 24, 0.9), spring(FULL.Y, 24, 0.9)
local posX, posY = spring(Settings.PosX, 28, 0.92), spring(Settings.PosY, 28, 0.92)
onStep(function()
    Root.Size = UDim2.fromOffset(math.floor(sizeW.x + 0.5), math.floor(sizeH.x + 0.5))
    Root.Position = UDim2.new(0.5, math.floor(posX.x + 0.5), 1, -28 + math.floor(posY.x + 0.5))
end)

-- 中身: フル表示とミニ表示を重ねて、切り替えで入れ替える
local function layer()
    return new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = Card })
end
local FullPop = pop(layer(), { from = 0.97, dy = 0, speed = 25, damp = 0.9 })
local MiniPop = pop(layer(), { from = 0.97, dy = 0, speed = 25, damp = 0.9 })
local Full, Mini = FullPop.body, MiniPop.body

-- ドラッグ (ボタン以外ならどこでもつかめる)
do
    local dragging, start, startPos
    Card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local pos = input.Position
            -- 同じクリックでボタンやバーが押されたかは、少し後でないと分からないので 1 フレーム待つ
            task.defer(function()
                if os.clock() - PressedAt < 0.1 then return end
                dragging, start, startPos = true, pos, Vector2.new(posX.t, posY.t)
            end)
        end
    end)
    conn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = (Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(start.X, start.Y)) / RootScale.Scale
            posX.t, posY.t = startPos.X + d.X, startPos.Y + d.Y
        end
    end))
    conn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            Settings.PosX, Settings.PosY = math.floor(posX.t), math.floor(posY.t)
            saveSettings()
        end
    end))
end

-- ---- フル表示 ----
local UI = {}

-- アート: 再生中は大きく、止めると少し縮む (Apple Music と同じ)
UI.artHolder = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(16 + 34, 16 + 34), Size = UDim2.fromOffset(68, 68),
    BackgroundColor3 = C.Raised, Parent = Full,
})
corner(UI.artHolder, 14)
stroke(UI.artHolder, WHITE, 0.88)
UI.artScale = new("UIScale", { Parent = UI.artHolder })
UI.artSpring = spring(0.9, 10, 0.85)
onStep(function() UI.artScale.Scale = UI.artSpring.x end)
-- 2 枚を重ねて、曲が変わったら入れ替わるようにふわっと
UI.artA = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, Parent = UI.artHolder })
UI.artB = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Parent = UI.artHolder })
corner(UI.artA, 14)
corner(UI.artB, 14)
UI.artNote = new("ImageLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26),
    BackgroundTransparency = 1, Image = img("note"), ImageColor3 = C.Muted, Parent = UI.artHolder,
})
UI.slot = "A"
local lastArtImage = ""
onArt(function()
    local current = Art.blur ~= "" and Art.blur or Art.large
    if current == "" or current == lastArtImage then return end
    lastArtImage = current
    UI.artNote.Visible = false
    local show, hide = UI.artB, UI.artA
    if UI.slot == "B" then show, hide = UI.artA, UI.artB end
    show.Image = current
    show.ZIndex, hide.ZIndex = 2, 1
    show.ImageTransparency = 1
    tween(show, { ImageTransparency = 0 }, 0.7, Enum.EasingStyle.Quint)
    task.delay(0.7, function()
        if lastArtImage == current then
            hide.ImageTransparency = 1
        end
    end)
    UI.slot = (UI.slot == "A") and "B" or "A"
end)

-- 曲名 (長い時はゆっくり左右に流れる)
UI.titleClip = new("Frame", {
    Position = UDim2.fromOffset(98, 20), Size = UDim2.new(1, -98 - 104, 0, 22), BackgroundTransparency = 1,
    ClipsDescendants = true, Parent = Full,
})
UI.title = text({
    Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, Text = State.Title, FontFace = F.Bold,
    TextSize = 17, TextTruncate = Enum.TextTruncate.None, Parent = UI.titleClip,
})
UI.artist = text({ Position = UDim2.fromOffset(98, 43), Size = UDim2.new(1, -98 - 104, 0, 18), Text = State.Artist, TextSize = 13, TextColor3 = C.Sub, Parent = Full })
-- 状態の行: 鳴っている時は小さなイコライザーが動く
UI.eq = new("Frame", { Position = UDim2.fromOffset(98, 67), Size = UDim2.fromOffset(14, 12), BackgroundTransparency = 1, Parent = Full })
UI.bars = {}
for i = 1, 3 do
    local b = new("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, (i - 1) * 5, 1, 0), Size = UDim2.new(0, 3, 0.3, 0),
        BorderSizePixel = 0, Parent = UI.eq,
    })
    corner(b, UDim.new(1, 0))
    UI.bars[i] = { f = b, s = spring(0.3, 18, 0.7), ph = i * 1.7 }
end
UI.status = text({ Position = UDim2.fromOffset(118, 64), Size = UDim2.new(1, -118 - 16, 0, 18), Text = "", TextSize = 11, TextColor3 = C.Muted, Parent = Full })
for _, b in ipairs(UI.bars) do b.f.BackgroundColor3 = WHITE b.f.BackgroundTransparency = 0.3 end

UI.statusUntil = 0
local function setStatus(t, isError)
    UI.status.Text = t
    UI.status.TextColor3 = isError and C.Error or C.Muted
    UI.statusUntil = os.clock() + 4
end

-- 右上: ミニ表示 / 歌詞 / 設定 (iOS のツールバーのように、ガラスのカプセルにまとめる)
UI.topCapsule = new("Frame", {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 10), Size = UDim2.fromOffset(100, 34),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, Parent = Full,
})
corner(UI.topCapsule, UDim.new(1, 0))
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.35, 0.9), Parent = stroke(UI.topCapsule, WHITE, 0.82) })
UI.topRow = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 12), Size = UDim2.fromOffset(102, 30), BackgroundTransparency = 1, Parent = Full })
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 2), Parent = UI.topRow })
UI.miniBtn = iconButton(UI.topRow, "shrink", 15, { LayoutOrder = 1 })
UI.micBtn, UI.micIcon = iconButton(UI.topRow, "mic", 16, { LayoutOrder = 2 })
UI.gearBtn, UI.gearIcon = iconButton(UI.topRow, "gear", 16, { LayoutOrder = 3 })

-- 再生位置のバー (乗せると太くなり、つまみが出る)
UI.seek = new("TextButton", { Position = UDim2.fromOffset(16, 96), Size = UDim2.new(1, -32, 0, 18), BackgroundTransparency = 1, Text = "", Parent = Full })
UI.track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = WHITE, BackgroundTransparency = 0.84, BorderSizePixel = 0, Parent = UI.seek })
corner(UI.track, UDim.new(1, 0))
UI.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = UI.track })
corner(UI.fill, UDim.new(1, 0))
UI.thumb = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = WHITE, Parent = UI.track })
corner(UI.thumb, UDim.new(1, 0))
UI.thumbScale = new("UIScale", { Scale = 0, Parent = UI.thumb })
UI.timeL = text({ Position = UDim2.fromOffset(16, 114), Size = UDim2.fromOffset(60, 14), Text = "0:00", TextSize = 11, TextColor3 = C.Muted, FontFace = F.Medium, Parent = Full })
UI.timeR = text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 114), Size = UDim2.fromOffset(60, 14), Text = "0:00", TextSize = 11, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = Full })
UI.seekHover = spring(0, 20, 0.9)
UI.seek.MouseEnter:Connect(function() UI.seekHover.t = 1 end)
UI.seek.MouseLeave:Connect(function() if not State.Seeking then UI.seekHover.t = 0 end end)
onStep(function()
    local h = UI.seekHover.x
    UI.track.Size = UDim2.new(1, 0, 0, 4 + 3 * h)
    UI.thumbScale.Scale = h
    UI.fill.BackgroundColor3 = WHITE:Lerp(accent(), h)
end)

-- 操作の段
UI.controls = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 128), Size = UDim2.new(1, -24, 0, 44), BackgroundTransparency = 1, Parent = Full })
UI.likeBtn, UI.likeIcon = iconButton(UI.controls, "heartLine", 17, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
UI.center = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(216, 44), BackgroundTransparency = 1, Parent = UI.controls })
UI.shuffleBtn, UI.shuffleIcon = iconButton(UI.center, "shuffle", 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 15, 0.5, 0) })
UI.prevBtn, UI.prevIcon = iconButton(UI.center, "prev", 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 62, 0.5, 0) })
UI.nextBtn, UI.nextIcon = iconButton(UI.center, "next", 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -62, 0.5, 0) })
UI.repeatBtn, UI.repeatIcon = iconButton(UI.center, "repeat", 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -15, 0.5, 0) })
UI.prevIcon.ImageColor3, UI.nextIcon.ImageColor3 = C.Text, C.Text
UI.repeatDot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.fromOffset(4, 4), BorderSizePixel = 0, BackgroundTransparency = 1, Parent = UI.repeatBtn })
corner(UI.repeatDot, UDim.new(1, 0))
UI.play = new("ImageButton", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(44, 44),
    Image = "", AutoButtonColor = false, Parent = UI.center,
})
corner(UI.play, UDim.new(1, 0))
-- 再生ボタン: 上質ですりガラスのようなソリッドホワイトピル (上部ハイライト光沢 & タイトなレスポンス)
UI.play.BackgroundColor3 = WHITE
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(225, 225, 235)), Parent = UI.play })
local playStroke = stroke(UI.play, WHITE, 0.35, 1)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.05, 0.65), Parent = playStroke })
UI.play.MouseEnter:Connect(function()
    tween(playStroke, { Transparency = 0.15 }, 0.12)
end)
UI.play.MouseLeave:Connect(function()
    tween(playStroke, { Transparency = 0.35 }, 0.18)
end)
UI.playIcon = new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Image = img("play"), ImageColor3 = rgb(16, 16, 20), Parent = UI.play })
UI.playIconScale = new("UIScale", { Parent = UI.playIcon })
UI.playIconSpring = spring(1, 30, 0.88)
onStep(function() UI.playIconScale.Scale = UI.playIconSpring.x end)
bounce(UI.play, nil, 1.035, 30, 0.88)
onAccent(function(a) UI.repeatDot.BackgroundColor3 = a end)

-- 音量の段: スピーカー / バー / %
UI.vol = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 176), Size = UDim2.new(1, -40, 0, 14), BackgroundTransparency = 1, Parent = Full })
UI.volIcon = new("ImageLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = img("volLow"), ImageColor3 = C.Muted, Parent = UI.vol })
UI.volHit = new("TextButton", { Position = UDim2.fromOffset(22, -3), Size = UDim2.new(1, -60, 1, 6), BackgroundTransparency = 1, Text = "", Parent = UI.vol })
UI.volTrack = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = WHITE, BackgroundTransparency = 0.86, BorderSizePixel = 0, Parent = UI.volHit })
corner(UI.volTrack, UDim.new(1, 0))
UI.volFill = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.Sub, BorderSizePixel = 0, Parent = UI.volTrack })
corner(UI.volFill, UDim.new(1, 0))
UI.volText = text({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(32, 14), Text = "50%", TextSize = 10, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = UI.vol })
UI.volSpring = spring(0.5, 20, 1)
UI.volHover = spring(0, 20, 1)
UI.volHit.MouseEnter:Connect(function() UI.volHover.t = 1 end)
UI.volHit.MouseLeave:Connect(function() UI.volHover.t = 0 end)
onStep(function()
    UI.volFill.Size = UDim2.fromScale(clamp01(UI.volSpring.x), 1)
    UI.volTrack.Size = UDim2.new(1, 0, 0, 3 + 2 * UI.volHover.x)
    UI.volFill.BackgroundColor3 = C.Sub:Lerp(accent(), UI.volHover.x)
end)

-- ---- ミニ表示 ----
UI.mArt = new("ImageButton", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = C.Raised, Image = "", ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, Parent = Mini })
corner(UI.mArt, 11)
bounce(UI.mArt, nil, 1.05)
onArt(function() if Art.thumb ~= "" then UI.mArt.Image = Art.thumb end end)
-- アートに乗せると「広げる」の印が出る (押すとフル表示に戻る)
UI.mExpand = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 3, Parent = UI.mArt })
corner(UI.mExpand, 11)
UI.mExpandIcon = new("ImageLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
    BackgroundTransparency = 1, Image = img("expand"), ImageColor3 = WHITE, ImageTransparency = 1, ZIndex = 4, Parent = UI.mExpand,
})
UI.mArt.MouseEnter:Connect(function()
    tween(UI.mExpand, { BackgroundTransparency = 0.45 }, 0.2)
    tween(UI.mExpandIcon, { ImageTransparency = 0 }, 0.2)
end)
UI.mArt.MouseLeave:Connect(function()
    tween(UI.mExpand, { BackgroundTransparency = 1 }, 0.25)
    tween(UI.mExpandIcon, { ImageTransparency = 1 }, 0.25)
end)
UI.mTitle = text({ Position = UDim2.fromOffset(64, 13), Size = UDim2.new(1, -64 - 96, 0, 18), Text = State.Title, FontFace = F.Bold, TextSize = 14, Parent = Mini })
UI.mArtist = text({ Position = UDim2.fromOffset(64, 32), Size = UDim2.new(1, -64 - 96, 0, 16), Text = State.Artist, TextSize = 12, TextColor3 = C.Sub, Parent = Mini })
UI.mPlay, UI.mPlayIcon = iconButton(Mini, "play", 18, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -50, 0.5, 0) })
UI.mPlayIcon.ImageColor3 = C.Text
UI.mNext, UI.mNextIcon = iconButton(Mini, "next", 18, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0) })
UI.mNextIcon.ImageColor3 = C.Text
UI.mBar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 64, 1, -8), Size = UDim2.new(1, -64 - 96, 0, 2), BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = Mini })
corner(UI.mBar, UDim.new(1, 0))
UI.mFill = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = UI.mBar })
corner(UI.mFill, UDim.new(1, 0))
onAccent(function(a) UI.mFill.BackgroundColor3 = a end)

local function setMini(on, instant)
    Settings.Mini = on
    local s = on and MINI or FULL
    sizeW.t, sizeH.t = s.X, s.Y
    if instant then sizeW.x, sizeH.x = s.X, s.Y end
    -- 角も一緒に丸くなって、カードがカプセルへ溶けるように
    local r = on and RADIUS_MINI or RADIUS_FULL
    glassRadius(CardGlass, r, instant and 0 or 0.5)
    cardShadowRadius(r, instant and 0 or 0.5)
    FullPop:Set(not on)
    MiniPop:Set(on)
    saveSettings()
end

-- ===================================================================
-- お知らせの島 (画面の上の真ん中。曲が変わった時・音量・Island の歌詞)
-- ===================================================================
local Island = {}
do
    -- ふだんは Aozora Library の再表示ボタンと重ならないよう少し下に置く。
    -- LarpHUB などが島を「借りている」間は、そのボタンの代わりになるので、いちばん上へ上がる
    local TOP_ALONE, TOP_HOSTED = 58, 14
    local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, TOP_ALONE), Size = UDim2.fromOffset(180, 38), BackgroundTransparency = 1, Parent = Gui })
    local p = pop(holder, { from = 0.88, dy = -8, speed = 26, damp = 0.88 })
    local pill = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(4, 4, 6), BackgroundTransparency = 0.02, Parent = p.body })
    corner(pill, UDim.new(1, 0))
    -- 縁は上だけかすかに光る (黒いガラスの島)
    local pillStroke = stroke(pill, WHITE, 0.7)
    new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.3, 0.95), Parent = pillStroke })
    local art = new("ImageLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = C.Raised, Image = "", ScaleType = Enum.ScaleType.Crop, Parent = pill })
    corner(art, UDim.new(1, 0))
    local label = text({ Position = UDim2.fromOffset(40, 0), Size = UDim2.new(0, 460, 1, 0), Text = "", FontFace = F.Bold, TextSize = 14, Parent = pill })
    local sub = text({ Position = UDim2.fromOffset(40, 0), Size = UDim2.new(0, 460, 1, 0), Text = "", TextSize = 12, TextColor3 = C.Sub, TextTransparency = 1, Parent = pill })
    -- 右の小さな波
    local wave = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(16, 14), BackgroundTransparency = 1, Parent = pill })
    local bars = {}
    for i = 1, 4 do
        local b = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, (i - 1) * 4, 0.5, 0), Size = UDim2.new(0, 2, 0.3, 0), BorderSizePixel = 0, Parent = wave })
        corner(b, UDim.new(1, 0))
        bars[i] = b
    end
    for _, b in ipairs(bars) do b.BackgroundColor3 = WHITE b.BackgroundTransparency = 0.25 end
    -- 島を押した時 (借りている側の onClick を呼ぶ)
    local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5, Parent = pill })
    local w = spring(180, 13, 0.88)
    local token = 0
    local showing = "" -- いま出しているもの: "flash" / "lyric" / "rest" / ""
    Island.persistent = nil -- Island の歌詞 (ずっと出しておく文字)
    Island.host = nil -- 島を借りているスクリプト { name, image, onClick }
    Island.rest = false -- 借りている側が「休んでいる時の表示」を出したいか

    local function setText(main, subText)
        -- 前の文字は上へ抜けて消え、新しい文字は少し下から浮かんでくる
        local y = subText and subText ~= "" and -7 or 0
        tween(label, { TextTransparency = 1, Position = UDim2.fromOffset(40, label.Position.Y.Offset - 6) }, 0.16, Enum.EasingStyle.Sine)
        tween(sub, { TextTransparency = 1 }, 0.16)
        task.delay(0.16, function()
            label.Text = main or ""
            sub.Text = subText or ""
            label.Position = UDim2.fromOffset(40, y + 8)
            sub.Position = UDim2.fromOffset(40, 17)
            tween(label, { TextTransparency = 0, Position = UDim2.fromOffset(40, y) }, 0.55, Enum.EasingStyle.Quint)
            tween(sub, { TextTransparency = (subText and subText ~= "") and 0 or 1, Position = UDim2.fromOffset(40, 9) }, 0.6, Enum.EasingStyle.Quint)
        end)
    end
    -- お知らせが終わった後に戻る所: 歌詞 → 借りている側の表示 → しまう
    local function settle()
        if Island.persistent then
            art.Image = Art.thumb or ""
            if showing ~= "lyric" then setText(Island.persistent, nil) end
            showing = "lyric"
            p:Set(true)
        elseif Island.host and Island.rest then
            art.Image = Island.host.image or ""
            if showing ~= "rest" then setText(Island.host.name, State.Playing and State.Title or nil) end
            showing = "rest"
            p:Set(true)
        else
            showing = ""
            p:Set(false)
        end
    end
    -- しばらく出して消す
    --   image を渡すと、その間だけジャケットの所にその絵を出す (LarpHUB のお知らせなど)
    function Island:Flash(main, subText, duration, image)
        token += 1
        local my = token
        showing = "flash"
        p:Set(true)
        setText(main, subText)
        art.Image = image or Art.thumb or ""
        task.delay(duration or 3, function()
            if token == my then settle() end
        end)
    end
    function Island:SetPersistent(line)
        local changed = Island.persistent ~= line
        Island.persistent = line
        if line and changed and showing ~= "flash" then
            showing = "lyric"
            art.Image = Art.thumb or ""
            p:Set(true)
            setText(line, nil)
        elseif not line and showing == "lyric" then
            settle()
        end
    end
    function Island:Hide()
        Island.persistent = nil
        if showing ~= "flash" then settle() end
    end
    -- 島を借りる / 返す (nil で返す)
    function Island:SetHost(h)
        Island.host = h
        if not h then Island.rest = false end
        tween(holder, { Position = UDim2.new(0.5, 0, 0, h and TOP_HOSTED or TOP_ALONE) }, 0.45, Enum.EasingStyle.Quint)
        if showing ~= "flash" then showing = "" settle() end
    end
    function Island:SetRest(on)
        Island.rest = on == true
        if showing ~= "flash" then settle() end
    end
    hit.MouseButton1Click:Connect(function()
        local h = Island.host
        if h and type(h.onClick) == "function" then task.spawn(h.onClick) end
    end)
    hit.MouseEnter:Connect(function() if Island.host then tween(pillStroke, { Transparency = 0.35 }, 0.2) end end)
    hit.MouseLeave:Connect(function() tween(pillStroke, { Transparency = 0.7 }, 0.3) end)
    onArt(function() if showing ~= "rest" then art.Image = Art.thumb end end)
    onStep(function()
        local need = math.max(label.TextBounds.X, sub.Text ~= "" and sub.TextBounds.X or 0)
        w.t = math.clamp(need + 40 + 44, 150, 540)
        holder.Size = UDim2.fromOffset(math.floor(w.x + 0.5), 38)
        local t = os.clock()
        for i, b in ipairs(bars) do
            local h = State.Playing and (0.3 + 0.7 * math.abs(math.sin(t * (3 + i * 0.7) + i))) or 0.25
            b.Size = UDim2.new(0, 2, h, 0)
        end
    end)
end

-- ===================================================================
-- Spotify
-- ===================================================================
local function token() return (Settings.Token or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^Bearer%s+", "") end

local function callSpotify(method, endpoint, query, body)
    if not httpRequest or token() == "" then return nil end
    local url = "https://api.spotify.com/v1" .. endpoint
    if query and next(query) then
        local parts = {}
        for k, v in pairs(query) do table.insert(parts, k .. "=" .. HttpService:UrlEncode(tostring(v))) end
        url = url .. "?" .. table.concat(parts, "&")
    end
    local headers = { Authorization = "Bearer " .. token() }
    local opt = { Url = url, Method = method, Headers = headers }
    if body ~= nil then
        headers["Content-Type"] = "application/json"
        opt.Body = HttpService:JSONEncode(body)
    elseif method == "PUT" or method == "POST" then
        headers["Content-Length"] = "0"
    end
    local ok, res = pcall(httpRequest, opt)
    if not ok or not res then return nil end
    if res.StatusCode == 401 then
        setStatus(T.tokenExpired, true)
    elseif res.StatusCode == 403 and method ~= "GET" then
        setStatus(T.premiumRequired, true)
    elseif res.StatusCode == 404 and endpoint:find("^/me/player") then
        setStatus(T.noDevice, true)
    end
    return res
end
local function okRes(res) return res and (res.StatusCode == 200 or res.StatusCode == 204) end

-- ===================================================================
-- 歌詞の取得 (Spotify → LRCLIB の順)
-- ===================================================================
local function parseLrc(lrc)
    local lines = {}
    for line in lrc:gmatch("[^\r\n]+") do
        -- 1 行に時刻が複数付いていることもある
        local body = line:gsub("%[%d+:%d+%.?%d*%]", "")
        body = body:gsub("^%s+", ""):gsub("%s+$", "")
        for m, s in line:gmatch("%[(%d+):(%d+%.?%d*)%]") do
            table.insert(lines, { t = (tonumber(m) * 60 + tonumber(s)) * 1000, text = body })
        end
    end
    table.sort(lines, function(a, b) return a.t < b.t end)
    -- 空の行は「間奏」として残す (♪ を出す)
    local out = {}
    for _, l in ipairs(lines) do
        if l.text == "" then l.text = "♪" end
        if not (out[#out] and out[#out].text == "♪" and l.text == "♪") then table.insert(out, l) end
    end
    return out
end
local function parsePlain(plain)
    local raw = {}
    for line in plain:gmatch("[^\r\n]+") do
        local s = line:gsub("^%s+", ""):gsub("%s+$", "")
        if s ~= "" then table.insert(raw, s) end
    end
    local lines = {}
    local step = State.DurationMs / (#raw + 1)
    for i, s in ipairs(raw) do table.insert(lines, { t = i * step, text = s }) end
    return lines
end

-- 曲名を検索しやすく整える (カッコの中・「 - 」の後ろ・feat. などを外す)
-- (「〜」「—」などは複数バイトの文字なので、[...] の文字の集まりには入れず 1 つずつ探す。
--  集まりに入れると、日本語の文字の一部のバイトにも当たって曲名が途中で切れてしまう)
local function cleanTitle(title)
    local s = tostring(title or ""):gsub("　", " ")
    for _, pat in ipairs({ "%b()", "%b[]", "%b{}", "（.-）", "【.-】", "「.-」", "『.-』", "［.-］", "〔.-〕", "〈.-〉", "《.-》", "〜.-〜", "～.-～" }) do
        s = s:gsub(pat, "")
    end
    for _, sep in ipairs({ " - ", " – ", " — ", " ~ ", " 〜", " ～", " / " }) do
        local i = s:find(sep, 1, true)
        if i and i > 1 then s = s:sub(1, i - 1) end
    end
    for _, pat in ipairs({ "%s+[Ff][Rr][Oo][Mm]%s+.*$", "%s+[Tt][Vv]%s+[Ss][Ii][Zz][Ee].*$", "%s+[Ff][Ee][Aa][Tt]%.?%s.*$", "%s+[Ff][Tt]%.%s.*$" }) do
        s = s:gsub(pat, "")
    end
    s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return s ~= "" and s or tostring(title or "")
end
local function cleanArtist(artist)
    local s = tostring(artist or ""):gsub("　", " ")
    s = s:split(",")[1] or s
    s = s:gsub("%b()", ""):gsub("（.-）", ""):gsub("%s+[Ff][Ee][Aa][Tt]%.?.*$", "")
    s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return s ~= "" and s or tostring(artist or "")
end
-- 名前を比べやすい形にする: 全角の英数字を半角に、小文字に、空白と記号を外す
-- (「ＹＯＡＳＯＢＩ」と「YOASOBI」、「夜に駆ける」と「夜に駆ける 」などを同じに扱う)
local JP_MARKS = { "・", "、", "。", "「", "」", "『", "』", "【", "】", "〜", "～", "♪", "☆", "★", "…", "’", "‘", "“", "”", "‐", "―" }
local function squash(s)
    s = tostring(s or "")
    local ok, out = pcall(function()
        local b = {}
        for _, c in utf8.codes(s) do
            if c >= 0xFF01 and c <= 0xFF5E then c = c - 0xFEE0 elseif c == 0x3000 then c = 32 end
            b[#b + 1] = utf8.char(c)
        end
        return table.concat(b)
    end)
    if ok then s = out end
    s = s:lower():gsub("[%s%p]", "")
    for _, m in ipairs(JP_MARKS) do s = s:gsub(m, "") end
    return s
end
-- 2 つの名前が同じものか: 2 = 同じ / 1 = 片方がもう片方を含む (短すぎる名前は数えない) / 0 = 違う
local function nameMatch(a, b)
    if a == "" or b == "" then return 0 end
    if a == b then return 2 end
    if #a >= 4 and #b >= 4 and (a:find(b, 1, true) or b:find(a, 1, true)) then return 1 end
    return 0
end

local UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"
local function getJson(url, headers)
    if not httpRequest then return nil end
    local ok, res = pcall(httpRequest, { Url = url, Method = "GET", Headers = headers or { ["User-Agent"] = UA, Accept = "application/json" } })
    if not (ok and res and res.StatusCode == 200 and res.Body and res.Body ~= "") then return nil end
    local okj, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
    return okj and data or nil
end

-- 住んでいる場所に応じた曲名・アーティスト名を Spotify に聞く
local function nativeNames(id)
    if token() == "" or id == "" then return nil end
    local m = isJP and "market=JP" or ("market=" .. (userCountry or "US"))
    local l = isJP and "ja" or "en"
    local data = getJson("https://api.spotify.com/v1/tracks/" .. id .. "?" .. m,
        { Authorization = "Bearer " .. token(), ["Accept-Language"] = l, Accept = "application/json" })
    if type(data) ~= "table" then return nil end
    local artists = {}
    for _, a in ipairs(data.artists or {}) do table.insert(artists, a.name) end
    return { title = data.name, artist = table.concat(artists, ", "), album = data.album and data.album.name }
end

-- NetEase の歌詞から、頭の「作词 : 〜」「作曲 : 〜」のようなクレジットの行を外す
local function stripCredits(lines)
    local out = {}
    for _, l in ipairs(lines) do
        local t = l.text
        local low = t:lower()
        local credit = (t:find("^[^%s]+%s*[:：]") or t:find("^[^%s]+%s+[:：]"))
            and (t:find("作") or t:find("编") or t:find("編") or t:find("制作") or t:find("混音") or t:find("母带")
                or low:find("lyric") or low:find("compos") or low:find("produc") or low:find("arrang") or low:find("mix"))
        if not credit then table.insert(out, l) end
    end
    return out
end

-- 歌詞を探す
--   ・Spotify の英語名と日本語名の両方で、LRCLIB と NetEase を探す
--   ・候補は「曲名が合う」ことが必須。そのうえで「アーティストが合う」か「長さがほぼ同じ」こと
--     (前は長さが近いだけで別の曲の歌詞を拾うことがあった。合う物が無ければ、間違った歌詞は出さない)
--   ・時間付きの歌詞は、長さの違いが 3 秒以内の物だけ (ライブ版などの別バージョンを避ける)
local NE_HEADERS = { ["User-Agent"] = UA, Referer = "https://music.163.com/", Accept = "application/json" }
local function fetchLyrics(info, id)
    if LyricsCache[id] then return LyricsCache[id] end
    local durS = info.durationMs / 1000
    local enc = function(s) return HttpService:UrlEncode(s) end

    -- 1. Spotify の歌詞 (Web プレイヤー用のトークンの時だけ取れる。取れればいちばん正確)
    if token() ~= "" then
        local markets = isJP and { "from_token", "JP" } or { "from_token", userCountry or "US", "US" }
        for _, market in ipairs(markets) do
            local data = getJson("https://spclient.wg.spotify.com/color-lyrics/v2/track/" .. id .. "?format=json&market=" .. market,
                { Authorization = "Bearer " .. token(), ["App-Platform"] = "WebPlayer", ["User-Agent"] = UA })
            if data and data.lyrics and type(data.lyrics.lines) == "table" and #data.lyrics.lines > 0 then
                local lines = {}
                for _, l in ipairs(data.lyrics.lines) do
                    local w = l.words or ""
                    if w == "" or w == "♪" then w = "♪" end
                    table.insert(lines, { t = tonumber(l.startTimeMs) or 0, text = w })
                end
                local synced = data.lyrics.syncType == "LINE_SYNCED" or data.lyrics.syncType == "SYLLABLE_SYNCED"
                local r = { lines = lines, synced = synced, source = "Spotify" }
                LyricsCache[id] = r
                return r
            end
        end
    end

    -- 探す名前: Spotify の表示名 + 日本語名 (違う時だけ)。それぞれ整えた形と元の形
    local titles, artists, queries = {}, {}, {}
    local seenT, seenA, seenQ = {}, {}, {}
    local function addName(list, seen, s)
        local k = squash(s)
        if k ~= "" and not seen[k] then seen[k] = true table.insert(list, k) end
    end
    local function addQuery(q)
        q = tostring(q or ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if q ~= "" and not seenQ[q] then seenQ[q] = true table.insert(queries, q) end
    end
    local names = { { title = info.title, artist = info.artist, album = info.album } }
    local native = nativeNames(id)
    if native and native.title and (squash(native.title) ~= squash(info.title) or squash(native.artist) ~= squash(info.artist)) then
        table.insert(names, 1, native) -- 日本語名を先に探す
    end
    for _, n in ipairs(names) do
        local ct, ca = cleanTitle(n.title), cleanArtist(n.artist)
        addName(titles, seenT, n.title)
        addName(titles, seenT, ct)
        for _, a in ipairs(tostring(n.artist or ""):split(",")) do addName(artists, seenA, a) end
        addName(artists, seenA, ca)
        addQuery(ct .. " " .. ca)
    end
    for _, n in ipairs(names) do addQuery(cleanTitle(n.title)) end

    -- 候補を比べる
    local function judge(trackName, artistName, durationS, isSynced)
        local tn, an = squash(trackName), squash(artistName)
        local tm, am = 0, 0
        for _, w in ipairs(titles) do tm = math.max(tm, nameMatch(tn, w)) end
        for _, w in ipairs(artists) do
            if an ~= "" and an:find(w, 1, true) then am = 2 break end
            am = math.max(am, nameMatch(an, w))
        end
        local dd = tonumber(durationS) and math.abs(tonumber(durationS) - durS) or 99
        if tm == 0 then return nil end -- 曲名が違う物は使わない
        if am == 0 and not (tm == 2 and dd <= 1.5) then return nil end -- アーティストも長さも合わない物は使わない
        local synced = isSynced and dd <= 3
        local score = (synced and 100 or 0) + tm * 25 + am * 25 + math.max(0, 30 - dd * 6)
        return score, synced
    end
    local best, bestScore = nil, -1
    local function offer(score, synced, getLines, source)
        if score and score > bestScore then
            bestScore = score
            best = { synced = synced, get = getLines, source = source }
        end
    end
    local function strong() return best and best.synced and bestScore >= 170 end

    -- 2. LRCLIB
    local base = "https://lrclib.net/api/"
    local seenL = {}
    local function considerL(it)
        if type(it) ~= "table" or (it.id and seenL[it.id]) then return end
        if it.id then seenL[it.id] = true end
        if it.instrumental then return end
        local hasSynced = type(it.syncedLyrics) == "string" and it.syncedLyrics ~= ""
        local hasPlain = type(it.plainLyrics) == "string" and it.plainLyrics ~= ""
        if not hasSynced and not hasPlain then return end
        local score, synced = judge(it.trackName, it.artistName, it.duration, hasSynced)
        if not score then return end
        if not synced and not hasPlain then return end
        offer(score, synced, function()
            if synced then return parseLrc(it.syncedLyrics) end
            return parsePlain(it.plainLyrics)
        end, "LRCLIB")
    end
    for _, n in ipairs(names) do
        if strong() then break end
        considerL(getJson(("%sget?track_name=%s&artist_name=%s&album_name=%s&duration=%d"):format(
            base, enc(n.title or ""), enc(cleanArtist(n.artist)), enc(n.album or ""), math.floor(durS + 0.5))))
        if not strong() then
            considerL(getJson(("%sget?track_name=%s&artist_name=%s&duration=%d"):format(
                base, enc(cleanTitle(n.title)), enc(cleanArtist(n.artist)), math.floor(durS + 0.5))))
        end
    end
    for _, q in ipairs(queries) do
        if strong() then break end
        local list = getJson(base .. "search?q=" .. enc(q))
        if type(list) == "table" then for _, it in ipairs(list) do considerL(it) end end
    end

    -- 3. NetEase Cloud Music (日本・韓国・中国の曲に強い)。LRCLIB で時間付きが見つからない時だけ
    if not (best and best.synced) then
        local cands, seenN = {}, {}
        for _, q in ipairs(queries) do
            local data = getJson("https://music.163.com/api/search/get/web?type=1&limit=15&offset=0&s=" .. enc(q), NE_HEADERS)
            local songs = data and data.result and data.result.songs
            if type(songs) == "table" then
                for _, s in ipairs(songs) do
                    if s.id and not seenN[s.id] then
                        seenN[s.id] = true
                        local an = {}
                        for _, ar in ipairs(s.artists or {}) do table.insert(an, ar.name or "") end
                        local score, synced = judge(s.name, table.concat(an, " "), tonumber(s.duration) and s.duration / 1000, true)
                        if score and synced then table.insert(cands, { id = s.id, score = score }) end
                    end
                end
            end
            if #cands >= 3 then break end
        end
        table.sort(cands, function(a, b) return a.score > b.score end)
        for i = 1, math.min(#cands, 3) do
            local data = getJson("https://music.163.com/api/song/lyric?lv=1&kv=1&tv=-1&id=" .. cands[i].id, NE_HEADERS)
            local lrc = data and data.lrc and data.lrc.lyric
            if type(lrc) == "string" and lrc:find("%[%d+:%d+") then
                local lines = stripCredits(parseLrc(lrc))
                if #lines >= 4 then
                    offer(cands[i].score, true, function() return lines end, "NetEase")
                    break
                end
            end
        end
    end

    local r
    if best then
        local ok, lines = pcall(best.get)
        if ok and type(lines) == "table" and #lines > 0 then r = { lines = lines, synced = best.synced, source = best.source } end
    end
    r = r or { lines = {}, synced = false, source = "" }
    -- 見つからなかった時は覚えない (通信の失敗かもしれないので、次にこの曲になった時にまた探す)
    if #r.lines > 0 then LyricsCache[id] = r end
    return r
end
-- ===================================================================
-- 歌詞の表示 (4 種類)。どれも Set(lines) / Show(on) / Update(idx, p, changed) を持つ
-- ===================================================================
local Lyrics = {}
local SIZES = { 0.85, 1, 1.2 }
local function sizeMul() return SIZES[Settings.LyricsSize] or 1 end

-- 時刻 → 今の行と、その行の中の進み具合 (0〜1)
local function lyricAt(ms)
    local lines = State.Lines
    -- 時間の無い歌詞は、行を時間で進めない (行の数で割って出すと、ずれた歌詞になるため)
    if #lines == 0 or not State.Synced then return 0, 0 end
    local idx = 0
    for i = #lines, 1, -1 do
        if ms >= lines[i].t then idx = i break end
    end
    if idx == 0 then return 0, clamp01(ms / math.max(lines[1].t, 1)) end
    local start = lines[idx].t
    local stop = lines[idx + 1] and lines[idx + 1].t or State.DurationMs
    return idx, clamp01((ms - start) / math.max(stop - start, 1))
end

local function seekTo(ms)
    ms = math.clamp(math.floor(ms), 0, State.DurationMs)
    setProgress(ms)
    -- Spotify 側に反映されるまでの少しの間は、古い位置で上書きしない
    Clock.guardUntil = os.clock() + 1.5
    task.spawn(callSpotify, "PUT", "/me/player/seek", { position_ms = ms })
end

-- ===================================================================
-- 歌詞の見た目の効果 (設定の Visuals で個別に ON / OFF)
-- ===================================================================
local FX = {}

-- 効果はどれも白だけで、控えめに (色を足すと安っぽくなるので、明るさの差だけで見せる)

-- 舞う塵: ごく小さな白い点が、ゆっくり漂いながら瞬く。上下の端では消えるので、急に現れたりしない
-- gate: 表示されている間だけ true を返す関数 (隠れている間は動かさない)
function FX.particles(parent, n, z, gate)
    local list = {}
    for i = 1, n do
        local s = (i % 4 == 0) and 3 or 2
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(s, s), BackgroundColor3 = WHITE, BorderSizePixel = 0,
            BackgroundTransparency = 1, ZIndex = z or 5, Parent = parent,
        })
        corner(f, UDim.new(1, 0))
        list[i] = { f = f, x = math.random(), y = math.random(), sp = 0.006 + math.random() * 0.012, ph = math.random() * 6.3, tw = 0.4 + math.random() * 0.8 }
    end
    local fade = spring(0, 3, 1)
    local speed = spring(0.3, 2, 1)
    onStep(function(dt)
        if gate and not gate() then return end
        fade.t = Settings.Particles and 1 or 0
        if fade.x < 0.01 and fade.t == 0 then
            for _, d in ipairs(list) do d.f.Visible = false end
            return
        end
        speed.t = State.Playing and 1 or 0.3
        local t = os.clock()
        for _, d in ipairs(list) do
            d.f.Visible = true
            d.y = d.y - d.sp * dt * speed.x
            if d.y < -0.02 then d.y, d.x = 1.02, math.random() end
            d.f.Position = UDim2.new(d.x, math.sin(t * 0.35 + d.ph) * 18, d.y, 0)
            local edge = math.sin(clamp01(d.y) * math.pi) -- 上下の端で 0
            local twinkle = 0.5 + 0.5 * math.sin(t * d.tw + d.ph)
            d.f.BackgroundTransparency = 1 - fade.x * edge * (0.08 + 0.22 * twinkle)
        end
    end)
end

-- 音の線: 細い白い線を中央から上下対称に並べた、静かな波形。真ん中ほど明るく、端は消えていく
-- (曲の音そのものではなく、再生中に動く飾り。止めると細い 1 本の線に戻る)
function FX.bars(parent, n, props, gate)
    local box = new("Frame", props)
    box.BackgroundTransparency = 1
    local list = {}
    for i = 1, n do
        local x = (i - 0.5) / n
        local env = math.sin(x * math.pi) ^ 1.6
        local b = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.5), Size = UDim2.new(0, 2, 0, 2),
            BackgroundColor3 = WHITE, BorderSizePixel = 0, BackgroundTransparency = 1 - 0.55 * env, Parent = box,
        })
        corner(b, UDim.new(1, 0))
        list[i] = { f = b, h = 0, env = env, a = 1.1 + math.random() * 1.4, b = 0.5 + math.random() * 0.9, ph = math.random() * 6.3 }
    end
    onStep(function(dt)
        box.Visible = Settings.Visualizer
        if not box.Visible or (gate and not gate()) then return end
        local t = os.clock()
        for _, d in ipairs(list) do
            local target = 0
            if State.Playing then
                target = d.env * (0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * d.a + d.ph)) * (0.6 + 0.4 * math.sin(t * d.b + d.ph * 2)))
            end
            d.h = d.h + (target - d.h) * math.min(1, dt * 6)
            d.f.Size = UDim2.new(0, 2, d.h, 2)
        end
    end)
    return box
end

-- 流れる行: 1 語ずつ (日本語は 1 文字ずつ)、少しずつ時間差をつけて下からふわっと浮かび上がる。
-- 塗りも語ごとに順に進み、消える時は前の語から順に上へ抜けていく
local function splitTokens(str)
    local tokens = {}
    local words = string.split(str, " ")
    for wi, w in ipairs(words) do
        if w ~= "" then
            local n = utf8.len(w)
            if n and n > 1 and w:find("[\128-\255]") then
                -- 日本語など: 1 文字ずつ。混ざっている英数字はひとかたまりのまま
                local buf = ""
                for _, cp in utf8.codes(w) do
                    if cp < 128 then
                        buf = buf .. utf8.char(cp)
                    else
                        if buf ~= "" then table.insert(tokens, { text = buf }) buf = "" end
                        table.insert(tokens, { text = utf8.char(cp) })
                    end
                end
                if buf ~= "" then table.insert(tokens, { text = buf }) end
            else
                table.insert(tokens, { text = w })
            end
            if wi < #words then tokens[#tokens].gap = true end
        end
    end
    return tokens
end

function FX.flow(parent, str, o)
    o = o or {}
    local size = o.size or 30
    local lineH = math.floor(size * 1.32)
    local rise = math.floor(size * 0.45)
    local wipeOn = o.wipe ~= false
    local dim = o.dim or 0.6
    local box = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = parent,
    })
    -- 下に薄い文字の段、上に塗りの段を重ねる (同じ並べ方なので、語の位置はぴったり揃う)
    local function row(z)
        local r = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = z, Parent = box })
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center, Wraps = true, SortOrder = Enum.SortOrder.LayoutOrder, Parent = r,
        })
        return r
    end
    local baseRow, fillRow = row(1), row(2)
    -- 影: 縁取りの代わりに、真下へ 2px ずらした薄い黒い文字 (明るい背景の上でも読める)
    local shadowRow = o.shadow and row(0)
    if shadowRow then shadowRow.Position = UDim2.fromOffset(0, 2) end
    local tokens = splitTokens(str)
    local total = 0
    local function word(r, tk, order, z, isFill)
        local l = new("TextLabel", {
            Size = UDim2.fromOffset(0, lineH), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
            Text = tk.text, FontFace = o.font or F.Heavy, TextSize = size, TextColor3 = WHITE, TextTransparency = 1,
            LayoutOrder = order, ZIndex = z, Parent = r,
        })
        -- 上下の余白を逆向きに付けて、文字だけを下へずらしておく (ここから 0 へ戻すと浮かび上がる)
        local pad = new("UIPadding", { PaddingTop = UDim.new(0, rise), PaddingBottom = UDim.new(0, -rise), Parent = l })
        return l, pad
    end
    for i, tk in ipairs(tokens) do
        tk.len = math.max(utf8.len(tk.text) or #tk.text, 1)
        tk.c0 = total
        total = total + tk.len
        tk.base, tk.basePad = word(baseRow, tk, i * 2, 1, false)
        tk.fill, tk.fillPad = word(fillRow, tk, i * 2, 2, true)
        if shadowRow then
            tk.shadow, tk.shadowPad = word(shadowRow, tk, i * 2, 0, false)
            tk.shadow.TextColor3 = BLACK
        end
        tk.grad = new("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }),
            Offset = Vector2.new(-0.6, 0), Parent = tk.fill,
        })
        if tk.gap then
            for _, r in ipairs({ baseRow, fillRow, shadowRow }) do
                new("Frame", { Size = UDim2.fromOffset(math.floor(size * 0.27), lineH), BackgroundTransparency = 1, LayoutOrder = i * 2 + 1, Parent = r })
            end
        end
    end
    total = math.max(total, 1)

    -- 出てくる: 前の語から順に、少し遅れて浮かび上がる (長い行ほど間隔を詰める)
    local stagger = math.min(0.045, 0.6 / math.max(#tokens, 1))
    local alive = true
    for i, tk in ipairs(tokens) do
        task.delay((i - 1) * stagger, function()
            if not alive or not box.Parent then return end
            for _, pd in ipairs({ tk.basePad, tk.fillPad, tk.shadowPad }) do
                tween(pd, { PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 0) }, 0.7, Enum.EasingStyle.Quint)
            end
            tween(tk.base, { TextTransparency = wipeOn and dim or 0 }, 0.6, Enum.EasingStyle.Sine)
            tween(tk.fill, { TextTransparency = wipeOn and 0 or 1 }, 0.6, Enum.EasingStyle.Sine)
            if tk.shadow then tween(tk.shadow, { TextTransparency = 0.72 }, 0.6, Enum.EasingStyle.Sine) end
        end)
    end

    local f = { box = box }
    -- 塗り: 行の進み具合 (0〜1) を文字数で語に割り振り、語ごとに左から塗る
    function f.set(p)
        if not wipeOn then return end
        local at = clamp01(p) * total
        for _, tk in ipairs(tokens) do
            local lp = clamp01((at - tk.c0) / tk.len)
            tk.grad.Offset = Vector2.new(lp * 1.2 - 0.6, 0)
        end
    end
    -- 消える: 前の語から順に、少し上へ抜けながら薄くなる
    function f.exit()
        alive = false
        local step = math.min(0.022, 0.3 / math.max(#tokens, 1))
        for i, tk in ipairs(tokens) do
            task.delay((i - 1) * step, function()
                if not box.Parent then return end
                for _, pd in ipairs({ tk.basePad, tk.fillPad, tk.shadowPad }) do
                    tween(pd, { PaddingTop = UDim.new(0, -rise * 0.7), PaddingBottom = UDim.new(0, rise * 0.7) }, 0.45, Enum.EasingStyle.Quint)
                end
                tween(tk.base, { TextTransparency = 1 }, 0.35, Enum.EasingStyle.Sine)
                tween(tk.fill, { TextTransparency = 1 }, 0.35, Enum.EasingStyle.Sine)
                if tk.shadow then tween(tk.shadow, { TextTransparency = 1 }, 0.3) end
            end)
        end
        task.delay(#tokens * step + 0.5, function() box:Destroy() end)
    end
    return f
end

-- 塗り: 文字の上に同じ文字を重ね、透明度のグラデーションの境目を進み具合 (0〜1) に合わせて右へ動かす
function FX.wipe(lbl, color)
    local o = new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = lbl.Text, FontFace = lbl.FontFace,
        TextSize = lbl.TextSize, TextColor3 = color or WHITE, TextWrapped = lbl.TextWrapped,
        TextXAlignment = lbl.TextXAlignment, TextYAlignment = lbl.TextYAlignment, TextTransparency = 0,
        ZIndex = lbl.ZIndex + 1, Parent = lbl,
    })
    local g = new("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.46, 0), NumberSequenceKeypoint.new(0.54, 1), NumberSequenceKeypoint.new(1, 1) }),
        Offset = Vector2.new(-0.56, 0), Parent = o,
    })
    return {
        label = o,
        set = function(p)
            -- 文字のある範囲だけを塗る (中央寄せで枠より文字が短い時も、文字の頭から始まる)
            local W = math.max(lbl.AbsoluteSize.X, 1)
            local tb = math.min(lbl.TextBounds.X, W)
            local start = 0
            if lbl.TextXAlignment == Enum.TextXAlignment.Center then start = (W - tb) / 2 / W
            elseif lbl.TextXAlignment == Enum.TextXAlignment.Right then start = (W - tb) / W end
            local span = tb / W
            local frac = (start - 0.05) + clamp01(p) * (span + 0.1)
            g.Offset = Vector2.new(frac - 0.5, 0)
        end,
    }
end

-- 間奏の 3 つの点: 次の行までの残りに合わせて 1 つずつ灯り、ふわっと呼吸する
function FX.dots(parent, size, z)
    local box = new("Frame", { Size = UDim2.fromOffset(size * 4, size * 1.6), BackgroundTransparency = 1, ZIndex = z, Parent = parent })
    local list = {}
    for i = 1, 3 do
        local d = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, size * 0.6 + (i - 1) * size * 1.4, 0.5, 0),
            Size = UDim2.fromOffset(size, size), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, ZIndex = z, Parent = box,
        })
        corner(d, UDim.new(1, 0))
        list[i] = { f = d, s = new("UIScale", { Parent = d }) }
    end
    return {
        box = box,
        set = function(p, active)
            local t = os.clock()
            local breath = 1 + 0.12 * math.sin(t * 3.2)
            for i, d in ipairs(list) do
                local lit = active and clamp01(p * 3 - (i - 1)) or 0
                d.f.BackgroundTransparency = 0.72 - 0.72 * lit
                d.s.Scale = (0.8 + 0.25 * lit) * (active and breath or 1)
            end
        end,
    }
end

-- ---- 1. Panel: カードの上のスクロール歌詞 ----
do
    local H = 250
    local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -12), Size = UDim2.new(1, 0, 0, H), BackgroundTransparency = 1, Parent = Root })
    local p = pop(holder, { from = 0.95, dy = 18 })
    local pg = glass(p.body, 22)
    -- すりガラスの奥: 光の粒と、下の縁で揺れるバー (角の丸い枠の中なので、はみ出さない)
    FX.particles(pg.group, 14, 5, function() return holder.Visible end)
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 2, Parent = p.body })
    text({ Position = UDim2.fromOffset(18, 10), Size = UDim2.fromOffset(120, 18), Text = "LYRICS", FontFace = F.Heavy, TextSize = 11, TextColor3 = C.Sub, Parent = head })
    local src = text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 10), Size = UDim2.fromOffset(160, 18), Text = "", TextSize = 11, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = head })
    local scroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never, ZIndex = 2, Parent = p.body,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12), Parent = scroll })
    new("UIPadding", { PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 24), PaddingTop = UDim.new(0, 70), PaddingBottom = UDim.new(0, 150), Parent = scroll })
    local empty = text({ Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -34), Text = "", TextSize = 14, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = p.body })

    local rows = {}
    local scrollY = spring(0, 9, 1)
    local manualUntil = 0
    local writing = false
    -- 手で回したかどうかは、位置が変わったことではなく「ホイール / 指の操作」で見る
    -- (位置の変化の知らせは後から届くことがあり、こちらが動かした分まで手で回したと思い込んで追わなくなるため)
    local function manual()
        manualUntil = os.clock() + 3
        task.defer(function() scrollY.x, scrollY.t, scrollY.v = scroll.CanvasPosition.Y, scroll.CanvasPosition.Y, 0 end)
    end
    scroll.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseWheel then manual() end
    end)
    scroll.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then manual() end
    end)
    scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        if os.clock() < manualUntil then scrollY.x, scrollY.t, scrollY.v = scroll.CanvasPosition.Y, scroll.CanvasPosition.Y, 0 end
    end)

    local active -- 今の行の効果 (塗り・光)
    local function clearActive()
        if not active then return end
        local a = active
        active = nil
        if a.wipe then
            tween(a.wipe.label, { TextTransparency = 1 }, 0.35)
            task.delay(0.36, function() a.wipe.label:Destroy() end)
        end
    end

    local function paint(instant)
        local cur = State.LyricIdx
        for i, r in ipairs(rows) do
            local d = i - cur
            local tr
            if not State.Synced then tr = 0.15
            elseif d == 0 then tr = (Settings.Wipe and not r.dots) and 0.55 or 0
            elseif d < 0 then tr = 0.74
            else tr = math.min(0.5 + d * 0.08, 0.78) end
            if r.hover then tr = math.min(tr, 0.25) end
            local sc = (d == 0 or not State.Synced) and 1 or 0.94
            if instant or math.abs(d) > 10 then
                r.b.TextTransparency, r.s.Scale = tr, sc
            else
                tween(r.b, { TextTransparency = tr }, 0.5)
                tween(r.s, { Scale = sc }, 0.6, Enum.EasingStyle.Back)
            end
        end
        -- 今の行だけに、塗りと光を付ける (同じ行・同じ設定のまま、例えば乗せただけなら作り直さない)
        local r = rows[cur]
        if active and active.row == r and active.wipeOn == Settings.Wipe then return end
        clearActive()
        if r and State.Synced and not r.dots then
            active = { row = r, wipeOn = Settings.Wipe }
            if Settings.Wipe then
                active.wipe = FX.wipe(r.b, WHITE)
                active.wipe.label.TextTransparency = 1
                tween(active.wipe.label, { TextTransparency = 0 }, 0.25)
            end
        end
    end

    function Lyrics.Panel_Set(lines)
        clearActive()
        for _, r in ipairs(rows) do r.b:Destroy() end
        table.clear(rows)
        for i, l in ipairs(lines) do
            local isDots = l.text == "♪"
            local b = new("TextButton", {
                Size = UDim2.new(1, 0, 0, isDots and math.floor(26 * sizeMul()) or 0), AutomaticSize = isDots and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, AutoButtonColor = false,
                Text = isDots and "" or l.text, FontFace = F.Heavy, TextSize = math.floor(22 * sizeMul()), TextColor3 = WHITE, TextTransparency = 0.6,
                TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, ZIndex = 3, Parent = scroll,
            })
            local r = { b = b, s = new("UIScale", { Scale = 0.94, Parent = b }), t = l.t }
            -- 間奏は文字の代わりに 3 つの点
            if isDots then r.dots = FX.dots(b, math.floor(9 * sizeMul()), 4) end
            b.MouseEnter:Connect(function() r.hover = true paint() end)
            b.MouseLeave:Connect(function() r.hover = false paint() end)
            b.MouseButton1Click:Connect(function() if State.Synced then seekTo(l.t - Settings.OffsetMs + 30) manualUntil = 0 end end)
            rows[i] = r
        end
        empty.Text = #lines == 0 and (State.LyricsFor ~= "" and T.noLyricsFound or T.searchingLyrics) or ""
        src.Text = #lines > 0 and (State.Source .. (State.Synced and "" or (" · " .. T.unSynced))) or ""
        writing = true
        scroll.CanvasPosition = Vector2.zero
        writing = false
        scrollY.x, scrollY.t, scrollY.v = 0, 0, 0
        paint(true)
    end
    function Lyrics.Panel_Show(on) p:Set(on) end
    function Lyrics.Panel_Update(idx, prog, changed)
        if changed then paint() end
        if active and active.wipe then active.wipe.set(prog) end
        for i, r in ipairs(rows) do
            if r.dots and math.abs(i - idx) <= 6 then r.dots.set(prog, i == idx) end
        end
        -- 今の行が上から 4 割の位置に来るよう、バネでなめらかに追う (手で回したら 3 秒は追わない)
        local r = rows[State.LyricIdx]
        if r and State.Synced and os.clock() > manualUntil and scroll.AbsoluteSize.Y > 0 then
            local k = scroll.AbsoluteSize.Y / math.max(H - 34, 1)
            local top = (r.b.AbsolutePosition.Y - scroll.AbsolutePosition.Y) / k + scroll.CanvasPosition.Y
            scrollY.t = math.max(top + r.b.AbsoluteSize.Y / k / 2 - (H - 34) * 0.38, 0)
        end
        if os.clock() > manualUntil and math.abs(scroll.CanvasPosition.Y - scrollY.x) > 0.5 then
            writing = true
            scroll.CanvasPosition = Vector2.new(0, scrollY.x)
            writing = false
        end
    end
end

-- ---- 2. Karaoke: 画面の下に大きく、左から塗られていく ----
do
    local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -250), Size = UDim2.new(0.9, 0, 0, 120), BackgroundTransparency = 1, Parent = Gui })
    local p = pop(holder, { from = 0.96, dy = 20 })
    local cur
    -- 今の行は 1 語ずつ浮かび上がり、語ごとに左から白く塗られていく
    local slot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 44), Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, Parent = p.body })
    -- 次の行: 下に小さく。入れ替わる時は、少し下から上がってくる
    local nextLbl = text({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 86), Size = UDim2.new(1, 0, 0, 26), Text = "", FontFace = F.Bold, TextSize = 19, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.None, Parent = p.body })
    -- 次の行の影 (縁取りはしない)
    -- (子にすると文字の上に重なるので、横に並べて毎フレーム位置と濃さを合わせる)
    local nextShadow = text({ AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(1, 0, 0, 26), Text = "", FontFace = F.Bold, TextSize = 19, TextColor3 = BLACK, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.None, ZIndex = 0, Parent = p.body })
    nextLbl.ZIndex = 1

    function Lyrics.Karaoke_Set()
        if cur then cur.box:Destroy() cur = nil end
        nextLbl.Text = ""
    end
    function Lyrics.Karaoke_Show(on) p:Set(on) end
    function Lyrics.Karaoke_Update(idx, prog, changed)
        if changed then
            local lines = State.Lines
            if cur then cur.exit() end
            local str = (idx > 0 and lines[idx] and lines[idx].text) or (#lines > 0 and "♪") or ""
            if str == "♪" then str = "● ● ●" end -- 間奏は点が 1 つずつ塗られていく
            if #lines > 0 and not State.Synced then str = T.noTiming end
            if #lines == 0 then str = State.LyricsFor ~= "" and T.noLyricsFound or "" end
            cur = FX.flow(slot, str, {
                size = math.floor(34 * sizeMul()), shadow = true, dim = 0.6,
                wipe = Settings.Wipe and State.Synced,
            })
            local nx = State.Synced and lines[idx + 1]
            local nxText = (nx and nx.text ~= "♪" and nx.text) or ""
            tween(nextLbl, { TextTransparency = 1, Position = UDim2.new(0.5, 0, 0, 80) }, 0.2, Enum.EasingStyle.Sine)
            task.delay(0.22, function()
                nextLbl.Text = nxText
                nextLbl.Position = UDim2.new(0.5, 0, 0, 96)
                tween(nextLbl, { TextTransparency = 0.5, Position = UDim2.new(0.5, 0, 0, 86) }, 0.7, Enum.EasingStyle.Quint)
                nextShadow.Text = nxText
            end)
        end
        if cur then cur.set(State.Synced and prog or 1) end
        nextShadow.Position = nextLbl.Position + UDim2.fromOffset(0, 2)
        nextShadow.TextTransparency = 1 - (1 - nextLbl.TextTransparency) * 0.45
    end
end

-- ---- 3. Island: 上の島に 1 行 ----
function Lyrics.Island_Set() end
function Lyrics.Island_Show(on) if not on and Island.persistent then Island:Hide() end end
function Lyrics.Island_Update(idx, _, changed)
    if changed or not Island.persistent then
        local l = State.Synced and State.Lines[idx]
        local s = (l and l.text) or (State.Synced and #State.Lines > 0 and "♪") or State.Title
        Island:SetPersistent(s == "♪" and "• • •" or s)
    end
end

-- ---- 4. Immersive: 画面いっぱい ----
do
    local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20, Parent = Gui })
    local p = pop(holder, { from = 1.02, dy = 0, speed = 24, damp = 0.92 })
    local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0, Parent = p.body })
    -- 奥: 大きい絵 (640px) をずらして何枚も重ね、ぼかしたように見せる (画面いっぱいでも荒れない)
    local art = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.3, 1.3), BackgroundTransparency = 1, Parent = bg })
    new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width, Parent = art })
    local taps = {}
    for i = 0, BLUR_TAPS - 1 do
        local a = i == 0 and 0 or (i - 1) / (BLUR_TAPS - 1) * math.pi * 2
        local r = i == 0 and 0 or 0.025
        taps[#taps + 1] = new("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r),
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 0.25 ^ (1 / BLUR_TAPS), Parent = art,
        })
    end
    onArt(function() for _, t in ipairs(taps) do t.Image = Art.large end end)
    local dim = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Parent = bg })
    new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 0.05) }), Rotation = 90, Parent = dim })
    -- 光の粒と、下で揺れるバー
    local fxLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = bg })
    local shownGate = function() return holder.Visible end
    FX.particles(fxLayer, 26, 2, shownGate)
    FX.bars(fxLayer, 72, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40), Size = UDim2.new(0.42, 0, 0, 36) }, shownGate)

    local col = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.new(0.8, 0, 0, 300), BackgroundTransparency = 1, Parent = bg })
    local offset = spring(0, 11, 0.85)
    local function line(y, size, tr, font)
        local l = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, y), Size = UDim2.new(1, 0, 0, size * 2.4), Text = "", FontFace = font, TextSize = size, TextTransparency = tr, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextXAlignment = Enum.TextXAlignment.Center, Parent = col })
        return l
    end
    local prevL = line(-104, 24, 0.75, F.Bold)
    local nextL = line(104, 24, 0.55, F.Bold)
    -- 今の行の置き場 (中身は FX.flow で 1 語ずつ流す)
    local curSlot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, Parent = col })
    -- 左下: アートと曲名
    local info = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 40, 1, -40), Size = UDim2.fromOffset(420, 64), BackgroundTransparency = 1, Parent = bg })
    local mini = new("ImageLabel", { Size = UDim2.fromOffset(64, 64), BackgroundColor3 = C.Raised, Image = "", ScaleType = Enum.ScaleType.Crop, Parent = info })
    corner(mini, 12)
    onArt(function() mini.Image = Art.blur end)
    local it = text({ Position = UDim2.fromOffset(78, 10), Size = UDim2.new(1, -78, 0, 22), Text = "", FontFace = F.Bold, TextSize = 18, Parent = info })
    local ia = text({ Position = UDim2.fromOffset(78, 34), Size = UDim2.new(1, -78, 0, 18), Text = "", TextSize = 14, TextColor3 = C.Sub, Parent = info })
    local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28), Size = UDim2.new(0.36, 0, 0, 4), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = bg })
    corner(bar, UDim.new(1, 0))
    local barFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = bar })
    corner(barFill, UDim.new(1, 0))
    -- 上の真ん中の「下へしまう」矢印で閉じる
    local close = iconButton(bg, "down", 20, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22) })
    close.MouseButton1Click:Connect(function() Lyrics.Toggle(false) end)

    local curFlow
    function Lyrics.Immersive_Set()
        prevL.Text, nextL.Text = "", ""
        if curFlow then curFlow.box:Destroy() curFlow = nil end
    end
    function Lyrics.Immersive_Show(on) p:Set(on) Lyrics.immersiveOpen = on end
    local dots = FX.dots(col, 16, 3)
    dots.box.AnchorPoint = Vector2.new(0.5, 0.5)
    dots.box.Position = UDim2.fromScale(0.5, 0.5)
    -- 前後の行は入れ替わる時に、ふわっと消えて少しずれた所から戻ってくる
    local function swap(lbl, str, tr, fromY, y)
        tween(lbl, { TextTransparency = 1 }, 0.18, Enum.EasingStyle.Sine)
        task.delay(0.18, function()
            lbl.Text = str
            lbl.Position = UDim2.new(0.5, 0, 0.5, fromY)
            tween(lbl, { TextTransparency = tr, Position = UDim2.new(0.5, 0, 0.5, y) }, 0.8, Enum.EasingStyle.Quint)
        end)
    end
    function Lyrics.Immersive_Update(idx, prog, changed)
        local lines = State.Lines
        if changed then
            -- 行が変わると、全体がやわらかく 1 行ぶん上へ送られる
            offset.x = 40
            offset.v = 0
            offset.t = 0
            local cur = (lines[idx] and lines[idx].text) or (#lines > 0 and "♪") or (State.LyricsFor ~= "" and T.noLyricsFound or "")
            if #lines > 0 and not State.Synced then cur = T.noTiming end
            local isDots = cur == "♪"
            if not State.Synced then idx = -10 end -- 前後の行も出さない
            swap(prevL, (lines[idx - 1] and lines[idx - 1].text ~= "♪" and lines[idx - 1].text) or "", 0.75, -80, -104)
            swap(nextL, (lines[idx + 1] and lines[idx + 1].text ~= "♪" and lines[idx + 1].text) or "", 0.55, 130, 104)
            dots.box.Visible = isDots
            if curFlow then curFlow.exit() curFlow = nil end
            if not isDots then
                curFlow = FX.flow(curSlot, cur, { size = math.floor(46 * sizeMul()), dim = 0.6, wipe = Settings.Wipe and State.Synced })
            end
        end
        if curFlow then curFlow.set(prog) end
        if dots.box.Visible then dots.set(prog, true) end
        col.Position = UDim2.new(0.5, 0, 0.48, offset.x)
        it.Text, ia.Text = State.Title, State.Artist
        barFill.Size = UDim2.fromScale(clamp01(State.ProgressMs / State.DurationMs), 1)
        if Settings.Ambient then
            local t = os.clock()
            art.Position = UDim2.fromScale(0.5 + math.sin(t * 0.05) * 0.06, 0.5 + math.cos(t * 0.04) * 0.06)
            -- 再生中はアートがゆっくり息をするように大きさを変える
            local breath = State.Playing and (1.3 + 0.03 * math.sin(t * 0.8)) or 1.3
            art.Size = UDim2.fromScale(breath, breath)
        end
    end
end

local MODES = { "Panel", "Karaoke", "Island", "Immersive" }
Lyrics.forceChange = true
function Lyrics.Refresh()
    for _, m in ipairs(MODES) do Lyrics[m .. "_Set"](State.Lines) end
    Lyrics.forceChange = true
end
function Lyrics.Toggle(on)
    if on == nil then on = not Settings.LyricsOn end
    Settings.LyricsOn = on
    for _, m in ipairs(MODES) do
        local show = on and Settings.Lyrics == m and State.Shown
        -- Panel は設定のパネルと同じ場所に出るので、設定を開いている間は下げておく
        if m == "Panel" and SetPop and SetPop.open then show = false end
        Lyrics[m .. "_Show"](show)
    end
    tween(UI.micIcon, { ImageColor3 = on and accent() or C.Sub }, 0.25)
    Lyrics.forceChange = true
    saveSettings()
end
function Lyrics.SetMode(m)
    Settings.Lyrics = m
    Lyrics.Refresh()
    Lyrics.Toggle(Settings.LyricsOn)
end
UI.micBtn.MouseButton1Click:Connect(function() Lyrics.Toggle() end)

-- ===================================================================
-- 設定のパネル (カードの上に出る)
-- ===================================================================
do
    local H = 330
    local function openSettings(open)
        SetPop:Set(open)
        tween(UI.gearIcon, { ImageColor3 = open and accent() or C.Sub }, 0.25)
        Lyrics.Toggle(Settings.LyricsOn)
    end
    UI.openSettings = openSettings

    -- Spotify 接続手順ガイドのパネル
    local GuidePop
    local guideHolder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -12), Size = UDim2.new(1, 0, 0, 360), BackgroundTransparency = 1, ZIndex = 8, Parent = Root })
    GuidePop = pop(guideHolder, { from = 0.95, dy = 18 })
    glass(GuidePop.body, 26)
    local function openGuide(open)
        GuidePop:Set(open)
        if open and SetPop and SetPop.open then
            openSettings(false)
        end
    end
    UI.openGuide = openGuide

    text({ Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -60, 0, 20), Text = T.guideTitle, FontFace = F.Heavy, TextSize = 16, Parent = GuidePop.body })
    local closeGuideBtn = iconButton(GuidePop.body, "down", 18, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8) })
    closeGuideBtn.MouseButton1Click:Connect(function()
        openGuide(false)
        openSettings(true)
    end)

    local gScroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2, Parent = GuidePop.body,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = gScroll })
    new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), Parent = gScroll })

    local gOrder = 0
    local function nextGOrder() gOrder += 1 return gOrder end
    local function gCard(h)
        local r = new("Frame", { Size = UDim2.new(1, 0, 0, h or 60), BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, LayoutOrder = nextGOrder(), Parent = gScroll })
        corner(r, 14)
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 0.95), Parent = stroke(r, WHITE, 0.84) })
        return r
    end

    text({ Size = UDim2.new(1, 0, 0, 28), Text = T.guideDesc, TextSize = 11, TextColor3 = C.Sub, TextWrapped = true, LayoutOrder = nextGOrder(), Parent = gScroll })

    -- 推奨ジェネレーターサイトリンク
    local linkCard = gCard(72)
    text({ Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 16), Text = T.generatorSiteLabel, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, Parent = linkCard })
    local copyLinkBtn = new("TextButton", { Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 32), Text = T.copyLinkBtn, FontFace = F.Bold, TextSize = 12, TextColor3 = BLACK, AutoButtonColor = false, Parent = linkCard })
    makeGlassButton(copyLinkBtn, true)
    onAccent(function(a) copyLinkBtn.BackgroundColor3 = a end)
    copyLinkBtn.MouseButton1Click:Connect(function()
        local copy = setclipboard or toclipboard
        if type(copy) == "function" then pcall(copy, SPOTIFY_GENERATOR_URL) end
        copyLinkBtn.Text = "✔ " .. T.copiedLink
        setStatus(T.copiedLink)
        task.delay(2, function() copyLinkBtn.Text = T.copyLinkBtn end)
    end)

    -- Step 1 カード (アプリ作成 & Redirect URI)
    local s1Card = gCard(118)
    text({ Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18), Text = T.step1Title, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, Parent = s1Card })
    text({ Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 52), Text = T.step1Desc, TextSize = 10, TextColor3 = C.Sub, TextWrapped = true, Parent = s1Card })
    local copyUriBtn = new("TextButton", { Position = UDim2.fromOffset(10, 82), Size = UDim2.new(1, -20, 0, 26), Text = T.copyRedirectUriBtn, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false, Parent = s1Card })
    makeGlassButton(copyUriBtn, false)
    copyUriBtn.MouseButton1Click:Connect(function()
        local copy = setclipboard or toclipboard
        if type(copy) == "function" then pcall(copy, SPOTIFY_REDIRECT_URI) end
        copyUriBtn.Text = "✔ " .. T.copiedRedirect
        setStatus(T.copiedRedirect)
        task.delay(2, function() copyUriBtn.Text = T.copyRedirectUriBtn end)
    end)

    -- Step 2 カード
    local s2Card = gCard(78)
    text({ Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18), Text = T.step2Title, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, Parent = s2Card })
    text({ Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 44), Text = T.step2Desc, TextSize = 10, TextColor3 = C.Sub, TextWrapped = true, Parent = s2Card })

    -- Step 3 カード
    local s3Card = gCard(78)
    text({ Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18), Text = T.step3Title, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, Parent = s3Card })
    text({ Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 44), Text = T.step3Desc, TextSize = 10, TextColor3 = C.Sub, TextWrapped = true, Parent = s3Card })

    -- 注意カード
    local noteCard = gCard(54)
    text({ Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 42), Text = T.notes, TextSize = 9, TextColor3 = C.Muted, TextWrapped = true, Parent = noteCard })

    local closeCardBtn = new("TextButton", { Size = UDim2.new(1, 0, 0, 32), Text = T.closeBtn, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false, LayoutOrder = nextGOrder(), Parent = gScroll })
    makeGlassButton(closeCardBtn, false)
    closeCardBtn.MouseButton1Click:Connect(function()
        openGuide(false)
        openSettings(true)
    end)

    local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -12), Size = UDim2.new(1, 0, 0, H), BackgroundTransparency = 1, ZIndex = 5, Parent = Root })
    SetPop = pop(holder, { from = 0.95, dy = 18 })
    glass(SetPop.body, 26)
    text({ Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(200, 20), Text = "Settings", FontFace = F.Heavy, TextSize = 17, Parent = SetPop.body })
    local closeBtn = iconButton(SetPop.body, "down", 18, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8) })
    closeBtn.MouseButton1Click:Connect(function() openSettings(false) end)

    local list = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2, Parent = SetPop.body,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = list })
    new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), Parent = list })
    local order = 0
    local function nextOrder() order += 1 return order end
    local function section(name)
        text({ Size = UDim2.new(1, 0, 0, 22), Text = string.upper(name), FontFace = F.Heavy, TextSize = 10, TextColor3 = C.Muted, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = nextOrder(), Parent = list })
    end
    local function row(h)
        -- 行もうすいガラスの板 (上の縁だけかすかに光る)
        local r = new("Frame", { Size = UDim2.new(1, 0, 0, h or 40), BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, LayoutOrder = nextOrder(), Parent = list })
        corner(r, 14)
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 0.95), Parent = stroke(r, WHITE, 0.82) })
        return r
    end

    -- 切り替えボタンの並び (選んだ所へ白い板が滑っていく)
    local function segmented(parent, options, get, set)
        local ow = #options >= 5 and 54 or 62
        local bar = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, #options * ow, 0, 28), BackgroundColor3 = BLACK, BackgroundTransparency = 0.6, Parent = parent })
        corner(bar, UDim.new(1, 0))
        local barStroke = stroke(bar, WHITE, 0.9, 1)
        -- 選んだ所の板もガラスの玉 (縁の上が光る)
        local pill = new("Frame", { Size = UDim2.new(1 / #options, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, Parent = bar })
        corner(pill, UDim.new(1, 0))
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.2, 0.8), Parent = stroke(pill, WHITE, 0.55) })
        local px = spring(0, 28, 0.88)
        local labels = {}
        for i, opt in ipairs(options) do
            local b = new("TextButton", { Position = UDim2.new((i - 1) / #options, 0, 0, 0), Size = UDim2.new(1 / #options, 0, 1, 0), BackgroundTransparency = 1, Text = opt[2] or opt[1], FontFace = F.Bold, TextSize = 11, TextColor3 = C.Sub, ZIndex = 2, Parent = bar })
            labels[i] = b
            b.MouseEnter:Connect(function()
                if get() ~= opt[1] then tween(b, { TextColor3 = C.Text }, 0.12) end
            end)
            b.MouseLeave:Connect(function()
                if get() ~= opt[1] then tween(b, { TextColor3 = C.Sub }, 0.18) end
            end)
            b.MouseButton1Click:Connect(function() set(opt[1]) end)
        end
        local function paint(instant)
            for i, opt in ipairs(options) do
                local on = get() == opt[1]
                if on then px.t = i - 1 if instant then px.x = i - 1 end end
                tween(labels[i], { TextColor3 = on and C.Text or C.Sub }, 0.15)
            end
        end
        onStep(function() pill.Position = UDim2.new(px.x / #options, 2, 0, 2) end)
        paint(true)
        return paint
    end
    local function label(parent, t, sub)
        text({ Position = UDim2.fromOffset(12, sub and 5 or 0), Size = UDim2.new(1, -24, 0, sub and 18 or 40), Text = t, FontFace = F.Bold, TextSize = 13, Parent = parent })
        if sub then text({ Position = UDim2.fromOffset(12, 21), Size = UDim2.new(0.55, 0, 0, 14), Text = sub, TextSize = 11, TextColor3 = C.Muted, Parent = parent }) end
    end
    -- iOS のスイッチ (キレのあるスナップバネ)
    local function switch(parent, get, set)
        local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(42, 24), BackgroundColor3 = C.Raised, Text = "", AutoButtonColor = false, Parent = parent })
        corner(b, UDim.new(1, 0))
        local swStroke = stroke(b, WHITE, 0.88, 1)
        local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = WHITE, Parent = b })
        corner(knob, UDim.new(1, 0))
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.1, 0.8), Parent = stroke(knob, WHITE, 0.45) })
        local x = spring(get() and 1 or 0, 28, 0.88)
        onStep(function()
            knob.Position = UDim2.new(0, 2 + 18 * x.x, 0.5, 0)
            b.BackgroundColor3 = C.Raised:Lerp(accent(), clamp01(x.x))
        end)
        b.MouseEnter:Connect(function() tween(swStroke, { Transparency = 0.65 }, 0.15) end)
        b.MouseLeave:Connect(function() tween(swStroke, { Transparency = 0.88 }, 0.2) end)
        b.MouseButton1Click:Connect(function()
            set(not get())
            x.t = get() and 1 or 0
        end)
    end

    -- Spotify
    section("Spotify")
    local tr = row(118)
    local box = new("TextBox", {
        Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 32), BackgroundColor3 = BLACK, BackgroundTransparency = 0.65,
        Text = "", PlaceholderText = token() ~= "" and T.tokenPlaceholderSaved or T.tokenPlaceholderEmpty, PlaceholderColor3 = C.Muted,
        ClearTextOnFocus = false, FontFace = F.Medium, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = tr,
    })
    corner(box, 10)
    local boxStroke = stroke(box, WHITE, 0.86, 1)
    box.Focused:Connect(function()
        tween(boxStroke, { Color = accent(), Transparency = 0.35 }, 0.15)
    end)
    box.FocusLost:Connect(function()
        tween(boxStroke, { Color = WHITE, Transparency = 0.86 }, 0.2)
    end)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = box })

    local connect = new("TextButton", { Position = UDim2.fromOffset(10, 50), Size = UDim2.fromOffset(82, 28), Text = T.connectBtn, FontFace = F.Bold, TextSize = 12, TextColor3 = BLACK, AutoButtonColor = false, Parent = tr })
    makeGlassButton(connect, true)
    onAccent(function(a) connect.BackgroundColor3 = a end)

    local guideBtn = new("TextButton", { Position = UDim2.fromOffset(98, 50), Size = UDim2.fromOffset(isJP and 96 or 112, 28), Text = T.guideBtn, FontFace = F.Bold, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false, Parent = tr })
    makeGlassButton(guideBtn, false)
    guideBtn.MouseButton1Click:Connect(function()
        openGuide(true)
    end)

    local note = text({ Position = UDim2.fromOffset(10, 84), Size = UDim2.new(1, -20, 0, 26), Text = T.autoConnectNote, TextSize = 11, TextColor3 = C.Muted, Parent = tr })
    connect.MouseButton1Click:Connect(function()
        local t = box.Text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^Bearer%s+", "")
        if t == "" then note.Text = T.pleasePasteToken return end
        Settings.Token = t
        box.Text = ""
        box.PlaceholderText = T.tokenPlaceholderSaved
        note.Text = T.connected
        saveSettings()
        setStatus(T.connected)
    end)

    -- 見た目
    section("Look")
    local g = row(40)
    label(g, "Glass")
    local paintGlass
    paintGlass = segmented(g, { { "Frosted" }, { "Clear" }, { "Dark" }, { "Tint" } }, function() return Settings.Glass end, function(v)
        Settings.Glass = v applyGlass() paintGlass() saveSettings()
    end)
    local a = row(40)
    label(a, "Accent")
    local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(#ACCENTS * 28, 24), BackgroundTransparency = 1, Parent = a })
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), Parent = sw })
    local rings = {}
    for i, ac in ipairs(ACCENTS) do
        local b = new("TextButton", { Size = UDim2.fromOffset(22, 22), BackgroundColor3 = ac[2], Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = sw })
        corner(b, UDim.new(1, 0))
        rings[i] = stroke(b, WHITE, Settings.Accent == ac[1] and 0 or 1, 2)
        bounce(b, nil, 1.08, 32, 0.86)
        b.MouseButton1Click:Connect(function()
            Settings.Accent = ac[1]
            for j, r in ipairs(rings) do tween(r, { Transparency = j == i and 0 or 1 }, 0.2) end
            for _, fn in ipairs(AccentHooks) do fn(ac[2]) end
            applyGlass()
            saveSettings()
        end)
    end
    local s = row(40)
    label(s, "Size")
    local paintScale
    paintScale = segmented(s, { { 1, "S" }, { 2, "M" }, { 3, "L" } }, function() return Settings.Scale end, function(v)
        Settings.Scale = v
        tween(RootScale, { Scale = SCALES[v] }, 0.28, Enum.EasingStyle.Quint)
        paintScale() saveSettings()
    end)

    -- 歌詞
    section("Lyrics")
    local lm = row(40)
    label(lm, "Style")
    local paintMode
    paintMode = segmented(lm, { { "Panel" }, { "Karaoke" }, { "Island" }, { "Immersive", "Full" } }, function() return Settings.Lyrics end, function(v)
        Lyrics.SetMode(v) paintMode()
        if not Settings.LyricsOn then Lyrics.Toggle(true) end
    end)
    local ls = row(40)
    label(ls, "Text size")
    local paintSize
    paintSize = segmented(ls, { { 1, "S" }, { 2, "M" }, { 3, "L" } }, function() return Settings.LyricsSize end, function(v)
        Settings.LyricsSize = v Lyrics.Refresh() paintSize() saveSettings()
    end)
    -- 時間のずれ: - / 値 / +
    local off = row(44)
    label(off, "Timing", T.timingSub)
    local val = text({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(64, 20), Text = "", FontFace = F.Bold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Parent = off })
    local function paintOff() val.Text = string.format("%+.1fs", Settings.OffsetMs / 1000) end
    paintOff()
    for _, d in ipairs({ { "-", -100, -112 }, { "+", 100, -10 } }) do
        local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, d[3], 0.5, 0), Size = UDim2.fromOffset(30, 26), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, Text = d[1], FontFace = F.Bold, TextSize = 15, TextColor3 = C.Text, AutoButtonColor = false, Parent = off })
        corner(b, 8)
        stroke(b, WHITE, 0.82, 1)
        bounce(b, nil, 1.04, 30, 0.88)
        b.MouseButton1Click:Connect(function()
            Settings.OffsetMs = math.clamp(Settings.OffsetMs + d[2], -5000, 5000)
            paintOff() saveSettings()
            Lyrics.forceChange = true
        end)
    end
    local tt = row(44)
    label(tt, "Track banner", T.trackBannerSub)
    switch(tt, function() return Settings.TrackToast end, function(v) Settings.TrackToast = v saveSettings() end)

    -- 歌詞の効果
    section("Visuals")
    for _, v in ipairs({
        { "Wipe", "Color fill", T.wipeSub },
        { "Particles", "Particles", T.particlesSub },
        { "Visualizer", "Visualizer", T.visualizerSub },
    }) do
        local r = row(44)
        label(r, v[2], v[3])
        switch(r, function() return Settings[v[1]] end, function(on)
            Settings[v[1]] = on
            Lyrics.forceChange = true
            saveSettings()
        end)
    end

    UI.gearBtn.MouseButton1Click:Connect(function() openSettings(not SetPop.open) end)
end

-- ===================================================================
-- アルバムアートの読み込み
-- ===================================================================
local artJob = 0
local ArtCache = {}

-- ディスクキャッシュ同期チェック: 通信なしで 0ms でロードできるか確認
local function checkDiskAsset(url, suffix)
    if not url or url == "" then return "" end
    if ArtCache[url] then return ArtCache[url] end
    if not (type(isfile) == "function" and getCustomAsset) then return "" end
    local imgHash = url:match("image/([%w]+)") or url:match("([%w%-_]+)$") or ("img_" .. tostring(#url))
    local path = ("%s/art/%s_%s.jpg"):format(FOLDER, imgHash, suffix or "m")
    if isfile(path) then
        local okA, asset = pcall(getCustomAsset, path)
        if okA and asset and asset ~= "" then
            ArtCache[url] = asset
            return asset
        end
    end
    return ""
end

local function grabAsset(url, suffix)
    if not url or url == "" then return "" end
    local cached = checkDiskAsset(url, suffix)
    if cached ~= "" then return cached end
    if not (httpRequest and type(writefile) == "function" and getCustomAsset) then return "" end
    ensureFolder(FOLDER)
    ensureFolder(FOLDER .. "/art")
    local imgHash = url:match("image/([%w]+)") or url:match("([%w%-_]+)$") or ("img_" .. tostring(#url))
    local path = ("%s/art/%s_%s.jpg"):format(FOLDER, imgHash, suffix or "m")

    local ok, res = pcall(httpRequest, { Url = url, Method = "GET" })
    if ok and res and res.StatusCode == 200 and res.Body and #res.Body > 100 then
        pcall(writefile, path, res.Body)
        local okA, asset = pcall(getCustomAsset, path)
        if okA and asset and asset ~= "" then
            ArtCache[url] = asset
            return asset
        end
    end
    return ""
end

local function loadArt(images, id)
    if not (images and images[1]) then
        Art.thumb = ""
        Art.blur = ""
        Art.large = ""
        for _, fn in ipairs(Art.hooks) do pcall(fn) end
        return
    end
    artJob += 1
    local my = artJob

    local largeUrl = images[1] and images[1].url or ""
    local midUrl = (images[2] and images[2].url) or largeUrl
    local smallUrl = (images[#images] and images[#images].url) or midUrl

    -- 高速先読み: ディスクまたはRAMに既存なら即座に同期セット、無ければ前曲の残骸をクリア
    local cachedThumb = checkDiskAsset(smallUrl, "s")
    local cachedMid = checkDiskAsset(midUrl, "m")
    if cachedMid ~= "" or cachedThumb ~= "" then
        local readyAsset = cachedMid ~= "" and cachedMid or cachedThumb
        Art.blur = readyAsset
        Art.thumb = cachedThumb ~= "" and cachedThumb or readyAsset
        Art.large = readyAsset
        for _, fn in ipairs(Art.hooks) do pcall(fn) end
        applyGlass()
    else
        -- 前曲のジャケットが残らないように即座にブランク化
        Art.thumb = ""
        Art.blur = ""
        Art.large = ""
        for _, fn in ipairs(Art.hooks) do pcall(fn) end
    end

    task.spawn(function()
        -- 軽量サムネイルを最優先で取得 (通知バナーやカードに即反映)
        local thumbAsset = grabAsset(smallUrl, "s")
        local midAsset = (midUrl == smallUrl and thumbAsset) or grabAsset(midUrl, "m")
        if midAsset == "" then midAsset = thumbAsset end
        if thumbAsset == "" then thumbAsset = midAsset end

        if my ~= artJob or State.TrackId ~= id then return end

        if midAsset ~= "" or thumbAsset ~= "" then
            Art.blur = midAsset ~= "" and midAsset or thumbAsset
            Art.thumb = thumbAsset ~= "" and thumbAsset or midAsset
            Art.large = Art.blur
            for _, fn in ipairs(Art.hooks) do pcall(fn) end
            applyGlass()
        end

        -- 背景・大画面用の高解像度画像をバックグラウンド取得
        if largeUrl ~= "" and largeUrl ~= midUrl then
            local largeAsset = grabAsset(largeUrl, "l")
            if my == artJob and State.TrackId == id and largeAsset ~= "" then
                Art.large = largeAsset
                for _, fn in ipairs(Art.hooks) do pcall(fn) end
            end
        end
    end)
end

-- ===================================================================
-- 操作
-- ===================================================================
local syncNow
local function setPlaying(on)
    if State.Playing ~= on then
        UI.playIconSpring.x = 0.5
        UI.playIconSpring.t = 1
    end
    -- 再生 / 停止が変わる時は、今の位置で合わせ直してから切り替える
    if State.Playing ~= on then setProgress(progressNow()) end
    State.Playing = on
    UI.playIcon.Image = img(on and "pause" or "play")
    UI.playIcon.Position = on and UDim2.fromScale(0.5, 0.5) or UDim2.new(0.5, 1, 0.5, 0)
    UI.mPlayIcon.Image = img(on and "pause" or "play")
    UI.artSpring.t = on and 1 or 0.88
end
local function paintModes()
    local a = accent()
    tween(UI.shuffleIcon, { ImageColor3 = State.Shuffle and a or C.Sub }, 0.2)
    tween(UI.repeatIcon, { ImageColor3 = State.RepeatMode ~= "off" and a or C.Sub }, 0.2)
    UI.repeatIcon.Image = img(State.RepeatMode == "track" and "repeatOne" or "repeat")
    tween(UI.repeatDot, { BackgroundTransparency = State.RepeatMode ~= "off" and 0 or 1 }, 0.2)
    UI.likeIcon.Image = img(State.Liked and "heart" or "heartLine")
    tween(UI.likeIcon, { ImageColor3 = State.Liked and a or C.Sub }, 0.2)
end
onAccent(function() paintModes() end)

local busy = false
local function action(fn)
    if busy then return end
    busy = true
    task.spawn(function()
        pcall(fn)
        task.wait(0.15)
        busy = false
        task.delay(0.35, function() if syncNow then syncNow() end end)
    end)
end
local function togglePlay()
    local want = not State.Playing
    Clock.guardUntil = os.clock() + 1.5
    setPlaying(want) -- 先に見た目を変えて、失敗したら戻す
    action(function()
        local res = callSpotify("PUT", want and "/me/player/play" or "/me/player/pause")
        if not okRes(res) then setPlaying(not want) end
    end)
end
UI.play.MouseButton1Click:Connect(togglePlay)
UI.mPlay.MouseButton1Click:Connect(togglePlay)
local function skip(dir)
    action(function() callSpotify("POST", dir > 0 and "/me/player/next" or "/me/player/previous") end)
end
UI.nextBtn.MouseButton1Click:Connect(function() skip(1) end)
UI.mNext.MouseButton1Click:Connect(function() skip(1) end)
UI.prevBtn.MouseButton1Click:Connect(function()
    -- 3 秒より後なら曲の頭へ、前なら前の曲へ
    if State.ProgressMs > 3000 then seekTo(0) else skip(-1) end
end)
UI.shuffleBtn.MouseButton1Click:Connect(function()
    State.Shuffle = not State.Shuffle
    Clock.modeGuard = os.clock() + 2
    paintModes()
    action(function() callSpotify("PUT", "/me/player/shuffle", { state = tostring(State.Shuffle) }) end)
end)
UI.repeatBtn.MouseButton1Click:Connect(function()
    local nextMode = ({ off = "context", context = "track", track = "off" })[State.RepeatMode] or "off"
    State.RepeatMode = nextMode
    Clock.modeGuard = os.clock() + 2
    paintModes()
    action(function() callSpotify("PUT", "/me/player/repeat", { state = nextMode }) end)
end)
UI.likeBtn.MouseButton1Click:Connect(function()
    if State.TrackId == "" then return end
    State.Liked = not State.Liked
    paintModes()
    -- ハートがポンと弾む
    local sc = UI.likeIcon:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = UI.likeIcon })
    sc.Scale = 0.5
    tween(sc, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
    local liked = State.Liked
    task.spawn(function()
        local res = callSpotify(liked and "PUT" or "DELETE", "/me/tracks", { ids = State.TrackId })
        if not okRes(res) then
            State.Liked = not liked
            paintModes()
            setStatus(T.likeFailed, true)
        else
            setStatus(liked and T.likeAdded or T.likeRemoved)
        end
    end)
end)
UI.miniBtn.MouseButton1Click:Connect(function()
    if SetPop.open then UI.openSettings(false) end
    setMini(true)
end)
UI.mArt.MouseButton1Click:Connect(function() setMini(false) end)

-- シーク
do
    local function ratioAt(x) return clamp01((x - UI.track.AbsolutePosition.X) / math.max(UI.track.AbsoluteSize.X, 1)) end
    UI.seek.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        PressedAt = os.clock()
        State.Seeking = true
        UI.seekHover.t = 1
        State.ProgressMs = ratioAt(input.Position.X) * State.DurationMs
        local move, stop
        move = UserInputService.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
                State.ProgressMs = ratioAt(i.Position.X) * State.DurationMs
            end
        end)
        stop = UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                move:Disconnect()
                stop:Disconnect()
                State.Seeking = false
                UI.seekHover.t = 0
                seekTo(State.ProgressMs)
            end
        end)
    end)
end

-- 音量 (バーを引く / カードの上でホイール)
do
    local sendAt, pending
    local function setVolume(v, show)
        v = math.clamp(math.floor(v + 0.5), 0, 100)
        State.Volume = v
        UI.volSpring.t = v / 100
        UI.volText.Text = v .. "%"
        UI.volIcon.Image = img(v == 0 and "volMute" or (v < 50 and "volLow" or "volHigh"))
        pending = v
        sendAt = os.clock() + 0.25
        if show then Island:Flash("Volume  " .. v .. "%", nil, 1.2) end
    end
    UI.setVolumeLocal = function(v)
        State.Volume = v
        UI.volSpring.t = v / 100
        UI.volText.Text = v .. "%"
        UI.volIcon.Image = img(v == 0 and "volMute" or (v < 50 and "volLow" or "volHigh"))
    end
    onStep(function()
        if pending and os.clock() > sendAt then
            local v = pending
            pending = nil
            UI.volSentAt = os.clock()
            task.spawn(callSpotify, "PUT", "/me/player/volume", { volume_percent = v })
        end
    end)
    local dragging = false
    local function at(x) return clamp01((x - UI.volTrack.AbsolutePosition.X) / math.max(UI.volTrack.AbsoluteSize.X, 1)) * 100 end
    UI.volHit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            PressedAt = os.clock()
            dragging = true
            setVolume(at(input.Position.X))
        end
    end)
    conn(UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setVolume(at(i.Position.X)) end
    end))
    conn(UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    -- カードの上にマウスがある間だけ、ホイールをゲームのカメラに渡さず音量に使う
    local bound = false
    onStep(function()
        local m = UserInputService:GetMouseLocation()
        local p, sz = Root.AbsolutePosition, Root.AbsoluteSize
        local over = State.Shown and m.X >= p.X and m.X <= p.X + sz.X and m.Y - 0 >= p.Y and m.Y <= p.Y + sz.Y
        if over ~= bound then
            bound = over
            if over then
                ContextActionService:BindActionAtPriority("RofyWheel", function(_, st, input)
                    if st == Enum.UserInputState.Change then setVolume(State.Volume + (input.Position.Z > 0 and 5 or -5), true) end
                    return Enum.ContextActionResult.Sink
                end, false, Enum.ContextActionPriority.High.Value + 500, Enum.UserInputType.MouseWheel)
            else
                ContextActionService:UnbindAction("RofyWheel")
            end
        end
    end)
end

-- ===================================================================
-- Spotify と同期 (1 秒ごと)
-- ===================================================================
local syncing = false
local lastSyncClock = 0
local function onTrackChanged(item)
    State.LyricIdx = 0
    State.Lines = {}
    State.LyricsFor = ""
    Lyrics.Refresh()
    local id, title, artist = State.TrackId, State.Title, State.Artist
    -- 曲名がふわっと入れ替わる
    -- (曲名は流す時に位置を動かすので、薄さだけ。アーティストは少し下から浮かぶ)
    for i, l in ipairs({ UI.title, UI.artist, UI.mTitle, UI.mArtist }) do
        l.TextTransparency = 1
        if l ~= UI.title then
            -- 元の位置は最初に 1 回だけ覚える (続けて曲が変わっても、ずれていかない)
            UI.basePos = UI.basePos or {}
            UI.basePos[l] = UI.basePos[l] or l.Position
            local base = UI.basePos[l]
            l.Position = base + UDim2.fromOffset(0, 5)
            tween(l, { Position = base }, 0.6, Enum.EasingStyle.Quint)
        end
        task.delay((i % 2 == 0) and 0.06 or 0, function() tween(l, { TextTransparency = 0 }, 0.6, Enum.EasingStyle.Quint) end)
    end
    loadArt(item.album and item.album.images, id)
    if Settings.TrackToast and not (Settings.LyricsOn and Settings.Lyrics == "Island") then
        Island:Flash(title, artist, 3.2)
    end
    
    task.spawn(function()
        local res = callSpotify("GET", "/me/tracks/contains", { ids = id })
        if res and res.StatusCode == 200 then
            local ok, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if ok and type(data) == "table" and State.TrackId == id then State.Liked = data[1] == true paintModes() end
        end
    end)
    task.spawn(function()
        local r = fetchLyrics({ title = title, artist = artist, album = item.album and item.album.name or "", durationMs = State.DurationMs }, id)
        if State.TrackId ~= id then return end
        -- 歌い出しまで間がある時は、頭に間奏の点を入れる
        if r.synced and r.lines[1] and r.lines[1].t > 2500 and r.lines[1].text ~= "♪" then
            table.insert(r.lines, 1, { t = 0, text = "♪" })
        end
        State.Lines, State.Synced, State.Source, State.LyricsFor = r.lines, r.synced, r.source, id
        Lyrics.Refresh()
    end)
end

syncNow = function()
    if syncing or token() == "" then return end
    syncing = true
    task.spawn(function()
        -- 途中でエラーが出ても、次の同期が止まらないように
        local okAll, errAll = pcall(function()
            local sent = os.clock()
            local res = callSpotify("GET", "/me/player")
            local latency = (os.clock() - sent) * 1000
            if res and res.StatusCode == 200 and res.Body ~= "" then
                local ok, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
                if ok and type(data) == "table" then
                    -- 自分で操作した直後は、Spotify の反映待ちの古い状態で戻さない
                    if os.clock() > Clock.guardUntil then setPlaying(data.is_playing == true) end
                    if os.clock() > Clock.modeGuard then
                        if data.shuffle_state ~= nil then State.Shuffle = data.shuffle_state end
                        if data.repeat_state then State.RepeatMode = data.repeat_state end
                    end
                    if data.device then
                        State.Device = data.device.name or ""
                        -- 自分で音量を変えた直後は上書きしない
                        if data.device.volume_percent and os.clock() - (UI.volSentAt or 0) > 2 then UI.setVolumeLocal(data.device.volume_percent) end
                    end
                    paintModes()
                    local item = data.item
                    if item then
                        local artists = {}
                        for _, a in ipairs(item.artists or {}) do table.insert(artists, a.name) end
                        State.Title, State.Artist = item.name or "Unknown", table.concat(artists, ", ")
                        State.DurationMs = math.max(item.duration_ms or 1, 1)
                        UI.title.Text, UI.artist.Text = State.Title, State.Artist
                        UI.mTitle.Text, UI.mArtist.Text = State.Title, State.Artist
                        local newTrack = (item.id or "") ~= State.TrackId
                        -- 再生位置: 通信にかかった時間の半分を足して今の位置を見積もる。
                        -- 曲が変わった時と 0.4 秒以上ずれた時はすぐ合わせ、少しのずれは半分ずつ寄せる
                        if not State.Seeking and (newTrack or os.clock() > Clock.guardUntil) then
                            local remote = (data.progress_ms or 0) + ((data.is_playing and latency * 0.5) or 0)
                            local diff = remote - progressNow()
                            if newTrack or math.abs(diff) > 400 then
                                setProgress(remote)
                            elseif math.abs(diff) > 30 then
                                setProgress(progressNow() + diff * 0.5)
                            end
                        end
                        if newTrack then
                            State.TrackId = item.id or ""
                            onTrackChanged(item)
                        end
                    end
                end
            elseif res and res.StatusCode == 204 then
                setPlaying(false)
                UI.title.Text, UI.artist.Text = T.titleDefault, T.artistNoPlay
            end
        end)
        if not okAll then warn("[Rofy] sync: " .. tostring(errAll)) end
        lastSyncClock = os.clock()
        syncing = false
    end)
end

task.spawn(function()
    if token() == "" then
        setStatus(T.promptToken)
        UI.title.Text, UI.artist.Text = T.titleDefault, T.artistNeedConnect
    end
    while Gui.Parent do
        syncNow()
        task.wait(1)
    end
end)

-- ===================================================================
-- 毎フレーム
-- ===================================================================
-- ゲーム画面はぼかさない。前の版の Rofy が残したぼかしがあれば消す
for _, e in ipairs(Lighting:GetChildren()) do
    if e:IsA("BlurEffect") and e.Name == "RofyBlur" then pcall(function() e:Destroy() end) end
end
local marquee = 0

conn(RunService.RenderStepped:Connect(function(dt)
    dt = math.min(dt, 1 / 20)
    stepSprings(dt)
    for _, fn in ipairs(Steps) do
        local ok, err = pcall(fn, dt)
        if not ok then warn("[Rofy] " .. tostring(err)) end
    end

    -- 再生位置
    if not State.Seeking then State.ProgressMs = progressNow() end
    local r = clamp01(State.ProgressMs / State.DurationMs)
    UI.fill.Size = UDim2.fromScale(r, 1)
    UI.thumb.Position = UDim2.fromScale(r, 0.5)
    UI.mFill.Size = UDim2.fromScale(r, 1)
    UI.timeL.Text = fmt(State.ProgressMs)
    UI.timeR.Text = "-" .. fmt(State.DurationMs - State.ProgressMs)

    -- 状態の行 (お知らせが無い時は端末の名前)
    if os.clock() > UI.statusUntil then
        UI.status.Text = State.Device ~= "" and ("on " .. State.Device) or ""
        UI.status.TextColor3 = C.Muted
    end
    local t = os.clock()
    for i, b in ipairs(UI.bars) do
        b.s.t = State.Playing and (0.25 + 0.75 * math.abs(math.sin(t * (2.6 + i * 0.9) + b.ph))) or 0.25
        b.f.Size = UDim2.new(0, 3, b.s.x, 0)
    end

    -- 曲名が長い時はゆっくり流す (端で 2 秒止まる)
    local over = UI.title.AbsoluteSize.X - UI.titleClip.AbsoluteSize.X
    if over > 2 then
        marquee += dt
        local k = RootScale.Scale
        local travel = over / k / 26
        local cycle = 2 + travel + 2 + travel
        local ph = marquee % cycle
        local x
        if ph < 2 then x = 0
        elseif ph < 2 + travel then x = (ph - 2) / travel
        elseif ph < 4 + travel then x = 1
        else x = 1 - (ph - 4 - travel) / travel end
        x = x * x * (3 - 2 * x)
        UI.title.Position = UDim2.fromOffset(-math.floor(x * over / k), 0)
    else
        marquee = 0
        UI.title.Position = UDim2.fromOffset(0, 0)
    end

    -- 歌詞
    if Settings.LyricsOn and State.Shown then
        local idx, prog = lyricAt(State.ProgressMs + Settings.OffsetMs)
        local changed = idx ~= State.LyricIdx or Lyrics.forceChange
        State.LyricIdx = idx
        Lyrics.forceChange = false
        local fn = Lyrics[Settings.Lyrics .. "_Update"]
        if fn then fn(idx, prog, changed) end
    end

    if saveAt and os.clock() > saveAt then
        saveAt = nil
        flushSettings()
    end
end))

-- ===================================================================
-- 表示 / 非表示 (Right Shift)
-- ===================================================================
local function setShown(on)
    State.Shown = on
    CardPop:Set(on)
    if not on and SetPop.open then UI.openSettings(false) end
    Lyrics.Toggle(Settings.LyricsOn)
    if not on then Island:Hide() end
end
conn(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then setShown(not State.Shown) end
end))

-- 片付け (もう一度読み込んだ時に前のものを消す)
pcall(function()
    local G = (type(getgenv) == "function" and getgenv()) or _G
    -- ほかのスクリプト (LarpHUB など) から島にお知らせを出す: G.RofyIsland.Flash("Sigil", "ON", 1.6, 画像)
    G.RofyIsland = {
        Flash = function(main, sub, duration, image) Island:Flash(main, sub, duration, image) end,
        -- 島を借りる: { name = "LarpHUB", image = 画像, onClick = 押した時 } / 返す: nil
        SetHost = function(h) Island:SetHost(h) end,
        -- 借りている側の表示 (名前とロゴ) を出しておくか
        SetRest = function(on) Island:SetRest(on) end,
    }
    G.RofyCleanup = function()
        G.RofyIsland = nil
        for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
        pcall(function() ContextActionService:UnbindAction("RofyWheel") end)
        pcall(function() Gui:Destroy() end)
        flushSettings()
    end
end)

-- 始める
applyGlass()
paintModes()
setMini(Settings.Mini, true)
setShown(true)
UI.setVolumeLocal(State.Volume)
print(T.loadedMsg)
