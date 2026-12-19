///|
const INDUSTRY = "raw/domains/industry/changping-suppliers/v1/"

///|
/// Validate a new research packet without promoting it. Publication requires
/// review and a versioned, digest-bound manifest in the dataset registry.
fn industry_action(args : Array[String]) -> Json raise {
  if args is ["inspect", file] {
    let candidate = @rt.read(file)
    let data = @industry.read_atlas(candidate)
    return {
      "sha256": @rt.digest(candidate),
      "version": data.map.version,
      "notices": data.map.leads.length(),
      "trials": data.trials.length(),
    }
  }
  guard args is ["sync-app" | "validate"] else {
    fail("industry inspect PATH | validate | sync-app")
  }
  let raw = @rt.read(INDUSTRY + "data.json")
  let d = @industry.read_atlas(raw)
  let manifest = @rt.load(INDUSTRY + "manifest.json")
  let provenance = @rt.load(INDUSTRY + "provenance.json")
  guard @rt.text(manifest, "sha256") == @rt.digest(raw) &&
    @rt.text(provenance, "moonfind_version") == d.map.version &&
    @rt.text(manifest, "canonical_path") == INDUSTRY + "data.json" else {
    fail("Unverified industry data")
  }
  let path = "public/industrydata.json"
  if args is ["sync-app"] {
    @rt.write(path, raw)
  }
  guard @rt.read(path) == raw else { fail("Industry projection out of sync") }
  {
    "valid": true,
    "version": d.map.version,
    "notices": d.map.leads.length(),
    "trials": d.trials.length(),
  }
}
