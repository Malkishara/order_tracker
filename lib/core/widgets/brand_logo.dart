import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({this.fontSize = 36, super.key});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      'LOGO',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        color: AppTheme.primary,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: 2.4,
      ),
    );
  }
}
