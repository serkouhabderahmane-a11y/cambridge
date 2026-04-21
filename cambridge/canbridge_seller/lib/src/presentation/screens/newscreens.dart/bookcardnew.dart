import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/tracking.dart';
import 'package:flutter/material.dart';

class BookingCardData {
  final OrderModel order;

  BookingCardData({
    required this.order,
  });
}

class BookingCardWidget extends StatefulWidget {
  final BookingCardData data;

  const BookingCardWidget({super.key, required this.data});

  @override
  State<BookingCardWidget> createState() => _BookingCardWidgetState();
}

class _BookingCardWidgetState extends State<BookingCardWidget> {
  late BookingCardData data;
  bool _isExpanded = false;
  
String _calculateTotalPrice() {
  double total = 0.0;

  for (final service in data.order.services) {
    double serviceTotal = 0.0;
    final category = service.categoryName.toLowerCase();

    final basePrice = double.tryParse(service.price) ?? 0.0;

    // 1️⃣ Accommodation / Rental → already final
    if (category.contains("accommodation") || category.contains("rental")) {
      serviceTotal = basePrice;
    }

    // 2️⃣ Airport / Ride → backend already calculated total
    else if (category.contains("airport") || category.contains("ride")) {
      serviceTotal = basePrice;
      // pricePerKm is DISPLAY ONLY
    }

    // 3️⃣ Visa / Paper / Document → base + selected options
    else if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      serviceTotal = basePrice;

      if (service.serviceOptions is Map) {
        for (final option in (service.serviceOptions as Map).values) {
          if (option is Map && option['selected']?.toString() == "1") {
            final optionPrice =
                double.tryParse(option['price']?.toString() ?? '');
            if (optionPrice != null) {
              serviceTotal += optionPrice;
            }
          }
        }
      }
    }

    // 4️⃣ Other
    else {
      serviceTotal = basePrice;
    }

    total += serviceTotal;
  }

  // Format
  total = (total * 100).round() / 100;
  return total % 1 == 0
      ? total.toInt().toString()
      : total.toStringAsFixed(2);
}
  @override
  void initState() {
    super.initState();
    data = widget.data; // Assign once
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: Row(
                children: [
                  ClipOval(
                    child: Image.network(
                      (data.order.customer.profilePicture?.isNotEmpty ?? false)
                          ? data.order.customer.profilePicture!
                          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(data.order.customer.fullName ?? 'User')}&background=random&color=fff&size=128',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.order.customer.fullName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        RatingStars(
                          rating: 5,
                        ),
                      ],
                    ),
                  )
                ],
              )),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: data.order.services.map((service) {
                  return ServiceItemWidget(
                    service: service,
                    orderId: data.order.id,
                    fetchOrderDetails: () {},
                  );
                }).toList(),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Total package price is: ",
                          style: TextStyle(fontWeight: FontWeight.normal),
                        ),
                        TextSpan(
                          text: "${_calculateTotalPrice()} C\$",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 16, right: 16),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              OrderDetailsPage(id: data.order.id.toString()),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(36),
                      backgroundColor: ColorConstants().primaryColor,
                      elevation: 3, // Slight shadow for depth
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            12), // Less rounded than Contact button
                      ),
                    ),
                    child: const Text(
                      "Track your order now",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    print("status+" + service.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  getIconForService(service.categoryName),
                  width: 28,
                  height: 28,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorConstants().primaryColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    formatStatus(service.status),
                    style: TextStyle(color: ColorConstants().primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service-specific content
            _buildServiceDetails(service),

            /*   // Shared widget
            AddOnsConfirmationWidget(
              addOns: service.description,
              onViewMore: () => print('View more for ${service.title}'),
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OrderDetailsPage(id: data.order.id.toString()),
                  ),
                );
              },
            ),*/
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCommonServiceInfo(service),
        if (service.pickup != null) _buildPickupInfo(service),
        if (service.dropoff != null) _buildDropoffInfo(service),
        if (service.passengersCount != null) _buildPassengersInfo(service),
        if (service.pricePerKm != null) _buildPricePerKmInfo(service),
        if (service.serviceOptions != null) _buildPaperServiceOptions(service),
        if (service.guestsCount != null) _buildAccommodationInfo(service),
        if (service.roomPictures.isNotEmpty)
          _buildImageList("Room Pictures", service.roomPictures),
        if (service.carPictures.isNotEmpty)
          _buildImageList("Car Pictures", service.carPictures),
        if (service.carRegistrations.isNotEmpty)
          _buildImageList("Car Registration", service.carRegistrations),
      ],
    );
  }

  Widget _buildCommonServiceInfo(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow(Icons.calendar_today,
            "Start Date: ${_formatDate(service.startDate?.date)}"),
        if (service.endDate?.date != null)
          _infoRow(
              Icons.event, "End Date: ${_formatDate(service.endDate?.date)}"),
        _infoRow(Icons.attach_money, "Price: ${service.price} C\$"),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPickupInfo(ServiceModel service) {
    return _infoRow(
      Icons.location_on,
      "Pickup: ${service.pickup?.address ?? 'N/A'}",
    );
  }

  Widget _buildDropoffInfo(ServiceModel service) {
    return _infoRow(
      Icons.flag,
      "Dropoff: ${service.dropoff?.address ?? 'N/A'}",
    );
  }

  Widget _buildPassengersInfo(ServiceModel service) {
    return _infoRow(
      Icons.people,
      "Passengers: ${service.passengersCount}",
    );
  }

  Widget _buildPricePerKmInfo(ServiceModel service) {
    return _infoRow(
      Icons.speed,
      "Price per km: ${service.pricePerKm} C\$",
    );
  }

  Widget _buildPaperServiceOptions(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          "Services:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...service.serviceOptions!.entries
            .where((entry) => entry.value['selected'] == "1")
            .map((entry) {
          final data = entry.value;
          return _infoRow(
            Icons.check_circle,
            "${ entry.key
      .replaceAll('_', ' ')
      .replaceAll('sim', 'sin')
      .replaceFirstMapped(
        RegExp(r'^.'),
        (match) => match.group(0)!.toUpperCase(),
      )} - ${data['price']} C\$",
          );
        }),
      ],
    );
  }

  Widget _buildAccommodationInfo(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow(Icons.people, "Guests: ${service.guestsCount}"),
        if (service.servicePricePerNight != null)
          _infoRow(Icons.nightlight,
              "Price / night: ${service.servicePricePerNight} C\$"),
      ],
    );
  }

  Widget _buildImageList(String title, List<String> images) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  images[index],
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ArrivalDetailsWidget extends StatelessWidget {
  final String dateTime;
  final String airportName;
  final String destination;

  const ArrivalDetailsWidget({
    super.key,
    required this.dateTime,
    required this.airportName,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontWeight: FontWeight.bold);
    var valueStyle = TextStyle(
      fontSize: 15,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date & Time of Arrival
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(dateTime, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Airport of Arrival (Updated to match the first widget structure)
        Row(
          children: [
            Icon(Icons.location_on,
                size: 18, color: ColorConstants().primaryColor),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Airport of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(airportName, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // City of Destination (Updated to match the first widget structure)
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('City of destination', style: labelStyle),
                const SizedBox(height: 4),
                Text(destination, style: valueStyle),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class AddOnsConfirmationWidget extends StatelessWidget {
  final String addOns;
  final VoidCallback onViewMore;
  final VoidCallback onConfirm;

  const AddOnsConfirmationWidget({
    super.key,
    required this.addOns,
    required this.onViewMore,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add-ons label with icon
          /* const Row(
            children: [
              /*Icon(Icons.add, color: Colors.grey),
              SizedBox(width: 6),*/
              Text(
                'Add-ons',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Add-ons content
          Text(addOns),

          const SizedBox(height: 16),
*/
          // View More + Confirm in a row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /*  GestureDetector(
                onTap: onViewMore,
                child: Text(
                  'View more',
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),*/
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.check_circle_outline, size: 20),
                label: const Text('Progress details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants().primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class ServiceItemWidget extends StatefulWidget {
  final ServiceModel service;
  final int orderId;
  final VoidCallback fetchOrderDetails;

  const ServiceItemWidget({
    Key? key,
    required this.service,
    required this.orderId,
    required this.fetchOrderDetails,
  }) : super(key: key);

  @override
  State<ServiceItemWidget> createState() => _ServiceItemWidgetState();
}

class _ServiceItemWidgetState extends State<ServiceItemWidget>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  // ───────────────────────── STATUS HELPERS ─────────────────────────

  String _normalizeStatus(String status) =>
      status.trim().toLowerCase();

  String _shortStatus(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return 'Pending';
      case 'seller_approved':
      case 'provider_approved':
        return 'Approved';
      case 'client_paid':
      case 'booked':
        return 'Booked';
      case 'seller_on_the_way':
        return 'On the way';
      case 'seller_on_spot':
        return 'On site';
      case 'service_completed':
        return 'Finished';
      case 'finished':
      case 'completed':
        return 'Completed';
      default:
        return 'In progress';
    }
  }

  String _statusNote(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return 'Waiting for provider approval.';
      case 'seller_approved':
      case 'provider_approved':
        return 'Approved by provider. Waiting for client payment.';
      case 'client_paid':
      case 'booked':
        return 'Payment confirmed. Service is booked.';
      case 'seller_on_the_way':
        return 'Provider is on the way.';
      case 'seller_on_spot':
        return 'Provider has arrived at the location.';
      case 'service_completed':
        return 'Service completed. Waiting for final confirmation.';
      case 'finished':
      case 'completed':
        return 'Order fully completed.';
      default:
        return '';
    }
  }

  Color _statusColor(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return Colors.orange;
      case 'seller_approved':
        return Colors.blue;
      case 'client_paid':
        return Colors.green;
      case 'finished':
      case 'completed':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _shortStatus(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ───────────────────────── BUILD ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            /// HEADER
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Image.asset(
                    getIconForService(service.categoryName),
                    width: 28,
                    height: 28,
                    color: ColorConstants().primaryColor,
                  ),
                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
              getDisplayName(        service.title),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _statusChip(service.status),
                  const SizedBox(width: 6),

                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),

            /// STATUS NOTE
            if (_statusNote(service.status).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _statusNote(service.status),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ),

            /// COLLAPSIBLE CONTENT
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: _expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        _buildServiceDetails(service),
                        const SizedBox(height: 12),  AddOnsConfirmationWidget(
                      addOns: service.description ?? '',
                      onViewMore: () {},
                      onConfirm: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderTrackingPage(
                              id: widget.orderId,
                              service: service,
                              onAction: widget.fetchOrderDetails,
                              rebuild: widget.fetchOrderDetails,
                            ),
                          ),
                        );
                      },
                    ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── DETAILS ─────────────────────────

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(Icons.calendar_today, "Date",
                _formatDate(service.startDate!.date)),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(Icons.people, "Passengers",
              service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? "${service.pricePerKm} C\$" : null),
          _rowIfValid(Icons.attach_money, "Base Price", "${service.price} C\$"),
        ],
      );
    }

    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(Icons.calendar_today, "Start Date",
                _formatDate(service.startDate!.date)),
          if (service.endDate?.date != null)
            _rowIfValid(Icons.event, "End Date",
                _formatDate(service.endDate!.date)),
          _rowIfValid(Icons.location_on, "Location",
              service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.serviceOptions != null)
            ...service.serviceOptions!.entries.map(
              (entry) => _rowIfValid(
                Icons.check_circle,
           entry.key
      .replaceAll('_', ' ')
      .replaceAll('sim', 'sin')
      .replaceFirstMapped(
        RegExp(r'^.'),
        (match) => match.group(0)!.toUpperCase(),
      ),
                "${entry.value['price']} C\$",
              ),
            ),
        ],
      );
    }

    if (category.contains("accommodation") || category.contains("rental")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowIfValid(Icons.category, "Category", getDisplayName(service.categoryName)),
          _rowIfValid(Icons.people, "Guests",
              service.guestsCount?.toString()),
          _rowIfValid(Icons.nightlight, "Price / Night",
              service.servicePricePerNight != null
                  ? "${service.servicePricePerNight} C\$"
                  : null),
          if (service.startDate?.date != null)
            _rowIfValid(Icons.calendar_today, "From",
                _formatDate(service.startDate!.date)),
          if (service.endDate?.date != null)
            _rowIfValid(Icons.event, "To",
                _formatDate(service.endDate!.date)),
          _rowIfValid(
              Icons.attach_money, "Total Price", "${service.price} C\$"),
        ],
      );
    }
if (category.contains("other") || category.contains("rental")){  return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
        _rowIfValid(Icons.description, "Description", service.description),
      ],
    );}
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  // ───────────────────────── HELPERS ─────────────────────────

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.attach_money,
                size: 16, color: Colors.green.shade700),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
