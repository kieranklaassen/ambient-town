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
var<private> sgE: f32;
var<private> sgLight: vec3<f32>;
var<private> sgVeil: f32;
var<private> sgFill: f32;
var<private> sgWay: vec2<f32>;
var<private> sgQ: vec2<f32>;
var<private> sgBark: vec3<f32>;
var<private> sgOne: vec4<f32>;
var<private> sgTwo: vec4<f32>;
var<private> sgLeaf: f32;
var<private> sgLeafy: f32;
var<private> sgStalk: f32;
var<private> sgTurn: f32;
var<private> sgTint: array<vec3<f32>, 5>;
var<private> sgLv: array<f32, 5>;
var<private> sgDye: vec3<f32>;
var<private> sgB: array<f32, 66>;
var<private> sgL: vec3<f32>;
var<private> sgPx: f32;
var<private> sgSun: vec3<f32>;
var<private> sgSky: vec3<f32>;
var<private> sgPale: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e533 = (*p);
(*p) = fract((_e533 * vec2<f32>(105.354f, 406.228f)));
let _e536 = (*p);
let _e537 = (*p);
let _e540 = (*p);
(*p) = (_e540 + vec2(dot(_e536, (_e537 + vec2<f32>(47.04f, 47.04f)))));
let _e544 = (*p)[0u];
let _e546 = (*p)[1u];
return fract((_e544 * _e546));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e533 = (*c);
let _e541 = (*c)[2u];
let _e545 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e533.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e545)) * _e541);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e535 = (*c_1);
let _e540 = (*c_1);
let _e546 = (*c_1)[2u];
let _e548 = (*c_1)[1u];
let _e551 = mix(vec4<f32>(_e535.z, _e535.y, -1f, 0.6666667f), vec4<f32>(_e540.y, _e540.z, 0f, -0.33333334f), vec4(step(_e546, _e548)));
q = _e551;
let _e554 = (*c_1)[0u];
let _e559 = (*c_1)[0u];
let _e564 = q[0u];
let _e565 = (*c_1)[0u];
r = mix(vec4<f32>(_e551.x, _e551.y, _e551.w, _e554), vec4<f32>(_e559, _e551.y, _e551.z, _e551.x), vec4(step(_e564, _e565)));
let _e570 = r[0u];
let _e572 = r[3u];
let _e574 = r[1u];
let _e576 = (_e570 - min(_e572, _e574));
let _e578 = r[2u];
let _e579 = r[3u];
let _e580 = r[1u];
let _e587 = r[0u];
let _e590 = r[0u];
return vec3<f32>(abs((_e578 + ((_e579 - _e580) / ((6f * _e576) + 0.000001f)))), (_e576 / (_e587 + 0.000001f)), _e590);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7074_: bool;
let _e537 = given.uCalm;
let _e538 = (_e537 <= 0f);
phi_7074_ = _e538;
if _e538 {
let _e540 = given.uPull;
phi_7074_ = (_e540 <= 0f);
}
let _e543 = phi_7074_;
if _e543 {
let _e544 = (*c_2);
return _e544;
}
let _e545 = (*c_2);
param = _e545;
let _e546 = gradeToHsv_f((&param));
h = _e546;
let _e548 = given.uArcMid;
let _e550 = given.uArcWide;
let _e552 = h[0u];
let _e560 = h[1u];
let _e563 = h[2u];
param_1 = vec3<f32>(fract((_e548 + (_e550 * sin((6.2831855f * (_e552 - 0.32f)))))), (_e560 * 0.9f), _e563);
let _e565 = gradeToRgb_f((&param_1));
let _e566 = (*c_2);
let _e568 = given.uPull;
(*c_2) = mix(_e566, _e565, vec3(_e568));
let _e571 = (*c_2);
let _e573 = (*c_2);
(*c_2) = mix(_e573, vec3(dot(_e571, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e537));
let _e577 = min(_e537, 0.5f);
let _e578 = (*c_2);
return ((_e578 * (1f - (0.2f * _e577))) + vec3((0.024f * _e577)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e534 = (*turn);
let _e535 = (_e534 * 6.2831855f);
let _e536 = cos(_e535);
let _e537 = (*c_3);
let _e539 = (*c_3);
let _e544 = (*c_3);
return (((_e537 * _e536) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e539) * sin(_e535))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e544)) * (1f - _e536)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e533 = (*c_4);
return dot(_e533, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7678_: f32;
var phi_7679_: vec3<f32>;
var phi_7680_: f32;
let _e537 = (*c_5);
let _e541 = given.uTouch[0u];
(*c_5) = (min(_e537, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e541)));
let _e545 = (*c_5);
let _e548 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e545, vec3((1f + (select(1.1f, 0.7f, (_e548 < 0f)) * _e548)))), vec3<f32>(0f, 0f, 0f));
let _e556 = (*c_5);
param_2 = _e556;
let _e557 = worldLight_f((&param_2));
let _e560 = given.uTouch[3u];
phi_7678_ = _e557;
if (_e560 > 0f) {
let _e562 = (*c_5);
(*c_5) = max((_e562 + vec3((_e560 * (1f - (2f * min(_e557, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e570 = (*c_5);
param_3 = _e570;
let _e571 = worldLight_f((&param_3));
phi_7678_ = _e571;
}
let _e573 = phi_7678_;
let _e575 = given.uToned;
if (_e575 > 0f) {
let _e577 = clamp(_e573, 0f, 1f);
if (_e577 < 0.5f) {
let _e581 = given.uTones[0i];
let _e584 = given.uTones[1i];
phi_7679_ = mix(_e581, _e584, vec3(smoothstep(0f, 0.5f, _e577)));
} else {
let _e590 = given.uTones[1i];
let _e593 = given.uTones[2i];
phi_7679_ = mix(_e590, _e593, vec3(smoothstep(0.5f, 1f, _e577)));
}
let _e598 = phi_7679_;
let _e599 = (*c_5);
(*c_5) = mix(_e599, _e598, vec3(_e575));
}
let _e602 = (*c_5);
param_4 = _e602;
let _e603 = worldLight_f((&param_4));
let _e605 = (*c_5);
let _e608 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e603), _e605, vec3((1f + (select(1.2f, 1f, (_e608 < 0f)) * _e608)))), vec3<f32>(0f, 0f, 0f));
let _e618 = given.uMist[3u];
if (_e618 > 0f) {
let _e621 = (*p_1)[1u];
let _e623 = clamp((0.5f + _e621), 0f, 1f);
let _e625 = given.uMistFrom;
if (_e625 < 0f) {
phi_7680_ = mix(1f, (1f - _e623), -(_e625));
} else {
phi_7680_ = mix(1f, _e623, _e625);
}
let _e632 = phi_7680_;
let _e633 = (*c_5);
let _e635 = given.uMist;
(*c_5) = mix(_e633, _e635.xyz, vec3(clamp((_e618 * mix(1f, (1.4f * _e632), abs(_e625))), 0f, 1f)));
}
let _e644 = (*c_5);
let _e646 = given.uEdge;
let _e647 = (*p_1);
return (_e644 * (1f - (_e646 * smoothstep(0.3f, 1.05f, length((_e647 * vec2<f32>(0.8f, 1.1f)))))));
}
fn sgSpan_f(x: ptr<function, f32>, a: ptr<function, f32>, b: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e536 = (*x);
let _e537 = (*a);
let _e539 = (*w);
let _e543 = (*b);
let _e544 = (*x);
let _e546 = (*w);
return (clamp((((_e536 - _e537) / _e539) + 0.5f), 0f, 1f) * clamp((((_e543 - _e544) / _e546) + 0.5f), 0f, 1f));
}
fn sgRay_f(k: ptr<function, i32>, at: ptr<function, vec3<f32>>, up: ptr<function, f32>, seen: ptr<function, vec4<f32>>) -> vec3<f32> {
var r_1: vec2<f32>;
let _e538 = (*at)[0u];
let _e539 = (1.75f - _e538);
let _e540 = (*seen);
let _e543 = (*at)[1u];
let _e544 = (*up);
let _e546 = (*at)[2u];
let _e554 = (*up);
let _e557 = (*at)[2u];
let _e560 = (((_e540.yw - vec2((((_e543 + (_e544 * _e546)) - 0.3f) / _e539))) * _e539) / vec2((max((0.75f * _e554), 0.4f) * _e557)));
let _e561 = (_e560 * _e560);
let _e567 = (*seen);
let _e569 = (*at)[0u];
r_1 = ((vec2<f32>(0.15f, 0.07f) / (vec2<f32>(1f, 1f) + ((_e561 * _e561) * (vec2<f32>(1f, 1f) + _e561)))) * smoothstep(vec2<f32>(-0.03f, -0.03f), vec2<f32>(0.05f, 0.05f), (_e567.xz - vec2(_e569))));
let _e574 = (*k);
let _e576 = sgTint[_e574];
let _e577 = (*k);
let _e579 = sgLv[_e577];
let _e582 = r_1[0u];
let _e584 = r_1[1u];
return ((_e576 * _e579) * (_e582 + _e584));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e538 = (*p_2);
let _e539 = floor(_e538);
let _e540 = (*p_2);
let _e541 = fract(_e540);
f = ((_e541 * _e541) * (vec2<f32>(3f, 3f) - (_e541 * 2f)));
param_5 = _e539;
let _e546 = hash21_f((&param_5));
param_6 = (_e539 + vec2<f32>(1f, 0f));
let _e548 = hash21_f((&param_6));
let _e550 = f[0u];
param_7 = (_e539 + vec2<f32>(0f, 1f));
let _e553 = hash21_f((&param_7));
param_8 = (_e539 + vec2<f32>(1f, 1f));
let _e555 = hash21_f((&param_8));
let _e556 = f[0u];
let _e559 = f[1u];
return mix(mix(_e546, _e548, _e550), mix(_e553, _e555, _e556), _e559);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e533 = (*light);
(*light) = max(_e533, vec3<f32>(0f, 0f, 0f));
let _e535 = (*light);
let _e536 = (*light);
let _e540 = (*light);
(*light) = ((_e535 * (vec3<f32>(1f, 1f, 1f) + (_e536 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e540));
let _e543 = (*light);
return pow(_e543, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn sgPrint_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec3<f32>;
let _e535 = (*c_6);
let _e536 = (*p_3);
param_9 = (_e535 * (1.9f - (0.55f * smoothstep(0.45f, 1.1f, length((_e536 * vec2<f32>(0.85f, 1.15f)))))));
let _e543 = screenOf_f((&param_9));
return _e543;
}
fn sgGlints_f(s: ptr<function, f32>) -> f32 {
let _e534 = given.uKeys;
let _e536 = (*s);
let _e538 = (*s);
let _e541 = given.uTime;
return ((2f * _e534) * pow((0.5f + (0.5f * sin(((_e536 * 70f) + (3f * sin(((_e538 * 13f) - (_e541 * 0.4f)))))))), 14f));
}
fn sgLine_f(d: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e534 = (*d);
let _e535 = (*d);
let _e537 = (*w_1);
let _e539 = (*w_1);
let _e543 = max((1f - ((_e534 * _e535) / ((3f * _e537) * _e539))), 0f);
return ((_e543 * _e543) * _e543);
}
fn sgAdd_f(c_7: ptr<function, vec3<f32>>, light_1: ptr<function, f32>) {
let _e534 = (*c_7);
let _e535 = (*light_1);
let _e537 = sgLight;
sgLight = (_e537 + (_e534 * _e535));
let _e539 = sgVeil;
let _e540 = (*light_1);
sgVeil = max(_e539, (0.6f * min(_e540, 1f)));
return;
}
fn sgGlass_f(s_1: ptr<function, f32>) -> f32 {
let _e533 = (*s_1);
let _e535 = min(abs(_e533), 1f);
let _e536 = sgFill;
let _e537 = sgFill;
return (_e536 + ((((1f - _e537) * _e535) * _e535) * _e535));
}
fn sgDn_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e535 = (*b_1);
let _e536 = (*a_1);
let _e537 = (*x_1);
return (1f - smoothstep(_e535, _e536, _e537));
}
fn sgIn_f(d_1: ptr<function, f32>) -> f32 {
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e536 = sgE;
let _e538 = sgE;
param_10 = _e538;
param_11 = -(_e536);
let _e539 = (*d_1);
param_12 = _e539;
let _e540 = sgDn_f((&param_10), (&param_11), (&param_12));
return _e540;
}
fn sgSq_f(x_2: ptr<function, f32>) -> f32 {
let _e533 = (*x_2);
let _e534 = (*x_2);
return (_e533 * _e534);
}
fn sgLamp_f(q_1: ptr<function, vec2<f32>>) {
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec3<f32>;
var param_32: f32;
let _e554 = sgLv[4i];
let _e556 = (*q_1)[1u];
let _e557 = (*q_1);
let _e560 = (length((_e557 - vec2<f32>(0f, 0.47f))) * 7.4074073f);
let _e562 = (*q_1)[0u];
let _e563 = abs(_e562);
param_13 = ((_e556 - 0.25f) * 16.666668f);
let _e569 = sgSq_f((&param_13));
let _e574 = max(max((0.105f - (1.4f * _e556)), 0.02f), (0.085f * sqrt(max((1f - _e569), 0f))));
param_14 = (_e563 - _e574);
let _e576 = sgIn_f((&param_14));
param_15 = (_e563 / _e574);
let _e578 = sgGlass_f((&param_15));
param_16 = max((_e563 - 0.036f), (abs((_e556 - 0.53f)) - 0.18f));
let _e589 = sgIn_f((&param_16));
param_17 = ((_e560 - 1f) * 0.135f);
let _e594 = sgIn_f((&param_17));
param_18 = (abs((_e556 - 0.47f)) - 0.112f);
let _e598 = sgIn_f((&param_18));
param_19 = _e560;
param_20 = 0.7f;
let _e600 = sgLine_f((&param_19), (&param_20));
param_21 = _e563;
param_22 = (0.016f - (0.012f * clamp(((_e556 - 0.43f) * 8.333334f), 0f, 1f)));
let _e612 = sgLine_f((&param_21), (&param_22));
param_23 = (_e556 - 0.465f);
param_24 = 0.05f;
let _e614 = sgLine_f((&param_23), (&param_24));
let _e620 = sgTint[4i];
param_25 = _e620;
param_26 = ((_e554 * (((((_e576 * _e578) * step(0f, _e556)) * step(_e556, 0.355f)) + (0.15f * _e589)) + ((_e594 * _e598) * ((0.25f + (1.1f * _e600)) + (0.5f * smoothstep(0.8f, 1f, _e560)))))) * 0.75f);
sgAdd_f((&param_25), (&param_26));
let _e621 = sgTint[4i];
param_27 = _e560;
param_28 = 2f;
let _e624 = sgLine_f((&param_27), (&param_28));
let _e627 = given.uSpace;
param_29 = _e560;
param_30 = (3f + (1.5f * _e627));
let _e630 = sgLine_f((&param_29), (&param_30));
param_31 = mix(_e621, vec3<f32>(1f, 0.8f, 0.5f), vec3<f32>(0.5f, 0.5f, 0.5f));
param_32 = (_e554 * (((_e612 * _e614) * 1.6f) + (_e554 * ((0.24f * _e624) + (0.12f * _e630)))));
sgAdd_f((&param_31), (&param_32));
return;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e533 = (*a_2);
let _e534 = cos(_e533);
let _e535 = (*a_2);
let _e536 = sin(_e535);
return mat2x2<f32>(vec2<f32>(_e534, -(_e536)), vec2<f32>(_e536, _e534));
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e533 = (*x_3);
let _e535 = (clamp(_e533, 0f, 1f) * 15f);
let _e537 = i32(floor(_e535));
let _e540 = given.uBands[_e537];
let _e545 = given.uBands[min((_e537 + 1i), 15i)];
return mix(_e540, _e545, fract(_e535));
}
fn sgWires_f(phi: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
var param_33: f32;
var param_34: f32;
let _e536 = (*phi);
let _e537 = sgTurn;
let _e538 = (_e536 + _e537);
let _e540 = (_e538 * 2.8647888f);
let _e542 = floor((_e540 + 0.5f));
let _e545 = (*w_2);
param_33 = ((abs((_e540 - _e542)) * _e545) - 0.0045f);
let _e548 = sgIn_f((&param_33));
param_34 = ((_e542 - (floor((_e542 / 18f)) * 18f)) * 0.05882353f);
let _e554 = band_f((&param_34));
return (_e548 * (0.5f + (1.2f * _e554)));
}
fn sgCage_f(q_2: ptr<function, vec2<f32>>) {
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var hoops: vec3<f32>;
var param_42: f32;
var m: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var phi_7273_: f32;
var phi_7274_: f32;
let _e548 = (*q_2)[1u];
let _e551 = clamp(((_e548 - 0.48f) * 3.5714285f), 0f, 1f);
let _e554 = sqrt((1f - (_e551 * _e551)));
let _e556 = ((0.27f * _e554) + 0.012f);
let _e558 = (*q_2)[0u];
let _e560 = clamp((_e558 / _e556), -1f, 1f);
let _e561 = asin(_e560);
param_35 = (((_e560 * _e551) * 0.96f) / max(_e554, 0.12f));
let _e570 = sgSq_f((&param_35));
let _e573 = (((0.34906584f * _e556) * max(cos(_e561), 0.12f)) * inverseSqrt((1f + _e570)));
let _e574 = (*q_2)[0u];
param_36 = (abs(_e574) - 0.272f);
let _e577 = sgIn_f((&param_36));
let _e578 = (*q_2)[0u];
param_37 = (_e578 * 3.6764703f);
let _e580 = sgSq_f((&param_37));
param_38 = _e561;
param_39 = _e573;
let _e585 = sgWires_f((&param_38), (&param_39));
param_40 = (3.1415927f - _e561);
param_41 = _e573;
let _e587 = sgWires_f((&param_40), (&param_41));
hoops = abs((abs((vec3(_e548) - vec3<f32>(0.02f, 0.3f, 0.48f))) - vec3((0.018f * sqrt(max((1f - _e580), 0f))))));
let _e605 = hoops[0u];
let _e607 = hoops[1u];
let _e610 = hoops[2u];
param_42 = (min(min(_e605, _e607), _e610) - 0.005f);
let _e613 = sgIn_f((&param_42));
let _e617 = given.uPhrase;
let _e621 = given.uTime;
param_43 = ((0.1f + (0.4f * _e617)) * sin((_e621 * 1.5f)));
let _e625 = rot_f((&param_43));
let _e626 = (*q_2);
m = (_e625 * (_e626 - vec2<f32>(0f, 0.7f)));
let _e630 = m[0u];
let _e633 = m[1u];
let _e641 = m[1u];
let _e642 = m[1u];
let _e646 = m[0u];
let _e649 = m[1u];
if (_e548 < 0.83f) {
let _e656 = (*q_2);
phi_7273_ = (abs((length((_e656 - vec2<f32>(0f, 0.83f))) - 0.022f)) - 0.005f);
} else {
let _e662 = (*q_2)[0u];
phi_7273_ = (abs(_e662) - 0.004f);
}
let _e666 = phi_7273_;
let _e668 = given.uVar;
if (_e668 > 0.5f) {
phi_7274_ = (_e548 - 0.83f);
} else {
phi_7274_ = -9f;
}
let _e672 = phi_7274_;
let _e674 = (*q_2);
param_44 = min(min((length((_e674 - vec2<f32>(0f, 0.785f))) - 0.024f), max(_e666, _e672)), min(max((abs((abs(_e630) - (0.09f * clamp((_e633 * -8.333334f), 0f, 1f)))) - 0.003f), max(_e641, (-0.36f - _e642))), max((abs(_e646) - 0.115f), (abs((_e649 + 0.36f)) - 0.009f))));
let _e680 = sgIn_f((&param_44));
let _e683 = sgLv[3i];
let _e687 = sgTint[3i];
param_45 = _e687;
param_46 = ((_e683 * max(max((((max(_e585, (0.42f * _e587)) * step(abs(_e560), 0.999f)) * step(0f, _e548)) * step(_e548, 0.765f)), ((0.9f * _e577) * _e613)), _e680)) * 1.1f);
sgAdd_f((&param_45), (&param_46));
return;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e533 = (*n);
return fract((sin((_e533 * 127.1f)) * 43758.547f));
}
fn sgRow_f(q_3: ptr<function, vec2<f32>>, gap: ptr<function, f32>, grow: ptr<function, f32>, lit: ptr<function, f32>, k_1: ptr<function, i32>) -> f32 {
let _e538 = (*q_3)[0u];
let _e539 = (*grow);
let _e541 = (*gap);
let _e544 = floor((((_e538 * _e539) / _e541) + 0.5f));
let _e545 = (*grow);
let _e546 = (*q_3);
(*q_3) = (_e546 * _e545);
let _e548 = (*gap);
let _e550 = (*q_3)[0u];
(*q_3)[0u] = (_e550 - (_e544 * _e548));
let _e552 = (*grow);
let _e553 = sgE;
sgE = (_e553 * _e552);
let _e555 = (*k_1);
let _e556 = (*lit);
let _e558 = sgLv[_e555];
sgLv[_e555] = (_e558 * _e556);
return _e544;
}
fn sgCages_f(q_4: ptr<function, vec2<f32>>) {
var was: vec2<f32>;
var f_1: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: i32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var phi_7277_: f32;
let _e545 = given.uOwn[7i];
if (_e545 < 0f) {
phi_7277_ = 1f;
loop {
let _e548 = phi_7277_;
if (_e548 < 3.5f) {
let _e550 = sgE;
let _e552 = sgLv[3i];
was = vec2<f32>(_e550, _e552);
let _e554 = (*q_4);
let _e559 = (_e554 + vec2<f32>((0.31f * _e548), ((0.22f * _e548) - 0.5f)));
f_1 = _e559;
param_47 = _e559;
param_48 = (0.95f / max(-(_e545), 0.05f));
param_49 = (0.75f + (0.35f * _e548));
param_50 = ((1.15f - (0.25f * _e548)) * clamp((-2.5f * _e545), 0f, 1f));
param_51 = 3i;
let _e570 = sgRow_f((&param_47), (&param_48), (&param_49), (&param_50), (&param_51));
let _e571 = param_47;
f_1 = _e571;
param_52 = (_e570 + (9f * _e548));
let _e574 = hash11_f((&param_52));
let _e576 = given.uVar;
let _e583 = f_1[1u];
f_1[1u] = (_e583 + (select(1f, 0.35f, (_e576 > 0.5f)) * (0.8f - (1.4f * _e574))));
let _e585 = (2f * _e574);
let _e586 = sgTurn;
sgTurn = (_e586 + _e585);
let _e588 = f_1;
param_53 = _e588;
sgCage_f((&param_53));
let _e589 = sgTurn;
sgTurn = (_e589 - _e585);
let _e592 = was[0u];
sgE = _e592;
let _e594 = was[1u];
sgLv[3i] = _e594;
continue;
} else {
break;
}
continuing {
phi_7277_ = (_e548 + 1f);
}
}
}
let _e596 = (*q_4);
param_54 = _e596;
sgCage_f((&param_54));
return;
}
fn sgPetals_f(q_5: ptr<function, vec2<f32>>) {
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: f32;
let _e543 = (*q_5)[0u];
let _e545 = floor((_e543 * 5.882353f));
param_55 = (_e545 + 40f);
let _e547 = hash11_f((&param_55));
let _e549 = (*q_5)[1u];
let _e552 = ((5f * _e549) + (9f * _e547));
let _e553 = (*q_5)[0u];
let _e560 = (*q_5)[1u];
let _e563 = given.uTime;
param_56 = _e552;
let _e575 = rot_f((&param_56));
param_57 = (length(((_e575 * vec2<f32>(((_e553 - ((_e545 + 0.5f) * 0.17f)) - (0.04f * sin(_e552))), ((fract((((_e560 * 1.25f) + fract((_e563 * (0.05f + (0.03f * _e547))))) + (_e547 * 9.7f))) - 0.5f) * 0.8f))) / vec2<f32>(1f, (0.2f + (0.4f * abs(sin((2f * _e552)))))))) - 0.028f);
let _e586 = sgIn_f((&param_57));
let _e587 = (*q_5)[1u];
param_58 = _e587;
param_59 = -0.7f;
param_60 = 0.9f;
param_61 = 0.4f;
let _e588 = sgSpan_f((&param_58), (&param_59), (&param_60), (&param_61));
let _e590 = (*q_5)[0u];
let _e595 = sgLv[2i];
let _e599 = sgTint[2i];
param_62 = _e599;
param_63 = ((_e595 * ((_e586 * _e588) * step(abs(_e590), 1.4f))) * 0.9f);
sgAdd_f((&param_62), (&param_63));
return;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_64: vec2<f32>;
var param_65: vec2<f32>;
let _e535 = (*p_4);
param_64 = _e535;
let _e536 = hash21_f((&param_64));
let _e537 = (*p_4);
param_65 = ((_e537 + vec2(_e536)) + vec2<f32>(17.3f, 17.3f));
let _e541 = hash21_f((&param_65));
return vec2<f32>(_e536, _e541);
}
fn sgFlorets_f(g: ptr<function, vec2<f32>>, v: ptr<function, f32>, lamp: ptr<function, f32>, flower: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_66: vec2<f32>;
var f_2: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
let _e545 = (*g);
param_66 = floor(_e545);
let _e547 = hash22_f((&param_66));
h_1 = _e547;
let _e548 = (*g);
let _e553 = ((fract(_e548) - vec2<f32>(0.5f, 0.5f)) - ((_e547 - vec2<f32>(0.5f, 0.5f)) * 0.36f));
f_2 = _e553;
let _e554 = length(_e553);
let _e555 = sgE;
let _e560 = f_2[1u];
let _e562 = f_2[0u];
let _e567 = h_1[0u];
param_67 = (_e555 * 26f);
param_68 = (_e555 * -26f);
param_69 = ((_e554 - 0.32f) - (0.16f * cos(((4f * atan2(_e560, (_e562 + 0.0001f))) + (_e567 * 6f)))));
let _e573 = sgDn_f((&param_67), (&param_68), (&param_69));
let _e574 = (*v);
let _e576 = h_1[0u];
param_70 = 0.95f;
param_71 = 0.85f;
param_72 = (abs(_e574) - (0.4f * _e576));
let _e579 = sgDn_f((&param_70), (&param_71), (&param_72));
let _e581 = (*flower);
let _e586 = h_1[1u];
let _e590 = (*lamp);
(*flower) = mix(_e581, (((0.3f + (0.7f * smoothstep(0.02f, 0.22f, _e554))) * (0.5f + (0.6f * _e586))) * _e590), (_e573 * _e579));
return;
}
fn sgLilac_f(q_6: ptr<function, vec2<f32>>) {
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
var head: vec4<f32>;
var param_85: f32;
var ax: vec2<f32>;
var m_1: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: f32;
var phi_7256_: f32;
var phi_7253_: f32;
var phi_1545_: bool;
var phi_1553_: bool;
var phi_1681_: bool;
var phi_1688_: bool;
var local: f32;
var phi_7258_: f32;
var phi_7257_: f32;
var local_1: f32;
var local_2: f32;
let _e566 = (*q_6)[1u];
param_73 = _e566;
param_74 = 0.2f;
param_75 = 0.26f;
param_76 = 0.06f;
let _e567 = sgSpan_f((&param_73), (&param_74), (&param_75), (&param_76));
param_77 = 0.03f;
param_78 = 0f;
let _e570 = (*q_6)[1u];
param_79 = _e570;
let _e571 = sgDn_f((&param_77), (&param_78), (&param_79));
let _e573 = ((0.1f - (0.026f * _e567)) - (0.03f * _e571));
let _e575 = (*q_6)[0u];
let _e576 = (_e575 / _e573);
let _e577 = (*q_6)[1u];
let _e579 = (_e576 * _e576);
let _e584 = ((_e577 - 0.16f) + (0.018f * sqrt(max((1f - _e579), 0f))));
let _e585 = (*q_6)[0u];
let _e588 = (*q_6)[1u];
param_80 = max((abs(_e585) - _e573), (abs((_e588 - 0.14f)) - 0.14f));
let _e593 = sgIn_f((&param_80));
param_81 = min(_e579, 1f);
let _e595 = sgSq_f((&param_81));
let _e598 = sgE;
param_82 = _e584;
param_83 = (0.004f + _e598);
let _e600 = sgLine_f((&param_82), (&param_83));
param_84 = _e584;
let _e603 = sgIn_f((&param_84));
head = vec4<f32>(0f, 9f, -9f, 0f);
phi_7256_ = (_e593 * (((0.12f + (0.9f * _e595)) + (0.6f * _e600)) + (0.15f * _e603)));
phi_7253_ = 0f;
loop {
let _e608 = phi_7256_;
let _e610 = phi_7253_;
local = _e608;
local_2 = _e608;
let _e611 = (_e610 < 7f);
phi_1545_ = _e611;
if _e611 {
let _e612 = (*q_6)[0u];
phi_1545_ = (abs(_e612) < 0.6f);
}
let _e616 = phi_1545_;
phi_1553_ = _e616;
if _e616 {
let _e617 = (*q_6)[1u];
phi_1553_ = (abs((_e617 - 0.4f)) < 0.5f);
}
let _e622 = phi_1553_;
if _e622 {
let _e625 = sgTurn;
let _e626 = (((_e610 * 2.4f) + 0.5f) + _e625);
let _e627 = sin(_e626);
let _e628 = (*q_6)[1u];
let _e631 = clamp(((_e628 - 0.02f) * 2.5f), 0f, 1f);
let _e632 = (*q_6)[0u];
param_85 = (abs((_e632 - (_e627 * (((0.24f * _e631) * _e631) - 0.04f)))) - 0.006f);
let _e640 = sgIn_f((&param_85));
let _e642 = (*q_6)[1u];
let _e645 = (*q_6)[1u];
let _e651 = given.uTime;
let _e658 = normalize(vec2<f32>(((0.75f * _e627) + (0.02f * sin(((_e651 * 0.23f) + _e610)))), 0.8f));
ax = _e658;
let _e659 = (*q_6);
let _e661 = cos(_e626);
let _e668 = (_e659 - vec2<f32>((0.12f * _e627), ((0.4f - (0.05f * _e661)) - (0.06f * abs(_e627)))));
m_1 = _e668;
let _e674 = (dot(_e668, _e658) / (0.37f + (0.05f * sin((_e610 * 4.1f)))));
let _e676 = m_1[0u];
let _e678 = ax[1u];
let _e681 = m_1[1u];
let _e683 = ax[0u];
let _e696 = (((_e676 * _e678) - (_e681 * _e683)) / (((0.1f * sqrt(clamp(((_e674 + 0.07f) * 4f), 0f, 1f))) * sqrt(max((1.05f - _e674), 0f))) + 0.004f));
let _e697 = abs(_e696);
let _e700 = (_e661 - (3f * step(1f, _e697)));
let _e701 = (_e697 < 1.3f);
local_1 = max(_e608, (((0.5f * _e640) * step(0.02f, _e642)) * step(_e645, 0.45f)));
phi_1681_ = _e701;
if _e701 {
phi_1681_ = (abs((_e674 - 0.5f)) < 0.56f);
}
let _e706 = phi_1681_;
phi_1688_ = _e706;
if _e706 {
let _e708 = head[2u];
phi_1688_ = (_e700 > _e708);
}
let _e711 = phi_1688_;
if _e711 {
head = vec4<f32>(_e674, _e696, _e700, _e610);
}
continue;
} else {
break;
}
continuing {
let _e778 = local_1;
phi_7256_ = _e778;
phi_7253_ = (_e610 + 1f);
}
}
let _e715 = head[1u];
phi_7258_ = 0f;
let _e788 = local_2;
phi_7257_ = _e788;
if (_e715 < 2f) {
let _e717 = head[1u];
let _e720 = asin(clamp((_e717 * 0.8f), -0.99f, 0.99f));
let _e726 = head[2u];
let _e730 = ((0.66f + (0.5f * sin((_e720 + 0.8f)))) * (0.8f + (0.25f * max(_e726, -1f))));
let _e731 = sgTurn;
let _e735 = head[0u];
let _e740 = head[3u];
let _e743 = ((vec2<f32>((_e720 + (2f * _e731)), (_e735 * 4.8f)) * 1.5f) + vec2((_e740 * 5.3f)));
let _e745 = head[1u];
param_86 = 1f;
param_87 = 0.8f;
param_88 = abs(_e745);
let _e747 = sgDn_f((&param_86), (&param_87), (&param_88));
let _e750 = local;
param_89 = 0.4f;
let _e752 = rot_f((&param_89));
param_90 = (((_e752 * _e743) * 1.15f) + vec2<f32>(3.7f, 3.7f));
let _e757 = head[1u];
param_91 = _e757;
param_92 = (0.75f * _e730);
param_93 = ((0.2f * _e730) * _e747);
sgFlorets_f((&param_90), (&param_91), (&param_92), (&param_93));
let _e758 = param_93;
param_94 = _e743;
let _e759 = head[1u];
param_95 = _e759;
param_96 = _e730;
param_97 = _e758;
sgFlorets_f((&param_94), (&param_95), (&param_96), (&param_97));
let _e760 = param_97;
phi_7258_ = _e760;
phi_7257_ = (_e750 * 0.4f);
}
let _e762 = phi_7258_;
let _e764 = phi_7257_;
let _e766 = sgLv[1i];
let _e770 = sgTint[1i];
param_98 = _e770;
param_99 = ((_e766 * _e764) * 0.8f);
sgAdd_f((&param_98), (&param_99));
let _e771 = sgTint[1i];
let _e773 = sgLv[1i];
param_100 = mix(_e771, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f));
param_101 = ((_e773 * _e762) * 1.6f);
sgAdd_f((&param_100), (&param_101));
return;
}
fn sgRing_f(r_2: ptr<function, f32>, a_3: ptr<function, f32>, n_1: ptr<function, f32>, lit_1: ptr<function, f32>) {
var m_2: vec2<f32>;
var param_102: f32;
var param_103: f32;
let _e539 = (*a_3);
let _e541 = (*n_1);
let _e544 = floor((((_e539 * 0.15915494f) * _e541) + 0.5f));
let _e546 = sgOne[3u];
let _e548 = (*n_1);
let _e555 = (*n_1);
let _e558 = fract((((_e546 * 0.618f) + ((_e544 - (floor((_e544 / _e548)) * _e548)) * 0.37f)) + (_e555 * 0.71f)));
let _e560 = (*n_1);
let _e562 = (*a_3);
(*a_3) = (_e562 - ((_e544 * 6.2831855f) / _e560));
let _e564 = (*r_2);
let _e565 = (*a_3);
let _e567 = (*a_3);
let _e571 = (*n_1);
m_2 = ((vec2<f32>(cos(_e565), sin(_e567)) * _e564) - vec2<f32>((((0.04f * _e571) - 0.14f) + (0.03f * _e558)), (0.03f * (_e558 - 0.5f))));
let _e581 = m_2[0u];
let _e584 = sgLeaf;
let _e588 = (_e581 / ((0.034f + (0.026f * _e558)) * (0.5f + (0.5f * _e584))));
let _e590 = m_2[1u];
let _e592 = sgLeaf;
param_102 = (abs(_e590) - (((0.022f * _e592) * (0.5f + (0.7f * _e558))) * (1f - (_e588 * _e588))));
let _e601 = sgIn_f((&param_102));
let _e605 = sgLeafy;
let _e609 = m_2[1u];
let _e615 = (*lit_1);
sgLeafy = max(_e605, ((((_e601 * step(abs(_e588), 1f)) * (0.3f + (0.75f * _e558))) * (0.65f + (0.35f * smoothstep(0f, 0.008f, abs(_e609))))) * _e615));
let _e618 = sgStalk;
let _e619 = m_2[1u];
let _e621 = sgE;
param_103 = (abs(_e619) - (0.5f * _e621));
let _e624 = sgIn_f((&param_103));
let _e626 = m_2[0u];
let _e629 = m_2[0u];
sgStalk = max(_e618, (((0.4f * _e624) * step(_e626, 0f)) * step(-0.07f, _e629)));
return;
}
fn sgOff_f(dir: ptr<function, vec3<f32>>, from_: ptr<function, vec3<f32>>, turned: ptr<function, f32>, len: ptr<function, f32>, wide: ptr<function, f32>) -> vec3<f32> {
let _e537 = sgWay;
sgWay = (mat2x2<f32>(vec2<f32>(-0.62f, 0.785f), vec2<f32>(-0.785f, -0.62f)) * _e537);
let _e539 = (*dir);
let _e540 = (*turned);
let _e542 = sgWay[0u];
let _e545 = given.uOwn[7i];
let _e548 = (*len);
let _e554 = sgWay[1u];
(*dir) = normalize((_e539 + (vec3<f32>(_e542, (0.1f - ((3f * max(_e545, 0f)) * max((0.62f - _e548), 0f))), _e554) * _e540)));
let _e559 = (*from_);
let _e560 = (*dir);
let _e561 = (*len);
let _e563 = sgWay[1u];
let _e567 = (_e559 + ((_e560 * _e561) * (0.97f + (0.17f * _e563))));
let _e568 = sgQ;
let _e569 = (*from_);
let _e571 = (_e568 - _e569.xy);
let _e573 = (*from_);
let _e575 = (_e567.xy - _e573.xy);
let _e580 = clamp((dot(_e571, _e575) / (dot(_e575, _e575) + 0.00001f)), 0f, 1f);
let _e581 = (*wide);
let _e584 = (_e581 * (1f - (0.45f * _e580)));
let _e587 = length((_e571 - (_e575 * _e580)));
let _e588 = (_e587 - _e584);
let _e590 = sgBark[0u];
if (_e588 < _e590) {
sgBark = vec3<f32>(_e588, _e587, _e584);
}
return _e567;
}
fn sgTwig_f(dir_1: ptr<function, vec3<f32>>, from_1: ptr<function, vec3<f32>>, turned_1: ptr<function, f32>, id: ptr<function, f32>) {
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
let _e541 = sgQ;
let _e542 = (*id);
let _e546 = (*dir_1);
param_104 = _e546;
let _e547 = (*from_1);
param_105 = _e547;
let _e548 = (*turned_1);
param_106 = _e548;
param_107 = 0.36f;
param_108 = 0.013f;
let _e549 = sgOff_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
let _e550 = param_104;
(*dir_1) = _e550;
let _e555 = (vec4<f32>(_e541.x, _e541.y, 0f, _e542) - vec4<f32>(_e549.x, _e549.y, _e549.z, 0f));
let _e556 = _e555.xy;
let _e557 = dot(_e556, _e556);
let _e558 = sgOne;
let _e560 = sgOne;
if (_e557 < dot(_e558.xy, _e560.xy)) {
let _e564 = sgOne;
sgTwo = _e564;
sgOne = _e555;
} else {
let _e565 = sgTwo;
let _e567 = sgTwo;
if (_e557 < dot(_e565.xy, _e567.xy)) {
sgTwo = _e555;
}
}
return;
}
fn sgTree_f(q_7: ptr<function, vec2<f32>>) {
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: f32;
var phi_882_: bool;
var phi_7250_: vec3<f32>;
var phi_7251_: f32;
var phi_7252_: i32;
let _e577 = (*q_7)[0u];
let _e581 = given.uOwn[7i];
let _e582 = max(_e581, 0f);
let _e585 = (abs(_e577) < (1.35f + (0.2f * _e582)));
phi_882_ = _e585;
if _e585 {
let _e587 = (*q_7)[1u];
phi_882_ = (abs(((_e587 - 1.7f) + (0.55f * _e582))) < (1f + (0.5f * _e582)));
}
let _e596 = phi_882_;
let _e598 = (*q_7)[1u];
let _e603 = (*q_7)[1u];
let _e608 = (*q_7)[1u];
let _e612 = (*q_7)[0u];
let _e618 = (*q_7);
(*q_7) = (_e618 + vec2<f32>((((0.05f * sin(((2.3f * _e598) + 0.7f))) + (0.02f * sin((6.1f * _e603)))) * clamp((2f * _e608), 0f, 1f)), (0.03f * sin(((5.3f * _e612) + 1f)))));
let _e620 = (*q_7);
sgQ = _e620;
sgTwo = vec4<f32>(9f, 9f, 9f, 9f);
sgOne = vec4<f32>(9f, 9f, 9f, 9f);
sgStalk = 0f;
sgLeafy = 0f;
let _e621 = (*q_7)[1u];
let _e624 = (*q_7)[1u];
let _e629 = (*q_7)[0u];
let _e635 = ((0.085f - (0.03f * _e621)) + ((0.09f * exp((-5f * max(_e624, 0f)))) * (1f + (0.4f * sin((70f * _e629))))));
let _e636 = (*q_7)[0u];
let _e637 = (*q_7)[1u];
let _e640 = abs((_e636 - (0.03f * _e637)));
let _e641 = (*q_7)[1u];
if (_e641 > 0.95f) {
phi_7250_ = vec3<f32>(9f, 9f, 0f);
} else {
phi_7250_ = vec3<f32>((_e640 - _e635), _e640, _e635);
}
let _e646 = phi_7250_;
sgBark = _e646;
phi_7251_ = 0f;
loop {
let _e648 = phi_7251_;
if ((_e648 < 9f) && _e596) {
let _e652 = floor((_e648 * 0.33333334f));
let _e653 = sgTurn;
let _e655 = (_e653 + (2.24f * _e652));
sgWay = vec2<f32>(cos(_e655), sin(_e655));
param_109 = vec3<f32>(0f, 1f, 0f);
param_110 = vec3<f32>(0.03f, 0.93f, 0f);
param_111 = 0.8f;
param_112 = 0.66f;
param_113 = 0.05f;
let _e659 = sgOff_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
let _e660 = param_109;
param_114 = (2.24f * _e648);
let _e662 = rot_f((&param_114));
let _e663 = sgWay;
sgWay = (_e662 * _e663);
param_115 = _e660;
param_116 = _e659;
param_117 = select(0.8f, 0.3f, (_e648 == (3f * _e652)));
param_118 = 0.5f;
param_119 = 0.028f;
let _e668 = sgOff_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
let _e669 = param_115;
param_120 = _e669;
param_121 = _e668;
param_122 = 0.3f;
param_123 = _e648;
sgTwig_f((&param_120), (&param_121), (&param_122), (&param_123));
param_124 = _e669;
param_125 = _e668;
param_126 = 0.8f;
param_127 = (_e648 + 9f);
sgTwig_f((&param_124), (&param_125), (&param_126), (&param_127));
param_128 = _e669;
param_129 = _e668;
param_130 = 0.8f;
param_131 = (_e648 + 18f);
sgTwig_f((&param_128), (&param_129), (&param_130), (&param_131));
continue;
} else {
break;
}
continuing {
phi_7251_ = (_e648 + 1f);
}
}
phi_7252_ = 0i;
loop {
let _e674 = phi_7252_;
if ((_e674 < 2i) && _e596) {
let _e677 = sgOne;
let _e679 = length(_e677.xy);
let _e681 = sgOne[1u];
let _e683 = sgOne[0u];
let _e687 = sgOne[3u];
let _e691 = given.uTime;
let _e693 = sgOne[3u];
let _e697 = ((atan2(_e681, (_e683 + 0.00001f)) + (_e687 * 1.7f)) + (0.1f * sin(((_e691 * 0.3f) + _e693))));
let _e698 = sgOne[3u];
param_132 = (_e698 * 0.037037037f);
let _e700 = band_f((&param_132));
let _e704 = sgOne[2u];
let _e707 = ((0.35f + (1.5f * _e700)) * (0.8f - (0.45f * _e704)));
param_133 = _e679;
param_134 = _e697;
param_135 = 5f;
param_136 = _e707;
sgRing_f((&param_133), (&param_134), (&param_135), (&param_136));
param_137 = _e679;
param_138 = (_e697 + 0.5f);
param_139 = 7f;
param_140 = _e707;
sgRing_f((&param_137), (&param_138), (&param_139), (&param_140));
param_141 = _e679;
param_142 = (_e697 + 1f);
param_143 = 9f;
param_144 = _e707;
sgRing_f((&param_141), (&param_142), (&param_143), (&param_144));
let _e710 = sgTwo;
sgOne = _e710;
continue;
} else {
break;
}
continuing {
phi_7252_ = (_e674 + 1i);
}
}
let _e713 = sgBark[2u];
let _e714 = sgE;
let _e716 = max(_e713, (0.6f * _e714));
let _e718 = sgBark[1u];
param_145 = (_e718 - _e716);
let _e720 = sgIn_f((&param_145));
let _e721 = sgBark[1u];
param_146 = (_e721 / _e716);
let _e723 = sgGlass_f((&param_146));
let _e724 = sgBark[2u];
let _e725 = sgE;
let _e731 = sgBark[2u];
let _e732 = sgE;
let _e737 = (*q_7)[1u];
let _e739 = (*q_7)[0u];
let _e741 = (*q_7)[1u];
let _e745 = (*q_7)[1u];
param_147 = vec2<f32>(((_e739 * 34f) + sin((_e741 * 5f))), (_e745 * 4f));
let _e748 = noise_f((&param_147));
let _e751 = sgBark[2u];
let _e756 = sgStalk;
let _e759 = sgLv[0i];
let _e763 = sgTint[0i];
param_148 = _e763;
param_149 = ((_e759 * max((((_e720 * mix(1f, _e723, clamp(((_e724 / _e725) - 1f), 0f, 1f))) * min(1f, (0.35f + (_e731 / _e732)))) * (smoothstep(-0.04f, 0.03f, _e737) * mix(1f, (0.5f + (0.9f * _e748)), smoothstep(0.04f, 0.06f, _e751)))), _e756)) * 0.85f);
sgAdd_f((&param_148), (&param_149));
let _e764 = sgTint[0i];
let _e766 = sgLv[0i];
let _e767 = sgLeafy;
param_150 = mix(_e764, vec3<f32>(1f, 0.97f, 0.9f), vec3<f32>(0.35f, 0.35f, 0.35f));
param_151 = ((_e766 * _e767) * 0.8f);
sgAdd_f((&param_150), (&param_151));
return;
}
fn sgWood_f(q_8: ptr<function, vec2<f32>>) {
var was_1: vec3<f32>;
var f_3: vec2<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: i32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: i32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
let _e556 = given.uOwn[7i];
if (_e556 > 0f) {
let _e558 = sgTurn;
let _e559 = sgE;
let _e561 = sgLv[0i];
was_1 = vec3<f32>(_e558, _e559, _e561);
let _e563 = (*q_8);
let _e564 = (_e563 - vec2<f32>(1f, 0.45f));
f_3 = _e564;
let _e565 = max(_e556, 0.05f);
let _e566 = (2.6f / _e565);
let _e568 = was_1[0u];
param_152 = _e564;
param_153 = _e566;
param_154 = 1.5f;
param_155 = (0.32f * clamp((2.5f * _e556), 0f, 1f));
param_156 = 0i;
let _e573 = sgRow_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
let _e574 = param_152;
f_3 = _e574;
sgTurn = ((_e568 + 2f) + (1.7f * _e573));
let _e577 = (1.3f / _e565);
let _e578 = (_e577 - 0.2f);
let _e580 = f_3[0u];
param_157 = _e577;
param_158 = _e578;
param_159 = abs(_e580);
let _e582 = sgDn_f((&param_157), (&param_158), (&param_159));
let _e583 = sgLv[0i];
sgLv[0i] = (_e583 * _e582);
let _e585 = f_3;
param_160 = _e585;
sgTree_f((&param_160));
let _e587 = was_1[2u];
sgLv[0i] = _e587;
let _e589 = was_1[1u];
sgE = _e589;
let _e590 = was_1[0u];
let _e591 = (*q_8);
param_161 = _e591;
param_162 = _e566;
param_163 = 1f;
param_164 = 1f;
param_165 = 0i;
let _e592 = sgRow_f((&param_161), (&param_162), (&param_163), (&param_164), (&param_165));
let _e593 = param_161;
(*q_8) = _e593;
sgTurn = (_e590 + (1.3f * _e592));
let _e597 = (*q_8)[0u];
param_166 = _e577;
param_167 = _e578;
param_168 = abs(_e597);
let _e599 = sgDn_f((&param_166), (&param_167), (&param_168));
let _e600 = sgLv[0i];
sgLv[0i] = (_e600 * _e599);
let _e602 = (*q_8);
param_169 = _e602;
sgTree_f((&param_169));
let _e603 = was_1[0u];
sgTurn = _e603;
let _e604 = was_1[2u];
sgLv[0i] = _e604;
return;
}
let _e605 = (*q_8);
param_170 = _e605;
sgTree_f((&param_170));
return;
}
fn sgBulb_f(v_1: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, bright: ptr<function, f32>) -> vec3<f32> {
let _e535 = (*v_1);
let _e536 = (*v_1);
let _e537 = dot(_e535, _e536);
let _e539 = (*bright);
let _e541 = (*n_2);
let _e542 = (*v_1);
return (((vec3<f32>(1f, 0.93f, 0.78f) * _e539) * clamp((0.1f + (dot(_e541, _e542) * inverseSqrt((_e537 + 0.0001f)))), 0f, 1f)) / vec3((_e537 + 0.0201f)));
}
fn sgBy_f(low: ptr<function, vec3<f32>>, mid: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>, q_9: ptr<function, f32>) -> vec3<f32> {
var phi_7249_: vec3<f32>;
let _e536 = (*q_9);
if (_e536 < 0f) {
let _e538 = (*mid);
let _e539 = (*low);
let _e540 = (*q_9);
phi_7249_ = mix(_e538, _e539, vec3(-(_e540)));
} else {
let _e544 = (*mid);
let _e545 = (*high);
let _e546 = (*q_9);
phi_7249_ = mix(_e544, _e545, vec3(_e546));
}
let _e550 = phi_7249_;
return _e550;
}
fn sgPaper_f(at_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var b_2: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var phi_7278_: f32;
var phi_7279_: vec3<f32>;
let _e547 = (*at_1)[1u];
let _e548 = sgE;
let _e550 = (*at_1)[0u];
let _e553 = (fract((_e550 * 1.2820513f)) - 0.5f);
let _e554 = (*at_1)[0u];
let _e559 = (abs((fract((_e554 * 2.7777777f)) - 0.5f)) - 0.25f);
b_2 = (abs(vec2<f32>((_e553 * 0.78f), (_e547 - 0.52f))) - vec2<f32>(0.31f, 0.25f));
let _e566 = b_2[0u];
let _e568 = b_2[1u];
let _e571 = (0.016f + _e548);
param_171 = (max(_e566, _e568) - 0.01f);
param_172 = _e571;
let _e572 = sgLine_f((&param_171), (&param_172));
let _e573 = b_2[0u];
let _e574 = b_2[1u];
if (_e573 > _e574) {
phi_7278_ = sign(_e553);
} else {
phi_7278_ = sign((0.52f - _e547));
}
let _e580 = phi_7278_;
param_173 = (_e547 - 0.965f);
param_174 = _e571;
let _e586 = sgLine_f((&param_173), (&param_174));
param_175 = (_e547 - 0.915f);
param_176 = (0.02f + _e548);
let _e591 = sgLine_f((&param_175), (&param_176));
param_177 = _e559;
param_178 = (0.012f + (_e548 * 2f));
let _e604 = sgLine_f((&param_177), (&param_178));
param_179 = (_e547 - 2.9f);
param_180 = (0.018f + _e548);
let _e613 = sgLine_f((&param_179), (&param_180));
param_181 = (_e547 - 2.94f);
param_182 = (0.015f + _e548);
let _e618 = sgLine_f((&param_181), (&param_182));
let _e622 = sgDye;
if (_e547 < 1f) {
phi_7279_ = (vec3<f32>(0.5f, 0.39f, 0.29f) * ((1f + (_e572 * ((0.65f * _e580) - 0.15f))) * ((1f + (0.9f * _e586)) - (0.6f * _e591))));
} else {
phi_7279_ = vec3((((1f - (0.17f * clamp((0.5f + (_e559 / (0.01f + (_e548 * 3f)))), 0f, 1f))) * (1f - (0.3f * _e604))) * (((1f - (0.3f * smoothstep(2.2f, 4f, _e547))) - (0.5f * _e613)) + (0.4f * _e618))));
}
let _e627 = phi_7279_;
return (_e622 * _e627);
}
fn sgBox_f(ro: ptr<function, vec3<f32>>, inv: ptr<function, vec3<f32>>, half: ptr<function, vec3<f32>>) -> vec2<f32> {
var a_4: vec3<f32>;
var b_3: vec3<f32>;
let _e537 = (*inv);
let _e539 = (*ro);
let _e540 = (-(_e537) * _e539);
let _e541 = (*inv);
let _e543 = (*half);
let _e544 = (abs(_e541) * _e543);
a_4 = (_e540 - _e544);
b_3 = (_e540 + _e544);
let _e548 = a_4[0u];
let _e550 = a_4[1u];
let _e553 = a_4[2u];
let _e556 = b_3[0u];
let _e558 = b_3[1u];
let _e561 = b_3[2u];
return vec2<f32>(max(max(_e548, _e550), _e553), min(min(_e556, _e558), _e561));
}
fn sgPast_f(q_10: ptr<function, vec3<f32>>, inv_1: ptr<function, vec3<f32>>, half_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> vec2<f32> {
var b_4: vec2<f32>;
var param_183: vec3<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: f32;
let _e541 = (*q_10);
param_183 = _e541;
let _e542 = (*inv_1);
param_184 = _e542;
let _e543 = (*half_1);
param_185 = _e543;
let _e544 = sgBox_f((&param_183), (&param_184), (&param_185));
b_4 = _e544;
let _e546 = b_4[1u];
let _e548 = b_4[0u];
let _e551 = (*soft);
let _e554 = (*soft);
let _e556 = (*q_10);
let _e558 = (*half_1);
param_186 = (1f + ((0.18f / _e554) * length(max((abs(_e556) - _e558), vec3<f32>(0f, 0f, 0f)))));
let _e564 = sgSq_f((&param_186));
return (vec2<f32>(1f, 1f) - vec2<f32>(clamp(((_e546 - max(_e548, 0f)) / _e551), 0f, 1f), (0.55f / _e564)));
}
fn sgSlab_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e533 = (*rd);
let _e534 = (*rd);
return (vec3<f32>(1f, 1f, 1f) / (_e533 + ((step(vec3<f32>(0f, 0f, 0f), _e534) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.0002f)));
}
fn sgRoom_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, under: ptr<function, bool>, power: ptr<function, f32>) -> vec3<f32> {
var inv_2: vec3<f32>;
var param_187: vec3<f32>;
var n_3: vec3<f32>;
var b_5: vec2<f32>;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var b_6: vec2<f32>;
var param_191: vec3<f32>;
var param_192: vec3<f32>;
var param_193: vec3<f32>;
var b_7: vec2<f32>;
var param_194: vec3<f32>;
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var b_8: vec2<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var b_9: vec2<f32>;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var b_10: vec2<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var b_11: vec2<f32>;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var b_12: vec2<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var b_13: vec2<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var b_14: vec2<f32>;
var param_215: vec3<f32>;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var b_15: vec2<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var pos: vec3<f32>;
var rim: vec3<f32>;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var a_5: vec3<f32>;
var param_221: vec3<f32>;
var sh: vec2<f32>;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: vec3<f32>;
var param_237: f32;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: vec3<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: f32;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: f32;
var q_11: vec3<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec3<f32>;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: vec2<f32>;
var param_288: f32;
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
var w_3: vec2<f32>;
var bars: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var b_16: vec2<f32>;
var f_4: vec2<f32>;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: vec3<f32>;
var param_323: vec3<f32>;
var param_324: f32;
var param_325: vec3<f32>;
var param_326: vec3<f32>;
var param_327: f32;
var phi_7280_: f32;
var phi_7281_: f32;
var phi_7282_: vec2<f32>;
var phi_7283_: vec2<f32>;
var phi_7288_: f32;
var phi_2818_: bool;
var phi_7290_: f32;
var phi_2865_: bool;
var phi_2872_: bool;
var phi_7445_: vec3<f32>;
var phi_7400_: vec3<f32>;
var phi_7363_: i32;
var phi_7292_: f32;
var phi_2926_: bool;
var phi_2933_: bool;
var phi_7442_: vec3<f32>;
var phi_7397_: vec3<f32>;
var phi_7360_: i32;
var phi_7295_: f32;
var phi_2988_: bool;
var phi_2995_: bool;
var phi_7439_: vec3<f32>;
var phi_7394_: vec3<f32>;
var phi_7357_: i32;
var phi_7298_: f32;
var phi_3052_: bool;
var phi_3059_: bool;
var phi_7436_: vec3<f32>;
var phi_7391_: vec3<f32>;
var phi_7354_: i32;
var phi_7301_: f32;
var phi_3113_: bool;
var phi_3120_: bool;
var phi_7433_: vec3<f32>;
var phi_7388_: vec3<f32>;
var phi_7351_: i32;
var phi_7304_: f32;
var phi_3177_: bool;
var phi_3184_: bool;
var phi_7430_: vec3<f32>;
var phi_7385_: vec3<f32>;
var phi_7348_: i32;
var phi_7307_: f32;
var phi_3241_: bool;
var phi_3248_: bool;
var phi_7427_: vec3<f32>;
var phi_7382_: vec3<f32>;
var phi_7345_: i32;
var phi_7310_: f32;
var phi_3305_: bool;
var phi_3312_: bool;
var phi_7424_: vec3<f32>;
var phi_7379_: vec3<f32>;
var phi_7342_: i32;
var phi_7313_: f32;
var phi_3369_: bool;
var phi_3376_: bool;
var phi_7421_: vec3<f32>;
var phi_7376_: vec3<f32>;
var phi_7339_: i32;
var phi_7316_: f32;
var phi_3433_: bool;
var phi_3440_: bool;
var phi_7418_: vec3<f32>;
var phi_7373_: vec3<f32>;
var phi_7336_: i32;
var phi_7319_: f32;
var phi_3497_: bool;
var phi_3504_: bool;
var phi_7415_: vec3<f32>;
var phi_7370_: vec3<f32>;
var phi_7333_: i32;
var phi_7323_: f32;
var phi_3606_: bool;
var phi_7325_: vec2<f32>;
var phi_7329_: i32;
var phi_7326_: f32;
var phi_7456_: vec3<f32>;
var phi_7492_: vec3<f32>;
var phi_7459_: vec3<f32>;
var phi_4070_: bool;
var phi_4084_: bool;
var phi_7498_: vec3<f32>;
var phi_7501_: vec3<f32>;
var phi_7502_: vec3<f32>;
var phi_7503_: vec2<f32>;
var phi_7504_: vec2<f32>;
var phi_7505_: f32;
var phi_7506_: vec2<f32>;
var phi_7535_: vec3<f32>;
var phi_7514_: f32;
var phi_7534_: vec3<f32>;
var phi_7568_: vec3<f32>;
var phi_7562_: vec3<f32>;
var phi_7596_: vec3<f32>;
var phi_7567_: vec3<f32>;
var phi_7565_: f32;
var phi_7572_: vec3<f32>;
var phi_4627_: bool;
var phi_7600_: vec3<f32>;
var phi_7588_: f32;
var phi_7601_: f32;
var phi_7590_: f32;
var phi_7517_: vec2<f32>;
var phi_4943_: bool;
var phi_4950_: bool;
var phi_4951_: bool;
var phi_4996_: bool;
var phi_5002_: bool;
var phi_5055_: bool;
var phi_7529_: vec3<f32>;
var phi_7528_: vec3<f32>;
var phi_7527_: vec3<f32>;
var phi_7526_: vec3<f32>;
var phi_7525_: vec3<f32>;
var phi_5177_: bool;
let _e701 = (*rd_1);
param_187 = _e701;
let _e702 = sgSlab_f((&param_187));
inv_2 = _e702;
n_3 = vec3<f32>(0f, 0f, -1f);
let _e703 = (*under);
if _e703 {
phi_7280_ = 0.52f;
} else {
let _e706 = given.uOwn[6i];
phi_7280_ = (3f + (45f * max(_e706, 0f)));
}
let _e711 = phi_7280_;
let _e713 = (*ro_1)[2u];
let _e716 = inv_2[2u];
let _e717 = ((_e711 - _e713) * _e716);
let _e719 = (*rd_1)[0u];
if (_e719 > 0f) {
let _e723 = given.uOwn[6i];
phi_7281_ = (2.75f + (41f * max(_e723, 0f)));
} else {
let _e729 = given.uOwn[6i];
phi_7281_ = (-2.6f - (39f * max(_e729, 0f)));
}
let _e734 = phi_7281_;
let _e736 = (*ro_1)[0u];
let _e739 = inv_2[0u];
let _e740 = ((_e734 - _e736) * _e739);
let _e742 = (*ro_1)[1u];
let _e745 = inv_2[1u];
let _e746 = (-(_e742) * _e745);
let _e747 = (*ro_1);
let _e752 = given.uOwn[6i];
let _e753 = (_e752 == 0f);
if _e753 {
phi_7282_ = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e756 = (2f * (1.0708f + (0.24f * _e752)));
phi_7282_ = vec2<f32>(sin(_e756), -(cos(_e756)));
}
let _e762 = phi_7282_;
let _e765 = (*rd_1);
if _e753 {
phi_7283_ = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e769 = (2f * (1.0708f + (0.24f * _e752)));
phi_7283_ = vec2<f32>(sin(_e769), -(cos(_e769)));
}
let _e775 = phi_7283_;
let _e777 = (-(dot((_e747.xy - vec2<f32>(-0.12f, 0.02f)), _e762)) / dot(_e765.xy, _e775));
let _e778 = (*under);
phi_7288_ = _e717;
if (!(_e778) && (_e740 < _e717)) {
let _e782 = (*rd_1)[0u];
n_3 = vec3<f32>(-(sign(_e782)), 0f, 0f);
phi_7288_ = _e740;
}
let _e787 = phi_7288_;
let _e788 = (*under);
let _e789 = !(_e788);
phi_2818_ = _e789;
if _e789 {
let _e791 = (*rd_1)[1u];
phi_2818_ = (_e791 < 0f);
}
let _e794 = phi_2818_;
phi_7290_ = _e787;
if (_e794 && (_e746 < _e787)) {
n_3 = vec3<f32>(0f, 1f, 0f);
phi_7290_ = _e746;
}
let _e798 = phi_7290_;
let _e799 = (*ro_1);
let _e801 = sgB[0i];
let _e803 = sgB[1i];
let _e805 = sgB[2i];
let _e809 = sgB[3i];
let _e811 = sgB[4i];
let _e813 = sgB[5i];
param_188 = (_e799 - vec3<f32>(_e801, _e803, _e805));
let _e815 = inv_2;
param_189 = _e815;
param_190 = vec3<f32>(_e809, _e811, _e813);
let _e816 = sgBox_f((&param_188), (&param_189), (&param_190));
b_5 = _e816;
let _e818 = b_5[0u];
let _e820 = b_5[1u];
let _e821 = (_e818 < _e820);
phi_2865_ = _e821;
if _e821 {
let _e822 = b_5[0u];
phi_2865_ = (_e822 > 0f);
}
let _e825 = phi_2865_;
phi_2872_ = _e825;
if _e825 {
let _e826 = b_5[0u];
phi_2872_ = (_e826 < _e798);
}
let _e829 = phi_2872_;
phi_7445_ = vec3<f32>(1f, 1f, 1f);
phi_7400_ = vec3<f32>(0f, 0f, 0f);
phi_7363_ = -1i;
phi_7292_ = _e798;
if _e829 {
let _e830 = b_5[0u];
let _e831 = sgB[0i];
let _e832 = sgB[1i];
let _e833 = sgB[2i];
let _e835 = sgB[3i];
let _e836 = sgB[4i];
let _e837 = sgB[5i];
phi_7445_ = vec3<f32>(_e835, _e836, _e837);
phi_7400_ = vec3<f32>(_e831, _e832, _e833);
phi_7363_ = 0i;
phi_7292_ = _e830;
}
let _e840 = phi_7445_;
let _e842 = phi_7400_;
let _e844 = phi_7363_;
let _e846 = phi_7292_;
let _e847 = (*ro_1);
let _e849 = sgB[6i];
let _e851 = sgB[7i];
let _e853 = sgB[8i];
let _e857 = sgB[9i];
let _e859 = sgB[10i];
let _e861 = sgB[11i];
param_191 = (_e847 - vec3<f32>(_e849, _e851, _e853));
let _e863 = inv_2;
param_192 = _e863;
param_193 = vec3<f32>(_e857, _e859, _e861);
let _e864 = sgBox_f((&param_191), (&param_192), (&param_193));
b_6 = _e864;
let _e866 = b_6[0u];
let _e868 = b_6[1u];
let _e869 = (_e866 < _e868);
phi_2926_ = _e869;
if _e869 {
let _e870 = b_6[0u];
phi_2926_ = (_e870 > 0f);
}
let _e873 = phi_2926_;
phi_2933_ = _e873;
if _e873 {
let _e874 = b_6[0u];
phi_2933_ = (_e874 < _e846);
}
let _e877 = phi_2933_;
phi_7442_ = _e840;
phi_7397_ = _e842;
phi_7360_ = _e844;
phi_7295_ = _e846;
if _e877 {
let _e878 = b_6[0u];
let _e879 = sgB[6i];
let _e880 = sgB[7i];
let _e881 = sgB[8i];
let _e883 = sgB[9i];
let _e884 = sgB[10i];
let _e885 = sgB[11i];
phi_7442_ = vec3<f32>(_e883, _e884, _e885);
phi_7397_ = vec3<f32>(_e879, _e880, _e881);
phi_7360_ = 1i;
phi_7295_ = _e878;
}
let _e888 = phi_7442_;
let _e890 = phi_7397_;
let _e892 = phi_7360_;
let _e894 = phi_7295_;
let _e895 = (*ro_1);
let _e897 = sgB[12i];
let _e899 = sgB[13i];
let _e901 = sgB[14i];
let _e905 = sgB[15i];
let _e907 = sgB[16i];
let _e909 = sgB[17i];
param_194 = (_e895 - vec3<f32>(_e897, _e899, _e901));
let _e911 = inv_2;
param_195 = _e911;
param_196 = vec3<f32>(_e905, _e907, _e909);
let _e912 = sgBox_f((&param_194), (&param_195), (&param_196));
b_7 = _e912;
let _e914 = b_7[0u];
let _e916 = b_7[1u];
let _e917 = (_e914 < _e916);
phi_2988_ = _e917;
if _e917 {
let _e918 = b_7[0u];
phi_2988_ = (_e918 > 0f);
}
let _e921 = phi_2988_;
phi_2995_ = _e921;
if _e921 {
let _e922 = b_7[0u];
phi_2995_ = (_e922 < _e894);
}
let _e925 = phi_2995_;
phi_7439_ = _e888;
phi_7394_ = _e890;
phi_7357_ = _e892;
phi_7298_ = _e894;
if _e925 {
let _e926 = b_7[0u];
let _e927 = sgB[12i];
let _e928 = sgB[13i];
let _e929 = sgB[14i];
let _e931 = sgB[15i];
let _e932 = sgB[16i];
let _e933 = sgB[17i];
phi_7439_ = vec3<f32>(_e931, _e932, _e933);
phi_7394_ = vec3<f32>(_e927, _e928, _e929);
phi_7357_ = 2i;
phi_7298_ = _e926;
}
let _e936 = phi_7439_;
let _e938 = phi_7394_;
let _e940 = phi_7357_;
let _e942 = phi_7298_;
let _e943 = (*ro_1);
let _e945 = sgB[18i];
let _e947 = sgB[19i];
let _e949 = sgB[20i];
let _e953 = sgB[21i];
let _e955 = sgB[22i];
let _e957 = sgB[23i];
param_197 = (_e943 - vec3<f32>(_e945, _e947, _e949));
let _e959 = inv_2;
param_198 = _e959;
param_199 = vec3<f32>(_e953, _e955, _e957);
let _e960 = sgBox_f((&param_197), (&param_198), (&param_199));
b_8 = _e960;
let _e962 = b_8[0u];
let _e964 = b_8[1u];
let _e965 = (_e962 < _e964);
phi_3052_ = _e965;
if _e965 {
let _e966 = b_8[0u];
phi_3052_ = (_e966 > 0f);
}
let _e969 = phi_3052_;
phi_3059_ = _e969;
if _e969 {
let _e970 = b_8[0u];
phi_3059_ = (_e970 < _e942);
}
let _e973 = phi_3059_;
phi_7436_ = _e936;
phi_7391_ = _e938;
phi_7354_ = _e940;
phi_7301_ = _e942;
if _e973 {
let _e974 = b_8[0u];
let _e975 = sgB[18i];
let _e976 = sgB[19i];
let _e977 = sgB[20i];
let _e979 = sgB[21i];
let _e980 = sgB[22i];
let _e981 = sgB[23i];
phi_7436_ = vec3<f32>(_e979, _e980, _e981);
phi_7391_ = vec3<f32>(_e975, _e976, _e977);
phi_7354_ = 3i;
phi_7301_ = _e974;
}
let _e984 = phi_7436_;
let _e986 = phi_7391_;
let _e988 = phi_7354_;
let _e990 = phi_7301_;
let _e991 = (*ro_1);
let _e993 = sgB[24i];
let _e995 = sgB[25i];
let _e997 = sgB[26i];
let _e1001 = sgB[27i];
let _e1003 = sgB[28i];
let _e1005 = sgB[29i];
param_200 = (_e991 - vec3<f32>(_e993, _e995, _e997));
let _e1007 = inv_2;
param_201 = _e1007;
param_202 = vec3<f32>(_e1001, _e1003, _e1005);
let _e1008 = sgBox_f((&param_200), (&param_201), (&param_202));
b_9 = _e1008;
let _e1010 = b_9[0u];
let _e1012 = b_9[1u];
let _e1013 = (_e1010 < _e1012);
phi_3113_ = _e1013;
if _e1013 {
let _e1014 = b_9[0u];
phi_3113_ = (_e1014 > 0f);
}
let _e1017 = phi_3113_;
phi_3120_ = _e1017;
if _e1017 {
let _e1018 = b_9[0u];
phi_3120_ = (_e1018 < _e990);
}
let _e1021 = phi_3120_;
phi_7433_ = _e984;
phi_7388_ = _e986;
phi_7351_ = _e988;
phi_7304_ = _e990;
if _e1021 {
let _e1022 = b_9[0u];
let _e1023 = sgB[24i];
let _e1024 = sgB[25i];
let _e1025 = sgB[26i];
let _e1027 = sgB[27i];
let _e1028 = sgB[28i];
let _e1029 = sgB[29i];
phi_7433_ = vec3<f32>(_e1027, _e1028, _e1029);
phi_7388_ = vec3<f32>(_e1023, _e1024, _e1025);
phi_7351_ = 4i;
phi_7304_ = _e1022;
}
let _e1032 = phi_7433_;
let _e1034 = phi_7388_;
let _e1036 = phi_7351_;
let _e1038 = phi_7304_;
let _e1039 = (*ro_1);
let _e1041 = sgB[30i];
let _e1043 = sgB[31i];
let _e1045 = sgB[32i];
let _e1049 = sgB[33i];
let _e1051 = sgB[34i];
let _e1053 = sgB[35i];
param_203 = (_e1039 - vec3<f32>(_e1041, _e1043, _e1045));
let _e1055 = inv_2;
param_204 = _e1055;
param_205 = vec3<f32>(_e1049, _e1051, _e1053);
let _e1056 = sgBox_f((&param_203), (&param_204), (&param_205));
b_10 = _e1056;
let _e1058 = b_10[0u];
let _e1060 = b_10[1u];
let _e1061 = (_e1058 < _e1060);
phi_3177_ = _e1061;
if _e1061 {
let _e1062 = b_10[0u];
phi_3177_ = (_e1062 > 0f);
}
let _e1065 = phi_3177_;
phi_3184_ = _e1065;
if _e1065 {
let _e1066 = b_10[0u];
phi_3184_ = (_e1066 < _e1038);
}
let _e1069 = phi_3184_;
phi_7430_ = _e1032;
phi_7385_ = _e1034;
phi_7348_ = _e1036;
phi_7307_ = _e1038;
if _e1069 {
let _e1070 = b_10[0u];
let _e1071 = sgB[30i];
let _e1072 = sgB[31i];
let _e1073 = sgB[32i];
let _e1075 = sgB[33i];
let _e1076 = sgB[34i];
let _e1077 = sgB[35i];
phi_7430_ = vec3<f32>(_e1075, _e1076, _e1077);
phi_7385_ = vec3<f32>(_e1071, _e1072, _e1073);
phi_7348_ = 5i;
phi_7307_ = _e1070;
}
let _e1080 = phi_7430_;
let _e1082 = phi_7385_;
let _e1084 = phi_7348_;
let _e1086 = phi_7307_;
let _e1087 = (*ro_1);
let _e1089 = sgB[36i];
let _e1091 = sgB[37i];
let _e1093 = sgB[38i];
let _e1097 = sgB[39i];
let _e1099 = sgB[40i];
let _e1101 = sgB[41i];
param_206 = (_e1087 - vec3<f32>(_e1089, _e1091, _e1093));
let _e1103 = inv_2;
param_207 = _e1103;
param_208 = vec3<f32>(_e1097, _e1099, _e1101);
let _e1104 = sgBox_f((&param_206), (&param_207), (&param_208));
b_11 = _e1104;
let _e1106 = b_11[0u];
let _e1108 = b_11[1u];
let _e1109 = (_e1106 < _e1108);
phi_3241_ = _e1109;
if _e1109 {
let _e1110 = b_11[0u];
phi_3241_ = (_e1110 > 0f);
}
let _e1113 = phi_3241_;
phi_3248_ = _e1113;
if _e1113 {
let _e1114 = b_11[0u];
phi_3248_ = (_e1114 < _e1086);
}
let _e1117 = phi_3248_;
phi_7427_ = _e1080;
phi_7382_ = _e1082;
phi_7345_ = _e1084;
phi_7310_ = _e1086;
if _e1117 {
let _e1118 = b_11[0u];
let _e1119 = sgB[36i];
let _e1120 = sgB[37i];
let _e1121 = sgB[38i];
let _e1123 = sgB[39i];
let _e1124 = sgB[40i];
let _e1125 = sgB[41i];
phi_7427_ = vec3<f32>(_e1123, _e1124, _e1125);
phi_7382_ = vec3<f32>(_e1119, _e1120, _e1121);
phi_7345_ = 6i;
phi_7310_ = _e1118;
}
let _e1128 = phi_7427_;
let _e1130 = phi_7382_;
let _e1132 = phi_7345_;
let _e1134 = phi_7310_;
let _e1135 = (*ro_1);
let _e1137 = sgB[42i];
let _e1139 = sgB[43i];
let _e1141 = sgB[44i];
let _e1145 = sgB[45i];
let _e1147 = sgB[46i];
let _e1149 = sgB[47i];
param_209 = (_e1135 - vec3<f32>(_e1137, _e1139, _e1141));
let _e1151 = inv_2;
param_210 = _e1151;
param_211 = vec3<f32>(_e1145, _e1147, _e1149);
let _e1152 = sgBox_f((&param_209), (&param_210), (&param_211));
b_12 = _e1152;
let _e1154 = b_12[0u];
let _e1156 = b_12[1u];
let _e1157 = (_e1154 < _e1156);
phi_3305_ = _e1157;
if _e1157 {
let _e1158 = b_12[0u];
phi_3305_ = (_e1158 > 0f);
}
let _e1161 = phi_3305_;
phi_3312_ = _e1161;
if _e1161 {
let _e1162 = b_12[0u];
phi_3312_ = (_e1162 < _e1134);
}
let _e1165 = phi_3312_;
phi_7424_ = _e1128;
phi_7379_ = _e1130;
phi_7342_ = _e1132;
phi_7313_ = _e1134;
if _e1165 {
let _e1166 = b_12[0u];
let _e1167 = sgB[42i];
let _e1168 = sgB[43i];
let _e1169 = sgB[44i];
let _e1171 = sgB[45i];
let _e1172 = sgB[46i];
let _e1173 = sgB[47i];
phi_7424_ = vec3<f32>(_e1171, _e1172, _e1173);
phi_7379_ = vec3<f32>(_e1167, _e1168, _e1169);
phi_7342_ = 7i;
phi_7313_ = _e1166;
}
let _e1176 = phi_7424_;
let _e1178 = phi_7379_;
let _e1180 = phi_7342_;
let _e1182 = phi_7313_;
let _e1183 = (*ro_1);
let _e1185 = sgB[48i];
let _e1187 = sgB[49i];
let _e1189 = sgB[50i];
let _e1193 = sgB[51i];
let _e1195 = sgB[52i];
let _e1197 = sgB[53i];
param_212 = (_e1183 - vec3<f32>(_e1185, _e1187, _e1189));
let _e1199 = inv_2;
param_213 = _e1199;
param_214 = vec3<f32>(_e1193, _e1195, _e1197);
let _e1200 = sgBox_f((&param_212), (&param_213), (&param_214));
b_13 = _e1200;
let _e1202 = b_13[0u];
let _e1204 = b_13[1u];
let _e1205 = (_e1202 < _e1204);
phi_3369_ = _e1205;
if _e1205 {
let _e1206 = b_13[0u];
phi_3369_ = (_e1206 > 0f);
}
let _e1209 = phi_3369_;
phi_3376_ = _e1209;
if _e1209 {
let _e1210 = b_13[0u];
phi_3376_ = (_e1210 < _e1182);
}
let _e1213 = phi_3376_;
phi_7421_ = _e1176;
phi_7376_ = _e1178;
phi_7339_ = _e1180;
phi_7316_ = _e1182;
if _e1213 {
let _e1214 = b_13[0u];
let _e1215 = sgB[48i];
let _e1216 = sgB[49i];
let _e1217 = sgB[50i];
let _e1219 = sgB[51i];
let _e1220 = sgB[52i];
let _e1221 = sgB[53i];
phi_7421_ = vec3<f32>(_e1219, _e1220, _e1221);
phi_7376_ = vec3<f32>(_e1215, _e1216, _e1217);
phi_7339_ = 8i;
phi_7316_ = _e1214;
}
let _e1224 = phi_7421_;
let _e1226 = phi_7376_;
let _e1228 = phi_7339_;
let _e1230 = phi_7316_;
let _e1231 = (*ro_1);
let _e1233 = sgB[54i];
let _e1235 = sgB[55i];
let _e1237 = sgB[56i];
let _e1241 = sgB[57i];
let _e1243 = sgB[58i];
let _e1245 = sgB[59i];
param_215 = (_e1231 - vec3<f32>(_e1233, _e1235, _e1237));
let _e1247 = inv_2;
param_216 = _e1247;
param_217 = vec3<f32>(_e1241, _e1243, _e1245);
let _e1248 = sgBox_f((&param_215), (&param_216), (&param_217));
b_14 = _e1248;
let _e1250 = b_14[0u];
let _e1252 = b_14[1u];
let _e1253 = (_e1250 < _e1252);
phi_3433_ = _e1253;
if _e1253 {
let _e1254 = b_14[0u];
phi_3433_ = (_e1254 > 0f);
}
let _e1257 = phi_3433_;
phi_3440_ = _e1257;
if _e1257 {
let _e1258 = b_14[0u];
phi_3440_ = (_e1258 < _e1230);
}
let _e1261 = phi_3440_;
phi_7418_ = _e1224;
phi_7373_ = _e1226;
phi_7336_ = _e1228;
phi_7319_ = _e1230;
if _e1261 {
let _e1262 = b_14[0u];
let _e1263 = sgB[54i];
let _e1264 = sgB[55i];
let _e1265 = sgB[56i];
let _e1267 = sgB[57i];
let _e1268 = sgB[58i];
let _e1269 = sgB[59i];
phi_7418_ = vec3<f32>(_e1267, _e1268, _e1269);
phi_7373_ = vec3<f32>(_e1263, _e1264, _e1265);
phi_7336_ = 9i;
phi_7319_ = _e1262;
}
let _e1272 = phi_7418_;
let _e1274 = phi_7373_;
let _e1276 = phi_7336_;
let _e1278 = phi_7319_;
let _e1279 = (*ro_1);
let _e1281 = sgB[60i];
let _e1283 = sgB[61i];
let _e1285 = sgB[62i];
let _e1289 = sgB[63i];
let _e1291 = sgB[64i];
let _e1293 = sgB[65i];
param_218 = (_e1279 - vec3<f32>(_e1281, _e1283, _e1285));
let _e1295 = inv_2;
param_219 = _e1295;
param_220 = vec3<f32>(_e1289, _e1291, _e1293);
let _e1296 = sgBox_f((&param_218), (&param_219), (&param_220));
b_15 = _e1296;
let _e1298 = b_15[0u];
let _e1300 = b_15[1u];
let _e1301 = (_e1298 < _e1300);
phi_3497_ = _e1301;
if _e1301 {
let _e1302 = b_15[0u];
phi_3497_ = (_e1302 > 0f);
}
let _e1305 = phi_3497_;
phi_3504_ = _e1305;
if _e1305 {
let _e1306 = b_15[0u];
phi_3504_ = (_e1306 < _e1278);
}
let _e1309 = phi_3504_;
phi_7415_ = _e1272;
phi_7370_ = _e1274;
phi_7333_ = _e1276;
phi_7323_ = _e1278;
if _e1309 {
let _e1310 = b_15[0u];
let _e1311 = sgB[60i];
let _e1312 = sgB[61i];
let _e1313 = sgB[62i];
let _e1315 = sgB[63i];
let _e1316 = sgB[64i];
let _e1317 = sgB[65i];
phi_7415_ = vec3<f32>(_e1315, _e1316, _e1317);
phi_7370_ = vec3<f32>(_e1311, _e1312, _e1313);
phi_7333_ = 10i;
phi_7323_ = _e1310;
}
let _e1320 = phi_7415_;
let _e1322 = phi_7370_;
let _e1324 = phi_7333_;
let _e1326 = phi_7323_;
let _e1327 = (*ro_1);
let _e1328 = (*rd_1);
let _e1330 = (_e1327 + (_e1328 * _e777));
pos = _e1330;
rim = vec3<f32>(9f, 9f, 9f);
if _e753 {
local_3 = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e1335 = (2f * (1.0708f + (0.24f * _e752)));
local_3 = vec2<f32>(sin(_e1335), -(cos(_e1335)));
}
let _e1341 = local_3[1u];
if _e753 {
local_4 = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e1344 = (2f * (1.0708f + (0.24f * _e752)));
local_4 = vec2<f32>(sin(_e1344), -(cos(_e1344)));
}
let _e1350 = local_4[0u];
let _e1353 = dot((_e1330.xy - vec2<f32>(-0.12f, 0.02f)), vec2<f32>(_e1341, -(_e1350)));
let _e1354 = (*under);
let _e1362 = ((((_e1354 && (_e777 > 0f)) && (_e777 < _e1326)) && (_e1353 > 0f)) && (_e1353 < 0.75f));
phi_3606_ = _e1362;
if _e1362 {
let _e1364 = pos[2u];
phi_3606_ = (abs((_e1364 - 0.12f)) < 0.4f);
}
let _e1369 = phi_3606_;
phi_7329_ = _e1324;
phi_7326_ = _e1326;
if _e1369 {
if _e753 {
phi_7325_ = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e1372 = (2f * (1.0708f + (0.24f * _e752)));
phi_7325_ = vec2<f32>(sin(_e1372), -(cos(_e1372)));
}
let _e1378 = phi_7325_;
n_3 = vec3<f32>(_e1378.x, _e1378.y, 0f);
phi_7329_ = 20i;
phi_7326_ = _e777;
}
let _e1383 = phi_7329_;
let _e1385 = phi_7326_;
let _e1386 = (*ro_1);
let _e1387 = (*rd_1);
pos = (_e1386 + (_e1387 * _e1385));
let _e1392 = ((_e1383 >= 0i) && (_e1383 < 20i));
phi_7492_ = vec3<f32>(9f, 9f, 9f);
if _e1392 {
let _e1393 = pos;
let _e1394 = (_e1393 - _e1322);
a_5 = abs((_e1394 / _e1320));
let _e1399 = a_5[0u];
let _e1401 = a_5[1u];
let _e1403 = a_5[2u];
if (_e1399 > max(_e1401, _e1403)) {
phi_7456_ = vec3<f32>(1f, 0f, 0f);
} else {
let _e1406 = a_5[1u];
let _e1407 = a_5[2u];
phi_7456_ = select(vec3<f32>(0f, 0f, 1f), vec3<f32>(0f, 1f, 0f), vec3((_e1406 > _e1407)));
}
let _e1412 = phi_7456_;
let _e1413 = (sign(_e1394) * _e1412);
n_3 = _e1413;
rim = ((_e1320 - abs(_e1394)) + (abs(_e1413) * 9f));
phi_7492_ = _e1394;
}
let _e1420 = phi_7492_;
let _e1421 = (*under);
if _e1421 {
let _e1422 = pos;
phi_7459_ = (vec3<f32>(-0.62f, 0.78f, -0.35f) - _e1422);
} else {
let _e1424 = sgL;
phi_7459_ = _e1424;
}
let _e1426 = phi_7459_;
let _e1427 = pos;
let _e1428 = n_3;
let _e1430 = (_e1427 + (_e1428 * 0.002f));
let _e1431 = dot(_e1426, _e1426);
let _e1432 = (*under);
let _e1433 = select(0.07f, 0.02f, _e1432);
let _e1434 = sgPx;
let _e1436 = (*under);
let _e1438 = ((_e1385 * _e1434) * select(0.9f, 0.5f, _e1436));
let _e1440 = (_e1426 * inverseSqrt(_e1431));
param_221 = _e1440;
let _e1441 = sgSlab_f((&param_221));
inv_2 = _e1441;
sh = vec2<f32>(1f, 1f);
if (0i != _e1383) {
let _e1443 = sgB[0i];
let _e1444 = sgB[1i];
let _e1445 = sgB[2i];
let _e1448 = sgB[3i];
let _e1449 = sgB[4i];
let _e1450 = sgB[5i];
param_222 = (_e1430 - vec3<f32>(_e1443, _e1444, _e1445));
let _e1452 = inv_2;
param_223 = _e1452;
param_224 = vec3<f32>(_e1448, _e1449, _e1450);
param_225 = _e1433;
let _e1453 = sgPast_f((&param_222), (&param_223), (&param_224), (&param_225));
let _e1454 = sh;
sh = (_e1454 * _e1453);
}
if (1i != _e1383) {
let _e1457 = sgB[6i];
let _e1458 = sgB[7i];
let _e1459 = sgB[8i];
let _e1462 = sgB[9i];
let _e1463 = sgB[10i];
let _e1464 = sgB[11i];
param_226 = (_e1430 - vec3<f32>(_e1457, _e1458, _e1459));
let _e1466 = inv_2;
param_227 = _e1466;
param_228 = vec3<f32>(_e1462, _e1463, _e1464);
param_229 = _e1433;
let _e1467 = sgPast_f((&param_226), (&param_227), (&param_228), (&param_229));
let _e1468 = sh;
sh = (_e1468 * _e1467);
}
if (2i != _e1383) {
let _e1471 = sgB[12i];
let _e1472 = sgB[13i];
let _e1473 = sgB[14i];
let _e1476 = sgB[15i];
let _e1477 = sgB[16i];
let _e1478 = sgB[17i];
param_230 = (_e1430 - vec3<f32>(_e1471, _e1472, _e1473));
let _e1480 = inv_2;
param_231 = _e1480;
param_232 = vec3<f32>(_e1476, _e1477, _e1478);
param_233 = _e1433;
let _e1481 = sgPast_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e1482 = sh;
sh = (_e1482 * _e1481);
}
if (3i != _e1383) {
let _e1485 = sgB[18i];
let _e1486 = sgB[19i];
let _e1487 = sgB[20i];
let _e1490 = sgB[21i];
let _e1491 = sgB[22i];
let _e1492 = sgB[23i];
param_234 = (_e1430 - vec3<f32>(_e1485, _e1486, _e1487));
let _e1494 = inv_2;
param_235 = _e1494;
param_236 = vec3<f32>(_e1490, _e1491, _e1492);
param_237 = _e1433;
let _e1495 = sgPast_f((&param_234), (&param_235), (&param_236), (&param_237));
let _e1496 = sh;
sh = (_e1496 * _e1495);
}
if (4i != _e1383) {
let _e1499 = sgB[24i];
let _e1500 = sgB[25i];
let _e1501 = sgB[26i];
let _e1504 = sgB[27i];
let _e1505 = sgB[28i];
let _e1506 = sgB[29i];
param_238 = (_e1430 - vec3<f32>(_e1499, _e1500, _e1501));
let _e1508 = inv_2;
param_239 = _e1508;
param_240 = vec3<f32>(_e1504, _e1505, _e1506);
param_241 = _e1433;
let _e1509 = sgPast_f((&param_238), (&param_239), (&param_240), (&param_241));
let _e1510 = sh;
sh = (_e1510 * _e1509);
}
if (5i != _e1383) {
let _e1513 = sgB[30i];
let _e1514 = sgB[31i];
let _e1515 = sgB[32i];
let _e1518 = sgB[33i];
let _e1519 = sgB[34i];
let _e1520 = sgB[35i];
param_242 = (_e1430 - vec3<f32>(_e1513, _e1514, _e1515));
let _e1522 = inv_2;
param_243 = _e1522;
param_244 = vec3<f32>(_e1518, _e1519, _e1520);
param_245 = _e1433;
let _e1523 = sgPast_f((&param_242), (&param_243), (&param_244), (&param_245));
let _e1524 = sh;
sh = (_e1524 * _e1523);
}
if (6i != _e1383) {
let _e1527 = sgB[36i];
let _e1528 = sgB[37i];
let _e1529 = sgB[38i];
let _e1532 = sgB[39i];
let _e1533 = sgB[40i];
let _e1534 = sgB[41i];
param_246 = (_e1430 - vec3<f32>(_e1527, _e1528, _e1529));
let _e1536 = inv_2;
param_247 = _e1536;
param_248 = vec3<f32>(_e1532, _e1533, _e1534);
param_249 = _e1433;
let _e1537 = sgPast_f((&param_246), (&param_247), (&param_248), (&param_249));
let _e1538 = sh;
sh = (_e1538 * _e1537);
}
if (7i != _e1383) {
let _e1541 = sgB[42i];
let _e1542 = sgB[43i];
let _e1543 = sgB[44i];
let _e1546 = sgB[45i];
let _e1547 = sgB[46i];
let _e1548 = sgB[47i];
param_250 = (_e1430 - vec3<f32>(_e1541, _e1542, _e1543));
let _e1550 = inv_2;
param_251 = _e1550;
param_252 = vec3<f32>(_e1546, _e1547, _e1548);
param_253 = _e1433;
let _e1551 = sgPast_f((&param_250), (&param_251), (&param_252), (&param_253));
let _e1552 = sh;
sh = (_e1552 * _e1551);
}
if (8i != _e1383) {
let _e1555 = sgB[48i];
let _e1556 = sgB[49i];
let _e1557 = sgB[50i];
let _e1560 = sgB[51i];
let _e1561 = sgB[52i];
let _e1562 = sgB[53i];
param_254 = (_e1430 - vec3<f32>(_e1555, _e1556, _e1557));
let _e1564 = inv_2;
param_255 = _e1564;
param_256 = vec3<f32>(_e1560, _e1561, _e1562);
param_257 = _e1433;
let _e1565 = sgPast_f((&param_254), (&param_255), (&param_256), (&param_257));
let _e1566 = sh;
sh = (_e1566 * _e1565);
}
if (9i != _e1383) {
let _e1569 = sgB[54i];
let _e1570 = sgB[55i];
let _e1571 = sgB[56i];
let _e1574 = sgB[57i];
let _e1575 = sgB[58i];
let _e1576 = sgB[59i];
param_258 = (_e1430 - vec3<f32>(_e1569, _e1570, _e1571));
let _e1578 = inv_2;
param_259 = _e1578;
param_260 = vec3<f32>(_e1574, _e1575, _e1576);
param_261 = _e1433;
let _e1579 = sgPast_f((&param_258), (&param_259), (&param_260), (&param_261));
let _e1580 = sh;
sh = (_e1580 * _e1579);
}
if (10i != _e1383) {
let _e1583 = sgB[60i];
let _e1584 = sgB[61i];
let _e1585 = sgB[62i];
let _e1588 = sgB[63i];
let _e1589 = sgB[64i];
let _e1590 = sgB[65i];
param_262 = (_e1430 - vec3<f32>(_e1583, _e1584, _e1585));
let _e1592 = inv_2;
param_263 = _e1592;
param_264 = vec3<f32>(_e1588, _e1589, _e1590);
param_265 = _e1433;
let _e1593 = sgPast_f((&param_262), (&param_263), (&param_264), (&param_265));
let _e1594 = sh;
sh = (_e1594 * _e1593);
}
let _e1596 = n_3;
let _e1597 = (*rd_1);
let _e1600 = (*under);
sgE = (_e1438 / max(abs(dot(_e1596, _e1597)), select(0.12f, 0.5f, _e1600)));
let _e1604 = (*under);
let _e1606 = (_e1383 < 0i);
let _e1607 = (!(_e1604) && _e1606);
phi_4070_ = _e1607;
if _e1607 {
let _e1609 = n_3[1u];
phi_4070_ = (_e1609 > 0.5f);
}
let _e1612 = phi_4070_;
phi_4084_ = _e1392;
if _e1392 {
let _e1613 = (*under);
phi_4084_ = !((_e1613 && (_e1383 == 4i)));
}
let _e1618 = phi_4084_;
let _e1620 = pos[0u];
let _e1622 = floor((_e1620 * 4.7619047f));
let _e1623 = (*under);
if _e1623 {
let _e1624 = pos;
phi_7498_ = (_e1624 * 6f);
} else {
phi_7498_ = _e1420;
}
let _e1627 = phi_7498_;
q_11 = _e1627;
let _e1629 = n_3[1u];
if (abs(_e1629) > 0.5f) {
let _e1632 = q_11;
phi_7502_ = _e1632.zxy;
} else {
let _e1634 = (*under);
if (_e1634 && (_e1383 == 0i)) {
let _e1637 = q_11;
phi_7501_ = _e1637.yxz;
} else {
let _e1639 = q_11;
phi_7501_ = _e1639;
}
let _e1641 = phi_7501_;
phi_7502_ = _e1641;
}
let _e1643 = phi_7502_;
q_11 = _e1643;
if _e1612 {
let _e1644 = pos[0u];
let _e1647 = pos[2u];
phi_7504_ = vec2<f32>((_e1644 * 60f), ((_e1647 * 2.2f) + (_e1622 * 5.3f)));
} else {
if _e1618 {
let _e1653 = q_11[0u];
let _e1655 = q_11[2u];
let _e1659 = q_11[1u];
let _e1662 = q_11[1u];
let _e1664 = q_11[0u];
phi_7503_ = (vec2<f32>(((_e1653 + _e1655) * 42f), (_e1659 * 2.5f)) + vec2((2f * sin(((_e1662 * 1.7f) + (_e1664 * 3f))))));
} else {
let _e1671 = pos;
phi_7503_ = (_e1671.xy * vec2<f32>(2f, 1.1f));
}
let _e1675 = phi_7503_;
phi_7504_ = _e1675;
}
let _e1677 = phi_7504_;
param_266 = _e1677;
let _e1678 = noise_f((&param_266));
let _e1679 = (*under);
if _e1679 {
let _e1680 = pos[0u];
let _e1682 = pos[1u];
phi_7506_ = ((vec2<f32>(_e1680, (_e1682 - 0.02f)) * 4.6f) + vec2<f32>(20f, 0f));
} else {
let _e1688 = n_3[2u];
if (_e1688 < -0.5f) {
let _e1690 = pos[0u];
phi_7505_ = _e1690;
} else {
let _e1692 = pos[2u];
phi_7505_ = _e1692;
}
let _e1694 = phi_7505_;
let _e1697 = pos[1u];
phi_7506_ = vec2<f32>((_e1694 + 30f), _e1697);
}
let _e1700 = phi_7506_;
param_267 = _e1700;
let _e1701 = sgPaper_f((&param_267));
phi_7535_ = (_e1701 * (0.84f + (0.32f * _e1678)));
if _e1612 {
let _e1706 = fract((_e1622 * 0.618f));
let _e1713 = pos[0u];
param_268 = ((0.5f - abs((fract((_e1713 * 4.7619047f)) - 0.5f))) * 0.21f);
param_269 = (0.004f + _e1438);
let _e1721 = sgLine_f((&param_268), (&param_269));
phi_7535_ = (mix(vec3<f32>(0.19f, 0.13f, 0.08f), vec3<f32>(0.4f, 0.31f, 0.21f), vec3((0.5f * (_e1706 + _e1678)))) * (1f - (0.75f * _e1721)));
}
let _e1726 = phi_7535_;
phi_7534_ = _e1726;
if _e1618 {
let _e1731 = (*under);
if _e1731 {
phi_7514_ = select(1.15f, 0.5f, ((_e1383 == 1i) || (_e1383 > 7i)));
} else {
phi_7514_ = select(0.7f, 1f, (_e1383 < 5i));
}
let _e1739 = phi_7514_;
let _e1741 = (*under);
let _e1744 = rim[0u];
let _e1746 = rim[1u];
let _e1749 = rim[2u];
let _e1751 = sgE;
param_270 = min(min(_e1744, _e1746), _e1749);
param_271 = (0.008f + (0.7f * _e1751));
let _e1754 = sgLine_f((&param_270), (&param_271));
phi_7534_ = ((mix(vec3<f32>(0.05f, 0.022f, 0.012f), vec3<f32>(0.27f, 0.13f, 0.06f), vec3((0.24f + (0.6f * _e1678)))) * _e1739) * (1f + (select(1.1f, 0.3f, _e1741) * _e1754)));
}
let _e1759 = phi_7534_;
let _e1760 = (*under);
if !(_e1760) {
let _e1764 = clamp((3f * max(_e752, 0f)), 0f, 1f);
phi_7596_ = vec3<f32>(0f, 0f, 0f);
phi_7567_ = _e1759;
if ((_e752 > 0f) && _e1606) {
let _e1767 = sgSun;
let _e1770 = (*rd_1)[1u];
let _e1775 = sgSky;
let _e1776 = (*rd_1)[1u];
let _e1781 = (((_e1767 * 0.26f) * exp((-7f * max(_e1770, 0f)))) + (_e1775 * (0.2f + (0.25f * max(_e1776, 0f)))));
let _e1782 = n_3[1u];
if (_e1782 > 0.5f) {
let _e1786 = pos;
param_272 = ((_e1786.xz * vec2<f32>(0.8f, 1.7f)) + vec2<f32>(3f, 3f));
let _e1790 = noise_f((&param_272));
let _e1791 = pos;
param_273 = (_e1791.xz * vec2<f32>(34f, 9f));
let _e1794 = noise_f((&param_273));
param_274 = vec3<f32>(0.7f, 0.75f, 0.82f);
param_275 = vec3<f32>(0.45f, 0.33f, 0.2f);
param_276 = vec3<f32>(0.1f, 0.17f, 0.06f);
let _e1797 = given.uOwn[1i];
param_277 = _e1797;
let _e1798 = sgBy_f((&param_274), (&param_275), (&param_276), (&param_277));
let _e1812 = exp((-0.045f * _e1385));
phi_7568_ = (mix(_e1759, ((_e1798 * (0.75f + (0.5f * _e1790))) * (1f + (((0.5f + max(_e1797, 0f)) * (_e1794 - 0.5f)) * exp((-0.16f * _e1385))))), vec3(_e1764)) * mix(1f, _e1812, _e1764));
phi_7562_ = (_e1781 * (1f - _e1812));
} else {
let _e1817 = (*rd_1)[0u];
let _e1819 = (*rd_1)[2u];
let _e1821 = (_e1817 / (_e1819 + 0.6f));
param_278 = vec2<f32>((_e1821 * 3f), 2f);
let _e1824 = noise_f((&param_278));
param_279 = vec2<f32>((_e1821 * 14f), 5f);
let _e1828 = noise_f((&param_279));
param_280 = vec2<f32>(((_e1821 * 5f) + 7f), 4f);
let _e1834 = noise_f((&param_280));
param_281 = vec2<f32>((_e1821 * 60f), 5f);
let _e1838 = noise_f((&param_281));
let _e1841 = (*rd_1)[1u];
let _e1842 = sgPx;
let _e1843 = (1.5f * _e1842);
let _e1846 = given.uTime;
let _e1849 = (*rd_1)[1u];
param_282 = vec2<f32>(((_e1821 * 2.2f) + (0.02f * _e1846)), (_e1849 * 13f));
let _e1852 = noise_f((&param_282));
let _e1855 = (*rd_1)[1u];
let _e1863 = given.uOwn[0i];
let _e1868 = (*rd_1);
let _e1870 = (*rd_1)[2u];
let _e1876 = (*rd_1);
let _e1878 = (*rd_1)[2u];
param_283 = floor(((_e1876.xy / vec2(_e1878)) * 24f));
let _e1883 = hash22_f((&param_283));
param_284 = 0.09f;
param_285 = 0.03f;
param_286 = length(((fract(((_e1868.xy / vec2(_e1870)) * 24f)) - vec2<f32>(0.5f, 0.5f)) - ((_e1883 - vec2<f32>(0.5f, 0.5f)) * 0.35f)));
let _e1888 = sgDn_f((&param_284), (&param_285), (&param_286));
let _e1890 = (*rd_1);
let _e1892 = (*rd_1)[2u];
param_287 = (floor(((_e1890.xy / vec2(_e1892)) * 24f)) + vec2<f32>(5f, 5f));
let _e1898 = hash21_f((&param_287));
let _e1902 = sgSky;
let _e1904 = sgSun;
let _e1907 = (_e1842 * -1.5f);
param_288 = _e1843;
param_289 = _e1907;
param_290 = (_e1841 - ((0.2f * _e1824) + (0.02f * _e1828)));
let _e1909 = sgDn_f((&param_288), (&param_289), (&param_290));
let _e1912 = sgSky;
let _e1914 = sgSun;
param_291 = _e1843;
param_292 = _e1907;
param_293 = (_e1841 - ((0.09f * _e1834) + (0.012f * _e1838)));
let _e1918 = sgDn_f((&param_291), (&param_292), (&param_293));
phi_7568_ = (_e1759 * (1f - _e1764));
phi_7562_ = mix(mix(((_e1781 * (0.8f + ((0.5f * smoothstep(0.3f, 0.8f, _e1852)) * clamp((_e1855 * 5f), 0f, 1f)))) + (((vec3<f32>(0.8f, 0.9f, 1f) * (step(_e1863, 0f) * -(_e1863))) * _e1888) * step(0.86f, _e1898))), ((_e1902 * 0.17f) + (_e1904 * 0.07f)), vec3(_e1909)), ((_e1912 * 0.09f) + (_e1914 * 0.04f)), vec3(_e1918));
}
let _e1924 = phi_7568_;
let _e1926 = phi_7562_;
phi_7596_ = (_e1926 * _e1764);
phi_7567_ = _e1924;
}
let _e1929 = phi_7596_;
let _e1931 = phi_7567_;
let _e1932 = (_e752 < 0f);
phi_7572_ = _e1931;
if (_e1932 && _e1606) {
if _e1612 {
phi_7565_ = 0.75f;
} else {
let _e1934 = pos[0u];
let _e1936 = pos[2u];
let _e1939 = pos[0u];
let _e1942 = pos[1u];
param_294 = (0.5f + (0.5f * sin((((_e1934 + _e1936) * 15f) + (2f * sin(((_e1939 * 3.1f) + (0.4f * _e1942))))))));
let _e1951 = sgSq_f((&param_294));
phi_7565_ = (0.12f + (0.5f * _e1951));
}
let _e1955 = phi_7565_;
phi_7572_ = (_e1931 * mix(1f, _e1955, max(-(_e752), 0f)));
}
let _e1961 = phi_7572_;
let _e1962 = (_e1383 == 7i);
phi_4627_ = _e1962;
if _e1962 {
let _e1964 = n_3[2u];
phi_4627_ = (_e1964 < -0.5f);
}
let _e1967 = phi_4627_;
phi_7600_ = _e1961;
if _e1967 {
let _e1969 = length(_e1420.xy);
param_295 = (_e1969 - 0.21f);
let _e1974 = sgIn_f((&param_295));
phi_7600_ = mix(_e1961, (vec3<f32>(0.6f, 0.53f, 0.38f) * (1f - (1.5f * _e1969))), vec3(_e1974));
}
let _e1978 = phi_7600_;
let _e1979 = pos;
let _e1980 = (vec3<f32>(-2.5f, 1.75f, 0.1f) - _e1979);
let _e1981 = dot(_e1980, _e1980);
let _e1982 = n_3;
let _e1994 = n_3[2u];
if (abs(_e1994) < 0.5f) {
let _e1998 = pos[2u];
param_296 = (3f - _e1998);
param_297 = 0.6f;
let _e2000 = sgLine_f((&param_296), (&param_297));
phi_7588_ = _e2000;
} else {
let _e2002 = pos[1u];
param_298 = _e2002;
param_299 = 0.4f;
let _e2003 = sgLine_f((&param_298), (&param_299));
phi_7588_ = _e2003;
}
let _e2005 = phi_7588_;
let _e2008 = ((0.1f + ((clamp((0.25f + ((0.75f * dot(_e1982, _e1980)) * inverseSqrt(_e1981))), 0f, 1f) * 5.2f) / (_e1981 + 3.2f))) * (1f - (0.4f * _e2005)));
let _e2009 = pos[0u];
let _e2012 = sgL[0u];
let _e2015 = ((_e2009 + 2.6f) / max(-(_e2012), 0.05f));
let _e2018 = given.uTone;
let _e2022 = (0.02f + ((0.02f * _e2015) * (1.6f - (1.2f * _e2018))));
let _e2023 = pos;
let _e2024 = sgL;
let _e2028 = ((_e2023 + (_e2024 * _e2015)).zy - vec2<f32>(-0.75f, 0.35f));
w_3 = _e2028;
bars = ((vec2<f32>(0.5f, 0.5f) - abs((fract((_e2028 * vec2<f32>(1.1764705f, 1.1764705f))) - vec2<f32>(0.5f, 0.5f)))) * 0.85f);
let _e2035 = (2f * _e2022);
let _e2037 = w_3[0u];
param_300 = _e2037;
param_301 = 0f;
param_302 = 1.7f;
param_303 = _e2035;
let _e2038 = sgSpan_f((&param_300), (&param_301), (&param_302), (&param_303));
let _e2040 = w_3[1u];
param_304 = _e2040;
param_305 = 0f;
param_306 = 2.55f;
param_307 = _e2035;
let _e2041 = sgSpan_f((&param_304), (&param_305), (&param_306), (&param_307));
let _e2044 = bars[0u];
let _e2046 = bars[1u];
param_308 = min(_e2044, _e2046);
param_309 = (0.035f + (0.5f * _e2022));
let _e2050 = sgLine_f((&param_308), (&param_309));
let _e2056 = given.uTime;
param_310 = (((_e2028 * 2.3f) + (sin((vec2<f32>(0.21f, 0.17f) * _e2056)) * 0.12f)) + vec2<f32>(4f, 4f));
let _e2062 = noise_f((&param_310));
let _e2067 = mix((((_e2038 * _e2041) * (1f - (0.85f * _e2050))) * (0.35f + (0.65f * smoothstep(0.18f, 0.48f, _e2062)))), 0.7f, _e1764);
phi_7601_ = _e2067;
phi_7590_ = _e2008;
if _e1932 {
let _e2068 = pos;
param_311 = length((_e2068.xz - vec2<f32>(-0.1f, 1.2f)));
param_312 = 1.3f;
let _e2072 = sgLine_f((&param_311), (&param_312));
let _e2074 = n_3[1u];
let _e2078 = max(-(_e752), 0f);
phi_7601_ = mix(_e2067, ((1.4f * _e2072) * step(0.5f, _e2074)), _e2078);
phi_7590_ = (_e2008 * (1f - (0.75f * _e2078)));
}
let _e2084 = phi_7601_;
let _e2086 = phi_7590_;
let _e2087 = n_3[1u];
let _e2091 = n_3[1u];
let _e2096 = sgSun;
let _e2099 = n_3;
let _e2100 = sgL;
let _e2110 = sh[0u];
let _e2112 = sgSky;
let _e2114 = sgSun;
let _e2116 = pos;
param_313 = length((_e2116 - vec3<f32>(-0.9f, 0.6f, 2.2f)));
param_314 = 1.3f;
let _e2119 = sgLine_f((&param_313), (&param_314));
let _e2123 = sh[1u];
let _e2128 = sgSky;
let _e2131 = n_3[0u];
let _e2132 = pos[0u];
return ((_e1929 + ((_e1978 + vec3((max(_e2091, 0f) * 0.02f))) * (((((_e2096 * 2.1f) * _e2084) * clamp(((dot(_e2099, _e2100) + 0.02f) + (0.6f * max(-(_e752), 0f))), 0f, 1f)) * _e2110) + (((_e2112 * mix(_e2086, (0.75f + (0.2f * _e2087)), _e1764)) + ((_e2114 * 0.2f) * _e2119)) * _e2123)))) + ((_e2128 * _e2084) * max((_e2131 - (9f * abs((_e2132 + 2.6f)))), 0f)));
}
let _e2140 = sgDye;
let _e2144 = given.uOwn[4i];
let _e2147 = mix(vec3<f32>(0.028f, 0.022f, 0.03f), (_e2140 * 0.16f), vec3(abs(_e2144)));
let _e2148 = (_e1383 == 20i);
phi_4951_ = _e2148;
if !(_e2148) {
let _e2150 = pos;
if _e753 {
phi_7517_ = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e2155 = (2f * (1.0708f + (0.24f * _e752)));
phi_7517_ = vec2<f32>(sin(_e2155), -(cos(_e2155)));
}
let _e2161 = phi_7517_;
let _e2163 = (dot((_e2150.xy - vec2<f32>(-0.12f, 0.02f)), _e2161) > 0f);
phi_4943_ = _e2163;
if _e2163 {
let _e2165 = pos[1u];
phi_4943_ = (_e2165 < 0.04f);
}
let _e2168 = phi_4943_;
phi_4950_ = _e2168;
if _e2168 {
let _e2169 = pos[0u];
phi_4950_ = (_e2169 < 0.63f);
}
let _e2172 = phi_4950_;
phi_4951_ = _e2172;
}
let _e2174 = phi_4951_;
if _e2148 {
phi_7525_ = _e2147;
} else {
if (_e1606 && _e2174) {
let _e2176 = pos[0u];
let _e2178 = pos[0u];
let _e2181 = pos[1u];
param_315 = (0.5f + (0.5f * sin(((_e2176 * 78f) + (2.2f * sin(((_e2178 * 23f) + (_e2181 * 3f))))))));
let _e2190 = sgSq_f((&param_315));
phi_7526_ = (_e2147 * (0.25f + (1.2f * _e2190)));
} else {
phi_4996_ = _e1606;
if _e1606 {
let _e2194 = pos[0u];
phi_4996_ = (_e2194 < 0.4f);
}
let _e2197 = phi_4996_;
phi_5002_ = _e2197;
if _e2197 {
let _e2199 = pos[1u];
phi_5002_ = (_e2199 < 0f);
}
let _e2202 = phi_5002_;
if _e2202 {
let _e2203 = pos;
b_16 = (_e2203.xy * vec2<f32>(17f, 38f));
let _e2207 = b_16[1u];
let _e2208 = floor(_e2207);
let _e2215 = b_16[0u];
b_16[0u] = (_e2215 + (0.5f * (_e2208 - (floor((_e2208 / 2f)) * 2f))));
let _e2217 = b_16;
f_4 = abs((fract(_e2217) - vec2<f32>(0.5f, 0.5f)));
param_316 = floor(_e2217);
let _e2222 = hash21_f((&param_316));
let _e2227 = f_4[0u];
let _e2230 = f_4[1u];
phi_7527_ = ((vec3<f32>(0.17f, 0.095f, 0.065f) * (0.6f + (0.7f * _e2222))) * (1f - (0.6f * max(smoothstep(0.44f, 0.5f, _e2227), smoothstep(0.4f, 0.5f, _e2230)))));
} else {
phi_5055_ = _e1606;
if _e1606 {
let _e2236 = pos[0u];
phi_5055_ = (_e2236 < -0.12f);
}
let _e2239 = phi_5055_;
if _e2239 {
phi_7528_ = vec3<f32>(0.05f, 0.05f, 0.05f);
} else {
phi_7529_ = _e1759;
if _e1606 {
let _e2241 = pos[1u];
let _e2243 = pos[0u];
let _e2245 = pos[0u];
let _e2248 = fract(((_e2241 * 4.2f) + ((0.5f * _e2243) * _e2245)));
let _e2249 = pos[0u];
param_317 = length(vec2<f32>((_e2248 - 0.6f), (0.5f - abs((fract((_e2249 * 4f)) - 0.5f)))));
param_318 = 0.12f;
let _e2262 = sgLine_f((&param_317), (&param_318));
phi_7529_ = (((_e2147 + vec3<f32>(0.06f, 0.025f, 0.01f)) * select(0.15f, 1f, (_e2248 < 0.38f))) + (vec3<f32>(0.9f, 0.45f, 0.14f) * _e2262));
}
let _e2266 = phi_7529_;
phi_7528_ = _e2266;
}
let _e2268 = phi_7528_;
phi_7527_ = _e2268;
}
let _e2270 = phi_7527_;
phi_7526_ = _e2270;
}
let _e2272 = phi_7526_;
phi_7525_ = _e2272;
}
let _e2274 = phi_7525_;
let _e2275 = pos[0u];
let _e2277 = pos[1u];
param_319 = -0.06f;
param_320 = -0.22f;
param_321 = (_e2275 - (0.6f * _e2277));
let _e2280 = sgDn_f((&param_319), (&param_320), (&param_321));
let _e2281 = pos[1u];
let _e2284 = sgSun;
let _e2285 = n_3;
let _e2290 = sh[0u];
let _e2293 = sh[1u];
let _e2302 = sgSky;
let _e2304 = sh[1u];
let _e2307 = pos;
let _e2309 = (*power);
param_322 = (vec3<f32>(0.5f, -0.23f, 0.05f) - _e2307);
param_323 = _e2285;
param_324 = (_e2309 * select(0.024f, 0.24f, _e2174));
let _e2312 = sgBulb_f((&param_322), (&param_323), (&param_324));
let _e2314 = pos;
phi_5177_ = _e2174;
if !(_e2174) {
let _e2317 = pos[1u];
phi_5177_ = (_e2317 > 0.02f);
}
let _e2320 = phi_5177_;
param_325 = (vec3<f32>(-0.48f, -0.19f, 0.05f) - _e2314);
let _e2322 = n_3;
param_326 = _e2322;
param_327 = select(0.11f, 0f, _e2320);
let _e2323 = sgBulb_f((&param_325), (&param_326), (&param_327));
return (_e2274 * (((((((_e2284 * (((0.9f * clamp(dot(_e2285, _e1440), 0f, 1f)) * _e2290) + (0.16f * _e2293))) * (_e2280 * step(0f, _e2281))) * 0.6f) / vec3((0.25f + _e1431))) + ((_e2302 * 0.05f) * _e2304)) + _e2312) + (vec3<f32>(1f, 0.67f, 0.4f) * _e2323)));
}
fn sgKind_f(k_2: ptr<function, i32>, loud: ptr<function, f32>, base: ptr<function, f32>) {
var c_8: vec3<f32>;
let _e536 = (*k_2);
let _e539 = given.uKind[_e536];
c_8 = _e539;
let _e540 = (*k_2);
let _e541 = (*base);
let _e542 = (*base);
let _e544 = (*loud);
let _e545 = (*loud);
let _e550 = given.uCue;
let _e556 = given.uEnergy;
sgLv[_e540] = (((_e541 + ((1f - _e542) * max((_e544 * (1.6f - (0.6f * _e545))), (0.45f * _e550)))) * (0.62f + (0.85f * _e556))) * (1f + (0.35f * _e550)));
let _e564 = (*k_2);
let _e565 = sgPale;
let _e567 = c_8[0u];
let _e569 = c_8[1u];
let _e571 = c_8[2u];
let _e579 = given.uOwn[5i];
sgTint[_e564] = mix(_e565, (_e539 / vec3(max(max(_e567, max(_e569, _e571)), 0.05f))), vec3((0.42f - (0.2f * abs(_e579)))));
return;
}
fn sgBy_ff(low_1: ptr<function, f32>, mid_1: ptr<function, f32>, high_1: ptr<function, f32>, q_12: ptr<function, f32>) -> f32 {
var phi_7248_: f32;
let _e536 = (*q_12);
if (_e536 < 0f) {
let _e538 = (*mid_1);
let _e539 = (*low_1);
let _e540 = (*q_12);
phi_7248_ = mix(_e538, _e539, -(_e540));
} else {
let _e543 = (*mid_1);
let _e544 = (*high_1);
let _e545 = (*q_12);
phi_7248_ = mix(_e543, _e544, _e545);
}
let _e548 = phi_7248_;
return _e548;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_328: vec3<f32>;
var param_329: vec3<f32>;
var param_330: vec3<f32>;
var param_331: f32;
var param_332: vec3<f32>;
var param_333: vec3<f32>;
var param_334: vec3<f32>;
var param_335: f32;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: vec3<f32>;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: vec3<f32>;
var param_346: vec3<f32>;
var param_347: f32;
var param_348: vec3<f32>;
var param_349: vec3<f32>;
var param_350: vec3<f32>;
var param_351: f32;
var param_352: i32;
var param_353: f32;
var param_354: f32;
var param_355: i32;
var param_356: f32;
var param_357: f32;
var param_358: i32;
var param_359: f32;
var param_360: f32;
var param_361: i32;
var param_362: f32;
var param_363: f32;
var param_364: i32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var w_4: vec2<f32>;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var ro_2: vec3<f32>;
var at_2: array<vec3<f32>, 5>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var param_393: bool;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: vec2<f32>;
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: vec3<f32>;
var param_415: vec2<f32>;
var param_416: vec2<f32>;
var seen_1: vec4<f32>;
var param_417: i32;
var param_418: vec3<f32>;
var param_419: f32;
var param_420: vec4<f32>;
var param_421: i32;
var param_422: vec3<f32>;
var param_423: f32;
var param_424: vec4<f32>;
var param_425: i32;
var param_426: vec3<f32>;
var param_427: f32;
var param_428: vec4<f32>;
var param_429: i32;
var param_430: vec3<f32>;
var param_431: f32;
var param_432: vec4<f32>;
var param_433: i32;
var param_434: vec3<f32>;
var param_435: f32;
var param_436: vec4<f32>;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var q_13: vec3<f32>;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: vec3<f32>;
var param_460: vec2<f32>;
var phi_7602_: f32;
var phi_7603_: vec2<f32>;
var phi_7604_: vec2<f32>;
var phi_7606_: vec2<f32>;
var phi_7607_: vec2<f32>;
var phi_7658_: f32;
var phi_7640_: f32;
var phi_7624_: vec2<f32>;
var phi_7616_: f32;
var phi_7608_: vec3<f32>;
var phi_7614_: f32;
var phi_7644_: vec2<f32>;
var phi_7670_: vec2<f32>;
var phi_7672_: vec2<f32>;
var phi_7673_: vec2<f32>;
let _e672 = given.uVar;
let _e673 = (_e672 > 0.5f);
let _e676 = given.uRes[1u];
sgPx = (1f / _e676);
let _e680 = given.uOwn[0i];
let _e683 = given.uOwn[1i];
let _e686 = given.uOwn[3i];
let _e689 = given.uOwn[5i];
let _e691 = given.uLevel;
let _e692 = (0.5f * _e691);
let _e695 = given.uCue;
let _e699 = given.uHits;
let _e701 = (((0.3f + _e692) + (0.5f * _e695)) + (0.45f * _e699));
let _e709 = select(0f, 0.2f, _e673);
param_328 = vec3<f32>(0.75f, 0.95f, 1.2f);
param_329 = vec3<f32>(1f, 1f, 1f);
param_330 = vec3<f32>(0.92f, 1.06f, 0.7f);
param_331 = _e683;
let _e710 = sgBy_f((&param_328), (&param_329), (&param_330), (&param_331));
let _e714 = (_e710 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.1f, 0.85f, 0.6f), vec3(max(_e689, 0f))));
param_332 = vec3<f32>(0.2f, 0.27f, 0.42f);
param_333 = vec3<f32>(1f, 0.77f, 0.46f);
param_334 = vec3<f32>(1.3f, 1.2f, 1.04f);
param_335 = _e680;
let _e715 = sgBy_f((&param_332), (&param_333), (&param_334), (&param_335));
sgSun = (_e714 * _e715);
param_336 = vec3<f32>(0.11f, 0.17f, 0.3f);
param_337 = vec3<f32>(0.66f, 0.66f, 0.6f);
param_338 = vec3<f32>(1.35f, 1.42f, 1.5f);
param_339 = _e680;
let _e717 = sgBy_f((&param_336), (&param_337), (&param_338), (&param_339));
sgSky = (_e714 * _e717);
param_340 = 0.2f;
param_341 = 0.15f;
param_342 = 0.36f;
param_343 = _e680;
let _e719 = sgBy_ff((&param_340), (&param_341), (&param_342), (&param_343));
let _e721 = given.uTime;
sgL = normalize(vec3<f32>(-0.5f, (_e719 + (0.02f * sin((_e721 * 0.02f)))), -0.86f));
param_344 = vec3<f32>(0.1f, 0.15f, 0.11f);
param_345 = vec3<f32>(0.47f, 0.41f, 0.27f);
param_346 = vec3<f32>(0.66f, 0.4f, 0.34f);
let _e730 = given.uOwn[4i];
param_347 = _e730;
let _e731 = sgBy_f((&param_344), (&param_345), (&param_346), (&param_347));
sgDye = _e731;
param_348 = vec3<f32>(0.4f, 0.75f, 1f);
param_349 = vec3<f32>(0.88f, 0.95f, 1f);
param_350 = vec3<f32>(1f, 0.75f, 0.42f);
param_351 = _e689;
let _e732 = sgBy_f((&param_348), (&param_349), (&param_350), (&param_351));
sgPale = (_e714 * _e732);
param_352 = 0i;
let _e735 = given.uDrone;
param_353 = _e735;
param_354 = _e709;
sgKind_f((&param_352), (&param_353), (&param_354));
let _e737 = given.uPad;
let _e739 = given.uMic;
if _e673 {
phi_7602_ = _e709;
} else {
phi_7602_ = (0.09f + (0.04f * sin((_e721 * 0.35f))));
}
let _e747 = phi_7602_;
param_355 = 1i;
param_356 = max(_e737, (0.7f * _e739));
param_357 = _e747;
sgKind_f((&param_355), (&param_356), (&param_357));
param_358 = 2i;
let _e749 = given.uTexture;
param_359 = _e749;
param_360 = _e709;
sgKind_f((&param_358), (&param_359), (&param_360));
param_361 = 3i;
let _e751 = given.uPhrase;
param_362 = _e751;
param_363 = _e709;
sgKind_f((&param_361), (&param_362), (&param_363));
param_364 = 4i;
param_365 = _e699;
param_366 = max(_e709, 0.07f);
sgKind_f((&param_364), (&param_365), (&param_366));
param_367 = 0.02f;
param_368 = 0.38f;
param_369 = 0.8f;
param_370 = _e689;
let _e753 = sgBy_ff((&param_367), (&param_368), (&param_369), (&param_370));
sgFill = _e753;
param_371 = 0f;
param_372 = 1f;
param_373 = 1.9f;
param_374 = _e683;
let _e754 = sgBy_ff((&param_371), (&param_372), (&param_373), (&param_374));
sgLeaf = _e754;
let _e756 = given.uLoop;
sgTurn = ((0.45f * sin((6.2831855f * _e756))) + (0.6f * sin((_e721 * 0.021f))));
sgLight = vec3<f32>(0f, 0f, 0f);
sgVeil = 0f;
let _e764 = (*p_5);
w_4 = _e764;
let _e766 = (*p_5)[0u];
let _e769 = (*p_5)[1u];
let _e771 = ((_e766 + 0.79f) - (0.09f * _e769));
let _e772 = (*p_5)[0u];
let _e774 = (*p_5)[1u];
let _e776 = ((_e772 - 0.475f) - (0.05f * _e774));
let _e779 = given.uOwn[2i];
let _e783 = min(exp2((0.5f * _e779)), select(2f, 1.22f, _e673));
if _e673 {
param_375 = 0.72f;
param_376 = 1f;
param_377 = 1.28f;
param_378 = _e686;
let _e784 = sgBy_ff((&param_375), (&param_376), (&param_377), (&param_378));
let _e785 = (*p_5);
let _e789 = ((_e785 * _e784) + (vec2<f32>(-0.1f, 0.06f) * min(_e686, 0f)));
w_4 = _e789;
let _e790 = sgPx;
sgPx = (_e790 * _e784);
let _e798 = vec3<f32>((0.15f + (0.02f * sin((_e721 * 0.04f)))), (0.17f + (0.12f * _e686)), -1.9f);
ro_2 = _e798;
let _e807 = given.uOwn[6i];
let _e808 = (_e807 == 0f);
if _e808 {
phi_7603_ = vec2<f32>(0.8776f, -0.4794f);
} else {
let _e810 = (1.0708f + (0.24f * _e807));
phi_7603_ = vec2<f32>(sin(_e810), -(cos(_e810)));
}
let _e816 = phi_7603_;
let _e817 = dot((_e789 - vec2<f32>(-0.12f, 0.02f)), _e816);
let _e818 = sgPx;
let _e822 = w_4;
if _e808 {
phi_7604_ = vec2<f32>(0.8415f, 0.5403f);
} else {
let _e826 = (2f * (1.0708f + (0.24f * _e807)));
phi_7604_ = vec2<f32>(sin(_e826), -(cos(_e826)));
}
let _e832 = phi_7604_;
let _e834 = sgPx;
if (_e817 > 0f) {
let _e840 = w_4;
if _e808 {
phi_7606_ = vec2<f32>(0.8776f, -0.4794f);
} else {
let _e843 = (1.0708f + (0.24f * _e807));
phi_7606_ = vec2<f32>(sin(_e843), -(cos(_e843)));
}
let _e849 = phi_7606_;
phi_7607_ = (_e840 - (_e849 * (2f * _e817)));
} else {
let _e852 = w_4;
phi_7607_ = _e852;
}
let _e854 = phi_7607_;
at_2 = array<vec3<f32>, 5>(vec3<f32>(-0.655f, 0.02f, 0.19f), vec3<f32>(-0.365f, 0.145f, 0.24f), vec3<f32>(-0.45f, 0.25f, 0.16f), vec3<f32>(-0.51f, 0.19f, 0.19f), vec3<f32>(-0.255f, 0.145f, 0.17f));
sgB = array<f32, 66>(-0.96f, -0.015f, 0.1f, 0.84f, 0.035f, 0.4f, 0.65f, -0.28f, 0.1f, 0.03f, 0.32f, 0.4f, 1.4f, -0.2f, 0.1f, 0.75f, 0.03f, 0.4f, -0.86f, 0.4f, 0.1f, 0.012f, 0.4f, 0.4f, -0.55f, 0.32f, 0.5f, 0.32f, 0.31f, 0.01f, -0.35f, 0.135f, 0.05f, 0.14f, 0.009f, 0.1f, -0.46f, 0.07f, 0.05f, 0.008f, 0.06f, 0.08f, -0.24f, 0.07f, 0.05f, 0.008f, 0.06f, 0.08f, -0.3f, -0.3f, 0.1f, 0.018f, 0.26f, 0.3f, -0.66f, -0.3f, 0.1f, 0.018f, 0.26f, 0.3f, -0.86f, -0.085f, 0f, 0.7f, 0.015f, 0.02f);
phi_7658_ = (clamp(((_e817 / _e818) + 0.5f), 0f, 1f) * clamp(((dot((_e822 - vec2<f32>(-0.12f, 0.02f)), _e832) / _e834) + 0.5f), 0f, 1f));
phi_7640_ = _e817;
phi_7624_ = _e854;
phi_7616_ = 0f;
phi_7608_ = normalize((vec3<f32>(_e789.x, _e789.y, 0f) - _e798));
} else {
param_379 = 0f;
param_380 = 0.06f;
param_381 = 0.13f;
param_382 = _e686;
let _e855 = sgBy_ff((&param_379), (&param_380), (&param_381), (&param_382));
param_383 = 0.85f;
param_384 = 1.35f;
param_385 = 2.1f;
param_386 = _e686;
let _e859 = sgBy_ff((&param_383), (&param_384), (&param_385), (&param_386));
param_387 = -1.75f;
param_388 = -2.3f;
param_389 = -3.1f;
param_390 = _e686;
let _e860 = sgBy_ff((&param_387), (&param_388), (&param_389), (&param_390));
ro_2 = vec3<f32>((0.08f * sin((_e721 * 0.03f))), _e859, _e860);
let _e862 = (*p_5)[0u];
let _e863 = (*p_5)[1u];
let _e867 = (*p_5);
let _e868 = sgPx;
at_2 = array<vec3<f32>, 5>(vec3<f32>(-1.28f, 0f, 1.7f), vec3<f32>(0f, 0.75f, 1.1f), vec3<f32>(0f, 1.5f, 1f), vec3<f32>(0.78f, 1.72f, 1.4f), vec3<f32>(1.72f, 0.48f, 0.4f));
sgB = array<f32, 66>(0f, 0.71f, 1.1f, 0.66f, 0.04f, 0.42f, -0.56f, 0.32f, 0.8f, 0.035f, 0.32f, 0.035f, 0.56f, 0.32f, 0.8f, 0.035f, 0.32f, 0.035f, -0.56f, 0.32f, 1.4f, 0.035f, 0.32f, 0.035f, 0.56f, 0.32f, 1.4f, 0.035f, 0.32f, 0.035f, 1.38f, 0.24f, 2.75f, 0.31f, 0.24f, 0.2f, 1.38f, 1f, 2.8f, 0.22f, 0.6f, 0.16f, 1.38f, 1.96f, 2.75f, 0.28f, 0.36f, 0.2f, 1.8f, 0.45f, 0.4f, 0.27f, 0.03f, 0.26f, 2.04f, 0.95f, 0.4f, 0.03f, 0.55f, 0.26f, 1.6f, 0.21f, 0.2f, 0.025f, 0.21f, 0.025f);
let _e876 = given.uOwn[6i];
if (_e876 < 0f) {
let _e880 = (4f * max(-(_e876), 0f));
let _e882 = sgB[1i];
sgB[1i] = (_e882 - _e880);
let _e885 = sgB[7i];
sgB[7i] = (_e885 - _e880);
let _e888 = sgB[13i];
sgB[13i] = (_e888 - _e880);
let _e891 = sgB[19i];
sgB[19i] = (_e891 - _e880);
let _e894 = sgB[25i];
sgB[25i] = (_e894 - _e880);
let _e897 = sgB[31i];
sgB[31i] = (_e897 - _e880);
let _e900 = sgB[37i];
sgB[37i] = (_e900 - _e880);
let _e903 = sgB[43i];
sgB[43i] = (_e903 - _e880);
let _e906 = sgB[49i];
sgB[49i] = (_e906 - _e880);
let _e909 = sgB[55i];
sgB[55i] = (_e909 - _e880);
let _e912 = sgB[61i];
sgB[61i] = (_e912 - _e880);
let _e916 = at_2[1i][1u];
at_2[1i][1u] = max((_e916 - _e880), 0f);
let _e921 = at_2[4i][1u];
at_2[4i][1u] = max((_e921 - _e880), 0f);
}
phi_7658_ = 1f;
phi_7640_ = 0f;
phi_7624_ = (_e867 + (vec2<f32>(0f, 0.007f) * clamp(((_e776 / _e868) + 0.5f), 0f, 1f)));
phi_7616_ = _e855;
phi_7608_ = normalize(vec3<f32>(_e862, (_e863 - _e855), 1.15f));
}
let _e925 = phi_7658_;
let _e927 = phi_7640_;
let _e929 = phi_7624_;
let _e931 = phi_7616_;
let _e933 = phi_7608_;
let _e934 = ro_2;
param_391 = _e934;
param_392 = _e933;
param_393 = _e673;
param_394 = _e701;
let _e935 = sgRoom_f((&param_391), (&param_392), (&param_393), (&param_394));
if _e673 {
param_395 = 0f;
param_396 = -0.2f;
let _e937 = w_4[0u];
param_397 = _e937;
let _e938 = sgDn_f((&param_395), (&param_396), (&param_397));
phi_7614_ = _e938;
} else {
phi_7614_ = 1f;
}
let _e940 = phi_7614_;
let _e942 = (_e935 * mix(1f, (mix(1f, 0.3f, (_e695 * (2f - _e695))) * (1f + (0.55f * min(_e689, 0f)))), _e940));
let _e943 = !(_e673);
if _e943 {
let _e945 = at_2[0i];
let _e947 = ro_2;
let _e950 = ((_e945.xy - _e947.xy) * 1.15f);
let _e956 = at_2[0i][2u];
let _e958 = ro_2[2u];
at_2[0i] = ((vec3<f32>(_e950.x, _e950.y, 1.15f) / vec3((_e956 - _e958))) + vec3<f32>(0f, _e931, 0f));
}
let _e966 = at_2[0i][2u];
at_2[0i][2u] = (_e966 * _e783);
let _e968 = sgPx;
let _e969 = at_2[0i][2u];
sgE = (_e968 / _e969);
let _e972 = at_2[0i];
let _e975 = at_2[0i][2u];
param_398 = ((_e929 - _e972.xy) / vec2(_e975));
sgWood_f((&param_398));
if _e943 {
let _e979 = at_2[1i];
let _e981 = ro_2;
let _e984 = ((_e979.xy - _e981.xy) * 1.15f);
let _e990 = at_2[1i][2u];
let _e992 = ro_2[2u];
at_2[1i] = ((vec3<f32>(_e984.x, _e984.y, 1.55f) / vec3((_e990 - _e992))) + vec3<f32>(0f, _e931, 0f));
}
let _e1000 = at_2[1i][2u];
at_2[1i][2u] = (_e1000 * _e783);
let _e1002 = sgPx;
let _e1003 = at_2[1i][2u];
sgE = (_e1002 / _e1003);
let _e1006 = at_2[1i];
let _e1009 = at_2[1i][2u];
param_399 = ((_e929 - _e1006.xy) / vec2(_e1009));
sgLilac_f((&param_399));
if _e943 {
let _e1013 = at_2[2i];
let _e1015 = ro_2;
let _e1018 = ((_e1013.xy - _e1015.xy) * 1.15f);
let _e1024 = at_2[2i][2u];
let _e1026 = ro_2[2u];
at_2[2i] = ((vec3<f32>(_e1018.x, _e1018.y, 1.15f) / vec3((_e1024 - _e1026))) + vec3<f32>(0f, _e931, 0f));
}
let _e1034 = at_2[2i][2u];
at_2[2i][2u] = (_e1034 * _e783);
let _e1036 = sgPx;
let _e1037 = at_2[2i][2u];
sgE = (_e1036 / _e1037);
let _e1040 = at_2[2i];
let _e1043 = at_2[2i][2u];
param_400 = ((_e929 - _e1040.xy) / vec2(_e1043));
sgPetals_f((&param_400));
if _e943 {
let _e1047 = at_2[3i];
let _e1049 = ro_2;
let _e1052 = ((_e1047.xy - _e1049.xy) * 1.15f);
let _e1058 = at_2[3i][2u];
let _e1060 = ro_2[2u];
at_2[3i] = ((vec3<f32>(_e1052.x, _e1052.y, 1.15f) / vec3((_e1058 - _e1060))) + vec3<f32>(0f, _e931, 0f));
}
let _e1068 = at_2[3i][2u];
at_2[3i][2u] = (_e1068 * _e783);
let _e1070 = sgPx;
let _e1071 = at_2[3i][2u];
sgE = (_e1070 / _e1071);
let _e1074 = at_2[3i];
let _e1077 = at_2[3i][2u];
param_401 = ((_e929 - _e1074.xy) / vec2(_e1077));
sgCages_f((&param_401));
if _e943 {
let _e1081 = at_2[4i];
let _e1083 = ro_2;
let _e1086 = ((_e1081.xy - _e1083.xy) * 1.15f);
let _e1092 = at_2[4i][2u];
let _e1094 = ro_2[2u];
at_2[4i] = ((vec3<f32>(_e1086.x, _e1086.y, 1.15f) / vec3((_e1092 - _e1094))) + vec3<f32>(0f, _e931, 0f));
}
let _e1102 = at_2[4i][2u];
at_2[4i][2u] = (_e1102 * _e783);
let _e1104 = sgPx;
let _e1105 = at_2[4i][2u];
sgE = (_e1104 / _e1105);
let _e1108 = at_2[4i];
let _e1111 = at_2[4i][2u];
param_402 = ((_e929 - _e1108.xy) / vec2(_e1111));
sgLamp_f((&param_402));
if _e943 {
let _e1114 = sgPx;
let _e1117 = clamp(((_e771 / _e1114) + 0.5f), 0f, 1f);
let _e1118 = (*p_5)[0u];
let _e1120 = (*p_5)[1u];
let _e1124 = given.uTravel;
let _e1128 = (((_e1118 * 0.9f) - (_e1120 * 0.42f)) + (0.5f * sin((_e1124 * 0.04f))));
let _e1129 = sgPx;
let _e1131 = ((0.8f * _e1129) + 0.0005f);
let _e1132 = sgVeil;
let _e1138 = sgLight;
param_403 = _e1128;
param_404 = 0.2f;
let _e1144 = sgLine_f((&param_403), (&param_404));
param_405 = _e776;
param_406 = _e1131;
let _e1150 = sgLine_f((&param_405), (&param_406));
param_407 = _e771;
param_408 = _e1131;
let _e1151 = sgLine_f((&param_407), (&param_408));
let _e1154 = (*p_5)[1u];
let _e1164 = (*p_5)[1u];
param_409 = (_e1164 + _e771);
let _e1166 = sgGlints_f((&param_409));
param_410 = _e776;
param_411 = 0.01f;
let _e1168 = sgLine_f((&param_410), (&param_411));
param_412 = _e771;
param_413 = 0.01f;
let _e1169 = sgLine_f((&param_412), (&param_413));
param_414 = (mix(mix(((_e942 * (1f - ((0.55f * clamp(_e1132, 0f, 1f)) * _e1117))) + (_e1138 * _e1117)), vec3<f32>(0.21000001f, 0.264f, 0.3f), vec3((((_e1117 * 0.05f) * (0.7f + _e691)) * _e1144))), (vec3<f32>(0.7f, 0.88f, 1f) * (0.55f + _e692)), vec3(((_e1150 + (0.6f * _e1151)) * (0.45f + (0.3f * sin(((_e1154 * 7f) + (2f * _e1128)))))))) + ((vec3<f32>(0.7f, 0.88f, 1f) * _e1166) * (_e1168 + _e1169)));
let _e1173 = (*p_5);
param_415 = _e1173;
let _e1174 = sgPrint_f((&param_414), (&param_415));
return _e1174;
}
let _e1175 = w_4;
param_416 = ((_e1175 * 5f) + (sin((vec2<f32>(0.05f, 0.04f) * _e721)) * 0.3f));
let _e1181 = noise_f((&param_416));
let _e1185 = given.uSpace;
let _e1189 = w_4;
let _e1193 = given.uOwn[6i];
let _e1194 = (_e1193 == 0f);
if _e1194 {
phi_7644_ = vec2<f32>(0.8776f, -0.4794f);
} else {
let _e1196 = (1.0708f + (0.24f * _e1193));
phi_7644_ = vec2<f32>(sin(_e1196), -(cos(_e1196)));
}
let _e1202 = phi_7644_;
let _e1204 = (_e1189 - (_e1202 * (2f * _e927)));
let _e1205 = w_4;
let _e1210 = vec4<f32>(_e1204.x, _e1204.y, _e1205.x, _e1205.y);
seen_1 = _e1210;
let _e1216 = ((_e1210.yw - vec2<f32>(0.3f, 0.3f)) / max((vec2<f32>(1.75f, 1.75f) - _e1210.xz), vec2<f32>(0.05f, 0.05f)));
seen_1[1u] = _e1216.x;
seen_1[3u] = _e1216.y;
param_417 = 0i;
let _e1221 = at_2[0i];
param_418 = _e1221;
param_419 = 1.3f;
let _e1222 = seen_1;
param_420 = _e1222;
let _e1223 = sgRay_f((&param_417), (&param_418), (&param_419), (&param_420));
param_421 = 1i;
let _e1224 = at_2[1i];
param_422 = _e1224;
param_423 = 0.5f;
let _e1225 = seen_1;
param_424 = _e1225;
let _e1226 = sgRay_f((&param_421), (&param_422), (&param_423), (&param_424));
param_425 = 2i;
let _e1228 = at_2[2i];
param_426 = _e1228;
param_427 = 0.2f;
let _e1229 = seen_1;
param_428 = _e1229;
let _e1230 = sgRay_f((&param_425), (&param_426), (&param_427), (&param_428));
param_429 = 3i;
let _e1232 = at_2[3i];
param_430 = _e1232;
param_431 = 0.35f;
let _e1233 = seen_1;
param_432 = _e1233;
let _e1234 = sgRay_f((&param_429), (&param_430), (&param_431), (&param_432));
param_433 = 4i;
let _e1236 = at_2[4i];
param_434 = _e1236;
param_435 = 0.45f;
let _e1237 = seen_1;
param_436 = _e1237;
let _e1238 = sgRay_f((&param_433), (&param_434), (&param_435), (&param_436));
let _e1243 = sgVeil;
let _e1249 = sgLight;
let _e1253 = w_4[1u];
param_437 = 0.66f;
param_438 = 0.6f;
let _e1259 = w_4[0u];
param_439 = _e1259;
let _e1260 = sgDn_f((&param_437), (&param_438), (&param_439));
let _e1266 = w_4[0u];
let _e1268 = w_4[1u];
let _e1273 = length(vec2<f32>((_e1266 - 0.525f), (abs((_e1268 + 0.2375f)) - 0.1625f)));
let _e1274 = w_4;
let _e1276 = length((_e1274 - vec2<f32>(-0.48f, -0.19f)));
param_440 = _e1273;
param_441 = 0.0105f;
let _e1278 = sgLine_f((&param_440), (&param_441));
param_442 = _e1273;
param_443 = 0.045f;
let _e1280 = sgLine_f((&param_442), (&param_443));
param_444 = _e1276;
param_445 = 0.012f;
let _e1285 = sgLine_f((&param_444), (&param_445));
param_446 = _e1276;
param_447 = 0.08f;
let _e1286 = sgLine_f((&param_446), (&param_447));
if _e1194 {
phi_7670_ = vec2<f32>(0.8776f, -0.4794f);
} else {
let _e1293 = (1.0708f + (0.24f * _e1193));
phi_7670_ = vec2<f32>(sin(_e1293), -(cos(_e1293)));
}
let _e1299 = phi_7670_;
let _e1300 = dot(_e933.xy, _e1299);
let _e1301 = sgPx;
let _e1303 = (0.004f + (11f * _e1301));
let _e1304 = ro_2;
if _e1194 {
phi_7672_ = vec2<f32>(0.8776f, -0.4794f);
} else {
let _e1308 = (1.0708f + (0.24f * _e1193));
phi_7672_ = vec2<f32>(sin(_e1308), -(cos(_e1308)));
}
let _e1314 = phi_7672_;
let _e1322 = (_e1304 - ((_e933 * dot((_e1304.xy - vec2<f32>(-0.12f, 0.02f)), _e1314)) / vec3((_e1300 + select(0.0001f, -0.0001f, (_e1300 < 0f))))));
q_13 = _e1322;
if _e1194 {
phi_7673_ = vec2<f32>(0.4794f, 0.8776f);
} else {
let _e1326 = (1.0708f + (0.24f * _e1193));
phi_7673_ = vec2<f32>(cos(_e1326), sin(_e1326));
}
let _e1331 = phi_7673_;
let _e1332 = dot((_e1322.xy - vec2<f32>(-0.12f, 0.02f)), _e1331);
let _e1335 = q_13[2u];
let _e1339 = given.uTravel;
let _e1345 = q_13[2u];
let _e1349 = q_13[2u];
param_448 = _e1349;
param_449 = -0.28f;
param_450 = 0.5f;
param_451 = (2f * _e1303);
let _e1350 = sgSpan_f((&param_448), (&param_449), (&param_450), (&param_451));
param_452 = (_e1332 - 0.3f);
param_453 = 0.2f;
let _e1355 = sgLine_f((&param_452), (&param_453));
param_454 = _e1332;
let _e1359 = sgGlints_f((&param_454));
let _e1361 = q_13[2u];
param_455 = (_e1361 + 0.28f);
param_456 = _e1303;
let _e1363 = sgLine_f((&param_455), (&param_456));
let _e1366 = q_13[2u];
param_457 = (_e1366 - 0.5f);
param_458 = _e1303;
let _e1368 = sgLine_f((&param_457), (&param_458));
param_459 = ((((((_e942 * (1f - (clamp(_e1243, 0f, 1f) * mix(0.3f, 0.9f, _e925)))) + ((_e1249 * max(((0.42f * step(_e927, 0f)) * step(-0.02f, _e1253)), _e925)) * _e1260)) + ((((((_e1223 + _e1226) + _e1230) + _e1234) + (_e1238 * (1f + (1.6f * _e699)))) * _e925) * ((0.5f + (0.5f * _e1181)) * (0.8f + (0.6f * _e1185))))) + ((vec3<f32>(1f, 0.92f, 0.76f) * _e701) * ((2f * _e1278) + (0.25f * _e1280)))) + (vec3<f32>(1f, 0.6f, 0.22f) * (_e1285 + (0.1f * _e1286)))) + (((vec3<f32>(0.7f, 0.88f, 1f) * smoothstep(0f, 0.004f, _e1332)) * step(-1f, _e1345)) * (((_e1350 * ((0.05f + (0.03f * sin((((_e1332 * 9f) - (_e1335 * 5f)) + (_e1339 * 0.12f))))) + ((0.1f * _e691) * _e1355))) + ((0.7f + _e1359) * _e1363)) + (0.2f * _e1368))));
let _e1373 = (*p_5);
param_460 = _e1373;
let _e1374 = sgPrint_f((&param_459), (&param_460));
return _e1374;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_461: f32;
var phi_7677_: f32;
let _e536 = given.uStand[0u];
param_461 = _e536;
let _e537 = rot_f((&param_461));
let _e538 = (*p_6);
(*p_6) = (_e537 * _e538);
let _e542 = given.uBend[0u];
if (_e542 > 1.5f) {
let _e544 = (6.2831855f / _e542);
let _e545 = (*p_6);
let _e546 = length(_e545);
if (_e546 > 0.00001f) {
let _e549 = (*p_6)[1u];
let _e551 = (*p_6)[0u];
phi_7677_ = atan2(_e549, _e551);
} else {
phi_7677_ = 0f;
}
let _e554 = phi_7677_;
let _e561 = abs(((_e554 - (floor((_e554 / _e544)) * _e544)) - (3.1415927f / _e542)));
(*p_6) = (vec2<f32>(cos(_e561), sin(_e561)) * _e546);
}
let _e568 = given.uBend[1u];
let _e570 = (*p_6);
let _e571 = (*p_6);
let _e576 = (*p_6);
(*p_6) = (_e576 * max(0.2f, (1f + ((0.55f * _e568) * dot(_e570, _e571)))));
let _e580 = given.uBend[2u];
let _e583 = (*p_6)[1u];
let _e586 = given.uTime;
let _e590 = (*p_6)[1u];
let _e598 = (*p_6)[0u];
let _e603 = (*p_6)[0u];
let _e612 = (*p_6);
(*p_6) = (_e612 + (vec2<f32>((sin(((_e583 * 9f) + (_e586 * 0.53f))) + (0.6f * sin(((_e590 * 21f) - (_e586 * 0.71f))))), (sin(((_e598 * 8f) - (_e586 * 0.47f))) + (0.6f * sin(((_e603 * 19f) + (_e586 * 0.67f)))))) * (0.02f * _e580)));
let _e614 = (*p_6);
let _e617 = given.uStand[3u];
let _e621 = given.uStand;
return ((_e614 / vec2(_e617)) + _e621.yz);
}
fn main_1() {
var param_462: vec2<f32>;
var param_463: vec2<f32>;
var param_464: vec3<f32>;
var param_465: vec2<f32>;
var param_466: vec3<f32>;
var param_467: f32;
var param_468: vec3<f32>;
var param_469: vec2<f32>;
var phi_7246_: vec2<f32>;
var phi_7247_: vec3<f32>;
let _e541 = gl_FragCoord_1[0u];
let _e544 = given.uRes[1u];
let _e546 = gl_FragCoord_1[1u];
let _e548 = gl_FragCoord_1;
let _e553 = vec4<f32>(_e541, (_e544 - _e546), _e548.z, _e548.w).xy;
let _e555 = given.uRes;
let _e559 = ((_e553 - (_e555 * 0.5f)) / vec2(_e544));
let _e561 = given.uSize;
let _e564 = (_e559 / vec2((0.5f + _e561)));
let _e566 = given.uWorld;
let _e567 = (_e566 > 0.5f);
phi_7246_ = _e564;
if _e567 {
param_462 = _e564;
let _e568 = worldStand_f((&param_462));
phi_7246_ = _e568;
}
let _e570 = phi_7246_;
param_463 = _e570;
let _e571 = render_f((&param_463));
let _e572 = max(_e571, vec3<f32>(0f, 0f, 0f));
phi_7247_ = _e572;
if _e567 {
param_464 = _e572;
param_465 = _e559;
let _e573 = worldColour_f((&param_464), (&param_465));
phi_7247_ = _e573;
}
let _e575 = phi_7247_;
param_466 = _e575;
let _e577 = given.uHue;
param_467 = _e577;
let _e578 = hueShift_f((&param_466), (&param_467));
param_468 = _e578;
let _e579 = grade_f((&param_468));
let _e581 = given.uTime;
param_469 = (_e553 + vec2((fract(_e581) * 91.7f)));
let _e586 = hash21_f((&param_469));
let _e591 = clamp((_e579 + vec3(((_e586 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e591.x, _e591.y, _e591.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
