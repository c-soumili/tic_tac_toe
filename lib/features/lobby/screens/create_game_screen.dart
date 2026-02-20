import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/data/services/deep_link_service.dart';
import 'package:tic_tac_toe/core/widgets/primary_button.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/core/widgets/default_area.dart';
import 'package:tic_tac_toe/core/widgets/field_header.dart';
import 'package:tic_tac_toe/core/widgets/primary_textfield.dart';
import 'package:tic_tac_toe/features/lobby/screens/qr_box.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CreateGameScreen extends StatefulWidget {
  const CreateGameScreen({super.key});

  @override
  State<CreateGameScreen> createState() => _CreateGameScreenState();
}

class _CreateGameScreenState extends State<CreateGameScreen> {
  final GameController _gameController = GameController();

  final TextEditingController controller = TextEditingController();

  late final String link;
  late final Uri linkUri;

  @override
  void initState() {
    super.initState();

    controller.text = _gameController.gameCode!;

    link = DeepLinkService().getGameLink(controller.text);
    linkUri = Uri.parse(link);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DefaultArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Spacer(),
            PrimaryTextfield(
              header: AppTextConstants.inviteCode,
              controller: controller,
              enabled: true,
              readOnly: true,
              suffixIcon: Icon(Icons.send),
              onSuffixTap: _onShareCode,
            ),
            SizedBox(height: 50),
            Text(
              AppTextConstants.or,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            SizedBox(height: 50),
            FieldHeader(header: AppTextConstants.scanQRCode),

            QRBox(
              child: QrImageView(
                data: link,
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
            Spacer(),
            PrimaryButton(
              onTap: () {
                Navigator.pushReplacementNamed(context, AppRoutes.game);
              },
              width: 81.0,
              valueText: AppTextConstants.done,
            ),
          ],
        ),
      ),
    );
  }

  void _onShareCode() {
    final ShareParams param = ShareParams(uri: linkUri);
    SharePlus.instance.share(param);
  }
}
