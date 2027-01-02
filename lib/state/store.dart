import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';
import '../data/seed.dart';
import 'role.dart';

class AppStore extends ChangeNotifier {
  static const _jobsKey = 'repair_os_jobs_v1';
  static const _paymentsKey = 'repair_os_payments_v1';
  static const _customersKey = 'repair_os_customers_v1';

  AppRole role = AppRole.owner;
  String currentTech = 'TECH-1';

  List<Job> jobs = [];
  List<Payment> payments = [];
  bool loaded = false;

  List<Customer> customers = List<Customer>.from(seedCustomers);
  List<StaffUser> staff = List<StaffUser>.from(seedStaff);

  String _normalizePhone(String phone) {
    var value = phone.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (value.startsWith('+234')) {
      value = '0${value.substring(4)}';
    }
    return value;
  }

  String _nextId(String prefix, Iterable<String> ids) {
    var highest = 0;
    for (final id in ids) {
      final number = int.tryParse(id.split('-').last) ?? 0;
      if (number > highest) highest = number;
    }
    return '$prefix-${(highest + 1).toString().padLeft(3, '0')}';
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jobsRaw = prefs.getString(_jobsKey);
      final payRaw = prefs.getString(_paymentsKey);
      final customersRaw = prefs.getString(_customersKey);

      if (jobsRaw == null || payRaw == null) {
        jobs = List<Job>.from(seedJobs);
        payments = List<Payment>.from(seedPayments);
        customers = List<Customer>.from(seedCustomers);
        await _save();
      } else {
        jobs = (jsonDecode(jobsRaw) as List)
            .map((e) => Job.fromJson(e as Map<String, dynamic>))
            .toList();
        payments = (jsonDecode(payRaw) as List)
            .map((e) => Payment.fromJson(e as Map<String, dynamic>))
            .toList();
        if (customersRaw == null) {
          customers = List<Customer>.from(seedCustomers);
          await _save();
        } else {
          customers = (jsonDecode(customersRaw) as List)
              .map((e) => Customer.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      jobs = List<Job>.from(seedJobs);
      payments = List<Payment>.from(seedPayments);
      customers = List<Customer>.from(seedCustomers);
      try {
        await _save();
      } catch (_) {
        loaded = true;
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _jobsKey, jsonEncode(jobs.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _paymentsKey, jsonEncode(payments.map((e) => e.toJson()).toList()));
    await prefs.setString(_customersKey,
        jsonEncode(customers.map((e) => e.toJson()).toList()));
  }

  Future<void> resetDemo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_jobsKey);
    await prefs.remove(_paymentsKey);
    await prefs.remove(_customersKey);
    jobs = List<Job>.from(seedJobs);
    payments = List<Payment>.from(seedPayments);
    customers = List<Customer>.from(seedCustomers);
    await _save();
    notifyListeners();
  }

  void setRole(AppRole r) {
    role = r;
    notifyListeners();
  }

  void setTech(String techId) {
    currentTech = techId;
    notifyListeners();
  }

  Customer? customerOf(String id) {
    try {
      return customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  StaffUser? techOf(String id) {
    try {
      return staff.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  bool get canSeeMoney => role == AppRole.owner || role == AppRole.frontDesk;

  List<Job> get visibleJobs {
    if (role == AppRole.technician) {
      return jobs.where((j) => j.assignedTo == currentTech).toList();
    }
    return jobs;
  }

  Future<void> advanceStatus(String jobId) async {
    final idx = jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) return;
    final next = jobs[idx].status.next;
    if (next == null) return;
    await setStatus(jobId, next);
  }

  Future<void> setStatus(String jobId, JobStatus status) async {
    final idx = jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) return;
    jobs[idx] = jobs[idx].copyWith(status: status);
    await _save();
    notifyListeners();
  }

  Future<void> updateJobDetails(
    String jobId, {
    required int finalPrice,
    required String? partName,
    required String notes,
  }) async {
    final idx = jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) return;
    final job = jobs[idx];
    final safeFinal = finalPrice < job.deposit ? job.deposit : finalPrice;
    jobs[idx] = job.copyWith(
      finalPrice: safeFinal,
      partName: partName,
      notes: notes,
    );
    await _save();
    notifyListeners();
  }

  Future<void> markPaid(String jobId, int amount, String method) async {
    final idx = jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) return;
    final job = jobs[idx];
    final newDeposit = job.deposit + amount;
    jobs[idx] = job.copyWith(deposit: newDeposit > job.finalPrice ? job.finalPrice : newDeposit);
    payments.add(Payment(
      id: _nextId('PAY', payments.map((p) => p.id)),
      jobId: jobId,
      amount: amount,
      method: method,
      paidAt: DateTime.now(),
    ));
    await _save();
    notifyListeners();
  }

  Future<void> addJob({
    required String customerName,
    required String customerPhone,
    required String device,
    required String imei,
    required String fault,
    required String condition,
    required String accessories,
    required String pin,
    required int estimatedPrice,
    required int deposit,
    required String assignedTo,
    String depositMethod = 'cash',
  }) async {
    // Reuse customer if phone matches, else create new
    final normalizedPhone = _normalizePhone(customerPhone);
    Customer? customer;
    try {
      customer = customers
          .firstWhere((c) => _normalizePhone(c.phone) == normalizedPhone);
    } catch (_) {
      customer = null;
    }
    if (customer == null) {
      final newId = _nextId('C', [
        ...customers.map((c) => c.id),
        ...jobs.map((j) => j.customerId),
      ]);
      customer =
          Customer(id: newId, name: customerName, phone: normalizedPhone);
      customers = [...customers, customer];
    }

    final newJobId = _nextId('JOB', jobs.map((j) => j.id));
    jobs.add(Job(
      id: newJobId,
      customerId: customer.id,
      device: device,
      imei: imei,
      fault: fault,
      condition: condition,
      accessories: accessories,
      pin: pin,
      estimatedPrice: estimatedPrice,
      finalPrice: estimatedPrice,
      deposit: deposit,
      status: JobStatus.received,
      assignedTo: assignedTo,
      partName: null,
      createdAt: DateTime.now(),
      notes: '',
    ));
    if (deposit > 0) {
      payments.add(Payment(
        id: _nextId('PAY', payments.map((p) => p.id)),
        jobId: newJobId,
        amount: deposit,
        method: depositMethod,
        paidAt: DateTime.now(),
      ));
    }
    await _save();
    notifyListeners();
  }

  int get incomeToday {
    final now = DateTime.now();
    return payments
        .where((p) => p.paidAt.year == now.year && p.paidAt.month == now.month && p.paidAt.day == now.day)
        .fold(0, (a, b) => a + b.amount);
  }

  int get incomeTotal => payments.fold(0, (a, b) => a + b.amount);

  int get countReady => jobs.where((j) => j.status == JobStatus.ready).length;
  int get countWaitingApproval => jobs.where((j) => j.status == JobStatus.waitingApproval).length;
  int get countWaitingPart => jobs.where((j) => j.status == JobStatus.waitingPart).length;
}

