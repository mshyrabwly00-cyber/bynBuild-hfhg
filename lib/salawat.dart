import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'store.dart';

/// تذكير بالصلاة على النبي: يعبر الاسم الشاشة من اليمين إلى اليسار ثم يختفي،
/// ويتكرر كل 30 ثانية. لا يمنع اللمس ولا يغطي المحتوى.
class Salawat extends StatefulWidget {
  const Salawat({super.key});

  @override
  State<Salawat> createState() => _SalawatState();
}

class _SalawatState extends State<Salawat> with SingleTickerProviderStateMixin {
  static const _cycle = Duration(seconds: 30); // يظهر كل نصف دقيقة
  static const _travel = 8.0; // مدة العبور بالثواني
  static const _width = 150.0;

  late final AnimationController _c =
      AnimationController(vsync: this, duration: _cycle)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // لا يظهر إلا بعد تسجيل الدخول
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.data.isEmpty) return const SizedBox.shrink();
        final screen = MediaQuery.sizeOf(context).width;
        final top = MediaQuery.paddingOf(context).top + kToolbarHeight + 4;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final p = _c.value * _cycle.inSeconds / _travel;
            if (p >= 1) return const SizedBox.shrink(); // مخفي حتى الدورة التالية
            // من خارج الحافة اليمنى إلى خارج الحافة اليسرى
            final x = screen - p * (screen + _width);
            final pulse = 1 + 0.05 * math.sin(p * 2 * math.pi * 4);
            return Positioned(
              top: top,
              left: x,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.95,
                  child: Transform.scale(
                    scale: pulse,
                    child: Image.asset('assets/salawat.png',
                        width: _width, filterQuality: FilterQuality.medium),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
