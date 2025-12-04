import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../data/payment_repository.dart';
import '../../domain/models/saved_payment_method.dart';

final paymentMethodsProvider = StreamProvider.autoDispose<List<SavedPaymentMethod>>((ref) {
  final user = ref.watch(authControllerProvider).mapOrNull(
    authenticated: (state) => state.user,
  );
  if (user == null) return Stream.value([]);
  
  final repository = ref.watch(paymentRepositoryProvider);
  return repository.watchPaymentMethods(user.uid);
});

final paymentControllerProvider = AsyncNotifierProvider<PaymentController, void>(() {
  return PaymentController();
});

class PaymentController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // no-op
  }

  Future<void> addPaymentMethod(SavedPaymentMethod method) async {
    final user = ref.read(authControllerProvider).mapOrNull(
      authenticated: (state) => state.user,
    );
    if (user == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(paymentRepositoryProvider).addPaymentMethod(user.uid, method);
    });
  }

  Future<void> deletePaymentMethod(String methodId) async {
    final user = ref.read(authControllerProvider).mapOrNull(
      authenticated: (state) => state.user,
    );
    if (user == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(paymentRepositoryProvider).deletePaymentMethod(user.uid, methodId);
    });
  }

  Future<void> setDefaultPaymentMethod(String methodId) async {
    final user = ref.read(authControllerProvider).mapOrNull(
      authenticated: (state) => state.user,
    );
    if (user == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(paymentRepositoryProvider).setDefaultPaymentMethod(user.uid, methodId);
    });
  }
}
