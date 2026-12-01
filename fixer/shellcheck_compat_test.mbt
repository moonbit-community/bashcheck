///|
fn compat_replacement(
  start_offset : Int32,
  end_offset : Int32,
  text : String,
  precedence : Int32,
  insertion_point : @fixer.InsertionPoint,
) -> @fixer.Replacement {
  @fixer.Replacement::new(
    "test.sh",
    @parser.Position::new(start_offset, 1, start_offset + 1),
    @parser.Position::new(end_offset, 1, end_offset + 1),
    text,
    precedence,
    insertion_point,
  )
}

///|
fn t_from_start(
  start_column : Int32,
  end_column : Int32,
  text : String,
  precedence : Int32,
) -> @fixer.Replacement {
  compat_replacement(
    start_column - 1,
    end_column - 1,
    text,
    precedence,
    @fixer.InsertionPoint::after(),
  )
}

///|
fn t_from_end(
  start_column : Int32,
  end_column : Int32,
  text : String,
  precedence : Int32,
) -> @fixer.Replacement {
  compat_replacement(
    start_column - 1,
    end_column - 1,
    text,
    precedence,
    @fixer.InsertionPoint::before(),
  )
}

///|
fn test_fix(replacements : Array[@fixer.Replacement]) -> @fixer.Fix {
  @fixer.Fix::from_replacements(replacements)
}

///|
fn apply_fixes(fixes : Array[@fixer.Fix], source : String) -> String? {
  if @fixer.merge_fixes(fixes) is Some(merged) {
    @fixer.apply_fix(merged, source)
  } else {
    None
  }
}

///|
fn apply_fix_with_cumulative_shifts(
  fix : @fixer.Fix,
  source : String,
) -> String? {
  let merged = if @fixer.merge_fixes([fix]) is Some(merged) {
    merged
  } else {
    return None
  }
  if merged.replacements.length() == 0 {
    return Some(source)
  }
  let first_file = merged.replacements[0].filename
  let mut current = source
  let mut shift = 0
  for replacement in merged.replacements {
    if replacement.filename != first_file {
      return None
    }
    let start = replacement.start.offset + shift
    let end_ = replacement.end.offset + shift
    if start < 0 || end_ < start || end_ > current.length() {
      return None
    }
    current = current.exact_view(end=start).to_owned() +
      replacement.text +
      current.exact_view(start=end_).to_owned()
    shift += replacement.text.length() -
      (replacement.end.offset - replacement.start.offset)
  }
  Some(current)
}

///|
fn test_fixes(
  expected : String,
  original : String,
  fixes : Array[@fixer.Fix],
) -> Bool {
  apply_fixes(fixes, original) == Some(expected)
}

///|
fn assert_fixer_prop(label : String, value : Bool) -> Unit {
  if !value {
    abort("\{label}: expected true")
  }
}

///|
fn assert_fixer_eq(label : String, actual : String, expected : String) -> Unit {
  if actual != expected {
    abort("\{label}: expected \{expected}, got \{actual}")
  }
}

///|
fn do_replace(
  start_column : Int32,
  end_column : Int32,
  original : String,
  replacement : String,
) -> String {
  let start_offset = if start_column <= 0 { 0 } else { start_column - 1 }
  let end_offset = if end_column <= 0 { 0 } else { end_column - 1 }
  original.exact_view(end=start_offset).to_owned() +
  replacement +
  original.exact_view(start=end_offset).to_owned()
}

///|
fn compat_overlap(lhs : @fixer.Replacement, rhs : @fixer.Replacement) -> Bool {
  @fixer.detect_overlap(lhs, rhs) && @fixer.detect_overlap(rhs, lhs)
}

///|
fn compat_no_overlap(
  lhs : @fixer.Replacement,
  rhs : @fixer.Replacement,
) -> Bool {
  !@fixer.detect_overlap(lhs, rhs) && !@fixer.detect_overlap(rhs, lhs)
}

///|
fn ordered_pair(lhs : Int32, rhs : Int32) -> (Int32, Int32) {
  if lhs <= rhs {
    (lhs, rhs)
  } else {
    (rhs, lhs)
  }
}

///|
fn bounded_offset(value : Int32, limit : Int32) -> Int32 {
  if limit <= 0 {
    return 0
  }
  let offset = value % limit
  if offset < 0 {
    offset + limit
  } else {
    offset
  }
}

///|
fn compat_shift_text(seed : Int32) -> String {
  let width = bounded_offset(seed, 3) + 1
  let ch = match bounded_offset(seed, 3) {
    0 => 'x'
    1 => 'y'
    _ => 'z'
  }
  let builder = StringBuilder()
  let mut i = 0
  while i < width {
    builder.write_char(ch)
    i += 1
  }
  builder.to_string()
}

///|
fn pstree_compat_fix(offsets : Array[Int32], source : String) -> @fixer.Fix {
  let replacements : Array[@fixer.Replacement] = []
  let mut i = 0
  let limit = source.length() + 1
  while i < offsets.length() && i < 8 {
    let offset = bounded_offset(offsets[i], limit)
    replacements.push(
      compat_replacement(
        offset,
        offset,
        compat_shift_text(i + offset),
        i,
        @fixer.InsertionPoint::after(),
      ),
    )
    i += 1
  }
  @fixer.Fix::from_replacements(replacements)
}

///|
test "shellcheck fixer overlap props" {
  assert_fixer_prop(
    "prop_overlap_contiguous",
    compat_no_overlap(
      t_from_start(10, 12, "foo", 1),
      t_from_start(12, 14, "bar", 2),
    ),
  )
  assert_fixer_prop(
    "prop_overlap_adjacent_zerowidth",
    compat_no_overlap(
      t_from_start(3, 3, "foo", 1),
      t_from_start(3, 3, "bar", 2),
    ),
  )
  assert_fixer_prop(
    "prop_overlap_enclosed",
    compat_overlap(t_from_start(3, 5, "foo", 1), t_from_start(1, 10, "bar", 2)),
  )
  assert_fixer_prop(
    "prop_overlap_partial",
    compat_overlap(t_from_start(1, 5, "foo", 1), t_from_start(3, 7, "bar", 2)),
  )
}

///|
test "shellcheck fixer doReplace props" {
  assert_fixer_eq("prop_doReplace1", do_replace(0, 0, "1234", "A"), "A1234")
  assert_fixer_eq("prop_doReplace2", do_replace(1, 1, "1234", "A"), "A1234")
  assert_fixer_eq("prop_doReplace3", do_replace(1, 2, "1234", "A"), "A234")
  assert_fixer_eq("prop_doReplace4", do_replace(3, 3, "1234", "A"), "12A34")
  assert_fixer_eq("prop_doReplace5", do_replace(4, 4, "1234", "A"), "123A4")
  assert_fixer_eq("prop_doReplace6", do_replace(5, 5, "1234", "A"), "1234A")
}

///|
test "shellcheck fixer fixed replacement props" {
  assert_fixer_prop(
    "prop_simpleFix1",
    test_fixes("hello world", "hell world", [
      test_fix([t_from_end(5, 5, "o", 1)]),
    ]),
  )
  assert_fixer_prop(
    "prop_anchorsLeft",
    test_fixes("-->foobar<--", "--><--", [
      test_fix([t_from_start(4, 4, "foo", 1), t_from_start(4, 4, "bar", 2)]),
    ]),
  )
  assert_fixer_prop(
    "prop_anchorsRight",
    test_fixes("-->foobar<--", "--><--", [
      test_fix([t_from_end(4, 4, "bar", 1), t_from_end(4, 4, "foo", 2)]),
    ]),
  )
  assert_fixer_prop(
    "prop_anchorsBoth1",
    test_fixes("-->foobar<--", "--><--", [
      test_fix([t_from_start(4, 4, "bar", 2), t_from_end(4, 4, "foo", 1)]),
    ]),
  )
  assert_fixer_prop(
    "prop_anchorsBoth2",
    test_fixes("-->foobar<--", "--><--", [
      test_fix([t_from_end(4, 4, "foo", 2), t_from_start(4, 4, "bar", 1)]),
    ]),
  )
  assert_fixer_prop(
    "prop_composeFixes1",
    test_fixes("cd \"$1\" || exit", "cd $1", [
      test_fix([t_from_start(4, 4, "\"", 10), t_from_end(6, 6, "\"", 10)]),
      test_fix([t_from_end(6, 6, " || exit", 5)]),
    ]),
  )
  assert_fixer_prop(
    "prop_composeFixes2",
    test_fixes("$(\"$1\")", "`$1`", [
      test_fix([t_from_start(1, 2, "$(", 5), t_from_end(4, 5, ")", 5)]),
      test_fix([t_from_start(2, 2, "\"", 10), t_from_end(4, 4, "\"", 10)]),
    ]),
  )
  assert_fixer_prop(
    "prop_composeFixes3",
    test_fixes("(x)[x]", "xx", [
      test_fix([
        t_from_start(1, 1, "(", 4),
        t_from_end(2, 2, ")", 3),
        t_from_start(2, 2, "[", 2),
        t_from_end(3, 3, "]", 1),
      ]),
    ]),
  )
  assert_fixer_prop(
    "prop_composeFixes4",
    test_fixes("(x)[x]", "xx", [
      test_fix([
        t_from_start(1, 1, "(", 4),
        t_from_start(2, 2, "[", 3),
        t_from_end(2, 2, ")", 2),
        t_from_end(3, 3, "]", 1),
      ]),
    ]),
  )
  assert_fixer_prop(
    "prop_composeFixes5",
    test_fixes("\"$(x)\"", "`x`", [
      test_fix([
        t_from_start(1, 2, "$(", 2),
        t_from_end(3, 4, ")", 2),
        t_from_start(1, 1, "\"", 1),
        t_from_end(4, 4, "\"", 1),
      ]),
    ]),
  )
}

///|
#derive(Debug)
priv struct OverlapOffset(Int32)

///|
impl @quickcheck.Arbitrary for OverlapOffset with fn arbitrary(size, state) {
  OverlapOffset(@quickcheck.int_range(0, 12, inclusive=false).run(size, state))
}

///|
impl @quickcheck.Shrink for OverlapOffset with fn shrink(offset) {
  @quickcheck.Shrink::shrink(offset.0).map(value => OverlapOffset(value))
}

///|
test "shellcheck fixer quickcheck overlap commutes" {
  @quickcheck.check(
    fn(sample : (OverlapOffset, OverlapOffset, OverlapOffset, OverlapOffset)) {
      let (a, b, c, d) = sample
      let lhs = ordered_pair(a.0, b.0)
      let rhs = ordered_pair(c.0, d.0)
      let left = compat_replacement(
        lhs.0,
        lhs.1,
        "x",
        1,
        @fixer.InsertionPoint::after(),
      )
      let right = compat_replacement(
        rhs.0,
        rhs.1,
        "y",
        2,
        @fixer.InsertionPoint::after(),
      )
      @fixer.detect_overlap(left, right) == @fixer.detect_overlap(right, left)
    },
    count=200,
  )
}

///|
/// Adapted upstream coverage: bashcheck no longer has ShellCheck's PSTree
/// prefix-sum helper, so check the equivalent cumulative-shift behavior
/// against a straightforward offset-adjusting implementation.
test "shellcheck fixer adapted pstree sums correctly" {
  @quickcheck.check(
    fn(offsets : Array[Int32]) {
      let source = "0123456789"
      let fix = pstree_compat_fix(offsets, source)
      @fixer.apply_fix(fix, source) ==
      apply_fix_with_cumulative_shifts(fix, source)
    },
    count=200,
  )
}
