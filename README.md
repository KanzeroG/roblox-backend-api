# Roblox Advanced AI NPC Backend

A FastAPI backend service that powers intelligent NPCs in Roblox games using OpenAI's GPT models.

## Features

- 🤖 **AI-Powered Conversations**: NPCs use GPT-3.5-turbo for natural, contextual responses
- 🧠 **Memory System**: NPCs remember past conversations with players
- 🎭 **Role-Based Personalities**: Each NPC has a unique role, personality, and knowledge
- 💬 **Context-Aware**: NPCs understand their location, allowed topics, and player history

## Setup

### 1. Get OpenAI API Key

1. Go to [OpenAI Platform](https://platform.openai.com/)
2. Sign up or log in
3. Navigate to API Keys section
4. Create a new API key
5. Copy the key (you'll need it for deployment)

### 2. Local Development

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variable
export OPENAI_API_KEY=your_key_here  # Linux/Mac
# OR
set OPENAI_API_KEY=your_key_here     # Windows PowerShell

# Run the server
uvicorn main:app --reload
```

The API will be available at `http://localhost:8000`

### 3. Deploy to Render (Free Tier)

1. **Create Render Account**
   - Go to [render.com](https://render.com)
   - Sign up (free tier available)

2. **Create New Web Service**
   - Click "New +" → "Web Service"
   - Connect your GitHub repository (or use Render's Git)
   - Select the `roblox-npc-backend` directory

3. **Configure Settings**
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn main:app --host 0.0.0.0 --port $PORT`
   - **Environment**: Python 3

4. **Add Environment Variable**
   - Go to "Environment" tab
   - Add: `OPENAI_API_KEY` = `your_openai_api_key_here`

5. **Deploy**
   - Click "Create Web Service"
   - Wait for deployment (first time takes ~5 minutes)
   - Copy your service URL (e.g., `https://roblox-npc-backend.onrender.com`)

## API Endpoints

### `POST /npc-chat`

Send a chat message to an NPC and get an AI-powered response.

**Request Body:**
```json
{
  "playerId": 123456789,
  "npcId": "gym_trainer_01",
  "npcConfig": {
    "DisplayName": "Coach Mike",
    "Role": "Gym Trainer",
    "Personality": "Energetic and motivational",
    "LocationTag": "Gym",
    "AllowedTopics": ["fitness", "strength", "workout"]
  },
  "playerMessage": "How do I get stronger?",
  "memory": [
    {
      "playerMessage": "Hello",
      "npcReply": "Hey there! Ready to train?",
      "timestamp": 1234567890
    }
  ]
}
```

**Response:**
```json
{
  "reply": "Coach Mike: To get stronger, focus on progressive overload! Start with basic exercises like push-ups and squats, then gradually increase the weight or reps. Want me to show you a routine?",
  "newMemory": {
    "playerMessage": "How do I get stronger?",
    "npcReply": "Coach Mike: To get stronger...",
    "npcId": "gym_trainer_01",
    "npcRole": "Gym Trainer"
  }
}
```

### `GET /`

Health check endpoint.

### `GET /health`

Health check for Render monitoring.

## Roblox Client Integration

Here's an example Roblox script to integrate with this backend:

```lua
-- NPC Chat Module (ServerScriptService)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local API_URL = "https://your-render-url.onrender.com/npc-chat"  -- Replace with your Render URL

-- NPC Configuration
local NPC_CONFIGS = {
    ["GymTrainer"] = {
        DisplayName = "Coach Mike",
        Role = "Gym Trainer",
        Personality = "Energetic and motivational",
        LocationTag = "Gym",
        AllowedTopics = {"fitness", "strength", "workout", "training"}
    },
    ["Walker"] = {
        DisplayName = "Alex",
        Role = "Casual Walker",
        Personality = "Friendly and curious",
        LocationTag = "Park",
        AllowedTopics = {"weather", "places", "exploration"}
    }
}

-- Store player memories (in production, use DataStore)
local playerMemories = {}

local function getPlayerMemory(playerId, npcId)
    local key = playerId .. "_" .. npcId
    return playerMemories[key] or {}
end

local function savePlayerMemory(playerId, npcId, memory)
    local key = playerId .. "_" .. npcId
    if not playerMemories[key] then
        playerMemories[key] = {}
    end
    table.insert(playerMemories[key], memory)
    -- Keep only last 20 memories
    if #playerMemories[key] > 20 then
        table.remove(playerMemories[key], 1)
    end
end

local function chatWithNPC(player, npcId, message)
    local npcConfig = NPC_CONFIGS[npcId]
    if not npcConfig then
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
        return HttpService:PostAsync(API_URL, HttpService:JSONEncode(requestData), Enum.HttpContentType.ApplicationJson)
    end)
    
    if not success then
        return nil, "Failed to connect to AI service"
    end
    
    local responseData = HttpService:JSONDecode(response)
    
    -- Save new memory
    if responseData.newMemory then
        responseData.newMemory.timestamp = os.time()
        savePlayerMemory(player.UserId, npcId, responseData.newMemory)
    end
    
    return responseData.reply, nil
end

-- Example: RemoteEvent handler
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local chatRemote = Instance.new("RemoteEvent")
chatRemote.Name = "NPCChat"
chatRemote.Parent = ReplicatedStorage

chatRemote.OnServerEvent:Connect(function(player, npcId, message)
    local reply, error = chatWithNPC(player, npcId, message)
    if reply then
        chatRemote:FireClient(player, npcId, reply)
    else
        chatRemote:FireClient(player, npcId, "Sorry, I'm having trouble right now. " .. (error or ""))
    end
end)
```

**Client-side script (StarterPlayer/StarterPlayerScripts):**
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local chatRemote = ReplicatedStorage:WaitForChild("NPCChat")

-- Example: When player clicks on NPC or types in chat
local function sendMessageToNPC(npcId, message)
    chatRemote:FireServer(npcId, message)
end

chatRemote.OnClientEvent:Connect(function(npcId, reply)
    -- Display NPC response (you can customize this)
    print(npcId .. " says: " .. reply)
    -- Or show in a GUI, chat bubble, etc.
end)

-- Example usage
sendMessageToNPC("GymTrainer", "How do I get stronger?")
```

## Cost Considerations

- **OpenAI GPT-3.5-turbo**: ~$0.0015 per 1K tokens (very affordable)
- **Render Free Tier**: 
  - 750 hours/month free
  - Spins down after 15 min inactivity (takes ~30s to wake up)
  - Perfect for development/testing
- **For Production**: Consider Render's $7/month plan for always-on service

## Tips for Better NPCs

1. **Define Clear Roles**: Each NPC should have a specific purpose (shopkeeper, trainer, guide, etc.)
2. **Personality Matters**: Add unique personality traits to make NPCs memorable
3. **Location Context**: Use LocationTag to give NPCs knowledge about their area
4. **Memory Management**: Keep memory arrays reasonable (10-20 recent exchanges)
5. **Rate Limiting**: Consider adding rate limiting to prevent API abuse

## Alternative AI Models

If you want to explore other options:

- **Anthropic Claude**: Similar quality, different pricing
- **Hugging Face Inference API**: Free tier available, but less reliable
- **Local Models**: Run models on your own server (requires GPU)

## Support

For issues or questions, check:
- [FastAPI Docs](https://fastapi.tiangolo.com/)
- [OpenAI API Docs](https://platform.openai.com/docs)
- [Render Docs](https://render.com/docs)

