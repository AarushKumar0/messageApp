import 'dart:developer';
import 'dart:io';


import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:message/screens/splash_screen.dart';


import '../../api/apis.dart';
import '../../helper/dialogs.dart';
import '../../main.dart';
import '../../models/chat_user.dart';
import '../widgets/profile_image.dart';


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
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Profile'),
          centerTitle: true,
          elevation: 4,
          backgroundColor: Colors.deepPurple.shade700,
          shadowColor: Colors.deepPurpleAccent.withOpacity(0.5),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade800, Colors.blue.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          titleTextStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.4,
            shadows: [
              Shadow(
                color: Colors.black45,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),


        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.redAccent.shade700,
          elevation: 8,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          onPressed: () async {
            Dialogs.showLoading(context);
            await APIs.updateActiveStatus(false);
            await APIs.auth.signOut().then((value) async {
              await GoogleSignIn().signOut().then((value) {
                Navigator.pop(context); // Close loading
                Navigator.pop(context); // Back to previous
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                );
              });
            });
          },
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          splashColor: Colors.white24,
        ),


        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: mq.height * .04),


                // Profile Avatar with layered glow
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.4),
                            blurRadius: 18,
                            spreadRadius: 6,
                          ),
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.25),
                            blurRadius: 12,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: _image != null
                            ? Image.file(
                                File(_image!),
                                width: mq.height * .2,
                                height: mq.height * .2,
                                fit: BoxFit.cover,
                              )
                            : ProfileImage(
                                size: mq.height * .2,
                                url: widget.user.image,
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 22,
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.deepPurple),
                          splashRadius: 24,
                          onPressed: _showBottomSheet,
                          tooltip: 'Change Profile Picture',
                        ),
                      ),
                    )
                  ],
                ),


                SizedBox(height: mq.height * .025),


                Text(
                  widget.user.email,
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: Colors.deepPurple.shade300,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        letterSpacing: 0.4,
                      ),
                ),


                SizedBox(height: mq.height * .04),


                _buildTextField(
                  initialValue: widget.user.name,
                  label: 'Name',
                  hint: 'eg. Happy Singh',
                  icon: Icons.person,
                  onSaved: (val) => APIs.me.name = val ?? '',
                ),


                SizedBox(height: mq.height * .025),


                _buildTextField(
                  initialValue: widget.user.about,
                  label: 'About',
                  hint: 'eg. Feeling Happy',
                  icon: Icons.info_outline,
                  onSaved: (val) => APIs.me.about = val ?? '',
                ),


                SizedBox(height: mq.height * .05),


                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                        horizontal: mq.width * .1, vertical: 16),
                    elevation: 6,
                    shadowColor: Colors.deepPurpleAccent,
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      APIs.updateUserInfo().then((value) {
                        Dialogs.showSnackbar(
                            context, 'Profile Updated Successfully!');
                      });
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Update Profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildTextField({
    required String initialValue,
    required String label,
    required String hint,
    required IconData icon,
    required void Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onSaved: onSaved,
      validator: (val) =>
          val != null && val.trim().isNotEmpty ? null : 'Required Field',
      style: const TextStyle(
        color: Colors.deepPurple,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.deepPurple),
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.deepPurple.shade50.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.deepPurple.shade400, width: 2),
        ),
      ),
    );
  }


  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Padding(
          padding:
              EdgeInsets.symmetric(vertical: mq.height * .04, horizontal: mq.width * .1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pick Profile Picture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),


              SizedBox(height: mq.height * .02),


              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImagePickerButton(
                    icon: 'assets/images/add_image.png',
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                  _buildImagePickerButton(
                    icon: 'assets/images/camera.png',
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildImagePickerButton({
    required String icon,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple.shade100,
        shape: const CircleBorder(),
        padding: EdgeInsets.all(mq.width * .06),
        shadowColor: Colors.deepPurple,
        elevation: 5,
      ),
      child: Image.asset(icon, width: mq.width * .12),
    );
  }


  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image =
        await picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      log('Image Path: ${image.path}');
      setState(() => _image = image.path);
      APIs.updateProfilePicture(File(_image!));
      if (mounted) Navigator.pop(context);
    }
  }
}


