import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/models/user_profile_dto.dart';

class _MockStorage extends Mock implements FirebaseStorage {}

const _camille = UserProfileDto(
  id: 'uid',
  displayName: 'Camille',
  bio: '',
  username: 'camille.spots',
);

void main() {
  late FakeFirebaseFirestore firestore;
  late ProfileRemoteDataSource dataSource;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dataSource = ProfileRemoteDataSource(firestore, _MockStorage());
  });

  test('réserve le nom d’utilisateur et crée le profil ensemble', () async {
    await dataSource.createProfile(_camille);

    final reservation = await firestore.doc('usernames/camille.spots').get();
    final profile = await firestore.doc('users/uid').get();
    expect(reservation.data(), {'uid': 'uid'});
    expect(profile.data()?['username'], 'camille.spots');
    expect(await dataSource.isUsernameAvailable('camille.spots'), isFalse);
    expect(await dataSource.isUsernameAvailable('autre'), isTrue);
  });

  test('refuse un nom déjà pris sans créer le profil', () async {
    await firestore.doc('usernames/camille.spots').set({'uid': 'other'});

    await expectLater(
      dataSource.createProfile(_camille),
      throwsA(isA<UsernameTakenFailure>()),
    );
    expect((await firestore.doc('users/uid').get()).exists, isFalse);
  });
}
