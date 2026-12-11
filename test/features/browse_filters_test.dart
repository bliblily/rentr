import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/features/tenant/browse/providers/browse_providers.dart';

void main() {
  group('BrowseFilters.activeCount', () {
    test('is zero for the default filters', () {
      expect(const BrowseFilters().activeCount, 0);
    });

    test('counts every active filter option', () {
      const filters = BrowseFilters(
        availability: BrowseAvailability.availableOnly,
        priceRange: BrowsePriceRange.mid,
        amenities: {'Wi-Fi', 'Aircon'},
        types: {RoomType.single},
      );

      expect(filters.activeCount, 1 + 1 + 2 + 1);
    });
  });

  group('BrowsePriceRange.matches', () {
    test('any accepts houses with and without vacant rooms', () {
      expect(BrowsePriceRange.any.matches(null), isTrue);
      expect(BrowsePriceRange.any.matches(2500), isTrue);
    });

    test('budget covers up to 3000', () {
      expect(BrowsePriceRange.budget.matches(3000), isTrue);
      expect(BrowsePriceRange.budget.matches(3001), isFalse);
    });

    test('mid covers 3001 to 6000', () {
      expect(BrowsePriceRange.mid.matches(3001), isTrue);
      expect(BrowsePriceRange.mid.matches(6000), isTrue);
      expect(BrowsePriceRange.mid.matches(3000), isFalse);
      expect(BrowsePriceRange.mid.matches(6001), isFalse);
    });

    test('premium covers above 6000', () {
      expect(BrowsePriceRange.premium.matches(6001), isTrue);
      expect(BrowsePriceRange.premium.matches(6000), isFalse);
    });

    test('non-any ranges exclude houses without a rate', () {
      for (final range in [
        BrowsePriceRange.budget,
        BrowsePriceRange.mid,
        BrowsePriceRange.premium,
      ]) {
        expect(range.matches(null), isFalse);
      }
    });
  });

  group('BrowseFilters.copyWith', () {
    test('overrides only the provided fields', () {
      const original = BrowseFilters(
        availability: BrowseAvailability.availableOnly,
        priceRange: BrowsePriceRange.budget,
        amenities: {'Wi-Fi'},
        types: {RoomType.double},
      );

      final updated = original.copyWith(priceRange: BrowsePriceRange.premium);

      expect(updated.availability, BrowseAvailability.availableOnly);
      expect(updated.priceRange, BrowsePriceRange.premium);
      expect(updated.amenities, {'Wi-Fi'});
      expect(updated.types, {RoomType.double});
    });
  });
}
