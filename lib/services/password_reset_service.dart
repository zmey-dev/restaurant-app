import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PasswordResetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Generate a random 4-digit code
  String _generateVerificationCode() {
    final random = Random();
    final code = random.nextInt(9000) + 1000; // Generates number between 1000 and 9999
    return code.toString();
  }

  // Check if email exists in users collection
  Future<bool> checkEmailExists(String email) async {
    try {
      print('🔵 Checking if email exists: $email');

      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      final exists = querySnapshot.docs.isNotEmpty;
      print(exists ? '✅ Email found in database' : '❌ Email not found');

      return exists;
    } catch (e) {
      print('❌ Error checking email: $e');
      return false;
    }
  }

  // Send verification code (stores in Firestore)
  Future<Map<String, dynamic>> sendVerificationCode(String email) async {
    try {
      print('🔵 Starting verification code process for: $email');

      // Check if email exists
      final emailExists = await checkEmailExists(email);

      if (!emailExists) {
        print('❌ Email not found in database');
        return {
          'success': false,
          'message': 'No existe una cuenta con este correo electrónico.',
        };
      }

      // Generate verification code
      final code = _generateVerificationCode();
      print('🔵 Generated verification code: $code');

      // Store verification code in Firestore
      await _firestore.collection('password_resets').add({
        'email': email.trim(),
        'code': code,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(minutes: 15)),
        ),
        'verified': false,
      });

      print('✅ Verification code stored in Firestore');

      // In a real app, you would send the code via email here
      // For now, we'll print it to console for testing
      print('📧 VERIFICATION CODE (for testing): $code');
      print('⚠️ In production, send this code via email to: $email');

      return {
        'success': true,
        'message': 'Código de verificación enviado.',
        'code': code, // Remove this in production!
      };
    } catch (e) {
      print('❌ Error sending verification code: $e');
      return {
        'success': false,
        'message': 'Error al enviar el código de verificación.',
      };
    }
  }

  // Verify the code entered by user
  Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    try {
      print('🔵 Verifying code for email: $email');
      print('🔵 Code entered: $code');

      // Simplified query - only filter by email to avoid index requirement
      final querySnapshot = await _firestore
          .collection('password_resets')
          .where('email', isEqualTo: email.trim())
          .get();

      if (querySnapshot.docs.isEmpty) {
        print('❌ No verification code found');
        return {
          'success': false,
          'message': 'No se encontró un código de verificación.',
        };
      }

      // Filter and sort in memory to avoid complex index
      final unverifiedDocs = querySnapshot.docs
          .where((doc) => doc.data()['verified'] == false)
          .toList();

      if (unverifiedDocs.isEmpty) {
        print('❌ No unverified codes found');
        return {
          'success': false,
          'message': 'No se encontró un código de verificación válido.',
        };
      }

      // Sort by createdAt manually
      unverifiedDocs.sort((a, b) {
        final aTime = (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
        final bTime = (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
        return bTime.compareTo(aTime); // descending
      });

      final doc = unverifiedDocs.first;
      final data = doc.data();
      final storedCode = data['code'] as String;
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();

      print('🔵 Stored code: $storedCode');
      print('🔵 Expires at: $expiresAt');

      // Check if code is expired
      if (DateTime.now().isAfter(expiresAt)) {
        print('❌ Verification code expired');
        return {
          'success': false,
          'message': 'El código ha expirado. Solicita uno nuevo.',
        };
      }

      // Check if code matches
      if (storedCode != code.trim()) {
        print('❌ Invalid verification code');
        return {
          'success': false,
          'message': 'Código de verificación incorrecto.',
        };
      }

      // Mark code as verified
      await doc.reference.update({
        'verified': true,
        'verifiedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Code verified successfully');

      return {
        'success': true,
        'message': 'Código verificado correctamente.',
      };
    } catch (e) {
      print('❌ Error verifying code: $e');
      return {
        'success': false,
        'message': 'Error al verificar el código.',
      };
    }
  }

  // Resend verification code
  Future<Map<String, dynamic>> resendVerificationCode(String email) async {
    try {
      print('🔵 Resending verification code for: $email');

      // Invalidate old codes
      final oldCodes = await _firestore
          .collection('password_resets')
          .where('email', isEqualTo: email.trim())
          .where('verified', isEqualTo: false)
          .get();

      for (var doc in oldCodes.docs) {
        await doc.reference.update({'verified': true}); // Mark as used
      }

      // Send new code
      return await sendVerificationCode(email);
    } catch (e) {
      print('❌ Error resending verification code: $e');
      return {
        'success': false,
        'message': 'Error al reenviar el código.',
      };
    }
  }

  // Send Firebase Auth password reset email
  Future<Map<String, dynamic>> sendFirebasePasswordResetEmail(String email) async {
    try {
      print('🔵 Sending Firebase password reset email to: $email');

      // Check if email exists first
      final emailExists = await checkEmailExists(email);
      if (!emailExists) {
        return {
          'success': false,
          'message': 'No existe una cuenta con este correo electrónico.',
        };
      }

      await _auth.sendPasswordResetEmail(email: email.trim());

      print('✅ Password reset email sent successfully');

      return {
        'success': true,
        'message': 'Se ha enviado un enlace de recuperación a tu correo electrónico.',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');

      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No existe una cuenta con este correo electrónico.';
          break;
        case 'invalid-email':
          message = 'El correo electrónico no es válido.';
          break;
        case 'too-many-requests':
          message = 'Demasiados intentos. Intenta más tarde.';
          break;
        default:
          message = 'Error al enviar el correo. Intenta de nuevo.';
      }

      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('❌ Error sending password reset email: $e');
      return {
        'success': false,
        'message': 'Error al enviar el correo de recuperación.',
      };
    }
  }
}