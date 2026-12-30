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
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e313 = (*p);
(*p) = fract((_e313 * vec2<f32>(105.354f, 406.228f)));
let _e316 = (*p);
let _e317 = (*p);
let _e320 = (*p);
(*p) = (_e320 + vec2(dot(_e316, (_e317 + vec2<f32>(47.04f, 47.04f)))));
let _e324 = (*p)[0u];
let _e326 = (*p)[1u];
return fract((_e324 * _e326));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e313 = (*c);
let _e321 = (*c)[2u];
let _e325 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e313.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e325)) * _e321);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e315 = (*c_1);
let _e320 = (*c_1);
let _e326 = (*c_1)[2u];
let _e328 = (*c_1)[1u];
let _e331 = mix(vec4<f32>(_e315.z, _e315.y, -1f, 0.6666667f), vec4<f32>(_e320.y, _e320.z, 0f, -0.33333334f), vec4(step(_e326, _e328)));
q = _e331;
let _e334 = (*c_1)[0u];
let _e339 = (*c_1)[0u];
let _e344 = q[0u];
let _e345 = (*c_1)[0u];
r = mix(vec4<f32>(_e331.x, _e331.y, _e331.w, _e334), vec4<f32>(_e339, _e331.y, _e331.z, _e331.x), vec4(step(_e344, _e345)));
let _e350 = r[0u];
let _e352 = r[3u];
let _e354 = r[1u];
let _e356 = (_e350 - min(_e352, _e354));
let _e358 = r[2u];
let _e359 = r[3u];
let _e360 = r[1u];
let _e367 = r[0u];
let _e370 = r[0u];
return vec3<f32>(abs((_e358 + ((_e359 - _e360) / ((6f * _e356) + 0.000001f)))), (_e356 / (_e367 + 0.000001f)), _e370);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3081_: bool;
let _e317 = given.uCalm;
let _e318 = (_e317 <= 0f);
phi_3081_ = _e318;
if _e318 {
let _e320 = given.uPull;
phi_3081_ = (_e320 <= 0f);
}
let _e323 = phi_3081_;
if _e323 {
let _e324 = (*c_2);
return _e324;
}
let _e325 = (*c_2);
param = _e325;
let _e326 = gradeToHsv_f((&param));
h = _e326;
let _e328 = given.uArcMid;
let _e330 = given.uArcWide;
let _e332 = h[0u];
let _e340 = h[1u];
let _e343 = h[2u];
param_1 = vec3<f32>(fract((_e328 + (_e330 * sin((6.2831855f * (_e332 - 0.32f)))))), (_e340 * 0.9f), _e343);
let _e345 = gradeToRgb_f((&param_1));
let _e346 = (*c_2);
let _e348 = given.uPull;
(*c_2) = mix(_e346, _e345, vec3(_e348));
let _e351 = (*c_2);
let _e353 = (*c_2);
(*c_2) = mix(_e353, vec3(dot(_e351, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e317));
let _e357 = min(_e317, 0.5f);
let _e358 = (*c_2);
return ((_e358 * (1f - (0.2f * _e357))) + vec3((0.024f * _e357)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e314 = (*turn);
let _e315 = (_e314 * 6.2831855f);
let _e316 = cos(_e315);
let _e317 = (*c_3);
let _e319 = (*c_3);
let _e324 = (*c_3);
return (((_e317 * _e316) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e319) * sin(_e315))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e324)) * (1f - _e316)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e313 = (*c_4);
return dot(_e313, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_3507_: f32;
var phi_3508_: vec3<f32>;
var phi_3509_: f32;
let _e317 = (*c_5);
let _e321 = given.uTouch[0u];
(*c_5) = (min(_e317, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e321)));
let _e325 = (*c_5);
let _e328 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e325, vec3((1f + (select(1.1f, 0.7f, (_e328 < 0f)) * _e328)))), vec3<f32>(0f, 0f, 0f));
let _e336 = (*c_5);
param_2 = _e336;
let _e337 = worldLight_f((&param_2));
let _e340 = given.uTouch[3u];
phi_3507_ = _e337;
if (_e340 > 0f) {
let _e342 = (*c_5);
(*c_5) = max((_e342 + vec3((_e340 * (1f - (2f * min(_e337, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e350 = (*c_5);
param_3 = _e350;
let _e351 = worldLight_f((&param_3));
phi_3507_ = _e351;
}
let _e353 = phi_3507_;
let _e355 = given.uToned;
if (_e355 > 0f) {
let _e357 = clamp(_e353, 0f, 1f);
if (_e357 < 0.5f) {
let _e361 = given.uTones[0i];
let _e364 = given.uTones[1i];
phi_3508_ = mix(_e361, _e364, vec3(smoothstep(0f, 0.5f, _e357)));
} else {
let _e370 = given.uTones[1i];
let _e373 = given.uTones[2i];
phi_3508_ = mix(_e370, _e373, vec3(smoothstep(0.5f, 1f, _e357)));
}
let _e378 = phi_3508_;
let _e379 = (*c_5);
(*c_5) = mix(_e379, _e378, vec3(_e355));
}
let _e382 = (*c_5);
param_4 = _e382;
let _e383 = worldLight_f((&param_4));
let _e385 = (*c_5);
let _e388 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e383), _e385, vec3((1f + (select(1.2f, 1f, (_e388 < 0f)) * _e388)))), vec3<f32>(0f, 0f, 0f));
let _e398 = given.uMist[3u];
if (_e398 > 0f) {
let _e401 = (*p_1)[1u];
let _e403 = clamp((0.5f + _e401), 0f, 1f);
let _e405 = given.uMistFrom;
if (_e405 < 0f) {
phi_3509_ = mix(1f, (1f - _e403), -(_e405));
} else {
phi_3509_ = mix(1f, _e403, _e405);
}
let _e412 = phi_3509_;
let _e413 = (*c_5);
let _e415 = given.uMist;
(*c_5) = mix(_e413, _e415.xyz, vec3(clamp((_e398 * mix(1f, (1.4f * _e412), abs(_e405))), 0f, 1f)));
}
let _e424 = (*c_5);
let _e426 = given.uEdge;
let _e427 = (*p_1);
return (_e424 * (1f - (_e426 * smoothstep(0.3f, 1.05f, length((_e427 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ssSq_f(x: ptr<function, f32>) -> f32 {
let _e313 = (*x);
let _e314 = (*x);
return (_e313 * _e314);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e318 = (*p_2);
let _e319 = floor(_e318);
let _e320 = (*p_2);
let _e321 = fract(_e320);
f = ((_e321 * _e321) * (vec2<f32>(3f, 3f) - (_e321 * 2f)));
param_5 = _e319;
let _e326 = hash21_f((&param_5));
param_6 = (_e319 + vec2<f32>(1f, 0f));
let _e328 = hash21_f((&param_6));
let _e330 = f[0u];
param_7 = (_e319 + vec2<f32>(0f, 1f));
let _e333 = hash21_f((&param_7));
param_8 = (_e319 + vec2<f32>(1f, 1f));
let _e335 = hash21_f((&param_8));
let _e336 = f[0u];
let _e339 = f[1u];
return mix(mix(_e326, _e328, _e330), mix(_e333, _e335, _e336), _e339);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e313 = (*x_1);
let _e315 = (clamp(_e313, 0f, 1f) * 15f);
let _e317 = i32(floor(_e315));
let _e320 = given.uBands[_e317];
let _e325 = given.uBands[min((_e317 + 1i), 15i)];
return mix(_e320, _e325, fract(_e315));
}
fn ssCue_f(s: ptr<function, f32>) -> f32 {
let _e313 = (*s);
let _e315 = given.uCue;
let _e318 = (_e313 - mix(-0.3f, 0.75f, (1f - _e315)));
return (_e315 * exp(((_e318 * -4.166667f) * (_e318 * 4.166667f))));
}
fn ssAsp_f() -> f32 {
let _e314 = given.uRes[0u];
let _e318 = given.uRes[1u];
return ((0.5f * _e314) / _e318);
}
fn ssHit_f(s_1: ptr<function, f32>) -> f32 {
let _e313 = (*s_1);
let _e315 = given.uHits;
let _e318 = ssAsp_f();
let _e320 = (_e313 - (mix(-0.62f, 1.15f, (1f - _e315)) * _e318));
return (_e315 * exp(((_e320 * -18.181818f) * (_e320 * 18.181818f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_271_: bool;
var phi_278_: bool;
var phi_285_: bool;
let _e314 = (*uv)[0u];
let _e315 = (_e314 < 0f);
phi_271_ = _e315;
if !(_e315) {
let _e317 = (*uv)[0u];
phi_271_ = (_e317 > 1f);
}
let _e320 = phi_271_;
phi_278_ = _e320;
if !(_e320) {
let _e323 = (*uv)[1u];
phi_278_ = (_e323 < 0f);
}
let _e326 = phi_278_;
phi_285_ = _e326;
if !(_e326) {
let _e329 = (*uv)[1u];
phi_285_ = (_e329 > 1f);
}
let _e332 = phi_285_;
if _e332 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e333 = (*uv);
let _e334 = textureSample(uMapT, uMapS, _e333);
return _e334;
}
fn ssSeen_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e315 = given.uOwn[7i];
if (_e315 <= 0f) {
let _e317 = (*p_3);
return _e317;
}
let _e319 = (*p_3)[1u];
let _e321 = max((_e319 + 0.5f), -0.3f);
let _e322 = (_e315 * 1.3157895f);
let _e325 = (_e321 / (1f + (_e322 * _e321)));
let _e327 = (*p_3)[0u];
return vec2<f32>((_e327 * (1f - (_e322 * _e325))), (_e325 - 0.5f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e313 = (*n);
return fract((sin((_e313 * 127.1f)) * 43758.547f));
}
fn ssHills_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
let _e314 = (*p_4);
let _e316 = (*p_4)[1u];
let _e319 = given.uTime;
let _e325 = (*p_4)[0u];
q_1 = (_e314 + vec2<f32>((0.11f * sin(((_e316 * 3.1f) + (_e319 * 0.041f)))), (0.12f * sin((((_e325 * 2.7f) - (_e319 * 0.036f)) + 1f)))));
let _e335 = q_1[0u];
let _e344 = q_1[1u];
let _e349 = q_1[0u];
let _e351 = q_1[1u];
let _e361 = q_1[0u];
let _e363 = q_1[1u];
return ((0.24f * ((sin((((2.9f * _e335) + 1.1f) + (0.6f * sin((_e319 * 0.029f))))) * cos(((3.4f * _e344) - 0.5f))) + (0.62f * sin(((((4.7f * _e349) - (3.3f * _e351)) + (_e319 * 0.033f)) + 2f))))) + (0.1f * sin(((((2.1f * _e361) + (5.2f * _e363)) + 4f) - (_e319 * 0.027f)))));
}
fn ssSwell_f() -> f32 {
let _e313 = given.uCue;
return ((4f * _e313) * (1f - _e313));
}
fn ssFolds_f(p_5: ptr<function, vec2<f32>>) -> f32 {
let _e314 = given.uTime;
let _e316 = given.uLow;
let _e320 = given.uDrone;
let _e324 = given.uSpace;
let _e327 = (*p_5)[0u];
let _e329 = (*p_5)[1u];
let _e332 = (*p_5)[1u];
let _e334 = (*p_5)[1u];
let _e338 = (*p_5)[1u];
let _e347 = (((mix(7.4f, 6.4f, _e324) * ((_e327 + (0.42f * _e329)) + ((0.2f * _e332) * _e334))) + (0.45f * sin((((_e338 * 2.4f) - (_e314 * 0.05f)) + 1f)))) - (_e314 * 0.075f));
let _e352 = (*p_5)[0u];
let _e354 = (*p_5)[1u];
let _e363 = (*p_5)[0u];
let _e365 = (*p_5)[1u];
let _e376 = ssSwell_f();
return (((0.62f + (0.3f * _e316)) + (0.08f * _e320)) * ((((0.018f + (0.066f * (0.5f + (0.5f * sin(((((2.1f * _e352) - (1.5f * _e354)) + (_e314 * 0.052f)) + 0.4f)))))) * sin((_e347 - (0.38f * sin(_e347))))) + (0.022f * sin((((2.7f * _e363) - (2.4f * _e365)) + (_e314 * 0.06f))))) + ((0.012f * _e376) * sin((_e347 * 0.5f)))));
}
fn ssWaves_f(p_6: ptr<function, vec2<f32>>) -> f32 {
let _e314 = given.uTime;
let _e316 = given.uLow;
let _e320 = given.uDrone;
let _e324 = (*p_6)[0u];
let _e325 = (*p_6)[0u];
let _e327 = (*p_6)[0u];
let _e331 = given.uSpace;
let _e334 = (*p_6)[0u];
let _e337 = (*p_6)[1u];
let _e346 = (*p_6)[1u];
let _e349 = (*p_6)[1u];
let _e351 = (*p_6)[0u];
let _e360 = ((((6.4f * ((_e324 + ((0.26f * _e325) * _e327)) * mix(1.08f, 0.92f, _e331))) - (4.8f * _e346)) + (0.5f * sin((((_e349 * 2.6f) + (1.2f * _e351)) + (_e314 * 0.06f))))) + (_e314 * 0.095f));
let _e365 = (*p_6)[0u];
let _e367 = (*p_6)[1u];
let _e378 = ssSwell_f();
let _e380 = (*p_6)[1u];
let _e382 = (*p_6)[0u];
return (((0.55f + (0.35f * _e316)) + (0.12f * _e320)) * ((((0.016f + (0.084f * smoothstep(-0.7f, 0.4f, (((0.8f * _e334) - (0.75f * _e337)) + (0.12f * sin((_e314 * 0.047f))))))) * sin((_e360 + (0.32f * sin(_e360))))) + (0.026f * sin((((2.3f * _e365) + (3.1f * _e367)) - (_e314 * 0.071f))))) + ((0.014f * _e378) * sin(((5f * _e380) + (2f * _e382))))));
}
fn ssHeight_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var phi_3254_: f32;
var phi_3257_: f32;
var phi_3255_: f32;
var phi_3260_: f32;
var phi_3258_: f32;
var phi_3261_: f32;
var phi_3262_: f32;
let _e317 = given.uVar;
let _e318 = (_e317 < 0.5f);
if _e318 {
let _e319 = (*p_7);
param_9 = _e319;
let _e320 = ssWaves_f((&param_9));
phi_3254_ = _e320;
} else {
let _e321 = (*p_7);
param_10 = _e321;
let _e322 = ssFolds_f((&param_10));
phi_3254_ = _e322;
}
let _e324 = phi_3254_;
let _e327 = given.uOwn[2i];
phi_3257_ = _e324;
if (_e327 < 0f) {
phi_3257_ = (_e324 * (1f + (0.94f * _e327)));
}
let _e333 = phi_3257_;
phi_3260_ = _e333;
if (_e327 > 0f) {
let _e335 = (*p_7);
param_11 = _e335;
let _e336 = ssHills_f((&param_11));
let _e338 = given.uLow;
if _e318 {
let _e343 = (*p_7)[1u];
phi_3255_ = _e343;
} else {
let _e345 = (*p_7)[0u];
phi_3255_ = _e345;
}
let _e347 = phi_3255_;
phi_3260_ = (_e333 + (_e327 * ((_e336 * (0.85f + (0.3f * _e338))) - (0.82f * _e347))));
}
let _e353 = phi_3260_;
let _e356 = given.uOwn[7i];
phi_3261_ = _e353;
if (_e356 < 0f) {
if _e318 {
let _e359 = (*p_7)[0u];
let _e361 = (*p_7)[1u];
phi_3258_ = (_e359 + (0.25f * _e361));
} else {
let _e365 = (*p_7)[1u];
let _e367 = (*p_7)[0u];
phi_3258_ = (_e365 + (0.15f * _e367));
}
let _e371 = phi_3258_;
phi_3261_ = mix(_e353, ((0.45f * _e353) + (0.052f * asin((0.985f * sin((_e371 * 15f)))))), -(_e356));
}
let _e382 = phi_3261_;
phi_3262_ = _e382;
if (_e356 > 0f) {
let _e386 = (*p_7);
phi_3262_ = (_e382 * exp(((_e356 * -0.22f) * max((length(_e386) - 0.8f), 0f))));
}
let _e394 = phi_3262_;
return _e394;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye: vec2<f32>;
var param_12: vec2<f32>;
var g: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var ac: vec2<f32>;
var gF: vec2<f32>;
var gA: vec2<f32>;
var G: vec2<f32>;
var m: vec4<f32>;
var param_15: f32;
var at: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var u: vec2<f32>;
var param_26: f32;
var phi_3478_: f32;
var phi_3263_: f32;
var phi_3264_: vec2<f32>;
var phi_1004_: bool;
var phi_1011_: bool;
var phi_3272_: f32;
var phi_3327_: f32;
var phi_3312_: f32;
var phi_3268_: f32;
var phi_3269_: vec2<f32>;
var phi_3275_: f32;
var phi_3277_: f32;
var phi_1298_: bool;
var phi_3491_: vec2<f32>;
var phi_3299_: f32;
var phi_3280_: i32;
var phi_3488_: vec2<f32>;
var phi_3281_: f32;
var phi_3282_: f32;
var phi_3283_: f32;
var phi_3284_: f32;
var phi_3285_: f32;
var phi_3332_: f32;
var phi_3401_: f32;
var phi_3350_: f32;
var phi_3343_: f32;
var phi_3341_: f32;
var phi_3344_: f32;
var phi_3347_: f32;
var phi_3351_: vec3<f32>;
var phi_3355_: vec3<f32>;
var phi_3353_: vec3<f32>;
var phi_3357_: vec3<f32>;
var phi_3358_: f32;
var phi_3359_: vec3<f32>;
var phi_3380_: vec3<f32>;
var phi_3369_: f32;
var phi_3435_: f32;
var phi_3391_: vec3<f32>;
var phi_3390_: vec3<f32>;
var phi_3428_: vec3<f32>;
var phi_3426_: vec3<f32>;
var phi_3427_: vec3<f32>;
var phi_3425_: vec3<f32>;
var phi_3446_: vec3<f32>;
var phi_3447_: vec3<f32>;
var phi_3487_: vec3<f32>;
let _e338 = given.uVar;
let _e339 = (_e338 > 0.5f);
let _e340 = (*p_8);
eye = _e340;
let _e343 = given.uOwn[7i];
let _e344 = (_e343 > 0f);
phi_3478_ = 1f;
if _e344 {
let _e346 = (*p_8)[1u];
let _e350 = (1f - ((_e343 * (_e346 + 0.5f)) * 1.3157895f));
let _e351 = max(_e350, 0.012f);
let _e353 = (*p_8)[0u];
let _e355 = (*p_8)[1u];
(*p_8) = vec2<f32>((_e353 / _e351), (((_e355 + 0.5f) / _e351) - 0.5f));
phi_3478_ = _e350;
}
let _e361 = phi_3478_;
let _e362 = (*p_8);
param_12 = _e362;
let _e363 = ssHeight_f((&param_12));
let _e364 = (*p_8);
param_13 = (_e364 + vec2<f32>(0.002f, 0f));
let _e366 = ssHeight_f((&param_13));
let _e368 = (*p_8);
param_14 = (_e368 + vec2<f32>(0f, 0.002f));
let _e370 = ssHeight_f((&param_14));
let _e372 = vec2<f32>((_e366 - _e363), (_e370 - _e363));
let _e373 = (_e372 * vec2<f32>(499.99997f, 499.99997f));
g = _e373;
let _e375 = ((_e372 * vec2<f32>(-499.99997f, -499.99997f)) * 1.3f);
let _e380 = vec3(_e339);
let _e384 = smoothstep(0f, 1f, dot(normalize(vec3<f32>(_e375.x, _e375.y, 1f)), normalize(select(vec3<f32>(-0.5f, 0.62f, 0.75f), vec3<f32>(0.8f, 0.3f, 0.72f), _e380))));
if _e339 {
let _e386 = given.uTone;
phi_3263_ = mix(19f, 27f, _e386);
} else {
let _e389 = given.uTone;
phi_3263_ = mix(18f, 26f, _e389);
}
let _e392 = phi_3263_;
if _e339 {
let _e393 = (*p_8);
phi_3264_ = _e393;
} else {
let _e394 = (*p_8);
phi_3264_ = _e394.yx;
}
let _e397 = phi_3264_;
ac = _e397;
let _e400 = given.uOwn[1i];
let _e401 = (_e400 != 0f);
phi_1004_ = _e401;
if !(_e401) {
let _e405 = given.uOwn[2i];
phi_1004_ = (_e405 != 0f);
}
let _e408 = phi_1004_;
phi_1011_ = _e408;
if !(_e408) {
phi_1011_ = (_e343 != 0f);
}
let _e412 = phi_1011_;
let _e413 = vec2(_e339);
let _e414 = select(vec2<f32>(0f, 1f), vec2<f32>(1f, 0f), _e413);
gF = _e414;
gA = _e414.yx;
let _e418 = given.uOwn[0i];
phi_3272_ = _e392;
if (_e418 != 0f) {
phi_3272_ = (_e392 * exp2((_e418 * select(1.8f, 1f, (_e418 > 0f)))));
}
let _e426 = phi_3272_;
let _e427 = (_e400 > 0f);
phi_3327_ = 0f;
phi_3312_ = 0f;
if _e427 {
let _e431 = (1.1f * ((1f / max(_e400, 0.0001f)) - 1f));
let _e432 = (*p_8);
let _e435 = gF;
let _e437 = ((_e432 - select(vec2<f32>(0.22f, -0.1f), vec2<f32>(-0.3f, 0.07f), _e413)) + (_e435 * _e431));
let _e439 = (length(_e437) + 0.0001f);
let _e440 = gA;
let _e441 = dot(_e437, _e440);
let _e447 = atan2(_e441, (dot(_e437, _e435) + select(0f, 0.00001f, (abs(_e441) < 0.00001f))));
let _e450 = (_e431 + 0.4f);
ac = vec2<f32>((_e439 - _e431), (abs(_e447) * _e450));
gF = (_e437 / vec2(_e439));
let _e456 = gF[1u];
let _e459 = gF[0u];
gA = ((vec2<f32>(-(_e456), _e459) * (_e450 / max(_e439, 0.05f))) * select(1f, -1f, (_e447 < 0f)));
phi_3327_ = _e431;
phi_3312_ = _e447;
}
let _e468 = phi_3327_;
let _e470 = phi_3312_;
if (_e400 < 0f) {
if _e339 {
phi_3268_ = 0.6f;
} else {
let _e472 = ssAsp_f();
phi_3268_ = (_e472 + 0.03f);
}
let _e475 = phi_3268_;
let _e476 = -(_e400);
let _e477 = (_e475 / _e476);
let _e478 = select(vec2<f32>(1f, 0f), vec2<f32>(0f, -1f), _e413);
let _e479 = (*p_8);
let _e484 = ((_e479 - (select(vec2<f32>(0f, -0.1f), vec2<f32>(0.12f, 0f), _e413) * _e476)) + (_e478 * _e477));
let _e486 = (length(_e484) + 0.0001f);
let _e488 = gF;
let _e489 = dot(_e484, _e488);
ac = vec2<f32>((_e477 * atan2(_e489, (dot(_e484, _e478) + select(0f, 0.00001f, (abs(_e489) < 0.00001f))))), (_e486 - _e477));
gA = (_e484 / vec2(_e486));
if _e339 {
let _e501 = gA[1u];
let _e504 = gA[0u];
phi_3269_ = vec2<f32>(-(_e501), _e504);
} else {
let _e507 = gA[1u];
let _e510 = gA[0u];
phi_3269_ = vec2<f32>(-(_e507), _e510);
}
let _e513 = phi_3269_;
gF = (_e513 * (_e477 / max(_e486, 0.05f)));
}
let _e518 = given.uTime;
let _e522 = given.uOwn[2i];
let _e525 = ((-0.11f * _e518) * max(-(_e522), 0f));
let _e527 = ac[0u];
let _e530 = ((_e426 * (_e527 + _e363)) + 120f);
phi_3275_ = _e530;
if (_e522 < 0f) {
phi_3275_ = (_e530 + _e525);
}
let _e534 = phi_3275_;
let _e535 = dpdx(_e534);
let _e536 = dpdy(_e534);
let _e539 = length(vec2<f32>(_e535, -(_e536)));
let _e540 = floor(_e534);
let _e542 = ((_e534 - _e540) - 0.5f);
let _e543 = ac[0u];
if _e339 {
let _e545 = g[0u];
phi_3277_ = _e545;
} else {
let _e547 = g[1u];
phi_3277_ = _e547;
}
let _e549 = phi_3277_;
let _e554 = (_e543 - (_e542 / (_e426 * max(0.3f, (1f + _e549)))));
let _e555 = gF;
let _e556 = (_e555 + _e373);
G = _e556;
let _e558 = G[1u];
let _e561 = G[0u];
let _e565 = vec2((length(_e556) + 0.0001f));
let _e566 = (vec2<f32>(-(_e558), _e561) / _e565);
let _e567 = (*p_8);
let _e569 = ac[1u];
phi_1298_ = _e412;
if !(_e412) {
let _e573 = given.uOwn[6i];
phi_1298_ = (_e573 != 0f);
}
let _e576 = phi_1298_;
phi_3491_ = _e567;
phi_3299_ = _e569;
if _e576 {
let _e577 = (*p_8);
let _e579 = max(dot(_e556, _e556), 0.12f);
let _e584 = ac[1u];
let _e586 = gA;
phi_3491_ = (_e577 - (_e556 * (_e542 / (_e426 * _e579))));
phi_3299_ = (_e584 - (((_e542 / _e426) * dot(_e586, _e556)) / _e579));
}
let _e592 = phi_3491_;
let _e594 = phi_3299_;
m = vec4<f32>(0f, 0f, 0f, 0f);
let _e598 = (_e540 - (floor((_e540 / 97f)) * 97f));
param_15 = _e598;
let _e599 = hash11_f((&param_15));
phi_3280_ = -2i;
loop {
let _e604 = phi_3280_;
if (_e604 <= 2i) {
let _e608 = (((_e599 - 0.5f) * select(0.1f, 0.15f, _e339)) + (f32(_e604) * 0.02f));
if _e339 {
let _e609 = ac[1u];
phi_3488_ = vec2<f32>(_e554, (_e609 + _e608));
} else {
let _e612 = ac[1u];
phi_3488_ = vec2<f32>((_e612 + _e608), _e554);
}
let _e616 = phi_3488_;
at = _e616;
if _e412 {
param_16 = (_e592 + (_e566 * _e608));
let _e619 = ssSeen_f((&param_16));
at = _e619;
}
let _e621 = at[0u];
let _e622 = ssAsp_f();
let _e627 = at[1u];
param_17 = clamp(vec2<f32>(((_e621 / (2f * _e622)) + 0.5f), (0.5f - _e627)), vec2<f32>(0.02f, 0.02f), vec2<f32>(0.98f, 0.98f));
let _e631 = piece_f((&param_17));
let _e632 = m;
m = (_e632 + _e631);
continue;
} else {
break;
}
continuing {
phi_3280_ = (_e604 + 1i);
}
}
let _e635 = m;
m = (_e635 * 0.2f);
let _e638 = m[3u];
let _e640 = given.uEnergy;
let _e643 = clamp((_e638 * (0.65f + _e640)), 0f, 1f);
if _e339 {
let _e645 = eye[0u];
let _e647 = eye[1u];
phi_3281_ = (_e645 + (0.5f * _e647));
} else {
let _e651 = eye[0u];
let _e653 = eye[1u];
phi_3281_ = (_e651 - (0.3f * _e653));
}
let _e657 = phi_3281_;
param_18 = _e657;
let _e658 = ssHit_f((&param_18));
let _e660 = eye[1u];
let _e663 = eye[0u];
param_19 = ((_e660 * 0.8f) + (_e663 * 0.5f));
let _e666 = ssCue_f((&param_19));
param_20 = abs(((fract((_e540 * 0.03125f)) * 2f) - 1f));
let _e672 = band_f((&param_20));
let _e679 = pow(clamp((0.5f + (0.5f * cos((_e540 * 0.69813174f)))), 0f, 1f), 5f);
let _e680 = (_e540 - 4f);
let _e687 = pow(clamp((0.5f + (0.5f * cos((_e680 * 0.5711987f)))), 0f, 1f), 5f);
if _e339 {
phi_3282_ = (_e540 - (floor((_e540 / 2f)) * 2f));
} else {
phi_3282_ = 0f;
}
let _e693 = phi_3282_;
let _e704 = ac[1u];
let _e713 = given.uPad;
let _e719 = given.uPhrase;
let _e722 = given.uKeys;
let _e727 = given.uMic;
let _e729 = dot(_e340, _e340);
let _e744 = clamp((((((((select(0.25f, 0.3f, _e339) + (select(0.17f, 0.06f, _e339) * (0.6f - _e384))) + (0.09f * _e643)) + (0.05f * _e672)) + ((select(0.055f, 0.03f, _e339) * sin((((3.2f * _e704) - (4.3f * _e554)) - (_e518 * 0.11f)))) * (0.8f + (0.7f * _e713)))) + ((0.05f * ((_e679 * _e719) + (_e687 * _e722))) + ((0.07f * _e727) * exp((_e729 * -9f))))) * (1f - (0.55f * _e693))) * ((1f - (0.72f * _e658)) - (0.5f * _e666))), 0.025f, 0.42f);
let _e746 = ((_e539 * 0.8f) + 0.012f);
let _e749 = given.uOwn[5i];
phi_3283_ = _e744;
if (_e749 > 0f) {
phi_3283_ = mix(_e744, 0.5f, (_e749 * (1f - (0.5f * _e658))));
}
let _e756 = phi_3283_;
let _e757 = (_e749 < 0f);
phi_3284_ = _e756;
if _e757 {
phi_3284_ = mix(_e756, ((0.045f + (0.11f * _e643)) + (0.03f * _e672)), (-(_e749) * (1f - (0.75f * max(_e658, _e666)))));
}
let _e769 = phi_3284_;
phi_3285_ = _e769;
if _e757 {
let _e775 = given.uRes[1u];
phi_3285_ = mix(_e769, min(_e769, max(0.012f, (((0.004f + (0.005f * _e643)) * _e539) * _e775))), -(_e749));
}
let _e782 = phi_3285_;
let _e783 = abs(_e542);
let _e787 = given.uOwn[6i];
phi_3401_ = 0f;
phi_3350_ = _e782;
phi_3343_ = _e746;
phi_3341_ = (_e783 - _e782);
if (_e787 > 0f) {
phi_3332_ = (_e426 * _e594);
if _e427 {
let _e792 = ((_e468 * _e426) + _e540);
phi_3332_ = ((_e470 * 0.15915494f) * max(floor((6.2831855f * ((_e792 + -119.5f) - _e525))), 1f));
}
let _e801 = phi_3332_;
let _e802 = ac[1u];
let _e803 = dpdx(_e802);
let _e804 = ac[1u];
let _e805 = dpdy(_e804);
let _e809 = (_e426 * length(vec2<f32>(_e803, -(_e805))));
let _e812 = (_e787 * (1f - smoothstep(0.35f, 0.9f, _e809)));
param_21 = (_e598 + 0.5f);
let _e814 = hash11_f((&param_21));
let _e819 = (((fract((_e801 + _e814)) - 0.5f) * _e812) * 2.2727273f);
let _e822 = mix(_e782, min((_e782 * 1.45f), 0.46f), _e812);
phi_3401_ = _e819;
phi_3350_ = _e822;
phi_3343_ = max(_e746, ((0.35f * _e809) * _e812));
phi_3341_ = ((length(vec2<f32>((_e542 / _e822), _e819)) - 1f) * _e822);
}
let _e832 = phi_3401_;
let _e834 = phi_3350_;
let _e836 = phi_3343_;
let _e838 = phi_3341_;
let _e839 = (_e787 < 0f);
phi_3344_ = _e838;
if _e839 {
param_22 = vec2<f32>(((_e594 * _e426) * 0.3f), ((_e540 * 7.31f) + select(0f, 3f, (_e542 > 0f))));
let _e849 = noise_f((&param_22));
phi_3344_ = (_e838 + (((_e787 * -0.22f) * (_e849 - 0.5f)) * (1f - smoothstep(0.2f, 0.6f, _e539))));
}
let _e857 = phi_3344_;
let _e858 = -(_e836);
let _e862 = given.uTexture;
let _e884 = ((1f - smoothstep(_e858, _e836, _e857)) * (1f - ((((0.75f * clamp((_e862 * 1.2f), 0f, 1f)) * (1f - clamp(max(_e787, -(_e749)), 0f, 1f))) * step(abs(((_e540 - (floor((_e540 / 4f)) * 4f)) - 2f)), 0.5f)) * (1f - smoothstep(_e858, _e836, (_e783 - 0.035f))))));
phi_3347_ = _e884;
if _e839 {
param_23 = vec2<f32>((((_e594 * _e426) * 0.11f) + 3f), ((_e540 * 11.7f) + (_e542 * 22f)));
let _e892 = noise_f((&param_23));
param_24 = vec2<f32>((_e594 * 2.3f), (_e540 * 3.7f));
let _e896 = noise_f((&param_24));
phi_3347_ = (_e884 * (1f + (((_e787 * (0.25f + (0.75f * _e896))) * smoothstep((0.75f - (0.45f * _e896)), (0.95f - (0.35f * _e896)), _e892)) * (1f - smoothstep(0.1f, 0.4f, _e539)))));
}
let _e912 = phi_3347_;
let _e913 = (2f * _e834);
let _e914 = smoothstep(0.3f, 0.75f, _e539);
let _e916 = select(vec3<f32>(0.53f, 0.59f, 0.63f), vec3<f32>(0.55f, 0.58f, 0.63f), _e380);
let _e917 = select(vec3<f32>(0.72f, 0.67f, 0.62f), vec3<f32>(0.7f, 0.64f, 0.57f), _e380);
let _e922 = vec3((0.5f + (0.5f * cos((_e540 * 0.89759797f)))));
let _e930 = vec3((_e687 * 0.85f));
let _e931 = mix(mix(mix(_e916, _e917, _e922), select(vec3<f32>(0.82f, 0.48f, 0.37f), vec3<f32>(0.7f, 0.33f, 0.28f), _e380), vec3((_e679 * 0.85f))), select(vec3<f32>(0.25f, 0.48f, 0.53f), vec3<f32>(0.24f, 0.33f, 0.5f), _e380), _e930);
let _e934 = given.uOwn[4i];
let _e935 = (_e934 != 0f);
phi_3355_ = _e931;
if _e935 {
let _e938 = given.uKind[1i];
let _e941 = given.uKind[2i];
let _e945 = given.uKind[3i];
if (_e934 < 0f) {
let _e952 = given.uKind[4i];
phi_3351_ = mix(_e952, _e941, vec3(max(_e343, 0f)));
} else {
let _e958 = given.uKind[0i];
phi_3351_ = _e958;
}
let _e960 = phi_3351_;
phi_3355_ = mix(_e931, mix(mix(mix(_e938, _e941, _e922), _e945, vec3((_e679 * 0.9f))), _e960, _e930), vec3(abs(_e934)));
}
let _e966 = phi_3355_;
let _e970 = (0.5f + (0.5f * cos((_e540 * 2.0943952f))));
let _e971 = m;
let _e973 = m[3u];
let _e976 = (_e971.xyz / vec3(max(_e973, 0.001f)));
let _e983 = ((mix(vec3(dot(_e976, vec3<f32>(0.3f, 0.6f, 0.1f))), _e976, vec3(select(0.88f, 0.76f, _e339))) * 0.84f) + vec3<f32>(0.08f, 0.08f, 0.08f));
phi_3353_ = _e983;
if _e935 {
let _e984 = m;
let _e986 = m[3u];
phi_3353_ = mix(_e983, (_e984.xyz / vec3(max(_e986, 0.001f))), vec3(abs(_e934)));
}
let _e994 = phi_3353_;
let _e995 = (_e934 < 0f);
phi_3357_ = _e994;
if _e995 {
let _e1000 = given.uKind[0i];
phi_3357_ = mix(_e994, (_e966 * 0.78f), vec3((-(_e934) * (1f - smoothstep(0.08f, 0.3f, distance(_e994, _e1000))))));
}
let _e1008 = phi_3357_;
if _e339 {
phi_3358_ = (0.12f + (0.78f * _e970));
} else {
phi_3358_ = (0.4f + (0.5f * _e970));
}
let _e1014 = phi_3358_;
let _e1020 = given.uKind[4i];
let _e1027 = vec3(_e384);
let _e1029 = (mix(mix(_e966, _e1008, vec3((_e643 * _e1014))), (_e1020 * 0.85f), vec3(clamp((_e658 * 0.8f), 0f, 1f))) * mix(select(vec3<f32>(0.8f, 0.82f, 0.88f), vec3<f32>(0.88f, 0.88f, 0.91f), _e380), vec3<f32>(1.09f, 1.06f, 1.02f), _e1027));
if _e339 {
phi_3359_ = mix(vec3<f32>(0.82f, 0.81f, 0.8f), vec3<f32>(0.95f, 0.93f, 0.885f), _e1027);
} else {
phi_3359_ = mix(vec3<f32>(0.89f, 0.885f, 0.885f), vec3<f32>(0.955f, 0.94f, 0.91f), _e1027);
}
let _e1033 = phi_3359_;
let _e1035 = given.uSpace;
let _e1037 = eye[1u];
phi_3380_ = _e1033;
if _e995 {
let _e1044 = given.uKind[0i];
phi_3380_ = mix(_e1033, (_e1044 * (0.8f + (0.26f * _e384))), vec3(-(_e934)));
}
let _e1052 = phi_3380_;
phi_3435_ = 1f;
phi_3391_ = _e1052;
phi_3390_ = _e1029;
if (_e934 > 0f) {
let _e1059 = (((0.5f + (0.62f * _e643)) + (0.2f * _e672)) + (0.3f * _e666));
phi_3369_ = _e1059;
if _e344 {
let _e1061 = eye[0u];
let _e1063 = eye[1u];
param_25 = ((_e1061 - 0.27f) / (0.05f + (0.16f * clamp((0.3f - _e1063), 0f, 1f))));
let _e1069 = ssSq_f((&param_25));
let _e1074 = given.uLevel;
phi_3369_ = (_e1059 + (((_e343 * 1.1f) * exp(-(_e1069))) * (0.5f + (0.5f * _e1074))));
}
let _e1080 = phi_3369_;
let _e1083 = given.uKind[0i];
let _e1087 = (_e1029 * _e1080);
let _e1089 = max(_e857, 0f);
let _e1099 = (_e1087 * (0.5f + (0.6f * _e384)));
let _e1104 = vec3(_e934);
phi_3435_ = _e1080;
phi_3391_ = mix(_e1052, ((((_e1083 * _e1083) * 0.07f) + vec3<f32>(0.006f, 0.006f, 0.006f)) + (((_e1087 * 0.34f) * exp((_e1089 * -9f))) * (1f - _e914))), _e1104);
phi_3390_ = mix(_e1029, (_e1099 / (vec3<f32>(1f, 1f, 1f) + ((_e1099 * 0.22f) * _e1099))), _e1104);
}
let _e1108 = phi_3435_;
let _e1110 = phi_3391_;
let _e1112 = phi_3390_;
let _e1115 = given.uOwn[3i];
phi_3427_ = _e1112;
phi_3425_ = _e1110;
if (_e1115 != 0f) {
let _e1118 = (1f - smoothstep(0.25f, 0.6f, _e539));
let _e1123 = clamp(((0.5f - _e783) / max((0.5f - _e834), 0.04f)), 0f, 1f);
if (_e1115 > 0f) {
let _e1129 = vec2<f32>(clamp((_e542 / max(_e834, 0.03f)), -1f, 1f), clamp(_e832, -1f, 1f));
u = _e1129;
let _e1130 = (_e556 / _e565);
let _e1132 = u[0u];
let _e1135 = u[1u];
let _e1137 = ((_e1130 * _e1132) + (_e566 * _e1135));
let _e1144 = vec3<f32>(_e1137.x, _e1137.y, sqrt(max((1f - dot(_e1129, _e1129)), 0.02f)));
let _e1146 = normalize(select(vec3<f32>(-0.5f, 0.65f, 0.6f), vec3<f32>(0.62f, 0.4f, 0.6f), _e380));
let _e1149 = (dot(_e1144, _e1146) / length(_e1144));
let _e1152 = u[0u];
let _e1177 = (_e1115 * _e1118);
phi_3428_ = mix(_e1112, ((_e1112 * ((0.22f + (0.95f * clamp((0.3f + (0.75f * _e1149)), 0f, 1f))) + (0.1f * ((sin((((_e426 * _e594) * 9f) + (_e1152 * 2.6f))) * (1f - smoothstep(0.03f, 0.1f, _e539))) * (1f - clamp((_e787 * 2f), 0f, 1f)))))) + ((vec3<f32>(0.35f, 0.35f, 0.35f) + _e1112) * (0.3f * pow(clamp(_e1149, 0f, 1f), 14f)))), vec3(_e1177));
phi_3426_ = (_e1110 * (1f - ((((_e1177 * 0.72f) * pow(_e1123, 1.4f)) * (0.35f + (0.65f * (0.5f - (0.5f * clamp(((dot(_e1130, _e1146.xy) * sign(_e542)) * 2f), -1f, 1f)))))) * (1f - (clamp(_e787, 0f, 1f) * smoothstep(0f, 0.5f, _e857))))));
} else {
let _e1205 = clamp((1f - ((_e542 + _e834) / max(_e913, 0.1f))), 0f, 1f);
param_26 = (((_e542 - _e834) + 0.02f) * 28.571428f);
let _e1209 = ssSq_f((&param_26));
let _e1212 = (_e1115 * _e1118);
phi_3428_ = (_e1112 * (1f + (_e1212 * ((((0.62f * _e1205) * _e1205) * sqrt(_e1205)) - (0.22f * exp(-(_e1209)))))));
phi_3426_ = (_e1110 * (1f + (((_e1212 * 0.6f) * step(0f, _e542)) * pow(_e1123, 1.6f))));
}
let _e1230 = phi_3428_;
let _e1232 = phi_3426_;
phi_3427_ = _e1230;
phi_3425_ = _e1232;
}
let _e1234 = phi_3427_;
let _e1236 = phi_3425_;
let _e1238 = mix(_e1236, _e1234, vec3((mix(_e912, _e913, _e914) * (1f - ((0.3f * _e1035) * smoothstep(-0.1f, 0.6f, _e1037))))));
phi_3487_ = _e1238;
if _e344 {
let _e1244 = given.uKind[1i];
let _e1247 = given.uKind[2i];
let _e1249 = abs(_e934);
let _e1253 = max(_e934, 0f);
let _e1267 = eye[1u];
let _e1269 = (0.76f / _e343);
if _e995 {
phi_3446_ = _e1020;
} else {
let _e1275 = given.uKind[3i];
phi_3446_ = mix(_e1275, _e1247, vec3<f32>(0.4f, 0.4f, 0.4f));
}
let _e1278 = phi_3446_;
let _e1280 = vec3((_e1249 * 0.8f));
if _e995 {
phi_3447_ = mix(_e1020, vec3<f32>(0.5f, 0.58f, 0.66f), vec3<f32>(0.6f, 0.6f, 0.6f));
} else {
let _e1285 = given.uKind[0i];
phi_3447_ = _e1285;
}
let _e1287 = phi_3447_;
let _e1290 = (1f - (0.72f * _e1253));
let _e1298 = given.uLevel;
let _e1304 = (_e340 - vec2<f32>(0.27f, (_e1269 - 0.385f)));
let _e1308 = dot(_e1304, _e1304);
let _e1317 = given.uKind[3i];
let _e1326 = max(_e361, 0f);
phi_3487_ = mix(mix(_e1238, mix(_e1236, mix((mix(mix(_e916, _e917, vec3<f32>(0.5f, 0.5f, 0.5f)), mix(_e1244, _e1247, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e1249)) * mix(1f, (0.55f * _e1108), _e1253)), (_e1008 * mix(1f, (0.6f * _e1108), _e1253)), vec3((0.6f * _e643))), vec3(clamp(_e913, 0f, 1f))), vec3((_e343 * smoothstep(0.28f, 0.85f, _e539)))), mix((mix((mix(vec3<f32>(0.94f, 0.91f, 0.86f), _e1278, _e1280) * mix(1f, _e1290, 0.45f)), (mix(vec3<f32>(0.62f, 0.69f, 0.74f), _e1287, _e1280) * _e1290), vec3(sqrt(clamp((((_e1267 + 0.5f) - _e1269) * 2.5f), 0f, 1f)))) * (0.94f + (0.12f * _e1298))), mix(vec3<f32>(0.99f, 0.96f, 0.9f), ((_e1317 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((clamp((_e343 * ((1f - smoothstep(0.046f, 0.052f, length(_e1304))) + (0.3f * exp((_e1308 * -40f))))), 0f, 1f) * mix(0.75f, 1f, _e1253)))), vec3(max((exp((_e1326 * -8f)) * _e343), (1f - smoothstep(0f, 0.012f, _e361)))));
}
let _e1337 = phi_3487_;
return _e1337;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e313 = (*a);
let _e314 = cos(_e313);
let _e315 = (*a);
let _e316 = sin(_e315);
return mat2x2<f32>(vec2<f32>(_e314, -(_e316)), vec2<f32>(_e316, _e314));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_27: f32;
var phi_3506_: f32;
let _e316 = given.uStand[0u];
param_27 = _e316;
let _e317 = rot_f((&param_27));
let _e318 = (*p_9);
(*p_9) = (_e317 * _e318);
let _e322 = given.uBend[0u];
if (_e322 > 1.5f) {
let _e324 = (6.2831855f / _e322);
let _e325 = (*p_9);
let _e326 = length(_e325);
if (_e326 > 0.00001f) {
let _e329 = (*p_9)[1u];
let _e331 = (*p_9)[0u];
phi_3506_ = atan2(_e329, _e331);
} else {
phi_3506_ = 0f;
}
let _e334 = phi_3506_;
let _e341 = abs(((_e334 - (floor((_e334 / _e324)) * _e324)) - (3.1415927f / _e322)));
(*p_9) = (vec2<f32>(cos(_e341), sin(_e341)) * _e326);
}
let _e348 = given.uBend[1u];
let _e350 = (*p_9);
let _e351 = (*p_9);
let _e356 = (*p_9);
(*p_9) = (_e356 * max(0.2f, (1f + ((0.55f * _e348) * dot(_e350, _e351)))));
let _e360 = given.uBend[2u];
let _e363 = (*p_9)[1u];
let _e366 = given.uTime;
let _e370 = (*p_9)[1u];
let _e378 = (*p_9)[0u];
let _e383 = (*p_9)[0u];
let _e392 = (*p_9);
(*p_9) = (_e392 + (vec2<f32>((sin(((_e363 * 9f) + (_e366 * 0.53f))) + (0.6f * sin(((_e370 * 21f) - (_e366 * 0.71f))))), (sin(((_e378 * 8f) - (_e366 * 0.47f))) + (0.6f * sin(((_e383 * 19f) + (_e366 * 0.67f)))))) * (0.02f * _e360)));
let _e394 = (*p_9);
let _e397 = given.uStand[3u];
let _e401 = given.uStand;
return ((_e394 / vec2(_e397)) + _e401.yz);
}
fn main_1() {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec3<f32>;
var param_31: vec2<f32>;
var param_32: vec3<f32>;
var param_33: f32;
var param_34: vec3<f32>;
var param_35: vec2<f32>;
var phi_3252_: vec2<f32>;
var phi_3253_: vec3<f32>;
let _e321 = gl_FragCoord_1[0u];
let _e324 = given.uRes[1u];
let _e326 = gl_FragCoord_1[1u];
let _e328 = gl_FragCoord_1;
let _e333 = vec4<f32>(_e321, (_e324 - _e326), _e328.z, _e328.w).xy;
let _e335 = given.uRes;
let _e339 = ((_e333 - (_e335 * 0.5f)) / vec2(_e324));
let _e341 = given.uSize;
let _e344 = (_e339 / vec2((0.5f + _e341)));
let _e346 = given.uWorld;
let _e347 = (_e346 > 0.5f);
phi_3252_ = _e344;
if _e347 {
param_28 = _e344;
let _e348 = worldStand_f((&param_28));
phi_3252_ = _e348;
}
let _e350 = phi_3252_;
param_29 = _e350;
let _e351 = render_f((&param_29));
let _e352 = max(_e351, vec3<f32>(0f, 0f, 0f));
phi_3253_ = _e352;
if _e347 {
param_30 = _e352;
param_31 = _e339;
let _e353 = worldColour_f((&param_30), (&param_31));
phi_3253_ = _e353;
}
let _e355 = phi_3253_;
param_32 = _e355;
let _e357 = given.uHue;
param_33 = _e357;
let _e358 = hueShift_f((&param_32), (&param_33));
param_34 = _e358;
let _e359 = grade_f((&param_34));
let _e361 = given.uTime;
param_35 = (_e333 + vec2((fract(_e361) * 91.7f)));
let _e366 = hash21_f((&param_35));
let _e371 = clamp((_e359 + vec3(((_e366 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e371.x, _e371.y, _e371.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
