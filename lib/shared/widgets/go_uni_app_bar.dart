import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

/// Consistent app bar with back when this route can pop.
class GoUniAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;

  const GoUniAppBar({
    super.key,
    required this.title,
    this.actions,
    this.backgroundColor,
    this.bottom,
  });

  static Widget? backLeading(BuildContext context, {Color? color}) {
    if (!Navigator.canPop(context)) return null;
    return IconButton(
      icon: Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.arrow_forward_ios_rounded
            : Icons.arrow_back_ios_new_rounded,
        color: color ?? kTextPrimary,
        size: 20,
      ),
      onPressed: () => Navigator.maybePop(context),
      tooltip: app.t('رجوع', 'Back'),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? kDarkCard.withValues(alpha: 0.95),
      foregroundColor: kTextPrimary,
      elevation: 0,
      centerTitle: true,
      leading: backLeading(context),
      automaticallyImplyLeading: false,
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w800,
          fontSize: 17,
          color: kTextPrimary,
        ),
      ),
      actions: actions,
      bottom: bottom,
    );
  }
}

/// Toolbar back chip for screens without a full [AppBar] (e.g. tab content).
class GoUniBackBar extends StatelessWidget {
  final VoidCallback? onBack;

  const GoUniBackBar({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    if (!Navigator.canPop(context)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: onBack ?? () => Navigator.maybePop(context),
          icon: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_ios_rounded
                : Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: kGold,
          ),
          label: Text(
            app.t('رجوع', 'Back'),
            style: GoogleFonts.cairo(
              color: kGold,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
