enum OrderType {
  general,
  transportation,
}

enum OrderStatus {
  draft,
  providerApproved,
  booked,
  driverArrived,
  inProgress,
  driverArrivedDest,
  customerApproved,
  completed,
}

const Map<OrderType, List<OrderStatus>> orderStepsFlow = {
  OrderType.general: [
    OrderStatus.draft,
    OrderStatus.providerApproved,
    OrderStatus.booked,
    OrderStatus.inProgress,
    OrderStatus.customerApproved,
    OrderStatus.completed,
  ],
  OrderType.transportation: [
    OrderStatus.draft,
    OrderStatus.providerApproved,
    OrderStatus.booked,
    OrderStatus.driverArrived,
    OrderStatus.inProgress,
    OrderStatus.driverArrivedDest,
    OrderStatus.customerApproved,
    OrderStatus.completed,
  ],
};

int getCurrentStepIndex({
  required OrderType type,
  required OrderStatus status,
}) {
  final steps = orderStepsFlow[type];
  if (steps == null) return 0;

  final index = steps.indexOf(status);
  if (index == -1) return 0;

  return index;
}

OrderStatus? getNextStatus({
  required OrderType type,
  required OrderStatus currentStatus,
}) {
  final steps = orderStepsFlow[type];
  if (steps == null) return null;

  final currentIndex = steps.indexOf(currentStatus);
  if (currentIndex == -1 || currentIndex >= steps.length - 1) return null;

  return steps[currentIndex + 1];
}

bool canCustomerApprove(OrderStatus status) {
  return status == OrderStatus.inProgress || status == OrderStatus.driverArrivedDest;
}

bool isOrderCompleted(OrderStatus status) {
  return status == OrderStatus.completed;
}

bool isTransportationStep(OrderStatus status) {
  return status == OrderStatus.driverArrived ||
      status == OrderStatus.driverArrivedDest;
}

OrderStatus statusFromString(String status) {
  switch (status.toLowerCase()) {
    case 'draft':
      return OrderStatus.draft;
    case 'seller_approved':
    case 'approved':
    case 'provider_approved':
      return OrderStatus.providerApproved;
    case 'client_paid':
    case 'booked':
      return OrderStatus.booked;
    case 'seller_on_the_way':
    case 'driver_arrived':
      return OrderStatus.driverArrived;
    case 'seller_on_spot':
    case 'in_progress':
      return OrderStatus.inProgress;
    case 'driver_arrived_dest':
      return OrderStatus.driverArrivedDest;
    case 'service_completed':
    case 'finished_service':
    case 'customer_approved':
      return OrderStatus.customerApproved;
    case 'finished':
    case 'completed':
      return OrderStatus.completed;
    default:
      return OrderStatus.draft;
  }
}