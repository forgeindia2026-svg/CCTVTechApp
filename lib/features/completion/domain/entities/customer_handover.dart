enum HandoverStatus {
  completed,
  pending,
  customerAbsent,
}

class CustomerHandoverInfo {
  final HandoverStatus status;
  final String customerRemarks;

  const CustomerHandoverInfo({
    this.status = HandoverStatus.completed,
    this.customerRemarks = '',
  });

  CustomerHandoverInfo copyWith({
    HandoverStatus? status,
    String? customerRemarks,
  }) {
    return CustomerHandoverInfo(
      status: status ?? this.status,
      customerRemarks: customerRemarks ?? this.customerRemarks,
    );
  }
}
