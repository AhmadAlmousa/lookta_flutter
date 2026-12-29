import 'package:flutter/widgets.dart';

import '../model.dart';
import 'photos.dart';

const Bi _reem = (ar: 'ريم', en: 'Reem');
const Bi _sami = (ar: 'سامي', en: 'Sami');

const Bi _material = (ar: 'الخامة', en: 'Material');
const Bi _size = (ar: 'المقاس', en: 'Size');
const Bi _weight = (ar: 'الوزن', en: 'Weight');
const Bi _colours = (ar: 'الألوان', en: 'Colours');
const Bi _powerBy = (ar: 'التشغيل', en: 'Power');
const Bi _fixing = (ar: 'التثبيت', en: 'Fixing');
const Bi _holds = (ar: 'يتحمّل', en: 'Holds');

/// A figure that reads the same in both languages apart from its unit.
Bi _same(String text) => (
  ar: _units.entries.fold(
    text.replaceAll(',', '،'),
    (words, unit) => words.replaceAll(RegExp('\\b${unit.key}\\b'), unit.value),
  ),
  en: text,
);

const _units = {
  'cm': 'سم',
  'mm': 'مم',
  'kg': 'كجم',
  'g': 'جم',
  'ml': 'مل',
  'L': 'لتر',
  'V': 'فولت',
  'W': 'واط',
  'Bluetooth': 'بلوتوث',
};

/// Sample finds. Every figure here is invented for the prototype.
final List<Find> sampleFinds = [
  Find(
    id: 'perch',
    title: (ar: 'مقعد المدخل', en: 'The hallway perch'),
    line: (
      ar: 'مكان للشنطة قبل ما توصل الأرض.',
      en: 'Somewhere for the bag before it hits the floor.',
    ),
    why: (
      ar:
          'عرضه أقل من نص متر، فيدخل في زاوية ما كان لها فايدة. '
          'تجلس عليه وأنت تلبس، وباقي اليوم يشيل الشنطة.',
      en:
          'It is under half a metre wide, so it fits a corner that was doing '
          'nothing. You sit to put your shoes on. The rest of the day it holds '
          'the bag.',
    ),
    detail: const Rect.fromLTRB(.40, .53, .80, .74),
    detailNote: (
      ar: 'السطح مقعّر شوي من الوسط، فما تنزلق الشنطة.',
      en: 'The seat dips slightly in the middle, so a bag stays put.',
    ),
    photos: [Photos.cover],
    price: 214,
    interests: [Interest.entry],
    feedback: 95,
    orders: 312,
    rating: 4.6,
    reviews: 184,
    curator: 4.5,
    attributes: [
      (_material, (ar: 'قماش بوكليه على خشب', en: 'Bouclé over wood')),
      (_size, _same('46 × 34 × 42 cm')),
      (_weight, _same('5.2 kg')),
      (_colours, (ar: 'عاجي، رملي، فحمي', en: 'Ivory, sand, charcoal')),
    ],
    by: _reem,
    age: 0,
  ),
  Find(
    id: 'rail',
    title: (ar: 'علّاقة بخمسة أوتاد', en: 'Five-peg rail'),
    line: (
      ar: 'خط واحد على الجدار يشيل عبايات البيت كلها.',
      en: 'One line on the wall that takes everyone’s coats.',
    ),
    why: (
      ar:
          'الأوتاد مايلة لفوق، فالشيء الثقيل يثبت بدل ما يزحف. '
          'وطولها يكفي شخصين بدون زحمة.',
      en:
          'The pegs tilt upwards, so heavy things settle instead of creeping '
          'off. It is long enough for two people without a crowd.',
    ),
    detail: const Rect.fromLTRB(.36, .44, .82, .54),
    detailNote: (
      ar: 'براغي التعليق مخفية ورا الخشب، ومعها مثبّتات للجبس.',
      en:
          'The screws hide behind the wood, and plasterboard anchors come '
          'with it.',
    ),
    photos: [Photos.rail],
    price: 68.5,
    interests: [Interest.entry, Interest.clever],
    feedback: 97,
    orders: 1240,
    rating: 4.8,
    reviews: 932,
    curator: 4.6,
    attributes: [
      (_material, (ar: 'خشب جوز', en: 'Walnut')),
      (_size, _same('60 × 7 × 6 cm')),
      (_holds, _same('12 kg')),
      (_fixing, (ar: 'برغيان، والعدّة معها', en: 'Two screws, included')),
    ],
    by: _reem,
    age: 2,
    aspectRatio: 1,
  ),
  Find(
    id: 'hooks',
    title: (ar: 'لوح بعلّاقتين', en: 'Two-hook plaque'),
    line: (
      ar: 'للمفاتيح والسلسلة، في مكان ما تنساه.',
      en: 'For keys and a lead, where you can’t miss them.',
    ),
    why: (
      ar:
          'صغير لدرجة إنه يركب جنب الباب مباشرة. '
          'هذا اللي يخلّي المفاتيح ترجع مكانها كل يوم.',
      en:
          'It is small enough to hang right beside the door, and that is what '
          'gets the keys back to the same place every day.',
    ),
    detail: const Rect.fromLTRB(.24, .47, .58, .65),
    detailNote: (
      ar: 'راس العلّاقة عريض، فالحلقة ما تطيح لو انسحبت.',
      en: 'The hook ends wide, so a ring won’t slip off when it is tugged.',
    ),
    photos: [Photos.hooks, Photos.hooksB],
    price: 31,
    interests: [Interest.entry, Interest.clever],
    feedback: 94,
    orders: 508,
    rating: 4.5,
    reviews: 221,
    curator: 4.1,
    attributes: [
      (_material, (ar: 'خشب مدهون ومعدن', en: 'Painted wood, metal')),
      (_size, _same('18 × 18 cm')),
      (_holds, _same('3 kg')),
    ],
    by: _sami,
    age: 5,
  ),
  Find(
    id: 'branch',
    title: (ar: 'شمّاعة على شكل غصن', en: 'Branch coat stand'),
    line: (
      ar: 'تاخذ من الأرض مساحة صحن.',
      en: 'It takes up as much floor as a dinner plate.',
    ),
    why: (
      ar:
          'أغلب الشمّاعات تحتاج زاوية كاملة. هذي عمود واحد، '
          'وفروعها على ارتفاعات مختلفة، فالصغار يوصلون لها بعد.',
      en:
          'Most coat stands want a whole corner. This one is a single pole, and '
          'its branches sit at different heights, so children reach it too.',
    ),
    detail: const Rect.fromLTRB(.34, .16, .60, .36),
    detailNote: (
      ar: 'الفروع تنفكّ باليد، فترتّبها على حسب اللي تعلّقه.',
      en: 'The branches unscrew by hand, so you can space them to suit.',
    ),
    photos: [Photos.coatstand],
    price: 149,
    interests: [Interest.entry],
    feedback: 92,
    orders: 187,
    rating: 4.4,
    reviews: 96,
    curator: 4.3,
    attributes: [
      (_material, (ar: 'خشب زان', en: 'Beech')),
      (_size, _same('172 × 32 cm')),
      (_weight, _same('3.8 kg')),
    ],
    by: _reem,
    age: 9,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'basket',
    title: (ar: 'سلّة منسوجة بمقبضين', en: 'Two-handled basket'),
    line: (
      ar: 'زرع اليوم، وأحذية الضيوف بكرة.',
      en: 'A plant today, guests’ shoes tomorrow.',
    ),
    why: (
      ar:
          'تقدر تشيلها وهي مليانة، لأن المقابض جزء من النسيج '
          'مو ملصوقة عليه.',
      en:
          'You can lift it full. The handles are part of the weave, not glued '
          'on top of it.',
    ),
    detail: const Rect.fromLTRB(.42, .45, .84, .67),
    detailNote: (
      ar: 'المقبض يلفّ تحت الحافة ويرجع، وهنا السلال الرخيصة تنقطع.',
      en:
          'The handle wraps under the rim and back. That is where cheap '
          'baskets tear.',
    ),
    photos: [Photos.basket],
    price: 57,
    interests: [Interest.entry, Interest.kitchen],
    feedback: 96,
    orders: 641,
    rating: 4.7,
    reviews: 402,
    curator: 4.2,
    attributes: [
      (_material, (ar: 'عشب بحري', en: 'Seagrass')),
      (_size, _same('32 × 30 cm')),
      (_weight, _same('0.7 kg')),
    ],
    by: _reem,
    age: 6,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'pegboard',
    title: (ar: 'لوح مثقّب للجدار', en: 'Wall pegboard'),
    line: (
      ar: 'كل اللي على المكتب، بس واقف.',
      en: 'Everything on your desk, standing up.',
    ),
    why: (
      ar:
          'ترتيبه يتغيّر معك. اليوم أقلام وسماعة، وبعد شهر نبتة ورفّ، '
          'وبدون ثقب جديد في الجدار.',
      en:
          'It changes with you: pens and headphones now, a plant and a shelf '
          'next month, and no new holes in the wall.',
    ),
    detail: const Rect.fromLTRB(.18, .30, .50, .58),
    detailNote: (
      ar: 'الفتحات طولية، فالعلّاقات تقفل بدل ما تدور.',
      en: 'The slots are oblong, so the hooks lock instead of spinning.',
    ),
    photos: [Photos.pegboard, Photos.pegboardB, Photos.pegboardC],
    price: 96,
    interests: [Interest.desk, Interest.clever],
    feedback: 96,
    orders: 874,
    rating: 4.7,
    reviews: 510,
    curator: 4.7,
    attributes: [
      (_material, (ar: 'فولاذ مطلي', en: 'Powder-coated steel')),
      (_size, _same('56 × 56 cm')),
      (_holds, _same('10 kg')),
      (_fixing, (ar: 'أربعة براغي', en: 'Four screws')),
    ],
    by: _sami,
    age: 1,
  ),
  Find(
    id: 'cable',
    title: (ar: 'لفّافة كيبل', en: 'Cable keeper'),
    line: (
      ar: 'الشاحن ما يطيح ورا الطاولة مرة ثانية.',
      en: 'Your charger stops falling behind the desk.',
    ),
    why: (
      ar:
          'قطعة وحدة بدون أجزاء. تلفّ الزايد وتترك طرف الشاحن برّا، '
          'وتلصقها وين ما تحتاج.',
      en:
          'One piece, no parts. Wind up the slack, leave the end out and stick '
          'it where you need it.',
    ),
    detail: const Rect.fromLTRB(.38, .06, .70, .66),
    detailNote: (
      ar: 'الشقّ يمسك السلك من رقبته، فما ينسحب لما تفصل الجوال.',
      en: 'The slit grips the cable at the neck, so it stays when you unplug.',
    ),
    photos: [Photos.cable],
    price: 14.5,
    interests: [Interest.desk, Interest.clever],
    feedback: 98,
    orders: 3105,
    rating: 4.8,
    reviews: 2210,
    curator: 4.4,
    attributes: [
      (_material, (ar: 'سيليكون', en: 'Silicone')),
      (_size, _same('6 × 4 cm')),
      (_fixing, (ar: 'لاصق ينشال', en: 'Removable adhesive')),
    ],
    by: _sami,
    age: 4,
    aspectRatio: 1,
  ),
  Find(
    id: 'power',
    title: (ar: 'موزّع كهرب بمشبك', en: 'Clamp-on power strip'),
    line: (
      ar: 'الأفياش على حافة الطاولة، مو تحتها.',
      en: 'Sockets on the edge of the desk, not under it.',
    ),
    why: (
      ar:
          'يمسك حافة الطاولة بدون برغي، وفيه USB، '
          'فتستغني عن راسين شحن.',
      en:
          'It clamps on without a screw, and the USB ports replace two '
          'chargers.',
    ),
    detail: const Rect.fromLTRB(.20, .50, .94, .74),
    detailNote: (
      ar: 'تأكّد من نوع الفيش قبل الطلب. اللي في الصورة أمريكي.',
      en: 'Check the plug type before ordering. The one shown is American.',
    ),
    photos: [Photos.power],
    price: 88,
    interests: [Interest.desk, Interest.clever],
    feedback: 93,
    orders: 455,
    rating: 4.5,
    reviews: 268,
    curator: 4.0,
    attributes: [
      (_powerBy, (ar: '4 أفياش و2 USB', en: '4 sockets, 2 USB')),
      (_size, _same('32 × 6 × 5 cm')),
      (_fixing, (ar: 'مشبك حتى 4 سم', en: 'Clamp, up to 4 cm')),
    ],
    by: _sami,
    age: 11,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'laptop',
    title: (ar: 'حامل لابتوب بلا أجزاء', en: 'One-piece laptop stand'),
    line: (
      ar: 'يرفع الشاشة لعينك، وينضغط في الشنطة.',
      en: 'Lifts the screen to your eyes, flattens into a bag.',
    ),
    why: (
      ar:
          'الرقبة تتعب من الشاشة الواطية. هذا يرفعها شبر، '
          'وما فيه مفصل يرتخي مع الوقت.',
      en:
          'A low screen is hard on the neck. This raises it a hand’s width and '
          'has no hinge to work loose.',
    ),
    detail: const Rect.fromLTRB(.20, .54, .74, .88),
    detailNote: (
      ar: 'مثلث واحد من المعدن، والحافة المطوية هي اللي تمسك الجهاز.',
      en: 'A single metal triangle. The folded lip is what holds the laptop.',
    ),
    photos: [Photos.laptop, Photos.laptopB],
    price: 72,
    interests: [Interest.desk],
    feedback: 97,
    orders: 1688,
    rating: 4.8,
    reviews: 1204,
    curator: 4.6,
    attributes: [
      (_material, (ar: 'ألمنيوم', en: 'Aluminium')),
      (_size, _same('24 × 22 cm')),
      (_weight, _same('0.6 kg')),
    ],
    by: _sami,
    age: 3,
    aspectRatio: 1,
  ),
  Find(
    id: 'arm_lamp',
    title: (ar: 'لمبة مكتب بذراع', en: 'Jointed desk lamp'),
    line: (
      ar: 'الضوء على الورقة، مو في عينك.',
      en: 'Light on the page, not in your eyes.',
    ),
    why: (
      ar:
          'لونها يرتّب المكتب حولها. ونورها حلقة، '
          'فما يطلع لإيدك ظل وأنت تكتب.',
      en:
          'The colour organises the desk around it. The light is a ring, so your '
          'hand casts no shadow as you write.',
    ),
    detail: const Rect.fromLTRB(.26, .12, .48, .34),
    detailNote: (
      ar: 'المفصل ينشدّ بالإصبع، بدون عدّة.',
      en: 'The joint tightens with a finger. No tools.',
    ),
    photos: [Photos.armLamp],
    price: 163,
    interests: [Interest.desk, Interest.evening],
    feedback: 95,
    orders: 390,
    rating: 4.6,
    reviews: 177,
    curator: 4.6,
    attributes: [
      (_powerBy, _same('USB-C, 8 W')),
      (_size, _same('45 × 18 cm')),
      (_colours, (ar: 'برتقالي، أسود', en: 'Orange, black')),
    ],
    by: _sami,
    age: 7,
    aspectRatio: 1,
  ),
  Find(
    id: 'knife',
    title: (ar: 'حامل سكاكين مفتوح', en: 'Open knife stand'),
    line: (
      ar: 'تشوف السكين قبل ما تسحبها.',
      en: 'You see the knife before you pull it.',
    ),
    why: (
      ar:
          'البلوك المقفل يجمع رطوبة وفتات. هذا مفتوح، '
          'فينشف وينظف بمسحة وحدة.',
      en:
          'A closed block collects damp and crumbs. This one is open, so it '
          'dries, and one wipe cleans it.',
    ),
    detail: const Rect.fromLTRB(.20, .34, .67, .53),
    detailNote: (
      ar: 'مغناطيس مخفي ورا الخشب، فالنصل ما يحتكّ بشيء.',
      en: 'A magnet sits behind the wood, so the blade rubs on nothing.',
    ),
    photos: [Photos.knife, Photos.knifeB],
    price: 118,
    interests: [Interest.kitchen, Interest.clever],
    feedback: 96,
    orders: 276,
    rating: 4.7,
    reviews: 143,
    curator: 4.8,
    attributes: [
      (_material, (ar: 'فولاذ وبامبو', en: 'Steel and bamboo')),
      (_size, _same('30 × 24 × 10 cm')),
      (_weight, _same('1.9 kg')),
    ],
    by: _reem,
    age: 2,
    aspectRatio: 1,
  ),
  Find(
    id: 'jars',
    title: (ar: 'مرطبانات للرف', en: 'Shelf jars'),
    line: (ar: 'نفس الغطا، ومقاسات مختلفة.', en: 'One lid size, several jars.'),
    why: (
      ar: 'الغطا واحد لكل المقاسات. ما عاد فيه درج كامل من أغطية يتيمة.',
      en: 'The same lid fits every size. No more drawer of orphaned lids.',
    ),
    detail: const Rect.fromLTRB(.20, .46, .62, .88),
    detailNote: (
      ar: 'مكان الليبل أملس، فينشال بدون ما يترك أثر.',
      en: 'The label panel is smooth, so labels peel off clean.',
    ),
    photos: [Photos.jars],
    price: 49,
    interests: [Interest.kitchen, Interest.coffee],
    feedback: 95,
    orders: 1022,
    rating: 4.6,
    reviews: 655,
    curator: 4.2,
    attributes: [
      (_material, (ar: 'زجاج ومعدن', en: 'Glass and metal')),
      (_size, _same('250 / 500 / 750 ml')),
      ((ar: 'العدد', en: 'Set of'), _same('6')),
    ],
    by: _reem,
    age: 8,
    aspectRatio: 1,
  ),
  Find(
    id: 'grinder',
    title: (ar: 'مطحنة قهوة يدوية', en: 'Hand coffee grinder'),
    line: (
      ar: 'دقيقة شغل، وريحة تصحّي البيت.',
      en: 'A minute’s work that wakes the house.',
    ),
    why: (
      ar:
          'تدخل الدرج، وما تصحّي أحد. '
          'والطحنة تتغيّر بلفّة، من التركي إلى الفلتر.',
      en:
          'It lives in a drawer and wakes nobody. One twist takes the grind from '
          'Turkish to filter.',
    ),
    detail: const Rect.fromLTRB(.42, .34, .76, .56),
    detailNote: (
      ar: 'الذراع تنفكّ وتنطوي على الجسم، فتاخذ نص مكانها.',
      en: 'The arm comes off and folds along the body, halving its size.',
    ),
    photos: [Photos.grinder],
    price: 132,
    interests: [Interest.coffee, Interest.kitchen, Interest.road],
    feedback: 97,
    orders: 960,
    rating: 4.8,
    reviews: 744,
    curator: 4.7,
    attributes: [
      (_material, (ar: 'فولاذ وألمنيوم', en: 'Steel, aluminium')),
      ((ar: 'السعة', en: 'Capacity'), _same('25 g')),
      (_weight, _same('0.5 kg')),
    ],
    by: _reem,
    age: 12,
  ),
  Find(
    id: 'planters',
    title: (ar: 'حوضين صغار', en: 'A pair of small pots'),
    line: (
      ar: 'نعناع وريحان، على بعد خطوة من القدر.',
      en: 'Mint and basil, one step from the pan.',
    ),
    why: (
      ar:
          'عرضهم يناسب رف البهارات. زرعة تنقص منها كل يوم، '
          'أحسن من ربطة تذبل في الثلاجة.',
      en:
          'They fit a spice shelf. A plant you pick from daily beats a bunch '
          'wilting in the fridge.',
    ),
    detail: const Rect.fromLTRB(.19, .50, .59, .75),
    detailNote: (
      ar: 'في القاع فتحة تصريف، والصحن جزء من الحوض.',
      en: 'There is a drainage hole, and the saucer is built in.',
    ),
    photos: [Photos.planters],
    price: 38,
    interests: [Interest.kitchen, Interest.desk],
    feedback: 93,
    orders: 344,
    rating: 4.5,
    reviews: 150,
    curator: 4.0,
    attributes: [
      (_material, (ar: 'سيراميك', en: 'Ceramic')),
      (_size, _same('11 × 10 cm')),
      ((ar: 'العدد', en: 'Set of'), _same('2')),
    ],
    by: _reem,
    age: 10,
    aspectRatio: 1,
  ),
  Find(
    id: 'dripper',
    title: (ar: 'قمع تقطير بأضلاع', en: 'Ribbed coffee dripper'),
    line: (
      ar: 'الأضلاع مو زينة. هي اللي تضبط النزول.',
      en: 'The ribs aren’t decoration. They set the pace.',
    ),
    why: (
      ar:
          'أرخص طريقة تحسّن قهوة البيت. '
          'أرضيته مسطّحة، فتسامحك لو صبّيت بسرعة.',
      en:
          'The cheapest way to improve coffee at home. The flat base forgives a '
          'hurried pour.',
    ),
    detail: const Rect.fromLTRB(.10, .27, .50, .55),
    detailNote: (
      ar: 'كل ضلع يبعد الفلتر عن الجدار، فالهوا يطلع والموية تنزل.',
      en: 'Each rib holds the paper off the wall: air escapes, water falls.',
    ),
    photos: [Photos.dripper],
    price: 44,
    interests: [Interest.coffee, Interest.kitchen],
    feedback: 98,
    orders: 1377,
    rating: 4.9,
    reviews: 1090,
    curator: 4.8,
    attributes: [
      (_material, (ar: 'سيراميك', en: 'Ceramic')),
      ((ar: 'السعة', en: 'Makes'), (ar: '1 إلى 4 أكواب', en: '1 to 4 cups')),
      (_colours, (ar: 'أبيض، أسود', en: 'White, black')),
    ],
    by: _reem,
    age: 21,
  ),
  Find(
    id: 'kettle',
    title: (ar: 'غلّاية برقبة طويلة', en: 'Gooseneck kettle'),
    line: (
      ar: 'خيط موية رفيع، ويروح وين ما تبي.',
      en: 'A thin stream that goes where you point it.',
    ),
    why: (
      ar:
          'الرقبة الطويلة تبطّئ الصبّ عنك. '
          'وشكلها هادي كفاية تتركها على الطاولة.',
      en:
          'The long neck slows the pour for you, and it is quiet enough to leave '
          'out on the counter.',
    ),
    detail: const Rect.fromLTRB(.20, .34, .46, .78),
    detailNote: (
      ar: 'فتحة الصبّ أضيق من القاعدة، وهذا اللي يثبّت الخيط.',
      en: 'The spout narrows from its base. That keeps the stream steady.',
    ),
    photos: [Photos.kettle],
    price: 189,
    interests: [Interest.coffee, Interest.kitchen],
    feedback: 95,
    orders: 418,
    rating: 4.6,
    reviews: 233,
    curator: 4.4,
    attributes: [
      (_powerBy, _same('220 V, 1000 W')),
      ((ar: 'السعة', en: 'Capacity'), _same('0.8 L')),
      (_colours, (ar: 'أبيض، أسود', en: 'White, black')),
    ],
    by: _reem,
    age: 24,
    aspectRatio: 1,
  ),
  Find(
    id: 'hourglass',
    title: (ar: 'ساعة رملية', en: 'Sand timer'),
    line: (
      ar: 'مؤقّت بدون إشعار ولا رنّة.',
      en: 'A timer with no alert and no ring.',
    ),
    why: (
      ar:
          'للشاي، أو لعشر دقايق بدون جوال. '
          'تشوف الوقت يمشي بدل ما ينبّهك إنه خلص.',
      en:
          'For tea, or ten minutes off your phone. You watch time pass instead '
          'of being told it’s up.',
    ),
    detail: const Rect.fromLTRB(.34, .49, .68, .67),
    detailNote: (
      ar: 'الوقت تقريبي. الفرق ممكن يوصل نص دقيقة.',
      en: 'It’s approximate. Expect it to be out by up to half a minute.',
    ),
    photos: [Photos.hourglass],
    price: 27,
    interests: [Interest.coffee, Interest.desk],
    feedback: 94,
    orders: 233,
    rating: 4.4,
    reviews: 118,
    curator: 4.1,
    attributes: [
      (_material, (ar: 'زجاج', en: 'Glass')),
      (_size, _same('13 × 6 cm')),
      ((ar: 'المدة', en: 'Duration'), (ar: '10 دقايق', en: '10 minutes')),
    ],
    by: _sami,
    age: 40,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'mushroom',
    title: (ar: 'لمبة الفطر', en: 'Mushroom lamp'),
    line: (
      ar: 'نور ينزل على الطاولة، وما يوصل عينك.',
      en: 'Light that falls on the table and spares your eyes.',
    ),
    why: (
      ar:
          'القبّة تغطّي اللمبة كاملة، فما تشوف إلا النور. '
          'هذي أول قطعة أغيّرها في أي غرفة إضاءتها قاسية.',
      en:
          'The dome hides the bulb, so all you see is light. In a harshly lit '
          'room, this is the first thing I would change.',
    ),
    detail: const Rect.fromLTRB(.42, .36, .71, .60),
    detailNote: (
      ar: 'الفراغ بين القبّة والساق هو اللي يعكس النور لتحت.',
      en: 'The gap between dome and stem is what throws the light down.',
    ),
    photos: [Photos.mushroom],
    price: 176,
    interests: [Interest.evening],
    feedback: 96,
    orders: 728,
    rating: 4.7,
    reviews: 489,
    curator: 4.8,
    attributes: [
      (_material, (ar: 'معدن مطلي', en: 'Coated metal')),
      (_size, _same('35 × 25 cm')),
      (_powerBy, (ar: 'فيش، لمبة E27', en: 'Mains, E27 bulb')),
    ],
    by: _reem,
    age: 18,
  ),
  Find(
    id: 'incense',
    title: (ar: 'مبخرة مخروط', en: 'Cone incense dish'),
    line: (
      ar: 'للمساحة اللي ما تتحمّل مبخرة كبيرة.',
      en: 'For rooms too small for a full burner.',
    ),
    why: (
      ar:
          'الرماد يبقى داخل الصحن، '
          'وحجمها يخلّيها تعيش جنب السرير أو على المكتب.',
      en:
          'The ash stays in the dish, and it is small enough to live by a bed or '
          'on a desk.',
    ),
    detail: const Rect.fromLTRB(.28, .67, .74, .88),
    detailNote: (
      ar: 'القاعدة تسخن. حطّ تحتها شيء لو الطاولة خشب.',
      en: 'The base gets hot. Put something under it on a wooden table.',
    ),
    photos: [Photos.incense],
    price: 24,
    interests: [Interest.evening, Interest.entry],
    feedback: 97,
    orders: 815,
    rating: 4.7,
    reviews: 377,
    curator: 4.3,
    attributes: [
      (_material, (ar: 'حجر', en: 'Stone')),
      (_size, _same('9 × 4 cm')),
    ],
    by: _reem,
    age: 16,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'projector',
    title: (ar: 'بروجكتر بحجم كتاب', en: 'Book-sized projector'),
    line: (ar: 'جدار فاضي يكفي.', en: 'A blank wall is enough.'),
    why: (
      ar:
          'مو بديل تلفزيون، ونوره ضعيف بالنهار. '
          'بس ليلة فيلم على السطح تسوى مكانه في الدولاب.',
      en:
          'It won’t replace a TV and it is weak in daylight. But one film night '
          'on the roof earns its place in the cupboard.',
    ),
    detail: const Rect.fromLTRB(.42, .44, .72, .88),
    detailNote: (
      ar: 'حلقة التركيز يدوية، وتحتاج ضبط كل مرة تحرّكه.',
      en: 'Focus is a manual ring, and needs setting each time you move it.',
    ),
    photos: [Photos.projector],
    price: 268,
    interests: [Interest.sound, Interest.evening],
    feedback: 91,
    orders: 602,
    rating: 4.3,
    reviews: 415,
    curator: 3.9,
    attributes: [
      ((ar: 'الدقة', en: 'Resolution'), _same('720p')),
      (_size, _same('20 × 14 × 8 cm')),
      (_powerBy, (ar: 'فيش', en: 'Mains')),
    ],
    by: _sami,
    age: 14,
    aspectRatio: 1,
  ),
  Find(
    id: 'flip_clock',
    title: (ar: 'ساعة تقلب أرقامها', en: 'Flip clock'),
    line: (ar: 'تسمع الدقيقة وهي تمشي.', en: 'You can hear the minute turn.'),
    why: (
      ar:
          'تعرف الوقت بدون ما تفتح الجوال وتضيع عشر دقايق. '
          'صوتها خفيف، بس لغرفة النوم لا.',
      en:
          'You learn the time without opening your phone and losing ten minutes. '
          'The click is soft, but keep it out of the bedroom.',
    ),
    detail: const Rect.fromLTRB(.55, .32, .92, .72),
    detailNote: (
      ar: 'الأرقام صفايح حقيقية تنقلب، مو شاشة.',
      en: 'The digits are real leaves that turn over, not a screen.',
    ),
    photos: [Photos.flipClock],
    price: 142,
    interests: [Interest.desk, Interest.evening],
    feedback: 94,
    orders: 267,
    rating: 4.5,
    reviews: 139,
    curator: 4.5,
    attributes: [
      (_powerBy, (ar: 'بطارية D', en: 'One D battery')),
      (_size, _same('36 × 17 cm')),
    ],
    by: _sami,
    age: 28,
    aspectRatio: 1,
  ),
  Find(
    id: 'keyboard',
    title: (ar: 'كيبورد بأزرار تتبدّل', en: 'Swap-key keyboard'),
    line: (
      ar: 'تغيّر شكله بدون ما تشتري غيره.',
      en: 'Change how it looks without buying another.',
    ),
    why: (
      ar:
          'الأزرار والمفاتيح تنشال وتتبدّل. '
          'لو خرب زر، تصلّح زر، مو كيبورد كامل.',
      en:
          'Caps and switches both pull out. If one key fails you replace a key, '
          'not a keyboard.',
    ),
    detail: const Rect.fromLTRB(.74, .47, 1, .81),
    detailNote: (
      ar: 'ما يجي بحروف عربية. تحتاج أغطية منفصلة.',
      en: 'It ships without Arabic legends. You’ll need separate caps.',
    ),
    photos: [Photos.keyboard],
    price: 237,
    interests: [Interest.desk],
    feedback: 96,
    orders: 533,
    rating: 4.7,
    reviews: 361,
    curator: 4.4,
    attributes: [
      ((ar: 'الأزرار', en: 'Keys'), _same('84')),
      ((ar: 'الاتصال', en: 'Connects by'), _same('USB-C, Bluetooth')),
      (_weight, _same('0.9 kg')),
    ],
    by: _sami,
    age: 20,
  ),
  Find(
    id: 'radio',
    title: (ar: 'راديو أصفر بمقبض', en: 'Yellow carry radio'),
    line: (
      ar: 'صوت في المطبخ بدون ما تلمس الجوال بيد فيها طحين.',
      en: 'Sound in the kitchen without floury hands on your phone.',
    ),
    why: (
      ar:
          'زر واحد كبير يشتغل ويطفي ويعلّي. '
          'ما فيه تطبيق، وهذا أحلى شيء فيه.',
      en:
          'One big knob does on, off and louder. There is no app, which is the '
          'best thing about it.',
    ),
    detail: const Rect.fromLTRB(.40, .45, .68, .69),
    detailNote: (
      ar: 'المؤشر يدور بمقاومة خفيفة، فتوقف على المحطة بسهولة.',
      en: 'The dial turns with slight resistance, so stations are easy to land.',
    ),
    photos: [Photos.radio],
    price: 109,
    interests: [Interest.sound, Interest.kitchen, Interest.road],
    feedback: 95,
    orders: 296,
    rating: 4.6,
    reviews: 158,
    curator: 4.6,
    attributes: [
      (_powerBy, (ar: 'بطارية تنشحن', en: 'Rechargeable')),
      (_size, _same('22 × 18 × 9 cm')),
      (_weight, _same('0.8 kg')),
    ],
    by: _sami,
    age: 13,
  ),
  Find(
    id: 'instant',
    title: (ar: 'كاميرا تطبع فورًا', en: 'Instant camera'),
    line: (
      ar: 'صورة وحدة، ونسخة وحدة، وما تنحذف.',
      en: 'One picture, one copy, no delete.',
    ),
    why: (
      ar:
          'لما تعرف إن كل لقطة تكلّف، تصوّر أقل وتنتبه أكثر. '
          'احسب سعر الأفلام قبل الشراء.',
      en:
          'When every shot costs something you take fewer and look harder. Count '
          'the price of film before you buy.',
    ),
    detail: const Rect.fromLTRB(.34, .55, .70, .73),
    detailNote: (
      ar: 'العدسة تطلع بلفّة، وهي نفسها زر التشغيل.',
      en: 'The lens twists out, and that is also the power switch.',
    ),
    photos: [Photos.instant],
    price: 299,
    interests: [Interest.sound, Interest.road],
    feedback: 97,
    orders: 341,
    rating: 4.8,
    reviews: 290,
    curator: 4.3,
    attributes: [
      ((ar: 'الفيلم', en: 'Film'), _same('62 × 62 mm')),
      (_powerBy, (ar: 'بطاريتين', en: 'Two batteries')),
      (_weight, _same('0.45 kg')),
    ],
    by: _sami,
    age: 33,
    aspectRatio: 3 / 4,
  ),
  Find(
    id: 'headphones',
    title: (ar: 'سماعة تنطوي', en: 'Folding headphones'),
    line: (
      ar: 'تختفي في جيب الجاكيت.',
      en: 'They disappear into a coat pocket.',
    ),
    why: (
      ar:
          'العزل مقبول، مو خارق. '
          'اخترناها لأن مخدّاتها تتبدّل، وهي أول شيء يخرب.',
      en:
          'The isolation is decent, not astonishing. We picked them because the '
          'pads are replaceable, and pads are what wear out.',
    ),
    detail: const Rect.fromLTRB(.16, .48, .42, .68),
    detailNote: (
      ar: 'نقطة الطي معدن من جوّا، مو بلاستيك.',
      en: 'The folding point is metal inside, not plastic.',
    ),
    photos: [Photos.headphones],
    price: 154,
    interests: [Interest.sound, Interest.road, Interest.desk],
    feedback: 94,
    orders: 1190,
    rating: 4.6,
    reviews: 870,
    curator: 4.2,
    attributes: [
      ((ar: 'البطارية', en: 'Battery'), (ar: '30 ساعة', en: '30 hours')),
      ((ar: 'الاتصال', en: 'Connects by'), _same('Bluetooth, 3.5 mm')),
      (_weight, _same('0.25 kg')),
    ],
    by: _sami,
    age: 17,
  ),
  Find(
    id: 'bottles',
    title: (ar: 'مطّارة نحيفة', en: 'Slim flask'),
    line: (
      ar: 'تدخل جيب الشنطة الجانبي فعلًا.',
      en: 'It really does fit the side pocket.',
    ),
    why: (
      ar:
          'أغلب المطّارات أعرض من جيب الشنطة. '
          'وهذي عرضها في الإعلان ستة سانتي ونص.',
      en:
          'Most flasks are wider than a bag’s side pocket. The listing gives '
          'this one as six and a half centimetres.',
    ),
    detail: const Rect.fromLTRB(.36, .38, .64, .58),
    detailNote: (
      ar: 'الغطا معدن، والحلقة اللي تمنع التسريب تنشال وتنغسل.',
      en: 'The cap is metal, and its seal comes out for washing.',
    ),
    photos: [Photos.bottles],
    price: 46,
    interests: [Interest.road],
    feedback: 97,
    orders: 2034,
    rating: 4.8,
    reviews: 1502,
    curator: 4.4,
    attributes: [
      (_material, (ar: 'فولاذ بجدارين', en: 'Double-wall steel')),
      ((ar: 'السعة', en: 'Capacity'), _same('500 ml')),
      (_colours, (ar: 'برتقالي، فيروزي، وردي', en: 'Orange, teal, pink')),
    ],
    by: _reem,
    age: 5,
    aspectRatio: 1,
  ),
  Find(
    id: 'stool',
    title: (ar: 'كرسي ينطوي', en: 'Folding stool'),
    line: (
      ar: 'ورا الباب أغلب السنة، وفي البر وقت الشتا.',
      en: 'Behind the door all year, in the desert all winter.',
    ),
    why: (
      ar:
          'ينطوي لسماكة كتاب. '
          'كرسي زايد للضيف، وطاولة جانبية لو ما جا أحد.',
      en:
          'It folds to the thickness of a book: a spare seat for a guest, and a '
          'side table when nobody comes.',
    ),
    detail: const Rect.fromLTRB(.26, .57, .74, .81),
    detailNote: (
      ar: 'الأرجل تقفل في بعض، فما ينطوي وأنت جالس.',
      en: 'The legs lock into each other, so it can’t fold while you sit.',
    ),
    photos: [Photos.stool],
    price: 84,
    interests: [Interest.road, Interest.entry, Interest.clever],
    feedback: 96,
    orders: 449,
    rating: 4.6,
    reviews: 205,
    curator: 4.5,
    attributes: [
      (_material, (ar: 'خشب أكاسيا', en: 'Acacia')),
      (_size, _same('38 × 30 × 40 cm')),
      (_holds, _same('110 kg')),
    ],
    by: _reem,
    age: 1,
  ),
];

/// Sample finds by ID.
final Map<String, Find> findsById = {
  for (final find in sampleFinds) find.id: find,
};
