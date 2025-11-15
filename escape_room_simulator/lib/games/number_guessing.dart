import 'package:flutter/material.dart';
import 'dart:math';

class NumberGuessingGame extends StatefulWidget {
  @override
  _NumberGuessingGameState createState() => _NumberGuessingGameState();
}

class _NumberGuessingGameState extends State<NumberGuessingGame> {
  final _controller = TextEditingController();
  // Range set to 1-10 for a quicker mini-game.
  final int _number = Random().nextInt(10) + 1; 
  String _message = "Guess a number between 1 and 10 to unlock the cell!";
  bool _isSolved = false;

  void _checkGuess() {
    final guess = int.tryParse(_controller.text);
    if (guess == null || guess < 1 || guess > 10) {
      setState(() {
        _message = "Please enter a valid number between 1 and 10.";
      });
      return;
    }

    setState(() {
      if (guess == _number) {
        _message = "Correct! The number was $_number. Puzzle solved!";
        _isSolved = true;
      } else if (guess < _number) {
        _message = "Too low! Try again.";
      } else {
        _message = "Too high! Try again.";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Number Guessing (1-10)')),
      body: SingleChildScrollView( // Prevents overflow
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.numbers, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (!_isSolved) ...[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: "Enter your guess",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _checkGuess, child: const Text("GUESS")),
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