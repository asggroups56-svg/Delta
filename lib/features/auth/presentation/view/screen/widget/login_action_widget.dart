import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'auth_colors.dart';

class LoginSubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const LoginSubmitButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 47,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AuthColors.button(context),
          disabledBackgroundColor: AuthColors.button(
            context,
          ).withValues(alpha: 0.55),
          foregroundColor: AuthColors.buttonText(context),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: AuthColors.buttonText(context),
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      AppLocaleKey.loginBtn.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AuthColors.buttonText(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AuthColors.buttonText(context),
                    size: 18,
                  ),
                ],
              ),
      ),
    );
  }
}



class DemoLoginButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const DemoLoginButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 43,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          Icons.science_outlined,
          color: AuthColors.warning(context),
          size: 16,
        ),
        label: Text(
          AppLocaleKey.loginDemoButton.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AuthColors.warning(context),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AuthColors.surfaceAlt(context),
          side: BorderSide(color: AuthColors.warningBorder(context)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }
}
