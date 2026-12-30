const table_0: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(-0.425f, 0.046f, 0.052f, 0.042f), vec4<f32>(-0.335f, 0.03f, 0.062f, 0.032f), vec4<f32>(-0.272f, 0.025f, 0.034f, 0.028f), vec4<f32>(-0.212f, 0.021f, 0.026f, 0.022f), vec4<f32>(0.3f, 0.05f, 0.056f, 0.046f), vec4<f32>(-0.53f, 0.04f, 0.044f, 0.044f));
const table_1: array<vec4<f32>, 7> = array<vec4<f32>, 7>(vec4<f32>(1.12f, 0.36f, 2.35f, 0.12f), vec4<f32>(1f, 0.93f, 2.4f, -0.22f), vec4<f32>(0.36f, 0.22f, 2.45f, 0.3f), vec4<f32>(0.98f, 0.19f, 1.45f, -0.35f), vec4<f32>(-0.95f, 0.3f, 2.6f, -0.1f), vec4<f32>(-0.9f, 0.76f, 2.62f, 0.2f), vec4<f32>(0f, 2f, 2.2f, 0f));
const table_2: array<vec3<f32>, 7> = array<vec3<f32>, 7>(vec3<f32>(0.44f, 0.36f, 0.4f), vec3<f32>(0.33f, 0.21f, 0.28f), vec3<f32>(0.28f, 0.22f, 0.26f), vec3<f32>(0.28f, 0.19f, 0.22f), vec3<f32>(0.42f, 0.3f, 0.3f), vec3<f32>(0.28f, 0.16f, 0.22f), vec3<f32>(1.3f, 0.08f, 0.07f));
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
var<private> urAp: f32;
var<private> urB: f32;
var<private> urSun: f32;
var<private> urLow: vec3<f32>;
var<private> urZen: vec3<f32>;
var<private> urEarth: vec3<f32>;
var<private> urWet: f32;
var<private> urRd: vec3<f32>;
var<private> urRo: vec3<f32>;
var<private> urPx: f32;
var<private> urOwn: vec3<f32>;
var<private> urAo: f32;
var<private> urDayIn: vec3<f32>;
var<private> urQ: vec3<f32>;
var<private> urN: vec3<f32>;
var<private> urBn: vec3<f32>;
var<private> urAlb: vec3<f32>;
var<private> urT: f32;
var<private> urWall: f32;
var<private> urShade: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e556 = (*p);
(*p) = fract((_e556 * vec2<f32>(105.354f, 406.228f)));
let _e559 = (*p);
let _e560 = (*p);
let _e563 = (*p);
(*p) = (_e563 + vec2(dot(_e559, (_e560 + vec2<f32>(47.04f, 47.04f)))));
let _e567 = (*p)[0u];
let _e569 = (*p)[1u];
return fract((_e567 * _e569));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e556 = (*c);
let _e564 = (*c)[2u];
let _e568 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e556.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e568)) * _e564);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e558 = (*c_1);
let _e563 = (*c_1);
let _e569 = (*c_1)[2u];
let _e571 = (*c_1)[1u];
let _e574 = mix(vec4<f32>(_e558.z, _e558.y, -1f, 0.6666667f), vec4<f32>(_e563.y, _e563.z, 0f, -0.33333334f), vec4(step(_e569, _e571)));
q = _e574;
let _e577 = (*c_1)[0u];
let _e582 = (*c_1)[0u];
let _e587 = q[0u];
let _e588 = (*c_1)[0u];
r = mix(vec4<f32>(_e574.x, _e574.y, _e574.w, _e577), vec4<f32>(_e582, _e574.y, _e574.z, _e574.x), vec4(step(_e587, _e588)));
let _e593 = r[0u];
let _e595 = r[3u];
let _e597 = r[1u];
let _e599 = (_e593 - min(_e595, _e597));
let _e601 = r[2u];
let _e602 = r[3u];
let _e603 = r[1u];
let _e610 = r[0u];
let _e613 = r[0u];
return vec3<f32>(abs((_e601 + ((_e602 - _e603) / ((6f * _e599) + 0.000001f)))), (_e599 / (_e610 + 0.000001f)), _e613);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6785_: bool;
let _e560 = given.uCalm;
let _e561 = (_e560 <= 0f);
phi_6785_ = _e561;
if _e561 {
let _e563 = given.uPull;
phi_6785_ = (_e563 <= 0f);
}
let _e566 = phi_6785_;
if _e566 {
let _e567 = (*c_2);
return _e567;
}
let _e568 = (*c_2);
param = _e568;
let _e569 = gradeToHsv_f((&param));
h = _e569;
let _e571 = given.uArcMid;
let _e573 = given.uArcWide;
let _e575 = h[0u];
let _e583 = h[1u];
let _e586 = h[2u];
param_1 = vec3<f32>(fract((_e571 + (_e573 * sin((6.2831855f * (_e575 - 0.32f)))))), (_e583 * 0.9f), _e586);
let _e588 = gradeToRgb_f((&param_1));
let _e589 = (*c_2);
let _e591 = given.uPull;
(*c_2) = mix(_e589, _e588, vec3(_e591));
let _e594 = (*c_2);
let _e596 = (*c_2);
(*c_2) = mix(_e596, vec3(dot(_e594, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e560));
let _e600 = min(_e560, 0.5f);
let _e601 = (*c_2);
return ((_e601 * (1f - (0.2f * _e600))) + vec3((0.024f * _e600)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e557 = (*turn);
let _e558 = (_e557 * 6.2831855f);
let _e559 = cos(_e558);
let _e560 = (*c_3);
let _e562 = (*c_3);
let _e567 = (*c_3);
return (((_e560 * _e559) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e562) * sin(_e558))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e567)) * (1f - _e559)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e556 = (*c_4);
return dot(_e556, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7389_: f32;
var phi_7390_: vec3<f32>;
var phi_7391_: f32;
let _e560 = (*c_5);
let _e564 = given.uTouch[0u];
(*c_5) = (min(_e560, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e564)));
let _e568 = (*c_5);
let _e571 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e568, vec3((1f + (select(1.1f, 0.7f, (_e571 < 0f)) * _e571)))), vec3<f32>(0f, 0f, 0f));
let _e579 = (*c_5);
param_2 = _e579;
let _e580 = worldLight_f((&param_2));
let _e583 = given.uTouch[3u];
phi_7389_ = _e580;
if (_e583 > 0f) {
let _e585 = (*c_5);
(*c_5) = max((_e585 + vec3((_e583 * (1f - (2f * min(_e580, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e593 = (*c_5);
param_3 = _e593;
let _e594 = worldLight_f((&param_3));
phi_7389_ = _e594;
}
let _e596 = phi_7389_;
let _e598 = given.uToned;
if (_e598 > 0f) {
let _e600 = clamp(_e596, 0f, 1f);
if (_e600 < 0.5f) {
let _e604 = given.uTones[0i];
let _e607 = given.uTones[1i];
phi_7390_ = mix(_e604, _e607, vec3(smoothstep(0f, 0.5f, _e600)));
} else {
let _e613 = given.uTones[1i];
let _e616 = given.uTones[2i];
phi_7390_ = mix(_e613, _e616, vec3(smoothstep(0.5f, 1f, _e600)));
}
let _e621 = phi_7390_;
let _e622 = (*c_5);
(*c_5) = mix(_e622, _e621, vec3(_e598));
}
let _e625 = (*c_5);
param_4 = _e625;
let _e626 = worldLight_f((&param_4));
let _e628 = (*c_5);
let _e631 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e626), _e628, vec3((1f + (select(1.2f, 1f, (_e631 < 0f)) * _e631)))), vec3<f32>(0f, 0f, 0f));
let _e641 = given.uMist[3u];
if (_e641 > 0f) {
let _e644 = (*p_1)[1u];
let _e646 = clamp((0.5f + _e644), 0f, 1f);
let _e648 = given.uMistFrom;
if (_e648 < 0f) {
phi_7391_ = mix(1f, (1f - _e646), -(_e648));
} else {
phi_7391_ = mix(1f, _e646, _e648);
}
let _e655 = phi_7391_;
let _e656 = (*c_5);
let _e658 = given.uMist;
(*c_5) = mix(_e656, _e658.xyz, vec3(clamp((_e641 * mix(1f, (1.4f * _e655), abs(_e648))), 0f, 1f)));
}
let _e667 = (*c_5);
let _e669 = given.uEdge;
let _e670 = (*p_1);
return (_e667 * (1f - (_e669 * smoothstep(0.3f, 1.05f, length((_e670 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e556 = (*light);
(*light) = max(_e556, vec3<f32>(0f, 0f, 0f));
let _e558 = (*light);
let _e559 = (*light);
let _e563 = (*light);
(*light) = ((_e558 * (vec3<f32>(1f, 1f, 1f) + (_e559 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e563));
let _e566 = (*light);
return pow(_e566, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn urIn_f(d: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e557 = (*b);
let _e559 = (*b);
let _e560 = (*d);
return smoothstep(-(_e557), _e559, _e560);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e556 = (*a);
let _e557 = cos(_e556);
let _e558 = (*a);
let _e559 = sin(_e558);
return mat2x2<f32>(vec2<f32>(_e557, -(_e559)), vec2<f32>(_e559, _e557));
}
fn urUp_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e558 = (*x);
let _e559 = (*a_1);
let _e561 = (*b_1);
let _e562 = (*a_1);
(*x) = clamp(((_e558 - _e559) / (_e561 - _e562)), 0f, 1f);
let _e566 = (*x);
let _e567 = (*x);
let _e569 = (*x);
return ((_e566 * _e567) * (3f - (2f * _e569)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_338_: bool;
var phi_345_: bool;
var phi_352_: bool;
let _e557 = (*uv)[0u];
let _e558 = (_e557 < 0f);
phi_338_ = _e558;
if !(_e558) {
let _e560 = (*uv)[0u];
phi_338_ = (_e560 > 1f);
}
let _e563 = phi_338_;
phi_345_ = _e563;
if !(_e563) {
let _e566 = (*uv)[1u];
phi_345_ = (_e566 < 0f);
}
let _e569 = phi_345_;
phi_352_ = _e569;
if !(_e569) {
let _e572 = (*uv)[1u];
phi_352_ = (_e572 > 1f);
}
let _e575 = phi_352_;
if _e575 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e576 = (*uv);
let _e577 = textureSample(uMapT, uMapS, _e576);
return _e577;
}
fn urTint_f(c_6: ptr<function, vec3<f32>>, x_1: ptr<function, f32>, dv: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var param_5: vec2<f32>;
var param_6: f32;
var param_7: f32;
var param_8: f32;
let _e563 = (*x_1);
let _e566 = (*dv);
param_5 = vec2<f32>((0.5f - (_e563 * 0.9f)), clamp((0.95f - (_e566 * 3.6f)), 0f, 1f));
let _e571 = piece_f((&param_5));
m = _e571;
let _e572 = (*c_6);
let _e576 = (*c_6);
let _e581 = m[3u];
let _e584 = (*x_1);
param_6 = 0.55f;
param_7 = 0.42f;
param_8 = abs(_e584);
let _e586 = urUp_f((&param_6), (&param_7), (&param_8));
return mix(_e572, (((_e571.xyz * 0.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e576 * 2.5f))), vec3(((0.65f * clamp(_e581, 0f, 1f)) * _e586)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e561 = (*p_2);
let _e562 = floor(_e561);
let _e563 = (*p_2);
let _e564 = fract(_e563);
f = ((_e564 * _e564) * (vec2<f32>(3f, 3f) - (_e564 * 2f)));
param_9 = _e562;
let _e569 = hash21_f((&param_9));
param_10 = (_e562 + vec2<f32>(1f, 0f));
let _e571 = hash21_f((&param_10));
let _e573 = f[0u];
param_11 = (_e562 + vec2<f32>(0f, 1f));
let _e576 = hash21_f((&param_11));
param_12 = (_e562 + vec2<f32>(1f, 1f));
let _e578 = hash21_f((&param_12));
let _e579 = f[0u];
let _e582 = f[1u];
return mix(mix(_e569, _e571, _e573), mix(_e576, _e578, _e579), _e582);
}
fn urSeaAt_f(mir: ptr<function, vec3<f32>>, x_2: ptr<function, f32>, dv_1: ptr<function, f32>) -> vec3<f32> {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
let _e566 = (*x_2);
let _e568 = (*dv_1);
let _e571 = (*dv_1);
let _e577 = given.uTime;
param_13 = vec2<f32>(((_e566 * 9f) / (_e568 + 0.05f)), ((24f * log(max((_e571 + 0.02f), 0.001f))) + (_e577 * 0.5f)));
let _e581 = noise_f((&param_13));
let _e582 = (*x_2);
let _e584 = (*dv_1);
let _e587 = (*dv_1);
param_14 = vec2<f32>(((_e582 * 24f) / (_e584 + 0.05f)), ((46f * log(max((_e587 + 0.02f), 0.001f))) - (_e577 * 0.7f)));
let _e595 = noise_f((&param_14));
let _e596 = (*mir);
let _e602 = given.uKind[3i];
let _e606 = given.uOwn[7i];
let _e611 = (*x_2);
let _e613 = given.uVar;
let _e619 = (*dv_1);
param_15 = ((_e596 * mix(vec3<f32>(0.34f, 0.46f, 0.52f), vec3<f32>(0.62f, 0.7f, 0.72f), vec3(_e581))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + _e602), vec3(max(_e606, 0f))));
let _e624 = (*x_2);
param_16 = _e624;
let _e625 = (*dv_1);
param_17 = _e625;
let _e626 = urTint_f((&param_15), (&param_16), (&param_17));
let _e629 = given.uOwn[2i];
let _e631 = urLow;
param_18 = 0.5f;
param_19 = 0.75f;
param_20 = (0.5f * (_e581 + _e595));
let _e640 = urUp_f((&param_18), (&param_19), (&param_20));
return (_e626 + (((select(_e631, vec3<f32>(0.5f, 0.56f, 0.7f), vec3((_e629 < 0f))) * 1.3f) * exp((-(abs((_e611 - select(-0.085f, 0.012f, (_e613 > 0.5f))))) / (0.03f + (0.5f * _e619))))) * _e640));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e556 = (*n);
return fract((sin((_e556 * 127.1f)) * 43758.547f));
}
fn urTrees_f(w: ptr<function, vec2<f32>>, b_2: ptr<function, f32>, crest: ptr<function, f32>, c_7: ptr<function, vec3<f32>>) {
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var q_1: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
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
var f_1: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_1494_: bool;
var phi_6972_: f32;
var phi_6973_: f32;
var phi_6974_: vec2<f32>;
var phi_6975_: f32;
var phi_6976_: f32;
var phi_1629_: bool;
var phi_1637_: bool;
var phi_6977_: f32;
var phi_6978_: f32;
var phi_6979_: f32;
var phi_6980_: f32;
var phi_6987_: vec3<f32>;
var phi_6988_: vec3<f32>;
var phi_6989_: vec3<f32>;
var phi_6990_: vec3<f32>;
var phi_6991_: vec3<f32>;
let _e588 = given.uVar;
let _e589 = (_e588 > 0.5f);
let _e592 = given.uOwn[0i];
let _e596 = given.uOwn[1i];
let _e598 = (1f - abs(_e596));
let _e599 = (max(_e592, 0f) * _e598);
let _e600 = max(_e596, 0f);
let _e602 = max(-(_e596), 0f);
phi_1494_ = _e589;
if _e589 {
let _e604 = (*w)[1u];
let _e605 = (*crest);
phi_1494_ = (abs(((_e604 - _e605) - 0.09f)) > (0.13f + (0.1f * max(_e602, _e600))));
}
let _e614 = phi_1494_;
if _e614 {
return;
}
if _e589 {
let _e616 = (*w)[0u];
phi_6972_ = ((_e616 + 0.55f) * 13.888889f);
} else {
let _e620 = (*w)[0u];
phi_6972_ = (((0.6f / max((_e620 + 0.42f), 0.05f)) - 1f) * 4.166667f);
}
let _e627 = phi_6972_;
phi_6973_ = 1f;
loop {
let _e630 = phi_6973_;
if (_e630 > -1.5f) {
let _e632 = (floor(_e627) + _e630);
if ((_e632 < -0.5f) || (_e632 > 15.5f)) {
continue;
}
let _e637 = (1f + (0.24f * _e632));
param_21 = (_e632 + 3f);
let _e639 = hash11_f((&param_21));
if _e589 {
let _e644 = (*crest);
phi_6974_ = vec2<f32>((-0.55f + (0.072f * (_e632 + (0.5f * _e639)))), (_e644 - 0.008f));
} else {
phi_6974_ = vec2<f32>((-0.42f + (0.6f / _e637)), (-0.034f / _e637));
}
let _e652 = phi_6974_;
if _e589 {
param_22 = 5f;
param_23 = 7f;
param_24 = _e632;
let _e655 = urUp_f((&param_22), (&param_23), (&param_24));
phi_6975_ = ((0.13f + (0.05f * _e639)) * (0.5f + (0.5f * _e655)));
} else {
phi_6975_ = ((0.215f + (0.04f * _e639)) / _e637);
}
let _e663 = phi_6975_;
phi_6976_ = _e663;
if _e589 {
phi_6976_ = (_e663 * (1f + (0.5f * max(_e602, _e600))));
}
let _e669 = phi_6976_;
let _e670 = (*w);
q_1 = ((_e670 - _e652) / vec2(_e669));
let _e675 = q_1[1u];
let _e676 = (_e675 < -0.1f);
phi_1629_ = _e676;
if !(_e676) {
let _e678 = q_1[1u];
phi_1629_ = (_e678 > 1.15f);
}
let _e681 = phi_1629_;
phi_1637_ = _e681;
if !(_e681) {
let _e684 = q_1[0u];
phi_1637_ = (abs(_e684) > 0.5f);
}
let _e688 = phi_1637_;
if _e688 {
continue;
}
let _e690 = q_1[1u];
let _e692 = q_1[1u];
let _e699 = given.uBands[i32(_e632)];
let _e702 = given.uEnergy;
let _e708 = given.uTexture;
let _e712 = given.uTime;
let _e721 = q_1[0u];
q_1[0u] = (_e721 - ((((1f - _e602) * _e690) * _e692) * (((0.05f * (_e639 - 0.5f)) + ((0.24f * _e699) * (0.4f + (0.6f * _e702)))) + ((0.012f + (0.07f * _e708)) * sin(((_e712 * 0.55f) + (_e632 * 1.3f)))))));
let _e723 = q_1;
param_25 = ((_e723 * vec2<f32>(13f, 9f)) + vec2((_e632 * 7.3f)));
let _e728 = noise_f((&param_25));
let _e729 = (_e728 - 0.5f);
let _e730 = q_1;
param_26 = ((_e730 * vec2<f32>(36f, 30f)) + vec2((_e632 * 3.1f)));
let _e735 = noise_f((&param_26));
let _e736 = (_e735 - 0.5f);
let _e737 = q_1[1u];
let _e738 = clamp(_e737, 0f, 1f);
let _e742 = (1f - _e738);
let _e751 = (((((0.34f * sqrt((_e738 + 0.004f))) * _e742) * (1.15f - (0.4f * _e738))) + ((0.1f * _e729) * _e742)) + (0.04f * _e736));
phi_6977_ = _e751;
if (_e600 > 0f) {
let _e753 = (_e738 - 0.62f);
phi_6977_ = mix(_e751, max((((sqrt(max((0.13f - (_e753 * _e753)), 0f)) * 1.1f) + (0.05f * _e729)) + (0.03f * _e736)), (0.028f * step(_e738, 0.5f))), _e600);
}
let _e768 = phi_6977_;
let _e769 = (_e602 > 0f);
phi_6978_ = _e768;
if _e769 {
param_27 = (_e632 + 8f);
let _e771 = hash11_f((&param_27));
param_28 = (_e632 + 21f);
let _e781 = hash11_f((&param_28));
phi_6978_ = mix(_e768, (((0.12f + (0.09f * _e771)) * (1f - (0.35f * step((0.6f + (0.3f * _e639)), _e738)))) * step(_e738, (0.72f + (0.26f * _e781)))), _e602);
}
let _e788 = phi_6978_;
let _e789 = (_e599 > 0f);
phi_6980_ = _e788;
if _e789 {
if (_e738 < 0.1f) {
param_29 = 0f;
param_30 = 0.06f;
param_31 = _e738;
let _e791 = urUp_f((&param_29), (&param_30), (&param_31));
phi_6979_ = (0.2f * _e791);
} else {
phi_6979_ = (((0.3f * _e742) * step(0.13f, _e738)) + 0.012f);
}
let _e798 = phi_6979_;
let _e804 = q_1[0u];
q_1[0u] = (_e804 + (((_e599 * 0.07f) * _e742) * step(0.1f, _e738)));
phi_6980_ = mix(_e788, _e798, _e599);
}
let _e807 = phi_6980_;
let _e808 = q_1[0u];
let _e811 = q_1[1u];
let _e814 = (*b_2);
param_32 = min((_e807 - abs(_e808)), (1.02f - _e811));
param_33 = ((_e814 / _e669) + 0.012f);
let _e817 = urIn_f((&param_32), (&param_33));
param_34 = 0f;
param_35 = 0.06f;
let _e818 = q_1[1u];
param_36 = _e818;
let _e819 = urUp_f((&param_34), (&param_35), (&param_36));
let _e821 = q_1[0u];
let _e828 = clamp(((0.5f + ((_e821 / max(_e807, 0.03f)) * -0.42f)) + (0.9f * _e729)), 0f, 1f);
let _e829 = (_e828 * _e828);
let _e834 = given.uKind[2i];
let _e843 = mix(mix(vec3<f32>(0.022f, 0.045f, 0.03f), vec3<f32>(0.16f, 0.19f, 0.06f), vec3(_e829)), mix(vec3<f32>(0.4f, 0.38f, 0.14f), _e834, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((clamp((_e735 + -0.15f), 0f, 1f) * (0.08f + (0.7f * _e708))) * _e828)));
phi_6987_ = _e843;
if !(_e589) {
let _e856 = urLow;
phi_6987_ = mix(_e843, (_e856 * 0.45f), vec3((0.02f * _e632)));
}
let _e862 = phi_6987_;
let _e863 = urEarth;
let _e864 = (_e862 * _e863);
let _e867 = given.uOwn[7i];
phi_6988_ = _e864;
if (_e867 > 0f) {
let _e872 = urEarth;
phi_6988_ = mix(_e864, (((_e834 * _e834) * (0.16f + _e829)) * _e872), vec3((0.85f * _e867)));
}
let _e878 = phi_6988_;
phi_6989_ = _e878;
if _e769 {
let _e879 = q_1;
let _e880 = (_e879 * vec2<f32>(26f, 30f));
f_1 = abs((fract(_e880) - vec2<f32>(0.5f, 0.5f)));
param_37 = (floor(_e880) + vec2((_e632 * 9f)));
let _e890 = hash21_f((&param_37));
let _e898 = q_1[0u];
let _e905 = urEarth;
let _e906 = ((mix(vec3<f32>(0.42f, 0.4f, 0.38f), (_e834 * 0.5f), vec3((0.2f + (0.5f * max(_e867, 0f))))) * (0.14f + ((0.4f * step(_e898, 0.02f)) * (0.4f + _e639)))) * _e905);
let _e910 = given.uOwn[2i];
param_38 = 0.42f;
param_39 = 0.3f;
let _e919 = f_1[0u];
param_40 = _e919;
let _e920 = urUp_f((&param_38), (&param_39), (&param_40));
param_41 = 0.42f;
param_42 = 0.26f;
let _e922 = f_1[1u];
param_43 = _e922;
let _e923 = urUp_f((&param_41), (&param_42), (&param_43));
param_44 = 0.02f;
param_45 = 0.004f;
let _e925 = (*b_2);
param_46 = _e925;
let _e926 = urUp_f((&param_44), (&param_45), (&param_46));
phi_6989_ = mix(_e878, mix(_e906, mix((_e906 * 0.7f), vec3<f32>(1.5f, 0.95f, 0.42f), vec3((step((0.84f - (0.5f * _e699)), _e890) * max(max(-(_e910), (0.7f * _e910)), 0.12f)))), vec3(((_e920 * _e923) * _e926))), vec3(_e602));
}
let _e933 = phi_6989_;
phi_6991_ = _e933;
if _e789 {
if (_e738 < 0.115f) {
phi_6990_ = vec3<f32>(0.1f, 0.06f, 0.05f);
} else {
let _e943 = q_1[0u];
phi_6990_ = (mix(mix(vec3<f32>(0.85f, 0.78f, 0.66f), vec3<f32>(0.62f, 0.24f, 0.14f), vec3(step(0.6f, _e639))), _e834, vec3((0.25f + (0.5f * max(_e867, 0f))))) * (0.6f + (0.5f * step(0f, _e943))));
}
let _e949 = phi_6990_;
let _e950 = urEarth;
phi_6991_ = mix(_e933, (_e949 * _e950), vec3(_e599));
}
let _e955 = phi_6991_;
let _e956 = (*c_7);
(*c_7) = mix(_e956, _e955, vec3(((_e817 * _e819) * ((1f - (max(-(_e592), 0f) * _e598)) * (1f - (_e600 * step(0.5f, fract((_e632 * 0.5f)))))))));
continue;
} else {
break;
}
continuing {
phi_6973_ = (_e630 - 1f);
}
}
return;
}
fn urBox_f(q_2: ptr<function, vec2<f32>>, h_1: ptr<function, vec2<f32>>, b_3: ptr<function, f32>) -> f32 {
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
let _e563 = (*h_1)[0u];
let _e565 = (*q_2)[0u];
param_47 = (_e563 - abs(_e565));
let _e568 = (*b_3);
param_48 = _e568;
let _e569 = urIn_f((&param_47), (&param_48));
let _e571 = (*h_1)[1u];
let _e573 = (*q_2)[1u];
param_49 = (_e571 - abs(_e573));
let _e576 = (*b_3);
param_50 = _e576;
let _e577 = urIn_f((&param_49), (&param_50));
return (_e569 * _e577);
}
fn urHouses_f(w_1: ptr<function, vec2<f32>>, b_4: ptr<function, f32>, c_8: ptr<function, vec3<f32>>) {
var h_2: vec4<f32>;
var q_3: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var id: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var phi_6967_: i32;
var phi_6969_: vec3<f32>;
var phi_6968_: vec3<f32>;
let _e582 = (*w_1)[1u];
if (abs((_e582 - 0.05f)) > 0.11f) {
return;
}
phi_6967_ = 0i;
loop {
let _e587 = phi_6967_;
if (_e587 < 6i) {
let _e590 = table_0[_e587];
h_2 = _e590;
let _e591 = (*w_1);
let _e593 = h_2[0u];
let _e595 = (_e591 - vec2<f32>(_e593, -0.014f));
q_3 = _e595;
let _e597 = q_3[0u];
let _e600 = h_2[1u];
if (abs(_e597) > (_e600 + 0.04f)) {
continue;
}
let _e603 = f32(_e587);
let _e605 = h_2[2u];
let _e607 = h_2[3u];
let _e608 = (_e605 + _e607);
param_51 = (_e603 + 2f);
let _e610 = hash11_f((&param_51));
let _e613 = q_3[0u];
let _e615 = h_2[1u];
param_52 = (_e603 + 5f);
let _e620 = hash11_f((&param_52));
let _e625 = q_3[1u];
let _e627 = h_2[1u];
let _e629 = q_3[0u];
let _e633 = q_3[1u];
let _e634 = h_2[2u];
let _e636 = h_2[1u];
let _e639 = h_2[3u];
let _e643 = urEarth;
let _e644 = ((mix(vec3<f32>(0.72f, 0.62f, 0.48f), vec3<f32>(0.55f, 0.42f, 0.34f), vec3(_e610)) * (0.82f + ((0.18f * _e613) / _e615))) * _e643);
let _e645 = urEarth;
let _e646 = (mix(vec3<f32>(0.42f, 0.16f, 0.1f), vec3<f32>(0.22f, 0.22f, 0.26f), vec3(step(0.5f, _e620))) * _e645);
let _e649 = given.uOwn[7i];
phi_6969_ = _e644;
phi_6968_ = _e646;
if (_e649 > 0f) {
let _e653 = given.uKind[4i];
let _e655 = urEarth;
let _e658 = vec3((0.7f * _e649));
let _e662 = given.uKind[3i];
let _e664 = urEarth;
phi_6969_ = mix(_e644, ((_e653 * 0.5f) * _e655), _e658);
phi_6968_ = mix(_e646, ((_e662 * 0.3f) * _e664), _e658);
}
let _e668 = phi_6969_;
let _e670 = phi_6968_;
let _e671 = (*c_8);
let _e672 = h_2[2u];
param_53 = _e672;
param_54 = _e608;
let _e673 = q_3[1u];
param_55 = _e673;
let _e674 = urUp_f((&param_53), (&param_54), (&param_55));
param_56 = (min((_e608 - _e625), ((((_e627 + 0.006f) - abs(_e629)) * 1.6f) - ((((_e633 - _e634) * _e636) * 1.1f) / _e639))) * 0.7f);
let _e679 = (*b_4);
param_57 = _e679;
let _e680 = urIn_f((&param_56), (&param_57));
let _e681 = q_3[1u];
let _e682 = h_2[2u];
param_58 = ((_e681 - _e682) + 0.002f);
let _e685 = (*b_4);
param_59 = _e685;
let _e686 = urIn_f((&param_58), (&param_59));
(*c_8) = mix(_e671, (_e670 * (0.8f + (0.4f * _e674))), vec3((_e680 * _e686)));
let _e690 = h_2[2u];
let _e695 = h_2[1u];
let _e696 = h_2[2u];
param_60 = (_e595 - vec2<f32>(0f, ((_e690 * 0.5f) - 0.02f)));
param_61 = vec2<f32>(_e695, ((_e696 * 0.5f) + 0.02f));
let _e700 = (*b_4);
param_62 = _e700;
let _e701 = urBox_f((&param_60), (&param_61), (&param_62));
let _e702 = (*c_8);
let _e703 = h_2[2u];
let _e704 = q_3[1u];
param_63 = 0.012f;
param_64 = 0f;
param_65 = (_e703 - _e704);
let _e706 = urUp_f((&param_63), (&param_64), (&param_65));
(*c_8) = mix(_e702, (_e668 * (1f - (0.35f * _e706))), vec3(_e701));
let _e712 = h_2[1u];
let _e714 = vec2<f32>((_e712 * 0.62f), 0.027f);
let _e715 = h_2[2u];
let _e719 = ((_e595 - vec2<f32>(0f, (_e715 - 0.014f))) / _e714);
let _e722 = clamp(floor((_e719 + vec2<f32>(0.5f, 0.5f))), vec2<f32>(-1f, -1f), vec2<f32>(1f, 0f));
id = _e722;
param_66 = ((_e719 - _e722) * _e714);
param_67 = vec2<f32>(0.0058f, 0.0085f);
let _e725 = (*b_4);
param_68 = _e725;
let _e726 = urBox_f((&param_66), (&param_67), (&param_68));
let _e727 = (_e726 * _e701);
let _e730 = id[0u];
let _e734 = id[1u];
param_69 = (((_e603 * 3.7f) + (_e730 * 1.9f)) + (_e734 * 5.3f));
let _e737 = hash11_f((&param_69));
let _e740 = given.uKind[3i];
let _e744 = given.uPhrase;
let _e745 = (mix(vec3<f32>(1.6f, 0.85f, 0.3f), (_e740 * 1.4f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e744);
let _e746 = (*c_8);
let _e757 = given.uKeys;
let _e764 = given.uOwn[2i];
(*c_8) = ((mix(_e746, vec3<f32>(0.1f, 0.1f, 0.1f), vec3((_e727 * 0.8f))) + ((_e745 * 0.1f) * _e701)) + ((((_e745 * (1.2f + (2.4f * _e737))) + ((vec3<f32>(1.6f, 1.3f, 0.8f) * _e757) * step(0.5f, _e737))) + ((vec3<f32>(1.2f, 0.72f, 0.26f) * max(-(_e764), 0f)) * step(0.45f, _e737))) * _e727));
continue;
} else {
break;
}
continuing {
phi_6967_ = (_e587 + 1i);
}
}
return;
}
fn urPeak_f(x_3: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
let _e560 = (*x_3);
let _e562 = (*s);
let _e564 = (*s);
param_70 = vec2<f32>(((_e560 * 5.5f) + _e562), _e564);
let _e566 = noise_f((&param_70));
let _e572 = (*x_3);
let _e574 = (*s);
let _e576 = (*s);
param_71 = vec2<f32>(((_e572 * 13f) + _e574), _e576);
let _e578 = noise_f((&param_71));
let _e585 = (*x_3);
let _e587 = (*s);
param_72 = vec2<f32>((_e585 * 41f), _e587);
let _e589 = noise_f((&param_72));
return ((((1f - abs(((2f * _e566) - 1f))) * 0.7f) + ((1f - abs(((2f * _e578) - 1f))) * 0.24f)) + (_e589 * 0.06f));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_73: vec2<f32>;
var param_74: vec2<f32>;
let _e558 = (*p_3);
param_73 = _e558;
let _e559 = hash21_f((&param_73));
let _e560 = (*p_3);
param_74 = ((_e560 + vec2(_e559)) + vec2<f32>(17.3f, 17.3f));
let _e564 = hash21_f((&param_74));
return vec2<f32>(_e559, _e564);
}
fn urSky_f(w_2: ptr<function, vec2<f32>>, b_5: ptr<function, f32>) -> vec3<f32> {
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var h_3: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var phi_885_: bool;
var phi_6962_: vec3<f32>;
var phi_6961_: vec3<f32>;
var phi_6964_: vec3<f32>;
var phi_6966_: f32;
var phi_6965_: vec3<f32>;
let _e577 = (*w_2)[1u];
let _e578 = urLow;
let _e579 = urZen;
let _e581 = given.uVar;
let _e582 = (_e581 > 0.5f);
param_75 = 0f;
param_76 = select(0.2f, 0.13f, _e582);
param_77 = _e577;
let _e584 = urUp_f((&param_75), (&param_76), (&param_77));
let _e588 = given.uDrone;
let _e591 = given.uEnergy;
let _e597 = given.uTravel;
let _e600 = given.uTime;
let _e604 = (*w_2)[0u];
let _e615 = vec2<f32>((((_e604 * 5.2f) / (0.45f + (1.6f * _e577))) + (((_e597 * 0.012f) + (_e600 * 0.0035f)) * 1.6f)), ((log((0.07f + _e577)) * 4.2f) + 12f));
param_78 = _e615;
let _e616 = noise_f((&param_78));
param_79 = ((_e615 * 2.1f) + vec2<f32>(3.1f, 3.1f));
let _e620 = noise_f((&param_79));
param_80 = ((_e615 * 4.7f) + vec2<f32>(8.7f, 8.7f));
let _e625 = noise_f((&param_80));
let _e627 = (((_e616 * 0.55f) + (_e620 * 0.28f)) + (_e625 * 0.17f));
param_81 = (_e615 + vec2<f32>(0.14f, 0.2f));
let _e629 = noise_f((&param_81));
param_82 = (((_e615 + vec2<f32>(0.1f, 0.15f)) * 2.1f) + vec2<f32>(3.1f, 3.1f));
let _e634 = noise_f((&param_82));
let _e638 = given.uPad;
let _e639 = (0.12f * _e638);
let _e641 = (*b_5);
let _e645 = (*b_5);
param_83 = ((0.52f - _e639) - (2f * _e641));
param_84 = ((0.59999996f - _e639) + (4f * _e645));
param_85 = _e627;
let _e648 = urUp_f((&param_83), (&param_84), (&param_85));
let _e649 = urLow;
let _e653 = given.uKind[1i];
let _e657 = mix(mix(vec3<f32>(0.3f, 0.34f, 0.44f), _e649, vec3<f32>(0.25f, 0.25f, 0.25f)), (_e653 * 0.75f), vec3((0.55f * _e638)));
let _e658 = urLow;
let _e660 = (vec3<f32>(0.88f, 0.8f, 0.69f) + (_e658 * 0.52f));
let _e663 = given.uOwn[2i];
let _e664 = (_e663 != 0f);
phi_885_ = _e664;
if !(_e664) {
let _e668 = given.uOwn[7i];
phi_885_ = (_e668 > 0f);
}
let _e671 = phi_885_;
phi_6962_ = _e660;
phi_6961_ = _e657;
if _e671 {
let _e675 = given.uOwn[7i];
let _e677 = urZen;
let _e679 = urLow;
let _e682 = vec3(max(abs(_e663), _e675));
let _e684 = urLow;
let _e685 = (_e663 < 0f);
phi_6962_ = mix(_e660, ((_e684 * select(0.95f, 1f, _e685)) + vec3(select(0.12f, 0.02f, _e685))), _e682);
phi_6961_ = mix(_e657, ((_e677 * 0.7f) + (_e679 * 0.16f)), _e682);
}
let _e693 = phi_6962_;
let _e695 = phi_6961_;
let _e707 = mix((mix(_e578, _e579, vec3(_e584)) * (0.72f + ((0.75f * _e588) * (0.5f + _e591)))), (mix(_e695, _e693, vec3(clamp((0.2f + (3.6f * (_e627 - ((_e629 * 0.55f) + (_e634 * 0.28f))))), 0f, 1f))) * (0.8f + (0.35f * _e638))), vec3((_e648 * 0.92f)));
phi_6964_ = _e707;
if (_e663 < 0f) {
let _e709 = (*w_2);
let _e710 = (_e709 * 34f);
param_86 = floor(_e710);
let _e712 = hash22_f((&param_86));
h_3 = _e712;
let _e716 = ((fract(_e710) - vec2<f32>(0.25f, 0.25f)) - (_e712 * 0.5f));
let _e720 = h_3[1u];
let _e728 = h_3[0u];
param_87 = 0.04f;
param_88 = 0.14f;
param_89 = _e577;
let _e734 = urUp_f((&param_87), (&param_88), (&param_89));
let _e737 = h_3[0u];
phi_6964_ = (_e707 + ((((((vec3<f32>(0.9f, 0.95f, 1.1f) * -(_e663)) * step(0.72f, _e720)) * (1f - _e648)) * exp((-(dot(_e716, _e716)) * (60f + (60f * _e728))))) * _e734) * (0.7f + (0.3f * sin(((_e600 * 0.5f) + (_e737 * 40f)))))));
}
let _e746 = phi_6964_;
let _e747 = (*w_2);
let _e749 = urSun;
let _e752 = length((_e747 - vec2<f32>(select(-0.085f, 0.012f, _e582), _e749)));
let _e753 = (*b_5);
let _e754 = (0.016f + _e753);
let _e756 = select(vec2<f32>(1.35f, 0.9f), vec2<f32>(1f, 0.5f), vec2(_e582));
let _e759 = vec3<f32>(1.7f, _e756.x, _e756.y);
phi_6966_ = _e754;
phi_6965_ = _e759;
if _e664 {
let _e763 = abs(_e663);
phi_6966_ = (_e754 * (1f + (0.6f * _e763)));
phi_6965_ = mix(_e759, select(vec3<f32>(0.62f, 0.68f, 0.8f), vec3<f32>(1.9f, 0.75f, 0.28f), vec3((_e663 > 0f))), vec3(_e763));
}
let _e770 = phi_6966_;
let _e772 = phi_6965_;
let _e776 = (*b_5);
let _e779 = (*b_5);
param_90 = (_e770 + (1.6f * _e776));
param_91 = (_e770 - (1.6f * _e779));
param_92 = _e752;
let _e782 = urUp_f((&param_90), (&param_91), (&param_92));
let _e785 = given.uMic;
return (_e746 + (_e772 * ((((1f - (0.6f * _e648)) * 1.8f) * _e782) + ((0.28f + (0.3f * _e785)) * exp((_e752 * -15f))))));
}
fn urDay_f(w_3: ptr<function, vec2<f32>>, b_6: ptr<function, f32>) -> vec3<f32> {
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: f32;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: f32;
var phi_7007_: f32;
var phi_7008_: f32;
var phi_7011_: f32;
var phi_7010_: f32;
var phi_7018_: f32;
var phi_7017_: vec3<f32>;
var phi_7016_: f32;
var phi_7015_: vec3<f32>;
var phi_7026_: vec3<f32>;
var phi_7025_: vec3<f32>;
var phi_7036_: vec3<f32>;
var phi_7040_: vec3<f32>;
var phi_7022_: vec3<f32>;
var phi_7031_: f32;
var phi_7030_: vec3<f32>;
let _e624 = given.uVar;
let _e625 = (_e624 > 0.5f);
let _e627 = (*w_3)[0u];
let _e629 = (*w_3)[1u];
param_93 = (-0.004f - _e629);
let _e632 = (*b_6);
param_94 = _e632;
let _e633 = urIn_f((&param_93), (&param_94));
let _e634 = (*w_3)[1u];
let _e635 = abs(_e634);
let _e645 = ((-0.015f + (0.024f * sin(((_e627 * 6f) + 0.4f)))) + (0.012f * sin(((_e627 * 13f) + 3f))));
let _e648 = given.uOwn[0i];
let _e649 = max(_e648, 0f);
let _e651 = max(-(_e648), 0f);
let _e652 = (_e649 > 0f);
phi_7007_ = _e645;
if _e652 {
phi_7007_ = mix(_e645, -0.004f, _e649);
}
let _e655 = phi_7007_;
if _e625 {
let _e656 = (*w_3)[1u];
phi_7008_ = (_e655 - _e656);
} else {
phi_7008_ = -1f;
}
let _e659 = phi_7008_;
let _e660 = (*b_6);
phi_7025_ = vec3<f32>(0f, 0f, 0f);
if (_e659 < (_e660 + 0.001f)) {
param_95 = vec2<f32>(_e627, _e635);
let _e664 = (*b_6);
param_96 = _e664;
let _e665 = urSky_f((&param_95), (&param_96));
let _e676 = ((select(0.038f, 0.028f, _e625) + (0.02f * sin(((_e627 * 6.1f) + 1f)))) + (0.008f * sin(((_e627 * 14.3f) + 2f))));
let _e686 = ((select(0.014f, 0.01f, _e625) + (0.012f * sin(((_e627 * 8.7f) + 4f)))) + (0.005f * sin((_e627 * 23f))));
let _e687 = urLow;
let _e688 = urZen;
let _e690 = (mix(_e687, _e688, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.5f);
let _e691 = urEarth;
phi_7011_ = _e686;
phi_7010_ = _e676;
if _e652 {
phi_7011_ = mix(_e686, -0.03f, _e649);
phi_7010_ = mix(_e676, ((_e676 * 0.3f) - 0.012f), _e649);
}
let _e698 = phi_7011_;
let _e700 = phi_7010_;
let _e703 = given.uKind[3i];
let _e705 = urEarth;
let _e709 = given.uOwn[7i];
let _e712 = mix((vec3<f32>(0.17f, 0.2f, 0.13f) * _e691), ((_e703 * 0.2f) * _e705), vec3(max(_e709, 0f)));
phi_7018_ = _e698;
phi_7017_ = _e712;
phi_7016_ = _e700;
phi_7015_ = _e690;
if (_e651 > 0f) {
param_97 = _e627;
param_98 = 3f;
let _e714 = urPeak_f((&param_97), (&param_98));
param_99 = (_e627 + 0.3f);
param_100 = 7f;
let _e716 = urPeak_f((&param_99), (&param_100));
let _e718 = (0.25f * _e635);
param_101 = ((_e627 + 0.012f) + _e718);
param_102 = 3f;
let _e720 = urPeak_f((&param_101), (&param_102));
param_103 = ((_e627 - 0.012f) + _e718);
param_104 = 3f;
let _e723 = urPeak_f((&param_103), (&param_104));
param_105 = vec2<f32>(((_e627 * 22f) + (_e635 * 30f)), (_e635 * 14f));
let _e730 = noise_f((&param_105));
let _e731 = (_e730 - 0.5f);
param_106 = -0.02f;
param_107 = 0.03f;
param_108 = ((_e635 - 0.07f) - (0.08f * _e731));
let _e749 = urUp_f((&param_106), (&param_107), (&param_108));
let _e750 = urZen;
let _e752 = urLow;
let _e755 = vec3(clamp(((0.5f + (5f * (_e720 - _e723))) + (0.9f * _e731)), 0f, 1f));
let _e759 = urZen;
let _e761 = urLow;
let _e764 = urLow;
let _e768 = given.uOwn[2i];
let _e777 = urEarth;
phi_7018_ = (_e698 + (_e651 * ((0.1f * _e716) - 0.02f)));
phi_7017_ = mix(_e712, ((vec3<f32>(0.05f, 0.075f, 0.07f) * _e777) * (_e730 + 0.19999999f)), vec3((_e651 * 0.8f)));
phi_7016_ = (_e700 + (_e651 * (((0.34f * _e714) * _e714) - 0.02f)));
phi_7015_ = mix(mix(_e690, mix((_e750 * 0.3f), (vec3<f32>(0.15f, 0.15f, 0.15f) + (_e752 * 0.25f)), _e755), vec3(_e651)), mix(((_e759 * 0.6f) + (_e761 * 0.12f)), ((_e764 * 1.1f) + vec3(select(0.4f, 0.12f, (_e768 < 0f)))), _e755), vec3((_e651 * _e749)));
}
let _e785 = phi_7018_;
let _e787 = phi_7017_;
let _e789 = phi_7016_;
let _e791 = phi_7015_;
let _e793 = (*b_6);
param_109 = (_e789 - _e635);
param_110 = (_e793 + 0.002f);
let _e795 = urIn_f((&param_109), (&param_110));
let _e799 = (*b_6);
param_111 = (_e785 - _e635);
param_112 = (_e799 + 0.001f);
let _e801 = urIn_f((&param_111), (&param_112));
let _e803 = mix(mix(_e665, _e791, vec3(_e795)), _e787, vec3(_e801));
phi_7026_ = _e803;
if _e625 {
let _e804 = (*w_3);
let _e808 = given.uOwn[1i];
param_113 = (_e804 - vec2<f32>(0.09f, (-0.16f * max(abs(_e648), max(-(_e808), 0f)))));
let _e815 = (*b_6);
param_114 = _e815;
param_115 = _e803;
urHouses_f((&param_113), (&param_114), (&param_115));
let _e816 = param_115;
let _e817 = (*w_3);
param_116 = _e817;
let _e818 = (*b_6);
param_117 = _e818;
param_118 = _e655;
param_119 = _e816;
urTrees_f((&param_116), (&param_117), (&param_118), (&param_119));
let _e819 = param_119;
phi_7026_ = _e819;
}
let _e821 = phi_7026_;
phi_7025_ = _e821;
}
let _e823 = phi_7025_;
if _e625 {
let _e824 = (*b_6);
if (_e659 < (-0.001f - _e824)) {
return _e823;
}
let _e833 = ((log((max(_e659, 0f) + 0.03f)) * 3f) + (_e627 * 1.6f));
let _e834 = floor(_e833);
let _e835 = fract(_e833);
param_120 = (_e834 + 11f);
let _e837 = hash11_f((&param_120));
let _e840 = urEarth;
let _e841 = (mix(vec3<f32>(0.15f, 0.22f, 0.07f), vec3<f32>(0.62f, 0.46f, 0.2f), vec3(_e837)) * _e840);
let _e844 = given.uOwn[7i];
phi_7036_ = _e841;
if (_e844 > 0f) {
let _e848 = given.uKind[3i];
let _e852 = given.uKind[2i];
param_121 = (_e834 + 4f);
let _e855 = hash11_f((&param_121));
let _e859 = urEarth;
phi_7036_ = mix(_e841, ((mix((_e848 * _e848), (_e852 * _e852), vec3(_e855)) * 0.6f) * _e859), vec3((0.85f * _e844)));
}
let _e865 = phi_7036_;
param_122 = _e865;
param_123 = _e627;
param_124 = _e659;
let _e866 = urTint_f((&param_122), (&param_123), (&param_124));
param_125 = vec2<f32>((_e627 * 60f), (_e659 * 120f));
let _e870 = noise_f((&param_125));
let _e874 = (*b_6);
param_126 = (0.1f + (14f * _e874));
param_127 = 0f;
param_128 = min(_e835, (1f - _e835));
let _e879 = urUp_f((&param_126), (&param_127), (&param_128));
let _e882 = mix((_e866 * (0.75f + (0.5f * _e870))), vec3<f32>(0.04f, 0.06f, 0.03f), vec3((_e879 * 0.8f)));
phi_7040_ = _e882;
if _e652 {
let _e883 = urLow;
let _e884 = urZen;
param_129 = mix(_e883, _e884, vec3(clamp((_e659 * 3f), 0f, 1f)));
param_130 = _e627;
param_131 = _e659;
let _e889 = urSeaAt_f((&param_129), (&param_130), (&param_131));
phi_7040_ = mix(_e882, _e889, vec3(_e649));
}
let _e893 = phi_7040_;
let _e894 = (*b_6);
param_132 = _e659;
param_133 = (_e894 + 0.001f);
let _e896 = urIn_f((&param_132), (&param_133));
return mix(_e823, _e893, vec3(_e896));
}
let _e899 = (*w_3)[1u];
let _e902 = (max(-(_e899), 0f) + 0.012f);
let _e904 = ((_e627 + 0.42f) / _e902);
param_134 = ((_e904 - 1.6f) * _e902);
let _e907 = (*b_6);
param_135 = _e907;
let _e908 = urIn_f((&param_134), (&param_135));
param_136 = (((6.4f - _e904) * _e902) * 0.8f);
let _e912 = (*b_6);
param_137 = _e912;
let _e913 = urIn_f((&param_136), (&param_137));
let _e914 = (_e908 * _e913);
let _e916 = log(_e902);
let _e918 = vec2<f32>((_e904 * 0.5f), (4f * _e916));
param_138 = _e918;
let _e919 = noise_f((&param_138));
let _e922 = urEarth;
let _e923 = (mix(vec3<f32>(0.1f, 0.15f, 0.045f), vec3<f32>(0.3f, 0.27f, 0.1f), vec3(_e919)) * _e922);
let _e926 = given.uOwn[7i];
phi_7022_ = _e923;
if (_e926 > 0f) {
let _e930 = given.uKind[3i];
param_139 = _e918;
let _e932 = noise_f((&param_139));
let _e936 = urEarth;
phi_7022_ = mix(_e923, (((_e930 * _e930) * (0.2f + (0.35f * _e932))) * _e936), vec3((0.85f * _e926)));
}
let _e942 = phi_7022_;
param_140 = _e942;
param_141 = _e627;
param_142 = _e902;
let _e943 = urTint_f((&param_140), (&param_141), (&param_142));
param_143 = vec2<f32>((_e904 * 1.5f), (12f * _e916));
let _e947 = noise_f((&param_143));
param_144 = 0.02f;
param_145 = 0.07f;
param_146 = _e902;
let _e950 = urUp_f((&param_144), (&param_145), (&param_146));
let _e954 = (_e823 * vec3<f32>(0.66f, 0.74f, 0.78f));
phi_7031_ = _e914;
phi_7030_ = _e954;
if _e652 {
param_147 = _e823;
param_148 = _e627;
param_149 = _e902;
let _e955 = urSeaAt_f((&param_147), (&param_148), (&param_149));
phi_7031_ = mix(_e914, 1f, _e649);
phi_7030_ = mix(_e954, _e955, vec3(_e649));
}
let _e960 = phi_7031_;
let _e962 = phi_7030_;
let _e963 = (*w_3);
let _e967 = given.uOwn[1i];
param_150 = (_e963 + vec2<f32>(0f, (0.16f * max(abs(_e648), max(-(_e967), 0f)))));
let _e974 = (*b_6);
param_151 = _e974;
param_152 = _e823;
urHouses_f((&param_150), (&param_151), (&param_152));
let _e975 = param_152;
let _e979 = mix(_e975, mix((_e943 * (1f + ((0.6f * (_e947 - 0.5f)) * _e950))), _e962, vec3(_e960)), vec3(_e633));
let _e980 = (*w_3)[1u];
param_153 = vec2<f32>(_e627, (abs((_e980 + 0.03f)) - 0.03f));
let _e985 = (*b_6);
param_154 = _e985;
param_155 = 0f;
param_156 = _e979;
urTrees_f((&param_153), (&param_154), (&param_155), (&param_156));
let _e986 = param_156;
let _e988 = (*w_3)[1u];
param_157 = (-0.03f - _e988);
let _e991 = (*b_6);
param_158 = _e991;
let _e992 = urIn_f((&param_157), (&param_158));
return mix(_e979, _e986, vec3(mix(1f, (0.75f * _e960), _e992)));
}
fn urMore_f(H: ptr<function, vec3<f32>>, shift: ptr<function, vec2<f32>>) {
var n_1: vec3<f32>;
var f_2: vec2<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var c_9: vec3<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var phi_7312_: f32;
var phi_7316_: vec3<f32>;
var phi_7315_: f32;
var phi_7314_: f32;
var phi_7313_: i32;
var phi_7317_: f32;
var phi_7318_: f32;
var phi_7323_: vec3<f32>;
var phi_7324_: vec3<f32>;
var phi_7321_: vec3<f32>;
var phi_7322_: vec3<f32>;
var phi_7325_: vec3<f32>;
var phi_7363_: vec3<f32>;
var phi_7353_: f32;
var phi_7350_: f32;
var phi_7355_: vec3<f32>;
var phi_7352_: f32;
var phi_7342_: f32;
var local: f32;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
let _e580 = urN;
n_1 = _e580;
let _e582 = n_1[2u];
if (abs(_e582) > 0.5f) {
let _e586 = urQ[0u];
phi_7312_ = _e586;
} else {
let _e588 = urQ[2u];
phi_7312_ = _e588;
}
let _e590 = phi_7312_;
let _e591 = n_1[2u];
let _e595 = select(vec3<f32>(0f, 0f, 1f), vec3<f32>(1f, 0f, 0f), vec3((abs(_e591) > 0.5f)));
let _e598 = given.uOwn[5i];
let _e600 = urWall;
if ((_e598 > 0f) && (_e600 > 0f)) {
let _e604 = urQ[1u];
let _e605 = (_e604 * 11.764706f);
let _e606 = floor(_e605);
let _e613 = ((_e590 * 4.166667f) + (0.5f * (_e606 - (floor((_e606 / 2f)) * 2f))));
f_2 = vec2<f32>(fract(_e613), fract(_e605));
let _e620 = f_2[0u];
let _e621 = f_2[0u];
let _e626 = f_2[1u];
let _e627 = f_2[1u];
param_159 = (vec2<f32>(floor(_e613), _e606) + vec2<f32>(3f, 3f));
let _e633 = hash21_f((&param_159));
let _e634 = urPx;
param_160 = 0.002f;
param_161 = (0.009f + _e634);
param_162 = min((min(_e620, (1f - _e621)) * 0.24f), (min(_e626, (1f - _e627)) * 0.085f));
let _e636 = urUp_f((&param_160), (&param_161), (&param_162));
let _e639 = urQ[1u];
param_163 = (vec2<f32>(_e590, _e639) * 40f);
let _e642 = noise_f((&param_163));
let _e648 = urAlb;
urAlb = mix(_e648, (mix(vec3<f32>(0.4f, 0.34f, 0.29f), (mix(vec3<f32>(0.46f, 0.22f, 0.15f), vec3<f32>(0.64f, 0.4f, 0.28f), vec3(_e633)) * (0.7f + (0.5f * _e642))), vec3(_e636)) * 1.25f), vec3(_e598));
let _e652 = urBn;
let _e654 = f_2[0u];
let _e657 = f_2[0u];
let _e658 = f_2[0u];
param_164 = 0.03f;
param_165 = 0f;
param_166 = min(_e657, (1f - _e658));
let _e661 = urUp_f((&param_164), (&param_165), (&param_166));
let _e663 = f_2[1u];
let _e666 = f_2[1u];
let _e667 = f_2[1u];
param_167 = 0.2f;
param_168 = 0f;
param_169 = min(_e666, (1f - _e667));
let _e670 = urUp_f((&param_167), (&param_168), (&param_169));
urBn = normalize((_e652 + ((((_e595 * (_e654 - 0.5f)) * _e661) + ((vec3<f32>(0f, 1f, 0f) * (_e663 - 0.5f)) * _e670)) * (_e598 * 0.5f))));
}
let _e677 = urWall;
if ((_e598 < 0f) && (_e677 > 0f)) {
let _e680 = -(_e598);
let _e687 = urQ[1u];
let _e695 = given.uTime;
let _e701 = ((((_e590 * 11f) + (1.1f * sin((_e590 * 2.3f)))) + (0.35f * sin(((_e687 * 1.4f) + (_e590 * 3f))))) + (0.12f * sin(((_e695 * 0.25f) + (_e590 * 2f)))));
let _e702 = sin(_e701);
let _e703 = urBn;
let _e704 = cos(_e701);
let _e708 = vec3(_e680);
urBn = normalize(mix(_e703, (_e580 + ((_e595 * _e704) * 0.75f)), _e708));
let _e711 = urAlb;
param_170 = -1f;
param_171 = 0.5f;
param_172 = _e702;
let _e712 = urUp_f((&param_170), (&param_171), (&param_172));
urAlb = mix(_e711, (vec3<f32>(0.86f, 0.83f, 0.78f) * (0.6f + (0.4f * _e712))), _e708);
let _e720 = urAo;
urAo = (_e720 * mix(1f, (0.7f + (0.3f * _e702)), _e680));
let _e725 = (*shift)[0u];
(*shift)[0u] = (_e725 + ((_e598 * -0.018f) * _e704));
}
let _e729 = given.uOwn[6i];
if (_e729 > 0f) {
let _e731 = (*H);
let _e732 = urQ;
let _e736 = given.uVar;
let _e738 = urT;
let _e739 = urQ;
phi_7316_ = vec3<f32>(0f, 0f, 0f);
phi_7315_ = _e738;
phi_7314_ = 0f;
phi_7313_ = 0i;
loop {
let _e741 = phi_7316_;
let _e743 = phi_7315_;
let _e745 = phi_7314_;
let _e747 = phi_7313_;
local = _e745;
local_1 = _e743;
local_2 = _e741;
local_3 = _e745;
local_4 = _e745;
local_5 = _e745;
local_6 = _e743;
if (_e747 < 4i) {
let _e749 = (_e747 == 0i);
if _e749 {
phi_7318_ = 0.58f;
} else {
if (_e747 == 1i) {
phi_7317_ = 0.3f;
} else {
phi_7317_ = select(0.17f, 0.46f, (_e747 == 2i));
}
let _e754 = phi_7317_;
phi_7318_ = _e754;
}
let _e756 = phi_7318_;
let _e757 = (_e756 * _e729);
if (_e736 > 0.5f) {
if _e749 {
phi_7324_ = vec3<f32>(-0.05f, 0f, 1.5f);
} else {
if (_e747 == 1i) {
phi_7323_ = vec3<f32>(0.62f, 0f, 0.62f);
} else {
phi_7323_ = select(vec3<f32>(-0.5f, 0f, 0.55f), vec3<f32>(-1.25f, 0f, 1.45f), vec3((_e747 == 2i)));
}
let _e763 = phi_7323_;
phi_7324_ = _e763;
}
let _e765 = phi_7324_;
phi_7325_ = _e765;
} else {
if _e749 {
phi_7322_ = vec3<f32>(-0.75f, 0f, 1.5f);
} else {
if (_e747 == 1i) {
phi_7321_ = vec3<f32>(0.2f, 0f, 0.85f);
} else {
phi_7321_ = select(vec3<f32>(-0.3f, 0f, 0.3f), vec3<f32>(1.75f, 0f, 1f), vec3((_e747 == 2i)));
}
let _e771 = phi_7321_;
phi_7322_ = _e771;
}
let _e773 = phi_7322_;
phi_7325_ = _e773;
}
let _e775 = phi_7325_;
c_9 = _e775;
c_9[1u] = _e757;
let _e777 = urRo;
let _e778 = c_9;
let _e779 = (_e777 - _e778);
let _e780 = urRd;
let _e781 = dot(_e779, _e780);
let _e786 = ((_e781 * _e781) - (dot(_e779, _e779) - (_e757 * _e757)));
phi_7355_ = _e741;
phi_7352_ = _e743;
phi_7342_ = _e745;
if (_e786 > 0f) {
let _e790 = (-(_e781) - sqrt(_e786));
let _e794 = urWet;
phi_7363_ = _e741;
phi_7353_ = _e743;
phi_7350_ = _e745;
if (((_e790 > 0f) && (_e790 < _e743)) && (_e794 >= 1f)) {
let _e797 = c_9;
phi_7363_ = _e797;
phi_7353_ = _e790;
phi_7350_ = _e757;
}
let _e799 = phi_7363_;
let _e801 = phi_7353_;
let _e803 = phi_7350_;
phi_7355_ = _e799;
phi_7352_ = _e801;
phi_7342_ = _e803;
}
let _e805 = phi_7355_;
let _e807 = phi_7352_;
let _e809 = phi_7342_;
let _e810 = c_9;
let _e811 = (_e810 - _e739);
let _e812 = dot(_e811, normalize((_e731 - _e732)));
local_7 = _e805;
local_8 = _e807;
local_9 = _e809;
if (_e812 > 0f) {
param_173 = (_e757 * 1.06f);
param_174 = (_e757 * 0.94f);
param_175 = sqrt(max((dot(_e811, _e811) - (_e812 * _e812)), 0f));
let _e821 = urUp_f((&param_173), (&param_174), (&param_175));
let _e823 = urShade;
urShade = (_e823 * mix(1f, 0.15f, _e821));
}
let _e828 = max(((length(_e811) / _e757) - 1f), 0f);
let _e834 = urAo;
urAo = (_e834 * (1f - (0.6f * exp((_e828 * -3f)))));
continue;
} else {
break;
}
continuing {
let _e882 = local_7;
phi_7316_ = _e882;
let _e885 = local_8;
phi_7315_ = _e885;
let _e888 = local_9;
phi_7314_ = _e888;
phi_7313_ = (_e747 + 1i);
}
}
let _e838 = local;
if (_e838 > 0f) {
let _e840 = urRo;
let _e841 = urRd;
let _e843 = local_1;
urQ = (_e840 + (_e841 * _e843));
let _e846 = urQ;
let _e848 = local_2;
let _e851 = local_3;
let _e853 = local_4;
let _e855 = local_5;
let _e857 = ((_e846 - _e848) / vec3<f32>(_e851, _e853, _e855));
urBn = _e857;
urN = _e857;
let _e860 = given.uOwn[7i];
urAlb = (vec3<f32>(0.8f, 0.78f, 0.75f) * (1f + (0.3f * min(_e860, 0f))));
let _e865 = urOwn;
urOwn = (_e865 * 0.3f);
urDayIn = vec3<f32>(0f, 0f, 0f);
urShade = 1f;
(*shift) = vec2<f32>(0f, 0f);
param_176 = -1f;
param_177 = 0.4f;
let _e868 = urN[1u];
param_178 = _e868;
let _e869 = urUp_f((&param_176), (&param_177), (&param_178));
urAo = (0.55f + (0.45f * _e869));
let _e873 = local_6;
let _e877 = given.uRes[1u];
urPx = ((1.2f * _e873) / _e877);
}
}
return;
}
fn urBoards_f(across: ptr<function, f32>, along: ptr<function, f32>, w_4: ptr<function, f32>, seed: ptr<function, f32>, dark: ptr<function, vec3<f32>>, pale: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_179: f32;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
let _e567 = (*across);
let _e568 = (*w_4);
let _e569 = (_e567 / _e568);
let _e570 = floor(_e569);
let _e574 = (*dark);
let _e575 = (*pale);
let _e576 = (*seed);
param_179 = (_e570 + _e576);
let _e578 = hash11_f((&param_179));
let _e581 = (*across);
let _e583 = (*along);
param_180 = vec2<f32>((_e581 * 46f), ((_e583 * 2f) + (_e570 * 7f)));
let _e588 = noise_f((&param_180));
let _e592 = (*px);
let _e594 = (*w_4);
let _e597 = (*w_4);
param_181 = (0.5f - ((0.006f + _e592) / _e594));
param_182 = (0.5f - (0.002f / _e597));
param_183 = abs((fract(_e569) - 0.5f));
let _e600 = urUp_f((&param_181), (&param_182), (&param_183));
return ((mix(_e574, _e575, vec3(_e578)) * (0.82f + (0.3f * _e588))) * (1f - (0.7f * _e600)));
}
fn urAway_f(d_1: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e557 = (*d_1);
let _e560 = (*k);
return exp((-(max(_e557, 0f)) * _e560));
}
fn urLine_f(d_2: ptr<function, f32>, w_5: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
var param_184: f32;
var param_185: f32;
var param_186: f32;
let _e561 = (*w_5);
let _e562 = (*px_1);
let _e564 = (*d_2);
let _e566 = (*w_5);
param_184 = _e566;
param_185 = (_e561 + _e562);
param_186 = abs(_e564);
let _e567 = urUp_f((&param_184), (&param_185), (&param_186));
return (1f - _e567);
}
fn urPlaster_f(s_1: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> vec2<f32> {
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
let _e568 = (*s_1);
param_187 = ((_e568 * 1.4f) + vec2<f32>(3f, 3f));
let _e571 = noise_f((&param_187));
let _e572 = (*s_1);
param_188 = (_e572 * 5.3f);
let _e574 = noise_f((&param_188));
let _e575 = (*s_1);
param_189 = ((_e575 * 5.3f) + vec2<f32>(0.22f, -0.16f));
let _e578 = noise_f((&param_189));
let _e579 = (*s_1);
param_190 = (_e579 * 34f);
let _e581 = noise_f((&param_190));
let _e583 = (*px_2);
let _e587 = ((_e581 - 0.5f) * exp((_e583 * -60f)));
let _e588 = (*s_1);
param_191 = (((_e588 * vec2<f32>(1.1f, 1.5f)) + vec2((0.16f * _e574))) + vec2<f32>(7f, 7f));
let _e594 = noise_f((&param_191));
let _e597 = (*px_2);
param_192 = 0f;
param_193 = (0.004f + (1.2f * _e597));
param_194 = abs((_e594 - 0.5f));
let _e600 = urUp_f((&param_192), (&param_193), (&param_194));
param_195 = 0.52f;
param_196 = 0.75f;
param_197 = _e571;
let _e602 = urUp_f((&param_195), (&param_196), (&param_197));
return vec2<f32>(((((0.8f + (0.2f * _e571)) + (0.1f * (_e574 - 0.5f))) + (0.1f * _e587)) - (0.3f * ((1f - _e600) * _e602))), (((_e574 - _e578) * 1.2f) + (0.25f * _e587)));
}
fn urPool_f(f_3: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) {
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var rip: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
let _e568 = given.uOwn[6i];
let _e570 = (*f_3);
param_198 = ((_e570.xz * 1.1f) + vec2<f32>(4f, 4f));
let _e574 = noise_f((&param_198));
let _e576 = (*f_3);
param_199 = ((_e576.xz * 2.9f) + vec2<f32>(11f, 11f));
let _e580 = noise_f((&param_199));
let _e582 = ((0.62f * _e574) + (0.38f * _e580));
let _e583 = (_e568 * -0.9f);
let _e584 = (0.12f + _e583);
if (_e582 > _e584) {
return;
}
let _e587 = (*rd)[1u];
param_200 = _e584;
param_201 = (0.1f + _e583);
param_202 = _e582;
let _e595 = urUp_f((&param_200), (&param_201), (&param_202));
urWet = ((0.42f + (0.5f * pow((1f - clamp(-(_e587), 0f, 1f)), 3f))) * _e595);
let _e597 = (*f_3);
let _e599 = (_e597.xz * 5f);
let _e601 = given.uTime;
param_203 = (_e599 + vec2<f32>((0.3f * _e601), 2f));
let _e605 = noise_f((&param_203));
param_204 = ((_e599 * 1.2f) + vec2<f32>(9f, (-0.25f * _e601)));
let _e610 = noise_f((&param_204));
let _e614 = given.uLow;
rip = ((vec2<f32>(_e605, _e610) - vec2<f32>(0.5f, 0.5f)) * (0.03f + (0.05f * _e614)));
let _e619 = (*rd)[0u];
let _e621 = rip[0u];
let _e623 = (*rd)[1u];
let _e626 = (*rd)[2u];
let _e628 = rip[1u];
(*rd) = normalize(vec3<f32>((_e619 + _e621), -(_e623), (_e626 + _e628)));
let _e632 = (*f_3);
let _e633 = (*rd);
let _e634 = (*f_3);
let _e635 = (*ro);
let _e637 = urRd;
(*ro) = (_e632 - (_e633 * dot((_e634 - _e635), _e637)));
return;
}
fn urTurn_f(r_1: ptr<function, vec3<f32>>, yaw: ptr<function, f32>) -> vec3<f32> {
var param_205: f32;
let _e558 = (*r_1);
let _e560 = (*yaw);
param_205 = -(_e560);
let _e562 = rot_f((&param_205));
let _e563 = (_e558.xz * _e562);
(*r_1)[0u] = _e563.x;
(*r_1)[2u] = _e563.y;
let _e568 = (*r_1);
return normalize(_e568);
}
fn urRoom_f(p_4: ptr<function, vec2<f32>>, op: ptr<function, f32>) {
var lo: vec3<f32>;
var hi: vec3<f32>;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var param_206: vec3<f32>;
var param_207: f32;
var f_4: vec3<f32>;
var ld: vec2<f32>;
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var sg: vec3<f32>;
var m_1: vec3<f32>;
var n_2: vec3<f32>;
var q_4: vec3<f32>;
var ld_1: vec2<f32>;
var K: vec2<f32>;
var E: vec2<f32>;
var uv_1: vec2<f32>;
var ql: vec3<f32>;
var qe: vec3<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var pl: vec2<f32>;
var param_217: vec2<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var dq: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var c_10: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var k_1: vec3<f32>;
var S: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var phi_3275_: bool;
var phi_3352_: bool;
var phi_3360_: bool;
var phi_3376_: bool;
var phi_7042_: vec3<f32>;
var phi_7043_: vec3<f32>;
var phi_3529_: bool;
var phi_3585_: bool;
var phi_3604_: bool;
var phi_3610_: bool;
var phi_3616_: bool;
var phi_7056_: i32;
var phi_7055_: i32;
var phi_7048_: f32;
var phi_7054_: i32;
var phi_7047_: f32;
var phi_7076_: f32;
var phi_3701_: bool;
var phi_7068_: vec2<f32>;
var phi_7069_: vec2<f32>;
var phi_7073_: f32;
var phi_7113_: vec3<f32>;
var phi_7098_: vec3<f32>;
var phi_7063_: f32;
var phi_7064_: f32;
var phi_7115_: vec3<f32>;
var phi_7114_: vec3<f32>;
var phi_7102_: vec3<f32>;
var phi_7112_: vec3<f32>;
var phi_7097_: vec3<f32>;
var phi_7110_: vec3<f32>;
var phi_7095_: vec3<f32>;
var phi_7086_: f32;
var phi_7087_: f32;
var phi_4144_: bool;
var phi_7091_: f32;
var phi_4253_: bool;
var phi_4262_: bool;
lo = vec3<f32>(-1.9f, 0f, -3.4f);
hi = vec3<f32>(3.4f, 2.75f, 2.4f);
let _e643 = given.uOwn[4i];
if (_e643 > 0f) {
let _e646 = lo[0u];
lo[0u] = mix(_e646, -3.6f, _e643);
let _e648 = hi;
hi = mix(_e648, vec3<f32>(5.2f, 5.4f, 5.6f), vec3(_e643));
}
if (_e643 < 0f) {
let _e653 = lo[0u];
let _e654 = -(_e643);
lo[0u] = mix(_e653, -1.15f, _e654);
let _e656 = hi;
hi = mix(_e656, vec3<f32>(1.75f, 2.22f, 1.15f), vec3(_e654));
}
ro_1 = vec3<f32>(0.35f, 1.5f, -2.1f);
let _e660 = (*p_4)[0u];
let _e662 = (*p_4)[1u];
param_206 = vec3<f32>(_e660, (_e662 - 0.05f), 1.18f);
param_207 = -0.2f;
let _e665 = urTurn_f((&param_206), (&param_207));
rd_1 = _e665;
urRd = _e665;
let _e666 = ro_1;
urRo = _e666;
let _e669 = given.uOwn[6i];
let _e670 = (_e669 < 0f);
phi_3275_ = _e670;
if _e670 {
let _e672 = rd_1[1u];
phi_3275_ = (_e672 < -0.001f);
}
let _e675 = phi_3275_;
if _e675 {
let _e677 = ro_1[1u];
let _e680 = rd_1[1u];
let _e681 = (-(_e677) / _e680);
let _e682 = ro_1;
let _e683 = rd_1;
let _e685 = (_e682 + (_e683 * _e681));
f_4 = _e685;
let _e686 = (*op);
let _e691 = (*op);
let _e696 = vec2<f32>(-(cos((0.46f + (0.22f * _e686)))), -(sin((0.46f + (0.22f * _e691)))));
ld = _e696;
let _e698 = ld[1u];
let _e701 = ld[0u];
let _e702 = vec2<f32>(-(_e698), _e701);
let _e704 = hi[2u];
let _e706 = _e682.xz;
let _e709 = _e683.xz;
let _e712 = (dot((vec2<f32>(1.43f, _e704) - _e706), _e702) / min(dot(_e709, _e702), -0.001f));
let _e715 = hi[2u];
let _e718 = dot(((_e706 + (_e709 * _e712)) - vec2<f32>(1.43f, _e715)), _e696);
let _e720 = f_4[0u];
let _e722 = lo[0u];
let _e723 = (_e720 > _e722);
phi_3352_ = _e723;
if _e723 {
let _e724 = f_4[0u];
let _e726 = hi[0u];
phi_3352_ = (_e724 < _e726);
}
let _e729 = phi_3352_;
phi_3360_ = _e729;
if _e729 {
let _e731 = f_4[2u];
let _e732 = hi[2u];
phi_3360_ = (_e731 < _e732);
}
let _e735 = phi_3360_;
phi_3376_ = _e735;
if _e735 {
phi_3376_ = !(((((_e712 > 0f) && (_e712 < _e681)) && (_e718 > 0f)) && (_e718 < 0.88f)));
}
let _e745 = phi_3376_;
if _e745 {
param_208 = _e685;
let _e746 = ro_1;
param_209 = _e746;
let _e747 = rd_1;
param_210 = _e747;
urPool_f((&param_208), (&param_209), (&param_210));
let _e748 = param_209;
ro_1 = _e748;
let _e749 = param_210;
rd_1 = _e749;
}
}
let _e750 = rd_1;
let _e751 = step(vec3<f32>(0f, 0f, 0f), _e750);
sg = _e751;
let _e752 = lo;
let _e753 = hi;
let _e755 = ro_1;
m_1 = ((mix(_e752, _e753, _e751) - _e755) / (_e750 + ((_e751 - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.00001f)));
let _e762 = m_1[0u];
let _e764 = m_1[1u];
let _e766 = m_1[2u];
let _e768 = min(_e762, min(_e764, _e766));
let _e769 = m_1[2u];
if (_e768 == _e769) {
phi_7043_ = vec3<f32>(0f, 0f, -1f);
} else {
let _e771 = m_1[0u];
if (_e768 == _e771) {
let _e774 = sg[0u];
phi_7042_ = vec3<f32>((1f - (2f * _e774)), 0f, 0f);
} else {
let _e779 = sg[1u];
phi_7042_ = vec3<f32>(0f, (1f - (2f * _e779)), 0f);
}
let _e784 = phi_7042_;
phi_7043_ = _e784;
}
let _e786 = phi_7043_;
n_2 = _e786;
let _e787 = ro_1;
let _e788 = rd_1;
q_4 = (_e787 + (_e788 * _e768));
let _e791 = (*op);
let _e793 = (0.46f + (0.22f * _e791));
let _e795 = -(cos(_e793));
let _e796 = sin(_e793);
let _e798 = vec2<f32>(_e795, -(_e796));
ld_1 = _e798;
let _e800 = hi[2u];
let _e801 = vec2<f32>(1.43f, _e800);
K = _e801;
let _e803 = (_e801 + (_e798 * 0.88f));
E = _e803;
let _e804 = vec3<f32>(_e796, 0f, _e795);
uv_1 = vec2<f32>(0f, 0f);
let _e806 = K[0u];
let _e808 = K[1u];
let _e814 = (dot((vec3<f32>(_e806, 0f, _e808) - _e787), _e804) / min(dot(_e788, _e804), -0.001f));
let _e816 = (_e787 + (_e788 * _e814));
ql = _e816;
let _e819 = dot((_e816.xz - _e801), _e798);
let _e826 = ((((_e814 > 0f) && (_e814 < _e768)) && (_e819 > 0f)) && (_e819 < 0.88f));
phi_3529_ = _e826;
if _e826 {
let _e828 = ql[1u];
phi_3529_ = (_e828 < 2.06f);
}
let _e831 = phi_3529_;
if _e831 {
q_4 = _e816;
n_2 = _e804;
let _e833 = ql[1u];
uv_1 = vec2<f32>(_e819, _e833);
phi_7054_ = 1i;
phi_7047_ = _e814;
} else {
let _e835 = ro_1;
let _e839 = rd_1;
let _e843 = (dot((_e803 - _e835.xz), _e798) / min(dot(_e839.xz, _e798), -0.001f));
let _e845 = (_e835 + (_e839 * _e843));
qe = _e845;
let _e849 = dot((_e845.xz - _e803), _e804.xz);
let _e856 = ((((_e843 > 0f) && (_e843 < _e768)) && (_e849 < 0f)) && (_e849 > -0.045f));
phi_3585_ = _e856;
if _e856 {
let _e858 = qe[1u];
phi_3585_ = (_e858 < 2.06f);
}
let _e861 = phi_3585_;
if _e861 {
q_4 = _e845;
let _e863 = ld_1[0u];
let _e865 = ld_1[1u];
n_2 = vec3<f32>(_e863, 0f, _e865);
phi_7055_ = 2i;
phi_7048_ = _e843;
} else {
let _e868 = n_2[2u];
let _e869 = (_e868 < -0.5f);
phi_3604_ = _e869;
if _e869 {
let _e871 = q_4[0u];
phi_3604_ = (_e871 > 0.55f);
}
let _e874 = phi_3604_;
phi_3610_ = _e874;
if _e874 {
let _e876 = q_4[0u];
phi_3610_ = (_e876 < 1.43f);
}
let _e879 = phi_3610_;
phi_3616_ = _e879;
if _e879 {
let _e881 = q_4[1u];
phi_3616_ = (_e881 < 2.06f);
}
let _e884 = phi_3616_;
phi_7056_ = 0i;
if _e884 {
phi_7056_ = 3i;
}
let _e886 = phi_7056_;
phi_7055_ = _e886;
phi_7048_ = _e768;
}
let _e888 = phi_7055_;
let _e890 = phi_7048_;
phi_7054_ = _e888;
phi_7047_ = _e890;
}
let _e892 = phi_7054_;
let _e894 = phi_7047_;
let _e898 = given.uRes[1u];
let _e899 = ((1.2f * _e894) / _e898);
urPx = _e899;
let _e900 = n_2;
let _e901 = q_4;
let _e902 = lo;
let _e904 = hi;
if (_e892 == 3i) {
let _e909 = q_4[1u];
let _e911 = rd_1[1u];
let _e914 = rd_1[2u];
let _e916 = (_e909 + ((_e911 * 1.5f) / _e914));
let _e918 = given.uDrone;
let _e922 = given.uCue;
param_211 = -0.5f;
param_212 = 2.4f;
let _e926 = q_4[1u];
param_213 = _e926;
let _e927 = urUp_f((&param_211), (&param_212), (&param_213));
if (_e916 < 0f) {
phi_7076_ = 0.45f;
} else {
phi_7076_ = select(1f, 0.8f, (_e916 < 0.2f));
}
let _e933 = phi_7076_;
param_214 = 0.43f;
param_215 = 0.65f;
let _e936 = q_4[0u];
param_216 = _e936;
let _e937 = urUp_f((&param_214), (&param_215), (&param_216));
urOwn = ((((vec3<f32>(1f, 0.97f, 0.9f) * ((0.09f + (0.08f * _e918)) + (1.4f * _e922))) * _e927) * _e933) * _e937);
phi_7110_ = vec3<f32>(0f, 0f, 0f);
phi_7095_ = _e900;
} else {
let _e939 = (_e892 == 0i);
phi_3701_ = _e939;
if _e939 {
let _e941 = n_2[1u];
phi_3701_ = (_e941 < 0.5f);
}
let _e944 = phi_3701_;
if _e944 {
let _e946 = n_2[2u];
if (_e946 < -0.5f) {
let _e948 = q_4;
phi_7069_ = _e948.xy;
} else {
let _e951 = n_2[1u];
if (_e951 < -0.5f) {
let _e953 = q_4;
phi_7068_ = (_e953.xz + vec2<f32>(3f, 3f));
} else {
let _e957 = q_4[2u];
let _e960 = q_4[1u];
phi_7068_ = vec2<f32>((_e957 + 9f), _e960);
}
let _e963 = phi_7068_;
phi_7069_ = _e963;
}
let _e965 = phi_7069_;
param_217 = _e965;
param_218 = _e899;
let _e966 = urPlaster_f((&param_217), (&param_218));
pl = _e966;
let _e968 = pl[0u];
let _e969 = (vec3<f32>(0.84f, 0.79f, 0.7f) * _e968);
let _e971 = n_2[1u];
phi_7113_ = _e969;
phi_7098_ = _e900;
if (_e971 > -0.5f) {
let _e974 = q_4[1u];
param_219 = (0.93f - _e974);
param_220 = _e899;
let _e976 = urIn_f((&param_219), (&param_220));
param_221 = ((_e965 * 3.1f) + vec2<f32>(20f, 20f));
let _e979 = noise_f((&param_221));
param_222 = (_e965 * 17f);
let _e981 = noise_f((&param_222));
param_223 = 0.8f;
param_224 = 0.88f;
param_225 = (_e979 + (0.25f * _e981));
let _e984 = urUp_f((&param_223), (&param_224), (&param_225));
let _e985 = pl[0u];
let _e993 = pl[1u];
let _e995 = q_4[1u];
let _e996 = (_e995 - 0.95f);
let _e998 = q_4[1u];
let _e1001 = q_4[0u];
let _e1005 = q_4[1u];
dq = vec2<f32>((abs((_e1001 - 0.99f)) - 0.44f), (_e1005 - 2.06f));
let _e1008 = n_2[2u];
if (_e1008 < -0.5f) {
let _e1011 = dq[0u];
let _e1013 = dq[1u];
phi_7073_ = max(_e1011, _e1013);
} else {
phi_7073_ = 1f;
}
let _e1016 = phi_7073_;
param_226 = (0.1f - _e1016);
param_227 = _e899;
let _e1018 = urIn_f((&param_226), (&param_227));
let _e1019 = abs((_e996 * 22.222221f));
param_228 = (1f - _e1019);
param_229 = (_e899 * 22.222221f);
let _e1022 = urIn_f((&param_228), (&param_229));
let _e1023 = (1f - _e1018);
let _e1024 = (_e1022 * _e1023);
param_230 = (0.17f - _e998);
param_231 = _e899;
let _e1026 = urIn_f((&param_230), (&param_231));
let _e1027 = (_e1026 * _e1023);
let _e1029 = max(max(_e1024, _e1027), _e1018);
param_232 = -0.05f;
param_233 = -0.005f;
param_234 = (_e998 - 0.17f);
let _e1035 = urUp_f((&param_232), (&param_233), (&param_234));
param_235 = (_e1016 - 0.092f);
param_236 = 0.006f;
param_237 = _e899;
let _e1039 = urLine_f((&param_235), (&param_236), (&param_237));
param_238 = (_e1016 - 0.045f);
param_239 = 0.005f;
param_240 = _e899;
let _e1041 = urLine_f((&param_238), (&param_239), (&param_240));
let _e1046 = q_4[1u];
param_241 = 0.075f;
param_242 = 0f;
param_243 = (0.905f - _e1046);
let _e1048 = urUp_f((&param_241), (&param_242), (&param_243));
let _e1050 = q_4[1u];
let _e1054 = urAo;
urAo = (_e1054 * (1f - (((0.55f * _e1023) * _e1048) * step(_e1050, 0.905f))));
param_244 = (_e1016 - 0.1f);
param_245 = 30f;
let _e1059 = urAway_f((&param_244), (&param_245));
let _e1062 = urAo;
urAo = (_e1062 * (1f - ((0.45f * (1f - _e1029)) * _e1059)));
let _e1064 = n_2;
phi_7113_ = mix(mix(_e969, (vec3<f32>(0.66f, 0.67f, 0.58f) * _e985), vec3((_e976 * (1f - (0.8f * _e984))))), vec3<f32>(0.72f, 0.68f, 0.59f), vec3(_e1029));
phi_7098_ = normalize((_e1064 + vec3<f32>(0f, mix(mix(mix((_e993 * 0.55f), ((_e996 * 19.999998f) * _e1019), _e1024), (_e1035 * 0.8f), _e1027), ((_e1039 - _e1041) * 0.5f), _e1018), 0f)));
}
let _e1069 = phi_7113_;
let _e1071 = phi_7098_;
phi_7112_ = _e1069;
phi_7097_ = _e1071;
} else {
if _e939 {
let _e1073 = q_4[0u];
param_246 = (_e1073 + 5f);
let _e1076 = q_4[2u];
param_247 = _e1076;
param_248 = 0.19f;
param_249 = 3f;
param_250 = vec3<f32>(0.3f, 0.2f, 0.13f);
param_251 = vec3<f32>(0.42f, 0.3f, 0.2f);
param_252 = _e899;
let _e1077 = urBoards_f((&param_246), (&param_247), (&param_248), (&param_249), (&param_250), (&param_251), (&param_252));
let _e1078 = hi[2u];
let _e1079 = q_4[2u];
param_253 = (_e1078 - _e1079);
param_254 = 5f;
let _e1081 = urAway_f((&param_253), (&param_254));
let _e1083 = q_4[0u];
param_255 = (abs((_e1083 - 1f)) - 0.6f);
param_256 = 8f;
let _e1087 = urAway_f((&param_255), (&param_256));
let _e1090 = urAo;
urAo = (_e1090 * (1f - ((0.5f * _e1081) * _e1087)));
phi_7114_ = _e1077;
phi_7102_ = _e900;
} else {
let _e1093 = uv_1[0u];
let _e1098 = uv_1[1u];
if (_e1098 < 0.92f) {
let _e1100 = uv_1[1u];
phi_7063_ = (abs((_e1100 - 0.5f)) - 0.3f);
} else {
let _e1104 = uv_1[1u];
phi_7063_ = (abs((_e1104 - 1.48f)) - 0.42f);
}
let _e1109 = phi_7063_;
c_10 = vec2<f32>((abs((_e1093 - 0.44f)) - 0.205f), _e1109);
let _e1112 = c_10[0u];
let _e1116 = c_10[1u];
let _e1117 = max((abs(_e1112) - 0.145f), _e1116);
param_257 = _e1117;
param_258 = 0.014f;
param_259 = _e899;
let _e1118 = urLine_f((&param_257), (&param_258), (&param_259));
let _e1119 = uv_1;
param_260 = (_e1119 * vec2<f32>(50f, 4f));
let _e1121 = noise_f((&param_260));
let _e1128 = n_2;
let _e1129 = c_10[1u];
if (_e1117 == _e1129) {
let _e1132 = uv_1[1u];
let _e1135 = uv_1[1u];
phi_7064_ = ((1.1f * _e1118) * sign((select(1.48f, 0.5f, (_e1132 < 0.92f)) - _e1135)));
} else {
phi_7064_ = 0f;
}
let _e1140 = phi_7064_;
let _e1144 = uv_1;
let _e1146 = length((_e1144 - vec2<f32>(0.81f, 1f)));
param_261 = (0.026f - _e1146);
param_262 = _e899;
let _e1149 = urIn_f((&param_261), (&param_262));
phi_7115_ = mix(((vec3<f32>(0.72f, 0.68f, 0.59f) * (0.9f + (0.14f * _e1121))) * (1f - (0.28f * _e1118))), vec3<f32>(0.1f, 0.08f, 0.05f), vec3(_e1149));
if (_e892 == 2i) {
phi_7115_ = vec3<f32>(0.5f, 0.46f, 0.39f);
}
let _e1154 = phi_7115_;
phi_7114_ = _e1154;
phi_7102_ = normalize((_e1128 + vec3<f32>(0f, _e1140, 0f)));
}
let _e1156 = phi_7114_;
let _e1158 = phi_7102_;
phi_7112_ = _e1156;
phi_7097_ = _e1158;
}
let _e1160 = phi_7112_;
let _e1162 = phi_7097_;
phi_7110_ = _e1160;
phi_7095_ = _e1162;
}
let _e1164 = phi_7110_;
let _e1166 = phi_7095_;
let _e1167 = (_e892 == 0i);
if _e1167 {
k_1 = (vec3<f32>(1f, 1f, 1f) - (exp((-(min((_e901 - _e902), (_e904 - _e901))) * 4f)) * 0.45f));
let _e1174 = n_2[0u];
if (abs(_e1174) > 0.5f) {
let _e1178 = k_1[1u];
let _e1180 = k_1[2u];
phi_7087_ = (_e1178 * _e1180);
} else {
let _e1183 = n_2[1u];
if (abs(_e1183) > 0.5f) {
let _e1187 = k_1[0u];
let _e1189 = k_1[2u];
phi_7086_ = (_e1187 * _e1189);
} else {
let _e1192 = k_1[0u];
let _e1194 = k_1[1u];
phi_7086_ = (_e1192 * _e1194);
}
let _e1197 = phi_7086_;
phi_7087_ = _e1197;
}
let _e1199 = phi_7087_;
let _e1200 = urAo;
urAo = (_e1200 * _e1199);
}
phi_4144_ = _e1167;
if _e1167 {
let _e1203 = n_2[2u];
phi_4144_ = (_e1203 > -0.5f);
}
let _e1206 = phi_4144_;
if _e1206 {
if (_e643 == 0f) {
phi_7091_ = 3.45f;
} else {
let _e1208 = hi[2u];
phi_7091_ = (_e1208 + 1.05f);
}
let _e1211 = phi_7091_;
S = vec2<f32>(2.3f, _e1211);
let _e1214 = S[1u];
let _e1216 = q_4[2u];
let _e1217 = (_e1214 - _e1216);
let _e1219 = q_4[0u];
let _e1221 = S[0u];
let _e1223 = ((_e1219 - _e1221) / _e1217);
let _e1224 = S[0u];
let _e1226 = S[1u];
let _e1227 = hi[2u];
let _e1229 = ((0.55f - _e1224) / (_e1226 - _e1227));
let _e1231 = E[0u];
let _e1232 = S[0u];
let _e1234 = S[1u];
let _e1236 = E[1u];
param_263 = ((_e1223 - _e1229) - 0.03f);
param_264 = 0.05f;
let _e1242 = urIn_f((&param_263), (&param_264));
param_265 = (mix(_e1229, ((_e1231 - _e1232) / (_e1234 - _e1236)), 0.5f) - _e1223);
param_266 = 0.05f;
let _e1244 = urIn_f((&param_265), (&param_266));
let _e1247 = q_4[1u];
param_267 = (0.16f + ((1.9f - _e1247) / _e1217));
param_268 = 0.05f;
let _e1251 = urIn_f((&param_267), (&param_268));
let _e1255 = given.uCue;
urDayIn = ((vec3<f32>(1f, 0.97f, 0.9f) * ((_e1242 * _e1244) * _e1251)) * (0.03f + (1.1f * _e1255)));
}
let _e1259 = q_4;
urQ = _e1259;
let _e1260 = n_2;
urN = _e1260;
urBn = _e1166;
urAlb = _e1164;
urT = _e894;
phi_4253_ = _e1167;
if _e1167 {
let _e1262 = n_2[1u];
phi_4253_ = (abs(_e1262) < 0.5f);
}
let _e1266 = phi_4253_;
phi_4262_ = _e1266;
if _e1266 {
let _e1268 = q_4[1u];
let _e1270 = hi[1u];
phi_4262_ = (_e1268 < (_e1270 - 0.02f));
}
let _e1274 = phi_4262_;
urWall = select(0f, 1f, _e1274);
return;
}
fn urCrates_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, tmax: ptr<function, f32>, id_1: ptr<function, i32>, n_3: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>) -> f32 {
var cs: vec2<f32>;
var o: vec3<f32>;
var d_3: vec3<f32>;
var a0_: vec3<f32>;
var a1_: vec3<f32>;
var phi_7140_: i32;
var phi_7141_: f32;
var phi_7143_: f32;
(*id_1) = -1i;
(*n_3) = vec3<f32>(0f, 0f, 0f);
(*l) = vec3<f32>(0f, 0f, 0f);
phi_7140_ = 0i;
loop {
let _e570 = phi_7140_;
if (_e570 < 7i) {
let _e574 = table_1[_e570][3u];
cs = normalize(vec2<f32>(1f, _e574));
let _e578 = cs[0u];
let _e580 = cs[1u];
let _e582 = cs[1u];
let _e583 = cs[0u];
let _e586 = mat2x2<f32>(vec2<f32>(_e578, -(_e580)), vec2<f32>(_e582, _e583));
let _e589 = given.uOwn[4i];
let _e590 = max(_e589, 0f);
let _e591 = (_e570 < 6i);
if _e591 {
phi_7141_ = (1f - _e590);
} else {
phi_7141_ = 1f;
}
let _e594 = phi_7141_;
if (_e594 < 0.02f) {
continue;
}
let _e596 = (*ro_2);
let _e598 = table_1[_e570];
if _e591 {
phi_7143_ = _e594;
} else {
phi_7143_ = (1f + (0.9f * _e590));
}
let _e603 = phi_7143_;
let _e606 = (_e596 - (_e598.xyz * vec3<f32>(1f, _e603, 1f)));
o = _e606;
let _e607 = (*rd_2);
d_3 = _e607;
let _e609 = (_e606.xz * _e586);
o[0u] = _e609.x;
o[2u] = _e609.y;
let _e615 = (_e607.xz * _e586);
d_3[0u] = _e615.x;
d_3[2u] = _e615.y;
let _e620 = d_3;
let _e624 = (_e620 + ((step(vec3<f32>(0f, 0f, 0f), _e620) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.00001f));
let _e628 = table_2[_e570];
let _e630 = ((abs((vec3<f32>(1f, 1f, 1f) / _e624)) * _e628) * _e594);
let _e632 = o;
let _e633 = ((vec3<f32>(-1f, -1f, -1f) / _e624) * _e632);
a0_ = (_e633 - _e630);
a1_ = (_e633 + _e630);
let _e637 = a0_[0u];
let _e639 = a0_[1u];
let _e641 = a0_[2u];
let _e643 = max(_e637, max(_e639, _e641));
let _e645 = a1_[0u];
let _e647 = a1_[1u];
let _e649 = a1_[2u];
let _e655 = (*tmax);
if (((_e643 < min(_e645, min(_e647, _e649))) && (_e643 > 0.002f)) && (_e643 < _e655)) {
(*tmax) = _e643;
(*id_1) = _e570;
let _e658 = o;
let _e659 = d_3;
(*l) = (_e658 + (_e659 * _e643));
let _e664 = a0_[0u];
let _e667 = a0_[1u];
let _e670 = a0_[2u];
(*n_3) = (-(sign(_e659)) * vec3<f32>(select(0f, 1f, (_e664 == _e643)), select(0f, 1f, (_e667 == _e643)), select(0f, 1f, (_e670 == _e643))));
let _e675 = (*n_3);
let _e677 = (_e586 * _e675.xz);
(*n_3)[0u] = _e677.x;
(*n_3)[2u] = _e677.y;
}
continue;
} else {
break;
}
continuing {
phi_7140_ = (_e570 + 1i);
}
}
let _e683 = (*tmax);
return _e683;
}
fn urAttic_f(p_5: ptr<function, vec2<f32>>, op_1: ptr<function, f32>) {
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var param_269: vec3<f32>;
var param_270: f32;
var f_5: vec3<f32>;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: f32;
var param_274: i32;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: i32;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var q_5: vec3<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: vec2<f32>;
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
var param_304: f32;
var param_305: vec3<f32>;
var param_306: vec3<f32>;
var param_307: f32;
var a_2: vec3<f32>;
var u: vec2<f32>;
var hu: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: vec3<f32>;
var param_315: vec3<f32>;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
var param_324: vec3<f32>;
var param_325: vec3<f32>;
var param_326: f32;
var param_327: i32;
var param_328: vec3<f32>;
var param_329: vec3<f32>;
var w_6: vec3<f32>;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: i32;
var param_340: vec3<f32>;
var param_341: vec3<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var phi_7153_: f32;
var phi_7148_: f32;
var phi_7147_: f32;
var phi_7167_: f32;
var phi_7150_: f32;
var phi_4558_: bool;
var phi_4585_: bool;
var phi_7158_: f32;
var phi_7171_: f32;
var phi_7173_: f32;
var phi_7174_: i32;
var phi_7175_: i32;
var phi_7176_: vec3<f32>;
var phi_7177_: vec3<f32>;
var phi_7178_: vec3<f32>;
var phi_7245_: vec3<f32>;
var phi_7194_: i32;
var phi_7186_: f32;
var phi_7244_: vec3<f32>;
var phi_7193_: i32;
var phi_7185_: f32;
var phi_7243_: vec3<f32>;
var phi_7189_: i32;
var phi_7184_: f32;
var phi_7242_: vec3<f32>;
var phi_7188_: i32;
var phi_7216_: f32;
var phi_7218_: f32;
var phi_7219_: f32;
var phi_7197_: vec2<f32>;
var phi_7198_: vec2<f32>;
var phi_7199_: vec2<f32>;
var phi_7200_: vec2<f32>;
var phi_7302_: vec3<f32>;
var phi_7301_: vec3<f32>;
var phi_7298_: vec3<f32>;
var phi_7272_: f32;
let _e644 = given.uOwn[4i];
phi_7153_ = 3.3f;
phi_7148_ = 1.95f;
phi_7147_ = 2.75f;
if (_e644 > 0f) {
phi_7153_ = mix(3.3f, 6.6f, _e644);
phi_7148_ = mix(1.95f, 3.5f, _e644);
phi_7147_ = mix(2.75f, 4.9f, _e644);
}
let _e650 = phi_7153_;
let _e652 = phi_7148_;
let _e654 = phi_7147_;
phi_7167_ = _e654;
phi_7150_ = _e652;
if (_e644 < 0f) {
let _e656 = -(_e644);
phi_7167_ = mix(_e654, 2.35f, _e656);
phi_7150_ = mix(_e652, 1.55f, _e656);
}
let _e660 = phi_7167_;
let _e662 = phi_7150_;
ro_3 = vec3<f32>(-0.65f, 1.3f, -1.15f);
let _e664 = (*p_5)[0u];
let _e666 = (*p_5)[1u];
param_269 = vec3<f32>(_e664, (_e666 - 0.02f), 1.08f);
param_270 = 0.33f;
let _e669 = urTurn_f((&param_269), (&param_270));
rd_3 = _e669;
urRd = _e669;
let _e670 = ro_3;
urRo = _e670;
let _e673 = given.uOwn[6i];
let _e674 = (_e673 < 0f);
phi_4558_ = _e674;
if _e674 {
let _e676 = rd_3[1u];
phi_4558_ = (_e676 < -0.001f);
}
let _e679 = phi_4558_;
if _e679 {
let _e681 = ro_3[1u];
let _e684 = rd_3[1u];
let _e685 = (-(_e681) / _e684);
let _e686 = ro_3;
let _e687 = rd_3;
let _e689 = (_e686 + (_e687 * _e685));
f_5 = _e689;
let _e691 = f_5[0u];
let _e693 = (abs(_e691) < _e662);
phi_4585_ = _e693;
if _e693 {
let _e695 = f_5[2u];
phi_4585_ = (_e695 < _e650);
}
let _e698 = phi_4585_;
if _e698 {
let _e699 = ro_3;
param_271 = _e699;
let _e700 = rd_3;
param_272 = _e700;
param_273 = _e685;
let _e701 = urCrates_f((&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
let _e702 = param_274;
if (_e702 < 0i) {
param_277 = _e689;
let _e704 = ro_3;
param_278 = _e704;
let _e705 = rd_3;
param_279 = _e705;
urPool_f((&param_277), (&param_278), (&param_279));
let _e706 = param_278;
ro_3 = _e706;
let _e707 = param_279;
rd_3 = _e707;
}
}
}
let _e709 = ro_3[2u];
let _e712 = rd_3[2u];
let _e714 = ((_e650 - _e709) / max(_e712, 0.001f));
let _e716 = rd_3[1u];
if (_e716 < 0f) {
let _e719 = ro_3[1u];
let _e721 = rd_3[1u];
phi_7158_ = (-(_e719) / min(_e721, -0.0001f));
} else {
phi_7158_ = 10000f;
}
let _e725 = phi_7158_;
let _e727 = rd_3[0u];
let _e729 = select(-1f, 1f, (_e727 > 0f));
let _e732 = ro_3[0u];
let _e734 = rd_3[0u];
let _e737 = (((_e729 * _e662) - _e732) / (_e734 + (_e729 * 0.0001f)));
let _e738 = rd_3[0u];
let _e740 = rd_3[1u];
let _e741 = ((1.12f * _e738) + _e740);
let _e742 = rd_3[0u];
let _e744 = rd_3[1u];
let _e745 = ((-1.12f * _e742) + _e744);
if (_e741 > 0.0001f) {
let _e748 = ro_3[0u];
let _e752 = ro_3[1u];
phi_7171_ = ((((_e660 + 0.16f) - (1.12f * _e748)) - _e752) / _e741);
} else {
phi_7171_ = 10000f;
}
let _e756 = phi_7171_;
if (_e745 > 0.0001f) {
let _e759 = ro_3[0u];
let _e763 = ro_3[1u];
phi_7173_ = ((((_e660 + 0.16f) + (1.12f * _e759)) - _e763) / _e745);
} else {
phi_7173_ = 10000f;
}
let _e767 = phi_7173_;
let _e768 = min(_e756, _e767);
let _e769 = (_e756 < _e767);
let _e770 = select(-1f, 1f, _e769);
let _e775 = min(min(_e714, _e725), min(_e737, _e768));
if (_e775 == _e714) {
phi_7175_ = 1i;
} else {
if (_e775 == _e725) {
phi_7174_ = 2i;
} else {
phi_7174_ = select(4i, 3i, (_e775 == _e737));
}
let _e781 = phi_7174_;
phi_7175_ = _e781;
}
let _e783 = phi_7175_;
let _e787 = normalize(vec3<f32>((_e770 * -1.12f), -1f, 0f));
if (_e783 == 1i) {
phi_7178_ = vec3<f32>(0f, 0f, -1f);
} else {
if (_e783 == 2i) {
phi_7177_ = vec3<f32>(0f, 1f, 0f);
} else {
if (_e783 == 3i) {
phi_7176_ = vec3<f32>(-(_e729), 0f, 0f);
} else {
phi_7176_ = _e787;
}
let _e794 = phi_7176_;
phi_7177_ = _e794;
}
let _e796 = phi_7177_;
phi_7178_ = _e796;
}
let _e798 = phi_7178_;
let _e800 = (_e768 - (0.16f / max(select(_e745, _e741, _e769), 0.0001f)));
phi_7243_ = _e798;
phi_7189_ = _e783;
phi_7184_ = _e775;
if ((_e800 < _e775) && (_e800 > 0f)) {
let _e804 = ro_3[2u];
let _e805 = rd_3[2u];
let _e811 = (fract((((_e804 + (_e805 * _e800)) * 0.86956525f) + 0.1f)) * 1.15f);
let _e813 = rd_3[2u];
let _e816 = (_e800 + ((1.15f - _e811) / max(_e813, 0.001f)));
if (_e811 < 0.1f) {
phi_7244_ = _e787;
phi_7193_ = 5i;
phi_7185_ = _e800;
} else {
phi_7245_ = _e798;
phi_7194_ = _e783;
phi_7186_ = _e775;
if (_e816 < _e775) {
phi_7245_ = vec3<f32>(0f, 0f, -1f);
phi_7194_ = 5i;
phi_7186_ = _e816;
}
let _e820 = phi_7245_;
let _e822 = phi_7194_;
let _e824 = phi_7186_;
phi_7244_ = _e820;
phi_7193_ = _e822;
phi_7185_ = _e824;
}
let _e826 = phi_7244_;
let _e828 = phi_7193_;
let _e830 = phi_7185_;
phi_7243_ = _e826;
phi_7189_ = _e828;
phi_7184_ = _e830;
}
let _e832 = phi_7243_;
let _e834 = phi_7189_;
let _e836 = phi_7184_;
let _e837 = ro_3;
param_280 = _e837;
let _e838 = rd_3;
param_281 = _e838;
param_282 = _e836;
let _e839 = urCrates_f((&param_280), (&param_281), (&param_282), (&param_283), (&param_284), (&param_285));
let _e840 = param_283;
let _e841 = param_284;
let _e842 = param_285;
phi_7242_ = _e832;
phi_7188_ = _e834;
if (_e840 >= 0i) {
phi_7242_ = _e841;
phi_7188_ = select(5i, 6i, (_e840 < 6i));
}
let _e847 = phi_7242_;
let _e849 = phi_7188_;
let _e850 = ro_3;
let _e851 = rd_3;
let _e853 = (_e850 + (_e851 * _e839));
q_5 = _e853;
let _e857 = given.uRes[1u];
let _e858 = ((1.2f * _e839) / _e857);
urPx = _e858;
let _e859 = (_e849 == 4i);
let _e860 = (_e849 == 3i);
let _e862 = (_e849 == 1i);
if ((_e859 || _e860) || _e862) {
if _e862 {
let _e865 = q_5[1u];
phi_7216_ = _e865;
} else {
let _e867 = q_5[2u];
phi_7216_ = (_e867 + (11f * _e770));
}
let _e871 = phi_7216_;
if _e862 {
let _e873 = q_5[0u];
phi_7219_ = (_e873 + 10f);
} else {
if _e860 {
let _e876 = q_5[1u];
phi_7218_ = (_e876 + 5f);
} else {
let _e879 = q_5[1u];
let _e881 = q_5[0u];
phi_7218_ = (((_e879 - ((_e770 * _e881) * 0.89285713f)) * 0.75f) + 9f);
}
let _e888 = phi_7218_;
phi_7219_ = _e888;
}
let _e890 = phi_7219_;
param_286 = _e890;
param_287 = _e871;
param_288 = 0.24f;
param_289 = 2f;
param_290 = vec3<f32>(0.74f, 0.68f, 0.59f);
param_291 = vec3<f32>(0.86f, 0.82f, 0.74f);
param_292 = _e858;
let _e891 = urBoards_f((&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291), (&param_292));
let _e892 = mix(vec3<f32>(0.78f, 0.72f, 0.63f), _e891, vec3<f32>(0.55f, 0.55f, 0.55f));
param_293 = vec2<f32>((_e890 * 9f), (_e871 * 1.3f));
let _e897 = noise_f((&param_293));
param_294 = 0.55f;
param_295 = 0.8f;
param_296 = _e897;
let _e898 = urUp_f((&param_294), (&param_295), (&param_296));
if _e859 {
let _e902 = q_5[2u];
let _e906 = (fract(((_e902 * 0.86956525f) + 0.1f)) * 1.15f);
param_297 = (_e906 - 0.1f);
param_298 = 12f;
let _e914 = urAway_f((&param_297), (&param_298));
let _e917 = urAo;
urAo = (_e917 * ((1f - (0.6f * exp(((_e906 - 1.15f) * 9f)))) - (0.45f * _e914)));
}
if _e862 {
let _e920 = q_5[0u];
let _e925 = q_5[1u];
param_299 = ((_e660 - (1.12f * abs(_e920))) - _e925);
param_300 = 4f;
let _e927 = urAway_f((&param_299), (&param_300));
let _e930 = urAo;
urAo = (_e930 * (1f - (0.5f * _e927)));
}
let _e933 = q_5[1u];
let _e939 = urAo;
urAo = (_e939 * (1f - (0.45f * exp((_e933 * -5f)))));
phi_7298_ = mix(_e892, (_e892 * vec3<f32>(0.72f, 0.6f, 0.47f)), vec3(_e898));
} else {
if (_e849 == 2i) {
let _e943 = q_5[0u];
param_301 = (_e943 + 10f);
let _e946 = q_5[2u];
param_302 = _e946;
param_303 = 0.24f;
param_304 = 7f;
param_305 = vec3<f32>(0.42f, 0.33f, 0.25f);
param_306 = vec3<f32>(0.55f, 0.45f, 0.35f);
param_307 = _e858;
let _e947 = urBoards_f((&param_301), (&param_302), (&param_303), (&param_304), (&param_305), (&param_306), (&param_307));
let _e948 = q_5[0u];
let _e950 = (_e662 - abs(_e948));
let _e956 = urAo;
urAo = (_e956 * (1f - (0.5f * exp((_e950 * -5f)))));
phi_7301_ = _e947;
} else {
if (_e849 == 6i) {
let _e960 = table_2[_e840];
let _e964 = (_e960 * max((1f - max(_e644, 0f)), 0.02f));
a_2 = (abs(_e842) / _e964);
let _e968 = a_2[1u];
let _e970 = a_2[0u];
let _e972 = a_2[2u];
let _e974 = (_e968 > max(_e970, _e972));
let _e975 = a_2[0u];
let _e976 = a_2[2u];
let _e977 = (_e975 > _e976);
if _e974 {
phi_7198_ = _e842.xz;
} else {
if _e977 {
phi_7197_ = _e842.zy;
} else {
phi_7197_ = _e842.xy;
}
let _e982 = phi_7197_;
phi_7198_ = _e982;
}
let _e984 = phi_7198_;
u = _e984;
if _e974 {
phi_7200_ = _e964.xz;
} else {
if _e977 {
phi_7199_ = _e964.zy;
} else {
phi_7199_ = _e964.xy;
}
let _e989 = phi_7199_;
phi_7200_ = _e989;
}
let _e991 = phi_7200_;
hu = _e991;
let _e993 = hu[1u];
let _e995 = hu[1u];
let _e1001 = u[0u];
let _e1004 = hu[0u];
param_308 = ((abs(_e1001) - _e1004) + 0.075f);
param_309 = _e858;
let _e1007 = urIn_f((&param_308), (&param_309));
let _e1009 = u[1u];
let _e1010 = hu[1u];
let _e1012 = u[0u];
let _e1013 = f32(_e840);
param_310 = (_e1009 + _e1010);
param_311 = (_e1012 + _e1013);
param_312 = ((_e993 * 2f) / max(floor((_e995 * 13f)), 2f));
param_313 = (_e1013 * 5f);
param_314 = vec3<f32>(0.6f, 0.45f, 0.29f);
param_315 = vec3<f32>(0.74f, 0.6f, 0.42f);
param_316 = (_e858 + 0.005f);
let _e1017 = urBoards_f((&param_310), (&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316));
let _e1020 = u[0u];
let _e1022 = hu[0u];
param_317 = ((abs(_e1020) - _e1022) + 0.078f);
param_318 = 0.004f;
param_319 = _e858;
let _e1025 = urLine_f((&param_317), (&param_318), (&param_319));
let _e1028 = hu[0u];
let _e1029 = u[0u];
let _e1032 = hu[1u];
let _e1033 = u[1u];
param_320 = 0f;
param_321 = 0.03f;
param_322 = min((_e1028 - abs(_e1029)), (_e1032 - abs(_e1033)));
let _e1037 = urUp_f((&param_320), (&param_321), (&param_322));
phi_7302_ = (mix(_e1017, vec3<f32>(0.6f, 0.45f, 0.29f), vec3(_e1007)) * ((1f - (0.45f * _e1025)) * (0.7f + (0.3f * _e1037))));
} else {
let _e1043 = q_5[1u];
let _e1046 = q_5[2u];
param_323 = vec2<f32>((_e1043 * 30f), (_e1046 * 50f));
let _e1049 = noise_f((&param_323));
phi_7302_ = (vec3<f32>(0.52f, 0.42f, 0.31f) * (0.75f + (0.45f * _e1049)));
}
let _e1054 = phi_7302_;
phi_7301_ = _e1054;
}
let _e1056 = phi_7301_;
phi_7298_ = _e1056;
}
let _e1058 = phi_7298_;
let _e1060 = (_e853 + (_e847 * 0.006f));
param_324 = _e1060;
param_325 = normalize((vec3<f32>(-0.1f, 1.82f, -3f) - _e853));
param_326 = 9f;
let _e1063 = urCrates_f((&param_324), (&param_325), (&param_326), (&param_327), (&param_328), (&param_329));
let _e1064 = param_327;
if (_e1064 >= 0i) {
urShade = 0.15f;
}
let _e1066 = dot(_e847, vec3<f32>(-0.8f, 0.59f, -0.11f));
let _e1067 = (*op_1);
let _e1068 = (0.24f * _e1067);
let _e1071 = (_e859 && (_e770 < 0f));
if ((_e1066 > 0f) || _e1071) {
if _e1071 {
phi_7272_ = 0f;
} else {
let _e1075 = q_5[0u];
let _e1079 = q_5[1u];
phi_7272_ = (((_e660 + (1.12f * _e1075)) - _e1079) * 0.6729475f);
}
let _e1083 = phi_7272_;
w_6 = (_e853 + (vec3<f32>(-0.8f, 0.59f, -0.11f) * _e1083));
let _e1087 = w_6[2u];
param_330 = (0.32f - abs((_e1087 - 1.3f)));
param_331 = 0.02f;
let _e1091 = urIn_f((&param_330), (&param_331));
let _e1093 = w_6[1u];
param_332 = (_e1093 - 1.3f);
param_333 = 0.02f;
let _e1095 = urIn_f((&param_332), (&param_333));
let _e1098 = w_6[1u];
param_334 = ((_e1068 + 1.38f) - _e1098);
param_335 = 0.02f;
let _e1100 = urIn_f((&param_334), (&param_335));
let _e1101 = ((_e1091 * _e1095) * _e1100);
if _e1071 {
let _e1104 = given.uCue;
urOwn = ((vec3<f32>(1f, 0.97f, 0.9f) * _e1101) * (0.4f + (1.2f * _e1104)));
} else {
if (_e1101 > 0.001f) {
param_336 = _e1060;
param_337 = vec3<f32>(-0.8f, 0.59f, -0.11f);
param_338 = 9f;
let _e1109 = urCrates_f((&param_336), (&param_337), (&param_338), (&param_339), (&param_340), (&param_341));
let _e1110 = param_339;
if (_e1110 < 0i) {
let _e1115 = given.uCue;
urDayIn = (((vec3<f32>(1f, 0.97f, 0.9f) * _e1101) * _e1066) * (0.4f + (3.4f * _e1115)));
}
}
}
}
let _e1119 = ro_3;
let _e1120 = (vec3<f32>(-1.22f, 1.4f, 1.3f) - _e1119);
let _e1121 = rd_3;
let _e1123 = -(dot(_e1121, vec3<f32>(-0.8f, 0.59f, -0.11f)));
let _e1124 = dot(_e1120, _e1121);
let _e1132 = clamp((((_e1123 * _e1124) + dot(_e1120, vec3<f32>(-0.8f, 0.59f, -0.11f))) / max((1f - (_e1123 * _e1123)), 0.01f)), 0f, 2.4f);
let _e1135 = (_e1132 * _e1123);
let _e1138 = ((_e1120 - (vec3<f32>(-0.8f, 0.59f, -0.11f) * _e1132)) - (_e1121 * (_e1124 + _e1135)));
let _e1140 = given.uCue;
let _e1144 = dot(_e1138, _e1138);
param_342 = 0f;
param_343 = 0.3f;
param_344 = ((_e839 - _e1124) - _e1135);
let _e1151 = urUp_f((&param_342), (&param_343), (&param_344));
let _e1156 = urOwn;
urOwn = (_e1156 + ((((vec3<f32>(1f, 0.97f, 0.9f) * (0.008f + (0.24f * _e1140))) * exp((_e1144 * -40f))) * _e1151) * (1f - (0.25f * _e1132))));
urQ = _e853;
urBn = _e847;
urN = _e847;
urAlb = _e1058;
urT = _e839;
urWall = select(0f, 1f, ((_e862 || _e860) || _e859));
return;
}
fn urSet_f() {
let _e556 = given.uLevel;
let _e557 = clamp(_e556, 0f, 1f);
let _e560 = given.uEnergy;
let _e566 = given.uTone;
urAp = ((0.75f + ((0.75f * _e557) * (0.6f + (0.9f * _e560)))) * (0.86f + (0.28f * _e566)));
let _e571 = given.uVar;
let _e572 = (_e571 > 0.5f);
urB = (((0.0026f + (0.0065f * _e557)) + (0.003f * (1f - _e566))) * select(1f, 0.8f, _e572));
let _e582 = given.uLoop;
urSun = (select(0.15f, 0.11f, _e572) - (0.05f * cos((6.2831855f * _e582))));
let _e587 = vec3(_e572);
let _e591 = given.uKind[0i];
let _e594 = given.uDrone;
urLow = mix(select(vec3<f32>(1f, 0.84f, 0.62f), vec3<f32>(1f, 0.62f, 0.36f), _e587), (_e591 * 1.1f), vec3((0.18f * _e594)));
urZen = mix(select(vec3<f32>(0.07f, 0.23f, 0.58f), vec3<f32>(0.09f, 0.23f, 0.52f), _e587), _e591, vec3((0.12f * _e594)));
urEarth = vec3<f32>(1f, 1f, 1f);
let _e604 = given.uOwn[7i];
if (_e604 > 0f) {
let _e606 = urLow;
let _e609 = given.uKind[1i];
let _e614 = vec3((0.9f * _e604));
urLow = mix(_e606, (((_e609 * _e609) * 1.15f) + vec3<f32>(0.04f, 0.04f, 0.04f)), _e614);
let _e616 = urZen;
urZen = mix(_e616, ((_e591 * _e591) * 0.85f), _e614);
}
let _e622 = given.uOwn[2i];
if (_e622 > 0f) {
let _e628 = urLow;
let _e629 = vec3((_e622 * (1f - (0.6f * max(_e604, 0f)))));
urLow = mix(_e628, vec3<f32>(1.35f, 0.46f, 0.16f), _e629);
let _e631 = urZen;
urZen = mix(_e631, vec3<f32>(0.3f, 0.17f, 0.3f), _e629);
let _e635 = urSun;
urSun = (_e635 * (1f - (0.72f * _e622)));
let _e637 = urEarth;
urEarth = mix(_e637, vec3<f32>(0.62f, 0.4f, 0.38f), vec3(_e622));
let _e642 = urAp;
urAp = (_e642 * (1f + (0.25f * _e622)));
}
if (_e622 < 0f) {
let _e647 = urLow;
let _e648 = urLow;
let _e650 = vec3(max(_e604, 0f));
let _e652 = vec3(-(_e622));
urLow = mix(_e647, mix(vec3<f32>(0.1f, 0.17f, 0.3f), (_e648 * 0.3f), _e650), _e652);
let _e654 = urZen;
let _e655 = urZen;
urZen = mix(_e654, mix(vec3<f32>(0.01f, 0.022f, 0.07f), (_e655 * 0.12f), _e650), _e652);
let _e659 = urEarth;
urEarth = mix(_e659, vec3<f32>(0.12f, 0.17f, 0.29f), _e652);
let _e663 = urAp;
urAp = (_e663 * (1f + (_e622 * -1.1f)));
}
let _e667 = given.uOwn[3i];
if (_e667 > 0f) {
let _e671 = urB;
urB = (_e671 * (1f + (9f * _e667)));
}
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_345: vec2<f32>;
var param_346: f32;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: vec3<f32>;
var param_350: vec2<f32>;
var l_1: vec3<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var ed: vec2<f32>;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var param_359: f32;
var bq: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: vec3<f32>;
var phi_5985_: bool;
var phi_7370_: vec2<f32>;
var phi_7365_: f32;
var phi_7366_: f32;
var phi_7385_: f32;
var phi_7376_: f32;
var phi_7375_: vec2<f32>;
var phi_7378_: vec3<f32>;
var phi_7387_: vec3<f32>;
urSet_f();
urWet = 1f;
urWall = 0f;
urOwn = vec3<f32>(0f, 0f, 0f);
urDayIn = vec3<f32>(0f, 0f, 0f);
urAo = 1f;
urShade = 1f;
let _e588 = given.uVar;
let _e589 = (_e588 > 0.5f);
let _e591 = given.uCue;
let _e594 = ((4f * _e591) * (1f - _e591));
if _e589 {
let _e595 = (*p_6);
param_345 = _e595;
param_346 = _e594;
urAttic_f((&param_345), (&param_346));
} else {
let _e596 = (*p_6);
param_347 = _e596;
param_348 = _e594;
urRoom_f((&param_347), (&param_348));
}
let _e598 = select(vec3<f32>(-0.95f, 1.92f, -3.1f), vec3<f32>(-0.1f, 1.82f, -3f), vec3(_e589));
let _e601 = given.uOwn[5i];
let _e602 = (_e601 != 0f);
phi_5985_ = _e602;
if !(_e602) {
let _e606 = given.uOwn[6i];
phi_5985_ = (_e606 > 0f);
}
let _e609 = phi_5985_;
phi_7370_ = vec2<f32>(0f, 0f);
if _e609 {
param_349 = _e598;
param_350 = vec2<f32>(0f, 0f);
urMore_f((&param_349), (&param_350));
let _e610 = param_350;
phi_7370_ = _e610;
}
let _e612 = phi_7370_;
let _e613 = urQ;
let _e614 = (_e598 - _e613);
l_1 = _e614;
let _e615 = dot(_e614, _e614);
let _e616 = sqrt(_e615);
let _e618 = l_1[2u];
let _e620 = max(-(_e618), 0.4f);
let _e623 = given.uSpace;
let _e626 = (select(0.72f, 0.66f, _e589) * (1.06f - (0.12f * _e623)));
let _e631 = urBn;
let _e637 = urN;
param_351 = -0.12f;
param_352 = 0.08f;
param_353 = (dot(_e637, _e614) / _e616);
let _e640 = urUp_f((&param_351), (&param_352), (&param_353));
if _e589 {
phi_7365_ = (((47f * _e620) / _e616) / (_e615 + 9f));
} else {
phi_7365_ = (37f / (_e615 + 4f));
}
let _e651 = phi_7365_;
let _e652 = (((((0.12f + (0.88f * max((dot(_e631, _e614) / _e616), 0f))) * _e640) * _e620) / _e616) * _e651);
let _e655 = given.uOwn[4i];
phi_7385_ = _e652;
if (_e655 != 0f) {
if (_e655 > 0f) {
phi_7366_ = (1f + (1.5f * _e655));
} else {
phi_7366_ = (1f + (0.35f * _e655));
}
let _e663 = phi_7366_;
phi_7385_ = (_e652 * _e663);
}
let _e666 = phi_7385_;
let _e667 = (((_e614.xy / vec2(_e620)) * _e626) + _e612);
let _e670 = given.uOwn[3i];
let _e671 = (_e670 < 0f);
phi_7376_ = 1f;
phi_7375_ = _e667;
if _e671 {
let _e672 = -(_e670);
let _e676 = mix(vec2<f32>(5f, 4f), vec2<f32>(0.27f, 0.2f), vec2(sqrt(_e672)));
let _e679 = floor(((_e667 / _e676) + vec2<f32>(0.5f, 0.5f)));
let _e681 = (_e667 - (_e679 * _e676));
ed = ((_e676 * 0.5f) - abs(_e681));
let _e690 = ed[0u];
let _e692 = ed[1u];
param_354 = 0.004f;
param_355 = 0.03f;
param_356 = min(_e690, _e692);
let _e694 = urUp_f((&param_354), (&param_355), (&param_356));
param_357 = (_e679 + vec2<f32>(5f, 5f));
let _e696 = hash21_f((&param_357));
let _e703 = urB;
urB = (_e703 * mix(1f, 1.6f, _e672));
phi_7376_ = ((_e694 * mix(1f, (0.55f + (0.45f * _e696)), _e672)) + 0.04f);
phi_7375_ = ((_e681 * mix(1f, 3f, _e672)) + vec2<f32>(0f, (_e670 * -0.06f)));
}
let _e706 = phi_7376_;
let _e708 = phi_7375_;
let _e709 = urB;
let _e710 = urPx;
param_358 = _e708;
param_359 = (_e709 + ((_e710 / _e620) * _e626));
let _e714 = urDay_f((&param_358), (&param_359));
phi_7378_ = _e714;
if _e671 {
phi_7378_ = (_e714 * _e706);
}
let _e717 = phi_7378_;
let _e719 = given.uHits;
let _e720 = (1f - _e719);
bq = (_e708 - vec2<f32>((0.05f - (0.24f * _e720)), (0.1f + (0.04f * _e720))));
param_360 = 0.25f;
let _e727 = rot_f((&param_360));
let _e728 = bq;
bq = (_e728 * _e727);
let _e731 = bq[0u];
let _e732 = abs(_e731);
param_361 = 0.012f;
param_362 = 0f;
param_363 = _e732;
let _e736 = urUp_f((&param_361), (&param_362), (&param_363));
let _e740 = bq[1u];
let _e751 = urB;
param_364 = (((0.0052f * (1f - (24f * _e732))) + (0.003f * _e736)) - abs((_e740 - (_e732 * ((0.9f + (0.2f * cos((_e720 * 12f)))) - (16f * _e732))))));
param_365 = (_e751 * 0.4f);
let _e753 = urIn_f((&param_364), (&param_365));
param_366 = 0.042f;
param_367 = 0.034f;
param_368 = _e732;
let _e754 = urUp_f((&param_366), (&param_367), (&param_368));
let _e758 = given.uKind[4i];
let _e762 = bq;
let _e763 = dot(_e762, _e762);
let _e773 = urLow;
let _e774 = urZen;
let _e777 = urAp;
let _e780 = urN[1u];
param_369 = 0f;
param_370 = 2.7f;
let _e784 = urQ[1u];
param_371 = _e784;
let _e785 = urUp_f((&param_369), (&param_370), (&param_371));
let _e788 = (((mix(_e773, _e774, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.022f) * _e777) * ((0.8f + (0.4f * _e780)) + (0.25f * _e785)));
let _e791 = given.uOwn[7i];
phi_7387_ = _e788;
if (_e791 < 0f) {
let _e795 = urN[1u];
let _e799 = urN[0u];
let _e803 = urShade;
let _e806 = urAlb;
let _e807 = urAlb;
urAlb = mix(_e806, ((vec3(dot(_e807, vec3<f32>(0.33f, 0.33f, 0.33f))) * 0.5f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((_e791 * -0.7f)));
phi_7387_ = (_e788 + (((vec3<f32>(0.36f, 0.355f, 0.34f) * -(_e791)) * ((0.7f + (0.25f * _e795)) - (0.3f * _e799))) * _e803));
}
let _e816 = phi_7387_;
let _e817 = urWet;
if (_e817 < 1f) {
let _e819 = urWet;
let _e820 = urAlb;
urAlb = (_e820 * _e819);
}
let _e822 = urAlb;
let _e824 = urAp;
let _e826 = urShade;
let _e828 = urAo;
let _e831 = urAo;
let _e834 = urDayIn;
let _e837 = urOwn;
let _e838 = urWet;
let _e840 = urWet;
param_372 = ((_e822 * ((((((((_e717 + (((mix(vec3<f32>(1f, 0.9f, 0.7f), _e758, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e719) * 0.9f) * exp((_e763 * -260f)))) * (1f - ((0.9f * (_e753 * _e754)) * _e719))) * _e666) * _e824) * _e826) * mix(1f, _e828, 0.75f)) + (_e816 * _e831)) + _e834)) + (_e837 * select(1f, _e840, (_e838 < 1f))));
let _e844 = screenOf_f((&param_372));
return _e844;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_373: f32;
var phi_7388_: f32;
let _e559 = given.uStand[0u];
param_373 = _e559;
let _e560 = rot_f((&param_373));
let _e561 = (*p_7);
(*p_7) = (_e560 * _e561);
let _e565 = given.uBend[0u];
if (_e565 > 1.5f) {
let _e567 = (6.2831855f / _e565);
let _e568 = (*p_7);
let _e569 = length(_e568);
if (_e569 > 0.00001f) {
let _e572 = (*p_7)[1u];
let _e574 = (*p_7)[0u];
phi_7388_ = atan2(_e572, _e574);
} else {
phi_7388_ = 0f;
}
let _e577 = phi_7388_;
let _e584 = abs(((_e577 - (floor((_e577 / _e567)) * _e567)) - (3.1415927f / _e565)));
(*p_7) = (vec2<f32>(cos(_e584), sin(_e584)) * _e569);
}
let _e591 = given.uBend[1u];
let _e593 = (*p_7);
let _e594 = (*p_7);
let _e599 = (*p_7);
(*p_7) = (_e599 * max(0.2f, (1f + ((0.55f * _e591) * dot(_e593, _e594)))));
let _e603 = given.uBend[2u];
let _e606 = (*p_7)[1u];
let _e609 = given.uTime;
let _e613 = (*p_7)[1u];
let _e621 = (*p_7)[0u];
let _e626 = (*p_7)[0u];
let _e635 = (*p_7);
(*p_7) = (_e635 + (vec2<f32>((sin(((_e606 * 9f) + (_e609 * 0.53f))) + (0.6f * sin(((_e613 * 21f) - (_e609 * 0.71f))))), (sin(((_e621 * 8f) - (_e609 * 0.47f))) + (0.6f * sin(((_e626 * 19f) + (_e609 * 0.67f)))))) * (0.02f * _e603)));
let _e637 = (*p_7);
let _e640 = given.uStand[3u];
let _e644 = given.uStand;
return ((_e637 / vec2(_e640)) + _e644.yz);
}
fn main_1() {
var param_374: vec2<f32>;
var param_375: vec2<f32>;
var param_376: vec3<f32>;
var param_377: vec2<f32>;
var param_378: vec3<f32>;
var param_379: f32;
var param_380: vec3<f32>;
var param_381: vec2<f32>;
var phi_6955_: vec2<f32>;
var phi_6956_: vec3<f32>;
let _e564 = gl_FragCoord_1[0u];
let _e567 = given.uRes[1u];
let _e569 = gl_FragCoord_1[1u];
let _e571 = gl_FragCoord_1;
let _e576 = vec4<f32>(_e564, (_e567 - _e569), _e571.z, _e571.w).xy;
let _e578 = given.uRes;
let _e582 = ((_e576 - (_e578 * 0.5f)) / vec2(_e567));
let _e584 = given.uSize;
let _e587 = (_e582 / vec2((0.5f + _e584)));
let _e589 = given.uWorld;
let _e590 = (_e589 > 0.5f);
phi_6955_ = _e587;
if _e590 {
param_374 = _e587;
let _e591 = worldStand_f((&param_374));
phi_6955_ = _e591;
}
let _e593 = phi_6955_;
param_375 = _e593;
let _e594 = render_f((&param_375));
let _e595 = max(_e594, vec3<f32>(0f, 0f, 0f));
phi_6956_ = _e595;
if _e590 {
param_376 = _e595;
param_377 = _e582;
let _e596 = worldColour_f((&param_376), (&param_377));
phi_6956_ = _e596;
}
let _e598 = phi_6956_;
param_378 = _e598;
let _e600 = given.uHue;
param_379 = _e600;
let _e601 = hueShift_f((&param_378), (&param_379));
param_380 = _e601;
let _e602 = grade_f((&param_380));
let _e604 = given.uTime;
param_381 = (_e576 + vec2((fract(_e604) * 91.7f)));
let _e609 = hash21_f((&param_381));
let _e614 = clamp((_e602 + vec3(((_e609 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e614.x, _e614.y, _e614.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
