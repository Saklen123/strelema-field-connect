import 'package:equatable/equatable.dart';

class ClientEntity extends Equatable {
  final int id;
  final String name;
  final String constituency;
  final String district;
  final String state;

  const ClientEntity({
    required this.id,
    required this.name,
    required this.constituency,
    required this.district,
    required this.state,
  });

  @override
  List<Object?> get props => [id, name, constituency, district, state];
}
