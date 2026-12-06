// docs/API.md sözleşmesinin TypeScript karşılığı.
// Olasılıklar 0–1 aralığındadır; bilinmeyen değerler null gelir. Arayüz her alanı
// isteğe bağlı/boş olabilir varsayar ve eksik alanlarda boş durum gösterir.

export type Outcome = "home" | "draw" | "away";
export type AnalysisMode = "early" | "closing";
export type Probs3 = { home: number | null; draw: number | null; away: number | null };
export type Interval = [number | null, number | null];

// ---------- §1 meta ----------
export interface DataSourceInfo {
  code: string;
  name: string;
  url?: string | null;
  status: string; // active | suspended | blocked | not_configured | ...
  status_detail?: string | null;
  attribution?: string | null;
  license_note?: string | null;
  last_checked_at?: string | null;
}

export interface Meta {
  app: string;
  version: string;
  data_mode: "live" | "snapshot";
  generated_at: string | null;
  data_cutoff: string | null;
  models_trained_at: string | null;
  sources?: DataSourceInfo[] | null;
  disclaimer?: string | null;
  snapshot_stats?: Record<string, number> | null;
}

// ---------- §2 ligler ----------
export interface League {
  code: string;
  name: string;
  country: string;
  tier: number | null;
  kind: string; // main | extra
  n_matches: number;
  first_season: string | null;
  last_season: string | null;
  has_stats: boolean;
  has_xg: boolean;
  has_closing_odds: boolean;
  n_upcoming: number;
}

// ---------- §3 takımlar ----------
export interface Team {
  id: number;
  name: string;
  n_matches: number;
  last_match_date: string | null;
  elo: number | null;
  n_upcoming: number;
}

// ---------- §4 maçlar ----------
export interface MatchScore {
  home: number | null;
  away: number | null;
  ht_home?: number | null;
  ht_away?: number | null;
}

export interface MatchTeamRef {
  id: number;
  name: string;
}

export interface Match {
  id: number;
  league_code: string;
  league_name: string;
  country: string;
  season: string;
  date: string;
  kickoff_utc: string | null;
  home: MatchTeamRef;
  away: MatchTeamRef;
  status: string; // scheduled | played | ...
  score: MatchScore | null;
  has_odds: boolean;
  // true: analiz üretilebilir; false: üretilemez (ör. örneklem dışı tahmini yok); null: bilinmiyor
  has_analysis: boolean | null;
  // Başlama saati geçmiş ama sonucu henüz yüklenmemiş maç
  result_pending?: boolean | null;
}

export type MatchStatusFilter = "upcoming" | "played";

// ---------- §5 analiz ----------
export interface Markets {
  over_1_5?: number | null;
  over_2_5?: number | null;
  over_3_5?: number | null;
  btts_yes?: number | null;
}

export interface ScoreProb {
  score: string;
  home?: number;
  away?: number;
  p: number;
}

export interface ComponentResult {
  key: string;
  label: string;
  probs: Probs3 | null;
  extra?: Record<string, number | string | null> | null;
}

export interface StackingWeight {
  component: string;
  label: string;
  weight: number | null;
  coef?: number | null;
}

export interface StackingInfo {
  method?: string | null;
  trained_on?: string | null;
  n_train?: number | null;
  weights?: StackingWeight[] | null;
  weights_note?: string | null;
  over25_weights?: StackingWeight[] | null;
  btts_weights?: StackingWeight[] | null;
  C?: number | null;
  temperature?: number | null;
  mode?: string | null; // "canlı" | "örneklem dışı (walk-forward)"
}

export interface Uncertainty {
  level: string | null; // düşük | orta | yüksek
  entropy?: number | null;
  component_spread?: number | null;
  intervals?: Partial<Record<Outcome | "over_2_5" | "btts_yes", Interval>> | null;
  interval_note?: string | null;
  notes?: string[] | null;
}

export type XgKind = "gercek" | "sut_tabanli" | "yok" | string;

export interface StatWindow {
  window: string;
  label: string;
  n: number | null;
  w?: number | null;
  d?: number | null;
  l?: number | null;
  points_avg?: number | null;
  gf_avg?: number | null;
  ga_avg?: number | null;
  xg_for_avg?: number | null;
  xg_against_avg?: number | null;
  xg_kind?: XgKind | null;
  xg_n_real?: number | null;
  shots_avg?: number | null;
  sot_avg?: number | null;
}

export interface TeamStats {
  name: string;
  elo?: number | null;
  elo_rank_in_league?: number | null;
  rest_days?: number | null;
  matches_last_14d?: number | null;
  matches_last_30d?: number | null;
  windows?: StatWindow[] | null;
  form_string?: string | null;
  trend?: { points_5_vs_20?: number | null; label?: string | null } | null;
  n_teams_in_league?: number | null;
  n_matches_total?: number | null;
  density_note?: string | null;
}

export interface H2H {
  n: number;
  home_wins?: number | null;
  draws?: number | null;
  away_wins?: number | null;
  goals_avg?: number | null;
  matches?: { date: string; home: string; away: string; score: string }[] | null;
}

export interface StyleItem {
  key: string;
  label: string;
  value: number | null;
  note?: string | null;
}

export interface FeatureItem {
  key: string;
  label: string;
  value: number | string | null;
}

export interface UnavailableItem {
  key: string;
  label: string;
  reason: string;
}

export interface ModelA {
  probs: Probs3;
  markets?: Markets | null;
  expected_goals?: { home: number | null; away: number | null } | null;
  top_scores?: ScoreProb[] | null;
  score_matrix?: (number | null)[][] | null;
  score_matrix_note?: string | null;
  components?: ComponentResult[] | null;
  stacking?: StackingInfo | null;
  uncertainty?: Uncertainty | null;
  team_stats?: { home?: TeamStats | null; away?: TeamStats | null } | null;
  h2h?: H2H | null;
  style_matchup?: StyleItem[] | null;
  features_used?: FeatureItem[] | null;
  unavailable?: UnavailableItem[] | null;
}

export interface SourceWeight {
  key: string;
  label: string;
  probs: Probs3 | null;
  // Havuz eşdeğeri pay (öğrenilmiş katsayılardan); örüntü kaynağında null — onun yerine gamma
  weight: number | null;
  raw_weight?: number | null;
  used?: boolean | null;
  n_active?: number | null;
  // Yalnızca örüntü kaynağı: öğrenilmiş katsayı, beklenen sapma ve Model B olasılıklarına gerçek etkisi
  gamma?: number | null;
  deviation?: Partial<Probs3> | null;
  effect?: Probs3 | null;
  max_abs_effect?: number | null;
  note?: string | null;
}

export interface CombinerInfo {
  method?: string | null;
  submodel?: string | null; // tam | benzer maçlar olmadan | ...
  trained_on?: string | null;
  n_train?: number | null;
  trained_at?: string | null;
  basis?: string | null; // canlı | walk-forward
  coverage?: string | null; // "dogrulanmamis": bu lig/mod geriye dönük testte yok
  note?: string | null;
}

export interface ValidationMarket {
  market: string;
  label: string;
  period?: string | null;
  n?: number | null;
  text: string;
}

export interface ModelBValidation {
  evaluated: boolean;
  reason?: string | null;
  league_kind?: string | null;
  period?: string | null;
  markets?: ValidationMarket[] | null;
  ablation_note?: string | null;
  scope_note?: string | null;
}

export interface HoldoutSummary {
  holdout_corrected?: boolean | null;
  n_holdout_tested?: number | null;
  n_holdout_p05?: number | null;
  expected_chance_holdout?: number | null;
  n_holdout_bh?: number | null;
  min_holdout_q?: number | null;
  holdout_same_direction?: number | null;
  holdout_median_p?: number | null;
}

export interface PatternsMeta {
  n_listed_total?: number | null;
  n_applies?: number | null;
  n_applies_validated?: number | null;
  n_shown?: number | null;
  truncated?: boolean | null;
  max_items?: number | null;
  discovery_period?: [string, string] | null;
  holdout_period?: [string, string] | null;
  holdout?: HoldoutSummary | null;
}

export interface OddsTriple {
  home: number | null;
  draw: number | null;
  away: number | null;
}

export interface BookmakerQuote {
  code: string;
  name: string;
  phase: string; // early | closing | collected
  captured_at: string | null;
  odds: OddsTriple | null;
  overround: number | null;
  fair: Probs3 | null;
}

export interface MarketInfo {
  phase?: string | null;
  consensus?: {
    bookmaker?: string | null;
    bookmaker_name?: string | null;
    method?: string | null;
    method_label?: string | null;
    overround?: number | null;
    probs?: Probs3 | null;
    odds?: OddsTriple | null;
    selection_note?: string | null;
  } | null;
  methods?: { method: string; label: string; probs: Probs3 | null }[] | null;
  bookmakers?: BookmakerQuote[] | null;
  ou25?: {
    odds?: { over: number | null; under: number | null } | null;
    probs?: { over: number | null; under: number | null } | null;
    bookmaker?: string | null;
    bookmaker_name?: string | null;
    method?: string | null;
    phase?: string | null;
    note?: string | null;
  } | null;
  profile?: { key: string; label: string; value: number | string | boolean | null }[] | null;
  // Tek tek şirket sayısı ve toplu kaynak (AVG/MAX) sayısı
  n_bookmakers?: number | null;
  n_aggregate_sources?: number | null;
  // Yalnızca kapanış modunda ve veri varsa dolu; yoksa null
  early_consensus?: { probs?: Probs3 | null; bookmaker?: string | null; method?: string | null } | null;
  movement?: {
    bookmaker?: string | null;
    probs_change?: Probs3 | null;
    magnitude?: number | null;
    sharp?: boolean | null;
  } | null;
}

export interface OddsPoint {
  label: string;
  phase: string;
  captured_at: string | null;
  home: number | null;
  draw: number | null;
  away: number | null;
}

export interface OddsSeries {
  bookmaker: string;
  name: string;
  points: OddsPoint[];
}

export interface OddsHistory {
  note?: string | null;
  series?: OddsSeries[] | null;
}

export interface SimilarMatch {
  id: number;
  date: string;
  league_code: string;
  season?: string | null;
  home: string;
  away: string;
  odds: OddsTriple | null;
  closing_odds: OddsTriple | null;
  score: string | null;
  result: "H" | "D" | "A" | string | null;
  distance: number | null;
  fair?: Probs3 | null;
  weight?: number | null;
}

export interface SimilarInfo {
  n_candidates?: number | null;
  k?: number | null;
  metric?: string | null;
  metric_label?: string | null;
  kernel?: string | null;
  alpha?: number | null;
  features?: string[] | null;
  index_cutoff?: string | null;
  effective_n?: number | null;
  mean_distance?: number | null;
  outcome_dist?: Probs3 | null;
  outcome_ci?: Partial<Record<Outcome, Interval>> | null;
  implied_dist?: Probs3 | null;
  smoothed?: Probs3 | null;
  smoothed_ci?: Partial<Record<Outcome, Interval>> | null;
  deviation_test?: {
    chi2?: number | null;
    df?: number | null;
    p_value?: number | null;
    significant?: boolean | null;
    text?: string | null;
  } | null;
  over25_rate?: number | null;
  over25_smoothed?: number | null;
  btts_rate?: number | null;
  btts_smoothed?: number | null;
  score_dist?: { score: string; p: number }[] | null;
  matches?: SimilarMatch[] | null;
}

export interface ClusterInfo {
  id: number | string;
  label: string;
  n?: number | null;
  outcome_dist?: Probs3 | null;
  outcome_ci?: Partial<Record<Outcome, Interval>> | null;
  implied_dist?: Probs3 | null;
  chi2?: number | null;
  p_value?: number | null;
  over25_rate?: number | null;
  over25_implied?: number | null;
  fit_end?: string | null;
  note?: string | null;
}

export type PatternStatus = "dogrulandi" | "dogrulanamadi" | "yetersiz_ornek" | "anlamsiz" | string;

export interface Pattern {
  key: string;
  description: string;
  outcome: string; // H | D | A | O25 ...
  outcome_label?: string | null;
  summary?: string | null;
  n_discovery?: number | null;
  observed_rate?: number | null;
  expected_rate?: number | null;
  effect?: number | null;
  p_value?: number | null;
  q_value?: number | null;
  p_bonferroni?: number | null;
  holdout?: {
    n?: number | null;
    effect?: number | null;
    p_value?: number | null;
    q_value?: number | null; // holdout aşamasında BH düzeltmeli q (eski dosyalarda yok)
    observed_rate?: number | null;
    expected_rate?: number | null;
  } | null;
  status: PatternStatus;
  status_label?: string | null;
  // false: durum, holdout'ta çoklu test düzeltmesi olmadan üretilmiş eski ölçütle belirlendi
  holdout_corrected?: boolean | null;
  applies?: boolean | null;
  used_in_model_b?: boolean | null;
  discovery_period?: [string, string] | null;
  holdout_period?: [string, string] | null;
}

export interface ModelB {
  probs: Probs3;
  markets?: Markets | null;
  expected_goals?: { home: number | null; away: number | null } | null;
  top_scores?: ScoreProb[] | null;
  score_matrix?: (number | null)[][] | null;
  score_matrix_note?: string | null;
  ipf_residual?: number | null;
  sources?: SourceWeight[] | null;
  combiner?: CombinerInfo | null;
  validation?: ModelBValidation | null;
  market?: MarketInfo | null;
  odds_history?: OddsHistory | null;
  similar?: SimilarInfo | null;
  cluster?: ClusterInfo | null;
  patterns?: Pattern[] | null;
  patterns_meta?: PatternsMeta | null;
  markets_note?: string | null;
  uncertainty_note?: string | null;
  explanation?: string[] | null;
}

export interface Comparison {
  diff: Probs3 | null;
  markets_diff?: Markets | null;
  max_abs_diff?: number | null;
  agreement: string | null; // yüksek | orta | düşük
  summary?: string | null;
}

export interface DataQualityItem {
  key: string;
  label: string;
  status: "ok" | "kismi" | "yok" | string;
  detail?: string | null;
}

export interface MatchDataQuality {
  score: number | null;
  level: string | null; // iyi | orta | zayıf
  items?: DataQualityItem[] | null;
  score_note?: string | null;
}

export interface Analysis {
  match: Match;
  generated_at?: string | null;
  data_cutoff?: string | null;
  analysis_mode: AnalysisMode | string;
  mode_note?: string | null;
  // live_model: gelecek maç, canlı modeller; walk_forward_oos: oynanmış maç, maçtan önce eğitilmiş modellerin çıktısı
  analysis_basis?: "live_model" | "walk_forward_oos" | string | null;
  model_a: ModelA;
  model_b: ModelB | null;
  model_b_unavailable_reason?: string | null;
  comparison?: Comparison | null;
  data_quality?: MatchDataQuality | null;
  disclaimer?: string | null;
}

// ---------- §6 geriye dönük test ----------
export type ModelKey = "A" | "B" | "MARKET" | string;

export interface MetricRow {
  model: ModelKey;
  label: string;
  n?: number | null;
  brier?: number | null;
  logloss?: number | null;
  rps?: number | null;
  accuracy?: number | null;
  ece?: number | null;
}

export interface ComparisonTest {
  a: ModelKey;
  b: ModelKey;
  metric: string;
  diff: number | null;
  ci: Interval | null;
  p_value: number | null;
  p_holm?: number | null; // aile içi Holm düzeltmeli p
  verdict: string | null;
  verdict_uncorrected?: string | null; // Holm düzeltmesi kararı değiştirdiyse eski karar
}

export interface BacktestResult {
  mode: AnalysisMode | string;
  mode_label?: string | null;
  market: string; // 1X2 | OU25 | BTTS
  period?: string | null;
  n?: number | null;
  models: MetricRow[];
  comparisons?: ComparisonTest[] | null;
  note?: string | null;
}

export interface CalibrationBin {
  lo: number;
  hi: number;
  n: number;
  mean_pred: number | null;
  obs: number | null;
  ci?: Interval | null;
}

export interface CalibrationCurve {
  mode: string;
  model: ModelKey;
  market: string;
  outcome: string;
  bins: CalibrationBin[];
}

export type MetricSet = Partial<Record<"logloss" | "brier" | "rps" | "accuracy" | "ece", number | null>>;

export interface BreakdownRow {
  league_code?: string;
  season?: string;
  mode: string;
  n?: number | null;
  A?: MetricSet | null;
  B?: MetricSet | null;
  MARKET?: MetricSet | null;
}

export interface AblationRow {
  mode: string;
  variant: string;
  label: string;
  n?: number | null;
  logloss: number | null;
  diff_vs_B: number | null;
  ci?: Interval | null;
  p_value?: number | null;
  p_holm?: number | null;
  verdict?: string | null;
  verdict_uncorrected?: string | null;
}

export interface CombinerWeightsRow {
  mode: string;
  season: string;
  fold?: number;
  n_train?: number | null;
  weights: Record<string, number | null>;
  pattern_gamma?: number | null;
}

export interface BacktestSummary {
  run_id?: number | null;
  created_at?: string | null;
  status?: string | null;
  config?: {
    test_seasons?: string[] | Record<string, string[]> | null;
    leagues?: string[] | null;
    modes?: string[] | null;
    first_eval_fold?: Record<string, number> | null;
  } | null;
  results?: BacktestResult[] | null;
  calibration?: CalibrationCurve[] | null;
  by_league?: BreakdownRow[] | null;
  by_season?: BreakdownRow[] | null;
  ablation?: AblationRow[] | null;
  combiner_weights?: CombinerWeightsRow[] | null;
  goal_markets?: GoalMarketsMode[] | null;
  conclusion?: string[] | null;
}

// Alt/Üst 1.5–3.5 ve kesin skor değerlendirmesi (IPF'li skor matrisleri; piyasa referansı yok)
export type GoalModelKey = "A" | "B" | "DC" | "TABAN";

export interface GoalMetricRow {
  model: GoalModelKey | string;
  label: string;
  n?: number | null;
  logloss?: number | null;
  brier?: number | null; // yalnızca Ü1.5/Ü3.5
  accuracy?: number | null; // yalnızca Ü1.5/Ü3.5
  ece?: number | null; // yalnızca Ü1.5/Ü3.5
  top1_accuracy?: number | null; // yalnızca kesin skor
  top3_hit?: number | null;
  mean_p_actual?: number | null;
  mean_top1_p?: number | null;
  top1_ece?: number | null; // eşit doluluklu 10 kova
  top1_gap?: { diff: number | null; ci: Interval | null; p_value: number | null } | null; // ort. olasılık − tutma
}

export interface GoalCell {
  score: string;
  mean_pred: number | null;
  obs: number | null;
  diff: number | null; // tahmin − gözlenen
  ci: Interval | null;
  p_value?: number | null;
}

export interface GoalComparison {
  a: string;
  b: string;
  metric: string;
  diff: number | null;
  ci: Interval | null;
  p_value: number | null;
  p_holm?: number | null;
  verdict?: string | null;
}

export interface GoalMarket {
  market: "OU15" | "OU35" | "SCORE" | string;
  label: string;
  models: GoalMetricRow[];
  comparisons: GoalComparison[];
  calibration?: Partial<Record<string, CalibrationBin[]>> | null;
  calibration_note?: string | null;
  base_rate?: number | null;
  n_clipped?: number | null;
  cells?: Partial<Record<string, GoalCell[]>> | null; // yalnızca kesin skor (A, B)
  cells_note?: string | null;
}

export interface GoalMarketsMode {
  mode: string;
  mode_label?: string | null;
  period?: string | null;
  n?: number | null;
  markets: GoalMarket[];
  note?: string | null;
}

// ---------- §7 araştırma ----------
export interface ResearchTable {
  columns: { key: string; label: string }[];
  rows: Record<string, unknown>[];
}

export interface ResearchChartPoint {
  x: number | string;
  y: number | null;
  lo?: number | null;
  hi?: number | null;
  n?: number | null;
}

export interface ResearchChart {
  type: string; // calibration | bar | line | ...
  x_label?: string | null;
  y_label?: string | null;
  series: { name: string; points: ResearchChartPoint[] }[];
}

export interface ResearchTest {
  name: string;
  statistic?: number | null;
  p_value?: number | null;
  q_value?: number | null;
  df?: number | null;
  note?: string | null;
}

export interface ResearchAnalysis {
  code: string;
  title: string;
  question?: string | null;
  method?: string | null;
  table?: ResearchTable | null;
  chart?: ResearchChart | null;
  tests?: ResearchTest[] | null;
  finding?: string | null;
  available?: boolean | null;
}

export interface NullCheck {
  kind: string; // resample | shuffle
  label: string;
  is_strict_null: boolean;
  n_tests?: number | null;
  n_significant_discovery?: number | null;
  n_significant_bonferroni?: number | null;
  n_validated?: number | null;
  n_significant_non_probability?: number | null;
  n_validated_non_probability?: number | null;
  validated_examples?: Partial<Pattern>[] | null;
}

export interface MarketFoldRow {
  fold: number;
  season: string;
  bookmaker: string;
  bookmaker_name?: string | null;
  method: string;
  method_label?: string | null;
  n_history?: number | null;
  default?: boolean | null;
}

export interface ResearchSummary {
  run_id?: number | null;
  created_at?: string | null;
  mode?: string | null;
  mode_label?: string | null;
  periods?: {
    discovery?: [string, string] | null;
    holdout?: [string, string] | null;
    analysis?: [string, string] | null;
  } | null;
  market_selection?: {
    phase?: string | null;
    bookmaker?: string | null;
    bookmaker_name?: string | null;
    method?: string | null;
    method_label?: string | null;
    criterion?: string | null;
    n?: number | null;
  } | null;
  market_by_fold?: MarketFoldRow[] | null;
  margin_methods?: { method: string; label: string; logloss: number | null; n?: number | null; chosen?: boolean | null }[] | null;
  analyses?: ResearchAnalysis[] | null;
  multiple_testing?: ({
    n_candidates?: number | null;
    n_tests?: number | null;
    method?: string | null;
    alpha?: number | null;
    min_n?: number | null;
    n_insufficient?: number | null;
    n_significant_discovery?: number | null;
    n_significant_bonferroni?: number | null;
    n_significant_holm?: number | null;
    n_validated?: number | null;
    n_failed_validation?: number | null;
    expected_false_discoveries?: number | null;
    by_outcome?: Record<string, { tested?: number | null; significant?: number | null; validated?: number | null }> | null;
  } & HoldoutSummary) | null;
  null_check?: NullCheck[] | null;
  notes?: string[] | null;
  patterns?: Pattern[] | null;
}

// ---------- §8 veri kalitesi ----------
export interface LeagueCoverage {
  code: string;
  name: string;
  seasons: number | null;
  matches: number | null;
  with_stats: number | null;
  with_xg: number | null;
  with_early_odds: number | null;
  with_closing_odds: number | null;
  bookmakers_avg: number | null;
  bookmakers_avg_phase?: string | null; // early | closing: bookmakers_avg hangi aşamadan
  bookmakers_avg_early?: number | null;
  bookmakers_avg_closing?: number | null;
}

export interface VariableAvailability {
  key: string;
  label: string;
  status: "ok" | "kismi" | "yok" | string;
  source?: string | null;
  detail?: string | null;
}

export interface IngestRun {
  source: string;
  started_at: string | null;
  finished_at?: string | null;
  status: string;
  stats?: Record<string, unknown> | null;
}

export interface DataQualityReport {
  leagues?: LeagueCoverage[] | null;
  variables?: VariableAvailability[] | null;
  sources?: DataSourceInfo[] | null;
  ingest_runs?: IngestRun[] | null;
}
