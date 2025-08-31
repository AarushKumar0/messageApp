import 'dart:ui'; // For ImageFilter
import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';


import '../api/apis.dart';
import '../helper/dialogs.dart';
import '../helper/my_date_util.dart';
import '../main.dart';
import '../models/message.dart';


class MessageCard extends StatefulWidget {
  const MessageCard({super.key, required this.message});
  final Message message;


  @override
  State<MessageCard> createState() => _MessageCardState();
}


class _MessageCardState extends State<MessageCard> with SingleTickerProviderStateMixin {
  late AnimationController _tapAnimationController;


  @override
  void initState() {
    super.initState();
    _tapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }


  @override
  void dispose() {
    _tapAnimationController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    bool isMe = (APIs.user?.uid ?? '') == widget.message.fromId;
    return GestureDetector(
      onLongPress: () => _showBottomSheet(isMe),
      onTapDown: (_) => _tapAnimationController.reverse(),
      onTapUp: (_) => _tapAnimationController.forward(),
      onTapCancel: () => _tapAnimationController.forward(),
      child: ScaleTransition(
        scale: _tapAnimationController,
        child: isMe ? _frostedGreenMessage() : _frostedBlueMessage(),
      ),
    );
  }


  Widget _frostedBlueMessage() {
    if (widget.message.read.isEmpty) {
      APIs.updateMessageReadStatus(widget.message);
    }


    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: mq.width * .04, vertical: mq.height * .01),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: EdgeInsets.all(widget.message.type == Type.image ? mq.width * .038 : mq.width * .052),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF5AC8FA),
                        Color(0xFF007AFF),
                        Color(0xFF4FC3F7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.3),
                        blurRadius: 28,
                        offset: const Offset(0, 8),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                        spreadRadius: 0,
                      ),
                    ],
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.blueAccent.shade100.withOpacity(0.5), width: 1.3),
                  ),
                  child: widget.message.type == Type.text
                      ? Text(
                          widget.message.msg,
                          style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.35,
                            height: 1.3,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 1.5),
                                blurRadius: 5,
                                color: Colors.black45,
                              )
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: CachedNetworkImage(
                            imageUrl: widget.message.msg,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Color(0xFF007AFF),
                              ),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.broken_image_rounded,
                              size: 72,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(right: mq.width * .04, bottom: mq.height * .013),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                MyDateUtil.getFormattedTime(context: context, time: widget.message.sent),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.blueGrey.shade900.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                  shadows: const [
                    Shadow(
                      color: Colors.black38,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _frostedGreenMessage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: mq.width * .04, vertical: mq.height * .01),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: EdgeInsets.all(widget.message.type == Type.image ? mq.width * .038 : mq.width * .052),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFB2FF59),
                        Color(0xFF76FF03),
                        Color(0xFF64DD17),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.greenAccent.withOpacity(0.35),
                        blurRadius: 26,
                        offset: const Offset(0, 7),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                        spreadRadius: 0,
                      ),
                    ],
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.lightGreenAccent.shade400.withOpacity(0.65), width: 1.3),
                  ),
                  child: widget.message.type == Type.text
                      ? Text(
                          widget.message.msg,
                          style: const TextStyle(
                            fontSize: 17,
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.35,
                            height: 1.3,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 1.2),
                                blurRadius: 5,
                                color: Colors.black26,
                              )
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: CachedNetworkImage(
                            imageUrl: widget.message.msg,
                            placeholder: (context, url) => const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Color(0xFF76FF03),
                              ),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.broken_image_rounded,
                              size: 72,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(right: mq.width * .04, bottom: mq.height * .013),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.message.read.isNotEmpty)
                const Icon(
                  Icons.done_all_rounded,
                  color: Colors.greenAccent,
                  size: 22,
                  shadows: [
                    Shadow(blurRadius: 3, color: Colors.black26, offset: Offset(0, 1))
                  ],
                ),
              const SizedBox(width: 6),
              Text(
                MyDateUtil.getFormattedTime(context: context, time: widget.message.sent),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.blueGrey.shade900.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  void _showBottomSheet(bool isMe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900]?.withOpacity(0.97),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 6,
                width: 50,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              if (widget.message.type == Type.text)
                _OptionItem(
                  icon: const Icon(Icons.copy_all_rounded, color: Color(0xFF3B82F6), size: 28),
                  name: 'Copy Text',
                  onTap: (ctx) async {
                    await Clipboard.setData(ClipboardData(text: widget.message.msg));
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      Dialogs.showSnackbar(ctx, 'Text Copied!');
                    }
                  },
                )
              else
                _OptionItem(
                  icon: const Icon(Icons.download_rounded, color: Color(0xFF3B82F6), size: 28),
                  name: 'Save Image',
                  onTap: (ctx) async {
                    try {
                      await GallerySaver.saveImage(widget.message.msg, albumName: 'We Chat');
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        Dialogs.showSnackbar(ctx, 'Image Saved!');
                      }
                    } catch (e) {
                      log('Error saving image: $e');
                    }
                  },
                ),
              if (isMe && widget.message.type == Type.text)
                _OptionItem(
                  icon: const Icon(Icons.edit, color: Color(0xFFF59E0B), size: 28),
                  name: 'Edit Message',
                  onTap: (ctx) => _showMessageUpdateDialog(ctx),
                ),
              if (isMe)
                _OptionItem(
                  icon: const Icon(Icons.delete_forever, color: Color(0xFFEF4444), size: 28),
                  name: 'Delete Message',
                  onTap: (ctx) async {
                    await APIs.deleteMessage(widget.message);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              const Divider(thickness: 1.5, color: Colors.grey),
              _OptionItem(
                icon: const Icon(Icons.send_time_extension_rounded, color: Color(0xFF3B82F6)),
                name: 'Sent At: ${MyDateUtil.getMessageTime(time: widget.message.sent)}',
                onTap: (_) {},
              ),
              _OptionItem(
                icon: const Icon(Icons.visibility, color: Color(0xFF84CC16)),
                name: widget.message.read.isEmpty
                    ? 'Read At: Not seen yet'
                    : 'Read At: ${MyDateUtil.getMessageTime(time: widget.message.read)}',
                onTap: (_) {},
              ),
            ],
          ),
        );
      },
    );
  }


  void _showMessageUpdateDialog(BuildContext ctx) {
    String updatedMsg = widget.message.msg;


    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Message', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        content: TextFormField(
          initialValue: updatedMsg,
          maxLines: null,
          style: const TextStyle(color: Colors.white),
          onChanged: (val) => updatedMsg = val,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[850],
            border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(15))),
            focusedBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(15)),
              borderSide: BorderSide(color: Colors.lightBlueAccent.shade100),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              APIs.updateMessage(widget.message, updatedMsg);
              Navigator.pop(ctx);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlueAccent.shade400, elevation: 3),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}


class _OptionItem extends StatefulWidget {
  final Icon icon;
  final String name;
  final Function(BuildContext) onTap;


  const _OptionItem({required this.icon, required this.name, required this.onTap});


  @override
  State<_OptionItem> createState() => _OptionItemState();
}


class _OptionItemState extends State<_OptionItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;


  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 130),
      vsync: this,
      lowerBound: 0.9,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = Tween<double>(begin: 1, end: 0.9).animate(_controller);
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }


  void _onTapDown(TapDownDetails details) => _controller.reverse();


  void _onTapUp(TapUpDetails details) {
    _controller.forward();
    widget.onTap(context);
  }


  void _onTapCancel() => _controller.forward();


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: mq.width * .06, vertical: mq.height * .015),
          decoration: BoxDecoration(
            color: Colors.grey[850]?.withOpacity(0.85),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.06),
                blurRadius: 4,
                offset: const Offset(0, -2),
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              widget.icon,
              const SizedBox(width: 14),
              Flexible(
                child: Text(
                  widget.name,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(
                        color: Colors.black38,
                        offset: Offset(0, 1),
                        blurRadius: 1,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


