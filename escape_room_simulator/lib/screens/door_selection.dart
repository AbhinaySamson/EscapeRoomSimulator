import 'dart:math';
import 'package:flutter/material.dart';

// Import all game files
import '../games/number_guessing.dart';
import '../games/word_scramble.dart';
import '../games/math_riddle.dart';
import '../games/simon_sequence.dart';
import '../games/pattern_matching.dart';
import '../games/keycode_sequence.dart';

class DoorSelectionScreen extends StatelessWidget {
  final int gamesCompleted;
  final int numberOfDoors;
  final VoidCallback onGameCompleted;
  final VoidCallback onEscape;
  
  // FIX: Added the background gradient parameter
  final LinearGradient background; 

  const DoorSelectionScreen({
    Key? key,
    required this.gamesCompleted,
    required this.numberOfDoors,
    required this.onGameCompleted,
    required this.onEscape,
    required this.background, 
  }) : super(key: key);

  // IMPORTANT: keep these builders so we create a fresh widget each time a door is opened.
  List<Widget Function()> get _allGameBuilders => [
    () => NumberGuessingGame(),
    () => WordScrambleGame(),
    () => MathRiddleGame(),
    () => SimonSequenceGame(),
    () => PatternMatchingGame(),
    () => KeyCodeSequenceGame(),
  ];

  @override
  Widget build(BuildContext context) {
    final Random rnd = Random();

    // The number of doors is now passed in from the Controller
    final int numDoors = numberOfDoors; 

    // shuffle and pick distinct games
    final List<int> allIdx = List.generate(_allGameBuilders.length, (i) => i)..shuffle(rnd);
    final List<Map<String, dynamic>> doors = [];

    // Select enough games to fill the number of doors
    for (int i = 0; i < numDoors; i++) {
      // Use modulus to cycle through games if numDoors > 7
      final builder = _allGameBuilders[allIdx[i % _allGameBuilders.length]]; 
      doors.add({'isEscape': false, 'builder': builder});
    }

    // If enough games have been completed, randomly replace one door with the Escape door
    if (gamesCompleted >= 3) {
      final int escapeIndex = rnd.nextInt(doors.length);
      // Replace the selected door with a "dummy" game/builder that leads to escape
      doors[escapeIndex] = {'isEscape': true, 'builder': null}; 
    }

    // Responsive crossAxisCount: smaller screens -> 2, larger -> 3
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width > 900 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose a Door'),
        backgroundColor: Colors.transparent, // Transparent to show body gradient
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true, // Extends background gradient behind AppBar
      body: Container(
        // FIX: Applied the dynamic gradient background here
        decoration: BoxDecoration(gradient: background), 
        child: Padding(
          padding: const EdgeInsets.only(top: 100, left: 16.0, right: 16.0, bottom: 16.0), // Padding below AppBar
          child: GridView.builder(
            itemCount: doors.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 3 / 5, 
            ),
            itemBuilder: (context, index) {
              final Map<String, dynamic> door = doors[index];
              final bool isEscape = door['isEscape'] as bool;

              return GestureDetector(
                onTap: () {
                  if (isEscape) {
                    // Found escape door - uses callback to notify controller
                    onEscape();
                    return;
                  }

                  // Open the selected mini-game (call its builder to create a fresh widget)
                  final Widget Function() builder = door['builder'] as Widget Function();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => builder()),
                  ).then((_) {
                    // Notify parent that a game was completed (so gamesCompleted increments)
                    onGameCompleted();
                  });
                },
                child: const _DoorImageTile(), // Always show the generic horror door image
              );
            },
          ),
        ),
      ),
    );
  }
}

// Small helper widget: displays door image
class _DoorImageTile extends StatelessWidget {
  const _DoorImageTile();

  @override
  Widget build(BuildContext context) {
    const String assetPath = 'assets/images/door.png'; 

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        color: Colors.brown.shade800, // Fallback base color
        child: Stack(
          children: [
            // Try to show the asset
            Positioned.fill(
              child: Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback for the horror door aesthetic if image is not found
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black, Colors.red.shade900],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.dangerous, size: 56, color: Colors.red), // Scary icon
                          const SizedBox(height: 8),
                          Text('Chamber Door',
                              style: TextStyle(color: Colors.red.shade100, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
