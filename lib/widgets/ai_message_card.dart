import 'dart:ui'; // For blur effect
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:message/models/ai_message.dart';


import '../main.dart';
import '../models/message.dart';
import 'profile_image.dart';


class AiMessageCard extends StatelessWidget {
  final AiMessage message;


  const AiMessageCard({super.key, required this.message});


  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(18);
    final isBot = message.msgType == MessageType.bot;


    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      margin: EdgeInsets.only(bottom: mq.height * .025),
      child: Row(
        mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isBot) const SizedBox(width: 12),


          // Bot Avatar with glow & glass effect
          if (isBot)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blueAccent.withOpacity(0.5),
                    blurRadius: 14,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white.withOpacity(0.9),
                child: Image.asset('assets/images/logo.png', width: 28),
              ),
            ),


          // Message bubble with glassmorphic blur + vibrant gradient + shadow
          ClipRRect(
            borderRadius: isBot
                ? const BorderRadius.only(topLeft: r, topRight: r, bottomRight: r)
                : const BorderRadius.only(topLeft: r, topRight: r, bottomLeft: r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                constraints: BoxConstraints(maxWidth: mq.width * .65),
                margin: EdgeInsets.only(
                  left: isBot ? mq.width * .03 : 0,
                  right: isBot ? 0 : mq.width * .03,
                ),
                padding: EdgeInsets.symmetric(
                  vertical: mq.height * .018,
                  horizontal: mq.width * .05,
                ),
                decoration: BoxDecoration(
                  gradient: isBot
                      ? LinearGradient(
                          colors: [
                            Colors.blueAccent.withOpacity(0.25),
                            Colors.blue.shade200.withOpacity(0.15),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [
                            Colors.greenAccent.withOpacity(0.25),
                            Colors.green.shade300.withOpacity(0.15),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: isBot
                      ? const BorderRadius.only(topLeft: r, topRight: r, bottomRight: r)
                      : const BorderRadius.only(topLeft: r, topRight: r, bottomLeft: r),
                  border: Border.all(
                    color: isBot ? Colors.blueAccent : Colors.greenAccent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isBot ? Colors.blueAccent : Colors.greenAccent).withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(3, 6),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(-2, -2),
                       // Flutter 3.7+ inset shadow for glow effect
                    ),
                  ],
                ),
                child: message.msg.isEmpty
                    ? Lottie.asset('assets/lottie/ai.json', width: 50)
                    : Text(
                        message.msg,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isBot ? Colors.blue.shade900 : Colors.green.shade900,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.15),
                              offset: const Offset(0, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),


          // User Avatar with green glow & slightly bigger radius
          if (!isBot) ...[
            const SizedBox(width: 14),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.5),
                    blurRadius: 14,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const ProfileImage(size: 38),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}


