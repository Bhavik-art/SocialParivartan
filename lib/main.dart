import 'package:SocialPrivartan/screens/admin_screens/mapview.dart';
import 'package:SocialPrivartan/screens/authe/login.dart';
import 'package:SocialPrivartan/screens/authe/register.dart';
import 'package:SocialPrivartan/screens/user_screens/AboutScreen.dart';
import 'package:SocialPrivartan/screens/user_screens/HomeScreen.dart';
import 'package:SocialPrivartan/screens/user_screens/SplashScreen.dart';
import 'package:SocialPrivartan/screens/user_screens/complaintsscreen.dart';
import 'package:SocialPrivartan/screens/user_screens/home/event&community.dart';
import 'package:SocialPrivartan/screens/user_screens/home/edit_profile.dart';
import 'package:SocialPrivartan/screens/user_screens/home/myuploadedissues.dart';
import 'package:SocialPrivartan/screens/user_screens/home/nearbyissue.dart';
import 'package:SocialPrivartan/screens/user_screens/home/notification.dart';
import 'package:SocialPrivartan/screens/user_screens/home/report_issue.dart';
import 'package:SocialPrivartan/screens/user_screens/home/settings.dart';
import 'package:SocialPrivartan/screens/user_screens/home/track_complain_progress.dart';
import 'package:SocialPrivartan/screens/user_screens/home/news&update.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase using the generated options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');

    // Now run the app
    runApp(const SocialParivartan());
  } catch (e) {
    print('Error initializing Firebase: $e');
    runApp(const FirebaseErrorScreen());
  }
}

class SocialParivartan extends StatelessWidget {
  const SocialParivartan({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Social Parivartan',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        useMaterial3: true,
        cardTheme: CardTheme(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
      initialRoute: '/splash', // Set initial route to splash screen
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/about': (context) => const AboutScreen(),
        '/nearby-issues': (context) => const NearbyIssuesScreen(),
        '/complaints': (context) => const ComplaintScreen(),
        '/track-progress': (context) => const TrackProgressScreen(),
        '/community': (context) => const CommunityScreen(),
        '/report-issue': (context) => const ReportIssueScreen(),
        '/news-updates': (context) => const NewsUpdatesScreen(),
        '/uploaded-issues': (context) => const MyIssuesScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/map': (context) => GeoTaggingMapPage(),
      },
    );
  }
}

class FirebaseErrorScreen extends StatelessWidget {
  const FirebaseErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Failed to initialize Firebase')),
      ),
    );
  }
}
