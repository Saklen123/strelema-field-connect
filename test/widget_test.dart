import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_task/app.dart';
import 'package:flutter_task/core/di/injection_container.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    await initializeDependencies();

    final connectivity = MockConnectivity();

    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.wifi]);

    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => const Stream<List<ConnectivityResult>>.empty());

    await sl.unregister<Connectivity>();

    sl.registerSingleton<Connectivity>(connectivity);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('Splash screen navigates to dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StrelemaApp());

    await tester.pump(const Duration(seconds: 3));

    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(NavigationBar), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Bottom navigation switches between screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StrelemaApp());

    await tester.pump(const Duration(seconds: 3));

    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byIcon(Icons.assignment_outlined));

    await tester.pump(const Duration(milliseconds: 500));

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );

    expect(navigationBar.selectedIndex, 1);

    await tester.tap(find.byIcon(Icons.sync_outlined));

    await tester.pump(const Duration(milliseconds: 500));

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
