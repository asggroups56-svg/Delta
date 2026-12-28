import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:my_template/core/services/gemini_service.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/theme/app_text_style.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

class AiChatBottomSheetWidget extends StatefulWidget {
  const AiChatBottomSheetWidget({super.key});

  @override
  State<AiChatBottomSheetWidget> createState() =>
      _AiChatBottomSheetWidgetState();
}

class _AiChatBottomSheetWidgetState extends State<AiChatBottomSheetWidget> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  bool _isThinking = false;
  late final List<Map<String, String>> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isEmpty) {
      _messages.add({'role': 'ai', 'text': AppLocaleKey.aiWelcomeMessage.tr()});
    }
  }

  void _showApiKeyDialog() {
    final keyController = TextEditingController(text: GeminiService.apiKey);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.cardColor(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(Icons.key_rounded, color: AppColor.emeraldTeal, size: 22.r),
            Gap(8.w),
            Text(
              'Google AI Studio Key',
              style: AppTextStyle.bodyMedium(ctx).copyWith(
                color: AppColor.whiteColor(ctx),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'أدخل مفتاح API الخاص بك من Google AI Studio لتفعيل نموذج Gemini المباشر:',
              style: AppTextStyle.bodySmall(ctx).copyWith(
                color: AppColor.whiteColor(ctx).withValues(alpha: 0.7),
              ),
            ),
            Gap(12.h),
            TextField(
              controller: keyController,
              style: AppTextStyle.bodySmall(
                ctx,
              ).copyWith(color: AppColor.whiteColor(ctx)),
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                hintStyle: AppTextStyle.bodySmall(ctx).copyWith(
                  color: AppColor.whiteColor(ctx).withValues(alpha: 0.3),
                ),
                filled: true,
                fillColor: AppColor.cardSurfaceColor(ctx),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: AppTextStyle.bodySmall(ctx).copyWith(
                color: AppColor.whiteColor(ctx).withValues(alpha: 0.6),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.emeraldTeal,
            ),
            onPressed: () {
              GeminiService.apiKey = keyController.text.trim();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('تم حفظ مفتاح Google AI Studio بنجاح!'),
                  backgroundColor: AppColor.emeraldTeal,
                ),
              );
            },
            child: Text(
              'حفظ',
              style: AppTextStyle.bodyMedium(ctx).copyWith(
                fontWeight: FontWeight.bold,
                color: AppColor.whiteColor(ctx),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage([String? customText]) async {
    final text = (customText ?? _controller.text).trim();
    if (text.isEmpty || _isThinking) return;

    if (customText == null) {
      _controller.clear();
    }
    _focusNode.unfocus();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isThinking = true;
    });

    _scrollToBottom();

    try {
      final response = await GeminiService.generateResponse(
        prompt: text,
        history: _messages,
      );

      if (!mounted) return;
      setState(() {
        _isThinking = false;
        _messages.add({'role': 'ai', 'text': response});
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isThinking = false;
        _messages.add({
          'role': 'ai',
          'text':
              'حصل خطأ أثناء الاتصال بالنموذج، تأكد من الإنترنت أو من مفتاح الـ API وحاول تاني.',
          'isError': 'true',
        });
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _copyMessage(String text) {
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم نسخ الرسالة'),
        backgroundColor: AppColor.emeraldTeal,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> suggestions =
        context.locale.languageCode == 'ar'
        ? [
            {'label': 'ما هي عاصمة اليمن؟', 'query': 'ما هي عاصمة اليمن؟'},
            {'label': 'ماهي عاصمة مصر؟', 'query': 'ماهي عاصمة مصر؟'},
            {'label': 'احسب ضريبة 2000 ريال', 'query': 'احسب ضريبة 2000 ريال'},
            {'label': 'ما هي عاصمة فلسطين؟', 'query': 'ما هي عاصمة فلسطين؟'},
          ]
        : [
            {
              'label': 'What is capital of Yemen?',
              'query': 'What is capital of Yemen?',
            },
            {
              'label': 'What is capital of Egypt?',
              'query': 'What is capital of Egypt?',
            },
            {
              'label': 'Calculate VAT for 2000 SAR',
              'query': 'Calculate VAT for 2000 SAR',
            },
            {
              'label': 'What is capital of Palestine?',
              'query': 'What is capital of Palestine?',
            },
          ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: AppColor.scaffoldColor(context),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 10.h, bottom: 4.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColor.whiteColor(context).withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColor.cardSurfaceColor(context),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24.r),
                topRight: Radius.circular(24.r),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColor.purpleAccent, AppColor.emeraldTeal],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColor.buttonTextColor(context),
                    size: 18.r,
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocaleKey.aiAssistantTitle.tr(),
                        style: AppTextStyle.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColor.titleFormFiledColor(context),
                        ),
                      ),
                      Text(
                        'Google AI Studio • Gemini',
                        style: AppTextStyle.bodySmall(context).copyWith(
                          color: AppColor.emeraldTeal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showApiKeyDialog,
                  icon: Icon(
                    Icons.key_rounded,
                    color: AppColor.emeraldTeal,
                    size: 20.r,
                  ),
                  tooltip: 'Google AI Studio Key',
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColor.whiteColor(context).withValues(alpha: 0.7),
                    size: 24.r,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 38.h,
            padding: EdgeInsets.symmetric(vertical: 4.h),
            color: AppColor.cardSurfaceColor(context),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              itemCount: suggestions.length,
              itemBuilder: (context, idx) {
                final item = suggestions[idx];
                return GestureDetector(
                  onTap: _isThinking ? null : () => _sendMessage(item['query']),
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.cardColor(context),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColor.purpleAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        item['label']!,
                        style: AppTextStyle.bodySmall(
                          context,
                        ).copyWith(color: AppColor.skyBlue),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(14.r),
              itemCount: _messages.length + (_isThinking ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isThinking) {
                  return _buildThinkingIndicator();
                }
                final msg = _messages[index];
                return _AnimatedBubble(
                  key: ValueKey(index),
                  child: _buildChatBubble(
                    msg['text']!,
                    msg['role'] == 'user',
                    isError: msg['isError'] == 'true',
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColor.cardSurfaceColor(context),
              border: Border(
                top: BorderSide(color: AppColor.borderColor(context)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    enabled: !_isThinking,
                    textAlign: TextAlign.start,
                    minLines: 1,
                    maxLines: 4,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColor.titleFormFiledColor(context),
                    ),
                    decoration: InputDecoration(
                      hintText: AppLocaleKey.aiInputHint.tr(),
                      hintStyle: TextStyle(
                        fontSize: 12.sp,
                        color: AppColor.hintColor(context),
                      ),
                      filled: true,
                      fillColor: AppColor.cardColor(context),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                Gap(8.w),
                GestureDetector(
                  onTap: _isThinking ? null : () => _sendMessage(),
                  child: AnimatedOpacity(
                    opacity: _isThinking ? 0.5 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColor.purpleAccent, AppColor.emeraldTeal],
                        ),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        color: AppColor.buttonTextColor(context),
                        size: 18.r,
                      ),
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

  Widget _buildThinkingIndicator() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h, right: 0, left: 40.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColor.cardSurfaceColor(context),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColor.emeraldTeal.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoadingAnimationWidget.threeArchedCircle(
              color: AppColor.emeraldTeal,
              size: 18.r,
            ),
            Gap(10.w),
            Text(
              AppLocaleKey.aiThinking.tr(),
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColor.titleFormFiledColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser, {bool isError = false}) {
    return Align(
      alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: GestureDetector(
        onLongPress: () => _copyMessage(text),
        child: Container(
          margin: EdgeInsets.only(
            bottom: 10.h,
            left: isUser ? 0 : 36.w,
            right: isUser ? 36.w : 0,
          ),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: isUser
                ? LinearGradient(
                    colors: [AppColor.purpleAccent, AppColor.oceanBlue],
                  )
                : null,
            color: isUser
                ? null
                : (isError
                      ? Colors.red.withValues(alpha: 0.08)
                      : AppColor.cardSurfaceColor(context)),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16.r),
              topRight: Radius.circular(16.r),
              bottomLeft: isUser ? Radius.circular(4.r) : Radius.circular(16.r),
              bottomRight: isUser
                  ? Radius.circular(16.r)
                  : Radius.circular(4.r),
            ),
            border: isUser
                ? null
                : Border.all(
                    color: isError
                        ? Colors.red.withValues(alpha: 0.3)
                        : AppColor.borderColor(context),
                  ),
          ),
          child: isUser
              ? Text(
                  text,
                  textAlign: TextAlign.start,
                  style: AppTextStyle.bodySmall(context).copyWith(
                    color: AppColor.buttonTextColor(context),
                    height: 1.5,
                  ),
                )
              : MarkdownBody(
                  data: text,
                  selectable: false,
                  styleSheet: MarkdownStyleSheet(
                    p: AppTextStyle.bodySmall(context).copyWith(
                      color: isError
                          ? Colors.red
                          : AppColor.whiteColor(
                              context,
                            ).withValues(alpha: 0.95),
                      height: 1.6,
                    ),
                    strong: AppTextStyle.bodySmall(context).copyWith(
                      color: AppColor.buttonTextColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                    listBullet: AppTextStyle.bodySmall(
                      context,
                    ).copyWith(color: AppColor.emeraldTeal),
                    code: AppTextStyle.bodySmall(context).copyWith(
                      backgroundColor: AppColor.cardColor(context),
                      color: AppColor.skyBlue,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// أنيميشن دخول بسيط (fade + slide) لكل رسالة جديدة
class _AnimatedBubble extends StatefulWidget {
  final Widget child;
  const _AnimatedBubble({super.key, required this.child});

  @override
  State<_AnimatedBubble> createState() => _AnimatedBubbleState();
}

class _AnimatedBubbleState extends State<_AnimatedBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
