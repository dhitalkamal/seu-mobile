/// The result of a successfully created payment order.
/// For paid gateways the backend returns a [paymentUrl] that the user
/// must visit to complete the transaction. Free/NGO plans activate
/// immediately and [paymentUrl] will be null.
class OrderResult {
  const OrderResult({
    required this.orderId,
    required this.registrationId,
    required this.registrationCode,
    required this.totalAmount,
    required this.currency,
    required this.status,
    required this.gateway,
    this.paymentUrl,
    this.esewaFormData,
    this.esewaFormUrl,
  });

  final String orderId;
  final String registrationId;
  final String registrationCode;
  final String totalAmount;
  final String currency;
  final String status;
  final String gateway;

  /// URL the user should be redirected to for payment (Khalti, Stripe, PayPal).
  final String? paymentUrl;

  /// eSewa requires a form POST — the backend builds the signed fields.
  final Map<String, String>? esewaFormData;
  final String? esewaFormUrl;

  /// Whether this order requires a gateway redirect to complete payment.
  bool get requiresPayment => paymentUrl != null || esewaFormUrl != null;

  factory OrderResult.fromOrderAndRegistration({
    required Map<String, dynamic> order,
    required String registrationCode,
  }) {
    // eSewa form data comes as Map<String, dynamic> — cast values to String
    Map<String, String>? esewaForm;
    if (order['esewa_form_data'] != null) {
      esewaForm = (order['esewa_form_data'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString()));
    }

    return OrderResult(
      orderId: order['id'] as String,
      registrationId: order['registration_id'] as String,
      registrationCode: registrationCode,
      totalAmount: (order['total_amount'] ?? '0').toString(),
      currency: (order['currency'] ?? 'NPR') as String,
      status: (order['status'] ?? 'created') as String,
      gateway: (order['gateway'] ?? '') as String,
      paymentUrl: order['payment_url'] as String?,
      esewaFormData: esewaForm,
      esewaFormUrl: (order['esewa_form_url'] ?? order['payment_url']) as String?,
    );
  }
}
