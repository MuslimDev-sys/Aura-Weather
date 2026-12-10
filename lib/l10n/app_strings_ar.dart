import 'app_strings.dart';

/// The text of the app in Arabic.
class AppStringsAr extends AppStrings {
  const AppStringsAr(super.locale);

  // General.
  @override
  String get appName => 'Aura Weather';
  @override
  String get settings => 'الإعدادات';
  @override
  String get cancel => 'إلغاء';
  @override
  String get clear => 'امسح';
  @override
  String get clearShort => 'مسح';
  @override
  String get tryAgain => 'حاول مرة أخرى';
  @override
  String get gotIt => 'فهمت';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get undo => 'تراجع';
  @override
  String get day => 'نهار';
  @override
  String get night => 'ليل';
  @override
  String get now => 'الآن';
  @override
  String get today => 'اليوم';
  @override
  String get tomorrow => 'غدًا';
  @override
  String get unitsShortKm => 'كم';
  @override
  String get unitsShortMm => 'مم';
  @override
  String get uviShort => 'UV';

  // Home.
  @override
  String get searchCity => 'ابحث عن مدينة';
  @override
  String get useMyLocation => 'استخدم موقعي';
  @override
  String get savedCities => 'المدن المحفوظة';
  @override
  String get currentLocation => 'الموقع الحالي';
  @override
  String get weather => 'الطقس';
  @override
  String get noWeatherData => 'لا توجد بيانات طقس بعد';
  @override
  String get checkConnection => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';
  @override
  String get showingSavedData => 'عرض بيانات محفوظة';
  @override
  String get savedData => 'بيانات محفوظة';
  @override
  String get savedForecastNote => 'هذه آخر توقعات حُفظت على هذا الجهاز.';
  @override
  String updatedLabel(String date, String time) =>
      'حُدّثت في $date، $time · Open-Meteo';
  @override
  String get tapForExplanation => 'اضغط لمعرفة الشرح';

  // Weather values.
  @override
  String get feelsLike => 'الإحساس الفعلي';
  @override
  String highLow(int high, int low) => 'العليا $high° · الدنيا $low°';
  @override
  String get humidity => 'الرطوبة';
  @override
  String get wind => 'الرياح';
  @override
  String get pressure => 'الضغط الجوي';
  @override
  String get uvIndex => 'مؤشر UV';
  @override
  String get cloudCover => 'الغطاء السحابي';
  @override
  String get visibility => 'مدى الرؤية';
  @override
  String get dewPoint => 'نقطة الندى';
  @override
  String get rainNow => 'المطر الآن';
  @override
  String get sunrise => 'الشروق';
  @override
  String get sunset => 'الغروب';
  @override
  String get daylight => 'النهار';
  @override
  String get gusts => 'هبات';
  @override
  String get next24Hours => 'الساعات الـ24 القادمة';
  @override
  String get sevenDay => 'توقعات 7 أيام';
  @override
  String get weatherDetails => 'تفاصيل الطقس';
  @override
  String get airQuality => 'جودة الهواء';
  @override
  String get sun => 'الشمس';
  @override
  String get europeanAqi => 'مؤشر جودة الهواء الأوروبي';
  @override
  String get usAqiLabel => 'مؤشر جودة الهواء الأمريكي';
  @override
  String usAqi(int value) => 'مؤشر جودة الهواء الأمريكي $value';
  @override
  String windChip(String speed) => 'الرياح $speed';
  @override
  String daylightValue(String duration) => 'النهار $duration';
  @override
  String hourShort(int hours) => '$hours س';
  @override
  String minuteShort(int minutes) => '$minutes د';

  @override
  String weatherDescription(int code) {
    if (code == 0) return 'سماء صافية';
    if (code == 1) return 'صافٍ غالبًا';
    if (code == 2) return 'غائم جزئيًا';
    if (code == 3) return 'غائم كليًا';
    if (code == 45 || code == 48) return 'ضباب';
    if (code == 51) return 'رذاذ خفيف';
    if (code == 53) return 'رذاذ';
    if (code == 55) return 'رذاذ كثيف';
    if (code == 56 || code == 57) return 'رذاذ متجمد';
    if (code == 61) return 'مطر خفيف';
    if (code == 63) return 'مطر';
    if (code == 65) return 'مطر غزير';
    if (code == 66 || code == 67) return 'مطر متجمد';
    if (code == 71) return 'ثلج خفيف';
    if (code == 73) return 'ثلج';
    if (code == 75) return 'ثلج كثيف';
    if (code == 77) return 'حبيبات ثلج';
    if (code == 80) return 'زخات مطر خفيفة';
    if (code == 81) return 'زخات مطر';
    if (code == 82) return 'زخات مطر غزيرة';
    if (code == 85) return 'زخات ثلج خفيفة';
    if (code == 86) return 'زخات ثلج';
    if (code == 95) return 'عاصفة رعدية';
    if (code == 96 || code == 99) return 'عاصفة رعدية مع بَرَد';
    return 'طقس غير معروف';
  }

  @override
  String uvLabel(double uv) {
    if (uv < 3) return 'منخفض';
    if (uv < 6) return 'متوسط';
    if (uv < 8) return 'مرتفع';
    if (uv < 11) return 'مرتفع جدًا';
    return 'شديد';
  }

  @override
  String aqiLabel(int aqi) {
    if (aqi <= 20) return 'جيد';
    if (aqi <= 40) return 'مقبول';
    if (aqi <= 60) return 'متوسط';
    if (aqi <= 80) return 'سيئ';
    if (aqi <= 100) return 'سيئ جدًا';
    return 'سيئ للغاية';
  }

  @override
  String humidityLabel(int humidity) {
    if (humidity < 30) return 'جاف';
    if (humidity < 60) return 'مريح';
    if (humidity < 80) return 'رطب';
    return 'رطب جدًا';
  }

  @override
  String windDirection(double degrees) {
    const names = [
      'شمال',
      'شمال شرقي',
      'شرقي',
      'جنوب شرقي',
      'جنوب',
      'جنوب غربي',
      'غربي',
      'شمال غربي',
    ];
    return names[(((degrees % 360) / 45).round()) % 8];
  }

  // Settings.
  @override
  String get themeMode => 'وضع المظهر';
  @override
  String get system => 'النظام';
  @override
  String get light => 'فاتح';
  @override
  String get dark => 'داكن';
  @override
  String get themeColor => 'لون الموضوع';
  @override
  String get units => 'الوحدات';
  @override
  String get temperatureUnit => 'وحدة الحرارة';
  @override
  String get windSpeedUnit => 'وحدة سرعة الرياح';
  @override
  String get timeFormat => 'صيغة الوقت';
  @override
  String get hour24 => '24 ساعة';
  @override
  String get hour12 => '12 ساعة';
  @override
  String refreshLabel(int minutes) =>
      minutes >= 60 ? 'ساعة' : '$minutes د';
  @override
  String get updates => 'التحديثات';
  @override
  String get off => 'إيقاف';
  @override
  String get autoRefresh => 'تحديث تلقائي أثناء فتح التطبيق';
  @override
  String get data => 'البيانات';
  @override
  String get refreshNow => 'حدّث الآن';
  @override
  String get getNewestForecast => 'احصل على أحدث توقعات';
  @override
  String get weatherData => 'بيانات الطقس';
  @override
  String get dataSourceDescription =>
      'توقعات Open-Meteo وجودة الهواء والبحث عن المدن';
  @override
  String get clearSavedCities => 'امسح المدن المحفوظة والذاكرة المؤقتة';
  @override
  String get about => 'حول';
  @override
  String get weatherApp => 'تطبيق الطقس';
  @override
  String get aboutDescription =>
      'مبني بـ Flutter وMaterial 3. اسحب لأسفل للتحديث.';
  @override
  String get clearAllTitle => 'امسح كل البيانات؟';
  @override
  String get clearAllBody =>
      'يزيل هذا كل المدن المحفوظة والتوقعات المحفوظة. '
      'يبدأ التطبيق من جديد بالمدينة الافتراضية.';
  @override
  String get weatherUpToDate => 'بيانات الطقس محدثة.';
  @override
  String get language => 'اللغة';
  @override
  String get systemLanguage => 'لغة النظام';

  @override
  String themeSeedName(String name) {
    switch (name) {
      case 'blue':
        return 'أزرق';
      case 'teal':
        return 'أخضر مزرق';
      case 'green':
        return 'أخضر';
      case 'purple':
        return 'بنفسجي';
      case 'orange':
        return 'برتقالي';
    }
    return name;
  }

  @override
  String seedThemeColor(String seed) => 'لون الموضوع $seed';

  @override
  String unitLabel(String name) {
    switch (name) {
      case 'kmh':
        return 'كم/س';
      case 'mph':
        return 'ميل/س';
      case 'ms':
        return 'م/ث';
    }
    return name;
  }

  @override
  String removePlace(String name) => 'إزالة $name';

  @override
  String placeRemoved(String name) => 'تمت إزالة $name';

  @override
  String helpTooltip(String title) => 'ما معنى $title؟';

  // Search.
  @override
  String get cityNameHint => 'اسم المدينة، مثل طوكيو';
  @override
  String get useCurrentLocation => 'استخدم موقعي الحالي';
  @override
  String get findWeatherHere => 'اعرف الطقس في مكانك الآن';
  @override
  String get noCityFound => 'لم يُعثر على مدينة. جرّب اسمًا آخر.';
  @override
  String get typeToSearch => 'اكتب حرفًا واحدًا على الأقل للبحث.';
  @override
  String get addCity => 'أضف مدينة';
  @override
  String get addACity => 'أضف مدينة';
  @override
  String get noSavedCities => 'لا توجد مدن محفوظة';
  @override
  String get findACity => 'ابحث عن مدينة';

  @override
  String errorText(String? code) {
    if (code == null || code.isEmpty) return '';
    if (code.startsWith('error:http:')) {
      final status = code.substring('error:http:'.length);
      return 'ردّت خدمة الطقس بالرمز $status.';
    }
    switch (code) {
      case 'error:timeout':
        return 'استغرقت خدمة الطقس وقتًا طويلًا للرد.';
      case 'error:network':
        return 'لا أستطيع الوصول إلى خدمة الطقس. تحقق من اتصالك بالإنترنت.';
      case 'error:location-off':
        return 'خدمة الموقع مغلقة. شغّلها وحاول مرة أخرى.';
      case 'error:location-blocked':
        return 'إذن الموقع محظور. اسمح به من إعدادات التطبيق.';
      case 'error:location-failed':
        return 'لا أستطيع تحديد موقعك الآن.';
    }
    return code;
  }

  // Card explanations.
  @override
  ({String title, String summary, List<String> points}) get feelsLikeHelp => (
        title: feelsLike,
        summary: 'درجة الحرارة التي تشعر بها على بشرتك. '
            'تُحسب من الرياح والرطوبة، وليس من حرارة الهواء وحدها.',
        points: const [
          'الرياح القوية تجعل الهواء البارد يبدو أبرد.',
          'الرطوبة العالية تجعل الهواء الحار يبدو أحر.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get humidityHelp => (
        title: humidity,
        summary: 'كمية بخار الماء في الهواء، كنسبة مئوية من أقصى كمية '
            'يستطيع الهواء حملها.',
        points: const [
          'أقل من 30% يبدو جافًا.',
          'من 30% إلى 60% يبدو مريحًا.',
          'أكثر من 80% يبدو رطبًا جدًا.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get windHelp => (
        title: wind,
        summary: 'سرعة الرياح قرب الأرض، والاتجاه الذي تأتي منه. '
            'الهبات دفعات أقوى وقصيرة من الرياح.',
        points: const [
          'رياح شمالية تعني أن الرياح تأتي من الشمال.',
          'الهبة غالبًا أقوى بنسبة 50% من متوسط الرياح.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get pressureHelp => (
        title: pressure,
        summary: 'ضغط الهواء عند مستوى سطح البحر، بالهكتوباسكال (hPa). '
            'يبيّن وزن الهواء فوقك.',
        points: const [
          'الضغط المرتفع، فوق 1015 hPa تقريبًا، غالبًا يجلب طقسًا صافيًا '
              'وهادئًا.',
          'الضغط المنخفض غالبًا يجلب السحب والرياح والمطر.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get uvHelp => (
        title: uvIndex,
        summary: 'قوة أشعة UV من الشمس في أكثر ساعة مشمسة في اليوم.',
        points: const [
          'من 0 إلى 2 منخفض.',
          'من 3 إلى 5 متوسط: استخدم حماية من الشمس.',
          'من 6 إلى 7 مرتفع.',
          '8 فأكثر مرتفع جدًا إلى شديد.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get cloudCoverHelp =>
      (
        title: cloudCover,
        summary: 'نسبة السماء المغطاة بالسحب.',
        points: const [
          '0% تعني سماء صافية.',
          '100% تعني سماء مغطاة بالكامل.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get visibilityHelp =>
      (
        title: visibility,
        summary: 'المسافة التي ترى بها بوضوح. '
            'الضباب والمطر الغزير والثلج تقللها.',
        points: const [
          'أقل من 5 كم ضباب خفيف.',
          'أقل من 1 كم ضباب.',
          'أقل من 200 م خطر للقيادة.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get dewPointHelp => (
        title: dewPoint,
        summary: 'درجة الحرارة التي يمتلئ عندها الهواء ببخار الماء. '
            'إذا برد الهواء أكثر، تتكون قطرات الماء.',
        points: const [
          'عندما تقترب نقطة الندى من حرارة الهواء، ترى ضبابًا أو ندى.',
          'نقطة الندى العالية تجعل الجو لزجًا.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get rainHelp => (
        title: rainNow,
        summary: 'كمية المطر في الساعة الماضية، بالمليمتر (مم).',
        points: const [
          '1 مم تعادل لترًا واحدًا من الماء على كل متر مربع.',
          'أكثر من 10 مم في ساعة مطر غزير.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get sunriseHelp => (
        title: sunrise,
        summary: 'وقت شروق الشمس وغروبها اليوم. '
            'النهار هو الوقت بينهما.',
        points: const ['الأوقات بتوقيت المدينة المحلية التي تنظر إليها.'],
      );

  @override
  ({String title, String summary, List<String> points}) get detailsHelp => (
        title: weatherDetails,
        summary: 'عشر بطاقات بمعلومات عن الطقس الآن في هذه المدينة.',
        points: const [
          'اضغط أي بطاقة لتقرأ معناها.',
          'القيم تأتي من نموذج Open-Meteo.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get hourlyHelp => (
        title: next24Hours,
        summary: 'توقعات الساعات الـ24 القادمة. الخط يبيّن الحرارة.',
        points: const [
          'كل ساعة تبيّن رمز الطقس المتوقع والحرارة.',
          'الرقم الملوّن هو احتمال المطر في تلك الساعة.',
          'اسحب الساعات لترى المزيد.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get dailyHelp => (
        title: sevenDay,
        summary: 'الطقس المتوقع للأيام السبعة القادمة. '
            'الشريط يبيّن أقل وأعلى حرارة في كل يوم.',
        points: const [
          'الرقم بجانب كل يوم هو احتمال المطر.',
          'اضغط يومًا لترى مؤشر UV والرياح وكمية المطر وأوقات الشمس.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get airQualityHelp =>
      (
        title: airQuality,
        summary: 'مؤشر جودة الهواء الأوروبي يبيّن نظافة الهواء. '
            'الأقل أفضل.',
        points: const [
          'من 0 إلى 20 جيد.',
          'من 21 إلى 40 مقبول.',
          'من 41 إلى 60 متوسط.',
          'فوق 80 سيئ إلى سيئ للغاية.',
          'PM2.5 وPM10 جسيمات غبار صغيرة. قد تضر رئتيك.',
        ],
      );

  @override
  ({String title, String summary, List<String> points}) get sunHelp => (
        title: sun,
        summary: 'الشروق والغروب وعدد ساعات النهار اليوم.',
        points: const [
          'الشريط يبيّن كم مضى من النهار.',
          'أشعة UV أقوى قرب الظهيرة.',
        ],
      );
}
