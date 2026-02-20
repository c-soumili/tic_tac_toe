import 'dart:math';

import 'package:tic_tac_toe/core/models/cell_state.dart';
import 'package:tic_tac_toe/core/models/game_board_model.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';

class AiPlayer {
  final List<int> _availablePositions = [];
  List<int> get getAvailablePositions => _availablePositions;

  final EndGameTerms _endGameTerms = EndGameTerms();

  void getPositions(List<CellValue> board) {
    _availablePositions.clear();
    for (int i = 0; i < board.length; i++) {
      if (board[i] == CellValue.empty) {
        _availablePositions.add(i);
      }
    }
  }

  // --------------------------------------------------
  // Public API
  // --------------------------------------------------

  /// AI move selection using Negamax (unbeatable).
  int placePawn(List<CellValue> board) {
    getPositions(board);

    int bestScore = -1000;
    int bestMove = _availablePositions.first;

    for (int pos in _availablePositions) {
      board[pos] = CellValue.playerO;

      // AI is playerO; after placing, the opponent (playerX) moves next
      final int score = -_negamax(board, CellValue.playerX, 1, pos);

      board[pos] = CellValue.empty;

      if (score > bestScore) {
        bestScore = score;
        bestMove = pos;
      }
    }

    return bestMove;
  }

  /// Random move selection (easy mode).
  int placeRandomPawn(List<CellValue> board) {
    getPositions(board);
    final random = Random();
    return _availablePositions[random.nextInt(_availablePositions.length)];
  }

  // --------------------------------------------------
  // Helper: build a throwaway GameBoardModel for hasWinner
  // --------------------------------------------------
  GameBoardModel _boardModel(List<CellValue> board) => GameBoardModel(
        board: board,
        playerX: UserModel(uId: "human", userName: "Human"),
        playerO: UserModel(uId: "ai", userName: "AI"),
        currentTurn: null,
        status: BoardStatus.playing,
        winner: null,
        createdAt: DateTime.now(),
      );

  // --------------------------------------------------
  // Terminal-state check
  // --------------------------------------------------
  int? _checkTerminal(List<CellValue> board, int lastMoveIndex, int depth) {
    if (lastMoveIndex >= 0 &&
        _endGameTerms.hasWinner(_boardModel(board), lastMoveIndex)) {
      return -(10 - depth);
    }

    if (!board.contains(CellValue.empty)) return 0;

    return null;
  }

  // --------------------------------------------------
  // Negamax core
  // --------------------------------------------------
  int _negamax(
    List<CellValue> board,
    CellValue currentPlayer,
    int depth,
    int lastMoveIndex,
  ) {
    final int? terminalScore = _checkTerminal(board, lastMoveIndex, depth);
    if (terminalScore != null) return terminalScore;

    final CellValue opponent = currentPlayer == CellValue.playerO
        ? CellValue.playerX
        : CellValue.playerO;

    int bestScore = -1000;

    for (int i = 0; i < board.length; i++) {
      if (board[i] != CellValue.empty) continue;

      board[i] = currentPlayer;
      final int value = -_negamax(board, opponent, depth + 1, i);
      board[i] = CellValue.empty;

      if (value > bestScore) bestScore = value;
    }

    return bestScore;
  }
}

// --------------------------------------------------
// End-game detection (win/draw checks)
// --------------------------------------------------
class EndGameTerms {
  Map<int, List<Set<int>>> winMap = {
    0: [
      {0, 1, 2},
      {0, 3, 6},
      {0, 4, 8},
    ],
    1: [
      {0, 1, 2},
      {1, 4, 7},
    ],
    2: [
      {0, 1, 2},
      {2, 5, 8},
      {2, 4, 6},
    ],
    3: [
      {3, 4, 5},
      {0, 3, 6},
    ],
    4: [
      {3, 4, 5},
      {1, 4, 7},
      {0, 4, 8},
      {2, 4, 6},
    ],
    5: [
      {3, 4, 5},
      {2, 5, 8},
    ],
    6: [
      {6, 7, 8},
      {0, 3, 6},
      {2, 4, 6},
    ],
    7: [
      {6, 7, 8},
      {1, 4, 7},
    ],
    8: [
      {6, 7, 8},
      {2, 5, 8},
      {0, 4, 8},
    ],
  };

  bool hasWinner(GameBoardModel gameboard, int entryIndex) {
    if (entryIndex < 0 || entryIndex > 8) {
      return false;
    }

    final CellValue currentVal = gameboard.board[entryIndex];

    if (currentVal == CellValue.empty) {
      return false;
    }

    for (Set<int> options in winMap[entryIndex]!) {
      bool isWinning = options.every((e) {
        return gameboard.board[e] == gameboard.board[entryIndex];
      });

      if (isWinning) {
        return true;
      }
    }

    return false;
  }

  bool isDraw(GameBoardModel gameboard) {
    return gameboard.board.every((val) => val != CellValue.empty);
  }
}
