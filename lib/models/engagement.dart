/// What the worker agreed with one employer: the payload of an
/// `engagement_terms` event. The keys are also the cache's column names.
class Terms {
  const Terms({
    required this.employerName,
    this.employerPhone,
    this.state = 'TN',
    required this.zone,
    required this.jobCategory,
    required this.job,
    required this.agreedWagePaise,
    required this.wagePeriod,
    required this.payFrequency,
    required this.startDate,
  });

  factory Terms.fromMap(Map<String, Object?> m) => Terms(
    employerName: m['employer_name'] as String,
    employerPhone: m['employer_phone'] as String?,
    state: m['state'] as String,
    zone: m['zone'] as String,
    jobCategory: m['job_category'] as String,
    job: m['job'] as String,
    agreedWagePaise: m['agreed_wage_paise'] as int,
    wagePeriod: m['wage_period'] as String,
    payFrequency: m['pay_frequency'] as String,
    startDate: m['start_date'] as String,
  );

  final String employerName;
  final String? employerPhone;
  final String state;
  final String zone; // TN: A | B | C | D
  final String jobCategory; // construction | domestic_work | shops
  final String job; // job title code, e.g. mason, shop_assistant (D27)
  final int agreedWagePaise;
  final String wagePeriod; // hour | day | month
  final String payFrequency; // daily | weekly | monthly
  final String startDate; // yyyy-MM-dd, local date

  Map<String, dynamic> toMap() => {
    'employer_name': employerName,
    'employer_phone': ?employerPhone,
    'state': state,
    'zone': zone,
    'job_category': jobCategory,
    'job': job,
    'agreed_wage_paise': agreedWagePaise,
    'wage_period': wagePeriod,
    'pay_frequency': payFrequency,
    'start_date': startDate,
  };
}

/// One row of the engagement cache (D15).
class Engagement {
  const Engagement({
    required this.id,
    required this.myRole,
    required this.status,
    required this.terms,
  });

  factory Engagement.fromRow(Map<String, Object?> r) => Engagement(
    id: r['id'] as String,
    myRole: r['my_role'] as String,
    status: r['status'] as String,
    terms: Terms.fromMap(r),
  );

  final String id;
  final String myRole; // worker | employer | mediator
  final String status; // draft | confirmed | ended
  final Terms terms;
}