import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/data/repositories/geolocator_location_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class _MockGeolocator extends Mock implements GeolocatorPlatform {}

final _position = Position(
  latitude: 48.8566,
  longitude: 2.3522,
  timestamp: DateTime(2026, 11),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late _MockGeolocator geolocator;
  late GeolocatorLocationRepository repository;

  setUpAll(() => registerFallbackValue(const LocationSettings()));

  setUp(() {
    geolocator = _MockGeolocator();
    repository = GeolocatorLocationRepository(geolocator);
    when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => true);
    when(geolocator.checkPermission)
        .thenAnswer((_) async => LocationPermission.whileInUse);
    when(
      () => geolocator.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenAnswer((_) async => _position);
  });

  test('renvoie la position quand la permission est déjà accordée', () async {
    final position = await repository.currentPosition();

    expect(position, const GeoPosition(latitude: 48.8566, longitude: 2.3522));
    verifyNever(geolocator.requestPermission);
  });

  test('demande la permission quand elle n’a pas encore été donnée', () async {
    when(geolocator.checkPermission)
        .thenAnswer((_) async => LocationPermission.denied);
    when(geolocator.requestPermission)
        .thenAnswer((_) async => LocationPermission.whileInUse);

    await repository.currentPosition();

    verify(geolocator.requestPermission).called(1);
  });

  test('lève LocationDeniedFailure quand l’utilisateur refuse', () {
    when(geolocator.checkPermission)
        .thenAnswer((_) async => LocationPermission.denied);
    when(geolocator.requestPermission)
        .thenAnswer((_) async => LocationPermission.denied);

    expect(repository.currentPosition(), throwsA(isA<LocationDeniedFailure>()));
  });

  test(
    'lève LocationDeniedFailure sans redemander après un refus définitif',
    () async {
      when(geolocator.checkPermission)
          .thenAnswer((_) async => LocationPermission.deniedForever);

      await expectLater(
        repository.currentPosition(),
        throwsA(isA<LocationDeniedFailure>()),
      );
      verifyNever(geolocator.requestPermission);
    },
  );

  test('lève LocationUnavailableFailure quand la localisation est coupée', () {
    when(geolocator.isLocationServiceEnabled).thenAnswer((_) async => false);

    expect(
      repository.currentPosition(),
      throwsA(isA<LocationUnavailableFailure>()),
    );
  });

  test('lève LocationUnavailableFailure quand la position n’arrive pas', () {
    when(
      () => geolocator.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenThrow(TimeoutException('trop long'));

    expect(
      repository.currentPosition(),
      throwsA(isA<LocationUnavailableFailure>()),
    );
  });
}
