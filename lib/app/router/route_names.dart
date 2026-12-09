abstract final class RouteNames {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const roleSelection = '/role';

  static const ownerPaywall = '/owner/paywall';
  static const ownerHome = '/owner';
  static const guestHome = '/guest';
  static const tenantHome = '/tenant';
  static const notifications = '/notifications';
  static const ownerMessages = '/owner/messages';
  static const ownerMessagesPattern = '/owner/messages/:tenancyId';
  static const tenantMessages = '/tenant/messages';
  static const tenantMessagesPattern = '/tenant/messages/:tenancyId';
  static const tenantPayments = '/tenant/payments';
  static const tenantRequests = '/tenant/requests';
  static const tenantAnnouncements = '/tenant/announcements';
  static const tenantApplications = '/tenant/applications';

  // Owner: boarding houses and rooms
  static const ownerHouseNew = '/owner/houses/new';
  static const ownerHousePattern = '/owner/houses/:houseId';
  static const ownerHouseEditPattern = '/owner/houses/:houseId/edit';
  static const ownerRoomNewPattern = '/owner/houses/:houseId/rooms/new';
  static const ownerRoomEditPattern = '/owner/houses/:houseId/rooms/:roomId/edit';

  static String ownerHouse(String houseId) => '/owner/houses/$houseId';
  static String ownerHouseEdit(String houseId) => '/owner/houses/$houseId/edit';
  static String ownerRoomNew(String houseId) => '/owner/houses/$houseId/rooms/new';
  static String ownerRoomEdit(String houseId, String roomId) =>
      '/owner/houses/$houseId/rooms/$roomId/edit';

  // Owner: tenants (tenancy detail and adding an existing tenant)
  static const ownerTenantNewPattern = '/owner/houses/:houseId/tenants/new';
  static const ownerTenantPattern = '/owner/tenants/:tenancyId';

  // Old name kept for compatibility; use [ownerTenantNewPattern].
  static const ownerTenantAddPattern = ownerTenantNewPattern;

  static String ownerTenantAdd(String houseId) => '/owner/houses/$houseId/tenants/new';
  static String ownerTenant(String tenancyId) => '/owner/tenants/$tenancyId';
  static String ownerTenancyMessages(String tenancyId) =>
      '/owner/messages/$tenancyId';
  static String tenantTenancyMessages(String tenancyId) =>
      '/tenant/messages/$tenancyId';

  // Owner: rent
  static const ownerRecordPaymentPattern = '/owner/rent/:tenancyId/:month';
  static const ownerUpdateDuesPattern = '/owner/rent/:tenancyId/:month/dues';
  static const ownerPaymentHistoryPattern = '/owner/houses/:houseId/payments';

  static String ownerRecordPayment(String tenancyId, String month) =>
      '/owner/rent/$tenancyId/$month';
  static String ownerUpdateDues(String tenancyId, String month) =>
      '/owner/rent/$tenancyId/$month/dues';
  static String ownerPaymentHistory(String houseId) => '/owner/houses/$houseId/payments';

  // Owner: maintenance and announcements
  static const ownerMaintenance = '/owner/maintenance';
  static const ownerMaintenanceDetailPattern = '/owner/maintenance/:requestId';
  static const ownerAnnouncements = '/owner/announcements';
  static const ownerAnnouncementNew = '/owner/announcements/new';

  static String ownerMaintenanceDetail(String requestId) => '/owner/maintenance/$requestId';

  // Tenant: new maintenance request
  static const tenantRequestNew = '/tenant/requests/new';

  // Any signed-in user
  static const profile = '/profile';
  static const settings = '/settings';
  static const help = '/help';

  // Owner: inquiries
  static const ownerInquiries = '/owner/inquiries';

  // Guest: ask the owner a question (optional ?room=roomId)
  static const guestInquiryPattern = '/guest/houses/:houseId/inquiry';
  static String guestInquiry(String houseId, {String? roomId}) =>
      '/guest/houses/$houseId/inquiry${roomId == null ? '' : '?room=$roomId'}';

  // Tenant/guest: browse a published house and its rooms
  static const guestHousePattern = '/guest/houses/:houseId';
  static const guestRoomPattern = '/guest/houses/:houseId/rooms/:roomId';

  static String guestHouse(String houseId) => '/guest/houses/$houseId';
  static String guestRoom(String houseId, String roomId) =>
      '/guest/houses/$houseId/rooms/$roomId';
}
