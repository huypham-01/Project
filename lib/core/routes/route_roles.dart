class UserRoles {
  static const admin = 'admin';
  static const manager = 'manager';
  static const developer = 'developer';
  static const viewer = 'viewer';
}

class RouteRoles {
  static const Map<String, List<String>> accessRules = {
    // Mọi người đều vào được login
    '/login': [],

    // Chỉ người đã đăng nhập (bất kỳ role)
    '/projects': [UserRoles.admin, UserRoles.manager, UserRoles.developer, UserRoles.viewer],

    // Chỉ người có quyền quản lý dự án
    '/issues/create': [UserRoles.admin, UserRoles.manager],

    // Mọi người trong dự án có thể xem issue
    '/issues': [UserRoles.admin, UserRoles.manager, UserRoles.developer, UserRoles.viewer],

    // Chỉ người liên quan có thể xem chi tiết
    '/issues/detail': [UserRoles.admin, UserRoles.manager, UserRoles.developer],
  };
}
