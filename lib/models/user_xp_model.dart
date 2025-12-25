import 'package:hive/hive.dart';

part 'user_xp_model.g.dart';

@HiveType(typeId: 10)
class UserXpModel extends HiveObject {
  @HiveField(0)
  int totalXp;

  UserXpModel({required this.totalXp});
}
