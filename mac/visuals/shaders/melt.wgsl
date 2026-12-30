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
var<private> NG: vec2<f32>;
var<private> ringAt: f32;
var<private> meMany: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e273 = (*p);
(*p) = fract((_e273 * vec2<f32>(105.354f, 406.228f)));
let _e276 = (*p);
let _e277 = (*p);
let _e280 = (*p);
(*p) = (_e280 + vec2(dot(_e276, (_e277 + vec2<f32>(47.04f, 47.04f)))));
let _e284 = (*p)[0u];
let _e286 = (*p)[1u];
return fract((_e284 * _e286));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e273 = (*c);
let _e281 = (*c)[2u];
let _e285 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e273.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e285)) * _e281);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e275 = (*c_1);
let _e280 = (*c_1);
let _e286 = (*c_1)[2u];
let _e288 = (*c_1)[1u];
let _e291 = mix(vec4<f32>(_e275.z, _e275.y, -1f, 0.6666667f), vec4<f32>(_e280.y, _e280.z, 0f, -0.33333334f), vec4(step(_e286, _e288)));
q = _e291;
let _e294 = (*c_1)[0u];
let _e299 = (*c_1)[0u];
let _e304 = q[0u];
let _e305 = (*c_1)[0u];
r = mix(vec4<f32>(_e291.x, _e291.y, _e291.w, _e294), vec4<f32>(_e299, _e291.y, _e291.z, _e291.x), vec4(step(_e304, _e305)));
let _e310 = r[0u];
let _e312 = r[3u];
let _e314 = r[1u];
let _e316 = (_e310 - min(_e312, _e314));
let _e318 = r[2u];
let _e319 = r[3u];
let _e320 = r[1u];
let _e327 = r[0u];
let _e330 = r[0u];
return vec3<f32>(abs((_e318 + ((_e319 - _e320) / ((6f * _e316) + 0.000001f)))), (_e316 / (_e327 + 0.000001f)), _e330);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_2978_: bool;
let _e277 = given.uCalm;
let _e278 = (_e277 <= 0f);
phi_2978_ = _e278;
if _e278 {
let _e280 = given.uPull;
phi_2978_ = (_e280 <= 0f);
}
let _e283 = phi_2978_;
if _e283 {
let _e284 = (*c_2);
return _e284;
}
let _e285 = (*c_2);
param = _e285;
let _e286 = gradeToHsv_f((&param));
h = _e286;
let _e288 = given.uArcMid;
let _e290 = given.uArcWide;
let _e292 = h[0u];
let _e300 = h[1u];
let _e303 = h[2u];
param_1 = vec3<f32>(fract((_e288 + (_e290 * sin((6.2831855f * (_e292 - 0.32f)))))), (_e300 * 0.9f), _e303);
let _e305 = gradeToRgb_f((&param_1));
let _e306 = (*c_2);
let _e308 = given.uPull;
(*c_2) = mix(_e306, _e305, vec3(_e308));
let _e311 = (*c_2);
let _e313 = (*c_2);
(*c_2) = mix(_e313, vec3(dot(_e311, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e277));
let _e317 = min(_e277, 0.5f);
let _e318 = (*c_2);
return ((_e318 * (1f - (0.2f * _e317))) + vec3((0.024f * _e317)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e274 = (*turn);
let _e275 = (_e274 * 6.2831855f);
let _e276 = cos(_e275);
let _e277 = (*c_3);
let _e279 = (*c_3);
let _e284 = (*c_3);
return (((_e277 * _e276) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e279) * sin(_e275))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e284)) * (1f - _e276)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e273 = (*c_4);
return dot(_e273, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_3308_: f32;
var phi_3309_: vec3<f32>;
var phi_3310_: f32;
let _e277 = (*c_5);
let _e281 = given.uTouch[0u];
(*c_5) = (min(_e277, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e281)));
let _e285 = (*c_5);
let _e288 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e285, vec3((1f + (select(1.1f, 0.7f, (_e288 < 0f)) * _e288)))), vec3<f32>(0f, 0f, 0f));
let _e296 = (*c_5);
param_2 = _e296;
let _e297 = worldLight_f((&param_2));
let _e300 = given.uTouch[3u];
phi_3308_ = _e297;
if (_e300 > 0f) {
let _e302 = (*c_5);
(*c_5) = max((_e302 + vec3((_e300 * (1f - (2f * min(_e297, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e310 = (*c_5);
param_3 = _e310;
let _e311 = worldLight_f((&param_3));
phi_3308_ = _e311;
}
let _e313 = phi_3308_;
let _e315 = given.uToned;
if (_e315 > 0f) {
let _e317 = clamp(_e313, 0f, 1f);
if (_e317 < 0.5f) {
let _e321 = given.uTones[0i];
let _e324 = given.uTones[1i];
phi_3309_ = mix(_e321, _e324, vec3(smoothstep(0f, 0.5f, _e317)));
} else {
let _e330 = given.uTones[1i];
let _e333 = given.uTones[2i];
phi_3309_ = mix(_e330, _e333, vec3(smoothstep(0.5f, 1f, _e317)));
}
let _e338 = phi_3309_;
let _e339 = (*c_5);
(*c_5) = mix(_e339, _e338, vec3(_e315));
}
let _e342 = (*c_5);
param_4 = _e342;
let _e343 = worldLight_f((&param_4));
let _e345 = (*c_5);
let _e348 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e343), _e345, vec3((1f + (select(1.2f, 1f, (_e348 < 0f)) * _e348)))), vec3<f32>(0f, 0f, 0f));
let _e358 = given.uMist[3u];
if (_e358 > 0f) {
let _e361 = (*p_1)[1u];
let _e363 = clamp((0.5f + _e361), 0f, 1f);
let _e365 = given.uMistFrom;
if (_e365 < 0f) {
phi_3310_ = mix(1f, (1f - _e363), -(_e365));
} else {
phi_3310_ = mix(1f, _e363, _e365);
}
let _e372 = phi_3310_;
let _e373 = (*c_5);
let _e375 = given.uMist;
(*c_5) = mix(_e373, _e375.xyz, vec3(clamp((_e358 * mix(1f, (1.4f * _e372), abs(_e365))), 0f, 1f)));
}
let _e384 = (*c_5);
let _e386 = given.uEdge;
let _e387 = (*p_1);
return (_e384 * (1f - (_e386 * smoothstep(0.3f, 1.05f, length((_e387 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e278 = (*p_2);
let _e279 = floor(_e278);
let _e280 = (*p_2);
let _e281 = fract(_e280);
f = ((_e281 * _e281) * (vec2<f32>(3f, 3f) - (_e281 * 2f)));
param_5 = _e279;
let _e286 = hash21_f((&param_5));
param_6 = (_e279 + vec2<f32>(1f, 0f));
let _e288 = hash21_f((&param_6));
let _e290 = f[0u];
param_7 = (_e279 + vec2<f32>(0f, 1f));
let _e293 = hash21_f((&param_7));
param_8 = (_e279 + vec2<f32>(1f, 1f));
let _e295 = hash21_f((&param_8));
let _e296 = f[0u];
let _e299 = f[1u];
return mix(mix(_e286, _e288, _e290), mix(_e293, _e295, _e296), _e299);
}
fn stuff_f(was: ptr<function, vec3<f32>>, under: ptr<function, vec3<f32>>, w: ptr<function, vec2<f32>>, p_3: ptr<function, vec2<f32>>, d: ptr<function, f32>, grad: ptr<function, vec2<f32>>, n: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>, thick: ptr<function, f32>, inside: ptr<function, f32>, hue: ptr<function, vec3<f32>>, loud: ptr<function, f32>, leak: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var phi_3292_: f32;
var phi_3293_: vec3<f32>;
var phi_3294_: vec3<f32>;
var phi_3295_: vec3<f32>;
let _e291 = given.uOwn[4i];
let _e292 = max(_e291, 0f);
let _e294 = max(-(_e291), 0f);
let _e297 = given.uOwn[3i];
let _e299 = max(_e297, 0f);
let _e300 = (*grad);
let _e301 = length(_e300);
if (_e301 > 0.0001f) {
let _e303 = (*grad);
phi_3292_ = -(dot((_e303 / vec2(_e301)), vec2<f32>(-0.73994005f, -0.6726728f)));
} else {
phi_3292_ = 0f;
}
let _e309 = phi_3292_;
let _e310 = (*d);
let _e313 = max((_e310 - (0.12f * _e309)), 0f);
let _e320 = (*d);
let _e321 = max(_e320, 0f);
let _e325 = (*under);
let _e335 = (*hue);
let _e337 = (*hue);
let _e339 = (*loud);
let _e343 = (*d);
let _e344 = max(_e343, 0f);
let _e356 = (*leak);
let _e361 = (*n);
let _e365 = clamp(((dot(_e361, vec3<f32>(-0.55f, -0.5f, 0.67f)) * 0.75f) + 0.25f), 0f, 1f);
let _e366 = (*v);
let _e367 = (*n);
let _e371 = pow(clamp(dot(reflect(_e366, _e367), vec3<f32>(-0.55f, -0.5f, 0.67f)), 0f, 1f), 40f);
let _e372 = (*was);
phi_3293_ = _e372;
if (_e294 > 0f) {
let _e374 = (*w);
param_9 = (_e374 * 11f);
let _e376 = noise_f((&param_9));
let _e378 = (*w);
param_10 = (_e378 * 29f);
let _e380 = noise_f((&param_10));
let _e383 = (*hue);
let _e384 = (*hue);
let _e394 = (*loud);
let _e398 = (*thick);
phi_3293_ = mix(_e372, (((((vec3<f32>(0.06f, 0.06f, 0.06f) + (_e383 * _e384)) * (0.1f + ((1.25f * _e365) * _e365))) * (0.8f + (0.4f * ((_e376 * 0.6f) + (_e380 * 0.4f))))) * (0.75f + (0.9f * _e394))) * (1f - (0.45f * exp((_e398 * -6f))))), vec3(_e294));
}
let _e408 = phi_3293_;
phi_3294_ = _e408;
if (_e292 > 0f) {
let _e411 = (*n)[2u];
let _e413 = (1f - clamp(_e411, 0f, 1f));
let _e414 = (*under);
let _e415 = (*hue);
let _e417 = (*hue);
let _e421 = (*thick);
let _e432 = (*hue);
let _e433 = (*hue);
let _e435 = (*loud);
let _e439 = (*n);
let _e449 = (*hue);
let _e450 = (*hue);
let _e452 = (*loud);
let _e456 = (*thick);
let _e464 = (*hue);
let _e469 = (*loud);
let _e474 = (*n);
let _e477 = pow(clamp(dot(_e474, vec3<f32>(0.49629167f, 0.4466625f, 0.7444375f)), 0f, 1f), 30f);
phi_3294_ = mix(_e408, ((((((_e414 * mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(0.3f, 0.3f, 0.3f) + _e415) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e417 * 0.8f))), vec3(clamp((0.35f + (_e421 * 1.6f)), 0f, 1f)))) * (1f - ((0.75f * _e413) * _e413))) + (((_e432 * _e433) * (0.3f + (1.3f * _e435))) * (0.12f + ((0.9f * clamp(-(dot(_e439.xy, vec2<f32>(-0.55f, -0.5f))), 0f, 1f)) * _e413)))) + ((((_e449 * _e450) * (0.16f + (0.5f * _e452))) * clamp((_e456 * 1.5f), 0f, 1f)) * (1f - (0.5f * _e299)))) + (((((_e464 * 0.35f) * _e413) * _e413) * _e413) * (0.3f + _e469))) + (vec3<f32>(1f, 0.97f, 0.92f) * ((_e371 * 1.6f) + (_e477 * 0.25f)))), vec3(_e292));
}
let _e486 = phi_3294_;
phi_3295_ = _e486;
if (_e299 > 0f) {
let _e488 = (*n);
let _e489 = (*w);
param_11 = ((_e489 * 0.9f) + vec2<f32>(3f, 3f));
let _e492 = noise_f((&param_11));
let _e495 = (*w);
param_12 = ((_e495 * 0.9f) + vec2<f32>(40f, 40f));
let _e498 = noise_f((&param_12));
let _e503 = normalize((_e488 + vec3<f32>((0.5f * (_e492 - 0.5f)), (0.5f * (_e498 - 0.5f)), 0f)));
let _e506 = (*hue);
let _e507 = (*hue);
let _e510 = (_e506 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e507 * 0.65f)));
let _e511 = (*loud);
let _e524 = (*n)[2u];
phi_3295_ = mix(_e486, (((_e510 * (0.05f + (0.5f * _e511))) * (0.4f + (0.6f * _e365))) + ((mix(_e510, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)) * ((1.5f * smoothstep(0.7f, 1.02f, dot(_e503, vec3<f32>(-0.36f, -0.31f, 0.88f)))) + ((0.3f * smoothstep(0.6f, 0.85f, dot(_e503, vec3<f32>(0.62f, 0.55f, 0.56f)))) * (1f - _e524)))) + vec3(_e371))), vec3((_e299 * (1f - max(_e292, _e294)))));
}
let _e538 = phi_3295_;
let _e539 = (*inside);
return mix(((((_e325 * (1f - ((0.62f * (exp((_e313 * -7f)) * (0.5f + (0.5f * _e309)))) * (1f - (0.6f * _e292))))) * (1f - (0.45f * exp((_e321 * -14f))))) + ((((((_e335 * _e292) * _e337) * (0.25f + (1.1f * _e339))) * exp((_e344 * -4f))) * (0.35f + (0.65f * max(_e309, 0f)))) * (0.35f + abs(_e297)))) + (_e356 * (1f - (0.75f * _e299)))), _e538, vec3(_e539));
}
fn room_f(r_1: ptr<function, vec3<f32>>, hue_1: ptr<function, vec3<f32>>, loud_1: ptr<function, f32>) -> vec3<f32> {
let _e275 = (*r_1);
let _e277 = clamp(dot(_e275, vec3<f32>(-0.25119603f, 0.7234446f, 0.6430618f)), 0f, 1f);
let _e284 = (*r_1)[1u];
let _e291 = given.uLevel;
let _e295 = (*hue_1);
let _e297 = (*loud_1);
let _e302 = (*hue_1);
let _e303 = (*loud_1);
let _e309 = (*r_1)[2u];
return (((((vec3<f32>(1f, 0.96f, 0.9f) * ((pow(_e277, 5f) * 0.55f) + (smoothstep(0.93f, 0.975f, _e277) * 1.5f))) * (0.7f + (0.8f * _e291))) + ((_e295 * exp(((-(_e284) * _e284) * 7f))) * (0.3f + (1.5f * _e297)))) + (_e302 * (0.04f + (0.2f * _e303)))) + ((vec3<f32>(0.048f, 0.072f, 0.12f) * smoothstep(0f, 0.8f, -(_e309))) * smoothstep(0f, 0.6f, _e284)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_268_: bool;
var phi_275_: bool;
var phi_282_: bool;
let _e274 = (*uv)[0u];
let _e275 = (_e274 < 0f);
phi_268_ = _e275;
if !(_e275) {
let _e277 = (*uv)[0u];
phi_268_ = (_e277 > 1f);
}
let _e280 = phi_268_;
phi_275_ = _e280;
if !(_e280) {
let _e283 = (*uv)[1u];
phi_275_ = (_e283 < 0f);
}
let _e286 = phi_275_;
phi_282_ = _e286;
if !(_e286) {
let _e289 = (*uv)[1u];
phi_282_ = (_e289 > 1f);
}
let _e292 = phi_282_;
if _e292 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e293 = (*uv);
let _e294 = textureSample(uMapT, uMapS, _e293);
return _e294;
}
fn liquid_f(g: ptr<function, vec2<f32>>, grad_1: ptr<function, vec2<f32>>, hue_2: ptr<function, vec3<f32>>, rad: ptr<function, f32>, loud_2: ptr<function, f32>) -> f32 {
var id: vec2<f32>;
var at: vec2<f32>;
var m: vec4<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var c_6: vec2<f32>;
var phi_3156_: f32;
var phi_3155_: f32;
var phi_3154_: f32;
var phi_3153_: i32;
var phi_3234_: f32;
var phi_3214_: f32;
var phi_3196_: f32;
var phi_3158_: i32;
var phi_3160_: f32;
var phi_3161_: f32;
var phi_3162_: f32;
var phi_3163_: f32;
var phi_3166_: f32;
var phi_757_: bool;
var phi_764_: bool;
var phi_3167_: f32;
var phi_3168_: f32;
var phi_3172_: f32;
var phi_3169_: vec2<f32>;
var phi_861_: bool;
var phi_868_: bool;
var phi_3179_: f32;
var phi_3173_: vec3<f32>;
var phi_907_: bool;
var phi_3175_: vec3<f32>;
var phi_3289_: f32;
var phi_3288_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var phi_3157_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e285 = given.uTime;
let _e289 = given.uOwn[1i];
let _e291 = max(-(_e289), 0f);
let _e293 = vec2<f32>(0f, ((_e285 * 0.3f) * _e291));
let _e294 = (*g);
let _e299 = given.uOwn[2i];
let _e302 = exp2((vec2<f32>(1f, -1f) * (0.95f * _e299)));
let _e303 = max(_e289, 0f);
(*grad_1) = vec2<f32>(0f, 0f);
(*hue_2) = vec3<f32>(0f, 0f, 0f);
(*rad) = 0.1f;
(*loud_2) = 0f;
let _e306 = given.uOwn[6i];
let _e307 = -(_e306);
let _e310 = (0.34f - (0.22f * max(_e307, 0f)));
let _e312 = given.uHits;
let _e316 = given.uCue;
let _e320 = given.uLoop;
let _e322 = NG[0u];
let _e325 = NG[1u];
phi_3156_ = 1000f;
phi_3155_ = 1000f;
phi_3154_ = 1000f;
phi_3153_ = -1i;
loop {
let _e329 = phi_3156_;
let _e331 = phi_3155_;
let _e333 = phi_3154_;
let _e335 = phi_3153_;
local = _e333;
local_1 = _e331;
local_2 = _e329;
local_3 = _e333;
local_4 = _e333;
local_11 = _e333;
if (_e335 <= 1i) {
phi_3234_ = _e333;
phi_3214_ = _e331;
phi_3196_ = _e329;
phi_3158_ = -1i;
loop {
let _e338 = phi_3234_;
let _e340 = phi_3214_;
let _e342 = phi_3196_;
let _e344 = phi_3158_;
local_5 = _e342;
local_6 = _e340;
local_7 = _e338;
if (_e344 <= 1i) {
let _e349 = (floor((_e294 - _e293)) + vec2<f32>(f32(_e344), f32(_e335)));
id = _e349;
let _e350 = (_e349 + _e293);
at = _e350;
let _e351 = (_e350 + vec2<f32>(0.5f, 0.5f));
let _e352 = NG;
param_13 = (_e351 / _e352);
let _e354 = piece_f((&param_13));
m = _e354;
let _e356 = m[3u];
let _e358 = given.uEnergy;
let _e362 = clamp((_e356 * (0.65f + (0.6f * _e358))), 0f, 1f);
param_14 = _e349;
let _e363 = hash21_f((&param_14));
param_15 = (_e349 + vec2<f32>(31.7f, 31.7f));
let _e365 = hash21_f((&param_15));
c_6 = (_e351 + (vec2<f32>(sin(((_e285 * (0.5f + (0.5f * _e363))) + (_e363 * 40f))), cos(((_e285 * (0.45f + (0.5f * _e365))) + (_e365 * 40f)))) * (0.05f + (0.1f * _e362))));
let _e383 = (_e289 != 0f);
if _e383 {
let _e394 = id[1u];
let _e404 = c_6;
c_6 = (_e404 + ((vec2<f32>((fract((_e363 * 57.31f)) - 0.5f), (fract((_e365 * 91.7f)) - 0.5f)) * (_e303 * 0.8f)) + vec2<f32>((_e291 * ((0.5f * (_e394 - (floor((_e394 / 2f)) * 2f))) - 0.25f)), 0f)));
}
let _e406 = c_6;
let _e409 = ringAt;
let _e410 = (length((_e406 - vec2<f32>((_e320 * _e322), (0.3f * _e325)))) - _e409);
let _e415 = ((clamp((_e312 * 1.3f), 0f, 1f) + (0.5f * _e316)) * exp(((-(_e410) * _e410) * 0.3f)));
let _e417 = c_6[0u];
let _e420 = c_6[1u];
let _e424 = given.uTravel;
let _e428 = c_6[0u];
let _e429 = NG[0u];
let _e435 = exp(-(pow(((_e428 - (_e320 * _e429)) * 0.45f), 2f)));
let _e439 = given.uLow;
let _e451 = (((0.07f + ((0.66f * pow(_e362, 0.75f)) * ((0.9f + ((0.07f + (0.16f * _e439)) * sin((((_e417 * 0.55f) + (_e420 * 0.3f)) - (_e424 * 1.6f))))) + (0.12f * _e435)))) + (0.035f * _e435)) + (0.3f * _e415));
phi_3160_ = _e451;
if (_e303 > 0f) {
phi_3160_ = (_e451 * mix(1f, (0.45f + (_e363 * _e363)), _e303));
}
let _e458 = phi_3160_;
let _e461 = given.uOwn[7i];
let _e462 = (_e461 > 0f);
phi_3161_ = _e458;
if _e462 {
phi_3161_ = mix(_e458, sqrt(((_e458 * _e458) + (0.24f * (0.6f + (0.8f * _e365))))), _e461);
}
let _e471 = phi_3161_;
let _e472 = (_e461 < 0f);
phi_3162_ = _e471;
if _e472 {
phi_3162_ = mix(_e471, (smoothstep(0.66f, 0.74f, fract(((_e363 * 31.7f) + _e365))) * sqrt((((_e471 * _e471) * 2.2f) + 0.035f))), -(_e461));
}
let _e485 = phi_3162_;
let _e486 = (_e291 > 0f);
if _e486 {
let _e488 = at[1u];
let _e490 = NG[1u];
let _e492 = NG[1u];
let _e494 = at[1u];
let _e498 = id[0u];
let _e501 = id[0u];
let _e502 = NG[0u];
phi_3163_ = (_e485 * (((((smoothstep(-0.9f, -0.1f, _e488) * smoothstep((_e490 - 0.1f), (_e492 - 0.9f), _e494)) * step(-0.5f, _e498)) * step(_e501, (_e502 - 0.5f))) * 0.999f) + 0.001f));
} else {
let _e510 = id[0u];
let _e512 = id[0u];
let _e513 = NG[0u];
let _e518 = id[1u];
let _e521 = id[1u];
let _e522 = NG[1u];
phi_3163_ = (_e485 * (((((step(-0.5f, _e510) * step(_e512, (_e513 - 0.5f))) * step(-0.5f, _e518)) * step(_e521, (_e522 - 0.5f))) * 0.999f) + 0.001f));
}
let _e530 = phi_3163_;
phi_3166_ = _e530;
if (_e472 || _e486) {
phi_3166_ = max(_e530, 0.004f);
}
let _e534 = phi_3166_;
let _e535 = !(_e383);
phi_757_ = _e383;
if _e535 {
phi_757_ = (_e299 != 0f);
}
let _e538 = phi_757_;
phi_764_ = _e538;
if !(_e538) {
phi_764_ = (_e461 != 0f);
}
let _e542 = phi_764_;
phi_3168_ = _e534;
if _e542 {
if (_e534 > 0.5f) {
phi_3167_ = (0.5f + (0.32f * (1f - exp(((0.5f - _e534) * 3.125f)))));
} else {
phi_3167_ = _e534;
}
let _e551 = phi_3167_;
phi_3168_ = _e551;
}
let _e553 = phi_3168_;
let _e554 = (*g);
let _e555 = c_6;
let _e557 = ((_e554 - _e555) * _e302);
let _e559 = (_e553 * _e553);
let _e561 = (2f * _e553);
let _e562 = ((dot(_e557, _e557) - _e559) / _e561);
let _e564 = (_e557 / vec2(_e553));
phi_3172_ = _e562;
phi_3169_ = _e564;
if (_e306 < 0f) {
let _e566 = (_e557 * _e557);
let _e569 = sqrt((dot(_e566, _e566) + 0.00000001f));
phi_3172_ = mix(_e562, ((_e569 - (_e559 * 0.95f)) / _e561), _e307);
phi_3169_ = mix(_e564, ((_e557 * _e566) / vec2((_e569 * _e553))), vec2(_e307));
}
let _e581 = phi_3172_;
let _e583 = phi_3169_;
phi_861_ = _e383;
if _e535 {
phi_861_ = (_e299 != 0f);
}
let _e587 = phi_861_;
phi_868_ = _e587;
if !(_e587) {
phi_868_ = (_e461 != 0f);
}
let _e591 = phi_868_;
phi_3179_ = _e581;
if _e591 {
let _e592 = (*g);
phi_3179_ = (_e581 + (1.6f * smoothstep(0.8f, 1.5f, length(((_e592 - _e350) - vec2<f32>(0.5f, 0.5f))))));
}
let _e600 = phi_3179_;
let _e601 = m[3u];
if (_e601 > 0.004f) {
let _e604 = m[3u];
phi_3173_ = (_e354.xyz / vec3(_e604));
} else {
phi_3173_ = vec3<f32>(0.55f, 0.6f, 0.66f);
}
let _e608 = phi_3173_;
phi_907_ = _e462;
if !(_e462) {
let _e612 = given.uOwn[3i];
phi_907_ = (_e612 != 0f);
}
let _e615 = phi_907_;
phi_3175_ = _e608;
if _e615 {
let _e618 = given.uKind[0i];
let _e621 = given.uKind[1i];
let _e627 = given.uOwn[3i];
let _e631 = m[3u];
phi_3175_ = mix(_e608, mix(_e618, _e621, vec3(_e365)), vec3(((max(max(_e461, 0f), abs(_e627)) * 0.7f) * smoothstep(0.1f, 0f, _e631))));
}
let _e637 = phi_3175_;
let _e642 = given.uKind[4i];
if (_e600 < _e342) {
phi_3289_ = _e342;
phi_3288_ = _e600;
} else {
phi_3289_ = min(_e340, _e600);
phi_3288_ = _e342;
}
let _e651 = phi_3289_;
let _e653 = phi_3288_;
let _e658 = clamp((0.5f + ((0.5f * (_e600 - _e338)) / _e310)), 0f, 1f);
let _e664 = (*grad_1);
(*grad_1) = mix((_e583 * _e302), _e664, vec2(_e658));
let _e667 = (*hue_2);
(*hue_2) = mix(mix((pow(_e637, vec3<f32>(1.5f, 1.5f, 1.5f)) * 1.25f), (_e642 * 1.3f), vec3(clamp((_e415 * 0.7f), 0f, 1f))), _e667, vec3(_e658));
let _e670 = (*rad);
(*rad) = mix(_e553, _e670, _e658);
let _e673 = (*loud_2);
(*loud_2) = mix((_e362 + _e415), _e673, _e658);
local_8 = (mix(_e600, _e338, _e658) - ((_e310 * _e658) * (1f - _e658)));
local_9 = _e651;
local_10 = _e653;
continue;
} else {
break;
}
continuing {
let _e718 = local_8;
phi_3234_ = _e718;
let _e721 = local_9;
phi_3214_ = _e721;
let _e724 = local_10;
phi_3196_ = _e724;
phi_3158_ = (_e344 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e708 = local_5;
phi_3156_ = _e708;
let _e711 = local_6;
phi_3155_ = _e711;
let _e714 = local_7;
phi_3154_ = _e714;
phi_3153_ = (_e335 + 1i);
}
}
let _e752 = local_11;
phi_3157_ = _e752;
if (_e306 > 0f) {
let _e679 = local;
let _e680 = (_e679 + 0.085f);
let _e684 = (*grad_1);
(*grad_1) = (_e684 * mix(1f, clamp((_e680 * 16.666668f), -1f, 1f), _e306));
let _e689 = local_1;
let _e691 = local_2;
let _e696 = local_3;
let _e700 = local_4;
let _e702 = (*rad);
(*rad) = mix(_e702, 0.16f, _e306);
phi_3157_ = mix(_e700, min((abs(_e680) - 0.085f), max(_e696, ((0.5f * (_e689 - _e691)) - 0.068f))), _e306);
}
let _e705 = phi_3157_;
return _e705;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e273 = (*light);
(*light) = max(_e273, vec3<f32>(0f, 0f, 0f));
let _e275 = (*light);
let _e276 = (*light);
let _e280 = (*light);
(*light) = ((_e275 * (vec3<f32>(1f, 1f, 1f) + (_e276 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e280));
let _e283 = (*light);
return pow(_e283, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e273 = (*a);
let _e274 = cos(_e273);
let _e275 = (*a);
let _e276 = sin(_e275);
return mat2x2<f32>(vec2<f32>(_e274, -(_e276)), vec2<f32>(_e276, _e274));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_16: vec2<f32>;
var param_17: f32;
var phi_3152_: f32;
var phi_3151_: f32;
var phi_3150_: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
phi_3152_ = 0.5f;
phi_3151_ = 0f;
phi_3150_ = 0i;
loop {
let _e276 = phi_3152_;
let _e278 = phi_3151_;
let _e280 = phi_3150_;
local_12 = _e278;
if (_e280 < 5i) {
let _e282 = (*p_4);
param_16 = _e282;
let _e283 = noise_f((&param_16));
param_17 = 0.5f;
let _e286 = rot_f((&param_17));
let _e287 = (*p_4);
(*p_4) = (((_e286 * _e287) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_13 = (_e276 * 0.5f);
local_14 = (_e278 + (_e276 * _e283));
continue;
} else {
break;
}
continuing {
let _e297 = local_13;
phi_3152_ = _e297;
let _e300 = local_14;
phi_3151_ = _e300;
phi_3150_ = (_e280 + 1i);
}
}
let _e294 = local_12;
return _e294;
}
fn ground_f(w_1: ptr<function, vec2<f32>>, p_5: ptr<function, vec2<f32>>, far: ptr<function, f32>) -> vec3<f32> {
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var phi_3291_: vec3<f32>;
var phi_3290_: vec3<f32>;
let _e280 = given.uOwn[3i];
let _e281 = max(_e280, 0f);
let _e283 = max(-(_e280), 0f);
let _e284 = (*p_5);
let _e286 = (*p_5);
let _e288 = dot((_e284 - vec2<f32>(-0.35f, 0.3f)), (_e286 - vec2<f32>(-0.35f, 0.3f)));
let _e295 = given.uLevel;
let _e297 = ((0.55f + (0.75f * exp((_e288 * -1.1f)))) + (0.12f * _e295));
phi_3291_ = vec3<f32>(0f, 0f, 0f);
if (_e281 > 0f) {
let _e301 = (*w_1);
param_18 = (_e301 * 9f);
let _e303 = noise_f((&param_18));
let _e306 = (*far);
phi_3291_ = (((vec3<f32>(1.14f, 1.08f, 1f) * _e281) * _e297) * mix((0.94f + (0.1f * _e303)), 1f, clamp(_e306, 0f, 1f)));
}
let _e311 = phi_3291_;
phi_3290_ = _e311;
if (_e283 > 0f) {
let _e313 = (*w_1);
param_19 = (_e313 * vec2<f32>(0.35f, 0.6f));
let _e315 = fbm_f((&param_19));
let _e316 = (*w_1);
param_20 = (_e316 * 7f);
let _e318 = noise_f((&param_20));
let _e319 = (*far);
let _e324 = given.uKind[0i];
phi_3290_ = ((((((vec3<f32>(0.1f, 0.1f, 0.1f) + ((_e324 * _e324) * 0.75f)) * _e283) * (0.25f + (0.9f * _e315))) * (0.7f + (0.6f * mix(_e318, 0.5f, clamp(_e319, 0f, 1f))))) * _e297) * 0.85f);
}
let _e338 = phi_3290_;
return _e338;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: vec3<f32>;
var q_1: vec3<f32>;
var g_1: vec2<f32>;
var grad_2: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var n_1: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: vec3<f32>;
var q_2: vec3<f32>;
var w_2: vec2<f32>;
var g_2: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: f32;
var param_75: f32;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var phi_3300_: vec3<f32>;
var phi_3301_: vec3<f32>;
var phi_1961_: bool;
var phi_2193_: bool;
var phi_2428_: bool;
let _e344 = given.uOwn[0i];
meMany = exp2((_e344 * select(1.4f, 0.9f, (_e344 > 0f))));
let _e350 = given.uVar;
if (_e350 < 0.5f) {
let _e352 = meMany;
NG = (vec2<f32>(30f, 18f) * _e352);
let _e355 = given.uHits;
let _e360 = meMany;
ringAt = ((13f * (1f - clamp((_e355 * 1.3f), 0f, 1f))) * _e360);
let _e362 = meMany;
let _e363 = (0.1f / _e362);
let _e365 = given.uTime;
ro = vec3<f32>((0.25f * sin((_e365 * 0.11f))), (1.9f + (0.08f * sin((_e365 * 0.17f)))), -1.55f);
let _e376 = given.uOwn[5i];
phi_3300_ = vec3<f32>(0f, -0.2f, 0.74f);
if (_e376 > 0f) {
let _e378 = ro;
let _e380 = ro[0u];
let _e382 = vec3(_e376);
ro = mix(_e378, vec3<f32>(_e380, 0.62f, -1.15f), _e382);
phi_3300_ = mix(vec3<f32>(0f, -0.2f, 0.74f), vec3<f32>(0f, -0.12f, 0.74f), _e382);
}
let _e386 = phi_3300_;
phi_3301_ = _e386;
if (_e376 < 0f) {
let _e388 = ro;
let _e390 = vec3(-(_e376));
ro = mix(_e388, vec3<f32>(0f, 2.75f, 0.55f), _e390);
phi_3301_ = mix(_e386, vec3<f32>(0f, 0f, 0.88f), _e390);
}
let _e394 = phi_3301_;
let _e395 = ro;
let _e397 = normalize((_e394 - _e395));
let _e399 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e397));
let _e403 = (*p_6)[0u];
let _e407 = (*p_6)[1u];
let _e410 = normalize((((_e397 * 1.8f) + (_e399 * _e403)) + (cross(_e397, _e399) * _e407)));
rd = _e410;
let _e412 = rd[1u];
if (_e412 > -0.01f) {
let _e416 = given.uOwn[3i];
if (_e416 == 0f) {
return vec3<f32>(0f, 0f, 0f);
}
param_21 = vec2<f32>(0f, 0f);
let _e418 = (*p_6);
param_22 = _e418;
param_23 = 1f;
let _e419 = ground_f((&param_21), (&param_22), (&param_23));
param_24 = ((_e419 * mix(0.55f, 0.75f, max(_e416, 0f))) * 1.25f);
let _e424 = screenOf_f((&param_24));
return _e424;
}
let _e426 = ro[1u];
let _e428 = rd[1u];
let _e429 = (-(_e426) / _e428);
let _e430 = ro;
let _e432 = (_e430 + (_e410 * _e429));
q_1 = _e432;
let _e434 = q_1[0u];
let _e437 = NG[0u];
let _e441 = q_1[2u];
let _e444 = vec2<f32>(((_e434 / _e363) + (0.5f * _e437)), ((1.8f - _e441) / _e363));
g_1 = _e444;
param_25 = _e444;
let _e445 = liquid_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
let _e446 = param_26;
grad_2 = _e446;
let _e447 = param_27;
let _e448 = param_28;
let _e449 = param_29;
let _e450 = fwidth(_e444);
let _e452 = (length(_e450) * 0.7f);
let _e455 = max((_e429 - 2f), 0f);
let _e460 = g_1[1u];
let _e464 = g_1[0u];
let _e467 = NG[0u];
let _e469 = NG[0u];
let _e470 = g_1[0u];
let _e472 = (((exp((_e455 * -0.35f)) * smoothstep(-4f, 0.5f, _e460)) * smoothstep(-5f, 0f, _e464)) * smoothstep((_e467 + 5f), _e469, _e470));
let _e474 = smoothstep((_e452 + 0.002f), (-0.002f - _e452), _e445);
let _e480 = sqrt((((2f * max(-(_e445), 0f)) * _e448) + 0.00001f));
let _e483 = (1f + ((_e480 * _e480) * 5.6689343f));
let _e486 = pow(_e483, -1.5f);
let _e488 = grad_2[0u];
let _e493 = grad_2[1u];
let _e498 = normalize(vec3<f32>(((_e488 * _e448) * _e486), ((_e480 / sqrt(_e483)) + 0.02f), ((-(_e493) * _e448) * _e486)));
n_1 = _e498;
param_30 = reflect(_e410, _e498);
param_31 = _e447;
param_32 = _e449;
let _e507 = room_f((&param_30), (&param_31), (&param_32));
let _e514 = (((_e507 * (0.55f + (0.45f * pow((1f - clamp(dot(_e498, -(_e410)), 0f, 1f)), 3f)))) * mix(vec3<f32>(1f, 1f, 1f), _e447, vec3<f32>(0.45f, 0.45f, 0.45f))) + (((_e447 * _e449) * _e449) * 0.25f));
let _e520 = max(_e445, 0f);
let _e524 = ((_e447 * (0.02f + ((0.3f * _e449) * _e449))) * exp((_e520 * -6f)));
let _e527 = ((_e514 * _e474) + (_e524 * (1f - _e474)));
let _e530 = given.uOwn[3i];
let _e531 = (_e530 != 0f);
phi_1961_ = _e531;
if !(_e531) {
let _e535 = given.uOwn[4i];
phi_1961_ = (_e535 != 0f);
}
let _e538 = phi_1961_;
if _e538 {
let _e540 = (_e432.xz * vec2<f32>(10f, 10f));
let _e541 = smoothstep(2f, 5f, _e429);
let _e542 = g_1[1u];
let _e544 = g_1[0u];
let _e547 = NG[0u];
let _e549 = NG[0u];
let _e551 = g_1[0u];
let _e555 = NG[1u];
let _e557 = NG[1u];
let _e559 = g_1[1u];
param_33 = _e540;
let _e562 = (*p_6);
param_34 = _e562;
param_35 = _e541;
let _e563 = ground_f((&param_33), (&param_34), (&param_35));
let _e565 = n_1[0u];
let _e567 = n_1[2u];
let _e570 = n_1[1u];
let _e574 = rd[0u];
let _e576 = rd[2u];
let _e578 = rd[1u];
param_36 = _e514;
param_37 = _e563;
param_38 = _e444;
let _e580 = (*p_6);
param_39 = _e580;
param_40 = _e445;
let _e581 = grad_2;
param_41 = _e581;
param_42 = normalize(vec3<f32>(_e565, -(_e567), _e570));
param_43 = vec3<f32>(_e574, -(_e576), _e578);
param_44 = _e480;
param_45 = _e474;
param_46 = _e447;
param_47 = _e449;
param_48 = _e524;
let _e582 = stuff_f((&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
let _e585 = abs(_e530);
param_49 = _e540;
let _e588 = (*p_6);
param_50 = _e588;
param_51 = 1f;
let _e589 = ground_f((&param_49), (&param_50), (&param_51));
let _e598 = given.uOwn[4i];
param_52 = (mix((_e527 * _e472), mix((mix(_e563, _e582, vec3((((smoothstep(-1f, 0.4f, _e542) * smoothstep(-1f, 0.4f, _e544)) * smoothstep((_e547 + 1f), (_e549 - 0.4f), _e551)) * smoothstep((_e555 + 1f), (_e557 - 0.4f), _e559)))) * mix(_e472, 1f, _e585)), (_e589 * mix(0.55f, 0.75f, max(_e530, 0f))), vec3(_e541)), vec3(max(_e585, abs(_e598)))) * 1.25f);
let _e604 = screenOf_f((&param_52));
return _e604;
}
param_53 = ((_e527 * _e472) * 1.25f);
let _e607 = screenOf_f((&param_53));
return _e607;
}
let _e608 = meMany;
NG = (vec2<f32>(36f, 20f) * _e608);
let _e611 = given.uHits;
let _e616 = meMany;
ringAt = ((15f * (1f - clamp((_e611 * 1.3f), 0f, 1f))) * _e616);
let _e619 = given.uTime;
let _e626 = given.uOwn[5i];
let _e627 = max(_e626, 0f);
let _e631 = max(-(_e626), 0f);
let _e633 = (((0.55f + (0.07f * sin((_e619 * 0.13f)))) + (0.36f * _e627)) - (0.55f * _e631));
let _e638 = vec3<f32>(0f, 0f, ((-1.5f + (0.28f * _e631)) + (0.42f * _e627)));
let _e639 = (*p_6);
let _e643 = normalize(vec3<f32>(_e639.x, _e639.y, 1.5f));
let _e644 = sin(_e633);
let _e645 = cos(_e633);
let _e647 = vec3<f32>(_e644, 0f, -(_e645));
let _e649 = (_e626 > 0f);
phi_2193_ = _e649;
if _e649 {
phi_2193_ = (dot(_e643, _e647) > -0.03f);
}
let _e653 = phi_2193_;
if _e653 {
param_54 = vec2<f32>(0f, 0f);
let _e654 = (*p_6);
param_55 = _e654;
param_56 = 1f;
let _e655 = ground_f((&param_54), (&param_55), (&param_56));
param_57 = (_e655 * 1.35f);
let _e657 = screenOf_f((&param_57));
return _e657;
}
let _e661 = (dot((vec3<f32>(0.07f, 0f, 0f) - _e638), _e647) / dot(_e643, _e647));
let _e664 = ((_e638 + (_e643 * _e661)) - vec3<f32>(0.07f, 0f, 0f));
q_2 = _e664;
let _e667 = q_2[1u];
let _e668 = vec2<f32>(dot(_e664, vec3<f32>(_e645, 0f, _e644)), _e667);
w_2 = _e668;
let _e670 = NG[1u];
let _e671 = (0.78f / _e670);
let _e673 = w_2[0u];
let _e676 = NG[0u];
let _e679 = NG[1u];
let _e682 = w_2[1u];
let _e685 = vec2<f32>(((_e673 / _e671) + (0.5f * _e676)), ((0.5f * _e679) - (_e682 / _e671)));
g_2 = _e685;
param_58 = _e685;
let _e686 = liquid_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62));
let _e687 = param_59;
grad_2 = _e687;
let _e688 = param_60;
let _e689 = param_61;
let _e690 = param_62;
let _e691 = fwidth(_e685);
let _e693 = (length(_e691) * 0.7f);
let _e696 = smoothstep((_e693 + 0.002f), (-0.002f - _e693), _e686);
let _e702 = sqrt((((2f * max(-(_e686), 0f)) * _e689) + 0.00001f));
let _e705 = mix(_e688, ((_e688 * vec3<f32>(1.25f, 0.95f, 0.7f)) + vec3<f32>(0.08f, 0.02f, 0f)), vec3<f32>(0.4f, 0.4f, 0.4f));
let _e719 = (_e687 * _e689);
let _e720 = (_e702 + 0.05f);
let _e726 = clamp(dot(normalize(vec3<f32>(_e719.x, _e719.y, _e720)), vec3<f32>(-0.4504281f, -0.6005708f, 0.6606279f)), 0f, 1f);
let _e742 = max(_e686, 0f);
let _e746 = ((_e705 * (0.03f + ((0.75f * _e690) * _e690))) * exp((_e742 * -3.2f)));
let _e749 = (((((((_e705 * _e705) * (0.05f + (0.26f * _e690))) + (((_e705 + vec3<f32>(0.22f, 0.22f, 0.22f)) * exp((_e702 * -7f))) * (0.45f + (2f * _e690)))) * _e696) * (0.75f + (0.5f * _e726))) + (((vec3<f32>(1f, 0.92f, 0.82f) * pow(_e726, 30f)) * _e696) * (0.2f + (0.5f * _e690)))) + (_e746 * (1f - _e696)));
let _e751 = max((_e661 - 1.2f), 0f);
let _e756 = g_2[0u];
let _e759 = NG[0u];
let _e761 = NG[0u];
let _e763 = g_2[0u];
let _e767 = g_2[1u];
let _e770 = NG[1u];
let _e772 = NG[1u];
let _e774 = g_2[1u];
let _e776 = ((((exp((_e751 * -0.55f)) * smoothstep(-3f, 0.5f, _e756)) * smoothstep((_e759 + 3f), (_e761 - 0.5f), _e763)) * smoothstep(-2f, 0.5f, _e767)) * smoothstep((_e770 + 2f), (_e772 - 0.5f), _e774));
let _e779 = given.uOwn[3i];
let _e780 = (_e779 != 0f);
phi_2428_ = _e780;
if !(_e780) {
let _e784 = given.uOwn[4i];
phi_2428_ = (_e784 != 0f);
}
let _e787 = phi_2428_;
if _e787 {
let _e789 = g_2[1u];
let _e791 = g_2[0u];
let _e794 = NG[0u];
let _e796 = NG[0u];
let _e798 = g_2[0u];
let _e801 = NG[1u];
let _e803 = NG[1u];
let _e805 = g_2[1u];
param_63 = (_e668 * vec2<f32>(25.641026f, 25.641026f));
let _e809 = (*p_6);
param_64 = _e809;
param_65 = smoothstep(1.5f, 4f, _e661);
let _e810 = ground_f((&param_63), (&param_64), (&param_65));
let _e811 = grad_2;
let _e812 = (_e811 * _e689);
param_66 = _e749;
param_67 = _e810;
param_68 = _e685;
let _e817 = (*p_6);
param_69 = _e817;
param_70 = _e686;
param_71 = _e811;
param_72 = normalize(vec3<f32>(_e812.x, _e812.y, _e720));
param_73 = vec3<f32>(0f, 0f, -1f);
param_74 = _e702;
param_75 = _e696;
param_76 = _e688;
param_77 = _e690;
param_78 = _e746;
let _e818 = stuff_f((&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
let _e821 = abs(_e779);
let _e829 = given.uOwn[4i];
param_79 = mix(((_e749 * _e776) * 1.5f), ((mix(_e810, _e818, vec3((((smoothstep(-1f, 0.4f, _e789) * smoothstep(-1f, 0.4f, _e791)) * smoothstep((_e794 + 1f), (_e796 - 0.4f), _e798)) * smoothstep((_e801 + 1f), (_e803 - 0.4f), _e805)))) * mix(_e776, 1f, _e821)) * 1.35f), vec3(max(_e821, abs(_e829))));
let _e834 = screenOf_f((&param_79));
return _e834;
}
param_80 = ((_e749 * _e776) * 1.5f);
let _e837 = screenOf_f((&param_80));
return _e837;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_81: f32;
var phi_3307_: f32;
let _e276 = given.uStand[0u];
param_81 = _e276;
let _e277 = rot_f((&param_81));
let _e278 = (*p_7);
(*p_7) = (_e277 * _e278);
let _e282 = given.uBend[0u];
if (_e282 > 1.5f) {
let _e284 = (6.2831855f / _e282);
let _e285 = (*p_7);
let _e286 = length(_e285);
if (_e286 > 0.00001f) {
let _e289 = (*p_7)[1u];
let _e291 = (*p_7)[0u];
phi_3307_ = atan2(_e289, _e291);
} else {
phi_3307_ = 0f;
}
let _e294 = phi_3307_;
let _e301 = abs(((_e294 - (floor((_e294 / _e284)) * _e284)) - (3.1415927f / _e282)));
(*p_7) = (vec2<f32>(cos(_e301), sin(_e301)) * _e286);
}
let _e308 = given.uBend[1u];
let _e310 = (*p_7);
let _e311 = (*p_7);
let _e316 = (*p_7);
(*p_7) = (_e316 * max(0.2f, (1f + ((0.55f * _e308) * dot(_e310, _e311)))));
let _e320 = given.uBend[2u];
let _e323 = (*p_7)[1u];
let _e326 = given.uTime;
let _e330 = (*p_7)[1u];
let _e338 = (*p_7)[0u];
let _e343 = (*p_7)[0u];
let _e352 = (*p_7);
(*p_7) = (_e352 + (vec2<f32>((sin(((_e323 * 9f) + (_e326 * 0.53f))) + (0.6f * sin(((_e330 * 21f) - (_e326 * 0.71f))))), (sin(((_e338 * 8f) - (_e326 * 0.47f))) + (0.6f * sin(((_e343 * 19f) + (_e326 * 0.67f)))))) * (0.02f * _e320)));
let _e354 = (*p_7);
let _e357 = given.uStand[3u];
let _e361 = given.uStand;
return ((_e354 / vec2(_e357)) + _e361.yz);
}
fn main_1() {
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: vec2<f32>;
var phi_3148_: vec2<f32>;
var phi_3149_: vec3<f32>;
let _e281 = gl_FragCoord_1[0u];
let _e284 = given.uRes[1u];
let _e286 = gl_FragCoord_1[1u];
let _e288 = gl_FragCoord_1;
let _e293 = vec4<f32>(_e281, (_e284 - _e286), _e288.z, _e288.w).xy;
let _e295 = given.uRes;
let _e299 = ((_e293 - (_e295 * 0.5f)) / vec2(_e284));
let _e301 = given.uSize;
let _e304 = (_e299 / vec2((0.5f + _e301)));
let _e306 = given.uWorld;
let _e307 = (_e306 > 0.5f);
phi_3148_ = _e304;
if _e307 {
param_82 = _e304;
let _e308 = worldStand_f((&param_82));
phi_3148_ = _e308;
}
let _e310 = phi_3148_;
param_83 = _e310;
let _e311 = render_f((&param_83));
let _e312 = max(_e311, vec3<f32>(0f, 0f, 0f));
phi_3149_ = _e312;
if _e307 {
param_84 = _e312;
param_85 = _e299;
let _e313 = worldColour_f((&param_84), (&param_85));
phi_3149_ = _e313;
}
let _e315 = phi_3149_;
param_86 = _e315;
let _e317 = given.uHue;
param_87 = _e317;
let _e318 = hueShift_f((&param_86), (&param_87));
param_88 = _e318;
let _e319 = grade_f((&param_88));
let _e321 = given.uTime;
param_89 = (_e293 + vec2((fract(_e321) * 91.7f)));
let _e326 = hash21_f((&param_89));
let _e331 = clamp((_e319 + vec3(((_e326 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e331.x, _e331.y, _e331.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
