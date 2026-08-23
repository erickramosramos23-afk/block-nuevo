-- BLOCK SPIN FARM SYSTEM (Roblox Studio)
local Players = game:GetService("Players")
local SETTINGS = {PlantInterval=1, HarvestInterval=1}

local function setupPlayer(player)
    player:SetAttribute("AutoPlant", false)
    player:SetAttribute("ContinuousPlant", false)
    player:SetAttribute("AutoHarvest", false)
    player:SetAttribute("AntiKill", false)

    task.spawn(function()
        while player.Parent do
            if player:GetAttribute("AutoPlant") or player:GetAttribute("ContinuousPlant") then
                print(player.Name .. " -> Auto Plant")
            end
            task.wait(SETTINGS.PlantInterval)
        end
    end)

    task.spawn(function()
        while player.Parent do
            if player:GetAttribute("AutoHarvest") then
                print(player.Name .. " -> Auto Harvest")
            end
            task.wait(SETTINGS.HarvestInterval)
        end
    end)
end

local function setupAntiKill(player)
    local function protect(character)
        local humanoid = character:WaitForChild("Humanoid")
        humanoid.HealthChanged:Connect(function(health)
            if player:GetAttribute("AntiKill") and health <= 0 then
                humanoid.Health = 1
            end
        end)
    end
    player.CharacterAdded:Connect(protect)
    if player.Character then protect(player.Character) end
end

local function createGUI(player)
    local gui = Instance.new("ScreenGui")
    gui.Name = "BlockSpinFarmGUI"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(300, 300)
    frame.Position = UDim2.new(0.5, -150, 0.5, -150)
    frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,0,0,45)
    title.BackgroundTransparency = 1
    title.Text = "BLOCK SPIN FARM"
    title.TextColor3 = Color3.new(1,1,1)
    title.TextScaled = true
    title.Parent = frame

    local function makeButton(text,y,attribute)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1,-20,0,45)
        b.Position = UDim2.fromOffset(10,y)
        b.BackgroundColor3 = Color3.fromRGB(45,45,45)
        b.TextColor3 = Color3.new(1,1,1)
        b.TextScaled = true
        b.Text = text .. ": OFF"
        b.Parent = frame
        b.MouseButton1Click:Connect(function()
            local value = not player:GetAttribute(attribute)
            player:SetAttribute(attribute,value)
            b.Text = text .. (value and ": ON" or ": OFF")
            b.BackgroundColor3 = value and Color3.fromRGB(40,150,70) or Color3.fromRGB(45,45,45)
        end)
    end

    makeButton("AUTO PLANT",55,"AutoPlant")
    makeButton("CONTINUOUS PLANT",105,"ContinuousPlant")
    makeButton("AUTO HARVEST",155,"AutoHarvest")
    makeButton("ANTI KILL",205,"AntiKill")
end

local pot = workspace:FindFirstChild("Pot")
if pot then
    local prompt = pot:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
    prompt.Parent = pot
    prompt.ActionText = "Interact"
    prompt.ObjectText = "Pot"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 10
    prompt.Triggered:Connect(function(player)
        print(player.Name .. " interacted with Pot")
    end)
end

local function init(player)
    setupPlayer(player)
    setupAntiKill(player)
    createGUI(player)
end

Players.PlayerAdded:Connect(init)
for _,player in ipairs(Players:GetPlayers()) do init(player) end
