# Partner Onboarding Feature - Implementation Summary

## Overview

The provider app now gates every authenticated partner through `PartnerOnboardingGate`. The gate listens to the `currentProviderIdProvider`, pulls the partner document from Firestore, and decides whether to show the onboarding wizard, the pending review holding screen, or the main `ProviderAppShell`. The onboarding flow now receives a real `partnerId`, persists incremental progress, and submits completed applications back to Firestore before returning control to the gate. Demo mode (`kDemoMode` in `main.dart`) continues to short-circuit directly to the shell for showcase builds.

## Folder Architecture

```text
apps/provider_app/lib/features/onboarding_v2/
|- data/
|  \- services/
|     \- partner_onboarding_service.dart       # Firestore integration
|- presentation/
|  |- pages/
|  |  |- partner_onboarding_gate.dart          # Entry guard
|  |  |- partner_onboarding_flow.dart          # PageView coordinator
|  |  |- profile_creation_step.dart            # Step 1: Profile
|  |  |- skill_verification_step.dart          # Step 2: Skills
|  |  |- document_upload_step.dart             # Step 3: Documents
|  |  |- training_step.dart                    # Step 4: Training
|  |  \- pending_review_screen.dart            # Post-submit holding view
|  \- widgets/
|     \- onboarding_progress_indicator.dart    # Animated progress dots
```

## Component Breakdown

### PartnerOnboardingGate (`partner_onboarding_gate.dart`)

- Mounts as the authenticated home screen in production mode.
- Reacts to `currentProviderIdProvider` updates so account switches trigger a fresh status fetch.
- Requests `onboardingStatus` via `PartnerOnboardingService` and handles loading, empty, error, and approved states.
- Routes to `PartnerOnboardingFlow`, `PendingReviewScreen` (with retry button), or `ProviderAppShell` for approved partners.

### PartnerOnboardingFlow (`partner_onboarding_flow.dart`)

- Receives `partnerId` and optional `onSubmitted` callback from the gate.
- Coordinates the four onboarding steps with a `PageController` and animated progress indicator.
- Persists incremental progress by calling `saveProgress` after each completed step.
- Wraps submission in a blocking dialog, forwards data to Firestore, fires `onSubmitted`, and navigates to `PendingReviewScreen`.

### ProfileCreationStep (`profile_creation_step.dart`)

- Validates core identity information (name, email, phone, service address, biography).
- Uses Material 3 `TextFormField` styling and inline validation messages.
- Emits the collected data map back to the flow when the form passes validation.

### SkillVerificationStep (`skill_verification_step.dart`)

- Presents skill chips with multi-select support and back navigation.
- Ensures at least one skill is selected before continuing and stores experience metadata.

### DocumentUploadStep (`document_upload_step.dart`)

- Simulates required document uploads with actionable cards, success banners, and gating on required docs.
- Reports document completion states back to the flow.

### TrainingStep (`training_step.dart`)

- Tracks module completions, gates the final submission button until all modules are done, and returns completion metadata.

### PendingReviewScreen (`pending_review_screen.dart`)

- Displays review expectations and offers an `OutlinedButton` that either pops or invokes the injected `onClose` callback.
- The gate passes `onClose` to trigger a status refresh when partners check again later.

### OnboardingProgressIndicator (`onboarding_progress_indicator.dart`)

- Reusable dot indicator that animates width and color based on active and completed steps.

### PartnerOnboardingService (`partner_onboarding_service.dart`)

- Provides `submitForApproval`, `getOnboardingStatus`, and `saveProgress` helpers for the `partners/{partnerId}` document.
- Uses `FieldValue.serverTimestamp()` so admin tooling can audit submissions.

## Data & Firestore Model

```text
partners/{partnerId}
|- onboardingStatus: 'pending_approval' | 'approved' | null
|- onboardingData: { ...complete submission payload }
|- onboardingProgress: { ...latest partial payload }
|- submittedAt: Timestamp
\- updatedAt: Timestamp
```

- `onboardingStatus == null` (or missing) -> partner needs to complete onboarding.
- `onboardingStatus == 'pending_approval'` -> partner sees `PendingReviewScreen` until an admin approves.
- `onboardingStatus == 'approved'` -> partner lands in `ProviderAppShell` immediately.

Sample submission call:

```dart
await _onboardingService.submitForApproval(
  partnerId: widget.partnerId,
  onboardingData: _onboardingData,
);
```

Progress persistence call:

```dart
await _onboardingService.saveProgress(
  partnerId: widget.partnerId,
  progressData: {
    ..._onboardingData,
    'currentStep': _currentStep,
    'lastUpdated': DateTime.now().toIso8601String(),
  },
);
```

## Navigation Flow

```text
PartnerOnboardingGate
|-- status == 'approved'         -> ProviderAppShell
|-- status == 'pending_approval' -> PendingReviewScreen (retry refreshes status)
\-- else                         -> PartnerOnboardingFlow
                                    \-> submit -> PendingReviewScreen -> Gate refresh
```

## Integration Notes

- `main.dart` now sets `home: kDemoMode ? ProviderAppShell() : PartnerOnboardingGate()`.
- Use `PartnerOnboardingGate` wherever the authenticated shell is launched so onboarding consistently blocks access until approval.
- The gate listens for provider ID changes; providers signed out or switched via Riverpod are re-evaluated without a restart.
- In admin tooling, setting `onboardingStatus` to `'approved'` instantly unlocks the shell on the next refresh.

## Verification Checklist

- [x] Legacy onboarding UI removed from the build graph.
- [x] Real partner IDs supplied to onboarding calls.
- [x] Gate routing verified for new, pending, approved, and error states.
- [x] Pending review screen exposes custom close label and refresh callback.
- [x] Submission persists both `onboardingData` and timestamps to Firestore.
- [x] Progress saves silently and does not block navigation when Firestore is offline.
- [x] Demo mode still bypasses onboarding to simplify local previews.

## Future Enhancements

1. Replace simulated document uploads with Firebase Storage integration and signed URLs.
2. Surface progress recovery by reading `onboardingProgress` when partners re-enter the flow.
3. Add rejection handling (status `'rejected'`) with actionable guidance and resubmission entry points.
4. Emit analytics for step completion, drop-off, and approval events.
5. Localize labels and validation messages for multi-region launches.

## Summary

Partners now enter the provider experience through an opinionated onboarding gateway that understands their approval status in Firestore. The flow captures profile, skills, documentation, and training data, persists incremental progress, and hands control back to the gate after submission. This keeps the main shell accessible only to approved partners while leaving demo mode untouched for quick demos.
