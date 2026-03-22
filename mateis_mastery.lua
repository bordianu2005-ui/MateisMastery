--// Mateis Mastery
print("Mateis Mastery Loaded ✅")

pcall(function()
    game.StarterGui:SetCore("SendNotification", {
        Title = "Mateis Mastery",
        Text = "Loaded successfully!",
        Duration = 5
    })
end)

-- Prevent duplicate UI
pcall(function()
    game.Players.LocalPlayer.PlayerGui:FindFirstChild("MateisMastery"):Destroy()
end)

--// SERVICES
local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

--// REMOTE FINDER
local function findRemote(name)
    for _, v in pairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") and string.lower(v.Name):find(name) then
            return v
        end
    end
end

local ShakeRemote = findRemote("shake")
local ReelRemote = findRemote("reel")
local CatchRemote = findRemote("catch")
local CastRemote = findRemote("cast")
local SellRemote = findRemote("sell")

--// GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MateisMastery"
ScreenGui.Parent = player.PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 450, 0, 320)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
MainFrame.Parent = ScreenGui

-- Rounded UI
local function round(obj)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,6)
    c.Parent = obj
end

round(MainFrame)

-- Dragging
local dragging, dragInput, dragStart, startPos

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Tabs
local FarmingTabButton = Instance.new("TextButton", MainFrame)
FarmingTabButton.Size = UDim2.new(0,100,0,30)
FarmingTabButton.Text = "Farming"

local TeleportTabButton = Instance.new("TextButton", MainFrame)
TeleportTabButton.Size = UDim2.new(0,100,0,30)
TeleportTabButton.Position = UDim2.new(0,100,0,0)
TeleportTabButton.Text = "Teleports"

local EventTabButton = Instance.new("TextButton", MainFrame)
EventTabButton.Size = UDim2.new(0,100,0,30)
EventTabButton.Position = UDim2.new(0,200,0,0)
EventTabButton.Text = "Events"

round(FarmingTabButton)
round(TeleportTabButton)
round(EventTabButton)

-- Frames
local function createFrame()
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,1,-30)
    f.Position = UDim2.new(0,0,0,30)
    f.BackgroundColor3 = Color3.fromRGB(40,40,40)
    f.Visible = false
    f.Parent = MainFrame
    round(f)
    return f
end

local FarmingFrame = createFrame()
local TeleportFrame = createFrame()
local EventFrame = createFrame()
FarmingFrame.Visible = true

-- Tab switching
FarmingTabButton.MouseButton1Click:Connect(function()
    FarmingFrame.Visible = true
    TeleportFrame.Visible = false
    EventFrame.Visible = false
end)

TeleportTabButton.MouseButton1Click:Connect(function()
    FarmingFrame.Visible = false
    TeleportFrame.Visible = true
    EventFrame.Visible = false
end)

EventTabButton.MouseButton1Click:Connect(function()
    FarmingFrame.Visible = false
    TeleportFrame.Visible = false
    EventFrame.Visible = true
end)

-- Button helper
local function createButton(parent, text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0,180,0,35)
    b.Position = UDim2.new(0,10,0,y)
    b.Text = text .. ": OFF"
    b.BackgroundColor3 = Color3.fromRGB(60,60,60)
    b.TextColor3 = Color3.new(1,1,1)
    b.Parent = parent
    round(b)
    return b
end

local function updateButton(btn, state, name)
    btn.Text = name .. ": " .. (state and "ON" or "OFF")
end

-- States
local scriptEnabled = true
local autoEquip, autoShake, autoReel, instantCatch, autoSell, autoEvent = false,false,false,false,false,false

-- Farming
local equipBtn = createButton(FarmingFrame,"Auto Equip Rod",10)
local shakeBtn = createButton(FarmingFrame,"Auto Shake",50)
local reelBtn = createButton(FarmingFrame,"Auto Reel",90)
local catchBtn = createButton(FarmingFrame,"Instant Catch",130)
local sellBtn = createButton(FarmingFrame,"Auto Sell",170)
local masterBtn = createButton(FarmingFrame,"Script",210)

equipBtn.MouseButton1Click:Connect(function()
    autoEquip = not autoEquip
    updateButton(equipBtn, autoEquip, "Auto Equip Rod")
end)

shakeBtn.MouseButton1Click:Connect(function()
    autoShake = not autoShake
    updateButton(shakeBtn, autoShake, "Auto Shake")
end)

reelBtn.MouseButton1Click:Connect(function()
    autoReel = not autoReel
    updateButton(reelBtn, autoReel, "Auto Reel")
end)

catchBtn.MouseButton1Click:Connect(function()
    instantCatch = not instantCatch
    updateButton(catchBtn, instantCatch, "Instant Catch")
end)

sellBtn.MouseButton1Click:Connect(function()
    autoSell = not autoSell
    updateButton(sellBtn, autoSell, "Auto Sell")
end)

masterBtn.MouseButton1Click:Connect(function()
    scriptEnabled = not scriptEnabled
    updateButton(masterBtn, scriptEnabled, "Script")
end)

-- Teleports
local selectedLocation = nil
local locations = {
    ["Beach"] = Vector3.new(0,5,0),
    ["Dock"] = Vector3.new(100,5,50),
    ["Ocean"] = Vector3.new(-200,5,300)
}

local y = 10
for name,pos in pairs(locations) do
    local b = Instance.new("TextButton",TeleportFrame)
    b.Size = UDim2.new(0,180,0,30)
    b.Position = UDim2.new(0,10,0,y)
    b.Text = name
    round(b)

    b.MouseButton1Click:Connect(function()
        selectedLocation = pos
    end)

    y += 35
end

local tpBtn = Instance.new("TextButton",TeleportFrame)
tpBtn.Size = UDim2.new(0,180,0,35)
tpBtn.Position = UDim2.new(0,10,0,y+10)
tpBtn.Text = "Teleport"
round(tpBtn)

tpBtn.MouseButton1Click:Connect(function()
    if selectedLocation then
        local char = player.Character or player.CharacterAdded:Wait()
        if char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = CFrame.new(selectedLocation)
        end
    end
end)

-- Events
local selectedTarget = nil
local targets = {"Shamrock","Scylla","Megalodon","Kraken"}

local y2 = 10
for _,name in pairs(targets) do
    local b = Instance.new("TextButton",EventFrame)
    b.Size = UDim2.new(0,180,0,30)
    b.Position = UDim2.new(0,10,0,y2)
    b.Text = name
    round(b)

    b.MouseButton1Click:Connect(function()
        selectedTarget = name
    end)

    y2 += 35
end

local eventBtn = Instance.new("TextButton",EventFrame)
eventBtn.Size = UDim2.new(0,180,0,35)
eventBtn.Position = UDim2.new(0,10,0,y2+10)
eventBtn.Text = "Auto Event: OFF"
round(eventBtn)

eventBtn.MouseButton1Click:Connect(function()
    autoEvent = not autoEvent
    updateButton(eventBtn, autoEvent, "Auto Event")
end)

-- Loops
task.spawn(function()
    while true do
        task.wait(0.1)

        if scriptEnabled then
            if autoShake and ShakeRemote then ShakeRemote:FireServer() end
            if autoReel and ReelRemote then ReelRemote:FireServer(100) end
            if instantCatch and CatchRemote then CatchRemote:FireServer() end
            if autoSell and SellRemote then SellRemote:FireServer() end
            if CastRemote then CastRemote:FireServer(100,1) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)

        if scriptEnabled and autoEquip then
            local char = player.Character or player.CharacterAdded:Wait()
            if not char:FindFirstChildOfClass("Tool") then
                for _,tool in pairs(player.Backpack:GetChildren()) do
                    if tool:IsA("Tool") then
                        tool.Parent = char
                        break
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)

        if scriptEnabled and autoEvent and selectedTarget then
            for _,v in pairs(workspace:GetDescendants()) do
                if string.find(string.lower(v.Name), string.lower(selectedTarget)) then
                    local char = player.Character or player.CharacterAdded:Wait()
                    if char:FindFirstChild("HumanoidRootPart") then
                        char.HumanoidRootPart.CFrame = v:GetPivot()
                    end
                end
            end
        end
    end
end)

-- Keybinds
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end

    if input.KeyCode == Enum.KeyCode.End then
        scriptEnabled = false
        autoEquip = false
        autoShake = false
        autoReel = false
        instantCatch = false
        autoSell = false
        autoEvent = false

        print("Mateis Mastery Disabled")
    end
end)
