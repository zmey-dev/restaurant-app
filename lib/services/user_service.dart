import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user UID
  String? get currentUserId => _auth.currentUser?.uid;

  // Get current user data
  Future<UserModel?> getCurrentUserData() async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        print('❌ No user is currently logged in');
        return null;
      }

      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        print('❌ User document does not exist');
        return null;
      }

      print('✅ User data loaded successfully');
      return UserModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Error loading user data: $e');
      return null;
    }
  }

  // Get user data by UID
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        print('❌ User document does not exist');
        return null;
      }

      return UserModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Error loading user data: $e');
      return null;
    }
  }

  // Stream of current user data
  Stream<UserModel?> getCurrentUserStream() {
    String? uid = currentUserId;
    if (uid == null) return Stream.value(null);

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  // Update user profile information
  Future<Map<String, dynamic>> updateUserProfile({
    String? name,
    String? lastName,
    String? phone,
    String? birthday,
    String? gender,
  }) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {
          'success': false,
          'message': 'No hay usuario autenticado',
        };
      }

      Map<String, dynamic> updateData = {};

      if (name != null) updateData['name'] = name;
      if (lastName != null) updateData['lastName'] = lastName;
      if (phone != null) updateData['phone'] = phone;
      if (birthday != null) updateData['birthday'] = birthday;
      if (gender != null) updateData['gender'] = gender;

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('users').doc(uid).update(updateData);

      // Update Firebase Auth display name if name or lastName changed
      if (name != null || lastName != null) {
        UserModel? userData = await getCurrentUserData();
        if (userData != null) {
          String displayName = '${name ?? userData.name} ${lastName ?? userData.lastName}';
          await _auth.currentUser?.updateDisplayName(displayName);
        }
      }

      print('✅ User profile updated successfully');
      return {
        'success': true,
        'message': 'Perfil actualizado exitosamente',
      };
    } catch (e) {
      print('❌ Error updating user profile: $e');
      return {
        'success': false,
        'message': 'Error al actualizar el perfil: ${e.toString()}',
      };
    }
  }

  // Update user password
  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        return {
          'success': false,
          'message': 'No hay usuario autenticado',
        };
      }

      // Re-authenticate user with current password
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);

      print('✅ Password updated successfully');
      return {
        'success': true,
        'message': 'Contraseña actualizada exitosamente',
      };
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      String message = _getErrorMessage(e.code);
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('❌ Error updating password: $e');
      return {
        'success': false,
        'message': 'Error al actualizar la contraseña: ${e.toString()}',
      };
    }
  }

  // Get error message in Spanish
  String _getErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'La contraseña es muy débil. Debe tener al menos 6 caracteres.';
      case 'wrong-password':
        return 'La contraseña actual es incorrecta.';
      case 'requires-recent-login':
        return 'Por seguridad, debes iniciar sesión nuevamente.';
      default:
        return 'Error al procesar la solicitud. Código: $code';
    }
  }

  // ==================== ADDRESS MANAGEMENT ====================

  // Get user addresses
  Stream<List<Map<String, dynamic>>> getUserAddresses() {
    String? uid = currentUserId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Add new address
  Future<Map<String, dynamic>> addAddress({
    required String title,
    required String address,
    String? iconType,
  }) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      // Check if this is the first address to set as default
      final addressesSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .get();
      bool isDefault = addressesSnapshot.docs.isEmpty;

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .add({
        'title': title,
        'address': address,
        'iconType': iconType ?? 'home',
        'isDefault': isDefault,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Dirección agregada exitosamente'};
    } catch (e) {
      return {'success': false, 'message': 'Error al agregar dirección: $e'};
    }
  }

  // Update address
  Future<Map<String, dynamic>> updateAddress({
    required String addressId,
    String? title,
    String? address,
    String? iconType,
  }) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (address != null) updateData['address'] = address;
      if (iconType != null) updateData['iconType'] = iconType;

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .doc(addressId)
          .update(updateData);

      return {'success': true, 'message': 'Dirección actualizada exitosamente'};
    } catch (e) {
      return {'success': false, 'message': 'Error al actualizar dirección: $e'};
    }
  }

  // Delete address
  Future<Map<String, dynamic>> deleteAddress(String addressId) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .doc(addressId)
          .delete();

      return {'success': true, 'message': 'Dirección eliminada exitosamente'};
    } catch (e) {
      return {'success': false, 'message': 'Error al eliminar dirección: $e'};
    }
  }

  // Set default address
  Future<Map<String, dynamic>> setDefaultAddress(String addressId) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      // First, unset all addresses as default
      final addresses = await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .get();

      WriteBatch batch = _firestore.batch();
      for (var doc in addresses.docs) {
        batch.update(doc.reference, {'isDefault': doc.id == addressId});
      }
      await batch.commit();

      return {'success': true, 'message': 'Dirección predeterminada actualizada'};
    } catch (e) {
      return {'success': false, 'message': 'Error al establecer dirección predeterminada: $e'};
    }
  }

  // ==================== PAYMENT CARD MANAGEMENT ====================

  // Get user payment cards
  Stream<List<Map<String, dynamic>>> getUserPaymentCards() {
    String? uid = currentUserId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('paymentCards')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Add new payment card
  Future<Map<String, dynamic>> addPaymentCard({
    required String cardNumber,
    required String holderName,
    required String expiryDate,
    required String cardType,
  }) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      // Check if this is the first card to set as default
      final cardsSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .get();
      bool isDefault = cardsSnapshot.docs.isEmpty;

      // Store only last 4 digits for display
      String lastFourDigits = cardNumber.length >= 4
          ? cardNumber.substring(cardNumber.length - 4)
          : cardNumber;

      // Store full card number (encoded for basic obfuscation)
      // Note: In production, use proper encryption or tokenization
      String encodedCardNumber = _encodeCardNumber(cardNumber);

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .add({
        'lastFourDigits': lastFourDigits,
        'cardNumberEncoded': encodedCardNumber,
        'holderName': holderName,
        'expiryDate': expiryDate,
        'cardType': cardType,
        'isDefault': isDefault,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Tarjeta agregada exitosamente'};
    } catch (e) {
      return {'success': false, 'message': 'Error al agregar tarjeta: $e'};
    }
  }

  // Simple encoding for card number
  String _encodeCardNumber(String cardNumber) {
    final bytes = cardNumber.codeUnits;
    return bytes.map((b) => (b + 7).toRadixString(16).padLeft(2, '0')).join();
  }

  // Decode card number
  String decodeCardNumber(String encoded) {
    final result = StringBuffer();
    for (int i = 0; i < encoded.length; i += 2) {
      final hex = encoded.substring(i, i + 2);
      final charCode = int.parse(hex, radix: 16) - 7;
      result.writeCharCode(charCode);
    }
    return result.toString();
  }

  // Get default payment card
  Future<Map<String, dynamic>?> getDefaultPaymentCard() async {
    try {
      String? uid = currentUserId;
      if (uid == null) return null;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        data['id'] = snapshot.docs.first.id;
        return data;
      }

      // If no default, return first card
      final firstCardSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .limit(1)
          .get();

      if (firstCardSnapshot.docs.isNotEmpty) {
        final data = firstCardSnapshot.docs.first.data();
        data['id'] = firstCardSnapshot.docs.first.id;
        return data;
      }

      return null;
    } catch (e) {
      print('Error getting default payment card: $e');
      return null;
    }
  }

  // Get default address
  Future<Map<String, dynamic>?> getDefaultAddress() async {
    try {
      String? uid = currentUserId;
      if (uid == null) return null;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        data['id'] = snapshot.docs.first.id;
        return data;
      }

      // If no default, return first address
      final firstAddressSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .limit(1)
          .get();

      if (firstAddressSnapshot.docs.isNotEmpty) {
        final data = firstAddressSnapshot.docs.first.data();
        data['id'] = firstAddressSnapshot.docs.first.id;
        return data;
      }

      return null;
    } catch (e) {
      print('Error getting default address: $e');
      return null;
    }
  }

  // Check if user has any payment cards
  Future<bool> hasPaymentCards() async {
    try {
      String? uid = currentUserId;
      if (uid == null) return false;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Check if user has any addresses
  Future<bool> hasAddresses() async {
    try {
      String? uid = currentUserId;
      if (uid == null) return false;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Delete payment card
  Future<Map<String, dynamic>> deletePaymentCard(String cardId) async {
    try {
      String? uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'No hay usuario autenticado'};
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('paymentCards')
          .doc(cardId)
          .delete();

      return {'success': true, 'message': 'Tarjeta eliminada exitosamente'};
    } catch (e) {
      return {'success': false, 'message': 'Error al eliminar tarjeta: $e'};
    }
  }
}
