import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/action_guard.dart';
import '../widgets/warm_theme.dart';

class HabitFormPage extends StatefulWidget {
  const HabitFormPage({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _form = GlobalKey<FormState>();

  late TextEditingController _name;
  late String _category;
  late int _target;
  late TimeOfDay _reminder;

  static const categories = [
    'Belajar',
    'Olahraga',
    'Tidur',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();

    final habit = widget.habit;

    _name = TextEditingController(text: habit?.name ?? '');
    _category = habit?.category ?? 'Belajar';
    _target = habit?.target ?? 5;

    final time = (habit?.reminder ?? '07:00').split(':');

    _reminder = TimeOfDay(
      hour: int.parse(time[0]),
      minute: int.parse(time[1]),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!_form.currentState!.validate()) {
      return;
    }

    final state = context.read<HabitState>();

    final h = Habit(
      id: widget.habit?.id ?? state.newId(),
      name: _name.text,
      target: _target,
      reminder:
          '${_reminder.hour.toString().padLeft(2, '0')}:${_reminder.minute.toString().padLeft(2, '0')}',
      category: _category,
    );

    if (await safeAction(context, () => state.save(h)) && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.warm;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.habit == null ? 'Kebiasaan baru' : 'Edit kebiasaan',
        ),
      ),
      body: Form(
        key: _form,
        child: BodyList(
          keepChildrenMounted: true,
          children: [
            Text(
              'Tentukan rutinitas dan targetmu.',
              style: TextStyle(
                color: p.muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Nama kebiasaan',
              style: TextStyle(
                color: p.ink,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _name,
              maxLength: 60,
              validator: validateHabitName,
              decoration: const InputDecoration(
                hintText: 'Membaca 10 halaman',
              ),
            ),
            const SizedBox(height: 12),
            const SectionTitle('Kategori'),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, c) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((category) {
                  final selected = _category == category;

                  return SizedBox(
                    width: (c.maxWidth - 8) / 2,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          _category = category;
                        });
                      },
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 48,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? p.sage : p.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? p.forest : p.line,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              categoryIcon(category),
                              color: selected ? p.greenText : p.muted,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category,
                                style: TextStyle(
                                  color: p.ink,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (selected)
                              Icon(
                                Icons.check,
                                color: p.greenText,
                                size: 17,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 26),
            WarmCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Target per minggu',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Text(
                        '$_target hari',
                        style: TextStyle(
                          color: p.accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(
                      7,
                      (i) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              setState(() {
                                _target = i + 1;
                              });
                            },
                            child: Container(
                              height: 39,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: _target == i + 1 ? p.primary : p.track,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _target == i + 1
                                      ? WarmPalette.white
                                      : p.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    'Pilih berapa hari ingin menyelesaikannya.',
                    style: TextStyle(
                      fontSize: 11,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WarmCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.access_time,
                  color: p.accent,
                ),
                title: const Text(
                  'Jam pengingat',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: const Text('Setiap hari'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_reminder.hour.toString().padLeft(2, '0')}:${_reminder.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () async {
                  final result = await showTimePicker(
                    context: context,
                    initialTime: _reminder,
                  );

                  if (result != null && mounted) {
                    setState(() {
                      _reminder = result;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 28),
            FullButton(
              'Simpan kebiasaan',
              onPressed: context.watch<HabitState>().busy ? null : save,
            ),
          ],
        ),
      ),
    );
  }
}
