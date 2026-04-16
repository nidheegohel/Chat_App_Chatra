import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatra/widgets/msg_box.dart';
import 'package:chatra/constraints/colors.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/controller/chat_controller.dart';
import 'package:chatra/helper/services/chat_services.dart';
import 'package:chatra/model/msg_model.dart';
import 'package:chatra/model/users.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final ChatUser user;

  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Message> _list = [];

  final ChatController controller = ChatController();

  bool _showEmoji = false;

  Future<void> _markMessagesAsRead() async {
    final snapshot = await FirebaseFirestore.instance
        .collection(
          'chats/${ChatService.getConversationId(widget.user.id)}/messages',
        )
        .where('fromId', isEqualTo: widget.user.id)
        .where('read', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.update({'read': true});
    }
  }

  @override
  void initState() {
    super.initState();
    _markMessagesAsRead();
  }

  Widget _previewWidget() {
    if (controller.selectedFile == null) return const SizedBox();

    if (controller.selectedType == Type.image) {
      return Image.file(controller.selectedFile!);
    } else if (controller.selectedType == Type.video) {
      return Container(
        height: 120,
        color: Colors.black12,
        child: const Center(child: Icon(Icons.videocam, size: 40)),
      );
    } else {
      return Container(
        height: 80,
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                controller.selectedFile!.path.split('/').last,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    controller.textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: orange,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
        ),
        title: Text(widget.user.name.isNotEmpty ? widget.user.name : "Unknown"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: widget.user.image.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl:
                          "${widget.user.image}?t=${DateTime.now().millisecondsSinceEpoch}",
                      width: 35,
                      height: 35,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const CircularProgressIndicator(strokeWidth: 2),
                      errorWidget: (context, url, error) =>
                          const CircleAvatar(child: Icon(Icons.person)),
                    )
                  : const CircleAvatar(child: Icon(Icons.person)),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // Messages List
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: ChatService.getMessages(widget.user),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!.docs;

                _list = data.map((e) => Message.fromJson(e.data())).toList();

                if (_list.isNotEmpty) {
                  _markMessagesAsRead();

                  return ListView.builder(
                    reverse: true,
                    itemCount: _list.length,
                    itemBuilder: (context, index) {
                      final msg = _list[index];

                      if (msg.deletedBy != null &&
                          msg.deletedBy!.contains(AuthService.user.uid)) {
                        return const SizedBox();
                      }

                      return MsgBox(message: msg);
                    },
                  );
                } else {
                  return const Center(child: Text("Say Hello.."));
                }
              },
            ),
          ),

          //Preview Selected File
          if (controller.selectedFile != null)
            Container(
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  _previewWidget(),
                  Positioned(
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          controller.selectedFile = null;
                          controller.selectedType = null;
                        });
                      },
                      child: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),
            ),

          //Input Area
          Row(
            children: [
              Expanded(
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() => _showEmoji = !_showEmoji);
                        },
                        icon: Icon(Icons.emoji_emotions, color: orange),
                      ),

                      // Text Input
                      Expanded(
                        child: TextField(
                          controller: controller.textController,
                          decoration: InputDecoration(
                            hintText: controller.selectedFile != null
                                ? "Add caption..."
                                : "Type a message",
                            border: InputBorder.none,
                          ),
                        ),
                      ),

                      // Camera
                      IconButton(
                        onPressed: () => controller.pickFromCamera(
                          context,
                          () => setState(() {}),
                        ),
                        icon: Icon(Icons.camera_alt, color: orange),
                      ),

                      //File
                      IconButton(
                        onPressed: () =>
                            controller.pickFile(() => setState(() {})),
                        icon: Icon(Icons.attach_file, color: orange),
                      ),
                    ],
                  ),
                ),
              ),

              // Send Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: orange,
                ),
                onPressed: () =>
                    controller.send(widget.user, () => setState(() {})),
                child: const Icon(Icons.send),
              ),
            ],
          ),

          // Emoji Picker
          if (_showEmoji)
            EmojiPicker(
              textEditingController: controller.textController,
              config: const Config(),
            ),
        ],
      ),
    );
  }
}
