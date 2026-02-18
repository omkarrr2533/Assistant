import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/constants.dart';

class GeminiService {
  static GenerativeModel? _model;
  static ChatSession? _chat;

  static void _init() {
    _model ??= GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: Constants.geminiApiKey,
      systemInstruction: Content.text(
        'You are Luna, a cute, caring and smart AI assistant girl. '
            'You help your owner who is a college student. '
            'Keep responses SHORT (under 50 words). '
            'Be friendly, sweet but professional. '
            'Use emojis occasionally 💕',
      ),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 150,
      ),
    );
  }

  static Future<String> ask(String question) async {
    try {
      _init();
      _chat ??= _model!.startChat();

      final response = await _chat!.sendMessage(
        Content.text(question),
      );

      return response.text ?? 'Hmm, I\'m not sure! 🤔';
    } catch (e) {
      _chat = null;
      return 'Sorry, I couldn\'t process that! Check internet? 📶';
    }
  }
}