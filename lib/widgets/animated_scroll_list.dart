import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class AnimatedScrollList extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final EdgeInsets? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final ScrollController? controller;
  final int? staggerDurationMs;
  final double? verticalOffset;
  final double? horizontalOffset;

  const AnimatedScrollList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.controller,
    this.staggerDurationMs = 300,
    this.verticalOffset = 50,
    this.horizontalOffset,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: ListView.builder(
        padding: padding,
        physics: physics,
        shrinkWrap: shrinkWrap,
        controller: controller,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: Duration(milliseconds: staggerDurationMs ?? 300),
            child: horizontalOffset != null
                ? SlideAnimation(
                    horizontalOffset: horizontalOffset,
                    child: FadeInAnimation(
                      child: itemBuilder(context, index),
                    ),
                  )
                : SlideAnimation(
                    verticalOffset: verticalOffset,
                    child: FadeInAnimation(
                      child: itemBuilder(context, index),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class AnimatedScrollGrid extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final int crossAxisCount;
  final EdgeInsets? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final ScrollController? controller;
  final int? staggerDurationMs;
  final double? verticalOffset;
  final double? horizontalOffset;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;

  const AnimatedScrollGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.crossAxisCount,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.controller,
    this.staggerDurationMs = 300,
    this.verticalOffset = 50,
    this.horizontalOffset,
    this.mainAxisSpacing = 16,
    this.crossAxisSpacing = 16,
    this.childAspectRatio = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: GridView.builder(
        padding: padding,
        physics: physics,
        shrinkWrap: shrinkWrap,
        controller: controller,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: Duration(milliseconds: staggerDurationMs ?? 300),
            columnCount: crossAxisCount,
            child: horizontalOffset != null
                ? SlideAnimation(
                    horizontalOffset: horizontalOffset,
                    child: FadeInAnimation(
                      child: itemBuilder(context, index),
                    ),
                  )
                : SlideAnimation(
                    verticalOffset: verticalOffset,
                    child: FadeInAnimation(
                      child: itemBuilder(context, index),
                    ),
                  ),
          );
        },
      ),
    );
  }
}