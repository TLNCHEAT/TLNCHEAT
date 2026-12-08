local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local running = true

-- UI CHỈ CÓ 1 NÚT
local sg = Instance.new("ScreenGui")
sg.ResetOnSpawn = false
sg.Parent = lp:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(0, 20, 0, 100)
btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
btn.Text = "FARM RƯƠNG: ON"
btn.TextColor3 = Color3.new(1,1,1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 14
btn.BorderSizePixel = 0
btn.Draggable = true
btn.Parent = sg
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

btn.MouseButton1Click:Connect(function()
    running = not running
    btn.Text = running and "FARM RƯƠNG: ON" or "FARM RƯƠNG: OFF"
    btn.BackgroundColor3 = running and Color3.fromRGB(200, 30, 30) or Color3.fromRGB(60, 60, 60)
end)

-- NOCLIP (Chống rớt)
RunService.Stepped:Connect(function()
    if running and char then
        for _, p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

lp.CharacterAdded:Connect(function(c)
    char = c
    hrp = c:WaitForChild("HumanoidRootPart")
end)

-- HÀM LẤY RƯƠNG (Chỉ lấy rương chưa mở)
local function getChests()
    local list = {}
    local folder = workspace:FindFirstChild("Chests")
    if not folder then return list end
    for _, v in pairs(folder:GetChildren()) do
        if v:IsA("BasePart") and (v.Name == "Chest1" or v.Name == "Chest2" or v.Name == "Chest3") then 
            if v.Transparency < 1 then table.insert(list, v) end
        end
    end
    return list
end

-- HÀM ĐỔI SERVER
local function hopServer()
    task.wait(1)
    local pid = game.PlaceId
    local ok, data = pcall(function() 
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..pid.."/servers/Public?sortOrder=Asc&limit=100")) 
    end)
    if ok and data and data.data then
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                pcall(function() TeleportService:TeleportToPlaceInstance(pid, s.id, lp) end)
                return
            end
        end
    end
end

-- VÒNG LẶP NHẶT RƯƠNG
task.spawn(function()
    while true do
        task.wait(0.1)
        if not running or not hrp or not hrp.Parent then continue end

        local chests = getChests()
        if #chests == 0 then
            -- Không có rương thì đợi 2s xem có respawn không
            task.wait(2)
            if #getChests() == 0 and running then
                print("[Kaizo] Sạch rương, đổi server...")
                hopServer()
                return
            end
        else
            -- Sắp xếp rương gần nhất
            table.sort(chests, function(a, b) 
                return (hrp.Position - a.Position).Magnitude < (hrp.Position - b.Position).Magnitude 
            end)
            
            for _, chest in ipairs(chests) do
                if not running then break end
                -- Nếu rương vẫn còn và chưa mờ (chưa ai nhặt)
                if chest and chest.Parent and chest.Transparency < 1 then
                    pcall(function() hrp.CFrame = CFrame.new(chest.Position) end)
                    task.wait(0.1) -- Nhích nhẹ
                    pcall(function() hrp.CFrame = CFrame.new(chest.Position + Vector3.new(0, 3, 0)) end)
                    task.wait(0.05)
                    pcall(function() hrp.CFrame = CFrame.new(chest.Position) end)
                    task.wait(0.15) -- Chờ game load
                end
            end
        end
    end
end)

print("[Kaizo] Auto Chest Loaded")s = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", lbl)
    stroke.Color = Color3.fromRGB(255, 45, 85)
    stroke.Thickness = 1.5
end)

-- Dịch UI + đổi logo — quét nhiều lần để bắt logo load chậm
task.spawn(function()
    task.wait(2)
    viethoa(CoreGui)
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then viethoa(pg) end

    task.wait(1.5)
    viethoa(CoreGui)
    if pg then viethoa(pg) end

    task.wait(2)
    viethoa(CoreGui)
    if pg then viethoa(pg) end

    task.wait(3)
    viethoa(CoreGui)
    if pg then viethoa(pg) end
end)
