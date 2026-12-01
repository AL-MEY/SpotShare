import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

InputDecoration pillInputDecoration(
  BuildContext context, {
  String? hintText,
  Widget? prefixIcon,
  Widget? prefix,
  Widget? suffixIcon,
}) {
  final input = Theme.of(context).inputDecorationTheme;
  final radius = BorderRadius.circular(context.appTheme.radius.full);
  InputBorder? pill(InputBorder? border) => border is OutlineInputBorder
      ? border.copyWith(borderRadius: radius)
      : border;
  return InputDecoration(
    hintText: hintText,
    prefixIcon: prefixIcon,
    prefix: prefix,
    suffixIcon: suffixIcon,
    counterText: '',
    border: pill(input.border),
    enabledBorder: pill(input.enabledBorder),
    focusedBorder: pill(input.focusedBorder),
    errorBorder: pill(input.errorBorder),
    focusedErrorBorder: pill(input.focusedErrorBorder),
    disabledBorder: pill(input.disabledBorder),
  );
}
