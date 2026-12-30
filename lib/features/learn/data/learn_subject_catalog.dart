import 'package:flutter/material.dart';

import '../../preferences/domain/question_language.dart';

/// Text in the three question languages.
class LearnText {
  const LearnText(this.en, this.hi, this.pa);

  final String en;
  final String hi;
  final String pa;

  String of(QuestionLanguage language) => switch (language) {
    QuestionLanguage.english => en,
    QuestionLanguage.hindi => hi,
    QuestionLanguage.punjabi => pa,
  };
}

enum LearnSubjectContent { notesAndPractice, practice, comingSoon }

class LearnSubjectTile {
  const LearnSubjectTile({
    required this.id,
    required this.name,
    required this.icon,
    this.content = LearnSubjectContent.comingSoon,
  });

  final String id;
  final LearnText name;
  final IconData icon;
  final LearnSubjectContent content;

  bool get isOpen => content != LearnSubjectContent.comingSoon;
}

/// A subject moves from [LearnSubjectContent.comingSoon] only when students can
/// really open its chapters.
const learnGeneralKnowledgeSubjects = <LearnSubjectTile>[
  LearnSubjectTile(
    id: 'polity',
    name: LearnText('Polity', 'राजव्यवस्था', 'ਰਾਜ-ਵਿਵਸਥਾ'),
    icon: Icons.account_balance_outlined,
    content: LearnSubjectContent.notesAndPractice,
  ),
  LearnSubjectTile(
    id: 'history',
    name: LearnText('History', 'इतिहास', 'ਇਤਿਹਾਸ'),
    icon: Icons.hourglass_empty_rounded,
  ),
  LearnSubjectTile(
    id: 'geography',
    name: LearnText('Geography', 'भूगोल', 'ਭੂਗੋਲ'),
    icon: Icons.public_rounded,
  ),
  LearnSubjectTile(
    id: 'economy',
    name: LearnText('Economy', 'अर्थव्यवस्था', 'ਅਰਥਚਾਰਾ'),
    icon: Icons.bar_chart_rounded,
  ),
  LearnSubjectTile(
    id: 'science',
    name: LearnText('Science', 'विज्ञान', 'ਵਿਗਿਆਨ'),
    icon: Icons.science_outlined,
  ),
  LearnSubjectTile(
    id: 'environment',
    name: LearnText('Environment', 'पर्यावरण', 'ਵਾਤਾਵਰਨ'),
    icon: Icons.eco_outlined,
  ),
  LearnSubjectTile(
    id: 'world',
    name: LearnText('World GK', 'विश्व GK', 'ਵਿਸ਼ਵ GK'),
    icon: Icons.travel_explore_rounded,
  ),
  LearnSubjectTile(
    id: 'punjab',
    name: LearnText('Punjab GK', 'पंजाब GK', 'ਪੰਜਾਬ GK'),
    icon: Icons.place_outlined,
  ),
  LearnSubjectTile(
    id: 'computer',
    name: LearnText('Computer', 'कंप्यूटर', 'ਕੰਪਿਊਟਰ'),
    icon: Icons.computer_rounded,
  ),
];

const learnAptitudeSubjects = <LearnSubjectTile>[
  LearnSubjectTile(
    id: 'english',
    name: LearnText('English', 'अंग्रेज़ी', 'ਅੰਗਰੇਜ਼ੀ'),
    icon: Icons.translate_rounded,
    content: LearnSubjectContent.practice,
  ),
  LearnSubjectTile(
    id: 'maths',
    name: LearnText('Maths', 'गणित', 'ਗਣਿਤ'),
    icon: Icons.calculate_outlined,
  ),
  LearnSubjectTile(
    id: 'reasoning',
    name: LearnText('Reasoning', 'तर्कशक्ति', 'ਤਰਕ'),
    icon: Icons.lightbulb_outline_rounded,
  ),
];

/// Polity lessons in reading order, in short groups instead of one long list.
class LearnLessonGroup {
  const LearnLessonGroup(this.name, this.lessonNumbers);

  final LearnText name;
  final List<int> lessonNumbers;

  List<String> get lessonIds => [
    for (final number in lessonNumbers)
      'POL-LRN-${number.toString().padLeft(3, '0')}',
  ];
}

const polityLessonGroups = <LearnLessonGroup>[
  LearnLessonGroup(LearnText('Constitution', 'संविधान', 'ਸੰਵਿਧਾਨ'), [
    1,
    2,
    3,
    4,
    5,
    45,
    46,
  ]),
  LearnLessonGroup(
    LearnText('Rights and duties', 'अधिकार और कर्तव्य', 'ਅਧਿਕਾਰ ਅਤੇ ਫ਼ਰਜ਼'),
    [6, 7, 8, 9, 10, 11, 12, 13, 14],
  ),
  LearnLessonGroup(LearnText('Union government', 'संघ सरकार', 'ਕੇਂਦਰ ਸਰਕਾਰ'), [
    15,
    57,
    16,
    17,
    18,
    31,
  ]),
  LearnLessonGroup(LearnText('Parliament', 'संसद', 'ਸੰਸਦ'), [
    19,
    20,
    21,
    22,
    23,
    24,
    58,
    61,
  ]),
  LearnLessonGroup(LearnText('Courts', 'न्यायपालिका', 'ਅਦਾਲਤਾਂ'), [
    25,
    26,
    60,
    48,
  ]),
  LearnLessonGroup(LearnText('State government', 'राज्य सरकार', 'ਰਾਜ ਸਰਕਾਰ'), [
    32,
    33,
    34,
    35,
  ]),
  LearnLessonGroup(
    LearnText('Local government', 'स्थानीय सरकार', 'ਸਥਾਨਕ ਸਰਕਾਰ'),
    [37, 38, 55],
  ),
  LearnLessonGroup(
    LearnText(
      'Centre, States and Union Territories',
      'केंद्र, राज्य और केंद्र शासित प्रदेश',
      'ਕੇਂਦਰ, ਰਾਜ ਅਤੇ ਕੇਂਦਰ ਸ਼ਾਸਿਤ ਪ੍ਰਦੇਸ਼',
    ),
    [39, 40, 41, 42, 63, 47, 59, 62],
  ),
  LearnLessonGroup(
    LearnText(
      'Emergency and amendments',
      'आपातकाल और संशोधन',
      'ਐਮਰਜੈਂਸੀ ਅਤੇ ਸੋਧਾਂ',
    ),
    [43, 66, 44, 64, 65],
  ),
  LearnLessonGroup(LearnText('Elections', 'चुनाव', 'ਚੋਣਾਂ'), [28, 50, 49]),
  LearnLessonGroup(
    LearnText(
      'Commissions and other bodies',
      'आयोग और अन्य संस्थाएँ',
      'ਕਮਿਸ਼ਨ ਅਤੇ ਹੋਰ ਸੰਸਥਾਵਾਂ',
    ),
    [27, 29, 36, 30, 51, 52, 53, 54, 67],
  ),
  LearnLessonGroup(LearnText('More Articles', 'अन्य अनुच्छेद', 'ਹੋਰ ਅਨੁਛੇਦ'), [
    56,
  ]),
];
