import 'package:flutter/material.dart';
import 'company.dart';

/// Projection UI d'une file prête à être affichée dans les écrans existants.
class QueueService {
  final String id;
  final String companyId;
  final String companyName;
  final CompanyType companyType;
  final String location;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int currentQueueLength;
  final int averageWaitMinutes;
  final bool isAvailable;

  const QueueService({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.companyType,
    required this.location,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.currentQueueLength,
    required this.averageWaitMinutes,
    required this.isAvailable,
  });

  int get totalEstimatedWait => currentQueueLength * averageWaitMinutes;

  bool get isShortQueue => currentQueueLength <= 3;

  bool get isLongQueue => currentQueueLength > 10;

  String get queueLoadLabel {
    if (currentQueueLength == 0) {
      return 'File vide';
    }
    if (isShortQueue) {
      return 'File courte';
    }
    if (isLongQueue) {
      return 'File longue';
    }
    return 'File modérée';
  }

  String get companyTypeLabel => companyType.label;

  QueueService copyWith({
    String? id,
    String? companyId,
    String? companyName,
    CompanyType? companyType,
    String? location,
    String? name,
    String? description,
    IconData? icon,
    Color? color,
    int? currentQueueLength,
    int? averageWaitMinutes,
    bool? isAvailable,
  }) =>
      QueueService(
        id: id ?? this.id,
        companyId: companyId ?? this.companyId,
        companyName: companyName ?? this.companyName,
        companyType: companyType ?? this.companyType,
        location: location ?? this.location,
        name: name ?? this.name,
        description: description ?? this.description,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        currentQueueLength: currentQueueLength ?? this.currentQueueLength,
        averageWaitMinutes: averageWaitMinutes ?? this.averageWaitMinutes,
        isAvailable: isAvailable ?? this.isAvailable,
      );
}
