--[[ =====================================================================
     KAIZO HUB  —  Loader (PC / Mobile  ·  Bản Việt Hoá + Restyle)
     ---------------------------------------------------------------------
     Gốc      : Loader.Lua (vxnypromax)  ->  payload pjrm.md (VM 桜 0.9)
     Rebrand  : Kaizo Hub  —  by Tiktok admin @hetcuu83

     Logic gốc giữ nguyên 100%:
       1) check game.GameId trong whitelist
       2) khớp -> game:HttpGet(payload) -> loadstring(...)() -> chạy hub

     Phần mình thay đổi chỉ nằm ở LỚP THAM SỐ (không sửa file payload,
     vì payload có hàm check toàn vẹn — sửa thẳng vào là hub chết ngay):
       • Dịch toàn bộ menu sang tiếng Việt
       • Đổi "by vxny" -> "by Tiktok admin @hetcuu83"
       • Đổi bảng màu: cam/nâu -> tím + cyan (theme mới)

     Muốn tắt phần nào: sửa CONFIG.TRANSLATE / CONFIG.RESTYLE = false
     Muốn đổi tên:      sửa CONFIG.NAME / FOLDER / OPEN_LABEL / AUTHOR
     Chạy bỏ qua whitelist: CONFIG.IGNORE_WHITELIST = true
     ===================================================================== ]]

local CONFIG = {
    NAME        = "⚡ Kaizo Hub ⚡",
    FOLDER      = "Kaizo_Official",
    OPEN_LABEL  = "Mở Kaizo UI",
    AUTHOR      = "Tiktok:@hetcuu83",

    PAYLOAD_URL = "https://raw.githubusercontent.com/vxnypromax/Loader/refs/heads/main/pjrm.md",
    GAME_IDS    = { 10699717804, 10780708770 },

    -- true = bỏ qua check whitelist (khi bạn chắc chắn đang ở đúng game)
    IGNORE_WHITELIST = false,

    -- số lần thử lại khi tải payload thất bại
    RETRIES = 3,

    -- menu tiếng Việt
    TRANSLATE = true,

    -- bảng màu mới
    RESTYLE   = true,

    -- in log ra console Delta
    VERBOSE   = false,
}

---------------------------------------------------------------------
-- 0. Tương thích Lua 5.1 / Luau
---------------------------------------------------------------------

local pack   = table.pack   or function(...) return { n = select("#", ...), ... } end
local unpack = table.unpack or unpack

local function log(msg)
    if not CONFIG.VERBOSE then return end
    pcall(function() print("[Kaizo] " .. tostring(msg)) end)
end

local function getEnv()
    local ok, g = pcall(function() return getgenv() end)
    if ok and type(g) == "table" then return g end
    return _G
end

---------------------------------------------------------------------
-- 1. Bảng thay thế
---------------------------------------------------------------------

-- 1.1 Tên / thương hiệu / tác giả
local BRAND = {
    ["Winnable Hub - Projeto Remasterizado"] = CONFIG.NAME,
    ["Winnable_Official"]                    = CONFIG.FOLDER,
    ["Open Winnable UI"]                     = CONFIG.OPEN_LABEL,
    ["by vxny"]                              = CONFIG.AUTHOR,
    ["By vxny"]                              = CONFIG.AUTHOR,
    ["vxny"]                                 = "Tiktok admin @hetcuu83",
}

-- 1.2 Việt hoá menu
local VI = {
    -- Tab
    ["Main"]                                = "Chính",
    ["Main Menu"]                           = "Menu chính",
    ["Items"]                               = "Vật phẩm",
    ["Stats"]                               = "Chỉ số",
    ["Misc"]                                = "Khác",
    ["Premium"]                             = "Cao cấp",
    ["Settings"]                            = "Cài đặt",
    ["Config"]                              = "Cấu hình",

    -- Vũ khí
    ["Weapon Select"]                       = "Chọn vũ khí",
    ["Select Weapon To Use"]                = "Chọn vũ khí để dùng",
    ["Refresh Player Dropdown"]             = "Làm mới danh sách người chơi",

    -- Farm / Main
    ["Auto Farm Level"]                     = "Tự động cày cấp",
    ["Auto Farm Your Level Until MAX."]     = "Tự động cày cấp cho bạn đến MAX",
    ["Auto Farm Height"]                    = "Chiều cao cày",
    ["Height"]                              = "Chiều cao",
    ["Auto Farm Distance"]                  = "Khoảng cách cày",
    ["Distance"]                            = "Khoảng cách",

    -- Items
    ["Auto Buso"]                           = "Tự động Buso",
    ["Auto Buy Buso And Turn It For You."]  = "Tự động mua Buso và bật sẵn cho bạn",
    ["Auto Equip Accessories"]              = "Tự động trang bị phụ kiện",
    ["Auto Equip Your Accessories."]        = "Tự động trang bị phụ kiện cho bạn",
    ["Auto Buy x2 XP (Candy)"]              = "Tự động mua x2 XP (Candy)",
    ["Auto Buy x2 XP Thought The Candy Event Shop."] = "Tự động mua x2 XP ở shop sự kiện Candy",
    ["Auto Saber"]                          = "Tự động Saber",
    ["Auto Grind Saber Sword For You When You Reached Lv 200."] = "Tự động cày kiếm Saber khi đạt Lv 200",
    ["Auto Chest"]                          = "Tự động Chest",
    ["Auto Teleport You To The Chest. (Money Farm + Risk)"] = "Tự động dịch chuyển tới Chest (farm tiền + có rủi ro)",
    ["Auto Bring Fruit"]                    = "Tự động kéo Fruit",
    ["Auto Teleport Fruit To You."]         = "Tự động dịch chuyển Fruit về chỗ bạn",

    -- Stats
    ["Auto Add Melee Stats By 3 Every 30 ms."]      = "Tự động cộng Melee +3 mỗi 30 ms",
    ["Auto Add Defense Stats By 3 Every 30 ms."]    = "Tự động cộng Defense +3 mỗi 30 ms",
    ["Auto Add Sword Stats By 3 Every 30 ms."]      = "Tự động cộng Sword +3 mỗi 30 ms",
    ["Auto Add Gun Stats By 3 Every 30 ms."]        = "Tự động cộng Gun +3 mỗi 30 ms",
    ["Auto Add Blox Fruit Stats By 3 Every 30 ms."] = "Tự động cộng Blox Fruit +3 mỗi 30 ms",
}

-- 1.3 Bảng màu mới: cam/nâu -> tím + cyan
local COLOR = {
    -- nền
    ["#161109"] = "#0A0A12",
    ["#140f08"] = "#07070C",
    ["#1a1208"] = "#0F0E18",
    ["#241808"] = "#171326",
    ["#241707"] = "#1A1530",
    ["#2c1d09"] = "#141024",
    ["#332009"] = "#1E1832",
    ["#3d270b"] = "#251D3D",
    ["#000000"] = "#05040A",

    -- màu chính / accent
    ["#ff8800"] = "#7C5CFF",
    ["#ffaa00"] = "#8B5CF6",
    ["#ff9d00"] = "#9F7AEA",
    ["#e6a845"] = "#A78BFA",
    ["#ffbb00"] = "#A78BFA",
    ["#ffbe4d"] = "#C4B5FD",
    ["#ffd275"] = "#DDD6FE",
    ["#ffcc00"] = "#22D3EE",
    ["#ffbe33"] = "#38BDF8",
    ["#ffd000"] = "#F472B6",

    -- chữ
    ["#fff8e7"] = "#F5F3FF",
    ["#f5e6c8"] = "#EDE9FE",

    -- gradient + trạng thái
    ["ff0f7b"] = "7C5CFF",
    ["f89b29"] = "22D3EE",
    ["#4ef57b"] = "#34D399",
}

--WindUI có thể nhận màu dạng "#rrggbb" hoặc "rrggbb"
local COLOR_MAP = {}
for k, v in pairs(COLOR) do
    local lk = string.lower(k)
    COLOR_MAP[lk] = v
    if string.sub(lk, 1, 1) == "#" then
        COLOR_MAP[string.sub(lk, 2)] = string.sub(v, 2)
    end
end

---------------------------------------------------------------------
-- 2. Hàm thay thế chuỗi
---------------------------------------------------------------------

local function rebrandString(s)
    local brand = BRAND[s]
    if brand then return brand end

    if CONFIG.TRANSLATE then
        local vi = VI[s]
        if vi then return vi end
    end

    if CONFIG.RESTYLE then
        local c = COLOR_MAP[string.lower(s)]
        if c then return c end
    end

    if string.find(s, "Winnable", 1, true) then
        return (string.gsub(s, "Winnable", "Kaizo"))
    end

    return s
end

local rebrandDeep

rebrandDeep = function(tbl, depth)
    if type(tbl) ~= "table" or depth > 3 then return tbl end

    for k, v in pairs(tbl) do
        local tv = type(v)
        if tv == "string" then
            local nv = rebrandString(v)
            if nv ~= v then pcall(function() tbl[k] = nv end) end
        elseif tv == "table" then
            rebrandDeep(v, depth + 1)
        end
    end

    return tbl
end

local function rebrandArgs(args)
    for i = 1, args.n do
        local v = args[i]
        local tv = type(v)
        if tv == "string" then
            args[i] = rebrandString(v)
        elseif tv == "table" then
            rebrandDeep(v, 0)
        end
    end
end

---------------------------------------------------------------------
-- 3. Patch WindUI (mọi method, để bắt được cả AddTheme)
---------------------------------------------------------------------

local patchedMetatables = {}
local patchMethods

local function wrapMethod(fn)
    return function(self, ...)
        -- gọi kiểu .Method(cfg): self chính là bảng cấu hình
        if type(self) == "table" then
            local ok, mt = pcall(getmetatable, self)
            if ok and mt == nil then rebrandDeep(self, 0) end
        end

        local n = select("#", ...)
        if n == 0 then
            local r = fn(self)
            if type(r) == "table" then patchMethods(r, 0) end
            return r
        end

        local args = pack(...)
        rebrandArgs(args)

        local r = fn(self, unpack(args, 1, args.n))
        if type(r) == "table" then patchMethods(r, 0) end
        return r
    end
end

patchMethods = function(obj, depth)
    if type(obj) ~= "table" or depth > 3 then return obj end

    local ok, mt = pcall(getmetatable, obj)
    if not ok or type(mt) ~= "table" then return obj end

    local okm, methods = pcall(rawget, mt, "__index")
    if not okm or type(methods) ~= "table" or patchedMetatables[methods] then
        return obj
    end
    patchedMetatables[methods] = true

    local names = {}
    for name, fn in pairs(methods) do
        if type(name) == "string" and type(fn) == "function" then
            names[#names + 1] = name
        end
    end

    for _, name in ipairs(names) do
        local fn = methods[name]
        pcall(function() methods[name] = wrapMethod(fn) end)
    end

    return obj
end

local function patchLibrary(lib, depth)
    if type(lib) ~= "table" or depth > 3 then return lib end
    if rawget(lib, "__kaizo_patched") then return lib end

    local ok, createWindow = pcall(function() return lib.CreateWindow end)
    if not ok or type(createWindow) ~= "function" then return lib end

    local patched = function(a, b, ...)
        local n = select("#", ...)

        -- kiểu :CreateWindow(cfg)
        if type(a) == "table" and type(b) == "table" then
            rebrandDeep(a, 0)
            rebrandDeep(b, 0)
            local win = createWindow(a, b, ...)
            patchMethods(win, 0)
            return win
        end

        -- kiểu .CreateWindow(cfg)
        if type(a) == "table" and b == nil then
            rebrandDeep(a, 0)
            local win = createWindow(a, ...)
            patchMethods(win, 0)
            return win
        end

        if n == 0 and b == nil then
            local win = createWindow(a)
            if type(win) == "table" then patchMethods(win, 0) end
            return win
        end

        return createWindow(a, b, ...)
    end

    -- bọc luôn các hàm khác của lib (AddTheme, SetTheme, ...) để bắt cả
    -- bảng màu payload tự đăng ký trước khi tạo Window
    for key, val in pairs(lib) do
        if type(key) == "string" and type(val) == "function"
            and key ~= "CreateWindow" and not string.find(key, "__", 1, true) then
            local fn = val
            pcall(function()
                lib[key] = function(self, ...)
                    if type(self) == "table" then
                        local ok2, mt2 = pcall(getmetatable, self)
                        if ok2 and mt2 == nil then rebrandDeep(self, 0) end
                    end
                    local n2 = select("#", ...)
                    if n2 == 0 then return fn(self) end
                    local a2 = pack(...)
                    rebrandArgs(a2)
                    return fn(self, unpack(a2, 1, a2.n))
                end
            end)
        end
    end

    pcall(function()
        lib.CreateWindow = patched
        -- theme đã nằm sẵn trong bảng nội bộ của WindUI
        if type(lib.Themes) == "table" then rebrandDeep(lib.Themes, 0) end
        rawset(lib, "__kaizo_patched", true)
    end)

    return lib
end

---------------------------------------------------------------------
-- 4. Hook loadstring
---------------------------------------------------------------------

local function makeHook(realLoadstring)
    return function(src, chunkname)
        local fn, err = realLoadstring(src, chunkname)
        if type(fn) ~= "function" then
            return fn, err
        end
        return function(...)
            local res = pack(fn(...))
            if type(res[1]) == "table" then
                patchLibrary(res[1], 0)
                patchMethods(res[1], 0)
            end
            return unpack(res, 1, res.n)
        end
    end
end

local realLoadstringRef = nil

local function installHook()
    local seen, list = {}, {}

    local function addEnv(e)
        if type(e) == "table" and not seen[e] then
            seen[e] = true
            list[#list + 1] = e
        end
    end

    addEnv(_G)
    addEnv(getEnv())

    for _, env in ipairs(list) do
        local ok, real = pcall(rawget, env, "loadstring")
        if ok and type(real) == "function" then
            if not realLoadstringRef then realLoadstringRef = real end
            pcall(function() env.loadstring = makeHook(real) end)
        end
    end

    if not realLoadstringRef then
        local ok, real = pcall(function() return getEnv().loadstring end)
        if ok and type(real) == "function" then realLoadstringRef = real end
    end

    return realLoadstringRef
end

---------------------------------------------------------------------
-- 5. Tải payload (retry + fallback)
---------------------------------------------------------------------

local function fetch(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end

    local env = getEnv()
    local reqFns = {
        function() return request end,
        function() return http_request end,
        function() return syn and syn.request end,
        function() return env.request end,
    }

    for _, get in ipairs(reqFns) do
        local okf, fn = pcall(get)
        if okf and type(fn) == "function" then
            local okr, res = pcall(fn, { Url = url, Method = "GET" })
            if okr and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
                return res.Body
            end
        end
    end

    return nil
end

local function fetchWithRetry(url, retries)
    local lastErr = nil
    local total = math.max(1, retries or 1)

    for i = 1, total do
        local body = fetch(url)
        if body then
            if string.find(body, "<html", 1, true) or string.find(body, "<!DOCTYPE", 1, true) then
                lastErr = "server trả về HTML thay vì script"
            else
                return body
            end
        else
            lastErr = "không tải được"
        end
        if i < total then
            pcall(function() task.wait(1) end)
        end
    end

    return nil, lastErr
end

---------------------------------------------------------------------
-- 5.5  Lưới an toàn: dịch/màu ở tầng GUI
--      (phòng khi có chữ sinh ra lúc render mà hook không bắt được)
---------------------------------------------------------------------

local UI_EXTRA = {
    ["Close"]    = "Đóng",
    ["Minimize"] = "Thu nhỏ",
    ["Search"]   = "Tìm kiếm",
    ["Save"]     = "Lưu",
    ["Load"]     = "Tải",
    ["Confirm"]  = "Xác nhận",
    ["Cancel"]   = "Huỷ",
    ["Reset"]    = "Đặt lại",
    ["Delete"]   = "Xoá",
}

local function translateText(v)
    local t = type(v)
    if t ~= "string" then return v end
    local b = BRAND[v]
    if b then return b end
    if CONFIG.TRANSLATE then
        local vi = VI[v]
        if vi then return vi end
    end
    return v
end

local function sweepGui(container)
    if not container then return end
    pcall(function()
        for _, gui in ipairs(container:GetDescendants()) do
            local okc, cls = pcall(function() return gui.ClassName end)
            if okc and cls == "ScreenGui" then
                local nm = tostring(gui.Name)
                local isWind = string.find(nm, "WindUI", 1, true)
                    or string.find(nm, "Kaizo", 1, true)
                    or string.find(nm, "Winnable", 1, true)

                for _, d in ipairs(gui:GetDescendants()) do
                    pcall(function()
                        local okd, dcls = pcall(function() return d.ClassName end)
                        if okd and (dcls == "TextLabel" or dcls == "TextButton" or dcls == "TextBox") then
                            local txt = d.Text
                            local nv = translateText(txt)
                            if isWind and UI_EXTRA[nv] then nv = UI_EXTRA[nv] end
                            if nv ~= txt then d.Text = nv end
                        end
                    end)
                end
            end
        end
    end)
end

local function startGuiSweep()
    local spawnFn = (task and task.spawn) or function(f) pcall(f) end
    local waitFn  = (task and task.wait)  or function() end

    spawnFn(function()
        for _ = 1, 12 do
            pcall(function()
                local coreGui = game:GetService("CoreGui")
                sweepGui(coreGui)
            end)
            pcall(function()
                local plr = game:GetService("Players").LocalPlayer
                local pg = plr and plr:FindFirstChild("PlayerGui")
                sweepGui(pg)
            end)
            waitFn(1)
        end
    end)
end

---------------------------------------------------------------------
-- 6. Loader gốc
---------------------------------------------------------------------

local function isAllowedGame(gameId)
    for _, id in ipairs(CONFIG.GAME_IDS) do
        if gameId == id then return true end
    end
    return false
end

local function main()
    local realLoadstring = installHook()

    pcall(function()
        local env = getEnv()
        if type(env) == "table" then env.KaizoHub = CONFIG end
    end)

    local gameId = nil
    pcall(function() gameId = game.GameId end)
    log("GameId: " .. tostring(gameId))
    log("Ngôn ngữ menu: " .. (CONFIG.TRANSLATE and "Tiếng Việt" or "English"))
    log("Bảng màu: " .. (CONFIG.RESTYLE and "Tím/Cyan" or "Gốc"))

    if not CONFIG.IGNORE_WHITELIST and not isAllowedGame(gameId) then
        log("GameId không nằm trong whitelist -> dừng (không chạy).")
        log("Nếu chắc chắn đang ở đúng game: đặt CONFIG.IGNORE_WHITELIST = true rồi chạy lại.")
        return
    end

    log("Đang tải payload...")
    local source, err = fetchWithRetry(CONFIG.PAYLOAD_URL, CONFIG.RETRIES)
    if not source then
        log("Tải payload THẤT BẠI: " .. tostring(err))
        return
    end
    log("Đã tải payload (" .. tostring(#source) .. " bytes), đang chạy...")

    local loader = realLoadstring or loadstring
    local chunk, lerr = loader(source)
    if type(chunk) ~= "function" then
        log("Không compile được payload: " .. tostring(lerr))
        return
    end

    local ok, runErr = pcall(chunk)
    if not ok then
        log("Payload báo lỗi khi chạy: " .. tostring(runErr))
        return
    end

    startGuiSweep()
    log("Kaizo Hub đã chạy xong.")
end

main()
