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
var<private> fiWorld: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> fiDay: f32;
var<private> fiDusk: f32;
var<private> fiAir: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e363 = (*p);
(*p) = fract((_e363 * vec2<f32>(105.354f, 406.228f)));
let _e366 = (*p);
let _e367 = (*p);
let _e370 = (*p);
(*p) = (_e370 + vec2(dot(_e366, (_e367 + vec2<f32>(47.04f, 47.04f)))));
let _e374 = (*p)[0u];
let _e376 = (*p)[1u];
return fract((_e374 * _e376));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e363 = (*c);
let _e371 = (*c)[2u];
let _e375 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e363.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e375)) * _e371);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e365 = (*c_1);
let _e370 = (*c_1);
let _e376 = (*c_1)[2u];
let _e378 = (*c_1)[1u];
let _e381 = mix(vec4<f32>(_e365.z, _e365.y, -1f, 0.6666667f), vec4<f32>(_e370.y, _e370.z, 0f, -0.33333334f), vec4(step(_e376, _e378)));
q = _e381;
let _e384 = (*c_1)[0u];
let _e389 = (*c_1)[0u];
let _e394 = q[0u];
let _e395 = (*c_1)[0u];
r = mix(vec4<f32>(_e381.x, _e381.y, _e381.w, _e384), vec4<f32>(_e389, _e381.y, _e381.z, _e381.x), vec4(step(_e394, _e395)));
let _e400 = r[0u];
let _e402 = r[3u];
let _e404 = r[1u];
let _e406 = (_e400 - min(_e402, _e404));
let _e408 = r[2u];
let _e409 = r[3u];
let _e410 = r[1u];
let _e417 = r[0u];
let _e420 = r[0u];
return vec3<f32>(abs((_e408 + ((_e409 - _e410) / ((6f * _e406) + 0.000001f)))), (_e406 / (_e417 + 0.000001f)), _e420);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5731_: bool;
let _e367 = given.uCalm;
let _e368 = (_e367 <= 0f);
phi_5731_ = _e368;
if _e368 {
let _e370 = given.uPull;
phi_5731_ = (_e370 <= 0f);
}
let _e373 = phi_5731_;
if _e373 {
let _e374 = (*c_2);
return _e374;
}
let _e375 = (*c_2);
param = _e375;
let _e376 = gradeToHsv_f((&param));
h = _e376;
let _e378 = given.uArcMid;
let _e380 = given.uArcWide;
let _e382 = h[0u];
let _e390 = h[1u];
let _e393 = h[2u];
param_1 = vec3<f32>(fract((_e378 + (_e380 * sin((6.2831855f * (_e382 - 0.32f)))))), (_e390 * 0.9f), _e393);
let _e395 = gradeToRgb_f((&param_1));
let _e396 = (*c_2);
let _e398 = given.uPull;
(*c_2) = mix(_e396, _e395, vec3(_e398));
let _e401 = (*c_2);
let _e403 = (*c_2);
(*c_2) = mix(_e403, vec3(dot(_e401, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e367));
let _e407 = min(_e367, 0.5f);
let _e408 = (*c_2);
return ((_e408 * (1f - (0.2f * _e407))) + vec3((0.024f * _e407)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e364 = (*turn);
let _e365 = (_e364 * 6.2831855f);
let _e366 = cos(_e365);
let _e367 = (*c_3);
let _e369 = (*c_3);
let _e374 = (*c_3);
return (((_e367 * _e366) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e369) * sin(_e365))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e374)) * (1f - _e366)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e363 = (*c_4);
return dot(_e363, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6179_: f32;
var phi_6180_: vec3<f32>;
var phi_6181_: f32;
let _e367 = (*c_5);
let _e371 = given.uTouch[0u];
(*c_5) = (min(_e367, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e371)));
let _e375 = (*c_5);
let _e378 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e375, vec3((1f + (select(1.1f, 0.7f, (_e378 < 0f)) * _e378)))), vec3<f32>(0f, 0f, 0f));
let _e386 = (*c_5);
param_2 = _e386;
let _e387 = worldLight_f((&param_2));
let _e390 = given.uTouch[3u];
phi_6179_ = _e387;
if (_e390 > 0f) {
let _e392 = (*c_5);
(*c_5) = max((_e392 + vec3((_e390 * (1f - (2f * min(_e387, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e400 = (*c_5);
param_3 = _e400;
let _e401 = worldLight_f((&param_3));
phi_6179_ = _e401;
}
let _e403 = phi_6179_;
let _e405 = given.uToned;
if (_e405 > 0f) {
let _e407 = clamp(_e403, 0f, 1f);
if (_e407 < 0.5f) {
let _e411 = given.uTones[0i];
let _e414 = given.uTones[1i];
phi_6180_ = mix(_e411, _e414, vec3(smoothstep(0f, 0.5f, _e407)));
} else {
let _e420 = given.uTones[1i];
let _e423 = given.uTones[2i];
phi_6180_ = mix(_e420, _e423, vec3(smoothstep(0.5f, 1f, _e407)));
}
let _e428 = phi_6180_;
let _e429 = (*c_5);
(*c_5) = mix(_e429, _e428, vec3(_e405));
}
let _e432 = (*c_5);
param_4 = _e432;
let _e433 = worldLight_f((&param_4));
let _e435 = (*c_5);
let _e438 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e433), _e435, vec3((1f + (select(1.2f, 1f, (_e438 < 0f)) * _e438)))), vec3<f32>(0f, 0f, 0f));
let _e448 = given.uMist[3u];
if (_e448 > 0f) {
let _e451 = (*p_1)[1u];
let _e453 = clamp((0.5f + _e451), 0f, 1f);
let _e455 = given.uMistFrom;
if (_e455 < 0f) {
phi_6181_ = mix(1f, (1f - _e453), -(_e455));
} else {
phi_6181_ = mix(1f, _e453, _e455);
}
let _e462 = phi_6181_;
let _e463 = (*c_5);
let _e465 = given.uMist;
(*c_5) = mix(_e463, _e465.xyz, vec3(clamp((_e448 * mix(1f, (1.4f * _e462), abs(_e455))), 0f, 1f)));
}
let _e474 = (*c_5);
let _e476 = given.uEdge;
let _e477 = (*p_1);
return (_e474 * (1f - (_e476 * smoothstep(0.3f, 1.05f, length((_e477 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e363 = (*light);
(*light) = max(_e363, vec3<f32>(0f, 0f, 0f));
let _e365 = (*light);
let _e366 = (*light);
let _e370 = (*light);
(*light) = ((_e365 * (vec3<f32>(1f, 1f, 1f) + (_e366 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e370));
let _e373 = (*light);
return pow(_e373, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e365 = (*p_2);
param_5 = _e365;
let _e366 = hash21_f((&param_5));
let _e367 = (*p_2);
param_6 = ((_e367 + vec2(_e366)) + vec2<f32>(17.3f, 17.3f));
let _e371 = hash21_f((&param_6));
return vec2<f32>(_e366, _e371);
}
fn fiSeam_f(x: ptr<function, f32>) -> f32 {
let _e363 = (*x);
let _e365 = given.uLoop;
let _e366 = (_e363 - _e365);
let _e368 = (-(_e366) * _e366);
let _e376 = given.uHits;
return (((exp((_e368 * 6250f)) + (0.25f * exp((_e368 * 249.99998f)))) * (1f + (1.2f * _e376))) + ((0.5f * _e376) * exp((_e368 * 83.333336f))));
}
fn fiDeep_f(m: ptr<function, vec4<f32>>, up: ptr<function, f32>) -> vec3<f32> {
var param_7: vec3<f32>;
var param_8: f32;
let _e366 = (*m);
let _e369 = (*m)[3u];
let _e372 = (_e366.xyz / vec3(max(_e369, 0.04f)));
let _e375 = fiWorld;
let _e380 = (*up);
let _e384 = fiWorld;
param_7 = max(mix(vec3(dot(_e372, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e372, vec3(mix(1.75f, 1.2f, _e375))), vec3<f32>(0f, 0f, 0f));
param_8 = ((-0.03f + (0.045f * min(_e380, 2.5f))) * (1f - (0.8f * _e384)));
let _e388 = hueShift_f((&param_7), (&param_8));
let _e390 = (*m)[3u];
let _e392 = fiWorld;
return ((max(_e388, vec3<f32>(0f, 0f, 0f)) * _e390) * (1f - (0.3f * _e392)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_338_: bool;
var phi_345_: bool;
var phi_352_: bool;
let _e364 = (*uv)[0u];
let _e365 = (_e364 < 0f);
phi_338_ = _e365;
if !(_e365) {
let _e367 = (*uv)[0u];
phi_338_ = (_e367 > 1f);
}
let _e370 = phi_338_;
phi_345_ = _e370;
if !(_e370) {
let _e373 = (*uv)[1u];
phi_345_ = (_e373 < 0f);
}
let _e376 = phi_345_;
phi_352_ = _e376;
if !(_e376) {
let _e379 = (*uv)[1u];
phi_352_ = (_e379 > 1f);
}
let _e382 = phi_352_;
if _e382 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e383 = (*uv);
let _e384 = textureSample(uMapT, uMapS, _e383);
return _e384;
}
fn fiGround_f(x_1: ptr<function, f32>, z: ptr<function, f32>) -> vec2<f32> {
let _e364 = (*x_1);
let _e365 = (*z);
let _e370 = (*z);
return vec2<f32>(((_e364 / (5.2f + (0.9f * _e365))) + 0.5f), (1f - (log((_e370 * 0.4761905f)) * 0.34482756f)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e368 = (*p_3);
let _e369 = floor(_e368);
let _e370 = (*p_3);
let _e371 = fract(_e370);
f = ((_e371 * _e371) * (vec2<f32>(3f, 3f) - (_e371 * 2f)));
param_9 = _e369;
let _e376 = hash21_f((&param_9));
param_10 = (_e369 + vec2<f32>(1f, 0f));
let _e378 = hash21_f((&param_10));
let _e380 = f[0u];
param_11 = (_e369 + vec2<f32>(0f, 1f));
let _e383 = hash21_f((&param_11));
param_12 = (_e369 + vec2<f32>(1f, 1f));
let _e385 = hash21_f((&param_12));
let _e386 = f[0u];
let _e389 = f[1u];
return mix(mix(_e376, _e378, _e380), mix(_e383, _e385, _e386), _e389);
}
fn fiThing_f(fl: ptr<function, f32>, rd: ptr<function, vec2<f32>>, eye: ptr<function, f32>, cx: ptr<function, f32>, mirror: ptr<function, f32>, col: ptr<function, vec3<f32>>, through: ptr<function, f32>) {
var uv_1: vec2<f32>;
var param_13: f32;
var param_14: f32;
var m_1: vec4<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var h_1: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var h_2: vec2<f32>;
var param_26: vec2<f32>;
var e: vec2<f32>;
var param_27: vec2<f32>;
var h_3: vec2<f32>;
var param_28: vec2<f32>;
var k: vec4<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var e_1: vec2<f32>;
var param_32: f32;
var phi_5909_: f32;
var phi_5910_: f32;
let _e397 = (*through);
if (_e397 < 0.01f) {
return;
}
let _e399 = (*fl);
let _e401 = pow(1.26f, (_e399 + 0.5f));
let _e402 = (2.1f * _e401);
let _e403 = (*eye);
let _e405 = (*rd)[1u];
let _e407 = (_e403 + (_e405 * _e402));
let _e409 = (*rd)[0u];
let _e411 = (*cx);
let _e412 = ((_e409 * _e402) + _e411);
let _e415 = given.uRes[1u];
let _e416 = (_e402 / _e415);
param_13 = _e412;
param_14 = _e402;
let _e417 = fiGround_f((&param_13), (&param_14));
uv_1 = _e417;
param_15 = _e417;
let _e418 = piece_f((&param_15));
let _e420 = uv_1[0u];
let _e423 = uv_1[0u];
let _e425 = ((_e418 * smoothstep(0f, 0.07f, _e420)) * smoothstep(1f, 0.93f, _e423));
m_1 = _e425;
let _e426 = uv_1[0u];
param_16 = _e426;
let _e427 = fiSeam_f((&param_16));
let _e432 = (1f - exp((_e401 * -0.115499996f)));
let _e433 = _e425.xyz;
let _e434 = (_e433 * 0.75f);
let _e435 = fiAir;
let _e437 = m_1[3u];
let _e443 = ((_e434 * ((_e437 * 1.5f) + 0.1f)) * (1f + (_e427 * 1.2f)));
let _e444 = m_1[3u];
let _e448 = ((_e433 / vec3(max(_e444, 0.05f))) * 1.9f);
let _e451 = given.uOwn[1i];
if (_e451 > 0f) {
let _e455 = (*fl);
let _e458 = (*fl);
let _e460 = vec2<f32>((((_e412 / _e402) * 1.7f) + (_e455 * 5.3f)), (_e458 * 9.1f));
param_17 = _e460;
let _e461 = noise_f((&param_17));
param_18 = (_e460 * 2.1f);
let _e464 = noise_f((&param_18));
param_19 = (_e460 * 4.3f);
let _e468 = noise_f((&param_19));
let _e472 = (*fl);
let _e480 = ((((_e451 * _e402) * (0.03f + (_e472 * 0.032727275f))) * (((((0.52f * _e461) + (0.27f * _e464)) + (0.14f * _e468)) * 1.75f) - 0.28f)) - _e407);
let _e481 = (_e480 / _e402);
let _e486 = (smoothstep(-(_e416), _e416, _e480) * clamp((_e451 * 4f), 0f, 1f));
let _e490 = given.uKind[2i];
let _e492 = fiDay;
let _e496 = m_1[3u];
let _e502 = m_1[3u];
let _e508 = fiDay;
let _e511 = fiDay;
let _e517 = fiDay;
let _e530 = fiDay;
let _e534 = (*through);
let _e537 = (*col);
(*col) = (_e537 + ((mix(mix((((_e490 * _e490) * (0.03f + (0.2f * _e492))) + ((_e434 * _e496) * 0.12f)), _e435, vec3((_e432 * (0.65f + (0.3f * _e511))))), mix((_e443 + (_e435 * 0.6f)), mix(_e435, _e448, vec3((clamp((_e502 * 1.3f), 0f, 1f) * 0.75f))), vec3(_e508)), vec3((smoothstep(0f, 0.15f, _e481) * (0.55f + (0.4f * _e517))))) + (((((_e443 * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * exp((_e481 * -60f))) * (_e427 * 0.6f)) * (1f - _e530))) * (_e534 * _e486)));
let _e540 = (*through);
(*through) = (_e540 * (1f - _e486));
}
let _e544 = given.uOwn[2i];
if (_e544 > 0f) {
let _e547 = (0.8f + (_e401 * 0.189f));
let _e548 = (1f / _e547);
let _e551 = (*fl);
let _e554 = (*fl);
let _e557 = given.uTime;
param_20 = vec2<f32>((((_e412 * 0.8f) * _e548) + (_e551 * 17f)), ((_e554 * 3.3f) + (_e557 * 0.012f)));
let _e561 = noise_f((&param_20));
let _e563 = (vec2<f32>(_e412, _e407) * _e548);
let _e565 = (*fl);
let _e567 = ((0.02f * _e557) + (2f * _e565));
let _e569 = (*fl);
param_21 = ((_e563 * 2.3f) + vec2<f32>(_e567, _e569));
let _e572 = noise_f((&param_21));
let _e576 = (*fl);
param_22 = ((_e563 * 5.1f) - vec2<f32>(_e567, _e576));
let _e579 = noise_f((&param_22));
let _e583 = (abs((_e572 - 0.5f)) + (0.5f * abs((_e579 - 0.5f))));
param_23 = clamp(_e417, vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e588 = piece_f((&param_23));
let _e601 = (((((((_e561 * _e561) * 2.1f) - 0.12f) * ((0.3f + (0.8f * _e588.w)) + (0.25f * _e561))) * (0.35f + (_e401 * 0.21f))) - _e407) - ((_e583 * 0.5f) / _e548));
let _e608 = m_1[3u];
let _e613 = (((smoothstep(0f, (0.16f * _e547), _e601) * smoothstep(-0.5f, -0.02f, (_e407 * _e548))) * _e544) * (0.4f + (0.6f * clamp((_e608 * 2f), 0f, 1f))));
let _e618 = exp(((-(max(_e601, 0f)) * _e548) * 2.6f));
let _e620 = (0.35f + (1.5f * _e583));
let _e623 = given.uKind[0i];
let _e626 = given.uKind[1i];
let _e629 = m_1[3u];
let _e633 = m_1[3u];
let _e637 = mix(mix(_e623, _e626, vec3(_e561)), (_e433 / vec3(max(_e629, 0.04f))), vec3(clamp((_e633 * 2.5f), 0f, 1f)));
let _e639 = m_1[3u];
let _e663 = fiDay;
let _e666 = fiDay;
let _e667 = fiDusk;
let _e673 = (*through);
let _e676 = (*col);
(*col) = (_e676 + (mix(mix((((((_e637 * _e637) * (0.1f + (1.1f * _e639))) * (0.18f + ((1.3f * _e618) * _e620))) * (1f + (_e427 * 0.90000004f))) + (_e435 * (0.1f + ((0.8f * _e618) * _e620)))), (((_e637 * 1.35f) + vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.62f + ((0.75f * _e618) * (0.5f + (_e620 * 0.6f))))), vec3(_e663)), _e435, vec3(((_e432 * max(_e666, _e667)) * 0.7f))) * (_e673 * _e613)));
let _e679 = (*through);
(*through) = (_e679 * (1f - _e613));
}
let _e681 = (_e407 < 0f);
if _e681 {
phi_5909_ = -(_e407);
} else {
phi_5909_ = _e407;
}
let _e684 = phi_5909_;
let _e685 = (*mirror);
let _e686 = select(1f, _e685, _e681);
let _e689 = given.uOwn[3i];
if (_e689 > 0f) {
let _e692 = floor((_e412 * 0.8f));
let _e693 = (*fl);
param_24 = vec2<f32>(_e692, ((_e693 * 3.7f) + 1f));
let _e697 = hash22_f((&param_24));
h_1 = _e697;
let _e700 = h_1[0u];
let _e707 = h_1[1u];
let _e713 = h_1[0u];
let _e718 = (((_e412 - (((_e692 + 0.5f) + ((_e700 - 0.5f) * 0.5f)) * 1.25f)) + (((_e707 - 0.5f) * 0.1f) * _e684)) + (0.03f * sin(((_e684 * 1.7f) + (_e713 * 30f)))));
let _e719 = h_1[1u];
let _e723 = h_1[0u];
let _e726 = (*fl);
let _e740 = (((((0.035f + (0.085f * _e719)) * _e689) * smoothstep(0.38f, 0.46f, (fract((_e723 * 7.3f)) - (0.2f * step(_e726, 1.5f))))) * (1f + (0.5f * exp((_e684 * -4f))))) / (1f + (0.05f * _e684)));
let _e750 = (((smoothstep(_e416, -(_e416), (abs(_e718) - _e740)) * smoothstep(0f, (_e416 * 2f), _e684)) * _e686) * step(0.004f, _e740));
if (_e750 > 0.002f) {
let _e753 = (_e718 / max(_e740, 0.01f));
let _e756 = h_1[0u];
param_25 = vec2<f32>((_e718 * 26f), ((_e684 * 3f) + (_e756 * 40f)));
let _e760 = noise_f((&param_25));
let _e771 = given.uKind[2i];
let _e773 = fiDay;
let _e783 = m_1[3u];
let _e788 = fiDay;
let _e791 = fiDay;
let _e795 = fiDay;
let _e800 = (*through);
let _e803 = (*col);
(*col) = (_e803 + (mix((((((_e443 * 0.5f) + (_e435 * 0.25f)) * smoothstep(0.2f, 1f, -(_e753))) * (0.4f + _e760)) + ((_e771 * _e771) * (0.012f + (((_e773 * 0.24f) * (0.45f + _e760)) * (0.75f - (0.4f * _e753)))))), (mix(_e443, mix(_e435, _e448, vec3((clamp(_e783, 0f, 1f) * 0.5f))), vec3(_e788)) + (_e435 * (1f - _e791))), vec3((_e432 * mix(0.75f, 1f, _e795)))) * (_e800 * _e750)));
let _e806 = (*through);
(*through) = (_e806 * (1f - _e750));
}
}
if (_e689 < 0f) {
let _e810 = floor((_e412 * 0.5263158f));
let _e811 = (*fl);
param_26 = vec2<f32>(_e810, ((_e811 * 5.1f) + 2f));
let _e815 = hash22_f((&param_26));
h_2 = _e815;
let _e817 = h_2[1u];
let _e819 = h_2[1u];
let _e825 = h_2[0u];
let _e830 = ((((0.1f + ((0.62f * _e817) * _e819)) * -(_e689)) * smoothstep(0.4f, 0.5f, fract((_e825 * 9.1f)))) + 0.001f);
let _e832 = h_2[0u];
let _e841 = (vec2<f32>((_e412 - (((_e810 + 0.5f) + ((_e832 - 0.5f) * 0.5f)) * 1.9f)), (_e684 * 1.2f)) / vec2(_e830));
e = _e841;
let _e842 = dot(_e841, _e841);
let _e843 = (_e416 / _e830);
let _e850 = ((smoothstep((1f + _e843), (1f - _e843), sqrt(_e842)) * _e686) * step(0.02f, _e830));
let _e855 = e[1u];
let _e859 = e[0u];
let _e863 = clamp(((0.3f + (0.75f * _e855)) - (_e859 * 0.35999998f)), 0f, 1f);
param_27 = ((_e841 * 9f) + (_e815 * 40f));
let _e867 = noise_f((&param_27));
let _e872 = given.uKind[2i];
let _e876 = fiDay;
let _e879 = fiDusk;
let _e891 = e[1u];
let _e902 = m_1[3u];
let _e907 = fiDay;
let _e910 = fiDay;
let _e914 = fiDay;
let _e919 = (*through);
let _e922 = (*col);
(*col) = (_e922 + (mix((((((_e872 * _e872) * (0.75f + (0.5f * _e867))) * (0.02f + ((_e863 * _e863) * ((0.12f + (0.55f * _e876)) + (0.16f * _e879))))) + ((((_e443 * 0.8f) + (_e435 * 0.5f)) * pow((1f - sqrt(max((1f - _e842), 0f))), 2.5f)) * clamp((_e891 + 0.3f), 0f, 1f))) + ((_e443 * 0.35f) * exp((_e684 * -5f)))), (mix(_e443, mix(_e435, _e448, vec3((clamp(_e902, 0f, 1f) * 0.5f))), vec3(_e907)) + (_e435 * (1f - _e910))), vec3((_e432 * mix(0.6f, 0.95f, _e914)))) * (_e919 * _e850)));
let _e925 = (*through);
(*through) = (_e925 * (1f - _e850));
}
let _e929 = given.uOwn[4i];
let _e931 = (*fl);
if ((_e929 < 0f) && (_e931 > 0.5f)) {
let _e935 = (1f + (_e401 * 0.105f));
let _e937 = floor((_e412 / _e935));
let _e938 = (*fl);
param_28 = vec2<f32>(_e937, ((_e938 * 2.3f) + 7f));
let _e942 = hash22_f((&param_28));
h_3 = _e942;
let _e944 = h_3[0u];
let _e947 = given.uTime;
let _e951 = given.uOwn[7i];
let _e952 = max(_e951, 0f);
let _e955 = fract(((_e944 * 5.7f) + ((_e947 * 0.02f) * _e952)));
let _e957 = h_3[1u];
let _e962 = mix((0.22f + (0.55f * _e957)), (0.1f + (2.6f * _e955)), _e952);
let _e968 = (mix(1f, (smoothstep(0f, 0.15f, _e955) * smoothstep(1f, 0.7f, _e955)), _e952) * -(_e929));
let _e969 = (_e937 + 0.5f);
param_29 = (_e969 * _e935);
param_30 = _e402;
let _e971 = fiGround_f((&param_29), (&param_30));
param_31 = clamp(_e971, vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e973 = piece_f((&param_31));
k = _e973;
let _e976 = k[3u];
let _e980 = k[3u];
let _e984 = given.uKind[1i];
let _e987 = given.uKind[3i];
let _e988 = h_3[0u];
let _e992 = k[3u];
let _e995 = (((_e973.xyz / vec3(max(_e976, 0.04f))) * _e980) + ((mix(_e984, _e987, vec3(_e988)) * 0.5f) * (1f - _e992)));
let _e996 = h_3[1u];
let _e999 = k[3u];
let _e1002 = ((0.06f + (0.1f * _e996)) * (0.7f + (0.5f * _e999)));
if _e681 {
phi_5910_ = mix(1f, 0.28f, smoothstep(0f, _e962, _e684));
} else {
phi_5910_ = 1f;
}
let _e1006 = phi_5910_;
let _e1007 = h_3[0u];
let _e1017 = (vec2<f32>((_e412 - ((_e969 + ((_e1007 - 0.5f) * 0.4f)) * _e935)), ((_e684 - _e962) * _e1006)) / vec2(_e1002));
e_1 = _e1017;
let _e1018 = length(_e1017);
let _e1021 = e_1[0u];
let _e1026 = k[3u];
let _e1030 = uv_1[0u];
param_32 = _e1030;
let _e1031 = fiSeam_f((&param_32));
let _e1034 = (((_e995 * _e995) * (0.2f + (1.1f * _e1026))) * (1f + (2f * _e1031)));
let _e1039 = ((smoothstep((1f + (_e416 / _e1002)), 0.6f, _e1018) * _e686) * _e968);
let _e1040 = (*through);
let _e1055 = fiDay;
let _e1059 = (*col);
(*col) = (_e1059 + (((_e1034 * (((_e1040 * _e968) * smoothstep((0.5f * _e935), 0f, (abs(_e1021) * _e1002))) * _e686)) * ((1.1f * exp(((-(_e1018) * _e1018) * 0.12f))) + (0.25f * exp((_e1018 * -0.9f))))) * (1f - (0.7f * _e1055))));
let _e1061 = (*through);
let _e1064 = k[3u];
let _e1066 = k[3u];
let _e1072 = fiDay;
let _e1075 = (*col);
(*col) = (_e1075 + ((((_e1034 * 1.5f) + (vec3<f32>(1f, 0.9f, 0.75f) * (0.06f + ((0.3f * _e1064) * _e1066)))) * (_e1061 * _e1039)) * (1f - _e1072)));
let _e1077 = (*through);
let _e1079 = fiDay;
let _e1083 = (*col);
(*col) = (_e1083 + ((_e995 * ((_e1077 * _e1039) * _e1079)) * 1.4f));
let _e1085 = fiDay;
let _e1089 = (*through);
(*through) = (_e1089 * (1f - ((_e1039 * _e1085) * 0.92f)));
}
return;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e363 = (*a);
let _e364 = cos(_e363);
let _e365 = (*a);
let _e366 = sin(_e365);
return mat2x2<f32>(vec2<f32>(_e364, -(_e366)), vec2<f32>(_e366, _e364));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_33: vec2<f32>;
var param_34: f32;
var phi_5904_: f32;
var phi_5903_: f32;
var phi_5902_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5904_ = 0.5f;
phi_5903_ = 0f;
phi_5902_ = 0i;
loop {
let _e366 = phi_5904_;
let _e368 = phi_5903_;
let _e370 = phi_5902_;
local = _e368;
if (_e370 < 5i) {
let _e372 = (*p_4);
param_33 = _e372;
let _e373 = noise_f((&param_33));
param_34 = 0.5f;
let _e376 = rot_f((&param_34));
let _e377 = (*p_4);
(*p_4) = (((_e376 * _e377) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e366 * 0.5f);
local_2 = (_e368 + (_e366 * _e373));
continue;
} else {
break;
}
continuing {
let _e387 = local_1;
phi_5904_ = _e387;
let _e390 = local_2;
phi_5903_ = _e390;
phi_5902_ = (_e370 + 1i);
}
}
let _e384 = local;
return _e384;
}
fn fiSky_f(d: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_35: vec2<f32>;
var e_2: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var phi_5905_: vec3<f32>;
var phi_5906_: vec3<f32>;
var phi_5907_: vec3<f32>;
var phi_5908_: vec3<f32>;
let _e368 = (*d)[1u];
let _e369 = max(_e368, 0f);
let _e370 = fiDay;
phi_5905_ = vec3<f32>(0f, 0f, 0f);
if (_e370 > 0f) {
let _e374 = given.uKind[1i];
let _e378 = given.uKind[1i][0u];
let _e382 = given.uKind[1i][1u];
let _e387 = given.uKind[1i][2u];
let _e393 = fiDay;
phi_5905_ = (mix(vec3<f32>(2.3f, 2.2f, 2.05f), (vec3<f32>(1.25f, 1.3f, 1.36f) * mix(vec3<f32>(1f, 1f, 1f), (_e374 / vec3((max(max(_e378, _e382), _e387) + 0.01f))), vec3<f32>(0.3f, 0.3f, 0.3f))), vec3(smoothstep(0f, 0.6f, _e369))) * _e393);
}
let _e400 = phi_5905_;
let _e401 = fiDusk;
phi_5906_ = _e400;
if (_e401 > 0f) {
let _e404 = (*d)[0u];
let _e407 = given.uTime;
let _e410 = (*d)[1u];
param_35 = vec2<f32>(((_e404 * 1.1f) + (_e407 * 0.006f)), (_e410 * 8f));
let _e413 = noise_f((&param_35));
let _e415 = (0.8f + (0.4f * _e413));
let _e416 = fiDusk;
let _e418 = given.uLevel;
let _e424 = given.uKind[3i];
let _e434 = given.uKind[1i];
let _e444 = given.uKind[0i];
phi_5906_ = (_e400 + (((((((_e424 * _e424) * 1.15f) * exp((_e369 * -9f))) * _e415) + ((((_e434 * _e434) * 0.75f) * exp((_e369 * -3.2f))) * _e415)) + ((_e444 * _e444) * 0.2f)) * (_e416 * (0.85f + (0.35f * _e418)))));
}
let _e451 = phi_5906_;
let _e454 = given.uOwn[6i];
phi_5907_ = _e451;
if (_e454 > 0f) {
let _e456 = (*d);
let _e458 = length((_e456 - vec2<f32>(-0.3f, 0.115f)));
let _e462 = given.uKind[3i];
let _e464 = (_e462 * mix(_e462, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)));
let _e465 = fiDay;
let _e480 = given.uLevel;
let _e488 = given.uKind[4i];
let _e490 = fiDay;
phi_5907_ = mix((_e451 + (((_e464 * (_e454 * (1f - (0.6f * _e465)))) * ((0.5f * exp((_e458 * -4f))) + (0.6f * exp((_e458 * -13f))))) * (0.8f + (0.4f * _e480)))), mix((_e464 * 2.6f), (_e488 * 1.2f), vec3(_e490)), vec3((smoothstep(0.058f, 0.054f, _e458) * _e454)));
}
let _e497 = phi_5907_;
phi_5908_ = _e497;
if (_e454 < 0f) {
let _e499 = (*d);
let _e501 = ((_e499 - vec2<f32>(0.3f, 0.1f)) * vec2<f32>(2.7777777f, 2.7777777f));
e_2 = _e501;
let _e502 = dot(_e501, _e501);
let _e510 = clamp(dot(vec3<f32>(_e501.x, _e501.y, sqrt(max((1f - _e502), 0f))), vec3<f32>(-0.62f, 0.34f, 0.7f)), 0f, 1f);
let _e512 = e_2[1u];
param_36 = (_e501 * 3f);
let _e515 = fbm_f((&param_36));
let _e519 = e_2[0u];
let _e522 = given.uTime;
param_37 = vec2<f32>(((_e512 * 5f) + (0.5f * _e515)), ((_e519 * 0.8f) + (_e522 * 0.004f)));
let _e526 = fbm_f((&param_37));
let _e529 = given.uKind[2i];
let _e532 = given.uKind[1i];
let _e543 = given.uLevel;
let _e546 = (((mix(_e529, _e532, vec3(_e526)) * (0.05f + ((1.05f * _e510) * _e510))) * (0.6f + (0.7f * _e526))) * (0.85f + (0.3f * _e543)));
let _e549 = given.uRes[1u];
let _e551 = (3.8888886f / _e549);
let _e555 = fiDay;
let _e558 = -(_e454);
let _e561 = sqrt(_e502);
let _e566 = fiDay;
let _e572 = max((_e561 - 1f), 0f);
phi_5908_ = (mix(_e497, mix(_e546, ((_e497 * 0.62f) + (_e546 * 0.5f)), vec3(_e555)), vec3((_e558 * smoothstep((1f + _e551), (1f - _e551), _e561)))) + ((((_e532 * (_e558 * (1f - _e566))) * 0.1f) * exp((_e572 * -5f))) * smoothstep(0.9f, 1f, _e561)));
}
let _e581 = phi_5908_;
return _e581;
}
fn fiFog_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_1: vec2<f32>;
var param_38: vec2<f32>;
var g: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: f32;
var uv_2: vec2<f32>;
var param_49: f32;
var param_50: f32;
var m_2: vec4<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec4<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var uv_3: vec2<f32>;
var param_70: f32;
var param_71: f32;
var m_3: vec4<f32>;
var param_72: vec2<f32>;
var h_4: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec4<f32>;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var phi_2221_: bool;
var phi_2232_: bool;
var phi_2239_: bool;
var phi_2246_: bool;
var phi_5911_: f32;
var phi_5917_: f32;
var phi_5918_: f32;
var phi_5919_: f32;
var phi_5920_: f32;
var phi_5950_: f32;
var phi_5942_: f32;
var phi_5964_: f32;
var phi_5961_: f32;
var phi_5936_: vec3<f32>;
var phi_5933_: f32;
var phi_5929_: f32;
var phi_5927_: i32;
var phi_5968_: f32;
var phi_6039_: vec3<f32>;
var phi_6026_: f32;
var phi_5965_: f32;
var phi_2498_: bool;
var phi_6063_: f32;
var phi_6036_: vec3<f32>;
var phi_6023_: f32;
var phi_5975_: f32;
var phi_5979_: f32;
var phi_5982_: f32;
var phi_5984_: f32;
var phi_6001_: f32;
var phi_5985_: f32;
var phi_5996_: f32;
var phi_6004_: f32;
var phi_6031_: f32;
var phi_6069_: vec3<f32>;
var phi_6068_: f32;
var phi_5937_: vec3<f32>;
var phi_5934_: f32;
var phi_5928_: f32;
var phi_5935_: vec3<f32>;
var phi_5932_: f32;
var phi_5952_: vec3<f32>;
var phi_5944_: f32;
var phi_5954_: vec3<f32>;
var phi_5953_: vec3<f32>;
var local_3: f32;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
let _e418 = given.uTime;
let _e419 = (_e418 * 0.05f);
let _e422 = (1.9f + (0.12f * sin(_e419)));
let _e424 = (*p_5)[0u];
let _e426 = (*p_5)[1u];
rd_1 = vec2<f32>(_e424, (_e426 - 0.21f));
let _e431 = given.uOwn[1i];
let _e433 = max(-(_e431), 0f);
let _e436 = given.uOwn[5i];
let _e437 = max(_e436, 0f);
let _e440 = given.uOwn[0i];
let _e441 = (_e440 != 0f);
phi_2221_ = _e441;
if !(_e441) {
let _e445 = given.uOwn[6i];
phi_2221_ = (_e445 != 0f);
}
let _e448 = phi_2221_;
let _e449 = (_e431 > 0f);
phi_2232_ = _e449;
if !(_e449) {
let _e453 = given.uOwn[2i];
phi_2232_ = (_e453 > 0f);
}
let _e456 = phi_2232_;
phi_2239_ = _e456;
if !(_e456) {
let _e460 = given.uOwn[3i];
phi_2239_ = (_e460 != 0f);
}
let _e463 = phi_2239_;
phi_2246_ = _e463;
if !(_e463) {
let _e467 = given.uOwn[4i];
phi_2246_ = (_e467 < 0f);
}
let _e470 = phi_2246_;
phi_5917_ = _e422;
if (_e436 != 0f) {
if (_e436 > 0f) {
phi_5911_ = (-0.6f * _e436);
} else {
phi_5911_ = (-0.36f * _e436);
}
let _e476 = phi_5911_;
let _e478 = rd_1[1u];
rd_1[1u] = (_e478 + _e476);
phi_5917_ = (_e422 * (1f + (1.1f * _e437)));
}
let _e484 = phi_5917_;
let _e486 = gl_FragCoord_1[0u];
let _e489 = given.uRes[1u];
let _e491 = gl_FragCoord_1[1u];
let _e493 = gl_FragCoord_1;
param_38 = (vec4<f32>(_e486, (_e489 - _e491), _e493.z, _e493.w).xy + vec2((fract(_e418) * 37f)));
let _e503 = hash21_f((&param_38));
let _e506 = (0.8f * sin((_e418 * 0.043f)));
let _e509 = given.uOwn[2i];
let _e510 = -(_e509);
let _e513 = given.uOwn[4i];
let _e519 = given.uOwn[7i];
let _e522 = given.uOwn[3i];
let _e530 = rd_1[1u];
if (_e530 < -0.001f) {
let _e532 = rd_1[1u];
phi_5918_ = min((_e484 / -(_e532)), 60f);
} else {
phi_5918_ = 60f;
}
let _e537 = phi_5918_;
let _e539 = rd_1[0u];
let _e542 = vec2<f32>(((_e539 * _e537) + _e506), _e537);
g = _e542;
param_39 = ((_e542 * vec2<f32>(0.42f, 0.26f)) + vec2<f32>(2f, 2f));
let _e545 = noise_f((&param_39));
param_40 = (_e542 * 1.3f);
let _e548 = noise_f((&param_40));
let _e551 = smoothstep(0.36f, 0.68f, ((_e545 * 0.75f) + (0.25f * _e548)));
let _e552 = rd_1[1u];
if (_e552 < 0f) {
phi_5919_ = mix(0.1f, 0.46f, _e551);
} else {
phi_5919_ = 0f;
}
let _e556 = phi_5919_;
phi_5950_ = _e551;
phi_5942_ = _e556;
if (_e433 > 0f) {
let _e558 = rd_1[1u];
if (_e558 < 0f) {
phi_5920_ = mix(_e556, 0.8f, _e433);
} else {
phi_5920_ = 0f;
}
let _e562 = phi_5920_;
phi_5950_ = mix(_e551, 1f, _e433);
phi_5942_ = _e562;
}
let _e565 = phi_5950_;
let _e567 = phi_5942_;
let _e568 = (_e437 > 0f);
phi_5964_ = 1.26f;
phi_5961_ = 2.1f;
if _e568 {
let _e570 = rd_1[1u];
let _e574 = max(((_e484 - 2f) / max(-(_e570), 0.05f)), 1f);
phi_5964_ = mix(1.26f, pow((max((_e537 * 1.25f), (_e574 * 1.1f)) / _e574), 0.083333336f), _e437);
phi_5961_ = mix(2.1f, _e574, _e437);
}
let _e583 = phi_5964_;
let _e585 = phi_5961_;
let _e586 = fiWorld;
let _e587 = (_e586 > 0f);
if _e470 {
let _e588 = rd_1[0u];
param_41 = vec2<f32>(_e588, 0f);
let _e590 = fiSky_f((&param_41));
let _e591 = fiDay;
let _e593 = fiDusk;
fiAir = (_e590 * ((0.8f * _e591) + (0.28f * _e593)));
}
phi_5936_ = vec3<f32>(0f, 0f, 0f);
phi_5933_ = 1f;
phi_5929_ = 0f;
phi_5927_ = 0i;
loop {
let _e598 = phi_5936_;
let _e600 = phi_5933_;
let _e602 = phi_5929_;
let _e604 = phi_5927_;
local_10 = _e598;
local_12 = _e600;
local_14 = _e602;
local_16 = _e598;
local_18 = _e600;
if (_e604 < 12i) {
let _e607 = (f32(_e604) + mix(_e503, 0.5f, (0.85f * max(max(_e510, max(_e513, max(_e431, 0f))), max(_e519, (0.5f * max(_e522, 0f)))))));
phi_5968_ = (2.1f * pow(1.26f, _e607));
if _e568 {
phi_5968_ = (_e585 * pow(_e583, _e607));
}
let _e613 = phi_5968_;
phi_6063_ = _e602;
phi_6036_ = _e598;
phi_6023_ = _e600;
if _e470 {
phi_6039_ = _e598;
phi_6026_ = _e600;
phi_5965_ = _e602;
loop {
let _e615 = phi_6039_;
let _e617 = phi_6026_;
let _e619 = phi_5965_;
local_7 = _e619;
local_8 = _e615;
local_9 = _e617;
let _e620 = (_e619 < 11.5f);
phi_2498_ = _e620;
if _e620 {
phi_2498_ = ((2.1f * pow(1.26f, (_e619 + 0.5f))) < _e613);
}
let _e626 = phi_2498_;
if _e626 {
param_42 = _e619;
let _e627 = rd_1;
param_43 = _e627;
param_44 = _e484;
param_45 = _e506;
param_46 = _e567;
param_47 = _e615;
param_48 = _e617;
fiThing_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
let _e628 = param_47;
let _e629 = param_48;
local_4 = _e628;
local_5 = _e629;
local_6 = (_e619 + 1f);
continue;
} else {
break;
}
continuing {
let _e1161 = local_4;
phi_6039_ = _e1161;
let _e1164 = local_5;
phi_6026_ = _e1164;
let _e1167 = local_6;
phi_5965_ = _e1167;
}
}
let _e1171 = local_7;
phi_6063_ = _e1171;
let _e1174 = local_8;
phi_6036_ = _e1174;
let _e1177 = local_9;
phi_6023_ = _e1177;
}
let _e632 = phi_6063_;
let _e634 = phi_6036_;
let _e636 = phi_6023_;
let _e637 = rd_1[1u];
let _e639 = (_e484 + (_e637 * _e613));
let _e640 = rd_1[0u];
let _e642 = ((_e640 * _e613) + _e506);
param_49 = _e642;
param_50 = _e613;
let _e643 = fiGround_f((&param_49), (&param_50));
uv_2 = _e643;
param_51 = _e643;
let _e644 = piece_f((&param_51));
let _e646 = uv_2[0u];
let _e649 = uv_2[0u];
m_2 = ((_e644 * smoothstep(0f, 0.07f, _e646)) * smoothstep(1f, 0.93f, _e649));
let _e653 = (0.14f + (0.04f * _e613));
local_3 = _e632;
if _e587 {
phi_5975_ = 0f;
} else {
param_52 = (vec2<f32>(((_e642 * 0.5f) + (_e418 * 0.03f)), ((_e613 * 0.5f) - _e419)) + vec2(_e639));
let _e662 = noise_f((&param_52));
phi_5975_ = _e662;
}
let _e664 = phi_5975_;
let _e668 = abs(_e639);
phi_6001_ = 0f;
phi_5985_ = _e653;
if _e587 {
let _e670 = max(_e510, 0f);
let _e671 = max(_e513, 0f);
let _e672 = max(_e519, 0f);
let _e674 = max(-(_e519), 0f);
let _e677 = given.uKind[0i];
let _e680 = given.uKind[1i];
param_53 = vec2<f32>((_e642 * 0.3f), (_e613 * 0.4f));
let _e684 = noise_f((&param_53));
let _e694 = m_2[3u];
let _e696 = (((0.17f * max(_e670, max(_e671, (0.6f * _e672)))) * smoothstep(40f, 20f, _e613)) * (1f - _e694));
let _e697 = (mix(_e677, _e680, vec3(_e684)) * _e696);
let _e702 = m_2;
m_2 = (_e702 + vec4<f32>(_e697.x, _e697.y, _e697.z, _e696));
let _e714 = (_e653 * (((1f + (4.5f * _e671)) * (1f + (1.2f * _e437))) * ((1f + (1.6f * _e672)) + (1.8f * _e674))));
let _e719 = (_e642 + (_e674 * ((_e668 * 2.6f) + (_e418 * 0.16f))));
param_54 = (vec2<f32>(((_e719 * mix(0.5f, 0.75f, _e674)) + (_e418 * 0.03f)), ((_e613 * 0.5f) - _e419)) + vec2((_e668 * (1f - (0.7f * _e674)))));
let _e732 = noise_f((&param_54));
let _e739 = mix((0.25f + ((2.6f * _e732) * _e732)), (((5f * _e732) * _e732) * _e732), _e674);
phi_5979_ = _e739;
if (_e672 > 0f) {
param_55 = vec2<f32>(((_e642 * 1.6f) + (0.5f * sin(((_e668 * 1.4f) + _e613)))), (((_e668 * 1.1f) - (_e418 * 0.22f)) + (_e613 * 3f)));
let _e753 = noise_f((&param_55));
phi_5979_ = mix(_e739, (((5f * _e753) * _e753) * _e753), _e672);
}
let _e759 = phi_5979_;
phi_5982_ = _e759;
if (_e671 > 0f) {
param_56 = vec2<f32>((((_e719 * 1.7f) + (0.5f * sin((_e613 + (_e418 * 0.04f))))) + (0.3f * sin(((_e668 * 1.3f) + (_e613 * 2f))))), ((_e613 * 0.35f) + 5f));
let _e776 = noise_f((&param_56));
phi_5982_ = mix(_e759, (0.08f + (((4.6f * _e776) * _e776) * _e776)), _e671);
}
let _e783 = phi_5982_;
let _e784 = -(_e668);
let _e787 = (exp((_e784 / _e714)) * _e783);
phi_5984_ = _e787;
if (_e670 > 0f) {
param_57 = vec2<f32>((_e642 * 0.16f), ((_e613 * 0.25f) + (_e418 * 0.02f)));
let _e797 = noise_f((&param_57));
let _e803 = (0.5f + (0.5f * cos((((_e668 / (0.2f + (0.035f * _e613))) + (0.6f * _e797)) * 4.2f))));
let _e804 = (_e803 * _e803);
let _e805 = (_e804 * _e804);
phi_5984_ = mix(_e787, (exp((_e784 / (_e714 * 4f))) * (0.04f + ((3.4f * _e805) * _e805))), _e670);
}
let _e815 = phi_5984_;
phi_6001_ = (_e815 * (1f - max((0.9f * max(_e509, 0f)), (0.8f * max(-(_e513), 0f)))));
phi_5985_ = _e714;
}
let _e824 = phi_6001_;
let _e826 = phi_5985_;
let _e827 = (_e639 < 0f);
if _e827 {
phi_5996_ = (exp((_e639 / (_e826 * 2.6f))) * _e567);
} else {
phi_5996_ = (exp((-(_e639) / _e826)) * (0.25f + ((2.6f * _e664) * _e664)));
}
let _e837 = phi_5996_;
phi_6031_ = ((_e837 * _e613) * 0.14f);
if _e587 {
if _e827 {
phi_6004_ = mix((mix(exp((_e639 / (_e826 * 2.6f))), _e824, _e433) * _e567), (_e824 * exp((_e639 * 1.6f))), (max(max(_e513, 0f), max(_e519, 0f)) * (1f - _e433)));
} else {
phi_6004_ = _e824;
}
let _e855 = phi_6004_;
phi_6031_ = ((_e855 * _e613) * mix(0.14f, (1.1f * log(_e583)), _e437));
}
let _e862 = phi_6031_;
let _e864 = m_2;
param_58 = _e864;
param_59 = (_e668 / _e826);
let _e865 = fiDeep_f((&param_58), (&param_59));
let _e866 = fiDay;
if (_e866 > 0f) {
let _e868 = fiDay;
let _e870 = m_2[3u];
let _e876 = (_e868 * (1f - exp(((-(_e870) * _e862) * 3.2f))));
let _e877 = m_2;
let _e879 = m_2[3u];
let _e890 = uv_2[0u];
param_60 = _e890;
let _e891 = fiSeam_f((&param_60));
let _e896 = fiDay;
let _e899 = m_2[3u];
let _e903 = uv_2[0u];
param_61 = _e903;
let _e904 = fiSeam_f((&param_61));
let _e913 = m_2[3u];
let _e918 = fiDay;
phi_6069_ = (_e634 + ((((((((_e877.xyz / vec3(max(_e879, 0.04f))) * 1.25f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * (0.82f + (0.3f * clamp((_e639 * 1.2f), 0f, 1f)))) * (1f + (0.3f * _e891))) * _e876) + ((((_e865 * (1f - _e896)) * ((_e899 * 2.7f) + 0.07f)) * (1f + (3.5f * _e904))) * _e862)) * _e636));
phi_6068_ = (_e636 * ((1f - _e876) * mix(exp(((-(_e913) * _e862) * 1.6f)), 1f, _e918)));
continue;
}
let _e924 = m_2[3u];
let _e928 = uv_2[0u];
param_62 = _e928;
let _e929 = fiSeam_f((&param_62));
let _e935 = m_2[3u];
phi_6069_ = (_e634 + ((((_e865 * _e636) * ((_e924 * 2.7f) + 0.07f)) * (1f + (3.5f * _e929))) * _e862));
phi_6068_ = (_e636 * exp(((-(_e935) * _e862) * 1.6f)));
continue;
} else {
break;
}
continuing {
let _e942 = phi_6069_;
let _e944 = phi_6068_;
phi_5936_ = _e942;
phi_5933_ = _e944;
let _e1156 = local_3;
phi_5929_ = _e1156;
phi_5927_ = (_e604 + 1i);
}
}
let _e1206 = local_16;
phi_5935_ = _e1206;
let _e1211 = local_18;
phi_5932_ = _e1211;
if _e470 {
let _e1191 = local_10;
phi_5937_ = _e1191;
let _e1196 = local_12;
phi_5934_ = _e1196;
let _e1201 = local_14;
phi_5928_ = _e1201;
loop {
let _e947 = phi_5937_;
let _e949 = phi_5934_;
let _e951 = phi_5928_;
local_17 = _e947;
local_19 = _e949;
if (_e951 < 11.5f) {
param_63 = _e951;
let _e953 = rd_1;
param_64 = _e953;
param_65 = _e484;
param_66 = _e506;
param_67 = _e567;
param_68 = _e947;
param_69 = _e949;
fiThing_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e954 = param_68;
let _e955 = param_69;
local_11 = _e954;
local_13 = _e955;
local_15 = (_e951 + 1f);
continue;
} else {
break;
}
continuing {
let _e1193 = local_11;
phi_5937_ = _e1193;
let _e1198 = local_13;
phi_5934_ = _e1198;
let _e1203 = local_15;
phi_5928_ = _e1203;
}
}
let _e1208 = local_17;
phi_5935_ = _e1208;
let _e1213 = local_19;
phi_5932_ = _e1213;
}
let _e958 = phi_5935_;
let _e960 = phi_5932_;
let _e961 = rd_1[1u];
if (_e961 < -0.001f) {
let _e964 = g[0u];
param_70 = _e964;
let _e966 = g[1u];
param_71 = _e966;
let _e967 = fiGround_f((&param_70), (&param_71));
uv_3 = _e967;
param_72 = _e967;
let _e968 = piece_f((&param_72));
m_3 = _e968;
let _e974 = (_e542 * (48f / exp2(floor(log2(max(_e537, 1f))))));
param_73 = floor(_e974);
let _e978 = hash22_f((&param_73));
h_4 = _e978;
let _e985 = h_4[0u];
let _e989 = h_4[1u];
let _e992 = h_4[1u];
phi_5952_ = _e958;
phi_5944_ = _e960;
if _e448 {
let _e1002 = ((_e542 * vec2<f32>(0.5f, 2.2f)) + vec2<f32>((_e418 * 0.02f), _e419));
param_74 = (_e1002 * 1.7f);
let _e1004 = noise_f((&param_74));
param_75 = (_e1002 * vec2<f32>(5f, 4f));
let _e1006 = noise_f((&param_75));
let _e1015 = exp((_e537 * -0.07f));
let _e1016 = ((((_e1004 + (0.5f * _e1006)) - 0.75f) * (0.05f + (0.05f * _e433))) * _e1015);
let _e1017 = rd_1[0u];
let _e1019 = rd_1[1u];
param_76 = vec2<f32>((_e1017 + _e1016), max((-(_e1019) + (_e1016 * 1.6f)), 0f));
let _e1025 = fiSky_f((&param_76));
let _e1026 = fiDay;
param_77 = (_e542 * vec2<f32>(1.2f, 0.8f));
let _e1029 = noise_f((&param_77));
param_78 = (_e542 * 6f);
let _e1036 = noise_f((&param_78));
let _e1043 = rd_1[0u];
param_79 = vec2<f32>(_e1043, 0f);
let _e1045 = fiSky_f((&param_79));
let _e1046 = fiDay;
let _e1051 = fiDusk;
let _e1057 = rd_1[0u];
param_80 = vec2<f32>(_e1057, 0f);
let _e1059 = fiSky_f((&param_80));
let _e1064 = m_3[3u];
let _e1069 = fiDay;
let _e1071 = m_3[3u];
let _e1080 = fiDay;
let _e1089 = fiDay;
let _e1094 = fiDay;
phi_5952_ = (_e958 + ((mix(mix((mix(((vec3<f32>(1.75f, 1.7f, 1.62f) * _e1026) * ((0.9f + ((0.16f * (_e1029 - 0.5f)) * smoothstep(30f, 8f, _e537))) + ((0.1f * (_e1036 - 0.5f)) * smoothstep(14f, 4f, _e537)))), _e1045, vec3((_e1046 * (1f - _e1015)))) + (_e1059 * ((_e1051 * 0.75f) * (1f - exp((_e537 * -0.045f)))))), ((_e968.xyz / vec3(max(_e1064, 0.05f))) * 1.6f), vec3((((_e1069 * 0.55f) * clamp((_e1071 * 1.4f), 0f, 1f)) * smoothstep(60f, 20f, _e537)))), ((_e1025 * 0.82f) * mix(1f, 0.9f, _e1080)), vec3((_e567 * mix(smoothstep(60f, 8f, _e537), 1.15f, _e433)))) * _e960) * mix(1f, 0.75f, (_e1089 * _e433))));
phi_5944_ = (_e960 * (1f - (_e1094 * (1f - (0.25f * _e433)))));
}
let _e1101 = phi_5952_;
let _e1103 = phi_5944_;
param_81 = _e968;
param_82 = 0f;
let _e1108 = fiDeep_f((&param_81), (&param_82));
let _e1111 = m_3[3u];
let _e1116 = uv_3[0u];
param_83 = _e1116;
let _e1117 = fiSeam_f((&param_83));
phi_5953_ = (_e1101 + ((((((_e1108 * (_e1103 * (1f - (0.9f * max(_e433, _e509))))) * ((_e1111 * 1.6f) + 0.2f)) * (1f + (4f * _e1117))) * (0.1f + (0.9f * max(((smoothstep(0.3f, 0.1f, length(((fract(_e974) - vec2<f32>(0.5f, 0.5f)) - ((_e978 - vec2<f32>(0.5f, 0.5f)) * 0.5f)))) * step(0.72f, _e985)) * (0.4f + (0.6f * sin(((_e418 * (0.4f + _e989)) + (_e992 * 40f)))))), 0f)))) * (1f - (0.8f * _e565))) * smoothstep(60f, 20f, _e537)));
} else {
phi_5954_ = _e958;
if _e448 {
let _e1131 = rd_1;
param_84 = _e1131;
let _e1132 = fiSky_f((&param_84));
phi_5954_ = (_e958 + (_e1132 * _e960));
}
let _e1136 = phi_5954_;
phi_5953_ = _e1136;
}
let _e1138 = phi_5953_;
return _e1138;
}
fn fiGlow_f(m_4: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_85: vec3<f32>;
var param_86: f32;
let _e366 = (*m_4)[3u];
let _e367 = (*m_4);
let _e371 = (_e367.xyz / vec3(max(_e366, 0.03f)));
let _e374 = fiWorld;
let _e381 = fiWorld;
param_85 = max(mix(vec3(dot(_e371, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), _e371, vec3(mix(1.9f, 1.2f, _e374))), vec3<f32>(0f, 0f, 0f));
param_86 = (((0.42f - _e366) * 0.13f) * (1f - (0.75f * _e381)));
let _e385 = hueShift_f((&param_85), (&param_86));
let _e395 = fiWorld;
return ((max(_e385, vec3<f32>(0f, 0f, 0f)) * (((_e366 * _e366) * 1.9f) + (_e366 * 0.16f))) + (((vec3<f32>(1f, 0.9f, 0.8f) * pow(_e366, 5f)) * 0.5f) * (1f - (0.8f * _e395))));
}
fn fiSoft_f(uv_4: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> vec4<f32> {
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
let _e369 = (*uv_4);
param_87 = _e369;
let _e370 = piece_f((&param_87));
let _e372 = (*uv_4);
let _e373 = (*r_1);
param_88 = (_e372 + vec2<f32>(_e373, 0f));
let _e376 = piece_f((&param_88));
let _e377 = (*uv_4);
let _e378 = (*r_1);
param_89 = (_e377 - vec2<f32>(_e378, 0f));
let _e381 = piece_f((&param_89));
let _e383 = (*uv_4);
let _e384 = (*r_1);
param_90 = (_e383 + vec2<f32>(0f, (_e384 * 0.7f)));
let _e388 = piece_f((&param_90));
let _e390 = (*uv_4);
let _e391 = (*r_1);
param_91 = (_e390 - vec2<f32>(0f, (_e391 * 0.7f)));
let _e395 = piece_f((&param_91));
return ((_e370 * 0.36f) + ((((_e376 + _e381) + _e388) + _e395) * 0.16f));
}
fn fiLight_f(uv_5: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var m_5: vec4<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: vec4<f32>;
var param_95: vec4<f32>;
let _e370 = (*uv_5)[0u];
let _e372 = (*uv_5)[0u];
let _e376 = (*uv_5)[1u];
let _e379 = (*uv_5)[1u];
let _e382 = (*uv_5);
param_92 = clamp(_e382, vec2<f32>(0.004f, 0.004f), vec2<f32>(0.996f, 0.996f));
let _e384 = (*soft);
param_93 = _e384;
let _e385 = fiSoft_f((&param_92), (&param_93));
m_5 = _e385;
param_94 = _e385;
let _e386 = fiGlow_f((&param_94));
let _e387 = (*uv_5)[0u];
let _e389 = given.uLoop;
let _e390 = (_e387 - _e389);
let _e392 = (-(_e390) * _e390);
let _e393 = (*soft);
let _e394 = (*soft);
let _e405 = given.uHits;
let _e409 = fiWorld;
let _e416 = m_5[3u];
param_95 = ((vec4<f32>(_e385.x, _e385.y, _e385.z, _e416) * 0.6f) + vec4<f32>(0.02f, 0.02f, 0.02f, 0.02f));
let _e423 = fiGlow_f((&param_95));
let _e429 = given.uLevel;
return ((_e386 + (((((_e386 * 2.2f) + (_e423 * 0.6f)) + vec3<f32>(0.012f, 0.013f, 0.016f)) * (((exp((_e392 / (0.00022f + ((_e393 * _e394) * 0.3f)))) + (0.3f * exp((_e392 * 166.66667f)))) * (1f + (1.5f * _e405))) * (1f - (0.6f * _e409)))) * (0.5f + (0.8f * _e429)))) * (((smoothstep(-0.02f, 0.1f, _e370) * smoothstep(1.02f, 0.9f, _e372)) * smoothstep(-0.02f, 0.1f, _e376)) * smoothstep(1.02f, 0.92f, _e379)));
}
fn fiSpecks_f(uv_6: ptr<function, vec2<f32>>, asp: ptr<function, f32>, rows: ptr<function, f32>, seed: ptr<function, f32>, turn_1: ptr<function, f32>) -> vec3<f32> {
var param_96: f32;
var h_5: vec2<f32>;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
let _e375 = (*turn_1);
param_96 = _e375;
let _e376 = rot_f((&param_96));
let _e377 = (*uv_6);
let _e378 = (*asp);
let _e382 = (*rows);
let _e384 = (*seed);
let _e387 = (((_e376 * (_e377 * vec2<f32>(_e378, 1f))) * _e382) + vec2((_e384 * 13.7f)));
let _e388 = floor(_e387);
let _e391 = (*seed);
param_97 = (_e388 + vec2(_e391));
let _e394 = hash22_f((&param_97));
h_5 = _e394;
let _e396 = ((_e394 - vec2<f32>(0.5f, 0.5f)) * 0.56f);
let _e397 = (*turn_1);
param_98 = -(_e397);
let _e399 = rot_f((&param_98));
let _e402 = (*seed);
let _e406 = (*rows);
let _e410 = (*asp);
param_99 = ((_e399 * ((((_e388 + vec2<f32>(0.5f, 0.5f)) + _e396) - vec2((_e402 * 13.7f))) / vec2(_e406))) / vec2<f32>(_e410, 1f));
param_100 = 0.02f;
let _e413 = fiLight_f((&param_99), (&param_100));
let _e414 = dot(_e413, vec3<f32>(0.4f, 0.45f, 0.35f));
let _e418 = (1f - exp((_e414 * -3.2f)));
let _e420 = h_5[0u];
let _e423 = h_5[1u];
let _e428 = given.uTime;
let _e429 = h_5[1u];
let _e433 = h_5[0u];
let _e439 = clamp((fract(((_e420 * 7.31f) + (_e423 * 3.17f))) + (0.07f * sin(((_e428 * (0.25f + (0.5f * _e429))) + (_e433 * 50f))))), 0f, 1f);
let _e442 = smoothstep((_e439 - 0.06f), (_e439 + 0.1f), _e418);
let _e443 = h_5[1u];
let _e449 = (((0.16f + (0.3f * _e443)) * _e442) * (0.7f + (0.5f * _e418)));
let _e450 = (*rows);
let _e453 = given.uRes[1u];
let _e455 = ((_e450 / _e453) * 1.3f);
let _e466 = h_5[0u];
param_101 = (_e413 / vec3(max(_e414, 0.02f)));
param_102 = ((_e466 - 0.5f) * 0.22f);
let _e469 = hueShift_f((&param_101), (&param_102));
return ((max(_e469, vec3<f32>(0f, 0f, 0f)) * (smoothstep((_e449 + _e455), (_e449 - _e455), length(((fract(_e387) - vec2<f32>(0.5f, 0.5f)) - _e396))) * step(0.001f, _e442))) * (0.5f + (0.9f * _e418)));
}
fn fiPrint_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
let _e384 = given.uRes[0u];
let _e387 = given.uRes[1u];
let _e388 = (_e384 / _e387);
let _e390 = (*p_6)[0u];
let _e395 = (*p_6)[1u];
let _e400 = given.uTime;
let _e407 = (vec2<f32>((((_e390 / _e388) * 1.04f) + 0.5f), (0.5f - (_e395 * 1.08f))) + (vec2<f32>(sin((_e400 * 0.07f)), cos((_e400 * 0.053f))) * 0.006f));
param_103 = _e407;
param_104 = _e388;
param_105 = 118f;
param_106 = 1f;
param_107 = 0.31f;
let _e408 = fiSpecks_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
param_108 = _e407;
param_109 = _e388;
param_110 = 171f;
param_111 = 2f;
param_112 = -0.52f;
let _e409 = fiSpecks_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
param_113 = _e407;
param_114 = _e388;
param_115 = 67f;
param_116 = 3f;
param_117 = 1.13f;
let _e412 = fiSpecks_f((&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
param_118 = _e407;
param_119 = 0.06f;
let _e415 = fiLight_f((&param_118), (&param_119));
param_120 = _e415;
param_121 = -0.04f;
let _e416 = hueShift_f((&param_120), (&param_121));
return (((_e408 + (_e409 * 0.8f)) + (_e412 * 0.9f)) + (_e416 * 0.13f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e363 = (*n);
return fract((sin((_e363 * 127.1f)) * 43758.547f));
}
fn fiPlace_f(c_6: ptr<function, vec2<f32>>, asp_1: ptr<function, f32>) -> vec4<f32> {
var p_7: vec2<f32>;
var param_122: vec2<f32>;
var n_1: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var phi_6110_: f32;
var phi_6112_: f32;
var phi_6120_: f32;
var phi_6116_: f32;
var phi_6117_: f32;
let _e370 = (*c_6);
let _e372 = (*asp_1);
let _e374 = ((_e370 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(_e372, 1f));
p_7 = _e374;
let _e375 = length(_e374);
let _e378 = given.uOwn[1i];
phi_6112_ = 1f;
if (_e378 > 0f) {
if (_e375 > 0.0001f) {
let _e382 = p_7[0u];
let _e384 = p_7[1u];
phi_6110_ = ((atan2(_e382, _e384) * 0.15915494f) + 0.5f);
} else {
phi_6110_ = 0.5f;
}
let _e389 = phi_6110_;
let _e390 = (*c_6);
(*c_6) = mix(_e390, vec2<f32>(fract(_e389), (0.02f + (_e375 * 2f))), vec2(_e378));
let _e398 = p_7;
param_122 = (_e398 * 5f);
let _e400 = noise_f((&param_122));
phi_6112_ = mix(1f, ((smoothstep(0.53f, 0.5f, _e375) * smoothstep(0.035f, 0.07f, _e375)) * mix(1f, smoothstep(0.1f, 0.6f, (0.5f + (0.5f * cos(((_e375 * 95f) + (2.2f * _e400)))))), 0.75f)), _e378);
}
let _e414 = phi_6112_;
let _e417 = given.uOwn[5i];
phi_6120_ = 1f;
phi_6116_ = _e414;
if (_e417 > 0f) {
let _e419 = p_7;
let _e420 = (_e419 * vec2<f32>(2.173913f, 2.173913f));
n_1 = _e420;
let _e421 = dot(_e420, _e420);
let _e424 = sqrt(max((1f - _e421), 0f));
let _e426 = n_1[0u];
let _e432 = n_1[1u];
let _e438 = (*c_6);
(*c_6) = mix(_e438, (vec2<f32>(0.04f, 0.04f) + (vec2<f32>(((atan2(_e426, (_e424 + 0.001f)) * 0.31830987f) + 0.5f), ((asin(clamp(_e432, -1f, 1f)) * 0.31830987f) + 0.5f)) * 0.92f)), vec2(_e417));
phi_6120_ = mix(1f, (0.16f + (1.1f * clamp(dot(vec3<f32>(_e420.x, _e420.y, _e424), vec3<f32>(-0.5f, -0.45f, 0.74f)), 0f, 1f))), _e417);
phi_6116_ = (_e414 * mix(1f, smoothstep(1f, 0.97f, _e421), _e417));
}
let _e455 = phi_6120_;
let _e457 = phi_6116_;
let _e460 = given.uOwn[4i];
if (_e460 < 0f) {
let _e462 = (*c_6);
let _e464 = (*asp_1);
let _e466 = ((_e462 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(_e464, 1f));
p_7 = _e466;
let _e467 = (_e466 - vec2<f32>(-0.16f, 0.03f));
let _e468 = dot(_e467, _e467);
let _e474 = given.uTime;
param_123 = (_e460 * ((3.6f * exp((_e468 * -4.5f))) + (0.12f * sin((_e474 * 0.07f)))));
let _e480 = rot_f((&param_123));
let _e481 = (_e480 * _e467);
p_7 = (_e481 + vec2<f32>(-0.16f, 0.03f));
let _e483 = (_e481 + vec2<f32>(-0.67999995f, 0.13f));
let _e486 = dot(_e483, _e483);
param_124 = ((_e460 * -2.2f) * exp((_e486 * -8f)));
let _e491 = rot_f((&param_124));
let _e493 = ((_e491 * _e483) + vec2<f32>(0.52f, -0.1f));
p_7 = _e493;
let _e494 = (*asp_1);
(*c_6) = ((_e493 / vec2<f32>(_e494, 1f)) + vec2<f32>(0.5f, 0.5f));
}
phi_6117_ = _e457;
if (_e417 < 0f) {
let _e500 = (*c_6)[0u];
let _e502 = ((_e500 - 0.5f) * 6f);
let _e503 = floor(_e502);
let _e504 = (_e502 - _e503);
let _e506 = (*c_6)[1u];
let _e507 = (*c_6)[1u];
param_125 = (_e503 + 3.3f);
let _e509 = hash11_f((&param_125));
let _e513 = -(_e417);
(*c_6)[1u] = mix(_e506, (_e507 + (0.22f * (_e509 - 0.5f))), _e513);
let _e518 = (*c_6)[1u];
let _e521 = (*c_6)[1u];
phi_6117_ = (_e457 * mix(1f, (((smoothstep(0.1f, 0.13f, _e504) * smoothstep(0.9f, 0.87f, _e504)) * smoothstep(0.02f, 0.03f, _e518)) * smoothstep(0.98f, 0.97f, _e521)), _e513));
}
let _e527 = phi_6117_;
let _e528 = (*c_6);
return vec4<f32>(_e528.x, _e528.y, _e527, _e455);
}
fn fiGrain_f(uv_7: ptr<function, vec2<f32>>, asp_2: ptr<function, f32>, rows_1: ptr<function, f32>, seed_1: ptr<function, f32>, turn_2: ptr<function, f32>, shade: ptr<function, f32>, dens: ptr<function, f32>, ink: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_126: f32;
var id: vec2<f32>;
var f_1: vec2<f32>;
var h_6: vec2<f32>;
var param_127: vec2<f32>;
var at: vec2<f32>;
var c_7: vec2<f32>;
var param_128: f32;
var param_129: f32;
var g_1: vec2<f32>;
var param_130: vec2<f32>;
var w: vec2<f32>;
var param_131: f32;
var pl: vec4<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: f32;
var q_1: vec2<f32>;
var e_3: vec2<f32>;
var param_136: f32;
var param_137: f32;
var pm: vec4<f32>;
var param_138: vec2<f32>;
var param_139: vec3<f32>;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: f32;
var phi_6125_: f32;
var phi_6121_: f32;
var phi_6132_: f32;
var phi_6128_: f32;
var phi_6130_: vec2<f32>;
var phi_6134_: f32;
var phi_6139_: f32;
var phi_6137_: vec3<f32>;
let _e400 = given.uOwn[2i];
let _e401 = max(_e400, 0f);
let _e404 = given.uOwn[1i];
let _e406 = max(-(_e404), 0f);
let _e409 = given.uOwn[4i];
let _e410 = max(_e409, 0f);
let _e411 = clamp(_e404, 0f, 1f);
let _e414 = max(_e411, clamp(-(_e409), 0f, 1f));
let _e417 = given.uOwn[3i];
let _e418 = max(_e417, 0f);
let _e420 = max(-(_e417), 0f);
let _e423 = given.uOwn[6i];
let _e424 = max(_e423, 0f);
let _e426 = max(-(_e423), 0f);
(*shade) = 0f;
(*dens) = 0f;
(*ink) = vec3<f32>(0f, 0f, 0f);
let _e429 = max(-(_e400), 0f);
let _e439 = (*rows_1);
(*rows_1) = (_e439 * exp2((((-1.75f * _e401) + (0.85f * _e429)) - (0.8f * max(abs(_e417), max(_e424, (1.3f * _e426)))))));
let _e443 = (*rows_1);
(*rows_1) = (_e443 * (1f - (0.3f * _e406)));
let _e445 = (*rows_1);
(*rows_1) = mix(_e445, (56f * exp2(((-1.2f * _e401) + (1.1f * _e429)))), _e410);
let _e452 = (1f - _e410);
let _e457 = (0.85f * _e418);
let _e460 = (*turn_2);
(*turn_2) = (_e460 * ((_e452 * (1f - clamp((4f * _e406), 0f, 1f))) * (1f - _e457)));
let _e464 = exp2((_e457 * (1f - _e414)));
let _e466 = given.uTime;
let _e469 = given.uOwn[7i];
let _e471 = (*rows_1);
let _e474 = (*seed_1);
let _e478 = (((((_e466 * _e469) * _e471) * 0.022f) * (0.6f + (0.25f * _e474))) / _e464);
if (_e406 > 0f) {
let _e481 = (*uv_7)[1u];
let _e482 = (_e481 - 0.3f);
if (_e482 < 0f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e484 = (_e406 * 2f);
let _e487 = ((1f - _e406) + (_e406 * 0.14f));
let _e498 = (*rows_1);
let _e501 = ((((log(((_e487 + (_e484 * _e482)) / _e487)) / _e484) * _e498) / _e464) + _e478);
let _e502 = floor(_e501);
let _e503 = (_e502 + 0.5f);
let _e506 = (*rows_1);
let _e510 = (_e487 * exp(((((_e503 - _e478) * _e464) / _e506) * _e484)));
let _e512 = (*uv_7)[0u];
let _e514 = (*asp_2);
let _e517 = (*rows_1);
let _e523 = (_e502 - (floor((_e502 / 512f)) * 512f));
let _e524 = (*seed_1);
param_126 = (_e523 + _e524);
let _e526 = hash11_f((&param_126));
let _e528 = ((((((_e512 - 0.5f) * _e514) / _e510) * _e517) * _e464) + (_e526 * 7f));
let _e530 = vec2<f32>(floor(_e528), _e502);
id = _e530;
f_1 = ((vec2<f32>(_e528, _e501) - _e530) - vec2<f32>(0.5f, 0.5f));
let _e538 = (*seed_1);
param_127 = ((_e530 - (floor((_e530 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2((_e538 * 3.1f)));
let _e542 = hash22_f((&param_127));
h_6 = _e542;
at = ((_e542 - vec2<f32>(0.5f, 0.5f)) * 0.5f);
let _e546 = f_1[0u];
let _e549 = at[0u];
let _e551 = (*seed_1);
param_128 = (_e523 + _e551);
let _e553 = hash11_f((&param_128));
let _e557 = (*rows_1);
let _e560 = (*asp_2);
let _e568 = at[1u];
let _e572 = (*rows_1);
c_7 = vec2<f32>((((((((_e528 - _e546) + _e549) - (_e553 * 7f)) * _e510) / (_e557 * _e464)) / (_e560 * mix(1f, (0.7f + (0.25f * _e510)), _e406))) + 0.5f), (((((_e503 + _e568) - _e478) * _e464) / _e572) / (log(((_e487 + (_e406 * 1.56f)) / _e487)) / _e484)));
phi_6125_ = _e510;
} else {
let _e576 = (*turn_2);
param_129 = _e576;
let _e577 = rot_f((&param_129));
let _e578 = (*uv_7);
let _e579 = (*asp_2);
let _e583 = (*rows_1);
let _e586 = vec2<f32>(_e464, (1f / _e464));
let _e588 = (*seed_1);
let _e593 = vec2<f32>(0f, _e478);
g_1 = (((((_e577 * (_e578 * vec2<f32>(_e579, 1f))) * _e583) * _e586) + vec2(((_e588 * 13.7f) * _e452))) + _e593);
let _e595 = (_e410 > 0f);
if _e595 {
let _e597 = g_1[1u];
let _e598 = floor(_e597);
let _e606 = g_1[0u];
g_1[0u] = (_e606 + ((0.5f * (_e598 - (floor((_e598 / 2f)) * 2f))) * _e410));
}
let _e608 = g_1;
let _e609 = floor(_e608);
id = _e609;
f_1 = ((_e608 - _e609) - vec2<f32>(0.5f, 0.5f));
let _e616 = (*seed_1);
param_130 = ((_e609 - (floor((_e609 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2(_e616));
let _e619 = hash22_f((&param_130));
h_6 = _e619;
let _e622 = (((_e619 - vec2<f32>(0.5f, 0.5f)) * 0.56f) * _e452);
at = _e622;
let _e623 = id;
let _e627 = (*seed_1);
w = ((((_e623 + vec2<f32>(0.5f, 0.5f)) + _e622) - _e593) - vec2(((_e627 * 13.7f) * _e452)));
if _e595 {
let _e633 = id[1u];
let _e641 = w[0u];
w[0u] = (_e641 - ((0.5f * (_e633 - (floor((_e633 / 2f)) * 2f))) * _e410));
}
let _e643 = (*turn_2);
param_131 = -(_e643);
let _e645 = rot_f((&param_131));
let _e646 = w;
let _e648 = (*rows_1);
let _e652 = (*asp_2);
c_7 = ((_e645 * ((_e646 / _e586) / vec2(_e648))) / vec2<f32>(_e652, 1f));
phi_6125_ = 1f;
}
let _e656 = phi_6125_;
let _e657 = c_7;
if (_e469 != 0f) {
let _e660 = h_6[0u];
let _e663 = h_6[1u];
let _e666 = fract(((_e660 * 3.3f) + (_e663 * 11f)));
let _e672 = c_7[1u];
c_7[1u] = (_e672 + ((((_e469 * 0.42f) * _e666) * _e666) * _e666));
}
let _e674 = c_7;
param_132 = _e674;
let _e675 = (*asp_2);
param_133 = _e675;
let _e676 = fiPlace_f((&param_132), (&param_133));
pl = _e676;
let _e677 = _e676.xy;
param_134 = _e677;
param_135 = 0.02f;
let _e678 = fiLight_f((&param_134), (&param_135));
let _e679 = dot(_e678, vec3<f32>(0.4f, 0.45f, 0.35f));
let _e681 = h_6[0u];
let _e684 = h_6[1u];
let _e690 = exp((_e679 * -3.2f));
let _e691 = (1f - _e690);
let _e698 = given.uOwn[5i];
let _e704 = max(max((0.5f * _e406), (0.22f * _e410)), max((0.5f * _e411), max((0.3f * abs(_e698)), (0.12f * _e424))));
let _e706 = pl[0u];
let _e708 = given.uLoop;
let _e711 = pl[0u];
let _e715 = exp(((-((_e706 - _e708)) * (_e711 - _e708)) * 160f));
let _e718 = given.uHits;
let _e722 = fiDay;
let _e726 = pl[2u];
(*dens) = ((max(_e691, _e704) + ((_e715 * (0.12f + (0.4f * _e718))) * _e722)) * _e726);
let _e728 = h_6[1u];
let _e732 = h_6[0u];
let _e739 = mix(clamp((fract(((_e681 * 7.31f) + (_e684 * 3.17f))) + (0.07f * sin(((_e466 * (0.25f + (0.5f * _e728))) + (_e732 * 50f))))), 0f, 1f), 0.1f, _e410);
let _e742 = (*dens);
let _e744 = (*dens);
let _e746 = (smoothstep((_e739 - 0.06f), (_e739 + 0.1f), _e742) * smoothstep(0f, 0.02f, _e744));
let _e747 = h_6[1u];
let _e752 = (*dens);
let _e755 = (((0.16f + (0.3f * mix(_e747, 0.75f, _e410))) * _e746) * (0.7f + (0.5f * _e752)));
phi_6121_ = _e755;
if (_e410 > 0f) {
let _e757 = (*dens);
let _e762 = (*dens);
phi_6121_ = mix(_e755, (min((0.12f + (0.36f * sqrt(_e757))), 0.47f) * step(0.01f, _e762)), _e410);
}
let _e767 = phi_6121_;
let _e768 = (_e426 > 0f);
phi_6132_ = _e767;
if _e768 {
phi_6132_ = mix(_e767, min((_e767 * 1.4f), 0.36f), _e426);
}
let _e773 = phi_6132_;
let _e774 = (*rows_1);
let _e779 = given.uRes[1u];
let _e780 = (((_e774 * _e464) / _e656) / _e779);
let _e781 = (_e780 * 1.3f);
let _e782 = f_1;
let _e783 = at;
let _e784 = (_e782 - _e783);
phi_6130_ = _e784;
if ((_e418 > 0f) && (_e414 > 0f)) {
let _e789 = (*asp_2);
let _e791 = ((_e657 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(_e789, 1f));
q_1 = _e791;
e_3 = (_e791 - vec2<f32>(-0.16f, 0.03f));
if (_e404 > 0f) {
let _e795 = q_1[0u];
let _e797 = q_1[1u];
phi_6128_ = atan2(_e795, (0.00001f - _e797));
} else {
let _e802 = e_3[0u];
let _e804 = e_3[1u];
phi_6128_ = atan2(_e802, (0.00001f - _e804));
}
let _e809 = phi_6128_;
param_136 = _e809;
let _e810 = rot_f((&param_136));
let _e811 = (*turn_2);
param_137 = -(_e811);
let _e813 = rot_f((&param_137));
phi_6130_ = mix(_e784, ((_e810 * (_e813 * _e784)) * vec2<f32>(0.75f, 1.9f)), vec2((_e418 * _e414)));
}
let _e821 = phi_6130_;
let _e822 = length(_e821);
let _e823 = (_e822 - _e773);
phi_6134_ = _e823;
if (_e420 > 0f) {
phi_6134_ = mix(_e823, (abs((_e822 - (_e773 * 0.72f))) - (_e773 * 0.24f)), _e420);
}
let _e832 = phi_6134_;
let _e835 = step(0.001f, _e746);
let _e836 = (smoothstep(_e781, (_e780 * -1.3f), _e832) * _e835);
phi_6139_ = _e836;
if _e768 {
let _e837 = h_6[0u];
let _e840 = (0.1f * fract((_e837 * 13f)));
phi_6139_ = mix(_e836, ((smoothstep(((0.035f + _e840) + _e781), ((-0.035f - _e840) - _e781), _e832) * (0.3f + (0.45f * smoothstep(0.35f, 1f, (_e822 / max(_e773, 0.02f)))))) * _e835), _e426);
}
let _e855 = phi_6139_;
let _e856 = f_1;
let _e857 = at;
(*shade) = ((smoothstep(0.16f, -0.14f, (length(((_e856 - _e857) - vec2<f32>(0.09f, 0.12f))) - _e773)) * _e835) * _e424);
let _e870 = given.uKind[0i];
let _e873 = given.uKind[1i];
let _e874 = h_6[0u];
let _e879 = given.uKind[2i];
let _e880 = h_6[1u];
let _e884 = mix(mix(_e870, _e873, vec3(_e874)), _e879, vec3((step(0.7f, _e880) * 0.8f)));
param_138 = clamp(_e677, vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e886 = piece_f((&param_138));
pm = _e886;
let _e889 = pm[3u];
let _e893 = pm[3u];
(*ink) = mix(_e884, (_e886.xyz / vec3(max(_e889, 0.05f))), vec3(clamp(((_e893 * 5f) - _e704), 0f, 1f)));
let _e899 = h_6[0u];
let _e902 = (*ink);
param_139 = _e902;
param_140 = ((_e899 - 0.5f) * 0.06f);
let _e903 = hueShift_f((&param_139), (&param_140));
let _e904 = h_6[1u];
let _e910 = pl[3u];
(*ink) = (max((_e903 * (0.8f + (0.4f * _e904))), vec3<f32>(0f, 0f, 0f)) * mix(1f, _e910, 0.8f));
let _e913 = (*ink);
let _e916 = given.uKind[4i];
(*ink) = mix(_e913, _e916, vec3(((_e715 * clamp(_e718, 0f, 1f)) * 0.8f)));
let _e926 = h_6[0u];
let _e933 = step(0.001f, _e704);
let _e943 = h_6[0u];
param_141 = mix(((_e884 / vec3(max(dot(_e884, vec3<f32>(0.4f, 0.45f, 0.35f)), 0.05f))) * (0.35f + (0.45f * _e926))), (_e678 / vec3(max(_e679, 0.02f))), vec3((clamp(((((1.0001f - _e690) / (_e704 + 0.0001f)) * _e933) + step(_e704, 0.001f)), 0f, 1f) * mix(1f, smoothstep(0f, 0.3f, _e691), _e933))));
param_142 = (((_e943 - 0.5f) * 0.22f) * (1f - (0.7f * _e410)));
let _e949 = hueShift_f((&param_141), (&param_142));
let _e951 = pl[3u];
let _e952 = (max(_e949, vec3<f32>(0f, 0f, 0f)) * _e951);
phi_6137_ = _e952;
if (_e424 > 0f) {
let _e954 = f_1;
let _e955 = at;
let _e959 = ((_e954 - _e955) / vec2(max(_e773, 0.03f)));
let _e968 = clamp(dot(vec3<f32>(_e959.x, _e959.y, sqrt((1f - min(dot(_e959, _e959), 1f)))), vec3<f32>(-0.48f, -0.58f, 0.66f)), 0f, 1f);
let _e969 = pow(_e968, 24f);
let _e975 = vec3(_e424);
let _e977 = (*ink);
let _e978 = (*ink);
(*ink) = mix(_e977, ((_e978 * (0.45f + (0.8f * _e968))) + vec3((0.7f * _e969))), _e975);
phi_6137_ = mix(_e952, ((_e952 * (0.2f + _e968)) + vec3((0.6f * _e969))), _e975);
}
let _e987 = phi_6137_;
return vec4<f32>(_e987.x, _e987.y, _e987.z, _e855);
}
fn fiSheet_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var uv_8: vec2<f32>;
var pl_1: vec4<f32>;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var under: vec3<f32>;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var g_2: vec4<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec3<f32>;
var phi_6140_: f32;
var phi_6141_: vec3<f32>;
var phi_6142_: f32;
var phi_6143_: f32;
var phi_6152_: vec3<f32>;
var phi_6153_: vec3<f32>;
var phi_6151_: vec3<f32>;
var phi_6150_: i32;
var phi_6154_: f32;
var phi_6160_: f32;
var phi_6162_: f32;
var phi_6163_: f32;
var phi_6175_: vec3<f32>;
var phi_6174_: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
let _e387 = given.uRes[0u];
let _e390 = given.uRes[1u];
let _e391 = (_e387 / _e390);
let _e394 = given.uOwn[1i];
let _e396 = max(-(_e394), 0f);
let _e399 = given.uOwn[4i];
let _e400 = max(_e399, 0f);
let _e402 = (*p_8)[0u];
let _e407 = (*p_8)[1u];
let _e412 = given.uTime;
let _e419 = (vec2<f32>((((_e402 / _e391) * 1.04f) + 0.5f), (0.5f - (_e407 * 1.08f))) + (vec2<f32>(sin((_e412 * 0.07f)), cos((_e412 * 0.053f))) * 0.006f));
uv_8 = _e419;
param_143 = _e419;
param_144 = _e391;
let _e420 = fiPlace_f((&param_143), (&param_144));
pl_1 = _e420;
let _e421 = (*p_8);
param_145 = (_e421 * 190f);
let _e423 = noise_f((&param_145));
let _e425 = (*p_8);
param_146 = (_e425 * vec2<f32>(60f, 90f));
let _e427 = noise_f((&param_146));
let _e429 = ((_e423 * 0.6f) + (_e427 * 0.4f));
let _e431 = uv_8[1u];
let _e434 = clamp(((0.3f - _e431) * 2.5f), 0f, 1f);
param_147 = _e420.xy;
param_148 = 0.06f;
let _e436 = fiLight_f((&param_147), (&param_148));
param_149 = _e436;
param_150 = -0.04f;
let _e437 = hueShift_f((&param_149), (&param_150));
let _e439 = pl_1[2u];
let _e442 = pl_1[3u];
let _e444 = (_e396 > 0f);
if _e444 {
let _e445 = uv_8[1u];
phi_6140_ = mix(1f, (smoothstep(0.28f, 0.5f, _e445) * 0.3f), _e396);
} else {
phi_6140_ = 1f;
}
let _e450 = phi_6140_;
let _e451 = (((_e437 * _e439) * _e442) * _e450);
under = _e451;
let _e455 = given.uOwn[6i];
let _e460 = ((_e451 * 0.13f) * (1f + (2.5f * max(-(_e455), 0f))));
let _e463 = (vec3<f32>(1.62f, 1.57f, 1.47f) * (0.94f + (0.1f * _e429)));
phi_6141_ = _e463;
if _e444 {
let _e466 = given.uKind[1i];
let _e471 = uv_8[1u];
let _e478 = given.uKind[0i];
let _e481 = uv_8[1u];
phi_6141_ = (mix(_e463, mix(vec3<f32>(1.9f, 1.85f, 1.75f), (mix(vec3<f32>(1f, 1f, 1f), _e466, vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.35f), vec3(_e434)), vec3((_e396 * step(_e471, 0.3f)))) * mix(vec3<f32>(1f, 1f, 1f), mix(((vec3<f32>(0.12f, 0.12f, 0.12f) + _e478) * 0.55f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.302f, 0.298f, _e481))), vec3(_e396)));
}
let _e489 = phi_6141_;
let _e492 = under[0u];
let _e494 = under[1u];
let _e497 = under[2u];
let _e509 = fiDusk;
phi_6152_ = _e460;
if (_e509 > 0f) {
let _e511 = (*p_8)[1u];
let _e514 = (*p_8);
param_151 = ((_e514 * 2.2f) + vec2<f32>(3f, 3f));
let _e517 = fbm_f((&param_151));
let _e521 = clamp(((0.5f + (0.9f * _e511)) + (0.25f * (_e517 - 0.5f))), 0f, 1f);
let _e522 = (*p_8);
param_152 = ((_e522 * vec2<f32>(2f, 5f)) + vec2<f32>(9f, 9f));
let _e525 = fbm_f((&param_152));
phi_6143_ = _e521;
if _e444 {
let _e528 = uv_8[1u];
if (_e528 < 0.3f) {
phi_6142_ = (1f - (0.9f * _e434));
} else {
phi_6142_ = 0.15f;
}
let _e533 = phi_6142_;
phi_6143_ = mix(_e521, _e533, _e396);
}
let _e536 = phi_6143_;
let _e537 = fiDusk;
let _e540 = given.uKind[0i];
let _e545 = given.uKind[1i];
phi_6152_ = (_e460 + (((mix(((_e540 * _e540) * 0.28f), ((_e545 * _e545) * 0.55f), vec3((_e536 * _e536))) * _e537) * (0.6f + (0.8f * _e525))) * (0.85f + (0.15f * _e429))));
}
let _e558 = phi_6152_;
phi_6153_ = (_e489 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.6f, 0.6f, 0.6f) + ((_e451 * 0.8f) / vec3((max(max(_e492, _e494), _e497) + 0.15f)))), vec3((0.25f * clamp(dot(_e451, vec3<f32>(1f, 1f, 1f)), 0f, 1f)))));
phi_6151_ = _e558;
phi_6150_ = 0i;
loop {
let _e560 = phi_6153_;
let _e562 = phi_6151_;
let _e564 = phi_6150_;
local_20 = _e562;
local_21 = _e560;
if (_e564 < 3i) {
if (_e564 == 2i) {
phi_6154_ = 1f;
} else {
phi_6154_ = (0.85f * (1f - _e400));
}
let _e570 = phi_6154_;
if ((_e400 >= 1f) && (_e564 < 2i)) {
phi_6175_ = _e560;
phi_6174_ = _e562;
continue;
}
let _e574 = (_e564 == 0i);
if _e574 {
phi_6160_ = 67f;
} else {
phi_6160_ = select(118f, 171f, (_e564 == 1i));
}
let _e578 = phi_6160_;
if _e574 {
phi_6162_ = 3f;
} else {
phi_6162_ = select(1f, 2f, (_e564 == 1i));
}
let _e582 = phi_6162_;
if _e574 {
phi_6163_ = 1.13f;
} else {
phi_6163_ = select(0.31f, -0.52f, (_e564 == 1i));
}
let _e586 = phi_6163_;
param_153 = _e419;
param_154 = _e391;
param_155 = _e578;
param_156 = _e582;
param_157 = _e586;
let _e587 = fiGrain_f((&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159), (&param_160));
let _e588 = param_158;
let _e589 = param_159;
let _e590 = param_160;
g_2 = _e587;
let _e594 = max(max(_e455, 0f), max(_e396, (0.5f * _e400)));
let _e596 = g_2[3u];
let _e606 = fiDusk;
let _e611 = g_2[3u];
let _e624 = g_2[3u];
phi_6175_ = mix((_e560 * (1f - ((0.5f * _e588) * _e570))), (_e590 * mix(1.15f, 0.8f, _e589)), vec3(((_e624 * _e570) * 0.95f)));
phi_6174_ = ((mix(_e562, (_e562 * (1f - ((_e596 * _e594) * _e570))), vec3(step(0.001f, _e594))) * (1f - (((0.4f * _e588) * _e570) * _e606))) + (((_e587.xyz * _e611) * (0.5f + (0.9f * _e589))) * _e570));
continue;
} else {
break;
}
continuing {
let _e630 = phi_6175_;
let _e632 = phi_6174_;
phi_6153_ = _e630;
phi_6151_ = _e632;
phi_6150_ = (_e564 + 1i);
}
}
let _e634 = fiDay;
let _e637 = local_20;
let _e639 = local_21;
return mix(_e637, _e639, vec3(_e634));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec3<f32>;
var phi_6176_: vec3<f32>;
var phi_6177_: vec3<f32>;
let _e369 = given.uOwn[0i];
let _e372 = given.uOwn[1i];
let _e375 = given.uOwn[2i];
let _e378 = given.uOwn[3i];
let _e379 = vec4<f32>(_e369, _e372, _e375, _e378);
let _e382 = given.uOwn[4i];
let _e385 = given.uOwn[5i];
let _e388 = given.uOwn[6i];
let _e391 = given.uOwn[7i];
let _e392 = vec4<f32>(_e382, _e385, _e388, _e391);
fiWorld = clamp((2f * (dot(_e379, _e379) + dot(_e392, _e392))), 0f, 1f);
fiDay = max(_e369, 0f);
fiDusk = max(-(_e369), 0f);
let _e402 = given.uVar;
if (_e402 > 0.5f) {
let _e404 = fiWorld;
if (_e404 > 0f) {
let _e406 = (*p_9);
param_161 = _e406;
let _e407 = fiSheet_f((&param_161));
phi_6176_ = _e407;
} else {
let _e408 = (*p_9);
param_162 = _e408;
let _e409 = fiPrint_f((&param_162));
phi_6176_ = _e409;
}
let _e411 = phi_6176_;
phi_6177_ = _e411;
} else {
let _e412 = (*p_9);
param_163 = _e412;
let _e413 = fiFog_f((&param_163));
phi_6177_ = _e413;
}
let _e415 = phi_6177_;
let _e416 = (*p_9);
let _e417 = (*p_9);
param_164 = (_e415 * (1f - (0.35f * dot(_e416, _e417))));
let _e422 = screenOf_f((&param_164));
let _e426 = clamp(mix(vec3(dot(_e422, vec3<f32>(0.3f, 0.5f, 0.2f))), _e422, vec3<f32>(1.3f, 1.3f, 1.3f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return mix(_e426, ((_e426 * _e426) * (vec3<f32>(3f, 3f, 3f) - (_e426 * 2f))), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_165: f32;
var phi_6178_: f32;
let _e366 = given.uStand[0u];
param_165 = _e366;
let _e367 = rot_f((&param_165));
let _e368 = (*p_10);
(*p_10) = (_e367 * _e368);
let _e372 = given.uBend[0u];
if (_e372 > 1.5f) {
let _e374 = (6.2831855f / _e372);
let _e375 = (*p_10);
let _e376 = length(_e375);
if (_e376 > 0.00001f) {
let _e379 = (*p_10)[1u];
let _e381 = (*p_10)[0u];
phi_6178_ = atan2(_e379, _e381);
} else {
phi_6178_ = 0f;
}
let _e384 = phi_6178_;
let _e391 = abs(((_e384 - (floor((_e384 / _e374)) * _e374)) - (3.1415927f / _e372)));
(*p_10) = (vec2<f32>(cos(_e391), sin(_e391)) * _e376);
}
let _e398 = given.uBend[1u];
let _e400 = (*p_10);
let _e401 = (*p_10);
let _e406 = (*p_10);
(*p_10) = (_e406 * max(0.2f, (1f + ((0.55f * _e398) * dot(_e400, _e401)))));
let _e410 = given.uBend[2u];
let _e413 = (*p_10)[1u];
let _e416 = given.uTime;
let _e420 = (*p_10)[1u];
let _e428 = (*p_10)[0u];
let _e433 = (*p_10)[0u];
let _e442 = (*p_10);
(*p_10) = (_e442 + (vec2<f32>((sin(((_e413 * 9f) + (_e416 * 0.53f))) + (0.6f * sin(((_e420 * 21f) - (_e416 * 0.71f))))), (sin(((_e428 * 8f) - (_e416 * 0.47f))) + (0.6f * sin(((_e433 * 19f) + (_e416 * 0.67f)))))) * (0.02f * _e410)));
let _e444 = (*p_10);
let _e447 = given.uStand[3u];
let _e451 = given.uStand;
return ((_e444 / vec2(_e447)) + _e451.yz);
}
fn main_1() {
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: vec2<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec2<f32>;
var phi_5900_: vec2<f32>;
var phi_5901_: vec3<f32>;
let _e371 = gl_FragCoord_1[0u];
let _e374 = given.uRes[1u];
let _e376 = gl_FragCoord_1[1u];
let _e378 = gl_FragCoord_1;
let _e383 = vec4<f32>(_e371, (_e374 - _e376), _e378.z, _e378.w).xy;
let _e385 = given.uRes;
let _e389 = ((_e383 - (_e385 * 0.5f)) / vec2(_e374));
let _e391 = given.uSize;
let _e394 = (_e389 / vec2((0.5f + _e391)));
let _e396 = given.uWorld;
let _e397 = (_e396 > 0.5f);
phi_5900_ = _e394;
if _e397 {
param_166 = _e394;
let _e398 = worldStand_f((&param_166));
phi_5900_ = _e398;
}
let _e400 = phi_5900_;
param_167 = _e400;
let _e401 = render_f((&param_167));
let _e402 = max(_e401, vec3<f32>(0f, 0f, 0f));
phi_5901_ = _e402;
if _e397 {
param_168 = _e402;
param_169 = _e389;
let _e403 = worldColour_f((&param_168), (&param_169));
phi_5901_ = _e403;
}
let _e405 = phi_5901_;
param_170 = _e405;
let _e407 = given.uHue;
param_171 = _e407;
let _e408 = hueShift_f((&param_170), (&param_171));
param_172 = _e408;
let _e409 = grade_f((&param_172));
let _e411 = given.uTime;
param_173 = (_e383 + vec2((fract(_e411) * 91.7f)));
let _e416 = hash21_f((&param_173));
let _e421 = clamp((_e409 + vec3(((_e416 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e421.x, _e421.y, _e421.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
