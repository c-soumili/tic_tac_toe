import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class Cell extends StatefulWidget {
  final bool isActive;
  final bool isPlayer;
  final bool isTopRight, isTopLeft, isBottomLeft, isBottomRight;
  final Widget cellChild;
  final VoidCallback? onCellTap;
  const Cell({
    super.key,
    this.isPlayer = true,
    this.isActive = true,
    this.isTopRight = false,
    this.isTopLeft = false,
    this.isBottomLeft = false,
    this.isBottomRight = false,
    required this.cellChild,
    this.onCellTap,
  });

  @override
  State<Cell> createState() => _CellState();
}

class _CellState extends State<Cell> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onCellTap,
      child: Container(
        height: double.maxFinite,
        width: double.maxFinite,
        decoration: BoxDecoration(
          color: !widget.isActive
              ? Colors.white38
              : !widget.isPlayer
              ? Colors.black12
              : AppColorSwatch.white,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(widget.isTopRight ? 24.0 : 0.0),
            topLeft: Radius.circular(widget.isTopLeft ? 24.0 : 0.0),
            bottomLeft: Radius.circular(widget.isBottomLeft ? 24.0 : 0.0),
            bottomRight: Radius.circular(widget.isBottomRight ? 24.0 : 0.0),
          ),
        ),
        child: widget.cellChild,
      ),
    );
  }
}
