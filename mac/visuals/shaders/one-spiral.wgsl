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
var<private> osSc: f32;
var<private> osPale: f32;
var<private> osWave: f32;
var<private> osEgg: f32;
var<private> osEggT: mat2x2<f32>;
var<private> osEggC: vec2<f32>;
var<private> osKnot: f32;
var<private> osKnotT: mat2x2<f32>;
var<private> osKnotC: vec2<f32>;
var<private> osHeart: vec2<f32>;
var<private> osSoft: f32;
var<private> osFar: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e337 = (*p);
(*p) = fract((_e337 * vec2<f32>(105.354f, 406.228f)));
let _e340 = (*p);
let _e341 = (*p);
let _e344 = (*p);
(*p) = (_e344 + vec2(dot(_e340, (_e341 + vec2<f32>(47.04f, 47.04f)))));
let _e348 = (*p)[0u];
let _e350 = (*p)[1u];
return fract((_e348 * _e350));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e337 = (*c);
let _e345 = (*c)[2u];
let _e349 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e337.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e349)) * _e345);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e339 = (*c_1);
let _e344 = (*c_1);
let _e350 = (*c_1)[2u];
let _e352 = (*c_1)[1u];
let _e355 = mix(vec4<f32>(_e339.z, _e339.y, -1f, 0.6666667f), vec4<f32>(_e344.y, _e344.z, 0f, -0.33333334f), vec4(step(_e350, _e352)));
q = _e355;
let _e358 = (*c_1)[0u];
let _e363 = (*c_1)[0u];
let _e368 = q[0u];
let _e369 = (*c_1)[0u];
r = mix(vec4<f32>(_e355.x, _e355.y, _e355.w, _e358), vec4<f32>(_e363, _e355.y, _e355.z, _e355.x), vec4(step(_e368, _e369)));
let _e374 = r[0u];
let _e376 = r[3u];
let _e378 = r[1u];
let _e380 = (_e374 - min(_e376, _e378));
let _e382 = r[2u];
let _e383 = r[3u];
let _e384 = r[1u];
let _e391 = r[0u];
let _e394 = r[0u];
return vec3<f32>(abs((_e382 + ((_e383 - _e384) / ((6f * _e380) + 0.000001f)))), (_e380 / (_e391 + 0.000001f)), _e394);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4453_: bool;
let _e341 = given.uCalm;
let _e342 = (_e341 <= 0f);
phi_4453_ = _e342;
if _e342 {
let _e344 = given.uPull;
phi_4453_ = (_e344 <= 0f);
}
let _e347 = phi_4453_;
if _e347 {
let _e348 = (*c_2);
return _e348;
}
let _e349 = (*c_2);
param = _e349;
let _e350 = gradeToHsv_f((&param));
h = _e350;
let _e352 = given.uArcMid;
let _e354 = given.uArcWide;
let _e356 = h[0u];
let _e364 = h[1u];
let _e367 = h[2u];
param_1 = vec3<f32>(fract((_e352 + (_e354 * sin((6.2831855f * (_e356 - 0.32f)))))), (_e364 * 0.9f), _e367);
let _e369 = gradeToRgb_f((&param_1));
let _e370 = (*c_2);
let _e372 = given.uPull;
(*c_2) = mix(_e370, _e369, vec3(_e372));
let _e375 = (*c_2);
let _e377 = (*c_2);
(*c_2) = mix(_e377, vec3(dot(_e375, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e341));
let _e381 = min(_e341, 0.5f);
let _e382 = (*c_2);
return ((_e382 * (1f - (0.2f * _e381))) + vec3((0.024f * _e381)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e338 = (*turn);
let _e339 = (_e338 * 6.2831855f);
let _e340 = cos(_e339);
let _e341 = (*c_3);
let _e343 = (*c_3);
let _e348 = (*c_3);
return (((_e341 * _e340) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e343) * sin(_e339))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e348)) * (1f - _e340)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e337 = (*c_4);
return dot(_e337, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4898_: f32;
var phi_4899_: vec3<f32>;
var phi_4900_: f32;
let _e341 = (*c_5);
let _e345 = given.uTouch[0u];
(*c_5) = (min(_e341, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e345)));
let _e349 = (*c_5);
let _e352 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e349, vec3((1f + (select(1.1f, 0.7f, (_e352 < 0f)) * _e352)))), vec3<f32>(0f, 0f, 0f));
let _e360 = (*c_5);
param_2 = _e360;
let _e361 = worldLight_f((&param_2));
let _e364 = given.uTouch[3u];
phi_4898_ = _e361;
if (_e364 > 0f) {
let _e366 = (*c_5);
(*c_5) = max((_e366 + vec3((_e364 * (1f - (2f * min(_e361, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e374 = (*c_5);
param_3 = _e374;
let _e375 = worldLight_f((&param_3));
phi_4898_ = _e375;
}
let _e377 = phi_4898_;
let _e379 = given.uToned;
if (_e379 > 0f) {
let _e381 = clamp(_e377, 0f, 1f);
if (_e381 < 0.5f) {
let _e385 = given.uTones[0i];
let _e388 = given.uTones[1i];
phi_4899_ = mix(_e385, _e388, vec3(smoothstep(0f, 0.5f, _e381)));
} else {
let _e394 = given.uTones[1i];
let _e397 = given.uTones[2i];
phi_4899_ = mix(_e394, _e397, vec3(smoothstep(0.5f, 1f, _e381)));
}
let _e402 = phi_4899_;
let _e403 = (*c_5);
(*c_5) = mix(_e403, _e402, vec3(_e379));
}
let _e406 = (*c_5);
param_4 = _e406;
let _e407 = worldLight_f((&param_4));
let _e409 = (*c_5);
let _e412 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e407), _e409, vec3((1f + (select(1.2f, 1f, (_e412 < 0f)) * _e412)))), vec3<f32>(0f, 0f, 0f));
let _e422 = given.uMist[3u];
if (_e422 > 0f) {
let _e425 = (*p_1)[1u];
let _e427 = clamp((0.5f + _e425), 0f, 1f);
let _e429 = given.uMistFrom;
if (_e429 < 0f) {
phi_4900_ = mix(1f, (1f - _e427), -(_e429));
} else {
phi_4900_ = mix(1f, _e427, _e429);
}
let _e436 = phi_4900_;
let _e437 = (*c_5);
let _e439 = given.uMist;
(*c_5) = mix(_e437, _e439.xyz, vec3(clamp((_e422 * mix(1f, (1.4f * _e436), abs(_e429))), 0f, 1f)));
}
let _e448 = (*c_5);
let _e450 = given.uEdge;
let _e451 = (*p_1);
return (_e448 * (1f - (_e450 * smoothstep(0.3f, 1.05f, length((_e451 * vec2<f32>(0.8f, 1.1f)))))));
}
fn osCord_f(x: ptr<function, f32>, s: ptr<function, f32>, out: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>, seen: ptr<function, f32>) -> vec3<f32> {
let _e341 = (*x);
let _e342 = (*x);
let _e348 = given.uLoop;
let _e352 = (2.36f + (0.42f * sin((6.2831855f * _e348))));
let _e353 = (*s);
let _e354 = (*x);
let _e362 = (*x);
let _e364 = (*out);
let _e373 = (*seen);
let _e376 = (*col);
let _e379 = (*x);
let _e384 = (*col);
return (((_e376 * max((((0.3f + (0.62f * sqrt(max(0f, (1f - (_e341 * _e342)))))) + ((0.42f * _e362) * dot(_e364, vec2<f32>(cos(_e352), sin(_e352))))) * mix(0.82f, (0.66f + (0.46f * sin((3.1415927f * fract((_e353 + (0.32f * _e354))))))), _e373)), 0f)) * (1f - smoothstep(0.72f, 1f, abs(_e379)))) + (_e384 * 0.04f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e337 = (*a);
let _e338 = cos(_e337);
let _e339 = (*a);
let _e340 = sin(_e339);
return mat2x2<f32>(vec2<f32>(_e338, -(_e340)), vec2<f32>(_e340, _e338));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e342 = (*p_2);
let _e343 = floor(_e342);
let _e344 = (*p_2);
let _e345 = fract(_e344);
f = ((_e345 * _e345) * (vec2<f32>(3f, 3f) - (_e345 * 2f)));
param_5 = _e343;
let _e350 = hash21_f((&param_5));
param_6 = (_e343 + vec2<f32>(1f, 0f));
let _e352 = hash21_f((&param_6));
let _e354 = f[0u];
param_7 = (_e343 + vec2<f32>(0f, 1f));
let _e357 = hash21_f((&param_7));
param_8 = (_e343 + vec2<f32>(1f, 1f));
let _e359 = hash21_f((&param_8));
let _e360 = f[0u];
let _e363 = f[1u];
return mix(mix(_e350, _e352, _e354), mix(_e357, _e359, _e360), _e363);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_4628_: f32;
var phi_4627_: f32;
var phi_4626_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4628_ = 0.5f;
phi_4627_ = 0f;
phi_4626_ = 0i;
loop {
let _e340 = phi_4628_;
let _e342 = phi_4627_;
let _e344 = phi_4626_;
local = _e342;
if (_e344 < 5i) {
let _e346 = (*p_3);
param_9 = _e346;
let _e347 = noise_f((&param_9));
param_10 = 0.5f;
let _e350 = rot_f((&param_10));
let _e351 = (*p_3);
(*p_3) = (((_e350 * _e351) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e340 * 0.5f);
local_2 = (_e342 + (_e340 * _e347));
continue;
} else {
break;
}
continuing {
let _e361 = local_1;
phi_4628_ = _e361;
let _e364 = local_2;
phi_4627_ = _e364;
phi_4626_ = (_e344 + 1i);
}
}
let _e358 = local;
return _e358;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_386_: bool;
var phi_393_: bool;
var phi_400_: bool;
let _e338 = (*uv)[0u];
let _e339 = (_e338 < 0f);
phi_386_ = _e339;
if !(_e339) {
let _e341 = (*uv)[0u];
phi_386_ = (_e341 > 1f);
}
let _e344 = phi_386_;
phi_393_ = _e344;
if !(_e344) {
let _e347 = (*uv)[1u];
phi_393_ = (_e347 < 0f);
}
let _e350 = phi_393_;
phi_400_ = _e350;
if !(_e350) {
let _e353 = (*uv)[1u];
phi_400_ = (_e353 > 1f);
}
let _e356 = phi_400_;
if _e356 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e357 = (*uv);
let _e358 = textureSample(uMapT, uMapS, _e357);
return _e358;
}
fn osInks_f(p_4: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>, lit: ptr<function, f32>, sheet: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>, pale: ptr<function, vec3<f32>>) {
var m: vec4<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var phi_4665_: vec3<f32>;
var phi_4666_: vec3<f32>;
var phi_4668_: vec3<f32>;
var phi_4669_: vec3<f32>;
let _e346 = (*p_4)[0u];
let _e350 = (*p_4)[1u];
param_11 = vec2<f32>((0.5f + (_e346 * 0.56f)), (0.5f - _e350));
let _e353 = piece_f((&param_11));
m = _e353;
let _e355 = (*sheet)[0u];
let _e356 = osPale;
if (_e356 > 0f) {
let _e360 = given.uKind[2i];
let _e363 = given.uKind[1i];
let _e364 = osPale;
phi_4665_ = mix(_e360, _e363, vec3(_e364));
} else {
let _e369 = given.uKind[2i];
phi_4665_ = _e369;
}
let _e371 = phi_4665_;
let _e374 = m[3u];
let _e378 = m[3u];
let _e382 = given.uOwn[5i];
let _e383 = (_e382 < 0f);
let _e387 = mix(_e371, (_e353.xyz / vec3(max(_e374, 0.02f))), vec3((clamp(_e378, 0f, 1f) * select(0.55f, 0.38f, _e383))));
let _e390 = given.uOwn[6i];
phi_4666_ = _e387;
if (_e390 > 0f) {
let _e394 = given.uKind[0i];
let _e397 = given.uKind[1i];
let _e398 = (*turn_1);
let _e407 = given.uKind[2i];
let _e410 = given.uKind[3i];
let _e411 = (*turn_1);
let _e418 = (*turn_1);
phi_4666_ = mix(_e387, mix(mix(_e394, _e397, vec3((0.5f + (0.5f * sin((_e398 * 1.9f)))))), mix(_e407, _e410, vec3((0.5f + (0.5f * sin((_e411 * 1.1f)))))), vec3((0.5f + (0.5f * sin(((_e418 * 0.77f) + 1f)))))), vec3((0.7f * _e390)));
}
let _e430 = phi_4666_;
(*pale) = vec3<f32>(0.95f, 0.93f, 0.89f);
if _e383 {
let _e431 = (*p_4);
param_12 = ((_e431 * 7f) + vec2<f32>(3f, 3f));
let _e434 = fbm_f((&param_12));
let _e439 = given.uKind[0i];
let _e443 = (*lit);
let _e448 = (*sheet);
let _e449 = (*lit);
let _e454 = (*sheet);
(*sheet) = mix(_e454, mix((mix((_e439 * 0.8f), ((_e430 * 1.18f) + vec3<f32>(0.09f, 0.09f, 0.09f)), vec3(smoothstep(0.08f, 0.7f, _e443))) * (0.86f + (0.28f * _e434))), _e448, vec3((0.5f * smoothstep(0.8f, 1.15f, _e449)))), vec3((_e382 * -0.92f)));
}
if (_e382 > 0f) {
let _e460 = (*dark);
let _e463 = given.uKind[0i];
let _e466 = max(_e390, 0f);
let _e471 = (*lit);
(*dark) = mix(_e460, mix(mix((_e463 * 0.62f), (_e430 * 0.6f), vec3(_e466)), (_e430 * mix(0.85f, 1f, _e466)), vec3(smoothstep(0.1f, 0.8f, _e471))), vec3((_e382 * 0.95f)));
let _e478 = (*pale);
let _e481 = given.uKind[3i];
let _e482 = (*lit);
(*pale) = mix(_e478, ((mix(_e430, _e481, vec3(smoothstep(0.55f, 1.05f, _e482))) * 1.08f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e382));
}
let _e492 = given.uOwn[4i];
if (_e492 > 0f) {
let _e494 = (*sheet);
let _e495 = (*sheet);
if _e383 {
let _e497 = (*sheet);
phi_4668_ = (_e497 * 2.4f);
} else {
phi_4668_ = vec3<f32>(0f, 0f, 0f);
}
let _e500 = phi_4668_;
(*sheet) = mix(_e494, mix((_e495 * vec3<f32>(0.46f, 0.45f, 0.44f)), (vec3<f32>(0.028f, 0.028f, 0.034f) + (_e500 * 0.06f)), vec3(smoothstep(0.4f, 1f, _e492))), vec3(smoothstep(0f, 0.5f, _e492)));
}
if (_e492 > 0.5f) {
let _e517 = (*dark);
(*dark) = (_e517 * (1f - ((0.9f * smoothstep(0.5f, 1f, _e492)) * (1f - (0.6f * max(_e382, 0f))))));
}
if (_e492 < 0f) {
let _e520 = (*sheet);
if _e383 {
let _e523 = given.uKind[0i];
let _e524 = (*sheet);
phi_4669_ = mix(_e523, _e524, vec3((-0.6f * _e382)));
} else {
let _e530 = given.uKind[0i];
phi_4669_ = _e530;
}
let _e532 = phi_4669_;
(*sheet) = mix(_e520, (_e532 * mix(0.95f, 1f, _e355)), vec3(-(_e492)));
}
return;
}
fn osOther_f() -> bool {
var phi_1848_: bool;
let _e338 = given.uOwn[4i];
let _e339 = (_e338 != 0f);
phi_1848_ = _e339;
if !(_e339) {
let _e343 = given.uOwn[5i];
phi_1848_ = (_e343 != 0f);
}
let _e346 = phi_1848_;
return _e346;
}
fn osDots_f(x_1: ptr<function, f32>, y: ptr<function, f32>, room: ptr<function, f32>, w: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e343 = given.uOwn[6i];
let _e345 = (*w);
let _e346 = (*w);
let _e348 = (*px);
let _e353 = (*y);
let _e355 = (*room);
(*y) = max((abs(_e353) - ((0.5f * _e355) * (_e343 + 1f))), 0f);
let _e361 = (*x_1);
let _e362 = (*y);
let _e366 = (*px);
let _e368 = (*room);
return clamp(((mix(_e345, sqrt(((max(_e346, 0f) * _e348) * 0.64f)), -(_e343)) - length(vec2<f32>(_e361, (((_e362 * min(1f, (_e343 * -4f))) * _e366) / max(_e368, 1f))))) + 0.5f), 0f, 1f);
}
fn osCover_f(x_2: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e338 = (*x_2);
let _e340 = (*w_1);
let _e342 = (*x_2);
let _e344 = (*w_1);
return (max(0f, (min((_e338 + 0.62f), _e340) - max((_e342 - 0.62f), -(_e344)))) * 0.8064516f);
}
fn osPaleCov_f(lit_1: ptr<function, f32>, depth: ptr<function, f32>) -> f32 {
let _e338 = (*lit_1);
let _e342 = (*depth);
let _e347 = given.uOwn[4i];
return (clamp(mix(0.16f, (0.02f + (0.8f * smoothstep(0.3f, 1.1f, _e338))), _e342), 0f, 1f) * min(1f, (abs(_e347) * 2f)));
}
fn osSwell_f(r_1: ptr<function, f32>) -> f32 {
let _e337 = (*r_1);
let _e339 = given.uCue;
let _e342 = (_e337 - (0.9f * (1f - _e339)));
let _e345 = given.uMic;
let _e347 = (*r_1);
let _e349 = (*r_1);
return (((0.3f * _e345) * exp(((-(_e347) * _e349) * 14f))) + ((0.34f * _e339) * exp(((_e342 * -4.5f) * (_e342 * 4.5f)))));
}
fn osBeads_f(c_6: ptr<function, vec2<f32>>) -> f32 {
var phi_4664_: f32;
var phi_4663_: i32;
var local_3: f32;
var local_4: f32;
phi_4664_ = 0f;
phi_4663_ = 0i;
loop {
let _e338 = phi_4664_;
let _e340 = phi_4663_;
local_3 = _e338;
if (_e340 < 7i) {
let _e342 = f32(_e340);
let _e344 = ((_e342 * 2.39996f) + 0.7f);
let _e345 = (*c_6);
let _e353 = (_e345 - ((vec2<f32>(cos(_e344), sin(_e344)) * 0.145f) * sqrt((_e342 + 0.6f))));
let _e354 = dot(_e353, _e353);
local_4 = (_e338 + exp((_e354 * -1700f)));
continue;
} else {
break;
}
continuing {
let _e367 = local_4;
phi_4664_ = _e367;
phi_4663_ = (_e340 + 1i);
}
}
let _e361 = given.uKeys;
let _e363 = local_3;
return (_e363 * _e361);
}
fn osBlot_f(c_7: ptr<function, vec2<f32>>) -> f32 {
var phi_4662_: f32;
let _e338 = given.uHits;
let _e339 = (1f - _e338);
let _e341 = (2.2f + (3.4f * _e339));
let _e342 = (*c_7);
let _e348 = (_e342 - ((vec2<f32>(cos(_e341), sin(_e341)) * _e339) * 0.62f));
let _e350 = clamp((_e338 * 1.6f), 0f, 1f);
let _e357 = (_e350 * exp((-(dot(_e348, _e348)) / (0.0105f - (0.004f * _e339)))));
let _e360 = given.uOwn[7i];
phi_4662_ = _e357;
if (_e360 > 0f) {
let _e362 = (*c_7);
let _e366 = ((length(_e362) - 0.1f) - (0.5f * _e339));
phi_4662_ = max(_e357, (((0.75f * _e360) * _e350) * exp(((_e366 * -9f) * (_e366 * 9f)))));
}
let _e376 = phi_4662_;
return _e376;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e337 = (*x_3);
let _e339 = (clamp(_e337, 0f, 1f) * 15f);
let _e341 = i32(floor(_e339));
let _e344 = given.uBands[_e341];
let _e349 = given.uBands[min((_e341 + 1i), 15i)];
return mix(_e344, _e349, fract(_e339));
}
fn smin_f(a_1: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e339 = (*b);
let _e340 = (*a_1);
let _e343 = (*k);
let _e346 = clamp((0.5f + ((0.5f * (_e339 - _e340)) / _e343)), 0f, 1f);
let _e347 = (*b);
let _e348 = (*a_1);
let _e350 = (*k);
return (mix(_e347, _e348, _e346) - ((_e350 * _e346) * (1f - _e346)));
}
fn osMax_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
var param_15: f32;
let _e342 = (*a_2);
let _e344 = (*b_1);
param_13 = -(_e342);
param_14 = -(_e344);
let _e346 = (*k_1);
param_15 = _e346;
let _e347 = smin_f((&param_13), (&param_14), (&param_15));
return -(_e347);
}
fn osHigh_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var m_1: vec2<f32>;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var e: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var e_1: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var e_2: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var phi_4629_: f32;
var phi_4630_: f32;
var phi_4633_: f32;
var phi_4634_: f32;
var phi_4631_: i32;
var phi_4655_: f32;
var local_5: f32;
var phi_4640_: f32;
var phi_4636_: f32;
var phi_4635_: i32;
var phi_4653_: f32;
var local_6: f32;
var phi_4637_: f32;
var phi_4643_: f32;
var phi_4641_: f32;
var phi_4647_: f32;
var phi_4645_: f32;
var phi_4644_: i32;
var phi_4650_: f32;
var local_7: f32;
var phi_4648_: f32;
var phi_4649_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e357 = (*p_5);
let _e358 = osSc;
let _e360 = (_e357 / vec2(_e358));
q_1 = _e360;
osPale = 0f;
let _e362 = q_1[0u];
let _e365 = q_1[1u];
let _e368 = q_1[1u];
let _e370 = q_1[0u];
let _e377 = q_1[0u];
let _e379 = q_1[1u];
let _e382 = q_1[0u];
let _e390 = (0.5f + (0.5f * sin((((_e362 * 5.2f) - (_e365 * 7.6f)) + (1.3f * sin((((_e368 * 3.1f) + (_e370 * 1.4f)) + 0.6f)))))));
let _e393 = (0.5f + (0.5f * sin((((_e377 * 9f) + (_e379 * 4.2f)) + (1.1f * sin(((_e382 * 3.7f) - 1f)))))));
let _e396 = q_1[0u];
let _e405 = ((((0.03f * _e390) * _e390) * (0.55f + (0.45f * sin(((_e396 * 2.2f) + 1.9f))))) + ((0.012f * _e393) * _e393));
let _e406 = q_1[0u];
let _e408 = q_1[1u];
let _e411 = q_1[0u];
let _e413 = q_1[1u];
let _e420 = q_1[0u];
let _e422 = q_1[1u];
let _e430 = given.uTravel;
let _e434 = (((((_e406 * 5f) - (_e408 * 8.5f)) + (0.9f * sin((((_e411 * 3.4f) + (_e413 * 1.5f)) + 0.4f)))) + (0.5f * sin((((_e420 * 6.5f) - (_e422 * 2f)) + 2f)))) - (6.2831855f * fract((_e430 * 0.011f))));
let _e440 = (0.5f + (0.5f * sin((_e434 + (0.85f * cos(_e434))))));
let _e444 = q_1[0u];
let _e446 = q_1[1u];
let _e454 = osWave;
let _e455 = mix(_e405, ((0.4f * _e405) + (((0.17f * _e440) * _e440) * (0.75f + (0.25f * sin(((_e444 * 4f) + (_e446 * 3f))))))), _e454);
let _e458 = given.uOwn[3i];
phi_4629_ = _e455;
if (_e458 != 0f) {
phi_4629_ = (_e455 * (1f - (0.9f * abs(_e458))));
}
let _e465 = phi_4629_;
let _e468 = given.uOwn[2i];
let _e469 = (_e468 > 0f);
phi_4630_ = _e465;
if _e469 {
phi_4630_ = (_e465 * (1f - ((0.75f * _e468) * (1f - max(_e458, 0f)))));
}
let _e477 = phi_4630_;
phi_4633_ = _e477;
if (_e458 > 0f) {
param_16 = 0.5f;
let _e479 = rot_f((&param_16));
m_1 = (((_e479 * _e360) * 3.1f) + (sin(((_e360.yx * 5.3f) + vec2<f32>(0.4f, 2.1f))) * 0.35f));
let _e489 = m_1[0u];
let _e491 = m_1[1u];
let _e499 = (1f - abs(sin((_e489 + (0.8f * sin(((_e491 * 0.9f) + 1f)))))));
let _e500 = m_1[1u];
let _e502 = m_1[0u];
let _e505 = m_1[0u];
let _e512 = (1f - abs(sin((((_e500 * 1.7f) + (_e502 * 0.9f)) + (0.7f * sin((_e505 * 2.3f)))))));
let _e513 = m_1[0u];
let _e515 = m_1[1u];
let _e518 = m_1[1u];
phi_4633_ = (_e477 + (_e458 * (((((0.24f * _e499) * _e499) * (0.5f + (0.5f * _e512))) + ((0.09f * _e512) * _e512)) + ((0.022f * (1f - abs(sin((((_e513 * 4.1f) - (_e515 * 2.9f)) + (1.2f * sin((_e518 * 3f)))))))) * _e499))));
}
let _e540 = phi_4633_;
phi_4640_ = _e540;
if _e469 {
let _e542 = _e360.yx;
phi_4634_ = -0.2f;
phi_4631_ = 0i;
loop {
let _e553 = phi_4634_;
let _e555 = phi_4631_;
local_5 = _e553;
if (_e555 < 2i) {
let _e557 = f32(_e555);
let _e560 = ((((_e360 * vec2<f32>(5.2f, 6f)) + (sin(((_e542 * vec2<f32>(7.3f, 9.1f)) + vec2<f32>(0.6f, 2.4f))) * 0.23f)) + (sin((_e542 * vec2<f32>(17f, 13f))) * 0.2f)) + vec2((0.5f * _e557)));
let _e561 = floor(_e560);
param_17 = ((_e561 + vec2((37f * _e557))) + vec2<f32>(3f, 3f));
let _e568 = hash21_f((&param_17));
let _e570 = fract((_e568 * 41.7f));
let _e572 = (0.3f + (0.17f * _e568));
param_18 = (_e570 * 6f);
let _e574 = rot_f((&param_18));
let _e583 = (((_e574 * ((_e560 - _e561) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(1f, (1.18f + (0.3f * _e570)))) + vec2((0.06f * (_e568 - 0.5f))));
let _e586 = (dot(_e583, _e583) / (_e572 * _e572));
if (_e586 < 1f) {
phi_4655_ = ((0.62f * _e572) * sqrt((1f - _e586)));
} else {
phi_4655_ = (-0.5f * (sqrt(_e586) - 1f));
}
let _e596 = phi_4655_;
local_8 = max(_e553, ((_e596 * 0.26f) + (0.02f * _e570)));
continue;
} else {
break;
}
continuing {
let _e823 = local_8;
phi_4634_ = _e823;
phi_4631_ = (_e555 + 1i);
}
}
let _e611 = local_5;
let _e612 = (_e611 + ((0.022f + ((0.6f * max(_e458, 0f)) * _e540)) - (0.3f * (1f - smoothstep(0.5f, 1f, _e468)))));
let _e613 = osPale;
osPale = max(_e613, smoothstep(-0.006f, 0.008f, (_e612 - _e540)));
param_19 = _e540;
param_20 = _e612;
param_21 = 0.006f;
let _e617 = osMax_f((&param_19), (&param_20), (&param_21));
phi_4640_ = _e617;
}
let _e619 = phi_4640_;
phi_4643_ = _e619;
if (_e468 < 0f) {
let _e621 = (_e360 - vec2<f32>(-0.1f, 0.01f));
e = _e621;
let _e622 = length(_e621);
let _e624 = e[1u];
let _e626 = e[0u];
phi_4636_ = -0.3f;
phi_4635_ = 0i;
loop {
let _e630 = phi_4636_;
let _e632 = phi_4635_;
local_6 = _e630;
local_10 = _e630;
if (_e632 < 3i) {
let _e634 = f32(_e632);
let _e642 = abs(sin(((0.5f * (7f - _e634)) * ((atan2(_e624, (_e626 + 0.000001f)) + (0.5f * _e634)) + 0.1f))));
let _e650 = (_e622 / ((0.52f - (0.16f * _e634)) * (0.42f + (0.58f * sqrt((_e642 + 0.01f))))));
let _e660 = ((((0.045f * _e634) + 0.02f) + (((0.13f * _e650) * _e650) * _e642)) + ((0.05f * _e642) * (1f - _e650)));
if (_e650 < 1f) {
phi_4653_ = _e660;
} else {
phi_4653_ = (_e660 - ((_e650 - 1f) * 1.6f));
}
let _e666 = phi_4653_;
local_9 = max(_e630, _e666);
continue;
} else {
break;
}
continuing {
let _e830 = local_9;
phi_4636_ = _e830;
phi_4635_ = (_e632 + 1i);
}
}
let _e670 = ((_e622 * _e622) * 192.3077f);
let _e836 = local_10;
phi_4637_ = _e836;
if (_e670 < 1f) {
let _e677 = local_6;
phi_4637_ = max(_e677, (0.16f + (0.11f * sqrt((1f - _e670)))));
}
let _e680 = phi_4637_;
let _e685 = (_e680 - (0.5f * (1f - smoothstep(0.5f, 1f, -(_e468)))));
let _e686 = osPale;
osPale = max(_e686, smoothstep(-0.006f, 0.008f, (_e685 - _e619)));
param_22 = _e619;
param_23 = _e685;
param_24 = 0.008f;
let _e690 = osMax_f((&param_22), (&param_23), (&param_24));
phi_4643_ = _e690;
}
let _e692 = phi_4643_;
let _e693 = osEgg;
phi_4647_ = _e692;
if (_e693 > 0.001f) {
let _e695 = osEggT;
let _e696 = osEggC;
e_1 = (_e695 * (_e360 - _e696));
let _e700 = e_1[0u];
let _e704 = e_1[1u];
e_1[1u] = (_e704 * (1f + (0.48f * _e700)));
let _e706 = e_1[0u];
let _e707 = e_1[0u];
let _e710 = e_1[1u];
let _e711 = e_1[1u];
let _e714 = (((_e706 * _e707) * 8.2f) + ((_e710 * _e711) * 14f));
if (_e714 < 1f) {
phi_4641_ = (0.225f * sqrt((1f - _e714)));
} else {
phi_4641_ = (-0.6f * (sqrt(_e714) - 1f));
}
let _e723 = phi_4641_;
let _e725 = osEgg;
let _e728 = ((_e723 + 0.035f) - (0.26f * (1f - _e725)));
osPale = smoothstep(-0.01f, 0.012f, (_e728 - _e692));
param_25 = _e692;
param_26 = _e728;
param_27 = 0.016f;
let _e731 = osMax_f((&param_25), (&param_26), (&param_27));
phi_4647_ = _e731;
}
let _e733 = phi_4647_;
let _e734 = osKnot;
phi_4648_ = _e733;
if (_e734 > 0.001f) {
let _e736 = osKnotT;
let _e737 = osKnotC;
let _e739 = (_e736 * (_e360 - _e737));
e_2 = _e739;
let _e742 = e_2[1u];
let _e744 = e_2[0u];
phi_4645_ = -1f;
phi_4644_ = 0i;
loop {
let _e749 = phi_4645_;
let _e751 = phi_4644_;
local_7 = _e749;
if (_e751 < 2i) {
let _e755 = ((atan2(_e742, (_e744 + 0.000001f)) * 1.5f) + (3.1415927f * f32(_e751)));
let _e757 = (0.098f * cos(_e755));
let _e759 = sin(_e755);
let _e762 = ((0.147f * _e759) / (_e757 + 0.233f));
let _e768 = (abs((length(_e739) - (0.232f + _e757))) / sqrt((1f + (_e762 * _e762))));
if (_e768 < 0.058f) {
phi_4650_ = sqrt((0.0033639998f - (_e768 * _e768)));
} else {
phi_4650_ = ((0.058f - _e768) * 3f);
}
let _e777 = phi_4650_;
local_11 = max(_e749, ((_e777 + (0.055f * _e759)) + 0.05f));
continue;
} else {
break;
}
continuing {
let _e842 = local_11;
phi_4645_ = _e842;
phi_4644_ = (_e751 + 1i);
}
}
let _e783 = osKnot;
let _e788 = local_7;
let _e789 = (_e788 + (0.03f - (0.2f * (1f - _e783))));
let _e790 = osPale;
osPale = max(_e790, smoothstep(-0.008f, 0.008f, (_e789 - _e733)));
param_28 = _e733;
param_29 = _e789;
param_30 = 0.008f;
let _e794 = osMax_f((&param_28), (&param_29), (&param_30));
phi_4648_ = _e794;
}
let _e796 = phi_4648_;
let _e799 = given.uOwn[7i];
phi_4649_ = _e796;
if (_e799 < 0f) {
let _e802 = (*p_5);
let _e803 = osHeart;
let _e805 = (*p_5);
let _e806 = osHeart;
let _e808 = dot((_e802 - _e803), (_e805 - _e806));
phi_4649_ = (_e796 + ((_e799 * 0.34f) * exp((_e808 * -22f))));
}
let _e815 = phi_4649_;
let _e816 = osSc;
return (_e815 * _e816);
}
fn osLit_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_31: vec2<f32>;
var n: vec3<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var phi_4661_: f32;
var phi_4660_: i32;
var local_12: f32;
var local_13: f32;
let _e343 = given.uLoop;
let _e347 = (2.36f + (0.42f * sin((6.2831855f * _e343))));
let _e349 = given.uSpace;
let _e350 = mix(0.72f, 0.46f, _e349);
let _e351 = cos(_e347);
let _e352 = cos(_e350);
let _e354 = sin(_e347);
let _e358 = (*p_6);
param_31 = _e358;
let _e359 = osHigh_f((&param_31));
let _e360 = osPale;
let _e361 = (*p_6);
param_32 = (_e361 + vec2<f32>(0.0045f, 0f));
let _e363 = osHigh_f((&param_32));
let _e365 = (*p_6);
param_33 = (_e365 + vec2<f32>(0f, 0.0045f));
let _e367 = osHigh_f((&param_33));
let _e370 = normalize(vec3<f32>((_e359 - _e363), (_e359 - _e367), 0.0045f));
n = _e370;
let _e371 = dot(_e370, vec3<f32>((_e351 * _e352), (_e354 * _e352), sin(_e350)));
let _e373 = vec2<f32>(_e351, _e354);
let _e374 = osSoft;
phi_4661_ = 1f;
phi_4660_ = 1i;
loop {
let _e377 = phi_4661_;
let _e379 = phi_4660_;
local_12 = _e377;
if (_e379 < 10i) {
let _e382 = f32((_e379 * _e379));
let _e385 = ((_e382 * 0.004938272f) + 0.012f);
let _e386 = (*p_6);
param_34 = (_e386 + (_e373 * _e385));
let _e389 = osHigh_f((&param_34));
local_13 = min(_e377, (0.5f - (((_e389 - _e359) - (_e385 * tan(_e350))) / ((mix(0.1f, 0.34f, _e374) * _e385) + 0.004f))));
continue;
} else {
break;
}
continuing {
let _e439 = local_13;
phi_4661_ = _e439;
phi_4660_ = (_e379 + 1i);
}
}
let _e400 = local_12;
let _e408 = osSoft;
let _e417 = n[2u];
let _e420 = n[2u];
let _e425 = osSoft;
let _e431 = (*p_6);
return (((mix(max(_e371, 0f), (clamp(((_e371 * 0.6f) + 0.4f), 0f, 1f) * 0.9f), (0.55f * _e408)) * mix(smoothstep(0f, 1f, clamp(_e400, 0f, 1f)), 1f, (0.1f + (0.14f * _e425)))) + (clamp((0.5f - (0.6f * dot(_e370.xy, _e373))), 0f, 1f) * mix((0.06f + (0.09f * _e417)), (0.44f - (0.28f * _e420)), _e360))) * mix(mix(0.66f, 1f, smoothstep(-0.45f, 0.45f, dot(_e431, vec2<f32>(0.7f, -0.75f)))), 1.03f, _e360));
}
fn osBend_f(r_2: ptr<function, f32>, ang: ptr<function, f32>) -> vec2<f32> {
let _e338 = (*r_2);
let _e341 = given.uTime;
let _e348 = (0.5f + (0.5f * cos((6.2831855f * ((_e338 * 1.1f) - fract((_e341 * 0.13f)))))));
let _e350 = given.uPhrase;
let _e355 = (*r_2);
let _e358 = (*r_2);
let _e360 = (*ang);
let _e366 = (((46f * _e358) + (3f * _e360)) - (6.2831855f * fract((_e341 * 0.27f))));
return (vec2<f32>(sin(_e366), (46f * cos(_e366))) * (((((0.0062f * _e350) * _e348) * _e348) * _e348) * smoothstep(0.03f, 0.2f, _e355)));
}
fn osOpen_f(r_3: ptr<function, f32>) -> f32 {
let _e339 = given.uOwn[7i];
if (_e339 < 0f) {
let _e341 = (*r_3);
let _e342 = (*r_3);
let _e345 = log((1f + (9f * _e342)));
return mix(_e341, (_e345 * 0.3232759f), -(_e339));
}
let _e350 = (*r_3);
return _e350;
}
fn osRound_f(c_8: ptr<function, vec2<f32>>, r_4: ptr<function, f32>, ang_1: ptr<function, f32>) -> f32 {
let _e341 = given.uOwn[1i];
if (_e341 > 0f) {
let _e343 = (*r_4);
let _e346 = (*c_8)[0u];
let _e349 = (*c_8)[1u];
return mix(_e343, ((mix(0.94f, 1f, _e341) * max(abs(_e346), abs(_e349))) * 1.05f), _e341);
}
if (_e341 < 0f) {
let _e356 = (*r_4);
let _e358 = (*ang_1);
let _e362 = (*r_4);
return (_e356 * (1f - (((0.21f * _e341) * cos((6f * _e358))) * smoothstep(0f, 0.16f, _e362))));
}
let _e367 = (*r_4);
return _e367;
}
fn osTurn_f() -> f32 {
let _e337 = given.uTravel;
let _e340 = given.uCue;
return ((_e337 * 0.004f) + ((_e340 * _e340) * (3f - (2f * _e340))));
}
fn osPlace_f(b_2: ptr<function, f32>) {
var param_35: f32;
var param_36: f32;
let _e340 = given.uTime;
let _e342 = (*b_2);
let _e347 = cos((6.2831855f * fract(((_e340 * 0.00390625f) + (0.5f * _e342)))));
osEgg = smoothstep(-0.12f, 0.45f, _e347);
osKnot = (1f - smoothstep(-0.45f, 0.12f, _e347));
let _e356 = given.uDrone;
osWave = clamp(((0.85f * (1f - smoothstep(0f, 0.55f, abs(_e347)))) + (0.75f * _e356)), 0f, 1f);
let _e360 = osWave;
let _e363 = osEgg;
osEgg = (_e363 * (1f - (0.18f * _e360)));
let _e367 = given.uOwn[2i];
if (_e367 != 0f) {
let _e371 = (1f - smoothstep(0f, 0.5f, abs(_e367)));
let _e372 = osEgg;
osEgg = (_e372 * _e371);
let _e374 = osKnot;
osKnot = (_e374 * _e371);
}
let _e377 = given.uPad;
osSoft = clamp(_e377, 0f, 1f);
let _e381 = given.uRes[0u];
let _e384 = given.uRes[1u];
let _e388 = (*b_2);
osSc = (clamp(((_e381 / _e384) * 0.72f), 0.42f, 1f) * mix(1f, 1.08f, _e388));
osEggC = vec2<f32>(-0.12f, -0.01f);
osKnotC = vec2<f32>(-0.03f, 0f);
param_35 = (1.22f + (0.12f * sin((_e340 * 0.021f))));
let _e395 = rot_f((&param_35));
osEggT = _e395;
param_36 = (0.4f + (0.25f * sin((_e340 * 0.013f))));
let _e400 = rot_f((&param_36));
osKnotT = _e400;
return;
}
fn osHand_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_37: f32;
var c_9: vec2<f32>;
var q_2: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var rope: vec3<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var phi_4769_: f32;
var phi_4770_: f32;
var phi_4778_: f32;
var phi_3045_: bool;
var phi_4775_: f32;
var phi_4779_: f32;
var phi_4780_: f32;
var phi_4785_: f32;
var phi_4802_: f32;
var phi_4805_: f32;
var phi_4794_: f32;
var phi_4788_: f32;
var phi_4787_: i32;
var phi_4838_: f32;
var phi_4834_: f32;
var phi_4878_: f32;
var phi_3584_: bool;
var phi_3585_: bool;
var phi_4875_: f32;
var phi_4868_: f32;
var phi_4860_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var phi_3724_: bool;
var local_18: f32;
var phi_4826_: vec3<f32>;
var phi_3795_: bool;
var phi_4812_: vec3<f32>;
var phi_4822_: vec3<f32>;
var phi_4827_: vec3<f32>;
param_37 = 1f;
osPlace_f((&param_37));
let _e395 = given.uRes[0u];
let _e398 = given.uRes[1u];
let _e401 = clamp(((_e395 / _e398) * 0.86f), 0.5f, 1.42f);
let _e402 = (*p_7);
let _e403 = (_e402 - vec2<f32>(-0.04f, 0f));
c_9 = _e403;
param_38 = 0.16f;
let _e404 = rot_f((&param_38));
let _e408 = ((_e404 * _e403) / vec2<f32>(_e401, min(_e401, 1f)));
q_2 = _e408;
let _e410 = max(0.00862069f, (2.9f / _e398));
let _e411 = length(_e408);
let _e413 = q_2[1u];
let _e415 = q_2[0u];
let _e417 = atan2(_e413, (_e415 + 0.000001f));
let _e419 = osTurn_f();
let _e421 = fract(((_e417 * 0.15915494f) - _e419));
osHeart = vec2<f32>(-0.04f, 0f);
let _e424 = given.uOwn[0i];
phi_4770_ = _e410;
if (_e424 != 0f) {
if (_e424 < 0f) {
phi_4769_ = (_e410 * exp2((-2.5f * _e424)));
} else {
phi_4769_ = max((_e410 * exp2(-(_e424))), (2.4f / _e398));
}
let _e436 = phi_4769_;
phi_4770_ = _e436;
}
let _e438 = phi_4770_;
let _e441 = given.uOwn[7i];
let _e442 = (_e441 < 0f);
phi_4778_ = _e438;
if _e442 {
phi_4778_ = (_e438 * (1f - (0.35f * _e441)));
}
let _e447 = phi_4778_;
let _e450 = given.uOwn[1i];
let _e451 = (_e450 != 0f);
phi_3045_ = _e451;
if !(_e451) {
phi_3045_ = _e442;
}
let _e454 = phi_3045_;
phi_4775_ = _e411;
if _e454 {
param_39 = _e408;
param_40 = _e411;
param_41 = _e417;
let _e455 = osRound_f((&param_39), (&param_40), (&param_41));
param_42 = _e455;
let _e456 = osOpen_f((&param_42));
phi_4775_ = _e456;
}
let _e458 = phi_4775_;
let _e461 = given.uTime;
param_43 = ((_e408 * 3.6f) + vec2<f32>(0f, (0.02f * _e461)));
let _e465 = noise_f((&param_43));
param_44 = ((_e408 * 9f) + vec2<f32>(5f, 5f));
let _e470 = noise_f((&param_44));
param_45 = _e458;
param_46 = _e417;
let _e477 = osBend_f((&param_45), (&param_46));
let _e479 = ((_e458 + (((0.055f * (_e465 - 0.5f)) + (0.018f * (_e470 - 0.5f))) * smoothstep(0.04f, 0.34f, _e458))) + _e477.x);
let _e483 = (1f + (max(0f, (_e479 - 0.41f)) * 10f));
let _e489 = ((min(_e479, 0.41f) + (0.1f * log(_e483))) / _e447);
let _e490 = (_e489 - _e421);
let _e491 = dpdx(_e489);
let _e492 = dpdy(_e489);
let _e500 = min((1f / (length(vec2<f32>(_e491, -(_e492))) + 0.0001f)), ((8f * _e447) * _e398));
let _e501 = (*p_7);
param_47 = _e501;
let _e502 = osLit_f((&param_47));
let _e504 = (1f - smoothstep(0.02f, 1.16f, _e502));
let _e506 = c_9[0u];
let _e510 = c_9[1u];
let _e513 = (*p_7);
param_48 = ((_e513 * 3f) + vec2<f32>(9f, 9f));
let _e516 = noise_f((&param_48));
let _e521 = given.uLevel;
let _e529 = given.uEnergy;
let _e538 = given.uCue;
let _e540 = mix(((0.45f + (0.55f * smoothstep(0f, 0.5f, (_e521 * (1f + (0.4f * _e529)))))) * (smoothstep(-0.12f, 0.16f, ((((0.3f - (0.34f * _e506)) + (0.34f * _e510)) + (0.14f * (_e516 - 0.5f))) + (0.12f * _e521))) * (1f - smoothstep(0.42f, 0.56f, _e458)))), 1f, (0.6f * _e538));
param_49 = (_e458 * 2f);
let _e546 = band_f((&param_49));
let _e550 = (mix(0.2f, (0.06f + (_e504 * sqrt(_e504))), _e540) + ((0.12f * _e546) * (0.4f + _e529)));
let _e553 = given.uOwn[4i];
let _e554 = (_e553 != 0f);
phi_4779_ = _e550;
if _e554 {
phi_4779_ = mix(_e550, (0.05f + (_e550 * smoothstep(0.4f, 0.8f, _e504))), abs(_e553));
}
let _e561 = phi_4779_;
let _e564 = given.uOwn[5i];
phi_4780_ = _e561;
if (_e564 < 0f) {
phi_4780_ = (_e561 * (1f + (0.3f * _e564)));
}
let _e570 = phi_4780_;
param_50 = _e403;
let _e571 = osBlot_f((&param_50));
param_51 = _e403;
let _e572 = osBeads_f((&param_51));
let _e574 = given.uTone;
param_52 = _e458;
let _e581 = osSwell_f((&param_52));
let _e582 = ((((_e570 * mix(1.15f, 0.88f, _e574)) + (0.7f * _e571)) + (0.6f * _e572)) + _e581);
let _e585 = (0.53f / _e447);
if (_e441 > 0f) {
phi_4785_ = smoothstep(1f, 2.6f, _e500);
} else {
phi_4785_ = 1f;
}
let _e589 = phi_4785_;
phi_4802_ = 0f;
if _e554 {
param_53 = _e502;
param_54 = clamp((_e540 * 1.3f), 0f, 1f);
let _e592 = osPaleCov_f((&param_53), (&param_54));
param_55 = _e458;
let _e596 = osSwell_f((&param_55));
phi_4802_ = max(_e592, min(0.9f, ((0.6f * (_e571 + _e572)) + _e596)));
}
let _e601 = phi_4802_;
let _e602 = dpdx(_e489);
let _e603 = dpdy(_e489);
let _e605 = vec2<f32>(_e602, -(_e603));
rope = vec3<f32>(-1f, -1f, -1f);
phi_4805_ = 0f;
phi_4794_ = 1f;
phi_4788_ = 0f;
phi_4787_ = -1i;
loop {
let _e607 = phi_4805_;
let _e609 = phi_4794_;
let _e611 = phi_4788_;
let _e613 = phi_4787_;
local_14 = _e611;
local_15 = _e611;
local_16 = _e611;
local_17 = _e609;
local_18 = _e607;
if (_e613 < 2i) {
let _e616 = (floor((_e490 + 0.5f)) + f32(_e613));
if (_e616 < 0f) {
phi_4875_ = _e607;
phi_4868_ = _e609;
phi_4860_ = _e611;
continue;
}
let _e618 = (_e616 + _e421);
if (_e618 > (_e585 + 1f)) {
phi_4875_ = _e607;
phi_4868_ = _e609;
phi_4860_ = _e611;
continue;
}
param_56 = vec2<f32>((_e618 * 4.7f), 3.5f);
let _e623 = noise_f((&param_56));
param_57 = vec2<f32>((_e618 * 19f), 8.5f);
let _e628 = noise_f((&param_57));
let _e631 = ((0.5f * (_e623 - 0.5f)) + (0.22f * (_e628 - 0.5f)));
let _e634 = (((3.1415927f * _e447) * _e618) * _e618);
param_58 = vec2<f32>((_e634 * 0.3f), 1.5f);
let _e638 = noise_f((&param_58));
let _e641 = fract(((_e634 * 0.27027026f) + (0.4f * _e638)));
let _e644 = ((1f - _e641) * smoothstep(0f, 0.012f, _e641));
param_59 = vec2<f32>((_e634 * 9f), 5.5f);
let _e651 = noise_f((&param_59));
let _e657 = given.uTexture;
let _e659 = (*p_7);
param_60 = ((_e659 * _e398) * 0.2f);
let _e662 = noise_f((&param_60));
let _e669 = (1f - smoothstep((_e585 - 0.5f), _e585, _e618));
let _e671 = (_e490 - _e616);
let _e672 = (_e671 - _e631);
let _e677 = mix((1f / _e483), 1f, 0.25f);
let _e679 = (((0.5f * clamp(((((_e582 * (0.76f + ((0.36f * _e644) * _e644))) * (0.9f + (0.35f * (_e651 - 0.5f)))) + (((_e657 * 0.3f) * (_e662 - 0.5f)) * _e582)) * _e669), 0f, 1f)) * _e677) * _e500);
param_61 = (abs(_e672) * _e500);
param_62 = _e679;
let _e680 = osCover_f((&param_61), (&param_62));
let _e683 = ((_e411 * _e398) / max(_e618, 0.3f));
let _e685 = ((3.1415927f * _e618) * _e618);
let _e688 = given.uOwn[6i];
let _e689 = (_e688 < 0f);
phi_4838_ = _e680;
if _e689 {
param_63 = (_e672 * _e500);
param_64 = ((fract(_e685) - 0.5f) * _e683);
param_65 = _e683;
param_66 = _e679;
param_67 = _e500;
let _e694 = osDots_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
phi_4838_ = _e694;
}
let _e696 = phi_4838_;
phi_4878_ = _e607;
if _e554 {
let _e704 = ((((0.5f * clamp((_e601 * (0.8f + (0.3f * _e644))), 0f, 1f)) * _e677) * _e500) * _e669);
let _e706 = ((_e672 - 0.5f) * _e500);
param_68 = abs(_e706);
param_69 = _e704;
let _e708 = osCover_f((&param_68), (&param_69));
phi_4834_ = _e708;
if _e689 {
param_70 = _e706;
param_71 = ((fract(_e685) - 0.5f) * _e683);
param_72 = _e683;
param_73 = _e704;
param_74 = _e500;
let _e712 = osDots_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74));
phi_4834_ = _e712;
}
let _e714 = phi_4834_;
phi_4878_ = max(_e607, _e714);
}
let _e717 = phi_4878_;
let _e718 = (_e688 > 0f);
phi_3585_ = _e718;
if _e718 {
let _e720 = rope[2u];
let _e721 = (_e720 < 0f);
phi_3584_ = _e721;
if !(_e721) {
let _e727 = rope[0u];
phi_3584_ = (abs((_e671 - (_e631 * 0.6f))) < (0.5f * abs(_e727)));
}
let _e732 = phi_3584_;
phi_3585_ = _e732;
}
let _e734 = phi_3585_;
if _e734 {
rope = vec3<f32>(((_e671 - (_e631 * 0.6f)) * 2f), (_e685 * 0.8f), (1f - smoothstep((_e585 - 0.4f), _e585, _e618)));
}
param_75 = vec2<f32>((_e634 * 34f), (_e672 * min((0.3f * _e500), 9f)));
let _e748 = noise_f((&param_75));
let _e749 = (*p_7);
param_76 = (_e749 * 170f);
let _e751 = noise_f((&param_76));
let _e762 = ((_e696 * mix(1f, smoothstep(0.35f, 0.85f, ((_e748 + (0.35f * _e751)) + (_e644 * 1.6f))), (1f - smoothstep(0.1f, 0.45f, _e644)))) * mix(0.8f, 0.97f, _e644));
phi_4875_ = _e717;
phi_4868_ = (_e609 * (1f - _e762));
phi_4860_ = max(_e611, (_e762 * _e644));
continue;
} else {
break;
}
continuing {
let _e768 = phi_4875_;
let _e770 = phi_4868_;
let _e772 = phi_4860_;
phi_4805_ = _e768;
phi_4794_ = _e770;
phi_4788_ = _e772;
phi_4787_ = (_e613 + 1i);
}
}
let _e774 = (*p_7);
param_77 = ((_e774 * 1.7f) + vec2<f32>(3f, 3f));
let _e777 = noise_f((&param_77));
let _e781 = (*p_7);
param_78 = (_e781 * vec2<f32>(90f, 300f));
let _e783 = noise_f((&param_78));
let _e787 = (vec3<f32>(0.95f, 0.922f, 0.868f) * ((1f + (0.05f * (_e777 - 0.5f))) + (0.035f * (_e783 - 0.5f))));
let _e789 = local_14;
let _e791 = local_15;
let _e793 = local_16;
let _e798 = given.uKind[4i];
let _e803 = vec3(clamp(((_e571 * 1.8f) - 0.25f), 0f, 1f));
let _e804 = mix(mix(vec3<f32>(0.46f, 0.27f, 0.13f), vec3<f32>(0.13f, 0.065f, 0.035f), vec3<f32>(_e789, _e791, _e793)), (_e798 * vec3<f32>(0.62f, 0.28f, 0.26f)), _e803);
let _e805 = clamp(_e582, 0f, 1f);
let _e808 = (1f - smoothstep((_e585 - 0.5f), _e585, _e489));
let _e812 = local_17;
let _e814 = osFar;
let _e815 = mix(1f, mix((1f - (_e805 * _e808)), _e812, _e589), _e814);
let _e816 = osOther_f();
let _e817 = !(_e816);
phi_3724_ = _e817;
if _e817 {
let _e820 = given.uOwn[6i];
phi_3724_ = (_e820 <= 0f);
}
let _e823 = phi_3724_;
if _e823 {
return mix(_e787, _e804, vec3((1f - _e815)));
}
let _e827 = (*p_7);
param_79 = _e827;
param_80 = _e489;
param_81 = _e502;
param_82 = _e787;
param_83 = _e804;
osInks_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e828 = param_82;
let _e829 = param_83;
let _e830 = param_84;
let _e833 = mix(_e828, _e829, vec3((1f - _e815)));
phi_4826_ = _e833;
if _e554 {
let _e835 = osFar;
let _e838 = local_18;
phi_4826_ = mix(_e833, mix(_e830, _e798, _e803), vec3((_e835 * mix((_e601 * _e808), _e838, _e589))));
}
let _e844 = phi_4826_;
let _e847 = given.uOwn[6i];
let _e848 = (_e847 > 0f);
phi_3795_ = _e848;
if _e848 {
let _e850 = rope[2u];
phi_3795_ = (_e850 > 0f);
}
let _e853 = phi_3795_;
phi_4827_ = _e844;
if _e853 {
if (_e564 > 0f) {
phi_4812_ = mix(_e828, _e829, vec3((0.96f * _e564)));
} else {
phi_4812_ = _e828;
}
let _e859 = phi_4812_;
let _e867 = mix(_e859, mix(_e829, _e828, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(((0.8f * _e805) * (1f - (0.5f * max(_e564, 0f))))));
phi_4822_ = _e867;
if (_e553 > 0f) {
phi_4822_ = mix(_e867, mix(_e829, _e830, vec3((0.12f + (0.88f * _e601)))), vec3(_e553));
}
let _e876 = phi_4822_;
let _e889 = rope[0u];
param_85 = _e889;
let _e891 = rope[1u];
param_86 = _e891;
param_87 = (_e605 / vec2(max(length(_e605), 0.000001f)));
param_88 = (mix(_e876, _e798, vec3(clamp(((_e571 * 1.5f) + (0.9f * _e572)), 0f, 1f))) * 1.1f);
param_89 = _e589;
let _e892 = osCord_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
let _e894 = rope[2u];
let _e896 = osFar;
phi_4827_ = mix(_e844, _e892, vec3(((_e847 * _e894) * _e896)));
}
let _e901 = phi_4827_;
return _e901;
}
fn osEngraved_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_90: f32;
var c_10: vec2<f32>;
var bend: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec3<f32>;
var param_136: f32;
var phi_4670_: f32;
var phi_4671_: f32;
var phi_4672_: f32;
var phi_2359_: bool;
var phi_4685_: f32;
var phi_4674_: f32;
var phi_4676_: f32;
var phi_4677_: f32;
var phi_2569_: bool;
var phi_2606_: bool;
var phi_4708_: f32;
var phi_4699_: f32;
var phi_4695_: f32;
var phi_4691_: f32;
var phi_4706_: f32;
var phi_2703_: bool;
var phi_2709_: bool;
var phi_4734_: f32;
var phi_4760_: vec3<f32>;
var phi_4756_: f32;
var phi_4754_: vec3<f32>;
var phi_4745_: vec3<f32>;
var phi_4757_: vec3<f32>;
var phi_4768_: vec3<f32>;
param_90 = 0f;
osPlace_f((&param_90));
let _e386 = osSc;
let _e387 = (vec2<f32>(-0.185f, 0.075f) * _e386);
let _e388 = (*p_8);
let _e389 = (_e388 - _e387);
c_10 = _e389;
osHeart = _e387;
let _e392 = given.uRes[1u];
let _e394 = max(0.009433962f, (5.13f / _e392));
let _e395 = length(_e389);
let _e397 = c_10[1u];
let _e399 = c_10[0u];
let _e401 = atan2(_e397, (_e399 + 0.000001f));
let _e404 = given.uOwn[0i];
phi_4671_ = _e394;
if (_e404 != 0f) {
if (_e404 < 0f) {
phi_4670_ = (_e394 * exp2((-2.5f * _e404)));
} else {
phi_4670_ = max((_e394 * exp2(-(_e404))), (3.4f / _e392));
}
let _e416 = phi_4670_;
phi_4671_ = _e416;
}
let _e418 = phi_4671_;
let _e421 = given.uOwn[7i];
let _e422 = (_e421 < 0f);
phi_4672_ = _e418;
if _e422 {
phi_4672_ = (_e418 * (1f - (0.35f * _e421)));
}
let _e427 = phi_4672_;
param_91 = _e395;
param_92 = _e401;
let _e428 = osBend_f((&param_91), (&param_92));
bend = _e428;
let _e429 = (_e395 / _e427);
let _e430 = (_e401 * 0.15915494f);
let _e432 = osTurn_f();
let _e435 = bend[0u];
let _e439 = bend[1u];
let _e443 = given.uOwn[1i];
let _e444 = (_e443 != 0f);
let _e445 = !(_e444);
phi_2359_ = _e444;
if _e445 {
phi_2359_ = _e422;
}
let _e447 = phi_2359_;
phi_4685_ = _e395;
phi_4674_ = (((_e429 - _e430) + _e432) + (_e435 / _e427));
if _e447 {
param_93 = _e389;
param_94 = _e395;
param_95 = _e401;
let _e448 = osRound_f((&param_93), (&param_94), (&param_95));
param_96 = _e448;
let _e449 = osOpen_f((&param_96));
let _e452 = osTurn_f();
let _e454 = bend[0u];
phi_4685_ = _e449;
phi_4674_ = ((((_e449 / _e427) - _e430) + _e452) + (_e454 / _e427));
}
let _e458 = phi_4685_;
let _e460 = phi_4674_;
let _e463 = (fract((_e460 + 0.5f)) - 0.5f);
let _e465 = given.uLevel;
let _e467 = given.uEnergy;
let _e475 = given.uCue;
let _e477 = mix((0.33f + (0.67f * smoothstep(0f, 0.5f, (_e465 * (1f + (0.4f * _e467)))))), 1f, (0.6f * _e475));
let _e478 = (*p_8);
param_97 = _e478;
let _e479 = osLit_f((&param_97));
let _e481 = given.uTone;
let _e485 = mix(0.9f, 0.08f, smoothstep(0.02f, 1.08f, pow(_e479, mix(1.3f, 0.95f, _e481))));
let _e486 = osSc;
param_98 = (_e395 / ((0.95f * _e486) + 0.1f));
let _e490 = band_f((&param_98));
let _e495 = (mix(0.24f, _e485, _e477) + ((0.1f * _e490) * (0.4f + _e467)));
let _e498 = given.uOwn[4i];
let _e499 = (_e498 != 0f);
phi_4676_ = _e495;
if _e499 {
phi_4676_ = mix(_e495, (0.05f + (_e495 * smoothstep(0.45f, 0.85f, _e485))), abs(_e498));
}
let _e506 = phi_4676_;
let _e509 = given.uOwn[5i];
phi_4677_ = _e506;
if (_e509 < 0f) {
phi_4677_ = (_e506 * (1f + (0.3f * _e509)));
}
let _e515 = phi_4677_;
param_99 = _e389;
let _e516 = osBlot_f((&param_99));
param_100 = _e389;
let _e517 = osBeads_f((&param_100));
let _e521 = (0.6f * (_e516 + _e517));
param_101 = _e395;
let _e522 = osSwell_f((&param_101));
let _e524 = (_e515 + (_e521 + _e522));
let _e526 = given.uTexture;
let _e528 = (*p_8);
param_102 = ((_e528 * _e392) * 0.22f);
let _e531 = noise_f((&param_102));
let _e537 = clamp((_e524 + (((_e526 * 0.22f) * (_e531 - 0.5f)) * smoothstep(0.02f, 0.3f, _e524))), 0.05f, 0.93f);
let _e540 = ((_e427 * _e392) / max((1f + _e439), 0.3f));
let _e541 = abs(_e463);
let _e543 = (0.5f * _e537);
let _e546 = bend[0u];
let _e549 = (((_e458 / _e427) + (_e546 / _e427)) - _e463);
let _e552 = ((_e395 * _e392) / max(_e549, 0.3f));
let _e554 = ((3.1415927f * _e549) * _e549);
let _e555 = bend[0u];
let _e557 = dpdx((_e458 + _e555));
let _e558 = bend[0u];
let _e560 = dpdy((_e458 + _e558));
let _e562 = vec2<f32>(_e557, -(_e560));
phi_2569_ = _e444;
if _e445 {
phi_2569_ = (_e421 != 0f);
}
let _e565 = phi_2569_;
phi_4708_ = 1f;
phi_4699_ = _e540;
phi_4695_ = (_e543 * _e540);
phi_4691_ = (_e541 * _e540);
if _e565 {
let _e572 = min((1f / max((length(_e562) / _e427), 0.0001f)), ((2f * _e427) * _e392));
let _e576 = (_e421 > 0f);
phi_2606_ = _e576;
if _e576 {
phi_2606_ = (_e498 > 0f);
}
let _e579 = phi_2606_;
if _e579 {
let _e582 = osFar;
osFar = (_e582 * mix(1f, smoothstep(0.12f, 0.6f, _e572), _e498));
}
phi_4708_ = smoothstep(1.3f, 3.2f, _e572);
phi_4699_ = _e572;
phi_4695_ = (_e543 * _e572);
phi_4691_ = (_e541 * _e572);
}
let _e585 = phi_4708_;
let _e587 = phi_4699_;
let _e589 = phi_4695_;
let _e591 = phi_4691_;
param_103 = _e591;
param_104 = _e589;
let _e592 = osCover_f((&param_103), (&param_104));
param_105 = (_e587 - _e591);
param_106 = _e589;
let _e594 = osCover_f((&param_105), (&param_106));
let _e598 = given.uOwn[6i];
let _e599 = (_e598 < 0f);
phi_4706_ = (_e592 + _e594);
if _e599 {
param_107 = _e591;
param_108 = ((fract(_e554) - 0.5f) * _e552);
param_109 = _e552;
param_110 = _e589;
param_111 = _e587;
let _e603 = osDots_f((&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
phi_4706_ = _e603;
}
let _e605 = phi_4706_;
let _e607 = osFar;
let _e609 = smoothstep(0.1f, 0.6f, _e429);
let _e610 = ((mix(_e537, _e605, _e585) * _e607) * _e609);
let _e611 = (*p_8);
param_112 = (_e611 * 2f);
let _e613 = noise_f((&param_112));
let _e617 = (*p_8);
param_113 = (_e617 * 260f);
let _e619 = noise_f((&param_113));
let _e623 = (vec3<f32>(0.958f, 0.95f, 0.93f) * ((1f + (0.035f * (_e613 - 0.5f))) + (0.02f * (_e619 - 0.5f))));
let _e626 = given.uKind[4i];
let _e631 = vec3(clamp(((_e516 * 1.8f) - 0.25f), 0f, 1f));
let _e632 = mix(vec3<f32>(0.055f, 0.052f, 0.06f), (_e626 * vec3<f32>(0.62f, 0.3f, 0.3f)), _e631);
let _e633 = osOther_f();
let _e634 = !(_e633);
phi_2703_ = _e634;
if _e634 {
phi_2703_ = (_e598 <= 0f);
}
let _e637 = phi_2703_;
phi_2709_ = _e637;
if _e637 {
phi_2709_ = (_e421 <= 0f);
}
let _e640 = phi_2709_;
if _e640 {
return mix(_e623, _e632, vec3(clamp(_e610, 0f, 1f)));
}
let _e644 = (*p_8);
param_114 = _e644;
param_115 = _e549;
param_116 = _e479;
param_117 = _e623;
param_118 = _e632;
osInks_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
let _e645 = param_117;
let _e646 = param_118;
let _e647 = param_119;
let _e650 = mix(_e645, _e646, vec3(clamp(_e610, 0f, 1f)));
phi_4760_ = _e650;
phi_4756_ = 0f;
phi_4754_ = _e647;
if _e499 {
param_120 = _e479;
param_121 = _e477;
let _e651 = osPaleCov_f((&param_120), (&param_121));
param_122 = _e395;
let _e660 = osSwell_f((&param_122));
let _e663 = max((_e651 * (1f - ((0.75f * max(-(_e498), 0f)) * (1f - smoothstep(0.35f, 0.9f, _e479))))), min(0.9f, (_e521 + _e660)));
let _e665 = ((0.5f - _e541) * _e587);
let _e667 = ((0.5f * _e663) * _e587);
param_123 = _e665;
param_124 = _e667;
let _e668 = osCover_f((&param_123), (&param_124));
param_125 = (_e587 - _e665);
param_126 = _e667;
let _e670 = osCover_f((&param_125), (&param_126));
phi_4734_ = (_e668 + _e670);
if _e599 {
param_127 = _e665;
param_128 = ((fract(_e554) - 0.5f) * _e552);
param_129 = _e552;
param_130 = _e667;
param_131 = _e587;
let _e675 = osDots_f((&param_127), (&param_128), (&param_129), (&param_130), (&param_131));
phi_4734_ = _e675;
}
let _e677 = phi_4734_;
let _e678 = mix(_e647, _e626, _e631);
let _e679 = osFar;
phi_4760_ = mix(_e650, _e678, vec3(((_e679 * clamp(mix(_e663, _e677, _e585), 0f, 1f)) * _e609)));
phi_4756_ = _e663;
phi_4754_ = _e678;
}
let _e687 = phi_4760_;
let _e689 = phi_4756_;
let _e691 = phi_4754_;
phi_4768_ = _e687;
if (_e598 > 0f) {
if (_e509 > 0f) {
phi_4745_ = mix(_e645, _e646, vec3((0.96f * _e509)));
} else {
phi_4745_ = _e645;
}
let _e698 = phi_4745_;
let _e706 = mix(_e698, mix(_e646, _e645, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(((0.8f * _e537) * (1f - (0.5f * max(_e509, 0f))))));
phi_4757_ = _e706;
if (_e498 > 0f) {
phi_4757_ = mix(_e706, mix(_e646, _e691, vec3((0.12f + (0.88f * _e689)))), vec3(_e498));
}
let _e715 = phi_4757_;
param_132 = (_e463 * 2f);
param_133 = (_e554 * 0.8f);
param_134 = (_e562 / vec2(max(length(_e562), 0.000001f)));
param_135 = (mix(_e715, _e626, vec3(clamp(((_e516 * 1.5f) + (0.9f * _e517)), 0f, 1f))) * 1.1f);
param_136 = _e585;
let _e729 = osCord_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
let _e730 = osFar;
phi_4768_ = mix(_e687, _e729, vec3((_e598 * _e730)));
}
let _e735 = phi_4768_;
return _e735;
}
fn osLaid_f(p_9: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec2<f32> {
let _e338 = (*t);
let _e341 = (*p_9)[1u];
let _e345 = (*p_9);
let _e348 = (*t);
return ((_e345 / vec2(max((1f - ((2.4f * _e338) * _e341)), 0.05f))) * (1f + (0.5f * _e348)));
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_137: f32;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var phi_4887_: i32;
var phi_4895_: vec2<f32>;
var phi_4892_: f32;
var phi_3979_: bool;
var phi_4893_: vec2<f32>;
var phi_4896_: vec3<f32>;
var local_19: vec2<f32>;
var local_20: f32;
osFar = 1f;
let _e347 = given.uOwn[7i];
if (_e347 > 0f) {
let _e351 = (*p_10)[1u];
let _e353 = (1f - ((2.4f * _e347) * _e351));
let _e355 = given.uVar;
param_137 = _e355;
osPlace_f((&param_137));
osHeart = vec2<f32>(0f, 0f);
let _e356 = (*p_10);
param_138 = _e356;
param_139 = _e347;
let _e357 = osLaid_f((&param_138), (&param_139));
let _e366 = given.uOwn[3i];
let _e367 = (_e366 > 0f);
let _e368 = select(5f, 7.5f, _e367);
let _e370 = osSc;
phi_4887_ = 0i;
phi_4895_ = _e357;
phi_4892_ = 1f;
loop {
let _e373 = phi_4887_;
let _e375 = phi_4895_;
let _e377 = phi_4892_;
let _e378 = (_e373 < 9i);
phi_3979_ = _e378;
if _e378 {
phi_3979_ = (f32(_e373) < (_e368 + 1f));
}
let _e383 = phi_3979_;
phi_4893_ = _e375;
if _e383 {
let _e387 = ((select(0.3f, 0.36f, _e367) * _e370) * (1f - (f32(_e373) / _e368)));
let _e388 = (*p_10);
param_140 = (_e388 - vec2<f32>(0f, ((((0.62f * _e347) * max(_e353, 0.1f)) / (1f + (0.5f * _e347))) * _e387)));
param_141 = _e347;
let _e392 = osLaid_f((&param_140), (&param_141));
param_142 = _e392;
let _e393 = osHigh_f((&param_142));
let _e394 = (_e387 - _e393);
local_19 = _e392;
local_20 = _e394;
if (_e394 < 0f) {
phi_4893_ = mix(_e375, _e392, vec2((_e377 / max((_e377 - _e394), 0.00001f))));
break;
}
continue;
} else {
break;
}
continuing {
phi_4887_ = (_e373 + 1i);
let _e417 = local_19;
phi_4895_ = _e417;
let _e420 = local_20;
phi_4892_ = _e420;
}
}
let _e403 = phi_4893_;
(*p_10) = _e403;
osFar = smoothstep(0.14f, 0.44f, _e353);
}
let _e406 = given.uVar;
if (_e406 < 0.5f) {
let _e408 = (*p_10);
param_143 = _e408;
let _e409 = osEngraved_f((&param_143));
phi_4896_ = _e409;
} else {
let _e410 = (*p_10);
param_144 = _e410;
let _e411 = osHand_f((&param_144));
phi_4896_ = _e411;
}
let _e413 = phi_4896_;
return _e413;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_145: f32;
var phi_4897_: f32;
let _e340 = given.uStand[0u];
param_145 = _e340;
let _e341 = rot_f((&param_145));
let _e342 = (*p_11);
(*p_11) = (_e341 * _e342);
let _e346 = given.uBend[0u];
if (_e346 > 1.5f) {
let _e348 = (6.2831855f / _e346);
let _e349 = (*p_11);
let _e350 = length(_e349);
if (_e350 > 0.00001f) {
let _e353 = (*p_11)[1u];
let _e355 = (*p_11)[0u];
phi_4897_ = atan2(_e353, _e355);
} else {
phi_4897_ = 0f;
}
let _e358 = phi_4897_;
let _e365 = abs(((_e358 - (floor((_e358 / _e348)) * _e348)) - (3.1415927f / _e346)));
(*p_11) = (vec2<f32>(cos(_e365), sin(_e365)) * _e350);
}
let _e372 = given.uBend[1u];
let _e374 = (*p_11);
let _e375 = (*p_11);
let _e380 = (*p_11);
(*p_11) = (_e380 * max(0.2f, (1f + ((0.55f * _e372) * dot(_e374, _e375)))));
let _e384 = given.uBend[2u];
let _e387 = (*p_11)[1u];
let _e390 = given.uTime;
let _e394 = (*p_11)[1u];
let _e402 = (*p_11)[0u];
let _e407 = (*p_11)[0u];
let _e416 = (*p_11);
(*p_11) = (_e416 + (vec2<f32>((sin(((_e387 * 9f) + (_e390 * 0.53f))) + (0.6f * sin(((_e394 * 21f) - (_e390 * 0.71f))))), (sin(((_e402 * 8f) - (_e390 * 0.47f))) + (0.6f * sin(((_e407 * 19f) + (_e390 * 0.67f)))))) * (0.02f * _e384)));
let _e418 = (*p_11);
let _e421 = given.uStand[3u];
let _e425 = given.uStand;
return ((_e418 / vec2(_e421)) + _e425.yz);
}
fn main_1() {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var phi_4624_: vec2<f32>;
var phi_4625_: vec3<f32>;
let _e345 = gl_FragCoord_1[0u];
let _e348 = given.uRes[1u];
let _e350 = gl_FragCoord_1[1u];
let _e352 = gl_FragCoord_1;
let _e357 = vec4<f32>(_e345, (_e348 - _e350), _e352.z, _e352.w).xy;
let _e359 = given.uRes;
let _e363 = ((_e357 - (_e359 * 0.5f)) / vec2(_e348));
let _e365 = given.uSize;
let _e368 = (_e363 / vec2((0.5f + _e365)));
let _e370 = given.uWorld;
let _e371 = (_e370 > 0.5f);
phi_4624_ = _e368;
if _e371 {
param_146 = _e368;
let _e372 = worldStand_f((&param_146));
phi_4624_ = _e372;
}
let _e374 = phi_4624_;
param_147 = _e374;
let _e375 = render_f((&param_147));
let _e376 = max(_e375, vec3<f32>(0f, 0f, 0f));
phi_4625_ = _e376;
if _e371 {
param_148 = _e376;
param_149 = _e363;
let _e377 = worldColour_f((&param_148), (&param_149));
phi_4625_ = _e377;
}
let _e379 = phi_4625_;
param_150 = _e379;
let _e381 = given.uHue;
param_151 = _e381;
let _e382 = hueShift_f((&param_150), (&param_151));
param_152 = _e382;
let _e383 = grade_f((&param_152));
let _e385 = given.uTime;
param_153 = (_e357 + vec2((fract(_e385) * 91.7f)));
let _e390 = hash21_f((&param_153));
let _e395 = clamp((_e383 + vec3(((_e390 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e395.x, _e395.y, _e395.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
