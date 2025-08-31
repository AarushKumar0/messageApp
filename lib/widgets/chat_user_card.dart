import 'dart:ui'; // For blur effect
import 'package:flutter/material.dart';


import '../api/apis.dart';
import '../helper/my_date_util.dart';
import '../main.dart';
import '../models/chat_user.dart';
import '../models/message.dart';
import '../screens/chat_screen.dart';
import 'dialogs/profile_dialog.dart';
import 'profile_image.dart';


class ChatUserCard extends StatefulWidget {
  final ChatUser user;


  const ChatUserCard({super.key, required this.user});


  @override
  State<ChatUserCard> createState() => _ChatUserCardState();
}


class _ChatUserCardState extends State<ChatUserCard> {
  Message? _message;


  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: mq.width * .04, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.25),
                  Colors.white.withOpacity(0.10),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(-4, -4),
                  spreadRadius: 1,
                   // Requires Flutter 3.7+ for inset shadows
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                splashColor: Colors.lightBlueAccent.withOpacity(0.3),
                highlightColor: Colors.lightBlueAccent.withOpacity(0.1),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(user: widget.user),
                    ),
                  );
                },
                child: StreamBuilder(
                  stream: APIs.getLastMessage(widget.user),
                  builder: (context, snapshot) {
                    final data = snapshot.data?.docs;
                    final list = data?.map((e) => Message.fromJson(e.data())).toList() ?? [];
                    if (list.isNotEmpty) _message = list[0];


                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      leading: InkWell(
                        borderRadius: BorderRadius.circular(mq.height * .055),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => ProfileDialog(user: widget.user),
                          );
                        },
                        child: ProfileImage(
                          size: mq.height * .065,
                          url: widget.user.image,
                        ),
                      ),
                      title: Text(
                        widget.user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          letterSpacing: 0.4,
                          color: Color(0xFF1C1E21),
                          shadows: [
                            Shadow(
                              color: Colors.black12,
                              offset: Offset(0, 1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      subtitle: Text(
                        _message != null
                            ? _message!.type == Type.image
                                ? '📷 image'
                                : _message!.msg
                            : widget.user.about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF5F6368),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: _message == null
                          ? null
                          : _message!.read.isEmpty && _message!.fromId != (APIs.user?.uid ?? '')
                              ? Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E677),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.greenAccent.withOpacity(0.7),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                )
                              : Text(
                                  MyDateUtil.getLastMessageTime(
                                    context: context,
                                    time: _message!.sent,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF5F6368),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


