# Quick Setup Guide

## 🚀 Getting Started in 5 Minutes

### Step 1: Get OpenAI API Key (Free Credits Available!)
1. Go to https://platform.openai.com/signup
2. Sign up (you get $5 free credits to start)
3. Go to API Keys: https://platform.openai.com/api-keys
4. Click "Create new secret key"
5. Copy the key (starts with `sk-...`)

### Step 2: Push to GitHub

**Option A: Using GitHub Desktop (Easiest - No Command Line)**

1. **Install GitHub Desktop** (if you don't have it):
   - Download from: https://desktop.github.com/
   - Install and sign in with your GitHub account

2. **Create a New Repository on GitHub**:
   - Go to https://github.com/new
   - Repository name: `roblox-npc-backend` (or any name)
   - Choose Public or Private
   - **Don't** initialize with README (we already have files)
   - Click "Create repository"

3. **Push Your Code**:
   - Open GitHub Desktop
   - Click "File" → "Add Local Repository"
   - Browse to: `C:\Users\ASUS\OneDrive\Documents\roblox-advancedai\roblox-npc-backend`
   - Click "Publish repository"
   - Select your GitHub account
   - Click "Publish repository" button
   - Done! Your code is now on GitHub

**Option B: Using Command Line (Git)**

1. **Install Git** (if you don't have it):
   - Download from: https://git-scm.com/download/win
   - Install with default settings

2. **Create a New Repository on GitHub**:
   - Go to https://github.com/new
   - Repository name: `roblox-npc-backend` (or any name)
   - Choose Public or Private
   - **Don't** initialize with README
   - Click "Create repository"
   - Copy the repository URL (e.g., `https://github.com/yourusername/roblox-npc-backend.git`)

3. **Open PowerShell** in your project folder:
   ```powershell
   cd C:\Users\ASUS\OneDrive\Documents\roblox-advancedai\roblox-npc-backend
   ```

4. **Initialize Git and Push**:
   ```powershell
   # Initialize git (if not already done)
   git init
   
   # Add all files
   git add .
   
   # Create first commit
   git commit -m "Initial commit: Roblox NPC backend with AI"
   
   # Add your GitHub repository as remote
   git remote add origin https://github.com/yourusername/roblox-npc-backend.git
   
   # Rename branch to main (if needed)
   git branch -M main
   
   # Push to GitHub
   git push -u origin main
   ```

5. **If you get authentication errors**:
   - GitHub no longer accepts passwords for HTTPS
   - Use a **Personal Access Token** instead:
     - Go to: https://github.com/settings/tokens
     - Click "Generate new token (classic)"
     - Name it: "Render Deployment"
     - Check `repo` scope
     - Click "Generate token"
     - Copy the token
     - When Git asks for password, paste the token instead

**Option C: Using GitHub Web Interface**

1. Go to https://github.com/new
2. Create repository: `roblox-npc-backend`
3. After creating, click "uploading an existing file"
4. Drag and drop all files from `roblox-npc-backend` folder
5. Click "Commit changes"

### Step 3: Deploy to Render (Free!)

1. **Create Render Account**:
   - Go to https://render.com
   - Sign up with GitHub (free tier available)

2. **Create Web Service**:
   - Click "New +" → "Web Service"
   - Connect your repository
   - Select `roblox-npc-backend` folder
   - Settings:
     - **Name**: `roblox-npc-backend` (or any name)
     - **Environment**: `Python 3`
     - **Build Command**: `pip install -r requirements.txt`
     - **Start Command**: `uvicorn main:app --host 0.0.0.0 --port $PORT`
     - **Plan**: `Free`

3. **Add Environment Variable**:
   - Go to "Environment" tab
   - Click "Add Environment Variable"
   - Key: `OPENAI_API_KEY`
     - Value: `your-api-key-here` (paste from Step 1)

4. **Deploy**:
   - Click "Create Web Service"
   - Wait ~5 minutes for first deployment
   - Copy your URL (e.g., `https://roblox-npc-backend.onrender.com`)

### Step 4: Test Your API

Open your browser and go to:
```
https://your-app-name.onrender.com/
```

You should see:
```json
{
  "status": "ok",
  "message": "Roblox NPC backend is running.",
  "ai_enabled": true
}
```

### Step 5: Integrate with Roblox

1. Open your Roblox game in Roblox Studio
2. Enable HTTP Requests:
   - Game Settings → Security → ✅ Allow HTTP Requests
3. Copy the server script from `roblox-client-example.lua`
4. Update the `API_URL` variable with your Render URL
5. Test it!

## 💰 Cost Breakdown

### Free Tier (Perfect for Testing):
- **Render**: 750 hours/month free (spins down after 15 min inactivity)
- **OpenAI**: $5 free credits = ~3,000+ conversations

### Paid (For Active Games):
- **Render**: $7/month (always-on, no spin-down)
- **OpenAI GPT-3.5**: ~$0.0015 per conversation = $1.50 per 1,000 chats

## 🎮 NPC Examples

### Gym Trainer NPC
```lua
local npcConfig = {
    DisplayName = "Coach Mike",
    Role = "Gym Trainer",
    Personality = "Energetic and motivational",
    LocationTag = "Gym",
    AllowedTopics = {"fitness", "strength", "workout"}
}
```

### Shopkeeper NPC
```lua
local npcConfig = {
    DisplayName = "Merchant Sarah",
    Role = "Shop Owner",
    Personality = "Business-minded but friendly",
    LocationTag = "Shop",
    AllowedTopics = {"items", "purchases", "deals"}
}
```

### Walker NPC
```lua
local npcConfig = {
    DisplayName = "Alex",
    Role = "Casual Walker",
    Personality = "Friendly and curious",
    LocationTag = "Park",
    AllowedTopics = {"weather", "places", "exploration"}
}
```

## 🔧 Troubleshooting

### "AI not configured" error
- Check that `OPENAI_API_KEY` is set in Render dashboard
- Make sure the key starts with `sk-`

### Render service won't start
- Check build logs in Render dashboard
- Make sure `requirements.txt` is correct
- Verify Python version (should be 3.8+)

### Roblox can't connect
- Make sure HTTP Requests are enabled in Game Settings
- Check that your Render URL is correct
- Render free tier spins down after 15 min - first request takes ~30s

### NPC responses are too long
- Adjust `max_tokens` in `main.py` (line 105)
- Current: 150 tokens (~100 words)

## 📚 Next Steps

1. **Add More NPCs**: Create unique personalities and roles
2. **Persistent Memory**: Use DataStoreService to save conversations
3. **NPC Movement**: Add pathfinding for NPCs to walk around
4. **Visual Chat**: Create custom GUI for conversations
5. **Rate Limiting**: Prevent API abuse

## 🆘 Need Help?

- Check the main README.md for detailed docs
- OpenAI API Docs: https://platform.openai.com/docs
- Render Docs: https://render.com/docs
- FastAPI Docs: https://fastapi.tiangolo.com/

