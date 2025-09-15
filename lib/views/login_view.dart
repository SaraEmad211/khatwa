

// ignore_for_file: file_names, avoid_print, use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:session3/models/DialogResult.dart';
import 'package:session3/package/showCustomDialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:session3/repository/firebase/repo_firebaseAuth.dart';
import 'package:session3/view%20models/Login_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {

    final TextEditingController email=TextEditingController();
  final TextEditingController password=TextEditingController();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

     var loginViewModel=LoginViewModel(Authfirebase_repo());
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
                    loginViewModel.appName,
                    style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold, color:Colors.deepPurple
),
                  ),
                ),
                Center(
                  child: Logo(screenWidth,loginViewModel),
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

                login(context, screenWidth, screenHeight,loginViewModel),
               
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

  MaterialButton login (BuildContext context, double screenWidth, double screenHeight,LoginViewModel loginViewModel) {
    return MaterialButton(
                onPressed: () async{
DialogResult result= await loginViewModel.login(email.text,password.text);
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
if(type == DialogType.success){
Navigator.of(context).pushReplacementNamed("MainNavigationScreen");
}
else{
   showCustomDialog(
  context: context,
  title: result.title,
  desc: result.message,
  type: type,
  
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


Container Logo(double screenWidth, LoginViewModel loginViewModel) {
  return Container(
    width: screenWidth * 0.5,
    height: screenWidth * 0.5,
    decoration: BoxDecoration(
      color:  const Color(0xffE9E6FB),
      borderRadius: BorderRadius.circular(100),
    ),
    child: Image.asset(
    loginViewModel.appLogoPath,
      fit: BoxFit.cover, 
    ),
  );
}
}

class Forget_Password_button extends StatelessWidget {
   Forget_Password_button({
    super.key,
    required this.email
  });

  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
     LoginViewModel loginViewModel=LoginViewModel(Authfirebase_repo());
    return InkWell(
      child: Container(
        alignment: Alignment.topRight,
        child: Text("Forget Password?"),
      ),
      onTap: () async{
        DialogResult result =await loginViewModel.forgetPass(email.text);
print("result:${result.status}");
final typeMap = {
  Status.success: DialogType.success,
  Status.error: DialogType.error,
  Status.empty: DialogType.warning,
};

DialogType type = typeMap[result.status] ?? DialogType.warning;


     showCustomDialog(
  context: context,
  title: result.title,
  desc: result.message,
  type: type
);

    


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

