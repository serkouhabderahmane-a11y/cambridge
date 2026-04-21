import 'package:canbridge_seller_clean/src/domain/services/order_servics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../main.dart';
import '../../core/messages.dart';
import '../../presentation/screens/home/home.dart';
import '../../presentation/screens/login/login.dart';
import '../services/common_services.dart';
import '../services/gig_services.dart';

class CommonServicesImpl extends CommonServices {
  final GigServices gigServices;

  CommonServicesImpl({required this.gigServices});

  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final Messages _messages = Messages();

  @override
  Future<void> initialSetting() async {}
}
