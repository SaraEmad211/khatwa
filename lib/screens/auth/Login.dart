

// ignore_for_file: file_names, avoid_print, use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/showCustomDialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {




    final TextEditingController email=TextEditingController();
  final TextEditingController password=TextEditingController();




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
                                 SizedBox(height: screenHeight * 0.05),

                Center(
                  child: Text(
                    "Login",
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold ,  color:Colors.deepPurple,
),
                  ),
                ),
                //SizedBox(height: screenHeight * 0.05),
                Text("Email", style: TextStyle(fontWeight: FontWeight.bold,color: const Color.fromARGB(255, 62, 4, 96))),
                SizedBox(
                  width: screenWidth * 0.9,
                  child: text_form_field_email(email: email),
                ),
                SizedBox(height: screenHeight * 0.03),

                Text("Password", style: TextStyle(fontWeight: FontWeight.bold,color: const Color.fromARGB(255, 62, 4, 96))),
                SizedBox(
                  width: screenWidth * 0.9,
                  child: text_form_field_pass(password: password),
                ),
                
                Forget_Password_button(email: email),
                SizedBox(height: screenHeight * 0.03),

                Login(context, screenWidth, screenHeight),
               
                 Row(
                  mainAxisAlignment: MainAxisAlignment.center,
   children: [
     Text(
                                "Don't have an Account?  ",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  color: Colors.black
                                ),
                              ),
                                register(context)
   ],
 ),

              ],
            ),
          ],
        ),
      ),
    );
  }

  MaterialButton Login(BuildContext context, double screenWidth, double screenHeight) {
    return MaterialButton(
                onPressed: () async{
                  try {
                    if (email.text.isEmpty || password.text.isEmpty) {
 showCustomDialog(
  context: context,
  title: "Missing Data",
  desc: "Please fill in both email and password.",
  type: DialogType.warning,
);



  return;
}
final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: email.text,
  password: password.text
  
);


  if(credential.user!.emailVerified) Navigator.of(context).pushReplacementNamed("MainNavigationScreen");

else{ showCustomDialog(
  context: context,
  title: "Email Not Verified",
  desc: "Please verify your email before logging in.",
  type: DialogType.warning,
);
}
} 
on FirebaseAuthException  {


  

   showCustomDialog(
  context: context,
  title: "Login Error",
  desc: "An unknown user.",
  type: DialogType.error,
);

  
}


                }

             ,   
                child: Container(
                  width: screenWidth * 0.99,
                  height: screenHeight * 0.05,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color:Colors.deepPurple,
                  ),
                  child: Center(
                    child: Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                              color: Colors.white
                      ),
                    ),
                  ),
                ),
              );
  }


  MaterialButton register(BuildContext context) {
    return MaterialButton(
           padding: EdgeInsets.zero, 
  minWidth: 0,     
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed("SignUp");
                },
                                child:Text(
                              "register",
                               style: TextStyle(
      fontSize: 15.sp,
      fontWeight: FontWeight.bold,
      color: Colors.deepPurple,
      decoration: TextDecoration.underline,
    ),
                            ),);
  }


Container Logo(double screenWidth) {
  return Container(
    width: screenWidth * 0.5,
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
}

class Forget_Password_button extends StatelessWidget {
  const Forget_Password_button({
    super.key,
    required this.email,
  });

  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: Container(
        alignment: Alignment.topRight,
        child: Text("Forget Password?"),
      ),
      onTap: () async{
    if(email.text==""){
     showCustomDialog(
  context: context,
  title: "Empty Email",
  desc: "Please enter a correct email.",
  type: DialogType.error,
);

                return;
    }
    
        try {await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text);
         showCustomDialog(
  context: context,
  title: "Confirmation",
  desc: "A confirmation message has been sent. Please check your email.",
  type: DialogType.success,
);

                return;}
    catch(e){
    showCustomDialog(
  context: context,
  title: "Invalid Email",
  desc: "This email is invalid. Please enter a correct email.",
  type: DialogType.error,
);

    }
    }
      
    );
  }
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

