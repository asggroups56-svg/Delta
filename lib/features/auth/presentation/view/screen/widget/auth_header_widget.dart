import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/images/app_images.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'auth_colors.dart';

/// Shared compact header used by the two pre-login screens.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showLanguage;
  final VoidCallback? onToggleLanguage;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLanguage = false,
    this.onToggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      color: AuthColors.header(context),
      padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: _BrandBlock()),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _PortalBadge(),
                  if (showLanguage) ...[
                    const SizedBox(width: 6),
                    _LanguageButton(onTap: onToggleLanguage),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AuthColors.text(context),
              fontSize: 23,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AuthColors.muted(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandBlock extends StatelessWidget {
  const _BrandBlock();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AuthColors.surfaceAlt(context),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AuthColors.brandBorder(context)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Image.asset(
              AppImages.assetsGlobalIconLogo,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DELTA  ASG',
                textDirection: ui.TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AuthColors.text(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppLocaleKey.loginAppTagline.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AuthColors.accent(context),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortalBadge extends StatelessWidget {
  const _PortalBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AuthColors.surfaceAlt(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuthColors.successBorder(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocaleKey.loginSecurePortal.tr(),
            style: TextStyle(
              color: AuthColors.success(context),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AuthColors.success(context),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _LanguageButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: AuthColors.field(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AuthColors.border(context)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.locale.languageCode == 'ar' ? 'EN' : 'AR',
                textDirection: ui.TextDirection.ltr,
                style: TextStyle(
                  color: AuthColors.text(context),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.language_rounded,
                color: AuthColors.accent(context),
                size: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
