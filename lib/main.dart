import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'core/bloc/app_bloc_observer.dart';
import 'core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Disable internet-based font loading.
  // Requires all necessary Inter font files
  // to be bundled in the application assets.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Initialize global BLoC observer.
  Bloc.observer = const AppBlocObserver();

  // Initialize dependency injection.
  await initializeDependencies();

  // Start application.
  runApp(const StrelemaApp());
}
