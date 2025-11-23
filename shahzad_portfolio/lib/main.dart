import 'package:flutter/material.dart';
import 'package:shahzad_portfolio/auth/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kijaowsmujylkrowveqs.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtpamFvd3NtdWp5bGtyb3d2ZXFzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4NzM1MjgsImV4cCI6MjA3OTQ0OTUyOH0.Ih-ch6pFRksr1VIotWp_iIDHZ8xJYCGYNOEDja81XdI',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shahzad\'s Portfolio',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthGate(),
    );
  }
}
