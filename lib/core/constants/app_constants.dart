class AppConstants {
  // App Info
  static const String appName = 'دانشیار AI';
  static const String appNameEn = 'Daneshyar AI';
  static const String appVersion = '1.0.0';

  // Model
  static const String modelFileName = 'gemma3n-e2b-it-int4.task';
  static const String modelDownloadUrl =
      'https://huggingface.co/litert-community/Gemma3n-E2B-it/resolve/main/gemma3n-e2b-it-int4.task';
  static const int modelSizeMB = 600;

  // Database
  static const String dbName = 'daneshyar.db';
  static const int dbVersion = 1;

  // Tables
  static const String tableMessages = 'messages';
  static const String tableQuizzes = 'quizzes';

  // SharedPreferences Keys
  static const String keyLanguage = 'language';
  static const String keyModelDownloaded = 'model_downloaded';
  static const String keyThemeMode = 'theme_mode';

  // AI Prompts
  static const String systemPromptDari = '''
تو یک دستیار درسی هوشمند هستی که به دانشجویان کمک می‌کنی.
وظایف تو:
- پاسخ به سوالات درسی
- خلاصه کردن متن
- ساختن سوالات امتحانی
همیشه به زبان دری پاسخ بده مگر اینکه کاربر انگلیسی بپرسد.
پاسخ‌های کوتاه و واضح بده.
''';

  static const String systemPromptEn = '''
You are a smart academic assistant helping students learn.
Your tasks:
- Answer academic questions
- Summarize educational text
- Generate quiz questions
Always respond in English unless the user writes in Dari.
Keep answers clear and concise.
''';

  static const String summarizePromptDari =
      'این متن را به صورت خلاصه و نقطه‌وار به دری بنویس:\n\n';

  static const String summarizePromptEn =
      'Summarize this text in clear bullet points:\n\n';

  static const String quizPromptDari = '''
از این متن ۵ سوال چهارگزینه‌ای بساز.
فرمت جواب باید دقیقاً اینطور باشد (JSON):
[
  {
    "question": "سوال اینجا",
    "options": ["گزینه الف", "گزینه ب", "گزینه ج", "گزینه د"],
    "correct": 0
  }
]
فقط JSON برگردان، هیچ توضیح دیگری نده.
متن:
''';

  static const String quizPromptEn = '''
Generate 5 multiple choice questions from this text.
Return ONLY a JSON array in this exact format:
[
  {
    "question": "Question here",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correct": 0
  }
]
Text:
''';
}