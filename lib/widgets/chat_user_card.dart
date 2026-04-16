// ignore_for_file: unreachable_switch_default

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatra/constraints/constraints.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/services/chat_services.dart';
import 'package:chatra/helper/utils/my_date_util.dart';
import 'package:chatra/model/msg_model.dart';
import 'package:chatra/model/users.dart';
import 'package:chatra/screens%20/chat_screen.dart';
import 'package:flutter/material.dart';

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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatScreen(user: widget.user)),
          );
        },
        child: StreamBuilder(
          stream: ChatService.getLastMessage(widget.user),
          builder: (context, snapshot) {
            final data = snapshot.data?.docs;

            if (data != null && data.isNotEmpty && data.first.exists) {
              _message = Message.fromJson(data.first.data());
            } else {
              _message = null;
            }

            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(mq.height * .03),
                child: CachedNetworkImage(
                  width: mq.height * .055,
                  height: mq.height * .055,
                  imageUrl: widget.user.image,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) =>
                      const CircleAvatar(child: Icon(Icons.person)),
                ),
              ),

              title: Text(widget.user.name),

              subtitle: _message == null
                  ? Text(
                      widget.user.about,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : Row(children: _getPreviewWidget(_message!)),

              trailing: _message == null
                  ? null
                  : (_message!.fromId != AuthService.user.uid &&
                        _message!.read == false)
                  ? Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Text(
                      MyDateUtil.getMessageTime(time: _message!.sent),
                      style: const TextStyle(fontSize: 12),
                    ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _getPreviewWidget(Message msg) {
    switch (msg.type) {
      case Type.text:
        return [
          Expanded(
            child: Text(msg.msg, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ];

      case Type.image:
        return const [
          Icon(Icons.photo, size: 16, color: Colors.grey),
          SizedBox(width: 4),
          Text("Photo"),
        ];

      case Type.video:
        return const [
          Icon(Icons.videocam, size: 16, color: Colors.grey),
          SizedBox(width: 4),
          Text("Video"),
        ];

      case Type.file:
        return [
          const Icon(Icons.insert_drive_file, size: 16, color: Colors.grey),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              msg.fileName ?? "File",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ];

      default:
        return const [Text("Unsupported message")];
    }
  }
}
