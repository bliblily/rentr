/// Cloudinary folders, so photos stay organized per house, room and request.
abstract final class CloudinaryFolders {
  static const root = 'rentr';

  static String house(String houseId) => '$root/houses/$houseId';
  static String room(String houseId, String roomId) => '$root/houses/$houseId/rooms/$roomId';
  static String request(String requestId) => '$root/requests/$requestId';
  static String rentReceipt(String paymentId) => '$root/receipts/$paymentId';
  static String avatar(String uid) => '$root/avatars/$uid';
}
