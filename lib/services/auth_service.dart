import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<UserCredential> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.sendEmailVerification();
      final fcmToken = await FirebaseMessaging.instance.getToken();
      await _database.child('users/${cred.user?.uid}').set({
        'email': email,
        'displayName':
            displayName.isNotEmpty ? displayName : email.split('@')[0],
        'photoUrl': '',
        'bio': '',
        'fcmToken': fcmToken,
        'createdAt': ServerValue.timestamp,
      });
      return cred;
    } catch (e) {
      print('Lỗi đăng ký email: $e');
      throw Exception('Lỗi đăng ký: $e');
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final fcmToken = await FirebaseMessaging.instance.getToken();
      await _database.child('users/${cred.user?.uid}/fcmToken').set(fcmToken);
      print('Đăng nhập thành công: ${cred.user?.uid}');
      return cred;
    } catch (e) {
      print('Lỗi đăng nhập: $e');
      throw Exception('Lỗi đăng nhập: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await auth.signOut();
      print('Đăng xuất thành công');
    } catch (e) {
      print('Lỗi đăng xuất: $e');
      throw Exception('Lỗi đăng xuất: $e');
    }
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> updates) async {
    try {
      await _database.child('users/$uid').update(updates);
      print('Cập nhật hồ sơ thành công');
    } catch (e) {
      print('Lỗi cập nhật hồ sơ: $e');
      throw Exception('Lỗi cập nhật hồ sơ: $e');
    }
  }
}
