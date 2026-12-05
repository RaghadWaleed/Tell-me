import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/models/trip_model.dart';

class AiReplyResult {
  final String text;
  final bool usedGeminiApi;
  final bool isFallbackToDriver;

  const AiReplyResult({
    required this.text,
    required this.usedGeminiApi,
    this.isFallbackToDriver = false,
  });
}

/// Gemini AI service strictly grounded to the uploaded trip document and
/// driver survey data, using the 6-part prompt + Few-Shot Prompting (1-line output).
class GeminiAiService {
  static const String _model = 'gemini-3.8-flash';

  Future<AiReplyResult> answerQuery({
    required String query,
    required TripModel trip,
    required bool isArabic,
    http.Client? client,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return AiReplyResult(
        text: _driverFallback(trip, isArabic),
        usedGeminiApi: false,
        isFallbackToDriver: true,
      );
    }

    final apiKey = trip.geminiApiKey.trim();
    if (apiKey.isNotEmpty && !trip.isOfflineMode) {
      try {
        final geminiText = await _callGeminiRest(
          query: trimmed,
          trip: trip,
          isArabic: isArabic,
          apiKey: apiKey,
          client: client,
        );
        if (geminiText != null && geminiText.isNotEmpty) {
          return AiReplyResult(
            text: _enforceSingleLine(geminiText),
            usedGeminiApi: true,
            isFallbackToDriver: geminiText.contains(trip.driverPhone),
          );
        }
      } catch (_) {
        // Gracefully fall back to strict local grounded engine on network/API failure
      }
    }

    return _strictLocalGroundedAnswer(
      query: trimmed,
      trip: trip,
      isArabic: isArabic,
    );
  }

  /// Builds the 6-part system instruction per Workshop 04 specification
  String buildSystemInstruction(TripModel trip, bool isArabic) {
    final contextDoc = trip.buildKnowledgeBaseContext(isArabic);
    if (isArabic) {
      return '''
[1. الدور]: مساعد رحلات برية ذكي.
[2. السياق]: نظام Tell Me (أخبرني) لتنسيق ركاب الحافلات في الاستراحات ومحطات التوقف.
[3. المهمة]: الإجابة عن استفسارات الركاب بشأن مواعيد وتفاصيل الرحلة والاستراحة والخدمات.
[4. القيود الصارمة]:
- اعتمد قطعياً وحصرياً على بيانات الاستبيان وملف الرحلة المرفق أدناه فقط.
- يُمنع منعاً باتاً تخمين أو استنتاج أي معلومة أو توقيت غير موجود في البيانات المرفقة.
- إذا سأل المسافر عن أي معلومة غير موجودة في الملف أو البيانات، لا تخمّن ووجّهه فوراً للاتصال برقم هاتف السائق (${trip.driverPhone}).
- التزم بإجابة مختصرة في سطر واحد فقط بدون أي مقدمات أو تعداد نقطي.
[5. صيغة المخرج]: نص عربي واضح ومباشر في سطر واحد فقط بلا مقدمات.

$contextDoc
''';
    } else {
      return '''
[1. Role]: Smart intercity bus trip assistant.
[2. Context]: Tell Me system for coordinating bus passengers during rest stops.
[3. Task]: Answer passenger inquiries about schedule, rest timer, station facilities, and trip details.
[4. Strict Constraints]:
- Rely strictly and exclusively on the attached Trip Survey & Uploaded File below.
- Never guess or fabricate any timing or detail not explicitly written in the provided data.
- If the requested info is missing from the file/data, immediately direct the passenger to call the driver at ${trip.driverPhone}.
- Reply in exactly ONE concise line with no preamble or bullet lists.
[5. Output Format]: Clear, direct English text in a single line only.

$contextDoc
''';
    }
  }

  /// Few-Shot Prompting examples (Part 6) to strictly prevent verbosity & enforce driver fallback
  List<Map<String, dynamic>> buildFewShotContents({
    required String query,
    required TripModel trip,
    required bool isArabic,
  }) {
    final remMins = trip.remainingDuration.inMinutes;
    if (isArabic) {
      return [
        {
          'role': 'user',
          'parts': [
            {'text': 'متى نتحرك؟'}
          ],
        },
        {
          'role': 'model',
          'parts': [
            {
              'text': trip.status == TripStatus.restStopActive ||
                      trip.status == TripStatus.urgentBoarding
                  ? 'الانطلاق بعد $remMins دقيقة في تمام الساعة ${trip.departureTime}.'
                  : 'الحافلة تسير حالياً والانطلاق المجدول الساعة ${trip.departureTime}.'
            }
          ],
        },
        {
          'role': 'user',
          'parts': [
            {'text': 'هل توجد صيدلية قريبة أو كم سعر التذكرة؟'}
          ],
        },
        {
          'role': 'model',
          'parts': [
            {
              'text':
                  'هذه المعلومة غير متوفرة في ملف الرحلة، يرجى التواصل مع السائق على الرقم ${trip.driverPhone}.'
            }
          ],
        },
        {
          'role': 'user',
          'parts': [
            {'text': query}
          ],
        },
      ];
    } else {
      return [
        {
          'role': 'user',
          'parts': [
            {'text': 'When do we depart?'}
          ],
        },
        {
          'role': 'model',
          'parts': [
            {
              'text': trip.status == TripStatus.restStopActive ||
                      trip.status == TripStatus.urgentBoarding
                  ? 'Departure is in $remMins minutes at ${trip.departureTime}.'
                  : 'The bus is en route with scheduled departure at ${trip.departureTime}.'
            }
          ],
        },
        {
          'role': 'user',
          'parts': [
            {'text': 'Is there a pharmacy nearby or what is the weather?'}
          ],
        },
        {
          'role': 'model',
          'parts': [
            {
              'text':
                  'This information is not in the trip file; please call the driver at ${trip.driverPhone}.'
            }
          ],
        },
        {
          'role': 'user',
          'parts': [
            {'text': query}
          ],
        },
      ];
    }
  }

  Future<String?> _callGeminiRest({
    required String query,
    required TripModel trip,
    required bool isArabic,
    required String apiKey,
    http.Client? client,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$apiKey',
    );
    final payload = {
      'system_instruction': {
        'parts': [
          {'text': buildSystemInstruction(trip, isArabic)},
        ],
      },
      'contents': buildFewShotContents(
        query: query,
        trip: trip,
        isArabic: isArabic,
      ),
      'generationConfig': {
        'temperature': 0.1,
        'maxOutputTokens': 120,
      },
    };

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final response = await httpClient
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return null;
      final rawText = parts.first['text'] as String?;
      if (rawText == null || rawText.trim().isEmpty) return null;
      return _enforceSingleLine(rawText);
    } finally {
      if (shouldClose) {
        httpClient.close();
      }
    }
  }

  /// Strict offline / local grounded engine:
  /// 1) Checks uploaded trip document lines first if uploaded.
  /// 2) Checks driver survey fields & live timer.
  /// 3) Never guesses; returns driver phone fallback for anything outside the file/survey.
  AiReplyResult _strictLocalGroundedAnswer({
    required String query,
    required TripModel trip,
    required bool isArabic,
  }) {
    final q = query.toLowerCase();
    final remMins = trip.remainingDuration.inMinutes;
    final remSecs = trip.remainingDuration.inSeconds % 60;
    final isBreak = trip.status == TripStatus.restStopActive ||
        trip.status == TripStatus.urgentBoarding;
    final seat = trip.currentPassenger?.seat ?? '-';

    // 1. Search uploaded trip document lines strictly if present
    final uploadedMatch = _searchUploadedFile(query, trip.uploadedFileContent);
    if (uploadedMatch != null) {
      return AiReplyResult(
        text: _enforceSingleLine(uploadedMatch),
        usedGeminiApi: false,
      );
    }

    // 2. Match strictly against survey fields & live countdown
    if (isArabic) {
      if (_hasAny(q, ['باقي', 'متى', 'نتحرك', 'انطلاق', 'تحرك', 'مغادرة', 'وقت', 'مؤقت', 'استراحة'])) {
        final msg = isBreak
            ? 'المتبقي $remMins دقيقة و$remSecs ثانية، وموعد الانطلاق الساعة ${trip.departureTime} من ${trip.currentStopNameAr}.'
            : 'الحافلة في الطريق والوصول المتوقع الساعة ${trip.arrivalTime} (المحطة القادمة: ${trip.nextEta}).';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['وصول', 'نصل', 'اصل', 'متى نوصل', 'وجهة', 'مسار', 'طريق'])) {
        final msg =
            'خط السير ${trip.routeAr} والوصول المتوقع الساعة ${trip.arrivalTime}.';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['مطعم', 'مطاعم', 'اكل', 'أكل', 'كافيه', 'مقهى', 'قهوة', 'غداء', 'عشاء'])) {
        final msg = trip.restaurantsInfoAr.isNotEmpty
            ? trip.restaurantsInfoAr
            : _driverFallback(trip, true);
        return AiReplyResult(
          text: _enforceSingleLine(msg),
          usedGeminiApi: false,
          isFallbackToDriver: trip.restaurantsInfoAr.isEmpty,
        );
      }
      if (_hasAny(q, ['حمام', 'دورات', 'دورة مياه', 'مسجد', 'صلاة', 'مصلى', 'خدمات', 'مرافق', 'سوبرماركت', 'تموينات'])) {
        final msg = trip.facilitiesInfoAr.isNotEmpty
            ? trip.facilitiesInfoAr
            : _driverFallback(trip, true);
        return AiReplyResult(
          text: _enforceSingleLine(msg),
          usedGeminiApi: false,
          isFallbackToDriver: trip.facilitiesInfoAr.isEmpty,
        );
      }
      if (_hasAny(q, ['سائق', 'جوال', 'هاتف', 'رقم', 'اتصال', 'تواصل'])) {
        final msg =
            'السائق ${trip.driverNameAr} متاح للتواصل على الرقم ${trip.driverPhone}.';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['حافلة', 'باص', 'مقعد', 'رحلة', 'واي فاي', 'شحن', 'تدخين', 'تعليمات', 'قوانين'])) {
        final msg =
            'رحلة ${trip.tripCode} (${trip.busId})، مقعدك $seat؛ ${trip.busRulesAr}';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
    } else {
      if (_hasAny(q, ['time', 'left', 'depart', 'when', 'break', 'timer', 'move'])) {
        final msg = isBreak
            ? 'Remaining $remMins mins $remSecs secs; departure is at ${trip.departureTime} from ${trip.currentStopNameEn}.'
            : 'Bus is en route; scheduled departure ${trip.departureTime} and next stop ETA ${trip.nextEta}.';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['arrive', 'arrival', 'eta', 'route', 'destination'])) {
        final msg =
            'Route is ${trip.routeEn} with expected arrival at ${trip.arrivalTime}.';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['food', 'restaurant', 'eat', 'cafe', 'coffee', 'lunch', 'dinner'])) {
        final msg = trip.restaurantsInfoEn.isNotEmpty
            ? trip.restaurantsInfoEn
            : _driverFallback(trip, false);
        return AiReplyResult(
          text: _enforceSingleLine(msg),
          usedGeminiApi: false,
          isFallbackToDriver: trip.restaurantsInfoEn.isEmpty,
        );
      }
      if (_hasAny(q, ['toilet', 'restroom', 'mosque', 'prayer', 'facilities', 'station', 'store'])) {
        final msg = trip.facilitiesInfoEn.isNotEmpty
            ? trip.facilitiesInfoEn
            : _driverFallback(trip, false);
        return AiReplyResult(
          text: _enforceSingleLine(msg),
          usedGeminiApi: false,
          isFallbackToDriver: trip.facilitiesInfoEn.isEmpty,
        );
      }
      if (_hasAny(q, ['driver', 'phone', 'call', 'number', 'contact'])) {
        final msg =
            'Driver ${trip.driverNameEn} can be reached at ${trip.driverPhone}.';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
      if (_hasAny(q, ['bus', 'seat', 'trip', 'wifi', 'wi-fi', 'usb', 'rule', 'smoking'])) {
        final msg =
            'Trip ${trip.tripCode} (${trip.busId}), your seat is $seat; ${trip.busRulesEn}';
        return AiReplyResult(text: _enforceSingleLine(msg), usedGeminiApi: false);
      }
    }

    // 3. Anything outside the uploaded file & survey MUST redirect to driver phone
    return AiReplyResult(
      text: _driverFallback(trip, isArabic),
      usedGeminiApi: false,
      isFallbackToDriver: true,
    );
  }

  /// Searches lines in the driver-uploaded trip file using token overlap.
  String? _searchUploadedFile(String query, String fileContent) {
    if (fileContent.trim().isEmpty) return null;

    final stopWords = <String>{
      'ما', 'هو', 'هي', 'هل', 'كم', 'متى', 'أين', 'اين', 'عن', 'في', 'من', 'على',
      'الى', 'إلى', 'يوجد', 'توجد', 'الرحلة', 'معلومات', 'what', 'when', 'where',
      'is', 'are', 'the', 'a', 'an', 'of', 'in', 'on', 'for', 'to', 'about',
    };

    final tokens = query
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 2 && !stopWords.contains(t))
        .toSet();

    if (tokens.isEmpty) return null;

    final lines = fileContent
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty);

    String? bestLine;
    int bestScore = 0;

    for (final line in lines) {
      final lowerLine = line.toLowerCase();
      int score = 0;
      for (final token in tokens) {
        if (lowerLine.contains(token)) {
          score++;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        bestLine = line;
      }
    }

    return bestScore >= 1 ? bestLine : null;
  }

  bool _hasAny(String text, List<String> keywords) {
    for (final k in keywords) {
      if (text.contains(k)) return true;
    }
    return false;
  }

  String _driverFallback(TripModel trip, bool isArabic) {
    if (isArabic) {
      return 'المعلومة غير متوفرة في ملف الرحلة، تواصل مع السائق (${trip.driverNameAr}) على الرقم ${trip.driverPhone}.';
    }
    return 'Info not found in trip file; please call driver (${trip.driverNameEn}) at ${trip.driverPhone}.';
  }

  String _enforceSingleLine(String raw) {
    return raw.replaceAll(RegExp(r'\s*\r?\n+\s*'), ' ').trim();
  }
}
