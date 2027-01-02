import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import '../state/store.dart';
import '../theme.dart';

class JobFormDialog extends StatefulWidget {
  const JobFormDialog({super.key});

  @override
  State<JobFormDialog> createState() => _JobFormDialogState();
}

class _JobFormDialogState extends State<JobFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _device = TextEditingController();
  final _imei = TextEditingController();
  final _fault = TextEditingController();
  final _condition = TextEditingController();
  final _accessories = TextEditingController();
  final _pin = TextEditingController();
  final _estimate = TextEditingController(text: '15000');
  final _deposit = TextEditingController(text: '0');
  String _tech = 'TECH-1';
  String _depositMethod = 'cash';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _device.dispose();
    _imei.dispose();
    _fault.dispose();
    _condition.dispose();
    _accessories.dispose();
    _pin.dispose();
    _estimate.dispose();
    _deposit.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, IconData icon, [String? hint]) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: _decoration(label, icon, hint),
    );
  }

  Widget _section(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(Widget a, Widget b, bool narrow) {
    if (narrow) {
      return Column(children: [a, const SizedBox(height: 12), b]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    );
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _phoneValidator(String? v) {
    final value = (v ?? '').replaceAll(' ', '');
    if (value.isEmpty) return 'Required';
    final ok = RegExp(r'^(\+234|0)[789][01]\d{8}$').hasMatch(value);
    return ok ? null : 'Enter a valid Nigerian phone number';
  }

  String? _imeiValidator(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null;
    return value.length < 6 ? 'Check IMEI / serial' : null;
  }

  String? _pinValidator(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null;
    return value.length < 4 ? 'PIN is too short' : null;
  }

  String? _estimateValidator(String? v) {
    final value = int.tryParse((v ?? '').trim()) ?? 0;
    return value <= 0 ? 'Enter estimate above 0' : null;
  }

  String? _depositValidator(String? v) {
    final deposit = int.tryParse((v ?? '').trim()) ?? 0;
    final estimate = int.tryParse(_estimate.text.trim()) ?? 0;
    if (deposit < 0) return 'Deposit cannot be negative';
    if (estimate > 0 && deposit > estimate) {
      return 'Deposit cannot exceed estimate';
    }
    return null;
  }

  Future<void> _submit(AppStore store, String techId) async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await store.addJob(
        customerName: _name.text.trim(),
        customerPhone: _phone.text.trim(),
        device: _device.text.trim(),
        imei: _imei.text.trim().isEmpty ? 'Not recorded' : _imei.text.trim(),
        fault: _fault.text.trim(),
        condition: _condition.text.trim(),
        accessories: _accessories.text.trim().isEmpty
            ? 'None'
            : _accessories.text.trim(),
        pin: _pin.text.trim().isEmpty ? 'Not set' : _pin.text.trim(),
        estimatedPrice: int.tryParse(_estimate.text.trim()) ?? 0,
        deposit: int.tryParse(_deposit.text.trim()) ?? 0,
        assignedTo: techId,
        depositMethod: _depositMethod,
      );
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.flat,
        title: const Text('Job created'),
        autoCloseDuration: const Duration(seconds: 3),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.flat,
        title: const Text('Could not create job'),
        autoCloseDuration: const Duration(seconds: 3),
      );
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final techs = store.staff.where((s) => s.role == 'technician').toList();
    final effectiveTech =
        techs.any((s) => s.id == _tech) ? _tech : techs.first.id;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 760),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 540;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 14, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(LucideIcons.clipboardList,
                            size: 20, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('New Job',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary)),
                            SizedBox(height: 2),
                            Text('Create a repair intake',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed:
                            _saving ? null : () => Navigator.pop(context),
                        icon: const Icon(LucideIcons.x, size: 20),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _section(LucideIcons.user, 'Customer',
                              'Who owns the device'),
                          _pair(
                            _field(_name, 'Customer name', LucideIcons.user,
                                validator: _req),
                            _field(_phone, 'Phone', LucideIcons.phone,
                                hint: '0803 000 0000',
                                validator: _phoneValidator,
                                keyboardType: TextInputType.phone),
                            narrow,
                          ),
                          const SizedBox(height: 18),
                          _section(LucideIcons.smartphone, 'Device',
                              'Phone received at the counter'),
                          _pair(
                            _field(_device, 'Device (brand + model)',
                                LucideIcons.smartphone,
                                validator: _req),
                            _field(_imei, 'IMEI / serial (optional)',
                                LucideIcons.hash,
                                validator: _imeiValidator),
                            narrow,
                          ),
                          const SizedBox(height: 18),
                          _section(LucideIcons.wrench, 'Repair details',
                              'Fault and condition on receipt'),
                          _field(_fault, 'Reported fault', LucideIcons.wrench,
                              hint: 'Screen blank, not charging...',
                              validator: _req,
                              maxLines: 2),
                          const SizedBox(height: 12),
                          _field(_condition, 'Condition on receipt',
                              LucideIcons.clipboardCheck,
                              hint: 'Screen cracked, battery weak...',
                              validator: _req),
                          const SizedBox(height: 12),
                          _pair(
                            _field(_accessories, 'Accessories received',
                                LucideIcons.package,
                                hint: 'Charger, case, SIM tray...'),
                            _field(
                                _pin, 'Phone PIN (optional)', LucideIcons.lock,
                                hint: 'For testing after repair',
                                validator: _pinValidator),
                            narrow,
                          ),
                          const SizedBox(height: 18),
                          _section(LucideIcons.wallet, 'Money and assignment',
                              'Estimate, deposit, and technician'),
                          _pair(
                            _field(_estimate, 'Estimated price (\u20A6)',
                                LucideIcons.banknote,
                                validator: _estimateValidator,
                                keyboardType: TextInputType.number,
                                formatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ]),
                            _field(_deposit, 'Deposit (\u20A6)',
                                LucideIcons.wallet,
                                validator: _depositValidator,
                                keyboardType: TextInputType.number,
                                formatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ]),
                            narrow,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _depositMethod,
                            isExpanded: true,
                            icon: const Icon(LucideIcons.chevronDown,
                                size: 18, color: AppColors.textSecondary),
                            dropdownColor: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                            decoration: _decoration(
                                'Deposit method', LucideIcons.wallet),
                            items: const [
                              DropdownMenuItem(
                                  value: 'cash', child: Text('Cash')),
                              DropdownMenuItem(
                                  value: 'transfer', child: Text('Transfer')),
                              DropdownMenuItem(
                                  value: 'pos', child: Text('POS')),
                            ],
                            onChanged: (v) => setState(
                                () => _depositMethod = v ?? 'cash'),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: effectiveTech,
                            isExpanded: true,
                            icon: const Icon(LucideIcons.chevronDown,
                                size: 18, color: AppColors.textSecondary),
                            dropdownColor: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                            decoration: _decoration(
                                'Assign to technician', LucideIcons.userCheck),
                            items: techs
                                .map((s) => DropdownMenuItem(
                                    value: s.id, child: Text(s.name)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _tech = v ?? effectiveTech),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            _saving ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _saving
                            ? null
                            : () => _submit(store, effectiveTech),
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(LucideIcons.plus, size: 17),
                        label: Text(_saving ? 'Creating...' : 'Create Job'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ).animate().fadeIn(duration: 280.ms).slideY(
            begin: 0.04,
            end: 0,
            duration: 280.ms,
            curve: Curves.easeOut,
          ),
    );
  }
}
