import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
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

  Future<void> _onSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Kirim Pengajuan Layanan?',
      message:
          'Pastikan data yang Anda isi sudah benar. Pengajuan yang dikirim akan langsung diteruskan ke petugas BPS dan tidak dapat dibatalkan.',
      confirmLabel: 'Ya, Kirim Sekarang',
      cancelLabel: 'Periksa Lagi',
      icon: Icons.send_rounded,
      confirmVariant: AppButtonVariant.cta,
    );

    if (!confirmed || !mounted) return;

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
      body: AppBackdrop(
        child: Column(
          children: [
            const AppPageHeader(
              leadingIcon: Icons.support_agent_rounded,
              leadingGradient: [
                AppTokens.bpsBlue,
                AppTokens.bpsGreenDark,
              ],
              title: 'Layanan Data',
              subtitle: 'Pengajuan audiensi, permohonan data, dan cek tiket',
            ),
            Expanded(
              child: BlocConsumer<ServiceRequestCubit, ServiceRequestState>(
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
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceMd,
                      AppTokens.spaceSm,
                      AppTokens.spaceMd,
                      120,
                    ),
                    children: [
                      _buildInfoCard(context),
                      const SizedBox(height: AppTokens.spaceMd),
                      if (state.submitStatus ==
                              ServiceRequestStatus.submitted &&
                          state.submittedRecord != null)
                        _SubmittedCard(
                          record: state.submittedRecord!,
                          onNewRequest: _clearAndReset,
                        )
                      else
                        _buildForm(context, state),
                      const SizedBox(height: AppTokens.spaceLg),
                      _buildTicketLookupSection(context, state),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppTokens.primaryText(context);
    final bg = isDark
        ? const Color(0xFF14314A)
        : AppTokens.bpsBlue.withValues(alpha: 0.10);
    final border = isDark
        ? const Color(0xFF2D5D87)
        : AppTokens.bpsBlueDark.withValues(alpha: 0.25);

    return SolidCard(
      backgroundColor: bg,
      borderColor: border,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 24, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ajukan jadwal audiensi atau permohonan data statistik ke BPS Kabupaten Banyuasin. Setelah dikirim, Anda akan mendapatkan nomor tiket untuk memantau status layanan.',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppTokens.onSurface(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, ServiceRequestState state) {
    final isSubmitting = state.submitStatus == ServiceRequestStatus.submitting;
    final textColor = AppTokens.onSurface(context);
    final mutedColor = AppTokens.onSurfaceMuted(context);

    return SolidCard(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Jenis Layanan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            _ServiceTypeSelector(
              selectedType: _selectedType,
              onChanged: (type) => setState(() => _selectedType = type),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            AppTextField(
              controller: _fullNameCtrl,
              label: 'Nama Lengkap *',
              hintText: 'Contoh: Budi Santoso',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mohon isi nama lengkap Anda terlebih dahulu.'
                  : null,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            AppTextField(
              controller: _emailCtrl,
              label: 'Alamat Email *',
              hintText: 'Contoh: budi@email.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Mohon isi alamat email Anda terlebih dahulu.';
                }
                if (!v.contains('@') || !v.contains('.')) {
                  return 'Format email belum benar. Contoh yang benar: nama@email.com';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTokens.spaceMd),
            AppTextField(
              controller: _phoneCtrl,
              label: 'Nomor HP / WhatsApp *',
              hintText: 'Contoh: 081234567890',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mohon isi nomor HP atau WhatsApp yang bisa dihubungi.'
                  : null,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            AppTextField(
              controller: _institutionCtrl,
              label: 'Instansi / Sekolah / Organisasi (Opsional)',
              hintText: 'Contoh: Umum, Sekolah, atau Dinas',
              prefixIcon: Icons.apartment_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            AppTextField(
              controller: _subjectCtrl,
              label: 'Judul Kebutuhan *',
              hintText: 'Contoh: Data jumlah penduduk per kecamatan',
              prefixIcon: Icons.subject_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mohon tuliskan judul singkat kebutuhan Anda.'
                  : null,
            ),
            if (_selectedType == 'audiensi') ...[
              const SizedBox(height: AppTokens.spaceMd),
              Text(
                'Usulan Tanggal Audiensi (Opsional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              SolidCard(
                onTap: _pickDate,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_outlined,
                      size: 24,
                      color: AppTokens.primaryText(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _preferredDate != null
                            ? DateFormat('dd MMMM yyyy').format(_preferredDate!)
                            : 'Ketuk untuk memilih tanggal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: _preferredDate != null
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _preferredDate != null
                              ? textColor
                              : mutedColor,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded, size: 26),
                  ],
                ),
              ),
              if (_preferredDate != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _preferredDate = null),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Hapus Tanggal'),
                  ),
                ),
            ],
            const SizedBox(height: AppTokens.spaceMd),
            AppTextField(
              controller: _descriptionCtrl,
              label: 'Rincian Kebutuhan / Agenda Audiensi *',
              hintText:
                  'Jelaskan data yang dibutuhkan atau agenda pertemuan Anda',
              maxLines: 4,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mohon jelaskan rincian kebutuhan atau agenda Anda.'
                  : null,
            ),
            const SizedBox(height: AppTokens.spaceLg),
            AppButton(
              label: isSubmitting ? 'Sedang Mengirim...' : 'Kirim Pengajuan',
              icon: Icons.send_rounded,
              variant: AppButtonVariant.cta,
              fullWidth: true,
              isLoading: isSubmitting,
              onPressed: _onSubmit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketLookupSection(
    BuildContext context,
    ServiceRequestState state,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppTokens.primaryText(context);
    final errorColor =
        isDark ? AppTokens.darkErrorAccent : AppTokens.errorDark;

    return SolidCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                size: 26,
                color: accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cek Status Tiket',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Masukkan kode tiket untuk melihat perkembangan layanan Anda.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTokens.onSurfaceMuted(context),
                ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          AppTextField(
            controller: _ticketLookupCtrl,
            label: 'Kode Tiket',
            hintText: 'Contoh: BPS-1607-...',
            prefixIcon: Icons.confirmation_number_outlined,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) =>
                context.read<ServiceRequestCubit>().lookupTicket(value),
            onClear: () => _ticketLookupCtrl.clear(),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          AppButton(
            label: 'Cek Status Tiket',
            icon: Icons.search_rounded,
            variant: AppButtonVariant.primary,
            fullWidth: true,
            isLoading: state.lookupStatus == TicketLookupStatus.loading,
            onPressed: () => context
                .read<ServiceRequestCubit>()
                .lookupTicket(_ticketLookupCtrl.text),
          ),
          if (state.recentTickets.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceMd),
            Text(
              'Tiket Tersimpan di HP Ini:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTokens.onSurface(context),
              ),
            ),
            const SizedBox(height: AppTokens.spaceXs),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.recentTickets.map((code) {
                return Material(
                  color: isDark
                      ? AppTokens.darkSurfaceElevated
                      : const Color(0xFFEAF1F7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    side: BorderSide(color: AppTokens.borderColor(context)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      _ticketLookupCtrl.text = code;
                      context.read<ServiceRequestCubit>().lookupTicket(code);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.history_rounded, size: 18, color: accent),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                code,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.onSurface(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: AppTokens.spaceMd),
          if (state.lookupStatus == TicketLookupStatus.loading)
            const LoadingView(message: 'Sedang memeriksa status tiket...')
          else if (state.lookupStatus == TicketLookupStatus.failure &&
              state.lookupError != null)
            SolidCard(
              backgroundColor: isDark
                  ? const Color(0xFF3A1D1B)
                  : const Color(0xFFFEF3F2),
              borderColor: errorColor.withValues(alpha: 0.45),
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline_rounded, color: errorColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.lookupError!,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: errorColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pastikan kode tiket sudah diketik lengkap tanpa salah huruf, lalu coba lagi.',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppTokens.onSurface(context),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (state.lookupStatus == TicketLookupStatus.found &&
              state.lookedUpRecord != null)
            _TicketStatusBox(record: state.lookedUpRecord!),
        ],
      ),
    );
  }
}

class _ServiceTypeSelector extends StatelessWidget {
  const _ServiceTypeSelector({
    required this.selectedType,
    required this.onChanged,
  });

  final String selectedType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 340 || scaledBody > 20;

        final dataBtn = _TypeButton(
          label: 'Permohonan Data',
          icon: Icons.dataset_outlined,
          selected: selectedType == 'permohonan_data',
          onTap: () => onChanged('permohonan_data'),
        );
        final audienceBtn = _TypeButton(
          label: 'Audiensi',
          icon: Icons.groups_outlined,
          selected: selectedType == 'audiensi',
          onTap: () => onChanged('audiensi'),
        );

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              dataBtn,
              const SizedBox(height: AppTokens.spaceXs),
              audienceBtn,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: dataBtn),
            const SizedBox(width: AppTokens.spaceXs),
            Expanded(child: audienceBtn),
          ],
        );
      },
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? AppTokens.bpsBlueDark
        : AppTokens.solidSurface(context);
    final fg = selected ? Colors.white : AppTokens.onSurface(context);
    final border = selected
        ? AppTokens.bpsBlueDark
        : AppTokens.borderColor(context);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          side: BorderSide(color: border, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: fg),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

AppStatusTone _toneForStatus(String status) {
  switch (status) {
    case 'approved':
    case 'completed':
      return AppStatusTone.positive;
    case 'in_progress':
      return AppStatusTone.info;
    case 'rejected':
      return AppStatusTone.warning;
    default:
      return AppStatusTone.warning;
  }
}

IconData _iconForStatus(String status) {
  switch (status) {
    case 'approved':
    case 'completed':
      return Icons.check_circle_rounded;
    case 'in_progress':
      return Icons.autorenew_rounded;
    case 'rejected':
      return Icons.cancel_outlined;
    default:
      return Icons.hourglass_top_rounded;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor = AppTokens.successText(context);
    final accent = AppTokens.primaryText(context);

    return SolidCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              Icons.check_circle_rounded,
              color: successColor,
              size: 60,
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            'Pengajuan Berhasil Terkirim',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Simpan kode tiket berikut untuk memantau status layanan Anda:',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTokens.onSurfaceMuted(context),
                ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF14314A)
                  : AppTokens.bpsBlue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppTokens.radiusSm),
              border: Border.all(color: accent, width: 1.5),
            ),
            child: Center(
              child: SelectableText(
                record.ticketCode,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: accent,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                AppStatusBadge(
                  label: record.typeLabel,
                  icon: Icons.assignment_outlined,
                  tone: AppStatusTone.info,
                ),
                AppStatusBadge(
                  label: record.statusLabel,
                  icon: _iconForStatus(record.status),
                  tone: _toneForStatus(record.status),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          AppButton(
            label: 'Salin Kode Tiket',
            icon: Icons.copy_rounded,
            variant: AppButtonVariant.primary,
            fullWidth: true,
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
          ),
          const SizedBox(height: AppTokens.spaceSm),
          AppButton(
            label: 'Buat Pengajuan Baru',
            icon: Icons.add_rounded,
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onPressed: onNewRequest,
          ),
        ],
      ),
    );
  }
}

class _TicketStatusBox extends StatelessWidget {
  const _TicketStatusBox({required this.record});

  final ServiceRequestRecord record;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppTokens.primaryText(context);

    return SolidCard(
      backgroundColor: isDark
          ? AppTokens.darkSurfaceElevated
          : const Color(0xFFF3F8FC),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            record.ticketCode,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Layanan: ${record.typeLabel}',
            style: TextStyle(
              fontSize: 16,
              color: AppTokens.onSurface(context),
            ),
          ),
          if (record.preferredDate != null &&
              record.preferredDate!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Tanggal Audiensi: ${record.preferredDate}',
              style: TextStyle(
                fontSize: 16,
                color: AppTokens.onSurface(context),
              ),
            ),
          ],
          const SizedBox(height: 10),
          AppStatusBadge(
            label: record.statusLabel,
            icon: _iconForStatus(record.status),
            tone: _toneForStatus(record.status),
          ),
        ],
      ),
    );
  }
}
