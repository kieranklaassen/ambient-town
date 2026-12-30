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
var<private> chA: vec4<f32>;
var<private> chQ: vec3<f32>;
var<private> chB: vec4<f32>;
var<private> chFl: f32;
var<private> chGn: f32;
var<private> chPc: vec4<f32>;
var<private> chS: f32;
var<private> chJ: f32;
var<private> chK0_: f32;
var<private> chEd: vec4<f32>;
var<private> chWet: f32;
var<private> chEnd: f32;
var<private> chPx: f32;
var<private> chGz: vec4<f32>;
var<private> chHy: f32;
var<private> chN: f32;
var<private> chMv: vec2<f32>;
var<private> chTop: f32;
var<private> chPen: f32;
var<private> chM: mat2x2<f32>;
var<private> chSky: vec3<f32>;
var<private> chSun: vec3<f32>;
var<private> chL: vec3<f32>;
var<private> chLv: f32;
var<private> chAbs: vec3<f32>;
var<private> chGl: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e406 = (*p);
(*p) = fract((_e406 * vec2<f32>(105.354f, 406.228f)));
let _e409 = (*p);
let _e410 = (*p);
let _e413 = (*p);
(*p) = (_e413 + vec2(dot(_e409, (_e410 + vec2<f32>(47.04f, 47.04f)))));
let _e417 = (*p)[0u];
let _e419 = (*p)[1u];
return fract((_e417 * _e419));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e406 = (*c);
let _e414 = (*c)[2u];
let _e418 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e406.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e418)) * _e414);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e408 = (*c_1);
let _e413 = (*c_1);
let _e419 = (*c_1)[2u];
let _e421 = (*c_1)[1u];
let _e424 = mix(vec4<f32>(_e408.z, _e408.y, -1f, 0.6666667f), vec4<f32>(_e413.y, _e413.z, 0f, -0.33333334f), vec4(step(_e419, _e421)));
q = _e424;
let _e427 = (*c_1)[0u];
let _e432 = (*c_1)[0u];
let _e437 = q[0u];
let _e438 = (*c_1)[0u];
r = mix(vec4<f32>(_e424.x, _e424.y, _e424.w, _e427), vec4<f32>(_e432, _e424.y, _e424.z, _e424.x), vec4(step(_e437, _e438)));
let _e443 = r[0u];
let _e445 = r[3u];
let _e447 = r[1u];
let _e449 = (_e443 - min(_e445, _e447));
let _e451 = r[2u];
let _e452 = r[3u];
let _e453 = r[1u];
let _e460 = r[0u];
let _e463 = r[0u];
return vec3<f32>(abs((_e451 + ((_e452 - _e453) / ((6f * _e449) + 0.000001f)))), (_e449 / (_e460 + 0.000001f)), _e463);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5239_: bool;
let _e410 = given.uCalm;
let _e411 = (_e410 <= 0f);
phi_5239_ = _e411;
if _e411 {
let _e413 = given.uPull;
phi_5239_ = (_e413 <= 0f);
}
let _e416 = phi_5239_;
if _e416 {
let _e417 = (*c_2);
return _e417;
}
let _e418 = (*c_2);
param = _e418;
let _e419 = gradeToHsv_f((&param));
h = _e419;
let _e421 = given.uArcMid;
let _e423 = given.uArcWide;
let _e425 = h[0u];
let _e433 = h[1u];
let _e436 = h[2u];
param_1 = vec3<f32>(fract((_e421 + (_e423 * sin((6.2831855f * (_e425 - 0.32f)))))), (_e433 * 0.9f), _e436);
let _e438 = gradeToRgb_f((&param_1));
let _e439 = (*c_2);
let _e441 = given.uPull;
(*c_2) = mix(_e439, _e438, vec3(_e441));
let _e444 = (*c_2);
let _e446 = (*c_2);
(*c_2) = mix(_e446, vec3(dot(_e444, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e410));
let _e450 = min(_e410, 0.5f);
let _e451 = (*c_2);
return ((_e451 * (1f - (0.2f * _e450))) + vec3((0.024f * _e450)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e407 = (*turn);
let _e408 = (_e407 * 6.2831855f);
let _e409 = cos(_e408);
let _e410 = (*c_3);
let _e412 = (*c_3);
let _e417 = (*c_3);
return (((_e410 * _e409) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e412) * sin(_e408))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e417)) * (1f - _e409)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e406 = (*c_4);
return dot(_e406, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5856_: f32;
var phi_5857_: vec3<f32>;
var phi_5858_: f32;
let _e410 = (*c_5);
let _e414 = given.uTouch[0u];
(*c_5) = (min(_e410, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e414)));
let _e418 = (*c_5);
let _e421 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e418, vec3((1f + (select(1.1f, 0.7f, (_e421 < 0f)) * _e421)))), vec3<f32>(0f, 0f, 0f));
let _e429 = (*c_5);
param_2 = _e429;
let _e430 = worldLight_f((&param_2));
let _e433 = given.uTouch[3u];
phi_5856_ = _e430;
if (_e433 > 0f) {
let _e435 = (*c_5);
(*c_5) = max((_e435 + vec3((_e433 * (1f - (2f * min(_e430, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e443 = (*c_5);
param_3 = _e443;
let _e444 = worldLight_f((&param_3));
phi_5856_ = _e444;
}
let _e446 = phi_5856_;
let _e448 = given.uToned;
if (_e448 > 0f) {
let _e450 = clamp(_e446, 0f, 1f);
if (_e450 < 0.5f) {
let _e454 = given.uTones[0i];
let _e457 = given.uTones[1i];
phi_5857_ = mix(_e454, _e457, vec3(smoothstep(0f, 0.5f, _e450)));
} else {
let _e463 = given.uTones[1i];
let _e466 = given.uTones[2i];
phi_5857_ = mix(_e463, _e466, vec3(smoothstep(0.5f, 1f, _e450)));
}
let _e471 = phi_5857_;
let _e472 = (*c_5);
(*c_5) = mix(_e472, _e471, vec3(_e448));
}
let _e475 = (*c_5);
param_4 = _e475;
let _e476 = worldLight_f((&param_4));
let _e478 = (*c_5);
let _e481 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e476), _e478, vec3((1f + (select(1.2f, 1f, (_e481 < 0f)) * _e481)))), vec3<f32>(0f, 0f, 0f));
let _e491 = given.uMist[3u];
if (_e491 > 0f) {
let _e494 = (*p_1)[1u];
let _e496 = clamp((0.5f + _e494), 0f, 1f);
let _e498 = given.uMistFrom;
if (_e498 < 0f) {
phi_5858_ = mix(1f, (1f - _e496), -(_e498));
} else {
phi_5858_ = mix(1f, _e496, _e498);
}
let _e505 = phi_5858_;
let _e506 = (*c_5);
let _e508 = given.uMist;
(*c_5) = mix(_e506, _e508.xyz, vec3(clamp((_e491 * mix(1f, (1.4f * _e505), abs(_e498))), 0f, 1f)));
}
let _e517 = (*c_5);
let _e519 = given.uEdge;
let _e520 = (*p_1);
return (_e517 * (1f - (_e519 * smoothstep(0.3f, 1.05f, length((_e520 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e406 = (*light);
(*light) = max(_e406, vec3<f32>(0f, 0f, 0f));
let _e408 = (*light);
let _e409 = (*light);
let _e413 = (*light);
(*light) = ((_e408 * (vec3<f32>(1f, 1f, 1f) + (_e409 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e413));
let _e416 = (*light);
return pow(_e416, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e411 = (*p_2);
let _e412 = floor(_e411);
let _e413 = (*p_2);
let _e414 = fract(_e413);
f = ((_e414 * _e414) * (vec2<f32>(3f, 3f) - (_e414 * 2f)));
param_5 = _e412;
let _e419 = hash21_f((&param_5));
param_6 = (_e412 + vec2<f32>(1f, 0f));
let _e421 = hash21_f((&param_6));
let _e423 = f[0u];
param_7 = (_e412 + vec2<f32>(0f, 1f));
let _e426 = hash21_f((&param_7));
param_8 = (_e412 + vec2<f32>(1f, 1f));
let _e428 = hash21_f((&param_8));
let _e429 = f[0u];
let _e432 = f[1u];
return mix(mix(_e419, _e421, _e423), mix(_e426, _e428, _e429), _e432);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_269_: bool;
var phi_276_: bool;
var phi_283_: bool;
let _e407 = (*uv)[0u];
let _e408 = (_e407 < 0f);
phi_269_ = _e408;
if !(_e408) {
let _e410 = (*uv)[0u];
phi_269_ = (_e410 > 1f);
}
let _e413 = phi_269_;
phi_276_ = _e413;
if !(_e413) {
let _e416 = (*uv)[1u];
phi_276_ = (_e416 < 0f);
}
let _e419 = phi_276_;
phi_283_ = _e419;
if !(_e419) {
let _e422 = (*uv)[1u];
phi_283_ = (_e422 > 1f);
}
let _e425 = phi_283_;
if _e425 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e426 = (*uv);
let _e427 = textureSample(uMapT, uMapS, _e426);
return _e427;
}
fn chSn_f(x: ptr<function, f32>) -> f32 {
let _e406 = (*x);
(*x) = (abs((fract((_e406 - 0.25f)) - 0.5f)) * 2f);
let _e412 = (*x);
let _e414 = (*x);
let _e416 = (*x);
return (1f - (((2f * _e412) * _e414) * (3f - (2f * _e416))));
}
fn chLand_f(m: ptr<function, vec2<f32>>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var phi_5412_: f32;
var phi_5414_: f32;
var phi_5416_: f32;
var phi_5417_: f32;
var phi_5418_: f32;
var phi_5421_: f32;
var phi_5419_: f32;
var phi_5422_: f32;
var phi_5424_: f32;
var phi_5425_: f32;
var phi_5426_: f32;
var phi_5427_: f32;
var phi_5430_: f32;
let _e413 = given.uVar;
let _e414 = (_e413 < 0.5f);
let _e415 = (*m);
let _e416 = dot(_e415, vec2<f32>(0.48f, 0.88f));
let _e418 = (*m)[0u];
let _e420 = chA[0u];
let _e422 = chA[1u];
let _e424 = (*m)[1u];
let _e427 = chA[2u];
param_9 = ((_e422 * _e424) + _e427);
let _e429 = chSn_f((&param_9));
let _e431 = (_e418 + (_e420 * _e429));
let _e432 = (*m)[1u];
let _e434 = chA[3u];
let _e435 = (_e432 + _e434);
let _e438 = chQ[0u];
let _e442 = chQ[1u];
let _e447 = chQ[2u];
let _e450 = ((((_e438 * _e431) * _e431) + ((_e442 * _e435) * _e435)) + ((_e447 * _e431) * _e435));
let _e452 = chB[0u];
let _e454 = (_e450 / (_e450 + _e452));
let _e455 = (1f - _e454);
if _e414 {
phi_5412_ = ((0.43f * _e435) - 0.12f);
} else {
let _e458 = (*m)[0u];
phi_5412_ = ((0.53f * _e458) + 0.16f);
}
let _e462 = phi_5412_;
param_10 = _e462;
let _e463 = chSn_f((&param_10));
let _e465 = abs(_e431);
let _e468 = (0.5f + ((0.5f * _e431) / (_e465 + 0.12f)));
let _e469 = (_e455 * _e455);
let _e470 = (_e469 * _e469);
let _e472 = chB[1u];
let _e474 = chB[2u];
if _e414 {
phi_5414_ = (((0.6f + (0.16f * _e468)) + ((0.22f - (0.1f * _e468)) * _e463)) + (0.1f * _e416));
} else {
phi_5414_ = ((0.88f + (0.09f * _e416)) + (0.06f * _e463));
}
let _e489 = phi_5414_;
let _e493 = chB[3u];
let _e496 = ((_e472 + ((_e474 * _e454) * _e489)) + ((_e493 * _e470) * _e470));
let _e499 = given.uOwn[6i];
phi_5417_ = _e496;
if (_e499 > 0f) {
let _e501 = (*m);
let _e504 = (length((_e501 + vec2<f32>(-0.05f, 0f))) - 0.62f);
let _e505 = (_e504 * _e504);
if _e414 {
let _e506 = (_e504 > 0f);
phi_5416_ = (0.12f + ((0.7f / ((1f + (select(3f, 4f, _e506) * _e505)) + ((select(9f, 22f, _e506) * _e505) * _e505))) * (0.9f + (0.1f * _e463))));
} else {
let _e519 = (*m)[0u];
let _e525 = (*m)[1u];
phi_5416_ = ((0.62f + ((0.2f * cos(((_e519 * 5.2f) + (0.6f * _e463)))) * cos(((_e525 * 5.2f) + 0.9f)))) + (0.07f * _e416));
}
let _e534 = phi_5416_;
phi_5417_ = mix(_e496, _e534, _e499);
}
let _e537 = phi_5417_;
phi_5421_ = _e537;
if (_e499 < 0f) {
let _e539 = (*m)[0u];
let _e540 = (*m)[1u];
let _e543 = (*m)[1u];
let _e544 = (*m)[0u];
param_11 = ((0.36f * _e544) + 0.1f);
let _e547 = chSn_f((&param_11));
let _e549 = (_e543 + (0.5f * _e547));
let _e551 = (*m)[1u];
let _e554 = given.uTime;
param_12 = ((0.45f * _e551) + (0.012f * _e554));
let _e557 = chSn_f((&param_12));
let _e561 = ((((_e539 + (0.35f * _e540)) * 7.2f) + (0.9f * _e557)) - (_e554 * 0.07f));
if _e414 {
let _e568 = (*m)[1u];
phi_5418_ = (((0.36f + ((0.13f + (0.06f * _e463)) * sin(_e561))) + (0.05f * sin(((_e561 * 0.43f) + (_e568 * 3f))))) + (0.1f * _e416));
} else {
phi_5418_ = (((0.3f + (((0.62f * _e549) * _e549) / (0.09f + (_e549 * _e549)))) + (0.07f * _e463)) + (0.05f * _e416));
}
let _e587 = phi_5418_;
phi_5421_ = mix(_e537, _e587, max(-(_e499), 0f));
}
let _e592 = phi_5421_;
let _e593 = (*m);
let _e594 = (_e593 - vec2<f32>(0.36f, -0.27f));
let _e595 = (*m)[0u];
let _e597 = (*m)[1u];
let _e599 = max(abs(_e595), abs(_e597));
if _e414 {
phi_5419_ = (1f / (1f + (34f * dot(_e594, _e594))));
} else {
phi_5419_ = (0.85f * smoothstep(0.6f, 1.1f, _e599));
}
let _e607 = phi_5419_;
let _e608 = smoothstep(0.95f, 1.2f, _e599);
if _e414 {
phi_5422_ = ((0.17f * _e607) * (1f - (_e607 * 0.45f)));
} else {
phi_5422_ = (max((0.72f - _e592), 0f) * _e608);
}
let _e617 = phi_5422_;
if _e414 {
let _e619 = (*m)[0u];
let _e621 = (*m)[1u];
phi_5424_ = (((0.41f * _e619) + (0.25f * _e621)) + 0.16f);
} else {
let _e625 = (*m)[0u];
let _e627 = (*m)[1u];
phi_5424_ = ((0.8f * _e625) + (0.64f * _e627));
}
let _e631 = phi_5424_;
param_13 = _e631;
let _e632 = chSn_f((&param_13));
let _e636 = (_e431 / ((_e465 + abs(_e435)) + 0.0001f));
if _e414 {
let _e637 = (*m)[1u];
phi_5426_ = ((((_e637 * 3.2f) + 4f) + (0.6f * _e632)) - (1.36f * _e465));
} else {
if (_e435 > 0f) {
phi_5425_ = (1f - _e636);
} else {
phi_5425_ = (3f + _e636);
}
let _e648 = phi_5425_;
phi_5426_ = ((_e648 * 4f) + (0.2f * _e632));
}
let _e653 = phi_5426_;
if _e414 {
let _e654 = (_e431 * _e431);
phi_5427_ = (((((_e654 / (0.05f + _e654)) * _e454) * _e455) * 4f) / (1f + ((((2f * _e431) * _e431) * _e431) * _e431)));
} else {
phi_5427_ = ((((_e454 * _e454) * _e455) * 4.5f) * (1f - _e608));
}
let _e672 = phi_5427_;
phi_5430_ = _e672;
if (_e499 != 0f) {
phi_5430_ = (_e672 * (1f - (select(0.75f, 0.94f, _e414) * abs(_e499))));
}
let _e682 = phi_5430_;
let _e683 = floor(_e653);
let _e684 = (_e653 - _e683);
let _e686 = (_e684 * (1f - _e684));
let _e689 = (i32((_e683 + select(0f, 8f, (_e414 && (_e431 > 0f))))) & 15i);
let _e690 = chFl;
let _e702 = given.uBands[_e689];
let _e704 = chGn;
let _e710 = (*m)[0u];
let _e711 = (*m)[1u];
param_14 = ((vec2<f32>(_e710, -(_e711)) * vec2<f32>(0.4f, 0.4f)) + vec2<f32>(0.5f, 0.5f));
let _e716 = piece_f((&param_14));
chPc = _e716;
let _e717 = chS;
let _e719 = chGn;
let _e724 = chPc[3u];
let _e726 = (((_e592 + _e617) + ((_e690 * _e455) + ((((16f * _e686) * _e686) * _e682) * ((0.09f * fract(((f32(_e689) * 0.618f) + 0.2f))) + ((0.1f * _e702) * _e704))))) + ((((_e717 * 1.5f) * _e719) * (1f - _e607)) * _e724));
let _e727 = chS;
let _e728 = chJ;
let _e730 = chS;
let _e732 = chK0_;
return (_e726 + ((_e727 * _e728) * max((1f - (abs(((_e726 / _e730) - _e732)) * 0.55f)), 0f)));
}
fn chNear_f(w: ptr<function, vec2<f32>>) -> f32 {
let _e406 = (*w);
(*w) = (_e406 - vec2<f32>(0.5f, 0.55f));
let _e408 = (*w);
let _e410 = (*w);
return dot((_e408 * vec2<f32>(1f, 0.8f)), _e410);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e408 = (*p_3);
param_15 = _e408;
let _e409 = hash21_f((&param_15));
let _e410 = (*p_3);
param_16 = ((_e410 + vec2(_e409)) + vec2<f32>(17.3f, 17.3f));
let _e414 = hash21_f((&param_16));
return vec2<f32>(_e409, _e414);
}
fn chWood_f(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, f_1: ptr<function, f32>, n: ptr<function, f32>, soft: ptr<function, f32>) -> vec4<f32> {
var res: vec4<f32>;
var D: vec2<f32>;
var hs: vec2<f32>;
var param_17: vec2<f32>;
var rel: vec2<f32>;
var w_1: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var q_1: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var g: vec2<f32>;
var phi_5656_: f32;
var phi_5655_: f32;
var phi_5654_: i32;
var phi_1836_: bool;
var phi_5666_: f32;
var phi_5657_: bool;
var phi_5663_: f32;
var phi_1897_: bool;
var phi_5672_: f32;
var phi_5658_: f32;
var phi_2147_: bool;
var local: f32;
var local_1: f32;
res = vec4<f32>(0f, 0f, 0f, 0f);
let _e422 = (*o);
let _e425 = ((mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)) * _e422.xz) * vec2<f32>(6.896552f, 6.896552f));
let _e426 = (*d);
let _e429 = ((mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)) * _e426.xz) * vec2<f32>(6.896552f, 6.896552f));
D = _e429;
let _e431 = max(dot(_e429, _e429), 0.00001f);
let _e433 = (*f_1);
let _e435 = (*soft);
let _e437 = select(-1f, 1f, (_e435 > 0f));
let _e438 = (*soft);
phi_5656_ = (_e433 - 0.0001f);
if (_e438 > 0f) {
phi_5656_ = 0.0001f;
}
let _e441 = phi_5656_;
let _e442 = D;
D = (_e442 + (step(abs(_e442), vec2<f32>(0.0001f, 0.0001f)) * 0.0001f));
phi_5655_ = _e441;
phi_5654_ = 0i;
loop {
let _e448 = phi_5655_;
let _e450 = phi_5654_;
if (_e450 < 6i) {
let _e452 = D;
let _e455 = floor((_e425 + (_e452 * _e448)));
param_17 = (_e455 + vec2<f32>(41f, 41f));
let _e457 = hash22_f((&param_17));
hs = _e457;
let _e462 = given.uOwn[5i];
let _e463 = max(_e462, 0f);
let _e467 = ((_e455 + vec2<f32>(0.5f, 0.5f)) + ((_e457 - vec2<f32>(0.5f, 0.5f)) * (0.4f - (0.22f * _e463))));
let _e468 = (_e467 - _e425);
rel = _e468;
let _e470 = ((_e467 * 0.145f) * mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)));
w_1 = _e470;
let _e472 = rel[1u];
let _e474 = D[0u];
let _e477 = rel[0u];
let _e479 = D[1u];
let _e483 = ((((_e472 * _e474) - (_e477 * _e479)) / sqrt(_e431)) * 0.145f);
let _e484 = D;
let _e486 = (dot(_e468, _e484) / _e431);
let _e487 = chN;
param_18 = _e470;
let _e488 = chNear_f((&param_18));
let _e491 = hs[0u];
let _e496 = hs[1u];
let _e499 = (smoothstep(0f, 0.25f, ((_e487 - _e488) - (0.3f * _e491))) * (0.75f + (0.5f * _e496)));
let _e503 = ((0.043f * _e499) * (1f - (0.08f * _e463)));
let _e505 = w_1[0u];
let _e508 = w_1[1u];
let _e512 = (_e499 * step(max(abs(_e505), abs(_e508)), 1.21f));
let _e513 = (_e512 > 0.05f);
phi_1836_ = _e513;
if _e513 {
phi_1836_ = (abs(_e483) < (_e503 * 1.4f));
}
let _e518 = phi_1836_;
let _e521 = (*f_1);
phi_5666_ = _e483;
phi_5657_ = ((_e518 && (_e486 > 0f)) && (_e486 < _e521));
loop {
let _e525 = phi_5666_;
let _e527 = phi_5657_;
if _e527 {
let _e528 = (*soft);
if (_e528 > 0f) {
let _e531 = (*d)[1u];
phi_5663_ = ((_e531 * _e486) + 0.02f);
} else {
let _e535 = (*o)[1u];
let _e537 = (*d)[1u];
param_19 = _e470;
let _e540 = chLand_f((&param_19));
phi_5663_ = (((_e535 + (_e537 * _e486)) - _e540) + 0.03f);
}
let _e544 = phi_5663_;
let _e545 = (0.12f * _e512);
let _e546 = chPx;
let _e548 = (*soft);
let _e551 = (_e486 * (_e546 + _e548));
let _e552 = (_e544 > 0f);
phi_1897_ = _e552;
if _e552 {
phi_1897_ = (_e544 < (_e545 + _e503));
}
let _e556 = phi_1897_;
phi_5672_ = _e525;
if _e556 {
let _e557 = hs[0u];
let _e558 = (_e557 * 20f);
let _e560 = chMv[0u];
let _e562 = chMv[1u];
let _e569 = (_e525 + ((((_e560 * sin((_e562 + _e558))) * _e544) * _e544) * 3f));
let _e574 = (vec2<f32>(_e569, ((_e544 - _e545) * 1.45f)) / vec2(_e503));
q_1 = _e574;
let _e575 = (_e551 / _e503);
let _e578 = q_1[0u];
let _e584 = q_1[1u];
let _e596 = q_1[1u];
let _e597 = q_1[0u];
let _e602 = ((1f - smoothstep((1f - _e575), (1f + _e575), (length(_e574) + ((0.16f * sin(((_e578 * 11f) + _e558))) * cos(((_e584 * 9f) + _e558)))))) * smoothstep((-0.75f - _e575), (-0.75f + _e575), (_e596 + (0.3f * abs(_e597)))));
let _e603 = (0.0035f * _e512);
let _e604 = (_e551 * 0.3f);
let _e607 = abs(_e569);
let _e613 = step(_e544, _e545);
let _e617 = (_e512 * 0.06f);
let _e629 = max(_e602, max((((1f - smoothstep((_e603 - _e604), (_e603 + _e551), _e607)) * clamp((_e512 * 3f), 0f, 1f)) * _e613), (((1f - smoothstep((0.0025f - _e604), (0.0025f + _e551), abs((_e607 - (max((_e544 - _e617), 0f) * 0.75f))))) * step(_e617, _e544)) * _e613)));
let _e630 = hs[1u];
let _e635 = ((_e574 * 5f) + vec2(_e558));
param_20 = floor(_e635);
let _e637 = hash21_f((&param_20));
param_21 = _e635;
let _e638 = noise_f((&param_21));
let _e645 = q_1[0u];
let _e648 = q_1[1u];
let _e655 = res;
let _e658 = res[3u];
let _e662 = mix(_e655.xyz, (mix(vec3<f32>(0.2f, 0.13f, 0.06f), (mix(vec3<f32>(0.5f, 0.33f, 0.1f), vec3<f32>(0.42f, 0.36f, 0.17f), vec3(_e630)) * (0.55f + (0.75f * mix(_e637, _e638, _e463)))), vec3(_e602)) * (0.75f + (0.45f * clamp(((0.5f - (0.5f * _e645)) + (0.5f * _e648)), 0f, 1f)))), vec3(select(1f, _e629, (_e658 > 0f))));
let _e663 = res[3u];
res = vec4<f32>(_e662.x, _e662.y, _e662.z, max(_e629, _e663));
phi_5672_ = _e569;
}
let _e670 = phi_5672_;
local_1 = _e670;
continue;
} else {
break;
}
continuing {
let _e713 = local_1;
phi_5666_ = _e713;
phi_5657_ = false;
}
}
let _e671 = D;
g = (((_e455 + step(vec2<f32>(0f, 0f), (_e671 * _e437))) - _e425) / _e671);
if (_e437 > 0f) {
let _e679 = g[0u];
let _e681 = g[1u];
phi_5658_ = min(_e679, _e681);
} else {
let _e684 = g[0u];
let _e686 = g[1u];
phi_5658_ = max(_e684, _e686);
}
let _e689 = phi_5658_;
let _e691 = (_e689 + (_e437 * 0.001f));
let _e692 = (*n);
let _e694 = (*f_1);
let _e696 = ((_e691 < _e692) || (_e691 > _e694));
local = _e691;
phi_2147_ = _e696;
if !(_e696) {
let _e699 = res[3u];
phi_2147_ = (_e699 > 0.95f);
}
let _e702 = phi_2147_;
if _e702 {
break;
}
continue;
} else {
break;
}
continuing {
let _e708 = local;
phi_5655_ = _e708;
phi_5654_ = (_e450 + 1i);
}
}
let _e704 = res;
return _e704;
}
fn chBox_f(o_1: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec2<f32> {
var n2_: vec2<f32>;
var f2_: vec2<f32>;
var ri: vec2<f32>;
var ro: vec2<f32>;
var phi_5652_: vec3<f32>;
var phi_5653_: vec3<f32>;
let _e412 = chHy;
let _e414 = (*o_1);
(*o_1) = (_e414 - vec3<f32>(0.36f, _e412, -0.27f));
let _e416 = (*d_1);
let _e421 = (*d_1);
let _e423 = (_e421.xz + (step(abs(_e416.xz), vec2<f32>(0.0001f, 0.0001f)) * 0.0002f));
(*d_1)[0u] = _e423.x;
(*d_1)[2u] = _e423.y;
let _e428 = (*d_1);
let _e430 = (vec2<f32>(1f, 1f) / _e428.xz);
let _e431 = (*o_1);
let _e434 = (-(_e431.xz) * _e430);
let _e436 = (abs(_e430) * vec2<f32>(0.064f, 0.044f));
n2_ = (_e434 - _e436);
f2_ = (_e434 + _e436);
let _e440 = (*d_1)[1u];
let _e442 = (*d_1)[2u];
let _e444 = ((vec2<f32>(0.78f, 0.78f) * _e440) + (vec2<f32>(0.625f, -0.625f) * _e442));
let _e446 = (*o_1)[1u];
let _e450 = (*o_1)[2u];
let _e457 = (_e444 + (step(abs(_e444), vec2<f32>(0.0001f, 0.0001f)) * 0.0002f));
let _e458 = ((vec2((0.098f - (0.78f * _e446))) - (vec2<f32>(0.625f, -0.625f) * _e450)) / _e457);
let _e459 = step(_e457, vec2<f32>(0f, 0f));
ri = mix(vec2<f32>(-100000f, -100000f), _e458, _e459);
ro = mix(_e458, vec2<f32>(100000f, 100000f), _e459);
let _e463 = n2_[0u];
let _e465 = n2_[1u];
let _e468 = ri[0u];
let _e470 = ri[1u];
let _e472 = max(max(_e463, _e465), max(_e468, _e470));
let _e473 = n2_[0u];
if (_e472 == _e473) {
let _e475 = (*d_1)[0u];
phi_5653_ = vec3<f32>(-(sign(_e475)), 0f, 0f);
} else {
let _e479 = n2_[1u];
if (_e472 == _e479) {
let _e481 = (*d_1)[2u];
phi_5652_ = vec3<f32>(0f, 0f, -(sign(_e481)));
} else {
let _e485 = ri[0u];
phi_5652_ = vec3<f32>(0f, 0.78f, select(-0.625f, 0.625f, (_e472 == _e485)));
}
let _e490 = phi_5652_;
phi_5653_ = _e490;
}
let _e492 = phi_5653_;
(*n_1) = _e492;
let _e495 = f2_[0u];
let _e497 = f2_[1u];
let _e500 = ro[0u];
let _e502 = ro[1u];
return vec2<f32>(max(_e472, 0.00001f), min(min(_e495, _e497), min(_e500, _e502)));
}
fn chWall_f(o_2: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var dv: vec3<f32>;
var ov: vec3<f32>;
var w_2: vec2<f32>;
var wq: vec2<f32>;
let _e411 = chM;
let _e412 = (*d_2);
let _e414 = (_e411 * _e412.xz);
let _e416 = (*d_2)[1u];
dv = vec3<f32>(_e414.x, _e414.y, _e416);
let _e420 = chM;
let _e421 = (*o_2);
let _e423 = (_e420 * _e421.xz);
let _e425 = (*o_2)[1u];
ov = vec3<f32>(_e423.x, _e423.y, _e425);
let _e430 = ov[1u];
let _e433 = dv[1u];
let _e435 = ((4.6f - _e430) / max(_e433, 0.05f));
let _e436 = chPx;
let _e437 = (_e435 * _e436);
let _e440 = ov[0u];
let _e442 = dv[0u];
let _e446 = ov[2u];
let _e448 = dv[2u];
let _e451 = vec2<f32>((_e440 + (_e442 * _e435)), (_e446 + (_e448 * _e435)));
w_2 = _e451;
let _e453 = w_2[0u];
let _e456 = w_2[1u];
let _e460 = w_2[0u];
let _e462 = w_2[1u];
let _e468 = w_2[0u];
let _e470 = w_2[1u];
let _e481 = given.uOwn[7i];
let _e485 = chSky;
let _e486 = w_2[1u];
let _e489 = w_2[0u];
let _e493 = chSun;
wq = ((_e451 - vec2<f32>(-1.35f, 2.35f)) * vec2<f32>(1.1764705f, 0.8f));
let _e501 = wq[1u];
let _e509 = wq[0u];
let _e512 = wq[1u];
let _e517 = wq[0u];
let _e519 = wq[0u];
let _e528 = given.uVar;
let _e530 = chSun;
let _e532 = wq[1u];
let _e537 = given.uPad;
return ((mix(vec3<f32>(0.52f, 0.5f, 0.465f), vec3<f32>(0.8f, 0.79f, 0.77f), vec3(max(_e481, 0f))) * ((_e485 * ((0.75f + (0.1f * _e486)) - (0.06f * _e489))) + ((_e493 * 0.3f) * ((smoothstep(-0.25f, 0.25f, ((_e453 - 0.9f) - (0.5f * _e456))) * (1f - smoothstep(-0.2f, 0.2f, ((_e460 - 3.2f) - (0.5f * _e462))))) * (1f - (0.55f * (1f - smoothstep(0.03f, 0.13f, abs(((_e468 - 2.05f) - (0.5f * _e470))))))))))) + (((_e530 * (_e528 * smoothstep((-0.012f - _e437), (_e437 + 0.012f), min((min((1f - abs(_e509)), (1f - abs(_e512))) * 0.9f), (min(abs((fract(((_e501 * 1.5f) + 0.5f)) - 0.5f)), min(abs(_e517), (1f - abs(_e519)))) - 0.05f))))) * (2.6f + (1.1f * _e532))) * (1f + (0.5f * _e537))));
}
fn chNet_f(s: ptr<function, vec2<f32>>) -> f32 {
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
let _e414 = (*s)[1u];
let _e417 = given.uTime;
param_22 = ((_e414 * 0.31f) + (_e417 * 0.04f));
let _e420 = chSn_f((&param_22));
let _e422 = (*s)[0u];
param_23 = ((_e422 * 0.27f) - (_e417 * 0.035f));
let _e426 = chSn_f((&param_23));
let _e429 = (*s);
(*s) = (_e429 + (vec2<f32>(_e420, _e426) * 0.35f));
let _e431 = (*s)[0u];
let _e433 = (*s)[1u];
param_24 = ((_e433 * 0.37f) + (_e417 * 0.05f));
let _e437 = chSn_f((&param_24));
param_25 = ((_e431 * 0.42f) + (0.22f * _e437));
let _e440 = chSn_f((&param_25));
let _e441 = (*s)[1u];
let _e443 = (*s)[0u];
param_26 = ((_e443 * 0.33f) - (_e417 * 0.045f));
let _e447 = chSn_f((&param_26));
let _e450 = (*s)[0u];
let _e451 = (*s)[1u];
param_27 = ((_e450 + _e451) * 0.21f);
let _e454 = chSn_f((&param_27));
param_28 = (((_e441 * 0.45f) - (0.25f * _e447)) + (0.3f * _e454));
let _e457 = chSn_f((&param_28));
let _e462 = clamp((1f - (abs((_e440 + _e457)) * 0.9f)), 0f, 1f);
return ((_e462 * _e462) * _e462);
}
fn chShade_f(P: ptr<function, vec3<f32>>, L: ptr<function, vec3<f32>>) -> f32 {
var m_1: vec2<f32>;
var param_29: vec2<f32>;
var phi_5675_: f32;
var phi_5674_: f32;
var phi_5673_: i32;
var phi_5676_: f32;
var local_2: f32;
var local_3: f32;
let _e410 = (*P)[1u];
let _e411 = chS;
let _e417 = (*L)[1u];
let _e419 = (*L);
phi_5675_ = 1f;
phi_5674_ = (floor(((_e410 / _e411) + 0.02f)) + 1f);
phi_5673_ = 0i;
loop {
let _e425 = phi_5675_;
let _e427 = phi_5674_;
let _e429 = phi_5673_;
let _e430 = chWet;
phi_5676_ = _e425;
if (_e429 < select(4i, 3i, (_e430 > 0.5f))) {
let _e434 = chS;
let _e436 = (*P)[1u];
let _e438 = (*L)[1u];
let _e439 = (((_e427 * _e434) - _e436) / _e438);
let _e440 = (*P);
let _e442 = (*L);
let _e445 = (_e440.xz + (_e442.xz * _e439));
m_1 = _e445;
let _e447 = m_1[0u];
let _e450 = m_1[1u];
let _e453 = (1.25f - max(abs(_e447), abs(_e450)));
let _e454 = chS;
let _e456 = chTop;
if (((_e427 * _e454) > _e456) || (_e453 < -0.02f)) {
phi_5676_ = _e425;
break;
}
let _e460 = chPen;
let _e461 = (_e460 * _e439);
let _e462 = (0.005f + _e461);
param_29 = _e445;
let _e463 = chLand_f((&param_29));
let _e465 = chS;
let _e467 = (_e463 - ((_e427 - 0.5f) * _e465));
let _e473 = (_e425 * (1f - (smoothstep((-0.005f - _e461), _e462, _e467) * smoothstep(-0.01f, 0.01f, _e453))));
local_2 = _e473;
if (_e473 < 0.06f) {
phi_5676_ = _e473;
break;
}
let _e477 = chS;
local_3 = (_e427 + (1f + max(floor((((-(_e467) - _e462) / _e477) * ((0.7f * _e417) / max(length(_e419.xz), 0.05f)))), 0f)));
continue;
} else {
break;
}
continuing {
let _e489 = local_2;
phi_5675_ = _e489;
let _e492 = local_3;
phi_5674_ = _e492;
phi_5673_ = (_e429 + 1i);
}
}
let _e486 = phi_5676_;
return _e486;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e406 = (*k);
(*k) = clamp(_e406, 0f, 4f);
let _e408 = (*k);
let _e410 = i32(floor(_e408));
let _e413 = given.uKind[_e410];
let _e418 = given.uKind[min((_e410 + 1i), 4i)];
let _e419 = (*k);
return mix(_e413, _e418, vec3(fract(_e419)));
}
fn chPaint_f(o_3: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, hit: ptr<function, vec4<f32>>, whole: ptr<function, bool>) -> vec4<f32> {
var g_1: vec2<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var P_1: vec3<f32>;
var param_32: vec2<f32>;
var fw: vec2<f32>;
var pc: vec4<f32>;
var hue: vec3<f32>;
var n_2: vec3<f32>;
var v: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var hx: vec2<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec2<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var phi_5677_: i32;
var phi_5754_: f32;
var phi_5678_: vec3<f32>;
var phi_5679_: f32;
var phi_5680_: vec2<f32>;
var phi_5681_: vec2<f32>;
var phi_5682_: f32;
var phi_5693_: vec3<f32>;
var phi_5694_: vec3<f32>;
var phi_5689_: vec3<f32>;
var phi_5692_: vec3<f32>;
var phi_5688_: vec3<f32>;
var phi_5684_: f32;
var phi_5685_: f32;
var phi_5700_: vec3<f32>;
var phi_5697_: vec3<f32>;
var phi_5695_: f32;
var phi_5712_: f32;
var phi_5701_: vec3<f32>;
var phi_5711_: f32;
var phi_5698_: vec3<f32>;
var phi_3220_: bool;
var phi_5707_: f32;
var phi_5704_: bool;
var phi_5766_: f32;
var phi_5765_: bool;
var local_4: f32;
var phi_5722_: vec3<f32>;
var phi_5713_: bool;
var phi_5714_: f32;
var phi_5715_: f32;
var phi_5719_: vec3<f32>;
var local_5: vec3<f32>;
var phi_5729_: vec3<f32>;
var phi_5724_: f32;
var phi_5725_: f32;
var phi_5734_: f32;
var local_6: f32;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e437 = (*hit)[0u];
let _e439 = (*hit)[1u];
let _e441 = (*hit)[3u];
let _e444 = given.uOwn[2i];
let _e445 = (_e439 - 0.5f);
let _e446 = chS;
let _e449 = (*hit)[2u];
let _e450 = ((_e445 * _e446) + _e449);
g_1 = vec2<f32>(0f, 0f);
if (_e441 > 3.5f) {
let _e452 = (*o_3);
param_30 = _e452;
let _e453 = (*d_3);
param_31 = _e453;
let _e454 = chWall_f((&param_30), (&param_31));
return vec4<f32>(_e454.x, _e454.y, _e454.z, 1f);
}
let _e459 = (*o_3);
let _e460 = (*d_3);
let _e462 = (_e459 + (_e460 * _e437));
P_1 = _e462;
let _e463 = (_e441 > 2.5f);
phi_5677_ = select(0i, 2i, _e463);
loop {
let _e466 = phi_5677_;
if (_e466 < 2i) {
let _e469 = (_e466 == 0i);
param_32 = (_e462.xz + select(vec2<f32>(0f, 0.012f), vec2<f32>(0.012f, 0f), vec2(_e469)));
let _e473 = chLand_f((&param_32));
if _e469 {
g_1[0u] = _e473;
} else {
g_1[1u] = _e473;
}
continue;
} else {
break;
}
continuing {
phi_5677_ = (_e466 + 1i);
}
}
let _e477 = g_1;
g_1 = ((_e477 - vec2(_e450)) * vec2<f32>(83.333336f, 83.333336f));
let _e481 = (*whole);
phi_5754_ = 1f;
if !(_e481) {
let _e483 = (*d_3);
let _e487 = (*d_3)[1u];
let _e490 = (*d_3);
let _e492 = (*d_3);
let _e497 = (_e490.xz / vec2(max(length(_e492.xz), 0.0001f)));
fw = _e497;
let _e498 = (*hit)[2u];
let _e499 = chPx;
let _e501 = g_1;
let _e503 = fw[1u];
let _e506 = fw[0u];
let _e517 = clamp((0.5f + (_e498 / (((_e437 * _e499) * length(vec2<f32>(dot(_e501, vec2<f32>(-(_e503), _e506)), (dot(_e501, _e497) * (length(_e483.xz) / -(_e487)))))) + 0.00001f))), 0f, 1f);
if (_e517 < 0.04f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
phi_5754_ = _e517;
}
let _e520 = phi_5754_;
let _e521 = g_1;
let _e523 = max(length(_e521), 0.04f);
let _e524 = chPc;
pc = _e524;
let _e527 = pc[3u];
let _e530 = (_e524.xyz / vec3(max(_e527, 0.03f)));
hue = _e530;
n_2 = vec3<f32>(0f, 1f, 0f);
let _e531 = (_e441 > 0.5f);
if _e531 {
let _e533 = g_1[0u];
let _e536 = g_1[1u];
n_2 = (vec3<f32>(-(_e533), 0f, -(_e536)) / vec3(_e523));
}
let _e541 = (_e441 > 1.5f);
if _e541 {
let _e543 = P_1[0u];
let _e546 = P_1[2u];
if (abs(_e543) > abs(_e546)) {
let _e549 = P_1[0u];
phi_5678_ = vec3<f32>(sign(_e549), 0f, 0f);
} else {
let _e552 = P_1[2u];
phi_5678_ = vec3<f32>(0f, 0f, sign(_e552));
}
let _e556 = phi_5678_;
n_2 = _e556;
}
let _e557 = chM;
let _e558 = _e462.xz;
v = (_e557 * _e558);
if _e463 {
let _e561 = v[0u];
let _e564 = v[1u];
let _e566 = v[0u];
param_33 = (_e566 * 0.4f);
let _e568 = chSn_f((&param_33));
phi_5681_ = vec2<f32>((_e561 * 1.2f), ((_e564 * 17f) + (2f * _e568)));
} else {
let _e573 = given.uVar;
if ((_e573 < 0.5f) && _e531) {
let _e577 = P_1[0u];
let _e579 = P_1[2u];
phi_5680_ = vec2<f32>(((_e577 - _e579) * 90f), (_e439 * 3.7f));
} else {
if _e531 {
let _e592 = P_1[1u];
phi_5679_ = (_e592 * 70f);
} else {
phi_5679_ = 0f;
}
let _e595 = phi_5679_;
phi_5680_ = ((((_e558 * 62f) + (_e462.zx * vec2<f32>(17f, -17f))) + vec2((_e439 * 7f))) + vec2(_e595));
}
let _e599 = phi_5680_;
phi_5681_ = _e599;
}
let _e601 = phi_5681_;
let _e603 = P_1[1u];
let _e604 = chS;
let _e606 = fract((_e603 / _e604));
param_34 = _e601;
let _e607 = noise_f((&param_34));
let _e609 = given.uVar;
let _e610 = (_e609 < 0.5f);
if _e610 {
phi_5682_ = _e607;
} else {
phi_5682_ = (abs((fract((_e607 * 2.3f)) - 0.5f)) * 2f);
}
let _e617 = phi_5682_;
let _e618 = chPx;
let _e620 = chS;
let _e622 = (*d_3);
let _e623 = n_2;
let _e627 = (((_e437 * _e618) / _e620) / max(abs(dot(_e622, _e623)), 0.04f));
if _e463 {
let _e629 = mix(vec3<f32>(0.27f, 0.235f, 0.195f), vec3<f32>(0.31f, 0.272f, 0.228f), vec3(_e607));
n_2 = vec3<f32>(0f, 1f, 0f);
let _e632 = given.uOwn[7i];
phi_5693_ = _e629;
if (_e632 > 0f) {
phi_5693_ = mix(_e629, (vec3<f32>(0.7f, 0.69f, 0.67f) + vec3((0.1f * _e607))), vec3(max(_e632, 0f)));
}
let _e641 = phi_5693_;
phi_5692_ = _e641;
phi_5688_ = (_e641 * (1f - (0.6f * max(-(_e632), 0f))));
} else {
if _e610 {
let _e649 = vec3(max(-(_e444), 0f));
let _e656 = (mix(mix(vec3<f32>(0.86f, 0.845f, 0.81f), vec3<f32>(0.085f, 0.087f, 0.095f), _e649), vec3<f32>(0.5f, 0.345f, 0.21f), vec3(max(_e444, 0f))) * (0.96f + (0.06f * _e617)));
phi_5694_ = (_e656 * mix(vec3<f32>(0.97f, 0.95f, 0.91f), vec3<f32>(1.5f, 1.45f, 1.4f), _e649));
phi_5689_ = _e656;
} else {
let _e680 = mix(mix((mix(vec3<f32>(0.47f, 0.29f, 0.15f), vec3<f32>(0.6f, 0.4f, 0.22f), vec3(_e617)) * (1f - (0.5f * smoothstep(0.45f, 1f, ((0.65f * _e607) + (0.5f * _e617)))))), (vec3<f32>(0.74f, 0.66f, 0.52f) * (0.9f + (0.15f * _e617))), vec3(max(-(_e444), 0f))), (vec3<f32>(0.2f, 0.105f, 0.055f) * (0.7f + (0.6f * _e607))), vec3(max(_e444, 0f)));
phi_5694_ = (_e680 * 0.85f);
phi_5689_ = _e680;
}
let _e683 = phi_5694_;
let _e685 = phi_5689_;
phi_5692_ = _e683;
phi_5688_ = _e685;
}
let _e687 = phi_5692_;
let _e689 = phi_5688_;
if _e541 {
let _e690 = P_1[1u];
phi_5684_ = _e690;
} else {
let _e691 = chS;
phi_5684_ = (_e445 * _e691);
}
let _e694 = phi_5684_;
let _e697 = clamp(((_e694 * 1.05f) - 0.05f), 0f, 1f);
let _e700 = given.uOwn[7i];
let _e702 = (_e441 < 2.5f);
phi_5700_ = _e689;
phi_5697_ = _e687;
if ((_e700 > 0f) && _e702) {
if _e610 {
phi_5685_ = _e697;
} else {
phi_5685_ = clamp(((_e697 * 1.5f) - 0.25f), 0f, 1f);
}
let _e708 = phi_5685_;
param_35 = (4f * _e708);
let _e710 = kindColour_f((&param_35));
let _e713 = (((_e710 * _e710) * 1.15f) + vec3<f32>(0.01f, 0.01f, 0.01f));
let _e718 = vec3(max(_e700, 0f));
phi_5700_ = mix(_e689, (_e713 * (0.85f + (0.2f * _e617))), _e718);
phi_5697_ = mix(_e687, (_e713 * 1.1f), _e718);
}
let _e723 = phi_5700_;
let _e725 = phi_5697_;
let _e726 = n_2;
let _e727 = chL;
let _e729 = clamp(dot(_e726, _e727), 0f, 1f);
if (_e729 > 0.001f) {
let _e731 = n_2;
param_36 = (_e462 + (_e731 * 0.004f));
let _e734 = chL;
param_37 = _e734;
let _e735 = chShade_f((&param_36), (&param_37));
phi_5695_ = _e735;
} else {
phi_5695_ = 0f;
}
let _e737 = phi_5695_;
if _e463 {
let _e739 = P_1[0u];
let _e742 = P_1[2u];
let _e749 = clamp((1f - (9f * max((max(abs(_e739), abs(_e742)) - 1.25f), 0f))), 0f, 1f);
phi_5711_ = (1f - ((0.45f * _e749) * _e749));
phi_5698_ = _e723;
} else {
if (_e441 < 0.5f) {
let _e755 = chS;
let _e761 = clamp((1f - ((9f * (((_e439 + 0.5f) * _e755) - _e450)) / _e523)), 0f, 1f);
phi_5712_ = (1f - (((0.5f * _e761) * _e761) * _e761));
phi_5701_ = _e723;
} else {
phi_5712_ = (0.6f + (0.4f * smoothstep(0f, 0.5f, _e606)));
phi_5701_ = ((_e725 * (0.93f + (0.14f * _e617))) * (1f - ((0.5f * (1f - smoothstep(0f, (0.14f + _e627), min(_e606, (1f - _e606))))) / (1f + ((3f * _e627) * _e627)))));
}
let _e785 = phi_5712_;
let _e787 = phi_5701_;
phi_5711_ = _e785;
phi_5698_ = _e787;
}
let _e789 = phi_5711_;
let _e791 = phi_5698_;
let _e792 = pc[3u];
let _e794 = chGn;
let _e800 = hue[0u];
let _e802 = hue[1u];
let _e805 = hue[2u];
let _e809 = (_e530 / vec3(max(max(_e800, _e802), max(_e805, 0.05f))));
let _e817 = mix(_e791, ((max(_e791, vec3<f32>(0.25f, 0.25f, 0.25f)) * (_e809 * _e809)) * 1.15f), vec3(((clamp(((_e792 * 1.4f) * _e794), 0f, 1f) * step(_e441, 2.5f)) * select(0.14f, 0.75f, _e531))));
let _e818 = P_1[1u];
let _e821 = chSky;
let _e826 = n_2[1u];
let _e829 = n_2;
let _e831 = chL[0u];
let _e833 = chL[2u];
phi_3220_ = _e610;
if _e610 {
phi_3220_ = ((_e737 * _e729) > 0.02f);
}
let _e842 = phi_3220_;
phi_5707_ = _e737;
phi_5704_ = _e842;
loop {
let _e844 = phi_5707_;
let _e846 = phi_5704_;
local_4 = _e844;
if _e846 {
let _e847 = n_2;
param_38 = (_e462 + (_e847 * 0.003f));
let _e850 = chL;
param_39 = _e850;
let _e851 = chBox_f((&param_38), (&param_39), (&param_40));
hx = _e851;
let _e853 = hx[1u];
let _e855 = hx[0u];
let _e860 = chL;
let _e864 = chL[1u];
param_41 = (_e558 + ((_e860.xz * 0.15f) / vec2(_e864)));
let _e868 = chNear_f((&param_41));
let _e869 = chN;
phi_5766_ = (_e844 * (1f - smoothstep(0f, 0.012f, (_e853 - _e855))));
phi_5765_ = (_e868 < (_e869 + 0.3f));
loop {
let _e873 = phi_5766_;
let _e875 = phi_5765_;
local_6 = _e873;
if _e875 {
let _e876 = chL[1u];
param_42 = _e462;
let _e878 = chL;
param_43 = _e878;
param_44 = (0.17f / _e876);
param_45 = 0f;
param_46 = 0.02f;
let _e879 = chWood_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
local_7 = (_e873 * (1f - (0.85f * _e879.w)));
continue;
} else {
break;
}
continuing {
let _e1122 = local_7;
phi_5766_ = _e1122;
phi_5765_ = false;
}
}
continue;
} else {
break;
}
continuing {
let _e1118 = local_6;
phi_5707_ = _e1118;
phi_5704_ = false;
}
}
let _e884 = chSun;
let _e887 = local_4;
let _e892 = chWet;
phi_5722_ = (_e817 * (((_e884 * _e729) * _e887) + (((_e821 * (0.62f + (0.38f * clamp((_e818 * 1.4285715f), 0f, 1f)))) * ((0.72f + (0.28f * _e826)) + (0.25f * dot(_e829, vec3<f32>(_e831, 0f, _e833))))) * _e789)));
phi_5713_ = (_e892 > 0.5f);
loop {
let _e895 = phi_5722_;
let _e897 = phi_5713_;
local_5 = _e895;
local_9 = _e895;
if _e897 {
param_47 = (_e558 * 7f);
let _e899 = chNet_f((&param_47));
let _e901 = chLv;
let _e902 = P_1[1u];
let _e907 = given.uTexture;
local_8 = (_e895 * (1f + ((((3.5f * _e899) * smoothstep(0f, 0.25f, (_e901 - _e902))) * (0.4f + (0.9f * _e907))) * step(_e441, 0.5f))));
continue;
} else {
break;
}
continuing {
let _e1127 = local_8;
phi_5722_ = _e1127;
phi_5713_ = false;
}
}
let _e1135 = local_9;
phi_5729_ = _e1135;
if ((_e700 < 0f) && _e702) {
param_48 = (4f * _e697);
let _e918 = kindColour_f((&param_48));
let _e920 = mix(vec3<f32>(1.5f, 0.72f, 0.24f), (_e918 * 1.4f), vec3<f32>(0.75f, 0.75f, 0.75f));
let _e924 = chS;
let _e927 = ((((_e439 + 0.5f) * _e924) - _e450) / _e523);
let _e928 = (_e441 < 0.5f);
if _e928 {
phi_5715_ = ((0.3f / (1f + ((260f * _e927) * _e927))) + 0.03f);
} else {
if (_e441 < 1.5f) {
phi_5714_ = (0.55f + (0.6f * (1f - _e606)));
} else {
phi_5714_ = (0.12f + (0.5f * step(0.5f, _e606)));
}
let _e942 = phi_5714_;
phi_5715_ = _e942;
}
let _e944 = phi_5715_;
let _e953 = given.uBands[i32((_e697 * 15f))];
let _e955 = chGn;
let _e959 = given.uLevel;
if _e928 {
phi_5719_ = (_e817 + vec3<f32>(0.15f, 0.15f, 0.15f));
} else {
phi_5719_ = vec3<f32>(1f, 1f, 1f);
}
let _e965 = phi_5719_;
let _e968 = local_5;
phi_5729_ = (_e968 + (((((_e920 * (_e920 * 0.6f)) * max(-(_e700), 0f)) * _e944) * ((0.7f + ((0.55f * _e953) * _e955)) + (0.15f * _e959))) * _e965));
}
let _e971 = phi_5729_;
let _e973 = P_1[0u];
let _e974 = P_1[0u];
let _e977 = P_1[2u];
let _e981 = (_e973 / ((abs(_e974) + abs(_e977)) + 0.0001f));
let _e982 = P_1[2u];
if (_e982 > 0f) {
phi_5724_ = (1f - _e981);
} else {
phi_5724_ = (3f + _e981);
}
let _e987 = phi_5724_;
let _e990 = given.uTime;
let _e993 = fract(((_e987 * 0.25f) - (_e990 * 0.021f)));
let _e994 = (1f - _e993);
let _e995 = (_e994 * _e994);
let _e999 = chS;
let _e1003 = chS;
if _e531 {
let _e1009 = chS;
phi_5725_ = ((1f - _e606) * _e1009);
} else {
phi_5725_ = 0f;
}
let _e1012 = phi_5725_;
let _e1014 = (((abs((_e450 - ((floor((select(0.3f, 0.62f, (_e609 > 0.5f)) / _e999)) + 0.5f) * _e1003))) / _e523) + _e1012) * 70f);
let _e1028 = given.uKind[3i];
let _e1033 = given.uPhrase;
let _e1037 = chGn;
let _e1040 = (_e558 - vec2<f32>(0.36f, -0.27f));
let _e1045 = given.uKeys;
let _e1047 = given.uMic;
let _e1050 = given.uCue;
let _e1060 = chK0_;
if (_e441 < 0.5f) {
let _e1065 = chS;
phi_5734_ = (0.3f * clamp((1f - ((6f * (_e450 - (_e445 * _e1065))) / _e523)), 0f, 1f));
} else {
phi_5734_ = 1f;
}
let _e1074 = phi_5734_;
let _e1078 = given.uKind[4i];
let _e1083 = given.uHits;
let _e1089 = (((_e971 + ((((((_e1028 * _e1028) + vec3<f32>(0.15f, 0.15f, 0.15f)) * (((1f / (1f + ((_e1014 * _e1014) * (1f + _e1014)))) * (0.15f + ((_e995 * _e995) * smoothstep(0f, 0.02f, _e993)))) * step(_e441, 1.5f))) * _e1033) * select(2.6f, 4.5f, _e610)) * _e1037)) + ((((_e817 * vec3<f32>(1.5f, 0.8f, 0.25f)) * (1f - _e609)) * ((_e1045 + _e1047) + (0.5f * _e1050))) * clamp((1f - (22f * dot(_e1040, _e1040))), 0f, 1f))) + ((((((((_e1078 * _e1078) * 0.8f) + vec3<f32>(0.25f, 0.25f, 0.25f)) * _e1083) * _e1083) * (step(abs((_e439 - _e1060)), 0.5f) * _e1074)) * 1.6f) * _e817));
return vec4<f32>(_e1089.x, _e1089.y, _e1089.z, _e520);
}
fn chTrace_f(o_4: ptr<function, vec3<f32>>, d_4: ptr<function, vec3<f32>>, t0_: ptr<function, f32>, t1_: ptr<function, f32>, ty0_: ptr<function, f32>, ho: ptr<function, f32>) -> bool {
var param_49: vec2<f32>;
var phi_5484_: f32;
var phi_5460_: f32;
var phi_5456_: f32;
var phi_5449_: f32;
var phi_5447_: f32;
var phi_5445_: f32;
var phi_5443_: f32;
var phi_5441_: i32;
var phi_5437_: f32;
var phi_5436_: i32;
var phi_5438_: f32;
var phi_5450_: f32;
var phi_5451_: f32;
var phi_5462_: f32;
var phi_5549_: f32;
var phi_5545_: f32;
var phi_5541_: f32;
var phi_5537_: f32;
var phi_1211_: bool;
var phi_1228_: bool;
var phi_5486_: bool;
var phi_5518_: f32;
var phi_1378_: bool;
var phi_1385_: bool;
var phi_1400_: bool;
var phi_5566_: i32;
var phi_5500_: f32;
var phi_5492_: f32;
var phi_1463_: bool;
var phi_5628_: f32;
var phi_5563_: i32;
var phi_5558_: f32;
var phi_5627_: f32;
var phi_5618_: f32;
var phi_5604_: f32;
var phi_5590_: f32;
var phi_5576_: f32;
var phi_5562_: i32;
var phi_5557_: f32;
var phi_5646_: f32;
var phi_5634_: f32;
var phi_5626_: f32;
var phi_5617_: f32;
var phi_5603_: f32;
var phi_5589_: f32;
var phi_5575_: f32;
var phi_5561_: i32;
var phi_5556_: f32;
var phi_5644_: f32;
var phi_5632_: f32;
var phi_5624_: f32;
var phi_5616_: f32;
var phi_5602_: f32;
var phi_5588_: f32;
var phi_5574_: f32;
var phi_5560_: i32;
var phi_5555_: f32;
var phi_5643_: f32;
var phi_5631_: f32;
var phi_5623_: f32;
var phi_5609_: f32;
var phi_5595_: f32;
var phi_5581_: f32;
var phi_5567_: f32;
var phi_5559_: i32;
var phi_5554_: f32;
let _e413 = (*o_4)[1u];
let _e415 = (*d_4)[1u];
let _e416 = (*t0_);
let _e419 = chS;
let _e421 = floor(((_e413 + (_e415 * _e416)) / _e419));
let _e423 = (*t0_);
let _e424 = (*d_4);
let _e427 = (*d_4)[1u];
let _e433 = (*o_4)[1u];
let _e434 = (*d_4)[1u];
let _e435 = (*t1_);
let _e438 = chS;
let _e442 = (*ho);
let _e444 = chS;
phi_5484_ = 0f;
phi_5460_ = 0.5f;
phi_5456_ = _e423;
phi_5449_ = 1f;
phi_5447_ = 0f;
phi_5445_ = 0f;
phi_5443_ = 0f;
phi_5441_ = 0i;
phi_5437_ = (_e421 + 1f);
phi_5436_ = select(0i, 1i, (_e442 < ((_e421 + 0.5f) * _e444)));
loop {
let _e449 = phi_5484_;
let _e451 = phi_5460_;
let _e453 = phi_5456_;
let _e455 = phi_5449_;
let _e457 = phi_5447_;
let _e459 = phi_5445_;
let _e461 = phi_5443_;
let _e463 = phi_5441_;
let _e465 = phi_5437_;
let _e467 = phi_5436_;
if (_e467 < 64i) {
let _e469 = (_e467 == 0i);
if _e469 {
let _e470 = (*t0_);
phi_5438_ = _e470;
} else {
let _e472 = chS;
let _e474 = (*o_4)[1u];
let _e476 = (*d_4)[1u];
phi_5438_ = ((((_e465 - 1f) * _e472) - _e474) / _e476);
}
let _e479 = phi_5438_;
let _e480 = chS;
let _e482 = (*o_4)[1u];
let _e484 = (*d_4)[1u];
let _e485 = (((_e465 * _e480) - _e482) / _e484);
let _e486 = (_e463 > 1i);
if _e486 {
phi_5451_ = _e485;
} else {
if (_e463 > 0i) {
phi_5450_ = (_e461 + (((_e459 - _e461) * _e457) / (_e457 - _e455)));
} else {
let _e493 = (*t1_);
phi_5450_ = min(_e479, _e493);
}
let _e496 = phi_5450_;
phi_5451_ = _e496;
}
let _e498 = phi_5451_;
let _e499 = (_e463 < 0i);
phi_5462_ = _e498;
if _e499 {
phi_5462_ = mix(_e453, _e498, _e451);
}
let _e502 = phi_5462_;
let _e503 = (*o_4);
let _e505 = (*d_4);
param_49 = (_e503.xz + (_e505.xz * _e502));
let _e509 = chLand_f((&param_49));
let _e510 = (_e465 - 0.5f);
let _e511 = chS;
let _e513 = (_e509 - (_e510 * _e511));
if (_e463 > 0i) {
let _e515 = (_e513 > 0f);
if (_e486 && _e515) {
chEd = vec4<f32>(_e485, _e465, _e513, 0f);
return true;
}
if _e515 {
phi_5549_ = _e513;
phi_5545_ = _e457;
phi_5541_ = _e502;
phi_5537_ = _e461;
} else {
phi_5549_ = _e455;
phi_5545_ = min(_e513, -0.00001f);
phi_5541_ = _e459;
phi_5537_ = _e502;
}
let _e520 = phi_5549_;
let _e522 = phi_5545_;
let _e524 = phi_5541_;
let _e526 = phi_5537_;
let _e527 = (_e463 - 1i);
if (_e527 == 0i) {
chEd = vec4<f32>((_e526 + (((_e524 - _e526) * _e522) / (_e522 - _e520))), _e465, 0f, 1f);
return true;
}
phi_5644_ = _e449;
phi_5632_ = _e451;
phi_5624_ = _e453;
phi_5616_ = _e520;
phi_5602_ = _e522;
phi_5588_ = _e524;
phi_5574_ = _e526;
phi_5560_ = _e527;
phi_5555_ = _e465;
} else {
let _e535 = (_e463 == 0i);
let _e536 = (_e467 > 0i);
let _e539 = ((_e535 && _e536) && (_e513 <= 0f));
phi_1211_ = _e539;
if _e539 {
let _e540 = (*ho);
let _e543 = chS;
phi_1211_ = (abs((_e540 - _e509)) < (0.8f * _e543));
}
let _e547 = phi_1211_;
phi_1228_ = _e547;
if _e547 {
let _e548 = (*ho);
let _e552 = chWet;
let _e556 = chS;
phi_1228_ = ((max((_e548 - _e509), 0f) + _e513) > (-(select(0.3f, 0.12f, (_e552 > 0.5f))) * _e556));
}
let _e560 = phi_1228_;
if _e560 {
phi_5646_ = _e509;
phi_5634_ = 0.5f;
phi_5626_ = _e453;
phi_5617_ = _e455;
phi_5603_ = _e457;
phi_5589_ = _e459;
phi_5575_ = _e461;
phi_5561_ = -1i;
phi_5556_ = _e465;
} else {
let _e561 = (_e513 > 0f);
if (_e561 && _e535) {
if _e469 {
let _e563 = (*t0_);
let _e564 = (*ty0_);
chEd = vec4<f32>(_e563, _e465, _e513, _e564);
return true;
}
let _e566 = (*ho);
let _e567 = chS;
phi_5627_ = _e453;
phi_5618_ = _e513;
phi_5604_ = min((_e566 - (_e510 * _e567)), -0.00001f);
phi_5590_ = _e502;
phi_5576_ = _e453;
phi_5562_ = select(1i, 2i, (_e453 < (_e485 - 0.0001f)));
phi_5557_ = _e465;
} else {
if _e536 {
phi_5566_ = _e463;
phi_5500_ = _e513;
phi_5492_ = _e509;
if _e499 {
let _e574 = (*ho);
let _e576 = ((_e574 - _e509) + _e513);
let _e578 = ((_e449 - _e509) + _e513);
let _e579 = (4f * _e513);
let _e582 = ((_e579 - (3f * _e576)) - _e578);
let _e586 = min(((2f * (_e576 + _e578)) - _e579), -0.000001f);
let _e590 = ((_e582 * _e582) - ((4f * _e586) * _e576));
let _e595 = ((_e582 - sqrt(max(_e590, 0f))) / (-2f * _e586));
let _e596 = (_e463 < -1i);
if _e596 {
phi_5486_ = _e561;
} else {
phi_5486_ = (((_e590 > 0f) && (_e595 > 0f)) && (_e595 < 1f));
}
let _e603 = phi_5486_;
if _e603 {
phi_5518_ = _e595;
if _e596 {
phi_5518_ = _e451;
}
let _e605 = phi_5518_;
let _e606 = (*t1_);
chEd = vec4<f32>(max((_e453 + ((min(_e479, _e606) - _e453) * _e605)), _e485), _e465, 0f, 1f);
return true;
}
let _e615 = ((_e463 > -2i) && (_e590 <= 0f));
phi_1378_ = _e615;
if _e615 {
phi_1378_ = (_e582 > (_e586 * -0.198f));
}
let _e620 = phi_1378_;
phi_1385_ = _e620;
if _e620 {
phi_1385_ = (_e582 < (-1.8f * _e586));
}
let _e624 = phi_1385_;
phi_1400_ = _e624;
if _e624 {
let _e629 = chS;
phi_1400_ = ((_e576 - (((0.25f * _e582) * _e582) / _e586)) > (-0.4f * _e629));
}
let _e633 = phi_1400_;
if _e633 {
phi_5643_ = _e449;
phi_5631_ = ((-0.5f * _e582) / _e586);
phi_5623_ = _e453;
phi_5609_ = _e455;
phi_5595_ = _e457;
phi_5581_ = _e459;
phi_5567_ = _e461;
phi_5559_ = -2i;
phi_5554_ = _e465;
continue;
}
phi_5566_ = 0i;
phi_5500_ = _e578;
phi_5492_ = _e449;
}
let _e637 = phi_5566_;
let _e639 = phi_5500_;
let _e641 = phi_5492_;
chEnd = _e641;
let _e642 = (*t1_);
if (_e479 >= _e642) {
return false;
}
let _e644 = (_e465 - 1f);
let _e645 = chS;
let _e646 = (_e639 + _e645);
let _e648 = chPx;
let _e650 = (*ho);
let _e654 = (*d_4)[1u];
let _e659 = (((0.3f * _e479) * _e648) * ((abs((_e641 - _e650)) / max(((_e453 - _e479) * _e654), 0.01f)) + 0.5f));
(*ho) = _e641;
let _e661 = chGz[0u];
let _e662 = (_e661 > 0f);
let _e663 = (_e646 > _e659);
phi_1463_ = _e663;
if !(_e663) {
phi_1463_ = (_e662 && (_e646 > 0f));
}
let _e668 = phi_1463_;
if _e668 {
chEd = vec4<f32>(_e479, _e644, _e646, 0f);
return true;
}
if ((_e646 > -(_e659)) && !(_e662)) {
chGz = vec4<f32>(_e479, _e644, _e646, 0f);
}
let _e676 = chS;
phi_5628_ = _e479;
phi_5563_ = _e637;
phi_5558_ = max((_e644 - max(floor((((-(_e646) / _e676) * (1f / (1f + (1.05f * (length(_e424.xz) / -(_e427)))))) + 0.15f)), 0f)), min(_e644, (floor(((_e433 + (_e434 * _e435)) / _e438)) + 1f)));
} else {
(*ho) = _e509;
phi_5628_ = _e453;
phi_5563_ = _e463;
phi_5558_ = _e465;
}
let _e686 = phi_5628_;
let _e688 = phi_5563_;
let _e690 = phi_5558_;
phi_5627_ = _e686;
phi_5618_ = _e455;
phi_5604_ = _e457;
phi_5590_ = _e459;
phi_5576_ = _e461;
phi_5562_ = _e688;
phi_5557_ = _e690;
}
let _e692 = phi_5627_;
let _e694 = phi_5618_;
let _e696 = phi_5604_;
let _e698 = phi_5590_;
let _e700 = phi_5576_;
let _e702 = phi_5562_;
let _e704 = phi_5557_;
phi_5646_ = _e449;
phi_5634_ = _e451;
phi_5626_ = _e692;
phi_5617_ = _e694;
phi_5603_ = _e696;
phi_5589_ = _e698;
phi_5575_ = _e700;
phi_5561_ = _e702;
phi_5556_ = _e704;
}
let _e706 = phi_5646_;
let _e708 = phi_5634_;
let _e710 = phi_5626_;
let _e712 = phi_5617_;
let _e714 = phi_5603_;
let _e716 = phi_5589_;
let _e718 = phi_5575_;
let _e720 = phi_5561_;
let _e722 = phi_5556_;
phi_5644_ = _e706;
phi_5632_ = _e708;
phi_5624_ = _e710;
phi_5616_ = _e712;
phi_5602_ = _e714;
phi_5588_ = _e716;
phi_5574_ = _e718;
phi_5560_ = _e720;
phi_5555_ = _e722;
}
let _e724 = phi_5644_;
let _e726 = phi_5632_;
let _e728 = phi_5624_;
let _e730 = phi_5616_;
let _e732 = phi_5602_;
let _e734 = phi_5588_;
let _e736 = phi_5574_;
let _e738 = phi_5560_;
let _e740 = phi_5555_;
phi_5643_ = _e724;
phi_5631_ = _e726;
phi_5623_ = _e728;
phi_5609_ = _e730;
phi_5595_ = _e732;
phi_5581_ = _e734;
phi_5567_ = _e736;
phi_5559_ = _e738;
phi_5554_ = _e740;
continue;
} else {
break;
}
continuing {
let _e742 = phi_5643_;
let _e744 = phi_5631_;
let _e746 = phi_5623_;
let _e748 = phi_5609_;
let _e750 = phi_5595_;
let _e752 = phi_5581_;
let _e754 = phi_5567_;
let _e756 = phi_5559_;
let _e758 = phi_5554_;
phi_5484_ = _e742;
phi_5460_ = _e744;
phi_5456_ = _e746;
phi_5449_ = _e748;
phi_5447_ = _e750;
phi_5445_ = _e752;
phi_5443_ = _e754;
phi_5441_ = _e756;
phi_5437_ = _e758;
phi_5436_ = (_e467 + 1i);
}
}
return false;
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var dv_1: vec3<f32>;
var param_50: vec2<f32>;
var o_5: vec3<f32>;
var d_5: vec3<f32>;
var tr: vec3<f32>;
var n2_1: vec2<f32>;
var f2_1: vec2<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var hit_1: vec4<f32>;
var cl: vec4<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec4<f32>;
var param_60: bool;
var P_2: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var b: vec2<f32>;
var n_3: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var P_3: vec3<f32>;
var fe: vec2<f32>;
var w_3: vec4<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var phi_5772_: f32;
var phi_5773_: f32;
var phi_5774_: f32;
var phi_5775_: f32;
var phi_5776_: f32;
var phi_5797_: vec3<f32>;
var phi_5777_: i32;
var phi_5815_: f32;
var phi_5778_: f32;
var phi_5780_: f32;
var phi_4208_: bool;
var phi_4250_: bool;
var phi_5783_: f32;
var phi_5784_: bool;
var phi_5785_: f32;
var phi_5786_: vec4<f32>;
var phi_5789_: bool;
var phi_5817_: f32;
var phi_5791_: vec3<f32>;
var phi_5787_: i32;
var phi_5841_: f32;
var phi_5853_: f32;
var phi_4430_: bool;
var local_10: vec3<f32>;
var phi_5814_: f32;
var phi_5812_: vec3<f32>;
var phi_5813_: f32;
var phi_5811_: vec3<f32>;
var phi_5810_: bool;
var phi_4575_: bool;
var phi_5827_: f32;
var phi_5828_: f32;
var phi_5838_: vec3<f32>;
var phi_5835_: f32;
var phi_5836_: bool;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: vec3<f32>;
let _e443 = given.uVar;
let _e444 = step(0.5f, _e443);
let _e447 = given.uOwn[3i];
let _e450 = given.uOwn[4i];
let _e453 = given.uOwn[1i];
chEnd = 0f;
chHy = 0f;
chWet = 0f;
let _e454 = (_e444 > 0.5f);
chA = select(vec4<f32>(-0.28f, 0.255f, 0.08f, -0.3f), vec4<f32>(0.14f, 0.41f, 0.1f, 0.05f), vec4(_e454));
let _e459 = given.uOwn[0i];
let _e460 = max(_e459, 0f);
let _e462 = max(-(_e459), 0f);
if _e454 {
chQ = mix(vec3<f32>(0.95f, 0.95f, 0.12f), vec3<f32>(1.3f, 0.35f, 1.07f), vec3(_e462));
chB = vec4<f32>(0.6f, 0.04f, (1f - (0.05f * _e460)), (0.68f * _e460));
} else {
chQ = vec3<f32>(1f, (0.9f * _e462), (0.4f * _e462));
let _e476 = (0.8f * _e462);
chB = vec4<f32>(((0.3f + (1.3f * _e462)) - (0.2f * _e460)), 0.1f, ((1f - _e476) - (0.15f * _e460)), _e476);
}
let _e482 = given.uEnergy;
chGn = (0.55f + _e482);
if (_e447 > 0f) {
phi_5772_ = (0.8f * _e447);
} else {
phi_5772_ = (0.3f * _e447);
}
let _e488 = phi_5772_;
chS = (0.05f * (1f + _e488));
chTop = select(1.15f, 1.1f, _e454);
let _e494 = given.uRes[1u];
chPx = (0.6666667f / _e494);
let _e498 = given.uHits;
let _e503 = given.uCue;
chJ = (0.9f * ((4f * _e498) * (1f - _e498)));
let _e509 = chS;
chK0_ = floor(((select(0.38f, 0.7f, _e454) / _e509) + 0.5f));
let _e515 = given.uOwn[5i];
let _e516 = (_e515 > 0f);
chN = (0.5f + (select(0.55f, 1.6f, _e516) * _e515));
let _e521 = given.uTexture;
let _e525 = given.uTime;
chMv = vec2<f32>((0.12f + (0.9f * _e521)), (_e525 * 0.9f));
let _e529 = given.uDrone;
chLv = ((0.56f + (0.05f * _e529)) + (select(0.25f, 0.07f, _e516) * _e515));
let _e536 = given.uLoop;
let _e537 = (6.2831855f * _e536);
let _e548 = (((select(1.22f, 0.62f, _e454) + (0.12f * sin(_e537))) - (0.5f * ((4f * _e503) * (1f - _e503)))) + (0.04f * sin((_e525 * 0.05f))));
let _e551 = (_e453 > 0f);
if _e551 {
phi_5773_ = (0.5f * _e453);
} else {
phi_5773_ = (0.14f * _e453);
}
let _e555 = phi_5773_;
let _e556 = ((0.42f + (0.05f * cos(_e537))) + _e555);
let _e559 = cos(_e556);
let _e565 = normalize(vec3<f32>((-(sin(_e548)) * _e559), sin(_e556), (cos(_e548) * _e559)));
let _e567 = given.uTone;
chPen = (mix(0.1f, 0.03f, _e567) + (0.25f * max(_e453, 0f)));
let _e573 = given.uPad;
chSun = (mix(vec3<f32>(3.3f, 2.95f, 2.45f), vec3<f32>(3.6f, 2.5f, 1.5f), vec3((0.75f * _e573))) * (1f + (0.25f * _e503)));
let _e580 = chSun;
let _e581 = vec3(_e551);
let _e584 = vec3(abs(_e453));
chSun = mix(_e580, select(vec3<f32>(3.4f, 1.35f, 0.5f), vec3<f32>(1.15f, 1.2f, 1.25f), _e581), _e584);
chSky = mix(vec3<f32>(0.5f, 0.57f, 0.68f), select(vec3<f32>(0.16f, 0.2f, 0.36f), vec3<f32>(0.85f, 0.9f, 0.95f), _e581), _e584);
let _e590 = given.uOwn[7i];
let _e592 = max(-(_e590), 0f);
let _e595 = chSun;
chSun = (_e595 * (1f - (0.93f * _e592)));
let _e599 = chSky;
chSky = (_e599 * (1f - (0.84f * _e592)));
let _e603 = given.uOwn[2i];
let _e605 = vec3((_e603 < 0f));
let _e608 = vec3(abs(_e603));
chAbs = mix(vec3<f32>(2.1f, 0.6f, 0.9f), select(vec3<f32>(0.3f, 1.5f, 4f), vec3<f32>(1.5f, 0.5f, 0.3f), _e605), _e608);
chGl = mix(vec3<f32>(0.01f, 0.1f, 0.085f), select(vec3<f32>(0.24f, 0.06f, 0.005f), vec3<f32>(0.1f, 0.22f, 0.3f), _e605), _e608);
let _e614 = given.uTravel;
let _e618 = (select(0.58f, 0.5f, _e454) + (0.07f * sin((_e614 * 0.02f))));
if (_e450 < 0f) {
phi_5774_ = (-0.6f * _e450);
} else {
phi_5774_ = 0f;
}
let _e624 = phi_5774_;
let _e627 = given.uSpace;
let _e629 = (((0.52f - (0.06f * _e450)) + _e624) + (0.03f * _e627));
let _e635 = ((select(2.85f, 2.42f, _e454) + (0.1f * _e627)) - (0.25f * max(_e450, 0f)));
phi_5775_ = _e629;
if (_e450 > 0f) {
phi_5775_ = (_e629 - (0.1f * _e450));
}
let _e640 = phi_5775_;
let _e642 = sin(_e640);
let _e646 = cos(_e640);
let _e649 = vec3<f32>(0f, (select(0.27f, 0.36f, _e454) + (_e635 * _e642)), ((-(_e635) * _e646) + 0.04f));
let _e650 = (*p_4);
dv_1 = normalize(vec3<f32>(_e650.x, _e650.y, 1.5f));
let _e656 = dv_1[1u];
let _e659 = dv_1[2u];
let _e661 = ((_e656 * _e646) - (_e659 * _e642));
let _e662 = dv_1[2u];
let _e664 = dv_1[1u];
let _e666 = ((_e662 * _e646) + (_e664 * _e642));
dv_1[1u] = _e661;
dv_1[2u] = _e666;
let _e668 = cos(_e618);
let _e669 = sin(_e618);
let _e670 = -(_e669);
let _e673 = mat2x2<f32>(vec2<f32>(_e668, _e670), vec2<f32>(_e669, _e668));
chM = mat2x2<f32>(vec2<f32>(_e668, _e669), vec2<f32>(_e670, _e668));
let _e677 = (_e444 < 0.5f);
if _e677 {
let _e678 = chS;
phi_5776_ = ((0.7f * _e678) * _e529);
} else {
phi_5776_ = 0f;
}
let _e682 = phi_5776_;
chFl = _e682;
if _e677 {
param_50 = vec2<f32>(0.36f, -0.27f);
let _e683 = chLand_f((&param_50));
chHy = (_e683 - 0.04f);
}
o_5 = _e649;
let _e685 = dv_1;
d_5 = _e685;
let _e687 = (_e673 * _e649.xz);
o_5[0u] = _e687.x;
o_5[2u] = _e687.y;
let _e693 = (_e673 * _e685.xz);
d_5[0u] = _e693.x;
d_5[2u] = _e693.y;
chL = _e565;
let _e699 = (_e673 * _e565.xz);
chL[0u] = _e699.x;
chL[2u] = _e699.y;
tr = vec3<f32>(1f, 1f, 1f);
phi_5797_ = vec3<f32>(0f, 0f, 0f);
phi_5777_ = 0i;
phi_5815_ = 1000f;
loop {
let _e705 = phi_5797_;
let _e707 = phi_5777_;
let _e709 = phi_5815_;
phi_5814_ = _e709;
phi_5812_ = _e705;
if (_e707 < 2i) {
let _e711 = d_5;
let _e712 = _e711.xz;
let _e715 = (vec2<f32>(1f, 1f) / (abs(_e712) + vec2<f32>(0.00001f, 0.00001f)));
let _e716 = o_5;
let _e720 = (-(_e716.xz) * sign(_e712));
n2_1 = ((_e720 - vec2<f32>(1.25f, 1.25f)) * _e715);
f2_1 = ((_e720 + vec2<f32>(1.25f, 1.25f)) * _e715);
let _e726 = d_5[1u];
let _e727 = min(_e726, -0.02f);
let _e728 = chTop;
let _e730 = o_5[1u];
let _e732 = ((_e728 - _e730) / _e727);
let _e733 = (_e707 > 0i);
if _e733 {
phi_5778_ = 0f;
} else {
let _e735 = n2_1[0u];
let _e737 = n2_1[1u];
phi_5778_ = max(max(_e735, _e737), _e732);
}
let _e741 = phi_5778_;
let _e743 = f2_1[0u];
let _e745 = f2_1[1u];
let _e746 = min(_e743, _e745);
if (_e454 && (_e707 < 1i)) {
let _e749 = chLv;
let _e750 = o_5[1u];
phi_5780_ = ((_e749 - _e750) / _e727);
} else {
phi_5780_ = 1000f;
}
let _e754 = phi_5780_;
let _e755 = (_e741 < _e746);
phi_4208_ = _e755;
if _e755 {
let _e756 = d_5[1u];
phi_4208_ = (_e756 < -0.02f);
}
let _e759 = phi_4208_;
chGz = vec4<f32>(-1f, -1f, -1f, -1f);
phi_5784_ = false;
if _e759 {
if _e733 {
let _e767 = chEnd;
phi_5783_ = _e767;
} else {
let _e769 = n2_1[0u];
let _e770 = (_e769 > _e732);
phi_4250_ = _e770;
if !(_e770) {
let _e773 = n2_1[1u];
phi_4250_ = (_e773 > _e732);
}
let _e776 = phi_4250_;
phi_5783_ = select(0f, 9f, _e776);
}
let _e779 = phi_5783_;
let _e780 = o_5;
param_51 = _e780;
let _e781 = d_5;
param_52 = _e781;
param_53 = (_e741 + 0.0001f);
param_54 = min(_e746, _e754);
param_55 = select(2f, 0f, _e733);
param_56 = _e779;
let _e782 = chTrace_f((&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
phi_5784_ = _e782;
}
let _e784 = phi_5784_;
let _e786 = !(((_e759 && (_e754 < _e746)) && (_e754 > _e741)));
phi_5789_ = _e784;
if (!(_e784) && _e786) {
let _e788 = o_5[1u];
let _e790 = d_5[1u];
let _e792 = (-(_e788) / min(_e790, -0.001f));
let _e793 = chM;
let _e794 = o_5;
let _e796 = d_5;
let _e802 = d_5[1u];
if (_e802 < -0.001f) {
phi_5785_ = (1f - smoothstep(2.32f, 2.38f, (_e793 * (_e794.xz + (_e796.xz * _e792))).y));
} else {
phi_5785_ = 0f;
}
let _e807 = phi_5785_;
if (_e807 > 0.5f) {
phi_5786_ = vec4<f32>(_e792, 0f, 0f, 3f);
} else {
phi_5786_ = vec4<f32>(9f, 0f, 0f, 4f);
}
let _e811 = phi_5786_;
chEd = _e811;
phi_5789_ = true;
}
let _e813 = phi_5789_;
let _e815 = chGz[0u];
phi_5817_ = _e709;
phi_5791_ = _e705;
phi_5787_ = select(1i, 0i, (_e815 > 0f));
loop {
let _e819 = phi_5817_;
let _e821 = phi_5791_;
let _e823 = phi_5787_;
local_13 = _e819;
local_10 = _e821;
local_16 = _e819;
local_17 = _e821;
if (_e823 < select(1i, 2i, _e813)) {
let _e826 = (_e823 > 0i);
let _e827 = chEd;
let _e828 = chGz;
let _e830 = select(_e828, _e827, vec4(_e826));
hit_1 = _e830;
let _e831 = o_5;
param_57 = _e831;
let _e832 = d_5;
param_58 = _e832;
param_59 = _e830;
param_60 = _e826;
let _e833 = chPaint_f((&param_57), (&param_58), (&param_59), (&param_60));
cl = _e833;
if _e733 {
let _e834 = chAbs;
let _e837 = hit_1[0u];
let _e838 = chLv;
let _e839 = o_5[1u];
let _e841 = d_5[1u];
let _e842 = hit_1[0u];
let _e847 = chL[1u];
let _e851 = exp((-(_e834) * (_e837 + (max(((_e838 - _e839) - (_e841 * _e842)), 0f) / _e847))));
let _e852 = cl;
let _e855 = chGl;
let _e858 = ((_e852.xyz * _e851) + (_e855 * (vec3<f32>(1f, 1f, 1f) - _e851)));
cl[0u] = _e858.x;
cl[1u] = _e858.y;
cl[2u] = _e858.z;
}
let _e865 = tr;
let _e867 = cl[3u];
let _e869 = cl;
let _e873 = cl[3u];
tr = (_e865 * (1f - _e873));
let _e876 = cl[3u];
local_15 = (_e821 + ((_e865 * _e867) * _e869.xyz));
phi_5853_ = _e819;
if (_e876 > 0.5f) {
let _e879 = hit_1[3u];
if (_e879 > 3.5f) {
phi_5841_ = 1000f;
} else {
let _e882 = hit_1[0u];
phi_5841_ = _e882;
}
let _e884 = phi_5841_;
phi_5853_ = min(_e819, _e884);
}
let _e887 = phi_5853_;
local_14 = _e887;
continue;
} else {
break;
}
continuing {
let _e1175 = local_14;
phi_5817_ = _e1175;
let _e1178 = local_15;
phi_5791_ = _e1178;
phi_5787_ = (_e823 + 1i);
}
}
let _e889 = (_e813 || _e786);
phi_4430_ = _e889;
if !(_e889) {
let _e892 = tr[0u];
phi_4430_ = (_e892 < 0.01f);
}
let _e895 = phi_4430_;
if _e895 {
let _e1186 = local_16;
phi_5814_ = _e1186;
let _e1189 = local_17;
phi_5812_ = _e1189;
break;
}
let _e896 = o_5;
let _e897 = d_5;
let _e899 = (_e896 + (_e897 * _e754));
P_2 = _e899;
let _e901 = P_2[2u];
let _e904 = P_2[0u];
let _e909 = P_2[0u];
let _e911 = P_2[2u];
let _e916 = normalize(vec3<f32>((0.003f * sin(((_e901 * 5f) + (_e904 * 2f)))), 1f, (0.003f * sin(((_e909 * 6f) - _e911)))));
let _e920 = (1f - clamp(-(dot(_e897, _e916)), 0f, 1f));
let _e925 = (((((0.96f * _e920) * _e920) * _e920) * _e920) * _e920);
let _e927 = tr;
param_61 = _e899;
param_62 = reflect(_e897, _e916);
let _e929 = chWall_f((&param_61), (&param_62));
let _e931 = chSky;
let _e933 = chSun;
let _e936 = chSun;
let _e939 = given.uKeys;
let _e941 = given.uMic;
let _e942 = (_e939 + _e941);
let _e948 = chLv;
let _e949 = chS;
let _e953 = chS;
let _e955 = chEnd;
let _e964 = local_10;
let _e967 = tr;
tr = (_e967 * (0.96f - _e925));
o_5 = _e899;
let _e969 = d_5;
d_5 = refract(_e969, _e916, 0.667f);
chWet = 1f;
let _e971 = chL;
chL = -(refract(-(_e971), vec3<f32>(0f, 1f, 0f), 0.667f));
local_12 = (_e964 + (_e927 * ((_e929 * (0.04f + _e925)) + ((((_e931 * 0.6f) + (_e933 * 0.15f)) * (vec3<f32>(0.5f, 0.5f, 0.5f) + ((_e936 * 2.2f) * _e942))) * (1f - smoothstep(0f, (0.006f + (0.024f * _e942)), abs((((floor((_e948 / _e949)) + 0.5f) * _e953) - _e955))))))));
continue;
} else {
break;
}
continuing {
let _e1159 = local_12;
phi_5797_ = _e1159;
phi_5777_ = (_e707 + 1i);
let _e1163 = local_13;
phi_5815_ = _e1163;
}
}
let _e977 = phi_5814_;
let _e979 = phi_5812_;
phi_5813_ = _e977;
phi_5811_ = _e979;
phi_5810_ = _e677;
loop {
let _e981 = phi_5813_;
let _e983 = phi_5811_;
let _e985 = phi_5810_;
local_11 = _e983;
if _e985 {
let _e986 = o_5;
param_63 = _e986;
let _e987 = d_5;
param_64 = _e987;
let _e988 = chBox_f((&param_63), (&param_64), (&param_65));
let _e989 = param_65;
n_3 = _e989;
b = _e988;
let _e991 = b[0u];
let _e993 = b[1u];
let _e994 = (_e991 < _e993);
phi_4575_ = _e994;
if _e994 {
let _e995 = b[0u];
phi_4575_ = (_e995 < _e981);
}
let _e998 = phi_4575_;
phi_5838_ = _e983;
phi_5835_ = _e981;
if _e998 {
let _e1000 = n_3[1u];
let _e1001 = (_e1000 > 0.1f);
let _e1002 = o_5;
let _e1003 = d_5;
let _e1004 = b[0u];
P_3 = ((_e1002 + (_e1003 * _e1004)) - vec3<f32>(0.36f, 0f, -0.27f));
let _e1011 = n_3[0u];
if (abs(_e1011) > 0.5f) {
let _e1015 = P_3[2u];
phi_5827_ = _e1015;
} else {
let _e1017 = P_3[0u];
phi_5827_ = _e1017;
}
let _e1019 = phi_5827_;
let _e1020 = b[0u];
let _e1021 = chPx;
let _e1022 = (_e1020 * _e1021);
if _e1001 {
phi_5828_ = 0f;
} else {
let _e1029 = P_3[1u];
let _e1030 = chHy;
phi_5828_ = (1f - smoothstep(-(_e1022), _e1022, max((abs((abs(_e1019) - 0.021f)) - 0.008f), (abs(((_e1029 - _e1030) - 0.045f)) - 0.011f))));
}
let _e1039 = phi_5828_;
let _e1040 = chSun;
let _e1041 = chL;
let _e1045 = chSky;
let _e1046 = n_3[1u];
let _e1057 = given.uKeys;
let _e1059 = given.uMic;
let _e1065 = b[1u];
let _e1066 = b[0u];
let _e1068 = chPx;
let _e1075 = b[0u];
phi_5838_ = mix(_e983, (((select(vec3<f32>(0.85f, 0.82f, 0.76f), vec3<f32>(0.62f, 0.075f, 0.04f), vec3(_e1001)) * ((_e1040 * clamp(dot(_e989, _e1041), 0f, 1f)) + (_e1045 * (0.8f + (0.2f * _e1046))))) * (1f - (0.8f * _e1039))) + ((vec3<f32>(3f, 1.7f, 0.6f) * _e1039) * ((_e1057 + _e1059) + (0.8f * _e503)))), vec3(clamp(((_e1065 - _e1066) / ((_e981 * _e1068) * 2f)), 0f, 1f)));
phi_5835_ = _e1075;
}
let _e1077 = phi_5838_;
let _e1079 = phi_5835_;
let _e1080 = o_5;
let _e1081 = _e1080.xz;
let _e1082 = d_5;
let _e1083 = _e1082.xz;
fe = ((vec2<f32>(1.25f, 1.25f) - (_e1081 * sign(_e1083))) / (abs(_e1083) + vec2<f32>(0.00001f, 0.00001f)));
w_3 = vec4<f32>(0f, 0f, 0f, 0f);
let _e1091 = fe[0u];
let _e1093 = fe[1u];
let _e1097 = o_5[1u];
let _e1100 = d_5[1u];
let _e1103 = (_e1081 - vec2<f32>(0.5f, 0.55f));
let _e1106 = max(dot((_e1083 * vec2<f32>(1f, 0.8f)), _e1083), 0.0001f);
let _e1107 = (_e1103 * vec2<f32>(1f, 0.8f));
let _e1108 = dot(_e1107, _e1083);
let _e1111 = chN;
let _e1115 = ((_e1108 * _e1108) - (_e1106 * ((dot(_e1107, _e1103) - _e1111) - 0.06f)));
let _e1117 = sqrt(max(_e1115, 0f));
let _e1120 = min(min(_e1079, min(_e1091, _e1093)), ((_e1117 - _e1108) / _e1106));
let _e1124 = max(((1.05f - _e1097) / min(_e1100, -0.02f)), ((-(_e1108) - _e1117) / _e1106));
let _e1125 = d_5[1u];
local_18 = _e1079;
phi_5836_ = (((_e1125 < -0.02f) && (_e1115 > 0f)) && (_e1120 > _e1124));
loop {
let _e1132 = phi_5836_;
if _e1132 {
let _e1133 = o_5;
param_66 = _e1133;
let _e1134 = d_5;
param_67 = _e1134;
param_68 = _e1120;
param_69 = _e1124;
param_70 = 0f;
let _e1135 = chWood_f((&param_66), (&param_67), (&param_68), (&param_69), (&param_70));
w_3 = _e1135;
continue;
} else {
break;
}
continuing {
phi_5836_ = false;
}
}
let _e1136 = w_3;
let _e1138 = chSun;
let _e1140 = chSky;
let _e1145 = w_3[3u];
local_19 = mix(_e1077, (_e1136.xyz * ((_e1138 * 0.55f) + (_e1140 * 0.8f))), vec3(_e1145));
continue;
} else {
break;
}
continuing {
let _e1192 = local_18;
phi_5813_ = _e1192;
let _e1195 = local_19;
phi_5811_ = _e1195;
phi_5810_ = false;
}
}
let _e1149 = local_11;
param_71 = (_e1149 * 0.82f);
let _e1151 = screenOf_f((&param_71));
return _e1151;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e406 = (*a);
let _e407 = cos(_e406);
let _e408 = (*a);
let _e409 = sin(_e408);
return mat2x2<f32>(vec2<f32>(_e407, -(_e409)), vec2<f32>(_e409, _e407));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_72: f32;
var phi_5855_: f32;
let _e409 = given.uStand[0u];
param_72 = _e409;
let _e410 = rot_f((&param_72));
let _e411 = (*p_5);
(*p_5) = (_e410 * _e411);
let _e415 = given.uBend[0u];
if (_e415 > 1.5f) {
let _e417 = (6.2831855f / _e415);
let _e418 = (*p_5);
let _e419 = length(_e418);
if (_e419 > 0.00001f) {
let _e422 = (*p_5)[1u];
let _e424 = (*p_5)[0u];
phi_5855_ = atan2(_e422, _e424);
} else {
phi_5855_ = 0f;
}
let _e427 = phi_5855_;
let _e434 = abs(((_e427 - (floor((_e427 / _e417)) * _e417)) - (3.1415927f / _e415)));
(*p_5) = (vec2<f32>(cos(_e434), sin(_e434)) * _e419);
}
let _e441 = given.uBend[1u];
let _e443 = (*p_5);
let _e444 = (*p_5);
let _e449 = (*p_5);
(*p_5) = (_e449 * max(0.2f, (1f + ((0.55f * _e441) * dot(_e443, _e444)))));
let _e453 = given.uBend[2u];
let _e456 = (*p_5)[1u];
let _e459 = given.uTime;
let _e463 = (*p_5)[1u];
let _e471 = (*p_5)[0u];
let _e476 = (*p_5)[0u];
let _e485 = (*p_5);
(*p_5) = (_e485 + (vec2<f32>((sin(((_e456 * 9f) + (_e459 * 0.53f))) + (0.6f * sin(((_e463 * 21f) - (_e459 * 0.71f))))), (sin(((_e471 * 8f) - (_e459 * 0.47f))) + (0.6f * sin(((_e476 * 19f) + (_e459 * 0.67f)))))) * (0.02f * _e453)));
let _e487 = (*p_5);
let _e490 = given.uStand[3u];
let _e494 = given.uStand;
return ((_e487 / vec2(_e490)) + _e494.yz);
}
fn main_1() {
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec3<f32>;
var param_76: vec2<f32>;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec2<f32>;
var phi_5410_: vec2<f32>;
var phi_5411_: vec3<f32>;
let _e414 = gl_FragCoord_1[0u];
let _e417 = given.uRes[1u];
let _e419 = gl_FragCoord_1[1u];
let _e421 = gl_FragCoord_1;
let _e426 = vec4<f32>(_e414, (_e417 - _e419), _e421.z, _e421.w).xy;
let _e428 = given.uRes;
let _e432 = ((_e426 - (_e428 * 0.5f)) / vec2(_e417));
let _e434 = given.uSize;
let _e437 = (_e432 / vec2((0.5f + _e434)));
let _e439 = given.uWorld;
let _e440 = (_e439 > 0.5f);
phi_5410_ = _e437;
if _e440 {
param_73 = _e437;
let _e441 = worldStand_f((&param_73));
phi_5410_ = _e441;
}
let _e443 = phi_5410_;
param_74 = _e443;
let _e444 = render_f((&param_74));
let _e445 = max(_e444, vec3<f32>(0f, 0f, 0f));
phi_5411_ = _e445;
if _e440 {
param_75 = _e445;
param_76 = _e432;
let _e446 = worldColour_f((&param_75), (&param_76));
phi_5411_ = _e446;
}
let _e448 = phi_5411_;
param_77 = _e448;
let _e450 = given.uHue;
param_78 = _e450;
let _e451 = hueShift_f((&param_77), (&param_78));
param_79 = _e451;
let _e452 = grade_f((&param_79));
let _e454 = given.uTime;
param_80 = (_e426 + vec2((fract(_e454) * 91.7f)));
let _e459 = hash21_f((&param_80));
let _e464 = clamp((_e452 + vec3(((_e459 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e464.x, _e464.y, _e464.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
