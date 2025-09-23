# Environment Setup for IdeaForge

This guide explains how to set up environment variables for the IdeaForge app.

## 🔐 API Key Configuration

### Step 1: Create Environment File

1. Copy the example environment file:

   ```bash
   cp env.example .env
   ```

2. Open the `.env` file and add your API keys:
   ```env
   # Grok API Key (Recommended for Hong Kong)
   GROK_API_KEY=your-actual-grok-api-key-here
   ```

### Step 2: Get Your API Keys

#### Grok API (Recommended)

- Visit: https://console.x.ai/
- Sign up/Login to your account
- Generate a new API key
- Copy the key to your `.env` file

#### Alternative APIs

- **Google Gemini**: https://aistudio.google.com/app/apikey
- **OpenAI**: https://platform.openai.com/api-keys

### Step 3: Security Notes

✅ **DO:**

- Keep your `.env` file private
- Never commit `.env` to version control
- Use different keys for development/production

❌ **DON'T:**

- Share your API keys publicly
- Commit `.env` files to Git
- Use production keys in development

## 🚀 Running the App

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Run the app:
   ```bash
   flutter run
   ```

## 🔧 Troubleshooting

### API Key Not Working

- Verify your API key is correct in `.env`
- Check that the `.env` file is in the project root
- Ensure the key has proper permissions

### Environment Variables Not Loading

- Make sure `.env` file exists in project root
- Check that `flutter_dotenv` is added to `pubspec.yaml`
- Verify the file is not in `.gitignore` (it should be)

## 📁 File Structure

```
project/
├── .env                 # Your API keys (gitignored)
├── env.example          # Template for .env
├── .gitignore           # Includes .env
└── lib/
    └── helper/
        └── global.dart  # Loads API keys from .env
```

## 🔄 Fallback Behavior

If no `.env` file is found or the API key is missing, the app will use a fallback hardcoded key for development purposes. This ensures the app can still run during development.

