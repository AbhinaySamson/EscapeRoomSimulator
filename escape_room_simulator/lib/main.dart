import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';


import 'screens/start_screen.dart';
import 'screens/door_selection.dart'; 
import 'screens/login_page.dart';
import 'screens/register_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Make sure firebase config files are added on platform side
  runApp(const EscapeRoomApp());
}

class EscapeRoomApp extends StatelessWidget {
  const EscapeRoomApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Escape Room Simulator (Modular)',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'Roboto',
      ),

      home: const AuthGate(),
      routes: {
        '/start': (context) => const StartScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/controller': (context) => const EscapeRoomController(),
        
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // waiting for the stream
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If the user is signed in, go to controller (game)
        if (snapshot.hasData && snapshot.data != null) {
          return const EscapeRoomController();
        }

        // Not signed-in -> show LoginPage
        return const LoginPage();
      },
    );
  }
}

class EscapeRoomController extends StatefulWidget {
  const EscapeRoomController({Key? key}) : super(key: key);

  @override
  _EscapeRoomControllerState createState() => _EscapeRoomControllerState();
}

class _EscapeRoomControllerState extends State<EscapeRoomController> {
  int _gamesCompleted = 0;
  int _numberOfDoors = 3;
  final Random _random = Random();

  LinearGradient _getDynamicBackground() {
    Color startColor = const Color.fromARGB(255, 60, 0, 0);
    Color endColor = const Color.fromARGB(255, 100, 0, 0);

    if (_gamesCompleted >= 1) {
      startColor = const Color.fromARGB(255, 30, 0, 0);
      endColor = const Color.fromARGB(255, 60, 0, 0);
    }
    if (_gamesCompleted >= 3) {
      startColor = Colors.black;
      endColor = const Color.fromARGB(255, 20, 0, 0);
    }

    return LinearGradient(
      colors: [startColor, endColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  void _onGameCompleted() {
    setState(() {
      _gamesCompleted++;
      _numberOfDoors = _random.nextInt(4) + 2;
    });
  }

  void _onEscape() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const EscapeSuccessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DoorSelectionScreen(
      gamesCompleted: _gamesCompleted,
      numberOfDoors: _numberOfDoors,
      onGameCompleted: _onGameCompleted,
      onEscape: _onEscape,
      background: _getDynamicBackground(),
    );
  }
}

class EscapeSuccessScreen extends StatelessWidget {
  const EscapeSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_open, size: 120, color: Colors.greenAccent),
              const SizedBox(height: 20),
              const Text(
                "🎉 You Escaped the Room! 🎉",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/start', (route) => false);
                },
                child: const Text("Play Again"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
