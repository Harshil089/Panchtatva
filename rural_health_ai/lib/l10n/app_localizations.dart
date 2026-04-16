import 'package:flutter/widgets.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(result != null, 'No AppLocalizations found in context');
    return result!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Rural Health AI',
      'chooseLanguage': 'Choose your language',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
      'sampleEnglish': 'Hello, let us start a health checkup.',
      'sampleHindi': 'नमस्ते, आइए स्वास्थ्य जांच शुरू करें।',
      'sampleMarathi': 'नमस्कार, आरोग्य तपासणी सुरू करूया.',
      'welcomeGreeting': 'Welcome back. Let us begin your health checkup.',
      'newCheckup': 'New Checkup',
      'myReports': 'My Reports',
      'healthTips': 'Health Tips',
      'startCheckupPrompt': 'Say start checkup to begin.',
      'offlineWorks': 'Risk inference, saved reports, and explanations still work offline.',
      'online': 'Online',
      'offline': 'Offline',
      'checkupIntroTitle': 'Five-step guided screening',
      'checkupIntroBody': 'Capture basic details, measurements, lifestyle, and symptoms before reviewing risks.',
      'continue': 'Next',
      'back': 'Back',
      'seeResults': 'See results',
      'saveToReport': 'Save to report',
      'speak': 'Speak',
      'simulateChanges': 'Simulate Changes',
      'whatCanIDo': 'What can I do?',
      'explain': 'Explain',
      'yourHealthReport': 'Your Health Report',
      'resultsReady': 'Your results are ready. I will explain each one.',
      'stepsToImprove': 'Steps to improve your health',
      'share': 'Share',
      'report': 'Report',
      'languageSet': 'Language saved',
      'savedReport': 'Saved to report',
      'listenRecommendations': 'Read recommendations aloud',
      'repeatQuestion': 'Repeat question',
      'shareSoon': 'Share will be available soon.',
      'step1Question': 'What is the age of the person?',
      'step2Question': 'What is the person\'s height and weight?',
      'step3Question': 'Do you have any blood pressure or blood test readings?',
      'step4Question': 'I will ask about your daily habits.',
      'step5Question': 'Do you have any of these symptoms?',
      'age': 'Age',
      'years': 'years',
      'sex': 'Sex',
      'male': 'Male',
      'female': 'Female',
      'other': 'Other',
      'pregnancy': 'Is the person pregnant?',
      'yes': 'Yes',
      'no': 'No',
      'height': 'Height',
      'weight': 'Weight',
      'bmi': 'BMI',
      'underweight': 'Underweight',
      'normal': 'Normal',
      'overweight': 'Overweight',
      'obese': 'Obese',
      'bloodPressure': 'Blood Pressure',
      'glucose': 'Glucose',
      'hemoglobin': 'Hemoglobin',
      'scanFromDevice': 'Scan from device',
      'skipIfUnavailable': 'Skip if unavailable',
      'bloodPressureInfo': 'Blood pressure is the force of blood pushing through the vessels.',
      'glucoseInfo': 'Glucose is the sugar level in the blood, from fasting or random testing.',
      'hemoglobinInfo': 'Hemoglobin is the blood protein that carries oxygen in the body.',
      'smoking': 'Smoking',
      'alcohol': 'Alcohol',
      'physicalActivity': 'Physical activity',
      'saltIntake': 'Salt intake',
      'dietQuality': 'Diet quality',
      'never': 'Never',
      'sometimes': 'Sometimes',
      'often': 'Often',
      'daily': 'Daily',
      'none': 'None',
      'light': 'Light (< 30 min)',
      'moderate': 'Moderate (30–60 min)',
      'active': 'Active (> 60 min)',
      'low': 'Low',
      'medium': 'Medium',
      'high': 'High',
      'veryHigh': 'Very High',
      'poor': 'Poor',
      'fair': 'Fair',
      'good': 'Good',
      'veryGood': 'Very Good',
      'fatigue': 'Fatigue',
      'dizziness': 'Dizziness',
      'frequentUrination': 'Frequent urination',
      'blurredVision': 'Blurred vision',
      'headaches': 'Headaches',
      'shortnessOfBreath': 'Shortness of breath',
      'paleSkin': 'Pale skin',
      'swollenFeet': 'Swollen feet',
      'noneOfTheAbove': 'None of the above',
      'symptomVoiceHint': 'Say the symptoms you have, like tiredness or dizziness.',
      'diabetes': 'Diabetes',
      'hypertension': 'Blood Pressure',
      'anemia': 'Anemia',
      'confidenceLow': 'Low confidence',
      'confidenceMedium': 'Medium confidence',
      'confidenceHigh': 'High confidence',
      'keyFactors': 'Key factors',
      'whatThisMeans': 'What this means',
      'needsAttention': 'This needs attention. Please visit a health center soon.',
      'lifestyleHelp': 'You can reduce this risk with lifestyle changes.',
      'healthyHabits': 'Keep up your healthy habits.',
      'tapToRepeat': 'Tap to repeat question',
      'listening': 'Listening...',
      'voicePrompt': 'Tap the mic and answer by voice.',
      'household': 'Household',
      'reportUnavailable': 'No report found for this checkup yet.',
      'voice': 'Voice',
      'systolic': 'Systolic',
      'diastolic': 'Diastolic',
      'ok': 'OK',
      'ocrStub': 'OCR import will be connected in the next build.',
      'probability': 'Probability',
      'village': 'Village',
      'demoHousehold': 'Demo household',
      'loadingReport': 'Loading report...',
      'inferenceError': 'Unable to run inference right now.',
      'askHealthQuestion': 'Ask a health question',
      'askAnything': 'Ask anything about diabetes, blood pressure, or anemia',
      'awarenessDisclaimer': 'This information is for awareness only. Please visit a health center for personal advice.',
      'generatingAiExplanation': 'Generating AI explanation...',
      'aiGenerated': 'AI generated',
      'aiEnhanced': 'AI enhanced',
      'localAiInfo': 'This explanation was generated on your device without internet.',
      'expertMode': 'Expert mode',
      'rawProbability': 'Raw probability',
      'featureValues': 'Feature values',
      'estimatedValue': 'Estimated',
      'betterAccuracyHint': 'Estimated — please enter actual value for better accuracy',
      'downloadAiModel': 'AI assistant needs 2GB storage. Download now?',
      'downloadNow': 'Download now',
      'later': 'Later',
    },
    'hi': {
      'appTitle': 'ग्रामीण स्वास्थ्य एआई',
      'chooseLanguage': 'अपनी भाषा चुनें',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
      'sampleEnglish': 'Hello, let us start a health checkup.',
      'sampleHindi': 'नमस्ते, आइए स्वास्थ्य जांच शुरू करें।',
      'sampleMarathi': 'नमस्कार, आरोग्य तपासणी सुरू करूया.',
      'welcomeGreeting': 'नमस्ते। आइए स्वास्थ्य जांच शुरू करें।',
      'newCheckup': 'नई जांच',
      'myReports': 'मेरी रिपोर्ट',
      'healthTips': 'स्वास्थ्य सुझाव',
      'startCheckupPrompt': 'शुरू करने के लिए स्टार्ट चेकअप कहें।',
      'offlineWorks': 'ऑफलाइन होने पर भी जोखिम, रिपोर्ट और समझाइश काम करती है।',
      'online': 'ऑनलाइन',
      'offline': 'ऑफलाइन',
      'checkupIntroTitle': 'पाँच चरणों वाली जांच',
      'checkupIntroBody': 'मूल जानकारी, माप, जीवनशैली और लक्षण भरें, फिर जोखिम देखें।',
      'continue': 'आगे',
      'back': 'पीछे',
      'seeResults': 'परिणाम देखें',
      'saveToReport': 'रिपोर्ट में सहेजें',
      'speak': 'सुनें',
      'simulateChanges': 'बदलाव देखें',
      'whatCanIDo': 'मैं क्या करूँ?',
      'explain': 'समझाएँ',
      'yourHealthReport': 'आपकी स्वास्थ्य रिपोर्ट',
      'resultsReady': 'आपके परिणाम तैयार हैं। मैं एक-एक करके समझाऊँगा।',
      'stepsToImprove': 'स्वास्थ्य सुधारने के कदम',
      'share': 'शेयर',
      'report': 'रिपोर्ट',
      'languageSet': 'भाषा सहेजी गई',
      'savedReport': 'रिपोर्ट में सहेजा गया',
      'listenRecommendations': 'सुझाव सुनें',
      'repeatQuestion': 'प्रश्न दोहराएँ',
      'shareSoon': 'शेयर सुविधा जल्द उपलब्ध होगी।',
      'step1Question': 'व्यक्ति की उम्र क्या है?',
      'step2Question': 'व्यक्ति की लंबाई और वजन क्या है?',
      'step3Question': 'क्या आपके पास रक्तचाप या रक्त जांच की रीडिंग है?',
      'step4Question': 'अब मैं आपकी दैनिक आदतों के बारे में पूछूँगा।',
      'step5Question': 'क्या आपको इनमें से कोई लक्षण हैं?',
      'age': 'उम्र',
      'years': 'वर्ष',
      'sex': 'लिंग',
      'male': 'पुरुष',
      'female': 'महिला',
      'other': 'अन्य',
      'pregnancy': 'क्या व्यक्ति गर्भवती है?',
      'yes': 'हाँ',
      'no': 'नहीं',
      'height': 'लंबाई',
      'weight': 'वजन',
      'bmi': 'बीएमआई',
      'underweight': 'कम वजन',
      'normal': 'सामान्य',
      'overweight': 'अधिक वजन',
      'obese': 'मोटापा',
      'bloodPressure': 'रक्तचाप',
      'glucose': 'ग्लूकोज़',
      'hemoglobin': 'हीमोग्लोबिन',
      'scanFromDevice': 'डिवाइस से स्कैन करें',
      'skipIfUnavailable': 'यदि उपलब्ध नहीं है तो छोड़ें',
      'bloodPressureInfo': 'रक्तचाप का मतलब है नसों में बहते खून का दबाव।',
      'glucoseInfo': 'ग्लूकोज़ खून में शुगर की मात्रा है।',
      'hemoglobinInfo': 'हीमोग्लोबिन खून में ऑक्सीजन ले जाने वाला प्रोटीन है।',
      'smoking': 'धूम्रपान',
      'alcohol': 'शराब',
      'physicalActivity': 'शारीरिक गतिविधि',
      'saltIntake': 'नमक का सेवन',
      'dietQuality': 'खान-पान की गुणवत्ता',
      'never': 'कभी नहीं',
      'sometimes': 'कभी-कभी',
      'often': 'अक्सर',
      'daily': 'रोज',
      'none': 'नहीं',
      'light': 'हल्का (< 30 मिनट)',
      'moderate': 'मध्यम (30–60 मिनट)',
      'active': 'सक्रिय (> 60 मिनट)',
      'low': 'कम',
      'medium': 'मध्यम',
      'high': 'उच्च',
      'veryHigh': 'बहुत अधिक',
      'poor': 'कमज़ोर',
      'fair': 'ठीक-ठाक',
      'good': 'अच्छा',
      'veryGood': 'बहुत अच्छा',
      'fatigue': 'थकान',
      'dizziness': 'चक्कर',
      'frequentUrination': 'बार-बार पेशाब',
      'blurredVision': 'धुंधला दिखाई देना',
      'headaches': 'सिरदर्द',
      'shortnessOfBreath': 'सांस फूलना',
      'paleSkin': 'पीली त्वचा',
      'swollenFeet': 'पैरों में सूजन',
      'noneOfTheAbove': 'इनमें से कोई नहीं',
      'symptomVoiceHint': 'अपनी तकलीफ़ें बोलकर बताएं, जैसे थकान या चक्कर।',
      'diabetes': 'मधुमेह',
      'hypertension': 'रक्तचाप',
      'anemia': 'अनीमिया',
      'confidenceLow': 'कम भरोसा',
      'confidenceMedium': 'मध्यम भरोसा',
      'confidenceHigh': 'अधिक भरोसा',
      'keyFactors': 'मुख्य कारण',
      'whatThisMeans': 'इसका मतलब',
      'needsAttention': 'इस पर ध्यान देने की ज़रूरत है। कृपया जल्द स्वास्थ्य केंद्र जाएँ।',
      'lifestyleHelp': 'जीवनशैली बदलकर जोखिम कम किया जा सकता है।',
      'healthyHabits': 'अपनी अच्छी आदतें जारी रखें।',
      'tapToRepeat': 'प्रश्न फिर सुनने के लिए टैप करें',
      'listening': 'सुन रहा हूँ...',
      'voicePrompt': 'माइक पर टैप करें और आवाज़ में जवाब दें।',
      'household': 'परिवार',
      'reportUnavailable': 'इस जांच की रिपोर्ट अभी उपलब्ध नहीं है।',
      'voice': 'आवाज़',
      'systolic': 'सिस्टोलिक',
      'diastolic': 'डायस्टोलिक',
      'ok': 'ठीक है',
      'ocrStub': 'अगले बिल्ड में OCR आयात जोड़ा जाएगा।',
      'probability': 'संभावना',
      'village': 'गाँव',
      'demoHousehold': 'डेमो परिवार',
      'loadingReport': 'रिपोर्ट लोड हो रही है...',
      'inferenceError': 'अभी जोखिम गणना नहीं हो सकी।',
      'askHealthQuestion': 'स्वास्थ्य प्रश्न पूछें',
      'askAnything': 'मधुमेह, रक्तचाप, या अनीमिया के बारे में कुछ भी पूछें',
      'awarenessDisclaimer': 'यह जानकारी केवल जागरूकता के लिए है। व्यक्तिगत सलाह के लिए स्वास्थ्य केंद्र जाएँ।',
      'generatingAiExplanation': 'एआई समझाइश तैयार हो रही है...',
      'aiGenerated': 'एआई जनरेटेड',
      'aiEnhanced': 'एआई बेहतर',
      'localAiInfo': 'यह समझाइश आपके डिवाइस पर बिना इंटरनेट बनाई गई है।',
      'expertMode': 'विशेषज्ञ मोड',
      'rawProbability': 'मूल संभावना',
      'featureValues': 'फीचर मान',
      'estimatedValue': 'अनुमानित',
      'betterAccuracyHint': 'अनुमानित — बेहतर सटीकता के लिए वास्तविक मान भरें',
      'downloadAiModel': 'एआई सहायक को 2GB स्टोरेज चाहिए। अभी डाउनलोड करें?',
      'downloadNow': 'अभी डाउनलोड करें',
      'later': 'बाद में',
    },
    'mr': {
      'appTitle': 'ग्रामीण आरोग्य एआय',
      'chooseLanguage': 'आपली भाषा निवडा',
      'english': 'English',
      'hindi': 'हिंदी',
      'marathi': 'मराठी',
      'sampleEnglish': 'Hello, let us start a health checkup.',
      'sampleHindi': 'नमस्ते, आइए स्वास्थ्य जांच शुरू करें।',
      'sampleMarathi': 'नमस्कार, आरोग्य तपासणी सुरू करूया.',
      'welcomeGreeting': 'नमस्कार. आरोग्य तपासणी सुरू करूया.',
      'newCheckup': 'नवीन तपासणी',
      'myReports': 'माझे अहवाल',
      'healthTips': 'आरोग्य टिप्स',
      'startCheckupPrompt': 'सुरू करण्यासाठी स्टार्ट चेकअप म्हणा.',
      'offlineWorks': 'ऑफलाइन असतानाही जोखीम, अहवाल आणि समजावणी चालू राहते.',
      'online': 'ऑनलाइन',
      'offline': 'ऑफलाइन',
      'checkupIntroTitle': 'पाच टप्प्यांची तपासणी',
      'checkupIntroBody': 'माहिती, मोजमाप, सवयी आणि लक्षणे भरा आणि नंतर जोखीम पहा.',
      'continue': 'पुढे',
      'back': 'मागे',
      'seeResults': 'निकाल पहा',
      'saveToReport': 'अहवालात जतन करा',
      'speak': 'ऐका',
      'simulateChanges': 'बदल पाहा',
      'whatCanIDo': 'मी काय करू?',
      'explain': 'समजावून सांगा',
      'yourHealthReport': 'तुमचा आरोग्य अहवाल',
      'resultsReady': 'तुमचे निकाल तयार आहेत. मी प्रत्येक समजावून सांगतो.',
      'stepsToImprove': 'आरोग्य सुधारण्यासाठी पावले',
      'share': 'शेअर',
      'report': 'अहवाल',
      'languageSet': 'भाषा जतन झाली',
      'savedReport': 'अहवालात जतन झाले',
      'listenRecommendations': 'शिफारसी ऐका',
      'repeatQuestion': 'प्रश्न पुन्हा ऐका',
      'shareSoon': 'शेअर सुविधा लवकरच उपलब्ध होईल.',
      'step1Question': 'व्यक्तीचे वय किती आहे?',
      'step2Question': 'व्यक्तीची उंची आणि वजन किती आहे?',
      'step3Question': 'तुमच्याकडे रक्तदाब किंवा रक्ततपासणीची नोंद आहे का?',
      'step4Question': 'आता मी तुमच्या दैनंदिन सवयींबद्दल विचारेन.',
      'step5Question': 'तुम्हाला यापैकी काही लक्षणे आहेत का?',
      'age': 'वय',
      'years': 'वर्षे',
      'sex': 'लिंग',
      'male': 'पुरुष',
      'female': 'स्त्री',
      'other': 'इतर',
      'pregnancy': 'व्यक्ती गरोदर आहे का?',
      'yes': 'हो',
      'no': 'नाही',
      'height': 'उंची',
      'weight': 'वजन',
      'bmi': 'बीएमआय',
      'underweight': 'कमी वजन',
      'normal': 'सामान्य',
      'overweight': 'जास्त वजन',
      'obese': 'स्थूल',
      'bloodPressure': 'रक्तदाब',
      'glucose': 'ग्लुकोज',
      'hemoglobin': 'हिमोग्लोबिन',
      'scanFromDevice': 'डिव्हाइसवरून स्कॅन करा',
      'skipIfUnavailable': 'उपलब्ध नसेल तर वगळा',
      'bloodPressureInfo': 'रक्तदाब म्हणजे रक्तवाहिन्यांवर पडणारा दाब.',
      'glucoseInfo': 'ग्लुकोज म्हणजे रक्तातील साखरेची पातळी.',
      'hemoglobinInfo': 'हिमोग्लोबिन हे रक्तातील ऑक्सिजन वाहणारे प्रथिन आहे.',
      'smoking': 'धूम्रपान',
      'alcohol': 'मद्य',
      'physicalActivity': 'शारीरिक हालचाल',
      'saltIntake': 'मीठाचे प्रमाण',
      'dietQuality': 'आहाराची गुणवत्ता',
      'never': 'कधीच नाही',
      'sometimes': 'कधी कधी',
      'often': 'बर्‍याचदा',
      'daily': 'दररोज',
      'none': 'नाही',
      'light': 'हलकी (< 30 मिनिटे)',
      'moderate': 'मध्यम (30–60 मिनिटे)',
      'active': 'सक्रिय (> 60 मिनिटे)',
      'low': 'कमी',
      'medium': 'मध्यम',
      'high': 'जास्त',
      'veryHigh': 'खूप जास्त',
      'poor': 'खराब',
      'fair': 'बऱ्यापैकी',
      'good': 'चांगला',
      'veryGood': 'खूप चांगला',
      'fatigue': 'थकवा',
      'dizziness': 'गरगरणे',
      'frequentUrination': 'वारंवार लघवी',
      'blurredVision': 'धूसर दिसणे',
      'headaches': 'डोकेदुखी',
      'shortnessOfBreath': 'धाप लागणे',
      'paleSkin': 'फिकी त्वचा',
      'swollenFeet': 'सुजलेले पाय',
      'noneOfTheAbove': 'यापैकी काहीही नाही',
      'symptomVoiceHint': 'तुमची लक्षणे बोला, जसे थकवा किंवा गरगरणे.',
      'diabetes': 'मधुमेह',
      'hypertension': 'रक्तदाब',
      'anemia': 'अ‍ॅनिमिया',
      'confidenceLow': 'कमी खात्री',
      'confidenceMedium': 'मध्यम खात्री',
      'confidenceHigh': 'जास्त खात्री',
      'keyFactors': 'मुख्य कारणे',
      'whatThisMeans': 'याचा अर्थ',
      'needsAttention': 'याकडे लक्ष देणे गरजेचे आहे. कृपया आरोग्य केंद्राला भेट द्या.',
      'lifestyleHelp': 'जीवनशैली बदलून जोखीम कमी करता येते.',
      'healthyHabits': 'तुमच्या चांगल्या सवयी सुरू ठेवा.',
      'tapToRepeat': 'प्रश्न पुन्हा ऐकण्यासाठी टॅप करा',
      'listening': 'ऐकत आहे...',
      'voicePrompt': 'माइकवर टॅप करा आणि आवाजात उत्तर द्या.',
      'household': 'कुटुंब',
      'reportUnavailable': 'या तपासणीसाठी अहवाल उपलब्ध नाही.',
      'voice': 'आवाज',
      'systolic': 'सिस्टोलिक',
      'diastolic': 'डायस्टोलिक',
      'ok': 'ठीक आहे',
      'ocrStub': 'पुढील बिल्डमध्ये OCR आयात जोडली जाईल.',
      'probability': 'शक्यता',
      'village': 'गाव',
      'demoHousehold': 'डेमो कुटुंब',
      'loadingReport': 'अहवाल लोड होत आहे...',
      'inferenceError': 'सध्या जोखीम मोजता आली नाही.',
      'askHealthQuestion': 'आरोग्य प्रश्न विचारा',
      'askAnything': 'मधुमेह, रक्तदाब, किंवा अ‍ॅनिमियाबद्दल काहीही विचारा',
      'awarenessDisclaimer': 'ही माहिती फक्त जागरूकतेसाठी आहे. वैयक्तिक सल्ल्यासाठी आरोग्य केंद्राला भेट द्या.',
      'generatingAiExplanation': 'एआय समजावणी तयार होत आहे...',
      'aiGenerated': 'एआय तयार',
      'aiEnhanced': 'एआय सुधारित',
      'localAiInfo': 'ही समजावणी इंटरनेटशिवाय तुमच्या डिव्हाइसवर तयार झाली आहे.',
      'expertMode': 'तज्ज्ञ मोड',
      'rawProbability': 'मूळ शक्यता',
      'featureValues': 'फीचर मूल्ये',
      'estimatedValue': 'अंदाजित',
      'betterAccuracyHint': 'अंदाजित — अधिक अचूकतेसाठी खरी किंमत भरा',
      'downloadAiModel': 'एआय सहाय्यकाला 2GB स्टोरेज लागेल. आत्ता डाउनलोड करायचे?',
      'downloadNow': 'आत्ता डाउनलोड करा',
      'later': 'नंतर',
    },
  };

  String _text(String key) => _localizedValues[locale.languageCode]?[key] ?? _localizedValues['en']![key]!;

  String get appTitle => _text('appTitle');
  String get chooseLanguage => _text('chooseLanguage');
  String get english => _text('english');
  String get hindi => _text('hindi');
  String get marathi => _text('marathi');
  String get sampleEnglish => _text('sampleEnglish');
  String get sampleHindi => _text('sampleHindi');
  String get sampleMarathi => _text('sampleMarathi');
  String get welcomeGreeting => _text('welcomeGreeting');
  String get newCheckup => _text('newCheckup');
  String get myReports => _text('myReports');
  String get healthTips => _text('healthTips');
  String get startCheckupPrompt => _text('startCheckupPrompt');
  String get offlineWorks => _text('offlineWorks');
  String get online => _text('online');
  String get offline => _text('offline');
  String get checkupIntroTitle => _text('checkupIntroTitle');
  String get checkupIntroBody => _text('checkupIntroBody');
  String get continueLabel => _text('continue');
  String get backLabel => _text('back');
  String get seeResults => _text('seeResults');
  String get saveToReport => _text('saveToReport');
  String get speak => _text('speak');
  String get simulateChanges => _text('simulateChanges');
  String get whatCanIDo => _text('whatCanIDo');
  String get explain => _text('explain');
  String get yourHealthReport => _text('yourHealthReport');
  String get resultsReady => _text('resultsReady');
  String get stepsToImprove => _text('stepsToImprove');
  String get share => _text('share');
  String get report => _text('report');
  String get languageSet => _text('languageSet');
  String get savedReport => _text('savedReport');
  String get listenRecommendations => _text('listenRecommendations');
  String get repeatQuestion => _text('repeatQuestion');
  String get shareSoon => _text('shareSoon');
  String get step1Question => _text('step1Question');
  String get step2Question => _text('step2Question');
  String get step3Question => _text('step3Question');
  String get step4Question => _text('step4Question');
  String get step5Question => _text('step5Question');
  String get age => _text('age');
  String get years => _text('years');
  String get sex => _text('sex');
  String get male => _text('male');
  String get female => _text('female');
  String get other => _text('other');
  String get pregnancy => _text('pregnancy');
  String get yes => _text('yes');
  String get no => _text('no');
  String get height => _text('height');
  String get weight => _text('weight');
  String get bmi => _text('bmi');
  String get underweight => _text('underweight');
  String get normal => _text('normal');
  String get overweight => _text('overweight');
  String get obese => _text('obese');
  String get bloodPressure => _text('bloodPressure');
  String get glucose => _text('glucose');
  String get hemoglobin => _text('hemoglobin');
  String get scanFromDevice => _text('scanFromDevice');
  String get skipIfUnavailable => _text('skipIfUnavailable');
  String get bloodPressureInfo => _text('bloodPressureInfo');
  String get glucoseInfo => _text('glucoseInfo');
  String get hemoglobinInfo => _text('hemoglobinInfo');
  String get smoking => _text('smoking');
  String get alcohol => _text('alcohol');
  String get physicalActivity => _text('physicalActivity');
  String get saltIntake => _text('saltIntake');
  String get dietQuality => _text('dietQuality');
  String get never => _text('never');
  String get sometimes => _text('sometimes');
  String get often => _text('often');
  String get daily => _text('daily');
  String get none => _text('none');
  String get light => _text('light');
  String get moderate => _text('moderate');
  String get active => _text('active');
  String get low => _text('low');
  String get medium => _text('medium');
  String get high => _text('high');
  String get veryHigh => _text('veryHigh');
  String get poor => _text('poor');
  String get fair => _text('fair');
  String get good => _text('good');
  String get veryGood => _text('veryGood');
  String get fatigue => _text('fatigue');
  String get dizziness => _text('dizziness');
  String get frequentUrination => _text('frequentUrination');
  String get blurredVision => _text('blurredVision');
  String get headaches => _text('headaches');
  String get shortnessOfBreath => _text('shortnessOfBreath');
  String get paleSkin => _text('paleSkin');
  String get swollenFeet => _text('swollenFeet');
  String get noneOfTheAbove => _text('noneOfTheAbove');
  String get symptomVoiceHint => _text('symptomVoiceHint');
  String get diabetes => _text('diabetes');
  String get hypertension => _text('hypertension');
  String get anemia => _text('anemia');
  String get confidenceLow => _text('confidenceLow');
  String get confidenceMedium => _text('confidenceMedium');
  String get confidenceHigh => _text('confidenceHigh');
  String get keyFactors => _text('keyFactors');
  String get whatThisMeans => _text('whatThisMeans');
  String get needsAttention => _text('needsAttention');
  String get lifestyleHelp => _text('lifestyleHelp');
  String get healthyHabits => _text('healthyHabits');
  String get tapToRepeat => _text('tapToRepeat');
  String get listening => _text('listening');
  String get voicePrompt => _text('voicePrompt');
  String get household => _text('household');
  String get reportUnavailable => _text('reportUnavailable');
  String get voice => _text('voice');
  String get systolic => _text('systolic');
  String get diastolic => _text('diastolic');
  String get ok => _text('ok');
  String get ocrStub => _text('ocrStub');
  String get probability => _text('probability');
  String get village => _text('village');
  String get demoHousehold => _text('demoHousehold');
  String get loadingReport => _text('loadingReport');
  String get inferenceErrorLabel => _text('inferenceError');
  String get askHealthQuestion => _text('askHealthQuestion');
  String get askAnything => _text('askAnything');
  String get awarenessDisclaimer => _text('awarenessDisclaimer');
  String get generatingAiExplanation => _text('generatingAiExplanation');
  String get aiGenerated => _text('aiGenerated');
  String get aiEnhanced => _text('aiEnhanced');
  String get localAiInfo => _text('localAiInfo');
  String get expertMode => _text('expertMode');
  String get rawProbability => _text('rawProbability');
  String get featureValues => _text('featureValues');
  String get estimatedValue => _text('estimatedValue');
  String get betterAccuracyHint => _text('betterAccuracyHint');
  String get downloadAiModel => _text('downloadAiModel');
  String get downloadNow => _text('downloadNow');
  String get later => _text('later');

  String stepOf(int current, int total) => '$current / $total';

  String diseaseLabel(String raw) {
    switch (raw.toLowerCase()) {
      case 'diabetes':
        return diabetes;
      case 'hypertension':
        return hypertension;
      case 'anemia':
        return anemia;
      default:
        return raw;
    }
  }

  String riskSummary(String disease, String level) {
    final localizedDisease = diseaseLabel(disease);
    switch (locale.languageCode) {
      case 'hi':
        return '$localizedDisease का जोखिम $level है।';
      case 'mr':
        return '$localizedDisease ची जोखीम $level आहे.';
      default:
        return '$localizedDisease risk is $level.';
    }
  }

  String inferenceError(Object error) {
    switch (locale.languageCode) {
      case 'hi':
        return '$inferenceErrorLabel $error';
      case 'mr':
        return '$inferenceErrorLabel $error';
      default:
        return '$inferenceErrorLabel $error';
    }
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
