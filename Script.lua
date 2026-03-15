-- Мурино Хоррор: Мульти-Скрипт
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- Настройки (Тумблеры)
local Settings = {
    ESP_Monsters = false,
    ESP_Items = false,
    ESP_Doors = false,
    Fullbright = false,
    WalkSpeedToggle = false,
    WalkSpeedValue = 50,
    AutoMinigame = false,
    IgnoreMonsters = false, -- Проходить сквозь монстров и ветер
    GiantArturButton = false
}

---------------------------------------------------------
-- 1. СИСТЕМА УВЕДОМЛЕНИЙ
---------------------------------------------------------
local function Notify(title, text)
    StarterGui:SetCore("SendNotification", {
        Title = title;
        Text = text;
        Duration = 5;
    })
end

-- Отслеживание спавна монстров
Workspace.DescendantAdded:Connect(function(descendant)
    if descendant:IsA("Model") and descendant:FindFirstChild("Humanoid") then
        -- Замените на реальные теги/имена монстров из игры
        if descendant.Name:match("Monster") or descendant.Name == "Seek" or descendant.Name == "Артур" then
            Notify("ВНИМАНИЕ!", "Монстр " .. descendant.Name .. " появился поблизости!")
        end
    end
end)

---------------------------------------------------------
-- 2. СИСТЕМА ESP (Подсветка)
---------------------------------------------------------
local function CreateESP(instance, color, textName)
    if not instance:FindFirstChild("ESPHighlight") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESPHighlight"
        highlight.FillColor = color
        highlight.OutlineColor = Color3.new(1, 1, 1)
        highlight.Parent = instance

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESPText"
        billboard.Size = UDim2.new(0, 100, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = instance

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.Text = textName
        text.TextColor3 = color
        text.TextScaled = true
        text.Parent = billboard
    end
end

local function ClearESP(instance)
    if instance:FindFirstChild("ESPHighlight") then instance.ESPHighlight:Destroy() end
    if instance:FindFirstChild("ESPText") then instance.ESPText:Destroy() end
end

---------------------------------------------------------
-- 3. ОСНОВНОЙ ЦИКЛ ФУНКЦИЙ
---------------------------------------------------------
RunService.RenderStepped:Connect(function()
    -- Fullbright
    if Settings.Fullbright then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.ColorShift_Bottom = Color3.new(1, 1, 1)
        Lighting.ColorShift_Top = Color3.new(1, 1, 1)
    end

    -- WalkSpeed
    if Settings.WalkSpeedToggle and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = Settings.WalkSpeedValue
    end

    -- Перебор объектов в мире
    for _, obj in pairs(Workspace:GetDescendants()) do
        
        -- ESP Монстров (Красный)
        if obj:IsA("Model") and (obj.Name == "Monster" or obj.Name == "Seek" or obj.Name == "ЗлойДруг") then
            if Settings.ESP_Monsters then
                CreateESP(obj, Color3.new(1, 0, 0), obj.Name)
            else
                ClearESP(obj)
            end
            
            -- Игнор коллизии (Сквозь монстров)
            if Settings.IgnoreMonsters then
                for _, part in pairs(obj:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                        part.CanTouch = false -- Отключает урон при касании
                    end
                end
            end
        end

        -- ESP Предметов (Зеленый)
        if obj:IsA("Tool") or obj.Name == "Item" then
            if Settings.ESP_Items then
                CreateESP(obj, Color3.new(0, 1, 0), obj.Name)
            else
                ClearESP(obj)
            end
        end

        -- Ветер / Вентиляция (Отключение урона)
        if Settings.IgnoreMonsters and (obj.Name == "WindVent" or obj.Name == "Wind") and obj:IsA("BasePart") then
            obj.CanTouch = false
        end

        -- Артур (Увеличенная кнопка E)
        if Settings.GiantArturButton and obj.Name == "Артур" then
            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt then
                prompt.MaxActivationDistance = 99999 -- Нажать E откуда угодно
            end
        end

        -- ESP Правильных Дверей (Синий)
        if obj.Name == "Door" then
            -- Проверка на "правильность" (зависит от логики игры, здесь пример проверки атрибута)
            if obj:GetAttribute("IsCorrect") == true or obj.Name == "CorrectDoor" then
                if Settings.ESP_Doors then
                    CreateESP(obj, Color3.new(0, 0, 1), "ПРАВИЛЬНАЯ ДВЕРЬ")
                else
                    ClearESP(obj)
                end
            end
        end
    end
end)

-- Авто-Мини-игра (Злой Друг)
-- Эта функция запускается асинхронно, чтобы не тормозить игру
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoMinigame then
            -- Ищем текст, который говорит Злой Друг (например, через BillboardGui или Dialog)
            -- ПРИМЕР: Если он просит яблоко, мы находим яблоко и "кликаем" на него скриптом
            local friend = Workspace:FindFirstChild("ЗлойДруг")
            if friend then
                local requiredFruit = friend:GetAttribute("RequestedFruit") -- Замени на реальную логику
                local fruitObj = Workspace:FindFirstChild(requiredFruit, true)
                if fruitObj and fruitObj:FindFirstChildWhichIsA("ClickDetector") then
                    fireclickdetector(fruitObj.ClickDetector)
                elseif fruitObj and fruitObj:FindFirstChildWhichIsA("ProximityPrompt") then
                    fireproximityprompt(fruitObj.ProximityPrompt)
                end
            end
        end
    end
end)

---------------------------------------------------------
-- 4. СОЗДАНИЕ ИНТЕРФЕЙСА (GUI)
---------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Можно двигать по экрану
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "MURINO HORROR HUB"
Title.TextColor3 = Color3.fromRGB(255, 0, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = MainFrame
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Костыль для отступа после заголовка
local Spacer = Instance.new("Frame")
Spacer.Size = UDim2.new(1, 0, 0, 45)
Spacer.BackgroundTransparency = 1
Spacer.Parent = MainFrame

-- Функция создания красивых кнопок
local function CreateButton(text, settingKey, colorOn)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.9, 0, 0, 35)
    Button.Position = UDim2.new(0.05, 0, 0, 0)
    Button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    Button.Text = text .. " [ВЫКЛ]"
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.GothamSemibold
    Button.TextSize = 14
    Button.Parent = MainFrame

    Button.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        if Settings[settingKey] then
            Button.Text = text .. " [ВКЛ]"
            Button.TextColor3 = colorOn
        else
            Button.Text = text .. " [ВЫКЛ]"
            Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
end

CreateButton("ESP Монстров", "ESP_Monsters", Color3.fromRGB(255, 50, 50))
CreateButton("ESP Предметов", "ESP_Items", Color3.fromRGB(50, 255, 50))
CreateButton("ESP Дверей", "ESP_Doors", Color3.fromRGB(50, 150, 255))
CreateButton("Fullbright (Светло)", "Fullbright", Color3.fromRGB(255, 255, 50))
CreateButton("Быстрый Бег", "WalkSpeedToggle", Color3.fromRGB(255, 150, 50))
CreateButton("Авто-Квест (Злой Друг)", "AutoMinigame", Color3.fromRGB(200, 50, 255))
CreateButton("Игнор Урона (Орел/Seek/Ветер)", "IgnoreMonsters", Color3.fromRGB(0, 255, 255))
CreateButton("Длинные руки (Артур)", "GiantArturButton", Color3.fromRGB(255, 100, 200))

Notify("Скрипт загружен!", "Удачной игры в Мурино Хоррор")
