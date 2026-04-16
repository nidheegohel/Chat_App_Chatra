// ignore_for_file: deprecated_member_use

import 'package:chatra/widgets/chat_user_card.dart';
// ignore_for_file: use_build_context_synchronously

import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/services/chat_services.dart';
import 'package:chatra/model/users.dart';
import 'package:chatra/screens%20/profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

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
    AuthService.getSelfInfo();
  }

  Future<DateTime> _getLastMessageTime(String userId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('chats/${ChatService.getConversationId(userId)}/messages')
        .orderBy('sent', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return DateTime.fromMillisecondsSinceEpoch(
        int.parse(snapshot.docs.first['sent']),
      );
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: WillPopScope(
        onWillPop: () async {
          if (_isSearching) {
            setState(() => _isSearching = false);
            return false;
          }
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            leading: const Icon(Icons.home),
            title: _isSearching
                ? TextField(
                    style: const TextStyle(color: Colors.black),
                    autofocus: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.blueAccent.shade100,
                      hintText: "name , email..",
                      hintStyle: const TextStyle(color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (val) {
                      _searchList.clear();
                      for (var i in _list) {
                        if (i.name.toLowerCase().contains(val.toLowerCase()) ||
                            i.email.toLowerCase().contains(val.toLowerCase())) {
                          _searchList.add(i);
                        }
                      }
                      setState(() {});
                    },
                  )
                : const Text("Chatra"),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() => _isSearching = !_isSearching);
                },
                icon: Icon(
                  _isSearching ? Icons.cancel : Icons.search,
                  color: Colors.black,
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(user: AuthService.me),
                    ),
                  );
                },
                icon: const Icon(Icons.more_vert, color: Colors.black),
              ),
            ],
          ),

          body: StreamBuilder(
            stream: ChatService.getAllUsers(),
            builder: (context, snapshot) {
              switch (snapshot.connectionState) {
                case ConnectionState.waiting:
                case ConnectionState.none:
                  return const Center(child: CircularProgressIndicator());

                case ConnectionState.active:
                case ConnectionState.done:
                  final data = snapshot.data?.docs ?? [];

                  _list = data.map((e) => ChatUser.fromJson(e.data())).toList();

                  if (_list.isEmpty) {
                    return const Center(child: Text("User Not Found.."));
                  }

                  return FutureBuilder<List<MapEntry<ChatUser, DateTime>>>(
                    future: Future.wait(
                      _list.map((user) async {
                        final time = await _getLastMessageTime(user.id);
                        return MapEntry(user, time);
                      }),
                    ),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final sortedData = snap.data!;

                      sortedData.sort((a, b) => b.value.compareTo(a.value));

                      final displayList = _isSearching
                          ? _searchList
                          : sortedData.map((e) => e.key).toList();

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          return ChatUserCard(user: displayList[index]);
                        },
                      );
                    },
                  );
              }
            },
          ),
        ),
      ),
    );
  }
}
