// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import 'package:electrifind/services/game_service.dart';  
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:electrifind/models/user.dart';


class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final int gridSize = 9;

  List<List<int?>> board = List.generate(9, (_) => List.filled(9, null));
  List<List<bool>> errors = List.generate(9, (_) => List.filled(9, false));

  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 3));

  List<List<int>> puzzle = List.generate(9, (_) => List.filled(9, 0));
  List<List<int>> solution = List.generate(9, (_) => List.filled(9, 0));

  late User user;

  @override
  void initState() {
    super.initState();
    _fetchSudoku();
    _fetchUserInfo();
  }

  Future<void> _fetchSudoku() async {
    
    final Map<String, dynamic> data = await GameService().getNewSudoku();
    final List<List<dynamic>> puzzleData = List<List<dynamic>>.from(data['puzzle']);
    final List<List<dynamic>> solutionData = List<List<dynamic>>.from(data['solution']);

    setState(() {
      puzzle = puzzleData.map((row) => row.map((cell) => cell as int).toList()).toList();
      
      solution = solutionData.map((row) => row.map((cell) => cell as int).toList()).toList();

      _initializeBoard();
    });
  }

  void _fetchUserInfo() async {
    user = await UserService().getUserInfo();
  }

  void resetAll() {
    puzzle  = List.generate(9, (_) => List.filled(9, 0));
    solution = List.generate(9, (_) => List.filled(9, 0));
    board = List.generate(9, (_) => List.filled(9, null));
    errors = List.generate(9, (_) => List.filled(9, false));
  }

  void _initializeBoard() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (puzzle[i][j] != 0) {
          board[i][j] = puzzle[i][j];
        }
      }
    }
  }

  void handleSelectedCell(int row, int col) async {

    int? newValue = await _showNumberPickerDialog(row, col);

    setState(() {
      if (newValue == board[row][col]) {
        board[row][col] = null;
      } else {
        board[row][col] = newValue;
      }

      if (_validateAndCheckCompletion()) {
        _confettiController.play();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Column(
                children: [
                  Text(AppLocalizations.of(context)?.congratulations ?? "Enhorabona!"),
                  Text(AppLocalizations.of(context)?.wonFivePoints ?? "Has guanyat 5 punts"),
                ],
              ),
            );
          },
        );

        UserService().updateUserPoints(user.email, 'sudoku_complete');

        Future.delayed(const Duration(seconds: 3), () {
          Navigator.of(context).pop();
        });
      }
    });
  }

  bool _validateAndCheckCompletion() {
    bool isComplete = true;

    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (board[i][j] != null) {
          errors[i][j] = board[i][j] != solution[i][j];
          if (errors[i][j]) {
            isComplete = false;
          }
        } else {
          errors[i][j] = false;
          isComplete = false;
        }
      }
    }
    return isComplete;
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

  Widget _buildConfettiWidget({required Alignment alignment}) {
    return Align(
      alignment: alignment,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.sudokuGame ?? "Sudoku"),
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
                            if (puzzle[i][j] == 0) {
                              handleSelectedCell(i, j);
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: errors[i][j]
                                  ? Colors.red
                                  : (puzzle[i][j] == 0 ? Colors.white : Colors.grey[300]),
                              border: _getBorder(i, j),
                            ),
                            child: Center(
                              child: Text(
                                board[i][j]?.toString() ?? '',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: puzzle[i][j] == 0 ? Colors.black : altreTurquesa,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 30), 

                  ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(altreTurquesa),
                      padding: MaterialStateProperty.all<EdgeInsets>(
                        const EdgeInsets.symmetric(horizontal: 70, vertical: 10),
                      ),
                    ),
                    onPressed: () {
                      resetAll();
                       _fetchSudoku();
                    },
                    child: Text(
                      AppLocalizations.of(context)?.generateNew ?? "Generar nou!",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildConfettiWidget(alignment: Alignment.centerLeft),
            _buildConfettiWidget(alignment: Alignment.centerRight),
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
      title: Text(AppLocalizations.of(context)?.pickANumber ?? "Escull un número"),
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
                  color: selectedNumber == number ? altreTurquesa : Colors.grey[800],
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
