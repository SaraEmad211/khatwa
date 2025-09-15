import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:session3/models/AppUser.dart';
import 'package:session3/models/DialogResult.dart';
import 'package:session3/repository/repository.dart';
import 'package:session3/views/signup_view.dart';

class Authfirebase_repo implements AuthRepository{
  var auth=FirebaseAuth.instance;
 

  @override
  Future<String?> forgetPassword(String email) async {
  try {
    await auth.sendPasswordResetEmail(email: email);
    return "done";
  } on FirebaseAuthException catch(e)  {
  print("Error code: ${e.code}");
    print("Error message: ${e.message}");
      return null;
    
  } }

  @override
  Future<AppUser?> login(String email, String password) async {
    
    final credential = await auth.signInWithEmailAndPassword(
  email: email,
  password: password
  );
  var user =credential.user;
  if (user == null) return null;
  await user.reload();
  user = auth.currentUser;
  return AppUser(uid: user!.uid, email: user.email ?? "", isEmailVerified: user.emailVerified);
  }
  
  @override
  Future<DialogResult?> signup(String email, String password, String username) async {
    // TODO: implement signup
    try{final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: email,
  password: password,
);
await credential.user?.sendEmailVerification();
 await FirebaseFirestore.instance
        .collection("users")
        .doc(credential.user!.uid)
        .set({
      "username": username,
      "email": email,
      "uid": credential.user!.uid,
    });
      return DialogResult(title: "Great", message: "Account created successfully! We've sent a verification email to your inbox. Please verify your email, then log in.", status: Status.success);

}
on FirebaseAuthException catch (e) {
  if (e.code == 'weak-password') {

return DialogResult(title: 'Weak Password', message: 'The password provided is too weak.', status: Status.error);
  } else if (e.code == 'email-already-in-use') {

return DialogResult(title:  'Email Already Exists', message: 'An account already exists for that email. If you forgot your password, click "Forget Password".', status: Status.error);
  }
 

} catch (e) {
  return DialogResult(title: "Sign up Error", message: "try again later or contact with the Developer \n sara.emad2021@gmail.com \n 01206941429", status: Status.error);
}

  }
  
  @override
  Future<bool> signin_With_Google() async {
    // TODO: implement signup_With_Google
try {

    var userCredential = await signInWithGoogle();
    if(userCredential!=null)return true;
    else {return false;}
  } catch (e) {
    print("Error signing in with Google: $e");
    return false;
  }
  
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
}

