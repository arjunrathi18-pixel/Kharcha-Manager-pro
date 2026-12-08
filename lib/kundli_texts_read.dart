import 'kundli_texts_core.dart';

// Readings for the Lagna, Moon sign, Nakshatra, houses and planets.

const List<Tx> ascendantReading = [
  Tx(
      'Aries rising: you are energetic, direct and brave, with a pioneering streak. You like to start things and lead from the front. Patience and a calm temper bring you the best results.',
      'मेष लग्न: आप ऊर्जावान, सीधे और साहसी हैं, और नई शुरुआत करने वाले स्वभाव के हैं। आप आगे बढ़कर नेतृत्व करना पसंद करते हैं। धैर्य और शांत स्वभाव से आपको सबसे अच्छे परिणाम मिलते हैं।'),
  Tx(
      'Taurus rising: you are steady, practical and loyal, and you value comfort, good food and beauty. You build slowly but surely. Stubbornness is the thing to watch; flexibility opens more doors.',
      'वृषभ लग्न: आप स्थिर, व्यावहारिक और वफ़ादार हैं, और आराम, अच्छे भोजन तथा सुंदरता को महत्व देते हैं। आप धीरे पर पक्का निर्माण करते हैं। ज़िद पर ध्यान रखें; लचीलापन अधिक अवसर खोलता है।'),
  Tx(
      'Gemini rising: you are curious, quick-witted and a good talker, comfortable with many subjects and people. You adapt easily. Restlessness can scatter your energy, so focus on one goal at a time.',
      'मिथुन लग्न: आप जिज्ञासु, तेज़ बुद्धि वाले और अच्छे वक्ता हैं, और कई विषयों व लोगों के साथ सहज रहते हैं। आप आसानी से ढल जाते हैं। बेचैनी से ऊर्जा बिखर सकती है, इसलिए एक समय में एक लक्ष्य पर ध्यान दें।'),
  Tx(
      'Cancer rising: you are sensitive, caring and deeply attached to family and home, with strong intuition. You protect the people you love. Mood swings are natural; regular routine and rest keep you balanced.',
      'कर्क लग्न: आप संवेदनशील, देखभाल करने वाले और परिवार व घर से गहरे जुड़े हैं, और आपकी अंतर्ज्ञान शक्ति अच्छी है। आप अपनों की रक्षा करते हैं। मन का उतार-चढ़ाव स्वाभाविक है; नियमित दिनचर्या और आराम आपको संतुलित रखते हैं।'),
  Tx(
      'Leo rising: you are confident, generous and dignified, with natural leadership and a warm heart. People notice you. Pride can hurt relationships, so listen as much as you lead.',
      'सिंह लग्न: आप आत्मविश्वासी, उदार और गरिमामय हैं, स्वाभाविक नेतृत्व और गर्मजोशी के साथ। लोग आपको ध्यान से देखते हैं। अहंकार रिश्तों को चोट पहुँचा सकता है, इसलिए नेतृत्व के साथ सुनना भी सीखें।'),
  Tx(
      'Virgo rising: you are analytical, careful and helpful, with an eye for detail and a love of order. You do well in work that needs skill. Over-worry and self-criticism are the weak spots; be kind to yourself.',
      'कन्या लग्न: आप विश्लेषण करने वाले, सावधान और सहायक हैं, बारीकियों पर नज़र और व्यवस्था पसंद करने वाले। कुशलता वाले कामों में आप सफल होते हैं। अधिक चिंता और आत्म-आलोचना कमज़ोरी है; खुद के प्रति नरम रहें।'),
  Tx(
      'Libra rising: you are balanced, fair-minded and sociable, with good taste and a gift for relationships. You dislike conflict. Indecision can delay you; decide with a clear head, then move on.',
      'तुला लग्न: आप संतुलित, न्यायप्रिय और मिलनसार हैं, अच्छी पसंद और रिश्ते निभाने की कला के साथ। आपको झगड़ा पसंद नहीं। निर्णय में देरी हो सकती है; साफ़ मन से तय करें और आगे बढ़ें।'),
  Tx(
      'Scorpio rising: you are intense, determined and private, with deep focus and great staying power. You see what is hidden. Jealousy and holding grudges are the risks; forgiveness frees your strength.',
      'वृश्चिक लग्न: आप गहरे, दृढ़ और अंतर्मुखी हैं, तीव्र एकाग्रता और सहनशक्ति के साथ। आप छिपी बातों को देख लेते हैं। ईर्ष्या और द्वेष पालना जोखिम है; क्षमा से आपकी शक्ति मुक्त होती है।'),
  Tx(
      'Sagittarius rising: you are optimistic, honest and freedom-loving, drawn to learning, travel and philosophy. You inspire others. Over-promising and bluntness can cause trouble; think before you commit.',
      'धनु लग्न: आप आशावादी, ईमानदार और स्वतंत्रता-प्रेमी हैं, पढ़ाई, यात्रा और दर्शन की ओर आकर्षित। आप दूसरों को प्रेरित करते हैं। ज़्यादा वादे करना और कठोर बोलना परेशानी बन सकता है; वचन देने से पहले सोचें।'),
  Tx(
      'Capricorn rising: you are disciplined, ambitious and responsible, and you grow stronger with age. You respect hard work. Seriousness can turn into worry; make room for rest and joy.',
      'मकर लग्न: आप अनुशासित, महत्वाकांक्षी और ज़िम्मेदार हैं, और उम्र के साथ और मज़बूत होते हैं। आप परिश्रम का सम्मान करते हैं। गंभीरता चिंता में बदल सकती है; आराम और आनंद के लिए भी जगह रखें।'),
  Tx(
      'Aquarius rising: you are original, independent and humane, a thinker who cares about the larger group. You like new ideas. Detachment can look like coldness; show your warmth to those close to you.',
      'कुंभ लग्न: आप मौलिक, स्वतंत्र और मानवीय हैं, ऐसे विचारक जो समाज के बारे में सोचते हैं। आपको नए विचार पसंद हैं। अलगाव ठंडेपन जैसा दिख सकता है; अपनों को अपनी गर्मजोशी दिखाएँ।'),
  Tx(
      'Pisces rising: you are compassionate, imaginative and spiritual, with deep feeling and creativity. You adapt to people easily. Escapism and over-giving are the risks; keep healthy boundaries.',
      'मीन लग्न: आप करुणामय, कल्पनाशील और आध्यात्मिक हैं, गहरी भावना और रचनात्मकता के साथ। आप लोगों के साथ आसानी से ढल जाते हैं। पलायन और ज़रूरत से ज़्यादा देना जोखिम है; स्वस्थ सीमाएँ रखें।'),
];

const List<Tx> moonSignReading = [
  Tx(
      'Moon in Aries: your mind is quick, courageous and eager to act. You feel strongly and react fast, then move on. Learning to pause before reacting keeps your relationships smooth.',
      'चंद्र मेष में: आपका मन तेज़, साहसी और कर्म के लिए उत्सुक है। आप गहराई से महसूस करते हैं, जल्दी प्रतिक्रिया देते हैं और फिर आगे बढ़ जाते हैं। प्रतिक्रिया से पहले रुकना सीखें तो रिश्ते सहज रहते हैं।'),
  Tx(
      'Moon in Taurus (exalted): your mind is calm, steady and loves comfort and beauty. You are loyal and enjoy music, food and nature. Security gives you peace; change is better taken slowly.',
      'चंद्र वृषभ में (उच्च): आपका मन शांत, स्थिर है और आराम व सुंदरता को पसंद करता है। आप वफ़ादार हैं और संगीत, भोजन तथा प्रकृति का आनंद लेते हैं। सुरक्षा आपको शांति देती है; बदलाव धीरे-धीरे लें।'),
  Tx(
      'Moon in Gemini: your mind is curious, talkative and always collecting information. You need variety and company. A busy mind can tire you; quiet time and one clear focus help.',
      'चंद्र मिथुन में: आपका मन जिज्ञासु, बातूनी और हमेशा जानकारी जुटाने वाला है। आपको विविधता और साथ चाहिए। व्यस्त मन थका सकता है; शांत समय और एक स्पष्ट लक्ष्य मदद करते हैं।'),
  Tx(
      'Moon in Cancer (own sign): your mind is gentle, caring and rooted in family and memories. Your feelings run deep and your intuition is strong. Protect your peace of mind and avoid carrying old hurts.',
      'चंद्र कर्क में (स्वराशि): आपका मन कोमल, देखभाल करने वाला और परिवार व यादों से जुड़ा है। भावनाएँ गहरी और अंतर्ज्ञान मज़बूत है। अपनी मानसिक शांति की रक्षा करें और पुरानी चोटें ढोने से बचें।'),
  Tx(
      'Moon in Leo: your mind is proud, warm-hearted and wants respect and appreciation. You are generous and loyal. Remember that quiet kindness also earns respect; avoid taking small things to heart.',
      'चंद्र सिंह में: आपका मन स्वाभिमानी, गर्मजोशी भरा है और सम्मान व सराहना चाहता है। आप उदार और वफ़ादार हैं। याद रखें कि शांत दयालुता भी सम्मान दिलाती है; छोटी बातों को दिल पर न लें।'),
  Tx(
      'Moon in Virgo: your mind is careful, practical and helpful, always improving things. You notice detail and like order. Worry is your weak point; trust the process and rest your mind.',
      'चंद्र कन्या में: आपका मन सावधान, व्यावहारिक और सहायक है, हमेशा चीज़ों को बेहतर बनाने वाला। आप बारीकी देखते हैं और व्यवस्था पसंद करते हैं। चिंता कमज़ोर पक्ष है; प्रक्रिया पर भरोसा रखें और मन को आराम दें।'),
  Tx(
      'Moon in Libra: your mind seeks harmony, fairness and company. You are gentle and artistic. Peace matters to you so much that you may avoid saying hard things; kind honesty serves you better.',
      'चंद्र तुला में: आपका मन सामंजस्य, न्याय और साथ चाहता है। आप कोमल और कलाप्रेमी हैं। शांति आपके लिए इतनी अहम है कि कठिन बातें कहने से बच सकते हैं; दयालु ईमानदारी आपके लिए बेहतर है।'),
  Tx(
      'Moon in Scorpio (debilitated): your feelings are intense and deep, and you hide a lot behind a calm face. You are strong in a crisis and can transform yourself. Learn to share feelings and let go of suspicion.',
      'चंद्र वृश्चिक में (नीच): आपकी भावनाएँ तीव्र और गहरी हैं, और आप शांत चेहरे के पीछे बहुत कुछ छिपाते हैं। संकट में आप मज़बूत रहते हैं और खुद को बदल सकते हैं। भावनाएँ बाँटना और शक करना छोड़ना सीखें।'),
  Tx(
      'Moon in Sagittarius: your mind is optimistic, free and searching for meaning. You enjoy travel, learning and honest talk. Restlessness and bluntness need watching; stay grounded in practical steps.',
      'चंद्र धनु में: आपका मन आशावादी, स्वतंत्र और अर्थ की खोज में रहने वाला है। आपको यात्रा, पढ़ाई और खरी बात पसंद है। बेचैनी और कठोर बोल पर ध्यान रखें; व्यावहारिक कदमों से जुड़े रहें।'),
  Tx(
      'Moon in Capricorn: your mind is serious, disciplined and responsible. You hide feelings and carry duties quietly. Allow yourself warmth and rest; not everything has to be earned.',
      'चंद्र मकर में: आपका मन गंभीर, अनुशासित और ज़िम्मेदार है। आप भावनाएँ छिपाकर चुपचाप कर्तव्य निभाते हैं। खुद को स्नेह और आराम की अनुमति दें; हर चीज़ कमानी ज़रूरी नहीं।'),
  Tx(
      'Moon in Aquarius: your mind is independent, thoughtful and friendly towards many, yet needs its own space. You like ideas and causes. Let people close; emotional distance can feel lonely.',
      'चंद्र कुंभ में: आपका मन स्वतंत्र, विचारशील और कई लोगों के प्रति मित्रवत है, पर उसे अपनी जगह चाहिए। आपको विचार और उद्देश्य पसंद हैं। लोगों को पास आने दें; भावनात्मक दूरी अकेलापन दे सकती है।'),
  Tx(
      'Moon in Pisces: your mind is tender, imaginative and absorbs the feelings of others. You are drawn to art, faith and service. Protect yourself from over-sensitivity and keep a steady routine.',
      'चंद्र मीन में: आपका मन कोमल, कल्पनाशील है और दूसरों की भावनाएँ सोख लेता है। आप कला, आस्था और सेवा की ओर आकर्षित हैं। अति-संवेदनशीलता से खुद को बचाएँ और नियमित दिनचर्या रखें।'),
];

const List<Tx> nakshatraReading = [
  Tx('Quick, energetic and a natural starter. Healing and helping come easily. Impatience is the thing to watch.', 'तेज़, ऊर्जावान और स्वाभाविक रूप से शुरुआत करने वाला। उपचार और सहायता आसानी से आती है। अधीरता पर ध्यान रखें।'),
  Tx('Intense and responsible, able to carry heavy burdens. Strong sense of duty and transformation. Learn to balance pleasure and restraint.', 'तीव्र और ज़िम्मेदार, भारी बोझ उठाने में सक्षम। कर्तव्य और परिवर्तन की प्रबल भावना। सुख और संयम में संतुलन सीखें।'),
  Tx('Sharp, bold and purifying, like fire. Honest and protective, with a critical eye. Soften the tongue and the temper.', 'तेज़, निडर और शुद्ध करने वाला, अग्नि जैसा। ईमानदार और रक्षक, आलोचनात्मक दृष्टि वाला। वाणी और क्रोध को नरम रखें।'),
  Tx('Charming, creative and fond of comfort and beauty. Grows well in whatever is planted. Attachment and possessiveness need care.', 'आकर्षक, रचनात्मक और आराम व सुंदरता का प्रेमी। जो भी बोया जाए उसमें अच्छी वृद्धि। लगाव और अधिकार भावना पर ध्यान दें।'),
  Tx('Curious and gentle, always searching and exploring. Good with words and ideas. Restlessness can keep you from settling.', 'जिज्ञासु और कोमल, हमेशा खोज और अन्वेषण में। शब्दों और विचारों में अच्छा। बेचैनी स्थिर होने से रोक सकती है।'),
  Tx('Deep feelings, storms that clear into new understanding. Sharp mind and a researcher\'s nature. Learn to calm strong emotions.', 'गहरी भावनाएँ, तूफ़ान जो नई समझ में बदलते हैं। तेज़ बुद्धि और शोधकर्ता स्वभाव। तीव्र भावनाओं को शांत करना सीखें।'),
  Tx('Optimistic and kind, able to return after setbacks. Loves home and simple goodness. Do not give up too easily or too soon.', 'आशावादी और दयालु, असफलता के बाद वापसी करने में सक्षम। घर और सादगी से प्रेम। बहुत जल्दी हार न मानें।'),
  Tx('Nourishing, wise and dutiful, considered the most auspicious nakshatra. Supports and guides others. Do not carry everyone else\'s burdens.', 'पोषण देने वाला, बुद्धिमान और कर्तव्यनिष्ठ, सबसे शुभ नक्षत्रों में माना जाता है। दूसरों को सहारा और मार्ग देता है। सबका बोझ अपने ऊपर न लें।'),
  Tx('Intuitive, strategic and perceptive, with hypnotic charm. Understands hidden motives. Guard against suspicion and secrecy.', 'अंतर्ज्ञानी, रणनीतिक और सूक्ष्म दृष्टि वाला, मोहक व्यक्तित्व के साथ। छिपे इरादे समझता है। शक और गोपनीयता से बचें।'),
  Tx('Regal, proud of heritage and good at authority. Respects ancestors and tradition. Pride needs humility.', 'राजसी, अपनी विरासत पर गर्व करने वाला और अधिकार में कुशल। पूर्वजों और परंपरा का सम्मान करता है। गर्व के साथ विनम्रता ज़रूरी है।'),
  Tx('Pleasure-loving, creative and sociable, generous with time and affection. Enjoys art and company. Rest is good, but do not drift.', 'आनंदप्रिय, रचनात्मक और मिलनसार, समय और स्नेह में उदार। कला और संगति का आनंद लेता है। आराम अच्छा है, पर भटकें नहीं।'),
  Tx('Helpful, reliable and a good friend, keeps promises and contracts. Steady in service. Do not let kindness be taken for granted.', 'सहायक, भरोसेमंद और अच्छा मित्र, वादे और अनुबंध निभाने वाला। सेवा में स्थिर। अपनी दयालुता का फ़ायदा न उठाने दें।'),
  Tx('Skilful with the hands, clever and resourceful, with a sense of humour. Good at crafts and trade. Avoid cleverness that turns into shortcuts.', 'हाथों से कुशल, चतुर और साधन-संपन्न, हास्य-बोध के साथ। शिल्प और व्यापार में अच्छा। चतुराई को शॉर्टकट में न बदलने दें।'),
  Tx('Artistic, attractive and brilliant, a maker and designer. Likes beauty and precision. Be careful of vanity and restlessness.', 'कलात्मक, आकर्षक और प्रतिभाशाली, निर्माता और डिज़ाइनर। सुंदरता और सटीकता पसंद। घमंड और बेचैनी से सावधान रहें।'),
  Tx('Independent, flexible like wind, good at trade and bargaining. Loves freedom. Learn to stay committed.', 'स्वतंत्र, हवा की तरह लचीला, व्यापार और मोल-भाव में अच्छा। स्वतंत्रता से प्रेम। प्रतिबद्ध रहना सीखें।'),
  Tx('Determined and goal-driven with great ambition. Works hard to reach what it sets out for. Avoid jealousy and single-minded pushing.', 'दृढ़ और लक्ष्य-केंद्रित, बड़ी महत्वाकांक्षा के साथ। निर्धारित लक्ष्य के लिए कड़ी मेहनत। ईर्ष्या और एकतरफ़ा ज़ोर से बचें।'),
  Tx('Devoted friend, organised and loyal. Often succeeds away from the birthplace. Do not let devotion turn into hurt or jealousy.', 'समर्पित मित्र, संगठित और वफ़ादार। अक्सर जन्मस्थान से दूर सफल होता है। समर्पण को आहत या ईर्ष्या में न बदलने दें।'),
  Tx('Protective, senior in spirit and brave, a natural leader. Strong sense of status. Pride and the wish to control need softening.', 'रक्षक, आत्मा से वरिष्ठ और बहादुर, स्वाभाविक नेता। प्रतिष्ठा की प्रबल भावना। गर्व और नियंत्रण की इच्छा को नरम करें।'),
  Tx('Investigative, goes to the root of things and loves truth. Life may bring sudden changes that rebuild you. Do not break what you can mend.', 'अन्वेषक, चीज़ों की जड़ तक जाता है और सत्य से प्रेम करता है। जीवन अचानक बदलाव लाकर आपको नया गढ़ सकता है। जो सुधारा जा सके उसे तोड़ें नहीं।'),
  Tx('Invincible in spirit, optimistic and persuasive. Good at debate and inspiring others. Avoid over-confidence.', 'आत्मा से अजेय, आशावादी और प्रेरक वक्ता। बहस और दूसरों को प्रेरित करने में अच्छा। अति-आत्मविश्वास से बचें।'),
  Tx('Principled, patient and a source of lasting victory. Respected for fairness and effort. Success comes late but stays.', 'सिद्धांतवादी, धैर्यवान और स्थायी विजय का स्रोत। न्याय और परिश्रम के लिए सम्मानित। सफलता देर से आती है पर टिकती है।'),
  Tx('A listener and learner, good at communication and connecting people. Values knowledge and tradition. Gossip and over-listening can distract.', 'श्रोता और विद्यार्थी, संवाद और लोगों को जोड़ने में अच्छा। ज्ञान और परंपरा को महत्व देता है। गपशप और अति-श्रवण भटका सकते हैं।'),
  Tx('Rhythmic and ambitious, linked with wealth, music and generosity. Good at group work. Do not let ambition crowd out family time.', 'लयपूर्ण और महत्वाकांक्षी, धन, संगीत और उदारता से जुड़ा। समूह में काम करने में अच्छा। महत्वाकांक्षा को पारिवारिक समय पर हावी न होने दें।'),
  Tx('A healer and independent thinker, private and research-minded. Often drawn to unusual fields. Loneliness is the risk; keep some company.', 'उपचारक और स्वतंत्र विचारक, निजी और शोध-प्रवृत्त। अक्सर असामान्य क्षेत्रों की ओर आकर्षित। अकेलापन जोखिम है; कुछ संगति रखें।'),
  Tx('Intense and idealistic, ready to transform self and others. Can burn with strong convictions. Channel the fire into constructive work.', 'तीव्र और आदर्शवादी, खुद को और दूसरों को बदलने के लिए तैयार। प्रबल विश्वासों से जल सकता है। इस अग्नि को रचनात्मक कार्य में लगाएँ।'),
  Tx('Deep, calm and wise, charitable and patient. Handles sorrow well and helps others. Avoid laziness and over-withdrawal.', 'गहरा, शांत और बुद्धिमान, दानशील और धैर्यवान। दुख को अच्छी तरह सँभालता है और दूसरों की मदद करता है। आलस्य और अति-एकांत से बचें।'),
  Tx('Caring and protective, a guide for travellers, with artistic and compassionate nature. Ends cycles gently. Do not neglect your own needs.', 'देखभाल करने वाला और रक्षक, यात्रियों का मार्गदर्शक, कलात्मक और करुणामय स्वभाव। चक्रों को सहजता से पूरा करता है। अपनी ज़रूरतों की उपेक्षा न करें।'),
];

// short meanings of the 12 houses and of the planets
const List<Tx> houseThemes = [
  Tx('self, body and nature', 'स्वयं, शरीर और स्वभाव'),
  Tx('family, speech and savings', 'परिवार, वाणी और संचित धन'),
  Tx('courage, effort and siblings', 'साहस, प्रयास और भाई-बहन'),
  Tx('mother, home and peace of mind', 'माता, घर और मन की शांति'),
  Tx('children, learning and creativity', 'संतान, विद्या और रचनात्मकता'),
  Tx('health, debts, rivals and service', 'स्वास्थ्य, ऋण, प्रतिद्वंद्वी और सेवा'),
  Tx('marriage and partnerships', 'विवाह और साझेदारी'),
  Tx('sudden change, longevity and research', 'अचानक परिवर्तन, आयु और शोध'),
  Tx('fortune, dharma, father and teachers', 'भाग्य, धर्म, पिता और गुरु'),
  Tx('career, status and karma', 'कर्म, करियर और प्रतिष्ठा'),
  Tx('gains, friends and fulfilment of wishes', 'लाभ, मित्र और इच्छापूर्ति'),
  Tx('expenses, losses, sleep, foreign lands and moksha', 'व्यय, हानि, नींद, विदेश और मोक्ष'),
];

const List<Tx> planetThemes = [
  Tx('the soul, confidence, authority, father and government', 'आत्मा, आत्मविश्वास, अधिकार, पिता और सरकार'),
  Tx('the mind, emotions, mother and peace', 'मन, भावनाएँ, माता और शांति'),
  Tx('energy, courage, action and land', 'ऊर्जा, साहस, कर्म और भूमि'),
  Tx('intellect, speech, trade and learning', 'बुद्धि, वाणी, व्यापार और शिक्षा'),
  Tx('wisdom, luck, teachers and children', 'ज्ञान, भाग्य, गुरु और संतान'),
  Tx('love, comfort, art and the spouse', 'प्रेम, सुख, कला और जीवनसाथी'),
  Tx('discipline, hard work, delay and justice', 'अनुशासन, परिश्रम, देरी और न्याय'),
  Tx('ambition, unusual paths, foreign links and sudden rise', 'महत्वाकांक्षा, अलग राहें, विदेश संबंध और अचानक उन्नति'),
  Tx('detachment, spirituality and skills from the past', 'वैराग्य, आध्यात्म और पूर्व के गुण'),
];

const List<Tx> houseOrdinal = [
  Tx('1st', '1ले'), Tx('2nd', '2रे'), Tx('3rd', '3रे'), Tx('4th', '4थे'), Tx('5th', '5वें'), Tx('6th', '6ठे'),
  Tx('7th', '7वें'), Tx('8th', '8वें'), Tx('9th', '9वें'), Tx('10th', '10वें'), Tx('11th', '11वें'), Tx('12th', '12वें'),
];

String _quality(int planet, int house) {
  const kendra = [1, 4, 7, 10];
  const trikona = [5, 9];
  const upachaya = [3, 6, 10, 11];
  const dusthana = [6, 8, 12];
  final benefic = planet == 1 || planet == 3 || planet == 4 || planet == 5;
  if (benefic) {
    if (kendra.contains(house) || trikona.contains(house) || house == 2 || house == 11) return 'good';
    if (dusthana.contains(house)) return 'care';
    return 'mixed';
  }
  if (upachaya.contains(house)) return 'effort';
  if (kendra.contains(house) || house == 8 || house == 12) return 'care';
  return 'mixed';
}

const Map<String, Tx> _qualityText = {
  'good': Tx('This is a supportive placement; the matters of this house tend to be helped.', 'यह सहायक स्थिति है; इस भाव के विषयों में सहयोग मिलने की संभावना रहती है।'),
  'effort': Tx('This planet does well here: results come through effort and grow with time.', 'यह ग्रह यहाँ अच्छा करता है: परिणाम प्रयास से आते हैं और समय के साथ बढ़ते हैं।'),
  'care': Tx('This placement asks for care and patience in the matters of this house.', 'यह स्थिति इस भाव के विषयों में सावधानी और धैर्य माँगती है।'),
  'mixed': Tx('Results are mixed and depend on the sign it is in and on the dasha running.', 'परिणाम मिले-जुले हैं और ग्रह की राशि तथा चल रही दशा पर निर्भर करते हैं।'),
};

const Map<String, Tx> _dignityText = {
  'exalted': Tx('It is exalted, so its good results are strengthened.', 'यह उच्च का है, इसलिए इसके शुभ फल बढ़ जाते हैं।'),
  'moolatrikona': Tx('It is in its moolatrikona sign, a very strong position.', 'यह अपने मूलत्रिकोण में है, जो बहुत मज़बूत स्थिति है।'),
  'own': Tx('It is in its own sign, so it is comfortable and strong.', 'यह अपनी राशि में है, इसलिए सहज और बलवान है।'),
  'friend': Tx('It is in a friend\'s sign, which supports it.', 'यह मित्र की राशि में है, जो इसे सहारा देती है।'),
  'neutral': Tx('It is in a neutral sign, so it works at an ordinary level.', 'यह सम राशि में है, इसलिए सामान्य स्तर पर कार्य करता है।'),
  'enemy': Tx('It is in an enemy sign, so it works with some struggle.', 'यह शत्रु राशि में है, इसलिए कुछ संघर्ष के साथ कार्य करता है।'),
  'debilitated': Tx('It is debilitated, so it needs support; a cancellation (Neecha Bhanga) can change this.', 'यह नीच का है, इसलिए सहारे की ज़रूरत है; नीच भंग होने पर स्थिति बदल सकती है।'),
};

// "Planet in house" reading built from the meaning of the planet, the house and its strength.
String planetInHouse(int planet, int house, String dignity, bool retro, bool combust, String lang) {
  final hi = lang == 'hi';
  final pn = planetNames[planet].of(lang);
  final ht = houseThemes[house - 1].of(lang);
  final pt = planetThemes[planet].of(lang);
  final buf = StringBuffer();
  if (hi) {
    buf.write('$pn ${houseOrdinal[house - 1].hi} भाव ($ht) में है। $pn $pt का कारक है, इसलिए $ht के क्षेत्र में इन बातों का रंग दिखाई देता है। ');
  } else {
    buf.write('$pn is in the ${houseOrdinal[house - 1].en} house ($ht). $pn stands for $pt, so these things colour the area of $ht. ');
  }
  buf.write('${_qualityText[_quality(planet, house)]!.of(lang)} ');
  if (dignity.isNotEmpty) buf.write('${_dignityText[dignity]!.of(lang)} ');
  if (retro && planet < 7) {
    buf.write(hi ? 'यह वक्री है: इसके फल भीतर की ओर, देर से या दोबारा विचार के बाद मिलते हैं। ' : 'It is retrograde: its results turn inward and tend to come late or after a second look. ');
  }
  if (combust) {
    buf.write(hi ? 'यह सूर्य के बहुत पास (अस्त) है, इसलिए इसके कारकत्व कुछ दबे रहते हैं।' : 'It is very close to the Sun (combust), so its matters stay somewhat subdued.');
  }
  return buf.toString().trim();
}

const List<Tx> dashaLordTheme = [
  Tx('This period brings focus on identity, career, authority and dealings with father and government. Confidence and responsibility grow; ego needs watching.', 'यह समय पहचान, करियर, अधिकार तथा पिता और सरकार से जुड़े मामलों पर ध्यान लाता है। आत्मविश्वास और ज़िम्मेदारी बढ़ती है; अहंकार पर ध्यान रखें।'),
  Tx('This period brings focus on the mind, emotions, home, mother and public contact. Moods and changes of place are common; peace of mind is the key.', 'यह समय मन, भावनाओं, घर, माता और जन-संपर्क पर ध्यान लाता है। मनोदशा और स्थान-परिवर्तन आम हैं; मन की शांति मुख्य है।'),
  Tx('This period brings energy, courage and action, with matters of land, property, siblings and competition. Use the drive wisely and avoid haste and quarrels.', 'यह समय ऊर्जा, साहस और कर्म लाता है, साथ में भूमि, संपत्ति, भाई-बहन और प्रतिस्पर्धा के मामले। जोश का सही उपयोग करें और जल्दबाज़ी व झगड़ों से बचें।'),
  Tx('This period brings focus on learning, speech, business and communication. Good for studies, trade and skills; avoid scattered effort and over-thinking.', 'यह समय पढ़ाई, वाणी, व्यापार और संवाद पर ध्यान लाता है। अध्ययन, व्यापार और कौशल के लिए अच्छा; बिखरे प्रयास और अति-सोच से बचें।'),
  Tx('This period brings growth, wisdom, good fortune and support from teachers and elders, with matters of children and education. Faith and generosity bring the best results.', 'यह समय वृद्धि, ज्ञान, सौभाग्य और गुरुजनों व बड़ों का सहयोग लाता है, साथ में संतान और शिक्षा के मामले। आस्था और उदारता से सबसे अच्छे परिणाम मिलते हैं।'),
  Tx('This period brings focus on love, marriage, comfort, art and money. Good for relationships and enjoyment; avoid excess and laziness.', 'यह समय प्रेम, विवाह, सुख-सुविधा, कला और धन पर ध्यान लाता है। संबंधों और आनंद के लिए अच्छा; अति और आलस्य से बचें।'),
  Tx('This period brings discipline, hard work, responsibility and some delay. Results come slowly but last; steady effort, patience and service are rewarded.', 'यह समय अनुशासन, कठोर परिश्रम, ज़िम्मेदारी और कुछ देरी लाता है। परिणाम धीरे आते हैं पर टिकते हैं; लगातार प्रयास, धैर्य और सेवा का फल मिलता है।'),
  Tx('This period brings ambition, unusual opportunities, foreign links and sudden changes. Rise can be quick, so stay honest and avoid shortcuts and confusion.', 'यह समय महत्वाकांक्षा, असामान्य अवसर, विदेश संबंध और अचानक बदलाव लाता है। उन्नति तेज़ हो सकती है, इसलिए ईमानदार रहें और शॉर्टकट व भ्रम से बचें।'),
  Tx('This period brings detachment, spiritual interest, research and endings that make room for new beginnings. Inner growth is strong; worldly results can feel uneven.', 'यह समय वैराग्य, आध्यात्मिक रुचि, शोध और ऐसे अंत लाता है जो नई शुरुआत की जगह बनाते हैं। आंतरिक विकास प्रबल है; सांसारिक परिणाम असमान लग सकते हैं।'),
];
