import 'package:flutter/material.dart';
import 'package:resepku_app/shared/index.dart';

class RspElevatedButton extends ElevatedButton {
  RspElevatedButton({
    super.key,
    required VoidCallback onPressed,
    super.onLongPress,
    super.onHover,
    super.onFocusChange,
    super.style,
    super.focusNode,
    super.autofocus = false,
    super.clipBehavior,
    super.statesController,
    required String label,
    bool enabled = true,
    bool loading = false,
  }) : super(
         onPressed: enabled
             ? loading
                   ? () {}
                   : onPressed
             : null,
         child: Stack(
           alignment: Alignment.center,
           children: [
             // Keeps button width stable while loading.
             Opacity(opacity: loading ? 0.0 : 1.0, child: Text(label)),
             if (loading)
               SizedBox(
                 width: 18,
                 height: 18,
                 child: CircularProgressIndicator(
                   strokeWidth: 2.0,
                   color: AppTheme.theme.colorScheme.onSurface.withValues(
                     alpha: 0.38,
                   ),
                 ),
               ),
           ],
         ),
       );
}
