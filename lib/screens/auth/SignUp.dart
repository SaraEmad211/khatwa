// ignore_for_file: file_names, use_build_context_synchronously, avoid_print

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/showCustomDialog.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController email=TextEditingController();
  final TextEditingController password=TextEditingController();
    final TextEditingController username=TextEditingController();
    bool weak_pass=false;
bool isPasswordStrong(String password) {
  final passwordRegex = RegExp(
    r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#\$%^&*])[A-Za-z0-9!@#\$%^&*]{8,}$'
  );
  return passwordRegex.hasMatch(password);
}
@override
void initState() {
  super.initState();
  password.addListener(() {
    final isStrong = isPasswordStrong(password.text);
    if (weak_pass != !isStrong) {
      setState(() {
        weak_pass = !isStrong;
      });
    }
  });
}

@override
void dispose() {
  email.dispose();
  password.dispose();
  username.dispose();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SizedBox(height: screenHeight * 0.05),
                   Center(
                  child: Text(
                    "Khatwa | خطوة",
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold, color:Colors.deepPurple
),
                  ),
                ),
                Center(
                                   child: Logo(screenWidth),

                ),
                // SizedBox(height: screenHeight * 0.025),
                Center(
                  child: Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold, color:Colors.deepPurple,
),
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
               // Text("User Name", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(
                  width: screenWidth * 0.9,
                  child: TextFormField_username(username: username),
                ),
              //  SizedBox(height: screenHeight * 0.03),
                 SizedBox(height: screenHeight * 0.005),

              //  Text("Email", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(
                  width: screenWidth * 0.9,
                  child:text_form_field_email(email: email)
                ),
                       //         Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
                 SizedBox(height: screenHeight * 0.005),

                  SizedBox(
                  width: screenWidth * 0.9,
                  child: text_form_field_pass(password: password)
                ),
               if (weak_pass)
  Padding(
    padding: const EdgeInsets.only(top: 8.0),
    child: Text(
      "Password must be at least 8 characters,\ninclude an uppercase letter, a number, and a special character.",
      style: TextStyle(
        color: Colors.red,
        fontSize: 12.sp,
      ),
    ),
  ),

                SizedBox(height: screenHeight * 0.03),

                MaterialButton(
                  onPressed: () async{

                   
try {
   if (email.text.isEmpty || password.text.isEmpty || username.text.isEmpty) {
  showCustomDialog(
  context: context,
  type: DialogType.warning,
  title: "Missing Fields",
  desc: "Please fill in all the fields.",
);

  return;
}
if (!isPasswordStrong(password.text)) {
 
  return;
}

final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: email.text,
  password: password.text,
);
await credential.user?.sendEmailVerification();
  await FirebaseFirestore.instance
        .collection("users")
        .doc(credential.user!.uid)
        .set({
      "username": username.text,
      "email": email.text,
      "uid": credential.user!.uid,
    });

Navigator.of(context).pushReplacementNamed("Login");
} on FirebaseAuthException catch (e) {
  if (e.code == 'weak-password') {
      showCustomDialog(
  context: context,
  type: DialogType.error,
  title: 'Weak Password',
  desc: 'The password provided is too weak.',
);

  } else if (e.code == 'email-already-in-use') {
    print('The account already exists for that email.');
    showCustomDialog(
  context: context,
  type: DialogType.error,
  title: 'Email Already Exists',
  desc: 'An account already exists for that email. If you forgot your password, click "Forget Password".',
);

  }
 

} catch (e) {
  print(e);
}

                  },
                  child: Container(
                    width: screenWidth * 0.9,
                    height: screenHeight * 0.05,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                    color:Colors.deepPurple,
                    ),
                    child: Center(
                      child: Text(
                        "Create account",
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                                color: Colors.white
                        ),
                      ),
                    ),
                  ),
                ),
                    Center(child: Text("- OR -")),
               sign_with_google(context, screenWidth, screenHeight),
           
                 Row(
                  mainAxisAlignment: MainAxisAlignment.center,
   children: [
     Text(
                                "already have an Account?  ",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  color: Colors.black
                                ),
                              ),
                               SizedBox(width: 2.h),
                                  MaterialButton(
                                      padding: EdgeInsets.zero, 
  minWidth: 0,     
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed("Login");
                  },
                                  child:Text(
                                "Login",
                                                      style: TextStyle(
      fontSize: 15.sp,
      fontWeight: FontWeight.bold,
      color: Colors.deepPurple,
      decoration: TextDecoration.underline,
    ),
                              ),)
   ],
 ),

              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TextFormField_username extends StatelessWidget {
  final TextEditingController username;
  const TextFormField_username({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: username,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        hintText: "User Name",
            hintStyle: TextStyle(color: Colors.purple),
        prefixIcon: Icon(Icons.person, color: Colors.deepPurple),
      ),
    );
  }
}


Container Logo(double screenWidth) {
  return Container(
    width: screenWidth * 0.55,
    height: screenWidth * 0.5,
    decoration: BoxDecoration(
      color:  const Color(0xffE9E6FB),
      borderRadius: BorderRadius.circular(100),
    ),
    child: Image.asset(
      "assets/logo_khatwa.png",
      fit: BoxFit.cover, 
    ),
  );
}
 class text_form_field_pass extends StatefulWidget {
  final TextEditingController password;

  const text_form_field_pass({super.key, required this.password});

  @override
  State<text_form_field_pass> createState() => _text_form_field_passState();
}
class _text_form_field_passState extends State<text_form_field_pass> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.password,
      obscureText: _obscureText,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        hintText: "Password",
        hintStyle: TextStyle(color: Colors.purple),
        prefixIcon: Icon(Icons.key, color: Colors.deepPurple),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.deepPurple,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        ),
      ),
    );
  }
}


class text_form_field_email extends StatelessWidget {
  const text_form_field_email({
    super.key,
    required this.email,
  });

  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: email,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        hint: Text("Email", style: TextStyle(color: Colors.purple)),
    
        prefixIcon: Icon(Icons.email,color: Colors.deepPurple,),
      ),
    );
  }
}

  MaterialButton sign_with_google(BuildContext context, double screenWidth, double screenHeight) {
    return MaterialButton(
              onPressed: () async {
  try {

    var userCredential = await signInWithGoogle();
    if(userCredential!=null)Navigator.of(context).pushReplacementNamed("MainNavigationScreen");
  } catch (e) {
    print("Error signing in with Google: $e");
  }
},

                child: Container(
                  width: screenWidth * 0.9,
                  height: screenHeight * 0.05,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Color(0xffFFFFFF),
                      border: Border.all(
    color: Colors.purple,
    width: 1.5.w, 
  ),
                  ),
                  child: Padding(
                    padding:  EdgeInsets.only(left: screenWidth*0.06),
                    child: Row(
                      children: [
                        Text(
                          "Countinue with Google ",
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple
                          ),
                        ),
                        Image.asset("assets/icons8-google-30.png")


                        ,
                    
                      ],
                    ),
                  ),
                ),
              );
  }
Future<UserCredential?> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

  if (googleUser == null) {
    print('User canceled Google Sign-In');
    return null;
  }

  final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );
  final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

  if (userCredential.additionalUserInfo!.isNewUser) {
    final user = userCredential.user;

    await FirebaseFirestore.instance.collection("users").doc(user!.uid).set({
      "name": user.displayName,
      "email": user.email,
      "photo": user.photoURL,
    });
  }
  return userCredential;
}
