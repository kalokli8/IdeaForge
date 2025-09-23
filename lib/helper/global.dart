import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

//app name
const appName = 'IdeaForge';

//media query to store size of device screen
late Size mediaQuery;

// API Key from environment variables
String get apiKey {
  // Try to get from environment variables first
  final envApiKey = dotenv.env['GROK_API_KEY'];
  if (envApiKey != null && envApiKey.isNotEmpty) {
    return envApiKey;
  }

  // No fallback - force proper configuration
  throw Exception('GROK_API_KEY not found in environment variables. '
      'Please create a .env file with your API key. '
      'See ENVIRONMENT_SETUP.md for instructions.');
}

// TODO AI API Key Configuration:
//  Option 1: Grok API Key - https://console.x.ai/ (Recommended for Hong Kong)
//  Option 2: Google Gemini API Key - https://aistudio.google.com/app/apikey
//  Option 3: OpenAI API Key - https://platform.openai.com/api-keys
//  
//  To use environment variables:
//  1. Copy env.example to .env
//  2. Add your API key to the .env file
//  3. The app will automatically use the key from .env
//  
//  IMPORTANT: No fallback key is provided for security reasons.
//  You must configure your .env file properly.