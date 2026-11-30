///|
/// A concrete location in the original source text.
#derive(Eq, Debug)
pub struct Position {
  source_id : Int32
  offset : Int32
  line : Int32
  column : Int32
}

///|
#deprecated
#doc(hidden)
pub extend Position with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Position with Debug::{to_repr}

///|
/// Constructs a source position from byte offset, line, and column values.
pub fn Position::new(
  offset : Int32,
  line : Int32,
  column : Int32,
  source_id~ : Int32 = 0,
) -> Position {
  { source_id, offset, line, column, }
}

///|
/// A source range with start and end positions.
#derive(Eq, Debug)
pub struct Span {
  start : Position
  end : Position
}

///|
#deprecated
#doc(hidden)
pub extend Span with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Span with Debug::{to_repr}

///|
/// Constructs a source span from two positions.
pub fn Span::new(start : Position, end_ : Position) -> Span {
  { start, end: end_, }
}

///|
/// Severity used by parser and config diagnostics.
#derive(Eq, Debug)
pub enum DiagnosticSeverity {
  Error
  Warning
  Info
}

///|
#deprecated
#doc(hidden)
pub extend DiagnosticSeverity with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend DiagnosticSeverity with Debug::{to_repr}

///|
/// A diagnostic produced while parsing shell source or config directives.
#derive(Eq, Debug)
pub struct Diagnostic {
  span : Span
  severity : DiagnosticSeverity
  code : Int32?
  message : String
}

///|
#deprecated
#doc(hidden)
pub extend Diagnostic with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Diagnostic with Debug::{to_repr}

///|
/// Options that control sourced-file resolution and parser behavior.
#derive(Eq, Debug)
pub(all) struct ParseOptions {
  sourced : Bool
  allow_inline_external_sources : Bool
  external_sources : Bool
  follow_sources : Bool
  current_path : String?
  source_paths : Array[String]
  source_files : Array[(String, String)]
  failed_sources : Array[(String, String)]
  source_aliases : Array[(String, String)]
  allowed_files : Array[String]?
  initial_annotations : Array[Annotation]
  requests : Array[SourceRequest]
  sources : Array[SourceFile]
  parent : (Int32, Span)?
  source_depth : Int32
}

///|
#deprecated
#doc(hidden)
pub extend ParseOptions with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParseOptions with Debug::{to_repr}

///|
/// A parse result that preserves both the parsed script and any diagnostics.
#derive(Eq, Debug)
pub struct ParseReport {
  script : Script?
  diagnostics : Array[Diagnostic]
  requests : Array[SourceRequest]
  sources : Array[SourceFile]
}

///|
#deprecated
#doc(hidden)
pub extend ParseReport with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParseReport with Debug::{to_repr}

///|
/// The result of parsing config-style annotations from comments or rc files.
#derive(Eq, Debug)
pub struct ConfigParseReport {
  annotations : Array[Annotation]
  diagnostics : Array[Diagnostic]
}

///|
#deprecated
#doc(hidden)
pub extend ConfigParseReport with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ConfigParseReport with Debug::{to_repr}

///|
// CHECK THIS: THUNK

///|
/// Returns the default parser options.
pub fn ParseOptions::default() -> ParseOptions {
  {
    sourced: false,
    allow_inline_external_sources: false,
    external_sources: false,
    follow_sources: false,
    current_path: None,
    source_paths: [],
    source_files: [],
    failed_sources: [],
    source_aliases: [],
    allowed_files: None,
    initial_annotations: [],
    requests: [],
    sources: [],
    parent: None,
    source_depth: 0,
  }
}

///|
/// Constructs parser options explicitly.
pub fn ParseOptions::new(
  sourced : Bool,
  allow_inline_external_sources : Bool,
  external_sources : Bool,
  follow_sources : Bool,
  current_path : String?,
  source_paths : Array[String],
  source_files : Array[(String, String)],
) -> ParseOptions {
  {
    sourced,
    allow_inline_external_sources,
    external_sources,
    follow_sources,
    current_path,
    source_paths,
    source_files,
    failed_sources: [],
    source_aliases: [],
    allowed_files: None,
    initial_annotations: [],
    requests: [],
    sources: [],
    parent: None,
    source_depth: if sourced {
      1
    } else {
      0
    },
  }
}

///|
/// The root AST node for an entire shell input.
#derive(Eq, Debug)
pub struct Script {
  span : Span
  has_bom : Bool
  shebang : String?
  annotations : Array[Annotation]
  items : Array[ListItem]
}

///|
#deprecated
#doc(hidden)
pub extend Script with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Script with Debug::{to_repr}

///|
/// ShellCheck-style directives extracted from comments.
#derive(Eq, Debug)
pub enum Annotation {
  Disable(String)
  Enable(String)
  Shell(String)
  Source(String)
  SourcePath(String)
  ExternalSources(Bool)
  ExtendedAnalysis(Bool)
}

///|
#deprecated
#doc(hidden)
pub extend Annotation with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Annotation with Debug::{to_repr}

///|
/// One top-level list item together with its attached annotations.
#derive(Eq, Debug)
pub struct ListItem {
  span : Span
  annotations : Array[Annotation]
  and_or : AndOrList
  terminator : Terminator?
}

///|
#deprecated
#doc(hidden)
pub extend ListItem with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ListItem with Debug::{to_repr}

///|
/// Terminators that can follow a list item.
#derive(Eq, Debug)
pub enum Terminator {
  Sequential
  Background
}

///|
#deprecated
#doc(hidden)
pub extend Terminator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Terminator with Debug::{to_repr}

///|
/// A pipeline chain connected by `&&` and `||`.
#derive(Eq, Debug)
pub struct AndOrList {
  span : Span
  head : Pipeline
  tail : Array[(AndOrOperator, Pipeline)]
}

///|
#deprecated
#doc(hidden)
pub extend AndOrList with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend AndOrList with Debug::{to_repr}

///|
/// Logical operators that connect pipelines inside an and-or list.
#derive(Eq, Debug)
pub enum AndOrOperator {
  AndIf
  OrIf
}

///|
#deprecated
#doc(hidden)
pub extend AndOrOperator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend AndOrOperator with Debug::{to_repr}

///|
/// A pipeline together with the operators between its segments.
#derive(Eq, Debug)
pub struct Pipeline {
  span : Span
  segments : Array[PipelineSegment]
  operators : Array[PipeOperator]
}

///|
#deprecated
#doc(hidden)
pub extend Pipeline with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Pipeline with Debug::{to_repr}

///|
/// One stage in a pipeline, including any leading `!` negation.
#derive(Eq, Debug)
pub struct PipelineSegment {
  span : Span
  bangs : Int32
  command : Command
}

///|
#deprecated
#doc(hidden)
pub extend PipelineSegment with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend PipelineSegment with Debug::{to_repr}

///|
/// Pipe operators supported by the parser.
#derive(Eq, Debug)
pub enum PipeOperator {
  Pipe
  PipeAndStderr
}

///|
#deprecated
#doc(hidden)
pub extend PipeOperator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend PipeOperator with Debug::{to_repr}

///|
/// A parsed command together with its trailing redirections.
#derive(Eq, Debug)
pub struct Command {
  span : Span
  kind : CommandKind
  redirects : Array[Redirection]
}

///|
#deprecated
#doc(hidden)
pub extend Command with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Command with Debug::{to_repr}

///|
/// All command forms recognized by the parser.
#derive(Eq, Debug)
pub enum CommandKind {
  Simple(SimpleCommand)
  Source(SourceCommand)
  Time(TimeClause)
  Subshell(Script)
  BraceGroup(Script)
  If(IfClause)
  While(LoopClause)
  Until(LoopClause)
  ForIn(ForClause)
  ForArithmetic(ArithmeticForClause)
  Select(SelectClause)
  Case(CaseClause)
  Condition(ConditionCommand)
  Arithmetic(ArithmeticCommand)
  Function(FunctionDef)
  CoProc(CoProcClause)
  BatsTest(BatsTestClause)
}

///|
#deprecated
#doc(hidden)
pub extend CommandKind with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend CommandKind with Debug::{to_repr}

///|
/// A simple command consisting of assignments and ordinary words.
#derive(Eq, Debug)
pub struct SimpleCommand {
  assignments : Array[Assignment]
  words : Array[Word]
}

///|
#deprecated
#doc(hidden)
pub extend SimpleCommand with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend SimpleCommand with Debug::{to_repr}

///|
/// A parsed `.` or `source` command, optionally with resolved include data.
#derive(Eq, Debug)
pub struct SourceCommand {
  assignments : Array[Assignment]
  keyword : String
  options : Array[Word]
  path : Word
  args : Array[Word]
  resolved_path : String?
  included : Script?
}

///|
#deprecated
#doc(hidden)
pub extend SourceCommand with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend SourceCommand with Debug::{to_repr}

///|
/// A tokenized shell arithmetic expression.
#derive(Eq, Debug)
pub struct ArithmeticExpr {
  raw : String
  tokens : Array[ArithmeticToken]
}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticExpr with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticExpr with Debug::{to_repr}

///|
/// One token inside an arithmetic expression.
#derive(Eq, Debug)
pub enum ArithmeticToken {
  Literal(String)
  Operator(String)
  Variable(String, Array[ArrayIndex])
  Expansion(Word)
  Group(ArithmeticExpr)
}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticToken with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticToken with Debug::{to_repr}

///|
/// An array index as written in shell syntax.
#derive(Eq, Debug)
pub struct ArrayIndex {
  raw : String
  parts : Array[WordPart]
  arithmetic : ArithmeticExpr?
}

///|
#deprecated
#doc(hidden)
pub extend ArrayIndex with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArrayIndex with Debug::{to_repr}

///|
/// The `time` reserved word together with its flags and body.
#derive(Eq, Debug)
pub struct TimeClause {
  flags : Array[Word]
  body : Pipeline
}

///|
#deprecated
#doc(hidden)
pub extend TimeClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend TimeClause with Debug::{to_repr}

///|
/// A shell variable assignment.
#derive(Eq, Debug)
pub struct Assignment {
  span : Span
  name : String
  indexes : Array[ArrayIndex]
  append : Bool
  value : AssignmentValue
}

///|
#deprecated
#doc(hidden)
pub extend Assignment with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Assignment with Debug::{to_repr}

///|
/// Possible right-hand sides of an assignment.
#derive(Eq, Debug)
pub enum AssignmentValue {
  Empty
  Word(Word)
  ArrayLiteral(Array[ArrayElement])
}

///|
#deprecated
#doc(hidden)
pub extend AssignmentValue with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend AssignmentValue with Debug::{to_repr}

///|
/// One element in an array literal assignment.
#derive(Eq, Debug)
pub struct ArrayElement {
  indexes : Array[ArrayIndex]
  append : Bool
  value : AssignmentValue
}

///|
#deprecated
#doc(hidden)
pub extend ArrayElement with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArrayElement with Debug::{to_repr}

///|
/// A parsed `if` / `elif` / `else` clause.
#derive(Eq, Debug)
pub struct IfClause {
  arms : Array[IfArm]
  else_body : Script?
}

///|
#deprecated
#doc(hidden)
pub extend IfClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend IfClause with Debug::{to_repr}

///|
/// One conditional arm inside an `if` clause.
#derive(Eq, Debug)
pub struct IfArm {
  condition : Script
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend IfArm with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend IfArm with Debug::{to_repr}

///|
/// The shared representation of `while` and `until` loops.
#derive(Eq, Debug)
pub struct LoopClause {
  condition : Script
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend LoopClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend LoopClause with Debug::{to_repr}

///|
/// A `for name in ...` loop.
#derive(Eq, Debug)
pub struct ForClause {
  name : String
  values : Array[Word]
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend ForClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ForClause with Debug::{to_repr}

///|
/// A C-style arithmetic `for ((...))` loop.
#derive(Eq, Debug)
pub struct ArithmeticForClause {
  init : ArithmeticExpr
  condition : ArithmeticExpr
  step : ArithmeticExpr
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticForClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticForClause with Debug::{to_repr}

///|
/// A Bash `select` loop.
#derive(Eq, Debug)
pub struct SelectClause {
  name : String
  values : Array[Word]
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend SelectClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend SelectClause with Debug::{to_repr}

///|
/// A parsed `case` command.
#derive(Eq, Debug)
pub struct CaseClause {
  word : Word
  items : Array[CaseItem]
}

///|
#deprecated
#doc(hidden)
pub extend CaseClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend CaseClause with Debug::{to_repr}

///|
/// One pattern arm inside a `case` command.
#derive(Eq, Debug)
pub struct CaseItem {
  patterns : Array[Word]
  body : Script
  separator : CaseSeparator
}

///|
#deprecated
#doc(hidden)
pub extend CaseItem with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend CaseItem with Debug::{to_repr}

///|
/// The terminator used after a `case` arm body.
#derive(Eq, Debug)
pub enum CaseSeparator {
  Break
  FallThrough
  Continue
}

///|
#deprecated
#doc(hidden)
pub extend CaseSeparator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend CaseSeparator with Debug::{to_repr}

///|
/// The syntactic form of a condition command.
#derive(Eq, Debug)
pub enum ConditionKind {
  SingleBracket
  DoubleBracket
}

///|
#deprecated
#doc(hidden)
pub extend ConditionKind with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ConditionKind with Debug::{to_repr}

///|
/// A parsed `[` or `[[` condition command.
#derive(Eq, Debug)
pub struct ConditionCommand {
  kind : ConditionKind
  raw : String
  expr : ConditionExpr
}

///|
#deprecated
#doc(hidden)
pub extend ConditionCommand with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ConditionCommand with Debug::{to_repr}

///|
/// One logical operator inside a condition expression.
#derive(Eq, Debug)
pub struct ConditionLogicalOperator {
  text : String
  span : Span
}

///|
#deprecated
#doc(hidden)
pub extend ConditionLogicalOperator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ConditionLogicalOperator with Debug::{to_repr}

///|
/// The expression tree produced for a condition command.
#derive(Eq, Debug)
pub enum ConditionExpr {
  Empty
  Word(Word)
  Unary(String, Span, Word)
  Binary(String, Span, Word, Word)
  Group(ConditionExpr)
  Not(ConditionExpr)
  And(ConditionLogicalOperator, ConditionExpr, ConditionExpr)
  Or(ConditionLogicalOperator, ConditionExpr, ConditionExpr)
}

///|
#deprecated
#doc(hidden)
pub extend ConditionExpr with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ConditionExpr with Debug::{to_repr}

///|
/// A standalone arithmetic command such as `((expr))`.
#derive(Eq, Debug)
pub struct ArithmeticCommand {
  raw : String
  expr : ArithmeticExpr
}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticCommand with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ArithmeticCommand with Debug::{to_repr}

///|
/// A Bash `coproc` clause.
#derive(Eq, Debug)
pub struct CoProcClause {
  name : Word?
  body : Command
}

///|
#deprecated
#doc(hidden)
pub extend CoProcClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend CoProcClause with Debug::{to_repr}

///|
/// A Bats `@test` clause.
#derive(Eq, Debug)
pub struct BatsTestClause {
  name : String
  body : Script
}

///|
#deprecated
#doc(hidden)
pub extend BatsTestClause with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend BatsTestClause with Debug::{to_repr}

///|
/// A shell function definition.
#derive(Eq, Debug)
pub struct FunctionDef {
  name : String
  uses_keyword : Bool
  has_parentheses : Bool
  body : Command
}

///|
#deprecated
#doc(hidden)
pub extend FunctionDef with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend FunctionDef with Debug::{to_repr}

///|
/// A parsed IO redirection attached to a command.
#derive(Eq, Debug)
pub struct Redirection {
  span : Span
  source : RedirectionSource?
  op : RedirectionOperator
  target : RedirectionTarget
}

///|
#deprecated
#doc(hidden)
pub extend Redirection with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Redirection with Debug::{to_repr}

///|
/// The explicit source FD or pseudo-source of a redirection.
#derive(Eq, Debug)
pub enum RedirectionSource {
  Fd(Int32)
  Named(String)
  All
}

///|
#deprecated
#doc(hidden)
pub extend RedirectionSource with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend RedirectionSource with Debug::{to_repr}

///|
/// Redirection operators supported by the parser.
#derive(Eq, Debug)
pub enum RedirectionOperator {
  Read
  Write
  Append
  ReadWrite
  Clobber
  HereDoc
  HereDocStrip
  HereString
  DupInput
  DupOutput
}

///|
#deprecated
#doc(hidden)
pub extend RedirectionOperator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend RedirectionOperator with Debug::{to_repr}

///|
/// The target of a redirection.
#derive(Eq, Debug)
pub enum RedirectionTarget {
  Word(Word)
  HereDoc(HereDoc)
}

///|
#deprecated
#doc(hidden)
pub extend RedirectionTarget with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend RedirectionTarget with Debug::{to_repr}

///|
/// A parsed here-document body and delimiter metadata.
#derive(Eq, Debug)
pub struct HereDoc {
  delimiter : String
  quoted : Bool
  strip_tabs : Bool
  body : String
  parts : Array[WordPart]?
}

///|
#deprecated
#doc(hidden)
pub extend HereDoc with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend HereDoc with Debug::{to_repr}

///|
/// An extended glob pattern such as `@(a|b)`.
#derive(Eq, Debug)
pub struct ExtGlobPattern {
  raw : String
  operator : String
  alternatives : Array[Word]
}

///|
#deprecated
#doc(hidden)
pub extend ExtGlobPattern with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ExtGlobPattern with Debug::{to_repr}

///|
/// A brace expansion such as `{a,b}`.
#derive(Eq, Debug)
pub struct BraceExpansion {
  raw : String
  elements : Array[Word]
}

///|
#deprecated
#doc(hidden)
pub extend BraceExpansion with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend BraceExpansion with Debug::{to_repr}

///|
/// A shell word together with its parsed parts.
#derive(Eq, Debug)
pub struct Word {
  span : Span
  source : String
  parts : Array[WordPart]
}

///|
#deprecated
#doc(hidden)
pub extend Word with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend Word with Debug::{to_repr}

///|
/// The building blocks that make up a parsed shell word.
#derive(Eq, Debug)
pub enum WordPart {
  Literal(String)
  SingleQuoted(String)
  DoubleQuoted(Array[WordPart])
  DollarDoubleQuoted(Array[WordPart])
  DollarSingleQuoted(String)
  Parameter(String)
  SpecialParameter(String)
  BracedParameter(ParameterExpansion)
  BraceCommandSubstitution(Bool, Script)
  CommandSubstitution(Script)
  BackQuoted(Script)
  ArithmeticExpansion(ArithmeticExpr)
  DollarBracket(ArithmeticExpr)
  ExtGlob(ExtGlobPattern)
  ProcessSubstitution(String, Script)
  BraceExpansion(BraceExpansion)
  Glob(String)
}

///|
#deprecated
#doc(hidden)
pub extend WordPart with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend WordPart with Debug::{to_repr}

///|
/// A braced parameter expansion such as `${name:-default}`.
#derive(Eq, Debug)
pub struct ParameterExpansion {
  raw : String
  length_prefix : Bool
  indirect : Bool
  name : String?
  index : ArrayIndex?
  operator : ParameterOperator?
}

///|
#deprecated
#doc(hidden)
pub extend ParameterExpansion with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParameterExpansion with Debug::{to_repr}

///|
/// The operator applied within a parameter expansion.
#derive(Eq, Debug)
pub enum ParameterOperator {
  Slice(String, String?)
  DefaultValue(String)
  AssignDefault(String)
  ErrorValue(String)
  AlternateValue(String)
  Names(ParameterNamesMode)
  RemoveShortestPrefix(String)
  RemoveLongestPrefix(String)
  RemoveShortestSuffix(String)
  RemoveLongestSuffix(String)
  Replace(ParameterReplaceMode, String, String?)
  Transform(String)
  CaseModify(ParameterCaseMode, String?)
  Raw(String)
}

///|
#deprecated
#doc(hidden)
pub extend ParameterOperator with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParameterOperator with Debug::{to_repr}

///|
/// Replacement modes for `${var/pat/repl}` expansions.
#derive(Eq, Debug)
pub enum ParameterReplaceMode {
  First
  All
  Prefix
  Suffix
}

///|
#deprecated
#doc(hidden)
pub extend ParameterReplaceMode with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParameterReplaceMode with Debug::{to_repr}

///|
/// Name-list modes for `${!prefix*}` and `${!prefix@}`.
#derive(Eq, Debug)
pub enum ParameterNamesMode {
  Star
  At
}

///|
#deprecated
#doc(hidden)
pub extend ParameterNamesMode with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParameterNamesMode with Debug::{to_repr}

///|
/// Case-modification modes for `${var^^}`-style expansions.
#derive(Eq, Debug)
pub enum ParameterCaseMode {
  UpperFirst
  UpperAll
  LowerFirst
  LowerAll
  ToggleFirst
  ToggleAll
}

///|
#deprecated
#doc(hidden)
pub extend ParameterCaseMode with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend ParameterCaseMode with Debug::{to_repr}

///|
/// A filesystem lookup requested by the pure parser. The driver resolves aliases
/// before checking permission, and caches text and read failures independently.
#derive(Eq, Debug)
pub struct SourceRequest {
  path : String
  external_sources : Bool
}

///|
/// One parse instance. Text can be shared by filename while each include retains
/// its own parent location and directive scope.
#derive(Eq, Debug)
pub struct SourceFile {
  filename : String
  source : String
  parent : (Int32, Span)?
}

///|
#deprecated
#doc(hidden)
pub extend SourceFile with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend SourceFile with Debug::{to_repr}

///|
#deprecated
#doc(hidden)
pub extend SourceRequest with Eq::{not_equal, equal}

///|
#deprecated
#doc(hidden)
pub extend SourceRequest with Debug::{to_repr}
