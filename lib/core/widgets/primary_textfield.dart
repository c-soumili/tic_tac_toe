import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/field_header.dart';

class PrimaryTextfield extends StatefulWidget {
  final TextEditingController? controller;
  final bool? enabled;
  final bool? readOnly;
  final String? header;
  final String? hintText;
  final Icon? suffixIcon;
  final VoidCallback? onSuffixTap;
  const PrimaryTextfield({
    super.key,
    this.controller,
    this.enabled,
    this.readOnly,
    this.header,
    this.hintText,
    this.suffixIcon,
    this.onSuffixTap,
  });

  @override
  State<PrimaryTextfield> createState() => _PrimaryTextfieldState();
}

class _PrimaryTextfieldState extends State<PrimaryTextfield> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Visibility(
          visible: widget.header != null,
          child: FieldHeader(header: widget.header ?? ""),
        ),
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          readOnly: widget.readOnly ?? false,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
            fillColor: AppColorSwatch.white,
            filled: true,
            hintText: widget.hintText,
            hintStyle: Theme.of(context).textTheme.displayMedium!.copyWith(
              color: AppColorSwatch.primaryColor,
            ),
            suffixIcon: widget.suffixIcon == null
                ? null
                : GestureDetector(
                    onTap: widget.onSuffixTap,
                    child: Container(
                      color: Colors.transparent,
                      child: widget.suffixIcon,
                    ),
                  ),
            suffixIconColor: AppColorSwatch.primaryColor,
          ),
          style: Theme.of(context).textTheme.displayMedium,
          showCursor: false,
        ),
      ],
    );
  }
}
