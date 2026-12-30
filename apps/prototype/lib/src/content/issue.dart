import 'package:lookta_ui/lookta_ui.dart' show SpotInk;

import '../model.dart';
import 'photos.dart';

/// The sample issue. Written for the prototype.
abstract final class SampleIssue {
  static const number = 4;
  static const Bi title = (ar: 'وين أحطّه؟', en: 'Where do I put this?');
  static const Bi standfirst = (
    ar:
        'مدخل ضيّق، وجوال بلا مكان يشحن فيه، ومطبخ ما فيه ولا درج فاضي. '
        'عدد كامل عن الأشياء اللي تصنع مكان.',
    en:
        'A narrow hallway, a phone with nowhere to charge, a kitchen without '
        'one empty drawer. An issue about things that make room.',
  );
  static const Bi next = (
    ar: 'العدد الجاي الخميس 7 يناير.',
    en: 'The next one arrives on Thursday 7 January.',
  );
  static const coverFind = 'perch';

  static final stories = [
    Story(
      id: 'entry',
      interest: Interest.entry,
      title: (ar: 'أول متر في البيت', en: 'The first metre of home'),
      standfirst: (
        ar: 'كل شيء تشيله يطيح هنا. نعطيه مكان ينزل فيه بدل الأرض.',
        en:
            'Everything you carry gets dropped here. Give it somewhere to land '
            'that isn’t the floor.',
      ),
      photo: Photos.storyEntry,
      openerRatio: 4 / 5,
      minutes: 3,
      by: (ar: 'ريم', en: 'Reem'),
      passages: [
        (
          (
            ar:
                'المدخل أصغر غرفة في البيت وأكثرها شغل. تدخل وإيدينك مليانة، '
                'وأول سطح تشوفه هو اللي يفوز. لو ما فيه سطح، تفوز الأرض.\n\n'
                'ابدأ بالجدار قبل الأثاث. خط علّاقات واحد يرفع نص الزحمة عن '
                'الأرض، وما ياخذ منها شيء.',
            en:
                'The hallway is the smallest room in the house and the busiest. '
                'You come in with full hands, and the first surface you see '
                'wins. If there isn’t one, the floor wins.\n\n'
                'Start with the wall, not the furniture. One line of pegs lifts '
                'half the mess and costs no floor at all.',
          ),
          ['rail', 'hooks'],
        ),
        (
          (
            ar:
                'بعدها فكّر في الجلوس. ثلاثين ثانية تلبس فيها جزمتك تستاهل '
                'مقعد، وباقي اليوم يشيل الشنطة عنك.',
            en:
                'Then think about sitting. The thirty seconds it takes to put on '
                'your shoes deserve a seat, and for the rest of the day it holds '
                'your bag.',
          ),
          ['perch', 'branch'],
        ),
        (
          (
            ar: 'والباقي؟ سلّة. مو كل شيء يستاهل علّاقة باسمه.',
            en: 'And the rest? A basket. Not everything earns a hook of its own.',
          ),
          ['basket'],
        ),
      ],
      trails: ['under50', 'clever', 'light'],
    ),
    Story(
      id: 'desk',
      interest: Interest.desk,
      title: (
        ar: 'مكتب ما ينشاف فيه سلك',
        en: 'A desk with no cables in sight',
      ),
      standfirst: (
        ar: 'الأسلاك ما تختفي. بس تقدر تختار من وين تمرّ.',
        en: 'Cables never vanish. But you can choose which way they go.',
      ),
      photo: Photos.storyDesk,
      openerRatio: 4 / 3,
      minutes: 2,
      by: (ar: 'سامي', en: 'Sami'),
      passages: [
        (
          (
            ar:
                'المشكلة مو كثرة الأسلاك، المشكلة إن أطرافها تطيح. '
                'ثبّت الطرف وبتلاقي نص الشغل خلص.\n\n'
                'وبعدها ارفع الكهرب من تحت الطاولة إلى حافتها. '
                'ما راح تزحف على ركبك مرة ثانية.',
            en:
                'The trouble isn’t the number of cables. It is that their ends '
                'fall. Hold the end still and half the job is done.\n\n'
                'Then bring the sockets up from under the desk to its edge. You '
                'won’t have to crawl for them again.',
          ),
          ['cable', 'power'],
        ),
        (
          (
            ar:
                'الحين ارفع اللي باقي. الشاشة لمستوى عينك، '
                'والأدوات على الجدار. الطاولة الفاضية مو هدف، '
                'بس تخلّيك تبدأ أسرع.',
            en:
                'Now lift what’s left: the screen to your eyes, the tools to the '
                'wall. An empty desk isn’t the point, but it does make starting '
                'easier.',
          ),
          ['laptop', 'pegboard', 'arm_lamp'],
        ),
      ],
      trails: ['clever', 'under50', 'road'],
    ),
    Story(
      id: 'kitchen',
      interest: Interest.kitchen,
      title: (ar: 'المطبخ الصغير يكبر لفوق', en: 'Small kitchens grow upwards'),
      standfirst: (
        ar: 'ما عندك أدراج زيادة؟ عندك جدار.',
        en: 'No spare drawers? You have a wall.',
      ),
      photo: Photos.storyKitchen,
      openerRatio: 1,
      minutes: 2,
      by: (ar: 'ريم', en: 'Reem'),
      passages: [
        (
          (
            ar:
                'اللي تستخدمه كل يوم لازم ينشاف. واللي ينشاف لازم يكون حلو '
                'كفاية ما تبي تخبّيه.\n\n'
                'طلّع السكاكين من الدرج، والبهارات من أكياسها. '
                'فضيت لك مساحتين بدون ما تشتري خزانة.',
            en:
                'What you use daily should be in view, and what is in view should '
                'be good enough that you don’t want to hide it.\n\n'
                'Get the knives out of the drawer and the spices out of their '
                'bags. That is two spaces freed without buying a cabinet.',
          ),
          ['knife', 'jars'],
        ),
        (
          (
            ar: 'وآخر شبر على الرف خلّه لشيء حيّ، أو لشيء ريحته قهوة.',
            en:
                'Keep the last few inches of shelf for something alive, or '
                'something that smells of coffee.',
          ),
          ['planters', 'grinder'],
        ),
      ],
      trails: ['coffee', 'under50', 'light'],
    ),
  ];

  static const collections = [
    Collection(
      id: 'coffee',
      spot: SpotInk.caramel,
      title: (ar: 'قهوة البيت', en: 'Coffee at home'),
      note: (
        ar: 'أربع قطع، وصباح أبطأ شوي.',
        en: 'Four pieces, and a slightly slower morning.',
      ),
      finds: ['dripper', 'grinder', 'kettle', 'hourglass'],
    ),
    Collection(
      id: 'light',
      spot: SpotInk.sun,
      title: (ar: 'بعد المغرب', en: 'After sunset'),
      note: (
        ar: 'طفّ لمبة السقف وجرّب هذي.',
        en: 'Turn off the ceiling light and try these.',
      ),
      finds: ['mushroom', 'arm_lamp', 'incense', 'projector'],
    ),
    Collection(
      id: 'road',
      spot: SpotInk.teal,
      title: (ar: 'معك بالطريق', en: 'Out of the house'),
      note: (
        ar: 'خفيفة، وتتحمّل، وترجع معك.',
        en: 'Light, sturdy, and likely to come home with you.',
      ),
      finds: ['bottles', 'instant', 'radio', 'headphones', 'stool'],
    ),
    Collection(
      id: 'under50',
      spot: SpotInk.rose,
      title: (ar: 'أفكار صغيرة', en: 'Small ideas'),
      note: (ar: 'كلها بأقل من 60 ريال.', en: 'All of them under 60 riyals.'),
      finds: ['cable', 'hooks', 'incense', 'hourglass', 'basket', 'dripper'],
    ),
    Collection(
      id: 'clever',
      spot: SpotInk.violet,
      title: (ar: 'كيف ما فكّرنا فيها؟', en: 'Why didn’t we think of that?'),
      note: (
        ar: 'حلول شكلها عادي لين تجرّبها.',
        en: 'Fixes that look ordinary until you use them.',
      ),
      finds: ['knife', 'power', 'laptop', 'stool', 'cable'],
    ),
  ];

  static Collection collection(String id) =>
      collections.firstWhere((collection) => collection.id == id);

  static final archive = [
    PastIssue(
      3,
      (ar: 'قهوة ما تستعجل', en: 'Coffee, unhurried'),
      Photos.issueCoffee,
      'coffee',
    ),
    PastIssue(
      2,
      (ar: 'طفّ لمبة السقف', en: 'Turn off the big light'),
      Photos.issueLight,
      'light',
    ),
    PastIssue(
      1,
      (ar: 'اطلع من البيت', en: 'Go outside'),
      Photos.issueRoad,
      'road',
    ),
  ];
}
