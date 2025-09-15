// ignore_for_file: file_names, use_build_context_synchronously, avoid_print

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:session3/models/DialogResult.dart';
import 'package:session3/package/showCustomDialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:session3/repository/firebase/repo_firebaseAuth.dart';
import 'package:session3/view%20models/signup_view_model.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final TextEditingController email=TextEditingController();
  final TextEditingController password=TextEditingController();
    final TextEditingController username=TextEditingController();
     final SignupViewModel _SignupViewModel =SignupViewModel(Authfirebase_repo());

@override
void initState() {
  super.initState();
  password.addListener(() {
    final isStrong = _SignupViewModel.isPasswordStrong(password.text);
    if (_SignupViewModel.weak_pass != !isStrong) {
      setState(() {
        _SignupViewModel.weak_pass = !isStrong;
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
                   Center(
                  child: Text(
                    _SignupViewModel.appName,
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold, color:Colors.deepPurple
),
                  ),
                ),
                Center(
                                   child: Logo(screenWidth,_SignupViewModel),

                ),
                Center(
                  child: Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold, color:Colors.deepPurple,
),
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
                SizedBox(
                  width: screenWidth * 0.9,
                  child: TextFormField_username(username: username),
                ),
                 SizedBox(height: screenHeight * 0.005),

                SizedBox(
                  width: screenWidth * 0.9,
                  child:text_form_field_email(email: email)
                ),
                 SizedBox(height: screenHeight * 0.005),

                  SizedBox(
                  width: screenWidth * 0.9,
                  child: text_form_field_pass(password: password)
                ),
               if (_SignupViewModel.weak_pass)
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
final result = await _SignupViewModel.createaccount(
  email.text,
  password.text,
  username.text,
);
DialogType type= DialogType.warning ;
  switch (result.status) {
    case Status.success:
      type = DialogType.success;
      break;
    case Status.empty:
      type = DialogType.warning;
      break;
    case Status.error:
      type = DialogType.error;
      break;
  }
if (result != null) {
 
  if (type == DialogType.success) {
     showCustomDialog(
      context: context,
      type: type,
      title: result.title,
      desc: result.message,
      onOkPressed: (){
            Navigator.of(context).pushReplacementNamed("Login");

      }
      
    );
  } 
  else{
     showCustomDialog(
      context: context,
      type: type,
      title: result.title,
      desc: result.message,
      
      
    );
  }
  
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
               sign_with_google(context, screenWidth, screenHeight,_SignupViewModel),
           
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


Container Logo(double screenWidth, SignupViewModel _SignupViewModel) {
  return Container(
    width: screenWidth * 0.55,
    height: screenWidth * 0.5,
    decoration: BoxDecoration(
      color:  const Color(0xffE9E6FB),
      borderRadius: BorderRadius.circular(100),
    ),
    child: Image.asset(
      _SignupViewModel.appLogoPath,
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

  MaterialButton sign_with_google(BuildContext context, double screenWidth, double screenHeight,SignupViewModel _SignupViewModel) {
    return MaterialButton(
              onPressed: () async {
  bool res=await _SignupViewModel.Signin_WithGoogle();
  if(res) Navigator.of(context).pushReplacementNamed("MainNavigationScreen");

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

