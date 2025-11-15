import 'package:flutter/material.dart';
import 'dart:math';

class PatternMatchingGame extends StatefulWidget {
  @override
  _PatternMatchingGameState createState() => _PatternMatchingGameState();
}

class _PatternMatchingGameState extends State<PatternMatchingGame> {
  // Define a list of possible ciphers to choose from
  final List<Map<String, dynamic>> _cipherPuzzles = [
    // Puzzle 1 (Original): Code 7931
    {
      'cipher': {"★": 3, "♦": 7, "▲": 1, "■": 9},
      'symbols': ["♦", "■", "★", "▲"],
      'code': "7931",
    },
    // Puzzle 2: Code 2486
    {
      'cipher': {"⚑": 4, "€": 6, "Ω": 2, "✜": 8},
      'symbols': ["Ω", "⚑", "✜", "€"],
      'code': "2486",
    },
    // Puzzle 3: Code 5012
    {
      'cipher': {"↟": 0, "⥊": 5, "↤": 1, "⥋": 2},
      'symbols': ["⥊", "↟", "↤", "⥋"],
      'code': "5012",
    },
  ];

  late final Map<String, int> _cipher;
  late final List<String> _codeSymbols;
  late final String _correctCode;

  final _controller = TextEditingController();
  String _message = "Decode the symbols to find the 4-digit code.";
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final Random rnd = Random();
    final int index = rnd.nextInt(_cipherPuzzles.length);
    final selectedPuzzle = _cipherPuzzles[index];

    // Initialize late final variables with random puzzle data
    _cipher = selectedPuzzle['cipher'] as Map<String, int>;
    _codeSymbols = selectedPuzzle['symbols'] as List<String>;
    _correctCode = selectedPuzzle['code'] as String;
  }

  void _checkCode() {
    if (_controller.text.trim() == _correctCode) {
      setState(() {
        _message = "CODE ACCEPTED! The code was $_correctCode. Puzzle solved!";
        _isSolved = true;
      });
    } else {
      setState(() {
        _message = "Incorrect code. Check the key!";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Pattern Match Cipher')),
      body: SingleChildScrollView( // Prevents overflow
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.code, size: 80, color: Colors.purple),
            const SizedBox(height: 20),

            // Cipher Key (Dynamically generated)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Cipher Key:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple)),
                  const SizedBox(height: 8),
                  ..._cipher.entries
                      .map((e) => Text("Symbol ${e.key} = ${e.value}",
                          style: const TextStyle(fontSize: 20)))
                      .toList(),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Text("Sequence:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            // Code Symbols (Dynamically generated)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _codeSymbols
                  .map((s) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(s,
                            style: const TextStyle(
                                fontSize: 40, fontWeight: FontWeight.bold)),
                      ))
                  .toList(),
            ),

            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 30),

            if (!_isSolved) ...[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: "Enter 4-digit code",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: _checkCode, child: const Text("SUBMIT CODE")),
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
