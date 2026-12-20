/// ai_engine/algorithms/ids_algorithm.dart
/// =========================================
/// Iterative Deepening Search (IDS / IDDFS) solver for 6×6 Chess Endgames.
///
/// Strategy:
/// - Runs repeated Depth-Limited DFS (`DLS`) passes for `limit = 1, 2, …, d`.
/// - Uses an `onPath` set for cycle avoidance along the active branch only
///   (never a global visited table that could block a shorter path).
/// - Guaranteed **Complete** and **Optimal** on uniform-cost edges while
///   keeping memory strictly linear `O(b · d)` instead of BFS's `O(b^d)`.
library;

import '../base_algorithm.dart';
import '../heuristics.dart';
import '../moves_engine.dart';
import '../search_models.dart';

/// Internal outcome of a single Depth-Limited Search (DLS) pass.
enum _DlsOutcome { found, cutoff, exhausted, nodeCap }

/// Iterative Deepening Search combining BFS optimality with DFS linear memory.
class IdsAlgorithm extends SearchAlgorithm {
  /// Creates an [IdsAlgorithm] solver instance.
  const IdsAlgorithm();

  @override
  String get id => 'ids';

  @override
  String get nameEn => 'Iterative Deepening (IDS)';

  @override
  String get nameAr => 'البحث بالعمق المتكرر (IDS)';

  @override
  AlgorithmCategory get category => AlgorithmCategory.uninformed;

  @override
  String get dataStructureEn => 'Depth-Limited Stack';

  @override
  String get dataStructureAr => 'مكدس بحد عمق متزايد';

  @override
  String get formula => 'DLS(l = 1, 2, …, d)';

  @override
  String get timeComplexity => 'O(b^d)';

  @override
  String get spaceComplexity => 'O(b · d)';

  @override
  bool get isComplete => true;

  @override
  bool get isOptimal => true;

  @override
  String get shortDescEn =>
      'Repeatedly runs depth-limited DFS with increasing bounds (1, 2, …, d). '
      'Combines BFS shortest-path optimality with linear O(b · d) stack memory.';

  @override
  String get shortDescAr =>
      'يكرر البحث بالعمق المحدود مع زيادة الحد تدريجياً (1، 2، …، d). '
      'يجمع بين أمثلية BFS لأقصر مسار وذاكرة خطية منخفضة O(b · d).';

  @override
  ExplainerAnimationType get explainerAnimationType =>
      ExplainerAnimationType.idsDepthLimitWave;

  @override
  SearchResult solve(
    BoardState start, {
    int maxNodes = 50000,
    int maxDepth = 40,
    BlackPolicy blackPolicy = BlackPolicy.centerSeeking,
  }) {
    final telemetry = SearchTelemetry();
    final invalid = validateStart(start, telemetry);
    if (invalid != null) return invalid;

    if (MovesEngine.isCheckmate(start)) {
      return buildSolvedResult(telemetry, const <MoveStep>[]);
    }

    // === YOUR SEARCH LOGIC HERE ===
    for (var limit = 1; limit <= maxDepth; limit++) {
      final onPath = <BoardState>{start};
      final pathTransitions = <SuccessorTransition>[];

      final outcome = _depthLimitedSearch(
        current: start,
        depth: 0,
        limit: limit,
        maxNodes: maxNodes,
        blackPolicy: blackPolicy,
        onPath: onPath,
        pathTransitions: pathTransitions,
        telemetry: telemetry,
      );

      switch (outcome) {
        case _DlsOutcome.found:
          final steps = buildStepsFromTransitions(
            pathTransitions,
            heuristicFn: endgameHeuristic,
          );
          return buildSolvedResult(telemetry, steps);
        case _DlsOutcome.nodeCap:
          return buildNodeCapResult(telemetry);
        case _DlsOutcome.exhausted:
          return buildFailedResult(
            telemetry,
            message:
                'IDS explored all reachable states without finding checkmate.',
          );
        case _DlsOutcome.cutoff:
          // Deepen the bound and retry.
          break;
      }
    }

    return buildFailedResult(
      telemetry,
      message: 'IDS reached max depth ($maxDepth) without finding checkmate.',
    );
  }

  _DlsOutcome _depthLimitedSearch({
    required BoardState current,
    required int depth,
    required int limit,
    required int maxNodes,
    required BlackPolicy blackPolicy,
    required Set<BoardState> onPath,
    required List<SuccessorTransition> pathTransitions,
    required SearchTelemetry telemetry,
  }) {
    if (telemetry.expandedNodes >= maxNodes) {
      return _DlsOutcome.nodeCap;
    }

    telemetry.recordExpansion(
      current,
      frontierSize: pathTransitions.length + 1,
      g: depth.toDouble(),
      h: endgameHeuristic(current),
    );
    telemetry.updateMaxFrontier(pathTransitions.length + 1);

    if (MovesEngine.isCheckmate(current)) {
      return _DlsOutcome.found;
    }

    if (depth >= limit) {
      return _DlsOutcome.cutoff;
    }

    var anyCutoff = false;
    final successors = MovesEngine.getSuccessors(
      current,
      blackPolicy: blackPolicy,
    );

    for (final transition in successors) {
      // Early checkmate check inside the current depth limit preserves
      // shortest-path optimality because all shorter limits were exhausted.
      if (transition.isCheckmate) {
        telemetry.recordGeneration();
        pathTransitions.add(transition);
        telemetry.updateMaxFrontier(pathTransitions.length + 1);
        return _DlsOutcome.found;
      }

      final next = transition.nextState;
      // Avoid cycles along the current branch without blocking shorter paths.
      if (onPath.contains(next)) continue;

      telemetry.recordGeneration();

      // Reached the depth limit on a non-checkmate child: record cutoff.
      if (depth + 1 >= limit) {
        anyCutoff = true;
        continue;
      }

      onPath.add(next);
      pathTransitions.add(transition);
      telemetry.updateMaxFrontier(pathTransitions.length + 1);

      final childOutcome = _depthLimitedSearch(
        current: next,
        depth: depth + 1,
        limit: limit,
        maxNodes: maxNodes,
        blackPolicy: blackPolicy,
        onPath: onPath,
        pathTransitions: pathTransitions,
        telemetry: telemetry,
      );

      if (childOutcome == _DlsOutcome.found ||
          childOutcome == _DlsOutcome.nodeCap) {
        return childOutcome;
      }
      if (childOutcome == _DlsOutcome.cutoff) {
        anyCutoff = true;
      }

      pathTransitions.removeLast();
      onPath.remove(next);
    }

    return anyCutoff ? _DlsOutcome.cutoff : _DlsOutcome.exhausted;
  }
}
