import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

void main() {
  Room createRoom(List<String> amenities) => Room(
    id: 'room',
    houseId: 'house',
    label: 'Room 1',
    type: RoomType.single,
    monthlyRate: 1000,
    amenities: amenities,
  );

  test('utility inclusion follows the room amenities', () {
    final room = createRoom([Amenities.waterIncluded]);

    expect(room.waterIncluded, isTrue);
    expect(room.electricityIncluded, isFalse);
  });

  test('neither utility is included when amenities are absent', () {
    final room = createRoom(const []);

    expect(room.waterIncluded, isFalse);
    expect(room.electricityIncluded, isFalse);
  });
}
