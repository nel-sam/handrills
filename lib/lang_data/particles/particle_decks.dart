import 'package:nrs_flutter_lib/spotlight/model/n_spotlight_slide.dart';

/// The slides that teach 은/는 and 이/가, one deck per idea.
const particleDecks = [
  NSpotlightDeck('spotlight', [
    NSpotlightSlide(
      'spotlight_1',
      scenes: [NSpotlightScene.dim()],
      motion: NSpotlightMotion.enter,
      bubbles: [NSpotlightBubble.center('친구', 'spotlight_line_my_friend')],
    ),
    NSpotlightSlide(
      'spotlight_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.sweep,
      bubbles: [
        NSpotlightBubble.question('누가 달려요?', 'spotlight_line_who_runs'),
        NSpotlightBubble.pending
      ],
    ),
    NSpotlightSlide(
      'spotlight_3',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.question('누가 달려요?', 'spotlight_line_who_runs'),
        NSpotlightBubble.answer('친구{가} 달려요.', 'spotlight_line_friend_ga')
      ],
    ),
    NSpotlightSlide(
      'spotlight_4',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.fade,
      bubbles: [
        NSpotlightBubble.question('친구는 뭐 해요?', 'spotlight_line_friend_what'),
        NSpotlightBubble.pending
      ],
    ),
    NSpotlightSlide(
      'spotlight_5',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.lit(caption: '이/가')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer('친구{는} 달려요.', 'spotlight_line_friend_wa'),
        NSpotlightBubble.answer('친구{가} 달려요.', 'spotlight_line_friend_ga')
      ],
    ),
  ]),
  NSpotlightDeck('story', [
    NSpotlightSlide(
      'story_1',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('공원에 강아지{가} 있어요.', 'spotlight_line_dog_ga')
      ],
    ),
    NSpotlightSlide(
      'story_2',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.fade,
      bubbles: [
        NSpotlightBubble.answer('그 강아지{는} 커요.', 'spotlight_line_dog_wa')
      ],
    ),
    NSpotlightSlide(
      'story_3',
      scenes: [
        NSpotlightScene.lit(caption: '이/가'),
        NSpotlightScene.dim(caption: '은/는')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer('공원에 강아지{가} 있어요.', 'spotlight_line_dog_ga'),
        NSpotlightBubble.answer('그 강아지{는} 커요.', 'spotlight_line_dog_wa')
      ],
    ),
  ]),
  NSpotlightDeck('form', [
    NSpotlightSlide(
      'form_1',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer(
            '선생님{은} 책을 읽어요.', 'spotlight_line_teacher_reads'),
        NSpotlightBubble.answer('친구{는} 달려요.', 'spotlight_line_friend_wa')
      ],
    ),
    NSpotlightSlide(
      'form_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('선생님{이} 왔어요.', 'spotlight_line_teacher_came'),
        NSpotlightBubble.answer('친구{가} 왔어요.', 'spotlight_line_friend_came')
      ],
    ),
    NSpotlightSlide(
      'form_3',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.lit(caption: '이/가')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [NSpotlightBubble.answer('하늘{은} 파래요.', 'spotlight_line_sky')],
    ),
  ]),
  NSpotlightDeck('notice', [
    NSpotlightSlide(
      'notice_1',
      scenes: [NSpotlightScene(bright: 0.08, hasFigure: false)],
      motion: NSpotlightMotion.enter,
    ),
    NSpotlightSlide(
      'notice_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.sweep,
      bubbles: [NSpotlightBubble.answer('어, 비{가} 와요.', 'spotlight_line_rain')],
    ),
    NSpotlightSlide(
      'notice_3',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [NSpotlightBubble.answer('별{이} 보여요.', 'spotlight_line_stars')],
    ),
  ]),
  NSpotlightDeck('feeling', [
    NSpotlightSlide(
      'feeling_1',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('저는 강아지{가} 좋아요.', 'spotlight_line_like_dogs')
      ],
    ),
    NSpotlightSlide(
      'feeling_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('시간{이} 없어요.', 'spotlight_line_no_time')
      ],
    ),
    NSpotlightSlide(
      'feeling_3',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.lit(caption: '이/가')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer('코끼리{는} 코{가} 길어요.', 'spotlight_line_elephant')
      ],
    ),
  ]),
  NSpotlightDeck('moved', [
    NSpotlightSlide(
      'moved_1',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.enter,
      bubbles: [
        NSpotlightBubble.answer('오늘{은} 추워요.', 'spotlight_line_today_cold')
      ],
    ),
    NSpotlightSlide(
      'moved_2',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.fade,
      bubbles: [
        NSpotlightBubble.answer('한국에서{는} 지하철{이} 편해요.', 'spotlight_line_trains')
      ],
    ),
    NSpotlightSlide(
      'moved_3',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('술{은} 안 마셔요.', 'spotlight_line_no_alcohol')
      ],
    ),
  ]),
  NSpotlightDeck('contrast', [
    NSpotlightSlide(
      'contrast_1',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.dim(caption: '은/는')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer('커피{는} 마셔요.', 'spotlight_line_coffee'),
        NSpotlightBubble.answer('홍차{는} 안 마셔요.', 'spotlight_line_no_tea')
      ],
    ),
    NSpotlightSlide(
      'contrast_2',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.dim(caption: '은/는')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer(
            '커피{는} 마시지만 홍차{는} 안 마셔요.', 'spotlight_line_coffee_tea')
      ],
    ),
    NSpotlightSlide(
      'contrast_3',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.fade,
      bubbles: [
        NSpotlightBubble.answer('고기{는} 안 먹어요.', 'spotlight_line_no_meat')
      ],
    ),
  ]),
  NSpotlightDeck('pronoun', [
    NSpotlightSlide(
      'pronoun_1',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('{제가} 갈게요.', 'spotlight_line_i_go'),
        NSpotlightBubble.answer('{내가} 갈게.', 'spotlight_line_i_go_casual')
      ],
    ),
    NSpotlightSlide(
      'pronoun_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('{네가} 제일 빨라.', 'spotlight_line_you_fastest')
      ],
    ),
    NSpotlightSlide(
      'pronoun_3',
      scenes: [NSpotlightScene(bright: 0.25)],
      motion: NSpotlightMotion.fade,
      bubbles: [
        NSpotlightBubble.answer('{저는} 학생이에요.', 'spotlight_line_student')
      ],
    ),
  ]),
  NSpotlightDeck('clause', [
    NSpotlightSlide(
      'clause_1',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('{제가} 만든 음식', 'spotlight_line_food_i_made')
      ],
    ),
    NSpotlightSlide(
      'clause_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [
        NSpotlightBubble.answer('비{가} 오면 취소예요.', 'spotlight_line_if_rain')
      ],
    ),
    NSpotlightSlide(
      'clause_3',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.lit(caption: '이/가')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer(
            '이것{은} {제가} 만든 음식이에요.', 'spotlight_line_this_food')
      ],
    ),
  ]),
  NSpotlightDeck('who', [
    NSpotlightSlide(
      'who_1',
      scenes: [NSpotlightScene(bright: 0.08, hasFigure: false)],
      motion: NSpotlightMotion.enter,
      bubbles: [
        NSpotlightBubble.question('누가 갈 거예요?', 'spotlight_line_who_goes'),
        NSpotlightBubble.pending
      ],
    ),
    NSpotlightSlide(
      'who_2',
      scenes: [NSpotlightScene.lit()],
      motion: NSpotlightMotion.answer,
      bubbles: [NSpotlightBubble.answer('{제가} 갈게요.', 'spotlight_line_i_go')],
    ),
    NSpotlightSlide(
      'who_3',
      scenes: [
        NSpotlightScene.dim(caption: '은/는'),
        NSpotlightScene.lit(caption: '이/가')
      ],
      motion: NSpotlightMotion.settle,
      bubbles: [
        NSpotlightBubble.answer('{저는} 학생이에요.', 'spotlight_line_student'),
        NSpotlightBubble.answer('{제가} 갈게요.', 'spotlight_line_i_go')
      ],
    ),
  ]),
];
