import 'package:flutter/material.dart';

/// مكوّن هيكل تحميل محلي بديل لحزمة skeletonizer الخارجية لضمان التوافق الكامل مع إصدارات Flutter الحديثة
class AppSkeletonizer extends StatefulWidget {
  final int count;
  final double height;
  const AppSkeletonizer({super.key, this.count = 4, this.height = 92});

  @override
  State<AppSkeletonizer> createState() => _AppSkeletonizerState();
}

class _AppSkeletonizerState extends State<AppSkeletonizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.count,
        itemBuilder: (_, __) => Container(
          height: widget.height,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: base.withValues(alpha: 0.35 + (_ctrl.value * 0.4)),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
