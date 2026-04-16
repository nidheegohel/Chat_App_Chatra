// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatra/constraints/colors.dart';
import 'package:chatra/constraints/constraints.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/utils/dialogs.dart';
import 'package:chatra/helper/services/cloudinary_service.dart';
import 'package:chatra/model/users.dart';
import 'package:chatra/screens%20/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  final ChatUser user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _image;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          title: const Text("Chatra"),
        ),

        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 10.0, right: 10.0),
          child: FloatingActionButton.extended(
            onPressed: () async {
              Dialogs.showProgressBar(context);

              await AuthService.signOut();
              await GoogleSignIn().signOut();

              Navigator.pop(context);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            backgroundColor: Colors.redAccent,
            icon: const Icon(Icons.logout, color: Colors.black),
            label: const Text("Logout", style: TextStyle(color: Colors.black)),
          ),
        ),

        body: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .05),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: mq.height * .1),

                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: _image != null
                            ? Image.file(
                                File(_image!),
                                width: mq.height * .2,
                                height: mq.height * .2,
                                fit: BoxFit.fill,
                              )
                            : (AuthService.me.image.isNotEmpty
                                  ? CachedNetworkImage(
                                      width: mq.height * .2,
                                      height: mq.height * .2,
                                      fit: BoxFit.fill,
                                      imageUrl:
                                          "${AuthService.me.image}?t=${DateTime.now().millisecondsSinceEpoch}",
                                      placeholder: (context, url) => SizedBox(
                                        width: mq.height * .2,
                                        height: mq.height * .2,
                                        child: const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          _buildInitialAvatar(),
                                    )
                                  : _buildInitialAvatar()),
                      ),

                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: MaterialButton(
                          onPressed: _showBottomSheet,
                          shape: const CircleBorder(),
                          color: Colors.white,
                          child: const Icon(Icons.edit, color: Colors.black),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: mq.height * .03),
                  Text(AuthService.me.email),
                  SizedBox(height: mq.height * .06),

                  TextFormField(
                    initialValue: AuthService.me.name,
                    onSaved: (val) => AuthService.me.name = val ?? "",
                    validator: (val) =>
                        val != null && val.isNotEmpty ? null : "Required Field",
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                      label: Text("Name"),
                    ),
                  ),

                  SizedBox(height: mq.height * .02),

                  TextFormField(
                    initialValue: AuthService.me.about,
                    onSaved: (val) => AuthService.me.about = val ?? "",
                    validator: (val) =>
                        val != null && val.isNotEmpty ? null : "Required Field",
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.info_outline),
                      border: OutlineInputBorder(),
                      label: Text("About"),
                    ),
                  ),

                  SizedBox(height: mq.height * .05),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: appBar),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();

                        AuthService.updateUserInfo().then((value) {
                          Dialogs.showSnackbar(
                            context,
                            "Profile Updated Successfully",
                          );
                        });
                      }
                    },
                    icon: const Icon(Icons.edit, color: Colors.black),
                    label: const Text(
                      "Update",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialAvatar() {
    return Container(
      width: mq.height * .2,
      height: mq.height * .2,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.grey,
        shape: BoxShape.circle,
      ),
      child: Text(
        AuthService.me.name.isNotEmpty
            ? AuthService.me.name[0].toUpperCase()
            : "?",
        style: TextStyle(
          fontSize: mq.height * .08,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.only(
            top: mq.height * .03,
            bottom: mq.height * .05,
          ),
          children: [
            const Text(
              "Pick profile Picture",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  child: Image.asset("assets/images/add_image.png", height: 30),
                ),
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.camera),
                  child: Image.asset("assets/images/camera.png", height: 30),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? img = await picker.pickImage(source: source);

    if (img == null) return;

    final confirm = await _showConfirmDialog(img.path);
    if (!confirm) return;

    Navigator.pop(context);
    Dialogs.showProgressBar(context);

    try {
      final imageUrl = await CloudinaryService.uploadFile(File(img.path));

      if (imageUrl == null) {
        Navigator.pop(context);
        Dialogs.showSnackbar(context, "Upload Failed");
        return;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(AuthService.user.uid)
          .update({"image": imageUrl});

      AuthService.me.image = imageUrl;

      setState(() => _image = null);

      Navigator.pop(context);
      Dialogs.showSnackbar(context, "Profile Updated");
    } catch (e) {
      log("Error: $e");

      Navigator.pop(context);
      Dialogs.showSnackbar(context, "Upload Failed");
    }
  }

  Future<bool> _showConfirmDialog(String path) async {
    return await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Confirm Image"),
            content: Image.file(File(path), height: 150),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirm"),
              ),
            ],
          ),
        ) ??
        false;
  }
}
