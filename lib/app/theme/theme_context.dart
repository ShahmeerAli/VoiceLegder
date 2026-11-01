import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Shortcuts so widgets read theme values in one step:
/// `context.colors.brand`, `context.text.titleLarge`, `context.textStyles.amount`.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppTextStyles get textStyles => Theme.of(this).extension<AppTextStyles>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
