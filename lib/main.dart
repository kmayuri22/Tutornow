import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/chat_provider.dart';
import 'views/auth/login_view.dart';
import 'views/student/student_dashboard.dart';
import 'views/tutor/tutor_dashboard.dart';
import 'views/admin/admin_dashboard.dart';
import 'models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Note: Firebase.initializeApp() requires native configs or google-services.json setup.
  // We wrap this dynamically to allow mock testing fallback.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase initialization error: $e");
    print("Running application in Local/Mock session mode.");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: const TutorNowApp(),
    ),
  );
}

class TutorNowApp extends StatelessWidget {
  const TutorNowApp({Key? key}) : super(key: key);

  @override
  Widget build(context) {
    return MaterialApp(
      title: 'TutorNow',
      debugShowCheckedModeBanner: false,
      
      // Theme settings
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Responsive Light/Dark theme configuration

      // Auth routing state gate
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (auth.isAuthenticated) {
            final role = auth.currentUser?.role;
            if (role == UserRole.student) {
              return const StudentDashboard();
            } else if (role == UserRole.tutor) {
              return const TutorDashboard();
            } else if (role == UserRole.admin) {
              return const AdminDashboard();
            }
          }

          return const LoginView();
        },
      ),
    );
  }
}
