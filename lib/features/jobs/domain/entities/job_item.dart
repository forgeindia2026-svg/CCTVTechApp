enum JobType {
  order,
  clientVisit,
  task,
  serviceRequest,
}

enum JobItemStatus {
  pending,
  assigned,
  inProgress,
  completed,
  cancelled,
}

enum JobPriorityLevel {
  low,
  medium,
  high,
  urgent,
}

class JobItem {
  final String id;
  final String code; // e.g. #SK-ORD-67930, #SK-VST-12345, #TSK-456, ORD-4352
  final String title;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String category; // e.g. "Product Order", "Client Visit", "AMC Service"
  final JobType jobType;
  final JobItemStatus status;
  final JobPriorityLevel priority;
  final String scheduledDate;
  final String scheduledTime;
  final double amount;
  final String? notes;
  final String? technicianName;
  final String acceptanceStatus; // 'PENDING', 'ACCEPTED', 'DECLINED'
  final bool adminApproved;

  const JobItem({
    required this.id,
    required this.code,
    required this.title,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.category,
    required this.jobType,
    required this.status,
    required this.priority,
    required this.scheduledDate,
    required this.scheduledTime,
    this.amount = 0.0,
    this.notes,
    this.technicianName,
    this.acceptanceStatus = 'PENDING',
    this.adminApproved = false,
  });

  factory JobItem.fromJson(Map<String, dynamic> json) {
    final code = json['jobCode']?.toString() ?? json['orderNumber']?.toString() ?? json['id']?.toString() ?? '';
    final title = json['title']?.toString() ?? json['serviceType']?.toString() ?? 'Job';
    final customer = json['customer'] is Map ? json['customer'] : <String, dynamic>{};

    final customerName = customer['name']?.toString() ??
        json['customerName']?.toString() ??
        json['clientName']?.toString() ??
        json['customer']?.toString() ??
        'Customer';

    final customerPhone = customer['phone']?.toString() ??
        json['customerPhone']?.toString() ??
        json['phone']?.toString() ??
        '';

    final customerAddress = customer['address']?.toString() ??
        customer['city']?.toString() ??
        json['shippingAddress']?.toString() ??
        json['location']?.toString() ??
        'Site Location';

    final category = json['category']?.toString() ?? json['serviceType']?.toString() ?? '';

    // Determine JobType from code or category or sType
    JobType type = JobType.order;
    final upperCode = code.toUpperCase();
    final lowerCat = category.toLowerCase();
    final lowerTitle = title.toLowerCase();

    if (upperCode.contains('SK-VST') || lowerCat.contains('visit') || lowerTitle.contains('visit')) {
      type = JobType.clientVisit;
    } else if (upperCode.contains('SK-SRV') ||
        upperCode.contains('ORD-') ||
        lowerCat.contains('amc') ||
        lowerCat.contains('service') ||
        lowerCat.contains('repair') ||
        lowerTitle.contains('amc') ||
        lowerTitle.contains('repair')) {
      type = JobType.serviceRequest;
    } else if (upperCode.contains('TSK-') ||
        lowerCat.contains('task') ||
        lowerCat.contains('internal_task') ||
        lowerTitle.contains('internal_task') ||
        json['assignedTo'] != null) {
      type = JobType.task;
    } else {
      type = JobType.order;
    }

    // Status mapping
    JobItemStatus itemStatus = JobItemStatus.pending;
    final rawStatus = (json['status'] ?? json['orderStatus'] ?? '').toString().toUpperCase();
    if (rawStatus == 'COMPLETED' ||
        rawStatus == 'APPROVED' ||
        rawStatus == 'RESOLVED' ||
        rawStatus == 'DELIVERED' ||
        rawStatus == 'WAITING_ADMIN_APPROVAL' ||
        rawStatus == 'UNDER_REVIEW') {
      itemStatus = JobItemStatus.completed;
    } else if (rawStatus == 'IN_PROGRESS' || rawStatus == 'IN PROGRESS') {
      itemStatus = JobItemStatus.inProgress;
    } else if (rawStatus == 'ASSIGNED' || rawStatus == 'PROCESSING' || rawStatus == 'ACCEPTED') {
      itemStatus = JobItemStatus.assigned;
    } else if (rawStatus == 'CANCELLED') {
      itemStatus = JobItemStatus.cancelled;
    }

    // Priority mapping
    JobPriorityLevel priorityLevel = JobPriorityLevel.medium;
    final rawPriority = (json['priority'] ?? '').toString().toUpperCase();
    if (rawPriority == 'URGENT') {
      priorityLevel = JobPriorityLevel.urgent;
    } else if (rawPriority == 'HIGH') {
      priorityLevel = JobPriorityLevel.high;
    } else if (rawPriority == 'LOW') {
      priorityLevel = JobPriorityLevel.low;
    }

    // Amount mapping
    double amountVal = 0.0;
    if (json['totalAmount'] != null) {
      amountVal = (json['totalAmount'] is num) ? (json['totalAmount'] as num).toDouble() : double.tryParse(json['totalAmount'].toString()) ?? 0.0;
    } else if (json['financials'] is Map && json['financials']['totalValue'] != null) {
      amountVal = (json['financials']['totalValue'] as num).toDouble();
    }

    // Parse acceptanceStatus and adminApproved
    final rawAcceptance = (json['acceptanceStatus'] ?? '').toString().toUpperCase();
    final acceptance = rawAcceptance.isNotEmpty
        ? rawAcceptance
        : ((itemStatus == JobItemStatus.inProgress || itemStatus == JobItemStatus.completed) ? 'ACCEPTED' : 'PENDING');
    
    // Strict Admin Approval: Must have explicit approval from Admin
    // (via financials.approvedAt, financials.approvedBy, or task approval)
    // NEVER simply DELIVERED or technician completion!
    final bool hasApprovedAt = (json['financials'] is Map &&
        json['financials']['approvedAt'] != null &&
        json['financials']['approvedAt'].toString().isNotEmpty);
    final bool hasApprovedBy = (json['financials'] is Map &&
        json['financials']['approvedBy'] != null &&
        json['financials']['approvedBy'].toString().isNotEmpty);
    final bool isTaskApproved = type == JobType.task && (rawStatus == 'APPROVED' || json['adminApproved'] == true);

    final bool isAdminAppr = hasApprovedAt || hasApprovedBy || isTaskApproved;

    return JobItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? code,
      code: code.startsWith('#') ? code : '#$code',
      title: title,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
      category: category.isNotEmpty ? category : 'General',
      jobType: type,
      status: itemStatus,
      priority: priorityLevel,
      scheduledDate: json['scheduledDate']?.toString() ?? json['date']?.toString() ?? 'Today',
      scheduledTime: json['scheduledTimeSlot']?.toString() ?? json['time']?.toString() ?? '09:00 AM',
      amount: amountVal,
      notes: json['customerQuery']?.toString() ?? json['description']?.toString() ?? json['adminNote']?.toString(),
      technicianName: json['assignedTechnicianName']?.toString() ?? json['employeeName']?.toString(),
      acceptanceStatus: acceptance,
      adminApproved: isAdminAppr,
    );
  }

  JobItem copyWith({
    String? id,
    String? code,
    String? title,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? category,
    JobType? jobType,
    JobItemStatus? status,
    JobPriorityLevel? priority,
    String? scheduledDate,
    String? scheduledTime,
    double? amount,
    String? notes,
    String? technicianName,
    String? acceptanceStatus,
    bool? adminApproved,
  }) {
    return JobItem(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      category: category ?? this.category,
      jobType: jobType ?? this.jobType,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      technicianName: technicianName ?? this.technicianName,
      acceptanceStatus: acceptanceStatus ?? this.acceptanceStatus,
      adminApproved: adminApproved ?? this.adminApproved,
    );
  }
}
