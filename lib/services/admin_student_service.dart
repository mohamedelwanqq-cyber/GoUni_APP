import 'package:cloud_functions/cloud_functions.dart';

import 'package:cloud_firestore/cloud_firestore.dart';



import 'student_registry_service.dart';



/// تحديث بيانات الطالب من لوحة الأدمن (Firestore + Auth عبر Cloud Function).

class AdminStudentService {

  AdminStudentService._();

  static final AdminStudentService instance = AdminStudentService._();



  final _functions = FirebaseFunctions.instanceFor(region: 'us-central1');

  final _db = FirebaseFirestore.instance;



  Future<void> updateStudent({

    required String studentId,

    String? email,

    String? password,

    required Map<String, dynamic> profile,

  }) async {

    final prevSnap = await _db.collection('users').doc(studentId).get();

    final previous = prevSnap.data() ?? <String, dynamic>{};



    final trimmedEmail = email?.trim();

    final trimmedPassword = password?.trim();

    final needsAuth =

        (trimmedEmail != null && trimmedEmail.isNotEmpty) ||

        (trimmedPassword != null && trimmedPassword.isNotEmpty);



    if (needsAuth) {

      await _functions.httpsCallable('adminUpdateStudent').call({

        'studentId': studentId,

        if (trimmedEmail != null && trimmedEmail.isNotEmpty) 'email': trimmedEmail,

        if (trimmedPassword != null && trimmedPassword.isNotEmpty) 'password': trimmedPassword,

        'profile': profile,

      });

    } else {

      final profileWithTimestamp = Map<String, dynamic>.from(profile)
        ..['updatedAt'] = FieldValue.serverTimestamp();
      await _db.collection('users').doc(studentId).set(profileWithTimestamp, SetOptions(merge: true));

    }



    final merged = Map<String, dynamic>.from(previous)..addAll(profile);

    final phone = merged['phone']?.toString() ?? '';

    if (phone.isNotEmpty) {

      await StudentRegistryService.instance.commitRegistries(

        uid: studentId,

        phoneE164: phone,

        nationalId: merged['nationalId']?.toString(),

        email: merged['email']?.toString(),

        previousUser: previous,

      );

    }



    final name = profile['name']?.toString();

    if (name != null && name.isNotEmpty) {

      final apps = await _db

          .collection('applications')

          .where('studentId', isEqualTo: studentId)

          .get();

      for (final doc in apps.docs) {

        await doc.reference.update({'studentName': name});

      }

    }

  }

}


