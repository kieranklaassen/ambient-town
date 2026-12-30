const table_0: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-0.3944f, 0.3513f, 0.17f), vec3<f32>(0.3249f, -0.3871f, 0.2f), vec3<f32>(-0.3386f, -0.3129f, 0.11f), vec3<f32>(-0.1245f, 0.3784f, 0.075f), vec3<f32>(0.6235f, -0.3613f, 0.07f));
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
var<private> rlHor: f32;
var<private> rlSt: f32;
var<private> rlC: f32;
var<private> rlSz: f32;
var<private> rlPad: f32;
var<private> rlLow: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> rlWd: f32;
var<private> rlDay: f32;
var<private> rlMoon: f32;
var<private> rlSnow: f32;
var<private> rlStill: f32;
var<private> rlGrow: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e548 = (*p);
(*p) = fract((_e548 * vec2<f32>(105.354f, 406.228f)));
let _e551 = (*p);
let _e552 = (*p);
let _e555 = (*p);
(*p) = (_e555 + vec2(dot(_e551, (_e552 + vec2<f32>(47.04f, 47.04f)))));
let _e559 = (*p)[0u];
let _e561 = (*p)[1u];
return fract((_e559 * _e561));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e548 = (*c);
let _e556 = (*c)[2u];
let _e560 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e548.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e560)) * _e556);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e550 = (*c_1);
let _e555 = (*c_1);
let _e561 = (*c_1)[2u];
let _e563 = (*c_1)[1u];
let _e566 = mix(vec4<f32>(_e550.z, _e550.y, -1f, 0.6666667f), vec4<f32>(_e555.y, _e555.z, 0f, -0.33333334f), vec4(step(_e561, _e563)));
q = _e566;
let _e569 = (*c_1)[0u];
let _e574 = (*c_1)[0u];
let _e579 = q[0u];
let _e580 = (*c_1)[0u];
r = mix(vec4<f32>(_e566.x, _e566.y, _e566.w, _e569), vec4<f32>(_e574, _e566.y, _e566.z, _e566.x), vec4(step(_e579, _e580)));
let _e585 = r[0u];
let _e587 = r[3u];
let _e589 = r[1u];
let _e591 = (_e585 - min(_e587, _e589));
let _e593 = r[2u];
let _e594 = r[3u];
let _e595 = r[1u];
let _e602 = r[0u];
let _e605 = r[0u];
return vec3<f32>(abs((_e593 + ((_e594 - _e595) / ((6f * _e591) + 0.000001f)))), (_e591 / (_e602 + 0.000001f)), _e605);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7848_: bool;
let _e552 = given.uCalm;
let _e553 = (_e552 <= 0f);
phi_7848_ = _e553;
if _e553 {
let _e555 = given.uPull;
phi_7848_ = (_e555 <= 0f);
}
let _e558 = phi_7848_;
if _e558 {
let _e559 = (*c_2);
return _e559;
}
let _e560 = (*c_2);
param = _e560;
let _e561 = gradeToHsv_f((&param));
h = _e561;
let _e563 = given.uArcMid;
let _e565 = given.uArcWide;
let _e567 = h[0u];
let _e575 = h[1u];
let _e578 = h[2u];
param_1 = vec3<f32>(fract((_e563 + (_e565 * sin((6.2831855f * (_e567 - 0.32f)))))), (_e575 * 0.9f), _e578);
let _e580 = gradeToRgb_f((&param_1));
let _e581 = (*c_2);
let _e583 = given.uPull;
(*c_2) = mix(_e581, _e580, vec3(_e583));
let _e586 = (*c_2);
let _e588 = (*c_2);
(*c_2) = mix(_e588, vec3(dot(_e586, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e552));
let _e592 = min(_e552, 0.5f);
let _e593 = (*c_2);
return ((_e593 * (1f - (0.2f * _e592))) + vec3((0.024f * _e592)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e549 = (*turn);
let _e550 = (_e549 * 6.2831855f);
let _e551 = cos(_e550);
let _e552 = (*c_3);
let _e554 = (*c_3);
let _e559 = (*c_3);
return (((_e552 * _e551) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e554) * sin(_e550))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e559)) * (1f - _e551)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e548 = (*c_4);
return dot(_e548, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8769_: f32;
var phi_8770_: vec3<f32>;
var phi_8771_: f32;
let _e552 = (*c_5);
let _e556 = given.uTouch[0u];
(*c_5) = (min(_e552, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e556)));
let _e560 = (*c_5);
let _e563 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e560, vec3((1f + (select(1.1f, 0.7f, (_e563 < 0f)) * _e563)))), vec3<f32>(0f, 0f, 0f));
let _e571 = (*c_5);
param_2 = _e571;
let _e572 = worldLight_f((&param_2));
let _e575 = given.uTouch[3u];
phi_8769_ = _e572;
if (_e575 > 0f) {
let _e577 = (*c_5);
(*c_5) = max((_e577 + vec3((_e575 * (1f - (2f * min(_e572, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e585 = (*c_5);
param_3 = _e585;
let _e586 = worldLight_f((&param_3));
phi_8769_ = _e586;
}
let _e588 = phi_8769_;
let _e590 = given.uToned;
if (_e590 > 0f) {
let _e592 = clamp(_e588, 0f, 1f);
if (_e592 < 0.5f) {
let _e596 = given.uTones[0i];
let _e599 = given.uTones[1i];
phi_8770_ = mix(_e596, _e599, vec3(smoothstep(0f, 0.5f, _e592)));
} else {
let _e605 = given.uTones[1i];
let _e608 = given.uTones[2i];
phi_8770_ = mix(_e605, _e608, vec3(smoothstep(0.5f, 1f, _e592)));
}
let _e613 = phi_8770_;
let _e614 = (*c_5);
(*c_5) = mix(_e614, _e613, vec3(_e590));
}
let _e617 = (*c_5);
param_4 = _e617;
let _e618 = worldLight_f((&param_4));
let _e620 = (*c_5);
let _e623 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e618), _e620, vec3((1f + (select(1.2f, 1f, (_e623 < 0f)) * _e623)))), vec3<f32>(0f, 0f, 0f));
let _e633 = given.uMist[3u];
if (_e633 > 0f) {
let _e636 = (*p_1)[1u];
let _e638 = clamp((0.5f + _e636), 0f, 1f);
let _e640 = given.uMistFrom;
if (_e640 < 0f) {
phi_8771_ = mix(1f, (1f - _e638), -(_e640));
} else {
phi_8771_ = mix(1f, _e638, _e640);
}
let _e647 = phi_8771_;
let _e648 = (*c_5);
let _e650 = given.uMist;
(*c_5) = mix(_e648, _e650.xyz, vec3(clamp((_e633 * mix(1f, (1.4f * _e647), abs(_e640))), 0f, 1f)));
}
let _e659 = (*c_5);
let _e661 = given.uEdge;
let _e662 = (*p_1);
return (_e659 * (1f - (_e661 * smoothstep(0.3f, 1.05f, length((_e662 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e548 = (*light);
(*light) = max(_e548, vec3<f32>(0f, 0f, 0f));
let _e550 = (*light);
let _e551 = (*light);
let _e555 = (*light);
(*light) = ((_e550 * (vec3<f32>(1f, 1f, 1f) + (_e551 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e555));
let _e558 = (*light);
return pow(_e558, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rlH_f(ring: ptr<function, f32>, r_1: ptr<function, f32>) -> vec3<f32> {
let _e551 = given.uKind[4i];
let _e554 = (*ring);
let _e556 = given.uHits;
let _e558 = (*r_1);
let _e560 = (*r_1);
let _e567 = given.uEnergy;
return ((((_e551 * _e551) + vec3<f32>(0.25f, 0.2f, 0.14f)) * (_e554 + ((_e556 * _e556) * exp((-(_e558) * _e560))))) * (0.4f + _e567));
}
fn rlCr_f(z: ptr<function, f32>) -> f32 {
let _e548 = (*z);
let _e550 = (*z);
let _e553 = (*z);
let _e556 = (*z);
let _e563 = given.uHits;
return ((exp((-(_e548) * _e550)) + (0.4f * exp(((-2.6f - _e553) * (_e556 + 2.6f))))) * _e563);
}
fn rlOff_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e550 = (*lo);
let _e551 = (*hi);
let _e552 = (*x);
return (1f - smoothstep(_e550, _e551, _e552));
}
fn rlGlobe_f(n: ptr<function, vec2<f32>>, lat: ptr<function, f32>, lit: ptr<function, f32>, paper: ptr<function, vec3<f32>>, aa: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e558 = (*n);
let _e560 = (*n);
let _e562 = dot((_e558 + vec2<f32>(0f, 0.3f)), (_e560 + vec2<f32>(0f, 0.3f)));
let _e565 = exp((_e562 * -1.1f));
let _e566 = (*lat);
let _e572 = (*paper);
let _e573 = (*paper);
let _e576 = (*paper);
let _e580 = (*lit);
let _e585 = rlDay;
let _e586 = (*paper);
let _e590 = (*n);
let _e591 = (*n);
let _e597 = (*aa);
param_5 = 0.04f;
param_6 = (0.09f + _e597);
param_7 = abs((fract(((_e566 * 2.6f) + 0.5f)) - 0.5f));
let _e599 = rlOff_f((&param_5), (&param_6), (&param_7));
param_8 = 0.2f;
param_9 = 0.5f;
let _e601 = (*aa);
param_10 = _e601;
let _e602 = rlOff_f((&param_8), (&param_9), (&param_10));
return ((((mix(((_e572 * _e573) * 0.7f), mix(_e576, vec3<f32>(1f, 0.56f, 0.2f), vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(_e565)) * _e580) * (0.2f + (1.5f * _e565))) + ((((_e586 * 0.36f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * _e585) * (1.2f - (0.7f * dot(_e590, _e591))))) * (1f - ((0.5f * _e599) * _e602)));
}
fn rlIns_f(u: ptr<function, f32>, v: ptr<function, f32>, paper_1: ptr<function, vec3<f32>>, lit_1: ptr<function, f32>) -> vec3<f32> {
let _e551 = (*v);
let _e553 = ((_e551 - 0.2f) * 1.2f);
let _e554 = (*u);
let _e555 = (*u);
let _e562 = exp(-((((_e554 * _e555) * 0.8f) + ((_e553 * _e553) * 2.6f))));
let _e563 = (*paper_1);
let _e564 = (*paper_1);
let _e567 = (*paper_1);
let _e571 = (*lit_1);
return ((mix(((_e563 * _e564) * 0.8f), mix(_e567, vec3<f32>(1f, 0.58f, 0.2f), vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e562)) * _e571) * (0.16f + ((2.1f * _e562) * _e562)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e553 = (*p_2);
let _e554 = floor(_e553);
let _e555 = (*p_2);
let _e556 = fract(_e555);
f = ((_e556 * _e556) * (vec2<f32>(3f, 3f) - (_e556 * 2f)));
param_11 = _e554;
let _e561 = hash21_f((&param_11));
param_12 = (_e554 + vec2<f32>(1f, 0f));
let _e563 = hash21_f((&param_12));
let _e565 = f[0u];
param_13 = (_e554 + vec2<f32>(0f, 1f));
let _e568 = hash21_f((&param_13));
param_14 = (_e554 + vec2<f32>(1f, 1f));
let _e570 = hash21_f((&param_14));
let _e571 = f[0u];
let _e574 = f[1u];
return mix(mix(_e561, _e563, _e565), mix(_e568, _e570, _e571), _e574);
}
fn rlWl_f(u_1: ptr<function, f32>, v_1: ptr<function, f32>, paper_2: ptr<function, vec3<f32>>, lit_2: ptr<function, f32>, aa_1: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_8050_: f32;
let _e567 = (*u_1);
let _e568 = (_e567 * 0.55f);
let _e569 = (*v_1);
let _e571 = ((_e569 - 0.3f) * 1.1f);
let _e575 = (((_e568 * _e568) * 1.5f) + (_e571 * _e571));
let _e578 = exp((_e575 * -3.2f));
let _e581 = (*u_1);
let _e583 = (*v_1);
let _e586 = (*seed);
param_15 = (vec2<f32>((_e581 * 5f), (_e583 * 30f)) + vec2((_e586 * 91f)));
let _e590 = noise_f((&param_15));
let _e592 = (*u_1);
let _e594 = (*v_1);
let _e597 = (*seed);
param_16 = (vec2<f32>((_e592 * 19f), (_e594 * 11f)) + vec2((_e597 * 37f)));
let _e601 = noise_f((&param_16));
let _e604 = (*paper_2);
let _e605 = (*paper_2);
let _e608 = (*paper_2);
let _e612 = (*lit_2);
let _e617 = (0.4f * ((_e590 * 0.6f) + (_e601 * 0.4f)));
let _e621 = (*lit_2);
let _e625 = rlDay;
let _e626 = (*paper_2);
let _e632 = (((((mix(((_e604 * _e605) * 0.7f), mix(_e608, vec3<f32>(1f, 0.56f, 0.2f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e578)) * _e612) * (0.16f + (1.35f * _e578))) * (0.8f + _e617)) + (((vec3<f32>(1f, 0.72f, 0.36f) * exp((_e575 * -15f))) * _e621) * 1.1f)) + ((((_e626 * 0.34f) + vec3<f32>(0.08f, 0.08f, 0.08f)) * _e625) * (0.75f + _e617)));
let _e633 = (*aa_1);
let _e636 = (*aa_1);
let _e639 = (*u_1);
param_17 = (0.1f - (_e633 * 2f));
param_18 = (0.1f + (_e636 * 2f));
param_19 = (1f - abs(_e639));
let _e642 = rlOff_f((&param_17), (&param_18), (&param_19));
let _e643 = (*aa_1);
let _e645 = (*aa_1);
let _e647 = (*v_1);
let _e648 = (*v_1);
param_20 = (0.035f - _e643);
param_21 = (0.035f + _e645);
param_22 = min(_e647, (1f - _e648));
let _e651 = rlOff_f((&param_20), (&param_21), (&param_22));
let _e652 = max(_e642, _e651);
let _e654 = given.uVar;
phi_8050_ = _e652;
if (_e654 < 0.5f) {
let _e656 = (*aa_1);
let _e658 = (*aa_1);
let _e660 = (*v_1);
param_23 = (0.016f - _e656);
param_24 = (0.016f + _e658);
param_25 = abs((_e660 - 0.68f));
let _e663 = rlOff_f((&param_23), (&param_24), (&param_25));
phi_8050_ = max(_e652, (0.75f * _e663));
}
let _e667 = phi_8050_;
param_26 = 0.05f;
param_27 = 0.22f;
let _e670 = (*aa_1);
param_28 = _e670;
let _e671 = rlOff_f((&param_26), (&param_27), (&param_28));
return mix(_e632, ((_e632 * 0.22f) + vec3<f32>(0.006f, 0.003f, 0.002f)), vec3((_e667 * _e671)));
}
fn rlIn_f(w: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e549 = (*w);
let _e551 = (*w);
let _e552 = (*x_1);
return (1f - smoothstep(-(_e549), _e551, _e552));
}
fn rlLily_f(l: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var o: vec3<f32>;
var param_29: f32;
var param_30: f32;
var phi_8337_: f32;
var phi_8338_: i32;
let _e552 = (*l);
let _e553 = length(_e552);
if (_e553 > 0.0001f) {
let _e556 = (*l)[1u];
let _e558 = (*l)[0u];
phi_8337_ = atan2(_e556, _e558);
} else {
phi_8337_ = 0f;
}
let _e561 = phi_8337_;
o = vec3<f32>(0f, 1f, 0f);
phi_8338_ = 0i;
loop {
let _e563 = phi_8338_;
if (_e563 < 3i) {
let _e565 = f32(_e563);
let _e566 = (8f - _e565);
let _e568 = (0.082f - (0.021f * _e565));
let _e569 = (_e553 / _e568);
let _e570 = (6.2831855f / _e566);
let _e572 = (_e561 + (_e565 * 0.4f));
let _e579 = (((_e572 - (floor((_e572 / _e570)) * _e570)) - (3.1415927f / _e566)) * _e553);
let _e590 = (((((3.895575f / _e566) * _e568) * 0.75f) * sin((3.1415927f * pow(clamp(_e569, 0f, 1f), 0.8f)))) + select(0f, 0.004f, (_e569 < 0.3f)));
let _e591 = abs(_e579);
let _e596 = (*px);
param_29 = _e596;
param_30 = max((_e591 - _e590), ((_e569 - 1f) * _e568));
let _e597 = rlIn_f((&param_29), (&param_30));
let _e615 = o[0u];
let _e618 = o[1u];
o = vec3<f32>(max(_e615, _e597), mix(_e618, (((0.8f + (0.2f * cos(((_e579 * 900f) / (1f + _e565))))) * (1f - (0.6f * smoothstep(0.5f, 1f, (_e591 / max(_e590, 0.0001f)))))) * mix(0.55f, 1.15f, clamp((_e569 * 1.1f), 0f, 1f))), _e597), 0f);
continue;
} else {
break;
}
continuing {
phi_8338_ = (_e563 + 1i);
}
}
let _e622 = o;
return _e622;
}
fn rlPap_f(k: ptr<function, i32>) -> vec3<f32> {
var c_6: vec3<f32>;
let _e549 = (*k);
let _e552 = given.uKind[_e549];
let _e553 = (_e552 * _e552);
c_6 = _e553;
let _e555 = c_6[0u];
let _e557 = c_6[1u];
let _e559 = c_6[2u];
let _e564 = (_e553 / vec3(max(max(_e555, max(_e557, _e559)), 0.05f)));
c_6 = _e564;
let _e569 = given.uOwn[0i];
return mix(mix(vec3<f32>(1f, 0.36f, 0.075f), (_e564 * vec3<f32>(1f, 0.66f, 0.5f)), vec3<f32>(0.42f, 0.42f, 0.42f)), _e564, vec3((0.8f * abs(_e569))));
}
fn rlK_f(k_1: ptr<function, i32>) -> f32 {
var phi_8017_: f32;
var phi_8018_: f32;
var phi_8019_: f32;
var phi_8020_: f32;
let _e548 = (*k_1);
if (_e548 == 0i) {
let _e551 = given.uDrone;
phi_8020_ = _e551;
} else {
let _e552 = (*k_1);
if (_e552 == 1i) {
let _e555 = given.uPad;
phi_8019_ = _e555;
} else {
let _e556 = (*k_1);
if (_e556 == 2i) {
let _e559 = given.uTexture;
phi_8018_ = _e559;
} else {
let _e560 = (*k_1);
if (_e560 == 3i) {
let _e563 = given.uPhrase;
phi_8017_ = _e563;
} else {
let _e565 = given.uHits;
phi_8017_ = _e565;
}
let _e567 = phi_8017_;
phi_8018_ = _e567;
}
let _e569 = phi_8018_;
phi_8019_ = _e569;
}
let _e571 = phi_8019_;
phi_8020_ = _e571;
}
let _e573 = phi_8020_;
return _e573;
}
fn rlB_f(k_2: ptr<function, i32>, h_1: ptr<function, f32>, here: ptr<function, f32>, far: ptr<function, f32>) -> f32 {
var param_31: i32;
let _e553 = given.uTime;
let _e554 = (*h_1);
let _e558 = (*h_1);
let _e563 = (0.5f + (0.5f * sin(((_e553 * (0.22f + (0.2f * _e554))) + (_e558 * 40f)))));
let _e564 = (*far);
let _e566 = (*far);
let _e569 = given.uCue;
let _e577 = given.uEnergy;
let _e579 = (*k_2);
param_31 = _e579;
let _e580 = rlK_f((&param_31));
let _e585 = (*here);
return (((0.36f + (0.16f * _e563)) + ((0.35f + _e577) * (((0.8f * _e580) * (0.7f + (0.3f * _e563))) + (0.6f * _e585)))) + (1.6f * (smoothstep((_e564 - 0.3f), (_e566 + 0.05f), ((1f - _e569) * 1.5f)) * _e569)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_373_: bool;
var phi_380_: bool;
var phi_387_: bool;
let _e549 = (*uv)[0u];
let _e550 = (_e549 < 0f);
phi_373_ = _e550;
if !(_e550) {
let _e552 = (*uv)[0u];
phi_373_ = (_e552 > 1f);
}
let _e555 = phi_373_;
phi_380_ = _e555;
if !(_e555) {
let _e558 = (*uv)[1u];
phi_380_ = (_e558 < 0f);
}
let _e561 = phi_380_;
phi_387_ = _e561;
if !(_e561) {
let _e564 = (*uv)[1u];
phi_387_ = (_e564 > 1f);
}
let _e567 = phi_387_;
if _e567 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e568 = (*uv);
let _e569 = textureSample(uMapT, uMapS, _e568);
return _e569;
}
fn rlRd_f(l_1: ptr<function, vec2<f32>>, R: ptr<function, f32>) -> f32 {
var f_1: vec2<f32>;
let _e550 = (*l_1);
let _e551 = (*R);
let _e553 = (_e550 / vec2(_e551));
f_1 = (_e553 * _e553);
let _e556 = f_1[0u];
let _e561 = f_1[1u];
let _e565 = (max((1f - (_e556 * 0.13f)), 0f) * max((1f - (_e561 * 0.16f)), 0f));
let _e566 = (*R);
let _e567 = (*R);
return (((_e566 * _e567) * _e565) * _e565);
}
fn rlPush_f(q_1: ptr<function, vec2<f32>>, st: ptr<function, vec3<f32>>) {
var l_2: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
let _e552 = (*q_1);
let _e553 = (*st);
let _e555 = (_e552 - _e553.xy);
l_2 = _e555;
let _e557 = (*st)[2u];
let _e558 = rlPad;
param_32 = _e555;
param_33 = (_e557 + _e558);
let _e560 = rlRd_f((&param_32), (&param_33));
if (_e560 > 0f) {
let _e563 = l_2[1u];
let _e566 = l_2[1u];
let _e567 = l_2[1u];
let _e573 = l_2[1u];
let _e577 = (*q_1)[1u];
(*q_1)[1u] = (_e577 + (0.5f * ((select(1f, -1f, (_e563 < 0f)) * sqrt(((_e566 * _e567) + (4f * _e560)))) - _e573)));
}
return;
}
fn rlStone_f(i: ptr<function, i32>) -> vec3<f32> {
var s: vec3<f32>;
let _e550 = (*i);
let _e552 = table_0[_e550];
s = _e552;
let _e555 = given.uOwn[7i];
let _e556 = (_e555 > 0f);
let _e561 = s[2u];
s[2u] = (_e561 * (1f + (select(1f, 0.5f, _e556) * _e555)));
if _e556 {
let _e565 = s;
let _e567 = (_e565.xy * (1f + (0.22f * _e555)));
s[0u] = _e567.x;
s[1u] = _e567.y;
}
let _e572 = s;
return _e572;
}
fn rlPart_f(q_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_34: i32;
var param_35: vec2<f32>;
var param_36: vec3<f32>;
var param_37: i32;
var param_38: vec2<f32>;
var param_39: vec3<f32>;
var param_40: i32;
var param_41: vec2<f32>;
var param_42: vec3<f32>;
param_34 = 0i;
let _e557 = rlStone_f((&param_34));
let _e558 = (*q_2);
param_35 = _e558;
param_36 = _e557;
rlPush_f((&param_35), (&param_36));
let _e559 = param_35;
(*q_2) = _e559;
param_37 = 1i;
let _e560 = rlStone_f((&param_37));
let _e561 = (*q_2);
param_38 = _e561;
param_39 = _e560;
rlPush_f((&param_38), (&param_39));
let _e562 = param_38;
(*q_2) = _e562;
param_40 = 2i;
let _e563 = rlStone_f((&param_40));
let _e564 = (*q_2);
param_41 = _e564;
param_42 = _e563;
rlPush_f((&param_41), (&param_42));
let _e565 = param_41;
(*q_2) = _e565;
let _e566 = (*q_2);
return _e566;
}
fn rlN_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_2: vec2<f32>;
var a: vec2<f32>;
var b: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e555 = (*p_3);
let _e556 = floor(_e555);
let _e557 = (*p_3);
let _e558 = (_e557 - _e556);
let _e562 = (_e556 - (floor((_e556 / vec2<f32>(289f, 289f))) * vec2<f32>(289f, 289f)));
a = _e562;
let _e563 = (_e556 + vec2<f32>(1f, 1f));
let _e567 = (_e563 - (floor((_e563 / vec2<f32>(289f, 289f))) * vec2<f32>(289f, 289f)));
b = _e567;
f_2 = (_e558 * (_e558 * (vec2<f32>(3f, 3f) - (_e558 * 2f))));
param_43 = _e562;
let _e572 = hash21_f((&param_43));
let _e574 = b[0u];
let _e576 = a[1u];
param_44 = vec2<f32>(_e574, _e576);
let _e578 = hash21_f((&param_44));
let _e580 = f_2[0u];
let _e583 = a[0u];
let _e585 = b[1u];
param_45 = vec2<f32>(_e583, _e585);
let _e587 = hash21_f((&param_45));
param_46 = _e567;
let _e588 = hash21_f((&param_46));
let _e589 = f_2[0u];
let _e592 = f_2[1u];
return mix(mix(_e572, _e578, _e580), mix(_e587, _e588, _e589), _e592);
}
fn rlPads_f(u_2: ptr<function, vec2<f32>>, want: ptr<function, f32>, aa_2: ptr<function, f32>) -> vec2<f32> {
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var l_3: vec2<f32>;
var param_49: f32;
var param_50: f32;
var phi_8021_: f32;
let _e555 = (*u_2);
let _e556 = floor(_e555);
param_47 = ((_e556 - (floor((_e556 / vec2<f32>(289f, 289f))) * vec2<f32>(289f, 289f))) + vec2<f32>(77f, 77f));
let _e562 = hash21_f((&param_47));
let _e564 = fract((_e562 * 57.3f));
let _e565 = (*want);
let _e567 = (*want);
param_48 = ((_e556 * 0.21f) + vec2<f32>(9f, 9f));
let _e572 = rlN_f((&param_48));
let _e576 = (1f - smoothstep((_e565 - 0.05f), (_e567 + 0.05f), ((0.4f * _e562) + (0.6f * _e572))));
if (_e576 < 0.01f) {
return vec2<f32>(0f, 0f);
}
let _e579 = (0.22f + (0.2f * _e564));
let _e580 = (*u_2);
let _e592 = (((_e580 - _e556) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(fract((_e562 * 91.3f)), fract((_e562 * 13.7f))) - vec2<f32>(0.5f, 0.5f)) * (0.96f - (2f * _e579))));
l_3 = _e592;
let _e593 = length(_e592);
let _e594 = (*aa_2);
if (_e593 > (_e579 + _e594)) {
return vec2<f32>(0f, 0f);
}
if (_e593 > 0.0001f) {
let _e599 = l_3[1u];
let _e601 = l_3[0u];
phi_8021_ = (atan2(_e599, _e601) + (_e562 * 40f));
} else {
phi_8021_ = 0f;
}
let _e606 = phi_8021_;
let _e612 = abs(((_e606 - (floor((_e606 / 6.2831855f)) * 6.2831855f)) - 3.1415927f));
let _e614 = (*aa_2);
param_49 = _e614;
param_50 = (_e593 - _e579);
let _e615 = rlIn_f((&param_49), (&param_50));
let _e616 = (*aa_2);
let _e618 = (*aa_2);
let _e633 = (*aa_2);
return vec2<f32>(((_e615 * smoothstep(-(_e616), _e618, (((_e593 * sin(min(_e612, 1.5f))) - 0.03f) - (0.12f * _e593)))) * _e576), (((0.7f + (0.5f * _e564)) * (0.75f + (0.25f * smoothstep(0.1f, 0.3f, (abs(sin((_e612 * 6f))) + (_e633 * 3f)))))) * mix(0.75f, 1.15f, clamp((_e593 / _e579), 0f, 1f))));
}
fn rlLin_f(c_7: ptr<function, vec3<f32>>, most: ptr<function, f32>) -> vec3<f32> {
let _e549 = (*c_7);
let _e550 = (*c_7);
(*c_7) = (_e550 * _e549);
let _e552 = (*most);
let _e553 = (*c_7);
let _e556 = (*c_7)[0u];
let _e558 = (*c_7)[1u];
let _e560 = (*c_7)[2u];
return ((_e553 * _e552) / vec3(max(max(_e556, max(_e558, _e560)), 0.1f)));
}
fn rlPale_f() -> vec3<f32> {
var param_51: vec3<f32>;
var param_52: f32;
let _e551 = given.uKind[0i];
param_51 = _e551;
param_52 = 1f;
let _e552 = rlLin_f((&param_51), (&param_52));
return mix(vec3<f32>(1.05f, 1.05f, 1.05f), _e552, vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e548 = (*a_1);
let _e549 = cos(_e548);
let _e550 = (*a_1);
let _e551 = sin(_e550);
return mat2x2<f32>(vec2<f32>(_e549, -(_e551)), vec2<f32>(_e551, _e549));
}
fn rlTop_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var p0_: vec2<f32>;
var lane: vec2<f32>;
var sn: vec2<f32>;
var st_1: vec3<f32>;
var param_53: i32;
var l_4: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var en: vec2<f32>;
var param_56: f32;
var param_57: f32;
var out: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var fw: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var best: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var a_2: vec2<f32>;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: f32;
var b_1: vec2<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec3<f32>;
var param_94: f32;
var hS: vec2<f32>;
var id: vec2<f32>;
var param_95: vec2<f32>;
var h_2: vec2<f32>;
var g: vec2<f32>;
var param_96: vec2<f32>;
var sp: vec2<f32>;
var pc: vec4<f32>;
var param_97: vec2<f32>;
var param_98: i32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: i32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var at2_: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var b_2: vec2<f32>;
var s_1: vec2<f32>;
var cb: vec2<f32>;
var nn: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var aS: vec2<f32>;
var e: vec2<f32>;
var tn: vec2<f32>;
var sh: vec2<f32>;
var on: vec2<f32>;
var bt: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var in: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: vec3<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var w_1: vec3<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var phi_8374_: f32;
var phi_8539_: f32;
var phi_8411_: f32;
var phi_8399_: f32;
var phi_8357_: f32;
var phi_8340_: vec2<f32>;
var phi_8339_: i32;
var phi_8726_: f32;
var phi_8629_: f32;
var phi_8624_: f32;
var phi_8725_: f32;
var phi_8627_: f32;
var phi_8623_: f32;
var phi_8614_: f32;
var phi_8609_: vec2<f32>;
var local: vec2<f32>;
var phi_8365_: f32;
var phi_8343_: vec2<f32>;
var phi_8341_: i32;
var phi_8364_: f32;
var phi_8342_: vec2<f32>;
var phi_8344_: vec2<f32>;
var phi_8345_: i32;
var phi_8597_: i32;
var phi_8381_: f32;
var phi_8347_: vec3<f32>;
var phi_8351_: vec3<f32>;
var phi_8367_: vec3<f32>;
var local_1: f32;
var phi_8386_: vec2<f32>;
var phi_8385_: f32;
var phi_8384_: vec3<f32>;
var phi_8548_: vec2<f32>;
var phi_8388_: vec3<f32>;
var phi_8387_: f32;
var local_2: f32;
var phi_8415_: vec3<f32>;
var local_3: f32;
var phi_8419_: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var phi_8559_: f32;
var phi_8494_: vec3<f32>;
var phi_8516_: vec3<f32>;
var phi_8506_: f32;
var phi_8485_: f32;
var phi_8477_: f32;
var phi_8470_: vec2<f32>;
var phi_8440_: f32;
var phi_8438_: vec3<f32>;
var phi_8427_: f32;
var phi_8425_: vec2<f32>;
var phi_8424_: f32;
var phi_8423_: i32;
var local_7: f32;
var phi_6113_: bool;
var local_8: f32;
var local_9: f32;
var phi_8713_: vec3<f32>;
var phi_8678_: vec2<f32>;
var phi_8585_: f32;
var phi_8583_: f32;
var phi_8677_: vec2<f32>;
var phi_8584_: f32;
var phi_8582_: f32;
var phi_8707_: f32;
var phi_8691_: f32;
var phi_8668_: f32;
var phi_8660_: vec3<f32>;
var phi_8647_: f32;
var phi_8639_: vec2<f32>;
var phi_8634_: f32;
var phi_8705_: f32;
var phi_8689_: f32;
var phi_8674_: vec2<f32>;
var phi_8666_: f32;
var phi_8658_: vec3<f32>;
var phi_8645_: f32;
var phi_8637_: vec2<f32>;
var phi_8633_: f32;
var phi_8711_: vec3<f32>;
var phi_8703_: f32;
var phi_8687_: f32;
var phi_8680_: f32;
var phi_8672_: vec2<f32>;
var phi_8664_: f32;
var phi_8656_: vec3<f32>;
var phi_8643_: f32;
var phi_8635_: vec2<f32>;
var phi_8632_: f32;
var local_10: f32;
var local_11: vec2<f32>;
var local_12: vec2<f32>;
var local_13: vec2<f32>;
var phi_8436_: f32;
var local_14: f32;
var local_15: vec3<f32>;
var local_16: f32;
var phi_8441_: f32;
var local_17: vec2<f32>;
var local_18: vec2<f32>;
var phi_8444_: f32;
var phi_8448_: f32;
var local_19: f32;
var local_20: vec3<f32>;
var phi_8452_: f32;
var local_21: f32;
var local_22: vec2<f32>;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: vec2<f32>;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: vec3<f32>;
var local_31: f32;
var phi_8509_: vec3<f32>;
var phi_8508_: vec3<f32>;
var local_32: f32;
var local_33: f32;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: vec3<f32>;
var phi_8519_: vec3<f32>;
var phi_8518_: vec3<f32>;
var local_46: f32;
var local_47: f32;
var local_48: vec2<f32>;
var local_49: f32;
var local_50: vec2<f32>;
var local_51: vec3<f32>;
let _e681 = given.uRes[1u];
let _e682 = (1.2f / _e681);
let _e684 = given.uTravel;
let _e685 = (_e684 * 0.014f);
let _e687 = given.uLow;
let _e691 = given.uOwn[4i];
let _e695 = rlStill;
let _e699 = ((0.6f + _e687) * ((1f + (0.8f * max(_e691, 0f))) * (1f - (0.85f * _e695))));
let _e700 = (*p_4);
p0_ = _e700;
let _e703 = given.uOwn[5i];
phi_8374_ = _e682;
if (_e703 != 0f) {
let _e706 = exp2((-0.5f * _e703));
let _e707 = (*p_4);
(*p_4) = (_e707 * _e706);
phi_8374_ = (_e682 * _e706);
}
let _e711 = phi_8374_;
let _e713 = (*p_4)[0u];
let _e715 = (*p_4)[1u];
let _e716 = rlLow;
let _e718 = vec2<f32>(_e713, (_e715 / _e716));
let _e719 = (mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)) * _e718);
lane = _e719;
sn = vec2<f32>(0f, 0f);
phi_8539_ = 0f;
phi_8411_ = 0f;
phi_8399_ = 0f;
phi_8357_ = 1f;
phi_8340_ = vec2<f32>(0f, 0f);
phi_8339_ = 0i;
loop {
let _e721 = phi_8539_;
let _e723 = phi_8411_;
let _e725 = phi_8399_;
let _e727 = phi_8357_;
let _e729 = phi_8340_;
let _e731 = phi_8339_;
local = _e729;
local_1 = _e727;
local_2 = _e725;
local_3 = _e723;
local_4 = _e725;
local_5 = _e725;
local_6 = _e725;
local_7 = _e721;
local_8 = _e725;
local_9 = _e725;
local_46 = _e725;
if (_e731 < 5i) {
param_53 = _e731;
let _e733 = rlStone_f((&param_53));
st_1 = _e733;
let _e735 = (_e719 - _e733.xy);
l_4 = _e735;
let _e737 = st_1[2u];
let _e738 = rlPad;
let _e739 = (_e737 + _e738);
let _e740 = f32(_e731);
let _e741 = st_1[2u];
if (_e741 < 0.004f) {
phi_8725_ = _e721;
phi_8627_ = _e723;
phi_8623_ = _e725;
phi_8614_ = _e727;
phi_8609_ = _e729;
continue;
}
phi_8726_ = _e721;
if (_e731 < 3i) {
param_54 = _e735;
param_55 = _e739;
let _e744 = rlRd_f((&param_54), (&param_55));
let _e746 = l_4[1u];
let _e748 = l_4[1u];
let _e749 = l_4[1u];
let _e755 = lane[1u];
lane[1u] = (_e755 - ((_e744 * _e746) / max((_e748 * _e749), (_e739 * _e739))));
phi_8726_ = (_e721 + _e744);
}
let _e759 = phi_8726_;
let _e760 = (_e735 * vec2<f32>(0.86f, 1.1f));
let _e761 = length(_e760);
let _e762 = st_1[2u];
if (_e761 > (_e762 + 0.2f)) {
phi_8725_ = _e759;
phi_8627_ = _e723;
phi_8623_ = _e725;
phi_8614_ = _e727;
phi_8609_ = _e729;
continue;
}
let _e765 = st_1[2u];
en = (_e760 / vec2(_e765));
let _e768 = st_1[2u];
let _e770 = en[0u];
let _e778 = en[1u];
let _e780 = en[0u];
let _e787 = (_e768 * ((0.94f + (0.05f * sin(((_e770 * 2.6f) + (_e740 * 2.1f))))) + (0.045f * sin((((_e778 * 3.1f) + _e780) + (_e740 * 4.7f))))));
let _e788 = (_e761 - _e787);
let _e789 = max(_e788, 0f);
param_56 = _e711;
param_57 = _e788;
let _e790 = rlIn_f((&param_56), (&param_57));
let _e793 = (_e760 / vec2(max(_e761, 0.001f)));
out = _e793;
phi_8629_ = _e723;
phi_8624_ = _e725;
if (_e790 > _e725) {
let _e796 = clamp((_e761 / _e787), 0f, 1f);
sn = ((_e793 * _e796) * _e796);
phi_8629_ = (1f - (_e796 * _e796));
phi_8624_ = _e790;
}
let _e802 = phi_8629_;
let _e804 = phi_8624_;
let _e807 = given.uTime;
param_58 = 0f;
param_59 = 0.2f;
param_60 = _e789;
let _e812 = rlOff_f((&param_58), (&param_59), (&param_60));
param_61 = -0.05f;
param_62 = 0.2f;
param_63 = _e789;
let _e814 = rlOff_f((&param_61), (&param_62), (&param_63));
let _e817 = out[0u];
param_64 = 0f;
param_65 = 0.06f;
param_66 = _e789;
let _e823 = rlOff_f((&param_64), (&param_65), (&param_66));
phi_8725_ = _e759;
phi_8627_ = _e802;
phi_8623_ = _e804;
phi_8614_ = (_e727 * (1f - (0.6f * _e823)));
phi_8609_ = (_e729 + (((((_e793 * cos((((_e789 * 110f) - _e807) + _e740))) * _e812) * _e814) * (0.65f + (0.35f * _e817))) * 0.8f));
continue;
} else {
break;
}
continuing {
let _e828 = phi_8725_;
let _e830 = phi_8627_;
let _e832 = phi_8623_;
let _e834 = phi_8614_;
let _e836 = phi_8609_;
phi_8539_ = _e828;
phi_8411_ = _e830;
phi_8399_ = _e832;
phi_8357_ = _e834;
phi_8340_ = _e836;
phi_8339_ = (_e731 + 1i);
}
}
let _e840 = (_e719 - vec2<f32>((_e684 * 0.015400001f), 0f));
fw = _e840;
let _e843 = given.uTime;
param_67 = ((_e840 * vec2<f32>(5f, 10f)) + vec2<f32>(0f, (_e843 * 0.1f)));
let _e847 = rlN_f((&param_67));
let _e848 = (_e847 - 0.5f);
param_68 = (((_e840 * vec2<f32>(13f, 42f)) + vec2((_e848 * 2f))) + vec2<f32>((_e843 * 0.12f), (_e843 * -0.15f)));
let _e858 = rlN_f((&param_68));
let _e859 = (_e858 - 0.5f);
let _e861 = fw[0u];
let _e864 = fw[1u];
let _e873 = fw[1u];
let _e875 = fw[0u];
let _e880 = (_e843 * 0.5f);
let _e883 = ((0.5f * sin(((((_e861 * 61f) + (_e864 * 25f)) + (_e848 * 9f)) + (_e843 * 0.4f)))) * sin(((((_e873 * 105f) - (_e875 * 17f)) + (_e859 * 7f)) + _e880)));
let _e884 = rlStill;
let _e888 = local;
let _e892 = (_e848 + _e859);
let _e897 = ((_e888 * (1f - (0.5f * _e884))) + ((vec2<f32>((_e859 + (_e883 * 0.5f)), (_e892 + _e883)) * _e699) * 0.7f));
phi_8364_ = 0f;
phi_8342_ = _e897;
if (_e691 > 0f) {
phi_8365_ = 0f;
phi_8343_ = _e897;
phi_8341_ = 0i;
loop {
let _e900 = phi_8365_;
let _e902 = phi_8343_;
let _e904 = phi_8341_;
local_49 = _e900;
local_50 = _e902;
if (_e904 < 2i) {
let _e906 = f32(_e904);
let _e912 = ((_e718 * (5f + (2.5f * _e906))) + vec2((_e906 * 7.3f)));
let _e913 = floor(_e912);
param_69 = (_e913 + vec2<f32>(60f, 60f));
let _e915 = hash21_f((&param_69));
let _e921 = fract(((_e843 * (0.4f + (0.2f * _e915))) + (_e915 * 7f)));
let _e931 = (_e912 - ((_e913 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(fract((_e915 * 53f)), fract((_e915 * 91f))) - vec2<f32>(0.5f, 0.5f)) * 0.2f)));
let _e932 = length(_e931);
let _e934 = (_e932 - (0.4f * _e921));
let _e935 = (_e934 * 22f);
let _e941 = ((exp(((_e934 * -22f) * _e935)) * (1f - _e921)) * _e691);
local_47 = (_e900 + _e941);
local_48 = (_e902 + (((((mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)) * _e931) / vec2(max(_e932, 0.01f))) * _e935) * _e941) * 0.8f));
continue;
} else {
break;
}
continuing {
let _e2298 = local_47;
phi_8365_ = _e2298;
let _e2301 = local_48;
phi_8343_ = _e2301;
phi_8341_ = (_e904 + 1i);
}
}
let _e2305 = local_49;
phi_8364_ = _e2305;
let _e2308 = local_50;
phi_8342_ = _e2308;
}
let _e953 = phi_8364_;
let _e955 = phi_8342_;
let _e963 = vec2<f32>((0.16f * sin((_e843 * 0.047f))), (-0.12f + (0.1f * cos((_e843 * 0.039f)))));
let _e964 = (_e718 - _e963);
let _e965 = length(_e964);
let _e967 = given.uHits;
let _e968 = (1f - _e967);
let _e970 = (_e965 - (_e968 * 0.4f));
let _e971 = (_e970 * 60f);
phi_8344_ = _e955;
if (_e965 > 0.001f) {
phi_8344_ = (_e955 - ((((((mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)) * _e964) / vec2(_e965)) * _e971) * exp((((_e970 * -60f) * _e971) * 0.6f))) * _e967) * 1.2f));
}
let _e988 = phi_8344_;
let _e989 = (*p_4)[0u];
let _e991 = (*p_4)[1u];
let _e995 = mix(vec3<f32>(0.004f, 0.015f, 0.02f), vec3<f32>(0.002f, 0.005f, 0.014f), vec3(smoothstep(-0.6f, 0.6f, ((_e989 * 0.5f) - _e991))));
let _e996 = dot(_e988, vec2<f32>(0.565832f, 0.824798f));
let _e999 = given.uOwn[7i];
phi_8381_ = 0f;
phi_8347_ = _e995;
if (_e999 < 0f) {
let _e1003 = ((_e719 + (_e988 * 0.006f)) * 15f);
best = vec2<f32>(9f, 0f);
phi_8345_ = -1i;
loop {
let _e1006 = phi_8345_;
if (_e1006 < 2i) {
phi_8597_ = -1i;
loop {
let _e1009 = phi_8597_;
if (_e1009 < 2i) {
let _e1014 = (floor(_e1003) + vec2<f32>(f32(_e1009), f32(_e1006)));
param_70 = (_e1014 + vec2<f32>(400f, 400f));
let _e1016 = hash21_f((&param_70));
param_71 = (_e1016 * 20f);
let _e1028 = rot_f((&param_71));
let _e1036 = (length(((_e1028 * (((_e1014 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(fract((_e1016 * 37f)), fract((_e1016 * 71f))) - vec2<f32>(0.5f, 0.5f)) * 0.7f)) - _e1003)) * vec2<f32>(1f, 1.35f))) / (0.45f + (0.35f * fract((_e1016 * 113f)))));
let _e1038 = best[0u];
if (_e1036 < _e1038) {
best = vec2<f32>(_e1036, _e1016);
}
continue;
} else {
break;
}
continuing {
phi_8597_ = (_e1009 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_8345_ = (_e1006 + 1i);
}
}
let _e1044 = best[0u];
let _e1045 = best[0u];
let _e1051 = given.uKind[2i];
param_72 = _e1051;
param_73 = 0.55f;
let _e1052 = rlLin_f((&param_72), (&param_73));
let _e1054 = best[1u];
let _e1060 = best[1u];
param_74 = (_e1003 * 5f);
let _e1071 = noise_f((&param_74));
let _e1076 = (1f - abs(_e892));
let _e1078 = (_e1076 * (_e1076 * _e1076));
let _e1081 = rlDay;
let _e1083 = rlMoon;
phi_8381_ = (_e999 * -0.4f);
phi_8347_ = (_e995 + ((((((mix(vec3<f32>(0.5f, 0.46f, 0.4f), _e1052, vec3((0.5f * fract((_e1054 * 17f))))) * (0.35f + (0.8f * fract((_e1060 * 5.3f))))) * (0.12f + (0.88f * sqrt(clamp((1f - (_e1044 * _e1045)), 0f, 1f))))) * (0.85f + (0.3f * _e1071))) * -(_e999)) * (mix(0.03f, 1.5f, _e1081) + (0.06f * _e1083))) * (0.8f + ((0.5f * _e1078) * _e1078))));
}
let _e1094 = phi_8381_;
let _e1096 = phi_8347_;
let _e1097 = rlDay;
phi_8351_ = _e1096;
if (_e1097 > 0f) {
let _e1099 = rlDay;
let _e1104 = rlPale_f();
let _e1109 = p0_[1u];
let _e1111 = p0_[0u];
phi_8351_ = mix(_e1096, (_e1104 * ((0.8f + (0.25f * smoothstep(-0.9f, 0.9f, _e996))) + (0.1f * (_e1109 - (_e1111 * 0.4f))))), vec3((_e1099 * mix(1f, 0.4f, max(-(_e999), 0f)))));
}
let _e1120 = phi_8351_;
let _e1121 = rlMoon;
phi_8367_ = _e1120;
if (_e1121 > 0f) {
let _e1126 = rlMoon;
let _e1131 = length(((_e700 - vec2<f32>(0.02f, 0.26f)) + (_e988 * 0.03f)));
let _e1137 = rlMoon;
param_75 = 0.01f;
param_76 = (_e1131 - 0.085f);
let _e1141 = rlIn_f((&param_75), (&param_76));
phi_8367_ = (_e1120 + ((((vec3<f32>(0.02f, 0.045f, 0.06f) * (0.6f + (0.8f * smoothstep(0f, 0.9f, _e996)))) + (vec3<f32>(0.14f, 0.17f, 0.19f) * exp((_e1131 * -6f)))) + ((vec3<f32>(0.9f, 0.86f, 0.75f) * smoothstep(0.4f, 0.8f, _e1137)) * _e1141)) * _e1126));
}
let _e1147 = phi_8367_;
let _e1148 = rlSnow;
let _e1151 = local_1;
let _e1154 = rlDay;
let _e1158 = (_e1147 + ((vec3<f32>(0.03f, 0.05f, 0.06f) * _e953) * (1f + (4f * _e1154))));
let _e1159 = rlGrow;
phi_8386_ = _e988;
phi_8385_ = _e1094;
phi_8384_ = _e1158;
if (_e1159 > 0f) {
let _e1170 = rlGrow;
param_77 = ((_e840 * 7.5f) + (sin(((_e840.yx * 9f) + vec2<f32>(0f, (_e843 * 0.3f)))) * 0.04f));
param_78 = (_e1170 * 0.56f);
param_79 = (_e711 * 7.5f);
let _e1173 = rlPads_f((&param_77), (&param_78), (&param_79));
a_2 = _e1173;
let _e1176 = rlGrow;
param_80 = ((_e840 * 3.6f) + vec2<f32>(20f, 20f));
param_81 = (_e1176 * 0.4f);
param_82 = (_e711 * 3.6f);
let _e1179 = rlPads_f((&param_80), (&param_81), (&param_82));
b_1 = _e1179;
let _e1181 = b_1[0u];
let _e1183 = a_2[0u];
if (_e1181 > _e1183) {
a_2 = _e1179;
}
let _e1187 = given.uKind[2i];
param_83 = _e1187;
param_84 = 1f;
let _e1188 = rlLin_f((&param_83), (&param_84));
let _e1191 = rlMoon;
let _e1196 = rlDay;
let _e1200 = a_2[1u];
let _e1202 = a_2[0u];
let _e1205 = a_2[0u];
let _e1208 = a_2[0u];
phi_8386_ = (_e988 * (1f - (0.8f * _e1208)));
phi_8385_ = max(_e1094, (_e1205 * 0.8f));
phi_8384_ = mix(_e1158, (mix(((vec3<f32>(0.01f, 0.024f, 0.018f) + (_e1188 * 0.015f)) + (vec3<f32>(0.02f, 0.045f, 0.045f) * _e1191)), (vec3<f32>(0.1f, 0.24f, 0.14f) + (_e1188 * 0.2f)), vec3(_e1196)) * _e1200), vec3(_e1202));
}
let _e1213 = phi_8386_;
let _e1215 = phi_8385_;
let _e1217 = phi_8384_;
let _e1218 = rlSnow;
phi_8548_ = _e1213;
phi_8388_ = _e1217;
phi_8387_ = _e1215;
if (_e1218 > 0f) {
param_85 = ((_e719 * 2.3f) + vec2<f32>(3f, 3f));
let _e1222 = rlN_f((&param_85));
param_86 = (_e719 * 7f);
let _e1224 = rlN_f((&param_86));
param_87 = (_e719 * 40f);
let _e1228 = rlN_f((&param_87));
let _e1230 = ((_e1222 + (0.5f * _e1224)) + (0.16f * _e1228));
let _e1231 = (_e719 + vec2<f32>(-0.00674f, 0.035421f));
param_88 = ((_e1231 * 2.3f) + vec2<f32>(3f, 3f));
let _e1234 = rlN_f((&param_88));
param_89 = (_e1231 * 7f);
let _e1237 = rlN_f((&param_89));
let _e1240 = rlMoon;
let _e1244 = rlPale_f();
let _e1245 = rlDay;
let _e1254 = gl_FragCoord_1[0u];
let _e1256 = gl_FragCoord_1[1u];
let _e1258 = gl_FragCoord_1;
param_90 = floor((vec4<f32>(_e1254, (_e681 - _e1256), _e1258.z, _e1258.w).xy * 0.5f));
let _e1266 = hash21_f((&param_90));
let _e1270 = rlSnow;
let _e1273 = rlSnow;
let _e1275 = rlSnow;
phi_8548_ = (_e1213 * (1f - _e1275));
phi_8388_ = mix(_e1217, ((mix((vec3<f32>(0.03f, 0.05f, 0.085f) * (1f + (3f * _e1240))), _e1244, vec3(_e1245)) * ((0.85f - (1.9f * ((_e1230 - _e1234) - (0.5f * _e1237)))) + (0.2f * _e1230))) * (0.94f + (0.12f * _e1266))), vec3(_e1270));
phi_8387_ = max(_e1215, _e1273);
}
let _e1279 = phi_8548_;
let _e1281 = phi_8388_;
let _e1283 = phi_8387_;
let _e1286 = (*p_4)[1u];
let _e1292 = given.uHigh;
let _e1296 = (1f - _e1283);
let _e1299 = ((_e1281 + ((((vec3<f32>(0.006f, 0.02f, 0.028f) * smoothstep(0.15f, 1.1f, _e996)) * (0.25f + clamp((_e1286 + 0.5f), 0f, 1f))) * (0.8f + (0.6f * _e1292))) * _e1296)) * mix(_e1151, 1f, (0.8f * _e1148)));
let _e1301 = local_2;
phi_8559_ = 0f;
phi_8494_ = _e1299;
if (_e1301 > 0f) {
param_91 = (_e719 * 24f);
let _e1304 = noise_f((&param_91));
param_92 = (_e719 * 85f);
let _e1307 = noise_f((&param_92));
let _e1309 = ((_e1304 * 0.6f) + (_e1307 * 0.4f));
let _e1310 = sn;
let _e1314 = clamp((0.35f + (0.8f * dot(_e1310, vec2<f32>(-0.011f, 0.873f)))), 0f, 1f);
let _e1323 = (((vec3<f32>(0.006f, 0.0095f, 0.014f) * (0.35f + _e1309)) * (0.25f + (2.2f * _e1314))) + ((vec3<f32>(0.02f, 0.034f, 0.045f) * smoothstep(0.62f, 0.8f, _e1309)) * _e1314));
let _e1324 = rlDay;
let _e1326 = rlMoon;
phi_8415_ = _e1323;
if ((_e1324 > 0f) || (_e1326 > 0f)) {
let _e1329 = rlMoon;
let _e1335 = given.uKind[2i];
param_93 = _e1335;
param_94 = 0.7f;
let _e1336 = rlLin_f((&param_93), (&param_94));
let _e1345 = rlDay;
phi_8415_ = mix((_e1323 * (1f + (4f * _e1329))), (((vec3<f32>(0.12f, 0.12f, 0.12f) + (_e1336 * 0.3f)) * (0.3f + (0.7f * _e1309))) * (0.3f + (1.2f * _e1314))), vec3(_e1345));
}
let _e1349 = phi_8415_;
let _e1350 = rlSnow;
let _e1353 = local_3;
let _e1354 = max(_e1353, (0.2f * _e1350));
let _e1355 = rlSnow;
phi_8419_ = _e1349;
if (_e1355 > 0f) {
let _e1357 = rlMoon;
let _e1361 = rlPale_f();
let _e1362 = rlDay;
let _e1365 = sn;
let _e1372 = rlSnow;
let _e1378 = sn[1u];
phi_8419_ = mix(_e1349, (mix((vec3<f32>(0.04f, 0.065f, 0.11f) * (1f + (3f * _e1357))), _e1361, vec3(_e1362)) * ((0.75f + (0.35f * dot(_e1365, vec2<f32>(-0.3f, 0.9f)))) + (0.35f * _e1309))), vec3((_e1372 * smoothstep(0.1f, 0.25f, ((((0.5f * _e1354) + (0.3f * (_e1309 - 0.5f))) + (0.4f * _e1378)) + 0.15f)))));
}
let _e1387 = phi_8419_;
let _e1393 = local_4;
let _e1395 = local_5;
let _e1397 = local_6;
phi_8559_ = _e1309;
phi_8494_ = mix(_e1299, (_e1387 * (0.2f + (0.8f * smoothstep(0f, 0.2f, _e1354)))), vec3<f32>(_e1393, _e1395, _e1397));
}
let _e1401 = phi_8559_;
let _e1403 = phi_8494_;
let _e1404 = rlSz;
let _e1405 = (0.33f * _e1404);
let _e1406 = rlSz;
let _e1407 = (0.2f * _e1406);
let _e1410 = given.uOwn[6i];
let _e1411 = max(_e1410, 0f);
let _e1415 = lane[1u];
hS = vec2<f32>(0f, 0f);
let _e1419 = given.uSpace;
let _e1423 = given.uMic;
let _e1428 = select(1f, 2f, ((_e703 + _e999) > 0.3f));
phi_8516_ = vec3<f32>(0f, 0f, 0f);
phi_8506_ = 0f;
phi_8485_ = 0f;
phi_8477_ = 0f;
phi_8470_ = vec2<f32>(0f, 0f);
phi_8440_ = 0f;
phi_8438_ = vec3<f32>(0f, 0f, 0f);
phi_8427_ = 0f;
phi_8425_ = vec2<f32>(0f, 0f);
phi_8424_ = 0f;
phi_8423_ = 0i;
loop {
let _e1430 = phi_8516_;
let _e1432 = phi_8506_;
let _e1434 = phi_8485_;
let _e1436 = phi_8477_;
let _e1438 = phi_8470_;
let _e1440 = phi_8440_;
let _e1442 = phi_8438_;
let _e1444 = phi_8427_;
let _e1446 = phi_8425_;
let _e1448 = phi_8424_;
let _e1450 = phi_8423_;
local_10 = _e1448;
local_11 = _e1446;
local_12 = _e1446;
local_13 = _e1446;
local_14 = _e1444;
local_15 = _e1442;
local_16 = _e1440;
local_17 = _e1446;
local_18 = _e1446;
local_19 = _e1444;
local_20 = _e1442;
local_21 = _e1444;
local_22 = _e1438;
local_23 = _e1444;
local_24 = _e1442;
local_25 = _e1442;
local_26 = _e1444;
local_27 = _e1446;
local_28 = _e1442;
local_29 = _e1444;
local_30 = _e1442;
local_31 = _e1444;
local_32 = _e1436;
local_33 = _e1434;
local_34 = _e1442;
local_35 = _e1442;
local_36 = _e1444;
local_37 = _e1432;
local_38 = _e1432;
local_39 = _e1432;
local_40 = _e1434;
local_41 = _e1434;
local_42 = _e1434;
local_43 = _e1432;
local_44 = _e1434;
local_45 = _e1430;
local_51 = _e1430;
if (_e1450 < select(6i, 10i, (_e1428 > 1f))) {
let _e1457 = ((floor((_e1415 / _e1407)) + _e1428) - f32((_e1450 / 2i)));
let _e1459 = fract((_e1457 * 0.5f));
let _e1461 = lane[0u];
id = vec2<f32>(((floor(((((_e1461 - _e685) / _e1405) - 0.5f) - _e1459)) + 1f) - f32((_e1450 - (i32(floor((f32(_e1450) / f32(2i)))) * 2i)))), _e1457);
let _e1479 = local_7;
let _e1480 = (_e1479 == 0f);
phi_6113_ = _e1480;
if _e1480 {
let _e1483 = lane[1u];
let _e1486 = rlSz;
phi_6113_ = (abs((((_e1457 + 0.5f) * _e1407) - _e1483)) > (0.24f * _e1486));
}
let _e1490 = phi_6113_;
if _e1490 {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
let _e1492 = id[0u];
let _e1495 = id[1u];
param_95 = vec2<f32>((_e1492 + 5f), (_e1495 + 31f));
let _e1498 = hash21_f((&param_95));
let _e1499 = abs(_e1410);
if (_e1498 > (0.78f + (0.3f * _e1499))) {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
let _e1503 = (_e1457 + 4f);
let _e1512 = (1f - (max(-(_e1410), 0f) * smoothstep(0.1f, 0.3f, abs(((_e1503 - (floor((_e1503 / 9f)) * 9f)) - 4f)))));
if (_e1512 < 0.01f) {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
h_2 = vec2<f32>(fract((_e1498 * 91.7f)), _e1498);
g = fract((vec2<f32>(313.7f, 47.1f) * _e1498));
let _e1519 = id[0u];
let _e1522 = h_2[0u];
let _e1525 = (1f - _e1411);
let _e1531 = id[1u];
let _e1534 = g[0u];
let _e1540 = vec2<f32>((((((_e1519 + 0.5f) + (((_e1522 - 0.5f) * 0.4f) * _e1525)) + _e1459) * _e1405) + _e685), (((_e1531 + 0.5f) + (((_e1534 - 0.5f) * 0.3f) * _e1525)) * _e1407));
let _e1541 = lane;
let _e1542 = (_e1540 - _e1541);
let _e1543 = dot(_e1542, _e1542);
let _e1545 = rlSz;
let _e1547 = rlSz;
if (_e1543 > (((0.065f * _e1428) * _e1545) * _e1547)) {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
param_96 = _e1540;
let _e1550 = rlPart_f((&param_96));
let _e1551 = (_e719 - _e1550);
let _e1553 = rlSz;
let _e1555 = rlSz;
if (dot(_e1551, _e1551) > ((0.042f * _e1553) * _e1555)) {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
let _e1558 = (_e1550 * mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)));
sp = _e1558;
let _e1560 = sp[0u];
let _e1564 = sp[1u];
let _e1565 = rlLow;
param_97 = vec2<f32>(((_e1560 * 0.56179774f) + 0.5f), (0.5f - (_e1564 * _e1565)));
let _e1569 = piece_f((&param_97));
pc = _e1569;
let _e1571 = h_2[1u];
let _e1576 = pc[3u];
let _e1579 = (max(step(_e1571, (0.4f + (0.7f * _e1499))), smoothstep(0.1f, 0.5f, _e1576)) * _e1512);
if (_e1579 < 0.01f) {
phi_8711_ = _e1430;
phi_8703_ = _e1432;
phi_8687_ = _e1434;
phi_8680_ = _e1436;
phi_8672_ = _e1438;
phi_8664_ = _e1440;
phi_8656_ = _e1442;
phi_8643_ = _e1444;
phi_8635_ = _e1446;
phi_8632_ = _e1448;
continue;
}
let _e1582 = g[1u];
let _e1584 = i32((_e1582 * 4.99f));
let _e1585 = h_2[0u];
let _e1587 = g[0u];
let _e1589 = ((_e1585 * 60f) + (_e1587 * 9f));
let _e1590 = smoothstep(0f, 0.4f, _e1579);
let _e1591 = (_e1558 - _e963);
let _e1592 = dot(_e1591, _e1591);
let _e1596 = (((4f * _e967) * _e968) * exp((_e1592 * -8f)));
let _e1614 = sp[1u];
let _e1615 = rlLow;
param_98 = _e1584;
let _e1620 = h_2[0u];
param_99 = _e1620;
let _e1621 = pc[3u];
param_100 = _e1621;
param_101 = (clamp(((_e1614 * _e1615) + 0.5f), 0f, 1f) * 0.9f);
let _e1622 = rlB_f((&param_98), (&param_99), (&param_100), (&param_101));
let _e1625 = given.uKeys;
let _e1639 = given.uOwn[0i];
let _e1646 = (((_e1622 * _e1579) * (1f + ((0.4f * _e1625) * clamp(sin((_e1589 + _e843)), 0f, 1f)))) + (((1.6f * _e967) * exp((_e1592 * -3f))) * clamp((2f * (abs(_e1639) + abs(_e691))), 0f, 1f)));
param_102 = _e1584;
let _e1647 = rlPap_f((&param_102));
let _e1649 = rlSz;
let _e1651 = ((_e719 - (_e1550 + ((vec2<f32>(sin(((_e843 * 0.31f) + _e1589)), cos(((_e843 * 0.27f) + _e1589))) * (0.003f + (0.006f * _e687))) + (vec2<f32>(sin(_e1589), cos(_e1589)) * (_e1596 * 0.012f))))) / vec2(_e1649));
let _e1652 = length(_e1651);
param_103 = 0.06f;
param_104 = 0.2f;
param_105 = _e1652;
let _e1656 = rlOff_f((&param_103), (&param_104), (&param_105));
let _e1657 = rlSz;
let _e1658 = rlSz;
param_106 = 0.04f;
param_107 = 0.065f;
param_108 = (_e1543 / (_e1657 * _e1658));
let _e1661 = rlOff_f((&param_106), (&param_107), (&param_108));
let _e1662 = (_e1656 * _e1661);
let _e1666 = ((_e1662 * ((0.0023f + (0.0006f * _e1419)) + (0.0005f * _e1423))) / ((_e1652 * _e1652) + 0.0012f));
let _e1667 = -((_e1651 / vec2(max(_e1652, 0.001f))));
let _e1668 = dot(_e1667, _e1279);
let _e1669 = clamp(_e1668, 0f, 1f);
let _e1690 = rlStill;
let _e1694 = sn;
let _e1706 = given.uTone;
let _e1715 = local_8;
let _e1718 = (_e1430 + ((_e1647 * _e1646) * mix(((_e1666 * mix((0.16f + ((1.5f * _e1669) * _e1669)), 0.6f, _e1283)) + ((((((smoothstep(0.5f, 0.9f, (sin((((_e1652 * 150f) - (_e843 * 1.2f)) + _e1589)) + _e1668)) * _e1662) * 0.5f) * _e1296) * (1f - (0.7f * _e1690))) * (0.16f + (0.2f * _e1706))) * _e1662)), ((_e1666 * ((0.1f + (1.6f * clamp((dot(_e1667, _e1694) + 0.05f), 0f, 1f))) * (0.2f + (1.2f * _e1401)))) * 1.8f), _e1715)));
at2_ = (_e1651 * mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)));
let _e1721 = at2_[0u];
let _e1723 = at2_[1u];
let _e1724 = -(_e1723);
phi_8713_ = _e1718;
if ((_e1724 > 0f) && (_e1724 < 0.2f)) {
param_109 = 0.028f;
param_110 = 0.05f;
param_111 = abs((_e1721 + ((_e892 * (0.01f + (_e1723 * -0.25f))) * _e699)));
let _e1739 = rlOff_f((&param_109), (&param_110), (&param_111));
param_112 = 0.12f;
param_113 = 0.2f;
param_114 = _e1724;
let _e1751 = rlOff_f((&param_112), (&param_113), (&param_114));
let _e1754 = local_9;
phi_8713_ = (_e1718 + (((((((((((_e1647 * 0.8f) + vec3<f32>(0.12f, 0.05f, 0f)) * _e1646) * 0.8f) * _e1662) * _e1739) * exp((_e1723 * 14f))) * smoothstep(-0.2f, 0.15f, (((_e859 + (_e883 * 0.8f)) + 0.3f) - (_e1723 * -3.2f)))) * _e1751) * (1f - _e1754)) * _e1296));
}
let _e1760 = phi_8713_;
let _e1761 = sp[0u];
let _e1763 = sp[1u];
let _e1777 = ((mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f)) * (vec2<f32>((_e1761 * 0.03f), (0.062f + (_e1763 * 0.03f))) + (vec2<f32>(0.003f, 0.002f) * sin((_e880 + _e1589))))) * ((1f + (0.6f * _e703)) + (0.2f * min(_e703, 0f))));
let _e1779 = (_e1651 - (_e1777 * 0.5f));
phi_8705_ = _e1432;
phi_8689_ = _e1434;
phi_8674_ = _e1438;
phi_8666_ = _e1440;
phi_8658_ = _e1442;
phi_8645_ = _e1444;
phi_8637_ = _e1446;
phi_8633_ = _e1448;
if (dot(_e1779, _e1779) < 0.0121f) {
let _e1782 = g[0u];
param_115 = (((((_e1782 * 6f) * _e1525) + (0.4f * _e1411)) + (0.2f * sin(((_e843 * 0.11f) + _e1589)))) + ((_e1596 * 0.3f) * sin((_e1589 * 3f))));
let _e1797 = rot_f((&param_115));
let _e1798 = (_e1797 * _e1651);
b_2 = _e1798;
let _e1799 = (_e1797 * _e1777);
s_1 = _e1799;
cb = ((abs((_e1798 - (_e1799 * 0.5f))) - vec2<f32>(0.04f, 0.04f)) - (abs(_e1799) * 0.5f));
let _e1808 = s_1[1u];
let _e1811 = s_1[0u];
let _e1816 = (vec2<f32>(-(_e1808), _e1811) / vec2(max(length(_e1799), 0.001f)));
nn = _e1816;
let _e1818 = b_2[0u];
let _e1821 = b_2[1u];
param_116 = _e711;
param_117 = (max(abs(_e1818), abs(_e1821)) - 0.0488f);
let _e1825 = rlIn_f((&param_116), (&param_117));
let _e1827 = cb[0u];
let _e1829 = cb[1u];
let _e1834 = nn[0u];
let _e1837 = nn[1u];
param_118 = _e711;
param_119 = max(max(_e1827, _e1829), (abs(dot(_e1798, _e1816)) - (0.04f * (abs(_e1834) + abs(_e1837)))));
let _e1843 = rlIn_f((&param_118), (&param_119));
let _e1846 = given.uOwn[2i];
if (_e1846 > 0f) {
let _e1848 = smoothstep(0.25f, 0.75f, _e1846);
let _e1850 = rlLow;
let _e1853 = ((_e1779 * mat2x2<f32>(vec2<f32>(0.9211f, -0.3894f), vec2<f32>(0.3894f, 0.9211f))) * vec2<f32>(1f, (_e1850 * 1.25f)));
param_120 = _e711;
param_121 = (length(_e1853) - 0.052f);
let _e1856 = rlIn_f((&param_120), (&param_121));
phi_8678_ = _e1438;
if (max(_e1825, _e1856) > min(_e1448, 0.5f)) {
phi_8678_ = _e1853;
}
let _e1861 = phi_8678_;
param_122 = _e711;
param_123 = (_e1652 - 0.03f);
let _e1863 = rlIn_f((&param_122), (&param_123));
let _e1865 = rlSnow;
phi_8677_ = _e1861;
phi_8584_ = mix(_e1843, _e1856, _e1848);
phi_8582_ = (mix(_e1825, _e1863, _e1848) * (1f - _e1865));
} else {
phi_8585_ = _e1843;
phi_8583_ = _e1825;
if (_e1846 < 0f) {
let _e1871 = smoothstep(0.25f, 0.75f, -(_e1846));
param_124 = (_e1797 * (_e1651 - (_e1777 * 0.15f)));
param_125 = _e711;
let _e1877 = rlLily_f((&param_124), (&param_125));
phi_8585_ = mix(_e1843, _e1877.x, _e1871);
phi_8583_ = (_e1825 * (1f - _e1871));
}
let _e1881 = phi_8585_;
let _e1883 = phi_8583_;
phi_8677_ = _e1438;
phi_8584_ = _e1881;
phi_8582_ = _e1883;
}
let _e1885 = phi_8677_;
let _e1887 = phi_8584_;
let _e1889 = phi_8582_;
let _e1890 = max(_e1889, _e1887);
phi_8707_ = _e1432;
phi_8691_ = _e1434;
phi_8668_ = _e1440;
phi_8660_ = _e1442;
phi_8647_ = _e1444;
phi_8639_ = _e1446;
phi_8634_ = _e1448;
if (_e1890 > min(_e1448, 0.5f)) {
hS = _e1799;
let _e1895 = h_2[0u];
phi_8707_ = (_e1889 * _e1590);
phi_8691_ = (_e1887 * _e1590);
phi_8668_ = _e1895;
phi_8660_ = _e1647;
phi_8647_ = _e1646;
phi_8639_ = _e1798;
phi_8634_ = _e1890;
}
let _e1897 = phi_8707_;
let _e1899 = phi_8691_;
let _e1901 = phi_8668_;
let _e1903 = phi_8660_;
let _e1905 = phi_8647_;
let _e1907 = phi_8639_;
let _e1909 = phi_8634_;
phi_8705_ = _e1897;
phi_8689_ = _e1899;
phi_8674_ = _e1885;
phi_8666_ = _e1901;
phi_8658_ = _e1903;
phi_8645_ = _e1905;
phi_8637_ = _e1907;
phi_8633_ = _e1909;
}
let _e1911 = phi_8705_;
let _e1913 = phi_8689_;
let _e1915 = phi_8674_;
let _e1917 = phi_8666_;
let _e1919 = phi_8658_;
let _e1921 = phi_8645_;
let _e1923 = phi_8637_;
let _e1925 = phi_8633_;
phi_8711_ = _e1760;
phi_8703_ = _e1911;
phi_8687_ = _e1913;
phi_8680_ = max(_e1436, (_e1579 * exp(((-(_e1652) * _e1652) * 220f))));
phi_8672_ = _e1915;
phi_8664_ = _e1917;
phi_8656_ = _e1919;
phi_8643_ = _e1921;
phi_8635_ = _e1923;
phi_8632_ = _e1925;
continue;
} else {
break;
}
continuing {
let _e1927 = phi_8711_;
let _e1929 = phi_8703_;
let _e1931 = phi_8687_;
let _e1933 = phi_8680_;
let _e1935 = phi_8672_;
let _e1937 = phi_8664_;
let _e1939 = phi_8656_;
let _e1941 = phi_8643_;
let _e1943 = phi_8635_;
let _e1945 = phi_8632_;
phi_8516_ = _e1927;
phi_8506_ = _e1929;
phi_8485_ = _e1931;
phi_8477_ = _e1933;
phi_8470_ = _e1935;
phi_8440_ = _e1937;
phi_8438_ = _e1939;
phi_8427_ = _e1941;
phi_8425_ = _e1943;
phi_8424_ = _e1945;
phi_8423_ = (_e1450 + 1i);
}
}
let _e1948 = local_10;
let _e2424 = local_51;
phi_8519_ = _e2424;
phi_8518_ = _e1403;
if (_e1948 > 0f) {
let _e1951 = hS[0u];
let _e1955 = hS[1u];
let _e1959 = hS;
let _e1961 = max(abs(_e1959), vec2<f32>(0.001f, 0.001f));
aS = _e1961;
let _e1963 = local_11;
let _e1965 = ((_e1963 * vec2<f32>(select(1f, -1f, (_e1951 < 0f)), select(1f, -1f, (_e1955 < 0f)))) / _e1961);
e = _e1965;
tn = (_e1965 + (vec2<f32>(0.04f, 0.04f) / _e1961));
sh = smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.018f, 0.018f), _e1961);
let _e1970 = tn[0u];
let _e1972 = tn[1u];
let _e1974 = clamp(min(_e1970, _e1972), 0f, 1f);
let _e1975 = tn[0u];
let _e1976 = tn[1u];
let _e1977 = (_e1975 < _e1976);
let _e1979 = e[0u];
let _e1981 = aS[0u];
let _e1985 = e[1u];
let _e1987 = aS[1u];
let _e1990 = ((_e1979 - (0.04f / _e1981)) > (_e1985 - (0.04f / _e1987)));
let _e1993 = local_12;
on = ((_e1993 - (_e1959 * _e1974)) * vec2<f32>(25f, 25f));
let _e1997 = local_13;
bt = abs((_e1997 - _e1959));
let _e2001 = bt[0u];
let _e2003 = bt[1u];
let _e2004 = max(_e2001, _e2003);
if _e1977 {
let _e2007 = on[1u];
phi_8436_ = _e2007;
} else {
let _e2009 = on[0u];
phi_8436_ = _e2009;
}
let _e2011 = phi_8436_;
let _e2013 = local_14;
param_126 = _e2011;
param_127 = _e1974;
let _e2017 = local_15;
param_128 = _e2017;
param_129 = (_e2013 * 1.25f);
param_130 = (_e711 * 16.666668f);
let _e2019 = local_16;
param_131 = _e2019;
let _e2020 = rlWl_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131));
if _e1977 {
let _e2022 = sh[0u];
phi_8441_ = (0.8f * _e2022);
} else {
let _e2025 = sh[1u];
phi_8441_ = _e2025;
}
let _e2027 = phi_8441_;
let _e2029 = e[0u];
let _e2030 = aS[0u];
let _e2033 = e[1u];
let _e2034 = aS[1u];
let _e2038 = max(max((_e2029 - (0.04f / _e2030)), (_e2033 - (0.04f / _e2034))), 0f);
let _e2039 = hS;
let _e2042 = local_17;
let _e2044 = ((_e2042 - (_e2039 * _e2038)) * vec2<f32>(25f, 25f));
in = _e2044;
let _e2047 = local_18;
let _e2048 = (_e2047 - (_e2039 * 0.25f));
if (_e2038 > 0f) {
if _e1990 {
let _e2051 = in[1u];
phi_8444_ = _e2051;
} else {
let _e2053 = in[0u];
phi_8444_ = _e2053;
}
let _e2055 = phi_8444_;
phi_8448_ = _e2055;
} else {
phi_8448_ = (length(_e2044) * 0.8f);
}
let _e2059 = phi_8448_;
let _e2061 = local_19;
param_132 = _e2059;
param_133 = _e2038;
let _e2064 = local_20;
param_134 = _e2064;
param_135 = (_e2061 * 1.1f);
let _e2065 = rlIns_f((&param_132), (&param_133), (&param_134), (&param_135));
if _e1990 {
let _e2067 = sh[0u];
phi_8452_ = (0.78f * _e2067);
} else {
let _e2070 = sh[1u];
phi_8452_ = _e2070;
}
let _e2072 = phi_8452_;
let _e2075 = local_21;
let _e2078 = dot(_e2048, _e2048);
param_136 = _e711;
param_137 = (_e2004 - 0.04f);
let _e2084 = rlIn_f((&param_136), (&param_137));
param_138 = (0.0022f - _e711);
param_139 = (0.0022f + _e711);
param_140 = abs((_e2004 + -0.038f));
let _e2091 = rlOff_f((&param_138), (&param_139), (&param_140));
let _e2094 = (mix((_e2020 * _e2027), ((_e2065 * _e2072) + (((vec3<f32>(1f, 0.74f, 0.38f) * _e2075) * 2f) * exp((_e2078 * -5000f)))), vec3(_e2084)) * (1f - (0.75f * _e2091)));
let _e2097 = given.uOwn[2i];
if (_e2097 > 0f) {
let _e2100 = local_22;
let _e2101 = (_e2100 * vec2<f32>(19.230768f, 19.230768f));
let _e2102 = hS;
let _e2104 = vec2<f32>(0f, length(_e2102));
let _e2109 = (_e2104 * 9f);
let _e2117 = dot(vec3<f32>(_e2101.x, _e2101.y, sqrt(clamp((1f - dot(_e2101, _e2101)), 0f, 1f))), normalize(vec3<f32>(_e2109.x, _e2109.y, 0.8f)));
let _e2120 = (_e2104 * 5f);
let _e2124 = local_23;
param_141 = ((_e2101 + _e2120) * 0.9f);
param_142 = asin(clamp(_e2117, -1f, 1f));
param_143 = (_e2124 * 1.2f);
let _e2128 = local_24;
param_144 = _e2128;
param_145 = (_e711 * 50f);
let _e2129 = rlGlobe_f((&param_141), (&param_142), (&param_143), (&param_144), (&param_145));
let _e2131 = local_25;
let _e2135 = local_26;
let _e2137 = (_e2101 - _e2120);
let _e2138 = dot(_e2137, _e2137);
param_146 = 0f;
param_147 = (0.03f + _e711);
param_148 = abs((_e2117 - 0.85f));
let _e2151 = rlOff_f((&param_146), (&param_147), (&param_148));
phi_8508_ = mix(_e2094, (mix(_e2129, ((((((_e2131 * 0.5f) + vec3<f32>(0.5f, 0.32f, 0.12f)) * _e2135) * exp((_e2138 * -5f))) * 1.8f) + vec3<f32>(0.004f, 0.004f, 0.004f)), vec3(smoothstep(0.83f, 0.87f, _e2117))) * (1f - (0.8f * _e2151))), vec3(smoothstep(0.25f, 0.75f, _e2097)));
} else {
phi_8509_ = _e2094;
if (_e2097 < 0f) {
let _e2159 = hS;
let _e2162 = local_27;
let _e2163 = (_e2162 - (_e2159 * 0.15f));
param_149 = _e2163;
param_150 = _e711;
let _e2164 = rlLily_f((&param_149), (&param_150));
w_1 = _e2164;
let _e2165 = length(_e2163);
let _e2173 = local_28;
let _e2176 = local_29;
let _e2178 = ((_e2165 * -12.5f) * (_e2165 * 12.5f));
let _e2184 = rlDay;
let _e2186 = local_30;
let _e2195 = w_1[1u];
let _e2198 = local_31;
phi_8509_ = mix(_e2094, (((((mix(_e2173, vec3<f32>(1f, 0.55f, 0.22f), vec3((0.6f * exp((_e2165 * -37.5f))))) * _e2176) * (0.14f + (1.5f * exp((_e2178 * 3.2f))))) + ((((_e2186 * 0.4f) + vec3<f32>(0.22f, 0.22f, 0.22f)) * _e2184) * (0.5f + (_e2165 * 7.5000005f)))) * _e2195) + (((vec3<f32>(1f, 0.66f, 0.3f) * _e2198) * 1.6f) * exp((_e2178 * 34f)))), vec3(smoothstep(0.25f, 0.75f, -(_e2097))));
}
let _e2210 = phi_8509_;
phi_8508_ = _e2210;
}
let _e2212 = phi_8508_;
let _e2213 = rlDay;
let _e2216 = local_32;
let _e2219 = local_33;
let _e2225 = local_34;
let _e2227 = local_35;
let _e2230 = local_36;
let _e2235 = local_37;
let _e2237 = local_38;
let _e2239 = local_39;
let _e2243 = local_40;
let _e2245 = local_41;
let _e2247 = local_42;
let _e2251 = local_43;
let _e2254 = local_44;
let _e2259 = local_45;
phi_8519_ = (_e2259 * ((1f - _e2251) * (1f - (0.95f * _e2254))));
phi_8518_ = mix(mix((_e1403 * (1f - (((0.45f * _e2213) * _e2216) * (1f - _e2219)))), ((((_e2225 * _e2227) * _e2230) * 0.16f) + vec3<f32>(0.003f, 0.003f, 0.003f)), vec3<f32>(_e2235, _e2237, _e2239)), _e2212, vec3<f32>(_e2243, _e2245, _e2247));
}
let _e2262 = phi_8519_;
let _e2264 = phi_8518_;
param_151 = _e971;
let _e2266 = rlCr_f((&param_151));
param_152 = ((_e2266 * exp(((-(_e965) * _e965) * 6f))) * 0.4f);
param_153 = (_e965 * 39f);
let _e2274 = rlH_f((&param_152), (&param_153));
let _e2276 = local_46;
return ((_e2264 + _e2262) + (_e2274 * (1f - _e2276)));
}
fn rlBall_f(q_3: ptr<function, vec2<f32>>) -> f32 {
let _e548 = (*q_3);
(*q_3) = ((_e548 - vec2<f32>(0f, 0.1f)) * vec2<f32>(8.695652f, 10f));
let _e551 = (*q_3);
return (length(_e551) - 1f);
}
fn rlOther_f(c_8: ptr<function, vec3<f32>>, q_4: ptr<function, vec2<f32>>, yaw: ptr<function, f32>, sp_1: ptr<function, f32>, paper_3: ptr<function, vec3<f32>>, lit_3: ptr<function, f32>, aa_3: ptr<function, f32>, show: ptr<function, f32>) {
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var n_1: vec2<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: vec3<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var t: vec2<f32>;
var l_5: vec2<f32>;
var param_166: f32;
var param_167: f32;
var phi_8056_: i32;
var phi_8057_: i32;
var local_52: i32;
let _e574 = given.uOwn[2i];
if (_e574 > 0f) {
let _e576 = (*q_4);
param_154 = _e576;
let _e577 = rlBall_f((&param_154));
let _e578 = (*aa_3);
param_155 = (_e578 * 10f);
param_156 = _e577;
let _e580 = rlIn_f((&param_155), (&param_156));
let _e581 = (*show);
let _e584 = (*q_4)[0u];
let _e587 = (*q_4)[1u];
let _e589 = (*sp_1);
let _e594 = (*c_8);
let _e595 = (*paper_3);
let _e596 = (*paper_3);
let _e599 = (*lit_3);
param_157 = 0.2f;
param_158 = (length(vec2<f32>((_e584 * 16.666668f), ((_e587 + 0.004f) / ((0.06f * _e589) + 0.012f)))) - 1f);
let _e604 = rlIn_f((&param_157), (&param_158));
let _e605 = (*show);
let _e607 = rlSnow;
(*c_8) = mix(_e594, ((((_e595 * _e596) * 0.16f) * _e599) + vec3<f32>(0.003f, 0.003f, 0.003f)), vec3(((_e604 * _e605) * (1f - _e607))));
let _e612 = (*q_4);
let _e614 = ((_e612 - vec2<f32>(0f, 0.1f)) * vec2<f32>(8.695652f, 10f));
n_1 = _e614;
let _e619 = (*sp_1);
let _e621 = (0.25f + (0.5f * _e619));
let _e623 = n_1[1u];
let _e624 = cos(_e621);
let _e627 = (sqrt(clamp((1f - dot(_e614, _e614)), 0f, 1f)) * sin(_e621));
let _e631 = (*aa_3);
param_159 = _e614;
param_160 = asin(clamp(((_e623 * _e624) - _e627), -1f, 1f));
let _e633 = (*lit_3);
param_161 = _e633;
let _e634 = (*paper_3);
param_162 = _e634;
param_163 = (_e631 * 10f);
let _e635 = rlGlobe_f((&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
let _e636 = (*paper_3);
let _e638 = (*lit_3);
let _e641 = n_1[1u];
param_164 = 0.1f;
param_165 = (0.89f - abs(((_e641 * _e624) + _e627)));
let _e646 = rlIn_f((&param_164), (&param_165));
let _e647 = n_1[1u];
let _e652 = (*c_8);
(*c_8) = mix(_e652, mix(_e635, (vec3<f32>(0.006f, 0.004f, 0.003f) + ((_e636 * 0.1f) * _e638)), vec3((_e646 * step(0f, _e647)))), vec3((_e580 * _e581)));
return;
}
phi_8056_ = 0i;
loop {
let _e656 = phi_8056_;
if (_e656 < 2i) {
let _e658 = (_e656 == 0i);
let _e659 = select(0.66f, 1f, _e658);
phi_8057_ = 0i;
loop {
let _e661 = phi_8057_;
if (_e661 < 9i) {
let _e673 = (_e661 + 1i);
let _e679 = (*yaw);
let _e683 = (((1.5707964f + ((((f32((_e661 - (i32(floor((f32(_e661) / f32(2i)))) * 2i))) * 2f) - 1f) * f32((_e673 / 2i))) * 0.698f)) + _e679) + (f32(_e656) * 0.35f));
let _e684 = sin(_e683);
let _e685 = cos(_e683);
let _e688 = (*sp_1);
let _e693 = (vec2<f32>((_e685 * 0.165f), (((_e684 * 0.165f) * _e688) + select(0.1f, 0.052f, _e658))) * _e659);
t = _e693;
let _e694 = (*q_4);
let _e695 = (_e694 - vec2<f32>(0f, 0.015f));
l_5 = _e695;
let _e696 = dot(_e693, _e693);
let _e698 = (dot(_e695, _e693) / _e696);
local_52 = _e673;
if ((_e698 < -0.05f) || (_e698 > 1.06f)) {
continue;
}
let _e703 = l_5[0u];
let _e705 = t[1u];
let _e708 = l_5[1u];
let _e710 = t[0u];
let _e714 = (((_e703 * _e705) - (_e708 * _e710)) / sqrt(_e696));
let _e724 = (((0.05f * _e659) * (1f - (0.3f * abs(_e685)))) * sin((3.1415927f * pow(clamp(_e698, 0f, 1f), 0.75f))));
let _e725 = abs(_e714);
let _e727 = (*aa_3);
param_166 = _e727;
param_167 = (_e725 - _e724);
let _e728 = rlIn_f((&param_166), (&param_167));
if (_e728 <= 0f) {
continue;
}
let _e732 = (*paper_3);
let _e739 = (*lit_3);
let _e748 = rlDay;
let _e749 = (*paper_3);
let _e769 = (*c_8);
let _e770 = (*show);
(*c_8) = mix(_e769, ((((mix(_e732, vec3<f32>(1f, 0.55f, 0.22f), vec3((0.55f * exp((_e698 * -2.5f))))) * _e739) * (0.14f + ((1.9f * select(0.5f, 1f, (_e684 > 0f))) * exp(((-(_e698) * _e698) * 2.2f))))) + ((((_e749 * 0.4f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e748) * (0.6f + (0.5f * _e698)))) * ((0.82f + (0.18f * cos(((_e714 * 260f) / _e659)))) * (1f - (0.55f * smoothstep(0.6f, 1f, (_e725 / max(_e724, 0.001f))))))), vec3((_e728 * _e770)));
continue;
} else {
break;
}
continuing {
let _e791 = local_52;
phi_8057_ = _e791;
}
}
if _e658 {
let _e774 = (*q_4);
let _e775 = (_e774 - vec2<f32>(0f, 0.055f));
let _e776 = (*lit_3);
let _e778 = dot(_e775, _e775);
let _e783 = (*show);
let _e785 = (*c_8);
(*c_8) = (_e785 + (((vec3<f32>(1f, 0.62f, 0.28f) * _e776) * exp((_e778 * -900f))) * _e783));
}
continue;
} else {
break;
}
continuing {
phi_8056_ = (_e656 + 1i);
}
}
return;
}
fn rlE_f(x_2: ptr<function, f32>, N: ptr<function, vec2<f32>>, R_1: ptr<function, vec2<f32>>) -> f32 {
var phi_8051_: f32;
let _e550 = (*x_2);
let _e552 = (*N)[0u];
if (_e550 < -(_e552)) {
let _e556 = (*R_1)[1u];
let _e559 = (*N)[1u];
let _e561 = (*x_2);
let _e563 = (*R_1)[0u];
let _e565 = (*R_1)[0u];
let _e566 = (*N)[0u];
phi_8051_ = mix(-(_e556), -(_e559), ((_e561 + _e563) / (_e565 - _e566)));
} else {
let _e571 = (*N)[1u];
let _e574 = (*R_1)[1u];
let _e575 = (*x_2);
let _e576 = (*N)[0u];
let _e579 = (*R_1)[0u];
let _e580 = (*N)[0u];
phi_8051_ = mix(-(_e571), _e574, ((_e575 + _e576) / (_e579 + _e580)));
}
let _e585 = phi_8051_;
return _e585;
}
fn rlR_f(yaw_1: ptr<function, f32>, sp_2: ptr<function, f32>) -> vec2<f32> {
let _e549 = (*yaw_1);
let _e551 = (*yaw_1);
let _e553 = (*sp_2);
return (vec2<f32>(cos(_e549), (sin(_e551) * _e553)) * 0.105f);
}
fn rlNr_f(yaw_2: ptr<function, f32>, sp_3: ptr<function, f32>) -> vec2<f32> {
let _e549 = (*yaw_2);
let _e551 = (*yaw_2);
let _e554 = (*sp_3);
return (vec2<f32>(sin(_e549), (-(cos(_e551)) * _e554)) * 0.105f);
}
fn rlBox_f(c_9: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>, yaw_3: ptr<function, f32>, sp_4: ptr<function, f32>, paper_4: ptr<function, vec3<f32>>, lit_4: ptr<function, f32>, aa_4: ptr<function, f32>, seed_1: ptr<function, f32>, show_1: ptr<function, f32>) {
var N_1: vec2<f32>;
var param_168: f32;
var param_169: f32;
var R_2: vec2<f32>;
var param_170: f32;
var param_171: f32;
var b_3: vec2<f32>;
var param_172: f32;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: f32;
var phi_8052_: f32;
var phi_8053_: f32;
let _e596 = (*q_5)[0u];
let _e597 = (*yaw_3);
param_168 = _e597;
let _e598 = (*sp_4);
param_169 = _e598;
let _e599 = rlNr_f((&param_168), (&param_169));
N_1 = _e599;
let _e600 = (*yaw_3);
param_170 = _e600;
let _e601 = (*sp_4);
param_171 = _e601;
let _e602 = rlR_f((&param_170), (&param_171));
R_2 = _e602;
let _e604 = (*q_5)[1u];
b_3 = (vec2<f32>(_e596, (_e604 + 0.012f)) * vec2<f32>(0.8196721f, 0.8196721f));
let _e609 = b_3[0u];
param_172 = -(_e609);
param_173 = _e599;
param_174 = _e602;
let _e611 = rlE_f((&param_172), (&param_173), (&param_174));
let _e612 = -(_e611);
let _e613 = b_3[0u];
param_175 = _e613;
param_176 = _e599;
param_177 = _e602;
let _e614 = rlE_f((&param_175), (&param_176), (&param_177));
let _e615 = b_3[0u];
let _e618 = R_2[0u];
let _e620 = (*aa_4);
param_178 = _e620;
param_179 = (abs(_e615) - _e618);
let _e621 = rlIn_f((&param_178), (&param_179));
let _e622 = (*aa_4);
let _e624 = (*aa_4);
let _e626 = b_3[1u];
let _e631 = b_3[1u];
let _e633 = (*aa_4);
param_180 = _e633;
param_181 = (_e631 - _e614);
let _e634 = rlIn_f((&param_180), (&param_181));
let _e636 = (*c_9);
let _e637 = (*paper_4);
let _e638 = (*paper_4);
let _e641 = (*lit_4);
let _e643 = (*aa_4);
let _e645 = (*aa_4);
let _e646 = b_3[1u];
let _e651 = (*show_1);
(*c_9) = mix(_e636, (vec3<f32>(0.004f, 0.004f, 0.004f) + ((((_e637 * _e638) * 0.2f) * _e641) * smoothstep(-(_e643), _e645, (_e646 - _e612)))), vec3((((_e621 * smoothstep(-(_e622), _e624, ((_e626 - _e612) + 0.02f))) * _e634) * _e651)));
let _e656 = N_1[0u];
let _e657 = (_e596 < _e656);
if _e657 {
let _e658 = R_2[0u];
let _e660 = N_1[0u];
let _e661 = R_2[0u];
phi_8052_ = ((_e596 + _e658) / (_e660 + _e661));
} else {
let _e664 = N_1[0u];
let _e666 = R_2[0u];
let _e667 = N_1[0u];
phi_8052_ = ((_e596 - _e664) / (_e666 - _e667));
}
let _e671 = phi_8052_;
param_182 = -(_e596);
param_183 = _e599;
param_184 = _e602;
let _e673 = rlE_f((&param_182), (&param_183), (&param_184));
let _e674 = -(_e673);
param_185 = _e596;
param_186 = _e599;
param_187 = _e602;
let _e675 = rlE_f((&param_185), (&param_186), (&param_187));
let _e676 = (*q_5)[1u];
let _e677 = (_e676 - _e674);
let _e678 = (_e677 - 0.185f);
let _e680 = R_2[0u];
let _e682 = (*aa_4);
param_188 = _e682;
param_189 = (abs(_e596) - _e680);
let _e683 = rlIn_f((&param_188), (&param_189));
let _e684 = (*aa_4);
let _e686 = (*aa_4);
let _e687 = (*q_5)[1u];
let _e691 = (*aa_4);
param_190 = _e691;
param_191 = _e678;
let _e692 = rlIn_f((&param_190), (&param_191));
let _e693 = ((_e683 * smoothstep(-(_e684), _e686, (_e687 - _e674))) * _e692);
let _e694 = (*aa_4);
let _e696 = (*aa_4);
let _e699 = (*q_5)[1u];
let _e702 = (*aa_4);
param_192 = _e702;
param_193 = ((_e699 - _e675) - 0.185f);
let _e703 = rlIn_f((&param_192), (&param_193));
let _e704 = ((_e683 * smoothstep(-(_e694), _e696, _e678)) * _e703);
if (_e693 > 0f) {
let _e706 = (*c_9);
let _e709 = (*q_5)[1u];
let _e712 = (*aa_4);
param_194 = ((_e671 * 2f) - 1f);
param_195 = ((_e709 - _e674) * 5.4054055f);
let _e714 = (*paper_4);
param_196 = _e714;
let _e715 = (*lit_4);
param_197 = _e715;
param_198 = (_e712 * 5.4054055f);
let _e716 = (*seed_1);
param_199 = _e716;
let _e717 = rlWl_f((&param_194), (&param_195), (&param_196), (&param_197), (&param_198), (&param_199));
let _e720 = (*show_1);
(*c_9) = mix(_e706, (_e717 * select(1f, 0.75f, _e657)), vec3((_e693 * _e720)));
}
if (_e704 > 0f) {
let _e725 = N_1[0u];
let _e727 = (_e596 < -(_e725));
if _e727 {
let _e728 = R_2[0u];
let _e730 = R_2[0u];
let _e731 = N_1[0u];
phi_8053_ = ((_e596 + _e728) / (_e730 - _e731));
} else {
let _e734 = N_1[0u];
let _e736 = R_2[0u];
let _e737 = N_1[0u];
phi_8053_ = ((_e596 + _e734) / (_e736 + _e737));
}
let _e741 = phi_8053_;
let _e743 = (*q_5)[1u];
let _e744 = ((_e675 + 0.185f) - _e743);
let _e748 = (*c_9);
param_200 = ((_e741 * 2f) - 1f);
param_201 = (1f - (_e744 * 9.18919f));
let _e751 = (*paper_4);
param_202 = _e751;
let _e752 = (*lit_4);
param_203 = _e752;
let _e753 = rlIns_f((&param_200), (&param_201), (&param_202), (&param_203));
let _e756 = (*aa_4);
let _e764 = (*show_1);
(*c_9) = mix(_e748, ((_e753 * select(0.8f, 1f, _e727)) * (0.2f + (0.8f * smoothstep(0f, (0.008f + _e756), min(_e744, (_e677 + -0.182f)))))), vec3((_e704 * _e764)));
}
return;
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e548 = (*n_2);
return fract((sin((_e548 * 127.1f)) * 43758.547f));
}
fn rlMid_f(d: ptr<function, f32>) -> f32 {
let _e548 = (*d);
let _e549 = sqrt(_e548);
let _e550 = rlWd;
let _e559 = given.uOwn[6i];
return ((_e550 * (-0.27f + ((0.66f * _e549) * sin((_e549 * 4.3f))))) * (1f - max(_e559, 0f)));
}
fn rlAir_f(at: ptr<function, vec2<f32>>, blur: ptr<function, f32>) -> vec4<f32> {
var g_1: vec2<f32>;
var param_204: f32;
var id_1: vec2<f32>;
var param_205: vec2<f32>;
var h_3: vec2<f32>;
var l_6: vec2<f32>;
var o_1: vec2<f32>;
var pc_1: vec4<f32>;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: i32;
var param_209: i32;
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
var phi_8024_: f32;
var phi_8023_: vec3<f32>;
var phi_8022_: i32;
var phi_8027_: f32;
var phi_8026_: vec3<f32>;
var local_53: f32;
var local_54: vec3<f32>;
var local_55: vec3<f32>;
var local_56: vec3<f32>;
phi_8024_ = 1f;
phi_8023_ = vec3<f32>(0f, 0f, 0f);
phi_8022_ = 0i;
loop {
let _e572 = phi_8024_;
let _e574 = phi_8023_;
let _e576 = phi_8022_;
local_53 = _e572;
local_54 = _e574;
local_55 = _e574;
local_56 = _e574;
if (_e576 < 6i) {
let _e578 = f32(_e576);
let _e582 = rlSz;
let _e583 = ((0.05f * exp2((_e578 * 0.56f))) * _e582);
let _e584 = (*at);
let _e589 = given.uTime;
let _e596 = given.uTravel;
g_1 = ((_e584 / vec2(_e583)) + vec2<f32>(((_e578 * 3.7f) + (0.15f * sin(((_e589 * 0.07f) + _e578)))), (((-(((_e596 * 0.011f) + (_e589 * 0.004f))) * (1f + (0.35f * _e578))) / _e583) + (_e578 * 11.3f))));
let _e610 = g_1[0u];
let _e611 = floor(_e610);
param_204 = (_e611 + (_e578 * 31f));
let _e614 = hash11_f((&param_204));
let _e617 = g_1[1u];
g_1[1u] = (_e617 + (_e614 * 7f));
let _e619 = g_1[1u];
let _e621 = vec2<f32>(_e611, floor(_e619));
id_1 = _e621;
let _e623 = id_1[1u];
param_205 = ((vec2<f32>(_e611, (_e623 - (floor((_e623 / 289f)) * 289f))) + vec2<f32>(13f, 13f)) + vec2((_e578 * 41f)));
let _e633 = hash21_f((&param_205));
let _e638 = vec2<f32>(fract((_e633 * 91.7f)), fract((_e633 * 47.1f)));
h_3 = _e638;
let _e639 = g_1;
let _e644 = (((_e639 - _e621) - vec2<f32>(0.5f, 0.5f)) - ((_e638 - vec2<f32>(0.5f, 0.5f)) * 0.46f));
l_6 = _e644;
let _e645 = (*at);
o_1 = (_e645 - (_e644 * _e583));
let _e649 = o_1[0u];
let _e653 = o_1[1u];
param_206 = vec2<f32>(((_e649 * 0.56179774f) + 0.5f), clamp((0.9f - (_e653 * 1.4f)), 0f, 1f));
let _e658 = piece_f((&param_206));
pc_1 = _e658;
let _e662 = pc_1[3u];
let _e668 = o_1[1u];
let _e670 = (max((1f - smoothstep(0.3f, 0.36f, _e633)), (0.6f * smoothstep(0.1f, 0.5f, _e662))) * smoothstep(0f, (0.1f + (0.03f * _e578)), _e668));
if (_e670 < 0.01f) {
phi_8027_ = _e572;
phi_8026_ = _e574;
continue;
}
param_207 = (0.14f * sin(((_e589 * 0.4f) + (_e633 * 50f))));
let _e677 = rot_f((&param_207));
let _e678 = l_6;
l_6 = (_e677 * _e678);
let _e683 = i32((fract((_e633 * 313.7f)) * 4.99f));
param_208 = _e683;
let _e684 = rlPap_f((&param_208));
param_209 = _e683;
let _e687 = h_3[0u];
param_210 = _e687;
let _e688 = pc_1[3u];
param_211 = _e688;
param_212 = (_e578 * 0.17f);
let _e689 = rlB_f((&param_209), (&param_210), (&param_211), (&param_212));
let _e691 = given.uKeys;
let _e694 = (_e689 * (1f + (0.5f * _e691)));
let _e697 = given.uRes[1u];
let _e699 = (*blur);
let _e702 = (((1.3f / _e697) + (_e699 * 0.02f)) / _e583);
let _e704 = l_6[1u];
let _e705 = (_e704 + 0.17f);
let _e706 = (_e705 * 2.9411764f);
let _e715 = ((_e705 * 5.882353f) - 1f);
let _e723 = given.uOwn[2i];
let _e725 = mix((mix(0.1f, 0.155f, smoothstep(0f, 0.7f, _e706)) * sqrt(clamp(((1.06f - _e706) * 3f), 0f, 1f))), (0.17f * sqrt(clamp((1f - (_e715 * _e715)), 0f, 1f))), max(_e723, 0f));
let _e727 = l_6[0u];
param_213 = _e702;
param_214 = (abs(_e727) - _e725);
let _e730 = rlIn_f((&param_213), (&param_214));
let _e731 = l_6[1u];
param_215 = _e702;
param_216 = (abs(_e731) - 0.175f);
let _e734 = rlIn_f((&param_215), (&param_216));
let _e736 = l_6;
let _e737 = (_e736 + vec2<f32>(0f, 0.11f));
let _e738 = dot(_e737, _e737);
let _e741 = exp((_e738 * -22f));
let _e751 = l_6[0u];
let _e759 = rlDay;
param_217 = 0.03f;
param_218 = (0.05f + (_e702 * 3f));
param_219 = _e706;
let _e766 = rlOff_f((&param_217), (&param_218), (&param_219));
let _e777 = l_6;
let _e778 = dot(_e777, _e777);
let _e783 = l_6[0u];
let _e785 = l_6[1u];
let _e791 = rlDay;
let _e796 = ((_e730 * _e734) * _e670);
phi_8027_ = (_e572 * (1f - _e796));
phi_8026_ = mix((_e574 + ((((((_e684 * _e694) * _e670) * 0.13f) * exp((_e778 * -34f))) * (1f - smoothstep(0.3f, 0.5f, max(abs(_e783), abs(_e785))))) * (1f - (0.7f * _e791)))), (((((mix(((_e684 * _e684) * 0.7f), mix(_e684, vec3<f32>(1f, 0.6f, 0.25f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e741)) * _e694) * (0.25f + (1.5f * _e741))) * (1f - (0.45f * smoothstep(0.35f, 1f, (abs(_e751) / max(_e725, 0.01f)))))) + (((_e684 * 0.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e759)) * (1f - ((0.5f * _e766) * (1f - clamp((_e702 * 6f), 0f, 1f))))), vec3(_e796));
continue;
} else {
break;
}
continuing {
let _e802 = phi_8027_;
let _e804 = phi_8026_;
phi_8024_ = _e802;
phi_8023_ = _e804;
phi_8022_ = (_e576 + 1i);
}
}
let _e807 = local_53;
let _e810 = local_54;
let _e813 = local_55;
let _e816 = local_56;
return vec4<f32>(_e810.x, _e813.y, _e816.z, (1f - _e807));
}
fn rlSky_f(x_3: ptr<function, f32>, e_1: ptr<function, f32>, soft: ptr<function, f32>) -> vec3<f32> {
var param_220: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec3<f32>;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var top: vec3<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: vec3<f32>;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var phi_8028_: vec3<f32>;
var phi_8029_: vec3<f32>;
var phi_8030_: vec3<f32>;
var phi_8040_: vec3<f32>;
var phi_8049_: f32;
var phi_8032_: vec3<f32>;
var phi_8031_: i32;
var phi_8035_: vec3<f32>;
var phi_8041_: vec3<f32>;
var local_57: vec3<f32>;
var local_58: vec3<f32>;
let _e572 = (*x_3);
let _e573 = rlWd;
let _e574 = (_e572 / _e573);
let _e579 = exp((((-0.3f - _e574) * (_e574 + 0.3f)) * 3f));
let _e580 = (*e_1);
let _e585 = (*e_1);
let _e590 = (mix(vec3<f32>(0.026f, 0.082f, 0.122f), vec3<f32>(0.004f, 0.011f, 0.038f), vec3(smoothstep(0f, 0.25f, _e580))) + ((vec3<f32>(0.3f, 0.12f, 0.045f) * _e579) * exp((_e585 * -19f))));
let _e593 = given.uOwn[7i];
let _e595 = (*e_1);
phi_8028_ = _e590;
if ((_e593 < 0f) && (_e595 > 0.02f)) {
let _e598 = (*x_3);
let _e599 = (*e_1);
let _e601 = (vec2<f32>(_e598, _e599) * 46f);
let _e602 = floor(_e601);
param_220 = (_e602 + vec2<f32>(200f, 200f));
let _e604 = hash21_f((&param_220));
let _e613 = (_e601 - ((_e602 + vec2<f32>(0.3f, 0.3f)) + (vec2<f32>(fract((_e604 * 37f)), fract((_e604 * 83f))) * 0.4f)));
let _e618 = dot(_e613, _e613);
let _e624 = given.uTime;
let _e632 = (*e_1);
let _e635 = rlDay;
param_221 = 0.008f;
param_222 = 0.02f;
let _e638 = (*soft);
param_223 = _e638;
let _e639 = rlOff_f((&param_221), (&param_222), (&param_223));
phi_8028_ = (_e590 + (((((((vec3<f32>(0.7f, 0.8f, 1f) * -(_e593)) * smoothstep(0.72f, 1f, _e604)) * exp((_e618 * -160f))) * (0.5f + (0.3f * sin(((_e624 * 0.6f) + (_e604 * 90f)))))) * smoothstep(0.02f, 0.12f, _e632)) * (1f - _e635)) * _e639));
}
let _e643 = phi_8028_;
let _e644 = rlDay;
phi_8029_ = _e643;
if (_e644 > 0f) {
let _e648 = given.uKind[1i];
param_224 = _e648;
param_225 = 1.2f;
let _e649 = rlLin_f((&param_224), (&param_225));
let _e653 = given.uKind[0i];
param_226 = _e653;
param_227 = 0.9f;
let _e654 = rlLin_f((&param_226), (&param_227));
let _e656 = (*e_1);
let _e661 = (*e_1);
let _e667 = rlDay;
phi_8029_ = mix(_e643, (mix(mix(vec3<f32>(1.25f, 1.2f, 1.12f), _e649, vec3<f32>(0.3f, 0.3f, 0.3f)), mix(vec3<f32>(0.9f, 0.9f, 0.9f), _e654, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(smoothstep(0f, 0.5f, _e656))) + ((vec3<f32>(0.25f, 0.17f, 0.08f) * _e579) * exp((_e661 * -5f)))), vec3(_e667));
}
let _e671 = phi_8029_;
let _e672 = rlMoon;
phi_8030_ = _e671;
if (_e672 > 0f) {
let _e674 = (*x_3);
let _e675 = rlWd;
let _e678 = (*e_1);
let _e680 = vec2<f32>((_e674 - (0.36f * _e675)), (_e678 - 0.155f));
let _e681 = length(_e680);
let _e682 = (*e_1);
let _e686 = rlMoon;
let _e690 = rlMoon;
let _e695 = rlMoon;
let _e698 = (*soft);
param_228 = (0.0015f + (_e698 * 0.6f));
param_229 = (_e681 - 0.062f);
let _e702 = rlIn_f((&param_228), (&param_229));
param_230 = ((_e680 * 38f) + vec2<f32>(5f, 5f));
let _e706 = noise_f((&param_230));
phi_8030_ = (mix(_e671, mix(vec3<f32>(0.07f, 0.13f, 0.18f), vec3<f32>(0.012f, 0.03f, 0.07f), vec3(smoothstep(0f, 0.5f, _e682))), vec3((_e686 * 0.85f))) + (((vec3<f32>(0.16f, 0.2f, 0.24f) * exp((_e681 * -7f))) + (((vec3<f32>(1.5f, 1.4f, 1.15f) * smoothstep(0.4f, 0.8f, _e695)) * _e702) * (0.75f + (0.3f * _e706)))) * _e690));
}
let _e714 = phi_8030_;
let _e715 = (*x_3);
let _e718 = given.uTime;
let _e721 = (*e_1);
param_231 = vec2<f32>(((_e715 * 1.4f) + (_e718 * 0.004f)), (_e721 * 20f));
let _e724 = noise_f((&param_231));
let _e727 = (*e_1);
let _e730 = rlDay;
let _e735 = (_e714 * (1f - (((0.5f * smoothstep(0.45f, 0.8f, _e724)) * smoothstep(0.05f, 0.16f, _e727)) * (1f - (0.8f * _e730)))));
let _e736 = (*e_1);
if (_e736 > (0.2f + (0.5f * max(_e593, 0f)))) {
return _e735;
}
let _e742 = (vec3<f32>(0.017f, 0.043f, 0.063f) + (vec3<f32>(0.07f, 0.026f, 0.01f) * _e579));
let _e745 = given.uOwn[0i];
phi_8040_ = _e742;
if (_e745 != 0f) {
let _e747 = rlMoon;
let _e750 = rlDay;
phi_8040_ = mix((_e742 + (vec3<f32>(0.03f, 0.05f, 0.06f) * _e747)), vec3<f32>(1.1f, 1.08f, 1.04f), vec3(_e750));
}
let _e754 = phi_8040_;
let _e755 = (*x_3);
param_232 = vec2<f32>((_e755 * 24f), 1f);
let _e758 = noise_f((&param_232));
let _e760 = (*x_3);
param_233 = vec2<f32>((_e760 * 83f), 5f);
let _e763 = noise_f((&param_233));
let _e765 = ((0.0075f * _e758) + (0.004f * _e763));
let _e766 = (*x_3);
let _e767 = rlWd;
let _e768 = (_e766 / _e767);
param_234 = -0.95f;
param_235 = -0.38f;
param_236 = _e768;
let _e791 = rlOff_f((&param_234), (&param_235), (&param_236));
let _e793 = (_e768 * 13f);
top = vec3<f32>(((0.04f + (0.014f * sin(((_e768 * 5.3f) + 0.4f)))) + (0.008f * sin((_e768 * 11f)))), (0.012f + ((0.1f * smoothstep(-0.2f, 0.62f, _e768)) * ((1f + (0.22f * sin(((_e768 * 7f) + 1f)))) + (0.1f * sin((_e768 * 17f)))))), (0.008f + ((0.075f * _e791) * (1f + (0.2f * sin(_e793))))));
phi_8049_ = _e765;
if (_e593 > 0f) {
let _e802 = abs((_e768 + 0.16f));
let _e821 = top;
top = (_e821 + (vec3<f32>((0.1f + (0.05f * sin((_e768 * 3f)))), (0.5f * smoothstep(0.2f, 0.75f, (_e802 + (0.06f * sin((_e768 * 9f)))))), (0.75f * smoothstep(0.42f, 0.95f, (_e802 + (0.05f * sin((_e793 + 2f))))))) * _e593));
phi_8049_ = (_e765 * (1f + (3f * _e593)));
}
let _e827 = phi_8049_;
let _e831 = top;
top = (_e831 * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(1f, 1.1f, 1.1f) * min(_e593, 0f))));
phi_8032_ = _e735;
phi_8031_ = 0i;
loop {
let _e834 = phi_8032_;
let _e836 = phi_8031_;
local_57 = _e834;
if (_e836 < 3i) {
let _e838 = f32(_e836);
if (_e836 == 0i) {
phi_8035_ = vec3<f32>(0.013f, 0.028f, 0.044f);
} else {
phi_8035_ = select(vec3<f32>(0.002f, 0.005f, 0.01f), vec3<f32>(0.004f, 0.0105f, 0.019f), vec3((_e836 == 1i)));
}
let _e844 = phi_8035_;
let _e845 = rlDay;
phi_8041_ = _e844;
if (_e845 > 0f) {
let _e849 = given.uKind[0i];
param_237 = _e849;
param_238 = 0.4f;
let _e850 = rlLin_f((&param_237), (&param_238));
let _e858 = rlDay;
phi_8041_ = mix(_e844, (mix(vec3<f32>(0.75f, 0.75f, 0.75f), _e850, vec3((0.45f + (0.2f * _e838)))) * (1f - (0.27f * _e838))), vec3(_e858));
}
let _e862 = phi_8041_;
let _e865 = (*e_1);
let _e869 = (*e_1);
let _e871 = top[_e836];
let _e877 = (*soft);
param_239 = _e877;
param_240 = ((_e869 - _e871) - (_e827 * (0.4f + (0.6f * _e838))));
let _e878 = rlIn_f((&param_239), (&param_240));
local_58 = mix(_e834, mix(_e754, _e862, vec3(smoothstep(-0.03f, (0.085f - (0.025f * _e838)), _e865))), vec3(_e878));
continue;
} else {
break;
}
continuing {
let _e891 = local_58;
phi_8032_ = _e891;
phi_8031_ = (_e836 + 1i);
}
}
let _e883 = local_57;
return _e883;
}
fn rlRiver_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_241: f32;
var param_242: f32;
var param_243: f32;
var a_3: vec4<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var at_1: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var a_4: vec4<f32>;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var a_5: vec2<f32>;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: vec3<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var h_4: vec2<f32>;
var g_2: vec2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var foot: vec2<f32>;
var pc_2: vec4<f32>;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: i32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: i32;
var q_6: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var R_3: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: vec3<f32>;
var param_311: vec2<f32>;
var param_312: f32;
var param_313: f32;
var param_314: vec3<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: vec3<f32>;
var param_320: vec2<f32>;
var param_321: f32;
var param_322: f32;
var param_323: vec3<f32>;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var phi_8274_: vec3<f32>;
var phi_8064_: f32;
var phi_8062_: i32;
var phi_8063_: f32;
var phi_8070_: vec3<f32>;
var phi_8075_: vec3<f32>;
var phi_8078_: f32;
var phi_8077_: vec3<f32>;
var phi_8095_: vec3<f32>;
var phi_8092_: f32;
var phi_8094_: vec3<f32>;
var phi_8085_: vec3<f32>;
var phi_8080_: i32;
var phi_8233_: f32;
var phi_8217_: f32;
var phi_8201_: f32;
var phi_8185_: vec3<f32>;
var phi_8169_: f32;
var phi_8153_: f32;
var phi_8137_: vec2<f32>;
var phi_8120_: f32;
var phi_8082_: f32;
var phi_8097_: vec3<f32>;
var phi_8099_: vec3<f32>;
var phi_8102_: vec3<f32>;
var phi_8101_: vec3<f32>;
var phi_4196_: bool;
var phi_8330_: vec3<f32>;
var phi_4243_: bool;
var phi_8103_: f32;
var phi_8104_: f32;
var phi_8245_: f32;
var phi_8229_: f32;
var phi_8213_: f32;
var phi_8197_: vec3<f32>;
var phi_8181_: f32;
var phi_8165_: f32;
var phi_8149_: vec2<f32>;
var phi_8132_: f32;
var phi_8242_: f32;
var phi_8226_: f32;
var phi_8210_: f32;
var phi_8194_: vec3<f32>;
var phi_8178_: f32;
var phi_8162_: f32;
var phi_8146_: vec2<f32>;
var phi_8129_: f32;
var phi_8327_: vec3<f32>;
var phi_8236_: f32;
var phi_8220_: f32;
var phi_8204_: f32;
var phi_8188_: vec3<f32>;
var phi_8172_: f32;
var phi_8156_: f32;
var phi_8140_: vec2<f32>;
var phi_8123_: f32;
var phi_8326_: vec3<f32>;
var phi_8289_: vec3<f32>;
var phi_8234_: f32;
var phi_8218_: f32;
var phi_8202_: f32;
var phi_8186_: vec3<f32>;
var phi_8170_: f32;
var phi_8154_: f32;
var phi_8138_: vec2<f32>;
var phi_8121_: f32;
var local_59: f32;
var local_60: f32;
var local_61: vec3<f32>;
var local_62: vec2<f32>;
var local_63: f32;
var local_64: f32;
var local_65: vec3<f32>;
var local_66: f32;
var local_67: f32;
var local_68: f32;
var phi_8249_: vec3<f32>;
var local_69: f32;
var local_70: vec2<f32>;
var local_71: f32;
var local_72: f32;
var local_73: vec3<f32>;
var local_74: f32;
var local_75: f32;
var phi_8265_: vec3<f32>;
var phi_8264_: vec3<f32>;
var phi_8266_: vec3<f32>;
var phi_8256_: i32;
var phi_8335_: vec3<f32>;
var phi_8263_: vec3<f32>;
var local_76: vec3<f32>;
var local_77: f32;
var local_78: f32;
var local_79: vec3<f32>;
var local_80: vec3<f32>;
var local_81: vec3<f32>;
let _e649 = rlHor;
let _e651 = (*p_5)[1u];
let _e652 = (_e649 - _e651);
let _e655 = given.uRes[1u];
let _e656 = (1f / _e655);
if (_e652 <= 0f) {
let _e658 = -(_e652);
let _e661 = (*p_5)[0u];
param_241 = _e661;
param_242 = _e658;
param_243 = (1.2f / _e655);
let _e662 = rlSky_f((&param_241), (&param_242), (&param_243));
let _e665 = given.uOwn[6i];
phi_8274_ = _e662;
if (_e665 < 0f) {
let _e667 = (*p_5)[0u];
param_244 = vec2<f32>(_e667, _e658);
param_245 = 0f;
let _e669 = rlAir_f((&param_244), (&param_245));
a_3 = _e669;
let _e671 = a_3[3u];
phi_8274_ = ((_e662 * (1f - (_e671 * -(_e665)))) - (_e669.xyz * _e665));
}
let _e680 = phi_8274_;
return _e680;
}
let _e681 = max(_e652, 0.0015f);
let _e683 = given.uTravel;
let _e684 = (_e683 * 0.03f);
let _e686 = -(log(_e681));
let _e687 = (_e686 - _e684);
let _e689 = (*p_5)[0u];
param_246 = _e681;
let _e690 = rlMid_f((&param_246));
let _e692 = ((_e689 - _e690) / _e681);
let _e694 = given.uLow;
let _e699 = given.uOwn[4i];
let _e700 = max(_e699, 0f);
let _e702 = rlStill;
let _e706 = ((0.55f + (1.1f * _e694)) * ((1f + _e700) * (1f - (0.85f * _e702))));
let _e709 = given.uTime;
let _e710 = (_e709 * 0.05f);
param_247 = vec2<f32>(((_e692 * 0.9f) + _e710), ((_e687 * 9f) - (_e709 * 0.06f)));
let _e716 = rlN_f((&param_247));
let _e717 = (_e716 - 0.5f);
param_248 = vec2<f32>(((_e692 * 2.6f) - (_e709 * 0.11f)), (((_e687 * 25f) - (_e709 * 0.1f)) + (_e717 * 3f)));
let _e727 = rlN_f((&param_248));
let _e728 = (_e727 - 0.5f);
param_249 = vec2<f32>((((_e692 * 3.6f) + (_e709 * 0.16f)) + 7f), (((_e687 * 58f) - (_e709 * 0.17f)) + (_e717 * 5f)));
let _e739 = rlN_f((&param_249));
let _e740 = (_e739 - 0.5f);
let _e750 = rlStill;
phi_8063_ = 0f;
if (_e699 > 0f) {
phi_8064_ = 0f;
phi_8062_ = 0i;
loop {
let _e756 = phi_8064_;
let _e758 = phi_8062_;
local_78 = _e756;
if (_e758 < 2i) {
let _e760 = f32(_e758);
let _e761 = (*p_5)[0u];
let _e771 = (vec2<f32>(((_e761 / _e681) * (3.2f + _e760)), (_e686 * (6.5f + (2f * _e760)))) + vec2((_e760 * 7.3f)));
let _e772 = floor(_e771);
param_250 = (_e772 + vec2<f32>(60f, 60f));
let _e774 = hash21_f((&param_250));
let _e780 = fract(((_e709 * (0.45f + (0.2f * _e774))) + (_e774 * 7f)));
let _e793 = (length((_e771 - ((_e772 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(fract((_e774 * 53f)), fract((_e774 * 91f))) - vec2<f32>(0.5f, 0.5f)) * 0.3f)))) - (0.33f * _e780));
local_77 = (_e756 + ((exp(((_e793 * -20f) * (_e793 * 20f))) * (1f - _e780)) * smoothstep(0.02f, 0.07f, _e681)));
continue;
} else {
break;
}
continuing {
let _e1784 = local_77;
phi_8064_ = _e1784;
phi_8062_ = (_e758 + 1i);
}
}
let _e1788 = local_78;
phi_8063_ = _e1788;
}
let _e805 = phi_8063_;
let _e806 = (_e805 * _e700);
let _e808 = (((((_e717 * 0.5f) + ((_e728 * 0.7f) * smoothstep(0.004f, 0.04f, _e681))) + ((_e740 * 0.75f) * smoothstep(0.03f, 0.14f, _e681))) * (1f - (0.92f * _e750))) + (_e806 * 0.5f));
let _e812 = rlWd;
at_1 = vec2<f32>(((0.16f + (0.14f * sin(_e710))) * _e812), (0.35f + (0.05f * cos((_e709 * 0.043f)))));
let _e819 = (*p_5)[0u];
let _e822 = at_1[0u];
let _e824 = at_1[1u];
let _e828 = at_1[1u];
let _e832 = at_1[1u];
let _e834 = length((vec2<f32>(((_e819 / _e681) - (_e822 / _e824)), ((1f / _e681) - (1f / _e828))) * _e832));
let _e836 = given.uHits;
let _e837 = (1f - _e836);
let _e839 = (_e834 - (_e837 * 0.5f));
let _e840 = (_e839 * 44f);
param_251 = _e840;
let _e841 = rlCr_f((&param_251));
let _e842 = (_e839 * -44f);
let _e847 = ((_e842 * exp(((_e842 * _e840) * 0.7f))) * _e836);
let _e857 = (*p_5)[0u];
param_252 = (_e857 + (_e728 * 0.02f));
param_253 = (abs((((_e681 * 0.95f) + (((_e808 * (0.03f + (0.12f * _e681))) * _e706) * 1.4f)) + (_e847 * 0.02f))) + 0.004f);
param_254 = (0.006f + (0.025f * _e681));
let _e864 = rlSky_f((&param_252), (&param_253), (&param_254));
let _e869 = rlDay;
let _e870 = rlMoon;
let _e874 = (_e864 * mix(mix(0.7f, 0.3f, smoothstep(0f, 0.45f, _e681)), mix(0.92f, 0.72f, smoothstep(0f, 0.5f, _e681)), max(_e869, (0.8f * _e870))));
let _e875 = rlMoon;
phi_8070_ = _e874;
if (_e875 > 0f) {
let _e877 = (*p_5)[0u];
let _e878 = rlWd;
let _e887 = (((_e877 - (0.36f * _e878)) + (((_e717 + _e728) * 0.1f) * _e706)) / (0.035f + (0.11f * _e681)));
let _e888 = rlMoon;
let _e889 = rlMoon;
let _e896 = rlStill;
phi_8070_ = (_e874 + ((((vec3<f32>(0.5f, 0.52f, 0.5f) * (_e888 * _e889)) * exp((-(_e887) * _e887))) * smoothstep((-0.25f - _e896), 0.4f, _e808)) * exp((_e681 * -1.5f))));
}
let _e906 = phi_8070_;
let _e908 = rlDay;
let _e912 = (_e906 + ((vec3<f32>(0.1f, 0.13f, 0.15f) * _e806) * (1f + (2f * _e908))));
let _e915 = given.uOwn[6i];
phi_8075_ = _e912;
if (_e915 < 0f) {
let _e917 = (*p_5)[0u];
param_255 = vec2<f32>((_e917 + (((_e717 + (_e728 * 0.5f)) * 0.06f) * _e706)), abs((_e681 + ((_e808 * 0.015f) * _e706))));
param_256 = 0.5f;
let _e928 = rlAir_f((&param_255), (&param_256));
a_4 = _e928;
let _e930 = a_4[3u];
phi_8075_ = ((_e912 * (1f + ((0.5f * _e930) * _e915))) - (((_e928.xyz * _e915) * 0.5f) * smoothstep(-0.3f, 0.1f, (_e808 + 0.12f))));
}
let _e943 = phi_8075_;
param_257 = 0.1f;
param_258 = 0.6f;
param_259 = _e681;
let _e946 = rlOff_f((&param_257), (&param_258), (&param_259));
let _e951 = given.uHigh;
let _e956 = rlDay;
let _e964 = mix((_e943 + (((vec3<f32>(0.007f, 0.018f, 0.027f) * smoothstep(0.1f, 0.5f, _e808)) * (0.25f + (0.75f * _e946))) * (0.7f + (0.8f * _e951)))), (vec3<f32>(0.035f, 0.05f, 0.06f) + vec3(_e956)), vec3((0.6f * exp((_e681 * -110f)))));
let _e965 = rlSnow;
phi_8078_ = 0f;
phi_8077_ = _e964;
if (_e965 > 0f) {
param_260 = vec2<f32>((_e692 * 0.7f), (_e687 * 5f));
let _e970 = rlN_f((&param_260));
param_261 = vec2<f32>(((_e692 * 2f) + 5f), (_e687 * 15f));
let _e975 = rlN_f((&param_261));
let _e977 = (_e970 + (0.5f * _e975));
let _e978 = (*p_5);
param_262 = floor(((_e978 * _e655) * 0.5f));
let _e982 = hash21_f((&param_262));
let _e983 = rlMoon;
let _e987 = rlPale_f();
let _e988 = rlDay;
let _e1000 = rlSnow;
let _e1003 = rlSnow;
phi_8078_ = _e1003;
phi_8077_ = mix(_e964, ((mix((vec3<f32>(0.035f, 0.06f, 0.1f) * (1f + (3f * _e983))), _e987, vec3(_e988)) * ((0.45f + (0.5f * _e977)) + (0.25f * smoothstep(0.75f, 0.95f, _e977)))) * (0.94f + (0.12f * _e982))), vec3(_e1000));
}
let _e1005 = phi_8078_;
let _e1007 = phi_8077_;
let _e1008 = rlGrow;
phi_8095_ = _e1007;
phi_8092_ = _e1005;
if (_e1008 > 0f) {
let _e1013 = rlGrow;
let _e1014 = (*p_5)[0u];
let _e1015 = rlWd;
let _e1025 = (_e681 + 0.02f);
param_263 = vec2<f32>((_e692 * 2.2f), (_e687 * 4.2f));
param_264 = (_e1013 * (0.35f + (0.3f * smoothstep(0.1f, 0.9f, abs(((_e1014 / _e1015) + 0.15f))))));
param_265 = (((2.2f / _e655) / _e681) + (0.00080000004f / _e1025));
let _e1029 = rlPads_f((&param_263), (&param_264), (&param_265));
a_5 = _e1029;
let _e1032 = a_5[0u];
a_5[0u] = (_e1032 * smoothstep(0.015f, 0.06f, _e681));
let _e1036 = given.uKind[2i];
param_266 = _e1036;
param_267 = 1f;
let _e1037 = rlLin_f((&param_266), (&param_267));
let _e1040 = rlMoon;
let _e1045 = rlDay;
let _e1049 = a_5[1u];
let _e1051 = a_5[0u];
let _e1054 = a_5[0u];
phi_8095_ = mix(_e1007, (mix(((vec3<f32>(0.012f, 0.03f, 0.022f) + (_e1037 * 0.02f)) + (vec3<f32>(0.02f, 0.05f, 0.05f) * _e1040)), (vec3<f32>(0.1f, 0.22f, 0.12f) + (_e1037 * 0.2f)), vec3(_e1045)) * _e1049), vec3(_e1051));
phi_8092_ = max(_e1005, (0.75f * _e1054));
}
let _e1058 = phi_8095_;
let _e1060 = phi_8092_;
let _e1062 = given.uSpace;
let _e1064 = (1.5f + (0.7f * _e1062));
let _e1065 = rlSz;
let _e1072 = rlSt;
let _e1076 = max(_e915, 0f);
phi_8094_ = _e1058;
phi_8085_ = vec3<f32>(0f, 0f, 0f);
phi_8080_ = 0i;
phi_8233_ = 0f;
phi_8217_ = 1f;
phi_8201_ = 0f;
phi_8185_ = vec3<f32>(0f, 0f, 0f);
phi_8169_ = 0.1f;
phi_8153_ = 0f;
phi_8137_ = vec2<f32>(0f, 0f);
phi_8120_ = 0f;
loop {
let _e1078 = phi_8094_;
let _e1080 = phi_8085_;
let _e1082 = phi_8080_;
let _e1084 = phi_8233_;
let _e1086 = phi_8217_;
let _e1088 = phi_8201_;
let _e1090 = phi_8185_;
let _e1092 = phi_8169_;
let _e1094 = phi_8153_;
let _e1096 = phi_8137_;
let _e1098 = phi_8120_;
local_59 = _e1098;
local_60 = _e1098;
local_61 = _e1078;
local_62 = _e1096;
local_63 = _e1094;
local_64 = _e1092;
local_65 = _e1090;
local_66 = _e1088;
local_67 = _e1086;
local_68 = _e1084;
local_79 = _e1078;
local_69 = _e1098;
local_70 = _e1096;
local_71 = _e1094;
local_72 = _e1092;
local_73 = _e1090;
local_74 = _e1088;
local_75 = _e1086;
local_80 = _e1078;
local_76 = _e1080;
if (_e1082 < 7i) {
let _e1101 = ((floor(((-(log((_e681 / (1f + (_e1064 * _e1065))))) - _e684) / _e1072)) + 1f) - f32(_e1082));
let _e1102 = rlSt;
let _e1106 = exp(-(((_e1101 * _e1102) + _e684)));
let _e1108 = rlSz;
let _e1111 = rlSz;
if (_e1106 > ((1.15f * _e681) / max(((1f - (0.185f * _e1108)) - (0.1f * _e1111)), 0.16f))) {
break;
}
if (_e1106 < 0.0034f) {
phi_8326_ = _e1078;
phi_8289_ = _e1080;
phi_8234_ = _e1084;
phi_8218_ = _e1086;
phi_8202_ = _e1088;
phi_8186_ = _e1090;
phi_8170_ = _e1092;
phi_8154_ = _e1094;
phi_8138_ = _e1096;
phi_8121_ = _e1098;
continue;
}
let _e1121 = (_e1101 - (floor((_e1101 / 997f)) * 997f));
param_268 = _e1121;
let _e1122 = hash11_f((&param_268));
let _e1124 = (1f - _e1076);
let _e1127 = (((_e1122 * 5f) * _e1124) + (0.5f * _e1076));
param_269 = _e1106;
let _e1128 = rlMid_f((&param_269));
let _e1129 = (*p_5)[0u];
let _e1132 = rlC;
let _e1134 = ((((_e1129 - _e1128) / _e1106) / _e1132) + _e1127);
let _e1135 = floor(_e1134);
let _e1138 = rlC;
let _e1139 = (((_e1135 + 0.5f) - _e1127) * _e1138);
param_270 = vec2<f32>((_e1135 + 141f), (_e1121 + 3f));
let _e1143 = hash21_f((&param_270));
param_271 = 0.03f;
param_272 = 0.5f;
param_273 = _e1106;
let _e1144 = rlOff_f((&param_271), (&param_272), (&param_273));
let _e1152 = (((0.3f + (0.65f * _e1144)) * exp(((-(_e1139) * _e1139) * 0.06f))) + 0.02f);
phi_8082_ = _e1152;
if (_e915 != 0f) {
let _e1154 = min(_e915, 0f);
param_274 = 1.4f;
param_275 = 2.2f;
param_276 = abs(_e1139);
let _e1158 = rlOff_f((&param_274), (&param_275), (&param_276));
phi_8082_ = (mix((_e1152 * (1f + _e1154)), (1.1f * _e1158), _e1076) + _e1154);
}
let _e1163 = phi_8082_;
if (_e1143 > (_e1163 + 0.35f)) {
phi_8326_ = _e1078;
phi_8289_ = _e1080;
phi_8234_ = _e1084;
phi_8218_ = _e1086;
phi_8202_ = _e1088;
phi_8186_ = _e1090;
phi_8170_ = _e1092;
phi_8154_ = _e1094;
phi_8138_ = _e1096;
phi_8121_ = _e1098;
continue;
}
h_4 = vec2<f32>(fract((_e1143 * 91.7f)), _e1143);
g_2 = fract((vec2<f32>(313.7f, 47.1f) * _e1143));
let _e1172 = h_4[0u];
let _e1175 = rlC;
let _e1180 = g_2[0u];
let _e1185 = (_e1106 * exp((((_e1180 - 0.5f) * 0.28f) * _e1124)));
param_277 = 0.02f;
param_278 = 0.5f;
param_279 = _e1185;
let _e1186 = rlOff_f((&param_277), (&param_278), (&param_279));
let _e1189 = rlHor;
foot = vec2<f32>((_e1128 + ((_e1139 + ((((_e1172 - 0.5f) * 0.3f) * _e1175) * _e1124)) * _e1106)), (_e1189 - _e1185));
let _e1193 = foot[0u];
param_280 = vec2<f32>(((_e1193 * 0.56179774f) + 0.5f), clamp((_e1185 * 1.3333334f), 0f, 1f));
let _e1199 = piece_f((&param_280));
pc_2 = _e1199;
param_281 = (_e1163 - 0.06f);
param_282 = _e1163;
let _e1202 = h_4[1u];
param_283 = _e1202;
let _e1203 = rlOff_f((&param_281), (&param_282), (&param_283));
let _e1205 = pc_2[3u];
let _e1212 = ((max(_e1203, smoothstep(0.1f, 0.5f, _e1205)) * smoothstep(0.0034f, 0.007f, _e1185)) * (1f + min(_e915, 0f)));
if (_e1212 < 0.01f) {
phi_8326_ = _e1078;
phi_8289_ = _e1080;
phi_8234_ = _e1084;
phi_8218_ = _e1086;
phi_8202_ = _e1088;
phi_8186_ = _e1090;
phi_8170_ = _e1092;
phi_8154_ = _e1094;
phi_8138_ = _e1096;
phi_8121_ = _e1098;
continue;
}
let _e1215 = g_2[1u];
let _e1217 = i32((_e1215 * 4.99f));
param_284 = _e1217;
let _e1219 = h_4[0u];
param_285 = _e1219;
let _e1220 = pc_2[3u];
param_286 = _e1220;
param_287 = (_e1186 * 0.9f);
let _e1221 = rlB_f((&param_284), (&param_285), (&param_286), (&param_287));
let _e1227 = given.uKeys;
let _e1231 = (((_e1221 * (1f - (0.25f * _e1186))) * _e1212) * (1f + ((0.8f * _e1227) * _e1186)));
param_288 = _e1217;
let _e1232 = rlPap_f((&param_288));
let _e1233 = h_4[0u];
let _e1235 = g_2[0u];
let _e1237 = ((_e1233 * 60f) + (_e1235 * 9f));
let _e1238 = at_1[0u];
let _e1239 = foot[0u];
let _e1240 = (_e1238 - _e1239);
let _e1245 = at_1[1u];
let _e1247 = at_1[1u];
let _e1254 = (((4f * _e836) * _e837) * exp(-((((_e1240 * _e1240) * 5f) + (((_e1185 - _e1245) * (_e1185 - _e1247)) * 16f)))));
let _e1267 = foot[1u];
foot[1u] = (_e1267 + (_e1185 * (((0.005f + (0.014f * _e694)) * sin(((_e709 * 0.6f) + _e1237))) + ((0.03f * _e1254) * sin(_e1237)))));
let _e1269 = (*p_5);
let _e1270 = foot;
let _e1272 = rlSz;
q_6 = ((_e1269 - _e1270) / vec2((_e1185 * _e1272)));
let _e1276 = rlSz;
let _e1278 = (_e656 / (_e1185 * _e1276));
let _e1282 = (2f * abs((fract(_e1134) - 0.5f)));
let _e1286 = (1f - (((_e1282 * _e1282) * _e1282) * _e1282));
let _e1287 = (_e1286 * _e1286);
if (_e1287 < 0.004f) {
phi_8326_ = _e1078;
phi_8289_ = _e1080;
phi_8234_ = _e1084;
phi_8218_ = _e1086;
phi_8202_ = _e1088;
phi_8186_ = _e1090;
phi_8170_ = _e1092;
phi_8154_ = _e1094;
phi_8138_ = _e1096;
phi_8121_ = _e1098;
continue;
}
let _e1289 = q_6;
let _e1290 = (_e1289 - vec2<f32>(0f, 0.09f));
let _e1292 = ((_e1232 * _e1231) * _e1287);
let _e1296 = given.uMic;
let _e1301 = dot(_e1290, (_e1290 * vec2<f32>(1f, 0.8f)));
param_289 = 0.1f;
param_290 = 0.31f;
let _e1307 = q_6[1u];
param_291 = _e1307;
let _e1308 = rlOff_f((&param_289), (&param_290), (&param_291));
let _e1310 = rlDay;
let _e1315 = q_6[1u];
phi_8101_ = _e1078;
if (_e1315 < 0.02f) {
let _e1317 = q_6[1u];
let _e1319 = max(-(_e1317), 0f);
let _e1320 = (_e1319 / _e1064);
let _e1322 = q_6[0u];
let _e1334 = (((_e1322 + (((((_e717 * 0.4f) + (_e728 * 0.22f)) * (0.1f + _e1319)) * _e706) * 0.6f)) + (_e740 * 0.05f)) + (_e847 * 0.06f));
let _e1335 = abs(_e1334);
phi_8097_ = _e1078;
if (_e1335 < (0.17f + _e1278)) {
let _e1338 = (0.02f * _e1319);
param_292 = ((_e1338 + 0.036f) - _e1278);
param_293 = ((_e1338 + 0.096f) + _e1278);
param_294 = _e1335;
let _e1344 = rlOff_f((&param_292), (&param_293), (&param_294));
param_295 = 0.5f;
param_296 = 1f;
param_297 = _e1320;
let _e1356 = rlOff_f((&param_295), (&param_296), (&param_297));
let _e1362 = rlStill;
let _e1368 = ((((((exp((_e1319 * -1.25f)) * _e1356) * (0.35f + (0.65f * smoothstep(0f, 0.07f, _e1319)))) * mix(smoothstep(-0.12f, 0.1f, ((((_e808 * 0.9f) + 0.4f) - (0.72f * _e1320)) - (0.16f * smoothstep(0f, 0.1f, _e1319)))), 0.8f, _e1362)) * _e1231) * _e1287) * (1f - _e1060));
let _e1369 = rlDay;
let _e1381 = given.uTone;
phi_8097_ = ((_e1078 * (1f - ((_e1369 * 0.8f) * min(((_e1368 * _e1344) * 1.4f), 1f)))) + ((((((_e1232 * 0.55f) + vec3<f32>(0.1f, 0.03f, 0f)) * _e1344) * (0.8f + (0.4f * _e1381))) + (vec3<f32>(0.5f, 0.3f, 0.12f) * exp((((-(_e1334) * _e1334) * 380f) - (_e1319 * 2f))))) * _e1368));
}
let _e1396 = phi_8097_;
let _e1398 = q_6[0u];
let _e1400 = q_6[0u];
param_298 = -0.08f;
param_299 = 0.02f;
let _e1409 = q_6[1u];
param_300 = _e1409;
let _e1410 = rlOff_f((&param_298), (&param_299), (&param_300));
let _e1412 = (_e1396 + ((((_e1292 * 0.22f) * exp((((-(_e1398) * _e1400) * 22f) - (_e1319 * 11f)))) * (0.5f + _e808)) * _e1410));
phi_8099_ = _e1412;
if (_e1060 > 0f) {
let _e1419 = q_6;
let _e1420 = (_e1419 * vec2<f32>(1f, 2.1f));
let _e1421 = dot(_e1420, _e1420);
let _e1426 = rlDay;
phi_8099_ = (_e1412 + (((((((_e1232 + vec3<f32>(0.2f, 0.08f, 0.02f)) * _e1060) * _e1231) * _e1287) * 0.55f) * exp((_e1421 * -22f))) * (1f - (0.6f * _e1426))));
}
let _e1432 = phi_8099_;
let _e1433 = rlDay;
phi_8102_ = _e1432;
if (_e1433 > 0f) {
let _e1435 = rlDay;
let _e1438 = q_6;
let _e1439 = (_e1438 * vec2<f32>(1f, 3f));
let _e1440 = dot(_e1439, _e1439);
phi_8102_ = (_e1432 * (1f - ((((0.45f * _e1435) * _e1212) * exp((_e1440 * -70f))) * _e1287)));
}
let _e1449 = phi_8102_;
phi_8101_ = _e1449;
}
let _e1451 = phi_8101_;
let _e1452 = q_6[1u];
let _e1453 = (_e1452 > -0.1f);
phi_4196_ = _e1453;
if _e1453 {
let _e1454 = q_6[1u];
phi_4196_ = (_e1454 < 0.36f);
}
let _e1457 = phi_4196_;
phi_8327_ = _e1451;
phi_8236_ = _e1084;
phi_8220_ = _e1086;
phi_8204_ = _e1088;
phi_8188_ = _e1090;
phi_8172_ = _e1092;
phi_8156_ = _e1094;
phi_8140_ = _e1096;
phi_8123_ = _e1098;
if _e1457 {
let _e1458 = smoothstep(0.028f, 0.05f, _e1278);
let _e1460 = (0.055f + (_e1278 * 0.8f));
phi_8330_ = _e1451;
if (_e1458 > 0f) {
phi_8330_ = (_e1451 + (((((mix(_e1232, vec3<f32>(1f, 0.55f, 0.2f), vec3<f32>(0.45f, 0.45f, 0.45f)) * _e1458) * _e1231) * exp((-(dot((_e1290 * vec2<f32>(1f, 0.7f)), _e1290)) / (_e1460 * _e1460)))) * 1.3f) * _e1287));
}
let _e1476 = phi_8330_;
let _e1477 = (_e1458 < 1f);
phi_4243_ = _e1477;
if _e1477 {
let _e1479 = q_6[0u];
phi_4243_ = (abs(_e1479) < 0.2f);
}
let _e1483 = phi_4243_;
phi_8242_ = _e1084;
phi_8226_ = _e1086;
phi_8210_ = _e1088;
phi_8194_ = _e1090;
phi_8178_ = _e1092;
phi_8162_ = _e1094;
phi_8146_ = _e1096;
phi_8129_ = _e1098;
if _e1483 {
param_301 = ((sin(((_e709 * 0.5f) + (_e1237 * 1.7f))) * (0.02f + (0.06f * _e694))) + ((0.25f * _e1254) * sin((_e1237 * 2.3f))));
let _e1496 = rot_f((&param_301));
let _e1497 = q_6;
q_6 = (_e1496 * _e1497);
let _e1499 = g_2[0u];
let _e1506 = (((_e1499 - 0.5f) * 1.1f) + (0.1f * sin(((_e709 * 0.13f) + _e1237))));
let _e1508 = (0.08f + (0.6f * _e1185));
let _e1509 = q_6[1u];
param_302 = _e1506;
param_303 = _e1508;
let _e1514 = rlNr_f((&param_302), (&param_303));
param_304 = _e1506;
param_305 = _e1508;
let _e1515 = rlR_f((&param_304), (&param_305));
R_3 = _e1515;
let _e1518 = given.uOwn[2i];
if (_e1518 < -0.5f) {
let _e1521 = q_6[0u];
let _e1523 = q_6[1u];
phi_8104_ = (length(vec2<f32>((_e1521 * 5.882353f), (((_e1523 - 0.045f) + (0.04f * _e1508)) / (0.075f + (0.1f * _e1508))))) - 1f);
} else {
if (_e1518 > 0.5f) {
let _e1534 = q_6;
param_306 = _e1534;
let _e1535 = rlBall_f((&param_306));
phi_8103_ = select(1f, -1f, (_e1535 < 0f));
} else {
let _e1539 = q_6[0u];
let _e1542 = R_3[0u];
let _e1543 = q_6[1u];
let _e1548 = q_6[1u];
let _e1550 = q_6[0u];
param_307 = _e1550;
param_308 = _e1514;
param_309 = _e1515;
let _e1551 = rlE_f((&param_307), (&param_308), (&param_309));
phi_8103_ = max((abs(_e1539) - (_e1542 * select(1f, 1.22f, (_e1543 < 0.02f)))), max(((-0.037f - _e1509) - (_e1508 * 0.13f)), ((_e1548 - 0.185f) - _e1551)));
}
let _e1556 = phi_8103_;
phi_8104_ = _e1556;
}
let _e1558 = phi_8104_;
phi_8245_ = _e1084;
phi_8229_ = _e1086;
phi_8213_ = _e1088;
phi_8197_ = _e1090;
phi_8181_ = _e1092;
phi_8165_ = _e1094;
phi_8149_ = _e1096;
phi_8132_ = _e1098;
if (_e1558 < _e1278) {
let _e1560 = q_6;
let _e1562 = h_4[0u];
phi_8245_ = _e1562;
phi_8229_ = _e1278;
phi_8213_ = (_e1231 * 1.15f);
phi_8197_ = _e1232;
phi_8181_ = _e1508;
phi_8165_ = _e1506;
phi_8149_ = _e1560;
phi_8132_ = (smoothstep(0f, 0.4f, _e1212) * (1f - _e1458));
}
let _e1567 = phi_8245_;
let _e1569 = phi_8229_;
let _e1571 = phi_8213_;
let _e1573 = phi_8197_;
let _e1575 = phi_8181_;
let _e1577 = phi_8165_;
let _e1579 = phi_8149_;
let _e1581 = phi_8132_;
phi_8242_ = _e1567;
phi_8226_ = _e1569;
phi_8210_ = _e1571;
phi_8194_ = _e1573;
phi_8178_ = _e1575;
phi_8162_ = _e1577;
phi_8146_ = _e1579;
phi_8129_ = _e1581;
}
let _e1583 = phi_8242_;
let _e1585 = phi_8226_;
let _e1587 = phi_8210_;
let _e1589 = phi_8194_;
let _e1591 = phi_8178_;
let _e1593 = phi_8162_;
let _e1595 = phi_8146_;
let _e1597 = phi_8129_;
phi_8327_ = _e1476;
phi_8236_ = _e1583;
phi_8220_ = _e1585;
phi_8204_ = _e1587;
phi_8188_ = _e1589;
phi_8172_ = _e1591;
phi_8156_ = _e1593;
phi_8140_ = _e1595;
phi_8123_ = _e1597;
}
let _e1599 = phi_8327_;
let _e1601 = phi_8236_;
let _e1603 = phi_8220_;
let _e1605 = phi_8204_;
let _e1607 = phi_8188_;
let _e1609 = phi_8172_;
let _e1611 = phi_8156_;
let _e1613 = phi_8140_;
let _e1615 = phi_8123_;
phi_8326_ = _e1599;
phi_8289_ = (_e1080 + ((((_e1292 * ((0.15f + (0.1f * _e1062)) + (0.1f * _e1296))) * exp((_e1301 * -40f))) * _e1308) * (1f - (0.6f * _e1310))));
phi_8234_ = _e1601;
phi_8218_ = _e1603;
phi_8202_ = _e1605;
phi_8186_ = _e1607;
phi_8170_ = _e1609;
phi_8154_ = _e1611;
phi_8138_ = _e1613;
phi_8121_ = _e1615;
continue;
} else {
break;
}
continuing {
let _e1617 = phi_8326_;
let _e1619 = phi_8289_;
let _e1621 = phi_8234_;
let _e1623 = phi_8218_;
let _e1625 = phi_8202_;
let _e1627 = phi_8186_;
let _e1629 = phi_8170_;
let _e1631 = phi_8154_;
let _e1633 = phi_8138_;
let _e1635 = phi_8121_;
phi_8094_ = _e1617;
phi_8085_ = _e1619;
phi_8080_ = (_e1082 + 1i);
phi_8233_ = _e1621;
phi_8217_ = _e1623;
phi_8201_ = _e1625;
phi_8185_ = _e1627;
phi_8169_ = _e1629;
phi_8153_ = _e1631;
phi_8137_ = _e1633;
phi_8120_ = _e1635;
}
}
let _e1638 = local_59;
let _e1874 = local_80;
phi_8264_ = _e1874;
if (_e1638 > 0f) {
let _e1642 = given.uOwn[2i];
let _e1644 = smoothstep(0.25f, 0.75f, abs(_e1642));
let _e1863 = local_79;
phi_8249_ = _e1863;
if (_e1644 < 1f) {
let _e1648 = local_60;
let _e1651 = local_61;
param_310 = _e1651;
let _e1653 = local_62;
param_311 = _e1653;
let _e1655 = local_63;
param_312 = _e1655;
let _e1657 = local_64;
param_313 = _e1657;
let _e1659 = local_65;
param_314 = _e1659;
let _e1661 = local_66;
param_315 = _e1661;
let _e1663 = local_67;
param_316 = _e1663;
let _e1665 = local_68;
param_317 = _e1665;
param_318 = (_e1648 * (1f - _e1644));
rlBox_f((&param_310), (&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318));
let _e1666 = param_310;
phi_8249_ = _e1666;
}
let _e1668 = phi_8249_;
phi_8265_ = _e1668;
if (_e1644 > 0f) {
let _e1671 = local_69;
param_319 = _e1668;
let _e1674 = local_70;
param_320 = _e1674;
let _e1676 = local_71;
param_321 = _e1676;
let _e1678 = local_72;
param_322 = _e1678;
let _e1680 = local_73;
param_323 = _e1680;
let _e1682 = local_74;
param_324 = _e1682;
let _e1684 = local_75;
param_325 = _e1684;
param_326 = (_e1671 * _e1644);
rlOther_f((&param_319), (&param_320), (&param_321), (&param_322), (&param_323), (&param_324), (&param_325), (&param_326));
let _e1685 = param_319;
phi_8265_ = _e1685;
}
let _e1687 = phi_8265_;
phi_8264_ = _e1687;
}
let _e1689 = phi_8264_;
let _e1690 = rlGrow;
phi_8263_ = _e1689;
if (_e1690 > 0f) {
phi_8266_ = _e1689;
phi_8256_ = -1i;
loop {
let _e1693 = phi_8266_;
let _e1695 = phi_8256_;
local_81 = _e1693;
if (_e1695 < 2i) {
let _e1697 = (*p_5)[0u];
let _e1701 = (floor((_e1697 * 34f)) + f32(_e1695));
param_327 = (_e1701 + 300f);
let _e1703 = hash11_f((&param_327));
let _e1708 = ((_e1701 + 0.2f) + (0.6f * fract((_e1703 * 31f))));
let _e1709 = (_e1708 * 0.029411765f);
let _e1712 = rlWd;
let _e1715 = rlGrow;
let _e1720 = (*p_5)[1u];
let _e1723 = ((_e1720 + 0.55f) / max(((_e1715 * smoothstep(0.35f, 0.95f, (abs((_e1709 + 0.1f)) / _e1712))) * (0.2f + (0.8f * _e1703))), 0.001f));
if (_e1723 > 1f) {
phi_8335_ = _e1693;
continue;
}
let _e1725 = (*p_5)[0u];
let _e1754 = rlDay;
param_328 = _e656;
param_329 = (abs((((_e1725 - _e1709) - ((((_e1703 - 0.5f) * 0.06f) * _e1723) * _e1723)) - (((0.012f * _e1723) * _e1723) * sin((((_e709 * 0.5f) + (_e1703 * 9f)) + (_e1708 * 0.0882353f)))))) - (mix(0.0042f, 0.001f, _e1723) + ((0.005f * (1f - smoothstep(0f, 0.1f, (abs((_e1723 - 0.84f)) - 0.05f)))) * step(0.6f, fract((_e1703 * 71f))))));
let _e1759 = rlIn_f((&param_328), (&param_329));
phi_8335_ = mix(_e1693, mix(vec3<f32>(0.004f, 0.009f, 0.008f), vec3<f32>(0.11f, 0.13f, 0.08f), vec3(_e1754)), vec3(_e1759));
continue;
} else {
break;
}
continuing {
let _e1763 = phi_8335_;
phi_8266_ = _e1763;
phi_8256_ = (_e1695 + 1i);
}
}
let _e1880 = local_81;
phi_8263_ = _e1880;
}
let _e1766 = phi_8263_;
let _e1768 = local_76;
param_330 = ((_e841 * (0.7f + (0.8f * _e808))) * exp(((-(_e834) * _e834) * 3f)));
param_331 = (_e834 * 42f);
let _e1779 = rlH_f((&param_330), (&param_331));
return ((_e1766 + _e1768) + _e1779);
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: vec3<f32>;
var phi_7343_: bool;
var phi_8766_: f32;
var phi_8765_: f32;
var phi_8767_: vec3<f32>;
let _e553 = given.uRes[0u];
let _e556 = given.uRes[1u];
rlWd = clamp(((_e553 / _e556) * 0.56179774f), 0.4f, 1.15f);
let _e562 = given.uOwn[0i];
rlDay = max(_e562, 0f);
rlMoon = max(-(_e562), 0f);
let _e568 = given.uOwn[3i];
rlSnow = max(_e568, 0f);
rlGrow = max(-(_e568), 0f);
let _e574 = given.uOwn[4i];
rlStill = max(-(_e574), 0f);
let _e579 = given.uOwn[1i];
let _e580 = (_e579 != 0f);
phi_7343_ = _e580;
if !(_e580) {
let _e584 = given.uOwn[5i];
phi_7343_ = (_e584 != 0f);
}
let _e587 = phi_7343_;
if _e587 {
let _e589 = given.uVar;
if (_e589 < 0.5f) {
let _e593 = given.uOwn[5i];
let _e594 = (_e593 > 0f);
if _e594 {
phi_8766_ = (0.25f - (0.36f * _e593));
} else {
phi_8766_ = (0.25f - (0.42f * _e593));
}
let _e600 = phi_8766_;
rlHor = _e600;
rlSz = exp2(((-0.9f * _e579) + (select(0.8f, 0.6f, _e594) * _e593)));
let _e606 = rlSz;
let _e608 = rlSt;
rlSt = (_e608 * pow(_e606, 0.75f));
let _e610 = rlSz;
let _e611 = rlC;
rlC = (_e611 * _e610);
} else {
rlSz = exp2((select(-0.9f, -0.6f, (_e579 > 0f)) * _e579));
let _e619 = given.uOwn[5i];
if (_e619 > 0f) {
phi_8765_ = (0.8f - (0.3f * _e619));
} else {
phi_8765_ = (0.8f - (0.2f * _e619));
}
let _e626 = phi_8765_;
rlLow = _e626;
let _e627 = rlSz;
let _e628 = rlPad;
rlPad = (_e628 * _e627);
}
}
let _e631 = given.uVar;
if (_e631 < 0.5f) {
let _e633 = (*p_6);
param_332 = _e633;
let _e634 = rlRiver_f((&param_332));
phi_8767_ = _e634;
} else {
let _e635 = (*p_6);
param_333 = _e635;
let _e636 = rlTop_f((&param_333));
phi_8767_ = _e636;
}
let _e638 = phi_8767_;
param_334 = _e638;
let _e639 = screenOf_f((&param_334));
return _e639;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_335: f32;
var phi_8768_: f32;
let _e551 = given.uStand[0u];
param_335 = _e551;
let _e552 = rot_f((&param_335));
let _e553 = (*p_7);
(*p_7) = (_e552 * _e553);
let _e557 = given.uBend[0u];
if (_e557 > 1.5f) {
let _e559 = (6.2831855f / _e557);
let _e560 = (*p_7);
let _e561 = length(_e560);
if (_e561 > 0.00001f) {
let _e564 = (*p_7)[1u];
let _e566 = (*p_7)[0u];
phi_8768_ = atan2(_e564, _e566);
} else {
phi_8768_ = 0f;
}
let _e569 = phi_8768_;
let _e576 = abs(((_e569 - (floor((_e569 / _e559)) * _e559)) - (3.1415927f / _e557)));
(*p_7) = (vec2<f32>(cos(_e576), sin(_e576)) * _e561);
}
let _e583 = given.uBend[1u];
let _e585 = (*p_7);
let _e586 = (*p_7);
let _e591 = (*p_7);
(*p_7) = (_e591 * max(0.2f, (1f + ((0.55f * _e583) * dot(_e585, _e586)))));
let _e595 = given.uBend[2u];
let _e598 = (*p_7)[1u];
let _e601 = given.uTime;
let _e605 = (*p_7)[1u];
let _e613 = (*p_7)[0u];
let _e618 = (*p_7)[0u];
let _e627 = (*p_7);
(*p_7) = (_e627 + (vec2<f32>((sin(((_e598 * 9f) + (_e601 * 0.53f))) + (0.6f * sin(((_e605 * 21f) - (_e601 * 0.71f))))), (sin(((_e613 * 8f) - (_e601 * 0.47f))) + (0.6f * sin(((_e618 * 19f) + (_e601 * 0.67f)))))) * (0.02f * _e595)));
let _e629 = (*p_7);
let _e632 = given.uStand[3u];
let _e636 = given.uStand;
return ((_e629 / vec2(_e632)) + _e636.yz);
}
fn main_1() {
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: vec3<f32>;
var param_339: vec2<f32>;
var param_340: vec3<f32>;
var param_341: f32;
var param_342: vec3<f32>;
var param_343: vec2<f32>;
var phi_8015_: vec2<f32>;
var phi_8016_: vec3<f32>;
rlHor = 0.25f;
rlSt = 0.33f;
rlC = 0.6f;
rlSz = 1f;
rlPad = 0.045f;
rlLow = 0.8f;
let _e556 = gl_FragCoord_1[0u];
let _e559 = given.uRes[1u];
let _e561 = gl_FragCoord_1[1u];
let _e563 = gl_FragCoord_1;
let _e568 = vec4<f32>(_e556, (_e559 - _e561), _e563.z, _e563.w).xy;
let _e570 = given.uRes;
let _e574 = ((_e568 - (_e570 * 0.5f)) / vec2(_e559));
let _e576 = given.uSize;
let _e579 = (_e574 / vec2((0.5f + _e576)));
let _e581 = given.uWorld;
let _e582 = (_e581 > 0.5f);
phi_8015_ = _e579;
if _e582 {
param_336 = _e579;
let _e583 = worldStand_f((&param_336));
phi_8015_ = _e583;
}
let _e585 = phi_8015_;
param_337 = _e585;
let _e586 = render_f((&param_337));
let _e587 = max(_e586, vec3<f32>(0f, 0f, 0f));
phi_8016_ = _e587;
if _e582 {
param_338 = _e587;
param_339 = _e574;
let _e588 = worldColour_f((&param_338), (&param_339));
phi_8016_ = _e588;
}
let _e590 = phi_8016_;
param_340 = _e590;
let _e592 = given.uHue;
param_341 = _e592;
let _e593 = hueShift_f((&param_340), (&param_341));
param_342 = _e593;
let _e594 = grade_f((&param_342));
let _e596 = given.uTime;
param_343 = (_e568 + vec2((fract(_e596) * 91.7f)));
let _e601 = hash21_f((&param_343));
let _e606 = clamp((_e594 + vec3(((_e601 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e606.x, _e606.y, _e606.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
