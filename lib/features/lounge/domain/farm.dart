import 'dart:convert';
import '../../../core/errors/app_exception.dart';

/// Local farm rules; values are independent demo balancing, not server rules.
const farmCrops = [
  FarmCrop('wheat', 'Wheat', '🌾', 60, 5, 12),
  FarmCrop('carrot', 'Carrot', '🥕', 120, 10, 24),
  FarmCrop('corn', 'Corn', '🌽', 180, 15, 36),
  FarmCrop('strawberry', 'Strawberry', '🍓', 240, 25, 60),
];

class FarmCrop {
  const FarmCrop(
    this.id,
    this.name,
    this.emoji,
    this.seconds,
    this.cost,
    this.sale,
  );
  final String id, name, emoji;
  final int seconds, cost, sale;
}

class FarmState {
  FarmState({
    this.coins = 0,
    this.plots = 3,
    this.harvests = 0,
    Map<String, int>? seeds,
    Map<String, int>? storage,
    Map<String, String>? growing,
    this.awardDay = '',
    this.stealDay = '',
  }) : seeds = seeds ?? {'wheat': 3},
       storage = storage ?? {},
       growing = growing ?? {};
  final int coins, plots, harvests;
  final Map<String, int> seeds, storage;

  /// Plot -> crop ID and UTC harvest timestamp separated by a colon.
  final Map<String, String> growing;
  final String awardDay, stealDay;
  factory FarmState.decode(String? raw) {
    if (raw == null) return FarmState();
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return FarmState(
      coins: m['coins'] as int,
      plots: m['plots'] as int,
      harvests: m['harvests'] as int,
      seeds: Map<String, int>.from(m['seeds'] as Map),
      storage: Map<String, int>.from(m['storage'] as Map),
      growing: Map<String, String>.from(m['growing'] as Map),
      awardDay: m['awardDay'] as String,
      stealDay: m['stealDay'] as String,
    );
  }
  String encode() => jsonEncode({
    'coins': coins,
    'plots': plots,
    'harvests': harvests,
    'seeds': seeds,
    'storage': storage,
    'growing': growing,
    'awardDay': awardDay,
    'stealDay': stealDay,
  });
  FarmCrop? cropAt(int plot) {
    final entry = growing['$plot'];
    return entry == null
        ? null
        : farmCrops.firstWhere((c) => c.id == entry.split(':').first);
  }

  int remaining(int plot, DateTime now) {
    final entry = growing['$plot'];
    if (entry == null) return 0;
    final ms = int.parse(entry.split(':').last) - now.millisecondsSinceEpoch;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  FarmState act(
    String action, {
    int plot = 0,
    String crop = 'wheat',
    required DateTime now,
  }) {
    var money = coins, land = plots, total = harvests;
    var award = awardDay, steal = stealDay;
    final bag = {...seeds}, barn = {...storage}, plants = {...growing};
    final item = farmCrops.where((c) => c.id == crop).firstOrNull;
    final day = now.toIso8601String().substring(0, 10);
    void require(bool ok, String message) {
      if (!ok) throw AppException(message);
    }

    switch (action) {
      case 'plant':
        require(plot >= 0 && plot < land, 'Expand to unlock this plot.');
        require(!plants.containsKey('$plot'), 'This plot is already planted.');
        require(
          item != null && (bag[crop] ?? 0) > 0,
          'Get seeds from the Shop.',
        );
        bag[crop] = bag[crop]! - 1;
        plants['$plot'] =
            '$crop:${now.add(Duration(seconds: item!.seconds)).millisecondsSinceEpoch}';
      case 'harvest':
        require(plants.containsKey('$plot'), 'Plant a seed first.');
        require(remaining(plot, now) == 0, 'Your crop is still growing.');
        final id = plants.remove('$plot')!.split(':').first;
        barn[id] = (barn[id] ?? 0) + 1;
        total++;
      case 'buy':
        require(item != null, 'Choose a seed.');
        require(
          money >= item!.cost,
          'Not enough farm coins. Harvest and sell crops.',
        );
        money -= item.cost;
        bag[crop] = (bag[crop] ?? 0) + 1;
      case 'sell':
        require(item != null && (barn[crop] ?? 0) > 0, 'No crops to sell.');
        money += barn[crop]! * item!.sale;
        barn[crop] = 0;
      case 'expand':
        require(land < 9, 'All plots are unlocked.');
        final cost = (land - 2) * 30;
        require(money >= cost, 'Expansion needs $cost farm coins.');
        money -= cost;
        land++;
      case 'award':
        require(award != day, 'Today’s award has already been collected.');
        bag['wheat'] = (bag['wheat'] ?? 0) + 3;
        award = day;
      case 'order':
        require((barn['wheat'] ?? 0) >= 3, 'This order needs 3 Wheat.');
        barn['wheat'] = barn['wheat']! - 3;
        money += 45;
      case 'steal':
        require(steal != day, 'You already visited the demo neighbor today.');
        barn['wheat'] = (barn['wheat'] ?? 0) + 1;
        steal = day;
      default:
        throw const AppException('Unknown farm action.');
    }
    return FarmState(
      coins: money,
      plots: land,
      harvests: total,
      seeds: bag,
      storage: barn,
      growing: plants,
      awardDay: award,
      stealDay: steal,
    );
  }
}
