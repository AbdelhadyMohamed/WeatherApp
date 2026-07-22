import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DialogHelper{
  final BuildContext context;

  DialogHelper({required this.context,});

  factory DialogHelper.custom({required BuildContext context}){
    return DialogHelper(context: context);
  }

  void customDialog({required Widget dialogWidget,bool dismiss = true,Function()? onDismiss}){
    showGeneralDialog(
      useRootNavigator: true,
      barrierLabel: "",
      context: context,
      barrierDismissible: dismiss,

      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: const Offset(0, 0)).animate(anim1),
          child: child,
        );
      },
      pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
        return Dialog(
          backgroundColor: Colors.transparent,

          insetPadding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 24.h),
          child: dialogWidget,
        );
      },
    ).then((_)=> onDismiss?.call());
  }
  void customDialogPosition({required Widget dialogWidget,double? start,double? top,double? end,double? bottom,
    bool dismiss = true,Function()? onDismiss})async{
    await showDialog(
      context: context,
      useRootNavigator: true,
      barrierLabel: "",
      barrierDismissible: dismiss,
      builder: (BuildContext context) {
        return Stack(
          children: [
            const SizedBox(width: double.infinity,height: double.infinity,),
            PositionedDirectional(
              start: start,
              top: top,
              end: end,
              bottom: bottom,
              child: dialogWidget,
            ),
          ],
        );
      },
    ).then((_) {
      return onDismiss?.call();
    });
  }
}