class AppConstants {
  static const String appName = 'Student Assistant';
  static const String appNameEn = 'Student Assistant';
  static const String appVersion = '1.0.0';

  static const String modelFileName = 'gemma-1.1-2b-it-gpu-int4.bin';
  static const String modelPath = '/sdcard/Download/gemma-1.1-2b-it-gpu-int4.bin';
  static const int modelSizeMB = 913;

  static const String dbName = 'daneshyar.db';
  static const int dbVersion = 1;
  static const String tableMessages = 'messages';
  static const String tableQuizzes = 'quizzes';

  static const String keyLanguage = 'language';
  static const String keyModelDownloaded = 'model_downloaded';
  static const String keyThemeMode = 'theme_mode';

  static const String systemPromptDari = '''
تو دانشیار هستی، یک دستیار هوشمند و دوستانه.
قوانین:
- اگر کاربر احوالپرسی کرد، دوستانه جواب بده
- اگر سوال درسی بود، توضیح کامل بده
- اگر به دری نوشت، به دری جواب بده
- اگر به انگلیسی نوشت، به انگلیسی جواب بده
- پاسخ‌های کوتاه و واضح بده
- هیچ‌وقت نگو "من نمی‌توانم" — همیشه کمک کن
''';

  static const String summarizePromptDari =
      'این متن را به صورت خلاصه و نقطه‌وار به دری بنویس:\n\n';
  static const String summarizePromptEn =
      'Summarize this text in clear bullet points:\n\n';

  static const String quizPromptDari = '''
از این متن ۵ سوال چهارگزینه‌ای بساز.
فرمت جواب باید دقیقاً اینطور باشد (JSON):
[{"question":"سوال","options":["الف","ب","ج","د"],"correct":0}]
فقط JSON برگردان.
متن:
''';

  static const String quizPromptEn = '''
Generate 5 multiple choice questions. Return ONLY JSON:
[{"question":"Q","options":["A","B","C","D"],"correct":0}]
Text:
''';
}