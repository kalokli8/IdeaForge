# IdeaForge - AI Assistant App

![Status](https://img.shields.io/badge/Status-Active-brightgreen)
![Dart](https://img.shields.io/badge/Dart-100%25-brightgreen)
![Flutter](https://img.shields.io/badge/Flutter-Cross%20Platform-blue)
![Version](https://img.shields.io/badge/Version-1.0.2+2-blue)

A modern Flutter app featuring AI-powered chatbot and image generation capabilities using Grok API.

---

## 📱 Screenshots

### 🤖 AI Chatbot Feature

<img src="assets/gif/chat.gif" width="200" alt="AI Chatbot Demo">

### 🎨 AI Image Generation Feature

<img src="assets/gif/image.gif" width="200" alt="AI Image Generation Demo">

---

## 📱 Features

### 🤖 AI Chatbot

- **Grok-4-latest** integration for intelligent conversations
- **Conversation memory** with persistent chat history
- **Typewriter animation** for realistic bot responses
- **Auto-scroll** and dynamic UI adjustments
- **Dark/Light theme** support

### 🎨 AI Image Generator

- **Grok-2-image-1212** model for text-to-image generation
- **Image history** with persistent storage
- **Share functionality** for generated images
- **Responsive UI** for different screen sizes

### 🏗️ Technical Features

- **BLoC Architecture** for state management
- **Hive** for local data persistence
- **Comprehensive testing** unit, widget, integration tests
- **Modern Material Design** UI components
- **Lottie animations** and smooth transitions

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.4.3)
- Dart SDK
- Android Studio / VS Code
- Grok API key from [console.x.ai](https://console.x.ai/)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/kalokli8/ideaforge.git
   cd ideaforge
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Set up environment variables**

   ```bash
   cp env.example .env
   # Edit .env and add your Grok API key
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── bloc/                 # State management (BLoC)
├── constants/            # App constants and configuration
├── helper/              # Utility classes and helpers
├── model/               # Data models
├── screen/              # UI screens
├── services/            # Business logic services
├── theme/               # App theming
└── widget/              # Reusable widgets

test/
├── widget/              # Widget tests
├── unit/                # Unit tests
├── integration/         # Integration tests
└── test_helpers/        # Test utilities
```

---

## 🔧 Configuration

### Environment Setup

Create a `.env` file in the project root:

```env
# Grok API Key (Required)
GROK_API_KEY=your-grok-api-key-here
```
