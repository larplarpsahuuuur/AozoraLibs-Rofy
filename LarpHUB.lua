local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local G = (type(getgenv) == "function" and getgenv()) or _G
for _, k in ipairs({ "LarpHUBUnload", "AozoraVisualsUnload" }) do
    if type(G[k]) == "function" then pcall(G[k]) end
end

-- Library / Acon / Rofy は Cloudflare Worker の合言葉ゲート経由で取る。
-- (private GitHub に置いた raw を、合言葉が合う時だけ返す中継。詳しくは cloudflare_worker.js)
--   GATE     … 自分の Worker の URL (末尾に / は付けない)
--   GATE_KEY … Worker の GATE_TOKEN と同じ合言葉
local GATE = "https://larphub.ryotogucci.workers.dev"
local GATE_KEY = "ILOVELARPSSSSSS"
local URLS = {
    Aozora = GATE .. "/aozora?k=" .. GATE_KEY,
    Acon = GATE .. "/acon?k=" .. GATE_KEY,
    Rofy = GATE .. "/rofy?k=" .. GATE_KEY,
    -- ロゴの画像 (Roblox にアップロードした LarpHUB_logo.png)
    LogoId = "113611982917241",
    -- エモートの一覧 (名前と ID だけのデータ。7yd7 さんが公開している一覧を使わせてもらう)
    Emotes = "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/EmoteSniper.json",
}

-- HttpGet が使えない実行環境では request で取る
local function httpGet(url)
    if not url or url == "" then return nil end
    local ok, res = pcall(game.HttpGet, game, url)
    if ok and type(res) == "string" and #res > 0 then return res end
    local req = (syn and syn.request) or (http and http.request) or request or http_request
    if type(req) == "function" then
        local ok2, r = pcall(req, { Url = url, Method = "GET" })
        if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body end
    end
    return nil
end
local FOLDER = "LarpHUB"

-- ========================================================================
-- 片付けの道具 (切る接続・消すもの・戻す処理をまとめて覚えておく)
-- ========================================================================
local Maid = { conns = {}, objs = {}, undo = {} }
local function track(c) table.insert(Maid.conns, c) return c end
local function own(o) table.insert(Maid.objs, o) return o end
local function onUnload(fn) table.insert(Maid.undo, fn) end

local function safe(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[LarpHUB] " .. tostring(err)) end
    return ok
end

local function canFile() return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" end
local function ensureFolder(p)
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(p) then pcall(makefolder, p) end
end
local function readJson(path)
    if not canFile() then return nil end
    local ok, data = pcall(function()
        if not isfile(path) then return nil end
        return HttpService:JSONDecode(readfile(path))
    end)
    return ok and data or nil
end
local function writeJson(path, data)
    if not canFile() then return end
    ensureFolder(FOLDER)
    pcall(function() writefile(path, HttpService:JSONEncode(data)) end)
end

-- ========================================================================
-- 小さな道具
-- ========================================================================
local function new(class, props)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE, BLACK = rgb(255, 255, 255), rgb(0, 0, 0)
local function clamp01(x) return math.clamp(x, 0, 1) end
local function lerp(a, b, t) return a + (b - a) * t end
-- 時間に依存しない「なめらかに近づく」 (speed が大きいほど速い)
local function damp(a, b, speed, dt) return a + (b - a) * (1 - math.exp(-speed * dt)) end
local function dampColor(a, b, speed, dt) return a:Lerp(b, 1 - math.exp(-speed * dt)) end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end

-- ========================================================================
-- パレット (Theme): すべての効果の色の元。5 色をなめらかに巡回する
--   PAL は毎フレーム、選んだパレットの色に入れ替える
-- ========================================================================
local PAL = { rgb(240, 248, 255), rgb(186, 218, 255), rgb(110, 170, 255), rgb(150, 196, 255), rgb(214, 234, 255) }
local PALETTES = {
    Sakura = { rgb(255, 244, 248), rgb(255, 205, 222), rgb(255, 150, 190), rgb(255, 182, 206), rgb(255, 226, 236) },
    Frost = { rgb(240, 248, 255), rgb(186, 218, 255), rgb(110, 170, 255), rgb(150, 196, 255), rgb(214, 234, 255) },
    Void = { rgb(236, 226, 255), rgb(190, 160, 255), rgb(128, 86, 255), rgb(168, 124, 255), rgb(214, 196, 255) },
    Blood = { rgb(255, 228, 228), rgb(255, 136, 140), rgb(220, 40, 56), rgb(255, 88, 100), rgb(255, 188, 190) },
    Gold = { rgb(255, 250, 234), rgb(255, 226, 160), rgb(255, 190, 80), rgb(255, 210, 120), rgb(255, 240, 200) },
    Mint = { rgb(236, 255, 248), rgb(170, 240, 214), rgb(80, 216, 176), rgb(124, 230, 198), rgb(208, 250, 234) },
    Mono = { rgb(255, 255, 255), rgb(220, 220, 228), rgb(170, 170, 182), rgb(200, 200, 210), rgb(240, 240, 246) },
}
local PALETTE_NAMES = { "Frost", "Mono", "Void", "Blood", "Gold", "Mint", "Sakura", "Rainbow", "Custom" }
-- 毎フレーム呼ぶ: 選んだパレットを PAL に入れる (Rainbow / Custom は時間で変わる)
local CUSTOM_MIX = { 0, 0.3, 1, 0.65, 0.12 }
local function refreshPalette(name, a, b)
    local src = PALETTES[name]
    if name == "Rainbow" then
        local t = os.clock() * 0.05
        for i = 1, 5 do PAL[i] = Color3.fromHSV((t + i * 0.13) % 1, 0.32 + (i % 2) * 0.22, 1) end
    elseif name == "Custom" then
        for i = 1, 5 do PAL[i] = a:Lerp(b, CUSTOM_MIX[i]) end
    elseif src then
        for i = 1, 5 do PAL[i] = src[i] end
    end
end
-- 5 色をスムースステップで巡回 (offset 0..1 で位置をずらす)
local function tone(offset, speed)
    local n = #PAL
    local t = ((os.clock() * (speed or 0.06) + (offset or 0)) % 1) * n
    local i = math.floor(t)
    local f = t - i
    f = f * f * (3 - 2 * f)
    return PAL[i % n + 1]:Lerp(PAL[(i + 1) % n + 1], f)
end

-- 色の決め方: Palette (テーマの色) / Custom (1 色) / Gradient (2 色を行き来) / Rainbow (虹) / Pulse (1 色の明滅)
local COLOR_MODES = { "Palette", "Custom", "Gradient", "Rainbow", "Pulse" }
local function colorOf(mode, a, b, speed, off)
    local t = os.clock() * (speed or 1) + (off or 0)
    if mode == "Palette" then
        return tone((off or 0) * 0.15, 0.06 * (speed or 1))
    elseif mode == "Rainbow" then
        return Color3.fromHSV(t * 0.12 % 1, 0.62, 1)
    elseif mode == "Gradient" then
        return a:Lerp(b, 0.5 + 0.5 * math.sin(t * 1.4))
    elseif mode == "Pulse" then
        return a:Lerp(WHITE, 0.25 + 0.25 * math.sin(t * 3))
    end
    return a
end
-- 帯の色 (Trail / Beam 用): モードに合わせた ColorSequence
local function sequenceOf(mode, a, b, speed)
    if mode == "Palette" then
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, tone(0, 0.06 * (speed or 1))),
            ColorSequenceKeypoint.new(0.5, tone(0.25, 0.06 * (speed or 1))),
            ColorSequenceKeypoint.new(1, tone(0.5, 0.06 * (speed or 1))),
        })
    elseif mode == "Rainbow" then
        local t = os.clock() * (speed or 1) * 0.12
        local keys = {}
        for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((t + i / 6) % 1, 0.6, 1)) end
        return ColorSequence.new(keys)
    elseif mode == "Gradient" then
        return ColorSequence.new(a, b)
    end
    local c = colorOf(mode, a, b, speed)
    return ColorSequence.new(c)
end

-- 自分の画面だけに出す 3D の部品の置き場 (ゲームの当たり判定や光線には当たらない)
local Folder = own(new("Folder", { Name = "LarpHUB", Parent = Workspace }))
local function part(props)
    local p = new("Part", {
        Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
        Material = Enum.Material.Neon, Size = Vector3.new(0.2, 0.2, 0.2), TopSurface = Enum.SurfaceType.Smooth,
        BottomSurface = Enum.SurfaceType.Smooth, Locked = true,
    })
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then p[k] = v end
    end
    p.Parent = props and props.Parent or Folder
    return p
end

-- 画面の 2D の置き場
local Gui = own(new("ScreenGui", { Name = "LarpHUB_HUD", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 40 }))
pcall(function() Gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui end)
if not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local function loadFont(weight)
    local ok, f = pcall(Font.new, "rbxasset://fonts/families/BuilderSans.json", weight)
    return ok and f or Font.fromEnum(Enum.Font.GothamMedium)
end
local FONT = { Medium = loadFont(Enum.FontWeight.Medium), Bold = loadFont(Enum.FontWeight.Bold), Heavy = loadFont(Enum.FontWeight.ExtraBold) }

-- Roblox に最初から入っている粒の絵 (アップロードしなくても使える)
local TEX = {
    sparkle = "rbxasset://textures/particles/sparkles_main.dds",
    smoke = "rbxasset://textures/particles/smoke_main.dds",
    fire = "rbxasset://textures/particles/fire_main.dds",
    spark = "rbxasset://textures/particles/fire_sparks_main.dds",
}

-- ========================================================================
-- 設定の値 (UI のフラグ名と同じ名前。UI を動かすとここが変わる)
-- ========================================================================
local C = {
    Enabled = true,

    -- World
    World = true,
    Grade = true, GradePreset = "Cinematic", GradeSat = 0.1, GradeContrast = 0.06, GradeBright = 0.01, GradeTint = rgb(255, 238, 246),
    Bloom = true, BloomIntensity = 0.45, BloomSize = 28, BloomThreshold = 0.9,
    SunRays = false, RaysIntensity = 0.08, RaysSpread = 0.6,
    DOF = false, DofFocus = 40, DofRadius = 30, DofNear = 0, DofFar = 0.35,
    TimeLock = false, Time = 17.2, TimeCycle = false, CycleSpeed = 1,
    LightOverride = false, Brightness = 2.2, Exposure = 0, Ambient = rgb(120, 110, 130), Outdoor = rgb(150, 140, 160), Shadows = true,
    Atmos = false, AtmosDensity = 0.32, AtmosOffset = 0.2, AtmosHaze = 1.4, AtmosGlare = 0.4, AtmosColor = rgb(255, 214, 230), AtmosDecay = rgb(120, 90, 140),
    Sky = "Game", SkyId = "", StarCount = 3000, CelestialShown = true, SunSize = 21, MoonSize = 11,
    DisableGameFx = false,
    Weather = "Off", WeatherDensity = 1, Wind = 0.4, WeatherColor = rgb(255, 190, 215),

    -- Character
    SelfMaterial = "Off", SelfColorMode = "Off", SelfColorA = rgb(255, 168, 204), SelfColorB = rgb(140, 200, 255), SelfColorSpeed = 1,
    SelfTransparency = 0, HideAccessories = false, Reflectance = 0,
    Chams = false, ChamsMode = "Static", ChamsFill = rgb(255, 168, 204), ChamsOutline = WHITE, ChamsFillTr = 0.6, ChamsOutlineTr = 0, ChamsOnTop = false,

    -- Effects
    Trail = true, TrailFrom = "Feet", TrailMode = "Palette", TrailA = rgb(255, 168, 204), TrailB = rgb(140, 200, 255), TrailLife = 0.45, TrailWidth = 1.6, TrailTr = 0.2, TrailGlow = 0.6,
    Aura = false, AuraStyle = "Sparkle", AuraMode = "Palette", AuraA = rgb(255, 190, 220), AuraB = rgb(150, 200, 255), AuraRate = 1, AuraSize = 1,
    -- 天使の輪は China hat と同じ所に出るので、最初は OFF
    Halo = false, HaloStyle = "Ring", HaloMode = "Palette", HaloA = rgb(255, 236, 180), HaloB = rgb(180, 210, 255), HaloSize = 1, HaloHeight = 1.1, HaloSpin = 1,
    GroundRing = false, RingMode = "Palette", RingA = rgb(255, 168, 204), RingB = rgb(140, 200, 255), RingSize = 1,
    AfterImage = false, AfterMode = "Palette", AfterA = rgb(255, 168, 204), AfterB = rgb(140, 200, 255), AfterRate = 10, AfterLife = 0.5, AfterMaterial = "ForceField",
    JumpRing = true, LandRing = true, RingFxMode = "Palette", RingFxA = rgb(255, 210, 230), RingFxB = rgb(140, 200, 255),
    Footsteps = false, StepStyle = "Print", StepSize = 1, StepLife = 1.6, StepSpacing = 1, StepBright = 0.8, StepMaterial = "Neon", StepRunOnly = false,
    StepMode = "Palette", StepA = rgb(255, 200, 225), StepB = WHITE,

    -- Camera
    FovOn = false, Fov = 90, ZoomFov = 30, FovSmooth = 12,
    Tilt = false, TiltAmount = 3,
    MotionBlur = false, BlurAmount = 1,
    ZoomUnlock = false, MaxZoom = 128,

    -- HUD
    Cross = false, CrossStyle = "Cross", CrossMode = "Custom", CrossA = WHITE, CrossB = rgb(255, 168, 204),
    CrossGap = 6, CrossLen = 7, CrossThick = 2, CrossOpacity = 1, CrossOutline = true, CrossDot = false,
    CrossSpin = 0, CrossDynamic = true, CrossHideCursor = true, CrossBreathe = false, CrossFollow = false,
    Speedo = false, SpeedoMax = 50,
    Keys = false,
    Vignette = false, VignetteStrength = 0.5, VignetteColor = BLACK,
    Letterbox = false, LetterboxSize = 0.1,
    ScreenTint = false, TintColor = rgb(255, 200, 225), TintStrength = 0.08,
    SpeedLines = false, SpeedLinesAt = 30,
    Session = false,
    Watermark = true,

    -- Theme
    Palette = "Frost", PalA = rgb(255, 168, 204), PalB = rgb(140, 200, 255),

    -- Aura (霞のオーラ / 稲妻 / エネルギーの輪)
    SelfAura = true, AuraCrest = false, CrestShape = "Circle", AuraLight = true,
    Lightning = false, BoltCount = 4, BoltSpeed = 1, BoltSize = 1, BoltMode = "Palette", BoltColor = rgb(150, 205, 255), BoltLight = true,
    Vortex = true, VortexRings = 2, VortexSpeed = 1, VortexSize = 1, VortexMode = "Palette", VortexColor = rgb(150, 205, 255),

    -- Sigil (足元の紋章。メイン)
    Sigil = true, SigilStyle = "Hexagram", SigilPlace = "Ground", SigilSize = 1, SigilSpin = 0.4, SigilBright = 1, SigilWidth = 1,
    SigilWeave = true, SigilWeaveGap = 0.08,
    SigilRings = true, SigilRingCount = "1 Ring", SigilRingRadius = 1.14, SigilRingRadius2 = 1.28, SigilRingRadius3 = 1.42,
    SigilRingWidth = 1, SigilRingBright = 1.8, SigilRingSpin = 0, SigilRingTicks = false, SigilRingMode = "Match Sigil", SigilRingColor = WHITE,
    SigilGlow = true, SigilGlowIntensity = 1.2, SigilGlowSmooth = 1, SigilGlowWidth = 3.2, SigilGlowTrans = 0.55,
    SigilBloom = true, SigilSoftEdges = true,
    SigilCoreWidth = 1, SigilCoreBright = 3, SigilCoreWhite = 0.55,
    SigilPulse = true, SigilPulseSpeed = 2, SigilPulseAmp = 0.18,
    SigilLight = true, SigilLightBright = 2, SigilLightRange = 14,
    SigilMotes = true, SigilMotesRate = 24,
    SigilMode = "Custom", SigilColor = WHITE, SigilColor2 = rgb(180, 210, 255),
    StripTextures = true,

    -- Accessory
    Hat = true, HatSize = 1, HatHeight = 0.35, HatSpin = 0.3, HatTilt = 0, HatMaterial = "ForceField", HatTr = 0.45,
    HatMode = "Palette", HatColor = WHITE, HatRim = true, HatPoint = 0.75,
    Wings = true, WingStyle = "Angel", WingSize = 1, WingMode = "Palette", WingColor = WHITE, WingColor2 = rgb(170, 205, 255),
    WingFlap = 1, WingGlow = 1, WingFill = true, WingMotes = true,
    WingAura = false, WingAuraStyle = "Sparkle", WingAuraRate = 1,

    -- 空
    SkyPreset = "Game",
    -- 星の網 (世界に浮かぶ光の点を、近いものどうし線でつなぐ)
    SkyLines = true, SkyLinesCount = 50, SkyLinesSpeed = 1, SkyLinesSize = 1, SkyLinesBright = 0.85, SkyLinesNodes = true,
    SkyLinesShooting = true, SkyLinesMode = "Custom", SkyLinesColor = WHITE, SkyLinesColor2 = rgb(180, 210, 255),

    -- Misc
    AntiAFK = true, AntiFling = false,

    -- Emotes
    EmoteLoop = true, EmoteWalk = false, EmoteSpeed = 1, EmoteFreeze = false, EmoteFavOnly = false,

    -- Music
    RofyAuto = false,
}

-- ========================================================================
-- 自分のキャラ
-- ========================================================================
local Char = { model = nil, hum = nil, root = nil, head = nil, hooks = {}, gen = 0, ready = false }
function Char.on(fn)
    table.insert(Char.hooks, fn)
    if Char.ready and Char.model and Char.hum and Char.root then
        safe(fn, Char.model)
    end
end
local function setCharacter(model)
    Char.gen += 1
    local my = Char.gen
    Char.ready = false
    Char.model = model
    Char.hum = model and model:FindFirstChild("Humanoid")
    Char.root = model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
    Char.head = model and model:FindFirstChild("Head")
    if not model then return end
    if Char.hum and Char.root then
        Char.ready = true
    end
    task.spawn(function()
        local hum = Char.hum or model:WaitForChild("Humanoid", 10)
        local root = Char.root or model:WaitForChild("HumanoidRootPart", 10)
        local head = Char.head or model:FindFirstChild("Head")
        if my ~= Char.gen or not hum or not root then return end
        Char.hum, Char.root, Char.head = hum, root, head
        local wasReady = Char.ready
        Char.ready = true
        if not wasReady then
            for _, fn in ipairs(Char.hooks) do safe(fn, model) end
        end
    end)
end
track(LocalPlayer.CharacterAdded:Connect(setCharacter))
track(LocalPlayer.CharacterRemoving:Connect(function() setCharacter(nil) end))
if LocalPlayer.Character then setCharacter(LocalPlayer.Character) end
local function alive() return Char.root ~= nil and Char.root.Parent ~= nil and Char.hum ~= nil and Char.hum.Health > 0 end

-- 体の見えるパーツ (HumanoidRootPart と、もともと透明なものは除く)
local function bodyParts()
    local list = {}
    if not Char.model then return list end
    for _, d in ipairs(Char.model:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then table.insert(list, d) end
    end
    return list
end

-- 速さ (地面に沿った速さ, studs/s) と、地面にいるか
local Motion = { speed = 0, planar = 0, vel = Vector3.zero, grounded = true, airTime = 0 }

-- ========================================================================
-- 毎フレームの処理 (カメラが動いた直後に、まとめて回す)
-- ========================================================================
local Steps = {}
local stepErrors = {}
local function onStep(name, fn) table.insert(Steps, { name = name, fn = fn }) end
local function camera() return Workspace.CurrentCamera end
-- 一人称か (カメラが頭のすぐ近く)。一人称の時は体まわりの効果を薄くする
local function firstPerson()
    local cam = camera()
    if not (cam and Char.head) then return false end
    return (cam.CFrame.Position - Char.head.Position).Magnitude < 1.4
end

local function stepAll(dt)
    dt = math.min(dt, 1 / 15)
    if alive() then
        local v = Char.root.AssemblyLinearVelocity
        Motion.vel = v
        Motion.speed = v.Magnitude
        Motion.planar = Vector3.new(v.X, 0, v.Z).Magnitude
        local st = Char.hum:GetState()
        Motion.grounded = Char.hum.FloorMaterial ~= Enum.Material.Air and st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.Jumping
        Motion.airTime = Motion.grounded and 0 or Motion.airTime + dt
    else
        Motion.speed, Motion.planar, Motion.vel = 0, 0, Vector3.zero
    end
    refreshPalette(C.Palette, C.PalA, C.PalB)
    for _, s in ipairs(Steps) do
        local ok, err = pcall(s.fn, dt)
        -- 同じ所で何度も失敗しても、知らせるのは 1 回だけ (他の効果は止めない)
        if not ok and not stepErrors[s.name] then
            stepErrors[s.name] = true
            warn("[LarpHUB] " .. s.name .. ": " .. tostring(err))
        end
    end
end
RunService:BindToRenderStep("LarpHUB", Enum.RenderPriority.Camera.Value + 1, stepAll)
onUnload(function() pcall(RunService.UnbindFromRenderStep, RunService, "LarpHUB") end)

-- ========================================================================
-- World: 色調・光・空・天気
-- ========================================================================
local World = {}
do
    local LIGHT = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "GlobalShadows", "ExposureCompensation", "FogStart", "FogEnd", "FogColor" }
    local ATMOS = { "Density", "Offset", "Haze", "Glare", "Color", "Decay" }
    local SKY = { "StarCount", "CelestialBodiesShown", "SunAngularSize", "MoonAngularSize" }
    local saved, savedAtmos, savedSky = {}, nil, {}
    for _, k in ipairs(LIGHT) do pcall(function() saved[k] = Lighting[k] end) end

    -- 自分で足す効果 (ゲームの効果はそのまま残して、上に重ねる)
    local fx = {
        grade = own(new("ColorCorrectionEffect", { Name = "AozoraGrade", Enabled = false, Parent = Lighting })),
        bloom = own(new("BloomEffect", { Name = "AozoraBloom", Enabled = false, Intensity = 0, Parent = Lighting })),
        rays = own(new("SunRaysEffect", { Name = "AozoraRays", Enabled = false, Intensity = 0, Parent = Lighting })),
        dof = own(new("DepthOfFieldEffect", { Name = "AozoraDOF", Enabled = false, Parent = Lighting })),
    }
    local mine = {}
    for _, e in pairs(fx) do mine[e] = true end

    World.GRADES = {
        Sakura = { 0.10, 0.06, 0.01, rgb(255, 238, 246) },
        Sunset = { 0.16, 0.08, 0.00, rgb(255, 226, 204) },
        Cyberpunk = { 0.35, 0.18, -0.02, rgb(222, 204, 255) },
        Frost = { -0.12, 0.06, 0.03, rgb(214, 234, 255) },
        Cinematic = { -0.06, 0.16, -0.03, rgb(255, 244, 230) },
        Vaporwave = { 0.30, 0.06, 0.02, rgb(255, 206, 250) },
        Matcha = { 0.04, 0.05, 0.01, rgb(232, 255, 232) },
        Golden = { 0.12, 0.10, 0.02, rgb(255, 236, 196) },
        Noir = { -1.00, 0.28, -0.02, WHITE },
        Vivid = { 0.45, 0.10, 0.00, WHITE },
        Custom = false,
    }
    World.GRADE_NAMES = { "Cinematic", "Frost", "Cyberpunk", "Noir", "Sunset", "Golden", "Vivid", "Vaporwave", "Matcha", "Sakura", "Custom" }

    -- ゲームの色調などを一時的に止める (戻せるよう、止めたものを覚えておく)
    local disabled = {}
    local function gameFx(off)
        if off then
            for _, e in ipairs(Lighting:GetChildren()) do
                if e:IsA("PostEffect") and not mine[e] and e.Enabled then
                    disabled[e] = true
                    e.Enabled = false
                end
            end
        else
            for e in pairs(disabled) do pcall(function() e.Enabled = true end) end
            table.clear(disabled)
        end
    end

    local function atmosphere(create)
        local a = Lighting:FindFirstChildOfClass("Atmosphere")
        if not a and create then
            a = own(new("Atmosphere", { Name = "AozoraAtmosphere", Parent = Lighting }))
            World.ownAtmos = a
        end
        if a and not savedAtmos and a ~= World.ownAtmos then
            savedAtmos = { obj = a }
            for _, k in ipairs(ATMOS) do savedAtmos[k] = a[k] end
        end
        return a
    end

    World.atmosphere = atmosphere
    -- 空: 自分の Sky を入れる時は、ゲームの Sky をいったん外す
    local mySky, hidden = nil, {}
    local function setSky(id)
        if mySky then mySky:Destroy() mySky = nil end
        for s, parent in pairs(hidden) do pcall(function() s.Parent = parent end) end
        table.clear(hidden)
        if not id then return end
        for _, s in ipairs(Lighting:GetChildren()) do
            if s:IsA("Sky") then hidden[s] = s.Parent s.Parent = nil end
        end
        local tex = "rbxassetid://" .. id
        mySky = own(new("Sky", {
            Name = "AozoraSky", SkyboxBk = tex, SkyboxDn = tex, SkyboxFt = tex, SkyboxLf = tex, SkyboxRt = tex, SkyboxUp = tex,
            Parent = Lighting,
        }))
    end
    function World.applySky()
        local id = C.Sky == "Custom" and tonumber((tostring(C.SkyId):gsub("%D", ""))) or nil
        setSky(C.World and C.Enabled and id or nil)
    end

    -- いま使われている Sky (星・太陽・月の大きさを変える)
    local function currentSky()
        if mySky then return mySky end
        return Lighting:FindFirstChildOfClass("Sky")
    end

    -- 色調は少しずつ目標へ寄せる (プリセットを変えた時もふわっと変わる)
    local cur = { sat = 0, con = 0, bri = 0, tint = WHITE, bloom = 0, rays = 0 }
    local restored = true
    function World.restore()
        for _, e in pairs(fx) do e.Enabled = false end
        for k, v in pairs(saved) do pcall(function() Lighting[k] = v end) end
        if savedAtmos and savedAtmos.obj and savedAtmos.obj.Parent then
            for _, k in ipairs(ATMOS) do pcall(function() savedAtmos.obj[k] = savedAtmos[k] end) end
        end
        if World.ownAtmos then World.ownAtmos:Destroy() World.ownAtmos = nil end
        savedAtmos = nil
        for s, v in pairs(savedSky) do
            if s.Parent then for k, x in pairs(v) do pcall(function() s[k] = x end) end end
        end
        table.clear(savedSky)
        gameFx(false)
        setSky(nil)
        restored = true
    end
    onUnload(World.restore)

    local cycleClock
    onStep("world", function(dt)
        if not (C.Enabled and C.World) then
            if not restored then World.restore() end
            return
        end
        if restored then
            -- 戻した後にもう一度 ON にした時は、いまのゲームの値を元の値として覚え直す
            for _, k in ipairs(LIGHT) do pcall(function() saved[k] = Lighting[k] end) end
            restored = false
            World.applySky()
            if C.DisableGameFx then gameFx(true) end
        end

        -- 色調
        local g = World.GRADES[C.GradePreset]
        local ts, tc, tb, tt
        if g then ts, tc, tb, tt = g[1], g[2], g[3], g[4] else ts, tc, tb, tt = C.GradeSat, C.GradeContrast, C.GradeBright, C.GradeTint end
        if not C.Grade then ts, tc, tb, tt = 0, 0, 0, WHITE end
        cur.sat, cur.con, cur.bri = damp(cur.sat, ts, 4, dt), damp(cur.con, tc, 4, dt), damp(cur.bri, tb, 4, dt)
        cur.tint = dampColor(cur.tint, tt, 4, dt)
        fx.grade.Enabled = C.Grade or math.abs(cur.sat) + math.abs(cur.con) > 0.002
        fx.grade.Saturation, fx.grade.Contrast, fx.grade.Brightness, fx.grade.TintColor = cur.sat, cur.con, cur.bri, cur.tint

        -- ブルーム / 光の筋 / 被写界深度
        cur.bloom = damp(cur.bloom, C.Bloom and C.BloomIntensity or 0, 5, dt)
        fx.bloom.Enabled = cur.bloom > 0.005
        fx.bloom.Intensity, fx.bloom.Size, fx.bloom.Threshold = cur.bloom, C.BloomSize, C.BloomThreshold
        cur.rays = damp(cur.rays, C.SunRays and C.RaysIntensity or 0, 5, dt)
        fx.rays.Enabled = cur.rays > 0.002
        fx.rays.Intensity, fx.rays.Spread = cur.rays, C.RaysSpread
        fx.dof.Enabled = C.DOF
        if C.DOF then
            fx.dof.FocusDistance, fx.dof.InFocusRadius = C.DofFocus, C.DofRadius
            fx.dof.NearIntensity, fx.dof.FarIntensity = C.DofNear, C.DofFar
        end

        -- 時間: 固定 (目標の時刻へなめらかに回す) / 一日を流す
        if C.TimeCycle then
            cycleClock = ((cycleClock or Lighting.ClockTime) + dt * C.CycleSpeed * 0.05) % 24
            Lighting.ClockTime = cycleClock
        elseif C.TimeLock then
            cycleClock = nil
            local now = Lighting.ClockTime
            local diff = (C.Time - now + 12) % 24 - 12
            Lighting.ClockTime = (now + diff * (1 - math.exp(-3 * dt))) % 24
        else
            cycleClock = nil
        end

        -- 明るさ・環境光・影
        if C.LightOverride then
            Lighting.Brightness = damp(Lighting.Brightness, C.Brightness, 4, dt)
            Lighting.ExposureCompensation = damp(Lighting.ExposureCompensation, C.Exposure, 4, dt)
            Lighting.Ambient = dampColor(Lighting.Ambient, C.Ambient, 4, dt)
            Lighting.OutdoorAmbient = dampColor(Lighting.OutdoorAmbient, C.Outdoor, 4, dt)
            Lighting.GlobalShadows = C.Shadows
        end

        -- 大気
        if C.Atmos then
            local a = atmosphere(true)
            if a then
                a.Density = damp(a.Density, C.AtmosDensity, 3, dt)
                a.Offset, a.Haze, a.Glare = C.AtmosOffset, C.AtmosHaze, C.AtmosGlare
                a.Color = dampColor(a.Color, C.AtmosColor, 3, dt)
                a.Decay = dampColor(a.Decay, C.AtmosDecay, 3, dt)
            end
        end

        -- 星・太陽・月
        local s = currentSky()
        if s then
            if not savedSky[s] and s ~= mySky then
                local v = {}
                for _, k in ipairs(SKY) do v[k] = s[k] end
                savedSky[s] = v
            end
            s.StarCount = C.StarCount
            s.CelestialBodiesShown = C.CelestialShown
            s.SunAngularSize, s.MoonAngularSize = C.SunSize, C.MoonSize
        end
    end)

    -- 一部だけ OFF にした時に、その部分だけゲームの値へ戻す
    function World.restoreLight()
        for _, k in ipairs({ "Brightness", "ExposureCompensation", "Ambient", "OutdoorAmbient", "GlobalShadows" }) do
            if saved[k] ~= nil then pcall(function() Lighting[k] = saved[k] end) end
        end
    end
    function World.restoreTime()
        if saved.ClockTime then Lighting.ClockTime = saved.ClockTime end
    end
    function World.restoreAtmos()
        if World.ownAtmos then World.ownAtmos:Destroy() World.ownAtmos = nil end
        if savedAtmos and savedAtmos.obj and savedAtmos.obj.Parent then
            for _, k in ipairs(ATMOS) do pcall(function() savedAtmos.obj[k] = savedAtmos[k] end) end
        end
        savedAtmos = nil
    end

    function World.setGameFx(off)
        C.DisableGameFx = off
        if C.Enabled and C.World then gameFx(off) end
    end
end

-- ---- 天気: 桜 / 蛍 / 塵 は粒、雨と雪は下の「実体のある粒」で降らせる ----
local Weather = {}
do
    local above = part({ Name = "WeatherAbove", Transparency = 1, Size = Vector3.new(110, 1, 110) })
    local around = part({ Name = "WeatherAround", Transparency = 1, Size = Vector3.new(80, 36, 80) })
    local function emitter(parent, props)
        local e = new("ParticleEmitter", { Enabled = false, Rate = 0, LockedToPart = false, Parent = parent })
        for k, v in pairs(props) do e[k] = v end
        pcall(function()
            e.Shape = Enum.ParticleEmitterShape.Box
            e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        end)
        return e
    end
    local E = {
        Sakura = emitter(above, {
            Texture = TEX.smoke, EmissionDirection = Enum.NormalId.Bottom, Speed = NumberRange.new(4, 7),
            Lifetime = NumberRange.new(7, 9), Size = NumberSequence.new(0.36), Squash = NumberSequence.new(-0.55),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, 0.1), NumberSequenceKeypoint.new(0.85, 0.1), NumberSequenceKeypoint.new(1, 1) }),
            Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-160, 160), SpreadAngle = Vector2.new(25, 25), LightEmission = 0.15,
        }),
        Fireflies = emitter(around, {
            Texture = TEX.sparkle, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.3, 1.2),
            Lifetime = NumberRange.new(3, 5), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 0) }),
            SpreadAngle = Vector2.new(180, 180), LightEmission = 1, Transparency = NumberSequence.new(0.1), Color = ColorSequence.new(rgb(220, 255, 160)),
        }),
        Dust = emitter(around, {
            Texture = TEX.smoke, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.2, 0.6),
            Lifetime = NumberRange.new(5, 8), Size = NumberSequence.new(0.12), SpreadAngle = Vector2.new(180, 180),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(0.7, 0.55), NumberSequenceKeypoint.new(1, 1) }),
            LightEmission = 0.6, Color = ColorSequence.new(WHITE),
        }),
    }
    local BASE = { Sakura = 70, Fireflies = 26, Dust = 60 }
    Weather.NAMES = { "Off", "Rain", "Snow", "Sakura", "Fireflies", "Dust" }

    onStep("weather", function()
        local cam = camera()
        local on = C.Enabled and C.World and BASE[C.Weather] ~= nil and cam ~= nil
        for name, e in pairs(E) do
            local active = on and C.Weather == name
            e.Enabled = active
            if active then
                e.Rate = BASE[name] * C.WeatherDensity
                if name == "Sakura" then
                    e.Acceleration = Vector3.new(C.Wind * 6, -0.5, C.Wind * 2.5)
                    e.Color = ColorSequence.new(C.WeatherColor, C.WeatherColor:Lerp(WHITE, 0.45))
                end
            end
        end
        if on then
            local p = cam.CFrame.Position
            -- 少し進む方向の先に寄せて、走っても雨の外に出ないように
            local lead = Motion.vel * 0.6
            above.CFrame = CFrame.new(p + Vector3.new(lead.X, 34, lead.Z))
            around.CFrame = CFrame.new(p + Vector3.new(lead.X * 0.5, 4, lead.Z * 0.5))
        end
    end)
end


-- ---- 空のプリセット (時間・光・大気をまとめて、なめらかに移り変わる) ----
local Sky = {}
do
    Sky.NAMES = { "Game", "Night", "Void", "Blood", "Dusk", "Aurora", "Dream", "Overcast" }
    --          時刻   明るさ 環境光              屋外の光             大気の濃さ 大気の色            減衰の色         かすみ ぎらつき
    local P = {
        Night = { 0.4, 1.2, rgb(36, 42, 70), rgb(60, 68, 112), 0.34, rgb(92, 104, 156), rgb(18, 22, 48), 1.8, 0 },
        Void = { 0, 0.4, rgb(28, 18, 48), rgb(40, 24, 72), 0.5, rgb(84, 44, 146), rgb(8, 0, 26), 3, 0 },
        Blood = { 18.4, 1.4, rgb(90, 22, 30), rgb(132, 32, 42), 0.46, rgb(196, 40, 52), rgb(74, 0, 12), 2.6, 1 },
        Dusk = { 17.8, 2, rgb(120, 92, 112), rgb(170, 122, 132), 0.3, rgb(255, 188, 162), rgb(146, 90, 122), 1.6, 0.6 },
        Aurora = { 22, 1.1, rgb(36, 70, 82), rgb(48, 102, 112), 0.3, rgb(108, 222, 200), rgb(18, 58, 92), 1.4, 0.2 },
        Dream = { 15, 2.4, rgb(196, 168, 210), rgb(220, 190, 232), 0.38, rgb(255, 214, 240), rgb(188, 150, 220), 2, 0.3 },
        Overcast = { 13, 1.2, rgb(120, 124, 132), rgb(140, 144, 152), 0.42, rgb(200, 204, 214), rgb(110, 114, 126), 2.4, 0 },
    }
    local was = "Game"
    onStep("sky preset", function(dt)
        local name = (C.Enabled and C.World) and C.SkyPreset or "Game"
        if name ~= was then
            -- プリセットをやめたら、ゲームの光と大気に戻す
            if name == "Game" then
                World.restoreLight()
                World.restoreTime()
                World.restoreAtmos()
            end
            was = name
        end
        local p = P[name]
        if not p then return end
        local k = 1 - math.exp(-2.5 * dt)
        if not (C.TimeLock or C.TimeCycle) then
            local now = Lighting.ClockTime
            Lighting.ClockTime = (now + ((p[1] - now + 12) % 24 - 12) * k) % 24
        end
        if not C.LightOverride then
            Lighting.Brightness = lerp(Lighting.Brightness, p[2], k)
            Lighting.Ambient = Lighting.Ambient:Lerp(p[3], k)
            Lighting.OutdoorAmbient = Lighting.OutdoorAmbient:Lerp(p[4], k)
        end
        if not C.Atmos then
            local a = World.atmosphere(true)
            if a then
                a.Density = lerp(a.Density, p[5], k)
                a.Color = a.Color:Lerp(p[6], k)
                a.Decay = a.Decay:Lerp(p[7], k)
                a.Haze = lerp(a.Haze, p[8], k)
                a.Glare = lerp(a.Glare, p[9], k)
            end
        end
    end)
end

-- ========================================================================
-- Misc: anti-AFK / anti-fling
-- ========================================================================
do
    -- 何もしないで 20 分たつと切断されるのを防ぐ (右クリックを送ったことにする)
    local VirtualUser = game:GetService("VirtualUser")
    track(LocalPlayer.Idled:Connect(function()
        if not C.AntiAFK then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end))

    -- ほかの人の体にぶつかって飛ばされないよう、自分の画面ではほかの人の体をすり抜けにする。
    -- それでも急に異常な速さで回された時は、自分の回転と速さを止める
    local touched = {}
    local nextScan = 0
    track(RunService.Stepped:Connect(function()
        if not C.AntiFling then
            if next(touched) then
                for p in pairs(touched) do if p.Parent then pcall(function() p.CanCollide = true end) end end
                table.clear(touched)
            end
            return
        end
        local scan = os.clock() >= nextScan
        if scan then nextScan = os.clock() + 0.1 end
        for _, plr in ipairs(scan and Players:GetPlayers() or {}) do
            if plr ~= LocalPlayer and plr.Character then
                for _, p in ipairs(plr.Character:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                        touched[p] = true
                    end
                end
            end
        end
        local root = Char.root
        if root and root.Parent then
            if root.AssemblyAngularVelocity.Magnitude > 60 or root.AssemblyLinearVelocity.Magnitude > 260 then
                root.AssemblyAngularVelocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end))
    onUnload(function()
        for p in pairs(touched) do if p.Parent then pcall(function() p.CanCollide = true end) end end
    end)
end


-- ========================================================================
-- 効果の共通の道具: バネ / 体の寸法 / 形 / 編み込み / Beam の輪
-- ========================================================================
local KP = NumberSequenceKeypoint.new
local CKP = ColorSequenceKeypoint.new
local TAU = math.pi * 2

-- 減衰スプリング (number / Vector3)
local Spring = {}
Spring.__index = Spring

function Spring.new(value, freq, damping)
    return setmetatable({ x = value, v = value * 0, target = value, f = freq, d = damping }, Spring)
end

function Spring:Step(dt)
    local w = self.f * TAU
    local steps = math.clamp(math.ceil(dt * 240), 1, 16)
    local h = dt / steps
    for _ = 1, steps do
        local a = (self.target - self.x) * (w * w) - self.v * (2 * self.d * w)
        self.v = self.v + a * h
        self.x = self.x + self.v * h
    end
    return self.x
end

function Spring:Snap(value)
    self.x = value
    self.v = value * 0
    self.target = value
end

-- 体の寸法は実際の形 (バウンディングボックス) から測る。カスタムリグでも HipHeight に頼らないのでずれない
-- 戻り値: root から足元までの距離 / 体の高さ / root から見た体の水平の中心
local function measureBody(model, root)
    local ok, bbCF, bbSize = pcall(function() return model:GetBoundingBox() end)
    if ok and bbSize and bbSize.Y > 0.5 then
        local bottomY = bbCF.Position.Y - bbSize.Y * 0.5
        local foot = math.clamp(root.Position.Y - bottomY, 0.3, 8)
        local height = math.clamp(bbSize.Y, 2, 9)
        local localCenter = root.CFrame:PointToObjectSpace(bbCF.Position)
        localCenter = Vector3.new(localCenter.X, 0, localCenter.Z)
        if localCenter.Magnitude > 2 then localCenter = Vector3.zero end -- 武器などで大きく偏った場合は無視
        return foot, height, localCenter
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local foot
    if hum and hum.RigType == Enum.HumanoidRigType.R6 then
        foot = root.Size.Y * 0.5 + 2
    elseif hum then
        foot = hum.HipHeight + root.Size.Y * 0.5
    else
        foot = 2.5
    end
    return foot, foot + 2.4, Vector3.zero
end

-- 足元の紋・天使の輪に使う形。theta → 半径の倍率
local CREST_SHAPES = {
    Circle = function() return 1 end,
    Star = function(th) return 0.52 + 0.48 * (0.5 + 0.5 * math.cos(th * 5)) ^ 2.2 end,
    Hexagon = function(th)
        local seg = math.pi / 3
        return math.cos(seg / 2) / math.cos((th % seg) - seg / 2)
    end,
    Flower = function(th) return 0.76 + 0.24 * math.cos(th * 8) end,
    Diamond = function(th) return 1 / (math.abs(math.cos(th)) + math.abs(math.sin(th))) end,
}
local SHAPE_NAMES = { "Circle", "Star", "Hexagon", "Flower", "Diamond" }

-- ---- 編み込みの星 (紋章とロゴで使う) ----
--   閉じた線 (strand) を並べ、線が交わる所では片方が下をくぐるように、下側の線を少し切る
local Weave = {}
do
    local function poly(n, rot, step)
        local pts = {}
        for i = 0, n - 1 do
            local a = rot + (i * step) * TAU / n
            pts[#pts + 1] = Vector2.new(math.cos(a), math.sin(a))
        end
        return pts
    end
    Weave.SHAPES = {
        Hexagram = function() return { poly(3, math.pi / 2, 1), poly(3, -math.pi / 2, 1) } end,
        Pentagram = function() return { poly(5, math.pi / 2, 2) } end,
        Heptagram = function() return { poly(7, -math.pi / 2, 2) } end,
        Octagram = function() return { poly(4, 0, 1), poly(4, math.pi / 4, 1) } end,
        Decagram = function() return { poly(5, math.pi / 2, 2), poly(5, -math.pi / 2, 2) } end,
        Seal = function() return { poly(3, math.pi / 2, 1), poly(3, -math.pi / 2, 1) } end,
        Triangle = function() return { poly(3, math.pi / 2, 1) } end,
        Square = function() return { poly(4, math.pi / 4, 1) } end,
        Circle = function() return { poly(24, 0, 1) } end,
    }

    local function cross2(a, b) return a.X * b.Y - a.Y * b.X end
    -- 線分 p-q と r-s の交点 (p-q 上の位置 t と r-s 上の位置 u)
    local function intersect(p, q, r, s)
        local d1, d2 = q - p, s - r
        local den = cross2(d1, d2)
        if math.abs(den) < 1e-6 then return nil end
        local t = cross2(r - p, d2) / den
        local u = cross2(r - p, d1) / den
        if t > 1e-4 and t < 1 - 1e-4 and u > 1e-4 and u < 1 - 1e-4 then return t, u end
        return nil
    end

    -- 描く線分 (2D) の一覧を返す。gap が 0 なら編み込みなし
    function Weave.segments(strands, gap)
        local edges = {}
        for _, s in ipairs(strands) do
            for i = 1, #s do table.insert(edges, { a = s[i], b = s[i % #s + 1], hits = {} }) end
        end
        if gap > 0.001 then
            for i = 1, #edges do
                for j = i + 1, #edges do
                    local t, u = intersect(edges[i].a, edges[i].b, edges[j].a, edges[j].b)
                    if t then
                        local x = { e1 = i }
                        table.insert(edges[i].hits, { t = t, x = x })
                        table.insert(edges[j].hits, { t = u, x = x })
                    end
                end
            end
            -- 線をたどりながら、交点ごとに上 / 下を交互に決める (相手側は逆になる)
            local flip = true
            for ei, e in ipairs(edges) do
                table.sort(e.hits, function(a, b) return a.t < b.t end)
                for _, h in ipairs(e.hits) do
                    local mine = (h.x.e1 == ei) and 1 or 2
                    if h.x.over == nil then h.x.over = flip and mine or (3 - mine) end
                    h.under = h.x.over ~= mine
                    flip = h.under
                end
            end
        end
        local segs = {}
        for _, e in ipairs(edges) do
            local g = gap / math.max((e.b - e.a).Magnitude, 1e-3)
            local start = 0
            for _, h in ipairs(e.hits) do
                if h.under then
                    if h.t - g > start then table.insert(segs, { e.a:Lerp(e.b, start), e.a:Lerp(e.b, h.t - g) }) end
                    start = h.t + g
                end
            end
            if start < 1 then table.insert(segs, { e.a:Lerp(e.b, start), e.b }) end
        end
        return segs
    end
end

-- ---- Beam の輪 ----
--   anchor のローカル XZ 平面に閉じた線を描く。anchor の CFrame で向きを決める。
--   :Mount(part) で点を体の部品に直接付けると、描画の補間と一緒に動くので 1 フレームも遅れない
local function newBeamLoop(name, segments, opts)
    opts = opts or {}
    local anchor = part({ Name = name, Transparency = 1, Material = Enum.Material.SmoothPlastic })
    local loop = {
        anchor = anchor, n = segments, pts = {}, edges = {},
        visible = true, lastAlpha = -1, dashed = opts.dashed, colorSpread = opts.colorSpread or 1,
    }
    for i = 1, segments do
        loop.pts[i] = new("Attachment", { Parent = anchor })
    end
    for i = 1, segments do
        loop.edges[i] = new("Beam", {
            Attachment0 = loop.pts[i], Attachment1 = loop.pts[i % segments + 1], FaceCamera = true, Segments = 1,
            LightEmission = opts.emission or 0.75, LightInfluence = 0, Brightness = opts.brightness or 1.6, Parent = anchor,
        })
    end
    loop.mount = anchor

    -- 付け先が消えて Attachment が壊れた時は、作り直して Beam につなぎ直す
    function loop:_replacePt(i, at)
        local a = new("Attachment", { Parent = at })
        self.pts[i] = a
        self.edges[i].Attachment0 = a
        self.edges[(i - 2) % self.n + 1].Attachment1 = a
    end

    function loop:Mount(at)
        at = at or self.anchor
        if self.mount == at then return end
        self.mount = at
        for i, a in ipairs(self.pts) do
            if not pcall(function() a.Parent = at end) then self:_replacePt(i, at) end
        end
        if self.destroyConn then
            self.destroyConn:Disconnect()
            self.destroyConn = nil
        end
        if at ~= self.anchor then
            pcall(function()
                self.destroyConn = at.Destroying:Connect(function()
                    self.mount = nil
                    pcall(function() self:Mount(self.anchor) end)
                end)
            end)
        end
    end

    function loop:SetVisible(v)
        if self.visible == v then return end
        self.visible = v
        for i, e in ipairs(self.edges) do
            e.Enabled = v and (not self.dashed or i % 3 ~= 0)
        end
    end

    -- cf: 中心と向き / shape: theta → 倍率 (nil は真円) / colorOffset: 色の位置をずらす
    function loop:Update(cf, radius, alpha, width, spin, shape, colorOffset)
        -- 付け先が消えていたら自分のアンカーへ戻す
        if not self.mount or self.pts[1].Parent == nil or not self.mount.Parent then
            self.mount = nil
            self:Mount(self.anchor)
        end
        local rel
        if self.mount == self.anchor then
            self.anchor.CFrame = cf
        else
            rel = self.mount.CFrame:ToObjectSpace(cf)
        end
        local n = self.n
        -- 色は 20Hz、幅は変わった時だけ (毎フレーム数百の ColorSequence を作るとカクつく)
        local now = os.clock()
        local recolor = now - (self.lastColor or 0) > 0.05
        if recolor then self.lastColor = now end
        local rewidth = math.abs(width - (self.lastWidth or -1)) > 0.0005
        if rewidth then self.lastWidth = width end

        for i = 1, n do
            local th = (i - 1) / n * TAU
            local r = radius * (shape and shape(th) or 1)
            local a = th + spin
            local p = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
            self.pts[i].Position = rel and (rel * p) or p
            local e = self.edges[i]
            if recolor then
                -- colorFn があればその効果の色、無ければテーマの色
                local u = (colorOffset or 0) + (i - 1) / n * self.colorSpread
                e.Color = ColorSequence.new(self.colorFn and self.colorFn(u) or tone(u))
            end
            if rewidth then e.Width0, e.Width1 = width, width end
        end

        if math.abs(alpha - self.lastAlpha) > 0.006 then
            self.lastAlpha = alpha
            local tr = NumberSequence.new(1 - math.clamp(alpha, 0, 1))
            for _, e in ipairs(self.edges) do e.Transparency = tr end
        end
    end

    loop:SetVisible(false)
    return loop
end

-- ---- 星の網 (sky lines): 世界の中に光の点がゆっくり漂い、近い点どうしが細い線でつながる ----
--   点は世界に置かれていて、自分が動いても付いてこない。離れた点はふっと消え、
--   代わりに少し先の所で新しい点が生まれるので、どこへ行っても網がもとからそこにあるように見える。
--   線は点が近づいた所で現れ、離れると薄くなって消える。ときどき遠い空に流れ星
do
    local MAXP, MAXE, MAXS = 80, 160, 4
    local LINKS = 2 -- 1 つの点から伸ばす線の数 (近い順)
    local DIST = 240 -- 流れ星を出す空の遠さ
    local hub = part({ Name = "SkyLines", Transparency = 1 })
    local function att() return new("Attachment", { Parent = hub }) end
    local function beam(a0, a1, props)
        local b = new("Beam", { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 1, LightEmission = 1,
            LightInfluence = 0, Brightness = 2, Enabled = false, Parent = hub })
        for k, v in pairs(props or {}) do b[k] = v end
        return b
    end

    local pts, edges, shots = {}, {}, {}
    for i = 1, MAXP do
        local a, d0, d1 = att(), att(), att()
        pts[i] = { at = a, d0 = d0, d1 = d1, dot = beam(d0, d1, { Texture = TEX.sparkle, TextureMode = Enum.TextureMode.Stretch }),
            life = 0, age = 0, seed = math.random() }
    end
    -- 線は使う時に、つなぐ 2 点の Attachment を付け替える
    for i = 1, MAXE do
        edges[i] = { core = beam(pts[1].at, pts[2].at), glow = beam(pts[1].at, pts[2].at, { Brightness = 1 }) }
    end
    for i = 1, MAXS do
        local a0, a1 = att(), att()
        shots[i] = { a0 = a0, a1 = a1, beam = beam(a0, a1), alive = false }
    end

    -- 点を世界に置く。最初は自分のまわり一面に、それからは少し離れた所に (近くで急に生まれないように)
    local function respawn(p, early, center, R)
        local a = math.random() * TAU
        local r = early and (6 + math.random() ^ 0.6 * (R - 6)) or (R * (0.55 + math.random() * 0.45))
        -- 高さ: 6 割は目の高さのまわり、4 割は頭の上の空 (高い所ほど少しまばら)
        local h = (math.random() < 0.6) and (-2 + math.random() * 18) or (16 + math.random() ^ 1.3 * 44)
        p.base = center + Vector3.new(math.cos(a) * r, h, math.sin(a) * r)
        local v = Vector3.new(math.random() * 2 - 1, (math.random() * 2 - 1) * 0.4, math.random() * 2 - 1)
        p.vel = (v.Magnitude > 1e-3 and v.Unit or Vector3.xAxis) * (0.5 + math.random() * 1.1)
        p.ph, p.tw = math.random() * TAU, 1.5 + math.random() * 2.5
        p.off = Vector3.zero
        p.life = 7 + math.random() * 8
        p.age = early and math.random() * p.life or 0
    end
    local function dirOf(yaw, pitch)
        local cp = math.cos(pitch)
        return Vector3.new(math.sin(yaw) * cp, math.sin(pitch), math.cos(yaw) * cp)
    end
    local function shoot(s, yaw0)
        local dir = math.rad(20 + math.random() * 35)
        local spd = 0.9 + math.random() * 0.8
        s.yaw = yaw0 + (math.random() * 2 - 1) * 1.1
        s.pitch = math.rad(28 + math.random() * 38)
        s.vy = (math.random() < 0.5 and -1 or 1) * math.cos(dir) * spd
        s.vp = -math.sin(dir) * spd
        s.age, s.life = 0, 0.6 + math.random() * 0.5
        s.alive = true
    end

    local shown, visible = 0, false
    local used = 0
    local seen = {}
    onStep("sky lines", function(dt)
        local cam = camera()
        shown = damp(shown, (C.Enabled and C.World and C.SkyLines and cam) and 1 or 0, 2.5, dt)
        if shown < 0.01 or not cam then
            if visible then
                visible = false
                for _, p in ipairs(pts) do p.dot.Enabled, p.on = false, false end
                for _, e in ipairs(edges) do e.core.Enabled, e.glow.Enabled = false, false end
                for _, s in ipairs(shots) do s.alive = false s.beam.Enabled = false end
            end
            return
        end
        local first = not visible
        visible = true
        local cp = cam.CFrame.Position
        local right = cam.CFrame.RightVector
        local center = alive() and Char.root.Position or cp
        hub.CFrame = CFrame.new(cp)
        local speed, size, bright = C.SkyLinesSpeed, C.SkyLinesSize, C.SkyLinesBright * shown
        local R = 45 * size
        local count = math.clamp(math.floor(C.SkyLinesCount), 0, MAXP)
        local t = os.clock()

        -- 点: 漂って、生まれる時と消える時はふわっと。少しだけ瞬く
        for i, p in ipairs(pts) do
            if i <= count then
                if not p.on then
                    p.on = true
                    respawn(p, first, center, R)
                end
                p.age += dt * (0.5 + 0.5 * speed)
                if p.age >= p.life then respawn(p, false, center, R) end
                local wob = Vector3.new(math.sin(t * 0.5 + p.ph), math.sin(t * 0.37 + p.ph * 1.3) * 0.6, math.cos(t * 0.43 + p.ph)) * 0.8
                p.off += p.vel * dt * speed
                p.world = p.base + p.off + wob
                -- 遠くへ離れた点は、早めに消し始める
                local away = p.world - center
                if Vector2.new(away.X, away.Z).Magnitude > R * 1.15 and p.life - p.age > 1.6 then p.life = p.age + 1.6 end
                p.alpha = smooth(math.min(p.age / 1.6, (p.life - p.age) / 1.6, 1))
                p.at.Position = p.world - cp
            elseif p.on then
                p.on = false
                p.alpha = 0
                p.dot.Enabled = false
            end
        end

        -- 線: それぞれの点から、近い 2 点へ (遠いほど薄い。同じ線は 1 本だけ)
        local maxD = 13 * size
        local maxD2 = maxD * maxD
        table.clear(seen)
        used = 0
        local col = colorOf(C.SkyLinesMode, C.SkyLinesColor, C.SkyLinesColor2, 1, 0)
        local cs = ColorSequence.new(col)
        for i = 1, count do
            local p = pts[i]
            if p.alpha > 0.01 then
                local best1, best2, d1, d2 = nil, nil, maxD2, maxD2
                for j = 1, count do
                    if j ~= i and pts[j].alpha > 0.01 then
                        local d = (pts[j].world - p.world)
                        d = d:Dot(d)
                        if d < d1 then best2, d2, best1, d1 = best1, d1, j, d
                        elseif d < d2 then best2, d2 = j, d end
                    end
                end
                for k, j in ipairs({ best1, best2 }) do
                    if j and k <= LINKS and used < MAXE then
                        local key = math.min(i, j) * 1000 + math.max(i, j)
                        if not seen[key] then
                            seen[key] = true
                            used += 1
                            local q = pts[j]
                            local e = edges[used]
                            local dist = math.sqrt(k == 1 and d1 or d2)
                            local a = (1 - dist / maxD) ^ 1.4 * math.min(p.alpha, q.alpha) * bright
                            local w0 = (0.035 + (p.world - cp).Magnitude * 0.0011) * size
                            local w1 = (0.035 + (q.world - cp).Magnitude * 0.0011) * size
                            if e.core.Attachment0 ~= p.at then e.core.Attachment0, e.glow.Attachment0 = p.at, p.at end
                            if e.core.Attachment1 ~= q.at then e.core.Attachment1, e.glow.Attachment1 = q.at, q.at end
                            e.core.Enabled, e.glow.Enabled = true, true
                            e.core.Transparency = NumberSequence.new(1 - a * 0.9)
                            e.glow.Transparency = NumberSequence.new(1 - a * 0.12)
                            e.core.Width0, e.core.Width1 = w0, w1
                            e.glow.Width0, e.glow.Width1 = w0 * 6, w1 * 6
                            e.core.Color, e.glow.Color = cs, cs
                        end
                    end
                end
            end
        end
        for i = used + 1, MAXE do
            local e = edges[i]
            if e.core.Enabled then e.core.Enabled, e.glow.Enabled = false, false end
        end

        -- 点の光 (つながっている数に関係なく、全部の点に小さな光)
        for i = 1, count do
            local p = pts[i]
            local dv = C.SkyLinesNodes and p.alpha > 0.01
            p.dot.Enabled = dv
            if dv then
                local twinkle = 0.75 + 0.25 * math.sin(t * p.tw + p.ph)
                local w = (0.22 + (p.world - cp).Magnitude * 0.006) * size
                local rel = p.world - cp
                p.d0.Position, p.d1.Position = rel - right * w * 0.5, rel + right * w * 0.5
                p.dot.Width0, p.dot.Width1 = w, w
                p.dot.Transparency = NumberSequence.new(1 - p.alpha * twinkle * bright)
                p.dot.Color = ColorSequence.new(colorOf(C.SkyLinesMode, C.SkyLinesColor, C.SkyLinesColor2, 1, p.seed * 4):Lerp(WHITE, 0.4))
            end
        end

        -- 流れ星: 遠い空を、細い尾を引いて斜め下へ一瞬で走る
        local look = cam.CFrame.LookVector
        if C.SkyLinesShooting and math.random() < dt * 0.3 then
            for _, s in ipairs(shots) do
                if not s.alive then
                    shoot(s, math.atan2(look.X, look.Z))
                    s.beam.Color = cs
                    break
                end
            end
        end
        for _, s in ipairs(shots) do
            if s.alive then
                s.age += dt
                if s.age >= s.life then
                    s.alive = false
                    s.beam.Enabled = false
                else
                    local tail = math.max(s.age - 0.16, 0)
                    s.a0.Position = dirOf(s.yaw + s.vy * tail, s.pitch + s.vp * tail) * DIST
                    s.a1.Position = dirOf(s.yaw + s.vy * s.age, s.pitch + s.vp * s.age) * DIST
                    local a = math.sin(s.age / s.life * math.pi) * bright
                    s.beam.Enabled = true
                    s.beam.Transparency = NumberSequence.new(1, 1 - a)
                    s.beam.Width0, s.beam.Width1 = 0.05, 0.7
                end
            end
        end
    end)
end

-- ========================================================================
-- 霞のオーラ: 体を包むように立ちのぼる霞と光の粒、足元の紋、まわりを照らす柔らかい光。
--   呼吸するように明滅し、ON / OFF はバネでふわっと変わる
-- ========================================================================
do
    local crest = newBeamLoop("AuraCrest", 80, { brightness = 1.3, colorSpread = 0.8 })
    local alpha = Spring.new(0, 1.1, 1)
    local shell, light, haze, motes, root, foot, height
    local function destroy()
        if shell then shell:Destroy() end
        shell, light, haze, motes, root = nil, nil, nil, nil, nil
    end
    onUnload(destroy)

    -- 体のまわりの筒の面から出す (筒が使えない環境では箱から)
    local function emitter(props)
        local e = new("ParticleEmitter", { Rate = 0, LightEmission = 1, LightInfluence = 0, Rotation = NumberRange.new(0, 360),
            EmissionDirection = Enum.NormalId.Top, Parent = shell })
        pcall(function()
            e.Shape = Enum.ParticleEmitterShape.Cylinder
            e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        end)
        for k, v in pairs(props) do e[k] = v end
        return e
    end
    local function build(model, r)
        destroy()
        foot, height = measureBody(model, r)
        root = r
        shell = part({ Name = "AuraShell", Transparency = 1, Size = Vector3.new(2.7, height * 0.9, 2.7) })
        haze = emitter({
            Texture = TEX.smoke, Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(1, 2.4),
            Acceleration = Vector3.new(0, 3.2, 0), Drag = 1.6, RotSpeed = NumberRange.new(-40, 40), SpreadAngle = Vector2.new(12, 12),
            Size = NumberSequence.new({ KP(0, 0.5), KP(0.4, 1.25), KP(1, 0.3) }),
            Transparency = NumberSequence.new({ KP(0, 1), KP(0.25, 0.78), KP(0.7, 0.86), KP(1, 1) }),
        })
        motes = emitter({
            Texture = TEX.sparkle, Lifetime = NumberRange.new(1, 1.8), Speed = NumberRange.new(0.6, 1.6),
            Acceleration = Vector3.new(0, 1.2, 0), Drag = 0.8, RotSpeed = NumberRange.new(-120, 120), SpreadAngle = Vector2.new(30, 30),
            Size = NumberSequence.new({ KP(0, 0), KP(0.2, 0.18), KP(1, 0) }),
            Transparency = NumberSequence.new({ KP(0, 0.1), KP(1, 1) }),
        })
        light = new("PointLight", { Range = 11, Brightness = 0, Shadows = false, Parent = shell })
    end

    local was, lastColor = false, 0
    onStep("aura", function(dt)
        local want = C.Enabled and C.SelfAura and alive()
        -- OFF にした瞬間に、もう出ている霞と光の粒も消す (ゆっくり消えるのを待たない)
        if was and not want then
            alpha:Snap(0)
            if haze then
                haze.Rate, motes.Rate = 0, 0
                pcall(haze.Clear, haze)
                pcall(motes.Clear, motes)
            end
        end
        was = want
        alpha.target = want and (firstPerson() and 0.25 or 1) or 0
        local a = math.clamp(alpha:Step(dt), 0, 1)
        if a < 0.005 or not alive() then
            if haze then haze.Rate, motes.Rate, light.Brightness = 0, 0, 0 end
            crest:SetVisible(false)
            return
        end
        local r = Char.root
        if r ~= root or not (shell and shell.Parent) then build(Char.model, r) end
        shell.CFrame = r.CFrame * CFrame.new(0, -foot + height * 0.5, 0)

        local t = os.clock()
        local breath = 0.5 + 0.5 * math.sin(t * 1.7)
        haze.Rate = 34 * a * (0.8 + 0.4 * breath)
        motes.Rate = 12 * a * (0.8 + 0.4 * breath)
        if t - lastColor > 0.1 then
            lastColor = t
            haze.Color = ColorSequence.new({ CKP(0, WHITE), CKP(0.4, tone(0.1)), CKP(1, tone(0.4)) })
            motes.Color = ColorSequence.new(WHITE, tone(0.4))
        end
        light.Enabled = C.AuraLight
        light.Color = tone(0.2)
        light.Brightness = (0.6 + 0.5 * breath) * a

        -- 足元の紋 (RootPart に直接付けるので、動いてもずれない)
        crest:SetVisible(C.AuraCrest)
        if C.AuraCrest then
            crest:Mount(r)
            crest:Update(CFrame.new(r.Position - Vector3.new(0, foot - 0.06, 0)), 1.7 * (0.85 + 0.15 * a) * (1 + 0.03 * breath),
                a * 0.55, 0.04, t * 0.22, CREST_SHAPES[C.CrestShape], 0.3)
        end
    end)
end

-- ========================================================================
-- Character: 自分の体の素材と色 / 縁取り / 半透明 / アクセサリー
-- ========================================================================
local Body = {}
do
    local saved = {}   -- [part] = { 素材, 色, 透明度, 反射 }
    local decals = {}  -- [顔などの Decal] = 透明度
    local parts = {}
    local function refreshParts()
        parts = bodyParts()
    end
    Char.on(function(model)
        table.clear(saved)
        table.clear(decals)
        refreshParts()
        -- アクセサリーや道具が付いたり外れたりしたら一覧を作り直す
        track(model.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then task.defer(refreshParts) end end))
        track(model.DescendantRemoving:Connect(function(d) if d:IsA("BasePart") then task.defer(refreshParts) end end))
    end)

    local function restore()
        for p, v in pairs(saved) do
            if p.Parent then
                pcall(function()
                    p.Material, p.Color, p.Transparency, p.Reflectance = v[1], v[2], v[3], v[4]
                end)
            end
        end
        for d, tr in pairs(decals) do if d.Parent then pcall(function() d.Transparency = tr end) end end
        table.clear(saved)
        table.clear(decals)
    end
    onUnload(restore)

    local MATERIALS = { "Off", "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil", "Ice", "Plastic" }
    Body.MATERIALS = MATERIALS

    -- 体の高さで色をずらす (グラデーションが足から頭へ流れる)
    local function heightOffset(p)
        if not Char.root then return 0 end
        return (p.Position.Y - Char.root.Position.Y) * 0.25
    end

    onStep("body", function()
        local active = C.Enabled and alive() and (C.SelfMaterial ~= "Off" or C.SelfColorMode ~= "Off" or C.SelfTransparency > 0
            or C.Reflectance > 0 or C.HideAccessories)
        if not active then
            if next(saved) or next(decals) then restore() end
            return
        end
        local mat = C.SelfMaterial ~= "Off" and Enum.Material[C.SelfMaterial] or nil
        for _, p in ipairs(parts) do
            if p.Parent then
                local v = saved[p]
                if not v then
                    v = { p.Material, p.Color, p.Transparency, p.Reflectance }
                    saved[p] = v
                end
                local isAcc = p:FindFirstAncestorOfClass("Accessory") ~= nil
                if C.HideAccessories and isAcc then
                    p.Transparency = 1
                elseif v[3] < 0.99 then -- もともと見えないパーツは見えないまま
                    p.Material = mat or v[1]
                    if C.SelfColorMode ~= "Off" then
                        p.Color = colorOf(C.SelfColorMode, C.SelfColorA, C.SelfColorB, C.SelfColorSpeed, heightOffset(p))
                    else
                        p.Color = v[2]
                    end
                    -- ガラスは少し透けていないと、ただの灰色に見える
                    local tr = math.max(v[3], C.SelfTransparency)
                    if C.SelfMaterial == "Glass" then tr = math.max(tr, 0.35) end
                    if C.SelfMaterial == "ForceField" then tr = math.min(tr, 0.2) end
                    p.Transparency = tr
                    p.Reflectance = math.max(v[4], C.Reflectance)
                end
                -- 顔 (Decal) も同じだけ薄くする。外さないと顔だけ浮いて見える
                if C.SelfTransparency > 0 then
                    for _, d in ipairs(p:GetChildren()) do
                        if d:IsA("Decal") then
                            if decals[d] == nil then decals[d] = d.Transparency end
                            d.Transparency = math.max(decals[d], C.SelfTransparency)
                        end
                    end
                end
            end
        end
    end)

    -- 自分の縁取り (Highlight)。自分だけなので、壁の向こうでも出してよい
    local hl = own(new("Highlight", { Name = "AozoraSelf", Enabled = false, Parent = Folder }))
    Body.CHAMS = { "Static", "Pulse", "Breathe", "Gradient", "Rainbow" }
    onStep("chams", function()
        local on = C.Enabled and C.Chams and Char.model ~= nil
        hl.Enabled = on
        if not on then return end
        if hl.Adornee ~= Char.model then hl.Adornee = Char.model end
        hl.DepthMode = C.ChamsOnTop and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
        local t = os.clock()
        local fill, out = C.ChamsFill, C.ChamsOutline
        local ftr, otr = C.ChamsFillTr, C.ChamsOutlineTr
        local m = C.ChamsMode
        if m == "Pulse" then
            local k = 0.5 + 0.5 * math.sin(t * 4)
            ftr = lerp(ftr, 1, 0.5 * k)
        elseif m == "Breathe" then
            local k = 0.5 + 0.5 * math.sin(t * 1.6)
            ftr = lerp(ftr, math.min(1, ftr + 0.35), k)
            otr = lerp(otr, math.min(1, otr + 0.5), k)
        elseif m == "Gradient" then
            fill = C.ChamsFill:Lerp(C.ChamsOutline, 0.5 + 0.5 * math.sin(t * 1.3))
        elseif m == "Rainbow" then
            fill = Color3.fromHSV(t * 0.12 % 1, 0.6, 1)
            out = Color3.fromHSV((t * 0.12 + 0.1) % 1, 0.4, 1)
        end
        hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.OutlineTransparency = fill, out, ftr, otr
    end)
end

-- ========================================================================
-- Effects: 軌跡 / オーラ / 天使の輪 / 足元の輪 / 残像 / 波紋 / 足跡
-- ========================================================================
local Fx = {}

-- 体のパーツを名前で (R15 と R6 のどちらでも)
local function limb(...)
    if not Char.model then return nil end
    for _, n in ipairs({ ... }) do
        local p = Char.model:FindFirstChild(n)
        if p and p:IsA("BasePart") then return p end
    end
    return nil
end

-- 足元の高さ (下へ光線を飛ばして床を探す。見つからなければ体の長さから出す)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function feet()
    local root = Char.root
    if not root then return nil end
    rayParams.FilterDescendantsInstances = { Char.model, Folder }
    local hit = Workspace:Raycast(root.Position, Vector3.new(0, -12, 0), rayParams)
    if hit then return hit.Position + Vector3.new(0, 0.05, 0), true end
    local hip = (Char.hum and Char.hum.RigType == Enum.HumanoidRigType.R6) and 3 or ((Char.hum and Char.hum.HipHeight or 2) + root.Size.Y / 2)
    return root.Position - Vector3.new(0, hip, 0), false
end
Fx.feet = feet

-- ---- 軌跡 ----
do
    local trails, atts = {}, {}
    local sig
    local function clear()
        for _, t in ipairs(trails) do t:Destroy() end
        for _, a in ipairs(atts) do a:Destroy() end
        table.clear(trails)
        table.clear(atts)
    end
    onUnload(clear)
    local function sources()
        local from = C.TrailFrom
        local list = {}
        local function add(p) if p then table.insert(list, p) end end
        if from == "Body" or from == "All" then add(limb("UpperTorso", "Torso")) end
        if from == "Feet" or from == "All" then
            add(limb("LeftFoot", "Left Leg"))
            add(limb("RightFoot", "Right Leg"))
        end
        if from == "Hands" or from == "All" then
            add(limb("LeftHand", "Left Arm"))
            add(limb("RightHand", "Right Arm"))
        end
        return list
    end
    local function build()
        clear()
        local w = C.TrailWidth
        for _, p in ipairs(sources()) do
            -- 細い所 (足・手) は幅を半分に
            local scale = (p.Name:find("Torso") and 1 or 0.5) * w
            local a0 = new("Attachment", { Name = "AozoraTrail0", Position = Vector3.new(0, scale / 2, 0), Parent = p })
            local a1 = new("Attachment", { Name = "AozoraTrail1", Position = Vector3.new(0, -scale / 2, 0), Parent = p })
            local t = new("Trail", {
                Attachment0 = a0, Attachment1 = a1, FaceCamera = true, MinLength = 0.05,
                WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) }),
                Parent = p,
            })
            table.insert(atts, a0)
            table.insert(atts, a1)
            table.insert(trails, t)
        end
    end
    onStep("trail", function()
        local on = C.Enabled and C.Trail and alive()
        local want = on and (C.TrailFrom .. "|" .. C.TrailWidth .. "|" .. tostring(Char.model)) or nil
        if want ~= sig then
            sig = want
            if want then build() else clear() end
        end
        if not on then return end
        local seq = sequenceOf(C.TrailMode, C.TrailA, C.TrailB, 1)
        local tr = NumberSequence.new({ NumberSequenceKeypoint.new(0, C.TrailTr), NumberSequenceKeypoint.new(1, 1) })
        for _, t in ipairs(trails) do
            t.Color = seq
            t.Transparency = tr
            t.Lifetime = C.TrailLife
            t.LightEmission = C.TrailGlow
            t.Enabled = true
        end
    end)
end

-- ---- 残像 ----
do
    local acc = 0
    Fx.AFTER_MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic" }
    onStep("afterimage", function(dt)
        if not (C.Enabled and C.AfterImage and alive()) or Motion.planar < 3 then
            acc = 0
            return
        end
        acc += dt
        local every = 1 / math.max(C.AfterRate, 1)
        if acc < every then return end
        acc = 0
        local col = colorOf(C.AfterMode, C.AfterA, C.AfterB, 1)
        local mat = Enum.Material[C.AfterMaterial] or Enum.Material.ForceField
        local life = C.AfterLife
        for _, p in ipairs(bodyParts()) do
            if p.Transparency < 0.95 and not p:FindFirstAncestorOfClass("Accessory") then
                local ok, c = pcall(function() return p:Clone() end)
                if ok and c then
                    for _, ch in ipairs(c:GetChildren()) do
                        if not ch:IsA("SpecialMesh") then ch:Destroy() end
                    end
                    c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
                    c.Material, c.Color, c.Transparency = mat, col, 0.45
                    c.CFrame = p.CFrame
                    c.Parent = Folder
                    TweenService:Create(c, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
                    task.delay(life + 0.05, function() c:Destroy() end)
                end
            end
        end
    end)
end

-- ---- 足跡 ----
--   形: Print (足の形: かかと + つま先) / Dot (丸い点) / Ring (広がる輪) / Glow (にじむ光) / Spark (小さな火花)
--   左右の足で交互に、進む向きにそろえて置く。ぽっと開いてから、ゆっくり消える
do
    Fx.STEP_STYLES = { "Print", "Dot", "Ring", "Glow", "Spark" }
    local acc, side = 0, 1
    local rings = {}
    local sparkHub = part({ Name = "StepSparks", Transparency = 1, Size = Vector3.one * 0.2 })
    local sparks = new("ParticleEmitter", { Texture = TEX.spark, Rate = 0, Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(2, 5),
        SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Drag = 5, Acceleration = Vector3.new(0, -8, 0),
        LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new(0.14, 0), Parent = sparkHub })
    local function flatCF(p, dir)
        -- 円柱の軸 (X) を上に、長さ (Y) を進む向きに
        local up = Vector3.yAxis
        local fwd = Vector3.new(dir.X, 0, dir.Z)
        fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
        return CFrame.fromMatrix(p, up, fwd, up:Cross(fwd))
    end
    local function disc(cf, size, col, mat, life, peak)
        local d = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.02, size.X * 0.3, size.Y * 0.3), Color = col, Material = mat,
            Transparency = 1, CFrame = cf })
        TweenService:Create(d, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = Vector3.new(0.02, size.X, size.Y), Transparency = 1 - peak }):Play()
        task.delay(0.32, function()
            if d.Parent then TweenService:Create(d, TweenInfo.new(life, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Transparency = 1 }):Play() end
        end)
        task.delay(life + 0.4, function() d:Destroy() end)
    end
    local function ring(p, s, life)
        for _, r in ipairs(rings) do
            if not r.active then
                r.active, r.t, r.p, r.s, r.life = true, 0, p, s, life
                r.loop:SetVisible(true)
                return
            end
        end
    end
    for i = 1, 10 do rings[i] = { loop = newBeamLoop("StepRing" .. i, 28, { brightness = 1.6, emission = 1 }), active = false } end
    onStep("step rings", function(dt)
        for _, r in ipairs(rings) do
            if r.active then
                r.t += dt / r.life
                if r.t >= 1 then
                    r.active = false
                    r.loop:SetVisible(false)
                else
                    local k = 1 - (1 - r.t) ^ 3
                    r.loop.colorFn = function(u) return colorOf(C.StepMode, C.StepA, C.StepB, 1, u) end
                    r.loop:Update(CFrame.new(r.p + Vector3.new(0, 0.04, 0)), (0.15 + 0.75 * k) * r.s, (1 - r.t) ^ 1.4 * C.StepBright, 0.045 * r.s, 0, nil, r.t)
                end
            end
        end
    end)

    onStep("footsteps", function(dt)
        if not (C.Enabled and C.Footsteps and alive()) or not Motion.grounded then return end
        local min = C.StepRunOnly and 14 or 4
        if Motion.planar < min then return end
        acc += dt
        if acc < math.clamp(5 / Motion.planar, 0.15, 0.42) * C.StepSpacing then return end
        acc = 0
        side = -side
        local foot = side > 0 and limb("RightFoot", "Right Leg") or limb("LeftFoot", "Left Leg")
        local ground = feet()
        if not (foot and ground) then return end
        local dir = Motion.vel
        local p = Vector3.new(foot.Position.X, ground.Y + 0.03, foot.Position.Z)
        local s = C.StepSize
        local col = colorOf(C.StepMode, C.StepA, C.StepB, 1, os.clock() * 0.2)
        local mat = Enum.Material[C.StepMaterial] or Enum.Material.Neon
        local life = C.StepLife
        local peak = C.StepBright
        local style = C.StepStyle
        local cf = flatCF(p, dir)
        if style == "Print" then
            -- かかと (細長い楕円) と、少し前のつま先 (小さな楕円)
            disc(cf * CFrame.new(0, -0.12 * s, 0), Vector2.new(0.78 * s, 0.42 * s), col, mat, life, peak)
            disc(cf * CFrame.new(0, 0.46 * s, 0), Vector2.new(0.36 * s, 0.38 * s), col, mat, life, peak)
        elseif style == "Dot" then
            disc(cf, Vector2.new(0.5 * s, 0.5 * s), col, mat, life, peak)
        elseif style == "Glow" then
            disc(cf, Vector2.new(1.3 * s, 1.3 * s), col, Enum.Material.ForceField, life, math.min(1, peak * 1.2))
            disc(cf, Vector2.new(0.35 * s, 0.35 * s), col:Lerp(WHITE, 0.5), mat, life * 0.7, peak)
        elseif style == "Ring" then
            ring(p, s, life * 0.6)
        elseif style == "Spark" then
            sparkHub.CFrame = CFrame.new(p)
            sparks.Color = ColorSequence.new(col:Lerp(WHITE, 0.5), col)
            sparks:Emit(math.floor(6 * s + 0.5))
            disc(cf, Vector2.new(0.3 * s, 0.3 * s), col, mat, life * 0.5, peak)
        end
    end)
end
-- ========================================================================
-- Camera: FOV / ズーム / 傾き / モーションブラー / 引きの距離
-- ========================================================================
local Cam = { zoomHeld = false }
do
    local baseFov
    local roll = 0
    local lastLook
    local blurSize = 0
    local blur = own(new("BlurEffect", { Name = "AozoraMotionBlur", Size = 0, Enabled = false, Parent = Lighting }))
    local savedZoom = LocalPlayer.CameraMaxZoomDistance
    onUnload(function()
        pcall(function() LocalPlayer.CameraMaxZoomDistance = savedZoom end)
        local cam = camera()
        if cam and baseFov then cam.FieldOfView = baseFov end
    end)

    onStep("camera", function(dt)
        local cam = camera()
        if not cam then return end

        -- FOV: 目標へなめらかに。OFF にしたら元の値へ戻す
        if C.Enabled and C.FovOn then
            baseFov = baseFov or cam.FieldOfView
            local target = Cam.zoomHeld and C.ZoomFov or C.Fov
            cam.FieldOfView = damp(cam.FieldOfView, target, C.FovSmooth, dt)
        elseif baseFov then
            cam.FieldOfView = damp(cam.FieldOfView, baseFov, 12, dt)
            if math.abs(cam.FieldOfView - baseFov) < 0.05 then
                cam.FieldOfView = baseFov
                baseFov = nil
            end
        end

        -- 横に動くと、進む向きへ少し傾く (視線の向きは変えないので、操作には影響しない)
        local want = 0
        if C.Enabled and C.Tilt and alive() then
            local side = cam.CFrame.RightVector:Dot(Motion.vel)
            want = -math.clamp(side / 16, -1, 1) * C.TiltAmount
        end
        roll = damp(roll, want, 6, dt)
        if math.abs(roll) > 0.01 then
            cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.rad(roll))
        end

        -- モーションブラー: 視点を速く回した時だけ、少しぼける
        local look = cam.CFrame.LookVector
        local target = 0
        if C.Enabled and C.MotionBlur and lastLook then
            local ang = math.acos(math.clamp(look:Dot(lastLook), -1, 1)) / math.max(dt, 1e-3)
            target = math.clamp((ang - 2) * 2.2 * C.BlurAmount, 0, 16)
        end
        lastLook = look
        blurSize = damp(blurSize, target, 14, dt)
        blur.Size = blurSize
        blur.Enabled = blurSize > 0.25

        -- 引きの距離
        if C.Enabled and C.ZoomUnlock then
            if LocalPlayer.CameraMaxZoomDistance ~= C.MaxZoom then LocalPlayer.CameraMaxZoomDistance = C.MaxZoom end
        elseif LocalPlayer.CameraMaxZoomDistance ~= savedZoom and Cam.zoomTouched then
            LocalPlayer.CameraMaxZoomDistance = savedZoom
            Cam.zoomTouched = false
        end
        if C.ZoomUnlock then Cam.zoomTouched = true end
    end)
end


-- ========================================================================
-- 電気のオーラ: 体のまわりを細い稲妻が走り、ぱちぱちと明滅する
--   稲妻の点は RootPart に直接付けた Attachment なので、動いても遅れない
-- ========================================================================
do
    local SEG = 9
    local bolts = {}
    local light, sparks
    local root
    local function clear()
        for _, b in ipairs(bolts) do
            for _, a in ipairs(b.atts) do a:Destroy() end
            for _, be in ipairs(b.beams) do be:Destroy() end
        end
        table.clear(bolts)
        if light then light:Destroy() light = nil end
        if sparks then sparks:Destroy() sparks = nil end
        root = nil
    end
    onUnload(clear)

    local function build(r, count)
        clear()
        root = r
        for _ = 1, count do
            local b = { atts = {}, beams = {}, glow = {}, t = 0, life = 0.1, alpha = 0 }
            for i = 1, SEG do b.atts[i] = new("Attachment", { Name = "LarpBolt", Parent = r }) end
            for i = 1, SEG - 1 do
                -- 芯 (細くて明るい) と、まわりのにじみ (太くて淡い) の 2 本重ね
                b.beams[i] = new("Beam", { Attachment0 = b.atts[i], Attachment1 = b.atts[i + 1], FaceCamera = true, Segments = 1,
                    LightEmission = 1, LightInfluence = 0, Brightness = 5, Parent = r })
                b.glow[i] = new("Beam", { Attachment0 = b.atts[i], Attachment1 = b.atts[i + 1], FaceCamera = true, Segments = 1,
                    LightEmission = 1, LightInfluence = 0, Brightness = 2, Parent = r })
            end
            table.insert(bolts, b)
        end
        light = new("PointLight", { Range = 10, Brightness = 0, Shadows = false, Parent = r })
        sparks = new("ParticleEmitter", { Texture = TEX.spark, Rate = 0, Lifetime = NumberRange.new(0.15, 0.35), Speed = NumberRange.new(4, 9),
            SpreadAngle = Vector2.new(180, 180), Drag = 8, LightEmission = 1, LightInfluence = 0,
            Size = NumberSequence.new(0.22, 0), Parent = r })
        pcall(function()
            sparks.Shape = Enum.ParticleEmitterShape.Cylinder
            sparks.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        end)
    end

    -- 体を包む筒の上のどこか (root から見た位置)
    local function onBody(size)
        local a = math.random() * math.pi * 2
        local r = (1.05 + math.random() * 0.45) * size
        return Vector3.new(math.cos(a) * r, -2.4 + math.random() * 4.6, math.sin(a) * r)
    end
    -- 始点から終点へ、ぎざぎざに折れながら進む (端ほど揺れが小さい)
    local function strike(b, size)
        local p0, p1 = onBody(size), onBody(size)
        if (p1 - p0).Magnitude < 1.2 then p1 = p0 + (p1 - p0).Unit * 1.6 end
        local dir = (p1 - p0)
        local side = dir:Cross(Vector3.yAxis)
        side = side.Magnitude > 1e-3 and side.Unit or Vector3.xAxis
        local up = side:Cross(dir).Unit
        for i = 1, SEG do
            local k = (i - 1) / (SEG - 1)
            local amp = math.sin(k * math.pi) * 0.38 * size
            local off = side * (math.random() * 2 - 1) * amp + up * (math.random() * 2 - 1) * amp
            b.atts[i].Position = p0 + dir * k + off
        end
        b.t, b.life = 0, 0.06 + math.random() * 0.1
        b.visible = math.random() > 0.18 -- たまに消えて「ぱちっ」とした感じに
    end

    local flicker = 0
    onStep("lightning", function(dt)
        local on = C.Enabled and C.Lightning and alive()
        if not on then
            if root then clear() end
            return
        end
        local count = math.clamp(math.floor(C.BoltCount), 1, 10)
        if root ~= Char.root or #bolts ~= count then build(Char.root, count) end
        local size = C.BoltSize
        local fp = firstPerson()
        local tick = 1 / (14 * math.max(C.BoltSpeed, 0.1))
        local col = colorOf(C.BoltMode, C.BoltColor, WHITE, 1)
        local core = col:Lerp(WHITE, 0.55)
        local any = 0
        for i, b in ipairs(bolts) do
            b.t += dt
            if b.t >= b.life + tick * (0.5 + math.random()) then strike(b, size) end
            -- 光った直後がいちばん明るく、すぐ消えていく
            local k = b.visible and math.max(0, 1 - b.t / (b.life + 0.06)) or 0
            if fp then k *= 0.25 end
            any = math.max(any, k)
            local tr = NumberSequence.new(1 - k)
            local trGlow = NumberSequence.new(1 - k * 0.35)
            local w = 0.07 * size
            local cs, gcs = ColorSequence.new(core), ColorSequence.new(colorOf(C.BoltMode, C.BoltColor, WHITE, 1, i * 0.3))
            for j, be in ipairs(b.beams) do
                be.Transparency, be.Width0, be.Width1, be.Color = tr, w, w * 0.8, cs
                local g = b.glow[j]
                g.Transparency, g.Width0, g.Width1, g.Color = trGlow, w * 5, w * 4, gcs
            end
        end
        flicker = damp(flicker, any, 30, dt)
        light.Enabled = C.BoltLight
        light.Color = col
        light.Brightness = (0.6 + 2.2 * flicker) * (fp and 0.3 or 1)
        sparks.Color = ColorSequence.new(core, col)
        sparks.Rate = fp and 0 or (18 * C.BoltSpeed)
    end)
end

-- ========================================================================
-- エネルギーの輪: 体のまわりを、傾いた光の輪が尾を引きながら回る
-- ========================================================================
do
    local rings = {}
    for i = 1, 5 do
        local loop = newBeamLoop("Vortex" .. i, 48, { brightness = 2.4, emission = 1 })
        rings[i] = { loop = loop, ph = (i - 1) * 1.7, tilt = (i - 1) * 0.55 }
    end
    local shown = 0
    local frame = 0
    onStep("vortex", function(dt)
        local on = C.Enabled and C.Vortex and alive()
        shown = damp(shown, on and 1 or 0, 5, dt)
        local count = math.clamp(math.floor(C.VortexRings), 1, 5)
        if shown < 0.01 or not alive() then
            for _, r in ipairs(rings) do r.loop:SetVisible(false) end
            return
        end
        frame += 1
        local root = Char.root
        local t = os.clock() * C.VortexSpeed
        local fp = firstPerson()
        for i, r in ipairs(rings) do
            local vis = i <= count
            r.loop:SetVisible(vis)
            if vis then
                r.loop:Mount(root)
                r.loop.colorFn = function(u) return colorOf(C.VortexMode, C.VortexColor, WHITE, 1, u * 2) end
                local h = -1.6 + (i - 1) / math.max(count - 1, 1) * 3.2
                local cf = root.CFrame * CFrame.new(0, h * 0.8, 0)
                    * CFrame.Angles(0.5 * math.sin(r.tilt + t * 0.4), 0, 0.45 * math.cos(r.tilt + t * 0.3))
                local radius = (1.9 + 0.25 * math.sin(t * 1.3 + r.ph)) * C.VortexSize
                local spin = t * (2.4 + i * 0.3) * ((i % 2 == 0) and -1 or 1)
                r.loop:Update(cf, radius, 1, 0.08 * C.VortexSize, spin, nil, i * 0.2)
                -- 輪の半分ほどだけを光らせ、先頭から尾へ薄くなる (彗星のように)
                if frame % 2 == 0 then
                    local n = #r.loop.edges
                    for j, e in ipairs(r.loop.edges) do
                        local u = (j - 1) / n
                        local k = smooth(1 - math.abs(u - 0.5) * 2.2) * shown * (fp and 0.3 or 1)
                        e.Transparency = NumberSequence.new(1 - k)
                    end
                end
            end
        end
    end)
end

-- ========================================================================
-- China hat: 頭の上に浮かぶ半透明の円錐の笠。縁は細い光の輪
--   円錐は三角形を 2 枚の WedgePart で作って並べる (よく知られた三角形の描き方)
-- ========================================================================
do
    local SEGS = 26
    local wedges = {}
    for i = 1, SEGS * 2 do
        wedges[i] = new("WedgePart", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
            Transparency = 1, Size = Vector3.new(0.02, 0.2, 0.2), Material = Enum.Material.ForceField, Parent = Folder })
    end
    local rim = newBeamLoop("HatRim", 60, { brightness = 2.2, emission = 1 })
    local rim2 = newBeamLoop("HatRim2", 60, { brightness = 1.4, emission = 1 })
    local localCF = {}
    local sig
    -- 3 点の三角形を 2 枚のくさびで埋める。結果は帽子の原点から見た CFrame と大きさ
    local function triangle(a, b, c, i)
        local ab, ac, bc = b - a, c - a, c - b
        local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
        if abd > acd and abd > bcd then
            c, a = a, c
        elseif acd > bcd and acd > abd then
            a, b = b, a
        end
        ab, ac, bc = b - a, c - a, c - b
        local right = ac:Cross(ab).Unit
        local up = bc:Cross(right).Unit
        local back = bc.Unit
        local height = math.abs(ab:Dot(up))
        localCF[i] = { CFrame.fromMatrix((a + b) / 2, right, up, back), Vector3.new(0.02, height, math.abs(ab:Dot(back))) }
        localCF[i + 1] = { CFrame.fromMatrix((a + c) / 2, -right, up, -back), Vector3.new(0.02, height, math.abs(ac:Dot(back))) }
    end
    local function build(r, h)
        local apex = Vector3.new(0, h, 0)
        for s = 1, SEGS do
            local a0 = (s - 1) / SEGS * math.pi * 2
            local a1 = s / SEGS * math.pi * 2
            triangle(apex, Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r), Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r), s * 2 - 1)
        end
        for i, w in ipairs(wedges) do w.Size = localCF[i][2] end
    end

    local shown, spin = 0, 0
    local cfs = {}
    Fx.HAT_MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil" }
    onStep("china hat", function(dt)
        local head = Char.head
        local on = C.Enabled and C.Hat and alive() and head ~= nil
        local fp = firstPerson()
        shown = damp(shown, (on and not fp) and 1 or 0, 7, dt)
        if shown < 0.01 or not head then
            for _, w in ipairs(wedges) do w.Transparency = 1 end
            rim:SetVisible(false)
            rim2:SetVisible(false)
            return
        end
        local r, h = 1.55 * C.HatSize, C.HatPoint * C.HatSize
        local want = r .. "|" .. h
        if want ~= sig then
            sig = want
            build(r, h)
        end
        spin += dt * C.HatSpin
        local bob = math.sin(os.clock() * 1.8) * 0.04
        -- 頭の向きには付いていくが、傾きは半分だけ (笠がぐらぐらしないように)
        local hp = head.CFrame
        local look = hp.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        flat = flat.Magnitude > 1e-3 and flat.Unit or Vector3.zAxis
        local level = CFrame.lookAt(hp.Position, hp.Position + flat)
        local base = level:Lerp(hp, 0.5) * CFrame.new(0, head.Size.Y / 2 + C.HatHeight + bob, 0)
            * CFrame.Angles(math.rad(C.HatTilt), 0, 0)
        local origin = base * CFrame.Angles(0, spin, 0)
        local mat = Enum.Material[C.HatMaterial] or Enum.Material.ForceField
        for i, w in ipairs(wedges) do
            cfs[i] = origin * localCF[i][1]
            if w.Material ~= mat then w.Material = mat end
            w.Color = colorOf(C.HatMode, C.HatColor, WHITE, 1, (i / #wedges) * 1.5)
            w.Transparency = 1 - (1 - C.HatTr) * shown
        end
        Workspace:BulkMoveTo(wedges, cfs, Enum.BulkMoveMode.FireCFrameChanged)
        rim:SetVisible(C.HatRim)
        rim2:SetVisible(C.HatRim)
        if C.HatRim then
            local fn = function(u) return colorOf(C.HatMode, C.HatColor, WHITE, 1, u * 2) end
            rim.colorFn, rim2.colorFn = fn, fn
            rim:Update(base, r, shown, 0.06 * C.HatSize, spin, nil, 0)
            -- 縁の少し下に、もう 1 本淡い輪
            rim2:Update(base * CFrame.new(0, -0.08 * C.HatSize, 0), r * 1.04, shown * 0.45, 0.14 * C.HatSize, -spin, nil, 0.3)
        end
    end)
end

-- ========================================================================
-- 天使の輪 (細い光の輪。形を選べる。二重にもできる)
-- ========================================================================
do
    local outer = newBeamLoop("Halo", 64, { brightness = 2.2, emission = 1 })
    local inner = newBeamLoop("HaloInner", 64, { brightness = 1.4, emission = 1 })
    local glow = newBeamLoop("HaloGlow", 48, { brightness = 1, emission = 1 })
    Fx.HALO_STYLES = { "Ring", "Double", "Star", "Flower" }
    local shown = 0
    onStep("halo", function(dt)
        local head = Char.head
        local on = C.Enabled and C.Halo and alive() and head ~= nil
        shown = damp(shown, (on and not firstPerson()) and 1 or 0, 6, dt)
        if shown < 0.01 or not head then
            outer:SetVisible(false) inner:SetVisible(false) glow:SetVisible(false)
            return
        end
        local t = os.clock()
        local style = C.HaloStyle
        local shape = (style == "Star" or style == "Flower") and CREST_SHAPES[style] or nil
        local hp = head.CFrame
        local base = CFrame.new(hp.Position) * CFrame.new(0, head.Size.Y / 2 + C.HaloHeight * 0.6 + math.sin(t * 2) * 0.05, 0)
            * CFrame.Angles(0.12 * math.sin(t * 0.8), 0, 0.1 * math.cos(t * 0.7))
        local r = 0.95 * C.HaloSize
        local spin = t * C.HaloSpin
        local fn = function(u) return colorOf(C.HaloMode, C.HaloA, C.HaloB, 1, u * 2) end
        outer.colorFn, inner.colorFn, glow.colorFn = fn, fn, fn
        outer:SetVisible(true)
        outer:Update(base, r, shown, 0.07 * C.HaloSize, spin, shape, 0)
        inner:SetVisible(style == "Double")
        if style == "Double" then inner:Update(base * CFrame.new(0, 0.12, 0), r * 0.72, shown * 0.8, 0.05 * C.HaloSize, -spin * 1.4, nil, 0.4) end
        -- 外側にふんわりした光
        glow:SetVisible(true)
        glow:Update(base, r, shown * (0.22 + 0.08 * math.sin(t * 3)), 0.32 * C.HaloSize, spin, shape, 0.2)
    end)
end

-- ========================================================================
-- 足元の紋 (回りながら呼吸する光の模様。形を選べる)
-- ========================================================================
do
    local outer = newBeamLoop("FootCrest", 90, { brightness = 1.6, colorSpread = 0.9 })
    local inner = newBeamLoop("FootCrestInner", 60, { brightness = 1.2, colorSpread = 0.6 })
    local dots = newBeamLoop("FootCrestDots", 54, { dashed = true, brightness = 1.1 })
    local shown = 0
    onStep("foot crest", function(dt)
        local on = C.Enabled and C.GroundRing and alive()
        shown = damp(shown, on and 1 or 0, 5, dt)
        if shown < 0.01 then
            outer:SetVisible(false) inner:SetVisible(false) dots:SetVisible(false)
            return
        end
        local pos = Fx.feet()
        if not pos then return end
        local t = os.clock()
        local shape = CREST_SHAPES[C.CrestShape]
        local r = (2.3 + math.min(Motion.planar, 30) * 0.02) * C.RingSize * (1 + 0.04 * math.sin(t * 2.2))
        local fn = function(u) return colorOf(C.RingMode, C.RingA, C.RingB, 1, u * 2) end
        outer.colorFn, inner.colorFn, dots.colorFn = fn, fn, fn
        local cf = CFrame.new(pos + Vector3.new(0, 0.04, 0))
        outer:SetVisible(true) inner:SetVisible(true) dots:SetVisible(true)
        outer:Update(cf, r, shown * 0.75, 0.06, t * 0.25, shape, 0)
        inner:Update(cf, r * 0.62, shown * 0.55, 0.04, -t * 0.4, shape, 0.3)
        dots:Update(cf, r * 1.18, shown * 0.45, 0.05, t * 0.6, nil, 0.6)
    end)
end

-- ========================================================================
-- ジャンプ / 着地の紋 (地面に紋が開いて広がる)
-- ========================================================================
do
    local pool = {}
    for i = 1, 6 do pool[i] = { loop = newBeamLoop("Burst" .. i, 64, { brightness = 1.8 }), t = 1, active = false } end
    local function burst(pos, radius, life, shape, spinDir)
        for _, b in ipairs(pool) do
            if not b.active then
                b.active, b.t, b.pos, b.radius, b.life, b.shape, b.spin = true, 0, pos, radius, life, shape, spinDir or 1
                b.loop.colorFn = function(u) return colorOf(C.RingFxMode, C.RingFxA, C.RingFxB, 1, u * 2) end
                b.loop:SetVisible(true)
                return
            end
        end
    end
    onStep("bursts", function(dt)
        for _, b in ipairs(pool) do
            if b.active then
                b.t += dt / b.life
                if b.t >= 1 then
                    b.active = false
                    b.loop:SetVisible(false)
                else
                    local k = 1 - (1 - b.t) ^ 3
                    local alpha = (1 - b.t) ^ 1.5
                    b.loop:Update(CFrame.new(b.pos + Vector3.new(0, 0.05, 0)), 0.4 + b.radius * k, alpha, 0.09 * (1 - b.t * 0.6),
                        b.t * 1.4 * b.spin, b.shape, b.t)
                end
            end
        end
    end)
    -- 跳んだ瞬間に「ジャンプ」の知らせが何度か続けて来ることがあるので、
    -- 一度出したら、着地するまで (かつ 0.35 秒は) 次を出さない
    local lastJump, jumpArmed = 0, true
    Char.on(function()
        local hum = Char.hum
        if not hum then return end
        track(hum.StateChanged:Connect(function(_, st)
            if not C.Enabled then return end
            if st == Enum.HumanoidStateType.Landed or st == Enum.HumanoidStateType.Running then jumpArmed = true end
            local pos = Fx.feet()
            if not pos then return end
            if st == Enum.HumanoidStateType.Jumping and C.JumpRing and jumpArmed and os.clock() - lastJump > 0.35 then
                jumpArmed, lastJump = false, os.clock()
                burst(pos, 3.6, 0.7, CREST_SHAPES[C.CrestShape], 1)
            elseif st == Enum.HumanoidStateType.Landed and C.LandRing and Motion.airTime > 0.25 then
                local big = math.min(Motion.airTime, 2)
                burst(pos, 3 + big * 3, 0.6 + big * 0.2, nil, -1)
                burst(pos, 2 + big * 2, 0.8 + big * 0.2, CREST_SHAPES[C.CrestShape], 1)
            end
        end))
    end)
end

-- ========================================================================
-- 粒のオーラ (Crest aura とは別に重ねられる)
-- ========================================================================
do
    Fx.AURAS = { "Sparkle", "Smoke", "Fire", "Stars", "Orbit", "Wisp" }
    local emitters, beads = {}, {}
    local sig
    local function clear()
        for _, e in ipairs(emitters) do e:Destroy() end
        for _, b in ipairs(beads) do b.part:Destroy() end
        table.clear(emitters)
        table.clear(beads)
    end
    onUnload(clear)
    local function emitter(props)
        local e = new("ParticleEmitter", { LockedToPart = false, LightInfluence = 0, Parent = Char.root })
        for k, v in pairs(props) do e[k] = v end
        table.insert(emitters, e)
        return e
    end
    local function bead(size)
        local p = part({ Shape = Enum.PartType.Ball, Size = Vector3.one * size, Transparency = 0.05 })
        local a0 = new("Attachment", { Position = Vector3.new(0, size * 0.45, 0), Parent = p })
        local a1 = new("Attachment", { Position = Vector3.new(0, -size * 0.45, 0), Parent = p })
        local t = new("Trail", { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Lifetime = 0.45, LightEmission = 1,
            Transparency = NumberSequence.new(0.15, 1), WidthScale = NumberSequence.new(1, 0), Parent = p })
        table.insert(beads, { part = p, trail = t })
    end
    local function build()
        clear()
        local style, s = C.AuraStyle, C.AuraSize
        if style == "Sparkle" then
            emitter({ Texture = TEX.sparkle, Speed = NumberRange.new(0.5, 2), SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(1, 1.6),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.3 * s), NumberSequenceKeypoint.new(1, 0) }),
                LightEmission = 1, Drag = 2, RotSpeed = NumberRange.new(-90, 90), Rate = 26 })
        elseif style == "Smoke" then
            emitter({ Texture = TEX.smoke, Speed = NumberRange.new(0.6, 1.6), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30),
                Lifetime = NumberRange.new(1.4, 2.2), Size = NumberSequence.new(1 * s, 3 * s),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.8), NumberSequenceKeypoint.new(1, 1) }),
                RotSpeed = NumberRange.new(-30, 30), Rate = 14, LightEmission = 0.3 })
        elseif style == "Fire" then
            emitter({ Texture = TEX.fire, Speed = NumberRange.new(2, 4), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(15, 15),
                Lifetime = NumberRange.new(0.5, 0.9), Size = NumberSequence.new(1.4 * s, 0), Transparency = NumberSequence.new(0.2, 1),
                LightEmission = 1, Rate = 40 })
        elseif style == "Stars" then
            emitter({ Texture = TEX.spark, Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(0.4, 0.8),
                Size = NumberSequence.new(0.35 * s, 0), Drag = 6, LightEmission = 1, Rate = 30 })
        elseif style == "Orbit" then
            for _ = 1, 6 do bead(0.26 * s) end
        elseif style == "Wisp" then
            for _ = 1, 3 do bead(0.36 * s) end
        end
    end
    local spin = 0
    local moveList, moveCF = {}, {}
    onStep("particle aura", function(dt)
        local on = C.Enabled and C.Aura and C.AuraStyle ~= "Off" and alive()
        local want = on and (C.AuraStyle .. "|" .. C.AuraSize .. "|" .. tostring(Char.model)) or nil
        if want ~= sig then
            sig = want
            if want then build() else clear() end
        end
        if not on then return end
        local col = colorOf(C.AuraMode, C.AuraA, C.AuraB, 1)
        for _, e in ipairs(emitters) do
            e.Color = ColorSequence.new(col, col:Lerp(WHITE, 0.4))
            local base = (C.AuraStyle == "Fire" and 40) or (C.AuraStyle == "Smoke" and 14) or 26
            e.Rate = base * C.AuraRate * (firstPerson() and 0.2 or 1)
        end
        if #beads > 0 then
            spin += dt * (1.6 + Motion.planar * 0.03)
            local root = Char.root.CFrame
            local t = os.clock()
            table.clear(moveList)
            table.clear(moveCF)
            for i, b in ipairs(beads) do
                local cf
                if C.AuraStyle == "Orbit" then
                    local ring = (i % 2 == 0) and 1 or -1
                    local a = spin * ring + i * (math.pi * 2 / 3)
                    local r = 2.2 * C.AuraSize
                    cf = CFrame.new(root.Position + (CFrame.Angles(0, 0, ring * 0.35) * Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)))
                else
                    local k = ((t * 0.25 + i / #beads) % 1)
                    local a = k * math.pi * 6 + i * 2
                    local r = 1.6 * C.AuraSize * (1 - k * 0.4)
                    cf = CFrame.new(root.Position + Vector3.new(math.cos(a) * r, -2.6 + k * 5.4, math.sin(a) * r))
                    b.part.Transparency = 0.05 + 0.9 * math.max(0, (k - 0.75) / 0.25)
                end
                b.part.Color = colorOf(C.AuraMode, C.AuraA, C.AuraB, 1, i * 0.4)
                b.trail.Color = ColorSequence.new(b.part.Color)
                moveList[i], moveCF[i] = b.part, cf
            end
            Workspace:BulkMoveTo(moveList, moveCF, Enum.BulkMoveMode.FireCFrameChanged)
        end
    end)
end


-- ========================================================================
-- Sigil: 足元 (または背中・頭上) に光る紋章。
--   線が交わる所では片方が下をくぐる (編み込み) ので、2 つの三角が組み合わさって見える。
--   線は 3 本重ね: くっきりした芯 / ふんわりしたにじみ / 外へ広がる淡い光
-- ========================================================================
local Sigil = {}
do
    Sigil.STYLES = { "Hexagram", "Pentagram", "Heptagram", "Octagram", "Decagram", "Seal", "Triangle", "Square", "Circle" }
    Sigil.PLACES = { "Ground", "Back", "Above" }

    local anchor = part({ Name = "Sigil", Transparency = 1, Size = Vector3.new(1, 0.05, 1) })
    local lines = {}
    local rings = {}
    for i = 1, 3 do rings[i] = newBeamLoop("SigilRing" .. i, 96, { brightness = 2, emission = 1 }) end
    local ticks = newBeamLoop("SigilTicks", 72, { dashed = true, brightness = 1.6, emission = 1 })
    -- 光は紋より少し上に置く (地面と同じ高さだと、ほとんど照らせない)
    local lightAt = new("Attachment", { Position = Vector3.new(0, 1.4, 0), Parent = anchor })
    local light = new("PointLight", { Brightness = 0, Shadows = false, Parent = lightAt })
    -- 粒は紋の広さの円から昇る (anchor の大きさを紋に合わせる)
    local motes = new("ParticleEmitter", { Texture = TEX.sparkle, Rate = 0, Lifetime = NumberRange.new(1.4, 2.6),
        Speed = NumberRange.new(0.8, 2), Acceleration = Vector3.new(0, 0.6, 0), Drag = 0.4, EmissionDirection = Enum.NormalId.Top,
        SpreadAngle = Vector2.new(8, 8), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
        Size = NumberSequence.new({ KP(0, 0), KP(0.15, 0.28), KP(0.7, 0.18), KP(1, 0) }),
        Transparency = NumberSequence.new({ KP(0, 0.15), KP(0.7, 0.35), KP(1, 1) }),
        LightEmission = 1, LightInfluence = 0, Parent = anchor })
    pcall(function()
        motes.Shape = Enum.ParticleEmitterShape.Disc
        motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        motes.Brightness = 2
    end)

    local function clear()
        for _, l in ipairs(lines) do
            l.core:Destroy() l.glow:Destroy() l.bloom:Destroy() l.a0:Destroy() l.a1:Destroy()
        end
        table.clear(lines)
    end
    onUnload(clear)

    local function build(style, size, gap)
        clear()
        local make = Weave.SHAPES[style] or Weave.SHAPES.Hexagram
        for _, s in ipairs(Weave.segments(make(), gap)) do
            local a0 = new("Attachment", { Position = Vector3.new(s[1].X, 0, s[1].Y) * size, Parent = anchor })
            local a1 = new("Attachment", { Position = Vector3.new(s[2].X, 0, s[2].Y) * size, Parent = anchor })
            local function beam(b)
                return new("Beam", { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 1, LightEmission = 1,
                    LightInfluence = 0, Brightness = b, Parent = anchor })
            end
            table.insert(lines, { a0 = a0, a1 = a1, core = beam(3), glow = beam(1.2), bloom = beam(0.5) })
        end
        anchor.Size = Vector3.new(size * 1.9, 0.05, size * 1.9)
    end

    local shown, spin, lastColor, sig = 0, 0, 0, nil
    onStep("sigil", function(dt)
        shown = damp(shown, (C.Enabled and C.Sigil and alive()) and 1 or 0, 5, dt)
        if shown < 0.01 or not alive() then
            for _, l in ipairs(lines) do l.core.Enabled, l.glow.Enabled, l.bloom.Enabled = false, false, false end
            for _, r in ipairs(rings) do r:SetVisible(false) end
            ticks:SetVisible(false)
            light.Brightness, motes.Rate = 0, 0
            return
        end

        local size = 2.6 * C.SigilSize
        local gap = C.SigilWeave and C.SigilWeaveGap or 0
        local want = C.SigilStyle .. "|" .. size .. "|" .. gap
        if want ~= sig then
            sig = want
            build(C.SigilStyle, size, gap)
        end

        -- 置き場所: 地面 (足元を光線で探す) / 背中 / 頭上
        local t = os.clock()
        spin += dt * C.SigilSpin * 0.35
        local root = Char.root
        local base
        if C.SigilPlace == "Back" then
            base = root.CFrame * CFrame.new(0, 0.6, 1.4) * CFrame.Angles(math.pi / 2, 0, 0)
        elseif C.SigilPlace == "Above" then
            base = CFrame.new(root.Position + Vector3.new(0, 4.2 + math.sin(t * 1.4) * 0.15, 0))
        else
            base = CFrame.new(Fx.feet() + Vector3.new(0, 0.06, 0))
        end
        anchor.CFrame = base * CFrame.Angles(0, spin, 0)

        -- 線: 明るさ (呼吸) と、芯 / にじみ / 淡い光 の幅と濃さ
        local breath = C.SigilPulse and (1 - C.SigilPulseAmp + C.SigilPulseAmp * math.sin(t * C.SigilPulseSpeed)) or 1
        local k = shown * breath * C.SigilBright
        local baseW = 0.12 * C.SigilSize * C.SigilWidth
        local soft = C.SigilGlowSmooth
        local coreW = baseW * C.SigilCoreWidth
        local glowW = baseW * C.SigilGlowWidth * soft
        local bloomW = glowW * (1.2 + 0.6 * soft)
        local coreT = NumberSequence.new(clamp01(1 - k * C.SigilCoreBright / 3))
        local glowA = clamp01(1 - math.min(k * (1 - C.SigilGlowTrans) * C.SigilGlowIntensity / 1.2, 0.98))
        local bloomA = clamp01(1 - math.min(k * 0.25 * C.SigilGlowIntensity, 0.85))
        -- 線の両端だけ少し薄くして、角で重なった所を目立たせない
        local glowT
        if C.SigilSoftEdges then
            local edge = glowA + 0.45 * (1 - glowA)
            local f = math.clamp(0.08 * soft, 0.02, 0.25)
            glowT = NumberSequence.new({ KP(0, edge), KP(f, glowA), KP(1 - f, glowA), KP(1, edge) })
        else
            glowT = NumberSequence.new(glowA)
        end
        local bloomEdge = math.min(bloomA + 0.35, 1)
        local bloomT = NumberSequence.new({ KP(0, bloomEdge), KP(0.15, bloomA), KP(0.85, bloomA), KP(1, bloomEdge) })
        local recolor = t - lastColor > 0.05
        if recolor then lastColor = t end
        for i, l in ipairs(lines) do
            l.core.Enabled, l.glow.Enabled, l.bloom.Enabled = true, C.SigilGlow, C.SigilGlow and C.SigilBloom
            l.core.Transparency, l.glow.Transparency, l.bloom.Transparency = coreT, glowT, bloomT
            l.core.Brightness, l.glow.Brightness, l.bloom.Brightness = C.SigilCoreBright, C.SigilGlowIntensity, C.SigilGlowIntensity * 0.45
            l.core.Width0, l.core.Width1 = coreW, coreW
            l.glow.Width0, l.glow.Width1 = glowW, glowW
            l.bloom.Width0, l.bloom.Width1 = bloomW, bloomW
            if recolor then
                local c = colorOf(C.SigilMode, C.SigilColor, C.SigilColor2, 1, i / #lines)
                l.core.Color = ColorSequence.new(c:Lerp(WHITE, C.SigilCoreWhite))
                l.glow.Color = ColorSequence.new(c)
                l.bloom.Color = l.glow.Color
            end
        end

        -- 外側の円 (1 - 3 本) と目盛り
        local count = C.SigilRings and (tonumber(string.match(tostring(C.SigilRingCount), "%d")) or 1) or 0
        local radii = { C.SigilRingRadius, C.SigilRingRadius2, C.SigilRingRadius3 }
        local ringSpin = spin + t * C.SigilRingSpin * 0.35
        local ringCF = base * CFrame.Angles(0, ringSpin, 0)
        local ringW = baseW * C.SigilRingWidth * 0.85
        local ringFn
        if C.SigilRingMode == "Custom" then
            ringFn = function() return C.SigilRingColor end
        else
            ringFn = function(u) return colorOf(C.SigilMode, C.SigilColor, C.SigilColor2, 1, u) end
        end
        for i, r in ipairs(rings) do
            local vis = i <= count
            r:SetVisible(vis)
            if vis then
                r.colorFn = ringFn
                if r.bright ~= C.SigilRingBright then
                    r.bright = C.SigilRingBright
                    for _, e in ipairs(r.edges) do e.Brightness = 1.1 * C.SigilRingBright end
                end
                r:Update(ringCF, size * radii[i], math.min(k, 1) * math.min(C.SigilRingBright, 1), ringW, 0, nil, i * 0.3)
            end
        end
        local showTicks = count > 0 and (C.SigilRingTicks or C.SigilStyle == "Seal")
        ticks:SetVisible(showTicks)
        if showTicks then
            ticks.colorFn = ringFn
            ticks:Update(ringCF, size * radii[1] * 1.08, math.min(k, 1) * 0.7, ringW * 0.8, -ringSpin * 2, nil, 0)
        end

        -- 地面を照らす光と、昇る光の粒
        local c = colorOf(C.SigilMode, C.SigilColor, C.SigilColor2, 1)
        light.Enabled = C.SigilLight
        light.Color = c
        light.Brightness = C.SigilLightBright * k
        light.Range = C.SigilLightRange + size
        motes.Color = ColorSequence.new(c:Lerp(WHITE, 0.5), c)
        motes.Rate = C.SigilMotes and C.SigilMotesRate * shown or 0
    end)
end

-- ========================================================================
-- 翼: 鳥やコウモリと同じ骨格 (肩 → ひじ → 手首 → 先) を毎フレーム動かし、
--   骨に沿って「光の線 (Beam)」と「半透明の膜 (三角形の板)」を並べる。
--   線は胴体に付けた Attachment なので体と完全に一緒に動き、膜は胴体から見た位置で毎フレーム置き直す。
--   待機: ゆっくり呼吸 / 走る: 後ろへ流れる / 空中: 大きく羽ばたく (打ち下ろしは速く、手首が遅れてしなる)
-- ========================================================================
do
    Fx.WING_STYLES = { "Angel", "Seraph", "Demon", "Ethereal", "Butterfly" }
    local MAXL, MAXT = 190, 70
    local torso
    local lines = {}
    local wedges = {}
    for i = 1, MAXT * 2 do
        wedges[i] = new("WedgePart", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
            Transparency = 1, Size = Vector3.new(0.02, 0.2, 0.2), Material = Enum.Material.Neon, Parent = Folder })
    end
    local function clearLines()
        for _, l in ipairs(lines) do l.a0:Destroy() l.a1:Destroy() l.beam:Destroy() end
        table.clear(lines)
        torso = nil
    end
    onUnload(clearLines)
    local function buildLines(t)
        clearLines()
        torso = t
        for i = 1, MAXL do
            local a0 = new("Attachment", { Name = "LarpWing", Parent = t })
            local a1 = new("Attachment", { Name = "LarpWing", Parent = t })
            local beam = new("Beam", { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 6, Enabled = false,
                LightEmission = 1, LightInfluence = 0, Brightness = 2.2, Parent = t })
            lines[i] = { a0 = a0, a1 = a1, beam = beam }
        end
    end

    -- 1 フレーム分の「描く物」を集める
    local L, T = {}, {}
    local nl, nt = 0, 0
    local function line(p0, p1, w0, w1, alpha, u, curve)
        nl += 1
        local r = L[nl] or {}
        L[nl] = r
        r.p0, r.p1, r.w0, r.w1, r.a, r.u, r.c = p0, p1, w0, w1, alpha, u, curve or 0
    end
    local function tri(a, b, c, alpha, u)
        nt += 1
        local r = T[nt] or {}
        T[nt] = r
        r.a, r.b, r.c, r.al, r.u = a, b, c, alpha, u
    end

    -- 骨格 (翼の平面の 2D。x = 外側, y = 上)
    local function skeleton(open, flap, flapVel, scale)
        local a1 = lerp(-0.5, 0.42, open) + flap * 0.6
        local a2 = a1 + lerp(-2.25, -0.38, open)
        local a3 = a2 + lerp(1.9, 0.14, open) - flapVel * 0.28
        local S = Vector2.zero
        local E = S + Vector2.new(math.cos(a1), math.sin(a1)) * 1.0 * scale
        local W = E + Vector2.new(math.cos(a2), math.sin(a2)) * 1.25 * scale
        local Tp = W + Vector2.new(math.cos(a3), math.sin(a3)) * 1.0 * scale
        return S, E, W, Tp, a1, a2, a3
    end

    -- 2D の点を胴体から見た 3D に (後ろへ少し流し、羽ばたきで前後に倒す)
    local function mapper(side, shoulder, sweep, flap)
        local rot = CFrame.Angles(0, -side * sweep, 0) * CFrame.Angles(0, 0, side * flap) * CFrame.Angles(0.14, 0, 0)
        return function(p, depth)
            return shoulder + rot * Vector3.new(side * p.X, p.Y, depth or 0)
        end
    end
    local function dir2(a) return Vector2.new(math.cos(a), math.sin(a)) end

    -- 天使: 骨 + 初列風切 (手首から扇) + 次列風切 (前腕から下へ) + 雨覆 (付け根の短い羽根) + うっすら光る膜
    local function angel(map, S, E, W, Tp, a2, a3, scale, alpha, fine, noFill)
        local bw = 0.11 * scale
        line(map(S), map(E), bw * 1.3, bw, alpha, 0)
        line(map(E), map(W), bw, bw * 0.8, alpha, 0.2)
        line(map(W), map(Tp), bw * 0.8, bw * 0.3, alpha, 0.35)
        local prim, sec = fine and 14 or 10, fine and 12 or 9
        local tips = {}
        -- 初列風切: 先ほど長く、手首から外下へ扇に開く
        for i = 1, prim do
            local u = (i - 1) / (prim - 1)
            local base = W:Lerp(Tp, u * 0.85)
            local ang = a3 - lerp(0.15, 1.35, u)
            local len = lerp(2.4, 1.5, u) * scale
            local tip = base + dir2(ang) * len
            line(map(base, 0.01 * i), map(tip, 0.01 * i), (fine and 0.05 or 0.16) * scale, 0.01, alpha * (0.95 - u * 0.25), 0.4 + u * 0.3, 0.35 * scale)
            tips[#tips + 1] = tip
        end
        -- 次列風切: 前腕から真下寄りに
        local stips = {}
        for i = 1, sec do
            local u = (i - 1) / (sec - 1)
            local base = W:Lerp(E, u)
            local ang = a2 - lerp(1.45, 1.75, u)
            local len = lerp(1.55, 1.25, u) * scale
            local tip = base + dir2(ang) * len
            line(map(base, 0.02), map(tip, 0.02), (fine and 0.045 or 0.15) * scale, 0.01, alpha * 0.85, 0.6 + u * 0.3, 0.25 * scale)
            stips[#stips + 1] = tip
        end
        -- 雨覆: 前の縁を覆う短い羽根
        if not fine then
            for i = 1, 6 do
                local u = (i - 1) / 5
                local base = S:Lerp(E, u)
                local tip = base + dir2(lerp(-1.6, -1.35, u)) * 0.55 * scale
                line(map(base, 0.035), map(tip, 0.035), 0.12 * scale, 0.02, alpha * 0.7, 0.8, 0.1)
            end
        end
        -- 膜: 骨と羽先のあいだを、ごく淡い光で埋める (羽の形がふんわり浮かぶ)
        if noFill then return end
        local fa = alpha * (fine and 0.06 or 0.12)
        for i = 1, #tips - 1 do tri(map(W), map(tips[i]), map(tips[i + 1]), fa, 0.4) end
        tri(map(W), map(tips[#tips]), map(stips[1]), fa, 0.5)
        for i = 1, #stips - 1 do tri(map(W:Lerp(E, (i - 1) / (#stips - 1))), map(stips[i]), map(stips[i + 1]), fa, 0.6) end
        tri(map(S), map(E), map(stips[#stips]), fa, 0.8)
    end

    -- 悪魔: 太い骨と、手首から伸びる 4 本の指。指のあいだに膜を張り、縁は弧で結ぶ
    local function demon(map, S, E, W, Tp, a3, scale, alpha)
        local bw = 0.16 * scale
        line(map(S), map(E), bw * 1.2, bw, alpha, 0)
        line(map(E), map(W), bw, bw * 0.8, alpha, 0.15)
        local fingers = {}
        for i = 1, 4 do
            local u = (i - 1) / 3
            local ang = a3 - lerp(0, 1.55, u)
            local len = lerp(2.5, 1.7, u) * scale
            local tip = W + dir2(ang) * len
            line(map(W), map(tip), bw * 0.7, 0.01, alpha, 0.3 + u * 0.2)
            fingers[i] = tip
        end
        -- 骨の先の小さな爪
        line(map(W), map(W + dir2(a3 + 0.9) * 0.35 * scale), 0.08 * scale, 0.005, alpha, 0.1)
        -- 膜 (少し暗くして、縁だけ明るく)
        local ma = alpha * 0.32
        for i = 1, 3 do tri(map(W, 0.01), map(fingers[i], 0.01), map(fingers[i + 1], 0.01), ma, 0.5 + i * 0.1) end
        tri(map(E, 0.01), map(W, 0.01), map(fingers[4], 0.01), ma, 0.8)
        local belly = S + Vector2.new(0.2, -1.6) * scale
        tri(map(S, 0.01), map(E, 0.01), map(belly, 0.01), ma, 0.9)
        tri(map(E, 0.01), map(fingers[4], 0.01), map(belly, 0.01), ma, 0.9)
        for i = 1, 3 do line(map(fingers[i]), map(fingers[i + 1]), 0.05 * scale, 0.05 * scale, alpha * 0.8, 0.6, -0.35 * scale) end
        line(map(fingers[4]), map(belly), 0.05 * scale, 0.05 * scale, alpha * 0.8, 0.7, -0.3 * scale)
    end

    -- 蝶: 上と下の 2 枚の羽を、扇形の膜と縁の線で
    local function butterfly(map, scale, alpha, open, flap)
        local lobes = {
            { from = 0.35, to = 1.25, len = 2.4, n = 9 },
            { from = -0.35, to = -1.35, len = 1.7, n = 7 },
        }
        local spread = lerp(0.6, 1, open) + flap * 0.8
        for li, lb in ipairs(lobes) do
            local prev
            local O = Vector2.new(0.05, li == 1 and 0.1 or -0.05)
            for i = 1, lb.n do
                local u = (i - 1) / (lb.n - 1)
                local ang = lerp(lb.from, lb.to, u) * spread
                -- 端ほど丸く短く (羽の丸い輪郭)
                local len = lb.len * scale * (0.55 + 0.45 * math.sin(u * math.pi) ^ 0.6)
                local p = O + dir2(ang) * len
                if prev then
                    tri(map(O), map(prev), map(p), alpha * 0.22, 0.3 + li * 0.25 + u * 0.1)
                    line(map(prev), map(p), 0.06 * scale, 0.06 * scale, alpha, 0.2 + li * 0.3)
                end
                -- 翅脈
                if i % 2 == 1 then line(map(O), map(p), 0.025 * scale, 0.01, alpha * 0.6, 0.5) end
                prev = p
            end
        end
    end

    -- 3 点の三角形を 2 枚のくさびで埋める (胴体から見た CFrame と大きさを返す)
    local function triangle(a, b, c)
        local ab, ac, bc = b - a, c - a, c - b
        local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
        if abd > acd and abd > bcd then
            c, a = a, c
        elseif acd > bcd and acd > abd then
            a, b = b, a
        end
        ab, ac, bc = b - a, c - a, c - b
        local right = ac:Cross(ab)
        if right.Magnitude < 1e-6 then return nil end
        right = right.Unit
        local up = bc:Cross(right).Unit
        local back = bc.Unit
        local height = math.abs(ab:Dot(up))
        return CFrame.fromMatrix((a + b) / 2, right, up, back), Vector3.new(0.02, math.max(height, 0.01), math.max(math.abs(ab:Dot(back)), 0.01)),
            CFrame.fromMatrix((a + c) / 2, -right, up, -back), Vector3.new(0.02, math.max(height, 0.01), math.max(math.abs(ac:Dot(back)), 0.01))
    end

    local open, phase, flapVel, flapK = 0.8, 0, 0, 0
    local shown = 0
    local movers, movCF = {}, {}
    local drips
    local auras = {}
    local auraStyle
    Fx.WING_AURAS = { "Haze", "Sparkle", "Flame", "Electric", "Smoke" }
    -- オーラの種類ごとの粒の設定
    local AURA = {
        Haze = { tex = TEX.smoke, life = NumberRange.new(0.6, 1.1), speed = NumberRange.new(0.3, 0.9), size = { 0.5, 1.2, 1.6 }, tr = { 1, 0.8, 1 }, acc = Vector3.new(0, 1.4, 0), rate = 5 },
        Sparkle = { tex = TEX.sparkle, life = NumberRange.new(0.7, 1.4), speed = NumberRange.new(0.4, 1.2), size = { 0, 0.22, 0 }, tr = { 0.1, 0.2, 1 }, acc = Vector3.new(0, 1, 0), rate = 6 },
        Flame = { tex = TEX.fire, life = NumberRange.new(0.35, 0.6), speed = NumberRange.new(1.2, 2.4), size = { 0.7, 0.5, 0 }, tr = { 0.3, 0.4, 1 }, acc = Vector3.new(0, 4, 0), rate = 9 },
        Electric = { tex = TEX.spark, life = NumberRange.new(0.12, 0.25), speed = NumberRange.new(3, 6), size = { 0.3, 0.15, 0 }, tr = { 0, 0.2, 1 }, acc = Vector3.zero, rate = 10 },
        Smoke = { tex = TEX.smoke, life = NumberRange.new(1.2, 2), speed = NumberRange.new(0.2, 0.6), size = { 0.8, 2, 2.8 }, tr = { 1, 0.85, 1 }, acc = Vector3.new(0, 0.8, 0), rate = 3 },
    }
    local function styleAura(name)
        local d = AURA[name] or AURA.Haze
        for _, a in ipairs(auras) do
            local e = a.e
            e.Texture, e.Lifetime, e.Speed, e.Acceleration = d.tex, d.life, d.speed, d.acc
            e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, d.size[1]), NumberSequenceKeypoint.new(0.4, d.size[2]), NumberSequenceKeypoint.new(1, d.size[3]) })
            e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, d.tr[1]), NumberSequenceKeypoint.new(0.3, d.tr[2]), NumberSequenceKeypoint.new(1, d.tr[3]) })
            e.Drag = name == "Electric" and 6 or 1.5
        end
    end
    onStep("wings", function(dt)
        local on = C.Enabled and C.Wings and alive()
        local t0 = Char.model and (Char.model:FindFirstChild("UpperTorso") or Char.model:FindFirstChild("Torso"))
        shown = damp(shown, (on and not firstPerson()) and 1 or 0, 5, dt)
        if shown < 0.01 or not t0 then
            if torso then clearLines() auras = {} end
            for _, w in ipairs(wedges) do if w.Transparency < 1 then w.Transparency = 1 end end
            if drips then drips.Rate = 0 end
            return
        end
        if torso ~= t0 or #lines == 0 then
            buildLines(t0)
            drips = new("ParticleEmitter", { Texture = TEX.sparkle, Rate = 0, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.2, 0.8),
                Acceleration = Vector3.new(0, -1.5, 0), SpreadAngle = Vector2.new(180, 180), LightEmission = 1, LightInfluence = 0,
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.14), NumberSequenceKeypoint.new(1, 0) }),
                Parent = t0 })
            table.insert(lines, { a0 = drips, a1 = drips, beam = drips, isDrip = true })
            -- 翼のオーラ: 羽先のあたりに置いた点から、霞・光の粒・炎・電気が立ちのぼる
            auras = {}
            for i = 1, 10 do
                local a = new("Attachment", { Name = "LarpWingAura", Parent = t0 })
                local haze = new("ParticleEmitter", { Rate = 0, LightEmission = 1, LightInfluence = 0, Rotation = NumberRange.new(0, 360),
                    RotSpeed = NumberRange.new(-40, 40), SpreadAngle = Vector2.new(180, 180), Parent = a })
                table.insert(auras, { att = a, e = haze })
                table.insert(lines, { a0 = a, a1 = a, beam = haze, isDrip = true })
            end
            auraStyle = nil
        end

        -- 動き: 空中で大きく羽ばたき、地上では呼吸。走るほど少し畳んで後ろへ流す
        local air = not Motion.grounded and Motion.airTime > 0.12
        open = damp(open, air and 1 or math.clamp(0.88 - Motion.planar / 110, 0.7, 0.88), 3, dt)
        flapK = damp(flapK, air and C.WingFlap or 0.06, 3, dt)
        phase += dt * (air and 6.4 or 1.3)
        local flap = (math.sin(phase) + 0.22 * math.sin(2 * phase)) * 0.5 * flapK
        flapVel = math.cos(phase) * 0.5 * flapK
        local sweep = lerp(0.9, 0.32, open) + math.min(Motion.planar, 40) * 0.008

        nl, nt = 0, 0
        local scale = C.WingSize
        local back = t0.Size.Z * 0.5 + 0.06
        local sy = t0.Size.Y * 0.3
        local alpha = shown
        local style = C.WingStyle
        for _, side in ipairs({ -1, 1 }) do
            if style == "Seraph" then
                -- 3 対: 上の大きな翼、真ん中、下の小さな翼
                local pairs3 = { { y = 0.15, s = 1, b = 0.25 }, { y = -0.25, s = 0.8, b = -0.15 }, { y = -0.65, s = 0.6, b = -0.55 } }
                for pi, pr in ipairs(pairs3) do
                    local S, E, W, Tp, _, a2, a3 = skeleton(open, flap * (1 - pi * 0.15), flapVel, scale * pr.s)
                    -- 翼の平面の中で少し回して、上・中・下に向きを分ける
                    local m0 = mapper(side, Vector3.new(side * 0.25, sy + pr.y, back + pi * 0.03), sweep, flap)
                    local cb, sb = math.cos(pr.b), math.sin(pr.b)
                    local map = function(p, d) return m0(Vector2.new(p.X * cb - p.Y * sb, p.X * sb + p.Y * cb), d) end
                    -- 膜はいちばん上の翼だけ (三角形の数を抑える)
                    angel(map, S, E, W, Tp, a2, a3, scale * pr.s, alpha * (1 - (pi - 1) * 0.15), true, pi > 1)
                end
            else
                local S, E, W, Tp, _, a2, a3 = skeleton(open, flap, flapVel, scale)
                local map = mapper(side, Vector3.new(side * 0.25, sy, back), sweep, flap)
                if style == "Demon" then
                    demon(map, S, E, W, Tp, a3, scale, alpha)
                elseif style == "Butterfly" then
                    butterfly(mapper(side, Vector3.new(side * 0.15, sy - 0.1, back), 0.35, flap), scale, alpha, open, flap)
                else
                    angel(map, S, E, W, Tp, a2, a3, scale, alpha, style == "Ethereal")
                end
            end
        end

        -- 色: 根元ほど白く、先へ行くほどテーマの色に
        local now = os.clock()
        local mode = C.WingMode
        local n = 0
        for _, l in ipairs(lines) do
            if not l.isDrip then
                n += 1
                local r = L[n]
                if n <= nl and r then
                    l.beam.Enabled = true
                    l.a0.Position, l.a1.Position = r.p0, r.p1
                    l.beam.Width0, l.beam.Width1 = r.w0, r.w1
                    l.beam.CurveSize0, l.beam.CurveSize1 = r.c, r.c * 0.4
                    local c = colorOf(mode, C.WingColor, C.WingColor2, 1, r.u * 2)
                    local wave = 0.8 + 0.2 * math.sin(now * 2.2 - r.u * 4)
                    l.beam.Color = ColorSequence.new(c:Lerp(WHITE, 0.55), c)
                    l.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - r.a * 0.95 * wave), NumberSequenceKeypoint.new(1, 1 - r.a * 0.35) })
                    l.beam.Brightness = C.WingGlow * 2.4
                else
                    l.beam.Enabled = false
                end
            end
        end
        -- 膜 (三角形)。胴体から見た位置で作って、世界の位置へ
        local tcf = t0.CFrame
        local count = 0
        local mat = (style == "Demon") and Enum.Material.ForceField or Enum.Material.Neon
        for i = 1, MAXT do
            local w1, w2 = wedges[i * 2 - 1], wedges[i * 2]
            local r = T[i]
            if i <= nt and r and C.WingFill then
                local c1, s1, c2, s2 = triangle(r.a, r.b, r.c)
                if c1 then
                    local c = colorOf(mode, C.WingColor, C.WingColor2, 1, r.u * 2)
                    if style == "Demon" then c = c:Lerp(BLACK, 0.35) end
                    for _, pair in ipairs({ { w1, c1, s1 }, { w2, c2, s2 } }) do
                        local w = pair[1]
                        if w.Material ~= mat then w.Material = mat end
                        w.Size = pair[3]
                        w.Color = c
                        w.Transparency = 1 - r.al
                        count += 1
                        movers[count], movCF[count] = w, tcf * pair[2]
                    end
                else
                    w1.Transparency, w2.Transparency = 1, 1
                end
            elseif w1.Transparency < 1 then
                w1.Transparency, w2.Transparency = 1, 1
            end
        end
        for i = count + 1, #movers do movers[i], movCF[i] = nil, nil end
        if count > 0 then Workspace:BulkMoveTo(movers, movCF, Enum.BulkMoveMode.FireCFrameChanged) end
        -- オーラ: 羽根の先から 10 か所を選んで、そこから粒を出す
        if #auras > 0 then
            if auraStyle ~= C.WingAuraStyle then
                auraStyle = C.WingAuraStyle
                styleAura(auraStyle)
            end
            local d = AURA[auraStyle] or AURA.Haze
            local onA = C.WingAura and nl > 0
            for k, a in ipairs(auras) do
                if onA then
                    local r = L[math.clamp(math.floor(k / #auras * nl + 0.5), 1, nl)]
                    a.att.Position = r.p1:Lerp(r.p0, 0.25)
                    local c = colorOf(mode, C.WingColor, C.WingColor2, 1, k / #auras)
                    a.e.Color = ColorSequence.new(c:Lerp(WHITE, 0.4), c)
                    a.e.Rate = d.rate * C.WingAuraRate * shown * (air and 1.8 or 1)
                else
                    a.e.Rate = 0
                end
            end
        end
        if drips then
            local c = colorOf(mode, C.WingColor, C.WingColor2, 1)
            drips.Color = ColorSequence.new(c:Lerp(WHITE, 0.5), c)
            drips.Rate = (C.WingMotes and (air and 16 or 5) or 0) * shown
        end
    end)
end

-- ========================================================================
-- 雨 / 雪 (実体のある細い粒をカメラのまわりで降らせる。どの環境でも確実に見える)
-- ========================================================================
do
    local N = 180
    local drops = {}
    for i = 1, N do
        drops[i] = { part = part({ Name = "Drop", Transparency = 1, Material = Enum.Material.Glass, Size = Vector3.new(0.05, 1.6, 0.05) }), pos = nil }
    end
    local splashes = {}
    for i = 1, 24 do
        splashes[i] = { part = part({ Name = "Splash", Shape = Enum.PartType.Cylinder, Transparency = 1, Material = Enum.Material.ForceField,
            Size = Vector3.new(0.02, 0.2, 0.2), Color = WHITE }), t = 1 }
    end
    local splashIdx = 0
    local function splash(p)
        splashIdx = splashIdx % #splashes + 1
        local s = splashes[splashIdx]
        s.t, s.pos = 0, p
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local mode
    local parts, cfs = {}, {}
    local function respawn(d, cam, top)
        local a = math.random() * math.pi * 2
        local r = math.sqrt(math.random()) * 42
        local c = cam.Position
        d.pos = Vector3.new(c.X + math.cos(a) * r, c.Y + (top and (20 + math.random() * 24) or (math.random() * 44 - 14)), c.Z + math.sin(a) * r)
        d.ph = math.random() * 6.3
    end
    onStep("rain", function(dt)
        local cam = camera()
        local want = (C.Enabled and C.World and (C.Weather == "Rain" or C.Weather == "Snow") and cam) and C.Weather or nil
        if want ~= mode then
            mode = want
            for _, d in ipairs(drops) do
                d.part.Transparency = 1
                d.pos = nil
                if want == "Snow" then
                    d.part.Size, d.part.Material, d.part.Shape = Vector3.one * 0.2, Enum.Material.SmoothPlastic, Enum.PartType.Ball
                elseif want == "Rain" then
                    d.part.Shape, d.part.Size, d.part.Material = Enum.PartType.Block, Vector3.new(0.045, 1.7, 0.045), Enum.Material.Glass
                end
            end
        end
        if not mode then return end
        local ccf = cam.CFrame
        local count = math.clamp(math.floor(N * C.WeatherDensity / 3 * 2), 20, N)
        local wind = Vector3.new(C.Wind * 14, 0, C.Wind * 5)
        rp.FilterDescendantsInstances = { Folder, Char.model }
        local n = 0
        for i, d in ipairs(drops) do
            if i > count then
                d.part.Transparency = 1
            else
                if not d.pos then respawn(d, ccf, false) end
                local vel
                if mode == "Rain" then
                    vel = Vector3.new(0, -78, 0) + wind
                else
                    vel = Vector3.new(math.sin(os.clock() * 0.8 + d.ph) * 1.2, -4.5, math.cos(os.clock() * 0.6 + d.ph) * 1.2) + wind * 0.25
                end
                d.pos += vel * dt
                -- カメラより下へ行ったら上へ戻す。雨は 6 粒に 1 粒、地面で小さく跳ねる
                if d.pos.Y < ccf.Position.Y - 16 or (d.pos - ccf.Position).Magnitude > 60 then
                    if mode == "Rain" and i % 6 == 0 then
                        local hit = Workspace:Raycast(d.pos + Vector3.new(0, 20, 0), Vector3.new(0, -40, 0), rp)
                        if hit then splash(hit.Position) end
                    end
                    respawn(d, ccf, true)
                end
                n += 1
                parts[n] = d.part
                if mode == "Rain" then
                    cfs[n] = CFrame.lookAt(d.pos, d.pos + vel) * CFrame.Angles(math.pi / 2, 0, 0)
                    d.part.Transparency = 0.45
                    d.part.Color = rgb(210, 226, 255)
                else
                    cfs[n] = CFrame.new(d.pos)
                    d.part.Transparency = 0.08
                    d.part.Color = WHITE
                end
            end
        end
        for i = n + 1, #parts do parts[i], cfs[i] = nil, nil end
        if n > 0 then Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
        for _, s in ipairs(splashes) do
            if s.t < 1 then
                s.t = math.min(s.t + dt / 0.35, 1)
                local k = 1 - (1 - s.t) ^ 2
                s.part.Size = Vector3.new(0.02, 0.2 + k * 1.4, 0.2 + k * 1.4)
                s.part.CFrame = CFrame.new(s.pos + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, 0, math.pi / 2)
                s.part.Transparency = 0.3 + 0.7 * s.t
            elseif s.part.Transparency < 1 then
                s.part.Transparency = 1
            end
        end
    end)
    onUnload(function() for _, d in ipairs(drops) do d.part:Destroy() end end)
end

-- ========================================================================
-- 体の素材を変える時は、上に重なっている模様 (SurfaceAppearance・服・メッシュの模様) をいったん外す
--   (外さないと Neon / Glass / ForceField に変えても見た目が変わらない)
-- ========================================================================
do
    local stash = {} -- [物] = { 元の親 } / [MeshPart] = { TextureID }
    local active = false
    local function restore()
        for o, v in pairs(stash) do
            pcall(function()
                if v.parent then o.Parent = v.parent end
                if v.texture then o.TextureID = v.texture end
            end)
        end
        table.clear(stash)
        active = false
    end
    onUnload(restore)
    Char.on(function() table.clear(stash) active = false end)
    local nextScan = 0
    onStep("body textures", function()
        local want = C.Enabled and alive() and C.StripTextures and (C.SelfMaterial ~= "Off" or C.SelfColorMode ~= "Off")
        if not want then
            if active then restore() end
            return
        end
        active = true
        if os.clock() < nextScan then return end
        nextScan = os.clock() + 0.5
        for _, d in ipairs(Char.model:GetDescendants()) do
            if not stash[d] then
                if d:IsA("SurfaceAppearance") or d:IsA("Clothing") or d:IsA("ShirtGraphic") then
                    stash[d] = { parent = d.Parent }
                    pcall(function() d.Parent = nil end)
                elseif d:IsA("MeshPart") and d.TextureID ~= "" and not d:FindFirstAncestorOfClass("Accessory") then
                    local tex = d.TextureID
                    if pcall(function() d.TextureID = "" end) then stash[d] = { texture = tex } end
                end
            end
        end
    end)
end

-- ========================================================================
-- HUD: 背景の箱を使わず、細い文字と線だけ。
--   「HUD を動かす」を ON にすると、各 HUD に枠が出て、好きな所へドラッグできる (真ん中に吸い付く)。
--   動かした位置は LarpHUB/hud.json に保存され、次回もそこに出る
-- ========================================================================
local Layout = { items = {}, edit = false }
do
    local PATH = FOLDER .. "/hud.json"
    local saved = readJson(PATH) or {}
    local guide = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 60, Parent = Gui })
    local function save()
        local out = {}
        for name, it in pairs(Layout.items) do
            if it.moved then out[name] = { it.frame.Position.X.Scale, it.frame.Position.Y.Scale } end
        end
        writeJson(PATH, out)
    end
    function Layout.add(name, label, frame)
        local it = { frame = frame, default = frame.Position, moved = false }
        Layout.items[name] = it
        if saved[name] then
            frame.Position = UDim2.fromScale(saved[name][1], saved[name][2])
            it.moved = true
        end
        -- 編集の時だけ出る枠 (ここをつかんで動かす)
        local h = new("TextButton", { Position = UDim2.fromOffset(-8, -8), Size = UDim2.new(1, 16, 1, 16), BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.95, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 50, Parent = frame })
        new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = h })
        local st = new("UIStroke", { Color = WHITE, Transparency = 0.55, Thickness = 1, Parent = h })
        new("TextLabel", { Position = UDim2.fromOffset(6, -16), Size = UDim2.fromOffset(160, 14), BackgroundTransparency = 1, Text = string.upper(label),
            FontFace = FONT.Bold, TextSize = 9, TextColor3 = WHITE, TextTransparency = 0.3, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 51, Parent = h })
        it.handle = h
        local dragging, start, startPx
        h.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            dragging = true
            start = Vector2.new(input.Position.X, input.Position.Y)
            startPx = frame.AbsolutePosition + frame.AbsoluteSize * frame.AnchorPoint
            st.Transparency = 0.1
        end)
        track(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local cam = camera()
            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
            local px = startPx + (Vector2.new(input.Position.X, input.Position.Y) - start)
            -- 画面の真ん中の近くでは吸い付く
            local snap = math.abs(px.X - vp.X / 2) < 10
            if snap then px = Vector2.new(vp.X / 2, px.Y) end
            guide.BackgroundTransparency = snap and 0.6 or 1
            px = Vector2.new(math.clamp(px.X, 0, vp.X), math.clamp(px.Y, 0, vp.Y))
            frame.Position = UDim2.fromScale(px.X / vp.X, px.Y / vp.Y)
            it.moved = true
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                st.Transparency = 0.55
                guide.BackgroundTransparency = 1
                save()
            end
        end))
        return it
    end
    function Layout.setEdit(on)
        Layout.edit = on
        for _, it in pairs(Layout.items) do it.handle.Visible = on end
    end
    function Layout.reset()
        for _, it in pairs(Layout.items) do
            it.frame.Position = it.default
            it.moved = false
        end
        save()
    end
    -- 編集中は、OFF の HUD も置き場所を決められるように出しておく
    function Layout.show(frame, on) frame.Visible = on or Layout.edit end
end

local function hudText(props)
    -- 明るい場所でも読めるよう、ほとんど見えないくらいの薄い縁
    local base = { BackgroundTransparency = 1, FontFace = FONT.Medium, TextColor3 = WHITE, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextStrokeColor3 = BLACK, TextStrokeTransparency = 0.82, Parent = Gui }
    for k, v in pairs(props) do base[k] = v end
    return new("TextLabel", base)
end
local function hairline(props)
    local f = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = Gui })
    for k, v in pairs(props) do f[k] = v end
    return f
end

-- ========================================================================
-- ロゴ: Roblox にアップロードした LarpHUB のロゴを、メニューと HUD に出す。
--   画像が読み込めるまでは、編み込みの六芒星を線で描いて代わりにする
-- ========================================================================
local Logo = { asset = "rbxthumb://type=Asset&id=" .. URLS.LogoId .. "&w=420&h=420" }
do
    -- 線で描く代わりのロゴ (編み込みの六芒星)
    local function drawn(parent, px, thick)
        local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = parent })
        local r = px * 0.46
        local c = Vector2.new(px / 2, px / 2)
        for _, s in ipairs(Weave.segments(Weave.SHAPES.Hexagram(), 0.14)) do
            local a = c + Vector2.new(s[1].X, -s[1].Y) * r
            local b = c + Vector2.new(s[2].X, -s[2].Y) * r
            local d = b - a
            new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2),
                Size = UDim2.fromOffset(d.Magnitude + thick * 0.4, thick), Rotation = math.deg(math.atan2(d.Y, d.X)),
                BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = f })
        end
        return f
    end

    -- HUD の中に置くロゴ。画像が読み込めたら、線のロゴと入れ替える
    function Logo.place(parent, px)
        local h = new("Frame", { Size = UDim2.fromOffset(px, px), BackgroundTransparency = 1, Parent = parent })
        local img = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
            Image = Logo.asset, Parent = h })
        local fb = drawn(h, px, math.max(1.5, px / 14))
        local function check() fb.Visible = not img.IsLoaded end
        img:GetPropertyChangedSignal("IsLoaded"):Connect(check)
        check()
        return h
    end
end
-- ---- 透かし: 左上にロゴと「LarpHUB」、小さく fps / ms / 時刻 ----
do
    local wm = new("Frame", { Position = UDim2.fromOffset(22, 18), Size = UDim2.fromOffset(230, 34), BackgroundTransparency = 1, Parent = Gui })
    local mark = Logo.place(wm, 30)
    mark.Position = UDim2.fromOffset(0, 2)
    hudText({ Position = UDim2.fromOffset(40, 1), Size = UDim2.fromOffset(180, 18), Text = "LarpHUB", FontFace = FONT.Bold, TextSize = 15, Parent = wm })
    local stats = hudText({ Position = UDim2.fromOffset(40, 18), Size = UDim2.fromOffset(180, 14), Text = "", TextSize = 11, TextTransparency = 0.35, Parent = wm })
    Layout.add("watermark", "watermark", wm)
    local acc, frames = 0, 0
    onStep("watermark", function(dt)
        Layout.show(wm, C.Enabled and C.Watermark)
        if not wm.Visible then return end
        frames += 1
        acc += dt
        if acc >= 0.5 then
            local fps = frames / acc
            frames, acc = 0, 0
            local ping = 0
            pcall(function() ping = LocalPlayer:GetNetworkPing() * 1000 end)
            stats.Text = string.format("%d fps   %d ms   %s", math.floor(fps + 0.5), math.floor(ping + 0.5), os.date("%H:%M"))
        end
    end)
end

-- ---- 速さ (velocity): 細い棒グラフだけ。右から新しい棒が流れ込み、左へ滑って消えていく ----
--   棒の高さ = その時の速さ。空中にいた所の棒はテーマの色、いちばん新しい棒が明るい。右端の小さな数字が今の速さ
do
    local N = 46
    local STEP = 5
    local W, H = N * STEP, 30
    local v = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(W + 34, H + 6), BackgroundTransparency = 1, Parent = Gui })
    -- 下の基準線
    hairline({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(0, H + 1), Size = UDim2.fromOffset(W, 1), BackgroundTransparency = 0.88, Parent = v })
    local bars, hist, air, shown = {}, {}, {}, {}
    for i = 1, N + 1 do
        bars[i] = hairline({ AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(2, 1), Parent = v })
        new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bars[i] })
        hist[i], air[i], shown[i] = 0, false, 0
    end
    local num = hudText({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(W + 8, H), Size = UDim2.fromOffset(30, 12), Text = "0",
        FontFace = FONT.Bold, TextSize = 11, TextTransparency = 0.25, Parent = v })
    Layout.add("velocity", "velocity", v)

    local SAMPLE = 0.07
    local acc, live, liveShown = 0, 0, 0
    onStep("velocity hud", function(dt)
        Layout.show(v, C.Enabled and C.Speedo)
        if not v.Visible then return end
        local max = math.max(C.SpeedoMax, 1)
        live = clamp01(Motion.planar / max)
        -- 一定の間隔で新しい棒を足し、そのあいだは少しずつ左へ滑らせる (カクカクせずに流れる)
        acc += dt
        while acc >= SAMPLE do
            acc -= SAMPLE
            table.remove(hist, 1)
            table.insert(hist, live)
            table.remove(air, 1)
            table.insert(air, not Motion.grounded)
            table.remove(shown, 1)
            table.insert(shown, shown[#shown] or 0)
        end
        local frac = acc / SAMPLE
        local accent = tone(0.1, 0.05)
        liveShown = damp(liveShown, live, 14, dt)
        for i, b in ipairs(bars) do
            local target = (i == #bars) and liveShown or hist[i]
            shown[i] = damp(shown[i], target, 18, dt)
            local h = math.max(1, shown[i] * H)
            local x = (i - 1 - frac) * STEP + 1
            b.Position = UDim2.fromOffset(x, H)
            b.Size = UDim2.fromOffset(2, h)
            -- 左の古い棒ほど薄く。新しい棒ほど白く明るい
            local age = (i - 1 - frac) / N
            local fadeIn = math.clamp(x / (STEP * 6), 0, 1)
            b.BackgroundTransparency = 1 - fadeIn * (0.18 + 0.7 * age ^ 1.6)
            b.BackgroundColor3 = air[i] and accent or WHITE:Lerp(accent, shown[i] * 0.35)
        end
        num.Text = tostring(math.floor(Motion.planar + 0.5))
        num.Position = UDim2.fromOffset(W + 8, H - math.min(liveShown * H, H - 12))
    end)
end
-- ---- キー: 線だけの小さな四角。押すと白く満ちる ----
do
    local keys = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 22, 1, -26), Size = UDim2.fromOffset(108, 74), BackgroundTransparency = 1, Parent = Gui })
    local K = {}
    local function key(name, x, y, w, label)
        local f = new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 22), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = keys })
        new("UICorner", { CornerRadius = UDim.new(0, 6), Parent = f })
        local st = new("UIStroke", { Color = WHITE, Transparency = 0.7, Thickness = 1, Parent = f })
        local l = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = label or name, FontFace = FONT.Bold, TextSize = 10,
            TextColor3 = WHITE, TextTransparency = 0.3, Parent = f })
        K[name] = { f = f, st = st, l = l, k = 0 }
    end
    key("W", 38, 0, 32)
    key("A", 2, 26, 32)
    key("S", 38, 26, 32)
    key("D", 74, 26, 32)
    key("Space", 2, 52, 104, "space")
    Layout.add("keys", "keys", keys)
    onStep("keys hud", function(dt)
        Layout.show(keys, C.Enabled and C.Keys)
        if not keys.Visible then return end
        for name, k in pairs(K) do
            local down = UserInputService:IsKeyDown(Enum.KeyCode[name])
            k.k = damp(k.k, down and 1 or 0, 24, dt)
            k.f.BackgroundTransparency = 1 - 0.9 * k.k
            k.st.Transparency = 0.7 - 0.6 * k.k
            k.l.TextColor3 = WHITE:Lerp(BLACK, k.k)
            k.l.TextTransparency = 0.3 * (1 - k.k)
        end
    end)
end

-- ---- 記録: 右上に小さな行。数字は右寄せ、名前は薄く ----
do
    local ses = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 86), Size = UDim2.fromOffset(150, 72), BackgroundTransparency = 1, Parent = Gui })
    local rows = {}
    for i, n in ipairs({ "time", "distance", "jumps", "top" }) do
        hudText({ Position = UDim2.fromOffset(0, (i - 1) * 18), Size = UDim2.fromOffset(70, 16), Text = n, TextSize = 11, TextTransparency = 0.5, Parent = ses })
        rows[n] = hudText({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, (i - 1) * 18), Size = UDim2.fromOffset(80, 16), Text = "0",
            FontFace = FONT.Bold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = ses })
    end
    Layout.add("session", "session", ses)
    local started = os.clock()
    local dist, jumps, top = 0, 0, 0
    Char.on(function()
        if Char.hum then track(Char.hum.StateChanged:Connect(function(_, st) if st == Enum.HumanoidStateType.Jumping then jumps += 1 end end)) end
    end)
    onStep("session hud", function(dt)
        if alive() then
            dist += Motion.planar * dt
            top = math.max(top, Motion.planar)
        end
        Layout.show(ses, C.Enabled and C.Session)
        if not ses.Visible then return end
        local s = math.floor(os.clock() - started)
        rows.time.Text = string.format("%d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
        rows.distance.Text = string.format("%.1fk", dist / 1000)
        rows.jumps.Text = tostring(jumps)
        rows.top.Text = tostring(math.floor(top))
    end)
end


-- ========================================================================
-- 画面の上の効果: クロスヘア / ビネット / シネマバー / 画面の色 / 速度線
-- ========================================================================
local function frame(props)
    local f = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0 })
    for k, v in pairs(props) do if k ~= "Parent" then f[k] = v end end
    f.Parent = props.Parent or Gui
    return f
end
local function round(o, r) return new("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r or 8), Parent = o }) end

-- ---- クロスヘア ----
local Cross = {}
do
    Cross.STYLES = { "Cross", "T", "Plus", "Dot", "Circle", "Square" }
    local holder = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false })
    local scale = new("UIScale", { Parent = holder })
    local function piece(anchor)
        local f = frame({ AnchorPoint = anchor, Parent = holder })
        local st = new("UIStroke", { Color = BLACK, Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
        return f, st
    end
    local lines = {}
    for i, a in ipairs({ Vector2.new(0.5, 1), Vector2.new(0.5, 0), Vector2.new(1, 0.5), Vector2.new(0, 0.5) }) do
        local f, st = piece(a)
        lines[i] = { f = f, st = st }
    end
    local dot, dotSt = piece(Vector2.new(0.5, 0.5))
    round(dot, UDim.new(1, 0))
    local ring = frame({ AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Parent = holder })
    round(ring, UDim.new(1, 0))
    local ringSt = new("UIStroke", { Color = WHITE, Thickness = 2, Parent = ring })
    local square = frame({ AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Parent = holder })
    round(square, 2)
    local squareSt = new("UIStroke", { Color = WHITE, Thickness = 2, Parent = square })

    local spread, rot = 0, 0
    local cursorHidden = false
    local function setCursor(hide)
        if hide == cursorHidden then return end
        cursorHidden = hide
        UserInputService.MouseIconEnabled = not hide
    end
    onUnload(function() if cursorHidden then UserInputService.MouseIconEnabled = true end end)

    onStep("crosshair", function(dt)
        local on = C.Enabled and C.Cross
        holder.Visible = on
        local locked = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        setCursor(on and C.CrossHideCursor and locked)
        if not on then return end

        -- 位置: ふだんは画面の真ん中。マウスが自由で「マウスに付ける」なら、その位置
        if C.CrossFollow and not locked then
            local m = UserInputService:GetMouseLocation()
            holder.Position = UDim2.fromOffset(m.X, m.Y)
        else
            holder.Position = UDim2.fromScale(0.5, 0.5)
        end

        -- 動くと少し開く (走る・跳ぶ)
        local want = 0
        if C.CrossDynamic then want = math.min(Motion.planar * 0.14, 6) + (Motion.grounded and 0 or 4) end
        spread = damp(spread, want, 10, dt)
        rot = (rot + C.CrossSpin * 90 * dt) % 360
        holder.Rotation = rot
        scale.Scale = C.CrossBreathe and (1 + 0.06 * math.sin(os.clock() * 3)) or 1

        local col = colorOf(C.CrossMode, C.CrossA, C.CrossB, 1)
        local tr = 1 - C.CrossOpacity
        local gap, len, th = C.CrossGap + spread, C.CrossLen, C.CrossThick
        local style = C.CrossStyle
        local outlineTr = C.CrossOutline and (0.35 + 0.65 * tr) or 1

        local showLines = style == "Cross" or style == "T" or style == "Plus"
        local g = style == "Plus" and 0 or gap
        local geo = {
            { UDim2.fromOffset(0, -g), UDim2.fromOffset(th, len) },
            { UDim2.fromOffset(0, g), UDim2.fromOffset(th, len) },
            { UDim2.fromOffset(-g, 0), UDim2.fromOffset(len, th) },
            { UDim2.fromOffset(g, 0), UDim2.fromOffset(len, th) },
        }
        for i, l in ipairs(lines) do
            local vis = showLines and not (style == "T" and i == 1)
            l.f.Visible = vis
            if vis then
                l.f.Position, l.f.Size = geo[i][1], geo[i][2]
                l.f.BackgroundColor3, l.f.BackgroundTransparency = col, tr
                l.st.Transparency = outlineTr
            end
        end
        dot.Visible = C.CrossDot or style == "Dot"
        if dot.Visible then
            local d = style == "Dot" and math.max(th * 2, 4) or math.max(th, 2)
            dot.Size = UDim2.fromOffset(d, d)
            dot.BackgroundColor3, dot.BackgroundTransparency = col, tr
            dotSt.Transparency = outlineTr
        end
        ring.Visible = style == "Circle"
        if ring.Visible then
            local d = (gap + len * 0.5) * 2
            ring.Size = UDim2.fromOffset(d, d)
            ringSt.Color, ringSt.Transparency, ringSt.Thickness = col, tr, th
        end
        square.Visible = style == "Square"
        if square.Visible then
            local d = (gap + len * 0.5) * 2
            square.Size = UDim2.fromOffset(d, d)
            squareSt.Color, squareSt.Transparency, squareSt.Thickness = col, tr, th
        end
    end)
end

-- ---- 画面の縁: ビネット / シネマバー / 画面の色 ----
do
    local vig = {}
    for i, spec in ipairs({
        { UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.28, 0), 90 },
        { UDim2.new(0, 0, 0.72, 0), UDim2.new(1, 0, 0.28, 0), -90 },
        { UDim2.new(0, 0, 0, 0), UDim2.new(0.22, 0, 1, 0), 0 },
        { UDim2.new(0.78, 0, 0, 0), UDim2.new(0.22, 0, 1, 0), 180 },
    }) do
        local f = frame({ Position = spec[1], Size = spec[2], BackgroundColor3 = BLACK, Visible = false, ZIndex = 0 })
        local g = new("UIGradient", { Rotation = spec[3], Parent = f })
        vig[i] = { f = f, g = g }
    end
    local top = frame({ BackgroundColor3 = BLACK, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 })
    local bottom = frame({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = BLACK, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 })
    local tint = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0 })
    local bar, tintK, vigK = 0, 0, 0
    onStep("screen", function(dt)
        local cam = camera()
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        vigK = damp(vigK, (C.Enabled and C.Vignette) and C.VignetteStrength or 0, 6, dt)
        for _, v in ipairs(vig) do
            v.f.Visible = vigK > 0.005
            v.f.BackgroundColor3 = C.VignetteColor
            v.g.Transparency = NumberSequence.new(1 - vigK, 1)
        end
        -- シネマバー: 上下の黒い帯がゆっくり出入りする
        bar = damp(bar, (C.Enabled and C.Letterbox) and C.LetterboxSize or 0, 5, dt)
        local h = math.floor(vp.Y * bar + 0.5)
        top.Size, bottom.Size = UDim2.new(1, 0, 0, h), UDim2.new(1, 0, 0, h)
        top.Visible, bottom.Visible = h > 0, h > 0
        tintK = damp(tintK, (C.Enabled and C.ScreenTint) and C.TintStrength or 0, 5, dt)
        tint.BackgroundColor3 = C.TintColor
        tint.BackgroundTransparency = 1 - tintK
        tint.Visible = tintK > 0.002
    end)
end

-- ---- 速度線 (速く走ると、画面の縁から中心へ細い線が流れる) ----
do
    local N = 28
    local lines = {}
    for i = 1, N do
        local f = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(2, 60), BackgroundTransparency = 1, ZIndex = 1 })
        new("UIGradient", { Transparency = NumberSequence.new(1, 0.2), Rotation = 90, Parent = f })
        lines[i] = { f = f, a = (i / N) * math.pi * 2 + math.random() * 0.2, life = math.random(), speed = 0.8 + math.random() * 0.8 }
    end
    local k = 0
    onStep("speed lines", function(dt)
        local over = (C.Enabled and C.SpeedLines) and clamp01((Motion.speed - C.SpeedLinesAt) / 30) or 0
        k = damp(k, over, 6, dt)
        if k < 0.01 then
            for _, l in ipairs(lines) do l.f.Visible = false end
            return
        end
        local cam = camera()
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local cx, cy = vp.X / 2, vp.Y / 2
        local R = math.max(vp.X, vp.Y) * 0.62
        for _, l in ipairs(lines) do
            l.life += dt * l.speed * (1 + k)
            if l.life > 1 then l.life, l.a = 0, math.random() * math.pi * 2 end
            local r = R * (1 - l.life * 0.35)
            l.f.Visible = true
            l.f.Position = UDim2.fromOffset(cx + math.cos(l.a) * r, cy + math.sin(l.a) * r)
            l.f.Rotation = math.deg(l.a) - 90
            l.f.Size = UDim2.fromOffset(2, 40 + 80 * k)
            l.f.BackgroundTransparency = 1 - k * 0.55 * math.sin(l.life * math.pi)
        end
    end)
end

-- ========================================================================
-- Emotes: 一覧から探して踊る
-- ========================================================================
local Emote = { list = {}, filtered = {}, page = 1, per = 24, track = nil, current = nil, favs = {}, cache = {}, loaded = false }
do
    local FAV_PATH = FOLDER .. "/emote_favorites.json"
    local CACHE_PATH = FOLDER .. "/emote_animations.json"
    local LIST_PATH = FOLDER .. "/emote_list.json"
    Emote.favs = readJson(FAV_PATH) or {}
    Emote.cache = readJson(CACHE_PATH) or {}

    -- 一覧が読めない時でも使える、よく使われるエモート
    local BUILTIN = {
        { id = 3360689775, name = "Salute" }, { id = 5915779043, name = "Applaud" }, { id = 3360692915, name = "Tilt" },
        { id = 3823158750, name = "Godlike" }, { id = 15610015346, name = "Yungblud Happier Jump" },
        { id = 14353423348, name = "Baby Queen - Bouncy Twirl" }, { id = 14353421343, name = "Baby Queen - Face Frame" },
        { id = 139021427684680, name = "KATSEYE - Touch" },
    }

    local function setList(items)
        local list = {}
        local seen = {}
        for _, it in ipairs(items) do
            local id = tonumber(it.id)
            if id and not seen[id] then
                seen[id] = true
                local name = tostring(it.name or id)
                table.insert(list, { id = id, name = name, low = string.lower(name) })
            end
        end
        Emote.list = list
    end
    setList(BUILTIN)

    function Emote.filter(q)
        q = string.lower(q or Emote.query or "")
        Emote.query = q
        local out = {}
        for _, e in ipairs(Emote.list) do
            if (not C.EmoteFavOnly or Emote.favs[tostring(e.id)]) and (q == "" or string.find(e.low, q, 1, true)) then
                table.insert(out, e)
            end
        end
        Emote.filtered = out
        Emote.page = 1
        if Emote.onList then safe(Emote.onList) end
    end

    -- 一覧を読む (手元に保存した物があれば先に使い、裏で新しい物を取ってくる)
    function Emote.load()
        task.spawn(function()
            local cached = readJson(LIST_PATH)
            if type(cached) == "table" and #cached > 100 then
                setList(cached)
                Emote.filter()
            end
            local body = httpGet(URLS.Emotes)
            if body and #body > 1000 then
                local okj, data = pcall(HttpService.JSONDecode, HttpService, body)
                if okj and type(data) == "table" and type(data.data) == "table" then
                    setList(data.data)
                    Emote.loaded = true
                    Emote.filter()
                    -- 次回すぐ出せるよう、名前と ID だけ保存しておく
                    local slim = {}
                    for i, e in ipairs(Emote.list) do slim[i] = { id = e.id, name = e.name } end
                    writeJson(LIST_PATH, slim)
                    return
                end
            end
            Emote.loaded = #Emote.list > #BUILTIN
            Emote.filter()
        end)
    end

    -- エモートの ID → 中のアニメーションの ID (一度調べたら保存しておく)
    local function resolve(id)
        local key = tostring(id)
        if Emote.cache[key] then return Emote.cache[key] end
        local found
        -- (GetObjects が無い実行環境では pcall が失敗するだけ)
        do
            local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. key) end)
            if ok and type(objs) == "table" then
                local function scan(o)
                    if found then return end
                    if o:IsA("Animation") then
                        local n = tonumber((tostring(o.AnimationId):gsub("%D", "")))
                        if n and n > 0 then found = n end
                    end
                    for _, ch in ipairs(o:GetChildren()) do scan(ch) end
                end
                for _, o in ipairs(objs) do scan(o) pcall(function() o:Destroy() end) end
            end
        end
        if found then
            Emote.cache[key] = found
            writeJson(CACHE_PATH, Emote.cache)
        end
        return found
    end

    function Emote.stop(fade)
        local t = Emote.track
        Emote.track, Emote.current = nil, nil
        if t then pcall(function() t:Stop(fade or 0.25) end) end
        if Emote.onChanged then safe(Emote.onChanged) end
    end

    function Emote.applySpeed()
        local t = Emote.track
        if t then pcall(function() t:AdjustSpeed(C.EmoteFreeze and 0 or C.EmoteSpeed) end) end
    end

    function Emote.play(item)
        if not alive() then return false, "キャラがいません" end
        local hum = Char.hum
        local animator = hum:FindFirstChildOfClass("Animator") or hum
        Emote.stop(0.15)
        local animId = resolve(item.id)
        local trackObj
        if animId then
            local anim = new("Animation", { AnimationId = "rbxassetid://" .. animId })
            local ok, t = pcall(function() return animator:LoadAnimation(anim) end)
            if ok then trackObj = t end
        end
        -- 中身が調べられなかった時は、エモートとして直接流してみる
        if not trackObj then
            local ok, t = pcall(function() return hum:PlayEmoteAndGetAnimTrackById(item.id) end)
            if ok and typeof(t) == "Instance" then trackObj = t end
        end
        if not trackObj then return false, "このエモートは再生できませんでした" end
        pcall(function() trackObj.Priority = Enum.AnimationPriority.Action4 end)
        trackObj.Looped = C.EmoteLoop
        if not trackObj.IsPlaying then trackObj:Play(0.2) end
        Emote.track, Emote.current = trackObj, item
        Emote.applySpeed()
        track(trackObj.Stopped:Connect(function()
            if Emote.track == trackObj then
                Emote.track, Emote.current = nil, nil
                if Emote.onChanged then safe(Emote.onChanged) end
            end
        end))
        if Emote.onChanged then safe(Emote.onChanged) end
        return true
    end

    function Emote.random()
        local src = #Emote.filtered > 0 and Emote.filtered or Emote.list
        if #src == 0 then return end
        return Emote.play(src[math.random(1, #src)])
    end

    function Emote.toggleFav(item)
        item = item or Emote.current
        if not item then return nil end
        local key = tostring(item.id)
        Emote.favs[key] = (not Emote.favs[key]) and item.name or nil
        writeJson(FAV_PATH, Emote.favs)
        if C.EmoteFavOnly then Emote.filter() end
        return Emote.favs[key] ~= nil
    end

    function Emote.pageItems()
        local out = {}
        local first = (Emote.page - 1) * Emote.per + 1
        for i = first, math.min(first + Emote.per - 1, #Emote.filtered) do
            local e = Emote.filtered[i]
            out[#out + 1] = {
                Id = tostring(e.id), Name = (Emote.favs[tostring(e.id)] and "★ " or "") .. e.name, Desc = nil,
                Image = "rbxthumb://type=Asset&id=" .. e.id .. "&w=150&h=150", Pixelated = false, Tooltip = e.name, emote = e,
            }
        end
        return out
    end
    function Emote.pages() return math.max(1, math.ceil(#Emote.filtered / Emote.per)) end

    -- 歩きながら踊らない時は、動いたら止める
    onStep("emote", function()
        local t = Emote.track
        if not t then return end
        if not alive() then Emote.stop(0) return end
        if not C.EmoteWalk then
            local moving = Char.hum.MoveDirection.Magnitude > 0.1
            local st = Char.hum:GetState()
            if moving or st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall then Emote.stop(0.25) end
        end
    end)
    Char.on(function() Emote.track, Emote.current = nil, nil end)
    onUnload(function() Emote.stop(0) end)
end

-- ========================================================================
-- Music: Rofy
-- ========================================================================
-- GitHub の最新版を先に読み、取れない時だけ手元の Rofy.lua を使う
local Music = {}
function Music.open()
    local src = httpGet(URLS.Rofy)
    if not (src and #src > 100) and canFile() then
        for _, p in ipairs({ FOLDER .. "/Rofy.lua", "Rofy.lua" }) do
            local ok, data = pcall(function() return isfile(p) and readfile(p) or nil end)
            if ok and type(data) == "string" and #data > 100 then
                src = data
                break
            end
        end
    end
    if not (src and #src > 100) then return false, "Rofy を読み込めませんでした" end
    local fn, err = loadstring(src)
    if not fn then return false, "Rofy の読み込みに失敗: " .. tostring(err) end
    task.spawn(function()
        local ok, runErr = pcall(fn)
        if not ok then warn("[LarpHUB] Rofy: " .. tostring(runErr)) end
    end)
    return true
end

function Music.close()
    if type(G.RofyCleanup) ~= "function" then return false end
    pcall(G.RofyCleanup)
    G.RofyCleanup = nil
    return true
end
-- ========================================================================
-- UI (Aozora Library)
-- ========================================================================
-- ネットから読めない時は、手元に置いたファイルを使う
local function loadModule(url, file)
    local src = httpGet(url)
    if not src and canFile() then
        pcall(function() if isfile(file) then src = readfile(file) end end)
    end
    if not src then return nil end
    local ok, lib = pcall(function() return loadstring(src)() end)
    return (ok and type(lib) == "table") and lib or nil
end
-- ローダー (LarpHUB_Loader.lua) がキーの画面のために読んだ物があれば、それを使う
local Aozora = type(G.LarpHUBAozora) == "table" and G.LarpHUBAozora or nil
G.LarpHUBAozora = nil
if not Aozora then
    pcall(loadModule, URLS.Acon, "Acon.lua") -- アイコン (無くても Lucide は出る)
    Aozora = loadModule(URLS.Aozora, "AozoraLibrary.lua")
end

local Window
local function notify(title, content, kind)
    if Window then pcall(function() Window:Notify({ Title = title, Content = content, Type = kind, Duration = 3 }) end) end
end
-- 短いお知らせ。Rofy が開いていれば上の島 (Dynamic Island) に LarpHUB のロゴと一緒に、無ければ通知で
local function announce(main, sub)
    local island = G.RofyIsland
    if type(island) == "table" and type(island.Flash) == "function" then
        pcall(island.Flash, main, sub, 1.8, Logo.asset)
    else
        notify(main, sub)
    end
end
local ready = false -- 設定を読み込み終わるまでは、お知らせを出さない

-- 片付け: 戻す処理を逆順に → 接続を切る → 作った物を消す → ウィンドウを閉じる
local function unload()
    for i = #Maid.undo, 1, -1 do safe(Maid.undo[i]) end
    for _, c in ipairs(Maid.conns) do pcall(function() c:Disconnect() end) end
    for _, o in ipairs(Maid.objs) do pcall(function() o:Destroy() end) end
    table.clear(Maid.undo)
    table.clear(Maid.conns)
    table.clear(Maid.objs)
    if Window then pcall(function() Window:Destroy() end) end
    G.LarpHUBUnload = nil
end
G.LarpHUBUnload = unload

if not Aozora then
    warn("[LarpHUB] Aozora Library を読み込めませんでした。URLS.Aozora を確認してください")
    unload()
    return
end

Window = Aozora:CreateWindow({
    Name = "LarpHUB",
    Subtitle = "universal visuals",
    Theme = "iOS",
    Logo = Logo.asset,
    LoadingTitle = "LarpHUB",
    LoadingSubtitle = "clearing the sky",
    -- Rofy が Right Shift を使うので、こちらは Right Ctrl
    ToggleUIKeybind = "RightControl",
    Size = UDim2.fromOffset(760, 520),
    KeybindList = { Title = "keybinds", Side = "Right" },
    CommandPalette = true,
    OpenButton = true,
    Home = { Name = "Home", Desc = "session", Welcome = "hello, " },
    ConfigurationSaving = { Enabled = true, FolderName = FOLDER, FileName = "config" },
})

-- ---- 上の島を 1 つにまとめる ----
--   Rofy が開いている間は、Library の再表示ボタンを出さずに Rofy の島を借りる。
--   メニューを閉じると島に「LarpHUB」とロゴが出て、押すとメニューが開く。曲・歌詞・お知らせも同じ島に出る
do
    local hosted, resting
    local function release()
        if hosted then pcall(hosted.SetHost, nil) end
        hosted, resting = nil, nil
        Window.ExternalDock = false
    end
    track(RunService.Heartbeat:Connect(function()
        local island = G.RofyIsland
        if type(island) ~= "table" or type(island.SetHost) ~= "function" then island = nil end
        if island ~= hosted then
            release()
            if island then
                hosted = island
                pcall(island.SetHost, { name = "LarpHUB", image = Logo.asset, onClick = function() Window:Toggle(true) end })
                Window.ExternalDock = true
            end
        end
        if hosted then
            local rest = not Window.Open
            if rest ~= resting then
                resting = rest
                pcall(hosted.SetRest, rest)
            end
        end
    end))
    onUnload(release)
end

-- ---- UI を作る道具 (フラグ名 = C の名前。値が変わると C に入る) ----
local function set(key, after)
    return function(v)
        -- ドロップダウンは選んだ物を { "名前" } の形で渡すことがあるので、中身を取り出す
        if type(v) == "table" and type(v[1]) == "string" then v = v[1] end
        C[key] = v
        if after then safe(after, v) end
    end
end
local UI = {}
function UI.toggle(t, key, name, icon, desc, after, extra)
    local apply = set(key, after)
    -- メニューを閉じたままキーで切り替えた時は、島に「名前 ON / OFF」を出す (トグルを右クリックでキーを割り当てられる)
    local function callback(v)
        apply(v)
        if ready and Window and not Window.Open then announce(name, v and "ON" or "OFF") end
    end
    local o = { Name = name, Icon = icon, Desc = desc, CurrentValue = C[key], Flag = key, Callback = callback }
    for k, v in pairs(extra or {}) do o[k] = v end
    return t:CreateToggle(o)
end
function UI.slider(t, key, name, icon, min, max, inc, suffix, after, extra)
    local o = { Name = name, Icon = icon, Range = { min, max }, Increment = inc, Suffix = suffix, CurrentValue = C[key], Flag = key, Callback = set(key, after) }
    for k, v in pairs(extra or {}) do o[k] = v end
    return t:CreateSlider(o)
end
function UI.color(t, key, name, icon, extra)
    local o = { Name = name, Icon = icon, Color = C[key], Flag = key, Callback = set(key) }
    for k, v in pairs(extra or {}) do o[k] = v end
    return t:CreateColorPicker(o)
end
function UI.drop(t, key, name, icon, options, after, extra)
    local o = { Name = name, Icon = icon, Options = options, CurrentOption = C[key], AllowNone = false, Flag = key, Callback = set(key, after) }
    for k, v in pairs(extra or {}) do o[k] = v end
    return t:CreateDropdown(o)
end
-- 色のモードと 2 色をまとめて
function UI.colors(t, modeKey, aKey, bKey, withOff)
    local modes = withOff and { "Off", "Palette", "Custom", "Gradient", "Rainbow", "Pulse" } or COLOR_MODES
    UI.drop(t, modeKey, "Color", "palette", modes)
    UI.color(t, aKey, "Color 1", "droplet", { DependsOn = { Flag = modeKey, Value = function(v) return v ~= "Off" and v ~= "Rainbow" and v ~= "Palette" end } })
    UI.color(t, bKey, "Color 2", "droplets", { DependsOn = { Flag = modeKey, Value = "Gradient" } })
end
local function on(key) return { DependsOn = key } end

-- ========================================================================
-- World
-- ========================================================================
local WorldTab = Window:CreateTab({ Name = "World", Desc = "light, sky & weather", Icon = "sun" })
do
    local master = WorldTab:CreateGroupbox({ Name = "master", Icon = "power", Side = "Left" })
    UI.toggle(master, "Enabled", "All visuals", "power", "すべての効果を一度に ON / OFF", nil, { Keybind = "F8" })
    UI.toggle(master, "World", "World effects", "globe", "色調・光・空・天気")
    UI.toggle(master, "DisableGameFx", "Hide game effects", "eye-off", "ゲームの色調やブルームを止めて、こちらだけにする", function(v) World.setGameFx(v) end)
    UI.drop(master, "Palette", "Theme", "palette", PALETTE_NAMES)
    local customPal = { DependsOn = { Flag = "Palette", Value = "Custom" } }
    UI.color(master, "PalA", "Theme color 1", "droplet", customPal)
    UI.color(master, "PalB", "Theme color 2", "droplets", customPal)

    local grade = WorldTab:CreateGroupbox({ Name = "color grade", Icon = "palette", Side = "Right" })
    UI.toggle(grade, "Grade", "Color grade", "palette")
    UI.drop(grade, "GradePreset", "Preset", "layers", World.GRADE_NAMES, nil, on("Grade"))
    local custom = { DependsOn = { Flag = "GradePreset", Value = "Custom" } }
    UI.slider(grade, "GradeSat", "Saturation", "droplet", -1, 1, 0.01, nil, nil, custom)
    UI.slider(grade, "GradeContrast", "Contrast", "contrast", -1, 1, 0.01, nil, nil, custom)
    UI.slider(grade, "GradeBright", "Brightness", "sun", -0.5, 0.5, 0.01, nil, nil, custom)
    UI.color(grade, "GradeTint", "Tint", "paint-bucket", custom)

    local glow = WorldTab:CreateGroupbox({ Name = "glow", Icon = "sparkles", Side = "Left" })
    UI.toggle(glow, "Bloom", "Bloom", "sparkles")
    UI.slider(glow, "BloomIntensity", "Intensity", "zap", 0, 3, 0.05, nil, nil, on("Bloom"))
    UI.slider(glow, "BloomSize", "Size", "maximize", 0, 56, 1, nil, nil, on("Bloom"))
    UI.slider(glow, "BloomThreshold", "Threshold", "sliders-horizontal", 0, 3, 0.05, nil, nil, on("Bloom"))
    UI.toggle(glow, "SunRays", "Sun rays", "sunrise")
    UI.slider(glow, "RaysIntensity", "Intensity", "zap", 0, 1, 0.01, nil, nil, on("SunRays"))
    UI.slider(glow, "RaysSpread", "Spread", "move", 0, 1, 0.01, nil, nil, on("SunRays"))
    UI.toggle(glow, "DOF", "Depth of field", "aperture", "遠くをぼかす")
    UI.slider(glow, "DofFocus", "Focus", "focus", 0, 200, 1, nil, nil, on("DOF"))
    UI.slider(glow, "DofRadius", "In focus", "circle", 0, 100, 1, nil, nil, on("DOF"))
    UI.slider(glow, "DofFar", "Far blur", "mountain", 0, 1, 0.01, nil, nil, on("DOF"))
    UI.slider(glow, "DofNear", "Near blur", "user", 0, 1, 0.01, nil, nil, on("DOF"))

    local time = WorldTab:CreateGroupbox({ Name = "time", Icon = "clock", Side = "Right" })
    local function timeOff() if not C.TimeLock and not C.TimeCycle then World.restoreTime() end end
    UI.toggle(time, "TimeLock", "Lock time", "clock", "好きな時刻で止める", timeOff)
    UI.slider(time, "Time", "Time", "sun-moon", 0, 24, 0.1, "h", nil, on("TimeLock"))
    UI.toggle(time, "TimeCycle", "Day cycle", "refresh-cw", "一日をゆっくり流す", timeOff)
    UI.slider(time, "CycleSpeed", "Speed", "gauge", 0.1, 10, 0.1, "x", nil, on("TimeCycle"))

    local light = WorldTab:CreateGroupbox({ Name = "light", Icon = "lightbulb", Side = "Left" })
    UI.toggle(light, "LightOverride", "Custom lighting", "lightbulb", nil, function(v) if not v then World.restoreLight() end end)
    UI.slider(light, "Brightness", "Brightness", "sun", 0, 10, 0.1, nil, nil, on("LightOverride"))
    UI.slider(light, "Exposure", "Exposure", "aperture", -3, 3, 0.05, nil, nil, on("LightOverride"))
    UI.color(light, "Ambient", "Ambient", "droplet", on("LightOverride"))
    UI.color(light, "Outdoor", "Outdoor", "trees", on("LightOverride"))
    UI.toggle(light, "Shadows", "Shadows", "moon", nil, nil, on("LightOverride"))

    local atmos = WorldTab:CreateGroupbox({ Name = "atmosphere", Icon = "cloud", Side = "Right" })
    UI.toggle(atmos, "Atmos", "Atmosphere", "cloud", "空気のかすみと色", function(v) if not v then World.restoreAtmos() end end)
    UI.slider(atmos, "AtmosDensity", "Density", "cloud-fog", 0, 1, 0.01, nil, nil, on("Atmos"))
    UI.slider(atmos, "AtmosOffset", "Offset", "move-vertical", 0, 1, 0.01, nil, nil, on("Atmos"))
    UI.slider(atmos, "AtmosHaze", "Haze", "haze", 0, 10, 0.1, nil, nil, on("Atmos"))
    UI.slider(atmos, "AtmosGlare", "Glare", "sun", 0, 10, 0.1, nil, nil, on("Atmos"))
    UI.color(atmos, "AtmosColor", "Color", "palette", on("Atmos"))
    UI.color(atmos, "AtmosDecay", "Decay", "sunset", on("Atmos"))

    local sky = WorldTab:CreateGroupbox({ Name = "sky", Icon = "cloud-sun", Side = "Left" })
    UI.drop(sky, "SkyPreset", "Mood", "sparkles", Sky.NAMES)
    UI.drop(sky, "Sky", "Skybox", "image", { "Game", "Custom" }, function() World.applySky() end)
    sky:CreateInput({
        Name = "Sky image ID", Icon = "hash", PlaceholderText = "画像の ID", CurrentValue = C.SkyId, Flag = "SkyId",
        DependsOn = { Flag = "Sky", Value = "Custom" },
        Callback = function(v) C.SkyId = v World.applySky() end,
    })
    UI.slider(sky, "StarCount", "Stars", "star", 0, 5000, 50)
    UI.toggle(sky, "CelestialShown", "Sun & moon", "moon")
    UI.slider(sky, "SunSize", "Sun size", "sun", 0, 60, 1, nil, nil, on("CelestialShown"))
    UI.slider(sky, "MoonSize", "Moon size", "moon", 0, 60, 1, nil, nil, on("CelestialShown"))

    local lines = WorldTab:CreateGroupbox({ Name = "sky lines", Icon = "waypoints", Side = "Left" })
    UI.toggle(lines, "SkyLines", "Sky lines", "waypoints", "世界に浮かぶ光の点を、近いものどうし細い線でつなぐ")
    UI.slider(lines, "SkyLinesCount", "Points", "layers", 10, 80, 1, nil, nil, on("SkyLines"))
    UI.slider(lines, "SkyLinesSpeed", "Speed", "gauge", 0.2, 3, 0.05, "x", nil, on("SkyLines"))
    UI.slider(lines, "SkyLinesSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("SkyLines"))
    UI.slider(lines, "SkyLinesBright", "Brightness", "sun", 0.2, 1, 0.01, nil, nil, on("SkyLines"))
    UI.toggle(lines, "SkyLinesNodes", "Dots", "circle-dot", "点そのものも小さく光らせる", nil, on("SkyLines"))
    UI.toggle(lines, "SkyLinesShooting", "Shooting stars", "sparkles", "ときどき流れ星が走る", nil, on("SkyLines"))
    UI.drop(lines, "SkyLinesMode", "Color", "palette", COLOR_MODES, nil, on("SkyLines"))
    UI.color(lines, "SkyLinesColor", "Color 1", "droplet", { DependsOn = { Flag = "SkyLinesMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(lines, "SkyLinesColor2", "Color 2", "droplets", { DependsOn = { Flag = "SkyLinesMode", Value = "Gradient" } })

    local weather = WorldTab:CreateGroupbox({ Name = "weather", Icon = "cloud-rain", Side = "Right" })
    UI.drop(weather, "Weather", "Weather", "cloud-rain", Weather.NAMES)
    local w = { DependsOn = { Flag = "Weather", Value = function(v) return v ~= "Off" end } }
    UI.slider(weather, "WeatherDensity", "Amount", "layers", 0.2, 3, 0.05, "x", nil, w)
    UI.slider(weather, "Wind", "Wind", "wind", -2, 2, 0.05, nil, nil, w)
    UI.color(weather, "WeatherColor", "Petal color", "flower-2", { DependsOn = { Flag = "Weather", Value = "Sakura" } })
end

-- ========================================================================
-- Character
-- ========================================================================
local CharTab = Window:CreateTab({ Name = "Character", Desc = "your avatar", Icon = "user" })
do
    local body = CharTab:CreateGroupbox({ Name = "body", Icon = "user", Side = "Left" })
    UI.drop(body, "SelfMaterial", "Material", "layers", Body.MATERIALS)
    UI.colors(body, "SelfColorMode", "SelfColorA", "SelfColorB", true)
    UI.slider(body, "SelfColorSpeed", "Color speed", "gauge", 0.1, 4, 0.05, "x", nil, { DependsOn = { Flag = "SelfColorMode", Value = function(v) return v ~= "Off" and v ~= "Custom" end } })
    UI.slider(body, "SelfTransparency", "Transparency", "ghost", 0, 0.95, 0.01)
    UI.slider(body, "Reflectance", "Reflectance", "sparkle", 0, 1, 0.01)
    UI.toggle(body, "HideAccessories", "Hide accessories", "glasses", "帽子や髪などを自分の画面で消す")
    UI.toggle(body, "StripTextures", "Remove textures", "eraser", "素材や色を変える時、服や肌の模様を外す (外さないと変わって見えない)")

    local ch = CharTab:CreateGroupbox({ Name = "outline", Icon = "scan", Side = "Right" })
    UI.toggle(ch, "Chams", "Self outline", "scan", "自分のキャラを光る縁取りで包む")
    UI.drop(ch, "ChamsMode", "Animation", "activity", Body.CHAMS, nil, on("Chams"))
    UI.color(ch, "ChamsFill", "Fill", "paint-bucket", on("Chams"))
    UI.color(ch, "ChamsOutline", "Outline", "pen-tool", on("Chams"))
    UI.slider(ch, "ChamsFillTr", "Fill transparency", "droplet", 0, 1, 0.01, nil, nil, on("Chams"))
    UI.slider(ch, "ChamsOutlineTr", "Outline transparency", "droplet", 0, 1, 0.01, nil, nil, on("Chams"))
    UI.toggle(ch, "ChamsOnTop", "Show through walls", "layers", "壁の向こうでも自分の縁取りを出す", nil, on("Chams"))
end

-- ========================================================================
-- Sigil (足元の紋章)
-- ========================================================================
local SigilTab = Window:CreateTab({ Name = "Sigil", Desc = "glowing seal", Icon = "star" })
do
    local main = SigilTab:CreateGroupbox({ Name = "sigil", Icon = "star", Side = "Left" })
    UI.toggle(main, "Sigil", "Sigil", "star", "足元に光る紋章")
    UI.drop(main, "SigilStyle", "Shape", "shapes", Sigil.STYLES, nil, on("Sigil"))
    UI.drop(main, "SigilPlace", "Place", "move", Sigil.PLACES, nil, on("Sigil"))
    UI.slider(main, "SigilSize", "Size", "maximize", 0.4, 3, 0.05, "x", nil, on("Sigil"))
    UI.slider(main, "SigilSpin", "Spin", "refresh-cw", -3, 3, 0.05, nil, nil, on("Sigil"))
    UI.slider(main, "SigilWidth", "Line width", "minus", 0.4, 3, 0.05, "x", nil, on("Sigil"))
    UI.slider(main, "SigilBright", "Brightness", "sun", 0.2, 2, 0.05, nil, nil, on("Sigil"))
    UI.toggle(main, "SigilWeave", "Weave", "git-fork", "線が交わる所で、片方が下をくぐる", nil, on("Sigil"))
    UI.slider(main, "SigilWeaveGap", "Weave gap", "move-horizontal", 0.01, 0.2, 0.01, nil, nil, on("SigilWeave"))

    local ringBox = SigilTab:CreateGroupbox({ Name = "circles", Icon = "circle", Side = "Left" })
    UI.toggle(ringBox, "SigilRings", "Circles", "circle", "紋のまわりの円", nil, on("Sigil"))
    UI.drop(ringBox, "SigilRingCount", "Count", "layers", { "1 Ring", "2 Rings", "3 Rings" }, nil, on("SigilRings"))
    UI.drop(ringBox, "SigilRingMode", "Color", "palette", { "Match Sigil", "Custom" }, nil, on("SigilRings"))
    UI.color(ringBox, "SigilRingColor", "Circle color", "droplet", { DependsOn = { Flag = "SigilRingMode", Value = "Custom" } })
    UI.slider(ringBox, "SigilRingRadius", "Circle 1", "maximize", 0.8, 2.5, 0.02, "x", nil, on("SigilRings"))
    UI.slider(ringBox, "SigilRingRadius2", "Circle 2", "maximize", 0.9, 2.8, 0.02, "x", nil, { DependsOn = { Flag = "SigilRingCount", Value = function(v) return v ~= "1 Ring" end } })
    UI.slider(ringBox, "SigilRingRadius3", "Circle 3", "maximize", 1, 3.2, 0.02, "x", nil, { DependsOn = { Flag = "SigilRingCount", Value = "3 Rings" } })
    UI.slider(ringBox, "SigilRingWidth", "Width", "minus", 0.2, 3, 0.05, "x", nil, on("SigilRings"))
    UI.slider(ringBox, "SigilRingBright", "Brightness", "sun", 0.2, 3.5, 0.05, nil, nil, on("SigilRings"))
    UI.slider(ringBox, "SigilRingSpin", "Spin", "refresh-cw", -3, 3, 0.05, nil, nil, on("SigilRings"))
    UI.toggle(ringBox, "SigilRingTicks", "Ticks", "clock", "いちばん内側の円のすぐ外に目盛り", nil, on("SigilRings"))

    local glowBox = SigilTab:CreateGroupbox({ Name = "glow", Icon = "sparkles", Side = "Right" })
    UI.toggle(glowBox, "SigilGlow", "Glow", "sparkles", "線のまわりのやわらかいにじみ", nil, on("Sigil"))
    UI.slider(glowBox, "SigilGlowIntensity", "Strength", "sun", 0.1, 3, 0.05, nil, nil, on("SigilGlow"))
    UI.slider(glowBox, "SigilGlowSmooth", "Softness", "sliders-horizontal", 0.2, 3, 0.05, "x", nil, on("SigilGlow"))
    UI.slider(glowBox, "SigilGlowWidth", "Width", "maximize-2", 0.5, 8, 0.1, "x", nil, on("SigilGlow"))
    UI.slider(glowBox, "SigilGlowTrans", "Transparency", "droplet", 0.1, 0.9, 0.02, nil, nil, on("SigilGlow"))
    UI.toggle(glowBox, "SigilBloom", "Outer haze", "sun-medium", "にじみの外にもう一層、淡い光", nil, on("SigilGlow"))
    UI.toggle(glowBox, "SigilSoftEdges", "Soft ends", "corner-down-right", "線の端を少し薄くして、角の重なりを目立たせない", nil, on("SigilGlow"))
    UI.slider(glowBox, "SigilCoreWidth", "Core width", "minus", 0.2, 2.5, 0.05, "x", nil, on("Sigil"))
    UI.slider(glowBox, "SigilCoreBright", "Core brightness", "zap", 0.5, 5, 0.1, nil, nil, on("Sigil"))
    UI.slider(glowBox, "SigilCoreWhite", "Core whiteness", "flame", 0, 1, 0.02, nil, nil, on("Sigil"))

    local look = SigilTab:CreateGroupbox({ Name = "color & light", Icon = "palette", Side = "Right" })
    UI.drop(look, "SigilMode", "Color", "palette", COLOR_MODES, nil, on("Sigil"))
    UI.color(look, "SigilColor", "Color 1", "droplet", { DependsOn = { Flag = "SigilMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(look, "SigilColor2", "Color 2", "droplets", { DependsOn = { Flag = "SigilMode", Value = "Gradient" } })
    UI.toggle(look, "SigilPulse", "Breathe", "heart-pulse", "ゆっくり明るさが揺れる", nil, on("Sigil"))
    UI.slider(look, "SigilPulseSpeed", "Breathe speed", "activity", 0.2, 5, 0.1, nil, nil, on("SigilPulse"))
    UI.slider(look, "SigilPulseAmp", "Breathe depth", "gauge", 0.02, 0.5, 0.01, nil, nil, on("SigilPulse"))
    UI.toggle(look, "SigilLight", "Ground light", "lightbulb", "まわりの地面を照らす (暗い所ほどよく見える)", nil, on("Sigil"))
    UI.slider(look, "SigilLightBright", "Light brightness", "sun", 0.2, 5, 0.1, nil, nil, on("SigilLight"))
    UI.slider(look, "SigilLightRange", "Light range", "radio", 4, 30, 0.5, nil, nil, on("SigilLight"))
    UI.toggle(look, "SigilMotes", "Rising motes", "sparkle", "紋の上から光の粒が昇る", nil, on("Sigil"))
    UI.slider(look, "SigilMotesRate", "Motes", "wind", 2, 60, 1, "/s", nil, on("SigilMotes"))
end
-- ========================================================================
-- Aura
-- ========================================================================
local AuraTab = Window:CreateTab({ Name = "Aura", Desc = "haze, lightning & energy", Icon = "flame" })
do
    local sak = AuraTab:CreateGroupbox({ Name = "crest aura", Icon = "cloud-fog", Side = "Left" })
    UI.toggle(sak, "SelfAura", "Crest aura", "cloud-fog", "体から立ちのぼる霞と光の粒")
    UI.toggle(sak, "AuraCrest", "Foot crest", "circle-dot", "足元に回る紋", nil, on("SelfAura"))
    UI.drop(sak, "CrestShape", "Shape", "shapes", SHAPE_NAMES, nil, on("AuraCrest"))
    UI.toggle(sak, "AuraLight", "Soft light", "lightbulb", "まわりを照らす柔らかい光", nil, on("SelfAura"))

    local bolt = AuraTab:CreateGroupbox({ Name = "lightning", Icon = "zap", Side = "Right" })
    UI.toggle(bolt, "Lightning", "Lightning aura", "zap", "体のまわりを稲妻が走る")
    UI.drop(bolt, "BoltMode", "Color", "palette", COLOR_MODES, nil, on("Lightning"))
    UI.color(bolt, "BoltColor", "Bolt color", "droplet", { DependsOn = { Flag = "BoltMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.slider(bolt, "BoltCount", "Bolts", "layers", 1, 10, 1, nil, nil, on("Lightning"))
    UI.slider(bolt, "BoltSpeed", "Crackle", "gauge", 0.2, 3, 0.05, "x", nil, on("Lightning"))
    UI.slider(bolt, "BoltSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("Lightning"))
    UI.toggle(bolt, "BoltLight", "Flash light", "lightbulb", "光った時にまわりも明るくなる", nil, on("Lightning"))

    local vortex = AuraTab:CreateGroupbox({ Name = "energy rings", Icon = "orbit", Side = "Left" })
    UI.toggle(vortex, "Vortex", "Energy rings", "orbit", "尾を引く光の輪が体のまわりを回る")
    UI.drop(vortex, "VortexMode", "Color", "palette", COLOR_MODES, nil, on("Vortex"))
    UI.color(vortex, "VortexColor", "Ring color", "droplet", { DependsOn = { Flag = "VortexMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.slider(vortex, "VortexRings", "Rings", "layers", 1, 5, 1, nil, nil, on("Vortex"))
    UI.slider(vortex, "VortexSpeed", "Speed", "gauge", 0.2, 3, 0.05, "x", nil, on("Vortex"))
    UI.slider(vortex, "VortexSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("Vortex"))

    local pa = AuraTab:CreateGroupbox({ Name = "particle aura", Icon = "sparkles", Side = "Right" })
    UI.toggle(pa, "Aura", "Particle aura", "sparkles", "光の粒・煙・炎・まわる玉")
    UI.drop(pa, "AuraStyle", "Style", "shapes", Fx.AURAS, nil, on("Aura"))
    local paOn = on("Aura")
    UI.drop(pa, "AuraMode", "Color", "palette", COLOR_MODES, nil, paOn)
    UI.color(pa, "AuraA", "Color 1", "droplet", { DependsOn = { Flag = "AuraMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(pa, "AuraB", "Color 2", "droplets", { DependsOn = { Flag = "AuraMode", Value = "Gradient" } })
    UI.slider(pa, "AuraRate", "Amount", "layers", 0.2, 3, 0.05, "x", nil, paOn)
    UI.slider(pa, "AuraSize", "Size", "maximize", 0.4, 2.5, 0.05, "x", nil, paOn)
end

-- ========================================================================
-- Accessory
-- ========================================================================
local AccTab = Window:CreateTab({ Name = "Accessory", Desc = "hat, halo, wings & crest", Icon = "crown" })
do
    local hat = AccTab:CreateGroupbox({ Name = "china hat", Icon = "triangle", Side = "Left" })
    UI.toggle(hat, "Hat", "China hat", "triangle", "頭の上に浮かぶ半透明の笠")
    UI.drop(hat, "HatMaterial", "Material", "layers", Fx.HAT_MATERIALS, nil, on("Hat"))
    UI.drop(hat, "HatMode", "Color", "palette", COLOR_MODES, nil, on("Hat"))
    UI.color(hat, "HatColor", "Hat color", "droplet", { DependsOn = { Flag = "HatMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.slider(hat, "HatTr", "Transparency", "droplet", 0, 0.95, 0.01, nil, nil, on("Hat"))
    UI.slider(hat, "HatSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("Hat"))
    UI.slider(hat, "HatPoint", "Height", "triangle", 0.2, 1.6, 0.05, nil, nil, on("Hat"))
    UI.slider(hat, "HatHeight", "Float", "move-vertical", 0, 1.5, 0.05, nil, nil, on("Hat"))
    UI.slider(hat, "HatTilt", "Tilt", "rotate-cw", -30, 30, 1, "°", nil, on("Hat"))
    UI.slider(hat, "HatSpin", "Spin", "refresh-cw", -3, 3, 0.05, nil, nil, on("Hat"))
    UI.toggle(hat, "HatRim", "Glowing rim", "circle", nil, nil, on("Hat"))

    local halo = AccTab:CreateGroupbox({ Name = "halo", Icon = "circle-dot", Side = "Right" })
    UI.toggle(halo, "Halo", "Halo", "circle-dot", "頭の上の光の輪")
    UI.drop(halo, "HaloStyle", "Style", "shapes", Fx.HALO_STYLES, nil, on("Halo"))
    UI.drop(halo, "HaloMode", "Color", "palette", COLOR_MODES, nil, on("Halo"))
    UI.color(halo, "HaloA", "Color 1", "droplet", { DependsOn = { Flag = "HaloMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(halo, "HaloB", "Color 2", "droplets", { DependsOn = { Flag = "HaloMode", Value = "Gradient" } })
    UI.slider(halo, "HaloSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("Halo"))
    UI.slider(halo, "HaloHeight", "Height", "move-vertical", 0.4, 2.5, 0.05, nil, nil, on("Halo"))
    UI.slider(halo, "HaloSpin", "Spin", "rotate-cw", -3, 3, 0.05, nil, nil, on("Halo"))

    local wings = AccTab:CreateGroupbox({ Name = "wings", Icon = "feather", Side = "Left" })
    UI.toggle(wings, "Wings", "Wings", "feather", "光の羽根と膜の翼。走ると後ろへ流れ、空中で羽ばたく")
    UI.drop(wings, "WingStyle", "Style", "shapes", Fx.WING_STYLES, nil, on("Wings"))
    UI.drop(wings, "WingMode", "Color", "palette", COLOR_MODES, nil, on("Wings"))
    UI.color(wings, "WingColor", "Color 1", "droplet", { DependsOn = { Flag = "WingMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(wings, "WingColor2", "Color 2", "droplets", { DependsOn = { Flag = "WingMode", Value = "Gradient" } })
    UI.slider(wings, "WingSize", "Size", "maximize", 0.5, 2, 0.05, "x", nil, on("Wings"))
    UI.slider(wings, "WingFlap", "Flap", "wind", 0, 2, 0.05, "x", nil, on("Wings"))
    UI.slider(wings, "WingGlow", "Glow", "sun", 0.3, 2, 0.05, "x", nil, on("Wings"))
    UI.toggle(wings, "WingFill", "Membrane", "layers", "羽根のあいだを淡い光の膜で埋める", nil, on("Wings"))
    UI.toggle(wings, "WingMotes", "Falling light", "sparkle", "羽先から光の粒がこぼれる", nil, on("Wings"))
    UI.toggle(wings, "WingAura", "Wing aura", "flame", "羽根のまわりから霞や光が立ちのぼる", nil, on("Wings"))
    UI.drop(wings, "WingAuraStyle", "Aura style", "sparkles", Fx.WING_AURAS, nil, on("WingAura"))
    UI.slider(wings, "WingAuraRate", "Aura amount", "layers", 0.2, 3, 0.05, "x", nil, on("WingAura"))
    local crest = AccTab:CreateGroupbox({ Name = "foot crest", Icon = "circle", Side = "Right" })
    UI.toggle(crest, "GroundRing", "Foot crest", "circle", "足元で回りながら呼吸する紋")
    UI.drop(crest, "CrestShape", "Shape", "shapes", SHAPE_NAMES, nil, on("GroundRing"))
    UI.drop(crest, "RingMode", "Color", "palette", COLOR_MODES, nil, on("GroundRing"))
    UI.color(crest, "RingA", "Color 1", "droplet", { DependsOn = { Flag = "RingMode", Value = function(v) return v ~= "Palette" and v ~= "Rainbow" end } })
    UI.color(crest, "RingB", "Color 2", "droplets", { DependsOn = { Flag = "RingMode", Value = "Gradient" } })
    UI.slider(crest, "RingSize", "Size", "maximize", 0.5, 2.5, 0.05, "x", nil, on("GroundRing"))
end

-- ========================================================================
-- Motion
-- ========================================================================
local FxTab = Window:CreateTab({ Name = "Motion", Desc = "trails & movement", Icon = "wind" })
do
    local trail = FxTab:CreateGroupbox({ Name = "trail", Icon = "wind", Side = "Left" })
    UI.toggle(trail, "Trail", "Trail", "wind")
    UI.drop(trail, "TrailFrom", "From", "move", { "Body", "Feet", "Hands", "All" }, nil, on("Trail"))
    UI.colors(trail, "TrailMode", "TrailA", "TrailB")
    UI.slider(trail, "TrailLife", "Length", "ruler", 0.1, 2, 0.05, "s", nil, on("Trail"))
    UI.slider(trail, "TrailWidth", "Width", "move-horizontal", 0.3, 4, 0.1, nil, nil, on("Trail"))
    UI.slider(trail, "TrailTr", "Transparency", "droplet", 0, 0.9, 0.01, nil, nil, on("Trail"))
    UI.slider(trail, "TrailGlow", "Glow", "sun", 0, 1, 0.01, nil, nil, on("Trail"))

    local after = FxTab:CreateGroupbox({ Name = "afterimage", Icon = "copy", Side = "Right" })
    UI.toggle(after, "AfterImage", "Afterimage", "copy", "動くと体の残像が残る")
    UI.drop(after, "AfterMaterial", "Material", "layers", Fx.AFTER_MATERIALS, nil, on("AfterImage"))
    UI.colors(after, "AfterMode", "AfterA", "AfterB")
    UI.slider(after, "AfterRate", "Rate", "gauge", 2, 20, 1, "/s", nil, on("AfterImage"))
    UI.slider(after, "AfterLife", "Fade", "timer", 0.15, 1.5, 0.05, "s", nil, on("AfterImage"))

    local motion = FxTab:CreateGroupbox({ Name = "jump & land", Icon = "arrow-up", Side = "Left" })
    UI.toggle(motion, "JumpRing", "Jump crest", "arrow-up", "跳ぶと地面に紋が開いて広がる")
    UI.toggle(motion, "LandRing", "Landing crest", "arrow-down", "高く跳ぶほど大きく広がる")
    UI.colors(motion, "RingFxMode", "RingFxA", "RingFxB")

    local steps = FxTab:CreateGroupbox({ Name = "footsteps", Icon = "footprints", Side = "Right" })
    UI.toggle(steps, "Footsteps", "Footsteps", "footprints", "歩いた跡が光る")
    UI.drop(steps, "StepStyle", "Style", "shapes", Fx.STEP_STYLES, nil, on("Footsteps"))
    UI.drop(steps, "StepMaterial", "Material", "layers", { "Neon", "ForceField", "Glass", "SmoothPlastic" }, nil,
        { DependsOn = { Flag = "StepStyle", Value = function(v) return v ~= "Ring" end } })
    UI.colors(steps, "StepMode", "StepA", "StepB")
    UI.slider(steps, "StepSize", "Size", "maximize", 0.4, 2.5, 0.05, "x", nil, on("Footsteps"))
    UI.slider(steps, "StepLife", "Fade", "timer", 0.3, 5, 0.1, "s", nil, on("Footsteps"))
    UI.slider(steps, "StepSpacing", "Spacing", "move-horizontal", 0.5, 2.5, 0.05, "x", nil, on("Footsteps"))
    UI.slider(steps, "StepBright", "Brightness", "sun", 0.1, 1, 0.01, nil, nil, on("Footsteps"))
    UI.toggle(steps, "StepRunOnly", "Only when running", "zap", nil, nil, on("Footsteps"))
end

-- ========================================================================
local CamTab = Window:CreateTab({ Name = "Camera", Desc = "fov & feel", Icon = "camera" })
do
    local fov = CamTab:CreateGroupbox({ Name = "field of view", Icon = "scan-eye", Side = "Left" })
    UI.toggle(fov, "FovOn", "Custom FOV", "scan-eye")
    UI.slider(fov, "Fov", "FOV", "scan", 30, 120, 1, "°", nil, on("FovOn"))
    UI.slider(fov, "ZoomFov", "Zoom FOV", "zoom-in", 10, 80, 1, "°", nil, on("FovOn"))
    UI.slider(fov, "FovSmooth", "Smoothness", "waves", 2, 30, 1, nil, nil, on("FovOn"))
    fov:CreateKeybind({
        Name = "Zoom (hold)", Icon = "zoom-in", CurrentKeybind = "C", HoldToInteract = true, Flag = "ZoomKey",
        DependsOn = "FovOn", Callback = function(held) Cam.zoomHeld = held == true end,
    })

    local feel = CamTab:CreateGroupbox({ Name = "feel", Icon = "move-3d", Side = "Right" })
    UI.toggle(feel, "Tilt", "Strafe tilt", "rotate-ccw", "横に動くとカメラが少し傾く")
    UI.slider(feel, "TiltAmount", "Amount", "rotate-cw", 0.5, 8, 0.1, "°", nil, on("Tilt"))
    UI.toggle(feel, "MotionBlur", "Motion blur", "wind", "視点を速く回した時だけぼける")
    UI.slider(feel, "BlurAmount", "Strength", "gauge", 0.2, 3, 0.05, "x", nil, on("MotionBlur"))
    UI.toggle(feel, "ZoomUnlock", "Zoom distance", "zoom-out", "カメラを遠くまで引けるようにする")
    UI.slider(feel, "MaxZoom", "Max distance", "ruler", 20, 1000, 5, nil, nil, on("ZoomUnlock"))
end

-- ========================================================================
-- HUD
-- ========================================================================
local HudTab = Window:CreateTab({ Name = "HUD", Desc = "crosshair & overlays", Icon = "monitor" })
do
    local cross = HudTab:CreateGroupbox({ Name = "crosshair", Icon = "crosshair", Side = "Left" })
    UI.toggle(cross, "Cross", "Crosshair", "crosshair")
    UI.drop(cross, "CrossStyle", "Style", "shapes", Cross.STYLES, nil, on("Cross"))
    UI.colors(cross, "CrossMode", "CrossA", "CrossB")
    UI.slider(cross, "CrossGap", "Gap", "move-horizontal", 0, 30, 1, "px", nil, on("Cross"))
    UI.slider(cross, "CrossLen", "Length", "ruler", 2, 30, 1, "px", nil, on("Cross"))
    UI.slider(cross, "CrossThick", "Thickness", "minus", 1, 8, 1, "px", nil, on("Cross"))
    UI.slider(cross, "CrossOpacity", "Opacity", "droplet", 0.1, 1, 0.01, nil, nil, on("Cross"))
    UI.slider(cross, "CrossSpin", "Spin", "rotate-cw", -4, 4, 0.05, nil, nil, on("Cross"))
    UI.toggle(cross, "CrossOutline", "Outline", "square", nil, nil, on("Cross"))
    UI.toggle(cross, "CrossDot", "Center dot", "dot", nil, nil, on("Cross"))
    UI.toggle(cross, "CrossDynamic", "Dynamic", "move", "動くと少し開く", nil, on("Cross"))
    UI.toggle(cross, "CrossBreathe", "Breathe", "heart-pulse", nil, nil, on("Cross"))
    UI.toggle(cross, "CrossHideCursor", "Hide cursor", "mouse-pointer-2", "一人称の時、マウスの印を隠す", nil, on("Cross"))
    UI.toggle(cross, "CrossFollow", "Follow mouse", "mouse", "マウスが自由な時はマウスの位置に出す", nil, on("Cross"))

    local hud = HudTab:CreateGroupbox({ Name = "overlays", Icon = "layout-dashboard", Side = "Right" })
    UI.toggle(hud, "Watermark", "Watermark", "type", "左上にロゴと fps / ms / 時刻")
    UI.toggle(hud, "Speedo", "Velocity", "gauge", "流れる棒グラフで速さを見せる (空中の所はテーマの色)")
    UI.slider(hud, "SpeedoMax", "Full at", "gauge", 10, 200, 1, nil, nil, on("Speedo"))
    UI.toggle(hud, "Keys", "Keystrokes", "keyboard", "WASD とスペースの表示")
    UI.toggle(hud, "Session", "Session stats", "chart-line", "時間・距離・ジャンプ・最高速")
    hud:CreateToggle({ Name = "Move HUD", Icon = "move", Desc = "ON の間、HUD をドラッグして好きな所へ動かせる", CurrentValue = false,
        Callback = function(v) Layout.setEdit(v) end })
    hud:CreateButton({ Name = "Reset HUD positions", Icon = "rotate-ccw", Callback = function() Layout.reset() end })

    local screen = HudTab:CreateGroupbox({ Name = "screen", Icon = "film", Side = "Right" })
    UI.toggle(screen, "Vignette", "Vignette", "circle-dashed", "画面の縁を暗く")
    UI.slider(screen, "VignetteStrength", "Strength", "gauge", 0.1, 1, 0.01, nil, nil, on("Vignette"))
    UI.color(screen, "VignetteColor", "Color", "palette", on("Vignette"))
    UI.toggle(screen, "Letterbox", "Cinema bars", "film", "上下の黒い帯")
    UI.slider(screen, "LetterboxSize", "Size", "move-vertical", 0.03, 0.2, 0.005, nil, nil, on("Letterbox"))
    UI.toggle(screen, "ScreenTint", "Screen tint", "paint-bucket")
    UI.color(screen, "TintColor", "Color", "palette", on("ScreenTint"))
    UI.slider(screen, "TintStrength", "Strength", "gauge", 0.02, 0.4, 0.01, nil, nil, on("ScreenTint"))
    UI.toggle(screen, "SpeedLines", "Speed lines", "zap", "速く動くと縁から線が流れる")
    UI.slider(screen, "SpeedLinesAt", "Starts at", "gauge", 10, 100, 1, nil, nil, on("SpeedLines"))
end

-- ========================================================================
-- Emotes
-- ========================================================================
local EmoteTab = Window:CreateTab({ Name = "Emotes", Desc = "dance anywhere", Icon = "smile" })
do
    local now = EmoteTab:CreateGroupbox({ Name = "now playing", Icon = "play", Side = "Left" })
    now:CreateLabel({ Text = "", Update = function()
        return Emote.current and ("▶  " .. Emote.current.name) or "止まっています"
    end, UpdateRate = 0.25 })
    now:CreateButton({ Name = "Stop", Icon = "square", Callback = function() Emote.stop() end })
    now:CreateButton({ Name = "Random", Icon = "shuffle", Callback = function()
        local ok, err = Emote.random()
        if ok == false then notify("emote", err, "Warning") end
    end })
    now:CreateButton({ Name = "Favorite this", Icon = "star", Callback = function()
        local r = Emote.toggleFav()
        if r == nil then notify("emote", "再生中のエモートがありません", "Warning")
        else notify("emote", r and "お気に入りに入れました" or "お気に入りから外しました", "Success") end
        if Emote.onList then Emote.onList() end
    end })
    now:CreateKeybind({ Name = "Stop key", Icon = "square", CurrentKeybind = "G", Flag = "EmoteStopKey", Callback = function()
        if Emote.current then announce("Emote", "stopped") end
        Emote.stop()
    end })
    now:CreateKeybind({ Name = "Random key", Icon = "shuffle", Flag = "EmoteRandomKey", Callback = function()
        if Emote.random() and Emote.current then announce(Emote.current.name, "emote") end
    end })

    local opt = EmoteTab:CreateGroupbox({ Name = "options", Icon = "sliders-horizontal", Side = "Right" })
    UI.toggle(opt, "EmoteLoop", "Loop", "repeat", nil, function(v) if Emote.track then Emote.track.Looped = v end end)
    UI.toggle(opt, "EmoteWalk", "Keep while moving", "footprints", "動いても止めない")
    UI.toggle(opt, "EmoteFreeze", "Freeze", "pause", "今のポーズで止める", function() Emote.applySpeed() end)
    UI.slider(opt, "EmoteSpeed", "Speed", "gauge", 0.1, 3, 0.05, "x", function() Emote.applySpeed() end)

    EmoteTab:CreateSection({ Name = "browse", Icon = "search" })
    EmoteTab:CreateLabel({ Text = "", Update = function()
        local head = Emote.loaded and "" or "一覧を読み込み中 · "
        return string.format("%s%d 件  ·  %d / %d ページ", head, #Emote.filtered, Emote.page, Emote.pages())
    end, UpdateRate = 0.3 })
    local searchToken = 0
    EmoteTab:CreateInput({
        Name = "Search", Icon = "search", PlaceholderText = "名前で探す",
        -- 打つたびに探すと重いので、打ち終わって 0.25 秒たってから
        OnChanged = function(text)
            searchToken += 1
            local my = searchToken
            task.delay(0.25, function() if my == searchToken then Emote.filter(text) end end)
        end,
        Callback = function(text) Emote.filter(text) end,
    })
    UI.toggle(EmoteTab, "EmoteFavOnly", "Favorites only", "star", nil, function() Emote.filter() end)

    local gallery
    local function showPage()
        if gallery then gallery:Refresh(Emote.pageItems(), false) end
    end
    EmoteTab:CreateButton({ Name = "Previous page", Icon = "chevron-left", Callback = function()
        Emote.page = math.max(1, Emote.page - 1)
        showPage()
    end })
    EmoteTab:CreateButton({ Name = "Next page", Icon = "chevron-right", Callback = function()
        Emote.page = math.min(Emote.pages(), Emote.page + 1)
        showPage()
    end })
    gallery = EmoteTab:CreateGallery({
        Name = "Emotes", Items = {}, AllowNone = false,
        Callback = function(_, item)
            if not (item and item.emote) then return end
            local ok, err = Emote.play(item.emote)
            if not ok then notify("emote", err or "再生できませんでした", "Warning") end
        end,
    })
    Emote.onList = showPage
    Emote.filter("")
    Emote.load()
end

-- ========================================================================
-- Music
-- ========================================================================
local MusicTab = Window:CreateTab({ Name = "Music", Desc = "rofy", Icon = "music" })
do
    MusicTab:CreateParagraph({
        Title = "Rofy",
        Content = "Spotify のプレイヤー。開いたら Rofy の ⚙ からトークンを入れる。\nRight Shift で表示 / 非表示 (このメニューは Right Ctrl)。",
    })
    MusicTab:CreateButton({ Name = "Open Rofy", Icon = "play", Style = "Primary", Callback = function()
        Music.close()
        local ok, err = Music.open()
        notify("Rofy", ok and "開きました" or err, ok and "Success" or "Warning")
    end })
    MusicTab:CreateButton({ Name = "Close Rofy", Icon = "square", Callback = function()
        notify("Rofy", Music.close() and "閉じました" or "開いていません")
    end })
    UI.toggle(MusicTab, "RofyAuto", "Open with LarpHUB", "power", "LarpHUB を実行した時に Rofy も一緒に開く。開いている間は、LarpHUB のお知らせも上の島に出る")
end
-- ========================================================================
-- Settings
-- ========================================================================
local SetTab = Window:CreateTab({ Name = "Settings", Desc = "ui & configs", Icon = "settings" })
do
    SetTab:CreateUISettings({ Groupbox = true })
    SetTab:CreateConfigManager({ Name = "configs" })
    local misc = SetTab:CreateGroupbox({ Name = "misc", Icon = "shield", Side = "Left" })
    UI.toggle(misc, "AntiAFK", "Anti-AFK", "coffee", "放置で切断されないようにする")
    UI.toggle(misc, "AntiFling", "Anti-fling", "shield", "ほかの人の体をすり抜けて、飛ばされないようにする")
    SetTab:CreateSection({ Name = "script", Icon = "power" })
    SetTab:CreateButton({ Name = "Unload", Icon = "trash-2", Style = "Danger", Desc = "すべて元に戻して閉じる", Callback = function()
        Window:Confirm({
            Title = "Unload?", Content = "すべての効果を元に戻して閉じます", ConfirmText = "Unload", Danger = true,
            Icon = "trash-2", Callback = unload,
        })
    end })
end

Window:SelectTab("Sigil")
Aozora:LoadConfiguration()
-- 読み込んだ設定に合わせて、空とゲームの効果を一度だけ当て直す
World.applySky()
World.setGameFx(C.DisableGameFx)
ready = true
if C.RofyAuto and not G.RofyIsland then
    task.spawn(function()
        Music.open()
        -- Rofy の島ができるのを少し待ってから、LarpHUB の準備ができたことを出す
        for _ = 1, 40 do
            if G.RofyIsland then break end
            task.wait(0.1)
        end
        task.wait(1)
        announce("LarpHUB", "Right Ctrl でメニュー")
    end)
elseif G.RofyIsland then
    announce("LarpHUB", "Right Ctrl でメニュー")
end
print("[LarpHUB] loaded  —  Right Ctrl でメニュー")
