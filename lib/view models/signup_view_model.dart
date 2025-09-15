
import 'package:session3/models/DialogResult.dart';
import 'package:session3/repository/repository.dart';

class SignupViewModel{
String appName ="Khatwa | خطوة";
String appLogoPath="assets/logo_khatwa.png";
bool weak_pass= false;
final AuthRepository _repository;

SignupViewModel(this._repository);
bool isPasswordStrong(String password) {
  final passwordRegex = RegExp(
    r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#\$%^&*])[A-Za-z0-9!@#\$%^&*]{8,}$'
  );
  return passwordRegex.hasMatch(password);
}
createaccount(String email,String password,String username) async {
  DialogResult? signup_res;

   if (email.isEmpty || password.isEmpty || username.isEmpty) {
    signup_res= DialogResult(
    message: "Please fill in all the fields.",
    title: "Missing Fields",
    status: Status.error,
  );

}
if (!isPasswordStrong(password)) {
  return;
}

signup_res= await _repository.signup(email, password, username);

return signup_res;

}
Future<bool> Signin_WithGoogle () async {
return await _repository.signin_With_Google();
}

}

