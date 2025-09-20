local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Настройки полета
local FLY_SPEED = 30
local isFlying = false
local bodyVelocity = nil
local bodyGyro = nil

-- Создаем интерфейс для мобильного управления
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlyMobileUI"
ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

-- Кнопка включения/выключения полета
local FlyButton = Instance.new("TextButton")
FlyButton.Name = "FlyButton"
FlyButton.Size = UDim2.new(0, 100, 0, 50)
FlyButton.Position = UDim2.new(0.8, 0, 0.7, 0)
FlyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
FlyButton.TextColor3 = Color3.new(1, 1, 1)
FlyButton.Text = "ПОЛЕТ"
FlyButton.Font = Enum.Font.SourceSansBold
FlyButton.TextSize = 18
FlyButton.Parent = ScreenGui

-- Джойстик для управления полетом
local JoypadFrame = Instance.new("Frame")
JoypadFrame.Name = "JoypadFrame"
JoypadFrame.Size = UDim2.new(0, 150, 0, 150)
JoypadFrame.Position = UDim2.new(0.1, 0, 0.6, 0)
JoypadFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
JoypadFrame.BackgroundTransparency = 0.5
JoypadFrame.Visible = false
JoypadFrame.Parent = ScreenGui

local JoypadThumb = Instance.new("Frame")
JoypadThumb.Name = "JoypadThumb"
JoypadThumb.Size = UDim2.new(0, 40, 0, 40)
JoypadThumb.Position = UDim2.new(0.5, -20, 0.5, -20)
JoypadThumb.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
JoypadThumb.BorderSizePixel = 0
JoypadThumb.Parent = JoypadFrame

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = JoypadThumb

-- Кнопка подъема
local UpButton = Instance.new("TextButton")
UpButton.Name = "UpButton"
UpButton.Size = UDim2.new(0, 60, 0, 60)
UpButton.Position = UDim2.new(0.8, 0, 0.5, -70)
UpButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
UpButton.TextColor3 = Color3.new(1, 1, 1)
UpButton.Text = "↑"
UpButton.Font = Enum.Font.SourceSansBold
UpButton.TextSize = 24
UpButton.Visible = false
UpButton.Parent = ScreenGui

-- Кнопка спуска
local DownButton = Instance.new("TextButton")
DownButton.Name = "DownButton"
DownButton.Size = UDim2.new(0, 60, 0, 60)
DownButton.Position = UDim2.new(0.8, 0, 0.5, 10)
DownButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
DownButton.TextColor3 = Color3.new(1, 1, 1)
DownButton.Text = "↓"
DownButton.Font = Enum.Font.SourceSansBold
DownButton.TextSize = 24
DownButton.Visible = false
DownButton.Parent = ScreenGui

-- Переменные для управления
local joypadActive = false
local joypadPosition = Vector2.new(0, 0)
local isGoingUp = false
local isGoingDown = false

-- Функции полета
function StartFlying()
    if isFlying then return end
    
    isFlying = true
    FlyButton.Text = "СТОП"
    FlyButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    JoypadFrame.Visible = true
    UpButton.Visible = true
    DownButton.Visible = true
    
    -- Создаем физические компоненты для полета
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
    bodyVelocity.P = 1250
    bodyVelocity.Parent = HumanoidRootPart
    
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(50000, 50000, 50000)
    bodyGyro.P = 1000
    bodyGyro.CFrame = HumanoidRootPart.CFrame
    bodyGyro.Parent = HumanoidRootPart
    
    -- Основной цикл полета
    local connection
    connection = game:GetService("RunService").Heartbeat:Connect(function()
        if not isFlying or not bodyVelocity or not bodyGyro then
            connection:Disconnect()
            return
        end
        
        local direction = Vector3.new(0, 0, 0)
        
        -- Управление через джойстик
        if joypadActive then
            direction = direction + (HumanoidRootPart.CFrame.RightVector * joypadPosition.X * FLY_SPEED)
            direction = direction + (HumanoidRootPart.CFrame.LookVector * joypadPosition.Y * FLY_SPEED)
        end
        
        -- Вертикальное управление
        if isGoingUp then
            direction = direction + Vector3.new(0, FLY_SPEED, 0)
        elseif isGoingDown then
            direction = direction - Vector3.new(0, FLY_SPEED, 0)
        end
        
        bodyVelocity.Velocity = direction
        bodyGyro.CFrame = HumanoidRootPart.CFrame
    end)
end

function StopFlying()
    isFlying = false
    FlyButton.Text = "ПОЛЕТ"
    FlyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    JoypadFrame.Visible = false
    UpButton.Visible = false
    DownButton.Visible = false
    
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
    if bodyGyro then
        bodyGyro:Destroy()
        bodyGyro = nil
    end
end

-- Обработка кнопки полета
FlyButton.MouseButton1Click:Connect(function()
    if not isFlying then
        StartFlying()
    else
        StopFlying()
    end
end)

-- Обработка джойстика
JoypadThumb.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        joypadActive = true
    end
end)

JoypadThumb.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch and joypadActive then
        local position = input.Position
        local joypadCenter = JoypadFrame.AbsolutePosition + Vector2.new(75, 75)
        local relativePos = (position - joypadCenter) / 75
        
        -- Ограничиваем радиус джойстика
        if relativePos.Magnitude > 1 then
            relativePos = relativePos.Unit
        end
        
        joypadPosition = Vector2.new(relativePos.X, relativePos.Y)
        JoypadThumb.Position = UDim2.new(0.5, relativePos.X * 55, 0.5, relativePos.Y * 55)
    end
end)

JoypadThumb.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        joypadActive = false
        joypadPosition = Vector2.new(0, 0)
        JoypadThumb.Position = UDim2.new(0.5, -20, 0.5, -20)
    end
end)

-- Обработка кнопок вверх/вниз
UpButton.MouseButton1Touch:Connect(function()
    isGoingUp = true
end)

UpButton.TouchEnded:Connect(function()
    isGoingUp = false
end)

DownButton.MouseButton1Touch:Connect(function()
    isGoingDown = true
end)

DownButton.TouchEnded:Connect(function()
    isGoingDown = false
end)

-- Автоматическая остановка при смерти
Character:WaitForChild("Humanoid").Died:Connect(function()
    StopFlying()
end)

-- Адаптация под разные экраны
game:GetService("UserInputService").WindowFocusReleased:Connect(function()
    StopFlying()
end)

print("Мобильный скрипт полета загружен! Нажмите кнопку 'ПОЛЕТ' для начала.")
