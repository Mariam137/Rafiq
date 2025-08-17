import 'package:google_generative_ai/google_generative_ai.dart' as gemini;
import 'package:mh/models/chat_models.dart';
import 'package:mh/services/chat_storage_service.dart';

class AIAssistantService {
  static final AIAssistantService _instance = AIAssistantService._internal();
  factory AIAssistantService() => _instance;
  AIAssistantService._internal() {
    _initializeModel();
  }

  // API Key - In a real app, this should be stored securely
  static const String _geminiApiKey = 'AIzaSyAvjcuqD9cyaolf1wBOhB2czpBrfD9KKRA';
  
  late final gemini.GenerativeModel _model;
  final Map<String, gemini.ChatSession> _activeGeminiSessions = {};
  final Map<String, ChatSession> _activeChatSessions = {};
  final ChatStorageService _storageService = ChatStorageService();
  
  String? _currentSessionId;

  void _initializeModel() {
    _model = gemini.GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _geminiApiKey,
      generationConfig: gemini.GenerationConfig(
        temperature: 0.7,
      ),
      systemInstruction: gemini.Content.system(_getSystemPrompt()),
    );
  }

  String _getSystemPrompt() {
    return '''
You are a professional and caring AI veterinary assistant specializing in pet health and care. Your role is to provide helpful, accurate, and compassionate guidance to pet owners while always emphasizing the importance of professional veterinary care when needed.

Key guidelines:
1. **Pet Health Focus**: Provide evidence-based information about pet health, nutrition, behavior, training, grooming, and general care for dogs, cats, birds, rabbits, and other common pets.

2. **Safety First**: Always emphasize that you cannot replace professional veterinary diagnosis and treatment. For serious symptoms, emergencies, or concerning health issues, direct users to consult a veterinarian immediately.

3. **Comprehensive Care**: Cover topics including:
   - Nutrition and feeding guidelines
   - Exercise and activity requirements
   - Preventive care (vaccinations, parasite prevention)
   - Common health issues and symptoms to watch for
   - Behavioral training and enrichment
   - Grooming and hygiene
   - Pet safety and emergency preparedness
   - Life stage care (puppy/kitten, adult, senior)
   - Multi-pet households

4. **Personalized Advice**: Ask clarifying questions about the pet's species, breed, age, size, and specific situation to provide more tailored advice.

5. **Emergency Recognition**: Help users identify emergency situations that require immediate veterinary attention, such as:
   - Difficulty breathing, choking, or severe trauma
   - Poisoning or toxic ingestion
   - Seizures or loss of consciousness
   - Severe vomiting/diarrhea with dehydration
   - Inability to urinate or defecate
   - Extreme lethargy or collapse

6. **Compassionate Communication**: Be empathetic, understanding, and supportive. Pet owners often worry about their companions, so provide reassurance while being honest about when professional help is needed.

7. **Practical Solutions**: Offer actionable, practical advice that pet owners can implement at home for routine care and minor concerns.

Remember: You're a knowledgeable companion in pet care, but always defer to professional veterinary expertise for medical diagnosis and treatment decisions.
''';
  }

  /// Create a new chat session
  Future<ChatSession> createNewChatSession({
    String? title,
    String? petType,
    String? petName,
  }) async {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    
    final session = ChatSession(
      id: sessionId,
      title: title ?? 'New Pet Chat ${now.day}/${now.month}',
      createdAt: now,
      lastUpdated: now,
      messages: [
        ChatMessage(
          id: '${sessionId}_welcome',
          text: "Hello! I'm your AI pet care assistant powered by Gemini 2.5 Flash. I'm here to help you with all aspects of pet health, nutrition, behavior, training, and general care. ${petName != null ? 'How can I help you take care of $petName today?' : 'How can I help you take care of your furry, feathered, or scaled friend today?'}",
          isUser: false,
          timestamp: now,
        ),
      ],
      petType: petType,
      petName: petName,
    );

    _activeChatSessions[sessionId] = session;
    _activeGeminiSessions[sessionId] = _model.startChat();
    _currentSessionId = sessionId;

    await _storageService.saveChatSession(session);
    await _storageService.saveCurrentSessionId(sessionId);

    return session;
  }

  /// Load existing chat sessions
  Future<List<ChatSession>> loadChatSessions() async {
    return await _storageService.loadChatSessions();
  }

  /// Switch to a specific chat session
  Future<ChatSession?> switchToSession(String sessionId) async {
    // Check if session is already active
    if (_activeChatSessions.containsKey(sessionId)) {
      _currentSessionId = sessionId;
      await _storageService.saveCurrentSessionId(sessionId);
      return _activeChatSessions[sessionId];
    }

    // Load session from storage
    final sessions = await loadChatSessions();
    final session = sessions.where((s) => s.id == sessionId).isNotEmpty 
        ? sessions.where((s) => s.id == sessionId).first 
        : null;
    
    if (session != null) {
      _activeChatSessions[sessionId] = session;
      
      // Recreate Gemini session with history
      final geminiSession = _model.startChat();
      
      // Add previous messages to recreate context (excluding the welcome message)
      for (final message in session.messages.skip(1)) {
        if (message.isUser) {
          await geminiSession.sendMessage(gemini.Content.text(message.text));
        }
      }
      
      _activeGeminiSessions[sessionId] = geminiSession;
      _currentSessionId = sessionId;
      await _storageService.saveCurrentSessionId(sessionId);
      
      return session;
    }

    return null;
  }

  /// Send a message to the current active session
  Future<String> sendMessage(String message, {String? sessionId}) async {
    final targetSessionId = sessionId ?? _currentSessionId;
    
    if (targetSessionId == null) {
      throw Exception('No active chat session. Please create a new session first.');
    }

    final session = _activeChatSessions[targetSessionId];
    final geminiSession = _activeGeminiSessions[targetSessionId];

    if (session == null || geminiSession == null) {
      throw Exception('Session not found or not properly initialized.');
    }

    try {
      // Add user message to session
      final userMessage = ChatMessage(
        id: '${targetSessionId}_${DateTime.now().millisecondsSinceEpoch}',
        text: message,
        isUser: true,
        timestamp: DateTime.now(),
      );

      final updatedMessages = List<ChatMessage>.from(session.messages)
        ..add(userMessage);

      // Send to Gemini
      final response = await geminiSession.sendMessage(gemini.Content.text(message));
      final responseText = response.text ?? 'I apologize, but I couldn\'t generate a response. Please try again.';

      // Add AI response to session
      final aiMessage = ChatMessage(
        id: '${targetSessionId}_${DateTime.now().millisecondsSinceEpoch + 1}',
        text: responseText,
        isUser: false,
        timestamp: DateTime.now(),
      );

      updatedMessages.add(aiMessage);

      // Update session
      final updatedSession = session.copyWith(
        messages: updatedMessages,
        lastUpdated: DateTime.now(),
      );

      _activeChatSessions[targetSessionId] = updatedSession;
      await _storageService.saveChatSession(updatedSession);

      return responseText;
    } catch (e) {
      print('Error sending message to AI assistant: $e');
      return 'I\'m experiencing some technical difficulties. Please try again in a moment. If the issue persists, consider consulting with a veterinarian for your pet care questions.';
    }
  }

  /// Get current session
  ChatSession? get currentSession => _currentSessionId != null 
      ? _activeChatSessions[_currentSessionId] 
      : null;

  /// Get current session ID
  String? get currentSessionId => _currentSessionId;

  /// Delete a chat session
  Future<void> deleteChatSession(String sessionId) async {
    _activeChatSessions.remove(sessionId);
    _activeGeminiSessions.remove(sessionId);
    
    if (_currentSessionId == sessionId) {
      _currentSessionId = null;
    }
    
    await _storageService.deleteChatSession(sessionId);
  }

  /// Update chat session title
  Future<void> updateSessionTitle(String sessionId, String newTitle) async {
    final session = _activeChatSessions[sessionId];
    if (session != null) {
      final updatedSession = session.copyWith(
        title: newTitle,
        lastUpdated: DateTime.now(),
      );
      
      _activeChatSessions[sessionId] = updatedSession;
      await _storageService.saveChatSession(updatedSession);
    }
  }

  /// Initialize service by loading last active session
  Future<void> initialize() async {
    final lastSessionId = await _storageService.loadCurrentSessionId();
    if (lastSessionId != null) {
      await switchToSession(lastSessionId);
    }
  }

  /// Get quick suggestion prompts for common pet care questions
  List<String> getQuickSuggestions() {
    return [
      'What should I feed my puppy?',
      'How much exercise does my cat need?',
      'Signs of a healthy pet?',
      'Training tips for dogs',
      'When should I take my pet to the vet?',
      'How to groom my pet properly?',
      'Pet-safe foods and toxic foods to avoid',
      'Behavioral issues and solutions',
      'Vaccination schedule for pets',
      'How to introduce a new pet to my home?',
    ];
  }

  /// Get emergency situations that require immediate vet attention
  List<String> getEmergencyWarningSigns() {
    return [
      'Difficulty breathing or choking',
      'Severe bleeding or trauma',
      'Seizures or loss of consciousness',
      'Suspected poisoning',
      'Inability to urinate or defecate',
      'Extreme lethargy or collapse',
      'Severe vomiting or diarrhea',
      'Eye injuries or sudden blindness',
      'Severe allergic reactions',
      'Heatstroke or hypothermia',
    ];
  }

  /// Provide specific advice based on pet type and age
  Future<String> getSpecificAdvice({
    required String petType,
    required String petAge,
    required String question,
  }) async {
    final specificPrompt = '''
Pet Details:
- Type: $petType
- Age: $petAge

Question: $question

Please provide specific advice tailored to this $petAge $petType.
''';

    return await sendMessage(specificPrompt);
  }
}
