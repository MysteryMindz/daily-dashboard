import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/life_record.dart';
import '../models/nutrition.dart';
import '../state/app_controller.dart';

String typeLabel(String type) => switch (type) {
  RecordType.task => 'Reminder',
  RecordType.alarm => 'Alarm',
  RecordType.note => 'Note',
  RecordType.weight => 'Weight',
  RecordType.body => 'Body measurement',
  RecordType.workout => 'Workout',
  RecordType.food => 'Food',
  RecordType.water => 'Water',
  RecordType.sleep => 'Sleep',
  RecordType.habit => 'Habit',
  RecordType.routine => 'Routine',
  RecordType.customTracker => 'Custom tracker',
  RecordType.customEntry => 'Tracker entry',
  RecordType.transaction => 'Transaction',
  RecordType.budget => 'Budget',
  RecordType.subscription => 'Subscription',
  RecordType.journal => 'Journal',
  RecordType.exercise => 'Exercise',
  RecordType.workoutTemplate => 'Workout template',
  RecordType.foodLibrary => 'Saved food',
  RecordType.savedMeal => 'Saved meal',
  _ => type,
};

IconData typeIcon(String type) => switch (type) {
  RecordType.task => Icons.check_circle_outline_rounded,
  RecordType.alarm => Icons.alarm_rounded,
  RecordType.note => Icons.sticky_note_2_outlined,
  RecordType.weight || RecordType.body => Icons.monitor_weight_outlined,
  RecordType.workout ||
  RecordType.exercise ||
  RecordType.workoutTemplate => Icons.fitness_center_rounded,
  RecordType.food ||
  RecordType.foodLibrary ||
  RecordType.savedMeal => Icons.restaurant_rounded,
  RecordType.water => Icons.water_drop_outlined,
  RecordType.sleep => Icons.bedtime_outlined,
  RecordType.habit => Icons.repeat_rounded,
  RecordType.routine => Icons.format_list_numbered_rounded,
  RecordType.customTracker || RecordType.customEntry => Icons.tune_rounded,
  RecordType.transaction ||
  RecordType.budget => Icons.account_balance_wallet_outlined,
  RecordType.subscription => Icons.autorenew_rounded,
  RecordType.journal => Icons.menu_book_outlined,
  _ => Icons.add_circle_outline,
};

Color typeColor(BuildContext context, String type) {
  final scheme = Theme.of(context).colorScheme;
  return switch (type) {
    RecordType.food => Colors.orange.shade700,
    RecordType.water => Colors.blue.shade600,
    RecordType.sleep => Colors.indigo.shade400,
    RecordType.workout => Colors.red.shade500,
    RecordType.transaction => Colors.teal.shade600,
    RecordType.note => Colors.amber.shade700,
    _ => scheme.primary,
  };
}

Future<void> showRecordEditor(
  BuildContext context,
  String type, {
  DateTime? day,
  LifeRecord? initial,
}) async {
  if (type == RecordType.savedMeal) {
    await showMealTemplateEditor(context, initial: initial);
    return;
  }
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 700) {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 820),
          child: RecordEditor(type: type, initial: initial, day: day),
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: .94,
        child: RecordEditor(type: type, initial: initial, day: day),
      ),
    );
  }
}

class RecordEditor extends ConsumerStatefulWidget {
  const RecordEditor({super.key, required this.type, this.day, this.initial});
  final String type;
  final DateTime? day;
  final LifeRecord? initial;

  @override
  ConsumerState<RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends ConsumerState<RecordEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _value;
  late final TextEditingController _note;
  late final TextEditingController _secondary;
  late final TextEditingController _third;
  late final TextEditingController _fourth;
  late final TextEditingController _fifth;
  late DateTime _when;
  late String _choice;
  bool _flag = false;

  @override
  void initState() {
    super.initState();
    final record = widget.initial;
    _title = TextEditingController(
      text: record?.title ?? _defaultTitle(widget.type),
    );
    _value = TextEditingController(
      text: record?.value?.toString() ?? _defaultValue(widget.type),
    );
    _note = TextEditingController(text: record?.note ?? '');
    _secondary = TextEditingController(
      text: record?.details['secondary']?.toString() ?? '',
    );
    _third = TextEditingController(
      text: record?.details['third']?.toString() ?? '',
    );
    _fourth = TextEditingController(
      text: record?.details['fourth']?.toString() ?? '',
    );
    _fifth = TextEditingController(
      text: record?.details['serving_label']?.toString() ?? '',
    );
    final day = widget.day;
    final now = DateTime.now();
    _when =
        record?.occurredAt ??
        (day == null
            ? now
            : DateTime(day.year, day.month, day.day, now.hour, now.minute));
    _choice =
        record?.details['choice']?.toString() ?? _defaultChoice(widget.type);
    _flag = record?.details['flag'] as bool? ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _value.dispose();
    _note.dispose();
    _secondary.dispose();
    _third.dispose();
    _fourth.dispose();
    _fifth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.initial == null ? 'Add' : 'Edit'} ${typeLabel(widget.type)}',
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: <Widget>[
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          children: <Widget>[
            TextFormField(
              controller: _title,
              autofocus: widget.initial == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _titleLabel(widget.type),
                prefixIcon: Icon(typeIcon(widget.type)),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a name'
                  : null,
            ),
            const SizedBox(height: 14),
            ..._specificFields(context),
            if (widget.type != RecordType.foodLibrary) ...<Widget>[
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                tileColor: Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: .55),
                leading: const Icon(Icons.event_outlined),
                title: Text(DateFormat('EEE, d MMM yyyy').format(_when)),
                subtitle: Text(DateFormat('h:mm a').format(_when)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickDateTime,
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _specificFields(BuildContext context) {
    Widget gap() => const SizedBox(height: 14);
    Widget number(String label, {String? suffix, bool nonNegative = false}) =>
        TextFormField(
          controller: _value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, suffixText: suffix),
          validator: (value) {
            final parsed = double.tryParse(value ?? '');
            if (parsed == null) return 'Enter a valid number';
            if (nonNegative && parsed < 0) {
              return 'Enter zero or a positive number';
            }
            return null;
          },
        );
    Widget text(
      TextEditingController controller,
      String label, {
      int lines = 1,
      bool requiredField = false,
    }) => TextFormField(
      controller: controller,
      minLines: lines,
      maxLines: lines == 1 ? 1 : 8,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
      ),
      validator: requiredField
          ? (value) => value == null || value.trim().isEmpty
                ? 'Please enter $label'
                : null
          : null,
    );
    Widget optionalNumber(TextEditingController controller, String label) =>
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, suffixText: 'g'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            final parsed = double.tryParse(value.trim());
            if (parsed == null || parsed < 0) {
              return 'Enter zero or a positive number';
            }
            return null;
          },
        );
    Widget choices(String label, List<String> values) =>
        DropdownButtonFormField<String>(
          initialValue: values.contains(_choice) ? _choice : values.first,
          decoration: InputDecoration(labelText: label),
          items: values
              .map(
                (value) => DropdownMenuItem(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: (value) => setState(() => _choice = value!),
        );

    return switch (widget.type) {
      RecordType.task => <Widget>[
        choices('Priority', const <String>['Normal', 'Low', 'High', 'Urgent']),
        gap(),
        text(_secondary, 'Category'),
        gap(),
        text(_third, 'Repeat rule (none, daily, weekdays, weekly…)'),
        gap(),
        text(_fourth, 'Reminder offsets in minutes (e.g. 0, 30)'),
      ],
      RecordType.alarm => <Widget>[
        choices('Repeat', const <String>[
          'Once',
          'Daily',
          'Weekdays',
          'Weekends',
          'Custom',
        ]),
        gap(),
        text(_secondary, 'Repeat weekdays'),
        gap(),
        text(_third, 'Snooze minutes'),
        gap(),
        SwitchListTile(
          value: _flag,
          onChanged: (v) => setState(() => _flag = v),
          title: const Text('Vibrate'),
        ),
      ],
      RecordType.note => <Widget>[
        choices('Note type', const <String>['Plain text', 'Checklist']),
        gap(),
        text(_secondary, 'Tags (comma separated)'),
        gap(),
        SwitchListTile(
          value: _flag,
          onChanged: (v) => setState(() => _flag = v),
          title: const Text('Pin note'),
        ),
      ],
      RecordType.weight => <Widget>[
        number(
          'Weight',
          suffix: ref.read(appControllerProvider).settings.metricUnits
              ? 'kg'
              : 'lb',
        ),
        gap(),
        text(_secondary, 'Body fat %'),
        gap(),
        text(_third, 'Waist'),
        gap(),
        text(_fourth, 'Other measurements'),
      ],
      RecordType.body => <Widget>[
        number('Measurement'),
        gap(),
        choices('Measurement', const <String>[
          'Waist',
          'Chest',
          'Arm',
          'Hip',
          'Thigh',
          'Body fat',
        ]),
        gap(),
        text(_secondary, 'Unit'),
      ],
      RecordType.water => <Widget>[number('Amount', suffix: 'ml')],
      RecordType.sleep => <Widget>[
        number('Duration', suffix: 'hours'),
        gap(),
        choices('Quality', const <String>[
          '3 - Fair',
          '1 - Poor',
          '2 - Low',
          '4 - Good',
          '5 - Excellent',
        ]),
        gap(),
        text(_secondary, 'Bedtime (e.g. 23:00)'),
        gap(),
        text(_third, 'Wake time (e.g. 07:00)'),
      ],
      RecordType.food => <Widget>[
        number('Calories', suffix: 'kcal', nonNegative: true),
        gap(),
        choices('Meal', const <String>[
          'Breakfast',
          'Lunch',
          'Dinner',
          'Snack',
          'Custom',
        ]),
        gap(),
        optionalNumber(_secondary, 'Protein'),
        gap(),
        optionalNumber(_third, 'Carbs'),
        gap(),
        optionalNumber(_fourth, 'Fat'),
      ],
      RecordType.foodLibrary => <Widget>[
        number('Calories per serving', suffix: 'kcal', nonNegative: true),
        gap(),
        text(
          _fifth,
          'Default serving (for example, 100 g or 1 scoop)',
          requiredField: true,
        ),
        gap(),
        choices('Default meal', const <String>[
          'Breakfast',
          'Lunch',
          'Dinner',
          'Snack',
          'Custom',
        ]),
        gap(),
        optionalNumber(_secondary, 'Protein per serving'),
        gap(),
        optionalNumber(_third, 'Carbs per serving'),
        gap(),
        optionalNumber(_fourth, 'Fat per serving'),
      ],
      RecordType.workout => <Widget>[
        number('Duration', suffix: 'minutes'),
        gap(),
        text(_secondary, 'Exercises and sets', lines: 4),
        gap(),
        text(_third, 'Total volume (kg)'),
        gap(),
        SwitchListTile(
          value: _flag,
          onChanged: (v) => setState(() => _flag = v),
          title: const Text('Personal record'),
        ),
      ],
      RecordType.exercise => <Widget>[
        choices('Category', const <String>[
          'Strength',
          'Cardio',
          'Mobility',
          'Other',
        ]),
        gap(),
        text(_secondary, 'Primary muscle group'),
        gap(),
        text(_third, 'Equipment'),
      ],
      RecordType.workoutTemplate => <Widget>[
        text(_secondary, 'Ordered exercises', lines: 5),
      ],
      RecordType.habit => <Widget>[
        choices('Tracking type', const <String>[
          'Yes / no',
          'Number',
          'Duration',
        ]),
        gap(),
        number('Target'),
        gap(),
        text(_secondary, 'Unit'),
        gap(),
        text(_third, 'Schedule / frequency'),
      ],
      RecordType.routine => <Widget>[
        choices('Recurrence', const <String>[
          'Daily',
          'Weekdays',
          'Weekly',
          'Custom',
        ]),
        gap(),
        text(_secondary, 'Checklist items (one per line)', lines: 5),
      ],
      RecordType.customTracker => <Widget>[
        choices('Tracker type', const <String>[
          'Number',
          'Duration',
          'Yes / no',
          'Rating',
          'Text',
        ]),
        gap(),
        text(_secondary, 'Unit'),
        gap(),
        text(_third, 'Optional target'),
        gap(),
        text(_fourth, 'Schedule / reminders'),
      ],
      RecordType.customEntry => <Widget>[
        number('Value'),
        gap(),
        text(_secondary, 'Tracker name'),
        gap(),
        text(_third, 'Unit'),
      ],
      RecordType.transaction => <Widget>[
        number('Amount'),
        gap(),
        choices('Type', const <String>['Expense', 'Income', 'Transfer']),
        gap(),
        text(_secondary, 'Category'),
        gap(),
        text(_third, 'Payment method'),
        gap(),
        SwitchListTile(
          value: _flag,
          onChanged: (v) => setState(() => _flag = v),
          title: const Text('Recurring'),
        ),
      ],
      RecordType.budget => <Widget>[
        number('Monthly amount'),
        gap(),
        text(_secondary, 'Category (blank for overall)'),
        gap(),
        text(_third, 'Alert threshold %'),
      ],
      RecordType.subscription => <Widget>[
        number('Amount'),
        gap(),
        choices('Billing frequency', const <String>[
          'Monthly',
          'Yearly',
          'Weekly',
          'Quarterly',
        ]),
        gap(),
        text(_secondary, 'Category'),
        gap(),
        SwitchListTile(
          value: !_flag,
          onChanged: (v) => setState(() => _flag = !v),
          title: const Text('Enabled'),
        ),
      ],
      RecordType.journal => <Widget>[
        choices('Mood', const <String>[
          'Neutral',
          'Great',
          'Good',
          'Low',
          'Difficult',
        ]),
        gap(),
        text(_secondary, 'Energy (1–10)'),
        gap(),
        text(_third, 'Highlights', lines: 3),
      ],
      _ => <Widget>[number('Value'), gap(), text(_secondary, 'Details')],
    };
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _when,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (time == null) return;
    setState(
      () => _when = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(appControllerProvider);
    final details = <String, dynamic>{
      'choice': _choice,
      'secondary': _secondary.text.trim(),
      'third': _third.text.trim(),
      'fourth': _fourth.text.trim(),
      'flag': _flag,
    };
    if (widget.type == RecordType.food ||
        widget.type == RecordType.foodLibrary) {
      final macros = NutritionMacros(
        protein: double.tryParse(_secondary.text.trim()) ?? 0,
        carbs: double.tryParse(_third.text.trim()) ?? 0,
        fat: double.tryParse(_fourth.text.trim()) ?? 0,
      );
      details.addAll(<String, dynamic>{
        ...macros.toDetails(),
        'meal_type': _choice,
        if (widget.type == RecordType.foodLibrary)
          'serving_label': _fifth.text.trim(),
      });
    }
    final parsedValue = double.tryParse(_value.text.trim());
    final existing = widget.initial;
    final record = existing == null
        ? controller.draft(
            type: widget.type,
            title: _title.text.trim(),
            occurredAt: _when,
            value: parsedValue,
            unit: _unit(widget.type),
            note: _note.text.trim(),
            details: details,
          )
        : existing.copyWith(
            title: _title.text.trim(),
            occurredAt: _when,
            value: parsedValue,
            unit: _unit(widget.type),
            note: _note.text.trim(),
            details: details,
          );
    await controller.save(
      record,
      scheduleNotification:
          widget.type == RecordType.task || widget.type == RecordType.alarm,
    );
    if (mounted) Navigator.pop(context);
  }

  static String _defaultTitle(String type) => switch (type) {
    RecordType.weight => 'Weight',
    RecordType.water => 'Water',
    RecordType.sleep => 'Sleep',
    RecordType.journal => 'Daily reflection',
    RecordType.transaction => '',
    _ => '',
  };
  static String _defaultValue(String type) => switch (type) {
    RecordType.water => '250',
    RecordType.sleep => '8',
    RecordType.habit => '1',
    _ => '',
  };
  static String _defaultChoice(String type) => switch (type) {
    RecordType.task => 'Normal',
    RecordType.transaction => 'Expense',
    RecordType.food => 'Breakfast',
    RecordType.foodLibrary => 'Snack',
    RecordType.sleep => '3 - Fair',
    RecordType.habit => 'Yes / no',
    RecordType.routine => 'Daily',
    RecordType.customTracker => 'Number',
    RecordType.subscription => 'Monthly',
    RecordType.journal => 'Neutral',
    _ => '',
  };
  static String _titleLabel(String type) => switch (type) {
    RecordType.transaction => 'Description',
    RecordType.food => 'Food name',
    RecordType.foodLibrary => 'Saved food name',
    RecordType.water => 'Label',
    RecordType.journal => 'Entry title',
    _ => 'Name',
  };
  static String? _unit(String type) => switch (type) {
    RecordType.weight => 'kg',
    RecordType.water => 'ml',
    RecordType.sleep => 'h',
    RecordType.food => 'kcal',
    RecordType.foodLibrary => 'kcal',
    RecordType.workout => 'min',
    _ => null,
  };
}

Future<void> showMealTemplateEditor(
  BuildContext context, {
  LifeRecord? initial,
}) async {
  final editor = _MealTemplateEditor(initial: initial);
  if (MediaQuery.sizeOf(context).width >= 700) {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 820),
          child: editor,
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(heightFactor: .94, child: editor),
    );
  }
}

class _MealTemplateEditor extends ConsumerStatefulWidget {
  const _MealTemplateEditor({this.initial});

  final LifeRecord? initial;

  @override
  ConsumerState<_MealTemplateEditor> createState() =>
      _MealTemplateEditorState();
}

class _MealTemplateEditorState extends ConsumerState<_MealTemplateEditor> {
  late final TextEditingController _name;
  late String _mealType;
  late final Map<String, double> _servings;
  late final Map<String, MealTemplateItem> _initialItems;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.title ?? '');
    _mealType =
        widget.initial?.details['meal_type']?.toString() ??
        widget.initial?.details['choice']?.toString() ??
        'Breakfast';
    final items = widget.initial == null
        ? const <MealTemplateItem>[]
        : mealTemplateItems(widget.initial!);
    _initialItems = <String, MealTemplateItem>{
      for (final item in items) item.foodId: item,
    };
    _servings = <String, double>{
      for (final item in items) item.foodId: item.servings,
    };
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appControllerProvider);
    final foods = controller.byType(RecordType.foodLibrary);
    final foodIds = foods.map((food) => food.id).toSet();
    final missingItems = _initialItems.values
        .where(
          (item) =>
              !foodIds.contains(item.foodId) &&
              (_servings[item.foodId] ?? 0) > 0,
        )
        .toList();
    final selectedItems = <MealTemplateItem>[
      for (final food in foods)
        if ((_servings[food.id] ?? 0) > 0)
          MealTemplateItem.fromSavedFood(food, servings: _servings[food.id]!),
      ...missingItems.map(
        (item) => MealTemplateItem(
          foodId: item.foodId,
          name: item.name,
          servings: _servings[item.foodId]!,
          servingLabel: item.servingLabel,
          macrosPerServing: item.macrosPerServing,
        ),
      ),
    ];
    final totals = mealTemplateTotals(selectedItems);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Close',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
        title: Text(
          widget.initial == null ? 'New meal template' : 'Edit meal template',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: <Widget>[
          TextFormField(
            controller: _name,
            autofocus: widget.initial == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Template name',
              prefixIcon: Icon(Icons.restaurant_menu_rounded),
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _mealType,
            decoration: const InputDecoration(labelText: 'Default meal'),
            items:
                const <String>[
                      'Breakfast',
                      'Lunch',
                      'Dinner',
                      'Snack',
                      'Custom',
                    ]
                    .map(
                      (meal) =>
                          DropdownMenuItem(value: meal, child: Text(meal)),
                    )
                    .toList(),
            onChanged: (value) => setState(() => _mealType = value!),
          ),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Foods and portions',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  await showRecordEditor(context, RecordType.foodLibrary);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.add),
                label: const Text('Saved food'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (foods.isEmpty && missingItems.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: .55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Create at least one saved food first. Meal templates calculate their totals from those reusable foods.',
              ),
            )
          else ...<Widget>[
            for (final food in foods)
              _MealFoodRow(
                food: food,
                servings: _servings[food.id] ?? 0,
                onChanged: (value) => setState(() {
                  _servings[food.id] = value;
                  _error = null;
                }),
              ),
            for (final item in missingItems)
              ListTile(
                leading: const Icon(Icons.warning_amber_rounded),
                title: Text(item.name),
                subtitle: Text(
                  '${_servings[item.foodId]!.toStringAsFixed(1)} × ${item.servingLabel} · saved food was deleted',
                ),
                trailing: IconButton(
                  tooltip: 'Remove from template',
                  onPressed: () => setState(() => _servings[item.foodId] = 0),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer
                  .withValues(alpha: .45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${selectedItems.length} ${selectedItems.length == 1 ? 'food' : 'foods'} selected',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  '${totals.calories.toStringAsFixed(0)} kcal  •  ${totals.protein.toStringAsFixed(1)} g protein  •  ${totals.carbs.toStringAsFixed(1)} g carbs  •  ${totals.fat.toStringAsFixed(1)} g fat',
                ),
              ],
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(_saving ? 'Saving…' : 'Save meal template'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final controller = ref.read(appControllerProvider);
    final foods = controller.byType(RecordType.foodLibrary);
    final foodIds = foods.map((food) => food.id).toSet();
    final items = <MealTemplateItem>[
      for (final food in foods)
        if ((_servings[food.id] ?? 0) > 0)
          MealTemplateItem.fromSavedFood(food, servings: _servings[food.id]!),
      for (final item in _initialItems.values)
        if (!foodIds.contains(item.foodId) && (_servings[item.foodId] ?? 0) > 0)
          MealTemplateItem(
            foodId: item.foodId,
            name: item.name,
            servings: _servings[item.foodId]!,
            servingLabel: item.servingLabel,
            macrosPerServing: item.macrosPerServing,
          ),
    ];
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name for this meal template.');
      return;
    }
    if (items.isEmpty) {
      setState(() => _error = 'Select at least one saved food.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final totals = mealTemplateTotals(items);
    final details = <String, dynamic>{
      ...totals.toDetails(),
      'meal_type': _mealType,
      'choice': _mealType,
      'items': items.map((item) => item.toJson()).toList(),
    };
    final record = widget.initial == null
        ? controller.draft(
            type: RecordType.savedMeal,
            title: name,
            value: totals.calories,
            unit: 'kcal',
            details: details,
          )
        : widget.initial!.copyWith(
            title: name,
            value: totals.calories,
            unit: 'kcal',
            details: details,
          );
    await controller.save(record);
    if (mounted) Navigator.pop(context);
  }
}

class _MealFoodRow extends StatelessWidget {
  const _MealFoodRow({
    required this.food,
    required this.servings,
    required this.onChanged,
  });

  final LifeRecord food;
  final double servings;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final macros = NutritionMacros.fromRecord(food);
    final selected = servings > 0;
    final servingLabel =
        food.details['serving_label']?.toString() ?? '1 serving';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: selected,
        onChanged: (value) => onChanged(value == true ? 1 : 0),
      ),
      title: Text(food.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '$servingLabel · ${macros.calories.toStringAsFixed(0)} kcal · P ${macros.protein.toStringAsFixed(1)} · C ${macros.carbs.toStringAsFixed(1)} · F ${macros.fat.toStringAsFixed(1)}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: selected
          ? SizedBox(
              width: 128,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  IconButton(
                    tooltip: 'Decrease servings',
                    onPressed: () =>
                        onChanged(servings <= .5 ? 0 : servings - .5),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${servings.toStringAsFixed(1)}×'),
                  IconButton(
                    tooltip: 'Increase servings',
                    onPressed: () => onChanged(servings + .5),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            )
          : null,
      onTap: () => onChanged(selected ? 0 : 1),
    );
  }
}

Future<void> showQuickAdd(BuildContext context) async {
  final items = <String>[
    RecordType.task,
    RecordType.transaction,
    RecordType.food,
    RecordType.weight,
    RecordType.workout,
    RecordType.water,
    RecordType.sleep,
    RecordType.note,
    RecordType.journal,
    RecordType.customEntry,
  ];
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Quick add', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 500 ? 5 : 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: items
                  .map(
                    (type) => InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showRecordEditor(context, type);
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: typeColor(context, type).withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              typeIcon(type),
                              color: typeColor(context, type),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              typeLabel(type),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    ),
  );
}
