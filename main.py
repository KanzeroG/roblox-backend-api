import os
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Any, Dict, List, Optional
from openai import OpenAI
import json

app = FastAPI()

# Enable CORS for Roblox HTTP requests
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict to your Roblox game domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize OpenAI client
openai_api_key = os.getenv("OPENAI_API_KEY")
if openai_api_key:
    client = OpenAI(api_key=openai_api_key)
else:
    client = None
    print("WARNING: OPENAI_API_KEY not set. AI features will use fallback responses.")

# ---- Models ----

class NPCConfig(BaseModel):
    DisplayName: str
    Role: str
    Personality: str
    LocationTag: Optional[str] = None
    AllowedTopics: List[str] = []

class ChatRequest(BaseModel):
    playerId: int
    npcId: str
    npcConfig: NPCConfig
    playerMessage: str
    memory: Optional[List[Dict[str, Any]]] = None  # Conversation history and memories

class ChatResponse(BaseModel):
    reply: str
    newMemory: Optional[Dict[str, Any]] = None

# ---- Helper Functions ----

def build_system_prompt(npc: NPCConfig) -> str:
    """Build the system prompt that defines the NPC's role and personality."""
    prompt = f"""You are {npc.DisplayName}, an NPC in a Roblox game.

Your Role: {npc.Role}
Your Personality: {npc.Personality}
"""
    if npc.LocationTag:
        prompt += f"Your Location: {npc.LocationTag}\n"
    if npc.AllowedTopics:
        prompt += f"Topics you can discuss: {', '.join(npc.AllowedTopics)}\n"
    
    prompt += """
IMPORTANT GUIDELINES:
- Keep responses SHORT and CONVERSATIONAL (1-3 sentences max)
- Stay in character based on your role and personality
- Be friendly and engaging
- Remember what players tell you and reference it in future conversations
- If asked about something outside your role, politely redirect or say you don't know
- Use natural, casual language appropriate for a game
- Don't break character or mention you're an AI
"""
    return prompt

def build_conversation_history(memory: Optional[List[Dict[str, Any]]]) -> List[Dict[str, str]]:
    """Convert memory objects into OpenAI chat format."""
    messages = []
    if memory:
        for mem in memory[-10:]:  # Keep last 10 exchanges for context
            if isinstance(mem, dict):
                if "playerMessage" in mem:
                    messages.append({"role": "user", "content": mem["playerMessage"]})
                if "npcReply" in mem:
                    messages.append({"role": "assistant", "content": mem["npcReply"]})
    return messages

def get_ai_response(npc: NPCConfig, player_message: str, memory: Optional[List[Dict[str, Any]]]) -> str:
    """Get AI response from OpenAI API."""
    if not client:
        # Fallback response if API key not configured
        return f"{npc.DisplayName}: [AI not configured] I heard you say: '{player_message}'. Please set OPENAI_API_KEY environment variable."
    
    try:
        system_prompt = build_system_prompt(npc)
        conversation_history = build_conversation_history(memory)
        
        messages = [
            {"role": "system", "content": system_prompt},
            *conversation_history,
            {"role": "user", "content": player_message}
        ]
        
        response = client.chat.completions.create(
            model="gpt-3.5-turbo",  # Use gpt-4 for better responses, but costs more
            messages=messages,
            max_tokens=150,  # Keep responses short
            temperature=0.8,  # More creative/engaging
        )
        
        return response.choices[0].message.content.strip()
    
    except Exception as e:
        print(f"Error calling OpenAI API: {e}")
        return f"{npc.DisplayName}: Sorry, I'm having trouble thinking right now. Can you try again?"

# ---- Routes ----

@app.get("/")
async def root():
    return {
        "status": "ok", 
        "message": "Roblox NPC backend is running.",
        "ai_enabled": client is not None
    }

@app.post("/npc-chat", response_model=ChatResponse)
async def npc_chat(req: ChatRequest):
    """Handle NPC chat requests with AI-powered responses."""
    try:
        # Get AI response
        reply = get_ai_response(req.npcConfig, req.playerMessage, req.memory)
        
        # Create memory entry for this conversation
        new_memory = {
            "playerMessage": req.playerMessage,
            "npcReply": reply,
            "npcId": req.npcId,
            "npcRole": req.npcConfig.Role,
            "timestamp": None  # Roblox client can add timestamp
        }
        
        return ChatResponse(
            reply=reply,
            newMemory=new_memory
        )
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error processing chat: {str(e)}")

@app.get("/health")
async def health():
    """Health check endpoint for Render."""
    return {"status": "healthy"}
