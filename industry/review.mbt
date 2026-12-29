///|
/// The digest is for MoonFind's extracted text revision, not PDF bytes.
#derive(ToJson, FromJson)
pub(all) struct FilingSource {
  issuer : String
  title : String
  date : String
  url : String
  digest : String
  page : Int32
  text : String
}

///|
#derive(ToJson, FromJson)
pub(all) struct FabExcerpt {
  site : String
  field : String
  scope : String
  source : FilingSource
}

///|
#derive(ToJson, FromJson)
pub(all) struct PageCheck {
  item : FabExcerpt
  state : String
  site_pages : Array[Int32]
  quote_pages : Array[Int32]
}

///|
#derive(ToJson, FromJson)
pub(all) struct FilingReview {
  checks : Array[PageCheck]
  leads : Array[FabExcerpt]
}

///|
/// Each match is a physical page, regardless of repetitions on that page.
fn occurrences(pages : Array[String], term : String) -> Array[Int32] {
  let out = []
  if !term.trim().is_empty() {
    for i, body in pages {
      if body.contains(term) {
        out.push(i + 1)
      }
    }
  }
  out
}

///|
/// Find a short lead only on a previously uncited page. Proximity does
/// not establish subject, field, period or development stage.
fn nearby(page : String, site : String) -> String? {
  let mut offset = 0
  while offset < page.length() {
    guard page[offset:].find(site) is Some(at) else { break }
    let pos = offset + at
    offset = pos + site.length()
    let window = page[(pos - 52).max(0):(offset + 88).min(page.length())].to_owned()
    if [
        "产能", "万片", "投产", "试产", "达产", "量产", "设备搬入",
        "通线", "投片",
      ].any(k => window.contains(k)) {
      return Some(window)
    }
  }
  None
}

///|
/// Compare two lookups with the page number hidden. The caller must
/// supply pages for this one pinned revision, in physical order. A local
/// literal match never establishes a factory's ownership or capacity.
/// ```moonbit nocheck
/// let result = @industry.review_filing(items, pages)
/// ```
pub fn review_filing(
  items : Array[FabExcerpt],
  pages : Array[String],
) -> FilingReview raise {
  guard items is [first, ..] else { fail("Empty filing") }
  let bodies = pages.map(p => p.replace_all(old="\n", new=""))
  let labels : Map[String, Array[Int32]] = Map([])
  let quotes : Map[String, Array[Int32]] = Map([])
  let used = Set([])
  let checks = []
  for item in items {
    let s = item.source
    guard s.url == first.source.url &&
      s.digest == first.source.digest &&
      s.page > 0 &&
      !s.text.trim().is_empty() &&
      !item.site.trim().is_empty() else {
      fail("Mixed or incomplete citation")
    }
    if !labels.contains(item.site) {
      labels[item.site] = occurrences(bodies, item.site)
    }
    if !quotes.contains(s.text) {
      quotes[s.text] = occurrences(bodies, s.text)
    }
    let site_pages = labels[item.site]
    let quote_pages = quotes[s.text]
    let state = if !quote_pages.contains(s.page) {
      "unmatched"
    } else if s.text.contains(item.site) {
      "excerpt"
    } else if site_pages.contains(s.page) {
      "page"
    } else {
      "context"
    }
    used.insert(s.page)
    checks.push(PageCheck::{ item, state, site_pages, quote_pages, })
  }
  let leads = []
  for label, hits in labels {
    if label.length() < 4 {
      continue
    }
    for page in hits {
      if !used.contains(page) && nearby(bodies[page - 1], label) is Some(text) {
        leads.push(FabExcerpt::{
          site: label,
          field: "线索",
          scope: "待复查",
          source: { ..first.source, page, text, },
        })
      }
    }
  }
  { checks, leads, }
}

///|
#derive(ToJson, FromJson)
pub(all) struct FabHit {
  page : Int32
  window : String
}

///|
/// Rank literal name hits using nearby operating terms only. The order
/// cannot use journal page numbers, quotes, scopes or the answer key.
/// Ties preserve reading order, including pages without an operating cue.
/// ```moonbit nocheck
/// let shortlist = @industry.locate_fab("北电集成", "进度", pages)
/// ```
pub fn locate_fab(
  site : String,
  field : String,
  pages : Array[String],
) -> Array[FabHit] raise {
  let cues = match field {
    "进度" =>
      [
        "建设", "开工", "在建", "封顶", "搬入", "投产", "试产", "试生产",
        "达产", "量产", "投片", "通线", "爬坡", "建成", "完工",
      ]
    "产能" =>
      [
        "月产", "年产", "产能", "产量", "产出", "万片", "片/月", "片/年",
        "产线", "产能利用率", "扩产",
      ]
    _ => fail("Choose 产能 or 进度")
  }
  guard !site.trim().is_empty() else { fail("Missing fab label") }
  let scored : Array[(Int32, FabHit)] = []
  for i, raw in pages {
    let text = raw.replace_all(old="\n", new="")
    let mut best = -1
    let mut window = ""
    let mut offset = 0
    while offset < text.length() {
      guard text[offset:].find(site) is Some(at) else { break }
      let start = offset + at
      offset = start + site.length()
      let near = text[(start - 48).max(0):(offset + 84).min(text.length())]
      let tight = text[(start - 16).max(0):(offset + 32).min(text.length())]
      let mut score = 0
      for word in cues {
        if tight.contains(word) {
          score += 3
        } else if near.contains(word) {
          score += 1
        }
      }
      if score > best {
        best = score
        window = near.to_owned()
      }
    }
    if best >= 0 {
      scored.push((best, { page: i + 1, window, }))
    }
  }
  scored.sort_by((a, b) => {
    if a.0 == b.0 {
      a.1.page - b.1.page
    } else {
      b.0 - a.0
    }
  })
  scored.map(pair => pair.1)
}
