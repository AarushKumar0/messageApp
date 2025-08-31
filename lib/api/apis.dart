 import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart';

import '../models/chat_user.dart';
import '../models/message.dart';
import 'notification_access_token.dart';

class APIs {
  // for authentication
  static FirebaseAuth get auth => FirebaseAuth.instance;

  // for accessing cloud firestore database
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  // for accessing firebase storage
  static FirebaseStorage storage = FirebaseStorage.instance;

  // to return current user (nullable now)
  static User? get user => auth.currentUser;

  // for storing self information, initialize safely
  static ChatUser me = ChatUser(
    id: user?.uid ?? '',
    name: user?.displayName ?? '',
    email: user?.email ?? '',
    about: "Hey, I'm using We Chat!",
    image: user?.photoURL ?? '',
    createdAt: '',
    isOnline: false,
    lastActive: '',
    pushToken: '',
  );

  // for accessing firebase messaging (Push Notification)
  static FirebaseMessaging fMessaging = FirebaseMessaging.instance;

  // for getting firebase messaging token
  static Future<void> getFirebaseMessagingToken() async {
    await fMessaging.requestPermission();

    await fMessaging.getToken().then((t) {
      if (t != null) {
        me.pushToken = t;
        log('Push Token: $t');
      }
    });
  }

  // for sending push notification (Updated Codes)
  static Future<void> sendPushNotification(ChatUser chatUser, String msg) async {
    try {
      if (chatUser.pushToken.isEmpty) return;

      final body = {
        "message": {
          "token": chatUser.pushToken,
          "notification": {
            "title": me.name,
            "body": msg,
          },
        }
      };

      const projectID = 'messages-bf823';
      final bearerToken = await NotificationAccessToken.getToken;

      log('bearerToken: $bearerToken');

      if (bearerToken == null) return;

      var res = await post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/$projectID/messages:send'),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          HttpHeaders.authorizationHeader: 'Bearer $bearerToken'
        },
        body: jsonEncode(body),
      );

      log('Response status: ${res.statusCode}');
      log('Response body: ${res.body}');
    } catch (e) {
      log('\nsendPushNotificationE: $e');
    }
  }

  // for checking if user exists or not?
  static Future<bool> userExists() async {
    final currentUser = user;
    if (currentUser == null) return false;
    return (await firestore.collection('users').doc(currentUser.uid).get()).exists;
  }

  // for adding a chat user for our conversation
  static Future<bool> addChatUser(String email) async {
    final currentUser = user;
    if (currentUser == null) return false;

    final data =
        await firestore.collection('users').where('email', isEqualTo: email).get();

    log('data: ${data.docs}');

    if (data.docs.isNotEmpty && data.docs.first.id != currentUser.uid) {
      firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('my_users')
          .doc(data.docs.first.id)
          .set({});
      return true;
    } else {
      return false;
    }
  }

  // for getting current user info
  static Future<void> getSelfInfo() async {
    final currentUser = user;
    if (currentUser == null) return;

    await firestore.collection('users').doc(currentUser.uid).get().then((userDoc) async {
      if (userDoc.exists) {
        me = ChatUser.fromJson(userDoc.data()!);
        await getFirebaseMessagingToken();
        await updateActiveStatus(true);
        log('My Data: ${userDoc.data()}');
      } else {
        await createUser().then((value) => getSelfInfo());
      }
    });
  }

  // for creating a new user
  static Future<void> createUser() async {
    final currentUser = user;
    if (currentUser == null) return;

    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final chatUser = ChatUser(
        id: currentUser.uid,
        name: currentUser.displayName ?? '',
        email: currentUser.email ?? '',
        about: "Hey, I'm using We Chat!",
        image: currentUser.photoURL ?? '',
        createdAt: time,
        isOnline: false,
        lastActive: time,
        pushToken: '');

    return await firestore.collection('users').doc(currentUser.uid).set(chatUser.toJson());
  }

  // for getting ids of known users
  static Stream<QuerySnapshot<Map<String, dynamic>>> getMyUsersId() {
    final currentUser = user;
    if (currentUser == null) {
      return const Stream.empty();
    }

    return firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('my_users')
        .snapshots();
  }

  // for getting all users
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers(List<String> userIds) {
    log('\nUserIds: $userIds');

    if (userIds.isEmpty) {
      return const Stream.empty();
    }

    return firestore
        .collection('users')
        .where('id', whereIn: userIds)
        .snapshots();
  }

  // for adding a user when first message is sent
  static Future<void> sendFirstMessage(ChatUser chatUser, String msg, Type type) async {
    final currentUser = user;
    if (currentUser == null) return;

    await firestore
        .collection('users')
        .doc(chatUser.id)
        .collection('my_users')
        .doc(currentUser.uid)
        .set({})
        .then((value) => sendMessage(chatUser, msg, type));
  }

  // update user info
  static Future<void> updateUserInfo() async {
    final currentUser = user;
    if (currentUser == null) return;

    await firestore.collection('users').doc(currentUser.uid).update({
      'name': me.name,
      'about': me.about,
    });
  }

  // update profile picture
  static Future<void> updateProfilePicture(File file) async {
    final currentUser = user;
    if (currentUser == null) return;

    final ext = file.path.split('.').last;
    log('Extension: $ext');

    final ref = storage.ref().child('profile_pictures/${currentUser.uid}.$ext');

    await ref.putFile(file, SettableMetadata(contentType: 'image/$ext')).then((p0) {
      log('Data Transferred: ${p0.bytesTransferred / 1000} kb');
    });

    me.image = await ref.getDownloadURL();
    await firestore.collection('users').doc(currentUser.uid).update({'image': me.image});
  }

  // get specific user info
  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserInfo(ChatUser chatUser) {
    return firestore.collection('users').where('id', isEqualTo: chatUser.id).snapshots();
  }

  // update online / last active
  static Future<void> updateActiveStatus(bool isOnline) async {
    final currentUser = user;
    if (currentUser == null) return;

    await firestore.collection('users').doc(currentUser.uid).update({
      'is_online': isOnline,
      'last_active': DateTime.now().millisecondsSinceEpoch.toString(),
      'push_token': me.pushToken,
    });
  }

  ///************** Chat Screen Related APIs **************

  static String getConversationID(String id) {
    final currentUser = user;
    if (currentUser == null) return '';

    return currentUser.uid.hashCode <= id.hashCode
        ? '${currentUser.uid}_$id'
        : '${id}_${currentUser.uid}';
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllMessages(ChatUser chatUser) {
    final conversationID = getConversationID(chatUser.id);
    if (conversationID.isEmpty) {
      return const Stream.empty();
    }

    return firestore
        .collection('chats/$conversationID/messages/')
        .orderBy('sent', descending: true)
        .snapshots();
  }

  static Future<void> sendMessage(ChatUser chatUser, String msg, Type type) async {
    final currentUser = user;
    if (currentUser == null) return;

    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final Message message = Message(
        toId: chatUser.id,
        msg: msg,
        read: '',
        type: type,
        fromId: currentUser.uid,
        sent: time);

    final ref = firestore.collection('chats/${getConversationID(chatUser.id)}/messages/');
    await ref.doc(time).set(message.toJson()).then((value) =>
        sendPushNotification(chatUser, type == Type.text ? msg : 'image'));
  }

  static Future<void> updateMessageReadStatus(Message message) async {
    final currentUser = user;
    if (currentUser == null) return;

    await firestore
        .collection('chats/${getConversationID(message.fromId)}/messages/')
        .doc(message.sent)
        .update({'read': DateTime.now().millisecondsSinceEpoch.toString()});
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getLastMessage(ChatUser chatUser) {
    final conversationID = getConversationID(chatUser.id);
    if (conversationID.isEmpty) return const Stream.empty();

    return firestore
        .collection('chats/$conversationID/messages/')
        .orderBy('sent', descending: true)
        .limit(1)
        .snapshots();
  }

  static Future<void> sendChatImage(ChatUser chatUser, File file) async {
    final conversationID = getConversationID(chatUser.id);
    if (conversationID.isEmpty) return;

    final ext = file.path.split('.').last;

    final ref = storage.ref().child('images/$conversationID/${DateTime.now().millisecondsSinceEpoch}.$ext');

    await ref.putFile(file, SettableMetadata(contentType: 'image/$ext')).then((p0) {
      log('Data Transferred: ${p0.bytesTransferred / 1000} kb');
    });

    final imageUrl = await ref.getDownloadURL();
    await sendMessage(chatUser, imageUrl, Type.image);
  }

  static Future<void> deleteMessage(Message message) async {
    final conversationID = getConversationID(message.toId);
    if (conversationID.isEmpty) return;

    await firestore.collection('chats/$conversationID/messages/').doc(message.sent).delete();

    if (message.type == Type.image) {
      await storage.refFromURL(message.msg).delete();
    }
  }

  static Future<void> updateMessage(Message message, String updatedMsg) async {
    final conversationID = getConversationID(message.toId);
    if (conversationID.isEmpty) return;

    await firestore.collection('chats/$conversationID/messages/').doc(message.sent).update({'msg': updatedMsg});
  }
}
