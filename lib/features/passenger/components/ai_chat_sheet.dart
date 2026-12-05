import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/services/gemini_ai_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../providers/trip_state_provider.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isDriverRedirect;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isDriverRedirect = false,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

class AiChatSheet extends ConsumerStatefulWidget {
  const AiChatSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AiChatSheet(),
    );
  }

  @override
  ConsumerState<AiChatSheet> createState() => _AiChatSheetState();
}

class _AiChatSheetState extends ConsumerState<AiChatSheet> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GeminiAiService _geminiService = GeminiAiService();

  bool _isTyping = false;
  String? _inputError;
  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    final isArabic = ref.read(isArabicProvider);
    final trip = ref.read(tripStateProvider);
    final passenger = trip.currentPassenger;
    final seat = passenger?.seat ?? '-';
    final paxName = passenger?.getName(isArabic) ?? '';

    _messages = [
      ChatMessage(
        text: isArabic
            ? 'مرحباً ${paxName.isNotEmpty ? paxName : 'بك'}! 🚌 أنا مساعدك الذكي في رحلة ${trip.tripCode} (${trip.busId}) ومقعدك ($seat)، وإجاباتي محصورة في ملف وبيانات الرحلة فقط.'
            : 'Welcome ${paxName.isNotEmpty ? paxName : ''}! 🚌 I am your Tell Me AI assistant for ${trip.tripCode} (${trip.busId}), seat ($seat), strictly bound to the trip file & survey.',
        isUser: false,
      ),
    ];
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    final isArabic = ref.read(isArabicProvider);
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    // Workshop 04 validation rule: optional passenger inquiry <= 100 chars
    if (trimmed.length > 100) {
      setState(() {
        _inputError = isArabic
            ? 'الاستفسار يجب ألا يتجاوز 100 حرف (${trimmed.length}/100)'
            : 'Inquiry must not exceed 100 characters (${trimmed.length}/100)';
      });
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _inputError = null;
      _messages.add(ChatMessage(text: trimmed, isUser: true));
      _isTyping = true;
    });
    _inputController.clear();
    _scrollToBottom();

    final trip = ref.read(tripStateProvider);
    final reply = await _geminiService.answerQuery(
      query: trimmed,
      trip: trip,
      isArabic: isArabic,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(
        ChatMessage(
          text: reply.text,
          isUser: false,
          isDriverRedirect: reply.isFallbackToDriver,
        ),
      );
      _isTyping = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);
    final trip = ref.watch(tripStateProvider);
    final hasFile = trip.uploadedFileContent.trim().isNotEmpty;
    final hasGeminiKey = trip.geminiApiKey.trim().isNotEmpty && !trip.isOfflineMode;

    final List<String> quickChips = isArabic
        ? [
            'كم باقي على التحرك؟',
            'ما هي المطاعم والخدمات؟',
            'معلومات السائق والوصول',
            'هل توجد صيدلية قريبة؟',
          ]
        : [
            'Time left to depart?',
            'Station restaurants & facilities',
            'Driver & arrival info',
            'Is there a pharmacy nearby?',
          ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.warmIvory,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.borderStone,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.coralHeroGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.coralShadow,
                  ),
                  child: const Icon(LucideIcons.sparkles, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'مساعد أخبرني الذكي' : 'Tell Me AI Companion',
                        style: AppTypography.getDisplayFont(
                          isArabic,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: trip.isOfflineMode
                                  ? AppColors.amberLate
                                  : AppColors.sageEmerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? '${hasGeminiKey ? "Gemini Few-Shot" : "محصور بملف الرحلة"} • ${trip.tripCode}'
                                  : '${hasGeminiKey ? "Gemini Few-Shot" : "Trip-File Locked"} • ${trip.tripCode}',
                              style: AppTypography.getBodyFont(
                                isArabic,
                                fontSize: 11,
                                color: AppColors.charcoalMuted,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.x, color: AppColors.charcoalMuted),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Grounding lock indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.peachTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.peachBorder),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.shieldCheck, size: 14, color: AppColors.fieryCoral),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      isArabic
                          ? (hasFile
                              ? 'مقيد بملف (${trip.uploadedFileName ?? "الرحلة"}) والاستبيان • سطر واحد'
                              : 'مقيد ببيانات استبيان السائق فقط • سطر واحد')
                          : (hasFile
                              ? 'Locked to file (${trip.uploadedFileName ?? "Trip"}) & survey • 1-line'
                              : 'Locked to driver survey data only • 1-line reply'),
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepCharcoal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: AppColors.borderStone, height: 14),

          // Quick Question Suggestion Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: quickChips.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () => _sendMessage(quickChips[index]),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderStone),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      quickChips[index],
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepCharcoal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Message list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildBubble(msg, isArabic);
              },
            ),
          ),

          // Typing indicator
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderStone),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.fieryCoral),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isArabic ? 'المساعد يبحث في ملف الرحلة...' : 'Checking trip file...',
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 11,
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          if (_inputError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Row(
                children: [
                  const Icon(LucideIcons.alertCircle, size: 14, color: AppColors.crimsonAlert),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _inputError!,
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.crimsonAlert,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Input field and send button (100 char max per Workshop 04 spec)
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 10,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(top: BorderSide(color: AppColors.borderStone)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    maxLength: 100,
                    onSubmitted: _sendMessage,
                    onChanged: (_) {
                      if (_inputError != null) {
                        setState(() => _inputError = null);
                      }
                    },
                    style: AppTypography.getBodyFont(isArabic, fontSize: 14),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: isArabic
                          ? 'اسأل عن الرحلة (بحد أقصى 100 حرف)...'
                          : 'Ask about trip (max 100 chars)...',
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () => _sendMessage(_inputController.text),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppColors.coralHeroGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppColors.coralShadow,
                    ),
                    child: const Icon(
                      LucideIcons.send,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg, bool isArabic) {
    final isUser = msg.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: msg.isDriverRedirect ? AppColors.amberTint : AppColors.peachTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                msg.isDriverRedirect ? LucideIcons.phoneCall : LucideIcons.sparkles,
                color: msg.isDriverRedirect ? AppColors.amberLate : AppColors.fieryCoral,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.deepCharcoal
                    : (msg.isDriverRedirect ? AppColors.amberTint : AppColors.surfaceWhite),
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(18),
                  bottomLeft: !isUser ? const Radius.circular(4) : const Radius.circular(18),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: msg.isDriverRedirect
                            ? AppColors.warmMarigold
                            : AppColors.borderStone,
                        width: 1.2,
                      ),
                boxShadow: isUser ? null : AppColors.cardShadow,
              ),
              child: Text(
                msg.text,
                style: AppTypography.getBodyFont(
                  isArabic,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isUser ? Colors.white : AppColors.deepCharcoal,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.deepCharcoal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(LucideIcons.user, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}
