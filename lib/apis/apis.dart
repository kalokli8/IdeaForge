import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;

import '../helper/global.dart';
import '../helper/error_handler.dart';
import '../helper/retry_helper.dart';

class APIs {
  //get answer from grok ai with conversation context
  static Future<String> getAnswerFromGrok(String question,
      {List<Map<String, String>>? conversationHistory}) async {
    try {
      // Validate input
      ErrorHandler.validateInput(question, 'Question');

      // Check API key
      if (apiKey.isEmpty) {
        throw const ApiException(
            'Grok API key is not configured. Please check your settings.',
            errorCode: 'NO_API_KEY');
      }

      // Use retry logic for API calls
      return await RetryHelper.retry(
        () async {
          final response = await http.post(
            Uri.parse('https://api.x.ai/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': 'grok-4-latest',
              'messages': _buildMessagesArray(question, conversationHistory),
              'max_tokens': 1000,
              'temperature': 0.7,
              'stream': false,
            }),
          );

          if (response.statusCode == 200) {
            // Ensure proper UTF-8 decoding
            final responseBody = utf8.decode(response.bodyBytes);
            final data = jsonDecode(responseBody);
            final content = data['choices'][0]['message']['content'];

            if (content == null || content.isEmpty) {
              throw const ApiException(
                  'No response received from Grok AI service.',
                  errorCode: 'EMPTY_RESPONSE');
            }

            return content;
          } else {
            // Ensure proper UTF-8 decoding for error messages too
            final errorBody = utf8.decode(response.bodyBytes);
            throw ApiException(
                'Grok API error: ${response.statusCode} - $errorBody',
                errorCode: 'API_ERROR');
          }
        },
        maxAttempts: 3,
        shouldRetry: (error) => ErrorHandler.isRetryable(error),
      );
    } catch (error) {
      return ErrorHandler.handleApiError(error, context: 'getAnswerFromGrok');
    }
  }

  //get answer from google gemini ai (keeping as backup)
  static Future<String> getAnswer(String question) async {
    try {
      // Validate input
      ErrorHandler.validateInput(question, 'Question');

      // Check API key
      if (apiKey.isEmpty) {
        throw const ApiException(
            'API key is not configured. Please check your settings.',
            errorCode: 'NO_API_KEY');
      }

      // Use retry logic for API calls
      return await RetryHelper.retry(
        () async {
          final model = GenerativeModel(
            model: 'gemini-1.5-flash-latest',
            apiKey: apiKey,
          );

          final content = [Content.text(question)];
          final res = await model.generateContent(content, safetySettings: [
            SafetySetting(
                HarmCategory.dangerousContent, HarmBlockThreshold.none),
            SafetySetting(
                HarmCategory.sexuallyExplicit, HarmBlockThreshold.none),
            SafetySetting(HarmCategory.harassment, HarmBlockThreshold.none),
            SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.none),
          ]);

          if (res.text == null || res.text!.isEmpty) {
            throw const ApiException('No response received from AI service.',
                errorCode: 'EMPTY_RESPONSE');
          }

          return res.text!;
        },
        maxAttempts: 3,
        shouldRetry: (error) => ErrorHandler.isRetryable(error),
      );
    } catch (error) {
      return ErrorHandler.handleApiError(error, context: 'getAnswer');
    }
  }

  //get answer from chat gpt
  // static Future<String> getAnswer(String question) async {
  //   try {
  //     log('api key: $apiKey');

  //     //
  //     final res =
  //         await post(Uri.parse('https://api.openai.com/v1/chat/completions'),

  //             //headers
  //             headers: {
  //               HttpHeaders.contentTypeHeader: 'application/json',
  //               HttpHeaders.authorizationHeader: 'Bearer $apiKey'
  //             },

  //             //body
  //             body: jsonEncode({
  //               "model": "gpt-3.5-turbo",
  //               "max_tokens": 2000,
  //               "temperature": 0,
  //               "messages": [
  //                 {"role": "user", "content": question},
  //               ]
  //             }));

  //     final data = jsonDecode(res.body);

  //     log('res: $data');
  //     return data['choices'][0]['message']['content'];
  //   } catch (e) {
  //     log('getAnswerGptE: $e');
  //     return 'Something went wrong (Try again in sometime)';
  //   }
  // }

  static Future<List<String>> searchAiImages(String prompt) async {
    try {
      // Validate input
      ErrorHandler.validateInput(prompt, 'Image prompt');

      // Use retry logic for API calls
      return await RetryHelper.retry(
        () async {
          final uri = Uri.parse(
              'https://lexica.art/api/v1/search?q=${Uri.encodeComponent(prompt)}');
          final res = await http.get(uri);

          if (res.statusCode != 200) {
            throw ApiException('Failed to search images',
                statusCode: res.statusCode);
          }

          // Ensure proper UTF-8 decoding
          final responseBody = utf8.decode(res.bodyBytes);
          final data = jsonDecode(responseBody);

          if (data['images'] == null || data['images'] is! List) {
            throw const ApiException(
                'Invalid response format from image search service.',
                errorCode: 'INVALID_RESPONSE');
          }

          final images = List.from(data['images'])
              .map((image) => image['src']?.toString())
              .where((src) => src != null && src.isNotEmpty)
              .cast<String>()
              .toList();

          if (images.isEmpty) {
            throw const ApiException('No images found for the given prompt.',
                errorCode: 'NO_IMAGES');
          }

          return images;
        },
        maxAttempts: 3,
        shouldRetry: (error) => ErrorHandler.isRetryable(error),
      );
    } catch (error) {
      // Return empty list for image search errors to allow graceful degradation
      return [];
    }
  }

  // Helper method to build messages array with conversation history
  static List<Map<String, String>> _buildMessagesArray(
      String currentQuestion, List<Map<String, String>>? conversationHistory) {
    List<Map<String, String>> messages = [];

    // Add conversation history if provided
    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      messages.addAll(conversationHistory);
    }

    // Add current question
    messages.add({
      'role': 'user',
      'content': currentQuestion,
    });

    return messages;
  }

  // Generate image using Grok image generation API
  static Future<String> generateImageFromGrok(String prompt) async {
    try {
      // Validate input
      ErrorHandler.validateInput(prompt, 'Image prompt');

      // Check API key
      if (apiKey.isEmpty) {
        throw const ApiException(
            'Grok API key is not configured. Please check your settings.',
            errorCode: 'NO_API_KEY');
      }

      // Use retry logic for API calls
      return await RetryHelper.retry(
        () async {
          final uri = Uri.parse('https://api.x.ai/v1/images/generations');
          final headers = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          };

          final body = jsonEncode({
            'model': 'grok-2-image-1212',
            'prompt': prompt,
          });

          final response = await http.post(uri, headers: headers, body: body);

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);

            if (data['data'] != null &&
                data['data'] is List &&
                data['data'].isNotEmpty) {
              final imageUrl = data['data'][0]['url'];
              if (imageUrl != null && imageUrl.isNotEmpty) {
                return imageUrl;
              }
            }

            throw const ApiException('No image URL found in response.',
                errorCode: 'NO_IMAGE_URL');
          } else {
            final errorBody = utf8.decode(response.bodyBytes);
            throw ApiException(
                'Grok Image API error: ${response.statusCode} - $errorBody',
                statusCode: response.statusCode);
          }
        },
        maxAttempts: 3,
        shouldRetry: (error) => ErrorHandler.isRetryable(error),
      );
    } catch (error) {
      return ErrorHandler.handleApiError(error,
          context: 'generateImageFromGrok');
    }
  }
}
