// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';

/// Small grey section heading used above groups of cards.
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      style: AppTextStyle.sectionTitle(
        context,
        color: AppColor.erpTextMuted(context),
      ),
    );

    if (trailing == null) {
      return Align(alignment: AlignmentDirectional.centerStart, child: text);
    }

    return Row(
      children: [
        Expanded(child: text),
        Gap(8.w),
        trailing!,
      ],
    );
  }
}
