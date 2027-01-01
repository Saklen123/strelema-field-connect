import 'package:equatable/equatable.dart';

class WardEntity extends Equatable {
  final int id;
  final int clientId;
  final String name;
  final String area;
  final int totalVoters;
  final double outreach;
  final int resolved;
  final int pending;

  const WardEntity({
    required this.id,
    required this.clientId,
    required this.name,
    required this.area,
    required this.totalVoters,
    required this.outreach,
    required this.resolved,
    required this.pending,
  });

  int get totalGrievances => resolved + pending;

  @override
  List<Object?> get props => [
    id,
    clientId,
    name,
    area,
    totalVoters,
    outreach,
    resolved,
    pending,
  ];
}
