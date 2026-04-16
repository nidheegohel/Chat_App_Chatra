import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/model/msg_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chatra/model/users.dart';

class ChatService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String getConversationId(String id) =>
      AuthService.user.uid.hashCode <= id.hashCode
      ? '${AuthService.user.uid}_$id'
      : "${id}_${AuthService.user.uid}";

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
    ChatUser user,
  ) {
    return FirebaseFirestore.instance
        .collection('chats/${getConversationId(user.id)}/messages/')
        .orderBy('sent', descending: true)
        .snapshots();
  }
  // static Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(ChatUser user, String text) {
  //   return _firestore
  //       .collection('chats/${getConversationId(user.id)}/messages/')
  //       .orderBy('sent', descending: true)
  //       .snapshots();
  // }

  static Future<void> sendMessage(
    ChatUser user,
    String msg, {
    Type type = Type.text,
    String? fileName,
  }) async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final message = Message(
      toId: user.id,
      msg: msg,
      read: false,
      type: type,
      fromId: AuthService.user.uid,
      sent: time,
      fileName: fileName,
      deletedBy: [],
    );

    await _firestore
        .collection('chats/${getConversationId(user.id)}/messages/')
        .doc(time)
        .set(message.toJson());
  }

  static Future<void> deleteForEveryone(Message message) async {
    await _firestore
        .collection('chats/${getConversationId(message.toId)}/messages/')
        .doc(message.sent)
        .delete();
  }

  static Future<void> deleteForMe(Message message) async {
    await _firestore
        .collection('chats/${getConversationId(message.toId)}/messages/')
        .doc(message.sent)
        .update({
          'deletedBy': FieldValue.arrayUnion([AuthService.user.uid]),
        });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers() {
    return FirebaseFirestore.instance
        .collection('users')
        .where("id", isNotEqualTo: AuthService.user.uid)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getLastMessage(
    ChatUser user,
  ) {
    return FirebaseFirestore.instance
        .collection('chats/${getConversationId(user.id)}/messages/')
        .orderBy('sent', descending: true)
        .limit(1)
        .snapshots();
  }
}
