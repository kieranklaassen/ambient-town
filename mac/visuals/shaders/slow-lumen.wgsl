struct SlVeil {
wide: f32,
deep: f32,
waves: f32,
phase: f32,
turn: f32,
twist: f32,
blur: f32,
seed: f32,
taper: f32,
fine: f32,
parts: i32,
}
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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> slT: f32;
var<private> slThread: f32;
var<private> slDyed: f32;
var<private> slSilver: vec3<f32>;
var<private> slGo: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e290 = (*p);
(*p) = fract((_e290 * vec2<f32>(105.354f, 406.228f)));
let _e293 = (*p);
let _e294 = (*p);
let _e297 = (*p);
(*p) = (_e297 + vec2(dot(_e293, (_e294 + vec2<f32>(47.04f, 47.04f)))));
let _e301 = (*p)[0u];
let _e303 = (*p)[1u];
return fract((_e301 * _e303));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e290 = (*c);
let _e298 = (*c)[2u];
let _e302 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e290.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e302)) * _e298);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e292 = (*c_1);
let _e297 = (*c_1);
let _e303 = (*c_1)[2u];
let _e305 = (*c_1)[1u];
let _e308 = mix(vec4<f32>(_e292.z, _e292.y, -1f, 0.6666667f), vec4<f32>(_e297.y, _e297.z, 0f, -0.33333334f), vec4(step(_e303, _e305)));
q = _e308;
let _e311 = (*c_1)[0u];
let _e316 = (*c_1)[0u];
let _e321 = q[0u];
let _e322 = (*c_1)[0u];
r = mix(vec4<f32>(_e308.x, _e308.y, _e308.w, _e311), vec4<f32>(_e316, _e308.y, _e308.z, _e308.x), vec4(step(_e321, _e322)));
let _e327 = r[0u];
let _e329 = r[3u];
let _e331 = r[1u];
let _e333 = (_e327 - min(_e329, _e331));
let _e335 = r[2u];
let _e336 = r[3u];
let _e337 = r[1u];
let _e344 = r[0u];
let _e347 = r[0u];
return vec3<f32>(abs((_e335 + ((_e336 - _e337) / ((6f * _e333) + 0.000001f)))), (_e333 / (_e344 + 0.000001f)), _e347);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4102_: bool;
let _e294 = given.uCalm;
let _e295 = (_e294 <= 0f);
phi_4102_ = _e295;
if _e295 {
let _e297 = given.uPull;
phi_4102_ = (_e297 <= 0f);
}
let _e300 = phi_4102_;
if _e300 {
let _e301 = (*c_2);
return _e301;
}
let _e302 = (*c_2);
param = _e302;
let _e303 = gradeToHsv_f((&param));
h = _e303;
let _e305 = given.uArcMid;
let _e307 = given.uArcWide;
let _e309 = h[0u];
let _e317 = h[1u];
let _e320 = h[2u];
param_1 = vec3<f32>(fract((_e305 + (_e307 * sin((6.2831855f * (_e309 - 0.32f)))))), (_e317 * 0.9f), _e320);
let _e322 = gradeToRgb_f((&param_1));
let _e323 = (*c_2);
let _e325 = given.uPull;
(*c_2) = mix(_e323, _e322, vec3(_e325));
let _e328 = (*c_2);
let _e330 = (*c_2);
(*c_2) = mix(_e330, vec3(dot(_e328, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e294));
let _e334 = min(_e294, 0.5f);
let _e335 = (*c_2);
return ((_e335 * (1f - (0.2f * _e334))) + vec3((0.024f * _e334)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e291 = (*turn);
let _e292 = (_e291 * 6.2831855f);
let _e293 = cos(_e292);
let _e294 = (*c_3);
let _e296 = (*c_3);
let _e301 = (*c_3);
return (((_e294 * _e293) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e296) * sin(_e292))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e301)) * (1f - _e293)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e290 = (*c_4);
return dot(_e290, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4663_: f32;
var phi_4664_: vec3<f32>;
var phi_4665_: f32;
let _e294 = (*c_5);
let _e298 = given.uTouch[0u];
(*c_5) = (min(_e294, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e298)));
let _e302 = (*c_5);
let _e305 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e302, vec3((1f + (select(1.1f, 0.7f, (_e305 < 0f)) * _e305)))), vec3<f32>(0f, 0f, 0f));
let _e313 = (*c_5);
param_2 = _e313;
let _e314 = worldLight_f((&param_2));
let _e317 = given.uTouch[3u];
phi_4663_ = _e314;
if (_e317 > 0f) {
let _e319 = (*c_5);
(*c_5) = max((_e319 + vec3((_e317 * (1f - (2f * min(_e314, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e327 = (*c_5);
param_3 = _e327;
let _e328 = worldLight_f((&param_3));
phi_4663_ = _e328;
}
let _e330 = phi_4663_;
let _e332 = given.uToned;
if (_e332 > 0f) {
let _e334 = clamp(_e330, 0f, 1f);
if (_e334 < 0.5f) {
let _e338 = given.uTones[0i];
let _e341 = given.uTones[1i];
phi_4664_ = mix(_e338, _e341, vec3(smoothstep(0f, 0.5f, _e334)));
} else {
let _e347 = given.uTones[1i];
let _e350 = given.uTones[2i];
phi_4664_ = mix(_e347, _e350, vec3(smoothstep(0.5f, 1f, _e334)));
}
let _e355 = phi_4664_;
let _e356 = (*c_5);
(*c_5) = mix(_e356, _e355, vec3(_e332));
}
let _e359 = (*c_5);
param_4 = _e359;
let _e360 = worldLight_f((&param_4));
let _e362 = (*c_5);
let _e365 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e360), _e362, vec3((1f + (select(1.2f, 1f, (_e365 < 0f)) * _e365)))), vec3<f32>(0f, 0f, 0f));
let _e375 = given.uMist[3u];
if (_e375 > 0f) {
let _e378 = (*p_1)[1u];
let _e380 = clamp((0.5f + _e378), 0f, 1f);
let _e382 = given.uMistFrom;
if (_e382 < 0f) {
phi_4665_ = mix(1f, (1f - _e380), -(_e382));
} else {
phi_4665_ = mix(1f, _e380, _e382);
}
let _e389 = phi_4665_;
let _e390 = (*c_5);
let _e392 = given.uMist;
(*c_5) = mix(_e390, _e392.xyz, vec3(clamp((_e375 * mix(1f, (1.4f * _e389), abs(_e382))), 0f, 1f)));
}
let _e401 = (*c_5);
let _e403 = given.uEdge;
let _e404 = (*p_1);
return (_e401 * (1f - (_e403 * smoothstep(0.3f, 1.05f, length((_e404 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e295 = (*p_2);
let _e296 = floor(_e295);
let _e297 = (*p_2);
let _e298 = fract(_e297);
f = ((_e298 * _e298) * (vec2<f32>(3f, 3f) - (_e298 * 2f)));
param_5 = _e296;
let _e303 = hash21_f((&param_5));
param_6 = (_e296 + vec2<f32>(1f, 0f));
let _e305 = hash21_f((&param_6));
let _e307 = f[0u];
param_7 = (_e296 + vec2<f32>(0f, 1f));
let _e310 = hash21_f((&param_7));
param_8 = (_e296 + vec2<f32>(1f, 1f));
let _e312 = hash21_f((&param_8));
let _e313 = f[0u];
let _e316 = f[1u];
return mix(mix(_e303, _e305, _e307), mix(_e310, _e312, _e313), _e316);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e290 = (*light);
(*light) = max(_e290, vec3<f32>(0f, 0f, 0f));
let _e292 = (*light);
let _e293 = (*light);
let _e297 = (*light);
(*light) = ((_e292 * (vec3<f32>(1f, 1f, 1f) + (_e293 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e297));
let _e300 = (*light);
return pow(_e300, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e292 = (*p_3);
param_9 = _e292;
let _e293 = hash21_f((&param_9));
let _e294 = (*p_3);
param_10 = ((_e294 + vec2(_e293)) + vec2<f32>(17.3f, 17.3f));
let _e298 = hash21_f((&param_10));
return vec2<f32>(_e293, _e298);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e290 = (*a);
let _e291 = cos(_e290);
let _e292 = (*a);
let _e293 = sin(_e292);
return mat2x2<f32>(vec2<f32>(_e291, -(_e293)), vec2<f32>(_e293, _e291));
}
fn slGrains_f(col: ptr<function, vec3<f32>>, base: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var phi_4319_: f32;
var phi_4318_: i32;
var local: f32;
var local_1: f32;
let _e295 = (*col);
let _e296 = (*base);
let _e297 = (_e295 - _e296);
let _e302 = given.uOwn[2i];
let _e309 = given.uOwn[7i];
phi_4319_ = 0f;
phi_4318_ = 0i;
loop {
let _e312 = phi_4319_;
let _e314 = phi_4318_;
local = _e312;
if (_e314 < 2i) {
let _e316 = (_e314 == 0i);
let _e317 = select(131f, 92f, _e316);
let _e320 = given.uRes[1u];
let _e321 = (_e317 / _e320);
let _e322 = f32(_e314);
param_11 = (0.35f + (0.8f * _e322));
let _e325 = rot_f((&param_11));
let _e326 = (*p_4);
let _e330 = given.uTime;
let _e333 = (((_e325 * _e326) * _e317) + vec2<f32>(0f, (-0.25f * _e330)));
let _e334 = floor(_e333);
param_12 = (_e334 + vec2((3f * _e322)));
let _e340 = hash22_f((&param_12));
param_13 = (_e334 + vec2<f32>(7.7f, 7.7f));
let _e345 = hash21_f((&param_13));
let _e355 = ((0.2f + (0.16f * _e345)) * smoothstep((0.03f + ((0.5f * _e345) * _e345)), (0.1f + ((0.6f * _e345) * _e345)), (dot(abs(_e297), vec3<f32>(0.4f, 0.4f, 0.4f)) * (1f - (0.45f * max(_e302, 0f))))));
local_1 = max(_e312, (((1f - smoothstep((_e355 - _e321), (_e355 + _e321), length(((fract(_e333) - vec2<f32>(0.5f, 0.5f)) - ((_e340 - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * step(0.03f, _e355)) * select(0.6f, 1f, _e316)));
continue;
} else {
break;
}
continuing {
let _e379 = local_1;
phi_4319_ = _e379;
phi_4318_ = (_e314 + 1i);
}
}
let _e367 = (*col);
let _e368 = (*base);
let _e370 = local;
return mix(_e367, (_e368 + (_e297 * (0.12f + (2.3f * _e370)))), vec3(-(_e309)));
}
fn slGlint_f(s: ptr<function, vec3<f32>>, y: ptr<function, f32>) -> f32 {
let _e291 = (*y);
let _e293 = given.uHits;
let _e295 = (_e291 - mix(0.45f, -0.12f, _e293));
let _e297 = (*s)[0u];
let _e300 = (*s)[1u];
return ((((0.06f * _e297) + (0.5f * _e300)) * _e293) * exp(((-(_e295) * _e295) * 60f)));
}
fn slInk_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e290 = (*c_6);
let _e291 = (*c_6);
let _e294 = (*c_6);
return (((_e290 * _e291) * 1.4f) + (_e294 * 0.04f));
}
fn slLay_f(col_1: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, s_1: ptr<function, vec3<f32>>, dye: ptr<function, vec3<f32>>, L: ptr<function, f32>, along: ptr<function, f32>, y_1: ptr<function, f32>) -> vec3<f32> {
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: f32;
var phi_4316_: vec3<f32>;
var phi_4317_: vec3<f32>;
let _e304 = given.uOwn[2i];
let _e305 = max(_e304, 0f);
let _e308 = given.uOwn[3i];
let _e309 = max(_e308, 0f);
let _e311 = (*s_1)[2u];
let _e313 = (*s_1)[0u];
let _e315 = (_e311 / max(_e313, 0.001f));
let _e316 = (*col_1);
let _e317 = (*c_7);
let _e318 = (*along);
let _e325 = (_e316 + ((_e317 * _e318) * (1f + (0.35f * max(-(_e304), 0f)))));
let _e328 = given.uOwn[7i];
if (_e328 > 0f) {
let _e336 = (4f * abs((1f - (2f * fract(((_e315 * 1.25f) + 0.2f))))));
let _e338 = (*dye);
let _e341 = given.uKind[0i];
let _e344 = given.uKind[1i];
let _e350 = given.uKind[2i];
let _e357 = given.uKind[3i];
let _e364 = given.uKind[4i];
(*dye) = mix(_e338, mix(mix(mix(mix(_e341, _e344, vec3(clamp((4f - _e336), 0f, 1f))), _e350, vec3(clamp((3f - _e336), 0f, 1f))), _e357, vec3(clamp((2f - _e336), 0f, 1f))), _e364, vec3(clamp((1f - _e336), 0f, 1f))), vec3(_e328));
}
phi_4316_ = _e325;
if (_e305 > 0f) {
let _e372 = (*s_1)[0u];
let _e373 = (*L);
let _e378 = (*s_1)[1u];
let _e380 = (*L);
let _e385 = (*along);
let _e388 = given.uHits;
let _e390 = (*y_1);
let _e391 = mix(0.45f, -0.12f, _e388);
let _e394 = (*y_1);
let _e401 = (*dye);
let _e403 = max((vec3<f32>(1.06f, 1.06f, 1.06f) - _e401), vec3<f32>(0.03f, 0.03f, 0.03f));
let _e404 = (*col_1);
let _e414 = given.uKind[4i];
param_14 = _e414;
let _e415 = slInk_f((&param_14));
let _e417 = (*s_1);
param_15 = _e417;
let _e418 = (*y_1);
param_16 = _e418;
let _e419 = slGlint_f((&param_15), (&param_16));
let _e421 = (*along);
phi_4316_ = mix(_e325, ((_e404 * exp((((_e403 * -(min(((((_e372 * (0.12f + (0.5f * _e373))) + ((0.75f * _e378) * (0.4f + (0.6f * _e380)))) * _e385) * (1f + ((2.2f * _e388) * exp(((-30f * (_e390 - _e391)) * (_e394 - _e391)))))), 4f))) * _e403) * 2.1f))) + ((((_e415 + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e419) * _e421) * 0.4f)), vec3(_e305));
}
let _e428 = phi_4316_;
phi_4317_ = _e428;
if (_e309 > 0f) {
let _e430 = (*s_1)[0u];
let _e432 = (*along);
let _e434 = (*along);
let _e442 = (0.5f + (0.5f * sin(((_e315 * 9f) + 1f))));
let _e443 = (*y_1);
let _e447 = (*dye);
let _e448 = (*dye);
let _e450 = (*dye);
let _e451 = mix((_e447 * _e448), _e450, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e461 = (*L);
let _e465 = slSilver;
let _e468 = (*s_1)[1u];
let _e476 = given.uKind[4i];
param_17 = _e476;
let _e477 = slInk_f((&param_17));
let _e479 = (*s_1);
param_18 = _e479;
let _e480 = (*y_1);
param_19 = _e480;
let _e481 = slGlint_f((&param_18), (&param_19));
phi_4317_ = mix(_e428, ((((((_e451 * ((0.1f + ((0.4f * _e442) * _e442)) + (0.55f * _e315))) * (0.45f + (0.7f * clamp((0.5f + (0.9f * _e443)), 0f, 1f)))) * (0.62f + (0.85f * _e461))) + (mix(_e451, _e465, vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.28f * min((_e468 * 0.2f), 1.2f)))) + (((_e477 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e481) * 0.5f)) * mix(1f, 1.3f, _e305)), vec3(((1f - exp((((-4.5f * _e430) * _e432) * _e434))) * _e309)));
}
let _e491 = phi_4317_;
return _e491;
}
fn slLight_f(s_2: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>, much: ptr<function, f32>) -> vec3<f32> {
var param_20: vec3<f32>;
var phi_4314_: f32;
let _e294 = (*s_2)[2u];
let _e296 = (*s_2)[0u];
let _e298 = (_e294 / max(_e296, 0.001f));
let _e301 = given.uOwn[7i];
phi_4314_ = _e298;
if (_e301 > 0f) {
let _e309 = (4f * abs((1f - (2f * fract(((_e298 * 1.25f) + 0.2f))))));
let _e311 = (*ink);
let _e314 = given.uKind[0i];
let _e317 = given.uKind[1i];
let _e323 = given.uKind[2i];
let _e330 = given.uKind[3i];
let _e337 = given.uKind[4i];
param_20 = mix(mix(mix(mix(_e314, _e317, vec3(clamp((4f - _e309), 0f, 1f))), _e323, vec3(clamp((3f - _e309), 0f, 1f))), _e330, vec3(clamp((2f - _e309), 0f, 1f))), _e337, vec3(clamp((1f - _e309), 0f, 1f)));
let _e342 = slInk_f((&param_20));
(*ink) = mix(_e311, (_e342 * 1.4f), vec3(_e301));
let _e346 = (*much);
(*much) = mix(_e346, 0.85f, _e301);
phi_4314_ = mix(_e298, 1f, _e301);
}
let _e350 = phi_4314_;
let _e351 = slDyed;
if (_e351 > 0f) {
let _e353 = slSilver;
let _e354 = (*ink);
let _e356 = (*much);
let _e357 = slDyed;
let _e365 = (*s_2)[0u];
let _e367 = slSilver;
let _e369 = given.uTone;
let _e373 = given.uHigh;
let _e377 = given.uMic;
let _e382 = (*s_2)[1u];
return ((mix(_e353, (_e354 * 1.5f), vec3((0.15f + (max(_e356, (0.8f * _e357)) * smoothstep(0.1f, 0.6f, _e350))))) * _e365) + ((_e367 * (((0.6f + (0.5f * _e369)) + (0.8f * _e373)) + (0.8f * _e377))) * _e382));
}
let _e385 = (*ink);
let _e386 = (*much);
let _e392 = (*s_2)[0u];
let _e395 = given.uTone;
let _e399 = given.uHigh;
let _e403 = given.uMic;
let _e408 = (*s_2)[1u];
return ((mix(vec3<f32>(0.72f, 0.81f, 0.95f), _e385, vec3((0.15f + (_e386 * smoothstep(0.15f, 0.75f, _e350))))) * _e392) + ((vec3<f32>(0.72f, 0.81f, 0.95f) * (((0.6f + (0.5f * _e395)) + (0.8f * _e399)) + (0.8f * _e403))) * _e408));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_275_: bool;
var phi_282_: bool;
var phi_289_: bool;
let _e291 = (*uv)[0u];
let _e292 = (_e291 < 0f);
phi_275_ = _e292;
if !(_e292) {
let _e294 = (*uv)[0u];
phi_275_ = (_e294 > 1f);
}
let _e297 = phi_275_;
phi_282_ = _e297;
if !(_e297) {
let _e300 = (*uv)[1u];
phi_282_ = (_e300 < 0f);
}
let _e303 = phi_282_;
phi_289_ = _e303;
if !(_e303) {
let _e306 = (*uv)[1u];
phi_289_ = (_e306 > 1f);
}
let _e309 = phi_289_;
if _e309 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e310 = (*uv);
let _e311 = textureSample(uMapT, uMapS, _e310);
return _e311;
}
fn slVeil_f(q_1: ptr<function, vec2<f32>>, v: ptr<function, SlVeil>) -> vec3<f32> {
var e1_: vec2<f32>;
var e2_: vec2<f32>;
var param_21: f32;
var param_22: f32;
var du: vec2<f32>;
var um: vec2<f32>;
var param_23: vec2<f32>;
var phi_4279_: f32;
var phi_4278_: f32;
var phi_4277_: vec3<f32>;
var phi_4276_: i32;
var phi_637_: bool;
var phi_4299_: vec3<f32>;
var phi_4283_: i32;
var phi_4290_: f32;
var phi_4294_: f32;
var phi_4295_: f32;
var phi_4313_: vec3<f32>;
var phi_4304_: vec3<f32>;
var phi_4303_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e299 = (*q_1)[1u];
let _e301 = (*v).taper;
let _e303 = mix(_e301, 1f, smoothstep(-0.5f, 0.35f, _e299));
let _e305 = (*v).wide;
let _e306 = (_e305 * _e303);
let _e308 = (*v).deep;
let _e309 = (_e308 * _e303);
let _e311 = (*v).blur;
let _e313 = (*q_1)[0u];
if (abs(_e313) > (((0.5f * _e306) + (_e309 * 1.8f)) + _e311)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e321 = (*v).turn;
let _e323 = (*v).twist;
let _e328 = (*v).seed;
let _e330 = slT;
let _e335 = ((_e321 + (_e323 * _e299)) + (0.4f * sin((((_e299 * 2.3f) + _e328) + (_e330 * 0.5f)))));
let _e338 = ((cos(_e335) * 0.7f) + 0.45f);
let _e339 = sin(_e335);
let _e340 = (*q_1)[0u];
if (abs(_e340) > ((((0.56f * _e306) * abs(_e339)) + ((_e309 * 1.56f) * abs(_e338))) + _e311)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e352 = (*v).phase;
let _e356 = slT;
let _e359 = (*v).seed;
let _e364 = (*v).phase;
let _e369 = (*v).seed;
let _e373 = slT;
let _e380 = (*v).parts;
let _e381 = f32(_e380);
let _e383 = (*v).waves;
let _e385 = ((6.2831855f * _e383) / _e381);
let _e388 = (((_e352 + (_e299 * 2.4f)) + (0.9f * sin((((_e299 * 3.1f) - (_e356 * 0.7f)) + _e359)))) - (0.5f * _e385));
e1_ = vec2<f32>(cos(_e388), sin(_e388));
let _e393 = (((((_e364 * -1.3f) - (_e299 * 4.3f)) + (_e369 * 2f)) + (0.8f * sin(((_e299 * 2.6f) + (_e373 * 0.4f))))) - (_e385 * 0.915f));
e2_ = vec2<f32>(cos(_e393), sin(_e393));
param_21 = _e385;
let _e397 = rot_f((&param_21));
param_22 = (_e385 * 1.83f);
let _e398 = rot_f((&param_22));
phi_4279_ = 0f;
phi_4278_ = 0f;
phi_4277_ = vec3<f32>(0f, 0f, 0f);
phi_4276_ = 0i;
loop {
let _e400 = phi_4279_;
let _e402 = phi_4278_;
let _e404 = phi_4277_;
let _e406 = phi_4276_;
local_2 = _e404;
let _e407 = (*v).parts;
if (_e406 < (min(_e407, 12i) + 2i)) {
let _e418 = e1_[1u];
let _e420 = e2_[1u];
let _e425 = ((((((f32(_e406) - 0.5f) / _e381) - 0.5f) * _e306) * _e339) + ((_e309 * (_e418 + (0.55f * _e420))) * _e338));
let _e426 = e1_;
e1_ = (_e426 * _e397);
let _e428 = e2_;
e2_ = (_e428 * _e398);
local_3 = _e425;
phi_4303_ = _e404;
if (_e406 > 1i) {
let _e435 = (*q_1)[0u];
let _e437 = (_e435 > (min(min(_e402, _e425), _e400) - _e311));
phi_637_ = _e437;
if _e437 {
let _e438 = (*q_1)[0u];
phi_637_ = (_e438 < (max(max(_e402, _e425), _e400) + _e311));
}
let _e442 = phi_637_;
phi_4304_ = _e404;
if _e442 {
let _e446 = (0.5f * ((_e402 - (2f * _e400)) + _e425));
let _e447 = (_e400 - _e402);
let _e452 = (_e446 + select(0.0002f, -0.0002f, (_e446 < 0f)));
let _e455 = (*q_1)[0u];
let _e465 = sqrt(max((vec2((_e447 * _e447)) - ((vec2(((0.5f * (_e402 + _e400)) - _e455)) + vec2<f32>(-(_e311), _e311)) * (4f * _e452))), vec2<f32>(0f, 0f)));
let _e466 = -(_e465);
let _e477 = clamp(((vec4<f32>(_e466.x, _e466.y, _e465.x, _e465.y) - vec4(_e447)) / vec4((2f * _e452))), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e478 = _e477.yw;
let _e479 = _e477.xz;
let _e482 = vec2(_e381);
du = (abs((_e478 - _e479)) / _e482);
um = ((vec2(f32((_e406 - 2i))) + ((_e478 + _e479) * 0.5f)) / _e482);
phi_4299_ = _e404;
phi_4283_ = 0i;
loop {
let _e492 = phi_4299_;
let _e494 = phi_4283_;
local_6 = _e492;
if (_e494 < 2i) {
let _e497 = du[_e494];
phi_4313_ = _e492;
if (_e497 > 0f) {
let _e500 = um[_e494];
let _e501 = du[_e494];
let _e510 = (*v).fine;
if (_e510 < 0f) {
phi_4290_ = 0.8f;
} else {
let _e513 = (*v).seed;
param_23 = vec2<f32>(((_e500 * 17f) + _e513), (_e299 * 1.5f));
let _e517 = noise_f((&param_23));
phi_4290_ = (0.4f + (0.8f * _e517));
}
let _e521 = phi_4290_;
let _e522 = ((((_e501 / (2f * _e311)) * smoothstep(0f, 0.5f, _e500)) * (1f - smoothstep(0.9f, 1f, _e500))) * _e521);
let _e523 = (*v).fine;
let _e524 = du[_e494];
let _e528 = (_e523 * clamp((1f - (45f * _e524)), 0f, 1f));
phi_4294_ = _e522;
if (_e528 > 0.01f) {
let _e535 = (*v).seed;
phi_4294_ = (_e522 * (1f + ((0.35f * _e528) * sin(((_e500 * 210f) + (4f * sin((((_e500 * 47f) + (_e299 * 3f)) + _e535))))))));
}
let _e545 = phi_4294_;
let _e546 = slThread;
phi_4295_ = _e545;
if (_e546 > 0f) {
let _e548 = du[_e494];
let _e553 = (*v).seed;
let _e557 = (0.5f + (0.5f * sin(((_e500 * 150f) + _e553))));
let _e564 = slThread;
phi_4295_ = (_e545 * mix(1f, mix(0.8f, (0.12f + ((((2.6f * _e557) * _e557) * _e557) * _e557)), clamp((1.2f - (26f * _e548)), 0f, 1f)), _e564));
}
let _e568 = phi_4295_;
phi_4313_ = (_e492 + (vec3<f32>(1f, smoothstep(2.5f, 12f, _e568), _e500) * _e568));
}
let _e574 = phi_4313_;
local_5 = _e574;
continue;
} else {
break;
}
continuing {
let _e594 = local_5;
phi_4299_ = _e594;
phi_4283_ = (_e494 + 1i);
}
}
let _e602 = local_6;
phi_4304_ = _e602;
}
let _e577 = phi_4304_;
phi_4303_ = _e577;
}
let _e579 = phi_4303_;
local_4 = _e579;
continue;
} else {
break;
}
continuing {
let _e585 = local_3;
phi_4279_ = _e585;
phi_4278_ = _e400;
let _e589 = local_4;
phi_4277_ = _e589;
phi_4276_ = (_e406 + 1i);
}
}
let _e582 = local_2;
return _e582;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e290 = (*k);
(*k) = clamp(_e290, 0f, 4f);
let _e292 = (*k);
let _e294 = i32(floor(_e292));
let _e297 = given.uKind[_e294];
let _e302 = given.uKind[min((_e294 + 1i), 4i)];
let _e303 = (*k);
return mix(_e297, _e302, vec3(fract(_e303)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e290 = (*n);
return fract((sin((_e290 * 127.1f)) * 43758.547f));
}
fn slBase_f(was: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_24: vec3<f32>;
let _e294 = given.uOwn[2i];
let _e295 = max(_e294, 0f);
let _e297 = max(-(_e294), 0f);
let _e298 = (*p_5);
let _e300 = length((_e298 - vec2<f32>(0.1f, 0.12f)));
if (_e295 > 0f) {
let _e302 = (*was);
let _e305 = given.uKind[4i];
let _e309 = given.uKind[4i][0u];
let _e313 = given.uKind[4i][1u];
let _e318 = given.uKind[4i][2u];
let _e332 = given.uLevel;
(*was) = mix(_e302, ((vec3<f32>(1.75f, 1.67f, 1.53f) * mix(vec3<f32>(1f, 1f, 1f), (_e305 / vec3(max(max(_e309, _e313), max(_e318, 0.05f)))), vec3<f32>(0.75f, 0.75f, 0.75f))) * ((0.72f + (0.42f * exp(((-(_e300) * _e300) * 1.6f)))) + (0.06f * _e332))), vec3(_e295));
}
if (_e297 > 0f) {
let _e339 = (*was);
let _e342 = given.uKind[0i];
param_24 = _e342;
let _e343 = slInk_f((&param_24));
let _e354 = given.uLevel;
(*was) = mix(_e339, ((((_e343 * 0.75f) + vec3<f32>(0.004f, 0.004f, 0.004f)) * (0.16f + (0.8f * exp(((-(_e300) * _e300) * 1.8f))))) * (0.85f + (0.35f * _e354))), vec3(_e297));
}
let _e360 = (*was);
return _e360;
}
fn slTurning_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_25: vec3<f32>;
var param_26: vec2<f32>;
var v_1: SlVeil;
var q_2: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var o: SlVeil;
var at: vec2<f32>;
var param_33: f32;
var q2_: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: vec3<f32>;
var s_3: vec3<f32>;
var param_37: vec2<f32>;
var param_38: SlVeil;
var param_39: vec2<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec3<f32>;
var s_4: vec3<f32>;
var param_57: vec2<f32>;
var param_58: SlVeil;
var param_59: vec2<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec2<f32>;
var param_70: vec3<f32>;
var phi_2548_: bool;
var phi_2555_: bool;
var phi_2562_: bool;
var phi_2569_: bool;
var phi_2576_: bool;
var phi_2583_: bool;
var phi_4596_: vec3<f32>;
var phi_4593_: vec3<f32>;
var phi_4592_: i32;
var phi_4637_: f32;
var phi_4609_: f32;
var phi_4622_: f32;
var phi_4618_: f32;
var phi_4631_: vec3<f32>;
var phi_4630_: vec3<f32>;
var phi_4623_: i32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var phi_4605_: vec3<f32>;
var phi_4604_: i32;
var local_9: vec3<f32>;
var phi_4644_: vec3<f32>;
var local_10: vec3<f32>;
var phi_4603_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e343 = (*p_6);
let _e344 = (_e343 - vec2<f32>(0.3f, 0f));
let _e349 = (vec3<f32>(0.0012f, 0.0016f, 0.003f) + (vec3<f32>(0.002f, 0.0027f, 0.005f) * exp((-4f * dot(_e344, _e344)))));
let _e350 = (*p_6);
let _e353 = given.uOwn[0i];
let _e354 = (_e353 != 0f);
phi_2548_ = _e354;
if !(_e354) {
let _e358 = given.uOwn[1i];
phi_2548_ = (_e358 != 0f);
}
let _e361 = phi_2548_;
phi_2555_ = _e361;
if !(_e361) {
let _e365 = given.uOwn[2i];
phi_2555_ = (_e365 != 0f);
}
let _e368 = phi_2555_;
phi_2562_ = _e368;
if !(_e368) {
let _e372 = given.uOwn[3i];
phi_2562_ = (_e372 != 0f);
}
let _e375 = phi_2562_;
phi_2569_ = _e375;
if !(_e375) {
let _e379 = given.uOwn[4i];
phi_2569_ = (_e379 != 0f);
}
let _e382 = phi_2569_;
phi_2576_ = _e382;
if !(_e382) {
let _e386 = given.uOwn[5i];
phi_2576_ = (_e386 != 0f);
}
let _e389 = phi_2576_;
phi_2583_ = _e389;
if !(_e389) {
let _e393 = given.uOwn[7i];
phi_2583_ = (_e393 != 0f);
}
let _e396 = phi_2583_;
let _e399 = given.uOwn[2i];
phi_4596_ = _e349;
if (_e399 != 0f) {
param_25 = _e349;
let _e401 = (*p_6);
param_26 = _e401;
let _e402 = slBase_f((&param_25), (&param_26));
phi_4596_ = _e402;
}
let _e404 = phi_4596_;
let _e407 = given.uOwn[1i];
let _e408 = max(_e407, 0f);
let _e410 = max(-(_e407), 0f);
let _e413 = given.uOwn[4i];
let _e414 = max(_e413, 0f);
let _e416 = max(-(_e413), 0f);
let _e418 = given.uSpace;
let _e421 = (*p_6);
(*p_6) = (_e421 * (0.97f + (0.06f * _e418)));
let _e424 = given.uCue;
phi_4593_ = _e404;
phi_4592_ = 0i;
loop {
let _e429 = phi_4593_;
let _e431 = phi_4592_;
local_10 = _e429;
local_14 = _e429;
if (_e431 < select(2i, 4i, (_e353 > 0f))) {
let _e435 = slGo;
let _e437 = f32(_e431);
let _e440 = (_e431 > 1i);
let _e442 = (((_e435 * 0.16f) + (0.5f * _e437)) + select(0f, 0.25f, _e440));
let _e443 = floor(_e442);
let _e448 = fract(_e442);
let _e452 = (smoothstep(0f, 0.1f, _e448) * (1f - smoothstep(0.41f, 0.58f, _e448)));
if (_e452 <= 0f) {
phi_4644_ = _e429;
continue;
}
let _e456 = (((_e443 - (floor((_e443 / 32f)) * 32f)) * 7.31f) + (3f * _e437));
let _e457 = (_e456 + 1f);
v_1.seed = _e457;
let _e460 = slGo;
v_1.phase = ((_e457 * 3f) + (_e460 * 0.6f));
v_1.turn = (0.02f + (2.6f * _e448));
v_1.twist = (2.4f * _e448);
let _e470 = given.uTone;
v_1.blur = (0.0018f + (0.0015f * (1f - _e470)));
v_1.taper = 0.12f;
v_1.fine = 0.5f;
v_1.parts = 11i;
let _e479 = given.uLow;
v_1.wide = ((0.65f + (0.2f * _e479)) + (0.35f * ((4f * _e424) * (1f - _e424))));
v_1.deep = (0.012f + (0.2f * smoothstep(-0.05f, 0.5f, _e448)));
v_1.waves = 1.8f;
let _e490 = (*p_6);
param_27 = _e457;
let _e491 = hash11_f((&param_27));
q_2 = (_e490 - vec2<f32>((0.2f + (0.1f * (_e491 - 0.5f))), -0.03f));
let _e497 = (_e456 + 3f);
param_28 = _e497;
let _e498 = hash11_f((&param_28));
let _e501 = q_2;
let _e502 = dot(_e501, _e501);
let _e508 = (_e456 + 2f);
param_29 = _e508;
let _e509 = hash11_f((&param_29));
param_30 = ((((0.7f + (0.8f * _e498)) * exp((_e502 * -5f))) + 0.5f) + (1.1f * (_e509 - 0.5f)));
let _e513 = rot_f((&param_30));
let _e514 = q_2;
q_2 = (_e513 * _e514);
let _e517 = q_2[1u];
let _e522 = q_2[1u];
let _e524 = q_2[1u];
let _e528 = q_2[0u];
q_2[0u] = (_e528 - ((0.08f * sin(((_e517 * 4f) + _e457))) - ((0.6f * _e522) * _e524)));
if _e396 {
param_31 = _e508;
let _e530 = hash11_f((&param_31));
let _e532 = (1.1f * (_e530 - 0.5f));
param_32 = _e497;
let _e534 = hash11_f((&param_32));
let _e537 = v_1;
o = _e537;
param_33 = _e457;
let _e538 = hash11_f((&param_33));
at = vec2<f32>((0.2f + (0.1f * (_e538 - 0.5f))), -0.03f);
phi_4637_ = _e452;
phi_4609_ = (0.5f + _e532);
if _e440 {
let _e544 = at[0u];
at[0u] = (_e544 - 0.62f);
phi_4637_ = (_e452 * _e353);
phi_4609_ = (-0.5f - _e532);
}
let _e549 = phi_4637_;
let _e551 = phi_4609_;
if (_e353 < 0f) {
let _e556 = o.waves;
o.waves = (_e556 * (1f + (0.6f * _e353)));
let _e561 = o.deep;
o.deep = (_e561 * (1f - (0.3f * _e353)));
let _e566 = o.wide;
o.wide = (_e566 * (1f - (0.35f * _e353)));
let _e570 = at[0u];
at[0u] = (_e570 + (0.12f * _e353));
}
let _e572 = at;
at = mix(mix(_e572, vec2<f32>((0.02f + (0.14f * _e551)), 0f), vec2(_e408)), vec2<f32>((0.12f * _e551), (0.05f * _e551)), vec2(_e410));
let _e587 = mix(_e551, (((0.45f * _e551) - 0.2f) + select(0f, 0.5f, _e440)), _e408);
let _e591 = max(_e408, _e410);
let _e594 = ((0.7f + (0.8f * _e534)) * (1f - (0.8f * _e591)));
let _e596 = (1f - (0.6f * _e591));
let _e599 = o.turn;
o.turn = (_e599 + (0.6f * _e408));
let _e607 = o.wide;
o.wide = (_e607 * ((1f + (0.9f * _e414)) * (1f - (0.72f * _e416))));
let _e615 = o.deep;
o.deep = (_e615 * ((1f + (0.5f * _e414)) * (1f - (0.62f * _e416))));
let _e618 = o.taper;
o.taper = mix(_e618, 0.6f, max((0.8f * _e414), _e410));
let _e624 = given.uOwn[5i];
if (_e624 > 0f) {
let _e629 = o.twist;
o.twist = (_e629 * (1f + (3f * _e624)));
let _e632 = o.twist;
o.twist = (_e632 + (4f * _e624));
let _e636 = o.deep;
o.deep = (_e636 * (1f + (0.2f * _e624)));
let _e641 = o.waves;
o.waves = (_e641 * (1f - (0.35f * _e624)));
}
phi_4622_ = _e596;
phi_4618_ = _e594;
if (_e624 < 0f) {
let _e644 = (1f + _e624);
let _e646 = o.twist;
o.twist = (_e646 * _e644);
let _e652 = o.turn;
o.turn = mix((1.2f + (0.5f * _e448)), _e652, _e644);
let _e656 = o.deep;
o.deep = (_e656 * (0.4f + (0.6f * _e644)));
phi_4622_ = (_e596 * _e644);
phi_4618_ = (_e594 * _e644);
}
let _e659 = phi_4622_;
let _e661 = phi_4618_;
let _e662 = (*p_6);
let _e663 = at;
let _e664 = (_e662 - _e663);
q2_ = _e664;
let _e665 = dot(_e664, _e664);
param_34 = ((_e661 * exp((_e665 * -5f))) + mix(_e587, (1.45f + (0.15f * _e587)), _e410));
let _e671 = rot_f((&param_34));
let _e672 = q2_;
q2_ = (_e671 * _e672);
if (_e410 > 0f) {
let _e677 = q2_[1u];
q2_[1u] = (_e677 * mix(1f, 0.62f, _e410));
}
let _e680 = q2_[1u];
let _e686 = q2_[1u];
let _e688 = q2_[1u];
let _e692 = q2_[0u];
q2_[0u] = (_e692 - ((0.08f * sin(((_e680 * 4f) + _e457))) - (((0.6f * _e659) * _e686) * _e688)));
let _e694 = q2_[1u];
let _e696 = q2_[1u];
let _e698 = q2_[1u];
let _e700 = q2_[1u];
let _e703 = q2_[1u];
let _e707 = max(((exp(((((-9.4f * _e694) * _e696) * _e698) * _e700)) * smoothstep(-0.75f, -0.3f, _e703)) - 0.015f), 0f);
let _e711 = (_e707 * ((_e707 / (_e707 + 0.06f)) * 1.05f));
if (_e711 <= 0f) {
phi_4644_ = _e429;
continue;
}
let _e713 = q2_[1u];
let _e717 = (clamp(((_e713 * 1.2f) + 0.5f), 0f, 1f) * 3f);
let _e725 = given.uDrone;
let _e727 = given.uKeys;
let _e731 = given.uPad;
let _e733 = given.uTexture;
let _e735 = given.uPhrase;
let _e739 = (dot(max((vec4<f32>(1f, 1f, 1f, 1f) - (abs((vec4(_e717) - vec4<f32>(0f, 1f, 2f, 3f))) * 0.7f)), vec4<f32>(0f, 0f, 0f, 0f)), vec4<f32>((_e725 + (0.4f * _e727)), _e731, _e733, _e735)) + (0.4f * _e725));
param_35 = _e717;
let _e740 = kindColour_f((&param_35));
param_36 = _e740;
let _e741 = slInk_f((&param_36));
phi_4631_ = vec3<f32>(0f, 0f, 0f);
phi_4630_ = vec3<f32>(0f, 0f, 0f);
phi_4623_ = 0i;
loop {
let _e743 = phi_4631_;
let _e745 = phi_4630_;
let _e747 = phi_4623_;
local_7 = _e745;
local_8 = _e743;
if (_e747 < 2i) {
let _e749 = q2_;
param_37 = (_e749 + vec2<f32>(((0.0036f * f32(_e747)) - 0.0018f), 0f));
let _e755 = o;
param_38 = _e755;
let _e756 = slVeil_f((&param_37), (&param_38));
s_3 = _e756;
let _e757 = q2_[1u];
let _e761 = s_3[2u];
let _e763 = s_3[0u];
param_39 = vec2<f32>((0.5f + (0.62f * _e757)), (_e761 / max(_e763, 0.001f)));
let _e767 = piece_f((&param_39));
param_40 = _e756;
param_41 = _e741;
param_42 = 0.8f;
let _e770 = slLight_f((&param_40), (&param_41), (&param_42));
param_43 = _e767.xyz;
let _e772 = slInk_f((&param_43));
let _e773 = s_3[0u];
let _e779 = given.uKind[4i];
param_44 = _e779;
let _e780 = slInk_f((&param_44));
param_45 = _e756;
let _e782 = q2_[1u];
param_46 = _e782;
let _e783 = slGlint_f((&param_45), (&param_46));
local_11 = (_e743 + (_e756 * 0.5f));
local_12 = (_e745 + (((_e770 + ((_e772 * _e773) * 0.7f)) + (((_e780 + vec3<f32>(0.4f, 0.4f, 0.4f)) * _e783) * 9f)) * select(vec3<f32>(0f, 0.5f, 1f), vec3<f32>(1f, 0.5f, 0f), vec3((_e747 == 0i)))));
continue;
} else {
break;
}
continuing {
let _e951 = local_11;
phi_4631_ = _e951;
let _e954 = local_12;
phi_4630_ = _e954;
phi_4623_ = (_e747 + 1i);
}
}
let _e795 = given.uEnergy;
let _e803 = local_7;
param_47 = _e717;
let _e805 = kindColour_f((&param_47));
param_48 = _e429;
param_49 = (_e803 * ((0.05f + ((0.14f * _e739) * (0.8f + (0.45f * _e795)))) + (0.06f * _e424)));
let _e808 = local_8;
param_50 = _e808;
param_51 = _e805;
param_52 = min(_e739, 1.2f);
param_53 = _e711;
let _e809 = q2_[1u];
param_54 = _e809;
let _e810 = slLay_f((&param_48), (&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
phi_4644_ = mix(_e429, _e810, vec3(_e549));
continue;
}
let _e813 = q_2[1u];
let _e815 = q_2[1u];
let _e817 = q_2[1u];
let _e819 = q_2[1u];
let _e822 = q_2[1u];
let _e826 = max(((exp(((((-9.4f * _e813) * _e815) * _e817) * _e819)) * smoothstep(-0.75f, -0.3f, _e822)) - 0.015f), 0f);
let _e830 = (_e826 * ((_e826 / (_e826 + 0.06f)) * 1.05f));
if (_e830 <= 0f) {
phi_4644_ = _e429;
continue;
}
let _e832 = q_2[1u];
let _e836 = (clamp(((_e832 * 1.2f) + 0.5f), 0f, 1f) * 3f);
let _e844 = given.uDrone;
let _e846 = given.uKeys;
let _e850 = given.uPad;
let _e852 = given.uTexture;
let _e854 = given.uPhrase;
param_55 = _e836;
let _e859 = kindColour_f((&param_55));
param_56 = _e859;
let _e860 = slInk_f((&param_56));
phi_4605_ = vec3<f32>(0f, 0f, 0f);
phi_4604_ = 0i;
loop {
let _e862 = phi_4605_;
let _e864 = phi_4604_;
local_9 = _e862;
if (_e864 < 2i) {
let _e866 = q_2;
param_57 = (_e866 + vec2<f32>(((0.0036f * f32(_e864)) - 0.0018f), 0f));
let _e872 = v_1;
param_58 = _e872;
let _e873 = slVeil_f((&param_57), (&param_58));
s_4 = _e873;
let _e874 = q_2[1u];
let _e878 = s_4[2u];
let _e880 = s_4[0u];
param_59 = vec2<f32>((0.5f + (0.62f * _e874)), (_e878 / max(_e880, 0.001f)));
let _e884 = piece_f((&param_59));
param_60 = _e873;
param_61 = _e860;
param_62 = 0.8f;
let _e885 = slLight_f((&param_60), (&param_61), (&param_62));
param_63 = _e884.xyz;
let _e887 = slInk_f((&param_63));
let _e888 = s_4[0u];
let _e894 = given.uKind[4i];
param_64 = _e894;
let _e895 = slInk_f((&param_64));
param_65 = _e873;
let _e897 = q_2[1u];
param_66 = _e897;
let _e898 = slGlint_f((&param_65), (&param_66));
local_13 = (_e862 + (((_e885 + ((_e887 * _e888) * 0.7f)) + (((_e895 + vec3<f32>(0.4f, 0.4f, 0.4f)) * _e898) * 9f)) * select(vec3<f32>(0f, 0.5f, 1f), vec3<f32>(1f, 0.5f, 0f), vec3((_e864 == 0i)))));
continue;
} else {
break;
}
continuing {
let _e960 = local_13;
phi_4605_ = _e960;
phi_4604_ = (_e864 + 1i);
}
}
let _e909 = local_9;
let _e914 = given.uEnergy;
phi_4644_ = (_e429 + (((_e909 * _e830) * _e452) * ((0.05f + ((0.14f * (dot(max((vec4<f32>(1f, 1f, 1f, 1f) - (abs((vec4(_e836) - vec4<f32>(0f, 1f, 2f, 3f))) * 0.7f)), vec4<f32>(0f, 0f, 0f, 0f)), vec4<f32>((_e844 + (0.4f * _e846)), _e850, _e852, _e854)) + (0.4f * _e844))) * (0.8f + (0.45f * _e914)))) + (0.06f * _e424))));
continue;
} else {
break;
}
continuing {
let _e924 = phi_4644_;
phi_4593_ = _e924;
phi_4592_ = (_e431 + 1i);
}
}
let _e928 = given.uOwn[7i];
let _e967 = local_14;
phi_4603_ = _e967;
if (_e928 < 0f) {
let _e931 = local_10;
param_67 = _e931;
param_68 = _e404;
param_69 = _e350;
let _e932 = slGrains_f((&param_67), (&param_68), (&param_69));
phi_4603_ = _e932;
}
let _e934 = phi_4603_;
param_70 = _e934;
let _e935 = screenOf_f((&param_70));
return _e935;
}
fn slUnfolding_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_71: vec3<f32>;
var param_72: vec2<f32>;
var lv: array<f32, 4>;
var v_2: SlVeil;
var at_1: vec2<f32>;
var param_73: f32;
var q_3: vec2<f32>;
var param_74: f32;
var s_5: vec3<f32>;
var param_75: vec2<f32>;
var param_76: SlVeil;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec2<f32>;
var param_96: vec3<f32>;
var phi_1596_: bool;
var phi_1603_: bool;
var phi_1610_: bool;
var phi_1617_: bool;
var phi_1624_: bool;
var phi_1631_: bool;
var phi_4333_: vec3<f32>;
var phi_4329_: vec3<f32>;
var phi_4326_: i32;
var phi_4327_: i32;
var phi_4342_: i32;
var phi_4344_: i32;
var phi_4393_: f32;
var phi_4368_: f32;
var phi_4363_: f32;
var phi_4358_: f32;
var phi_4348_: f32;
var phi_4462_: f32;
var phi_4418_: f32;
var phi_4392_: f32;
var phi_4367_: f32;
var phi_4362_: f32;
var phi_4357_: f32;
var phi_4347_: f32;
var phi_4460_: f32;
var phi_4417_: f32;
var phi_4391_: f32;
var phi_4366_: f32;
var phi_4361_: f32;
var phi_4356_: f32;
var phi_4346_: f32;
var phi_4537_: f32;
var phi_4492_: f32;
var phi_4536_: f32;
var phi_4491_: f32;
var phi_4535_: f32;
var phi_4400_: f32;
var phi_4383_: f32;
var phi_4377_: f32;
var phi_4372_: f32;
var phi_4373_: f32;
var phi_4370_: f32;
var phi_4371_: f32;
var phi_4374_: f32;
var phi_4448_: f32;
var phi_4412_: f32;
var phi_4410_: f32;
var phi_4408_: f32;
var phi_4406_: f32;
var phi_4404_: f32;
var phi_4440_: f32;
var phi_4433_: f32;
var phi_4430_: f32;
var phi_4427_: f32;
var phi_4482_: f32;
var phi_4456_: f32;
var phi_4442_: f32;
var phi_4435_: f32;
var phi_4529_: f32;
var phi_4484_: f32;
var phi_4479_: f32;
var phi_4453_: f32;
var phi_4443_: f32;
var phi_4441_: f32;
var phi_4436_: f32;
var phi_4434_: f32;
var phi_4499_: vec3<f32>;
var phi_4500_: vec3<f32>;
var phi_4561_: vec3<f32>;
var local_15: vec3<f32>;
var phi_4340_: vec3<f32>;
var local_16: vec3<f32>;
let _e321 = (*p_7);
let _e322 = (_e321 - vec2<f32>(0.1f, 0.05f));
let _e327 = (vec3<f32>(0.0012f, 0.0016f, 0.003f) + (vec3<f32>(0.0015f, 0.003f, 0.0065f) * exp((-3f * dot(_e322, _e322)))));
let _e328 = (*p_7);
let _e331 = given.uOwn[0i];
let _e332 = (_e331 != 0f);
phi_1596_ = _e332;
if !(_e332) {
let _e336 = given.uOwn[1i];
phi_1596_ = (_e336 != 0f);
}
let _e339 = phi_1596_;
phi_1603_ = _e339;
if !(_e339) {
let _e343 = given.uOwn[2i];
phi_1603_ = (_e343 != 0f);
}
let _e346 = phi_1603_;
phi_1610_ = _e346;
if !(_e346) {
let _e350 = given.uOwn[3i];
phi_1610_ = (_e350 != 0f);
}
let _e353 = phi_1610_;
phi_1617_ = _e353;
if !(_e353) {
let _e357 = given.uOwn[4i];
phi_1617_ = (_e357 != 0f);
}
let _e360 = phi_1617_;
phi_1624_ = _e360;
if !(_e360) {
let _e364 = given.uOwn[5i];
phi_1624_ = (_e364 != 0f);
}
let _e367 = phi_1624_;
phi_1631_ = _e367;
if !(_e367) {
let _e371 = given.uOwn[7i];
phi_1631_ = (_e371 != 0f);
}
let _e374 = phi_1631_;
let _e377 = given.uOwn[2i];
phi_4333_ = _e327;
if (_e377 != 0f) {
param_71 = _e327;
let _e379 = (*p_7);
param_72 = _e379;
let _e380 = slBase_f((&param_71), (&param_72));
phi_4333_ = _e380;
}
let _e382 = phi_4333_;
let _e384 = given.uDrone;
let _e386 = given.uPad;
let _e388 = given.uTexture;
let _e390 = given.uPhrase;
lv = array<f32, 4>(_e384, _e386, _e388, _e390);
let _e393 = given.uCue;
let _e398 = given.uSpace;
let _e401 = (*p_7);
(*p_7) = (_e401 * (0.97f + (0.06f * _e398)));
phi_4329_ = _e382;
phi_4326_ = 0i;
loop {
let _e404 = phi_4329_;
let _e406 = phi_4326_;
local_15 = _e404;
local_16 = _e404;
if (_e331 > 0f) {
phi_4327_ = (4i + i32(ceil((_e331 * 4f))));
} else {
phi_4327_ = 4i;
}
let _e413 = phi_4327_;
if (_e406 < _e413) {
if (_e406 < 4i) {
phi_4342_ = _e406;
} else {
phi_4342_ = (_e406 - 4i);
}
let _e418 = phi_4342_;
let _e419 = f32(_e406);
let _e421 = (3.7f + (_e419 * 11.3f));
let _e423 = lv[_e418];
let _e424 = slGo;
let _e429 = ((_e424 * (0.8f + (0.13f * _e419))) + (_e419 * 1.9f));
v_2.seed = _e421;
v_2.phase = (_e429 * 0.9f);
v_2.turn = ((_e429 * 0.7f) + _e421);
let _e437 = given.uTone;
v_2.blur = (0.0018f + (0.0025f * (1f - _e437)));
v_2.taper = 0.08f;
let _e443 = (_e418 < 2i);
v_2.fine = select(-1f, 0f, _e443);
let _e446 = (_e418 == 2i);
if _e446 {
phi_4344_ = 10i;
} else {
phi_4344_ = select(9i, 8i, (_e418 == 3i));
}
let _e450 = phi_4344_;
v_2.parts = _e450;
let _e452 = (_e418 == 0i);
if _e452 {
at_1 = vec2<f32>(0.08f, 0f);
let _e454 = given.uLow;
v_2.wide = (0.75f + (0.3f * _e454));
v_2.deep = 0.17f;
v_2.waves = 1.5f;
v_2.twist = 1.6f;
phi_4460_ = 0.8f;
phi_4417_ = 0.045f;
phi_4391_ = -0.8f;
phi_4366_ = 0.62f;
phi_4361_ = -0.8f;
phi_4356_ = -0.95f;
phi_4346_ = _e423;
} else {
if (_e418 == 1i) {
at_1 = vec2<f32>(0.22f, 0.06f);
v_2.wide = (0.5f + (0.5f * ((4f * _e393) * (1f - _e393))));
v_2.deep = 0.11f;
v_2.waves = 1.7f;
v_2.twist = -2.2f;
phi_4462_ = 0.8f;
phi_4418_ = 0.008f;
phi_4392_ = 1.7f;
phi_4367_ = 0.42f;
phi_4362_ = 1.2f;
phi_4357_ = 0.35f;
phi_4347_ = (_e423 + (0.7f * _e393));
} else {
if _e446 {
at_1 = vec2<f32>(-0.47f, 0.2f);
v_2.wide = 0.3f;
v_2.deep = 0.11f;
v_2.waves = 2.4f;
v_2.twist = 3f;
let _e474 = v_2.blur;
v_2.blur = (_e474 * 1.6f);
v_2.taper = 0.3f;
phi_4393_ = 1.5f;
phi_4368_ = 0.34f;
phi_4363_ = 1.3f;
phi_4358_ = 2.5f;
phi_4348_ = _e423;
} else {
at_1 = vec2<f32>(0.46f, -0.17f);
v_2.wide = 0.26f;
v_2.deep = 0.11f;
v_2.waves = 1.5f;
v_2.twist = 2.6f;
v_2.taper = 0.3f;
let _e482 = given.uKeys;
phi_4393_ = -1.3f;
phi_4368_ = 0.46f;
phi_4363_ = -0.7f;
phi_4358_ = 1.35f;
phi_4348_ = ((0.85f * _e423) + (0.4f * _e482));
}
let _e486 = phi_4393_;
let _e488 = phi_4368_;
let _e490 = phi_4363_;
let _e492 = phi_4358_;
let _e494 = phi_4348_;
phi_4462_ = 0.6f;
phi_4418_ = 0.003f;
phi_4392_ = _e486;
phi_4367_ = _e488;
phi_4362_ = _e490;
phi_4357_ = _e492;
phi_4347_ = _e494;
}
let _e496 = phi_4462_;
let _e498 = phi_4418_;
let _e500 = phi_4392_;
let _e502 = phi_4367_;
let _e504 = phi_4362_;
let _e506 = phi_4357_;
let _e508 = phi_4347_;
phi_4460_ = _e496;
phi_4417_ = _e498;
phi_4391_ = _e500;
phi_4366_ = _e502;
phi_4361_ = _e504;
phi_4356_ = _e506;
phi_4346_ = _e508;
}
let _e510 = phi_4460_;
let _e512 = phi_4417_;
let _e514 = phi_4391_;
let _e516 = phi_4366_;
let _e518 = phi_4361_;
let _e520 = phi_4356_;
let _e522 = phi_4346_;
let _e523 = lv[_e418];
let _e527 = v_2.wide;
v_2.wide = (_e527 * (1f + (0.25f * _e523)));
phi_4529_ = 1f;
phi_4484_ = _e522;
phi_4479_ = _e512;
phi_4453_ = _e516;
phi_4443_ = 0f;
phi_4441_ = _e518;
phi_4436_ = _e520;
phi_4434_ = _e514;
if _e374 {
let _e531 = given.uOwn[1i];
let _e532 = max(_e531, 0f);
let _e534 = max(-(_e531), 0f);
let _e537 = given.uOwn[4i];
let _e538 = max(_e537, 0f);
let _e540 = max(-(_e537), 0f);
phi_4536_ = 1f;
phi_4491_ = _e522;
if (_e331 < 0f) {
if (_e418 > 0i) {
let _e543 = (1f + _e331);
if (_e543 <= 0f) {
phi_4561_ = _e404;
continue;
}
phi_4537_ = _e543;
phi_4492_ = _e522;
} else {
let _e546 = lv[0i];
let _e548 = lv[1i];
let _e551 = lv[2i];
let _e553 = lv[3i];
let _e556 = -(_e331);
let _e558 = at_1;
at_1 = mix(_e558, vec2<f32>(0.02f, 0f), vec2(_e556));
phi_4537_ = 1f;
phi_4492_ = mix(_e522, max(max(_e546, _e548), max(_e551, _e553)), _e556);
}
let _e562 = phi_4537_;
let _e564 = phi_4492_;
phi_4536_ = _e562;
phi_4491_ = _e564;
}
let _e566 = phi_4536_;
let _e568 = phi_4491_;
phi_4535_ = _e566;
phi_4400_ = _e518;
phi_4383_ = _e520;
phi_4377_ = _e516;
if (_e406 > 3i) {
let _e575 = at_1[0u];
let _e580 = at_1[1u];
at_1 = vec2<f32>(((_e575 * -1.15f) + 0.12f), (0.1f - _e580));
phi_4535_ = clamp((((_e331 * 4f) - _e419) + 4f), 0f, 1f);
phi_4400_ = -(_e518);
phi_4383_ = (_e520 + 2.4f);
phi_4377_ = (_e516 * 0.85f);
}
let _e587 = phi_4535_;
let _e589 = phi_4400_;
let _e591 = phi_4383_;
let _e593 = phi_4377_;
phi_4448_ = 0f;
phi_4412_ = _e589;
phi_4410_ = _e514;
phi_4408_ = _e593;
phi_4406_ = _e591;
if (_e532 > 0f) {
if (_e419 < 4f) {
if _e452 {
phi_4373_ = 0.72f;
} else {
if (_e418 == 1i) {
phi_4372_ = -0.12f;
} else {
phi_4372_ = select(-0.62f, 0.3f, _e446);
}
let _e599 = phi_4372_;
phi_4373_ = _e599;
}
let _e601 = phi_4373_;
phi_4374_ = _e601;
} else {
if _e452 {
phi_4371_ = -1.02f;
} else {
if (_e418 == 1i) {
phi_4370_ = 1.1f;
} else {
phi_4370_ = select(0.05f, -0.35f, _e446);
}
let _e605 = phi_4370_;
phi_4371_ = _e605;
}
let _e607 = phi_4371_;
phi_4374_ = _e607;
}
let _e609 = phi_4374_;
param_73 = _e421;
let _e610 = hash11_f((&param_73));
let _e613 = mix(_e593, (0.46f + (0.07f * _e610)), _e532);
let _e615 = at_1;
at_1 = mix(_e615, (vec2<f32>(0.04f, -0.47f) + ((vec2<f32>(-(sin(_e609)), cos(_e609)) * _e613) * 0.92f)), vec2(_e532));
let _e629 = (_e589 * (1f - (0.6f * _e532)));
let _e634 = v_2.taper;
v_2.taper = mix(_e634, 0.06f, _e532);
let _e636 = v_2.wide;
let _e637 = lv[_e418];
v_2.wide = mix(_e636, (0.36f + (0.12f * _e637)), _e532);
phi_4448_ = ((((_e629 * _e613) * _e613) * 0.85f) * _e532);
phi_4412_ = _e629;
phi_4410_ = (_e514 * (1f - _e532));
phi_4408_ = _e613;
phi_4406_ = mix(_e591, _e609, _e532);
}
let _e642 = phi_4448_;
let _e644 = phi_4412_;
let _e646 = phi_4410_;
let _e648 = phi_4408_;
let _e650 = phi_4406_;
phi_4440_ = _e650;
phi_4433_ = _e644;
phi_4430_ = _e646;
phi_4427_ = _e648;
if (_e534 > 0f) {
if (_e419 < 4f) {
phi_4404_ = _e419;
} else {
phi_4404_ = (_e419 + -3.5f);
}
let _e656 = phi_4404_;
let _e668 = at_1;
at_1 = mix(_e668, vec2<f32>((0.3f * sin((_e421 * 2.1f))), (0.33f - (0.2f * _e656))), vec2(_e534));
let _e682 = v_2.taper;
v_2.taper = mix(_e682, 0.75f, _e534);
let _e684 = v_2.wide;
v_2.wide = mix(_e684, 0.3f, _e534);
let _e689 = v_2.deep;
v_2.deep = (_e689 * (1f - (0.45f * _e534)));
let _e694 = v_2.twist;
v_2.twist = (_e694 * (1f - (0.6f * _e534)));
phi_4440_ = mix(_e650, (select(-1.5708f, 1.5708f, ((_e419 - (floor((_e419 / 2f)) * 2f)) < 0.5f)) + (0.08f * sin(_e421))), _e534);
phi_4433_ = (_e644 * (1f - (0.8f * _e534)));
phi_4430_ = (_e646 * (1f - _e534));
phi_4427_ = mix(_e648, 0.95f, _e534);
}
let _e697 = phi_4440_;
let _e699 = phi_4433_;
let _e701 = phi_4430_;
let _e703 = phi_4427_;
let _e709 = v_2.wide;
v_2.wide = (_e709 * ((1f + (0.9f * _e538)) * (1f - (0.72f * _e540))));
let _e717 = v_2.deep;
v_2.deep = (_e717 * ((1f + (0.5f * _e538)) * (1f - (0.62f * _e540))));
let _e719 = v_2.taper;
v_2.taper = mix(_e719, 0.55f, (0.8f * _e538));
phi_4482_ = _e512;
phi_4456_ = _e703;
if (_e540 > 0f) {
phi_4482_ = (_e512 * (1f - (0.5f * _e540)));
phi_4456_ = (_e703 * (1f + (0.2f * _e540)));
}
let _e730 = phi_4482_;
let _e732 = phi_4456_;
let _e735 = given.uOwn[5i];
if (_e735 > 0f) {
let _e740 = v_2.twist;
v_2.twist = (_e740 * (1f + (3f * _e735)));
let _e742 = (0.35f * _e735);
let _e744 = v_2.deep;
v_2.deep = (_e744 * (1f + _e742));
let _e748 = v_2.waves;
v_2.waves = (_e748 * (1f - _e742));
}
phi_4442_ = _e699;
phi_4435_ = _e701;
if (_e735 < 0f) {
let _e751 = (1f + _e735);
let _e753 = v_2.twist;
v_2.twist = (_e753 * _e751);
let _e761 = v_2.turn;
v_2.turn = mix((1.35f + (0.12f * sin((_e429 + _e421)))), _e761, _e751);
let _e765 = v_2.deep;
v_2.deep = (_e765 * (0.35f + (0.65f * _e751)));
phi_4442_ = (_e699 * _e751);
phi_4435_ = (_e701 * _e751);
}
let _e768 = phi_4442_;
let _e770 = phi_4435_;
phi_4529_ = _e587;
phi_4484_ = _e568;
phi_4479_ = _e730;
phi_4453_ = _e732;
phi_4443_ = _e642;
phi_4441_ = _e768;
phi_4436_ = _e697;
phi_4434_ = _e770;
}
let _e772 = phi_4529_;
let _e774 = phi_4484_;
let _e776 = phi_4479_;
let _e778 = phi_4453_;
let _e780 = phi_4443_;
let _e782 = phi_4441_;
let _e784 = phi_4436_;
let _e786 = phi_4434_;
let _e789 = given.uOwn[1i];
let _e790 = abs(_e789);
let _e802 = at_1;
let _e803 = (_e802 + (vec2<f32>(sin(((_e429 * 0.8f) + _e421)), cos(((_e429 * 0.63f) + _e421))) * (0.07f * (1f - (0.75f * _e790)))));
at_1 = _e803;
let _e804 = (*p_7);
let _e805 = (_e804 - _e803);
q_3 = _e805;
let _e806 = dot(_e805, _e805);
param_74 = (((_e786 * exp((_e806 * -5f))) + _e784) + ((0.2f * (1f - (0.6f * _e790))) * sin((_e429 * 0.5f))));
let _e819 = rot_f((&param_74));
let _e820 = q_3;
q_3 = (_e819 * _e820);
let _e823 = q_3[1u];
let _e825 = q_3[1u];
let _e827 = q_3[1u];
let _e834 = q_3[0u];
q_3[0u] = (_e834 - (((_e782 * _e823) * _e825) + (0.05f * sin(((_e827 * 5f) + _e429)))));
if _e374 {
let _e843 = q_3[0u];
q_3[0u] = (_e843 + (_e780 + ((0.05f * max(_e789, 0f)) * sin((_e429 - (4.6f * _e778))))));
}
let _e846 = q_3[1u];
q_3[1u] = (_e846 * (0.6f / _e778));
let _e848 = q_3[1u];
let _e850 = q_3[1u];
let _e852 = q_3[1u];
let _e854 = q_3[1u];
let _e857 = q_3[1u];
let _e861 = max(((exp(((((-6.5f * _e848) * _e850) * _e852) * _e854)) * smoothstep(-1f, -0.1f, _e857)) - 0.015f), 0f);
let _e865 = (_e861 * ((_e861 / (_e861 + 0.06f)) * 1.05f));
if (_e865 <= 0f) {
phi_4561_ = _e404;
continue;
}
let _e867 = q_3;
param_75 = _e867;
let _e868 = v_2;
param_76 = _e868;
let _e869 = slVeil_f((&param_75), (&param_76));
s_5 = _e869;
let _e872 = given.uKind[_e418];
param_77 = _e872;
let _e873 = slInk_f((&param_77));
param_78 = _e869;
param_79 = _e873;
param_80 = _e510;
let _e874 = slLight_f((&param_78), (&param_79), (&param_80));
let _e878 = given.uEnergy;
let _e883 = (_e874 * (_e776 + ((select(0.085f, 0.12f, _e443) * _e774) * (0.8f + (0.45f * _e878)))));
phi_4499_ = _e883;
if _e443 {
let _e884 = q_3[1u];
let _e888 = s_5[2u];
let _e890 = s_5[0u];
param_81 = vec2<f32>((0.5f + (0.62f * _e884)), (_e888 / max(_e890, 0.001f)));
let _e894 = piece_f((&param_81));
param_82 = _e894.xyz;
let _e896 = slInk_f((&param_82));
let _e897 = s_5[0u];
phi_4499_ = (_e883 + ((_e896 * _e897) * 0.06f));
}
let _e902 = phi_4499_;
phi_4500_ = _e902;
if _e452 {
let _e905 = given.uKind[4i];
param_83 = _e905;
let _e906 = slInk_f((&param_83));
param_84 = _e869;
let _e908 = q_3[1u];
param_85 = _e908;
let _e909 = slGlint_f((&param_84), (&param_85));
phi_4500_ = (_e902 + ((_e906 + vec3<f32>(0.4f, 0.4f, 0.4f)) * _e909));
}
let _e913 = phi_4500_;
if _e374 {
param_86 = _e404;
param_87 = _e913;
param_88 = _e869;
param_89 = _e872;
param_90 = _e774;
param_91 = _e865;
let _e914 = q_3[1u];
param_92 = _e914;
let _e915 = slLay_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
phi_4561_ = mix(_e404, _e915, vec3(_e772));
continue;
}
phi_4561_ = (_e404 + (_e913 * _e865));
continue;
} else {
break;
}
continuing {
let _e921 = phi_4561_;
phi_4329_ = _e921;
phi_4326_ = (_e406 + 1i);
}
}
let _e925 = given.uOwn[7i];
let _e1005 = local_16;
phi_4340_ = _e1005;
if (_e925 < 0f) {
let _e928 = local_15;
param_93 = _e928;
param_94 = _e382;
param_95 = _e328;
let _e929 = slGrains_f((&param_93), (&param_94), (&param_95));
phi_4340_ = _e929;
}
let _e931 = phi_4340_;
param_96 = _e931;
let _e932 = screenOf_f((&param_96));
return _e932;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var phi_4657_: vec3<f32>;
var phi_3537_: bool;
var phi_4658_: vec3<f32>;
var phi_4661_: vec3<f32>;
var phi_3570_: bool;
var phi_4654_: vec3<f32>;
var phi_4655_: vec3<f32>;
var phi_4656_: vec3<f32>;
var phi_4653_: vec3<f32>;
let _e302 = given.uTime;
slT = (_e302 * 0.2f);
let _e305 = given.uTravel;
slGo = ((_e305 * 0.06f) + (_e302 * 0.02f));
let _e311 = given.uOwn[1i];
let _e315 = given.uOwn[2i];
let _e320 = given.uOwn[3i];
let _e325 = given.uOwn[4i];
let _e330 = given.uOwn[5i];
let _e335 = given.uOwn[7i];
slDyed = min(1f, (((((abs(_e311) + abs(_e315)) + abs(_e320)) + abs(_e325)) + abs(_e330)) + abs(_e335)));
let _e341 = given.uKind[4i];
let _e345 = slDyed;
slSilver = mix(vec3<f32>(0.72f, 0.81f, 0.95f), (vec3<f32>(0.12f, 0.12f, 0.12f) + ((_e341 * 0.95f) * _e341)), vec3((_e345 * 0.85f)));
slThread = max(-(_e320), 0f);
let _e353 = given.uOwn[6i];
if (_e353 > 0f) {
let _e356 = (*p_8)[0u];
let _e359 = (*p_8)[1u];
let _e360 = vec2<f32>(abs(_e356), _e359);
let _e362 = given.uVar;
let _e363 = (_e362 < 0.5f);
if _e363 {
param_97 = _e360;
let _e364 = slUnfolding_f((&param_97));
phi_4657_ = _e364;
} else {
param_98 = _e360;
let _e365 = slTurning_f((&param_98));
phi_4657_ = _e365;
}
let _e367 = phi_4657_;
let _e368 = (_e353 < 1f);
phi_3537_ = _e368;
if _e368 {
let _e369 = (*p_8)[0u];
phi_3537_ = (_e369 < 0f);
}
let _e372 = phi_3537_;
phi_4661_ = _e367;
if _e372 {
if _e363 {
let _e373 = (*p_8);
param_99 = _e373;
let _e374 = slUnfolding_f((&param_99));
phi_4658_ = _e374;
} else {
let _e375 = (*p_8);
param_100 = _e375;
let _e376 = slTurning_f((&param_100));
phi_4658_ = _e376;
}
let _e378 = phi_4658_;
phi_4661_ = mix(_e378, _e367, vec3(_e353));
}
let _e382 = phi_4661_;
return _e382;
}
let _e383 = (_e353 < 0f);
phi_3570_ = _e383;
if _e383 {
let _e385 = (*p_8)[1u];
phi_3570_ = (_e385 < -0.22f);
}
let _e388 = phi_3570_;
if _e388 {
let _e390 = (*p_8)[1u];
let _e391 = (-0.22f - _e390);
let _e392 = (1f + _e353);
let _e394 = (*p_8)[0u];
let _e402 = (*p_8)[0u];
param_101 = vec2<f32>((_e402 * 5f), (_e391 * 30f));
let _e406 = noise_f((&param_101));
let _e416 = vec2<f32>((_e394 + (((0.002f + (0.05f * _e391)) * sin(((((_e391 * 60f) / (0.030000001f - _e390)) + (_e302 * 0.6f)) + (2f * _e406)))) * smoothstep(0f, 0.05f, _e391))), (-0.22f + (_e391 * 1.25f)));
let _e418 = given.uVar;
let _e419 = (_e418 < 0.5f);
if _e419 {
param_102 = _e416;
let _e420 = slUnfolding_f((&param_102));
phi_4654_ = _e420;
} else {
param_103 = _e416;
let _e421 = slTurning_f((&param_103));
phi_4654_ = _e421;
}
let _e423 = phi_4654_;
let _e431 = ((_e423 * (0.78f - (0.5f * _e391))) * (1f - (0.18f * (1f - smoothstep(0f, 0.012f, _e391)))));
phi_4656_ = _e431;
if (_e392 > 0f) {
if _e419 {
let _e433 = (*p_8);
param_104 = _e433;
let _e434 = slUnfolding_f((&param_104));
phi_4655_ = _e434;
} else {
let _e435 = (*p_8);
param_105 = _e435;
let _e436 = slTurning_f((&param_105));
phi_4655_ = _e436;
}
let _e438 = phi_4655_;
phi_4656_ = mix(_e431, _e438, vec3(_e392));
}
let _e442 = phi_4656_;
return _e442;
}
let _e444 = given.uVar;
if (_e444 < 0.5f) {
let _e446 = (*p_8);
param_106 = _e446;
let _e447 = slUnfolding_f((&param_106));
phi_4653_ = _e447;
} else {
let _e448 = (*p_8);
param_107 = _e448;
let _e449 = slTurning_f((&param_107));
phi_4653_ = _e449;
}
let _e451 = phi_4653_;
return _e451;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_108: f32;
var phi_4662_: f32;
let _e293 = given.uStand[0u];
param_108 = _e293;
let _e294 = rot_f((&param_108));
let _e295 = (*p_9);
(*p_9) = (_e294 * _e295);
let _e299 = given.uBend[0u];
if (_e299 > 1.5f) {
let _e301 = (6.2831855f / _e299);
let _e302 = (*p_9);
let _e303 = length(_e302);
if (_e303 > 0.00001f) {
let _e306 = (*p_9)[1u];
let _e308 = (*p_9)[0u];
phi_4662_ = atan2(_e306, _e308);
} else {
phi_4662_ = 0f;
}
let _e311 = phi_4662_;
let _e318 = abs(((_e311 - (floor((_e311 / _e301)) * _e301)) - (3.1415927f / _e299)));
(*p_9) = (vec2<f32>(cos(_e318), sin(_e318)) * _e303);
}
let _e325 = given.uBend[1u];
let _e327 = (*p_9);
let _e328 = (*p_9);
let _e333 = (*p_9);
(*p_9) = (_e333 * max(0.2f, (1f + ((0.55f * _e325) * dot(_e327, _e328)))));
let _e337 = given.uBend[2u];
let _e340 = (*p_9)[1u];
let _e343 = given.uTime;
let _e347 = (*p_9)[1u];
let _e355 = (*p_9)[0u];
let _e360 = (*p_9)[0u];
let _e369 = (*p_9);
(*p_9) = (_e369 + (vec2<f32>((sin(((_e340 * 9f) + (_e343 * 0.53f))) + (0.6f * sin(((_e347 * 21f) - (_e343 * 0.71f))))), (sin(((_e355 * 8f) - (_e343 * 0.47f))) + (0.6f * sin(((_e360 * 19f) + (_e343 * 0.67f)))))) * (0.02f * _e337)));
let _e371 = (*p_9);
let _e374 = given.uStand[3u];
let _e378 = given.uStand;
return ((_e371 / vec2(_e374)) + _e378.yz);
}
fn main_1() {
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var phi_4274_: vec2<f32>;
var phi_4275_: vec3<f32>;
let _e298 = gl_FragCoord_1[0u];
let _e301 = given.uRes[1u];
let _e303 = gl_FragCoord_1[1u];
let _e305 = gl_FragCoord_1;
let _e310 = vec4<f32>(_e298, (_e301 - _e303), _e305.z, _e305.w).xy;
let _e312 = given.uRes;
let _e316 = ((_e310 - (_e312 * 0.5f)) / vec2(_e301));
let _e318 = given.uSize;
let _e321 = (_e316 / vec2((0.5f + _e318)));
let _e323 = given.uWorld;
let _e324 = (_e323 > 0.5f);
phi_4274_ = _e321;
if _e324 {
param_109 = _e321;
let _e325 = worldStand_f((&param_109));
phi_4274_ = _e325;
}
let _e327 = phi_4274_;
param_110 = _e327;
let _e328 = render_f((&param_110));
let _e329 = max(_e328, vec3<f32>(0f, 0f, 0f));
phi_4275_ = _e329;
if _e324 {
param_111 = _e329;
param_112 = _e316;
let _e330 = worldColour_f((&param_111), (&param_112));
phi_4275_ = _e330;
}
let _e332 = phi_4275_;
param_113 = _e332;
let _e334 = given.uHue;
param_114 = _e334;
let _e335 = hueShift_f((&param_113), (&param_114));
param_115 = _e335;
let _e336 = grade_f((&param_115));
let _e338 = given.uTime;
param_116 = (_e310 + vec2((fract(_e338) * 91.7f)));
let _e343 = hash21_f((&param_116));
let _e348 = clamp((_e336 + vec3(((_e343 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e348.x, _e348.y, _e348.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
