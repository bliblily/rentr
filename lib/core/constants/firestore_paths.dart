abstract final class FirestorePaths {
  static const users = 'users';
  // Subcollection of users; doc id = houseId. Points at the tenant's active
  // tenancy doc, needed when its id is not the deterministic tenancyId()
  // (manual tenancies keep their `manual-...` id after being claimed).
  static const activeTenancies = 'activeTenancies';
  static const houses = 'houses';
  static const rooms = 'rooms'; // subcollection of houses
  static const applications = 'applications';
  static const tenancies = 'tenancies';
  static const manualTenantClaims = 'manualTenantClaims';
  static const payments = 'payments'; // manually encoded rent payments
  static const maintenanceRequests = 'maintenanceRequests';
  static const announcements = 'announcements';
  static const inquiries = 'inquiries';
  static const inquiryMessages = 'messages';
  static const tenancyMessages = 'messages';
  static const notifications = 'notifications';
  static const subscriptions = 'subscriptions'; // doc id = ownerId

  static String user(String uid) => '$users/$uid';
  static String house(String houseId) => '$houses/$houseId';
  static String roomsOf(String houseId) => '$houses/$houseId/$rooms';
  static String room(String houseId, String roomId) =>
      '${roomsOf(houseId)}/$roomId';
  static String subscription(String ownerId) => '$subscriptions/$ownerId';
  static String notificationItems(String userId) =>
      '$notifications/$userId/items';
  static String tenancyMessageItems(String tenancyId) =>
      '$tenancies/$tenancyId/$tenancyMessages';

  /// Deterministic id so security rules can check a tenancy with exists().
  static String tenancyId(String tenantId, String houseId) =>
      '${tenantId}_$houseId';

  static String userActiveTenancy(String uid, String houseId) =>
      '$users/$uid/$activeTenancies/$houseId';
}
