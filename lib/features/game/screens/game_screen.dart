import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/image_constants.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/game_board_model.dart';
import 'package:tic_tac_toe/core/widgets/info_text.dart';
import 'package:tic_tac_toe/core/widgets/fetch_data_loader.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/default_area.dart';
import 'package:tic_tac_toe/core/widgets/primary_button.dart';
import 'package:tic_tac_toe/features/game/screens/board_widget.dart';
import 'package:tic_tac_toe/core/widgets/end_alert.dart';
import 'package:tic_tac_toe/features/game/screens/player_label.dart';
import 'package:tic_tac_toe/core/widgets/quit_alert.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final AuthController _authController = AuthController();

  final GameController _gameController = GameController();

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColorSwatch.backgroundShade,
      body: StreamBuilder<ResultStatus<GameBoardModel>>(
        stream: _gameController.watchGame(),
        builder: (_, AsyncSnapshot<ResultStatus<GameBoardModel>> snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: FetchDataLoader(
                height: size.height * 0.5,
                width: size.width * 0.8,
              ),
            );
          }

          final ResultStatus<GameBoardModel> result = snapshot.data!;

          switch (result) {
            case Success(data: final gameboard):
              if (gameboard?.status == BoardStatus.over) {
                return _buildGamePageView(
                  context: context,
                  gameboard: gameboard!,
                  isOver: true,
                  isDraw: gameboard.winner == null,
                  isWinner:
                      gameboard.winner?.uId == _authController.currentUser?.uId,
                );
              } else {
                _gameController.gameBoard = gameboard!;
                return _buildGamePageView(
                  context: context,
                  gameboard: _gameController.gameBoard!,
                  isOver: false,
                );
              }

            case FirebaseFailure(error: final error):
              return Center(child: InfoText(message: error.getErrorMessage()));

            case InternalFailure(error: final error):
              return Center(child: InfoText(message: error.getErrorMessage()));

            default:
              return SizedBox();
          }
        },
      ),
    );
  }

  Widget _buildGamePageView({
    required BuildContext context,
    required GameBoardModel gameboard,
    required bool isOver,
    bool? isWinner,
    bool? isDraw,
  }) {
    return Stack(
      children: <Widget>[
        DefaultArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Expanded(
                    child: PlayerLabel(
                      name: gameboard.playerX.userName,
                      color: gameboard.currentTurn?.uId == gameboard.playerX.uId
                          ? AppColorSwatch.player1Color
                          : AppColorSwatch.black,
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text(
                      AppTextConstants.vs,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        color: AppColorSwatch.secondaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: PlayerLabel(
                      name: gameboard.playerO?.userName ?? "Phone",
                      color: gameboard.playerO == null
                          ? AppColorSwatch.player2Color
                          : gameboard.currentTurn?.uId == gameboard.playerO?.uId
                          ? AppColorSwatch.player2Color
                          : AppColorSwatch.black,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Center(
                child: Visibility(
                  visible: gameboard.playerO != null,
                  child: Text(
                    "${gameboard.currentTurn == null ? "Phone" : gameboard.currentTurn!.userName}'s turn",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              SizedBox(height: 25),
              BoardWidget(gameboard: gameboard),
              Spacer(),
              PrimaryButton(
                valueText: AppTextConstants.quitGame,
                color: AppColorSwatch.quitColor,
                width: 125,
                onTap: () {
                  showAdaptiveDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (_) {
                      return QuitAlert(
                        onCancel: () => Navigator.of(context).pop(),
                        onQuit: () => gameboard.isPhone
                            ? _handleQuitvsPhone(
                                context: context,
                                gameboard: gameboard,
                              )
                            : _handleQuitvsFriend(
                                context: context,
                                gameboard: gameboard,
                              ),
                      );
                    },
                  );
                },
              ),
              Spacer(),
            ],
          ),
        ),
        Visibility(
          visible: isOver,
          child: Container(
            height: double.maxFinite,
            width: double.maxFinite,
            color: Colors.black45,
          ),
        ),
        Visibility(
          visible: isOver,
          child: EndAlert(
            titleIcon: isOver == true
                ? isDraw == true
                      ? AppImageConstants.drawAlertLabel
                      : isWinner == true
                      ? AppImageConstants.winnerAlertLabel
                      : AppImageConstants.loserAlertLabel
                : null,
            message: isOver == true
                ? isDraw == true
                      ? AppTextConstants.drawMessage
                      : isWinner == true
                      ? AppTextConstants.winnerMessage
                      : AppTextConstants.loserMessage
                : "",

            onTap: () {
              Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));
            },
          ),
        ),
      ],
    );
  }

  Future<void> _handleQuitvsPhone({
    required BuildContext context,
    required GameBoardModel gameboard,
  }) async {
    await _gameController.onQuitWithPhone(gameboard);

    if (!context.mounted) {
      return;
    }
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));

    return;
  }

  Future<void> _handleQuitvsFriend({
    required BuildContext context,
    required GameBoardModel gameboard,
  }) async {
    await _gameController.handleQuit(gameboard);

    if (!context.mounted) {
      return;
    }
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));

    return;
  }
}
