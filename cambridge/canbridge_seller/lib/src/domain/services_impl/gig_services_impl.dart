import 'dart:developer';

import '../../../src/data/models/gig_category_model.dart';

import '../../../main.dart';
import '../../core/messages.dart';
import '../../data/models/gig_model.dart';
import '../../data/repository/api_repository.dart';
import '../../presentation/widgets/toast.dart';
import '../services/gig_services.dart';

class GigServicesImpl extends GigServices {
  final ApiRepository apiRepository;
  final Messages _messages = Messages();

  GigServicesImpl({required this.apiRepository});

  @override
  Future getGigs() async {
    constants.gigs = [];
    // try {
    Map<String, dynamic>? response =
        await apiRepository.get(url: "/provider/packages", haveToken: true);

    if (response != null) {
      print("-------------------------------");
      print(response);
      constants.gigs = (response['data'] as List)
          .map((data) => GigModel.fromJson(data))
          .toList();
      print("${constants.gigs.length}");
    }
    // } catch (error) {
    //   log("$error", name: "error");
    //   toastWidget(message: error.toString(), isError: true);
    // }
  }

  @override
  Future<Map<String, dynamic>?> createGigs({required dynamic body}) async {
    try {
      Map<String, dynamic>? response = await apiRepository.post(
          url: "/provider/service", haveToken: true, body: body);

      if (response != null) {
        // toastWidget(message: _messages.gigCreatedMessage, isError: false);
        getGigs();

        return response;
      }
      return null;
    } catch (error) {
      //  toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  @override
  Future getGigCategories() async {
    try {
      Map<String, dynamic>? response =
          await apiRepository.get(url: "/common/categories", haveToken: true);
      print("+++++++++++++++++++++++++++");
      print(response);
      if (response != null) {
        constants.gigCategories = (response['data'] as List)
            .map((data) => GigCategoryModel.fromJson(data))
            .toList();
        await getGigs();
        log("${constants.gigs.length}", name: "gig category length");
      }
    } catch (error) {
      log("$error", name: "error");
      // toastWidget(message: error.toString(), isError: true);
    }
  }

  @override
  Future updateGigs({required String id, required body}) async {
    try {
      Map<String, dynamic>? response = await apiRepository.update(
          url: "/provider/service/", id: id, haveToken: true, body: body);

      if (response != null) {
        print(response);
        getGigs();
        //  toastWidget(message: _messages.gigUpdatedMessage, isError: false);
        return response;
      }
      return null;
    } catch (error) {
      print(error);
      //   toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }
}
