import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../responsive/bp.dart';

/// Keeps the draft and review content aligned inside full-width scroll views.
class TransactionDraftLayout {
  TransactionDraftLayout(BoxConstraints constraints)
    : _width = constraints.maxWidth,
      _breakpoint = Bp.fromConstraints(constraints);

  static const _singlePaneMaxWidth = 560.0;
  static const _instructionsMaxWidth = 720.0;
  static const _summaryWidth = 360.0;
  static const _paneSpacing = 24.0;

  final double _width;
  final Bp _breakpoint;

  bool get split => _breakpoint.isAtLeast(Bp.expanded);

  double get verticalInset => _breakpoint == Bp.compact ? 16.0 : 24.0;

  double get horizontalInset {
    final maxWidth = split
        ? _instructionsMaxWidth + _paneSpacing + _summaryWidth
        : _singlePaneMaxWidth;
    return math.max(verticalInset, (_width - maxWidth) / 2);
  }

  EdgeInsetsDirectional get instructionsPadding {
    return EdgeInsetsDirectional.fromSTEB(
      horizontalInset,
      verticalInset,
      split ? _paneSpacing : horizontalInset,
      verticalInset,
    );
  }

  double get summaryPaneWidth => _summaryWidth + horizontalInset;

  EdgeInsetsDirectional get summaryPadding {
    return EdgeInsetsDirectional.only(
      top: verticalInset,
      end: horizontalInset,
      bottom: verticalInset,
    );
  }
}
