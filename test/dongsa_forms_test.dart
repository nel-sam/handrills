import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/lang_data/dongsa_group.dart';

void main() {
  Dongsa verb(String infinitive) =>
      dongsaBank.firstWhere((dongsa) => dongsa.infinitive == infinitive);

  Map<String, String> answers(String infinitive) => {
        for (final form in dongsaForms(verb(infinitive))) form.key: form.answer,
      };

  test('builds positive and negative forms for every tense', () {
    expect(answers('먹다'), {
      'present_positive': '먹어',
      'present_negative': '안 먹어',
      'past_positive': '먹었어',
      'past_negative': '안 먹었어',
      'future_positive': '먹을 거야',
      'future_negative': '안 먹을 거야',
      'propositive_positive': '먹자',
      'propositive_negative': '먹지 말자',
    });
  });

  test('puts 안 between the noun and 하다', () {
    final forms = answers('시작하다');
    expect(forms['present_negative'], '시작 안 해');
    expect(forms['past_negative'], '시작 안 했어');
    expect(forms['future_negative'], '시작 안 할 거야');
    expect(answers('하다')['present_negative'], '안 해');
  });

  test('uses the corrected irregular conjugations', () {
    expect(answers('끄다')['present_positive'], '꺼');
    expect(answers('끄다')['past_positive'], '껐어');
    expect(answers('끝나다')['future_positive'], '끝날 거야');
    expect(answers('열다')['present_positive'], '열어');
    expect(answers('듣다')['future_positive'], '들을 거야');
    expect(answers('듣다')['propositive_positive'], '듣자');
    expect(verb('듣다').group, DongsaGroup.dIrregular);
    expect(verb('걷다').group, DongsaGroup.dIrregular);
  });

  test('conjugates every stem-change group', () {
    expect(answers('돕다')['present_positive'], '도와');
    expect(answers('눕다')['future_positive'], '누울 거야');
    expect(answers('부르다')['past_positive'], '불렀어');
    expect(answers('고르다')['present_positive'], '골라');
    expect(answers('짓다')['present_positive'], '지어');
    expect(answers('낫다')['future_positive'], '나을 거야');
    expect(answers('쓰다')['past_positive'], '썼어');
    expect(answers('살다')['future_positive'], '살 거야');
    expect(answers('공부하다')['present_negative'], '공부 안 해');
    expect(answers('마시다')['present_positive'], '마셔');
  });

  test('every group has at least two verbs', () {
    for (final group in DongsaGroup.values) {
      expect(
        dongsaBank.where((verb) => verb.group == group).length,
        greaterThanOrEqualTo(2),
        reason: group.name,
      );
    }
  });

  test('accepts the answer with and without spaces, spaced first', () {
    final form = dongsaForms(verb('먹다'))
        .firstWhere((form) => form.key == 'future_negative');
    expect(dongsaCorrectValues(form), ['안 먹을 거야', '안먹을거야']);
  });

  test('every verb has eight forms with answers', () {
    for (final dongsa in dongsaBank) {
      final forms = dongsaForms(dongsa);
      expect(forms, hasLength(8), reason: dongsa.infinitive);
      expect(forms.every((form) => form.answer.isNotEmpty), isTrue);
    }
  });
}
