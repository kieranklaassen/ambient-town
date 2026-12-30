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
var<private> dtPx: f32;
var<private> dtL: vec3<f32>;
var<private> dtMouth: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> dtOval: vec3<f32>;
var<private> dtAir: vec3<f32>;
var<private> dtSun: vec3<f32>;
var<private> dtMud: vec3<f32>;
var<private> dtLush: f32;
var<private> dtCold: f32;
var<private> dtMany: f32;
var<private> dtLift: f32;
var<private> dtDay: f32;
var<private> dtNight: f32;
var<private> dtS: vec2<f32>;
var<private> dtTan: f32;
var<private> dtHigh: f32;
var<private> dtLowC: vec3<f32>;
var<private> dtHighC: vec3<f32>;
var<private> dtEye: f32;
var<private> dtHor: f32;
var<private> dtNow: f32;
var<private> dtTall: f32;
var<private> dtCov: f32;
var<private> dtQ: vec3<f32>;
var<private> dtC: vec2<f32>;
var<private> dtR: f32;
var<private> dtOwn: f32;
var<private> dtMain: f32;
var<private> dtMir: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e472 = (*p);
(*p) = fract((_e472 * vec2<f32>(105.354f, 406.228f)));
let _e475 = (*p);
let _e476 = (*p);
let _e479 = (*p);
(*p) = (_e479 + vec2(dot(_e475, (_e476 + vec2<f32>(47.04f, 47.04f)))));
let _e483 = (*p)[0u];
let _e485 = (*p)[1u];
return fract((_e483 * _e485));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e472 = (*c);
let _e480 = (*c)[2u];
let _e484 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e472.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e484)) * _e480);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e474 = (*c_1);
let _e479 = (*c_1);
let _e485 = (*c_1)[2u];
let _e487 = (*c_1)[1u];
let _e490 = mix(vec4<f32>(_e474.z, _e474.y, -1f, 0.6666667f), vec4<f32>(_e479.y, _e479.z, 0f, -0.33333334f), vec4(step(_e485, _e487)));
q = _e490;
let _e493 = (*c_1)[0u];
let _e498 = (*c_1)[0u];
let _e503 = q[0u];
let _e504 = (*c_1)[0u];
r = mix(vec4<f32>(_e490.x, _e490.y, _e490.w, _e493), vec4<f32>(_e498, _e490.y, _e490.z, _e490.x), vec4(step(_e503, _e504)));
let _e509 = r[0u];
let _e511 = r[3u];
let _e513 = r[1u];
let _e515 = (_e509 - min(_e511, _e513));
let _e517 = r[2u];
let _e518 = r[3u];
let _e519 = r[1u];
let _e526 = r[0u];
let _e529 = r[0u];
return vec3<f32>(abs((_e517 + ((_e518 - _e519) / ((6f * _e515) + 0.000001f)))), (_e515 / (_e526 + 0.000001f)), _e529);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6119_: bool;
let _e476 = given.uCalm;
let _e477 = (_e476 <= 0f);
phi_6119_ = _e477;
if _e477 {
let _e479 = given.uPull;
phi_6119_ = (_e479 <= 0f);
}
let _e482 = phi_6119_;
if _e482 {
let _e483 = (*c_2);
return _e483;
}
let _e484 = (*c_2);
param = _e484;
let _e485 = gradeToHsv_f((&param));
h = _e485;
let _e487 = given.uArcMid;
let _e489 = given.uArcWide;
let _e491 = h[0u];
let _e499 = h[1u];
let _e502 = h[2u];
param_1 = vec3<f32>(fract((_e487 + (_e489 * sin((6.2831855f * (_e491 - 0.32f)))))), (_e499 * 0.9f), _e502);
let _e504 = gradeToRgb_f((&param_1));
let _e505 = (*c_2);
let _e507 = given.uPull;
(*c_2) = mix(_e505, _e504, vec3(_e507));
let _e510 = (*c_2);
let _e512 = (*c_2);
(*c_2) = mix(_e512, vec3(dot(_e510, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e476));
let _e516 = min(_e476, 0.5f);
let _e517 = (*c_2);
return ((_e517 * (1f - (0.2f * _e516))) + vec3((0.024f * _e516)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e473 = (*turn);
let _e474 = (_e473 * 6.2831855f);
let _e475 = cos(_e474);
let _e476 = (*c_3);
let _e478 = (*c_3);
let _e483 = (*c_3);
return (((_e476 * _e475) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e478) * sin(_e474))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e483)) * (1f - _e475)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e472 = (*c_4);
return dot(_e472, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6469_: f32;
var phi_6470_: vec3<f32>;
var phi_6471_: f32;
let _e476 = (*c_5);
let _e480 = given.uTouch[0u];
(*c_5) = (min(_e476, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e480)));
let _e484 = (*c_5);
let _e487 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e484, vec3((1f + (select(1.1f, 0.7f, (_e487 < 0f)) * _e487)))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_2 = _e495;
let _e496 = worldLight_f((&param_2));
let _e499 = given.uTouch[3u];
phi_6469_ = _e496;
if (_e499 > 0f) {
let _e501 = (*c_5);
(*c_5) = max((_e501 + vec3((_e499 * (1f - (2f * min(_e496, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e509 = (*c_5);
param_3 = _e509;
let _e510 = worldLight_f((&param_3));
phi_6469_ = _e510;
}
let _e512 = phi_6469_;
let _e514 = given.uToned;
if (_e514 > 0f) {
let _e516 = clamp(_e512, 0f, 1f);
if (_e516 < 0.5f) {
let _e520 = given.uTones[0i];
let _e523 = given.uTones[1i];
phi_6470_ = mix(_e520, _e523, vec3(smoothstep(0f, 0.5f, _e516)));
} else {
let _e529 = given.uTones[1i];
let _e532 = given.uTones[2i];
phi_6470_ = mix(_e529, _e532, vec3(smoothstep(0.5f, 1f, _e516)));
}
let _e537 = phi_6470_;
let _e538 = (*c_5);
(*c_5) = mix(_e538, _e537, vec3(_e514));
}
let _e541 = (*c_5);
param_4 = _e541;
let _e542 = worldLight_f((&param_4));
let _e544 = (*c_5);
let _e547 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e542), _e544, vec3((1f + (select(1.2f, 1f, (_e547 < 0f)) * _e547)))), vec3<f32>(0f, 0f, 0f));
let _e557 = given.uMist[3u];
if (_e557 > 0f) {
let _e560 = (*p_1)[1u];
let _e562 = clamp((0.5f + _e560), 0f, 1f);
let _e564 = given.uMistFrom;
if (_e564 < 0f) {
phi_6471_ = mix(1f, (1f - _e562), -(_e564));
} else {
phi_6471_ = mix(1f, _e562, _e564);
}
let _e571 = phi_6471_;
let _e572 = (*c_5);
let _e574 = given.uMist;
(*c_5) = mix(_e572, _e574.xyz, vec3(clamp((_e557 * mix(1f, (1.4f * _e571), abs(_e564))), 0f, 1f)));
}
let _e583 = (*c_5);
let _e585 = given.uEdge;
let _e586 = (*p_1);
return (_e583 * (1f - (_e585 * smoothstep(0.3f, 1.05f, length((_e586 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e472 = (*light);
(*light) = max(_e472, vec3<f32>(0f, 0f, 0f));
let _e474 = (*light);
let _e475 = (*light);
let _e479 = (*light);
(*light) = ((_e474 * (vec3<f32>(1f, 1f, 1f) + (_e475 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e479));
let _e482 = (*light);
return pow(_e482, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn dtDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e474 = (*a);
let _e475 = (*b);
let _e476 = (*x);
return (1f - smoothstep(_e474, _e475, _e476));
}
fn dtIn_f(w: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e476 = (*w);
param_5 = -(_e476);
let _e478 = (*w);
param_6 = _e478;
let _e479 = (*d);
param_7 = _e479;
let _e480 = dtDn_f((&param_5), (&param_6), (&param_7));
return _e480;
}
fn dtFly_f(q_1: ptr<function, vec2<f32>>, hd: ptr<function, vec2<f32>>, size: ptr<function, f32>, span: ptr<function, f32>) -> vec2<f32> {
var param_8: f32;
var param_9: f32;
let _e477 = (*hd);
let _e480 = (*hd);
(*hd) = (_e480 / vec2(max(length(_e477), 0.001f)));
let _e483 = (*q_1);
let _e484 = (*hd);
let _e486 = (*q_1);
let _e488 = (*hd)[1u];
let _e491 = (*hd)[0u];
let _e495 = (*size);
(*q_1) = (vec2<f32>(dot(_e483, _e484), dot(_e486, vec2<f32>(-(_e488), _e491))) / vec2(_e495));
let _e499 = (*q_1)[1u];
let _e501 = (*span);
let _e502 = (abs(_e499) / _e501);
let _e503 = (*q_1);
let _e509 = (*q_1)[0u];
let _e521 = (*q_1)[0u];
let _e527 = (*q_1)[1u];
let _e529 = (*q_1)[0u];
let _e533 = (*q_1)[0u];
let _e535 = (*q_1)[0u];
let _e539 = dtPx;
let _e541 = (*size);
param_8 = ((1.2f * _e539) / _e541);
param_9 = min(((length((_e503 * vec2<f32>(2f, 7.692308f))) - 1f) * 0.2f), min(max(max((((_e509 - 0.3f) - (0.12f * _e502)) + ((0.75f * _e502) * _e502)), ((((0.34f * _e502) - ((0.55f * _e502) * _e502)) - 0.22f) - _e521)), ((_e502 - 1f) * 0.5f)), max(((abs(_e527) + (0.34f * _e529)) + 0.07f), max((_e533 + 0.3f), (-0.82f - _e535)))));
let _e545 = dtIn_f((&param_8), (&param_9));
return vec2<f32>(_e545, smoothstep(0.1f, 0.5f, _e502));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e472 = (*a_1);
let _e473 = cos(_e472);
let _e474 = (*a_1);
let _e475 = sin(_e474);
return mat2x2<f32>(vec2<f32>(_e473, -(_e475)), vec2<f32>(_e475, _e473));
}
fn dtWheel_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_2: vec2<f32>;
var param_10: f32;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var fl: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var phi_6440_: i32;
var phi_6453_: f32;
var phi_6451_: f32;
var phi_6449_: vec2<f32>;
var phi_6445_: f32;
var phi_6443_: vec2<f32>;
var phi_6452_: f32;
var phi_6450_: f32;
var phi_6448_: vec2<f32>;
var phi_6446_: f32;
var phi_6444_: f32;
var phi_6442_: vec2<f32>;
param_10 = -0.16f;
let _e484 = rot_f((&param_10));
let _e485 = (*p_2);
let _e487 = given.uTime;
let _e492 = dtLift;
let _e497 = (_e484 * (_e485 - vec2<f32>((0.1f + (0.03f * sin((_e487 * 0.031f)))), (0.23f + (0.05f * _e492)))));
q_2 = _e497;
phi_6440_ = 0i;
loop {
let _e499 = phi_6440_;
if (_e499 < 8i) {
let _e501 = f32(_e499);
let _e504 = dtLift;
let _e510 = dtLift;
let _e512 = ((0.3f + (0.03f * _e501)) + (0.1f * _e510));
let _e514 = (17f + (3f * _e501));
let _e517 = ((_e487 * 0.04f) + (_e501 * 0.8f));
let _e519 = q_2[1u];
let _e522 = q_2[0u];
let _e529 = floor((fract(((atan2((_e519 / _e512), (_e522 + 0.00001f)) - _e517) * 0.15915494f)) * _e514));
param_11 = vec2<f32>(_e529, (_e501 + 4f));
let _e532 = hash21_f((&param_11));
let _e538 = (((((_e529 + 0.3f) + (0.4f * _e532)) / _e514) * 6.2831855f) + _e517);
let _e539 = sin(_e538);
let _e547 = dtMany;
let _e555 = fract((_e487 * 0.03f));
let _e557 = cos(_e538);
phi_6453_ = smoothstep(0f, 0.15f, ((0.55f + (0.55f * _e547)) - fract((_e532 * 73f))));
phi_6451_ = _e538;
phi_6449_ = vec2<f32>(-(_e539), (_e557 * _e512));
phi_6445_ = ((0.013f - (0.004f * _e539)) * (0.8f + (0.4f * fract((_e532 * 17.3f)))));
phi_6443_ = (_e497 - (vec2<f32>(_e557, (_e539 * _e512)) * (((0.2f + (0.052f * _e501)) * (1f + (0.2f * _e504))) + (0.05f * (fract((_e532 * 29f)) - 0.5f)))));
if (_e499 == 5i) {
let _e570 = (_e555 * 22f);
let _e571 = sin(_e570);
let _e573 = cos(_e570);
let _e577 = (*p_2);
let _e587 = given.uPhrase;
param_12 = 0.9f;
param_13 = 1f;
param_14 = _e555;
let _e591 = dtDn_f((&param_12), (&param_13), (&param_14));
phi_6453_ = ((smoothstep(0.02f, 0.4f, _e587) * smoothstep(0f, 0.1f, _e555)) * _e591);
phi_6451_ = _e570;
phi_6449_ = vec2<f32>(-(_e571), ((0.4f * _e573) + 0.2f));
phi_6445_ = 0.034f;
phi_6443_ = (_e577 - vec2<f32>((-0.2f + (0.09f * _e573)), (((0.45f * _e555) + (0.03f * _e571)) - 0.02f)));
}
let _e594 = phi_6453_;
let _e596 = phi_6451_;
let _e598 = phi_6449_;
let _e600 = phi_6445_;
let _e602 = phi_6443_;
phi_6452_ = _e594;
phi_6450_ = _e596;
phi_6448_ = _e598;
phi_6446_ = _e532;
phi_6444_ = _e600;
phi_6442_ = _e602;
if (_e499 > 5i) {
let _e604 = (_e501 - 6f);
let _e609 = vec2<f32>((-0.8f - (0.3f * _e604)), (0.5f - (0.4f * _e604)));
let _e610 = (*p_2);
let _e613 = given.uHits;
phi_6452_ = smoothstep(0f, 0.35f, _e613);
phi_6450_ = 1.2f;
phi_6448_ = _e609;
phi_6446_ = _e604;
phi_6444_ = 0.026f;
phi_6442_ = ((_e610 - vec2<f32>(0.3f, 0.06f)) - (_e609 * (0.46f - (0.4f * _e613))));
}
let _e620 = phi_6452_;
let _e622 = phi_6450_;
let _e624 = phi_6448_;
let _e626 = phi_6446_;
let _e628 = phi_6444_;
let _e630 = phi_6442_;
if (dot(_e630, _e630) < ((_e628 * _e628) * 1.4f)) {
param_15 = _e630;
param_16 = _e624;
param_17 = _e628;
param_18 = (0.6f + (0.2f * sin(((_e487 * 4f) + (_e626 * 60f)))));
let _e641 = dtFly_f((&param_15), (&param_16), (&param_17), (&param_18));
fl = _e641;
let _e642 = (*col);
let _e643 = dtAir;
let _e645 = dtSun;
let _e647 = given.uPhrase;
let _e650 = dtAir;
let _e657 = fl[1u];
let _e664 = fl[0u];
(*col) = mix(_e642, mix((_e643 * vec3<f32>(0.4f, 0.42f, 0.5f)), ((_e645 * (1.5f + _e647)) + (_e650 * 0.5f)), vec3(smoothstep(-0.3f, 0.6f, ((sin((_e622 + 0.9f)) * 0.8f) + (0.25f * _e657))))), vec3((_e664 * _e620)));
}
continue;
} else {
break;
}
continuing {
phi_6440_ = (_e499 + 1i);
}
}
let _e669 = (*col);
return _e669;
}
fn dtHaze_f(col_1: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> vec3<f32> {
let _e473 = dtAir;
let _e474 = (*col_1);
let _e475 = (*z);
let _e478 = given.uSpace;
let _e482 = given.uTexture;
return mix(_e473, _e474, vec3(exp((-(_e475) * ((0.003f + (0.004f * _e478)) + (0.005f * _e482))))));
}
fn dtSky_f(x_1: ptr<function, f32>, up: ptr<function, f32>) -> vec3<f32> {
let _e473 = (*x_1);
let _e476 = (*up);
let _e482 = exp((-1.3f * length(vec2<f32>(((0.8f * _e473) - 0.84f), ((1.6f * _e476) - 0.16f)))));
let _e483 = dtLowC;
let _e484 = dtHighC;
let _e485 = (*up);
let _e491 = dtSun;
let _e494 = given.uPad;
let _e498 = given.uLevel;
let _e502 = given.uMic;
return (mix(_e483, _e484, vec3(smoothstep(-0.02f, 0.5f, (_e485 - (0.25f * _e482))))) + ((_e491 * _e482) * (((0.36f + (0.12f * _e494)) + (0.08f * _e498)) + (0.2f * _e502))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_351_: bool;
var phi_358_: bool;
var phi_365_: bool;
let _e473 = (*uv)[0u];
let _e474 = (_e473 < 0f);
phi_351_ = _e474;
if !(_e474) {
let _e476 = (*uv)[0u];
phi_351_ = (_e476 > 1f);
}
let _e479 = phi_351_;
phi_358_ = _e479;
if !(_e479) {
let _e482 = (*uv)[1u];
phi_358_ = (_e482 < 0f);
}
let _e485 = phi_358_;
phi_365_ = _e485;
if !(_e485) {
let _e488 = (*uv)[1u];
phi_365_ = (_e488 > 1f);
}
let _e491 = phi_365_;
if _e491 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e492 = (*uv);
let _e493 = textureSample(uMapT, uMapS, _e492);
return _e493;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e472 = (*n);
return fract((sin((_e472 * 127.1f)) * 43758.547f));
}
fn dtTowerAt_f(i: ptr<function, f32>) -> vec3<f32> {
var param_19: f32;
var param_20: f32;
var phi_6419_: vec3<f32>;
var phi_6420_: vec3<f32>;
var phi_6418_: vec3<f32>;
var phi_6417_: vec3<f32>;
var phi_6416_: vec3<f32>;
let _e476 = given.uOwn[6i];
if (_e476 < 0f) {
let _e478 = (*i);
if (_e478 < 0.5f) {
phi_6420_ = mix(vec3<f32>(-10.8f, 12f, 5f), vec3<f32>(-30f, 14f, 5f), vec3(max(-(_e476), 0f)));
} else {
let _e484 = (*i);
if (_e484 < 1.5f) {
phi_6419_ = mix(vec3<f32>(9.4f, 26f, 5.2f), vec3<f32>(1.6f, 19f, 5.6f), vec3(max(-(_e476), 0f)));
} else {
phi_6419_ = mix(vec3<f32>(-5.2f, 58f, 5f), vec3<f32>(-60f, 70f, 4f), vec3(max(-(_e476), 0f)));
}
let _e495 = phi_6419_;
phi_6420_ = _e495;
}
let _e497 = phi_6420_;
return _e497;
}
let _e498 = (_e476 > 0f);
let _e499 = (*i);
if (_e498 && (_e499 > 1.5f)) {
let _e502 = (*i);
if (_e502 < 2.5f) {
phi_6418_ = vec3<f32>(-5.2f, 58f, 5f);
} else {
let _e504 = (*i);
phi_6418_ = vec3<f32>(-5.2f, (58f + _e504), 0.4f);
}
let _e508 = phi_6418_;
let _e509 = (*i);
param_19 = (_e509 * 3.7f);
let _e511 = hash11_f((&param_19));
let _e513 = (*i);
let _e517 = (*i);
let _e525 = (*i);
let _e528 = (*i);
param_20 = (_e528 + 9f);
let _e530 = hash11_f((&param_20));
return mix(_e508, vec3<f32>((((_e511 - 0.5f) * (14f + (7.6f * _e513))) + (((_e517 - (floor((_e517 / 2f)) * 2f)) - 0.5f) * 16f)), (23f + (5.2f * _e525)), (2.6f + (2.6f * _e530))), vec3(max(_e476, 0f)));
}
if _e498 {
let _e537 = (*i);
if (_e537 < 0.5f) {
phi_6417_ = vec3<f32>(-10.8f, 12f, mix(5f, 4.2f, max(_e476, 0f)));
} else {
let _e542 = max(_e476, 0f);
phi_6417_ = vec3<f32>(mix(9.4f, 7.4f, _e542), 26f, mix(5.2f, 3.6f, _e542));
}
let _e547 = phi_6417_;
return _e547;
}
let _e548 = (*i);
if (_e548 < 0.5f) {
phi_6416_ = vec3<f32>(-10.8f, 12f, 5f);
} else {
let _e550 = (*i);
phi_6416_ = select(vec3<f32>(-5.2f, 58f, 5f), vec3<f32>(9.4f, 26f, 5.2f), vec3((_e550 < 1.5f)));
}
let _e555 = phi_6416_;
return _e555;
}
fn dtSunAt_f(q_3: ptr<function, vec3<f32>>, own: ptr<function, f32>) -> f32 {
var T: vec3<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var phi_6422_: f32;
var phi_6421_: f32;
var phi_6424_: f32;
var local: f32;
var local_1: f32;
phi_6422_ = 1f;
phi_6421_ = 0f;
loop {
let _e480 = phi_6422_;
let _e482 = phi_6421_;
local = _e480;
if (_e482 < 2f) {
param_21 = _e482;
let _e484 = dtTowerAt_f((&param_21));
let _e485 = (*q_3);
let _e490 = (_e484 - vec3<f32>(_e485.x, _e485.y, 0f));
T = _e490;
let _e492 = dtS;
let _e493 = dot(_e490.xy, _e492);
let _e495 = (*q_3)[2u];
let _e496 = dtTan;
let _e498 = (_e495 + (_e493 * _e496));
let _e501 = (0.15f + (0.025f * max(_e493, 0f)));
let _e502 = (*own);
phi_6424_ = _e480;
if (_e482 != _e502) {
let _e505 = T[1u];
let _e507 = dtS[0u];
let _e510 = T[0u];
let _e512 = dtS[1u];
let _e517 = T[2u];
let _e518 = dtHigh;
param_22 = _e501;
param_23 = (abs(((_e505 * _e507) - (_e510 * _e512))) - (_e517 * select(0.5f, 1f, (_e498 < _e518))));
let _e523 = dtIn_f((&param_22), (&param_23));
let _e526 = dtHigh;
param_24 = _e501;
param_25 = (_e498 - (_e526 * 1.4f));
let _e529 = dtIn_f((&param_24), (&param_25));
phi_6424_ = (_e480 * (1f - ((_e523 * smoothstep(0f, 2f, _e493)) * _e529)));
}
let _e534 = phi_6424_;
local_1 = _e534;
continue;
} else {
break;
}
continuing {
let _e540 = local_1;
phi_6422_ = _e540;
phi_6421_ = (_e482 + 1f);
}
}
let _e537 = local;
return _e537;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e477 = (*p_3);
let _e478 = floor(_e477);
let _e479 = (*p_3);
let _e480 = fract(_e479);
f = ((_e480 * _e480) * (vec2<f32>(3f, 3f) - (_e480 * 2f)));
param_26 = _e478;
let _e485 = hash21_f((&param_26));
param_27 = (_e478 + vec2<f32>(1f, 0f));
let _e487 = hash21_f((&param_27));
let _e489 = f[0u];
param_28 = (_e478 + vec2<f32>(0f, 1f));
let _e492 = hash21_f((&param_28));
param_29 = (_e478 + vec2<f32>(1f, 1f));
let _e494 = hash21_f((&param_29));
let _e495 = f[0u];
let _e498 = f[1u];
return mix(mix(_e485, _e487, _e489), mix(_e492, _e494, _e495), _e498);
}
fn dtGround_f(p_4: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var L: vec3<f32>;
var param_32: vec3<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var pc: vec4<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var id: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var nn: vec3<f32>;
var param_56: f32;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: f32;
var phi_6457_: f32;
var phi_6456_: vec3<f32>;
var phi_6460_: vec3<f32>;
var phi_6459_: vec3<f32>;
var phi_6458_: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e507 = dtEye;
let _e509 = (*t);
let _e510 = ((0.9f * _e507) / _e509);
let _e512 = (*p_4)[0u];
let _e513 = (_e512 * _e510);
let _e514 = (_e513 * 1.1111112f);
let _e515 = dtPx;
let _e516 = (_e510 * _e515);
let _e517 = (_e516 * 1.1111112f);
let _e519 = dtEye;
let _e520 = ((_e510 * _e517) / _e519);
let _e521 = (*p_4)[0u];
let _e532 = given.uOwn[7i];
let _e534 = max(-(_e532), 0f);
let _e536 = (clamp((1.3f - (1.6f * max(_e517, (abs(((_e521 * 1.1111112f) - 0.25f)) * _e520)))), 0f, 1f) * (1f - _e534));
let _e543 = (((_e514 - (0.25f * _e510)) * 0.64516133f) + (0.06f * sin((_e510 * 0.35f))));
let _e544 = (6.2831855f * _e543);
let _e546 = (cos(_e544) * _e536);
let _e548 = (_e510 * 2f);
param_30 = vec2<f32>((_e543 * 5f), _e548);
let _e550 = noise_f((&param_30));
param_31 = vec2<f32>((_e543 * 22f), (_e510 * 11f));
let _e554 = noise_f((&param_31));
let _e558 = mix(0.5f, _e554, clamp((1f - (2f * _e520)), 0f, 1f));
let _e560 = dtS[0u];
let _e561 = dtTan;
let _e563 = dtS[1u];
let _e565 = normalize(vec3<f32>(_e560, _e561, _e563));
L = _e565;
let _e571 = (0.5f * _e550);
let _e576 = max(dot(normalize(vec3<f32>(((((sin(_e544) * 0.8f) * _e536) + _e558) - 0.5f), 1f, (_e571 - 0.25f))), _e565), 0f);
param_32 = vec3<f32>(_e514, _e510, 0f);
param_33 = 9f;
let _e578 = dtSunAt_f((&param_32), (&param_33));
let _e579 = (0.5f * _e546);
let _e580 = (0.3f * _e558);
param_34 = vec2<f32>((_e543 * 1.7f), (_e510 * 0.8f));
let _e585 = noise_f((&param_34));
let _e591 = dtLush;
let _e594 = dtCold;
let _e597 = dtMany;
let _e600 = dtMany;
let _e603 = smoothstep(0.42f, 0.6f, (((((((_e579 + _e580) + (0.35f * _e585)) + 0.12f) - (0.75f * _e534)) + (0.7f * _e591)) - (0.6f * _e594)) + (select(0.15f, 0.7f, (_e597 < 0f)) * _e600)));
let _e604 = dtMud;
let _e609 = (mix((_e604 * 0.72f), vec3<f32>(0.2f, 0.15f, 0.11f), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.45f + _e571) + _e580));
phi_6457_ = _e576;
phi_6456_ = _e609;
if (_e532 < 0f) {
let _e617 = vec2<f32>(((_e513 * 0.10000001f) + (0.3f * sin((_e510 * 0.11f)))), (_e510 * 0.13f));
param_35 = _e617;
let _e618 = noise_f((&param_35));
param_36 = (_e617 + vec2<f32>(0.14f, 0f));
let _e620 = noise_f((&param_36));
param_37 = (vec2<f32>(_e514, _e510) * 0.4f);
let _e626 = noise_f((&param_37));
let _e640 = dtMud;
phi_6457_ = mix(_e576, clamp(((0.3f - (2.6f * (_e620 - _e618))) + (0.07f * (sin((((_e513 * 5.555556f) + _e548) + (5f * _e626))) * clamp((1f - (_e516 * 15.555556f)), 0f, 1f)))), 0f, 1f), _e534);
phi_6456_ = mix(_e609, (mix(_e640, vec3<f32>(0.8f, 0.62f, 0.42f), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.85f + (0.3f * _e618))), vec3(_e534));
}
let _e648 = phi_6457_;
let _e650 = phi_6456_;
let _e657 = dtLush;
let _e663 = dtCold;
let _e671 = (*p_4)[0u];
param_38 = vec2<f32>((0.5f + (_e671 * 0.5681818f)), clamp((1.15f - (_e510 * 0.029411765f)), 0f, 1f));
let _e678 = piece_f((&param_38));
let _e681 = given.uOwn[2i];
let _e685 = given.uOwn[3i];
let _e690 = given.uOwn[4i];
let _e695 = given.uOwn[5i];
let _e700 = given.uOwn[6i];
let _e707 = (*p_4)[0u];
let _e712 = (_e678 * (1f - (min((4f * (((((abs(_e681) + abs(_e685)) + abs(_e690)) + abs(_e695)) + abs(_e700)) + abs(_e532))), 1f) * smoothstep(0.6f, 0.88f, abs(_e707)))));
pc = _e712;
let _e713 = dtSun;
let _e717 = dtAir;
let _e722 = _e712.xyz;
let _e725 = pc[3u];
let _e733 = given.uEnergy;
param_39 = -0.93f;
param_40 = max((-0.7f - (_e516 * 0.33333337f)), -0.92f);
param_41 = _e546;
let _e741 = dtDn_f((&param_39), (&param_40), (&param_41));
let _e743 = given.uDrone;
let _e749 = dtMany;
let _e751 = dtCold;
let _e753 = dtLush;
let _e757 = (*t);
let _e761 = (*p_4)[0u];
param_42 = _e761;
param_43 = ((0.4f * _e757) + (0.02f * _e558));
let _e762 = dtSky_f((&param_42), (&param_43));
let _e768 = mix((mix(mix(mix(_e650, (mix(vec3<f32>(0.07f, 0.1f, 0.035f), vec3<f32>(0.26f, 0.27f, 0.09f), vec3(_e558)) * (0.4f + _e550)), vec3(_e603)), vec3<f32>(0.85f, 0.8f, 0.25f), vec3(((_e657 * _e603) * smoothstep(0.6f, 0.7f, _e558)))), vec3<f32>(0.83f, 0.86f, 0.92f), vec3((_e663 * smoothstep(0.1f, 0.4f, ((_e550 + (0.4f * _e546)) + 0.1f))))) * (((((_e713 * 3.4f) * _e648) * _e578) + (_e717 * (0.13f + (0.1f * _e546)))) + ((((_e722 * 0.7f) + (vec3<f32>(1f, 0.68f, 0.36f) * (_e725 * 0.4f))) * (0.4f + (1.1f * _e603))) * (0.5f + _e733)))), (_e762 * (0.25f + (0.45f * _e578))), vec3((((_e741 * smoothstep(0f, 0.6f, ((_e743 + 0.1f) - (0.3f * _e550)))) * clamp((((1f + _e749) - _e751) - _e753), 0f, 1f)) * 0.85f)));
phi_6460_ = _e768;
if (_e532 > 0f) {
let _e770 = dtAir;
let _e773 = dtMir;
let _e774 = (*t);
param_44 = -0.1f;
param_45 = 0.12f;
param_46 = (((_e579 + (0.25f * (_e550 - 0.5f))) + 0.62f) - (1.35f * max(_e532, 0f)));
let _e788 = dtDn_f((&param_44), (&param_45), (&param_46));
phi_6460_ = mix(_e768, mix(((vec3<f32>(0.03f, 0.04f, 0.04f) * _e770) * 3f), _e773, vec3((0.62f + (0.3f * exp((-6f * _e774)))))), vec3(_e788));
}
let _e792 = phi_6460_;
let _e793 = dtEye;
phi_6459_ = _e792;
phi_6458_ = 0f;
loop {
let _e798 = phi_6459_;
let _e800 = phi_6458_;
local_2 = _e798;
if (_e800 < 3f) {
id = vec2<f32>(0f, (floor(((_e510 * (1f - (0.1f / _e793))) * 0.41666666f)) - _e800));
let _e806 = (*p_4)[0u];
let _e810 = id[1u];
id[0u] = floor((((((_e806 * 1.1111112f) - 0.25f) * (_e810 + 0.575f)) * 1.548f) + 0.5f));
let _e817 = id;
param_47 = (_e817 + vec2<f32>(11f, 11f));
let _e819 = hash21_f((&param_47));
let _e820 = id[1u];
let _e823 = fract((_e819 * 31f));
let _e827 = max((((_e820 + 0.4f) + (0.35f * _e823)) * 2.4f), 0.8f);
let _e831 = (0.19f + (0.1f * fract((_e819 * 57f))));
let _e833 = (_e827 / (0.9f * _e831));
let _e835 = dtMany;
param_48 = 0.02f;
param_49 = (((_e819 - 0.53f) - (0.56f * _e835)) + (1.1f * _e534));
let _e840 = dtIn_f((&param_48), (&param_49));
let _e841 = dtEye;
param_50 = 18f;
param_51 = 26f;
param_52 = (_e827 * max((2.3f / _e841), 1f));
let _e845 = dtDn_f((&param_50), (&param_51), (&param_52));
let _e849 = dtCold;
let _e852 = (((_e840 * _e845) * smoothstep(1.2f, 2f, _e827)) * (1f - (0.6f * _e849)));
let _e853 = (*p_4);
let _e854 = id[0u];
let _e863 = dtEye;
let _e870 = dtHor;
let _e873 = (((_e853 - ((vec2<f32>(((1.55f * (_e854 - (0.06f * sin((_e827 * 0.35f))))) + (0.25f * _e827)), ((_e831 * 0.85f) - _e863)) * 0.9f) / vec2(_e827))) - vec2<f32>(0f, _e870)) * _e833);
let _e875 = ((_e873 - vec2<f32>(-1.1f, -0.85f)) * vec2<f32>(0.58823526f, 2.5f));
param_53 = 0.3f;
param_54 = 1f;
param_55 = dot(_e875, _e875);
let _e878 = dtDn_f((&param_53), (&param_54), (&param_55));
let _e888 = vec3<f32>(_e873.x, _e873.y, sqrt(max((1f - dot(_e873, _e873)), 0f)));
nn = _e888;
let _e892 = nn[0u];
let _e894 = nn[2u];
let _e906 = dtCold;
let _e908 = nn[1u];
let _e913 = dtSun;
let _e916 = L[0u];
let _e918 = L[1u];
let _e920 = L[2u];
let _e927 = dtAir;
let _e928 = nn[1u];
let _e933 = pc[3u];
let _e938 = given.uKeys;
let _e945 = nn[2u];
let _e953 = dtPx;
param_56 = (_e953 * _e833);
param_57 = (length(_e873) - 1f);
let _e957 = dtIn_f((&param_56), (&param_57));
local_3 = mix((_e798 * (1f - ((0.6f * _e852) * _e878))), (mix((mix(vec3<f32>(0.8f, 0.55f, 0.18f), vec3<f32>(0.55f, 0.6f, 0.3f), vec3(_e823)) * ((0.8f + (0.1f * cos(((atan2(_e892, (_e894 + 0.001f)) * 11f) + (_e819 * 9f))))) + (0.25f * _e558))), vec3<f32>(0.86f, 0.88f, 0.92f), vec3((_e906 * smoothstep(-0.1f, 0.5f, _e908)))) * (((((_e913 * 4.2f) * max(dot(_e888, vec3<f32>(_e916, _e918, -(_e920))), 0f)) * _e578) + (_e927 * (0.2f + (0.16f * _e928)))) + ((((mix(_e722, (vec3<f32>(1f, 0.68f, 0.36f) * _e933), vec3<f32>(0.45f, 0.45f, 0.45f)) * 1.4f) + ((vec3<f32>(1f, 0.68f, 0.36f) * _e938) * step(0.8f, fract((_e819 * 13f))))) * (0.5f + (0.5f * _e945))) * (0.4f + _e733)))), vec3((_e957 * _e852)));
continue;
} else {
break;
}
continuing {
let _e970 = local_3;
phi_6459_ = _e970;
phi_6458_ = (_e800 + 1f);
}
}
let _e963 = local_2;
param_58 = _e963;
param_59 = _e510;
let _e964 = dtHaze_f((&param_58), (&param_59));
return _e964;
}
fn dtArch_f(c_6: ptr<function, vec2<f32>>, a_2: ptr<function, f32>, b_1: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var phi_6293_: f32;
let _e476 = (*c_6)[1u];
let _e477 = (*s);
if (_e476 > _e477) {
let _e480 = (*c_6)[0u];
let _e481 = (*c_6)[1u];
let _e482 = (*s);
let _e486 = (*a_2);
phi_6293_ = (length(vec2<f32>(_e480, (_e481 - _e482))) - _e486);
} else {
let _e489 = (*c_6)[0u];
let _e491 = (*a_2);
let _e493 = (*b_1);
let _e494 = (*c_6)[1u];
phi_6293_ = max((abs(_e489) - _e491), (_e493 - _e494));
}
let _e498 = phi_6293_;
return _e498;
}
fn dtBrick_f() -> vec3<f32> {
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: vec3<f32>;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: f32;
let _e489 = dtQ[0u];
let _e490 = dtQ[0u];
let _e493 = sqrt((1f - (_e489 * _e490)));
let _e495 = dtQ[2u];
let _e496 = dtQ[0u];
let _e498 = dtR;
let _e499 = (asin(_e496) * _e498);
let _e500 = dtPx;
let _e502 = dtC[1u];
let _e503 = (_e500 * _e502);
let _e504 = (_e503 * 1.1111112f);
let _e505 = dtHigh;
let _e507 = dtQ[0u];
let _e510 = dtS;
let _e512 = max(dot(vec2<f32>(_e507, -(_e493)), _e510), 0f);
let _e514 = dtOwn;
let _e518 = dtQ[1u];
param_60 = vec2<f32>(((_e499 * 1.6f) + (_e514 * 9f)), (_e518 * 2.6f));
let _e521 = noise_f((&param_60));
let _e522 = (_e495 * 16f);
let _e523 = floor(_e522);
let _e524 = dtMain;
let _e526 = abs((_e495 - 0.8f));
param_61 = (_e504 / _e505);
param_62 = (_e526 - 0.085f);
let _e528 = dtIn_f((&param_61), (&param_62));
let _e536 = ((_e499 * 1.25f) + (0.5f * (_e523 - (floor((_e523 / 2f)) * 2f))));
let _e537 = dtMud;
let _e541 = dtQ[1u];
param_63 = vec2<f32>((_e499 * 5f), (_e541 * 0.5f));
let _e544 = noise_f((&param_63));
let _e548 = dtQ[1u];
let _e561 = dtMud;
param_64 = (0.03f + _e504);
param_65 = (abs(((abs((fract((_e499 * 0.9f)) - 0.5f)) + (_e526 * 6f)) - 0.28f)) - 0.05f);
let _e573 = dtIn_f((&param_64), (&param_65));
let _e579 = dtMain;
param_66 = vec2<f32>((fract(_e536) - 0.5f), ((fract(_e522) - 0.5f) * 0.36f));
param_67 = 0.1f;
param_68 = -0.1f;
param_69 = 0.02f;
let _e587 = dtArch_f((&param_66), (&param_67), (&param_68), (&param_69));
param_70 = (0.02f + _e504);
param_71 = _e587;
let _e588 = dtIn_f((&param_70), (&param_71));
param_72 = vec2<f32>(floor(_e536), _e523);
let _e596 = hash21_f((&param_72));
let _e598 = ((((_e579 * _e588) * step(_e523, 10.5f)) * step(1.5f, _e523)) * step(0.45f, _e596));
let _e602 = dtSun;
let _e605 = dtC;
let _e606 = dtQ[1u];
param_73 = vec3<f32>(_e605.x, _e605.y, _e606);
let _e610 = dtOwn;
param_74 = _e610;
let _e611 = dtSunAt_f((&param_73), (&param_74));
let _e613 = dtAir;
let _e625 = given.uBands[i32(clamp(_e523, 0f, 15f))];
let _e627 = dtMain;
let _e634 = given.uEnergy;
param_75 = (((mix(((_e537 * ((0.55f + (0.3f * _e521)) + (0.3f * _e544))) * (1f - ((0.12f * smoothstep(0.35f, 0.5f, abs((fract((_e548 * 3.2f)) - 0.5f)))) * clamp((1f - (_e503 * 5.555556f)), 0f, 1f)))), mix(_e561, vec3<f32>(0.86f, 0.8f, 0.7f), vec3<f32>(0.65f, 0.65f, 0.65f)), vec3(((_e524 * _e528) * (1f - (0.75f * _e573))))) * (1f - (0.8f * _e598))) * ((((_e602 * 5f) * _e512) * _e611) + (_e613 * ((0.07f + (0.1f * _e493)) + (0.06f * _e495))))) + ((((vec3<f32>(1f, 0.45f, 0.12f) * _e625) * _e627) * ((0.55f * _e598) + (0.07f * _e512))) * (0.4f + _e634)));
let _e638 = dtC[1u];
param_76 = _e638;
let _e639 = dtHaze_f((&param_75), (&param_76));
return _e639;
}
fn dtDrum_f(p_5: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, r1_: ptr<function, f32>, h0_: ptr<function, f32>, h1_: ptr<function, f32>, dome: ptr<function, f32>) {
var param_77: f32;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var phi_6433_: f32;
var phi_6429_: f32;
var phi_6427_: f32;
var phi_6425_: i32;
var phi_6435_: f32;
var phi_6431_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e483 = (*p_5)[0u];
let _e485 = (*c_7)[1u];
let _e489 = (*c_7)[0u];
let _e490 = (((_e483 * _e485) * 1.1111112f) - _e489);
let _e491 = (*r0_);
let _e492 = (*r1_);
let _e495 = dtPx;
let _e496 = (*c_7)[1u];
phi_6433_ = f32();
phi_6429_ = f32();
phi_6427_ = (0.5f * (_e491 + _e492));
phi_6425_ = 0i;
loop {
let _e500 = phi_6433_;
let _e502 = phi_6429_;
let _e504 = phi_6427_;
let _e506 = phi_6425_;
local_4 = _e504;
local_5 = _e502;
local_6 = _e502;
local_7 = _e504;
local_8 = _e502;
local_9 = _e500;
if (_e506 < 2i) {
let _e508 = dtEye;
let _e510 = (*p_5)[1u];
let _e511 = dtHor;
let _e514 = (*c_7)[1u];
let _e522 = (_e508 + (((_e510 - _e511) * 1.1111112f) * (_e514 - sqrt(max(((_e504 * _e504) - (_e490 * _e490)), 0f)))));
let _e523 = (*h0_);
let _e525 = (*h1_);
let _e526 = (*h0_);
let _e529 = clamp(((_e522 - _e523) / (_e525 - _e526)), 0f, 1f);
local_10 = _e529;
local_11 = _e522;
phi_6435_ = _e504;
if (_e506 == 0i) {
let _e531 = (*r0_);
let _e532 = (*r1_);
let _e534 = (*r0_);
let _e541 = (*dome);
phi_6435_ = (mix(mix(_e531, _e532, _e529), (_e534 * sqrt((1f - (((_e529 * _e529) * _e529) * _e529)))), _e541) + 0.001f);
}
let _e545 = phi_6435_;
local_12 = _e545;
continue;
} else {
break;
}
continuing {
let _e624 = local_10;
phi_6433_ = _e624;
let _e627 = local_11;
phi_6429_ = _e627;
let _e630 = local_12;
phi_6427_ = _e630;
phi_6425_ = (_e506 + 1i);
}
}
let _e549 = given.uOwn[7i];
phi_6431_ = 0f;
if (_e549 < 0f) {
let _e551 = (*r0_);
let _e554 = dtNow;
let _e557 = (*c_7)[0u];
let _e563 = dtTall;
let _e565 = (*h0_);
param_77 = floor(((((_e490 / max(_e551, 0.1f)) + (_e554 * 3f)) + _e557) * 5f));
let _e567 = hash11_f((&param_77));
let _e570 = (*r0_);
let _e574 = dtNow;
param_78 = vec2<f32>((((_e490 / max(_e570, 0.1f)) * 1.7f) + (_e574 * 5.3f)), 0.5f);
let _e578 = noise_f((&param_78));
phi_6431_ = ((max(-(_e549), 0f) * _e563) * (((step(0.01f, _e565) + (0.1f * _e567)) + (0.55f * _e578)) - 0.1f));
}
let _e584 = phi_6431_;
let _e587 = local_4;
let _e589 = (*h0_);
let _e591 = local_5;
let _e594 = local_6;
let _e596 = (*h1_);
param_79 = ((_e495 * _e496) * 1.1111112f);
param_80 = max((abs(_e490) - _e587), max((_e589 - _e591), ((_e594 + _e584) - _e596)));
let _e600 = dtIn_f((&param_79), (&param_80));
let _e601 = dtCov;
if (_e600 > min(_e601, 0.5f)) {
let _e605 = local_7;
let _e609 = local_8;
let _e611 = local_9;
dtQ = vec3<f32>(clamp((_e490 / _e605), -1f, 1f), _e609, _e611);
let _e613 = (*c_7);
dtC = _e613;
let _e614 = (*r0_);
dtR = _e614;
let _e615 = dtNow;
dtOwn = _e615;
let _e616 = (*h1_);
let _e617 = dtTall;
dtMain = step(_e616, (_e617 * 0.97f));
}
let _e620 = dtCov;
dtCov = max(_e620, _e600);
return;
}
fn dtTower_f(p_6: ptr<function, vec2<f32>>, i_1: ptr<function, f32>) {
var T_1: vec3<f32>;
var param_81: f32;
var param_82: f32;
var rim: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var phi_6438_: f32;
var phi_6439_: f32;
var phi_3831_: bool;
let _e512 = (*i_1);
param_81 = _e512;
let _e513 = dtTowerAt_f((&param_81));
T_1 = _e513;
let _e514 = dtHigh;
let _e517 = given.uOwn[6i];
let _e518 = (_e517 > 0f);
if _e518 {
let _e519 = (*i_1);
if (_e519 < 1.5f) {
let _e521 = (*i_1);
phi_6438_ = (1.1f - (0.2f * _e521));
} else {
let _e524 = (*i_1);
param_82 = ((_e524 * 5.1f) + 2f);
let _e527 = hash11_f((&param_82));
phi_6438_ = (0.65f + (0.6f * _e527));
}
let _e531 = phi_6438_;
phi_6439_ = mix(1f, _e531, max(_e517, 0f));
} else {
phi_6439_ = 1f;
}
let _e535 = phi_6439_;
let _e536 = (_e514 * _e535);
let _e538 = T_1[2u];
let _e541 = given.uOwn[2i];
let _e545 = (_e538 * (0.93f - (0.4f * max(_e541, 0f))));
let _e547 = (*p_6)[0u];
let _e549 = T_1[1u];
let _e553 = T_1[0u];
let _e563 = (0.56f * clamp(floor(((asin(clamp(((((_e547 * _e549) * 1.1111112f) - _e553) / (0.84f * _e545)), -1f, 1f)) * 1.7857143f) + 0.5f)), -2f, 2f));
let _e564 = _e513.xy;
rim = (_e564 + (vec2<f32>(sin(_e563), -(cos(_e563))) * (_e545 * 0.84f)));
let _e573 = rim[1u];
let _e574 = T_1[1u];
let _e577 = rim[0u];
rim[0u] = (_e577 * (_e573 / _e574));
let _e579 = (*i_1);
dtNow = _e579;
dtTall = _e536;
let _e580 = (*i_1);
let _e582 = (_e518 && (_e580 > 2.5f));
phi_3831_ = _e582;
if _e582 {
let _e583 = (*p_6)[0u];
let _e584 = T_1[1u];
let _e587 = T_1[0u];
let _e590 = T_1[2u];
phi_3831_ = (abs((((_e583 * _e584) * 1.1111112f) - _e587)) > (_e590 * 1.1f));
}
let _e594 = phi_3831_;
if _e594 {
return;
}
let _e597 = given.uOwn[7i];
if (_e597 > -0.7f) {
let _e599 = (_e538 * 0.21f);
let _e602 = max(-(_e597), 0f);
let _e606 = (*p_6);
param_83 = _e606;
param_84 = _e564;
param_85 = _e599;
param_86 = _e599;
param_87 = (_e536 * 1.2f);
param_88 = (_e536 * (1.58f - (0.378f * _e602)));
param_89 = 1f;
dtDrum_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
let _e613 = (*p_6);
param_90 = _e613;
param_91 = _e564;
param_92 = (_e545 * 0.57f);
param_93 = (_e545 * 0.54f);
param_94 = (_e536 * 0.8f);
param_95 = (_e536 * (1.34f - (0.2f * _e602)));
param_96 = 0f;
dtDrum_f((&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e614 = (_e538 * 0.085f);
let _e619 = (*p_6);
param_97 = _e619;
let _e620 = rim;
param_98 = _e620;
param_99 = _e614;
param_100 = _e614;
param_101 = (_e536 * 0.9f);
param_102 = (_e536 * (1.22f - (0.31f * _e602)));
param_103 = 1f;
dtDrum_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103));
}
let _e623 = (*p_6);
param_104 = _e623;
param_105 = _e564;
param_106 = _e545;
param_107 = _e545;
param_108 = (_e536 * 0.92f);
param_109 = (_e536 * 1.06f);
param_110 = 0f;
dtDrum_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
let _e626 = (*p_6);
param_111 = _e626;
param_112 = _e564;
param_113 = _e538;
param_114 = (_e545 * 0.97f);
param_115 = 0f;
param_116 = (_e536 * 0.96f);
param_117 = 0f;
dtDrum_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
return;
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_118: vec2<f32>;
var param_119: vec2<f32>;
let _e474 = (*p_7);
param_118 = _e474;
let _e475 = hash21_f((&param_118));
let _e476 = (*p_7);
param_119 = ((_e476 + vec2(_e475)) + vec2<f32>(17.3f, 17.3f));
let _e480 = hash21_f((&param_119));
return vec2<f32>(_e475, _e480);
}
fn dtField_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var hh: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var m: vec2<f32>;
var wp: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec2<f32>;
var phi_6461_: f32;
var phi_6464_: vec3<f32>;
var phi_6462_: f32;
let _e509 = given.uTime;
let _e513 = (0.36f + (0.03f * sin((_e509 * 0.013f))));
let _e516 = given.uOwn[4i];
let _e517 = abs(_e516);
let _e518 = dtDay;
let _e521 = dtNight;
let _e525 = given.uLevel;
let _e529 = given.uPad;
let _e533 = given.uCue;
dtSun = (mix(mix(vec3<f32>(1f, 0.5f, 0.2f), vec3<f32>(1f, 0.92f, 0.78f), vec3(_e518)), vec3<f32>(0.11f, 0.16f, 0.28f), vec3(_e521)) * (((0.95f + (0.12f * _e525)) + (0.12f * _e529)) + (0.3f * _e533)));
let _e537 = dtDay;
let _e540 = dtCold;
let _e544 = dtNight;
dtLowC = mix(mix(mix(vec3<f32>(0.82f, 0.46f, 0.25f), vec3<f32>(0.8f, 0.88f, 0.95f), vec3(_e537)), vec3<f32>(0.72f, 0.76f, 0.84f), vec3((0.7f * _e540))), vec3<f32>(0.045f, 0.07f, 0.13f), vec3(_e544));
let _e547 = dtDay;
let _e550 = dtCold;
let _e554 = dtNight;
dtHighC = mix(mix(mix(vec3<f32>(0.2f, 0.3f, 0.45f), vec3<f32>(0.13f, 0.33f, 0.68f), vec3(_e547)), vec3<f32>(0.5f, 0.56f, 0.65f), vec3((0.7f * _e550))), vec3<f32>(0.006f, 0.013f, 0.04f), vec3(_e554));
let _e557 = (_e516 < 0f);
dtEye = mix(2.3f, select(8f, 1.1f, _e557), _e517);
dtHor = mix(-0.12f, select(0.14f, -0.22f, _e557), _e517);
let _e564 = given.uOwn[2i];
dtHigh = mix(6.2f, select(7.6f, 4.2f, (_e564 < 0f)), abs(_e564));
dtS = vec2<f32>(cos(_e513), sin(_e513));
let _e572 = dtDay;
dtTan = (mix(0.15f, 0.7f, _e572) + (0.01f * sin((_e509 * 0.017f))));
let _e579 = (*p_8)[0u];
param_120 = _e579;
param_121 = 0.01f;
let _e580 = dtSky_f((&param_120), (&param_121));
let _e581 = (*p_8)[0u];
param_122 = _e581;
param_123 = 0.3f;
let _e582 = dtSky_f((&param_122), (&param_123));
dtAir = mix(_e580, _e582, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e585 = (*p_8)[1u];
let _e586 = dtHor;
let _e587 = (_e585 - _e586);
let _e588 = (*p_8)[0u];
param_124 = _e588;
param_125 = _e587;
let _e589 = dtSky_f((&param_124), (&param_125));
let _e590 = (*p_8)[0u];
let _e592 = (_e509 * 0.003f);
let _e594 = (_e587 * 2f);
param_126 = vec2<f32>((((_e590 * 2f) + _e592) + _e594), (_e587 * 19f));
let _e598 = noise_f((&param_126));
let _e599 = (*p_8)[0u];
let _e600 = (_e599 * 62f);
let _e602 = (fract(_e600) - 0.5f);
let _e603 = (*p_8);
param_127 = floor((_e603 * 42f));
let _e606 = hash22_f((&param_127));
hh = _e606;
let _e607 = dtSun;
param_128 = 0.3f;
param_129 = 0.65f;
param_130 = _e587;
let _e614 = dtDn_f((&param_128), (&param_129), (&param_130));
let _e619 = dtNight;
let _e621 = (*p_8);
param_131 = 0f;
param_132 = 0.09f;
param_133 = length(((fract((_e621 * 42f)) - vec2<f32>(0.2f, 0.2f)) - (_e606 * 0.6f)));
let _e628 = dtDn_f((&param_131), (&param_132), (&param_133));
let _e631 = hh[0u];
let _e636 = dtAir;
let _e637 = dtHighC;
let _e641 = (*p_8)[0u];
let _e647 = dtPx;
param_134 = _e647;
param_135 = ((_e587 - 0.03f) - (0.02f * sin(((_e641 * 3.1f) + 1f))));
let _e648 = dtIn_f((&param_134), (&param_135));
let _e651 = dtAir;
param_136 = floor(_e600);
let _e654 = hash11_f((&param_136));
let _e664 = dtPx;
param_137 = _e664;
param_138 = (_e587 - ((0.006f + (0.022f * _e654)) * sqrt(max((1f - ((4f * _e602) * _e602)), 0f))));
let _e665 = dtIn_f((&param_137), (&param_138));
let _e671 = given.uOwn[7i];
let _e673 = (_e587 < 0f);
if ((_e671 > 0f) && _e673) {
let _e675 = (*p_8)[0u];
let _e676 = dtHor;
let _e678 = (*p_8)[1u];
m = vec2<f32>(_e675, ((2f * _e676) - _e678));
let _e681 = (*p_8)[0u];
let _e683 = dtEye;
wp = ((vec2<f32>(_e681, 1f) * _e683) / vec2(max(-(_e587), 0.002f)));
let _e690 = wp[0u];
let _e693 = wp[1u];
param_139 = vec2<f32>((_e690 * 2f), ((_e693 * 5f) + (_e509 * 0.5f)));
let _e698 = noise_f((&param_139));
let _e706 = given.uLow;
let _e709 = m;
m = (_e709 + ((((vec2<f32>(0.25f, 1f) * (_e698 - 0.5f)) * 0.02f) * clamp((_e587 * -8f), 0f, 1f)) * (1f + _e706)));
let _e712 = m[1u];
let _e713 = dtHor;
let _e716 = m[0u];
param_140 = _e716;
param_141 = (_e712 - _e713);
let _e717 = dtSky_f((&param_140), (&param_141));
dtMir = _e717;
let _e718 = dtMir;
let _e719 = dtSun;
let _e721 = dtMir;
let _e724 = m[0u];
param_142 = vec2<f32>((((_e724 * 2f) + _e592) - _e594), (_e587 * -19f));
let _e730 = noise_f((&param_142));
dtMir = mix(_e718, ((_e719 * 0.75f) + (_e721 * 0.45f)), vec3((smoothstep(0.3f, 1f, _e730) * 0.4f)));
let _e735 = dtMir;
let _e736 = dtAir;
let _e738 = m[1u];
let _e739 = dtHor;
let _e742 = dtPx;
param_143 = _e742;
param_144 = ((_e738 - _e739) - 0.018f);
let _e743 = dtIn_f((&param_143), (&param_144));
dtMir = mix(_e735, (_e736 * 0.5f), vec3((0.8f * _e743)));
dtCov = -1f;
let _e747 = dtEye;
dtEye = -(_e747);
let _e751 = given.uOwn[6i];
phi_6461_ = (select(3f, 11f, (_e751 > 0f)) - 1f);
loop {
let _e756 = phi_6461_;
if (_e756 > -0.5f) {
let _e758 = m;
param_145 = _e758;
param_146 = _e756;
dtTower_f((&param_145), (&param_146));
continue;
} else {
break;
}
continuing {
phi_6461_ = (_e756 - 1f);
}
}
let _e760 = dtMir;
let _e761 = dtBrick_f();
let _e762 = dtCov;
dtMir = mix(_e760, _e761, vec3(max(_e762, 0f)));
let _e766 = dtEye;
dtEye = -(_e766);
}
phi_6464_ = mix(mix((mix(_e589, ((_e607 * 0.75f) + (_e589 * 0.45f)), vec3((((smoothstep(0.3f, 1f, _e598) * smoothstep(0.02f, 0.2f, _e587)) * _e614) * 0.5f))) + vec3((((0.5f * _e619) * _e628) * step(0.8f, _e631)))), (mix(_e636, _e637, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.85f), vec3(_e648)), (_e651 * 0.5f), vec3((0.9f * _e665)));
if _e673 {
let _e770 = (*p_8);
param_147 = _e770;
param_148 = max(-(_e587), 0.001f);
let _e771 = dtGround_f((&param_147), (&param_148));
phi_6464_ = _e771;
}
let _e773 = phi_6464_;
dtCov = -1f;
let _e776 = given.uOwn[6i];
phi_6462_ = (select(3f, 11f, (_e776 > 0f)) - 1f);
loop {
let _e781 = phi_6462_;
if (_e781 > -0.5f) {
let _e783 = (*p_8);
param_149 = _e783;
param_150 = _e781;
dtTower_f((&param_149), (&param_150));
continue;
} else {
break;
}
continuing {
phi_6462_ = (_e781 - 1f);
}
}
let _e785 = dtBrick_f();
let _e786 = dtOwn;
let _e788 = dtCov;
let _e789 = select(0f, _e788, (_e786 < 0.5f));
let _e790 = dtCov;
param_151 = mix(_e773, _e785, vec3((_e790 - _e789)));
let _e794 = (*p_8);
param_152 = _e794;
let _e795 = dtWheel_f((&param_151), (&param_152));
let _e798 = (*p_8);
(*p_8) = (_e798 - vec2<f32>(0.3f, 0.02f));
let _e800 = dtSun;
let _e803 = given.uHits;
let _e805 = (*p_8);
let _e806 = (*p_8);
return (mix(_e795, _e785, vec3(_e789)) + (((_e800 * 0.5f) * _e803) * exp((-45f * dot(_e805, _e806)))));
}
fn dtLattice_f(q_4: ptr<function, vec2<f32>>, w_1: ptr<function, f32>) -> f32 {
var param_153: f32;
var param_154: f32;
var param_155: f32;
param_153 = 0.4f;
let _e476 = rot_f((&param_153));
let _e477 = (*q_4);
(*q_4) = ((_e476 * _e477) * 7.5f);
let _e481 = (*q_4)[1u];
let _e482 = floor(_e481);
let _e489 = (*q_4)[0u];
(*q_4)[0u] = (_e489 + (0.5f * (_e482 - (floor((_e482 / 2f)) * 2f))));
let _e491 = (*q_4);
let _e499 = (*w_1);
param_154 = _e499;
param_155 = (length(max((abs((fract(_e491) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.24f, 0.2f)), vec2<f32>(0f, 0f))) - 0.1f);
let _e500 = dtIn_f((&param_154), (&param_155));
return _e500;
}
fn dtBeam_f(q_5: ptr<function, vec3<f32>>) -> f32 {
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: f32;
var phi_6294_: f32;
let _e477 = (*q_5)[2u];
let _e480 = dtL[2u];
let _e481 = ((3.6f - _e477) / _e480);
let _e482 = (*q_5);
let _e484 = dtL;
let _e487 = (_e482.xy + (_e484.xy * _e481));
let _e488 = (*q_5);
let _e491 = (*q_5)[2u];
let _e493 = ((_e488.xy - vec2<f32>(0.55f, 0.1f)) - (vec2<f32>(0.01f, 0.05f) * _e491));
let _e494 = dtL;
let _e496 = dtL[2u];
let _e498 = (_e494.xy - (vec2<f32>(0.01f, 0.05f) * _e496));
let _e504 = clamp((-(dot(_e493, _e498)) / max(dot(_e498, _e498), 0.00001f)), 0f, _e481);
let _e506 = dtMouth;
param_156 = 0.05f;
param_157 = (length(_e487) - _e506);
let _e508 = dtIn_f((&param_156), (&param_157));
phi_6294_ = _e508;
if (_e504 > 0.02f) {
let _e512 = given.uOwn[7i];
let _e519 = given.uOwn[6i];
let _e523 = ((0.2f - (0.2f * max(-(_e512), 0f))) + (0.03f * max(-(_e519), 0f)));
phi_6294_ = (_e508 * smoothstep((_e523 - 0.02f), (_e523 + 0.03f), length((_e493 + (_e498 * _e504)))));
}
let _e532 = phi_6294_;
param_158 = _e487;
param_159 = (0.12f + (_e481 * 0.033333335f));
let _e536 = dtLattice_f((&param_158), (&param_159));
return (_e532 * (0.4f + (0.6f * _e536)));
}
fn dtSoft_f(q_6: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var v: vec3<f32>;
let _e474 = (*q_6);
let _e475 = (vec3<f32>(0f, 0f, 3.6f) - _e474);
v = _e475;
let _e476 = dtOval;
let _e477 = (*q_6);
let _e478 = (_e476 - _e477);
let _e480 = (dot(_e475, _e475) + 0.05f);
let _e481 = sqrt(_e480);
let _e483 = (dot(_e478, _e478) + 0.12f);
let _e484 = dtAir;
let _e485 = (*n_1);
let _e494 = v[2u];
let _e497 = dtMouth;
let _e504 = dtSun;
let _e505 = dtMud;
let _e507 = (*n_1);
return ((((((_e484 * (0.25f + (0.75f * clamp((0.3f + (dot(_e485, _e475) / _e481)), 0f, 1f)))) * max(_e494, 0f)) * (0.5f + _e497)) / vec3((_e480 * _e481))) * 1.9f) + ((((_e504 * _e505) * (0.12f + max(dot(_e507, _e478), 0f))) / vec3(((_e483 * _e483) + 0.3f))) * 0.5f));
}
fn smin_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e474 = (*b_2);
let _e475 = (*a_3);
let _e478 = (*k);
let _e481 = clamp((0.5f + ((0.5f * (_e474 - _e475)) / _e478)), 0f, 1f);
let _e482 = (*b_2);
let _e483 = (*a_3);
let _e485 = (*k);
return (mix(_e482, _e483, _e481) - ((_e485 * _e481) * (1f - _e481)));
}
fn dtWall_f(q_7: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, e: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, u: ptr<function, f32>, count: ptr<function, f32>, cw: ptr<function, f32>, t_1: ptr<function, f32>) -> vec3<f32> {
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var c_8: vec2<f32>;
var dl: vec3<f32>;
var ll: vec3<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var pc_1: vec4<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var k_1: vec2<f32>;
var nl: vec3<f32>;
var at: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var bq: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var phi_6295_: f32;
var phi_6296_: f32;
var phi_6297_: f32;
var phi_6298_: f32;
var phi_6299_: f32;
var phi_6300_: f32;
var phi_6301_: f32;
var phi_6302_: f32;
var phi_6304_: f32;
var phi_6305_: f32;
var phi_6306_: f32;
var phi_6307_: f32;
var phi_1451_: bool;
var phi_6308_: f32;
var phi_6310_: f32;
var phi_6311_: f32;
let _e521 = (*q_7)[2u];
let _e524 = given.uOwn[6i];
let _e525 = (_e524 > 0f);
if _e525 {
phi_6295_ = (-0.8f * _e524);
} else {
phi_6295_ = (-1.4f * _e524);
}
let _e529 = phi_6295_;
let _e533 = floor((_e521 / (0.225f * exp2(_e529))));
let _e534 = (*q_7)[2u];
if _e525 {
phi_6296_ = (-0.8f * _e524);
} else {
phi_6296_ = (-1.4f * _e524);
}
let _e538 = phi_6296_;
let _e542 = (_e534 - (_e533 * (0.225f * exp2(_e538))));
if _e525 {
phi_6297_ = (-0.8f * _e524);
} else {
phi_6297_ = (-1.4f * _e524);
}
let _e546 = phi_6297_;
let _e548 = (0.034f * exp2(_e546));
if _e525 {
phi_6298_ = (-0.8f * _e524);
} else {
phi_6298_ = (-1.4f * _e524);
}
let _e552 = phi_6298_;
let _e556 = (0.5f * ((0.225f * exp2(_e552)) - _e548));
let _e558 = step((_e548 + _e556), _e542);
let _e560 = ((_e533 * 2f) + _e558);
let _e561 = (*u);
let _e562 = (*count);
let _e565 = abs((_e561 - (0.5f * _e562)));
let _e567 = (*q_7)[2u];
param_160 = vec2<f32>((_e565 * 1.3f), (_e567 * 11f));
let _e570 = noise_f((&param_160));
let _e572 = (*q_7)[2u];
param_161 = vec2<f32>((_e565 * 8f), (_e572 * 110f));
let _e575 = noise_f((&param_161));
let _e581 = (*u);
(*u) = (_e581 + (0.5f * (_e560 - (floor((_e560 / 2f)) * 2f))));
let _e583 = (*u);
let _e584 = floor(_e583);
let _e585 = (*count);
let _e589 = (_e584 - (floor((_e584 / _e585)) * _e585));
param_162 = vec2<f32>((_e589 + 3f), (_e560 + 60f));
let _e593 = hash21_f((&param_162));
let _e594 = (*u);
let _e597 = (*cw);
let _e599 = (_e542 - _e548);
let _e603 = vec2<f32>(((fract(_e594) - 0.5f) * _e597), (_e599 - (_e556 * (_e558 + 0.5f))));
c_8 = _e603;
let _e604 = (*d_1);
let _e605 = (*e);
let _e608 = (*d_1)[2u];
let _e609 = (*d_1);
let _e610 = (*n_2);
let _e614 = vec3<f32>(dot(_e604, _e605), _e608, max(-(dot(_e609, _e610)), 0.03f));
dl = _e614;
let _e615 = dtL;
let _e616 = (*e);
let _e619 = dtL[2u];
let _e620 = dtL;
let _e621 = (*n_2);
let _e624 = vec3<f32>(dot(_e615, _e616), _e619, -(dot(_e620, _e621)));
ll = _e624;
let _e625 = (*q_7);
let _e626 = (_e625 - vec3<f32>(-0.8f, 0.4f, 0.75f));
let _e627 = (*t_1);
let _e628 = dtPx;
let _e632 = dl[2u];
let _e634 = (((_e627 * _e628) * 1.6f) / max(_e632, 0.16f));
let _e635 = (*cw);
let _e638 = (_e635 * (0.345f + (0.03f * _e593)));
if _e525 {
phi_6299_ = (-0.8f * _e524);
} else {
phi_6299_ = (-1.4f * _e524);
}
let _e642 = phi_6299_;
let _e644 = (-0.041f * exp2(_e642));
if _e525 {
phi_6300_ = (-0.8f * _e524);
} else {
phi_6300_ = (-1.4f * _e524);
}
let _e648 = phi_6300_;
let _e651 = ((0.041f * exp2(_e648)) - _e638);
param_163 = _e603;
param_164 = _e638;
param_165 = _e644;
param_166 = _e651;
let _e652 = dtArch_f((&param_163), (&param_164), (&param_165), (&param_166));
let _e653 = (_e575 - 0.5f);
let _e657 = (*count);
if _e525 {
phi_6301_ = (-0.8f * _e524);
} else {
phi_6301_ = (-1.4f * _e524);
}
let _e664 = phi_6301_;
param_167 = vec2<f32>(fract(((_e589 + 0.5f) / _e657)), (1f - clamp((((_e560 + 0.5f) * exp2(_e664)) * 0.03125f), 0f, 1f)));
let _e671 = piece_f((&param_167));
pc_1 = _e671;
let _e673 = pc_1[3u];
let _e679 = pc_1[3u];
let _e684 = given.uKeys;
let _e689 = ((smoothstep(0f, 0.3f, ((_e673 * 0.6f) - fract((_e593 * 13.7f)))) * clamp((0.3f + _e679), 0f, 1f)) + (_e684 * smoothstep(0.95f, 0.97f, fract((_e593 * 7.31f)))));
let _e691 = pc_1[3u];
let _e694 = (_e671.xyz / vec3(max(_e691, 0.01f)));
let _e697 = mix(vec3<f32>(1f, 0.56f, 0.2f), ((_e694 * _e694) * 1.8f), vec3<f32>(0.4f, 0.4f, 0.4f));
let _e698 = dtMud;
let _e707 = dtLush;
let _e709 = (*q_7)[2u];
param_168 = vec2<f32>((_e565 * 0.22f), (3f + (_e709 * 0.3f)));
let _e713 = noise_f((&param_168));
let _e717 = (*q_7)[2u];
let _e725 = dtCold;
let _e732 = mix(mix((_e698 * ((0.68f + (0.5f * _e570)) + (0.25f * _e653))), (vec3<f32>(0.1f, 0.17f, 0.05f) * (0.4f + (1.4f * _e575))), vec3((_e707 * smoothstep(0.38f, 0.6f, ((((0.65f * _e713) + (0.35f * _e570)) + (0.1f * _e717)) - 0.08f))))), vec3<f32>(0.75f, 0.79f, 0.85f), vec3(((_e725 * smoothstep(0.1f, 0.55f, (_e570 + (0.1f * _e575)))) * 0.85f)));
param_169 = _e634;
param_170 = _e599;
let _e733 = dtIn_f((&param_169), (&param_170));
let _e738 = (((clamp((_e542 / _e548), 0f, 1f) * 2f) - 1f) * _e733);
if _e525 {
phi_6302_ = (-0.8f * _e524);
} else {
phi_6302_ = (-1.4f * _e524);
}
let _e742 = phi_6302_;
param_171 = 0f;
param_172 = 0.03f;
param_173 = ((0.225f * exp2(_e742)) - _e542);
let _e746 = dtDn_f((&param_171), (&param_172), (&param_173));
let _e749 = (*q_7);
param_174 = _e749;
let _e750 = (*n_2);
param_175 = _e750;
let _e751 = dtSoft_f((&param_174), (&param_175));
let _e752 = dtSun;
let _e754 = (*q_7);
param_176 = _e754;
let _e755 = dtBeam_f((&param_176));
let _e756 = ((_e752 * 6.5f) * _e755);
let _e761 = (*n_2);
let _e766 = dtL;
let _e777 = given.uBands[i32(clamp(_e533, 0f, 15f))];
let _e782 = given.uEnergy;
let _e786 = given.uHits;
let _e796 = dl[2u];
let _e798 = (_e614.xy / vec2(_e796));
k_1 = _e798;
if _e525 {
phi_6304_ = (-0.8f * _e524);
} else {
phi_6304_ = (-1.4f * _e524);
}
let _e802 = phi_6304_;
let _e804 = (0.075f * exp2(_e802));
let _e806 = k_1[0u];
if (_e806 > 0f) {
phi_6305_ = _e638;
} else {
phi_6305_ = -(_e638);
}
let _e810 = phi_6305_;
let _e812 = c_8[0u];
let _e814 = k_1[0u];
if (abs(_e814) < 0.0001f) {
phi_6306_ = 0.0001f;
} else {
let _e817 = k_1[0u];
phi_6306_ = _e817;
}
let _e819 = phi_6306_;
let _e821 = max(((_e810 - _e812) / _e819), 0f);
let _e823 = c_8[1u];
let _e824 = (_e823 - _e651);
let _e825 = k_1[0u];
nl = vec3<f32>(-(sign(_e825)), 0f, 0f);
let _e829 = c_8[1u];
let _e832 = k_1[1u];
let _e834 = ((_e644 - _e829) / min(_e832, -0.0001f));
let _e835 = k_1[1u];
phi_6307_ = _e821;
if ((_e835 < 0f) && (_e834 < _e821)) {
nl = vec3<f32>(0f, 1f, 0f);
phi_6307_ = _e834;
}
let _e840 = phi_6307_;
let _e842 = max(dot(_e798, _e798), 0.000001f);
let _e843 = c_8[0u];
let _e844 = k_1[0u];
let _e846 = k_1[1u];
let _e848 = ((_e843 * _e844) + (_e824 * _e846));
let _e850 = c_8[0u];
let _e851 = c_8[0u];
let _e862 = ((sqrt(max(((_e848 * _e848) - (_e842 * (((_e850 * _e851) + (_e824 * _e824)) - (_e638 * _e638)))), 0f)) - _e848) / _e842);
let _e863 = k_1[1u];
let _e866 = ((_e824 + (_e863 * _e862)) > 0f);
phi_1451_ = _e866;
if _e866 {
phi_1451_ = (_e862 < (_e840 + 0.004f));
}
let _e870 = phi_1451_;
phi_6308_ = _e840;
if _e870 {
let _e871 = c_8[0u];
let _e873 = k_1[0u];
let _e877 = k_1[1u];
nl = (vec3<f32>((-(_e871) - (_e873 * _e862)), (-(_e824) - (_e877 * _e862)), 0f) / vec3(_e638));
phi_6308_ = _e862;
}
let _e884 = phi_6308_;
let _e885 = max(_e884, 0f);
phi_6310_ = _e885;
if (_e885 > _e804) {
nl = vec3<f32>(0f, 0f, -1f);
phi_6310_ = _e804;
}
let _e888 = phi_6310_;
let _e890 = (_e603 + (_e798 * _e888));
at = _e890;
let _e891 = nl;
let _e895 = ll[2u];
if (_e895 < -0.01f) {
let _e899 = ll[2u];
param_177 = (_e890 - ((_e624.xy * _e888) / vec2(_e899)));
param_178 = _e638;
param_179 = _e644;
param_180 = _e651;
let _e903 = dtArch_f((&param_177), (&param_178), (&param_179), (&param_180));
param_181 = 0.004f;
param_182 = _e903;
let _e904 = dtIn_f((&param_181), (&param_182));
phi_6311_ = _e904;
} else {
phi_6311_ = 1f;
}
let _e906 = phi_6311_;
let _e913 = nl[1u];
let _e918 = nl[1u];
let _e929 = at[1u];
let _e939 = dtMany;
param_183 = 0.012f;
param_184 = ((_e593 - 0.055f) - (0.95f * max(_e939, 0f)));
let _e943 = dtIn_f((&param_183), (&param_184));
let _e950 = dtMany;
bq = (((_e603 + (_e798 * 0.022f)) - vec2<f32>(0f, _e644)) * vec2<f32>(27.027027f, 27.027027f));
let _e962 = bq[0u];
let _e970 = given.uTime;
let _e977 = bq[1u];
bq[0u] = (((_e962 * sign((fract((_e593 * 37f)) - 0.5f))) - 0.04f) + ((0.04f * sin(((_e970 * 0.5f) + (_e593 * 40f)))) * _e977));
let _e980 = dtLift;
let _e985 = bq[1u];
bq[1u] = (_e985 - ((0.6f * _e980) * fract((_e593 * 5f))));
param_185 = -0.45f;
let _e987 = rot_f((&param_185));
let _e988 = bq;
param_186 = ((length(((_e987 * (_e988 - vec2<f32>(-0.05f, 0.62f))) * vec2<f32>(1.3888888f, 2f))) - 1f) * 0.5f);
param_187 = (length((_e988 - vec2<f32>(0.5f, 1.2f))) - 0.26f);
param_188 = 0.12f;
let _e998 = smin_f((&param_186), (&param_187), (&param_188));
let _e999 = bq[1u];
let _e1001 = bq[0u];
let _e1006 = bq[0u];
let _e1008 = bq[0u];
let _e1018 = bq[1u];
let _e1021 = bq[0u];
param_189 = (_e634 * 27.027027f);
param_190 = min(_e998, max((abs(((_e999 - 0.4f) - (0.3f * _e1001))) - 0.1f), max((_e1006 + 0.4f), (-1.15f - _e1008))));
let _e1038 = dtIn_f((&param_189), (&param_190));
param_191 = _e634;
param_192 = (_e652 + (0.005f * _e653));
let _e1042 = dtIn_f((&param_191), (&param_192));
return mix(((_e732 * (((_e751 * (1f - (0.45f * _e746))) * (1f + (0.4f * _e738))) + (_e756 * max(dot(normalize((_e761 + vec3<f32>(0f, 0f, (0.9f * _e738)))), _e766), 0f)))) + ((_e732 * vec3<f32>(1f, 0.68f, 0.36f)) * (((_e777 * (0.02f + (0.16f * _e733))) * (0.4f + _e782)) + ((_e786 * 0.8f) * exp((-7f * dot(_e626, _e626))))))), mix(((_e732 * (((_e751 * mix(0.75f, 0.1f, pow((_e888 / _e804), 0.6f))) * (0.75f + (0.2f * _e913))) + (_e756 * (((max(dot(_e891, _e624), 0f) * _e906) + 0.05f) - (0.03f * _e918))))) + ((((((_e732 + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e697) * _e689) * 2.6f) * exp((-26f * (_e929 - _e644)))) * (0.55f + (0.9f * _e782)))), ((mix(vec3<f32>(0.82f, 0.78f, 0.72f), vec3<f32>(0.36f, 0.37f, 0.42f), vec3(step(0.7f, fract((_e593 * 23f))))) * (0.12f + (1.1f * pow(clamp(((0.3f + (0.45f * _e1018)) + (0.25f * _e1021)), 0f, 1f), 2f)))) * ((((_e751 * 1.1f) + (_e756 * 0.45f)) + ((_e697 * _e689) * 0.5f)) + vec3<f32>(0.012f, 0.012f, 0.012f))), vec3((_e1038 * ((max(_e943, (smoothstep(0.2f, 0.6f, _e689) * step(0.45f, fract((_e593 * 91.7f))))) * clamp((1f + _e950), 0f, 1f)) * step(0.022f, _e888))))), vec3(_e1042));
}
fn dtInside_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var o: vec3<f32>;
var d_2: vec3<f32>;
var param_193: f32;
var param_194: f32;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var q_8: vec3<f32>;
var c_9: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var sh2_: vec2<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec2<f32>;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var b_3: vec3<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var fl_1: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var fa: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var phi_6366_: f32;
var phi_6365_: f32;
var phi_6351_: f32;
var phi_2213_: bool;
var phi_2221_: bool;
var phi_6323_: f32;
var phi_6324_: vec2<f32>;
var phi_6327_: f32;
var phi_6326_: f32;
var phi_6328_: f32;
var phi_6333_: vec3<f32>;
var phi_6332_: vec3<f32>;
var phi_6337_: f32;
var phi_6338_: vec3<f32>;
var phi_6336_: f32;
var phi_6341_: vec3<f32>;
var phi_6340_: i32;
var phi_6371_: f32;
var phi_6372_: f32;
var phi_6373_: f32;
var phi_6396_: f32;
var phi_6386_: vec3<f32>;
var phi_3069_: bool;
var phi_6399_: vec3<f32>;
var local_13: vec3<f32>;
var phi_6370_: vec3<f32>;
var local_14: vec3<f32>;
let _e537 = given.uOwn[2i];
let _e539 = max(-(_e537), 0f);
let _e540 = max(_e537, 0f);
let _e542 = (0.035f + (0.17f * _e540));
let _e543 = dtDay;
let _e546 = dtNight;
let _e550 = given.uLevel;
let _e554 = given.uMic;
let _e558 = given.uCue;
dtSun = (mix(mix(vec3<f32>(1f, 0.86f, 0.64f), vec3<f32>(1f, 0.36f, 0.12f), vec3(_e543)), vec3<f32>(0.2f, 0.3f, 0.5f), vec3(_e546)) * (((1f + (0.35f * _e550)) + (0.3f * _e554)) + (0.4f * _e558)));
let _e562 = dtDay;
let _e565 = dtNight;
dtAir = (mix(mix(vec3<f32>(0.86f, 0.9f, 0.98f), vec3<f32>(0.75f, 0.42f, 0.42f), vec3(_e562)), vec3<f32>(0.09f, 0.14f, 0.27f), vec3(_e565)) * (0.9f + (0.3f * _e550)));
dtMouth = ((0.48f + (0.5f * _e539)) - (0.22f * _e540));
let _e576 = given.uTime;
let _e577 = (_e576 * 0.021f);
let _e582 = given.uDrone;
let _e587 = (normalize(vec2<f32>(((-0.5f + (0.12f * sin(_e577))) + (0.3f * _e582)), 0.84f)) * 0.95f);
dtOval = vec3<f32>(_e587.x, _e587.y, ((1.4f + (0.12f * sin(((_e576 * 0.017f) + 1f)))) - (0.35f * _e582)));
let _e598 = dtOval;
dtL = normalize((vec3<f32>(0f, 0f, 3.6f) - _e598));
let _e603 = given.uOwn[4i];
let _e610 = given.uOwn[7i];
let _e611 = max(_e610, 0f);
let _e620 = ((mix(1f, select(0.62f, 1.5f, (_e603 < 0f)), abs(_e603)) - ((0.8f * _e611) * (1f + (0.2f * _e603)))) + (0.01f * sin((_e576 * 0.05f))));
let _e622 = given.uSpace;
let _e625 = (0.66f + (0.06f * (_e603 - _e622)));
let _e629 = vec3<f32>((-0.5f - (0.2f * min(_e603, 0f))), -0.45f, 0f);
o = _e629;
let _e630 = cos(_e620);
let _e634 = vec3<f32>((0.1197f * _e630), (0.9928f * _e630), sin(_e620));
let _e635 = cross(vec3<f32>(0.9928f, -0.1197f, 0f), _e634);
let _e638 = (*p_9)[0u];
let _e642 = (*p_9)[1u];
d_2 = normalize((((_e634 * _e625) + (vec3<f32>(0.9928f, -0.1197f, 0f) * _e638)) + (_e635 * _e642)));
phi_6365_ = 0f;
phi_6351_ = 0f;
if (_e610 > 0f) {
let _e647 = mix(1.4f, 0.16f, _e611);
let _e649 = d_2[2u];
let _e652 = (_e647 / max(-(_e649), 0.001f));
let _e653 = o;
let _e655 = d_2;
let _e658 = (_e653.xy + (_e655.xy * _e652));
let _e659 = d_2[2u];
let _e662 = dtPx;
param_193 = (0.004f + (_e652 * _e662));
param_194 = ((length(_e658) - 1f) - (_e542 * _e647));
let _e669 = dtIn_f((&param_193), (&param_194));
let _e670 = ((1f - step(0f, _e659)) * _e669);
phi_6366_ = 0f;
if (_e670 > 0.5f) {
let _e672 = d_2[2u];
param_195 = ((_e658 * vec2<f32>(9f, 14f)) + vec2<f32>(0f, (_e576 * 0.25f)));
let _e681 = noise_f((&param_195));
let _e682 = (_e681 - 0.5f);
param_196 = ((_e658 * vec2<f32>(23f, 31f)) - vec2((_e576 * 0.21f)));
let _e687 = noise_f((&param_196));
let _e688 = (_e687 - 0.5f);
let _e689 = d_2[2u];
d_2[2u] = -(_e689);
o[2u] = (-2f * _e647);
let _e693 = d_2;
let _e702 = given.uLow;
d_2 = normalize((_e693 + ((vec3<f32>((_e682 + (0.4f * _e688)), ((0.6f * _e682) - (0.5f * _e688)), 0f) * 0.035f) * (1f + _e702))));
phi_6366_ = pow((1f - min(-(_e672), 1f)), 2f);
}
let _e708 = phi_6366_;
phi_6365_ = _e708;
phi_6351_ = _e670;
}
let _e710 = phi_6365_;
let _e712 = phi_6351_;
let _e713 = d_2;
let _e714 = _e713.xy;
let _e718 = d_2[2u];
let _e720 = d_2[2u];
let _e723 = o;
let _e724 = _e723.xy;
let _e726 = d_2[2u];
let _e728 = (dot(_e724, _e714) + (_e542 * _e726));
let _e729 = dot(_e724, _e724);
let _e739 = ((1f - _e729) / max((_e728 + sqrt(max(((_e728 * _e728) - ((dot(_e714, _e714) - (((_e542 * _e542) * _e718) * _e720)) * (_e729 - 1f))), 0f))), 0.0001f));
let _e741 = o[2u];
let _e743 = d_2[2u];
let _e745 = ((3.6f - _e741) / max(_e743, 0.001f));
let _e747 = given.uTravel;
let _e752 = (_e724 - vec2<f32>(0.55f, 0.1f));
let _e753 = d_2[2u];
let _e755 = (_e714 - (vec2<f32>(0.01f, 0.05f) * _e753));
let _e757 = max(dot(_e755, _e755), 0.000001f);
let _e758 = dot(_e752, _e755);
let _e762 = max(-(_e610), 0f);
let _e767 = given.uOwn[6i];
let _e771 = ((0.2f - (0.2f * _e762)) + (0.03f * max(-(_e767), 0f)));
let _e775 = ((_e758 * _e758) - (_e757 * (dot(_e752, _e752) - (_e771 * _e771))));
let _e780 = ((-(_e758) - sqrt(max(_e775, 0f))) / _e757);
let _e781 = (_e745 < _e739);
let _e784 = ((_e775 > 0f) && (_e780 > 0f));
phi_2213_ = _e784;
if _e784 {
phi_2213_ = (_e780 < min(_e739, _e745));
}
let _e788 = phi_2213_;
phi_2221_ = _e788;
if _e788 {
phi_2221_ = (_e762 < 0.95f);
}
let _e791 = phi_2221_;
if _e791 {
phi_6323_ = _e780;
} else {
phi_6323_ = min(_e739, _e745);
}
let _e794 = phi_6323_;
let _e795 = o;
let _e796 = d_2;
let _e798 = (_e795 + (_e796 * _e794));
q_8 = _e798;
let _e799 = _e798.xy;
if _e791 {
let _e801 = q_8[2u];
phi_6324_ = (vec2<f32>(0.55f, 0.1f) + (vec2<f32>(0.01f, 0.05f) * _e801));
} else {
phi_6324_ = vec2<f32>(0f, 0f);
}
let _e805 = phi_6324_;
let _e806 = (_e799 - _e805);
c_9 = _e806;
let _e808 = c_9[1u];
let _e810 = c_9[0u];
let _e815 = fract(((atan2(_e808, (_e810 + 0.00001f)) * 0.15915494f) + fract(((_e747 * 0.0007f) + (_e576 * 0.0004f)))));
let _e817 = max(length(_e806), 0.001f);
let _e818 = dtPx;
let _e819 = (_e794 * _e818);
let _e820 = (_e819 * 2f);
if _e791 {
if (_e767 > 0f) {
phi_6327_ = (-0.8f * _e767);
} else {
phi_6327_ = (-1.4f * _e767);
}
let _e825 = phi_6327_;
phi_6328_ = max(floor(((16f / exp2(_e825)) + 0.5f)), 5f);
} else {
if (_e767 > 0f) {
phi_6326_ = (-0.8f * _e767);
} else {
phi_6326_ = (-1.4f * _e767);
}
let _e835 = phi_6326_;
phi_6328_ = floor(((76f / exp2(_e835)) + 0.5f));
}
let _e841 = phi_6328_;
let _e843 = !(_e791);
if (_e781 && _e843) {
let _e845 = dtAir;
param_197 = ((_e799 * 2.5f) + vec2((_e576 * 0.02f)));
let _e850 = noise_f((&param_197));
let _e858 = (_e845 * mix(vec3<f32>(1.9f, 1.85f, 1.8f), (vec3<f32>(0.5f, 0.72f, 1.05f) * (0.7f + (0.7f * smoothstep(0.3f, 0.8f, _e850)))), vec3((0.8f * _e539))));
let _e861 = (fract((_e815 * 9f)) - 0.5f);
let _e863 = (_e861 * 0.69813174f);
let _e868 = ((vec2<f32>(cos(_e863), sin(_e863)) * _e817) - vec2<f32>(0.72f, 0f));
let _e869 = dtMud;
let _e870 = dtAir;
let _e872 = dtMouth;
let _e874 = abs((_e817 - _e872));
param_198 = (_e868 * 2.5f);
param_199 = (0.06f + (_e819 * 16f));
let _e884 = dtLattice_f((&param_198), (&param_199));
param_200 = _e820;
param_201 = (length(_e868) - 0.085f);
let _e888 = dtIn_f((&param_200), (&param_201));
param_202 = _e799;
param_203 = (0.04f + (_e819 * 12f));
let _e897 = dtLattice_f((&param_202), (&param_203));
let _e902 = dtMouth;
param_204 = _e820;
param_205 = (_e817 - _e902);
let _e904 = dtIn_f((&param_204), (&param_205));
phi_6332_ = mix(mix(((_e869 * _e870) * (0.16f + (0.5f * exp((_e874 * -9f))))), (_e858 * _e884), vec3(((_e888 * (1f - _e539)) * (1f - _e540)))), (_e858 * mix(_e897, 1f, (0.25f + (0.75f * _e539)))), vec3(_e904));
} else {
let _e909 = ((_e806 * select(-1f, 1f, _e791)) / vec2(_e817));
let _e912 = vec3<f32>(_e909.x, _e909.y, 0f);
let _e913 = c_9[1u];
let _e915 = c_9[0u];
param_206 = _e798;
param_207 = _e912;
param_208 = (vec3<f32>(-(_e913), _e915, 0f) / vec3(_e817));
let _e922 = d_2;
param_209 = _e922;
param_210 = (_e815 * _e841);
param_211 = _e841;
param_212 = ((6.2831855f * _e817) / _e841);
param_213 = _e794;
let _e923 = dtWall_f((&param_206), (&param_207), (&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213));
phi_6333_ = _e923;
if _e791 {
let _e924 = d_2;
phi_6333_ = (_e923 * mix(0.6f, 1f, smoothstep(0f, 0.3f, dot(-(_e924), _e912))));
}
let _e931 = phi_6333_;
phi_6332_ = _e931;
}
let _e933 = phi_6332_;
phi_6338_ = _e933;
phi_6336_ = _e794;
if ((_e610 < 0f) && _e843) {
let _e937 = q_8[0u];
let _e940 = q_8[1u];
let _e942 = atan2((_e937 - 0.42f), (_e940 + 0.15f));
let _e944 = q_8[2u];
param_214 = (floor((_e944 * 9.090909f)) + select(7f, 40f, (_e942 > 0f)));
let _e950 = hash11_f((&param_214));
let _e954 = q_8[2u];
param_215 = vec2<f32>((_e942 * 9f), (_e954 * 14f));
let _e957 = noise_f((&param_215));
let _e960 = ((0.16f * (_e950 - 0.5f)) + (0.1f * (_e957 - 0.5f)));
let _e962 = q_8[2u];
let _e973 = q_8[2u];
let _e979 = (max(((abs(_e942) - (_e762 * (0.16f + (0.34f * max((_e962 - 0.25f), 0f))))) + _e960), (((0.3f + (0.5f * (1f - _e762))) - _e973) + (_e960 * 1.5f))) * select(1f, _e817, _e781));
param_216 = (_e820 + 0.004f);
param_217 = _e979;
let _e981 = dtIn_f((&param_216), (&param_217));
let _e982 = d_2[2u];
let _e983 = d_2;
let _e987 = atan2(_e982, max(length(_e983.xy), 0.001f));
let _e989 = d_2[0u];
let _e991 = d_2[1u];
let _e999 = dtAir;
let _e1004 = dtSun;
let _e1008 = d_2[0u];
let _e1009 = d_2[1u];
param_218 = vec2<f32>(((atan2(_e1008, _e1009) * 3f) + (_e576 * 0.006f)), (_e987 * 9f));
let _e1016 = noise_f((&param_218));
let _e1021 = d_2[0u];
let _e1022 = d_2[1u];
let _e1025 = (vec2<f32>(atan2(_e1021, _e1022), _e987) * 34f);
param_219 = floor(_e1025);
let _e1027 = hash22_f((&param_219));
sh2_ = _e1027;
let _e1028 = dtNight;
param_220 = 0f;
param_221 = 0.1f;
param_222 = length(((fract(_e1025) - vec2<f32>(0.2f, 0.2f)) - (_e1027 * 0.6f)));
let _e1035 = dtDn_f((&param_220), (&param_221), (&param_222));
let _e1038 = sh2_[0u];
let _e1043 = dtNight;
let _e1047 = d_2;
let _e1049 = dtNight;
let _e1050 = length((_e1047 - vec3<f32>(0.2236f, 0.6127f, 0.7581f)));
param_223 = 0.005f;
param_224 = (_e1050 - 0.09f);
let _e1052 = dtIn_f((&param_223), (&param_224));
let _e1054 = d_2;
param_225 = (_e1054.xz * 28f);
let _e1057 = noise_f((&param_225));
let _e1068 = dtMud;
let _e1071 = (-(_e806) / vec2(_e817));
param_226 = _e798;
param_227 = vec3<f32>(_e1071.x, _e1071.y, 0.4f);
let _e1075 = dtSoft_f((&param_226), (&param_227));
let _e1077 = dtSun;
let _e1079 = dtNight;
let _e1086 = q_8[2u];
param_228 = vec2<f32>((_e942 * 40f), (_e1086 * 40f));
let _e1089 = noise_f((&param_228));
param_229 = 0.01f;
param_230 = (_e979 - 0.035f);
let _e1094 = dtIn_f((&param_229), (&param_230));
phi_6337_ = _e794;
if (_e981 > 0.5f) {
phi_6337_ = (_e794 + 3f);
}
let _e1103 = phi_6337_;
phi_6338_ = mix(mix(_e933, ((_e1068 * ((_e1075 * 1.5f) + ((_e1077 * 0.9f) * (1f - (_e1079 * 0.5f))))) * (0.55f + (0.5f * _e1089))), vec3((_e1094 * 0.85f))), ((((((_e999 * mix(vec3<f32>(0.85f, 0.76f, 0.66f), vec3<f32>(0.2f, 0.31f, 0.5f), vec3(smoothstep(0f, 1f, _e987)))) + ((_e1004 * exp((-2.2f * length(vec2<f32>((atan2(_e989, _e991) - 0.5f), (_e987 - 0.6f)))))) * 0.45f)) * (0.8f + (0.4f * smoothstep(0.35f, 0.8f, _e1016)))) + vec3((((_e1028 * 1.2f) * _e1035) * step(0.75f, _e1038)))) * (1f - (0.45f * _e1043))) + ((((vec3<f32>(0.5f, 0.5f, 0.48f) * _e1052) * (0.5f + (0.9f * _e1057))) + vec3((0.1f * exp((-5f * _e1050))))) * _e1049)), vec3(_e981));
phi_6336_ = _e1103;
}
let _e1105 = phi_6338_;
let _e1107 = phi_6336_;
let _e1108 = dtL;
let _e1111 = dtL[2u];
let _e1113 = (_e1108.xy / vec2(_e1111));
let _e1114 = o;
let _e1117 = (_e1114.xy + (_e1113 * 3.6f));
let _e1118 = d_2;
let _e1120 = d_2[2u];
let _e1122 = (_e1118.xy - (_e1113 * _e1120));
let _e1124 = max(dot(_e1122, _e1122), 0.00001f);
let _e1125 = dot(_e1117, _e1122);
let _e1128 = dtMouth;
let _e1129 = dtMouth;
let _e1135 = sqrt(max(((_e1125 * _e1125) - (_e1124 * (dot(_e1117, _e1117) - (_e1128 * _e1129)))), 0f));
let _e1148 = dtSun;
let _e1154 = given.uTexture;
let _e1158 = (*p_9);
param_231 = ((_e1158 * 5f) + vec2<f32>(0f, (_e576 * 0.04f)));
let _e1163 = noise_f((&param_231));
phi_6341_ = (_e1105 + ((_e1148 * 0.8f) * (1f - exp(((-(((1f - (0.7f * _e762)) * max((min(((_e1135 - _e1125) / _e1124), _e1107) - max(((-(_e1125) - _e1135) / _e1124), 0f)), 0f))) * ((0.08f + (0.02f * _e550)) + (0.25f * _e1154))) * (0.6f + (0.8f * _e1163)))))));
phi_6340_ = 0i;
loop {
let _e1172 = phi_6341_;
let _e1174 = phi_6340_;
local_13 = _e1172;
if (_e1174 < 10i) {
let _e1176 = f32(_e1174);
if (_e1174 < 3i) {
let _e1178 = dtMany;
phi_6373_ = clamp((1f + _e1178), 0f, 1f);
} else {
if ((_e1174 - (i32(floor((f32(_e1174) / f32(6i)))) * 6i)) == 3i) {
let _e1190 = given.uPhrase;
phi_6372_ = smoothstep(0.02f, 0.4f, _e1190);
} else {
if (_e1174 < 6i) {
let _e1194 = given.uHits;
phi_6371_ = smoothstep(0f, 0.35f, _e1194);
} else {
let _e1196 = dtMany;
let _e1198 = dtLift;
phi_6371_ = max(clamp(_e1196, 0f, 1f), smoothstep(0f, 0.3f, _e1198));
}
let _e1202 = phi_6371_;
phi_6372_ = _e1202;
}
let _e1204 = phi_6372_;
phi_6373_ = _e1204;
}
let _e1206 = phi_6373_;
let _e1212 = (((_e1176 - (floor((_e1176 / 2f)) * 2f)) * 2f) - 1f);
let _e1216 = (((_e576 * 0.22f) * _e1212) + (_e1176 * 2.4f));
let _e1220 = fract(((_e576 * 0.035f) + (_e1176 * 0.083333336f)));
let _e1221 = (_e1176 - 4.5f);
let _e1222 = cos(_e1216);
let _e1225 = sin(_e1216);
let _e1228 = (_e1176 * 3f);
let _e1235 = dtLift;
b_3 = vec3<f32>(((0.5f * _e1222) - 0.08f), ((0.5f * _e1225) + 0.12f), ((1.15f + (0.28f * (_e1228 - (floor((_e1228 / 7f)) * 7f)))) + (0.5f * _e1235)));
let _e1249 = ((_e1174 - (i32(floor((f32(_e1174) / f32(6i)))) * 6i)) == 3i);
phi_6396_ = _e1206;
if _e1249 {
b_3[2u] = (1f + (2.2f * _e1220));
param_232 = 0.85f;
param_233 = 1f;
param_234 = _e1220;
let _e1254 = dtDn_f((&param_232), (&param_233), (&param_234));
phi_6396_ = (_e1206 * (smoothstep(0f, 0.1f, _e1220) * _e1254));
}
let _e1258 = phi_6396_;
phi_6386_ = (vec3<f32>(-(_e1225), _e1222, 0.15f) * _e1212);
if (abs(_e1221) < 1f) {
let _e1261 = (0.5f * _e1221);
let _e1265 = given.uHits;
b_3 = (mix(vec3<f32>(0.4f, (0.5f + _e1261), 1.5f), vec3<f32>(-0.72f, 0.28f, 0.75f), vec3(_e1265)) + vec3((0.2f * _e1221)));
phi_6386_ = vec3<f32>(1f, (0.35f + _e1261), 0.6f);
}
let _e1274 = phi_6386_;
let _e1275 = b_3;
let _e1276 = (_e1275 - _e629);
let _e1278 = max(dot(_e1276, _e634), 0.1f);
let _e1281 = ((_e625 * select(0.085f, 0.115f, _e1249)) / _e1278);
let _e1286 = (vec2<f32>(dot(_e1276, vec3<f32>(0.9928f, -0.1197f, 0f)), dot(_e1276, _e635)) / vec2(_e1278));
let _e1287 = (*p_9);
let _e1289 = (_e1287 - (_e1286 * _e625));
let _e1292 = (length(_e1289) < (_e1281 * 1.25f));
phi_3069_ = _e1292;
if _e1292 {
phi_3069_ = (length(_e1276) < _e1107);
}
let _e1296 = phi_3069_;
phi_6399_ = _e1172;
if _e1296 {
param_235 = _e1289;
param_236 = (vec2<f32>(dot(_e1274, vec3<f32>(0.9928f, -0.1197f, 0f)), dot(_e1274, _e635)) - (_e1286 * dot(_e1274, _e634)));
param_237 = _e1281;
param_238 = (0.72f + (0.28f * sin(((_e576 * 5f) + (_e1176 * 2f)))));
let _e1309 = dtFly_f((&param_235), (&param_236), (&param_237), (&param_238));
fl_1 = _e1309;
let _e1310 = b_3;
param_239 = _e1310;
param_240 = vec3<f32>(0f, 0f, 1f);
let _e1311 = dtSoft_f((&param_239), (&param_240));
let _e1313 = fl_1[1u];
let _e1317 = dtSun;
let _e1318 = b_3;
param_241 = _e1318;
let _e1319 = dtBeam_f((&param_241));
let _e1321 = fl_1[1u];
let _e1326 = fl_1[0u];
phi_6399_ = mix(_e1172, ((_e1311 * (0.24f + (0.36f * _e1313))) + ((_e1317 * _e1319) * (0.7f + _e1321))), vec3((_e1326 * _e1258)));
}
let _e1331 = phi_6399_;
local_14 = _e1331;
continue;
} else {
break;
}
continuing {
let _e1415 = local_14;
phi_6341_ = _e1415;
phi_6340_ = (_e1174 + 1i);
}
}
let _e1334 = fract((_e577 + 0.3f));
let _e1335 = (_e1334 * 25f);
param_242 = ((0.9f * cos(_e1335)) + 0.5f);
let _e1339 = rot_f((&param_242));
let _e1340 = (*p_9);
fa = ((_e1339 * (_e1340 - vec2<f32>((0.02f + (0.07f * sin(_e1335))), (0.24f - (0.62f * _e1334))))) * vec2<f32>(27.777779f, 142.85713f));
let _e1351 = fa[0u];
let _e1353 = fa[0u];
let _e1356 = fa[1u];
fa[1u] = (_e1356 - ((0.6f * _e1351) * _e1353));
let _e1358 = dtSun;
let _e1360 = dtAir;
let _e1363 = dtPx;
let _e1365 = fa;
let _e1366 = fa[0u];
param_243 = (_e1363 * 70f);
param_244 = (length((_e1365 * vec2<f32>(1f, (1f + (0.4f * _e1366))))) - 1f);
let _e1373 = dtIn_f((&param_243), (&param_244));
param_245 = 0.9f;
param_246 = 1f;
param_247 = _e1334;
let _e1376 = dtDn_f((&param_245), (&param_246), (&param_247));
let _e1380 = local_13;
let _e1381 = mix(_e1380, ((_e1358 * 0.7f) + (_e1360 * 0.12f)), vec3(((_e1373 * smoothstep(0f, 0.08f, _e1334)) * _e1376)));
phi_6370_ = _e1381;
if (_e712 > 0.5f) {
let _e1383 = dtAir;
let _e1386 = dtMud;
let _e1387 = dtAir;
phi_6370_ = mix(((vec3<f32>(0.02f, 0.028f, 0.026f) + (_e1383 * 0.02f)) + ((_e1386 * _e1387) * 0.03f)), _e1381, vec3((0.5f + (0.45f * _e710))));
}
let _e1396 = phi_6370_;
return (_e1396 * 1.35f);
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec3<f32>;
var phi_6467_: vec3<f32>;
let _e477 = given.uRes[1u];
dtPx = (1f / _e477);
let _e480 = given.uCue;
dtLift = ((4f * _e480) * (1f - _e480));
let _e486 = given.uOwn[0i];
dtNight = max(-(_e486), 0f);
dtDay = max(_e486, 0f);
let _e492 = given.uOwn[5i];
dtCold = max(-(_e492), 0f);
dtLush = max(_e492, 0f);
let _e498 = given.uOwn[3i];
dtMany = _e498;
let _e501 = given.uOwn[1i];
let _e509 = given.uPad;
dtMud = (mix(vec3<f32>(0.5f, 0.345f, 0.215f), select(vec3<f32>(0.42f, 0.145f, 0.07f), vec3<f32>(0.74f, 0.7f, 0.63f), vec3((_e501 < 0f))), vec3(abs(_e501))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.12f, 0.98f, 0.88f), vec3(_e509)));
let _e514 = given.uVar;
if (_e514 < 0.5f) {
let _e516 = (*p_10);
param_248 = _e516;
let _e517 = dtInside_f((&param_248));
phi_6467_ = _e517;
} else {
let _e518 = (*p_10);
param_249 = _e518;
let _e519 = dtField_f((&param_249));
phi_6467_ = _e519;
}
let _e521 = phi_6467_;
let _e523 = given.uTone;
param_250 = (_e521 * (0.85f + (0.35f * _e523)));
let _e527 = screenOf_f((&param_250));
return _e527;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_251: f32;
var phi_6468_: f32;
let _e475 = given.uStand[0u];
param_251 = _e475;
let _e476 = rot_f((&param_251));
let _e477 = (*p_11);
(*p_11) = (_e476 * _e477);
let _e481 = given.uBend[0u];
if (_e481 > 1.5f) {
let _e483 = (6.2831855f / _e481);
let _e484 = (*p_11);
let _e485 = length(_e484);
if (_e485 > 0.00001f) {
let _e488 = (*p_11)[1u];
let _e490 = (*p_11)[0u];
phi_6468_ = atan2(_e488, _e490);
} else {
phi_6468_ = 0f;
}
let _e493 = phi_6468_;
let _e500 = abs(((_e493 - (floor((_e493 / _e483)) * _e483)) - (3.1415927f / _e481)));
(*p_11) = (vec2<f32>(cos(_e500), sin(_e500)) * _e485);
}
let _e507 = given.uBend[1u];
let _e509 = (*p_11);
let _e510 = (*p_11);
let _e515 = (*p_11);
(*p_11) = (_e515 * max(0.2f, (1f + ((0.55f * _e507) * dot(_e509, _e510)))));
let _e519 = given.uBend[2u];
let _e522 = (*p_11)[1u];
let _e525 = given.uTime;
let _e529 = (*p_11)[1u];
let _e537 = (*p_11)[0u];
let _e542 = (*p_11)[0u];
let _e551 = (*p_11);
(*p_11) = (_e551 + (vec2<f32>((sin(((_e522 * 9f) + (_e525 * 0.53f))) + (0.6f * sin(((_e529 * 21f) - (_e525 * 0.71f))))), (sin(((_e537 * 8f) - (_e525 * 0.47f))) + (0.6f * sin(((_e542 * 19f) + (_e525 * 0.67f)))))) * (0.02f * _e519)));
let _e553 = (*p_11);
let _e556 = given.uStand[3u];
let _e560 = given.uStand;
return ((_e553 / vec2(_e556)) + _e560.yz);
}
fn main_1() {
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec3<f32>;
var param_255: vec2<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: vec3<f32>;
var param_259: vec2<f32>;
var phi_6291_: vec2<f32>;
var phi_6292_: vec3<f32>;
let _e480 = gl_FragCoord_1[0u];
let _e483 = given.uRes[1u];
let _e485 = gl_FragCoord_1[1u];
let _e487 = gl_FragCoord_1;
let _e492 = vec4<f32>(_e480, (_e483 - _e485), _e487.z, _e487.w).xy;
let _e494 = given.uRes;
let _e498 = ((_e492 - (_e494 * 0.5f)) / vec2(_e483));
let _e500 = given.uSize;
let _e503 = (_e498 / vec2((0.5f + _e500)));
let _e505 = given.uWorld;
let _e506 = (_e505 > 0.5f);
phi_6291_ = _e503;
if _e506 {
param_252 = _e503;
let _e507 = worldStand_f((&param_252));
phi_6291_ = _e507;
}
let _e509 = phi_6291_;
param_253 = _e509;
let _e510 = render_f((&param_253));
let _e511 = max(_e510, vec3<f32>(0f, 0f, 0f));
phi_6292_ = _e511;
if _e506 {
param_254 = _e511;
param_255 = _e498;
let _e512 = worldColour_f((&param_254), (&param_255));
phi_6292_ = _e512;
}
let _e514 = phi_6292_;
param_256 = _e514;
let _e516 = given.uHue;
param_257 = _e516;
let _e517 = hueShift_f((&param_256), (&param_257));
param_258 = _e517;
let _e518 = grade_f((&param_258));
let _e520 = given.uTime;
param_259 = (_e492 + vec2((fract(_e520) * 91.7f)));
let _e525 = hash21_f((&param_259));
let _e530 = clamp((_e518 + vec3(((_e525 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e530.x, _e530.y, _e530.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
