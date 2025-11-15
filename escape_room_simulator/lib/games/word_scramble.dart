import 'package:flutter/material.dart';
import 'dart:math';

class WordScrambleGame extends StatefulWidget {
  @override
  _WordScrambleGameState createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame> {
  final List<String> _words = [
    "escape", "puzzle", "flutter", "mystery", "secret", "clue", "cipher", "riddle",
    "unlock", "door", "keypad", "challenge", "brain", "logic", "mission", "adventure",
    "quest", "hidden", "vault", "password", "trap", "code", "lockdown", "timer",
    "switch", "portal", "dimension", "shadow", "mirror", "signal", "light",
    "darkness", "guardian", "treasure", "escapee", "lab", "intel", "mission",
    "vaulted", "ciphered", "agent", "bunker", "gadget", "decode", "pyramid",
    "matrix", "zone", "control", "sequence", "decode", "breaker", "maze",
    "evidence", "reactor", "laser", "trigger", "operator", "guardian", "sensor", "rescue",
    "mission", "dungeon", "signal", "portal", "dimension", "vault", "logic", "cipher", "danger"
  ];

  late String _word;
  late String _scrambledWord;
  final _controller = TextEditingController();
  String _message = "Unscramble the word!";
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    _word = _words[Random().nextInt(_words.length)];
    String newScrambled;
    do {
      newScrambled = (_word.split("")..shuffle()).join();
    } while (newScrambled == _word);
    _scrambledWord = newScrambled;
    _message = "Unscramble the word!";
    _isSolved = false;
    _controller.clear();
  }

  void _checkWord() {
    if (_controller.text.toLowerCase().trim() == _word) {
      setState(() {
        _message = "✅ Correct! The word was $_word.";
        _isSolved = true;
      });
    } else {
      setState(() {
        _message = "❌ Wrong! Try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Word Scramble')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.text_fields, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            Text("Scrambled:",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.orange.shade700)),
            const SizedBox(height: 5),
            Text(_scrambledWord.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4)),
            const SizedBox(height: 30),
            Text(_message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            if (!_isSolved) ...[
              TextField(
                controller: _controller,
                textAlign: TextAlign.center,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: "Enter word",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _checkWord, child: const Text("SUBMIT")),
            ] else
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("CONTINUE TO DOORS"),
              ),
          ],
        ),
      ),
    );
  }
}
