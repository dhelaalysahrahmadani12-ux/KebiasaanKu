import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/habit_stats.dart';
import '../utils/date_labels.dart';
import '../widgets/common.dart';
import '../widgets/quote_card.dart';
import '../widgets/action_guard.dart';
import '../widgets/warm_theme.dart';
import 'habit_form_page.dart';
import 'detail_page.dart';

void openHabitForm(BuildContext context) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => const HabitFormPage()));
void openHabitDetail(BuildContext context, Habit habit) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => DetailPage(habit: habit)));

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final selected =
        context.select<HabitState, DateTime>((state) => state.selectedDate);
    final total =
        context.select<HabitState, int>((state) => state.habits.length);
    final finished = context.select<HabitState, int>(
        (state) => state.completed(state.selectedDate));
    final proportion = total == 0 ? 0.0 : finished / total;
    return Consumer<HabitState>(
        builder: (context, state, _) => BodyList(children: [
              Text(readableDate(selected),
                  style: TextStyle(color: p.muted, fontSize: 12)),
              const SizedBox(height: 14),
              Row(
                  children: List.generate(7, (i) {
                final day = shiftDay(mondayOf(selected), i);
                final active = dateKey(day) == dateKey(selected),
                    future = day.isAfter(state.today);
                return Expanded(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: future
                                ? null
                                : () =>
                                    context.read<HabitState>().selectDate(day),
                            child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                    color:
                                        active ? p.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(13)),
                                child: Column(children: [
                                  Text(dayShort[i],
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: active
                                              ? WarmPalette.white
                                              : future
                                                  ? p.muted.withAlpha(120)
                                                  : p.muted)),
                                  const SizedBox(height: 6),
                                  Text('${day.day}',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                          color: active
                                              ? WarmPalette.white
                                              : future
                                                  ? p.muted.withAlpha(120)
                                                  : p.ink)),
                                  const SizedBox(height: 4),
                                  Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: active
                                              ? WarmPalette.white
                                              : Colors.transparent)),
                                ])))));
              })),
              const SizedBox(height: 18),
              if (state.habits.isEmpty) ...[
                const SizedBox(height: 52),
                const Center(child: EmptyHabitArt(size: 200)),
                const SizedBox(height: 16),
                Center(
                    child: Text('Belum ada kebiasaan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 20,
                            color: p.ink,
                            fontWeight: FontWeight.bold))),
                const SizedBox(height: 10),
                Center(
                    child: Text(
                        'Buat rutinitas pertamamu dan\npantau progres setiap hari.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted, height: 1.5))),
                const SizedBox(height: 24),
                Center(
                    child: FilledButton.icon(
                        onPressed: () => openHabitForm(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah kebiasaan'))),
              ] else ...[
                WarmCard(
                    color: p.navy,
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                'PROGRES ${dateKey(selected) == dateKey(state.today) ? 'HARI INI' : 'HARIAN'}',
                                style: const TextStyle(
                                    color: Color(0xffC8D8B8),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    letterSpacing: .7)),
                            const SizedBox(height: 12),
                            Text('$finished dari $total',
                                style: const TextStyle(
                                    fontSize: 31,
                                    color: WarmPalette.white,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            const Text('Kebiasaan selesai',
                                style: TextStyle(
                                    color: WarmPalette.white, fontSize: 12)),
                          ])),
                      SizedBox(
                          width: 80,
                          height: 80,
                          child: Stack(alignment: Alignment.center, children: [
                            SizedBox.expand(
                                child: CircularProgressIndicator(
                                    value: proportion,
                                    strokeWidth: 9,
                                    color: p.mustard,
                                    backgroundColor: const Color(0xff597181))),
                            Text('${(proportion * 100).round()}%',
                                style: const TextStyle(
                                    color: WarmPalette.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold)),
                          ])),
                    ])),
                const SizedBox(height: 18),
                SectionTitle(
                    dateKey(selected) == dateKey(state.today)
                        ? 'Kebiasaan hari ini'
                        : 'Kebiasaan harian',
                    trailing: SizedBox(
                        width: 36,
                        height: 36,
                        child: FilledButton(
                            style: FilledButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(36, 36),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11))),
                            onPressed: () => openHabitForm(context),
                            child: const Icon(Icons.add, size: 22)))),
                const SizedBox(height: 9),
                ...state.habits.map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: WarmCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        child: Row(children: [
                          CategoryBadge(category: h.category),
                          const SizedBox(width: 12),
                          Expanded(
                              child: InkWell(
                                  onTap: () => openHabitDetail(context, h),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(h.name,
                                            style: TextStyle(
                                                color: p.ink,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 5),
                                        Text('${h.reminder} · ${h.category}',
                                            style: TextStyle(
                                                color: p.muted, fontSize: 11)),
                                      ]))),
                          CheckCircle(
                              done: state.isDone(h.id, selected),
                              onTap: state.busy
                                  ? null
                                  : () => safeAction(context,
                                      () => state.toggle(h.id, selected))),
                        ])))),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 12),
              const QuoteCard(),
            ]));
  }
}

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final state = context.watch<HabitState>();
    final today = state.today;
    return BodyList(children: [
      Text('${state.habits.length} kebiasaan aktif',
          style: TextStyle(fontSize: 12, color: p.muted)),
      const SizedBox(height: 18),
      FullButton('+  Tambah kebiasaan',
          onPressed: () => openHabitForm(context)),
      const SizedBox(height: 20),
      SectionTitle('Rutinitasku',
          trailing: Text('Target / minggu',
              style: TextStyle(color: p.muted, fontSize: 11))),
      const SizedBox(height: 12),
      if (state.habits.isEmpty)
        WarmCard(
            child:
                Text('Belum ada kebiasaan.', style: TextStyle(color: p.muted))),
      ...state.habits.map((h) {
        final done = weeklyCount(h.id, state.logs, today);
        return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
                onTap: () => openHabitDetail(context, h),
                borderRadius: BorderRadius.circular(16),
                child: WarmCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(children: [
                        CategoryBadge(category: h.category),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(h.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: p.ink,
                                      fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(h.category,
                                  style:
                                      TextStyle(color: p.muted, fontSize: 11)),
                            ])),
                        Icon(Icons.chevron_right, color: p.muted)
                      ]),
                      const SizedBox(height: 15),
                      Row(children: [
                        SizedBox(
                            width: 80,
                            child: Text('$done/${h.target} hari',
                                style: TextStyle(
                                    color: p.ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12))),
                        Expanded(
                            child: ProgressBar(
                                value: done / h.target,
                                complete: done >= h.target))
                      ]),
                      const SizedBox(height: 8),
                      Text(
                          done >= h.target
                              ? 'Target tercapai'
                              : '${h.target - done} hari lagi mencapai target',
                          style: TextStyle(
                              color: done >= h.target ? p.greenText : p.muted,
                              fontSize: 10)),
                    ]))));
      }),
    ]);
  }
}
