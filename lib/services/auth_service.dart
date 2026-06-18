import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
      await cred.user?.sendEmailVerification().timeout(const Duration(seconds: 5));
      try {
        final fcmToken = await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 5));
        
        // Save user to Firestore instead of Realtime DB so Home can fetch it
        await FirebaseFirestore.instance.collection('users').doc(cred.user?.uid).set({
          'email': email,
          'displayName':
              displayName.isNotEmpty ? displayName : email.split('@')[0],
          'photoUrl': '',
          'bio': '',
          'fcmToken': fcmToken,
          'coins': 0, // Add default coins
          'createdAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 5));
      } catch (e) {
        print('Lỗi phụ khi tạo data user: $e');
      }
      return cred;
    } catch (e) {
      print('Lỗi đăng ký email: $e');
      throw Exception('Lỗi đăng ký: $e');
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    try {
      print('Bắt đầu xác thực email/pass...');
      final cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15), onTimeout: () {
        throw Exception('Quá thời gian xác thực tài khoản Firebase Auth');
      });
      
      print('Xác thực thành công. Lấy FCM Token...');
      try {
        final fcmToken = await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 5));
        if (fcmToken != null) {
          print('Lưu FCM Token vào Realtime Database...');
          await _database.child('users/${cred.user?.uid}/fcmToken').set(fcmToken).timeout(const Duration(seconds: 5));
        }
      } catch (e) {
        print('Lỗi khi lấy/lưu FCM Token (bỏ qua): $e');
      }
      
      print('Đăng nhập hoàn tất: ${cred.user?.uid}');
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
