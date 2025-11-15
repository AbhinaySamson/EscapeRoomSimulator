import 'package:flutter/material.dart';
import 'dart:math';

class TileShufflePuzzle extends StatefulWidget {
  @override
  _TileShufflePuzzleState createState() => _TileShufflePuzzleState();
}

class _TileShufflePuzzleState extends State<TileShufflePuzzle> {
  List<int> tiles = [];
  int gridSize = 4; // 4x4
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    resetTiles();
  }

  void resetTiles() {
    tiles = List.generate(gridSize * gridSize, (index) => index);
    tiles.shuffle(Random());
    // ensure not already solved
    if (isSolved()) {
      // simple shuffle again until not solved
      tiles.shuffle(Random());
    }
    _isSolved = false;
    setState(() {});
  }

  bool isSolved() {
    for (int i = 0; i < tiles.length; i++) {
      if (tiles[i] != i) return false;
    }
    return true;
  }

  void swapTiles(int index) {
    if (_isSolved) return;
    int emptyIndex = tiles.indexOf(0);

    List<int> allowed = [];
    if (emptyIndex - gridSize >= 0) allowed.add(emptyIndex - gridSize);
    if (emptyIndex + gridSize < tiles.length) allowed.add(emptyIndex + gridSize);
    if (emptyIndex % gridSize != 0) allowed.add(emptyIndex - 1);
    if (emptyIndex % gridSize != gridSize - 1) allowed.add(emptyIndex + 1);

    if (allowed.contains(index)) {
      setState(() {
        int temp = tiles[index];
        tiles[index] = tiles[emptyIndex];
        tiles[emptyIndex] = temp;
      });

      if (isSolved()) {
        setState(() {
          _isSolved = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double gridPadding = 12;
    return Scaffold(
      appBar: AppBar(
        title: Text("Tile Shuffle Puzzle"),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: resetTiles),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                itemCount: tiles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridSize,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                ),
                itemBuilder: (context, index) {
                  final value = tiles[index];
                  return GestureDetector(
                    onTap: () => swapTiles(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: value == 0 ? Colors.black26 : Colors.blueAccent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: value == 0
                            ? SizedBox()
                            : Text("${value}", style: TextStyle(fontSize: 22, color: Colors.white)),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 12),
            if (_isSolved) ...[
              Text("Congratulations — puzzle solved!", style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: resetTiles,
                child: Text("Play Again"),
              ),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text("CONTINUE TO DOORS"),
              ),
            ] else ...[
              Text("Tap a tile adjacent to the empty space to move it.", textAlign: TextAlign.center),
              SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
