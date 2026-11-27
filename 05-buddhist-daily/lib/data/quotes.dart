// lib/data/quotes.dart

class Quote {
  final String text;
  final String source;

  const Quote({required this.text, required this.source});
}

// 날짜 기반으로 하루 한 구절 — (월*31 + 일) % 총개수 로 결정
// 같은 날짜면 항상 같은 구절이 나옴
const List<Quote> kQuotes = [
  Quote(text: '미움은 미움으로 사라지지 않는다.\n오직 사랑으로만 사라진다.', source: '법구경 5게'),
  Quote(text: '모든 것은 마음이 만들어낸다.\n마음이 고요하면 세상도 고요하다.', source: '법구경 1-2게'),
  Quote(text: '천 마디 무의미한 말보다\n평온을 가져다주는 한 마디가 낫다.', source: '법구경 100게'),
  Quote(text: '성내지 말고, 자만하지 말고,\n탐욕의 다리를 모두 건너라.', source: '법구경 221게'),
  Quote(text: '지금 이 순간 이미 완전하다.\n과거도 아니고 미래도 아닌, 지금.', source: '숫타니파타'),
  Quote(text: '꽃이 아름다운 것은 향기 때문이다.\n말이 아름다운 것은 진실 때문이다.', source: '법구경 54게'),
  Quote(text: '서두르지 말라, 머물지도 말라.\n다만 이 자리에서 깨어 있어라.', source: '아함경'),
  Quote(text: '자신을 이기는 것이\n다른 어떤 전쟁에서 이기는 것보다 위대하다.', source: '법구경 103게'),
  Quote(text: '진실로 행복한 사람은\n아무것도 바라지 않는 사람이다.', source: '법구경 203게'),
  Quote(text: '배움에 게으르지 말고,\n진리를 향해 꾸준히 나아가라.', source: '법구경 21게'),
  Quote(text: '물이 바위를 뚫는 것은\n힘이 아니라 끊임없음이다.', source: '잡아함경'),
  Quote(text: '말하기 전에 생각하고,\n생각하기 전에 느껴라.', source: '앙굿따라 니까야'),
  Quote(text: '탐욕은 불이요, 성냄은 독이요,\n어리석음은 그물이다.', source: '법구경 251게'),
  Quote(text: '자신을 섬으로 삼고,\n자신을 귀의처로 삼으라.', source: '대반열반경'),
  Quote(text: '작은 선행이라도 가볍게 여기지 말라.\n물방울이 모여 그릇을 채운다.', source: '법구경 122게'),
  Quote(text: '베풀면 가난해지지 않는다.\n진실은 말한다고 줄지 않는다.', source: '숫타니파타 1.3'),
  Quote(text: '집착이 슬픔을 낳는다.\n집착이 두려움을 낳는다.', source: '법구경 214게'),
  Quote(text: '과거는 이미 지나갔고\n미래는 아직 오지 않았다.\n현재 이 순간을 바르게 살라.', source: '맛지마 니까야'),
  Quote(text: '현명한 사람은 비난을 받아도\n칭찬을 받아도 흔들리지 않는다.', source: '법구경 81게'),
  Quote(text: '모든 상카라는 무상하다.\n지혜로 이것을 보면 괴로움을 벗어난다.', source: '법구경 277게'),
  Quote(text: '한 방향에서 오는 빛이\n온 방을 밝히듯,\n하나의 선행이 삶을 바꾼다.', source: '앙굿따라 니까야'),
  Quote(text: '스스로를 등불로 삼고,\n법을 등불로 삼으라.', source: '대반열반경'),
  Quote(text: '화가 났을 때는 말하지 말고,\n고요해졌을 때 말하라.', source: '앙굿따라 니까야 3.100'),
  Quote(text: '깨달음은 멀리 있지 않다.\n지금 이 마음이 곧 불성이다.', source: '육조단경'),
  Quote(text: '남을 이롭게 하는 것이\n곧 나를 이롭게 하는 것이다.', source: '화엄경'),
  Quote(text: '걱정하지 말라.\n걱정은 내일의 슬픔을 없애지 않는다.\n오늘의 힘을 빼앗을 뿐이다.', source: '법구경 39게'),
  Quote(text: '모든 생명은 행복하기를 원한다.\n이 하나의 사실이 자비의 출발점이다.', source: '숫타니파타 1.8'),
  Quote(text: '집착하지 않으면\n잃을 것도 없다.', source: '법구경 345게'),
  Quote(text: '천천히 가도 괜찮다.\n멈추지만 않으면 된다.', source: '잡아함경'),
  Quote(text: '마음이 모든 것을 앞선다.\n마음이 주인이고, 마음이 만든다.', source: '법구경 1게'),
  Quote(text: '지혜로운 사람은 물처럼\n낮은 곳을 찾아 흐른다.', source: '숫타니파타'),
];

Quote getQuoteForDate(DateTime date) {
  final index = (date.month * 31 + date.day) % kQuotes.length;
  return kQuotes[index];
}
