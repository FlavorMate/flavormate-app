import 'package:flavormate/core/cache/cache_image_provider.dart';
import 'package:flavormate/core/cache/provider/p_cached_image.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FCircleAvatar extends ConsumerWidget {
  final AccountDto account;
  final double radius;
  final VoidCallback? onTap;
  final Widget? child;

  const FCircleAvatar({
    super.key,
    required this.account,
    this.radius = 20,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = account.displayName.characters.firstOrNull ?? '?';

    final resolution = UImage.getResolution(ref, context, .Plane, radius * 2);

    final image = account.avatar
        ?.url(resolution)
        .let((it) => ref.watch(pCachedImageProvider(it)));

    return _buildWidget(context, image, initials);
  }

  Widget _buildWidget(
    BuildContext context,
    CacheImageProvider? image,
    String initials,
  ) {
    return MergeSemantics(
      child: Semantics(
        label: account.displayName,
        child: SizedBox(
          height: radius * 2,
          width: radius * 2,
          child: M3EButton(
            onPressed: onTap,
            decoration: .styleFrom(
              backgroundBuilder: (_, states, _) => Material(
                color: context.colorScheme.primary,
                child: Stack(
                  fit: .expand,
                  children: [
                    Center(
                      child: Text(
                        initials,
                        // The whole name is read instead
                        semanticsLabel: '',
                        style: context.textTheme.bodyMedium!.copyWith(
                          fontSize: radius,
                          color: context.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    ?image?.let(
                      (it) => Image(
                        image: it,
                        fit: .cover,
                      ),
                    ),
                    // The button draws this below the picture
                    AnimatedContainer(
                      duration: M3EMotion.short3,
                      curve: M3EMotion.standard,
                      color:
                          M3EStateLayer.resolveOverlayColor(
                            context.colorScheme.onPrimary,
                            states,
                          ) ??
                          Colors.transparent,
                    ),
                    ?child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
