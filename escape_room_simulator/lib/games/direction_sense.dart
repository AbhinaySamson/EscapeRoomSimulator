import 'package:flutter/material.dart';
import 'dart:math';

class DirectionSenseGame extends StatefulWidget {
  @override
  _DirectionSenseGameState createState() => _DirectionSenseGameState();
}

class _DirectionSenseGameState extends State<DirectionSenseGame> {
  final rnd = Random();
  List<String> moves = [];
  String correctAnswer = '';
  List<String> options = [];
  String feedback = '';
  bool _isSolved = false;

  static const dirs = ['North', 'East', 'South', 'West'];

  @override
  void initState() {
    super.initState();
    generateChallenge();
  }

  void generateChallenge() {
    int nMoves = 2 + rnd.nextInt(3); // 2..4 moves
    moves = List.generate(nMoves, (_) {
      int dist = 1 + rnd.nextInt(9); // 1..9
      String dir = dirs[rnd.nextInt(4)];
      return '$dist m $dir';
    });

    double x = 0, y = 0;
    for (var m in moves) {
      var parts = m.split(' ');
      int d = int.tryParse(parts[0]) ?? 0;
      String dir = parts[2];
      if (dir == 'North') y += d;
      if (dir == 'South') y -= d;
      if (dir == 'East') x += d;
      if (dir == 'West') x -= d;
    }

    correctAnswer = _vectorToCompass(x, y);
    Set<String> set = {correctAnswer};
    while (set.length < 4) {
      set.add(_randomCompassExcept(correctAnswer));
    }
    options = set.toList()..shuffle();
    feedback = '';
    _isSolved = false;
    setState(() {});
  }

  String _vectorToCompass(double x, double y) {
    if (x == 0 && y == 0) return 'Same place';
    double angle = atan2(y, x) * 180 / pi;
    if (angle >= 67.5 && angle < 112.5) return 'North';
    if (angle >= 22.5 && angle < 67.5) return 'North-East';
    if ((angle >= -22.5 && angle < 22.5)) return 'East';
    if (angle >= -67.5 && angle < -22.5) return 'South-East';
    if (angle >= -112.5 && angle < -67.5) return 'South';
    if (angle >= -157.5 && angle < -112.5) return 'South-West';
    if (angle >= 112.5 && angle < 157.5) return 'North-West';
    return 'West';
  }

  String _randomCompassExcept(String except) {
    List<String> comps = [
      'North','North-East','East','South-East','South','South-West','West','North-West','Same place'
    ];
    comps.remove(except);
    return comps[rnd.nextInt(comps.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Direction Sense Game'),
        actions: [
          IconButton(onPressed: generateChallenge, icon: Icon(Icons.refresh))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Moves:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            ...moves.map((m) => Text(m, style: TextStyle(fontSize: 16))).toList(),
            SizedBox(height: 18),
            Text('Which direction is the person from the starting point?', style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: options.map((opt) {
                return ElevatedButton(
                  onPressed: _isSolved ? null : () {
                    setState(() {
                      if (opt == correctAnswer) {
                        feedback = 'Correct! ($correctAnswer)';
                        _isSolved = true;
                      } else {
                        feedback = 'Wrong — correct is $correctAnswer';
                        _isSolved = false;
                      }
                    });
                  },
                  child: Text(opt),
                );
              }).toList(),
            ),
            SizedBox(height: 16),
            Text(feedback, style: TextStyle(fontSize: 18)),
            Spacer(),
            if (_isSolved) ...[
              ElevatedButton(
                onPressed: generateChallenge,
                child: Text('Play Again'),
              ),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text('CONTINUE TO DOORS'),
              ),
            ] else
              Text('Tip: press the refresh icon to get a new challenge.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
