import 'package:canbridge_seller_clean/src/core/questions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '/src/data/models/order_history_model.dart';
import '/src/data/repository_impl/api_repository_impl.dart';
import '/src/domain/services/order_servics.dart';
import '/src/presentation/screens/order_history/widgets/order.dart';
import '/src/presentation/screens/order_history/widgets/tab.dart';
import '../../../domain/services_impl/order_services_impl.dart';
import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  static const routeName = "/Order-History-Screen";

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String tab = "Negotiating";
  String tab2 = "Order History";
  late OrderServices orderServices;

  // Holds the orders fetched from the API
  List<OrderModelbeta> orders = [];

  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    orderServices = OrderServicesImpl(apiRepository: ApiRepositoryImpl());
    fetchOrders(); // Fetch orders on init
  }

  // Fetch orders based on the current tab
  Future<void> fetchOrders() async {
    try {
      setState(() {
        isLoading = true;
      });
      Orders ordersData = await orderServices.getOrders();
      setState(() {
        orders = ordersData.data!;
        isLoading = false;
      });
    } catch (e) {
// ("Error fetching orders: $e");
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  updateTab(String tab) {
    this.tab = tab;
  }

  @override
  Widget build(BuildContext context) {
    // Filter orders based on the selected tab
    final filteredOrders = orders
        .where((order) => mapStatusToSimplifiedStatus(order.status!) == tab)
        .toList();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      /*  drawer: DrawerWidget(
        tab: tab2,
        updateTab: updateTab,
      ),*/
      body: CoverWidget(
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: constants.responsivePadding20,
          ),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        _scaffoldKey.currentState?.openDrawer();
                      },
                      child: SvgPicture.asset("assets/svgs/menu_icon.svg")),
                  HeadingWidget(
                    title: 'Order History',
                    color: ColorConstants().secondaryColor,
                  ),
                  QuestionMarkFAB(),
                ],
              ),
              const SizedBox(height: 40),
              Container(
                /*  decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: ColorConstants().primaryColor.withOpacity(0.4),
                ),*/
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TabWidget(
                      text: "Negotiating",
                      onPressedFunction: () {
                        setState(() {
                          tab = "Negotiating";
                          fetchOrders(); // Re-fetch orders for the new tab
                        });
                      },
                      tab: tab,
                    ),
                    TabWidget(
                      text: "In-Progress",
                      onPressedFunction: () {
                        setState(() {
                          tab = "In-Progress";
                          fetchOrders(); // Re-fetch orders for the new tab
                        });
                      },
                      tab: tab,
                    ),
                    TabWidget(
                      text: "Completed",
                      onPressedFunction: () {
                        setState(() {
                          tab = "Completed";
                          fetchOrders(); // Re-fetch orders for the new tab
                        });
                      },
                      tab: tab,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Expanded(
                      child: filteredOrders.isEmpty
                          ? const Center(child: Text("No Orders Found"))
                          : ListView.builder(
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];
                                return OrderWidget(
                                  orderModel: order,
                                  status: tab,
                                );
                              },
                            ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  String mapStatusToSimplifiedStatus(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
      case 'approved':
        return 'Negotiating';
      case 'booked':
      case 'in_progress':
        return 'In-Progress';
      case 'finished':
      case 'completed':
        return 'Completed';
      case 'rejected':
      case 'canceled':
        return 'Cancelled'; // Optional for canceled/rejected
      default:
        return 'Unknown'; // Fallback case
    }
  }
}
