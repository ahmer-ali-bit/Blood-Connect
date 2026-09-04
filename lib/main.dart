import 'package:blood_connect/firebase_options.dart';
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
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD3101B)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
