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

  static String ownerTenantAdd(String houseId) => '/owner/houses/$houseId/tenants/new';
  static String ownerTenant(String tenancyId) => '/owner/tenants/$tenancyId';

  // Tenant/guest: browse a published house and its rooms
  static const guestHousePattern = '/guest/houses/:houseId';
  static const guestRoomPattern = '/guest/houses/:houseId/rooms/:roomId';

  static String guestHouse(String houseId) => '/guest/houses/$houseId';
  static String guestRoom(String houseId, String roomId) =>
      '/guest/houses/$houseId/rooms/$roomId';
}
