enum PaymentCategory { emi, sip, insurance, subscription, other }

enum PaymentFrequency { monthly, quarterly, yearly }

class Payment {
  const Payment({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.frequency,
    required this.nextDueDate,
    required this.autoPayEnabled,
    this.notes = '',
  });

  final String id;
  final String name;
  final PaymentCategory category;
  final double amount;
  final PaymentFrequency frequency;
  final DateTime nextDueDate;
  final bool autoPayEnabled;
  final String notes;
}

extension PaymentCategoryLabel on PaymentCategory {
  String get label => switch (this) {
    PaymentCategory.emi => 'EMI',
    PaymentCategory.sip => 'SIP',
    PaymentCategory.insurance => 'Insurance',
    PaymentCategory.subscription => 'Subscription',
    PaymentCategory.other => 'Other',
  };
}

extension PaymentFrequencyLabel on PaymentFrequency {
  String get label => switch (this) {
    PaymentFrequency.monthly => 'Monthly',
    PaymentFrequency.quarterly => 'Quarterly',
    PaymentFrequency.yearly => 'Yearly',
  };
}
