# 🎤 Voice Goal Setup Feature

## Overview
Your app now includes an AI-powered voice conversation feature that allows you to create weekly goals by speaking naturally to an AI coach.

## How It Works

### 1. **Access Voice Setup**
- On the main weekly overview screen, tap the **microphone button** (floating action button)
- This opens the Voice Goal Setup screen

### 2. **Have a Conversation**
The AI will guide you through a natural conversation:

**Step 1: State Your Goal**
- AI asks: "What would you like to accomplish this week?"
- Hold the microphone button and speak your goal
- Example: "Learn React and build a simple web app"

**Step 2: Set Your Daily Hours**
- AI asks: "How many hours per day can you dedicate to this?"
- Say a number like "two hours" or "four hours"
- The AI understands both numbers and words

**Step 3: AI Creates Your Plan**
- The AI (powered by Groq's Llama 3.3 70B) breaks down your goal into 7 daily tasks
- Each task is designed to fit within your available hours
- Tasks are progressive and build upon each other

### 3. **View Your Goal**
- After creation, you're redirected to the main page
- Your weekly goal with all 7 daily tasks is ready
- You can edit tasks, mark them complete, and track progress

## Technical Details

### AI Integration
- **Model**: Llama 3.3 70B Versatile (via Groq API)
- **Features**:
  - Natural language understanding
  - Context-aware task breakdown
  - Personalized daily task generation
  - Hour-based task allocation

### Voice Features
- **Speech-to-Text**: Real-time voice recognition
- **Text-to-Speech**: AI responds with voice
- **Hold-to-Talk**: Press and hold the microphone button to speak
- **Real-time Feedback**: See your words as you speak

### Conversation Flow
```
Initial State → Get Goal → Get Hours → Create with AI → Success
     ↓              ↓           ↓            ↓            ↓
  "Hi!"      "Great!"    "Perfect!"   "Creating..."   "Done!"
```

## Permissions Required

### Windows
- Microphone access
- Speaker access
- Developer Mode (for speech_to_text package)

To enable Developer Mode:
1. Open Settings → Update & Security → For Developers
2. Turn on Developer Mode
3. Restart the app

### Web (Chrome)
- Microphone permission (browser will prompt)
- Media device access

## Usage Tips

1. **Speak Clearly**: Talk at normal pace in a quiet environment
2. **Be Specific**: More specific goals get better task breakdowns
   - Good: "Learn Python basics and build a calculator app"
   - Less good: "Learn coding"

3. **Realistic Hours**: Set achievable daily hours (1-4 is typical)
4. **Hold Button**: Keep holding while speaking, release when done
5. **Restart Anytime**: Use the "Restart" button to start over

## Example Conversations

### Example 1: Learning Goal
```
AI: "What would you like to accomplish this week?"
You: "Learn Flutter and build a todo app"

AI: "Great! How many hours per day can you work on this?"
You: "Three hours"

AI: "Perfect! Creating your plan..."
→ Creates 7 tasks: Setup → Basics → Widgets → State → Build → Test → Polish
```

### Example 2: Work Project
```
AI: "What would you like to accomplish this week?"
You: "Complete the marketing campaign for the new product launch"

AI: "How many hours per day can you dedicate?"
You: "Five hours"

AI: "Creating your breakdown..."
→ Creates 7 tasks spanning research, content, design, review, launch
```

## Troubleshooting

### "Microphone not working"
- Check browser/system permissions
- On Windows, enable Developer Mode
- Try reloading the page (Ctrl+R)

### "AI doesn't understand my hours"
- Say just the number: "two" or "2"
- Include "hours": "three hours"
- If stuck, tap "Restart" and try again

### "No response from AI"
- Check your internet connection
- The AI needs a few seconds to process
- Look for the "Creating..." message

### "Voice stops listening too soon"
- Keep holding the button while speaking
- Speak at normal pace (not too slow)
- Release only when completely finished

## Privacy & Data

- Voice data is processed in real-time
- No audio is stored on servers
- Only text transcriptions are sent to AI
- All goals stored locally on your device
- Internet required only for AI task breakdown

## Future Enhancements

Potential additions:
- Multi-turn conversations for complex goals
- Voice editing of existing tasks
- Voice daily check-ins
- Mood tracking via voice tone analysis
- Language support (Chinese, Spanish, etc.)

---

**Enjoy conversing with your AI productivity coach! 🚀**
