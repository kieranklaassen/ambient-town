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
var<private> ecPool: f32;
var<private> ecOut: f32;
var<private> ecA: f32;
var<private> ecS: f32;
var<private> ecN: vec3<f32>;
var<private> ecM: vec3<f32>;
var<private> ecLane: f32;
var<private> ecId: f32;
var<private> ecWeb: f32;
var<private> ecWet: f32;
var<private> ecIn: f32;
var<private> ecH: f32;
var<private> ecFlat: f32;
var<private> ecLight: vec3<f32>;
var<private> ecHaze: vec3<f32>;
var<private> ecCool: vec3<f32>;
var<private> ecWarm: vec3<f32>;
var<private> ecNight: f32;
var<private> ecEve: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e410 = (*p);
(*p) = fract((_e410 * vec2<f32>(105.354f, 406.228f)));
let _e413 = (*p);
let _e414 = (*p);
let _e417 = (*p);
(*p) = (_e417 + vec2(dot(_e413, (_e414 + vec2<f32>(47.04f, 47.04f)))));
let _e421 = (*p)[0u];
let _e423 = (*p)[1u];
return fract((_e421 * _e423));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e410 = (*c);
let _e418 = (*c)[2u];
let _e422 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e410.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e422)) * _e418);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e412 = (*c_1);
let _e417 = (*c_1);
let _e423 = (*c_1)[2u];
let _e425 = (*c_1)[1u];
let _e428 = mix(vec4<f32>(_e412.z, _e412.y, -1f, 0.6666667f), vec4<f32>(_e417.y, _e417.z, 0f, -0.33333334f), vec4(step(_e423, _e425)));
q = _e428;
let _e431 = (*c_1)[0u];
let _e436 = (*c_1)[0u];
let _e441 = q[0u];
let _e442 = (*c_1)[0u];
r = mix(vec4<f32>(_e428.x, _e428.y, _e428.w, _e431), vec4<f32>(_e436, _e428.y, _e428.z, _e428.x), vec4(step(_e441, _e442)));
let _e447 = r[0u];
let _e449 = r[3u];
let _e451 = r[1u];
let _e453 = (_e447 - min(_e449, _e451));
let _e455 = r[2u];
let _e456 = r[3u];
let _e457 = r[1u];
let _e464 = r[0u];
let _e467 = r[0u];
return vec3<f32>(abs((_e455 + ((_e456 - _e457) / ((6f * _e453) + 0.000001f)))), (_e453 / (_e464 + 0.000001f)), _e467);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4532_: bool;
let _e414 = given.uCalm;
let _e415 = (_e414 <= 0f);
phi_4532_ = _e415;
if _e415 {
let _e417 = given.uPull;
phi_4532_ = (_e417 <= 0f);
}
let _e420 = phi_4532_;
if _e420 {
let _e421 = (*c_2);
return _e421;
}
let _e422 = (*c_2);
param = _e422;
let _e423 = gradeToHsv_f((&param));
h = _e423;
let _e425 = given.uArcMid;
let _e427 = given.uArcWide;
let _e429 = h[0u];
let _e437 = h[1u];
let _e440 = h[2u];
param_1 = vec3<f32>(fract((_e425 + (_e427 * sin((6.2831855f * (_e429 - 0.32f)))))), (_e437 * 0.9f), _e440);
let _e442 = gradeToRgb_f((&param_1));
let _e443 = (*c_2);
let _e445 = given.uPull;
(*c_2) = mix(_e443, _e442, vec3(_e445));
let _e448 = (*c_2);
let _e450 = (*c_2);
(*c_2) = mix(_e450, vec3(dot(_e448, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e414));
let _e454 = min(_e414, 0.5f);
let _e455 = (*c_2);
return ((_e455 * (1f - (0.2f * _e454))) + vec3((0.024f * _e454)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e411 = (*turn);
let _e412 = (_e411 * 6.2831855f);
let _e413 = cos(_e412);
let _e414 = (*c_3);
let _e416 = (*c_3);
let _e421 = (*c_3);
return (((_e414 * _e413) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e416) * sin(_e412))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e421)) * (1f - _e413)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e410 = (*c_4);
return dot(_e410, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4853_: f32;
var phi_4854_: vec3<f32>;
var phi_4855_: f32;
let _e414 = (*c_5);
let _e418 = given.uTouch[0u];
(*c_5) = (min(_e414, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e418)));
let _e422 = (*c_5);
let _e425 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e422, vec3((1f + (select(1.1f, 0.7f, (_e425 < 0f)) * _e425)))), vec3<f32>(0f, 0f, 0f));
let _e433 = (*c_5);
param_2 = _e433;
let _e434 = worldLight_f((&param_2));
let _e437 = given.uTouch[3u];
phi_4853_ = _e434;
if (_e437 > 0f) {
let _e439 = (*c_5);
(*c_5) = max((_e439 + vec3((_e437 * (1f - (2f * min(_e434, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e447 = (*c_5);
param_3 = _e447;
let _e448 = worldLight_f((&param_3));
phi_4853_ = _e448;
}
let _e450 = phi_4853_;
let _e452 = given.uToned;
if (_e452 > 0f) {
let _e454 = clamp(_e450, 0f, 1f);
if (_e454 < 0.5f) {
let _e458 = given.uTones[0i];
let _e461 = given.uTones[1i];
phi_4854_ = mix(_e458, _e461, vec3(smoothstep(0f, 0.5f, _e454)));
} else {
let _e467 = given.uTones[1i];
let _e470 = given.uTones[2i];
phi_4854_ = mix(_e467, _e470, vec3(smoothstep(0.5f, 1f, _e454)));
}
let _e475 = phi_4854_;
let _e476 = (*c_5);
(*c_5) = mix(_e476, _e475, vec3(_e452));
}
let _e479 = (*c_5);
param_4 = _e479;
let _e480 = worldLight_f((&param_4));
let _e482 = (*c_5);
let _e485 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e480), _e482, vec3((1f + (select(1.2f, 1f, (_e485 < 0f)) * _e485)))), vec3<f32>(0f, 0f, 0f));
let _e495 = given.uMist[3u];
if (_e495 > 0f) {
let _e498 = (*p_1)[1u];
let _e500 = clamp((0.5f + _e498), 0f, 1f);
let _e502 = given.uMistFrom;
if (_e502 < 0f) {
phi_4855_ = mix(1f, (1f - _e500), -(_e502));
} else {
phi_4855_ = mix(1f, _e500, _e502);
}
let _e509 = phi_4855_;
let _e510 = (*c_5);
let _e512 = given.uMist;
(*c_5) = mix(_e510, _e512.xyz, vec3(clamp((_e495 * mix(1f, (1.4f * _e509), abs(_e502))), 0f, 1f)));
}
let _e521 = (*c_5);
let _e523 = given.uEdge;
let _e524 = (*p_1);
return (_e521 * (1f - (_e523 * smoothstep(0.3f, 1.05f, length((_e524 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e410 = (*light);
(*light) = max(_e410, vec3<f32>(0f, 0f, 0f));
let _e412 = (*light);
let _e413 = (*light);
let _e417 = (*light);
(*light) = ((_e412 * (vec3<f32>(1f, 1f, 1f) + (_e413 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e417));
let _e420 = (*light);
return pow(_e420, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e415 = (*p_2);
let _e416 = floor(_e415);
let _e417 = (*p_2);
let _e418 = fract(_e417);
f = ((_e418 * _e418) * (vec2<f32>(3f, 3f) - (_e418 * 2f)));
param_5 = _e416;
let _e423 = hash21_f((&param_5));
param_6 = (_e416 + vec2<f32>(1f, 0f));
let _e425 = hash21_f((&param_6));
let _e427 = f[0u];
param_7 = (_e416 + vec2<f32>(0f, 1f));
let _e430 = hash21_f((&param_7));
param_8 = (_e416 + vec2<f32>(1f, 1f));
let _e432 = hash21_f((&param_8));
let _e433 = f[0u];
let _e436 = f[1u];
return mix(mix(_e423, _e425, _e427), mix(_e430, _e432, _e433), _e436);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e410 = (*n);
return fract((sin((_e410 * 127.1f)) * 43758.547f));
}
fn ecGrass_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_9: f32;
var phi_4723_: f32;
var phi_4722_: i32;
var phi_4726_: f32;
var phi_4724_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
let _e411 = (*q_1);
let _e412 = dot(_e411, vec2<f32>(0.42f, 0.91f));
let _e413 = (*q_1);
let _e414 = dot(_e413, vec2<f32>(0.91f, -0.42f));
phi_4723_ = 0f;
phi_4722_ = 0i;
loop {
let _e416 = phi_4723_;
let _e418 = phi_4722_;
local = _e416;
if (_e418 < 2i) {
let _e420 = f32(_e418);
let _e422 = (0.42f - (0.15f * _e420));
let _e423 = (4.6f - _e412);
let _e436 = given.uTime;
let _e446 = (((((_e414 + ((0.1f + (0.14f * _e420)) * _e423)) + (((0.06f * _e423) * (0.4f * _e423)) * (_e420 - 0.3f))) + ((0.03f * _e423) * sin((((_e436 * 0.21f) + (_e420 * 2f)) + (0.5f * _e414))))) / _e422) + 50f);
phi_4726_ = _e416;
phi_4724_ = -1i;
loop {
let _e448 = phi_4726_;
let _e450 = phi_4724_;
local_1 = _e448;
if (_e450 <= 1i) {
let _e454 = (floor(_e446) + f32(_e450));
param_9 = (_e454 + (91f * _e420));
let _e457 = hash11_f((&param_9));
let _e467 = (_e423 / (2.6f + ((2.6f * fract((_e457 * 57.3f))) * (0.6f + (0.4f * sin((_e454 * 0.7f)))))));
let _e470 = (_e457 - 0.5f);
let _e480 = (0.03f + (0.015f * _e423));
let _e483 = ((0.17f * (1f - _e467)) + 0.04f);
local_2 = max(_e448, ((1f - smoothstep((_e483 - _e480), (_e483 + _e480), (abs(((((_e446 - _e454) - 0.5f) - (0.6f * _e470)) - (((_e470 * 1.6f) * _e467) * _e467))) * _e422))) * (1f - smoothstep(0.75f, 1.1f, _e467))));
continue;
} else {
break;
}
continuing {
let _e504 = local_2;
phi_4726_ = _e504;
phi_4724_ = (_e450 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e500 = local_1;
phi_4723_ = _e500;
phi_4722_ = (_e418 + 1i);
}
}
let _e496 = local;
return max(_e496, smoothstep(1.6f, 4f, _e412));
}
fn ecSin_f(x: ptr<function, f32>) -> f32 {
let _e410 = (*x);
let _e414 = ((2f * fract((_e410 * 0.15915494f))) - 1f);
return ((-4f * _e414) * (1f - abs(_e414)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_282_: bool;
var phi_289_: bool;
var phi_296_: bool;
let _e411 = (*uv)[0u];
let _e412 = (_e411 < 0f);
phi_282_ = _e412;
if !(_e412) {
let _e414 = (*uv)[0u];
phi_282_ = (_e414 > 1f);
}
let _e417 = phi_282_;
phi_289_ = _e417;
if !(_e417) {
let _e420 = (*uv)[1u];
phi_289_ = (_e420 < 0f);
}
let _e423 = phi_289_;
phi_296_ = _e423;
if !(_e423) {
let _e426 = (*uv)[1u];
phi_296_ = (_e426 > 1f);
}
let _e429 = phi_296_;
if _e429 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e430 = (*uv);
let _e431 = textureSample(uMapT, uMapS, _e430);
return _e431;
}
fn ecSky_f(d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e410 = (*d);
let _e412 = ecLight[0u];
let _e414 = ecLight[1u];
let _e417 = ecLight[2u];
let _e421 = max(dot(_e410, normalize(vec3<f32>(_e412, (_e414 * 0.35f), _e417))), 0f);
let _e422 = ecHaze;
let _e423 = ecCool;
let _e426 = (*d)[1u];
let _e430 = ecWarm;
let _e440 = (*d)[1u];
let _e443 = (*d)[0u];
let _e445 = (*d)[0u];
let _e448 = (*d)[0u];
let _e450 = (((_e440 - 0.36f) + ((0.3f * _e443) * _e445)) - (0.12f * _e448));
let _e451 = (*d)[1u];
let _e453 = (*d)[0u];
let _e455 = (*d)[0u];
let _e457 = ((_e451 - 0.19f) + ((0.12f * _e453) * _e455));
let _e458 = ecCool;
return ((mix(_e422, (_e423 * 0.45f), vec3(smoothstep(0f, 0.6f, _e426))) + (_e430 * (((((0.32f * _e421) * _e421) * _e421) * _e421) + (0.4f * pow(_e421, 30f))))) + (_e458 * ((0.28f * exp(((-(_e450) * _e450) * 160f))) + (0.14f * exp(((-(_e457) * _e457) * 900f))))));
}
fn ecWater_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, q_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var mid: vec2<f32>;
var rf: vec3<f32>;
var param_10: vec2<f32>;
var param_11: vec3<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var phi_4720_: vec3<f32>;
var phi_4721_: vec3<f32>;
let _e423 = (*ro);
let _e424 = _e423.xz;
let _e427 = normalize((vec2<f32>(0.00001f, 0.00001f) - _e424));
mid = _e427;
let _e428 = (*q_2);
let _e430 = ecPool;
let _e432 = (_e428.xz / vec2(_e430));
let _e433 = dot(_e432, _e427);
let _e435 = mid[1u];
let _e437 = mid[0u];
let _e440 = dot(_e432, vec2<f32>(_e435, -(_e437)));
let _e442 = given.uHits;
let _e443 = (1f - _e442);
let _e444 = (_e442 * _e443);
let _e450 = (length(vec2<f32>((_e440 + 0.22f), _e433)) - (1.3f * _e443));
let _e455 = (exp(((-(_e450) * _e450) * 260f)) * _e442);
let _e457 = given.uLow;
let _e464 = given.uTime;
let _e489 = (((((0.004f + (0.008f * _e457)) * (1.2f - _e433)) * sin((((_e433 * 31f) - (_e464 * 0.9f)) + (3f * sin(((_e440 * 4f) + (_e464 * 0.21f))))))) * 0.3f) + ((_e444 * 0.12f) * (sin((((_e433 * 27f) + (_e440 * 9f)) + (18f * _e442))) + sin(((_e433 * 61f) - (_e440 * 17f))))));
let _e491 = (*rd)[0u];
let _e495 = (*rd)[1u];
let _e500 = (*rd)[2u];
let _e502 = normalize(vec3<f32>((_e491 + (_e489 * 0.6f)), (-(_e495) + (0.03f * _e455)), _e500));
rf = _e502;
let _e504 = rf[1u];
let _e511 = rf[0u];
let _e513 = rf[2u];
let _e518 = rf[1u];
param_10 = vec2<f32>(((atan2(_e511, (_e513 + 0.0001f)) * 34f) + 20f), (_e518 * 5f));
let _e521 = noise_f((&param_10));
let _e522 = rf[1u];
let _e524 = rf[0u];
param_11 = _e502;
let _e531 = ecSky_f((&param_11));
let _e532 = ecHaze;
let _e541 = given.uDrone;
let _e549 = given.uKind[0i];
let _e552 = dot(_e432, _e432);
let _e557 = (((mix(_e531, (_e532 * (0.22f + ((0.4f * _e521) * _e521))), vec3((1f - smoothstep(-0.04f, 0.05f, ((_e522 - 0.27f) - (0.06f * sin((_e524 * 7f)))))))) * (0.015f + (0.36f * pow((1f - clamp(_e504, 0f, 1f)), 5f)))) * (0.8f - (0.5f * _e541))) + (((_e549 * (0.006f + (0.15f * _e541))) * _e549) * exp((_e552 * -1.6f))));
let _e560 = given.uOwn[6i];
phi_4720_ = _e557;
if (_e560 < 0f) {
let _e562 = (*q_2);
let _e564 = (_e562.xz * 1.3f);
param_12 = ((_e564 * 1.7f) + vec2<f32>(4f, 4f));
let _e567 = noise_f((&param_12));
param_13 = ((_e564 * 4.3f) + vec2<f32>(9f, 9f));
let _e570 = noise_f((&param_13));
param_14 = ((_e564 * 0.9f) + vec2<f32>(21f, 21f));
let _e582 = noise_f((&param_14));
let _e590 = (*q_2);
let _e591 = (*ro);
let _e597 = given.uRes[1u];
param_15 = (_e564 * vec2<f32>(9f, 3f));
let _e601 = noise_f((&param_15));
let _e619 = ecWarm;
let _e621 = ecCool;
phi_4720_ = mix(_e557, (_e557 + (mix(mix(vec3<f32>(0.16f, 0.34f, 0.44f), vec3<f32>(0.62f, 0.72f, 0.78f), vec3(smoothstep(0.25f, 0.75f, ((0.6f * _e567) + (0.4f * _e601))))), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(((0.75f * (1f - smoothstep(0f, (0.025f + ((0.8f * length((_e590 - _e591))) / _e597)), min(abs(((_e567 + (0.22f * _e570)) - 0.6f)), min((abs(((_e570 + (0.3f * _e567)) - 0.72f)) * 0.6f), abs(((_e582 - 0.5f) + (0.1f * (_e570 - 0.5f))))))))) + (0.7f * smoothstep(0.75f, 1f, (length(_e432) + (0.15f * _e570))))))) * ((_e619 * 0.55f) + (_e621 * 1.1f)))), vec3(max(-(_e560), 0f)));
}
let _e631 = phi_4720_;
phi_4721_ = _e631;
if (_e560 > 0f) {
let _e633 = (*q_2);
let _e638 = (*q_2)[2u];
let _e643 = (*q_2)[0u];
let _e648 = ((_e633.xz * 1.5f) + (vec2<f32>(sin(((_e464 * 0.05f) + _e638)), cos(((_e464 * 0.043f) + _e643))) * 0.35f));
param_16 = (_e648 * 1.4f);
let _e650 = noise_f((&param_16));
param_17 = ((_e648 * 3.1f) + vec2<f32>(7f, 7f));
let _e653 = noise_f((&param_17));
param_18 = (_e648 * 8f);
let _e655 = noise_f((&param_18));
let _e659 = (0.06f * _e655);
let _e677 = length(_e432);
let _e682 = ((exp((-(min(abs((((_e650 + (0.3f * _e653)) - 0.65f) + _e659)), (abs((((_e653 + (0.3f * _e650)) - 0.66f) + _e659)) * 0.7f))) * (26f - (10f * _e457)))) + (0.28f * smoothstep(0.35f, 0.8f, _e650))) + (0.6f * smoothstep(0.8f, 1.05f, (_e677 + (0.1f * _e655)))));
let _e687 = given.uLevel;
phi_4721_ = mix(_e631, (((vec3<f32>(0.03f, 0.02f, 0.018f) * (0.5f + _e655)) + ((vec3<f32>(2.6f, 0.62f, 0.1f) * _e682) * ((0.65f + (0.35f * _e687)) + ((0.6f * _e442) * exp((_e677 * -1.5f)))))) + ((((vec3<f32>(1.2f, 0.9f, 0.4f) * _e682) * _e682) * _e682) * 0.9f)), vec3(max(_e560, 0f)));
}
let _e707 = phi_4721_;
let _e712 = (((_e440 + 0.24f) / (1f + (0.16f * _e433))) + _e489);
let _e757 = ecWarm;
let _e762 = given.uLevel;
let _e770 = ecWarm;
return ((_e707 + (((_e757 * (((((1f - smoothstep(0.085f, 0.125f, abs(_e712))) * (1f - smoothstep(0.48f, 0.6f, (_e433 + ((9f * _e712) * _e712))))) * smoothstep(-0.85f, -0.2f, ((_e433 + (0.22f * (0.5f + (0.5f * sin((((_e433 * 60f) + (4f * sin((_e440 * 7f)))) - (_e464 * 0.7f))))))) - 0.2f))) + (((0.07f + (0.4f * _e442)) * exp(((-(_e712) * _e712) * (14f - (8f * _e442))))) * smoothstep(-1f, 0.4f, _e433))) * ((1f - (0.75f * max(_e560, 0f))) - (0.5f * max(-(_e560), 0f))))) * ((0.55f + (0.35f * _e442)) + (0.15f * _e762))) * (0.65f + (0.35f * _e433)))) + ((_e770 * _e455) * 0.12f));
}
fn ecBand_f(a: ptr<function, f32>) -> f32 {
let _e410 = (*a);
let _e412 = (fract(_e410) * 16f);
let _e414 = i32(min(_e412, 15f));
let _e415 = fract(_e412);
let _e422 = given.uBands[_e414];
let _e423 = (_e414 + 1i);
let _e433 = given.uBands[(_e423 - (i32(floor((f32(_e423) / f32(16i)))) * 16i))];
return mix(_e422, _e433, ((_e415 * _e415) * (3f - (2f * _e415))));
}
fn ecHash_f(n_1: ptr<function, f32>) -> f32 {
let _e410 = (*n_1);
(*n_1) = fract((_e410 * 0.1031f));
let _e413 = (*n_1);
let _e415 = (*n_1);
(*n_1) = (_e415 * (_e413 + 33.33f));
let _e417 = (*n_1);
let _e419 = (*n_1);
return fract(((2f * _e417) * _e419));
}
fn ecPetals_f(a_1: ptr<function, f32>, y: ptr<function, f32>, id: ptr<function, f32>, rib: ptr<function, f32>) -> f32 {
var param_19: f32;
var phi_4704_: i32;
var phi_808_: bool;
var phi_4705_: f32;
(*id) = 0.3f;
(*rib) = 0f;
phi_4704_ = 2i;
loop {
let _e415 = phi_4704_;
phi_4705_ = 0.06f;
if (_e415 >= 0i) {
let _e417 = (*y);
let _e420 = (floor(_e417) - f32(_e415));
let _e421 = (*a_1);
let _e428 = ((_e421 * 34f) + (0.5f * (_e420 - (floor((_e420 / 2f)) * 2f))));
let _e429 = floor(_e428);
param_19 = (((_e429 - (floor((_e429 / 34f)) * 34f)) + (41f * _e420)) + 5.1f);
let _e437 = ecHash_f((&param_19));
let _e438 = (*y);
let _e442 = ((_e438 - _e420) / (1.7f + (0.9f * _e437)));
let _e447 = (((_e428 - _e429) - 0.5f) - (0.22f * (_e437 - 0.5f)));
let _e448 = (_e447 * 2f);
let _e457 = ((1.12f * sqrt(max((1f - (_e442 * _e442)), 0f))) * (0.8f + (0.2f * smoothstep(0f, 0.35f, _e442))));
let _e458 = (_e442 > 1f);
phi_808_ = _e458;
if !(_e458) {
phi_808_ = (abs(_e448) > _e457);
}
let _e463 = phi_808_;
if _e463 {
continue;
}
let _e466 = (abs(_e448) / max(_e457, 0.001f));
let _e470 = (_e466 * _e466);
let _e482 = (_e466 * _e470);
(*id) = _e437;
(*rib) = _e466;
phi_4705_ = mix((((0.18f + ((0.7f * _e442) * _e442)) + (0.42f * (1f - _e470))) - ((0.22f * exp((((_e447 * -2f) * _e448) * 60f))) * (1f - _e442))), 0.06f, (_e482 * _e482));
break;
} else {
break;
}
continuing {
phi_4704_ = (_e415 - 1i);
}
}
let _e487 = phi_4705_;
return _e487;
}
fn ecRope_f(u: ptr<function, f32>, s: ptr<function, f32>, per: ptr<function, f32>, foot: ptr<function, f32>, id_1: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
let _e416 = (*u);
let _e417 = floor(_e416);
let _e418 = (*u);
let _e421 = ((2f * (_e418 - _e417)) - 1f);
let _e422 = (*per);
param_20 = ((_e417 - (floor((_e417 / _e422)) * _e422)) + 3.7f);
let _e428 = ecHash_f((&param_20));
(*id_1) = _e428;
let _e429 = (*s);
param_21 = ((_e429 * (5f + (7f * _e428))) + (_e428 * 50f));
let _e435 = ecSin_f((&param_21));
let _e438 = (1f - (_e421 * _e421));
let _e442 = (*foot);
return ((mix(0.6f, (_e438 * (1.6f - (0.6f * _e438))), _e442) * (0.45f + (0.55f * fract((_e428 * 9.7f))))) * smoothstep(-0.75f, 0.1f, _e435));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_22: vec2<f32>;
var param_23: vec2<f32>;
let _e412 = (*p_3);
param_22 = _e412;
let _e413 = hash21_f((&param_22));
let _e414 = (*p_3);
param_23 = ((_e414 + vec2(_e413)) + vec2<f32>(17.3f, 17.3f));
let _e418 = hash21_f((&param_23));
return vec2<f32>(_e413, _e418);
}
fn ecRand_f(x_1: ptr<function, f32>, y_1: ptr<function, f32>) -> vec3<f32> {
var param_24: vec2<f32>;
let _e412 = (*x_1);
let _e413 = (*y_1);
param_24 = vec2<f32>(_e412, _e413);
let _e415 = hash21_f((&param_24));
return fract((vec3<f32>(1f, 57.31f, 131.7f) * _e415));
}
fn ecNoise_f(p_4: ptr<function, vec2<f32>>, per_1: ptr<function, f32>) -> vec3<f32> {
var i: vec2<f32>;
var f_1: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e421 = (*p_4);
let _e422 = floor(_e421);
i = _e422;
let _e423 = (*p_4);
let _e424 = (_e423 - _e422);
f_1 = ((_e424 * _e424) * (vec2<f32>(3f, 3f) - (_e424 * 2f)));
let _e430 = i[0u];
let _e431 = (*per_1);
let _e435 = (_e430 - (floor((_e430 / _e431)) * _e431));
let _e436 = i[0u];
let _e437 = (_e436 + 1f);
let _e438 = (*per_1);
let _e442 = (_e437 - (floor((_e437 / _e438)) * _e438));
param_25 = _e435;
let _e444 = i[1u];
param_26 = _e444;
let _e445 = ecRand_f((&param_25), (&param_26));
param_27 = _e442;
let _e446 = i[1u];
param_28 = _e446;
let _e447 = ecRand_f((&param_27), (&param_28));
let _e449 = f_1[0u];
let _e452 = i[1u];
param_29 = _e435;
param_30 = (_e452 + 1f);
let _e454 = ecRand_f((&param_29), (&param_30));
let _e455 = i[1u];
param_31 = _e442;
param_32 = (_e455 + 1f);
let _e457 = ecRand_f((&param_31), (&param_32));
let _e458 = f_1[0u];
let _e462 = f_1[1u];
return mix(mix(_e445, _e447, vec3(_e449)), mix(_e454, _e457, vec3(_e458)), vec3(_e462));
}
fn ecBase_f(r_1: ptr<function, f32>, q_3: ptr<function, vec2<f32>>) -> f32 {
var param_33: f32;
var param_34: f32;
let _e413 = (*r_1);
let _e414 = ecPool;
let _e416 = ecOut;
let _e417 = ecPool;
let _e419 = ((_e413 - _e414) / (_e416 - _e417));
let _e420 = max(_e419, 0f);
let _e422 = (*q_3)[0u];
param_33 = ((_e422 * 0.9f) + 1f);
let _e425 = ecSin_f((&param_33));
let _e428 = (*q_3)[0u];
let _e431 = (*q_3)[1u];
param_34 = ((_e428 * 2.3f) - (_e431 * 0.7f));
let _e434 = ecSin_f((&param_34));
let _e438 = ((_e419 - 0.24f) * 9f);
let _e440 = (1f + (_e438 * _e438));
let _e453 = max((_e419 - 1f), 0f);
return (((((min(_e419, 0.06f) * 1.1f) + (0.2f * _e420)) + (0.15f / (_e440 * _e440))) + (((((1.25f + (0.16f * _e425)) + (0.1f * _e434)) * _e420) * _e420) * 0.95f)) - ((5f * _e453) * _e453));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e410 = (*a_2);
let _e411 = cos(_e410);
let _e412 = (*a_2);
let _e413 = sin(_e412);
return mat2x2<f32>(vec2<f32>(_e411, -(_e413)), vec2<f32>(_e413, _e411));
}
fn ecRad_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_35: f32;
let _e411 = (*q_4);
let _e413 = (length(_e411) + 0.0001f);
let _e415 = (*q_4)[0u];
let _e416 = (_e415 / _e413);
let _e419 = given.uOwn[5i];
if (_e419 == 0f) {
return _e413;
}
let _e422 = (1f - smoothstep(0.7f, 3.4f, _e413));
param_35 = 0.5f;
let _e423 = rot_f((&param_35));
let _e424 = (*q_4);
let _e427 = max(-(_e419), 0f);
return (mix(_e413, (length(((_e423 * _e424) * vec2<f32>((1f - (0.45f * _e427)), (1f + (0.9f * _e427))))) + 0.0001f), _e422) * (1f + ((((0.22f * max(_e419, 0f)) * _e422) * _e416) * ((((((16f * _e416) * _e416) * _e416) * _e416) - ((20f * _e416) * _e416)) + 5f))));
}
fn ecLand_f(q_5: ptr<function, vec2<f32>>, foot_1: ptr<function, f32>) -> f32 {
var param_36: vec2<f32>;
var param_37: f32;
var param_38: vec2<f32>;
var n_2: vec3<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var m1_: vec3<f32>;
var m2_: vec3<f32>;
var m: vec3<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var c_6: vec2<f32>;
var hh: vec2<f32>;
var param_47: vec2<f32>;
var e: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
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
var phi_4709_: f32;
var phi_4719_: f32;
var phi_4715_: f32;
var phi_4718_: f32;
var phi_4716_: f32;
var phi_4714_: f32;
let _e454 = (*q_5);
param_36 = _e454;
let _e455 = ecRad_f((&param_36));
let _e456 = ecPool;
let _e458 = ecOut;
let _e459 = ecPool;
let _e461 = ((_e455 - _e456) / (_e458 - _e459));
let _e464 = given.uOwn[3i];
let _e466 = (*q_5)[1u];
let _e468 = (*q_5)[0u];
let _e472 = ((atan2(_e466, (_e468 + 0.00001f)) * 0.15915494f) + 0.5f);
param_37 = _e455;
let _e473 = (*q_5);
param_38 = _e473;
let _e474 = ecBase_f((&param_37), (&param_38));
let _e475 = (6.2831855f * _e455);
ecA = _e472;
ecS = _e461;
let _e477 = (_e461 * 3.6f);
param_39 = vec2<f32>((_e472 * 14f), _e477);
param_40 = 14f;
let _e479 = ecNoise_f((&param_39), (&param_40));
n_2 = _e479;
let _e482 = n_2[1u];
m1_ = ((vec3<f32>(0f, 2.1f, 4.2f) + ((vec3((41f * _e472)) + (vec3<f32>(2f, 1f, 3f) * _e482)) * 6.2831855f)) + vec3((13f * _e461)));
let _e493 = n_2[2u];
m2_ = ((vec3<f32>(1f, 5f, 3f) + ((vec3((23f * _e472)) - (vec3<f32>(1f, 3f, 2f) * _e493)) * 6.2831855f)) - vec3((19f * _e461)));
let _e503 = m1_[0u];
param_41 = _e503;
let _e504 = ecSin_f((&param_41));
let _e506 = m2_[0u];
param_42 = _e506;
let _e507 = ecSin_f((&param_42));
let _e510 = m1_[1u];
param_43 = _e510;
let _e511 = ecSin_f((&param_43));
let _e513 = m2_[1u];
param_44 = _e513;
let _e514 = ecSin_f((&param_44));
let _e517 = m1_[2u];
param_45 = _e517;
let _e518 = ecSin_f((&param_45));
let _e520 = m2_[2u];
param_46 = _e520;
let _e521 = ecSin_f((&param_46));
let _e525 = (vec3<f32>(0.5f, 0.5f, 0.5f) + (vec3<f32>((_e504 + _e507), (_e511 + _e514), (_e518 + _e521)) * 0.28f));
m = _e525;
ecN = _e479;
ecM = _e525;
let _e527 = n_2[1u];
c_6 = vec2<f32>((_e472 * 26f), (_e477 + (_e527 * 0.8f)));
let _e532 = c_6[1u];
let _e533 = floor(_e532);
let _e540 = c_6[0u];
c_6[0u] = (_e540 + (0.5f * (_e533 - (floor((_e533 / 2f)) * 2f))));
let _e542 = c_6[0u];
let _e543 = floor(_e542);
param_47 = (vec2<f32>((_e543 - (floor((_e543 / 26f)) * 26f)), _e533) + vec2<f32>(2.3f, 2.3f));
let _e550 = hash22_f((&param_47));
hh = _e550;
let _e551 = c_6;
let _e557 = (((fract(_e551) - vec2<f32>(0.5f, 0.5f)) - ((_e550 - vec2<f32>(0.5f, 0.5f)) * 0.14f)) * vec2<f32>(2.5f, 2.3809524f));
e = _e557;
let _e560 = max((1f - dot(_e557, _e557)), 0f);
let _e561 = (0.5f * _e464);
let _e565 = hh[1u];
let _e570 = (_e560 * ((_e560 * smoothstep((0.5f - _e561), (0.85f - _e561), _e565)) * smoothstep(0.22f, 0.34f, _e461)));
let _e575 = e[0u];
let _e576 = ((0.75f * min((_e570 * 1.3f), 1f)) * _e575);
let _e579 = (_e472 - (_e576 * 0.015384616f));
let _e581 = n_2[2u];
param_48 = ((_e461 * 8f) + (6f * _e581));
let _e584 = ecSin_f((&param_48));
let _e586 = (*foot_1);
let _e588 = (_e475 / max(_e586, 0.0001f));
let _e590 = n_2[0u];
ecLane = (_e579 + (((2.2f * (_e590 - 0.5f)) + (_e584 * 0.95f)) * 0.013157895f));
let _e597 = ecLane;
param_49 = (76f * _e597);
param_50 = _e461;
param_51 = 76f;
param_52 = smoothstep(2f, 6f, (_e588 * 0.013157895f));
let _e601 = ecRope_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
let _e602 = param_53;
let _e604 = n_2[1u];
param_54 = (((58f * _e579) - (1.9f * (_e604 - 0.5f))) - (_e584 * 1.045f));
param_55 = (_e461 + 0.37f);
param_56 = 58f;
param_57 = smoothstep(2f, 6f, (_e588 * 0.01724138f));
let _e613 = ecRope_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
let _e614 = param_58;
let _e617 = n_2[2u];
let _e622 = m[0u];
param_59 = (((230f * _e579) + (5f * (_e617 - 0.5f))) + (1.3f * _e622));
param_60 = _e461;
param_61 = 230f;
param_62 = smoothstep(2.5f, 7f, (_e588 * 0.004347826f));
let _e627 = ecRope_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
let _e630 = max(-(_e464), 0f);
let _e633 = ((_e613 * 1.12f) * (1f - (0.45f * _e630)));
let _e636 = (_e627 * (1f - (0.9f * _e630)));
let _e638 = (0.12f + (0.6f * _e630));
let _e642 = (0.5f * clamp(((_e601 - _e633) / _e638), -1f, 1f));
let _e643 = (0.5f + _e642);
let _e648 = (mix(_e633, _e601, _e643) + ((_e638 * _e643) * (0.5f - _e642)));
ecId = mix(_e614, _e602, _e643);
ecWeb = _e636;
ecWet = 0f;
let _e652 = given.uOwn[7i];
if (_e652 < 0f) {
let _e655 = n_2[0u];
let _e658 = n_2[2u];
let _e660 = (((_e461 * 15f) + (1.7f * _e655)) + (1.3f * _e658));
let _e661 = floor(_e660);
let _e662 = (_e660 - _e661);
if (_e662 < 0.72f) {
phi_4709_ = (1f - (_e662 * 1.3888888f));
} else {
phi_4709_ = smoothstep(0.72f, 1f, _e662);
}
let _e668 = phi_4709_;
let _e669 = ecOut;
let _e670 = ecPool;
let _e673 = (*foot_1);
let _e676 = smoothstep(2f, 7f, (((_e669 - _e670) * 0.06666667f) / max(_e673, 0.0001f)));
let _e678 = (_e579 * 46f);
let _e679 = (_e661 + 2f);
param_64 = _e679;
let _e680 = ecHash_f((&param_64));
let _e682 = n_2[1u];
let _e688 = (abs((fract(((_e678 + _e680) + (0.3f * _e682))) - 0.5f)) * _e475);
let _e690 = (1f - _e662);
let _e691 = min(_e662, _e690);
let _e703 = (1f - smoothstep(0.66f, 0.74f, _e662));
let _e706 = (max(exp(((-(_e691) * _e691) * 90f)), ((exp((((_e688 * -0.02173913f) * (_e688 * 0.02173913f)) * 1500f)) * smoothstep(0f, 0.08f, _e662)) * _e703)) * _e676);
let _e717 = max(-(_e652), 0f);
let _e719 = ecId;
param_65 = _e679;
let _e720 = ecHash_f((&param_65));
let _e722 = n_2[1u];
param_66 = (_e661 + (floor(((_e678 + _e720) + (0.3f * _e722))) * 7f));
let _e728 = ecHash_f((&param_66));
ecId = mix(_e719, _e728, _e717);
let _e735 = ecId;
ecWet = ((((_e717 * smoothstep(0.1f, 0.16f, _e662)) * _e703) * (1f - _e706)) * smoothstep(0.25f, 0.4f, _e735));
let _e739 = ecWet;
ecWet = mix((0.45f * _e717), _e739, _e676);
phi_4718_ = (_e570 * (1f - _e717));
phi_4716_ = (_e636 * (1f - ((0.85f * _e717) * smoothstep(0.24f, 0.34f, _e461))));
phi_4714_ = mix(_e648, (((1.15f * mix(0.55f, _e668, _e676)) + (0.15f * _e706)) + (((0.08f * _e636) * smoothstep(0.74f, 0.84f, _e662)) * smoothstep(0f, 0.12f, _e690))), _e717);
} else {
phi_4719_ = _e570;
phi_4715_ = _e648;
if (_e652 > 0f) {
let _e749 = n_2[0u];
let _e754 = n_2[1u];
param_67 = (_e579 + (0.012f * (_e749 - 0.5f)));
param_68 = ((_e461 * 7f) + (0.9f * (_e754 - 0.5f)));
let _e758 = ecPetals_f((&param_67), (&param_68), (&param_69), (&param_70));
let _e759 = param_69;
let _e760 = param_70;
let _e766 = max(_e652, 0f);
let _e768 = ecId;
ecId = mix(_e768, _e759, _e766);
ecWeb = mix(_e636, _e760, _e766);
phi_4719_ = (_e570 * (1f - _e766));
phi_4715_ = mix(_e648, ((1.35f * _e758) + ((0.05f * _e636) * (1f - _e760))), _e766);
}
let _e774 = phi_4719_;
let _e776 = phi_4715_;
phi_4718_ = _e774;
phi_4716_ = _e636;
phi_4714_ = _e776;
}
let _e778 = phi_4718_;
let _e780 = phi_4716_;
let _e782 = phi_4714_;
let _e784 = m[1u];
let _e788 = n_2[0u];
let _e791 = ((_e461 + (0.07f * (_e784 - 0.5f))) + (0.06f * (_e788 - 0.5f)));
ecIn = (1f - smoothstep(0.2f, 0.26f, _e791));
let _e797 = ecIn;
let _e803 = ecIn;
let _e805 = ecWet;
ecWet = (_e805 * (1f - _e803));
let _e819 = (((max(mix(_e782, ((0.3f * _e782) + (0.5f * _e780)), (_e797 * (1f - (0.8f * max(_e652, 0f))))), (0.45f * _e780)) * (1f - (0.9f * _e778))) - ((0.55f + (1.3f * max(_e464, 0f))) * _e778)) + ((0.1f + (0.3f * _e778)) * _e780));
ecH = _e819;
let _e821 = ((_e791 - 0.245f) * 13f);
let _e823 = (1f + (_e821 * _e821));
let _e824 = ecFlat;
let _e831 = ecIn;
let _e839 = ecA;
param_71 = _e839;
let _e840 = ecBand_f((&param_71));
let _e849 = m[0u];
return ((_e474 + (((((((_e824 * (0.052f + (0.018f * _e630))) * _e455) * smoothstep(-0.02f, 0.06f, _e461)) * (1f - (0.62f * _e831))) * (1f - (0.65f * smoothstep(0.75f, 1f, _e461)))) * (1f + (0.8f * _e840))) * (_e819 - 0.5f))) + ((0.08f / (_e823 * _e823)) * (0.4f + _e849)));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var q_6: vec3<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: vec2<f32>;
var q2_: vec3<f32>;
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var n_3: vec3<f32>;
var pc: vec4<f32>;
var param_97: vec2<f32>;
var fi: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var rf_1: vec3<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec3<f32>;
var phi_4728_: f32;
var phi_4727_: vec3<f32>;
var phi_4729_: f32;
var phi_4731_: f32;
var phi_4730_: i32;
var phi_4742_: f32;
var phi_4739_: f32;
var phi_4741_: f32;
var phi_4738_: f32;
var phi_4734_: f32;
var phi_4732_: bool;
var phi_4735_: bool;
var phi_4748_: f32;
var phi_4747_: i32;
var phi_4753_: f32;
var phi_4752_: f32;
var phi_4751_: f32;
var phi_4749_: f32;
var phi_4846_: f32;
var phi_4756_: f32;
var phi_4755_: i32;
var phi_4851_: f32;
var phi_4848_: f32;
var phi_4754_: f32;
var phi_4758_: f32;
var phi_4757_: f32;
var phi_4768_: f32;
var phi_4760_: f32;
var phi_4759_: bool;
var phi_4781_: vec3<f32>;
var phi_4782_: vec3<f32>;
var phi_4785_: vec3<f32>;
var phi_4783_: f32;
var phi_4786_: f32;
var phi_4787_: f32;
var phi_4788_: f32;
var phi_4807_: vec3<f32>;
var phi_4808_: vec3<f32>;
var phi_4810_: vec3<f32>;
var phi_4812_: vec3<f32>;
var phi_4829_: vec3<f32>;
var phi_4828_: vec3<f32>;
var phi_4827_: vec3<f32>;
var phi_4824_: f32;
var phi_4844_: f32;
var phi_4845_: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
let _e454 = given.uOwn[4i];
let _e456 = max(-(_e454), 0f);
let _e457 = max(_e454, 0f);
let _e459 = given.uVar;
let _e460 = (_e459 > 0.5f);
let _e463 = given.uOwn[1i];
ecNight = max(-(_e463), 0f);
ecEve = max(_e463, 0f);
let _e468 = given.uHigh;
let _e472 = given.uMid;
let _e477 = given.uOwn[2i];
let _e484 = given.uTime;
ecPool = ((((1.42f - (0.065f * _e468)) - (0.05f * _e472)) * exp2((_e477 * select(1.2f, 0.5f, (_e477 > 0f))))) + (0.02f * sin((_e484 * 0.23f))));
let _e489 = !(_e460);
if _e489 {
ro_1 = (vec3<f32>(-2.15f, 1.62f, -3.05f) + ((vec3<f32>(0.2f, -0.55f, 0.6f) * _e456) + (vec3<f32>(-0.3f, 1.9f, 0f) * _e457)));
ecLight = vec3<f32>(0.8514914f, 0.36063164f, 0.38066676f);
phi_4728_ = 1.2f;
phi_4727_ = (vec3<f32>(-1.4f, 0.74f, 0.2f) + ((vec3<f32>(0f, 0.1f, 0f) * _e456) + (vec3<f32>(0.25f, -0.75f, 0f) * _e457)));
} else {
let _e498 = ecPool;
ecPool = (_e498 * 1.15f);
ro_1 = (vec3<f32>(3.95f, 5f, -4.4f) + ((vec3<f32>(0f, -1.5f, 0.5f) * _e456) + (vec3<f32>(0f, 1.6f, 1f) * _e457)));
ecLight = vec3<f32>(0.3807498f, 0.43514264f, 0.81589246f);
phi_4728_ = 1.35f;
phi_4727_ = (vec3<f32>(3.35f, 0f, -1.5f) + (vec3<f32>(0f, 0.35f, 0f) * _e456));
}
let _e507 = phi_4728_;
let _e509 = phi_4727_;
let _e510 = ecLight;
let _e511 = ecEve;
ecLight = normalize((_e510 - vec3<f32>(0f, (0.14f * _e511), 0f)));
ecOut = select(4.7f, 6.4f, _e460);
let _e517 = ecNight;
let _e520 = ecEve;
ecWarm = mix(mix(vec3<f32>(1.75f, 1.22f, 0.7f), vec3<f32>(0.26f, 0.36f, 0.55f), vec3(_e517)), vec3<f32>(2.1f, 0.62f, 0.22f), vec3(_e520));
let _e523 = ecNight;
let _e526 = ecEve;
ecCool = mix(mix(vec3<f32>(0.27f, 0.4f, 0.52f), vec3<f32>(0.04f, 0.065f, 0.12f), vec3(_e523)), vec3<f32>(0.17f, 0.15f, 0.34f), vec3(_e526));
let _e529 = ecNight;
let _e532 = ecEve;
ecHaze = mix(mix(vec3<f32>(0.22f, 0.27f, 0.31f), vec3<f32>(0.025f, 0.04f, 0.065f), vec3(_e529)), vec3<f32>(0.28f, 0.13f, 0.15f), vec3(_e532));
let _e537 = given.uOwn[6i];
let _e538 = max(_e537, 0f);
let _e540 = ecHaze;
ecHaze = (_e540 + (vec3<f32>(0.07f, 0.018f, 0.005f) * _e538));
let _e543 = max(-(_e537), 0f);
let _e546 = ecHaze;
ecHaze = (_e546 * (1f + (0.6f * _e543)));
let _e554 = ro_1;
let _e556 = (_e554.xz + (vec2<f32>(sin((_e484 * 0.031f)), cos((_e484 * 0.027f))) * 0.06f));
ro_1[0u] = _e556.x;
ro_1[2u] = _e556.y;
let _e561 = ro_1;
let _e563 = normalize((_e509 - _e561));
let _e565 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e563));
let _e569 = (*p_5)[0u];
let _e573 = (*p_5)[1u];
let _e576 = normalize((((_e563 * _e507) + (_e565 * _e569)) + (cross(_e563, _e565) * _e573)));
rd_1 = _e576;
let _e577 = (*p_5)[1u];
let _e579 = (*p_5)[0u];
let _e581 = (*p_5)[0u];
let _e585 = given.uCue;
let _e597 = given.uLevel;
let _e602 = rd_1[1u];
if (_e602 < -0.001f) {
let _e605 = ro_1[1u];
let _e607 = rd_1[1u];
phi_4729_ = (-(_e605) / _e607);
} else {
phi_4729_ = 1000f;
}
let _e610 = phi_4729_;
let _e611 = ro_1;
q_6 = _e611;
phi_4731_ = 0.15f;
phi_4730_ = 0i;
phi_4742_ = 1f;
phi_4739_ = 0f;
loop {
let _e613 = phi_4731_;
let _e615 = phi_4730_;
let _e617 = phi_4742_;
let _e619 = phi_4739_;
phi_4741_ = _e617;
phi_4738_ = _e619;
phi_4734_ = _e613;
phi_4732_ = false;
if (_e615 < 22i) {
let _e621 = ro_1;
let _e623 = (_e621 + (_e576 * _e613));
q_6 = _e623;
param_72 = _e623.xz;
let _e625 = ecRad_f((&param_72));
let _e627 = q_6[1u];
param_73 = _e625;
let _e628 = q_6;
param_74 = _e628.xz;
let _e630 = ecBase_f((&param_73), (&param_74));
let _e632 = ecPool;
let _e639 = ((_e627 - _e630) - (_e625 * (0.035f + (0.03f * clamp(((_e625 - _e632) * 2.5f), 0f, 1f)))));
local_4 = _e639;
local_5 = _e625;
if (_e639 < (0.004f * _e613)) {
phi_4741_ = _e639;
phi_4738_ = _e625;
phi_4734_ = _e613;
phi_4732_ = true;
break;
}
let _e644 = (_e613 + max((_e639 * 0.82f), 0.012f));
local_3 = _e644;
if ((_e644 > 11f) || (_e644 > _e610)) {
phi_4741_ = _e639;
phi_4738_ = _e625;
phi_4734_ = _e644;
phi_4732_ = false;
break;
}
continue;
} else {
break;
}
continuing {
let _e1509 = local_3;
phi_4731_ = _e1509;
phi_4730_ = (_e615 + 1i);
let _e1513 = local_4;
phi_4742_ = _e1513;
let _e1516 = local_5;
phi_4739_ = _e1516;
}
}
let _e650 = phi_4741_;
let _e652 = phi_4738_;
let _e654 = phi_4734_;
let _e656 = phi_4732_;
phi_4735_ = _e656;
if ((!(_e656) && (_e654 <= _e610)) && (_e654 <= 11f)) {
phi_4735_ = true;
}
let _e663 = phi_4735_;
let _e664 = !(_e663);
let _e666 = (_e664 && (_e654 > _e610));
let _e668 = (_e664 && !(_e666));
phi_4768_ = f32();
phi_4760_ = _e654;
phi_4759_ = _e666;
if _e663 {
let _e669 = q_6;
let _e671 = (_e669 + (_e576 * 0.12f));
q2_ = _e671;
let _e672 = ecPool;
let _e678 = (_e652 * (0.035f + (0.03f * clamp(((_e652 - _e672) * 2.5f), 0f, 1f))));
let _e680 = q2_[1u];
let _e682 = _e671.xz;
param_75 = _e682;
let _e683 = ecRad_f((&param_75));
param_76 = _e683;
param_77 = _e682;
let _e684 = ecBase_f((&param_76), (&param_77));
let _e688 = clamp(((((_e650 - _e680) + _e684) + _e678) * 8.333334f), 0.12f, 1.5f);
let _e692 = q_6[2u];
let _e695 = q_6[0u];
let _e701 = min(abs(dot(normalize(_e576.xz), (vec2<f32>(-(_e692), _e695) / vec2(_e652)))), 1f);
let _e704 = given.uRes[1u];
let _e712 = ((_e654 / (_e704 * _e507)) / min(mix((0.6f + (0.4f * _e688)), _e688, (_e701 * _e701)), 1f));
let _e715 = min(((1.75f * _e678) / _e688), 1.3f);
let _e718 = (_e715 / clamp((2.6f / _e688), 6f, 11f));
ecFlat = mix(0.4f, 1f, smoothstep(0.15f, 0.65f, _e688));
phi_4748_ = _e654;
phi_4747_ = 0i;
phi_4753_ = 0f;
loop {
let _e725 = phi_4748_;
let _e727 = phi_4747_;
let _e729 = phi_4753_;
phi_4752_ = _e729;
phi_4751_ = _e725;
phi_4749_ = _e729;
if (_e727 < 12i) {
let _e731 = ro_1;
let _e733 = (_e731 + (_e576 * _e725));
q_6 = _e733;
let _e735 = q_6[1u];
param_78 = _e733.xz;
param_79 = _e712;
let _e737 = ecLand_f((&param_78), (&param_79));
let _e738 = (_e735 - _e737);
local_7 = _e738;
if (_e738 < 0f) {
phi_4752_ = _e729;
phi_4751_ = _e725;
phi_4749_ = _e738;
break;
}
let _e740 = (_e725 + _e718);
local_6 = _e740;
if (_e740 > ((_e654 + _e715) + (0.5f * _e718))) {
phi_4752_ = _e738;
phi_4751_ = _e740;
phi_4749_ = _e738;
break;
}
continue;
} else {
break;
}
continuing {
let _e1524 = local_6;
phi_4748_ = _e1524;
phi_4747_ = (_e727 + 1i);
let _e1528 = local_7;
phi_4753_ = _e1528;
}
}
let _e744 = phi_4752_;
let _e746 = phi_4751_;
let _e748 = phi_4749_;
phi_4757_ = _e746;
if (_e748 < 0f) {
let _e750 = (_e746 - _e718);
let _e755 = (_e746 - ((_e718 * _e748) / min((_e748 - _e744), -0.00001f)));
let _e756 = ro_1;
let _e758 = (_e756 + (_e576 * _e755));
q_6 = _e758;
let _e760 = q_6[1u];
param_80 = _e758.xz;
param_81 = _e712;
let _e762 = ecLand_f((&param_80), (&param_81));
let _e763 = (_e760 - _e762);
let _e766 = given.uOwn[7i];
if (abs(_e766) > 0.05f) {
phi_4846_ = _e750;
phi_4756_ = _e746;
phi_4755_ = 0i;
loop {
let _e770 = phi_4846_;
let _e772 = phi_4756_;
let _e774 = phi_4755_;
local_10 = _e772;
if (_e774 < 6i) {
let _e777 = (0.5f * (_e770 + _e772));
let _e778 = ro_1;
let _e780 = (_e778 + (_e576 * _e777));
q_6 = _e780;
let _e781 = q_6[1u];
param_82 = _e780.xz;
param_83 = _e712;
let _e783 = ecLand_f((&param_82), (&param_83));
if (_e781 < _e783) {
phi_4851_ = _e770;
phi_4848_ = _e777;
} else {
phi_4851_ = _e777;
phi_4848_ = _e772;
}
let _e786 = phi_4851_;
let _e788 = phi_4848_;
local_8 = _e786;
local_9 = _e788;
continue;
} else {
break;
}
continuing {
let _e1534 = local_8;
phi_4846_ = _e1534;
let _e1537 = local_9;
phi_4756_ = _e1537;
phi_4755_ = (_e774 + 1i);
}
}
let _e1544 = local_10;
phi_4758_ = _e1544;
} else {
if (_e763 < 0f) {
phi_4754_ = (_e750 + (((_e755 - _e750) * _e744) / max((_e744 - _e763), 0.00001f)));
} else {
phi_4754_ = (_e755 + (((_e746 - _e755) * _e763) / max((_e763 - _e748), 0.00001f)));
}
let _e804 = phi_4754_;
phi_4758_ = _e804;
}
let _e806 = phi_4758_;
phi_4757_ = _e806;
}
let _e808 = phi_4757_;
phi_4768_ = _e712;
phi_4760_ = _e808;
phi_4759_ = (_e808 > _e610);
}
let _e811 = phi_4768_;
let _e813 = phi_4760_;
let _e815 = phi_4759_;
let _e817 = rd_1[0u];
let _e819 = rd_1[2u];
param_84 = normalize(vec3<f32>(_e817, 0.05f, _e819));
let _e822 = ecSky_f((&param_84));
if _e815 {
let _e823 = ro_1;
let _e825 = (_e823 + (_e576 * _e610));
q_6 = _e825;
param_85 = _e823;
param_86 = _e576;
param_87 = _e825;
let _e826 = ecWater_f((&param_85), (&param_86), (&param_87));
phi_4827_ = _e826;
phi_4824_ = _e610;
} else {
if _e668 {
param_88 = _e576;
let _e827 = ecSky_f((&param_88));
phi_4828_ = _e827;
} else {
let _e828 = ro_1;
let _e830 = (_e828 + (_e576 * _e813));
q_6 = _e830;
let _e832 = max((0.006f * _e652), _e811);
param_89 = (_e830.xz + vec2<f32>(_e832, 0f));
param_90 = _e811;
let _e836 = ecLand_f((&param_89), (&param_90));
let _e837 = q_6;
param_91 = (_e837.xz + vec2<f32>(0f, _e832));
param_92 = _e811;
let _e841 = ecLand_f((&param_91), (&param_92));
let _e842 = q_6;
let _e844 = ecLight;
param_93 = (_e842.xz + ((_e844.xz * 0.06f) * _e652));
param_94 = _e811;
let _e849 = ecLand_f((&param_93), (&param_94));
let _e850 = q_6;
param_95 = _e850.xz;
param_96 = _e811;
let _e852 = ecLand_f((&param_95), (&param_96));
let _e853 = ecIn;
let _e856 = ecFlat;
let _e858 = ((1f + (0.9f * _e853)) * mix(1.6f, 1f, _e856));
let _e864 = normalize(vec3<f32>(((_e852 - _e836) * _e858), _e832, ((_e852 - _e841) * _e858)));
n_3 = _e864;
let _e865 = ecS;
let _e870 = exp((((0.25f - _e865) * (_e865 - 0.25f)) * 90f));
let _e875 = ecLight[1u];
let _e879 = (1f - smoothstep(0f, (0.05f * _e652), ((_e849 - _e852) - ((0.02f * _e652) * _e875))));
let _e880 = ecLight;
let _e886 = ecH;
let _e887 = smoothstep(-0.55f, 0.8f, _e886);
let _e888 = ecId;
let _e891 = ecWeb;
let _e894 = ecM[2u];
let _e898 = mix(vec3<f32>(0.3f, 0.13f, 0.035f), vec3<f32>(0.78f, 0.48f, 0.17f), vec3(((0.65f * _e891) + (0.35f * _e894))));
let _e901 = given.uOwn[0i];
let _e903 = max(-(_e901), 0f);
let _e904 = max(_e901, 0f);
let _e905 = ecId;
let _e908 = vec3(_e903);
let _e910 = ecId;
let _e914 = vec3(_e904);
let _e915 = mix(mix(mix(vec3<f32>(0.1f, 0.18f, 0.25f), vec3<f32>(0.29f, 0.38f, 0.44f), vec3(_e888)), (vec3<f32>(0.05f, 0.11f, 0.03f) + (vec3<f32>(0.16f, 0.25f, 0.05f) * _e905)), _e908), (vec3<f32>(0.34f, 0.47f, 0.62f) + vec3((0.22f * _e910))), _e914);
let _e918 = ecWeb;
let _e922 = mix(mix(_e898, (_e898 * vec3<f32>(0.75f, 0.42f, 0.45f)), _e908), (vec3<f32>(0.62f, 0.33f, 0.33f) * (0.55f + (0.7f * _e918))), _e914);
let _e923 = ecIn;
let _e927 = (_e922 * 1.1f);
let _e934 = ecN[0u];
let _e936 = ecId;
let _e942 = mix(mix(_e915, _e922, vec3(max(_e923, _e870))), _e927, vec3(((0.75f * ((1f - (0.5f * _e903)) - (0.5f * _e904))) * smoothstep(0.52f, 0.72f, ((_e934 * 0.7f) + (0.3f * _e936))))));
let _e945 = given.uOwn[7i];
phi_4781_ = _e942;
if (_e945 > 0f) {
let _e947 = ecId;
let _e952 = ecWeb;
let _e957 = ecIn;
phi_4781_ = mix(_e942, mix((mix(_e915, _e922, vec3((0.35f * _e947))) * 1.25f), _e927, vec3(smoothstep(0.55f, 1f, _e952))), vec3((max(_e945, 0f) * (1f - _e957))));
}
let _e963 = phi_4781_;
let _e964 = (_e537 > 0f);
phi_4782_ = _e963;
if _e964 {
phi_4782_ = (_e963 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.27f, 0.28f), vec3(_e538)));
}
let _e969 = phi_4782_;
phi_4785_ = _e969;
if (_e537 < 0f) {
let _e972 = n_3[1u];
phi_4785_ = mix(_e969, vec3<f32>(0.74f, 0.79f, 0.84f), vec3((_e543 * smoothstep(0.45f, 0.75f, (_e972 + (0.35f * (_e887 - 0.6f)))))));
}
let _e981 = phi_4785_;
if _e460 {
let _e982 = ecA;
phi_4783_ = _e982;
} else {
let _e983 = ecA;
phi_4783_ = fract((_e983 + 0.5f));
}
let _e987 = phi_4783_;
param_97 = vec2<f32>(_e987, clamp((_e865 * 1.05f), 0f, 1f));
let _e991 = piece_f((&param_97));
pc = _e991;
let _e997 = pc[3u];
let _e1002 = given.uEnergy;
let _e1006 = ecId;
let _e1010 = (((clamp((_e997 * 1.3f), 0f, 1f) * (smoothstep(0f, 0.04f, _e987) * (1f - smoothstep(0.96f, 1f, _e987)))) * (0.35f + (0.8f * _e1002))) * (0.4f + (0.6f * smoothstep(0.3f, 0.6f, _e1006))));
let _e1012 = pc[3u];
let _e1015 = (_e991.xyz / vec3(max(_e1012, 0.02f)));
let _e1018 = mix(_e1015, vec3(dot(_e1015, vec3<f32>(0.34f, 0.34f, 0.34f))), vec3<f32>(0.28f, 0.28f, 0.28f));
let _e1020 = ecId;
let _e1026 = mix(_e981, ((_e1018 * _e1018) * (0.15f + (0.8f * _e1020))), vec3((_e1010 * 0.8f)));
let _e1027 = ecA;
let _e1029 = ecN[0u];
let _e1033 = vec2<f32>(((_e1027 * 52f) + (2f * _e1029)), (_e865 * 13f));
fi = floor(_e1033);
let _e1036 = fi[0u];
let _e1042 = fi[1u];
param_98 = (vec2<f32>((_e1036 - (floor((_e1036 / 52f)) * 52f)), _e1042) + vec2<f32>(7.7f, 7.7f));
let _e1045 = hash21_f((&param_98));
let _e1047 = fract((_e1045 * 91.7f));
let _e1059 = ecM[0u];
let _e1067 = ((step(0.7f, _e1045) * (1f - smoothstep(0.05f, 0.15f, (length((((fract(_e1033) - vec2<f32>(0.3f, 0.3f)) - (vec2<f32>(_e1047, fract((_e1045 * 37.3f))) * 0.4f)) * vec2<f32>(1f, 0.8f))) + (0.16f * (_e1059 - 0.5f)))))) * smoothstep(0.03f, 0.1f, _e865));
let _e1069 = i32((_e1047 * 4f));
if (_e1069 == 0i) {
let _e1072 = given.uDrone;
phi_4788_ = _e1072;
} else {
if (_e1069 == 1i) {
let _e1075 = given.uPad;
phi_4787_ = _e1075;
} else {
if (_e1069 == 2i) {
let _e1078 = given.uTexture;
phi_4786_ = _e1078;
} else {
let _e1080 = given.uPhrase;
phi_4786_ = _e1080;
}
let _e1082 = phi_4786_;
phi_4787_ = _e1082;
}
let _e1084 = phi_4787_;
phi_4788_ = _e1084;
}
let _e1086 = phi_4788_;
let _e1090 = given.uKind[_e1069];
let _e1104 = ecN[1u];
let _e1108 = ecM[1u];
let _e1120 = ecM[2u];
let _e1131 = given.uTexture;
let _e1136 = (_e887 * _e887);
let _e1146 = given.uDrone;
let _e1152 = (((mix(_e1026, mix((_e1026 * 0.25f), ((_e1090 * _e1090) * 0.8f), vec3((0.15f + (0.6f * _e1086)))), vec3((_e1067 * (0.35f + (0.35f * _e1086))))) + ((vec3<f32>(0.5f, 0.48f, 0.4f) * ((((1f - smoothstep(0.02f, (0.1f + ((12f * _e811) / _e652)), (abs((fract((((_e865 * 21f) + (3f * _e1104)) + (0.9f * _e1108))) - 0.5f)) * 2f))) * smoothstep(0.5f, 0.8f, _e1120)) * (1f - smoothstep(0.03f, 0.12f, (_e811 / _e652)))) * smoothstep(0.1f, 0.3f, _e865))) * (0.04f + (0.48f * _e1131)))) * mix(0.06f, 1.05f, (0.5f * (_e1136 + _e887)))) * mix(1f, 0.22f, exp((-(max(_e865, 0f)) * (60f - (35f * _e1146))))));
let _e1153 = ecWarm;
let _e1156 = ecCool;
let _e1158 = n_3[1u];
let _e1163 = (_e1152 * (((_e1153 * (max(dot(_e864, _e880), 0f) * (0.2f + (0.8f * _e879)))) * 2.6f) + (_e1156 * (0.36f + (0.3f * _e1158)))));
phi_4807_ = _e1163;
if _e964 {
let _e1165 = q_6[0u];
let _e1169 = q_6[2u];
let _e1175 = ecPool;
let _e1177 = max((_e652 - _e1175), 0f);
let _e1192 = given.uLow;
let _e1196 = given.uHits;
param_99 = (_e484 * 0.7f);
let _e1200 = ecSin_f((&param_99));
phi_4807_ = (_e1163 + ((((((((_e1152 * 2.2f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * vec3<f32>(2.8f, 0.75f, 0.16f)) * _e538) * (0.15f + max(dot(_e864, (vec3<f32>(-(_e1165), (0.35f * _e652), -(_e1169)) / vec3(max(_e652, 0.001f)))), 0f))) * exp((_e1177 * -1.15f))) * _e887) * (((0.9f + (0.25f * _e1192)) + (0.35f * _e1196)) + (0.06f * _e1200))));
}
let _e1206 = phi_4807_;
let _e1209 = given.uOwn[3i];
phi_4808_ = _e1206;
if (((abs(_e1209) + abs(_e537)) + abs(_e945)) > 0.3f) {
let _e1218 = given.uHits;
let _e1221 = ((_e865 - 0.4f) - (0.8f * (1f - _e1218)));
let _e1225 = given.uKind[4i];
let _e1227 = ecWarm;
phi_4808_ = (_e1206 + (((((((_e1152 + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((_e1225 * _e1225) + (_e1227 * 0.3f))) * _e1218) * smoothstep(0f, 0.2f, _e1218)) * exp(((-(_e1221) * _e1221) * 22f))) * _e887) * 0.9f));
}
let _e1243 = phi_4808_;
phi_4810_ = _e1243;
if (_e945 < 0f) {
let _e1246 = q_6[0u];
let _e1253 = q_6[2u];
let _e1261 = reflect(_e576, normalize(vec3<f32>((0.02f * sin(((_e1246 * 9f) + (_e484 * 0.6f)))), 1f, (0.02f * sin(((_e1253 * 11f) - (_e484 * 0.5f)))))));
rf_1 = _e1261;
let _e1262 = ecCool;
param_100 = _e1261;
let _e1265 = ecSky_f((&param_100));
let _e1270 = rf_1[1u];
let _e1281 = ecWet;
phi_4810_ = mix(_e1243, (((_e1152 * _e1262) * 0.5f) + (((_e1265 + ((_e1018 * _e1010) * 0.15f)) * (0.35f + (0.65f * pow((1f - max(_e1270, 0f)), 2f)))) * (0.5f + (0.5f * _e879)))), vec3((_e1281 * 0.92f)));
}
let _e1286 = phi_4810_;
let _e1288 = given.uTone;
let _e1290 = ecLight;
let _e1293 = ecWarm;
let _e1299 = given.uPad;
let _e1304 = ecId;
let _e1307 = ecM[0u];
param_101 = (((_e484 * 0.6f) + (40f * _e1304)) + (9f * _e1307));
let _e1310 = ecSin_f((&param_101));
let _e1324 = given.uKeys;
let _e1330 = given.uMic;
let _e1336 = given.uKind[0i];
let _e1342 = ecIn;
let _e1347 = ecLane;
let _e1349 = (_e1347 - select(0.07f, 0.3f, _e460));
let _e1353 = given.uLoop;
let _e1357 = ((_e865 - 0.5f) + (0.4f * cos((6.2831855f * _e1353))));
let _e1359 = given.uPhrase;
let _e1372 = given.uKind[3i];
let _e1377 = ((((_e1286 + (((((_e1293 * pow(max(dot(_e864, normalize((_e1290 - _e576))), 0f), mix(14f, 60f, _e1288))) * (0.1f + (0.6f * _e1299))) * (1f + (0.6f * _e1310))) * _e887) * (0.3f + (0.7f * _e879)))) + (((((_e1018 * _e1010) * _e887) * _e1002) * 0.16f) + (vec3<f32>(0.9f, 0.75f, 0.45f) * (_e1324 * _e1067)))) + ((((_e922 * _e1330) * _e870) * 0.6f) + (((((_e1336 * _e1336) * _e1146) * 0.1f) * (1f - _e887)) * (1f - _e1342)))) + ((((_e1372 + vec3<f32>(0.25f, 0.25f, 0.25f)) * ((_e1359 * exp(((_e1349 * -80f) * (_e1349 * 80f)))) * (0.25f + exp(((-(_e1357) * _e1357) * 14f))))) * _e887) * 1.1f));
if _e489 {
let _e1379 = q_6[0u];
let _e1381 = q_6[2u];
let _e1384 = q_6[2u];
param_102 = ((_e1384 * 1.1f) + (_e484 * 0.03f));
let _e1388 = ecSin_f((&param_102));
phi_4812_ = (_e1377 * mix(vec3<f32>(0.4f, 0.48f, 0.58f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(-4f, -1.4f, ((_e1379 - (0.25f * _e1381)) + (0.5f * _e1388))))));
} else {
let _e1395 = q_6;
param_103 = _e1395.xz;
let _e1397 = ecGrass_f((&param_103));
let _e1402 = q_6;
param_104 = ((_e1402.xz * 1.5f) + vec2<f32>((0.05f * _e484), 3f));
let _e1408 = noise_f((&param_104));
let _e1409 = q_6;
let _e1414 = (_e1408 - 0.5f);
let _e1416 = ((length((_e1409.xz - vec2<f32>(5.6f, -4.4f))) - 4.6f) - (0.5f * _e1414));
let _e1417 = max(_e1416, 0f);
let _e1421 = min(_e1416, 0f);
let _e1431 = abs((_e1416 + 0.5f));
let _e1441 = ecWarm;
phi_4812_ = ((_e1377 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.17f, 0.23f, 0.33f), vec3((0.9f * _e1397)))) + ((((_e1152 * _e1441) * ((exp((_e1417 * -30f)) * ((0.85f * exp((_e1421 * 16f))) + (0.22f * exp((_e1421 * 2.5f))))) + ((0.6f * exp((_e1431 * -3.5f))) * (1f - smoothstep(0f, 0.1f, abs(_e1414)))))) * (1f - _e1397)) * 2.2f));
}
let _e1449 = phi_4812_;
phi_4829_ = _e1449;
if _e489 {
phi_4829_ = mix(_e1449, _e822, vec3(((0.5f * smoothstep(0.65f, 1.05f, _e865)) * smoothstep(4f, 6f, _e813))));
}
let _e1457 = phi_4829_;
phi_4828_ = _e1457;
}
let _e1459 = phi_4828_;
phi_4827_ = _e1459;
phi_4824_ = _e813;
}
let _e1461 = phi_4827_;
let _e1463 = phi_4824_;
let _e1466 = max((_e1463 - select(3f, 4.6f, _e460)), 0f);
let _e1470 = given.uSpace;
if _e668 {
phi_4844_ = 0f;
} else {
phi_4844_ = select(1f, 0.3f, _e815);
}
let _e1478 = phi_4844_;
let _e1481 = mix(_e1461, _e822, vec3(((1f - exp(((-(_e1466) * _e1466) * (0.01f + (0.015f * _e1470))))) * _e1478)));
phi_4845_ = _e1481;
if _e460 {
let _e1482 = (*p_5);
let _e1485 = length(((_e1482 - vec2<f32>(-0.5f, -1f)) * vec2<f32>(0.8f, 1f)));
let _e1487 = ecCool;
phi_4845_ = (_e1481 + ((_e1487 * 0.1f) * exp((((1.15f - _e1485) * (_e1485 - 1.15f)) * 60f))));
}
let _e1496 = phi_4845_;
param_105 = (_e1496 * ((1f - (0.8f * ((1f - smoothstep(0.1f, 0.55f, abs((((_e577 - 0.8f) + ((0.3f * _e579) * _e581)) + (2.05f * (1f - _e585)))))) * smoothstep(0f, 0.05f, _e585)))) * (1f + (0.12f * _e597))));
let _e1498 = screenOf_f((&param_105));
return mix(_e1498, ((_e1498 * _e1498) * (vec3<f32>(3f, 3f, 3f) - (_e1498 * 2f))), vec3<f32>(0.5f, 0.5f, 0.5f));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_106: f32;
var phi_4852_: f32;
let _e413 = given.uStand[0u];
param_106 = _e413;
let _e414 = rot_f((&param_106));
let _e415 = (*p_6);
(*p_6) = (_e414 * _e415);
let _e419 = given.uBend[0u];
if (_e419 > 1.5f) {
let _e421 = (6.2831855f / _e419);
let _e422 = (*p_6);
let _e423 = length(_e422);
if (_e423 > 0.00001f) {
let _e426 = (*p_6)[1u];
let _e428 = (*p_6)[0u];
phi_4852_ = atan2(_e426, _e428);
} else {
phi_4852_ = 0f;
}
let _e431 = phi_4852_;
let _e438 = abs(((_e431 - (floor((_e431 / _e421)) * _e421)) - (3.1415927f / _e419)));
(*p_6) = (vec2<f32>(cos(_e438), sin(_e438)) * _e423);
}
let _e445 = given.uBend[1u];
let _e447 = (*p_6);
let _e448 = (*p_6);
let _e453 = (*p_6);
(*p_6) = (_e453 * max(0.2f, (1f + ((0.55f * _e445) * dot(_e447, _e448)))));
let _e457 = given.uBend[2u];
let _e460 = (*p_6)[1u];
let _e463 = given.uTime;
let _e467 = (*p_6)[1u];
let _e475 = (*p_6)[0u];
let _e480 = (*p_6)[0u];
let _e489 = (*p_6);
(*p_6) = (_e489 + (vec2<f32>((sin(((_e460 * 9f) + (_e463 * 0.53f))) + (0.6f * sin(((_e467 * 21f) - (_e463 * 0.71f))))), (sin(((_e475 * 8f) - (_e463 * 0.47f))) + (0.6f * sin(((_e480 * 19f) + (_e463 * 0.67f)))))) * (0.02f * _e457)));
let _e491 = (*p_6);
let _e494 = given.uStand[3u];
let _e498 = given.uStand;
return ((_e491 / vec2(_e494)) + _e498.yz);
}
fn main_1() {
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec3<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: vec3<f32>;
var param_114: vec2<f32>;
var phi_4702_: vec2<f32>;
var phi_4703_: vec3<f32>;
let _e418 = gl_FragCoord_1[0u];
let _e421 = given.uRes[1u];
let _e423 = gl_FragCoord_1[1u];
let _e425 = gl_FragCoord_1;
let _e430 = vec4<f32>(_e418, (_e421 - _e423), _e425.z, _e425.w).xy;
let _e432 = given.uRes;
let _e436 = ((_e430 - (_e432 * 0.5f)) / vec2(_e421));
let _e438 = given.uSize;
let _e441 = (_e436 / vec2((0.5f + _e438)));
let _e443 = given.uWorld;
let _e444 = (_e443 > 0.5f);
phi_4702_ = _e441;
if _e444 {
param_107 = _e441;
let _e445 = worldStand_f((&param_107));
phi_4702_ = _e445;
}
let _e447 = phi_4702_;
param_108 = _e447;
let _e448 = render_f((&param_108));
let _e449 = max(_e448, vec3<f32>(0f, 0f, 0f));
phi_4703_ = _e449;
if _e444 {
param_109 = _e449;
param_110 = _e436;
let _e450 = worldColour_f((&param_109), (&param_110));
phi_4703_ = _e450;
}
let _e452 = phi_4703_;
param_111 = _e452;
let _e454 = given.uHue;
param_112 = _e454;
let _e455 = hueShift_f((&param_111), (&param_112));
param_113 = _e455;
let _e456 = grade_f((&param_113));
let _e458 = given.uTime;
param_114 = (_e430 + vec2((fract(_e458) * 91.7f)));
let _e463 = hash21_f((&param_114));
let _e468 = clamp((_e456 + vec3(((_e463 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e468.x, _e468.y, _e468.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
