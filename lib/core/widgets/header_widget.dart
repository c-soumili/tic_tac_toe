import 'package:flutter/material.dart';

class HeaderWidget extends StatelessWidget {
  final String headerText;
  final String? imagePath;
  const HeaderWidget({super.key, required this.headerText, this.imagePath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 94,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Visibility(
            visible: imagePath?.isNotEmpty ?? false,
            child: (imagePath != null) ? Image.asset(imagePath!) : SizedBox(),
          ),
          Visibility(visible: imagePath?.isNotEmpty ?? false, child: Spacer()),
          Text(headerText, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
