class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.pricePerMonth,
    required this.maxHouses,
  });

  final String id;
  final String name;
  final int pricePerMonth;
  final int maxHouses;

  bool get isUnlimited => maxHouses >= unlimited;

  String get houseLimitLabel =>
      isUnlimited ? 'Unlimited houses' : 'Up to $maxHouses ${maxHouses == 1 ? 'house' : 'houses'}';

  static const unlimited = 999;

  // Sample prices: set your own.
  static const basic = SubscriptionPlan(id: 'basic', name: 'Basic', pricePerMonth: 299, maxHouses: 1);
  static const pro = SubscriptionPlan(id: 'pro', name: 'Pro', pricePerMonth: 599, maxHouses: 3);
  static const unlimitedPlan =
      SubscriptionPlan(id: 'unlimited', name: 'Unlimited', pricePerMonth: 999, maxHouses: unlimited);

  static const all = [basic, pro, unlimitedPlan];

  static SubscriptionPlan? byId(String? id) {
    for (final plan in all) {
      if (plan.id == id) return plan;
    }
    return null;
  }
}
