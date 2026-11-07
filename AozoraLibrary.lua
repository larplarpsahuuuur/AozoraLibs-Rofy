local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local Lib = { Flags = {}, Windows = {}, Version = "1.3", Build = 13, Name = "Aozora Library" }

-- ========================================================================
-- theme / fonts
-- ========================================================================
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local Theme = {
    Background = rgb(17, 12, 16),
    Surface = rgb(23, 16, 21),
    Surface2 = rgb(29, 20, 26),
    Surface3 = rgb(50, 34, 45),
    Stroke = rgb(46, 32, 41),
    StrokeHover = rgb(116, 76, 99),
    Accent = rgb(255, 168, 204),
    AccentSoft = rgb(255, 216, 231),
    AccentDark = rgb(34, 14, 26),
    Text = rgb(247, 234, 241),
    Muted = rgb(164, 136, 153),
    Success = rgb(150, 220, 170),
    Warning = rgb(240, 182, 112),
    Error = rgb(240, 120, 142),
}
Lib.Theme = Theme

-- テーマ: CreateWindow({ Theme = "Midnight" }) か Theme = { Accent = Color3, ... } (足りない色は Sakura のまま)。
-- 色は作る時に読むので、ウィンドウを作る前に決める
Lib.Themes = {
    Sakura = table.clone(Theme),
    -- iOS のダークモードの色 (systemBlue / systemGreen / systemOrange / systemRed、灰色の段階)
    iOS = {
        Background = rgb(18, 18, 20), Surface = rgb(28, 28, 30), Surface2 = rgb(36, 36, 38), Surface3 = rgb(58, 58, 60),
        Stroke = rgb(44, 44, 46), StrokeHover = rgb(72, 72, 74), Accent = rgb(10, 132, 255), AccentSoft = rgb(100, 180, 255),
        AccentDark = rgb(255, 255, 255), Text = rgb(255, 255, 255), Muted = rgb(142, 142, 147),
        Success = rgb(48, 209, 88), Warning = rgb(255, 159, 10), Error = rgb(255, 69, 58),
    },
    Aozora = {
        Background = rgb(10, 14, 22), Surface = rgb(14, 20, 31), Surface2 = rgb(19, 27, 41), Surface3 = rgb(34, 48, 70),
        Stroke = rgb(30, 43, 63), StrokeHover = rgb(74, 112, 160), Accent = rgb(126, 196, 255), AccentSoft = rgb(200, 232, 255),
        AccentDark = rgb(8, 22, 40), Text = rgb(234, 243, 252), Muted = rgb(128, 150, 176),
    },
    Midnight = {
        Background = rgb(12, 12, 18), Surface = rgb(17, 17, 25), Surface2 = rgb(23, 23, 33), Surface3 = rgb(42, 42, 58),
        Stroke = rgb(38, 38, 54), StrokeHover = rgb(86, 88, 128), Accent = rgb(150, 170, 255), AccentSoft = rgb(206, 214, 255),
        AccentDark = rgb(14, 16, 34), Text = rgb(236, 238, 248), Muted = rgb(138, 142, 170),
    },
    Matcha = {
        Background = rgb(12, 16, 13), Surface = rgb(17, 22, 18), Surface2 = rgb(22, 29, 24), Surface3 = rgb(40, 52, 43),
        Stroke = rgb(36, 47, 39), StrokeHover = rgb(84, 112, 92), Accent = rgb(168, 220, 160), AccentSoft = rgb(214, 240, 208),
        AccentDark = rgb(16, 30, 18), Text = rgb(234, 244, 236), Muted = rgb(134, 156, 140),
    },
    Ember = {
        Background = rgb(17, 12, 10), Surface = rgb(23, 16, 13), Surface2 = rgb(30, 21, 17), Surface3 = rgb(54, 38, 30),
        Stroke = rgb(48, 34, 27), StrokeHover = rgb(124, 84, 62), Accent = rgb(255, 170, 120), AccentSoft = rgb(255, 216, 190),
        AccentDark = rgb(36, 18, 10), Text = rgb(248, 238, 232), Muted = rgb(168, 140, 126),
    },
    Mono = {
        Background = rgb(13, 13, 13), Surface = rgb(19, 19, 19), Surface2 = rgb(25, 25, 25), Surface3 = rgb(46, 46, 46),
        Stroke = rgb(40, 40, 40), StrokeHover = rgb(100, 100, 100), Accent = rgb(240, 240, 240), AccentSoft = rgb(255, 255, 255),
        AccentDark = rgb(20, 20, 20), Text = rgb(240, 240, 240), Muted = rgb(140, 140, 140),
    },
}
Lib.Themes.Default = Lib.Themes.Sakura -- Rayfield の Theme = "Default"

-- アイコンの四角に使う色 (iOS の設定アプリの色)。IconColor = Aozora.Colors.orange のように使える
local IOS = {
    blue = rgb(10, 132, 255), green = rgb(48, 209, 88), orange = rgb(255, 159, 10), red = rgb(255, 69, 58),
    pink = rgb(255, 55, 95), purple = rgb(191, 90, 242), indigo = rgb(94, 92, 230), teal = rgb(64, 200, 224),
    yellow = rgb(255, 214, 10), gray = rgb(142, 142, 147), mint = rgb(102, 212, 207), brown = rgb(172, 142, 104),
}
Lib.Colors = IOS

function Lib:SetTheme(t)
    if type(t) == "string" then t = Lib.Themes[t] end
    if type(t) ~= "table" then return false end
    for k, v in pairs(Lib.Themes.Sakura) do Theme[k] = v end
    for k, v in pairs(t) do
        if typeof(v) == "Color3" and Theme[k] ~= nil then Theme[k] = v end
    end
    return true
end

local function loadFont(family, weight)
    local ok, f = pcall(Font.new, "rbxasset://fonts/families/" .. family .. ".json", weight)
    return ok and f or Font.fromEnum(Enum.Font.GothamMedium)
end

local Fonts = {
    Regular = loadFont("BuilderSans", Enum.FontWeight.Regular),
    Medium = loadFont("BuilderSans", Enum.FontWeight.Medium),
    Bold = loadFont("BuilderSans", Enum.FontWeight.Bold),
    -- 見出しも本文と同じ字体の太字 (iOS の SF Pro に近い、すっきりした形)
    Display = loadFont("BuilderSans", Enum.FontWeight.Bold),
}
Lib.Fonts = Fonts

-- ========================================================================
-- helpers
-- ========================================================================
-- アニメーション速度 (UI 設定): 1 = 普通, 0.6 = 速い, 1.6 = ゆっくり, 0 = なし
Lib.AnimScale = 1
Lib.Tooltips = true

local infoCache = {}
local function tween(obj, props, t, style, dir)
    t = (t or 0.3) * Lib.AnimScale
    if t <= 0 then
        -- アニメーションなし: すぐに値を入れる
        for k, v in pairs(props) do obj[k] = v end
        return { Cancel = function() end, Completed = { Connect = function() end } }
    end
    -- Exponential: すっと動いて、ゆっくり止まる
    style = style or Enum.EasingStyle.Exponential
    dir = dir or Enum.EasingDirection.Out
    local function infoFor(s)
        local key = t .. s.Name .. dir.Name
        local info = infoCache[key]
        if not info then
            info = TweenInfo.new(t, s, dir)
            infoCache[key] = info
        end
        return info
    end
    -- 行き過ぎて戻る動き (Back / Elastic) は、色や透明度に使うと一瞬ちがう色になる。
    -- 位置や大きさだけ行き過ぎさせて、色と透明度は Exponential で動かす
    if style == Enum.EasingStyle.Back or style == Enum.EasingStyle.Elastic then
        local flat
        for k, v in pairs(props) do
            if typeof(v) == "Color3" or string.find(k, "Transparency", 1, true) then
                flat = flat or {}
                flat[k] = v
            end
        end
        if flat then
            local rest = {}
            for k, v in pairs(props) do
                if flat[k] == nil then rest[k] = v end
            end
            TweenService:Create(obj, infoFor(Enum.EasingStyle.Exponential), flat):Play()
            if next(rest) == nil then return { Cancel = function() end, Completed = { Connect = function() end } } end
            props = rest
        end
    end
    local tw = TweenService:Create(obj, infoFor(style), props)
    tw:Play()
    return tw
end

local function new(class, props)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(p, r)
    return new("UICorner", { CornerRadius = (typeof(r) == "UDim") and r or UDim.new(0, r or 8), Parent = p })
end

local function stroke(p, color, tr, th)
    return new("UIStroke", {
        Color = color or Theme.Stroke, Transparency = tr or 0, Thickness = th or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p,
    })
end

local function pad(p, l, r, t, b)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r),
        PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b), Parent = p,
    })
end

local function label(props)
    local o = new("TextLabel", {
        BackgroundTransparency = 1, FontFace = Fonts.Medium, TextColor3 = Theme.Text, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local parent
    for k, v in pairs(props) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    o.Parent = parent
    return o
end

local function isClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local GuiService = game:GetService("GuiService")

-- AbsolutePosition はトップバーの下が原点。GetMouseLocation は画面の左上が原点なので、
-- 差を引いて AbsolutePosition と同じ座標にそろえる
local function mouse()
    return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Aozora] callback error: " .. tostring(err)) end
end

local function damp(a, b, speed, dt)
    if Lib.AnimScale <= 0 then return b end
    return a + (b - a) * (1 - math.exp(-(speed / Lib.AnimScale) * dt))
end

local function guiParent(gui, override)
    if override then
        gui.Parent = override
        return
    end
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h and pcall(function() gui.Parent = h end) then return end
    end
    if pcall(function() gui.Parent = CoreGui end) then return end
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function toKeyCode(k)
    if typeof(k) == "EnumItem" then return k end
    if type(k) == "string" and k ~= "" then
        local ok, v = pcall(function() return Enum.KeyCode[k] end)
        if ok then return v end
        warn("[Aozora] unknown key: " .. k)
    end
    return nil
end

-- 名前の別名 (Rayfield 風の書き方もそのまま通す)
local function opts(o, aliases)
    local t = {}
    if type(o) == "string" then t.Name = o elseif type(o) == "table" then for k, v in pairs(o) do t[k] = v end end
    t.Name = t.Name or t.Title
    t.Desc = t.Desc or t.Description
    if t.Range then
        t.Min = t.Min or t.Range[1]
        t.Max = t.Max or t.Range[2]
    end
    t.Step = t.Step or t.Increment
    for from, to in pairs(aliases or {}) do
        if t[to] == nil and t[from] ~= nil then t[to] = t[from] end
    end
    return t
end

-- 桜の花のロゴ (5 枚の花びら + 花芯)。パーツは Frame だけで作る
local function sakuraLogo(parent, size, color)
    local holder = new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
    local petals = {}
    for i = 1, 5 do
        local a = math.rad(i * 72 - 90)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(a) * size * 0.23, 0.5, math.sin(a) * size * 0.23),
            Size = UDim2.fromOffset(size * 0.3, size * 0.46),
            Rotation = math.deg(a) + 90,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Parent = holder,
        })
        corner(f, UDim.new(1, 0))
        petals[i] = f
    end
    local core = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.18, size * 0.18), BackgroundColor3 = Theme.AccentDark,
        BorderSizePixel = 0, ZIndex = 2, Parent = holder,
    })
    corner(core, UDim.new(1, 0))
    return holder, petals
end

-- 画像 (アップロードしたロゴなど)。読み込めるまでは代わりの絵 (fallback) を出しておき、
-- 読み込めたらふわっと入れ替える。読み込めなければ代わりの絵のまま
local ContentProvider = game:GetService("ContentProvider")
-- 数字 → rbxassetid:// 。0 や画像でない文字列 (Lucide のアイコン名など) は「画像なし」として扱う
local function assetId(id)
    if id == nil or id == 0 or id == "" or id == "0" then return nil end
    id = tostring(id)
    if id:match("^%d+$") then return "rbxassetid://" .. id end
    -- rbxassetid:// / rbxasset:// / rbxthumb:// (サムネイル) / http(s)://
    if id:match("^rbx%a+://") or id:match("^https?://") then return id end
    return nil
end

-- 固定のロゴ (キーの画面・読み込みのタブ・サイドバー・通知などすべてで使う)
-- サムネイル (rbxthumb) で読むと、画像の ID でも decal の ID でも出る
local LOGO_ASSET = "113611982917241"
-- 固定の Discord サーバー (読み込みのタブのボタン・キーの画面・自動の招待で使う)
local DISCORD_INVITE = "8ywjTTpqaa"
Lib.DiscordInvite = DISCORD_INVITE
local function thumbOf(n) return "rbxthumb://type=Asset&id=" .. n .. "&w=420&h=420" end
Lib.LogoId = thumbOf(LOGO_ASSET)
Lib.IconId = Lib.LogoId
-- 先に読み込んでおく (最初に出る画面でもすぐに表示されるように)
task.spawn(function()
    local probe = Instance.new("ImageLabel")
    probe.Image = Lib.LogoId
    pcall(function() ContentProvider:PreloadAsync({ probe }) end)
    probe:Destroy()
end)

-- 読み込む候補: rbxassetid:// が失敗したらサムネイルで、サムネイルが失敗したら rbxassetid:// で試す
local function imageCandidates(id)
    local list = { id }
    local n = id:match("^rbxassetid://(%d+)$")
    if n then table.insert(list, thumbOf(n)) end
    local t = id:match("^rbxthumb://.-id=(%d+)")
    if t then table.insert(list, "rbxassetid://" .. t) end
    return list
end

local function image(parent, id, size, pos, fallback, alpha)
    local holder = new("Frame", { Size = size, Position = pos or UDim2.new(), BackgroundTransparency = 1, Parent = parent })
    local fb = fallback and fallback(holder)
    id = assetId(id)
    if not id then return holder, fb, nil end
    local img = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = id, ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = holder,
    })
    task.spawn(function()
        -- 候補を順に、それぞれ 2 回まで試す (通信が一瞬切れただけで桜のままにならないように)
        local ok = false
        for _, cand in ipairs(imageCandidates(id)) do
            for try = 1, 2 do
                if not img.Parent then return end
                img.Image = cand
                pcall(function()
                    ContentProvider:PreloadAsync({ img }, function(_, status)
                        ok = status == Enum.AssetFetchStatus.Success
                    end)
                end)
                if ok or img.IsLoaded then ok = true break end
                if try == 1 then task.wait(0.6) end
            end
            if ok then break end
        end
        if ok then
            tween(img, { ImageTransparency = alpha or 0 }, 0.4)
            if fb then
                if fb:IsA("TextLabel") then tween(fb, { TextTransparency = 1 }, 0.3) end
                for _, d in ipairs(fb:GetDescendants()) do
                    if d:IsA("GuiObject") then tween(d, { BackgroundTransparency = 1 }, 0.3) end
                end
                task.delay(0.3, function() fb.Visible = false end)
            end
        else
            warn("[Aozora] image could not load: " .. id .. " (decal の ID ではなく画像の ID を指定してください)")
        end
    end)
    return holder, fb, img
end
Lib.Image = image

-- CanvasGroup を使わないフェード: 中の部品の透明度をまとめて動かす。
-- 最初に呼ばれた時の値を「見えている時の透明度」として覚えておき、alpha (0〜1) でその間を動かす
local FADE_PROPS = {
    TextLabel = { "TextTransparency", "BackgroundTransparency" }, TextButton = { "TextTransparency", "BackgroundTransparency" },
    TextBox = { "TextTransparency", "BackgroundTransparency" }, ImageLabel = { "ImageTransparency", "BackgroundTransparency" },
    ImageButton = { "ImageTransparency", "BackgroundTransparency" }, Frame = { "BackgroundTransparency" },
    UIStroke = { "Transparency" },
}
local fadeBase = setmetatable({}, { __mode = "k" })
local function fadeTree(root, alpha, t)
    local list = root:GetDescendants()
    table.insert(list, root)
    for _, d in ipairs(list) do
        local props = FADE_PROPS[d.ClassName]
        if props then
            local base = fadeBase[d]
            if not base then
                base = {}
                for _, p in ipairs(props) do base[p] = d[p] end
                fadeBase[d] = base
            end
            local goal = {}
            for p, b in pairs(base) do goal[p] = b + (1 - b) * (1 - alpha) end
            if t and t > 0 then tween(d, goal, t) else for p, v in pairs(goal) do d[p] = v end end
        end
    end
end

-- アイコン
--   1. Acon (Lucide などの 1 枚ずつの画像)。getgenv().Acon があればそれを、無ければ Lucide の一覧を直接読む
--   2. アイコンシート (assets/aozora_icons.png を上げた ID。CreateWindow({ IconSheet = ID }))
--   3. 文字の記号
-- の順に使う。タブなどの Icon には、下の名前のほか Lucide の名前 ("gamepad-2") や "phosphor:house" も書ける
Lib.IconSheet = nil
Lib.Acon = nil
local ICONS = {
    close = 0, minimize = 1, search = 2, chevron_down = 3, chevron_right = 4, check = 5, key = 6, arrow_right = 7,
    discord = 8, link = 9, copy = 10, eye = 11, eye_off = 12, lock = 13, info = 14, success = 15,
    warning = 16, error = 17, settings = 18, home = 19, bell = 20, user = 21, external = 22, refresh = 23,
    trash = 24, save = 25, folder = 26, keyboard = 27, star = 28, sparkle = 29, menu = 30, plus = 31,
}
-- ライブラリの中の名前 → Lucide の名前
local LUCIDE = {
    close = "x", minimize = "minus", search = "search", chevron_down = "chevron-down", chevron_right = "chevron-right",
    check = "check", key = "key-round", arrow_right = "arrow-right", discord = "message-circle", link = "link",
    copy = "copy", eye = "eye", eye_off = "eye-off", lock = "lock", info = "info", success = "circle-check",
    warning = "triangle-alert", error = "circle-x", settings = "settings", home = "house", bell = "bell", user = "user",
    external = "external-link", refresh = "refresh-cw", trash = "trash-2", save = "save", folder = "folder",
    keyboard = "keyboard", star = "star", sparkle = "sparkles", menu = "menu", plus = "plus",
}
-- どれも無い時の代わりの記号。Roblox の字体で表示できるものだけ (無いものは何も出さない)
local GLYPH = {
    close = "×", minimize = "–", chevron_down = "›", chevron_right = "›", check = "✓", arrow_right = "→",
    discord = "◎", eye = "○", eye_off = "◌", info = "i", success = "✓", warning = "!", error = "×",
    external = "↗", star = "☆", plus = "+",
}
Lib.IconNames = ICONS

-- ブランドのロゴ (Lucide には無いので Phosphor Fill の ID をそのまま持つ。一覧を読まなくても出る)
local BRAND = {
    discord = 94637865026241, youtube = 118246649729916, github = 129788421705202, twitter = 73162955618436,
    xcom = 137327112516552, tiktok = 95403407971534, instagram = 89463447523022, telegram = 113317195920722,
    twitch = 119027185154333, reddit = 127312917891326, spotify = 127378553089349, steam = 131215566333685,
    patreon = 86037176885545, linktree = 99143281698184,
}
BRAND["x-logo"] = BRAND.xcom
local BRAND_COLOR = {
    discord = rgb(88, 101, 242), youtube = rgb(255, 48, 64), github = rgb(240, 246, 252), twitter = rgb(29, 155, 240),
    tiktok = rgb(254, 44, 85), instagram = rgb(225, 48, 108), telegram = rgb(38, 165, 228), twitch = rgb(145, 70, 255),
    reddit = rgb(255, 69, 0), spotify = rgb(30, 215, 96), patreon = rgb(255, 66, 77),
}
Lib.Brands = BRAND
-- URL からロゴを選ぶ (キーシステムのリンクなど)
local function brandOf(url)
    url = string.lower(tostring(url or ""))
    if url:find("discord") then return "discord" end
    if url:find("youtu") then return "youtube" end
    for _, pair in ipairs({
        { "github", "github" }, { "tiktok", "tiktok" }, { "instagram", "instagram" }, { "t%.me/", "telegram" },
        { "telegram", "telegram" }, { "twitch", "twitch" }, { "reddit", "reddit" }, { "spotify", "spotify" },
        { "steam", "steam" }, { "patreon", "patreon" }, { "linktr", "linktree" }, { "twitter", "twitter" }, { "x%.com/", "xcom" },
    }) do
        if url:find(pair[1]) then return pair[2] end
    end
    return nil
end

-- Acon を用意する (ウィンドウを作る時に 1 回。Icons = false で使わない)
local lucideSet
local function setupIcons(o)
    if o.Icons == false or Lib.Acon or lucideSet then return end
    local G = (type(getgenv) == "function" and getgenv()) or _G
    if type(G.Acon) == "table" and G.Acon.Id then
        Lib.Acon = G.Acon
        return
    end
    -- Acon が無ければ、Lucide の一覧だけを直接読む
    local ok, set = pcall(function()
        local fn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Nebula-Icon-Library/master/LucideIcons.luau"))
        return fn and fn()
    end)
    if ok and type(set) == "table" then lucideSet = set else lucideSet = false end
end

-- 名前 → 画像の ID (Acon / Lucide)。無ければ nil
local function aconId(name)
    if type(name) ~= "string" then return nil end
    local brand = BRAND[string.lower(name)] or BRAND[string.match(string.lower(name), "^(%w+)%-logo$") or ""]
    if brand then return brand end
    local mapped = LUCIDE[name] or name
    if Lib.Acon then
        local ok, id = pcall(Lib.Acon.Id, Lib.Acon, mapped)
        return ok and id or nil
    end
    if lucideSet then
        local plain = string.match(mapped, "^[Ll]ucide:(.+)$") or mapped
        return tonumber(lucideSet[plain])
    end
    return nil
end

-- そのアイコンを表示できるか
local function hasIcon(name)
    return aconId(name) ~= nil or (Lib.IconSheet ~= nil and ICONS[name] ~= nil) or GLYPH[name] ~= nil
end

local function icon(parent, name, size, color, props)
    local id = aconId(name)
    local idx = ICONS[name]
    local o
    if id then
        o = new("ImageLabel", {
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = "rbxassetid://" .. id,
            ImageColor3 = color or Theme.Text, ScaleType = Enum.ScaleType.Fit,
        })
    elseif Lib.IconSheet and idx then
        o = new("ImageLabel", {
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = Lib.IconSheet,
            ImageRectOffset = Vector2.new((idx % 8) * 128, math.floor(idx / 8) * 128), ImageRectSize = Vector2.new(128, 128),
            ImageColor3 = color or Theme.Text, ScaleType = Enum.ScaleType.Fit,
        })
    else
        o = new("TextLabel", {
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Text = GLYPH[name] or "",
            FontFace = Fonts.Bold, TextSize = math.floor(size * 0.95), TextColor3 = color or Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
        })
    end
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

-- 画像でも文字でも同じように色と透明度をなめらかに変える
local function iconTween(o, color, transparency, t)
    local props = {}
    if o:IsA("ImageLabel") then
        if color then props.ImageColor3 = color end
        if transparency then props.ImageTransparency = transparency end
    else
        if color then props.TextColor3 = color end
        if transparency then props.TextTransparency = transparency end
    end
    return tween(o, props, t)
end

-- 入れ替え (矢印 → チェックなど)
local function iconSet(o, name)
    if o:IsA("ImageLabel") then
        local id = aconId(name)
        local idx = ICONS[name]
        if id then
            o.Image = "rbxassetid://" .. id
        elseif idx and Lib.IconSheet then
            o.ImageRectOffset = Vector2.new((idx % 8) * 128, math.floor(idx / 8) * 128)
        end
    elseif o:IsA("TextLabel") then
        o.Text = GLYPH[name] or ""
    end
end

-- ========================================================================
-- Window
-- ========================================================================
local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = function(self, k)
    local v = rawget(Tab, k)
    if v ~= nil then return v end
    -- Tab:Toggle(...) も Tab:CreateToggle(...) と同じ
    if type(k) == "string" then return rawget(Tab, "Create" .. k) end
end

function Lib:CreateWindow(o)
    o = opts(o, { LoadingSubtitle = "Subtitle", Keybind = "ToggleUIKeybind" })
    -- Rayfield の書き方: LoadingTitle / LoadingSubtitle は読み込みカードへ、Icon はロゴへ
    if o.Loading == nil and (o.LoadingTitle or o.LoadingSubtitle) then
        o.Loading = { Title = o.LoadingTitle, Text = o.LoadingSubtitle }
    end
    if o.Logo == nil and assetId(o.Icon) then o.Logo = o.Icon end
    if not assetId(o.Icon) then o.Icon = nil end
    -- Discord はいつも固定のサーバー (DISCORD_INVITE)。Discord = { Enabled = false } の時だけ使わない
    do
        local d = type(o.Discord) == "table" and o.Discord or {}
        d.Invite = DISCORD_INVITE
        o.Discord = d
    end
    if o.Theme ~= nil then Lib:SetTheme(o.Theme) end
    if o.IconSheet ~= nil then Lib.IconSheet = assetId(o.IconSheet) end
    setupIcons(o)
    local self = setmetatable({
        Tabs = {}, Flags = {}, Open = true, CurrentTab = nil,
        Keybind = toKeyCode(o.ToggleUIKeybind) or Enum.KeyCode.RightShift,
        MinSize = o.MinSize or Vector2.new(480, 360),
        MaxSize = o.MaxSize or Vector2.new(1100, 760),
        KeepOnScreen = o.KeepOnScreen ~= false,
        _conns = {}, _steps = {}, _keybinds = {}, _toasts = {}, _deps = {}, _destroyed = false,
        _config = o.ConfigurationSaving, _paletteEnabled = o.CommandPalette ~= false,
        Blur = o.Blur ~= false, ShowPetals = o.Petals == true,
    }, Window)
    table.insert(Lib.Windows, self)

    local startSize = (o.Size and Vector2.new(o.Size.X.Offset, o.Size.Y.Offset)) or Vector2.new(640, 480)
    self._size = startSize
    self._sizeTarget = startSize
    self._defaultSize = startSize

    local gui = new("ScreenGui", {
        Name = o.Name or "Aozora", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
    })
    guiParent(gui, o.Parent)
    self.Gui = gui

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    self._pos = vp / 2
    self._posTarget = self._pos

    -- Root: 位置とサイズの基準 (中心アンカー) / Shell: 中身 (CanvasGroup でまとめてフェード)
    local root = new("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(self._pos.X, self._pos.Y),
        Size = UDim2.fromOffset(startSize.X, startSize.Y), BackgroundTransparency = 1, Parent = gui,
    })
    self.Root = root
    self.Scale = new("UIScale", { Parent = root })

    -- Shell は普通の Frame。開閉でフェードしている間だけ CanvasGroup (_fade) の中に入れる
    -- (入れたままだと全体が一度画像になって、文字が少しぼやける)
    self._fade = new("CanvasGroup", {
        Name = "Fade", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = root,
    })
    corner(self._fade, 18)
    local shell = new("Frame", {
        Name = "Shell", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Background, Parent = self._fade,
    })
    corner(shell, 18)
    -- 縁は細い白の線 (iOS のすりガラスの縁のように、ほとんど見えないくらい)
    self._shellStroke = stroke(shell, Color3.new(1, 1, 1), 0.9)
    self.Shell = shell

    -- サイドバーの色はウィンドウ自体の横向きグラデーションで塗る
    -- (別の板を重ねると、角がはみ出したり境目に帯や線が出たりするため。境目の位置は毎フレーム合わせる)
    shell.BackgroundColor3 = Color3.new(1, 1, 1)
    self._sideColor = Theme.Background:Lerp(Theme.Surface, 0.65)
    self._shellGrad = new("UIGradient", { Parent = shell })

    -- ---- sidebar ----
    local sidebar = new("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 170, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = true, Parent = shell,
    })
    self.Sidebar = sidebar

    -- サイドバーの奥を流れる花びら
    self._drift = {}
    for i = 1, 7 do
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 4), BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = sidebar,
        })
        corner(f, UDim.new(1, 0))
        self._drift[i] = { f = f, x = math.random(), y = math.random(), s = 0.02 + math.random() * 0.025, ph = math.random() * 6.28 }
    end

    local header = new("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 72), BackgroundTransparency = 1, Parent = sidebar })
    -- ロゴ: いつも固定のロゴ (LOGO_ASSET)。読み込めるまでの間だけ描いた桜を出す
    -- (Logo / Icon を渡しても変わらない。サイドバー・通知・再表示ボタン・キーの画面で同じロゴ)
    Lib.LogoId = thumbOf(LOGO_ASSET)
    Lib.IconId = Lib.LogoId
    local logoFallback
    local logo = image(header, Lib.LogoId, UDim2.fromOffset(36, 36), UDim2.fromOffset(18, 22), function(h)
        local f = sakuraLogo(h, 28, Theme.Accent)
        f.Position = UDim2.fromOffset(4, 4)
        logoFallback = f
        return f
    end)
    self._logo = logoFallback or logo -- 回すのは描いた桜だけ (画像のロゴは回さない)
    self._logoImage = true
    self._title = label({
        Position = UDim2.fromOffset(60, 24), Size = UDim2.new(1, -70, 0, 22), Text = o.Name or "Aozora",
        FontFace = Fonts.Display, TextSize = 21, Parent = header,
    })
    self._subtitle = label({
        Position = UDim2.fromOffset(60, 45), Size = UDim2.new(1, -70, 0, 14), Text = o.Subtitle or "",
        FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, Parent = header,
    })

    local tabList = new("ScrollingFrame", {
        Name = "Tabs", Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 1, -124),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ZIndex = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sidebar,
    })
    pad(tabList, 14, 14, 4, 4)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = tabList })
    self.TabList = tabList

    -- 選択中のタブの後ろの丸い板。タブを変えると滑って移り、速く動く間は少し縦に伸びる
    self.Indicator = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 34),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, Visible = false,
        ZIndex = 1, Parent = sidebar,
    })
    corner(self.Indicator, 10)
    self._indY = nil

    -- footer: プレイヤー名と表示切替キー
    local footer = new("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12), Size = UDim2.new(1, -28, 0, 28),
        BackgroundTransparency = 1, Parent = sidebar,
    })
    -- 自分のアバター + 名前
    local av = new("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = Theme.Surface3, Image = "", Parent = footer,
    })
    corner(av, UDim.new(1, 0))
    stroke(av, Theme.Accent, 0.5, 1)
    task.spawn(function()
        local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        if ok then av.Image = img end
    end)
    label({
        Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -96, 1, 0), Text = LocalPlayer and LocalPlayer.DisplayName or "",
        FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Muted, Parent = footer,
    })
    local keyChip = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface2, Text = self.Keybind.Name,
        FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted, Parent = footer,
    })
    corner(keyChip, 6)
    stroke(keyChip, Theme.Stroke)
    pad(keyChip, 8, 8, 0, 0)
    self._keyChip = keyChip

    -- ---- content ----
    local content = new("Frame", {
        Name = "Content", Position = UDim2.fromOffset(171, 0), Size = UDim2.new(1, -171, 1, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = shell,
    })
    self.Content = content
    self._pageTitle = label({
        Position = UDim2.fromOffset(24, 16), Size = UDim2.new(1, -110, 0, 30), Text = "",
        FontFace = Fonts.Display, TextSize = 26, Parent = content,
    })
    self._pageDesc = label({
        Position = UDim2.fromOffset(24, 46), Size = UDim2.new(1, -110, 0, 16), Text = "",
        FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, Parent = content,
    })

    -- 右上のボタン (隠す)
    local hideBtn = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 18), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Theme.Surface2, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = content,
    })
    corner(hideBtn, 8)
    local bar = icon(hideBtn, "minimize", 16, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
    hideBtn.MouseEnter:Connect(function() tween(hideBtn, { BackgroundTransparency = 0 }, 0.15) iconTween(bar, Theme.Text, nil, 0.15) end)
    hideBtn.MouseLeave:Connect(function() tween(hideBtn, { BackgroundTransparency = 1 }, 0.2) iconTween(bar, Theme.Muted, nil, 0.2) end)
    hideBtn.MouseButton1Click:Connect(function() self:Toggle(false, true) end)

    self.Pages = new("Frame", {
        Name = "Pages", Position = UDim2.fromOffset(0, 74), Size = UDim2.new(1, 0, 1, -74),
        BackgroundTransparency = 1, Parent = content,
    })

    -- Modal なボタンがあると一人称でもマウスが自由になる
    self._modal = new("TextButton", {
        Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Text = "", Modal = true, Parent = shell,
    })

    -- 検索: 今のタブの要素を名前で絞り込む
    local search = new("TextBox", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -52, 0, 20), Size = UDim2.fromOffset(120, 26),
        BackgroundColor3 = Theme.Surface, BackgroundTransparency = 0.2, Text = "", PlaceholderText = "search",
        PlaceholderColor3 = Theme.Muted, ClearTextOnFocus = false, FontFace = Fonts.Regular, TextSize = 12,
        TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = content,
    })
    corner(search, UDim.new(1, 0))
    local searchStroke = stroke(search, Theme.Stroke)
    pad(search, hasIcon("search") and 30 or 12, 12, 0, 0)
    local searchIcon = icon(search, "search", 13, Theme.Muted, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -20, 0.5, 0),
    })
    search.Focused:Connect(function()
        tween(search, { Size = UDim2.fromOffset(170, 26) }, 0.4)
        tween(searchStroke, { Color = Theme.Accent }, 0.2)
        iconTween(searchIcon, Theme.Accent, nil, 0.2)
    end)
    search.FocusLost:Connect(function()
        if search.Text == "" then tween(search, { Size = UDim2.fromOffset(120, 26) }, 0.4) end
        tween(searchStroke, { Color = Theme.Stroke }, 0.2)
        iconTween(searchIcon, Theme.Muted, nil, 0.2)
    end)
    search:GetPropertyChangedSignal("Text"):Connect(function()
        if self.CurrentTab then self.CurrentTab:_filter(search.Text) end
    end)
    self._search = search
    self._pageTitle.Size = UDim2.new(1, -230, 0, 30)
    self._pageDesc.Size = UDim2.new(1, -230, 0, 16)

    -- overlay (Confirm 用)
    self._overlay = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(6, 2, 5), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 50, Parent = shell,
    })
    corner(self._overlay, 18) -- ウィンドウの丸い角からはみ出さない

    -- notifications (ウィンドウを隠しても見えるよう gui 直下)
    self._toastHolder = new("Frame", {
        -- 既定は iOS のように上の真ん中 (UI 設定や SetNotifyCorner で変えられる)
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(320, 10),
        BackgroundTransparency = 1, Parent = gui,
    })

    self:_enableDrag()
    self:_enableResize()
    self:_bindKeys()
    self:_startLoop()

    -- 開く演出 (読み込みカードからウィンドウへ)
    self._anim = 0
    self._animTarget = 0
    -- キーシステム: 正しいキーが入るまでここで待つ (Rayfield と同じく CreateWindow が止まる)
    if o.KeySystem then
        local passed = self:_keySystem(o)
        if not passed then
            self:Destroy()
            error("[Aozora] key system closed", 0)
        end
    end
    local loading = o.Loading
    if loading == false then
        self._animTarget = 1
    else
        self:_loading(type(loading) == "table" and loading or {}, o)
    end
    self:_extras(o)
    if o.Discord.Enabled ~= false then
        if o.Discord.AutoJoin == false then
            -- 自動で開かない時: 開き終わってから、参加のお誘いの画面
            task.delay((type(loading) == "table" and loading.Duration or 1.4) + 1.2, function()
                if not self._destroyed then self:_discordPrompt(o.Discord) end
            end)
        else
            -- Rofy と同じ: 読み込んだらすぐ、招待をコピーして Discord アプリで招待を開く
            self:_discordAutoJoin(o.Discord)
        end
    end
    if o.KeybindList then
        self.KeybindList = self:CreateKeybindList(type(o.KeybindList) == "table" and o.KeybindList or {})
    end
    return self
end

-- ---- 毎フレームの処理 (ドラッグ・リサイズ・開閉・インジケーター) ----
function Window:_startLoop()
    table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
        if self._destroyed then return end
        dt = math.min(dt, 1 / 20)
        -- 1 つの要素でエラーが出ても他は止めない (同じエラーは 1 回だけ出す)
        for _, fn in ipairs(self._steps) do
            local ok, err = pcall(fn, dt)
            if not ok and not self._stepErr then
                self._stepErr = true
                warn("[Aozora] " .. tostring(err))
            end
        end
    end))

    -- DependsOn: 元のフラグの値が変わった時だけ表示 / ロックを切り替える
    table.insert(self._steps, function()
        for _, d in ipairs(self._deps) do
            local src = self.Flags[d.flag] or Lib.Flags[d.flag]
            if src and src.Get then
                local v = src:Get()
                local ok
                if type(d.value) == "function" then
                    local s, r = pcall(d.value, v)
                    ok = s and r == true
                elseif d.value == nil then
                    ok = v == true or (type(v) == "number" and v ~= 0) or (type(v) == "string" and v ~= "")
                        or (type(v) == "table" and #v > 0) or typeof(v) == "EnumItem"
                elseif type(v) == "table" then
                    ok = table.find(v, d.value) ~= nil
                else
                    ok = v == d.value
                end
                if ok ~= d.state then
                    d.state = ok
                    if d.lock then
                        if d.el.SetLocked then d.el:SetLocked(not ok, d.reason) end
                    elseif d.el.SetVisible then
                        d.el:SetVisible(ok)
                    end
                end
            end
        end
    end)

    table.insert(self._steps, function(dt)
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

        -- サイズ
        self._size = self._size:Lerp(self._sizeTarget, 1 - math.exp(-35 * dt))
        self.Root.Size = UDim2.fromOffset(math.floor(self._size.X + 0.5), math.floor(self._size.Y + 0.5))

        -- UI の大きさ (設定) を基本に、画面に収まらなければさらに縮める
        local fit = math.min(self.UserScale or 1, (vp.X - 24) / self._sizeTarget.X, (vp.Y - 24) / self._sizeTarget.Y)
        self._fit = fit
        self.Shell.BackgroundTransparency = 1 - (self.Opacity or 1)
        -- サイドバーと中身の境目 (幅が変わった時だけ作り直す)
        local edge = math.clamp(170 / math.max(self._size.X, 171), 0.01, 0.98)
        if self._gradEdge ~= edge then
            self._gradEdge = edge
            local sc, bg = self._sideColor, Theme.Background
            self._shellGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, sc), ColorSequenceKeypoint.new(edge, sc),
                ColorSequenceKeypoint.new(math.min(edge + 0.001, 0.999), bg), ColorSequenceKeypoint.new(1, bg),
            })
        end

        -- 開閉はバネで動かす。開く時はほんの少しだけ行き過ぎて戻り (iOS のように)、閉じる時は行き過ぎない
        local target = self._animTarget
        local opening = target >= 1
        local k = opening and 200 or 260
        local c = opening and 21 or 2 * math.sqrt(k)
        self._animVel = self._animVel or 0
        if Lib.AnimScale <= 0 then
            self._anim, self._animVel = target, 0
        else
            local total = dt / math.max(Lib.AnimScale, 0.25)
            local n = math.ceil(total / 0.008)
            local h = total / n
            for _ = 1, n do
                self._animVel = (self._animVel or 0) + ((target - self._anim) * k - (self._animVel or 0) * c) * h
                self._anim = self._anim + self._animVel * h
            end
        end
        if math.abs(self._anim - target) < 0.001 and math.abs(self._animVel) < 0.02 then
            self._anim, self._animVel = target, 0
        end
        local a = self._anim
        local ac = math.clamp(a, 0, 1)
        -- 再表示ボタンへしまう時は、そこへ向かって小さくなりながら消える (戻す時はそこから出てくる)
        self._dockAmt = damp(self._dockAmt or 0, self._dock and 1 or 0, 10, dt)
        local dk = self._dockAmt * (1 - ac)
        local s
        if a > 1 then
            s = 1 + (a - 1) * 0.12
        else
            s = (0.93 + 0.07 * ac) * (1 - self._dockAmt) + (0.2 + 0.8 * ac) * self._dockAmt
        end
        -- 開ききって倍率がちょうど 1 の時は UIScale を 1 に固定する (半端な倍率だと文字がにじむ)
        if a == 1 and math.abs(fit - 1) < 0.001 then
            self.Scale.Scale = 1
        else
            self.Scale.Scale = fit * s
        end
        if a == 1 then
            if self.Shell.Parent ~= self.Root then self.Shell.Parent = self.Root end
        else
            if self.Shell.Parent ~= self._fade then self.Shell.Parent = self._fade end
            -- しまう時は小さくなるのに合わせて早めに薄くする
            self._fade.GroupTransparency = 1 - ac ^ (1 + self._dockAmt * 0.8)
        end
        self.Root.Visible = a > 0.003
        self._dockPos = Vector2.new(vp.X / 2, 33)

        -- 位置
        if self.KeepOnScreen and not self._dragging then
            local half = self._sizeTarget * fit / 2
            local x = math.clamp(self._posTarget.X, half.X + 8, math.max(half.X + 8, vp.X - half.X - 8))
            local y = math.clamp(self._posTarget.Y, half.Y + 8, math.max(half.Y + 8, vp.Y - half.Y - 8))
            self._posTarget = Vector2.new(x, y)
        end
        self._pos = self._pos:Lerp(self._posTarget, 1 - math.exp(-28 * dt))
        local p = self._pos
        if dk > 0.001 then
            -- 縮むほど再表示ボタンの方へ吸い込まれる (始めはゆっくり、終わりは速く)
            p = p:Lerp(self._dockPos, dk ^ 0.7)
        end
        self.Root.Position = UDim2.fromOffset(math.floor(p.X + 0.5), math.floor(p.Y + 0.5))

        -- 選択中のタブの板 (目標へ滑る。動きの速さで少し縦に伸びる)
        local btn = self.CurrentTab and self.CurrentTab._button
        if btn and btn.Parent then
            local s = math.max(self.Scale.Scale, 0.01)
            local y = (btn.AbsolutePosition.Y - self.Sidebar.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2) / s
            local prev = self._indY or y
            self._indY = self._indY and damp(self._indY, y, 18, dt) or y
            local speed = math.abs(self._indY - prev) / math.max(dt, 1e-3)
            self._indStretch = damp(self._indStretch or 0, math.min(speed * 0.012, 10), 20, dt)
            self.Indicator.Visible = true
            self.Indicator.Position = UDim2.fromOffset(14, self._indY)
            self.Indicator.Size = UDim2.new(1, -28, 0, 34 + self._indStretch)
            local listTop, listBottom = 80, (self.Sidebar.AbsoluteSize.Y / s) - 44
            self.Indicator.BackgroundTransparency = (self._indY < listTop or self._indY > listBottom) and 1 or 0.86
        end

        -- メニューの上でホイールを回した時にゲームのカメラ (FOV) が動かないよう、
        -- マウスがウィンドウの上にある間だけホイールを ContextActionService で吸収する。
        -- 吸収した入力はゲーム側で gameProcessed = true になり無視される (こちらのスクロールは動く)
        local over = false
        if self.Open and a > 0.5 then
            local m = mouse()
            local p, sz = self.Root.AbsolutePosition, self.Root.AbsoluteSize
            over = m.X >= p.X and m.X <= p.X + sz.X and m.Y >= p.Y and m.Y <= p.Y + sz.Y
        end
        if over ~= self._wheelSunk then
            self._wheelSunk = over
            local CAS = game:GetService("ContextActionService")
            local name = "AozoraWheel" .. tostring(self):sub(-8)
            if over then
                CAS:BindActionAtPriority(name, function() return Enum.ContextActionResult.Sink end, false,
                    Enum.ContextActionPriority.High.Value + 1000, Enum.UserInputType.MouseWheel)
            else
                CAS:UnbindAction(name)
            end
            self._wheelAction = name
        end

        -- 開いている間はマウスを解放する (ゲーム側のカメラがマウスを中央に固定するため)
        if self.Open and a > 0.5 then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        end
        self._modal.Modal = self.Open

        local now = os.clock()
        -- 開いている間だけ背景をぼかす (すりガラスの感じ。設定で切れる)
        if self.Blur or self._blur then
            if not self._blur then
                self._blur = new("BlurEffect", { Name = "AozoraBlur", Size = 0, Parent = game:GetService("Lighting") })
            end
            -- 確認ダイアログを出している間は少し強くぼかす
            local want = (self.Blur and self.Open) and (12 + (self._blurBoost or 0)) * ac or 0
            self._blurSize = damp(self._blurSize or 0, want, 10, dt)
            self._blur.Size = self._blurSize
            self._blur.Enabled = self._blurSize > 0.2
        end

        -- サイドバーの奥を流れる花びら (設定で ON にした時だけ)
        for _, d in ipairs(self._drift) do
            d.f.Visible = self.ShowPetals == true
            d.y = d.y + d.s * dt
            if d.y > 1.05 then
                d.y = -0.05
                d.x = math.random()
            end
            d.f.Position = UDim2.new(d.x, math.sin(now * 0.8 + d.ph) * 10, d.y, 0)
            d.f.Rotation = (now * 40 + d.ph * 57) % 360
        end
    end)
end

-- ---- 読み込み: 画面の上にカプセルのタブが降りてきて、終わるとそのままウィンドウへ形を変えて開く ----
--   [ (ロゴ)  名前 · 今の段階        ● ━ ●   (discord) | 64% ]
--   ・丸い点が上から少し弾んで降り、横に伸びてタブになる。下にやわらかい影
--   ・ロゴの後ろで光がゆっくり息をする。名前の上を光が流れる
--   ・段階の文字は下から浮かんで入れ替わり、幅もなめらかに伸び縮みする。右の点は今の段階だけ横に伸びる
--   ・下の縁の細いバーと % は毎フレーム進む。終わるとバーが緑に光り、ロゴがチェックに変わってからウィンドウへ広がる
function Window:_loading(l, o)
    local H = 46
    local TOP = 18
    local TS = game:GetService("TextService")
    local alive = true

    -- 影 (タブの外に置く。タブの中だと CanvasGroup で切り取られる)
    local shadowHolder = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -H), Size = UDim2.fromOffset(H, H),
        BackgroundTransparency = 1, ZIndex = 199, Parent = self.Gui,
    })
    local shadows = {}
    for i, sz in ipairs({ 8, 18, 32 }) do
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 5 + i * 2), Size = UDim2.new(1, sz, 1, sz),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 199, Parent = shadowHolder,
        })
        corner(f, UDim.new(1, 0))
        shadows[i] = { f = f, base = ({ 0.82, 0.9, 0.95 })[i] }
    end
    local function shadowAlpha(a, t)
        for _, s in ipairs(shadows) do tween(s.f, { BackgroundTransparency = 1 - (1 - s.base) * a }, t or 0.4) end
    end

    local pill = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -H), Size = UDim2.fromOffset(H, H),
        BackgroundColor3 = Theme.Background, BackgroundTransparency = 1, ZIndex = 200, Parent = self.Gui,
    })
    local pc = corner(pill, UDim.new(0, H / 2))
    local ps = stroke(pill, Color3.new(1, 1, 1), 1)
    -- 縁は上だけかすかに光る
    new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.2, 0.85), Parent = ps })
    -- 上のつや
    local sheen = new("Frame", {
        Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 200, Parent = pill,
    })
    corner(sheen, UDim.new(0, H / 2))
    new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.94, 1), Parent = sheen })
    -- タブと影はいつも同じ場所・大きさ
    local follow = RunService.RenderStepped:Connect(function()
        shadowHolder.Position = pill.Position
        shadowHolder.Size = pill.Size
    end)

    -- 中身はまとめてフェードさせる (角からはみ出さないよう、中も丸める)
    local inner = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 201, Parent = pill })
    corner(inner, UDim.new(0, H / 2))

    -- 左: ロゴ (後ろで光が息をする) / 名前 / 点 / 今の段階
    local row = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(0, H),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 202, Parent = inner,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row,
    })
    local logoBox = new("Frame", { Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 202, Parent = row })
    local glow = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 202, Parent = logoBox,
    })
    corner(glow, UDim.new(1, 0))
    local logo
    local logoHolder = image(logoBox, Lib.LogoId, UDim2.fromOffset(24, 24), UDim2.fromOffset(2, 2), function(h)
        logo = sakuraLogo(h, 22, Theme.Accent)
        logo.Position = UDim2.fromOffset(1, 1)
        return logo
    end)
    logoHolder.ZIndex = 203
    local logoScale = new("UIScale", { Parent = logoHolder })
    -- 終わった時に出すチェック
    local check = icon(logoBox, "check", 15, Theme.AccentDark, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 205,
    })
    iconTween(check, nil, 1, 0)
    local checkScale = new("UIScale", { Scale = 0.4, Parent = check })

    local name = label({
        Size = UDim2.fromOffset(0, H), AutomaticSize = Enum.AutomaticSize.X, Text = l.Title or o.Name or "Aozora",
        FontFace = Fonts.Bold, TextSize = 14, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2, ZIndex = 202, Parent = row,
    })
    -- 名前の上を光が流れる
    local nameShine = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Text), ColorSequenceKeypoint.new(0.42, Theme.Text),
            ColorSequenceKeypoint.new(0.5, Theme.AccentSoft), ColorSequenceKeypoint.new(0.58, Theme.Text),
            ColorSequenceKeypoint.new(1, Theme.Text),
        }),
        Offset = Vector2.new(-1, 0), Parent = name,
    })
    local dot = new("Frame", { Size = UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.Muted, BorderSizePixel = 0, LayoutOrder = 3, ZIndex = 202, Parent = row })
    corner(dot, UDim.new(1, 0))
    -- 段階の文字: 入れ替わる時に上下に動くので、切り抜きの枠に入れる
    local statusClip = new("Frame", {
        Size = UDim2.fromOffset(20, H), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 4, ZIndex = 202, Parent = row,
    })
    local status = label({
        Size = UDim2.fromScale(1, 1), Text = "", FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted,
        TextTruncate = Enum.TextTruncate.None, ZIndex = 202, Parent = statusClip,
    })

    -- 右: 段階の点 / (Discord) | 何 %
    local right = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -15, 0.5, 0), Size = UDim2.fromOffset(0, H),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 202, Parent = inner,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = right,
    })
    local duration = l.Duration or 1.4
    local steps = l.Steps or { l.Text or o.Subtitle or "preparing", "loading visuals", "almost there" }
    local dotsRow = new("Frame", { Size = UDim2.fromOffset(0, 6), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 202, Parent = right })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = dotsRow,
    })
    local stepDots = {}
    for i = 1, #steps do
        local d = new("Frame", {
            Size = UDim2.fromOffset(5, 5), BackgroundColor3 = Theme.Muted, BackgroundTransparency = 0.5,
            BorderSizePixel = 0, LayoutOrder = i, ZIndex = 202, Parent = dotsRow,
        })
        corner(d, UDim.new(1, 0))
        stepDots[i] = d
    end
    local function paintDots(cur)
        for i, d in ipairs(stepDots) do
            local on = i == cur
            tween(d, {
                Size = UDim2.fromOffset(on and 14 or 5, 5),
                BackgroundColor3 = (i <= cur) and Theme.Accent or Theme.Muted,
                BackgroundTransparency = on and 0 or ((i < cur) and 0.35 or 0.5),
            }, 0.45, Enum.EasingStyle.Quint)
        end
    end
    local invite = type(o.Discord) == "table" and o.Discord.Enabled ~= false and o.Discord.Invite
    if invite and hasIcon("discord") then
        local b = new("TextButton", {
            Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Theme.Surface2, BackgroundTransparency = 1, Text = "",
            AutoButtonColor = false, LayoutOrder = 2, ZIndex = 203, Parent = right,
        })
        corner(b, UDim.new(1, 0))
        local ic = icon(b, "discord", 15, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 204 })
        local bs = new("UIScale", { Parent = b })
        b.MouseEnter:Connect(function() tween(b, { BackgroundTransparency = 0 }, 0.2) iconTween(ic, BRAND_COLOR.discord or Theme.Text, nil, 0.2) end)
        b.MouseLeave:Connect(function() tween(b, { BackgroundTransparency = 1 }, 0.3) tween(bs, { Scale = 1 }, 0.3) iconTween(ic, Theme.Muted, nil, 0.3) end)
        b.MouseButton1Down:Connect(function() tween(bs, { Scale = 0.88 }, 0.1) end)
        b.MouseButton1Up:Connect(function() tween(bs, { Scale = 1 }, 0.4, Enum.EasingStyle.Back) end)
        b.MouseButton1Click:Connect(function() Lib:JoinDiscord(invite) end)
    end
    new("Frame", { Size = UDim2.fromOffset(1, 16), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, LayoutOrder = 3, ZIndex = 202, Parent = right })
    local pct = label({
        Size = UDim2.fromOffset(36, H), Text = "0%", FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 4, ZIndex = 202, Parent = right,
    })

    -- 下の縁の細い進みのバー (光が流れる)
    local track = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, -44, 0, 2),
        BackgroundColor3 = Theme.Surface3, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 202, Parent = inner,
    })
    corner(track, UDim.new(1, 0))
    local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 203, Parent = track })
    corner(fill, UDim.new(1, 0))
    local barShine = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.45, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255):Lerp(Theme.AccentSoft, 0.5)),
            ColorSequenceKeypoint.new(0.55, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
        }),
        Parent = fill,
    })

    -- 幅: 中身の幅 + 余白へ、なめらかに合わせる
    -- (タブは Gui の直下なので UI の大きさの UIScale は掛かっていない。AbsoluteSize がそのまま幅)
    local expanded = false
    local function targetWidth()
        return math.clamp(math.floor(row.AbsoluteSize.X + right.AbsoluteSize.X + 9 + 15 + 28), 220, 560)
    end
    local function fitWidth(t)
        if not alive or not expanded then return end
        tween(pill, { Size = UDim2.fromOffset(targetWidth(), H) }, t or 0.5, Enum.EasingStyle.Quint)
    end
    -- 段階の文字を入れ替える: 前の文字は上へ抜け、新しい文字は下から浮かぶ
    local function setStatus(text)
        local tb = TS:GetTextSize(text, 13, Enum.Font.Gotham, Vector2.new(1000, H))
        tween(statusClip, { Size = UDim2.fromOffset(math.max(tb.X + 12, 20), H) }, 0.45, Enum.EasingStyle.Quint)
        local old = status
        tween(old, { Position = UDim2.fromOffset(0, -12), TextTransparency = 1 }, 0.22, Enum.EasingStyle.Quint)
        task.delay(0.22, function() old:Destroy() end)
        status = label({
            Position = UDim2.fromOffset(0, 12), Size = UDim2.fromScale(1, 1), Text = text, FontFace = Fonts.Regular,
            TextSize = 13, TextColor3 = Theme.Muted, TextTransparency = 1, TextTruncate = Enum.TextTruncate.None,
            ZIndex = 202, Parent = statusClip,
        })
        tween(status, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, 0.5, Enum.EasingStyle.Quint)
        task.delay(0.05, fitWidth, 0.5)
    end

    -- 1. 丸い点が上から少し弾んで降りてくる
    tween(pill, { Position = UDim2.new(0.5, 0, 0, TOP + H / 2), BackgroundTransparency = 0.03 }, 0.55, Enum.EasingStyle.Back)
    tween(ps, { Transparency = 0.82 }, 0.55)
    tween(sheen, { BackgroundTransparency = 0 }, 0.55)
    shadowAlpha(1, 0.55)
    -- 2. 横に伸びてタブになり、中身がふわっと出る
    task.delay(0.38, function()
        if not alive then return end
        expanded = true
        tween(pill, { Size = UDim2.fromOffset(targetWidth(), H) }, 0.6, Enum.EasingStyle.Quint)
        tween(inner, { GroupTransparency = 0 }, 0.5)
    end)

    local started = os.clock() + 0.45
    -- 進み・% ・光・ロゴの息は毎フレーム (段階ごとにカクッと動かない)
    local loop = RunService.RenderStepped:Connect(function(dt)
        local now = os.clock()
        local p = math.clamp((now - started) / duration, 0, 1)
        local e = p < 0.5 and 4 * p * p * p or 1 - (-2 * p + 2) ^ 3 / 2 -- ゆっくり始まり、ゆっくり終わる
        fill.Size = UDim2.fromScale(e, 1)
        pct.Text = string.format("%d%%", math.floor(e * 100 + 0.5))
        barShine.Offset = Vector2.new(((now * 0.7) % 2) - 1, 0)
        nameShine.Offset = Vector2.new(((now * 0.45) % 2.6) - 1.3, 0)
        local breath = 0.5 + 0.5 * math.sin(now * 2.4)
        glow.Size = UDim2.fromOffset(26 + 6 * breath, 26 + 6 * breath)
        glow.BackgroundTransparency = 0.9 - 0.08 * breath
        if logo then logo.Rotation = logo.Rotation + dt * 40 end
    end)

    task.spawn(function()
        task.wait(0.45)
        for i, s in ipairs(steps) do
            if self._destroyed then break end
            setStatus(s)
            paintDots(i)
            task.wait(duration / #steps)
        end
        loop:Disconnect()
        if self._destroyed then
            alive = false
            follow:Disconnect()
            pill:Destroy()
            shadowHolder:Destroy()
            return
        end
        -- 3. できあがり: バーが緑に光り、ロゴがチェックに変わる
        fill.Size = UDim2.fromScale(1, 1)
        pct.Text = "100%"
        tween(fill, { BackgroundColor3 = Theme.Success }, 0.25)
        tween(glow, { BackgroundColor3 = Theme.Success, BackgroundTransparency = 0, Size = UDim2.fromOffset(28, 28) }, 0.3)
        tween(logoScale, { Scale = 0.4 }, 0.2)
        iconTween(check, nil, 0, 0.2)
        tween(checkScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
        setStatus(l.Ready or "ready")
        for _, d in ipairs(stepDots) do tween(d, { BackgroundColor3 = Theme.Success, BackgroundTransparency = 0 }, 0.3) end
        task.wait(0.55)
        -- 4. タブがそのままウィンドウの場所と大きさへ広がり、中身と入れ替わる
        alive = false
        tween(inner, { GroupTransparency = 1 }, 0.2)
        tween(sheen, { BackgroundTransparency = 1 }, 0.2)
        local s = self._sizeTarget * (self._fit or 1)
        local pos = self._posTarget or self._pos
        tween(pill, { Position = UDim2.fromOffset(pos.X, pos.Y), Size = UDim2.fromOffset(s.X, s.Y) }, 0.6, Enum.EasingStyle.Quint)
        tween(pc, { CornerRadius = UDim.new(0, 18) }, 0.6, Enum.EasingStyle.Quint)
        for _, sh in ipairs(shadows) do
            local c = sh.f:FindFirstChildOfClass("UICorner")
            if c then tween(c, { CornerRadius = UDim.new(0, 18) }, 0.6, Enum.EasingStyle.Quint) end
        end
        task.wait(0.4)
        self._anim = 0.6
        self._animTarget = 1
        tween(pill, { BackgroundTransparency = 1 }, 0.3)
        tween(ps, { Transparency = 1 }, 0.3)
        shadowAlpha(0, 0.3)
        task.wait(0.32)
        follow:Disconnect()
        pill:Destroy()
        shadowHolder:Destroy()
    end)
end

-- ---- ドラッグ (何もない所をつかむ) ----
function Window:_enableDrag()
    local start, startPos
    local function begin(input)
        if not isClick(input) or self._resizing then return end
        self._dragging = true
        start = mouse()
        startPos = self._posTarget
    end
    -- ボタンやスクロールの無い所 (サイドバー・見出し・余白) ならどこでもつかめる
    for _, surface in ipairs({ self.Shell, self.Sidebar, self.Content, self.Sidebar:FindFirstChild("Header") }) do
        if surface then surface.InputBegan:Connect(begin) end
    end
    table.insert(self._conns, UserInputService.InputChanged:Connect(function(input)
        if self._dragging and isMove(input) then
            self._posTarget = startPos + (mouse() - start)
        end
    end))
    table.insert(self._conns, UserInputService.InputEnded:Connect(function(input)
        if isClick(input) then self._dragging = false end
    end))
end

-- ---- リサイズ (右下のつまみ。中心アンカーなのでドラッグ量は 2 倍) ----
function Window:_enableResize()
    local grip = new("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(30, 30),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 20, Parent = self.Shell,
    })
    self._grip = grip
    local dots = {}
    for i, off in ipairs({ { 6, 0 }, { 0, 6 }, { 6, 6 }, { -6, 6 }, { 6, -6 }, { 0, 0 } }) do
        if i <= 3 or i == 4 or i == 5 then
            local d = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, off[1] - 4, 0.5, off[2] - 4),
                Size = UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.7,
                BorderSizePixel = 0, ZIndex = 21, Parent = grip,
            })
            corner(d, UDim.new(1, 0))
            table.insert(dots, d)
        end
    end
    local function glow(t)
        for _, d in ipairs(dots) do tween(d, { BackgroundTransparency = t }, 0.15) end
    end
    grip.MouseEnter:Connect(function() if not self._resizing then glow(0.15) end end)
    grip.MouseLeave:Connect(function() if not self._resizing then glow(0.7) end end)

    local start, startSize
    grip.InputBegan:Connect(function(input)
        if not isClick(input) then return end
        self._resizing = true
        start = mouse()
        startSize = self._sizeTarget
        glow(0)
    end)
    table.insert(self._conns, UserInputService.InputChanged:Connect(function(input)
        if self._resizing and isMove(input) then
            local delta = (mouse() - start) / math.max(self.Scale.Scale, 0.01)
            self._sizeTarget = Vector2.new(
                math.clamp(startSize.X + delta.X * 2, self.MinSize.X, self.MaxSize.X),
                math.clamp(startSize.Y + delta.Y * 2, self.MinSize.Y, self.MaxSize.Y))
        end
    end))
    table.insert(self._conns, UserInputService.InputEnded:Connect(function(input)
        if self._resizing and isClick(input) then
            self._resizing = false
            glow(0.7)
        end
    end))
end

-- ---- キー (表示切替 + Keybind 要素) ----
function Window:_bindKeys()
    table.insert(self._conns, UserInputService.InputBegan:Connect(function(input, processed)
        if self._destroyed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if self._listening then
            self._listening(input.KeyCode)
            return
        end
        if UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == self.Keybind then
            self:Toggle()
            return
        end
        -- Ctrl + K: コマンドパレット
        if input.KeyCode == Enum.KeyCode.K and self._paletteEnabled
            and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            self:OpenPalette()
            return
        end
        -- (processed は見ない: ゲームが同じキーを使っていると processed になり、割り当てたキーが効かなくなるため。
        --  チャットなどの文字入力中は、上の GetFocusedTextBox で止めている)
        for _, kb in ipairs(self._keybinds) do
            if not kb._destroyed then -- 消した要素はキーでも動かさない
                local ok, err = pcall(kb._down, kb, input.KeyCode)
                if not ok then warn("[Aozora] keybind: " .. tostring(err)) end
            end
        end
    end))
    table.insert(self._conns, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, kb in ipairs(self._keybinds) do
            if not kb._destroyed then pcall(kb._up, kb, input.KeyCode) end
        end
    end))
end

-- byButton = 右上の最小化ボタンから閉じた (再表示ボタンへしまう)
function Window:Toggle(open, byButton)
    if open == nil then open = not self.Open end
    if open == self.Open then return end
    self.Open = open
    self._animTarget = open and 1 or 0
    if not open then
        local o = self._openOpt
        -- 再表示ボタンが出る時は、ウィンドウをそこへしまう
        self._dock = self._openBtn ~= nil and o ~= false
            and (byButton == true or o == true or UserInputService.TouchEnabled)
        -- 開いている状態から切り替えるので、ここで決めても見た目は飛ばない
        if (self._anim or 0) >= 0.98 then self._dockAmt = self._dock and 1 or 0 end
    end
end

function Window:SetKeybind(key)
    local k = toKeyCode(key)
    if not k then return end
    self.Keybind = k
    self._keyChip.Text = k.Name
end

function Window:SetTitle(t) self._title.Text = t end
function Window:SetSubtitle(t) self._subtitle.Text = t end

function Window:Destroy()
    if self._destroyed then return end
    self._animTarget = 0
    task.delay(0.35, function()
        self._destroyed = true
        for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
        for flag, el in pairs(self.Flags) do
            if Lib.Flags[flag] == el then Lib.Flags[flag] = nil end
        end
        pcall(function() self.Gui:Destroy() end)
        if self._blur then pcall(function() self._blur:Destroy() end) end
        if self._wheelAction then
            pcall(function() game:GetService("ContextActionService"):UnbindAction(self._wheelAction) end)
        end
    end)
    for i, w in ipairs(Lib.Windows) do
        if w == self then table.remove(Lib.Windows, i) break end
    end
end

-- ========================================================================
-- Tabs
-- ========================================================================
function Window:CreateTab(o, imageArg)
    o = opts(o)
    -- Icon には画像の ID か、アイコンの名前 ("home" / "settings" / Lucide の "gamepad-2" / "phosphor:house") を書ける
    local raw = o.Icon or o.Image or imageArg
    local isAsset = type(raw) ~= "string" or string.match(raw, "^%d+$") or string.match(raw, "^rbxasset") or string.match(raw, "^https?://")
    local iconName = (not isAsset and hasIcon(raw)) and raw or nil
    o.Icon = (not iconName) and assetId(raw) or nil
    local tab = setmetatable({ Window = self, Name = o.Name or "Tab", Desc = o.Desc or "", _order = 0, _cards = {}, _iconStyle = o.IconStyle }, Tab)
    table.insert(self.Tabs, tab)

    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Surface2, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, LayoutOrder = #self.Tabs, Parent = self.TabList,
    })
    corner(btn, 10)
    local btnScale = new("UIScale", { Parent = btn })
    local textX = 30
    if iconName then
        tab._icon = icon(btn, iconName, 16, Theme.Muted, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
        textX = 34
    elseif o.Icon then
        tab._icon = new("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1, Image = o.Icon, ImageColor3 = Theme.Muted, Parent = btn,
        })
        textX = 34
    else
        -- アイコンの代わりの小さな花びら: 選ぶと開いて回る
        local g = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(4, 4),
            BackgroundColor3 = Theme.Muted, BorderSizePixel = 0, Parent = btn,
        })
        corner(g, UDim.new(1, 0))
        tab._glyph = g
    end
    tab._label = label({
        Position = UDim2.fromOffset(textX, 0), Size = UDim2.new(1, -textX - 8, 1, 0), Text = tab.Name,
        TextSize = 14, TextColor3 = Theme.Muted, Parent = btn,
    })
    tab._button = btn

    btn.MouseEnter:Connect(function()
        if self.CurrentTab ~= tab then
            tween(btn, { BackgroundTransparency = 0.6 }, 0.2)
            tween(tab._label, { TextColor3 = Theme.Text }, 0.2)
        end
    end)
    btn.MouseLeave:Connect(function()
        tween(btnScale, { Scale = 1 }, 0.3)
        if self.CurrentTab ~= tab then
            tween(btn, { BackgroundTransparency = 1 }, 0.3)
            tween(tab._label, { TextColor3 = Theme.Muted }, 0.3)
        end
    end)
    -- 押すと少し沈み、離すとバネで戻る
    btn.MouseButton1Down:Connect(function() tween(btnScale, { Scale = 0.96 }, 0.12) end)
    btn.MouseButton1Up:Connect(function() tween(btnScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back) end)
    btn.MouseButton1Click:Connect(function() tab:Select() end)

    -- page: 普通の Frame。切り替えのフェード中だけ、中身を CanvasGroup (fade) に入れる
    -- (CanvasGroup は中身を一度画像にするので、入れたままだと文字が少しぼやける)
    local page = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = self.Pages,
    })
    local fade = new("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = page,
    })
    local scroll = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.5,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingEnabled = false, Parent = fade,
    })
    pad(scroll, 24, 24, 4, 18)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = scroll })
    tab._page, tab._fade, tab._scroll = page, fade, scroll

    -- なめらかなスクロール: ホイールで目標を動かし、毎フレーム追いかける
    tab._scrollY, tab._scrollTarget = 0, 0
    local function maxScroll()
        local s = math.max(self.Scale.Scale, 0.01)
        return math.max(0, (scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y) / s)
    end
    -- ホイールはカードやボタンに吸われて ScrollingFrame まで届かないので、全体で受けて
    -- マウスがページの範囲内にある時だけスクロールする
    table.insert(self._conns, UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not (self.Open and self.CurrentTab == tab and page.Visible) or self._overlay.Visible then return end
        local m = mouse()
        local p, s = scroll.AbsolutePosition, scroll.AbsoluteSize
        if m.X < p.X or m.X > p.X + s.X or m.Y < p.Y or m.Y > p.Y + s.Y then return end
        tab._scrollTarget = math.clamp(tab._scrollTarget - input.Position.Z * 70, 0, maxScroll())
    end))
    -- タッチ端末は指でのドラッグスクロールを残す
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        scroll.ScrollingEnabled = true
    end
    table.insert(self._steps, function(dt)
        if not page.Visible then return end
        if scroll.ScrollingEnabled then
            -- タッチ操作中はエンジンのスクロールに任せる
            tab._scrollY, tab._scrollTarget = scroll.CanvasPosition.Y, scroll.CanvasPosition.Y
            return
        end
        tab._scrollTarget = math.clamp(tab._scrollTarget, 0, maxScroll())
        tab._scrollY = damp(tab._scrollY, tab._scrollTarget, 14, dt)
        scroll.CanvasPosition = Vector2.new(0, tab._scrollY)
    end)

    if not self.CurrentTab then tab:Select() end
    return tab
end

-- ページのフェード。動いている間だけ CanvasGroup に入れ、止まったら普通の Frame に戻す
local function fadePage(tab, show)
    local page, fade, scroll = tab._page, tab._fade, tab._scroll
    tab._fadeToken = (tab._fadeToken or 0) + 1
    local my = tab._fadeToken
    if scroll.Parent ~= fade then
        fade.GroupTransparency = show and 1 or 0
        fade.Position = UDim2.new()
        scroll.Parent = fade
    end
    if show then
        page.Visible = true
        fade.Position = UDim2.fromOffset(0, -10)
        tween(fade, { GroupTransparency = 0, Position = UDim2.new() }, 0.4)
        task.delay(0.42 * Lib.AnimScale, function()
            if tab._fadeToken == my then scroll.Parent = page end
        end)
    else
        tween(fade, { GroupTransparency = 1, Position = UDim2.fromOffset(0, 10) }, 0.2)
        task.delay(0.2 * Lib.AnimScale, function()
            if tab._fadeToken == my then page.Visible = false end
        end)
    end
end

function Tab:Select()
    local w = self.Window
    local old = w.CurrentTab
    if old == self then return end
    w.CurrentTab = self

    -- 選んだタブの後ろには丸い板 (Indicator) が滑ってくるので、ボタン自体の背景は消しておく
    if old then
        tween(old._button, { BackgroundTransparency = 1 }, 0.25)
        tween(old._label, { TextColor3 = Theme.Muted }, 0.25)
        old._label.FontFace = Fonts.Medium
        if old._icon then iconTween(old._icon, Theme.Muted, nil, 0.25) end
        if old._glyph then
            tween(old._glyph, { Size = UDim2.fromOffset(4, 4), BackgroundColor3 = Theme.Muted, Rotation = 0 }, 0.3)
        end
        fadePage(old, false)
    end
    tween(self._button, { BackgroundTransparency = 1 }, 0.25)
    tween(self._label, { TextColor3 = Theme.Text }, 0.25)
    self._label.FontFace = Fonts.Bold
    if self._icon then iconTween(self._icon, Theme.Accent, nil, 0.25) end
    if self._glyph then
        -- 点が花びらの形に開いて半回転する
        tween(self._glyph, { Size = UDim2.fromOffset(6, 10), BackgroundColor3 = Theme.Accent, Rotation = 180 }, 0.45, Enum.EasingStyle.Back)
    end
    -- 検索欄はタブごとに空に戻す
    if w._search.Text ~= "" then w._search.Text = "" end
    self:_filter("")

    -- カードが上から順に、少しずつ時間差でふわっと出る
    local i = 0
    for _, c in ipairs(self._cards) do
        if c.scale and c.frame.Visible and i < 14 then
            local sc = c.scale
            sc.Scale = 0.96
            task.delay(i * 0.025 * Lib.AnimScale, function()
                tween(sc, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
            end)
            i = i + 1
        end
    end

    fadePage(self, true)

    -- 見出しもふわっと入れ替える
    w._pageTitle.Text = self.Name
    w._pageDesc.Text = self.Desc
    w._pageTitle.TextTransparency, w._pageDesc.TextTransparency = 1, 1
    tween(w._pageTitle, { TextTransparency = 0 }, 0.3)
    tween(w._pageDesc, { TextTransparency = 0 }, 0.4)
end

-- 検索: 名前か説明に含まれるカードだけ残す。検索中は見出しと区切り線を隠す
function Tab:_filter(q)
    q = string.lower((q or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    for _, c in ipairs(self._cards) do
        if c.frame.Parent then
            local show
            if q == "" then
                show = not c.hidden
            elseif c.kind == "card" then
                show = not c.hidden and (string.find(c.name, q, 1, true) ~= nil or string.find(c.desc, q, 1, true) ~= nil)
            else
                show = false
            end
            c.frame.Visible = show
        end
    end
    -- グループボックスは、中に表示中のカードが 1 つでもあれば残す
    for _, c in ipairs(self._cards) do
        if c.kind == "group" and c.frame.Parent then
            local any = q == "" and not c.hidden
            if q ~= "" and not c.hidden then
                for _, d in ipairs(c.frame:GetDescendants()) do
                    if d:GetAttribute("Card") and d.Visible then any = true break end
                end
            end
            c.frame.Visible = any
            -- 折りたたみは検索中だけ開いて中身を見せる
            if c.fold then c.fold._forced = q ~= "" end
        end
    end
    self._scrollTarget = 0
end

-- ========================================================================
-- element base
-- ========================================================================
local function nextOrder(tab)
    tab._order = tab._order + 1
    return tab._order
end

local function track(tab, frame, kind, o)
    local c = {
        frame = frame, kind = kind, hidden = false, display = (o and o.Name) or "",
        name = string.lower((o and o.Name) or ""), desc = string.lower((o and o.Desc) or ""),
    }
    table.insert(tab._cards, c)
    return c
end

-- DependsOn: 別のフラグの値によって表示 / ロックを切り替える
--   DependsOn = "Wings"                                   -- Wings が ON の時だけ表示
--   DependsOn = { Flag = "Mode", Value = "custom" }       -- 値が一致する時だけ
--   DependsOn = { Flag = "Speed", Value = function(v) return v > 50 end, Mode = "Lock" }  -- 合わない時はロック
local function bindDepends(tab, o, el)
    local d = o.DependsOn
    if d == nil then return end
    if type(d) == "string" then d = { Flag = d } end
    table.insert(tab.Window._deps, { el = el, flag = d.Flag, value = d.Value, lock = d.Mode == "Lock", reason = d.Reason, state = nil })
end

local function registerFlag(tab, o, el)
    el.Flag = o.Flag
    if o.Locked and el.SetLocked then el:SetLocked(true, o.LockedReason) end
    local w = tab.Window
    -- el:OnChanged(fn) で、後から何個でも変更を受け取れる
    el._listeners = {}
    function el:OnChanged(fn)
        table.insert(el._listeners, fn)
        return { Disconnect = function()
            local i = table.find(el._listeners, fn)
            if i then table.remove(el._listeners, i) end
        end }
    end
    local valueKey = el._valueKey or "Callback"
    for _, key in ipairs({ "Callback", "OnChanged" }) do
        local fn = o[key]
        o[key] = function(...)
            if fn then fn(...) end
            if key == valueKey then
                for _, l in ipairs(el._listeners) do safeCall(l, ...) end
            end
            -- 値が変わったら (AutoSave が有効なら) 少し待ってから保存する
            if o.Flag then w:_changed() end
        end
    end
    if o.Flag then
        Lib.Flags[o.Flag] = el
        w.Flags[o.Flag] = el
    end
    bindDepends(tab, o, el)
end

-- 要素のカード。ホバーで縁と背景が明るくなる
local function card(tab, height, o)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Surface2, BorderSizePixel = 0,
        LayoutOrder = nextOrder(tab), ClipsDescendants = true, Parent = tab._scroll,
    })
    corner(f, 12)
    local s = stroke(f, Theme.Stroke)
    -- ホバー: iOS の行のように、ほんの少し明るくなるだけ。
    --   色付きのボタン (Primary / Danger) は BaseColor にその色が入っているので、その色のまま少し明るくする
    f.MouseEnter:Connect(function()
        local base = f:GetAttribute("BaseColor")
        tween(f, { BackgroundColor3 = base and base:Lerp(Color3.new(1, 1, 1), 0.1) or Theme.Surface2:Lerp(Theme.Surface3, 0.45) }, 0.2)
        if not base then tween(s, { Color = Theme.StrokeHover }, 0.2) end
    end)
    f.MouseLeave:Connect(function()
        tween(f, { BackgroundColor3 = f:GetAttribute("BaseColor") or Theme.Surface2 }, 0.3)
        if not f:GetAttribute("BaseColor") then tween(s, { Color = Theme.Stroke }, 0.3) end
    end)
    f:SetAttribute("Card", true)
    local tracked = track(tab, f, "card", o)
    tracked.stroke = s -- コマンドパレットで飛んだ時に光らせる
    -- タブ切替時の時間差の出現と、押した時の沈み込みに使う
    tracked.scale = new("UIScale", { Parent = f })
    if o.Tooltip then tab.Window:_attachTooltip(f, o.Tooltip) end

    -- Icon = "bell": 左に iOS の設定アプリのような色付きの四角いアイコン (IconColor で色を変えられる)
    local indent = 0
    local iconAsset = (type(o.Icon) == "number" or (type(o.Icon) == "string" and string.match(o.Icon, "^%d+$"))) and assetId(o.Icon) or nil
    if o.Icon and (iconAsset or hasIcon(o.Icon)) then
        -- IconStyle: "filled" (色の四角に白) / "tinted" (薄い色の四角に色) / "plain" (四角なし、灰色の線画)
        -- 既定は "plain" (背景の四角なし)
        local style = o.IconStyle or tab._iconStyle or Lib.IconStyle or "plain"
        local size = (style == "plain" and 20) or (tab._compact and 24 or 28)
        -- 縦の位置はタイトルの行の真ん中に合わせる (スライダーなどは下に部品があるので要素側で指定する)
        local cy = o._iconY or (o.Desc and 27 or math.min(height / 2, 21))
        local tint = o.IconColor or Theme.Accent
        local tile = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0, cy), Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = tint, BackgroundTransparency = (style == "plain" and 1) or (style == "tinted" and 0.84) or 0,
            BorderSizePixel = 0, Parent = f,
        })
        corner(tile, tab._compact and 7 or 8)
        if style == "filled" then
            new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205)), Rotation = 90, Parent = tile })
        end
        local glyphColor = (style == "filled" and Color3.new(1, 1, 1)) or (style == "tinted" and tint) or Theme.Muted
        local gs = style == "plain" and (tab._compact and 16 or 18) or math.floor(size * 0.58)
        local props = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
        if iconAsset then
            props.Size, props.Image, props.BackgroundTransparency, props.ImageColor3 = UDim2.fromOffset(gs, gs), iconAsset, 1, glyphColor
            new("ImageLabel", props).Parent = tile
        else
            tracked.iconGlyph = icon(tile, o.Icon, gs, glyphColor, props)
        end
        indent = size + 10
        -- 素の線画は、乗せると文字の色まで明るくなる
        -- (色付きのボタンでは、アイコンは文字と同じ色のまま)
        if style == "plain" and tracked.iconGlyph then
            local g = tracked.iconGlyph
            f.MouseEnter:Connect(function() if not f:GetAttribute("BaseColor") then iconTween(g, Theme.Text, nil, 0.2) end end)
            f.MouseLeave:Connect(function() if not f:GetAttribute("BaseColor") then iconTween(g, Theme.Muted, nil, 0.3) end end)
        end
    end
    tracked.indent = indent

    -- 右側の部品の幅だけタイトルを詰める (グループボックスの中は列が細いので、要素ごとの幅を使う)
    local right = ((tab._compact and o._right) or 150) + indent
    local title = label({
        Position = UDim2.fromOffset(14 + indent, o.Desc and 9 or 0), Size = UDim2.new(1, -right, 0, o.Desc and 18 or height),
        Text = o.Name or "", TextSize = tab._compact and 13 or 14, Parent = f,
    })
    local desc
    if o.Desc then
        desc = label({
            Position = UDim2.fromOffset(14 + indent, 27), Size = UDim2.new(1, -right, 0, 15), Text = o.Desc,
            FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Muted, Parent = f,
        })
    end
    return f, title, desc, s, tracked
end

-- 右側の部品 (選んだ文字・押したキー・打った文字で幅が変わる札や入力欄) の実際の幅に合わせて、
-- 名前と説明の幅を詰める。部品が伸びても文字の上に重ならない
--   edge     = カードの右端から部品の右端まで + 文字との間 (px)
--   minRight = 部品が短い時も最低これだけは空ける (アイコンの分は自動で足す)
local function fitBeside(tab, title, desc, tracked, part, edge, minRight)
    local w = tab.Window
    local function fit()
        if not part.Parent then return end
        -- AbsoluteSize は UI の大きさとカードの押し込み (UIScale) を含むので、元の大きさに戻して測る
        local sc = math.max(w.Scale.Scale * ((tracked.scale and tracked.scale.Scale) or 1), 0.01)
        local right = math.max(minRight or 0, part.AbsoluteSize.X / sc + edge) + tracked.indent
        title.Size = UDim2.new(1, -right, 0, title.Size.Y.Offset)
        if desc then desc.Size = UDim2.new(1, -right, 0, desc.Size.Y.Offset) end
    end
    part:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    task.defer(fit)
    return fit
end

local function baseMethods(el, f, title, desc, tracked)
    function el:SetTitle(t)
        title.Text = t
        if tracked then tracked.name = string.lower(t) end
    end
    function el:SetDesc(t) if desc then desc.Text = t end end
    function el:SetVisible(v)
        v = v ~= false
        local appearing = v and not f.Visible
        if tracked then tracked.hidden = not v end
        f.Visible = v
        el.Visible = v
        -- 出てくる時はふわっと
        if appearing and tracked and tracked.scale then
            tracked.scale.Scale = 0.95
            tween(tracked.scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
        end
    end
    el.Visible = true
    -- ロック: カードの上に入力を止める膜をかぶせて、鍵のバッジを出す
    function el:SetLocked(locked, reason)
        el.Locked = locked == true
        if el.Locked and not el._lock then
            local cover = new("TextButton", {
                Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Background, BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, ZIndex = 20, Parent = f,
            })
            local pill = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(0, 22),
                AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface3, Text = "",
                FontFace = Fonts.Bold, TextSize = 11, TextColor3 = Theme.Muted, TextTransparency = 1,
                BackgroundTransparency = 1, ZIndex = 21, Parent = cover,
            })
            corner(pill, UDim.new(1, 0))
            pad(pill, 10, 10, 0, 0)
            el._lock, el._lockPill = cover, pill
        end
        if el._lock then
            el._lockPill.Text = string.lower(reason or "locked")
            el._lock.Visible = true
            tween(el._lock, { BackgroundTransparency = el.Locked and 0.35 or 1 }, 0.25)
            tween(el._lockPill, { BackgroundTransparency = el.Locked and 0 or 1, TextTransparency = el.Locked and 0 or 1 }, 0.25)
            if not el.Locked then task.delay(0.25, function() if not el.Locked then el._lock.Visible = false end end) end
        end
    end
    function el:Destroy()
        el._destroyed = true
        if el.Flag and Lib.Flags[el.Flag] == el then Lib.Flags[el.Flag] = nil end
        f:Destroy()
    end
end

-- ========================================================================
-- 2 列のグループボックス
--   local Left = Tab:CreateGroupbox({ Name = "Movement", Side = "Left" })
--   Left:CreateToggle({...})   -- Tab と同じ要素がすべて使える
--   Side を省略すると、左右に交互に置く
-- ========================================================================
function Tab:_columns()
    if self._cols then return self._cols end
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    local function column(x, offset)
        local c = new("Frame", {
            Position = UDim2.new(x, offset, 0, 0), Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = holder,
        })
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = c })
        return c
    end
    self._cols = { Left = column(0, 0), Right = column(0.5, 5), count = 0 }
    return self._cols
end

function Tab:CreateGroupbox(o)
    o = opts(o)
    local parentTab = self._parentTab or self
    local cols = parentTab:_columns()
    local side = o.Side
    if side == 2 or side == "right" then side = "Right" end
    if side ~= "Right" and side ~= "Left" then side = (cols.count % 2 == 0) and "Left" or "Right" end
    cols.count = cols.count + 1

    local box = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.1, LayoutOrder = cols.count, Parent = cols[side],
    })
    corner(box, 14)
    stroke(box, Theme.Stroke)
    pad(box, 10, 10, 10, 12)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = box })

    -- 見出し: アイコン (Icon = "move" など。無ければ小さな点) + 名前 + 右へ消えていく線
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 0, Parent = box })
    local textX = 16
    if o.Icon and hasIcon(o.Icon) then
        icon(head, o.Icon, 15, Theme.Accent, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
        textX = 22
    else
        local dot = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 5, 0.5, 0), Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = head,
        })
        corner(dot, UDim.new(1, 0))
    end
    local t = label({
        Position = UDim2.fromOffset(textX, 0), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X,
        Text = o.Name or "Group", FontFace = Fonts.Display, TextSize = 14, TextTruncate = Enum.TextTruncate.None, Parent = head,
    })
    local line = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0, Parent = head,
    })
    new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = line })
    local function place()
        local wdt = t.TextBounds.X + textX
        line.Position = UDim2.new(0, wdt + 10, 0.5, 0)
        line.Size = UDim2.new(1, -(wdt + 10), 0, 1)
    end
    t:GetPropertyChangedSignal("TextBounds"):Connect(place)
    place()

    local gb = setmetatable({
        Window = self.Window, Name = o.Name, _scroll = box, _order = 0, _cards = parentTab._cards,
        _parentTab = parentTab, _compact = true, _iconStyle = o.IconStyle,
    }, Tab)
    local tracked = track(parentTab, box, "group", o)
    tracked.scale = new("UIScale", { Parent = box })
    function gb:SetTitle(v) t.Text = v end
    function gb:SetVisible(v)
        tracked.hidden = not v
        box.Visible = v
    end
    return gb
end

-- ========================================================================
-- 折りたためるセクション
--   local Adv = Tab:CreateCollapsible({ Name = "Advanced", Open = false })
--   Adv:CreateSlider({...})          -- Tab / グループボックスと同じ要素が使える
--   Tab:CreateSection({ Name = "Advanced", Collapsible = true }) でも同じ
--   見出しを押すと高さがなめらかに伸び縮みする。検索中は自動で開く
-- ========================================================================
function Tab:CreateCollapsible(o)
    o = opts(o)
    local w = self.Window
    local parentTab = self._parentTab or self
    local open = o.Open ~= false and o.Collapsed ~= true
    local HEAD = 34

    local frame = new("Frame", {
        Size = UDim2.new(1, 0, 0, HEAD), BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = self._compact and 0.35 or 0.15, ClipsDescendants = true,
        LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    corner(frame, 12)
    local fs = stroke(frame, Theme.Stroke)

    local head = new("TextButton", {
        Size = UDim2.new(1, 0, 0, HEAD), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = frame,
    })
    local chev = icon(head, "chevron_right", 13, Theme.Accent, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Rotation = open and 90 or 0,
    })
    local title = label({
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -80, 1, 0), Text = o.Name or "Section",
        FontFace = Fonts.Medium, TextSize = 13, Parent = head,
    })
    -- 右に中身の数
    local count = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface3, BackgroundTransparency = 0.3,
        Text = "0", FontFace = Fonts.Bold, TextSize = 10, TextColor3 = Theme.Muted, Parent = head,
    })
    corner(count, UDim.new(1, 0))
    pad(count, 7, 7, 0, 0)

    local body = new("Frame", {
        Position = UDim2.fromOffset(0, HEAD), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Parent = frame,
    })
    pad(body, 8, 8, 0, 10)
    local layout = new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = body })

    head.MouseEnter:Connect(function() tween(fs, { Color = Theme.StrokeHover }, 0.15) end)
    head.MouseLeave:Connect(function() tween(fs, { Color = Theme.Stroke }, 0.25) end)

    local fold = setmetatable({
        Window = w, Name = o.Name, Open = open, _scroll = body, _order = 0, _cards = parentTab._cards,
        _parentTab = parentTab, _compact = self._compact,
    }, Tab)
    local tracked = track(parentTab, frame, "group", o)
    tracked.fold = fold

    function fold:SetOpen(v)
        fold.Open = v == true
        tween(chev, { Rotation = fold.Open and 90 or 0 }, 0.3, Enum.EasingStyle.Back)
        tween(title, { TextColor3 = fold.Open and Theme.Text or Theme.Muted }, 0.2)
    end
    function fold:SetTitle(v) title.Text = v end
    function fold:SetVisible(v)
        tracked.hidden = not v
        frame.Visible = v
    end
    head.MouseButton1Click:Connect(function() fold:SetOpen(not fold.Open) end)
    title.TextColor3 = open and Theme.Text or Theme.Muted

    -- 高さは中身の大きさに毎フレーム追従 (中のドロップダウンを開いた時も一緒に伸びる)
    local h = HEAD
    table.insert(w._steps, function(dt)
        if not frame.Parent then return end
        local s = math.max(w.Scale.Scale, 0.01)
        local inner = layout.AbsoluteContentSize.Y / s + 10
        local want = (fold.Open or fold._forced) and (HEAD + inner) or HEAD
        h = damp(h, want, 18, dt)
        if math.abs(h - want) < 0.5 then h = want end
        frame.Size = UDim2.new(1, 0, 0, math.floor(h + 0.5))
        local n = 0
        for _, c in ipairs(body:GetChildren()) do
            if c:IsA("GuiObject") and c.Visible then n = n + 1 end
        end
        count.Text = tostring(n)
    end)
    if o.Flag then
        w:CreateFlag(o.Flag, function() return fold.Open end, function(v) fold:SetOpen(v == true) end)
    end
    return fold
end

-- ========================================================================
-- elements
-- ========================================================================
-- 見出し: iOS の設定アプリのように、小さな大文字だけ (線は引かない)。
--   Tab:CreateSection("name") / Tab:CreateSection({ Name = "name", Icon = "bell" })
function Tab:CreateSection(name)
    if type(name) == "table" and name.Collapsible then return self:CreateCollapsible(name) end
    local iconName = type(name) == "table" and name.Icon or nil
    name = type(name) == "table" and (name.Name or name.Title) or name
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    local x = 4
    if iconName and hasIcon(iconName) then
        icon(f, iconName, 13, Theme.Muted, { Position = UDim2.fromOffset(4, 12) })
        x = 22
    end
    local t = label({
        Position = UDim2.fromOffset(x, 10), Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X,
        Text = string.upper(name or ""), FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted,
        TextTruncate = Enum.TextTruncate.None, Parent = f,
    })
    track(self, f, "section")
    local el = {}
    function el:Set(v) t.Text = string.upper(v) end
    return el
end

function Tab:CreateDivider()
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    new("Frame", { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = f })
    track(self, f, "divider")
    return { Destroy = function() f:Destroy() end }
end

-- Tab:CreateLabel("text") / Tab:CreateLabel("text", icon, Color3) (Rayfield) / Tab:CreateLabel({ Text, Color, Update })
function Tab:CreateLabel(o, _icon, color)
    o = type(o) == "string" and { Text = o, Color = color } or (o or {})
    local t = label({
        Size = UDim2.new(1, 0, 0, 20), Text = o.Text or o.Name or "", FontFace = Fonts.Regular, TextSize = 13,
        TextColor3 = o.Color or Theme.Muted, LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    pad(t, 2, 2, 0, 0)
    track(self, t, "label")
    local el = {}
    function el:Set(v, _, c)
        t.Text = tostring(v)
        if typeof(c) == "Color3" then t.TextColor3 = c end
    end
    function el:Get() return t.Text end
    function el:Destroy() t:Destroy() end
    if type(o.Update) == "function" then
        task.spawn(function()
            while t.Parent do
                local ok, v = pcall(o.Update)
                if ok and v ~= nil then t.Text = tostring(v) end
                task.wait(math.max(o.UpdateRate or 1, 0.05))
            end
        end)
    end
    return el
end

function Tab:CreateParagraph(o)
    o = opts(o)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Surface2,
        BorderSizePixel = 0, LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    corner(f, 12)
    stroke(f, Theme.Stroke)
    pad(f, 14, 14, 10, 12)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = f })
    local title = label({ Size = UDim2.new(1, 0, 0, 18), Text = o.Name or "", TextSize = 14, LayoutOrder = 1, Parent = f })
    local body = label({
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Content or "",
        FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = f,
    })
    track(self, f, "card", { Name = o.Name, Desc = o.Content })
    local el = {}
    -- Paragraph:Set("本文") / Paragraph:Set({ Title = "...", Content = "..." }) (Rayfield)
    function el:Set(v)
        if type(v) == "table" then
            if v.Title or v.Name then title.Text = v.Title or v.Name end
            if v.Content then body.Text = v.Content end
        else
            body.Text = tostring(v)
        end
    end
    function el:Get() return body.Text end
    function el:SetTitle(v) title.Text = v end
    function el:Destroy() f:Destroy() end
    return el
end

function Tab:CreateButton(o)
    o = opts(o)
    o._right = o._right or 34
    local f, title, desc, s, tracked = card(self, o.Desc and 54 or 42, o)
    local style = o.Style
    if style == "Primary" or style == "Danger" then
        local base = style == "Primary" and Theme.Accent or Theme.Error
        -- BaseColor: ホバーしても灰色に戻らず、この色のまま (card のホバーが読む)
        f:SetAttribute("BaseColor", base)
        f.BackgroundColor3 = base
        title.TextColor3 = Theme.AccentDark
        title.FontFace = Fonts.Bold
        s.Transparency = 1
        if desc then desc.TextColor3 = Theme.AccentDark desc.TextTransparency = 0.3 end
        -- 左のアイコンも文字と同じ色に (灰色のままだと色の上で沈んで見える)
        local g = tracked and tracked.iconGlyph
        if g then
            if g:IsA("ImageLabel") then g.ImageColor3 = Theme.AccentDark else g.TextColor3 = Theme.AccentDark end
        end
    end
    local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f })

    -- 右端の小さな矢印
    local arrow = icon(f, "chevron_right", 13, (style and Theme.AccentDark) or Theme.Muted, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
    })
    hit.MouseEnter:Connect(function() tween(arrow, { Position = UDim2.new(1, -10, 0.5, 0) }, 0.2) end)
    hit.MouseLeave:Connect(function()
        tween(arrow, { Position = UDim2.new(1, -14, 0.5, 0) }, 0.25)
        if tracked then tween(tracked.scale, { Scale = 1 }, 0.25) end
    end)
    -- 押すと少し沈んで、離すとバネで戻る
    hit.MouseButton1Down:Connect(function() if tracked then tween(tracked.scale, { Scale = 0.98 }, 0.1) end end)
    hit.MouseButton1Up:Connect(function() if tracked then tween(tracked.scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back) end end)

    hit.MouseButton1Click:Connect(function()
        -- クリックした所から波紋が広がる
        local m = mouse()
        local rel = (m - f.AbsolutePosition) / math.max(self.Window.Scale.Scale, 0.01)
        local r = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(rel.X, rel.Y),
            Size = UDim2.fromOffset(0, 0), BackgroundColor3 = style and Theme.AccentSoft or Theme.Accent,
            BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 2, Parent = f,
        })
        corner(r, UDim.new(1, 0))
        local size = f.AbsoluteSize.X * 1.6
        tween(r, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.6, Enum.EasingStyle.Quart)
        task.delay(0.6, function() r:Destroy() end)
        safeCall(o.Callback)
    end)

    local el = {}
    baseMethods(el, f, title, desc, tracked)
    function el:SetText(t) el:SetTitle(t) end
    el.Set = el.SetText -- Rayfield: Button:Set("name")
    if o.Locked then el:SetLocked(true, o.LockedReason) end
    bindDepends(self, o, el)
    return el
end

function Tab:CreateToggle(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 66
    local f, title, desc, _s, tracked = card(self, o.Desc and 54 or 42, o)
    -- iOS のスイッチ: 白い丸いつまみ。押している間はつまみが横に伸び、離すとバネで反対側へ
    local TW, TH, KS = 42, 24, 20
    local track = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(TW, TH),
        BackgroundColor3 = Theme.Surface3, BorderSizePixel = 0, Parent = f,
    })
    corner(track, UDim.new(1, 0))
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(KS, KS),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track,
    })
    corner(knob, UDim.new(1, 0))
    stroke(knob, Color3.new(0, 0, 0), 0.85)
    local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f })

    local el = { Value = false }
    local pressed = false
    baseMethods(el, f, title, desc, tracked)
    local function place(t, style)
        local w = pressed and KS + 6 or KS
        local x = el.Value and (TW - 2 - w) or 2
        tween(knob, { Position = UDim2.new(0, x, 0.5, 0), Size = UDim2.fromOffset(w, KS) }, t, style)
    end
    local function render(instant)
        local t = instant and 0 or 0.3
        tween(track, { BackgroundColor3 = el.Value and Theme.Accent or Theme.Surface3 }, t)
        place(instant and 0 or 0.45, Enum.EasingStyle.Back)
    end
    function el:Set(v, skip)
        el.Value = v == true
        render(false)
        if not skip then safeCall(o.Callback, el.Value) end
    end
    function el:Get() return el.Value end
    hit.MouseButton1Down:Connect(function()
        pressed = true
        place(0.18)
    end)
    hit.MouseLeave:Connect(function()
        if pressed then
            pressed = false
            place(0.25)
        end
    end)
    hit.MouseButton1Click:Connect(function()
        pressed = false
        el:Set(not el.Value)
    end)

    -- Keybind = "F" でスイッチの左にキーの札が付き、そのキーでも切り替わる。
    -- Keybind を書いていないトグルも、右クリックするとその場で札が出てキーを割り当てられる
    local w = self.Window
    local compact = self._compact
    local chip, cs
    -- 札の幅に合わせて、名前と説明の幅を詰める
    -- (アイコンの分も足す。札の文字が「V」でも「LeftShift」でも重ならない)
    local baseRight = (compact and o._right) or 150
    local function fit(t)
        if not chip then return end
        local cw = chip.AbsoluteSize.X / math.max(w.Scale.Scale, 0.01)
        local right = math.max(baseRight, 64 + cw + 10) + tracked.indent
        for _, lbl in ipairs({ title, desc }) do
            local goal = UDim2.new(1, -right, 0, lbl.Size.Y.Offset)
            if t and t > 0 then tween(lbl, { Size = goal }, t) else lbl.Size = goal end
        end
    end
    local function listen()
        -- ほかの札がキーを待っていたら、そちらは取り消す (「...」のまま残らないように)
        if w._listening then w._listening(Enum.KeyCode.Escape) end
        chip.Text = "..."
        tween(cs, { Color = Theme.Accent }, 0.15)
        w._listening = function(k)
            w._listening = nil
            tween(cs, { Color = Theme.Stroke }, 0.2)
            if k == Enum.KeyCode.Escape then el:SetKey(el.Key)
            elseif k == Enum.KeyCode.Backspace or k == Enum.KeyCode.Delete then el:SetKey(nil)
            else el:SetKey(k) end
        end
    end
    local function ensureKey()
        if chip then return end
        chip = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -64, 0.5, 0), Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface, Text = "-", AutoButtonColor = false,
            FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Theme.Muted, TextTransparency = 1,
            BackgroundTransparency = 1, ZIndex = 4, Parent = f,
        })
        corner(chip, 6)
        cs = stroke(chip, Theme.Stroke, 1)
        pad(chip, 8, 8, 0, 0)
        new("UISizeConstraint", { MinSize = Vector2.new(30, 22), Parent = chip })
        -- 札はふわっと出す
        tween(chip, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.25)
        tween(cs, { Transparency = 0 }, 0.25)
        -- 札の幅が変わったら (キーの名前・UI の大きさ) 詰め直す
        chip:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fit(0.15) end)
        fit(0.25)
        table.insert(w._keybinds, el)
        chip.MouseButton1Click:Connect(listen)
    end

    el._name, el._mode, el._list = o.Name, "toggle", o.ShowInList ~= false
    function el:SetKey(k)
        local key = toKeyCode(k)
        if key then ensureKey() end
        el.Key = key
        if chip then chip.Text = key and key.Name or "-" end
        w:_changed()
    end
    function el:GetKey() return el.Key end
    function el:_down(k)
        if el.Key and k == el.Key and not el.Locked then el:Set(not el.Value) end
    end
    function el:_up() end
    if o.Keybind ~= nil then
        ensureKey()
        el.Key = toKeyCode(o.Keybind)
        chip.Text = el.Key and el.Key.Name or "-"
    end
    hit.MouseButton2Click:Connect(function()
        if el.Locked then return end
        ensureKey()
        listen()
    end)
    if o.Flag then
        w:CreateFlag(o.Flag .. "Key", function() return el.Key and el.Key.Name or "" end,
            function(v) if v ~= "" or el.Key then el:SetKey(v ~= "" and v or nil) end end)
    end

    el.Value = o.Default == true
    render(true)
    registerFlag(self, o, el)
    if el.Value then safeCall(o.Callback, true) end
    return el
end

-- セグメント: 横に並んだ選択肢から 1 つ選ぶ。選んだ所へ桜色の板がすべる
--   Tab:CreateSegment({ Name = "Mode", Options = { "soft", "normal", "hard" }, CurrentOption = "normal", Flag = "Mode", Callback = function(v) end })
function Tab:CreateSegment(o)
    o = opts(o, { CurrentOption = "Default", Value = "Default" })
    o._right = 28
    local top = o.Desc and 50 or 34
    o._iconY = o.Desc and nil or 17
    local f, title, desc, _s, tracked = card(self, top + 38, o)
    if not o.Desc then title.Size = UDim2.new(1, -28 - tracked.indent, 0, 34) end

    local bar = new("Frame", {
        Position = UDim2.new(0, 10, 0, top), Size = UDim2.new(1, -20, 0, 28), BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0, ZIndex = 2, Parent = f,
    })
    corner(bar, 7)
    stroke(bar, Theme.Stroke)
    local plate = new("Frame", {
        Size = UDim2.new(0, 0, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0, ZIndex = 3, Parent = bar,
    })
    corner(plate, 6)
    new("UIGradient", { Color = ColorSequence.new(Theme.AccentSoft, Theme.Accent), Rotation = 90, Parent = plate })

    local el = { Value = nil, Options = {} }
    baseMethods(el, f, title, desc, tracked)
    local buttons = {}
    local function paint(instant)
        local n = math.max(#el.Options, 1)
        local idx = table.find(el.Options, el.Value)
        local t = instant and 0 or 0.35
        if idx then
            tween(plate, {
                Position = UDim2.new((idx - 1) / n, 2, 0, 2), Size = UDim2.new(1 / n, -4, 1, -4), BackgroundTransparency = 0,
            }, t, Enum.EasingStyle.Quint)
        else
            tween(plate, { BackgroundTransparency = 1 }, t)
        end
        for i, b in ipairs(buttons) do
            tween(b, { TextColor3 = (i == idx) and Theme.AccentDark or Theme.Muted }, t * 0.6)
            b.FontFace = (i == idx) and Fonts.Bold or Fonts.Medium
        end
    end
    function el:Set(v, skip)
        if not table.find(el.Options, v) then return end
        el.Value = v
        paint(false)
        if not skip then safeCall(o.Callback, v) end
    end
    function el:Get() return el.Value end
    function el:Refresh(list, keep)
        for _, b in ipairs(buttons) do b:Destroy() end
        table.clear(buttons)
        el.Options = list or {}
        local n = math.max(#el.Options, 1)
        for i, v in ipairs(el.Options) do
            local b = new("TextButton", {
                Position = UDim2.new((i - 1) / n, 0, 0, 0), Size = UDim2.new(1 / n, 0, 1, 0), BackgroundTransparency = 1,
                Text = tostring(v), FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Muted, AutoButtonColor = false,
                TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4, Parent = bar,
            })
            b.MouseEnter:Connect(function() if el.Value ~= v then tween(b, { TextColor3 = Theme.Text }, 0.12) end end)
            b.MouseLeave:Connect(function() if el.Value ~= v then tween(b, { TextColor3 = Theme.Muted }, 0.15) end end)
            b.MouseButton1Click:Connect(function() if not el.Locked then el:Set(v) end end)
            buttons[i] = b
        end
        if not (keep and table.find(el.Options, el.Value)) then el.Value = el.Options[1] end
        paint(true)
    end
    el:Refresh(o.Options or {}, false)
    local start = type(o.Default) == "table" and o.Default[1] or o.Default
    if start ~= nil and table.find(el.Options, start) then
        el.Value = start
        paint(true)
    end
    registerFlag(self, o, el)
    return el
end

-- チェックボックス: 小さな四角にチェックが描かれる。トグルより控えめに並べたい時に
function Tab:CreateCheckbox(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 44
    local f, title, desc, _s, tracked = card(self, o.Desc and 54 or 42, o)
    local box = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = Theme.Surface3, BorderSizePixel = 0, Parent = f,
    })
    corner(box, 6)
    local bs = stroke(box, Theme.StrokeHover)
    -- チェック: ON で小さく跳ねながら現れる
    local mark = icon(box, "check", 14, Theme.AccentDark, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
    local markScale = new("UIScale", { Parent = mark })
    local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f })

    local el = { Value = false }
    baseMethods(el, f, title, desc, tracked)
    local function render(instant)
        local t = instant and 0 or 0.25
        tween(box, { BackgroundColor3 = el.Value and Theme.Accent or Theme.Surface3 }, t)
        tween(bs, { Transparency = el.Value and 1 or 0 }, t)
        iconTween(mark, nil, el.Value and 0 or 1, t)
        if el.Value and not instant then
            markScale.Scale = 0.4
            tween(markScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
        end
    end
    function el:Set(v, skip)
        el.Value = v == true
        render(false)
        if not skip then safeCall(o.Callback, el.Value) end
    end
    function el:Get() return el.Value end
    hit.MouseButton1Click:Connect(function() if not el.Locked then el:Set(not el.Value) end end)
    el.Value = o.Default == true
    render(true)
    registerFlag(self, o, el)
    if el.Value then safeCall(o.Callback, true) end
    return el
end

-- ギャラリー: 画像や色のタイルを並べて 1 つ選ぶ (スキン・マント・アイコンの選択など)
--   Tab:CreateGallery({
--       Name = "Capes", Search = true, Flag = "Cape", CurrentValue = "cape_king",
--       Items = {
--           { Id = "cape_king", Name = "King Cape", Desc = "relic", Color = Color3, Tag = Color3 (説明の色),
--             Image = "rbxassetid://...", RectOffset = Vector2, RectSize = Vector2, Pixelated = true,
--             Layers = { { Image, RectOffset, RectSize, Color }, ... } },   -- 重ねる画像 (頭の髪・目など)
--       },
--       Callback = function(id, item) end,
--   })
-- タイルの大きさは TileSize (既定 92x116)。列の数は幅に合わせて自動
function Tab:CreateGallery(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    local w = self.Window
    local tileSize = o.TileSize or (self._compact and Vector2.new(84, 108) or Vector2.new(92, 116))

    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Surface2,
        BorderSizePixel = 0, LayoutOrder = nextOrder(self), Parent = self._scroll,
    })
    corner(f, 12)
    local s = stroke(f, Theme.Stroke)
    pad(f, 12, 12, 10, 12)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = f })
    f:SetAttribute("Card", true)
    local tracked = track(self, f, "card", o)
    tracked.stroke = s
    tracked.scale = new("UIScale", { Parent = f })
    if o.Tooltip then w:_attachTooltip(f, o.Tooltip) end

    local head = new("Frame", { Size = UDim2.new(1, 0, 0, o.Desc and 34 or 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = f })
    local title = label({ Size = UDim2.new(1, -150, 0, 20), Text = o.Name or "", TextSize = 14, Parent = head })
    local desc
    if o.Desc then
        desc = label({ Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, -150, 0, 15), Text = o.Desc, FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Muted, Parent = head })
    end
    local count = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, o.Search and -138 or 0, 0, 0), Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface3, BackgroundTransparency = 0.3,
        Text = "0", FontFace = Fonts.Bold, TextSize = 10, TextColor3 = Theme.Muted, Visible = false, Parent = head,
    })
    corner(count, UDim.new(1, 0))
    pad(count, 8, 8, 0, 0)

    local searchBox
    if o.Search then
        searchBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -2), Size = UDim2.fromOffset(130, 24),
            BackgroundColor3 = Theme.Surface, Text = "", PlaceholderText = "search", PlaceholderColor3 = Theme.Muted,
            ClearTextOnFocus = false, FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = head,
        })
        corner(searchBox, UDim.new(1, 0))
        local ss = stroke(searchBox, Theme.Stroke)
        pad(searchBox, 10, 10, 0, 0)
        searchBox.Focused:Connect(function() tween(ss, { Color = Theme.Accent }, 0.15) end)
        searchBox.FocusLost:Connect(function() tween(ss, { Color = Theme.Stroke }, 0.2) end)
    end

    local grid = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = f })
    local gridLayout = new("UIGridLayout", {
        CellSize = UDim2.fromOffset(tileSize.X, tileSize.Y), CellPadding = UDim2.fromOffset(8, 8),
        SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid,
    })
    -- 列の数は幅で決め、タイルを横いっぱいに広げる (右に半端な空きを残さない)
    local function fitGrid()
        local wdt = grid.AbsoluteSize.X / math.max(w.Scale.Scale * tracked.scale.Scale, 0.01)
        if wdt < 1 then return end
        local cols = math.max(1, math.floor((wdt + 8) / (tileSize.X + 8)))
        gridLayout.CellSize = UDim2.new(1 / cols, -8 * (cols - 1) / cols, 0, tileSize.Y)
    end
    grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGrid)
    task.defer(fitGrid)

    local el = { Value = nil, Items = {} }
    baseMethods(el, f, title, desc, tracked)
    local tiles = {}

    local function imageLayer(parent, layer, z)
        local img = new("ImageLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = assetId(layer.Image) or "",
            ImageColor3 = layer.Color or Color3.new(1, 1, 1), ScaleType = Enum.ScaleType.Fit, ZIndex = z, Parent = parent,
        })
        if layer.RectSize then
            img.ImageRectOffset = layer.RectOffset or Vector2.zero
            img.ImageRectSize = layer.RectSize
        end
        if layer.Pixelated ~= false then img.ResampleMode = Enum.ResamplerMode.Pixelated end
        return img
    end

    local function paintTile(t, instant)
        local on = el.Value == t.item.Id
        local d = instant and 0 or 0.25
        tween(t.stroke, { Color = on and Theme.Accent or Theme.Stroke, Thickness = on and 1.5 or 1 }, d)
        tween(t.btn, { BackgroundColor3 = on and Theme.Surface2:Lerp(Theme.Accent, 0.12) or Theme.Surface }, d)
        tween(t.badge, { BackgroundTransparency = on and 0 or 1, TextTransparency = on and 0 or 1 }, d)
        if t.badgeIcon then iconTween(t.badgeIcon, nil, on and 0 or 1, d) end
        -- 印はポンと出る
        if not instant and on ~= t.wasOn then
            t.badgeScale.Scale = on and 0.4 or 1
            tween(t.badgeScale, { Scale = on and 1 or 0.6 }, on and 0.45 or 0.2, on and Enum.EasingStyle.Back or nil)
        end
        t.wasOn = on
        tween(t.name, { TextColor3 = on and Theme.Text or Theme.Muted }, d)
    end

    local function applySearch()
        local q = searchBox and string.lower(searchBox.Text) or ""
        local n = 0
        for _, t in ipairs(tiles) do
            local hay = string.lower((t.item.Name or "") .. " " .. (t.item.Desc or "") .. " " .. tostring(t.item.Id))
            local show = q == "" or string.find(hay, q, 1, true) ~= nil
            t.btn.Visible = show
            if show then n = n + 1 end
        end
        count.Text = n .. " / " .. #tiles
        -- 数は探している時だけ出す
        count.Visible = q ~= ""
    end

    function el:Set(id, skip)
        local item
        for _, it in ipairs(el.Items) do if it.Id == id then item = it break end end
        el.Value = item and id or nil
        for _, t in ipairs(tiles) do
            paintTile(t)
            -- 選んだタイルは少し跳ねる
            if item and t.item == item then
                t.scale.Scale = 0.92
                tween(t.scale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            end
        end
        if not skip then safeCall(o.Callback, el.Value, item) end
    end
    function el:Get() return el.Value end
    function el:GetItem()
        for _, it in ipairs(el.Items) do if it.Id == el.Value then return it end end
    end

    function el:Refresh(items, keep)
        for _, t in ipairs(tiles) do t.btn:Destroy() end
        table.clear(tiles)
        el.Items = items or {}
        for i, item in ipairs(el.Items) do
            local btn = new("TextButton", {
                BackgroundColor3 = Theme.Surface, Text = "", AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true, Parent = grid,
            })
            corner(btn, 12)
            local ts = stroke(btn, Theme.Stroke)
            local sc = new("UIScale", { Parent = btn })
            local pv = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(tileSize.X - 28, tileSize.X - 28),
                BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.2, ZIndex = 2, Parent = btn,
            })
            corner(pv, 8)
            if item.Layers then
                for li, layer in ipairs(item.Layers) do imageLayer(pv, layer, 2 + li) end
            elseif item.Image then
                local holder = new("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -8),
                    BackgroundTransparency = 1, ZIndex = 3, Parent = pv,
                })
                imageLayer(holder, item, 3)
            elseif item.Color then
                -- 画像が無い時は色の丸
                local dot = new("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.56, 0.56),
                    BackgroundColor3 = item.Color, ZIndex = 3, Parent = pv,
                })
                corner(dot, UDim.new(1, 0))
                stroke(dot, Color3.new(1, 1, 1), 0.6, 1.5)
                new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 200)), Rotation = 60, Parent = dot })
            else
                label({ Size = UDim2.fromScale(1, 1), Text = item.Icon or "–", TextSize = 22, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Theme.Muted, ZIndex = 3, Parent = pv })
            end
            local name = label({
                Position = UDim2.new(0, 6, 0, tileSize.X - 14), Size = UDim2.new(1, -12, 0, 16), Text = item.Name or tostring(item.Id),
                TextSize = 12, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4, Parent = btn,
            })
            if item.Desc then
                label({
                    Position = UDim2.new(0, 6, 0, tileSize.X + 2), Size = UDim2.new(1, -12, 0, 13), Text = item.Desc,
                    FontFace = Fonts.Regular, TextSize = 10, TextColor3 = item.Tag or Theme.Muted,
                    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4, Parent = btn,
                })
            end
            -- 選んだ印: 右上の丸いチェック (Lucide があればその線画)
            local badge = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Text = aconId("check") and "" or "✓",
                FontFace = Fonts.Bold, TextSize = 11, TextColor3 = Theme.AccentDark, TextTransparency = 1, ZIndex = 6, Parent = btn,
            })
            corner(badge, UDim.new(1, 0))
            local badgeIcon = aconId("check") and icon(badge, "check", 12, Theme.AccentDark, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageTransparency = 1, ZIndex = 7,
            })
            local badgeScale = new("UIScale", { Parent = badge })
            local t = { btn = btn, stroke = ts, scale = sc, name = name, badge = badge, badgeIcon = badgeIcon, badgeScale = badgeScale, item = item }
            btn.MouseEnter:Connect(function()
                tween(sc, { Scale = 1.04 }, 0.2)
                if el.Value ~= item.Id then tween(ts, { Color = Theme.StrokeHover }, 0.15) end
            end)
            btn.MouseLeave:Connect(function()
                tween(sc, { Scale = 1 }, 0.25)
                if el.Value ~= item.Id then tween(ts, { Color = Theme.Stroke }, 0.2) end
            end)
            btn.MouseButton1Click:Connect(function()
                if el.Locked then return end
                if el.Value == item.Id and o.AllowNone then el:Set(nil) else el:Set(item.Id) end
            end)
            if item.Tooltip then w:_attachTooltip(btn, item.Tooltip) end
            tiles[i] = t
            paintTile(t, true)
        end
        if not keep then el.Value = nil end
        applySearch()
        for _, t in ipairs(tiles) do paintTile(t, true) end
    end

    if searchBox then searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch) end
    el:Refresh(o.Items or {}, false)
    if o.Default ~= nil then el:Set(o.Default, true) end
    registerFlag(self, o, el)
    return el
end

local function roundTo(v, step)
    if not step or step <= 0 then return v end
    local r = math.floor(v / step + 0.5) * step
    -- 小数の桁: 0.1 → 1 桁、0.25 → 2 桁、1e-05 → 5 桁 (tostring が 1e-05 になる時も数える)
    local dec = 0
    while dec < 6 and math.abs(step * 10 ^ dec - math.floor(step * 10 ^ dec + 0.5)) > 1e-9 do dec += 1 end
    return tonumber(string.format("%." .. dec .. "f", r))
end

function Tab:CreateSlider(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 80
    local min, max = o.Min or 0, o.Max or 100
    if min > max then min, max = max, min end
    local step = o.Step or 1
    local suffix = o.Suffix or ""
    o._iconY = o.Desc and 25 or 18
    local f, title, desc, _s, tracked = card(self, o.Desc and 66 or 56, o)
    title.Position = UDim2.fromOffset(14 + tracked.indent, 9)
    title.Size = UDim2.new(1, (self._compact and -80 or -110) - tracked.indent, 0, 18)

    local chip = new("TextBox", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface, Text = "", ClearTextOnFocus = false,
        FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Text, Parent = f,
    })
    corner(chip, 6)
    local chipStroke = stroke(chip, Theme.Stroke)
    pad(chip, 8, 8, 0, 0)
    fitBeside(self, title, desc, tracked, chip, 14 + 10, self._compact and 80 or 110)

    -- iOS のスライダー: 太めのバーに白い丸いつまみ。つかんでいる間はつまみが少し大きくなる
    local track = new("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -15), Size = UDim2.new(1, -32, 0, 6),
        BackgroundColor3 = Theme.Surface3, BorderSizePixel = 0, Parent = f,
    })
    corner(track, UDim.new(1, 0))
    local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track })
    corner(fill, UDim.new(1, 0))
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track,
    })
    corner(knob, UDim.new(1, 0))
    stroke(knob, Color3.new(0, 0, 0), 0.85)
    local hit = new("TextButton", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.new(1, -12, 0, 24),
        BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f,
    })

    local el = { Value = min }
    baseMethods(el, f, title, desc, tracked)
    local shown = 0
    local target = 0
    local dragging = false

    local function fmt(v) return tostring(v) .. suffix end
    function el:Set(v, skip)
        v = math.clamp(roundTo(tonumber(v) or min, step), min, max)
        local changed = v ~= el.Value
        el.Value = v
        target = (max > min) and (v - min) / (max - min) or 0
        if not chip:IsFocused() then chip.Text = fmt(v) end
        if changed and not skip then safeCall(o.Callback, v) end
    end
    function el:Get() return el.Value end

    local function fromMouse()
        local x = (mouse().X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        el:Set(min + math.clamp(x, 0, 1) * (max - min))
    end
    hit.InputBegan:Connect(function(input)
        if isClick(input) then
            dragging = true
            tween(knob, { Size = UDim2.fromOffset(22, 22) }, 0.25, Enum.EasingStyle.Back)
            fromMouse()
        end
    end)
    table.insert(self.Window._conns, UserInputService.InputChanged:Connect(function(input)
        if dragging and isMove(input) then fromMouse() end
    end))
    table.insert(self.Window._conns, UserInputService.InputEnded:Connect(function(input)
        if dragging and isClick(input) then
            dragging = false
            tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.35, Enum.EasingStyle.Back)
            safeCall(o.OnRelease, el.Value)
        end
    end))

    -- 値の入力
    chip.Focused:Connect(function()
        chip.Text = tostring(el.Value)
        tween(chipStroke, { Color = Theme.Accent }, 0.15)
    end)
    chip.FocusLost:Connect(function()
        tween(chipStroke, { Color = Theme.Stroke }, 0.2)
        local n = tonumber((chip.Text:gsub("[^%d%.%-]", "")))
        if n then el:Set(n) end
        chip.Text = fmt(el.Value)
    end)

    -- バーは目標へなめらかに追従
    table.insert(self.Window._steps, function(dt)
        if not f.Parent then return end
        shown = damp(shown, target, dragging and 30 or 16, dt)
        fill.Size = UDim2.fromScale(shown, 1)
        knob.Position = UDim2.fromScale(shown, 0.5)
    end)

    el:Set(o.Default ~= nil and o.Default or min, true)
    shown = target
    registerFlag(self, o, el)
    return el
end

function Tab:CreateDropdown(o)
    o = opts(o, { CurrentOption = "Default", Value = "Default" })
    o._right = o._right or 128
    local multi = o.MultipleOptions == true
    -- Rayfield の単一選択は CurrentOption = { "A" } で、Callback にも { "A" } が渡る。同じ形で返す
    if not multi and type(o.Default) == "table" then
        o.Default = o.Default[1]
        local fn = o.Callback
        if fn then o.Callback = function(v) fn(v ~= nil and { v } or {}) end end
    end
    local base = o.Desc and 54 or 42
    local f, title, desc, _s, tracked = card(self, base, o)

    local chip = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -36, 0, (base - 24) / 2), Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface, Text = "",
        FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
    })
    corner(chip, 6)
    stroke(chip, Theme.Stroke)
    pad(chip, 9, 9, 0, 0)
    new("UISizeConstraint", { MaxSize = Vector2.new(self._compact and 96 or 180, 24), Parent = chip })
    fitBeside(self, title, desc, tracked, chip, 36 + 10, (self._compact and o._right) or 150)
    local chev = icon(f, "chevron_right", 13, Theme.Muted, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -20, 0, base / 2), Rotation = 90,
    })
    local head = new("TextButton", { Size = UDim2.new(1, 0, 0, base), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f })

    local list = new("Frame", {
        Position = UDim2.fromOffset(10, base), Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Parent = f,
    })
    pad(list, 0, 0, 0, 10)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = list })

    local el = { Open = false, Options = {}, Value = multi and {} or nil }
    baseMethods(el, f, title, desc, tracked)
    local rows = {}

    local function isSelected(v)
        if multi then return table.find(el.Value, v) ~= nil end
        return el.Value == v
    end
    local function chipText()
        if multi then
            if #el.Value == 0 then return o.Placeholder or "None" end
            local t = {}
            for _, v in ipairs(el.Value) do table.insert(t, tostring(v)) end
            return table.concat(t, ", ")
        end
        return el.Value ~= nil and tostring(el.Value) or (o.Placeholder or "None")
    end
    local function paint()
        chip.Text = chipText()
        for _, r in ipairs(rows) do
            local on = isSelected(r.value)
            tween(r.btn, { BackgroundTransparency = on and 0.4 or 1 }, 0.2)
            r.text.FontFace = on and Fonts.Bold or Fonts.Medium
            local was = r.on
            r.on = on
            iconTween(r.check, nil, on and 0 or 1, 0.2)
            if on and not was then
                r.checkScale.Scale = 0.5
                tween(r.checkScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            end
        end
    end
    -- 選択肢が多い時は一覧の上に検索欄を出す
    local searchBox
    local function applySearch()
        local q = searchBox and searchBox.Visible and string.lower(searchBox.Text) or ""
        for _, r in ipairs(rows) do
            r.btn.Visible = q == "" or string.find(string.lower(tostring(r.value)), q, 1, true) ~= nil
        end
    end
    local function height()
        local n = 0
        for _, r in ipairs(rows) do
            if r.btn.Visible then n = n + 1 end
        end
        local extra = (searchBox and searchBox.Visible) and 34 or 0
        return base + (el.Open and (n * 34 + 10 + extra) or 0)
    end
    local function ensureSearch(needed)
        if needed and not searchBox then
            searchBox = new("TextBox", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Surface, Text = "", PlaceholderText = "search",
                PlaceholderColor3 = Theme.Muted, ClearTextOnFocus = false, FontFace = Fonts.Regular, TextSize = 12,
                TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0, Parent = list,
            })
            corner(searchBox, 6)
            stroke(searchBox, Theme.Stroke)
            pad(searchBox, 10, 10, 0, 0)
            searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                applySearch()
                if el.Open then tween(f, { Size = UDim2.new(1, 0, 0, height()) }, 0.25) end
            end)
        end
        if searchBox then searchBox.Visible = needed end
    end
    function el:SetOpen(v)
        el.Open = v
        tween(f, { Size = UDim2.new(1, 0, 0, height()) }, 0.35)
        tween(chev, { Rotation = v and 270 or 90 }, 0.3)
    end
    function el:Set(v, skip)
        if multi then
            el.Value = type(v) == "table" and table.clone(v) or {}
        else
            el.Value = v
        end
        paint()
        if not skip then safeCall(o.Callback, multi and table.clone(el.Value) or el.Value) end
    end
    function el:Get() return multi and table.clone(el.Value) or el.Value end
    function el:Refresh(options, keep)
        for _, r in ipairs(rows) do r.btn:Destroy() end
        table.clear(rows)
        el.Options = options or {}
        for i, v in ipairs(el.Options) do
            local b = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Surface, BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = list,
            })
            corner(b, 6)
            local t = label({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -40, 1, 0), Text = tostring(v), TextSize = 13, Parent = b })
            -- 選ばれている行は右にチェック (iOS のメニューと同じ)
            local check = icon(b, "check", 14, Theme.Accent, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
            })
            iconTween(check, nil, 1, 0)
            local r = { btn = b, text = t, check = check, checkScale = new("UIScale", { Parent = check }), value = v }
            b.MouseEnter:Connect(function() if not isSelected(v) then tween(b, { BackgroundTransparency = 0.5 }, 0.12) end end)
            b.MouseLeave:Connect(function() if not isSelected(v) then tween(b, { BackgroundTransparency = 1 }, 0.18) end end)
            b.MouseButton1Click:Connect(function()
                if multi then
                    local cur = table.clone(el.Value)
                    local idx = table.find(cur, v)
                    if idx then table.remove(cur, idx) else table.insert(cur, v) end
                    el:Set(cur)
                else
                    -- AllowNone = false なら選択中の行を押しても外さない (必ずどれかを選ぶ項目用)
                    if isSelected(v) and o.AllowNone == false then
                        el:SetOpen(false)
                        return
                    end
                    el:Set(isSelected(v) and nil or v)
                    task.delay(0.12, function() el:SetOpen(false) end)
                end
            end)
            table.insert(rows, r)
        end
        if not keep then el.Value = multi and {} or nil end
        ensureSearch(#el.Options > (o.SearchAfter or 7))
        applySearch()
        paint()
        if el.Open then el:SetOpen(true) end
    end
    head.MouseButton1Click:Connect(function() el:SetOpen(not el.Open) end)

    el:Refresh(o.Options or {}, true)
    if o.Default ~= nil then
        el:Set(multi and (type(o.Default) == "table" and o.Default or { o.Default }) or o.Default, true)
    else
        paint()
    end
    registerFlag(self, o, el)
    return el
end

function Tab:CreateInput(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 124
    local f, title, desc, _s, tracked = card(self, o.Desc and 54 or 42, o)
    local box = new("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface, Text = o.Default or "",
        PlaceholderText = o.PlaceholderText or "", PlaceholderColor3 = Theme.Muted, ClearTextOnFocus = o.ClearOnFocus == true,
        FontFace = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, Parent = f,
    })
    corner(box, 6)
    local bs = stroke(box, Theme.Stroke)
    pad(box, 10, 10, 0, 0)
    new("UISizeConstraint", { MinSize = Vector2.new(self._compact and 64 or 80, 26), MaxSize = Vector2.new(self._compact and 110 or 220, 26), Parent = box })
    fitBeside(self, title, desc, tracked, box, 12 + 10, (self._compact and o._right) or 150)

    local el = {}
    baseMethods(el, f, title, desc, tracked)
    function el:Set(v, skip)
        box.Text = tostring(v or "")
        if not skip then safeCall(o.Callback, box.Text, false) end
    end
    function el:Get() return box.Text end
    box.Focused:Connect(function() tween(bs, { Color = Theme.Accent }, 0.15) end)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if o.MaxLength and #box.Text > o.MaxLength then box.Text = box.Text:sub(1, o.MaxLength) end
        if box:IsFocused() then safeCall(o.OnChanged, box.Text) end
    end)
    box.FocusLost:Connect(function(enter)
        tween(bs, { Color = Theme.Stroke }, 0.2)
        if o.Numeric and not tonumber(box.Text) then box.Text = "" return end
        safeCall(o.Callback, box.Text, enter)
        if o.RemoveTextAfterFocusLost then box.Text = "" end
    end)
    registerFlag(self, o, el)
    return el
end

function Tab:CreateKeybind(o)
    o = opts(o, { CurrentKeybind = "Default", Value = "Default" })
    o._right = o._right or 84
    if o.Mode == nil and o.HoldToInteract then o.Mode = "Hold" end -- Rayfield
    local f, title, desc, _s, tracked = card(self, o.Desc and 54 or 42, o)
    local chip = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface, Text = "",
        FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Text, AutoButtonColor = false, Parent = f,
    })
    corner(chip, 6)
    local cs = stroke(chip, Theme.Stroke)
    pad(chip, 10, 10, 0, 0)
    new("UISizeConstraint", { MinSize = Vector2.new(46, 26), Parent = chip })
    fitBeside(self, title, desc, tracked, chip, 12 + 10, (self._compact and o._right) or 150)

    local w = self.Window
    local el = {
        Value = toKeyCode(o.Default), Listening = false, Held = false, _name = o.Name,
        _mode = o.Mode == "Hold" and "hold" or "press", _list = o.ShowInList ~= false, _valueKey = "OnChanged",
    }
    baseMethods(el, f, title, desc, tracked)
    local function paint() chip.Text = el.Value and el.Value.Name or "none" end
    function el:Set(k, skip)
        el.Value = toKeyCode(k)
        paint()
        if not skip then safeCall(o.OnChanged, el.Value) end
    end
    function el:Get() return el.Value end
    function el:_down(k)
        -- ロック中・隠している間はキーでも動かさない
        if el.Locked or el.Visible == false then return end
        if el.Value and k == el.Value then
            el._pressedAt = os.clock()
            if o.Mode == "Hold" then
                el.Held = true
                safeCall(o.Callback, true)
            else
                safeCall(o.Callback, k)
            end
        end
    end
    function el:_up(k)
        if o.Mode == "Hold" and el.Held and el.Value and k == el.Value then
            el.Held = false
            safeCall(o.Callback, false)
        end
    end
    table.insert(w._keybinds, el)

    local pulse
    chip.MouseButton1Click:Connect(function()
        if el.Listening or el.Locked then return end
        -- ほかの札がキーを待っていたら、そちらは取り消す (「...」のまま残らないように)
        if w._listening then w._listening(Enum.KeyCode.Escape) end
        el.Listening = true
        chip.Text = "..."
        tween(cs, { Color = Theme.Accent }, 0.15)
        pulse = task.spawn(function()
            while el.Listening do
                tween(chip, { TextTransparency = 0.6 }, 0.4, Enum.EasingStyle.Sine)
                task.wait(0.4)
                tween(chip, { TextTransparency = 0 }, 0.4, Enum.EasingStyle.Sine)
                task.wait(0.4)
            end
        end)
        w._listening = function(k)
            w._listening = nil
            el.Listening = false
            chip.TextTransparency = 0
            tween(cs, { Color = Theme.Stroke }, 0.2)
            if k == Enum.KeyCode.Escape then
                paint()
            elseif k == Enum.KeyCode.Backspace or k == Enum.KeyCode.Delete then
                el:Set(nil)
            else
                el:Set(k)
            end
        end
    end)
    paint()
    registerFlag(self, o, el)
    return el
end

function Tab:CreateStepper(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 118
    local min, max = o.Min or 0, o.Max or 100
    if min > max then min, max = max, min end
    local step = o.Step or 1
    local f, title, desc, _s, tracked = card(self, o.Desc and 54 or 42, o)

    local holder = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(self._compact and 100 or 120, 26),
        BackgroundColor3 = Theme.Surface, Parent = f,
    })
    corner(holder, 6)
    stroke(holder, Theme.Stroke)
    local value = label({
        Size = UDim2.fromScale(1, 1), Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Parent = holder,
    })
    local function btn(text, right)
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(right and 1 or 0, 0.5), Position = UDim2.new(right and 1 or 0, 0, 0.5, 0),
            Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Text = text, FontFace = Fonts.Bold,
            TextSize = 15, TextColor3 = Theme.Muted, AutoButtonColor = false, ZIndex = 4, Parent = holder,
        })
        b.MouseEnter:Connect(function() tween(b, { TextColor3 = Theme.Accent }, 0.12) end)
        b.MouseLeave:Connect(function() tween(b, { TextColor3 = Theme.Muted }, 0.2) end)
        return b
    end
    local minus, plus = btn("−", false), btn("+", true)

    local el = { Value = min }
    baseMethods(el, f, title, desc, tracked)
    function el:Set(v, skip)
        v = math.clamp(roundTo(tonumber(v) or min, step), min, max)
        local changed = v ~= el.Value
        el.Value = v
        value.Text = tostring(v) .. (o.Suffix or "")
        -- 数字が少し跳ねる
        value.TextSize = 15
        tween(value, { TextSize = 13 }, 0.25, Enum.EasingStyle.Back)
        if changed and not skip then safeCall(o.Callback, v) end
    end
    function el:Get() return el.Value end
    -- 押しっぱなしで 0.4 秒後から連続で動く
    -- (素早く 2 回押した時に連続の処理が 2 本走らないよう、押すたびに番号を変える)
    local function hold(b, dir)
        local held, token = false, 0
        b.MouseButton1Down:Connect(function()
            if el.Locked then return end
            held = true
            token += 1
            local my = token
            el:Set(el.Value + step * dir)
            task.delay(0.4, function()
                while held and token == my and f.Parent do
                    el:Set(el.Value + step * dir)
                    task.wait(0.06)
                end
            end)
        end)
        b.MouseButton1Up:Connect(function() held = false end)
        b.MouseLeave:Connect(function() held = false end)
    end
    hold(minus, -1)
    hold(plus, 1)

    el:Set(o.Default ~= nil and o.Default or min, true)
    registerFlag(self, o, el)
    return el
end

function Tab:CreateProgress(o)
    o = opts(o, { CurrentValue = "Default", Value = "Default" })
    o._right = o._right or 70
    o._iconY = o.Desc and 25 or 18
    local f, title, desc, _s, tracked = card(self, o.Desc and 64 or 54, o)
    title.Position = UDim2.fromOffset(14 + tracked.indent, 9)
    title.Size = UDim2.new(1, -90 - tracked.indent, 0, 18)
    local pct = label({
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9), Size = UDim2.fromOffset(70, 18),
        Text = "", TextSize = 12, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = f,
    })
    local trackF = new("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -13), Size = UDim2.new(1, -28, 0, 5),
        BackgroundColor3 = Theme.Surface3, BorderSizePixel = 0, Parent = f,
    })
    corner(trackF, UDim.new(1, 0))
    local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = o.Color or Theme.Accent, BorderSizePixel = 0, Parent = trackF })
    corner(fill, UDim.new(1, 0))
    -- 光がバーの上を流れる
    local shine = new("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0),
            NumberSequenceKeypoint.new(0.5, 0.0), NumberSequenceKeypoint.new(1, 0),
        }),
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Text), ColorSequenceKeypoint.new(0.4, Theme.Text),
            ColorSequenceKeypoint.new(0.5, Theme.AccentSoft), ColorSequenceKeypoint.new(0.6, Theme.Text),
            ColorSequenceKeypoint.new(1, Theme.Text),
        }),
        Parent = fill,
    })
    table.insert(self.Window._steps, function()
        if f.Parent then shine.Offset = Vector2.new(((os.clock() * 0.6) % 2.4) - 1.2, 0) end
    end)

    local el = { Value = 0 }
    baseMethods(el, f, title, desc, tracked)
    function el:Set(v, skip)
        el.Value = math.clamp(tonumber(v) or 0, 0, 1)
        tween(fill, { Size = UDim2.fromScale(el.Value, 1) }, 0.5)
        pct.Text = o.Format and o.Format(el.Value) or (math.floor(el.Value * 100 + 0.5) .. "%")
        if not skip then safeCall(o.Callback, el.Value) end
    end
    function el:Get() return el.Value end
    function el:SetColor(c) fill.BackgroundColor3 = c end
    el:Set(o.Default or 0, true)
    return el
end

-- 色選び: 彩度/明度の四角 + 色相のバー + HEX 入力。開くとカードが伸びる
function Tab:CreateColorPicker(o)
    o = opts(o, { Color = "Default", CurrentValue = "Default" })
    o._right = o._right or 72
    local base = o.Desc and 54 or 42
    local f, title, desc, _s, tracked = card(self, base, o)
    local w = self.Window

    local swatch = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0, base / 2), Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Theme.Accent, Text = "", AutoButtonColor = false, ZIndex = 4, Parent = f,
    })
    -- iOS の色ボタンのように丸く、白い細い輪
    corner(swatch, UDim.new(1, 0))
    stroke(swatch, Color3.new(1, 1, 1), 0.75, 2)
    local swatchScale = new("UIScale", { Parent = swatch })
    local head = new("TextButton", { Size = UDim2.new(1, 0, 0, base), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f })

    local panel = new("Frame", {
        Position = UDim2.fromOffset(14, base + 2), Size = UDim2.new(1, -28, 0, 136), BackgroundTransparency = 1, Parent = f,
    })
    -- 並び: 左に大きな色の面、右に細い色相の帯、下の段に HEX と RGB (重ならないように段を分ける)
    local sv = new("TextButton", {
        Size = UDim2.new(1, -30, 0, 100), BackgroundColor3 = rgb(255, 0, 0), Text = "", AutoButtonColor = false, Parent = panel,
    })
    corner(sv, 10)
    local white = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Parent = sv })
    corner(white, 10)
    new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
    local black = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0), BorderSizePixel = 0, Parent = sv })
    corner(black, 10)
    new("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = black })
    -- つまみ: 今の色で塗った丸に白い輪 (iOS の色選びと同じ)
    local svKnob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Theme.Accent, ZIndex = 3, Parent = sv,
    })
    corner(svKnob, UDim.new(1, 0))
    stroke(svKnob, rgb(255, 255, 255), 0, 2.5)
    local svKnobScale = new("UIScale", { Parent = svKnob })

    local hue = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 0), Size = UDim2.fromOffset(14, 100),
        BackgroundColor3 = rgb(255, 255, 255), Text = "", AutoButtonColor = false, Parent = panel,
    })
    corner(hue, UDim.new(1, 0))
    local keys = {}
    for i = 0, 6 do
        table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1)))
    end
    new("UIGradient", { Color = ColorSequence.new(keys), Rotation = 90, Parent = hue })
    local hueKnob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = rgb(255, 0, 0), BorderSizePixel = 0, ZIndex = 3, Parent = hue,
    })
    corner(hueKnob, UDim.new(1, 0))
    stroke(hueKnob, rgb(255, 255, 255), 0, 2.5)
    local hueKnobScale = new("UIScale", { Parent = hueKnob })

    local hexField = new("Frame", {
        Position = UDim2.fromOffset(0, 110), Size = UDim2.fromOffset(104, 26), BackgroundColor3 = Theme.Surface, Parent = panel,
    })
    corner(hexField, 8)
    local hexStroke = stroke(hexField, Theme.Stroke)
    label({
        Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(12, 26), Text = "#", FontFace = Fonts.Medium,
        TextSize = 12, TextColor3 = Theme.Muted, Parent = hexField,
    })
    local hex = new("TextBox", {
        Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1, Text = "",
        ClearTextOnFocus = false, FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = hexField,
    })
    hex.Focused:Connect(function() tween(hexStroke, { Color = Theme.Accent }, 0.2) end)
    hex.FocusLost:Connect(function() tween(hexStroke, { Color = Theme.Stroke }, 0.3) end)
    local rgbText = label({
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 110), Size = UDim2.new(1, -116, 0, 26),
        Text = "", FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = panel,
    })

    local el = { Open = false, Value = Theme.Accent }
    baseMethods(el, f, title, desc, tracked)
    local h, s, v = 0, 0, 1

    local function paint()
        local c = Color3.fromHSV(h, s, v)
        el.Value = c
        swatch.BackgroundColor3 = c
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        -- つまみが端で枠からはみ出さないよう、半径ぶん内側に寄せる
        svKnob.Position = UDim2.new(s, (0.5 - s) * 14, 1 - v, (v - 0.5) * 14)
        svKnob.BackgroundColor3 = c
        hueKnob.Position = UDim2.new(0.5, 0, h, (0.5 - h) * 14)
        hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        if not hex:IsFocused() then hex.Text = c:ToHex():upper() end
        rgbText.Text = string.format("R %d   G %d   B %d", c.R * 255 + 0.5, c.G * 255 + 0.5, c.B * 255 + 0.5)
    end
    function el:Set(c, skip)
        if type(c) == "string" then
            local ok, parsed = pcall(Color3.fromHex, c)
            c = ok and parsed or nil
        elseif type(c) == "table" and c.R then
            c = Color3.new(c.R, c.G, c.B)
        end
        if typeof(c) ~= "Color3" then return end
        h, s, v = c:ToHSV()
        paint()
        if not skip then safeCall(o.Callback, c) end
    end
    -- 設定ファイル用 (JSON にできる形)
    function el:Get() return { R = el.Value.R, G = el.Value.G, B = el.Value.B } end
    function el:GetColor() return el.Value end
    -- 閉じている時はパネルを隠す (つまみの丸がカードの下の縁からのぞかないように)
    -- (色の面の白と黒の重ねは透明度のグラデーションなので、透明度をまとめて動かすフェードは使わない。
    --  カードの高さが伸びるのに合わせて、上から滑り込ませるだけにする)
    panel.Visible = false
    local openToken
    function el:SetOpen(open)
        el.Open = open
        local my = {}
        openToken = my
        tween(f, { Size = UDim2.new(1, 0, 0, base + (open and 152 or 0)) }, open and 0.5 or 0.35)
        tween(swatchScale, { Scale = open and 0.9 or 1 }, 0.4, Enum.EasingStyle.Back)
        if open then
            panel.Visible = true
            panel.Position = UDim2.fromOffset(14, base - 10)
            tween(panel, { Position = UDim2.fromOffset(14, base + 2) }, 0.5)
        else
            tween(panel, { Position = UDim2.fromOffset(14, base - 10) }, 0.3)
            task.delay(0.3, function() if openToken == my then panel.Visible = false end end)
        end
    end
    head.MouseButton1Click:Connect(function() el:SetOpen(not el.Open) end)
    swatch.MouseButton1Click:Connect(function() el:SetOpen(not el.Open) end)

    local dragSV, dragHue = false, false
    local function update()
        local m = mouse()
        if dragSV then
            s = math.clamp((m.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
            v = 1 - math.clamp((m.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
        elseif dragHue then
            h = math.clamp((m.Y - hue.AbsolutePosition.Y) / hue.AbsoluteSize.Y, 0, 0.999)
        else
            return
        end
        paint()
        safeCall(o.Callback, el.Value)
    end
    -- つかんでいる間はつまみが少し大きくなる
    sv.InputBegan:Connect(function(i)
        if isClick(i) then dragSV = true update() tween(svKnobScale, { Scale = 1.35 }, 0.35, Enum.EasingStyle.Back) end
    end)
    hue.InputBegan:Connect(function(i)
        if isClick(i) then dragHue = true update() tween(hueKnobScale, { Scale = 1.3 }, 0.35, Enum.EasingStyle.Back) end
    end)
    table.insert(w._conns, UserInputService.InputChanged:Connect(function(i) if isMove(i) then update() end end))
    table.insert(w._conns, UserInputService.InputEnded:Connect(function(i)
        if isClick(i) and (dragSV or dragHue) then
            dragSV, dragHue = false, false
            tween(svKnobScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            tween(hueKnobScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            w:_changed()
        end
    end))
    hex.FocusLost:Connect(function()
        local t = hex.Text:gsub("#", "")
        if #t == 6 then el:Set(t) else paint() end
    end)

    el:Set(o.Default or Theme.Accent, true)
    registerFlag(self, o, el)
    return el
end

-- ========================================================================
-- window extras: tooltip / 再表示ボタン / オートセーブ / キーバインド一覧 / ホーム
-- ========================================================================
function Window:_extras(o)
    -- tooltip (マウスの少し右下に出る吹き出し)
    local tip = new("TextLabel", {
        Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface2,
        BackgroundTransparency = 1, Text = "", FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Text,
        TextTransparency = 1, ZIndex = 200, Visible = false, Parent = self.Gui,
    })
    corner(tip, 6)
    local tipStroke = stroke(tip, Theme.StrokeHover, 1)
    pad(tip, 10, 10, 0, 0)
    self._tip, self._tipStroke = tip, tipStroke
    table.insert(self._steps, function()
        if tip.Visible then
            local m = UserInputService:GetMouseLocation()
            tip.Position = UDim2.fromOffset(m.X + 14, m.Y + 10)
        end
    end)

    -- 隠している間に出る小さな再表示ボタン (タッチ端末だと特に便利)
    self._openOpt = o.OpenButton
    if o.OpenButton ~= false then
        -- 中心アンカー (ウィンドウがここへ吸い込まれる位置 = 上から 33px)
        local ob = new("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -30), Size = UDim2.fromOffset(0, 32),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.08, Text = "",
            AutoButtonColor = false, Visible = false, ZIndex = 400, Parent = self.Gui,
        })
        corner(ob, UDim.new(1, 0))
        local obStroke = stroke(ob, Color3.new(1, 1, 1), 0.88)
        local obScale = new("UIScale", { Parent = ob })
        pad(ob, 36, 16, 0, 0)
        local spin
        local lgHolder = image(ob, Lib.IconId, UDim2.fromOffset(20, 20), UDim2.new(0, -26, 0.5, 0), function(hh)
            spin = sakuraLogo(hh, 14, Theme.Accent)
            spin.Position = UDim2.fromOffset(3, 3)
            return spin
        end)
        lgHolder.AnchorPoint = Vector2.new(0, 0.5)
        local lg = spin or lgHolder
        label({
            Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = o.Name or "Aozora",
            FontFace = Fonts.Display, TextSize = 14, TextTruncate = Enum.TextTruncate.None, Parent = ob,
        })
        ob.MouseButton1Click:Connect(function() self:Toggle(true) end)
        -- 乗せると少し大きく、押すと沈む
        local hover, press = 0, 0
        ob.MouseEnter:Connect(function() hover = 1 tween(obStroke, { Transparency = 0.7 }, 0.2) end)
        ob.MouseLeave:Connect(function() hover, press = 0, 0 tween(obStroke, { Transparency = 0.88 }, 0.3) end)
        ob.MouseButton1Down:Connect(function() press = 1 end)
        ob.MouseButton1Up:Connect(function() press = 0 end)
        self._openBtn = ob
        -- バネ: ウィンドウがほぼしまわれたら上から弾んで出る
        local x, v = 0, 0
        local hs = 1
        table.insert(self._steps, function(dt)
            -- ExternalDock = true の間は、別のスクリプトの島 (Rofy など) が代わりをするので出さない
            local want = (not self.Open and self._dock and not self.ExternalDock and (self._anim or 0) < 0.45) and 1 or 0
            local n = math.ceil(dt / 0.008)
            for _ = 1, n do
                local h = dt / n
                v = v + ((want - x) * 240 - v * (want == 1 and 17 or 31)) * h
                x = x + v * h
            end
            if want == 0 and x < 0.01 then x, v = 0, 0 end
            ob.Visible = x > 0.01
            ob.Position = UDim2.new(0.5, 0, 0, -30 + 63 * x)
            hs = damp(hs, 1 + hover * 0.05 - press * 0.08, 18, dt)
            obScale.Scale = math.max(0.4 + 0.6 * x, 0.01) * hs
            lg.Rotation = (os.clock() * 30) % 360
        end)
    end

    -- オートセーブ
    local c = type(self._config) == "table" and self._config or {}
    -- Rayfield と同じく、ConfigurationSaving.Enabled = true なら変更のたびに保存する (AutoSave = false で止める)
    self.AutoSave = c.AutoSave == true or (c.Enabled == true and c.AutoSave ~= false)
    self._dirtyAt = nil
    table.insert(self._steps, function()
        if self._dirtyAt and os.clock() - self._dirtyAt > 0.6 then
            self._dirtyAt = nil
            self:SaveConfig()
        end
    end)

    if o.Home then self:_buildHome(type(o.Home) == "table" and o.Home or {}) end
end

function Window:_changed()
    if self.AutoSave and not self._loadingConfig then self._dirtyAt = os.clock() end
end

function Window:SetAutoSave(on) self.AutoSave = on == true end

function Window:_attachTooltip(frame, textValue)
    local token
    frame.MouseEnter:Connect(function()
        local my = {}
        token = my
        task.delay(0.45, function()
            if token ~= my or not Lib.Tooltips then return end
            self._tip.Text = textValue
            self._tip.Visible = true
            tween(self._tip, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.15)
            tween(self._tipStroke, { Transparency = 0 }, 0.15)
        end)
    end)
    frame.MouseLeave:Connect(function()
        token = nil
        tween(self._tip, { BackgroundTransparency = 1, TextTransparency = 1 }, 0.12)
        tween(self._tipStroke, { Transparency = 1 }, 0.12)
        task.delay(0.12, function() if not token then self._tip.Visible = false end end)
    end)
end

-- ホーム: あいさつ + その場の情報のカード (1 秒ごとに更新、他のタブを見ている間は止める)
function Window:_buildHome(h)
    local tab = self:CreateTab({ Name = h.Name or "Home", Desc = h.Desc or "session", Icon = h.Icon or "home" })
    self.Home = tab
    local greet = h.Greeting or string.lower(os.date("%A, %d %B"))

    local hero = new("Frame", {
        Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = Theme.Surface2, LayoutOrder = nextOrder(tab), Parent = tab._scroll,
    })
    corner(hero, 16)
    stroke(hero, Theme.Stroke)
    new("UIGradient", { Color = ColorSequence.new(rgb(255, 255, 255), rgb(255, 214, 230)), Rotation = 20, Parent = hero })
    hero.ClipsDescendants = true
    -- 右側に大きなロゴを薄く敷く
    if Lib.LogoId then
        -- カードの中に収める (はみ出すと丸い角の外に四角く出る)
        image(hero, Lib.LogoId, UDim2.fromOffset(60, 60), UDim2.new(1, -78, 0.5, -30), nil, 0.8)
    end
    local avatar = new("ImageLabel", {
        Position = UDim2.fromOffset(16, 15), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = Theme.Surface3,
        Image = "", Parent = hero,
    })
    corner(avatar, UDim.new(1, 0))
    stroke(avatar, Theme.Accent, 0.3, 1.5)
    task.spawn(function()
        local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok then avatar.Image = img end
    end)
    label({
        Position = UDim2.fromOffset(78, 18), Size = UDim2.new(1, -90, 0, 24),
        Text = (h.Welcome or "") .. (LocalPlayer and LocalPlayer.DisplayName or ""),
        FontFace = Fonts.Display, TextSize = 20, Parent = hero,
    })
    label({
        Position = UDim2.fromOffset(78, 42), Size = UDim2.new(1, -90, 0, 18), Text = greet,
        FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, Parent = hero,
    })

    tab:CreateSection(h.SectionName or "session")
    local grid = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(tab), Parent = tab._scroll,
    })
    new("UIGridLayout", {
        CellSize = UDim2.new(0.5, -4, 0, 58), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid,
    })
    local started = os.clock()
    local fps = 60
    table.insert(self._steps, function(dt) fps = fps + (1 / math.max(dt, 1e-3) - fps) * 0.05 end)
    local STATS = {
        FPS = function() return tostring(math.floor(fps + 0.5)) end,
        Ping = function()
            local ok, p = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end)
            return ok and (math.floor(p + 0.5) .. " ms") or "-"
        end,
        Executor = function()
            local ok, n = pcall(function() return identifyexecutor and identifyexecutor() end)
            return ok and n or "unknown"
        end,
        Players = function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end,
        Time = function() return os.date(h.TimeFormat or "%H:%M") end,
        Uptime = function()
            local s = math.floor(os.clock() - started)
            return string.format("%d:%02d", s // 60, s % 60)
        end,
    }
    -- 小さなウィジェット: 左に色付きのアイコン、右に見出しと値
    local STAT_ICON = {
        FPS = { "activity", IOS.green }, Ping = { "wifi", IOS.blue }, Players = { "users", IOS.orange },
        Time = { "clock", IOS.purple }, Executor = { "cpu", IOS.gray }, Uptime = { "timer", IOS.teal },
    }
    local cells = {}
    for i, name in ipairs(h.Stats or { "FPS", "Ping", "Players", "Time", "Executor", "Uptime" }) do
        if STATS[name] then
            local c = new("Frame", { BackgroundColor3 = Theme.Surface2, LayoutOrder = i, Parent = grid })
            corner(c, 14)
            stroke(c, Theme.Stroke)
            local x = 14
            local meta = STAT_ICON[name]
            if meta and hasIcon(meta[1]) then
                local tile = new("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(22, 22),
                    BackgroundTransparency = 1, Parent = c,
                })
                icon(tile, meta[1], 18, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
                x = 42
            end
            label({
                Position = UDim2.fromOffset(x, 10), Size = UDim2.new(1, -x - 8, 0, 14), Text = string.upper(name),
                FontFace = Fonts.Medium, TextSize = 10, TextColor3 = Theme.Muted, Parent = c,
            })
            local v = label({ Position = UDim2.fromOffset(x, 25), Size = UDim2.new(1, -x - 8, 0, 22), Text = "-", FontFace = Fonts.Bold, TextSize = 17, Parent = c })
            table.insert(cells, { fn = STATS[name], label = v })
        end
    end
    task.spawn(function()
        while not self._destroyed do
            if self.Open and self.CurrentTab == tab then
                for _, c in ipairs(cells) do
                    local ok, t = pcall(c.fn)
                    c.label.Text = ok and tostring(t) or "-"
                end
            end
            task.wait(1)
        end
    end)
    return tab
end

-- キーバインド一覧: キーが割り当てられた Toggle / Keybind を画面の横の小さなパネルに並べる。
--   Window:CreateKeybindList({ Title = "keybinds", Side = "Right", OnlyActive = false, Position = UDim2 })
--   CreateWindow({ KeybindList = true }) でも自動で出る
-- 行はキーが付くとすっと開き、外すと閉じる。ON の行は左の線が伸びて桜色に光る。
-- 押すタイプ (press) は押した瞬間だけ光る。パネルはドラッグで動かせる
function Window:CreateKeybindList(o)
    o = o or {}
    local W, ROW = 206, 24
    local right = (o.Side or "Right") ~= "Left"
    -- holder: 位置と大きさ / fader: フェード中だけ使う CanvasGroup / panel: 見た目
    -- (ずっと画面に出ているので、止まっている時は CanvasGroup の外に出して文字をくっきりさせる)
    local holder = new("Frame", {
        Name = "KeybindList", AnchorPoint = Vector2.new(right and 1 or 0, 0.5),
        Position = o.Position or (right and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 16, 0.5, 0)),
        Size = UDim2.fromOffset(W, 40), BackgroundTransparency = 1, Parent = self.Gui,
    })
    local fader = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = holder })
    local panel = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.06, Parent = fader,
    })
    corner(panel, 14)
    stroke(panel, Color3.new(1, 1, 1), 0.9)
    new("UIGradient", { Color = ColorSequence.new(rgb(255, 255, 255), rgb(228, 228, 234)), Rotation = 90, Parent = panel })

    -- 見出し: キーボードのアイコン / タイトル / ON の数
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = panel })
    if hasIcon("keyboard") then
        icon(head, "keyboard", 14, Theme.Accent, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
    else
        local glyph = sakuraLogo(head, 12, Theme.Accent)
        glyph.AnchorPoint = Vector2.new(0, 0.5)
        glyph.Position = UDim2.new(0, 12, 0.5, 0)
    end
    label({
        Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -80, 1, 0), Text = o.Title or "keybinds",
        FontFace = Fonts.Display, TextSize = 14, Parent = head,
    })
    local count = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface3, Text = "0",
        FontFace = Fonts.Bold, TextSize = 10, TextColor3 = Theme.Muted, Parent = head,
    })
    corner(count, UDim.new(1, 0))
    pad(count, 7, 7, 0, 0)
    new("UISizeConstraint", { MinSize = Vector2.new(22, 18), Parent = count })
    local line = new("Frame", {
        Position = UDim2.fromOffset(12, 33), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0, Parent = panel,
    })
    line.BackgroundColor3 = Theme.Stroke

    local body = new("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundTransparency = 1, Parent = panel })

    local rows = {}
    local function rowFor(el)
        if rows[el] then return rows[el] end
        local r = new("Frame", { Size = UDim2.new(1, -16, 0, ROW), Position = UDim2.fromOffset(8, 0), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Parent = body })
        corner(r, 6)
        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(2, 0),
            BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = r,
        })
        corner(bar, UDim.new(1, 0))
        local name = label({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -100, 1, 0), Text = "", FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Theme.Muted, Parent = r })
        local mode = label({
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(40, 14),
            Text = "", FontFace = Fonts.Regular, TextSize = 10, TextColor3 = Theme.Muted, TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Right, Parent = r,
        })
        local key = new("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Surface2, Text = "",
            FontFace = Fonts.Bold, TextSize = 10, TextColor3 = Theme.Muted, Parent = r,
        })
        corner(key, 5)
        local ks = stroke(key, Theme.Stroke)
        pad(key, 6, 6, 0, 0)
        new("UISizeConstraint", { MinSize = Vector2.new(22, 18), Parent = key })
        rows[el] = { frame = r, bar = bar, name = name, mode = mode, key = key, ks = ks, a = 0, show = 0, y = nil }
        return rows[el]
    end

    -- ドラッグ (位置は Scale + Offset のまま動かす)
    local dragging, start, from
    head.InputBegan:Connect(function(i)
        if isClick(i) then dragging, start, from = true, mouse(), holder.Position end
    end)
    table.insert(self._conns, UserInputService.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = mouse() - start
            holder.Position = UDim2.new(from.X.Scale, from.X.Offset + d.X, from.Y.Scale, from.Y.Offset + d.Y)
        end
    end))
    table.insert(self._conns, UserInputService.InputEnded:Connect(function(i) if isClick(i) then dragging = false end end))

    local visible, onlyActive = o.Visible ~= false, o.OnlyActive == true
    local alpha, height = 0, 40
    table.insert(self._steps, function(dt)
        local now = os.clock()
        local y, active, any = 0, 0, false
        for _, el in ipairs(self._keybinds) do
            local k = el.Key or el.Value
            local hasKey = typeof(k) == "EnumItem" and k ~= Enum.KeyCode.Unknown and el._list ~= false and el.Visible ~= false
            local on = el.Value == true or el.Held == true or (el._pressedAt ~= nil and now - el._pressedAt < 0.35)
            local want = hasKey and (not onlyActive or on)
            local r = rows[el] or (want and rowFor(el))
            if r then
                r.show = damp(r.show, want and 1 or 0, 16, dt)
                r.a = damp(r.a, on and 1 or 0, 14, dt)
                local h = ROW * r.show
                r.frame.Visible = r.show > 0.02
                if r.frame.Visible then
                    any = true
                    r.y = r.y and damp(r.y, y, 20, dt) or y
                    r.frame.Position = UDim2.fromOffset(8 + (1 - r.show) * (right and 14 or -14), r.y)
                    r.frame.Size = UDim2.new(1, -16, 0, math.max(h - 2, 0))
                    local fade = 1 - r.show
                    if hasKey then
                        r.name.Text = el._name or "?"
                        r.key.Text = k.Name
                        r.mode.Text = el._mode or ""
                    end
                    r.name.TextColor3 = Theme.Muted:Lerp(Theme.Text, r.a)
                    r.name.TextTransparency = fade
                    r.mode.TextTransparency = 0.4 + 0.6 * fade
                    r.key.TextColor3 = Theme.Muted:Lerp(Theme.AccentDark, r.a)
                    r.key.BackgroundColor3 = Theme.Surface2:Lerp(Theme.Accent, r.a)
                    r.key.BackgroundTransparency = fade
                    r.key.TextTransparency = fade
                    r.ks.Transparency = math.max(fade, r.a)
                    r.frame.BackgroundTransparency = 1 - 0.08 * r.a
                    r.bar.Size = UDim2.fromOffset(2, (ROW - 10) * r.a)
                end
                y = y + h
            end
            if want and on then active = active + 1 end
        end
        count.Text = tostring(active)
        count.TextColor3 = active > 0 and Theme.AccentDark or Theme.Muted
        count.BackgroundColor3 = active > 0 and Theme.Accent or Theme.Surface3

        -- 中身に合わせて高さを伸び縮み。何も無い時はパネルごと消える
        height = damp(height, 38 + y + (y > 0 and 8 or 0), 16, dt)
        holder.Size = UDim2.fromOffset(W, math.floor(height + 0.5))
        local goal = (visible and (any or not o.HideWhenEmpty)) and 1 or 0
        alpha = damp(alpha, goal, 10, dt)
        if math.abs(alpha - goal) < 0.002 then alpha = goal end
        if alpha >= 1 then
            if panel.Parent ~= holder then panel.Parent = holder end
        else
            if panel.Parent ~= fader then panel.Parent = fader end
            fader.GroupTransparency = 1 - alpha
        end
        holder.Visible = alpha > 0.01
    end)
    local h = {}
    function h:SetVisible(v) visible = v ~= false end
    function h:SetOnlyActive(v) onlyActive = v == true end
    function h:SetPosition(p) holder.Position = p end
    function h:Destroy()
        visible = false
        holder:Destroy()
    end
    return h
end

-- ========================================================================
-- コマンドパレット: Ctrl + K (または Window:OpenPalette()) で、全タブの要素を名前で探して飛ぶ。
-- ↑↓ で選んで Enter、Esc で閉じる。飛んだ先のカードは縁が一瞬光る
-- ========================================================================
function Window:Reveal(tab, c)
    tab:Select()
    -- 折りたたみの中なら開く
    for _, g in ipairs(tab._cards) do
        if g.fold and c.frame:IsDescendantOf(g.frame) then g.fold:SetOpen(true) end
    end
    task.delay(0.08, function()
        if not c.frame.Parent then return end
        local s = math.max(self.Scale.Scale, 0.01)
        local y = (c.frame.AbsolutePosition.Y - tab._scroll.AbsolutePosition.Y) / s + tab._scrollY - 40
        tab._scrollTarget = math.max(0, y)
        if c.stroke then
            tween(c.stroke, { Color = Theme.Accent }, 0.15)
            task.delay(0.9, function() tween(c.stroke, { Color = Theme.Stroke }, 0.5) end)
        end
        if c.scale then
            c.scale.Scale = 0.97
            tween(c.scale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
        end
    end)
end

function Window:_buildPalette()
    local ROWS = 8
    local overlay = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(6, 2, 5), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, Visible = false, ZIndex = 70, Parent = self.Shell,
    })
    local box = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.fromOffset(390, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Surface2, ZIndex = 71, Parent = overlay,
    })
    corner(box, 12)
    stroke(box, Theme.StrokeHover)
    pad(box, 10, 10, 10, 10)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = box })
    local sc = new("UIScale", { Parent = box })

    local input = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Surface, Text = "", PlaceholderText = "search everything",
        PlaceholderColor3 = Theme.Muted, ClearTextOnFocus = false, FontFace = Fonts.Medium, TextSize = 14,
        TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 72, Parent = box,
    })
    corner(input, 8)
    stroke(input, Theme.Accent, 0.4)
    pad(input, hasIcon("search") and 36 or 14, 14, 0, 0)
    icon(input, "search", 15, Theme.Accent, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -24, 0.5, 0), ZIndex = 73 })

    local list = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = 2, ZIndex = 72, Parent = box,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = list })
    local empty = label({
        Size = UDim2.new(1, 0, 0, 28), Text = "nothing found", FontFace = Fonts.Regular, TextSize = 12,
        TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Visible = false, LayoutOrder = 99,
        ZIndex = 73, Parent = list,
    })

    local matches, sel, isOpen, chosen = {}, 1, false, false
    local rows = {}
    local choose
    for i = 1, ROWS do
        local r = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Text = "",
            AutoButtonColor = false, Visible = false, LayoutOrder = i, ZIndex = 73, Parent = list,
        })
        corner(r, 7)
        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(2, 0),
            BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 74, Parent = r,
        })
        corner(bar, UDim.new(1, 0))
        local name = label({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -110, 1, 0), Text = "", TextSize = 13, TextColor3 = Theme.Muted, ZIndex = 74, Parent = r })
        local where = label({
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.fromOffset(90, 30), Text = "",
            FontFace = Fonts.Regular, TextSize = 11, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 74, Parent = r,
        })
        r.MouseEnter:Connect(function()
            sel = i
            for j, rr in ipairs(rows) do rr.paint(j == sel) end
        end)
        r.MouseButton1Click:Connect(function() choose(i) end)
        rows[i] = {
            btn = r, name = name, where = where,
            paint = function(on)
                tween(r, { BackgroundTransparency = on and 0.86 or 1 }, 0.12)
                tween(name, { TextColor3 = on and Theme.Text or Theme.Muted }, 0.12)
                tween(bar, { Size = UDim2.fromOffset(2, on and 14 or 0) }, 0.18)
            end,
        }
    end

    local function paint()
        for i, r in ipairs(rows) do
            local m = matches[i]
            r.btn.Visible = m ~= nil
            if m then
                r.name.Text = m.c.display
                r.where.Text = string.lower(m.tab.Name)
                r.paint(i == sel)
            end
        end
        empty.Visible = #matches == 0
    end

    local function refresh()
        local q = string.lower((input.Text:gsub("^%s+", ""):gsub("%s+$", "")))
        table.clear(matches)
        for ti, tab in ipairs(self.Tabs) do
            for ci, c in ipairs(tab._cards) do
                if c.kind == "card" and c.name ~= "" and not c.hidden and c.frame.Parent then
                    local score = 0
                    if q == "" then score = 1
                    elseif c.name:sub(1, #q) == q then score = 4
                    elseif string.find(c.name, q, 1, true) then score = 3
                    elseif string.find(c.desc, q, 1, true) then score = 2 end
                    if score > 0 then table.insert(matches, { tab = tab, c = c, s = score, order = ti * 10000 + ci }) end
                end
            end
        end
        table.sort(matches, function(a, b)
            if a.s ~= b.s then return a.s > b.s end
            return a.order < b.order
        end)
        sel = 1
        paint()
    end

    local function close()
        if not isOpen then return end
        isOpen = false
        tween(overlay, { BackgroundTransparency = 1 }, 0.18)
        tween(sc, { Scale = 0.95 }, 0.18)
        tween(box, { BackgroundTransparency = 1 }, 0.18)
        task.delay(0.18, function() if not isOpen then overlay.Visible = false end end)
        pcall(function() input:ReleaseFocus() end)
    end
    choose = function(i)
        local m = matches[i]
        if not m then return end
        chosen = true
        close()
        self:Reveal(m.tab, m.c)
    end
    local function open()
        if isOpen then return end
        isOpen, chosen = true, false
        overlay.Visible = true
        box.BackgroundTransparency = 0
        sc.Scale = 0.94
        tween(overlay, { BackgroundTransparency = 0.45 }, 0.2)
        tween(sc, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
        input.Text = ""
        refresh()
        task.defer(function() input:CaptureFocus() end)
    end

    input:GetPropertyChangedSignal("Text"):Connect(refresh)
    input.FocusLost:Connect(function(enter)
        if enter then
            choose(sel)
        else
            -- 行をクリックした時も先に FocusLost が来るので、少し待ってから閉じる
            task.delay(0.15, function() if isOpen and not chosen then close() end end)
        end
    end)
    overlay.MouseButton1Click:Connect(close)
    table.insert(self._conns, UserInputService.InputBegan:Connect(function(i)
        if not isOpen then return end
        local n = math.min(#matches, ROWS)
        if n == 0 then return end
        if i.KeyCode == Enum.KeyCode.Down then sel = sel % n + 1
        elseif i.KeyCode == Enum.KeyCode.Up then sel = (sel - 2) % n + 1
        else return end
        for j, r in ipairs(rows) do if r.btn.Visible then r.paint(j == sel) end end
    end))
    self._palette = { open = open, close = close }
end

function Window:OpenPalette()
    if not self._palette then self:_buildPalette() end
    self:Toggle(true)
    self._palette.open()
end

-- ========================================================================
-- ウォーターマーク: 画面の角に、名前と fps / ping / 時刻の細いカード (ドラッグで動かせる)
--   local wm = Window:CreateWatermark({ Text = "my hub", Stats = { "fps", "ping", "time" } })
--   wm:SetText("..."), wm:SetVisible(false)
-- ========================================================================
function Window:CreateWatermark(o)
    o = o or {}
    local card = new("Frame", {
        Name = "Watermark", Position = o.Position or UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(0, 30),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.06,
        Parent = self.Gui,
    })
    corner(card, 9)
    stroke(card, Theme.Stroke)
    pad(card, 8, 12, 0, 0)
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card,
    })
    local spin
    image(card, Lib.IconId or Lib.LogoId, UDim2.fromOffset(18, 18), nil, function(h)
        spin = sakuraLogo(h, 14, Theme.Accent)
        spin.Position = UDim2.fromOffset(2, 2)
        return spin
    end)
    local title = label({
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Text = o.Text or self._title.Text,
        FontFace = Fonts.Display, TextSize = 14, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2, Parent = card,
    })
    local shine = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Text), ColorSequenceKeypoint.new(0.45, Theme.Text),
            ColorSequenceKeypoint.new(0.5, Theme.Accent), ColorSequenceKeypoint.new(0.55, Theme.Text),
            ColorSequenceKeypoint.new(1, Theme.Text),
        }),
        Parent = title,
    })
    new("Frame", { Size = UDim2.fromOffset(1, 14), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, LayoutOrder = 3, Parent = card })
    local muted = string.format("#%02x%02x%02x", Theme.Muted.R * 255, Theme.Muted.G * 255, Theme.Muted.B * 255)
    local stats = label({
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Text = "", RichText = true,
        FontFace = Fonts.Medium, TextSize = 13, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 4, Parent = card,
    })

    -- ドラッグ
    local dragging, start, from
    card.InputBegan:Connect(function(i) if isClick(i) then dragging, start, from = true, mouse(), card.Position end end)
    table.insert(self._conns, UserInputService.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = mouse() - start
            card.Position = UDim2.new(from.X.Scale, from.X.Offset + d.X, from.Y.Scale, from.Y.Offset + d.Y)
        end
    end))
    table.insert(self._conns, UserInputService.InputEnded:Connect(function(i) if isClick(i) then dragging = false end end))

    local list = o.Stats or { "fps", "ping", "time" }
    local fps, ping, nextPing, nextText = 60, 0, 0, 0
    local visible = true
    table.insert(self._steps, function(dt)
        card.Visible = visible
        if not visible then return end
        local now = os.clock()
        fps = fps + (1 / math.max(dt, 1e-3) - fps) * (1 - math.exp(-3 * dt))
        if spin then spin.Rotation = (now * 25) % 360 end
        shine.Offset = Vector2.new(((now * 0.3) % 2.6) - 1.3, 0)
        if now < nextText then return end
        nextText = now + 0.25
        if now >= nextPing then
            nextPing = now + 1
            pcall(function() ping = LocalPlayer:GetNetworkPing() * 1000 end)
        end
        local parts = {}
        for _, s in ipairs(list) do
            if s == "fps" then table.insert(parts, math.floor(fps + 0.5) .. '<font size="10" color="' .. muted .. '"> fps</font>')
            elseif s == "ping" then table.insert(parts, math.floor(ping + 0.5) .. '<font size="10" color="' .. muted .. '"> ms</font>')
            elseif s == "time" then table.insert(parts, os.date("%H:%M"))
            elseif s == "user" then table.insert(parts, LocalPlayer.DisplayName)
            elseif type(s) == "function" then
                local ok, v = pcall(s)
                if ok and v ~= nil then table.insert(parts, tostring(v)) end
            end
        end
        stats.Text = table.concat(parts, '<font color="' .. muted .. '">  ·  </font>')
    end)
    local h = {}
    function h:SetText(t) title.Text = t end
    function h:SetVisible(v) visible = v ~= false end
    function h:Destroy() visible = false card:Destroy() end
    return h
end

-- ========================================================================
-- 便利な関数
-- ========================================================================
function Window:SelectTab(name)
    for _, t in ipairs(self.Tabs) do
        if t.Name == name or t == name then t:Select() return t end
    end
end

function Lib:GetFlag(flag)
    local el = Lib.Flags[flag]
    return el and el.Get and el:Get()
end

function Lib:SetFlag(flag, v, skipCallback)
    local el = Lib.Flags[flag]
    if el and el.Set then el:Set(v, skipCallback) return true end
    return false
end

-- フラグの変更を受け取る (要素の OnChanged と同じ)
function Lib:OnFlagChanged(flag, fn)
    local el = Lib.Flags[flag]
    if el and el.OnChanged then return el:OnChanged(fn) end
end

-- ========================================================================
-- Discord
--   CreateWindow({ Discord = { Enabled = true, Invite = "abcd123", RememberJoins = true,
--                              Title = "join us", Text = "updates and keys" } })
--   開き終わったら参加のお誘いを出す。Join で Discord アプリに招待を開き (アプリが起動していれば)、リンクもコピーする。
--   RememberJoins = true なら、一度 Join したら次からは出さない
--   Aozora:JoinDiscord("abcd123") でいつでも呼べる
-- ========================================================================
local httpRequest = (type(syn) == "table" and syn.request) or (type(http) == "table" and http.request) or http_request or request

local function inviteCode(invite)
    local code = tostring(invite or "")
    code = code:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^https?://", ""):gsub("^www%.", "")
    code = code:gsub("^discord%.gg/", ""):gsub("^discord%.com/invite/", ""):gsub("^discordapp%.com/invite/", "")
    return code
end

function Lib:JoinDiscord(invite)
    local code = inviteCode(invite)
    if code == "" then return false end
    local link = "https://discord.gg/" .. code
    if type(setclipboard) == "function" then pcall(setclipboard, link) end
    if type(httpRequest) == "function" then
        -- Discord アプリのローカル RPC に招待を開いてもらう (アプリが無ければ何も起きず、コピーだけ残る)
        task.spawn(pcall, httpRequest, {
            Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
            Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
            Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
            Timeout = 2,
        })
    end
    return true, link
end

local function folderOf(self)
    local c = type(self._config) == "table" and self._config or {}
    return c.FolderName or "Aozora"
end

local function ensureFolder(folder)
    if type(isfolder) == "function" and type(makefolder) == "function" then
        local ok, exists = pcall(isfolder, folder)
        if ok and not exists then pcall(makefolder, folder) end
    end
end

-- Discord の自動参加 (Rofy と同じやり方)
--   読み込んだらすぐ、固定のサーバーの招待をコピーして、PC で起動している Discord アプリに招待の画面を開いてもらう。
--   返事は待たない (アプリが無ければ何も起きず、コピーだけ残る)。参加は本人がアプリで「参加」を押す
--   (アカウントのトークンを使って勝手に参加させることはしない)
function Window:_discordAutoJoin(d)
    local code = inviteCode(d.Invite)
    if code == "" then return end
    Lib:JoinDiscord(code)
end

function Window:_discordPrompt(d)
    local code = inviteCode(d.Invite)
    if code == "" then return end
    local mark = folderOf(self) .. "/discord_" .. code:gsub("[^%w]", "") .. ".txt"
    if d.RememberJoins ~= false and type(isfile) == "function" then
        local ok, exists = pcall(isfile, mark)
        if ok and exists then return end
    end
    -- 参加しても、断っても (Later / 外を押して閉じる)、次からは出さない。
    -- 断った人にだけまた出したい時は RememberDecline = false
    local function remember(how)
        if d.RememberJoins == false or (how == "declined" and d.RememberDecline == false) then return end
        if type(writefile) ~= "function" then return end
        ensureFolder(folderOf(self))
        pcall(writefile, mark, how)
    end
    self:Dialog({
        Title = d.Title or "join our discord",
        Content = d.Text or ("discord.gg/" .. code),
        OnCancel = function() remember("declined") end,
        Buttons = {
            { Title = d.LaterText or "Later", Callback = function() remember("declined") end },
            { Title = d.JoinText or "Join", Variant = "Primary", Callback = function()
                Lib:JoinDiscord(code)
                self:Notify({ Title = "discord", Content = "discord.gg/" .. code .. " copied", Type = "Success", Duration = 3 })
                remember("joined")
            end },
        },
    })
end

-- ========================================================================
-- キーシステム
--   CreateWindow({ KeySystem = true, KeySettings = {
--       Title = "My Hub", Subtitle = "key system", Note = "get the key from our discord",
--       Key = { "hello", "https://pastebin.com/raw/xxxx" },  -- 文字列、または 1 行 1 キーの raw の URL
--       GrabKeyFromSite = false,   -- true なら Key の中身をすべて URL として読む
--       SaveKey = true, FileName = "Key",                    -- 通ったキーを保存し、次回は聞かない (キーが変わったらまた聞く)
--       CaseSensitive = true, Masked = false,                -- 大文字小文字を区別 / 入力を ● で隠す
--       KeyLink = "https://...",                             -- Get key ボタンでコピーするリンク
--                                                            -- 関数なら押した時に呼んで、返った URL をコピー (return url, 失敗の理由)
--       Discord = "abcd123",                                 -- Discord ボタン (省略すると Window の Discord.Invite)
--       Links = { { Name = "website", Url = "https://..." } }, -- 下に並ぶリンク (押すとコピー)
--       MaxAttempts = 5, Cooldown = 10,                      -- 間違えすぎたら少し待たせる
--       Validate = function(key) return true end,            -- 自前の判定 (API など)。nil を返すと Key で判定
--                                                            -- return false, "理由" で、その理由を入力の下に出す
--       Placeholder / NoteTitle / GetKeyText / EmptyText / WrongText / SuccessText / Footer   (表示する文字)
--       Links の各項目には Icon = "link" / "external" / "star" などアイコンの名前も書ける
--       Logo = 画像 ID, Blur = true, AllowClose = true,
--       OnSuccess = function(key) end, OnFail = function(key, tries) end,
--   } })
--   正しいキーが入るまで CreateWindow は止まる。閉じると error で止まる
--   ウィンドウを作らずにキーの画面だけ出すなら Aozora:KeySystem({ ...KeySettings と同じ... })
-- ========================================================================
function Window:_keySystem(o)
    local ks = type(o.KeySettings) == "table" and o.KeySettings or {}
    local folder = folderOf(self)
    local keyPath = folder .. "/" .. tostring(ks.FileName or "Key"):gsub("[^%w%-_ ]", "") .. ".key"
    local caseSensitive = ks.CaseSensitive ~= false
    local function norm(s)
        s = tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if not caseSensitive then s = s:lower() end
        return s
    end

    -- 正しいキーの一覧 (URL は中身を読んで 1 行 1 キー)
    local keys, ready = {}, false
    local function loadKeys()
        local list = ks.Key
        if type(list) ~= "table" then list = { list } end
        for _, k in ipairs(list) do
            if type(k) == "string" and k ~= "" then
                if ks.GrabKeyFromSite or k:match("^https?://") then
                    local ok, src = pcall(function() return game:HttpGet(k) end)
                    if ok and type(src) == "string" then
                        for line in src:gmatch("[^\r\n]+") do
                            local v = norm(line)
                            if v ~= "" then keys[v] = true end
                        end
                    else
                        warn("[Aozora] could not fetch keys: " .. k)
                    end
                else
                    keys[norm(k)] = true
                end
            end
        end
        ready = true
    end
    -- 通ったか と、通らなかった理由 (Validate が 2 つ目に返した文字)
    local function check(input)
        if norm(input) == "" then return false end
        if type(ks.Validate) == "function" then
            local ok, r, why = pcall(ks.Validate, input)
            if ok and r ~= nil then return r == true, type(why) == "string" and why or nil end
        end
        return keys[norm(input)] == true
    end

    -- 保存したキーがまだ通るなら、聞かずに進む (通らなければ、その理由を出して聞く)
    local savedWhy
    if ks.SaveKey ~= false and type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, keyPath)
        if ok and exists then
            local okRead, saved = pcall(readfile, keyPath)
            if okRead and saved then
                loadKeys()
                local pass, why = check(saved)
                if pass then
                    safeCall(ks.OnSuccess, norm(saved))
                    return true
                end
                savedWhy = why
            end
        end
    end

    -- ---- 画面 ----
    local W = 440
    local done, passed = false, false
    local dim = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(3, 4, 8), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, Modal = true, ZIndex = 300, Parent = self.Gui,
    })
    local blur
    if ks.Blur ~= false then
        blur = new("BlurEffect", { Name = "AozoraKeyBlur", Size = 0, Parent = game:GetService("Lighting") })
    end

    local holder = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W - 30, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 301, Parent = dim,
    })
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 1, ZIndex = 302, Parent = holder,
    })
    corner(card, 22)
    local cardStroke = stroke(card, Color3.new(1, 1, 1), 1)
    local cardScale = new("UIScale", { Scale = 0.9, Parent = holder })
    pad(card, 20, 20, 18, 16)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14), Parent = card })

    -- 行ごとに、上から少しずつずらして出す (fadeTree で中の部品の透明度を動かす。CanvasGroup だと文字がにじむ)
    local rows = {}
    local function row(order, height)
        local g = new("Frame", {
            Size = UDim2.new(1, 0, 0, height or 0), AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 303, Parent = card,
        })
        table.insert(rows, g)
        return g
    end

    -- 見出し
    local head = row(1, 40)
    local logo = image(head, Lib.LogoId, UDim2.fromOffset(36, 36), UDim2.fromOffset(0, 2), function(h) -- 固定のロゴ
        local f = sakuraLogo(h, 26, Theme.Accent)
        f.Position = UDim2.fromOffset(5, 5)
        return f
    end)
    logo.ZIndex = 304
    local textX = 48
    label({
        Position = UDim2.fromOffset(textX, 1), Size = UDim2.new(1, -textX - 70, 0, 22), Text = ks.Title or o.Name or "Aozora",
        FontFace = Fonts.Display, TextSize = 19, ZIndex = 304, Parent = head,
    })
    label({
        Position = UDim2.fromOffset(textX, 22), Size = UDim2.new(1, -textX - 70, 0, 16), Text = ks.Subtitle or "key system",
        FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Muted, ZIndex = 304, Parent = head,
    })
    local tools = new("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(0, 30),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 304, Parent = head,
    })
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tools })
    local function toolButton(name, order, fn)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Theme.Surface2, BackgroundTransparency = 1, Text = "",
            AutoButtonColor = false, LayoutOrder = order, ZIndex = 305, Parent = tools,
        })
        corner(b, 8)
        local ic = icon(b, name, 15, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 306 })
        local bs = new("UIScale", { Parent = b })
        b.MouseEnter:Connect(function() tween(b, { BackgroundTransparency = 0 }, 0.2) iconTween(ic, BRAND_COLOR[name] or Theme.Text, nil, 0.2) end)
        b.MouseLeave:Connect(function() tween(b, { BackgroundTransparency = 1 }, 0.3) tween(bs, { Scale = 1 }, 0.3) iconTween(ic, Theme.Muted, nil, 0.3) end)
        b.MouseButton1Down:Connect(function() tween(bs, { Scale = 0.88 }, 0.1) end)
        b.MouseButton1Up:Connect(function() tween(bs, { Scale = 1 }, 0.4, Enum.EasingStyle.Back) end)
        b.MouseButton1Click:Connect(fn)
        return b
    end

    -- 説明
    if ks.Note and ks.Note ~= "" then
        local note = row(2)
        label({
            Size = UDim2.new(1, 0, 0, 14), Text = string.upper(ks.NoteTitle or "note"), FontFace = Fonts.Bold, TextSize = 10,
            TextColor3 = Theme.Muted, TextTransparency = 0.3, ZIndex = 304, Parent = note,
        })
        label({
            Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = ks.Note,
            FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None, ZIndex = 304, Parent = note,
        })
    end

    -- 入力: 左に鍵、右に (見せる) と送るボタン
    local inputRow = row(3, 66)
    local field = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Theme.Surface, ZIndex = 304, Parent = inputRow })
    corner(field, 14)
    local fieldStroke = stroke(field, Theme.Stroke)
    local keyIcon = icon(field, "key", 16, Theme.Muted, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), ZIndex = 305 })
    local masked = ks.Masked == true
    local rightPad = masked and 86 or 52
    local leftPad = hasIcon("key") and 40 or 16
    local box = new("TextBox", {
        Position = UDim2.fromOffset(leftPad, 0), Size = UDim2.new(1, -leftPad - rightPad, 1, 0), BackgroundTransparency = 1, Text = "",
        PlaceholderText = ks.Placeholder or "key", PlaceholderColor3 = Theme.Muted, ClearTextOnFocus = false,
        FontFace = Fonts.Medium, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 305, Parent = field,
    })
    local dots
    local send = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.6, Text = "", AutoButtonColor = false, ZIndex = 305, Parent = field,
    })
    corner(send, UDim.new(1, 0))
    local sendScale = new("UIScale", { Parent = send })
    local sendIcon = icon(send, "arrow_right", 16, Theme.AccentDark, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 306,
    })
    if masked then
        dots = label({
            Position = box.Position, Size = box.Size, Text = "", FontFace = Fonts.Bold, TextSize = 13,
            TextColor3 = Theme.Text, ZIndex = 306, Parent = field,
        })
        local eye = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 305, Parent = field,
        })
        local eyeIcon = icon(eye, "eye", 16, Theme.Muted, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 306 })
        local function paintMask()
            box.TextTransparency = masked and 1 or 0
            dots.Visible = masked
            dots.Text = string.rep("•", #box.Text)
            iconSet(eyeIcon, masked and "eye" or "eye_off")
        end
        eye.MouseEnter:Connect(function() iconTween(eyeIcon, Theme.Text, nil, 0.15) end)
        eye.MouseLeave:Connect(function() iconTween(eyeIcon, Theme.Muted, nil, 0.2) end)
        eye.MouseButton1Click:Connect(function() masked = not masked paintMask() end)
        box:GetPropertyChangedSignal("Text"):Connect(paintMask)
        paintMask()
    end

    -- 入力の下: 状態 (左) と 残り回数 (右)
    local status = label({
        Position = UDim2.fromOffset(2, 50), Size = UDim2.new(1, -90, 0, 16), Text = "", FontFace = Fonts.Regular,
        TextSize = 12, TextColor3 = Theme.Muted, ZIndex = 304, Parent = inputRow,
    })
    local triesLabel = label({
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 50), Size = UDim2.fromOffset(90, 16), Text = "",
        FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Muted, TextTransparency = 0.3,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 304, Parent = inputRow,
    })
    local function say(text, color)
        if status.Text == (text or "") then
            tween(status, { TextColor3 = color or Theme.Muted }, 0.2)
            return
        end
        status.Text = text or ""
        status.TextColor3 = color or Theme.Muted
        status.TextTransparency = 1
        status.Position = UDim2.fromOffset(2, 54)
        tween(status, { TextTransparency = 0, Position = UDim2.fromOffset(2, 50) }, 0.35)
    end

    -- 入力があると送るボタンが濃くなって少し跳ねる
    local armed = false
    local function arm()
        local on = #box.Text > 0
        if on == armed then return end
        armed = on
        tween(send, { BackgroundTransparency = on and 0 or 0.6 }, 0.25)
        if on then
            sendScale.Scale = 0.86
            tween(sendScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
        end
    end
    box:GetPropertyChangedSignal("Text"):Connect(arm)
    box.Focused:Connect(function()
        tween(fieldStroke, { Color = Theme.Accent }, 0.25)
        tween(field, { BackgroundColor3 = Theme.Surface2 }, 0.25)
        iconTween(keyIcon, Theme.Accent, nil, 0.25)
    end)
    box.FocusLost:Connect(function()
        tween(fieldStroke, { Color = Theme.Stroke }, 0.3)
        tween(field, { BackgroundColor3 = Theme.Surface }, 0.3)
        iconTween(keyIcon, Theme.Muted, nil, 0.3)
    end)

    local function copy(text, what)
        if type(setclipboard) == "function" and pcall(setclipboard, text) then
            say((what or "link") .. " copied", Theme.Success)
        else
            say(text)
        end
    end

    -- 下のリンク: get key / 任意のリンク (押すとコピー)
    local linkList = {}
    if ks.KeyLink or ks.GetKeyLink then
        table.insert(linkList, { Name = ks.GetKeyText or "get key", Url = ks.KeyLink or ks.GetKeyLink, Icon = "key", Callback = ks.OnGetKey, Primary = true })
    end
    for _, l in ipairs(type(ks.Links) == "table" and ks.Links or {}) do
        -- アイコンを書かなければ URL から選ぶ (youtube.com → YouTube のロゴ など)
        local brand = brandOf(l.Url)
        table.insert(linkList, { Name = l.Name, Url = l.Url, Icon = l.Icon or brand or "link", Brand = brand, Callback = l.Callback })
    end
    if #linkList > 0 then
        local links = row(4, 28)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = links })
        for i, l in ipairs(linkList) do
            local pill = new("TextButton", {
                Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Text = "",
                BackgroundColor3 = l.Primary and Theme.Accent or Theme.Surface2, BackgroundTransparency = l.Primary and 0.85 or 0,
                AutoButtonColor = false, ZIndex = 304, Parent = links,
            })
            corner(pill, UDim.new(1, 0))
            local ps = stroke(pill, l.Primary and Theme.Accent or Theme.Stroke, l.Primary and 0.6 or 0)
            pad(pill, 10, 12, 0, 0)
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = pill,
            })
            local color = l.Primary and Theme.Accent or Theme.Muted
            local ic = icon(pill, l.Icon, 13, color, { LayoutOrder = 1, ZIndex = 305 })
            local tx = label({
                Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Text = string.lower(l.Name or "link"),
                FontFace = Fonts.Medium, TextSize = 12, TextColor3 = color, TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 2, ZIndex = 305, Parent = pill,
            })
            -- 乗せるとロゴがその色になる (YouTube なら赤)
            local hot = BRAND_COLOR[l.Brand or l.Icon] or Theme.Text
            local pillScale = new("UIScale", { Parent = pill })
            pill.MouseEnter:Connect(function()
                tween(ps, { Color = BRAND_COLOR[l.Brand or l.Icon] or Theme.Accent, Transparency = 0.3 }, 0.2)
                tween(pill, { BackgroundColor3 = Theme.Surface3 }, 0.2)
                iconTween(ic, hot, nil, 0.2)
                tween(tx, { TextColor3 = Theme.Text }, 0.2)
            end)
            pill.MouseLeave:Connect(function()
                tween(ps, { Color = l.Primary and Theme.Accent or Theme.Stroke, Transparency = l.Primary and 0.6 or 0 }, 0.3)
                tween(pill, { BackgroundColor3 = l.Primary and Theme.Accent or Theme.Surface2 }, 0.3)
                tween(pillScale, { Scale = 1 }, 0.3)
                iconTween(ic, color, nil, 0.3)
                tween(tx, { TextColor3 = color }, 0.3)
            end)
            pill.MouseButton1Down:Connect(function() tween(pillScale, { Scale = 0.94 }, 0.1) end)
            pill.MouseButton1Up:Connect(function() tween(pillScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back) end)
            pill.MouseButton1Click:Connect(function()
                local url = l.Url
                -- Url が関数なら押した時に取りに行く (KeyForge の getKeyUrl など)
                if type(url) == "function" then
                    if l._busy then return end
                    l._busy = true
                    say("loading")
                    local ok, u, why = pcall(url)
                    l._busy = false
                    if not ok or type(u) ~= "string" or u == "" then
                        say(tostring(ok and why or "could not get the link"), Theme.Error)
                        return
                    end
                    url = u
                end
                if url then copy(url, string.lower(l.Name or "link")) end
                safeCall(l.Callback)
            end)
        end
    end

    if ks.Footer then
        local foot = row(5, 14)
        label({
            Size = UDim2.fromScale(1, 1), Text = ks.Footer, FontFace = Fonts.Regular, TextSize = 11, TextColor3 = Theme.Muted,
            TextTransparency = 0.45, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 304, Parent = foot,
        })
    end

    -- 右上: discord / 閉じる
    local invite = ks.Discord ~= false and DISCORD_INVITE or nil -- 固定のサーバー (Discord = false で出さない)
    if invite then
        toolButton("discord", 1, function()
            Lib:JoinDiscord(invite)
            say("invite copied", Theme.Success)
        end)
    end
    if ks.AllowClose ~= false then
        toolButton("close", 2, function() done, passed = true, false end)
    end

    -- ---- 動き ----
    local tries, lockUntil, busy = 0, 0, false
    local max = tonumber(ks.MaxAttempts)
    local function paintTries()
        triesLabel.Text = (max and tries > 0) and string.format("%d left", math.max(max - tries, 0)) or ""
    end

    -- 間違えた時: 少し縮んで左右に弾み、元の大きさへ戻る
    local function shake()
        task.spawn(function()
            tween(holder, { Size = UDim2.fromOffset(W - 24, 0) }, 0.5)
            local base = UDim2.fromScale(0.5, 0.5)
            for _, dx in ipairs({ -12, 10, -6, 3 }) do
                tween(holder, { Position = base + UDim2.fromOffset(dx, 0) }, 0.07, Enum.EasingStyle.Sine)
                task.wait(0.07)
            end
            tween(holder, { Position = base }, 0.4)
            tween(holder, { Size = UDim2.fromOffset(W, 0) }, 0.6)
        end)
    end

    local spin
    local function setBusy(on)
        busy = on
        if on then
            spin = task.spawn(function()
                while busy do
                    tween(sendIcon, { Rotation = sendIcon.Rotation + 180 }, 0.45, Enum.EasingStyle.Sine)
                    task.wait(0.45)
                end
            end)
        else
            tween(sendIcon, { Rotation = 0 }, 0.3)
        end
    end

    local function submit()
        if busy or done or os.clock() < lockUntil then return end
        if not ready then
            say("loading")
            return
        end
        local input = box.Text
        if norm(input) == "" then
            say(ks.EmptyText or "enter a key")
            shake()
            return
        end
        setBusy(true)
        say("checking")
        local ok, why = check(input)
        setBusy(false)
        if ok then
            -- 送るボタンがチェックに変わって、入力の縁が光る
            iconSet(sendIcon, "check")
            tween(send, { BackgroundColor3 = Theme.Success }, 0.3)
            sendScale.Scale = 0.85
            tween(sendScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
            tween(fieldStroke, { Color = Theme.Success }, 0.3)
            say(ks.SuccessText or "welcome", Theme.Success)
            if ks.SaveKey ~= false and type(writefile) == "function" then
                ensureFolder(folder)
                pcall(writefile, keyPath, norm(input))
            end
            safeCall(ks.OnSuccess, norm(input))
            task.wait(0.55)
            done, passed = true, true
            return
        end
        tries = tries + 1
        paintTries()
        shake()
        tween(fieldStroke, { Color = Theme.Error }, 0.2)
        task.delay(0.7, function() if not done then tween(fieldStroke, { Color = Theme.Stroke }, 0.5) end end)
        box.Text = ""
        safeCall(ks.OnFail, input, tries)
        if max and tries >= max then
            tries = 0
            local wait = tonumber(ks.Cooldown) or 10
            lockUntil = os.clock() + wait
            tween(send, { BackgroundTransparency = 0.8 }, 0.25)
            task.spawn(function()
                while not done and os.clock() < lockUntil do
                    say(string.format("try again in %ds", math.ceil(lockUntil - os.clock())), Theme.Warning)
                    task.wait(0.25)
                end
                if not done then
                    paintTries()
                    say("")
                    armed = false
                    arm()
                end
            end)
        else
            say(why or ks.WrongText or "invalid key", Theme.Error)
        end
    end
    send.MouseButton1Click:Connect(submit)
    send.MouseButton1Down:Connect(function() tween(sendScale, { Scale = 0.9 }, 0.1) end)
    send.MouseButton1Up:Connect(function() tween(sendScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back) end)
    box.FocusLost:Connect(function(enter) if enter then submit() end end)

    -- 開く: 背景が暗くなり、カードが少し広がりながら出て、行が上から順に現れる
    tween(dim, { BackgroundTransparency = 0.45 }, 0.6)
    if blur then tween(blur, { Size = 16 }, 0.6) end
    tween(card, { BackgroundTransparency = 0 }, 0.5)
    tween(cardStroke, { Transparency = 0.9 }, 0.5)
    tween(holder, { Size = UDim2.fromOffset(W, 0) }, 0.7)
    tween(cardScale, { Scale = 1 }, 0.6, Enum.EasingStyle.Back)
    for _, g in ipairs(rows) do fadeTree(g, 0, 0) end
    task.spawn(function()
        for _, g in ipairs(rows) do
            if done then break end
            fadeTree(g, 1, 0.5)
            task.wait(0.06)
        end
    end)

    -- 鍵を読み込む (URL の時は少し時間がかかる)
    task.spawn(function()
        if ready then
            if savedWhy then say(savedWhy, Theme.Error) end
            return
        end
        say("loading")
        loadKeys()
        if not done and status.Text == "loading" then say("") end
    end)

    local loop = RunService.RenderStepped:Connect(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)
    task.delay(0.35, function() if not done then pcall(function() box:CaptureFocus() end) end end)

    while not done and not self._destroyed do task.wait() end
    loop:Disconnect()

    -- 閉じる: 行を下から順に消して、カードが縮みながら消える
    for i = #rows, 1, -1 do
        fadeTree(rows[i], 0, 0.3)
        task.wait(0.03)
    end
    tween(holder, { Size = UDim2.fromOffset(W - 40, 0) }, 0.5)
    tween(cardScale, { Scale = passed and 1.04 or 0.92 }, 0.45)
    tween(card, { BackgroundTransparency = 1 }, 0.4)
    tween(cardStroke, { Transparency = 1 }, 0.4)
    tween(dim, { BackgroundTransparency = 1 }, 0.5)
    if blur then tween(blur, { Size = 0 }, 0.5) end
    task.delay(0.55, function()
        dim:Destroy()
        if blur then blur:Destroy() end
    end)
    task.wait(passed and 0.25 or 0.5)
    return passed
end

-- キーの画面だけを出す (ウィンドウは作らない)。通れば true、閉じれば false を返すまで止まる
--   local ok = Aozora:KeySystem({ Title = "My Hub", Validate = function(key) ... end, FolderName = "MyHub", ... })
--   書ける物は KeySettings と同じ + Theme / FolderName (保存したキーの置き場所) / Parent
--   ローダーで先にキーを聞いて、通ってから本体を読む時に使う (KeyForge などの外のキーシステム)
function Lib:KeySystem(ks)
    ks = type(ks) == "table" and ks or {}
    if ks.Theme ~= nil then Lib:SetTheme(ks.Theme) end
    setupIcons(ks)
    local gui = new("ScreenGui", {
        Name = "AozoraKey", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 110,
    })
    guiParent(gui, ks.Parent)
    local host = setmetatable({ Gui = gui, _config = { FolderName = ks.FolderName }, _destroyed = false }, Window)
    local ok, passed = pcall(Window._keySystem, host, { Name = ks.Title or ks.Name, KeySettings = ks })
    -- 閉じる動きが終わってから消す
    task.delay(0.6, function() pcall(gui.Destroy, gui) end)
    if not ok then
        warn("[Aozora] key system: " .. tostring(passed))
        return false
    end
    return passed == true
end

function Window:Dialog(o)
    o = opts(o)
    local buttons = o.Buttons or {}
    return self:Confirm({
        Title = o.Name, Content = o.Content, _buttons = buttons, OnCancel = o.OnCancel,
        Icon = o.Icon, IconColor = o.IconColor,
    })
end

function Window:ListConfigs()
    local list = {}
    if type(listfiles) ~= "function" then return list end
    local c = type(self._config) == "table" and self._config or {}
    local folder = c.FolderName or "Aozora"
    local ok, files = pcall(listfiles, folder)
    if not ok then return list end
    for _, p in ipairs(files) do
        local n = tostring(p):match("([^/\\]+)%.json$")
        if n then table.insert(list, n) end
    end
    table.sort(list)
    return list
end

function Window:DeleteConfig(name)
    if type(delfile) ~= "function" then return false, "delfile unavailable" end
    local _, path = (function(s, n)
        local c = type(s._config) == "table" and s._config or {}
        local folder = c.FolderName or "Aozora"
        n = tostring(n or c.FileName or "default"):gsub("[^%w%-_ ]", "")
        return folder, folder .. "/" .. n .. ".json"
    end)(self, name)
    return pcall(delfile, path)
end

-- 設定の管理: 名前の入力・保存済み一覧・保存/読込/削除・オートセーブ
function Tab:CreateConfigManager(o)
    o = opts(o)
    local w = self.Window
    local prevStyle = self._iconStyle
    self._iconStyle = o.IconStyle or "plain"
    self:CreateSection({ Name = o.Name or "configs", Icon = "folder" })
    local nameBox = self:CreateInput({ Name = "Config name", Icon = "file-text", IconColor = IOS.gray, PlaceholderText = "default" })
    local list = self:CreateDropdown({ Name = "Saved", Icon = "folder-open", IconColor = IOS.blue, Options = w:ListConfigs(), Placeholder = "none",
        Callback = function(v) if v then nameBox:Set(v, true) end end })
    local function current()
        local n = nameBox:Get()
        return (n ~= "" and n) or nil
    end
    local function refresh() list:Refresh(w:ListConfigs(), true) end
    self:CreateButton({ Name = "Save", Icon = "save", IconColor = IOS.green, Callback = function()
        local ok = w:SaveConfig(current())
        w:Notify({ Title = ok and "Saved" or "Save failed", Content = current() or "default", Type = ok and "Success" or "Error", Duration = 2 })
        refresh()
    end })
    self:CreateButton({ Name = "Load", Icon = "download", IconColor = IOS.blue, Callback = function()
        local ok, err = w:LoadConfig(current())
        w:Notify({ Title = ok and "Loaded" or "Load failed", Content = ok and (current() or "default") or tostring(err), Type = ok and "Success" or "Warning", Duration = 2 })
    end })
    self:CreateButton({ Name = "Delete", Icon = "trash-2", IconColor = IOS.red, Callback = function()
        local n = current()
        if not n then return end
        w:Confirm({ Title = "Delete " .. n .. "?", Content = "this can't be undone", Icon = "trash-2", IconColor = IOS.red,
            ConfirmText = "Delete", Danger = true, Callback = function()
            w:DeleteConfig(n)
            refresh()
        end })
    end })
    self:CreateToggle({ Name = "Auto save", Icon = "refresh-cw", IconColor = IOS.orange, Desc = "変更するたびに自動で保存", CurrentValue = w.AutoSave,
        Callback = function(v) w:SetAutoSave(v) end })
    self._iconStyle = prevStyle
    local h = {}
    function h:Refresh() refresh() end
    return h
end

function Window:ResetLayout()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    self._sizeTarget = self._defaultSize
    self._posTarget = vp / 2
end

-- UI 自体の設定 (色以外)。すべて設定ファイルに保存される
--   Tab:CreateUISettings()                 -- そのタブに並べる
--   Tab:CreateUISettings({ Groupbox = true })  -- 2 列のグループボックスに分けて並べる
function Tab:CreateUISettings(o)
    o = o or {}
    local w = self.Window
    local prefix = o.FlagPrefix or "UI_"
    local A, B = self, self
    if o.Groupbox then
        A = self:CreateGroupbox({ Name = "interface", Side = "Left", Icon = "palette" })
        B = self:CreateGroupbox({ Name = "behaviour", Side = "Right", Icon = "sliders-horizontal" })
    else
        self:CreateSection(o.Name or "interface")
    end
    local animScale = { slow = 1.6, normal = 1, fast = 0.6, off = 0 }
    -- 設定の行は色の四角を使わず、灰色の線画だけにして静かに見せる (IconStyle で変えられる)
    local prevStyle = { A._iconStyle, B._iconStyle }
    A._iconStyle = o.IconStyle or "plain"
    B._iconStyle = o.IconStyle or "plain"

    A:CreateKeybind({
        Name = "Menu key", Icon = "keyboard", IconColor = IOS.gray, CurrentKeybind = w.Keybind, Flag = prefix .. "Key", ShowInList = false,
        OnChanged = function(k) if k then w:SetKeybind(k) end end,
    })
    A:CreateSlider({
        Name = "UI scale", Icon = "scaling", IconColor = IOS.blue, Range = { 0.7, 1.3 }, Increment = 0.05, Suffix = "x", CurrentValue = w.UserScale or 1,
        Flag = prefix .. "Scale", Callback = function(v) w.UserScale = v end,
    })
    A:CreateSlider({
        Name = "Opacity", Icon = "droplet", IconColor = IOS.teal, Range = { 0.6, 1 }, Increment = 0.05, CurrentValue = w.Opacity or 1,
        Flag = prefix .. "Opacity", Callback = function(v) w.Opacity = v end,
    })
    A:CreateToggle({
        Name = "Background blur", Icon = "aperture", IconColor = IOS.indigo, Tooltip = "メニューを開いている間だけ背景をぼかす", CurrentValue = w.Blur == true,
        Flag = prefix .. "Blur", Callback = function(v) w.Blur = v end,
    })
    A:CreateToggle({
        Name = "Sidebar petals", Icon = "flower-2", IconColor = IOS.pink, CurrentValue = w.ShowPetals == true, Flag = prefix .. "Petals",
        Callback = function(v) w.ShowPetals = v end,
    })

    if not o.Groupbox then self:CreateSection("behaviour") end
    B:CreateDropdown({
        Name = "Animations", Icon = "zap", IconColor = IOS.orange, Options = { "slow", "normal", "fast", "off" }, CurrentOption = "normal", AllowNone = false,
        Flag = prefix .. "Anim", Callback = function(v) Lib.AnimScale = animScale[v] or 1 end,
    })
    B:CreateDropdown({
        Name = "Notifications", Icon = "bell", IconColor = IOS.red, Options = Lib.NotifyCorners, CurrentOption = w.NotifyCorner or "Top",
        AllowNone = false, Flag = prefix .. "Notify", Callback = function(v) if v then w:SetNotifyCorner(v) end end,
    })
    B:CreateToggle({
        Name = "Tooltips", Icon = "message-square", IconColor = IOS.green, CurrentValue = Lib.Tooltips, Flag = prefix .. "Tooltips",
        Callback = function(v) Lib.Tooltips = v end,
    })
    B:CreateToggle({
        Name = "Keep on screen", Icon = "maximize", IconColor = IOS.purple, CurrentValue = w.KeepOnScreen, Flag = prefix .. "Clamp",
        Callback = function(v) w.KeepOnScreen = v end,
    })
    B:CreateButton({ Name = "Reset window", Icon = "rotate-ccw", IconColor = IOS.gray, Tooltip = "位置と大きさを最初に戻す", Callback = function() w:ResetLayout() end })
    B:CreateButton({ Name = "Test notification", Icon = "bell-ring", IconColor = IOS.red, Callback = function()
        w:Notify({ Title = "test", Content = "this is a notification", Duration = 3 })
    end })
    A._iconStyle, B._iconStyle = prevStyle[1], prevStyle[2]
end

-- ========================================================================
-- Notify / Confirm
-- ========================================================================
-- 種類の色 (テーマを変えても追従するよう、毎回 Theme から読む)
local function typeColor(kind)
    if kind == "Success" or kind == "Warning" or kind == "Error" then return Theme[kind] end
    return Theme.Accent
end

-- 通知の位置 (UI 設定): Top (iOS のように上の真ん中から落ちてくる) / BottomRight / TopRight / BottomLeft / TopLeft
local CORNERS = {
    Top = { anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 14), top = true, side = 0 },
    BottomRight = { anchor = Vector2.new(1, 1), pos = UDim2.new(1, -18, 1, -18), top = false, side = 1 },
    TopRight = { anchor = Vector2.new(1, 0), pos = UDim2.new(1, -18, 0, 18), top = true, side = 1 },
    BottomLeft = { anchor = Vector2.new(0, 1), pos = UDim2.new(0, 18, 1, -18), top = false, side = -1 },
    TopLeft = { anchor = Vector2.new(0, 0), pos = UDim2.new(0, 18, 0, 18), top = true, side = -1 },
}
Lib.NotifyCorners = { "Top", "BottomRight", "TopRight", "BottomLeft", "TopLeft" }
local DEFAULT_CORNER = "Top"

function Window:SetNotifyCorner(name)
    local c = CORNERS[name] or CORNERS[DEFAULT_CORNER]
    self.NotifyCorner = CORNERS[name] and name or DEFAULT_CORNER
    self._toastHolder.AnchorPoint = c.anchor
    self._toastHolder.Position = c.pos
    self:_layoutToasts()
end

-- 通知が来たり消えたりしたら並べ直す。新しく出た通知はバネで落ちてくる
function Window:_layoutToasts()
    local c = CORNERS[self.NotifyCorner or DEFAULT_CORNER]
    local y = 0
    for i = #self._toasts, 1, -1 do
        local t = self._toasts[i]
        t.frame.AnchorPoint = c.top and Vector2.new(0, 0) or Vector2.new(0, 1)
        local x, yy = 0, y
        if t.dismissed then
            if c.side == 0 then yy = -t.height - 30 else x = 360 * c.side end
        end
        local pos = c.top and UDim2.new(0, x, 0, yy) or UDim2.new(0, x, 1, -yy)
        local spring = not t.placed and not t.dismissed
        t.placed = true
        tween(t.frame, { Position = pos }, spring and 0.6 or 0.45, spring and Enum.EasingStyle.Back or nil)
        if not t.dismissed then y = y + t.height + 8 end
    end
end

function Window:Notify(o)
    o = opts(o)
    local color = typeColor(o.Type)
    local width = 320
    local body = o.Content or ""
    local bodyH = body ~= "" and TextService:GetTextSize(body, 13, Enum.Font.Gotham, Vector2.new(width - 70, 400)).Y or 0
    local actions = type(o.Actions) == "table" and o.Actions or nil
    local height = 52 + (body ~= "" and bodyH + 2 or 0) + (actions and 34 or 0)

    -- iOS の通知バナー: 角の丸いすりガラスの板。左に色の付いた四角いアイコン、右上に「now」
    local corner0 = CORNERS[self.NotifyCorner or DEFAULT_CORNER]
    local startPos
    if corner0.side == 0 then
        startPos = UDim2.new(0, 0, 0, -height - 30)
    else
        startPos = corner0.top and UDim2.new(0, 360 * corner0.side, 0, 0) or UDim2.new(0, 360 * corner0.side, 1, 0)
    end
    local frame = new("Frame", {
        AnchorPoint = corner0.top and Vector2.new(0, 0) or Vector2.new(0, 1), Position = startPos,
        Size = UDim2.fromOffset(width, height), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.04,
        Parent = self._toastHolder,
    })
    corner(frame, 18)
    stroke(frame, Color3.new(1, 1, 1), 0.88)
    local kind = string.lower(o.Type or "info")
    local tile = new("Frame", {
        Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = frame,
    })
    local iconName = (kind == "success" or kind == "warning" or kind == "error") and kind or "info"
    if kind == "info" and Lib.IconId and not o.UseTypeIcon then
        image(tile, Lib.IconId, UDim2.fromOffset(22, 22), UDim2.fromOffset(3, 3), function(hh)
            return sakuraLogo(hh, 14, color)
        end)
    elseif hasIcon(iconName) then
        icon(tile, iconName, 20, color, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
    else
        local dot = sakuraLogo(tile, 14, color)
        dot.Position = UDim2.fromOffset(7, 7)
    end
    label({ Position = UDim2.fromOffset(52, 11), Size = UDim2.new(1, -110, 0, 18), Text = o.Name or "Aozora", FontFace = Fonts.Bold, TextSize = 14, Parent = frame })
    label({
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(50, 16), Text = o.Time or "now",
        FontFace = Fonts.Regular, TextSize = 11, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame,
    })
    if body ~= "" then
        label({
            Position = UDim2.fromOffset(52, 30), Size = UDim2.new(1, -66, 0, bodyH + 2), Text = body,
            FontFace = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Muted, TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, Parent = frame,
        })
    end

    local t = { frame = frame, height = height, dismissed = false }
    -- 下にボタン: Actions = { { Name = "Undo", Callback = fn }, ... } 押すと通知は閉じる
    if actions then
        local row = new("Frame", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 52, 1, -12), Size = UDim2.new(1, -66, 0, 24),
            BackgroundTransparency = 1, Parent = frame,
        })
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row })
        for i, a in ipairs(actions) do
            local primary = i == 1
            local b = new("TextButton", {
                Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i,
                BackgroundColor3 = primary and color or Theme.Surface2, Text = a.Name or a.Title or "OK", AutoButtonColor = false,
                FontFace = primary and Fonts.Bold or Fonts.Medium, TextSize = 12,
                TextColor3 = primary and Theme.AccentDark or Theme.Text, Parent = row,
            })
            corner(b, UDim.new(1, 0))
            if not primary then stroke(b, Theme.Stroke) end
            pad(b, 12, 12, 0, 0)
            -- 消え始めたら背景を戻さない (戻すと、消えていく通知の上にボタンだけ残る)
            b.MouseEnter:Connect(function() if not t.gone then tween(b, { BackgroundTransparency = 0.15 }, 0.12) end end)
            b.MouseLeave:Connect(function() if not t.gone then tween(b, { BackgroundTransparency = 0 }, 0.15) end end)
            b.MouseButton1Click:Connect(function()
                t.gone = true
                safeCall(a.Callback)
                t.dismiss()
            end)
        end
    end
    -- 中の部品ごとフェード (CanvasGroup だと文字がにじむ)
    fadeTree(frame, 0, 0)
    fadeTree(frame, 1, 0.45)
    table.insert(self._toasts, t)
    if #self._toasts > (o.Max or 4) then
        local oldest = self._toasts[1]
        oldest.dismiss()
    end
    function t.dismiss()
        if t.dismissed then return end
        t.dismissed = true
        fadeTree(frame, 0, 0.3)
        self:_layoutToasts()
        task.delay(0.35, function()
            local idx = table.find(self._toasts, t)
            if idx then table.remove(self._toasts, idx) end
            frame:Destroy()
            self:_layoutToasts()
        end)
    end
    -- 押すとすぐ閉じる (ボタンの所は除く)
    frame.InputBegan:Connect(function(input)
        if isClick(input) and not actions then t.dismiss() end
    end)
    self:_layoutToasts()
    task.delay(o.Duration or 4, t.dismiss)
    return { Dismiss = t.dismiss }
end

function Lib:Notify(o)
    local w = Lib.Windows[#Lib.Windows]
    return w and w:Notify(o)
end

-- ---- ライブラリ全体の操作 (Rayfield と同じ名前) ----
-- 保存してある設定を読み込む。ConfigurationSaving.Enabled = false のウィンドウは飛ばす
function Lib:LoadConfiguration()
    local okAll = true
    for _, w in ipairs(Lib.Windows) do
        local c = w._config
        if type(c) == "table" and c.Enabled ~= false then
            local ok, err = w:LoadConfig()
            if not ok and err ~= "no config" then
                okAll = false
                warn("[Aozora] load config: " .. tostring(err))
            end
        end
    end
    return okAll
end

function Lib:SaveConfiguration()
    for _, w in ipairs(Lib.Windows) do w:SaveConfig() end
end

function Lib:SetVisibility(v)
    for _, w in ipairs(Lib.Windows) do w:Toggle(v ~= false) end
end

function Lib:IsVisible()
    local w = Lib.Windows[#Lib.Windows]
    return w ~= nil and w.Open == true
end

function Lib:Destroy()
    for i = #Lib.Windows, 1, -1 do Lib.Windows[i]:Destroy() end
end

function Window:Confirm(o)
    o = opts(o)
    local overlay = self._overlay
    overlay.Visible = true

    -- iOS のアラート: 中央寄せのタイトルと本文、下に細い線で区切られたボタン。
    -- 少し大きい所から縮みながら現れ、消える時は小さくなりながら薄くなる
    local buttons = o._buttons or {
        { Title = o.CancelText or "Cancel", Callback = o.OnCancel },
        { Title = o.ConfirmText or "Confirm", Variant = o.Danger and "Danger" or "Primary", Callback = o.Callback },
    }
    local box = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(290, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Surface2, ZIndex = 51, Parent = overlay,
    })
    corner(box, 16)
    stroke(box, Color3.new(1, 1, 1), 0.92)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
    local sc = new("UIScale", { Scale = 1.12, Parent = box })

    local body = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = 1, ZIndex = 52, Parent = box,
    })
    pad(body, 18, 18, 18, 16)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = body,
    })
    if o.Icon and hasIcon(o.Icon) then
        local tile = new("Frame", {
            Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 52, Parent = body,
        })
        icon(tile, o.Icon, 28, o.IconColor or Theme.Accent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 53 })
    end
    label({
        Size = UDim2.new(1, 0, 0, 20), Text = o.Name or "Are you sure?", FontFace = Fonts.Bold, TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1, ZIndex = 52, Parent = body,
    })
    if o.Content then
        label({
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Content, FontFace = Fonts.Regular,
            TextSize = 13, TextColor3 = Theme.Muted, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
            TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2, ZIndex = 52, Parent = body,
        })
    end

    -- ボタン: 2 つまでは横に並べ、3 つ以上は縦に積む
    local stacked = #buttons > 2
    local BH = 44
    local area = new("Frame", {
        Size = UDim2.new(1, 0, 0, stacked and BH * #buttons or BH), BackgroundTransparency = 1,
        LayoutOrder = 2, ZIndex = 52, Parent = box,
    })
    new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, ZIndex = 54, Parent = area })

    local closed = false
    local function close()
        if closed then return end
        closed = true
        self._blurBoost = 0
        tween(overlay, { BackgroundTransparency = 1 }, 0.25)
        tween(sc, { Scale = 0.94 }, 0.25)
        -- 文字も背景も同じ速さで一緒に消す
        fadeTree(box, 0, 0.16)
        task.delay(0.22, function()
            box:Destroy()
            if not overlay:FindFirstChildWhichIsA("GuiObject") then overlay.Visible = false end
        end)
    end
    for i, b in ipairs(buttons) do
        local danger = b.Variant == "Danger"
        local primary = b.Variant == "Primary" or danger
        local btn = new("TextButton", {
            Position = stacked and UDim2.fromOffset(0, (i - 1) * BH) or UDim2.new((i - 1) / #buttons, 0, 0, 0),
            Size = stacked and UDim2.new(1, 0, 0, BH) or UDim2.new(1 / #buttons, 0, 0, BH),
            BackgroundColor3 = Theme.Surface3, BackgroundTransparency = 1, AutoButtonColor = false,
            Text = b.Title or b.Name or "OK", FontFace = primary and Fonts.Bold or Fonts.Medium, TextSize = 15,
            TextColor3 = danger and Theme.Error or Theme.Accent, ZIndex = 53, Parent = area,
        })
        if i > 1 then
            new("Frame", {
                Position = stacked and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, 0),
                Size = stacked and UDim2.new(1, 0, 0, 1) or UDim2.new(0, 1, 1, 0),
                BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, ZIndex = 54, Parent = btn,
            })
        end
        -- 押した時は文字が薄くなる (背景を塗ると、下の角が四角くはみ出すため)
        -- (閉じ始めたら何もしない。押した後に文字の透明度を 0 へ戻すと、閉じるフェードを上書きして文字だけ残る)
        btn.MouseEnter:Connect(function()
            if closed then return end
            tween(btn, { TextColor3 = (danger and Theme.Error or Theme.Accent):Lerp(Color3.new(1, 1, 1), 0.25) }, 0.15)
        end)
        btn.MouseButton1Down:Connect(function() if not closed then tween(btn, { TextTransparency = 0.55 }, 0.08) end end)
        btn.MouseButton1Up:Connect(function() if not closed then tween(btn, { TextTransparency = 0 }, 0.25) end end)
        btn.MouseLeave:Connect(function()
            if closed then return end
            tween(btn, { TextTransparency = 0, TextColor3 = danger and Theme.Error or Theme.Accent }, 0.25)
        end)
        btn.MouseButton1Click:Connect(function()
            close()
            safeCall(b.Callback)
        end)
    end

    fadeTree(box, 0, 0)
    fadeTree(box, 1, 0.3)
    -- 後ろのゲーム画面のぼかしも少し強める
    self._blurBoost = 10
    tween(overlay, { BackgroundTransparency = 0.45 }, 0.3)
    tween(sc, { Scale = 1 }, 0.45)
    return { Close = close }
end

function Lib:Confirm(o)
    local w = Lib.Windows[#Lib.Windows]
    return w and w:Confirm(o)
end

-- ========================================================================
-- configs
-- ========================================================================
local function cfgPath(self, name)
    local c = type(self._config) == "table" and self._config or {}
    local folder = c.FolderName or "Aozora"
    name = tostring(name or c.FileName or "default"):gsub("[^%w%-_ ]", "")
    return folder, folder .. "/" .. name .. ".json"
end

-- UI 要素を持たない値 (HUD の配置など) を設定ファイルに含める
function Window:CreateFlag(flag, getter, setter)
    local el = { Flag = flag }
    function el:Get() return getter() end
    function el:Set(v) setter(v) end
    self.Flags[flag] = el
    Lib.Flags[flag] = el
    return el
end

function Window:SaveConfig(name)
    if type(writefile) ~= "function" then return false, "writefile unavailable" end
    local folder, path = cfgPath(self, name)
    ensureFolder(folder)
    local data = {}
    for flag, el in pairs(self.Flags) do
        -- 1 つの値が読めなくても、他は保存する
        local okGet, v = pcall(el.Get, el)
        if okGet then
            -- JSON にできない形は、読み込める形に直す (Color3 は色の要素と同じ { R, G, B })
            if typeof(v) == "EnumItem" then v = { key = v.Name }
            elseif typeof(v) == "Color3" then v = { R = v.R, G = v.G, B = v.B }
            elseif typeof(v) == "Instance" or type(v) == "function" or type(v) == "userdata" then v = nil end
            if type(v) == "number" and v ~= v then v = nil end -- NaN
            data[flag] = v
        else
            warn("[Aozora] config " .. tostring(flag) .. ": " .. tostring(v))
        end
    end
    local okJson, json = pcall(HttpService.JSONEncode, HttpService, data)
    if not okJson then return false, json end
    local ok, err = pcall(writefile, path, json)
    return ok, err
end

function Window:LoadConfig(name, skipCallbacks)
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return false, "readfile unavailable" end
    local _, path = cfgPath(self, name)
    local okF, exists = pcall(isfile, path)
    if not (okF and exists) then return false, "no config" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return false, "bad config" end
    self._loadingConfig = true
    for flag, v in pairs(data) do
        local el = self.Flags[flag]
        if el then
            if type(v) == "table" and v.key then v = v.key end
            local okSet, err = pcall(el.Set, el, v, skipCallbacks)
            if not okSet then warn("[Aozora] config " .. flag .. ": " .. tostring(err)) end
        end
    end
    self._loadingConfig = false
    return true
end

-- 実行しただけでも他のスクリプトから使えるように
pcall(function()
    local G = (type(getgenv) == "function" and getgenv()) or _G
    G.AozoraLibrary = Lib
    G.HanabiraUI = Lib -- 前の名前 (古いスクリプト用)
end)

return Lib
