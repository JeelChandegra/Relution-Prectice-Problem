
class Role {
  final String name;
  final List<String> permissions;
  final String? inheritsFrom;

  Role({
    required this.name,
    required this.permissions,
    this.inheritsFrom,
  });
}

class User {
  final String name;
  final String role;

  User(this.name, this.role);
}


class PermissionEngine {
  final Map<String, Role>   roles;

  PermissionEngine(this.roles);


  Set<String> _resolvePermissions(String roleName) {
    final role = roles[roleName];
    if (role == null) return {};

    final Set<String> perms = {};


    perms.addAll(role.permissions);


    if (role.inheritsFrom != null) {
      perms.addAll(_resolvePermissions(role.inheritsFrom!));
    }

    return perms;
  }

  /// Runtime permission check
  bool can(User user, String permission) {
    final perms = _resolvePermissions(user.role);

    return perms.contains('*') || perms.contains(permission);
  }
}



void main() {

  final roles = {
    'staff': Role(
      name: 'staff',
      permissions: ['orders.read'],
    ),
    'manager': Role(
      name: 'manager',
      permissions: ['orders.create'],
      inheritsFrom: 'staff',
    ),
    'admin': Role(
      name: 'admin',
      permissions: ['*'],
      inheritsFrom: 'manager',
    ),
  };

  final engine = PermissionEngine(roles);

  final staff = User('Ravi', 'staff');
  final manager = User('Amit', 'manager');
  final admin = User('Neha', 'admin');

  test(engine, staff, 'orders.read');
  test(engine, staff, 'orders.create');

  test(engine, manager, 'orders.read');
  test(engine, manager, 'orders.create');
  test(engine, manager, 'orders.delete');

  test(engine, admin, 'orders.delete');
  test(engine, admin, 'users.manage');
}

void test(PermissionEngine engine, User user, String action) {
  print('User: ${user.name} (${user.role})');
  print('Action: $action');
  print(engine.can(user, action) ? ' ALLOWED\n' : ' DENIED\n');
}
