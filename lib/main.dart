import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/add_session_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/attendance_overall_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/attendence_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/chat_hub_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/home_screen_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/license_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/license_request_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/payment_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/payment_specific_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/payments_details_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/player_attendance_details_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/player_details_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/team_creation_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/session_details_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/team_profile_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/todays_attendance_provider.dart';
import 'package:tactix_academy_manager/Controller/Controllers/user_profile_controller.dart';
import 'package:tactix_academy_manager/Controller/Controllers/tactix_ai_provider.dart';
import 'package:tactix_academy_manager/Core/Theme/app_colours.dart';
import 'package:tactix_academy_manager/View/Authentications/splash_screen.dart';
import 'package:tactix_academy_manager/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tactix_academy_manager/service/app_update_service.dart';
import 'package:tactix_academy_manager/service/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LicenseProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TeamCreationProvider(),
        ),
        ChangeNotifierProvider(create: (_) => TeamProvider()),
        ChangeNotifierProvider(create: (_) => AddSessionController()),
        ChangeNotifierProvider(create: (_) => LicenseRequestController()),
        ChangeNotifierProvider(create: (_) => SessionDetailsProvider()),
        ChangeNotifierProvider(create: (_) => PlayerDetailsController()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => TodaysAttendanceProvider()),
        ChangeNotifierProvider(
            create: (_) => PlayerAttendanceDetailsProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceOverallProvider()),
        ChangeNotifierProvider(create: (_) => ChatHubProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => PaymentsDetailsProvider()),
        ChangeNotifierProvider(create: (_) => PaymentSpecificController()),
        ChangeNotifierProvider(create: (_) => UserProfileController()),
        ChangeNotifierProvider(create: (_) => TeamProfileController()),
        ChangeNotifierProvider(create: (_) => TactixAiProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final overlayContext = _navigatorKey.currentState?.overlay?.context;
      if (overlayContext != null && overlayContext.mounted) {
        AppUpdateService().checkAndShowForceUpdate(overlayContext);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      theme: themdata,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
