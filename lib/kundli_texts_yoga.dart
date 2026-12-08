import 'kundli_texts_core.dart';
import 'kundli_yogas.dart';

class YogaText {
  final String title;
  final String body;
  final String remedy;
  const YogaText(this.title, this.body, this.remedy);
}

class _Y {
  final Tx title;
  final Tx body;
  final Tx remedy;
  const _Y(this.title, this.body, this.remedy);
}

const Tx _noRemedy = Tx('', '');

const Map<String, _Y> _texts = {
  'ruchaka': _Y(
    Tx('Ruchaka Yoga (Mars)', 'रुचक योग (मंगल)'),
    Tx('Mars is strong in its own or exalted sign in a kendra. It gives courage, physical strength, leadership and a fighter\'s spirit, often success in the army, police, sports, land or engineering. Keep the temper in check.',
        'मंगल केंद्र में अपनी राशि या उच्च राशि में बलवान है। यह साहस, शारीरिक बल, नेतृत्व और योद्धा-भावना देता है, अक्सर सेना, पुलिस, खेल, भूमि या इंजीनियरिंग में सफलता। क्रोध पर नियंत्रण रखें।'),
    _noRemedy,
  ),
  'bhadra': _Y(
    Tx('Bhadra Yoga (Mercury)', 'भद्र योग (बुध)'),
    Tx('Mercury is strong in its own or exalted sign in a kendra. It gives sharp intellect, good speech, skill in business, writing, accounts and learning, and a pleasant manner.',
        'बुध केंद्र में अपनी राशि या उच्च राशि में बलवान है। यह तेज़ बुद्धि, अच्छी वाणी, व्यापार, लेखन, हिसाब और शिक्षा में कौशल तथा सुखद व्यवहार देता है।'),
    _noRemedy,
  ),
  'hamsa': _Y(
    Tx('Hamsa Yoga (Jupiter)', 'हंस योग (गुरु)'),
    Tx('Jupiter is strong in its own or exalted sign in a kendra. It gives wisdom, good character, respect, a wish to guide others and often a comfortable, principled life.',
        'गुरु केंद्र में अपनी राशि या उच्च राशि में बलवान है। यह ज्ञान, अच्छा चरित्र, सम्मान, दूसरों को मार्ग दिखाने की इच्छा और अक्सर सुखी, सिद्धांतपूर्ण जीवन देता है।'),
    _noRemedy,
  ),
  'malavya': _Y(
    Tx('Malavya Yoga (Venus)', 'मालव्य योग (शुक्र)'),
    Tx('Venus is strong in its own or exalted sign in a kendra. It gives charm, comfort, artistic taste, good relationships and the means for a refined life.',
        'शुक्र केंद्र में अपनी राशि या उच्च राशि में बलवान है। यह आकर्षण, सुख-सुविधा, कलात्मक रुचि, अच्छे संबंध और सुरुचिपूर्ण जीवन के साधन देता है।'),
    _noRemedy,
  ),
  'shasha': _Y(
    Tx('Shasha Yoga (Saturn)', 'शश योग (शनि)'),
    Tx('Saturn is strong in its own or exalted sign in a kendra. It gives discipline, authority, patience and success through long, steady work, often in a position of responsibility over many people.',
        'शनि केंद्र में अपनी राशि या उच्च राशि में बलवान है। यह अनुशासन, अधिकार, धैर्य और लंबे, लगातार परिश्रम से सफलता देता है, अक्सर कई लोगों पर ज़िम्मेदारी वाले पद पर।'),
    _noRemedy,
  ),
  'gajakesari': _Y(
    Tx('Gajakesari Yoga', 'गजकेसरी योग'),
    Tx('Jupiter stands in a kendra from the Moon. It brings good reputation, intelligence, kindness and the support of respected people; troubles tend to pass. Its strength depends on the sign Jupiter is in.',
        'गुरु चंद्र से केंद्र में है। यह अच्छी प्रतिष्ठा, बुद्धि, दयालुता और सम्मानित लोगों का सहयोग देता है; कठिनाइयाँ गुज़र जाती हैं। इसका बल गुरु की राशि पर निर्भर है।'),
    _noRemedy,
  ),
  'budhaditya': _Y(
    Tx('Budhaditya Yoga', 'बुधादित्य योग'),
    Tx('The Sun and Mercury are together. It gives a sharp mind, skill with words and numbers, and a liking for knowledge and authority. If Mercury is very close to the Sun the effect is weaker.',
        'सूर्य और बुध साथ हैं। यह तेज़ बुद्धि, शब्दों और अंकों में कौशल तथा ज्ञान और अधिकार के प्रति रुचि देता है। यदि बुध सूर्य के बहुत पास हो तो प्रभाव कम होता है।'),
    _noRemedy,
  ),
  'chandra_mangala': _Y(
    Tx('Chandra-Mangala Yoga', 'चंद्र-मंगल योग'),
    Tx('The Moon and Mars are together. It gives drive, business sense and the power to earn through effort, but can bring quick emotions and impatience. Channel the energy into work.',
        'चंद्र और मंगल साथ हैं। यह जोश, व्यापारिक समझ और प्रयास से कमाने की शक्ति देता है, पर तेज़ भावनाएँ और अधीरता भी ला सकता है। ऊर्जा को काम में लगाएँ।'),
    _noRemedy,
  ),
  'sunapha': _Y(
    Tx('Sunapha Yoga', 'सुनफा योग'),
    Tx('A planet other than the Sun stands in the 2nd from the Moon. It supports self-earned wealth, a capable mind and a good reputation.',
        'सूर्य के अलावा कोई ग्रह चंद्र से दूसरे भाव में है। यह स्वयं कमाए धन, सक्षम मन और अच्छी प्रतिष्ठा में सहायक है।'),
    _noRemedy,
  ),
  'anapha': _Y(
    Tx('Anapha Yoga', 'अनफा योग'),
    Tx('A planet other than the Sun stands in the 12th from the Moon. It gives a pleasant nature, good health and comfort, with a generous and self-respecting character.',
        'सूर्य के अलावा कोई ग्रह चंद्र से बारहवें भाव में है। यह सुखद स्वभाव, अच्छा स्वास्थ्य और सुख-सुविधा देता है, उदार और स्वाभिमानी चरित्र के साथ।'),
    _noRemedy,
  ),
  'durudhura': _Y(
    Tx('Durudhura Yoga', 'दुरुधरा योग'),
    Tx('Planets stand on both sides of the Moon (2nd and 12th). It gives wealth, comforts, vehicles and generosity, and a mind that is well supported.',
        'चंद्र के दोनों ओर (दूसरे और बारहवें) ग्रह हैं। यह धन, सुख-सुविधा, वाहन और उदारता देता है, और मन को अच्छा सहारा मिलता है।'),
    _noRemedy,
  ),
  'kemadruma': _Y(
    Tx('Kemadruma Yoga', 'केमद्रुम योग'),
    Tx('No planet stands beside the Moon or in the 2nd and 12th from it. Traditionally it can bring phases of loneliness, worry or insecurity. Many cancellations exist; if the Moon is in a kendra or a planet is in a kendra from it, the effect is greatly reduced.',
        'चंद्र के पास या उससे दूसरे-बारहवें में कोई ग्रह नहीं है। परंपरा के अनुसार इससे अकेलेपन, चिंता या असुरक्षा के दौर आ सकते हैं। कई परिहार हैं; यदि चंद्र केंद्र में हो या उससे केंद्र में ग्रह हो तो प्रभाव बहुत कम हो जाता है।'),
    Tx('Keeping good friends, a steady routine and Monday worship of Lord Shiva are traditional supports.', 'अच्छे मित्र, नियमित दिनचर्या और सोमवार को शिव-उपासना पारंपरिक सहारे हैं।'),
  ),
  'vesi': _Y(
    Tx('Vesi Yoga', 'वेशि योग'),
    Tx('A planet other than the Moon stands in the 2nd from the Sun. It gives a balanced, truthful nature and steady progress.',
        'चंद्र के अलावा कोई ग्रह सूर्य से दूसरे भाव में है। यह संतुलित, सत्यवादी स्वभाव और स्थिर प्रगति देता है।'),
    _noRemedy,
  ),
  'vosi': _Y(
    Tx('Vosi Yoga', 'वाशि योग'),
    Tx('A planet other than the Moon stands in the 12th from the Sun. It gives skill, learning and a helpful nature.',
        'चंद्र के अलावा कोई ग्रह सूर्य से बारहवें भाव में है। यह कौशल, विद्या और सहायक स्वभाव देता है।'),
    _noRemedy,
  ),
  'ubhayachari': _Y(
    Tx('Ubhayachari Yoga', 'उभयचारी योग'),
    Tx('Planets stand on both sides of the Sun. It gives a steady, even-tempered personality, good standing and success that does not swing wildly.',
        'सूर्य के दोनों ओर ग्रह हैं। यह स्थिर, संतुलित व्यक्तित्व, अच्छी प्रतिष्ठा और ऐसी सफलता देता है जो ज़्यादा उतार-चढ़ाव वाली नहीं होती।'),
    _noRemedy,
  ),
  'adhi': _Y(
    Tx('Adhi Yoga', 'अधि योग'),
    Tx('Natural benefics occupy the 6th, 7th or 8th from the Moon. It gives leadership ability, good health and a position of trust, with enemies kept in check.',
        'शुभ ग्रह चंद्र से 6, 7 या 8वें भाव में हैं। यह नेतृत्व क्षमता, अच्छा स्वास्थ्य और भरोसे का पद देता है, और शत्रु नियंत्रण में रहते हैं।'),
    _noRemedy,
  ),
  'shakata': _Y(
    Tx('Shakata Yoga', 'शकट योग'),
    Tx('Jupiter stands in the 6th, 8th or 12th from the Moon without kendra support. Traditionally it shows ups and downs in fortune that level out with age. Strong Jupiter or good dashas ease it.',
        'गुरु चंद्र से 6, 8 या 12वें भाव में है और केंद्र का सहारा नहीं है। परंपरा में यह भाग्य के उतार-चढ़ाव दिखाता है जो उम्र के साथ स्थिर होते हैं। बलवान गुरु या अच्छी दशाएँ इसे हल्का करती हैं।'),
    Tx('Respect for teachers and charity on Thursdays are traditional supports.', 'गुरुजनों का सम्मान और गुरुवार को दान पारंपरिक सहारे हैं।'),
  ),
  'amala': _Y(
    Tx('Amala Yoga', 'अमल योग'),
    Tx('A natural benefic stands in the 10th from the Lagna or the Moon. It gives a spotless reputation, honour through good deeds and lasting respect.',
        'लग्न या चंद्र से दसवें भाव में शुभ ग्रह है। यह निष्कलंक प्रतिष्ठा, अच्छे कर्मों से मान और स्थायी सम्मान देता है।'),
    _noRemedy,
  ),
  'saraswati': _Y(
    Tx('Saraswati Yoga', 'सरस्वती योग'),
    Tx('Jupiter, Venus and Mercury are placed in good houses with Jupiter strong. It gives learning, eloquence, artistic ability and recognition for knowledge.',
        'गुरु, शुक्र और बुध शुभ भावों में हैं और गुरु बलवान है। यह विद्या, वाक्पटुता, कलात्मक क्षमता और ज्ञान के लिए पहचान देता है।'),
    _noRemedy,
  ),
  'lakshmi': _Y(
    Tx('Lakshmi Yoga', 'लक्ष्मी योग'),
    Tx('The lord of the 9th is strong in a kendra or trikona and the Lagna lord is well placed. It gives wealth, fortune, a good family name and comfort.',
        'नवम भाव का स्वामी केंद्र या त्रिकोण में बलवान है और लग्नेश अच्छी स्थिति में है। यह धन, भाग्य, अच्छा पारिवारिक नाम और सुख देता है।'),
    _noRemedy,
  ),
  'raja_yoga': _Y(
    Tx('Raja Yoga', 'राज योग'),
    Tx('A lord of a kendra and a lord of a trikona are connected. This is a classic combination for rise in status, authority and achievement; it works most strongly in the dashas of these planets.',
        'केंद्र का स्वामी और त्रिकोण का स्वामी जुड़े हुए हैं। यह पद, अधिकार और उपलब्धि में उन्नति का क्लासिक संयोग है; इन ग्रहों की दशाओं में यह सबसे अधिक फल देता है।'),
    _noRemedy,
  ),
  'yogakaraka': _Y(
    Tx('Yogakaraka planet', 'योगकारक ग्रह'),
    Tx('This planet rules both a kendra and a trikona house for your Lagna. It acts as a special friend of the chart and gives good results, especially in its own dasha and antardasha.',
        'यह ग्रह आपके लग्न के लिए एक केंद्र और एक त्रिकोण भाव का स्वामी है। यह कुंडली का विशेष मित्र होता है और अपनी दशा-अंतर्दशा में विशेष रूप से अच्छे फल देता है।'),
    _noRemedy,
  ),
  'dhana_yoga': _Y(
    Tx('Dhana Yoga (wealth)', 'धन योग'),
    Tx('Lords of the wealth houses (2nd, 5th, 9th, 11th) are connected. It supports earning, savings and gains, and gives the best results in the dashas of these planets.',
        'धन भावों (2, 5, 9, 11) के स्वामी जुड़े हुए हैं। यह कमाई, बचत और लाभ में सहायक है और इन ग्रहों की दशाओं में सबसे अच्छे फल देता है।'),
    _noRemedy,
  ),
  'viparita_raja': _Y(
    Tx('Viparita Raja Yoga', 'विपरीत राज योग'),
    Tx('The lord of a difficult house (6th, 8th or 12th) sits in another difficult house. Troubles turn into gains: success after setbacks, victory over rivals and unexpected help.',
        'किसी कठिन भाव (6, 8 या 12) का स्वामी दूसरे कठिन भाव में है। कठिनाइयाँ लाभ में बदलती हैं: असफलता के बाद सफलता, प्रतिद्वंद्वियों पर विजय और अप्रत्याशित सहायता।'),
    _noRemedy,
  ),
  'parivartana': _Y(
    Tx('Parivartana Yoga (sign exchange)', 'परिवर्तन योग (राशि विनिमय)'),
    Tx('Two planets sit in each other\'s signs, so the matters of their houses become linked and support each other.',
        'दो ग्रह एक-दूसरे की राशि में बैठे हैं, इसलिए उनके भावों के विषय आपस में जुड़कर एक-दूसरे को सहारा देते हैं।'),
    _noRemedy,
  ),
  'neecha_bhanga': _Y(
    Tx('Neecha Bhanga (cancelled debilitation)', 'नीच भंग योग'),
    Tx('A debilitated planet gets support from its sign lord or exaltation lord standing in a kendra. The weakness is cancelled and can even turn into strength after early struggle.',
        'नीच ग्रह को उसकी राशि के स्वामी या उच्च राशि के स्वामी का केंद्र में रहकर सहारा मिल रहा है। कमज़ोरी समाप्त होती है और शुरुआती संघर्ष के बाद शक्ति भी बन सकती है।'),
    _noRemedy,
  ),
  'kuja': _Y(
    Tx('Kuja Dosha (Manglik)', 'कुज दोष (मांगलिक)'),
    Tx('Mars stands in a house that traditionally brings heat and friction to marriage (1st, 4th, 7th, 8th or 12th; some traditions also count the 2nd). It is considered when matching charts for marriage; if both partners have it, or if Mars is strong, in its own sign or aspected by Jupiter, it is usually seen as reduced. It does not by itself decide a marriage.',
        'मंगल ऐसे भाव में है जो परंपरा से वैवाहिक जीवन में गर्मी और टकराव लाता है (1, 4, 7, 8 या 12; कुछ परंपराएँ 2रे भाव को भी गिनती हैं)। विवाह के कुंडली-मिलान में इसे देखा जाता है; यदि दोनों साथियों में हो, या मंगल बलवान, स्वराशि का या गुरु से दृष्ट हो तो इसे कम माना जाता है। यह अकेले विवाह का निर्णय नहीं करता।'),
    Tx('Traditional practices: Hanuman worship on Tuesdays and patience and communication in the relationship. A full chart match by a trusted astrologer is the proper way to judge it.',
        'पारंपरिक उपाय: मंगलवार को हनुमान उपासना, और संबंध में धैर्य व संवाद। इसे परखने का सही तरीका किसी भरोसेमंद ज्योतिषी से पूरा कुंडली-मिलान कराना है।'),
  ),
  'kaal_sarp': _Y(
    Tx('Kaal Sarp Dosha', 'कालसर्प दोष'),
    Tx('All seven planets lie between Rahu and Ketu. Traditionally it is said to bring struggles and delays in early life, followed by sudden rise; many successful people have it. The result depends on the dashas of Rahu and Ketu and on the rest of the chart.',
        'सातों ग्रह राहु और केतु के बीच हैं। परंपरा में कहा जाता है कि इससे शुरुआती जीवन में संघर्ष और देरी रहती है, फिर अचानक उन्नति होती है; कई सफल लोगों में यह पाया जाता है। फल राहु-केतु की दशाओं और कुंडली के बाकी योगों पर निर्भर करता है।'),
    Tx('Traditional practices: Shiva worship, chanting of Om Namah Shivaya and feeding birds or animals. Hard work and steady effort remain the real support.',
        'पारंपरिक उपाय: शिव-उपासना, ॐ नमः शिवाय का जप और पक्षियों या पशुओं को भोजन। कठिन परिश्रम और लगातार प्रयास ही असली सहारा हैं।'),
  ),
  'guru_chandal': _Y(
    Tx('Guru Chandal Yoga', 'गुरु चांडाल योग'),
    Tx('Jupiter is with Rahu. It can bring unconventional thinking, doubt about teachers or tradition, or a mix of wisdom and ambition. Used well it gives originality and success in unusual fields.',
        'गुरु राहु के साथ है। यह अपारंपरिक सोच, गुरुजनों या परंपरा पर संदेह, या ज्ञान और महत्वाकांक्षा का मिश्रण ला सकता है। सही उपयोग से यह मौलिकता और असामान्य क्षेत्रों में सफलता देता है।'),
    Tx('Respect for teachers and elders and honest dealings are the traditional support.', 'गुरुजनों और बड़ों का सम्मान तथा ईमानदार व्यवहार पारंपरिक सहारा है।'),
  ),
  'grahan': _Y(
    Tx('Grahan Dosha (eclipse)', 'ग्रहण दोष'),
    Tx('The Sun or the Moon is with Rahu or Ketu. A Sun-node link can shake confidence or relations with authority; a Moon-node link can bring a restless mind. Awareness, routine and meditation help.',
        'सूर्य या चंद्र राहु या केतु के साथ है। सूर्य-राहु/केतु संबंध आत्मविश्वास या अधिकारियों से संबंध को हिला सकता है; चंद्र-राहु/केतु संबंध बेचैन मन दे सकता है। जागरूकता, दिनचर्या और ध्यान मदद करते हैं।'),
    Tx('Meditation and a regular routine; Sun worship in the morning or Monday Shiva worship are traditional.', 'ध्यान और नियमित दिनचर्या; प्रातः सूर्य-उपासना या सोमवार को शिव-उपासना पारंपरिक हैं।'),
  ),
  'shrapit': _Y(
    Tx('Shrapit Dosha', 'श्रापित दोष'),
    Tx('Saturn is with Rahu. It can bring delays, heavy responsibilities and a feeling of being tested, often linked in tradition with unfinished duties. Patience and honest work slowly clear it.',
        'शनि राहु के साथ है। यह देरी, भारी ज़िम्मेदारियाँ और परीक्षा का एहसास ला सकता है, जिसे परंपरा में अधूरे कर्तव्यों से जोड़ा जाता है। धैर्य और ईमानदार परिश्रम इसे धीरे-धीरे दूर करते हैं।'),
    Tx('Service to the needy and Saturday worship are traditional supports.', 'ज़रूरतमंदों की सेवा और शनिवार की उपासना पारंपरिक सहारे हैं।'),
  ),
  'pitra': _Y(
    Tx('Pitra Dosha (indication)', 'पितृ दोष (संकेत)'),
    Tx('The Sun is linked with Rahu or Ketu, or Rahu or Ketu sit in the 9th house. Tradition reads this as a sign that ancestral matters or duties towards the father\'s line need attention.',
        'सूर्य राहु या केतु से जुड़ा है, या राहु-केतु नवम भाव में हैं। परंपरा इसे इस संकेत के रूप में पढ़ती है कि पितृ पक्ष के विषयों या कर्तव्यों पर ध्यान देने की आवश्यकता है।'),
    Tx('Traditional: remembering ancestors, Shraddh in Pitru Paksha and charity in their name.', 'पारंपरिक: पूर्वजों का स्मरण, पितृ पक्ष में श्राद्ध और उनके नाम पर दान।'),
  ),
  'gand_mool': _Y(
    Tx('Gand Mool Nakshatra', 'गंड मूल नक्षत्र'),
    Tx('The Moon is in a Gand Mool nakshatra (Ashwini, Ashlesha, Magha, Jyeshtha, Mool or Revati). Tradition says such births carry strong, intense energy and suggests a simple shanti puja. It marks intensity, not misfortune.',
        'चंद्र गंड मूल नक्षत्र (अश्विनी, आश्लेषा, मघा, ज्येष्ठा, मूल या रेवती) में है। परंपरा कहती है कि ऐसे जन्म में प्रबल, तीव्र ऊर्जा होती है और सरल शांति पूजा सुझाई जाती है। यह तीव्रता का चिह्न है, दुर्भाग्य का नहीं।'),
    Tx('A simple shanti puja on the 27th day or when the nakshatra returns, as per family tradition.', 'कुल-परंपरा के अनुसार 27वें दिन या नक्षत्र लौटने पर सरल शांति पूजा।'),
  ),
};

const List<String> _kaalSarpNames = ['', 'Anant', 'Kulik', 'Vasuki', 'Shankhpal', 'Padma', 'Mahapadma', 'Takshak', 'Karkotak', 'Shankhchud', 'Ghatak', 'Vishdhar', 'Sheshnag'];
const List<String> _kaalSarpNamesHi = ['', 'अनंत', 'कुलिक', 'वासुकि', 'शंखपाल', 'पद्म', 'महापद्म', 'तक्षक', 'कर्कोटक', 'शंखचूड़', 'घातक', 'विषधर', 'शेषनाग'];

String _planetList(List<int> ids, String lang) => ids.map((p) => planetShort[p].of(lang)).join(' + ');

YogaText yogaText(YogaResult y, String lang) {
  final hi = lang == 'hi';
  final t = _texts[y.id];
  if (t == null) return YogaText(y.id, '', '');
  var title = t.title.of(lang);
  var body = t.body.of(lang);
  var remedy = t.remedy.of(lang);
  final extra = StringBuffer();

  switch (y.id) {
    case 'raja_yoga':
    case 'dhana_yoga':
    case 'parivartana':
      title = '$title: ${_planetList(y.planets, lang)}';
      if (y.id == 'parivartana') {
        final v = y.note;
        if (v == 'maha') extra.write(hi ? ' यह महा परिवर्तन है, यानी शुभ भावों का विनिमय, जो बहुत अच्छा माना जाता है।' : ' This is a Maha Parivartana (exchange of good houses), considered very good.');
        if (v == 'dainya') extra.write(hi ? ' यह दैन्य परिवर्तन है (कठिन भाव शामिल), जिसमें पहले संघर्ष और बाद में सीख मिलती है।' : ' This is a Dainya Parivartana (a difficult house is involved), with struggle first and lessons later.');
        if (v == 'khala') extra.write(hi ? ' यह खल परिवर्तन है (तीसरा भाव शामिल), जिसमें प्रयास और साहस से फल मिलता है।' : ' This is a Khala Parivartana (the 3rd house is involved), where results come through effort and courage.');
      }
      break;
    case 'viparita_raja':
      final names = {
        'harsha': hi ? 'हर्ष' : 'Harsha',
        'sarala': hi ? 'सरल' : 'Sarala',
        'vimala': hi ? 'विमल' : 'Vimala',
      };
      title = '$title - ${names[y.note] ?? ''}';
      break;
    case 'yogakaraka':
      title = '$title: ${_planetList(y.planets, lang)}';
      break;
    case 'neecha_bhanga':
      title = '$title: ${planetShort[y.planets.first].of(lang)}';
      break;
    case 'kuja':
      final flags = y.note.split('|').first.split(',');
      final from = <String>[];
      if (flags.contains('lagna')) from.add(hi ? 'लग्न से' : 'from the Lagna');
      if (flags.contains('moon')) from.add(hi ? 'चंद्र से' : 'from the Moon');
      if (flags.contains('venus')) from.add(hi ? 'शुक्र से' : 'from Venus');
      extra.write(hi ? ' आपकी कुंडली में यह ${from.join(', ')} बनता है।' : ' In your chart it is formed ${from.join(', ')}.');
      if (y.note.contains('mitigated')) {
        extra.write(hi ? ' मंगल बलवान है या गुरु से जुड़ा/दृष्ट है, इसलिए इसका प्रभाव कम माना जाता है।' : ' Mars is strong or linked with or aspected by Jupiter, so the effect is considered reduced.');
      }
      break;
    case 'kaal_sarp':
      final rh = y.houses.isEmpty ? 1 : y.houses.first;
      final nm = hi ? _kaalSarpNamesHi[rh] : _kaalSarpNames[rh];
      if (y.note == 'reverse') {
        title = hi ? 'विपरीत कालसर्प दोष ($nm)' : 'Reverse Kaal Sarp ($nm)';
        extra.write(hi ? ' यहाँ सभी ग्रह केतु से राहु की ओर हैं, जिसे कुछ ज्योतिषी हल्का रूप मानते हैं।' : ' Here all planets lie from Ketu towards Rahu, which some astrologers treat as a milder form.');
      } else {
        title = hi ? 'कालसर्प दोष - $nm' : 'Kaal Sarp Dosha - $nm';
      }
      break;
    case 'grahan':
      title = '$title: ${_planetList(y.planets, lang)}';
      break;
    case 'gand_mool':
      final n = int.tryParse(y.note.replaceFirst('moon', '')) ?? 0;
      title = '$title - ${nakshatraNames[n].of(lang)}';
      break;
    case 'gajakesari':
      if (y.note == 'weak') extra.write(hi ? ' गुरु नीच का है, इसलिए यह योग कमज़ोर है।' : ' Jupiter is debilitated, so this yoga is weaker.');
      break;
    case 'kemadruma':
      if (y.note == 'cancelled') extra.write(hi ? ' आपकी कुंडली में इसका परिहार (निरस्तीकरण) बन रहा है।' : ' In your chart this is cancelled.');
      break;
    case 'budhaditya':
      if (y.note == 'close') extra.write(hi ? ' बुध सूर्य के बहुत पास है, इसलिए प्रभाव सीमित है।' : ' Mercury is very close to the Sun, so the effect is limited.');
      break;
  }
  return YogaText(title, '$body$extra'.trim(), remedy);
}
