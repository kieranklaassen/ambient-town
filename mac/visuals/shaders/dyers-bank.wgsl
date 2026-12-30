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
var<private> dySun: vec3<f32>;
var<private> dyCast: vec2<f32>;
var<private> dySunCol: vec3<f32>;
var<private> dyAmb: vec3<f32>;
var<private> dyH: f32;
var<private> dyHz: f32;
var<private> dySp: f32;
var<private> dyFine: f32;
var<private> dyV: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e449 = (*p);
(*p) = fract((_e449 * vec2<f32>(105.354f, 406.228f)));
let _e452 = (*p);
let _e453 = (*p);
let _e456 = (*p);
(*p) = (_e456 + vec2(dot(_e452, (_e453 + vec2<f32>(47.04f, 47.04f)))));
let _e460 = (*p)[0u];
let _e462 = (*p)[1u];
return fract((_e460 * _e462));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e449 = (*c);
let _e457 = (*c)[2u];
let _e461 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e449.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e461)) * _e457);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e451 = (*c_1);
let _e456 = (*c_1);
let _e462 = (*c_1)[2u];
let _e464 = (*c_1)[1u];
let _e467 = mix(vec4<f32>(_e451.z, _e451.y, -1f, 0.6666667f), vec4<f32>(_e456.y, _e456.z, 0f, -0.33333334f), vec4(step(_e462, _e464)));
q = _e467;
let _e470 = (*c_1)[0u];
let _e475 = (*c_1)[0u];
let _e480 = q[0u];
let _e481 = (*c_1)[0u];
r = mix(vec4<f32>(_e467.x, _e467.y, _e467.w, _e470), vec4<f32>(_e475, _e467.y, _e467.z, _e467.x), vec4(step(_e480, _e481)));
let _e486 = r[0u];
let _e488 = r[3u];
let _e490 = r[1u];
let _e492 = (_e486 - min(_e488, _e490));
let _e494 = r[2u];
let _e495 = r[3u];
let _e496 = r[1u];
let _e503 = r[0u];
let _e506 = r[0u];
return vec3<f32>(abs((_e494 + ((_e495 - _e496) / ((6f * _e492) + 0.000001f)))), (_e492 / (_e503 + 0.000001f)), _e506);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5729_: bool;
let _e453 = given.uCalm;
let _e454 = (_e453 <= 0f);
phi_5729_ = _e454;
if _e454 {
let _e456 = given.uPull;
phi_5729_ = (_e456 <= 0f);
}
let _e459 = phi_5729_;
if _e459 {
let _e460 = (*c_2);
return _e460;
}
let _e461 = (*c_2);
param = _e461;
let _e462 = gradeToHsv_f((&param));
h = _e462;
let _e464 = given.uArcMid;
let _e466 = given.uArcWide;
let _e468 = h[0u];
let _e476 = h[1u];
let _e479 = h[2u];
param_1 = vec3<f32>(fract((_e464 + (_e466 * sin((6.2831855f * (_e468 - 0.32f)))))), (_e476 * 0.9f), _e479);
let _e481 = gradeToRgb_f((&param_1));
let _e482 = (*c_2);
let _e484 = given.uPull;
(*c_2) = mix(_e482, _e481, vec3(_e484));
let _e487 = (*c_2);
let _e489 = (*c_2);
(*c_2) = mix(_e489, vec3(dot(_e487, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e453));
let _e493 = min(_e453, 0.5f);
let _e494 = (*c_2);
return ((_e494 * (1f - (0.2f * _e493))) + vec3((0.024f * _e493)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e450 = (*turn);
let _e451 = (_e450 * 6.2831855f);
let _e452 = cos(_e451);
let _e453 = (*c_3);
let _e455 = (*c_3);
let _e460 = (*c_3);
return (((_e453 * _e452) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e455) * sin(_e451))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e460)) * (1f - _e452)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e449 = (*c_4);
return dot(_e449, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6296_: f32;
var phi_6297_: vec3<f32>;
var phi_6298_: f32;
let _e453 = (*c_5);
let _e457 = given.uTouch[0u];
(*c_5) = (min(_e453, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e457)));
let _e461 = (*c_5);
let _e464 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e461, vec3((1f + (select(1.1f, 0.7f, (_e464 < 0f)) * _e464)))), vec3<f32>(0f, 0f, 0f));
let _e472 = (*c_5);
param_2 = _e472;
let _e473 = worldLight_f((&param_2));
let _e476 = given.uTouch[3u];
phi_6296_ = _e473;
if (_e476 > 0f) {
let _e478 = (*c_5);
(*c_5) = max((_e478 + vec3((_e476 * (1f - (2f * min(_e473, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e486 = (*c_5);
param_3 = _e486;
let _e487 = worldLight_f((&param_3));
phi_6296_ = _e487;
}
let _e489 = phi_6296_;
let _e491 = given.uToned;
if (_e491 > 0f) {
let _e493 = clamp(_e489, 0f, 1f);
if (_e493 < 0.5f) {
let _e497 = given.uTones[0i];
let _e500 = given.uTones[1i];
phi_6297_ = mix(_e497, _e500, vec3(smoothstep(0f, 0.5f, _e493)));
} else {
let _e506 = given.uTones[1i];
let _e509 = given.uTones[2i];
phi_6297_ = mix(_e506, _e509, vec3(smoothstep(0.5f, 1f, _e493)));
}
let _e514 = phi_6297_;
let _e515 = (*c_5);
(*c_5) = mix(_e515, _e514, vec3(_e491));
}
let _e518 = (*c_5);
param_4 = _e518;
let _e519 = worldLight_f((&param_4));
let _e521 = (*c_5);
let _e524 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e519), _e521, vec3((1f + (select(1.2f, 1f, (_e524 < 0f)) * _e524)))), vec3<f32>(0f, 0f, 0f));
let _e534 = given.uMist[3u];
if (_e534 > 0f) {
let _e537 = (*p_1)[1u];
let _e539 = clamp((0.5f + _e537), 0f, 1f);
let _e541 = given.uMistFrom;
if (_e541 < 0f) {
phi_6298_ = mix(1f, (1f - _e539), -(_e541));
} else {
phi_6298_ = mix(1f, _e539, _e541);
}
let _e548 = phi_6298_;
let _e549 = (*c_5);
let _e551 = given.uMist;
(*c_5) = mix(_e549, _e551.xyz, vec3(clamp((_e534 * mix(1f, (1.4f * _e548), abs(_e541))), 0f, 1f)));
}
let _e560 = (*c_5);
let _e562 = given.uEdge;
let _e563 = (*p_1);
return (_e560 * (1f - (_e562 * smoothstep(0.3f, 1.05f, length((_e563 * vec2<f32>(0.8f, 1.1f)))))));
}
fn dyShown_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e449 = (*c_6);
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e449, vec3<f32>(0f, 0f, 0f)) * -1.5f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn dyOff_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e451 = (*b);
let _e452 = (*a);
let _e453 = (*x);
return (1f - smoothstep(_e451, _e452, _e453));
}
fn dySeg_f(q_1: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e451 = (*b_1);
let _e452 = (*a_1);
let _e453 = (_e451 - _e452);
let _e454 = (*q_1);
let _e455 = (*a_1);
let _e457 = (*q_1);
let _e458 = (*a_1);
return length(((_e454 - _e455) - (_e453 * clamp((dot((_e457 - _e458), _e453) / max(dot(_e453, _e453), 0.00001f)), 0f, 1f))));
}
fn dyPerson_f(q_2: ptr<function, vec2<f32>>, stride: ptr<function, f32>, wrap: ptr<function, vec3<f32>>, bundle: ptr<function, vec3<f32>>, load: ptr<function, f32>) -> vec4<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var r_1: vec4<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var phi_870_: bool;
let _e475 = (*stride);
let _e476 = (0.12f * _e475);
let _e479 = (*q_2);
param_5 = _e479;
param_6 = vec2<f32>(-0.05f, 0.7f);
param_7 = vec2<f32>((-0.09f - _e476), 0.07f);
let _e480 = dySeg_f((&param_5), (&param_6), (&param_7));
let _e483 = (*q_2);
param_8 = _e483;
param_9 = vec2<f32>(0.05f, 0.7f);
param_10 = vec2<f32>((0.09f + _e476), 0.07f);
let _e484 = dySeg_f((&param_8), (&param_9), (&param_10));
r_1 = vec4<f32>(0.1f, 0.055f, 0.035f, (min(_e480, _e484) - 0.065f));
let _e488 = (*q_2);
param_11 = _e488;
param_12 = vec2<f32>(0f, 0.45f);
param_13 = vec2<f32>(0f, 0.95f);
let _e489 = dySeg_f((&param_11), (&param_12), (&param_13));
let _e492 = (*q_2)[1u];
let _e494 = ((_e489 - 0.24f) + (0.1f * _e492));
let _e496 = r_1[3u];
if (_e494 < _e496) {
let _e498 = (*wrap);
r_1 = vec4<f32>(_e498.x, _e498.y, _e498.z, _e494);
}
let _e503 = (*q_2);
param_14 = _e503;
param_15 = vec2<f32>(0f, 0.98f);
param_16 = vec2<f32>(0f, 1.27f);
let _e504 = dySeg_f((&param_14), (&param_15), (&param_16));
let _e505 = (_e504 - 0.155f);
let _e506 = r_1[3u];
if (_e505 < _e506) {
let _e508 = (*wrap);
let _e509 = mix(vec3<f32>(0.1f, 0.055f, 0.035f), _e508, vec3<f32>(0.75f, 0.75f, 0.75f));
r_1 = vec4<f32>(_e509.x, _e509.y, _e509.z, _e505);
}
let _e515 = (*q_2)[0u];
let _e517 = (*q_2)[1u];
let _e518 = vec2<f32>(abs(_e515), _e517);
let _e519 = (*load);
let _e521 = mix(vec2<f32>(0.27f, 0.98f), vec2<f32>(0.34f, 1.5f), vec2(_e519));
let _e522 = (*load);
param_17 = _e518;
param_18 = vec2<f32>(0.17f, 1.3f);
param_19 = _e521;
let _e525 = dySeg_f((&param_17), (&param_18), (&param_19));
param_20 = _e518;
param_21 = _e521;
param_22 = mix(vec2<f32>(0.2f, 0.75f), vec2<f32>(0.2f, 1.75f), vec2(_e522));
let _e526 = dySeg_f((&param_20), (&param_21), (&param_22));
let _e528 = (min(_e525, _e526) - 0.05f);
let _e529 = r_1[3u];
if (_e528 < _e529) {
r_1 = vec4<f32>(0.1f, 0.055f, 0.035f, _e528);
}
let _e532 = (*q_2);
let _e536 = (length(((_e532 - vec2<f32>(0f, 1.57f)) * vec2<f32>(1.1f, 0.9f))) - 0.115f);
let _e537 = r_1[3u];
if (_e536 < _e537) {
r_1 = vec4<f32>(0.07f, 0.0385f, 0.0245f, _e536);
}
let _e540 = (*q_2);
param_23 = _e540;
param_24 = vec2<f32>(-0.4f, 1.84f);
param_25 = vec2<f32>(0.4f, 1.88f);
let _e541 = dySeg_f((&param_23), (&param_24), (&param_25));
let _e542 = (*load);
let _e544 = (_e541 - (0.17f * _e542));
let _e545 = (*load);
let _e546 = (_e545 > 0.01f);
phi_870_ = _e546;
if _e546 {
let _e547 = r_1[3u];
phi_870_ = (_e544 < _e547);
}
let _e550 = phi_870_;
if _e550 {
let _e551 = (*bundle);
let _e552 = (*q_2)[0u];
let _e554 = (*q_2)[1u];
let _e560 = (_e551 * (0.75f + (0.35f * sin(((_e552 * 22f) + (4f * _e554))))));
r_1 = vec4<f32>(_e560.x, _e560.y, _e560.z, _e544);
}
let _e565 = (*q_2)[0u];
let _e569 = r_1;
let _e571 = (_e569.xyz * (0.55f + (0.75f * smoothstep(-0.16f, 0.16f, _e565))));
r_1[0u] = _e571.x;
r_1[1u] = _e571.y;
r_1[2u] = _e571.z;
let _e578 = r_1;
return _e578;
}
fn dyStand_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, h_1: ptr<function, f32>, stride_1: ptr<function, f32>, wrap_1: ptr<function, vec3<f32>>, bundle_1: ptr<function, vec3<f32>>, load_1: ptr<function, f32>, sun: ptr<function, f32>) {
var d: vec2<f32>;
var q_3: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var m: vec4<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var phi_973_: bool;
var phi_1028_: bool;
let _e477 = (*foot)[1u];
let _e478 = (1.3f / _e477);
let _e481 = given.uRes[1u];
let _e482 = (_e481 * _e478);
let _e483 = (1f / _e482);
let _e485 = (*p_2)[0u];
let _e488 = dyH;
let _e489 = (*h_1);
let _e493 = dyHz;
let _e495 = (*p_2)[1u];
let _e500 = (*foot);
d = ((((vec2<f32>((_e485 * 0.7692308f), 1f) * (_e488 - _e489)) * 1.3f) / vec2(max((_e493 - _e495), 0.01f))) - _e500);
let _e503 = d[0u];
let _e505 = dyCast[0u];
let _e507 = d[1u];
let _e510 = dyCast[1u];
let _e513 = d[1u];
let _e515 = dyCast[1u];
q_3 = vec2<f32>((_e503 - ((_e505 * _e507) / _e510)), (-(_e513) / _e515));
let _e519 = q_3[0u];
let _e521 = (abs(_e519) < 0.8f);
phi_973_ = _e521;
if _e521 {
let _e523 = q_3[1u];
phi_973_ = (abs((_e523 - 1f)) < 1.2f);
}
let _e528 = phi_973_;
if _e528 {
let _e529 = (*sun);
let _e533 = q_3;
param_26 = _e533;
let _e534 = (*stride_1);
param_27 = _e534;
let _e535 = (*wrap_1);
param_28 = _e535;
let _e536 = (*bundle_1);
param_29 = _e536;
let _e537 = (*load_1);
param_30 = _e537;
let _e538 = dyPerson_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
param_31 = (0.03f + _e483);
param_32 = (-0.03f - _e483);
param_33 = _e538.w;
let _e540 = dyOff_f((&param_31), (&param_32), (&param_33));
let _e543 = (*col);
(*col) = (_e543 * (1f - ((0.8f * _e529) * _e540)));
}
let _e545 = (*p_2);
let _e546 = dyHz;
let _e552 = (*foot)[0u];
let _e553 = (*h_1);
let _e554 = dyH;
q_3 = (((_e545 - vec2<f32>(0f, _e546)) / vec2(_e478)) - vec2<f32>(_e552, (_e553 - _e554)));
let _e558 = q_3[0u];
let _e560 = (abs(_e558) < 0.8f);
phi_1028_ = _e560;
if _e560 {
let _e562 = q_3[1u];
phi_1028_ = (abs((_e562 - 1f)) < 1.2f);
}
let _e567 = phi_1028_;
if _e567 {
let _e568 = q_3;
param_34 = _e568;
let _e569 = (*stride_1);
param_35 = _e569;
let _e570 = (*wrap_1);
param_36 = _e570;
let _e571 = (*bundle_1);
param_37 = _e571;
let _e572 = (*load_1);
param_38 = _e572;
let _e573 = dyPerson_f((&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
m = _e573;
let _e574 = (*col);
let _e576 = dySunCol;
let _e578 = (*sun);
let _e580 = dyAmb;
param_39 = _e483;
param_40 = (-1f / _e482);
let _e585 = m[3u];
param_41 = _e585;
let _e586 = dyOff_f((&param_39), (&param_40), (&param_41));
(*col) = mix(_e574, (_e573.xyz * (((_e576 * 0.55f) * _e578) + _e580)), vec3(_e586));
}
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_312_: bool;
var phi_319_: bool;
var phi_326_: bool;
let _e450 = (*uv)[0u];
let _e451 = (_e450 < 0f);
phi_312_ = _e451;
if !(_e451) {
let _e453 = (*uv)[0u];
phi_312_ = (_e453 > 1f);
}
let _e456 = phi_312_;
phi_319_ = _e456;
if !(_e456) {
let _e459 = (*uv)[1u];
phi_319_ = (_e459 < 0f);
}
let _e462 = phi_319_;
phi_326_ = _e462;
if !(_e462) {
let _e465 = (*uv)[1u];
phi_326_ = (_e465 > 1f);
}
let _e468 = phi_326_;
if _e468 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e469 = (*uv);
let _e470 = textureSample(uMapT, uMapS, _e469);
return _e470;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e449 = (*a_2);
let _e450 = cos(_e449);
let _e451 = (*a_2);
let _e452 = sin(_e451);
return mat2x2<f32>(vec2<f32>(_e450, -(_e452)), vec2<f32>(_e452, _e450));
}
fn dyVat_f(id: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, R: ptr<function, f32>, h_2: ptr<function, f32>) {
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var phi_6055_: f32;
var phi_6056_: f32;
var phi_6057_: f32;
let _e458 = (*id);
param_42 = (_e458 + vec2<f32>(17f, 17f));
let _e460 = hash21_f((&param_42));
let _e461 = (*id);
param_43 = (_e461 + vec2<f32>(41f, 41f));
let _e463 = hash21_f((&param_43));
let _e465 = (*id)[0u];
let _e467 = (*id)[1u];
let _e469 = ((_e465 - _e467) + 60f);
let _e474 = ((_e469 - (floor((_e469 / 3f)) * 3f)) < 0.5f);
let _e475 = dyV;
let _e476 = (*id)[0u];
let _e477 = (*id)[1u];
let _e480 = (*id)[1u];
let _e484 = dyV;
(*c_7) = ((vec2<f32>((_e476 + (0.5f * _e477)), (0.866f * _e480)) * _e475) + (vec2<f32>(1.5f, 4.33f) * (2.7f - _e484)));
if !(_e474) {
let _e489 = dyV;
let _e493 = given.uOwn[7i];
let _e500 = (*c_7);
(*c_7) = (_e500 + ((vec2<f32>(_e460, _e463) - vec2<f32>(0.5f, 0.5f)) * ((_e489 * 0.1f) * (1f - max(_e493, 0f)))));
}
let _e502 = dyV;
if _e474 {
phi_6055_ = (0.59f + (0.05f * _e460));
} else {
phi_6055_ = (0.33f + (0.09f * _e463));
}
let _e508 = phi_6055_;
(*R) = (_e502 * _e508);
if _e474 {
phi_6056_ = (0.25f + (0.35f * _e463));
} else {
phi_6056_ = ((0.12f + ((0.6f * _e460) * _e460)) + (0.1f * _e463));
}
let _e518 = phi_6056_;
(*h_2) = _e518;
let _e521 = given.uOwn[7i];
if (_e521 != 0f) {
let _e523 = (*R);
let _e524 = dyV;
let _e526 = max(-(_e521), 0f);
let _e530 = max(_e521, 0f);
(*R) = mix(_e523, (_e524 * (0.43f + (0.03f * _e526))), max(_e530, (0.6f * _e526)));
let _e534 = (*h_2);
if _e474 {
phi_6057_ = (0.12f * _e530);
} else {
phi_6057_ = 0f;
}
let _e540 = phi_6057_;
(*h_2) = mix(_e534, (((0.5f * _e530) + (0.05f * _e526)) + _e540), max(_e530, _e526));
}
let _e544 = (*c_7);
param_44 = (0.3f * (1f - max(_e521, 0f)));
let _e548 = rot_f((&param_44));
(*c_7) = ((_e544 * _e548) + vec2<f32>(0.3f, 0.9f));
let _e552 = (*c_7)[1u];
let _e553 = (*R);
param_45 = 22f;
param_46 = 21.3f;
param_47 = (_e552 + _e553);
let _e555 = dyOff_f((&param_45), (&param_46), (&param_47));
let _e556 = (*R);
(*R) = (_e556 * _e555);
return;
}
fn dyNear_f(q_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_48: f32;
let _e452 = given.uOwn[7i];
param_48 = (0.3f * (1f - max(_e452, 0f)));
let _e456 = rot_f((&param_48));
let _e457 = (*q_4);
let _e460 = dyV;
let _e464 = dyV;
(*q_4) = (((_e456 * (_e457 - vec2<f32>(0.3f, 0.9f))) - (vec2<f32>(1.5f, 4.33f) * (2.7f - _e460))) / vec2(_e464));
let _e468 = (*q_4)[0u];
let _e470 = (*q_4)[1u];
let _e473 = (*q_4)[1u];
return floor((vec2<f32>((_e468 - (0.577f * _e470)), (1.155f * _e473)) + vec2<f32>(0.5f, 0.5f)));
}
fn dyBar_f(q_5: ptr<function, vec2<f32>>, y: ptr<function, f32>) -> f32 {
var param_49: f32;
var param_50: f32;
var param_51: f32;
let _e453 = (*q_5);
let _e454 = dyCast;
let _e455 = (*y);
let _e457 = (_e453 - (_e454 * _e455));
let _e459 = dot((_e457 - vec2<f32>(0.5f, 14.5f)), vec2<f32>(0.45f, 0.893f));
let _e468 = given.uOwn[0i];
let _e475 = ((2.2f + (14f * clamp(-(_e468), 0f, 1f))) - (0.7f * clamp(_e468, 0f, 1f)));
param_49 = 0.18f;
param_50 = -0.18f;
param_51 = (_e459 - _e475);
let _e480 = dyOff_f((&param_49), (&param_50), (&param_51));
return (smoothstep(-0.18f, 0.18f, ((_e459 + _e475) + (0.7f * smoothstep(0f, 0.1f, sin(((dot(_e457, vec2<f32>(0.893f, -0.45f)) * 0.5f) + 0.6f)))))) * _e480);
}
fn dyLv_f(k: ptr<function, i32>) -> f32 {
var phi_5902_: f32;
var phi_5903_: f32;
var phi_5904_: f32;
var phi_5905_: f32;
let _e449 = (*k);
if (_e449 == 0i) {
let _e452 = given.uDrone;
phi_5905_ = _e452;
} else {
let _e453 = (*k);
if (_e453 == 1i) {
let _e456 = given.uPad;
phi_5904_ = _e456;
} else {
let _e457 = (*k);
if (_e457 == 2i) {
let _e460 = given.uTexture;
phi_5903_ = _e460;
} else {
let _e461 = (*k);
if (_e461 == 3i) {
let _e464 = given.uPhrase;
phi_5902_ = _e464;
} else {
let _e466 = given.uHits;
phi_5902_ = (0.6f * _e466);
}
let _e469 = phi_5902_;
phi_5903_ = _e469;
}
let _e471 = phi_5903_;
phi_5904_ = _e471;
}
let _e473 = phi_5904_;
phi_5905_ = _e473;
}
let _e475 = phi_5905_;
return _e475;
}
fn dyDye_f(k_1: ptr<function, i32>) -> vec3<f32> {
var phi_5906_: vec3<f32>;
var phi_5907_: vec3<f32>;
var phi_5908_: vec3<f32>;
let _e449 = (*k_1);
if (_e449 == 0i) {
phi_5908_ = vec3<f32>(0.012f, 0.05f, 0.2f);
} else {
let _e451 = (*k_1);
if (_e451 == 1i) {
phi_5907_ = vec3<f32>(0.16f, 0.03f, 0.13f);
} else {
let _e453 = (*k_1);
if (_e453 == 2i) {
phi_5906_ = vec3<f32>(0.72f, 0.36f, 0.035f);
} else {
let _e455 = (*k_1);
phi_5906_ = select(vec3<f32>(0.46f, 0.04f, 0.022f), vec3<f32>(0.06f, 0.2f, 0.085f), vec3((_e455 == 3i)));
}
let _e460 = phi_5906_;
phi_5907_ = _e460;
}
let _e462 = phi_5907_;
phi_5908_ = _e462;
}
let _e464 = phi_5908_;
let _e465 = (*k_1);
let _e468 = given.uKind[_e465];
let _e472 = (*k_1);
let _e473 = f32(_e472);
let _e478 = vec3(fract(((_e473 * 0.425f) + 0.1f)));
let _e482 = given.uOwn[4i];
return mix(mix(mix(_e464, (pow(_e468, vec3<f32>(2.4f, 2.4f, 2.4f)) * 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f)), mix(vec3<f32>(0.006f, 0.02f, 0.11f), vec3<f32>(0.1f, 0.32f, 0.55f), _e478), vec3((0.9f * clamp(-(_e482), 0f, 1f)))), mix(vec3<f32>(0.5f, 0.02f, 0.012f), vec3<f32>(0.85f, 0.33f, 0.02f), _e478), vec3((0.9f * clamp(_e482, 0f, 1f))));
}
fn dyBump_f(x_1: ptr<function, f32>) -> f32 {
let _e449 = (*x_1);
let _e451 = (*x_1);
return ((4f * _e449) * (1f - _e451));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e449 = (*n);
return fract((sin((_e449 * 127.1f)) * 43758.547f));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
let _e454 = (*p_3);
let _e455 = floor(_e454);
let _e456 = (*p_3);
let _e457 = fract(_e456);
f = ((_e457 * _e457) * (vec2<f32>(3f, 3f) - (_e457 * 2f)));
param_52 = _e455;
let _e462 = hash21_f((&param_52));
param_53 = (_e455 + vec2<f32>(1f, 0f));
let _e464 = hash21_f((&param_53));
let _e466 = f[0u];
param_54 = (_e455 + vec2<f32>(0f, 1f));
let _e469 = hash21_f((&param_54));
param_55 = (_e455 + vec2<f32>(1f, 1f));
let _e471 = hash21_f((&param_55));
let _e472 = f[0u];
let _e475 = f[1u];
return mix(mix(_e462, _e464, _e466), mix(_e469, _e471, _e472), _e475);
}
fn dyHour_f(sun_1: ptr<function, vec3<f32>>) {
let _e451 = given.uOwn[0i];
let _e453 = clamp(-(_e451), 0f, 1f);
let _e454 = clamp(_e451, 0f, 1f);
let _e459 = (*sun_1)[1u];
(*sun_1)[1u] = (_e459 * (mix(1f, 0.6f, _e454) * mix(1f, 1.5f, _e453)));
let _e461 = (*sun_1);
dySun = normalize(_e461);
let _e463 = dySun;
let _e466 = dySun[1u];
dyCast = (_e463.xz / vec2(_e466));
let _e469 = vec3(_e454);
let _e474 = given.uTone;
let _e478 = given.uLevel;
dySunCol = ((mix(vec3<f32>(2.75f, 2.2f, 1.5f), vec3<f32>(2.6f, 1.12f, 0.42f), _e469) * mix(1f, 0.22f, _e453)) * ((0.93f + (0.07f * _e474)) + (0.06f * _e478)));
dyAmb = mix(mix(vec3<f32>(0.17f, 0.25f, 0.39f), vec3<f32>(0.085f, 0.125f, 0.29f), _e469), vec3<f32>(0.45f, 0.51f, 0.59f), vec3(_e453));
let _e485 = dySunCol;
let _e491 = given.uOwn[6i];
let _e494 = vec3(max(-(_e491), 0f));
dySunCol = mix(_e485, (vec3<f32>(0.1f, 0.15f, 0.26f) * (1f - (0.5f * _e453))), _e494);
let _e496 = dyAmb;
dyAmb = mix(_e496, vec3<f32>(0.018f, 0.028f, 0.062f), _e494);
return;
}
fn dyYard_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_56: vec3<f32>;
var q_6: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: i32;
var param_72: i32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var id_1: vec2<f32>;
var c_8: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var m_1: vec4<f32>;
var param_103: vec2<f32>;
var param_104: i32;
var param_105: i32;
var ql: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var n_1: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: vec2<f32>;
var id1_: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var foot_1: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: i32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var param_161: vec3<f32>;
var phi_6058_: f32;
var phi_6241_: vec3<f32>;
var phi_6240_: i32;
var phi_6250_: f32;
var local: vec3<f32>;
var phi_6076_: f32;
var phi_6082_: f32;
var phi_6069_: f32;
var phi_6065_: f32;
var phi_6060_: f32;
var phi_6059_: i32;
var phi_6233_: f32;
var phi_6228_: i32;
var phi_6259_: f32;
var phi_6256_: f32;
var phi_6253_: f32;
var phi_6235_: f32;
var phi_6260_: f32;
var phi_6257_: f32;
var phi_6254_: f32;
var local_1: f32;
var phi_6061_: vec3<f32>;
var local_2: f32;
var phi_6152_: vec3<f32>;
var local_3: f32;
var phi_6087_: vec3<f32>;
var phi_6086_: vec3<f32>;
var phi_6085_: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_6101_: f32;
var phi_6103_: f32;
var phi_6108_: vec3<f32>;
var phi_6098_: vec3<f32>;
var phi_6158_: vec3<f32>;
var phi_4854_: bool;
var phi_6091_: f32;
var phi_6092_: f32;
var phi_6192_: vec3<f32>;
var phi_6181_: vec3<f32>;
var phi_6170_: f32;
var phi_6157_: vec3<f32>;
var phi_6148_: f32;
var phi_6123_: vec2<f32>;
var phi_6120_: f32;
var phi_6191_: vec3<f32>;
var phi_6177_: vec3<f32>;
var phi_6168_: f32;
var phi_6154_: vec3<f32>;
var phi_6145_: f32;
var phi_6121_: vec2<f32>;
var phi_6117_: f32;
var local_11: f32;
var phi_6129_: f32;
var phi_6127_: f32;
var phi_6125_: vec2<f32>;
var phi_6186_: vec3<f32>;
var phi_6173_: vec3<f32>;
var phi_6166_: f32;
var phi_6151_: vec3<f32>;
var phi_6143_: f32;
var phi_6128_: f32;
var phi_6126_: f32;
var phi_6124_: vec2<f32>;
var phi_6164_: f32;
var phi_6149_: i32;
var phi_6225_: f32;
var phi_6214_: i32;
var phi_5098_: bool;
var phi_6286_: f32;
var phi_6163_: f32;
var phi_6213_: vec3<f32>;
var local_12: f32;
var phi_6246_: vec3<f32>;
var phi_6245_: vec3<f32>;
var phi_6244_: vec3<f32>;
var phi_6243_: i32;
var phi_6247_: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
let _e565 = given.uOwn[3i];
let _e567 = clamp(-(_e565), 0f, 1f);
let _e568 = clamp(_e565, 0f, 1f);
let _e571 = given.uRes[1u];
let _e572 = (1f / _e571);
let _e575 = given.uOwn[5i];
let _e576 = clamp(_e575, 0f, 1f);
param_56 = vec3<f32>(0.74f, 0.8f, -0.3f);
dyHour_f((&param_56));
let _e579 = given.uOwn[0i];
let _e584 = dyAmb;
dyAmb = (_e584 * mix(vec3<f32>(0.72f, 0.84f, 1.08f), vec3<f32>(1f, 1f, 1f), vec3(clamp(-(_e579), 0f, 1f))));
dyHz = ((0.9f + (1.2f * _e567)) - (0.3f * _e568));
dyH = (10f * mix(mix(1f, 2.4f, _e567), 0.74f, _e568));
let _e595 = given.uOwn[2i];
dyV = (2.7f * exp2((-0.6f * _e595)));
let _e599 = dyHz;
let _e601 = (*p_4)[1u];
let _e602 = (_e599 - _e601);
if (_e602 > 0.01f) {
let _e604 = dyH;
phi_6058_ = ((_e604 * 1.3f) / _e602);
} else {
phi_6058_ = 10000f;
}
let _e608 = phi_6058_;
let _e611 = given.uOwn[1i];
let _e619 = mix(mix(vec3<f32>(0.64f, 0.55f, 0.42f), vec3<f32>(0.36f, 0.17f, 0.085f), vec3(clamp(-(_e611), 0f, 1f))), vec3<f32>(0.2f, 0.4f, 0.66f), vec3((0.85f * clamp(_e611, 0f, 1f))));
let _e620 = dyAmb;
if (_e608 > 23f) {
let _e624 = (17.692308f / _e571);
let _e626 = (*p_4)[0u];
let _e629 = dyH;
let _e633 = vec2<f32>((_e626 * 17.692308f), (_e629 - (_e602 * 17.692308f)));
q_6 = _e633;
param_57 = (_e633 * 1.3f);
let _e635 = noise_f((&param_57));
param_58 = (_e633 * vec2<f32>(5f, 2f));
let _e639 = noise_f((&param_58));
let _e643 = (-17.692308f / _e571);
let _e645 = q_6[0u];
let _e649 = q_6[1u];
param_59 = vec2<f32>(abs((_e645 - 3.9f)), _e649);
param_60 = vec2<f32>(5.5f, 0f);
param_61 = vec2<f32>(5.5f, 1.5f);
let _e651 = dySeg_f((&param_59), (&param_60), (&param_61));
param_62 = _e624;
param_63 = _e643;
param_64 = (_e651 - 0.6f);
let _e653 = dyOff_f((&param_62), (&param_63), (&param_64));
phi_6241_ = ((_e619 * ((0.7f + (0.3f * _e635)) + (0.12f * _e639))) * mix(1f, 0.07f, _e653));
phi_6240_ = 0i;
loop {
let _e657 = phi_6241_;
let _e659 = phi_6240_;
local = _e657;
if (_e659 < 6i) {
let _e661 = f32(_e659);
param_65 = (_e661 + 2f);
let _e663 = hash11_f((&param_65));
let _e672 = (0.55f + (0.3f * _e663));
param_66 = (_e661 + 6f);
let _e674 = hash11_f((&param_66));
if (_e659 == 4i) {
let _e679 = given.uCue;
param_67 = _e679;
let _e680 = dyBump_f((&param_67));
phi_6250_ = (0.9f * _e680);
} else {
phi_6250_ = 0f;
}
let _e683 = phi_6250_;
let _e684 = ((0.7f + (1.1f * _e674)) - _e683);
let _e685 = q_6[0u];
let _e688 = given.uTime;
let _e690 = (_e661 * 2f);
let _e694 = q_6[1u];
let _e698 = (((_e685 - (((-10.2f + (3.4f * _e661)) + (1.2f * _e663)) + select(0f, 2.4f, (_e659 == 2i)))) - ((0.03f * sin(((_e688 * 0.6f) + _e690))) * (4.4f - _e694))) / _e672);
let _e702 = q_6[1u];
param_68 = _e624;
param_69 = _e643;
param_70 = max(((abs(_e698) - 1f) * _e672), (_e684 - _e702));
let _e705 = dyOff_f((&param_68), (&param_69), (&param_70));
let _e710 = i32((_e690 - (floor((_e690 / 5f)) * 5f)));
param_71 = _e710;
let _e711 = dyDye_f((&param_71));
let _e712 = q_6[1u];
param_72 = _e710;
let _e717 = dyLv_f((&param_72));
param_73 = 0.9f;
param_74 = -0.1f;
param_75 = ((((_e712 - _e684) * 0.22727272f) + (0.2f * _e663)) - (0.25f * _e717));
let _e720 = dyOff_f((&param_73), (&param_74), (&param_75));
local_14 = mix(_e657, (mix(vec3<f32>(0.7f, 0.66f, 0.56f), _e711, vec3(_e720)) * (0.8f + (0.25f * sin(((_e698 * 5f) + (_e661 * 3f)))))), vec3(_e705));
continue;
} else {
break;
}
continuing {
let _e1654 = local_14;
phi_6241_ = _e1654;
phi_6240_ = (_e659 + 1i);
}
}
let _e733 = q_6[0u];
let _e735 = q_6[1u];
let _e739 = q_6[1u];
let _e746 = (abs(((_e733 - 5.6f) - (0.16f * _e735))) - 0.3f);
let _e751 = q_6[1u];
param_76 = _e624;
param_77 = _e643;
param_78 = max(min((abs(_e746) - 0.045f), max(((abs((fract((_e739 * 2.4f)) - 0.5f)) * 0.41666666f) - 0.035f), _e746)), (_e751 - 3.9f));
let _e754 = dyOff_f((&param_76), (&param_77), (&param_78));
let _e757 = local;
let _e759 = dySunCol;
let _e761 = q_6[0u];
param_79 = vec2<f32>(_e761, 23f);
let _e763 = q_6[1u];
param_80 = _e763;
let _e764 = dyBar_f((&param_79), (&param_80));
let _e766 = dyAmb;
let _e767 = q_6[1u];
let _e774 = q_6[1u];
param_81 = _e624;
param_82 = _e643;
param_83 = (_e774 - 4.4f);
let _e776 = dyOff_f((&param_81), (&param_82), (&param_83));
phi_6245_ = mix((_e620 * 2f), (mix(_e757, vec3<f32>(0.16f, 0.1f, 0.055f), vec3(_e754)) * (((_e759 * 0.45f) * _e764) + (_e766 * (0.35f + (0.65f * smoothstep(0f, 1.6f, _e767)))))), vec3(_e776));
} else {
let _e780 = (*p_4)[0u];
let _e783 = vec2<f32>(((_e780 * _e608) * 0.7692308f), _e608);
let _e784 = dyH;
let _e787 = (_e783 * (1f - (0.3f / _e784)));
param_84 = _e787;
let _e788 = dyNear_f((&param_84));
id_1 = vec2<f32>(-99f, -99f);
c_8 = vec2<f32>(0f, 0f);
let _e789 = (_e572 * _e608);
let _e790 = (_e789 * 0.7692308f);
param_85 = (_e787 * 1.1f);
let _e792 = noise_f((&param_85));
let _e795 = (_e787 * 5f);
param_86 = _e795;
let _e796 = noise_f((&param_86));
let _e799 = ((0.12f * (_e792 - 0.5f)) + (0.035f * (_e796 - 0.5f)));
let _e802 = given.uOwn[7i];
phi_6076_ = _e799;
if (_e802 != 0f) {
let _e808 = dyV;
let _e813 = dyV;
param_87 = ((_e787 * 2f) / vec2(_e813));
let _e816 = noise_f((&param_87));
let _e819 = dyV;
param_88 = (_e795 / vec2(_e819));
let _e822 = noise_f((&param_88));
phi_6076_ = ((_e799 * (1f - (0.8f * max(_e802, 0f)))) + ((_e808 * max(-(_e802), 0f)) * ((0.3f * (_e816 - 0.5f)) + (0.14f * (_e822 - 0.5f)))));
}
let _e829 = phi_6076_;
phi_6082_ = 0f;
phi_6069_ = 0f;
phi_6065_ = 0f;
phi_6060_ = 9f;
phi_6059_ = 1i;
loop {
let _e831 = phi_6082_;
let _e833 = phi_6069_;
let _e835 = phi_6065_;
let _e837 = phi_6060_;
let _e839 = phi_6059_;
local_1 = _e837;
local_2 = _e837;
local_3 = _e835;
local_4 = _e833;
local_5 = _e833;
local_6 = _e831;
local_7 = _e833;
local_8 = _e831;
local_9 = _e831;
local_10 = _e831;
local_23 = _e831;
local_11 = _e831;
local_24 = _e831;
local_12 = _e835;
if (_e839 >= -1i) {
phi_6233_ = _e837;
phi_6228_ = 1i;
phi_6259_ = _e831;
phi_6256_ = _e833;
phi_6253_ = _e835;
loop {
let _e842 = phi_6233_;
let _e844 = phi_6228_;
let _e846 = phi_6259_;
let _e848 = phi_6256_;
let _e850 = phi_6253_;
local_15 = _e846;
local_16 = _e848;
local_17 = _e850;
local_18 = _e842;
if (_e844 >= -1i) {
let _e855 = (_e788 + vec2<f32>(f32(_e844), f32(_e839)));
param_89 = _e855;
dyVat_f((&param_89), (&param_90), (&param_91), (&param_92));
let _e856 = param_90;
let _e857 = param_91;
let _e858 = param_92;
local_19 = min(_e842, (length((_e783 - _e856)) - _e857));
if (_e857 < 0.1f) {
phi_6235_ = 0f;
} else {
let _e865 = dyH;
param_93 = _e856;
param_94 = (_e783 * (1f - (_e858 / _e865)));
param_95 = _e783;
let _e869 = dySeg_f((&param_93), (&param_94), (&param_95));
param_96 = _e790;
param_97 = (_e789 * -0.7692308f);
param_98 = ((_e869 - _e857) - _e829);
let _e872 = dyOff_f((&param_96), (&param_97), (&param_98));
phi_6235_ = _e872;
}
let _e874 = phi_6235_;
phi_6260_ = _e846;
phi_6257_ = _e848;
phi_6254_ = _e850;
if (_e874 > 0f) {
id_1 = _e855;
c_8 = _e856;
phi_6260_ = _e858;
phi_6257_ = _e857;
phi_6254_ = _e874;
}
let _e877 = phi_6260_;
let _e879 = phi_6257_;
let _e881 = phi_6254_;
local_20 = _e877;
local_21 = _e879;
local_22 = _e881;
continue;
} else {
break;
}
continuing {
let _e1674 = local_19;
phi_6233_ = _e1674;
phi_6228_ = (_e844 - 1i);
let _e1678 = local_20;
phi_6259_ = _e1678;
let _e1681 = local_21;
phi_6256_ = _e1681;
let _e1684 = local_22;
phi_6253_ = _e1684;
}
}
continue;
} else {
break;
}
continuing {
let _e1661 = local_15;
phi_6082_ = _e1661;
let _e1664 = local_16;
phi_6069_ = _e1664;
let _e1667 = local_17;
phi_6065_ = _e1667;
let _e1670 = local_18;
phi_6060_ = _e1670;
phi_6059_ = (_e839 - 1i);
}
}
param_99 = (_e783 * 1.2f);
let _e885 = noise_f((&param_99));
param_100 = (_e783 * 4f);
let _e887 = noise_f((&param_100));
let _e889 = (_e885 + (0.5f * _e887));
let _e895 = local_1;
let _e902 = (((_e619 * (0.3f + ((0.45f * _e889) * _e889))) * (0.35f + (0.65f * smoothstep(-0.05f, 0.55f, _e895)))) * (1f - (0.6f * _e576)));
let _e903 = dyAmb;
let _e910 = given.uOwn[6i];
let _e911 = (_e910 > 0f);
phi_6061_ = _e902;
if _e911 {
let _e912 = max(_e910, 0f);
phi_6061_ = mix(_e902, vec3<f32>(0.8f, 0.84f, 0.9f), vec3((_e912 * smoothstep(0.05f, 0.35f, ((_e889 + (0.5f * _e912)) - 0.35f)))));
}
let _e921 = phi_6061_;
let _e922 = (_e802 < 0f);
phi_6152_ = _e921;
if _e922 {
let _e927 = local_2;
phi_6152_ = mix(_e921, ((_e619 * (0.55f + (0.35f * _e889))) * (0.9f + (0.1f * sin(((_e927 * 22f) + (4f * _e889)))))), vec3(max(-(_e802), 0f)));
}
let _e940 = phi_6152_;
let _e942 = dySun[1u];
let _e944 = max(-(_e802), 0f);
let _e945 = max(_e910, 0f);
let _e950 = local_3;
let _e951 = (_e950 > 0f);
phi_6186_ = vec3<f32>(0f, 0f, 0f);
phi_6173_ = (((_e903 * _e576) * 0.6f) * smoothstep(0.5f, 0.85f, _e889));
phi_6166_ = (0.5f + (0.35f * max(_e944, _e945)));
phi_6151_ = _e940;
phi_6143_ = _e942;
phi_6128_ = 1f;
phi_6126_ = 0f;
phi_6124_ = _e783;
if _e951 {
let _e952 = id_1;
param_101 = (_e952 + vec2<f32>(5f, 5f));
let _e954 = hash21_f((&param_101));
let _e955 = id_1;
param_102 = (_e955 + vec2<f32>(71f, 71f));
let _e957 = hash21_f((&param_102));
let _e959 = id_1[0u];
let _e961 = id_1[1u];
let _e963 = ((_e959 + _e961) + 62f);
let _e968 = i32((_e963 - (floor((_e963 / 5f)) * 5f)));
let _e970 = c_8[0u];
let _e975 = c_8[1u];
param_103 = vec2<f32>(clamp(((_e970 * 0.045454547f) + 0.5f), 0f, 1f), clamp((1f - ((_e975 - 9f) * 0.06666667f)), 0f, 1f));
let _e981 = piece_f((&param_103));
m_1 = _e981;
param_104 = _e968;
let _e982 = dyDye_f((&param_104));
if (_e957 > 0.85f) {
phi_6085_ = vec3<f32>(0.62f, 0.6f, 0.53f);
} else {
if (_e957 > 0.7f) {
phi_6086_ = mix(_e982, vec3<f32>(0.13f, 0.065f, 0.03f), vec3<f32>(0.8f, 0.8f, 0.8f));
} else {
let _e987 = m_1[3u];
phi_6087_ = _e982;
if (_e987 > 0.004f) {
let _e990 = m_1[3u];
let _e995 = m_1[3u];
phi_6087_ = mix(_e982, (pow((_e981.xyz / vec3(_e990)), vec3<f32>(3f, 3f, 3f)) * 0.6f), vec3((0.2f * clamp(_e995, 0f, 1f))));
}
let _e1001 = phi_6087_;
phi_6086_ = _e1001;
}
let _e1003 = phi_6086_;
phi_6085_ = _e1003;
}
let _e1005 = phi_6085_;
param_105 = _e968;
let _e1006 = dyLv_f((&param_105));
let _e1009 = m_1[3u];
let _e1013 = given.uEnergy;
let _e1017 = clamp((((0.9f * _e1006) + (0.6f * _e1009)) * (0.6f + (0.9f * _e1013))), 0f, 1f);
let _e1019 = local_4;
let _e1022 = local_5;
let _e1029 = ((((_e1019 - 0.15f) - (0.08f * _e1022)) + (0.5f * _e829)) + ((_e944 * 0.45f) * _e829));
let _e1034 = local_6;
let _e1041 = (_e954 * 97f);
let _e1049 = given.uBands[i32((_e1041 - (floor((_e1041 / 16f)) * 16f)))];
let _e1061 = ((_e1034 - (0.12f * (1f - (0.7f * _e944)))) - (((((0.42f + (0.2f * _e957)) * (1f - (0.75f * _e944))) * (1f - (0.6f * _e1049))) * (1f - (0.95f * _e576))) * (1f + (1.6f * clamp(-(_e575), 0f, 1f)))));
let _e1063 = local_7;
let _e1064 = (_e1063 + _e829);
let _e1065 = dyH;
let _e1067 = local_8;
let _e1070 = (_e783 * (1f - (_e1067 / _e1065)));
let _e1071 = dyH;
let _e1074 = (_e783 * (1f - (_e1061 / _e1071)));
ql = _e1074;
let _e1075 = c_8;
let _e1076 = (_e1070 - _e1075);
let _e1077 = length(_e1076);
let _e1079 = length((_e1074 - _e1075));
param_106 = ((_e1070 * 2.1f) + vec2((_e954 * 30f)));
let _e1084 = noise_f((&param_106));
param_107 = (_e1070 * 7f);
let _e1086 = noise_f((&param_107));
let _e1088 = (_e1084 + (0.5f * _e1086));
n_1 = (_e1076 / vec2(max(_e1077, 0.001f)));
let _e1093 = (_e1077 > (_e1064 + _e790));
let _e1094 = (_e1077 < _e1029);
let _e1096 = (_e1094 && (_e1079 > _e1029));
if (_e1093 || _e1096) {
let _e1099 = select(_e1029, _e1064, _e1093);
let _e1100 = select(1f, -1f, _e1093);
let _e1103 = (select(_e1074, _e783, vec2(_e1093)) - _e1070);
let _e1105 = max(dot(_e1103, _e1103), 0.00001f);
let _e1106 = dot(_e1076, _e1103);
let _e1119 = clamp(((-(_e1106) + (_e1100 * sqrt(max(((_e1106 * _e1106) - (_e1105 * ((_e1077 * _e1077) - (_e1099 * _e1099)))), 0f)))) / _e1105), 0f, 1f);
let _e1121 = local_9;
let _e1122 = mix(_e1121, select(_e1061, 0f, _e1093), _e1119);
let _e1124 = (_e1070 + (_e1103 * _e1119));
let _e1126 = c_8;
n_1 = (((_e1124 - _e1126) * -(_e1100)) / vec2(max(_e1099, 0.01f)));
let _e1133 = n_1[0u];
let _e1135 = n_1[1u];
param_108 = vec2<f32>(((atan2(_e1133, -(_e1135)) * _e1099) * 4f), ((_e1122 * 0.8f) + (_e954 * 9f)));
let _e1144 = noise_f((&param_108));
let _e1145 = (0.3f * _e1088);
if _e1093 {
let _e1153 = local_10;
phi_6101_ = ((0.75f * smoothstep(0.45f, 0.8f, _e1144)) * smoothstep(0f, _e1153, _e1122));
} else {
phi_6101_ = smoothstep(0.25f, 0.85f, ((_e1119 + _e1145) - 0.15f));
}
let _e1160 = phi_6101_;
let _e1163 = n_1;
let _e1164 = dySun;
if _e1093 {
phi_6103_ = (0.35f + (0.5f * smoothstep(-0.1f, 0.7f, _e1122)));
} else {
phi_6103_ = (0.75f - (0.4f * _e1119));
}
let _e1174 = phi_6103_;
let _e1175 = n_1;
if _e1096 {
phi_6108_ = (((((_e1005 + (sqrt(_e1005) * 0.08f)) * (0.15f + (0.9f * _e1017))) * _e1119) * _e1119) * step(_e957, 0.7f));
} else {
phi_6108_ = vec3<f32>(0f, 0f, 0f);
}
let _e1189 = phi_6108_;
phi_6191_ = _e1189;
phi_6177_ = vec3<f32>(0f, 0f, 0f);
phi_6168_ = _e1174;
phi_6154_ = mix((_e619 * (0.6f + _e1145)), ((_e1005 * 0.8f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(_e1160));
phi_6145_ = clamp(dot(_e1163, _e1164.xz), 0f, 1f);
phi_6121_ = (_e1124 + (_e1175 * 0.02f));
phi_6117_ = _e1122;
} else {
if (_e1077 > _e1029) {
param_109 = (_e1029 + 0.06f);
param_110 = _e1029;
param_111 = _e1077;
let _e1194 = dyOff_f((&param_109), (&param_110), (&param_111));
let _e1196 = n_1;
let _e1197 = dySun;
let _e1200 = ((smoothstep((_e1064 - 0.07f), _e1064, _e1077) - _e1194) * dot(_e1196, _e1197.xz));
param_112 = _e1064;
param_113 = _e1029;
param_114 = _e1077;
let _e1205 = dyOff_f((&param_112), (&param_113), (&param_114));
let _e1211 = mix((_e619 * (0.58f + (0.4f * _e1088))), (_e1005 + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3((0.8f * smoothstep(0.75f, 1.05f, (_e1088 + (0.35f * _e1205))))));
phi_6098_ = _e1211;
if _e911 {
phi_6098_ = mix(_e1211, vec3<f32>(0.84f, 0.87f, 0.92f), vec3((_e945 * smoothstep(0.2f, 0.5f, ((_e1088 + (0.6f * _e945)) - 0.2f)))));
}
let _e1220 = phi_6098_;
param_115 = _e1064;
param_116 = _e1029;
param_117 = _e1077;
let _e1225 = dyOff_f((&param_115), (&param_116), (&param_117));
phi_6158_ = _e1220;
if _e922 {
phi_6158_ = mix(_e1220, (mix(_e619, (_e1005 + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.7f + (0.3f * _e1088))), vec3((_e944 * 0.8f)));
}
let _e1241 = phi_6158_;
let _e1242 = dySun[1u];
let _e1248 = (_e789 * 1.5384616f);
phi_6192_ = (((((_e1005 + vec3<f32>(0.03f, 0.03f, 0.03f)) * (0.1f + (0.5f * _e1017))) * _e1225) * step(_e957, 0.7f)) * (0.5f + (0.5f * _e1088)));
phi_6181_ = vec3<f32>(0f, 0f, 0f);
phi_6170_ = ((0.95f + (0.25f * _e1200)) * smoothstep((_e1029 - _e1248), (_e1029 + _e1248), _e1077));
phi_6157_ = _e1241;
phi_6148_ = clamp((_e1242 + (0.5f * _e1200)), 0f, 1f);
phi_6123_ = _e1070;
let _e1720 = local_23;
phi_6120_ = _e1720;
} else {
let _e1254 = max(_e1029, 0.01f);
let _e1255 = ((_e1029 - _e1079) / _e1254);
param_118 = ((_e1074 * 4.5f) + vec2((_e954 * 20f)));
let _e1260 = noise_f((&param_118));
param_119 = (_e1074 * 11f);
let _e1262 = noise_f((&param_119));
let _e1264 = (_e1260 + (0.5f * _e1262));
param_120 = 0.2f;
param_121 = 0f;
param_122 = ((_e1255 - (0.16f * _e1264)) + 0.06f);
let _e1268 = dyOff_f((&param_120), (&param_121), (&param_122));
let _e1271 = (_e1268 * (0.6f + (0.4f * _e957)));
let _e1272 = pow(_e1005, vec3<f32>(1.15f, 1.15f, 1.15f));
let _e1290 = given.uTime;
let _e1293 = fract(((_e1290 * 0.23f) + _e954));
let _e1294 = c_8;
let _e1302 = (length(((_e1074 - _e1294) - ((vec2<f32>(_e957, _e954) - vec2<f32>(0.5f, 0.5f)) * (0.4f * _e1029)))) / _e1254);
let _e1303 = (_e1302 - 1f);
let _e1305 = given.uHits;
let _e1306 = (_e1303 + _e1305);
let _e1308 = given.uCue;
let _e1309 = (_e1303 + _e1308);
let _e1310 = (_e1302 - _e1293);
let _e1312 = given.uKeys;
let _e1328 = ((((((0.06f + _e1312) * step(0.5f, _e957)) * exp(((-(_e1310) * _e1310) * 180f))) * (1f - _e1293)) * clamp((_e1293 * 5f), 0f, 1f)) * sin((_e1310 * 40f)));
let _e1329 = id_1[1u];
let _e1332 = id_1[0u];
let _e1336 = ((abs((_e1329 - 5f)) + abs((_e1332 + 1f))) < 0.5f);
phi_4854_ = _e1336;
if !(_e1336) {
let _e1338 = id_1[1u];
let _e1341 = id_1[0u];
phi_4854_ = ((abs((_e1338 - 4f)) + abs((_e1341 - 1f))) < 0.5f);
}
let _e1347 = phi_4854_;
phi_6091_ = _e1328;
if _e1347 {
phi_6091_ = (_e1328 + (_e1305 * (0.3f + (exp(((-(_e1306) * _e1306) * 50f)) * cos((_e1306 * 26f))))));
}
let _e1359 = phi_6091_;
let _e1360 = dyV;
phi_6092_ = _e1359;
if (_e1064 > (_e1360 * 0.5f)) {
phi_6092_ = (_e1359 + (_e1308 * (0.25f + ((0.9f * exp(((-(_e1309) * _e1309) * 24f))) * cos((_e1309 * 17f))))));
}
let _e1375 = phi_6092_;
param_123 = ((_e1074 * 1.7f) + vec2<f32>((4f * sin((_e1290 * 0.03f))), (_e954 * 9f)));
let _e1383 = noise_f((&param_123));
let _e1387 = ql[1u];
let _e1389 = c_8[1u];
let _e1395 = smoothstep(-0.1f, 0.5f, ((((((_e1029 * 0.75f) - _e1387) + _e1389) / _e1254) + (0.5f * (_e1383 - 0.5f))) + _e1375));
let _e1396 = dySun[1u];
let _e1417 = dyAmb;
let _e1425 = clamp(_e1375, 0f, 1f);
let _e1430 = dySunCol;
param_124 = _e1074;
param_125 = _e1061;
let _e1432 = dyBar_f((&param_124), (&param_125));
let _e1434 = dyAmb;
phi_6192_ = ((((_e1272 + (sqrt(_e1272) * 0.03f)) * ((0.16f + (0.9f * _e1017)) + (0.12f * _e1395))) * (0.2f + (1.1f * smoothstep(0f, 0.8f, ((_e1255 + (0.07f * _e1264)) - 0.04f))))) * (0.25f + (0.75f * step(_e957, 0.7f))));
phi_6181_ = ((((_e1417 * (0.01f + ((0.07f * _e1395) * _e1395))) * (1f - (0.8f * _e1271))) * (1f + (2f * _e1425))) + ((((_e1272 + vec3<f32>(0.15f, 0.15f, 0.15f)) * ((((_e1430 * 0.3f) * _e1432) + _e1434) + vec3<f32>(0.2f, 0.2f, 0.2f))) * _e1425) * 0.5f));
phi_6170_ = 1f;
phi_6157_ = mix(mix((_e1272 * (0.9f + (0.5f * _e1017))), (_e1272 * (0.16f + (0.45f * _e1017))), vec3(smoothstep(0f, 0.75f, (_e1255 + (0.1f * _e1264))))), (mix(_e1272, vec3<f32>(0.5f, 0.44f, 0.34f), vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.8f), vec3((_e1271 * 0.75f)));
phi_6148_ = (_e1396 * 0.95f);
phi_6123_ = _e1074;
phi_6120_ = _e1061;
}
let _e1442 = phi_6192_;
let _e1444 = phi_6181_;
let _e1446 = phi_6170_;
let _e1448 = phi_6157_;
let _e1450 = phi_6148_;
let _e1452 = phi_6123_;
let _e1454 = phi_6120_;
phi_6191_ = _e1442;
phi_6177_ = _e1444;
phi_6168_ = _e1446;
phi_6154_ = _e1448;
phi_6145_ = _e1450;
phi_6121_ = _e1452;
phi_6117_ = _e1454;
}
let _e1456 = phi_6191_;
let _e1458 = phi_6177_;
let _e1460 = phi_6168_;
let _e1462 = phi_6154_;
let _e1464 = phi_6145_;
let _e1466 = phi_6121_;
let _e1468 = phi_6117_;
phi_6129_ = 1f;
phi_6127_ = _e1468;
phi_6125_ = _e1466;
if _e1094 {
let _e1469 = dyCast;
let _e1471 = local_11;
let _e1474 = (_e1466 + (_e1469 * (_e1471 - _e1468)));
let _e1475 = c_8;
param_126 = 0.05f;
param_127 = -0.05f;
param_128 = (length((_e1474 - _e1475)) - _e1029);
let _e1479 = dyOff_f((&param_126), (&param_127), (&param_128));
phi_6129_ = _e1479;
let _e1732 = local_24;
phi_6127_ = _e1732;
phi_6125_ = _e1474;
}
let _e1481 = phi_6129_;
let _e1483 = phi_6127_;
let _e1485 = phi_6125_;
phi_6186_ = _e1456;
phi_6173_ = _e1458;
phi_6166_ = _e1460;
phi_6151_ = _e1462;
phi_6143_ = _e1464;
phi_6128_ = _e1481;
phi_6126_ = _e1483;
phi_6124_ = _e1485;
}
let _e1487 = phi_6186_;
let _e1489 = phi_6173_;
let _e1491 = phi_6166_;
let _e1493 = phi_6151_;
let _e1495 = phi_6143_;
let _e1497 = phi_6128_;
let _e1499 = phi_6126_;
let _e1501 = phi_6124_;
param_129 = _e1501;
param_130 = _e1499;
let _e1502 = dyBar_f((&param_129), (&param_130));
let _e1504 = ((_e1502 * _e1497) * _e1495);
phi_6163_ = _e1504;
if (_e1504 > 0f) {
let _e1506 = dyCast;
param_131 = (_e1501 + (_e1506 * 0.4f));
let _e1509 = dyNear_f((&param_131));
phi_6164_ = _e1504;
phi_6149_ = -1i;
loop {
let _e1511 = phi_6164_;
let _e1513 = phi_6149_;
local_27 = _e1511;
if (_e1513 <= 1i) {
phi_6225_ = _e1511;
phi_6214_ = -1i;
loop {
let _e1516 = phi_6225_;
let _e1518 = phi_6214_;
local_25 = _e1516;
if (_e1518 <= 1i) {
let _e1523 = (_e1509 + vec2<f32>(f32(_e1518), f32(_e1513)));
id1_ = _e1523;
param_132 = _e1523;
dyVat_f((&param_132), (&param_133), (&param_134), (&param_135));
let _e1524 = param_133;
let _e1525 = param_134;
let _e1526 = param_135;
let _e1528 = id1_[0u];
let _e1530 = id_1[0u];
let _e1534 = id1_[1u];
let _e1536 = id_1[1u];
let _e1540 = ((abs((_e1528 - _e1530)) + abs((_e1534 - _e1536))) > 0.5f);
phi_5098_ = _e1540;
if _e1540 {
phi_5098_ = (_e1526 > (_e1499 + 0.02f));
}
let _e1544 = phi_5098_;
phi_6286_ = _e1516;
if _e1544 {
let _e1545 = dyCast;
param_136 = _e1524;
param_137 = _e1501;
param_138 = (_e1501 + (_e1545 * (_e1526 - _e1499)));
let _e1549 = dySeg_f((&param_136), (&param_137), (&param_138));
phi_6286_ = (_e1516 * smoothstep(-0.06f, 0.06f, (_e1549 - _e1525)));
}
let _e1554 = phi_6286_;
local_26 = _e1554;
continue;
} else {
break;
}
continuing {
let _e1748 = local_26;
phi_6225_ = _e1748;
phi_6214_ = (_e1518 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1744 = local_25;
phi_6164_ = _e1744;
phi_6149_ = (_e1513 + 1i);
}
}
let _e1754 = local_27;
phi_6163_ = _e1754;
}
let _e1558 = phi_6163_;
let _e1559 = dySunCol;
let _e1561 = dyAmb;
let _e1565 = ((_e1493 * ((_e1559 * _e1558) + (_e1561 * _e1491))) + _e1489);
phi_6213_ = _e1565;
if (_e910 < 0f) {
phi_6213_ = (_e1565 + ((_e1487 * max(-(_e910), 0f)) * 1.1f));
}
let _e1573 = phi_6213_;
phi_6246_ = _e1573;
if _e951 {
let _e1575 = local_12;
phi_6246_ = (_e1573 * (0.6f + (0.4f * _e1575)));
}
let _e1580 = phi_6246_;
phi_6245_ = _e1580;
}
let _e1582 = phi_6245_;
phi_6244_ = _e1582;
phi_6243_ = 0i;
loop {
let _e1584 = phi_6244_;
let _e1586 = phi_6243_;
local_13 = _e1584;
if (_e1586 < 2i) {
let _e1588 = (_e1586 == 0i);
let _e1589 = select(-1f, 1f, _e1588);
param_139 = vec2<f32>(-(_e1589), 5f);
dyVat_f((&param_139), (&param_140), (&param_141), (&param_142));
let _e1592 = param_140;
let _e1593 = param_141;
let _e1594 = param_142;
let _e1599 = (_e1592 + (vec2<f32>((-0.9f * _e1589), 0.43f) * (_e1593 * 0.9f)));
foot_1 = _e1599;
let _e1600 = (*p_4);
let _e1601 = dyHz;
let _e1605 = foot_1[1u];
let _e1609 = foot_1[0u];
let _e1610 = dyH;
let _e1617 = given.uTime;
param_143 = ((((_e1600 - vec2<f32>(0f, _e1601)) * _e1605) * vec2<f32>(0.7692308f, 0.7692308f)) - vec2<f32>(_e1609, (_e1594 - _e1610)));
param_144 = vec2<f32>((0.18f * _e1589), 1.15f);
param_145 = vec2<f32>(((0.85f + (0.12f * sin(((_e1617 * 0.5f) + _e1589)))) * _e1589), -0.45f);
let _e1625 = dySeg_f((&param_143), (&param_144), (&param_145));
let _e1627 = foot_1[1u];
let _e1628 = (_e572 * _e1627);
param_146 = _e1599;
param_147 = (_e1594 + 1f);
let _e1631 = dyBar_f((&param_146), (&param_147));
let _e1632 = dySunCol;
let _e1635 = dyAmb;
param_148 = (_e1628 * 0.7692308f);
param_149 = (_e1628 * -0.7692308f);
param_150 = (_e1625 - 0.03f);
let _e1639 = dyOff_f((&param_148), (&param_149), (&param_150));
if _e1588 {
phi_6247_ = vec3<f32>(0.75f, 0.7f, 0.6f);
} else {
param_151 = 4i;
let _e1642 = dyDye_f((&param_151));
phi_6247_ = _e1642;
}
let _e1644 = phi_6247_;
param_152 = mix(_e1584, (vec3<f32>(0.2f, 0.13f, 0.07f) * (((_e1632 * 0.5f) * _e1631) + _e1635)), vec3(_e1639));
let _e1645 = (*p_4);
param_153 = _e1645;
param_154 = _e1599;
param_155 = _e1594;
param_156 = 0.5f;
param_157 = _e1644;
param_158 = _e1644;
param_159 = 0f;
param_160 = _e1631;
dyStand_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159), (&param_160));
let _e1646 = param_152;
local_28 = _e1646;
continue;
} else {
break;
}
continuing {
let _e1761 = local_28;
phi_6244_ = _e1761;
phi_6243_ = (_e1586 + 1i);
}
}
let _e1649 = local_13;
param_161 = _e1649;
let _e1650 = dyShown_f((&param_161));
return _e1650;
}
fn dyKindOf_f(i: ptr<function, f32>) -> i32 {
let _e449 = (*i);
let _e451 = ((_e449 * 2f) + 20f);
return i32((_e451 - (floor((_e451 / 5f)) * 5f)));
}
fn dyFold_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_162: vec2<f32>;
var param_163: vec2<f32>;
let _e452 = (*q_7)[0u];
let _e455 = (*q_7)[1u];
param_162 = vec2<f32>((_e452 * 4f), (_e455 * 0.35f));
let _e458 = noise_f((&param_162));
let _e460 = (*q_7)[0u];
let _e462 = (*q_7)[1u];
let _e464 = (*q_7)[1u];
param_163 = vec2<f32>(((_e460 * 2.4f) + _e462), (_e464 * 1.4f));
let _e467 = noise_f((&param_163));
return ((0.36f * _e458) + (0.26f * _e467));
}
fn dyCloth_f(i_1: ptr<function, f32>, u: ptr<function, f32>, z: ptr<function, f32>, y_1: ptr<function, f32>, slope: ptr<function, f32>, sh: ptr<function, f32>) -> vec3<f32> {
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: i32;
var m_2: vec4<f32>;
var param_168: vec2<f32>;
var param_169: i32;
var q_8: vec2<f32>;
var param_170: f32;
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
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var phi_5912_: vec3<f32>;
var phi_5916_: vec3<f32>;
var phi_5914_: f32;
var phi_5922_: f32;
var phi_5921_: f32;
var phi_5920_: f32;
var phi_5923_: vec3<f32>;
var phi_5934_: vec3<f32>;
var phi_5937_: vec3<f32>;
var phi_5938_: vec3<f32>;
let _e482 = (*i_1);
param_164 = _e482;
let _e483 = dyKindOf_f((&param_164));
let _e484 = (*i_1);
param_165 = (_e484 + 1.9f);
let _e486 = hash11_f((&param_165));
let _e487 = (*i_1);
param_166 = (_e487 + 6.4f);
let _e489 = hash11_f((&param_166));
param_167 = _e483;
let _e490 = dyLv_f((&param_167));
let _e491 = (*z);
let _e494 = clamp(((_e491 - 9f) * 0.029411765f), 0f, 1f);
let _e495 = (*i_1);
param_168 = vec2<f32>(_e494, clamp(((_e495 + 5.5f) * 0.06666667f), 0f, 1f));
let _e500 = piece_f((&param_168));
m_2 = _e500;
param_169 = _e483;
let _e501 = dyDye_f((&param_169));
if (_e489 < 0.5f) {
phi_5912_ = vec3<f32>(0.84f, 0.79f, 0.68f);
} else {
phi_5912_ = select(vec3<f32>(0.76f, 0.45f, 0.36f), vec3<f32>(0.8f, 0.62f, 0.3f), vec3((_e489 < 0.75f)));
}
let _e507 = phi_5912_;
let _e509 = m_2[3u];
phi_5916_ = _e501;
if (_e509 > 0.004f) {
let _e512 = m_2[3u];
let _e517 = m_2[3u];
phi_5916_ = mix(_e501, (pow((_e500.xyz / vec3(_e512)), vec3<f32>(2.6f, 2.6f, 2.6f)) * 0.6f), vec3((0.18f * clamp(_e517, 0f, 1f))));
}
let _e523 = phi_5916_;
let _e525 = (0.2f + (0.45f * _e486));
let _e527 = (0.1f + (0.22f * _e489));
let _e530 = smoothstep((_e525 - _e527), (_e525 + _e527), _e494);
phi_5914_ = _e530;
if (_e486 > 0.5f) {
phi_5914_ = (1f - _e530);
}
let _e534 = phi_5914_;
let _e535 = m_2[3u];
let _e539 = given.uEnergy;
let _e545 = (_e534 * ((1f - ((0.5f * clamp(_e535, 0f, 1f)) * (0.5f + _e539))) - (0.2f * _e490)));
let _e551 = exp(mix(log((_e523 + vec3<f32>(0.004f, 0.004f, 0.004f))), log(_e507), vec3(_e545)));
let _e554 = given.uOwn[7i];
phi_5923_ = _e551;
if (_e554 > 0.5f) {
let _e557 = fract((_e486 * 47.3f));
let _e558 = (*z);
let _e559 = (_e558 * 1.25f);
let _e560 = dyFine;
let _e561 = (_e560 * 2.5f);
let _e563 = (*u);
q_8 = vec2<f32>((_e563 * 1.5f), _e559);
if (_e557 < 0.3f) {
let _e568 = q_8[1u];
let _e570 = floor((_e568 * 2f));
let _e577 = q_8[0u];
q_8[0u] = (_e577 + (0.5f * (_e570 - (floor((_e570 / 2f)) * 2f))));
let _e581 = q_8[0u];
let _e584 = q_8[1u];
param_170 = (_e561 + 0.31f);
param_171 = (0.21f - _e561);
param_172 = length(vec2<f32>((fract(_e581) - 0.5f), (fract((_e584 * 2f)) - 0.5f)));
let _e590 = dyOff_f((&param_170), (&param_171), (&param_172));
phi_5920_ = _e590;
} else {
if (_e557 < 0.55f) {
param_173 = (_e561 + 0.21f);
param_174 = (0.11f - _e561);
param_175 = abs((fract((_e559 * (0.6f + _e489))) - 0.5f));
let _e599 = dyOff_f((&param_173), (&param_174), (&param_175));
phi_5921_ = (_e599 * 0.9f);
} else {
if (_e557 < 0.8f) {
let _e604 = (*u);
param_176 = (_e561 + 0.35000002f);
param_177 = (0.25f - _e561);
param_178 = ((abs(_e604) * 0.5f) + abs((fract(_e558) - 0.5f)));
let _e611 = dyOff_f((&param_176), (&param_177), (&param_178));
phi_5922_ = _e611;
} else {
let _e614 = (*u);
param_179 = (_e561 + 0.17f);
param_180 = (0.06999999f - _e561);
param_181 = abs((abs(_e614) - 0.62f));
let _e618 = dyOff_f((&param_179), (&param_180), (&param_181));
let _e621 = (*u);
param_182 = (_e561 + 0.15f);
param_183 = (0.05f - _e561);
param_184 = abs(_e621);
let _e623 = dyOff_f((&param_182), (&param_183), (&param_184));
phi_5922_ = max(_e618, _e623);
}
let _e626 = phi_5922_;
phi_5921_ = _e626;
}
let _e628 = phi_5921_;
phi_5920_ = _e628;
}
let _e630 = phi_5920_;
let _e637 = dyFine;
phi_5923_ = mix(_e551, vec3<f32>(0.8f, 0.76f, 0.66f), vec3((((_e630 * clamp(((2f * max(_e554, 0f)) - 1f), 0f, 1f)) * 0.92f) * (1f - smoothstep(0.05f, 0.22f, _e637)))));
}
let _e644 = phi_5923_;
let _e648 = given.uLevel;
let _e651 = m_2[3u];
let _e656 = given.uTime;
let _e663 = (*i_1);
param_185 = (_e663 + 2.2f);
let _e665 = hash11_f((&param_185));
let _e669 = (*u);
let _e671 = (*i_1);
let _e674 = (*z);
let _e676 = (*i_1);
param_186 = vec2<f32>(((_e669 * 0.8f) + (_e671 * 3f)), ((_e674 * 0.16f) + _e676));
let _e679 = noise_f((&param_186));
let _e680 = (*u);
let _e682 = (*z);
let _e684 = (*i_1);
param_187 = vec2<f32>((_e680 * 3f), ((_e682 * 0.9f) + _e684));
let _e687 = noise_f((&param_187));
let _e690 = (*u);
let _e692 = (*u);
let _e703 = mix(_e644, (_e644 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e644 * 0.5f))), vec3((smoothstep(0f, 0.07f, ((((((((0.1f + (0.3f * _e490)) + (0.15f * _e648)) + (0.3f * clamp(_e651, 0f, 1f))) + (0.1f * sin(((_e656 * 0.05f) + (_e486 * 30f))))) + (0.25f * (_e665 - 0.5f))) - ((0.4f * _e690) * _e692)) - (_e679 + (0.05f * _e687))) + 0.4f)) * 0.8f)));
let _e704 = (*u);
let _e706 = (*i_1);
let _e709 = (*z);
let _e710 = vec2<f32>(((_e704 * 0.7f) + (_e706 * 11f)), _e709);
param_188 = (_e710 + vec2<f32>(0.13f, 0.05f));
let _e712 = dyFold_f((&param_188));
param_189 = _e710;
let _e713 = dyFold_f((&param_189));
let _e714 = (_e712 - _e713);
let _e716 = dySun[1u];
let _e720 = dySun[2u];
let _e721 = (*slope);
let _e725 = (*slope);
let _e727 = (*y_1);
let _e731 = dySunCol;
let _e732 = (*sh);
let _e738 = dyAmb;
let _e743 = (_e703 * ((_e731 * ((clamp(((_e716 - (0.4f * _e714)) - (_e720 * _e721)), 0f, 1f) * (1f - _e732)) + (0.35f * (clamp(_e725, 0f, 1f) * clamp((_e727 * 2f), 0f, 1f))))) + (_e738 * (1f - (0.3f * _e714)))));
let _e744 = (*i_1);
phi_5934_ = _e743;
if (abs((_e744 + 3f)) < 0.5f) {
let _e749 = given.uCue;
phi_5934_ = (_e743 * (1f + (1.2f * _e749)));
}
let _e754 = phi_5934_;
let _e757 = given.uOwn[6i];
phi_5937_ = _e754;
if (_e757 < 0f) {
let _e767 = m_2[3u];
let _e777 = (*u);
let _e779 = (*u);
phi_5937_ = (_e754 + ((((((_e523 + (sqrt(_e523) * 0.015f)) * max(-(_e757), 0f)) * (((0.4f + (1.5f * _e490)) + (1.4f * clamp(_e767, 0f, 1f))) + (0.4f * _e648))) * (1f - (0.75f * _e545))) * (1f - ((0.35f * _e777) * _e779))) * (1f - (0.6f * _e714))));
}
let _e788 = phi_5937_;
let _e789 = (*z);
let _e792 = given.uHits;
let _e794 = ((_e789 - 19f) + (6f * _e792));
let _e795 = (*i_1);
phi_5938_ = _e788;
if (abs(_e795) < 0.5f) {
let _e799 = dySunCol;
phi_5938_ = (_e788 + (((((_e703 + vec3<f32>(0.05f, 0.05f, 0.05f)) * _e799) * 0.6f) * _e792) * exp(((-0.44f * _e794) * _e794))));
}
let _e809 = phi_5938_;
return _e809;
}
fn dyGround_f(g: ptr<function, vec2<f32>>, gpz: ptr<function, f32>) -> vec3<f32> {
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec2<f32>;
var phi_5939_: vec3<f32>;
var phi_5940_: vec3<f32>;
let _e458 = (*g);
param_190 = (_e458 * 0.3f);
let _e460 = noise_f((&param_190));
let _e461 = (*g);
let _e464 = vec2((2f * _e460));
param_191 = ((_e461 * vec2<f32>(1.3f, 3f)) + _e464);
let _e466 = noise_f((&param_191));
let _e467 = (*g);
param_192 = (((_e467 * vec2<f32>(1.3f, 3f)) + _e464) + vec2<f32>(0.22f, 0.22f));
let _e471 = noise_f((&param_192));
let _e474 = given.uOwn[1i];
let _e478 = mix(vec3<f32>(0.66f, 0.54f, 0.385f), vec3<f32>(0.15f, 0.12f, 0.1f), vec3(clamp(-(_e474), 0f, 1f)));
phi_5939_ = _e478;
if (_e474 > 0f) {
let _e480 = (*g);
param_193 = (_e480 * vec2<f32>(5f, 2.5f));
let _e482 = noise_f((&param_193));
phi_5939_ = mix(_e478, mix(vec3<f32>(0.08f, 0.14f, 0.03f), vec3<f32>(0.2f, 0.26f, 0.07f), vec3(_e482)), vec3((clamp(_e474, 0f, 1f) * 0.92f)));
}
let _e490 = phi_5939_;
let _e493 = given.uOwn[6i];
phi_5940_ = _e490;
if (_e493 > 0f) {
let _e495 = max(_e493, 0f);
let _e507 = (*gpz);
(*gpz) = (_e507 + (0.05f * _e495));
phi_5940_ = mix(_e490, vec3<f32>(0.8f, 0.84f, 0.9f), vec3((_e495 * smoothstep(0.2f, 0.5f, ((((0.6f * _e466) + (0.35f * _e460)) + (0.55f * _e495)) - 0.2f)))));
}
let _e510 = phi_5940_;
param_194 = 0.16f;
param_195 = 0.03f;
let _e512 = (*gpz);
param_196 = _e512;
let _e513 = dyOff_f((&param_194), (&param_195), (&param_196));
let _e518 = (*g);
param_197 = ((_e518 * 0.3f) + vec2<f32>(0.35f, 0.35f));
let _e521 = noise_f((&param_197));
return ((_e510 * 0.95f) * ((1f + ((0.45f * _e513) * (_e466 - _e471))) + (0.5f * (_e460 - _e521))));
}
fn dyLane_f(i_2: ptr<function, f32>, z_1: ptr<function, f32>) -> f32 {
var param_198: f32;
var phi_5909_: f32;
let _e451 = (*i_2);
param_198 = (_e451 + 3.7f);
let _e453 = hash11_f((&param_198));
let _e454 = (*i_2);
let _e459 = dySp;
let _e461 = dySp;
let _e465 = given.uOwn[7i];
let _e466 = max(_e465, 0f);
let _e471 = (*z_1);
let _e478 = (*z_1);
let _e482 = (*z_1);
let _e488 = (((((((_e454 + 5f) + (0.22f * (_e453 - 0.5f))) * _e459) - mix(11f, (4.5f * _e461), _e466)) + ((0.5f * (1f - _e466)) * _e471)) + (((fract((_e453 * 17.3f)) - 0.5f) * 0.05f) * (_e478 - 20f))) + (0.2f * sin(((_e482 * 0.15f) + (_e453 * 20f)))));
phi_5909_ = _e488;
if (_e465 < 0f) {
let _e492 = (*z_1);
let _e495 = given.uTime;
let _e502 = (*z_1);
let _e512 = (*z_1);
phi_5909_ = (_e488 + ((max(-(_e465), 0f) * ((0.3f * sin((((_e492 * 0.42f) - (_e495 * 0.5f)) + (_e453 * 9f)))) + (0.14f * sin((((_e502 * 0.97f) - (_e495 * 0.8f)) + (_e453 * 31f)))))) * clamp(((_e512 - 6f) * 0.08f), 0f, 1f)));
}
let _e519 = phi_5909_;
return _e519;
}
fn dyLift_f(w: ptr<function, vec3<f32>>, i_3: ptr<function, f32>, z_2: ptr<function, f32>) -> vec2<f32> {
var param_199: f32;
var phi_5911_: vec2<f32>;
let _e452 = (*z_2);
let _e454 = (*w)[1u];
let _e457 = (*w)[2u];
let _e458 = ((_e452 - _e454) / _e457);
let _e460 = (*w)[0u];
let _e464 = (_e460 * exp((-(_e458) * _e458)));
let _e467 = (*w)[2u];
let _e469 = vec2<f32>(_e464, (((-2f * _e458) * _e464) / _e467));
let _e470 = (*i_3);
phi_5911_ = _e469;
if (abs(_e470) < 0.5f) {
let _e473 = (*z_2);
let _e476 = given.uHits;
let _e479 = ((_e473 - 13f) - (6f * (1f - _e476)));
param_199 = _e476;
let _e481 = dyBump_f((&param_199));
let _e486 = ((0.8f * _e481) * exp(((_e479 * -0.9090909f) * (_e479 * 0.9090909f))));
phi_5911_ = (_e469 + vec2<f32>(_e486, (((_e479 * -1.8181818f) * _e486) * 0.9090909f)));
}
let _e493 = phi_5911_;
return _e493;
}
fn dyReach_f(i_4: ptr<function, f32>) -> vec3<f32> {
var param_200: f32;
var r_2: vec3<f32>;
var param_201: f32;
var phi_5910_: f32;
let _e452 = (*i_4);
param_200 = (_e452 + 4.4f);
let _e454 = hash11_f((&param_200));
if (_e454 < 0.75f) {
phi_5910_ = 2f;
} else {
phi_5910_ = (13f + (5f * fract((_e454 * 7.3f))));
}
let _e461 = phi_5910_;
r_2 = vec3<f32>(_e461, (33f + (12f * fract((_e454 * 13.7f)))), (0.8f + (0.2f * fract((_e454 * 23.1f)))));
let _e471 = (*i_4);
if (abs((_e471 + 3f)) < 0.5f) {
let _e476 = given.uCue;
param_201 = _e476;
let _e477 = dyBump_f((&param_201));
r_2[0u] = (14.2f - (3f * _e477));
}
let _e481 = (*i_4);
let _e485 = (*i_4);
if ((abs((_e481 + 1f)) < 1.5f) || (_e485 < -3.5f)) {
r_2[0u] = 2f;
}
let _e489 = r_2;
return _e489;
}
fn dyWind_f(i_5: ptr<function, f32>) -> vec3<f32> {
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
let _e453 = (*i_5);
let _e457 = select(0f, 1f, (abs((_e453 + 2f)) < 0.5f));
let _e458 = (*i_5);
param_202 = (_e458 + 5.3f);
let _e460 = hash11_f((&param_202));
let _e462 = given.uTravel;
let _e467 = fract(((_e462 * 0.009f) + select(_e460, 0.14f, (_e457 > 0.5f))));
let _e469 = given.uLow;
let _e474 = given.uOwn[5i];
param_203 = 1f;
param_204 = 0.85f;
param_205 = _e467;
let _e483 = dyOff_f((&param_203), (&param_204), (&param_205));
let _e491 = given.uOwn[7i];
return vec3<f32>(((((mix(((0.04f + (0.1f * _e469)) + (0.75f * clamp(_e474, 0f, 1f))), (0.55f + (0.4f * _e469)), _e457) * smoothstep(0f, 0.1f, _e467)) * _e483) * (1f - clamp(-(_e474), 0f, 1f))) * (1f - max(-(_e491), 0f))), mix(11f, 34f, _e467), (1.7f + (0.6f * _e460)));
}
fn dySand_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_206: vec3<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var g_1: vec2<f32>;
var param_215: f32;
var r_3: vec3<f32>;
var param_216: f32;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: f32;
var q_9: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: f32;
var param_227: f32;
var l: vec2<f32>;
var param_228: vec3<f32>;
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
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var r_4: vec3<f32>;
var param_280: f32;
var bq: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: i32;
var param_291: vec2<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: i32;
var param_301: vec3<f32>;
var param_302: vec2<f32>;
var param_303: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: vec3<f32>;
var param_307: vec3<f32>;
var param_308: f32;
var param_309: f32;
var param_310: vec3<f32>;
var phi_5961_: f32;
var phi_5959_: f32;
var phi_5957_: f32;
var phi_5955_: f32;
var phi_5953_: f32;
var phi_5951_: f32;
var phi_5945_: f32;
var phi_5944_: f32;
var phi_5943_: f32;
var phi_5942_: f32;
var phi_5941_: i32;
var phi_5967_: i32;
var phi_5969_: f32;
var phi_5968_: f32;
var phi_5970_: f32;
var phi_5971_: f32;
var phi_6053_: f32;
var phi_6046_: f32;
var phi_6039_: f32;
var phi_6032_: f32;
var phi_6025_: f32;
var phi_6018_: f32;
var phi_5984_: f32;
var phi_6015_: f32;
var phi_6013_: f32;
var phi_6051_: f32;
var phi_6044_: f32;
var phi_6037_: f32;
var phi_6030_: f32;
var phi_6023_: f32;
var phi_6016_: f32;
var phi_6014_: f32;
var phi_6012_: f32;
var phi_6009_: f32;
var phi_6002_: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var phi_5964_: f32;
var phi_5949_: f32;
var phi_5948_: vec3<f32>;
var phi_5947_: f32;
var phi_5946_: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var phi_5962_: vec3<f32>;
var phi_5965_: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: f32;
let _e562 = given.uOwn[3i];
let _e564 = clamp(-(_e562), 0f, 1f);
let _e565 = clamp(_e562, 0f, 1f);
let _e568 = given.uRes[1u];
let _e569 = (1f / _e568);
param_206 = vec3<f32>(0.84f, 0.4f, 0.36f);
dyHour_f((&param_206));
let _e571 = dySunCol[0u];
let _e573 = clamp((_e571 * 0.5f), 0f, 1f);
dyHz = ((0.56f + (0.64f * _e564)) - (0.24f * _e565));
let _e582 = given.uSpace;
dyH = ((9f * mix(mix(1f, 2.3f, _e564), 0.62f, _e565)) * (0.97f + (0.06f * _e582)));
let _e588 = given.uOwn[2i];
dySp = (2.2f * exp2((-0.75f * _e588)));
let _e592 = dyAmb;
let _e594 = dySunCol;
let _e597 = dyAmb;
let _e600 = (*p_5)[1u];
let _e601 = dyHz;
let _e608 = dySunCol;
let _e611 = (*p_5)[0u];
let _e614 = (mix(((_e592 * 1.5f) + (_e594 * 0.28f)), (_e597 * 2.2f), vec3(clamp((((_e600 - _e601) * 3f) + 0.3f), 0f, 1f))) + ((_e608 * 0.08f) * clamp(_e611, 0f, 1f)));
let _e615 = dyHz;
let _e616 = dyH;
let _e619 = (_e615 - (_e616 * 0.013402061f));
let _e620 = (*p_5)[0u];
param_207 = vec2<f32>((_e620 * 5.2200003f), 1f);
let _e625 = noise_f((&param_207));
param_208 = vec2<f32>((_e620 * 34.800003f), 5f);
let _e630 = noise_f((&param_208));
let _e633 = (*p_5)[1u];
if (_e633 > _e619) {
let _e637 = given.uOwn[6i];
let _e641 = (*p_5)[1u];
param_209 = vec2<f32>((_e620 * 40.6f), (_e641 * 90f));
let _e644 = noise_f((&param_209));
let _e647 = dyAmb;
let _e648 = dySunCol;
let _e652 = dyAmb;
let _e654 = dySunCol;
let _e656 = (*p_5)[1u];
param_210 = vec2<f32>((_e620 * 29f), (_e656 * 60f));
let _e659 = noise_f((&param_210));
let _e668 = (*p_5)[1u];
param_211 = _e569;
param_212 = (-1f / _e568);
param_213 = (_e668 - (((_e619 + 0.018f) + (0.03f * _e625)) + (0.016f * _e630)));
let _e670 = dyOff_f((&param_211), (&param_212), (&param_213));
param_214 = mix(_e614, (((_e647 + (_e648 * 0.2f)) * ((max(_e637, 0f) * 0.5f) * smoothstep(0.3f, 0.7f, _e644))) + mix((vec3<f32>(0.02f, 0.05f, 0.04f) * ((_e652 * 2f) + (_e654 * (0.2f + (0.8f * _e659))))), _e614, vec3<f32>(0.07f, 0.07f, 0.07f))), vec3(_e670));
let _e673 = dyShown_f((&param_214));
return _e673;
}
let _e674 = dyH;
let _e676 = dyHz;
let _e677 = (*p_5)[1u];
let _e680 = ((_e674 * 1.3f) / max((_e676 - _e677), 0.01f));
let _e681 = (*p_5)[0u];
let _e684 = vec2<f32>(((_e681 * _e680) * 0.7692308f), _e680);
g_1 = _e684;
let _e685 = (_e569 * _e680);
let _e686 = (_e685 * 0.7692308f);
let _e688 = dyH;
let _e689 = ((_e686 * _e680) / _e688);
let _e690 = (_e689 * 0.5f);
dyFine = _e690;
let _e692 = g_1[0u];
let _e695 = given.uOwn[7i];
let _e696 = max(_e695, 0f);
let _e700 = g_1[1u];
let _e703 = dySp;
let _e707 = dySp;
let _e711 = dySp;
let _e712 = (0.31f * _e711);
phi_5961_ = 0f;
phi_5959_ = 0f;
phi_5957_ = 0f;
phi_5955_ = 0f;
phi_5953_ = 0f;
phi_5951_ = 0f;
phi_5945_ = 9f;
phi_5944_ = 9f;
phi_5943_ = 0f;
phi_5942_ = 0f;
phi_5941_ = -1i;
loop {
let _e714 = phi_5961_;
let _e716 = phi_5959_;
let _e718 = phi_5957_;
let _e720 = phi_5955_;
let _e722 = phi_5953_;
let _e724 = phi_5951_;
let _e726 = phi_5945_;
let _e728 = phi_5944_;
let _e730 = phi_5943_;
let _e732 = phi_5942_;
let _e734 = phi_5941_;
local_29 = _e732;
local_30 = _e730;
local_31 = _e732;
local_32 = _e728;
local_33 = _e726;
local_46 = _e728;
local_47 = _e732;
local_48 = _e726;
local_49 = _e730;
local_34 = _e724;
local_35 = _e722;
local_36 = _e720;
local_37 = _e718;
local_38 = _e724;
local_39 = _e716;
local_40 = _e714;
local_41 = _e714;
local_42 = _e714;
local_43 = _e714;
if (_e734 <= 2i) {
let _e737 = (floor(((((_e692 - ((0.5f * (1f - _e696)) * _e700)) + mix(11f, (4.5f * _e703), _e696)) / _e707) - 4.5f)) + f32(_e734));
if ((_e737 < (-5.5f - floor((10f * _e696)))) || (_e737 > 18.5f)) {
phi_6051_ = _e714;
phi_6044_ = _e716;
phi_6037_ = _e718;
phi_6030_ = _e720;
phi_6023_ = _e722;
phi_6016_ = _e724;
phi_6014_ = _e726;
phi_6012_ = _e728;
phi_6009_ = _e730;
phi_6002_ = _e732;
continue;
}
param_215 = _e737;
let _e744 = dyWind_f((&param_215));
param_216 = _e737;
let _e745 = dyReach_f((&param_216));
r_3 = _e745;
param_217 = _e744;
param_218 = _e737;
let _e746 = g_1[1u];
param_219 = _e746;
let _e747 = dyLift_f((&param_217), (&param_218), (&param_219));
let _e749 = dyCast;
q_9 = (_e684 + (_e749 * _e747.x));
let _e753 = r_3[2u];
let _e754 = (_e712 * _e753);
let _e755 = (0.12f * _e747.x);
let _e759 = q_9[0u];
param_220 = _e737;
let _e761 = q_9[1u];
param_221 = _e761;
let _e762 = dyLane_f((&param_220), (&param_221));
param_222 = (0.03f + _e755);
param_223 = (-0.03f - _e755);
param_224 = (abs((_e759 - _e762)) - _e754);
let _e766 = dyOff_f((&param_222), (&param_223), (&param_224));
let _e769 = q_9[1u];
let _e771 = r_3[0u];
let _e776 = g_1[1u];
phi_5967_ = 4i;
phi_5969_ = -1f;
phi_5968_ = _e776;
loop {
let _e778 = phi_5967_;
let _e780 = phi_5969_;
let _e782 = phi_5968_;
phi_5971_ = _e776;
if (_e778 >= 0i) {
let _e785 = (0.33f * f32(_e778));
let _e786 = g_1[1u];
let _e787 = dyH;
let _e790 = (_e786 * (1f - (_e785 / _e787)));
param_225 = _e744;
param_226 = _e737;
param_227 = _e790;
let _e791 = dyLift_f((&param_225), (&param_226), (&param_227));
let _e793 = (_e791.x - _e785);
local_44 = _e793;
local_45 = _e790;
if (_e793 >= 0f) {
if (_e778 < 4i) {
phi_5970_ = (_e793 / max((_e793 - _e780), 0.0001f));
} else {
phi_5970_ = 0f;
}
let _e800 = phi_5970_;
phi_5971_ = mix(_e790, _e782, _e800);
break;
}
continue;
} else {
break;
}
continuing {
phi_5967_ = (_e778 - 1i);
let _e1336 = local_44;
phi_5969_ = _e1336;
let _e1339 = local_45;
phi_5968_ = _e1339;
}
}
let _e804 = phi_5971_;
param_228 = _e744;
param_229 = _e737;
param_230 = _e804;
let _e805 = dyLift_f((&param_228), (&param_229), (&param_230));
l = _e805;
let _e806 = g_1[0u];
let _e808 = g_1[1u];
param_231 = _e737;
param_232 = _e804;
let _e810 = dyLane_f((&param_231), (&param_232));
let _e811 = (((_e806 * _e804) / _e808) - _e810);
let _e813 = r_3[2u];
let _e815 = ((_e804 * 0.4f) + (_e813 * 7f));
let _e817 = l[0u];
let _e825 = (_e754 * (1f - (0.06f * abs(sin((3.1415927f * _e815))))));
let _e826 = -(_e689);
let _e827 = r_3[0u];
let _e831 = r_3[1u];
param_233 = _e689;
param_234 = _e826;
param_235 = (_e804 - _e831);
let _e833 = dyOff_f((&param_233), (&param_234), (&param_235));
let _e834 = (smoothstep(_e826, _e689, (_e804 - _e827)) * _e833);
param_236 = _e686;
param_237 = (_e685 * -0.7692308f);
param_238 = (abs(_e811) - _e825);
let _e838 = dyOff_f((&param_236), (&param_237), (&param_238));
let _e839 = (_e834 * _e838);
phi_6053_ = _e714;
phi_6046_ = _e716;
phi_6039_ = _e718;
phi_6032_ = _e720;
phi_6025_ = _e722;
phi_6018_ = _e724;
if ((_e839 > 0f) && (_e839 >= _e714)) {
let _e844 = l[0u];
let _e846 = l[1u];
phi_6053_ = _e839;
phi_6046_ = _e846;
phi_6039_ = _e804;
phi_6032_ = (_e811 / _e825);
phi_6025_ = _e737;
phi_6018_ = _e844;
}
let _e848 = phi_6053_;
let _e850 = phi_6046_;
let _e852 = phi_6039_;
let _e854 = phi_6032_;
let _e856 = phi_6025_;
let _e858 = phi_6018_;
let _e859 = (_e834 * (1f - smoothstep(0.02f, 0.12f, _e817)));
param_239 = (0.14f + _e686);
param_240 = 0f;
param_241 = abs(((_e811 + _e825) + 0.05f));
let _e864 = dyOff_f((&param_239), (&param_240), (&param_241));
phi_6015_ = _e726;
phi_6013_ = _e728;
if ((_e859 > 0.5f) && (_e686 < 0.045f)) {
if (_e811 < 0f) {
phi_5984_ = (-0.03f - _e825);
} else {
phi_5984_ = (_e825 + 0.03f);
}
let _e875 = phi_5984_;
let _e881 = vec2<f32>((_e811 - _e875), ((fract((_e815 + 0.5f)) - 0.5f) * 2.5f));
let _e882 = g_1[0u];
let _e883 = g_1[1u];
let _e886 = g_1[1u];
let _e889 = dyH;
param_242 = _e881;
param_243 = vec2<f32>(0f, 0f);
param_244 = ((vec2<f32>((_e882 - (0.5f * _e883)), _e886) * 0.27f) / vec2(_e889));
let _e892 = dySeg_f((&param_242), (&param_243), (&param_244));
let _e896 = dyCast[1u];
let _e899 = dyCast[0u];
let _e901 = dyCast[1u];
param_245 = _e881;
param_246 = vec2<f32>(0f, 0f);
param_247 = (vec2<f32>(((0.5f * _e896) - _e899), -(_e901)) * 0.25f);
let _e905 = dySeg_f((&param_245), (&param_246), (&param_247));
phi_6015_ = min(_e726, (_e905 - 0.03f));
phi_6013_ = min(_e728, (_e892 - 0.038f));
}
let _e909 = phi_6015_;
let _e911 = phi_6013_;
phi_6051_ = _e848;
phi_6044_ = _e850;
phi_6037_ = _e852;
phi_6030_ = _e854;
phi_6023_ = _e856;
phi_6016_ = _e858;
phi_6014_ = _e909;
phi_6012_ = _e911;
phi_6009_ = max(_e730, (_e859 * _e864));
phi_6002_ = max(_e732, ((_e766 * smoothstep(0.02f, 0.1f, _e747.x)) * smoothstep(0f, 0.2f, (_e769 - _e771))));
continue;
} else {
break;
}
continuing {
let _e913 = phi_6051_;
let _e915 = phi_6044_;
let _e917 = phi_6037_;
let _e919 = phi_6030_;
let _e921 = phi_6023_;
let _e923 = phi_6016_;
let _e925 = phi_6014_;
let _e927 = phi_6012_;
let _e929 = phi_6009_;
let _e931 = phi_6002_;
phi_5961_ = _e913;
phi_5959_ = _e915;
phi_5957_ = _e917;
phi_5955_ = _e919;
phi_5953_ = _e921;
phi_5951_ = _e923;
phi_5945_ = _e925;
phi_5944_ = _e927;
phi_5943_ = _e929;
phi_5942_ = _e931;
phi_5941_ = (_e734 + 1i);
}
}
let _e933 = g_1[0u];
let _e939 = g_1[0u];
let _e944 = g_1[1u];
let _e945 = (((48f + (5f * sin(((_e933 * 0.055f) + 0.6f)))) + (1.6f * sin((_e939 * 0.21f)))) - _e944);
param_248 = _e684;
param_249 = _e689;
let _e946 = dyGround_f((&param_248), (&param_249));
param_250 = (_e684 * 0.5f);
let _e948 = noise_f((&param_250));
let _e954 = dySunCol;
let _e956 = dySun[1u];
let _e959 = local_29;
let _e963 = dyAmb;
let _e966 = g_1[0u];
let _e968 = g_1[1u];
let _e972 = given.uTime;
param_251 = (vec2<f32>((_e966 * 0.5f), (_e968 * 0.9f)) + (sin((vec2<f32>(0.013f, 0.042f) * _e972)) * 6f));
let _e977 = noise_f((&param_251));
let _e978 = g_1[0u];
let _e980 = g_1[1u];
param_252 = (vec2<f32>((_e978 * 1.4f), (_e980 * 2.4f)) - vec2((8f * sin(((_e972 * 0.037f) + 1f)))));
let _e989 = noise_f((&param_252));
let _e991 = (_e977 + (0.6f * _e989));
let _e1002 = dySunCol;
let _e1004 = given.uHigh;
let _e1008 = given.uKeys;
let _e1013 = (*p_5)[0u];
let _e1017 = (mix(vec3<f32>(0.03f, 0.1f, 0.14f), (_e614 * vec3<f32>(0.7f, 0.85f, 1f)), vec3(clamp(((0.05f + (0.4f * _e991)) + (0.3f * smoothstep(0f, 40f, -(_e945)))), 0f, 1f))) + (((_e1002 * ((0.4f + (0.5f * _e1004)) + _e1008)) * smoothstep(0.95f, 1.5f, _e991)) * clamp((0.4f + _e1013), 0f, 1f)));
param_253 = 0f;
param_254 = (-0.25f - _e690);
param_255 = _e945;
let _e1019 = dyOff_f((&param_253), (&param_254), (&param_255));
let _e1021 = mix(((_e946 * mix(0.45f, 1f, smoothstep(-0.5f, 4.5f, (_e945 + (1.5f * _e948))))) * (((_e954 * _e956) * (1f - (0.95f * _e959))) + _e963)), _e1017, vec3(_e1019));
let _e1022 = (_e695 < 0f);
let _e1368 = local_46;
phi_5964_ = _e1368;
let _e1371 = local_47;
phi_5949_ = _e1371;
phi_5948_ = _e1021;
let _e1375 = local_48;
phi_5947_ = _e1375;
let _e1378 = local_49;
phi_5946_ = _e1378;
if _e1022 {
let _e1023 = g_1[1u];
let _e1028 = g_1[0u];
let _e1035 = (_e684 + (vec2<f32>(sin(((_e1023 * 0.7f) + (_e972 * 0.4f))), sin(((_e1028 * 0.9f) - (_e972 * 0.33f)))) * 0.5f));
param_256 = ((_e1035 * 0.9f) + (vec2<f32>(0.05f, 0.11f) * _e972));
let _e1039 = noise_f((&param_256));
param_257 = ((_e1035 * 1.4f) - vec2((_e972 * 0.09f)));
let _e1048 = noise_f((&param_257));
param_258 = (_e684 * 2.6f);
let _e1054 = noise_f((&param_258));
param_259 = _e684;
param_260 = _e689;
let _e1055 = dyGround_f((&param_259), (&param_260));
let _e1059 = dySunCol;
let _e1060 = dySun[1u];
param_261 = 0.5f;
param_262 = 0.1f;
param_263 = _e689;
let _e1066 = dyOff_f((&param_261), (&param_262), (&param_263));
let _e1070 = dyAmb;
let _e1075 = g_1[1u];
let _e1080 = max(-(_e695), 0f);
let _e1089 = local_30;
let _e1094 = local_31;
let _e1099 = local_32;
let _e1103 = local_33;
phi_5964_ = (_e1099 + (9f * step(0.5f, _e1080)));
phi_5949_ = (_e1094 * (1f - (0.7f * _e1080)));
phi_5948_ = mix(_e1021, mix(((_e1055 * mix(vec3<f32>(0.2f, 0.36f, 0.36f), vec3<f32>(0.4f, 0.5f, 0.42f), vec3(_e1054))) * (((_e1059 * _e1060) * (0.55f + ((1.3f * pow(clamp(((1f - abs(((2f * _e1039) - 1f))) * (1f - abs(((2f * _e1048) - 1f)))), 0f, 1f), 6f)) * _e1066))) + _e1070)), mix(_e1017, (_e614 * vec3<f32>(0.5f, 0.68f, 0.75f)), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(smoothstep(10f, 60f, _e1075))), vec3((clamp((1.6f * _e1080), 0f, 1f) * step(0f, _e945))));
phi_5947_ = (_e1103 + (9f * _e1080));
phi_5946_ = (_e1089 * (1f - _e1080));
}
let _e1106 = phi_5964_;
let _e1108 = phi_5949_;
let _e1110 = phi_5948_;
let _e1112 = phi_5947_;
let _e1114 = phi_5946_;
let _e1119 = (_e685 * -0.7692308f);
param_264 = _e686;
param_265 = _e1119;
param_266 = _e1112;
let _e1120 = dyOff_f((&param_264), (&param_265), (&param_266));
param_267 = 0.35f;
param_268 = 0.05f;
let _e1126 = local_34;
param_269 = _e1126;
let _e1127 = dyOff_f((&param_267), (&param_268), (&param_269));
let _e1130 = local_35;
param_270 = _e1130;
let _e1132 = local_36;
param_271 = _e1132;
let _e1134 = local_37;
param_272 = _e1134;
let _e1136 = local_38;
param_273 = _e1136;
let _e1138 = local_39;
param_274 = _e1138;
param_275 = (_e1108 * _e1127);
let _e1139 = dyCloth_f((&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275));
let _e1141 = local_40;
let _e1143 = local_41;
let _e1145 = local_42;
let _e1147 = mix((_e1110 * ((1f - ((0.6f * _e573) * _e1114)) * (1f - ((0.7f * _e573) * _e1120)))), _e1139, vec3<f32>(_e1141, _e1143, _e1145));
phi_5962_ = _e1147;
if _e1022 {
let _e1148 = g_1[1u];
let _e1149 = smoothstep(5f, 50f, _e1148);
param_276 = ((_e684 * vec2<f32>(0.8f, 6f)) - (vec2<f32>(0.1f, 0.4f) * _e972));
let _e1153 = noise_f((&param_276));
let _e1163 = max(-(_e695), 0f);
let _e1165 = local_43;
let _e1170 = dySunCol;
phi_5962_ = (mix(_e1147, ((_e1147 * vec3<f32>(0.68f, 0.88f, 0.9f)) + (_e1017 * (0.04f + (0.12f * _e1149)))), vec3((_e1165 * _e1163))) + (((((_e614 * 0.35f) + (_e1170 * ((0.12f + (0.3f * _e1004)) + (0.5f * _e1008)))) * _e1163) * smoothstep(1f, 1.4f, (_e991 + (0.3f * _e1153)))) * (0.05f + (0.3f * _e1149))));
}
let _e1184 = phi_5962_;
let _e1185 = dySunCol;
let _e1187 = dyAmb;
param_277 = _e686;
param_278 = _e1119;
param_279 = _e1106;
let _e1190 = dyOff_f((&param_277), (&param_278), (&param_279));
param_280 = -3f;
let _e1193 = dyReach_f((&param_280));
r_4 = _e1193;
let _e1195 = r_4[2u];
let _e1197 = ((_e712 * _e1195) * 1.05f);
let _e1198 = g_1[0u];
param_281 = -3f;
let _e1200 = r_4[0u];
param_282 = _e1200;
let _e1201 = dyLane_f((&param_281), (&param_282));
let _e1203 = g_1[1u];
let _e1204 = r_4[0u];
let _e1206 = dyH;
let _e1208 = g_1[1u];
let _e1211 = vec2<f32>((_e1198 - _e1201), ((((_e1203 - _e1204) * _e1206) / _e1208) - 0.3f));
bq = _e1211;
let _e1214 = bq[0u];
param_283 = 0.1f;
param_284 = -0.1f;
param_285 = ((abs((_e1214 + 0.5f)) - _e1197) - 0.3f);
let _e1219 = dyOff_f((&param_283), (&param_284), (&param_285));
let _e1222 = bq[1u];
param_286 = 0.1f;
param_287 = -0.1f;
param_288 = (abs((_e1222 + 0.36f)) - 0.15f);
let _e1227 = dyOff_f((&param_286), (&param_287), (&param_288));
let _e1231 = bq[1u];
param_289 = -3f;
let _e1233 = dyKindOf_f((&param_289));
param_290 = _e1233;
let _e1234 = dyDye_f((&param_290));
let _e1237 = given.uCue;
let _e1241 = dySunCol;
param_291 = (_e1211 * 3f);
let _e1250 = noise_f((&param_291));
let _e1257 = dyAmb;
let _e1261 = bq[0u];
let _e1264 = bq[1u];
let _e1266 = length(vec2<f32>(((_e1261 - _e1197) * 2.2f), _e1264));
let _e1267 = (_e1266 * 3.3333333f);
let _e1273 = dySunCol;
param_292 = 1.05f;
param_293 = 0.95f;
param_294 = _e1267;
let _e1276 = dyOff_f((&param_292), (&param_293), (&param_294));
let _e1279 = bq[0u];
let _e1282 = bq[1u];
let _e1286 = (_e1267 - 1f);
param_295 = _e686;
param_296 = _e1119;
param_297 = min(max((abs(_e1279) - _e1197), (abs(_e1282) - 0.3f)), (_e1286 * 0.15f));
let _e1290 = dyOff_f((&param_295), (&param_296), (&param_297));
let _e1295 = sin(((_e972 * 0.035f) + 0.6f));
let _e1297 = (17.5f + (1.6f * _e1295));
if (_e695 > 0f) {
param_298 = -4.5f;
param_299 = _e1297;
let _e1301 = dyLane_f((&param_298), (&param_299));
phi_5965_ = mix(((0.5f * _e1297) - 14.1f), _e1301, _e696);
} else {
phi_5965_ = ((0.5f * _e1297) - 14.1f);
}
let _e1306 = phi_5965_;
param_300 = 4i;
let _e1310 = dyDye_f((&param_300));
param_301 = mix((mix(_e1184, (vec3<f32>(0.12f, 0.065f, 0.035f) * ((_e1185 * 0.6f) + _e1187)), vec3(_e1190)) * (1f - (((0.75f * _e573) * _e1219) * _e1227))), mix((((_e1234 + vec3<f32>(0.01f, 0.01f, 0.01f)) * (1f + (1.2f * _e1237))) * (((_e1241 * (0.2f + (0.6f * clamp((0.4f + (_e1231 * 2f)), 0f, 1f)))) * (0.88f + (0.12f * sin(((_e1231 * 50f) + (2f * _e1250)))))) + (_e1257 * 0.8f))), (((vec3<f32>(0.5f, 0.42f, 0.3f) + vec3((0.2f * sin((_e1266 * 66.666664f))))) * _e1273) * 0.5f), vec3(_e1276)), vec3(_e1290));
let _e1312 = (*p_5);
param_302 = _e1312;
param_303 = vec2<f32>(_e1306, _e1297);
param_304 = 0f;
param_305 = sin((_e1295 * 8f));
param_306 = vec3<f32>(0.75f, 0.7f, 0.62f);
param_307 = (_e1310 + vec3<f32>(0.04f, 0.04f, 0.04f));
param_308 = 1f;
param_309 = _e573;
dyStand_f((&param_301), (&param_302), (&param_303), (&param_304), (&param_305), (&param_306), (&param_307), (&param_308), (&param_309));
let _e1313 = param_301;
let _e1314 = (*p_5)[0u];
let _e1315 = (*p_5)[1u];
param_310 = (_e1313 * mix(0.84f, 1.06f, smoothstep(-0.9f, 0.7f, (_e1314 + (0.3f * _e1315)))));
let _e1321 = dyShown_f((&param_310));
return _e1321;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_311: vec2<f32>;
var param_312: vec2<f32>;
var phi_6294_: vec3<f32>;
let _e452 = given.uVar;
if (_e452 < 0.5f) {
let _e454 = (*p_6);
param_311 = _e454;
let _e455 = dySand_f((&param_311));
phi_6294_ = _e455;
} else {
let _e456 = (*p_6);
param_312 = _e456;
let _e457 = dyYard_f((&param_312));
phi_6294_ = _e457;
}
let _e459 = phi_6294_;
return _e459;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_313: f32;
var phi_6295_: f32;
let _e452 = given.uStand[0u];
param_313 = _e452;
let _e453 = rot_f((&param_313));
let _e454 = (*p_7);
(*p_7) = (_e453 * _e454);
let _e458 = given.uBend[0u];
if (_e458 > 1.5f) {
let _e460 = (6.2831855f / _e458);
let _e461 = (*p_7);
let _e462 = length(_e461);
if (_e462 > 0.00001f) {
let _e465 = (*p_7)[1u];
let _e467 = (*p_7)[0u];
phi_6295_ = atan2(_e465, _e467);
} else {
phi_6295_ = 0f;
}
let _e470 = phi_6295_;
let _e477 = abs(((_e470 - (floor((_e470 / _e460)) * _e460)) - (3.1415927f / _e458)));
(*p_7) = (vec2<f32>(cos(_e477), sin(_e477)) * _e462);
}
let _e484 = given.uBend[1u];
let _e486 = (*p_7);
let _e487 = (*p_7);
let _e492 = (*p_7);
(*p_7) = (_e492 * max(0.2f, (1f + ((0.55f * _e484) * dot(_e486, _e487)))));
let _e496 = given.uBend[2u];
let _e499 = (*p_7)[1u];
let _e502 = given.uTime;
let _e506 = (*p_7)[1u];
let _e514 = (*p_7)[0u];
let _e519 = (*p_7)[0u];
let _e528 = (*p_7);
(*p_7) = (_e528 + (vec2<f32>((sin(((_e499 * 9f) + (_e502 * 0.53f))) + (0.6f * sin(((_e506 * 21f) - (_e502 * 0.71f))))), (sin(((_e514 * 8f) - (_e502 * 0.47f))) + (0.6f * sin(((_e519 * 19f) + (_e502 * 0.67f)))))) * (0.02f * _e496)));
let _e530 = (*p_7);
let _e533 = given.uStand[3u];
let _e537 = given.uStand;
return ((_e530 / vec2(_e533)) + _e537.yz);
}
fn main_1() {
var param_314: vec2<f32>;
var param_315: vec2<f32>;
var param_316: vec3<f32>;
var param_317: vec2<f32>;
var param_318: vec3<f32>;
var param_319: f32;
var param_320: vec3<f32>;
var param_321: vec2<f32>;
var phi_5900_: vec2<f32>;
var phi_5901_: vec3<f32>;
let _e457 = gl_FragCoord_1[0u];
let _e460 = given.uRes[1u];
let _e462 = gl_FragCoord_1[1u];
let _e464 = gl_FragCoord_1;
let _e469 = vec4<f32>(_e457, (_e460 - _e462), _e464.z, _e464.w).xy;
let _e471 = given.uRes;
let _e475 = ((_e469 - (_e471 * 0.5f)) / vec2(_e460));
let _e477 = given.uSize;
let _e480 = (_e475 / vec2((0.5f + _e477)));
let _e482 = given.uWorld;
let _e483 = (_e482 > 0.5f);
phi_5900_ = _e480;
if _e483 {
param_314 = _e480;
let _e484 = worldStand_f((&param_314));
phi_5900_ = _e484;
}
let _e486 = phi_5900_;
param_315 = _e486;
let _e487 = render_f((&param_315));
let _e488 = max(_e487, vec3<f32>(0f, 0f, 0f));
phi_5901_ = _e488;
if _e483 {
param_316 = _e488;
param_317 = _e475;
let _e489 = worldColour_f((&param_316), (&param_317));
phi_5901_ = _e489;
}
let _e491 = phi_5901_;
param_318 = _e491;
let _e493 = given.uHue;
param_319 = _e493;
let _e494 = hueShift_f((&param_318), (&param_319));
param_320 = _e494;
let _e495 = grade_f((&param_320));
let _e497 = given.uTime;
param_321 = (_e469 + vec2((fract(_e497) * 91.7f)));
let _e502 = hash21_f((&param_321));
let _e507 = clamp((_e495 + vec3(((_e502 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e507.x, _e507.y, _e507.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
