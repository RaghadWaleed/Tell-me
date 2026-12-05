import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/services/trip_file_picker_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/language_toggle_pill.dart';
import '../../core/widgets/tactile_button.dart';
import '../providers/trip_state_provider.dart';

class TripInfoSurveyScreen extends ConsumerStatefulWidget {
  const TripInfoSurveyScreen({super.key});

  @override
  ConsumerState<TripInfoSurveyScreen> createState() =>
      _TripInfoSurveyScreenState();
}

class _TripInfoSurveyScreenState extends ConsumerState<TripInfoSurveyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TripFilePickerService _filePicker = TripFilePickerService();

  late TextEditingController _tripCodeCtrl;
  late TextEditingController _busIdCtrl;
  late TextEditingController _routeArCtrl;
  late TextEditingController _routeEnCtrl;
  late TextEditingController _driverNameArCtrl;
  late TextEditingController _driverNameEnCtrl;
  late TextEditingController _driverPhoneCtrl;
  late TextEditingController _stopArCtrl;
  late TextEditingController _stopEnCtrl;
  late TextEditingController _departureTimeCtrl;
  late TextEditingController _arrivalTimeCtrl;
  late TextEditingController _nextEtaCtrl;
  late TextEditingController _restaurantsArCtrl;
  late TextEditingController _restaurantsEnCtrl;
  late TextEditingController _facilitiesArCtrl;
  late TextEditingController _facilitiesEnCtrl;
  late TextEditingController _busRulesArCtrl;
  late TextEditingController _busRulesEnCtrl;
  late TextEditingController _fileContentCtrl;
  late TextEditingController _apiKeyCtrl;

  String? _uploadedFileName;

  @override
  void initState() {
    super.initState();
    final trip = ref.read(tripStateProvider);
    _tripCodeCtrl = TextEditingController(text: trip.tripCode);
    _busIdCtrl = TextEditingController(text: trip.busId);
    _routeArCtrl = TextEditingController(text: trip.routeAr);
    _routeEnCtrl = TextEditingController(text: trip.routeEn);
    _driverNameArCtrl = TextEditingController(text: trip.driverNameAr);
    _driverNameEnCtrl = TextEditingController(text: trip.driverNameEn);
    _driverPhoneCtrl = TextEditingController(text: trip.driverPhone);
    _stopArCtrl = TextEditingController(text: trip.currentStopNameAr);
    _stopEnCtrl = TextEditingController(text: trip.currentStopNameEn);
    _departureTimeCtrl = TextEditingController(text: trip.departureTime);
    _arrivalTimeCtrl = TextEditingController(text: trip.arrivalTime);
    _nextEtaCtrl = TextEditingController(text: trip.nextEta);
    _restaurantsArCtrl = TextEditingController(text: trip.restaurantsInfoAr);
    _restaurantsEnCtrl = TextEditingController(text: trip.restaurantsInfoEn);
    _facilitiesArCtrl = TextEditingController(text: trip.facilitiesInfoAr);
    _facilitiesEnCtrl = TextEditingController(text: trip.facilitiesInfoEn);
    _busRulesArCtrl = TextEditingController(text: trip.busRulesAr);
    _busRulesEnCtrl = TextEditingController(text: trip.busRulesEn);
    _fileContentCtrl = TextEditingController(text: trip.uploadedFileContent);
    _apiKeyCtrl = TextEditingController(text: trip.geminiApiKey);
    _uploadedFileName = trip.uploadedFileName;
  }

  @override
  void dispose() {
    _tripCodeCtrl.dispose();
    _busIdCtrl.dispose();
    _routeArCtrl.dispose();
    _routeEnCtrl.dispose();
    _driverNameArCtrl.dispose();
    _driverNameEnCtrl.dispose();
    _driverPhoneCtrl.dispose();
    _stopArCtrl.dispose();
    _stopEnCtrl.dispose();
    _departureTimeCtrl.dispose();
    _arrivalTimeCtrl.dispose();
    _nextEtaCtrl.dispose();
    _restaurantsArCtrl.dispose();
    _restaurantsEnCtrl.dispose();
    _facilitiesArCtrl.dispose();
    _facilitiesEnCtrl.dispose();
    _busRulesArCtrl.dispose();
    _busRulesEnCtrl.dispose();
    _fileContentCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFileFromDevice(bool isArabic) async {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يمكنك لصق محتوى الملف أو تحميل القالب الجاهز مباشرة في الحقل أدناه.'
                : 'Paste the file content or load the ready template directly below.',
          ),
        ),
      );
      return;
    }

    final picked = await _filePicker.pickTextFile();
    if (picked == null || !mounted) return;
    setState(() {
      _uploadedFileName = picked.fileName;
      _fileContentCtrl.text = picked.content;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.sageEmerald,
        content: Text(
          isArabic
              ? 'تم رفع الملف "${picked.fileName}" بنجاح'
              : 'Uploaded "${picked.fileName}" successfully',
        ),
      ),
    );
  }

  void _loadSampleFile(bool isArabic) {
    setState(() {
      _uploadedFileName =
          isArabic ? 'ملف_معلومات_الرحلة_TRIP-102.txt' : 'trip_info_TRIP-102.txt';
      _fileContentCtrl.text = isArabic
          ? '''اسم السائق: ${_driverNameArCtrl.text}
رقم جوال السائق: ${_driverPhoneCtrl.text}
رقم الرحلة: ${_tripCodeCtrl.text}
الحافلة: ${_busIdCtrl.text}
خط السير: ${_routeArCtrl.text}
محطة الاستراحة: ${_stopArCtrl.text}
وقت المغادرة من الاستراحة: ${_departureTimeCtrl.text}
وقت الوصول النهائي المتوقع: ${_arrivalTimeCtrl.text}
المطاعم المتوفرة: مطعم البيك، كودو، ستاربكس، وتموينات ساسكو Palm على مدار 24 ساعة.
الخدمات: مسجد مكيف، مصلى نساء، دورات مياه نظيفة، وصراف آلي.
التعليمات: ممنوع التدخين داخل الحافلة، يتوفر واي فاي مجاني ومنافذ شحن USB تحت المقعد.'''
          : '''Driver Name: ${_driverNameEnCtrl.text}
Driver Phone: ${_driverPhoneCtrl.text}
Trip Code: ${_tripCodeCtrl.text}
Bus: ${_busIdCtrl.text}
Route: ${_routeEnCtrl.text}
Rest Stop: ${_stopEnCtrl.text}
Departure Time: ${_departureTimeCtrl.text}
Expected Arrival: ${_arrivalTimeCtrl.text}
Restaurants: Al-Baik, Kudu, Starbucks, and 24/7 SASCO Palm convenience mart.
Facilities: Air-conditioned mosque, women prayer hall, clean restrooms, and ATM.
Bus Rules: No smoking inside the bus; free Wi-Fi and USB charging ports at every seat.''';
    });
  }

  void _saveSurveyAndFile(bool isArabic) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ref.read(tripStateProvider.notifier).updateTripSurveyAndFile(
          tripCode: _tripCodeCtrl.text,
          busId: _busIdCtrl.text,
          routeAr: _routeArCtrl.text,
          routeEn: _routeEnCtrl.text,
          driverNameAr: _driverNameArCtrl.text,
          driverNameEn: _driverNameEnCtrl.text,
          driverPhone: _driverPhoneCtrl.text,
          currentStopNameAr: _stopArCtrl.text,
          currentStopNameEn: _stopEnCtrl.text,
          departureTime: _departureTimeCtrl.text,
          arrivalTime: _arrivalTimeCtrl.text,
          nextEta: _nextEtaCtrl.text,
          restaurantsInfoAr: _restaurantsArCtrl.text,
          restaurantsInfoEn: _restaurantsEnCtrl.text,
          facilitiesInfoAr: _facilitiesArCtrl.text,
          facilitiesInfoEn: _facilitiesEnCtrl.text,
          busRulesAr: _busRulesArCtrl.text,
          busRulesEn: _busRulesEnCtrl.text,
          uploadedFileName: _uploadedFileName,
          clearUploadedFile: _uploadedFileName == null,
          uploadedFileContent: _fileContentCtrl.text,
          geminiApiKey: _apiKeyCtrl.text,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.sageEmerald,
        behavior: SnackBarBehavior.floating,
        content: Text(
          isArabic
              ? 'تم حفظ استبيان وملف الرحلة وحصر المساعد الذكي بهما ✓'
              : 'Trip survey & file saved and locked for AI Assistant ✓',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            isArabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
            color: AppColors.deepCharcoal,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isArabic ? 'استبيان وملف الرحلة' : 'Trip Survey & File',
          style: AppTypography.getDisplayFont(
            isArabic,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          LanguageTogglePill(),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Strict AI Lock Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.peachTint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.peachBorder, width: 1.3),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.shieldCheck,
                          color: AppColors.fieryCoral, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isArabic
                              ? 'نموذج Gemini الذكي محصور قطعاً في البيانات المدخلة والملف المرفوع هنا فقط، وعند نقص أي معلومة يوجّه المسافر لهاتف السائق.'
                              : 'Gemini AI is strictly locked to this survey & uploaded file; missing details redirect passengers to the driver phone.',
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepCharcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 1: Full Trip File Upload
                _buildSectionCard(
                  isArabic: isArabic,
                  icon: LucideIcons.fileUp,
                  title: isArabic
                      ? 'رفع ملف معلومات الرحلة المتكامل'
                      : 'Upload Full Trip Info File',
                  children: [
                    if (_uploadedFileName != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.mintTint,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.mintBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(LucideIcons.fileCheck2,
                                size: 16, color: AppColors.sageEmerald),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _uploadedFileName!,
                                style: AppTypography.getBodyFont(
                                  isArabic,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sageEmerald,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(LucideIcons.trash2,
                                  size: 16, color: AppColors.crimsonAlert),
                              onPressed: () => setState(() {
                                _uploadedFileName = null;
                                _fileContentCtrl.clear();
                              }),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickFileFromDevice(isArabic),
                            icon: const Icon(LucideIcons.upload, size: 16),
                            label: Text(
                              isArabic ? 'رفع ملف (.txt/.json)' : 'Upload File',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _loadSampleFile(isArabic),
                            icon: const Icon(LucideIcons.fileText, size: 16),
                            label: Text(
                              isArabic ? 'تعبئة قالب ملف' : 'Load Template',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _fileContentCtrl,
                      maxLines: 6,
                      style: AppTypography.getBodyFont(isArabic, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: isArabic
                            ? 'محتوى ملف الرحلة الكامل (مقروء للذكاء الاصطناعي)'
                            : 'Full Trip File Content (AI Knowledge Base)',
                        alignLabelWithHint: true,
                        hintText: isArabic
                            ? 'ارفع ملفاً أو الصق جميع تفاصيل الرحلة والمطاعم والمحطات هنا...'
                            : 'Upload a file or paste full trip, station & restaurant details...',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 2: Driver & Bus Survey
                _buildSectionCard(
                  isArabic: isArabic,
                  icon: LucideIcons.bus,
                  title: isArabic
                      ? 'استبيان السائق والحافلة والرحلة'
                      : 'Driver, Bus & Trip Survey',
                  children: [
                    _buildTextField(
                      controller: isArabic ? _driverNameArCtrl : _driverNameEnCtrl,
                      label: isArabic ? 'اسم السائق' : 'Driver Name',
                      icon: LucideIcons.user,
                      isArabic: isArabic,
                      requiredField: true,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _driverPhoneCtrl,
                      label: isArabic
                          ? 'رقم هاتف السائق (يُعرض عند نقص المعلومة)'
                          : 'Driver Phone (Fallback Contact)',
                      icon: LucideIcons.phone,
                      isArabic: isArabic,
                      keyboardType: TextInputType.phone,
                      requiredField: true,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _tripCodeCtrl,
                            label: isArabic ? 'رمز الرحلة' : 'Trip Code',
                            icon: LucideIcons.hash,
                            isArabic: isArabic,
                            requiredField: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            controller: _busIdCtrl,
                            label: isArabic ? 'رقم/اسم الحافلة' : 'Bus ID',
                            icon: LucideIcons.bus,
                            isArabic: isArabic,
                            requiredField: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: isArabic ? _routeArCtrl : _routeEnCtrl,
                      label: isArabic ? 'خط السير' : 'Route',
                      icon: LucideIcons.mapPin,
                      isArabic: isArabic,
                      requiredField: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 3: Timing & Arrival Survey
                _buildSectionCard(
                  isArabic: isArabic,
                  icon: LucideIcons.clock,
                  title: isArabic
                      ? 'مواعيد الاستراحة والوصول'
                      : 'Stop & Arrival Schedule',
                  children: [
                    _buildTextField(
                      controller: isArabic ? _stopArCtrl : _stopEnCtrl,
                      label: isArabic ? 'اسم محطة الاستراحة' : 'Rest Stop Name',
                      icon: LucideIcons.coffee,
                      isArabic: isArabic,
                      requiredField: true,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _departureTimeCtrl,
                            label: isArabic ? 'موعد التحرك' : 'Departure Time',
                            icon: LucideIcons.play,
                            isArabic: isArabic,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            controller: _arrivalTimeCtrl,
                            label: isArabic ? 'موعد الوصول' : 'Arrival Time',
                            icon: LucideIcons.flag,
                            isArabic: isArabic,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 4: Restaurants, Facilities, Rules & Gemini Key
                _buildSectionCard(
                  isArabic: isArabic,
                  icon: LucideIcons.utensils,
                  title: isArabic
                      ? 'المطاعم والخدمات وتعليمات الحافلة'
                      : 'Restaurants, Facilities & Bus Rules',
                  children: [
                    _buildTextField(
                      controller:
                          isArabic ? _restaurantsArCtrl : _restaurantsEnCtrl,
                      label: isArabic
                          ? 'المطاعم والكافيهات في المحطة'
                          : 'Restaurants & Cafes',
                      icon: LucideIcons.utensilsCrossed,
                      isArabic: isArabic,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller:
                          isArabic ? _facilitiesArCtrl : _facilitiesEnCtrl,
                      label: isArabic
                          ? 'الخدمات (المسجد، دورات المياه، التموينات)'
                          : 'Facilities (Mosque, Restrooms, Store)',
                      icon: LucideIcons.building2,
                      isArabic: isArabic,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: isArabic ? _busRulesArCtrl : _busRulesEnCtrl,
                      label: isArabic
                          ? 'تعليمات الحافلة والواي فاي'
                          : 'Bus Rules & Wi-Fi',
                      icon: LucideIcons.wifi,
                      isArabic: isArabic,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _apiKeyCtrl,
                      label: isArabic
                          ? 'مفتاح Gemini API (اختياري للتشغيل السحابي المباشر)'
                          : 'Gemini API Key (Optional for live cloud calls)',
                      icon: LucideIcons.keyRound,
                      isArabic: isArabic,
                      obscureText: true,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                TactileButton(
                  text: isArabic
                      ? 'حفظ البيانات والملف وحصر المساعد الذكي'
                      : 'Save Survey & Lock AI to File',
                  icon: LucideIcons.checkCircle2,
                  onPressed: () => _saveSurveyAndFile(isArabic),
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required bool isArabic,
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderStone, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.peachTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: AppColors.fieryCoral),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.getDisplayFont(
                    isArabic,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isArabic,
    int maxLines = 1,
    bool requiredField = false,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: obscureText ? 1 : maxLines,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: AppTypography.getBodyFont(isArabic, fontSize: 13),
      validator: requiredField
          ? (val) {
              if (val == null || val.trim().isEmpty) {
                return isArabic ? 'هذا الحقل مطلوب' : 'This field is required';
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: AppColors.charcoalMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
