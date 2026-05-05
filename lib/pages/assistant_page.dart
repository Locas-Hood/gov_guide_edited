import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class AssistantPage extends StatefulWidget {
  final String lang;
  final bool isDark;

  const AssistantPage({super.key, required this.lang, required this.isDark});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class Message {
  final String text;
  final bool isUser;

  Message({required this.text, required this.isUser});
}

class ChatSession {
  final String sessionId;
  final List<Message> messages;
  String dataJson = '';
  String servicesJson = '';
  DateTime createdAt;

  ChatSession({
    required this.sessionId,
    List<Message>? messages,
    required this.createdAt,
  }) : messages = messages ?? [];

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'createdAt': createdAt.toIso8601String(),
    'messages': messages
        .map((msg) => {'text': msg.text, 'isUser': msg.isUser})
        .toList(),
  };
}

class _AssistantPageState extends State<AssistantPage> {
  final TextEditingController _controller = TextEditingController();
  late ChatSession _currentSession;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  static const String _apiKey = 'AIzaSyAZpwbfVz2Mtm49fcug6rKs5gaO_9Er-6g';

  @override
  void initState() {
    super.initState();
    _initializeSession();
  }

  Future<void> _initializeSession() async {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentSession = ChatSession(
      sessionId: sessionId,
      createdAt: DateTime.now(),
    );
    await _loadJsonData();
  }

  Future<Directory> _getSessionDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final sessionDir = Directory('${directory.path}/chat_sessions');
    if (!await sessionDir.exists()) {
      await sessionDir.create(recursive: true);
    }
    return sessionDir;
  }

  Future<void> _saveSession() async {
    try {
      final dir = await _getSessionDirectory();
      final file = File(
        '${dir.path}/session_${_currentSession.sessionId}.json',
      );
      final jsonData = jsonEncode(_currentSession.toJson());
      await file.writeAsString(jsonData);
    } catch (e) {
      // Error saving session
    }
  }

  Future<void> _loadJsonData() async {
    try {
      final dataJson = await rootBundle.loadString('lib/json/data.json');
      final servicesJson = await rootBundle.loadString(
        'lib/json/services.json',
      );

      setState(() {
        _currentSession.dataJson = dataJson;
        _currentSession.servicesJson = servicesJson;
      });
    } catch (e) {
      setState(() {
        _currentSession.dataJson = 'Error loading data.json';
        _currentSession.servicesJson = 'Error loading services.json';
      });
    }
  }

  Future<void> _askAssistant() async {
    final question = _controller.text.trim();
    if (question.isEmpty) return;

    _controller.clear();

    // Add user message to session
    final userMessage = Message(text: question, isUser: true);
    setState(() {
      _currentSession.messages.add(userMessage);
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      // Build conversation history for context
      String conversationHistory = _currentSession.messages
          .map((msg) => '${msg.isUser ? 'User' : 'Assistant'}: ${msg.text}')
          .join('\n');

      final systemPrompt =
          '''You are a helpful government services assistant. Your role is to help citizens understand government procedures, services, and requirements.

You have access to two comprehensive databases:
1. data.json - Contains ministry information and their services
2. services.json - Contains digital government services with requirements and descriptions

When answering questions:
- Provide specific information from the data when relevant
- Be accurate and helpful
- If information is not in the provided data, say so politely
- Maintain context from the conversation history
- Answer in the language the user is using

GOVERNMENT DATA - data.json:
${_currentSession.dataJson}

DIGITAL SERVICES DATA - services.json:
${_currentSession.servicesJson}

CONVERSATION HISTORY:
$conversationHistory

Please provide a helpful response to the user's question.''';

      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': systemPrompt},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text =
            data['candidates']?[0]?['content']?['parts']?[0]?['text'] ??
            'No response';

        final assistantMessage = Message(text: text, isUser: false);
        setState(() {
          _currentSession.messages.add(assistantMessage);
        });
      } else {
        final errorMessage = Message(
          text: 'Error: ${response.statusCode} - ${response.body}',
          isUser: false,
        );
        setState(() {
          _currentSession.messages.add(errorMessage);
        });
      }
    } catch (e) {
      final errorMessage = Message(text: 'Error: $e', isUser: false);
      setState(() {
        _currentSession.messages.add(errorMessage);
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
      _saveSession();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Directionality(
        textDirection: widget.lang == 'ar'
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.get('assistantPageTitle', widget.lang),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.get('assistantDescription', widget.lang),
                style: TextStyle(
                  fontSize: 16,
                  color: widget.isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 20),
              // Chat History
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? AppColors.emeraldShadowDark
                      : AppColors.ivoryMistLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.isDark
                        ? AppColors.darkCardBorder
                        : AppColors.forest.withValues(alpha: 0.2),
                  ),
                ),
                child: _currentSession.messages.isEmpty
                    ? Center(
                        child: Text(
                          'No messages yet',
                          style: TextStyle(
                            color: widget.isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(12),
                        itemCount: _currentSession.messages.length,
                        itemBuilder: (context, index) {
                          final message = _currentSession.messages[index];
                          return Align(
                            alignment: message.isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.7,
                              ),
                              decoration: BoxDecoration(
                                color: message.isUser
                                    ? AppColors.forest
                                    : (widget.isDark
                                          ? AppColors.emeraldShadow
                                          : AppColors.forest.withValues(
                                              alpha: 0.1,
                                            )),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                message.text,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: message.isUser
                                      ? Colors.white
                                      : (widget.isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: AppStrings.get('askQuestion', widget.lang),
                  border: const OutlineInputBorder(),
                  suffixIcon: _isLoading
                      ? const CircularProgressIndicator()
                      : IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _askAssistant,
                        ),
                ),
                enabled: !_isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
