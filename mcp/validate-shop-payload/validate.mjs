// Pure, dependency-free validator for the sake-shop payload (the data contract).
// Returns { valid, errors: [{ field, issue }], normalized }. Never throws on bad input —
// it reports structured errors so an LLM (or any caller) never has to interpret ambiguous output.

const isString = (v) => typeof v === 'string'
const isNumber = (v) => typeof v === 'number' && Number.isFinite(v)

function slugify(name) {
  // Unicode-aware: keep letters/numbers of ANY script (incl. CJK), collapse the rest to '-'.
  return String(name)
    .toLowerCase()
    .normalize('NFKC')
    .replace(/[^\p{L}\p{N}]+/gu, '-')
    .replace(/^-+|-+$/g, '')
}

function validateShop(shop, path, errors) {
  if (typeof shop !== 'object' || shop === null || Array.isArray(shop)) {
    errors.push({ field: path, issue: 'expected an object' })
    return null
  }
  const err = (field, issue) => errors.push({ field: `${path}.${field}`, issue })

  if (!isString(shop.name) || shop.name.trim() === '') err('name', 'required non-empty string')
  if (!isString(shop.description)) err('description', 'required string')
  if (!(shop.picture === null || isString(shop.picture))) err('picture', 'must be a URL string or null')
  if (!isNumber(shop.rating) || shop.rating < 0 || shop.rating > 5) err('rating', 'number in 0...5')
  if (!isString(shop.address) || shop.address.trim() === '') err('address', 'required non-empty string')

  let coordinate = null
  const c = shop.coordinates
  if (!Array.isArray(c) || c.length !== 2 || !isNumber(c[0]) || !isNumber(c[1])) {
    err('coordinates', 'must be [latitude, longitude] as two numbers')
  } else if (c[0] < -90 || c[0] > 90 || c[1] < -180 || c[1] > 180) {
    err('coordinates', 'latitude -90...90 and longitude -180...180')
  } else {
    coordinate = { latitude: c[0], longitude: c[1] }
  }

  if (!isString(shop.google_maps_link)) err('google_maps_link', 'required URL string')
  if (!(shop.website === undefined || shop.website === null || isString(shop.website))) {
    err('website', 'must be a URL string, null, or omitted')
  }

  // Normalized record — only when name + coordinate are sound enough to synthesize identity.
  if (!isString(shop.name) || !coordinate) return null
  return {
    id: `${slugify(shop.name)}-${coordinate.latitude.toFixed(5)}-${coordinate.longitude.toFixed(5)}`,
    name: shop.name,
    description: isString(shop.description) ? shop.description : '',
    pictureURL: shop.picture ?? null,
    rating: isNumber(shop.rating) ? shop.rating : 0,
    address: isString(shop.address) ? shop.address : '',
    coordinate,
    googleMapsURL: isString(shop.google_maps_link) ? shop.google_maps_link : '',
    websiteURL: shop.website ?? null,
  }
}

export function validateShopPayload(data) {
  const errors = []
  let parsed = data
  if (isString(data)) {
    try {
      parsed = JSON.parse(data)
    } catch (e) {
      return { valid: false, errors: [{ field: '$', issue: `invalid JSON: ${e.message}` }], normalized: null }
    }
  }
  if (!Array.isArray(parsed)) {
    return { valid: false, errors: [{ field: '$', issue: 'payload must be an array of shops' }], normalized: null }
  }
  const normalized = []
  parsed.forEach((shop, i) => {
    const rec = validateShop(shop, `[${i}]`, errors)
    if (rec) normalized.push(rec)
  })
  return { valid: errors.length === 0, errors, normalized: errors.length === 0 ? normalized : null }
}
