# دليل التشريح الكودي للمناقشة — Code-Level Walkthrough Guide (`flutter_app/lib/`)

> **كل مقتطف كود في هذا الدليل منسوخ حرفياً (Verbatim) من ملفات `.dart` الفعلية داخل `flutter_app/lib/`** — هدفه أن يفهم كل عضو في الفريق **إزاي الكود بيمشي سطر بسطر فعلياً** بحيث لو المعيد أو الدكتورة فتحوا أي ملف وشاوروا على أي سطر، ترد بثقة ومن جوه الكود.

---

## القسم ١: رحلة ضغطة الزرار جوه الكود (End-to-End Code Execution Flow)

### أ) رحلة زر **"شغّل المحلل الذكي / Run AI Solver"**
من لحظة لمس الزرار لحد ما القطع تنزلق على الرقعة:

1. **`features/solver/widgets/algorithm_selector_panel.dart`** — `AlgorithmSelectorPanel.build()`:
   - الزرار `NeonButton(key: ValueKey('run_solver_btn'))` مربوط بـ `onPressed: solverNotifier.runSelectedAlgorithm` (مفعّل فقط لو `boardValid && !benchmark.isRunning`).
2. **`core/providers/solver_provider.dart`** — `SolverNotifier.runSelectedAlgorithm()`:
   - يقرأ `boardSetupProvider` و`appSettingsProvider`، ويتأكد من `boardState.validation.isValid`.
   - يصفّر التشغيل السابق (`ref.read(playbackProvider.notifier).reset()`) ويغيّر الحالة إلى `isSolving: true` (فيظهر رادار `AiScanningOverlay` فوق الرقعة).
   - يستدعي `await AiEngineRunner.solveInBackground(algorithmId: algoId, start: startBoard, maxNodes: ..., maxDepth: ..., blackPolicy: ...)`.
3. **`ai_engine/isolate_runner.dart`** — `AiEngineRunner.solveInBackground()`:
   - يطلق `Isolate.run(() => _solveSync(...))` على خيط منفصل (أو `Future.microtask` على الويب) حتى لا تتجمد الواجهة.
4. **`ai_engine/algorithm_registry.dart`** — `AlgorithmRegistry.byId(algorithmId)`:
   - يبحث ديناميكياً في `registeredAlgorithms` عن الكائن المطابق للـ `id` (مثلاً `AStarAlgorithm()`).
5. **`ai_engine/algorithms/<algo>_algorithm.dart`** — `algorithm.solve(start, ...)`:
   - يتحقق من قانونية `start` عبر `validateStart(start, telemetry)`.
   - يدخل حلقة البحث، ويستدعي في كل توسعة `MovesEngine.getSuccessors(current, blackPolicy: blackPolicy)` التي تولّد نقلات الأبيض مع رد الملك الأسود الحتمي وتقصّ المآزق.
   - عند إيجاد الكش مات يبني لقطات المسار عبر `reconstructPath(...)` أو `buildStepsFromTransitions(...)` ويُرجع `SearchResult` مع مقاييس `SearchTelemetry`.
6. **العودة إلى `solver_provider.dart`**:
   - يتحقق من **حارس النتائج القديمة (Stale Guard)**: `if (ref.read(boardSetupProvider).board.stateKey != startBoard.stateKey) return;` (لو المستخدم عدّل الرقعة أثناء البحث نتجاهل النتيجة القديمة).
   - لو `res.isSolved` يستدعي `ref.read(playbackProvider.notifier).loadSolution(startBoard, res.path)` ويحفظ `result: res` و`isSolving: false`.
7. **`core/providers/playback_provider.dart`** — `PlaybackNotifier`:
   - يخزّن `steps` ويحرك `currentFrameIndex` عند الضغط على `next()` أو `toggleAutoPlay()` (عبر `Timer.periodic`)، فيتغيّر `displayedBoard` و`activeStep`.
8. **`features/board_setup/widgets/chess_board_widget.dart`** — `InteractiveChessBoard`:
   - يراقب `playbackProvider`، يطابق كل قطعة بـ `slotId` ثابت، فتتحرك القطعة بسلاسة خلال `360ms` داخل `AnimatedPositioned` بينما يرسم `TacticalOverlayLayer` و`MoveArrowOverlay` السيطرة وسهم النقلة فوق الرقعة عبر `CustomPainter`!

### ب) رحلة زر **"قارن كل الخوارزميات / Compare All"**
1. **`algorithm_selector_panel.dart`** (أو **`benchmark_dashboard.dart`**) يستدعي `benchmarkNotifier.runCompareAll()`.
2. **`benchmark_provider.dart`** يستدعي `await AiEngineRunner.benchmarkAllInBackground(...)`.
3. **`isolate_runner.dart`** داخل `Isolate.run` يشغّل `_benchmarkSync` الذي يلف بـ `for (final algoId in targetIds)` على **كل الـ 7 خوارزميات** في `AlgorithmRegistry.all` على نفس الـ `startBoard`، ويحسب الفائزين الثلاثة (`shortestPathId`, `fastestId`, `fewestNodesId`) داخل `BenchmarkSuiteResult`.
4. **`benchmark_dashboard.dart`** يعرض البطاقات الفائزة والملخص والجدول والـ `BenchmarkBarChart`؛ وعند النقر على أي صف محلول يستدعي `notifier.inspectResult(algoId)` → `solverProvider.loadExternalResult(res, startBoard)` → `playbackProvider.loadSolution(...)` فتظهر نقلات تلك الخوارزمية فوراً على الرقعة!

---

## القسم ٢: التشريح الكودي العميق لمحرك الذكاء الاصطناعي (`lib/ai_engine/`)

---

### ٢.١ ملفات النواة (`Core Engine Files`)

#### ١. `lib/ai_engine/search_models.dart`
**أ) الترتيب القياسي للقطع (`_canonicalize`) والمفتاح الفريد (`stateKey` و`_cachedHashCode`):**
```dart
  BoardState({
    required List<Piece> pieces,
    this.boardSize = 6,
    this.endgameMode = EndgameMode.krk,
    this.turn = Actor.white,
  }) : pieces = _canonicalize(pieces) {
    final buffer = StringBuffer()
      ..write(boardSize)
      ..write(':')
      ..write(turn.index);
    for (final p in this.pieces) {
      buffer
        ..write('|')
        ..write(p.type.index)
        ..write('@')
        ..write(p.row)
        ..write(',')
        ..write(p.col);
    }
    stateKey = buffer.toString();
    _cachedHashCode = Object.hash(boardSize, turn, stateKey);
  }
```
```dart
  static List<Piece> _canonicalize(List<Piece> raw) {
    final copy = List<Piece>.of(raw)
      ..sort((a, b) {
        final byType = a.type.index.compareTo(b.type.index);
        if (byType != 0) return byType;
        final byRow = a.row.compareTo(b.row);
        if (byRow != 0) return byRow;
        return a.col.compareTo(b.col);
      });
    return List<Piece>.unmodifiable(copy);
  }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - بمجرد إنشاء أي `BoardState`، دالة `_canonicalize` بتعمل نسخة من `pieces` وترتّبها حتمياً حسب نوع القطعة ثم الصف ثم العمود، وتحولها لـ `unmodifiable`.
   - بعدها الـ constructor يجمع كل القطع في نص موحّد `stateKey` (زي `6:0|0@4,1|2@5,3|4@2,4`) ويحسب `_cachedHashCode` مرة واحدة فقط لتسريع المقارنات في `Set` و`Map`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - في نهاية رُخّين `KRRK` لو تبادل الرُخّان مواقعهما، فالرقعة متطابقة تماماً؛ بدون `_canonicalize` كان `visited` هيعتبرهم حالتين مختلفتين ويضاعف شجرة البحث، و`_cachedHashCode` يمنع إعادة حساب الهاش آلاف المرات أثناء البحث.

**ب) رتل الأولوية الثنائي (`MinHeap<T>`):**
```dart
  void add(T value) {
    _items.add(value);
    _siftUp(_items.length - 1);
  }

  T removeFirst() {
    if (_items.isEmpty) {
      throw StateError('Cannot removeFirst() from an empty MinHeap.');
    }
    final top = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      _siftDown(0);
    }
    return top;
  }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - `add`: يضيف العنصر في آخر الـ `List` ويصعده للأعلى عبر `_siftUp` طالما هو أصغر من أبيه حسب `_compare` (بتعقيد `O(log n)`).
   - `removeFirst`: يأخذ أصغر عنصر في الجذر `_items.first`، يضع آخر عنصر مكانه، ويهبط به عبر `_siftDown` لاستعادة خاصية الـ Heap في `O(log n)`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - لأن Dart القياسية لا تحتوي على `PriorityQueue` مدمجة بدون حزمة خارجية، فكتبنا `MinHeap<T>` بـ Pure Dart صفر اعتماديات لتخدم `A*` و`Greedy` بأداء `O(log n)`.

---

#### ٢. `lib/ai_engine/moves_engine.dart`
**أ) حساب مربعات السيطرة وأشعة X-ray (`getPieceAttackedSquares`):**
```dart
    for (final (dr, dc) in rays) {
      var nr = piece.row + dr;
      var nc = piece.col + dc;
      while (nr >= 0 && nr < n && nc >= 0 && nc < n) {
        attacked.add(GridPos(nr, nc));
        final occupant = state.pieceAt(nr, nc);
        if (occupant != null) {
          if (occupant.type.isWhite) {
            // Friendly piece is protected (added above) and stops the ray.
            break;
          }
          if (!ignoreBlackKing) {
            // Literal check visibility stops at the Black King.
            break;
          }
        }
        nr += dr;
        nc += dc;
      }
    }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - يمشي الشعاع خطوة بخطوة `(dr, dc)` داخل حدود `0..n-1` ويضيف كل مربع إلى `attacked` **قبل** فحص ما إذا كان مشغولاً.
   - لو وجد قطعة بيضاء صديقة (`occupant.type.isWhite`) يتوقف بـ `break` (بعد أن أضاف مربعها كـ **قطعة محمية** لا يستطيع الملك الأسود أكلها).
   - لو وجد الملك الأسود: يتوقف لو `ignoreBlackKing == false`، لكن لو `ignoreBlackKing == true` **يكمل الشعاع خلف الملك الأسود**!
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - عند فحص مخارج هروب الملك الأسود في `getBlackKingMoves` نمرّر `ignoreBlackKing: true`؛ وإلا فالملك الأسود سيحجب شعاع الرُخ/الوزير عن المربع الذي خلفه مباشرةً ويهرب للخلف على نفس خط الكش وهو أمر غير قانوني!

**ب) السياسة الحتمية للملك الأسود (`chooseBlackKingMove`):**
```dart
    // 1) Always capture undefended material first (highest value piece).
    final captures =
        moves.where((m) => m.capturedPiece != null).toList(growable: false);
    if (captures.isNotEmpty) {
      captures.sort((a, b) {
        final pa = _capturePriority[a.capturedPiece] ?? 0;
        final pb = _capturePriority[b.capturedPiece] ?? 0;
        if (pa != pb) return pb.compareTo(pa);
        return a.to
            .squareIndex(boardSize: state.boardSize)
            .compareTo(b.to.squareIndex(boardSize: state.boardSize));
      });
      return captures.first;
    }

    final n = state.boardSize;
    final center = (n - 1) / 2.0;

    if (policy == BlackPolicy.centerSeeking) {
      // Exact match to `krk_6_6.html`: minimize squared Euclidean center dist.
      final sorted = List<ChessMove>.of(moves)
        ..sort((a, b) {
          final da = (a.to.row - center) * (a.to.row - center) +
              (a.to.col - center) * (a.to.col - center);
          final db = (b.to.row - center) * (b.to.row - center) +
              (b.to.col - center) * (b.to.col - center);
          final byDist = da.compareTo(db);
          if (byDist != 0) return byDist;
          return a.to
              .squareIndex(boardSize: n)
              .compareTo(b.to.squareIndex(boardSize: n));
        });
      return sorted.first;
    }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - القاعدة الأولى دائماً: لو فيه قطعة بيضاء غير محمية يقدر ياكلها، يرتّب الأكلات بالأولوية (`WQ=3 > WR=2 > WB=1`) ثم بـ `squareIndex` لضمان الحتمية ويختار الأولى.
   - لو مفيش أكل: في وضع `centerSeeking` يرتب النقلات حسب أقصر مسافة إقليدية مربعة عن مركز الرقعة `(2.5, 2.5)`؛ أما في وضع `evasive` (تكملة الدالة) فيحسب `scoreMove` الذي يعظّم عدد مخارج الهروب المستقبلية والبعد عن الحواف.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - كسر التعادل بـ `squareIndex` يضمن أن رد الأسود **حتمي 100% (Deterministic)**، فيحوّل الشطرنج إلى مشكلة بحث أحادي الوكيل قابلة للمقارنة العادلة بين كل الخوارزميات السبع.

**ج) توليد الحواف وقصّ المآزق (`getSuccessors`):**
```dart
    for (final whiteMove in getWhiteMoves(state)) {
      final midState = applyMove(state, whiteMove);

      if (isCheckmate(midState)) {
        transitions.add(
          SuccessorTransition(
            whiteMove: whiteMove,
            midState: midState,
            blackMove: null,
            nextState: midState,
            stepCost: 1.0,
            whiteTacticalTag: TacticalTag.deliverCheckmate,
            blackTacticalTag: null,
          ),
        );
        continue;
      }

      if (pruneDeadEnds && isStalemate(midState)) {
        continue;
      }

      final blackMove = chooseBlackKingMove(midState, policy: blackPolicy);
      if (blackMove == null) {
        if (pruneDeadEnds) continue;
        ...
      }

      final nextState = applyMove(midState, blackMove);
      if (pruneDeadEnds && !hasSufficientMatingMaterial(nextState)) {
        // White left a critical piece undefended and lost mating material.
        continue;
      }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - يجرب كل نقلة بيضاء قانونية ويطبقها للحصول على `midState`.
   - لو `midState` كش مات: يضيف `SuccessorTransition` بـ `blackMove: null` ووسم `deliverCheckmate` (وهذا ما يجعل خاصية `transition.isCheckmate` تعيد `true` بـ `O(1)`).
   - لو `midState` تعادل `isStalemate`: يقصّها بـ `continue`.
   - وإلا يجيب رد الأسود `blackMove` ويطبقه لـ `nextState`؛ ولو أكل الأسود قطعة مهمة وأصبحت القطع غير كافية للمات (`!hasSufficientMatingMaterial`) يقصّها فوراً!
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - قصّ حالات الـ Stalemate والتضحية القاتلة داخل `getSuccessors` يوفر على **كل الخوارزميات السبع** استكشاف آلاف الفروع الميتة التي يستحيل الفوز منها.

---

#### ٣. `lib/ai_engine/heuristics.dart`
```dart
int edgeDistance(GridPos pos, int boardSize) => [
      pos.row,
      boardSize - 1 - pos.row,
      pos.col,
      boardSize - 1 - pos.col,
    ].reduce(math.min);

double endgameHeuristic(BoardState state) {
  if (MovesEngine.isCheckmate(state)) return 0.0;

  final attackers = state.whiteAttackers;
  final isSingleMajor = attackers.length == 1 &&
      (attackers.first.type == PieceType.wr ||
          attackers.first.type == PieceType.wq);

  if (!isSingleMajor) return 1.0;

  final bk = state.blackKing.pos;
  final wk = state.whiteKing.pos;
  final dEdge = edgeDistance(bk, state.boardSize);
  final dKings = wk.chebyshevDistanceTo(bk);
  final kingBound = dKings >= 3 ? ((dKings - 1) / 2).ceil() : 1;

  return math.max(1, math.max(dEdge + 1, kingBound)).toDouble();
}
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - لو الحالة كش مات ترجع `0.0` فوراً.
   - لو النهاية ليست قطعة ثقيلة واحدة (`KRK`/`KQK`) — مثل `KRRK` أو `KRBK` — ترجع `1.0` لأن الكش مات في وسط الرقعة ممكن في نقلة واحدة.
   - في `KRK`/`KQK` تحسب بُعد الملك الأسود عن أقرب حافة (`dEdge`) والمسافة بين الملكين (`dKings`) ثم تأخذ الأكبر بين `1` و`dEdge + 1` و`ceil((dKings - 1) / 2)`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - كل حد من الثلاثة هو حدّ أدنى فيزيائي لا يمكن كسره (الملك الأسود لا يُمات بـ `KRK`/`KQK` إلا على الحافة وبمسافة ملكين `<= 2`)، لذا الدالة **Admissible 100%** ولا تُفقد `A*` أو `IDA*` الأمثلية أبداً.

---

#### ٤. `lib/ai_engine/base_algorithm.dart`
**أ) تسجيل التوسيع وضغط الأثر (`SearchTelemetry.recordExpansion`):**
```dart
  void recordExpansion(
    BoardState state, {
    required int frontierSize,
    double g = 0.0,
    double h = 0.0,
    double? f,
  }) {
    expandedNodes++;
    updateMaxFrontier(frontierSize);

    if (expandedNodes <= 15 || expandedNodes % _traceStride == 0) {
      final bk = state.blackKingOrNull?.pos ?? const GridPos(0, 0);
      _trace.add(
        SearchTracePoint(
          iteration: _trace.length + 1,
          expandedNodes: expandedNodes,
          frontierSize: frontierSize,
          g: g,
          h: h,
          f: f ?? (g + h),
          focusSquare: bk,
        ),
      );
      if (_trace.length > maxTraceSamples) {
        final compacted = <SearchTracePoint>[];
        for (var i = 0; i < _trace.length; i += 2) {
          compacted.add(_trace[i]);
        }
        _trace = compacted;
        _traceStride *= 2;
      }
    }
  }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - يرفع `expandedNodes` ويحدّث ذروة الذاكرة `maxFrontierSize`.
   - يلتقط عينة `SearchTracePoint`؛ ولو تجاوز عدد العينات `maxTraceSamples` (`60`) يحذف نصف العينات ويضاعف `_traceStride *= 2`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - لو البحث فتح 50,000 عقدة، تخزين 50,000 نقطة trace كان هيستهلك رام ويبطّئ نقل النتيجة من الـ Isolate؛ الضغط الديناميكي يبقيها `<= 60` نقطة بأداء ثابت!

**ب) إعادة بناء المسار (`reconstructPath` و`buildStepsFromTransitions`):**
```dart
  List<MoveStep> reconstructPath({
    required BoardState goalState,
    required Map<BoardState, (BoardState, SuccessorTransition)> cameFrom,
    HeuristicFn heuristicFn = endgameHeuristic,
  }) {
    final reversed = <SuccessorTransition>[];
    var cursor = goalState;
    while (cameFrom.containsKey(cursor)) {
      final (parent, transition) = cameFrom[cursor]!;
      reversed.add(transition);
      cursor = parent;
    }
    return buildStepsFromTransitions(
      reversed.reversed.toList(growable: false),
      heuristicFn: heuristicFn,
    );
  }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - تبدأ من `goalState` وتمشي للخلف عبر `cameFrom` تجمع الحواف في `reversed`، ثم تعكسها وتمررها لـ `buildStepsFromTransitions`.
   - دالة `buildStepsFromTransitions` تفكّ كل `SuccessorTransition` إلى لقطة `MoveStep` للأبيض (من `t.midState`) ولقطة `MoveStep` للأسود (لو `t.blackMove != null`) مع حساب `g/h/f` والوسوم ومربعات الهجوم.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - الخوارزميات التي تحتفظ بـ `cameFrom` (`BFS`, `DFS`, `Greedy`, `A*`) تستدعي `reconstructPath`، بينما الخوارزميات ذات المكدس الخطي (`IDS`, `IDA*`, `Hill Climbing`) تستدعي `buildStepsFromTransitions(pathTransitions)` مباشرة دون الحاجة لخريطة آباء تستهلك ذاكرة!

---

#### ٥. `lib/ai_engine/algorithm_registry.dart`
```dart
abstract final class AlgorithmRegistry {
  /// Master list of active algorithms in academic order. Add new instances here!
  static const List<SearchAlgorithm> registeredAlgorithms = <SearchAlgorithm>[
    BfsAlgorithm(),
    DfsAlgorithm(),
    IdsAlgorithm(),
    GreedyAlgorithm(),
    AStarAlgorithm(),
    IdaStarAlgorithm(),
    HillClimbingAlgorithm(),
  ];
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - قائمة `const` واحدة هي المصدر الوحيد لكل الخوارزميات؛ الواجهة والـ Benchmark و`Isolate` كلهم يقرؤون منها عبر `AlgorithmRegistry.all` و`byId(id)` و`activeCategories`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - تطبيق عملي لمبدأ **Open/Closed Principle (Plug-and-Play)**: نضيف أي خوارزمية جديدة بملف جديد + سطر واحد هنا بدون لمس سطر واحد في الـ UI.

---

#### ٦. `lib/ai_engine/isolate_runner.dart`
```dart
const bool _isWeb = identical(0, 0.0);
...
  static Future<SearchResult> solveInBackground({
    required String algorithmId,
    required BoardState start,
    int maxNodes = 50000,
    int maxDepth = 40,
    BlackPolicy blackPolicy = BlackPolicy.centerSeeking,
  }) {
    if (_isWeb) {
      return Future<SearchResult>.microtask(
        () => _solveSync(
          algorithmId: algorithmId,
          start: start,
          maxNodes: maxNodes,
          maxDepth: maxDepth,
          blackPolicy: blackPolicy,
        ),
      );
    }

    return Isolate.run(
      () => _solveSync(
        algorithmId: algorithmId,
        start: start,
        maxNodes: maxNodes,
        maxDepth: maxDepth,
        blackPolicy: blackPolicy,
      ),
    );
  }
```
1. **إزاي الكود ده بيمشي خطوة بخطوة:**
   - `_isWeb` حيلة ذكية في Dart (في JavaScript فقط يتساوى `0` مع `0.0` تماماً بـ `identical`).
   - على الموبايل والديسكتوب يشغّل `_solveSync` داخل `Isolate.run` (خيط منفصل تماماً عن UI Thread)، وعلى الويب يستخدم `Future.microtask` لأن المتصفح لا يدعم `dart:isolate`.
2. **لو المعيد شاور على السطر ده وقال "ليه عاملينه كده؟" — الرد السريع:**
   - تشغيل البحث والـ Benchmark داخل `Isolate.run` يمنع تجمّد أنيميشن الرادار وواجهة Flutter تماماً حتى لو توسعت الخوارزمية لـ 50,000 عقدة، و`_isWeb` يضمن عدم انهيار الكود لو شُغّل على Chrome.

---

### ٢.٢ تشريح كود الخوارزميات السبع (`lib/ai_engine/algorithms/*.dart`)

---

#### ١. `bfs_algorithm.dart` — `BfsAlgorithm`
```dart
    final queue = Queue<(BoardState, int)>()..addLast((start, 0));
    final visited = <BoardState>{start};
    final cameFrom = <BoardState, (BoardState, SuccessorTransition)>{};

    while (queue.isNotEmpty) {
      if (telemetry.expandedNodes >= maxNodes) {
        return buildNodeCapResult(telemetry);
      }

      // Pop the oldest state (FIFO) and record telemetry.
      final (current, depth) = queue.removeFirst();
      telemetry.recordExpansion(
        current,
        frontierSize: queue.length,
        g: depth.toDouble(),
        h: endgameHeuristic(current),
      );

      if (MovesEngine.isCheckmate(current)) {
        final steps = reconstructPath(goalState: current, cameFrom: cameFrom);
        return buildSolvedResult(telemetry, steps);
      }

      if (depth >= maxDepth) continue;

      for (final edge in MovesEngine.getSuccessors(current, blackPolicy: blackPolicy)) {
        final next = edge.nextState;

        // Early goal check: stop immediately when a White move delivers mate.
        if (MovesEngine.isCheckmate(next)) {
          cameFrom[next] = (current, edge);
          telemetry.recordGeneration();
          final steps = reconstructPath(goalState: next, cameFrom: cameFrom);
          return buildSolvedResult(telemetry, steps);
        }

        if (visited.add(next)) {
          cameFrom[next] = (current, edge);
          queue.addLast((next, depth + 1));
          telemetry.recordGeneration();
        }
      }
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** `Queue<(BoardState, int)>` (FIFO) يخزن كل حالة مع عمقها `depth`، ومعها `visited` و`cameFrom`.
  - **حركة الحلقة:** تسحب أقدم حالة بـ `queue.removeFirst()` (مستوى بمستوى)، تسجل التوسعة، وتجلب الأبناء من `MovesEngine.getSuccessors`.
  - **توقيت فحص الكش مات:** تفحص مبكراً **عند التوليد** (`if (MovesEngine.isCheckmate(next))`) — وهذا يحفظ الأمثلية 100% لأن `BFS` تستكشف الأعماق تصاعدياً وكل خطوة تكلفتها `1.0`.
  - **منع الدورات والذاكرة:** `visited.add(next)` تمنع تكرار أي حالة عالمياً، وتُسجَّل الذاكرة بـ `frontierSize: queue.length` (نمو أسّي `O(b^d)`).
- **الفرق الجوهري في الكود عن `IDS`:** `BFS` تخزن كل المستوى الحالي في `Queue` + `visited` عالمية (`O(b^d)` ذاكرة)، بينما `IDS` تكرر DFS بحد عمق ولا تخزن سوى الفرع الحالي (`O(b · d)` ذاكرة).

---

#### ٢. `dfs_algorithm.dart` — `DfsAlgorithm`
```dart
    // Cap DFS branching depth to avoid ultra-long non-progressing detours.
    final depthCap = maxDepth > 16 ? 16 : maxDepth;
    final stack = <(BoardState, int)>[(start, 0)];
    final visited = <BoardState>{start};
    final cameFrom = <BoardState, (BoardState, SuccessorTransition)>{};

    while (stack.isNotEmpty) {
      if (telemetry.expandedNodes >= maxNodes) {
        return buildNodeCapResult(telemetry);
      }

      // Pop the most recently pushed state (LIFO).
      final (current, depth) = stack.removeLast();
      telemetry.recordExpansion(
        current,
        frontierSize: stack.length,
        g: depth.toDouble(),
        h: endgameHeuristic(current),
      );

      if (MovesEngine.isCheckmate(current)) { ... }
      if (depth >= depthCap) continue;

      final successors = MovesEngine.getSuccessors(current, blackPolicy: blackPolicy);

      // Push in reverse order so the first generated move is popped next.
      for (var i = successors.length - 1; i >= 0; i--) {
        final edge = successors[i];
        final next = edge.nextState;

        if (MovesEngine.isCheckmate(next)) {
          cameFrom[next] = (current, edge);
          telemetry.recordGeneration();
          final steps = reconstructPath(goalState: next, cameFrom: cameFrom);
          return buildSolvedResult(telemetry, steps);
        }

        if (visited.add(next)) {
          cameFrom[next] = (current, edge);
          stack.add((next, depth + 1));
          telemetry.recordGeneration();
        }
      }
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** مكدس `List<(BoardState, int)>` (LIFO) + سقف عمق `depthCap` لا يتجاوز `16` حتى لا تغرق `DFS` في تجوال عبثي طويل.
  - **حركة الحلقة:** تسحب آخر حالة دخلت بـ `stack.removeLast()`، وتدفع الأبناء بالعكس (`i = successors.length - 1` إلى `0`) ليُفحص أول ابن مولّد أولاً.
  - **توقيت فحص الكش مات:** مبكراً **عند التوليد** (`if (MovesEngine.isCheckmate(next))`) لأنها لا تضمن الأمثلية أصلاً فتتوقف عند أول مات تصادفه.
  - **منع الدورات والذاكرة:** `visited.add(next)` تمنع الدورات، وتُسجَّل الذاكرة عبر `frontierSize: stack.length` (`O(b · m)`).
- **الفرق الجوهري في الكود عن `Hill Climbing`:** `DFS` تحتفظ بمكدس `stack` للرجوع للخلف (Backtracking) عند الوصول لنهاية مسدودة، بينما `Hill Climbing` لا تخزن إلا الحالة الحالية (`frontierSize = 1`) ولا تتراجع أبداً.

---

#### ٣. `ids_algorithm.dart` — `IdsAlgorithm`
```dart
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
          final steps = buildStepsFromTransitions(pathTransitions, heuristicFn: endgameHeuristic);
          return buildSolvedResult(telemetry, steps);
        case _DlsOutcome.nodeCap:
          return buildNodeCapResult(telemetry);
        case _DlsOutcome.exhausted:
          return buildFailedResult(telemetry, message: 'IDS explored all reachable states without finding checkmate.');
        case _DlsOutcome.cutoff:
          break;
      }
    }
```
وداخل `_depthLimitedSearch`:
```dart
    for (final transition in successors) {
      if (transition.isCheckmate) {
        telemetry.recordGeneration();
        pathTransitions.add(transition);
        telemetry.updateMaxFrontier(pathTransitions.length + 1);
        return _DlsOutcome.found;
      }

      final next = transition.nextState;
      if (onPath.contains(next)) continue;

      telemetry.recordGeneration();
      if (depth + 1 >= limit) {
        anyCutoff = true;
        continue;
      }

      onPath.add(next);
      pathTransitions.add(transition);
      telemetry.updateMaxFrontier(pathTransitions.length + 1);

      final childOutcome = _depthLimitedSearch(...);
      if (childOutcome == _DlsOutcome.found || childOutcome == _DlsOutcome.nodeCap) {
        return childOutcome;
      }
      if (childOutcome == _DlsOutcome.cutoff) anyCutoff = true;

      pathTransitions.removeLast();
      onPath.remove(next);
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** لا يوجد طابور ولا `visited` عالمية؛ فقط مجموعة `onPath` ومكدس حواف `pathTransitions` للفرع النشط فقط.
  - **حركة الحلقة:** الحلقة الخارجية ترفع `limit` من `1` إلى `maxDepth`؛ وفي كل دورة تتعمق `_depthLimitedSearch` حتى `limit`، وعند الرجوع تحذف الابن (`pathTransitions.removeLast()` و`onPath.remove(next)`).
  - **توقيت فحص الكش مات:** عند التوليد داخل `depth < limit` عبر `if (transition.isCheckmate)`، ولا تتعمّق في الأوراق غير المات عند `depth + 1 >= limit` بل تسجّل `anyCutoff = true` فقط — وهو أمثل 100% لأن كل الحدود الأصغر خلت من المات.
  - **منع الدورات والذاكرة:** `onPath` تمنع الدورات على الفرع الحالي دون حجب مسارات أقصر، و`updateMaxFrontier(pathTransitions.length + 1)` تسجل الذاكرة الخطية `O(b · d)`.
- **الفرق الجوهري في الكود عن `BFS`:** `IDS` تستبدل `Queue` الأُسّي بحلقة `limit = 1..maxDepth` + مكدس خطي `pathTransitions`، فتحقق نفس أقصر مسار بذاكرة خطية!

---

#### ٤. `greedy_algorithm.dart` — `GreedyAlgorithm`
```dart
    final openHeap = MinHeap<_GreedyNode>((a, b) {
      final byH = a.h.compareTo(b.h);
      if (byH != 0) return byH;
      return a.order.compareTo(b.order);
    });

    var sequence = 0;
    final h0 = endgameHeuristic(start);
    openHeap.add(_GreedyNode(state: start, g: 0.0, h: h0, order: sequence++));

    final visited = <BoardState>{start};
    final cameFrom = <BoardState, (BoardState, SuccessorTransition)>{};

    while (openHeap.isNotEmpty) {
      if (telemetry.expandedNodes >= maxNodes) return buildNodeCapResult(telemetry);

      final currentNode = openHeap.removeFirst();
      final current = currentNode.state;

      telemetry.recordExpansion(
        current,
        frontierSize: openHeap.length,
        g: currentNode.g,
        h: currentNode.h,
        f: currentNode.h,
      );

      if (MovesEngine.isCheckmate(current)) { ... }
      if (currentNode.g >= maxDepth) continue;

      for (final edge in MovesEngine.getSuccessors(current, blackPolicy: blackPolicy)) {
        final next = edge.nextState;

        if (edge.isCheckmate || MovesEngine.isCheckmate(next)) {
          cameFrom[next] = (current, edge);
          telemetry.recordGeneration();
          final steps = reconstructPath(goalState: next, cameFrom: cameFrom);
          return buildSolvedResult(telemetry, steps);
        }

        if (visited.add(next)) {
          cameFrom[next] = (current, edge);
          final nextH = endgameHeuristic(next);
          openHeap.add(_GreedyNode(state: next, g: currentNode.g + edge.stepCost, h: nextH, order: sequence++));
          telemetry.recordGeneration();
        }
      }
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** `MinHeap<_GreedyNode>` مرتب **بـ `a.h.compareTo(b.h)` فقط** ثم بـ `order` للحتمية، مع `visited` و`cameFrom`.
  - **حركة الحلقة:** تسحب دائماً العقدة ذات أقل `h(n)` متجاهلةً `g(n)` تماماً (نمرر `f: currentNode.h` للقياس).
  - **توقيت فحص الكش مات:** عند التوليد (`edge.isCheckmate || MovesEngine.isCheckmate(next)`) وعند السحب، لأنها لا تضمن الأمثلية أصلاً.
  - **منع الدورات والذاكرة:** `visited.add(next)` تمنع التكرار، و`frontierSize: openHeap.length` يقيس حجم الـ Heap.
- **الفرق الجوهري في الكود عن `A*`:** المقارن في `Greedy` يقارن `a.h.compareTo(b.h)` فقط ويستخدم `visited` بسيطة، بينما `A*` تقارن `a.f.compareTo(b.f)` (`g + h`) وتستخدم `bestG` وتفحص الهدف عند السحب!

---

#### ٥. `astar_algorithm.dart` — `AStarAlgorithm`
```dart
    final openHeap = MinHeap<_AStarNode>((a, b) {
      final byF = a.f.compareTo(b.f);
      if (byF != 0) return byF;
      final byH = a.h.compareTo(b.h);
      if (byH != 0) return byH;
      return a.order.compareTo(b.order);
    });

    var sequence = 0;
    final h0 = endgameHeuristic(start);
    openHeap.add(_AStarNode(state: start, g: 0.0, h: h0, order: sequence++));

    final bestG = <BoardState, double>{start: 0.0};
    final cameFrom = <BoardState, (BoardState, SuccessorTransition)>{};

    while (openHeap.isNotEmpty) {
      if (telemetry.expandedNodes >= maxNodes) return buildNodeCapResult(telemetry);

      final currentNode = openHeap.removeFirst();
      final current = currentNode.state;

      // Skip outdated duplicate heap entries superseded by a cheaper path.
      if (currentNode.g > (bestG[current] ?? double.infinity)) continue;

      telemetry.recordExpansion(current, frontierSize: openHeap.length, g: currentNode.g, h: currentNode.h, f: currentNode.f);

      // Goal test on pop guarantees optimality when h(n) is admissible.
      if (MovesEngine.isCheckmate(current)) {
        final steps = reconstructPath(goalState: current, cameFrom: cameFrom);
        return buildSolvedResult(telemetry, steps);
      }

      if (currentNode.g >= maxDepth) continue;

      for (final edge in MovesEngine.getSuccessors(current, blackPolicy: blackPolicy)) {
        final next = edge.nextState;
        final newG = currentNode.g + edge.stepCost;

        if (newG < (bestG[next] ?? double.infinity)) {
          bestG[next] = newG;
          cameFrom[next] = (current, edge);
          final nextH = MovesEngine.isCheckmate(next) ? 0.0 : endgameHeuristic(next);
          openHeap.add(_AStarNode(state: next, g: newG, h: nextH, order: sequence++));
          telemetry.recordGeneration();
        }
      }
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** `MinHeap<_AStarNode>` يرتب بـ `f = g + h` ثم `h` الأصغر ثم `order`، مع خريطة `bestG` لأقل تكلفة معروفة لكل حالة.
  - **حركة الحلقة:** تسحب أقل `f`؛ لو `currentNode.g > bestG[current]` تتجاهلها لأنها نسخة قديمة فُضِّل عليها مسار أرخص؛ ثم تولّد الأبناء وتدفع فقط من حقق `newG < bestG[next]`.
  - **توقيت فحص الكش مات:** **عند السحب (`removeFirst`) وليس عند التوليد!** لأن الهدف قد يُدفع أولاً بمسار أغلى، لكن عند سحبه من قمة الـ Heap ومع `h` مقبولة يُضمن أنه أقصر مسار مطلقاً.
  - **منع الدورات والذاكرة:** `newG < bestG[next]` تمنع الدورات (لأن العودة لنفس الحالة تعطي `newG > bestG`)، وتُقاس الذاكرة بـ `frontierSize: openHeap.length`.
- **الفرق الجوهري في الكود عن `IDA*`:** `A*` تحتفظ بكل الحالات المفتوحة في `openHeap` و`bestG` (`O(b^d)` ذاكرة)، بينما `IDA*` تستغني عن الـ Heap و`bestG` وتستخدم DFS عودي بعتبة `f <= threshold` (`O(b · d)` ذاكرة).

---

#### ٦. `ida_star_algorithm.dart` — `IdaStarAlgorithm`
```dart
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
        ...
      );

      switch (status) {
        case _IdaStatus.found:
          final steps = buildStepsFromTransitions(pathTransitions, heuristicFn: endgameHeuristic);
          return buildSolvedResult(telemetry, steps);
        case _IdaStatus.nodeCap:
          return buildNodeCapResult(telemetry);
        case _IdaStatus.pruned:
          if (!nextThreshold.isFinite) {
            return buildFailedResult(telemetry, message: 'IDA* exhausted all reachable states without finding checkmate.');
          }
          threshold = nextThreshold;
      }
    }
```
وداخل `_search`:
```dart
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
      ... // push to onPath & pathTransitions, recurse, then pop
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** عتبة عددية `threshold` تبدأ بـ `endgameHeuristic(start)` + مجموعة فرع `onPath` ومكدس `pathTransitions`.
  - **حركة الحلقة:** ترتب `_search` الأبناء بخفة حسب `nextH` (للوصول للأقرب أولاً). أي ابن يتجاوز `nextF > threshold` لا يُوسَّع بل يحدّث `nextThreshold = math.min(nextThreshold, nextF)` لتصبح عتبة الدورة التالية.
  - **توقيت فحص الكش مات:** عند `transition.isCheckmate` **بشرط** `nextG <= threshold`! لو كانت `nextG > threshold` لا تقبلها في هذه الدورة بل تحدّث `nextThreshold` حتى تحافظ على الأمثلية المطلقة.
  - **منع الدورات والذاكرة:** `onPath` تمنع الدورات محلياً وتُفرَّغ عند التراجع، و`updateMaxFrontier(pathTransitions.length + 1)` تحفظ ذاكرة خطية `O(b · d)`.
- **الفرق الجوهري في الكود عن `IDS`:** `IDS` تقصّ حسب العمق `depth + 1 >= limit` فقط (بلا heuristic)، بينما `IDA*` تقصّ حسب التكلفة المقدّرة `nextG + nextH > threshold` فتتخلص من معظم الفروع السيئة!

---

#### ٧. `hill_climbing_algorithm.dart` — `HillClimbingAlgorithm`
```dart
    final rng = math.Random(7);
    telemetry.updateMaxFrontier(1);

    for (var restart = 0; restart < _maxRestarts; restart++) {
      var current = start;
      var currentH = endgameHeuristic(current);
      final visited = <BoardState>{start};
      final pathTransitions = <SuccessorTransition>[];

      for (var step = 0; step < maxDepth; step++) {
        if (telemetry.expandedNodes >= maxNodes) return buildNodeCapResult(telemetry);

        telemetry.recordExpansion(current, frontierSize: 1, g: step.toDouble(), h: currentH, f: currentH);
        ...
        final successors = MovesEngine.getSuccessors(current, blackPolicy: blackPolicy);
        telemetry.recordGeneration(successors.length);

        for (final transition in successors) {
          if (transition.isCheckmate) {
            pathTransitions.add(transition);
            final steps = buildStepsFromTransitions(pathTransitions, heuristicFn: endgameHeuristic);
            return buildSolvedResult(telemetry, steps);
          }
        }

        var minH = double.infinity;
        final bestNeighbors = <SuccessorTransition>[];
        for (final transition in successors) {
          final next = transition.nextState;
          if (visited.contains(next)) continue;

          final nextH = endgameHeuristic(next);
          if (nextH < minH) {
            minH = nextH;
            bestNeighbors..clear()..add(transition);
          } else if (nextH == minH) {
            bestNeighbors.add(transition);
          }
        }

        if (bestNeighbors.isEmpty || minH > currentH) break;

        final chosen = bestNeighbors[rng.nextInt(bestNeighbors.length)];
        pathTransitions.add(chosen);
        visited.add(chosen.nextState);
        current = chosen.nextState;
        currentH = minH;
      }
    }
```
- **شرح سير الكود سطر بسطر:**
  - **بنية البيانات:** متغير واحد للحالة الحالية `current` + بذرة حتمية `math.Random(7)` + حلقة حتى `_maxRestarts = 8` محاولات، و`visited` محلية لكل محاولة لمنع التذبذب (2-cycles).
  - **حركة الحلقة:** تجلب كل الجيران، تحسب أقل `nextH` بينهم وتجمع كل المتعادلين في `bestNeighbors`. لو كل الجيران أسوأ (`minH > currentH` — قاع محلي) تكسر المحاولة (`break`) وتبدأ محاولة جديدة من `start`.
  - **توقيت فحص الكش مات:** فوري عند رؤية أي جار يحقق `transition.isCheckmate` قبل تقييم `h`.
  - **منع الدورات والذاكرة:** `visited` لكل محاولة تمنع تكرار المربعين ذهاباً وإياباً، و`frontierSize: 1` دائماً تعكس الذاكرة الثابتة `O(1)`.
- **الفرق الجوهري في الكود عن `Greedy`:** `Greedy` تحتفظ بـ `MinHeap` لكل الحالات غير المستكشفة فترجع لبديل آخر لو تعثر فرع، بينما `Hill Climbing` ترمي كل الجيران غير المختارين وتعتمد فقط على `8` محاولات إعادة تشغيل عشوائية.

---

## القسم ٣: لمحة من جوه باقي كود التطبيق (UI, Providers & Core — Quick Inside-Look)

### ٣.١ البداية والربط (`main.dart` و`app.dart`)
- في `main.dart`: يستدعي `WidgetsFlutterBinding.ensureInitialized()` ثم `AppTheme.configureOfflineSafeFonts()` قبل تشغيل `runApp(const ProviderScope(child: ChessAiSolverApp()))`.
- في `app.dart`: `ChessAiSolverApp` هو `ConsumerWidget` يراقب اللغة عبر `appSettingsProvider.select((s) => s.language)`، فيحدّث `locale` و`theme: AppTheme.buildDarkTheme(language)` ويلف التطبيق كله بـ `Directionality(textDirection: language.textDirection, ...)` لقلب `AR` (RTL) ↔ `EN` (LTR) لحظياً.
- **لو اتسألت فيها:** `main.dart` يضمن عمل الخطوط Offline ويفتح `ProviderScope`، و`app.dart` يربط تغيير اللغة بـ `MaterialApp` و`Directionality` ديناميكياً.

### ٣.٢ إدارة الحالة (`lib/core/providers/`)
- التطبيق يستخدم 5 مزوّدات Riverpod (`NotifierProvider`) منفصلة المسؤولية:
  1. `appSettingsProvider`: يحفظ اللغة، الرؤية التكتيكية، `blackPolicy`، و`maxNodes`/`maxDepth` (ومعه `appStringsProvider` المشتق للترجمة).
  2. `boardSetupProvider`: يدير `KRK`/`KQK`/`KRRK`/`KRBK`/`CUSTOM`، وتبديل القطع عند السحب (`dragPieceTo`)، ويستدعي `_clearAnalysis()` لمسح أي نتيجة قديمة فور تعديل الرقعة.
  3. `solverProvider`: يشغّل البحث الخلفي ويحمي الواجهة من النتائج القديمة بمقارنة `stateKey`:
     ```dart
     final res = await AiEngineRunner.solveInBackground(
       algorithmId: algoId,
       start: startBoard,
       maxNodes: settings.maxNodes,
       maxDepth: settings.maxDepth,
       blackPolicy: settings.blackPolicy,
     );

     // Guard against stale async completion if user edited the board mid-solve.
     if (ref.read(boardSetupProvider).board.stateKey != startBoard.stateKey) {
       return;
     }
     ```
  4. `playbackProvider`: يدير `currentFrameIndex` والتشغيل التلقائي بـ `Timer.periodic(state.speed.stepDuration, ...)` مع 3 سرعات (`0.5× = 1600ms`, `1× = 850ms`, `2× = 420ms`) ويوقف الـ Timer في `ref.onDispose`.
  5. `benchmarkProvider`: يشغّل `benchmarkAllInBackground`، ودالة `inspectResult(algorithmId)` تمرّر نتيجة أي صف محلول مباشرةً إلى `solverProvider.loadExternalResult(...)` لإعادة تشغيله على الرقعة.
- **لو اتسألت فيها:** فصلنا الحالة لـ 5 Providers حتى لا يعيد تغيير إطار التشغيل بناء قائمة الخوارزميات، وأضفنا حارس `stateKey` لمنع عرض نتيجة بحث قديمة لو عدّل المستخدم الرقعة أثناء عمل الـ Isolate.

### ٣.٣ الرقعة التفاعلية والأنيميشن (`lib/features/board_setup/` & `playback/`)
- في `chess_board_widget.dart`:
  - الرقعة كلها مغلّفة بـ `Directionality(textDirection: TextDirection.ltr)` حتى لا تنعكس الأعمدة `a..f` في الوضع العربي.
  - كل قطعة تتحرك عبر `AnimatedPositioned(key: ValueKey(tracked.slotId), duration: Duration(milliseconds: 360), left: p.col * cellSize, top: p.row * cellSize)` مع تتبع ثابت `slotId` يمنع تداخل الرُخّين في `KRRK`.
  - التعديل يدعم طريقتين معاً: السحب والإفلات عبر `Draggable<int>` + `DragTarget<int>` (مع تبديل مكان القطعتين عند الإفلات فوق قطعة أخرى)، والنقر عبر `handleSquareTap`.
- في `tactical_overlay_layer.dart` و`move_arrow_overlay.dart`:
  - `TacticalOverlayLayer`: `CustomPainter` بـ `AnimationController` نابض يرسم تظليل سيطرة القطع، نقاط هروب الأسود الكهرمانية، وحلقة الكش/المات المرجانية.
  - `MoveArrowOverlay`: `CustomPainter` بمتحكّمين (`_dashController` و`_rippleController`) يرسم سهماً متقطعاً متحركاً وموجة دائرية عند المربع الهدف.
- **لو اتسألت فيها:** الرقعة مرسومة بـ `Stack` من 5 طبقات (المربعات ← الرؤية التكتيكية ← سهم النقلة ← القطع المنزلقة بـ `AnimatedPositioned` ← رادار التحميل) داخل `Directionality(ltr)`.

### ٣.٤ الشرح المتحرك للخوارزميات (`lib/features/explainer/`)
- في `algorithm_explainer_painter.dart`: `AlgorithmExplainerCanvas` يُشغّل `AnimationController(duration: Duration(milliseconds: 4200))..repeat()`، ويمرر `progress` (`0.0..1.0`) إلى `_ExplainerPainter` الذي يحتوي `switch (type)` على القيم الثماني لـ `ExplainerAnimationType` (من `_paintBfs` و`_paintDfs` و`_paintIds` بخط العمق المتدرج حتى `_paintIdaStar` و`_paintHillClimbing`).
- **لو اتسألت فيها:** كل خوارزمية تختار فقط قيمة `explainerAnimationType` في كلاسها، فتقرأها `AlgorithmExplainerCard` وتعرض الرسم المناسب تلقائياً بـ `CustomPainter` بدون فيديوهات أو GIFs.

### ٣.٥ المقارنة والقياس (`lib/features/benchmark/` & `telemetry/`)
- في `benchmark_dashboard.dart`: يقرأ `benchmarkProvider.suite` (الناتج ديناميكياً من `AlgorithmRegistry.all`)، ويعرض 3 بطاقات فائزين، والملخص التحليلي من `strings.buildBenchmarkTakeaway(suite)`، وجدول المقارنة التفاعلي الذي يستدعي `notifier.inspectResult(algoId)` عند الضغط على أي صف محلول، و`BenchmarkBarChart`.
- في `heuristic_inspector_card.dart`: يقرأ `displayedBoard` و`activeStep` ويستدعي `edgeDistance` و`endgameHeuristic` لحساب `g / h / f` وفجوة الملكين وشريط الاقتراب من الكش مات لحظياً مع كل نقلة.
- **لو اتسألت فيها:** لوحة Benchmark لا تعرف أسماء الخوارزميات مسبقاً؛ هي ترسم أي عدد من الصفوف يرجع من `AlgorithmRegistry.all` وتتيح معاينة أي مسار فائز على الرقعة بضغطة واحدة.

### ٣.٦ الثيم والترجمة والودجات والتجاوب (`core/theme/`, `core/l10n/`, `core/widgets/`, `workspace/`)
- **العمل 100% Offline (`app_theme.dart`):** دالة `configureOfflineSafeFonts()` تضبط `GoogleFonts.config.allowRuntimeFetching = false` وتوفر سلاسل بديلة (`Cairo`, `Plus Jakarta Sans`, `JetBrains Mono`) حتى لا يرمي التطبيق أي خطأ شبكة.
- **الترجمة والقصص التكتيكية (`app_localizations.dart`):** كلاس `AppStrings` يبدّل كل النصوص بين `ar`/`en`، ودالة `buildTacticalStory` تحوّل كل `TacticalTag` إلى شرح تكتيكي مقروء، و`buildBenchmarkTakeaway` تلخص نتائج الخوارزميات السبع (بما فيها تميز ذاكرة `IDA*`/`IDS` وتعثر `Hill Climbing` في القمم المحلية).
- **التجاوب (`workspace_screen.dart`):** يستخدم `LayoutBuilder` عند نقطة الفصل `constraints.maxWidth >= 960` ليعرض عمودين + لوحة المقارنة على الشاشات الكبيرة، و3 تبويبات (`الرقعة والحل` | `التحليل والشرح` | `المقارنة والأداء`) داخل `SafeArea` على الهواتف.
- **لو اتسألت فيها:** التطبيق مصمم Offline-First (`allowRuntimeFetching = false`)، ومتجاوب بـ `LayoutBuilder` عند `960px`، وبترجمة كاملة عبر `AppStrings` بدون أي حزم خارجية معقدة.
