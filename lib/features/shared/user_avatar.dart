import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/pressable.dart';
import '../../state/app_scope.dart';

/// The signed-in person's initials on an accent circle, or a person glyph
/// for guests.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.size = 60,
    this.onPressed,
    this.semanticLabel,
  });

  final double size;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final session = AppScope.of(context).session;

    final avatar = ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final user = session.user;
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: user == null ? c.secondaryFill : c.highlight,
          ),
          child:
              user == null
                  ? Icon(
                    CupertinoIcons.person_fill,
                    size: size * 0.55,
                    color: c.secondaryLabel,
                  )
                  : Text(
                    user.initials,
                    style: TextStyle(
                      fontSize: size * 0.4,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      color: c.onHighlight,
                    ),
                  ),
        );
      },
    );

    if (onPressed == null) return ExcludeSemantics(child: avatar);
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.9,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: size < 44 ? 44 : size,
        child: Center(child: ExcludeSemantics(child: avatar)),
      ),
    );
  }
}
