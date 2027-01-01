import '../../domain/entities/ward_entity.dart';

class WardModel extends WardEntity {
  const WardModel({
    required super.id,
    required super.clientId,
    required super.name,
    required super.area,
    required super.totalVoters,
    required super.outreach,
    required super.resolved,
    required super.pending,
  });

  factory WardModel.fromJson(Map<String, dynamic> json) {
    return WardModel(
      id: json['id'] as int,
      clientId: json['client_id'] as int,
      name: json['name'] as String,
      area: json['area'] as String,
      totalVoters: json['total_voters'] as int,
      outreach: (json['outreach'] as num).toDouble(),
      resolved: json['resolved'] as int,
      pending: json['pending'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'name': name,
      'area': area,
      'total_voters': totalVoters,
      'outreach': outreach,
      'resolved': resolved,
      'pending': pending,
    };
  }
}
