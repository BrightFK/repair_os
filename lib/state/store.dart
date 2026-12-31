import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';
import '../data/seed.dart';
import 'role.dart';

class AppStore extends ChangeNotifier {
  static const _jobsKey = 'repair_os_jobs_v1';
  static const _paymentsKey = 'repair_os_payments_v1';

  AppRole role = AppRole.owner;
  String currentTech = 'TECH-1';

  List<Job> jobs = [];
  List<Payment> payments = [];
  bool loaded = false;

  List<Customer> customers = seedCustomers;
  List<StaffUser> staff = seedStaff;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jobsRaw = prefs.getString(_jobsKey);
    final payRaw = prefs.getString(_paymentsKey);

    if (jobsRaw == null || payRaw == null) {
      jobs = List<Job>.from(seedJobs);
      payments = List<Payment>.from(seedPayments);
      await _save();
    } else {
      jobs = (jsonDecode(jobsRaw) as List)
          .map((e) => Job.fromJson(e as Map<String, dynamic>))
          .toList();
      payments = (jsonDecode(payRaw) as List)
          .map((e) => Payment.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_jobsKey, jsonEncode(jobs.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _paymentsKey,
        jsonEncode(payments
            .map((e) => {
                  'id': e.id,
                  'jobId': e.jobId,
                  'amount': e.amount,
                  'method': e.method,
                  'paidAt': e.paidAt.toIso8601String(),
                })
            .toList()));
  }

  Future<void> resetDemo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_jobsKey);
    await prefs.remove(_paymentsKey);
    jobs = List<Job>.from(seedJobs);
    payments = List<Payment>.from(seedPayments);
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
    final job = jobs[idx];
    final next = job.status.next;
    if (next == null) return;
    jobs[idx] = job.copyWith(status: next);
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
      id: 'PAY-${(payments.length + 1).toString().padLeft(3, '0')}',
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
  }) async {
    // Reuse customer if phone matches, else create new
    Customer? customer;
    try {
      customer = customers.firstWhere((c) => c.phone == customerPhone);
    } catch (_) {
      customer = null;
    }
    if (customer == null) {
      final newId = 'C-${(customers.length + 1).toString().padLeft(3, '0')}';
      customer = Customer(id: newId, name: customerName, phone: customerPhone);
      customers = [...customers, customer];
    }

    final newJobId = 'JOB-${(jobs.length + 1).toString().padLeft(3, '0')}';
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
        id: 'PAY-${(payments.length + 1).toString().padLeft(3, '0')}',
        jobId: newJobId,
        amount: deposit,
        method: 'cash',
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

