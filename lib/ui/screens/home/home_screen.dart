import 'package:flutter/material.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/home/widgets/hero_card.dart';
import 'package:task_stella/ui/screens/home/widgets/home_empty_card.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/section_header.dart';
import 'package:task_stella/ui/widgets/week_strip.dart';

/// Static Home dashboard shell with greeting header, week strip, flat Focus
/// hero card, and `"Coming soon"` preview cards for future live summaries.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.walletService,
    required this.onOpenFocus,
    this.nowProvider,
  });

  final WalletService walletService;
  final VoidCallback onOpenFocus;
  final DateTime Function()? nowProvider;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = _now();
  }

  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  String _greetingForHour(int hour) {
    if (hour >= 5 && hour < 12) {
      return 'Good morning!';
    }
    if (hour >= 12 && hour < 17) {
      return 'Good afternoon!';
    }
    return 'Good evening!';
  }

  Widget _buildHeader(
    AppColors colors,
    TextTheme textTheme,
    DateTime referenceNow,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.screenPadding,
        AppTokens.space16,
        AppTokens.screenPadding,
        AppTokens.space12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: AppTokens.minTouchTarget,
            height: AppTokens.minTouchTarget,
            decoration: BoxDecoration(
              color: colors.tintLavender,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline,
              color: colors.accentOnTint,
              size: AppTokens.space24,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              _greetingForHour(referenceNow.hour),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          CoinChip(amount: widget.walletService.balance),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final referenceNow = _now();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(colors, textTheme, referenceNow),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.screenPadding,
                  AppTokens.space8,
                  AppTokens.screenPadding,
                  AppTokens.space32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WeekStrip(
                      selectedDate: _selectedDate,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedDate = date;
                        });
                      },
                    ),
                    const SizedBox(height: AppTokens.space24),
                    HeroCard(onStartFocus: widget.onOpenFocus),
                    const SizedBox(height: AppTokens.sectionGap),
                    const SectionHeader(
                      title: "Today's tasks",
                      actionLabel: 'See all',
                    ),
                    const HomeEmptyCard(
                      icon: Icons.task_alt_outlined,
                      message: 'Coming soon',
                      subtitle: 'Daily tasks preview will appear here.',
                    ),
                    const SizedBox(height: AppTokens.sectionGap),
                    const SectionHeader(
                      title: 'Upcoming assignments',
                      actionLabel: 'See all',
                    ),
                    const HomeEmptyCard(
                      icon: Icons.assignment_outlined,
                      message: 'Coming soon',
                      subtitle:
                          'Upcoming assignments preview will appear here.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
