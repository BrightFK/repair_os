import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('New Job',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Row(children: [
                        Expanded(
                            child: TextFormField(
                                controller: _name,
                                decoration: const InputDecoration(
                                    labelText: 'Customer name'),
                                validator: _req)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: TextFormField(
                                controller: _phone,
                                decoration:
                                    const InputDecoration(labelText: 'Phone'),
                                validator: _req)),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: TextFormField(
                                controller: _device,
                                decoration: const InputDecoration(
                                    labelText: 'Device (brand + model)'),
                                validator: _req)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: TextFormField(
                                controller: _imei,
                                decoration: const InputDecoration(
                                    labelText: 'IMEI / serial'),
                                validator: _req)),
                      ]),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: _fault,
                          decoration: const InputDecoration(
                              labelText: 'Reported fault'),
                          validator: _req),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: _condition,
                          decoration: const InputDecoration(
                              labelText: 'Condition on receipt'),
                          validator: _req),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: _accessories,
                          decoration: const InputDecoration(
                              labelText: 'Accessories received'),
                          validator: _req),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: TextFormField(
                                controller: _pin,
                                decoration: const InputDecoration(
                                    labelText: 'Phone PIN (for testing)'),
                                validator: _req)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: TextFormField(
                                controller: _estimate,
                                decoration: const InputDecoration(
                                    labelText: 'Estimated price (\u20A6)'),
                                keyboardType: TextInputType.number)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: TextFormField(
                                controller: _deposit,
                                decoration: const InputDecoration(
                                    labelText: 'Deposit (\u20A6)'),
                                keyboardType: TextInputType.number)),
                      ]),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _tech,
                        decoration: const InputDecoration(
                            labelText: 'Assign to technician'),
                        items: store.staff
                            .where((s) => s.role == 'technician')
                            .map((s) => DropdownMenuItem(
                                value: s.id, child: Text(s.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _tech = v ?? 'TECH-1'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      await store.addJob(
                        customerName: _name.text.trim(),
                        customerPhone: _phone.text.trim(),
                        device: _device.text.trim(),
                        imei: _imei.text.trim(),
                        fault: _fault.text.trim(),
                        condition: _condition.text.trim(),
                        accessories: _accessories.text.trim(),
                        pin: _pin.text.trim(),
                        estimatedPrice: int.tryParse(_estimate.text) ?? 0,
                        deposit: int.tryParse(_deposit.text) ?? 0,
                        assignedTo: _tech,
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Create Job'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;
}
