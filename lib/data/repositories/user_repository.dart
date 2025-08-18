import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> checkPhoneNumberExists(String phoneNumber) async {
    final phoneQuery = await _firestore
        .collection('users')
        .where('phoneNumber', isEqualTo: phoneNumber)
        .get();
    return phoneQuery.docs.isNotEmpty;
  }

  Future<bool> checkIinExists(String iin) async {
    final iinQuery =
        await _firestore.collection('users').where('iin', isEqualTo: iin).get();
    return iinQuery.docs.isNotEmpty;
  }

  Future<void> createUserProfile({
    required String uid,
    required String referral,
    required String phoneNumber,
    required String iin,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'phoneNumber': phoneNumber,
      'referral': referral,
      'iin': iin,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveUserInfo({
    required String name,
    required String phone,
    required String iin,
  }) async {
    await _firestore.collection('users').add({
      'name': name,
      'phoneNumber': phone,
      'iin': iin,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return UserModel.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveUserInfoAuthenticated({
    required String uid,
    required String name,
    required String phone,
    required String iin,
  }) async {
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(uid).get();

    if (userDoc.exists) {
      await _firestore.collection('users').doc(uid).update({
        'name': name,
        'phoneNumber': phone,
        'iin': iin,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _firestore.collection('users').doc(uid).set({
        'name': name,
        'phoneNumber': phone,
        'iin': iin,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<UserModel?> getUserInfo(String uid) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        return UserModel.fromFirestore(data, uid);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
