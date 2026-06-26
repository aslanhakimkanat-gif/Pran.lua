local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

-- НАСТРОЙКИ
local CORRECT_KEY = "Bomb"      -- Ключ для активации
local FLY_SPEED = 120           -- Скорость взлета
local MAX_HEIGHT = 350          -- Высота взрыва

-- СОЗДАНИЕ ИНТЕРФЕЙСА (GUI)
local ScreenGui = Instance.new("ScreenGui")
-- Используем CoreGui, чтобы интерфейс не удалялся после смерти
ScreenGui.Parent = CoreGui 
ScreenGui.Name = "KeySystemUI"

local Frame = Instance.new("Frame")
Frame.Size = UUDim2.new(0, 300, 0, 150)
Frame.Position = UDim2.new(0.5, -150, 0.4, -75)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true -- Окно можно перетаскивать мышкой
Frame.Parent = ScreenGui

-- Скругление углов
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "ENTER SYSTEM KEY"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.SourceSansBold
Title.BackgroundTransparency = 1
Title.Parent = Frame

-- Поле ввода ключа
local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0, 240, 0, 40)
TextBox.Position = UDim2.new(0.5, -120, 0.4, 0)
TextBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
TextBox.Text = ""
TextBox.PlaceholderText = "Type key here..."
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.TextSize = 16
TextBox.Font = Enum.Font.SourceSans
TextBox.Parent = Frame

local TextBoxCorner = Instance.new("UICorner")
TextBoxCorner.CornerRadius = UDim.new(0, 5)
TextBoxCorner.Parent = TextBox

-- Кнопка проверки
local SubmitBtn = Instance.new("TextButton")
SubmitBtn.Size = UDim2.new(0, 100, 0, 35)
SubmitBtn.Position = UDim2.new(0.5, -50, 0.75, 0)
SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 70)
SubmitBtn.Text = "Check"
SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SubmitBtn.TextSize = 16
SubmitBtn.Font = Enum.Font.SourceSansBold
SubmitBtn.Parent = Frame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 5)
BtnCorner.Parent = SubmitBtn

-- ФУНКЦИЯ ПОЛЕТА И ВЗРЫВА
local function startRocket()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if torso and humanoid then
        ScreenGui:Destroy() -- Удаляем меню, так как ключ подошел
        humanoid.PlatformStand = true

        -- Сила взлета вверх
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(0, 9e9, 0)
        bv.Velocity = Vector3.new(0, FLY_SPEED, 0)
        bv.Parent = torso

        -- Стабилизация
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.CFrame = torso.CFrame
        bg.Parent = torso

        -- Слежка за высотой
        local connection
        connection = game:GetService("RunService").Heartbeat:Connect(function()
            if not torso or not torso.Parent or not humanoid or humanoid.Health <= 0 then
                bv:Destroy()
                bg:Destroy()
                connection:Disconnect()
                return
            end

            if torso.Position.Y >= MAX_HEIGHT then
                connection:Disconnect()
                
                -- Создаем бум
                local explosion = Instance.new("Explosion")
                explosion.BlastRadius = 15
                explosion.BlastPressure = 9e5
                explosion.Position = torso.Position
                explosion.Parent = workspace
                
                humanoid.Health = 0 -- Смерть
                
                bv:Destroy()
                bg:Destroy()
            end
        end)
    end
end

-- ЛОГИКА КНОПКИ
SubmitBtn.MouseButton1Click:Connect(function()
    if TextBox.Text == CORRECT_KEY then
        -- Правильный ключ
        SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        SubmitBtn.Text = "SUCCESS"
        wait(0.5)
        startRocket()
    else
        -- Неправильный ключ
        SubmitBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        SubmitBtn.Text = "FAILED"
        TextBox.Text = ""
        
        -- Возвращаем кнопку в исходный вид через 1.5 секунды
        task.delay(1.5, function()
            if SubmitBtn and SubmitBtn.Parent then
                SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 70)
                SubmitBtn.Text = "Check"
            end
        end)
    end
end)
