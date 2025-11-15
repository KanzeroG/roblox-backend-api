-- ============================================
-- Roblox Client Integration Example
-- Place this in ServerScriptService
-- ============================================

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- IMPORTANT: Replace with your Render URL after deployment
local API_URL = "https://your-app-name.onrender.com/npc-chat"

-- Enable HTTP requests in Roblox Studio:
-- Game Settings > Security > Allow HTTP Requests

-- NPC Configuration Database
local NPC_CONFIGS = {
    ["GymTrainer"] = {
        DisplayName = "Coach Mike",
        Role = "Gym Trainer",
        Personality = "Energetic and motivational, loves helping people get fit",
        LocationTag = "Gym",
        AllowedTopics = {"fitness", "strength", "workout", "training", "exercise", "muscles"}
    },
    ["Walker"] = {
        DisplayName = "Alex",
        Role = "Casual Walker",
        Personality = "Friendly and curious about the world around them",
        LocationTag = "Park",
        AllowedTopics = {"weather", "places", "exploration", "nature", "walking"}
    },
    ["Shopkeeper"] = {
        DisplayName = "Merchant Sarah",
        Role = "Shop Owner",
        Personality = "Business-minded but friendly, always trying to make a sale",
        LocationTag = "Shop",
        AllowedTopics = {"items", "purchases", "deals", "products", "shopping"}
    }
}

-- Memory storage (in production, use DataStoreService for persistence)
local playerMemories = {}

local function getPlayerMemory(playerId, npcId)
    local key = tostring(playerId) .. "_" .. npcId
    return playerMemories[key] or {}
end

local function savePlayerMemory(playerId, npcId, memory)
    local key = tostring(playerId) .. "_" .. npcId
    if not playerMemories[key] then
        playerMemories[key] = {}
    end
    table.insert(playerMemories[key], memory)
    -- Keep only last 20 memories to manage context size
    if #playerMemories[key] > 20 then
        table.remove(playerMemories[key], 1)
    end
end

-- Main function to chat with NPC
local function chatWithNPC(player, npcId, message)
    local npcConfig = NPC_CONFIGS[npcId]
    if not npcConfig then
        warn("NPC config not found for: " .. tostring(npcId))
        return nil, "NPC not found"
    end
    
    local memory = getPlayerMemory(player.UserId, npcId)
    
    local requestData = {
        playerId = player.UserId,
        npcId = npcId,
        npcConfig = npcConfig,
        playerMessage = message,
        memory = memory
    }
    
    local success, response = pcall(function()
        return HttpService:PostAsync(
            API_URL, 
            HttpService:JSONEncode(requestData), 
            Enum.HttpContentType.ApplicationJson,
            false,  -- Async
            10      -- Timeout in seconds
        )
    end)
    
    if not success then
        warn("Failed to connect to AI service: " .. tostring(response))
        return nil, "Failed to connect to AI service"
    end
    
    local success2, responseData = pcall(function()
        return HttpService:JSONDecode(response)
    end)
    
    if not success2 then
        warn("Failed to parse response: " .. tostring(response))
        return nil, "Invalid response from server"
    end
    
    -- Save new memory
    if responseData.newMemory then
        responseData.newMemory.timestamp = os.time()
        savePlayerMemory(player.UserId, npcId, responseData.newMemory)
    end
    
    return responseData.reply, nil
end

-- Create RemoteEvent for client-server communication
local chatRemote = Instance.new("RemoteEvent")
chatRemote.Name = "NPCChat"
chatRemote.Parent = ReplicatedStorage

-- Handle chat requests from clients
chatRemote.OnServerEvent:Connect(function(player, npcId, message)
    if not player or not npcId or not message or message == "" then
        return
    end
    
    -- Rate limiting: prevent spam (optional)
    -- You can add rate limiting logic here
    
    local reply, error = chatWithNPC(player, npcId, message)
    if reply then
        chatRemote:FireClient(player, npcId, reply)
    else
        chatRemote:FireClient(player, npcId, "Sorry, I'm having trouble right now. " .. (error or ""))
    end
end)

print("NPC Chat System initialized!")

-- ============================================
-- CLIENT-SIDE SCRIPT (Place in StarterPlayer/StarterPlayerScripts)
-- ============================================

--[[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local chatRemote = ReplicatedStorage:WaitForChild("NPCChat")

-- Example: Create a simple GUI for chatting
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NPCChatGui"
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 300)
frame.Position = UDim2.new(0.5, -200, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -60)
scrollFrame.Position = UDim2.new(0, 10, 0, 10)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 5
scrollFrame.Parent = frame

local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(1, -20, 0, 30)
textBox.Position = UDim2.new(0, 10, 1, -40)
textBox.PlaceholderText = "Type message to NPC..."
textBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 14
textBox.Parent = frame

local sendButton = Instance.new("TextButton")
sendButton.Size = UDim2.new(0, 80, 0, 30)
sendButton.Position = UDim2.new(1, -90, 1, -40)
sendButton.Text = "Send"
sendButton.BackgroundColor3 = Color3.fromRGB(0, 162, 255)
sendButton.TextColor3 = Color3.fromRGB(255, 255, 255)
sendButton.Font = Enum.Font.Gotham
sendButton.TextSize = 14
sendButton.Parent = frame

local currentNPC = "GymTrainer"  -- Change based on which NPC player is talking to

local function addMessage(sender, message, isNPC)
    local messageFrame = Instance.new("Frame")
    messageFrame.Size = UDim2.new(1, -10, 0, 0)
    messageFrame.BackgroundTransparency = 1
    messageFrame.Parent = scrollFrame
    
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Size = UDim2.new(1, 0, 0, 0)
    messageLabel.BackgroundColor3 = isNPC and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(60, 60, 60)
    messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    messageLabel.Font = Enum.Font.Gotham
    messageLabel.TextSize = 12
    messageLabel.Text = sender .. ": " .. message
    messageLabel.TextWrapped = true
    messageLabel.TextXAlignment = Enum.TextXAlignment.Left
    messageLabel.Padding = UDim2.new(0, 10, 0, 5)
    messageLabel.Parent = messageFrame
    
    messageLabel.Size = UDim2.new(1, 0, 0, messageLabel.TextBounds.Y + 10)
    messageFrame.Size = UDim2.new(1, -10, 0, messageLabel.TextBounds.Y + 10)
    
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, scrollFrame.UIListLayout.AbsoluteContentSize.Y)
    scrollFrame.CanvasPosition = Vector2.new(0, scrollFrame.CanvasSize.Y.Offset)
end

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim2.new(0, 0, 0, 5)
uiListLayout.Parent = scrollFrame

sendButton.MouseButton1Click:Connect(function()
    local message = textBox.Text
    if message ~= "" then
        addMessage("You", message, false)
        chatRemote:FireServer(currentNPC, message)
        textBox.Text = ""
    end
end)

textBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendButton.MouseButton1Click:Fire()
    end
end)

chatRemote.OnClientEvent:Connect(function(npcId, reply)
    addMessage("NPC", reply, true)
end)
--]]

