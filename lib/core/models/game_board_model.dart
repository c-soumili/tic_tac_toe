import 'package:tic_tac_toe/core/models/cell_state.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';

enum BoardStatus {
  waiting,
  playing,
  over;

  String toName() {
    switch (this) {
      case waiting:
        return "waiting";
      case playing:
        return "playing";
      case over:
        return "over";
    }
  }
}

class GameBoardModel {
  List<CellValue> board;
  bool isPhone;
  UserModel playerX;
  UserModel? playerO;
  UserModel? currentTurn;
  BoardStatus status;
  UserModel? winner;
  DateTime createdAt;

  GameBoardModel({
    required this.board,
    this.isPhone = false,
    required this.playerX,
    required this.playerO,
    required this.currentTurn,
    required this.status,
    required this.winner,
    required this.createdAt,
  });

  static GameBoardModel fromJson(Map<String, dynamic> json) {
    return GameBoardModel(
      board: (json['board'] as List).map((e) => CellValue.values[e]).toList(),
      isPhone: json['isPhone'],
      playerX: UserModel.fromJson(json['playerX']),
      playerO: json['playerO'] != null
          ? UserModel.fromJson(json['playerO'])
          : null,
      currentTurn: json['currentTurn'] != null
          ? UserModel.fromJson(json['currentTurn'])
          : null,
      status: BoardStatus.values[json['status']],
      winner: json['winner'] != null
          ? UserModel.fromJson(json['winner'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'board': board.map((cell) => cell.index).toList(),
      'isPhone': isPhone,
      'playerX': playerX.toJson(),
      'playerO': playerO?.toJson(),
      'currentTurn': currentTurn?.toJson(),
      'status': status.index,
      'winner': winner?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
