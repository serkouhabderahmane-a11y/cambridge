import 'dart:developer';

import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/domain/services/order_servics.dart';

import '../../core/messages.dart';
import '../../data/repository/api_repository.dart';
import '../../presentation/widgets/toast.dart';

class OrderServicesImpl extends OrderServices {
  final ApiRepository apiRepository;
  final Messages _messages = Messages();

  OrderServicesImpl({required this.apiRepository});

  @override
  Future<Orders> getOrders() async {
    Map<String, dynamic>? response =
        await apiRepository.get(url: "/provider/order", haveToken: true);
    if (response != null) {
      log("{}", name: "Order length");
      return Orders.fromJson(response);
    }
    return Orders();
  }

  @override
  Future<OrdersDetails> getOrdersById({required int id}) async {
    Map<String, dynamic>? response =
        await apiRepository.get(url: "/provider/order/$id", haveToken: true);

    if (response != null) {
      log("{}", name: "Order length");
      return OrdersDetails.fromJson(response);
    }
    return OrdersDetails();
  }

  @override
  Future updateOrders({required String id, required body}) async {
    try {
      Map<String, dynamic>? response = await apiRepository.update(
          url: "/provider/service/", id: id, haveToken: true, body: body);

      if (response != null) {
        toastWidget(message: _messages.gigUpdatedMessage, isError: false);
        return response;
      }
      return null;
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }
}
