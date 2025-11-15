import 'package:flutter/material.dart';
import 'dart:math';

class SimonSequenceGame extends StatefulWidget {
  @override
  _SimonSequenceGameState createState() => _SimonSequenceGameState();
}

class _SimonSequenceGameState extends State<SimonSequenceGame> {
  static const List<Color> _colors = [Colors.red, Colors.green, Colors.blue, Colors.yellow];
  
  // New: Define the progressive difficulty targets
  static const int _startLength = 3;
  static const int _maxLevel = 5; // Winning sequence length

  List<int> _sequence = []; 
  List<int> _playerInput = [];
  int _highlightedIndex = -1;
  late int _currentLevelLength; // The required sequence length for the current turn
  
  String _message = "Watch the sequence closely!";
  bool _isProcessing = true; // True while showing sequence
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    _currentLevelLength = _startLength; // Start the required length at 3
    WidgetsBinding.instance.addPostFrameCallback((_) => _startGame());
  }

  void _startGame() {
    _sequence = List.generate(_currentLevelLength, (_) => Random().nextInt(4)); // Generate a sequence of the required length
    _showSequence();
  }

  Future<void> _showSequence() async {
    setState(() {
      _isProcessing = true;
      _playerInput = [];
      _message = "Level ${_currentLevelLength - 2}/3: Watch the ${_currentLevelLength} steps!";
    });

    await Future.delayed(const Duration(milliseconds: 700));

    for (int index in _sequence) {
      if (!mounted) return;
      setState(() => _highlightedIndex = index);
      await Future.delayed(const Duration(milliseconds: 400)); 
      setState(() => _highlightedIndex = -1);
      await Future.delayed(const Duration(milliseconds: 200)); 
    }

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _message = "Now repeat the sequence!";
    });
  }

  void _handlePlayerTap(int index) {
    if (_isProcessing || _isSolved) return;

    setState(() {
      _playerInput.add(index);
      _highlightedIndex = index;
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _highlightedIndex = -1);
      _checkInput();
    });
  }

  void _checkInput() {
    int currentLength = _playerInput.length;

    if (_playerInput[currentLength - 1] != _sequence[currentLength - 1]) {
      // Failed: Restart current level
      setState(() {
        _message = "Incorrect! Sequence failed. Restarting current level...";
        _isProcessing = true;
      });
      Future.delayed(const Duration(milliseconds: 1500), () => _showSequence());
      return;
    }

    if (currentLength == _currentLevelLength) {
      if (_currentLevelLength == _maxLevel) {
        // WINNING CONDITION: Completed 5-step sequence
        setState(() {
          _message = "SOLVED! Memory unlocked.";
          _isSolved = true;
        });
      } else {
        // Correct, advance to the next difficulty level
        setState(() {
          _message = "Correct! Advancing to the next level...";
          _currentLevelLength++; // Increase the required length (e.g., from 3 to 4)
        });
        Future.delayed(const Duration(milliseconds: 1500), () => _startGame()); // Start next level
      }
    }
  }

  Widget _buildButton(int index) {
    bool isHighlighted = _highlightedIndex == index;
    return GestureDetector(
      onTap: _isProcessing || _isSolved ? null : () => _handlePlayerTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: _colors[index].withOpacity(isHighlighted ? 1.0 : 0.7),
          borderRadius: BorderRadius.circular(15), 
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: _colors[index],
                    blurRadius: 10, 
                    spreadRadius: 3, 
                  )
                ]
              : [],
          border: Border.all(color: Colors.white, width: 3), 
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Game: Simon Sequence (Progressive)')),
      body: SingleChildScrollView( // Prevents overflow
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lightbulb, size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            Text(_message, 
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _isSolved ? Colors.green.shade700 : Colors.black87),
            ),
            if (!_isSolved)
              Text(
                'Current Goal: ${_currentLevelLength} steps (Level ${_currentLevelLength - 2} of 3)',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 15,
              runSpacing: 15,
              children: List.generate(4, (index) => _buildButton(index)),
            ),
            const SizedBox(height: 30),
            if (_isSolved)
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
