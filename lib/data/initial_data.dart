import '../models/book_item.dart';
import 'gk_data.dart';
import 'grammar_sentences_data.dart';
import 'sentences_extra_data.dart';
import 'vocab_core_data.dart';
import 'vocab_extra_part1.dart';
import 'vocab_extra_part2.dart';

class InitialBookData {
  static List<BookItem> getAllItems() {
    return [
      ...VocabCoreData.getItems(),
      ...VocabExtraPart1.getItems(),
      ...VocabExtraPart2.getItems(),
      ...GkData.getItems(),
      ...GrammarSentencesData.getGrammarItems(),
      ...GrammarSentencesData.getSentenceItems(),
      ...SentencesExtraData.getItems(),
    ];
  }
}
