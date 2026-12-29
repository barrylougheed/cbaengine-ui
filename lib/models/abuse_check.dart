import 'package:equatable/equatable.dart';

/// What the server made of the resident's text.
enum AbuseOutcome {
  /// Nothing to say: carry on.
  ok,

  /// Something in it may be abusive. The resident decides.
  warn,

  /// It threatens violence, and cannot be sent as it is.
  refuse,
}

/// The answer of POST /messages/check.
class AbuseCheck extends Equatable {
  const AbuseCheck({required this.outcome, this.message = '', this.flagged = const []});

  final AbuseOutcome outcome;

  /// What to tell the resident; empty when there is nothing to say.
  final String message;

  /// The sentences it is about, as they wrote them.
  final List<String> flagged;

  factory AbuseCheck.fromJson(Map<String, dynamic> json) {
    return AbuseCheck(
      outcome: AbuseOutcome.values.byName(json['outcome'] as String),
      message: json['message'] as String? ?? '',
      flagged: List<String>.from(json['flagged'] as List<dynamic>? ?? const []),
    );
  }

  @override
  List<Object?> get props => [outcome, message, flagged];
}
