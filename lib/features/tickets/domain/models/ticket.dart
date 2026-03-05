import 'package:mobile/features/events/domain/models/event.dart';
import 'package:mobile/features/registration/domain/models/registration.dart';

/// A ticket combines a registration with its associated event data.
class Ticket {
  const Ticket({required this.registration, required this.event});
  final Registration registration;
  final Event event;

  String get id => registration.id;
  String get code => registration.registrationCode;
  String get status => registration.status;
  String get eventTitle => event.title;
  String get eventLocation => event.location;
  String get eventDate => event.dateDisplay;
  String get eventDateTime => event.dateTimeDisplay;
  String get countdown => event.countdownDisplay;
  String get typeLabel => event.typeLabel;
  String? get coverImage => event.coverImage;
}
