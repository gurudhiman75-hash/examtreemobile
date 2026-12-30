import '../domain/learn_practice_models.dart';

const englishVocabularyPracticeTopics = <LearnPracticeTopic>[
  LearnPracticeTopic(
    id: 'ENG-VOC-SYN',
    submoduleId: 'english-vocabulary',
    title: 'Synonyms',
    subtitle: 'Choose the word closest in meaning.',
    questionTarget: 20,
    practiceTags: ['english-eng004-synonyms-antonyms-v1', 'synonym'],
  ),
  LearnPracticeTopic(
    id: 'ENG-VOC-ANT',
    submoduleId: 'english-vocabulary',
    title: 'Antonyms',
    subtitle: 'Choose the word opposite in meaning.',
    questionTarget: 20,
    practiceTags: ['english-eng004-synonyms-antonyms-v1', 'antonym'],
  ),
  LearnPracticeTopic(
    id: 'ENG-VOC-IDIOM',
    submoduleId: 'english-vocabulary',
    title: 'Idioms & Phrases',
    subtitle: 'Practice meanings and phrase recognition.',
    questionTarget: 20,
    practiceTags: ['english-eng005-idioms-phrases-v1'],
  ),
  LearnPracticeTopic(
    id: 'ENG-VOC-OWS',
    submoduleId: 'english-vocabulary',
    title: 'One-word Substitution',
    subtitle: 'Choose the single word that matches the definition.',
    questionTarget: 20,
    practiceTags: ['english-eng006-one-word-substitution-v1'],
  ),
];

const upscLearnSubmoduleId = 'upsc-pcs';

/// Shown only when the server lists the `upsc` section as released.
const upscPracticeTopics = <LearnPracticeTopic>[
  LearnPracticeTopic(
    id: 'UPSC-LRN-POL',
    submoduleId: upscLearnSubmoduleId,
    title: 'Indian Polity',
    titleHi: 'भारतीय राजव्यवस्था',
    titlePa: 'ਭਾਰਤੀ ਰਾਜ-ਵਿਵਸਥਾ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-HIS',
    submoduleId: upscLearnSubmoduleId,
    title: 'Indian History',
    titleHi: 'भारतीय इतिहास',
    titlePa: 'ਭਾਰਤੀ ਇਤਿਹਾਸ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-WHI',
    submoduleId: upscLearnSubmoduleId,
    title: 'World History',
    titleHi: 'विश्व इतिहास',
    titlePa: 'ਵਿਸ਼ਵ ਇਤਿਹਾਸ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-GEO',
    submoduleId: upscLearnSubmoduleId,
    title: 'Indian Geography',
    titleHi: 'भारत का भूगोल',
    titlePa: 'ਭਾਰਤ ਦਾ ਭੂਗੋਲ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-WGE',
    submoduleId: upscLearnSubmoduleId,
    title: 'World Geography',
    titleHi: 'विश्व भूगोल',
    titlePa: 'ਵਿਸ਼ਵ ਭੂਗੋਲ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-ECO',
    submoduleId: upscLearnSubmoduleId,
    title: 'Indian Economy',
    titleHi: 'भारतीय अर्थव्यवस्था',
    titlePa: 'ਭਾਰਤੀ ਅਰਥਚਾਰਾ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-ENV',
    submoduleId: upscLearnSubmoduleId,
    title: 'Environment & Ecology',
    titleHi: 'पर्यावरण और पारिस्थितिकी',
    titlePa: 'ਵਾਤਾਵਰਨ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
  LearnPracticeTopic(
    id: 'UPSC-LRN-SCI',
    submoduleId: upscLearnSubmoduleId,
    title: 'Science & Technology',
    titleHi: 'विज्ञान और प्रौद्योगिकी',
    titlePa: 'ਵਿਗਿਆਨ ਅਤੇ ਤਕਨੀਕ',
    subtitle: 'UPSC & State PCS level',
    questionTarget: 20,
    practiceTags: [],
  ),
];

List<LearnPracticeTopic> learnPracticeTopicsForSubmodule(String submoduleId) {
  if (submoduleId == 'english-vocabulary') {
    return englishVocabularyPracticeTopics;
  }
  if (submoduleId == upscLearnSubmoduleId) return upscPracticeTopics;
  return const <LearnPracticeTopic>[];
}

LearnPracticeTopic? learnPracticeTopicById(String id) {
  for (final topic in [...englishVocabularyPracticeTopics, ...upscPracticeTopics]) {
    if (topic.id == id) return topic;
  }
  return null;
}
