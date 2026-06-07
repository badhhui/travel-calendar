import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

final tripStorageProvider = Provider<TripStorage>((ref) => TripStorage());

final tripControllerProvider =
    StateNotifierProvider<TripController, TripCalendarState>((ref) {
  return TripController(ref.watch(tripStorageProvider));
});

class TripCalendarState {
  const TripCalendarState({
    required this.onboarded,
    required this.selectedDay,
    required this.focusedDay,
    required this.defaultAllowanceRate,
    required this.records,
    required this.projects,
    required this.holidays,
    required this.backupLogs,
  });

  final bool onboarded;
  final DateTime selectedDay;
  final DateTime focusedDay;
  final double defaultAllowanceRate;
  final Map<String, TripRecord> records;
  final List<ProjectConfig> projects;
  final List<HolidayRule> holidays;
  final List<BackupLog> backupLogs;

  factory TripCalendarState.seed() {
    final today = dayOnly(DateTime.now());
    return TripCalendarState(
      onboarded: false,
      selectedDay: today,
      focusedDay: today,
      defaultAllowanceRate: 210,
      records: const {},
      projects: const [],
      holidays: [
        HolidayRule(
          name: '元旦节',
          start: DateTime(2026, 1, 1),
          end: DateTime(2026, 1, 3),
          isOfficial: true,
        ),
        HolidayRule(
          name: '春节',
          start: DateTime(2026, 2, 15),
          end: DateTime(2026, 2, 23),
          isOfficial: true,
        ),
        HolidayRule(
          name: '清明节',
          start: DateTime(2026, 4, 4),
          end: DateTime(2026, 4, 6),
          isOfficial: true,
        ),
        HolidayRule(
          name: '劳动节',
          start: DateTime(2026, 5, 1),
          end: DateTime(2026, 5, 5),
          isOfficial: true,
        ),
        HolidayRule(
          name: '端午节',
          start: DateTime(2026, 6, 19),
          end: DateTime(2026, 6, 21),
          isOfficial: true,
        ),
        HolidayRule(
          name: '中秋节',
          start: DateTime(2026, 9, 25),
          end: DateTime(2026, 9, 27),
          isOfficial: true,
        ),
        HolidayRule(
          name: '国庆节',
          start: DateTime(2026, 10, 1),
          end: DateTime(2026, 10, 7),
          isOfficial: true,
        ),
      ],
      backupLogs: const [],
    );
  }

  TripCalendarState copyWith({
    bool? onboarded,
    DateTime? selectedDay,
    DateTime? focusedDay,
    double? defaultAllowanceRate,
    Map<String, TripRecord>? records,
    List<ProjectConfig>? projects,
    List<HolidayRule>? holidays,
    List<BackupLog>? backupLogs,
  }) {
    return TripCalendarState(
      onboarded: onboarded ?? this.onboarded,
      selectedDay: selectedDay ?? this.selectedDay,
      focusedDay: focusedDay ?? this.focusedDay,
      defaultAllowanceRate: defaultAllowanceRate ?? this.defaultAllowanceRate,
      records: records ?? this.records,
      projects: projects ?? this.projects,
      holidays: holidays ?? this.holidays,
      backupLogs: backupLogs ?? this.backupLogs,
    );
  }

  TripRecord? recordOn(DateTime value) => records[dateKey(value)];

  HolidayRule? holidayOn(DateTime value) =>
      holidays.firstWhereOrNull((holiday) => holiday.contains(value));

  ProjectConfig? projectByName(String name) =>
      projects.firstWhereOrNull((project) => project.name == name);

  List<TripRecord> recordsInMonth(DateTime month) {
    final items = records.values
        .where((record) =>
            record.date.year == month.year && record.date.month == month.month)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return items;
  }

  List<TripRecord> recordsInYear(int year) {
    final items = records.values
        .where((record) => record.date.year == year)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return items;
  }

  MonthlySummary summaryForMonth(DateTime month) {
    final items = recordsInMonth(month);
    final cities = items
        .map((record) => record.city)
        .where((city) => city.isNotEmpty)
        .toSet();
    return MonthlySummary(
      tripDays: items.length,
      allowanceAmount:
          items.fold<double>(0, (sum, item) => sum + item.allowanceAmount),
      cityCount: cities.length,
      projectCount: items
          .map((record) => record.project)
          .where((project) => project.isNotEmpty)
          .toSet()
          .length,
    );
  }

  MonthlySummary summaryForYear(int year) {
    final items = recordsInYear(year);
    final cities = items
        .map((record) => record.city)
        .where((city) => city.isNotEmpty)
        .toSet();
    final projects = items
        .map((record) => record.project)
        .where((project) => project.isNotEmpty)
        .toSet();
    return MonthlySummary(
      tripDays: items.length,
      allowanceAmount:
          items.fold<double>(0, (sum, item) => sum + item.allowanceAmount),
      cityCount: cities.length,
      projectCount: projects.length,
    );
  }

  List<DistributionItem> distributionByCity(DateTime month) =>
      _distribution(month, (record) => record.city);

  List<DistributionItem> distributionByProject(DateTime month) =>
      _distribution(month, (record) => record.project);

  List<DistributionItem> distributionByCityYear(int year) =>
      _distributionForRecords(recordsInYear(year), (record) => record.city);

  List<DistributionItem> distributionByProjectYear(int year) =>
      _distributionForRecords(recordsInYear(year), (record) => record.project);

  List<DistributionItem> _distribution(
    DateTime month,
    String Function(TripRecord record) selector,
  ) =>
      _distributionForRecords(recordsInMonth(month), selector);

  List<DistributionItem> _distributionForRecords(
    List<TripRecord> source,
    String Function(TripRecord record) selector,
  ) {
    final map = <String, List<TripRecord>>{};
    for (final record in source) {
      final key = selector(record);
      if (key.trim().isEmpty) {
        continue;
      }
      map.putIfAbsent(key, () => []).add(record);
    }
    final items = map.entries.map((entry) {
      return DistributionItem(
        name: entry.key,
        days: entry.value.length,
        amount: entry.value
            .fold<double>(0, (sum, item) => sum + item.allowanceAmount),
      );
    }).toList()
      ..sort((a, b) => b.days.compareTo(a.days));
    return items;
  }

  Map<int, double> monthlyAllowanceTrend(int year) {
    final values = {for (var month = 1; month <= 12; month++) month: 0.0};
    for (final record in recordsInYear(year)) {
      values[record.date.month] =
          (values[record.date.month] ?? 0) + record.allowanceAmount;
    }
    return values;
  }

  Map<String, dynamic> toJson() => {
        'onboarded': onboarded,
        'selectedDay': dateKey(selectedDay),
        'focusedDay': dateKey(focusedDay),
        'defaultAllowanceRate': defaultAllowanceRate,
        'records': records.values.map((record) => record.toJson()).toList(),
        'projects': projects.map((project) => project.toJson()).toList(),
        'holidays': holidays.map((holiday) => holiday.toJson()).toList(),
        'backupLogs': backupLogs.map((log) => log.toJson()).toList(),
      };

  factory TripCalendarState.fromJson(Map<String, dynamic> json) {
    final records = (json['records'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(TripRecord.fromJson)
        .toList();
    return TripCalendarState(
      onboarded: json['onboarded'] as bool? ?? true,
      selectedDay: DateTime.tryParse(json['selectedDay'] as String? ?? '') ??
          DateTime.now(),
      focusedDay: DateTime.tryParse(json['focusedDay'] as String? ?? '') ??
          DateTime.now(),
      defaultAllowanceRate:
          (json['defaultAllowanceRate'] as num?)?.toDouble() ?? 210,
      records: {for (final item in records) dateKey(item.date): item},
      projects: (json['projects'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ProjectConfig.fromJson)
          .toList(),
      holidays: (json['holidays'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HolidayRule.fromJson)
          .toList(),
      backupLogs: (json['backupLogs'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(BackupLog.fromJson)
          .toList(),
    );
  }
}

class TripController extends StateNotifier<TripCalendarState> {
  TripController(this._storage) : super(TripCalendarState.seed()) {
    unawaited(_load());
  }

  final TripStorage _storage;

  Future<void> _load() async {
    final loaded = await _storage.load();
    if (loaded != null) {
      state = loaded;
    }
  }

  void _persist() => unawaited(_storage.save(state));

  void completeOnboarding() {
    state = state.copyWith(onboarded: true);
    _persist();
  }

  void selectDay(DateTime selectedDay, DateTime focusedDay) {
    state = state.copyWith(
      selectedDay: dayOnly(selectedDay),
      focusedDay: focusedDay,
    );
  }

  void focusMonth(DateTime focusedDay) {
    state = state.copyWith(focusedDay: focusedDay);
  }

  void saveRecord(TripRecord record) {
    final next = Map<String, TripRecord>.from(state.records)
      ..[dateKey(record.date)] = record;
    state = state.copyWith(
        records: next, selectedDay: record.date, focusedDay: record.date);
    _persist();
  }

  void deleteRecord(DateTime date) {
    final next = Map<String, TripRecord>.from(state.records)
      ..remove(dateKey(date));
    state = state.copyWith(records: next);
    _persist();
  }

  void updateProject(ProjectConfig project) {
    final next = [
      for (final item in state.projects)
        if (item.name == project.name) project else item,
    ];
    state = state.copyWith(projects: next);
    _persist();
  }

  void replaceProject(String oldName, ProjectConfig project) {
    var replaced = false;
    final next = <ProjectConfig>[];
    for (final item in state.projects) {
      if (item.name == oldName) {
        next.add(project);
        replaced = true;
      } else {
        next.add(item);
      }
    }
    state = state.copyWith(projects: replaced ? next : [...next, project]);
    _persist();
  }

  void addProject(ProjectConfig project) {
    state = state.copyWith(projects: [...state.projects, project]);
    _persist();
  }

  void deleteProject(String name) {
    state = state.copyWith(
      projects: [
        for (final project in state.projects)
          if (project.name != name) project,
      ],
    );
    _persist();
  }

  void updateDefaultAllowanceRate(double value) {
    state = state.copyWith(defaultAllowanceRate: value);
    _persist();
  }

  void batchGenerate(BatchGenerateDraft draft) {
    final next = Map<String, TripRecord>.from(state.records);
    var cursor = dayOnly(draft.start);
    final end = dayOnly(draft.end);
    while (!cursor.isAfter(end)) {
      final skippedByWeekday = !draft.weekdays.contains(cursor.weekday);
      final skippedByHoliday =
          draft.avoidHolidays && state.holidayOn(cursor) != null;
      if (!skippedByWeekday && !skippedByHoliday) {
        final record = TripRecord(
          date: cursor,
          city: draft.city,
          project: draft.project,
          allowanceRate: draft.allowanceRate,
          allowanceAmount: draft.allowanceRate,
          reason: draft.reason,
          transport: draft.transport,
          hasAccommodation: draft.hasAccommodation,
          note: '',
          status: cursor.isBefore(DateTime.now())
              ? TripStatus.finished
              : TripStatus.planned,
        );
        next[dateKey(cursor)] = record;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    state = state.copyWith(
        records: next, selectedDay: draft.start, focusedDay: draft.start);
    _persist();
  }

  void addHoliday(HolidayRule holiday) {
    state = state.copyWith(holidays: [...state.holidays, holiday]);
    _persist();
  }

  void updateHoliday(HolidayRule oldHoliday, HolidayRule nextHoliday) {
    state = state.copyWith(
      holidays: [
        for (final item in state.holidays)
          if (item.name == oldHoliday.name &&
              dateKey(item.start) == dateKey(oldHoliday.start) &&
              dateKey(item.end) == dateKey(oldHoliday.end))
            nextHoliday
          else
            item,
      ],
    );
    _persist();
  }

  void deleteHoliday(HolidayRule holiday) {
    state = state.copyWith(
      holidays: [
        for (final item in state.holidays)
          if (item.name != holiday.name ||
              dateKey(item.start) != dateKey(holiday.start) ||
              dateKey(item.end) != dateKey(holiday.end))
            item,
      ],
    );
    _persist();
  }

  void addBackupLog(String method, String path) {
    state = state.copyWith(
      backupLogs: [
        BackupLog(time: DateTime.now(), method: method, path: path),
        ...state.backupLogs,
      ],
    );
    _persist();
  }

  void importFromJson(String jsonText) {
    final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
    state = TripCalendarState.fromJson(decoded).copyWith(onboarded: true);
    _persist();
  }

  void clearAll() {
    state = TripCalendarState.seed().copyWith(onboarded: true);
    _persist();
  }
}

class TripStorage {
  static const _key = 'travel_calendar_state_v3';

  Future<TripCalendarState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(value) as Map<String, dynamic>;
      return TripCalendarState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(TripCalendarState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }
}
