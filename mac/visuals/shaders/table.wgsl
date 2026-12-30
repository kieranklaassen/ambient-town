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
var<private> tbPx: f32;
var<private> tbSlope: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e403 = (*p);
(*p) = fract((_e403 * vec2<f32>(105.354f, 406.228f)));
let _e406 = (*p);
let _e407 = (*p);
let _e410 = (*p);
(*p) = (_e410 + vec2(dot(_e406, (_e407 + vec2<f32>(47.04f, 47.04f)))));
let _e414 = (*p)[0u];
let _e416 = (*p)[1u];
return fract((_e414 * _e416));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e403 = (*c);
let _e411 = (*c)[2u];
let _e415 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e403.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e415)) * _e411);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e405 = (*c_1);
let _e410 = (*c_1);
let _e416 = (*c_1)[2u];
let _e418 = (*c_1)[1u];
let _e421 = mix(vec4<f32>(_e405.z, _e405.y, -1f, 0.6666667f), vec4<f32>(_e410.y, _e410.z, 0f, -0.33333334f), vec4(step(_e416, _e418)));
q = _e421;
let _e424 = (*c_1)[0u];
let _e429 = (*c_1)[0u];
let _e434 = q[0u];
let _e435 = (*c_1)[0u];
r = mix(vec4<f32>(_e421.x, _e421.y, _e421.w, _e424), vec4<f32>(_e429, _e421.y, _e421.z, _e421.x), vec4(step(_e434, _e435)));
let _e440 = r[0u];
let _e442 = r[3u];
let _e444 = r[1u];
let _e446 = (_e440 - min(_e442, _e444));
let _e448 = r[2u];
let _e449 = r[3u];
let _e450 = r[1u];
let _e457 = r[0u];
let _e460 = r[0u];
return vec3<f32>(abs((_e448 + ((_e449 - _e450) / ((6f * _e446) + 0.000001f)))), (_e446 / (_e457 + 0.000001f)), _e460);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5271_: bool;
let _e407 = given.uCalm;
let _e408 = (_e407 <= 0f);
phi_5271_ = _e408;
if _e408 {
let _e410 = given.uPull;
phi_5271_ = (_e410 <= 0f);
}
let _e413 = phi_5271_;
if _e413 {
let _e414 = (*c_2);
return _e414;
}
let _e415 = (*c_2);
param = _e415;
let _e416 = gradeToHsv_f((&param));
h = _e416;
let _e418 = given.uArcMid;
let _e420 = given.uArcWide;
let _e422 = h[0u];
let _e430 = h[1u];
let _e433 = h[2u];
param_1 = vec3<f32>(fract((_e418 + (_e420 * sin((6.2831855f * (_e422 - 0.32f)))))), (_e430 * 0.9f), _e433);
let _e435 = gradeToRgb_f((&param_1));
let _e436 = (*c_2);
let _e438 = given.uPull;
(*c_2) = mix(_e436, _e435, vec3(_e438));
let _e441 = (*c_2);
let _e443 = (*c_2);
(*c_2) = mix(_e443, vec3(dot(_e441, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e407));
let _e447 = min(_e407, 0.5f);
let _e448 = (*c_2);
return ((_e448 * (1f - (0.2f * _e447))) + vec3((0.024f * _e447)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e404 = (*turn);
let _e405 = (_e404 * 6.2831855f);
let _e406 = cos(_e405);
let _e407 = (*c_3);
let _e409 = (*c_3);
let _e414 = (*c_3);
return (((_e407 * _e406) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e409) * sin(_e405))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e414)) * (1f - _e406)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e403 = (*c_4);
return dot(_e403, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5812_: f32;
var phi_5813_: vec3<f32>;
var phi_5814_: f32;
let _e407 = (*c_5);
let _e411 = given.uTouch[0u];
(*c_5) = (min(_e407, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e411)));
let _e415 = (*c_5);
let _e418 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e415, vec3((1f + (select(1.1f, 0.7f, (_e418 < 0f)) * _e418)))), vec3<f32>(0f, 0f, 0f));
let _e426 = (*c_5);
param_2 = _e426;
let _e427 = worldLight_f((&param_2));
let _e430 = given.uTouch[3u];
phi_5812_ = _e427;
if (_e430 > 0f) {
let _e432 = (*c_5);
(*c_5) = max((_e432 + vec3((_e430 * (1f - (2f * min(_e427, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e440 = (*c_5);
param_3 = _e440;
let _e441 = worldLight_f((&param_3));
phi_5812_ = _e441;
}
let _e443 = phi_5812_;
let _e445 = given.uToned;
if (_e445 > 0f) {
let _e447 = clamp(_e443, 0f, 1f);
if (_e447 < 0.5f) {
let _e451 = given.uTones[0i];
let _e454 = given.uTones[1i];
phi_5813_ = mix(_e451, _e454, vec3(smoothstep(0f, 0.5f, _e447)));
} else {
let _e460 = given.uTones[1i];
let _e463 = given.uTones[2i];
phi_5813_ = mix(_e460, _e463, vec3(smoothstep(0.5f, 1f, _e447)));
}
let _e468 = phi_5813_;
let _e469 = (*c_5);
(*c_5) = mix(_e469, _e468, vec3(_e445));
}
let _e472 = (*c_5);
param_4 = _e472;
let _e473 = worldLight_f((&param_4));
let _e475 = (*c_5);
let _e478 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e473), _e475, vec3((1f + (select(1.2f, 1f, (_e478 < 0f)) * _e478)))), vec3<f32>(0f, 0f, 0f));
let _e488 = given.uMist[3u];
if (_e488 > 0f) {
let _e491 = (*p_1)[1u];
let _e493 = clamp((0.5f + _e491), 0f, 1f);
let _e495 = given.uMistFrom;
if (_e495 < 0f) {
phi_5814_ = mix(1f, (1f - _e493), -(_e495));
} else {
phi_5814_ = mix(1f, _e493, _e495);
}
let _e502 = phi_5814_;
let _e503 = (*c_5);
let _e505 = given.uMist;
(*c_5) = mix(_e503, _e505.xyz, vec3(clamp((_e488 * mix(1f, (1.4f * _e502), abs(_e495))), 0f, 1f)));
}
let _e514 = (*c_5);
let _e516 = given.uEdge;
let _e517 = (*p_1);
return (_e514 * (1f - (_e516 * smoothstep(0.3f, 1.05f, length((_e517 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e403 = (*light);
(*light) = max(_e403, vec3<f32>(0f, 0f, 0f));
let _e405 = (*light);
let _e406 = (*light);
let _e410 = (*light);
(*light) = ((_e405 * (vec3<f32>(1f, 1f, 1f) + (_e406 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e410));
let _e413 = (*light);
return pow(_e413, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e403 = (*a);
let _e404 = cos(_e403);
let _e405 = (*a);
let _e406 = sin(_e405);
return mat2x2<f32>(vec2<f32>(_e404, -(_e406)), vec2<f32>(_e406, _e404));
}
fn tbDye_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e403 = (*c_6);
let _e404 = (*c_6);
return (_e403 * _e404);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_308_: bool;
var phi_315_: bool;
var phi_322_: bool;
let _e404 = (*uv)[0u];
let _e405 = (_e404 < 0f);
phi_308_ = _e405;
if !(_e405) {
let _e407 = (*uv)[0u];
phi_308_ = (_e407 > 1f);
}
let _e410 = phi_308_;
phi_315_ = _e410;
if !(_e410) {
let _e413 = (*uv)[1u];
phi_315_ = (_e413 < 0f);
}
let _e416 = phi_315_;
phi_322_ = _e416;
if !(_e416) {
let _e419 = (*uv)[1u];
phi_322_ = (_e419 > 1f);
}
let _e422 = phi_322_;
if _e422 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e423 = (*uv);
let _e424 = textureSample(uMapT, uMapS, _e423);
return _e424;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e408 = (*p_2);
let _e409 = floor(_e408);
let _e410 = (*p_2);
let _e411 = fract(_e410);
f = ((_e411 * _e411) * (vec2<f32>(3f, 3f) - (_e411 * 2f)));
param_5 = _e409;
let _e416 = hash21_f((&param_5));
param_6 = (_e409 + vec2<f32>(1f, 0f));
let _e418 = hash21_f((&param_6));
let _e420 = f[0u];
param_7 = (_e409 + vec2<f32>(0f, 1f));
let _e423 = hash21_f((&param_7));
param_8 = (_e409 + vec2<f32>(1f, 1f));
let _e425 = hash21_f((&param_8));
let _e426 = f[0u];
let _e429 = f[1u];
return mix(mix(_e416, _e418, _e420), mix(_e423, _e425, _e426), _e429);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_5442_: f32;
var phi_5441_: f32;
var phi_5440_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5442_ = 0.5f;
phi_5441_ = 0f;
phi_5440_ = 0i;
loop {
let _e406 = phi_5442_;
let _e408 = phi_5441_;
let _e410 = phi_5440_;
local = _e408;
if (_e410 < 5i) {
let _e412 = (*p_3);
param_9 = _e412;
let _e413 = noise_f((&param_9));
param_10 = 0.5f;
let _e416 = rot_f((&param_10));
let _e417 = (*p_3);
(*p_3) = (((_e416 * _e417) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e406 * 0.5f);
local_2 = (_e408 + (_e406 * _e413));
continue;
} else {
break;
}
continuing {
let _e427 = local_1;
phi_5442_ = _e427;
let _e430 = local_2;
phi_5441_ = _e430;
phi_5440_ = (_e410 + 1i);
}
}
let _e424 = local;
return _e424;
}
fn tbEdge_f(x: ptr<function, f32>) -> vec4<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var phi_5444_: vec4<f32>;
var phi_5443_: i32;
var local_3: vec4<f32>;
var local_4: vec4<f32>;
phi_5444_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5443_ = 0i;
loop {
let _e407 = phi_5444_;
let _e409 = phi_5443_;
local_3 = _e407;
if (_e409 < 5i) {
let _e413 = ((f32(_e409) + 0.5f) * 0.2f);
let _e414 = (*x);
param_11 = vec2<f32>(_e414, _e413);
let _e416 = piece_f((&param_11));
let _e418 = (*x);
param_12 = vec2<f32>((_e418 - 0.02f), _e413);
let _e421 = piece_f((&param_12));
let _e422 = (*x);
param_13 = vec2<f32>((_e422 + 0.02f), _e413);
let _e425 = piece_f((&param_13));
local_4 = (_e407 + ((_e416 * 0.5f) + ((_e421 + _e425) * 0.25f)));
continue;
} else {
break;
}
continuing {
let _e436 = local_4;
phi_5444_ = _e436;
phi_5443_ = (_e409 + 1i);
}
}
let _e432 = local_3;
return (_e432 * vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f));
}
fn tbRing_f(d: ptr<function, f32>, fall: ptr<function, f32>) -> f32 {
let _e404 = (*d);
let _e405 = (*fall);
let _e408 = (_e404 - ((1f - _e405) * 1.25f));
let _e413 = (*fall);
let _e415 = (*fall);
return ((exp(((_e408 * -11.111111f) * (_e408 * 11.111111f))) * _e413) * _e415);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e405 = (*p_4);
param_14 = _e405;
let _e406 = hash21_f((&param_14));
let _e407 = (*p_4);
param_15 = ((_e407 + vec2(_e406)) + vec2<f32>(17.3f, 17.3f));
let _e411 = hash21_f((&param_15));
return vec2<f32>(_e406, _e411);
}
fn tbCoins_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_16: vec2<f32>;
var param_17: f32;
var h_1: vec2<f32>;
var param_18: vec2<f32>;
var phi_5471_: f32;
var phi_5470_: i32;
var phi_5472_: i32;
var phi_5477_: f32;
var phi_5476_: f32;
var phi_5474_: i32;
var phi_5482_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e407 = (*p_5);
let _e410 = given.uTime;
param_16 = (((_e407 * 1.9f) + (vec2<f32>(sin((_e410 * 0.1f)), cos((_e410 * 0.13f))) * 0.05f)) + vec2<f32>(30.6f, 30.6f));
let _e419 = noise_f((&param_16));
let _e420 = smoothstep(0.05f, 0.5f, _e419);
if (_e420 < 0.004f) {
return 0f;
}
phi_5471_ = 0f;
phi_5470_ = 0i;
loop {
let _e423 = phi_5471_;
let _e425 = phi_5470_;
local_5 = _e423;
if (_e425 < 2i) {
let _e427 = f32(_e425);
let _e434 = (*p_5)[1u];
let _e441 = (*p_5)[0u];
param_17 = (0.5f + _e427);
let _e448 = rot_f((&param_17));
let _e449 = (*p_5);
let _e452 = ((_e448 * (_e449 + (vec2<f32>(sin((((_e410 * 0.31f) + (_e427 * 2f)) + (_e434 * 2f))), cos((((_e410 * 0.23f) + _e427) + (_e441 * 2f)))) * 0.05f))) * (2.7f + (2.2f * _e427)));
phi_5472_ = 0i;
phi_5477_ = _e423;
loop {
let _e456 = phi_5472_;
let _e458 = phi_5477_;
local_6 = _e458;
if (_e456 <= 1i) {
phi_5476_ = _e458;
phi_5474_ = 0i;
loop {
let _e461 = phi_5476_;
let _e463 = phi_5474_;
local_7 = _e461;
if (_e463 <= 1i) {
let _e468 = (floor((_e452 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32(_e463), f32(_e456)));
param_18 = ((_e468 + vec2<f32>(7.7f, 7.7f)) + vec2((_e427 * 31f)));
let _e473 = hash22_f((&param_18));
h_1 = _e473;
let _e480 = h_1[0u];
let _e486 = h_1[1u];
let _e493 = h_1[0u];
let _e496 = (0.24f * fract((_e493 * 13.7f)));
let _e499 = ((_e452 - (((_e468 + vec2<f32>(0.5f, 0.5f)) + ((_e473 - vec2<f32>(0.5f, 0.5f)) * 0.6f)) + (vec2<f32>(sin(((_e410 * 0.37f) + (_e480 * 40f))), cos(((_e410 * 0.29f) + (_e486 * 40f)))) * 0.1f))) * vec2<f32>(1f, 1.25f));
let _e501 = (_e496 + 0.29f);
if (dot(_e499, _e499) > (_e501 * _e501)) {
phi_5482_ = _e461;
continue;
}
let _e505 = h_1[1u];
let _e513 = h_1[0u];
phi_5482_ = (_e461 + (((0.4f + (0.6f * (0.5f + (0.5f * sin(((_e410 * 0.21f) + (_e505 * 50f))))))) * (0.5f + (0.5f * _e513))) * (1f - smoothstep((_e496 + 0.050000004f), _e501, length(_e499)))));
continue;
} else {
break;
}
continuing {
let _e524 = phi_5482_;
phi_5476_ = _e524;
phi_5474_ = (_e463 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5472_ = (_e456 + 1i);
let _e538 = local_7;
phi_5477_ = _e538;
}
}
continue;
} else {
break;
}
continuing {
let _e533 = local_6;
phi_5471_ = _e533;
phi_5470_ = (_e425 + 1i);
}
}
let _e529 = local_5;
return (_e529 * _e420);
}
fn tbSound_f() -> vec3<f32> {
var c_7: vec3<f32>;
let _e404 = given.uDrone;
let _e406 = given.uPad;
let _e409 = given.uTexture;
let _e412 = given.uPhrase;
let _e415 = given.uHits;
let _e416 = ((((_e404 + _e406) + _e409) + _e412) + _e415);
let _e419 = given.uKind[0i];
let _e423 = given.uKind[1i];
let _e428 = given.uKind[2i];
let _e433 = given.uKind[3i];
let _e438 = given.uKind[4i];
let _e443 = ((((((_e419 * _e404) + (_e423 * _e406)) + (_e428 * _e409)) + (_e433 * _e412)) + (_e438 * _e415)) / vec3(max(_e416, 0.001f)));
c_7 = _e443;
let _e445 = c_7[0u];
let _e447 = c_7[1u];
let _e449 = c_7[2u];
let _e454 = (_e443 / vec3(max(max(_e445, max(_e447, _e449)), 0.2f)));
c_7 = _e454;
return mix(vec3<f32>(1f, 1f, 1f), _e454, vec3(clamp((_e416 * 1.4f), 0f, 1f)));
}
fn tbStone_f(p_6: ptr<function, vec2<f32>>, id: ptr<function, f32>, dark: ptr<function, f32>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec2<f32>;
let _e412 = (*p_6);
let _e414 = (*id);
param_19 = ((_e412 * 2.3f) + vec2((_e414 * 40f)));
let _e418 = fbm_f((&param_19));
param_20 = 0.6f;
let _e419 = rot_f((&param_20));
let _e420 = (*p_6);
let _e426 = (*id);
param_21 = (((((_e419 * _e420) * vec2<f32>(1.6f, 3.4f)) + vec2((_e418 * 1.6f))) + vec2((_e426 * 17f))) + vec2<f32>(9f, 9f));
let _e431 = fbm_f((&param_21));
let _e438 = (*p_6);
param_22 = (_e438 * 120f);
let _e440 = noise_f((&param_22));
let _e443 = given.uKind[0i];
param_23 = _e443;
let _e444 = tbDye_f((&param_23));
let _e448 = (*id);
let _e458 = given.uKind[3i];
param_24 = _e458;
let _e459 = tbDye_f((&param_24));
let _e464 = (*dark);
let _e466 = (*p_6);
param_25 = ((_e466 * 60f) + vec2<f32>(3f, 3f));
let _e469 = noise_f((&param_25));
return ((((mix(vec3<f32>(0.2f, 0.2f, 0.2f), _e444, vec3<f32>(0.72f, 0.72f, 0.72f)) * ((0.34f + (0.8f * _e418)) + (0.5f * (_e448 - 0.5f)))) * (0.82f + (0.36f * _e440))) + (((_e459 * 0.22f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((1f - smoothstep(0f, 0.035f, abs((_e431 - 0.5f)))) * smoothstep(0.3f, 0.6f, _e418)))) * (1f - ((0.4f * _e464) * smoothstep(0.7f, 0.75f, _e469))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e403 = (*n);
return fract((sin((_e403 * 127.1f)) * 43758.547f));
}
fn tbWood_f(p_7: ptr<function, vec2<f32>>, fine: ptr<function, f32>) -> vec3<f32> {
var param_26: f32;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var g: vec2<f32>;
var k: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var phi_5483_: f32;
var phi_5598_: f32;
var phi_5492_: f32;
var phi_5485_: f32;
var phi_5489_: f32;
var phi_5488_: f32;
var phi_5494_: f32;
var phi_5557_: f32;
var phi_5504_: f32;
var phi_1671_: bool;
var phi_1678_: bool;
var phi_1685_: bool;
var phi_1692_: bool;
var phi_5528_: f32;
var phi_5527_: vec3<f32>;
var phi_5529_: vec3<f32>;
var phi_5532_: vec3<f32>;
var phi_5547_: vec3<f32>;
var phi_5614_: vec3<f32>;
var phi_5613_: vec3<f32>;
var phi_1920_: bool;
var phi_1927_: bool;
var phi_1934_: bool;
var phi_5605_: f32;
var phi_5604_: f32;
let _e428 = given.uOwn[0i];
let _e429 = (_e428 != 0f);
phi_5483_ = 0.21f;
if _e429 {
phi_5483_ = (0.21f * exp2(((-1.7f * max(_e428, 0f)) - (1.15f * min(_e428, 0f)))));
}
let _e438 = phi_5483_;
let _e441 = given.uOwn[1i];
let _e442 = max(_e441, 0f);
let _e444 = max(-(_e441), 0f);
let _e447 = given.uOwn[6i];
let _e448 = max(_e447, 0f);
let _e451 = given.uOwn[2i];
let _e452 = max(_e451, 0f);
let _e454 = max(-(_e451), 0f);
let _e457 = given.uOwn[3i];
let _e458 = max(_e457, 0f);
let _e459 = (*p_7);
let _e460 = (_e444 > 0f);
phi_5598_ = 1f;
phi_5492_ = 0f;
if _e460 {
let _e461 = (_e438 * 2.6f);
let _e463 = (*p_7)[0u];
let _e464 = (_e463 / _e461);
let _e465 = (_e464 * 2f);
let _e480 = (*p_7)[1u];
(*p_7)[1u] = (_e480 + (((_e444 * abs((fract(_e464) - 0.5f))) * _e461) * 0.9f));
phi_5598_ = (((0.5f - abs((fract(_e465) - 0.5f))) * 0.5f) * _e461);
phi_5492_ = floor(_e465);
}
let _e483 = phi_5598_;
let _e485 = phi_5492_;
let _e487 = (*p_7)[1u];
let _e489 = floor((_e487 / _e438));
let _e490 = (*p_7)[1u];
let _e492 = fract((_e490 / _e438));
let _e494 = (*p_7)[0u];
param_26 = ((_e489 * 7.3f) + 1.7f);
let _e497 = hash11_f((&param_26));
let _e499 = (_e494 + (_e497 * 3.1f));
phi_5485_ = 1.9f;
if (_e428 > 0f) {
phi_5485_ = (1.9f * exp2((-0.9f * _e428)));
}
let _e505 = phi_5485_;
let _e506 = (_e442 > 0f);
phi_5489_ = _e505;
phi_5488_ = _e499;
if _e506 {
phi_5489_ = exp2(mix(log2(_e505), log2(_e438), _e442));
phi_5488_ = (_e499 + (((_e442 * 0.5f) * _e438) * (_e489 - (floor((_e489 / 2f)) * 2f))));
}
let _e520 = phi_5489_;
let _e522 = phi_5488_;
let _e523 = (_e522 / _e520);
let _e525 = fract(_e523);
param_27 = vec2<f32>(((_e489 * 1.37f) + 3.1f), ((floor(_e523) * 2.11f) + 0.7f));
let _e531 = hash21_f((&param_27));
phi_5494_ = _e531;
if _e460 {
param_28 = vec2<f32>((_e531 * 7f), _e485);
let _e534 = hash21_f((&param_28));
phi_5494_ = mix(_e531, _e534, _e444);
}
let _e537 = phi_5494_;
let _e541 = (*p_7)[1u];
let _e543 = (_e537 * 9f);
g = vec2<f32>(((_e522 * 0.9f) + (_e537 * 31f)), ((_e541 * 15f) + _e543));
if (_e428 < 0f) {
let _e551 = (((_e492 - 0.35f) - (0.3f * _e537)) * _e438);
let _e553 = g[1u];
let _e554 = g[1u];
g[1u] = mix(_e553, (((_e554 * 0.55f) + ((46f * (0.06f + ((_e551 * _e551) * 2.2f))) * (1f - ((1.5f * (_e525 - 0.5f)) * select(-1f, 1f, (_e537 > 0.5f)))))) - (3f * _e525)), -(_e428));
}
let _e571 = (_e448 > 0f);
phi_5557_ = 0f;
if _e571 {
let _e585 = vec2<f32>(((_e525 * _e520) - (_e520 * (0.2f + (0.6f * fract((_e537 * 13.7f)))))), (((_e492 - 0.3f) - (0.4f * fract((_e537 * 29.3f)))) * _e438));
k = _e585;
let _e587 = length((_e585 * vec2<f32>(0.55f, 1.5f)));
let _e589 = (-(_e587) * _e587);
let _e595 = step(0.35f, fract((_e537 * 51.1f)));
let _e603 = k[1u];
let _e607 = k[1u];
let _e612 = g[1u];
g[1u] = (_e612 + (((((_e448 * 1.1f) * _e595) * exp((_e589 * 190f))) * select(-1f, 1f, (_e603 > 0f))) * smoothstep(0f, 0.02f, abs(_e607))));
phi_5557_ = ((_e448 * exp((_e589 * 900f))) * _e595);
}
let _e615 = phi_5557_;
let _e616 = g;
param_29 = (_e616 * vec2<f32>(0.55f, 0.4f));
let _e618 = fbm_f((&param_29));
let _e620 = g[1u];
let _e625 = g[0u];
let _e627 = (_e537 * 6f);
let _e632 = sin((((_e620 * 4.2f) + (_e618 * 9f)) + (2f * sin(((_e625 * 0.7f) + _e627)))));
phi_5504_ = _e632;
if _e506 {
param_30 = (_e537 * 91f);
let _e635 = hash11_f((&param_30));
param_31 = ((_e537 * 37f) + 2f);
let _e642 = hash11_f((&param_31));
param_32 = _e627;
let _e648 = rot_f((&param_32));
let _e649 = (_e648 * vec2<f32>(((_e525 * _e520) - (((_e635 * 1.6f) - 0.3f) * _e438)), ((_e492 - ((_e642 * 1.6f) - 0.3f)) * _e438)));
param_33 = (((_e649 / vec2(_e438)) * 2.5f) + vec2((_e537 * 20f)));
let _e664 = noise_f((&param_33));
phi_5504_ = mix(_e632, sin(((((length((_e649 * vec2<f32>(1f, 1.15f))) / _e438) * (26f + (16f * _e537))) + (_e618 * 3f)) + (2.5f * _e664))), _e442);
}
let _e670 = phi_5504_;
let _e671 = g[0u];
let _e673 = g[1u];
param_34 = vec2<f32>((_e671 * 2.2f), (_e673 * 7f));
let _e676 = noise_f((&param_34));
(*fine) = _e676;
let _e677 = g[0u];
let _e679 = g[1u];
param_35 = vec2<f32>((_e677 * 6f), (_e679 * 13f));
let _e682 = noise_f((&param_35));
let _e688 = (*fine);
let _e692 = (_e537 - 0.5f);
let _e698 = ((((0.46f + ((0.2f * _e670) * (0.35f + (0.65f * _e618)))) + (0.2f * (_e688 - 0.5f))) + (0.34f * _e692)) - ((0.1f * step(0.72f, _e682)) * _e682));
let _e701 = mix(vec3<f32>(0.07f, 0.034f, 0.018f), vec3<f32>(0.42f, 0.235f, 0.115f), vec3(clamp(_e698, 0f, 1f)));
let _e704 = mix(_e701, (_e701 * vec3<f32>(1.08f, 0.94f, 0.82f)), vec3(_e618));
phi_1671_ = _e429;
if !(_e429) {
phi_1671_ = (_e441 != 0f);
}
let _e708 = phi_1671_;
phi_1678_ = _e708;
if !(_e708) {
phi_1678_ = (_e451 != 0f);
}
let _e712 = phi_1678_;
phi_1685_ = _e712;
if !(_e712) {
phi_1685_ = (_e457 > 0f);
}
let _e716 = phi_1685_;
phi_1692_ = _e716;
if !(_e716) {
phi_1692_ = (_e447 > 0f);
}
let _e720 = phi_1692_;
phi_5613_ = _e704;
if _e720 {
phi_5528_ = _e698;
phi_5527_ = _e704;
if _e460 {
let _e726 = (((_e485 - (floor((_e485 / 2f)) * 2f)) * 2f) - 1f);
phi_5528_ = (_e698 + ((_e444 * 0.12f) * _e726));
phi_5527_ = (_e704 * (1f + ((_e444 * 0.2f) * _e726)));
}
let _e735 = phi_5528_;
let _e737 = phi_5527_;
let _e744 = (_e737 * (1f + ((0.7f * max(_e442, (abs(_e428) * 0.8f))) * _e692)));
phi_5529_ = _e744;
if (_e452 > 0f) {
phi_5529_ = mix(_e744, mix(vec3<f32>(0.3f, 0.27f, 0.23f), vec3<f32>(0.8f, 0.77f, 0.71f), vec3(clamp((0.25f + (_e735 * 0.9f)), 0f, 1f))), vec3(_e452));
}
let _e754 = phi_5529_;
phi_5532_ = _e754;
if (_e454 > 0f) {
param_36 = (_e459 + vec2((_e537 * 3f)));
param_37 = _e537;
param_38 = 1f;
let _e759 = tbStone_f((&param_36), (&param_37), (&param_38));
let _e762 = (*fine);
(*fine) = mix(_e762, 0.5f, _e454);
phi_5532_ = mix(_e754, _e759, vec3(_e454));
}
let _e765 = phi_5532_;
phi_5547_ = _e765;
if (_e458 > 0f) {
param_39 = ((_e459 * vec2<f32>(5f, 11f)) + vec2((_e537 * 8f)));
let _e771 = fbm_f((&param_39));
let _e772 = (*fine);
param_40 = ((_e537 * 57f) + 0.3f);
let _e782 = hash11_f((&param_40));
let _e788 = given.uKind[i32(min((_e782 * 5f), 4f))];
param_41 = _e788;
let _e789 = tbDye_f((&param_41));
phi_5547_ = mix(_e765, (_e789 * (0.5f + (0.75f * _e735))), vec3(((_e458 * (1f - (_e448 * smoothstep(0.5f, 0.58f, (_e771 + (0.16f * (_e772 - 0.5f))))))) * 0.93f)));
}
let _e797 = phi_5547_;
phi_5614_ = _e797;
if _e571 {
let _e800 = (*p_7)[1u];
param_42 = vec2<f32>(((_e522 * 1.3f) + _e543), ((_e800 * 34f) + (_e537 * 5f)));
let _e805 = noise_f((&param_42));
param_43 = vec2<f32>(((_e522 * 1.1f) + (_e537 * 21f)), ((_e489 * 3f) + (_e492 * 1.3f)));
let _e815 = noise_f((&param_43));
param_44 = ((_e459 * 2.2f) + vec2<f32>(40f, 40f));
let _e830 = fbm_f((&param_44));
phi_5614_ = (((_e797 * (1f - (((0.8f * _e448) * (1f - smoothstep(0f, 0.055f, abs((_e805 - 0.5f))))) * smoothstep(0.52f, 0.66f, _e815)))) * (1f - (0.6f * _e615))) * (1f - ((0.35f * _e448) * smoothstep(0.45f, 0.75f, _e830))));
}
let _e836 = phi_5614_;
phi_5613_ = _e836;
}
let _e838 = phi_5613_;
let _e841 = (min(_e492, (1f - _e492)) * _e438);
let _e844 = (min(_e525, (1f - _e525)) * _e520);
let _e848 = (_e447 > 0f);
phi_1920_ = _e848;
if !(_e848) {
phi_1920_ = (_e451 < 0f);
}
let _e852 = phi_1920_;
phi_1927_ = _e852;
if !(_e852) {
phi_1927_ = (_e441 != 0f);
}
let _e856 = phi_1927_;
phi_1934_ = _e856;
if !(_e856) {
let _e860 = given.uOwn[5i];
phi_1934_ = (_e860 < 0f);
}
let _e863 = phi_1934_;
phi_5605_ = (smoothstep(0f, 0.004f, _e841) * smoothstep(0f, 0.003f, _e844));
phi_5604_ = _e841;
if _e863 {
let _e867 = ((1f + (1.6f * _e448)) + (1.2f * _e454));
param_45 = (_e459 * 30f);
let _e871 = noise_f((&param_45));
let _e874 = (_e841 + (((_e448 + _e454) * 0.006f) * (_e871 - 0.6f)));
let _e883 = tbPx;
phi_5605_ = mix(((smoothstep(0f, 0.004f, (_e874 / _e867)) * smoothstep(0f, 0.003f, (_e844 / _e867))) * mix(1f, smoothstep(0f, 0.003f, _e483), _e444)), 1f, (0.7f * smoothstep(0.004f, 0.02f, _e883)));
phi_5604_ = _e874;
}
let _e888 = phi_5605_;
let _e890 = phi_5604_;
return ((_e838 * (0.16f + (0.84f * _e888))) * (1f + (0.3f * ((1f - smoothstep(0.004f, 0.016f, _e890)) * _e888))));
}
fn tbCloth_f(p_8: ptr<function, vec2<f32>>, fine_1: ptr<function, f32>) -> vec3<f32> {
var param_46: vec2<f32>;
var q_1: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var t: vec2<f32>;
var id_1: vec2<f32>;
var f_1: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var cf: vec2<f32>;
var param_57: vec2<f32>;
var d_1: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec3<f32>;
var b: vec2<f32>;
var e: vec2<f32>;
var k_1: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var phi_5615_: f32;
var phi_5616_: f32;
var phi_2199_: bool;
var phi_2206_: bool;
var phi_2213_: bool;
var phi_5647_: f32;
var phi_5621_: f32;
var phi_5623_: f32;
var phi_5622_: f32;
var phi_5630_: f32;
var phi_5627_: f32;
var phi_5624_: f32;
var phi_5625_: f32;
var phi_5633_: f32;
var phi_5675_: f32;
var phi_5666_: f32;
var phi_5657_: f32;
var phi_5641_: f32;
var phi_5653_: vec3<f32>;
var phi_5654_: vec3<f32>;
var phi_5676_: vec3<f32>;
var phi_5677_: vec3<f32>;
let _e438 = (*p_8);
param_46 = ((_e438 * 1.1f) + vec2<f32>(4f, 4f));
let _e441 = fbm_f((&param_46));
let _e442 = (*p_8);
let _e443 = (*p_8);
param_47 = ((_e443 * 2.6f) + vec2<f32>(1f, 1f));
let _e446 = fbm_f((&param_47));
let _e447 = (*p_8);
param_48 = ((_e447 * 2.6f) + vec2<f32>(9f, 9f));
let _e450 = fbm_f((&param_48));
let _e453 = (_e442 + (vec2<f32>(_e446, _e450) * 0.01f));
q_1 = _e453;
let _e456 = given.uOwn[0i];
let _e461 = (96f * exp2((_e456 * select(1.2f, 2.1f, (_e456 < 0f)))));
let _e462 = (_e453 * _e461);
t = _e462;
id_1 = floor(_e462);
f_1 = (fract(_e462) - vec2<f32>(0.5f, 0.5f));
let _e467 = id_1[0u];
let _e469 = id_1[1u];
let _e470 = (_e467 + _e469);
let _e474 = (_e470 - (floor((_e470 / 2f)) * 2f));
let _e476 = f_1[1u];
let _e480 = f_1[0u];
let _e486 = f_1[0u];
let _e489 = f_1[1u];
let _e495 = mix((cos((_e486 * 3.1415927f)) * (0.62f + (0.38f * cos((_e489 * 3.1415927f))))), (cos((_e476 * 3.1415927f)) * (0.62f + (0.38f * cos((_e480 * 3.1415927f))))), _e474);
let _e496 = id_1[0u];
param_49 = ((_e496 * 1.31f) + 5f);
let _e499 = hash11_f((&param_49));
let _e500 = id_1[1u];
param_50 = ((_e500 * 1.73f) + 11f);
let _e503 = hash11_f((&param_50));
let _e504 = mix(_e499, _e503, _e474);
let _e505 = id_1[0u];
let _e508 = t[1u];
let _e512 = t[0u];
let _e514 = id_1[1u];
let _e517 = vec2(_e474);
param_51 = mix(vec2<f32>((_e505 * 3.1f), (_e508 * 0.35f)), vec2<f32>((_e512 * 0.35f), (_e514 * 3.1f)), _e517);
let _e519 = noise_f((&param_51));
let _e522 = given.uRes[1u];
let _e524 = given.uSize;
let _e530 = given.uOwn[5i];
phi_5615_ = ((_e522 * (0.5f + _e524)) / _e461);
if (_e530 < 0f) {
let _e532 = tbPx;
phi_5615_ = (1f / (max(_e532, 0.00001f) * _e461));
}
let _e537 = phi_5615_;
phi_5616_ = _e537;
if (_e456 > 0f) {
phi_5616_ = (_e537 * (1f - (0.7f * _e456)));
}
let _e543 = phi_5616_;
let _e544 = smoothstep(1.6f, 4f, _e543);
(*fine_1) = mix(0.6f, _e495, _e544);
let _e558 = ((0.5f + (_e544 * (((0.34f * (_e495 - 0.6f)) + (0.16f * (_e504 - 0.5f))) + (0.14f * (_e519 - 0.5f))))) + (0.55f * (_e441 - 0.5f)));
let _e562 = (_e456 != 0f);
phi_2199_ = _e562;
if !(_e562) {
let _e566 = given.uOwn[1i];
phi_2199_ = (_e566 != 0f);
}
let _e569 = phi_2199_;
phi_2206_ = _e569;
if !(_e569) {
let _e573 = given.uOwn[2i];
phi_2206_ = (_e573 != 0f);
}
let _e576 = phi_2206_;
phi_2213_ = _e576;
if !(_e576) {
let _e580 = given.uOwn[3i];
phi_2213_ = (_e580 > 0f);
}
let _e583 = phi_2213_;
phi_5677_ = mix(vec3<f32>(0.035f, 0.07f, 0.068f), vec3<f32>(0.15f, 0.24f, 0.215f), vec3(clamp(_e558, 0f, 1f)));
if _e583 {
let _e585 = max(-(_e456), 0f);
let _e586 = max(_e456, 0f);
let _e589 = given.uOwn[1i];
let _e590 = max(_e589, 0f);
let _e592 = max(-(_e589), 0f);
let _e595 = given.uOwn[2i];
let _e596 = max(_e595, 0f);
let _e598 = max(-(_e595), 0f);
let _e601 = given.uOwn[3i];
let _e602 = max(_e601, 0f);
phi_5647_ = _e558;
phi_5621_ = 0f;
if (_e585 > 0f) {
let _e604 = t[0u];
let _e606 = f_1[1u];
let _e609 = t[1u];
let _e612 = t[0u];
let _e614 = t[1u];
let _e616 = f_1[0u];
param_52 = mix(vec2<f32>(((_e604 * 9f) + (_e606 * 6f)), (_e609 * 2.2f)), vec2<f32>((_e612 * 2.2f), ((_e614 * 9f) + (_e616 * 6f))), _e517);
let _e621 = noise_f((&param_52));
let _e622 = (_e585 * _e544);
phi_5647_ = (_e558 + (_e622 * ((0.28f * (_e621 - 0.5f)) + (0.5f * (_e495 - 0.75f)))));
phi_5621_ = -(((_e622 * 0.75f) * (1f - smoothstep(0.1f, 0.45f, _e495))));
}
let _e636 = phi_5647_;
let _e638 = phi_5621_;
phi_5623_ = _e638;
phi_5622_ = 0.5f;
if (_e586 > 0f) {
let _e641 = q_1[0u];
let _e642 = (_e641 * 26f);
let _e643 = floor(_e642);
param_53 = (_e643 + 3f);
let _e647 = hash11_f((&param_53));
param_54 = ((_e643 + (step(0f, ((fract(_e642) - 0.15f) - (0.7f * _e647))) * 0.5f)) + 0.7f);
let _e654 = hash11_f((&param_54));
phi_5623_ = (_e638 + ((_e586 * 0.55f) * (_e654 - 0.5f)));
phi_5622_ = mix(0.5f, _e654, _e586);
}
let _e661 = phi_5623_;
let _e663 = phi_5622_;
phi_5630_ = _e661;
phi_5627_ = _e663;
if (_e592 > 0f) {
let _e666 = exp2((-0.5f * _e456));
let _e667 = (0.36f * _e666);
let _e669 = q_1[1u];
let _e671 = q_1[0u];
let _e681 = ((_e669 + (((_e592 * abs((fract((_e671 / _e667)) - 0.5f))) * _e667) * 1.1f)) / (_e666 * 0.1512f));
let _e682 = floor(_e681);
param_55 = ((_e682 * 3.7f) + 0.2f);
let _e686 = hash11_f((&param_55));
param_56 = (((_e682 - 1f) * 3.7f) + 0.2f);
let _e690 = hash11_f((&param_56));
let _e699 = q_1[0u];
phi_5630_ = ((_e661 + ((_e592 * 0.8f) * (mix(_e690, _e686, smoothstep(0f, 0.05f, fract(_e681))) - 0.5f))) + ((_e592 * 0.1f) * (step(0.5f, fract((_e699 / _e667))) - 0.5f)));
phi_5627_ = mix(_e663, _e686, _e592);
}
let _e707 = phi_5630_;
let _e709 = phi_5627_;
phi_5675_ = 1f;
phi_5666_ = 1f;
phi_5657_ = _e709;
phi_5641_ = _e707;
if (_e590 > 0f) {
let _e713 = (0.235f * exp2((-0.7f * _e456)));
let _e715 = (_e453 / vec2(_e713));
let _e717 = fract(_e715);
cf = _e717;
param_57 = (floor(_e715) + vec2<f32>(4.4f, 4.4f));
let _e719 = hash21_f((&param_57));
let _e721 = fract((_e719 * 23f));
if (_e721 < 0.3f) {
let _e724 = cf[0u];
let _e726 = cf[1u];
phi_5625_ = (_e724 - _e726);
} else {
if (_e721 < 0.6f) {
let _e730 = cf[0u];
let _e732 = cf[1u];
phi_5624_ = ((_e730 + _e732) - 1f);
} else {
phi_5624_ = 9f;
}
let _e736 = phi_5624_;
phi_5625_ = _e736;
}
let _e738 = phi_5625_;
let _e739 = step(0f, _e738);
let _e746 = cf[0u];
let _e747 = cf[0u];
let _e751 = cf[1u];
let _e752 = cf[1u];
let _e759 = (min(min(min(_e746, (1f - _e747)), min(_e751, (1f - _e752))), (abs(_e738) * 0.7f)) * _e713);
let _e768 = (_e717 - vec2<f32>(0.5f, 0.5f));
d_1 = _e768;
let _e769 = (_e590 * 0.5f);
let _e772 = d_1[0u];
let _e775 = d_1[1u];
let _e780 = tbSlope;
tbSlope = (_e780 + ((_e768 * _e769) * smoothstep(0.1f, 0.5f, max(abs(_e772), abs(_e775)))));
let _e790 = d_1[0u];
let _e792 = d_1[1u];
if (abs(_e790) > abs(_e792)) {
let _e795 = cf[1u];
phi_5633_ = _e795;
} else {
let _e796 = cf[0u];
phi_5633_ = _e796;
}
let _e798 = phi_5633_;
let _e809 = tbPx;
phi_5675_ = (1f + (((_e769 * step(0.35f, fract(((_e798 * _e713) * 70f)))) * (1f - smoothstep(0.0006f, 0.0016f, abs((_e759 - 0.016f))))) * (1f - smoothstep(0.002f, 0.006f, _e809))));
phi_5666_ = (mix(1f, ((smoothstep(0f, 0.03f, _e759) * 0.5f) + 0.5f), _e590) * mix(1f, smoothstep(0f, 0.006f, _e759), (0.6f * _e590)));
phi_5657_ = mix(_e709, fract(((_e719 * 7.7f) + (_e739 * 0.41f))), _e590);
phi_5641_ = (_e707 + ((_e590 * 0.75f) * (fract(((_e719 * 5.3f) + (_e739 * 0.37f))) - 0.5f)));
}
let _e815 = phi_5675_;
let _e817 = phi_5666_;
let _e819 = phi_5657_;
let _e821 = phi_5641_;
let _e822 = (_e636 + _e821);
let _e832 = (mix(vec3<f32>(0.035f, 0.07f, 0.068f), vec3<f32>(0.15f, 0.24f, 0.215f), vec3(clamp(_e822, 0f, 1f))) * ((1f + (0.6f * min(_e821, 0f))) + (0.9f * max(_e821, 0f))));
phi_5653_ = _e832;
if (_e596 > 0f) {
phi_5653_ = mix(_e832, mix(vec3<f32>(0.34f, 0.31f, 0.27f), vec3<f32>(0.84f, 0.81f, 0.76f), vec3(clamp((0.35f + (_e822 * 0.85f)), 0f, 1f))), vec3(_e596));
}
let _e842 = phi_5653_;
phi_5654_ = _e842;
if (_e598 > 0f) {
let _e844 = (*p_8);
let _e846 = (*p_8);
param_58 = (_e846 * 17f);
let _e848 = noise_f((&param_58));
param_59 = ((_e844 * 46f) + vec2((3f * _e848)));
let _e852 = noise_f((&param_59));
let _e854 = (*p_8);
param_60 = (_e854 * 150f);
let _e856 = noise_f((&param_60));
let _e860 = (*p_8);
param_61 = (_e860 * 11f);
let _e862 = noise_f((&param_61));
let _e864 = ((0.3f * (_e852 + _e856)) + (0.2f * _e862));
param_62 = 1.1f;
let _e866 = rot_f((&param_62));
let _e867 = (*p_8);
let _e870 = (*p_8);
param_63 = (_e870 * 9f);
let _e872 = noise_f((&param_63));
param_64 = (((_e866 * _e867) * vec2<f32>(24f, 70f)) + vec2((4f * _e872)));
let _e876 = noise_f((&param_64));
let _e883 = given.uKind[0i];
param_65 = _e883;
let _e884 = tbDye_f((&param_65));
let _e900 = (*fine_1);
(*fine_1) = mix(_e900, (_e864 + 0.3f), _e598);
phi_5654_ = mix(_e842, (((((_e884 * 0.8f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.45f + (0.9f * (_e864 + 0.1f))) + (0.22f * (1f - smoothstep(0f, 0.06f, abs((_e876 - 0.5f))))))) * (1f + (1.1f * _e821))) * (0.6f + (0.8f * _e441))), vec3(_e598));
}
let _e904 = phi_5654_;
phi_5676_ = _e904;
if (_e602 > 0f) {
let _e910 = ((_e453 * (4.6f * exp2((0.6f * _e456)))) + vec2<f32>(0.4f, 0.4f));
b = floor(_e910);
e = fract(_e910);
let _e914 = b[0u];
let _e917 = e[0u];
param_66 = ((_e914 + 2.3f) + (0.5f * step(0.62f, _e917)));
let _e921 = hash11_f((&param_66));
let _e923 = b[1u];
let _e926 = e[1u];
param_67 = ((_e923 + 9.1f) + (0.5f * step(0.62f, _e926)));
let _e930 = hash11_f((&param_67));
k_1 = vec2<f32>(_e921, _e930);
let _e933 = k_1[0u];
let _e939 = given.uKind[i32(min((_e933 * 5f), 4f))];
param_68 = _e939;
let _e940 = tbDye_f((&param_68));
let _e942 = k_1[1u];
let _e948 = given.uKind[i32(min((_e942 * 5f), 4f))];
param_69 = _e948;
let _e949 = tbDye_f((&param_69));
let _e958 = given.uKind[i32(min((_e819 * 5f), 4f))];
param_70 = _e958;
let _e959 = tbDye_f((&param_70));
phi_5676_ = mix(_e904, (mix(mix(_e940, _e949, vec3(mix(0.5f, _e474, _e544))), _e959, vec3(clamp((1.6f * max(max(_e590, _e592), _e586)), 0f, 1f))) * (0.35f + (1.1f * clamp((_e822 - (0.6f * _e821)), 0f, 1f)))), vec3((_e602 * 0.95f)));
}
let _e976 = phi_5676_;
phi_5677_ = (_e976 * (_e817 * _e815));
}
let _e980 = phi_5677_;
let _e987 = given.uOwn[2i];
return mix(_e980, (_e980.yxz * vec3<f32>(0.9f, 1f, 1.05f)), vec3((((0.12f * _e504) * _e544) * (1f - abs(_e987)))));
}
fn tbFold_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var f_2: vec3<f32>;
let _e411 = (*p_9);
let _e412 = (*p_9);
param_71 = ((_e412 * 1.7f) + vec2<f32>(3f, 3f));
let _e415 = noise_f((&param_71));
let _e416 = (*p_9);
param_72 = ((_e416 * 1.7f) + vec2<f32>(17f, 17f));
let _e419 = noise_f((&param_72));
let _e422 = (_e411 + (vec2<f32>(_e415, _e419) * 0.3f));
param_73 = ((_e422 * vec2<f32>(2.1f, 1.3f)) + vec2<f32>(5f, 5f));
let _e425 = noise_f((&param_73));
param_74 = 0.9f;
let _e426 = rot_f((&param_74));
param_75 = (((_e426 * _e422) * vec2<f32>(4.2f, 1.9f)) + vec2<f32>(11f, 11f));
let _e430 = noise_f((&param_75));
param_76 = -0.7f;
let _e431 = rot_f((&param_76));
param_77 = (((_e431 * _e422) * vec2<f32>(6.4f, 3f)) + vec2<f32>(2f, 2f));
let _e435 = noise_f((&param_77));
let _e438 = ((vec3<f32>(_e425, _e430, _e435) * 2f) - vec3<f32>(1f, 1f, 1f));
f_2 = (vec3<f32>(1.02f, 1.02f, 1.02f) - sqrt(((_e438 * _e438) + vec3<f32>(0.003f, 0.006f, 0.012f))));
let _e444 = f_2[0u];
let _e446 = f_2[1u];
let _e448 = f_2[2u];
return ((((0.15f * _e444) * _e444) + (((0.075f * _e446) * _e446) * (0.4f + _e444))) + ((0.03f * _e448) * _e448));
}
fn tbDrops_f(p_10: ptr<function, vec2<f32>>, k_2: ptr<function, f32>, many: ptr<function, f32>, seed: ptr<function, f32>) -> vec4<f32> {
var o: vec4<f32>;
var h_2: vec2<f32>;
var param_78: vec2<f32>;
var phi_5445_: i32;
var phi_5446_: i32;
var phi_706_: bool;
var phi_777_: bool;
var phi_799_: bool;
var phi_818_: bool;
let _e409 = (*p_10);
let _e410 = (*many);
let _e411 = (_e409 * _e410);
o = vec4<f32>(0f, 0f, 0f, 0f);
phi_5445_ = 0i;
loop {
let _e415 = phi_5445_;
if (_e415 <= 1i) {
phi_5446_ = 0i;
loop {
let _e418 = phi_5446_;
if (_e418 <= 1i) {
let _e423 = (floor((_e411 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32(_e418), f32(_e415)));
let _e425 = (*seed);
param_78 = ((_e423 * 1.37f) + vec2(_e425));
let _e428 = hash22_f((&param_78));
h_2 = _e428;
let _e432 = (((_e411 - _e423) - vec2<f32>(0.2f, 0.2f)) - (_e428 * 0.6f));
let _e433 = dot(_e432, _e432);
let _e434 = (_e433 > 0.64f);
phi_706_ = _e434;
if !(_e434) {
let _e437 = h_2[1u];
phi_706_ = (fract((_e437 * 17.3f)) < 0.3f);
}
let _e442 = phi_706_;
if _e442 {
continue;
}
let _e444 = h_2[0u];
let _e447 = h_2[1u];
let _e450 = fract(((_e444 * 57.3f) + (_e447 * 7.1f)));
let _e451 = (*k_2);
let _e457 = max((_e451 * (0.08f + (((0.4f * _e450) * _e450) * _e450))), 0.02f);
if (_e433 > ((_e457 * _e457) * 2.2f)) {
continue;
}
let _e464 = h_2[1u];
let _e469 = vec2(_e457);
let _e472 = (_e432 * ((vec2<f32>(1f, 1f) + ((_e428 - vec2<f32>(0.5f, 0.5f)) * 0.16f)) + ((_e432.yx * (0.1f * (_e464 - 0.5f))) / _e469)));
let _e474 = sqrt(dot(_e472, _e472));
let _e475 = (_e457 > 0.02f);
phi_777_ = _e475;
if _e475 {
phi_777_ = (_e474 < (_e457 * 1.4f));
}
let _e479 = phi_777_;
if _e479 {
let _e480 = (_e474 / _e457);
let _e484 = sqrt(max((1f - (_e480 * _e480)), 0f));
let _e485 = (_e480 < 1f);
phi_799_ = _e485;
if _e485 {
let _e487 = o[0u];
phi_799_ = (_e484 > _e487);
}
let _e490 = phi_799_;
if _e490 {
let _e491 = (_e472 / _e469);
o = vec4<f32>(_e484, _e491.x, _e491.y, _e457);
}
let _e495 = (_e480 >= 1f);
phi_818_ = _e495;
if _e495 {
let _e497 = o[0u];
phi_818_ = (_e497 == 0f);
}
let _e500 = phi_818_;
if _e500 {
let _e502 = o[3u];
o[3u] = max(_e502, ((1.5f * (1.4f - _e480)) * max(0f, ((dot((_e472 / vec2(_e474)), vec2<f32>(0.6f, -0.8f)) * 0.8f) + 0.2f))));
}
}
continue;
} else {
break;
}
continuing {
phi_5446_ = (_e418 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_5445_ = (_e415 + 1i);
}
}
let _e515 = o;
return _e515;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var seen: vec2<f32>;
var drop: vec4<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var small: vec4<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: f32;
var light_1: vec3<f32>;
var n_1: vec2<f32>;
var b_1: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var to: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var uv_1: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var sw: vec4<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var c_8: vec2<f32>;
var cs: vec2<f32>;
var m1_: vec4<f32>;
var param_114: vec2<f32>;
var n_2: vec3<f32>;
var to_1: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec2<f32>;
var param_120: vec3<f32>;
var v: vec2<f32>;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var phi_5731_: f32;
var phi_3014_: bool;
var phi_5686_: vec2<f32>;
var phi_5685_: vec2<f32>;
var phi_3063_: bool;
var phi_5687_: vec2<f32>;
var phi_5711_: f32;
var phi_5688_: vec3<f32>;
var phi_5694_: vec3<f32>;
var phi_5701_: vec3<f32>;
var phi_5698_: vec3<f32>;
var phi_5702_: vec3<f32>;
var phi_5699_: vec3<f32>;
var phi_5696_: i32;
var phi_5743_: f32;
var phi_5744_: f32;
var phi_5745_: f32;
var phi_5746_: f32;
var phi_5751_: vec2<f32>;
var phi_5752_: vec2<f32>;
var phi_5753_: vec2<f32>;
var phi_5757_: f32;
var phi_5758_: f32;
var phi_5759_: f32;
var phi_5788_: vec3<f32>;
var phi_5787_: vec3<f32>;
var phi_5700_: vec3<f32>;
var phi_5697_: vec3<f32>;
var phi_5718_: vec3<f32>;
var phi_5717_: vec3<f32>;
var phi_5703_: vec3<f32>;
var phi_5719_: vec3<f32>;
var phi_5742_: vec3<f32>;
var phi_5741_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e466 = (*p_11);
seen = _e466;
let _e468 = given.uVar;
let _e469 = (_e468 > 0.5f);
let _e470 = select(0f, 1f, _e469);
let _e473 = given.uOwn[3i];
let _e477 = given.uOwn[4i];
let _e478 = abs(_e477);
let _e482 = given.uOwn[5i];
let _e486 = given.uOwn[6i];
let _e492 = given.uOwn[7i];
let _e493 = abs(_e492);
let _e496 = given.uOwn[2i];
let _e497 = abs(_e496);
let _e500 = given.uOwn[1i];
let _e507 = given.uRes[1u];
let _e509 = given.uSize;
tbPx = (1f / (_e507 * (0.5f + _e509)));
tbSlope = vec2<f32>(0f, 0f);
let _e513 = (_e482 < 0f);
phi_5731_ = 0f;
if _e513 {
let _e516 = (*p_11)[1u];
let _e519 = (1f + ((1.5f * _e482) * (_e516 + 0.1f)));
let _e524 = max(_e519, 0.1f);
let _e526 = (*p_11)[0u];
let _e527 = (*p_11)[1u];
(*p_11) = ((vec2<f32>(_e526, (_e527 + 0.1f)) / vec2(_e524)) - vec2<f32>(0f, 0.1f));
let _e534 = tbPx;
tbPx = (_e534 / (_e524 * _e524));
phi_5731_ = ((1f - smoothstep(0.16f, 0.62f, _e519)) * -(_e482));
}
let _e537 = phi_5731_;
let _e538 = max(_e482, 0f);
let _e542 = mix(1.7f, (0.45f - (0.07f * _e470)), sqrt(_e538));
drop = vec4<f32>(0f, 0f, 0f, 0f);
let _e543 = (*p_11);
let _e544 = (_e486 < 0f);
phi_5685_ = _e543;
if _e544 {
let _e546 = min(1f, (-1.4f * _e486));
let _e547 = (*p_11);
param_79 = _e547;
param_80 = _e546;
param_81 = 7f;
param_82 = 1f;
let _e548 = tbDrops_f((&param_79), (&param_80), (&param_81), (&param_82));
drop = _e548;
let _e549 = (*p_11);
param_83 = _e549;
param_84 = _e546;
param_85 = 19f;
param_86 = 9f;
let _e550 = tbDrops_f((&param_83), (&param_84), (&param_85), (&param_86));
small = _e550;
let _e552 = drop[0u];
let _e553 = (_e552 == 0f);
phi_3014_ = _e553;
if _e553 {
let _e555 = small[0u];
phi_3014_ = (_e555 > 0f);
}
let _e558 = phi_3014_;
if _e558 {
let _e561 = small[3u];
drop = vec4<f32>(_e550.x, _e550.y, _e550.z, (_e561 * 0.36f));
} else {
let _e567 = drop[0u];
if (_e567 == 0f) {
let _e570 = drop[3u];
let _e572 = small[3u];
drop[3u] = max(_e570, (_e572 * 0.6f));
}
}
let _e575 = drop[0u];
phi_5686_ = _e543;
if (_e575 > 0f) {
let _e577 = drop;
let _e579 = drop[0u];
let _e582 = drop[3u];
phi_5686_ = (_e543 - (((_e577.yz * _e579) * _e582) * 0.1f));
}
let _e587 = phi_5686_;
phi_5685_ = _e587;
}
let _e589 = phi_5685_;
let _e590 = (_e486 > 0f);
phi_3063_ = _e590;
if _e590 {
phi_3063_ = _e469;
}
let _e592 = phi_3063_;
phi_5687_ = _e589;
if _e592 {
let _e593 = (*p_11);
param_87 = _e593;
let _e594 = tbFold_f((&param_87));
let _e595 = (*p_11);
param_88 = (_e595 + vec2<f32>(0.004f, 0f));
let _e597 = tbFold_f((&param_88));
let _e599 = (*p_11);
param_89 = (_e599 + vec2<f32>(0f, 0.004f));
let _e601 = tbFold_f((&param_89));
tbSlope = ((vec2<f32>((_e597 - _e594), (_e601 - _e594)) * _e486) * vec2<f32>(249.99998f, 249.99998f));
let _e606 = tbSlope;
phi_5687_ = (_e589 + (_e606 * 0.03f));
}
let _e610 = phi_5687_;
if _e469 {
param_90 = _e610;
let _e611 = tbCloth_f((&param_90), (&param_91));
let _e612 = param_91;
phi_5711_ = _e612;
phi_5688_ = _e611;
} else {
param_92 = _e610;
let _e613 = tbWood_f((&param_92), (&param_93));
let _e614 = param_93;
phi_5711_ = _e614;
phi_5688_ = _e613;
}
let _e616 = phi_5711_;
let _e618 = phi_5688_;
let _e620 = given.uTime;
let _e627 = (vec2<f32>(-0.06f, 0.08f) + (vec2<f32>(sin((_e620 * 0.11f)), cos((_e620 * 0.083f))) * 0.03f));
let _e629 = length((_e466 - _e627));
let _e632 = (1f + ((9f * _e629) * _e629));
let _e633 = (1f / _e632);
let _e635 = given.uEnergy;
let _e639 = given.uLevel;
let _e643 = given.uLow;
let _e645 = (((0.3f + (0.75f * _e635)) + (0.35f * _e639)) + (0.15f * _e643));
let _e646 = tbSound_f();
light_1 = (((mix(vec3<f32>(1f, 0.85f, 0.66f), (vec3<f32>(1f, 0.85f, 0.66f) * (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e646 * 0.6f))), vec3((0.45f * clamp((_e639 * 1.8f), 0f, 1f)))) * _e633) * _e645) + vec3<f32>(0.028f, 0.031f, 0.04f));
let _e658 = (max(max(max(abs(_e473), _e478), max(abs(_e482), abs(_e486))), max(_e493, max(_e497, abs(_e500)))) > 0f);
if _e658 {
let _e661 = light_1;
let _e672 = mix(vec3<f32>(1f, 1f, 1f), _e646, vec3((0.3f * clamp((_e639 * 1.5f), 0f, 1f))));
light_1 = mix(_e661, ((((vec3<f32>(1f, 0.9100001f, 0.796f) * (0.1f + (0.36f * _e645))) * (0.75f + (0.5f / _e632))) * _e672) * 0.95f), vec3((0.5f * max(_e496, 0f))));
if (_e477 > 0f) {
let _e679 = (*p_11)[0u];
let _e681 = (*p_11)[1u];
let _e684 = (*p_11)[1u];
let _e685 = (*p_11)[0u];
let _e696 = ((vec2<f32>((_e679 + (0.52f * _e681)), (_e684 - (0.12f * _e685))) + (vec2<f32>(sin((_e620 * 0.05f)), cos((_e620 * 0.04f))) * 0.012f)) - vec2<f32>(0.03f, 0.02f));
let _e698 = ((_e696 * vec2<f32>(2.7777777f, 2.3255813f)) + vec2<f32>(1.5f, 1f));
let _e699 = fract(_e698);
n_1 = floor(_e698);
let _e701 = (*p_11)[1u];
let _e704 = (0.1f * clamp((0.5f - _e701), 0f, 1f));
b_1 = (smoothstep(vec2<f32>(0.02f, 0.02f), vec2((_e704 + 0.07f)), _e699) * (vec2<f32>(1f, 1f) - smoothstep(vec2((0.93f - _e704)), vec2<f32>(0.98f, 0.98f), _e699)));
let _e715 = b_1[0u];
let _e717 = b_1[1u];
let _e720 = n_1[0u];
let _e723 = n_1[0u];
let _e727 = n_1[1u];
let _e730 = n_1[1u];
param_94 = ((_e696 * 2f) + vec2((_e620 * 0.03f)));
let _e743 = noise_f((&param_94));
let _e752 = light_1;
light_1 = mix(_e752, (((((vec3<f32>(1f, 0.93f, 0.8f) * ((0.42f + (0.35f * _e635)) + (0.4f * _e639))) * (((((_e715 * _e717) * step(0f, _e720)) * step(_e723, 2f)) * step(0f, _e727)) * step(_e730, 1f))) * (0.8f + (0.35f * _e743))) * _e672) + (vec3<f32>(0.05f, 0.065f, 0.085f) * ((1f + _e635) + _e639))), vec3(_e477));
}
if (_e477 < 0f) {
let _e756 = (*p_11);
param_95 = _e756;
let _e757 = tbCoins_f((&param_95));
let _e769 = light_1;
light_1 = mix(_e769, ((((vec3<f32>(1f, 0.9f, 0.7f) * ((0.42f + (0.3f * _e635)) + (0.4f * _e639))) * _e757) + (vec3<f32>(0.06f, 0.085f, 0.075f) * ((1f + _e635) + _e639))) * _e672), vec3(-(_e477)));
}
let _e773 = (_e627 - _e466);
let _e781 = normalize(mix(normalize(vec3<f32>(_e773.x, _e773.y, 0.3f)), vec3<f32>(-0.58640635f, 0.5375391f, 0.6059532f), vec3(max(_e478, 0.45f))));
to = _e781;
let _e782 = tbSlope;
let _e783 = -(_e782);
let _e790 = to[2u];
let _e793 = tbSlope;
let _e794 = tbSlope;
let _e798 = light_1;
light_1 = (_e798 * mix(1f, max((dot(normalize(vec3<f32>(_e783.x, _e783.y, 1f)), _e781) / _e790), 0.06f), step(0.000000001f, dot(_e793, _e794))));
}
param_96 = _e629;
let _e803 = given.uHits;
param_97 = _e803;
let _e804 = tbRing_f((&param_96), (&param_97));
let _e806 = (_e629 * 0.8f);
param_98 = _e806;
let _e808 = given.uCue;
param_99 = _e808;
let _e809 = tbRing_f((&param_98), (&param_99));
let _e815 = light_1;
light_1 = (_e815 + ((((vec3<f32>(0.3f, 0.25500003f, 0.19800001f) + (_e646 * 0.5f)) * ((_e804 * 0.5f) + (_e809 * 0.6f))) * _e633) * 2f));
let _e818 = gl_FragCoord_1[0u];
let _e820 = gl_FragCoord_1[1u];
let _e822 = gl_FragCoord_1;
let _e829 = given.uRes;
uv_1 = (vec4<f32>(_e818, (_e507 - _e820), _e822.z, _e822.w).xy / _e829);
let _e832 = uv_1[0u];
param_100 = _e832;
let _e833 = tbEdge_f((&param_100));
let _e835 = uv_1[1u];
let _e837 = uv_1[0u];
let _e839 = given.uLoop;
let _e840 = (_e837 - _e839);
let _e844 = exp(((-(_e840) * _e840) * 625f));
let _e845 = _e833.xyz;
let _e852 = (_e835 - 1f);
let _e861 = (0.6f * _e635);
let _e864 = light_1;
light_1 = (_e864 + ((((_e845 * (0.8f + (2.4f * _e844))) + ((vec3<f32>(1f, 0.85f, 0.66f) * _e844) * 0.02f)) * ((exp((_e852 * 6f)) * 1.2f) + (exp((_e852 * 26f)) * 2f))) * (0.4f + _e861)));
if _e658 {
param_101 = _e629;
param_102 = _e803;
let _e868 = tbRing_f((&param_101), (&param_102));
param_103 = _e806;
param_104 = _e808;
let _e869 = tbRing_f((&param_103), (&param_104));
let _e879 = light_1;
light_1 = (_e879 + ((((vec3<f32>(0.25f, 0.2125f, 0.165f) + (_e646 * 0.35f)) * (_e868 + _e869)) * max(max(_e497, _e493), max(-(_e482), 0f))) * (0.5f + _e633)));
}
phi_5694_ = _e618;
if (_e473 < 0f) {
let _e883 = seen[0u];
let _e887 = seen[1u];
let _e890 = (_e466 * 4f);
param_105 = (_e890 + vec2<f32>(1f, 1f));
let _e892 = fbm_f((&param_105));
param_106 = (_e890 + vec2<f32>(21f, 21f));
let _e894 = fbm_f((&param_106));
let _e898 = (vec2<f32>(((_e883 * 0.56179774f) + 0.5f), (0.5f - _e887)) + ((vec2<f32>(_e892, _e894) - vec2<f32>(0.5f, 0.5f)) * 0.07f));
param_107 = clamp(_e898, vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e900 = piece_f((&param_107));
param_108 = clamp((_e898 + vec2<f32>(0.02f, 0f)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e904 = piece_f((&param_108));
param_109 = clamp((_e898 - vec2<f32>(0.02f, 0f)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e907 = piece_f((&param_109));
param_110 = clamp((_e898 + vec2<f32>(0f, 0.03f)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e911 = piece_f((&param_110));
param_111 = clamp((_e898 - vec2<f32>(0f, 0.03f)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e915 = piece_f((&param_111));
let _e918 = ((_e900 * 0.5f) + ((((_e904 + _e907) + _e911) + _e915) * 0.125f));
sw = _e918;
let _e920 = sw[3u];
let _e921 = smoothstep(0.02f, 0.3f, _e920);
let _e922 = sw[3u];
let _e924 = sw[3u];
let _e929 = sw[3u];
let _e932 = (_e918.xyz / vec3(max(_e929, 0.02f)));
param_112 = _e932;
let _e933 = tbDye_f((&param_112));
let _e938 = -(_e473);
param_113 = _e932;
let _e947 = tbDye_f((&param_113));
let _e950 = sw[3u];
let _e957 = light_1;
light_1 = (_e957 + ((((_e947 * _e938) * _e921) * (0.1f + (0.5f * _e950))) * (0.5f + (0.5f * _e635))));
phi_5694_ = (mix(_e618, (_e933 * (0.12f + (1.7f * dot(_e618, vec3<f32>(0.34f, 0.34f, 0.34f))))), vec3(((_e938 * _e921) * 0.9f))) * (1f + ((_e473 * 0.4f) * (smoothstep(0.02f, 0.1f, _e922) * (1f - smoothstep(0.1f, 0.24f, _e924))))));
}
let _e960 = phi_5694_;
phi_5701_ = vec3<f32>(0f, 0f, 0f);
phi_5698_ = _e960;
if (_e492 > 0f) {
let _e964 = given.uOwn[0i];
let _e967 = (0.085f * exp2((-0.6f * _e964)));
let _e968 = (*p_11);
let _e970 = (_e968 / vec2(_e967));
let _e972 = fract(_e970);
let _e973 = (_e972 - vec2<f32>(0.5f, 0.5f));
let _e975 = ((floor(_e970) + vec2<f32>(0.5f, 0.5f)) * _e967);
c_8 = _e975;
cs = _e975;
if _e513 {
let _e978 = c_8[1u];
cs = (((_e975 + vec2<f32>(0f, 0.1f)) * (1f / max((1f - ((1.5f * _e482) * (_e978 + 0.1f))), 0.05f))) - vec2<f32>(0f, 0.1f));
}
let _e988 = cs[0u];
let _e992 = cs[1u];
param_114 = clamp(vec2<f32>(((_e988 * 0.56179774f) + 0.5f), (0.5f - _e992)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e996 = piece_f((&param_114));
m1_ = _e996;
let _e998 = m1_[3u];
let _e1000 = clamp((_e998 * 1.2f), 0f, 1f);
let _e1003 = (_e492 * (0.2f + (0.2f * _e1000)));
let _e1004 = length(_e973);
let _e1005 = tbPx;
let _e1006 = (_e1005 / _e967);
let _e1017 = light_1;
light_1 = (_e1017 * (1f - ((0.65f * (1f - smoothstep((_e1003 * 0.6f), (_e1003 * 1.9f), length((_e972 - vec2<f32>(0.59000003f, 0.38f)))))) * smoothstep(0f, 0.3f, _e492))));
let _e1021 = smoothstep((_e1003 - _e1006), (_e1003 + _e1006), _e1004);
let _e1022 = (1f - _e1021);
let _e1025 = (_e973 / vec2(max(_e1003, 0.01f)));
let _e1035 = vec3<f32>(_e1025.x, _e1025.y, sqrt(max((1f - ((_e1004 * _e1004) / max((_e1003 * _e1003), 0.0001f))), 0f)));
n_2 = _e1035;
let _e1037 = mix((_e627 - _e466), vec2<f32>(-0.5f, 0.5f), vec2<f32>(0.5f, 0.5f));
let _e1041 = normalize(vec3<f32>(_e1037.x, _e1037.y, 0.45f));
to_1 = _e1041;
let _e1043 = clamp(dot(_e1035, _e1041), 0f, 1f);
let _e1046 = n_2[2u];
let _e1049 = to_1[2u];
let _e1054 = m1_[3u];
let _e1057 = (_e996.xyz / vec3(max(_e1054, 0.02f)));
let _e1060 = given.uKind[2i];
param_115 = _e1060;
let _e1061 = tbDye_f((&param_115));
param_116 = _e1057;
let _e1064 = tbDye_f((&param_116));
let _e1065 = m1_[3u];
let _e1074 = light_1[0u];
let _e1076 = light_1[1u];
let _e1078 = light_1[2u];
param_117 = _e1057;
let _e1102 = tbDye_f((&param_117));
phi_5701_ = (((((mix(((_e1061 * 0.5f) + vec3<f32>(0.05f, 0.05f, 0.05f)), _e1064, vec3(clamp((_e1065 * 2f), 0f, 1f))) * (0.1f + (0.9f * _e1043))) * (((0.35f * max(_e1074, max(_e1076, _e1078))) + ((0.9f * _e1000) * (0.6f + _e861))) + 0.06f)) + (((vec3<f32>(0.5f, 0.45f, 0.375f) + ((_e1057 * 0.5f) * _e1000)) * pow(clamp((((2f * _e1043) * _e1046) - _e1049), 0f, 1f), 24f)) * ((((0.25f * _e645) * _e633) + (0.25f * _e1000)) + 0.06f))) * _e1022) + (((((_e1102 * _e1000) * 0.12f) * exp((_e1004 * -4f))) * _e1021) * _e492));
phi_5698_ = mix(_e960, vec3<f32>(0f, 0f, 0f), vec3(_e1022));
}
let _e1113 = phi_5701_;
let _e1115 = phi_5698_;
phi_5700_ = _e1113;
phi_5697_ = _e1115;
if (_e492 < 0f) {
phi_5702_ = _e1113;
phi_5699_ = _e1115;
phi_5696_ = 0i;
loop {
let _e1118 = phi_5702_;
let _e1120 = phi_5699_;
let _e1122 = phi_5696_;
local_8 = _e1118;
local_9 = _e1120;
if (_e1122 < 5i) {
let _e1124 = f32(_e1122);
let _e1125 = (_e1122 == 0i);
if _e1125 {
let _e1127 = given.uDrone;
phi_5746_ = _e1127;
} else {
if (_e1122 == 1i) {
let _e1130 = given.uPad;
phi_5745_ = _e1130;
} else {
if (_e1122 == 2i) {
let _e1133 = given.uTexture;
phi_5744_ = _e1133;
} else {
if (_e1122 == 3i) {
let _e1136 = given.uPhrase;
phi_5743_ = _e1136;
} else {
phi_5743_ = (_e803 * 0.7f);
}
let _e1139 = phi_5743_;
phi_5744_ = _e1139;
}
let _e1141 = phi_5744_;
phi_5745_ = _e1141;
}
let _e1143 = phi_5745_;
phi_5746_ = _e1143;
}
let _e1145 = phi_5746_;
if _e1125 {
phi_5753_ = vec2<f32>(-0.3f, -0.06f);
} else {
if (_e1122 == 1i) {
phi_5752_ = vec2<f32>(0.12f, 0.13f);
} else {
if (_e1122 == 2i) {
phi_5751_ = vec2<f32>(0.47f, -0.16f);
} else {
phi_5751_ = select(vec2<f32>(-0.52f, 0.24f), vec2<f32>(0.06f, -0.27f), vec2((_e1122 == 3i)));
}
let _e1152 = phi_5751_;
phi_5752_ = _e1152;
}
let _e1154 = phi_5752_;
phi_5753_ = _e1154;
}
let _e1156 = phi_5753_;
if _e1125 {
phi_5759_ = 0.185f;
} else {
if (_e1122 == 1i) {
phi_5758_ = 0.15f;
} else {
if (_e1122 == 2i) {
phi_5757_ = 0.125f;
} else {
phi_5757_ = select(0.065f, 0.085f, (_e1122 == 3i));
}
let _e1162 = phi_5757_;
phi_5758_ = _e1162;
}
let _e1164 = phi_5758_;
phi_5759_ = _e1164;
}
let _e1166 = phi_5759_;
let _e1167 = -(_e492);
let _e1170 = (_e1156 * mix(1f, 0.62f, _e538));
let _e1172 = ((_e1166 * _e1167) * mix(1f, 0.75f, _e538));
let _e1173 = (*p_11);
let _e1174 = (_e1173 - _e1170);
let _e1178 = max(_e1172, 0.001f);
let _e1179 = (length(_e1174) / _e1178);
let _e1180 = tbPx;
let _e1181 = (_e1180 / _e1178);
if (_e1179 > 2.2f) {
phi_5788_ = _e1118;
phi_5787_ = _e1120;
continue;
}
let _e1188 = normalize((mix((_e627 - _e1170), vec2<f32>(-0.6f, 0.55f), vec2(max(0.35f, _e478))) + vec2<f32>(0.0001f, 0f)));
let _e1189 = dot(normalize((_e1174 + vec2<f32>(0.00001f, 0f))), _e1188);
let _e1201 = light_1;
light_1 = (_e1201 * (1f - ((0.7f * (1f - smoothstep(0.75f, 1.5f, (length((_e1174 + ((_e1188 * _e1172) * 0.28f))) / _e1178)))) * smoothstep(0f, 0.3f, _e1167))));
let _e1212 = smoothstep((0.72f - _e1181), (0.72f + _e1181), _e1179);
let _e1216 = given.uKind[_e1122];
param_118 = _e1216;
let _e1217 = tbDye_f((&param_118));
let _e1219 = light_1[0u];
let _e1221 = light_1[1u];
let _e1223 = light_1[2u];
let _e1230 = ((0.25f + (0.45f * max(_e1219, max(_e1221, _e1223)))) + ((0.12f * _e645) * _e633));
param_119 = ((_e1174 * 160f) + vec2((_e1124 * 9f)));
let _e1235 = noise_f((&param_119));
let _e1240 = (mix(vec3<f32>(0.5f, 0.47f, 0.42f), _e1217, vec3<f32>(0.3f, 0.3f, 0.3f)) * (1f - (step(0.8f, _e1235) * 0.35f)));
let _e1254 = (_e1174 / vec2(_e1178));
let _e1259 = (1f - smoothstep(0.3f, 0.86f, length((_e1254 + (_e1188 * 0.2f)))));
let _e1310 = vec3((1f - smoothstep((1f - _e1181), (1f + _e1181), _e1179)));
phi_5788_ = mix(_e1118, mix(mix(((_e1240 * ((0.6f + ((0.5f * _e1189) * smoothstep(0.82f, 1f, _e1179))) - (((0.55f * _e1189) * (1f - smoothstep(0.75f, 0.95f, _e1179))) * _e1212))) * _e1230), (((_e1240 * 0.28f) * _e1230) * (1f - (0.6f * _e1189))), vec3(((1f - smoothstep((0.84f - _e1181), (0.84f + _e1181), _e1179)) * 0.6f))), (((((_e1217 * ((0.2f + (0.5f * _e1259)) + ((sin((((_e1179 * 26f) - (_e620 * 1.1f)) + _e1124)) * exp((_e1179 * -2f))) * (0.04f + (0.12f * _e1145))))) * _e1230) * 1.1f) + (((_e1217 * (0.1f + (0.9f * _e1145))) * (0.25f + (0.75f * _e1259))) * (0.35f + (0.65f * _e635)))) + (((vec3<f32>(1f, 0.93f, 0.82f) * (1f - smoothstep(0.1f, 0.2f, length((_e1254 - (_e1188 * 0.36f)))))) * 0.2f) * (0.5f + (_e645 * _e633)))), vec3((1f - _e1212))), _e1310);
phi_5787_ = mix(_e1120, vec3<f32>(0f, 0f, 0f), _e1310);
continue;
} else {
break;
}
continuing {
let _e1314 = phi_5788_;
let _e1316 = phi_5787_;
phi_5702_ = _e1314;
phi_5699_ = _e1316;
phi_5696_ = (_e1122 + 1i);
}
}
let _e1594 = local_8;
phi_5700_ = _e1594;
let _e1597 = local_9;
phi_5697_ = _e1597;
}
let _e1319 = phi_5700_;
let _e1321 = phi_5697_;
phi_5717_ = _e1319;
phi_5703_ = _e1321;
if _e544 {
let _e1322 = -(_e486);
let _e1327 = drop[0u];
if (_e1327 > 0f) {
let _e1329 = drop;
let _e1330 = _e1329.yz;
let _e1333 = normalize(mix((_e627 - _e466), vec2<f32>(-0.6f, 0.6f), vec2<f32>(0.6f, 0.6f)));
let _e1334 = dot(_e1330, _e1333);
let _e1335 = length(_e1330);
let _e1337 = max(-(_e1334), 0f);
let _e1348 = light_1;
light_1 = (_e1348 * (((1f + ((0.9f * _e1337) * _e1335)) - ((0.6f * max(_e1334, 0f)) * _e1335)) - (0.3f * smoothstep(0.75f, 1f, _e1335))));
let _e1351 = (_e1330 - (_e1333 * 0.5f));
phi_5718_ = ((_e1319 + (((((vec3<f32>(1f, 0.85f, 0.66f) * (0.3f + ((0.7f / _e632) * _e645))) + ((_e646 * _e639) * 0.6f)) * (1f - smoothstep(0.01f, 0.05f, dot(_e1351, _e1351)))) * _e1322) * 0.7f)) + ((((((_e646 * 0.1f) * _e1337) * _e1335) * _e1335) * (0.4f + _e639)) * _e1322));
} else {
let _e1375 = drop[3u];
let _e1379 = light_1;
light_1 = (_e1379 * (1f - ((0.45f * _e1375) * _e1322)));
phi_5718_ = _e1319;
}
let _e1382 = phi_5718_;
phi_5717_ = _e1382;
phi_5703_ = (_e1321 * (1f - (_e486 * -0.3f)));
}
let _e1384 = phi_5717_;
let _e1386 = phi_5703_;
let _e1387 = light_1;
let _e1395 = (exp(((-(_e629) * _e629) * 7f)) * (0.3f + (0.7f * _e616)));
let _e1409 = (((_e1386 * _e1387) + mix((((vec3<f32>(1f, 0.85f, 0.66f) * _e1395) * 0.05f) * _e645), (((_e1386 * _e1395) * 0.5f) * _e645), vec3(_e470))) * mix(1f, (0.8f + (0.4f * _e616)), (0.5f * _e470)));
phi_5741_ = _e1409;
if _e658 {
let _e1414 = (_e1409 + (_e1384 * mix(1f, ((1.2f / _e632) + 0.5f), 0.3f)));
let _e1420 = given.uKind[0i];
param_120 = _e1420;
let _e1421 = tbDye_f((&param_120));
let _e1423 = (mix(vec3<f32>(0.012f, 0.01f, 0.009f), vec3<f32>(0.05f, 0.05f, 0.05f), vec3(max(_e477, 0f))) + (_e1421 * 0.06f));
phi_5719_ = _e1414;
if (_e538 > 0f) {
let _e1425 = (*p_11);
let _e1426 = (_e1425 - vec2<f32>(0f, -0.02f));
v = _e1426;
let _e1427 = length(_e1426);
let _e1428 = tbPx;
let _e1430 = v[1u];
let _e1432 = v[0u];
let _e1434 = atan2(_e1430, (_e1432 + 0.00001f));
let _e1439 = ((_e1434 * 17f) + (2f * sin((_e1434 * 3f))));
let _e1444 = ((_e470 * (0.07f + (0.012f * sin(_e1439)))) * _e538);
let _e1447 = smoothstep((_e542 + _e1428), (_e542 - _e1428), _e1427);
let _e1448 = (_e542 + _e1444);
param_121 = 0.35f;
let _e1452 = rot_f((&param_121));
param_122 = ((_e1452 * _e1426) * vec2<f32>(3f, 40f));
let _e1455 = noise_f((&param_122));
param_123 = 0.35f;
let _e1456 = rot_f((&param_123));
let _e1460 = fract(((_e1456 * _e1426).y * 4.5f));
param_124 = _e1420;
let _e1461 = tbDye_f((&param_124));
let _e1477 = max((_e1427 - _e542), 0f);
param_125 = _e1420;
let _e1496 = tbDye_f((&param_125));
let _e1498 = given.uDrone;
let _e1509 = (_e1426 / vec2(max(_e1427, 0.001f)));
phi_5719_ = mix((((((mix(_e1423, mix(vec3<f32>(0.3f, 0.28f, 0.25f), _e1461, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((0.45f * max(_e496, 0f)))) * (0.7f + (0.5f * _e1455))) * (0.5f + (0.5f * smoothstep(0f, 0.03f, min(_e1460, (1f - _e1460)))))) * ((0.35f + (1.1f * exp((_e1477 * -2.4f)))) * (0.5f + (0.9f * _e645)))) * (1f - (0.75f * (1f - smoothstep(0f, 0.3f, ((length((_e1425 - vec2<f32>(0.05f, -0.08f))) - _e542) - _e1444)))))) + (((_e1496 * _e1498) * 0.04f) * exp((_e1477 * -3f)))), mix((_e1414 * mix(1f, (0.45f + (0.6f * (0.5f - (0.5f * dot(_e1509, vec2<f32>(0.6f, -0.75f)))))), (smoothstep((_e542 - 0.022f), _e542, _e1427) * (1f - _e470)))), max(((_e1414 * ((0.75f + (0.22f * sin((_e1439 + 1f)))) + (0.2f * dot(_e1509, vec2<f32>(-0.6f, 0.7f))))) * 0.75f), vec3<f32>(0f, 0f, 0f)), vec3((_e470 * (1f - _e1447)))), vec3(max(_e1447, smoothstep((_e1448 + _e1428), (_e1448 - _e1428), _e1427))));
}
let _e1537 = phi_5719_;
phi_5742_ = _e1537;
if _e513 {
phi_5742_ = mix(_e1537, (((_e1423 * (0.5f + _e645)) * 0.6f) + (_e845 * 0.02f)), vec3((_e537 * 0.9f)));
}
let _e1547 = phi_5742_;
phi_5741_ = _e1547;
}
let _e1549 = phi_5741_;
param_126 = ((_e1549 * (1f - (0.3f * dot(_e466, _e466)))) * 2.6f);
let _e1555 = screenOf_f((&param_126));
let _e1559 = clamp(mix(vec3(dot(_e1555, vec3<f32>(0.3f, 0.5f, 0.2f))), _e1555, vec3<f32>(1.4f, 1.4f, 1.4f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return (mix(_e1559, ((_e1559 * _e1559) * (vec3<f32>(3f, 3f, 3f) - (_e1559 * 2f))), vec3<f32>(0.75f, 0.75f, 0.75f)) * 0.92f);
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_127: f32;
var phi_5811_: f32;
let _e406 = given.uStand[0u];
param_127 = _e406;
let _e407 = rot_f((&param_127));
let _e408 = (*p_12);
(*p_12) = (_e407 * _e408);
let _e412 = given.uBend[0u];
if (_e412 > 1.5f) {
let _e414 = (6.2831855f / _e412);
let _e415 = (*p_12);
let _e416 = length(_e415);
if (_e416 > 0.00001f) {
let _e419 = (*p_12)[1u];
let _e421 = (*p_12)[0u];
phi_5811_ = atan2(_e419, _e421);
} else {
phi_5811_ = 0f;
}
let _e424 = phi_5811_;
let _e431 = abs(((_e424 - (floor((_e424 / _e414)) * _e414)) - (3.1415927f / _e412)));
(*p_12) = (vec2<f32>(cos(_e431), sin(_e431)) * _e416);
}
let _e438 = given.uBend[1u];
let _e440 = (*p_12);
let _e441 = (*p_12);
let _e446 = (*p_12);
(*p_12) = (_e446 * max(0.2f, (1f + ((0.55f * _e438) * dot(_e440, _e441)))));
let _e450 = given.uBend[2u];
let _e453 = (*p_12)[1u];
let _e456 = given.uTime;
let _e460 = (*p_12)[1u];
let _e468 = (*p_12)[0u];
let _e473 = (*p_12)[0u];
let _e482 = (*p_12);
(*p_12) = (_e482 + (vec2<f32>((sin(((_e453 * 9f) + (_e456 * 0.53f))) + (0.6f * sin(((_e460 * 21f) - (_e456 * 0.71f))))), (sin(((_e468 * 8f) - (_e456 * 0.47f))) + (0.6f * sin(((_e473 * 19f) + (_e456 * 0.67f)))))) * (0.02f * _e450)));
let _e484 = (*p_12);
let _e487 = given.uStand[3u];
let _e491 = given.uStand;
return ((_e484 / vec2(_e487)) + _e491.yz);
}
fn main_1() {
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec3<f32>;
var param_131: vec2<f32>;
var param_132: vec3<f32>;
var param_133: f32;
var param_134: vec3<f32>;
var param_135: vec2<f32>;
var phi_5438_: vec2<f32>;
var phi_5439_: vec3<f32>;
let _e411 = gl_FragCoord_1[0u];
let _e414 = given.uRes[1u];
let _e416 = gl_FragCoord_1[1u];
let _e418 = gl_FragCoord_1;
let _e423 = vec4<f32>(_e411, (_e414 - _e416), _e418.z, _e418.w).xy;
let _e425 = given.uRes;
let _e429 = ((_e423 - (_e425 * 0.5f)) / vec2(_e414));
let _e431 = given.uSize;
let _e434 = (_e429 / vec2((0.5f + _e431)));
let _e436 = given.uWorld;
let _e437 = (_e436 > 0.5f);
phi_5438_ = _e434;
if _e437 {
param_128 = _e434;
let _e438 = worldStand_f((&param_128));
phi_5438_ = _e438;
}
let _e440 = phi_5438_;
param_129 = _e440;
let _e441 = render_f((&param_129));
let _e442 = max(_e441, vec3<f32>(0f, 0f, 0f));
phi_5439_ = _e442;
if _e437 {
param_130 = _e442;
param_131 = _e429;
let _e443 = worldColour_f((&param_130), (&param_131));
phi_5439_ = _e443;
}
let _e445 = phi_5439_;
param_132 = _e445;
let _e447 = given.uHue;
param_133 = _e447;
let _e448 = hueShift_f((&param_132), (&param_133));
param_134 = _e448;
let _e449 = grade_f((&param_134));
let _e451 = given.uTime;
param_135 = (_e423 + vec2((fract(_e451) * 91.7f)));
let _e456 = hash21_f((&param_135));
let _e461 = clamp((_e449 + vec3(((_e456 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e461.x, _e461.y, _e461.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
