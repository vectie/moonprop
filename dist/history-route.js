// Preserve bookmarked water, property and industry queries after the entry moved.
{
  const params = new URLSearchParams(location.search)
  if (['mode', 'q', 'water', 'pq', 'property', 'district', 'min_area', 'max_total', 'evidence']
    .some(name => params.has(name))) location.replace('map.html' + location.search + location.hash)
}
