/// Reads the markdown the admin's Quick Desk publishes for one day: the
/// stories, and the day's quiz. The format is shared with the student web app
/// (`current-affairs-day.ts`), so keep the two readers in step.
class DayStory {
  const DayStory({
    required this.title,
    required this.summary,
    required this.points,
    required this.more,
    required this.topics,
    required this.topicLabels,
    this.image,
    this.quickFacts,
  });

  final String title;
  final String summary;
  final List<String> points;
  final DayStoryImage? image;
  final DayStoryFacts? quickFacts;

  /// Background, why it matters and revision note, each with the label the
  /// editor's language uses.
  final List<DayStoryNote> more;
  final List<String> topics;
  final Map<String, String> topicLabels;

  String labelFor(String key) => topicLabels[key] ?? key;
}

class DayStoryImage {
  const DayStoryImage(this.url, this.caption, this.credit);

  final String url;
  final String caption;
  final String credit;
}

class DayStoryFacts {
  const DayStoryFacts(this.name, this.rows);

  final String name;
  final List<DayStoryNote> rows;
}

class DayStoryNote {
  const DayStoryNote(this.label, this.text);
  final String label;
  final String text;
}

class QuizQuestion {
  const QuizQuestion({
    required this.number,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.from,
  });

  final int number;
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
  final String from;
}

/// The day and kind of a Quick Desk resource.
class QuickDay {
  const QuickDay({required this.date, required this.quiz});

  /// `yyyy-MM-dd`.
  final String date;
  final bool quiz;
}

final _dayCode = RegExp(
  r'^CA-QUICK-(\d{4})(\d{2})(\d{2})(?:-(HI|PA))?(-QUIZ)?$',
);

/// The day and kind of a Quick Desk resource, or null for any other resource.
QuickDay? quickDay(String publicCode) {
  final match = _dayCode.firstMatch(publicCode);
  if (match == null) return null;
  return QuickDay(
    date: '${match[1]}-${match[2]}-${match[3]}',
    quiz: match[5] != null,
  );
}

const _tagLabels = {'Study tags', 'विषय टैग', 'ਵਿਸ਼ਾ ਟੈਗ'};
final _picture = RegExp(
  r'^!\[([^\]]*)\]\((https://[^)\s]+)(?:\s+"([^"]*)")?\)$',
);
final _factsHeading = RegExp(
  r'^>\s*\*\*(?:Quick facts|संक्षिप्त जानकारी|ਸੰਖੇਪ ਜਾਣਕਾਰੀ):\*\*\s*(.+)$',
);
final _factRow = RegExp(r'^>\s*([^:]+):\s*(.+)$');
final _answerLabel = RegExp(r'^\*\*(?:Answer|उत्तर|ਉੱਤਰ):\*\*');
final _blockSplit = RegExp(r'\n\s*\n');
final _chunkSplit = RegExp(r'\n\s*---+\s*\n');
final _whitespaceRun = RegExp(r'\s*\n\s*');

List<String> _blocksOf(String text) => text
    .replaceAll('\r\n', '\n')
    .split(_blockSplit)
    .map((block) => block.trim())
    .where((block) => block.isNotEmpty)
    .toList(growable: false);

List<DayStory> parseDay(String markdown) {
  final stories = <DayStory>[];
  for (final chunk in markdown.replaceAll('\r\n', '\n').split(_chunkSplit)) {
    var title = '';
    DayStoryImage? image;
    DayStoryFacts? quickFacts;
    final points = <String>[];
    final more = <DayStoryNote>[];
    final topics = <String>[];
    final topicLabels = <String, String>{};
    final summary = <String>[];

    for (final block in _blocksOf(chunk)) {
      final heading = RegExp(r'^##\s+(?:\d+\.\s*)?(.+)$').firstMatch(block);
      if (heading != null) {
        title = heading[1]!.trim();
        continue;
      }
      // Images and quick facts are metadata, not part of the story lead.
      if (block.startsWith('![')) {
        final picture = _picture.firstMatch(block);
        if (picture != null) {
          final url = Uri.tryParse(picture[2]!);
          if (url != null && url.host.isNotEmpty && url.userInfo.isEmpty) {
            image = DayStoryImage(
              picture[2]!,
              picture[1]!.trim(),
              (picture[3] ?? '').trim(),
            );
          }
        }
        continue;
      }
      if (block.startsWith('>')) {
        final lines = block.split('\n');
        final factsHeading = _factsHeading.firstMatch(lines.first.trim());
        if (factsHeading != null) {
          final rows = <DayStoryNote>[];
          for (final line in lines.skip(1)) {
            final row = _factRow.firstMatch(line.trim());
            if (row != null &&
                row[1]!.trim().isNotEmpty &&
                row[2]!.trim().isNotEmpty) {
              rows.add(DayStoryNote(row[1]!.trim(), row[2]!.trim()));
            }
          }
          if (rows.isNotEmpty) {
            quickFacts = DayStoryFacts(factsHeading[1]!.trim(), rows);
          }
          continue;
        }
      }
      if (block.contains('(topic:')) {
        for (final match in RegExp(
          r'\[([^\]]+)\]\(topic:([a-z_]+)\)',
        ).allMatches(block)) {
          topics.add(match[2]!);
          topicLabels[match[2]!] = match[1]!;
        }
        continue;
      }
      // The source link is not shown to readers.
      if (RegExp(r'^\[([^\]]+)\]\((https?://[^)\s]+)\)$').hasMatch(block)) {
        continue;
      }
      // Older articles carried their questions inline; the quiz has its own page.
      if (RegExp(r'^\*\*[^*]+\s\d+\.\*\*').hasMatch(block) ||
          RegExp(r'^[-*]\s+\([A-D]\)').hasMatch(block) ||
          _answerLabel.hasMatch(block)) {
        continue;
      }
      if (RegExp(r'^[-*]\s+').hasMatch(block)) {
        points.addAll(
          block
              .split('\n')
              .map((line) => line.replaceFirst(RegExp(r'^[-*]\s+'), '').trim())
              .where((line) => line.isNotEmpty),
        );
        continue;
      }
      if (RegExp(r'^\*\*[^*:]+\*\*$').hasMatch(block)) continue; // "Key facts"
      final quoted = RegExp(
        r'^>\s*\*\*([^*]+?):\*\*\s*([\s\S]*)$',
      ).firstMatch(block);
      if (quoted != null) {
        more.add(
          DayStoryNote(
            quoted[1]!.trim(),
            quoted[2]!.replaceAll(RegExp(r'\n>\s?'), ' ').trim(),
          ),
        );
        continue;
      }
      final labelled = RegExp(
        r'^\*\*([^*]+?):\*\*\s*([\s\S]*)$',
      ).firstMatch(block);
      if (labelled != null) {
        final label = labelled[1]!.trim();
        if (_tagLabels.contains(label)) continue;
        // A labelled paragraph before the bullets is the summary ("Why in
        // news"); after them it is extra reading.
        if (points.isEmpty && more.isEmpty && summary.isEmpty) {
          summary.add(labelled[2]!.trim());
        } else {
          more.add(
            DayStoryNote(
              label,
              labelled[2]!.replaceAll(_whitespaceRun, ' ').trim(),
            ),
          );
        }
        continue;
      }
      if (points.isEmpty && more.isEmpty) {
        summary.add(block.replaceAll(_whitespaceRun, ' '));
      }
    }

    if (title.isEmpty) continue;
    stories.add(
      DayStory(
        title: title,
        summary: summary.join(' '),
        points: points,
        more: more,
        topics: topics,
        topicLabels: topicLabels,
        image: image,
        quickFacts: quickFacts,
      ),
    );
  }
  return stories;
}

List<QuizQuestion> parseQuiz(String markdown) {
  final questions = <QuizQuestion>[];
  for (final chunk in markdown.replaceAll('\r\n', '\n').split(_chunkSplit)) {
    var number = 0;
    var question = '';
    final options = List<String?>.filled(4, null);
    var answer = -1;
    var explanation = '';
    var from = '';

    for (final block in _blocksOf(chunk)) {
      final asked = RegExp(r'^\*\*(\d+)\.\*\*\s*([\s\S]*)$').firstMatch(block);
      if (asked != null) {
        number = int.parse(asked[1]!);
        question = asked[2]!.replaceAll(_whitespaceRun, ' ').trim();
        continue;
      }
      if (RegExp(r'^[-*]\s+\([A-D]\)').hasMatch(block)) {
        for (final line in block.split('\n')) {
          final option = RegExp(
            r'^[-*]\s+\(([A-D])\)\s*(.*)$',
          ).firstMatch(line.trim());
          if (option != null) {
            options[option[1]!.codeUnitAt(0) - 65] = option[2]!.trim();
          }
        }
        continue;
      }
      final answered = RegExp(
        r'^\*\*(?:Answer|उत्तर|ਉੱਤਰ):\*\*\s*\(([A-D])\)\s*([\s\S]*)$',
      ).firstMatch(block);
      if (answered != null) {
        answer = answered[1]!.codeUnitAt(0) - 65;
        explanation = answered[2]!.replaceAll(_whitespaceRun, ' ').trim();
        continue;
      }
      final origin = RegExp(r'^\*([^*]+)\*$').firstMatch(block);
      if (origin != null) from = origin[1]!.trim();
    }

    if (question.isNotEmpty &&
        options.every((option) => option != null && option.isNotEmpty) &&
        answer >= 0) {
      questions.add(
        QuizQuestion(
          number: number == 0 ? questions.length + 1 : number,
          question: question,
          options: options.cast<String>(),
          answer: answer,
          explanation: explanation,
          from: from,
        ),
      );
    }
  }
  return questions;
}
