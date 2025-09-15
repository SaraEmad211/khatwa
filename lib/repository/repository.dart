import 'package:session3/models/AppUser.dart';
import 'package:session3/models/DialogResult.dart';



abstract class AuthRepository {
  Future<AppUser?> login(String email, String password);
  Future<String?> forgetPassword(String email);
  Future<DialogResult?> signup (String email,String password,String username);
   Future<bool> signin_With_Google ();

}
