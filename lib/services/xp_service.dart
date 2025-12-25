import 'package:hive/hive.dart';
import '../models/user_xp_model.dart';

class XpService {
  static Box<UserXpModel> get _box => Hive.box<UserXpModel>('user_xp');

  /// Initialiser les XP si première ouverture
  static void initXpIfNeeded() {
    if (_box.isEmpty) {
      _box.put('xp', UserXpModel(totalXp: 0));
    }
  }

  /// Lire les XP
  static int getXp() {
    return _box.get('xp')?.totalXp ?? 0;
  }

  /// Ajouter des XP
  static void addXp(int value) {
    final xpModel = _box.get('xp');
    if (xpModel == null) return;

    xpModel.totalXp += value;
    xpModel.save();
  }

  /// Reset (optionnel)
  static void resetXp() {
    _box.put('xp', UserXpModel(totalXp: 0));
  }
}
