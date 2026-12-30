import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/certificate_record.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// Certificates & Internships verification module backed by Supabase Storage.
class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
  });

  final DashboardRepository repository;
  final bool isReadOnly;

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  String _statusFilter = 'All';
  String _categoryFilter = 'All';

  Future<void> _previewDocument(CertificateRecord record) async {
    final signedUrl = await SupabaseService.instance.createSignedStorageUrl(
      bucket: record.storageBucket,
      path: record.storagePath,
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(
              record.fileType == 'PDF'
                  ? Icons.picture_as_pdf_rounded
                  : Icons.image_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                record.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _metaRow(
                'Student',
                '${record.studentName} (${record.studentRegisterNo})',
              ),
              _metaRow(
                'Cohort',
                '${record.department} • Year ${record.year}-${record.section}',
              ),
              _metaRow('Issuer / Organization', record.issuer),
              _metaRow(
                'Category',
                record.category == CertificateCategory.internship
                    ? 'Internship'
                    : 'Certificate',
              ),
              _metaRow(
                'Supabase Bucket',
                '${record.storageBucket}/${record.storagePath}',
              ),
              _metaRow('File Format', record.fileType),
              if (record.remarks != null && record.remarks!.isNotEmpty)
                _metaRow('Remarks', record.remarks!),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  signedUrl != null
                      ? 'Signed Storage URL ready:\n$signedUrl'
                      : 'Sample Data Mode: When Supabase Storage is connected, '
                            'a signed 1-hour URL for "${record.storagePath}" '
                            'opens the PDF/image preview directly.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _rejectWithRemarks(CertificateRecord record) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Submission'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Rejection Remarks',
            hintText: 'Specify why the document needs re-upload...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              controller.text.trim().isEmpty
                  ? 'Document verification rejected by Admin.'
                  : controller.text.trim(),
            ),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason != null) {
      await widget.repository.updateCertificateStatus(
        id: record.id,
        status: VerificationStatus.rejected,
        remarks: reason,
      );
    }
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final filtered = widget.repository.certificates.where((c) {
          if (_statusFilter != 'All' &&
              c.status.name.toLowerCase() != _statusFilter.toLowerCase()) {
            return false;
          }
          if (_categoryFilter != 'All' &&
              c.category.name.toLowerCase() != _categoryFilter.toLowerCase()) {
            return false;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            title: 'Certificates & Internships Verification',
            subtitle:
                'Verify student PDFs & images stored in the Supabase `certificates` Storage bucket',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 185,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _statusFilter,
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'Verification Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const ['All', 'Pending', 'Verified', 'Rejected']
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _statusFilter = v);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 185,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _categoryFilter,
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: const ['All', 'Certificate', 'Internship']
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _categoryFilter = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceTint,
                    ),
                    columns: [
                      const DataColumn(label: Text('Student')),
                      const DataColumn(label: Text('Title & Issuer')),
                      const DataColumn(label: Text('Category')),
                      const DataColumn(label: Text('Submitted')),
                      const DataColumn(label: Text('File')),
                      const DataColumn(label: Text('Status')),
                      const DataColumn(label: Text('Actions')),
                    ],
                    rows: filtered.map((c) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  c.studentName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${c.studentRegisterNo} • ${c.department}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  c.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  c.issuer,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              c.category == CertificateCategory.internship
                                  ? 'Internship'
                                  : 'Certificate',
                            ),
                          ),
                          DataCell(
                            Text(
                              DateFormat('dd MMM yyyy').format(c.submittedDate),
                            ),
                          ),
                          DataCell(
                            TextButton.icon(
                              onPressed: () => _previewDocument(c),
                              icon: Icon(
                                c.fileType == 'PDF'
                                    ? Icons.picture_as_pdf_outlined
                                    : Icons.image_outlined,
                                size: 17,
                              ),
                              label: Text(c.fileType),
                            ),
                          ),
                          DataCell(
                            StatusBadge.fromStatus(
                              c.status.name[0].toUpperCase() +
                                  c.status.name.substring(1),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Inspect Storage Metadata',
                                  onPressed: () => _previewDocument(c),
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                ),
                                if (!widget.isReadOnly &&
                                    c.status != VerificationStatus.verified)
                                  IconButton(
                                    tooltip: 'Approve / Verify',
                                    onPressed: () => widget.repository
                                        .updateCertificateStatus(
                                          id: c.id,
                                          status: VerificationStatus.verified,
                                          remarks: 'Verified by Admin',
                                        ),
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 19,
                                      color: AppColors.success,
                                    ),
                                  ),
                                if (!widget.isReadOnly &&
                                    c.status != VerificationStatus.rejected)
                                  IconButton(
                                    tooltip: 'Reject',
                                    onPressed: () => _rejectWithRemarks(c),
                                    icon: const Icon(
                                      Icons.cancel_outlined,
                                      size: 19,
                                      color: AppColors.danger,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
