enum JobStatus {
  received,
  diagnosing,
  waitingApproval,
  repairing,
  waitingPart,
  ready,
  collected,
}

extension JobStatusX on JobStatus {
  String get label {
    switch (this) {
      case JobStatus.received:
        return 'Received';
      case JobStatus.diagnosing:
        return 'Diagnosing';
      case JobStatus.waitingApproval:
        return 'Waiting Approval';
      case JobStatus.repairing:
        return 'Repairing';
      case JobStatus.waitingPart:
        return 'Waiting Part';
      case JobStatus.ready:
        return 'Ready';
      case JobStatus.collected:
        return 'Collected';
    }
  }

  JobStatus? get next {
    switch (this) {
      case JobStatus.received:
        return JobStatus.diagnosing;
      case JobStatus.diagnosing:
        return JobStatus.waitingApproval;
      case JobStatus.waitingApproval:
        return JobStatus.repairing;
      case JobStatus.repairing:
        return JobStatus.ready;
      case JobStatus.waitingPart:
        return JobStatus.repairing;
      case JobStatus.ready:
        return JobStatus.collected;
      case JobStatus.collected:
        return null;
    }
  }
}

class Customer {
  final String id;
  final String name;
  final String phone;
  const Customer({required this.id, required this.name, required this.phone});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
      };

  static Customer fromJson(Map<String, dynamic> j) => Customer(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
      );
}

class StaffUser {
  final String id;
  final String name;
  final String role; // 'owner' | 'front_desk' | 'technician'
  const StaffUser({required this.id, required this.name, required this.role});
}

class Job {
  final String id;
  final String customerId;
  final String device;
  final String imei;
  final String fault;
  final String condition;
  final String accessories;
  final String pin;
  final int estimatedPrice;
  final int finalPrice;
  final int deposit;
  final JobStatus status;
  final String assignedTo;
  final String? partName;
  final DateTime createdAt;
  final String notes;

  const Job({
    required this.id,
    required this.customerId,
    required this.device,
    required this.imei,
    required this.fault,
    required this.condition,
    required this.accessories,
    required this.pin,
    required this.estimatedPrice,
    required this.finalPrice,
    required this.deposit,
    required this.status,
    required this.assignedTo,
    required this.partName,
    required this.createdAt,
    required this.notes,
  });

  int get balance => finalPrice - deposit;

  static const _unsetPart = Object();

  Job copyWith({
    JobStatus? status,
    int? finalPrice,
    int? deposit,
    String? assignedTo,
    Object? partName = _unsetPart,
    String? notes,
  }) {
    return Job(
      id: id,
      customerId: customerId,
      device: device,
      imei: imei,
      fault: fault,
      condition: condition,
      accessories: accessories,
      pin: pin,
      estimatedPrice: estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      deposit: deposit ?? this.deposit,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      partName:
          identical(partName, _unsetPart) ? this.partName : partName as String?,
      createdAt: createdAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'device': device,
        'imei': imei,
        'fault': fault,
        'condition': condition,
        'accessories': accessories,
        'pin': pin,
        'estimatedPrice': estimatedPrice,
        'finalPrice': finalPrice,
        'deposit': deposit,
        'status': status.name,
        'assignedTo': assignedTo,
        'partName': partName,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  static Job fromJson(Map<String, dynamic> j) => Job(
        id: j['id'] as String,
        customerId: j['customerId'] as String,
        device: j['device'] as String,
        imei: j['imei'] as String,
        fault: j['fault'] as String,
        condition: j['condition'] as String,
        accessories: j['accessories'] as String,
        pin: j['pin'] as String,
        estimatedPrice: j['estimatedPrice'] as int,
        finalPrice: j['finalPrice'] as int,
        deposit: j['deposit'] as int,
        status: JobStatus.values.firstWhere((e) => e.name == j['status']),
        assignedTo: j['assignedTo'] as String,
        partName: j['partName'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        notes: j['notes'] as String,
      );
}

class Payment {
  final String id;
  final String jobId;
  final int amount;
  final String method; // cash | transfer | pos
  final DateTime paidAt;
  const Payment({
    required this.id,
    required this.jobId,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'jobId': jobId,
        'amount': amount,
        'method': method,
        'paidAt': paidAt.toIso8601String(),
      };

  static Payment fromJson(Map<String, dynamic> j) => Payment(
        id: j['id'] as String,
        jobId: j['jobId'] as String,
        amount: j['amount'] as int,
        method: j['method'] as String,
        paidAt: DateTime.parse(j['paidAt'] as String),
      );
}

