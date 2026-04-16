// ignore_for_file: unused_field, deprecated_member_use

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatra/constraints/colors.dart';
import 'package:chatra/constraints/constraints.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/services/chat_services.dart';
import 'package:chatra/helper/utils/my_date_util.dart';
import 'package:chatra/model/msg_model.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';

class MsgBox extends StatefulWidget {
  const MsgBox({super.key, required this.message});
  final Message message;

  @override
  State<MsgBox> createState() => _MsgBoxState();
}

class _MsgBoxState extends State<MsgBox> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  bool _isDownloading = false;
  double _progress = 0.0;
  bool _isDownloaded = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
    _checkFileExists();
  }

  Future<void> _checkFileExists() async {
    if (widget.message.type != Type.file) return;

    final dir = await getTemporaryDirectory();
    final filePath = "${dir.path}/${widget.message.fileName ?? "file"}";

    final file = File(filePath);

    if (await file.exists()) {
      setState(() => _isDownloaded = true);
    }
  }

  void _initVideo() {
    if (widget.message.type == Type.video) {
      _videoController = VideoPlayerController.network(widget.message.msg);

      _videoController!.initialize().then((_) {
        _chewieController = ChewieController(
          videoPlayerController: _videoController!,
          autoPlay: false,
          looping: false,
        );
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _openFile(String url, String fileName) async {
    final dir = await getTemporaryDirectory();
    final filePath = "${dir.path}/$fileName";
    final file = File(filePath);

    if (await file.exists()) {
      await OpenFilex.open(filePath);
      return;
    }

    setState(() {
      _isDownloading = true;
      _progress = 0.0;
    });

    try {
      await Dio().download(
        url,
        filePath,
        onReceiveProgress: (r, t) {
          if (t != -1) {
            setState(() {
              _progress = r / t;
            });
          }
        },
      );

      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
      });

      await OpenFilex.open(filePath);
    } catch (e) {
      setState(() => _isDownloading = false);
    }
  }

  void _showDeleteDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text("Delete for me"),
                onTap: () async {
                  Navigator.pop(context);
                  await ChatService.deleteForMe(widget.message);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever),
                title: const Text("Delete for everyone"),
                onTap: () async {
                  Navigator.pop(context);
                  await ChatService.deleteForEveryone(widget.message);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text("Cancel"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageContent() {
    switch (widget.message.type) {
      case Type.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: widget.message.msg,
            width: mq.width * .6,
          ),
        );

      case Type.video:
        return _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
            ? SizedBox(
                height: 180,
                width: mq.width * .6,
                child: Chewie(controller: _chewieController!),
              )
            : const CircularProgressIndicator();

      case Type.file:
        return GestureDetector(
          onTap: () =>
              _openFile(widget.message.msg, widget.message.fileName ?? "file"),
          child: Container(
            width: mq.width * .6,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                const Icon(Icons.insert_drive_file),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.message.fileName ?? "File",
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );

      default:
        return Text(widget.message.msg);
    }
  }

  Widget _orangeMessage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: GestureDetector(
            onLongPress: _showDeleteDialog,
            child: Container(
              padding: EdgeInsets.all(mq.width * .04),
              margin: EdgeInsets.fromLTRB(
                mq.width * .25,
                10,
                mq.width * .04,
                10,
              ),
              decoration: BoxDecoration(
                color: orange.withOpacity(.3),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildMessageContent(),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        MyDateUtil.getFormattedTime(
                          context: context,
                          time: widget.message.sent,
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.done_all,
                        size: 16,
                        color: widget.message.read ? Colors.blue : Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _blueMessage() {
    return Row(
      children: [
        Flexible(
          child: GestureDetector(
            onLongPress: _showDeleteDialog,
            child: Container(
              padding: EdgeInsets.all(mq.width * .04),
              margin: EdgeInsets.fromLTRB(
                mq.width * .04,
                10,
                mq.width * .25,
                10,
              ),
              decoration: BoxDecoration(
                color: appBar.withOpacity(.3),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildMessageContent(),
                  const SizedBox(height: 4),
                  Text(
                    MyDateUtil.getFormattedTime(
                      context: context,
                      time: widget.message.sent,
                    ),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthService.user.uid == widget.message.fromId
        ? _orangeMessage()
        : _blueMessage();
  }
}
