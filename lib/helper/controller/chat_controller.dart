import 'dart:io';
import 'package:chatra/helper/services/chat_services.dart';
import 'package:chatra/helper/services/storage_services.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:chatra/model/msg_model.dart';

import 'package:chatra/model/users.dart';

class ChatController {
  final TextEditingController textController = TextEditingController();

  File? selectedFile;
  Type? selectedType;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickFromCamera(BuildContext context, Function refresh) async {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text("Capture Image"),
              onTap: () async {
                Navigator.pop(context);
                final XFile? file = await _picker.pickImage(
                  source: ImageSource.camera,
                );
                if (file != null) {
                  selectedFile = File(file.path);
                  selectedType = Type.image;
                  refresh();
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text("Capture Video"),
              onTap: () async {
                Navigator.pop(context);
                final XFile? file = await _picker.pickVideo(
                  source: ImageSource.camera,
                );
                if (file != null) {
                  selectedFile = File(file.path);
                  selectedType = Type.video;
                  refresh();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Pick file
  Future<void> pickFile(Function refresh) async {
    FilePickerResult? result = await FilePicker.pickFiles();

    if (result != null) {
      File file = File(result.files.single.path!);
      String ext = result.files.single.extension ?? "";

      if (["jpg", "jpeg", "png"].contains(ext)) {
        selectedType = Type.image;
      } else if (["mp4", "mov"].contains(ext)) {
        selectedType = Type.video;
      } else {
        selectedType = Type.file;
      }

      selectedFile = file;
      refresh();
    }
  }

  // Send message
  Future<void> send(ChatUser user, Function refresh) async {
    String text = textController.text.trim();

    if (selectedFile != null && selectedType != null) {
      String fileName = selectedFile!.path.split('/').last;

      String? url = await StorageService.uploadFile(selectedFile!);

      if (url != null) {
        await ChatService.sendMessage(
          user,
          url,
          type: selectedType!,
          fileName: fileName,
        );
      }

      if (text.isNotEmpty) {
        await ChatService.sendMessage(user, text);
      }

      selectedFile = null;
      selectedType = null;
      textController.clear();
      refresh();
      return;
    }

    if (text.isNotEmpty) {
      await ChatService.sendMessage(user, text);
      textController.clear();
      refresh();
    }
  }
}
