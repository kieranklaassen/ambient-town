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
var<private> fiLit: f32;
var<private> fiP: array<vec3<f32>, 6>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e385 = (*p);
(*p) = fract((_e385 * vec2<f32>(105.354f, 406.228f)));
let _e388 = (*p);
let _e389 = (*p);
let _e392 = (*p);
(*p) = (_e392 + vec2(dot(_e388, (_e389 + vec2<f32>(47.04f, 47.04f)))));
let _e396 = (*p)[0u];
let _e398 = (*p)[1u];
return fract((_e396 * _e398));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e385 = (*c);
let _e393 = (*c)[2u];
let _e397 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e385.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e397)) * _e393);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e387 = (*c_1);
let _e392 = (*c_1);
let _e398 = (*c_1)[2u];
let _e400 = (*c_1)[1u];
let _e403 = mix(vec4<f32>(_e387.z, _e387.y, -1f, 0.6666667f), vec4<f32>(_e392.y, _e392.z, 0f, -0.33333334f), vec4(step(_e398, _e400)));
q = _e403;
let _e406 = (*c_1)[0u];
let _e411 = (*c_1)[0u];
let _e416 = q[0u];
let _e417 = (*c_1)[0u];
r = mix(vec4<f32>(_e403.x, _e403.y, _e403.w, _e406), vec4<f32>(_e411, _e403.y, _e403.z, _e403.x), vec4(step(_e416, _e417)));
let _e422 = r[0u];
let _e424 = r[3u];
let _e426 = r[1u];
let _e428 = (_e422 - min(_e424, _e426));
let _e430 = r[2u];
let _e431 = r[3u];
let _e432 = r[1u];
let _e439 = r[0u];
let _e442 = r[0u];
return vec3<f32>(abs((_e430 + ((_e431 - _e432) / ((6f * _e428) + 0.000001f)))), (_e428 / (_e439 + 0.000001f)), _e442);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4663_: bool;
let _e389 = given.uCalm;
let _e390 = (_e389 <= 0f);
phi_4663_ = _e390;
if _e390 {
let _e392 = given.uPull;
phi_4663_ = (_e392 <= 0f);
}
let _e395 = phi_4663_;
if _e395 {
let _e396 = (*c_2);
return _e396;
}
let _e397 = (*c_2);
param = _e397;
let _e398 = gradeToHsv_f((&param));
h = _e398;
let _e400 = given.uArcMid;
let _e402 = given.uArcWide;
let _e404 = h[0u];
let _e412 = h[1u];
let _e415 = h[2u];
param_1 = vec3<f32>(fract((_e400 + (_e402 * sin((6.2831855f * (_e404 - 0.32f)))))), (_e412 * 0.9f), _e415);
let _e417 = gradeToRgb_f((&param_1));
let _e418 = (*c_2);
let _e420 = given.uPull;
(*c_2) = mix(_e418, _e417, vec3(_e420));
let _e423 = (*c_2);
let _e425 = (*c_2);
(*c_2) = mix(_e425, vec3(dot(_e423, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e389));
let _e429 = min(_e389, 0.5f);
let _e430 = (*c_2);
return ((_e430 * (1f - (0.2f * _e429))) + vec3((0.024f * _e429)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e386 = (*turn);
let _e387 = (_e386 * 6.2831855f);
let _e388 = cos(_e387);
let _e389 = (*c_3);
let _e391 = (*c_3);
let _e396 = (*c_3);
return (((_e389 * _e388) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e391) * sin(_e387))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e396)) * (1f - _e388)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e385 = (*c_4);
return dot(_e385, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5364_: f32;
var phi_5365_: vec3<f32>;
var phi_5366_: f32;
let _e389 = (*c_5);
let _e393 = given.uTouch[0u];
(*c_5) = (min(_e389, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e393)));
let _e397 = (*c_5);
let _e400 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e397, vec3((1f + (select(1.1f, 0.7f, (_e400 < 0f)) * _e400)))), vec3<f32>(0f, 0f, 0f));
let _e408 = (*c_5);
param_2 = _e408;
let _e409 = worldLight_f((&param_2));
let _e412 = given.uTouch[3u];
phi_5364_ = _e409;
if (_e412 > 0f) {
let _e414 = (*c_5);
(*c_5) = max((_e414 + vec3((_e412 * (1f - (2f * min(_e409, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e422 = (*c_5);
param_3 = _e422;
let _e423 = worldLight_f((&param_3));
phi_5364_ = _e423;
}
let _e425 = phi_5364_;
let _e427 = given.uToned;
if (_e427 > 0f) {
let _e429 = clamp(_e425, 0f, 1f);
if (_e429 < 0.5f) {
let _e433 = given.uTones[0i];
let _e436 = given.uTones[1i];
phi_5365_ = mix(_e433, _e436, vec3(smoothstep(0f, 0.5f, _e429)));
} else {
let _e442 = given.uTones[1i];
let _e445 = given.uTones[2i];
phi_5365_ = mix(_e442, _e445, vec3(smoothstep(0.5f, 1f, _e429)));
}
let _e450 = phi_5365_;
let _e451 = (*c_5);
(*c_5) = mix(_e451, _e450, vec3(_e427));
}
let _e454 = (*c_5);
param_4 = _e454;
let _e455 = worldLight_f((&param_4));
let _e457 = (*c_5);
let _e460 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e455), _e457, vec3((1f + (select(1.2f, 1f, (_e460 < 0f)) * _e460)))), vec3<f32>(0f, 0f, 0f));
let _e470 = given.uMist[3u];
if (_e470 > 0f) {
let _e473 = (*p_1)[1u];
let _e475 = clamp((0.5f + _e473), 0f, 1f);
let _e477 = given.uMistFrom;
if (_e477 < 0f) {
phi_5366_ = mix(1f, (1f - _e475), -(_e477));
} else {
phi_5366_ = mix(1f, _e475, _e477);
}
let _e484 = phi_5366_;
let _e485 = (*c_5);
let _e487 = given.uMist;
(*c_5) = mix(_e485, _e487.xyz, vec3(clamp((_e470 * mix(1f, (1.4f * _e484), abs(_e477))), 0f, 1f)));
}
let _e496 = (*c_5);
let _e498 = given.uEdge;
let _e499 = (*p_1);
return (_e496 * (1f - (_e498 * smoothstep(0.3f, 1.05f, length((_e499 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fiBeyond_f(p_2: ptr<function, vec2<f32>>, pale: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e388 = given.uOwn[6i];
if (_e388 > 0f) {
let _e390 = (*pale);
let _e394 = given.uKind[1i];
let _e398 = given.uOwn[3i];
return mix((_e390 * 1.05f), (vec3<f32>(0.03f, 0.035f, 0.05f) + ((_e394 * 0.1f) * max(-(_e398), 0f))), vec3(abs(_e398)));
}
let _e406 = (*pale);
let _e407 = (*p_2);
let _e411 = (*p_2);
let _e413 = (*p_2);
let _e415 = dot((_e411 - vec2<f32>(0.2f, -0.25f)), (_e413 - vec2<f32>(0.2f, -0.25f)));
let _e424 = given.uOwn[3i];
return mix((_e406 * ((0.86f - (0.35f * dot(_e407, vec2<f32>(0.5f, -0.6f)))) - (0.35f * exp((_e415 * -9f))))), vec3<f32>(0.008f, 0.009f, 0.014f), vec3(abs(_e424)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e385 = (*a);
let _e386 = cos(_e385);
let _e387 = (*a);
let _e388 = sin(_e387);
return mat2x2<f32>(vec2<f32>(_e386, -(_e388)), vec2<f32>(_e388, _e386));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e390 = (*p_3);
let _e391 = floor(_e390);
let _e392 = (*p_3);
let _e393 = fract(_e392);
f = ((_e393 * _e393) * (vec2<f32>(3f, 3f) - (_e393 * 2f)));
param_5 = _e391;
let _e398 = hash21_f((&param_5));
param_6 = (_e391 + vec2<f32>(1f, 0f));
let _e400 = hash21_f((&param_6));
let _e402 = f[0u];
param_7 = (_e391 + vec2<f32>(0f, 1f));
let _e405 = hash21_f((&param_7));
param_8 = (_e391 + vec2<f32>(1f, 1f));
let _e407 = hash21_f((&param_8));
let _e408 = f[0u];
let _e411 = f[1u];
return mix(mix(_e398, _e400, _e402), mix(_e405, _e407, _e408), _e411);
}
fn fiNet_f(s: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e388 = (*s);
let _e389 = (*t);
let _e392 = (*t);
param_9 = (_e388 + (vec2<f32>(sin((_e389 * 0.011f)), cos((_e392 * 0.008f))) * 9f));
let _e398 = noise_f((&param_9));
let _e399 = (*s);
let _e401 = (*t);
let _e404 = (*t);
param_10 = (((_e399 * 1.7f) - (vec2<f32>(sin((_e401 * 0.009f)), cos((_e404 * 0.01f))) * 9f)) + vec2<f32>(25f, 25f));
let _e411 = noise_f((&param_10));
let _e416 = clamp((1f - (abs((_e398 - _e411)) * 2.4f)), 0f, 1f);
return ((_e416 * _e416) * _e416);
}
fn fiSlope_f(p_4: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec2<f32> {
let _e387 = (*p_4)[0u];
let _e390 = (*p_4)[1u];
let _e393 = (*t_1);
let _e397 = (*p_4)[0u];
let _e399 = (*p_4)[1u];
let _e402 = (*t_1);
let _e408 = (*p_4)[1u];
let _e410 = (*p_4)[0u];
let _e413 = (*t_1);
let _e417 = (*p_4)[1u];
let _e419 = (*p_4)[0u];
let _e422 = (*t_1);
return vec2<f32>((cos((((_e387 * 9f) + (4f * _e390)) + (_e393 * 0.5f))) + (0.7f * cos((((_e397 * 17f) - (11f * _e399)) - (_e402 * 0.6f))))), (cos((((_e408 * 8f) - (5f * _e410)) - (_e413 * 0.45f))) + (0.7f * cos((((_e417 * 19f) + (7f * _e419)) + (_e422 * 0.7f))))));
}
fn fiBack_f(q_1: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, r2_: ptr<function, f32>) -> vec2<f32> {
let _e387 = (*q_1);
let _e388 = (*c_6);
let _e389 = (_e387 - _e388);
let _e390 = (*c_6);
let _e391 = (*r2_);
return (_e390 + (_e389 * sqrt(max((1f - (_e391 / max(dot(_e389, _e389), 0.000001f))), 0f))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e385 = (*n);
return fract((sin((_e385 * 127.1f)) * 43758.547f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_332_: bool;
var phi_339_: bool;
var phi_346_: bool;
let _e386 = (*uv)[0u];
let _e387 = (_e386 < 0f);
phi_332_ = _e387;
if !(_e387) {
let _e389 = (*uv)[0u];
phi_332_ = (_e389 > 1f);
}
let _e392 = phi_332_;
phi_339_ = _e392;
if !(_e392) {
let _e395 = (*uv)[1u];
phi_339_ = (_e395 < 0f);
}
let _e398 = phi_339_;
phi_346_ = _e398;
if !(_e398) {
let _e401 = (*uv)[1u];
phi_346_ = (_e401 > 1f);
}
let _e404 = phi_346_;
if _e404 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e405 = (*uv);
let _e406 = textureSample(uMapT, uMapS, _e405);
return _e406;
}
fn fiWave_f(x: ptr<function, f32>) -> f32 {
let _e385 = (*x);
(*x) = (abs((fract(_e385) - 0.5f)) * 2f);
let _e390 = (*x);
let _e392 = (*x);
let _e394 = (*x);
return (1f - (((2f * _e390) * _e392) * (3f - (2f * _e394))));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e387 = (*p_5);
param_11 = _e387;
let _e388 = hash21_f((&param_11));
let _e389 = (*p_5);
param_12 = ((_e389 + vec2(_e388)) + vec2<f32>(17.3f, 17.3f));
let _e393 = hash21_f((&param_12));
return vec2<f32>(_e388, _e393);
}
fn fiDraw_f(q_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_13: f32;
let _e388 = given.uOwn[2i];
if (_e388 > 0f) {
let _e390 = (*q_2);
let _e391 = (_e390 - vec2<f32>(0.02f, -0.01f));
let _e393 = dot(_e391, _e391);
param_13 = ((5.2f * _e388) * exp((_e393 * -6f)));
let _e398 = rot_f((&param_13));
let _e401 = (*q_2);
(*q_2) = (_e401 + ((_e398 * _e391) - _e391));
} else {
let _e405 = (*q_2);
(*q_2) = (_e405 * (vec2<f32>(1f, 1f) + (vec2<f32>(0.66f, -0.75f) * _e388)));
}
let _e407 = (*q_2);
return _e407;
}
fn fiBleed_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e390 = (*p_6);
param_14 = (_e390 * 9f);
let _e392 = noise_f((&param_14));
let _e394 = (*p_6);
let _e397 = given.uOwn[5i];
let _e398 = (*p_6);
param_15 = ((_e398 * 60f) + vec2((6f * _e392)));
let _e402 = noise_f((&param_15));
let _e403 = (*p_6);
param_16 = ((_e403 * 60f) + vec2<f32>(31f, 31f));
let _e406 = noise_f((&param_16));
let _e410 = (*p_6);
param_17 = (_e410 * 170f);
let _e412 = noise_f((&param_17));
let _e413 = (*p_6);
param_18 = ((_e413 * 170f) + vec2<f32>(9f, 9f));
let _e416 = noise_f((&param_18));
return (_e394 - ((((vec2<f32>(_e402, _e406) - vec2<f32>(0.5f, 0.5f)) * 0.013f) + ((vec2<f32>(_e412, _e416) - vec2<f32>(0.5f, 0.5f)) * 0.009f)) * _e397));
}
fn fiMine_f() -> f32 {
let _e386 = given.uOwn[3i];
let _e390 = given.uOwn[4i];
let _e395 = given.uOwn[5i];
return max(max(abs(_e386), abs(_e390)), (0.8f * abs(_e395)));
}
fn fiGrind_f() {
var phi_5256_: i32;
let _e385 = given.uSpace;
let _e387 = (0.1f + (0.2f * _e385));
let _e390 = given.uKind[0i];
let _e393 = given.uDrone;
fiP[0i] = mix(mix(vec3<f32>(0.1f, 0.2f, 0.24f), _e390, vec3<f32>(0.16f, 0.16f, 0.16f)), vec3<f32>(0.88f, 0.845f, 0.765f), vec3((_e387 * (1f - _e393))));
let _e401 = given.uKind[1i];
let _e404 = given.uPad;
fiP[1i] = mix(mix(vec3<f32>(0.5f, 0.15f, 0.1f), _e401, vec3<f32>(0.14f, 0.14f, 0.14f)), vec3<f32>(0.88f, 0.845f, 0.765f), vec3((_e387 * (1f - _e404))));
let _e412 = given.uKind[2i];
let _e415 = given.uTexture;
fiP[2i] = mix(mix(vec3<f32>(0.72f, 0.5f, 0.22f), _e412, vec3<f32>(0.22f, 0.22f, 0.22f)), vec3<f32>(0.88f, 0.845f, 0.765f), vec3((_e387 * (1f - _e415))));
let _e423 = given.uKind[3i];
let _e426 = given.uPhrase;
fiP[3i] = mix(mix(vec3<f32>(0.42f, 0.45f, 0.37f), _e423, vec3<f32>(0.22f, 0.22f, 0.22f)), vec3<f32>(0.88f, 0.845f, 0.765f), vec3((_e387 * (1f - _e426))));
fiP[4i] = vec3<f32>(0.1f, 0.098f, 0.11f);
fiP[5i] = vec3<f32>(0.88f, 0.845f, 0.765f);
let _e434 = fiMine_f();
if (_e434 > 0f) {
phi_5256_ = 0i;
loop {
let _e437 = phi_5256_;
if (_e437 < 4i) {
let _e440 = fiP[_e437];
let _e443 = given.uKind[_e437];
let _e444 = fiMine_f();
fiP[_e437] = mix(_e440, _e443, vec3((0.8f * _e444)));
continue;
} else {
break;
}
continuing {
phi_5256_ = (_e437 + 1i);
}
}
}
let _e451 = given.uOwn[3i];
if (_e451 > 0f) {
let _e453 = vec3(_e451);
fiP[5i] = mix(vec3<f32>(0.88f, 0.845f, 0.765f), vec3<f32>(0.03f, 0.033f, 0.042f), _e453);
let _e455 = fiP[4i];
let _e458 = given.uKind[4i];
fiP[4i] = mix(_e455, (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e458 * 0.55f)), _e453);
}
if (_e451 < 0f) {
let _e466 = vec3(-(_e451));
fiP[5i] = mix(vec3<f32>(0.88f, 0.845f, 0.765f), ((_e390 * 0.8f) + vec3<f32>(0.08f, 0.08f, 0.08f)), _e466);
let _e468 = fiP[0i];
fiP[0i] = mix(_e468, vec3<f32>(0.88f, 0.845f, 0.765f), _e466);
}
return;
}
fn fiBath_f(p_7: ptr<function, vec2<f32>>, half: ptr<function, f32>) -> vec3<f32> {
var q_3: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var ha: vec2<f32>;
var h_1: vec2<f32>;
var param_22: vec2<f32>;
var at: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var j: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var phi_5260_: f32;
var phi_5258_: f32;
var phi_5270_: vec3<f32>;
var phi_5266_: f32;
var phi_5262_: f32;
var phi_5261_: i32;
var phi_5271_: f32;
var phi_5273_: f32;
var phi_5275_: f32;
var phi_5276_: f32;
var phi_5277_: f32;
var phi_5278_: f32;
var phi_5279_: f32;
var phi_5290_: f32;
var phi_5301_: vec3<f32>;
var phi_5304_: vec3<f32>;
var phi_5347_: vec3<f32>;
var phi_5318_: f32;
var local: f32;
var phi_5263_: vec3<f32>;
var phi_5267_: vec3<f32>;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
let _e408 = given.uTime;
let _e411 = given.uRes[1u];
let _e414 = given.uCue;
fiGrind_f();
let _e418 = (*p_7);
q_3 = _e418;
let _e421 = given.uOwn[5i];
let _e422 = (_e421 < 0f);
if _e422 {
let _e423 = q_3;
param_19 = _e423;
let _e424 = fiBleed_f((&param_19));
q_3 = _e424;
}
let _e427 = given.uOwn[2i];
if (_e427 != 0f) {
let _e429 = q_3;
param_20 = _e429;
let _e430 = fiDraw_f((&param_20));
q_3 = _e430;
}
let _e431 = q_3;
let _e432 = (*half);
let _e436 = (_e431 - vec2<f32>((_e432 * -0.22222224f), -0.14f));
let _e440 = given.uOwn[1i];
let _e445 = dot(_e436, _e436);
param_21 = ((3.6f * (1f - max(-(_e440), 0f))) * exp((_e445 * -30f)));
let _e450 = rot_f((&param_21));
q_3 = ((_e431 - _e436) + (_e450 * _e436));
let _e454 = q_3[0u];
let _e455 = smoothstep(-0.3f, 0.12f, _e454);
let _e456 = q_3[0u];
let _e465 = given.uOwn[0i];
let _e466 = (_e465 > 0f);
phi_5260_ = (abs((fract(((_e456 * 9.5f) + 0.2f)) - 0.5f)) * 2f);
if _e466 {
let _e467 = q_3[0u];
phi_5260_ = (abs((fract((((_e467 * 9.5f) * (1f + (0.9f * _e465))) + 0.2f)) - 0.5f)) * 2f);
}
let _e478 = phi_5260_;
if (_e440 > 0f) {
phi_5258_ = mix(_e455, 1.25f, _e440);
} else {
phi_5258_ = (_e455 * (1f + _e440));
}
let _e484 = phi_5258_;
let _e486 = given.uLow;
let _e494 = (1f - _e478);
let _e497 = q_3[0u];
let _e499 = (0.05f * _e408);
let _e505 = q_3[1u];
q_3[1u] = (_e505 + ((((((0.13f + (0.03f * _e486)) + (0.01f * sin((_e408 * 0.1f)))) * _e484) * _e494) * _e494) + (0.03f * sin(((_e497 * 5f) + _e499)))));
let _e508 = q_3[1u];
let _e512 = q_3[1u];
let _e514 = (0.04f * _e408);
let _e519 = q_3[0u];
q_3[0u] = (_e519 + (((0.13f * _e484) * sin((_e508 * 15f))) + (0.04f * sin(((_e512 * 6f) + _e514)))));
let _e522 = q_3[1u];
let _e524 = abs((_e522 - 0.05f));
let _e529 = q_3[0u];
q_3[0u] = (_e529 + ((0.14f * ((4f * _e414) * (1f - _e414))) * exp((_e524 * -14f))));
let _e531 = q_3[1u];
let _e533 = q_3[0u];
let _e541 = q_3[0u];
q_3[0u] = (_e541 + (0.012f * sin((((_e531 * 19f) + (2f * sin((_e533 * 9f)))) + _e499))));
let _e543 = q_3[0u];
let _e545 = q_3[1u];
let _e553 = q_3[1u];
q_3[1u] = (_e553 + (0.012f * sin((((_e543 * 23f) + (2f * sin((_e545 * 11f)))) - _e514))));
let _e555 = (*half);
ha = vec2<f32>((_e555 * -0.48888892f), 0.19f);
let _e561 = given.uOwn[6i];
if (_e561 < 0f) {
let _e565 = ha[0u];
ha[0u] = (_e565 - (0.2f * _e561));
}
let _e567 = q_3;
let _e568 = ha;
let _e569 = (_e567 - _e568);
let _e575 = (length(_e569) / (1f + (0.4f * max(-(_e561), 0f))));
let _e580 = given.uHits;
q_3 = (_e568 + (_e569 * (1f - (((1.4f * _e580) * (1f - _e580)) * exp(((-(_e575) * _e575) * 60f))))));
fiLit = 0f;
phi_5270_ = vec3<f32>(0f, 0f, 0f);
phi_5266_ = 1f;
phi_5262_ = 1f;
phi_5261_ = 0i;
loop {
let _e594 = phi_5270_;
let _e596 = phi_5266_;
let _e598 = phi_5262_;
let _e600 = phi_5261_;
local = _e598;
local_1 = _e596;
local_2 = _e594;
if (_e600 < 24i) {
let _e602 = f32(_e600);
let _e603 = (_e602 * 7f);
let _e607 = (_e603 - (floor((_e603 / 24f)) * 24f));
let _e609 = floor((_e607 * 0.16666667f));
let _e612 = vec2<f32>((_e607 - (6f * _e609)), _e609);
param_22 = (_e612 + vec2<f32>(2.3f, 2.3f));
let _e614 = hash22_f((&param_22));
h_1 = _e614;
let _e616 = (_e614 - vec2<f32>(0.5f, 0.5f));
at = (((_e612 - vec2<f32>(2.6f, 1.5f)) + (_e616 * 0.8f)) * vec2<f32>(0.32f, 0.29f));
let _e622 = h_1[0u];
param_23 = ((_e408 * 0.008f) + _e622);
let _e624 = fiWave_f((&param_23));
let _e627 = h_1[1u];
param_24 = ((_e408 * 0.007f) + _e627);
let _e629 = fiWave_f((&param_24));
let _e632 = at;
at = (_e632 + (vec2<f32>(_e624, _e629) * 0.015f));
if ((_e600 & 1i) == 0i) {
let _e637 = at[0u];
let _e641 = at[1u];
param_25 = vec2<f32>((0.5f + (_e637 * 0.55f)), (0.5f - _e641));
let _e644 = piece_f((&param_25));
phi_5271_ = _e644.w;
} else {
let _e650 = given.uBands[(_e600 >> u32(1i))];
phi_5271_ = (0.6f * _e650);
}
let _e653 = phi_5271_;
let _e660 = (_e600 - (i32(floor((f32(_e600) / f32(5i)))) * 5i));
let _e661 = h_1[0u];
let _e669 = h_1[0u];
param_26 = ((_e408 * 0.013f) + (_e669 * 5f));
let _e672 = fiWave_f((&param_26));
let _e678 = ((((0.07f + (0.1f * _e661)) + (0.002f * _e602)) * ((0.9f + (0.24f * _e653)) + (0.08f * _e672))) * select(1f, 0.82f, (_e660 == 4i)));
phi_5275_ = _e678;
if (_e465 != 0f) {
if _e466 {
phi_5273_ = (1f - (0.58f * _e465));
} else {
phi_5273_ = (1f - (0.75f * _e465));
}
let _e685 = phi_5273_;
phi_5275_ = (_e678 * _e685);
}
let _e688 = phi_5275_;
let _e691 = given.uOwn[7i];
let _e692 = (_e691 < 0f);
phi_5276_ = _e688;
if _e692 {
let _e693 = h_1[0u];
let _e695 = h_1[1u];
phi_5276_ = (_e688 * (mix(1f, (smoothstep(0.52f, 0.6f, fract(((_e693 * 13.7f) + (_e695 * 5.1f)))) * 1.15f), -(_e691)) + 0.0001f));
}
let _e706 = phi_5276_;
if _e692 {
phi_5277_ = smoothstep(0.004f, 0.012f, _e706);
} else {
phi_5277_ = 1f;
}
let _e709 = phi_5277_;
let _e710 = q_3;
let _e711 = at;
let _e712 = (_e710 - _e711);
let _e713 = length(_e712);
let _e714 = fwidth(_e713);
let _e716 = clamp(_e714, (0.5f / _e411), 0.02f);
let _e719 = given.uOwn[4i];
phi_5278_ = _e716;
if (_e719 < 0f) {
phi_5278_ = mix(_e716, 0.003f, -(_e719));
}
let _e724 = phi_5278_;
phi_5279_ = _e724;
if _e422 {
phi_5279_ = (_e724 - (0.007f * _e421));
}
let _e728 = phi_5279_;
let _e730 = (_e713 - _e706);
let _e733 = ((1f - smoothstep(-(_e728), _e728, _e730)) * _e596);
phi_5290_ = _e733;
if _e692 {
phi_5290_ = (_e733 * _e709);
}
let _e736 = phi_5290_;
phi_5347_ = _e594;
phi_5318_ = _e596;
if (_e736 > 0.002f) {
let _e742 = (length((_e712 + (_e616 * (0.22f * _e713)))) / _e706);
let _e749 = (length((_e712 - ((_e614.yx - vec2<f32>(0.5f, 0.5f)) * (_e706 * 0.3f)))) / _e706);
let _e750 = (_e728 / _e706);
let _e752 = fiP[_e660];
let _e757 = fiP[5i];
let _e758 = -(_e750);
let _e761 = h_1[1u];
let _e763 = h_1[1u];
let _e771 = h_1[1u];
let _e774 = ((_e660 + 1i) + i32((_e771 * 3f)));
let _e783 = fiP[(_e774 - (i32(floor((f32(_e774) / f32(5i)))) * 5i))];
let _e784 = h_1[0u];
let _e792 = fiP[5i];
let _e793 = h_1[0u];
let _e800 = mix(mix(mix((_e752 * (0.82f + (0.26f * _e742))), _e757, vec3((1f - smoothstep(_e758, _e750, (abs((_e742 - 0.82f)) - ((0.1f * _e761) * _e763)))))), _e783, vec3(((1f - smoothstep(_e758, _e750, (_e749 - (0.75f * _e784)))) * 0.9f))), _e792, vec3((1f - smoothstep(_e758, _e750, (_e749 - (0.4f * (_e793 - 0.35f)))))));
phi_5301_ = _e800;
if (_e719 > 0f) {
let _e803 = h_1[0u];
let _e808 = h_1[1u];
let _e809 = (((_e742 * _e742) * (3f + floor((5f * _e803)))) + _e808);
let _e810 = floor(_e809);
let _e815 = (_e602 * 3f);
param_27 = (_e810 + _e815);
let _e817 = hash11_f((&param_27));
let _e821 = fiP[i32((5.99f * _e817))];
param_28 = ((_e810 - 1f) + _e815);
let _e824 = hash11_f((&param_28));
let _e828 = fiP[i32((5.99f * _e824))];
phi_5301_ = mix(_e800, (mix(_e828, _e821, vec3(smoothstep(0f, clamp(((_e742 * 12f) * _e750), 0.02f, 0.5f), (_e809 - _e810)))) * (0.9f + (0.2f * _e653))), vec3(_e719));
}
let _e839 = phi_5301_;
phi_5304_ = _e839;
if (_e421 > 0f) {
let _e845 = clamp((_e742 * _e742), 0f, 1f);
phi_5304_ = ((_e839 * (1f + (_e421 * ((((0.75f * dot((_e712 / vec2(max(_e713, 0.0001f))), vec2<f32>(-0.6f, 0.8f))) * _e845) - ((0.25f * _e845) * _e845)) + 0.12f)))) + vec3(((_e421 * 0.5f) * (1f - smoothstep(0.04f, 0.24f, length(((_e712 / vec2(_e706)) - vec2<f32>(-0.3f, 0.4f))))))));
}
let _e867 = phi_5304_;
phi_5347_ = (_e594 + (_e867 * _e736));
phi_5318_ = (_e596 - _e736);
}
let _e872 = phi_5347_;
let _e874 = phi_5318_;
local_3 = _e872;
local_4 = _e874;
if (_e421 > 0f) {
let _e880 = fiLit;
let _e881 = max(_e730, 0f);
fiLit = max(_e880, ((_e874 * exp((_e881 * -40f))) * (0.45f + (0.55f * dot((_e712 / vec2(max(_e713, 0.0001f))), vec2<f32>(0.6f, -0.8f))))));
}
let _e893 = q_3;
param_29 = _e893;
let _e894 = at;
param_30 = _e894;
param_31 = (_e706 * _e706);
let _e895 = fiBack_f((&param_29), (&param_30), (&param_31));
q_3 = _e895;
local_5 = min(_e598, abs(_e730));
continue;
} else {
break;
}
continuing {
let _e1040 = local_3;
phi_5270_ = _e1040;
let _e1043 = local_4;
phi_5266_ = _e1043;
let _e1046 = local_5;
phi_5262_ = _e1046;
phi_5261_ = (_e600 + 1i);
}
}
let _e897 = q_3;
let _e898 = (_e897 * 10f);
param_32 = floor(_e898);
let _e900 = hash22_f((&param_32));
j = _e900;
let _e901 = fwidth(_e898);
let _e904 = clamp((length(_e901) * 0.7f), 0.02f, 0.5f);
let _e906 = j[0u];
let _e908 = j[0u];
let _e910 = (0.1f + ((0.2f * _e906) * _e908));
let _e916 = length(((fract(_e898) - vec2<f32>(0.5f, 0.5f)) - ((_e900 - vec2<f32>(0.5f, 0.5f)) * 0.38f)));
let _e918 = j[1u];
let _e922 = fiP[i32((_e918 * 4.99f))];
let _e924 = fiP[5i];
let _e925 = -(_e904);
let _e932 = j[0u];
let _e939 = local;
let _e940 = smoothstep(0f, (5f / _e411), _e939);
let _e947 = j[0u];
let _e949 = j[1u];
let _e953 = (((1f - smoothstep(_e925, _e904, (_e916 - _e910))) * (1f - smoothstep(0.25f, 0.5f, _e904))) * step(0.25f, fract(((_e947 * 7f) + _e949))));
let _e954 = fiP[5i];
param_33 = 0.7f;
let _e959 = rot_f((&param_33));
let _e960 = q_3;
let _e962 = ((_e959 * _e960) * 27f);
param_34 = floor(_e962);
let _e964 = hash22_f((&param_34));
j = _e964;
let _e971 = j[0u];
let _e973 = j[1u];
let _e978 = given.uKeys;
let _e992 = mix(mix((_e954 * 0.97f), mix(_e922, _e924, vec3(((1f - smoothstep(_e925, _e904, (abs((_e916 - (_e910 * 0.6f))) - 0.03f))) * step(0.3f, _e932)))), vec3((_e953 * _e940))), mix(vec3<f32>(0.2f, 0.22f, 0.24f), vec3<f32>(0.8f, 0.55f, 0.15f), vec3(_e978)), vec3(((((1f - smoothstep((-2.5f * _e904), (2.5f * _e904), ((length(((fract(_e962) - vec2<f32>(0.5f, 0.5f)) - ((_e964 - vec2<f32>(0.5f, 0.5f)) * 0.4f))) - ((0.22f * _e971) * _e973)) - 0.03f))) * (1f - smoothstep(0.1f, 0.2f, _e904))) * _e940) * (1f - _e953))));
phi_5263_ = _e992;
if (_e421 > 0f) {
let _e995 = fiLit;
phi_5263_ = (_e992 * (1f - ((0.6f * _e421) * _e995)));
}
let _e1000 = phi_5263_;
let _e1003 = given.uOwn[7i];
phi_5267_ = _e1000;
if (_e1003 < 0f) {
let _e1005 = fiP[5i];
phi_5267_ = mix(_e1000, (_e1005 * 0.97f), vec3((-0.75f * _e1003)));
}
let _e1011 = phi_5267_;
let _e1013 = local_1;
let _e1016 = local_2;
let _e1020 = given.uKind[4i];
let _e1026 = fiP[5i];
return mix((_e1016 + (_e1011 * _e1013)), mix((mix((_e1020 * 0.7f), vec3<f32>(0.45f, 0.07f, 0.05f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.8f + (2f * _e575))), _e1026, vec3((1f - smoothstep(0f, 0.004f, (abs((_e575 - 0.1f)) - 0.003f))))), vec3(((1f - smoothstep(-0.004f, 0.004f, (_e575 - 0.125f))) * _e580)));
}
fn fiEye_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var phi_4835_: f32;
var phi_4836_: vec2<f32>;
var phi_4837_: vec2<f32>;
let _e387 = given.uOwn[6i];
if (_e387 > 0f) {
let _e390 = (*p_8)[1u];
let _e393 = (0.6f / max((0.6f - _e390), 0.1f));
let _e394 = (*p_8);
let _e396 = (*p_8)[0u];
(*p_8) = mix(_e394, vec2<f32>(((_e396 * _e393) * 0.9f), ((0.36f * (_e393 - 1f)) - 0.22f)), vec2(_e387));
phi_4837_ = vec2<f32>(1f, (_e387 * smoothstep(2f, 5.6f, _e393)));
} else {
let _e408 = (*p_8);
let _e410 = (length(_e408) * 2.3255813f);
let _e417 = given.uRes[1u];
let _e419 = (3.488372f / _e417);
let _e420 = (*p_8);
let _e421 = (_e420 * vec2<f32>(2.3255813f, 2.3255813f));
if (_e410 > 0.001f) {
phi_4835_ = (asin(min(_e410, 0.999f)) / _e410);
} else {
phi_4835_ = 1f;
}
let _e427 = phi_4835_;
let _e431 = given.uTime;
let _e446 = -(_e387);
let _e453 = (*p_8);
if (_e410 > 1f) {
phi_4836_ = ((_e421 * 0.78f) / vec2(_e410));
} else {
phi_4836_ = (((_e421 * _e427) * 0.5f) + vec2<f32>((0.12f * sin((_e431 * 0.04f))), 0f));
}
let _e459 = phi_4836_;
(*p_8) = mix(_e453, _e459, vec2(_e446));
phi_4837_ = vec2<f32>(mix(1f, (0.08f + (1.1f * clamp(((dot(vec3<f32>(_e421.x, _e421.y, sqrt(max((1f - (_e410 * _e410)), 0f))), vec3<f32>(-0.6016871f, 0.5014059f, 0.6217433f)) * 0.95f) + 0.1f), 0f, 1f))), _e446), (_e446 * smoothstep((1f - _e419), (1f + _e419), _e410)));
}
let _e463 = phi_4837_;
return _e463;
}
fn fiSheet_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var see: vec2<f32>;
var param_35: vec2<f32>;
var g: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: f32;
var s_1: vec2<f32>;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec3<f32>;
var phi_5356_: vec2<f32>;
var phi_3960_: bool;
var phi_5348_: f32;
var phi_5361_: f32;
var phi_5359_: vec3<f32>;
let _e402 = given.uRes[0u];
let _e406 = given.uRes[1u];
let _e408 = min(((0.5f * _e402) / _e406), 0.9f);
let _e410 = (*p_9);
see = vec2<f32>(1f, 0f);
let _e413 = given.uOwn[6i];
let _e414 = (_e413 != 0f);
if _e414 {
let _e415 = (*p_9);
param_35 = _e415;
let _e416 = fiEye_f((&param_35));
let _e417 = param_35;
(*p_9) = _e417;
see = _e416;
}
let _e420 = given.uOwn[4i];
let _e421 = (_e420 < 0f);
phi_5356_ = vec2<f32>(0f, 0f);
if _e421 {
let _e422 = (*p_9);
g = (_e422 * vec2<f32>(60.60606f, 69.98182f));
let _e426 = g[1u];
let _e427 = floor(_e426);
let _e434 = g[0u];
g[0u] = (_e434 + (0.5f * (_e427 - (floor((_e427 / 2f)) * 2f))));
let _e436 = g;
let _e439 = ((fract(_e436) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.866f));
let _e442 = (*p_9);
(*p_9) = (_e442 + ((_e439 * _e420) * 0.0165f));
phi_5356_ = _e439;
}
let _e445 = phi_5356_;
let _e448 = (*p_9)[1u];
let _e451 = (*p_9)[1u];
let _e454 = given.uTime;
let _e460 = (*p_9)[1u];
param_36 = vec2<f32>((_e460 * 60f), 1f);
let _e463 = noise_f((&param_36));
let _e468 = (*p_9)[0u];
let _e469 = (((((_e408 * 0.76f) - (0.12f * _e448)) + (0.012f * sin(((_e451 * 7f) + (_e454 * 0.06f))))) + (0.006f * (_e463 - 0.5f))) - _e468);
let _e470 = (*p_9);
param_37 = _e470;
param_38 = _e408;
let _e471 = fiBath_f((&param_37), (&param_38));
phi_3960_ = _e414;
if !(_e414) {
let _e475 = given.uOwn[7i];
phi_3960_ = (_e475 != 0f);
}
let _e478 = phi_3960_;
phi_5361_ = _e469;
if _e478 {
if (_e413 > 0f) {
phi_5348_ = (6f * _e413);
} else {
phi_5348_ = (-0.9f * _e413);
}
let _e483 = phi_5348_;
let _e486 = given.uOwn[7i];
phi_5361_ = (_e469 + (max(_e483, max((-0.9f * _e486), 0f)) - (0.58f * max(_e486, 0f))));
}
let _e495 = phi_5361_;
phi_5359_ = _e471;
if _e421 {
let _e499 = fiP[5i];
let _e505 = fiP[5i];
phi_5359_ = mix(_e471, mix(_e505, _e471, vec3((1f - smoothstep((-60.60606f / _e406), (60.60606f / _e406), (length(_e445) - clamp(((0.2f + (0.3f * abs((dot(_e471, vec3<f32>(0.333f, 0.333f, 0.333f)) - dot(_e499, vec3<f32>(0.333f, 0.333f, 0.333f)))))) * 1.35f), 0.1f, 0.47f)))))), vec3(-(_e420)));
}
let _e519 = phi_5359_;
let _e520 = (*p_9);
let _e523 = (0.5f + (0.5f * dot(_e520, vec2<f32>(-0.5f, 0.8f))));
let _e530 = (*p_9);
param_39 = _e530;
param_40 = _e454;
let _e531 = fiSlope_f((&param_39), (&param_40));
let _e533 = given.uMic;
let _e537 = given.uHigh;
let _e540 = (_e531 * ((0.004f + (0.004f * _e533)) + (0.003f * _e537)));
let _e541 = (*p_9);
param_41 = (((_e541 * 3f) + (_e540 * 16f)) + vec2<f32>(7f, 7f));
param_42 = _e454;
let _e546 = fiNet_f((&param_41), (&param_42));
param_43 = 0.35f;
let _e551 = rot_f((&param_43));
let _e552 = (*p_9);
s_1 = ((_e551 * (_e552 - vec2<f32>((_e408 * -0.5555556f), 0.3f))) + (_e540 * 6f));
let _e561 = given.uTone;
let _e565 = s_1[0u];
let _e571 = s_1[1u];
let _e578 = (*p_9);
let _e581 = given.uCue;
let _e584 = (dot(_e578, vec2<f32>(0.95f, 0.3f)) - mix(-0.6f, 0.8f, (1f - _e581)));
let _e595 = (1f - smoothstep((-1f / _e406), (1f / _e406), _e495));
let _e598 = clamp((_e495 * -6.25f), 0f, 1f);
let _e599 = max(_e495, 0f);
let _e605 = (((((mix(_e519, vec3(dot(_e519, vec3<f32>(0.333f, 0.333f, 0.333f))), vec3<f32>(0.1f, 0.1f, 0.1f)) * (0.74f + (0.36f * _e523))) + vec3(((0.05f * _e546) * _e523))) + vec3((((0.07f + (0.08f * _e561)) * (1f - smoothstep(0.1f, 0.22f, abs(_e565)))) * (1f - smoothstep(0.05f, 0.17f, abs(_e571)))))) + vec3(((0.16f * _e581) * exp(((-(_e584) * _e584) * 40f))))) * (1f - (0.5f * exp((_e599 * -24f)))));
let _e613 = (*p_9);
param_44 = (_e613 * vec2<f32>(60f, 160f));
let _e615 = noise_f((&param_44));
let _e626 = (((vec3<f32>(0.945f, 0.92f, 0.865f) * ((0.72f + (0.3f * smoothstep(0f, 0.3f, _e598))) - (0.1f * smoothstep(0.4f, 1f, _e598)))) * (0.975f + (0.04f * _e615))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.42f, 0.42f, 0.42f) + (_e605 * 0.64f)), vec3((0.6f * (1f - (0.6f * _e598))))));
if _e414 {
let _e630 = see[0u];
param_45 = _e410;
param_46 = vec3<f32>(0.88f, 0.85f, 0.78f);
let _e632 = fiBeyond_f((&param_45), (&param_46));
let _e634 = see[1u];
return mix((mix(_e605, _e626, vec3(_e595)) * _e630), _e632, vec3(_e634));
}
return mix(_e605, _e626, vec3(_e595));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e385 = (*k);
(*k) = clamp(_e385, 0f, 4f);
let _e387 = (*k);
let _e389 = i32(floor(_e387));
let _e392 = given.uKind[_e389];
let _e397 = given.uKind[min((_e389 + 1i), 4i)];
let _e398 = (*k);
return mix(_e392, _e397, vec3(fract(_e398)));
}
fn fiLine_f(f_1: ptr<function, f32>, duty: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e387 = (*duty);
let _e389 = (*f_1);
let _e393 = (*w);
let _e398 = (*duty);
let _e399 = (*w);
return mix(clamp(((((0.5f * _e387) - abs((_e389 - 0.5f))) / max(_e393, 0.02f)) + 0.5f), 0f, 1f), _e398, smoothstep(0.5f, 1.2f, _e399));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e385 = (*x_1);
let _e387 = (clamp(_e385, 0f, 1f) * 15f);
let _e389 = i32(floor(_e387));
let _e392 = given.uBands[_e389];
let _e397 = given.uBands[min((_e389 + 1i), 15i)];
return mix(_e392, _e397, fract(_e387));
}
fn fiHeart_f(z: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var n_1: vec2<f32>;
var d: vec2<f32>;
let _e388 = (*z);
let _e389 = (*a_1);
n_1 = (_e388 - _e389);
let _e391 = (*a_1);
let _e392 = (*z);
let _e396 = (*a_1)[1u];
let _e398 = (*z)[0u];
let _e401 = (*a_1)[0u];
let _e403 = (*z)[1u];
let _e406 = vec2<f32>((1f - dot(_e391, _e392)), ((_e396 * _e398) - (_e401 * _e403)));
d = _e406;
let _e408 = n_1[0u];
let _e410 = d[0u];
let _e413 = n_1[1u];
let _e415 = d[1u];
let _e418 = n_1[1u];
let _e419 = d[0u];
let _e421 = n_1[0u];
let _e422 = d[1u];
return (vec2<f32>(((_e408 * _e410) + (_e413 * _e415)), ((_e418 * _e419) - (_e421 * _e422))) / vec2(max(dot(_e406, _e406), 0.0001f)));
}
fn fiInk_f(p_10: ptr<function, vec2<f32>>, wide: ptr<function, f32>, soft: ptr<function, f32>) -> vec4<f32> {
var q_4: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var w_1: vec2<f32>;
var c_7: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var pc: vec4<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var phi_5087_: f32;
var phi_4920_: f32;
var phi_4883_: f32;
var phi_4875_: f32;
var phi_4841_: i32;
var phi_5173_: f32;
var phi_5176_: f32;
var phi_5222_: f32;
var phi_4919_: f32;
var phi_4874_: f32;
var phi_4867_: f32;
var phi_4858_: f32;
var phi_4850_: f32;
var phi_4844_: f32;
var phi_4842_: i32;
var phi_5135_: vec2<f32>;
var phi_5110_: f32;
var phi_5107_: f32;
var phi_5104_: f32;
var phi_5134_: vec2<f32>;
var phi_5109_: f32;
var phi_5106_: f32;
var phi_5103_: f32;
var phi_5133_: vec2<f32>;
var phi_5108_: f32;
var phi_5105_: f32;
var phi_5102_: f32;
var phi_5119_: f32;
var phi_5116_: f32;
var phi_5121_: f32;
var phi_5118_: f32;
var phi_5115_: f32;
var phi_5120_: f32;
var phi_5117_: f32;
var phi_5114_: f32;
var phi_5169_: f32;
var phi_5129_: f32;
var phi_5126_: f32;
var phi_5168_: f32;
var phi_5128_: f32;
var phi_5125_: f32;
var phi_5157_: f32;
var phi_5221_: f32;
var phi_5218_: f32;
var phi_5216_: f32;
var phi_5205_: f32;
var phi_5194_: f32;
var phi_5237_: f32;
var phi_5220_: f32;
var phi_5217_: f32;
var phi_5206_: f32;
var phi_5195_: f32;
var phi_5184_: f32;
var local_6: f32;
var local_7: f32;
var phi_1631_: bool;
var phi_4975_: vec2<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var phi_4851_: f32;
var phi_4852_: f32;
var local_13: f32;
var phi_4884_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var phi_4885_: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var phi_4888_: i32;
var phi_4889_: i32;
var phi_4890_: vec3<f32>;
var phi_4891_: vec3<f32>;
var phi_4925_: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var phi_4906_: f32;
var phi_4907_: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var phi_4961_: f32;
var phi_5050_: vec3<f32>;
var phi_5030_: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var phi_4964_: f32;
var phi_4965_: f32;
var phi_4983_: f32;
var phi_4987_: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var phi_5043_: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var phi_5041_: f32;
var phi_5059_: f32;
var local_39: f32;
var phi_2292_: bool;
var local_40: f32;
var phi_2296_: bool;
var local_41: f32;
var local_42: f32;
var phi_5070_: f32;
var phi_5069_: vec3<f32>;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: f32;
var local_50: f32;
var local_51: f32;
var local_52: f32;
var local_53: f32;
var local_54: f32;
var local_55: f32;
let _e416 = given.uTime;
let _e419 = given.uRes[1u];
let _e420 = (1f / _e419);
let _e422 = given.uCue;
let _e427 = given.uLow;
let _e432 = given.uOwn[1i];
let _e436 = (1f + (_e432 * select(1f, 0.9f, (_e432 > 0f))));
let _e439 = given.uOwn[7i];
let _e441 = max(-(_e439), 0f);
let _e442 = max(_e439, 0f);
let _e443 = (*p_10);
q_4 = _e443;
let _e446 = given.uOwn[5i];
if (_e446 < 0f) {
let _e448 = q_4;
param_47 = _e448;
let _e449 = fiBleed_f((&param_47));
q_4 = _e449;
let _e451 = (*soft);
(*soft) = (_e451 - (0.007f * _e446));
}
let _e455 = given.uOwn[2i];
if (_e455 != 0f) {
let _e457 = q_4;
param_48 = _e457;
let _e458 = fiDraw_f((&param_48));
q_4 = _e458;
}
let _e459 = ((0.7f + (0.5f * _e427)) * _e436);
let _e462 = q_4[1u];
let _e469 = (0.03f * ((4f * _e422) * (1f - _e422)));
let _e470 = q_4[1u];
let _e476 = q_4[0u];
q_4[0u] = (_e476 + (((0.1f * _e436) * sin((((_e462 * 3.3f) + 0.5f) + (0.04f * _e416)))) + (_e469 * sin((_e470 * 9f)))));
let _e479 = q_4[0u];
let _e481 = (*wide);
let _e488 = q_4[0u];
let _e493 = q_4[1u];
q_4[1u] = (_e493 + (((0.085f * _e436) * sin(((((_e479 * 3.9f) / _e481) + 2f) - (0.033f * _e416)))) + (_e469 * sin((_e488 * 7f)))));
let _e496 = q_4[1u];
let _e498 = q_4[0u];
let _e507 = q_4[0u];
q_4[0u] = (_e507 + ((0.034f * _e459) * sin((((_e496 * 10f) + (2f * sin((_e498 * 3f)))) + (0.06f * _e416)))));
let _e510 = q_4[0u];
let _e512 = q_4[1u];
let _e521 = q_4[1u];
q_4[1u] = (_e521 + ((0.028f * _e459) * sin((((_e510 * 12f) + (2.2f * sin((_e512 * 4f)))) - (0.05f * _e416)))));
let _e524 = q_4[1u];
let _e526 = q_4[0u];
let _e535 = q_4[0u];
q_4[0u] = (_e535 + ((0.01f * _e459) * sin((((_e524 * 27f) + (3f * sin((_e526 * 7f)))) - (0.07f * _e416)))));
let _e538 = q_4[0u];
let _e540 = q_4[1u];
let _e549 = q_4[1u];
q_4[1u] = (_e549 + ((0.008f * _e459) * sin((((_e538 * 31f) + (3f * sin((_e540 * 8f)))) + (0.08f * _e416)))));
phi_5087_ = 0f;
phi_4920_ = 1f;
phi_4883_ = 1f;
phi_4875_ = 1f;
phi_4841_ = 0i;
loop {
let _e552 = phi_5087_;
let _e554 = phi_4920_;
let _e556 = phi_4883_;
let _e558 = phi_4875_;
let _e560 = phi_4841_;
local_48 = _e554;
local_50 = _e558;
local_16 = _e556;
local_25 = _e556;
local_33 = _e556;
local_37 = _e556;
local_42 = _e556;
local_43 = _e552;
if (_e560 < 4i) {
let _e562 = f32(_e560);
param_49 = (_e562 + 3f);
let _e564 = hash11_f((&param_49));
param_50 = (_e562 + 11.7f);
let _e566 = hash11_f((&param_50));
let _e569 = (*wide);
let _e584 = (vec2<f32>((((_e564 - 0.5f) * 1.1f) * _e569), ((_e566 - 0.5f) * 0.66f)) + (vec2<f32>(sin(((_e416 * 0.07f) + (_e562 * 2f))), cos(((_e416 * 0.06f) + (_e562 * 3f)))) * 0.02f));
let _e588 = given.uTexture;
let _e593 = ((0.006f + (0.014f * _e566)) + ((0.034f * _e588) * (0.4f + (0.6f * _e564))));
let _e594 = q_4;
let _e596 = length((_e594 - _e584));
phi_5173_ = _e593;
if (_e441 > 0f) {
phi_5173_ = (_e593 * (max((1f - (1.4f * _e441)), 0f) + 0.001f));
}
let _e604 = phi_5173_;
phi_5176_ = _e604;
if (_e455 < 0f) {
phi_5176_ = (_e604 * (max((1f + (1.2f * _e455)), 0f) + 0.001f));
}
let _e612 = phi_5176_;
let _e614 = (*soft);
let _e618 = abs((_e596 - _e612));
let _e629 = (*soft);
local_44 = max(_e552, (clamp((1.4f - (abs((_e596 - (0.9f * _e612))) / ((0.9f / _e419) + (0.5f * _e629)))), 0f, 1f) * smoothstep(0.015f, 0.04f, _e612)));
local_45 = min(_e554, smoothstep(0f, 0.006f, (_e618 - (1.5f / _e419))));
local_47 = min(_e558, smoothstep(0f, ((1.2f / _e419) + (0.4f * _e614)), _e618));
if (_e596 < _e612) {
phi_5222_ = 0f;
} else {
let _e640 = q_4;
param_51 = _e640;
param_52 = _e584;
param_53 = (_e612 * _e612);
let _e641 = fiBack_f((&param_51), (&param_52), (&param_53));
q_4 = _e641;
phi_5222_ = _e556;
}
let _e643 = phi_5222_;
local_46 = _e643;
continue;
} else {
break;
}
continuing {
let _e1401 = local_44;
phi_5087_ = _e1401;
let _e1404 = local_45;
phi_4920_ = _e1404;
let _e1407 = local_46;
phi_4883_ = _e1407;
let _e1410 = local_47;
phi_4875_ = _e1410;
phi_4841_ = (_e560 + 1i);
}
}
w_1 = vec2<f32>(2f, 2f);
let _e1417 = local_48;
phi_4919_ = _e1417;
let _e1422 = local_50;
phi_4874_ = _e1422;
phi_4867_ = 0f;
phi_4858_ = 0f;
phi_4850_ = 0f;
phi_4844_ = 1f;
phi_4842_ = 0i;
loop {
let _e646 = phi_4919_;
let _e648 = phi_4874_;
let _e650 = phi_4867_;
let _e652 = phi_4858_;
let _e654 = phi_4850_;
let _e656 = phi_4844_;
let _e658 = phi_4842_;
local_6 = _e656;
local_7 = _e656;
local_8 = _e654;
local_9 = _e654;
local_10 = _e654;
local_11 = _e654;
local_12 = _e654;
local_13 = _e652;
local_14 = _e650;
local_15 = _e648;
local_17 = _e654;
local_18 = _e654;
local_19 = _e654;
local_20 = _e654;
local_21 = _e654;
local_22 = _e654;
local_23 = _e646;
local_24 = _e650;
local_26 = _e648;
local_27 = _e654;
local_28 = _e654;
local_29 = _e654;
local_30 = _e652;
local_31 = _e650;
local_32 = _e648;
local_34 = _e646;
local_35 = _e650;
local_36 = _e648;
local_38 = _e646;
local_39 = _e654;
local_40 = _e654;
local_41 = _e650;
if (_e658 < 4i) {
if (_e658 == 0i) {
c_7 = vec2<f32>(0.36f, 0.17f);
let _e662 = given.uPhrase;
phi_5133_ = vec2<f32>(-0.25f, 0.3f);
phi_5108_ = 13f;
phi_5105_ = (0.15f + (0.035f * _e662));
phi_5102_ = (0.62f + (0.38f * _e662));
} else {
if (_e658 == 1i) {
c_7 = vec2<f32>(-0.32f, -0.06f);
let _e669 = given.uDrone;
phi_5134_ = vec2<f32>(0.34f, 0.22f);
phi_5109_ = 27f;
phi_5106_ = (0.29f + (0.03f * _e669));
phi_5103_ = (0.68f + (0.32f * _e669));
} else {
if (_e658 == 2i) {
c_7 = vec2<f32>(0.24f, -0.2f);
let _e676 = given.uPad;
phi_5135_ = vec2<f32>(0.1f, -0.3f);
phi_5110_ = 13f;
phi_5107_ = (0.16f + (0.04f * _e676));
phi_5104_ = (0.5f + (0.5f * _e676));
} else {
c_7 = vec2<f32>(0.1f, 0.04f);
let _e682 = given.uLevel;
phi_5135_ = vec2<f32>(-0.48f, -0.16f);
phi_5110_ = 36f;
phi_5107_ = 0.84f;
phi_5104_ = (0.42f + (0.12f * _e682));
}
let _e686 = phi_5135_;
let _e688 = phi_5110_;
let _e690 = phi_5107_;
let _e692 = phi_5104_;
phi_5134_ = _e686;
phi_5109_ = _e688;
phi_5106_ = _e690;
phi_5103_ = _e692;
}
let _e694 = phi_5134_;
let _e696 = phi_5109_;
let _e698 = phi_5106_;
let _e700 = phi_5103_;
phi_5133_ = _e694;
phi_5108_ = _e696;
phi_5105_ = _e698;
phi_5102_ = _e700;
}
let _e702 = phi_5133_;
let _e704 = phi_5108_;
let _e706 = phi_5105_;
let _e708 = phi_5102_;
let _e709 = f32(_e658);
phi_5120_ = _e704;
phi_5117_ = _e708;
phi_5114_ = _e706;
if (_e441 > 0f) {
if (_e658 == 1i) {
let _e712 = c_7;
c_7 = mix(_e712, vec2<f32>(0f, 0f), vec2(_e441));
phi_5121_ = (_e704 * (1f + (0.4f * _e441)));
phi_5118_ = _e708;
phi_5115_ = mix(_e706, 0.41f, _e441);
} else {
if (_e658 < 3i) {
phi_5119_ = _e708;
phi_5116_ = (_e706 * (max((1f - (1.4f * _e441)), 0f) + 0.001f));
} else {
phi_5119_ = (_e708 * max((1f - (1.3f * _e441)), 0f));
phi_5116_ = _e706;
}
let _e730 = phi_5119_;
let _e732 = phi_5116_;
phi_5121_ = _e704;
phi_5118_ = _e730;
phi_5115_ = _e732;
}
let _e734 = phi_5121_;
let _e736 = phi_5118_;
let _e738 = phi_5115_;
phi_5120_ = _e734;
phi_5117_ = _e736;
phi_5114_ = _e738;
}
let _e740 = phi_5120_;
let _e742 = phi_5117_;
let _e744 = phi_5114_;
phi_5168_ = _e742;
phi_5128_ = _e740;
phi_5125_ = _e744;
if (_e442 > 0f) {
if (_e658 < 3i) {
phi_5169_ = _e742;
phi_5129_ = _e740;
phi_5126_ = (_e744 * (1f + (0.4f * _e442)));
} else {
let _e753 = (0.4f * _e442);
phi_5169_ = (_e742 + _e753);
phi_5129_ = (_e740 * (1f + _e753));
phi_5126_ = (_e744 * (1f + (0.5f * _e442)));
}
let _e758 = phi_5169_;
let _e760 = phi_5129_;
let _e762 = phi_5126_;
phi_5168_ = _e758;
phi_5128_ = _e760;
phi_5125_ = _e762;
}
let _e764 = phi_5168_;
let _e766 = phi_5128_;
let _e768 = phi_5125_;
phi_5157_ = _e768;
if ((_e455 < 0f) && (_e658 == 3i)) {
phi_5157_ = (_e768 * (1f - (0.6f * _e455)));
}
let _e776 = phi_5157_;
let _e779 = given.uOwn[0i];
let _e785 = (*wide);
let _e787 = c_7[0u];
c_7[0u] = (_e787 * _e785);
let _e799 = c_7;
let _e800 = (_e799 + (vec2<f32>(sin(((_e416 * 0.041f) + (_e709 * 2.1f))), cos(((_e416 * 0.047f) + (_e709 * 1.3f)))) * 0.02f));
c_7 = _e800;
let _e811 = q_4;
let _e812 = (_e811 - _e800);
let _e813 = length(_e812);
phi_5237_ = _e646;
phi_5220_ = _e648;
phi_5217_ = _e650;
phi_5206_ = _e652;
phi_5195_ = _e654;
phi_5184_ = _e656;
if (_e650 < 0.5f) {
let _e815 = (_e813 < _e776);
let _e818 = (*soft);
let _e821 = (_e813 - _e776);
let _e822 = abs(_e821);
let _e824 = min(_e648, smoothstep(0f, ((select(2.2f, 3f, _e815) * _e420) + (0.4f * _e818)), _e822));
if _e815 {
param_54 = (_e812 / vec2(_e776));
param_55 = (_e702 + (vec2<f32>(sin(((_e416 * 0.053f) + _e709)), cos(((_e416 * 0.061f) + (_e709 * 2f)))) * 0.08f));
let _e831 = fiHeart_f((&param_54), (&param_55));
w_1 = _e831;
phi_5221_ = _e824;
phi_5218_ = 1f;
phi_5216_ = _e764;
phi_5205_ = _e709;
phi_5194_ = (_e766 * exp2((_e779 * select(1.7f, 0.9f, (_e779 > 0f)))));
} else {
let _e833 = q_4;
param_56 = _e833;
let _e834 = c_7;
param_57 = _e834;
param_58 = (_e776 * _e776);
let _e835 = fiBack_f((&param_56), (&param_57), (&param_58));
q_4 = _e835;
phi_5221_ = (_e824 * mix(0.12f, 1f, smoothstep(0f, 0.06f, _e821)));
phi_5218_ = _e650;
phi_5216_ = _e652;
phi_5205_ = _e654;
phi_5194_ = _e656;
}
let _e840 = phi_5221_;
let _e842 = phi_5218_;
let _e844 = phi_5216_;
let _e846 = phi_5205_;
let _e848 = phi_5194_;
phi_5237_ = min(_e646, smoothstep(0f, 0.016f, (_e822 - (2f / _e419))));
phi_5220_ = _e840;
phi_5217_ = _e842;
phi_5206_ = _e844;
phi_5195_ = _e846;
phi_5184_ = _e848;
}
let _e850 = phi_5237_;
let _e852 = phi_5220_;
let _e854 = phi_5217_;
let _e856 = phi_5206_;
let _e858 = phi_5195_;
let _e860 = phi_5184_;
local_49 = _e850;
local_51 = _e852;
local_52 = _e854;
local_53 = _e856;
local_54 = _e858;
local_55 = _e860;
continue;
} else {
break;
}
continuing {
let _e1419 = local_49;
phi_4919_ = _e1419;
let _e1424 = local_51;
phi_4874_ = _e1424;
let _e1427 = local_52;
phi_4867_ = _e1427;
let _e1430 = local_53;
phi_4858_ = _e1430;
let _e1433 = local_54;
phi_4850_ = _e1433;
let _e1436 = local_55;
phi_4844_ = _e1436;
phi_4842_ = (_e658 + 1i);
}
}
if (_e455 < 0f) {
let _e866 = w_1[0u];
w_1[0u] = (_e866 * (1f + (0.85f * _e455)));
}
let _e868 = w_1;
let _e870 = clamp(dot(_e868, _e868), 0f, 1f);
let _e871 = sqrt(_e870);
let _e874 = local_6;
let _e875 = (_e874 * mix(_e870, _e871, 0.5f));
let _e876 = fwidth(_e875);
let _e877 = (*soft);
let _e879 = local_7;
let _e882 = (_e876 + ((_e877 * _e879) * 1.5f));
fiLit = 0f;
let _e883 = (_e446 > 0f);
phi_1631_ = _e883;
if !(_e883) {
let _e887 = given.uOwn[4i];
phi_1631_ = (_e887 < 0f);
}
let _e890 = phi_1631_;
phi_4975_ = vec2<f32>(0f, 0f);
if _e890 {
let _e891 = dpdx(_e875);
let _e892 = dpdy(_e875);
phi_4975_ = (vec2<f32>(_e891, -(_e892)) * _e419);
}
let _e897 = phi_4975_;
let _e899 = given.uTravel;
let _e901 = (_e875 - (_e899 * 0.12f));
let _e902 = floor(_e901);
let _e906 = (_e902 - (floor((_e902 / 89f)) * 89f));
let _e907 = fract(_e901);
let _e909 = local_8;
let _e910 = (13f * _e909);
param_59 = (_e906 + _e910);
let _e912 = hash11_f((&param_59));
let _e915 = local_9;
param_60 = ((_e906 * 3.7f) + (5f * _e915));
let _e918 = hash11_f((&param_60));
let _e920 = given.uLoop;
let _e923 = fract((_e920 - (0.8f * _e871)));
let _e924 = q_4;
let _e927 = local_10;
param_61 = ((_e924 * 5f) + vec2((3f * _e927)));
let _e931 = noise_f((&param_61));
let _e933 = local_11;
param_62 = vec2<f32>(_e923, (0.2f + (0.2f * _e933)));
let _e937 = piece_f((&param_62));
let _e942 = ((_e937 * smoothstep(0f, 0.05f, _e923)) * (1f - smoothstep(0.95f, 1f, _e923)));
pc = _e942;
let _e944 = pc[3u];
let _e946 = given.uEnergy;
param_63 = _e871;
let _e950 = band_f((&param_63));
let _e953 = clamp(((_e944 * (0.6f + (0.5f * _e946))) + (0.35f * _e950)), 0f, 1f);
let _e964 = step(0.12f, _e918);
let _e965 = ((((0.15f + (((0.66f * _e912) * _e912) * _e912)) * (0.4f + (1.2f * _e931))) * (0.8f + (0.7f * _e953))) * _e964);
let _e967 = local_12;
let _e968 = (_e967 > 2.5f);
phi_4851_ = _e965;
if _e968 {
phi_4851_ = min(_e965, ((0.2f + (0.25f * _e912)) + (0.6f * _e442)));
}
let _e975 = phi_4851_;
phi_4852_ = _e975;
if _e883 {
phi_4852_ = mix(_e975, 0.5f, (0.8f * _e446));
}
let _e979 = phi_4852_;
param_64 = _e907;
param_65 = min(_e979, 0.82f);
param_66 = _e882;
let _e981 = fiLine_f((&param_64), (&param_65), (&param_66));
let _e991 = local_13;
let _e994 = (((((_e981 * (0.5f + (0.5f * _e918))) * (0.75f + (0.6f * _e953))) * mix(0.6f, 1f, _e907)) * _e991) * select(1.75f, 1.3f, _e968));
phi_4884_ = _e994;
if _e968 {
let _e995 = q_4;
param_67 = ((_e995 * 2.3f) + vec2<f32>(4f, 4f));
let _e998 = noise_f((&param_67));
phi_4884_ = (_e994 * smoothstep(0.34f, 0.66f, ((_e998 + (0.3f * (_e912 - 0.4f))) + _e442)));
}
let _e1006 = phi_4884_;
let _e1013 = local_14;
let _e1016 = local_15;
let _e1019 = local_16;
let _e1022 = given.uSpace;
let _e1027 = given.uTone;
let _e1031 = (_e1006 * ((((((1f - smoothstep(0.8f, 1f, (_e871 + (0.3f * (_e931 - 0.5f))))) * _e1013) * _e1016) * _e1019) * (1.2f - (0.45f * _e1022))) * (0.85f + (0.3f * _e1027))));
let _e1032 = pc[3u];
if (_e1032 > 0.02f) {
let _e1035 = pc[3u];
phi_4885_ = (_e942.xyz / vec3(_e1035));
} else {
phi_4885_ = vec3<f32>(0.3f, 0.3f, 0.3f);
}
let _e1039 = phi_4885_;
let _e1041 = pc[3u];
let _e1046 = mix(vec3<f32>(0.06f, 0.06f, 0.075f), (_e1039 * 0.4f), vec3((0.3f * clamp((_e1041 * 2f), 0f, 1f))));
let _e1047 = fiMine_f();
phi_4890_ = _e1046;
if (_e1047 > 0f) {
let _e1050 = local_17;
if (_e1050 < 0.5f) {
phi_4889_ = 3i;
} else {
let _e1053 = local_18;
if (_e1053 < 1.5f) {
phi_4888_ = 0i;
} else {
let _e1056 = local_19;
phi_4888_ = select(2i, 1i, (_e1056 < 2.5f));
}
let _e1060 = phi_4888_;
phi_4889_ = _e1060;
}
let _e1062 = phi_4889_;
let _e1065 = given.uKind[_e1062];
let _e1070 = pc[3u];
let _e1074 = fiMine_f();
phi_4890_ = mix(_e1046, mix((_e1065 * (0.35f + (0.4f * _e918))), (_e1039 * 0.6f), vec3(clamp(_e1070, 0f, 1f))), vec3((0.75f * _e1074)));
}
let _e1079 = phi_4890_;
let _e1082 = given.uOwn[3i];
phi_4891_ = _e1079;
if (_e1082 < 0f) {
phi_4891_ = (_e1079 * (1f + (0.6f * _e1082)));
}
let _e1088 = phi_4891_;
phi_4925_ = _e1088;
if (_e1082 > 0f) {
let _e1091 = pc[3u];
phi_4925_ = mix(_e1088, (mix(vec3<f32>(0.9f, 0.87f, 0.8f), mix((_e1088 * 2.4f), _e1039, vec3(clamp(_e1091, 0f, 1f))), vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.55f + (0.6f * _e918))), vec3(_e1082));
}
let _e1102 = phi_4925_;
let _e1105 = given.uOwn[4i];
phi_5050_ = _e1102;
phi_5030_ = _e1031;
if (_e1105 > 0f) {
let _e1107 = (_e902 - 1f);
param_68 = ((_e1107 - (floor((_e1107 / 89f)) * 89f)) + _e910);
let _e1113 = hash11_f((&param_68));
let _e1117 = local_20;
if (_e1117 < 0.5f) {
phi_4907_ = 2.6f;
} else {
let _e1120 = local_21;
if (_e1120 < 1.5f) {
phi_4906_ = 0.3f;
} else {
let _e1123 = local_22;
phi_4906_ = select(1.4f, 1f, (_e1123 < 2.5f));
}
let _e1127 = phi_4906_;
phi_4907_ = _e1127;
}
let _e1129 = phi_4907_;
let _e1131 = (_e1129 + (2.2f * _e912));
param_69 = (_e1131 - (floor((_e1131 / 4f)) * 4f));
let _e1136 = kindColour_f((&param_69));
let _e1143 = (_e1129 + (2.2f * _e1113));
param_70 = (_e1143 - (floor((_e1143 / 4f)) * 4f));
let _e1148 = kindColour_f((&param_70));
let _e1155 = local_23;
let _e1161 = pc[3u];
let _e1173 = local_24;
let _e1175 = local_25;
let _e1178 = local_26;
if _e968 {
phi_4961_ = (1f - _e441);
} else {
phi_4961_ = 1f;
}
let _e1189 = phi_4961_;
phi_5050_ = mix(_e1102, (mix(mix((_e1148 * (0.62f + (0.5f * fract((_e1113 * 7f))))), (_e1136 * (0.62f + (0.5f * fract((_e912 * 7f))))), vec3(max(smoothstep(0f, clamp(_e882, 0.02f, 1f), _e907), (1f - (20f * _e1155))))), _e1039, vec3((0.4f * clamp((_e1161 * 1.5f), 0f, 1f)))) * (0.8f + (0.35f * _e953))), vec3(_e1105));
phi_5030_ = mix(_e1031, ((((_e1173 * _e1175) * mix((0.35f + (0.65f * _e1178)), 1f, 0.3f)) * (1f - (_e441 * smoothstep(0.97f, 1f, _e871)))) * _e1189), _e1105);
}
let _e1193 = phi_5050_;
let _e1195 = phi_5030_;
phi_5043_ = _e1195;
if (_e1105 < 0f) {
let _e1201 = ((26f + floor((40f * _e918))) + select(0f, 60f, _e968));
let _e1203 = local_27;
if (_e1203 < 0.5f) {
phi_4965_ = 0.17f;
} else {
let _e1206 = local_28;
if (_e1206 < 1.5f) {
phi_4964_ = 0.3f;
} else {
let _e1209 = local_29;
phi_4964_ = select(0.84f, 0.18f, (_e1209 < 2.5f));
}
let _e1213 = phi_4964_;
phi_4965_ = _e1213;
}
let _e1215 = phi_4965_;
let _e1219 = (((6.2831855f * max(_e871, 0.02f)) * _e1215) / _e1201);
let _e1222 = (1f / max(length(_e897), 1f));
let _e1223 = w_1;
if (dot(_e1223, _e1223) > 0.000001f) {
let _e1227 = w_1[1u];
let _e1229 = w_1[0u];
phi_4983_ = (((atan2(_e1227, _e1229) * _e1201) * 0.15915494f) + (_e912 * 9f));
} else {
phi_4983_ = 0f;
}
let _e1236 = phi_4983_;
if _e968 {
phi_4987_ = (0.6f + (0.5f * _e442));
} else {
phi_4987_ = 1f;
}
let _e1251 = phi_4987_;
let _e1259 = (*soft);
let _e1266 = local_30;
let _e1270 = local_31;
let _e1273 = local_32;
let _e1276 = local_33;
let _e1290 = local_34;
phi_5043_ = mix(_e1195, ((((((((((clamp((0.5f - ((length(vec2<f32>(((fract(_e1236) - 0.5f) * _e1219), ((_e907 - 0.5f) * _e1222))) - (((0.4f * min(_e1222, (1.3f * _e1219))) * ((0.5f + (0.55f * _e918)) + (0.45f * _e953))) * _e1251)) / ((1.2f / _e419) + _e1259))), 0f, 1f) * _e964) * _e1266) * 1.5f) * _e1270) * _e1273) * _e1276) * (1f - smoothstep(0.85f, 1f, _e871))) * ((0.6f + (0.4f * _e918)) + (0.4f * _e953))) * smoothstep(1f, 3f, (_e1222 / _e420))) * smoothstep(0f, 0.5f, _e1290)), -(_e1105));
}
let _e1296 = phi_5043_;
phi_5059_ = _e1296;
if _e883 {
let _e1307 = local_35;
let _e1310 = local_36;
let _e1313 = local_37;
let _e1316 = local_38;
if _e968 {
phi_5041_ = (mix(1f, (1f - smoothstep(0.4f, 0.75f, _e871)), _e441) * (1f - _e441));
} else {
phi_5041_ = 1f;
}
let _e1327 = phi_5041_;
fiLit = (((((((-(sin((6.2831855f * _e907))) * dot((_e897 / vec2(max(length(_e897), 0.001f))), vec2<f32>(-0.6f, 0.8f))) * _e1307) * _e1310) * _e1313) * _e1316) * (1f - smoothstep(0.25f, 0.7f, _e882))) * _e1327);
phi_5059_ = (_e1296 * (1f - ((0.5f * _e446) * (1f - clamp(_e1105, 0f, 1f)))));
}
let _e1336 = phi_5059_;
let _e1338 = local_39;
let _e1339 = (_e1338 < 0.5f);
phi_2296_ = _e1339;
if !(_e1339) {
let _e1341 = (_e441 > 0.5f);
phi_2292_ = _e1341;
if !(_e1341) {
let _e1345 = given.uOwn[6i];
phi_2292_ = (_e1345 != 0f);
}
let _e1348 = phi_2292_;
let _e1350 = local_40;
phi_2296_ = (_e1348 && (_e1350 < 1.5f));
}
let _e1354 = phi_2296_;
phi_5070_ = _e1336;
phi_5069_ = _e1193;
if _e1354 {
let _e1356 = given.uKeys;
let _e1361 = given.uHits;
let _e1365 = local_41;
let _e1367 = local_42;
let _e1381 = given.uKind[4i];
phi_5070_ = max((_e1336 * (1f + _e1361)), ((((_e1365 * _e1367) * _e1361) * (1f - smoothstep(-0.02f, 0.02f, (_e871 - 0.58f)))) * smoothstep(0f, 0.06f, abs((_e871 - 0.44f)))));
phi_5069_ = mix(mix(_e1193, vec3<f32>(0.6f, 0.16f, 0.1f), vec3((0.8f * _e1356))), (_e1381 * 0.3f), vec3((0.5f * _e1361)));
}
let _e1387 = phi_5070_;
let _e1389 = phi_5069_;
let _e1391 = local_43;
return vec4<f32>(_e1389.x, _e1389.y, _e1389.z, clamp(max(_e1387, (0.3f * _e1391)), 0f, 1f));
}
fn fiRings_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var see_1: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var ink: vec4<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec3<f32>;
var s_2: vec2<f32>;
var param_90: f32;
var phi_5251_: vec3<f32>;
var phi_5252_: vec3<f32>;
var phi_5253_: vec3<f32>;
var phi_5254_: vec3<f32>;
var phi_5255_: vec3<f32>;
let _e409 = given.uTime;
let _e412 = given.uRes[0u];
let _e415 = given.uRes[1u];
let _e418 = clamp(((_e412 / _e415) * 0.58823526f), 0.36f, 1.15f);
let _e419 = (*p_11);
see_1 = vec2<f32>(1f, 0f);
let _e422 = given.uOwn[6i];
let _e423 = (_e422 != 0f);
if _e423 {
let _e424 = (*p_11);
param_71 = _e424;
let _e425 = fiEye_f((&param_71));
let _e426 = param_71;
(*p_11) = _e426;
see_1 = _e425;
}
let _e427 = (*p_11);
param_72 = _e427;
param_73 = _e409;
let _e428 = fiSlope_f((&param_72), (&param_73));
let _e430 = given.uMic;
let _e434 = given.uHigh;
let _e437 = (_e428 * ((0.004f + (0.004f * _e430)) + (0.003f * _e434)));
let _e438 = (*p_11);
let _e445 = clamp((0.6f + (0.55f * dot((_e438 / vec2<f32>(max(_e418, 0.5f), 1f)), vec2<f32>(-0.45f, 0.6f)))), 0f, 1f);
let _e450 = given.uOwn[5i];
let _e451 = abs(_e450);
let _e452 = (1f - _e451);
let _e454 = (*p_11);
let _e456 = (_e437 * 20f);
param_74 = ((_e454 * 4f) + _e456);
param_75 = _e409;
let _e458 = fiNet_f((&param_74), (&param_75));
let _e463 = (mix(vec3<f32>(0.7f, 0.675f, 0.63f), vec3<f32>(0.955f, 0.93f, 0.87f), vec3(_e445)) + vec3((((0.045f * _e452) * _e458) * (0.4f + _e445))));
let _e466 = given.uOwn[3i];
phi_5251_ = _e463;
if (_e466 > 0f) {
let _e470 = given.uKind[0i];
let _e474 = (*p_11);
param_76 = ((_e474 * 4f) + _e456);
param_77 = _e409;
let _e477 = fiNet_f((&param_76), (&param_77));
phi_5251_ = mix(_e463, ((vec3<f32>(0.022f, 0.026f, 0.036f) + ((_e470 * 0.05f) * _e445)) + vec3((0.03f * _e477))), vec3(_e466));
}
let _e484 = phi_5251_;
phi_5252_ = _e484;
if (_e466 < 0f) {
let _e488 = given.uKind[0i];
let _e494 = (*p_11);
param_78 = ((_e494 * 4f) + _e456);
param_79 = _e409;
let _e497 = fiNet_f((&param_78), (&param_79));
phi_5252_ = mix(_e484, (((vec3<f32>(0.05f, 0.05f, 0.05f) + _e488) * (0.3f + (0.75f * _e445))) + vec3(((0.06f * _e452) * _e497))), vec3(-(_e466)));
}
let _e505 = phi_5252_;
phi_5253_ = _e505;
if (_e450 != 0f) {
let _e508 = (*p_11);
param_80 = (_e508 * 210f);
let _e510 = noise_f((&param_80));
let _e511 = (*p_11);
param_81 = (_e511 * vec2<f32>(90f, 40f));
let _e513 = noise_f((&param_81));
phi_5253_ = (_e505 * (1f + ((_e451 * 0.11f) * ((_e510 + _e513) - 1f))));
}
let _e520 = phi_5253_;
let _e522 = given.uSpace;
let _e524 = (0.014f + (0.018f * _e522));
let _e525 = (*p_11);
param_82 = ((_e525 + (vec2<f32>(-0.8f, 1f) * _e524)) + (_e437 * 0.3f));
param_83 = _e418;
param_84 = (0.012f + (0.6f * _e524));
let _e532 = fiInk_f((&param_82), (&param_83), (&param_84));
let _e537 = (*p_11);
param_85 = _e537;
param_86 = _e418;
param_87 = 0f;
let _e538 = fiInk_f((&param_85), (&param_86), (&param_87));
ink = _e538;
let _e541 = ink[3u];
let _e543 = mix((_e520 * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.2f, 0.192f, 0.176f) * _e532.w))), _e538.xyz, vec3(_e541));
phi_5254_ = _e543;
if (_e450 > 0f) {
let _e545 = fiLit;
let _e547 = fiLit;
phi_5254_ = (_e543 * (1f + ((_e450 * _e545) * select(0.85f, 0.5f, (_e547 > 0f)))));
}
let _e554 = phi_5254_;
phi_5255_ = _e554;
if _e423 {
let _e556 = see_1[0u];
param_88 = _e419;
param_89 = vec3<f32>(0.87f, 0.845f, 0.8f);
let _e558 = fiBeyond_f((&param_88), (&param_89));
let _e560 = see_1[1u];
phi_5255_ = mix((_e554 * _e556), _e558, vec3(_e560));
}
let _e564 = phi_5255_;
param_90 = 0.35f;
let _e565 = rot_f((&param_90));
let _e566 = (*p_11);
s_2 = ((_e565 * (_e566 - vec2<f32>((-0.5f * _e418), 0.33f))) + (_e437 * 5f));
let _e574 = s_2[0u];
let _e579 = s_2[1u];
let _e586 = see_1[1u];
let _e596 = (*p_11);
let _e599 = given.uCue;
let _e602 = (dot(_e596, vec2<f32>(0.9f, -0.4f)) - mix(-0.6f, 0.9f, (1f - _e599)));
return ((_e564 + vec3((((0.07f * ((1f - smoothstep(0.12f, 0.2f, abs(_e574))) * (1f - smoothstep(0.06f, 0.16f, abs(_e579))))) * (1f - _e586)) * (1f - (0.8f * max(_e451, abs(_e466))))))) + vec3(((0.12f * _e599) * exp(((-(_e602) * _e602) * 18f)))));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var phi_5362_: vec3<f32>;
let _e388 = given.uVar;
if (_e388 < 0.5f) {
let _e390 = (*p_12);
param_91 = _e390;
let _e391 = fiRings_f((&param_91));
phi_5362_ = _e391;
} else {
let _e392 = (*p_12);
param_92 = _e392;
let _e393 = fiSheet_f((&param_92));
phi_5362_ = _e393;
}
let _e395 = phi_5362_;
return _e395;
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_93: f32;
var phi_5363_: f32;
let _e388 = given.uStand[0u];
param_93 = _e388;
let _e389 = rot_f((&param_93));
let _e390 = (*p_13);
(*p_13) = (_e389 * _e390);
let _e394 = given.uBend[0u];
if (_e394 > 1.5f) {
let _e396 = (6.2831855f / _e394);
let _e397 = (*p_13);
let _e398 = length(_e397);
if (_e398 > 0.00001f) {
let _e401 = (*p_13)[1u];
let _e403 = (*p_13)[0u];
phi_5363_ = atan2(_e401, _e403);
} else {
phi_5363_ = 0f;
}
let _e406 = phi_5363_;
let _e413 = abs(((_e406 - (floor((_e406 / _e396)) * _e396)) - (3.1415927f / _e394)));
(*p_13) = (vec2<f32>(cos(_e413), sin(_e413)) * _e398);
}
let _e420 = given.uBend[1u];
let _e422 = (*p_13);
let _e423 = (*p_13);
let _e428 = (*p_13);
(*p_13) = (_e428 * max(0.2f, (1f + ((0.55f * _e420) * dot(_e422, _e423)))));
let _e432 = given.uBend[2u];
let _e435 = (*p_13)[1u];
let _e438 = given.uTime;
let _e442 = (*p_13)[1u];
let _e450 = (*p_13)[0u];
let _e455 = (*p_13)[0u];
let _e464 = (*p_13);
(*p_13) = (_e464 + (vec2<f32>((sin(((_e435 * 9f) + (_e438 * 0.53f))) + (0.6f * sin(((_e442 * 21f) - (_e438 * 0.71f))))), (sin(((_e450 * 8f) - (_e438 * 0.47f))) + (0.6f * sin(((_e455 * 19f) + (_e438 * 0.67f)))))) * (0.02f * _e432)));
let _e466 = (*p_13);
let _e469 = given.uStand[3u];
let _e473 = given.uStand;
return ((_e466 / vec2(_e469)) + _e473.yz);
}
fn main_1() {
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec3<f32>;
var param_97: vec2<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: vec2<f32>;
var phi_4833_: vec2<f32>;
var phi_4834_: vec3<f32>;
let _e393 = gl_FragCoord_1[0u];
let _e396 = given.uRes[1u];
let _e398 = gl_FragCoord_1[1u];
let _e400 = gl_FragCoord_1;
let _e405 = vec4<f32>(_e393, (_e396 - _e398), _e400.z, _e400.w).xy;
let _e407 = given.uRes;
let _e411 = ((_e405 - (_e407 * 0.5f)) / vec2(_e396));
let _e413 = given.uSize;
let _e416 = (_e411 / vec2((0.5f + _e413)));
let _e418 = given.uWorld;
let _e419 = (_e418 > 0.5f);
phi_4833_ = _e416;
if _e419 {
param_94 = _e416;
let _e420 = worldStand_f((&param_94));
phi_4833_ = _e420;
}
let _e422 = phi_4833_;
param_95 = _e422;
let _e423 = render_f((&param_95));
let _e424 = max(_e423, vec3<f32>(0f, 0f, 0f));
phi_4834_ = _e424;
if _e419 {
param_96 = _e424;
param_97 = _e411;
let _e425 = worldColour_f((&param_96), (&param_97));
phi_4834_ = _e425;
}
let _e427 = phi_4834_;
param_98 = _e427;
let _e429 = given.uHue;
param_99 = _e429;
let _e430 = hueShift_f((&param_98), (&param_99));
param_100 = _e430;
let _e431 = grade_f((&param_100));
let _e433 = given.uTime;
param_101 = (_e405 + vec2((fract(_e433) * 91.7f)));
let _e438 = hash21_f((&param_101));
let _e443 = clamp((_e431 + vec3(((_e438 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e443.x, _e443.y, _e443.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
