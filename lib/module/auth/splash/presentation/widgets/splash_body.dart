import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:template/generated/assets.dart';
import 'package:template/utilities/text_style_helper.dart';

class SplashBody extends StatelessWidget {
  const SplashBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          Assets.assets.images.splashIc.path,
          width: 280.w,
          fit: BoxFit.contain,
        ),
        Gap(24.h),
        const CircularProgressIndicator(),
        Gap(16.h),
        Text(
          'Test Text Response',
          style: TextStyleHelper.of(context).s32SemiBoldTextStyle,
        ),
      ],
    );
  }
}
