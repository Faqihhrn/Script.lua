--[[
██╗   ██╗ █████╗  ██████╗██╗   ██╗██╗   ██╗███╗   ███╗
██║   ██║██╔══██╗██╔════╝██║   ██║██║   ██║████╗ ████║
██║   ██║███████║██║     ██║   ██║██║   ██║██╔████╔██║
╚██╗ ██╔╝██╔══██║██║     ██║   ██║██║   ██║██║╚██╔╝██║
╚████╔╝ ██║  ██║╚██████╗╚██████╔╝╚██████╔╝██║ ╚═╝ ██║
╚═══╝  ╚═╝  ╚═╝ ╚═════╝ ╚═════╝  ╚═════╝ ╚═╝     ╚═╝

SCRIPT: Vacuum for Brainrot - Auto Farm & Collector
GAME: Vacuum for Brainrot (Roblox)
EXECUTOR: Delta / Any Level 7+ Executor
VERSION: 2.0

]]

-- Konfigurasi (ubah sesuai kebutuhan lo)
local config = {
autoFarm = true,           -- Auto collect brainrot
autoSell = true,           -- Auto sell brainrot ke upgrade
autoUpgrade = true,        -- Auto upgrade vacuum
autoRebirth = true,        -- Auto rebirth kalo udah cukup
teleportToBrainrot = true, -- Teleport langsung ke brainrot
vacuumSpeed = 50,          -- Kecepatan vacuum (1-100)
sellThreshold = 100,       -- Jumlah brainrot sebelum auto sell
rebirthThreshold = 1000,   -- Jumlah brainrot minimal buat rebirth
farmRadius = 50,           -- Radius farming
guiEnabled = true,         -- Tampilkan GUI
webhookEnabled = false,    -- Kirim notifikasi ke Discord webhook
webhookURL = ""            -- URL Discord webhook (kalo enabled)
}

--[[

JANGAN UBAH DI BAWAH INI KECUALI LO PAHAM

]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInput = game:GetService("VirtualInput")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- Variables
local isRunning = true
local collectedCount = 0
local rebirthCount = 0
local currentBrainrot = nil
local brainrotFolder = nil
local vacuumTool = nil

-- Functions

-- Cari folder brainrot di game
local function findBrainrotFolder()
local possiblePaths = {
workspace:FindFirstChild("Brainrots"),
workspace:FindFirstChild("BrainRot"),
workspace:FindFirstChild("Drops"),
workspace:FindFirstChild("Collectibles"),
workspace:FindFirstChild("BrainrotFolder")
}

for _, path in pairs(possiblePaths) do
if path then
brainrotFolder = path
return path
end
end

-- Kalo gak ketemu, cari manual
for _, child in pairs(workspace:GetChildren()) do
if child.Name:lower():match("brain") or child.Name:lower():match("drop") or child.Name:lower():match("rot") then
brainrotFolder = child
return child
end
end

return nil

end

-- Cari vacuum tool
local function findVacuumTool()
local backpack = LocalPlayer:FindFirstChild("Backpack")
local character = LocalPlayer.Character

if backpack then
for _, tool in pairs(backpack:GetChildren()) do
if tool:IsA("Tool") and (tool.Name:lower():match("vacuum") or tool.Name:lower():match("suction")) then
vacuumTool = tool
return tool
end
end
end

if character then
for _, tool in pairs(character:GetChildren()) do
if tool:IsA("Tool") and (tool.Name:lower():match("vacuum") or tool.Name:lower():match("suction")) then
vacuumTool = tool
return tool
end
end
end

return nil

end

-- Equip vacuum tool
local function equipVacuum()
local tool = findVacuumTool()
if tool and tool.Parent ~= LocalPlayer.Character then
tool.Parent = LocalPlayer.Character
task.wait(0.5)
end
end

-- Teleport ke posisi tertentu
local function teleportTo(position)
if not RootPart then return end
RootPart.CFrame = CFrame.new(position)
task.wait(0.1)
end

-- Cari brainrot terdekat
local function getNearestBrainrot()
if not brainrotFolder then return nil end

local nearest = nil
local shortestDist = math.huge
local characterPos = RootPart.Position

for _, obj in pairs(brainrotFolder:GetChildren()) do
if obj:IsA("BasePart") or obj:IsA("Model") then
local objPos = obj:IsA("Model") and obj:GetPivot().Position or obj.Position
local dist = (characterPos - objPos).Magnitude

if dist < shortestDist and obj:FindFirstChild("Handle") or obj:FindFirstChild("TouchInterest") or obj:FindFirstChild("ClickDetector") then    
        shortestDist = dist    
        nearest = obj    
    end    
end

end

return nearest, shortestDist

end

-- Collect brainrot
local function collectBrainrot(target)
if not target then return false end

local targetPos = target:IsA("Model") and target:GetPivot().Position or target.Position

if config.teleportToBrainrot and (RootPart.Position - targetPos).Magnitude > 10 then
teleportTo(targetPos)
task.wait(0.2)
end

-- Simulate touch/interact
local humanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
if humanoidRootPart then
humanoidRootPart.CFrame = CFrame.new(targetPos)
end

-- Try to activate vacuum
if vacuumTool then
local activateRemote = vacuumTool:FindFirstChild("Activate") or vacuumTool:FindFirstChild("ActivateRemote")
if activateRemote and activateRemote:IsA("RemoteEvent") then
activateRemote:FireServer()
elseif vacuumTool:FindFirstChild("Handle") then
-- Alternative: click handle
local handle = vacuumTool:FindFirstChild("Handle")
if handle and handle:FindFirstChild("ClickDetector") then
handle.ClickDetector:Click()
end
end
end

-- Fire click on target
local clickDetector = target:FindFirstChild("ClickDetector")
if clickDetector then
clickDetector:Click()
return true
end

-- Fire proximity prompt
local proximityPrompt = target:FindFirstChild("ProximityPrompt")
if proximityPrompt then
proximityPrompt:InputHoldBegin()
task.wait(0.2)
proximityPrompt:InputHoldEnd()
return true
end

-- Simulate touch
local touchPart = target:FindFirstChild("TouchInterest") or target:FindFirstChild("Handle")
if touchPart and Humanoid then
local oldPos = RootPart.Position
RootPart.CFrame = CFrame.new(targetPos + Vector3.new(0, 2, 0))
task.wait(0.1)
RootPart.CFrame = CFrame.new(oldPos)
return true
end

return false

end

-- Auto sell function
local function autoSell()
-- Cari sell area atau NPC
local sellArea = workspace:FindFirstChild("SellArea") or workspace:FindFirstChild("Shop")
local sellNPC = workspace:FindFirstChild("Seller") or workspace:FindFirstChild("NPC")

if sellArea then
teleportTo(sellArea.Position)
task.wait(0.5)

-- Trigger sell    
local sellRemote = sellArea:FindFirstChild("Sell") or sellArea:FindFirstChild("RemoteEvent")    
if sellRemote and sellRemote:IsA("RemoteEvent") then    
    sellRemote:FireServer()    
end

elseif sellNPC then
teleportTo(sellNPC:GetPivot().Position)
task.wait(0.5)

local clickDetector = sellNPC:FindFirstChild("ClickDetector")    
if clickDetector then    
    clickDetector:Click()    
end

end

end

-- Auto upgrade function
local function autoUpgrade()
local upgradeArea = workspace:FindFirstChild("UpgradeStation") or workspace:FindFirstChild("Upgrade")

if upgradeArea then
teleportTo(upgradeArea.Position)
task.wait(0.5)

local upgradeRemote = upgradeArea:FindFirstChild("Upgrade") or upgradeArea:FindFirstChild("RemoteEvent")    
if upgradeRemote and upgradeRemote:IsA("RemoteEvent") then    
    upgradeRemote:FireServer()    
end

end

end

-- Auto rebirth function
local function autoRebirth()
local rebirthArea = workspace:FindFirstChild("RebirthArea") or workspace:FindFirstChild("Rebirth")

if rebirthArea then
teleportTo(rebirthArea.Position)
task.wait(0.5)

local rebirthRemote = rebirthArea:FindFirstChild("Rebirth") or rebirthArea:FindFirstChild("RemoteEvent")    
if rebirthRemote and rebirthRemote:IsA("RemoteEvent") then    
    rebirthRemote:FireServer()    
    rebirthCount = rebirthCount + 1    
end

end

end

-- Send Discord webhook (optional)
local function sendWebhook(message)
if not config.webhookEnabled or config.webhookURL == "" then return end

local request = syn and syn.request or http and http.request or request

if request then
request({
Url = config.webhookURL,
Method = "POST",
Headers = {["Content-Type"] = "application/json"},
Body = game:GetService("HttpService"):JSONEncode({
content = message
})
})
end

end

-- Main farming loop
local function farmLoop()
while isRunning and config.autoFarm do
if not brainrotFolder then
brainrotFolder = findBrainrotFolder()
if not brainrotFolder then
task.wait(2)
continue
end
end

local nearest, distance = getNearestBrainrot()

if nearest and distance <= config.farmRadius then    
    local success = collectBrainrot(nearest)    
    if success then    
        collectedCount = collectedCount + 1    
            
        -- Check thresholds    
        if config.autoSell and collectedCount >= config.sellThreshold then    
            autoSell()    
            collectedCount = 0    
        end    
            
        if config.autoRebirth and collectedCount >= config.rebirthThreshold then    
            autoRebirth()    
            collectedCount = 0    
        end    
            
        if config.autoUpgrade then    
            autoUpgrade()    
        end    
    end    
else    
    -- Move to random position within radius to search    
    local randomOffset = Vector3.new(    
        math.random(-config.farmRadius, config.farmRadius),    
        0,    
        math.random(-config.farmRadius, config.farmRadius)    
    )    
    teleportTo(RootPart.Position + randomOffset)    
    task.wait(0.5)    
end    
    
task.wait(0.1)

end

end

-- Create GUI
local function createGUI()
if not config.guiEnabled then return end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VacuumFarmGUI"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "🧠 VACUUM FARM v2.0"
title.TextColor3 = Color3.fromRGB(255, 200, 100)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 30)
statusLabel.Position = UDim2.new(0, 0, 0, 45)
statusLabel.Text = "Status: RUNNING"
statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 14
statusLabel.Parent = mainFrame

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, 0, 0, 60)
statsLabel.Position = UDim2.new(0, 0, 0, 80)
statsLabel.Text = "Collected: 0\nRebirths: 0"
statsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statsLabel.BackgroundTransparency = 1
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 12
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.Parent = mainFrame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.9, 0, 0, 40)
toggleBtn.Position = UDim2.new(0.05, 0, 0, 150)
toggleBtn.Text = "⏸️ STOP FARM"
toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Parent = mainFrame

local sellBtn = Instance.new("TextButton")
sellBtn.Size = UDim2.new(0.9, 0, 0, 40)
sellBtn.Position = UDim2.new(0.05, 0, 0, 200)
sellBtn.Text = "💰 SELL NOW"
sellBtn.BackgroundColor3 = Color3.fromRGB(80, 200, 80)
sellBtn.Font = Enum.Font.GothamBold
sellBtn.TextSize = 14
sellBtn.Parent = mainFrame

local upgradeBtn = Instance.new("TextButton")
upgradeBtn.Size = UDim2.new(0.9, 0, 0, 40)
upgradeBtn.Position = UDim2.new(0.05, 0, 0, 250)
upgradeBtn.Text = "⚡ UPGRADE"
upgradeBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 200)
upgradeBtn.Font = Enum.Font.GothamBold
upgradeBtn.TextSize = 14
upgradeBtn.Parent = mainFrame

local rebirthBtn = Instance.new("TextButton")
rebirthBtn.Size = UDim2.new(0.9, 0, 0, 40)
rebirthBtn.Position = UDim2.new(0.05, 0, 0, 300)
rebirthBtn.Text = "🔄 REBIRTH"
rebirthBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 200)
rebirthBtn.Font = Enum.Font.GothamBold
rebirthBtn.TextSize = 14
rebirthBtn.Parent = mainFrame

-- Update loop for stats
spawn(function()
while screenGui.Parent do
statsLabel.Text = "Collected: " .. collectedCount .. "\nRebirths: " .. rebirthCount
statusLabel.Text = isRunning and "Status: 🟢 RUNNING" or "Status: 🔴 STOPPED"
task.wait(0.5)
end
end)

-- Button functions
toggleBtn.MouseButton1Click:Connect(function()
isRunning = not isRunning
toggleBtn.Text = isRunning and "⏸️ STOP FARM" or "▶️ START FARM"
toggleBtn.BackgroundColor3 = isRunning and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(80, 200, 80)

if isRunning then    
    sendWebhook("✅ Auto farm started!")    
    spawn(farmLoop)    
else    
    sendWebhook("⏸️ Auto farm stopped!")    
end

end)

sellBtn.MouseButton1Click:Connect(function()
autoSell()
sendWebhook("💰 Manual sell triggered!")
end)

upgradeBtn.MouseButton1Click:Connect(function()
autoUpgrade()
sendWebhook("⚡ Manual upgrade triggered!")
end)

rebirthBtn.MouseButton1Click:Connect(function()
autoRebirth()
sendWebhook("🔄 Manual rebirth triggered!")
end)

-- Draggable GUI
local dragging = false
local dragStart
local startPos

mainFrame.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = true
dragStart = input.Position
startPos = mainFrame.Position
end
end)

mainFrame.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end
end)

UserInputService.InputChanged:Connect(function(input)
if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
local delta = input.Position - dragStart
mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
end)

end

-- Initialize everything
local function init()
print("🔧 Initializing Vacuum Farm Script...")

-- Find game objects
brainrotFolder = findBrainrotFolder()
vacuumTool = findVacuumTool()

if not brainrotFolder then
print("⚠️ Brainrot folder not found! Waiting for game to load...")
task.wait(5)
brainrotFolder = findBrainrotFolder()
end

if not vacuumTool then
print("⚠️ Vacuum tool not found! Waiting...")
task.wait(3)
vacuumTool = findVacuumTool()
end

equipVacuum()

-- Create GUI
createGUI()

-- Start farm loop
spawn(farmLoop)

print("✅ Script loaded! Press F5 to toggle GUI (if not showing)")
sendWebhook("🎮 Vacuum Farm Script started!")

end

-- Run script
local success, err = pcall(init)
if not success then
print("❌ Error: " .. err)
warn("Script failed! Trying alternative initialization...")
task.wait(2)
pcall(init)
end

-- Hotkey to toggle script (F6)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end

if input.KeyCode == Enum.KeyCode.F6 then
isRunning = not isRunning
print(isRunning and "▶️ Farming resumed!" or "⏸️ Farming paused!")
end

if input.KeyCode == Enum.KeyCode.F5 then
local gui = LocalPlayer.PlayerGui:FindFirstChild("VacuumFarmGUI")
if gui then
gui.Enabled = not gui.Enabled
end
end

end)

-- Infinite yield (biar script gak mati)
spawn(function()
while true do
task.wait(10)
if isRunning and config.autoFarm then
-- Keep vacuum equipped
if vacuumTool and vacuumTool.Parent ~= LocalPlayer.Character then
equipVacuum()
end
end
end
end)   
