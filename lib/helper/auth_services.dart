import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chatra/model/users.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User get user => _auth.currentUser!;

  static Future<bool> userExists() async {
    return (await _firestore.collection("users").doc(user.uid).get()).exists;
  }

  static Future<void> createUser() async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final chatUser = ChatUser(
      image: user.photoURL ?? '',
      about: "Hey, I'm using Chatra",
      name: user.displayName ?? '',
      createdAt: time,
      id: user.uid,
      lastActive: time,
      email: user.email ?? '',
      pushToken: "",
      isOnline: false,
    );

    await _firestore.collection("users").doc(user.uid).set(chatUser.toJson());
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static late ChatUser me;

  static Future<void> getSelfInfo() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists) {
      me = ChatUser.fromJson(doc.data()!);
    } else {
      await createUser();
      await getSelfInfo();
    }
  }

  static Future<void> updateUserInfo() async {
    await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
      'name': me.name,
      'about': me.about,
    });
  }
}
