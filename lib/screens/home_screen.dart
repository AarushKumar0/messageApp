import 'dart:developer';


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';


import '../api/apis.dart';
import '../helper/dialogs.dart';
import '../main.dart';
import '../models/chat_user.dart';
import '../widgets/chat_user_card.dart';
import '../widgets/profile_image.dart';
import 'ai_screen.dart';
import 'profile_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  List<ChatUser> _list = [];
  final List<ChatUser> _searchList = [];
  bool _isSearching = false;


  @override
  void initState() {
    super.initState();
    APIs.getSelfInfo();


    SystemChannels.lifecycle.setMessageHandler((message) {
      log('Message: $message');


      if (APIs.auth.currentUser != null) {
        if (message.toString().contains('resume')) {
          APIs.updateActiveStatus(true);
        }
        if (message.toString().contains('pause')) {
          APIs.updateActiveStatus(false);
        }
      }


      return Future.value(message);
    });
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, __) {
          if (_isSearching) {
            setState(() => _isSearching = false);
            return;
          }
          Future.delayed(const Duration(milliseconds: 300), SystemNavigator.pop);
        },
        child: Scaffold(
          extendBodyBehindAppBar: false,
          backgroundColor: const Color(0xFFF0F6FF),
          appBar: AppBar(
            backgroundColor: Colors.white.withOpacity(0.9),
            elevation: 10,
            shadowColor: Colors.black26,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Tooltip(
                message: 'View Profile',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(user: APIs.me),
                      ),
                    );
                  },
                  child: ProfileImage(size: 34),
                ),
              ),
            ),
            title: _isSearching
                ? TextField(
                    autofocus: true,
                    style: const TextStyle(fontSize: 17, color: Colors.black87),
                    decoration: InputDecoration(
                      hintText: 'Search name or email...',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (val) {
                      _searchList.clear();
                      val = val.toLowerCase();
                      for (var i in _list) {
                        if (i.name.toLowerCase().contains(val) ||
                            i.email.toLowerCase().contains(val)) {
                          _searchList.add(i);
                        }
                      }
                      setState(() {});
                    },
                  )
                : const Text(
                    'We Chat',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: 0.5,
                    ),
                  ),
            actions: [
              IconButton(
                tooltip: _isSearching ? 'Clear Search' : 'Search',
                onPressed: () => setState(() => _isSearching = !_isSearching),
                icon: Icon(
                  _isSearching
                      ? CupertinoIcons.clear_circled_solid
                      : CupertinoIcons.search,
                  color: Colors.black87,
                  size: 26,
                ),
                splashRadius: 24,
              ),
              IconButton(
                tooltip: 'Add User',
                padding: const EdgeInsets.only(right: 12),
                onPressed: _addChatUserDialog,
                icon: const Icon(
                  CupertinoIcons.person_add,
                  color: Colors.black87,
                  size: 26,
                ),
                splashRadius: 24,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.white,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AiScreen()),
              );
            },
            child: Lottie.asset('assets/lottie/ai.json', width: 42),
            splashColor: Colors.blue.withOpacity(0.3),
          ),
          body: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: StreamBuilder(
              stream: APIs.getMyUsersId(),
              builder: (context, snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                  case ConnectionState.none:
                    return const Center(child: CircularProgressIndicator());


                  case ConnectionState.active:
                  case ConnectionState.done:
                    return StreamBuilder(
                      stream: APIs.getAllUsers(
                        snapshot.data?.docs.map((e) => e.id).toList() ?? [],
                      ),
                      builder: (context, snapshot) {
                        switch (snapshot.connectionState) {
                          case ConnectionState.waiting:
                          case ConnectionState.none:
                            return const SizedBox();


                          case ConnectionState.active:
                          case ConnectionState.done:
                            final data = snapshot.data?.docs;
                            _list = data
                                    ?.map((e) => ChatUser.fromJson(e.data()))
                                    .toList() ??
                                [];


                            if (_list.isNotEmpty) {
                              return ListView.builder(
                                itemCount:
                                    _isSearching ? _searchList.length : _list.length,
                                padding: EdgeInsets.only(
                                  top: mq.height * 0.02,
                                  bottom: mq.height * 0.12,
                                ),
                                physics: const BouncingScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return ChatUserCard(
                                    user: _isSearching ? _searchList[index] : _list[index],
                                  );
                                },
                              );
                            } else {
                              return const Center(
                                child: Text(
                                  'No Connections Found!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }
                        }
                      },
                    );
                }
              },
            ),
          ),
        ),
      ),
    );
  }


  void _addChatUserDialog() {
    String email = '';


    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.person_add, color: Colors.blue, size: 28),
            SizedBox(width: 10),
            Text(
              'Add New User',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
          ],
        ),
        content: TextFormField(
          maxLines: null,
          onChanged: (value) => email = value,
          decoration: InputDecoration(
            hintText: 'Enter Email ID',
            prefixIcon: const Icon(Icons.email, color: Colors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontSize: 16)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () async {
              Navigator.pop(context);
              if (email.trim().isNotEmpty) {
                await APIs.addChatUser(email).then((value) {
                  if (!value) {
                    Dialogs.showSnackbar(context, 'User does not exist!');
                  }
                });
              }
            },
            child: const Text('Add', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
