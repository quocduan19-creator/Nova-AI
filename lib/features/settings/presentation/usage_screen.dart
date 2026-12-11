import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 20 - Usage Statistics. ALL numbers are SAMPLE data (Phase 4/8 will
/// read real usage from the backend).
class UsageScreen extends StatelessWidget {
  const UsageScreen({super.key});

  static const _week = [('M', .40), ('T', .64), ('W', .52), ('T', .90), ('F', .72), ('S', .30), ('S', .48)];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Usage Statistics',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CosmicTag('SAMPLE DATA'),
              const SizedBox(width: 8),
              Expanded(child: Text('Numbers below are placeholders.', style: TextStyle(fontSize: 12.5, color: p.text3))),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 112,
                        height: 112,
                        child: CircularProgressIndicator(
                          value: .4,
                          strokeWidth: 13,
                          backgroundColor: CosmicColors.violet.o(.2),
                          valueColor: const AlwaysStoppedAnimation(CosmicColors.blue),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('12', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                          Text('of 30', style: TextStyle(fontSize: 11, color: p.text3)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Messages today', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Free plan limit resets at midnight.', style: TextStyle(fontSize: 14, color: p.text2)),
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                        onPressed: () => context.push(Routes.subscription),
                        child: const Text('Get more with Premium'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('This week'),
          GlassCard(
            child: SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in _week)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: d.$2,
                                  widthFactor: 1,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [CosmicColors.violet, CosmicColors.primary],
                                      ),
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
                                      boxShadow: [BoxShadow(color: CosmicColors.primary.o(.5), blurRadius: 12)],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(d.$1, style: TextStyle(fontSize: 11, color: p.text3)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SectionTitle('Features'),
          for (final u in const [
            (Icons.image_outlined, 'Vision images', '2 of 5 today'),
            (Icons.description_outlined, 'Documents', '1 of 3 this month'),
            (Icons.psychology_outlined, 'Memories', '3 of 20'),
          ]) ...[
            GlassRow(leading: IconBadge(icon: u.$1, size: 38), title: u.$2, subtitle: u.$3),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
