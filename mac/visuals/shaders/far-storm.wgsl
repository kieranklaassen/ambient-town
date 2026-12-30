const table_0: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(0f, 0.55f, 0.1f, -0.1f), vec4<f32>(0.1f, -0.1f, -0.08f, -0.75f), vec4<f32>(0.1f, -0.1f, 0.52f, -0.5f), vec4<f32>(0f, 0.55f, -0.55f, 0.85f), vec4<f32>(0f, 0.55f, 0.5f, 0.95f), vec4<f32>(0.06f, 0.2f, -0.45f, 0.02f));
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
var<private> fsInk: array<vec3<f32>, 5>;
var<private> fsSoft: f32;
var<private> fsSunC: vec3<f32>;
var<private> fsAmb: vec3<f32>;
var<private> fsRim: vec3<f32>;
var<private> fsPx: f32;
var<private> fsS: vec2<f32>;
var<private> fsB: vec3<f32>;
var<private> fsShell: array<vec3<f32>, 4>;
var<private> fsAt: array<vec3<f32>, 5>;
var<private> fsBolt: f32;
var<private> fsNear: f32;
var<private> fsT: f32;
var<private> fsWet: f32;
var<private> fsMoon: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e541 = (*p);
(*p) = fract((_e541 * vec2<f32>(105.354f, 406.228f)));
let _e544 = (*p);
let _e545 = (*p);
let _e548 = (*p);
(*p) = (_e548 + vec2(dot(_e544, (_e545 + vec2<f32>(47.04f, 47.04f)))));
let _e552 = (*p)[0u];
let _e554 = (*p)[1u];
return fract((_e552 * _e554));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e541 = (*c);
let _e549 = (*c)[2u];
let _e553 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e541.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e553)) * _e549);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e543 = (*c_1);
let _e548 = (*c_1);
let _e554 = (*c_1)[2u];
let _e556 = (*c_1)[1u];
let _e559 = mix(vec4<f32>(_e543.z, _e543.y, -1f, 0.6666667f), vec4<f32>(_e548.y, _e548.z, 0f, -0.33333334f), vec4(step(_e554, _e556)));
q = _e559;
let _e562 = (*c_1)[0u];
let _e567 = (*c_1)[0u];
let _e572 = q[0u];
let _e573 = (*c_1)[0u];
r = mix(vec4<f32>(_e559.x, _e559.y, _e559.w, _e562), vec4<f32>(_e567, _e559.y, _e559.z, _e559.x), vec4(step(_e572, _e573)));
let _e578 = r[0u];
let _e580 = r[3u];
let _e582 = r[1u];
let _e584 = (_e578 - min(_e580, _e582));
let _e586 = r[2u];
let _e587 = r[3u];
let _e588 = r[1u];
let _e595 = r[0u];
let _e598 = r[0u];
return vec3<f32>(abs((_e586 + ((_e587 - _e588) / ((6f * _e584) + 0.000001f)))), (_e584 / (_e595 + 0.000001f)), _e598);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6885_: bool;
let _e545 = given.uCalm;
let _e546 = (_e545 <= 0f);
phi_6885_ = _e546;
if _e546 {
let _e548 = given.uPull;
phi_6885_ = (_e548 <= 0f);
}
let _e551 = phi_6885_;
if _e551 {
let _e552 = (*c_2);
return _e552;
}
let _e553 = (*c_2);
param = _e553;
let _e554 = gradeToHsv_f((&param));
h = _e554;
let _e556 = given.uArcMid;
let _e558 = given.uArcWide;
let _e560 = h[0u];
let _e568 = h[1u];
let _e571 = h[2u];
param_1 = vec3<f32>(fract((_e556 + (_e558 * sin((6.2831855f * (_e560 - 0.32f)))))), (_e568 * 0.9f), _e571);
let _e573 = gradeToRgb_f((&param_1));
let _e574 = (*c_2);
let _e576 = given.uPull;
(*c_2) = mix(_e574, _e573, vec3(_e576));
let _e579 = (*c_2);
let _e581 = (*c_2);
(*c_2) = mix(_e581, vec3(dot(_e579, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e545));
let _e585 = min(_e545, 0.5f);
let _e586 = (*c_2);
return ((_e586 * (1f - (0.2f * _e585))) + vec3((0.024f * _e585)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e542 = (*turn);
let _e543 = (_e542 * 6.2831855f);
let _e544 = cos(_e543);
let _e545 = (*c_3);
let _e547 = (*c_3);
let _e552 = (*c_3);
return (((_e545 * _e544) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e547) * sin(_e543))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e552)) * (1f - _e544)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e541 = (*c_4);
return dot(_e541, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7455_: f32;
var phi_7456_: vec3<f32>;
var phi_7457_: f32;
let _e545 = (*c_5);
let _e549 = given.uTouch[0u];
(*c_5) = (min(_e545, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e549)));
let _e553 = (*c_5);
let _e556 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e553, vec3((1f + (select(1.1f, 0.7f, (_e556 < 0f)) * _e556)))), vec3<f32>(0f, 0f, 0f));
let _e564 = (*c_5);
param_2 = _e564;
let _e565 = worldLight_f((&param_2));
let _e568 = given.uTouch[3u];
phi_7455_ = _e565;
if (_e568 > 0f) {
let _e570 = (*c_5);
(*c_5) = max((_e570 + vec3((_e568 * (1f - (2f * min(_e565, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e578 = (*c_5);
param_3 = _e578;
let _e579 = worldLight_f((&param_3));
phi_7455_ = _e579;
}
let _e581 = phi_7455_;
let _e583 = given.uToned;
if (_e583 > 0f) {
let _e585 = clamp(_e581, 0f, 1f);
if (_e585 < 0.5f) {
let _e589 = given.uTones[0i];
let _e592 = given.uTones[1i];
phi_7456_ = mix(_e589, _e592, vec3(smoothstep(0f, 0.5f, _e585)));
} else {
let _e598 = given.uTones[1i];
let _e601 = given.uTones[2i];
phi_7456_ = mix(_e598, _e601, vec3(smoothstep(0.5f, 1f, _e585)));
}
let _e606 = phi_7456_;
let _e607 = (*c_5);
(*c_5) = mix(_e607, _e606, vec3(_e583));
}
let _e610 = (*c_5);
param_4 = _e610;
let _e611 = worldLight_f((&param_4));
let _e613 = (*c_5);
let _e616 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e611), _e613, vec3((1f + (select(1.2f, 1f, (_e616 < 0f)) * _e616)))), vec3<f32>(0f, 0f, 0f));
let _e626 = given.uMist[3u];
if (_e626 > 0f) {
let _e629 = (*p_1)[1u];
let _e631 = clamp((0.5f + _e629), 0f, 1f);
let _e633 = given.uMistFrom;
if (_e633 < 0f) {
phi_7457_ = mix(1f, (1f - _e631), -(_e633));
} else {
phi_7457_ = mix(1f, _e631, _e633);
}
let _e640 = phi_7457_;
let _e641 = (*c_5);
let _e643 = given.uMist;
(*c_5) = mix(_e641, _e643.xyz, vec3(clamp((_e626 * mix(1f, (1.4f * _e640), abs(_e633))), 0f, 1f)));
}
let _e652 = (*c_5);
let _e654 = given.uEdge;
let _e655 = (*p_1);
return (_e652 * (1f - (_e654 * smoothstep(0.3f, 1.05f, length((_e655 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e541 = (*light);
(*light) = max(_e541, vec3<f32>(0f, 0f, 0f));
let _e543 = (*light);
let _e544 = (*light);
let _e548 = (*light);
(*light) = ((_e543 * (vec3<f32>(1f, 1f, 1f) + (_e544 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e548));
let _e551 = (*light);
return pow(_e551, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn fsSq_f(k: ptr<function, i32>) -> vec3<f32> {
let _e541 = (*k);
let _e544 = given.uKind[_e541];
let _e545 = (*k);
let _e548 = given.uKind[_e545];
return (_e544 * _e548);
}
fn fsE_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e543 = (*x);
let _e544 = (*a);
let _e546 = (*b);
let _e547 = (*a);
(*x) = clamp(((_e543 - _e544) / (_e546 - _e547)), 0f, 1f);
let _e551 = (*x);
let _e552 = (*x);
let _e554 = (*x);
return ((_e551 * _e552) * (3f - (2f * _e554)));
}
fn fsRock_f(sl: ptr<function, f32>, e: ptr<function, f32>, snow: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: i32;
var param_9: i32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e551 = (*e);
(*e) = max(_e551, 0f);
param_5 = 0.3f;
param_6 = 0.75f;
let _e553 = (*sl);
param_7 = _e553;
let _e554 = fsE_f((&param_5), (&param_6), (&param_7));
(*sl) = _e554;
param_8 = 0i;
let _e555 = fsSq_f((&param_8));
param_9 = 2i;
let _e557 = fsSq_f((&param_9));
let _e560 = (*snow);
let _e561 = (*e);
let _e562 = (*sl);
param_10 = 0.16f;
param_11 = 0f;
param_12 = (_e561 - (0.06f * _e562));
let _e565 = fsE_f((&param_10), (&param_11), (&param_12));
let _e568 = mix(((_e555 * 0.3f) + (_e557 * 0.4f)), vec3<f32>(0.75f, 0.75f, 0.75f), vec3((_e560 * _e565)));
let _e569 = (*sl);
let _e571 = fsSunC;
let _e573 = (*sl);
let _e576 = fsAmb;
let _e581 = fsRim;
let _e582 = (*e);
let _e587 = (*sl);
return ((vec3<f32>(0.002f, 0.003f, 0.005f) + (_e568 * (((vec3<f32>(0.085f, 0.102f, 0.1326f) * _e569) + ((_e571 * 0.8f) * _e573)) + (_e576 * 1.3f)))) + (_e581 * (vec3((0.16f * exp((_e582 * -90f)))) + (_e568 * (0.1f * _e587)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e541 = (*n);
return fract((sin((_e541 * 127.1f)) * 43758.547f));
}
fn fsLine_f(x_1: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
let _e543 = (*x_1);
let _e544 = floor(_e543);
let _e545 = (*x_1);
let _e546 = (_e545 - _e544);
param_13 = _e544;
let _e547 = hash11_f((&param_13));
param_14 = (_e544 + 1f);
let _e549 = hash11_f((&param_14));
return mix(_e547, _e549, ((_e546 * _e546) * (3f - (2f * _e546))));
}
fn fsRidge_f(x_2: ptr<function, f32>) -> f32 {
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
let _e546 = (*x_2);
param_15 = (_e546 * 1.5f);
let _e548 = fsLine_f((&param_15));
let _e552 = (1f - abs(((2f * _e548) - 1f)));
let _e555 = (*x_2);
param_16 = ((_e555 * 0.9f) + 2f);
let _e558 = fsLine_f((&param_16));
let _e562 = (*x_2);
param_17 = (_e562 * 4.1f);
let _e564 = fsLine_f((&param_17));
let _e567 = (*x_2);
param_18 = (_e567 * 11f);
let _e569 = fsLine_f((&param_18));
let _e572 = (*x_2);
param_19 = (_e572 * 31f);
let _e574 = fsLine_f((&param_19));
return ((((((0.17f * _e552) * _e552) * (0.35f + (0.65f * _e558))) + (0.04f * _e564)) + (0.018f * _e569)) + (0.008f * _e574));
}
fn fsAir_f(y: ptr<function, f32>) -> vec3<f32> {
var param_20: i32;
var param_21: i32;
var param_22: i32;
let _e546 = given.uOwn[0i];
param_20 = 0i;
let _e548 = fsSq_f((&param_20));
let _e552 = given.uKind[3i];
let _e555 = (*y);
param_21 = 2i;
let _e564 = fsSq_f((&param_21));
let _e566 = (*y);
param_22 = 1i;
let _e571 = fsSq_f((&param_22));
let _e573 = (*y);
return ((mix((_e548 * 0.6f), ((_e552 * 0.55f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(exp((_e555 * -4.5f)))) * max(_e546, 0f)) + ((((_e564 * 1.5f) * exp((_e566 * -7f))) + ((_e571 * 0.5f) * exp((_e573 * -2.4f)))) * max(-(_e546), 0f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_332_: bool;
var phi_339_: bool;
var phi_346_: bool;
let _e542 = (*uv)[0u];
let _e543 = (_e542 < 0f);
phi_332_ = _e543;
if !(_e543) {
let _e545 = (*uv)[0u];
phi_332_ = (_e545 > 1f);
}
let _e548 = phi_332_;
phi_339_ = _e548;
if !(_e548) {
let _e551 = (*uv)[1u];
phi_339_ = (_e551 < 0f);
}
let _e554 = phi_339_;
phi_346_ = _e554;
if !(_e554) {
let _e557 = (*uv)[1u];
phi_346_ = (_e557 > 1f);
}
let _e560 = phi_346_;
if _e560 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e561 = (*uv);
let _e562 = textureSample(uMapT, uMapS, _e561);
return _e562;
}
fn fsLit_f(P: ptr<function, vec3<f32>>, N: ptr<function, vec3<f32>>, f: ptr<function, f32>, crease: ptr<function, f32>) -> vec3<f32> {
var L: vec3<f32>;
var phi_7067_: vec3<f32>;
var phi_7064_: i32;
var local: vec3<f32>;
let _e545 = (*f);
phi_7067_ = vec3<f32>(0f, 0f, 0f);
phi_7064_ = 0i;
loop {
let _e552 = phi_7067_;
let _e554 = phi_7064_;
let _e556 = fsAt[_e554];
let _e557 = (*P);
L = (_e556 - _e557);
if (_e554 == 2i) {
let _e561 = L[0u];
L[0u] = (_e561 * 0.45f);
}
let _e563 = L;
let _e564 = dot(_e563, _e563);
let _e567 = (*N);
let _e572 = clamp((((dot(_e567, _e563) / sqrt((_e564 + 0.00001f))) + 0.45f) * 0.6896551f), 0f, 1f);
let _e574 = given.uTone;
let _e578 = (1f / (1f + (_e564 * mix(58f, 96f, _e574))));
let _e581 = fsInk[_e554];
let _e587 = (_e552 + ((_e581 * (_e578 * _e578)) * (((_e572 * _e572) * 2.9f) + ((2f * exp((_e545 * -42f))) + 0.18f))));
local = _e587;
continue;
continuing {
let _e588 = (_e554 + 1i);
phi_7067_ = _e587;
phi_7064_ = _e588;
break if !((_e588 < 4i));
}
}
let _e591 = (*crease);
let _e593 = local;
return (_e593 * _e591);
}
fn fsGlow_f(m: ptr<function, f32>, f_1: ptr<function, f32>) -> vec3<f32> {
let _e542 = fsSunC;
let _e543 = (*m);
let _e545 = (*m);
let _e547 = fsAmb;
let _e549 = fsRim;
let _e550 = (*f_1);
let _e554 = given.uVar;
let _e561 = (*f_1);
let _e562 = max(_e561, 0f);
return ((((_e542 * _e543) * _e545) + _e547) + (_e549 * (exp((-(max(_e550, 0f)) * select(130f, 60f, (_e554 > 0.5f)))) + ((0.1f + (0.15f * _e554)) * exp((_e562 * -22f))))));
}
fn fsFacing_f(n_1: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e541 = (*n_1);
let _e542 = (*n_1);
let _e543 = dot(_e541, _e542);
if (_e543 > 0.96f) {
let _e547 = (*n_1);
(*n_1) = (_e547 * sqrt((0.96f / _e543)));
}
let _e549 = (*n_1);
return vec3<f32>(_e549.x, _e549.y, sqrt((1f - min(_e543, 0.96f))));
}
fn fsPair_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e541 = (*p_2);
let _e544 = fract((_e541.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
let _e549 = (_e544 + vec3(dot(_e544, (_e544.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
return fract(((_e549.xx + _e549.yz) * _e549.zy));
}
fn fsTiny_f(q_1: ptr<function, vec2<f32>>, on: ptr<function, vec2<f32>>) -> f32 {
var o: vec2<f32>;
var h_1: vec2<f32>;
var param_23: vec2<f32>;
var phi_7061_: f32;
var local_1: f32;
let _e545 = (*q_1);
let _e547 = floor((_e545 - vec2<f32>(0.5f, 0.5f)));
let _e548 = (*q_1);
(*on) = vec2<f32>(0f, 0f);
o = vec2<f32>(0f, 0f);
phi_7061_ = -9f;
loop {
let _e551 = phi_7061_;
let _e552 = o;
param_23 = (_e547 + _e552);
let _e554 = fsPair_f((&param_23));
h_1 = _e554;
let _e555 = o;
let _e556 = ((_e548 - _e547) - _e555);
let _e560 = max((abs((_e556 - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.7f, 0.7f)), vec2<f32>(0f, 0f));
let _e563 = ((_e556 + vec2<f32>(-0.19999999f, -0.19999999f)) - (_e554 * 0.6f));
let _e565 = h_1[0u];
let _e572 = (((0.95f - (0.35f * _e565)) - dot(_e563, _e563)) - (5f * dot(_e560, _e560)));
let _e575 = fsSoft;
let _e578 = clamp((0.5f + ((0.5f * (_e572 - _e551)) / _e575)), 0f, 1f);
let _e580 = fsSoft;
let _e584 = (mix(_e551, _e572, _e578) + ((_e580 * _e578) * (1f - _e578)));
let _e585 = (*on);
(*on) = mix(_e585, _e563, vec2(_e578));
let _e589 = o[0u];
let _e590 = (_e589 + 1f);
o[0u] = _e590;
local_1 = _e584;
if (_e590 > 1.5f) {
o[0u] = 0f;
let _e593 = o[1u];
o[1u] = (_e593 + 1f);
}
continue;
continuing {
let _e596 = o[1u];
phi_7061_ = _e584;
break if !((_e596 < 1.5f));
}
}
let _e600 = local_1;
return _e600;
}
fn fsHeads_f(q_2: ptr<function, vec2<f32>>, t: ptr<function, f32>, on_1: ptr<function, vec2<f32>>) -> f32 {
var o_1: vec2<f32>;
var h_2: vec2<f32>;
var param_24: vec2<f32>;
var phi_7059_: f32;
var local_2: f32;
let _e546 = (*q_2);
let _e547 = floor(_e546);
let _e548 = (*q_2);
let _e550 = (*t);
(*t) = (_e550 * 0.15915494f);
(*on_1) = vec2<f32>(0f, 0f);
o_1 = vec2<f32>(-1f, -1f);
phi_7059_ = -9f;
loop {
let _e553 = phi_7059_;
let _e554 = o_1;
param_24 = (_e547 + _e554);
let _e556 = fsPair_f((&param_24));
h_2 = _e556;
let _e557 = (*t);
let _e562 = ((fract((vec2(_e557) + _e556)) * 2f) - vec2<f32>(1f, 1f));
let _e563 = o_1;
let _e570 = ((((_e548 - _e547) - _e563) - vec2<f32>(0.5f, 0.5f)) + ((_e562 * 1.44f) * (vec2<f32>(1f, 1f) - abs(_e562))));
let _e572 = h_2[0u];
let _e576 = ((0.95f - (0.35f * _e572)) - dot(_e570, _e570));
let _e579 = fsSoft;
let _e582 = clamp((0.5f + ((0.5f * (_e576 - _e553)) / _e579)), 0f, 1f);
let _e584 = fsSoft;
let _e588 = (mix(_e553, _e576, _e582) + ((_e584 * _e582) * (1f - _e582)));
let _e589 = (*on_1);
(*on_1) = mix(_e589, _e570, vec2(_e582));
let _e593 = o_1[0u];
let _e594 = (_e593 + 1f);
o_1[0u] = _e594;
local_2 = _e588;
if (_e594 > 1.5f) {
o_1[0u] = -1f;
let _e597 = o_1[1u];
o_1[1u] = (_e597 + 1f);
}
continue;
continuing {
let _e600 = o_1[1u];
phi_7059_ = _e588;
break if !((_e600 < 1.5f));
}
}
let _e604 = local_2;
return _e604;
}
fn fsBig_f(x_3: ptr<function, f32>, y_1: ptr<function, f32>, r_1: ptr<function, f32>) {
let _e543 = fsS;
let _e544 = (*x_3);
let _e545 = (*y_1);
let _e547 = (_e543 - vec2<f32>(_e544, _e545));
let _e548 = (*r_1);
let _e550 = (*r_1);
let _e553 = (0.5f * (_e548 - (dot(_e547, _e547) / _e550)));
let _e555 = fsB[2u];
if (_e553 > _e555) {
let _e557 = (*r_1);
let _e559 = (_e547 / vec2(_e557));
fsB = vec3<f32>(_e559.x, _e559.y, _e553);
}
return;
}
fn fsShells_f() {
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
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
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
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
fsB = vec3<f32>(0f, 0f, -1f);
param_25 = -0.1f;
param_26 = 0.13f;
param_27 = 0.075f;
fsBig_f((&param_25), (&param_26), (&param_27));
param_28 = 0.015f;
param_29 = 0.12f;
param_30 = 0.085f;
fsBig_f((&param_28), (&param_29), (&param_30));
param_31 = 0.13f;
param_32 = 0.12f;
param_33 = 0.07f;
fsBig_f((&param_31), (&param_32), (&param_33));
param_34 = -0.035f;
param_35 = 0.215f;
param_36 = 0.065f;
fsBig_f((&param_34), (&param_35), (&param_36));
param_37 = 0.075f;
param_38 = 0.195f;
param_39 = 0.06f;
fsBig_f((&param_37), (&param_38), (&param_39));
param_40 = -0.185f;
param_41 = 0.1f;
param_42 = 0.05f;
fsBig_f((&param_40), (&param_41), (&param_42));
param_43 = 0.205f;
param_44 = 0.095f;
param_45 = 0.045f;
fsBig_f((&param_43), (&param_44), (&param_45));
param_46 = 0.02f;
param_47 = 0.18f;
param_48 = 0.06f;
fsBig_f((&param_46), (&param_47), (&param_48));
let _e645 = fsB;
fsShell[0i] = _e645;
fsB = vec3<f32>(0f, 0f, -1f);
param_49 = -0.075f;
param_50 = 0.27f;
param_51 = 0.07f;
fsBig_f((&param_49), (&param_50), (&param_51));
param_52 = 0.04f;
param_53 = 0.29f;
param_54 = 0.085f;
fsBig_f((&param_52), (&param_53), (&param_54));
param_55 = 0.135f;
param_56 = 0.215f;
param_57 = 0.065f;
fsBig_f((&param_55), (&param_56), (&param_57));
param_58 = -0.14f;
param_59 = 0.195f;
param_60 = 0.06f;
fsBig_f((&param_58), (&param_59), (&param_60));
param_61 = -0.01f;
param_62 = 0.365f;
param_63 = 0.07f;
fsBig_f((&param_61), (&param_62), (&param_63));
param_64 = 0.21f;
param_65 = 0.12f;
param_66 = 0.06f;
fsBig_f((&param_64), (&param_65), (&param_66));
param_67 = -0.245f;
param_68 = 0.095f;
param_69 = 0.045f;
fsBig_f((&param_67), (&param_68), (&param_69));
param_70 = -0.02f;
param_71 = 0.315f;
param_72 = 0.06f;
fsBig_f((&param_70), (&param_71), (&param_72));
param_73 = 0.02f;
param_74 = 0.165f;
param_75 = 0.085f;
fsBig_f((&param_73), (&param_74), (&param_75));
let _e647 = fsB;
fsShell[1i] = _e647;
fsB = vec3<f32>(0f, 0f, -1f);
param_76 = -0.045f;
param_77 = 0.435f;
param_78 = 0.065f;
fsBig_f((&param_76), (&param_77), (&param_78));
param_79 = 0.065f;
param_80 = 0.4f;
param_81 = 0.075f;
fsBig_f((&param_79), (&param_80), (&param_81));
param_82 = -0.105f;
param_83 = 0.345f;
param_84 = 0.06f;
fsBig_f((&param_82), (&param_83), (&param_84));
param_85 = 0.135f;
param_86 = 0.31f;
param_87 = 0.06f;
fsBig_f((&param_85), (&param_86), (&param_87));
param_88 = 0.02f;
param_89 = 0.48f;
param_90 = 0.075f;
fsBig_f((&param_88), (&param_89), (&param_90));
param_91 = -0.225f;
param_92 = 0.15f;
param_93 = 0.04f;
fsBig_f((&param_91), (&param_92), (&param_93));
param_94 = -0.315f;
param_95 = 0.085f;
param_96 = 0.035f;
fsBig_f((&param_94), (&param_95), (&param_96));
let _e649 = fsB;
fsShell[2i] = _e649;
fsB = vec3<f32>(0f, 0f, -1f);
param_97 = 0f;
param_98 = 0.545f;
param_99 = 0.075f;
fsBig_f((&param_97), (&param_98), (&param_99));
param_100 = -0.085f;
param_101 = 0.46f;
param_102 = 0.07f;
fsBig_f((&param_100), (&param_101), (&param_102));
param_103 = 0.105f;
param_104 = 0.47f;
param_105 = 0.07f;
fsBig_f((&param_103), (&param_104), (&param_105));
param_106 = 0.165f;
param_107 = 0.38f;
param_108 = 0.045f;
fsBig_f((&param_106), (&param_107), (&param_108));
param_109 = 0.035f;
param_110 = 0.585f;
param_111 = 0.05f;
fsBig_f((&param_109), (&param_110), (&param_111));
param_112 = 0.27f;
param_113 = 0.09f;
param_114 = 0.035f;
fsBig_f((&param_112), (&param_113), (&param_114));
param_115 = 0f;
param_116 = 0.31f;
param_117 = 0.1f;
fsBig_f((&param_115), (&param_116), (&param_117));
param_118 = 0.02f;
param_119 = 0.17f;
param_120 = 0.1f;
fsBig_f((&param_118), (&param_119), (&param_120));
param_121 = 0.085f;
param_122 = 0.44f;
param_123 = 0.105f;
fsBig_f((&param_121), (&param_122), (&param_123));
param_124 = 0f;
param_125 = 0.23f;
param_126 = 0.1f;
fsBig_f((&param_124), (&param_125), (&param_126));
param_127 = 0.1f;
param_128 = 0.17f;
param_129 = 0.09f;
fsBig_f((&param_127), (&param_128), (&param_129));
let _e651 = fsB;
fsShell[3i] = _e651;
return;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_2: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
let _e546 = (*p_3);
let _e547 = floor(_e546);
let _e548 = (*p_3);
let _e549 = fract(_e548);
f_2 = ((_e549 * _e549) * (vec2<f32>(3f, 3f) - (_e549 * 2f)));
param_130 = _e547;
let _e554 = hash21_f((&param_130));
param_131 = (_e547 + vec2<f32>(1f, 0f));
let _e556 = hash21_f((&param_131));
let _e558 = f_2[0u];
param_132 = (_e547 + vec2<f32>(0f, 1f));
let _e561 = hash21_f((&param_132));
param_133 = (_e547 + vec2<f32>(1f, 1f));
let _e563 = hash21_f((&param_133));
let _e564 = f_2[0u];
let _e567 = f_2[1u];
return mix(mix(_e554, _e556, _e558), mix(_e561, _e563, _e564), _e567);
}
fn fsAnvil_f(s: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var phi_7073_: f32;
var phi_2242_: bool;
var phi_2250_: bool;
var phi_7077_: vec2<f32>;
var phi_7076_: vec2<f32>;
var phi_7075_: f32;
var phi_7074_: f32;
var phi_7078_: vec4<f32>;
let _e589 = (*s)[0u];
if (_e589 < 0f) {
phi_7073_ = -(_e589);
} else {
phi_7073_ = (_e589 * 2.7777777f);
}
let _e594 = phi_7073_;
let _e595 = (0.012f * _e589);
let _e601 = (_e589 * 9f);
param_134 = vec2<f32>(_e601, 2f);
let _e603 = noise_f((&param_134));
let _e606 = (((0.607f + _e595) - (((0.045f * _e594) * _e594) * _e594)) + (0.014f * (_e603 - 0.5f)));
param_135 = vec2<f32>(((_e589 * 6f) + 3f), 5f);
let _e617 = noise_f((&param_135));
let _e620 = (((0.42f + (0.158f * (1f - exp((_e594 * -3.4f))))) - _e595) + (0.02f * (_e617 - 0.5f)));
let _e621 = (_e594 < 1.1f);
phi_2242_ = _e621;
if _e621 {
let _e623 = (*s)[1u];
phi_2242_ = (_e623 < (_e606 + 0.02f));
}
let _e627 = phi_2242_;
phi_2250_ = _e627;
if _e627 {
let _e629 = (*s)[1u];
phi_2250_ = (_e629 > (_e620 - 0.04f));
}
let _e633 = phi_2250_;
phi_7078_ = vec4<f32>(0f, 0f, 0f, 0f);
if _e633 {
let _e635 = given.uTime;
let _e641 = (*s)[1u];
param_136 = vec2<f32>(((_e589 * 5f) - (_e635 * 0.012f)), ((_e641 * 46f) + (_e589 * 3f)));
let _e646 = noise_f((&param_136));
let _e647 = (_e589 * 13f);
let _e650 = (*s)[1u];
param_137 = vec2<f32>((_e647 - (_e635 * 0.020000001f)), ((_e650 * 120f) + _e601));
let _e654 = noise_f((&param_137));
let _e655 = (*s)[1u];
phi_7077_ = vec2<f32>(0f, 0f);
phi_7076_ = vec2<f32>(0f, 0f);
phi_7075_ = 0.5f;
phi_7074_ = 0.5f;
if ((_e655 - _e620) < 0.09f) {
let _e660 = (*s)[1u];
param_138 = vec2<f32>((_e647 - (_e635 * 0.024f)), (_e660 * 21f));
param_139 = (_e635 * 0.03f);
let _e664 = fsHeads_f((&param_138), (&param_139), (&param_140));
let _e665 = param_140;
let _e669 = (*s)[1u];
param_141 = (vec2<f32>(((_e589 * 33f) - (_e635 * 0.036000002f)), (_e669 * 44f)) + _e665);
let _e673 = fsTiny_f((&param_141), (&param_142));
let _e674 = param_142;
phi_7077_ = _e674;
phi_7076_ = _e665;
phi_7075_ = _e664;
phi_7074_ = _e673;
}
let _e676 = phi_7077_;
let _e678 = phi_7076_;
let _e680 = phi_7075_;
let _e682 = phi_7074_;
let _e683 = (*s)[1u];
let _e685 = (_e646 - 0.5f);
let _e688 = (_e682 - 0.5f);
let _e690 = (((_e606 - _e683) + (0.009f * _e685)) + (0.006f * _e688));
let _e691 = (*s)[1u];
let _e699 = ((((_e691 - _e620) + (0.034f * (_e680 - 0.5f))) + (0.012f * _e688)) + (0.012f * _e685));
let _e700 = min(_e690, _e699);
param_143 = 1.02f;
param_144 = 0.55f;
param_145 = ((_e594 + (0.35f * _e685)) + (0.2f * (_e654 - 0.5f)));
let _e706 = fsE_f((&param_143), (&param_144), (&param_145));
param_146 = 0.1f;
param_147 = 0.8f;
param_148 = _e594;
let _e707 = fsE_f((&param_146), (&param_147), (&param_148));
param_149 = 0.05f;
param_150 = 0.4f;
param_151 = _e594;
let _e712 = fsE_f((&param_149), (&param_150), (&param_151));
param_152 = -0.002f;
param_153 = (0.004f + (0.03f * _e707));
param_154 = (_e700 + ((0.012f * (_e654 - 0.6f)) * _e712));
let _e715 = fsE_f((&param_152), (&param_153), (&param_154));
param_155 = 0.9f;
param_156 = 0.2f;
param_157 = _e594;
let _e719 = fsE_f((&param_155), (&param_156), (&param_157));
param_158 = 0.06f;
param_159 = 0f;
param_160 = _e699;
let _e722 = fsE_f((&param_158), (&param_159), (&param_160));
param_161 = 0.03f;
param_162 = 0f;
param_163 = _e690;
let _e728 = fsE_f((&param_161), (&param_162), (&param_163));
param_164 = ((((_e678 * _e722) * 0.8f) + ((_e676 * 0.4f) * _e722)) + vec2<f32>(0f, ((_e728 * 0.8f) - (0.5f * _e722))));
let _e734 = fsFacing_f((&param_164));
let _e738 = (*s)[1u];
param_165 = vec2<f32>(((_e589 * 7f) - (_e635 * 0.016f)), ((((_e738 - _e620) / (max((_e606 - _e620), 0f) + 0.02f)) * 7f) + (2f * _e646)));
let _e748 = noise_f((&param_165));
let _e755 = ((0.45f + (0.5f * _e748)) + ((0.35f * _e646) * (0.6f + (0.4f * _e654))));
param_166 = 0.1f;
param_167 = 0.7f;
param_168 = _e680;
let _e756 = fsE_f((&param_166), (&param_167), (&param_168));
let _e761 = fsMoon;
let _e765 = clamp(((dot(_e734, _e761) * 0.8f) + 0.2f), 0f, 1f);
let _e769 = max(_e690, 0f);
param_169 = _e765;
param_170 = (_e700 * 1.4f);
let _e776 = fsGlow_f((&param_169), (&param_170));
let _e779 = (*s);
let _e783 = max(_e700, 0f);
param_171 = vec3<f32>(_e779.x, _e779.y, -0.06f);
param_172 = _e734;
param_173 = (_e783 * 0.7f);
param_174 = 1f;
let _e785 = fsLit_f((&param_171), (&param_172), (&param_173), (&param_174));
let _e791 = given.uCue;
param_175 = 0.35f;
param_176 = 0f;
param_177 = abs((_e594 - ((1f - _e791) * 1.1f)));
let _e796 = fsE_f((&param_175), (&param_176), (&param_177));
let _e801 = fsInk[2i];
let _e816 = fsInk[4i];
let _e817 = fsNear;
let _e822 = ((((((((vec3<f32>(0.009f, 0.013f, 0.022f) + ((vec3<f32>(0.06f, 0.072000004f, 0.0936f) * _e765) * _e765)) + (vec3<f32>(0.15f, 0.18f, 0.234f) * exp((_e769 * -140f)))) + _e776) * _e755) + (_e785 * _e755)) + ((((((vec3<f32>(0.55f, 0.62f, 0.8f) + (_e801 * 0.5f)) * _e791) * (exp((_e594 * -1.6f)) * (0.45f + (0.55f * _e796)))) * _e755) * (0.45f + (0.55f * exp((_e783 * -30f))))) * 0.75f)) + (((_e816 * _e817) * 0.35f) * _e755)) * mix(1f, (0.4f + (0.6f * _e756)), (_e722 * 0.8f)));
param_178 = -0.6f;
param_179 = -0.1f;
let _e825 = given.uOwn[1i];
param_180 = _e825;
let _e826 = fsE_f((&param_178), (&param_179), (&param_180));
phi_7078_ = vec4<f32>(_e822.x, _e822.y, _e822.z, (((_e715 * _e706) * mix((0.55f + (0.45f * _e654)), 1f, _e719)) * _e826));
}
let _e833 = phi_7078_;
return _e833;
}
fn fsStorm_f(q_3: ptr<function, vec2<f32>>, sky: ptr<function, vec3<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var an: vec4<f32>;
var param_184: vec2<f32>;
var b_1: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var N_1: vec3<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var phi_2687_: bool;
var phi_2759_: bool;
var phi_2765_: bool;
var phi_7106_: vec3<f32>;
var phi_7096_: f32;
var phi_7091_: i32;
var phi_7082_: f32;
var phi_2825_: bool;
var phi_2826_: bool;
var phi_7139_: vec3<f32>;
var phi_7134_: f32;
var phi_7116_: f32;
var phi_7118_: vec2<f32>;
var phi_7120_: f32;
var phi_7127_: f32;
var phi_7153_: f32;
var phi_7150_: vec3<f32>;
var phi_7144_: f32;
var phi_7152_: f32;
var phi_7149_: vec3<f32>;
var phi_7143_: f32;
var phi_7151_: f32;
var phi_7148_: vec3<f32>;
let _e596 = given.uTime;
let _e600 = given.uTravel;
let _e603 = (*q_3);
s_1 = _e603;
let _e605 = given.uLow;
let _e609 = s_1[0u];
s_1[0u] = (_e609 * (1f - (0.07f * _e605)));
param_181 = 0f;
param_182 = 0.5f;
let _e613 = (*q_3)[1u];
param_183 = _e613;
let _e614 = fsE_f((&param_181), (&param_182), (&param_183));
let _e618 = s_1[1u];
s_1[1u] = (_e618 * (1f - ((0.05f * _e605) * _e614)));
an = vec4<f32>(0f, 0f, 0f, 0f);
let _e620 = s_1[1u];
let _e621 = (_e620 > 0.36f);
phi_2687_ = _e621;
if _e621 {
let _e622 = s_1[1u];
phi_2687_ = (_e622 < 0.66f);
}
let _e625 = phi_2687_;
if _e625 {
let _e626 = s_1;
param_184 = _e626;
let _e627 = fsAnvil_f((&param_184));
an = _e627;
}
let _e628 = s_1;
b_1 = _e628;
let _e631 = given.uOwn[1i];
if (_e631 > 0f) {
param_185 = 0.12f;
param_186 = 0.52f;
let _e634 = b_1[1u];
param_187 = _e634;
let _e635 = fsE_f((&param_185), (&param_186), (&param_187));
let _e639 = b_1[0u];
b_1[0u] = (_e639 * mix(1f, mix(2.5f, 0.72f, _e635), _e631));
}
if (_e631 < 0f) {
let _e642 = -(_e631);
let _e645 = b_1[0u];
b_1[0u] = (_e645 * mix(1f, 0.4f, _e642));
let _e648 = b_1[1u];
let _e649 = b_1[1u];
b_1[1u] = mix(_e648, ((_e649 * 1.9f) - 0.02f), _e642);
}
let _e654 = b_1[0u];
param_188 = 0.1f;
param_189 = 0.2f;
let _e657 = b_1[1u];
param_190 = _e657;
let _e658 = fsE_f((&param_188), (&param_189), (&param_190));
let _e660 = (abs(_e654) < mix(0.36f, 0.25f, _e658));
phi_2759_ = _e660;
if _e660 {
let _e661 = b_1[1u];
phi_2759_ = (_e661 < 0.68f);
}
let _e664 = phi_2759_;
phi_2765_ = _e664;
if _e664 {
let _e665 = s_1[1u];
phi_2765_ = (_e665 > 0.05f);
}
let _e668 = phi_2765_;
let _e671 = given.uOwn[2i];
let _e672 = (_e671 > 0f);
let _e676 = exp2((select(vec2<f32>(1.1f, 1.1f), vec2<f32>(-1.8f, 0.4f), vec2(_e672)) * _e671));
let _e680 = (1f - (0.75f * max(abs(_e671), 0f)));
if _e668 {
let _e681 = b_1;
let _e682 = s_1;
param_191 = (_e682 * 13f);
let _e684 = noise_f((&param_191));
let _e685 = s_1;
param_192 = ((_e685 * 13f) + vec2<f32>(41f, 41f));
let _e688 = noise_f((&param_192));
fsS = (_e681 + ((vec2<f32>(_e684, _e688) - vec2<f32>(0.5f, 0.5f)) * 0.034f));
fsShells_f();
}
phi_7106_ = vec3<f32>(0f, 0f, 0f);
phi_7096_ = -1f;
phi_7091_ = 0i;
phi_7082_ = 1f;
loop {
let _e694 = phi_7106_;
let _e696 = phi_7096_;
let _e698 = phi_7091_;
let _e700 = phi_7082_;
let _e701 = (_e700 < 0.01f);
phi_2826_ = _e701;
if !(_e701) {
let _e703 = !(_e668);
phi_2825_ = _e703;
if _e703 {
let _e705 = an[3u];
phi_2825_ = (_e705 <= 0f);
}
let _e708 = phi_2825_;
phi_2826_ = _e708;
}
let _e710 = phi_2826_;
if _e710 {
phi_7151_ = _e700;
phi_7148_ = _e694;
break;
}
phi_7139_ = _e694;
phi_7134_ = _e700;
if (_e698 == 3i) {
let _e713 = an[3u];
let _e715 = an;
param_193 = -0.05f;
param_194 = 0f;
param_195 = _e696;
let _e718 = fsE_f((&param_193), (&param_194), (&param_195));
let _e723 = an[3u];
phi_7139_ = (_e694 + ((_e715.xyz * (_e700 * _e713)) * (1f - (0.5f * _e718))));
phi_7134_ = (_e700 * (1f - _e723));
}
let _e727 = phi_7139_;
let _e729 = phi_7134_;
let _e730 = f32(_e698);
if _e668 {
let _e735 = fsShell[_e698][2u];
phi_7116_ = _e735;
} else {
phi_7116_ = -1f;
}
let _e737 = phi_7116_;
if _e668 {
let _e739 = fsShell[_e698];
phi_7118_ = _e739.xy;
} else {
phi_7118_ = vec2<f32>(0f, 0f);
}
let _e742 = phi_7118_;
phi_7152_ = _e729;
phi_7149_ = _e727;
phi_7143_ = _e737;
if (_e737 > -0.037f) {
let _e748 = vec2<f32>((_e730 * 3.7f), ((_e730 * 5.1f) - (((_e596 * 0.0016f) + (_e600 * 0.0012f)) * 14f)));
let _e749 = s_1;
param_196 = (((_e749 * _e676) * 15f) + _e748);
param_197 = ((_e596 * 0.05f) + _e730);
let _e754 = fsHeads_f((&param_196), (&param_197), (&param_198));
let _e755 = param_198;
phi_7120_ = _e737;
if _e672 {
let _e757 = s_1[1u];
let _e759 = s_1[0u];
param_199 = vec2<f32>(((_e759 * 5f) + _e730), 1f);
let _e763 = noise_f((&param_199));
phi_7120_ = (_e737 + ((_e671 * 0.05f) * (sin((((_e757 * 62f) + (4f * _e763)) + (_e730 * 1.7f))) - 0.3f)));
}
let _e773 = phi_7120_;
let _e774 = (_e754 - 0.45f);
phi_7153_ = _e729;
phi_7150_ = _e727;
phi_7144_ = _e773;
if ((_e773 + (0.044f * _e774)) > -0.015f) {
let _e778 = s_1;
param_200 = ((((_e778 * _e676) * 33f) + (_e748 * 2.2f)) + (_e755 * 1.1f));
let _e785 = fsTiny_f((&param_200), (&param_201));
let _e786 = param_201;
let _e787 = s_1;
param_202 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * ((_e787 * 78f) + (_e786 * 1.1f))) + (_e748 * 5.2f));
let _e794 = fsTiny_f((&param_202), (&param_203));
let _e795 = param_203;
let _e814 = s_1[1u];
let _e822 = s_1[0u];
param_204 = vec2<f32>(((_e822 * 11f) + _e730), 3f);
let _e826 = noise_f((&param_204));
let _e828 = (((((_e814 - 0.062f) - (0.03f * _e754)) - (0.012f * _e785)) - (0.004f * _e794)) - (0.02f * _e826));
let _e830 = min((_e773 + ((((0.044f + (0.03f * max(-(_e671), 0f))) * _e774) + ((0.019f * mix(1f, _e680, step(_e671, 0f))) * (_e785 - 0.5f))) + ((0.008f * _e680) * (_e794 - 0.5f)))), (_e828 * 1.3f));
let _e831 = fsPx;
let _e833 = fsPx;
param_205 = -(_e831);
param_206 = (_e833 * 1.5f);
param_207 = _e830;
let _e835 = fsE_f((&param_205), (&param_206), (&param_207));
let _e843 = s_1[0u];
param_208 = (((((_e742 * 0.5f) + (_e755 * 0.55f)) + (_e786 * 0.42f)) + (((_e795 * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * _e680) * 0.26f)) + vec2<f32>((_e843 * 1.3f), 0f));
let _e847 = fsFacing_f((&param_208));
N_1 = _e847;
let _e848 = (*q_3);
param_209 = 0.1f;
param_210 = 0.75f;
param_211 = (((0.5f * _e754) + (0.35f * _e785)) + (0.15f * _e794));
let _e861 = fsE_f((&param_209), (&param_210), (&param_211));
let _e863 = (0.45f + (0.55f * _e861));
param_212 = 0.02f;
param_213 = 0.1f;
param_214 = _e828;
let _e864 = fsE_f((&param_212), (&param_213), (&param_214));
param_215 = -0.045f;
param_216 = 0f;
param_217 = _e696;
let _e865 = fsE_f((&param_215), (&param_216), (&param_217));
let _e867 = (1f - (0.55f * _e865));
let _e868 = fsMoon;
let _e872 = clamp(((dot(_e847, _e868) * 0.88f) + 0.12f), 0f, 1f);
param_218 = 0.05f;
param_219 = 0.5f;
let _e873 = (*q_3)[1u];
param_220 = _e873;
let _e874 = fsE_f((&param_218), (&param_219), (&param_220));
param_221 = (((_e872 * mix(0.5f, 1f, _e874)) * _e867) * mix(0.3f, 1f, _e864));
param_222 = _e830;
let _e890 = fsGlow_f((&param_221), (&param_222));
let _e895 = max(_e830, 0f);
param_223 = vec3<f32>(_e848.x, _e848.y, ((0.24f - (0.13f * _e730)) + (0.12f * clamp((_e830 * 10f), 0f, 1f))));
param_224 = _e847;
param_225 = _e895;
param_226 = _e863;
let _e896 = fsLit_f((&param_223), (&param_224), (&param_225), (&param_226));
let _e899 = fsInk[4i];
if (_e698 > 0i) {
let _e901 = fsBolt;
let _e913 = fsNear;
phi_7127_ = (((((_e901 * select(1.4f, 3.2f, (_e698 > 1i))) * _e863) * _e863) * (0.4f + (0.6f * exp((_e895 * -18f))))) + (((_e913 * 0.35f) * _e863) * 1.5f));
} else {
let _e918 = fsNear;
phi_7127_ = ((_e918 * (0.12f + exp((_e895 * -45f)))) * _e863);
}
let _e926 = phi_7127_;
let _e930 = given.uCue;
param_227 = 0.25f;
param_228 = 0.6f;
let _e934 = (*q_3)[1u];
param_229 = _e934;
let _e935 = fsE_f((&param_227), (&param_228), (&param_229));
let _e941 = N_1[1u];
let _e946 = (*sky);
let _e948 = given.uSpace;
let _e951 = (*q_3)[1u];
phi_7153_ = (_e729 * (1f - _e835));
phi_7150_ = (_e727 + (mix((((((((vec3<f32>(0.0035f, 0.006f, 0.011f) * (0.5f + _e874)) + (((((vec3<f32>(0.28f, 0.336f, 0.4368f) * _e872) * _e872) * mix(0.25f, 1f, _e874)) * _e867) * mix(0.25f, 1f, _e864))) + (_e890 * mix(0.55f, 1f, _e864))) * _e863) + _e896) + (_e899 * _e926)) + ((((((vec3<f32>(0.5f, 0.58f, 0.8f) * _e930) * 0.22f) * _e863) * _e935) * select(0.4f, 1f, (_e698 > 1i))) * clamp((0.3f + _e941), 0f, 1f))), _e946, vec3(((0.35f + (0.3f * _e948)) * exp((_e951 * -14f))))) * (_e729 * _e835)));
phi_7144_ = _e830;
}
let _e964 = phi_7153_;
let _e966 = phi_7150_;
let _e968 = phi_7144_;
phi_7152_ = _e964;
phi_7149_ = _e966;
phi_7143_ = _e968;
}
let _e970 = phi_7152_;
let _e972 = phi_7149_;
let _e974 = phi_7143_;
continue;
continuing {
let _e976 = (_e698 + 1i);
phi_7106_ = _e972;
phi_7096_ = max(_e696, _e974);
phi_7091_ = _e976;
phi_7082_ = _e970;
phi_7151_ = _e970;
phi_7148_ = _e972;
break if !((_e976 < 4i));
}
}
let _e980 = phi_7151_;
let _e982 = phi_7148_;
let _e983 = (*sky);
return (_e982 + (_e983 * _e980));
}
fn fsRain_f(q_4: ptr<function, vec2<f32>>, sky_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: i32;
var phi_1911_: bool;
let _e565 = (*q_4)[0u];
let _e567 = (*q_4)[1u];
let _e569 = (_e565 + (_e567 * 0.32f));
param_230 = 0.33f;
param_231 = 0.08f;
param_232 = abs((_e569 + 0.03f));
let _e572 = fsE_f((&param_230), (&param_231), (&param_232));
param_233 = -0.5f;
param_234 = 0f;
let _e575 = given.uOwn[5i];
param_235 = _e575;
let _e576 = fsE_f((&param_233), (&param_234), (&param_235));
let _e577 = (_e572 * _e576);
let _e578 = (_e577 > 0f);
phi_1911_ = _e578;
if _e578 {
let _e579 = (*q_4)[1u];
phi_1911_ = (_e579 < 0.17f);
}
let _e582 = phi_1911_;
if _e582 {
let _e585 = given.uTime;
param_236 = vec2<f32>(((_e569 * 11f) + (_e585 * 0.01f)), 1.7f);
let _e589 = noise_f((&param_236));
param_237 = vec2<f32>(((_e569 * 34f) + (_e585 * 0.013f)), 4.7f);
let _e595 = noise_f((&param_237));
param_238 = 0.2f;
param_239 = 0.85f;
param_240 = ((0.65f * _e589) + (0.35f * _e595));
let _e598 = fsE_f((&param_238), (&param_239), (&param_240));
let _e600 = (*q_4)[1u];
let _e602 = fsT;
param_241 = vec2<f32>((_e569 * 210f), ((_e600 * 9f) + (_e602 * 0.6f)));
let _e606 = noise_f((&param_241));
let _e610 = (*q_4)[1u];
let _e612 = fsT;
param_242 = vec2<f32>(((_e569 * 90f) + 3f), ((_e610 * 5f) + (_e612 * 0.4f)));
let _e616 = noise_f((&param_242));
let _e619 = fsWet;
let _e620 = mix(0.45f, ((_e606 * 0.6f) + (_e616 * 0.4f)), _e619);
param_243 = 0.17f;
param_244 = 0.1f;
let _e621 = (*q_4)[1u];
param_245 = _e621;
let _e622 = fsE_f((&param_243), (&param_244), (&param_245));
param_246 = vec2<f32>((_e569 * 23f), 7f);
let _e625 = noise_f((&param_246));
param_247 = 0f;
param_248 = 0.07f;
let _e628 = (*q_4)[1u];
param_249 = _e628;
let _e629 = fsE_f((&param_247), (&param_248), (&param_249));
let _e633 = fsInk[0i];
let _e635 = (*q_4)[0u];
let _e638 = fsAt[0i][0u];
let _e641 = (*q_4)[0u];
let _e642 = fsAt[0i][0u];
let _e650 = (*q_4)[1u];
param_250 = vec2<f32>(((_e569 + 0.26f) * 1.923077f), (0.25f + (_e650 * 4f)));
let _e654 = piece_f((&param_250));
let _e655 = _e654.xyz;
let _e658 = given.uEnergy;
let _e664 = given.uHigh;
let _e670 = fsAmb;
let _e674 = given.uOwn[0i];
param_251 = 2i;
let _e677 = fsSq_f((&param_251));
let _e682 = (*sky_1);
(*sky_1) = mix(_e682, (((((vec3<f32>(0.012f, 0.016f, 0.022f) + ((_e633 * 0.16f) * exp(((-49f * (_e635 - _e638)) * (_e641 - _e642))))) + ((_e655 * _e655) * (0.1f + (0.2f * _e658)))) + ((((vec3<f32>(0.135f, 0.162f, 0.189f) * _e664) * _e620) * _e620) * _e620)) + ((_e670 * 0.8f) + ((_e677 * max(-(_e674), 0f)) * 0.2f))) * (0.75f + (0.5f * _e620))), vec3((((_e577 * (_e622 * mix((0.35f + (0.65f * _e625)), 1f, _e629))) * (0.15f + (0.85f * _e598))) * 0.8f)));
}
let _e693 = (*sky_1);
return _e693;
}
fn fsHang_f(p_4: ptr<function, vec2<f32>>, up: ptr<function, f32>, sky_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_252: f32;
var param_253: f32;
var param_254: f32;
var n_2: vec3<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var phi_7063_: i32;
let _e571 = given.uOwn[6i];
if (_e571 > 0f) {
let _e575 = (0.27f * sqrt(max(_e571, 0.0001f)));
let _e576 = (*p_4);
let _e579 = ((_e576 - vec2<f32>(-0.42f, 0.2f)) / vec2(_e575));
let _e580 = dot(_e579, _e579);
let _e581 = fsPx;
let _e585 = fsPx;
let _e589 = sqrt(_e580);
param_252 = (1f + ((_e581 * 1.5f) / _e575));
param_253 = (1f - ((_e585 * 1.5f) / _e575));
param_254 = _e589;
let _e590 = fsE_f((&param_252), (&param_253), (&param_254));
let _e596 = vec3<f32>(_e579.x, _e579.y, sqrt(max((1f - _e580), 0f)));
n_2 = _e596;
let _e598 = n_2[0u];
let _e601 = n_2[1u];
let _e604 = n_2[1u];
param_255 = (_e596.xy * 3f);
let _e608 = noise_f((&param_255));
param_256 = vec2<f32>(((_e598 * 2f) - (_e601 * 5f)), ((_e604 * 9f) + (2f * _e608)));
let _e612 = noise_f((&param_256));
param_257 = 0f;
param_258 = 0.5f;
let _e615 = n_2[2u];
param_259 = _e615;
let _e616 = fsE_f((&param_257), (&param_258), (&param_259));
param_260 = -0.15f;
param_261 = 0.8f;
param_262 = dot(_e596, vec3<f32>(0.55f, 0.6f, 0.58f));
let _e620 = fsE_f((&param_260), (&param_261), (&param_262));
let _e621 = (*sky_2);
let _e622 = (*sky_2);
let _e626 = given.uKind[3i];
let _e635 = given.uOwn[0i];
param_263 = 0f;
param_264 = 0.07f;
let _e640 = (*up);
param_265 = _e640;
let _e641 = fsE_f((&param_263), (&param_264), (&param_265));
(*sky_2) = mix(_e621, ((_e622 * 0.6f) + (((((_e626 * 0.7f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * (0.62f + ((0.5f * _e612) * _e616))) * (0.05f + (0.9f * _e620))) * mix(0.5f, 0.3f, max(_e635, 0f)))), vec3((_e590 * _e641)));
let _e647 = max((_e589 - 1f), 0f);
param_266 = 0f;
param_267 = 0.07f;
let _e654 = (*up);
param_268 = _e654;
let _e655 = fsE_f((&param_266), (&param_267), (&param_268));
let _e657 = (*sky_2);
(*sky_2) = (_e657 + ((((_e626 * 0.05f) * exp((_e647 * -5f))) * (1f - _e590)) * _e655));
}
if (_e571 < 0f) {
phi_7063_ = 0i;
loop {
let _e661 = phi_7063_;
let _e662 = f32(_e661);
let _e664 = (*p_4)[0u];
let _e665 = (*p_4)[0u];
let _e668 = given.uTime;
let _e676 = (*p_4)[0u];
let _e683 = ((_e664 + (0.09f * sin((((_e665 * 3.1f) + (_e668 * 0.05f)) + (_e662 * 2f))))) + (0.05f * sin((((_e676 * 7.3f) - (_e668 * 0.07f)) + _e662))));
let _e686 = (*p_4)[0u];
let _e695 = (*up);
let _e696 = (_e695 - ((0.1f + (0.13f * _e662)) + (0.1f * sin((((_e686 * 2.2f) + (_e662 * 2.6f)) + (_e668 * 0.03f))))));
param_269 = vec2<f32>(((_e683 * 34f) + (_e662 * 7f)), (_e668 * 0.12f));
let _e702 = noise_f((&param_269));
param_270 = vec2<f32>((_e683 * 7f), ((_e668 * 0.06f) + _e662));
let _e708 = noise_f((&param_270));
let _e711 = (0.35f + ((0.65f * _e702) * (0.5f + _e708)));
let _e715 = given.uKind[3i];
let _e717 = given.uPhrase;
let _e723 = given.uKind[1i];
let _e725 = given.uPad;
param_271 = -0.015f;
param_272 = 0.02f;
param_273 = _e696;
let _e735 = fsE_f((&param_271), (&param_272), (&param_273));
let _e745 = given.uLevel;
let _e749 = (*p_4)[0u];
param_274 = -1.2f;
param_275 = 0.1f;
param_276 = sin((((_e749 * 2.3f) + (_e662 * 4f)) + (_e668 * 0.04f)));
let _e756 = fsE_f((&param_274), (&param_275), (&param_276));
let _e758 = (*sky_2);
(*sky_2) = (_e758 + ((((((mix((_e715 * (0.3f + (0.9f * _e717))), (_e723 * (0.4f + (1.2f * _e725))), vec3(clamp((_e696 * 4f), 0f, 1f))) * -(_e571)) * _e711) * _e735) * exp((-(max(_e696, 0f)) * (6.5f - (2f * _e711))))) * (0.6f + (0.5f * _e745))) * _e756));
continue;
continuing {
let _e760 = (_e661 + 1i);
phi_7063_ = _e760;
break if !((_e760 < 2i));
}
}
}
let _e763 = (*sky_2);
return _e763;
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_277: vec2<f32>;
var param_278: vec2<f32>;
let _e543 = (*p_5);
param_277 = _e543;
let _e544 = hash21_f((&param_277));
let _e545 = (*p_5);
param_278 = ((_e545 + vec2(_e544)) + vec2<f32>(17.3f, 17.3f));
let _e549 = hash21_f((&param_278));
return vec2<f32>(_e544, _e549);
}
fn fsStar_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var h_3: vec2<f32>;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
let _e544 = (*p_6);
let _e545 = (_e544 * 30f);
let _e546 = floor(_e545);
param_279 = _e546;
let _e547 = hash22_f((&param_279));
h_3 = _e547;
let _e553 = fsPx;
let _e556 = (length((((_e545 - _e546) - vec2<f32>(0.2f, 0.2f)) - (_e547 * 0.6f))) / (30f * max(_e553, 0.0011f)));
param_280 = (_e546 + vec2<f32>(7.7f, 7.7f));
let _e558 = hash21_f((&param_280));
let _e559 = (_e558 * _e558);
let _e560 = (_e559 * _e559);
let _e561 = (_e560 * _e560);
let _e562 = (_e561 * _e561);
let _e563 = (_e562 * _e562);
let _e572 = given.uTime;
let _e574 = h_3[0u];
let _e578 = h_3[1u];
return ((_e563 * exp(((-(_e556) * _e556) * (2.2f - (1.2f * _e563))))) * (0.8f + (0.2f * sin(((_e572 * (0.5f + _e574)) + (_e578 * 40f))))));
}
fn fsBranch_f(q_5: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, size: ptr<function, f32>) {
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: vec2<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var phi_1696_: bool;
var phi_7071_: f32;
var phi_7069_: i32;
var local_3: f32;
var local_4: f32;
fsBolt = 0f;
fsNear = 0f;
let _e558 = given.uHits;
let _e561 = (*q_5);
let _e562 = (*at);
let _e564 = (*size);
let _e566 = ((_e561 - _e562) / vec2(_e564));
let _e567 = dot(_e566, _e566);
param_281 = 3.2f;
param_282 = 1.2f;
param_283 = _e567;
let _e568 = fsE_f((&param_281), (&param_282), (&param_283));
let _e569 = (_e558 > 0.01f);
phi_1696_ = _e569;
if _e569 {
phi_1696_ = (_e567 < 3.2f);
}
let _e572 = phi_1696_;
if _e572 {
let _e573 = (_e566 * 3.1f);
param_284 = (_e573 + vec2<f32>(4f, 4f));
let _e575 = noise_f((&param_284));
param_285 = (_e573 + vec2<f32>(19f, 19f));
let _e577 = noise_f((&param_285));
let _e581 = (_e566 * 8f);
param_286 = _e581;
let _e582 = noise_f((&param_286));
param_287 = (_e581 + vec2<f32>(31f, 31f));
let _e584 = noise_f((&param_287));
let _e589 = (_e566 * 21f);
param_288 = _e589;
let _e590 = noise_f((&param_288));
param_289 = (_e589 + vec2<f32>(11f, 11f));
let _e592 = noise_f((&param_289));
phi_7071_ = 9f;
phi_7069_ = 0i;
loop {
let _e599 = phi_7071_;
let _e601 = phi_7069_;
let _e603 = table_0[_e601];
let _e604 = _e603.xy;
let _e606 = table_0[_e601];
let _e608 = (_e606.zw - _e604);
let _e609 = ((_e566 + ((((vec2<f32>(_e575, _e577) - vec2<f32>(0.5f, 0.5f)) * 0.16f) + ((vec2<f32>(_e582, _e584) - vec2<f32>(0.5f, 0.5f)) * 0.1f)) + ((vec2<f32>(_e590, _e592) - vec2<f32>(0.5f, 0.5f)) * 0.05f))) - _e604);
let _e613 = clamp((dot(_e609, _e608) / dot(_e608, _e608)), 0f, 1f);
let _e614 = (_e608 * _e613);
let _e616 = length((_e609 - _e614));
param_290 = (1.5f - _e558);
param_291 = (1.2f - _e558);
param_292 = length(((_e604 + _e614) - vec2<f32>(0f, 0.3f)));
let _e628 = fsE_f((&param_290), (&param_291), (&param_292));
let _e629 = fsBolt;
let _e631 = max((_e616 - (0.006f + ((0.012f * (1f - _e613)) * select(1f, 1.5f, (_e601 < 2i))))), 0f);
fsBolt = max(_e629, (_e628 * ((0.9f * exp((_e631 * -30f))) + (0.5f * exp((_e616 * -8f))))));
let _e646 = min(_e599, (_e616 + ((1f - _e628) * 0.3f)));
local_3 = _e646;
local_4 = _e646;
continue;
continuing {
let _e647 = (_e601 + 1i);
phi_7071_ = _e646;
phi_7069_ = _e647;
break if !((_e647 < 6i));
}
}
let _e651 = local_3;
let _e654 = local_4;
fsNear = ((exp((_e654 * -2.6f)) * _e568) * _e558);
let _e660 = fsBolt;
fsBolt = (_e660 * (_e568 * _e558));
}
return;
}
fn fsAbove_f(q_6: ptr<function, vec2<f32>>, p_7: ptr<function, vec2<f32>>, spill: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: vec3<f32>;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: vec2<f32>;
var param_347: vec3<f32>;
var param_348: vec2<f32>;
var param_349: vec3<f32>;
var phi_7154_: vec3<f32>;
var phi_7155_: vec3<f32>;
var phi_7157_: vec3<f32>;
var phi_3539_: bool;
var phi_7159_: vec3<f32>;
var phi_7160_: i32;
var phi_7158_: vec3<f32>;
var phi_7163_: vec2<f32>;
var phi_7161_: vec2<f32>;
var local_5: vec3<f32>;
let _e602 = given.uOwn[5i];
let _e605 = max(((-2f * _e602) - 1f), 0f);
let _e606 = (0.13f * _e605);
let _e608 = (*q_6);
let _e611 = (_e608 - vec2<f32>(0f, (0.02f + _e606)));
let _e613 = given.uTime;
let _e619 = (*q_6);
param_293 = _e619;
param_294 = vec2<f32>((0.02f + (0.03f * sin((_e613 * 0.07f)))), 0.33f);
param_295 = 0.2f;
fsBranch_f((&param_293), (&param_294), (&param_295));
let _e621 = given.uSpace;
param_296 = 0f;
param_297 = (0.4f + (0.3f * _e621));
let _e625 = (*q_6)[1u];
param_298 = _e625;
let _e626 = fsE_f((&param_296), (&param_297), (&param_298));
let _e629 = (*spill);
let _e632 = (*q_6)[1u];
param_299 = _e632;
let _e633 = fsAir_f((&param_299));
let _e637 = given.uOwn[0i];
let _e642 = given.uKind[3i];
let _e645 = (_e611 - vec2<f32>(0f, 0.2f));
let _e646 = dot(_e645, _e645);
let _e651 = (((mix(vec3<f32>(0.0075f, 0.0125f, 0.0195f), vec3<f32>(0.0012f, 0.0019f, 0.0045f), vec3(_e626)) + (_e629 * 0.003f)) + _e633) + (((_e642 * max(-(_e637), 0f)) * 0.8f) * exp((_e646 * -12f))));
let _e652 = (*q_6)[1u];
phi_7154_ = _e651;
if (_e652 > 0.1f) {
let _e654 = (*p_7);
param_300 = _e654;
let _e655 = fsStar_f((&param_300));
param_301 = 0.1f;
param_302 = 0.5f;
let _e657 = (*q_6)[1u];
param_303 = _e657;
let _e658 = fsE_f((&param_301), (&param_302), (&param_303));
let _e661 = given.uKeys;
phi_7154_ = (_e651 + ((((vec3<f32>(0.75f, 0.82f, 1f) * _e655) * _e658) * (0.5f + (0.8f * _e661))) * (1f - min((max(_e637, 0f) * 3f), 1f))));
}
let _e672 = phi_7154_;
let _e675 = given.uOwn[6i];
phi_7155_ = _e672;
if (_e675 != 0f) {
let _e678 = (*p_7)[1u];
let _e682 = given.uOwn[7i];
let _e686 = (*p_7);
param_304 = _e686;
param_305 = ((_e678 + 0.4f) - (0.3f * max(_e682, 0f)));
param_306 = _e672;
let _e687 = fsHang_f((&param_304), (&param_305), (&param_306));
phi_7155_ = _e687;
}
let _e689 = phi_7155_;
let _e690 = (*q_6)[1u];
phi_7157_ = _e689;
if (_e690 < 0.09f) {
let _e692 = (*q_6);
param_307 = (_e692 * vec2<f32>(26f, 30f));
param_308 = (_e613 * 0.02f);
let _e695 = fsHeads_f((&param_307), (&param_308), (&param_309));
let _e696 = param_309;
let _e698 = (*q_6)[0u];
param_310 = vec2<f32>((((_e698 * 4.5f) + 3f) + (_e613 * 0.0015f)), 0.5f);
let _e704 = noise_f((&param_310));
param_311 = 0.35f;
param_312 = 0.8f;
param_313 = _e704;
let _e705 = fsE_f((&param_311), (&param_312), (&param_313));
let _e707 = (*q_6)[1u];
let _e715 = fsMoon;
let _e717 = clamp(dot(vec3<f32>(_e696.x, _e696.y, 0.5f), _e715), 0f, 1f);
param_314 = (_e717 * 0.6f);
param_315 = 0.2f;
let _e719 = fsGlow_f((&param_314), (&param_315));
let _e722 = (*q_6)[1u];
param_316 = _e722;
let _e723 = fsAir_f((&param_316));
param_317 = 0f;
param_318 = 0.05f;
let _e728 = (*q_6)[1u];
param_319 = _e728;
let _e729 = fsE_f((&param_317), (&param_318), (&param_319));
let _e732 = fsPx;
let _e734 = fsPx;
param_320 = -(_e732);
param_321 = (_e734 * 2f);
param_322 = (((0.052f * _e705) - _e707) + (0.018f * (_e695 - 0.3f)));
let _e736 = fsE_f((&param_320), (&param_321), (&param_322));
phi_7157_ = mix(_e689, (((vec3<f32>(0.008f, 0.012f, 0.019f) + (_e719 * 0.35f)) + (_e723 * 0.7f)) + (((vec3<f32>(0.014f, 0.017f, 0.023f) * _e717) * _e717) * _e729)), vec3((_e736 * 0.85f)));
}
let _e741 = phi_7157_;
let _e742 = (_e605 > 0f);
phi_3539_ = _e742;
if _e742 {
let _e743 = (*q_6)[1u];
phi_3539_ = (_e743 < 0.3f);
}
let _e746 = phi_3539_;
phi_7159_ = _e741;
if _e746 {
let _e747 = (*q_6)[1u];
let _e748 = (_e747 / (0.1f + _e606));
let _e753 = (*q_6)[0u];
let _e768 = (((_e753 - ((0.035f * sin(((_e748 * 3.1f) + (_e613 * 0.13f)))) * (1.2f - _e748))) + (0.004f * sin(((_e748 * 16f) - (_e613 * 0.5f))))) - 0.02f);
let _e777 = ((0.0035f + ((0.02f * _e748) * _e748)) + (((((0.05f * _e748) * _e748) * _e748) * _e748) * _e748));
let _e778 = (_e768 / _e777);
let _e783 = fsPx;
let _e787 = fsPx;
param_323 = (1f + ((2f * _e783) / _e777));
param_324 = ((1f - ((2f * _e787) / _e777)) - (0.25f * _e748));
param_325 = abs(_e778);
let _e794 = fsE_f((&param_323), (&param_324), (&param_325));
param_326 = 0f;
param_327 = 0.12f;
param_328 = ((_e748 - 1.1f) + (1.12f * _e605));
let _e795 = fsE_f((&param_326), (&param_327), (&param_328));
param_329 = 1.3f;
param_330 = 1.1f;
param_331 = _e748;
let _e797 = fsE_f((&param_329), (&param_330), (&param_331));
param_332 = vec2<f32>(((_e778 * 1.5f) - (_e613 * 0.2f)), (((_e748 * 9f) - (_e778 * 2.5f)) - (_e613 * 0.4f)));
let _e808 = noise_f((&param_332));
let _e813 = clamp((0.4f - (0.75f * _e778)), 0f, 1f);
let _e815 = fsInk[0i];
param_333 = (_e813 * 0.75f);
param_334 = (sqrt(max((1f - (_e778 * _e778)), 0f)) * 0.06f);
let _e822 = fsGlow_f((&param_333), (&param_334));
param_335 = 0f;
let _e826 = fsAir_f((&param_335));
let _e830 = mix(((((vec3<f32>(0.006f, 0.009f, 0.014f) + (_e815 * 0.1f)) + (vec3<f32>(0.03f, 0.036f, 0.045f) * _e813)) + (_e822 * 0.75f)) * (0.6f + (0.5f * _e808))), _e826, vec3((0.15f * max(_e637, 0f))));
let _e833 = (*q_6)[1u];
param_336 = 0.07f;
param_337 = 0f;
param_338 = abs(_e768);
let _e838 = fsE_f((&param_336), (&param_337), (&param_338));
let _e843 = (*q_6)[1u];
param_339 = vec2<f32>(((_e768 * 70f) + (_e613 * 0.3f)), ((_e843 * 60f) - (_e613 * 0.7f)));
let _e848 = noise_f((&param_339));
param_340 = 0f;
let _e851 = fsAir_f((&param_340));
param_341 = 0.7f;
param_342 = 1f;
param_343 = _e605;
let _e857 = fsE_f((&param_341), (&param_342), (&param_343));
phi_7159_ = mix(mix(_e741, _e830, vec3(((_e794 * _e795) * _e797))), (((_e830 * 0.5f) + (_e851 * 0.6f)) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3((clamp((((exp((_e833 * -60f)) * _e838) * _e848) * 1.3f), 0f, 1f) * _e857)));
}
let _e862 = phi_7159_;
let _e863 = fsPx;
let _e866 = given.uOwn[3i];
phi_7160_ = select(0i, 1i, (_e866 > 0f));
phi_7158_ = _e862;
loop {
let _e870 = phi_7160_;
let _e872 = phi_7158_;
let _e873 = (*q_6);
let _e874 = (_e870 == 1i);
phi_7163_ = _e611;
phi_7161_ = _e873;
if _e874 {
let _e876 = (*q_6)[0u];
let _e879 = floor(((_e876 * 1.7857143f) + 0.5f));
param_344 = (_e879 + 9f);
let _e881 = hash11_f((&param_344));
let _e884 = ((0.2f + (0.13f * _e881)) * _e866);
let _e885 = (*q_6);
param_345 = (_e879 + 3f);
let _e895 = hash11_f((&param_345));
let _e899 = (((_e885 - vec2<f32>(((_e879 * 0.56f) + 0.09f), 0.01f)) / vec2(_e884)) * vec2<f32>((1.2f - (0.4f * _e881)), (0.85f + (0.3f * _e895))));
fsPx = (_e863 / _e884);
phi_7163_ = _e899;
phi_7161_ = _e899;
}
let _e902 = phi_7163_;
let _e904 = phi_7161_;
param_346 = _e904;
param_347 = _e872;
let _e905 = fsRain_f((&param_346), (&param_347));
param_348 = _e902;
param_349 = _e905;
let _e906 = fsStorm_f((&param_348), (&param_349));
let _e909 = mix(_e872, _e906, vec3(select(1f, 0.75f, _e874)));
fsPx = _e863;
local_5 = _e909;
continue;
continuing {
let _e910 = (_e870 - 1i);
phi_7160_ = _e910;
phi_7158_ = _e909;
break if !((_e910 >= 0i));
}
}
let _e914 = local_5;
return _e914;
}
fn fsPlain_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_350: f32;
var param_351: f32;
var param_352: f32;
var q_7: vec2<f32>;
var mq: vec2<f32>;
var mp: vec2<f32>;
var param_353: vec2<f32>;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: vec3<f32>;
var w: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: vec2<f32>;
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: i32;
var param_380: i32;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var cv: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: vec2<f32>;
var param_406: vec2<f32>;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: vec2<f32>;
var param_412: vec2<f32>;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: vec2<f32>;
var param_417: vec2<f32>;
var param_418: vec2<f32>;
var param_419: f32;
var phi_7166_: vec3<f32>;
var phi_7165_: i32;
var phi_3930_: bool;
var phi_4006_: bool;
var local_6: vec3<f32>;
var phi_7174_: vec3<f32>;
var phi_7171_: vec3<f32>;
var phi_7170_: i32;
var local_7: f32;
var local_8: vec3<f32>;
var phi_7178_: vec3<f32>;
var local_9: vec3<f32>;
var phi_7195_: vec3<f32>;
var phi_7194_: vec3<f32>;
var phi_4561_: bool;
var phi_7192_: vec3<f32>;
var phi_7182_: i32;
var phi_7185_: f32;
var phi_7184_: f32;
var local_10: vec3<f32>;
var phi_7198_: vec3<f32>;
var local_11: vec3<f32>;
var phi_7199_: vec3<f32>;
var local_12: vec3<f32>;
let _e618 = given.uRes[0u];
let _e621 = given.uRes[1u];
let _e622 = (_e618 / _e621);
let _e625 = given.uOwn[7i];
let _e626 = (_e625 > 0f);
param_350 = 0.7f;
param_351 = 1.5f;
param_352 = _e622;
let _e630 = fsE_f((&param_350), (&param_351), (&param_352));
let _e632 = (*p_8);
let _e641 = given.uOwn[3i];
let _e646 = (((_e632 - vec2<f32>((0.2f * _e630), (-0.35f + (select(0.07f, 0.29f, _e626) * _e625)))) * (1f + (select(-1.3f, 0.42f, _e626) * _e625))) * (1f - (0.5f * max(-(_e641), 0f))));
q_7 = _e646;
phi_7166_ = vec3<f32>(0f, 0f, 0f);
phi_7165_ = 0i;
loop {
let _e648 = phi_7166_;
let _e650 = phi_7165_;
let _e652 = fsInk[_e650];
let _e654 = fsAt[_e650];
let _e657 = fsAt[_e650];
let _e665 = (_e648 + (_e652 / vec3((1f + (14f * dot((_e646 - _e654.xy), (_e646 - _e657.xy)))))));
local_6 = _e665;
local_9 = _e665;
local_10 = _e665;
local_11 = _e665;
continue;
continuing {
let _e666 = (_e650 + 1i);
phi_7166_ = _e665;
phi_7165_ = _e666;
break if !((_e666 < 4i));
}
}
mq = _e646;
let _e669 = (*p_8);
mp = _e669;
let _e671 = q_7[1u];
let _e672 = (_e671 <= 0f);
phi_3930_ = _e672;
if _e672 {
let _e675 = given.uOwn[4i];
phi_3930_ = (_e675 > 0f);
}
let _e678 = phi_3930_;
if _e678 {
let _e679 = q_7[1u];
let _e680 = -(_e679);
let _e684 = q_7[0u];
let _e686 = (vec2<f32>(_e684, 1f) * (1f / (0.004f - _e679)));
let _e689 = given.uTime;
param_353 = ((_e686 * vec2<f32>(0.35f, 2.6f)) + vec2<f32>(0f, (_e689 * 0.12f)));
let _e693 = noise_f((&param_353));
param_354 = ((_e686 * vec2<f32>(1.3f, 9f)) - vec2<f32>(0f, (_e689 * 0.2f)));
let _e700 = noise_f((&param_354));
let _e703 = (((_e693 - 0.5f) * 0.6f) + ((_e700 - 0.5f) * 0.4f));
let _e704 = q_7[0u];
mq = vec2<f32>((_e704 + ((_e703 * _e680) * 0.12f)), ((_e680 * (1.35f + (_e703 * 0.7f))) + 0.003f));
let _e714 = mq[1u];
let _e715 = q_7[1u];
let _e718 = mp[1u];
mp[1u] = (_e718 + (_e714 - _e715));
}
let _e720 = q_7[1u];
let _e721 = (_e720 > 0f);
phi_4006_ = _e721;
if !(_e721) {
let _e725 = given.uOwn[4i];
phi_4006_ = (_e725 > 0f);
}
let _e728 = phi_4006_;
phi_7174_ = vec3<f32>(0f, 0f, 0f);
if _e728 {
let _e729 = mq;
param_355 = _e729;
let _e730 = mp;
param_356 = _e730;
let _e732 = local_6;
param_357 = _e732;
let _e733 = fsAbove_f((&param_355), (&param_356), (&param_357));
phi_7174_ = _e733;
}
let _e735 = phi_7174_;
let _e736 = q_7[1u];
if (_e736 > 0f) {
phi_7194_ = _e735;
} else {
let _e738 = q_7[1u];
let _e739 = -(_e738);
let _e740 = (0.004f - _e738);
let _e743 = q_7[0u];
let _e747 = vec2<f32>(((_e743 * (0.1f / _e740)) * 10f), (1f / _e740));
w = _e747;
param_358 = 0.004f;
param_359 = 0.1f;
param_360 = _e739;
let _e748 = fsE_f((&param_358), (&param_359), (&param_360));
let _e750 = w[1u];
let _e753 = w[0u];
param_361 = (floor(((_e750 * 0.32f) + (0.25f * sin((_e753 * 0.05f))))) + 3f);
let _e760 = hash11_f((&param_361));
let _e764 = (_e747 * vec2<f32>(1.6f, 5f));
param_362 = _e764;
let _e765 = noise_f((&param_362));
param_363 = (_e747 * vec2<f32>(5f, 17f));
let _e768 = noise_f((&param_363));
param_364 = ((_e747 * vec2<f32>(0.1f, 0.42f)) + vec2<f32>(3f, 3f));
let _e777 = noise_f((&param_364));
param_365 = (_e747 * vec2<f32>(0.5f, 1.9f));
let _e780 = noise_f((&param_365));
param_366 = 0.5f;
param_367 = 0.75f;
param_368 = ((_e777 * 0.75f) + (0.25f * mix(0.5f, _e780, _e748)));
let _e784 = fsE_f((&param_366), (&param_367), (&param_368));
param_369 = 0.16f;
param_370 = 0.03f;
param_371 = _e739;
let _e785 = fsE_f((&param_369), (&param_370), (&param_371));
param_372 = 0f;
param_373 = 0.02f;
param_374 = _e739;
let _e787 = fsE_f((&param_372), (&param_373), (&param_374));
let _e788 = ((_e784 * _e785) * _e787);
phi_7171_ = vec3<f32>(0f, 0f, 0f);
phi_7170_ = 0i;
loop {
let _e790 = phi_7171_;
let _e792 = phi_7170_;
let _e793 = q_7[0u];
let _e796 = fsAt[_e792][0u];
let _e802 = (((_e793 - (_e796 * 1.3f)) * 5f) / (1f + (_e738 * -5f)));
let _e804 = (1f + (_e802 * _e802));
let _e806 = fsInk[_e792];
let _e811 = (_e738 * 7f);
let _e814 = fsAt[_e792][1u];
let _e818 = (_e790 + ((_e806 / vec3((_e804 * sqrt(_e804)))) * exp((_e811 - _e814))));
local_7 = _e811;
local_8 = _e818;
continue;
continuing {
let _e819 = (_e792 + 1i);
phi_7171_ = _e818;
phi_7170_ = _e819;
break if !((_e819 < 4i));
}
}
let _e823 = fsInk[4i];
let _e825 = q_7[0u];
let _e826 = q_7[0u];
let _e833 = local_7;
let _e837 = local_8;
let _e840 = (*p_8)[0u];
let _e846 = exp((_e738 * 9f));
param_375 = vec2<f32>(clamp(((_e840 / min(_e622, 1.8f)) + 0.5f), 0f, 1f), (1f - _e846));
let _e849 = piece_f((&param_375));
let _e850 = _e849.xyz;
let _e862 = q_7[0u];
let _e863 = q_7[0u];
param_376 = 0f;
param_377 = 0.05f;
param_378 = _e739;
let _e871 = fsE_f((&param_376), (&param_377), (&param_378));
param_379 = 2i;
let _e872 = fsSq_f((&param_379));
param_380 = 0i;
let _e873 = fsSq_f((&param_380));
param_381 = _e764;
let _e876 = noise_f((&param_381));
let _e884 = fsSunC;
let _e886 = fsAmb;
let _e888 = fsRim;
param_382 = 0f;
let _e892 = fsAir_f((&param_382));
param_383 = 0.05f;
let _e898 = fsAir_f((&param_383));
let _e902 = (((((vec3<f32>(0.003f, 0.0045f, 0.0048f) * (0.5f + (0.9f * _e760))) * (0.7f + (0.6f * mix(0.5f, ((_e765 * 0.6f) + (0.4f * _e768)), _e748)))) + (((_e850 * _e850) * 0.012f) * (0.3f + _e760))) + (((_e837 + (((_e823 * 0.4f) / vec3((1f + ((_e825 * _e826) * 30f)))) * exp(_e833))) * ((0.006f * (0.4f + _e760)) + (0.2f * _e788))) + ((vec3<f32>(0.01f, 0.014f, 0.019f) * _e788) / vec3((1f + ((_e862 * _e863) * 3f)))))) + (((((mix(_e872, _e873, vec3(_e760)) * (0.25f + (0.5f * mix(0.5f, _e876, _e748)))) * (0.6f + (0.8f * _e760))) * (((_e884 * 0.4f) + _e886) + (_e888 * 0.04f))) + ((_e892 * exp((_e738 * 22f))) * 0.7f)) + ((_e898 * _e788) * 0.5f)));
let _e905 = given.uOwn[4i];
phi_7178_ = _e902;
if (_e905 > 0f) {
param_384 = 0f;
let _e910 = fsAir_f((&param_384));
phi_7178_ = mix(_e902, ((_e735 * (0.55f + (0.4f * _e846))) + (_e910 * 0.03f)), vec3(_e905));
}
let _e916 = phi_7178_;
let _e918 = (1f - abs(_e905));
let _e928 = (0.0006f + (_e738 * -0.022f));
let _e929 = fsPx;
let _e932 = fsPx;
let _e934 = q_7[0u];
param_385 = (_e928 + (_e929 * 1.5f));
param_386 = (_e928 - _e932);
param_387 = abs((_e934 - ((-0.03f - (_e738 * -1.9f)) + ((_e738 * -0.75f) * sin((0.2f / (0.035f - _e738)))))));
let _e937 = fsE_f((&param_385), (&param_386), (&param_387));
let _e938 = (_e937 * _e918);
let _e939 = fsAmb;
let _e942 = fsSunC;
param_388 = 0f;
let _e945 = fsAir_f((&param_388));
let _e949 = local_9;
let _e958 = (*p_8)[0u];
let _e959 = (_e958 * 24f);
let _e960 = floor(_e959);
param_389 = (_e960 + 2f);
let _e962 = hash11_f((&param_389));
param_390 = (_e960 + 8f);
let _e966 = hash11_f((&param_390));
let _e975 = fsPx;
let _e977 = (vec2<f32>(((((_e959 - _e960) - 0.2f) - (0.6f * _e966)) * 0.041666668f), ((-0.004f - _e738) - ((0.02f * _e962) * _e962))) / vec2(_e975));
let _e980 = dot(_e977, _e977);
let _e986 = given.uKeys;
param_391 = (_e960 + 5f);
let _e991 = hash11_f((&param_391));
let _e994 = (mix(_e916, ((((vec3<f32>(0.026f, 0.033f, 0.042f) + (_e939 * 0.7f)) + (_e942 * 0.12f)) + (_e945 * 0.15f)) + ((_e949 * 0.05f) * exp((_e738 * 5f)))), vec3((_e938 * 0.8f))) + ((((vec3<f32>(1f, 0.7f, 0.38f) * step(0.8f, _e962)) * exp((_e980 * -0.4f))) * (0.025f + (1.2f * _e986))) * (0.5f + _e991)));
phi_7195_ = _e994;
if (_e918 > 0.01f) {
let _e997 = given.uTime;
let _e1000 = fract(((_e997 * 0.00625f) + 0.45f));
let _e1002 = (1f / mix(120f, 9f, _e1000));
let _e1003 = (_e1002 - 0.004f);
param_392 = 0f;
param_393 = 0.1f;
param_394 = _e1000;
let _e1014 = fsE_f((&param_392), (&param_393), (&param_394));
param_395 = 1f;
param_396 = 0.9f;
param_397 = _e1000;
let _e1015 = fsE_f((&param_395), (&param_396), (&param_397));
let _e1018 = (0.0011f + (0.012f * _e1003));
let _e1021 = ((_e646 - vec2<f32>(((-0.03f - (1.9f * _e1003)) + ((_e1003 * 0.75f) * sin((0.2f / (_e1002 + 0.031f))))), (0.004f - _e1002))) - vec2<f32>(0f, _e1018));
cv = _e1021;
let _e1022 = length(_e1021);
let _e1025 = given.uMic;
let _e1037 = ((_e1022 * _e1022) + 0.00004f);
let _e1043 = cv[1u];
let _e1051 = cv[1u];
phi_7195_ = (_e994 + ((((vec3<f32>(1f, 0.74f, 0.42f) * (_e1014 * _e1015)) * (0.55f + (0.9f * _e1025))) * _e918) * (((exp(((-(_e1022) * _e1022) / (_e1018 * _e1018))) * 1.3f) + (0.0000066f / _e1037)) + (((_e938 * 0.1f) * exp((-(abs(_e1043)) / ((0.06f * _e1003) + 0.003f)))) * step(_e1051, 0f)))));
}
let _e1058 = phi_7195_;
phi_7194_ = _e1058;
}
let _e1060 = phi_7194_;
let _e1063 = given.uOwn[4i];
let _e1064 = (_e1063 < 0f);
phi_4561_ = _e1064;
if _e1064 {
let _e1065 = q_7[1u];
phi_4561_ = (_e1065 < 0.25f);
}
let _e1068 = phi_4561_;
phi_7198_ = _e1060;
if _e1068 {
phi_7192_ = _e1060;
phi_7182_ = 0i;
loop {
let _e1070 = phi_7192_;
let _e1072 = phi_7182_;
let _e1073 = f32(_e1072);
let _e1075 = q_7[0u];
let _e1080 = ((_e1075 * (2.6f - (_e1073 * 0.6f))) + (_e1073 * 7.3f));
param_398 = _e1080;
let _e1081 = fsRidge_f((&param_398));
let _e1083 = (0.6f + (0.3f * _e1073));
let _e1084 = (_e1081 * _e1083);
param_399 = (_e1080 + 0.03f);
let _e1086 = fsRidge_f((&param_399));
let _e1087 = (_e1086 * _e1083);
phi_7185_ = _e1087;
phi_7184_ = _e1084;
if (_e1072 == 0i) {
let _e1091 = q_7[0u];
let _e1095 = q_7[0u];
let _e1096 = abs(_e1095);
let _e1102 = (_e1080 * 11f);
param_400 = vec2<f32>(_e1102, 9f);
let _e1104 = noise_f((&param_400));
let _e1108 = q_7[0u];
let _e1113 = q_7[0u];
let _e1115 = abs((_e1113 + 0.0115f));
param_401 = vec2<f32>((_e1102 + 0.33f), 9f);
let _e1123 = noise_f((&param_401));
phi_7185_ = max(_e1087, (((0.2f - (0.5f * abs((_e1108 + 0.0115f)))) - (0.05f * exp((_e1115 * -30f)))) + (0.02f * _e1123)));
phi_7184_ = max(_e1084, (((0.2f - (0.5f * abs(_e1091))) - (0.05f * exp((_e1096 * -30f)))) + (0.02f * _e1104)));
}
let _e1128 = phi_7185_;
let _e1130 = phi_7184_;
let _e1136 = q_7[1u];
let _e1137 = (((((_e1130 - (0.01f + (0.065f * _e1073))) + 0.12f) * -(_e1063)) - 0.12f) - _e1136);
let _e1138 = fsPx;
param_402 = -(_e1138);
let _e1140 = fsPx;
param_403 = _e1140;
param_404 = _e1137;
let _e1141 = fsE_f((&param_402), (&param_403), (&param_404));
let _e1146 = exp((_e1137 * -12f));
let _e1152 = q_7[1u];
param_405 = vec2<f32>(((_e1080 * 9f) - (_e1137 * 20f)), (_e1152 * 30f));
let _e1155 = noise_f((&param_405));
let _e1162 = q_7[1u];
param_406 = vec2<f32>(((_e1080 * 33f) + (_e1137 * 30f)), (_e1162 * 80f));
let _e1165 = noise_f((&param_406));
let _e1169 = clamp((((0.5f + (((_e1128 - _e1130) * 12f) * _e1146)) + (0.5f * (_e1155 - 0.5f))) + (0.4f * (_e1165 - 0.5f))), 0f, 1f);
param_407 = _e1169;
param_408 = _e1137;
param_409 = 0.3f;
let _e1170 = fsRock_f((&param_407), (&param_408), (&param_409));
let _e1172 = local_10;
param_410 = 0.03f;
let _e1177 = fsAir_f((&param_410));
let _e1187 = mix(_e1070, mix((_e1170 + (((_e1172 * 0.05f) * _e1169) * _e1146)), (_e1177 + vec3<f32>(0.008f, 0.011f, 0.016f)), vec3(((0.6f - (0.22f * _e1073)) * exp((_e1137 * -6f))))), vec3(_e1141));
local_12 = _e1187;
continue;
continuing {
let _e1188 = (_e1072 + 1i);
phi_7192_ = _e1187;
phi_7182_ = _e1188;
break if !((_e1188 < 3i));
}
}
let _e1316 = local_12;
phi_7198_ = _e1316;
}
let _e1192 = phi_7198_;
let _e1195 = given.uOwn[5i];
phi_7199_ = _e1192;
if (_e1195 > 0f) {
let _e1198 = (*p_8)[0u];
let _e1200 = (*p_8)[1u];
let _e1202 = (_e1198 + (_e1200 * 0.16f));
let _e1203 = fsT;
let _e1207 = given.uTime;
let _e1210 = (*p_8)[1u];
param_411 = vec2<f32>(((_e1202 * 3.4f) - (_e1207 * 0.012f)), ((_e1210 * 0.5f) + 3f));
let _e1214 = noise_f((&param_411));
let _e1219 = (*p_8)[1u];
param_412 = vec2<f32>(((_e1202 * 13f) - (_e1207 * 0.02f)), ((_e1219 * 0.6f) + (_e1203 * 0.05f)));
let _e1224 = noise_f((&param_412));
param_413 = 0.3f;
param_414 = 0.8f;
param_415 = ((_e1214 * 0.65f) + (0.35f * _e1224));
let _e1227 = fsE_f((&param_413), (&param_414), (&param_415));
let _e1229 = (*p_8)[1u];
param_416 = vec2<f32>((_e1202 * 150f), ((_e1229 * 3.5f) + _e1203));
let _e1233 = noise_f((&param_416));
let _e1237 = (*p_8)[1u];
param_417 = vec2<f32>(((_e1202 * 70f) + 9f), ((_e1237 * 2f) + (_e1203 * 0.7f)));
let _e1242 = noise_f((&param_417));
let _e1245 = fsWet;
let _e1246 = mix(0.45f, ((_e1233 * 0.6f) + (0.4f * _e1242)), _e1245);
let _e1247 = (*p_8)[0u];
let _e1252 = (*p_8)[1u];
param_418 = vec2<f32>(clamp(((_e1247 / min(_e622, 1.8f)) + 0.5f), 0f, 1f), clamp((0.5f - _e1252), 0f, 1f));
let _e1256 = piece_f((&param_418));
param_419 = 0.12f;
let _e1257 = fsAir_f((&param_419));
let _e1260 = fsAmb;
let _e1264 = local_11;
let _e1267 = _e1256.xyz;
let _e1271 = given.uEnergy;
let _e1279 = given.uHigh;
phi_7199_ = mix(_e1192, (((((vec3<f32>(0.016f, 0.021f, 0.028f) + (_e1257 * 0.8f)) + (_e1260 * 0.3f)) + (_e1264 * 0.025f)) + (((_e1267 * _e1267) * 0.12f) * (0.4f + _e1271))) * ((0.6f + ((0.8f * _e1246) * _e1246)) + ((0.3f * _e1279) * _e1246))), vec3(((_e1195 * (0.25f + (0.6f * _e1227))) * (0.72f + (0.28f * _e1246)))));
}
let _e1293 = phi_7199_;
return _e1293;
}
fn fsTops_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_420: f32;
var param_421: f32;
var param_422: vec2<f32>;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: vec3<f32>;
var param_429: vec2<f32>;
var param_430: vec2<f32>;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: i32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: vec2<f32>;
var param_440: vec2<f32>;
var param_441: f32;
var q_8: vec2<f32>;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: vec2<f32>;
var param_451: f32;
var param_452: vec2<f32>;
var param_453: vec2<f32>;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: vec2<f32>;
var param_464: vec2<f32>;
var param_465: vec2<f32>;
var param_466: vec2<f32>;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: vec2<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var N_2: vec3<f32>;
var param_480: vec2<f32>;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: vec2<f32>;
var L_1: vec3<f32>;
var param_491: f32;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var param_495: f32;
var param_496: f32;
var param_497: f32;
var param_498: vec2<f32>;
var param_499: vec2<f32>;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: f32;
var param_505: f32;
var param_506: f32;
var param_507: f32;
var param_508: f32;
var param_509: f32;
var param_510: vec2<f32>;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: f32;
var param_517: f32;
var param_518: f32;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: vec2<f32>;
var param_524: vec2<f32>;
var param_525: vec2<f32>;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: f32;
var param_530: f32;
var param_531: f32;
var phi_7200_: vec3<f32>;
var phi_7201_: vec3<f32>;
var phi_7419_: vec3<f32>;
var phi_7379_: f32;
var phi_7341_: f32;
var phi_7319_: vec3<f32>;
var phi_7301_: f32;
var phi_7267_: f32;
var phi_7207_: i32;
var phi_7203_: f32;
var phi_7318_: vec3<f32>;
var phi_7300_: f32;
var phi_7266_: f32;
var phi_7206_: i32;
var phi_7202_: f32;
var phi_7378_: f32;
var phi_7340_: f32;
var phi_5280_: bool;
var phi_7215_: vec2<f32>;
var phi_7212_: f32;
var phi_7210_: f32;
var phi_7225_: f32;
var phi_7218_: vec2<f32>;
var phi_7250_: vec2<f32>;
var phi_7228_: f32;
var phi_7237_: f32;
var phi_7306_: f32;
var phi_7275_: vec3<f32>;
var phi_7273_: vec3<f32>;
var phi_7269_: i32;
var phi_7271_: f32;
var local_13: vec3<f32>;
var phi_5978_: bool;
var phi_7283_: vec3<f32>;
var local_14: vec3<f32>;
var phi_7406_: vec3<f32>;
var phi_7337_: f32;
var phi_7449_: f32;
var phi_7405_: vec3<f32>;
var phi_7336_: f32;
var phi_7448_: f32;
var phi_7404_: vec3<f32>;
var phi_7335_: f32;
var phi_6125_: bool;
var phi_6126_: bool;
var phi_7446_: f32;
var phi_7411_: i32;
var phi_7402_: vec3<f32>;
var phi_7376_: f32;
var phi_7368_: f32;
var phi_7363_: f32;
var phi_7338_: f32;
var phi_6135_: bool;
var phi_6149_: bool;
var phi_7416_: vec3<f32>;
var phi_7414_: f32;
var phi_7417_: f32;
var phi_7415_: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
let _e658 = given.uOwn[7i];
let _e659 = max(_e658, 0f);
let _e661 = (*p_9)[0u];
let _e663 = (*p_9)[0u];
let _e668 = (*p_9)[0u];
let _e670 = (*p_9)[0u];
let _e675 = ((0.2f - (((0.12f + (_e659 * (0.35f + ((0.9f * _e661) * _e663)))) * _e668) * _e670)) - (0.32f * min(_e658, 0f)));
let _e677 = (*p_9)[1u];
let _e678 = (_e677 - _e675);
let _e679 = max(_e678, 0f);
param_420 = 0.04f;
let _e680 = fsAir_f((&param_420));
let _e682 = (vec3<f32>(0.006f, 0.015f, 0.021f) + (_e680 * 0.6f));
param_421 = _e679;
let _e688 = fsAir_f((&param_421));
let _e695 = given.uTravel;
let _e697 = (_e678 - 0.002f);
let _e703 = given.uMic;
let _e707 = (((vec3<f32>(0.0012f, 0.0018f, 0.0042f) + (_e682 * exp((_e679 * -13f)))) + (_e688 * exp(((_e679 * -2.5f) * _e659)))) + ((vec3<f32>(0.02f, 0.046f, 0.034f) * exp(((-3800f * _e697) * _e697))) * (0.7f + (0.5f * _e703))));
phi_7200_ = _e707;
if (_e678 > 0.04f) {
let _e709 = (*p_9);
param_422 = _e709;
let _e710 = fsStar_f((&param_422));
param_423 = 0.04f;
param_424 = 0.2f;
param_425 = _e678;
let _e712 = fsE_f((&param_423), (&param_424), (&param_425));
let _e715 = given.uKeys;
let _e721 = given.uOwn[0i];
phi_7200_ = (_e707 + ((((vec3<f32>(0.75f, 0.82f, 1f) * _e710) * _e712) * (0.5f + (0.8f * _e715))) * (1f - min((max(_e721, 0f) * 3f), 1f))));
}
let _e729 = phi_7200_;
let _e732 = given.uOwn[6i];
phi_7201_ = _e729;
if ((_e732 != 0f) && (_e678 > -0.06f)) {
let _e736 = (*p_9);
param_426 = _e736;
param_427 = _e679;
param_428 = _e729;
let _e737 = fsHang_f((&param_426), (&param_427), (&param_428));
phi_7201_ = _e737;
}
let _e739 = phi_7201_;
let _e742 = given.uOwn[0i];
let _e747 = given.uKind[3i];
let _e749 = (*p_9)[0u];
let _e752 = (*p_9)[0u];
let _e760 = (_e739 + ((_e747 * max(-(_e742), 0f)) * exp(((((0.2f - _e749) * (_e752 - 0.2f)) * 5f) - (_e679 * 11f)))));
let _e763 = given.uOwn[4i];
let _e764 = (_e763 > 0f);
let _e765 = fsPx;
phi_7419_ = _e760;
if (_e764 && (_e678 < _e765)) {
let _e770 = (0.5f / max(-(_e678), 0.004f));
let _e771 = (*p_9)[0u];
let _e774 = vec2<f32>((_e771 * _e770), (_e770 + (_e695 * 0.02f)));
let _e777 = given.uTime;
param_429 = ((_e774 * vec2<f32>(13f, 23f)) + vec2((_e777 * 0.05f)));
let _e781 = noise_f((&param_429));
param_430 = ((_e774 * vec2<f32>(45f, 73f)) - vec2((_e777 * 0.11f)));
let _e786 = noise_f((&param_430));
param_431 = 3f;
param_432 = 0.8f;
param_433 = _e770;
let _e788 = fsE_f((&param_431), (&param_432), (&param_433));
let _e789 = ((_e781 * _e786) * _e788);
let _e790 = (_e789 + 0.12f);
param_434 = 0i;
let _e793 = fsSq_f((&param_434));
param_435 = 0.05f;
let _e799 = fsAir_f((&param_435));
let _e809 = fsInk[0i];
let _e817 = fsPx;
param_436 = -(_e817);
let _e819 = fsPx;
param_437 = _e819;
param_438 = _e678;
let _e820 = fsE_f((&param_436), (&param_437), (&param_438));
phi_7419_ = mix(mix((((((vec3<f32>(0.012f, 0.018f, 0.026f) * (_e789 + 0.52f)) + (_e793 * ((max(_e742, 0f) * 0.5f) + 0.012f))) + ((_e799 * (0.12f + (_e790 * 0.5f))) * 0.5f)) + ((vec3<f32>(0.1f, 0.12f, 0.15f) * _e790) * _e790)) + ((_e809 * 0.1f) * _e790)), _e760, vec3(exp((_e678 * 9f)))), _e760, vec3(_e820));
}
let _e824 = phi_7419_;
let _e825 = (*p_9);
let _e827 = given.uTime;
param_439 = ((_e825 - vec2<f32>((-0.16f + (0.04f * sin((_e827 * 0.05f)))), 0.03f)) * vec2<f32>(0.62f, 1.3f));
param_440 = vec2<f32>(0f, 0f);
param_441 = 0.2f;
fsBranch_f((&param_439), (&param_440), (&param_441));
let _e837 = ((_e827 * 0.005f) + (_e695 * 0.007f));
let _e842 = given.uOwn[3i];
let _e843 = exp2(_e842);
let _e846 = given.uOwn[2i];
let _e847 = (_e846 > 0f);
let _e851 = exp2((select(vec2<f32>(1f, 1f), vec2<f32>(-1.8f, 0.5f), vec2(_e847)) * _e846));
let _e854 = given.uOwn[1i];
let _e856 = max(-(_e854), 0f);
let _e861 = given.uOwn[5i];
let _e863 = max(-(_e861), 0f);
let _e865 = ((1f - (0.6f * _e856)) + (0.8f * _e863));
let _e869 = max(_e854, 0f);
let _e870 = -(_e763);
phi_7417_ = 1f;
phi_7415_ = vec3<f32>(0f, 0f, 0f);
if (_e678 <= (0.06f + (0.3f * max(max(_e854, _e870), 0f)))) {
phi_7379_ = f32();
phi_7341_ = f32();
phi_7319_ = vec3<f32>(0f, 0f, 0f);
phi_7301_ = 1f;
phi_7267_ = -1f;
phi_7207_ = 0i;
phi_7203_ = (0.42f * pow(1.31f, -(fract(_e837))));
loop {
let _e877 = phi_7379_;
let _e879 = phi_7341_;
let _e881 = phi_7319_;
let _e883 = phi_7301_;
let _e885 = phi_7267_;
let _e887 = phi_7207_;
let _e889 = phi_7203_;
phi_7318_ = _e881;
phi_7300_ = _e883;
phi_7266_ = _e885;
phi_7206_ = _e887;
phi_7202_ = _e889;
phi_7378_ = _e877;
phi_7340_ = _e879;
loop {
let _e891 = phi_7318_;
let _e893 = phi_7300_;
let _e895 = phi_7266_;
let _e897 = phi_7206_;
let _e899 = phi_7202_;
let _e901 = phi_7378_;
let _e903 = phi_7340_;
let _e904 = (_e763 > 0.99f);
phi_5280_ = _e904;
if _e904 {
phi_5280_ = ((0.5f + ((_e678 * _e899) * 1.31f)) < (-0.5f / _e843));
}
let _e911 = phi_5280_;
if _e911 {
phi_7446_ = _e895;
phi_7411_ = 99i;
phi_7402_ = _e891;
phi_7376_ = _e901;
phi_7368_ = _e899;
phi_7363_ = _e893;
phi_7338_ = _e903;
break;
}
let _e912 = (_e899 * 1.31f);
let _e914 = (floor(_e837) + f32(_e897));
let _e918 = (_e914 - (floor((_e914 / 97f)) * 97f));
let _e919 = (_e918 * 3.17f);
let _e922 = (*p_9)[0u];
let _e928 = (*p_9)[1u];
let _e932 = (vec2<f32>(((_e922 * _e912) + (36f * fract((_e918 * 2.4409f)))), ((_e928 - (_e675 - (0.38167942f / _e899))) * _e912)) * _e843);
q_8 = _e932;
let _e934 = q_8[1u];
phi_7448_ = _e895;
phi_7404_ = _e891;
phi_7335_ = _e893;
if (_e934 < (0.4f + (0.5f * max(_e869, _e870)))) {
let _e940 = q_8[0u];
param_442 = (((_e940 * 1.3f) + _e919) + 40f);
let _e944 = fsLine_f((&param_442));
param_443 = 0.55f;
param_444 = 0.9f;
param_445 = _e944;
let _e945 = fsE_f((&param_443), (&param_444), (&param_445));
let _e946 = q_8[0u];
param_446 = ((_e946 * 2.2f) + _e919);
let _e949 = fsLine_f((&param_446));
let _e953 = given.uLow;
param_447 = 0.36f;
param_448 = 1f;
param_449 = _e912;
let _e964 = fsE_f((&param_447), (&param_448), (&param_449));
let _e966 = q_8[1u];
let _e967 = (((((0.04f + (0.1f * _e949)) + (((0.105f + (0.05f * _e953)) * _e945) * (1f + (2f * _e869)))) * (1f - (0.55f * _e856))) * _e964) - _e966);
phi_7449_ = _e895;
phi_7405_ = _e891;
phi_7336_ = _e893;
if (_e967 > -0.08f) {
phi_7215_ = vec2<f32>(0f, 0f);
phi_7212_ = 0.5f;
if (_e967 < (0.31f + (0.3f * _e869))) {
let _e974 = vec2(_e919);
param_450 = ((((_e932 + (sin(((_e932.yx * vec2<f32>(17f, 13f)) + _e974)) * 0.02f)) * _e851) * 5.5f) + _e974);
param_451 = ((_e827 * 0.03f) + _e914);
let _e984 = fsHeads_f((&param_450), (&param_451), (&param_452));
let _e985 = param_452;
phi_7215_ = _e985;
phi_7212_ = _e984;
}
let _e987 = phi_7215_;
let _e989 = phi_7212_;
phi_7210_ = _e967;
if _e847 {
let _e991 = q_8[1u];
let _e993 = q_8[0u];
param_453 = vec2<f32>(((_e993 * 2f) + _e919), 1f);
let _e997 = noise_f((&param_453));
param_454 = 9f;
param_455 = 4f;
param_456 = _e912;
let _e1002 = fsE_f((&param_454), (&param_455), (&param_456));
phi_7210_ = (_e967 + (((_e846 * 0.03f) * sin(((_e991 * 70f) + (4f * _e997)))) * _e1002));
}
let _e1006 = phi_7210_;
let _e1010 = (_e1006 + ((0.1f * _e865) * (_e989 - 0.4f)));
phi_7406_ = _e891;
phi_7337_ = _e893;
if (_e1010 > -0.026f) {
param_457 = 7f;
param_458 = 4.5f;
param_459 = _e912;
let _e1012 = fsE_f((&param_457), (&param_458), (&param_459));
param_460 = 10f;
param_461 = 6.5f;
param_462 = _e912;
let _e1013 = fsE_f((&param_460), (&param_461), (&param_462));
let _e1016 = (_e1006 < (0.25f + (0.25f * _e869)));
phi_7225_ = 0.5f;
phi_7218_ = vec2<f32>(0f, 0f);
if (_e1016 && (_e912 < 10f)) {
param_463 = ((((_e932 * _e851) * 13f) + vec2(_e919)) + _e987);
let _e1024 = fsTiny_f((&param_463), (&param_464));
let _e1025 = param_464;
phi_7225_ = mix(0.5f, _e1024, _e1013);
phi_7218_ = (_e1025 * _e1013);
}
let _e1029 = phi_7225_;
let _e1031 = phi_7218_;
phi_7250_ = vec2<f32>(0f, 0f);
phi_7228_ = 0.5f;
if (_e1016 && (_e912 < 7f)) {
param_465 = (mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * ((_e932 * 31f) + _e1031));
let _e1037 = fsTiny_f((&param_465), (&param_466));
let _e1038 = param_466;
phi_7250_ = ((_e1038 * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * _e1012);
phi_7228_ = mix(0.5f, _e1037, _e1012);
}
let _e1043 = phi_7250_;
let _e1045 = phi_7228_;
let _e1053 = ((_e1010 + ((0.034f * _e865) * (_e1029 - 0.5f))) + ((0.017f * _e865) * (_e1045 - 0.5f)));
let _e1054 = fsPx;
let _e1056 = ((_e1054 * _e912) * _e843);
param_467 = -(_e1056);
param_468 = (_e1056 * 1.5f);
param_469 = _e1053;
let _e1059 = fsE_f((&param_467), (&param_468), (&param_469));
if (_e897 == 14i) {
param_470 = 24f;
param_471 = 19.5f;
param_472 = _e912;
let _e1061 = fsE_f((&param_470), (&param_471), (&param_472));
phi_7237_ = _e1061;
} else {
phi_7237_ = 1f;
}
let _e1063 = phi_7237_;
let _e1064 = (_e1059 * _e1063);
phi_7306_ = _e1064;
if _e764 {
param_473 = 0.36f;
param_474 = 0.2f;
param_475 = _e1006;
let _e1065 = fsE_f((&param_473), (&param_474), (&param_475));
let _e1066 = (*p_9)[0u];
param_476 = vec2<f32>(((_e1066 * _e912) * 1.2f), (_e918 * 0.55f));
let _e1071 = noise_f((&param_476));
param_477 = 0.48f;
param_478 = 0.58f;
param_479 = (_e1071 + (0.12f * _e989));
let _e1074 = fsE_f((&param_477), (&param_478), (&param_479));
phi_7306_ = (_e1064 * mix(1f, (_e1065 * _e1074), _e763));
}
let _e1079 = phi_7306_;
let _e1085 = max(_e1053, 0f);
param_480 = ((((_e987 * 0.85f) + (_e1031 * 0.45f)) + (_e1043 * 0.2f)) + vec2<f32>(0f, (0.3f * exp((_e1085 * -8f)))));
let _e1092 = fsFacing_f((&param_480));
N_2 = _e1092;
param_481 = 0.1f;
param_482 = 0.75f;
param_483 = (((0.5f * _e989) + (0.35f * _e1029)) + (0.15f * _e1045));
let _e1098 = fsE_f((&param_481), (&param_482), (&param_483));
let _e1100 = (0.5f + (0.5f * _e1098));
param_484 = -0.06f;
param_485 = 0f;
param_486 = _e895;
let _e1101 = fsE_f((&param_484), (&param_485), (&param_486));
let _e1103 = (1f - (0.5f * _e1101));
let _e1104 = fsMoon;
let _e1108 = clamp(((dot(_e1092, _e1104) * 0.88f) + 0.12f), 0f, 1f);
param_487 = (_e1108 * _e1103);
param_488 = (_e1053 * 0.5f);
let _e1115 = fsGlow_f((&param_487), (&param_488));
param_489 = 0.1f;
let _e1118 = fsAir_f((&param_489));
let _e1121 = fsAmb;
let _e1124 = max(_e861, 0f);
let _e1125 = fsAmb;
let _e1127 = fsSunC;
let _e1133 = floor((_e914 * 0.33333334f));
let _e1135 = (_e914 - (3f * _e1133));
let _e1136 = (*p_9)[0u];
let _e1142 = exp((_e1085 * -18f));
let _e1144 = (_e1135 < 0.5f);
phi_7275_ = (((vec3<f32>(0.0035f, 0.006f, 0.011f) + (((vec3<f32>(0.21f, 0.252f, 0.3276f) * _e1108) * _e1108) * _e1103)) + _e1115) * _e1100);
phi_7273_ = (((vec3<f32>(0.007f, 0.0105f, 0.0165f) + (_e1118 * 0.55f)) + (_e1121 * 0.5f)) + (((vec3<f32>(0.03f, 0.037f, 0.046f) + _e1125) + (_e1127 * 0.25f)) * _e1124));
phi_7269_ = 0i;
loop {
let _e1149 = phi_7275_;
let _e1151 = phi_7273_;
let _e1153 = phi_7269_;
let _e1155 = (floor((((_e1136 * _e912) * 0.7692308f) - 0.5f)) + f32(_e1153));
param_490 = (vec2<f32>(_e1155, (_e1133 - (floor((_e1133 / 89f)) * 89f))) + vec2<f32>(3f, 3f));
let _e1162 = hash21_f((&param_490));
let _e1165 = ((_e1155 + (2f * _e1133)) + 400f);
let _e1175 = (*p_9)[0u];
let _e1178 = q_8[1u];
if _e1144 {
phi_7271_ = -0.16f;
} else {
phi_7271_ = (0.2f * _e1135);
}
let _e1182 = phi_7271_;
let _e1183 = vec3<f32>(((((_e1155 + 0.2f) + (0.6f * _e1162)) * 1.3f) - (_e1175 * _e912)), (0.06f - _e1178), _e1182);
L_1 = _e1183;
let _e1184 = dot(_e1183, _e1183);
let _e1191 = clamp((((dot(_e1092, _e1183) / sqrt((_e1184 + 0.0001f))) + 0.45f) * 0.6896551f), 0f, 1f);
param_491 = (_e1162 * 7f);
let _e1193 = hash11_f((&param_491));
let _e1197 = L_1[0u];
param_492 = 0.9f;
param_493 = 0.55f;
param_494 = abs(_e1197);
let _e1199 = fsE_f((&param_492), (&param_493), (&param_494));
let _e1202 = given.uTone;
let _e1206 = (((0.4f + (0.6f * _e1193)) * _e1199) / (1f + (_e1184 * mix(12f, 19f, _e1202))));
let _e1214 = (0.55f + (0.45f * sin(((_e827 * (0.1f + (0.12f * _e1162))) + (6.2831855f * _e1162)))));
let _e1216 = fsInk[i32((_e1165 - (floor((_e1165 / 4f)) * 4f)))];
let _e1223 = (_e1151 + (((_e1216 * _e1206) * _e1214) * (0.36f + ((0.5f * _e1206) * _e1206))));
let _e1224 = fsInk[i32((_e1165 - (floor((_e1165 / 4f)) * 4f)))];
let _e1233 = (_e1149 + (((((_e1224 * _e1206) * _e1206) * (((_e1191 * _e1191) * 7f) + (((4f * _e1142) * select(0.3f, 1f, _e1144)) + 0.12f))) * _e1100) * _e1214));
local_13 = _e1233;
local_14 = _e1223;
continue;
continuing {
let _e1234 = (_e1153 + 1i);
phi_7275_ = _e1233;
phi_7273_ = _e1223;
phi_7269_ = _e1234;
break if !((_e1234 < 2i));
}
}
param_495 = 2f;
param_496 = 2.6f;
param_497 = _e912;
let _e1237 = fsE_f((&param_495), (&param_496), (&param_497));
let _e1239 = fsInk[4i];
let _e1241 = fsBolt;
let _e1244 = fsNear;
let _e1249 = fsNear;
let _e1255 = local_13;
let _e1259 = given.uCue;
let _e1261 = (log(_e912) - (2.4f * _e1259));
let _e1270 = N_2[1u];
let _e1278 = (*p_9)[0u];
let _e1281 = (*p_9)[0u];
let _e1287 = ((_e1255 + ((_e1239 * _e1100) * ((_e1237 * (((_e1241 * 2.2f) * _e1100) + (_e1244 * 0.4f))) + (((1f - _e1237) * _e1249) * _e1142)))) + ((((vec3<f32>(0.55f, 0.64f, 0.8f) * (exp(((-(_e1261) * _e1261) * 2.5f)) * _e1259)) * _e1100) * (((0.25f * _e1270) + 0.12f) + (0.5f * exp((_e1085 * -14f))))) * exp((((0.2f - _e1278) * (_e1281 - 0.2f)) * 1.5f))));
let _e1288 = (_e1053 < 0.06f);
phi_5978_ = _e1288;
if _e1288 {
let _e1290 = given.uHigh;
phi_5978_ = (_e1290 > 0.01f);
}
let _e1293 = phi_5978_;
phi_7283_ = _e1287;
if _e1293 {
let _e1295 = given.uHigh;
let _e1304 = fsT;
param_498 = ((_e932 * vec2<f32>(30f, 8f)) + vec2((_e1304 * 0.3f)));
let _e1308 = noise_f((&param_498));
let _e1309 = fsWet;
phi_7283_ = (_e1287 + ((((vec3<f32>(0.5f, 0.58f, 0.7f) * _e1295) * 0.35f) * max((exp((_e1085 * -60f)) - 0.03f), 0f)) * mix(0.45f, _e1308, _e1309)));
}
let _e1314 = phi_7283_;
let _e1315 = (*p_9)[0u];
param_499 = vec2<f32>(clamp(((_e1315 * 0.55f) + 0.5f), 0f, 1f), clamp((1f / (0.7f + _e912)), 0f, 1f));
let _e1323 = piece_f((&param_499));
let _e1324 = _e1323.xyz;
let _e1328 = local_14;
let _e1331 = max((_e1006 - 0.2f), 0f);
param_500 = (0.03f - (0.05f * _e1124));
param_501 = ((0.26f - (0.16f * _e1124)) * (1f + (1.2f * _e869)));
param_502 = _e1053;
let _e1343 = fsE_f((&param_500), (&param_501), (&param_502));
param_503 = 0.17f;
param_504 = 0.25f;
param_505 = _e1006;
let _e1344 = fsE_f((&param_503), (&param_504), (&param_505));
param_506 = 0.02f;
param_507 = 0.16f;
param_508 = _e1053;
let _e1350 = fsE_f((&param_506), (&param_507), (&param_508));
let _e1357 = given.uSpace;
phi_7406_ = (_e891 + (mix((mix(_e1314, ((_e1328 + ((_e1324 * _e1324) * 0.03f)) * exp((_e1331 * -5f))), vec3((_e1343 * mix(0.9f, 1f, _e1344)))) * (1f - ((0.9f * _e863) * _e1350))), (_e682 * 0.7f), vec3((1f - exp(((_e899 * -1.31f) * (0.03f + (0.04f * _e1357))))))) * (_e893 * _e1079)));
phi_7337_ = (_e893 * (1f - _e1079));
}
let _e1371 = phi_7406_;
let _e1373 = phi_7337_;
phi_7449_ = max(_e895, _e1006);
phi_7405_ = _e1371;
phi_7336_ = _e1373;
}
let _e1376 = phi_7449_;
let _e1378 = phi_7405_;
let _e1380 = phi_7336_;
phi_7448_ = _e1376;
phi_7404_ = _e1378;
phi_7335_ = _e1380;
}
let _e1382 = phi_7448_;
let _e1384 = phi_7404_;
let _e1386 = phi_7335_;
continue;
continuing {
let _e1387 = (_e897 + 1i);
let _e1390 = ((_e1387 < 15i) && (_e1386 >= 0.01f));
phi_6126_ = _e1390;
if _e1390 {
let _e1391 = (_e763 >= 0f);
phi_6125_ = _e1391;
if !(_e1391) {
phi_6125_ = ((_e914 - (floor((_e914 / 3f)) * 3f)) > 0.5f);
}
let _e1399 = phi_6125_;
phi_6126_ = _e1399;
}
let _e1401 = phi_6126_;
phi_7318_ = _e1384;
phi_7300_ = _e1386;
phi_7266_ = _e1382;
phi_7206_ = _e1387;
phi_7202_ = _e912;
phi_7378_ = _e919;
phi_7340_ = _e914;
phi_7446_ = _e1382;
phi_7411_ = _e1387;
phi_7402_ = _e1384;
phi_7376_ = _e919;
phi_7368_ = _e912;
phi_7363_ = _e1386;
phi_7338_ = _e914;
break if !(_e1401);
}
}
let _e1404 = phi_7446_;
let _e1406 = phi_7411_;
let _e1408 = phi_7402_;
let _e1410 = phi_7376_;
let _e1412 = phi_7368_;
let _e1414 = phi_7363_;
let _e1416 = phi_7338_;
let _e1417 = (_e763 < 0f);
phi_6135_ = _e1417;
if _e1417 {
phi_6135_ = ((_e1416 - (floor((_e1416 / 3f)) * 3f)) < 0.5f);
}
let _e1424 = phi_6135_;
phi_6149_ = _e1424;
if _e1424 {
let _e1426 = q_8[1u];
phi_6149_ = (_e1426 < min(1f, (0.4f + (0.5f * max(_e869, _e870)))));
}
let _e1433 = phi_6149_;
phi_7416_ = _e1408;
phi_7414_ = _e1414;
if (_e1433 && (_e1414 > 0.01f)) {
let _e1436 = (*p_9)[0u];
param_509 = _e1410;
let _e1440 = hash11_f((&param_509));
let _e1442 = ((((_e1436 * _e1412) * _e843) * 0.62f) + (_e1440 * 9f));
let _e1443 = floor(_e1442);
param_510 = vec2<f32>(_e1443, (_e1416 - (floor((_e1416 / 89f)) * 89f)));
let _e1449 = hash21_f((&param_510));
let _e1450 = (_e1442 - _e1443);
let _e1453 = ((_e1450 - 0.38f) - (0.24f * _e1449));
let _e1454 = (_e1453 * 1.6129032f);
let _e1456 = q_8[0u];
param_511 = (_e1456 * 5f);
let _e1458 = fsLine_f((&param_511));
let _e1460 = q_8[0u];
param_512 = (_e1460 * 14f);
let _e1462 = fsLine_f((&param_512));
let _e1465 = q_8[0u];
param_513 = (_e1465 * 47f);
let _e1467 = fsLine_f((&param_513));
let _e1472 = abs(_e1454);
param_514 = 0.3f;
param_515 = 0.5f;
param_516 = abs((_e1450 - 0.5f));
let _e1481 = fsE_f((&param_514), (&param_515), (&param_516));
param_517 = 0.3f;
param_518 = 0.45f;
param_519 = _e1449;
let _e1483 = fsE_f((&param_517), (&param_518), (&param_519));
param_520 = 0.4f;
param_521 = 0.8f;
param_522 = _e1412;
let _e1486 = fsE_f((&param_520), (&param_521), (&param_522));
let _e1491 = q_8[1u];
let _e1492 = (((((((((((0.42f + (0.6f * _e1449)) - (_e1472 * (1.35f - (0.5f * _e1472)))) - 0.1f) + (((0.13f * _e1458) + (0.06f * _e1462)) + (0.022f * _e1467))) - _e1481) * _e1483) + 0.1f) * _e1486) * _e870) - 0.1f) - _e1491);
let _e1495 = (_e1454 / (max(_e1492, 0f) + 0.12f));
let _e1503 = q_8[1u];
param_523 = vec2<f32>(((_e1495 * 5f) + _e1410), (_e1503 * 5f));
let _e1506 = noise_f((&param_523));
let _e1511 = q_8[1u];
let _e1514 = q_8[1u];
param_524 = vec2<f32>(((_e1495 * 13f) + (_e1511 * 9f)), (_e1514 * 17f));
let _e1517 = noise_f((&param_524));
let _e1521 = q_8;
param_525 = (_e1521 * vec2<f32>(50f, 70f));
let _e1523 = noise_f((&param_525));
let _e1527 = clamp(((((0.5f - (((_e1453 * 2.5806453f) / (0.12f + _e1472)) * 0.3f)) + (0.6f * (_e1506 - 0.5f))) + (0.5f * (_e1517 - 0.5f))) + (0.3f * (_e1523 - 0.5f))), 0f, 1f);
param_526 = _e1527;
param_527 = (_e1492 * 0.6f);
param_528 = 0.8f;
let _e1529 = fsRock_f((&param_526), (&param_527), (&param_528));
let _e1531 = fsInk[3i];
let _e1535 = fsPx;
let _e1538 = fsPx;
param_529 = (-(_e1535) * _e1412);
param_530 = (_e1538 * _e1412);
param_531 = _e1492;
let _e1540 = fsE_f((&param_529), (&param_530), (&param_531));
phi_7416_ = (_e1408 + (mix((_e1529 + ((_e1531 * 0.05f) * _e1527)), _e682, vec3((1f - exp((_e1412 * -0.06f))))) * (_e1414 * _e1540)));
phi_7414_ = (_e1414 * (1f - _e1540));
}
let _e1553 = phi_7416_;
let _e1555 = phi_7414_;
local_15 = _e1555;
local_16 = _e1553;
continue;
continuing {
phi_7379_ = _e1410;
phi_7341_ = _e1416;
phi_7319_ = _e1553;
phi_7301_ = _e1555;
phi_7267_ = _e1404;
phi_7207_ = _e1406;
phi_7203_ = _e1412;
break if !(((_e1406 < 15i) && (_e1555 >= 0.01f)));
}
}
let _e1624 = local_15;
phi_7417_ = _e1624;
let _e1627 = local_16;
phi_7415_ = _e1627;
}
let _e1561 = phi_7417_;
let _e1563 = phi_7415_;
return (_e1563 + (_e824 * _e1561));
}
fn fsLum_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e541 = (*c_6);
return dot(_e541, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn fsLights_f() {
var lv: array<f32, 5>;
var param_532: vec3<f32>;
var phi_7058_: i32;
let _e543 = given.uDrone;
let _e545 = given.uPad;
let _e547 = given.uTexture;
let _e549 = given.uPhrase;
let _e551 = given.uHits;
lv = array<f32, 5>(_e543, _e545, _e547, _e549, _e551);
phi_7058_ = 0i;
loop {
let _e554 = phi_7058_;
let _e557 = given.uKind[_e554];
let _e558 = (_e557 * _e557);
param_532 = _e558;
let _e559 = fsLum_f((&param_532));
let _e567 = given.uTime;
let _e568 = f32(_e554);
let _e578 = lv[_e554];
let _e580 = lv[_e554];
let _e586 = given.uEnergy;
fsInk[_e554] = (((((mix(_e558, (vec3(_e559) * vec3<f32>(0.95f, 1f, 1.12f)), vec3(select(0.22f, 0.6f, (_e554 == 4i)))) * _e578) * (0.65f + (0.35f * _e580))) * (0.8f + (0.2f * sin(((_e567 * (0.19f + (0.07f * _e568))) + (_e568 * 1.9f)))))) * (0.6f + (0.9f * _e586))) * select(1.9f, 3.1f, (_e554 == 0i)));
continue;
continuing {
let _e594 = (_e554 + 1i);
phi_7058_ = _e594;
break if !((_e594 < 5i));
}
}
return;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_533: i32;
var param_534: i32;
var param_535: i32;
var param_536: f32;
var param_537: f32;
var param_538: f32;
var param_539: f32;
var param_540: f32;
var param_541: f32;
var param_542: vec2<f32>;
var param_543: vec2<f32>;
var param_544: vec3<f32>;
var phi_7453_: vec3<f32>;
let _e555 = given.uRes[1u];
fsPx = (1f / max(_e555, 1f));
fsLights_f();
let _e560 = given.uOwn[0i];
let _e561 = max(_e560, 0f);
let _e564 = given.uKind[3i];
fsSunC = ((((_e564 * 0.7f) + vec3<f32>(0.55f, 0.55f, 0.55f)) * _e561) * 2.1f);
param_533 = 0i;
let _e569 = fsSq_f((&param_533));
let _e574 = max(-(_e560), 0f);
param_534 = 1i;
let _e575 = fsSq_f((&param_534));
fsAmb = ((((_e569 * 0.45f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e561) + ((_e575 * _e574) * 0.08f));
param_535 = 2i;
let _e579 = fsSq_f((&param_535));
fsRim = (((_e564 + _e579) * _e574) * 0.9f);
let _e584 = given.uTime;
fsT = (_e584 - (floor((_e584 / 480f)) * 480f));
param_536 = 0f;
param_537 = 5f;
let _e589 = fsT;
param_538 = _e589;
let _e590 = fsE_f((&param_536), (&param_537), (&param_538));
param_539 = 480f;
param_540 = 475f;
let _e591 = fsT;
param_541 = _e591;
let _e592 = fsE_f((&param_539), (&param_540), (&param_541));
fsWet = (_e590 * _e592);
let _e595 = given.uVar;
if (_e595 > 0.5f) {
fsSoft = 0.19f;
fsMoon = vec3<f32>(-0.5635471f, 0.81970483f, 0.102463104f);
let _e597 = (*p_10);
param_542 = _e597;
let _e598 = fsTops_f((&param_542));
phi_7453_ = _e598;
} else {
fsSoft = 0.12f;
fsMoon = vec3<f32>(-0.66903013f, 0.66903013f, 0.32372424f);
fsAt[0i] = vec3<f32>(0f, 0.16f, 0.16f);
fsAt[1i] = vec3<f32>(-0.03f, 0.33f, 0.06f);
fsAt[2i] = vec3<f32>(-0.25f, 0.53f, 0f);
fsAt[3i] = vec3<f32>(0.1f, 0.43f, -0.03f);
let _e604 = fsInk[0i];
fsInk[0i] = (_e604 + vec3<f32>(0.018f, 0.026f, 0.038f));
let _e606 = (*p_10);
param_543 = _e606;
let _e607 = fsPlain_f((&param_543));
phi_7453_ = _e607;
}
let _e609 = phi_7453_;
param_544 = _e609;
let _e610 = screenOf_f((&param_544));
return _e610;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e541 = (*a_1);
let _e542 = cos(_e541);
let _e543 = (*a_1);
let _e544 = sin(_e543);
return mat2x2<f32>(vec2<f32>(_e542, -(_e544)), vec2<f32>(_e544, _e542));
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_545: f32;
var phi_7454_: f32;
let _e544 = given.uStand[0u];
param_545 = _e544;
let _e545 = rot_f((&param_545));
let _e546 = (*p_11);
(*p_11) = (_e545 * _e546);
let _e550 = given.uBend[0u];
if (_e550 > 1.5f) {
let _e552 = (6.2831855f / _e550);
let _e553 = (*p_11);
let _e554 = length(_e553);
if (_e554 > 0.00001f) {
let _e557 = (*p_11)[1u];
let _e559 = (*p_11)[0u];
phi_7454_ = atan2(_e557, _e559);
} else {
phi_7454_ = 0f;
}
let _e562 = phi_7454_;
let _e569 = abs(((_e562 - (floor((_e562 / _e552)) * _e552)) - (3.1415927f / _e550)));
(*p_11) = (vec2<f32>(cos(_e569), sin(_e569)) * _e554);
}
let _e576 = given.uBend[1u];
let _e578 = (*p_11);
let _e579 = (*p_11);
let _e584 = (*p_11);
(*p_11) = (_e584 * max(0.2f, (1f + ((0.55f * _e576) * dot(_e578, _e579)))));
let _e588 = given.uBend[2u];
let _e591 = (*p_11)[1u];
let _e594 = given.uTime;
let _e598 = (*p_11)[1u];
let _e606 = (*p_11)[0u];
let _e611 = (*p_11)[0u];
let _e620 = (*p_11);
(*p_11) = (_e620 + (vec2<f32>((sin(((_e591 * 9f) + (_e594 * 0.53f))) + (0.6f * sin(((_e598 * 21f) - (_e594 * 0.71f))))), (sin(((_e606 * 8f) - (_e594 * 0.47f))) + (0.6f * sin(((_e611 * 19f) + (_e594 * 0.67f)))))) * (0.02f * _e588)));
let _e622 = (*p_11);
let _e625 = given.uStand[3u];
let _e629 = given.uStand;
return ((_e622 / vec2(_e625)) + _e629.yz);
}
fn main_1() {
var param_546: vec2<f32>;
var param_547: vec2<f32>;
var param_548: vec3<f32>;
var param_549: vec2<f32>;
var param_550: vec3<f32>;
var param_551: f32;
var param_552: vec3<f32>;
var param_553: vec2<f32>;
var phi_7056_: vec2<f32>;
var phi_7057_: vec3<f32>;
let _e549 = gl_FragCoord_1[0u];
let _e552 = given.uRes[1u];
let _e554 = gl_FragCoord_1[1u];
let _e556 = gl_FragCoord_1;
let _e561 = vec4<f32>(_e549, (_e552 - _e554), _e556.z, _e556.w).xy;
let _e563 = given.uRes;
let _e567 = ((_e561 - (_e563 * 0.5f)) / vec2(_e552));
let _e569 = given.uSize;
let _e572 = (_e567 / vec2((0.5f + _e569)));
let _e574 = given.uWorld;
let _e575 = (_e574 > 0.5f);
phi_7056_ = _e572;
if _e575 {
param_546 = _e572;
let _e576 = worldStand_f((&param_546));
phi_7056_ = _e576;
}
let _e578 = phi_7056_;
param_547 = _e578;
let _e579 = render_f((&param_547));
let _e580 = max(_e579, vec3<f32>(0f, 0f, 0f));
phi_7057_ = _e580;
if _e575 {
param_548 = _e580;
param_549 = _e567;
let _e581 = worldColour_f((&param_548), (&param_549));
phi_7057_ = _e581;
}
let _e583 = phi_7057_;
param_550 = _e583;
let _e585 = given.uHue;
param_551 = _e585;
let _e586 = hueShift_f((&param_550), (&param_551));
param_552 = _e586;
let _e587 = grade_f((&param_552));
let _e589 = given.uTime;
param_553 = (_e561 + vec2((fract(_e589) * 91.7f)));
let _e594 = hash21_f((&param_553));
let _e599 = clamp((_e587 + vec3(((_e594 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e599.x, _e599.y, _e599.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
