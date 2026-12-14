class CompletionNotes {
  final String summary;
  final String issuesEncountered;
  final String additionalNotes;
  final String recommendedFollowUp;

  const CompletionNotes({
    this.summary = '',
    this.issuesEncountered = '',
    this.additionalNotes = '',
    this.recommendedFollowUp = '',
  });

  CompletionNotes copyWith({
    String? summary,
    String? issuesEncountered,
    String? additionalNotes,
    String? recommendedFollowUp,
  }) {
    return CompletionNotes(
      summary: summary ?? this.summary,
      issuesEncountered: issuesEncountered ?? this.issuesEncountered,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      recommendedFollowUp: recommendedFollowUp ?? this.recommendedFollowUp,
    );
  }
}
