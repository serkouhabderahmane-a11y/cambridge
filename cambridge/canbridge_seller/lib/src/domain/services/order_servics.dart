import '../../data/models/order_details.dart';
import '../../data/models/order_history_model.dart';

abstract class OrderServices {
  Future<Orders> getOrders();
  Future<OrdersDetails> getOrdersById({required int id});
  Future updateOrders({required String id, required dynamic body});
}
