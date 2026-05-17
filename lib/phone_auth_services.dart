import 'package:firebase_auth/firebase_auth.dart';

class PhoneAuthServices {
  FirebaseAuth auth = FirebaseAuth.instance;
  void sendOTP() async {
    await auth.verifyPhoneNumber(
      verificationCompleted: (PhoneAuthCredential credential) async {
        await auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        print(e.message);
      },
      codeSent: (String verificationId, int? resendToken) {
        print('OTP sent');
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  void verifyOTP(String verificationId, String smscode) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smscode,
    );
    await FirebaseAuth.instance.signInWithCredential(credential);
  }
}
