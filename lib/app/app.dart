import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class VoiceChatApp extends ConsumerWidget {
  const VoiceChatApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    splitScreenMode: true,
    fontSizeResolver: (size, instance) =>
        size * instance.scaleWidth.clamp(.85, 1.2),
    builder: (context, child) => MaterialApp.router(
      title: 'YoSo · Local Preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFF2EEDC),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child!,
          ),
        ),
      ),
    ),
  );
}
