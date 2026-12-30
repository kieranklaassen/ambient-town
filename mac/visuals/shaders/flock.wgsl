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
var<private> flK1_: vec3<f32>;
var<private> flK0_: vec3<f32>;
var<private> flRing: f32;
var<private> flK3_: vec3<f32>;
var<private> flLit: f32;
var<private> flVoid: f32;
var<private> flCa: vec2<f32>;
var<private> flCb: vec2<f32>;
var<private> flCc: vec2<f32>;
var<private> flCd: vec2<f32>;
var<private> flUp: f32;
var<private> flFall: f32;
var<private> flK2_: vec3<f32>;
var<private> flK4_: vec3<f32>;
var<private> flHit: f32;
var<private> flMany: f32;
var<private> flTwist: f32;
var<private> flSpin: mat2x2<f32>;
var<private> flSea: f32;
var<private> flDay: f32;
var<private> flGrove: f32;
var<private> flFir: f32;
var<private> flPure: f32;
var<private> flLand: vec3<f32>;
var<private> flW0_: f32;
var<private> flW1_: f32;
var<private> flW2_: f32;
var<private> flW3_: f32;
var<private> flW4_: f32;
var<private> flT0_: vec3<f32>;
var<private> flT1_: vec3<f32>;
var<private> flT2_: vec3<f32>;
var<private> flT3_: vec3<f32>;
var<private> flT4_: vec3<f32>;
var<private> flC0_: vec2<f32>;
var<private> flM0_: mat2x2<f32>;
var<private> flC1_: vec2<f32>;
var<private> flM1_: mat2x2<f32>;
var<private> flC2_: vec2<f32>;
var<private> flM2_: mat2x2<f32>;
var<private> flC3_: vec2<f32>;
var<private> flM3_: mat2x2<f32>;
var<private> flC4_: vec2<f32>;
var<private> flM4_: mat2x2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e543 = (*p);
(*p) = fract((_e543 * vec2<f32>(105.354f, 406.228f)));
let _e546 = (*p);
let _e547 = (*p);
let _e550 = (*p);
(*p) = (_e550 + vec2(dot(_e546, (_e547 + vec2<f32>(47.04f, 47.04f)))));
let _e554 = (*p)[0u];
let _e556 = (*p)[1u];
return fract((_e554 * _e556));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e543 = (*c);
let _e551 = (*c)[2u];
let _e555 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e543.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e555)) * _e551);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e545 = (*c_1);
let _e550 = (*c_1);
let _e556 = (*c_1)[2u];
let _e558 = (*c_1)[1u];
let _e561 = mix(vec4<f32>(_e545.z, _e545.y, -1f, 0.6666667f), vec4<f32>(_e550.y, _e550.z, 0f, -0.33333334f), vec4(step(_e556, _e558)));
q = _e561;
let _e564 = (*c_1)[0u];
let _e569 = (*c_1)[0u];
let _e574 = q[0u];
let _e575 = (*c_1)[0u];
r = mix(vec4<f32>(_e561.x, _e561.y, _e561.w, _e564), vec4<f32>(_e569, _e561.y, _e561.z, _e561.x), vec4(step(_e574, _e575)));
let _e580 = r[0u];
let _e582 = r[3u];
let _e584 = r[1u];
let _e586 = (_e580 - min(_e582, _e584));
let _e588 = r[2u];
let _e589 = r[3u];
let _e590 = r[1u];
let _e597 = r[0u];
let _e600 = r[0u];
return vec3<f32>(abs((_e588 + ((_e589 - _e590) / ((6f * _e586) + 0.000001f)))), (_e586 / (_e597 + 0.000001f)), _e600);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6418_: bool;
let _e547 = given.uCalm;
let _e548 = (_e547 <= 0f);
phi_6418_ = _e548;
if _e548 {
let _e550 = given.uPull;
phi_6418_ = (_e550 <= 0f);
}
let _e553 = phi_6418_;
if _e553 {
let _e554 = (*c_2);
return _e554;
}
let _e555 = (*c_2);
param = _e555;
let _e556 = gradeToHsv_f((&param));
h = _e556;
let _e558 = given.uArcMid;
let _e560 = given.uArcWide;
let _e562 = h[0u];
let _e570 = h[1u];
let _e573 = h[2u];
param_1 = vec3<f32>(fract((_e558 + (_e560 * sin((6.2831855f * (_e562 - 0.32f)))))), (_e570 * 0.9f), _e573);
let _e575 = gradeToRgb_f((&param_1));
let _e576 = (*c_2);
let _e578 = given.uPull;
(*c_2) = mix(_e576, _e575, vec3(_e578));
let _e581 = (*c_2);
let _e583 = (*c_2);
(*c_2) = mix(_e583, vec3(dot(_e581, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e547));
let _e587 = min(_e547, 0.5f);
let _e588 = (*c_2);
return ((_e588 * (1f - (0.2f * _e587))) + vec3((0.024f * _e587)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e544 = (*turn);
let _e545 = (_e544 * 6.2831855f);
let _e546 = cos(_e545);
let _e547 = (*c_3);
let _e549 = (*c_3);
let _e554 = (*c_3);
return (((_e547 * _e546) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e549) * sin(_e545))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e554)) * (1f - _e546)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e543 = (*c_4);
return dot(_e543, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6707_: f32;
var phi_6708_: vec3<f32>;
var phi_6709_: f32;
let _e547 = (*c_5);
let _e551 = given.uTouch[0u];
(*c_5) = (min(_e547, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e551)));
let _e555 = (*c_5);
let _e558 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e555, vec3((1f + (select(1.1f, 0.7f, (_e558 < 0f)) * _e558)))), vec3<f32>(0f, 0f, 0f));
let _e566 = (*c_5);
param_2 = _e566;
let _e567 = worldLight_f((&param_2));
let _e570 = given.uTouch[3u];
phi_6707_ = _e567;
if (_e570 > 0f) {
let _e572 = (*c_5);
(*c_5) = max((_e572 + vec3((_e570 * (1f - (2f * min(_e567, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e580 = (*c_5);
param_3 = _e580;
let _e581 = worldLight_f((&param_3));
phi_6707_ = _e581;
}
let _e583 = phi_6707_;
let _e585 = given.uToned;
if (_e585 > 0f) {
let _e587 = clamp(_e583, 0f, 1f);
if (_e587 < 0.5f) {
let _e591 = given.uTones[0i];
let _e594 = given.uTones[1i];
phi_6708_ = mix(_e591, _e594, vec3(smoothstep(0f, 0.5f, _e587)));
} else {
let _e600 = given.uTones[1i];
let _e603 = given.uTones[2i];
phi_6708_ = mix(_e600, _e603, vec3(smoothstep(0.5f, 1f, _e587)));
}
let _e608 = phi_6708_;
let _e609 = (*c_5);
(*c_5) = mix(_e609, _e608, vec3(_e585));
}
let _e612 = (*c_5);
param_4 = _e612;
let _e613 = worldLight_f((&param_4));
let _e615 = (*c_5);
let _e618 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e613), _e615, vec3((1f + (select(1.2f, 1f, (_e618 < 0f)) * _e618)))), vec3<f32>(0f, 0f, 0f));
let _e628 = given.uMist[3u];
if (_e628 > 0f) {
let _e631 = (*p_1)[1u];
let _e633 = clamp((0.5f + _e631), 0f, 1f);
let _e635 = given.uMistFrom;
if (_e635 < 0f) {
phi_6709_ = mix(1f, (1f - _e633), -(_e635));
} else {
phi_6709_ = mix(1f, _e633, _e635);
}
let _e642 = phi_6709_;
let _e643 = (*c_5);
let _e645 = given.uMist;
(*c_5) = mix(_e643, _e645.xyz, vec3(clamp((_e628 * mix(1f, (1.4f * _e642), abs(_e635))), 0f, 1f)));
}
let _e654 = (*c_5);
let _e656 = given.uEdge;
let _e657 = (*p_1);
return (_e654 * (1f - (_e656 * smoothstep(0.3f, 1.05f, length((_e657 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e543 = (*n);
return fract((sin((_e543 * 127.1f)) * 43758.547f));
}
fn flBlades_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, fj: ptr<function, f32>, lightOn: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: f32;
let _e548 = given.uTime;
let _e549 = (*fj);
let _e553 = (*p_2)[0u];
let _e555 = (*fj);
let _e557 = ((_e553 * (8f + (7f * _e549))) + (_e555 * 5f));
let _e559 = (*fj);
param_5 = (floor(_e557) + (_e559 * 31f));
let _e562 = hash11_f((&param_5));
let _e565 = (*fj);
let _e568 = ((0.18f + (0.3f * _e562)) * (1f - (0.35f * _e565)));
let _e571 = (*p_2)[1u];
let _e573 = ((_e571 + 0.5f) / _e568);
let _e588 = (0.14f * (1f - _e573));
let _e590 = (*fj);
let _e600 = (*col);
let _e601 = (*lightOn);
let _e604 = flLit;
let _e605 = flLand;
let _e610 = flSea;
let _e613 = flVoid;
let _e616 = flFir;
return mix(_e600, ((vec3<f32>(0.003f, 0.008f, 0.005f) + (_e601 * 0.03f)) + ((_e605 * _e604) * 0.35f)), vec3(((((((smoothstep(((_e588 + 0.07f) - (0.04f * _e590)), (_e588 - 0.03f), abs(((fract(_e557) - 0.5f) - (((((_e562 - 0.5f) * 0.9f) + (0.12f * sin(((_e548 * 0.5f) + (_e562 * 20f))))) * _e573) * _e573)))) * step(_e573, 1f)) * step(0f, _e573)) * 0.93f) * (1f - _e610)) * (1f - _e613)) * clamp((1f - (1.4f * _e616)), 0f, 1f))));
}
fn flSq_f(x: ptr<function, f32>) -> f32 {
let _e543 = (*x);
let _e544 = (*x);
return (_e543 * _e544);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e548 = (*p_3);
let _e549 = floor(_e548);
let _e550 = (*p_3);
let _e551 = fract(_e550);
f = ((_e551 * _e551) * (vec2<f32>(3f, 3f) - (_e551 * 2f)));
param_6 = _e549;
let _e556 = hash21_f((&param_6));
param_7 = (_e549 + vec2<f32>(1f, 0f));
let _e558 = hash21_f((&param_7));
let _e560 = f[0u];
param_8 = (_e549 + vec2<f32>(0f, 1f));
let _e563 = hash21_f((&param_8));
param_9 = (_e549 + vec2<f32>(1f, 1f));
let _e565 = hash21_f((&param_9));
let _e566 = f[0u];
let _e569 = f[1u];
return mix(mix(_e556, _e558, _e560), mix(_e563, _e565, _e566), _e569);
}
fn flRow_f(col_1: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, fj_1: ptr<function, f32>, base: ptr<function, f32>, lightOn_1: ptr<function, vec3<f32>>, px: ptr<function, f32>, wind: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_10: f32;
var param_11: vec2<f32>;
var param_12: f32;
var phi_6678_: vec3<f32>;
let _e552 = (*fj_1);
let _e554 = (0.008f + (0.017f * _e552));
let _e555 = (*fj_1);
let _e558 = (110f / (1f + (0.9f * _e555)));
let _e560 = (*wind)[0u];
let _e562 = (*wind)[1u];
let _e563 = (*fj_1);
let _e567 = mix(_e560, _e562, fract(((_e563 * 0.37f) + 0.15f)));
let _e570 = (*p_4)[0u];
let _e573 = (*fj_1);
let _e577 = ((((_e570 * _e558) * 5f) + (_e573 * 10f)) + (_e567 * 0.90000004f));
let _e579 = (*fj_1);
param_10 = (floor(_e577) + (_e579 * 7f));
let _e582 = hash11_f((&param_10));
let _e583 = (*base);
let _e584 = (*p_4)[0u];
let _e587 = (*fj_1);
let _e591 = (*fj_1);
param_11 = vec2<f32>(((((_e584 * _e558) * 0.5f) + (_e587 * 10f)) + (0.3f * _e567)), _e591);
let _e593 = noise_f((&param_11));
let _e604 = (_e583 + (_e554 * ((0.7f * _e593) + (((1.1f * _e582) * _e582) * smoothstep(0.5f, 0.1f, abs((fract(_e577) - 0.5f)))))));
let _e605 = (*px);
let _e606 = (*px);
let _e609 = (*p_4)[1u];
let _e612 = (*p_4)[1u];
param_12 = (1f + ((0.8f * max((_e604 - _e612), 0f)) / ((_e554 * 1.3f) + 0.004f)));
let _e620 = flSq_f((&param_12));
let _e625 = (*fj_1);
let _e633 = (0.6f + ((0.8f * fract(((floor((_e577 * 0.5f)) * 0.618f) + (_e625 * 0.37f)))) * (0.5f + (0.5f * _e582))));
let _e634 = (*lightOn_1);
let _e640 = (*fj_1);
let _e644 = (vec3<f32>(0.003f, 0.008f, 0.007f) + ((((vec3<f32>(0.25f, 0.5f, 0.2f) * _e634) * (0.2f + (2.6f / _e620))) * _e633) * mix(1f, 0.5f, (_e640 * 0.2f))));
let _e645 = flLit;
phi_6678_ = _e644;
if (_e645 > 0f) {
let _e647 = flLand;
let _e648 = (*fj_1);
let _e652 = (*lightOn_1);
let _e653 = flLand;
let _e663 = flLit;
phi_6678_ = mix(_e644, ((((_e647 * (0.5f + (0.12f * _e648))) + ((_e652 * _e653) * 2f)) * (0.75f + (0.5f / _e620))) * (0.8f + (0.2f * _e633))), vec3(_e663));
}
let _e667 = phi_6678_;
let _e668 = (*col_1);
let _e669 = flSea;
let _e672 = flVoid;
return mix(_e668, _e667, vec3(((smoothstep(_e605, -(_e606), (_e609 - _e604)) * (1f - _e669)) * (1f - _e672))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e543 = (*a);
let _e544 = cos(_e543);
let _e545 = (*a);
let _e546 = sin(_e545);
return mat2x2<f32>(vec2<f32>(_e544, -(_e546)), vec2<f32>(_e546, _e544));
}
fn flShape_f(was: ptr<function, f32>, e: ptr<function, vec2<f32>>, fi: ptr<function, f32>, n_1: ptr<function, f32>, h_1: ptr<function, f32>, turn_1: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var param_13: f32;
var a_1: vec2<f32>;
var phi_6654_: f32;
var phi_6653_: i32;
var local: f32;
var local_1: f32;
let _e551 = (*n_1);
let _e555 = given.uRes[1u];
let _e556 = ((1.2f * _e551) / _e555);
let _e559 = given.uOwn[1i];
if (_e559 > 0f) {
let _e561 = (*e);
let _e562 = (*h_1);
let _e566 = (_e561 / vec2((0.13f + (0.05f * _e562))));
q_1 = _e566;
let _e568 = q_1[1u];
let _e570 = q_1[1u];
let _e574 = q_1[0u];
let _e577 = q_1[1u];
let _e584 = (_e566 + vec2<f32>(0f, 0.5f));
let _e590 = q_1[1u];
let _e596 = q_1[1u];
let _e602 = q_1[0u];
let _e608 = (*was);
return mix(_e608, (((smoothstep(_e556, -(_e556), (max((abs(_e574) - (0.72f - ((0.22f * _e568) * _e570))), (abs(_e577) - 1f)) * 0.15f)) * ((0.35f + (0.9f * exp((-2f * dot(_e584, _e584))))) + (0.25f * clamp(-(_e590), 0f, 1f)))) * (0.85f + (0.15f * cos((_e596 * 16f))))) * (0.8f + (0.2f * cos((_e602 * 4f))))), _e559);
}
let _e610 = (*h_1);
let _e612 = (0.11f + (0.1f * _e610));
let _e613 = (*fi);
let _e615 = (*fi);
let _e617 = (_e556 + ((0.003f * _e613) * _e615));
let _e618 = (*turn_1);
let _e619 = (*h_1);
param_13 = (_e618 + (_e619 * 6f));
let _e622 = rot_f((&param_13));
let _e623 = (*e);
(*e) = (_e622 * _e623);
phi_6654_ = 1f;
phi_6653_ = 0i;
loop {
let _e626 = phi_6654_;
let _e628 = phi_6653_;
local = _e626;
if (_e628 < 5i) {
let _e630 = (*e);
let _e631 = abs(_e630);
a_1 = _e631;
let _e633 = a_1[1u];
let _e637 = a_1[0u];
let _e647 = (*e);
(*e) = (mat2x2<f32>(vec2<f32>(0.809f, 0.588f), vec2<f32>(-0.588f, 0.809f)) * _e647);
local_1 = min(_e626, min(max((_e633 - (0.03f * _e612)), (_e637 - _e612)), (length((_e631 - vec2<f32>(_e612, 0f))) - (0.09f * _e612))));
continue;
} else {
break;
}
continuing {
let _e666 = local_1;
phi_6654_ = _e666;
phi_6653_ = (_e628 + 1i);
}
}
let _e650 = (*was);
let _e653 = local;
let _e659 = (*was);
return mix(_e650, (((0.75f * smoothstep(_e617, -(_e617), _e653)) * min(1f, (0.03f / _e556))) + (0.35f * _e659)), -(_e559));
}
fn flString_f(p_5: ptr<function, vec2<f32>>, j: ptr<function, f32>, kc: ptr<function, vec3<f32>>, sig: ptr<function, f32>, glow: ptr<function, vec3<f32>>, lightOn_2: ptr<function, vec3<f32>>) {
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var phi_6655_: f32;
var phi_6656_: f32;
let _e558 = (*j);
let _e563 = flMany;
let _e565 = (mix(22f, 8f, fract(((_e558 * 0.4f) + 0.2f))) * sqrt(_e563));
let _e566 = (*j);
let _e571 = given.uOwn[6i];
let _e573 = ((0.36f - (0.13f * _e566)) + (0.3f * _e571));
let _e575 = (*p_5)[0u];
let _e577 = (*j);
let _e580 = floor(((_e575 * _e565) + (_e577 * 3.7f)));
let _e581 = (*j);
param_14 = (_e580 + (_e581 * 13f));
let _e584 = hash11_f((&param_14));
phi_6655_ = -1f;
loop {
let _e586 = phi_6655_;
if (_e586 < 1.5f) {
let _e590 = (*j);
let _e593 = ((((_e580 + _e586) + 0.5f) - (_e590 * 3.7f)) / _e565);
let _e595 = (*j);
let _e599 = (fract(((_e593 * 0.62f) + (_e595 * 0.37f))) - 0.5f);
let _e600 = (*p_5);
let _e602 = given.uTime;
let _e606 = (*j);
let _e611 = (*j);
let _e621 = (*j);
let _e628 = (_e600 - vec2<f32>((_e593 + (0.004f * sin((((_e602 * 0.6f) + (_e593 * 5f)) + _e606)))), ((_e573 + ((0.3f - (0.07f * _e611)) * ((_e599 * _e599) - 0.12f))) + (0.007f * sin((((_e602 * 0.4f) + (_e593 * 3f)) + (_e621 * 2f)))))));
let _e629 = length(_e628);
let _e630 = (0.12f / _e565);
param_15 = clamp((1f - ((_e629 * _e629) / (_e630 * _e630))), 0f, 1f);
let _e636 = flSq_f((&param_15));
let _e637 = (1.6f * _e636);
let _e640 = given.uOwn[1i];
phi_6656_ = _e637;
if (_e640 != 0f) {
param_16 = _e637;
param_17 = (((_e628 * _e565) * 0.75f) + vec2<f32>(0f, 0.1f));
let _e646 = (*j);
param_18 = _e646;
param_19 = (_e565 * 0.75f);
param_20 = _e584;
param_21 = 0f;
let _e647 = flShape_f((&param_16), (&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
phi_6656_ = _e647;
}
let _e649 = phi_6656_;
let _e650 = flRing;
let _e651 = (*sig);
let _e663 = ((_e650 * (0.35f + (1.4f * _e651))) * (0.75f + (0.25f * sin((((_e602 * 0.5f) + (_e584 * 9f)) + (_e593 * 7f))))));
let _e664 = (*kc);
let _e665 = (*kc);
let _e669 = (_e629 * _e565);
param_22 = clamp((1f - (_e669 * 0.8f)), 0f, 1f);
let _e673 = flSq_f((&param_22));
param_23 = _e673;
let _e674 = flSq_f((&param_23));
let _e676 = flDay;
let _e682 = (*glow);
(*glow) = (_e682 + ((((_e664 * _e665) * 2.6f) * _e663) * (_e649 + ((0.35f * _e674) * (1f - (0.8f * _e676))))));
let _e684 = (*kc);
let _e685 = (*kc);
let _e693 = (*lightOn_2);
(*lightOn_2) = (_e693 + ((((_e684 * _e685) * _e663) * 0.5f) * clamp((1f - (_e669 * 0.5f)), 0f, 1f)));
continue;
} else {
break;
}
continuing {
phi_6655_ = (_e586 + 1f);
}
}
let _e696 = (*p_5)[0u];
let _e698 = (*j);
let _e702 = (fract(((_e696 * 0.62f) + (_e698 * 0.37f))) - 0.5f);
let _e704 = (*p_5)[1u];
let _e708 = (*j);
let _e716 = given.uTime;
let _e718 = (*p_5)[0u];
let _e721 = (*j);
let _e728 = flRing;
let _e729 = (*kc);
let _e731 = (*kc);
let _e736 = (*glow);
(*glow) = (_e736 + ((((_e729 * _e728) * _e731) * 0.12f) * smoothstep(0.0022f, 0.0006f, abs(((((_e704 - (0.35f / _e565)) - _e573) - ((0.3f - (0.07f * _e708)) * ((_e702 * _e702) - 0.12f))) - (0.007f * sin((((_e716 * 0.4f) + (_e718 * 3f)) + (_e721 * 2f)))))))));
return;
}
fn flPatch_f(x_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
var param_24: f32;
let _e546 = (*x_1)[0u];
let _e549 = (*x_1)[1u];
let _e552 = (*k);
let _e556 = given.uTime;
param_24 = clamp((0.5f + (0.8f * sin(((((_e546 * 3.1f) + (_e549 * 2.3f)) + (_e552 * 1.9f)) + (_e556 * 0.02f))))), 0f, 1f);
let _e563 = flSq_f((&param_24));
return _e563;
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e545 = (*p_6);
param_25 = _e545;
let _e546 = hash21_f((&param_25));
let _e547 = (*p_6);
param_26 = ((_e547 + vec2(_e546)) + vec2<f32>(17.3f, 17.3f));
let _e551 = hash21_f((&param_26));
return vec2<f32>(_e546, _e551);
}
fn flFlies_f(p_7: ptr<function, vec2<f32>>, fi_1: ptr<function, f32>, n_2: ptr<function, f32>, full: ptr<function, f32>, flash: ptr<function, f32>, glow_1: ptr<function, vec3<f32>>, lightOn_3: ptr<function, vec3<f32>>) {
var h_2: vec2<f32>;
var param_27: vec2<f32>;
var ph: vec2<f32>;
var wp: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var phi_4448_: bool;
var phi_4455_: bool;
var phi_6658_: f32;
var phi_6661_: f32;
var phi_6662_: f32;
var phi_6663_: f32;
var phi_6664_: f32;
var phi_6665_: vec3<f32>;
var phi_6666_: vec3<f32>;
var phi_6667_: vec3<f32>;
var phi_6668_: vec3<f32>;
var phi_6677_: f32;
let _e569 = given.uTime;
let _e570 = (*fi_1);
let _e571 = (_e570 * 0.33333334f);
let _e574 = given.uOwn[7i];
let _e576 = (*fi_1);
let _e580 = vec2<f32>(0f, ((_e574 * _e569) * (0.012f + (0.012f * _e576))));
let _e581 = (*p_7);
let _e582 = (0.003f * _e569);
let _e583 = (*fi_1);
let _e588 = (*fi_1);
let _e593 = (*n_2);
let _e594 = ((((_e581 + vec2<f32>((_e582 * (1f + _e583)), 0f)) + vec2((_e588 * 3.1f))) + _e580) * _e593);
let _e595 = floor(_e594);
let _e597 = (*fi_1);
param_27 = (_e595 + vec2((_e597 * 23f)));
let _e601 = hash22_f((&param_27));
h_2 = _e601;
let _e603 = h_2[0u];
let _e606 = h_2[1u];
let _e609 = fract(((_e603 * 9.7f) + (_e606 * 5.3f)));
let _e610 = h_2[0u];
let _e612 = h_2[1u];
let _e615 = fract(((_e610 * 3.3f) + (_e612 * 11.1f)));
let _e617 = h_2[0u];
let _e620 = h_2[1u];
let _e624 = h_2[1u];
let _e627 = h_2[0u];
ph = vec2<f32>((((_e569 * 0.21f) * (0.6f + _e617)) + (_e620 * 50f)), (((_e569 * 0.27f) * (0.6f + _e624)) + (_e627 * 50f)));
let _e632 = ph[0u];
let _e635 = ph[1u];
let _e639 = (vec2<f32>(0.5f, 0.5f) + (vec2<f32>(sin(_e632), sin(_e635)) * 0.17f));
let _e641 = (*n_2);
let _e644 = (*fi_1);
let _e649 = (*fi_1);
wp = (((((_e595 + _e639) / vec2(_e641)) - vec2<f32>((_e582 * (1f + _e644)), 0f)) - vec2((_e649 * 3.1f))) - _e580);
let _e656 = given.uOwn[6i];
let _e658 = flSea;
let _e662 = wp[1u];
wp[1u] = (_e662 - ((0.3f * _e656) + (0.13f * _e658)));
let _e665 = floor((_e609 * 4.999f));
let _e666 = wp[1u];
param_28 = ((_e666 - mix(-0.07f, -0.2f, _e571)) / mix(0.07f, 0.3f, _e571));
let _e671 = flSq_f((&param_28));
param_29 = (1f + _e671);
let _e673 = flSq_f((&param_29));
let _e674 = (1f / _e673);
let _e675 = wp;
param_30 = _e675;
param_31 = _e665;
let _e676 = flPatch_f((&param_30), (&param_31));
let _e679 = (*full);
let _e686 = given.uOwn[2i];
let _e687 = (_e686 < 0f);
phi_4448_ = _e687;
if !(_e687) {
phi_4448_ = (_e574 != 0f);
}
let _e691 = phi_4448_;
phi_4455_ = _e691;
if !(_e691) {
let _e695 = given.uOwn[3i];
phi_4455_ = (_e695 < 0f);
}
let _e698 = phi_4455_;
phi_6658_ = step(_e615, ((_e674 * (0.2f + _e676)) * (0.5f + (0.5f * _e679))));
if _e698 {
let _e699 = wp;
let _e700 = (_e699 - vec2<f32>(0.07f, 0.27f));
param_32 = _e699;
param_33 = _e665;
let _e705 = flPatch_f((&param_32), (&param_33));
let _e709 = flVoid;
let _e715 = flGrove;
let _e719 = (*full);
phi_6658_ = smoothstep((_e615 - 0.05f), (_e615 + 0.05f), (mix(mix((_e674 * (0.2f + _e705)), 0.5f, max(abs(_e574), _e709)), ((exp(-(dot(_e700, (_e700 * vec2<f32>(20f, 42f))))) * 2.6f) + (0.06f / _e673)), _e715) * (0.6f + (0.4f * _e719))));
}
let _e725 = phi_6658_;
let _e726 = flRing;
param_34 = (0.5f + (0.5f * sin(((_e569 * (0.45f + (0.6f * _e615))) + (_e609 * 40f)))));
let _e737 = flSq_f((&param_34));
let _e740 = (_e665 < 0.5f);
if _e740 {
let _e742 = given.uDrone;
phi_6664_ = _e742;
} else {
if (_e665 < 1.5f) {
let _e745 = given.uPad;
phi_6663_ = _e745;
} else {
if (_e665 < 2.5f) {
let _e748 = given.uTexture;
phi_6662_ = _e748;
} else {
if (_e665 < 3.5f) {
let _e751 = given.uPhrase;
phi_6661_ = _e751;
} else {
let _e752 = flHit;
phi_6661_ = _e752;
}
let _e754 = phi_6661_;
phi_6662_ = _e754;
}
let _e756 = phi_6662_;
phi_6663_ = _e756;
}
let _e758 = phi_6663_;
phi_6664_ = _e758;
}
let _e760 = phi_6664_;
if _e740 {
let _e763 = given.uKind[0i];
phi_6668_ = _e763;
} else {
if (_e665 < 1.5f) {
let _e767 = given.uKind[1i];
phi_6667_ = _e767;
} else {
if (_e665 < 2.5f) {
let _e771 = given.uKind[2i];
phi_6666_ = _e771;
} else {
if (_e665 < 3.5f) {
let _e775 = given.uKind[3i];
phi_6665_ = _e775;
} else {
let _e778 = given.uKind[4i];
phi_6665_ = _e778;
}
let _e780 = phi_6665_;
phi_6666_ = _e780;
}
let _e782 = phi_6666_;
phi_6667_ = _e782;
}
let _e784 = phi_6667_;
phi_6668_ = _e784;
}
let _e786 = phi_6668_;
let _e789 = given.uOwn[1i];
let _e793 = flPure;
let _e799 = (*flash);
let _e804 = flPure;
let _e809 = (fract(_e594) - _e639);
let _e810 = length(_e809);
let _e811 = (_e571 * _e571);
let _e812 = mix(0.03f, 0.19f, _e811);
param_35 = clamp((1f - ((_e810 * _e810) / ((_e812 * _e812) * 1.6f))), 0f, 1f);
let _e819 = flSq_f((&param_35));
param_36 = _e819;
let _e820 = flSq_f((&param_36));
let _e834 = clamp((1f - (_e810 * 3.030303f)), 0f, 1f);
let _e836 = (_e834 * (_e834 * _e834));
let _e837 = mix((2.4f * _e820), (smoothstep(_e812, (_e812 * 0.72f), _e810) * (0.3f + (0.3f * clamp(((_e810 - (_e812 * 0.4f)) / (_e812 * 0.55f)), 0f, 1f)))), _e811);
phi_6677_ = _e837;
if (_e789 != 0f) {
let _e839 = h_2[0u];
param_37 = _e837;
param_38 = _e809;
let _e845 = (*fi_1);
param_39 = _e845;
let _e846 = (*n_2);
param_40 = _e846;
let _e847 = h_2[1u];
param_41 = _e847;
param_42 = ((_e569 * (0.1f + (0.2f * _e839))) * (_e609 - 0.5f));
let _e848 = flShape_f((&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
phi_6677_ = _e848;
}
let _e850 = phi_6677_;
let _e851 = (mix(vec3<f32>(0.75f, 1f, 0.25f), ((_e786 * _e786) * 2.6f), vec3((0.55f + (0.45f * _e804)))) * ((_e725 * (1f - _e726)) * ((mix((_e737 * mix(_e737, 1f, _e571)), 0.75f, (0.8f * abs(_e789))) * ((0.1f + (0.25f * _e793)) + (1.7f * _e760))) + _e799)));
let _e854 = flDay;
let _e860 = (*glow_1);
(*glow_1) = (_e860 + (_e851 * (_e850 + ((_e836 * mix(0.5f, 0.1f, _e571)) * (1f - (0.8f * _e854))))));
let _e865 = (*lightOn_3);
(*lightOn_3) = (_e865 + ((_e851 * _e836) * mix(1.6f, 0.4f, _e571)));
return;
}
fn flSeg_f(q_2: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e545 = (*q_2);
let _e546 = (*a_2);
let _e547 = (_e545 - _e546);
let _e548 = (*b);
let _e549 = (*a_2);
let _e550 = (_e548 - _e549);
return length((_e547 - (_e550 * clamp((dot(_e547, _e550) / dot(_e550, _e550)), 0f, 1f))));
}
fn flTree_f(p_8: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, tall: ptr<function, f32>, flip: ptr<function, f32>) -> f32 {
var q_3: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
let _e564 = (*p_8);
let _e565 = (*foot);
let _e567 = (*tall);
q_3 = ((_e564 - _e565) / vec2(_e567));
let _e570 = (*flip);
let _e572 = q_3[0u];
q_3[0u] = (_e572 * _e570);
let _e576 = given.uRes[1u];
let _e577 = (*tall);
let _e578 = (_e576 * _e577);
let _e579 = (1.2f / _e578);
let _e580 = q_3;
param_43 = _e580;
param_44 = vec2<f32>(0f, -0.05f);
param_45 = vec2<f32>(0.03f, 0.56f);
let _e581 = flSeg_f((&param_43), (&param_44), (&param_45));
let _e584 = q_3[1u];
let _e587 = q_3;
param_46 = _e587;
param_47 = vec2<f32>(0.02f, 0.47f);
param_48 = vec2<f32>(-0.26f, 0.72f);
let _e588 = flSeg_f((&param_46), (&param_47), (&param_48));
let _e591 = q_3;
param_49 = _e591;
param_50 = vec2<f32>(0.03f, 0.54f);
param_51 = vec2<f32>(0.3f, 0.8f);
let _e592 = flSeg_f((&param_49), (&param_50), (&param_51));
let _e595 = q_3;
param_52 = _e595;
param_53 = vec2<f32>(0.16f, 0.665f);
param_54 = vec2<f32>(0.5f, 0.68f);
let _e596 = flSeg_f((&param_52), (&param_53), (&param_54));
let _e599 = q_3;
param_55 = _e599;
param_56 = vec2<f32>(-0.1f, 0.577f);
param_57 = vec2<f32>(-0.06f, 0.68f);
let _e600 = flSeg_f((&param_55), (&param_56), (&param_57));
let _e603 = q_3;
let _e629 = (*tall);
param_58 = ((_e603 * 9f) + vec2((_e629 * 50f)));
let _e633 = noise_f((&param_58));
let _e636 = q_3;
param_59 = (_e636 * 27f);
let _e638 = noise_f((&param_59));
let _e643 = (-1.2f / _e578);
return max(smoothstep(_e579, _e643, min(min(min(min(((_e581 - 0.034f) + (0.03f * _e584)), (_e588 - 0.013f)), (_e592 - 0.013f)), (_e596 - 0.008f)), (_e600 - 0.008f))), smoothstep(_e579, _e643, (min(min(min(min((length(((_e603 - vec2<f32>(-0.28f, 0.74f)) * vec2<f32>(1f, 1.5f))) - 0.2f), (length(((_e603 - vec2<f32>(0.02f, 0.92f)) * vec2<f32>(1f, 1.5f))) - 0.25f)), (length(((_e603 - vec2<f32>(0.3f, 0.8f)) * vec2<f32>(1f, 1.5f))) - 0.2f)), (length(((_e603 - vec2<f32>(-0.06f, 0.69f)) * vec2<f32>(1f, 1.5f))) - 0.11f)), (length(((_e603 - vec2<f32>(0.5f, 0.67f)) * vec2<f32>(1f, 1.5f))) - 0.09f)) + ((0.085f * (_e633 - 0.5f)) + (0.045f * (_e638 - 0.5f))))));
}
fn flPool_f(k_1: ptr<function, vec3<f32>>, sig_1: ptr<function, f32>, lay: ptr<function, f32>, at: ptr<function, f32>) -> vec3<f32> {
var param_60: f32;
let _e547 = (*k_1);
let _e548 = (*k_1);
let _e551 = flPure;
let _e556 = (*sig_1);
let _e557 = (*lay);
let _e559 = (*at);
param_60 = clamp((0.5f + (0.9f * cos((6.2831855f * ((_e557 * 1.6f) - _e559))))), 0f, 1f);
let _e566 = flSq_f((&param_60));
return (mix(vec3<f32>(0.75f, 1f, 0.25f), ((_e547 * _e548) * 2.6f), vec3((0.7f + (0.3f * _e551)))) * (_e556 * _e566));
}
fn flFirs_f(p_9: ptr<function, vec2<f32>>, base_1: ptr<function, f32>, n_3: ptr<function, f32>, tall_1: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
let _e551 = (*p_9)[0u];
let _e552 = (*n_3);
let _e553 = (_e551 * _e552);
let _e554 = floor(_e553);
let _e555 = (*n_3);
param_61 = (_e554 + _e555);
let _e557 = hash11_f((&param_61));
let _e559 = (*p_9)[1u];
let _e560 = (*base_1);
let _e562 = (*tall_1);
let _e564 = (0.45f + (0.55f * _e557));
let _e567 = ((_e559 - _e560) / max((_e562 * _e564), 0.001f));
if ((_e567 < -0.2f) || (_e567 > 1f)) {
return step(_e567, 0f);
}
let _e572 = (*tall_1);
let _e573 = (_e572 * _e564);
param_62 = (_e554 + 7f);
let _e577 = hash11_f((&param_62));
let _e582 = (*n_3);
let _e594 = (*p_9);
param_63 = (_e594 * 180f);
let _e596 = noise_f((&param_63));
let _e602 = (*px_1);
let _e603 = (*px_1);
return max((smoothstep(_e602, -(_e603), ((abs(((fract(_e553) - 0.5f) - (0.24f * (_e577 - 0.5f)))) / _e582) - ((((((1f - _e567) * 0.17f) * _e573) * (0.62f + (0.38f * fract(((_e567 * -8f) + _e557))))) * (0.8f + (0.4f * _e596))) + (0.008f * _e573)))) * smoothstep(1f, 0.97f, _e567)), smoothstep(0.02f, -0.02f, _e567));
}
fn flPeak_f(x_2: ptr<function, f32>) -> f32 {
var param_64: f32;
var param_65: f32;
var phi_6599_: f32;
var phi_6598_: f32;
var phi_6597_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
phi_6599_ = 0.58f;
phi_6598_ = 0f;
phi_6597_ = 0i;
loop {
let _e546 = phi_6599_;
let _e548 = phi_6598_;
let _e550 = phi_6597_;
local_2 = _e548;
if (_e550 < 4i) {
let _e552 = (*x_2);
let _e553 = floor(_e552);
param_64 = (_e553 + 3f);
let _e555 = hash11_f((&param_64));
param_65 = (_e553 + 4f);
let _e557 = hash11_f((&param_65));
let _e558 = (*x_2);
let _e563 = (*x_2);
(*x_2) = ((_e563 * 2.17f) + 5.3f);
local_3 = (_e546 * 0.45f);
local_4 = (_e548 + (_e546 * mix(_e555, _e557, (_e558 - _e553))));
continue;
} else {
break;
}
continuing {
let _e572 = local_3;
phi_6599_ = _e572;
let _e575 = local_4;
phi_6598_ = _e575;
phi_6597_ = (_e550 + 1i);
}
}
let _e569 = local_2;
return _e569;
}
fn flPeaks_f(p_10: ptr<function, vec2<f32>>, base_2: ptr<function, f32>, tall_2: ptr<function, f32>, fr: ptr<function, f32>, rock: ptr<function, vec3<f32>>, air: ptr<function, vec3<f32>>, there: ptr<function, f32>) -> vec3<f32> {
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
let _e556 = (*p_10)[0u];
let _e557 = (*fr);
param_66 = ((_e556 * _e557) + 1.7f);
let _e560 = flPeak_f((&param_66));
let _e562 = (*p_10)[1u];
let _e563 = (*base_2);
let _e565 = (*tall_2);
let _e567 = ((_e562 - _e563) / max(_e565, 0.001f));
let _e568 = (*p_10)[0u];
let _e569 = (*fr);
let _e575 = (*p_10);
param_67 = (_e575 * 16f);
let _e577 = noise_f((&param_67));
param_68 = ((((_e568 * _e569) + 1.7f) + (0.1f * (_e560 - _e567))) + (0.12f * _e577));
let _e580 = flPeak_f((&param_68));
let _e581 = (*p_10)[0u];
let _e582 = (*fr);
let _e585 = (*p_10);
param_69 = (_e585 * 16f);
let _e587 = noise_f((&param_69));
param_70 = (((_e581 * _e582) + 1.82f) + (0.12f * _e587));
let _e590 = flPeak_f((&param_70));
let _e592 = smoothstep(-0.12f, 0.12f, (_e580 - _e590));
let _e594 = (*p_10);
param_71 = (_e594 * vec2<f32>(30f, 18f));
let _e596 = noise_f((&param_71));
(*there) = smoothstep(0.012f, -0.012f, (_e567 - _e560));
let _e603 = (*rock);
let _e607 = (*rock);
let _e608 = (*air);
let _e615 = (*air);
return mix(_e615, mix((_e603 * (0.5f + (0.7f * _e592))), (mix(_e607, _e608, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.55f + (0.75f * _e592))), vec3(smoothstep(0.1f, 0.2f, ((_e567 - 0.42f) + (0.25f * (_e596 - 0.5f)))))), vec3((0.2f + (0.7f * smoothstep(-0.2f, 0.7f, _e567)))));
}
fn flShaft_f(p_11: ptr<function, vec2<f32>>) -> f32 {
var param_72: vec2<f32>;
var param_73: vec2<f32>;
let _e546 = given.uTime;
let _e548 = (*p_11)[0u];
let _e551 = (*p_11)[1u];
let _e554 = ((_e548 - 0.1f) / max((1f - _e551), 0.1f));
param_72 = vec2<f32>(((_e554 * 5f) + (_e546 * 0.04f)), (_e546 * 0.06f));
let _e560 = noise_f((&param_72));
param_73 = vec2<f32>(((_e554 * 13f) - (_e546 * 0.05f)), (3f + (_e546 * 0.03f)));
let _e567 = noise_f((&param_73));
let _e569 = (*p_11)[1u];
let _e574 = (*p_11)[1u];
let _e579 = flVoid;
return mix(1f, ((0.3f + (0.8f * smoothstep(-0.65f, 0.4f, _e569))) * (0.75f + ((1.4f * (_e560 * _e567)) * smoothstep(-0.5f, 0.5f, _e574)))), _e579);
}
fn flAir_f(p_12: ptr<function, vec2<f32>>, y: ptr<function, f32>) -> vec3<f32> {
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var phi_6596_: vec3<f32>;
let _e548 = given.uOwn[5i];
let _e549 = step(0f, _e548);
let _e550 = flK1_;
let _e551 = flK0_;
let _e552 = (*y);
let _e558 = (*p_12);
let _e559 = flRing;
let _e561 = given.uVar;
let _e562 = step(_e561, 0.5f);
let _e566 = (_e558 - mix(vec2<f32>(0.27f, 0.17f), vec2<f32>(0.02f, 0.1f), vec2((_e559 * _e562))));
let _e567 = length(_e566);
let _e568 = flK3_;
let _e570 = given.uPhrase;
let _e580 = ((mix(_e550, _e551, vec3(smoothstep(0f, 0.62f, _e552))) * mix(0.3f, 2.4f, _e549)) + (((_e568 * (0.5f + (0.6f * _e570))) * exp((_e567 * -7f))) * mix(0.35f, 0.6f, _e549)));
let _e581 = flRing;
let _e585 = (_e567 * (1f - ((0.4f * _e581) * _e562)));
phi_6596_ = _e580;
if (_e585 < 0.13f) {
param_74 = ((_e566 * 22f) + vec2<f32>(3f, 3f));
let _e589 = noise_f((&param_74));
param_75 = (_e566 * 9f);
let _e592 = noise_f((&param_75));
let _e598 = flLit;
let _e599 = flVoid;
phi_6596_ = mix(_e580, (_e568 * mix((1.9f - ((0.8f * _e589) * _e592)), 3.2f, _e549)), vec3((smoothstep(0.112f, 0.108f, _e585) * smoothstep(0.9f, 1f, (_e598 - _e599)))));
}
let _e606 = phi_6596_;
return _e606;
}
fn flNight_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var sh: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var pw: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var m: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: vec3<f32>;
var param_162: vec3<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec2<f32>;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: vec2<f32>;
var param_194: vec3<f32>;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
var param_198: vec3<f32>;
var param_199: f32;
var param_200: vec2<f32>;
var param_201: vec3<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: vec3<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: vec3<f32>;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec3<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: vec3<f32>;
var phi_6679_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6681_: vec3<f32>;
var phi_6682_: vec3<f32>;
var phi_6683_: vec3<f32>;
var phi_6684_: vec3<f32>;
var phi_6697_: vec3<f32>;
var phi_6692_: f32;
var phi_6699_: vec3<f32>;
var phi_6693_: vec3<f32>;
var phi_6705_: vec3<f32>;
let _e702 = given.uTime;
let _e705 = given.uOwn[6i];
let _e706 = (0.3f * _e705);
let _e707 = (-0.04f + _e706);
let _e709 = given.uLevel;
let _e710 = smoothstep(0.3f, 1f, _e709);
let _e712 = (*p_13)[1u];
let _e713 = (_e712 - _e707);
let _e721 = (*p_13)[0u];
param_76 = ((_e721 - 0.45f) * 2f);
let _e724 = flSq_f((&param_76));
let _e728 = max(_e713, 0f);
let _e733 = (mix(mix(vec3<f32>(0.035f, 0.11f, 0.13f), vec3<f32>(0.012f, 0.035f, 0.08f), vec3(smoothstep(0f, 0.2f, _e713))), vec3<f32>(0.003f, 0.007f, 0.022f), vec3(smoothstep(0.15f, 0.55f, _e713))) + ((vec3<f32>(0.05f, 0.09f, 0.08f) * exp(-(_e724))) * exp((_e728 * -6f))));
let _e734 = flLit;
phi_6679_ = _e733;
if (_e734 > 0f) {
let _e736 = (*p_13);
param_77 = _e736;
param_78 = _e728;
let _e737 = flAir_f((&param_77), (&param_78));
let _e738 = flLit;
phi_6679_ = mix(_e733, _e737, vec3(_e738));
}
let _e742 = phi_6679_;
let _e743 = (*p_13);
let _e744 = (_e743 * 34f);
param_79 = floor(_e744);
let _e746 = hash22_f((&param_79));
sh = _e746;
let _e748 = sh[0u];
let _e759 = sh[1u];
let _e762 = sh[1u];
let _e771 = flDay;
let _e774 = flVoid;
let _e777 = (_e742 + ((((((vec3<f32>(0.7f, 0.8f, 1f) * step(0.88f, _e748)) * smoothstep(0.1f, 0f, length(((fract(_e744) - vec2<f32>(0.2f, 0.2f)) - (_e746 * 0.6f))))) * (0.3f + (0.2f * sin(((_e702 * (0.5f + _e759)) + (_e762 * 30f)))))) * smoothstep(0.12f, 0.35f, _e713)) * (1f - _e771)) * (1f - _e774)));
let _e780 = given.uOwn[3i];
let _e781 = (_e780 < 0f);
phi_6680_ = _e777;
if _e781 {
let _e782 = (*p_13);
param_80 = _e782;
let _e783 = flShaft_f((&param_80));
phi_6680_ = (_e777 * _e783);
}
let _e786 = phi_6680_;
let _e787 = (*p_13)[0u];
param_81 = vec2<f32>(_e787, _e707);
param_82 = 0.05f;
let _e789 = flAir_f((&param_81), (&param_82));
let _e790 = flLit;
let _e792 = mix(vec3<f32>(0.03f, 0.08f, 0.1f), _e789, vec3(_e790));
let _e793 = flLand;
let _e795 = flLit;
let _e797 = mix(vec3<f32>(0.002f, 0.005f, 0.007f), (_e793 * 0.2f), vec3(_e795));
let _e800 = given.uOwn[4i];
phi_6681_ = _e786;
if (_e800 < 0f) {
let _e803 = flLand;
let _e805 = flLit;
let _e808 = (*p_13);
param_83 = _e808;
param_84 = _e707;
param_85 = (-0.55f * _e800);
param_86 = 1.9f;
param_87 = mix(vec3<f32>(0.01f, 0.02f, 0.03f), (_e803 * 0.8f), vec3(_e805));
param_88 = _e792;
let _e809 = flPeaks_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
let _e810 = param_89;
phi_6681_ = mix(_e786, _e809, vec3(_e810));
}
let _e814 = phi_6681_;
let _e815 = (*p_13)[0u];
param_90 = vec2<f32>((_e815 * 2.7f), 1f);
let _e818 = noise_f((&param_90));
let _e819 = (*p_13)[0u];
param_91 = vec2<f32>((_e819 * 7f), 4f);
let _e822 = noise_f((&param_91));
let _e826 = (*p_13)[0u];
let _e837 = (*p_13)[0u];
let _e848 = (*p_13)[0u];
param_92 = vec2<f32>((_e848 * 90f), 7f);
let _e851 = noise_f((&param_92));
let _e853 = (((((_e706 + -0.004999999f) + (0.1f * _e818)) + ((0.022f * sqrt(abs(sin(((_e826 * 23f) + (5f * _e822)))))) * (0.5f + _e818))) + (0.014f * sqrt(abs(sin((((_e837 * 57f) + (9f * _e822)) + (3f * _e818))))))) + (0.008f * _e851));
let _e860 = (_e853 - ((((_e853 - _e707) * abs(_e800)) * step(_e800, 0f)) * 1.1f));
let _e862 = flLit;
let _e864 = mix(vec3<f32>(0.002f, 0.005f, 0.007f), mix(_e797, _e789, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e862));
let _e865 = (*p_13)[1u];
let _e869 = mix(_e814, _e864, vec3(smoothstep(0.004f, -0.004f, (_e865 - _e860))));
phi_6682_ = _e869;
if (_e800 > 0f) {
let _e873 = given.uRes[1u];
let _e874 = (1.2f / _e873);
let _e877 = flFir;
let _e879 = (*p_13);
param_93 = _e879;
param_94 = (_e706 + -0.02f);
param_95 = 24f;
param_96 = (0.22f * _e877);
param_97 = _e874;
let _e880 = flFirs_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
let _e884 = flFir;
let _e886 = (*p_13);
param_98 = _e886;
param_99 = (_e706 + -0.049999997f);
param_100 = 13f;
param_101 = (0.32f * _e884);
param_102 = _e874;
let _e887 = flFirs_f((&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
phi_6682_ = mix(mix(_e869, mix(_e864, _e792, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e880)), _e864, vec3(_e887));
}
let _e891 = phi_6682_;
phi_6683_ = _e891;
if _e781 {
let _e892 = flVoid;
phi_6683_ = mix(_e891, _e786, vec3(_e892));
}
let _e896 = phi_6683_;
let _e897 = (*p_13)[0u];
let _e901 = (*p_13)[1u];
param_103 = vec2<f32>(((_e897 * 1.6f) + (_e702 * 0.02f)), ((_e901 * 2.6f) - (_e702 * 0.013f)));
let _e906 = noise_f((&param_103));
let _e909 = given.uKind[0i];
param_104 = _e909;
let _e911 = given.uDrone;
param_105 = _e911;
param_106 = _e906;
param_107 = 0f;
let _e912 = flPool_f((&param_104), (&param_105), (&param_106), (&param_107));
let _e915 = given.uKind[1i];
param_108 = _e915;
let _e917 = given.uPad;
param_109 = _e917;
param_110 = _e906;
param_111 = 0.2f;
let _e918 = flPool_f((&param_108), (&param_109), (&param_110), (&param_111));
let _e922 = given.uKind[2i];
param_112 = _e922;
let _e924 = given.uTexture;
param_113 = _e924;
param_114 = _e906;
param_115 = 0.4f;
let _e925 = flPool_f((&param_112), (&param_113), (&param_114), (&param_115));
let _e929 = given.uKind[3i];
param_116 = _e929;
let _e931 = given.uPhrase;
param_117 = _e931;
param_118 = _e906;
param_119 = 0.6f;
let _e932 = flPool_f((&param_116), (&param_117), (&param_118), (&param_119));
let _e936 = given.uKind[4i];
param_120 = _e936;
let _e937 = flHit;
param_121 = _e937;
param_122 = _e906;
param_123 = 0.8f;
let _e938 = flPool_f((&param_120), (&param_121), (&param_122), (&param_123));
let _e939 = ((((_e912 + _e918) + _e925) + _e932) + _e938);
let _e943 = given.uHits;
let _e945 = clamp((_e943 * 1.3f), 0f, 1f);
let _e946 = (*p_13)[0u];
param_124 = ((_e946 - mix(-1f, 1f, (1f - _e945))) * 4.5454545f);
let _e951 = flSq_f((&param_124));
let _e956 = given.uCue;
let _e958 = (*p_13)[0u];
param_125 = ((_e958 - mix(1f, -1f, (1f - _e956))) * 2.857143f);
let _e963 = flSq_f((&param_125));
let _e967 = ((_e945 * exp(-(_e951))) + ((_e956 * 0.8f) * exp(-(_e963))));
let _e968 = flGrove;
phi_6684_ = _e896;
if (_e968 > 0f) {
let _e970 = flGrove;
let _e974 = flGrove;
let _e977 = (*p_13);
param_126 = _e977;
param_127 = vec2<f32>(0.06f, (_e707 - (0.14f * _e970)));
param_128 = ((0.56f * _e974) + 0.01f);
param_129 = 1f;
let _e978 = flTree_f((&param_126), (&param_127), (&param_128), (&param_129));
let _e979 = flGrove;
phi_6684_ = mix(_e896, _e797, vec3((_e978 * smoothstep(0.1f, 0.3f, _e979))));
}
let _e985 = phi_6684_;
let _e986 = (*p_13);
pw = _e986;
let _e987 = (*p_13)[1u];
let _e988 = (_e707 - _e987);
let _e989 = flMany;
let _e990 = flSea;
phi_6697_ = _e985;
if ((_e990 > 0f) && (_e988 > 0f)) {
let _e994 = (*p_13)[0u];
let _e998 = (vec2<f32>(_e994, 0.22f) / vec2((_e988 + 0.06f)));
param_130 = ((_e998 * vec2<f32>(1.6f, 4f)) + vec2<f32>((_e702 * 0.1f), (_e702 * -0.35f)));
let _e1005 = noise_f((&param_130));
param_131 = ((_e998 * vec2<f32>(4f, 9f)) - vec2<f32>((_e702 * 0.15f), (_e702 * 0.5f)));
let _e1011 = noise_f((&param_131));
let _e1014 = ((_e1005 + (0.5f * _e1011)) - 0.75f);
let _e1015 = (*p_13)[0u];
m = vec2<f32>((_e1015 + ((0.02f * _e1014) * clamp((_e988 * 4f), 0f, 1f))), ((_e988 * 1.25f) + ((0.06f * _e1014) * clamp((_e988 * 3f), 0f, 1f))));
let _e1029 = m[1u];
let _e1034 = m[0u];
let _e1035 = m[1u];
let _e1038 = m[1u];
param_132 = vec2<f32>(_e1034, (_e707 + _e1035));
param_133 = max(_e1038, 0f);
let _e1040 = flAir_f((&param_132), (&param_133));
let _e1041 = flLit;
let _e1044 = (mix(mix(vec3<f32>(0.03f, 0.09f, 0.11f), vec3<f32>(0.006f, 0.015f, 0.04f), vec3(smoothstep(0f, 0.4f, _e1029))), _e1040, vec3(_e1041)) * 0.8f);
let _e1048 = m[1u];
let _e1051 = flFir;
let _e1053 = m[0u];
param_134 = vec2<f32>((_e1053 * 15f), 2f);
let _e1056 = noise_f((&param_134));
let _e1066 = flSea;
let _e1069 = (*p_13);
let _e1070 = m[0u];
let _e1075 = flSea;
pw = mix(_e1069, vec2<f32>(_e1070, ((_e707 + _e988) + (0.03f * _e1014))), vec2(step(0.5f, _e1075)));
phi_6697_ = mix(_e985, (mix(_e1044, ((_e864 * 1.5f) + (_e1044 * 0.15f)), vec3(smoothstep(0.03f, -0.02f, ((_e1048 - (_e860 - _e707)) - ((0.1f * _e1051) * (0.6f + _e1056)))))) * (1f + (0.35f * _e1014))), vec3(_e1066));
}
let _e1080 = phi_6697_;
let _e1082 = pw[1u];
let _e1083 = (*p_13)[1u];
phi_6692_ = 1f;
if (_e1082 != _e1083) {
phi_6692_ = 0.65f;
}
let _e1086 = phi_6692_;
let _e1088 = pw;
param_135 = _e1088;
param_136 = 0f;
param_137 = (26f * _e989);
param_138 = _e710;
param_139 = _e967;
param_140 = vec3<f32>(0f, 0f, 0f);
param_141 = (vec3<f32>(0.01f, 0.03f, 0.035f) + (_e939 * 0.035f));
flFlies_f((&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
let _e1089 = param_140;
let _e1090 = param_141;
let _e1092 = pw;
param_142 = _e1092;
param_143 = 1f;
param_144 = (14.04f * _e989);
param_145 = _e710;
param_146 = _e967;
param_147 = _e1089;
param_148 = _e1090;
flFlies_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
let _e1093 = param_147;
let _e1094 = param_148;
let _e1096 = pw;
param_149 = _e1096;
param_150 = 2f;
param_151 = (7.58f * _e989);
param_152 = _e710;
param_153 = _e967;
param_154 = _e1093;
param_155 = _e1094;
flFlies_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
let _e1097 = param_154;
let _e1098 = param_155;
let _e1100 = pw;
param_156 = _e1100;
param_157 = 3f;
param_158 = (4.09f * _e989);
param_159 = _e710;
param_160 = _e967;
param_161 = _e1097;
param_162 = _e1098;
flFlies_f((&param_156), (&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162));
let _e1101 = param_161;
let _e1102 = param_162;
let _e1105 = given.uOwn[2i];
phi_6699_ = _e1102;
phi_6693_ = _e1101;
if (_e1105 > 0f) {
let _e1107 = pw;
param_163 = _e1107;
param_164 = 0f;
param_165 = _e909;
param_166 = _e911;
param_167 = _e1101;
param_168 = _e1102;
flString_f((&param_163), (&param_164), (&param_165), (&param_166), (&param_167), (&param_168));
let _e1108 = param_167;
let _e1109 = param_168;
let _e1110 = pw;
param_169 = _e1110;
param_170 = 1f;
param_171 = _e915;
param_172 = _e917;
param_173 = _e1108;
param_174 = _e1109;
flString_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174));
let _e1111 = param_173;
let _e1112 = param_174;
let _e1113 = pw;
param_175 = _e1113;
param_176 = 2f;
param_177 = _e922;
param_178 = _e924;
param_179 = _e1111;
param_180 = _e1112;
flString_f((&param_175), (&param_176), (&param_177), (&param_178), (&param_179), (&param_180));
let _e1114 = param_179;
let _e1115 = param_180;
let _e1116 = pw;
param_181 = _e1116;
param_182 = 3f;
param_183 = _e929;
param_184 = _e931;
param_185 = _e1114;
param_186 = _e1115;
flString_f((&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186));
let _e1117 = param_185;
let _e1118 = param_186;
phi_6699_ = _e1118;
phi_6693_ = _e1117;
}
let _e1120 = phi_6699_;
let _e1122 = phi_6693_;
phi_6705_ = _e1122;
if (_e1086 < 1f) {
phi_6705_ = (_e1122 * _e1086);
}
let _e1126 = phi_6705_;
let _e1129 = given.uRes[1u];
let _e1130 = (1.5f / _e1129);
let _e1132 = (*p_13)[0u];
let _e1137 = sin((vec2(((_e702 * 0.3f) + (_e1132 * 3f))) + vec2<f32>(0f, 2.2f)));
param_187 = _e1080;
let _e1140 = (*p_13);
param_188 = _e1140;
param_189 = 0f;
param_190 = (-0.052f + (0.292f * _e705));
param_191 = _e1120;
param_192 = _e1130;
param_193 = _e1137;
let _e1141 = flRow_f((&param_187), (&param_188), (&param_189), (&param_190), (&param_191), (&param_192), (&param_193));
param_194 = _e1141;
let _e1144 = (*p_13);
param_195 = _e1144;
param_196 = 1f;
param_197 = (-0.122f + (0.247f * _e705));
param_198 = _e1120;
param_199 = _e1130;
param_200 = _e1137;
let _e1145 = flRow_f((&param_194), (&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
param_201 = _e1145;
let _e1148 = (*p_13);
param_202 = _e1148;
param_203 = 2f;
param_204 = (-0.2185f + (0.184f * _e705));
param_205 = _e1120;
param_206 = _e1130;
param_207 = _e1137;
let _e1149 = flRow_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206), (&param_207));
param_208 = _e1149;
let _e1152 = (*p_13);
param_209 = _e1152;
param_210 = 3f;
param_211 = (-0.3284f + (0.112f * _e705));
param_212 = _e1120;
param_213 = _e1130;
param_214 = _e1137;
let _e1153 = flRow_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214));
param_215 = _e1153;
let _e1156 = (*p_13);
param_216 = _e1156;
param_217 = 4f;
param_218 = (-0.448f + (0.034f * _e705));
param_219 = _e1120;
param_220 = _e1130;
param_221 = _e1137;
let _e1157 = flRow_f((&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220), (&param_221));
let _e1159 = flLit;
let _e1164 = flVoid;
let _e1167 = (*p_13)[1u];
param_222 = (((_e1167 - _e707) + 0.03f) * 20f);
let _e1171 = flSq_f((&param_222));
let _e1175 = (_e1157 + (((mix(vec3<f32>(0.012f, 0.03f, 0.035f), (_e789 * 0.3f), vec3(_e1159)) + (_e939 * 0.07f)) * (1f - _e1164)) * exp(-(_e1171))));
let _e1176 = dot(_e1126, vec3<f32>(0.6f, 0.6f, 0.6f));
let _e1188 = flDay;
param_223 = mix((_e1175 + _e1126), mix(_e1175, ((_e1126 / vec3(max(_e1176, 0.001f))) * 2f), vec3((1f - exp((_e1176 * -2.5f))))), vec3(_e1188));
let _e1191 = (*p_13);
param_224 = _e1191;
param_225 = 0f;
param_226 = _e1120;
let _e1192 = flBlades_f((&param_223), (&param_224), (&param_225), (&param_226));
param_227 = _e1192;
let _e1193 = (*p_13);
param_228 = _e1193;
param_229 = 1f;
param_230 = _e1120;
let _e1194 = flBlades_f((&param_227), (&param_228), (&param_229), (&param_230));
return _e1194;
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e543 = (*light);
(*light) = max(_e543, vec3<f32>(0f, 0f, 0f));
let _e545 = (*light);
let _e546 = (*light);
let _e550 = (*light);
(*light) = ((_e545 * (vec3<f32>(1f, 1f, 1f) + (_e546 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e550));
let _e553 = (*light);
return pow(_e553, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn flBody_f(p_14: ptr<function, vec2<f32>>, warm: ptr<function, vec3<f32>>) -> f32 {
var param_231: f32;
var e_1: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var phi_6600_: f32;
var phi_6601_: f32;
var phi_6602_: f32;
var phi_6603_: f32;
let _e554 = flM0_;
let _e555 = (*p_14);
let _e556 = flC0_;
let _e558 = (_e554 * (_e555 - _e556));
let _e559 = flM1_;
let _e560 = (*p_14);
let _e561 = flC1_;
let _e563 = (_e559 * (_e560 - _e561));
let _e564 = flM2_;
let _e565 = (*p_14);
let _e566 = flC2_;
let _e568 = (_e564 * (_e565 - _e566));
let _e569 = flM3_;
let _e570 = (*p_14);
let _e571 = flC3_;
let _e573 = (_e569 * (_e570 - _e571));
let _e574 = flM4_;
let _e575 = (*p_14);
let _e576 = flC4_;
let _e578 = (_e574 * (_e575 - _e576));
let _e582 = (1f / (1f + (0.6f * dot(_e558, _e558))));
let _e586 = (1f / (1f + (0.6f * dot(_e563, _e563))));
let _e590 = (1f / (1f + (0.6f * dot(_e568, _e568))));
let _e594 = (1f / (1f + (0.6f * dot(_e573, _e573))));
let _e598 = (1f / (1f + (0.6f * dot(_e578, _e578))));
let _e599 = flT0_;
let _e601 = flT1_;
let _e604 = flT2_;
let _e607 = flT3_;
let _e610 = flT4_;
(*warm) = (((((_e599 * _e582) + (_e601 * _e586)) + (_e604 * _e590)) + (_e607 * _e594)) + (_e610 * _e598));
let _e613 = (*p_14);
let _e615 = ((_e613 - vec2<f32>(0f, 0.15f)) * vec2<f32>(1.2f, 3.4f));
let _e616 = flW0_;
let _e619 = flW1_;
let _e623 = flW2_;
let _e627 = flW3_;
let _e631 = flW4_;
param_231 = (1f + (0.6f * dot(_e615, _e615)));
let _e638 = flSq_f((&param_231));
let _e642 = max(((((((((_e616 * _e582) * _e582) + ((_e619 * _e586) * _e586)) + ((_e623 * _e590) * _e590)) + ((_e627 * _e594) * _e594)) + ((_e631 * _e598) * _e598)) + (0.32f / _e638)) - 0.1f), 0f);
let _e645 = given.uOwn[2i];
phi_6600_ = _e642;
if (_e645 > 0f) {
let _e647 = (*p_14);
let _e649 = ((_e647 - vec2<f32>(0.02f, 0.1f)) * vec2<f32>(1f, 1.25f));
let _e650 = length(_e649);
e_1 = (_e649 / vec2(max(_e650, 0.0001f)));
let _e655 = e_1[0u];
param_232 = (0.5f + (0.5f * _e655));
let _e658 = flSq_f((&param_232));
let _e659 = flW0_;
let _e661 = e_1[0u];
param_233 = (0.5f - (0.5f * _e661));
let _e664 = flSq_f((&param_233));
let _e665 = flW1_;
let _e669 = e_1[1u];
param_234 = (0.5f + (0.5f * _e669));
let _e672 = flSq_f((&param_234));
let _e673 = flW2_;
let _e676 = e_1[1u];
param_235 = (0.5f - (0.5f * _e676));
let _e679 = flSq_f((&param_235));
let _e680 = flW3_;
let _e687 = e_1[0u];
param_236 = ((_e650 - 0.31f) / (0.07f + (0.03f * _e687)));
let _e691 = flSq_f((&param_236));
phi_6600_ = mix(_e642, (((0.25f + (0.55f * ((((_e658 * _e659) + (_e664 * _e665)) + (_e672 * _e673)) + (_e679 * _e680)))) * 1.5f) * exp(-(_e691))), _e645);
}
let _e697 = phi_6600_;
phi_6601_ = _e697;
if (_e645 < 0f) {
param_237 = (1f + _e645);
let _e700 = flSq_f((&param_237));
phi_6601_ = (_e697 * _e700);
}
let _e703 = phi_6601_;
let _e706 = given.uOwn[7i];
phi_6602_ = _e703;
if (_e706 > 0f) {
let _e708 = (*p_14);
let _e711 = given.uTime;
param_238 = ((_e708 * 4f) + vec2((_e711 * 0.03f)));
let _e715 = noise_f((&param_238));
phi_6602_ = mix(_e703, ((0.42f * (0.6f + (0.8f * _e715))) + (0.15f * _e703)), _e706);
}
let _e723 = phi_6602_;
phi_6603_ = _e723;
if (_e706 < 0f) {
let _e726 = (*p_14)[1u];
let _e728 = clamp((_e726 + 0.36f), 0f, 1f);
let _e730 = (*p_14)[0u];
let _e734 = given.uTime;
let _e741 = flW0_;
let _e742 = flW1_;
let _e743 = (_e728 * 3f);
let _e746 = flW2_;
let _e747 = flW3_;
param_239 = (((_e730 - 0.05f) - ((0.14f * sin(((_e728 * 4f) + (_e734 * 0.1f)))) * _e728)) / ((0.025f + (0.2f * _e728)) + ((0.35f * _e728) * _e728)));
let _e762 = flSq_f((&param_239));
let _e766 = (*p_14)[1u];
phi_6603_ = mix(_e723, (((0.5f + mix(mix(_e741, _e742, clamp(_e743, 0f, 1f)), mix(_e746, _e747, clamp((_e743 - 1.6f), 0f, 1f)), clamp(((_e728 * 2f) - 0.4f), 0f, 1f))) * exp(-(_e762))) * smoothstep(0f, 0.1f, (_e766 + 0.36f))), -(_e706));
}
let _e773 = phi_6603_;
return _e773;
}
fn flGull_f(e_2: ptr<function, vec2<f32>>, flap: ptr<function, f32>) -> f32 {
let _e545 = (*e_2)[0u];
let _e546 = abs(_e545);
let _e548 = (*e_2)[1u];
let _e549 = (*flap);
let _e563 = (*e_2);
return min(max(((abs(((_e548 - (((_e549 * _e546) * (1.15f - _e546)) * 1.5f)) + 0.12f)) - (0.12f * (1f - _e546))) - 0.02f), (_e546 - 1f)), (length(((_e563 * vec2<f32>(1f, 1.7f)) + vec2<f32>(0f, 0.16f))) - 0.2f));
}
fn flSkein_f(p_15: ptr<function, vec2<f32>>, tip: ptr<function, vec2<f32>>, many: ptr<function, f32>, big: ptr<function, f32>, turn_2: ptr<function, f32>) -> f32 {
var q_4: vec2<f32>;
var param_240: vec2<f32>;
var param_241: f32;
let _e550 = (*p_15);
let _e551 = (*tip);
q_4 = (_e550 - (_e551 * vec2<f32>(1.15f, 1f)));
let _e555 = q_4[1u];
let _e556 = abs(_e555);
let _e557 = (*big);
let _e558 = (0.062f * _e557);
let _e560 = q_4[0u];
let _e563 = ((_e560 * 0.925f) + (_e556 * 0.38f));
let _e565 = q_4[0u];
let _e567 = ((_e556 * 0.925f) - (_e565 * 0.38f));
let _e571 = max(floor(((_e563 / _e558) + 0.5f)), 0f);
let _e573 = (_e563 - (_e571 * _e558));
let _e580 = q_4[1u];
let _e585 = q_4[1u];
let _e588 = (*big);
let _e589 = (0.024f * _e588);
let _e591 = given.uTime;
let _e600 = (*tip)[0u];
let _e606 = given.uRes[1u];
let _e607 = (_e606 * _e589);
let _e612 = given.uHigh;
let _e617 = (*turn_2);
param_240 = (vec2<f32>(((_e573 * 0.925f) - (_e567 * 0.38f)), (((_e573 * 0.38f) + (_e567 * 0.925f)) * select(1f, -1f, (_e580 < 0f)))) / vec2(_e589));
param_241 = ((0.45f + ((0.3f + (0.35f * _e612)) * sin(((((_e591 * 1.1f) - (_e571 * 0.9f)) + ((select(0f, 1f, (_e585 < 0f)) * 2f) * min(_e571, 1f))) + (_e600 * 9f))))) + _e617);
let _e619 = flGull_f((&param_240), (&param_241));
let _e622 = (*many);
return (smoothstep((1.2f / _e607), (-1.2f / _e607), _e619) * clamp(((2f + (8f * _e622)) - _e571), 0f, 1f));
}
fn flBirds_f(col_2: ptr<function, vec3<f32>>, p_16: ptr<function, vec2<f32>>, fi_2: ptr<function, f32>, n_4: ptr<function, f32>, cs: ptr<function, vec2<f32>>, D: ptr<function, f32>, head: ptr<function, f32>, turn_3: ptr<function, f32>, dark: ptr<function, vec3<f32>>) -> vec3<f32> {
var drift: vec2<f32>;
var h_3: vec2<f32>;
var param_242: vec2<f32>;
var dq: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: f32;
var u: vec2<f32>;
var phi_6606_: vec2<f32>;
var phi_6607_: f32;
var phi_6608_: f32;
let _e561 = given.uTime;
let _e562 = (*fi_2);
let _e564 = (*fi_2);
let _e569 = (*fi_2);
let _e574 = (*fi_2);
drift = (vec2<f32>((_e561 * (0.005f + (0.003f * _e564))), ((0.0015f * _e561) * sin((_e569 * 2f)))) + vec2((_e574 * 7.3f)));
let _e578 = (*p_16);
let _e581 = given.uOwn[2i];
phi_6606_ = _e578;
if (_e581 > 0f) {
let _e583 = flSpin;
let _e584 = (*p_16);
phi_6606_ = (_e583 * (_e584 - vec2<f32>(0.02f, 0.1f)));
}
let _e588 = phi_6606_;
let _e591 = given.uOwn[7i];
if (_e591 != 0f) {
let _e594 = (*fi_2);
let _e599 = drift[1u];
drift[1u] = (_e599 + ((_e561 * _e591) * (0.012f + (0.004f * _e594))));
}
let _e602 = (*cs)[0u];
let _e604 = (*cs)[1u];
let _e606 = (*cs)[1u];
let _e607 = (*cs)[0u];
let _e611 = drift;
let _e614 = (*n_4);
let _e615 = ((mat2x2<f32>(vec2<f32>(_e602, -(_e604)), vec2<f32>(_e606, _e607)) * (_e588 + _e611)) * _e614);
let _e618 = (*fi_2);
param_242 = (floor(_e615) + vec2((_e618 * 17f)));
let _e622 = hash22_f((&param_242));
h_3 = _e622;
let _e624 = h_3[0u];
let _e627 = h_3[1u];
let _e630 = fract(((_e624 * 9.7f) + (_e627 * 5.3f)));
let _e633 = h_3[0u];
let _e637 = h_3[1u];
let _e641 = h_3[1u];
let _e645 = h_3[0u];
let _e651 = ((vec2<f32>(0.22f, 0.22f) + (_e622 * 0.56f)) + (vec2<f32>(sin(((_e561 * (0.5f + (0.5f * _e633))) + (_e637 * 40f))), cos(((_e561 * (0.45f + (0.5f * _e641))) + (_e645 * 40f)))) * 0.14f));
let _e652 = (*D);
let _e659 = given.uOwn[0i];
let _e660 = -(_e659);
let _e672 = given.uOwn[1i];
let _e677 = (*head);
let _e678 = h_3[0u];
let _e682 = (*fi_2);
let _e686 = flTwist;
param_243 = ((((_e677 + (0.6f * (_e678 - 0.5f))) - (_e682 * 0.83f)) - 0.4f) - _e686);
let _e688 = rot_f((&param_243));
let _e689 = (fract(_e615) - mix(_e651, (vec2<f32>(0.5f, 0.5f) + ((_e651 - vec2<f32>(0.5f, 0.5f)) * 0.35f)), vec2(max(abs(_e672), _e660))));
let _e690 = (_e688 * _e689);
dq = _e690;
let _e692 = dq[1u];
let _e696 = dq[0u];
dq[0u] = (_e696 + (0.9f * abs(_e692)));
let _e699 = (_e630 * 6.2831855f);
let _e702 = (*p_16)[0u];
let _e708 = given.uHigh;
let _e712 = (0.5f + ((0.5f * sin((((_e561 * 1.6f) + _e699) + (_e702 * 5f)))) * (0.25f + (0.75f * _e708))));
let _e713 = h_3[1u];
let _e717 = (*turn_3);
let _e720 = ((0.21f * (0.7f + (0.6f * _e713))) * (1f + (0.35f * _e717)));
let _e723 = (*turn_3);
let _e727 = dq;
let _e730 = length((_e727 / vec2<f32>(_e720, (_e720 * ((0.3f + (0.45f * _e712)) + (1.3f * _e723))))));
let _e735 = max(max(_e672, 0f), (_e660 * (1f + min(_e672, 0f))));
phi_6607_ = _e730;
if (_e735 > 0f) {
let _e737 = (*head);
let _e739 = h_3[0u];
let _e743 = (*fi_2);
let _e747 = flTwist;
param_244 = (((((0.25f * _e737) + (0.6f * (_e739 - 0.5f))) - (_e743 * 0.83f)) - 0.4f) - _e747);
let _e749 = rot_f((&param_244));
let _e756 = (*turn_3);
param_245 = ((_e749 * _e689) / vec2((_e720 * 1.45f)));
param_246 = (((1.7f * _e712) - 0.35f) + _e756);
let _e758 = flGull_f((&param_245), (&param_246));
phi_6607_ = mix(_e730, (1f + (3f * _e758)), _e735);
}
let _e763 = phi_6607_;
phi_6608_ = _e763;
if (_e672 < 0f) {
u = (_e690 / vec2((_e720 * 1.05f)));
let _e771 = u[0u];
let _e777 = u[1u];
u[1u] = (_e777 + (0.12f * sin((((_e561 * 1.9f) + _e699) + (_e771 * 2.5f)))));
let _e779 = u[1u];
let _e780 = abs(_e779);
let _e781 = u[0u];
let _e782 = u[0u];
let _e788 = u[0u];
let _e792 = u[0u];
let _e796 = u[0u];
let _e802 = -(_e672);
let _e804 = (*dark);
let _e805 = flK4_;
let _e806 = (*turn_3);
let _e809 = (*head);
let _e811 = h_3[0u];
let _e819 = u[1u];
(*dark) = mix(_e804, (_e805 * (1.3f + _e806)), vec3(((_e802 * smoothstep(0.2f, 0.9f, sin((((_e809 * 2.5f) + (_e811 * 2f)) + (_e561 * 0.3f))))) * smoothstep(-0.3f, 0.3f, (_e819 + 0.15f)))));
phi_6608_ = mix(_e763, (1f + (1.6f * min(max((_e780 - (0.3f * max((1f - (_e781 * _e782)), 0f))), (abs(_e788) - 1f)), max((_e780 - (0.5f * (-0.75f - _e792))), (-1.35f - _e796))))), _e802);
}
let _e826 = phi_6608_;
let _e827 = (*n_4);
let _e830 = given.uRes[1u];
let _e832 = (_e827 / (_e830 * _e720));
let _e844 = given.uOwn[5i];
let _e846 = (*dark);
let _e847 = flK4_;
let _e857 = (*col_2);
let _e858 = (*dark);
return mix(_e857, mix(_e858, mix(vec3<f32>(0.008f, 0.008f, 0.014f), select(_e847, _e846, vec3((_e844 == 0f))), vec3(max(abs(_e844), (0.7f * max(-(_e672), 0f))))), vec3((0.3f + (_e562 * 0.14f)))), vec3((((smoothstep((1f + _e832), (1f - _e832), _e826) * min(1f, (1.4f / (1f + (_e832 * _e832))))) * smoothstep(0f, 0.12f, (((_e652 * 1.5f) - 0.06f) - (_e630 * ((0.75f + (_e562 * 0.1f)) + (1.4f * max(_e660, 0f))))))) * mix(0.6f, 0.97f, (_e562 * 0.2f)))));
}
fn flSkyAt_f(p_17: ptr<function, vec2<f32>>, horizon: ptr<function, f32>) -> vec3<f32> {
var param_247: vec2<f32>;
var param_248: f32;
var phi_6604_: vec3<f32>;
let _e547 = (*p_17)[1u];
let _e548 = (*horizon);
let _e550 = max((_e547 - _e548), 0f);
let _e560 = (*p_17);
let _e561 = (*horizon);
let _e566 = length(((_e560 - vec2<f32>(-0.38f, (_e561 - 0.03f))) * vec2<f32>(0.5f, 1f)));
let _e572 = (mix(mix(mix(vec3<f32>(0.95f, 0.4f, 0.1f), vec3<f32>(0.5f, 0.16f, 0.22f), vec3(smoothstep(0f, 0.2f, _e550))), vec3<f32>(0.13f, 0.08f, 0.24f), vec3(smoothstep(0.1f, 0.42f, _e550))), vec3<f32>(0.015f, 0.03f, 0.11f), vec3(smoothstep(0.3f, 0.8f, _e550))) + ((vec3<f32>(1f, 0.55f, 0.2f) * exp((_e566 * -4f))) * 0.75f));
let _e575 = given.uOwn[5i];
phi_6604_ = _e572;
if (_e575 != 0f) {
let _e577 = (*p_17);
param_247 = _e577;
param_248 = _e550;
let _e578 = flAir_f((&param_247), (&param_248));
phi_6604_ = mix(_e572, _e578, vec3(abs(_e575)));
}
let _e583 = phi_6604_;
return _e583;
}
fn flDense_f(p_18: ptr<function, vec2<f32>>, warm_1: ptr<function, vec3<f32>>) -> f32 {
var param_249: vec2<f32>;
var param_250: vec3<f32>;
var param_251: vec2<f32>;
let _e547 = (*p_18);
param_249 = _e547;
let _e548 = flBody_f((&param_249), (&param_250));
let _e549 = param_250;
(*warm_1) = _e549;
let _e550 = (*p_18);
let _e553 = given.uTime;
param_251 = ((_e550 * vec2<f32>(2.6f, 4.2f)) + vec2<f32>((_e553 * 0.045f), (_e553 * -0.03f)));
let _e559 = noise_f((&param_251));
let _e563 = (1f - abs(((2f * _e559) - 1f)));
let _e569 = given.uLow;
let _e572 = (*p_18)[0u];
let _e575 = (*p_18)[1u];
let _e579 = given.uTravel;
return ((_e548 * (0.45f + ((1.1f * _e563) * _e563))) * (1f + ((0.6f * _e569) * sin((((_e572 * 7f) + (_e575 * 4f)) - (_e579 * 1.3f))))));
}
fn flDusk_f(p_19: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: vec3<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var v: vec2<f32>;
var param_267: vec3<f32>;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: f32;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: f32;
var param_289: vec2<f32>;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec3<f32>;
var param_312: vec3<f32>;
var param_313: vec2<f32>;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: vec3<f32>;
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: vec2<f32>;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: vec3<f32>;
var param_349: vec3<f32>;
var param_350: f32;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: vec3<f32>;
var param_356: vec3<f32>;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: vec2<f32>;
var param_361: vec3<f32>;
var param_362: vec2<f32>;
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: f32;
var param_366: vec2<f32>;
var param_367: f32;
var tr: vec3<f32>;
var param_368: vec2<f32>;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: vec2<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: vec2<f32>;
var param_384: vec2<f32>;
var param_385: f32;
var param_386: f32;
var phi_6609_: vec3<f32>;
var phi_6620_: vec3<f32>;
var phi_6612_: f32;
var phi_2902_: bool;
var phi_6621_: f32;
var phi_6622_: vec3<f32>;
var phi_6623_: vec3<f32>;
var phi_6627_: vec3<f32>;
var phi_6625_: vec3<f32>;
var phi_6638_: vec3<f32>;
var phi_6637_: vec3<f32>;
var phi_6643_: vec3<f32>;
var phi_6641_: vec3<f32>;
var phi_6644_: vec3<f32>;
var phi_6645_: vec3<f32>;
var phi_6650_: vec3<f32>;
var phi_3753_: bool;
var phi_6648_: f32;
var phi_6652_: vec3<f32>;
let _e681 = given.uTime;
let _e684 = given.uOwn[6i];
let _e687 = (select(0.26f, 0.36f, (_e684 > 0f)) * _e684);
let _e688 = (-0.33f + _e687);
let _e689 = (*p_19);
let _e690 = flUp;
let _e693 = (_e689 - vec2<f32>(0f, (0.2f * _e690)));
let _e695 = given.uLevel;
let _e697 = (0.25f * smoothstep(0.3f, 1f, _e695));
let _e698 = (0.5f + _e697);
let _e699 = (*p_19);
param_252 = ((_e699 * 1.7f) + vec2<f32>((_e681 * 0.07f), 0f));
let _e704 = noise_f((&param_252));
let _e706 = (*p_19);
param_253 = ((_e706 * 1.7f) + vec2<f32>(9f, (_e681 * -0.06f)));
let _e712 = noise_f((&param_253));
let _e716 = (*p_19);
param_254 = ((_e716 * 5f) + vec2<f32>(0f, (_e681 * 0.1f)));
let _e721 = noise_f((&param_254));
let _e723 = (*p_19);
param_255 = ((_e723 * 5f) + vec2<f32>(5f, (_e681 * 0.09f)));
let _e728 = noise_f((&param_255));
let _e734 = given.uHits;
let _e736 = clamp((_e734 * 1.3f), 0f, 1f);
let _e740 = given.uCue;
let _e745 = (*p_19)[0u];
param_256 = ((_e745 - mix(-0.95f, 0.95f, (1f - _e736))) * 7.692308f);
let _e748 = flSq_f((&param_256));
let _e754 = (*p_19)[0u];
let _e756 = (*p_19)[1u];
param_257 = (((_e754 + (0.5f * _e756)) - mix(0.95f, -0.95f, (1f - _e740))) * 5f);
let _e761 = flSq_f((&param_257));
let _e765 = ((sqrt(_e736) * exp(-(_e748))) + ((sqrt(_e740) * 0.8f) * exp(-(_e761))));
let _e766 = (((vec2<f32>((_e704 - 0.5f), (_e712 - 0.5f)) * 0.12f) + (vec2<f32>((_e721 - 0.5f), (_e728 - 0.5f)) * 0.035f)) * 2f);
param_258 = (_e693 + _e766);
let _e768 = flDense_f((&param_258), (&param_259));
let _e769 = param_259;
let _e772 = (_e768 * (1f + (1.6f * _e765)));
let _e773 = (*p_19);
param_260 = _e773;
param_261 = _e688;
let _e774 = flSkyAt_f((&param_260), (&param_261));
let _e775 = (_e774 + _e769);
let _e776 = (*p_19)[1u];
let _e777 = (_e776 - _e688);
let _e778 = (*p_19)[0u];
let _e784 = vec2<f32>(((_e778 * 1.2f) + (_e681 * 0.008f)), ((_e777 * 7f) + 2f));
param_262 = _e784;
let _e785 = noise_f((&param_262));
param_263 = ((_e784 * 2.1f) + vec2<f32>(7f, 7f));
let _e789 = noise_f((&param_263));
param_264 = ((_e784 * 4.3f) + vec2<f32>(13f, 13f));
let _e794 = noise_f((&param_264));
let _e796 = (((0.5f * _e785) + (0.3f * _e789)) + (0.2f * _e794));
let _e798 = smoothstep(0.03f, 0.18f, _e777);
let _e805 = flVoid;
let _e808 = flVoid;
let _e809 = flLit;
let _e825 = ((mix(_e775, (_e775 * 0.5f), vec3((((smoothstep(0.5f, 0.75f, _e796) * _e798) * (1f - _e805)) * 0.8f))) + (((vec3<f32>(0.9f, 0.3f, 0.16f) * (((smoothstep(0.5f, 0.6f, _e796) * (1f - smoothstep(0.6f, 0.75f, _e796))) * _e798) * (1f - (0.8f * max(_e808, _e809))))) * 0.16f) * exp((_e777 * -2.5f)))) * _e698);
let _e828 = given.uOwn[3i];
let _e829 = (_e828 < 0f);
phi_6609_ = _e825;
if _e829 {
let _e830 = (*p_19);
param_265 = _e830;
let _e831 = flShaft_f((&param_265));
phi_6609_ = (_e825 * _e831);
}
let _e834 = phi_6609_;
let _e835 = flLand;
let _e836 = flLit;
let _e837 = (*p_19);
param_266 = ((_e837 * 1.3f) + vec2<f32>((_e681 * 0.05f), 3f));
let _e842 = noise_f((&param_266));
let _e846 = ((2.6f * (_e842 - 0.5f)) + (1.4f * _e765));
let _e848 = mix((_e834 * 0.3f), vec3<f32>(0.012f, 0.012f, 0.022f), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e849 = (_e836 > 0f);
phi_6620_ = _e848;
if _e849 {
let _e850 = flK4_;
phi_6620_ = mix(_e848, mix(_e834, _e850, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e836));
}
let _e855 = phi_6620_;
let _e858 = given.uOwn[2i];
phi_6612_ = _e846;
if (_e858 > 0f) {
let _e860 = (_e693 - vec2<f32>(0.02f, 0.1f));
v = mix(vec2<f32>(cos(_e846), sin(_e846)), ((_e860.yx * vec2<f32>(-1f, 1f)) / vec2(max(length(_e860), 0.001f))), vec2(_e858));
let _e873 = v[1u];
let _e875 = v[0u];
phi_6612_ = (atan2(_e873, (_e875 + 0.00001f)) + _e765);
}
let _e880 = phi_6612_;
let _e883 = given.uOwn[1i];
let _e884 = (_e883 < 0f);
phi_2902_ = _e884;
if !(_e884) {
let _e888 = given.uOwn[7i];
phi_2902_ = (_e888 < 0f);
}
let _e891 = phi_2902_;
phi_6621_ = _e880;
if _e891 {
phi_6621_ = (_e880 * (1f + ((0.5f * min(_e883, 0f)) * step(_e858, 0f))));
}
let _e899 = phi_6621_;
let _e907 = given.uOwn[0i];
let _e912 = flFall;
let _e922 = flMany;
param_267 = mix(_e834, _e855, vec3((((((1f - exp((_e772 * -2.4f))) * 0.85f) * (1f + (0.75f * min(_e907, 0f)))) * (1f - (0.7f * _e912))) * (1f + (0.65f * min(_e883, 0f))))));
param_268 = _e693;
param_269 = 0f;
param_270 = (250f * _e922);
param_271 = vec2<f32>(0.9211f, 0.3894f);
param_272 = _e772;
param_273 = _e899;
param_274 = _e765;
param_275 = _e855;
let _e924 = flBirds_f((&param_267), (&param_268), (&param_269), (&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275));
let _e925 = flMany;
param_276 = _e924;
param_277 = _e693;
param_278 = 1f;
param_279 = (170f * _e925);
param_280 = vec2<f32>(0.3342f, 0.9425f);
param_281 = _e772;
param_282 = _e899;
param_283 = _e765;
param_284 = _e855;
let _e927 = flBirds_f((&param_276), (&param_277), (&param_278), (&param_279), (&param_280), (&param_281), (&param_282), (&param_283), (&param_284));
let _e928 = flMany;
param_285 = _e927;
param_286 = _e693;
param_287 = 2f;
param_288 = (115.6f * _e928);
param_289 = vec2<f32>(-0.4699f, 0.8827f);
param_290 = _e772;
param_291 = _e899;
param_292 = _e765;
param_293 = _e855;
let _e930 = flBirds_f((&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291), (&param_292), (&param_293));
let _e931 = flMany;
param_294 = _e930;
param_295 = _e693;
param_296 = 3f;
param_297 = (78.6f * _e931);
param_298 = vec2<f32>(-0.9685f, 0.2489f);
param_299 = _e772;
param_300 = _e899;
param_301 = _e765;
param_302 = _e855;
let _e933 = flBirds_f((&param_294), (&param_295), (&param_296), (&param_297), (&param_298), (&param_299), (&param_300), (&param_301), (&param_302));
let _e934 = flMany;
param_303 = _e933;
param_304 = _e693;
param_305 = 4f;
param_306 = (53.5f * _e934);
param_307 = vec2<f32>(-0.8373f, -0.5467f);
param_308 = _e772;
param_309 = _e899;
param_310 = _e765;
param_311 = _e855;
let _e936 = flBirds_f((&param_303), (&param_304), (&param_305), (&param_306), (&param_307), (&param_308), (&param_309), (&param_310), (&param_311));
let _e937 = flMany;
param_312 = _e936;
param_313 = _e693;
param_314 = 5f;
param_315 = (36.3f * _e937);
param_316 = vec2<f32>(-0.1617f, -0.9868f);
param_317 = _e772;
param_318 = _e899;
param_319 = _e765;
param_320 = _e855;
let _e939 = flBirds_f((&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318), (&param_319), (&param_320));
phi_6623_ = _e939;
if (_e858 < 0f) {
let _e941 = flMany;
let _e942 = sqrt(_e941);
param_321 = _e693;
let _e945 = flC0_;
param_322 = _e945;
let _e946 = flW0_;
param_323 = _e946;
param_324 = (0.99f / _e942);
param_325 = _e765;
let _e947 = flSkein_f((&param_321), (&param_322), (&param_323), (&param_324), (&param_325));
let _e948 = flC1_;
param_326 = _e693;
param_327 = (_e948 + vec2<f32>(-0.1f, 0f));
let _e951 = flW1_;
param_328 = _e951;
param_329 = (0.67499995f / _e942);
param_330 = _e765;
let _e952 = flSkein_f((&param_326), (&param_327), (&param_328), (&param_329), (&param_330));
let _e954 = flC2_;
param_331 = _e693;
param_332 = (_e954 + vec2<f32>(0.05f, -0.05f));
let _e957 = flW2_;
param_333 = _e957;
param_334 = (0.54f / _e942);
param_335 = _e765;
let _e958 = flSkein_f((&param_331), (&param_332), (&param_333), (&param_334), (&param_335));
param_336 = _e693;
let _e961 = flC3_;
param_337 = _e961;
let _e962 = flW3_;
param_338 = _e962;
param_339 = (0.80999994f / _e942);
param_340 = _e765;
let _e963 = flSkein_f((&param_336), (&param_337), (&param_338), (&param_339), (&param_340));
if _e849 {
let _e965 = flK4_;
phi_6622_ = mix(_e855, _e965, vec3(_e836));
} else {
phi_6622_ = _e855;
}
let _e969 = phi_6622_;
phi_6623_ = mix(_e939, _e969, vec3(((clamp((((_e947 + _e952) + _e958) + _e963), 0f, 1f) * 0.95f) * (1f - smoothstep(-0.5f, 0f, _e858)))));
}
let _e978 = phi_6623_;
let _e979 = (*p_19)[0u];
param_341 = vec2<f32>(((_e979 * 2.6f) + 4f), 0.5f);
let _e983 = noise_f((&param_341));
let _e985 = (*p_19)[0u];
let _e992 = flSea;
let _e997 = (*p_19)[0u];
let _e999 = abs((_e997 + 0.38f));
let _e1005 = (mix(vec3<f32>(0.1f, 0.055f, 0.09f), vec3<f32>(0.34f, 0.15f, 0.1f), vec3(exp((_e999 * -2.2f)))) * _e698);
let _e1006 = (*p_19)[0u];
param_342 = vec2<f32>(_e1006, (_e687 + -0.27f));
param_343 = _e688;
let _e1009 = flSkyAt_f((&param_342), (&param_343));
let _e1010 = (_e1009 * _e698);
phi_6627_ = _e1005;
if _e849 {
phi_6627_ = mix(_e1005, mix(_e1010, _e835, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(_e836));
}
let _e1015 = phi_6627_;
let _e1018 = given.uOwn[4i];
phi_6625_ = _e978;
if (_e1018 < 0f) {
let _e1022 = mix(vec3<f32>(0.05f, 0.035f, 0.07f), (_e835 * 0.8f), vec3(_e836));
let _e1025 = (*p_19);
param_344 = _e1025;
param_345 = (_e687 + -0.35000002f);
param_346 = (-0.62f * _e1018);
param_347 = 1.9f;
param_348 = _e1022;
param_349 = _e1010;
let _e1026 = flPeaks_f((&param_344), (&param_345), (&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
let _e1027 = param_350;
let _e1034 = (*p_19);
param_351 = _e1034;
param_352 = (_e687 + -0.36f);
param_353 = (-0.24f * _e1018);
param_354 = 4.3f;
param_355 = (_e1022 * 0.8f);
param_356 = (_e1010 * 0.85f);
let _e1035 = flPeaks_f((&param_351), (&param_352), (&param_353), (&param_354), (&param_355), (&param_356), (&param_357));
let _e1036 = param_357;
phi_6625_ = mix(mix(_e978, _e1026, vec3(_e1027)), _e1035, vec3(_e1036));
}
let _e1040 = phi_6625_;
let _e1041 = (*p_19)[1u];
let _e1047 = (*p_19)[1u];
let _e1048 = ((_e687 + -0.358f) - _e1047);
phi_6643_ = mix(_e1040, _e1015, vec3(smoothstep(0.003f, -0.003f, (_e1041 - (_e688 + (((0.03f * _e983) + (0.004f * sin(((_e985 * 23f) + (9f * _e983))))) * (1f - (1.9f * _e992))))))));
if (_e1048 > 0f) {
let _e1050 = (*p_19)[0u];
let _e1051 = (*p_19)[1u];
let _e1053 = (_e681 * 0.7f);
let _e1061 = vec2<f32>((_e1050 + (0.003f * sin(((_e1051 * 300f) + _e1053)))), ((_e688 + (_e1048 * 3f)) + 0.03f));
param_358 = _e1061;
param_359 = _e688;
let _e1062 = flSkyAt_f((&param_358), (&param_359));
let _e1065 = flUp;
param_360 = ((_e1061 - vec2<f32>(0f, (0.2f * _e1065))) + _e766);
let _e1077 = flBody_f((&param_360), (&param_361));
let _e1083 = ((((_e1062 * _e698) * 0.75f) + ((_e769 * 0.4f) * _e698)) * mix(1f, mix(0.3f, 0.75f, max(_e836, -(min(_e858, 0f)))), (1f - exp((_e1077 * -1.3f)))));
phi_6637_ = _e1083;
if (_e828 > 0f) {
let _e1085 = (*p_19)[0u];
let _e1089 = (vec2<f32>(_e1085, 0.22f) / vec2((_e1048 + 0.035f)));
param_362 = ((_e1089 * vec2<f32>(1.6f, 5f)) + vec2<f32>((_e681 * 0.12f), (_e681 * -0.5f)));
let _e1095 = noise_f((&param_362));
param_363 = ((_e1089 * vec2<f32>(4f, 11f)) - vec2<f32>((_e681 * 0.2f), _e1053));
let _e1100 = noise_f((&param_363));
let _e1105 = given.uLow;
let _e1115 = (_e1083 * (1f + (((_e828 * (0.75f + (0.4f * _e1105))) * ((_e1095 + (0.5f * _e1100)) - 0.75f)) * exp((-0.035f / (_e1048 + 0.004f))))));
phi_6638_ = _e1115;
if _e849 {
phi_6638_ = mix(_e1115, (_e835 * (_e697 + 1.1f)), vec3((((0.45f * _e836) * _e828) * (1f - exp((_e1048 * -5f))))));
}
let _e1128 = phi_6638_;
phi_6637_ = _e1128;
}
let _e1130 = phi_6637_;
let _e1139 = (*p_19)[0u];
param_364 = vec2<f32>((_e1139 * 2.2f), 8f);
let _e1142 = noise_f((&param_364));
let _e1145 = flSea;
let _e1148 = flUp;
let _e1151 = (*p_19)[0u];
let _e1152 = (_e1151 * 240f);
param_365 = floor(_e1152);
let _e1154 = hash11_f((&param_365));
let _e1157 = (*p_19)[0u];
param_366 = vec2<f32>((_e1157 * 5f), 5f);
let _e1160 = noise_f((&param_366));
phi_6643_ = mix((_e1015 * 0.5f), mix(_e1130, mix(vec3<f32>(0.012f, 0.01f, 0.015f), (_e835 * (0.5f + (0.5f * exp((_e1048 * -4f))))), vec3(_e836)), vec3(smoothstep(-0.002f, 0.002f, (_e1048 - ((((0.05f + (0.03f * _e1142)) + (1.3f * _e1145)) + (0.4f * _e1148)) - ((0.006f + (((0.05f * _e1154) * _e1154) * _e1160)) * smoothstep(0.5f, 0.2f, abs((fract(_e1152) - 0.5f))))))))), vec3(smoothstep(0f, 0.004f, _e1048)));
}
let _e1178 = phi_6643_;
if _e849 {
phi_6641_ = mix(vec3<f32>(0.6f, 0.3f, 0.18f), (_e1010 * 1.5f), vec3(_e836));
} else {
phi_6641_ = vec3<f32>(0.6f, 0.3f, 0.18f);
}
let _e1183 = phi_6641_;
let _e1186 = (*p_19)[1u];
param_367 = (((_e1186 - _e688) + 0.015f) * 40f);
let _e1190 = flSq_f((&param_367));
let _e1194 = (_e1178 + (((_e1183 * 0.09f) * _e698) * exp(-(_e1190))));
let _e1195 = (*p_19)[0u];
if (_e1195 < -0.525f) {
phi_6645_ = vec3<f32>(-0.66f, 0.04f, 0.24f);
} else {
let _e1197 = (*p_19)[0u];
if (_e1197 < 0f) {
phi_6644_ = vec3<f32>(-0.44f, 0.035f, 0.14f);
} else {
let _e1199 = (*p_19)[0u];
phi_6644_ = select(vec3<f32>(0.66f, 0.06f, 0.34f), vec3<f32>(0.27f, 0.03f, 0.09f), vec3((_e1199 < 0.42f)));
}
let _e1204 = phi_6644_;
phi_6645_ = _e1204;
}
let _e1206 = phi_6645_;
tr = _e1206;
let _e1209 = flSea;
let _e1212 = max(((1f - abs(_e1018)) - (_e1209 * 1.2f)), 0f);
let _e1213 = flUp;
let _e1215 = tr[2u];
let _e1218 = tr[1u];
tr[1u] = (_e1218 + (_e1213 * _e1215));
let _e1222 = mix(vec3<f32>(0.01f, 0.008f, 0.013f), (_e835 * 0.2f), vec3(_e836));
phi_6650_ = _e1194;
if (_e1018 > 0f) {
let _e1224 = (*p_19)[0u];
let _e1231 = given.uRes[1u];
let _e1232 = (1.2f / _e1231);
let _e1235 = (*p_19);
param_368 = _e1235;
param_369 = (_e687 + -0.35000002f);
param_370 = 30f;
param_371 = (0.13f * _e1018);
param_372 = _e1232;
let _e1236 = flFirs_f((&param_368), (&param_369), (&param_370), (&param_371), (&param_372));
let _e1238 = (*p_19)[1u];
let _e1245 = (_e687 + -0.39000002f);
let _e1247 = (*p_19);
param_373 = _e1247;
param_374 = _e1245;
param_375 = 15f;
param_376 = (0.22f * _e1018);
param_377 = _e1232;
let _e1248 = flFirs_f((&param_373), (&param_374), (&param_375), (&param_376), (&param_377));
let _e1249 = flSea;
let _e1252 = (*p_19)[1u];
let _e1265 = (*p_19);
param_378 = _e1265;
param_379 = (_e687 + -0.46f);
param_380 = 7f;
param_381 = (((_e1018 * 0.46f) * smoothstep(0.2f, 0.75f, abs((((floor((_e1224 * 7f)) + 0.5f) * 0.14285715f) + 0.08f)))) + 0.001f);
param_382 = _e1232;
let _e1266 = flFirs_f((&param_378), (&param_379), (&param_380), (&param_381), (&param_382));
let _e1267 = flSea;
phi_6650_ = mix(mix(mix(_e1194, mix((_e1222 * 1.5f), _e1010, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((_e1236 * step((_e687 + -0.36f), _e1238)))), mix(_e1222, _e1010, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3((_e1248 * step((_e1245 - (0.03f * _e1249)), _e1252)))), _e1222, vec3((_e1266 * (1f - _e1267))));
}
let _e1273 = phi_6650_;
if (_e1212 < 0.08f) {
phi_6648_ = 0f;
} else {
let _e1276 = tr[0u];
let _e1277 = tr[1u];
let _e1281 = tr[2u];
let _e1283 = (*p_19)[0u];
let _e1284 = (_e1283 < -0.525f);
phi_3753_ = _e1284;
if !(_e1284) {
let _e1286 = (*p_19)[0u];
phi_3753_ = (_e1286 > 0.42f);
}
let _e1289 = phi_3753_;
let _e1291 = (*p_19);
param_383 = _e1291;
param_384 = vec2<f32>(_e1276, (_e688 - (_e1277 * _e1212)));
param_385 = (_e1281 * _e1212);
param_386 = select(1f, -1f, _e1289);
let _e1292 = flTree_f((&param_383), (&param_384), (&param_385), (&param_386));
phi_6648_ = _e1292;
}
let _e1294 = phi_6648_;
let _e1296 = mix(_e1273, _e1222, vec3(_e1294));
phi_6652_ = _e1296;
if _e829 {
phi_6652_ = mix(_e1296, _e978, vec3(-(_e828)));
}
let _e1301 = phi_6652_;
let _e1302 = (*p_19);
let _e1303 = (*p_19);
let _e1307 = (_e1301 * (1f - (0.35f * dot(_e1302, _e1303))));
return max(mix(vec3(dot(_e1307, vec3<f32>(0.3f, 0.55f, 0.15f))), _e1307, vec3<f32>(1.25f, 1.25f, 1.25f)), vec3<f32>(0f, 0f, 0f));
}
fn flLobe_f(home: ptr<function, vec2<f32>>, lean: ptr<function, vec2<f32>>, pa: ptr<function, vec2<f32>>, pb: ptr<function, vec2<f32>>, pc: ptr<function, vec2<f32>>, pd: ptr<function, vec2<f32>>, size: ptr<function, f32>, c_6: ptr<function, vec2<f32>>, m_1: ptr<function, mat2x2<f32>>) {
var w: vec4<f32>;
let _e552 = flCa;
let _e553 = (*pa);
let _e555 = flCb;
let _e556 = (*pb);
let _e558 = flCc;
let _e559 = (*pc);
let _e561 = flCd;
let _e562 = (*pd);
let _e564 = vec4<f32>(dot(_e552, _e553), dot(_e555, _e556), dot(_e558, _e559), dot(_e561, _e562));
w = _e564;
let _e565 = (*home);
(*c_6) = ((_e565 * 0.85f) + (vec2<f32>(0.1f, 0.05f) * _e564.xy));
let _e571 = w[2u];
let _e572 = (0.5f * _e571);
let _e575 = (1f - ((_e571 * 0.25f) * _e572));
let _e579 = (_e572 * (1f - ((_e572 * _e572) * 0.16666667f)));
let _e581 = (*lean)[0u];
let _e584 = (*lean)[1u];
let _e586 = ((_e581 * _e575) - (_e584 * _e579));
let _e587 = (*lean)[1u];
let _e589 = (*lean)[0u];
let _e591 = ((_e587 * _e575) + (_e589 * _e579));
let _e593 = w[3u];
let _e603 = (*size);
(*m_1) = ((mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, (2f + (0.6f * _e593)))) * mat2x2<f32>(vec2<f32>(_e586, -(_e591)), vec2<f32>(_e591, _e586))) * (1f / _e603));
return;
}
fn flGather_f() {
var param_387: f32;
var param_388: vec2<f32>;
var param_389: vec2<f32>;
var param_390: vec2<f32>;
var param_391: vec2<f32>;
var param_392: vec2<f32>;
var param_393: vec2<f32>;
var param_394: f32;
var param_395: vec2<f32>;
var param_396: mat2x2<f32>;
var param_397: vec2<f32>;
var param_398: vec2<f32>;
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: vec2<f32>;
var param_405: mat2x2<f32>;
var param_406: vec2<f32>;
var param_407: vec2<f32>;
var param_408: vec2<f32>;
var param_409: vec2<f32>;
var param_410: vec2<f32>;
var param_411: vec2<f32>;
var param_412: f32;
var param_413: vec2<f32>;
var param_414: mat2x2<f32>;
var param_415: vec2<f32>;
var param_416: vec2<f32>;
var param_417: vec2<f32>;
var param_418: vec2<f32>;
var param_419: vec2<f32>;
var param_420: vec2<f32>;
var param_421: f32;
var param_422: vec2<f32>;
var param_423: mat2x2<f32>;
var param_424: vec2<f32>;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: vec2<f32>;
var param_428: vec2<f32>;
var param_429: vec2<f32>;
var param_430: f32;
var param_431: vec2<f32>;
var param_432: mat2x2<f32>;
let _e590 = given.uOwn[6i];
flUp = max(_e590, 0f);
let _e594 = given.uOwn[7i];
flFall = max(_e594, 0f);
let _e598 = given.uKind[0i];
flK0_ = (_e598 * _e598);
let _e602 = given.uKind[1i];
flK1_ = (_e602 * _e602);
let _e606 = given.uKind[2i];
flK2_ = (_e606 * _e606);
let _e610 = given.uKind[3i];
flK3_ = (_e610 * _e610);
let _e614 = given.uKind[4i];
flK4_ = (_e614 * _e614);
let _e617 = given.uHits;
let _e619 = given.uCue;
flHit = clamp((_e617 + (0.6f * _e619)), 0f, 1f);
let _e625 = given.uOwn[0i];
let _e631 = given.uOwn[1i];
let _e632 = abs(_e631);
let _e635 = given.uVar;
flMany = exp2(((_e625 * select(1.7f, 0.6f, (_e625 > 0f))) - ((1.1f * _e632) * step(_e635, 0.5f))));
let _e641 = given.uTime;
let _e642 = (_e641 * 0.05f);
let _e643 = flRing;
let _e644 = (_e642 * _e643);
flTwist = (_e644 - (floor((_e644 / 6.2831855f)) * 6.2831855f));
let _e649 = flTwist;
param_387 = _e649;
let _e650 = rot_f((&param_387));
flSpin = _e650;
let _e653 = given.uOwn[3i];
flSea = max(_e653, 0f);
flVoid = max(-(_e653), 0f);
let _e659 = given.uOwn[5i];
flLit = abs(_e659);
flDay = max(_e659, 0f);
let _e664 = given.uOwn[2i];
flRing = max(_e664, 0f);
flGrove = max(-(_e664), 0f);
let _e670 = given.uOwn[4i];
flFir = max(_e670, 0f);
let _e672 = flLit;
flPure = clamp(((_e632 + _e672) + abs(_e594)), 0f, 1f);
let _e677 = flK2_;
flLand = (_e677 * select(0.22f, 0.9f, (_e659 > 0f)));
let _e682 = given.uLevel;
let _e683 = smoothstep(0.3f, 1f, _e682);
let _e684 = mix(0.3f, 0.23f, _e683);
let _e685 = (0.5f * _e683);
let _e686 = (0.75f + _e685);
let _e688 = given.uDrone;
flW0_ = ((0.12f + (1.1f * _e688)) * _e686);
let _e693 = given.uPad;
flW1_ = ((0.12f + (1.1f * _e693)) * _e686);
let _e698 = given.uTexture;
flW2_ = ((0.12f + (1.1f * _e698)) * _e686);
let _e703 = given.uPhrase;
flW3_ = ((0.12f + (1.1f * _e703)) * _e686);
flW4_ = ((0.3f + _e685) * _e686);
let _e709 = flK0_;
flT0_ = (_e709 * (0.34f * _e688));
let _e712 = flK1_;
flT1_ = (_e712 * (0.34f * _e693));
let _e715 = flK2_;
flT2_ = (_e715 * (0.34f * _e698));
let _e718 = flK3_;
flT3_ = (_e718 * (0.34f * _e703));
let _e721 = flK4_;
let _e722 = flHit;
flT4_ = (_e721 * (0.34f * _e722));
if (_e659 != 0f) {
let _e726 = flK3_;
let _e727 = flHit;
flT4_ = ((_e726 * _e727) * 0.7f);
}
let _e730 = (_e641 * 0.11f);
flCa = vec2<f32>(sin(_e730), cos(_e730));
let _e734 = (_e641 * 0.09f);
flCb = vec2<f32>(sin(_e734), cos(_e734));
let _e738 = (_e641 * 0.07f);
flCc = vec2<f32>(sin(_e738), cos(_e738));
flCd = vec2<f32>(sin(_e642), cos(_e642));
param_388 = vec2<f32>(-0.5f, 0f);
param_389 = vec2<f32>(1f, 0f);
param_390 = vec2<f32>(1f, 0f);
param_391 = vec2<f32>(0f, 1f);
param_392 = vec2<f32>(1f, 0f);
param_393 = vec2<f32>(1f, 0f);
param_394 = _e684;
flLobe_f((&param_388), (&param_389), (&param_390), (&param_391), (&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
let _e745 = param_395;
flC0_ = _e745;
let _e746 = param_396;
flM0_ = _e746;
param_397 = vec2<f32>(-0.05f, 0.2f);
param_398 = vec2<f32>(0.6216f, 0.7833f);
param_399 = vec2<f32>(-0.4161f, 0.9093f);
param_400 = vec2<f32>(-0.9636f, 0.2675f);
param_401 = vec2<f32>(-0.1288f, 0.9917f);
param_402 = vec2<f32>(0.5403f, 0.8415f);
param_403 = _e684;
flLobe_f((&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404), (&param_405));
let _e747 = param_404;
flC1_ = _e747;
let _e748 = param_405;
flM1_ = _e748;
param_406 = vec2<f32>(0.5f, 0.06f);
param_407 = vec2<f32>(-0.2272f, 0.9738f);
param_408 = vec2<f32>(-0.6536f, -0.7568f);
param_409 = vec2<f32>(-0.5155f, -0.8569f);
param_410 = vec2<f32>(-0.9668f, -0.2555f);
param_411 = vec2<f32>(-0.4161f, 0.9093f);
param_412 = _e684;
flLobe_f((&param_406), (&param_407), (&param_408), (&param_409), (&param_410), (&param_411), (&param_412), (&param_413), (&param_414));
let _e749 = param_413;
flC2_ = _e749;
let _e750 = param_414;
flM2_ = _e750;
param_415 = vec2<f32>(0.27f, 0.3f);
param_416 = vec2<f32>(-0.9041f, 0.4274f);
param_417 = vec2<f32>(0.9602f, -0.2794f);
param_418 = vec2<f32>(0.6878f, -0.7259f);
param_419 = vec2<f32>(0.378f, -0.9258f);
param_420 = vec2<f32>(-0.99f, 0.1411f);
param_421 = _e684;
flLobe_f((&param_415), (&param_416), (&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422), (&param_423));
let _e751 = param_422;
flC3_ = _e751;
let _e752 = param_423;
flM3_ = _e752;
param_424 = vec2<f32>(-0.32f, 0.3f);
param_425 = vec2<f32>(-0.8968f, -0.4425f);
param_426 = vec2<f32>(-0.1455f, 0.9894f);
param_427 = vec2<f32>(0.8835f, 0.4685f);
param_428 = vec2<f32>(0.8694f, 0.4941f);
param_429 = vec2<f32>(-0.6536f, -0.7568f);
param_430 = _e684;
flLobe_f((&param_424), (&param_425), (&param_426), (&param_427), (&param_428), (&param_429), (&param_430), (&param_431), (&param_432));
let _e753 = param_431;
flC4_ = _e753;
let _e754 = param_432;
flM4_ = _e754;
return;
}
fn render_f(p_20: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_433: vec2<f32>;
var param_434: vec3<f32>;
var param_435: vec2<f32>;
var param_436: vec3<f32>;
flGather_f();
let _e548 = given.uVar;
if (_e548 < 0.5f) {
let _e550 = (*p_20);
param_433 = _e550;
let _e551 = flDusk_f((&param_433));
param_434 = _e551;
let _e552 = screenOf_f((&param_434));
return _e552;
}
let _e553 = (*p_20);
param_435 = _e553;
let _e554 = flNight_f((&param_435));
param_436 = _e554;
let _e555 = screenOf_f((&param_436));
return _e555;
}
fn worldStand_f(p_21: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_437: f32;
var phi_6706_: f32;
let _e546 = given.uStand[0u];
param_437 = _e546;
let _e547 = rot_f((&param_437));
let _e548 = (*p_21);
(*p_21) = (_e547 * _e548);
let _e552 = given.uBend[0u];
if (_e552 > 1.5f) {
let _e554 = (6.2831855f / _e552);
let _e555 = (*p_21);
let _e556 = length(_e555);
if (_e556 > 0.00001f) {
let _e559 = (*p_21)[1u];
let _e561 = (*p_21)[0u];
phi_6706_ = atan2(_e559, _e561);
} else {
phi_6706_ = 0f;
}
let _e564 = phi_6706_;
let _e571 = abs(((_e564 - (floor((_e564 / _e554)) * _e554)) - (3.1415927f / _e552)));
(*p_21) = (vec2<f32>(cos(_e571), sin(_e571)) * _e556);
}
let _e578 = given.uBend[1u];
let _e580 = (*p_21);
let _e581 = (*p_21);
let _e586 = (*p_21);
(*p_21) = (_e586 * max(0.2f, (1f + ((0.55f * _e578) * dot(_e580, _e581)))));
let _e590 = given.uBend[2u];
let _e593 = (*p_21)[1u];
let _e596 = given.uTime;
let _e600 = (*p_21)[1u];
let _e608 = (*p_21)[0u];
let _e613 = (*p_21)[0u];
let _e622 = (*p_21);
(*p_21) = (_e622 + (vec2<f32>((sin(((_e593 * 9f) + (_e596 * 0.53f))) + (0.6f * sin(((_e600 * 21f) - (_e596 * 0.71f))))), (sin(((_e608 * 8f) - (_e596 * 0.47f))) + (0.6f * sin(((_e613 * 19f) + (_e596 * 0.67f)))))) * (0.02f * _e590)));
let _e624 = (*p_21);
let _e627 = given.uStand[3u];
let _e631 = given.uStand;
return ((_e624 / vec2(_e627)) + _e631.yz);
}
fn main_1() {
var param_438: vec2<f32>;
var param_439: vec2<f32>;
var param_440: vec3<f32>;
var param_441: vec2<f32>;
var param_442: vec3<f32>;
var param_443: f32;
var param_444: vec3<f32>;
var param_445: vec2<f32>;
var phi_6594_: vec2<f32>;
var phi_6595_: vec3<f32>;
let _e551 = gl_FragCoord_1[0u];
let _e554 = given.uRes[1u];
let _e556 = gl_FragCoord_1[1u];
let _e558 = gl_FragCoord_1;
let _e563 = vec4<f32>(_e551, (_e554 - _e556), _e558.z, _e558.w).xy;
let _e565 = given.uRes;
let _e569 = ((_e563 - (_e565 * 0.5f)) / vec2(_e554));
let _e571 = given.uSize;
let _e574 = (_e569 / vec2((0.5f + _e571)));
let _e576 = given.uWorld;
let _e577 = (_e576 > 0.5f);
phi_6594_ = _e574;
if _e577 {
param_438 = _e574;
let _e578 = worldStand_f((&param_438));
phi_6594_ = _e578;
}
let _e580 = phi_6594_;
param_439 = _e580;
let _e581 = render_f((&param_439));
let _e582 = max(_e581, vec3<f32>(0f, 0f, 0f));
phi_6595_ = _e582;
if _e577 {
param_440 = _e582;
param_441 = _e569;
let _e583 = worldColour_f((&param_440), (&param_441));
phi_6595_ = _e583;
}
let _e585 = phi_6595_;
param_442 = _e585;
let _e587 = given.uHue;
param_443 = _e587;
let _e588 = hueShift_f((&param_442), (&param_443));
param_444 = _e588;
let _e589 = grade_f((&param_444));
let _e591 = given.uTime;
param_445 = (_e563 + vec2((fract(_e591) * 91.7f)));
let _e596 = hash21_f((&param_445));
let _e601 = clamp((_e589 + vec3(((_e596 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e601.x, _e601.y, _e601.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
