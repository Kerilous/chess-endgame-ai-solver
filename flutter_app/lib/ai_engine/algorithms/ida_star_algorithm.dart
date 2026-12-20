/// ai_engine/algorithms/ida_star_algorithm.dart
/// ==============================================
/// Iterative Deepening A* (IDA*) solver for 6×6 Chess Endgames.
///
/// Strategy:
/// - Performs depth-first searches bounded by an ascending `f(n) = g(n) + h(n)`
///   threshold, initialized to `h(start)`.
/// - Whenever a branch exceeds the current threshold, it is pruned and its `f`
///   value updates the next iteration's minimum threshold.
/// - Preserves A* shortest-path **Optimality** while reducing memory from
///   exponential `O(b^d)` down to linear `O(b · d)`.
library;

import 'dart:math' as math;

import '../base_algorithm.dart';
import '../heuristics.dart';
import '../moves_engine.dart';
import '../search_models.dart';

/// Internal status returned by each IDA* recursive branch.
enum _IdaStatus { found, pruned, nodeCap }

/// Iterative Deepening A* combining f-cost pruning with linear stack memory.
class IdaStarAlgorithm extends SearchAlgorithm {
  /// Creates an [IdaStarAlgorithm] solver instance.
  const IdaStarAlgorithm();

  @override
  String get id => 'ida_star';

  @override
  String get nameEn => 'IDA*';

  @override
  String get nameAr => 'A* المتدرج بالذاكرة (IDA*)';

  @override
  AlgorithmCategory get category => AlgorithmCategory.memoryBounded;

  @override
  String get dataStructureEn => 'f-Threshold DFS Stack';

  @override
  String get dataStructureAr => 'مكدس عمقي بعتبة f(n)';

  @override
  String get formula => 'f(n) = g(n) + h(n) ≤ limit';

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
      'Combines A* f(n) = g(n) + h(n) pruning with iterative depth-first thresholds. '
      'Guarantees the shortest checkmate while keeping memory strictly linear O(b · d).';

  @override
  String get shortDescAr =>
      'تجمع بين تقليم A* وفق f(n) = g(n) + h(n) والبحث العمقي المتكرر بعتبات متصاعدة. '
      'تضمن أقصر مسار للكش مات مع إبقاء استهلاك الذاكرة خطياً O(b · d).';

  @override
  ExplainerAnimationType get explainerAnimationType =>
      ExplainerAnimationType.idaThresholdRing;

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
    final startH = endgameHeuristic(start);
    var threshold = startH;

    while (threshold <= maxDepth && threshold.isFinite) {
      final onPath = <BoardState>{start};
      final pathTransitions = <SuccessorTransition>[];

      final (status, nextThreshold) = _search(
        current: start,
        g: 0.0,
        h: startH,
        threshold: threshold,
        maxNodes: maxNodes,
        maxDepth: maxDepth,
        blackPolicy: blackPolicy,
        onPath: onPath,
        pathTransitions: pathTransitions,
        telemetry: telemetry,
      );

      switch (status) {
        case _IdaStatus.found:
          final steps = buildStepsFromTransitions(
            pathTransitions,
            heuristicFn: endgameHeuristic,
          );
          return buildSolvedResult(telemetry, steps);
        case _IdaStatus.nodeCap:
          return buildNodeCapResult(telemetry);
        case _IdaStatus.pruned:
          if (!nextThreshold.isFinite) {
            return buildFailedResult(
              telemetry,
              message:
                  'IDA* exhausted all reachable states without finding checkmate.',
            );
          }
          threshold = nextThreshold;
      }
    }

    return buildFailedResult(
      telemetry,
      message: 'IDA* exceeded max depth ($maxDepth) without finding checkmate.',
    );
  }

  (_IdaStatus, double) _search({
    required BoardState current,
    required double g,
    required double h,
    required double threshold,
    required int maxNodes,
    required int maxDepth,
    required BlackPolicy blackPolicy,
    required Set<BoardState> onPath,
    required List<SuccessorTransition> pathTransitions,
    required SearchTelemetry telemetry,
  }) {
    final f = g + h;
    if (f > threshold) {
      return (_IdaStatus.pruned, f);
    }

    if (telemetry.expandedNodes >= maxNodes) {
      return (_IdaStatus.nodeCap, double.infinity);
    }

    telemetry.recordExpansion(
      current,
      frontierSize: pathTransitions.length + 1,
      g: g,
      h: h,
      f: f,
    );
    telemetry.updateMaxFrontier(pathTransitions.length + 1);

    if (MovesEngine.isCheckmate(current)) {
      return (_IdaStatus.found, threshold);
    }

    if (g >= maxDepth) {
      return (_IdaStatus.pruned, double.infinity);
    }

    var nextThreshold = double.infinity;
    final successors = MovesEngine.getSuccessors(
      current,
      blackPolicy: blackPolicy,
    );

    final candidates =
        <(SuccessorTransition edge, double nextG, double nextH, int index)>[];

    for (var i = 0; i < successors.length; i++) {
      final transition = successors[i];
      final nextG = g + transition.stepCost;

      if (transition.isCheckmate) {
        telemetry.recordGeneration();
        if (nextG <= threshold) {
          pathTransitions.add(transition);
          telemetry.updateMaxFrontier(pathTransitions.length + 1);
          return (_IdaStatus.found, threshold);
        }
        nextThreshold = math.min(nextThreshold, nextG);
        continue;
      }

      if (onPath.contains(transition.nextState)) continue;

      final nextH = endgameHeuristic(transition.nextState);
      candidates.add((transition, nextG, nextH, i));
    }

    // Light heuristic ordering: explore lower-h children first within the bound.
    candidates.sort((a, b) {
      final byH = a.$3.compareTo(b.$3);
      if (byH != 0) return byH;
      return a.$4.compareTo(b.$4);
    });

    for (final (transition, nextG, nextH, _) in candidates) {
      final nextF = nextG + nextH;
      telemetry.recordGeneration();

      if (nextF > threshold) {
        nextThreshold = math.min(nextThreshold, nextF);
        continue;
      }

      final next = transition.nextState;
      onPath.add(next);
      pathTransitions.add(transition);
      telemetry.updateMaxFrontier(pathTransitions.length + 1);

      final (childStatus, childMin) = _search(
        current: next,
        g: nextG,
        h: nextH,
        threshold: threshold,
        maxNodes: maxNodes,
        maxDepth: maxDepth,
        blackPolicy: blackPolicy,
        onPath: onPath,
        pathTransitions: pathTransitions,
        telemetry: telemetry,
      );

      if (childStatus == _IdaStatus.found ||
          childStatus == _IdaStatus.nodeCap) {
        return (childStatus, childMin);
      }

      if (childMin < nextThreshold) {
        nextThreshold = childMin;
      }

      pathTransitions.removeLast();
      onPath.remove(next);
    }

    return (_IdaStatus.pruned, nextThreshold);
  }
}
