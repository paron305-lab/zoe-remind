import 'package:connectivity_plus/connectivity_plus.dart';

/// Anong koneksyon ang gamit ng phone ngayon.
enum NetKind { wifi, mobile, none }

/// Isang lugar lang para sa tanong na "naka-Wi-Fi ba?" (Settings, Chat, auto-download).
class NetStatus {
  NetStatus._();

  /// Ethernet at VPN = wifi para sa pasya sa download.
  /// Hindi ma-check → wifi (may confirm dialog pa rin ang mga download).
  static Future<NetKind> now() async {
    try {
      return of(await Connectivity().checkConnectivity());
    } catch (_) {
      return NetKind.wifi;
    }
  }

  static NetKind of(List<ConnectivityResult> r) {
    if (r.contains(ConnectivityResult.wifi) ||
        r.contains(ConnectivityResult.ethernet) ||
        r.contains(ConnectivityResult.vpn)) {
      return NetKind.wifi;
    }
    return r.contains(ConnectivityResult.mobile) ? NetKind.mobile : NetKind.none;
  }

  /// Tumutunog kapag nagbago ang koneksyon habang bukas ang app.
  static Stream<NetKind> get changes => Connectivity().onConnectivityChanged.map(of);
}
