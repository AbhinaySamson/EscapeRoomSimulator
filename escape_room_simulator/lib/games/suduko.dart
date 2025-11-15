import 'package:flutter/material.dart';

class Sudoku9x9 extends StatefulWidget {
  @override
  _Sudoku9x9State createState() => _Sudoku9x9State();
}

class _Sudoku9x9State extends State<Sudoku9x9> {
  final List<List<int>> initial = [
    [5, 3, 0, 0, 7, 0, 0, 0, 0],
    [6, 0, 0, 1, 9, 5, 0, 0, 0],
    [0, 9, 8, 0, 0, 0, 0, 6, 0],
    [8, 0, 0, 0, 6, 0, 0, 0, 3],
    [4, 0, 0, 8, 0, 3, 0, 0, 1],
    [7, 0, 0, 0, 2, 0, 0, 0, 6],
    [0, 6, 0, 0, 0, 0, 2, 8, 0],
    [0, 0, 0, 4, 1, 9, 0, 0, 5],
    [0, 0, 0, 0, 8, 0, 0, 7, 9],
  ];

  final List<List<int>> solution = [
    [5,3,4,6,7,8,9,1,2],
    [6,7,2,1,9,5,3,4,8],
    [1,9,8,3,4,2,5,6,7],
    [8,5,9,7,6,1,4,2,3],
    [4,2,6,8,5,3,7,9,1],
    [7,1,3,9,2,4,8,5,6],
    [9,6,1,5,3,7,2,8,4],
    [2,8,7,4,1,9,6,3,5],
    [3,4,5,2,8,6,1,7,9],
  ];

  late List<List<int>> grid;
  late List<List<bool>> fixed;
  late List<List<bool>> wrong;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    resetGrid();
  }

  void resetGrid() {
    grid = List.generate(9, (r) => List.generate(9, (c) => initial[r][c]));
    fixed = List.generate(9, (r) => List.generate(9, (c) => initial[r][c] != 0));
    wrong = List.generate(9, (r) => List.generate(9, (c) => false));
    _solved = false;
    setState(() {});
  }

  void checkSolution() {
    bool allCorrect = true;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        wrong[r][c] = false;
        if (grid[r][c] != solution[r][c]) {
          if (!fixed[r][c]) wrong[r][c] = true;
          allCorrect = false;
        }
      }
    }
    setState(() {});
    if (allCorrect) {
      setState(() {
        _solved = true;
      });
    } else {
      // not fully correct
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Some entries are incorrect. Wrong cells are highlighted.')));
    }
  }

  void setCell(int r, int c, int value) {
    if (fixed[r][c] || _solved) return;
    setState(() {
      grid[r][c] = value;
    });
  }

  Widget buildCell(int r, int c) {
    bool isFixed = fixed[r][c];
    bool isWrong = wrong[r][c];
    int v = grid[r][c];
    return GestureDetector(
      onTap: () async {
        if (isFixed || _solved) return;
        int? chosen = await showDialog<int>(
          context: context,
          builder: (_) => NumberPickerDialog(initialValue: v),
        );
        if (chosen != null) setCell(r, c, chosen);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isFixed ? Colors.grey[300] : (isWrong ? Colors.red[200] : Colors.white),
          border: Border(
            top: BorderSide(color: Colors.black),
            left: BorderSide(color: Colors.black),
            right: BorderSide(color: c % 3 == 2 ? Colors.black : Colors.grey),
            bottom: BorderSide(color: r % 3 == 2 ? Colors.black : Colors.grey),
          ),
        ),
        child: Center(
          child: Text(
            v == 0 ? '' : v.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: isFixed ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width * 0.95;
    size = size > 600 ? 600 : size;
    return Scaffold(
      appBar: AppBar(
        title: Text('Sudoku 9x9'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: resetGrid),
          IconButton(icon: Icon(Icons.check), onPressed: checkSolution),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: size,
                height: size,
                padding: EdgeInsets.all(4),
                color: Colors.black,
                child: GridView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 9,
                    childAspectRatio: 1,
                  ),
                  itemCount: 81,
                  itemBuilder: (context, index) {
                    int r = index ~/ 9;
                    int c = index % 9;
                    return buildCell(r, c);
                  },
                ),
              ),
              SizedBox(height: 12),
              Text('Tap an empty cell to enter a number (1–9).'),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(onPressed: checkSolution, child: Text('Check')),
                  SizedBox(width: 12),
                  ElevatedButton(onPressed: resetGrid, child: Text('Reset')),
                ],
              ),
              SizedBox(height: 16),
              if (_solved) ...[
                Text('Congratulations — Sudoku solved!', style: TextStyle(fontSize: 16)),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: Text('CONTINUE TO DOORS'),
                ),
              ],
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class NumberPickerDialog extends StatefulWidget {
  final int initialValue;
  NumberPickerDialog({this.initialValue = 0});
  @override
  _NumberPickerDialogState createState() => _NumberPickerDialogState();
}

class _NumberPickerDialogState extends State<NumberPickerDialog> {
  int value = 0;
  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Pick number (0 clears)'),
      content: Wrap(
        spacing: 8,
        children: List.generate(10, (i) {
          return ChoiceChip(
            label: Text(i.toString()),
            selected: value == i,
            onSelected: (_) => setState(() => value = i),
          );
        }),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, value), child: Text('OK')),
      ],
    );
  }
}
