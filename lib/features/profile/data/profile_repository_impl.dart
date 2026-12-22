import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_call.dart';
import '../../../core/result/result.dart';
import '../domain/entities/pig.dart';
import '../domain/entities/profile.dart';
import '../domain/profile_repository.dart';
import 'dto/profile_dto.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String id) =>
      _db.collection('users').doc(id);

  @override
  Stream<Result<Profile?>> watch(String userId) => firebaseStream(
    _doc(userId)
        .snapshots(includeMetadataChanges: true)
        // Offline the cache doesn't know whether there is a profile, and
        // «no profile» would send the user to the first screens again.
        .where((doc) => doc.exists || !doc.metadata.isFromCache)
        .map(
          (doc) => switch (doc.data()) {
            null => null,
            final data => ProfileDto.parse(doc.id, data),
          },
        )
        .distinct(),
  );

  @override
  Future<Result<void>> create({
    required String userId,
    required String name,
    required Pig pig,
  }) => firebaseCall(
    // A transaction needs the network, so there is no profile that exists
    // only on this phone.
    () => _db.runTransaction(
      (tx) async =>
          tx.set(_doc(userId), ProfileDto.create(name: name, pig: pig)),
      timeout: transactionTimeout,
    ),
  );
}
