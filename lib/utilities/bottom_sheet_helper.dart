import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class BottomSheetHelper{

  static Future bottomSheet({
    required BuildContext context,
    required Widget widget,
    Function? onDismiss,
    bool useSafeArea=true,
  }) async {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16.r))),
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: useSafeArea,
      builder: (BuildContext context)=> widget,).then((_) {
      if (onDismiss != null) onDismiss();
    });
  }

  /// Shows [widget] as a full-height side drawer that slides in from the
  /// trailing edge of the current text direction — so it enters from the
  /// right in LTR locales (English, etc.) and from the left in RTL
  /// locales (Arabic). The drawer is pinned to the trailing edge, has a
  /// fixed width, and dismisses with a matching slide-out animation.
  static Future<T?> sideDrawer<T>({
    required BuildContext context,
    required Widget widget,
    double? width,
    bool barrierDismissible = true,
    Function? onDismiss,
  }) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final slideBegin = isRtl ? const Offset(-1, 0) : const Offset(1, 0);

    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      useRootNavigator: true,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, _, __) {
        return SafeArea(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: Radius.circular(16.r),
                ),
              ),
              child: SizedBox(
                width: width ?? 420.w,
                height: double.infinity,
                child: widget,
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: slideBegin,
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ).then((value) {
      if (onDismiss != null) onDismiss();
      return value;
    });
  }

}
