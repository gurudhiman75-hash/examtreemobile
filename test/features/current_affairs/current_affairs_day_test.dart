import 'package:examtree/features/current_affairs/domain/current_affairs_day.dart';
import 'package:flutter_test/flutter_test.dart';

const dayMarkdown = '''
## 1. Scheme announced for farmers

**Why in news:** The government announced a new scheme.

**Key facts**

- First fact
- Second fact

> **Background:** Earlier schemes covered fewer farmers.

**Topics:** [National](topic:national) · [Economy & Banking](topic:economy_banking)

---

## 2. Final concludes

A plain summary paragraph.

- Only fact

**Study tags:** SSC · Banking

**Topics:** [Sports](topic:sports)
''';

const quizMarkdown = '''
**1.** Which body runs the scheme?

- (A) First
- (B) Second
- (C) Third
- (D) Fourth

**Answer:** (B) Because the second body owns it.

*Scheme announced for farmers*

---

**2.** An incomplete question

- (A) Only one option

**Answer:** (A) Nothing.
''';

void main() {
  test('reads quick desk day codes', () {
    final day = quickDay('CA-QUICK-20261203');
    expect(day?.date, '2026-12-03');
    expect(day?.quiz, isFalse);

    final hindiQuiz = quickDay('CA-QUICK-20261203-HI-QUIZ');
    expect(hindiQuiz?.date, '2026-12-03');
    expect(hindiQuiz?.quiz, isTrue);

    expect(quickDay('CA-WEEKLY-2026-48'), isNull);
    expect(quickDay('notes-polity'), isNull);
  });

  test('parses stories with summary, key facts, notes and topics', () {
    final stories = parseDay(dayMarkdown);

    expect(stories, hasLength(2));
    final first = stories.first;
    expect(first.title, 'Scheme announced for farmers');
    expect(first.summary, 'The government announced a new scheme.');
    expect(first.points, ['First fact', 'Second fact']);
    expect(first.more.single.label, 'Background');
    expect(first.more.single.text, 'Earlier schemes covered fewer farmers.');
    expect(first.topics, ['national', 'economy_banking']);
    expect(first.labelFor('economy_banking'), 'Economy & Banking');

    final second = stories.last;
    expect(second.summary, 'A plain summary paragraph.');
    expect(second.points, ['Only fact']);
    expect(second.topics, ['sports']);
    // Study tags are not shown as reading.
    expect(second.more, isEmpty);
    expect(second.image, isNull);
    expect(second.quickFacts, isNull);
  });

  test('keeps the lead after a live-format photo with no caption', () {
    const url = 'https://example.org/media%2Fphoto.jpg?alt=media&token=fixture';
    final story = parseDay('''
## 1. RBI policy update

![]($url)

**Why in news:** This is the lead.

- A key point
''').single;

    expect(story.image?.url, url);
    expect(story.image?.caption, isEmpty);
    expect(story.image?.credit, isEmpty);
    expect(story.summary, 'This is the lead.');
    expect(story.points, ['A key point']);
    expect(story.more, isEmpty);
  });

  test('reads credited images and localized quick-facts rows', () {
    for (final label in ['Quick facts', 'संक्षिप्त जानकारी', 'ਸੰਖੇਪ ਜਾਣਕਾਰੀ']) {
      final story = parseDay('''
## 1. Institution story

![Headquarters](https://example.org/photo.jpg "Author / Commons")

**Why in news:** This is the lead.

> **$label:** Institution
> Founded: 1935
> Headquarters: City

> **Background:** Extra reading.
''').single;

      expect(story.image?.caption, 'Headquarters');
      expect(story.image?.credit, 'Author / Commons');
      expect(story.summary, 'This is the lead.');
      expect(story.quickFacts?.name, 'Institution');
      expect(story.quickFacts?.rows.map((row) => row.label), [
        'Founded',
        'Headquarters',
      ]);
      expect(story.quickFacts?.rows.first.text, '1935');
      expect(story.more.single.text, 'Extra reading.');
    }
  });

  test('drops malformed or non-HTTPS picture markup without losing the lead', () {
    for (final picture in [
      '![](http://example.org/photo.jpg)',
      '![](https:///photo.jpg)',
      '![](https://person@example.org/photo.jpg)',
      '![caption](broken',
    ]) {
      final story = parseDay('''
## 1. Story

$picture

**Why in news:** This is the lead.
''').single;

      expect(story.image, isNull);
      expect(story.summary, 'This is the lead.');
    }
  });

  test('drops a chunk with no title', () {
    expect(parseDay('Just text with no heading.'), isEmpty);
    expect(parseDay(''), isEmpty);
  });

  test('parses complete quiz questions and skips incomplete ones', () {
    final questions = parseQuiz(quizMarkdown);

    expect(questions, hasLength(1));
    final question = questions.single;
    expect(question.number, 1);
    expect(question.question, 'Which body runs the scheme?');
    expect(question.options, ['First', 'Second', 'Third', 'Fourth']);
    expect(question.answer, 1);
    expect(question.explanation, 'Because the second body owns it.');
    expect(question.from, 'Scheme announced for farmers');
  });

  test('reads Hindi answer labels', () {
    final questions = parseQuiz('''
**1.** प्रश्न?

- (A) एक
- (B) दो
- (C) तीन
- (D) चार

**उत्तर:** (C) कारण।
''');
    expect(questions.single.answer, 2);
    expect(questions.single.explanation, 'कारण।');
  });
}
