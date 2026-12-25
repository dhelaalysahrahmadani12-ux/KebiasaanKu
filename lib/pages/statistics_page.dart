import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/habit_state.dart';
import '../utils/date_labels.dart';
import '../utils/habit_stats.dart';
import '../widgets/common.dart';
import '../widgets/warm_theme.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final state = context.watch<HabitState>();
    final today = state.today,
        start = mondayOf(today),
        end = shiftDay(start, 6);
    final counts = List.generate(7, (i) => state.completed(shiftDay(start, i)));
    final total = counts.fold<int>(0, (sum, n) => sum + n);
    final target = state.habits.fold<int>(0, (sum, h) => sum + h.target);
    // Each habit contributes at most its target to the attainment percentage.
    final attained = state.habits.fold<int>(
        0,
        (sum, h) =>
            sum +
            weeklyCount(h.id, state.logs, today).clamp(0, h.target).toInt());
    final percent = target == 0 ? 0 : (attained / target * 100).round();
    final maxValue = state.habits.isEmpty ? 1 : state.habits.length;
    return BodyList(children: [
      Text('${start.day} ${months[start.month - 1]} – ${shortDate(end)}',
          style: TextStyle(color: p.muted, fontSize: 12)),
      const SizedBox(height: 15),
      Row(children: [
        Expanded(
            child: WarmCard(
                color: p.navy,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CENTANG',
                          style: TextStyle(
                              color: Color(0xffC8D8B8),
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('$total',
                          style: const TextStyle(
                              fontSize: 35,
                              color: WarmPalette.white,
                              fontWeight: FontWeight.bold)),
                      Text('dari $target target',
                          style: const TextStyle(
                              color: WarmPalette.white, fontSize: 12)),
                    ]))),
        const SizedBox(width: 10),
        Expanded(
            child: WarmCard(
                color: p.peach,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CAPAIAN TARGET',
                          style: TextStyle(
                              color: p.accent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('$percent%',
                          style: TextStyle(
                              fontSize: 35,
                              color: p.ink,
                              fontWeight: FontWeight.bold)),
                      Text('Minggu ini',
                          style: TextStyle(color: p.muted, fontSize: 12)),
                    ]))),
      ]),
      const SizedBox(height: 14),
      WarmCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Aktivitas harian',
            style: TextStyle(
                color: p.ink, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('Jumlah kebiasaan selesai',
            style: TextStyle(color: p.muted, fontSize: 11)),
        const SizedBox(height: 18),
        Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final height = counts[i] == 0 ? 4.0 : counts[i] / maxValue * 105;
              return Expanded(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                    Text('${counts[i]}',
                        style: TextStyle(
                            color: p.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                        width: 20,
                        height: height,
                        decoration: BoxDecoration(
                            color: i == today.weekday - 1
                                ? p.accent
                                : (p.dark ? const Color(0xff8FAD91) : p.sage),
                            borderRadius: BorderRadius.circular(5))),
                    const SizedBox(height: 7),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(dayShort[i],
                            style: TextStyle(color: p.muted, fontSize: 10))),
                  ]));
            })),
      ])),
      const SizedBox(height: 18),
      const SectionTitle('Target per kebiasaan'),
      const SizedBox(height: 10),
      if (state.habits.isEmpty)
        WarmCard(
            child: Text('Tambahkan kebiasaan untuk melihat statistik.',
                style: TextStyle(color: p.muted))),
      ...state.habits.map((h) {
        final count = weeklyCount(h.id, state.logs, today);
        return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: WarmCard(
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  CategoryBadge(category: h.category, size: 36),
                  const SizedBox(width: 11),
                  Expanded(
                      child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: Text(h.name,
                              style: TextStyle(
                                  color: p.ink,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12))),
                      Text('$count/${h.target}',
                          style: TextStyle(
                              color: count >= h.target ? p.greenText : p.accent,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))
                    ]),
                    const SizedBox(height: 8),
                    ProgressBar(
                        value: count / h.target, complete: count >= h.target),
                  ]))
                ])));
      }),
    ]);
  }
}
