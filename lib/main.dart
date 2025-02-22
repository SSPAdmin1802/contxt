import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/screens/mainlayout.dart';
import 'package:contxt/screens/authscreen/sign_in_up.dart';
import 'package:contxt/firebase_options.dart';
import 'package:contxt/screenroute.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    // webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.appAttest,
  );
  runApp(const ProviderScope(child: MyApp()));
}


// Future<String?> getAppCheckTokenWithRetry({
//   int maxRetries = 3,
//   Duration initialDelay = const Duration(seconds: 1),
// }) async {
//   int retries = 0;
//   Duration delay = initialDelay;
//
//   while (retries < maxRetries) {
//     try {
//       final AppCheckTokenResult result = await FirebaseAppCheck.instance.getToken();
//       return result.token; // Access the token property of AppCheckTokenResult
//     } catch (e) {
//       print('Error getting App Check token: $e');
//       retries++;
//       if (retries < maxRetries) {
//         print('Retrying in ${delay.inSeconds} seconds...');
//         await Future.delayed(delay);
//         delay *= 2; // Exponential backoff
//       } else {
//         print('Max retries reached. Unable to get App Check token.');
//         return null;
//       }
//     }
//   }
//   return null;
// }

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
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
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.detached) {
      // App is about to be terminated
      _onAppExit();
    }
  }

  void _onAppExit() {
    // Your code to be executed on app exit
    // print('Executing onAppExit function...');
    // Example: Save some data
    // ...
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Contxt',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        onGenerateRoute: (settings) => screenRoutes(settings),
        home: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              // Checking if the snapshot has any data or not
              if (snapshot.hasData) {
                ref.read(authRepositoryProvider).setCurUser;
                // if snapshot has data which means user is logged in then we check the width of screen and accordingly display the screen layout
                return const MainLayout();
              } else if (snapshot.hasError) {
                return Center(
                  child: Text('${snapshot.error}'),
                );
              }
            }

            // means connection to future hasnt been made yet
            if (snapshot.connectionState == ConnectionState.waiting) {
              showloader(context: context);
            }

            return const AuthScreen();
          },
        ));
  }
}
