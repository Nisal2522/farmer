import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../modules/shell/shell_controller.dart';
import '../services/auth_service.dart';
import 'app_routes.dart';

/// Web: refreshing the browser on an inner page (e.g. `/#/audits`) starts the
/// app fresh, straight on that page. Its controllers are normally created by
/// the Home (shell) route and its arguments (a farmer, a project...) are gone,
/// so the page would fail and show a grey screen.
///
/// When that happens, send the user to Home if they are signed in, otherwise
/// to Login. Normal in-app navigation is unaffected: the shell is already up.
class ReloadGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.isRegistered<ShellController>()) return null;
    final signedIn = Get.isRegistered<AuthService>() && Get.find<AuthService>().user.value != null;
    return RouteSettings(name: signedIn ? Routes.shell : Routes.login);
  }
}

/// Adds [ReloadGuard] to every page except Login and Home.
List<GetPage<dynamic>> withReloadGuard(List<GetPage<dynamic>> pages) => [
  for (final p in pages)
    if (p.name == Routes.login || p.name == Routes.shell)
      p
    else
      p.copy(middlewares: [...?p.middlewares, ReloadGuard()]),
];
