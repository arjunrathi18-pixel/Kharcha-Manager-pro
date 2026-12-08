// Names and screen labels for the Kundli, in English and Hindi.

class Tx {
  final String en;
  final String hi;
  const Tx(this.en, this.hi);
  String of(String lang) => lang == 'hi' ? hi : en;
}

const List<Tx> signNames = [
  Tx('Aries (Mesha)', 'मेष'),
  Tx('Taurus (Vrishabha)', 'वृषभ'),
  Tx('Gemini (Mithuna)', 'मिथुन'),
  Tx('Cancer (Karka)', 'कर्क'),
  Tx('Leo (Simha)', 'सिंह'),
  Tx('Virgo (Kanya)', 'कन्या'),
  Tx('Libra (Tula)', 'तुला'),
  Tx('Scorpio (Vrishchika)', 'वृश्चिक'),
  Tx('Sagittarius (Dhanu)', 'धनु'),
  Tx('Capricorn (Makara)', 'मकर'),
  Tx('Aquarius (Kumbha)', 'कुंभ'),
  Tx('Pisces (Meena)', 'मीन'),
];

const List<Tx> signShort = [
  Tx('Aries', 'मेष'),
  Tx('Taurus', 'वृषभ'),
  Tx('Gemini', 'मिथुन'),
  Tx('Cancer', 'कर्क'),
  Tx('Leo', 'सिंह'),
  Tx('Virgo', 'कन्या'),
  Tx('Libra', 'तुला'),
  Tx('Scorpio', 'वृश्चिक'),
  Tx('Sagittarius', 'धनु'),
  Tx('Capricorn', 'मकर'),
  Tx('Aquarius', 'कुंभ'),
  Tx('Pisces', 'मीन'),
];

const List<Tx> planetNames = [
  Tx('Sun (Surya)', 'सूर्य'),
  Tx('Moon (Chandra)', 'चंद्र'),
  Tx('Mars (Mangal)', 'मंगल'),
  Tx('Mercury (Budh)', 'बुध'),
  Tx('Jupiter (Guru)', 'गुरु'),
  Tx('Venus (Shukra)', 'शुक्र'),
  Tx('Saturn (Shani)', 'शनि'),
  Tx('Rahu', 'राहु'),
  Tx('Ketu', 'केतु'),
];

const List<Tx> planetShort = [
  Tx('Su', 'सू'),
  Tx('Mo', 'चं'),
  Tx('Ma', 'मं'),
  Tx('Me', 'बु'),
  Tx('Ju', 'गु'),
  Tx('Ve', 'शु'),
  Tx('Sa', 'श'),
  Tx('Ra', 'रा'),
  Tx('Ke', 'के'),
];

const List<Tx> weekdayNames = [
  Tx('Sunday', 'रविवार'),
  Tx('Monday', 'सोमवार'),
  Tx('Tuesday', 'मंगलवार'),
  Tx('Wednesday', 'बुधवार'),
  Tx('Thursday', 'गुरुवार'),
  Tx('Friday', 'शुक्रवार'),
  Tx('Saturday', 'शनिवार'),
];

const List<Tx> nakshatraNames = [
  Tx('Ashwini', 'अश्विनी'),
  Tx('Bharani', 'भरणी'),
  Tx('Krittika', 'कृत्तिका'),
  Tx('Rohini', 'रोहिणी'),
  Tx('Mrigashira', 'मृगशिरा'),
  Tx('Ardra', 'आर्द्रा'),
  Tx('Punarvasu', 'पुनर्वसु'),
  Tx('Pushya', 'पुष्य'),
  Tx('Ashlesha', 'आश्लेषा'),
  Tx('Magha', 'मघा'),
  Tx('Purva Phalguni', 'पूर्व फाल्गुनी'),
  Tx('Uttara Phalguni', 'उत्तर फाल्गुनी'),
  Tx('Hasta', 'हस्त'),
  Tx('Chitra', 'चित्रा'),
  Tx('Swati', 'स्वाति'),
  Tx('Vishakha', 'विशाखा'),
  Tx('Anuradha', 'अनुराधा'),
  Tx('Jyeshtha', 'ज्येष्ठा'),
  Tx('Mool', 'मूल'),
  Tx('Purva Ashadha', 'पूर्वाषाढ़ा'),
  Tx('Uttara Ashadha', 'उत्तराषाढ़ा'),
  Tx('Shravana', 'श्रवण'),
  Tx('Dhanishta', 'धनिष्ठा'),
  Tx('Shatabhisha', 'शतभिषा'),
  Tx('Purva Bhadrapada', 'पूर्व भाद्रपद'),
  Tx('Uttara Bhadrapada', 'उत्तर भाद्रपद'),
  Tx('Revati', 'रेवती'),
];

// names of the 15 tithis of a fortnight (the 15th is Purnima or Amavasya)
const List<Tx> tithiNames = [
  Tx('Pratipada', 'प्रतिपदा'),
  Tx('Dwitiya', 'द्वितीया'),
  Tx('Tritiya', 'तृतीया'),
  Tx('Chaturthi', 'चतुर्थी'),
  Tx('Panchami', 'पंचमी'),
  Tx('Shashthi', 'षष्ठी'),
  Tx('Saptami', 'सप्तमी'),
  Tx('Ashtami', 'अष्टमी'),
  Tx('Navami', 'नवमी'),
  Tx('Dashami', 'दशमी'),
  Tx('Ekadashi', 'एकादशी'),
  Tx('Dwadashi', 'द्वादशी'),
  Tx('Trayodashi', 'त्रयोदशी'),
  Tx('Chaturdashi', 'चतुर्दशी'),
  Tx('Purnima / Amavasya', 'पूर्णिमा / अमावस्या'),
];

const List<Tx> yogaNames27 = [
  Tx('Vishkambha', 'विष्कम्भ'), Tx('Priti', 'प्रीति'), Tx('Ayushman', 'आयुष्मान'), Tx('Saubhagya', 'सौभाग्य'),
  Tx('Shobhana', 'शोभन'), Tx('Atiganda', 'अतिगण्ड'), Tx('Sukarma', 'सुकर्मा'), Tx('Dhriti', 'धृति'),
  Tx('Shula', 'शूल'), Tx('Ganda', 'गण्ड'), Tx('Vriddhi', 'वृद्धि'), Tx('Dhruva', 'ध्रुव'),
  Tx('Vyaghata', 'व्याघात'), Tx('Harshana', 'हर्षण'), Tx('Vajra', 'वज्र'), Tx('Siddhi', 'सिद्धि'),
  Tx('Vyatipata', 'व्यतीपात'), Tx('Variyana', 'वरीयान'), Tx('Parigha', 'परिघ'), Tx('Shiva', 'शिव'),
  Tx('Siddha', 'सिद्ध'), Tx('Sadhya', 'साध्य'), Tx('Shubha', 'शुभ'), Tx('Shukla', 'शुक्ल'),
  Tx('Brahma', 'ब्रह्म'), Tx('Indra', 'इन्द्र'), Tx('Vaidhriti', 'वैधृति'),
];

const List<Tx> karanaRepeating = [
  Tx('Bava', 'बव'), Tx('Balava', 'बालव'), Tx('Kaulava', 'कौलव'), Tx('Taitila', 'तैतिल'),
  Tx('Garaja', 'गर'), Tx('Vanija', 'वणिज'), Tx('Vishti (Bhadra)', 'विष्टि (भद्रा)'),
];

Tx karanaName(int index) {
  if (index == 0) return const Tx('Kimstughna', 'किंस्तुघ्न');
  if (index == 57) return const Tx('Shakuni', 'शकुनि');
  if (index == 58) return const Tx('Chatushpada', 'चतुष्पाद');
  if (index == 59) return const Tx('Naga', 'नाग');
  return karanaRepeating[(index - 1) % 7];
}

Tx tithiName(int tithi) {
  final inPaksha = tithi <= 15 ? tithi : tithi - 15;
  if (inPaksha == 15) return tithi == 15 ? const Tx('Purnima', 'पूर्णिमा') : const Tx('Amavasya', 'अमावस्या');
  return tithiNames[inPaksha - 1];
}

const List<Tx> dignityNames = [
  Tx('exalted', 'उच्च'),
  Tx('moolatrikona', 'मूलत्रिकोण'),
  Tx('own sign', 'स्वराशि'),
  Tx('friend sign', 'मित्र राशि'),
  Tx('neutral sign', 'सम राशि'),
  Tx('enemy sign', 'शत्रु राशि'),
  Tx('debilitated', 'नीच'),
];

String dignityKey(String d) {
  switch (d) {
    case 'exalted':
      return '0';
    case 'moolatrikona':
      return '1';
    case 'own':
      return '2';
    case 'friend':
      return '3';
    case 'neutral':
      return '4';
    case 'enemy':
      return '5';
    case 'debilitated':
      return '6';
  }
  return '';
}

// every label used on the Kundli screens
const Map<String, Tx> kUi = {
  'kundli': Tx('Kundli', 'कुंडली'),
  'my_kundlis': Tx('Kundlis', 'कुंडलियाँ'),
  'new_kundli': Tx('New Kundli', 'नई कुंडली'),
  'edit': Tx('Edit', 'बदलें'),
  'delete': Tx('Delete', 'हटाएँ'),
  'save': Tx('Save', 'सहेजें'),
  'cancel': Tx('Cancel', 'रद्द करें'),
  'name': Tx('Name', 'नाम'),
  'gender': Tx('Gender', 'लिंग'),
  'male': Tx('Male', 'पुरुष'),
  'female': Tx('Female', 'महिला'),
  'other': Tx('Other', 'अन्य'),
  'birth_date': Tx('Date of birth', 'जन्म तिथि'),
  'birth_time': Tx('Time of birth', 'जन्म समय'),
  'birth_place': Tx('Place of birth', 'जन्म स्थान'),
  'other_place': Tx('Other place (type latitude and longitude)', 'अन्य स्थान (अक्षांश और देशांतर लिखें)'),
  'latitude': Tx('Latitude (north +)', 'अक्षांश (उत्तर +)'),
  'longitude': Tx('Longitude (east +)', 'देशांतर (पूर्व +)'),
  'timezone': Tx('Time zone (hours from UTC)', 'समय क्षेत्र (UTC से घंटे)'),
  'tz_help': Tx('India is 5.5', 'भारत के लिए 5.5'),
  'enter_name': Tx('Please enter a name', 'कृपया नाम लिखें'),
  'enter_place': Tx('Please choose the place of birth', 'कृपया जन्म स्थान चुनें'),
  'no_kundli': Tx('No Kundli yet. Tap the button below to make one.', 'अभी कोई कुंडली नहीं है। नीचे का बटन दबाकर बनाएँ।'),
  'accuracy': Tx(
      'Calculated with the Lahiri ayanamsa and a precise planetary table (within a few arc-seconds). The time of birth should be as exact as possible - a few minutes change the Lagna.',
      'लाहिड़ी अयनांश और सटीक ग्रह-तालिका से गणना की गई है (कुछ चाप-सेकंड तक सही)। जन्म समय जितना सटीक होगा उतना अच्छा - कुछ मिनट का अंतर भी लग्न बदल सकता है।'),
  'disclaimer': Tx(
      'Astrology is a traditional guide for reflection, not a certainty. Please do not take medical, legal or money decisions only on this basis.',
      'ज्योतिष विचार के लिए एक पारंपरिक मार्गदर्शन है, निश्चितता नहीं। कृपया केवल इसके आधार पर स्वास्थ्य, कानूनी या धन संबंधी निर्णय न लें।'),
  'tab_summary': Tx('Summary', 'सारांश'),
  'tab_chart': Tx('Charts', 'चार्ट'),
  'tab_planets': Tx('Planets', 'ग्रह'),
  'tab_dasha': Tx('Dasha', 'दशा'),
  'tab_yogas': Tx('Yogas & Doshas', 'योग और दोष'),
  'tab_transit': Tx('Transit', 'गोचर'),
  'lagna': Tx('Lagna (Ascendant)', 'लग्न'),
  'moon_sign': Tx('Moon sign (Rashi)', 'चंद्र राशि'),
  'sun_sign': Tx('Sun sign', 'सूर्य राशि'),
  'nakshatra': Tx('Nakshatra', 'नक्षत्र'),
  'pada': Tx('Pada', 'चरण'),
  'panchang_birth': Tx('Panchang at birth', 'जन्म के समय का पंचांग'),
  'tithi': Tx('Tithi', 'तिथि'),
  'shukla': Tx('Shukla paksha', 'शुक्ल पक्ष'),
  'krishna': Tx('Krishna paksha', 'कृष्ण पक्ष'),
  'vaar': Tx('Weekday (Vaar)', 'वार'),
  'yoga': Tx('Yoga', 'योग'),
  'karana': Tx('Karana', 'करण'),
  'ayanamsa': Tx('Ayanamsa (Lahiri)', 'अयनांश (लाहिड़ी)'),
  'north_style': Tx('North Indian', 'उत्तर भारतीय'),
  'south_style': Tx('South Indian', 'दक्षिण भारतीय'),
  'chart_lagna': Tx('Lagna chart (D1)', 'लग्न कुंडली (D1)'),
  'chart_moon': Tx('Moon chart', 'चंद्र कुंडली'),
  'chart_chalit': Tx('Bhava Chalit', 'भाव चलित'),
  'sign': Tx('Sign', 'राशि'),
  'degree': Tx('Degree', 'अंश'),
  'house': Tx('House', 'भाव'),
  'dignity': Tx('Strength', 'स्थिति'),
  'retro': Tx('Retrograde (Vakri)', 'वक्री'),
  'combust': Tx('Combust (Asta)', 'अस्त'),
  'rules_houses': Tx('Rules houses', 'स्वामी भाव'),
  'reading': Tx('What it means', 'इसका अर्थ'),
  'running_now': Tx('Running now', 'अभी चल रही है'),
  'mahadasha': Tx('Mahadasha', 'महादशा'),
  'antardasha': Tx('Antardasha', 'अंतर्दशा'),
  'pratyantar': Tx('Pratyantar dasha', 'प्रत्यंतर दशा'),
  'from': Tx('from', 'से'),
  'to': Tx('to', 'तक'),
  'age': Tx('Age', 'आयु'),
  'present': Tx('Present in your chart', 'आपकी कुंडली में है'),
  'not_present': Tx('Not found in your chart', 'आपकी कुंडली में नहीं मिला'),
  'yogas_found': Tx('Yogas found', 'मिले हुए योग'),
  'doshas_found': Tx('Doshas found', 'मिले हुए दोष'),
  'none_found': Tx('None of the classic combinations found', 'कोई प्रमुख संयोग नहीं मिला'),
  'remedy': Tx('Traditional practice', 'पारंपरिक उपाय'),
  'today_sky': Tx('Planets in the sky today', 'आज आकाश में ग्रह'),
  'from_moon': Tx('House from your Moon', 'आपकी चंद्र राशि से भाव'),
  'sade_sati': Tx('Sade Sati and Dhaiya (Saturn over your Moon)', 'साढ़ेसाती और ढैया (आपकी चंद्र राशि पर शनि)'),
  'sade_now': Tx('Right now', 'अभी'),
  'sade_none_now': Tx('Saturn is not in Sade Sati or Dhaiya position right now.', 'अभी शनि साढ़ेसाती या ढैया की स्थिति में नहीं है।'),
  'rising': Tx('Sade Sati - first phase (Saturn in the 12th from Moon)', 'साढ़ेसाती - पहला चरण (चंद्र से 12वें में शनि)'),
  'peak': Tx('Sade Sati - middle phase (Saturn over the Moon)', 'साढ़ेसाती - मध्य चरण (चंद्र राशि पर शनि)'),
  'setting': Tx('Sade Sati - last phase (Saturn in the 2nd from Moon)', 'साढ़ेसाती - अंतिम चरण (चंद्र से दूसरे में शनि)'),
  'dhaiya4': Tx('Dhaiya (Saturn in the 4th from Moon)', 'ढैया (चंद्र से चौथे में शनि)'),
  'dhaiya8': Tx('Dhaiya (Saturn in the 8th from Moon)', 'ढैया (चंद्र से आठवें में शनि)'),
  'language': Tx('Language', 'भाषा'),
  'loading': Tx('Preparing the planetary table...', 'ग्रह-तालिका तैयार हो रही है...'),
  'load_failed': Tx('The planetary table could not be opened. Please reinstall the app.', 'ग्रह-तालिका नहीं खुल सकी। कृपया ऐप दोबारा इंस्टॉल करें।'),
  'out_of_range': Tx('This date is outside 1900-2100, which the table covers.', 'यह तारीख 1900-2100 से बाहर है, जिसे तालिका कवर करती है।'),
  'planet_in_house': Tx('Planet in house', 'ग्रह किस भाव में'),
  'house_of': Tx('House', 'भाव'),
  'all_charts': Tx('Divisional charts', 'वर्ग कुंडलियाँ'),
  'lord_of': Tx('lord of', 'स्वामी'),
  'share': Tx('Share', 'साझा करें'),
  'dasha_lord': Tx('Dasha lord', 'दशा स्वामी'),
  'vimshottari_note': Tx('Vimshottari dasha - 120 years from birth', 'विंशोत्तरी दशा - जन्म से 120 वर्ष'),
};

String ui(String key, String lang) => (kUi[key] ?? Tx(key, key)).of(lang);

const Map<int, Tx> vargaNames = {
  1: Tx('Rashi (D1) - body and life', 'राशि (D1) - शरीर और जीवन'),
  2: Tx('Hora (D2) - wealth', 'होरा (D2) - धन'),
  3: Tx('Drekkana (D3) - siblings', 'द्रेष्काण (D3) - भाई-बहन'),
  4: Tx('Chaturthamsa (D4) - property', 'चतुर्थांश (D4) - संपत्ति'),
  7: Tx('Saptamsa (D7) - children', 'सप्तमांश (D7) - संतान'),
  9: Tx('Navamsa (D9) - marriage and dharma', 'नवांश (D9) - विवाह और धर्म'),
  10: Tx('Dasamsa (D10) - career', 'दशमांश (D10) - कर्म और करियर'),
  12: Tx('Dwadasamsa (D12) - parents', 'द्वादशांश (D12) - माता-पिता'),
  16: Tx('Shodasamsa (D16) - vehicles, comforts', 'षोडशांश (D16) - वाहन, सुख'),
  20: Tx('Vimsamsa (D20) - worship', 'विंशांश (D20) - उपासना'),
  24: Tx('Chaturvimsamsa (D24) - learning', 'चतुर्विंशांश (D24) - विद्या'),
  27: Tx('Bhamsa (D27) - strengths', 'भांश (D27) - बल'),
  30: Tx('Trimsamsa (D30) - troubles', 'त्रिंशांश (D30) - कष्ट'),
  40: Tx('Khavedamsa (D40) - maternal side', 'खवेदांश (D40) - मातृ पक्ष'),
  45: Tx('Akshavedamsa (D45) - paternal side', 'अक्षवेदांश (D45) - पितृ पक्ष'),
  60: Tx('Shashtiamsa (D60) - past karma', 'षष्ट्यंश (D60) - पूर्व कर्म'),
};
