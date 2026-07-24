import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medilink/LoginPage.dart';

class FirestoreServices {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  static final CollectionReference users = _firestore.collection('users');
  CollectionReference concerns = _firestore.collection('concerns');
  CollectionReference appointments = _firestore.collection('appointments');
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
      userData['id'] = doc.id;

      // 3. Check password
      if (userData['password'] != password) {
        print("Password is incorrect");
        return [false];
      } else {
        return [true, userData];
      }
    } catch (e) {
      print("Exception eroor $e");
      return [false];
    }
  }

  Future<void> uploadConcern({
    // required String patientName,
    required String title,
    required String category,
    required String description,
    required List<String> symptoms,
    required String duration,
    required String medications,
    required String urgency,
    bool isAnonymous = false,
  }) async {
    String? userId = await getUserIdByUsername(userEmail!);
    try {
      String patientName = 'Patient';
      if (userId != null) {
        final userDoc = await users.doc(userId).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          patientName = userData['fullName'] ?? 'Patient';
        }
      }

      // Add a new concern
      await concerns.add({
        'userId': userId,
        'patientName': patientName,
        'isAnonymous': isAnonymous,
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

  // ================ DOCTOR RESPONSE FUNCTIONS ================
  Future<void> addDoctorResponse({
    required String concernId,
    required String doctorName,
    required String doctorSpecialty,
    required String responseText,
  }) async {
    try {
      await concerns.doc(concernId).update({
        'responses': FieldValue.arrayUnion([
          {
            'doctorName': doctorName,
            'doctorSpecialty': doctorSpecialty,
            'response': responseText,
            // arrayUnion doesn't support FieldValue.serverTimestamp() inside
            // it, so we store a plain ISO date string instead.
            'responseDate': DateTime.now().toIso8601String(),
          },
        ]),
      });
      print('Doctor response added successfully!');
    } catch (e) {
      print('Error adding doctor response: $e');
      throw e;
    }
  }

  Future<List<Map<String, dynamic>>> getAllConcerns() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('concerns').get();

      return snapshot.docs.map((doc) {
        return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();
    } catch (e) {
      print("Error fetching concerns: $e");
      return [];
    }
  }

  // ================ APPOINTMENT FUNCTIONS ================
  Future<String?> createAppointment({
    required String concernId,
    required String patientId,
    required String patientName,
    required String doctorId,
    required String doctorName,
    required DateTime dateTime,
  }) async {
    try {
      final doc = await appointments.add({
        'concernId': concernId,
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'dateTime': dateTime.toIso8601String(),
        'status': 'pending', // pending -> confirmed (after payment)
        'paid': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Appointment created successfully!');
      return doc.id;
    } catch (e) {
      print('Error creating appointment: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForConcern(
    String concernId,
  ) async {
    try {
      QuerySnapshot snapshot =
          await appointments.where('concernId', isEqualTo: concernId).get();
      return snapshot.docs.map((doc) {
        return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();
    } catch (e) {
      print('Error fetching appointments for concern: $e');
      return [];
    }
  }

  Future<void> markAppointmentPaid(String appointmentId) async {
    try {
      await appointments.doc(appointmentId).update({
        'paid': true,
        'status': 'confirmed',
      });
      print('Appointment marked as paid!');
    } catch (e) {
      print('Error marking appointment paid: $e');
      throw e;
    }
  }

  /// Confirmed (paid) appointments involving this user, whether they're the
  /// doctor or the patient on the appointment.
  Future<List<Map<String, dynamic>>> getConfirmedAppointmentsForUser(
    String userId,
  ) async {
    try {
      final doctorSnap =
          await appointments
              .where('doctorId', isEqualTo: userId)
              .where('paid', isEqualTo: true)
              .get();
      final patientSnap =
          await appointments
              .where('patientId', isEqualTo: userId)
              .where('paid', isEqualTo: true)
              .get();

      final docs = [...doctorSnap.docs, ...patientSnap.docs];
      return docs.map((doc) {
        return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();
    } catch (e) {
      print('Error fetching confirmed appointments: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForDoctor(
    String doctorId,
  ) async {
    try {
      QuerySnapshot snapshot =
          await appointments.where('doctorId', isEqualTo: doctorId).get();
      return snapshot.docs.map((doc) {
        return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();
    } catch (e) {
      print('Error fetching doctor appointments: $e');
      return [];
    }
  }

  // ================ CHAT FUNCTIONS ================
  Future<void> sendMessage({
    required String appointmentId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    try {
      await appointments.doc(appointmentId).collection('messages').add({
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error sending message: $e');
      throw e;
    }
  }

  Stream<QuerySnapshot> messagesStream(String appointmentId) {
    return appointments
        .doc(appointmentId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }
}
