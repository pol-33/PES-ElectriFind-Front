// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final int gridSize = 9;

  List<List<int?>> board = List.generate(9, (_) => List.filled(9, null));
  List<List<bool>> errors = List.generate(9, (_) => List.filled(9, false));

  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 5));


  // A sample Sudoku puzzle (0 represents empty cells)
  final List<List<int>> initialBoard = [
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

  // Solved Sudoku board for validation
  final List<List<int>> solvedBoard = [
    [5, 3, 4, 6, 7, 8, 9, 1, 2],
    [6, 7, 2, 1, 9, 5, 3, 4, 8],
    [1, 9, 8, 3, 4, 2, 5, 6, 7],
    [8, 5, 9, 7, 6, 1, 4, 2, 3],
    [4, 2, 6, 8, 5, 3, 7, 9, 1],
    [7, 1, 3, 9, 2, 4, 8, 5, 6],
    [9, 6, 1, 5, 3, 7, 2, 8, 4],
    [2, 8, 7, 4, 1, 9, 6, 3, 5],
    [3, 4, 5, 2, 8, 6, 1, 7, 9],
  ];

  @override
  void initState() {
    super.initState();
    _initializeBoard();
  }

  void _initializeBoard() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (initialBoard[i][j] != 0) {
          board[i][j] = initialBoard[i][j];
        }
      }
    }
  }

  void _onTileTapped(int row, int col) async {
    int? newValue = await _showNumberPickerDialog(row, col);
    setState(() {
      if (newValue == board[row][col]) {
        board[row][col] = null;
      } else {
        board[row][col] = newValue;
      }
      _validateBoard();
      if (_isBoardComplete()) {
        print('Board is complete!');
        _confettiController.play();
      }
    });
  }

  bool _isBoardComplete() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (board[i][j] != solvedBoard[i][j]) {
          return false;
        }
      }
    }
    return true;
  }

  void _validateBoard() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (board[i][j] != null) {
          errors[i][j] = board[i][j] != solvedBoard[i][j];
        } else {
          errors[i][j] = false;
        }
      }
    }
  }

  Future<int?> _showNumberPickerDialog(int row, int col) {
    return showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return NumberPickerDialog(
          row: row,
          col: col,
          currentValue: board[row][col],
        );
      },
    );
  }

  Border _getBorder(int row, int col) {
    BorderSide thick = const BorderSide(width: 2.0, color: Colors.black);
    BorderSide thin = const BorderSide(width: 1.0, color: Colors.black);

    return Border(
      top: row % 3 == 0 ? thick : thin,
      left: col % 3 == 0 ? thick : thin,
      right: (col + 1) % 3 == 0 ? thick : thin,
      bottom: (row + 1) % 3 == 0 ? thick : thin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku Game'),
      ),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < gridSize; i++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int j = 0; j < gridSize; j++)
                        GestureDetector(
                          onTap: () {
                            if (initialBoard[i][j] == 0) {
                              _onTileTapped(i, j);
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: errors[i][j]
                                  ? Colors.red
                                  : (initialBoard[i][j] == 0 ? Colors.white : Colors.grey[300]),
                              border: _getBorder(i, j),
                            ),
                            child: Center(
                              child: Text(
                                board[i][j]?.toString() ?? '',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: initialBoard[i][j] == 0 ? Colors.black : Colors.blue,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: MediaQuery.of(context).size.height / 2, // Altura centrada en la pantalla
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple
              ], 
            ),
          ),

          Positioned(
            right: 0,
            top: MediaQuery.of(context).size.height / 2, // Altura centrada en la pantalla
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple
              ], 
            ),
          ),

        ],
      ),
    );
  }
}

class NumberPickerDialog extends StatefulWidget {
  final int row;
  final int col;
  final int? currentValue;

  const NumberPickerDialog({
    super.key,
    required this.row,
    required this.col,
    required this.currentValue,
  });

  @override
  _NumberPickerDialogState createState() => _NumberPickerDialogState();
}

class _NumberPickerDialogState extends State<NumberPickerDialog> {
  int? selectedNumber;

  @override
  void initState() {
    super.initState();
    selectedNumber = widget.currentValue;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pick a number'),
      content: SizedBox(
        width: double.minPositive,
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          children: List.generate(9, (index) {
            int number = index + 1;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedNumber = number;
                });
                Navigator.of(context).pop(selectedNumber);
              },
              child: Container(
                margin: const EdgeInsets.all(4.0),
                decoration: BoxDecoration(
                  color: selectedNumber == number ? Colors.blue : Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black),
                ),
                child: Center(
                  child: Text(
                    number.toString(),
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
