import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;

  const CustomBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFF5F5F5),
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? const Color(0xFFD0D0D0),
          width: 1.5,
        ),
      ),
      child: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: iconColor ?? Colors.black,
          size: 20,
        ),
        padding: EdgeInsets.zero,
        onPressed: onPressed ?? () => Navigator.pop(context),
      ),
    );
  }
}
