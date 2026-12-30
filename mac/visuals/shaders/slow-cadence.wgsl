struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> scTurn: f32;
var<private> scLean: f32;
var<private> scR: f32;
var<private> scHole: f32;
var<private> scC: f32;
var<private> scTooth: f32;
var<private> scDyed: f32;
var<private> scPx: f32;
var<private> scFlat: f32;
var<private> scMuch: f32;
var<private> scN: f32;
var<private> scStrung: f32;
var<private> scQ: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e332 = (*p);
(*p) = fract((_e332 * vec2<f32>(105.354f, 406.228f)));
let _e335 = (*p);
let _e336 = (*p);
let _e339 = (*p);
(*p) = (_e339 + vec2(dot(_e335, (_e336 + vec2<f32>(47.04f, 47.04f)))));
let _e343 = (*p)[0u];
let _e345 = (*p)[1u];
return fract((_e343 * _e345));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e332 = (*c);
let _e340 = (*c)[2u];
let _e344 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e332.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e344)) * _e340);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e334 = (*c_1);
let _e339 = (*c_1);
let _e345 = (*c_1)[2u];
let _e347 = (*c_1)[1u];
let _e350 = mix(vec4<f32>(_e334.z, _e334.y, -1f, 0.6666667f), vec4<f32>(_e339.y, _e339.z, 0f, -0.33333334f), vec4(step(_e345, _e347)));
q = _e350;
let _e353 = (*c_1)[0u];
let _e358 = (*c_1)[0u];
let _e363 = q[0u];
let _e364 = (*c_1)[0u];
r = mix(vec4<f32>(_e350.x, _e350.y, _e350.w, _e353), vec4<f32>(_e358, _e350.y, _e350.z, _e350.x), vec4(step(_e363, _e364)));
let _e369 = r[0u];
let _e371 = r[3u];
let _e373 = r[1u];
let _e375 = (_e369 - min(_e371, _e373));
let _e377 = r[2u];
let _e378 = r[3u];
let _e379 = r[1u];
let _e386 = r[0u];
let _e389 = r[0u];
return vec3<f32>(abs((_e377 + ((_e378 - _e379) / ((6f * _e375) + 0.000001f)))), (_e375 / (_e386 + 0.000001f)), _e389);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4435_: bool;
let _e336 = given.uCalm;
let _e337 = (_e336 <= 0f);
phi_4435_ = _e337;
if _e337 {
let _e339 = given.uPull;
phi_4435_ = (_e339 <= 0f);
}
let _e342 = phi_4435_;
if _e342 {
let _e343 = (*c_2);
return _e343;
}
let _e344 = (*c_2);
param = _e344;
let _e345 = gradeToHsv_f((&param));
h = _e345;
let _e347 = given.uArcMid;
let _e349 = given.uArcWide;
let _e351 = h[0u];
let _e359 = h[1u];
let _e362 = h[2u];
param_1 = vec3<f32>(fract((_e347 + (_e349 * sin((6.2831855f * (_e351 - 0.32f)))))), (_e359 * 0.9f), _e362);
let _e364 = gradeToRgb_f((&param_1));
let _e365 = (*c_2);
let _e367 = given.uPull;
(*c_2) = mix(_e365, _e364, vec3(_e367));
let _e370 = (*c_2);
let _e372 = (*c_2);
(*c_2) = mix(_e372, vec3(dot(_e370, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e336));
let _e376 = min(_e336, 0.5f);
let _e377 = (*c_2);
return ((_e377 * (1f - (0.2f * _e376))) + vec3((0.024f * _e376)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e333 = (*turn);
let _e334 = (_e333 * 6.2831855f);
let _e335 = cos(_e334);
let _e336 = (*c_3);
let _e338 = (*c_3);
let _e343 = (*c_3);
return (((_e336 * _e335) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e338) * sin(_e334))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e343)) * (1f - _e335)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e332 = (*c_4);
return dot(_e332, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5010_: f32;
var phi_5011_: vec3<f32>;
var phi_5012_: f32;
let _e336 = (*c_5);
let _e340 = given.uTouch[0u];
(*c_5) = (min(_e336, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e340)));
let _e344 = (*c_5);
let _e347 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e344, vec3((1f + (select(1.1f, 0.7f, (_e347 < 0f)) * _e347)))), vec3<f32>(0f, 0f, 0f));
let _e355 = (*c_5);
param_2 = _e355;
let _e356 = worldLight_f((&param_2));
let _e359 = given.uTouch[3u];
phi_5010_ = _e356;
if (_e359 > 0f) {
let _e361 = (*c_5);
(*c_5) = max((_e361 + vec3((_e359 * (1f - (2f * min(_e356, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e369 = (*c_5);
param_3 = _e369;
let _e370 = worldLight_f((&param_3));
phi_5010_ = _e370;
}
let _e372 = phi_5010_;
let _e374 = given.uToned;
if (_e374 > 0f) {
let _e376 = clamp(_e372, 0f, 1f);
if (_e376 < 0.5f) {
let _e380 = given.uTones[0i];
let _e383 = given.uTones[1i];
phi_5011_ = mix(_e380, _e383, vec3(smoothstep(0f, 0.5f, _e376)));
} else {
let _e389 = given.uTones[1i];
let _e392 = given.uTones[2i];
phi_5011_ = mix(_e389, _e392, vec3(smoothstep(0.5f, 1f, _e376)));
}
let _e397 = phi_5011_;
let _e398 = (*c_5);
(*c_5) = mix(_e398, _e397, vec3(_e374));
}
let _e401 = (*c_5);
param_4 = _e401;
let _e402 = worldLight_f((&param_4));
let _e404 = (*c_5);
let _e407 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e402), _e404, vec3((1f + (select(1.2f, 1f, (_e407 < 0f)) * _e407)))), vec3<f32>(0f, 0f, 0f));
let _e417 = given.uMist[3u];
if (_e417 > 0f) {
let _e420 = (*p_1)[1u];
let _e422 = clamp((0.5f + _e420), 0f, 1f);
let _e424 = given.uMistFrom;
if (_e424 < 0f) {
phi_5012_ = mix(1f, (1f - _e422), -(_e424));
} else {
phi_5012_ = mix(1f, _e422, _e424);
}
let _e431 = phi_5012_;
let _e432 = (*c_5);
let _e434 = given.uMist;
(*c_5) = mix(_e432, _e434.xyz, vec3(clamp((_e417 * mix(1f, (1.4f * _e431), abs(_e424))), 0f, 1f)));
}
let _e443 = (*c_5);
let _e445 = given.uEdge;
let _e446 = (*p_1);
return (_e443 * (1f - (_e445 * smoothstep(0.3f, 1.05f, length((_e446 * vec2<f32>(0.8f, 1.1f)))))));
}
fn scRound_f(col: ptr<function, vec3<f32>>, sheet: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, eye: ptr<function, vec4<f32>>) -> vec3<f32> {
let _e337 = given.uOwn[5i];
if (_e337 >= 0f) {
let _e339 = (*col);
return _e339;
}
let _e340 = (*q_1);
let _e344 = (0.42f / max(-(_e337), 0.0001f));
let _e347 = (*q_1);
let _e352 = given.uOwn[3i];
if (_e352 < 0f) {
let _e354 = (*sheet);
let _e355 = (*q_1);
let _e360 = scTooth;
(*sheet) = mix(_e354, (mix(vec3<f32>(0.62f, 0.58f, 0.53f), vec3<f32>(0.93f, 0.905f, 0.86f), vec3(smoothstep(-0.6f, 0.6f, dot(_e355, vec2<f32>(-0.5f, 0.62f))))) * (1f + (0.04f * _e360))), vec3((-0.9f * _e352)));
}
let _e367 = (*sheet);
let _e376 = (*col);
let _e378 = (*eye)[3u];
return mix((_e376 * _e378), (_e367 * (1f - (0.45f * (1f - smoothstep((_e344 - 0.12f), (_e344 + 0.2f), length((_e340 + vec2<f32>(-0.1024f, 0.1232f)))))))), vec3(smoothstep((_e344 - 0.002f), (_e344 + 0.004f), length(_e347))));
}
fn scKey_f(n: ptr<function, f32>) -> f32 {
let _e333 = given.uKeys;
let _e334 = (*n);
let _e340 = (*n);
return ((_e333 * step(0.5f, fract(((_e334 * 0.2857143f) + 0.2f)))) * step(0.5f, fract((_e340 * 0.2f))));
}
fn scAngle_f(n_1: ptr<function, f32>) -> f32 {
let _e332 = (*n_1);
let _e333 = scTurn;
let _e336 = scLean;
return (6.2831855f * (fract((_e332 * _e333)) + _e336));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e332 = (*k);
(*k) = clamp(_e332, 0f, 4f);
let _e334 = (*k);
let _e336 = i32(floor(_e334));
let _e339 = given.uKind[_e336];
let _e344 = given.uKind[min((_e336 + 1i), 4i)];
let _e345 = (*k);
return mix(_e339, _e344, vec3(fract(_e345)));
}
fn scCue_f(x: ptr<function, f32>) -> f32 {
let _e332 = (*x);
let _e335 = given.uCue;
let _e338 = ((_e332 - 0.12f) - (1.1f * (1f - _e335)));
return (min(1f, (_e335 * 1.5f)) * exp(((_e338 * -2.8f) * (_e338 * 2.8f))));
}
fn scHit_f(x_1: ptr<function, f32>) -> f32 {
let _e332 = (*x_1);
let _e335 = given.uHits;
let _e338 = ((_e332 - 0.12f) - (1.1f * (1f - _e335)));
return (_e335 * exp(((_e338 * -4.5f) * (_e338 * 4.5f))));
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e332 = (*n_2);
return fract((sin((_e332 * 127.1f)) * 43758.547f));
}
fn scDye_f(n_3: ptr<function, f32>, x_2: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
let _e334 = (*x_2);
let _e337 = (*n_3);
param_5 = (_e337 + 4.4f);
let _e339 = hash11_f((&param_5));
let _e342 = ((4f * (1f - _e334)) + (0.9f * (_e339 - 0.5f)));
let _e345 = given.uKind[0i];
let _e348 = given.uKind[1i];
let _e354 = given.uKind[2i];
let _e361 = given.uKind[3i];
let _e368 = given.uKind[4i];
return mix(mix(mix(mix(_e345, _e348, vec3(clamp(_e342, 0f, 1f))), _e354, vec3(clamp((_e342 - 1f), 0f, 1f))), _e361, vec3(clamp((_e342 - 2f), 0f, 1f))), _e368, vec3(clamp((_e342 - 3f), 0f, 1f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_321_: bool;
var phi_328_: bool;
var phi_335_: bool;
let _e333 = (*uv)[0u];
let _e334 = (_e333 < 0f);
phi_321_ = _e334;
if !(_e334) {
let _e336 = (*uv)[0u];
phi_321_ = (_e336 > 1f);
}
let _e339 = phi_321_;
phi_328_ = _e339;
if !(_e339) {
let _e342 = (*uv)[1u];
phi_328_ = (_e342 < 0f);
}
let _e345 = phi_328_;
phi_335_ = _e345;
if !(_e345) {
let _e348 = (*uv)[1u];
phi_335_ = (_e348 > 1f);
}
let _e351 = phi_335_;
if _e351 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e352 = (*uv);
let _e353 = textureSample(uMapT, uMapS, _e352);
return _e353;
}
fn scRow_f(x_3: ptr<function, f32>) -> vec4<f32> {
var m: vec4<f32>;
var param_6: vec2<f32>;
let _e335 = given.uLoop;
let _e336 = (*x_3);
param_6 = vec2<f32>(_e335, (0.06f + (0.88f * _e336)));
let _e340 = piece_f((&param_6));
m = _e340;
let _e343 = m[3u];
let _e346 = (_e340.xyz / vec3(max(_e343, 0.04f)));
let _e347 = m[3u];
return vec4<f32>(_e346.x, _e346.y, _e346.z, clamp((_e347 * 1.25f), 0f, 1f));
}
fn band_f(x_4: ptr<function, f32>) -> f32 {
let _e332 = (*x_4);
let _e334 = (clamp(_e332, 0f, 1f) * 15f);
let _e336 = i32(floor(_e334));
let _e339 = given.uBands[_e336];
let _e344 = given.uBands[min((_e336 + 1i), 15i)];
return mix(_e339, _e344, fract(_e334));
}
fn scOut_f(x_5: ptr<function, f32>) -> f32 {
let _e332 = scR;
let _e333 = scHole;
let _e335 = (*x_5);
let _e336 = scHole;
let _e339 = scC;
let _e341 = scC;
let _e342 = (*x_5);
return (_e332 * ((0.03f + _e333) + ((_e335 * (1f - _e336)) * ((1f + _e339) - (_e341 * _e342)))));
}
fn scRowAt_f(r_1: ptr<function, f32>) -> f32 {
var phi_4607_: f32;
let _e334 = given.uOwn[2i];
if (_e334 != 0f) {
let _e336 = scC;
let _e337 = (1f + _e336);
let _e338 = (*r_1);
let _e339 = scR;
let _e342 = scHole;
let _e345 = scHole;
let _e347 = (max((((_e338 / _e339) - 0.03f) - _e342), 0f) / (1f - _e345));
if (_e347 > 1f) {
phi_4607_ = 1f;
} else {
let _e351 = scC;
phi_4607_ = ((2f * _e347) / ((_e337 + sqrt(max(0f, ((_e337 * _e337) - ((4f * _e351) * _e347))))) + 0.00001f));
}
let _e361 = phi_4607_;
return _e361;
}
let _e362 = scC;
let _e363 = (1f + _e362);
let _e365 = scC;
let _e367 = (*r_1);
let _e368 = scR;
let _e377 = scC;
return ((_e363 - sqrt(max(0f, ((_e363 * _e363) - ((4f * _e365) * clamp(((_e367 / _e368) - 0.03f), 0f, 1f)))))) / (2f * _e377));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e337 = (*p_2);
let _e338 = floor(_e337);
let _e339 = (*p_2);
let _e340 = fract(_e339);
f = ((_e340 * _e340) * (vec2<f32>(3f, 3f) - (_e340 * 2f)));
param_7 = _e338;
let _e345 = hash21_f((&param_7));
param_8 = (_e338 + vec2<f32>(1f, 0f));
let _e347 = hash21_f((&param_8));
let _e349 = f[0u];
param_9 = (_e338 + vec2<f32>(0f, 1f));
let _e352 = hash21_f((&param_9));
param_10 = (_e338 + vec2<f32>(1f, 1f));
let _e354 = hash21_f((&param_10));
let _e355 = f[0u];
let _e358 = f[1u];
return mix(mix(_e345, _e347, _e349), mix(_e352, _e354, _e355), _e358);
}
fn scGround_f(p_3: ptr<function, vec2<f32>>, was: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
var param_11: vec2<f32>;
let _e337 = given.uOwn[3i];
if (_e337 < 0f) {
let _e339 = (*was);
let _e342 = given.uKind[0i];
let _e343 = (*lit);
let _e348 = scTooth;
let _e351 = (*p_3);
param_11 = ((_e351 * 7f) + vec2<f32>(3f, 3f));
let _e354 = noise_f((&param_11));
return mix(_e339, ((_e342 * (0.42f + (0.62f * smoothstep(0.05f, 0.9f, _e343)))) * ((1f + (0.09f * _e348)) + (0.12f * (_e354 - 0.5f)))), vec3(-(_e337)));
}
let _e363 = given.uVar;
if (_e363 < 0.5f) {
let _e365 = (*was);
let _e368 = given.uKind[1i];
let _e371 = (*lit);
let _e374 = scTooth;
return mix(_e365, (vec3<f32>(0.018f, 0.02f, 0.028f) + (((vec3<f32>(0.02f, 0.02f, 0.02f) + (_e368 * 0.06f)) * smoothstep(0.2f, 1f, _e371)) * (1f + (0.5f * _e374)))), vec3(_e337));
}
let _e381 = (*was);
let _e382 = (*lit);
let _e386 = scTooth;
return mix(_e381, (mix(vec3<f32>(0.8f, 0.755f, 0.685f), vec3<f32>(0.975f, 0.955f, 0.91f), vec3(smoothstep(0.08f, 0.72f, _e382))) * (1f + (0.05f * _e386))), vec3(_e337));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e332 = (*a);
let _e333 = cos(_e332);
let _e334 = (*a);
let _e335 = sin(_e334);
return mat2x2<f32>(vec2<f32>(_e333, -(_e335)), vec2<f32>(_e335, _e333));
}
fn scPaper_f(p_4: ptr<function, vec2<f32>>, sheet_1: ptr<function, vec3<f32>>, rough: ptr<function, f32>) -> vec3<f32> {
var param_12: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e338 = (*p_4);
param_12 = (_e338 * 210f);
let _e340 = noise_f((&param_12));
let _e341 = (_e340 - 0.5f);
param_13 = 0.7f;
let _e342 = rot_f((&param_13));
let _e343 = (*p_4);
param_14 = ((_e342 * _e343) * vec2<f32>(46f, 60f));
let _e346 = noise_f((&param_14));
let _e349 = (*p_4)[0u];
let _e353 = (*p_4)[1u];
let _e360 = (*p_4)[1u];
let _e362 = (*p_4)[0u];
scTooth = _e341;
let _e367 = (*p_4);
param_15 = ((_e367 * 210f) + vec2<f32>(0.6f, -0.8f));
let _e370 = noise_f((&param_15));
let _e373 = (*sheet_1);
let _e374 = (*rough);
return (_e373 * ((1f + (_e374 * (((0.55f * ((_e370 - 0.5f) - _e341)) + (0.25f * _e341)) + (0.35f * (_e346 - 0.5f))))) + (0.03f * ((0.5f * sin((((_e349 * 5.1f) + 1f) + (1.3f * sin((_e353 * 4.3f)))))) * sin(((_e360 * 6.7f) + (_e362 * 2f)))))));
}
fn scEye_f(q_2: ptr<function, vec2<f32>>, R: ptr<function, f32>) -> vec4<f32> {
var o: vec4<f32>;
let _e334 = (*q_2);
o = vec4<f32>(_e334.x, _e334.y, 1f, 1f);
let _e340 = given.uOwn[5i];
if (_e340 > 0f) {
let _e342 = (1.12f * _e340);
let _e344 = sin(_e342);
let _e346 = (*q_2)[1u];
let _e349 = (*q_2)[1u];
let _e353 = ((_e346 * 1.25f) / max(((1.25f * cos(_e342)) - (_e349 * _e344)), 0.05f));
let _e356 = ((1.25f + (_e353 * _e344)) * 0.8f);
let _e358 = (*q_2)[0u];
o = vec4<f32>((_e358 * _e356), _e353, _e356, 1f);
}
if (_e340 < 0f) {
let _e362 = -(_e340);
let _e364 = (0.42f / max(_e362, 0.0001f));
let _e365 = (*q_2);
let _e366 = length(_e365);
let _e368 = min((_e366 / _e364), 1f);
let _e372 = sqrt(max((1f - (_e368 * _e368)), 0f));
let _e373 = (*R);
let _e375 = mix(1f, (_e373 * 1.58f), _e362);
let _e376 = (*q_2);
let _e386 = (((_e376 / vec2(max(_e366, 0.00001f))) * _e375) * ((_e364 * asin(_e368)) + max((_e366 - _e364), 0f)));
o[0u] = _e386.x;
o[1u] = _e386.y;
o[2u] = min((_e375 / max(_e372, 0.12f)), 5f);
let _e395 = (*q_2);
let _e397 = (_e395 / vec2(_e364));
o[3u] = mix(1f, (0.16f + (1.05f * clamp(dot(vec3<f32>(_e397.x, _e397.y, _e372), vec3<f32>(-0.448f, 0.539f, 0.58f)), 0f, 1f))), _e362);
}
let _e407 = o;
return _e407;
}
fn scArms_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_3: vec2<f32>;
var eye_1: vec4<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec3<f32>;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var m_1: vec4<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var m_2: vec4<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec2<f32>;
var param_54: vec4<f32>;
var phi_4834_: vec2<f32>;
var phi_4893_: vec3<f32>;
var phi_4838_: f32;
var phi_4835_: f32;
var phi_2910_: bool;
var phi_4922_: f32;
var phi_3056_: bool;
var phi_4840_: i32;
var phi_4858_: vec3<f32>;
var phi_4846_: f32;
var phi_4842_: i32;
var phi_4924_: f32;
var phi_4925_: f32;
var phi_4926_: f32;
var phi_4927_: f32;
var phi_4928_: f32;
var phi_4929_: f32;
var phi_4930_: vec3<f32>;
var phi_4941_: f32;
var phi_4940_: vec3<f32>;
var phi_4960_: vec3<f32>;
var phi_4951_: f32;
var phi_4843_: vec3<f32>;
var phi_4850_: vec3<f32>;
var local: f32;
var phi_4853_: f32;
var phi_4851_: vec3<f32>;
var local_1: vec3<f32>;
var phi_4866_: f32;
var phi_4868_: i32;
var phi_4876_: vec3<f32>;
var phi_4875_: i32;
var phi_4894_: f32;
var phi_4896_: f32;
var phi_4897_: f32;
var phi_4899_: vec3<f32>;
var phi_4905_: vec3<f32>;
var phi_4970_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
let _e377 = given.uRes[0u];
let _e380 = given.uRes[1u];
let _e385 = vec2<f32>((-0.3f * min(((_e377 / _e380) * 0.56179774f), 1.3f)), -0.16f);
scR = 0.8f;
let _e387 = given.uLow;
scC = (0.3f - (0.05f * _e387));
let _e392 = given.uOwn[5i];
let _e393 = (_e392 != 0f);
phi_4834_ = _e385;
if _e393 {
phi_4834_ = (_e385 * (1f - abs(_e392)));
}
let _e398 = phi_4834_;
let _e399 = (*p_5);
let _e400 = (_e399 - _e398);
q_3 = _e400;
eye_1 = vec4<f32>(_e400.x, _e400.y, 1f, 1f);
if _e393 {
let _e404 = q_3;
param_16 = _e404;
let _e405 = scR;
param_17 = _e405;
let _e406 = scEye_f((&param_16), (&param_17));
eye_1 = _e406;
q_3 = _e406.xy;
let _e409 = eye_1[2u];
let _e410 = scPx;
scPx = (_e410 * _e409);
}
let _e412 = q_3;
let _e413 = length(_e412);
let _e414 = (_e413 + 0.00001f);
let _e415 = (*p_5);
let _e418 = (0.5f + (0.5f * dot(_e415, vec2<f32>(-0.5f, 0.62f))));
let _e422 = (*p_5);
param_18 = _e422;
param_19 = mix(vec3<f32>(0.078f, 0.083f, 0.094f), vec3<f32>(0.245f, 0.235f, 0.228f), vec3(smoothstep(0.08f, 0.95f, _e418)));
param_20 = 0.22f;
let _e423 = scPaper_f((&param_18), (&param_19), (&param_20));
let _e426 = given.uOwn[3i];
phi_4893_ = _e423;
if (_e426 != 0f) {
let _e428 = (*p_5);
param_21 = _e428;
param_22 = _e423;
param_23 = _e418;
let _e429 = scGround_f((&param_21), (&param_22), (&param_23));
phi_4893_ = _e429;
}
let _e431 = phi_4893_;
let _e434 = given.uOwn[4i];
let _e435 = max(_e434, 0f);
let _e436 = max(_e426, 0f);
let _e439 = given.uOwn[1i];
let _e440 = max(_e439, 0f);
let _e442 = max(-(_e439), 0f);
let _e444 = max(-(_e434), 0f);
let _e446 = max(-(_e426), 0f);
let _e447 = scR;
let _e449 = (0.625f / _e447);
let _e452 = given.uOwn[2i];
phi_4838_ = _e449;
if (_e452 < 0f) {
phi_4838_ = (_e449 * (1f + (0.97f * _e452)));
}
let _e458 = phi_4838_;
let _e461 = given.uOwn[7i];
if (_e461 == 0f) {
phi_4835_ = 1f;
} else {
phi_4835_ = exp2((_e461 * 1.3f));
}
let _e466 = phi_4835_;
let _e467 = (_e439 != 0f);
phi_2910_ = _e467;
if !(_e467) {
phi_2910_ = (_e461 > 0f);
}
let _e471 = phi_2910_;
let _e472 = (_e435 > 0f);
phi_4922_ = 0.024f;
if (_e471 || _e472) {
let _e478 = scN;
param_24 = _e414;
let _e482 = scRowAt_f((&param_24));
let _e494 = scPx;
let _e497 = scHole;
phi_4922_ = min(max(select(0.024f, 0.004f, ((max(_e440, clamp((_e497 * 1.6f), 0f, 1f)) > 0.5f) || (_e436 > 0.5f))), ((((((0.002f * _e466) + ((((_e440 * 0.06f) * min(_e466, 1.4f)) * sqrt((90f / _e478))) * (0.15f + min(1f, (_e482 + (0.6f * _e440)))))) + ((_e442 * 0.0105f) * _e466)) + (_e435 * 0.03f)) + (2f * _e494)) / max(((6.2831855f * _e414) * sqrt((1f - min((((_e414 * _e458) * _e414) * _e458), 0.81f)))), 0.001f))), 0.12f);
}
let _e518 = phi_4922_;
let _e520 = min((_e414 * _e458), 0.9f);
let _e521 = asin(_e520);
let _e526 = q_3[1u];
let _e528 = q_3[0u];
let _e533 = scLean;
let _e534 = (((atan2(_e526, (_e528 + 0.00001f)) - _e521) * 0.15915494f) - _e533);
let _e536 = scLean;
let _e543 = sin((((6.2831855f * (_e534 + _e536)) + (2f * _e521)) - 2.2f));
let _e546 = (0.42f + ((0.58f * _e543) * _e543));
let _e549 = scPx;
let _e550 = (0.7f * _e549);
param_25 = (_e413 + -0.019989999f);
let _e552 = scRowAt_f((&param_25));
let _e553 = scN;
let _e558 = scHole;
let _e559 = (_e558 > 0f);
phi_3056_ = _e559;
if _e559 {
let _e560 = scR;
let _e561 = scHole;
phi_3056_ = (_e414 < ((_e560 * (0.03f + _e561)) * 0.72f));
}
let _e567 = phi_3056_;
phi_4840_ = i32(max(1f, floor((_e552 * _e553))));
if _e567 {
let _e568 = scN;
phi_4840_ = (i32(_e568) + 1i);
}
let _e572 = phi_4840_;
phi_4858_ = _e431;
phi_4846_ = 0f;
phi_4842_ = _e572;
loop {
let _e574 = phi_4858_;
let _e576 = phi_4846_;
let _e578 = phi_4842_;
local = _e576;
local_3 = _e576;
local_1 = _e574;
let _e579 = scN;
if (_e578 <= i32(_e579)) {
let _e582 = f32(_e578);
let _e583 = scN;
let _e584 = (_e582 / _e583);
param_26 = _e584;
let _e585 = scOut_f((&param_26));
let _e586 = (_e585 * _e458);
if (_e414 > _e585) {
phi_4960_ = _e574;
phi_4951_ = _e576;
continue;
}
let _e588 = scTurn;
let _e602 = (fract(((_e534 - ((_e582 * _e588) - ((_e586 * (1f + ((_e586 * _e586) * (0.1667f + ((0.082f * _e586) * _e586))))) * 0.15915494f))) + 0.5f)) - 0.5f);
let _e603 = abs(_e602);
if (_e603 > _e518) {
phi_4960_ = _e574;
phi_4951_ = _e576;
continue;
}
let _e605 = (_e414 / _e585);
let _e606 = (_e603 * ((6.2831855f * _e414) * sqrt((1f - (_e520 * _e520)))));
let _e609 = max((1f - (_e603 * 41.6f)), 0f);
let _e610 = (_e605 * _e605);
let _e618 = (_e576 + (((_e609 * _e609) * _e610) * (1f - (((_e610 * _e610) * _e610) * _e610))));
let _e621 = given.uTone;
let _e624 = (mix(0.0006f, 0.0017f, _e610) * (0.8f + (0.4f * _e621)));
phi_4924_ = _e624;
if (_e461 != 0f) {
phi_4924_ = (_e624 * _e466);
}
let _e628 = phi_4924_;
let _e629 = (_e440 > 0f);
phi_4925_ = _e628;
if _e629 {
param_27 = _e584;
let _e637 = band_f((&param_27));
let _e643 = scN;
phi_4925_ = (_e628 + (((((_e440 * (0.006f + (0.034f * _e584))) * sin((3.1415927f * sqrt(_e605)))) * (1f + (0.5f * _e637))) * min(_e466, 1.4f)) * sqrt((90f / _e643))));
}
let _e649 = phi_4925_;
let _e650 = scPx;
let _e652 = max(_e649, (0.6f * _e650));
let _e658 = (((1f - smoothstep((_e652 - _e550), (_e652 + _e550), _e606)) * _e649) / _e652);
phi_4926_ = _e658;
if (_e629 && (_e444 > 0f)) {
phi_4926_ = (_e658 * (1f - ((_e444 * 0.93f) * (1f - smoothstep((_e549 * -0.7f), _e550, ((_e606 - _e652) + 0.0024f))))));
}
let _e671 = phi_4926_;
phi_4927_ = _e671;
if (_e442 > 0f) {
let _e675 = given.uTime;
param_28 = _e584;
let _e684 = band_f((&param_28));
let _e687 = (((0.0022f + (0.004f * _e610)) * _e466) * (0.8f + (0.9f * _e684)));
phi_4927_ = mix(_e671, (1f - smoothstep((_e687 - _e550), (_e687 + _e550), length(vec2<f32>(((fract(((_e414 * 30f) - (_e675 * 0.015000001f))) - 0.5f) * 0.033333335f), _e606)))), _e442);
}
let _e697 = phi_4927_;
let _e698 = scHole;
phi_4928_ = _e697;
if (_e698 > 0f) {
let _e700 = scR;
let _e701 = scHole;
phi_4928_ = (_e697 * smoothstep(0.75f, 1f, (_e414 / (_e700 * (0.03f + _e701)))));
}
let _e708 = phi_4928_;
phi_4929_ = _e708;
if _e472 {
let _e711 = (_e606 / (0.004f + (0.008f * _e466)));
phi_4929_ = max(_e708, (((_e435 * 0.22f) * exp((-(_e711) * _e711))) * step(_e606, 0.08f)));
}
let _e721 = phi_4929_;
if (_e721 < 0.01f) {
phi_4960_ = _e574;
phi_4951_ = _e618;
continue;
}
param_29 = _e584;
let _e723 = scRow_f((&param_29));
m_1 = _e723;
let _e724 = _e723.xyz;
let _e728 = m_1[3u];
let _e731 = mix(vec3<f32>(0.95f, 0.92f, 0.85f), ((_e724 * 1.15f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.75f * _e728)));
let _e732 = scDyed;
phi_4941_ = _e721;
phi_4940_ = _e731;
if (_e732 > 0f) {
param_30 = _e582;
param_31 = _e584;
let _e734 = scDye_f((&param_30), (&param_31));
let _e735 = m_1[3u];
let _e741 = scDyed;
let _e743 = mix(_e731, (mix(_e734, _e724, vec3((0.5f * _e735))) * mix(1.1f, 0.75f, _e436)), vec3(_e741));
phi_4930_ = _e743;
if _e629 {
phi_4930_ = (_e743 * (1f + (_e440 * (((((0.42f * sign(_e602)) * smoothstep(0f, 0.004f, _e606)) * -0.6f) + (0.25f * (_e605 - 0.5f))) + (0.3f * (1f - smoothstep(0f, 0.003f, _e606)))))));
}
let _e760 = phi_4930_;
let _e763 = given.uKind[4i];
param_32 = _e584;
let _e764 = scHit_f((&param_32));
param_33 = _e584;
let _e767 = scCue_f((&param_33));
phi_4941_ = (_e721 * (1f + (0.5f * max(_e436, _e440))));
phi_4940_ = (mix(_e760, _e763, vec3(_e764)) * (1f + (0.35f * _e767)));
}
let _e776 = phi_4941_;
let _e778 = phi_4940_;
let _e783 = given.uEnergy;
param_34 = _e584;
let _e785 = band_f((&param_34));
let _e788 = m_1[3u];
param_35 = _e584;
let _e791 = scHit_f((&param_35));
param_36 = _e584;
let _e793 = scCue_f((&param_36));
phi_4960_ = mix(_e574, _e778, vec3(clamp((((_e776 * smoothstep(0.02f, 0.9f, _e605)) * _e546) * ((((0.85f + ((0.4f + _e783) * _e785)) + (0.6f * _e788)) + _e791) + _e793)), 0f, 1f)));
phi_4951_ = _e618;
continue;
} else {
break;
}
continuing {
let _e800 = phi_4960_;
let _e802 = phi_4951_;
phi_4858_ = _e800;
phi_4846_ = _e802;
phi_4842_ = (_e578 + 1i);
}
}
param_37 = _e414;
let _e804 = scRowAt_f((&param_37));
let _e807 = given.uKind[4i];
param_38 = _e804;
let _e809 = scHit_f((&param_38));
param_39 = _e804;
let _e812 = scCue_f((&param_39));
let _e814 = ((vec3<f32>(0.1f, 0.095f, 0.085f) + ((_e807 * 0.55f) * _e809)) + (vec3<f32>(0.4f, 0.36f, 0.28f) * _e812));
phi_4843_ = _e814;
if (_e436 > 0f) {
phi_4843_ = (_e814 * (1f - (1.5f * _e436)));
}
let _e820 = phi_4843_;
phi_4850_ = _e820;
if _e472 {
param_40 = (4f * (1f - _e804));
let _e824 = kindColour_f((&param_40));
phi_4850_ = (_e820 + (_e824 * (_e435 * 0.12f)));
}
let _e828 = phi_4850_;
let _e829 = (_e440 > 0f);
let _e830 = scHole;
let _e1056 = local_3;
phi_4853_ = _e1056;
if (_e829 || (_e830 > 0f)) {
let _e834 = scHole;
let _e840 = local;
phi_4853_ = (_e840 * (1f - max((0.8f * _e440), clamp((_e834 * 1.6f), 0f, 1f))));
}
let _e843 = phi_4853_;
phi_4851_ = _e828;
if (_e446 > 0f) {
phi_4851_ = (_e828 * (1f - (0.6f * _e446)));
}
let _e849 = phi_4851_;
let _e856 = given.uSpace;
let _e861 = local_1;
phi_4866_ = 0.02f;
if ((_e461 > 0f) || _e472) {
phi_4866_ = (((0.004f + ((0.016f * _e466) * _e466)) * (1f + (1.2f * _e435))) + (0.01f * _e435));
}
let _e874 = phi_4866_;
phi_4868_ = _e572;
if (_e874 > 0.02f) {
param_41 = (_e414 - _e874);
let _e877 = scRowAt_f((&param_41));
let _e878 = scN;
phi_4868_ = i32(max(1f, floor((_e877 * _e878))));
}
let _e884 = phi_4868_;
let _e885 = scN;
param_42 = (_e414 + _e874);
let _e887 = scRowAt_f((&param_42));
let _e888 = scN;
phi_4876_ = (_e861 + (((_e849 * (_e843 / (1f + (0.12f * _e843)))) * _e546) * (0.4f + (0.4f * _e856))));
phi_4875_ = _e884;
loop {
let _e894 = phi_4876_;
let _e896 = phi_4875_;
local_2 = _e894;
if (_e896 <= i32(min(_e885, ceil((_e887 * _e888))))) {
let _e898 = f32(_e896);
let _e899 = scN;
let _e900 = (_e898 / _e899);
param_43 = _e898;
let _e901 = scAngle_f((&param_43));
let _e902 = q_3;
param_44 = _e900;
let _e903 = scOut_f((&param_44));
let _e908 = (_e902 - (vec2<f32>(cos(_e901), sin(_e901)) * _e903));
param_45 = _e900;
let _e909 = band_f((&param_45));
param_46 = _e900;
let _e910 = scHit_f((&param_46));
param_47 = _e898;
let _e918 = scKey_f((&param_47));
let _e920 = ((((0.0024f + (0.0055f * _e900)) * (0.8f + (0.9f * _e909))) + (0.005f * _e910)) + (0.004f * _e918));
let _e921 = length(_e908);
phi_4894_ = _e920;
if ((_e461 != 0f) || _e829) {
phi_4894_ = (_e920 * ((_e466 * _e466) * (1f - (0.6f * _e440))));
}
let _e930 = phi_4894_;
let _e931 = scPx;
let _e933 = scPx;
let _e934 = (_e921 - _e930);
let _e936 = (1f - smoothstep(-(_e931), _e933, _e934));
phi_4896_ = _e936;
if (_e444 > 0f) {
let _e938 = scPx;
let _e940 = scPx;
phi_4896_ = (_e936 * (1f - (_e444 * (1f - smoothstep(-(_e938), _e940, (_e934 + max(0.0018f, (0.16f * _e930))))))));
}
let _e950 = phi_4896_;
phi_4897_ = _e950;
if _e472 {
let _e953 = (_e921 / ((_e930 * 2.4f) + 0.004f));
phi_4897_ = max(_e950, ((_e435 * 0.5f) * exp((-(_e953) * _e953))));
}
let _e961 = phi_4897_;
if (_e961 < 0.004f) {
phi_4970_ = _e894;
continue;
}
param_48 = _e900;
let _e963 = scRow_f((&param_48));
m_2 = _e963;
let _e964 = _e963.xyz;
let _e968 = m_2[3u];
let _e971 = mix(vec3<f32>(0.95f, 0.92f, 0.85f), ((_e964 * 1.15f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.75f * _e968)));
let _e972 = scDyed;
phi_4899_ = _e971;
if (_e972 > 0f) {
param_49 = _e898;
param_50 = _e900;
let _e974 = scDye_f((&param_49), (&param_50));
let _e975 = m_2[3u];
let _e988 = scDyed;
phi_4899_ = mix(_e971, mix((mix(_e974, _e964, vec3((0.5f * _e975))) * mix(1.15f, 0.8f, _e436)), vec3<f32>(1f, 0.97f, 0.9f), vec3(((0.55f * _e435) * clamp((1f - (_e921 / _e930)), 0f, 1f)))), vec3(_e988));
}
let _e992 = phi_4899_;
let _e993 = scHole;
phi_4905_ = _e992;
if (_e993 > 0f) {
let _e997 = given.uKind[3i];
let _e1001 = scDyed;
let _e1002 = scHole;
phi_4905_ = mix(_e992, (_e997 * (0.9f + (0.5f * _e909))), vec3((_e1001 * min(1f, (_e1002 * 3f)))));
}
let _e1009 = phi_4905_;
phi_4970_ = mix(_e894, (_e1009 * ((0.75f + ((0.25f * dot((_e908 / vec2(_e930)), vec2<f32>(-0.6f, 0.8f))) * (1f - _e435))) + (0.25f * _e435))), vec3(_e961));
continue;
} else {
break;
}
continuing {
let _e1023 = phi_4970_;
phi_4876_ = _e1023;
phi_4875_ = (_e896 + 1i);
}
}
let _e1026 = local_2;
param_51 = _e1026;
param_52 = _e431;
param_53 = _e400;
let _e1027 = eye_1;
param_54 = _e1027;
let _e1028 = scRound_f((&param_51), (&param_52), (&param_53), (&param_54));
return _e1028;
}
fn scForm_f(d: ptr<function, vec2<f32>>, e: ptr<function, vec2<f32>>, rad: ptr<function, f32>) -> f32 {
var a_1: vec2<f32>;
var phi_4608_: f32;
var phi_4609_: f32;
let _e335 = (*d);
let _e336 = (*e);
let _e338 = (*d);
let _e340 = (*e)[1u];
let _e343 = (*e)[0u];
let _e347 = (*rad);
let _e349 = (vec2<f32>(dot(_e335, _e336), dot(_e338, vec2<f32>(-(_e340), _e343))) / vec2(_e347));
a_1 = _e349;
let _e350 = length(_e349);
let _e353 = given.uOwn[1i];
phi_4608_ = _e350;
if (_e353 > 0f) {
let _e356 = a_1[0u];
let _e359 = (_e356 / (1f + (1.1f * _e353)));
let _e362 = a_1[1u];
let _e363 = a_1[1u];
phi_4608_ = mix(_e350, ((_e359 * _e359) + sqrt((((_e362 * _e363) * 1.7f) + 0.002f))), _e353);
}
let _e371 = phi_4608_;
phi_4609_ = _e371;
if (_e353 < 0f) {
let _e374 = ((_e349 * _e349) * 1.15f);
phi_4609_ = mix(_e371, sqrt(sqrt(dot((_e374 * _e374), vec2<f32>(1f, 1f)))), -(_e353));
}
let _e382 = phi_4609_;
let _e383 = (*rad);
return (_e382 * _e383);
}
fn scBead_f(col_1: ptr<function, vec3<f32>>, sheet_2: ptr<function, vec3<f32>>, d_1: ptr<function, vec2<f32>>, way: ptr<function, vec2<f32>>, n_4: ptr<function, f32>, x_6: ptr<function, f32>, rad_1: ptr<function, f32>, y: ptr<function, f32>, cue: ptr<function, f32>) -> vec3<f32> {
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: f32;
var m_3: vec4<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var a_2: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var phi_884_: bool;
var phi_892_: bool;
var phi_936_: bool;
var phi_4610_: vec3<f32>;
var phi_4621_: f32;
var phi_4625_: f32;
var phi_4624_: vec2<f32>;
var phi_4626_: f32;
var phi_1426_: bool;
var phi_1433_: bool;
var phi_4633_: f32;
var phi_4639_: f32;
var phi_4644_: vec3<f32>;
var phi_4653_: vec3<f32>;
var phi_4654_: f32;
var phi_4652_: vec3<f32>;
let _e364 = (*d_1);
let _e365 = length(_e364);
let _e366 = scDyed;
let _e367 = (_e366 > 0f);
phi_884_ = _e367;
if _e367 {
let _e370 = given.uOwn[4i];
phi_884_ = (_e370 <= 0f);
}
let _e373 = phi_884_;
phi_892_ = _e373;
if _e373 {
let _e374 = (*y);
let _e375 = (*cue);
phi_892_ = (max(_e374, _e375) < 0.01f);
}
let _e379 = phi_892_;
if _e379 {
let _e380 = (*d_1);
let _e381 = (*rad_1);
let _e384 = given.uSpace;
let _e388 = (_e380 + ((vec2<f32>(-0.64f, 0.77f) * _e381) * (0.42f + (0.35f * _e384))));
let _e389 = (*d_1);
param_55 = _e389;
let _e390 = (*way);
param_56 = _e390;
let _e391 = (*rad_1);
param_57 = _e391;
let _e392 = scForm_f((&param_55), (&param_56), (&param_57));
param_58 = _e388;
let _e393 = (*way);
param_59 = _e393;
let _e394 = (*rad_1);
param_60 = _e394;
let _e395 = scForm_f((&param_58), (&param_59), (&param_60));
let _e398 = (*rad_1);
let _e400 = (min(_e392, (_e395 * 0.6666667f)) > (_e398 * 1.06f));
phi_936_ = _e400;
if _e400 {
let _e402 = (*rad_1);
phi_936_ = (length(_e388) > (_e402 * 1.5f));
}
let _e406 = phi_936_;
if _e406 {
let _e407 = (*col_1);
return _e407;
}
}
let _e408 = (*n_4);
param_61 = (_e408 + 0.5f);
let _e410 = hash11_f((&param_61));
let _e412 = fract((_e410 * 7.31f));
let _e413 = (*x_6);
param_62 = _e413;
let _e414 = scRow_f((&param_62));
m_3 = _e414;
let _e415 = (*x_6);
let _e422 = mix(vec3<f32>(0.13f, 0.15f, 0.22f), vec3<f32>(0.32f, 0.19f, 0.13f), vec3((1f - smoothstep(0f, 0.5f, ((_e415 + (0.5f * _e412)) - 0.2f)))));
let _e423 = scDyed;
phi_4610_ = _e422;
if (_e423 > 0f) {
let _e425 = (*n_4);
param_63 = _e425;
let _e426 = (*x_6);
param_64 = _e426;
let _e427 = scDye_f((&param_63), (&param_64));
let _e430 = given.uKind[4i];
let _e431 = (*y);
let _e436 = scDyed;
phi_4610_ = mix(_e422, (mix(_e427, _e430, vec3((0.3f * _e431))) * 0.92f), vec3(_e436));
}
let _e440 = phi_4610_;
let _e441 = _e414.xyz;
let _e445 = m_3[3u];
let _e447 = scDyed;
let _e452 = mix(_e440, (_e441 * sqrt(_e441)), vec3(((0.92f * _e445) * (1f - (0.35f * _e447)))));
let _e453 = m_3[3u];
let _e456 = (*y);
let _e459 = clamp(((0.25f + (0.75f * _e453)) + (0.4f * _e456)), 0f, 1f);
let _e460 = (*y);
let _e461 = (*cue);
let _e463 = max(_e460, (0.8f * _e461));
if (_e463 > 0.01f) {
let _e465 = (*rad_1);
let _e468 = (_e365 / ((_e465 * 2f) + 0.012f));
let _e471 = given.uKind[4i];
let _e474 = (*cue);
let _e475 = (*y);
let _e488 = (*col_1);
(*col_1) = (_e488 * mix(vec3<f32>(1f, 1f, 1f), mix(mix(_e471, (_e452 + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(0.35f, 0.36f, 0.45f), vec3(clamp((_e474 - _e475), 0f, 1f))), vec3(((0.42f * _e463) * exp(((-(_e468) * _e468) * 2.6f))))));
}
let _e490 = (*d_1);
let _e491 = (*rad_1);
let _e494 = given.uSpace;
let _e499 = (_e490 + ((vec2<f32>(-0.64f, 0.77f) * _e491) * (0.42f + ((0.35f * _e494) * _e459))));
let _e501 = (*rad_1);
let _e505 = given.uOwn[1i];
let _e506 = (_e505 != 0f);
phi_4621_ = (length(_e499) / _e501);
if _e506 {
param_65 = _e499;
let _e507 = (*way);
param_66 = _e507;
let _e508 = (*rad_1);
param_67 = _e508;
let _e509 = scForm_f((&param_65), (&param_66), (&param_67));
let _e510 = (*rad_1);
phi_4621_ = (_e509 / _e510);
}
let _e513 = phi_4621_;
let _e516 = given.uOwn[4i];
let _e517 = (_e516 > 0f);
if _e517 {
let _e518 = (*rad_1);
let _e521 = (_e365 / ((_e518 * 2.6f) + 0.006f));
let _e522 = m_3[3u];
let _e525 = (*x_6);
param_68 = _e525;
let _e526 = band_f((&param_68));
let _e529 = (*y);
let _e531 = (*cue);
let _e544 = given.uOwn[3i];
let _e548 = (*col_1);
(*col_1) = (_e548 + ((((_e452 * ((((0.16f + (0.75f * _e522)) + (0.5f * _e526)) + _e529) + _e531)) * _e516) * max((exp(((-(_e521) * _e521) * 2.2f)) - 0.06f), 0f)) * mix(0.16f, 0.55f, max(_e544, 0f))));
}
let _e551 = (1f - abs(_e516));
let _e562 = (*col_1);
(*col_1) = (_e562 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.585f, 0.6f), vec3((((1f - smoothstep(0.55f, (1.4f + (0.2f * _e494)), _e513)) * (0.45f + (0.55f * _e459))) * _e551))));
let _e567 = m_3[3u];
let _e569 = (*rad_1);
let _e574 = (*rad_1);
let _e580 = (*col_1);
(*col_1) = (_e580 + ((((((_e452 + vec3<f32>(0.06f, 0.06f, 0.06f)) * 0.42f) * _e459) * _e567) * (1f - smoothstep(0.1f, 0.85f, (length((_e499 + ((vec2<f32>(-0.64f, 0.77f) * _e569) * 0.34f))) / _e574)))) * _e551));
let _e582 = (*d_1);
let _e583 = (*rad_1);
let _e585 = (_e582 / vec2(_e583));
phi_4625_ = _e365;
phi_4624_ = _e585;
if _e506 {
let _e586 = (*d_1);
param_69 = _e586;
let _e587 = (*way);
param_70 = _e587;
let _e588 = (*rad_1);
param_71 = _e588;
let _e589 = scForm_f((&param_69), (&param_70), (&param_71));
phi_4625_ = _e589;
phi_4624_ = (_e585 * (_e589 / max(_e365, 0.00001f)));
}
let _e594 = phi_4625_;
let _e596 = phi_4624_;
let _e602 = (*rad_1);
let _e605 = (dot(_e596, normalize(vec2<f32>((_e410 - 0.503f), (_e412 - 0.4f)))) / max((_e594 / _e602), 0.0001f));
let _e616 = ((1f + (0.024f * (((2f * _e605) * _e605) - 1f))) + ((0.014f * _e605) * (((4f * _e605) * _e605) - 3f)));
let _e617 = scPx;
let _e619 = scPx;
let _e620 = (*rad_1);
let _e623 = smoothstep(-(_e617), _e619, ((_e620 * _e616) - _e594));
let _e624 = (_e516 < 0f);
phi_4626_ = _e623;
if _e624 {
let _e625 = scPx;
let _e627 = scPx;
let _e628 = (*rad_1);
let _e631 = (*rad_1);
let _e635 = scPx;
phi_4626_ = (_e623 * (1f + (_e516 * (1f - smoothstep(-(_e625), _e627, ((_e594 - (_e628 * _e616)) + max(((0.1f * _e631) * (0.6f + _e459)), (1.6f * _e635))))))));
}
let _e645 = phi_4626_;
if (_e645 <= 0f) {
let _e647 = (*col_1);
return _e647;
}
let _e648 = (*rad_1);
let _e651 = clamp((_e594 / (_e648 * _e616)), 0f, 1f);
let _e652 = dot(_e596, vec2<f32>(0.64f, -0.77f));
let _e656 = given.uTone;
let _e660 = m_3[3u];
let _e663 = (*cue);
let _e666 = (*y);
let _e674 = scTooth;
let _e691 = (*col_1);
let _e692 = (*sheet_2);
let _e697 = (mix(_e691, _e692, vec3<f32>(0.5f, 0.5f, 0.5f)) * pow(max(_e452, vec3<f32>(0.012f, 0.012f, 0.012f)), vec3((((((((mix(0.5f, 1.5f, (_e412 * _e412)) + (0.3f * (_e656 - 0.5f))) + (0.3f * _e660)) + (1.1f * _e663)) + (0.5f * _e666)) * ((0.82f + (mix(0.42f, 0.3f, _e459) * smoothstep(0.62f, 0.95f, _e651))) + (mix(0.5f, 0.15f, _e459) * _e674))) * (1f - (((0.66f * _e459) * smoothstep(-0.1f, 0.8f, _e652)) * (1f - smoothstep(0.66f, 1f, _e651))))) + ((0.26f * _e459) * (1f - smoothstep(-0.95f, 0.2f, _e652)))))));
param_72 = 0.7f;
let _e699 = rot_f((&param_72));
let _e708 = (*rad_1);
let _e710 = (((1f - smoothstep(0.13f, 0.27f, length(((_e699 * (_e596 - vec2<f32>(-0.34f, 0.4f))) * vec2<f32>(1f, 1.5f))))) * smoothstep(0.3f, 0.8f, (_e459 + 0.1f))) * smoothstep(0.003f, 0.009f, _e708));
let _e713 = given.uOwn[3i];
let _e714 = (_e713 != 0f);
phi_1426_ = _e714;
if !(_e714) {
phi_1426_ = (_e516 != 0f);
}
let _e718 = phi_1426_;
phi_1433_ = _e718;
if !(_e718) {
phi_1433_ = _e506;
}
let _e721 = phi_1433_;
phi_4654_ = _e710;
phi_4652_ = _e697;
if _e721 {
let _e723 = (1f - (_e651 * _e651));
let _e731 = clamp(dot(vec3<f32>(_e596.x, _e596.y, (sqrt(max(_e723, 0f)) + 0.1f)), vec3<f32>(-0.4608f, 0.5544f, 0.62f)), 0f, 1f);
phi_4633_ = _e731;
if (_e505 > 0f) {
let _e733 = (*d_1);
let _e734 = (*way);
let _e736 = (*d_1);
let _e738 = (*way)[1u];
let _e741 = (*way)[0u];
let _e745 = (*rad_1);
a_2 = (vec2<f32>(dot(_e733, _e734), dot(_e736, vec2<f32>(-(_e738), _e741))) / vec2(_e745));
let _e749 = a_2[0u];
let _e752 = (*way);
let _e757 = a_2[1u];
let _e760 = a_2[1u];
let _e764 = (*way)[1u];
let _e766 = (*way)[0u];
phi_4633_ = mix(_e731, clamp((((0.62f + (0.3f * _e749)) + (0.35f * dot(_e752, vec2<f32>(-0.64f, 0.77f)))) - (((0.25f * sign(_e757)) * smoothstep(0f, 0.12f, abs(_e760))) * dot(vec2<f32>(-(_e764), _e766), vec2<f32>(-0.64f, 0.77f)))), 0f, 1f), _e505);
}
let _e774 = phi_4633_;
phi_4639_ = _e774;
if (_e505 < 0f) {
phi_4639_ = mix(_e774, (0.66f + ((0.5f * smoothstep(0.6f, 0.95f, _e651)) * dot(_e596, vec2<f32>(-0.64f, 0.77f)))), -(_e505));
}
let _e784 = phi_4639_;
let _e789 = m_3[3u];
let _e792 = (*x_6);
param_73 = _e792;
let _e793 = band_f((&param_73));
let _e796 = (*y);
let _e799 = (*cue);
let _e803 = scTooth;
let _e809 = abs(_e505);
let _e813 = mix(_e697, min((((_e452 * (0.2f + _e784)) * (((((0.72f + (0.35f * _e412)) + (0.5f * _e789)) + (0.35f * _e793)) + (0.5f * _e796)) + (0.4f * _e799))) * (1f + (0.1f * _e803))), vec3<f32>(0.97f, 0.97f, 0.97f)), vec3(max(abs(_e713), (0.85f * _e809))));
phi_4644_ = _e813;
if _e517 {
let _e817 = m_3[3u];
let _e820 = (*x_6);
param_74 = _e820;
let _e821 = band_f((&param_74));
let _e824 = (*y);
let _e827 = (*cue);
phi_4644_ = mix(_e813, (mix(_e452, vec3<f32>(1f, 0.97f, 0.9f), vec3((0.65f * _e723))) * ((((0.5f + (0.5f * _e817)) + (0.5f * _e821)) + (0.6f * _e824)) + (0.5f * _e827))), vec3(_e516));
}
let _e834 = phi_4644_;
phi_4653_ = _e834;
if _e624 {
let _e838 = m_3[3u];
let _e841 = (*y);
phi_4653_ = mix(_e834, ((_e452 * mix(0.75f, 1.3f, max(_e713, 0f))) * ((0.8f + (0.6f * _e838)) + _e841)), vec3(-(_e516)));
}
let _e848 = phi_4653_;
phi_4654_ = (_e710 * (_e551 * (1f - (0.75f * _e809))));
phi_4652_ = _e848;
}
let _e854 = phi_4654_;
let _e856 = phi_4652_;
let _e857 = (*n_4);
param_75 = _e857;
let _e858 = scKey_f((&param_75));
let _e862 = (*n_4);
param_76 = _e862;
let _e863 = scKey_f((&param_76));
let _e871 = (*col_1);
return mix(_e871, mix(_e856, mix(vec3<f32>(1f, 0.985f, 0.95f), vec3<f32>(1f, 0.86f, 0.5f), vec3(_e858)), vec3(max((0.82f * _e854), ((0.8f * _e863) * (1f - smoothstep(0.3f, 0.62f, _e651)))))), vec3((_e645 * 0.97f)));
}
fn scBeads_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_77: vec2<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec3<f32>;
var param_82: f32;
var q_4: vec2<f32>;
var eye_2: vec4<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec2<f32>;
var param_89: vec4<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var d_2: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: vec4<f32>;
var phi_4665_: vec2<f32>;
var phi_4663_: vec3<f32>;
var phi_4666_: f32;
var phi_2023_: bool;
var phi_2030_: bool;
var phi_2037_: bool;
var phi_2045_: bool;
var phi_4667_: f32;
var phi_4762_: f32;
var phi_4725_: f32;
var phi_4669_: f32;
var phi_4676_: f32;
var phi_4678_: vec3<f32>;
var phi_4677_: i32;
var phi_4688_: vec3<f32>;
var phi_4809_: vec3<f32>;
var phi_4693_: vec3<f32>;
var phi_4692_: vec3<f32>;
var phi_4691_: i32;
var phi_4710_: f32;
var phi_4719_: f32;
var phi_4739_: f32;
var phi_4737_: f32;
var phi_4740_: f32;
var phi_4741_: f32;
var phi_4747_: f32;
var phi_2674_: bool;
var phi_2699_: bool;
var phi_4774_: f32;
var phi_4811_: vec3<f32>;
var phi_4810_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e374 = given.uRes[0u];
let _e377 = given.uRes[1u];
let _e378 = (_e374 / _e377);
let _e385 = vec2<f32>((0.105f * min((_e378 * 0.56179774f), 1.3f)), -0.052f);
scR = (0.555f * min(1f, (0.45f + (0.5f * _e378))));
let _e388 = given.uLow;
scC = (0.42f - (0.06f * _e388));
let _e393 = given.uOwn[2i];
if (_e393 < 0f) {
let _e396 = scC;
scC = (_e396 + (1.15f * _e393));
}
let _e400 = given.uOwn[5i];
phi_4665_ = _e385;
if (_e400 < 0f) {
phi_4665_ = mix(_e385, vec2<f32>(0f, 0f), vec2(-(_e400)));
}
let _e406 = phi_4665_;
let _e407 = (*p_6);
let _e410 = (0.5f + (0.5f * dot(_e407, vec2<f32>(-0.5f, 0.62f))));
let _e414 = (*p_6);
param_77 = _e414;
param_78 = mix(vec3<f32>(0.8f, 0.755f, 0.685f), vec3<f32>(0.975f, 0.955f, 0.91f), vec3(smoothstep(0.08f, 0.72f, _e410)));
param_79 = 0.07f;
let _e415 = scPaper_f((&param_77), (&param_78), (&param_79));
let _e418 = given.uOwn[3i];
phi_4663_ = _e415;
if (_e418 != 0f) {
let _e420 = (*p_6);
param_80 = _e420;
param_81 = _e415;
param_82 = _e410;
let _e421 = scGround_f((&param_80), (&param_81), (&param_82));
phi_4663_ = _e421;
}
let _e423 = phi_4663_;
let _e424 = (*p_6);
let _e425 = (_e424 - _e406);
q_4 = _e425;
eye_2 = vec4<f32>(_e425.x, _e425.y, 1f, 1f);
if (_e400 != 0f) {
let _e430 = q_4;
param_83 = _e430;
let _e431 = scR;
param_84 = _e431;
let _e432 = scEye_f((&param_83), (&param_84));
eye_2 = _e432;
q_4 = _e432.xy;
let _e435 = eye_2[2u];
let _e436 = scPx;
scPx = (_e436 * _e435);
if (_e400 > 0f) {
phi_4666_ = cos((1.12f * _e400));
} else {
phi_4666_ = 1f;
}
let _e442 = phi_4666_;
scFlat = _e442;
}
let _e445 = given.uOwn[0i];
let _e446 = (_e445 != 0f);
phi_2023_ = _e446;
if !(_e446) {
let _e450 = given.uOwn[1i];
phi_2023_ = (_e450 != 0f);
}
let _e453 = phi_2023_;
phi_2030_ = _e453;
if !(_e453) {
let _e457 = given.uOwn[4i];
phi_2030_ = (_e457 > 0f);
}
let _e460 = phi_2030_;
phi_2037_ = _e460;
if !(_e460) {
phi_2037_ = (_e400 > 0f);
}
let _e464 = phi_2037_;
phi_2045_ = _e464;
if !(_e464) {
let _e468 = given.uOwn[7i];
phi_2045_ = (_e468 != 0f);
}
let _e471 = phi_2045_;
phi_4762_ = 1f;
phi_4725_ = 1f;
phi_4669_ = 1f;
if _e471 {
let _e474 = given.uOwn[1i];
let _e484 = given.uOwn[4i];
let _e487 = (1f + (0.9f * max(_e484, 0f)));
let _e488 = (((1f + (0.6f * max(_e474, 0f))) + (0.2f * max(-(_e474), 0f))) * _e487);
let _e489 = scFlat;
if (_e400 > 0f) {
let _e493 = eye_2[2u];
phi_4667_ = max(_e493, 1f);
} else {
phi_4667_ = 1f;
}
let _e496 = phi_4667_;
let _e497 = ((_e487 / _e489) * _e496);
phi_4762_ = _e488;
phi_4725_ = _e497;
phi_4669_ = (((_e488 * _e497) / _e487) + 0.0001f);
}
let _e502 = phi_4762_;
let _e504 = phi_4725_;
let _e506 = phi_4669_;
let _e507 = q_4;
let _e508 = length(_e507);
let _e509 = scR;
let _e515 = given.uHits;
let _e517 = given.uCue;
let _e518 = max(_e515, _e517);
let _e521 = (_e506 > 1f);
phi_4676_ = ((0.05f + (0.055f * min(1f, (_e508 / _e509)))) + (0.07f * _e518));
if _e521 {
param_85 = _e508;
let _e522 = scRowAt_f((&param_85));
let _e524 = min(1f, (_e522 + 0.14f));
let _e529 = scMuch;
let _e532 = given.uEnergy;
let _e539 = given.uMic;
let _e541 = (((((0.0042f + ((0.026f * _e524) * sqrt(_e524))) * _e529) * (1.24f + (0.3f * _e532))) + (0.012f * _e518)) + (0.007f * _e539));
let _e543 = given.uSpace;
let _e552 = scR;
phi_4676_ = (((((_e541 * (1.5f + (0.34f * _e543))) + (_e518 * ((_e541 * 2f) + 0.018f))) * _e506) + (0.048f * (1f - min(1f, (_e508 / _e552))))) + 0.004f);
}
let _e560 = phi_4676_;
let _e561 = scR;
if (_e508 > (_e561 + _e560)) {
param_86 = _e423;
param_87 = _e423;
param_88 = _e425;
let _e564 = eye_2;
param_89 = _e564;
let _e565 = scRound_f((&param_86), (&param_87), (&param_88), (&param_89));
return _e565;
}
param_90 = (_e508 - _e560);
let _e567 = scRowAt_f((&param_90));
let _e568 = scN;
let _e572 = i32(max(1f, floor((_e567 * _e568))));
let _e573 = scN;
param_91 = (_e508 + _e560);
let _e575 = scRowAt_f((&param_91));
let _e576 = scN;
let _e580 = i32(min(_e573, ceil((_e575 * _e576))));
let _e582 = q_4[1u];
let _e584 = q_4[0u];
let _e588 = scLean;
let _e589 = ((atan2(_e582, (_e584 + 0.00001f)) * 0.15915494f) - _e588);
let _e591 = given.uEnergy;
let _e592 = (0.3f * _e591);
let _e594 = scStrung;
phi_4693_ = _e423;
if (_e594 > 0f) {
phi_4678_ = _e423;
phi_4677_ = max(1i, (_e572 - 2i));
loop {
let _e599 = phi_4678_;
let _e601 = phi_4677_;
local_5 = _e599;
if (_e601 <= _e580) {
let _e603 = f32(_e601);
let _e604 = scN;
let _e605 = (_e603 / _e604);
let _e606 = scQ;
let _e608 = scN;
let _e609 = ((_e603 + _e606) / _e608);
if (_e609 > 1f) {
break;
}
let _e611 = scTurn;
let _e621 = (1f - _e605);
if ((min((4f * abs((fract(((_e589 - (_e603 * _e611)) + 0.5f)) - 0.5f))), 1f) * _e508) > (((0.045f * _e621) + (0.17f * _e605)) + 0.01f)) {
phi_4809_ = _e599;
continue;
}
param_92 = _e603;
let _e627 = scAngle_f((&param_92));
let _e628 = scQ;
param_93 = (_e603 + _e628);
let _e630 = scAngle_f((&param_93));
param_94 = _e605;
let _e632 = scOut_f((&param_94));
let _e637 = ((vec2<f32>(-0.036f, 0.026f) * _e621) + (vec2<f32>(cos(_e627), sin(_e627)) * _e632));
param_95 = _e609;
let _e640 = scOut_f((&param_95));
let _e646 = (((vec2<f32>(-0.036f, 0.026f) * (1f - _e609)) + (vec2<f32>(cos(_e630), sin(_e630)) * _e640)) - _e637);
let _e647 = q_4;
let _e648 = (_e647 - _e637);
let _e656 = length((_e648 - (_e646 * clamp((dot(_e648, _e646) / max(dot(_e646, _e646), 0.0000001f)), 0f, 1f))));
phi_4688_ = _e599;
if (_e418 > 0f) {
let _e659 = scStrung;
let _e663 = given.uKind[1i];
let _e665 = scPx;
phi_4688_ = (_e599 + ((_e663 * ((_e418 * 0.16f) * _e659)) * (1f - smoothstep(0.0003f, ((0.5f * _e665) + 0.0016f), _e656))));
}
let _e673 = phi_4688_;
let _e674 = scStrung;
let _e676 = scPx;
phi_4809_ = (_e673 * (1f - ((0.7f * _e674) * (1f - smoothstep(0.0003f, ((0.5f * _e676) + 0.0016f), _e656)))));
continue;
} else {
break;
}
continuing {
let _e685 = phi_4809_;
phi_4678_ = _e685;
phi_4677_ = (_e601 + 1i);
}
}
let _e878 = local_5;
phi_4693_ = _e878;
}
let _e688 = phi_4693_;
phi_4692_ = _e688;
phi_4691_ = _e572;
loop {
let _e690 = phi_4692_;
let _e692 = phi_4691_;
local_4 = _e690;
if (_e692 <= _e580) {
let _e694 = f32(_e692);
let _e695 = scN;
let _e696 = (_e694 / _e695);
let _e700 = (0.0042f + ((0.026f * _e696) * sqrt(_e696)));
let _e701 = scMuch;
phi_4710_ = _e700;
if (_e701 != 1f) {
let _e703 = scMuch;
phi_4710_ = (_e700 * _e703);
}
let _e706 = phi_4710_;
let _e711 = given.uMic;
let _e712 = (0.007f * _e711);
let _e717 = given.uSpace;
let _e724 = (((((_e706 * (1.26f + _e592)) + (0.012f * _e518)) + (_e712 * step(_e696, 0.6f))) * ((1.9f + (0.5f * _e717)) + (1.1f * _e518))) + (0.015f * _e518));
phi_4739_ = _e724;
phi_4737_ = _e724;
if _e521 {
phi_4719_ = _e724;
if (_e518 < 0.004f) {
phi_4719_ = (((_e706 * (1.24f + _e592)) + _e712) * (1.46f + (0.34f * _e717)));
}
let _e733 = phi_4719_;
phi_4739_ = (_e733 * _e506);
phi_4737_ = (_e733 * _e504);
}
let _e737 = phi_4739_;
let _e739 = phi_4737_;
let _e740 = scTurn;
let _e750 = (1f - _e696);
if (((min((4f * abs((fract(((_e589 - (_e694 * _e740)) + 0.5f)) - 0.5f))), 1f) * _e508) - (0.045f * _e750)) > _e739) {
phi_4810_ = _e690;
continue;
}
param_96 = _e694;
let _e754 = scAngle_f((&param_96));
let _e755 = q_4;
param_97 = _e696;
let _e758 = scOut_f((&param_97));
let _e759 = cos(_e754);
let _e760 = sin(_e754);
let _e761 = vec2<f32>(_e759, _e760);
d_2 = ((_e755 - (vec2<f32>(-0.036f, 0.026f) * _e750)) - (_e761 * _e758));
let _e764 = scFlat;
if (_e764 < 1f) {
let _e766 = scFlat;
let _e768 = eye_2[2u];
let _e771 = d_2[1u];
d_2[1u] = (_e771 * (_e766 / _e768));
}
let _e773 = d_2;
if (dot(_e773, _e773) > (_e737 * _e737)) {
phi_4810_ = _e690;
continue;
}
param_98 = _e696;
let _e777 = band_f((&param_98));
if (_e515 > 0.004f) {
param_99 = _e696;
let _e779 = scHit_f((&param_99));
phi_4740_ = _e779;
} else {
phi_4740_ = 0f;
}
let _e781 = phi_4740_;
if (_e517 > 0.004f) {
param_100 = _e696;
let _e783 = scCue_f((&param_100));
phi_4741_ = _e783;
} else {
phi_4741_ = 0f;
}
let _e785 = phi_4741_;
let _e800 = ((((_e706 * (0.84f + ((0.4f + _e592) * _e777))) + (_e781 * (0.007f + (0.005f * _e696)))) + (0.003f * _e785)) + (_e712 * exp((_e696 * -7f))));
let _e801 = d_2;
let _e806 = (_e801 + ((vec2<f32>(-0.64f, 0.77f) * _e800) * (0.42f + (0.22f * _e717))));
let _e807 = max(_e781, _e785);
if (_e807 > 0.01f) {
phi_4747_ = ((_e800 * 3.2f) + 0.018f);
} else {
phi_4747_ = (_e800 * (1.46f + (0.34f * _e717)));
}
let _e815 = phi_4747_;
phi_4774_ = _e815;
if _e521 {
let _e818 = given.uOwn[4i];
let _e819 = max(_e818, 0f);
let _e827 = given.uOwn[1i];
let _e828 = (_e827 > 0f);
phi_2674_ = _e828;
if _e828 {
phi_2674_ = (_e807 < 0.01f);
}
let _e831 = phi_2674_;
phi_2699_ = _e831;
if _e831 {
phi_2699_ = (abs(dot(_e806, vec2<f32>(-(_e760), _e759))) > ((_e800 * mix(1.8f, 1.25f, _e827)) * (1f + (0.9f * _e819))));
}
let _e843 = phi_2699_;
if _e843 {
phi_4810_ = _e690;
continue;
}
phi_4774_ = (_e815 * (_e502 + ((0.006f * _e819) / max(_e800, 0.002f))));
}
let _e845 = phi_4774_;
phi_4811_ = _e690;
if (dot(_e806, _e806) < (_e845 * _e845)) {
param_101 = _e690;
param_102 = _e423;
let _e849 = d_2;
param_103 = _e849;
param_104 = _e761;
param_105 = _e694;
param_106 = _e696;
param_107 = _e800;
param_108 = _e781;
param_109 = _e785;
let _e850 = scBead_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
phi_4811_ = _e850;
}
let _e852 = phi_4811_;
phi_4810_ = _e852;
continue;
} else {
break;
}
continuing {
let _e854 = phi_4810_;
phi_4692_ = _e854;
phi_4691_ = (_e692 + 1i);
}
}
let _e857 = local_4;
param_110 = _e857;
param_111 = _e423;
param_112 = _e425;
let _e858 = eye_2;
param_113 = _e858;
let _e859 = scRound_f((&param_110), (&param_111), (&param_112), (&param_113));
return _e859;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var phi_3944_: bool;
var phi_5005_: f32;
var phi_5004_: i32;
var phi_5008_: f32;
var local_6: f32;
var phi_5006_: vec3<f32>;
var local_7: f32;
let _e336 = given.uRes[1u];
scPx = (1f / _e336);
let _e339 = given.uTime;
let _e341 = given.uVar;
let _e342 = (_e341 < 0.5f);
let _e348 = given.uTravel;
scTurn = fract(((0.39f + fract((_e339 / select(4096f, 2048f, _e342)))) + fract((_e348 * 0.00048828125f))));
scLean = fract((0.09f + (_e339 * 0.0004f)));
let _e358 = given.uOwn[6i];
if (_e358 != 0f) {
let _e360 = abs(_e358);
scTurn = fract(((mix(0.39f, select(0.0235f, 0.38197f, (_e358 > 0f)), _e360) + (((1f - _e360) * (_e339 + _e348)) * 0.00048828125f)) + ((_e360 * 0.0009f) * sin((_e339 * 0.11f)))));
scLean = fract((0.09f + (_e339 * (0.0004f + (0.0022f * _e360)))));
}
scN = 90f;
scHole = 0f;
scMuch = 1f;
scFlat = 1f;
let _e382 = given.uOwn[0i];
if (_e382 != 0f) {
scN = floor(((90f * exp2((_e382 * select(1.6f, 1.15f, (_e382 > 0f))))) + 0.5f));
let _e391 = scN;
scMuch = pow((90f / _e391), 0.42f);
}
let _e396 = given.uOwn[2i];
if (_e396 > 0f) {
scHole = (0.5f * _e396);
}
let _e401 = given.uOwn[7i];
let _e402 = (_e401 != 0f);
phi_3944_ = _e402;
if _e402 {
phi_3944_ = _e342;
}
let _e404 = phi_3944_;
if _e404 {
let _e409 = scMuch;
scMuch = (_e409 * exp2((_e401 * select(1.3f, 0.95f, (_e401 > 0f)))));
}
let _e413 = given.uOwn[1i];
let _e417 = given.uOwn[3i];
let _e422 = given.uOwn[4i];
scDyed = min(1f, ((abs(_e413) + abs(_e417)) + abs(_e422)));
scQ = 1f;
phi_5005_ = 1f;
phi_5004_ = 1i;
loop {
let _e427 = phi_5005_;
let _e429 = phi_5004_;
local_6 = _e427;
if (_e429 <= 7i) {
let _e431 = f32(_e429);
let _e432 = scTurn;
let _e437 = abs((fract(((_e431 * _e432) + 0.5f)) - 0.5f));
phi_5008_ = _e427;
if (_e437 < (_e427 - 0.00001f)) {
scQ = _e431;
phi_5008_ = _e437;
}
let _e441 = phi_5008_;
local_7 = _e441;
continue;
} else {
break;
}
continuing {
let _e456 = local_7;
phi_5005_ = _e456;
phi_5004_ = (_e429 + 1i);
}
}
let _e444 = local_6;
scStrung = (1f - smoothstep(0.012f, 0.05f, _e444));
if _e342 {
let _e447 = (*p_7);
param_114 = _e447;
let _e448 = scBeads_f((&param_114));
phi_5006_ = _e448;
} else {
let _e449 = (*p_7);
param_115 = _e449;
let _e450 = scArms_f((&param_115));
phi_5006_ = _e450;
}
let _e452 = phi_5006_;
return _e452;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_116: f32;
var phi_5009_: f32;
let _e335 = given.uStand[0u];
param_116 = _e335;
let _e336 = rot_f((&param_116));
let _e337 = (*p_8);
(*p_8) = (_e336 * _e337);
let _e341 = given.uBend[0u];
if (_e341 > 1.5f) {
let _e343 = (6.2831855f / _e341);
let _e344 = (*p_8);
let _e345 = length(_e344);
if (_e345 > 0.00001f) {
let _e348 = (*p_8)[1u];
let _e350 = (*p_8)[0u];
phi_5009_ = atan2(_e348, _e350);
} else {
phi_5009_ = 0f;
}
let _e353 = phi_5009_;
let _e360 = abs(((_e353 - (floor((_e353 / _e343)) * _e343)) - (3.1415927f / _e341)));
(*p_8) = (vec2<f32>(cos(_e360), sin(_e360)) * _e345);
}
let _e367 = given.uBend[1u];
let _e369 = (*p_8);
let _e370 = (*p_8);
let _e375 = (*p_8);
(*p_8) = (_e375 * max(0.2f, (1f + ((0.55f * _e367) * dot(_e369, _e370)))));
let _e379 = given.uBend[2u];
let _e382 = (*p_8)[1u];
let _e385 = given.uTime;
let _e389 = (*p_8)[1u];
let _e397 = (*p_8)[0u];
let _e402 = (*p_8)[0u];
let _e411 = (*p_8);
(*p_8) = (_e411 + (vec2<f32>((sin(((_e382 * 9f) + (_e385 * 0.53f))) + (0.6f * sin(((_e389 * 21f) - (_e385 * 0.71f))))), (sin(((_e397 * 8f) - (_e385 * 0.47f))) + (0.6f * sin(((_e402 * 19f) + (_e385 * 0.67f)))))) * (0.02f * _e379)));
let _e413 = (*p_8);
let _e416 = given.uStand[3u];
let _e420 = given.uStand;
return ((_e413 / vec2(_e416)) + _e420.yz);
}
fn main_1() {
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec3<f32>;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var phi_4605_: vec2<f32>;
var phi_4606_: vec3<f32>;
let _e340 = gl_FragCoord_1[0u];
let _e343 = given.uRes[1u];
let _e345 = gl_FragCoord_1[1u];
let _e347 = gl_FragCoord_1;
let _e352 = vec4<f32>(_e340, (_e343 - _e345), _e347.z, _e347.w).xy;
let _e354 = given.uRes;
let _e358 = ((_e352 - (_e354 * 0.5f)) / vec2(_e343));
let _e360 = given.uSize;
let _e363 = (_e358 / vec2((0.5f + _e360)));
let _e365 = given.uWorld;
let _e366 = (_e365 > 0.5f);
phi_4605_ = _e363;
if _e366 {
param_117 = _e363;
let _e367 = worldStand_f((&param_117));
phi_4605_ = _e367;
}
let _e369 = phi_4605_;
param_118 = _e369;
let _e370 = render_f((&param_118));
let _e371 = max(_e370, vec3<f32>(0f, 0f, 0f));
phi_4606_ = _e371;
if _e366 {
param_119 = _e371;
param_120 = _e358;
let _e372 = worldColour_f((&param_119), (&param_120));
phi_4606_ = _e372;
}
let _e374 = phi_4606_;
param_121 = _e374;
let _e376 = given.uHue;
param_122 = _e376;
let _e377 = hueShift_f((&param_121), (&param_122));
param_123 = _e377;
let _e378 = grade_f((&param_123));
let _e380 = given.uTime;
param_124 = (_e352 + vec2((fract(_e380) * 91.7f)));
let _e385 = hash21_f((&param_124));
let _e390 = clamp((_e378 + vec3(((_e385 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e390.x, _e390.y, _e390.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
