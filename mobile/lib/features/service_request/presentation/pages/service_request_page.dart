import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/service_request_entity.dart';
import '../cubit/service_request_cubit.dart';

class ServiceRequestPage extends StatefulWidget {
  const ServiceRequestPage({super.key});

  @override
  State<ServiceRequestPage> createState() => _ServiceRequestPageState();
}

class _ServiceRequestPageState extends State<ServiceRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _institutionCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _ticketLookupCtrl = TextEditingController();

  String _selectedType = 'permohonan_data';
  DateTime? _preferredDate;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _institutionCtrl.dispose();
    _subjectCtrl.dispose();
    _descriptionCtrl.dispose();
    _ticketLookupCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      helpText: 'Pilih Tanggal Audiensi',
    );
    if (picked != null) {
      setState(() => _preferredDate = picked);
    }
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final dateStr = _selectedType == 'audiensi' && _preferredDate != null
        ? DateFormat('yyyy-MM-dd').format(_preferredDate!)
        : null;

    context.read<ServiceRequestCubit>().submit(
          ServiceRequestInput(
            type: _selectedType,
            fullName: _fullNameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            institution: _institutionCtrl.text.trim(),
            subject: _subjectCtrl.text.trim(),
            description: _descriptionCtrl.text.trim(),
            preferredDate: dateStr,
          ),
        );
  }

  void _clearAndReset() {
    _formKey.currentState?.reset();
    _fullNameCtrl.clear();
    _emailCtrl.clear();
    _phoneCtrl.clear();
    _institutionCtrl.clear();
    _subjectCtrl.clear();
    _descriptionCtrl.clear();
    setState(() => _preferredDate = null);
    context.read<ServiceRequestCubit>().resetForm();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audiensi & Permohonan Data')),
      body: BlocConsumer<ServiceRequestCubit, ServiceRequestState>(
        listener: (context, state) {
          if (state.submitStatus == ServiceRequestStatus.failure &&
              state.submitError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.submitError!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _buildInfoCard(),
              const SizedBox(height: 16),
              if (state.submitStatus == ServiceRequestStatus.submitted &&
                  state.submittedRecord != null)
                _SubmittedCard(
                  record: state.submittedRecord!,
                  onNewRequest: _clearAndReset,
                )
              else
                _buildForm(state),
              const SizedBox(height: 22),
              _buildTicketLookupSection(state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppTheme.primaryBlue),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ajukan jadwal audiensi atau permohonan data statistik ke BPS Kabupaten Banyuasin. Anda akan mendapatkan nomor tiket untuk memantau status layanan.',
              style: TextStyle(fontSize: 12.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(ServiceRequestState state) {
    final isSubmitting = state.submitStatus == ServiceRequestStatus.submitting;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jenis Layanan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'permohonan_data',
                      icon: Icon(Icons.dataset_outlined),
                      label: Text('Permohonan Data'),
                    ),
                    ButtonSegment(
                      value: 'audiensi',
                      icon: Icon(Icons.groups_outlined),
                      label: Text('Audiensi'),
                    ),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (sel) =>
                      setState(() => _selectedType = sel.first),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fullNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama lengkap wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Email wajib diisi.';
                  }
                  if (!v.contains('@') || !v.contains('.')) {
                    return 'Format email belum valid.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. HP / WhatsApp *',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nomor HP/WhatsApp wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _institutionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Instansi / Kampus / Organisasi',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subjek / Judul Kebutuhan *',
                  prefixIcon: Icon(Icons.subject_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Subjek wajib diisi.'
                    : null,
              ),
              if (_selectedType == 'audiensi') ...[
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Usulan Tanggal Audiensi',
                      prefixIcon: Icon(Icons.event_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                    ),
                    child: Text(
                      _preferredDate != null
                          ? DateFormat('dd MMMM yyyy').format(_preferredDate!)
                          : 'Pilih tanggal (opsional)',
                      style: TextStyle(
                        color: _preferredDate != null
                            ? Colors.black87
                            : Colors.blueGrey.shade500,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Rincian Permohonan / Agenda Audiensi *',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Rincian kebutuhan wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting ? null : _onSubmit,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    isSubmitting ? 'Mengirim...' : 'Kirim Pengajuan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketLookupSection(ServiceRequestState state) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(
          Icons.confirmation_number_outlined,
          color: AppTheme.primaryBlue,
        ),
        title: const Text(
          'Cek Status Tiket',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
        ),
        subtitle: const Text(
          'Masukkan kode tiket (contoh: BPS-1607-...)',
          style: TextStyle(fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ticketLookupCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'BPS-1607-20261222-XXXXXXXXXX',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: state.lookupStatus == TicketLookupStatus.loading
                    ? null
                    : () => context
                        .read<ServiceRequestCubit>()
                        .lookupTicket(_ticketLookupCtrl.text),
                child: const Text('Cek'),
              ),
            ],
          ),
          if (state.recentTickets.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tiket Tersimpan di Perangkat Ini:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: state.recentTickets.map((code) {
                  return ActionChip(
                    avatar: const Icon(Icons.history_rounded, size: 16),
                    label: Text(code, style: const TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      _ticketLookupCtrl.text = code;
                      context.read<ServiceRequestCubit>().lookupTicket(code);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (state.lookupStatus == TicketLookupStatus.loading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.lookupStatus == TicketLookupStatus.failure &&
              state.lookupError != null)
            Text(
              state.lookupError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          else if (state.lookupStatus == TicketLookupStatus.found &&
              state.lookedUpRecord != null)
            _TicketStatusBox(record: state.lookedUpRecord!),
        ],
      ),
    );
  }
}

class _SubmittedCard extends StatelessWidget {
  const _SubmittedCard({
    required this.record,
    required this.onNewRequest,
  });

  final ServiceRequestRecord record;
  final VoidCallback onNewRequest;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.accentGreen,
              size: 56,
            ),
            const SizedBox(height: 10),
            const Text(
              'Pengajuan Berhasil Terkirim',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Simpan kode tiket berikut untuk memantau status layanan Anda:',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primaryBlue),
              ),
              child: SelectableText(
                record.ticketCode,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryBlue,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: record.ticketCode));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kode tiket berhasil disalin.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Salin Kode Tiket'),
            ),
            const SizedBox(height: 6),
            Text(
              '${record.typeLabel} • Status: ${record.statusLabel}',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onNewRequest,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Buat Pengajuan Baru'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketStatusBox extends StatelessWidget {
  const _TicketStatusBox({required this.record});

  final ServiceRequestRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            record.ticketCode,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text('Layanan: ${record.typeLabel}'),
          if (record.preferredDate != null &&
              record.preferredDate!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('Tanggal Audiensi: ${record.preferredDate}'),
          ],
          const SizedBox(height: 6),
          Chip(
            label: Text(
              record.statusLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            backgroundColor: AppTheme.accentOrange.withValues(alpha: 0.14),
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}
