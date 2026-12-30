/// Certificate or internship verification entry backed by Supabase Storage.
enum CertificateCategory { certificate, internship }

enum VerificationStatus { pending, verified, rejected }

class CertificateRecord {
  const CertificateRecord({
    required this.id,
    required this.studentRegisterNo,
    required this.studentName,
    required this.department,
    required this.year,
    required this.section,
    required this.title,
    required this.category,
    required this.issuer,
    required this.submittedDate,
    required this.status,
    required this.storageBucket,
    required this.storagePath,
    required this.fileType,
    this.remarks,
  });

  final String id;
  final String studentRegisterNo;
  final String studentName;
  final String department;
  final int year;
  final String section;
  final String title;
  final CertificateCategory category;
  final String issuer;
  final DateTime submittedDate;
  final VerificationStatus status;
  final String storageBucket;
  final String storagePath;
  final String fileType;
  final String? remarks;

  factory CertificateRecord.fromJson(Map<String, dynamic> json) {
    final categoryRaw = (json['category'] ?? 'certificate').toString();
    final statusRaw = (json['status'] ?? 'pending').toString();
    return CertificateRecord(
      id: (json['id'] ?? '').toString(),
      studentRegisterNo: (json['student_register_no'] ?? '').toString(),
      studentName: (json['student_name'] ?? '').toString(),
      department: (json['department_code'] ?? '').toString(),
      year: (json['year_of_study'] as num?)?.toInt() ?? 1,
      section: (json['section'] ?? 'A').toString(),
      title: (json['title'] ?? '').toString(),
      category: categoryRaw == 'internship'
          ? CertificateCategory.internship
          : CertificateCategory.certificate,
      issuer: (json['issuer'] ?? '').toString(),
      submittedDate:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      status: VerificationStatus.values.firstWhere(
        (s) => s.name == statusRaw.toLowerCase(),
        orElse: () => VerificationStatus.pending,
      ),
      storageBucket: (json['storage_bucket'] ?? 'certificates').toString(),
      storagePath: (json['storage_path'] ?? '').toString(),
      fileType: (json['file_type'] ?? 'PDF').toString(),
      remarks: json['remarks']?.toString(),
    );
  }

  CertificateRecord copyWith({
    VerificationStatus? status,
    String? remarks,
  }) {
    return CertificateRecord(
      id: id,
      studentRegisterNo: studentRegisterNo,
      studentName: studentName,
      department: department,
      year: year,
      section: section,
      title: title,
      category: category,
      issuer: issuer,
      submittedDate: submittedDate,
      status: status ?? this.status,
      storageBucket: storageBucket,
      storagePath: storagePath,
      fileType: fileType,
      remarks: remarks ?? this.remarks,
    );
  }
}
