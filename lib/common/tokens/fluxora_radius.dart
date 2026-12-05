import 'package:flutter/widgets.dart';

/// Fluxora Soft Rounded. Choose a role, not the nearest numerical radius.
///
/// Dense content keeps smaller corners; broad surfaces use larger corners.
/// Pills belong to short actions and selections, not multiline content.
/// Light/dark themes and all materials share the same geometry. Platform
/// differences belong to layout, hit targets and exposed sheet edges.
abstract final class FluxoraRadius {
  // ── Scale ────────────────────────────────────────────────────────────────

  static const none = 0.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 36.0;

  /// Fully rounded (pill). Large enough to always clamp to half the shortest
  /// side for any realistic widget size.
  static const full = 999.0;

  // ── Semantic aliases ─────────────────────────────────────────────────────

  /// Dashboard cards and grouped settings panels.
  static const card = xl;

  /// Dense node cards, nested panels and selectable list rows.
  static const compactCard = lg;
  static const listItem = lg;

  /// Short actions use a pill without changing their content padding.
  static const button = full;

  /// Filters and status capsules use StadiumBorder, including at large text.
  static const chip = full;

  static const menu = 20.0;
  static const tooltip = md;

  /// Modal surfaces. Attached sheets only round their exposed edges.
  static const dialog = 28.0;
  static const sheet = 28.0;

  /// A 4 px inset keeps the navigation lens concentric with the dock.
  static const navigation = 28.0;
  static const navigationItem = 24.0;

  /// Short editor fields stay rectangular enough to distinguish text entry.
  static const inputCompact = md;

  /// Form fields keep one outline in normal, error, disabled and focus states.
  static const field = 18.0;

  /// Rounded-square floating actions preserve their familiar silhouette.
  static const fab = 20.0;

  /// Rounded-square icons and thumbnails.
  static const icon = sm;

  /// Tiny metadata tags. Full status capsules use [chip].
  static const badge = sm;

  /// Avatars and circular nodes.
  static const avatar = full;

  // ── Common BorderRadius (const, ready to use) ────────────────────────────

  static const zero = BorderRadius.zero;
  static const xsAll = BorderRadius.all(Radius.circular(xs));
  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const xlAll = BorderRadius.all(Radius.circular(xl));
  static const fullAll = BorderRadius.all(Radius.circular(full));

  static const cardAll = xlAll;
  static const compactCardAll = lgAll;
  static const listItemAll = lgAll;
  static const menuAll = BorderRadius.all(Radius.circular(menu));
  static const tooltipAll = mdAll;
  static const navigationItemAll = BorderRadius.all(
    Radius.circular(navigationItem),
  );
  static const buttonAll = fullAll;
  static const dialogAll = BorderRadius.all(Radius.circular(dialog));
  static const sheetAll = BorderRadius.all(Radius.circular(sheet));
  static const fieldAll = BorderRadius.all(Radius.circular(field));
  static const fabAll = BorderRadius.all(Radius.circular(fab));

  /// Top-only rounding, used by sheets and anchored panels.
  static const sheetTop = BorderRadius.vertical(top: Radius.circular(sheet));

  /// The desktop side sheet is attached to the physical right window edge.
  static const sideSheetLeading = BorderRadius.horizontal(
    left: Radius.circular(sheet),
  );

  /// Vertical rounding used by grouped list blocks.
  static const groupTop = BorderRadius.vertical(top: Radius.circular(card));
  static const groupBottom = BorderRadius.vertical(
    bottom: Radius.circular(card),
  );
}
