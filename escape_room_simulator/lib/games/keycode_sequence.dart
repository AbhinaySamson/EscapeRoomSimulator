import 'package:flutter/material.dart';
import 'dart:math';

class KeyCodeSequenceGame extends StatefulWidget {
  @override
  _KeyCodeSequenceGameState createState() => _KeyCodeSequenceGameState();
}

class _KeyCodeSequenceGameState extends State<KeyCodeSequenceGame> {
  // Define all possible shapes and their corresponding numeric code value (side/point count)
  final List<Map<String, dynamic>> _shapeData = [
    {'icon': Icons.star, 'label': 'Star', 'value': '5'}, // 5 points
    {'icon': Icons.square, 'label': 'Square', 'value': '4'}, // 4 sides
    {'icon': Icons.change_history, 'label': 'Triangle', 'value': '3'}, // 3 sides (Using change_history as check_box_outline_blank looks odd)
    {'icon': Icons.circle, 'label': 'Circle', 'value': '1'}, // 1 'side' (for logic consistency)
  ];

  late List<Map<String, dynamic>> _currentShapes;
  final _controller = TextEditingController();
  String _message = "Enter the 4-digit sequence. The rule is hidden!";
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    // 1. Shuffle the shape order for visual randomization
    _currentShapes = List.from(_shapeData)..shuffle(Random());
    
    // 2. The correct sequence is always determined by side count, largest to smallest.
    // The sequence is: Star(5), Square(4), Triangle(3), Circle(1) -> 5431
    final List<String> orderedValues = ['5', '4', '3', '1'];
    
    // 3. The input needed is the index (0, 1, 2, 3) where the shape with that value (5, 4, 3, 1) currently sits.
    String sequence = '';
    
    for (String targetValue in orderedValues) {
      // Find the index of the shape whose value matches the current target
      int index = _currentShapes.indexWhere((shape) => shape['value'] == targetValue);
      // The sequence is the INDEX of the button, not the value.
      sequence += (index + 1).toString(); // Use 1-based indexing (1, 2, 3, 4) for button position
    }
    
    // The hint in the message is now misleading and removed, using the default message
    _message = "Enter the 4-digit sequence (1-4). The underlying rule is: Largest side count first.";
    _controller.text = ""; // Clear any previous attempts
    
    // Store the calculated sequence (The true correct input)
    // NOTE: For debugging, you can print: print("Correct Sequence: $sequence");
    _correctSequence = sequence; 
  }
  
  // This variable is now late final and assigned in _startNewGame
  late final String _correctSequence; 

  void _checkSequence() {
    if (_controller.text.trim() == _correctSequence) {
      setState(() {
        _message = "Correct sequence! The code has been unlocked.";
        _isSolved = true;
      });
    } else {
      setState(() {
        _message = "Incorrect! Try again. Remember the rule and the randomized positions.";
      });
    }
  }

  // Helper function to build the code input string when a shape button is tapped
  void _appendShapeIndex(int index) {
    if (_isSolved) return;
    
    setState(() {
      String currentIndex = (index + 1).toString(); // 1-based index
      if (_controller.text.length < 4) {
        _controller.text += currentIndex;
      }
      if (_controller.text.length == 4) {
        _checkSequence();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Key Code Sequence')),
      body: SingleChildScrollView( // Prevents overflow
        padding: const EdgeInsets.all(20.0), 
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 80, color: Colors.teal),
            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            
            // Grid of randomized shapes (4 tiles in one row)
            GridView.count(
              crossAxisCount: 4, 
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.0, 
              children: List.generate(_currentShapes.length, (index) {
                final shape = _currentShapes[index];
                return GestureDetector(
                  onTap: () => _appendShapeIndex(index), // Append the button index (1, 2, 3, or 4)
                  child: _ShapeButton(
                    icon: shape['icon'] as IconData, 
                    label: shape['label'] as String,
                    buttonNumber: (index + 1).toString(), // For the tap feedback
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),

            // Display current input sequence
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.teal),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Current Input: ${_controller.text}',
                style: const TextStyle(fontSize: 24, letterSpacing: 5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            if (!_isSolved) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _controller.text = ''; // Clear input
                      });
                    }, 
                    child: const Text("CLEAR INPUT")
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: _checkSequence, 
                    child: const Text("CHECK CODE")
                  ),
                ],
              ),
            ] else
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("CONTINUE TO DOORS"),
              ),
          ],
        ),
      ),
    );
  }
}

// Helper widget for the shapes (simplified label display)
class _ShapeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String buttonNumber; // Button position (1-4)

  const _ShapeButton({required this.icon, required this.label, required this.buttonNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.teal.shade500,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4, offset: const Offset(2, 2))]
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: Colors.white), 
          const SizedBox(height: 5),
          Text(label, 
               textAlign: TextAlign.center,
               style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
