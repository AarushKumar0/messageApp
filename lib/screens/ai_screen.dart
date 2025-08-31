import 'dart:developer';
import 'dart:ui';


import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:message/models/ai_message.dart';


import '../helper/dialogs.dart';
import '../main.dart';
import '../models/message.dart';
import '../widgets/ai_message_card.dart';


class AiScreen extends StatefulWidget {
  const AiScreen({super.key});


  @override
  State<AiScreen> createState() => _AiScreenState();
}


class _AiScreenState extends State<AiScreen> {
  final _textC = TextEditingController();
  final _scrollC = ScrollController();


  final _list = <AiMessage>[
    AiMessage(msg: 'Hello, how can I help you?', msgType: MessageType.bot)
  ];


  Future<void> _askQuestion() async {
    _textC.text = _textC.text.trim();


    if (_textC.text.isNotEmpty) {
      _list.add(AiMessage(msg: _textC.text, msgType: MessageType.user));
      _list.add(AiMessage(msg: '', msgType: MessageType.bot));
      setState(() {});
      _scrollDown();


      final res = await _getAnswer(_textC.text);


      _list.removeLast();
      _list.add(AiMessage(msg: res, msgType: MessageType.bot));
      _scrollDown();


      setState(() {});
      _textC.text = '';
      return;
    }


    Dialogs.showSnackbar(context, 'Ask something!');
  }


  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollC.animateTo(
        _scrollC.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }


  Future<String> _getAnswer(String question) async {
    try {
      const apiKey = ''; // TODO: Set your Gemini API key
      if (apiKey.isEmpty) return 'Gemini API key is missing.';


      final model = GenerativeModel(
        model: 'gemini-1.5-flash-latest',
        apiKey: apiKey,
      );


      final res = await model.generateContent([Content.text(question)]);
      return res.text?.trim() ?? 'No response received.';
    } catch (e) {
      log('getAnswerGeminiE: $e');
      return 'Something went wrong. Please try again later.';
    }
  }


  @override
  void dispose() {
    _textC.dispose();
    _scrollC.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.sizeOf(context);


    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text('✨ Gemini Assistant'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.cyanAccent.withOpacity(0.3),
      ),
      body: Stack(
        children: [
          // Cinematic gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),


          // Chat messages
          ListView.builder(
            controller: _scrollC,
            padding: EdgeInsets.only(
                top: mq.height * .02, bottom: mq.height * .12),
            physics: const BouncingScrollPhysics(),
            itemCount: _list.length,
            itemBuilder: (_, i) => AiMessageCard(message: _list[i]),
          ),


          // Frosted glass input field
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.15),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _textC,
                          style: const TextStyle(color: Colors.white),
                          onTapOutside: (_) =>
                              FocusScope.of(context).unfocus(),
                          decoration: const InputDecoration(
                            hintText: 'Ask me anything...',
                            hintStyle: TextStyle(color: Colors.white60),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _askQuestion,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blueAccent.withOpacity(0.8),
                          ),
                          child: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
