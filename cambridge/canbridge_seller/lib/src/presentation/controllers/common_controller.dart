

import '../../domain/services/common_services.dart';

class CommonController {
  final CommonServices commonServices;

  CommonController({
    required this.commonServices,
  });

  Future handleInitialSetting() async {
    await commonServices.initialSetting();
  }
}
