const table_0: array<f32, 5> = array<f32, 5>(0.8f, 0.55f, 0.32f, 0.1f, 0.45f);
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
var<private> gl_FragCoord_1: vec4<f32>;
var<private> meLv: array<f32, 5>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e334 = (*p);
(*p) = fract((_e334 * vec2<f32>(105.354f, 406.228f)));
let _e337 = (*p);
let _e338 = (*p);
let _e341 = (*p);
(*p) = (_e341 + vec2(dot(_e337, (_e338 + vec2<f32>(47.04f, 47.04f)))));
let _e345 = (*p)[0u];
let _e347 = (*p)[1u];
return fract((_e345 * _e347));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e334 = (*c);
let _e342 = (*c)[2u];
let _e346 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e334.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e346)) * _e342);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e336 = (*c_1);
let _e341 = (*c_1);
let _e347 = (*c_1)[2u];
let _e349 = (*c_1)[1u];
let _e352 = mix(vec4<f32>(_e336.z, _e336.y, -1f, 0.6666667f), vec4<f32>(_e341.y, _e341.z, 0f, -0.33333334f), vec4(step(_e347, _e349)));
q = _e352;
let _e355 = (*c_1)[0u];
let _e360 = (*c_1)[0u];
let _e365 = q[0u];
let _e366 = (*c_1)[0u];
r = mix(vec4<f32>(_e352.x, _e352.y, _e352.w, _e355), vec4<f32>(_e360, _e352.y, _e352.z, _e352.x), vec4(step(_e365, _e366)));
let _e371 = r[0u];
let _e373 = r[3u];
let _e375 = r[1u];
let _e377 = (_e371 - min(_e373, _e375));
let _e379 = r[2u];
let _e380 = r[3u];
let _e381 = r[1u];
let _e388 = r[0u];
let _e391 = r[0u];
return vec3<f32>(abs((_e379 + ((_e380 - _e381) / ((6f * _e377) + 0.000001f)))), (_e377 / (_e388 + 0.000001f)), _e391);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3910_: bool;
let _e338 = given.uCalm;
let _e339 = (_e338 <= 0f);
phi_3910_ = _e339;
if _e339 {
let _e341 = given.uPull;
phi_3910_ = (_e341 <= 0f);
}
let _e344 = phi_3910_;
if _e344 {
let _e345 = (*c_2);
return _e345;
}
let _e346 = (*c_2);
param = _e346;
let _e347 = gradeToHsv_f((&param));
h = _e347;
let _e349 = given.uArcMid;
let _e351 = given.uArcWide;
let _e353 = h[0u];
let _e361 = h[1u];
let _e364 = h[2u];
param_1 = vec3<f32>(fract((_e349 + (_e351 * sin((6.2831855f * (_e353 - 0.32f)))))), (_e361 * 0.9f), _e364);
let _e366 = gradeToRgb_f((&param_1));
let _e367 = (*c_2);
let _e369 = given.uPull;
(*c_2) = mix(_e367, _e366, vec3(_e369));
let _e372 = (*c_2);
let _e374 = (*c_2);
(*c_2) = mix(_e374, vec3(dot(_e372, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e338));
let _e378 = min(_e338, 0.5f);
let _e379 = (*c_2);
return ((_e379 * (1f - (0.2f * _e378))) + vec3((0.024f * _e378)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e335 = (*turn);
let _e336 = (_e335 * 6.2831855f);
let _e337 = cos(_e336);
let _e338 = (*c_3);
let _e340 = (*c_3);
let _e345 = (*c_3);
return (((_e338 * _e337) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e340) * sin(_e336))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e345)) * (1f - _e337)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e334 = (*c_4);
return dot(_e334, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4458_: f32;
var phi_4459_: vec3<f32>;
var phi_4460_: f32;
let _e338 = (*c_5);
let _e342 = given.uTouch[0u];
(*c_5) = (min(_e338, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e342)));
let _e346 = (*c_5);
let _e349 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e346, vec3((1f + (select(1.1f, 0.7f, (_e349 < 0f)) * _e349)))), vec3<f32>(0f, 0f, 0f));
let _e357 = (*c_5);
param_2 = _e357;
let _e358 = worldLight_f((&param_2));
let _e361 = given.uTouch[3u];
phi_4458_ = _e358;
if (_e361 > 0f) {
let _e363 = (*c_5);
(*c_5) = max((_e363 + vec3((_e361 * (1f - (2f * min(_e358, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e371 = (*c_5);
param_3 = _e371;
let _e372 = worldLight_f((&param_3));
phi_4458_ = _e372;
}
let _e374 = phi_4458_;
let _e376 = given.uToned;
if (_e376 > 0f) {
let _e378 = clamp(_e374, 0f, 1f);
if (_e378 < 0.5f) {
let _e382 = given.uTones[0i];
let _e385 = given.uTones[1i];
phi_4459_ = mix(_e382, _e385, vec3(smoothstep(0f, 0.5f, _e378)));
} else {
let _e391 = given.uTones[1i];
let _e394 = given.uTones[2i];
phi_4459_ = mix(_e391, _e394, vec3(smoothstep(0.5f, 1f, _e378)));
}
let _e399 = phi_4459_;
let _e400 = (*c_5);
(*c_5) = mix(_e400, _e399, vec3(_e376));
}
let _e403 = (*c_5);
param_4 = _e403;
let _e404 = worldLight_f((&param_4));
let _e406 = (*c_5);
let _e409 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e404), _e406, vec3((1f + (select(1.2f, 1f, (_e409 < 0f)) * _e409)))), vec3<f32>(0f, 0f, 0f));
let _e419 = given.uMist[3u];
if (_e419 > 0f) {
let _e422 = (*p_1)[1u];
let _e424 = clamp((0.5f + _e422), 0f, 1f);
let _e426 = given.uMistFrom;
if (_e426 < 0f) {
phi_4460_ = mix(1f, (1f - _e424), -(_e426));
} else {
phi_4460_ = mix(1f, _e424, _e426);
}
let _e433 = phi_4460_;
let _e434 = (*c_5);
let _e436 = given.uMist;
(*c_5) = mix(_e434, _e436.xyz, vec3(clamp((_e419 * mix(1f, (1.4f * _e433), abs(_e426))), 0f, 1f)));
}
let _e445 = (*c_5);
let _e447 = given.uEdge;
let _e448 = (*p_1);
return (_e445 * (1f - (_e447 * smoothstep(0.3f, 1.05f, length((_e448 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e334 = (*light);
(*light) = max(_e334, vec3<f32>(0f, 0f, 0f));
let _e336 = (*light);
let _e337 = (*light);
let _e341 = (*light);
(*light) = ((_e336 * (vec3<f32>(1f, 1f, 1f) + (_e337 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e341));
let _e344 = (*light);
return pow(_e344, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn meFilm_f(light_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e335 = (*light_1);
param_5 = _e335;
let _e336 = screenOf_f((&param_5));
let _e340 = clamp(mix(vec3(dot(_e336, vec3<f32>(0.3f, 0.5f, 0.2f))), _e336, vec3<f32>(1.35f, 1.35f, 1.35f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return mix(_e340, ((_e340 * _e340) * (vec3<f32>(3f, 3f, 3f) - (_e340 * 2f))), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e339 = (*p_2);
let _e340 = floor(_e339);
let _e341 = (*p_2);
let _e342 = fract(_e341);
f = ((_e342 * _e342) * (vec2<f32>(3f, 3f) - (_e342 * 2f)));
param_6 = _e340;
let _e347 = hash21_f((&param_6));
param_7 = (_e340 + vec2<f32>(1f, 0f));
let _e349 = hash21_f((&param_7));
let _e351 = f[0u];
param_8 = (_e340 + vec2<f32>(0f, 1f));
let _e354 = hash21_f((&param_8));
param_9 = (_e340 + vec2<f32>(1f, 1f));
let _e356 = hash21_f((&param_9));
let _e357 = f[0u];
let _e360 = f[1u];
return mix(mix(_e347, _e349, _e351), mix(_e354, _e356, _e357), _e360);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e336 = (*p_3);
param_10 = _e336;
let _e337 = hash21_f((&param_10));
let _e338 = (*p_3);
param_11 = ((_e338 + vec2(_e337)) + vec2<f32>(17.3f, 17.3f));
let _e342 = hash21_f((&param_11));
return vec2<f32>(_e337, _e342);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e334 = (*a);
let _e335 = cos(_e334);
let _e336 = (*a);
let _e337 = sin(_e336);
return mat2x2<f32>(vec2<f32>(_e335, -(_e337)), vec2<f32>(_e337, _e335));
}
fn meLeaves_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_12: f32;
var h_1: vec2<f32>;
var param_13: vec2<f32>;
var v: vec2<f32>;
var param_14: f32;
var param_15: vec2<f32>;
var phi_4096_: f32;
var phi_4095_: i32;
var phi_4099_: f32;
var phi_4097_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
phi_4096_ = 0f;
phi_4095_ = 0i;
loop {
let _e341 = phi_4096_;
let _e343 = phi_4095_;
local_1 = _e341;
let _e346 = given.uOwn[5i];
local = _e346;
if (_e343 < select(0i, 2i, (_e346 < 0f))) {
let _e350 = f32(_e343);
let _e353 = (0.1f * _e350);
param_12 = (0.35f - (0.9f * _e350));
let _e357 = rot_f((&param_12));
let _e358 = (*p_4);
let _e360 = given.uTime;
let _e363 = (*p_4)[1u];
let _e370 = (*p_4)[0u];
let _e381 = (((_e357 * (_e358 + (vec2<f32>(sin((((_e360 * 0.3f) + (_e363 * 3f)) + _e350)), sin(((_e360 * 0.23f) + (_e370 * 4f)))) * 0.012f))) * (4.6f - (1.7f * _e350))) + vec2((_e350 * 7f)));
phi_4099_ = _e341;
phi_4097_ = 0i;
loop {
let _e384 = phi_4099_;
let _e386 = phi_4097_;
local_2 = _e384;
if (_e386 < 9i) {
let _e401 = (floor(_e381) + vec2<f32>((f32((_e386 - (i32(floor((f32(_e386) / f32(3i)))) * 3i))) - 1f), (f32((_e386 / 3i)) - 1f)));
param_13 = (_e401 + vec2<f32>(3f, 3f));
let _e403 = hash22_f((&param_13));
h_1 = _e403;
let _e405 = h_1[0u];
param_14 = ((1.9f + (2f * (_e405 - 0.5f))) + _e350);
let _e410 = rot_f((&param_14));
v = (_e410 * (((_e381 - _e401) - vec2<f32>(0.5f, 0.5f)) - ((_e403 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e418 = h_1[1u];
param_15 = ((_e401 * 0.31f) + vec2<f32>(2f, 2f));
let _e425 = noise_f((&param_15));
let _e429 = (*p_4)[0u];
let _e432 = (*p_4)[1u];
let _e440 = v[1u];
let _e441 = (_e440 * 1.3888888f);
let _e449 = v[0u];
let _e461 = v[0u];
local_3 = max(_e384, ((((smoothstep(0.02f, 0.14f, (((((fract((_e418 * 7.7f)) * 0.62f) + 0.42f) - (0.5f * _e425)) - 0.4f) + (0.35f * clamp(((0.4f - (0.6f * _e429)) + (0.9f * _e432)), 0f, 1f)))) * smoothstep((-0.03f - _e353), (0.03f + _e353), (((0.26f * (1f - (_e441 * _e441))) * (1f + (_e440 * 0.5555555f))) - abs(_e449)))) * step(abs(_e441), 1f)) * (0.85f - (0.3f * _e350))) * (0.82f + (0.18f * smoothstep(0f, 0.03f, abs(_e461))))));
continue;
} else {
break;
}
continuing {
let _e482 = local_3;
phi_4099_ = _e482;
phi_4097_ = (_e386 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e478 = local_2;
phi_4096_ = _e478;
phi_4095_ = (_e343 + 1i);
}
}
let _e471 = local;
let _e474 = local_1;
return (_e474 * -(_e471));
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_16: vec2<f32>;
var param_17: f32;
var phi_4088_: f32;
var phi_4087_: f32;
var phi_4086_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_4088_ = 0.5f;
phi_4087_ = 0f;
phi_4086_ = 0i;
loop {
let _e337 = phi_4088_;
let _e339 = phi_4087_;
let _e341 = phi_4086_;
local_4 = _e339;
if (_e341 < 5i) {
let _e343 = (*p_5);
param_16 = _e343;
let _e344 = noise_f((&param_16));
param_17 = 0.5f;
let _e347 = rot_f((&param_17));
let _e348 = (*p_5);
(*p_5) = (((_e347 * _e348) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e337 * 0.5f);
local_6 = (_e339 + (_e337 * _e344));
continue;
} else {
break;
}
continuing {
let _e358 = local_5;
phi_4088_ = _e358;
let _e361 = local_6;
phi_4087_ = _e361;
phi_4086_ = (_e341 + 1i);
}
}
let _e355 = local_4;
return _e355;
}
fn meWall_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e339 = given.uKind[0i];
let _e343 = given.uKind[1i];
let _e345 = (*p_6);
param_18 = ((_e345 * 3.2f) + vec2<f32>(4f, 4f));
let _e348 = fbm_f((&param_18));
let _e349 = (*p_6);
param_19 = (_e349 * 120f);
let _e351 = noise_f((&param_19));
let _e353 = (*p_6);
param_20 = (_e353 * 47f);
let _e355 = noise_f((&param_20));
let _e357 = (_e351 + _e355);
let _e359 = (*p_6);
let _e360 = (_e359 - vec2<f32>(-0.3f, 0.35f));
let _e362 = (*p_6)[1u];
let _e375 = dot(_e360, _e360);
return (((mix((_e343 * _e343), (_e339 * _e339), vec3(smoothstep(-0.45f, 0.5f, (_e362 + (0.5f * (_e348 - 0.5f)))))) * (0.32f + (0.5f * _e348))) * (0.8f + (_e357 * 0.2f))) * (0.35f + (0.8f * exp((_e375 * -1.3f)))));
}
fn mePaint_f(light_2: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e336 = (*light_2)[0u];
let _e338 = (*light_2)[1u];
let _e340 = (*light_2)[2u];
let _e342 = max(_e336, max(_e338, _e340));
let _e346 = (*k);
let _e349 = (*light_2);
return exp(((((vec3<f32>(1f, 1f, 1f) - (_e349 / vec3(max(_e342, 0.001f)))) * 2.3f) + vec3<f32>(0.08f, 0.08f, 0.08f)) * (-(_e346) * (1f - exp((-1.3f * _e342))))));
}
fn mePaper_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e336 = (*p_7);
param_21 = (_e336 * 90f);
let _e338 = noise_f((&param_21));
let _e341 = (*p_7);
param_22 = (_e341 * vec2<f32>(13f, 15f));
let _e343 = noise_f((&param_22));
return (vec3<f32>(1.5f, 1.45f, 1.36f) * ((0.92f + (0.1f * _e338)) + (0.06f * _e343)));
}
fn meTurn_f(c_6: ptr<function, vec3<f32>>, ca: ptr<function, f32>, sa: ptr<function, f32>) -> vec3<f32> {
let _e336 = (*c_6);
let _e337 = (*ca);
let _e339 = (*c_6);
let _e341 = (*c_6);
let _e345 = (*sa);
let _e348 = (*ca);
let _e352 = (*c_6)[0u];
let _e354 = (*c_6)[1u];
let _e357 = (*c_6)[2u];
return max((((_e336 * _e337) + (((_e339.zxy - _e341.yzx) * 0.57735f) * _e345)) + vec3((((1f - _e348) * 0.33333f) * ((_e352 + _e354) + _e357)))), vec3<f32>(0f, 0f, 0f));
}
fn mePure_f(k_1: ptr<function, i32>) -> vec3<f32> {
var phi_4089_: vec3<f32>;
let _e334 = (*k_1);
let _e337 = given.uKind[_e334];
let _e341 = max(mix(vec3(dot(_e337, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e337, vec3<f32>(1.9f, 1.9f, 1.9f)), vec3<f32>(0f, 0f, 0f));
let _e342 = (*k_1);
phi_4089_ = _e341;
if (_e342 == 4i) {
phi_4089_ = (_e341 * vec3<f32>(1f, 0.55f, 0.8f));
}
let _e346 = phi_4089_;
return _e346;
}
fn meShare_f(k_2: ptr<function, i32>, j: ptr<function, i32>, y: ptr<function, f32>) -> vec2<f32> {
var s: vec2<f32>;
var param_23: vec2<f32>;
var phi_4093_: vec2<f32>;
var phi_4094_: vec2<f32>;
s = vec2<f32>(1f, 1f);
let _e338 = (*j);
if (_e338 > 0i) {
let _e340 = (*k_2);
let _e342 = (*j);
param_23 = vec2<f32>(f32(_e340), (f32(_e342) + 4f));
let _e346 = hash21_f((&param_23));
let _e351 = given.uOwn[0i];
let _e353 = (*j);
s = vec2<f32>((0.28f + (0.4f * _e346)), clamp((((_e351 * 3f) - f32(_e353)) + 1f), 0f, 1f));
}
let _e361 = given.uOwn[0i];
if (_e361 < 0f) {
let _e363 = (*k_2);
let _e365 = (*k_2);
if ((_e363 == 0i) || (_e365 == 3i)) {
phi_4094_ = vec2<f32>((1f - (0.45f * _e361)), 1f);
} else {
let _e371 = (*k_2);
if (_e371 == 4i) {
phi_4093_ = vec2<f32>(1f, 1f);
} else {
phi_4093_ = vec2<f32>((1f + (0.4f * _e361)), (1f + _e361));
}
let _e378 = phi_4093_;
phi_4094_ = _e378;
}
let _e380 = phi_4094_;
let _e381 = s;
s = (_e381 * _e380);
}
let _e385 = given.uOwn[7i];
if (_e385 > 0f) {
let _e387 = (*y);
let _e393 = s[1u];
s[1u] = (_e393 * (1f - (_e385 * smoothstep(0.6f, 0.82f, abs(_e387)))));
}
let _e395 = s;
return _e395;
}
fn mePlace_f(c_7: ptr<function, vec2<f32>>, k_3: ptr<function, i32>, j_1: ptr<function, i32>) -> vec2<f32> {
var h_2: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var phi_4090_: f32;
var phi_4091_: f32;
var phi_4092_: f32;
let _e339 = (*k_3);
let _e340 = f32(_e339);
let _e341 = (*j_1);
let _e342 = f32(_e341);
param_24 = vec2<f32>(((_e340 * 3f) + 1f), ((_e342 * 5f) + 11f));
let _e348 = hash22_f((&param_24));
h_2 = _e348;
let _e349 = (*j_1);
if (_e349 > 0i) {
let _e351 = (*c_7);
let _e357 = given.uTime;
let _e360 = h_2[0u];
let _e366 = h_2[1u];
(*c_7) = (((_e351 * 0.5f) + ((_e348 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1.75f, 0.95f))) + (vec2<f32>(sin(((_e357 * 0.07f) + (_e360 * 40f))), cos(((_e357 * 0.06f) + (_e366 * 40f)))) * 0.05f));
}
let _e375 = given.uOwn[2i];
if (_e375 > 0f) {
let _e377 = (*c_7);
let _e380 = (*j_1);
let _e382 = (*j_1);
if ((_e380 == 2i) || (_e382 == 3i)) {
phi_4090_ = 0.11f;
} else {
let _e385 = (*j_1);
phi_4090_ = select(-0.055f, 0f, (_e385 == 0i));
}
let _e389 = phi_4090_;
let _e391 = (*j_1);
if (_e391 == 0i) {
phi_4092_ = 0f;
} else {
let _e393 = (*j_1);
if (_e393 == 1i) {
phi_4091_ = 0.29f;
} else {
let _e395 = (*j_1);
phi_4091_ = select(0.15f, -0.29f, (_e395 == 2i));
}
let _e399 = phi_4091_;
phi_4092_ = _e399;
}
let _e401 = phi_4092_;
let _e403 = (*c_7);
(*c_7) = mix(_e377, (vec2<f32>((((_e340 - 2f) * 0.33f) + _e389), _e401) + ((_e403 - vec2<f32>((-0.46f + (0.24f * _e340)), 0f)) * vec2<f32>(0.05f, 0.12f))), vec2(_e375));
}
if (_e375 < 0f) {
let _e415 = (*c_7);
(*c_7) = (_e415 * (1f + (0.96f * _e375)));
}
let _e419 = given.uOwn[7i];
if (_e419 < 0f) {
let _e422 = given.uTime;
param_25 = (((_e422 * 0.07f) * _e419) * ((1.5f - (0.22f * _e340)) - (0.1f * _e342)));
let _e430 = rot_f((&param_25));
let _e431 = (*c_7);
(*c_7) = (_e430 * _e431);
}
let _e434 = (*k_3);
if ((_e419 > 0f) && (_e434 < 4i)) {
let _e438 = (*c_7)[1u];
let _e440 = given.uTime;
let _e442 = h_2[0u];
let _e447 = h_2[1u];
let _e453 = ((_e438 + (_e419 * ((_e440 * (0.012f + (0.016f * _e442))) + (1.3f * (_e447 - 0.5f))))) + 0.85f);
(*c_7)[1u] = ((_e453 - (floor((_e453 / 1.7f)) * 1.7f)) - 0.85f);
}
let _e459 = (*c_7);
return _e459;
}
fn meAt_f(k_4: ptr<function, i32>, depth: ptr<function, f32>) -> vec2<f32> {
let _e335 = (*k_4);
let _e336 = f32(_e335);
let _e338 = given.uTime;
let _e341 = given.uTravel;
let _e343 = ((_e338 * 0.045f) + (_e341 * 0.012f));
let _e376 = (*depth);
return ((vec2<f32>(((-0.46f + (0.24f * _e336)) + (0.1f * sin((_e336 * 2.4f)))), ((0.16f * sin(((_e336 * 1.9f) + 0.6f))) - 0.02f)) + (vec2<f32>(sin(((_e343 * (1f + (0.23f * _e336))) + (_e336 * 2.1f))), cos(((_e343 * (0.8f + (0.17f * _e336))) + (_e336 * 1.3f)))) * vec2<f32>(0.2f, 0.12f))) + ((vec2<f32>(sin((_e338 * 0.08f)), cos((_e338 * 0.063f))) * 0.07f) * _e376));
}
fn meFrosted_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var wave: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var wax: vec4<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var c_8: vec2<f32>;
var param_35: i32;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: i32;
var param_39: i32;
var share: vec2<f32>;
var param_40: i32;
var param_41: i32;
var param_42: f32;
var q_1: vec2<f32>;
var param_43: i32;
var param_44: vec3<f32>;
var param_45: f32;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: i32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var arc: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var w: vec2<f32>;
var param_59: f32;
var param_60: vec2<f32>;
var phi_4101_: vec2<f32>;
var phi_4100_: vec2<f32>;
var phi_4127_: vec2<f32>;
var phi_4102_: vec2<f32>;
var phi_4150_: vec2<f32>;
var phi_4110_: f32;
var phi_4115_: vec3<f32>;
var phi_4104_: vec3<f32>;
var phi_4103_: i32;
var phi_4260_: vec3<f32>;
var phi_4215_: vec3<f32>;
var phi_4133_: i32;
var phi_1337_: bool;
var phi_1344_: bool;
var phi_4151_: f32;
var phi_4152_: f32;
var phi_4158_: f32;
var phi_4159_: f32;
var phi_4173_: f32;
var phi_4170_: f32;
var phi_4165_: f32;
var phi_4167_: f32;
var phi_4196_: vec3<f32>;
var phi_1650_: bool;
var phi_4177_: f32;
var phi_4192_: f32;
var phi_4190_: f32;
var phi_4220_: f32;
var phi_4221_: f32;
var phi_4322_: vec3<f32>;
var local_7: vec3<f32>;
var phi_4113_: vec3<f32>;
var local_8: vec3<f32>;
var phi_4119_: vec3<f32>;
var phi_4120_: vec3<f32>;
var phi_4132_: vec3<f32>;
var phi_2061_: bool;
var phi_2068_: bool;
var phi_4128_: f32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
let _e377 = (*p_8);
let _e379 = gl_FragCoord_1[0u];
let _e382 = given.uRes[1u];
let _e384 = gl_FragCoord_1[1u];
let _e386 = gl_FragCoord_1;
let _e391 = vec4<f32>(_e379, (_e382 - _e384), _e386.z, _e386.w).xy;
param_26 = _e391;
let _e392 = hash21_f((&param_26));
param_27 = (_e391 + vec2<f32>(71.3f, 71.3f));
let _e394 = hash21_f((&param_27));
let _e396 = (vec2<f32>(_e392, _e394) - vec2<f32>(0.5f, 0.5f));
let _e397 = (*p_8);
param_28 = ((_e397 * 7f) + vec2<f32>(3f, 3f));
let _e400 = noise_f((&param_28));
let _e401 = (*p_8);
param_29 = ((_e401 * 7f) + vec2<f32>(19f, 19f));
let _e404 = noise_f((&param_29));
wave = (vec2<f32>(_e400, _e404) - vec2<f32>(0.5f, 0.5f));
let _e407 = (*p_8);
param_30 = ((_e407 * 19f) + vec2<f32>(40f, 40f));
let _e410 = noise_f((&param_30));
let _e411 = (*p_8);
param_31 = ((_e411 * 19f) + vec2<f32>(71f, 71f));
let _e414 = noise_f((&param_31));
let _e416 = (vec2<f32>(_e410, _e414) - vec2<f32>(0.5f, 0.5f));
let _e419 = given.uOwn[6i];
let _e420 = max(_e419, 0f);
let _e422 = max(-(_e419), 0f);
wax = vec4<f32>(0f, 0f, 0f, 0f);
let _e425 = given.uOwn[7i];
let _e426 = (_e425 > 0f);
phi_4101_ = _e416;
phi_4100_ = _e396;
if _e426 {
phi_4101_ = (_e416 * (1f - (0.6f * _e425)));
phi_4100_ = (_e396 * (1f - (0.85f * _e425)));
}
let _e434 = phi_4101_;
let _e436 = phi_4100_;
let _e437 = (_e420 > 0f);
phi_4127_ = _e434;
phi_4102_ = _e436;
if _e437 {
let _e438 = (1f - _e420);
let _e441 = wave;
wave = (_e441 * _e438);
phi_4127_ = (_e434 * _e438);
phi_4102_ = (_e436 * _e438);
}
let _e444 = phi_4127_;
let _e446 = phi_4102_;
phi_4150_ = _e446;
phi_4110_ = 1f;
if (_e422 > 0f) {
let _e448 = (*p_8);
let _e451 = given.uTime;
let _e452 = (_e451 * 0.02f);
param_32 = ((_e448 * 1.6f) + vec2<f32>(2f, _e452));
let _e455 = fbm_f((&param_32));
let _e456 = (*p_8);
param_33 = ((_e456 * 1.6f) + vec2<f32>((11f - (_e451 * 0.017f)), 5f));
let _e462 = fbm_f((&param_33));
let _e464 = (vec2<f32>(_e455, _e462) - vec2<f32>(0.48f, 0.48f));
let _e466 = (*p_8)[0u];
let _e469 = (*p_8)[1u];
param_34 = ((vec2<f32>((_e466 * 5.5f), (_e469 * 1.3f)) + (_e464 * 3f)) + vec2<f32>(0f, _e452));
let _e476 = fbm_f((&param_34));
let _e482 = (*p_8);
(*p_8) = (_e482 + ((_e464 * _e422) * vec2<f32>(0.75f, 0.55f)));
phi_4150_ = (_e446 * (1f - (0.6f * _e422)));
phi_4110_ = mix(1f, (0.25f + (1.5f * _e476)), _e422);
}
let _e488 = phi_4150_;
let _e490 = phi_4110_;
phi_4115_ = vec3<f32>(0f, 0f, 0f);
phi_4104_ = vec3<f32>(0f, 0f, 0f);
phi_4103_ = 0i;
loop {
let _e492 = phi_4115_;
let _e494 = phi_4104_;
let _e496 = phi_4103_;
local_7 = _e494;
local_13 = _e494;
local_8 = _e492;
let _e499 = given.uOwn[0i];
if (_e496 < (1i + i32(ceil(((3f * max(_e499, 0f)) - 0.01f))))) {
phi_4260_ = _e492;
phi_4215_ = _e494;
phi_4133_ = 0i;
loop {
let _e508 = phi_4260_;
let _e510 = phi_4215_;
let _e512 = phi_4133_;
local_9 = _e508;
local_10 = _e510;
if (_e512 < 5i) {
let _e515 = table_0[_e512];
let _e517 = meLv[_e512];
param_35 = _e512;
param_36 = _e515;
let _e518 = meAt_f((&param_35), (&param_36));
c_8 = _e518;
let _e519 = (_e496 > 0i);
phi_1337_ = _e519;
if !(_e519) {
let _e523 = given.uOwn[2i];
phi_1337_ = (_e523 != 0f);
}
let _e526 = phi_1337_;
phi_1344_ = _e526;
if !(_e526) {
phi_1344_ = (_e425 != 0f);
}
let _e530 = phi_1344_;
if _e530 {
let _e531 = c_8;
param_37 = _e531;
param_38 = _e512;
param_39 = _e496;
let _e532 = mePlace_f((&param_37), (&param_38), (&param_39));
c_8 = _e532;
}
param_40 = _e512;
param_41 = _e496;
let _e534 = c_8[1u];
param_42 = _e534;
let _e535 = meShare_f((&param_40), (&param_41), (&param_42));
share = _e535;
let _e536 = (*p_8);
let _e537 = wave;
let _e546 = c_8;
q_1 = ((((_e536 + (_e537 * 0.03f)) + (_e444 * 0.014f)) + (_e488 * (0.012f + (0.07f * _e515)))) - _e546);
if _e437 {
phi_4151_ = mix(0.82f, 1f, _e420);
} else {
phi_4151_ = 0.82f;
}
let _e550 = phi_4151_;
let _e552 = q_1[0u];
q_1[0u] = (_e552 * _e550);
let _e560 = share[0u];
let _e561 = (((0.1f + (0.2f * _e517)) * (0.8f + (0.8f * _e515))) * _e560);
let _e564 = given.uOwn[2i];
phi_4152_ = _e561;
if (_e564 > 0f) {
let _e568 = share[0u];
phi_4152_ = mix(_e561, ((0.07f + (0.1f * _e517)) * _e568), _e564);
}
let _e572 = phi_4152_;
phi_4158_ = _e572;
if (_e564 < 0f) {
phi_4158_ = mix(_e572, (((0.1f + (0.095f * f32(_e512))) + (0.05f * f32(_e496))) * (0.75f + (0.5f * _e517))), -(_e564));
}
let _e586 = phi_4158_;
let _e589 = given.uOwn[1i];
if (_e589 > 0f) {
let _e596 = q_1;
q_1 = (_e596 * vec2<f32>((1f + (1.1f * _e589)), (1f - (0.74f * _e589))));
}
let _e598 = q_1;
let _e600 = (length(_e598) / _e586);
phi_4159_ = _e600;
if (_e589 < 0f) {
phi_4159_ = mix(_e600, (abs((_e600 - 1f)) * (2.2f + (2.2f * _e420))), -(_e589));
}
let _e610 = phi_4159_;
let _e615 = exp(-(pow(_e610, (2f * mix(2.2f, 1f, _e515)))));
let _e617 = (-(_e610) * _e610);
let _e619 = exp((_e617 * 0.32f));
phi_4173_ = _e619;
phi_4170_ = _e615;
if _e437 {
let _e621 = (3f / (_e382 * _e586));
let _e627 = q_1[1u];
phi_4173_ = (_e619 * (1f - (0.5f * _e420)));
phi_4170_ = mix(_e615, (mix(_e615, smoothstep((0.87f + _e621), (0.87f - _e621), _e610), _e420) * (0.55f + (0.45f * clamp((0.5f - ((0.6f * _e627) / _e586)), 0f, 1f)))), _e420);
}
let _e640 = phi_4173_;
let _e642 = phi_4170_;
param_43 = _e512;
let _e643 = mePure_f((&param_43));
let _e644 = (_e512 == 4i);
if _e644 {
phi_4165_ = 0.14090124f;
} else {
phi_4165_ = select(0.309017f, -0.309017f, ((_e512 == 0i) || (_e512 == 3i)));
}
let _e651 = phi_4165_;
param_44 = _e643;
param_45 = select(0.95105654f, 0.9900237f, _e644);
param_46 = _e651;
let _e652 = meTurn_f((&param_44), (&param_45), (&param_46));
if _e644 {
phi_4167_ = -0.2789911f;
} else {
phi_4167_ = select(-0.58778524f, 0.58778524f, ((_e512 == 0i) || (_e512 == 3i)));
}
let _e659 = phi_4167_;
param_47 = _e643;
param_48 = select(0.809017f, 0.9602937f, _e644);
param_49 = _e659;
let _e660 = meTurn_f((&param_47), (&param_48), (&param_49));
let _e671 = ((mix((_e660 * 0.5f), mix(_e643, (_e652 + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((_e642 * _e642))), vec3(_e642)) * _e642) + ((_e660 * _e640) * 0.07f));
let _e676 = ((0.012f + ((1.5f * _e517) * _e517)) + (0.3f * _e517));
let _e678 = share[1u];
phi_4196_ = _e671;
if (_e678 < 1f) {
let _e680 = share[1u];
phi_4196_ = (_e671 * _e680);
}
let _e683 = phi_4196_;
let _e684 = (_e499 < 0f);
phi_1650_ = _e684;
if !(_e684) {
let _e688 = given.uOwn[3i];
phi_1650_ = (_e688 > 0f);
}
let _e691 = phi_1650_;
phi_4192_ = _e676;
if _e691 {
if _e644 {
phi_4177_ = 0f;
} else {
let _e694 = given.uOwn[3i];
phi_4177_ = (0.1f + (0.2f * max(_e694, 0f)));
}
let _e699 = phi_4177_;
phi_4192_ = (_e676 + _e699);
}
let _e702 = phi_4192_;
if _e426 {
if _e644 {
phi_4190_ = (1.1f * _e517);
} else {
phi_4190_ = (0.45f + (0.6f * _e517));
}
let _e709 = phi_4190_;
let _e711 = share[1u];
let _e712 = ((exp((_e617 * 1.1f)) * _e709) * _e711);
let _e716 = ((mix(_e643, _e652, vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.35f + _e702)) * _e712);
let _e721 = wax;
wax = (_e721 + vec4<f32>(_e716.x, _e716.y, _e716.z, _e712));
}
if _e644 {
let _e726 = given.uHits;
phi_4221_ = _e726;
} else {
if (_e512 == 1i) {
let _e729 = given.uCue;
phi_4220_ = _e729;
} else {
phi_4220_ = 0f;
}
let _e731 = phi_4220_;
phi_4221_ = _e731;
}
let _e733 = phi_4221_;
let _e734 = (1f - _e733);
let _e736 = (_e734 * select(3.2f, 2.2f, _e644));
let _e738 = ((_e652 + vec3<f32>(0.15f, 0.15f, 0.15f)) * _e733);
let _e746 = smoothstep(0f, 0.25f, _e734);
local_12 = ((_e510 + (_e683 * _e702)) + (((_e738 * 1f) * exp(-(pow(((_e610 - _e736) * 3.3333333f), 2f)))) * _e746));
phi_4322_ = _e508;
if _e426 {
let _e750 = (*p_8);
param_50 = _e512;
param_51 = _e515;
let _e751 = meAt_f((&param_50), (&param_51));
phi_4322_ = (_e508 + ((((_e738 * 0.8f) * exp(-(pow((((length((_e750 - _e751)) * 5f) - _e736) * 3.3333333f), 2f)))) * _e746) * step(0.5f, (1.5f - f32(_e496)))));
}
let _e768 = phi_4322_;
local_11 = _e768;
continue;
} else {
break;
}
continuing {
let _e976 = local_11;
phi_4260_ = _e976;
let _e979 = local_12;
phi_4215_ = _e979;
phi_4133_ = (_e512 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e969 = local_9;
phi_4115_ = _e969;
let _e972 = local_10;
phi_4104_ = _e972;
phi_4103_ = (_e496 + 1i);
}
}
let _e1002 = local_13;
phi_4113_ = _e1002;
if _e426 {
let _e772 = wax[3u];
let _e773 = smoothstep(0.34f, 0.39f, _e772);
let _e774 = wax[3u];
let _e776 = wax;
let _e778 = wax[3u];
let _e781 = (_e776.xyz / vec3(max(_e778, 0.05f)));
let _e787 = wax[3u];
let _e793 = wax[3u];
let _e803 = local_7;
phi_4113_ = mix(_e803, ((((_e781 * (0.3f + (0.75f * smoothstep(0.3f, 1.1f, _e774)))) * _e773) + (((_e781 * 0.16f) * _e787) * (1f - _e773))) + ((_e781 * 0.5f) * exp(-(pow(((_e793 - 0.41f) * 20f), 2f))))), vec3(_e425));
}
let _e806 = phi_4113_;
let _e807 = (_e806 * _e490);
phi_4119_ = _e807;
if _e426 {
let _e809 = local_8;
phi_4119_ = (_e807 + (_e809 * _e425));
}
let _e813 = phi_4119_;
let _e816 = given.uOwn[3i];
phi_4120_ = _e813;
if (_e816 > 0f) {
param_52 = _e377;
let _e818 = mePaper_f((&param_52));
param_53 = _e813;
param_54 = 1f;
let _e819 = mePaint_f((&param_53), (&param_54));
phi_4120_ = mix(_e813, (_e818 * _e819), vec3(_e816));
}
let _e824 = phi_4120_;
phi_4132_ = _e824;
if (_e816 < 0f) {
param_55 = _e377;
let _e826 = meWall_f((&param_55));
phi_4132_ = mix(_e824, ((_e826 * (1f - (0.5f * clamp(dot(_e824, vec3<f32>(0.3f, 0.3f, 0.3f)), 0f, 1f)))) + _e824), vec3(-(_e816)));
}
let _e837 = phi_4132_;
param_56 = ((_e391 * 0.7f) + vec2<f32>(3f, 3f));
let _e840 = hash21_f((&param_56));
let _e843 = (*p_8);
let _e844 = (_e843 - vec2<f32>(0.9f, -1.3f));
arc = _e844;
let _e845 = length(_e844);
let _e847 = arc[1u];
let _e849 = arc[0u];
let _e850 = atan2(_e847, _e849);
param_57 = vec2<f32>((_e845 * 130f), (_e850 * 5f));
let _e854 = noise_f((&param_57));
param_58 = vec2<f32>((_e845 * 41f), ((_e850 * 2f) + 9f));
let _e860 = noise_f((&param_58));
let _e862 = ((_e854 * 0.6f) + (0.4f * _e860));
let _e864 = (*p_8)[0u];
let _e867 = (*p_8)[1u];
let _e871 = given.uTime;
let _e877 = wave[0u];
let _e884 = (*p_8);
param_59 = -0.1f;
let _e891 = rot_f((&param_59));
let _e893 = wave;
w = ((((_e884 - vec2<f32>((-0.5f + (0.03f * sin((_e871 * 0.08f)))), 0.19f)) * _e891) + (_e893 * 0.05f)) + (_e444 * 0.02f));
let _e899 = w[0u];
let _e903 = w[1u];
let _e907 = w[0u];
let _e911 = w[1u];
let _e928 = given.uLevel;
let _e931 = (_e816 != 0f);
phi_2061_ = _e931;
if !(_e931) {
let _e935 = given.uOwn[4i];
phi_2061_ = (_e935 != 0f);
}
let _e938 = phi_2061_;
phi_2068_ = _e938;
if !(_e938) {
phi_2068_ = (_e419 != 0f);
}
let _e942 = phi_2068_;
if _e942 {
let _e946 = given.uOwn[4i];
phi_4128_ = (1f - max(abs(_e816), max(abs(_e946), abs(_e419))));
} else {
phi_4128_ = 1f;
}
let _e953 = phi_4128_;
param_60 = (_e391 + vec2<f32>(5f, 5f));
let _e957 = hash21_f((&param_60));
return ((_e837 + (((((vec3<f32>(0.55f, 0.66f, 0.82f) * ((0.05f * exp(-(pow(((((((_e864 * 0.6f) + _e867) + 0.12f) + (0.06f * sin((_e871 * 0.05f)))) + (_e877 * 0.12f)) * 5.882353f), 2f)))) + (0.035f * ((smoothstep(0.17f, 0.1f, abs(_e899)) * smoothstep(0.2f, 0.13f, abs(_e903))) * (0.4f + ((0.6f * smoothstep(0f, 0.018f, abs(_e907))) * smoothstep(0f, 0.018f, abs((_e911 - 0.02f))))))))) * (0.35f + ((1.3f * _e862) * _e862))) * (0.7f + (0.6f * _e840))) * (0.35f + _e928)) * _e953)) * (0.9f + (0.2f * _e957)));
}
fn meGel_f(q_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, cut: ptr<function, f32>, turn_1: ptr<function, f32>, way: ptr<function, vec2<f32>>, soft: ptr<function, f32>, rim: ptr<function, f32>, dd: ptr<function, f32>) -> f32 {
var b: vec2<f32>;
var param_61: f32;
var phi_4323_: f32;
var phi_4324_: f32;
var phi_4325_: f32;
let _e343 = (*q_2);
let _e345 = (*r_1);
let _e346 = (length(_e343) - _e345);
let _e347 = (*q_2);
let _e348 = (*way);
let _e352 = given.uOwn[1i];
phi_4323_ = _e346;
if (_e352 > 0f) {
let _e354 = (*turn_1);
let _e359 = given.uOwn[2i];
param_61 = ((0.16f * (_e354 - 3.5f)) * (1f - _e359));
let _e362 = rot_f((&param_61));
let _e363 = (*q_2);
let _e366 = (*r_1);
b = (abs((_e362 * _e363)) - (vec2<f32>(0.3f, 1.15f) * _e366));
let _e370 = b[0u];
let _e372 = b[1u];
let _e376 = (*cut);
(*cut) = (_e376 * (1f - _e352));
phi_4323_ = mix(_e346, max(_e370, _e372), _e352);
}
let _e379 = phi_4323_;
phi_4324_ = _e379;
if (_e352 < 0f) {
let _e381 = (*q_2);
let _e383 = (*r_1);
let _e387 = (*r_1);
phi_4324_ = mix(_e379, (abs((length(_e381) - (_e383 * 0.84f))) - (_e387 * 0.16f)), -(_e352));
}
let _e393 = phi_4324_;
let _e396 = (*cut);
(*dd) = mix(_e393, max(_e393, -(dot(_e347, _e348))), _e396);
let _e400 = given.uRes[1u];
let _e402 = (*soft);
let _e403 = ((1.5f / _e400) + _e402);
let _e405 = (*dd);
(*rim) = smoothstep((0.007f + _e403), 0f, abs((_e405 + 0.003f)));
let _e411 = given.uOwn[6i];
phi_4325_ = _e403;
if (_e411 < 0f) {
let _e415 = (*r_1);
let _e421 = (*rim);
(*rim) = (_e421 * (1f + _e411));
phi_4325_ = (_e403 + ((_e411 * -0.11f) * clamp((_e415 * 3f), 0f, 1f)));
}
let _e424 = phi_4325_;
let _e426 = (*dd);
return smoothstep(_e424, -(_e424), _e426);
}
fn meGels_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var homes: array<vec2<f32>, 5>;
var sizes: array<f32, 5>;
var c_9: vec2<f32>;
var param_66: vec2<f32>;
var param_67: i32;
var param_68: i32;
var share_1: vec2<f32>;
var param_69: i32;
var param_70: i32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: i32;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var tint: vec3<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var phi_4327_: vec3<f32>;
var phi_4326_: vec3<f32>;
var phi_4329_: vec3<f32>;
var phi_4328_: i32;
var phi_4352_: vec3<f32>;
var phi_4331_: i32;
var phi_2417_: bool;
var phi_2424_: bool;
var phi_4339_: f32;
var phi_4341_: f32;
var phi_4342_: f32;
var phi_4345_: f32;
var phi_4377_: vec3<f32>;
var phi_4360_: f32;
var phi_4362_: f32;
var phi_4364_: f32;
var phi_4366_: f32;
var phi_4367_: f32;
var phi_4399_: f32;
var phi_4392_: f32;
var phi_4389_: vec3<f32>;
var phi_4388_: vec3<f32>;
var phi_4394_: vec3<f32>;
var phi_4396_: f32;
var phi_4395_: vec3<f32>;
var phi_4423_: vec3<f32>;
var phi_4409_: f32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
let _e384 = given.uOwn[3i];
let _e385 = max(_e384, 0f);
let _e387 = max(-(_e384), 0f);
let _e390 = given.uOwn[6i];
let _e391 = max(_e390, 0f);
let _e392 = (_e385 > 0f);
phi_4327_ = vec3<f32>(0f, 0f, 0f);
if _e392 {
let _e393 = (*p_9);
param_62 = _e393;
let _e394 = mePaper_f((&param_62));
phi_4327_ = ((_e394 * _e385) * 0.95f);
}
let _e398 = phi_4327_;
let _e399 = (_e387 > 0f);
phi_4326_ = _e398;
if _e399 {
let _e400 = (*p_9);
param_63 = _e400;
let _e401 = meWall_f((&param_63));
phi_4326_ = (_e401 * _e387);
}
let _e404 = phi_4326_;
if (_e390 < 0f) {
let _e408 = (*p_9);
let _e411 = given.uTime;
param_64 = ((_e408 * 2f) + vec2<f32>(2f, (_e411 * 0.02f)));
let _e415 = fbm_f((&param_64));
let _e416 = (*p_9);
param_65 = ((_e416 * 2f) + vec2<f32>((11f - (_e411 * 0.017f)), 5f));
let _e422 = fbm_f((&param_65));
let _e426 = (*p_9);
(*p_9) = (_e426 + ((vec2<f32>(_e415, _e422) - vec2<f32>(0.48f, 0.48f)) * (_e390 * -0.5f)));
}
let _e429 = given.uTime;
let _e430 = (_e429 * 0.05f);
let _e432 = given.uTravel;
let _e434 = (_e430 + (_e432 * 0.015f));
let _e442 = vec2<f32>((0.05f + (0.12f * sin((_e429 * 0.04f)))), (0.02f + (0.06f * cos(_e430))));
let _e443 = (*p_9);
let _e445 = (*p_9);
let _e447 = dot((_e443 - _e442), (_e445 - _e442));
let _e452 = (0.3f + (1.1f * exp((_e447 * -6.25f))));
homes = array<vec2<f32>, 5>(vec2<f32>(-0.36f, -0.04f), vec2<f32>(-0.06f, 0.05f), vec2<f32>(0.27f, -0.1f), vec2<f32>(0.1f, 0.16f), vec2<f32>(0.5f, 0.12f));
sizes = array<f32, 5>(0.4f, 0.43f, 0.33f, 0.25f, 0.22f);
let _e455 = given.uOwn[0i];
phi_4329_ = _e404;
phi_4328_ = i32(ceil(((3f * max(_e455, 0f)) - 0.01f)));
loop {
let _e462 = phi_4329_;
let _e464 = phi_4328_;
local_14 = _e462;
if (_e464 >= 0i) {
phi_4352_ = _e462;
phi_4331_ = 0i;
loop {
let _e467 = phi_4352_;
let _e469 = phi_4331_;
local_15 = _e467;
if (_e469 < 5i) {
let _e471 = f32(_e469);
let _e473 = meLv[_e469];
let _e475 = homes[_e469];
c_9 = ((_e475 + (vec2<f32>(sin(((_e434 * (0.9f + (0.2f * _e471))) + (_e471 * 1.7f))), cos(((_e434 * (0.7f + (0.15f * _e471))) + (_e471 * 0.9f)))) * vec2<f32>(0.1f, 0.06f))) + ((vec2<f32>(sin((_e429 * 0.08f)), cos((_e429 * 0.063f))) * 0.012f) * (_e471 - 2f)));
let _e500 = (_e464 > 0i);
phi_2417_ = _e500;
if !(_e500) {
let _e504 = given.uOwn[2i];
phi_2417_ = (_e504 != 0f);
}
let _e507 = phi_2417_;
phi_2424_ = _e507;
if !(_e507) {
let _e511 = given.uOwn[7i];
phi_2424_ = (_e511 != 0f);
}
let _e514 = phi_2424_;
if _e514 {
let _e515 = c_9;
param_66 = _e515;
param_67 = _e469;
param_68 = _e464;
let _e516 = mePlace_f((&param_66), (&param_67), (&param_68));
c_9 = _e516;
}
param_69 = _e469;
param_70 = _e464;
let _e518 = c_9[1u];
param_71 = _e518;
let _e519 = meShare_f((&param_69), (&param_70), (&param_71));
share_1 = _e519;
let _e521 = sizes[_e469];
let _e526 = share_1[0u];
let _e527 = ((_e521 * (0.55f + (0.75f * _e473))) * _e526);
let _e528 = share_1[0u];
let _e530 = share_1[1u];
phi_4339_ = _e527;
if ((_e528 * _e530) < 1f) {
let _e533 = share_1[1u];
phi_4339_ = (_e527 * (0.02f + (0.98f * _e533)));
}
let _e538 = phi_4339_;
let _e541 = given.uOwn[2i];
phi_4342_ = _e538;
if (_e541 > 0f) {
let _e547 = given.uOwn[1i];
if _e500 {
let _e552 = share_1[0u];
phi_4341_ = _e552;
} else {
phi_4341_ = 1f;
}
let _e554 = phi_4341_;
phi_4342_ = mix(_e538, (((0.1f + (0.11f * _e473)) * (1f + (0.5f * max(_e547, 0f)))) * _e554), _e541);
}
let _e558 = phi_4342_;
phi_4345_ = _e558;
if (_e541 < 0f) {
phi_4345_ = mix(_e558, (((0.56f - (0.1f * _e471)) - (0.03f * f32(_e464))) * (0.75f + (0.4f * _e473))), -(_e541));
}
let _e571 = phi_4345_;
let _e575 = (_e471 - (floor((_e471 / 2f)) * 2f));
let _e581 = (((_e471 * 2.3f) + 0.6f) + (_e434 * select(0.25f, 0.8f, (_e575 > 0.5f))));
let _e584 = vec2<f32>(cos(_e581), sin(_e581));
let _e585 = (0.014f * _e471);
let _e587 = (*p_9);
let _e588 = c_9;
param_72 = ((_e587 - _e588) - vec2<f32>((0.02f + _e585), ((-0.02f - _e585) * 1.3f)));
param_73 = _e571;
param_74 = _e575;
param_75 = _e581;
param_76 = _e584;
param_77 = (0.022f + (0.012f * _e471));
let _e596 = meGel_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
let _e598 = (_e391 == 0f);
if ((_e384 == 0f) && _e598) {
phi_4377_ = (_e467 * (1f - (0.78f * _e596)));
} else {
phi_4377_ = (_e467 * (1f - ((_e596 * mix(mix(0.78f, 0.3f, _e385), 0f, _e391)) * mix(1f, 0.6f, _e387))));
}
let _e611 = phi_4377_;
let _e612 = (*p_9);
let _e613 = c_9;
param_80 = (_e612 - _e613);
param_81 = _e571;
param_82 = _e575;
param_83 = _e581;
param_84 = _e584;
param_85 = (0.0012f * (4f - _e471));
let _e617 = meGel_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
let _e618 = param_86;
let _e619 = param_87;
let _e620 = (_e581 + 0.7f);
let _e624 = (*p_9);
let _e625 = c_9;
let _e631 = clamp((0.5f + ((0.5f * dot((_e624 - _e625), vec2<f32>(cos(_e620), sin(_e620)))) / _e571)), 0f, 1f);
param_88 = _e469;
let _e632 = mePure_f((&param_88));
let _e633 = (_e469 == 4i);
if _e633 {
phi_4360_ = 0.14090124f;
} else {
phi_4360_ = select(0.309017f, -0.309017f, ((_e469 == 0i) || (_e469 == 3i)));
}
let _e640 = phi_4360_;
param_89 = _e632;
param_90 = select(0.95105654f, 0.9900237f, _e633);
param_91 = _e640;
let _e641 = meTurn_f((&param_89), (&param_90), (&param_91));
if _e633 {
phi_4362_ = -0.22427076f;
} else {
phi_4362_ = select(-0.48175368f, 0.48175368f, ((_e469 == 0i) || (_e469 == 3i)));
}
let _e648 = phi_4362_;
param_92 = _e632;
param_93 = select(0.87630665f, 0.9745269f, _e633);
param_94 = _e648;
let _e649 = meTurn_f((&param_92), (&param_93), (&param_94));
if _e633 {
phi_4364_ = -0.056518536f;
} else {
phi_4364_ = select(-0.12533323f, 0.12533323f, ((_e469 == 0i) || (_e469 == 3i)));
}
let _e657 = phi_4364_;
param_95 = _e632;
param_96 = select(0.9921147f, 0.9984015f, _e633);
param_97 = _e657;
let _e658 = meTurn_f((&param_95), (&param_96), (&param_97));
let _e667 = mix(mix((_e649 * 0.03f), (_e658 * 0.7f), vec3(smoothstep(0.05f, 0.75f, _e631))), ((_e641 * 1.2f) + vec3<f32>(0.12f, 0.09f, 0.06f)), vec3(smoothstep(0.68f, 1f, _e631)));
let _e673 = (((0.02f + ((0.8f * _e473) * _e473)) + (0.3f * _e473)) * _e452);
if _e633 {
let _e675 = given.uHits;
phi_4367_ = _e675;
} else {
if (_e469 == 1i) {
let _e678 = given.uCue;
phi_4366_ = _e678;
} else {
phi_4366_ = 0f;
}
let _e680 = phi_4366_;
phi_4367_ = _e680;
}
let _e682 = phi_4367_;
let _e686 = (*p_9);
let _e687 = c_9;
let _e697 = (_e682 * exp(-(pow(((length((_e686 - _e687)) - (((1f - _e682) * _e571) * 1.25f)) / (0.02f + (0.09f * _e571))), 2f))));
tint = _e632;
let _e699 = tint[0u];
let _e701 = tint[1u];
let _e704 = tint[2u];
tint = (_e632 / vec3(max(max(_e699, _e701), max(_e704, 0.2f))));
phi_4399_ = _e697;
phi_4392_ = _e673;
phi_4389_ = _e667;
phi_4388_ = _e611;
if _e392 {
let _e713 = tint;
param_98 = (_e713 * (0.25f + (1.3f * _e473)));
param_99 = mix((0.35f + (0.65f * smoothstep(0f, 0.9f, _e631))), 0.1f, _e391);
let _e717 = mePaint_f((&param_98), (&param_99));
let _e722 = tint;
param_100 = _e722;
param_101 = 1f;
let _e723 = mePaint_f((&param_100), (&param_101));
let _e733 = (1f - _e385);
phi_4399_ = (_e697 * (1f - (0.6f * _e385)));
phi_4392_ = (_e673 * _e733);
phi_4389_ = (_e667 * _e733);
phi_4388_ = ((_e611 * mix(vec3<f32>(1f, 1f, 1f), _e717, vec3((_e617 * _e385)))) * mix(vec3<f32>(1f, 1f, 1f), (_e723 * 0.8f), vec3((((_e618 * _e617) * _e385) * (0.35f + (0.65f * _e391))))));
}
let _e740 = phi_4399_;
let _e742 = phi_4392_;
let _e744 = phi_4389_;
let _e746 = phi_4388_;
let _e747 = (_e385 == 0f);
phi_4394_ = _e746;
if (_e399 && _e747) {
let _e749 = tint;
phi_4394_ = mix(_e746, (((_e744 + (_e749 * 0.06f)) * _e452) * (0.5f + _e473)), vec3((((_e617 * _e387) * 0.6f) * (1f - _e391))));
}
let _e762 = phi_4394_;
phi_4396_ = _e742;
phi_4395_ = _e744;
if (_e391 > 0f) {
phi_4396_ = (_e742 * (1f - (0.5f * _e391)));
phi_4395_ = (_e744 * (1f - (0.93f * _e391)));
}
let _e771 = phi_4396_;
let _e773 = phi_4395_;
let _e774 = tint;
let _e789 = ((_e762 * mix(vec3<f32>(1f, 1f, 1f), ((_e774 * 0.5f) + vec3<f32>(0.42f, 0.42f, 0.42f)), vec3((_e617 * (1f - max(_e385, _e391)))))) + (((_e773 * _e771) + (((_e641 + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e740) * 0.8f)) * _e617));
if (_e598 && _e747) {
phi_4423_ = (_e789 + (((((_e641 + vec3<f32>(0.15f, 0.15f, 0.15f)) * _e618) * _e617) * (0.03f + (0.2f * _e473))) * _e452));
} else {
phi_4423_ = (_e789 + (((((_e641 + vec3<f32>(0.15f, 0.15f, 0.15f)) * _e618) * _e617) * mix(((0.03f + (0.2f * _e473)) * _e452), (0.22f + (1.3f * _e473)), _e391)) * (1f - _e385)));
}
let _e813 = phi_4423_;
if _e633 {
phi_4409_ = 0.042398788f;
} else {
phi_4409_ = select(0.09410831f, -0.09410831f, ((_e469 == 0i) || (_e469 == 3i)));
}
let _e820 = phi_4409_;
param_102 = _e632;
param_103 = select(0.99556196f, 0.99910074f, _e633);
param_104 = _e820;
let _e821 = meTurn_f((&param_102), (&param_103), (&param_104));
let _e824 = max(_e619, 0f);
local_16 = (_e813 + ((((_e821 * _e771) * 0.16f) * exp((_e824 * -22.222221f))) * (1f - _e617)));
continue;
} else {
break;
}
continuing {
let _e844 = local_16;
phi_4352_ = _e844;
phi_4331_ = (_e469 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e840 = local_15;
phi_4329_ = _e840;
phi_4328_ = (_e464 - 1i);
}
}
let _e835 = local_14;
return _e835;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e334 = (*n);
return fract((sin((_e334 * 127.1f)) * 43758.547f));
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var f_1: vec2<f32>;
var a_1: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec3<f32>;
var phi_4437_: vec3<f32>;
var phi_4439_: vec3<f32>;
var phi_4444_: vec3<f32>;
var phi_4443_: vec3<f32>;
var phi_4452_: vec3<f32>;
var phi_4449_: vec3<f32>;
var phi_4445_: vec3<f32>;
var phi_3440_: bool;
var phi_4453_: vec3<f32>;
var phi_4456_: vec3<f32>;
var phi_4454_: f32;
let _e347 = given.uDrone;
meLv[0i] = _e347;
let _e350 = given.uPad;
meLv[1i] = _e350;
let _e353 = given.uTexture;
meLv[2i] = _e353;
let _e356 = given.uPhrase;
meLv[3i] = _e356;
let _e359 = given.uHits;
meLv[4i] = _e359;
let _e361 = (*p_10);
let _e364 = given.uOwn[0i];
if (_e364 < 0f) {
let _e366 = meLv[0i];
meLv[0i] = mix(_e366, clamp(((0.45f * (_e347 + _e350)) + (0.3f * _e353)), 0f, 1f), -(_e364));
}
let _e378 = given.uOwn[5i];
let _e379 = (_e378 > 0f);
phi_4439_ = vec3<f32>(1f, 1f, 1f);
if _e379 {
let _e380 = mix(-0.62f, -0.1f, _e378);
let _e382 = (*p_10)[1u];
let _e383 = (_e380 - _e382);
phi_4437_ = vec3<f32>(1f, 1f, 1f);
if (_e383 > 0f) {
let _e386 = log((_e383 + 0.05f));
let _e388 = (*p_10)[0u];
let _e392 = given.uTime;
param_105 = vec2<f32>((_e388 * 2.5f), ((_e386 * 8f) + (_e392 * 0.16f)));
let _e396 = noise_f((&param_105));
let _e397 = (*p_10)[0u];
param_106 = vec2<f32>((_e397 * 7f), ((_e386 * 19f) - (_e392 * 0.21f)));
let _e403 = noise_f((&param_106));
let _e406 = ((_e396 + (0.5f * _e403)) - 0.75f);
let _e407 = (*p_10)[0u];
(*p_10) = vec2<f32>((_e407 + ((0.05f * _e406) * clamp((_e383 * 6f), 0f, 1f))), ((_e380 + (_e383 * 1.05f)) + (((0.22f * _e406) * clamp((_e383 * 3f), 0f, 1f)) * (0.2f + _e383))));
phi_4437_ = (vec3<f32>(0.6f, 0.66f, 0.72f) * (0.85f + (0.3f * _e406)));
}
let _e427 = phi_4437_;
let _e435 = given.uOwn[3i];
phi_4439_ = (_e427 * (1f - ((0.5f * exp(-(pow((_e383 * 249.99998f), 2f)))) * (1f - max(_e435, 0f)))));
}
let _e442 = phi_4439_;
let _e445 = given.uOwn[4i];
phi_4444_ = vec3<f32>(0f, 0f, 0f);
phi_4443_ = _e442;
if (_e445 > 0f) {
let _e448 = (*p_10)[0u];
let _e450 = floor((_e448 * 17.24138f));
let _e451 = (*p_10)[0u];
let _e453 = ((_e451 * 17.24138f) - _e450);
let _e454 = (_e453 - 0.5f);
let _e458 = (0.5f - _e453);
param_107 = _e450;
let _e461 = hash11_f((&param_107));
let _e462 = (_e461 - 0.5f);
let _e467 = (*p_10)[0u];
(*p_10)[0u] = (_e467 + (_e445 * ((_e458 * 0.15079999f) + (_e462 * 0.028f))));
let _e485 = given.uLevel;
phi_4444_ = ((vec3<f32>(0.1f, 0.1f, 0.1f) * (_e445 * exp(-(pow(((_e453 + -0.19999999f) * 9f), 2f))))) * (0.3f + _e485));
phi_4443_ = (_e442 * mix(vec3<f32>(1f, 1f, 1f), vec3(((0.62f + (0.5f * (1f - ((4f * _e454) * _e454)))) + (0.1f * _e454))), vec3(_e445)));
}
let _e489 = phi_4444_;
let _e491 = phi_4443_;
phi_4452_ = _e489;
phi_4449_ = _e491;
if (_e445 < 0f) {
let _e493 = (*p_10);
let _e495 = ((_e493 + vec2<f32>(0f, 0.075f)) * vec2<f32>(4.347826f, 4.347826f));
let _e496 = floor(_e495);
let _e498 = ((_e495 - _e496) - vec2<f32>(0.5f, 0.5f));
f_1 = _e498;
a_1 = abs(_e498);
param_108 = (_e496 + vec2<f32>(5f, 5f));
let _e501 = hash22_f((&param_108));
let _e504 = a_1[0u];
let _e507 = a_1[1u];
let _e510 = pow((pow(_e504, 8f) + pow(_e507, 8f)), 0.125f);
let _e511 = smoothstep(0.45f, 0.42f, _e510);
let _e512 = smoothstep(0.28f, 0.43f, _e510);
let _e519 = (*p_10);
param_109 = (_e519 * 23f);
let _e521 = noise_f((&param_109));
let _e522 = (*p_10);
param_110 = ((_e522 * 23f) + vec2<f32>(7f, 7f));
let _e525 = noise_f((&param_110));
let _e530 = -(_e445);
let _e532 = (*p_10);
(*p_10) = (_e532 + (((((_e498 * (0.5f + (2f * _e512))) * -0.23f) + ((_e501 - vec2<f32>(0.5f, 0.5f)) * 0.06f)) + ((vec2<f32>(_e521, _e525) - vec2<f32>(0.5f, 0.5f)) * 0.012f)) * _e530));
let _e555 = f_1[0u];
let _e558 = f_1[1u];
phi_4452_ = (_e489 + ((vec3<f32>(0.8f, 0.85f, 0.9f) * (_e530 * _e511)) * (((0.1f * smoothstep(0.02f, 0f, abs((_e510 - 0.405f)))) * clamp(((0.4f - _e555) + _e558), 0f, 1f)) + 0.026f)));
phi_4449_ = (_e491 * mix(vec3<f32>(1f, 1f, 1f), vec3(mix((0.025f * smoothstep(0.5f, 0.45f, _e510)), ((0.72f + (0.4f * (1f - _e512))) + ((0.45f * _e512) * dot(_e498, vec2<f32>(-0.6f, 0.8f)))), _e511)), vec3(_e530)));
}
let _e566 = phi_4452_;
let _e568 = phi_4449_;
let _e570 = given.uVar;
if (_e570 > 0.5f) {
let _e572 = (*p_10);
param_111 = _e572;
let _e573 = meGels_f((&param_111));
phi_4445_ = _e573;
} else {
let _e574 = (*p_10);
param_112 = _e574;
let _e575 = meFrosted_f((&param_112));
phi_4445_ = _e575;
}
let _e577 = phi_4445_;
let _e578 = (_e445 != 0f);
phi_3440_ = _e578;
if !(_e578) {
phi_3440_ = _e379;
}
let _e581 = phi_3440_;
phi_4453_ = _e577;
if _e581 {
phi_4453_ = ((_e577 * _e568) + _e566);
}
let _e585 = phi_4453_;
phi_4456_ = _e585;
if (_e378 < 0f) {
param_113 = _e361;
let _e587 = meLeaves_f((&param_113));
let _e590 = given.uOwn[3i];
phi_4456_ = (_e585 * (vec3<f32>(1f, 1f, 1f) - (mix(vec3<f32>(0.82f, 0.82f, 0.82f), vec3<f32>(0.8f, 0.68f, 0.6f), vec3(max(_e590, 0f))) * _e587)));
}
let _e598 = phi_4456_;
let _e601 = given.uOwn[3i];
if (_e601 > 0f) {
phi_4454_ = mix(0.3f, 0.1f, _e601);
} else {
phi_4454_ = 0.3f;
}
let _e605 = phi_4454_;
param_114 = (_e598 * (1f - (_e605 * dot(_e361, _e361))));
let _e610 = meFilm_f((&param_114));
return _e610;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_115: f32;
var phi_4457_: f32;
let _e337 = given.uStand[0u];
param_115 = _e337;
let _e338 = rot_f((&param_115));
let _e339 = (*p_11);
(*p_11) = (_e338 * _e339);
let _e343 = given.uBend[0u];
if (_e343 > 1.5f) {
let _e345 = (6.2831855f / _e343);
let _e346 = (*p_11);
let _e347 = length(_e346);
if (_e347 > 0.00001f) {
let _e350 = (*p_11)[1u];
let _e352 = (*p_11)[0u];
phi_4457_ = atan2(_e350, _e352);
} else {
phi_4457_ = 0f;
}
let _e355 = phi_4457_;
let _e362 = abs(((_e355 - (floor((_e355 / _e345)) * _e345)) - (3.1415927f / _e343)));
(*p_11) = (vec2<f32>(cos(_e362), sin(_e362)) * _e347);
}
let _e369 = given.uBend[1u];
let _e371 = (*p_11);
let _e372 = (*p_11);
let _e377 = (*p_11);
(*p_11) = (_e377 * max(0.2f, (1f + ((0.55f * _e369) * dot(_e371, _e372)))));
let _e381 = given.uBend[2u];
let _e384 = (*p_11)[1u];
let _e387 = given.uTime;
let _e391 = (*p_11)[1u];
let _e399 = (*p_11)[0u];
let _e404 = (*p_11)[0u];
let _e413 = (*p_11);
(*p_11) = (_e413 + (vec2<f32>((sin(((_e384 * 9f) + (_e387 * 0.53f))) + (0.6f * sin(((_e391 * 21f) - (_e387 * 0.71f))))), (sin(((_e399 * 8f) - (_e387 * 0.47f))) + (0.6f * sin(((_e404 * 19f) + (_e387 * 0.67f)))))) * (0.02f * _e381)));
let _e415 = (*p_11);
let _e418 = given.uStand[3u];
let _e422 = given.uStand;
return ((_e415 / vec2(_e418)) + _e422.yz);
}
fn main_1() {
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: vec2<f32>;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: vec2<f32>;
var phi_4084_: vec2<f32>;
var phi_4085_: vec3<f32>;
let _e342 = gl_FragCoord_1[0u];
let _e345 = given.uRes[1u];
let _e347 = gl_FragCoord_1[1u];
let _e349 = gl_FragCoord_1;
let _e354 = vec4<f32>(_e342, (_e345 - _e347), _e349.z, _e349.w).xy;
let _e356 = given.uRes;
let _e360 = ((_e354 - (_e356 * 0.5f)) / vec2(_e345));
let _e362 = given.uSize;
let _e365 = (_e360 / vec2((0.5f + _e362)));
let _e367 = given.uWorld;
let _e368 = (_e367 > 0.5f);
phi_4084_ = _e365;
if _e368 {
param_116 = _e365;
let _e369 = worldStand_f((&param_116));
phi_4084_ = _e369;
}
let _e371 = phi_4084_;
param_117 = _e371;
let _e372 = render_f((&param_117));
let _e373 = max(_e372, vec3<f32>(0f, 0f, 0f));
phi_4085_ = _e373;
if _e368 {
param_118 = _e373;
param_119 = _e360;
let _e374 = worldColour_f((&param_118), (&param_119));
phi_4085_ = _e374;
}
let _e376 = phi_4085_;
param_120 = _e376;
let _e378 = given.uHue;
param_121 = _e378;
let _e379 = hueShift_f((&param_120), (&param_121));
param_122 = _e379;
let _e380 = grade_f((&param_122));
let _e382 = given.uTime;
param_123 = (_e354 + vec2((fract(_e382) * 91.7f)));
let _e387 = hash21_f((&param_123));
let _e392 = clamp((_e380 + vec3(((_e387 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e392.x, _e392.y, _e392.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
