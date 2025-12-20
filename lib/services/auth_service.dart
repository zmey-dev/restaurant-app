import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<Map<String, dynamic>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('🔵 Starting login for: $email');

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('✅ Login successful for: ${result.user?.email}');

      return {
        'success': true,
        'user': result.user,
        'message': 'Inicio de sesión exitoso',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String message = _getErrorMessage(e.code);
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {
        'success': false,
        'message': 'Error inesperado: ${e.toString()}',
      };
    }
  }

  // Register with email and password
  Future<Map<String, dynamic>> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String lastName,
    required String phone,
    required String birthday,
    required String gender,
  }) async {
    try {
      print('🔵 Starting registration for: $email');

      // Create user with email and password
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('✅ User created in Firebase Auth');

      User? user = result.user;

      if (user != null) {
        // Update display name (non-blocking)
        try {
          await user.updateDisplayName('$name $lastName');
          print('✅ Display name updated');
        } catch (e) {
          print('⚠️ Could not update display name: $e');
        }

        // Try to create user document in Firestore (non-blocking)
        try {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': email.trim(),
            'name': name,
            'lastName': lastName,
            'phone': phone,
            'birthday': birthday,
            'gender': gender,
            'loyaltyPoints': 0,
            'userCode': 'PG${user.uid.substring(0, 8).toUpperCase()}',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }).timeout(const Duration(seconds: 10));
          print('✅ User document created in Firestore');
        } catch (e) {
          print('⚠️ Could not create Firestore document: $e');
          // Continue anyway - user is already registered in Auth
        }

        print('✅ Registration completed successfully');

        return {
          'success': true,
          'user': user,
          'message': 'Registro exitoso',
        };
      } else {
        print('❌ User is null after creation');
        return {
          'success': false,
          'message': 'Error al crear usuario',
        };
      }
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String message = _getErrorMessage(e.code);
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {
        'success': false,
        'message': 'Error inesperado: ${e.toString()}',
      };
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Delete user account
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        return {
          'success': false,
          'message': 'No hay usuario autenticado',
        };
      }

      String uid = user.uid;

      // Delete user document from Firestore
      await _firestore.collection('users').doc(uid).delete();
      print('✅ User document deleted from Firestore');

      // Delete user from Firebase Auth
      await user.delete();
      print('✅ User deleted from Firebase Auth');

      return {
        'success': true,
        'message': 'Cuenta eliminada exitosamente',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String message = _getErrorMessage(e.code);
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('❌ Error deleting account: $e');
      return {
        'success': false,
        'message': 'Error al eliminar la cuenta: ${e.toString()}',
      };
    }
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword({
    required String email,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {
        'success': true,
        'message': 'Correo de recuperación enviado',
      };
    } on FirebaseAuthException catch (e) {
      String message = _getErrorMessage(e.code);
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error inesperado: ${e.toString()}',
      };
    }
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update user data
  Future<bool> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).update(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get error message in Spanish
  String _getErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'La contraseña es muy débil. Debe tener al menos 6 caracteres.';
      case 'email-already-in-use':
        return 'Este correo electrónico ya está registrado.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'user-not-found':
        return 'No existe una cuenta con este correo electrónico.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Inténtalo de nuevo más tarde.';
      case 'operation-not-allowed':
        return 'Operación no permitida.';
      case 'invalid-credential':
        return 'Credenciales inválidas. Verifica tu correo y contraseña.';
      default:
        return 'Error al procesar la solicitud. Código: $code';
    }
  }
}
