import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_task/features/connectivity/bloc/connectivity_bloc.dart';
import 'package:flutter_task/features/connectivity/bloc/connectivity_event.dart';
import 'package:flutter_task/features/connectivity/bloc/connectivity_state.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late MockConnectivity connectivity;

  late StreamController<List<ConnectivityResult>> controller;

  setUp(() {
    connectivity = MockConnectivity();

    controller = StreamController<List<ConnectivityResult>>.broadcast();

    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => controller.stream);

    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.wifi]);
  });

  tearDown(() async {
    await controller.close();
  });

  ConnectivityBloc buildBloc() {
    return ConnectivityBloc(connectivity: connectivity);
  }

  // TEST 1: INITIAL WIFI CONNECTION

  blocTest<ConnectivityBloc, ConnectivityState>(
    'Detects Wi-Fi connection on startup',
    build: buildBloc,
    act: (bloc) {
      bloc.add(const ConnectivityStarted());
    },
    expect: () => [
      const ConnectivityState(status: NetworkStatus.checking),
      const ConnectivityState(
        status: NetworkStatus.online,
        connections: [ConnectivityResult.wifi],
      ),
    ],
  );

  // TEST 2: OFFLINE CONNECTION

  blocTest<ConnectivityBloc, ConnectivityState>(
    'Detects offline state',
    build: () {
      when(() => connectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.none]);

      return buildBloc();
    },
    act: (bloc) {
      bloc.add(const ConnectivityStarted());
    },
    expect: () => [
      const ConnectivityState(status: NetworkStatus.checking),
      const ConnectivityState(status: NetworkStatus.offline),
    ],
  );

  // TEST 3: MOBILE DATA

  blocTest<ConnectivityBloc, ConnectivityState>(
    'Detects mobile data connection',
    build: buildBloc,
    act: (bloc) {
      bloc.add(const ConnectivityChanged([ConnectivityResult.mobile]));
    },
    expect: () => [
      const ConnectivityState(
        status: NetworkStatus.online,
        connections: [ConnectivityResult.mobile],
      ),
    ],
  );

  // TEST 4: NETWORK STREAM CHANGES

  blocTest<ConnectivityBloc, ConnectivityState>(
    'Automatically updates when connection is lost',
    build: buildBloc,
    act: (bloc) async {
      final ready = bloc.stream.firstWhere((state) => state.isOnline);

      bloc.add(const ConnectivityStarted());

      await ready;

      controller.add([ConnectivityResult.none]);
    },
    expect: () => [
      const ConnectivityState(status: NetworkStatus.checking),
      const ConnectivityState(
        status: NetworkStatus.online,
        connections: [ConnectivityResult.wifi],
      ),
      const ConnectivityState(status: NetworkStatus.offline),
    ],
  );

  // TEST 5: CONNECTIVITY FAILURE

  blocTest<ConnectivityBloc, ConnectivityState>(
    'Handles connectivity checking failure',
    build: () {
      when(() => connectivity.checkConnectivity())
          .thenThrow(Exception('Connectivity unavailable'));

      return buildBloc();
    },
    act: (bloc) {
      bloc.add(const ConnectivityStarted());
    },
    expect: () => [
      const ConnectivityState(status: NetworkStatus.checking),
      const ConnectivityState(
        status: NetworkStatus.failure,
        errorMessage: 'Unable to check network connectivity.',
      ),
    ],
  );

  // TEST 6: SUBSCRIPTION DISPOSAL

  test('Cancels network subscription when BLoC closes', () async {
    final bloc = buildBloc();

    final ready = bloc.stream.firstWhere((state) => state.isOnline);

    bloc.add(const ConnectivityStarted());

    await ready;

    expect(controller.hasListener, isTrue);

    await bloc.close();

    expect(controller.hasListener, isFalse);
  });
}
