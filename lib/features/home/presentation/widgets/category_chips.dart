import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';
import '../bloc/home_event.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  static const List<_Category> _categories = [
    _Category('all',    'All',     '🎵'),
    _Category('rain',   'Rain',    '🌧️'),
    _Category('fire',   'Fire',    '🔥'),
    _Category('ocean',  'Ocean',   '🌊'),
    _Category('forest', 'Forest',  '🌲'),
    _Category('wind',   'Wind',    '💨'),
    _Category('night',  'Night',   '🌙'),
    _Category('white',  'Focus',   '〰️'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) {
        if (p is HomeLoaded && c is HomeLoaded) {
          return p.selectedCategory != c.selectedCategory;
        }
        return false;
      },
      builder: (context, state) {
        final selected =
            state is HomeLoaded ? state.selectedCategory : 'all';

        return SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            itemBuilder: (ctx, i) {
              final cat = _categories[i];
              final isSelected = selected == cat.id;
              return GestureDetector(
                onTap: () => context
                    .read<HomeBloc>()
                    .add(FilterByCategoryEvent(cat.id)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.glass,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.glassBorder,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cat.emoji,
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        cat.label,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Category {
  final String id;
  final String label;
  final String emoji;
  const _Category(this.id, this.label, this.emoji);
}