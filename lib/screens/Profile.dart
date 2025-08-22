import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:session3/package/drawer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  User? user = FirebaseAuth.instance.currentUser;

  bool isEditingName = false;
  bool isEditingPhone = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  File? imageFile;

  @override
  void initState() {
    super.initState();
    initializeUserData();
  }

  Future<void> initializeUserData() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    if (!doc.exists) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .set({
        'username': user!.displayName ?? '',
        'phone': '',
      });
    }
  }

  Future<String?> uploadImageToCloudinary(File imageFile) async {
    final cloudName = 'dkcf8dklr';
    final uploadPreset = 'session3';
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      ));

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      final jsonData = json.decode(responseData);
      return jsonData['secure_url'];
    } else {
      print('Upload failed: ${response.statusCode}');
      return null;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(
      source: source,
      maxWidth: 100.w,
      maxHeight: 200.h,
      imageQuality: 50,
    );

    if (photo != null) {
      imageFile = File(photo.path);

      try {
        final imageUrl = await uploadImageToCloudinary(imageFile!);

        if (imageUrl != null) {
          await FirebaseFirestore.instance
              .collection("users")
              .doc(user!.uid)
              .update({'imageUrl': imageUrl});

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image uploaded successfully✅")),
          );
        }
      } catch (e, st) {
        print("Exception during upload: $e\nStack trace:\n$st");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An error occurred while uploading the image❌")),
        );
      }
    }
  }

  void saveData() async {
    final Map<String, dynamic> updatedData = {};

    if (nameController.text.trim().isNotEmpty) {
      updatedData['username'] = nameController.text.trim();
    }

    if (phoneController.text.trim().isNotEmpty) {
      updatedData['phone'] = phoneController.text.trim();
    }

    if (updatedData.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .set(updatedData, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data saved ✅")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No data to save ❌")),
      );
    }

    setState(() {
      isEditingName = false;
      isEditingPhone = false;
    });
  }

  Widget buildEditableRow({
    required String label,
    required IconData icon,
    required String value,
    required bool isEditing,
    required TextEditingController controller,
    required VoidCallback onEdit,
    required VoidCallback onCancel,
    required VoidCallback onSave,
  }) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            Icon(icon, color: Colors.deepPurple),
            SizedBox(width: 12.w),
            Expanded(
              child: isEditing
                  ? TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: label,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                      ),
                    )
                  : RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                              text: "$label: ",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: Colors.black)),
                          TextSpan(
                              text: value,
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 16.sp,
                                  color: Colors.black87)),
                        ],
                      ),
                    ),
            ),
            isEditing
                ? Row(
                    children: [
                      IconButton(icon: Icon(Icons.check, color: Colors.green), onPressed: onSave),
                      IconButton(icon: Icon(Icons.close, color: Colors.red), onPressed: onCancel),
                    ],
                  )
                : IconButton(icon: Icon(Icons.edit, color: Colors.deepPurple), onPressed: onEdit),
          ],
        ),
      ),
    );
  }

  Widget buildProfilePicture(String? imageUrl, VoidCallback onCameraTap) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60.r,
          backgroundColor: Colors.deepPurple.withOpacity(0.2),
          child: CircleAvatar(
            radius: 56.r,
            backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                ? NetworkImage(imageUrl)
                : AssetImage("assets/default_profile.png") as ImageProvider,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 4,
          child: InkWell(
            onTap: onCameraTap,
            child: CircleAvatar(
              backgroundColor: Colors.deepPurple,
              radius: 18.r,
              child: Icon(Icons.camera_alt, size: 20, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String userId = FirebaseAuth.instance.currentUser!.uid;
    final userStream = FirebaseFirestore.instance.collection("users").doc(userId).snapshots();

    return Scaffold(
      endDrawer: dr_awer(context),
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed("MainNavigationScreen");
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_open, color: Colors.white),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: userStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError || !snapshot.hasData || snapshot.data!.data() == null) {
                        return const Center(child: Text("No user data found"));
                      }

                      final userData = snapshot.data!.data()!;
                      final name = userData['username'] ?? user!.displayName ?? 'No name';
                      final phone = (userData['phone']?.toString().isNotEmpty == true)
                          ? userData['phone']
                          : 'No number';
                      final email = user!.email ?? 'No email';

                      return Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipPath(
                                clipper: InwardCurveClipper(),
                                child: Container(
                                  height: 250.h,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.deepPurple, Colors.purpleAccent],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 90,
                                left: MediaQuery.of(context).size.width / 2 - 60,
                                child: buildProfilePicture(
                                  userData["imageUrl"],
                                  () => pickImage(ImageSource.gallery),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 40.h),
                          buildEditableRow(
                            label: "Name",
                            icon: Icons.person,
                            value: name,
                            isEditing: isEditingName,
                            controller: nameController,
                            onEdit: () {
                              nameController.text = name;
                              setState(() => isEditingName = true);
                            },
                            onCancel: () => setState(() => isEditingName = false),
                            onSave: saveData,
                          ),
                          buildEditableRow(
                            label: "Phone",
                            icon: Icons.phone,
                            value: phone,
                            isEditing: isEditingPhone,
                            controller: phoneController,
                            onEdit: () {
                              phoneController.text = phone;
                              setState(() => isEditingPhone = true);
                            },
                            onCancel: () => setState(() => isEditingPhone = false),
                            onSave: saveData,
                          ),
                          Card(
                            elevation: 2,
                            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                              child: Row(
                                children: [
                                  const Icon(Icons.email, color: Colors.deepPurple),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                              text: "Email: ",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16.sp,
                                                  color: Colors.black)),
                                          TextSpan(
                                              text: email,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: 16.sp,
                                                  color: Colors.black87)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.lock, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 30.h),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class InwardCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(size.width / 2, size.height - 140, size.width, size.height - 60);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
