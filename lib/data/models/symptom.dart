/// Symptoms a user can report.
enum SymptomType {
  fever('Fever'),
  cough('Cough'),
  headache('Headache'),
  weakness('Weakness'),
  fatigue('Fatigue'),
  bodyPain('Body pain'),
  soreThroat('Sore throat'),
  nausea('Nausea'),
  other('Other');

  const SymptomType(this.label);
  final String label;
}

enum Severity {
  mild('Mild', 'Noticeable, daily life unaffected'),
  moderate('Moderate', 'Some daily activities affected'),
  severe('Severe', 'Unable to carry out daily activities');

  const Severity(this.label, this.hint);
  final String label;
  final String hint;
}

enum SymptomDuration {
  today('Today'),
  oneToTwoDays('1–2 days'),
  threeToFiveDays('3–5 days'),
  overWeek('Over a week');

  const SymptomDuration(this.label);
  final String label;
}
