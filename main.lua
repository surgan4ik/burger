-- [[ RIVALS DOMINATOR V6: TRIGGERBOT + ALL FEATURES ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- 1. НАСТРОЙКИ
_G.Settings = {
    Box = false,
    Names = false,
    Chams = false,
    Hitboxes = false,
    RapidFire = false,
    NoRecoil = false,
    Triggerbot = false, -- Новая фича
    HitboxSize = 5,
    Visible = true,
    ColorVisible = Color3.fromRGB(0, 255, 120),
    ColorHidden = Color3.fromRGB(255, 50, 50)
}

-- Функция проверки команды
local function isEnemy(plr)
    if plr.Team == LocalPlayer.Team and plr.Team ~= nil then return false end
    return true
end

-- 2. МЕНЮ (RightShift)
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Size = UDim2.new(0, 210, 0, 400) -- Еще чуть выше под триггер
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local function CreateButton(name, settingKey, pos)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = UDim2.new(0.05, 0, 0, 45 + pos)
    btn.Text = name
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    
    btn.MouseButton1Click:Connect(function()
        _G.Settings[settingKey] = not _G.Settings[settingKey]
        btn.BackgroundColor3 = _G.Settings[settingKey] and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(40, 40, 40)
    end)
end

CreateButton("ESP BOXES", "Box", 0)
CreateButton("PLAYER NAMES", "Names", 40)
CreateButton("PRO CHAMS", "Chams", 80)
CreateButton("LEGIT HITBOX", "Hitboxes", 120)
CreateButton("RAPID FIRE", "RapidFire", 160)
CreateButton("NO RECOIL", "NoRecoil", 200)
CreateButton("TRIGGERBOT", "Triggerbot", 240) -- Кнопка Триггера

-- 3. ЛОГИКА ТРИГГЕРБОТА
RunService.RenderStepped:Connect(function()
    if _G.Settings.Triggerbot then
        local target = Mouse.Target
        if target and target.Parent then
            -- Проверяем, является ли цель частью персонажа игрока
            local character = target.Parent
            if not character:FindFirstChild("Humanoid") then
                character = target.Parent.Parent -- На случай аксессуаров
            end
            
            local player = Players:GetPlayerFromCharacter(character)
            if player and player ~= LocalPlayer and isEnemy(player) then
                -- Если навелись на врага - стреляем
                mouse1press()
                task.wait(0.02) -- Минимальная задержка, чтобы не залагало
                mouse1release()
            end
        end
    end
end)

-- 4. ОСТАЛЬНАЯ ЛОГИКА (No Recoil / ESP / Hitboxes)
RunService.RenderStepped:Connect(function()
    if _G.Settings.NoRecoil then
        local recoil = Camera:FindFirstChild("Recoil") or Camera:FindFirstChild("Shake")
        if recoil then recoil:Destroy() end
    end
end)

local function addESP(plr)
    if plr == LocalPlayer then return end
    local box = Drawing.new("Square")
    box.Thickness = 1
    local name = Drawing.new("Text")
    name.Size = 14
    name.Center = true
    name.Outline = true
    local highlight = nil

    RunService.RenderStepped:Connect(function()
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and _G.Settings.Visible and isEnemy(plr) then
            local hrp = plr.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

            if _G.Settings.Chams then
                if not highlight or highlight.Parent ~= plr.Character then highlight = Instance.new("Highlight", plr.Character) end
                highlight.Enabled = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.FillColor = _G.Settings.ColorHidden
                highlight.OutlineColor = _G.Settings.ColorVisible
            elseif highlight then highlight.Enabled = false end

            if _G.Settings.Hitboxes then
                hrp.Size = Vector3.new(_G.Settings.HitboxSize, _G.Settings.HitboxSize, _G.Settings.HitboxSize)
                hrp.Transparency = 0.7
            else
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 1
            end

            if onScreen then
                box.Visible = _G.Settings.Box
                box.Size = Vector2.new(2000 / pos.Z, 2500 / pos.Z)
                box.Position = Vector2.new(pos.X - box.Size.X / 2, pos.Y - box.Size.Y / 2)
                box.Color = _G.Settings.ColorVisible
                name.Visible = _G.Settings.Names
                name.Text = plr.Name
                name.Position = Vector2.new(pos.X, pos.Y - (box.Size.Y / 2) - 15)
            else box.Visible = false name.Visible = false end
        else
            box.Visible = false
            name.Visible = false
            if highlight then highlight.Enabled = false end
        end
    end)
end

for _, p in pairs(Players:GetPlayers()) do addESP(p) end
Players.PlayerAdded:Connect(addESP)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        _G.Settings.Visible = not _G.Settings.Visible
        MainFrame.Visible = _G.Settings.Visible
    end
end)

