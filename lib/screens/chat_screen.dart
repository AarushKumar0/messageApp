import 'dart:developer';
import 'dart:io';


import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


import '../api/apis.dart';
import '../helper/my_date_util.dart';
import '../main.dart';
import '../models/chat_user.dart';
import '../models/message.dart';
import '../widgets/message_card.dart';
import '../widgets/profile_image.dart';
import 'view_profile_screen.dart';


class ChatScreen extends StatefulWidget {
  final ChatUser user;


  const ChatScreen({super.key, required this.user});


  @override
  State<ChatScreen> createState() => _ChatScreenState();
}


class _ChatScreenState extends State<ChatScreen> {
  List<Message> _list = [];
  final _textController = TextEditingController();
  bool _showEmoji = false, _isUploading = false;


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, __) {
          if (_showEmoji) {
            setState(() => _showEmoji = !_showEmoji);
            return;
          }
          Future.delayed(const Duration(milliseconds: 300), () {
            try {
              if (Navigator.canPop(context)) Navigator.pop(context);
            } catch (e) {
              log('ErrorPop: $e');
            }
          });
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            flexibleSpace: _appBar(),
            elevation: 0,
            backgroundColor: Colors.transparent,
          ),
          extendBodyBehindAppBar: true,
          backgroundColor: const Color(0xFFF5FAFF),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder(
                    stream: APIs.getAllMessages(widget.user),
                    builder: (context, snapshot) {
                      switch (snapshot.connectionState) {
                        case ConnectionState.waiting:
                        case ConnectionState.none:
                          return const SizedBox();
                        case ConnectionState.active:
                        case ConnectionState.done:
                          final data = snapshot.data?.docs;
                          _list = data?.map((e) => Message.fromJson(e.data())).toList() ?? [];
                          if (_list.isNotEmpty) {
                            return ListView.builder(
                              reverse: true,
                              itemCount: _list.length,
                              padding: const EdgeInsets.only(top: 12, bottom: 12),
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final message = _list[index];
                                final sentDate = DateTime.fromMillisecondsSinceEpoch(int.parse(message.sent));


                                bool showDateHeader = false;
                                if (index == _list.length - 1) {
                                  showDateHeader = true;
                                } else {
                                  final nextMessage = _list[index + 1];
                                  final nextSentDate = DateTime.fromMillisecondsSinceEpoch(int.parse(nextMessage.sent));


                                  final messageDate = DateTime(sentDate.year, sentDate.month, sentDate.day);
                                  final nextMessageDate = DateTime(nextSentDate.year, nextSentDate.month, nextSentDate.day);


                                  if (messageDate != nextMessageDate) {
                                    showDateHeader = true;
                                  }
                                }


                                return Column(
                                  children: [
                                    if (showDateHeader) _DateHeader(date: sentDate),
                                    MessageCard(message: message),
                                  ],
                                );
                              },
                            );
                          } else {
                            return const Center(
                              child: Text(
                                'Say Hii! 👋',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            );
                          }
                      }
                    },
                  ),
                ),
                if (_isUploading)
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFF0ED2F7),
                        ),
                      ),
                    ),
                  ),
                _chatInput(),
                if (_showEmoji)
                  SizedBox(
                    height: mq.height * .32,
                    child: EmojiPicker(
                      textEditingController: _textController,
                      config: const Config(
                       
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _appBar() {
    return SafeArea(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ViewProfileScreen(user: widget.user)),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade300.withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
            borderRadius: BorderRadius.circular(18),
          ),
          child: StreamBuilder(
            stream: APIs.getUserInfo(widget.user),
            builder: (context, snapshot) {
              final data = snapshot.data?.docs;
              final list = data?.map((e) => ChatUser.fromJson(e.data())).toList() ?? [];
              return Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  ),
                  ProfileImage(
                    size: 44,
                    url: list.isNotEmpty ? list[0].image : widget.user.image,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.isNotEmpty ? list[0].name : widget.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(blurRadius: 3, color: Colors.black45, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          list.isNotEmpty
                              ? list[0].isOnline
                                  ? 'Online'
                                  : MyDateUtil.getLastActiveTime(
                                      context: context,
                                      lastActive: list[0].lastActive)
                              : MyDateUtil.getLastActiveTime(
                                  context: context,
                                  lastActive: widget.user.lastActive),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }


  Widget _chatInput() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: mq.width * .04),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      setState(() => _showEmoji = !_showEmoji);
                    },
                    icon: Icon(
                      _showEmoji ? Icons.keyboard_outlined : Icons.emoji_emotions_outlined,
                      color: const Color(0xFF0072FF),
                    ),
                    splashRadius: 24,
                    tooltip: _showEmoji ? 'Keyboard' : 'Emoji Picker',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,
                      onTap: () {
                        if (_showEmoji) setState(() => _showEmoji = false);
                      },
                      style: const TextStyle(fontSize: 16, height: 1.35),
                      decoration: const InputDecoration(
                        hintText: 'Type something...',
                        hintStyle: TextStyle(color: Colors.black45),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final List<XFile> images = await picker.pickMultiImage(imageQuality: 70);
                      for (var i in images) {
                        log('Image Path: ${i.path}');
                        setState(() => _isUploading = true);
                        await APIs.sendChatImage(widget.user, File(i.path));
                        setState(() => _isUploading = false);
                      }
                    },
                    icon: const Icon(Icons.image_outlined, color: Color(0xFF0072FF)),
                    splashRadius: 24,
                    tooltip: 'Pick Images',
                  ),
                  IconButton(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final XFile? image = await picker.pickImage(
                          source: ImageSource.camera, imageQuality: 70);
                      if (image != null) {
                        log('Image Path: ${image.path}');
                        setState(() => _isUploading = true);
                        await APIs.sendChatImage(widget.user, File(image.path));
                        setState(() => _isUploading = false);
                      }
                    },
                    icon: const Icon(Icons.camera_alt_rounded, color: Color(0xFF0072FF)),
                    splashRadius: 24,
                    tooltip: 'Open Camera',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: const Color(0xFF00C853),
            shape: const CircleBorder(),
            elevation: 5,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () {
                if (_textController.text.trim().isNotEmpty) {
                  if (_list.isEmpty) {
                    APIs.sendFirstMessage(widget.user, _textController.text.trim(), Type.text);
                  } else {
                    APIs.sendMessage(widget.user, _textController.text.trim(), Type.text);
                  }
                  _textController.clear();
                }
              },
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Icon(Icons.send, color: Colors.white, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _DateHeader extends StatelessWidget {
  final DateTime date;
  const _DateHeader({Key? key, required this.date}) : super(key: key);


  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final aDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(aDate).inDays;


    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';


    return '${date.day}/${date.month}/${date.year}';
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blueGrey.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            _formatDate(date),
            style: const TextStyle(
              color: Colors.blueGrey,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 0.3,
              shadows: [
                Shadow(color: Colors.white, offset: Offset(0, 0), blurRadius: 0.5)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
