import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/checkout/data/checkout_repository.dart';
import 'package:sansaar_mobile/features/checkout/domain/models/order_result.dart';

/// Holds applied promo code and its discount info.
class PromoState {
  const PromoState({this.code, this.discountType, this.discountValue, this.isValid = false});

  final String? code;
  final String? discountType;
  final double? discountValue;
  final bool isValid;

  /// Compute the discount amount for a given subtotal.
  double discountFor(double subtotal) {
    if (!isValid || discountValue == null) return 0;
    if (discountType == 'percentage') return subtotal * discountValue! / 100;
    return discountValue!;
  }

  PromoState copyWith({String? code, String? discountType, double? discountValue, bool? isValid}) =>
      PromoState(
        code: code ?? this.code,
        discountType: discountType ?? this.discountType,
        discountValue: discountValue ?? this.discountValue,
        isValid: isValid ?? this.isValid,
      );
}

/// Notifier that drives the checkout flow state.
class CheckoutNotifier extends StateNotifier<AsyncValue<OrderResult?>> {
  CheckoutNotifier(this._repo) : super(const AsyncValue.data(null));

  final CheckoutRepository _repo;

  /// Validate a promo code against the API.
  Future<PromoState> validatePromo(String code) async {
    if (code.trim().isEmpty) return const PromoState();
    try {
      final data = await _repo.validatePromoCode(code.trim().toUpperCase());
      if (data == null) return PromoState(code: code, isValid: false);
      return PromoState(
        code: code.trim().toUpperCase(),
        discountType: data['discount_type'] as String?,
        discountValue: double.tryParse((data['discount_value'] ?? '0').toString()),
        isValid: true,
      );
    } catch (_) {
      return PromoState(code: code, isValid: false);
    }
  }

  /// Register + create order in a single checkout flow.
  Future<OrderResult> checkout({
    required String eventId,
    required double subtotal,
    required String gateway,
    required int quantity,
    PromoState? promo,
  }) async {
    state = const AsyncValue.loading();
    try {
      // step 1 - register for the event
      final regData = await _repo.registerForEvent(eventId: eventId, quantity: quantity);
      final registrationId = regData['id'] as String;
      final registrationCode = regData['registration_code'] as String;

      // step 2 - create payment order
      final order = await _repo.createOrder(
        eventId: eventId,
        registrationId: registrationId,
        subtotal: subtotal,
        gateway: gateway,
        registrationCode: registrationCode,
        promoCode: promo?.isValid == true ? promo!.code : null,
      );

      state = AsyncValue.data(order);
      return order;
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final checkoutProvider =
    StateNotifierProvider.autoDispose<CheckoutNotifier, AsyncValue<OrderResult?>>((ref) {
  return CheckoutNotifier(ref.read(checkoutRepositoryProvider));
});
