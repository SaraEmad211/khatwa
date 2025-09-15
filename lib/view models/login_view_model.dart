import 'package:firebase_auth/firebase_auth.dart';
import 'package:session3/models/DialogResult.dart';
import 'package:session3/repository/repository.dart';


class LoginViewModel{
  
String appName ="Khatwa | خطوة";
String appLogoPath="assets/logo_khatwa.png";
final AuthRepository _repository;

  LoginViewModel(this._repository);
 Future<DialogResult> login (String email, String password) async {
  if (email.isEmpty || password.isEmpty) {
      return DialogResult(title: "Missing Data", message: "Please enter both email and password", status: Status.empty);
    }
  try{
     var user =await _repository.login(email, password);
        if (user == null) {
      return DialogResult(title: "wrong data", message: "Wrong Email or Password . if you fogot your password click forget password", status: Status.error);
    } else if (!user.isEmailVerified) {

      return DialogResult(title: "Email Not Verified", message: "Please verify your email before logging in", status: Status.error);
    } else {
  return DialogResult(title: "success", message: "Login successful", status: Status.success);
    }
  }
  on FirebaseException{
      return DialogResult(title: "wrong data", message: "Wrong Email or Password . if you fogot your password click forget password", status: Status.error);

  }
 

}
Future<DialogResult> forgetPass(String email) async {
  try {
    if (email == "") {
      return DialogResult(
        title: "Empty Email",
        message: "Please enter a correct email.",
        status: Status.empty,
      );
    }

    var result = await _repository.forgetPassword(email);

    if (result == null) {
      return DialogResult(
        title: "Invalid Email",
        message: "Please enter a correct email.",
        status: Status.error,
      );
    } else {
      return DialogResult(
        title: "Confirmation",
        message: "If an account exists for this email, a reset link has been sent.",
        status: Status.success,
      );
    }
  } catch (e) {
    // أي Exception unexpected
    return DialogResult(
      title: "Error",
      message: "Something went wrong: $e",
      status: Status.error,
    );
  }
}

//  forgetPass (String email) async {
//   if(email==""){   return DialogResult(
//     title:"Empty Email",
//         message: "Please enter a correct email.",
//         status: Status.empty,
//       );}
   
//   var result=await _repository.forgetPassword(email);
//   if(result==null){
//     return DialogResult(
//   title: "Invalid Email",
//         message: "Please enter a correct email.",
//         status: Status.error,
//       );
//   }
//   else{
// return DialogResult(
//   title:"Confirmation",
//         message: "If an account exists for this email, a reset link has been sent.",
//         status: Status.success,
//       );
//   }



// }
}