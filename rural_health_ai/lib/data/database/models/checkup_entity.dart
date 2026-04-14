import '../../../domain/entities/checkup.dart';

class CheckupEntity {
  const CheckupEntity(this.data);

  final Checkup data;

  Map<String, dynamic> toMap() => data.toJson();

  factory CheckupEntity.fromMap(Map<String, dynamic> map) => CheckupEntity(Checkup.fromJson(map));
}
