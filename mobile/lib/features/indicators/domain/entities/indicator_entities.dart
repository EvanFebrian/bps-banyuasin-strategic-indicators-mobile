import 'package:equatable/equatable.dart';

class StrategicIndicator extends Equatable {
  const StrategicIndicator({
    required this.id,
    required this.title,
    required this.value,
    required this.unit,
    required this.period,
    required this.change,
    required this.trend,
    required this.category,
    required this.tableId,
  });

  final String id;
  final String title;
  final String value;
  final String unit;
  final String period;
  final String change;
  final String trend;
  final String category;
  final String tableId;

  factory StrategicIndicator.fromJson(Map<String, dynamic> json) {
    return StrategicIndicator(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      value: json['value']?.toString() ?? '-',
      unit: json['unit']?.toString() ?? '',
      period: json['period']?.toString() ?? '',
      change: json['change']?.toString() ?? '',
      trend: json['trend']?.toString() ?? 'stable',
      category: json['category']?.toString() ?? 'Umum',
      tableId: json['table_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'value': value,
        'unit': unit,
        'period': period,
        'change': change,
        'trend': trend,
        'category': category,
        'table_id': tableId,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        value,
        unit,
        period,
        change,
        trend,
        category,
        tableId,
      ];
}

class StatTableSummary extends Equatable {
  const StatTableSummary({
    required this.id,
    required this.title,
    required this.category,
    required this.unit,
    required this.period,
    required this.updatedAt,
    required this.source,
  });

  final String id;
  final String title;
  final String category;
  final String unit;
  final String period;
  final String updatedAt;
  final String source;

  factory StatTableSummary.fromJson(Map<String, dynamic> json) {
    return StatTableSummary(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Umum',
      unit: json['unit']?.toString() ?? '',
      period: json['period']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      source: json['source']?.toString() ?? 'BPS Kabupaten Banyuasin',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'unit': unit,
        'period': period,
        'updated_at': updatedAt,
        'source': source,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        unit,
        period,
        updatedAt,
        source,
      ];
}

class ChartPoint extends Equatable {
  const ChartPoint({
    required this.label,
    required this.value,
  });

  final String label;
  final double value;

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    final raw = json['value'];
    final parsed = raw is num
        ? raw.toDouble()
        : double.tryParse(raw?.toString() ?? '') ?? 0;
    return ChartPoint(
      label: json['label']?.toString() ?? '',
      value: parsed,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
      };

  @override
  List<Object?> get props => [label, value];
}

class TableChartData extends Equatable {
  const TableChartData({
    required this.type,
    required this.xLabel,
    required this.yLabel,
    required this.points,
  });

  final String type;
  final String xLabel;
  final String yLabel;
  final List<ChartPoint> points;

  factory TableChartData.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? const [];
    return TableChartData(
      type: json['type']?.toString() ?? 'bar',
      xLabel: json['x_label']?.toString() ?? '',
      yLabel: json['y_label']?.toString() ?? '',
      points: rawPoints
          .whereType<Map<String, dynamic>>()
          .map(ChartPoint.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'x_label': xLabel,
        'y_label': yLabel,
        'points': points.map((p) => p.toJson()).toList(),
      };

  @override
  List<Object?> get props => [type, xLabel, yLabel, points];
}

class StatTableDetail extends Equatable {
  const StatTableDetail({
    required this.id,
    required this.title,
    required this.category,
    required this.unit,
    required this.period,
    required this.updatedAt,
    required this.source,
    required this.columns,
    required this.rows,
    this.chart,
  });

  final String id;
  final String title;
  final String category;
  final String unit;
  final String period;
  final String updatedAt;
  final String source;
  final List<String> columns;
  final List<List<String>> rows;
  final TableChartData? chart;

  factory StatTableDetail.fromJson(Map<String, dynamic> json) {
    final rawColumns = json['columns'] as List<dynamic>? ?? const [];
    final rawRows = json['rows'] as List<dynamic>? ?? const [];
    final rawChart = json['chart'];
    return StatTableDetail(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Umum',
      unit: json['unit']?.toString() ?? '',
      period: json['period']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      source: json['source']?.toString() ?? 'BPS Kabupaten Banyuasin',
      columns: rawColumns.map((c) => c.toString()).toList(),
      rows: rawRows
          .whereType<List<dynamic>>()
          .map((row) => row.map((cell) => cell.toString()).toList())
          .toList(),
      chart: rawChart is Map<String, dynamic>
          ? TableChartData.fromJson(rawChart)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'unit': unit,
        'period': period,
        'updated_at': updatedAt,
        'source': source,
        'columns': columns,
        'rows': rows,
        if (chart != null) 'chart': chart!.toJson(),
      };

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        unit,
        period,
        updatedAt,
        source,
        columns,
        rows,
        chart,
      ];
}
