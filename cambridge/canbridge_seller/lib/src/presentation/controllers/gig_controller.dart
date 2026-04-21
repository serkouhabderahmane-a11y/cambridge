import '../../domain/services/gig_services.dart';

class GigController {
  final GigServices gigServices;

  GigController({required this.gigServices});

  Future handleGetGigs() async {
    await gigServices.getGigs();
  }

  Future handleCreateGigs({required dynamic body}) async {
    await gigServices.createGigs(body: body);
  }

  Future handleUpdateGigs(String id, {required dynamic body}) async {
    await gigServices.updateGigs(id: id, body: body);
  }
}
