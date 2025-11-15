import 'package:flutter/material.dart';
import 'dart:math';

class MathRiddleGame extends StatefulWidget {
  @override
  _MathRiddleGameState createState() => _MathRiddleGameState();
}

class _MathRiddleGameState extends State<MathRiddleGame> {
  final _controller = TextEditingController();
  
  // Late final fields, initialized in initState
  late final String _question;
  late final String _answer;
  
  String _message = "Solve the sequence puzzle to unlock the door.";
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    final puzzleData = _generatePuzzleFromList();
    _question = puzzleData['question']!;
    _answer = puzzleData['answer']!;
  }
  
  // --- Fixed List of 50 Sequences ---
  // Format: [SequenceString, Answer]
  // [String: The question sequence with [ ? ] where the answer should be, String: The correct answer]
  final List<Map<String, String>> _fixedSequences = [
    // Arithmetic Progressions (AP)
    {'q': '2, 5, 8, 11, [ ? ]', 'a': '14'},
    {'q': '1, 6, [ ? ], 16, 21', 'a': '11'},
    {'q': '100, 93, 86, [ ? ], 72', 'a': '79'},
    {'q': '5, 12, 19, 26, [ ? ]', 'a': '33'},
    {'q': '1, 10, [ ? ], 28, 37', 'a': '19'},
    {'q': '50, 47, 44, [ ? ], 38', 'a': '41'},
    {'q': '3, 9, 15, [ ? ], 27', 'a': '21'},
    {'q': '2, 7, 12, [ ? ], 22', 'a': '17'},
    {'q': '10, 15, 20, 25, [ ? ]', 'a': '30'},
    {'q': '1, [ ? ], 19, 28, 37', 'a': '10'},

    // Geometric Progressions (GP)
    {'q': '1, 2, 4, 8, [ ? ]', 'a': '16'},
    {'q': '3, 9, [ ? ], 81, 243', 'a': '27'},
    {'q': '5, 10, 20, [ ? ], 80', 'a': '40'},
    {'q': '2, 6, 18, 54, [ ? ]', 'a': '162'},
    {'q': '4, 12, [ ? ], 108, 324', 'a': '36'},
    {'q': '1, 4, 16, [ ? ], 256', 'a': '64'},
    {'q': '2, [ ? ], 50, 250, 1250', 'a': '10'},
    {'q': '7, 14, 28, [ ? ], 112', 'a': '56'},
    {'q': '10, 50, [ ? ], 1250, 6250', 'a': '250'},
    {'q': '8, 16, 32, [ ? ], 128', 'a': '64'},

    // Arithmetic-Geometric Progressions (AGP: X * M + A)
    {'q': '1, 3, 7, 15, [ ? ] (x2+1)', 'a': '31'},
    {'q': '2, 5, 11, 23, [ ? ] (x2+1)', 'a': '47'},
    {'q': '1, 4, 10, 22, [ ? ] (x2+2)', 'a': '46'},
    {'q': '3, 10, 31, 94, [ ? ] (x3+1)', 'a': '283'},
    {'q': '4, 13, 40, [ ? ], 361 (x3+1)', 'a': '121'},
    {'q': '5, 12, 26, 54, [ ? ] (x2+2)', 'a': '110'},
    {'q': '1, 5, 13, 29, [ ? ] (x2+3)', 'a': '61'},
    {'q': '2, 7, 22, [ ? ], 202 (x3+1)', 'a': '67'},
    {'q': '10, 21, 43, 87, [ ? ] (x2+1)', 'a': '175'},
    {'q': '1, 3, 6, 10, [ ? ] (+2, +3, +4, +5)', 'a': '15'},

    // Powers & Squares (SQ)
    {'q': '1, 4, 9, [ ? ], 25', 'a': '16'},
    {'q': '1, 8, 27, [ ? ], 125', 'a': '64'},
    {'q': '10, 20, 40, [ ? ]', 'a': '80'},
    {'q': '100, 121, 144, [ ? ]', 'a': '169'},
    {'q': '1, 1, 2, 3, 5, 8, [ ? ] (Fibonacci)', 'a': '13'},
    {'q': '2, 3, 5, 7, 11, [ ? ] (Primes)', 'a': '13'},
    {'q': '3, 7, 15, 31, [ ? ] (x2+1)', 'a': '63'},
    {'q': '4, 8, 16, 32, [ ? ]', 'a': '64'},
    {'q': '1, 1, 2, 4, 8, [ ? ] (Double the next, starting at 1)', 'a': '16'},
    {'q': '1, 3, 7, 13, [ ? ] (Diff: 2, 4, 6, 8)', 'a': '21'},

    // Mixed & Reverse Logic
    {'q': '1, 10, 2, 9, 3, [ ? ]', 'a': '8'}, // Interleaving series
    {'q': '30, 25, 21, 18, [ ? ] (-5, -4, -3, -2)', 'a': '16'}, 
    {'q': '1, 10, 100, [ ? ]', 'a': '1000'},
    {'q': '5, 6, 8, 11, [ ? ] (Diff: 1, 2, 3, 4)', 'a': '15'},
    {'q': '40, 35, 30, 25, [ ? ]', 'a': '20'},
    {'q': '1, 3, 4, 7, 11, [ ? ] (A+B=C)', 'a': '18'},
    {'q': '121, 100, 81, [ ? ], 49', 'a': '64'},
    {'q': '2, 2, 4, 12, 48, [ ? ] (x1, x2, x3, x4, x5)', 'a': '240'}, 
    {'q': '21, 20, 18, 15, [ ? ] (-1, -2, -3, -4)', 'a': '11'},
    {'q': '1, 4, 7, [ ? ], 13', 'a': '10'}, 
  ];
  
  // Randomly selects one puzzle from the fixed list
  Map<String, String> _generatePuzzleFromList() {
    final int index = Random().nextInt(_fixedSequences.length);
    final Map<String, String> puzzle = _fixedSequences[index];
    
    // Clean up the question string for presentation
    String cleanedQuestion = puzzle['q']!.replaceAll('[ ? ]', '[ ? ]');
    
    return {'question': cleanedQuestion, 'answer': puzzle['a']!};
  }

  void _checkAnswer() {
    final guess = _controller.text.trim();
    if (guess == _answer) {
      setState(() {
        _message = "Correct! The answer is $_answer. Puzzle solved!";
        _isSolved = true;
      });
    } else {
      setState(() {
        _message = "Incorrect! Try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Math Riddle')),
      body: SingleChildScrollView( // Prevents overflow
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calculate, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Text(
                _question,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (!_isSolved) ...[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: "Enter your answer",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _checkAnswer, child: const Text("SUBMIT")),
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
