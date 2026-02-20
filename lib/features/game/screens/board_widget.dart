import 'package:flutter/material.dart';
import 'package:tic_tac_toe/features/ai/ai_player.dart';
import 'package:tic_tac_toe/core/models/cell_state.dart';
import 'package:tic_tac_toe/core/models/game_board_model.dart';
import 'package:tic_tac_toe/core/widgets/cell.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';

class BoardWidget extends StatefulWidget {
  final GameBoardModel gameboard;
  final int numberOfGrid;
  const BoardWidget({super.key, this.numberOfGrid = 3, required this.gameboard});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> {
  final AuthController _authController = AuthController();
  final GameController _gameController = GameController();

  final AiPlayer _aiPlayer = AiPlayer();

  late int n;
  late List<CellValue> tempData;

  @override
  void initState() {
    super.initState();
    n = widget.numberOfGrid;
    tempData = List.filled(n * n, CellValue.empty);
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final double boardSize = size.shortestSide * 0.8;

    return Center(
      child: SizedBox(
        height: boardSize,
        width: boardSize,
        child: GridView.builder(
          itemCount: n * n,
          padding: EdgeInsets.zero,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: n,
            childAspectRatio: 1,
            crossAxisSpacing: 1,
            mainAxisSpacing: 1,
          ),
          itemBuilder: (BuildContext context, int index) => Cell(
            isActive: widget.gameboard.board[index] == CellValue.empty,
            isPlayer:
                widget.gameboard.currentTurn?.uId ==
                _authController.currentUser?.uId,
            isTopLeft: index == 0,
            isTopRight: index == n - 1,
            isBottomRight: index == (n * n) - 1,
            isBottomLeft: index == n * (n - 1),
            onCellTap: () => widget.gameboard.isPhone
                ? _handlePhoneMove(index)
                : _handleFriendMove(index),
            cellChild: Center(
              child: widget.gameboard.board[index].buildCellValue(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handlePhoneMove(int index) async {
    debugPrint("==>> Entered  _handlePhoneMove!!!");
    GameBoardModel gameBoard = widget.gameboard;
    int onFilled = index;

    if (gameBoard.board[index] != CellValue.empty) {
      return;
    }

    List<CellValue> board = gameBoard.board;

    setState(() {
      board[index] = CellValue.playerX;
    });

    debugPrint("==>> Entering isOver --->>>>>>");

    bool isOver = await _gameController.isGameOverWithPhone(
      gameBoard: gameBoard,
      onFilled: onFilled,
    );

    debugPrint("===>>> isOver: $isOver");

    if (!isOver) {
      debugPrint("==>> Entered if !!!");

      gameBoard.currentTurn = null;
      gameBoard.status = BoardStatus.playing;

      _gameController.gameBoard = gameBoard;

      await Future.delayed(Duration(milliseconds: 500));

      onFilled = _aiPlayer.placePawn(board);

      debugPrint("===>>> filled: $onFilled");

      setState(() {
        board[onFilled] = CellValue.playerO;
      });

      debugPrint("==>> updated UI");

      isOver = await _gameController.isGameOverWithPhone(
        gameBoard: gameBoard,
        onFilled: onFilled,
      );
      debugPrint("===>>> isOver: $isOver");

      if (!isOver) {
        gameBoard.currentTurn = gameBoard.playerX;
        gameBoard.status = BoardStatus.playing;
        await _gameController.nextMoveWithPhone(gameBoard: gameBoard);
        debugPrint("==>> triggered next move!");
      }
    }

    return;
  }

  Future<void> _handleFriendMove(int index) async {
    GameBoardModel gameBoard = widget.gameboard;

    if (gameBoard.board[index] != CellValue.empty ||
        gameBoard.currentTurn?.uId != _authController.currentUser?.uId) {
      return;
    }

    List<CellValue> board = gameBoard.board;

    final bool isPlayerXTurn =
        gameBoard.currentTurn?.uId == gameBoard.playerX.uId;

    setState(() {
      isPlayerXTurn
          ? board[index] = CellValue.playerX
          : board[index] = CellValue.playerO;
    });

    final bool isOver = await _gameController.isGameOver(
      gameBoard: gameBoard,
      onFilled: index,
    );

    if (!isOver) {
      await _gameController.nextMove(gameBoard: gameBoard);
    }

    return;
  }
}
