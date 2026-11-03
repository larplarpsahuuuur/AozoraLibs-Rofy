local ContentProvider = game:GetService("ContentProvider")

local Acon = { Version = "1.0", Default = "Lucide", Sets = {} }

local BASE = "https://raw.githubusercontent.com/Nebula-Softworks/Nebula-Icon-Library/master/"
Acon.Sources = {
    Lucide = BASE .. "LucideIcons.luau",
    Material = BASE .. "MaterialIcons.luau",
    Phosphor = BASE .. "Phosphor.luau",
    ["Phosphor-Filled"] = BASE .. "Phosphor%20Filled.luau",
    Symbols = BASE .. "Symbols.luau",
    ["Symbols-Filled"] = BASE .. "Symbols-Filled.luau",
    Lab = BASE .. "LucideLab.luau",
    Fluency = BASE .. "Fluency.luau",
}

-- 大文字小文字を気にせず書けるように
local canonical = {}
for name in pairs(Acon.Sources) do canonical[string.lower(name)] = name end

local function setName(source)
    source = source or Acon.Default
    return canonical[string.lower(tostring(source))] or source
end

local loading = {}

-- セットを読み込む (読み込み中に別の所から呼ばれたら、終わるまで待つ)
function Acon:Set(source)
    local name = setName(source)
    local set = self.Sets[name]
    if set ~= nil then return set or nil end
    if loading[name] then
        while loading[name] do task.wait() end
        return self.Sets[name] or nil
    end
    local url = self.Sources[name]
    if not url then return nil end
    loading[name] = true
    local ok, result = pcall(function()
        local src = game:HttpGet(url)
        local fn = loadstring(src)
        return fn and fn()
    end)
    loading[name] = nil
    if ok and type(result) == "table" then
        self.Sets[name] = result
        return result
    end
    warn("[Acon] could not load " .. name .. ": " .. tostring(result))
    self.Sets[name] = false
    return nil
end

-- "セット:名前" をばらす
local function split(name, source)
    local s, n = string.match(tostring(name), "^([%w%-]+):(.+)$")
    if s and canonical[string.lower(s)] then return n, s end
    return name, source
end

function Acon:Id(name, source)
    if name == nil then return nil end
    if type(name) == "number" then return name end
    name, source = split(name, source)
    local set = self:Set(source)
    local id = set and set[name]
    return tonumber(id)
end

function Acon:Get(name, source)
    local id = self:Id(name, source)
    return id and ("rbxassetid://" .. id) or nil
end

function Acon:Has(name, source)
    return self:Id(name, source) ~= nil
end

-- 名前で探す。前方一致を先に、次に途中一致
function Acon:Search(query, source, limit)
    local set = self:Set(source) or {}
    query = string.lower(tostring(query or ""))
    local first, rest = {}, {}
    for name in pairs(set) do
        local i = string.find(name, query, 1, true)
        if i == 1 then table.insert(first, name) elseif i then table.insert(rest, name) end
    end
    table.sort(first)
    table.sort(rest)
    for _, n in ipairs(rest) do table.insert(first, n) end
    if limit then
        for i = #first, limit + 1, -1 do first[i] = nil end
    end
    return first
end

-- 先に読み込んでおく (初めて出す時のちらつきを無くす)
function Acon:Preload(names, source)
    local list = {}
    for _, n in ipairs(names or {}) do
        local img = self:Get(n, source)
        if img then table.insert(list, img) end
    end
    task.spawn(function() pcall(ContentProvider.PreloadAsync, ContentProvider, list) end)
end

-- ImageLabel を作る
function Acon:Image(parent, name, props, source)
    local img = Instance.new("ImageLabel")
    img.BackgroundTransparency = 1
    img.Size = UDim2.fromOffset(16, 16)
    img.ScaleType = Enum.ScaleType.Fit
    img.Image = self:Get(name, source) or ""
    for k, v in pairs(props or {}) do img[k] = v end
    img.Parent = parent
    return img
end

-- 自分のセットを足す: Acon:Register("Mine", { logo = 123456, ... })
function Acon:Register(name, tbl)
    self.Sets[name] = tbl
    canonical[string.lower(name)] = name
end

pcall(function()
    local G = (type(getgenv) == "function" and getgenv()) or _G
    G.Acon = Acon
end)

return Acon
