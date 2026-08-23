import 'package:assignment/core/utils/size_config.dart';
import 'package:assignment/presentation/bloc/auth/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/app_preferences.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/project/project_bloc.dart';
import 'presentation/bloc/task/task_bloc.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  await AppPreferences.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return MultiBlocProvider(
      providers: [
        // Auth Bloc - Simple, no parameters needed
        BlocProvider(
          create: (_) => AuthBloc()..add(AuthCheckStatus()),
        ),
        // Project Bloc - Simple, no parameters needed
        BlocProvider(
          create: (_) => ProjectBloc(),
        ),
        // Task Bloc - Simple, no parameters needed
        BlocProvider(
          create: (_) => TaskBloc(),
        ),
      ],
      child: MaterialApp(
        title: 'TaskFlow',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}