import 'package:flutter/material.dart';
import 'dart:io'; // Required for exit(0)

// The StartScreen takes the user from the splash to the game controller
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          // Placeholder for the horror background image
          image: DecorationImage(
            // NOTE: Remember to save your image in assets/ and update the path/name if needed!
            image: AssetImage('assets/images/horror_splash.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.6), // Dark overlay for mood
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title Text
              const Text(
                'THE PUZZLE HOUSE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                  shadows: [
                    Shadow(blurRadius: 10.0, color: Colors.black, offset: Offset(3, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              const Text(
                '"Every puzzle is a key. Every choice is a trap."',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                  shadows: [
                    Shadow(blurRadius: 10.0, color: Colors.black, offset: Offset(3, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 100),
              
              // Play Button
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to the main game controller to start the game
                  Navigator.pushReplacementNamed(context, '/controller');
                },
                icon: const Icon(Icons.lock_open_rounded, size: 28),
                label: const Text('ENTER THE ROOM', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade900,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 8,
                ),
              ),
              const SizedBox(height: 20),

              // Close App Button (Works on Android/iOS)
              TextButton(
                onPressed: () {
                  // Exit the application gracefully
                  if (Platform.isAndroid || Platform.isIOS) {
                    exit(0);
                  } else {
                    // For web/desktop testing
                    Navigator.pop(context);
                  }
                },
                child: const Text(
                  'Close Application',
                  style: TextStyle(
                    color: Colors.white70, 
                    fontSize: 16,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white70
                  ),
                ),
              ),
            ], 
          ),
        ),
      ),
    );
  }
}
