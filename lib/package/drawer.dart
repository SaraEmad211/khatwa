import 'dart:convert';
import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';



Widget dr_awer (context)  {
  
  
  
  
  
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
    return null;
  }
}
  File? imageFile;
Future<void> pickImage(ImageSource source) async {
  final ImagePicker picker = ImagePicker();
  final XFile? photo = await picker.pickImage(
    source: source,
    maxWidth:  100.w,
    maxHeight: 200.h,
    imageQuality: 50,
  );


  if (photo != null) {
    imageFile = File(photo.path);

    try {
      final imageUrl = await uploadImageToCloudinary(imageFile!);

      if (imageUrl != null) {
        final String userId = FirebaseAuth.instance.currentUser!.uid;

      
        await FirebaseFirestore.instance.collection("users").doc(userId).update({
          'imageUrl': imageUrl,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Image uploaded successfully✅")),
        );
      }

    } catch (e, st) {
      print("🔥 Exception during upload: $e");
      print("📌 Stack trace:\n$st");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred while uploading the image❌")),
      );
    }
  } else {
    print("❌ No photo was picked.");
  }
}



final String userId = FirebaseAuth.instance.currentUser!.uid;
final userStream = FirebaseFirestore.instance.collection("users").doc(userId).snapshots();


  
return 
       Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
           
           StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
  stream: userStream,

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return DrawerHeader(
                decoration: BoxDecoration(color: Colors.deepPurple),
               
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.data() == null) {
              return Container(
                decoration: BoxDecoration(color: Colors.deepPurple),
                child:   Column(children: [
            Icon(Icons.person),
                                 Text("Unknown user", style: TextStyle(color: Colors.white, fontSize: 24),
                                 ),
],) ,
              );
         
            }

            final userData = snapshot.data!.data()!;
            return Container(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: 
              Column(children: [
                SizedBox(height: 50.h,),
Stack(
    alignment: Alignment.center,
  children: [
  //InvertedRing(size: 140, color: Colors.deepPurple), 
    buildProfilePicture(
      userData["imageUrl"],
      () => pickImage(ImageSource.gallery),
    ),
  ],
),
              Text(
                userData["username"] ?? "No Username",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),                                
],) ,
            );
          },
        ),
         
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Profile'),
              onTap: () {
Navigator.of(context).pushNamedAndRemoveUntil("Profile",(route)=>false);
        },
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text('Dashboard'),
              onTap: () {
Navigator.of(context).pushNamedAndRemoveUntil("Dashboard",(route)=>false);
        },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Sign out'),
              onTap: () async{
                await FirebaseAuth.instance.signOut();
GoogleSignIn googlesignin=GoogleSignIn ();
googlesignin.disconnect();
  Navigator.of(context).pushNamedAndRemoveUntil ("Login" ,(route)=>false);   
              },
            ),
          ],
        ),
      );

}

Widget buildProfilePicture(String? imageUrl, VoidCallback onCameraTap) {
  return Stack(
    children: [
      
      CircleAvatar(
         radius: 55.r,
        backgroundImage: imageUrl != null && imageUrl.isNotEmpty
            ? NetworkImage(imageUrl)
            : AssetImage("assets/default_profile.png") as ImageProvider,
        backgroundColor: Colors.grey[200],
      ),
    
    ],
  );
}
// class InvertedRingPainter extends CustomPainter {
//   final Color color;

//   InvertedRingPainter({required this.color});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final outerRadius = size.width / 2;
//     final innerRadius = size.width / 4;
//     final center = Offset(size.width / 2, size.height / 2);

//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.fill;

  
//     canvas.drawCircle(center, outerRadius, paint);

//     final clearPaint = Paint()
//       ..blendMode = BlendMode.clear;

//     canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
//     canvas.drawCircle(center, outerRadius, paint);
//     canvas.drawCircle(center, innerRadius, clearPaint);
//     canvas.restore();
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

// class InvertedRing extends StatelessWidget {
//   final double size;
//   final Color color;

//   const InvertedRing({
//     super.key,
//     this.size = 150,
//     this.color = Colors.deepPurple,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: CustomPaint(
//         painter: InvertedRingPainter(color: color),
//       ),
//     );
//   }
// }
