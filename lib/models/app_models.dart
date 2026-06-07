import 'dart:convert';

DateTime dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final date = dayOnly(value);
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

String monthLabel(DateTime value) => '${value.year}年${value.month}月';

String monthDayLabel(DateTime value) =>
    '${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

String weekdayLabel(DateTime value) {
  const labels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  return labels[value.weekday - 1];
}

String shortWeekdayLabel(int weekday) {
  const labels = ['一', '二', '三', '四', '五', '六', '日'];
  return labels[weekday - 1];
}

String money(num value) => '¥${value.toStringAsFixed(0)}';

enum TripStatus {
  traveling,
  active,
  planned,
  finished,
}

extension TripStatusText on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.traveling:
        return '出差中';
      case TripStatus.active:
        return '进行中';
      case TripStatus.planned:
        return '未开始';
      case TripStatus.finished:
        return '已结束';
    }
  }

  String get storageKey => name;
}

TripStatus tripStatusFromStorage(String? value) {
  return TripStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => TripStatus.planned,
  );
}

class TripRecord {
  const TripRecord({
    required this.date,
    required this.city,
    required this.project,
    required this.allowanceRate,
    required this.allowanceAmount,
    required this.reason,
    required this.transport,
    required this.hasAccommodation,
    required this.note,
    required this.hasOvertime,
    required this.overtimeHours,
    required this.status,
  });

  factory TripRecord.blank(DateTime date) {
    return TripRecord(
      date: dayOnly(date),
      city: '',
      project: '',
      allowanceRate: 0,
      allowanceAmount: 0,
      reason: '',
      transport: '',
      hasAccommodation: false,
      note: '',
      hasOvertime: false,
      overtimeHours: 0,
      status: TripStatus.planned,
    );
  }

  final DateTime date;
  final String city;
  final String project;
  final double allowanceRate;
  final double allowanceAmount;
  final String reason;
  final String transport;
  final bool hasAccommodation;
  final String note;
  final bool hasOvertime;
  final double overtimeHours;
  final TripStatus status;

  bool get hasTrip => city.trim().isNotEmpty || project.trim().isNotEmpty;

  TripRecord copyWith({
    DateTime? date,
    String? city,
    String? project,
    double? allowanceRate,
    double? allowanceAmount,
    String? reason,
    String? transport,
    bool? hasAccommodation,
    String? note,
    bool? hasOvertime,
    double? overtimeHours,
    TripStatus? status,
  }) {
    return TripRecord(
      date: dayOnly(date ?? this.date),
      city: city ?? this.city,
      project: project ?? this.project,
      allowanceRate: allowanceRate ?? this.allowanceRate,
      allowanceAmount: allowanceAmount ?? this.allowanceAmount,
      reason: reason ?? this.reason,
      transport: transport ?? this.transport,
      hasAccommodation: hasAccommodation ?? this.hasAccommodation,
      note: note ?? this.note,
      hasOvertime: hasOvertime ?? this.hasOvertime,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': dateKey(date),
        'city': city,
        'project': project,
        'allowanceRate': allowanceRate,
        'allowanceAmount': allowanceAmount,
        'reason': reason,
        'transport': transport,
        'hasAccommodation': hasAccommodation,
        'note': note,
        'hasOvertime': hasOvertime,
        'overtimeHours': overtimeHours,
        'status': status.storageKey,
      };

  factory TripRecord.fromJson(Map<String, dynamic> json) {
    return TripRecord(
      date: DateTime.parse(json['date'] as String),
      city: json['city'] as String? ?? '',
      project: json['project'] as String? ?? '',
      allowanceRate: (json['allowanceRate'] as num?)?.toDouble() ?? 0,
      allowanceAmount: (json['allowanceAmount'] as num?)?.toDouble() ?? 0,
      reason: json['reason'] as String? ?? '',
      transport: json['transport'] as String? ?? '',
      hasAccommodation: json['hasAccommodation'] as bool? ?? false,
      note: json['note'] as String? ?? '',
      hasOvertime: json['hasOvertime'] as bool? ?? false,
      overtimeHours: (json['overtimeHours'] as num?)?.toDouble() ?? 0,
      status: tripStatusFromStorage(json['status'] as String?),
    );
  }
}

class ProjectConfig {
  const ProjectConfig({
    required this.name,
    required this.defaultCity,
    required this.allowanceRate,
    required this.overtimeRule,
    required this.overtimeHours,
    required this.enabled,
    required this.reasonTemplate,
    required this.transport,
    required this.hasAccommodation,
  });

  final String name;
  final String defaultCity;
  final double allowanceRate;
  final String overtimeRule;
  final double overtimeHours;
  final bool enabled;
  final String reasonTemplate;
  final String transport;
  final bool hasAccommodation;

  ProjectConfig copyWith({
    String? name,
    String? defaultCity,
    double? allowanceRate,
    String? overtimeRule,
    double? overtimeHours,
    bool? enabled,
    String? reasonTemplate,
    String? transport,
    bool? hasAccommodation,
  }) {
    return ProjectConfig(
      name: name ?? this.name,
      defaultCity: defaultCity ?? this.defaultCity,
      allowanceRate: allowanceRate ?? this.allowanceRate,
      overtimeRule: overtimeRule ?? this.overtimeRule,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      enabled: enabled ?? this.enabled,
      reasonTemplate: reasonTemplate ?? this.reasonTemplate,
      transport: transport ?? this.transport,
      hasAccommodation: hasAccommodation ?? this.hasAccommodation,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'defaultCity': defaultCity,
        'allowanceRate': allowanceRate,
        'overtimeRule': overtimeRule,
        'overtimeHours': overtimeHours,
        'enabled': enabled,
        'reasonTemplate': reasonTemplate,
        'transport': transport,
        'hasAccommodation': hasAccommodation,
      };

  factory ProjectConfig.fromJson(Map<String, dynamic> json) {
    return ProjectConfig(
      name: json['name'] as String? ?? '',
      defaultCity: json['defaultCity'] as String? ?? '',
      allowanceRate: (json['allowanceRate'] as num?)?.toDouble() ?? 0,
      overtimeRule: json['overtimeRule'] as String? ?? '工作日晚1h',
      overtimeHours: (json['overtimeHours'] as num?)?.toDouble() ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      reasonTemplate: json['reasonTemplate'] as String? ?? '',
      transport: json['transport'] as String? ?? '高铁',
      hasAccommodation: json['hasAccommodation'] as bool? ?? false,
    );
  }
}

class HolidayRule {
  const HolidayRule({
    required this.name,
    required this.start,
    required this.end,
    required this.isOfficial,
  });

  final String name;
  final DateTime start;
  final DateTime end;
  final bool isOfficial;

  bool contains(DateTime value) {
    final date = dayOnly(value);
    return !date.isBefore(dayOnly(start)) && !date.isAfter(dayOnly(end));
  }

  String get rangeLabel {
    if (dateKey(start) == dateKey(end)) {
      return '${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
    }
    final from =
        '${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
    final to =
        '${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    return '$from ~ $to';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'start': dateKey(start),
        'end': dateKey(end),
        'isOfficial': isOfficial,
      };

  factory HolidayRule.fromJson(Map<String, dynamic> json) {
    return HolidayRule(
      name: json['name'] as String? ?? '',
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      isOfficial: json['isOfficial'] as bool? ?? false,
    );
  }
}

class BackupLog {
  const BackupLog({
    required this.time,
    required this.method,
    required this.path,
  });

  final DateTime time;
  final String method;
  final String path;

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'method': method,
        'path': path,
      };

  factory BackupLog.fromJson(Map<String, dynamic> json) {
    return BackupLog(
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
      method: json['method'] as String? ?? '',
      path: json['path'] as String? ?? '',
    );
  }
}

class DistributionItem {
  const DistributionItem({
    required this.name,
    required this.days,
    required this.amount,
  });

  final String name;
  final int days;
  final double amount;
}

class MonthlySummary {
  const MonthlySummary({
    required this.tripDays,
    required this.allowanceAmount,
    required this.overtimeDays,
    required this.overtimeHours,
    required this.cityCount,
  });

  final int tripDays;
  final double allowanceAmount;
  final int overtimeDays;
  final double overtimeHours;
  final int cityCount;
}

class BatchGenerateDraft {
  const BatchGenerateDraft({
    required this.project,
    required this.city,
    required this.start,
    required this.end,
    required this.weekdays,
    required this.allowanceRate,
    required this.reason,
    required this.transport,
    required this.hasAccommodation,
    required this.useProjectOvertime,
    required this.avoidHolidays,
  });

  final String project;
  final String city;
  final DateTime start;
  final DateTime end;
  final Set<int> weekdays;
  final double allowanceRate;
  final String reason;
  final String transport;
  final bool hasAccommodation;
  final bool useProjectOvertime;
  final bool avoidHolidays;
}

String prettyJson(Object value) =>
    const JsonEncoder.withIndent('  ').convert(value);
