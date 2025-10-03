import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../profile/domain/models/provider_profile.dart';

/// Review states for a provider onboarding submission.
enum ProviderReviewState {
  draft,
  submitted,
  approved,
  rejected,
  needsChanges,
}

ProviderReviewState reviewStateFromString(String? value) {
  switch (value) {
    case 'approved':
      return ProviderReviewState.approved;
    case 'rejected':
      return ProviderReviewState.rejected;
    case 'needsChanges':
      return ProviderReviewState.needsChanges;
    case 'submitted':
      return ProviderReviewState.submitted;
    default:
      return ProviderReviewState.draft;
  }
}

String reviewStateToString(ProviderReviewState value) {
  switch (value) {
    case ProviderReviewState.approved:
      return 'approved';
    case ProviderReviewState.rejected:
      return 'rejected';
    case ProviderReviewState.needsChanges:
      return 'needsChanges';
    case ProviderReviewState.submitted:
      return 'submitted';
    case ProviderReviewState.draft:
      return 'draft';
  }
}

DateTime _parseDate(dynamic value) {
  if (value == null) {
    return DateTime.now();
  }
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

/// Strongly typed snapshot of the onboarding draft a provider is working on.
class ProviderOnboardingDraft {
  const ProviderOnboardingDraft({
    required this.providerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.address,
    required this.selectedServices,
    required this.verificationChecklist,
    required this.uploadedDocuments,
    required this.bio,
    required this.experienceDescription,
    required this.experienceYears,
    required this.hourlyRate,
    required this.profileImageUrl,
    required this.workSamples,
    required this.updatedAt,
    required this.isSubmitted,
  });

  factory ProviderOnboardingDraft.empty(String providerId) {
    return ProviderOnboardingDraft(
      providerId: providerId,
      firstName: '',
      lastName: '',
      email: '',
      phone: '',
      address: '',
      selectedServices: const <String>[],
      verificationChecklist: const <String, bool>{},
      uploadedDocuments: const <String, String>{},
      bio: '',
      experienceDescription: '',
      experienceYears: 0,
      hourlyRate: 0,
      profileImageUrl: '',
      workSamples: const <String>[],
      updatedAt: DateTime.now(),
      isSubmitted: false,
    );
  }

  factory ProviderOnboardingDraft.fromJson(Map<String, dynamic> json) {
    return ProviderOnboardingDraft(
      providerId: json['providerId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      selectedServices: List<String>.from(json['selectedServices'] ?? const <String>[]),
      verificationChecklist: Map<String, bool>.from(json['verificationChecklist'] ?? const <String, bool>{}),
      uploadedDocuments: Map<String, String>.from(json['uploadedDocuments'] ?? const <String, String>{}),
      bio: json['bio'] as String? ?? '',
      experienceDescription: json['experienceDescription'] as String? ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
      workSamples: List<String>.from(json['workSamples'] ?? const <String>[]),
      updatedAt: _parseDate(json['updatedAt']),
      isSubmitted: json['isSubmitted'] as bool? ?? false,
    );
  }

  final String providerId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String address;
  final List<String> selectedServices;
  final Map<String, bool> verificationChecklist;
  final Map<String, String> uploadedDocuments;
  final String bio;
  final String experienceDescription;
  final int experienceYears;
  final double hourlyRate;
  final String profileImageUrl;
  final List<String> workSamples;
  final DateTime updatedAt;
  final bool isSubmitted;

  String get fullName => [firstName, lastName].where((v) => v.trim().isNotEmpty).join(' ').trim();

  bool get hasPersonalInfo => firstName.isNotEmpty && lastName.isNotEmpty && email.isNotEmpty && phone.isNotEmpty && address.isNotEmpty;

  bool get hasServices => selectedServices.isNotEmpty;

  bool get hasProfileDetails => bio.isNotEmpty && experienceYears > 0 && hourlyRate > 0;

  bool get isReadyForSubmission => hasPersonalInfo && hasServices && hasProfileDetails;

  ProviderOnboardingDraft copyWith({
    String? providerId,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    List<String>? selectedServices,
    Map<String, bool>? verificationChecklist,
    Map<String, String>? uploadedDocuments,
    String? bio,
    String? experienceDescription,
    int? experienceYears,
    double? hourlyRate,
    String? profileImageUrl,
    List<String>? workSamples,
    DateTime? updatedAt,
    bool? isSubmitted,
  }) {
    return ProviderOnboardingDraft(
      providerId: providerId ?? this.providerId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      selectedServices: selectedServices ?? this.selectedServices,
      verificationChecklist: verificationChecklist ?? this.verificationChecklist,
      uploadedDocuments: uploadedDocuments ?? this.uploadedDocuments,
      bio: bio ?? this.bio,
      experienceDescription: experienceDescription ?? this.experienceDescription,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      workSamples: workSamples ?? this.workSamples,
      updatedAt: updatedAt ?? this.updatedAt,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'address': address,
      'selectedServices': selectedServices,
      'verificationChecklist': verificationChecklist,
      'uploadedDocuments': uploadedDocuments,
      'bio': bio,
      'experienceDescription': experienceDescription,
      'experienceYears': experienceYears,
      'hourlyRate': hourlyRate,
      'profileImageUrl': profileImageUrl,
      'workSamples': workSamples,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'isSubmitted': isSubmitted,
    };
  }

  ProviderProfile toProfile({required ProviderReviewState reviewState}) {
    final String generatedId = providerId.isEmpty ? 'provider-draft' : providerId;
    return ProviderProfile(
      id: generatedId,
      name: fullName.isEmpty ? 'New Provider' : fullName,
      profileImageUrl: profileImageUrl.isEmpty ? null : profileImageUrl,
      email: email,
      phone: phone,
      services: selectedServices,
      rating: 0,
      totalJobs: 0,
      isOnline: false,
      address: address,
      createdAt: updatedAt,
      updatedAt: updatedAt,
    ).copyWith(
      // keep rating and totals default; review state handled separately via admin flags
    );
  }
}

/// High-level status for the onboarding lifecycle.
class ProviderOnboardingStatus {
  const ProviderOnboardingStatus({
    required this.providerId,
    required this.state,
    required this.isSubmitted,
    required this.isApproved,
    required this.reviewerNotes,
    required this.updatedAt,
  });

  factory ProviderOnboardingStatus.draft(String providerId) {
    return ProviderOnboardingStatus(
      providerId: providerId,
      state: ProviderReviewState.draft,
      isSubmitted: false,
      isApproved: false,
      reviewerNotes: null,
      updatedAt: DateTime.now(),
    );
  }

  factory ProviderOnboardingStatus.fromJson(Map<String, dynamic> json) {
  final ProviderReviewState state = reviewStateFromString(json['state'] as String?);
    return ProviderOnboardingStatus(
      providerId: json['providerId'] as String? ?? '',
      state: state,
      isSubmitted: json['isSubmitted'] as bool? ?? state != ProviderReviewState.draft,
      isApproved: json['isApproved'] as bool? ?? state == ProviderReviewState.approved,
      reviewerNotes: json['reviewerNotes'] as String?,
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  final String providerId;
  final ProviderReviewState state;
  final bool isSubmitted;
  final bool isApproved;
  final String? reviewerNotes;
  final DateTime updatedAt;

  bool get isDraft => state == ProviderReviewState.draft;
  bool get isPendingReview => state == ProviderReviewState.submitted || state == ProviderReviewState.needsChanges;
  bool get isRejected => state == ProviderReviewState.rejected;

  ProviderOnboardingStatus copyWith({
    String? providerId,
    ProviderReviewState? state,
    bool? isSubmitted,
    bool? isApproved,
    String? reviewerNotes,
    DateTime? updatedAt,
  }) {
    return ProviderOnboardingStatus(
      providerId: providerId ?? this.providerId,
      state: state ?? this.state,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      isApproved: isApproved ?? this.isApproved,
      reviewerNotes: reviewerNotes ?? this.reviewerNotes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
  'state': reviewStateToString(state),
      'isSubmitted': isSubmitted,
      'isApproved': isApproved,
      'reviewerNotes': reviewerNotes,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }
}
