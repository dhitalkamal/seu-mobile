/// A generated wallet pass (Apple or Google) returned by the participation service.
class WalletPass {
  const WalletPass({
    required this.registrationId,
    required this.passType,
    required this.payload,
  });

  final String registrationId;

  /// Either 'apple' or 'google'.
  final String passType;

  /// The raw JSON payload returned by the backend stub generator.
  final String payload;

  bool get isApple => passType == 'apple';

  factory WalletPass.fromJson(Map<String, dynamic> json) => WalletPass(
    registrationId: json['registration_id'] as String,
    passType: json['pass_type'] as String,
    payload: json['payload'] as String,
  );
}
