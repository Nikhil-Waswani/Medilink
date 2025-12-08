import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medilink/LoginPage.dart';

class FirestoreServices {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  static final CollectionReference users = _firestore.collection('users');
  CollectionReference concerns = _firestore.collection('concerns');
  // ================ SIGNUP FUNCTION ================
  void signupUser({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dateOfBirth,
    required String gender,
    required String userType, // 'patient' or 'doctor'
    String? licenseNumber,
    String? specialization,
  }) async {
    try {
      // 2. Prepare user data
      Map<String, dynamic> userData = {
        'email': email.toLowerCase().trim(),
        'password': password, // Note: In production, hash this password!
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'userType': userType,
        'createdAt': DateTime.now().toIso8601String(),
        'isActive': true,
        'licenseNumber': licenseNumber,
        'specialization': specialization,
      };

      // 4. Add to Firestore
      users.add(userData);
    } catch (e) {
      print("Exception error ${e}");
    }
  }

  // ================ LOGIN FUNCTION ================
  Future<List> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Find user by email
      final query =
          await users
              .where('email', isEqualTo: email.toLowerCase().trim())
              .where('isActive', isEqualTo: true)
              .limit(1)
              .get();

      if (query.docs.isEmpty) {
        print("Email not found to login");
        return [false];
      }

      // 2. Get user data
      DocumentSnapshot doc = query.docs.first;
      Map<String, dynamic> userData = doc.data() as Map<String, dynamic>;

      // 3. Check password
      if (userData['password'] != password) {
        print("Password is incorrect");
        return [false];
      } else {
        return [true, userData['userType']];
      }
    } catch (e) {
      print("Exception eroor $e");
      return [false];
    }
  }

  Future<void> uploadConcern({
    required String title,
    required String category,
    required String description,
    required List<String> symptoms,
    required String duration,
    required String medications,
    required String urgency,
  }) async {
    String? userId = await getUserIdByUsername(userEmail!);
    try {
      // Add a new concern
      await concerns.add({
        'userId': userId,
        'title': title,
        'category': category,
        'description': description,
        'symptoms': symptoms,
        'duration': duration,
        'medications': medications,
        'urgency': urgency,
        'created_at': FieldValue.serverTimestamp(), // optional timestamp
      });

      print('Concern uploaded successfully!');
    } catch (e) {
      print('Error uploading concern: $e');
      throw e;
    }
  }

  Future<List<Map<String, dynamic>>> getUserConcerns() async {
    String? userId = await getUserIdByUsername(userEmail!);
    try {
      // Query concerns by userId
      QuerySnapshot querySnapshot =
          await concerns
              .where('userId', isEqualTo: userId)
              .orderBy('created_at', descending: true)
              .get();

      // Convert to list of maps
      List<Map<String, dynamic>> userConcerns =
          querySnapshot.docs.map((doc) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id; // include document ID if needed
            return data;
          }).toList();

      return userConcerns;
    } catch (e) {
      print('Error fetching concerns: $e');
      return [];
    }
  }

  Future<String?> getUserIdByUsername(String email) async {
    try {
      QuerySnapshot querySnapshot =
          await users.where('email', isEqualTo: email).limit(1).get();

      if (querySnapshot.docs.isNotEmpty) {
        // Return the document ID of the matched user
        return querySnapshot.docs.first.id;
      } else {
        print('No email found with username: $email');
        return null;
      }
    } catch (e) {
      print('Error fetching user ID: $e');
      return null;
    }
  }
}
