import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/date_labels.dart';
import '../utils/habit_stats.dart';
import '../widgets/common.dart';
import '../widgets/action_guard.dart';
import '../widgets/warm_theme.dart';
import 'habit_form_page.dart';

/// Passing object Habit dari halaman dashboard/daftar (Praktikum 6).
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.habit});
  final Habit habit;
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late DateTime _month;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final state = context.watch<HabitState>();
    final h = state.byId(widget.habit.id);
    if (h == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Detail kebiasaan')),
          body: const Center(child: Text('Kebiasaan tidak tersedia')));
    }
    final now = state.today, week = mondayOf(state.today);
    final completed = weeklyCount(h.id, state.logs, now);
    final first = DateTime(_month.year, _month.month, 1);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final blank = first.weekday - 1;
    final rows = ((blank + days) / 7).ceil();
    return Scaffold(
        appBar: AppBar(title: const Text('Detail kebiasaan'), actions: [
          IconButton(
              tooltip: 'Edit kebiasaan',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => HabitFormPage(habit: h))),
              icon: const Icon(Icons.edit_outlined)),
        ]),
        body: BodyList(children: [
          WarmCard(
              color: p.navy,
              child: Row(children: [
                CategoryBadge(category: h.category, size: 49),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(h.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: WarmPalette.white)),
                      const SizedBox(height: 7),
                      Text('${h.category} · ${h.reminder}',
                          style: const TextStyle(
                              color: Color(0xffC8D8B8), fontSize: 12)),
                      const SizedBox(height: 7),
                      Text(
                          '${currentStreak(h.id, state.logs, now)} hari streak',
                          style: const TextStyle(
                              color: WarmPalette.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ])),
                Icon(Icons.local_fire_department_outlined,
                    color: p.mustard, size: 28),
              ])),
          const SizedBox(height: 14),
          WarmCard(
              child: Column(children: [
            Row(children: [
              IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1)),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                  child: Text(monthLabel(_month),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: p.ink))),
              IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: DateTime(_month.year, _month.month + 1)
                          .isAfter(DateTime(now.year, now.month))
                      ? null
                      : () => setState(() =>
                          _month = DateTime(_month.year, _month.month + 1)),
                  icon: const Icon(Icons.chevron_right)),
            ]),
            const SizedBox(height: 8),
            Row(
                children: dayShort
                    .map((d) => Expanded(
                        child: Center(
                            child: Text(d,
                                style: TextStyle(
                                    color: p.muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)))))
                    .toList()),
            const SizedBox(height: 8),
            ...List.generate(
                rows,
                (r) => Row(
                        children: List.generate(7, (c) {
                      final day = r * 7 + c - blank + 1;
                      if (day < 1 || day > days) {
                        return const Expanded(child: SizedBox(height: 35));
                      }
                      final date = DateTime(_month.year, _month.month, day),
                          done = state.isDone(h.id, date);
                      final today = dateKey(date) == dateKey(now),
                          future = date.isAfter(now);
                      return Expanded(
                          child: SizedBox(
                              height: 35,
                              child: Center(
                                  child: Container(
                                      width: 27,
                                      height: 27,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: today
                                              ? p.primary
                                              : done
                                                  ? p.sage
                                                  : future
                                                      ? p.track
                                                      : Colors.transparent),
                                      child: Text('$day',
                                          style: TextStyle(
                                              color: today
                                                  ? WarmPalette.white
                                                  : future
                                                      ? p.muted
                                                      : p.ink,
                                              fontSize: 12,
                                              fontWeight: done || today
                                                  ? FontWeight.bold
                                                  : FontWeight.normal))))));
                    }))),
            const SizedBox(height: 12),
            Row(children: [
              Container(
                  width: 9,
                  height: 9,
                  decoration:
                      BoxDecoration(color: p.sage, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('Selesai', style: TextStyle(color: p.muted, fontSize: 10)),
              const SizedBox(width: 16),
              Container(
                  width: 9,
                  height: 9,
                  decoration:
                      BoxDecoration(color: p.primary, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('Hari ini', style: TextStyle(color: p.muted, fontSize: 10)),
            ]),
          ])),
          const SizedBox(height: 14),
          WarmCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Expanded(
                      child: Text('Target minggu ini',
                          style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.bold,
                              fontSize: 14))),
                  Text('$completed / ${h.target} hari',
                      style: TextStyle(
                          color: p.greenText,
                          fontWeight: FontWeight.bold,
                          fontSize: 13))
                ]),
                const SizedBox(height: 11),
                ProgressBar(
                    value: completed / h.target,
                    complete: completed >= h.target),
                const SizedBox(height: 15),
                Row(
                    children: List.generate(
                        7,
                        (i) => Expanded(
                                child: Column(children: [
                              Text(dayShort[i],
                                  style:
                                      TextStyle(color: p.muted, fontSize: 10)),
                              const SizedBox(height: 7),
                              CheckCircle(
                                  done: state.isDone(h.id, shiftDay(week, i))),
                            ])))),
              ])),
          const SizedBox(height: 15),
          FullButton(
              state.isDone(h.id, now)
                  ? 'Batalkan centang hari ini'
                  : 'Tandai selesai hari ini',
              color: p.forest,
              onPressed: state.busy
                  ? null
                  : () => safeAction(context, () => state.toggle(h.id, now))),
          const SizedBox(height: 10),
          FullButton('Hapus kebiasaan',
              outline: true,
              onPressed: state.busy
                  ? null
                  : () async {
                      final yes = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                                  title: const Text('Hapus kebiasaan?'),
                                  content: const Text(
                                      'Riwayat centang kebiasaan ini juga akan dihapus.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Batal')),
                                    FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Hapus'))
                                  ]));
                      if (yes == true && context.mounted) {
                        if (await safeAction(
                                context, () => state.remove(h.id)) &&
                            context.mounted) {
                          Navigator.pop(context);
                        }
                      }
                    }),
        ]));
  }
}
