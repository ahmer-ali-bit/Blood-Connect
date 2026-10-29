import 'package:blood_connect/firebase_options.dart';
import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/find%20donors/find_donors_provider.dart';
import 'package:blood_connect/providers/main%20wrapper/main_wrapper_provider.dart';
import 'package:blood_connect/providers/patient/patient_provider.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/providers/request/others_requests_provider.dart';
import 'package:blood_connect/providers/request/request_provider.dart';
import 'package:blood_connect/screens/splash/splash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MainWrapperProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => RequestsProvider()),
        ChangeNotifierProvider(create: (_) => OthersRequestsProvider()),
        ChangeNotifierProvider(create: (_) => DonorsProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
      ],
      child: MaterialApp(
        title: 'BloodConnect',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryRed,
            onPrimary: Colors.white,
            secondary: AppColors.primaryNavy,
            onSecondary: Colors.white,
            surface: AppColors.backgroundWhite,
            onSurface: AppColors.textPrimary,
            error: AppColors.primaryRed,
            onError: Colors.white,
          ),
          scaffoldBackgroundColor: AppColors.backgroundOffWhite,
          dividerColor: AppColors.borderGrey,
          iconTheme: const IconThemeData(color: AppColors.primaryNavy),
          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: AppColors.primaryRed,
            selectionColor: AppColors.lightRed,
            selectionHandleColor: AppColors.primaryRed,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primaryNavy,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          cardTheme: const CardThemeData(
            color: AppColors.backgroundWhite,
            surfaceTintColor: Colors.transparent,
          ),
          elevatedButtonTheme: const ElevatedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(AppColors.primaryRed),
              foregroundColor: WidgetStatePropertyAll(Colors.white),
              overlayColor: WidgetStatePropertyAll(AppColors.darkRed),
            ),
          ),
          outlinedButtonTheme: const OutlinedButtonThemeData(
            style: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(AppColors.primaryNavy),
              side: WidgetStatePropertyAll(
                BorderSide(color: AppColors.primaryNavy),
              ),
            ),
          ),
          textButtonTheme: const TextButtonThemeData(
            style: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(AppColors.primaryRed),
            ),
          ),
          chipTheme: const ChipThemeData(
            backgroundColor: AppColors.lightNavy,
            selectedColor: AppColors.lightRed,
            secondarySelectedColor: AppColors.lightRed,
            labelStyle: TextStyle(color: AppColors.primaryNavy),
            secondaryLabelStyle: TextStyle(color: AppColors.primaryRed),
            side: BorderSide(color: AppColors.borderGrey),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: AppColors.backgroundWhite,
            hintStyle: TextStyle(color: AppColors.textSecondary),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primaryRed, width: 1.5),
            ),
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: AppColors.primaryNavy,
            indicatorColor: AppColors.lightRed,
            iconTheme: WidgetStatePropertyAll(
              IconThemeData(color: AppColors.navigationInactive),
            ),
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(color: AppColors.navigationInactive),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: AppColors.primaryRed,
            foregroundColor: Colors.white,
          ),
          switchTheme: const SwitchThemeData(
            thumbColor: WidgetStatePropertyAll(Colors.white),
            trackColor: WidgetStatePropertyAll(AppColors.primaryRed),
          ),
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: AppColors.primaryRed,
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.primaryNavy,
            contentTextStyle: TextStyle(color: Colors.white),
            actionTextColor: AppColors.lightRed,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: AppColors.backgroundWhite,
            surfaceTintColor: Colors.transparent,
          ),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
