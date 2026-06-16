// Dependency-free unit tests for the validate_shop_payload logic. Run: node test.mjs
import { validateShopPayload } from './validate.mjs'

let failures = 0
const check = (name, cond) => {
  if (cond) {
    console.log(`✓ ${name}`)
  } else {
    console.error(`✗ ${name}`)
    failures++
  }
}

// Valid payload including the real edge cases: null picture, [lat,lng], http picture, no id.
const valid = [
  {
    name: '信州スシサカバ 寿しなの',
    description: 'Sushi bar.',
    picture: 'http://ts1.mm.bing.net/th?id=OIP',
    rating: 4.0,
    address: '〒380-0824 ...',
    coordinates: [36.644257, 138.18668],
    google_maps_link: 'https://maps.app.goo.gl/x',
    website: 'https://www.sushinano.com/',
  },
  {
    name: 'Midori Nagano',
    description: 'Center.',
    picture: null,
    rating: 4.0,
    address: '〒380-0824 ...',
    coordinates: [36.64396, 138.18893],
    google_maps_link: 'https://maps.app.goo.gl/y',
    website: 'https://www.eki-midori.com/nagano/',
  },
]

const r1 = validateShopPayload(valid)
check('valid payload passes', r1.valid === true && r1.errors.length === 0)
check('null picture normalizes to null', r1.normalized[1].pictureURL === null)
check('coordinates array -> {latitude, longitude}', r1.normalized[0].coordinate.latitude === 36.644257)
check('synthesizes a stable id (no id in source)', typeof r1.normalized[0].id === 'string' && r1.normalized[0].id.length > 0)
check('CJK name yields a name-bearing id (not just coordinates)', /[^\d.\-]/.test(r1.normalized[0].id))
check('accepts a JSON string as input', validateShopPayload(JSON.stringify(valid)).valid === true)

// Invalid cases -> structured errors, never throws.
const r2 = validateShopPayload([
  { name: '', description: 'x', picture: 5, rating: 9, address: '', coordinates: [1, 2, 3], google_maps_link: 1 },
])
check('invalid shop is flagged', r2.valid === false && r2.normalized === null)
check(
  'reports field-level errors',
  r2.errors.some((e) => e.field === '[0].name') &&
    r2.errors.some((e) => e.field === '[0].rating') &&
    r2.errors.some((e) => e.field === '[0].coordinates') &&
    r2.errors.some((e) => e.field === '[0].picture'),
)
check('non-array payload errors cleanly', validateShopPayload({}).valid === false)
check('malformed JSON string errors cleanly', validateShopPayload('{not json').valid === false)

console.log(failures === 0 ? '\nAll validate_shop_payload tests passed.' : `\n${failures} test(s) failed.`)
process.exit(failures === 0 ? 0 : 1)
