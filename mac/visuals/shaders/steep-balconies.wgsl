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
var<private> sbSd: f32;
var<private> sbK: f32;
var<private> sbW: f32;
var<private> sbD: f32;
var<private> sbR: f32;
var<private> sbE: f32;
var<private> sbH: vec2<f32>;
var<private> sbB2_: bool;
var<private> sbL: vec3<f32>;
var<private> sbPen: f32;
var<private> sbA: vec2<f32>;
var<private> sbGrey: f32;
var<private> sbSnow: f32;
var<private> sbNgt: f32;
var<private> sbBnc: vec3<f32>;
var<private> sbSun: vec3<f32>;
var<private> sbAmb: vec3<f32>;
var<private> sbPx: f32;
var<private> sbO: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e454 = (*p);
(*p) = fract((_e454 * vec2<f32>(105.354f, 406.228f)));
let _e457 = (*p);
let _e458 = (*p);
let _e461 = (*p);
(*p) = (_e461 + vec2(dot(_e457, (_e458 + vec2<f32>(47.04f, 47.04f)))));
let _e465 = (*p)[0u];
let _e467 = (*p)[1u];
return fract((_e465 * _e467));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e454 = (*c);
let _e462 = (*c)[2u];
let _e466 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e454.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e466)) * _e462);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e456 = (*c_1);
let _e461 = (*c_1);
let _e467 = (*c_1)[2u];
let _e469 = (*c_1)[1u];
let _e472 = mix(vec4<f32>(_e456.z, _e456.y, -1f, 0.6666667f), vec4<f32>(_e461.y, _e461.z, 0f, -0.33333334f), vec4(step(_e467, _e469)));
q = _e472;
let _e475 = (*c_1)[0u];
let _e480 = (*c_1)[0u];
let _e485 = q[0u];
let _e486 = (*c_1)[0u];
r = mix(vec4<f32>(_e472.x, _e472.y, _e472.w, _e475), vec4<f32>(_e480, _e472.y, _e472.z, _e472.x), vec4(step(_e485, _e486)));
let _e491 = r[0u];
let _e493 = r[3u];
let _e495 = r[1u];
let _e497 = (_e491 - min(_e493, _e495));
let _e499 = r[2u];
let _e500 = r[3u];
let _e501 = r[1u];
let _e508 = r[0u];
let _e511 = r[0u];
return vec3<f32>(abs((_e499 + ((_e500 - _e501) / ((6f * _e497) + 0.000001f)))), (_e497 / (_e508 + 0.000001f)), _e511);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6406_: bool;
let _e458 = given.uCalm;
let _e459 = (_e458 <= 0f);
phi_6406_ = _e459;
if _e459 {
let _e461 = given.uPull;
phi_6406_ = (_e461 <= 0f);
}
let _e464 = phi_6406_;
if _e464 {
let _e465 = (*c_2);
return _e465;
}
let _e466 = (*c_2);
param = _e466;
let _e467 = gradeToHsv_f((&param));
h = _e467;
let _e469 = given.uArcMid;
let _e471 = given.uArcWide;
let _e473 = h[0u];
let _e481 = h[1u];
let _e484 = h[2u];
param_1 = vec3<f32>(fract((_e469 + (_e471 * sin((6.2831855f * (_e473 - 0.32f)))))), (_e481 * 0.9f), _e484);
let _e486 = gradeToRgb_f((&param_1));
let _e487 = (*c_2);
let _e489 = given.uPull;
(*c_2) = mix(_e487, _e486, vec3(_e489));
let _e492 = (*c_2);
let _e494 = (*c_2);
(*c_2) = mix(_e494, vec3(dot(_e492, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e458));
let _e498 = min(_e458, 0.5f);
let _e499 = (*c_2);
return ((_e499 * (1f - (0.2f * _e498))) + vec3((0.024f * _e498)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e455 = (*turn);
let _e456 = (_e455 * 6.2831855f);
let _e457 = cos(_e456);
let _e458 = (*c_3);
let _e460 = (*c_3);
let _e465 = (*c_3);
return (((_e458 * _e457) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e460) * sin(_e456))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e465)) * (1f - _e457)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e454 = (*c_4);
return dot(_e454, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6948_: f32;
var phi_6949_: vec3<f32>;
var phi_6950_: f32;
let _e458 = (*c_5);
let _e462 = given.uTouch[0u];
(*c_5) = (min(_e458, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e462)));
let _e466 = (*c_5);
let _e469 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e466, vec3((1f + (select(1.1f, 0.7f, (_e469 < 0f)) * _e469)))), vec3<f32>(0f, 0f, 0f));
let _e477 = (*c_5);
param_2 = _e477;
let _e478 = worldLight_f((&param_2));
let _e481 = given.uTouch[3u];
phi_6948_ = _e478;
if (_e481 > 0f) {
let _e483 = (*c_5);
(*c_5) = max((_e483 + vec3((_e481 * (1f - (2f * min(_e478, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e491 = (*c_5);
param_3 = _e491;
let _e492 = worldLight_f((&param_3));
phi_6948_ = _e492;
}
let _e494 = phi_6948_;
let _e496 = given.uToned;
if (_e496 > 0f) {
let _e498 = clamp(_e494, 0f, 1f);
if (_e498 < 0.5f) {
let _e502 = given.uTones[0i];
let _e505 = given.uTones[1i];
phi_6949_ = mix(_e502, _e505, vec3(smoothstep(0f, 0.5f, _e498)));
} else {
let _e511 = given.uTones[1i];
let _e514 = given.uTones[2i];
phi_6949_ = mix(_e511, _e514, vec3(smoothstep(0.5f, 1f, _e498)));
}
let _e519 = phi_6949_;
let _e520 = (*c_5);
(*c_5) = mix(_e520, _e519, vec3(_e496));
}
let _e523 = (*c_5);
param_4 = _e523;
let _e524 = worldLight_f((&param_4));
let _e526 = (*c_5);
let _e529 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e524), _e526, vec3((1f + (select(1.2f, 1f, (_e529 < 0f)) * _e529)))), vec3<f32>(0f, 0f, 0f));
let _e539 = given.uMist[3u];
if (_e539 > 0f) {
let _e542 = (*p_1)[1u];
let _e544 = clamp((0.5f + _e542), 0f, 1f);
let _e546 = given.uMistFrom;
if (_e546 < 0f) {
phi_6950_ = mix(1f, (1f - _e544), -(_e546));
} else {
phi_6950_ = mix(1f, _e544, _e546);
}
let _e553 = phi_6950_;
let _e554 = (*c_5);
let _e556 = given.uMist;
(*c_5) = mix(_e554, _e556.xyz, vec3(clamp((_e539 * mix(1f, (1.4f * _e553), abs(_e546))), 0f, 1f)));
}
let _e565 = (*c_5);
let _e567 = given.uEdge;
let _e568 = (*p_1);
return (_e565 * (1f - (_e567 * smoothstep(0.3f, 1.05f, length((_e568 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e454 = (*light);
(*light) = max(_e454, vec3<f32>(0f, 0f, 0f));
let _e456 = (*light);
let _e457 = (*light);
let _e461 = (*light);
(*light) = ((_e456 * (vec3<f32>(1f, 1f, 1f) + (_e457 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e461));
let _e464 = (*light);
return pow(_e464, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn sbT_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e456 = (*x);
let _e457 = (*a);
let _e459 = (*b);
let _e460 = (*a);
(*x) = clamp(((_e456 - _e457) / (_e459 - _e460)), 0f, 1f);
let _e464 = (*x);
let _e465 = (*x);
let _e467 = (*x);
return ((_e464 * _e465) * (3f - (2f * _e467)));
}
fn sbIn_f(px: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e455 = (*d);
let _e456 = (*px);
return clamp((0.5f - (_e455 / _e456)), 0f, 1f);
}
fn sbWv_f(x_1: ptr<function, f32>) -> f32 {
let _e454 = (*x_1);
(*x_1) = ((abs((fract(_e454) - 0.5f)) * 4f) - 1f);
let _e460 = (*x_1);
let _e461 = (*x_1);
let _e463 = (*x_1);
return (_e460 * (1.5f - ((0.5f * _e461) * _e463)));
}
fn sbWash_f(col: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, tMax: ptr<function, f32>) -> vec3<f32> {
var c_6: vec4<f32>;
var at: vec3<f32>;
var q_1: vec3<f32>;
var param_5: f32;
var param_6: vec2<f32>;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_6643_: f32;
var phi_6637_: f32;
var phi_6629_: i32;
var phi_6647_: f32;
var phi_6648_: f32;
var phi_6649_: f32;
var phi_6651_: f32;
var phi_6650_: f32;
var phi_6669_: f32;
var phi_6630_: f32;
var phi_6631_: f32;
var phi_6632_: f32;
var phi_6633_: vec3<f32>;
var phi_6634_: vec3<f32>;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e476 = sbA[0u];
let _e478 = (1f - _e476);
let _e480 = sbA[1u];
let _e481 = (_e480 - 1f);
let _e484 = given.uOwn[4i];
let _e488 = (0.62f + (select(1.2f, 0.75f, (_e484 < 0f)) * _e484));
let _e491 = (1f + (0.6f * max(_e484, 0f)));
c_6 = vec4<f32>(0f, 0f, 0f, 0f);
at = vec3<f32>(0f, 0f, 0f);
phi_6643_ = 0f;
phi_6637_ = 0f;
phi_6629_ = 4i;
loop {
let _e493 = phi_6643_;
let _e495 = phi_6637_;
let _e497 = phi_6629_;
local = _e495;
local_1 = _e495;
local_2 = _e495;
local_3 = _e493;
local_4 = _e493;
local_5 = _e493;
if (_e497 >= 0i) {
let _e499 = f32(_e497);
let _e502 = fract(((_e499 * 0.618f) + 0.21f));
let _e503 = sbB2_;
if _e503 {
if (_e497 < 3i) {
phi_6647_ = (-12f + (2.6f * _e499));
} else {
phi_6647_ = ((3f * _e499) + 2.5f);
}
let _e510 = phi_6647_;
phi_6648_ = _e510;
} else {
phi_6648_ = (3.4f + (2.5f * _e499));
}
let _e514 = phi_6648_;
let _e515 = sbB2_;
if _e515 {
phi_6649_ = (9f + (5f * _e502));
} else {
phi_6649_ = ((11.5f + (1.3f * _e499)) + (4f * (_e502 - 0.5f)));
}
let _e524 = phi_6649_;
let _e526 = (*d_1)[2u];
let _e527 = (_e514 / _e526);
let _e528 = sbPx;
let _e530 = (_e528 * abs(_e527));
let _e531 = sbO;
let _e532 = (*d_1);
let _e534 = (_e531 + (_e532 * _e527));
q_1 = _e534;
let _e536 = q_1[0u];
let _e541 = ((((2f * _e536) - _e478) - _e481) / (_e481 - _e478));
let _e547 = q_1[1u];
let _e548 = ((_e524 - (0.5f * (1f - (_e541 * _e541)))) - _e547);
let _e550 = (*tMax);
let _e555 = ((step(0f, _e527) * step(_e527, _e550)) * step(abs(_e541), 1f));
let _e556 = q_1[0u];
let _e558 = given.uTexture;
let _e563 = given.uTime;
let _e567 = q_1[0u];
param_5 = (((_e563 * 0.11f) + (_e499 * 0.37f)) + (_e567 * 0.1f));
let _e570 = sbWv_f((&param_5));
let _e572 = (_e556 + ((_e548 * (0.05f + (0.2f * _e558))) * _e570));
let _e574 = floor((_e572 * 0.952381f));
param_6 = vec2<f32>(_e574, ((_e499 * 3f) + 1f));
let _e578 = hash21_f((&param_6));
let _e580 = fract((_e578 * 13.7f));
let _e583 = (_e572 - ((_e574 + 0.5f) * 1.05f));
let _e588 = fract((_e578 * 5.9f));
let _e589 = abs(_e583);
let _e594 = (0.5f * ((0.7f + (0.75f * _e580)) * _e491));
let _e604 = max(((_e589 - (0.3f * _e491)) - (0.1f * _e588)), ((abs((_e548 - _e594)) - _e594) - (0.04f * sin(((_e583 * 6f) + (_e578 * 25f))))));
if (_e588 > 0.7f) {
phi_6650_ = max(_e604, min((0.06f - _e589), (_e548 - 0.35f)));
} else {
phi_6651_ = _e604;
if (_e588 > 0.45f) {
phi_6651_ = max((_e589 - select(0.26f, 0.44f, (_e548 < 0.3f))), (abs((_e548 - 0.4f)) - 0.4f));
}
let _e619 = phi_6651_;
phi_6650_ = _e619;
}
let _e621 = phi_6650_;
param_7 = _e530;
param_8 = _e621;
let _e622 = sbIn_f((&param_7), (&param_8));
param_9 = 0f;
param_10 = 0.12f;
param_11 = (_e488 - (0.95f * fract(((_e578 * 3.1f) + 0.2f))));
let _e629 = sbT_f((&param_9), (&param_10), (&param_11));
let _e630 = ((_e555 * _e622) * _e629);
let _e631 = (1f - _e630);
param_12 = _e530;
param_13 = (abs(_e548) - 0.012f);
let _e635 = sbIn_f((&param_12), (&param_13));
param_14 = 0f;
param_15 = 0.12f;
param_16 = (_e488 - (0.5f * fract((_e502 * 7f))));
let _e644 = sbT_f((&param_14), (&param_15), (&param_16));
let _e646 = max((_e493 * _e631), (((_e555 * _e635) * clamp((0.03f / _e530), 0f, 1f)) * _e644));
local_7 = max(_e495, _e630);
phi_6669_ = _e646;
if (_e630 > 0.3f) {
c_6 = vec4<f32>(_e578, _e583, _e548, _e580);
at = _e534;
phi_6669_ = (_e646 * _e631);
}
let _e652 = phi_6669_;
local_6 = _e652;
continue;
} else {
break;
}
continuing {
let _e766 = local_6;
phi_6643_ = _e766;
let _e769 = local_7;
phi_6637_ = _e769;
phi_6629_ = (_e497 - 1i);
}
}
let _e655 = c_6[0u];
let _e657 = fract((_e655 * 91.3f));
let _e659 = c_6[3u];
let _e662 = min(floor((_e659 * 4f)), 3f);
if (_e662 < 1f) {
let _e665 = given.uDrone;
phi_6632_ = _e665;
} else {
if (_e662 < 2f) {
let _e668 = given.uPad;
phi_6631_ = _e668;
} else {
if (_e662 < 3f) {
let _e671 = given.uTexture;
phi_6630_ = _e671;
} else {
let _e673 = given.uPhrase;
phi_6630_ = _e673;
}
let _e675 = phi_6630_;
phi_6631_ = _e675;
}
let _e677 = phi_6631_;
phi_6632_ = _e677;
}
let _e679 = phi_6632_;
if (_e657 < 0.45f) {
phi_6634_ = vec3<f32>(0.9f, 0.88f, 0.82f);
} else {
if (_e657 < 0.65f) {
phi_6633_ = vec3<f32>(0.35f, 0.5f, 0.68f);
} else {
phi_6633_ = select(vec3<f32>(0.75f, 0.45f, 0.42f), vec3<f32>(0.85f, 0.62f, 0.22f), vec3((_e657 < 0.85f)));
}
let _e686 = phi_6633_;
phi_6634_ = _e686;
}
let _e688 = phi_6634_;
let _e692 = given.uKind[i32(_e662)];
let _e703 = at[1u];
let _e705 = sbL[1u];
let _e707 = sbL[0u];
let _e709 = sbA[1u];
let _e711 = at[0u];
let _e716 = sbH[1u];
param_17 = -0.4f;
param_18 = 0.4f;
param_19 = (((_e703 + ((_e705 / _e707) * (_e709 - _e711))) - (_e716 * 3.1f)) - 0.5f);
let _e720 = sbT_f((&param_17), (&param_18), (&param_19));
let _e722 = c_6[1u];
let _e724 = c_6[0u];
let _e728 = c_6[2u];
param_20 = (((_e722 * 2.1f) + (_e724 * 5f)) + (_e728 * 0.2f));
let _e731 = sbWv_f((&param_20));
let _e734 = sbSun;
let _e737 = sbAmb;
let _e738 = sbB2_;
let _e742 = sbBnc;
let _e747 = (*col);
let _e749 = local;
let _e751 = local_1;
let _e753 = local_2;
let _e757 = local_3;
let _e759 = local_4;
let _e761 = local_5;
return mix(mix(_e747, (mix(_e688, ((_e692 * 0.85f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(mix((0.5f * _e679), (0.15f + (0.75f * _e679)), step(0.45f, _e657)))) * (((((_e734 * _e720) * 0.55f) + (_e737 * select(1.6f, 0.9f, _e738))) + (_e742 * 0.5f)) * (0.85f + (0.15f * _e731)))), vec3<f32>(_e749, _e751, _e753)), vec3<f32>(0.05f, 0.05f, 0.05f), vec3<f32>(_e757, _e759, _e761));
}
fn sbLit_f(lit: ptr<function, f32>, nl: ptr<function, f32>, up: ptr<function, f32>, ao: ptr<function, f32>) -> vec3<f32> {
let _e457 = sbBnc;
let _e458 = sbSd;
let _e462 = (*up);
let _e467 = (*up);
let _e471 = sbSun;
let _e472 = (*lit);
let _e474 = (*nl);
let _e476 = sbAmb;
let _e477 = (*up);
let _e482 = (*ao);
return (((_e471 * _e472) * _e474) + (((_e476 * (0.6f + (0.4f * _e477))) + (((_e457 * select(1f, 0.35f, (_e458 < 0f))) * (1f - (0.6f * max(_e462, 0f)))) * select(1f, 1.3f, (_e467 < 0f)))) * _e482));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_292_: bool;
var phi_299_: bool;
var phi_306_: bool;
let _e455 = (*uv)[0u];
let _e456 = (_e455 < 0f);
phi_292_ = _e456;
if !(_e456) {
let _e458 = (*uv)[0u];
phi_292_ = (_e458 > 1f);
}
let _e461 = phi_292_;
phi_299_ = _e461;
if !(_e461) {
let _e464 = (*uv)[1u];
phi_299_ = (_e464 < 0f);
}
let _e467 = phi_299_;
phi_306_ = _e467;
if !(_e467) {
let _e470 = (*uv)[1u];
phi_306_ = (_e470 > 1f);
}
let _e473 = phi_306_;
if _e473 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e474 = (*uv);
let _e475 = textureSample(uMapT, uMapS, _e474);
return _e475;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
let _e459 = (*p_2);
let _e460 = floor(_e459);
let _e461 = (*p_2);
let _e462 = fract(_e461);
f = ((_e462 * _e462) * (vec2<f32>(3f, 3f) - (_e462 * 2f)));
param_21 = _e460;
let _e467 = hash21_f((&param_21));
param_22 = (_e460 + vec2<f32>(1f, 0f));
let _e469 = hash21_f((&param_22));
let _e471 = f[0u];
param_23 = (_e460 + vec2<f32>(0f, 1f));
let _e474 = hash21_f((&param_23));
param_24 = (_e460 + vec2<f32>(1f, 1f));
let _e476 = hash21_f((&param_24));
let _e477 = f[0u];
let _e480 = f[1u];
return mix(mix(_e467, _e469, _e471), mix(_e474, _e476, _e477), _e480);
}
fn sbWall_f(bay: ptr<function, f32>, z: ptr<function, f32>, y: ptr<function, f32>) -> vec3<f32> {
var k: vec3<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var phi_6594_: vec3<f32>;
var phi_6595_: vec3<f32>;
var phi_6596_: vec3<f32>;
var phi_6597_: vec3<f32>;
var phi_6598_: f32;
var phi_6600_: vec3<f32>;
let _e459 = (*bay);
let _e462 = floor(((_e459 + 1f) * 0.33333334f));
let _e464 = sbSd;
let _e468 = fract((((_e462 * 0.618f) + (_e464 * 0.31f)) + 0.2f));
let _e469 = sbSd;
if (_e469 < 0f) {
phi_6595_ = mix(vec3<f32>(0.86f, 0.5f, 0.24f), vec3<f32>(0.9f, 0.67f, 0.4f), vec3(_e468));
} else {
let _e473 = sbSd;
if (_e473 > 1.5f) {
phi_6594_ = vec3<f32>(0.8f, 0.5f, 0.4f);
} else {
phi_6594_ = mix(vec3<f32>(0.24f, 0.42f, 0.68f), vec3<f32>(0.36f, 0.53f, 0.7f), vec3(_e468));
}
let _e478 = phi_6594_;
phi_6595_ = _e478;
}
let _e480 = phi_6595_;
let _e481 = vec3(_e468);
let _e483 = sbSd;
if (_e483 < 0f) {
phi_6596_ = vec3<f32>(0.85f, 0.83f, 0.78f);
} else {
phi_6596_ = vec3<f32>(0.7225f, 0.7636f, 0.78f);
}
let _e486 = phi_6596_;
let _e489 = given.uOwn[1i];
let _e494 = sbSd;
if (_e494 < 0f) {
phi_6597_ = mix(vec3<f32>(0.6f, 0.14f, 0.09f), vec3<f32>(0.66f, 0.24f, 0.1f), _e481);
} else {
phi_6597_ = mix(vec3<f32>(0.1f, 0.27f, 0.25f), vec3<f32>(0.15f, 0.3f, 0.36f), _e481);
}
let _e498 = phi_6597_;
let _e501 = mix(mix(_e480, _e486, vec3(max(-(_e489), 0f))), _e498, vec3(max(_e489, 0f)));
let _e504 = given.uOwn[7i];
phi_6600_ = _e501;
if (_e504 > 0f) {
let _e507 = sbSd;
if (_e507 < 0f) {
phi_6598_ = 1f;
} else {
let _e509 = sbSd;
phi_6598_ = select(0f, 3f, (_e509 > 1.5f));
}
let _e513 = phi_6598_;
let _e514 = ((_e462 * 2f) + _e513);
let _e522 = given.uKind[i32((_e514 - (floor((_e514 / 5f)) * 5f)))];
k = _e522;
let _e524 = k[0u];
let _e526 = k[1u];
let _e529 = k[2u];
let _e533 = (_e522 * (0.7f / max(max(_e524, _e526), max(_e529, 0.2f))));
k = _e533;
phi_6600_ = mix(_e501, (((_e533 * _e533) * 1.1f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((0.92f * _e504)));
}
let _e541 = phi_6600_;
let _e542 = (*z);
let _e544 = (*y);
param_25 = (vec2<f32>((_e542 * 0.7f), (_e544 * 0.16f)) + vec2((_e462 * 7f)));
let _e550 = noise_f((&param_25));
let _e553 = (*z);
let _e554 = (*y);
param_26 = (vec2<f32>(_e553, _e554) * 2.3f);
let _e557 = noise_f((&param_26));
return (_e541 * ((0.82f + (0.24f * _e550)) + (0.12f * _e557)));
}
fn sbUnit_f(id: ptr<function, vec2<f32>>) {
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var phi_6580_: f32;
var phi_6581_: f32;
var phi_590_: bool;
var phi_596_: bool;
var phi_611_: bool;
var phi_6587_: f32;
var phi_6588_: f32;
let _e457 = (*id)[0u];
let _e460 = sbSd;
param_27 = vec2<f32>(((_e457 * 1.37f) + 3.1f), (_e460 * 11.3f));
let _e463 = hash21_f((&param_27));
let _e464 = (*id);
let _e466 = sbSd;
param_28 = ((_e464 * vec2<f32>(0.71f, 1.13f)) + vec2((_e466 * 5.7f)));
let _e470 = hash21_f((&param_28));
if (_e463 < 0.45f) {
phi_6580_ = 0f;
} else {
phi_6580_ = select(2f, 1f, (_e463 < 0.78f));
}
let _e475 = phi_6580_;
sbK = _e475;
if (_e470 > 0.8f) {
let _e477 = sbK;
let _e478 = (_e477 + 1f);
sbK = (_e478 - (floor((_e478 / 3f)) * 3f));
}
let _e484 = fract((_e470 * 7.31f));
let _e486 = fract((_e463 * 9.7f));
let _e489 = given.uOwn[2i];
sbW = ((1.25f + (0.6f * _e486)) - (0.2f * _e484));
sbD = clamp((mix(0.95f, 1.35f, _e486) + (0.22f * _e489)), 0.7f, 1.55f);
let _e505 = (1f - clamp((((0.35f + (0.9f * _e486)) - (0.3f * _e484)) + (0.9f * _e489)), 0f, 1f));
let _e506 = (_e505 * _e505);
let _e507 = sbW;
let _e509 = sbD;
sbR = mix(max((_e507 * 0.98f), (_e509 * 0.8f)), 14f, (_e506 * _e506));
let _e516 = (*id)[1u];
let _e519 = (*id)[1u];
let _e520 = sbSd;
if (_e520 < 0f) {
let _e523 = sbH[0u];
phi_6581_ = _e523;
} else {
let _e525 = sbH[1u];
phi_6581_ = _e525;
}
let _e527 = phi_6581_;
sbE = ((step(0.16f, _e470) * step(0.5f, _e516)) * step(_e519, (_e527 - 0.5f)));
let _e531 = sbSd;
let _e532 = (_e531 < 0f);
phi_590_ = _e532;
if _e532 {
let _e533 = (*id)[0u];
phi_590_ = (_e533 == 1f);
}
let _e536 = phi_590_;
phi_596_ = _e536;
if _e536 {
let _e537 = (*id)[1u];
phi_596_ = (_e537 == 4f);
}
let _e540 = phi_596_;
if _e540 {
sbK = 0f;
sbE = 1f;
}
let _e541 = sbB2_;
let _e542 = sbSd;
let _e544 = (_e541 && (_e542 < 0f));
phi_611_ = _e544;
if _e544 {
let _e545 = (*id)[0u];
phi_611_ = (abs(_e545) < 1.5f);
}
let _e549 = phi_611_;
if _e549 {
sbK = 0f;
let _e550 = (*id)[1u];
let _e552 = (*id)[1u];
let _e554 = sbH[0u];
sbE = (step(0.5f, _e550) * step(_e552, (_e554 - 0.5f)));
let _e559 = (*id)[0u];
sbW = (1.62f + ((0.25f * _e484) * abs(_e559)));
sbD = (1.3f + (0.2f * _e489));
let _e566 = clamp(-(_e489), 0f, 1f);
sbR = mix(1.64f, 14f, (((_e566 * _e566) * _e566) + (0.015f * _e486)));
}
let _e574 = given.uOwn[7i];
if (_e574 < 0f) {
let _e578 = sbW;
sbW = (_e578 * (1f + (0.42f * _e574)));
let _e582 = sbD;
sbD = (_e582 * (1f + (0.3f * _e574)));
let _e584 = sbR;
let _e585 = sbW;
let _e587 = sbD;
let _e591 = sbR;
sbR = mix(_e584, max((_e585 * 0.98f), (_e587 * 0.8f)), ((-0.8f * _e574) * step(_e591, 5f)));
let _e595 = sbE;
let _e597 = (*id)[1u];
let _e600 = (*id)[1u];
let _e601 = sbSd;
if (_e601 < 0f) {
let _e604 = sbH[0u];
phi_6587_ = _e604;
} else {
let _e606 = sbH[1u];
phi_6587_ = _e606;
}
let _e608 = phi_6587_;
sbE = max(_e595, (((step(_e574, -0.4f) * step(0.5f, _e597)) * step(_e600, (_e608 - 0.5f))) * step(0.06f, _e470)));
}
if (_e574 > 0f) {
let _e617 = clamp((1.6f * _e574), 0f, 1f);
let _e618 = sbW;
sbW = mix(_e618, ((0.5f * ((4.4f - (1.5f * max(-(_e574), 0f))) + (1.2f * max(_e574, 0f)))) + 0.03f), _e617);
let _e629 = sbR;
sbR = mix(_e629, 40f, ((_e617 * _e617) * _e617));
let _e633 = sbD;
sbD = mix(_e633, 1.35f, _e617);
let _e635 = sbE;
let _e637 = (*id)[1u];
let _e640 = (*id)[1u];
let _e641 = sbSd;
if (_e641 < 0f) {
let _e644 = sbH[0u];
phi_6588_ = _e644;
} else {
let _e646 = sbH[1u];
phi_6588_ = _e646;
}
let _e648 = phi_6588_;
sbE = max(_e635, ((step(0.6f, _e574) * step(0.5f, _e637)) * step(_e640, (_e648 - 0.5f))));
}
return;
}
fn sbId_f(z_1: ptr<function, f32>, y_1: ptr<function, f32>) -> vec2<f32> {
let _e455 = (*z_1);
let _e458 = given.uOwn[7i];
let _e468 = (*y_1);
return floor(vec2<f32>(((_e455 / ((4.4f - (1.5f * max(-(_e458), 0f))) + (1.2f * max(_e458, 0f)))) + 0.5f), ((_e468 + 0.65f) * 0.32258067f)));
}
fn sbFront_f(z_2: ptr<function, f32>, y_2: ptr<function, f32>, t: ptr<function, f32>, sh: ptr<function, f32>, nl_1: ptr<function, f32>, lat: ptr<function, f32>, end: ptr<function, bool>) -> vec3<f32> {
var id_1: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var alb: vec3<f32>;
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
var pc: vec4<f32>;
var param_45: vec2<f32>;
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
var q_2: vec2<f32>;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var phi_6601_: vec3<f32>;
let _e515 = sbPx;
let _e516 = (*t);
let _e517 = (_e515 * _e516);
let _e518 = (_e517 * 1.5f);
let _e519 = (*z_2);
param_29 = _e519;
let _e520 = (*y_2);
param_30 = _e520;
let _e521 = sbId_f((&param_29), (&param_30));
id_1 = _e521;
let _e522 = (*z_2);
let _e524 = id_1[0u];
let _e527 = given.uOwn[7i];
let _e536 = (_e522 - (_e524 * ((4.4f - (1.5f * max(-(_e527), 0f))) + (1.2f * max(_e527, 0f)))));
let _e537 = (*y_2);
let _e539 = id_1[1u];
let _e541 = (_e537 - (_e539 * 3.1f));
param_31 = _e521;
sbUnit_f((&param_31));
let _e542 = (*end);
if _e542 {
sbE = 0f;
}
let _e544 = sbSd;
param_32 = ((_e521 * vec2<f32>(1.9f, 0.83f)) + vec2((_e544 * 3f)));
let _e548 = hash21_f((&param_32));
let _e549 = sbE;
let _e551 = select(0.85f, 0f, (_e549 > 0.5f));
let _e553 = (0.5f * (2.25f - _e551));
let _e554 = id_1[0u];
param_33 = _e554;
let _e555 = (*z_2);
param_34 = _e555;
let _e556 = (*y_2);
param_35 = _e556;
let _e557 = sbWall_f((&param_33), (&param_34), (&param_35));
alb = _e557;
param_36 = _e518;
param_37 = (abs((_e541 + 0.12f)) - 0.1f);
let _e561 = sbIn_f((&param_36), (&param_37));
let _e562 = alb;
let _e566 = sbSnow;
let _e569 = alb[0u];
param_38 = 0.3f;
param_39 = (((_e569 * 0.5f) + abs((_e541 - 0.1f))) - 0.6f);
let _e575 = sbIn_f((&param_38), (&param_39));
let _e579 = mix((_e562 * (1f + (0.14f * _e561))), vec3<f32>(0.89f, 0.92f, 1f), vec3(((_e566 * 0.9f) * max(_e561, _e575))));
alb = _e579;
let _e582 = ((_e541 - 1.125f) - (0.5f * _e551));
let _e583 = abs(_e536);
let _e586 = (abs(_e582) - _e553);
let _e587 = max((_e583 - 0.62f), _e586);
param_40 = _e518;
param_41 = (_e587 - 0.11f);
let _e592 = sbIn_f((&param_40), (&param_41));
alb = mix(_e579, min(((_e579 * 1.25f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(0.92f, 0.92f, 0.92f)), vec3(_e592));
param_42 = 0f;
param_43 = 0.8f;
param_44 = abs((2.3f - _e541));
let _e597 = sbT_f((&param_42), (&param_43), (&param_44));
let _e604 = id_1[0u];
let _e609 = sbSd;
let _e619 = given.uOwn[1i];
let _e625 = (*z_2);
let _e629 = (*y_2);
param_45 = vec2<f32>(fract(((_e625 * 0.022727273f) + 0.5f)), clamp((_e629 * 0.04f), 0f, 1f));
let _e633 = piece_f((&param_45));
pc = _e633;
let _e635 = pc[3u];
let _e638 = pc[3u];
let _e642 = (_e633.xyz / vec3(max(_e638, 0.05f)));
pc[0u] = _e642.x;
pc[1u] = _e642.y;
pc[2u] = _e642.z;
let _e649 = pc;
let _e653 = vec3((0.8f * clamp((_e635 * 1.6f), 0f, 1f)));
let _e655 = alb;
param_46 = (_e541 * 9f);
let _e657 = sbWv_f((&param_46));
param_47 = _e518;
param_48 = max((abs((_e583 - 0.96000004f)) - 0.3f), _e586);
let _e664 = sbIn_f((&param_47), (&param_48));
let _e668 = mix(_e655, (mix(mix(select(vec3<f32>(0.12f, 0.22f, 0.34f), vec3<f32>(0.1f, 0.26f, 0.2f), vec3((fract((((floor(((_e604 + 1f) * 0.33333334f)) * 0.618f) + (_e609 * 0.3f)) + 0.4f)) > 0.5f))), vec3<f32>(0.08f, 0.2f, 0.45f), vec3((max(-(_e619), 0f) * 0.8f))), (_e649.xyz * 0.6f), _e653) * (0.75f + ((0.25f * _e657) * clamp((0.04f / _e517), 0f, 1f)))), vec3((_e664 * step(0.25f, _e548))));
alb = _e668;
let _e670 = given.uHits;
let _e672 = given.uEnergy;
let _e675 = (_e670 * (0.6f + (0.9f * _e672)));
let _e676 = (*sh);
param_49 = _e676;
let _e677 = (*nl_1);
param_50 = _e677;
param_51 = 0f;
param_52 = (0.75f + (0.25f * _e597));
let _e678 = sbLit_f((&param_49), (&param_50), (&param_51), (&param_52));
param_53 = _e518;
param_54 = _e587;
let _e680 = sbIn_f((&param_53), (&param_54));
let _e681 = (*nl_1);
let _e682 = max(_e681, 0.12f);
let _e684 = (*lat);
let _e691 = sbL[1u];
param_55 = (0.06f + _e518);
param_56 = max((abs((_e536 + ((_e684 / _e682) * 0.16f))) - 0.62f), (abs((_e582 + ((_e691 / _e682) * 0.16f))) - _e553));
let _e698 = sbIn_f((&param_55), (&param_56));
let _e699 = (*sh);
let _e700 = (_e698 * _e699);
let _e703 = given.uTime;
param_57 = ((_e548 * 9f) + (_e703 * 0.01f));
let _e706 = sbWv_f((&param_57));
let _e714 = given.uBands[i32(min((_e548 * 16f), 15f))];
param_58 = (((_e703 * 0.09f) + _e548) + (_e541 * 0.2f));
let _e727 = sbWv_f((&param_58));
param_59 = (((_e536 * 4.2f) + (_e548 * 7f)) + (0.1f * _e727));
let _e730 = sbWv_f((&param_59));
param_60 = (((_e541 * 0.4f) + (_e703 * 0.08f)) + (_e548 * 5f));
let _e738 = sbWv_f((&param_60));
param_61 = (_e518 + 0.03f);
param_62 = (((mix(0.12f, 0.85f, clamp(((0.35f + (0.35f * _e706)) + (0.8f * _e714)), 0f, 1f)) * 0.62f) - _e583) + (0.03f * _e738));
let _e741 = sbIn_f((&param_61), (&param_62));
let _e745 = pc;
let _e751 = sbAmb;
let _e760 = given.uKeys;
let _e766 = sbNgt;
param_63 = 1.4f;
param_64 = 0f;
param_65 = abs((_e582 - 0.5f));
let _e776 = sbT_f((&param_63), (&param_64), (&param_65));
let _e779 = ((vec3<f32>(1.9f, 0.95f, 0.34f) * clamp((((_e760 * step(0.45f, fract((_e548 * 13f)))) * 1.1f) + (_e766 * step(0.42f, fract((_e548 * 5.3f))))), 0f, 1f)) * (0.6f + (0.4f * _e776)));
param_66 = _e700;
let _e781 = (*nl_1);
param_67 = _e781;
param_68 = 0f;
param_69 = 0.5f;
let _e782 = sbLit_f((&param_66), (&param_67), (&param_68), (&param_69));
param_70 = _e518;
param_71 = (min(_e583, abs((_e582 - 0.35f))) - 0.033f);
let _e792 = sbIn_f((&param_70), (&param_71));
param_72 = _e700;
let _e793 = (*nl_1);
param_73 = _e793;
param_74 = 0f;
param_75 = 0.6f;
let _e794 = sbLit_f((&param_72), (&param_73), (&param_74), (&param_75));
let _e807 = (mix((_e668 * _e678), mix(mix(((vec3<f32>(0.035f, 0.04f, 0.05f) + (_e751 * (0.2f + (0.25f * step(0.5f, fract((_e548 * 23f))))))) + _e779), ((mix(select(vec3<f32>(0.66f, 0.5f, 0.36f), vec3<f32>(0.8f, 0.76f, 0.68f), vec3((_e548 > 0.5f))), _e745.xyz, _e653) * (0.8f + (0.2f * _e730))) * (_e782 + (_e779 * 0.8f))), vec3(_e741)), (vec3<f32>(0.7f, 0.66f, 0.58f) * _e794), vec3((_e792 * 0.9f))), vec3(_e680)) + ((((vec3<f32>(2.4f, 2.1f, 1.5f) * _e675) * _e680) * (1f - _e741)) * step(0.86f, _e548)));
let _e808 = sbSd;
phi_6601_ = _e807;
if (_e808 > 0f) {
let _e810 = (*z_2);
let _e812 = (*y_2);
let _e816 = (*y_2);
q_2 = vec2<f32>(((_e810 - 5.5f) - (0.35f * (_e812 - 9f))), ((_e816 - 8f) - (4f * (1f - _e670))));
let _e822 = alb;
let _e823 = sbSun;
let _e824 = sbGrey;
let _e832 = q_2[0u];
let _e836 = q_2[1u];
param_76 = 0.25f;
param_77 = -0.1f;
param_78 = max((abs(_e832) - 0.9f), (abs(_e836) - 1.5f));
let _e840 = sbT_f((&param_76), (&param_77), (&param_78));
let _e842 = q_2[0u];
let _e844 = q_2[1u];
param_79 = ((_e842 * 0.6f) + (_e844 * 0.3f));
let _e847 = sbWv_f((&param_79));
phi_6601_ = (_e807 + (((((_e822 * (_e823 + vec3((1.6f * _e824)))) * 0.9f) * _e675) * _e840) * (0.6f + (0.4f * _e847))));
}
let _e853 = phi_6601_;
return _e853;
}
fn sbSky_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_80: f32;
var param_81: f32;
var param_82: f32;
var q_3: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
let _e465 = (*d_2)[1u];
let _e466 = clamp(_e465, 0f, 1f);
param_80 = 0.35f;
param_81 = 1f;
param_82 = _e466;
let _e467 = sbT_f((&param_80), (&param_81), (&param_82));
let _e472 = given.uOwn[0i];
let _e479 = (*d_2);
let _e486 = given.uTime;
let _e488 = (((_e479.xz / vec2((0.25f + _e466))) * 2.2f) + (vec2<f32>(0.004f, 0.002f) * _e486));
q_3 = _e488;
param_83 = _e488;
let _e489 = noise_f((&param_83));
let _e493 = q_3[0u];
let _e496 = q_3[1u];
param_84 = (_e496 * 0.4f);
let _e498 = sbWv_f((&param_84));
param_85 = ((_e493 * 0.5f) + (0.3f * _e498));
let _e501 = sbWv_f((&param_85));
let _e503 = ((0.15f + (0.7f * _e489)) + (0.15f * _e501));
let _e507 = sbGrey;
let _e508 = sbSnow;
param_86 = 0.35f;
param_87 = 0.8f;
param_88 = _e503;
let _e513 = sbT_f((&param_86), (&param_87), (&param_88));
let _e520 = sbNgt;
return mix(mix(mix(mix(mix(vec3<f32>(1.7f, 1.5f, 1.2f), vec3<f32>(0.75f, 1.02f, 1.25f), vec3(_e467)), vec3<f32>(1.5f, 0.72f, 0.5f), vec3((max(_e472, 0f) * (0.85f - (0.5f * _e466))))), (vec3<f32>(1.15f, 1.18f, 1.22f) * (0.7f + (0.5f * _e503))), vec3(max(_e507, (0.7f * _e508)))), vec3<f32>(2f, 1.9f, 1.75f), vec3((0.7f * _e513))), (vec3<f32>(0.02f, 0.035f, 0.085f) * (1f + (0.8f * _e503))), vec3(_e520));
}
fn sbBox_f(q_4: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e455 = (*q_4);
let _e457 = (*b_1);
(*q_4) = (abs(_e455) - _e457);
let _e460 = (*q_4)[0u];
let _e462 = (*q_4)[1u];
return max(_e460, _e462);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e454 = (*a_1);
let _e455 = cos(_e454);
let _e456 = (*a_1);
let _e457 = sin(_e456);
return mat2x2<f32>(vec2<f32>(_e455, -(_e457)), vec2<f32>(_e457, _e455));
}
fn sbClr_f(w: ptr<function, vec3<f32>>) -> f32 {
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
let _e464 = sbA[1u];
let _e466 = (*w)[0u];
let _e469 = sbL[0u];
let _e471 = ((_e464 - _e466) / max(_e469, 0.05f));
let _e473 = (*w)[1u];
let _e475 = sbL[1u];
let _e479 = (*w)[2u];
let _e481 = sbL[2u];
let _e483 = (_e479 + (_e481 * _e471));
let _e485 = sbH[1u];
param_89 = 0.62f;
param_90 = 0.5f;
param_91 = (abs((fract(((_e483 * 0.1369863f) + 0.2f)) - 0.5f)) * 7.3f);
let _e494 = sbT_f((&param_89), (&param_90), (&param_91));
param_92 = 2.4f;
param_93 = 2.2f;
param_94 = (abs((fract(((_e483 * 0.05882353f) + 0.6f)) - 0.5f)) * 17f);
let _e503 = sbT_f((&param_92), (&param_93), (&param_94));
let _e506 = (*w)[1u];
let _e507 = (*w)[2u];
let _e512 = given.uTime;
let _e521 = clamp((1.4f - (abs((fract(((((_e506 - (0.35f * _e507)) * 0.04347826f) - (_e512 * 0.05f)) + 0.2f)) - 0.5f)) * 6f)), 0f, 1f);
param_95 = -0.12f;
param_96 = 0.12f;
param_97 = ((_e473 + (_e475 * _e471)) - ((((_e485 * 3.1f) + 0.4f) + (1.5f * _e494)) + (2.3f * _e503)));
let _e523 = sbT_f((&param_95), (&param_96), (&param_97));
let _e525 = given.uPhrase;
return (_e523 * (1f - ((((0.75f * _e525) * _e521) * _e521) * (3f - (2f * _e521)))));
}
fn sbCourt_f(g: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, cx: ptr<function, f32>) -> vec3<f32> {
var param_98: vec3<f32>;
var q_5: vec2<f32>;
var param_99: f32;
var param_100: f32;
var sf: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var jt: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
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
var ax: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var c_7: vec2<f32>;
var k_1: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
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
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var rd: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var hq: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var ci: vec2<f32>;
var cj: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var phi_6670_: f32;
var phi_6671_: f32;
var phi_6677_: vec3<f32>;
var phi_6676_: vec3<f32>;
let _e576 = sbPx;
let _e577 = (*t_1);
let _e578 = (_e576 * _e577);
let _e579 = (*g);
param_98 = _e579;
let _e580 = sbClr_f((&param_98));
let _e581 = (*g);
let _e583 = (*cx);
let _e585 = (_e581.xz - vec2<f32>(_e583, 5.2f));
q_5 = _e585;
let _e586 = sbL;
let _e589 = sbL[1u];
let _e591 = (_e586.xz / vec2(_e589));
let _e592 = length(_e585);
let _e593 = (_e592 + 0.0001f);
let _e595 = q_5[1u];
let _e597 = q_5[0u];
let _e600 = (_e592 + -5.9999f);
param_99 = _e578;
param_100 = _e600;
let _e601 = sbIn_f((&param_99), (&param_100));
let _e603 = (floor(_e593) + 0.5f);
let _e609 = vec2<f32>(_e593, ((atan2(_e595, (_e597 + 0.00001f)) * 0.15915494f) * floor((_e603 * 5.0265484f))));
let _e610 = (*g);
sf = (_e610.xz * vec2<f32>(0.6666667f, 0.43478262f));
let _e614 = sf[0u];
let _e615 = floor(_e614);
let _e622 = sf[1u];
sf[1u] = (_e622 + (0.5f * (_e615 - (floor((_e615 / 2f)) * 2f))));
let _e624 = sf;
param_101 = floor(_e624);
let _e626 = hash21_f((&param_101));
param_102 = (floor(_e609) + vec2<f32>(7f, 7f));
let _e629 = hash21_f((&param_102));
let _e630 = mix(_e626, _e629, _e601);
let _e631 = sf;
jt = mix((abs((fract(_e631) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.48f, 0.487f)), (abs((fract(_e609) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.475f, 0.475f)), vec2(_e601));
let _e647 = (*g);
param_103 = (_e647.xz * 0.3f);
let _e650 = noise_f((&param_103));
let _e655 = jt[0u];
let _e657 = jt[1u];
param_104 = -0.02f;
param_105 = 0.02f;
param_106 = max(_e655, _e657);
let _e659 = sbT_f((&param_104), (&param_105), (&param_106));
param_107 = _e578;
param_108 = (abs(_e600) - 0.15f);
let _e665 = sbIn_f((&param_107), (&param_108));
let _e669 = given.uTexture;
let _e674 = given.uTime;
let _e676 = q_5[1u];
param_109 = ((_e674 * 0.17f) + (_e676 * 0.1f));
let _e679 = sbWv_f((&param_109));
let _e680 = (vec2<f32>((0.03f + (0.12f * _e669)), 0f) * _e679);
param_110 = ((_e585 * 5.5f) + (_e680 * 5f));
let _e684 = noise_f((&param_110));
let _e685 = (_e593 * 0.952381f);
param_111 = 0.5f;
param_112 = 0.7f;
param_113 = _e684;
let _e693 = sbT_f((&param_111), (&param_112), (&param_113));
let _e696 = abs((fract(_e685) - 0.5f));
param_114 = 0.42f;
param_115 = 0.25f;
param_116 = _e696;
let _e697 = sbT_f((&param_114), (&param_115), (&param_116));
param_117 = 0.38f;
param_118 = 0.5f;
param_119 = _e696;
let _e701 = sbT_f((&param_117), (&param_118), (&param_119));
param_120 = _e578;
param_121 = (_e592 + -3.1999002f);
let _e706 = sbIn_f((&param_120), (&param_121));
param_122 = _e578;
param_123 = (abs((_e592 + -3.3999002f)) - 0.22f);
let _e712 = sbIn_f((&param_122), (&param_123));
param_124 = 0.06f;
param_125 = -0.06f;
param_126 = max((length((_e585 + (_e591 * 0.45f))) - 3.6f), (3.5999f - _e592));
let _e721 = sbT_f((&param_124), (&param_125), (&param_126));
let _e723 = (_e585 + (_e591 * 3.4f));
let _e724 = length(_e591);
let _e726 = (_e591 / vec2(_e724));
ax = _e726;
let _e733 = ax[1u];
let _e736 = ax[0u];
let _e742 = q_5[0u];
let _e746 = q_5[1u];
param_127 = 0.12f;
param_128 = -0.12f;
param_129 = ((length(vec2<f32>((dot(_e723, _e726) / sqrt((1f + (_e724 * _e724)))), dot(_e723, vec2<f32>(-(_e733), _e736)))) - 1.7f) - ((0.12f * sin((_e742 * 3f))) * sin((_e746 * 4f))));
let _e751 = sbT_f((&param_127), (&param_128), (&param_129));
param_130 = 0.62f;
let _e754 = rot_f((&param_130));
let _e755 = (*g);
let _e757 = (*cx);
let _e761 = (_e754 * (_e755.xz - vec2<f32>((0.75f * _e757), -5.2f)));
c_7 = _e761;
let _e762 = (_e754 * _e591);
let _e769 = (_e761 + (_e762 * clamp((-(dot(_e761, _e762)) / dot(_e591, _e591)), 0.45f, 1.5f)));
k_1 = _e769;
param_131 = _e769;
param_132 = vec2<f32>(1.15f, 0.72f);
let _e770 = sbBox_f((&param_131), (&param_132));
param_133 = 0.05f;
param_134 = -0.05f;
param_135 = _e770;
let _e771 = sbT_f((&param_133), (&param_134), (&param_135));
k_1 = ((_e761 + (_e762 * 0.75f)) - vec2<f32>(2f, 0f));
let _e777 = k_1[0u];
let _e779 = k_1[1u];
param_136 = vec2<f32>(_e777, (abs(_e779) - 0.5f));
param_137 = vec2<f32>(0.95f, 0.06f);
let _e783 = sbBox_f((&param_136), (&param_137));
param_138 = 0.05f;
param_139 = -0.05f;
param_140 = _e783;
let _e784 = sbT_f((&param_138), (&param_139), (&param_140));
let _e785 = max(max(max(_e721, (0.95f * _e751)), _e771), _e784);
let _e789 = sbSnow;
let _e790 = sbSnow;
param_141 = 0.1f;
param_142 = 0.5f;
param_143 = (_e684 + (0.3f * _e790));
let _e793 = sbT_f((&param_141), (&param_142), (&param_143));
let _e796 = mix(mix(mix(mix((((mix(vec3<f32>(0.76f, 0.66f, 0.53f), vec3<f32>(0.6f, 0.46f, 0.36f), vec3(_e601)) * (0.9f + (0.17f * _e630))) * (0.8f + (0.34f * _e650))) * (1f - (0.22f * _e659))), vec3<f32>(0.8f, 0.73f, 0.62f), vec3(_e665)), (mix(mix(vec3<f32>(0.07f, 0.17f, 0.05f), vec3<f32>(0.26f, 0.38f, 0.09f), vec3((0.25f + (0.6f * _e684)))), select(vec3<f32>(0.78f, 0.2f, 0.25f), vec3<f32>(0.85f, 0.55f, 0.12f), vec3((_e685 > 2f))), vec3((_e693 * _e697))) * (1f - (0.6f * _e701))), vec3(_e706)), vec3<f32>(0.82f, 0.77f, 0.68f), vec3(_e712)), (vec3<f32>(0.89f, 0.92f, 1f) * (0.9f + (0.1f * _e630))), vec3((_e789 * _e793)));
let _e797 = sbSun;
let _e798 = sbL[1u];
let _e803 = sbAmb;
let _e808 = sbBnc;
let _e811 = (_e796 * (((((_e797 * _e798) * _e580) * (1f - _e785)) + (_e803 * (1f - (0.25f * _e785)))) + (_e808 * 0.25f)));
let _e814 = given.uOwn[6i];
let _e816 = sbB2_;
phi_6677_ = _e811;
phi_6676_ = _e796;
if ((_e814 < 0f) && _e816) {
param_144 = 3.5f;
param_145 = 3.62f;
param_146 = _e593;
let _e819 = sbT_f((&param_144), (&param_145), (&param_146));
let _e820 = (-(_e814) * _e819);
let _e821 = (*g);
let _e823 = (_e821.xz * vec2<f32>(0.9f, 0.5f));
param_147 = (_e823 + (vec2<f32>(0.05f, 0.03f) * _e674));
let _e826 = noise_f((&param_147));
param_148 = ((_e823 * 2.7f) - (vec2<f32>(0.06f, 0.02f) * _e674));
let _e830 = noise_f((&param_148));
let _e833 = ((_e826 + (0.5f * _e830)) - 0.75f);
param_149 = ((_e823.yx + vec2<f32>(9f, 9f)) - (vec2<f32>(0.04f, 0.03f) * _e674));
let _e838 = noise_f((&param_149));
let _e841 = (*d_3)[0u];
let _e847 = (*d_3)[1u];
let _e850 = (*d_3)[2u];
let _e854 = normalize(vec3<f32>((_e841 + ((0.1f + (0.16f * _e669)) * _e833)), -(_e847), (_e850 + (0.1f * (_e838 - 0.5f)))));
rd = _e854;
let _e856 = rd[0u];
if (_e856 > 0f) {
let _e859 = sbA[1u];
let _e861 = (*g)[0u];
let _e863 = rd[0u];
phi_6670_ = ((_e859 - _e861) / max(_e863, 0.01f));
} else {
let _e867 = (*g)[0u];
let _e869 = sbA[0u];
let _e871 = rd[0u];
phi_6670_ = ((_e867 + _e869) / max(-(_e871), 0.01f));
}
let _e876 = phi_6670_;
let _e878 = rd[1u];
let _e879 = (_e878 * _e876);
let _e880 = rd[0u];
if (_e880 > 0f) {
let _e883 = sbH[1u];
phi_6671_ = _e883;
} else {
let _e885 = sbH[0u];
phi_6671_ = _e885;
}
let _e887 = phi_6671_;
let _e890 = (*g)[2u];
let _e892 = rd[2u];
let _e894 = (_e890 + (_e892 * _e876));
let _e895 = sbSd;
let _e896 = rd[0u];
sbSd = select(-1f, 1f, (_e896 > 0f));
let _e901 = given.uOwn[7i];
let _e909 = (_e894 / ((4.4f - (1.5f * max(-(_e901), 0f))) + (1.2f * max(_e901, 0f))));
param_150 = floor((_e909 + 0.5f));
param_151 = _e894;
param_152 = _e879;
let _e912 = sbWall_f((&param_150), (&param_151), (&param_152));
let _e913 = sbAmb;
let _e914 = rd[0u];
let _e917 = sbSun;
sbSd = _e895;
param_153 = 0.26f;
param_154 = 0.2f;
param_155 = abs((fract((_e879 * 0.32258067f)) - 0.5f));
let _e925 = sbT_f((&param_153), (&param_154), (&param_155));
param_156 = 0.22f;
param_157 = 0.16f;
param_158 = abs((fract(_e909) - 0.5f));
let _e930 = sbT_f((&param_156), (&param_157), (&param_158));
param_159 = _e854;
let _e934 = sbSky_f((&param_159));
param_160 = -0.6f;
param_161 = 0.6f;
param_162 = (_e879 - (_e887 * 3.1f));
let _e936 = sbT_f((&param_160), (&param_161), (&param_162));
let _e939 = sbL;
param_163 = 0.82f;
param_164 = 0.98f;
param_165 = (dot(_e854, _e939) + (0.12f * _e833));
let _e943 = sbT_f((&param_163), (&param_164), (&param_165));
param_166 = -0.3f;
param_167 = 0.5f;
param_168 = _e833;
let _e946 = sbT_f((&param_166), (&param_167), (&param_168));
let _e951 = sbSun;
param_169 = 0.1f;
param_170 = 0.5f;
param_171 = _e833;
let _e954 = sbT_f((&param_169), (&param_170), (&param_171));
let _e957 = sbSun;
let _e960 = (*g);
param_172 = ((_e960.xz * 0.8f) + vec2(_e833));
let _e965 = noise_f((&param_172));
param_173 = 0.12f;
param_174 = 0f;
param_175 = abs((_e965 - 0.5f));
let _e968 = sbT_f((&param_173), (&param_174), (&param_175));
phi_6677_ = mix(_e811, ((mix((_e811 * vec3<f32>(0.16f, 0.5f, 0.52f)), mix(((_e912 * (_e913 + (_e917 * select(0.25f, 0f, (_e914 > 0f))))) * (1f - ((0.55f * _e925) * _e930))), _e934, vec3(_e936)), vec3((0.3f + (0.25f * _e946)))) + (((_e951 * 0.5f) * (_e943 * _e580)) * _e954)) + (((_e957 * _e580) * 0.05f) * _e968)), vec3(_e820));
phi_6676_ = (_e796 * (1f - (0.85f * _e820)));
}
let _e977 = phi_6677_;
let _e979 = phi_6676_;
let _e980 = (_e585 + vec2<f32>(3.9f, 2f));
let _e982 = sbNgt;
let _e984 = given.uKeys;
let _e995 = (*g);
let _e997 = (*cx);
let _e1000 = given.uHits;
let _e1006 = (_e754 * (_e995.xz - vec2<f32>(((_e997 + 7f) + (2f * (1f - _e1000))), 1f)));
hq = _e1006;
let _e1007 = sbSun;
let _e1011 = given.uEnergy;
param_176 = _e1006;
param_177 = vec2<f32>(3.4f, 6f);
let _e1015 = sbBox_f((&param_176), (&param_177));
param_178 = 0.4f;
param_179 = -0.2f;
param_180 = _e1015;
let _e1016 = sbT_f((&param_178), (&param_179), (&param_180));
let _e1019 = hq[1u];
param_181 = (_e1019 * 0.25f);
let _e1021 = sbWv_f((&param_181));
param_182 = -0.8f;
param_183 = -0.2f;
param_184 = _e1021;
let _e1022 = sbT_f((&param_182), (&param_183), (&param_184));
let _e1026 = sbSun;
let _e1029 = sbAmb;
let _e1030 = (((_e1026 * _e580) * 0.75f) + _e1029);
let _e1033 = c_7[0u];
let _e1036 = c_7[1u];
param_185 = vec2<f32>((_e1033 - 2f), (abs(_e1036) - 0.5f));
param_186 = vec2<f32>(0.95f, 0.07f);
let _e1040 = sbBox_f((&param_185), (&param_186));
param_187 = _e578;
param_188 = _e1040;
let _e1041 = sbIn_f((&param_187), (&param_188));
param_189 = _e761;
param_190 = vec2<f32>(1.2f, 0.75f);
let _e1045 = sbBox_f((&param_189), (&param_190));
param_191 = _e578;
param_192 = _e1045;
let _e1046 = sbIn_f((&param_191), (&param_192));
let _e1049 = (_e761 * 2.6f);
ci = _e1049;
let _e1051 = floor((_e1049 + vec2<f32>(0.5f, 0.5f)));
cj = _e1051;
let _e1054 = ci[0u];
let _e1056 = cj[0u];
param_193 = _e761;
param_194 = vec2<f32>(1.06f, 0.62f);
let _e1061 = sbBox_f((&param_193), (&param_194));
param_195 = _e578;
param_196 = _e1061;
let _e1062 = sbIn_f((&param_195), (&param_196));
param_197 = (_e578 * 2.6f);
param_198 = (length((_e1049 - _e1051)) - 0.47f);
let _e1067 = sbIn_f((&param_197), (&param_198));
let _e1073 = (*d_3);
let _e1076 = (*d_3)[1u];
let _e1080 = (_e585 + ((_e1073.xz / vec2(_e1076)) * 3.4f));
param_199 = ((_e1080 * 1.8f) + (_e680 * 2f));
let _e1084 = noise_f((&param_199));
param_200 = ((_e1080 * 5f) - (_e680 * 4f));
let _e1088 = noise_f((&param_200));
let _e1094 = (_e1088 - 0.5f);
let _e1097 = sbL;
let _e1107 = sbSun;
let _e1110 = sbAmb;
let _e1113 = sbSun;
let _e1116 = sbAmb;
let _e1119 = sbSnow;
param_201 = 0.2f;
param_202 = 0.6f;
param_203 = _e1088;
let _e1121 = sbT_f((&param_201), (&param_202), (&param_203));
param_204 = (0.06f + _e578);
param_205 = (-0.06f - _e578);
param_206 = (((length(_e1080) - 1.75f) - (0.6f * (_e1084 - 0.5f))) - (0.35f * _e1094));
let _e1127 = sbT_f((&param_204), (&param_205), (&param_206));
return mix(mix(mix(mix(((_e977 + ((((_e979 * vec3<f32>(1.6f, 0.85f, 0.35f)) * (_e982 + (0.4f * _e984))) * 1.1f) / vec3((1f + (0.12f * dot(_e980, _e980)))))) + ((((((_e979 * _e1007) * _e1000) * (0.5f + (0.7f * _e1011))) * _e1016) * _e1022) * 0.8f)), (vec3<f32>(0.36f, 0.2f, 0.1f) * _e1030), vec3(_e1041)), (vec3<f32>(0.14f, 0.3f, 0.42f) * _e1030), vec3(_e1046)), ((vec3<f32>(0.95f, 0.5f, 0.06f) * _e1030) * (0.85f + (0.6f * (_e1054 - _e1056)))), vec3((_e1062 * (0.35f + (0.65f * _e1067))))), mix((mix(vec3<f32>(0.07f, 0.15f, 0.04f), vec3<f32>(0.3f, 0.4f, 0.09f), vec3(clamp(((0.5f + (0.3f * dot(_e1080, _e1097.xz))) + (0.7f * _e1094)), 0f, 1f))) * (((_e1107 * 0.6f) * _e580) + _e1110)), (vec3<f32>(0.801f, 0.828f, 0.9f) * (((_e1113 * 0.5f) * _e580) + _e1116)), vec3(((_e1119 * 0.85f) * _e1121))), vec3(_e1127));
}
fn sbLn_f(px_1: ptr<function, f32>, d_4: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e456 = (*w_1);
let _e457 = (*d_4);
let _e460 = (*px_1);
let _e464 = (*w_1);
let _e466 = (*px_1);
return min(clamp((0.5f + ((_e456 - abs(_e457)) / _e460)), 0f, 1f), ((2f * _e464) / _e466));
}
fn sbArc_f(z_3: ptr<function, f32>) -> f32 {
let _e454 = (*z_3);
let _e455 = sbR;
let _e457 = clamp((_e454 / _e455), -1f, 1f);
let _e458 = (_e457 * _e457);
let _e459 = sbR;
return ((_e459 * _e457) * (1f + (_e458 * (0.17f + ((0.2f * _e458) * _e458)))));
}
fn sbRail_f(id_2: ptr<function, vec2<f32>>, lz: ptr<function, f32>, x_2: ptr<function, f32>, ly: ptr<function, f32>, px_2: ptr<function, f32>, py: ptr<function, f32>, sun: ptr<function, f32>, nl_2: ptr<function, f32>, back: ptr<function, bool>, wallc: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_207: f32;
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
var param_223: f32;
var param_224: f32;
var param_225: f32;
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
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var phi_6602_: f32;
var phi_6606_: f32;
var phi_6604_: vec3<f32>;
var phi_6605_: f32;
var phi_6603_: vec3<f32>;
var phi_2268_: bool;
var phi_2424_: bool;
var phi_2430_: bool;
var phi_2446_: bool;
var phi_2448_: bool;
var phi_2456_: bool;
var phi_2457_: bool;
var phi_6609_: f32;
var phi_6610_: vec3<f32>;
var phi_6628_: f32;
var phi_6627_: vec3<f32>;
let _e518 = (*lz);
let _e520 = sbW;
if (abs(_e518) > (_e520 - 0.02f)) {
let _e523 = (*x_2);
phi_6602_ = _e523;
} else {
let _e524 = (*lz);
param_207 = _e524;
let _e525 = sbArc_f((&param_207));
phi_6602_ = _e525;
}
let _e527 = phi_6602_;
let _e528 = (*id_2);
let _e530 = sbSd;
param_208 = ((_e528 * 1.7f) + vec2((_e530 * 9f)));
let _e534 = hash21_f((&param_208));
let _e536 = fract((_e534 * 17.3f));
let _e537 = (*ly);
let _e541 = (*py);
param_209 = _e541;
param_210 = (abs((_e537 - 0.475f)) - 0.525f);
let _e542 = sbIn_f((&param_209), (&param_210));
let _e543 = sbK;
if (_e543 == 1f) {
let _e545 = (*wallc);
let _e546 = (*ly);
let _e549 = (*py);
param_211 = _e549;
param_212 = (_e546 + -0.94f);
param_213 = 0.05f;
let _e550 = sbLn_f((&param_211), (&param_212), (&param_213));
phi_6605_ = _e542;
phi_6603_ = (_e545 * (1f - (0.15f * _e550)));
} else {
let _e554 = sbK;
if (_e554 == 2f) {
let _e556 = (*ly);
let _e563 = (*py);
param_214 = _e563;
param_215 = (0.02f - (abs((fract((_e556 * 4f)) - 0.5f)) * 0.25f));
let _e564 = sbIn_f((&param_214), (&param_215));
let _e565 = (*py);
phi_6606_ = (_e542 * mix(0.8f, _e564, clamp(((0.12f / _e565) - 0.6f), 0f, 1f)));
phi_6604_ = mix(vec3<f32>(0.3f, 0.16f, 0.08f), vec3<f32>(0.16f, 0.3f, 0.3f), vec3(step(0.5f, fract((_e534 * 3.3f)))));
} else {
let _e582 = (*px_2);
param_216 = _e582;
param_217 = ((abs((fract((_e527 * 7f)) - 0.5f)) * 0.14285715f) - 0.017f);
let _e583 = sbIn_f((&param_216), (&param_217));
let _e584 = (*px_2);
let _e590 = (*ly);
let _e592 = (*py);
param_218 = _e592;
param_219 = (_e590 - 1f);
param_220 = 0.035f;
let _e593 = sbLn_f((&param_218), (&param_219), (&param_220));
let _e594 = (*ly);
let _e596 = (*py);
param_221 = _e596;
param_222 = (_e594 - 0.12f);
param_223 = 0.02f;
let _e597 = sbLn_f((&param_221), (&param_222), (&param_223));
phi_6606_ = max((_e542 * mix(0.24f, _e583, clamp(((0.11f / _e584) - 0.6f), 0f, 1f))), max(_e593, _e597));
phi_6604_ = vec3<f32>(0.045f, 0.05f, 0.055f);
}
let _e601 = phi_6606_;
let _e603 = phi_6604_;
phi_6605_ = _e601;
phi_6603_ = _e603;
}
let _e605 = phi_6605_;
let _e607 = phi_6603_;
let _e608 = sbSnow;
param_224 = 0.7f;
param_225 = 1f;
let _e609 = (*ly);
param_226 = _e609;
let _e610 = sbT_f((&param_224), (&param_225), (&param_226));
let _e613 = mix(_e607, vec3<f32>(0.89f, 0.92f, 1f), vec3((_e608 * _e610)));
let _e614 = sbSnow;
let _e615 = (*ly);
let _e617 = (*py);
param_227 = _e617;
param_228 = (_e615 - 1f);
param_229 = 0.07f;
let _e618 = sbLn_f((&param_227), (&param_228), (&param_229));
let _e620 = max(_e605, (_e614 * _e618));
let _e621 = (*back);
if _e621 {
let _e622 = (*sun);
param_230 = _e622;
let _e623 = (*nl_2);
param_231 = _e623;
param_232 = 0f;
param_233 = 0.7f;
let _e624 = sbLit_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e625 = (_e613 * _e624);
return vec4<f32>(_e625.x, _e625.y, _e625.z, _e620);
}
let _e632 = given.uOwn[3i];
let _e636 = given.uTexture;
let _e637 = (0.12f * _e636);
let _e646 = sbB2_;
phi_2268_ = _e646;
if _e646 {
let _e648 = (*id_2)[1u];
phi_2268_ = (_e648 > 7.5f);
}
let _e651 = phi_2268_;
let _e653 = ((clamp(((0.55f + (0.5f * _e632)) + _e637), 0f, 1f) * clamp((((0.55f + (0.6f * _e632)) - _e534) * 6f), 0f, 1f)) * select(1f, 0f, _e651));
let _e654 = (*sun);
param_234 = _e654;
let _e655 = (*nl_2);
param_235 = _e655;
param_236 = 0f;
param_237 = 0.85f;
let _e656 = sbLit_f((&param_234), (&param_235), (&param_236), (&param_237));
let _e660 = given.uTime;
let _e663 = (*ly);
param_238 = (((_e660 * 0.21f) + _e534) + (_e663 * 0.6f));
let _e666 = sbWv_f((&param_238));
let _e669 = (*ly);
let _e670 = vec2<f32>((_e527 + ((0.015f + _e637) * _e666)), _e669);
param_239 = ((_e670 * 3f) + vec2((_e534 * 40f)));
let _e675 = noise_f((&param_239));
param_240 = ((_e670 * 13f) + vec2((_e534 * 9f)));
let _e680 = noise_f((&param_240));
let _e681 = (*py);
let _e685 = mix(_e680, 0.5f, clamp(((_e681 * 4f) - 0.4f), 0f, 1f));
let _e686 = (*ly);
let _e693 = (_e536 - 0.5f);
let _e701 = (*py);
let _e703 = (*py);
param_241 = (-0.06f - _e701);
param_242 = (0.06f + _e703);
param_243 = ((((_e675 * 0.75f) + (0.5f * _e685)) - (((abs(((_e686 - 0.85f) + (0.5f * (1f - _e653)))) * 1.15f) + ((0.22f * abs((_e527 - (_e693 * 1.2f)))) / (0.25f + _e653))) * 0.95f)) - 0.1f);
let _e711 = sbT_f((&param_241), (&param_242), (&param_243));
let _e714 = (_e711 * clamp((_e653 * 4f), 0f, 1f));
param_244 = 0.66f;
param_245 = 0.78f;
param_246 = _e685;
let _e723 = sbT_f((&param_244), (&param_245), (&param_246));
let _e728 = (*nl_2);
let _e731 = (*sun);
param_247 = _e731;
param_248 = (0.35f + (0.65f * _e728));
param_249 = 0.2f;
param_250 = 0.9f;
let _e732 = sbLit_f((&param_247), (&param_248), (&param_249), (&param_250));
let _e736 = mix((_e613 * _e656), ((mix((mix(vec3<f32>(0.05f, 0.13f, 0.03f), vec3<f32>(0.2f, 0.33f, 0.06f), vec3(_e685)) * (0.7f + (0.6f * _e675))), select(vec3<f32>(0.85f, 0.6f, 0.7f), vec3<f32>(0.75f, 0.12f, 0.2f), vec3((_e536 > 0.6f))), vec3((_e723 * step(0.3f, _e536)))) * _e732) * 1.1f), vec3(_e714));
let _e737 = max(_e620, _e714);
let _e738 = sbSd;
let _e739 = (_e738 < 0f);
phi_2424_ = _e739;
if _e739 {
let _e741 = (*id_2)[0u];
phi_2424_ = (_e741 == 1f);
}
let _e744 = phi_2424_;
phi_2430_ = _e744;
if _e744 {
let _e746 = (*id_2)[1u];
phi_2430_ = (_e746 == 4f);
}
let _e749 = phi_2430_;
phi_2457_ = _e749;
if !(_e749) {
let _e751 = (_e534 > 0.7f);
phi_2448_ = _e751;
if _e751 {
let _e752 = sbB2_;
phi_2446_ = _e752;
if _e752 {
let _e754 = (*id_2)[1u];
phi_2446_ = (_e754 > 6.5f);
}
let _e757 = phi_2446_;
phi_2448_ = !(_e757);
}
let _e760 = phi_2448_;
phi_2456_ = _e760;
if _e760 {
phi_2456_ = (fract((_e534 * 29f)) > 0.45f);
}
let _e765 = phi_2456_;
phi_2457_ = _e765;
}
let _e767 = phi_2457_;
phi_6628_ = _e737;
phi_6627_ = _e736;
if _e767 {
if _e749 {
phi_6609_ = 0f;
} else {
phi_6609_ = _e693;
}
let _e769 = phi_6609_;
let _e771 = select(-0.05f, -0.5f, _e749);
param_251 = ((_e527 * 1.1f) + (_e660 * 0.06f));
let _e775 = sbWv_f((&param_251));
let _e777 = (*px_2);
let _e778 = (*py);
let _e781 = (*ly);
param_252 = ((_e781 * 0.5f) + (_e660 * 0.07f));
let _e785 = sbWv_f((&param_252));
let _e790 = (*ly);
param_253 = max(_e777, _e778);
param_254 = max((abs(((_e527 - _e769) + (0.04f * _e785))) - select(0.45f, 0.82f, _e749)), (abs(((_e790 - (0.5f * (1.07f + _e771))) - (_e775 * 0.025f))) - (0.5f * (1.07f - _e771))));
let _e801 = sbIn_f((&param_253), (&param_254));
if _e749 {
phi_6610_ = vec3<f32>(0.82f, 0.035f, 0.03f);
} else {
let _e804 = given.uKind[1i];
let _e806 = (*px_2);
param_255 = (_e806 * 5f);
param_256 = (abs((fract((_e527 * 5f)) - 0.5f)) - 0.24f);
let _e813 = sbIn_f((&param_255), (&param_256));
phi_6610_ = mix(vec3<f32>(0.88f, 0.85f, 0.78f), mix(vec3<f32>(0.75f, 0.45f, 0.2f), _e804, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e813));
}
let _e817 = phi_6610_;
let _e819 = (*ly);
param_257 = ((_e527 * 1.6f) + (0.15f * _e819));
let _e822 = sbWv_f((&param_257));
let _e826 = (*nl_2);
let _e828 = (*sun);
param_258 = _e828;
param_259 = max(_e826, 0.25f);
param_260 = 0f;
param_261 = 1f;
let _e829 = sbLit_f((&param_258), (&param_259), (&param_260), (&param_261));
phi_6628_ = max(_e737, _e801);
phi_6627_ = mix(_e736, ((_e817 * (0.86f + (0.14f * _e822))) * _e829), vec3(_e801));
}
let _e835 = phi_6628_;
let _e837 = phi_6627_;
return vec4<f32>(_e837.x, _e837.y, _e837.z, _e835);
}
fn sbPlan_f(z_4: ptr<function, f32>, x_3: ptr<function, f32>) -> f32 {
let _e455 = (*z_4);
let _e457 = sbW;
let _e459 = (*z_4);
let _e460 = (*x_3);
let _e461 = sbD;
let _e463 = sbR;
let _e467 = sbR;
return max((abs(_e455) - _e457), (length(vec2<f32>(_e459, ((_e460 - _e461) + _e463))) - _e467));
}
fn sbShd_f(q_6: ptr<function, vec3<f32>>, px_3: ptr<function, f32>) -> f32 {
var a_2: vec2<f32>;
var b_2: vec2<f32>;
var id_3: vec2<f32>;
var param_262: vec2<f32>;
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
var c_8: vec2<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var phi_6590_: f32;
var phi_6589_: i32;
var phi_6592_: f32;
var local_8: f32;
var local_9: f32;
let _e474 = sbSd;
let _e477 = sbL[0u];
let _e480 = sbL[2u];
let _e483 = sbL[1u];
let _e485 = (vec2<f32>((-(_e474) * _e477), _e480) / vec2(_e483));
let _e487 = (*q_6)[1u];
phi_6590_ = 0f;
phi_6589_ = 0i;
loop {
let _e492 = phi_6590_;
let _e494 = phi_6589_;
local_8 = _e492;
if (_e494 < 2i) {
let _e497 = (floor(((_e487 + 0.65f) * 0.32258067f)) + f32(_e494));
let _e498 = (_e497 * 3.1f);
let _e500 = (*q_6)[1u];
let _e501 = ((_e498 + 1f) - _e500);
let _e502 = (*q_6)[1u];
let _e504 = max((_e498 - _e502), 0f);
let _e505 = (*q_6);
let _e508 = (_e505.xz + (_e485 * _e504));
a_2 = _e508;
let _e509 = (*q_6);
let _e512 = (_e509.xz + (_e485 * _e501));
b_2 = _e512;
let _e514 = a_2[1u];
let _e517 = given.uOwn[7i];
let _e524 = ((4.4f - (1.5f * max(-(_e517), 0f))) + (1.2f * max(_e517, 0f)));
let _e528 = vec2<f32>(floor(((_e514 / _e524) + 0.5f)), _e497);
id_3 = _e528;
param_262 = _e528;
sbUnit_f((&param_262));
let _e531 = sbPen;
let _e534 = (*px_3);
let _e535 = ((((0.02f + (0.025f * _e504)) * _e531) + 0.01f) + _e534);
let _e537 = id_3[0u];
let _e538 = (_e537 * _e524);
let _e539 = a_2[1u];
param_263 = (_e539 - _e538);
let _e542 = a_2[0u];
param_264 = _e542;
let _e543 = sbPlan_f((&param_263), (&param_264));
let _e545 = b_2[1u];
param_265 = (_e545 - _e538);
let _e548 = b_2[0u];
param_266 = _e548;
let _e549 = sbPlan_f((&param_265), (&param_266));
let _e550 = -(_e535);
param_267 = _e535;
param_268 = _e550;
param_269 = _e543;
let _e551 = sbT_f((&param_267), (&param_268), (&param_269));
param_270 = _e535;
param_271 = _e550;
param_272 = _e549;
let _e552 = sbT_f((&param_270), (&param_271), (&param_272));
let _e553 = sbK;
let _e556 = sbK;
phi_6592_ = select(0.75f, 1f, (_e553 == 1f));
if (_e556 == 0f) {
c_8 = mix(_e508, _e512, vec2(clamp((_e543 / ((_e543 - _e549) + (0.0001f * select(1f, -1f, (_e543 < _e549))))), 0f, 1f)));
let _e568 = c_8[1u];
param_273 = (_e568 - _e538);
let _e570 = sbArc_f((&param_273));
param_274 = ((_e535 * 0.4f) + 0.02f);
param_275 = 0.01f;
param_276 = (abs((fract((_e570 * 7f)) - 0.5f)) * 0.14285715f);
let _e578 = sbT_f((&param_274), (&param_275), (&param_276));
phi_6592_ = mix(0.3f, _e578, clamp(((0.06f / _e535) - 0.9f), 0f, 1f));
}
let _e584 = phi_6592_;
let _e585 = sbE;
local_9 = max(_e492, ((_e585 * step(0f, _e501)) * max((step(0.001f, _e504) * _e551), (abs((_e552 - _e551)) * _e584))));
continue;
} else {
break;
}
continuing {
let _e601 = local_9;
phi_6590_ = _e601;
phi_6589_ = (_e494 + 1i);
}
}
let _e598 = local_8;
return _e598;
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_277: f32;
var param_278: f32;
var param_279: f32;
var f_1: vec3<f32>;
var d_5: vec3<f32>;
var param_280: f32;
var w_2: vec3<f32>;
var id_4: vec2<f32>;
var param_281: f32;
var param_282: f32;
var st: vec2<f32>;
var tn: vec2<f32>;
var dt: vec2<f32>;
var param_283: vec2<f32>;
var sz: vec2<f32>;
var ht: array<f32, 7>;
var ha: array<f32, 7>;
var hid: array<vec2<f32>, 7>;
var hk: array<i32, 7>;
var hi: array<f32, 7>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var id_5: vec2<f32>;
var P: vec3<f32>;
var param_290: vec2<f32>;
var nn: vec3<f32>;
var Q: vec3<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: vec3<f32>;
var param_295: vec3<f32>;
var param_296: f32;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var q_7: vec2<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var rl: vec4<f32>;
var param_312: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: bool;
var param_321: vec3<f32>;
var P_1: vec3<f32>;
var param_322: vec3<f32>;
var param_323: vec3<f32>;
var param_324: f32;
var param_325: f32;
var param_326: vec3<f32>;
var param_327: f32;
var g_1: vec2<f32>;
var n: vec2<f32>;
var l: vec2<f32>;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var ch: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: vec3<f32>;
var param_341: vec3<f32>;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: bool;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: vec3<f32>;
var param_356: vec3<f32>;
var param_357: f32;
var param_358: vec3<f32>;
var phi_6682_: f32;
var phi_6681_: f32;
var phi_6680_: f32;
var phi_6679_: f32;
var phi_6687_: f32;
var phi_6686_: f32;
var phi_6685_: f32;
var phi_6684_: f32;
var phi_6683_: f32;
var phi_6850_: f32;
var phi_6691_: f32;
var phi_6690_: f32;
var phi_6689_: f32;
var phi_6688_: f32;
var phi_6692_: vec3<f32>;
var phi_6693_: f32;
var phi_6694_: f32;
var phi_6695_: f32;
var phi_4539_: bool;
var phi_6696_: f32;
var phi_4567_: bool;
var phi_6699_: f32;
var phi_4607_: bool;
var phi_4608_: bool;
var phi_6717_: bool;
var phi_6707_: i32;
var phi_6701_: i32;
var phi_6705_: f32;
var phi_6710_: i32;
var phi_6711_: f32;
var phi_6714_: bool;
var phi_6713_: i32;
var phi_6741_: i32;
var phi_6740_: i32;
var phi_6720_: bool;
var phi_5068_: bool;
var phi_6903_: bool;
var phi_6739_: i32;
var phi_6902_: bool;
var phi_6738_: i32;
var phi_6788_: vec3<f32>;
var phi_6743_: f32;
var phi_6736_: i32;
var phi_6757_: vec3<f32>;
var phi_5190_: bool;
var phi_6766_: vec3<f32>;
var phi_6767_: f32;
var phi_6780_: vec3<f32>;
var phi_6777_: f32;
var phi_5453_: bool;
var local_10: f32;
var phi_6836_: vec3<f32>;
var phi_5536_: bool;
var phi_6829_: f32;
var phi_6830_: f32;
var phi_6831_: f32;
var phi_6883_: vec3<f32>;
var phi_6818_: f32;
var phi_6827_: f32;
var phi_6821_: f32;
var phi_6828_: f32;
var phi_6882_: vec3<f32>;
var phi_6881_: vec3<f32>;
var local_11: f32;
var local_12: vec3<f32>;
var phi_6925_: vec3<f32>;
var local_13: f32;
var phi_6936_: vec3<f32>;
var local_14: bool;
var local_15: i32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
let _e561 = given.uVar;
sbB2_ = (_e561 > 0.5f);
let _e565 = given.uOwn[0i];
sbNgt = max(-(_e565), 0f);
let _e570 = given.uOwn[3i];
sbSnow = max(-(_e570), 0f);
let _e575 = given.uOwn[4i];
sbGrey = max(-(_e575), 0f);
let _e578 = max(_e565, 0f);
let _e579 = sbB2_;
if !(_e579) {
sbA = vec2<f32>(5.6f, 5.4f);
sbH = vec2<f32>(8f, 7f);
let _e582 = given.uTravel;
param_277 = (_e582 * 0.006f);
let _e584 = sbWv_f((&param_277));
sbO = vec3<f32>(0f, (1.5f + (0.5f * _e584)), 0f);
phi_6682_ = -0.42f;
phi_6681_ = 0.72f;
phi_6680_ = 0.22f;
phi_6679_ = 0.98f;
} else {
sbA = vec2<f32>(2.5f, 24f);
sbH = vec2<f32>(9f, 4f);
let _e589 = given.uTravel;
param_278 = (_e589 * 0.006f);
let _e591 = sbWv_f((&param_278));
sbO = vec3<f32>(0f, (27.4f + (0.6f * _e591)), 0f);
phi_6682_ = 0.9f;
phi_6681_ = 0.78f;
phi_6680_ = -0.5f;
phi_6679_ = -1.33f;
}
let _e596 = phi_6682_;
let _e598 = phi_6681_;
let _e600 = phi_6680_;
let _e602 = phi_6679_;
let _e605 = given.uOwn[5i];
let _e607 = max(-(_e605), 0f);
let _e608 = max(_e605, 0f);
let _e609 = sbB2_;
if !(_e609) {
let _e615 = sbA;
sbA = (_e615 * ((1f + (0.75f * _e607)) - (0.34f * _e608)));
phi_6687_ = 6.6f;
phi_6686_ = (_e598 - (0.1f * _e608));
phi_6685_ = (_e596 + (0.15f * _e608));
phi_6684_ = _e600;
phi_6683_ = (_e602 + ((0.2f * _e608) - (0.16f * _e607)));
} else {
let _e629 = sbA[1u];
sbA[1u] = (_e629 + ((12f * _e607) - (11f * _e608)));
phi_6687_ = (6.6f + ((2.2f * _e607) - (1.6f * _e608)));
phi_6686_ = _e598;
phi_6685_ = _e596;
phi_6684_ = (_e600 - (0.15f * _e607));
phi_6683_ = (_e602 + ((0.16f * _e607) - (0.04f * _e608)));
}
let _e642 = phi_6687_;
let _e644 = phi_6686_;
let _e646 = phi_6685_;
let _e648 = phi_6684_;
let _e650 = phi_6683_;
let _e653 = given.uOwn[6i];
let _e654 = max(_e653, 0f);
let _e656 = max(-(_e653), 0f);
let _e657 = sbB2_;
if !(_e657) {
let _e677 = sbO[1u];
sbO[1u] = (_e677 + (3.5f * _e654));
phi_6850_ = _e642;
phi_6691_ = (_e650 + ((0.5f * _e656) - (0.52f * _e654)));
phi_6690_ = (_e646 + ((0.42f * _e656) + (0.3f * _e654)));
phi_6689_ = (_e648 + ((0.3f * _e656) - (0.2f * _e654)));
phi_6688_ = (_e644 + ((0.34f * _e654) - (0.04f * _e656)));
} else {
phi_6850_ = (_e642 + ((4f * _e654) + (2f * _e656)));
phi_6691_ = (_e650 + (0.5f * _e654));
phi_6690_ = (_e646 + (0.42f * _e654));
phi_6689_ = (_e648 + (0.36f * _e654));
phi_6688_ = (_e644 + (0.06f * _e654));
}
let _e692 = phi_6850_;
let _e694 = phi_6691_;
let _e696 = phi_6690_;
let _e698 = phi_6689_;
let _e700 = phi_6688_;
let _e702 = given.uSpace;
let _e706 = (_e700 * (1f - (0.06f * (_e702 - 0.5f))));
let _e708 = given.uCue;
param_279 = (_e698 + ((0.28f * _e708) * (1f - _e708)));
let _e713 = rot_f((&param_279));
let _e714 = (*p_3);
(*p_3) = (_e713 * _e714);
let _e717 = cos(_e694);
let _e722 = vec3<f32>((sin(_e696) * _e717), sin(_e694), (cos(_e696) * _e717));
f_1 = _e722;
let _e724 = f_1[2u];
let _e726 = f_1[0u];
let _e729 = normalize(vec3<f32>(_e724, 0f, -(_e726)));
let _e733 = (*p_3)[0u];
let _e737 = (*p_3)[1u];
let _e740 = normalize((((_e722 * _e706) + (_e729 * _e733)) + (cross(_e722, _e729) * _e737)));
let _e745 = (_e740 + ((vec3<f32>(1f, 1f, 1f) - step(vec3<f32>(0.0001f, 0.0001f, 0.0001f), abs(_e740))) * 0.0002f));
d_5 = _e745;
let _e748 = given.uRes[1u];
sbPx = (1f / (_e748 * _e706));
let _e752 = given.uLoop;
let _e757 = given.uTime;
param_280 = (_e757 * 0.002f);
let _e759 = sbWv_f((&param_280));
let _e761 = ((0.08f * sin((6.2831855f * _e752))) + (0.05f * _e759));
let _e763 = given.uDrone;
let _e766 = ((0.45f * _e763) + (0.6f * _e578));
let _e767 = sbB2_;
if _e767 {
phi_6692_ = normalize(vec3<f32>(0.5f, (0.56f - (0.18f * _e766)), (-0.72f + _e761)));
} else {
phi_6692_ = normalize(vec3<f32>(0.5f, (0.82f - (0.22f * _e766)), (-0.62f + _e761)));
}
let _e779 = phi_6692_;
sbL = _e779;
let _e781 = given.uTone;
sbPen = (1.6f - _e781);
let _e784 = given.uPad;
let _e788 = vec3(_e578);
sbSun = mix((vec3<f32>(2.5f, 2.05f, 1.5f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.12f, 0.95f, 0.75f), vec3(_e784))), vec3<f32>(2.7f, 1.2f, 0.6f), _e788);
let _e790 = sbSun;
let _e791 = sbNgt;
let _e795 = given.uLevel;
sbSun = (mix(_e790, vec3<f32>(0.05f, 0.07f, 0.13f), vec3(_e791)) * ((0.94f + (0.25f * _e795)) + (0.14f * _e708)));
let _e802 = sbNgt;
sbAmb = mix(mix(vec3<f32>(0.3f, 0.42f, 0.62f), vec3<f32>(0.45f, 0.34f, 0.5f), _e788), vec3<f32>(0.03f, 0.045f, 0.09f), vec3(_e802));
let _e805 = sbGrey;
let _e808 = sbSun;
sbSun = (_e808 * (1f - (0.9f * _e805)));
let _e810 = sbAmb;
let _e811 = sbAmb;
let _e814 = sbGrey;
let _e816 = sbSnow;
let _e821 = sbSnow;
let _e824 = sbGrey;
sbAmb = (mix(_e810, vec3(dot(_e811, vec3<f32>(0.45f, 0.45f, 0.45f))), vec3(((0.8f * _e814) + (0.3f * _e816)))) * ((1f + (0.45f * _e821)) + (0.35f * _e824)));
let _e829 = sbNgt;
let _e835 = given.uMic;
let _e841 = given.uHits;
let _e846 = given.uPhrase;
let _e850 = given.uLow;
let _e852 = sbGrey;
let _e853 = sbSnow;
sbBnc = (mix(mix(vec3<f32>(0.3f, 0.17f, 0.08f), vec3<f32>(0.4f, 0.14f, 0.06f), _e788), vec3<f32>(0.04f, 0.022f, 0.01f), vec3(_e829)) * ((((1f + (0.9f * _e784)) + (0.6f * _e835)) + (1.5f * _e708)) + (((((3f * _e841) + (1.5f * _e795)) + (1.5f * _e846)) + _e850) * (_e852 + (0.3f * _e853)))));
let _e860 = d_5[0u];
sbSd = select(1f, -1f, (_e860 < 0f));
let _e863 = sbSd;
if (_e863 < 0f) {
let _e866 = sbA[0u];
phi_6693_ = _e866;
} else {
let _e868 = sbA[1u];
phi_6693_ = _e868;
}
let _e870 = phi_6693_;
let _e871 = d_5[0u];
let _e872 = abs(_e871);
let _e873 = sbSd;
if (_e873 < 0f) {
let _e876 = sbH[0u];
phi_6694_ = _e876;
} else {
let _e878 = sbH[1u];
phi_6694_ = _e878;
}
let _e880 = phi_6694_;
let _e881 = (_e880 * 3.1f);
let _e882 = (_e870 / _e872);
let _e884 = d_5[1u];
if (_e884 < 0f) {
let _e887 = sbO[1u];
let _e889 = d_5[1u];
phi_6695_ = (-(_e887) / _e889);
} else {
phi_6695_ = 1000000000f;
}
let _e892 = phi_6695_;
let _e893 = min(_e882, _e892);
let _e894 = sbB2_;
let _e895 = !(_e894);
phi_4539_ = _e895;
if _e895 {
let _e897 = d_5[2u];
phi_4539_ = (_e897 > 0f);
}
let _e900 = phi_4539_;
if _e900 {
let _e902 = d_5[2u];
phi_6696_ = (17f / _e902);
} else {
phi_6696_ = 1000000000f;
}
let _e905 = phi_6696_;
let _e907 = sbO[1u];
let _e908 = d_5[1u];
let _e911 = (_e905 < _e893);
phi_4567_ = _e911;
if _e911 {
let _e913 = sbH[1u];
phi_4567_ = ((_e907 + (_e908 * _e905)) < (_e913 * 3.1f));
}
let _e917 = phi_4567_;
phi_6699_ = _e893;
if _e917 {
phi_6699_ = _e905;
}
let _e919 = phi_6699_;
let _e920 = _e745.xz;
let _e921 = length(_e920);
let _e924 = max(((_e870 - 1.6f) / _e872), 0f);
let _e925 = (_e924 < _e919);
phi_4608_ = _e925;
if _e925 {
let _e926 = d_5[1u];
let _e927 = (_e926 < 0f);
phi_4607_ = _e927;
if !(_e927) {
let _e929 = sbO[1u];
let _e930 = d_5[1u];
phi_4607_ = ((_e929 + (_e930 * _e924)) < _e881);
}
let _e935 = phi_4607_;
phi_4608_ = _e935;
}
let _e937 = phi_4608_;
phi_6902_ = false;
phi_6738_ = 0i;
if _e937 {
let _e938 = sbO;
w_2 = (_e938 + (_e745 * _e924));
let _e942 = w_2[2u];
param_281 = _e942;
let _e944 = w_2[1u];
param_282 = _e944;
let _e945 = sbId_f((&param_281), (&param_282));
id_4 = _e945;
let _e947 = d_5[2u];
let _e950 = d_5[1u];
st = vec2<f32>(select(1f, -1f, (_e947 < 0f)), select(1f, -1f, (_e950 < 0f)));
let _e955 = id_4[0u];
let _e957 = st[0u];
let _e962 = given.uOwn[7i];
let _e969 = ((4.4f - (1.5f * max(-(_e962), 0f))) + (1.2f * max(_e962, 0f)));
let _e972 = sbO[2u];
let _e974 = d_5[2u];
let _e977 = id_4[1u];
let _e980 = st[1u];
let _e985 = sbO[1u];
let _e987 = d_5[1u];
tn = vec2<f32>(((((_e955 + (0.5f * _e957)) * _e969) - _e972) / _e974), ((((((_e977 + 0.5f) + (0.5f * _e980)) * 3.1f) - 0.65f) - _e985) / _e987));
dt = (vec2<f32>(_e969, 3.1f) / abs(_e745.zy));
phi_6717_ = false;
phi_6707_ = 0i;
phi_6701_ = 0i;
loop {
let _e995 = phi_6717_;
let _e997 = phi_6707_;
let _e999 = phi_6701_;
phi_6903_ = _e995;
phi_6739_ = _e997;
if (_e999 < 16i) {
let _e1002 = tn[0u];
let _e1004 = tn[1u];
let _e1007 = id_4;
param_283 = _e1007;
sbUnit_f((&param_283));
let _e1008 = sbO[2u];
let _e1009 = id_4[0u];
let _e1011 = (_e1008 - (_e1009 * _e969));
let _e1012 = sbD;
let _e1014 = sbR;
let _e1015 = ((_e870 - _e1012) + _e1014);
let _e1016 = (_e921 * _e921);
let _e1017 = d_5[2u];
let _e1020 = ((_e1011 * _e1017) - (_e1015 * _e872));
let _e1025 = sbR;
let _e1026 = sbR;
let _e1030 = ((_e1020 * _e1020) - (_e1016 * (((_e1015 * _e1015) + (_e1011 * _e1011)) - (_e1025 * _e1026))));
let _e1031 = sbW;
let _e1033 = sbW;
let _e1037 = d_5[2u];
sz = ((vec2<f32>(-(_e1031), _e1033) - vec2(_e1011)) / vec2(_e1037));
if (_e1030 > 0f) {
phi_6705_ = sqrt(_e1030);
} else {
phi_6705_ = -1000000f;
}
let _e1043 = phi_6705_;
let _e1045 = sz[0u];
let _e1047 = sz[1u];
let _e1049 = -(_e1020);
let _e1053 = max(max(min(_e1045, _e1047), ((_e1049 - _e1043) / _e1016)), 0f);
let _e1054 = sz[0u];
let _e1055 = sz[1u];
let _e1059 = min(max(_e1054, _e1055), ((_e1049 + _e1043) / _e1016));
let _e1060 = min(_e1059, _e882);
let _e1061 = sbE;
phi_6740_ = _e997;
phi_6720_ = _e995;
if (((_e1061 > 0.5f) && (_e1053 < _e1060)) && (_e1043 > 0f)) {
let _e1067 = id_4[1u];
let _e1069 = sbO[1u];
let _e1070 = ((_e1067 * 3.1f) - _e1069);
let _e1071 = sbPx;
let _e1072 = (_e1071 * _e1053);
let _e1073 = (_e1072 + 0.00001f);
let _e1075 = ((_e1059 - _e1053) * _e921);
let _e1076 = d_5[1u];
let _e1078 = ((_e1076 * _e1053) - _e1070);
let _e1079 = d_5[1u];
let _e1081 = ((_e1079 * _e1060) - _e1070);
let _e1084 = sbR;
let _e1090 = clamp((min((_e1075 * 0.5f), ((_e1075 * _e1075) / (3f * min(_e1084, 2.5f)))) / _e1073), 0f, 1f);
let _e1099 = (_e1090 * clamp(((min((max(_e1078, _e1081) + 0.17f), -(min(_e1078, _e1081))) * _e921) / _e1073), 0f, 1f));
phi_6710_ = _e997;
if ((((_e1053 > 0.02f) && (_e1078 > -0.6f)) && (_e1078 < 1.6f)) && (_e997 < 7i)) {
ht[_e997] = _e1053;
ha[_e997] = _e1090;
let _e1109 = id_4;
hid[_e997] = _e1109;
hk[_e997] = 0i;
phi_6710_ = (_e997 + 1i);
}
let _e1114 = phi_6710_;
phi_6714_ = _e995;
phi_6713_ = _e1114;
if ((_e1099 > 0f) && (_e1114 < 7i)) {
let _e1118 = d_5[1u];
let _e1122 = d_5[1u];
ht[_e1114] = clamp(((_e1070 - select(0f, 0.17f, (_e1118 > 0f))) / _e1122), _e1053, _e1060);
let _e1126 = d_5[1u];
if (_e1126 > 0f) {
param_284 = (-0.00001f - _e1072);
param_285 = _e1073;
param_286 = (_e1078 + 0.17f);
let _e1130 = sbT_f((&param_284), (&param_285), (&param_286));
phi_6711_ = _e1130;
} else {
param_287 = _e1073;
param_288 = (-0.00001f - _e1072);
param_289 = _e1078;
let _e1132 = sbT_f((&param_287), (&param_288), (&param_289));
phi_6711_ = _e1132;
}
let _e1134 = phi_6711_;
hi[_e1114] = _e1134;
ha[_e1114] = _e1099;
let _e1137 = id_4;
hid[_e1114] = _e1137;
hk[_e1114] = 1i;
phi_6714_ = (_e1099 > 0.98f);
phi_6713_ = (_e1114 + 1i);
}
let _e1143 = phi_6714_;
let _e1145 = phi_6713_;
phi_6741_ = _e1145;
if (((((_e1059 < _e882) && (_e1081 > -0.05f)) && (_e1081 < 1.1f)) && (_e1145 < 7i)) && !(_e1143)) {
ht[_e1145] = _e1059;
ha[_e1145] = _e1090;
let _e1157 = id_4;
hid[_e1145] = _e1157;
hk[_e1145] = 2i;
phi_6741_ = (_e1145 + 1i);
}
let _e1162 = phi_6741_;
phi_6740_ = _e1162;
phi_6720_ = _e1143;
}
let _e1164 = phi_6740_;
let _e1166 = phi_6720_;
local_14 = _e1166;
local_15 = _e1164;
if (_e1166 || (min(min(_e1002, _e1004), _e919) >= _e919)) {
phi_6903_ = _e1166;
phi_6739_ = _e1164;
break;
}
let _e1169 = tn[0u];
let _e1170 = tn[1u];
if (_e1169 < _e1170) {
let _e1173 = dt[0u];
let _e1174 = tn[0u];
tn[0u] = (_e1174 + _e1173);
let _e1176 = st[0u];
let _e1177 = id_4[0u];
id_4[0u] = (_e1177 + _e1176);
} else {
let _e1180 = dt[1u];
let _e1181 = tn[1u];
tn[1u] = (_e1181 + _e1180);
let _e1183 = st[1u];
let _e1184 = id_4[1u];
id_4[1u] = (_e1184 + _e1183);
let _e1186 = id_4[1u];
let _e1187 = (_e1186 >= _e880);
phi_5068_ = _e1187;
if _e1187 {
let _e1188 = st[1u];
phi_5068_ = (_e1188 > 0f);
}
let _e1191 = phi_5068_;
if _e1191 {
phi_6903_ = _e1166;
phi_6739_ = _e1164;
break;
}
}
continue;
} else {
break;
}
continuing {
let _e1770 = local_14;
phi_6717_ = _e1770;
let _e1773 = local_15;
phi_6707_ = _e1773;
phi_6701_ = (_e999 + 1i);
}
}
let _e1194 = phi_6903_;
let _e1196 = phi_6739_;
phi_6902_ = _e1194;
phi_6738_ = _e1196;
}
let _e1198 = phi_6902_;
let _e1200 = phi_6738_;
phi_6788_ = vec3<f32>(0f, 0f, 0f);
phi_6743_ = 1f;
phi_6736_ = 0i;
loop {
let _e1202 = phi_6788_;
let _e1204 = phi_6743_;
let _e1206 = phi_6736_;
local_10 = _e1204;
local_11 = _e1204;
local_12 = _e1202;
local_18 = _e1202;
local_13 = _e1204;
if (_e1206 < _e1200) {
if (_e1204 < 0.015f) {
break;
}
let _e1210 = hk[_e1206];
let _e1212 = hid[_e1206];
id_5 = _e1212;
let _e1213 = sbO;
let _e1215 = ht[_e1206];
let _e1217 = (_e1213 + (_e745 * _e1215));
P = _e1217;
param_290 = _e1212;
sbUnit_f((&param_290));
let _e1219 = P[2u];
let _e1221 = id_5[0u];
let _e1224 = given.uOwn[7i];
let _e1233 = (_e1219 - (_e1221 * ((4.4f - (1.5f * max(-(_e1224), 0f))) + (1.2f * max(_e1224, 0f)))));
let _e1235 = P[0u];
let _e1237 = (_e870 - abs(_e1235));
let _e1239 = ha[_e1206];
let _e1240 = sbPx;
let _e1241 = ht[_e1206];
let _e1242 = (_e1240 * _e1241);
let _e1244 = sbW;
if (abs(_e1233) > (_e1244 - 0.02f)) {
phi_6757_ = vec3<f32>(0f, 0f, sign(_e1233));
} else {
let _e1249 = sbSd;
let _e1251 = sbD;
let _e1253 = sbR;
phi_6757_ = normalize(vec3<f32>((-(_e1249) * max(((_e1237 - _e1251) + _e1253), 0.01f)), 0f, _e1233));
}
let _e1260 = phi_6757_;
nn = _e1260;
let _e1261 = (_e1210 == 2i);
if _e1261 {
let _e1262 = nn;
nn = -(_e1262);
}
let _e1264 = nn;
let _e1265 = sbB2_;
let _e1266 = sbSd;
let _e1269 = select(0f, 1f, (_e1265 || (_e1266 < 0f)));
let _e1270 = (_e1210 == 1i);
phi_5190_ = _e1270;
if _e1270 {
let _e1272 = hi[_e1206];
phi_5190_ = (_e1272 < 0.99f);
}
let _e1275 = phi_5190_;
if _e1275 {
let _e1276 = d_5[1u];
nn = vec3<f32>(0f, select(1f, -1f, (_e1276 > 0f)), 0f);
}
let _e1280 = nn;
let _e1281 = sbL;
let _e1284 = (max(dot(_e1280, _e1281), 0f) * _e1269);
let _e1286 = (_e1217 + (_e1280 * 0.1f));
Q = _e1286;
let _e1287 = id_5[0u];
param_291 = _e1287;
let _e1288 = P[2u];
param_292 = _e1288;
let _e1290 = P[1u];
param_293 = _e1290;
let _e1291 = sbWall_f((&param_291), (&param_292), (&param_293));
let _e1294 = min(((_e1291 * 1.08f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3<f32>(0.95f, 0.95f, 0.95f));
param_294 = _e1286;
let _e1295 = sbClr_f((&param_294));
let _e1297 = Q[0u];
let _e1301 = Q[1u];
let _e1303 = Q[2u];
param_295 = vec3<f32>((_e870 - abs(_e1297)), _e1301, _e1303);
param_296 = _e1242;
let _e1305 = sbShd_f((&param_295), (&param_296));
let _e1307 = (_e1295 * (1f - _e1305));
param_297 = _e1212;
sbUnit_f((&param_297));
if _e1270 {
let _e1308 = sbSnow;
let _e1310 = hi[_e1206];
let _e1314 = sbL;
param_298 = _e1307;
param_299 = (max(dot(_e1264, _e1314), 0f) * _e1269);
param_300 = 0f;
param_301 = 0.8f;
let _e1318 = sbLit_f((&param_298), (&param_299), (&param_300), (&param_301));
let _e1321 = nn[1u];
phi_6766_ = _e1294;
if (_e1321 > 0.5f) {
let _e1323 = P[2u];
q_7 = abs((fract((vec2<f32>(_e1237, _e1323) * 2.4f)) - vec2<f32>(0.5f, 0.5f)));
let _e1329 = sbW;
let _e1335 = q_7[0u];
let _e1337 = q_7[1u];
param_302 = 0.44f;
param_303 = 0.48f;
param_304 = max(_e1335, _e1337);
let _e1339 = sbT_f((&param_302), (&param_303), (&param_304));
phi_6766_ = (mix(vec3<f32>(0.6f, 0.36f, 0.22f), vec3<f32>(0.46f, 0.34f, 0.27f), vec3(fract((_e1329 * 37f)))) * (1f - ((0.35f * _e1339) * clamp(((0.06f / _e1242) - 1f), 0f, 1f))));
}
let _e1348 = phi_6766_;
let _e1349 = sbSnow;
param_305 = 0.4f;
param_306 = 0.9f;
let _e1350 = nn[1u];
param_307 = _e1350;
let _e1351 = sbT_f((&param_305), (&param_306), (&param_307));
let _e1355 = nn[1u];
if (_e1355 < -0.5f) {
phi_6767_ = (0.5f + (0.45f * clamp((_e1237 * 0.8333333f), 0f, 1f)));
} else {
phi_6767_ = 0.8f;
}
let _e1362 = phi_6767_;
param_308 = _e1307;
param_309 = _e1284;
let _e1363 = nn[1u];
param_310 = _e1363;
param_311 = _e1362;
let _e1364 = sbLit_f((&param_308), (&param_309), (&param_310), (&param_311));
let _e1366 = hi[_e1206];
phi_6780_ = mix((mix(_e1348, vec3<f32>(0.89f, 0.92f, 1f), vec3((_e1349 * _e1351))) * _e1364), (mix(_e1294, vec3<f32>(0.89f, 0.92f, 1f), vec3((_e1308 * _e1310))) * _e1318), vec3(_e1366));
phi_6777_ = _e1239;
} else {
let _e1369 = nn;
let _e1372 = max(abs(dot(_e745, _e1369)), 0.04f);
let _e1373 = P[1u];
let _e1375 = id_5[1u];
let _e1381 = d_5[1u];
let _e1382 = d_5[1u];
param_312 = _e1212;
param_313 = _e1233;
param_314 = _e1237;
param_315 = (_e1373 - (_e1375 * 3.1f));
param_316 = (_e1242 * max(1f, (_e921 / _e1372)));
param_317 = (_e1242 * sqrt((1f + ((_e1381 * _e1382) / (_e1372 * _e1372)))));
param_318 = _e1307;
param_319 = _e1284;
param_320 = _e1261;
param_321 = _e1294;
let _e1389 = sbRail_f((&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318), (&param_319), (&param_320), (&param_321));
rl = _e1389;
let _e1392 = rl[3u];
phi_6780_ = _e1389.xyz;
phi_6777_ = (_e1239 * _e1392);
}
let _e1395 = phi_6780_;
let _e1397 = phi_6777_;
local_16 = (_e1202 + (_e1395 * (_e1204 * _e1397)));
local_17 = (_e1204 * (1f - _e1397));
continue;
} else {
break;
}
continuing {
let _e1790 = local_16;
phi_6788_ = _e1790;
let _e1793 = local_17;
phi_6743_ = _e1793;
phi_6736_ = (_e1206 + 1i);
}
}
let _e1404 = !(_e917);
let _e1406 = (_e1404 && (_e892 < _e882));
let _e1407 = !(_e1406);
let _e1408 = (_e1404 && _e1407);
phi_5453_ = _e1408;
if _e1408 {
let _e1409 = sbO[1u];
let _e1410 = d_5[1u];
phi_5453_ = ((_e1409 + (_e1410 * _e882)) > _e881);
}
let _e1415 = phi_5453_;
let _e1417 = local_10;
let _e1819 = local_18;
phi_6925_ = _e1819;
if (_e1417 > 0.015f) {
let _e1419 = sbO;
let _e1421 = (_e1419 + (_e745 * _e919));
P_1 = _e1421;
if _e1406 {
let _e1422 = sbO;
param_322 = (_e1422 + (_e745 * _e892));
param_323 = _e745;
param_324 = _e892;
param_325 = _e692;
let _e1425 = sbCourt_f((&param_322), (&param_323), (&param_324), (&param_325));
phi_6881_ = _e1425;
} else {
if _e1415 {
param_326 = _e745;
let _e1426 = sbSky_f((&param_326));
let _e1427 = d_5[1u];
phi_6836_ = _e1426;
if (_e1427 < 0f) {
let _e1430 = sbO[2u];
let _e1432 = d_5[2u];
let _e1433 = sbO[1u];
let _e1436 = d_5[1u];
let _e1439 = sbSnow;
param_327 = ((_e1430 + ((_e1432 * (_e881 - _e1433)) / _e1436)) * 2.2f);
let _e1443 = sbWv_f((&param_327));
let _e1447 = sbSun;
let _e1449 = sbAmb;
phi_6836_ = ((mix(vec3<f32>(0.42f, 0.17f, 0.1f), vec3<f32>(0.8455f, 0.874f, 0.95f), vec3(_e1439)) * (0.85f + (0.2f * _e1443))) * ((_e1447 * 0.6f) + _e1449));
}
let _e1453 = phi_6836_;
let _e1455 = sbB2_;
let _e1456 = ((_e653 > 0f) && _e1455);
phi_5536_ = _e1456;
if _e1456 {
let _e1457 = d_5[1u];
phi_5536_ = (_e1457 < 0f);
}
let _e1460 = phi_5536_;
phi_6883_ = _e1453;
if _e1460 {
let _e1461 = sbO[1u];
let _e1463 = d_5[1u];
let _e1464 = ((_e881 - _e1461) / _e1463);
let _e1465 = sbO;
let _e1470 = sbA[1u];
let _e1472 = ((_e1465.xz + (_e920 * _e1464)) - vec2<f32>(_e1470, 0f));
g_1 = _e1472;
n = floor(((_e1472 * vec2<f32>(0.0625f, 0.09090909f)) + vec2<f32>(0f, 0.37f)));
let _e1476 = sbPx;
let _e1479 = d_5[1u];
let _e1482 = (((_e1476 * _e1464) * 1.4f) / max(-(_e1479), 0.1f));
let _e1484 = g_1[1u];
let _e1488 = n[0u];
n[1u] = floor((((_e1484 * 0.09090909f) + 0.37f) + (0.31f * _e1488)));
let _e1494 = g_1[0u];
let _e1495 = n[0u];
let _e1498 = g_1[1u];
let _e1501 = n[0u];
let _e1504 = n[1u];
let _e1507 = vec2<f32>((_e1494 - (_e1495 * 16f)), (((((_e1498 * 0.09090909f) + 0.37f) + (0.31f * _e1501)) - _e1504) * 11f));
l = _e1507;
let _e1508 = n;
param_328 = (_e1508 + vec2<f32>(3f, 3f));
let _e1510 = hash21_f((&param_328));
let _e1511 = (_e1510 > 0.4f);
if _e1511 {
let _e1513 = l[0u];
phi_6829_ = ((_e1513 - 7.5f) - (1.5f * _e1510));
} else {
let _e1518 = l[1u];
phi_6829_ = (_e1518 - 5.5f);
}
let _e1521 = phi_6829_;
if _e1511 {
let _e1523 = sbL[0u];
phi_6830_ = -(_e1523);
} else {
let _e1526 = sbL[2u];
phi_6830_ = _e1526;
}
let _e1528 = phi_6830_;
let _e1534 = l[0u];
let _e1537 = l[1u];
let _e1541 = fract((_e1510 * 7f));
if _e1511 {
let _e1547 = g_1[1u];
phi_6831_ = _e1547;
} else {
let _e1548 = g_1[0u];
phi_6831_ = _e1548;
}
let _e1550 = phi_6831_;
param_329 = (_e1550 * 1.4f);
let _e1552 = sbWv_f((&param_329));
let _e1559 = sbSnow;
let _e1562 = sbSun;
let _e1566 = abs(_e1521);
let _e1572 = sbAmb;
let _e1574 = (mix((mix(vec3<f32>(0.56f, 0.25f, 0.13f), select(vec3<f32>(0.3f, 0.14f, 0.13f), vec3<f32>(0.55f, 0.5f, 0.46f), vec3((_e1541 > 0.75f))), vec3(_e1541)) * (0.88f + ((0.12f * _e1552) * clamp((0.2f / _e1482), 0f, 1f)))), vec3<f32>(0.8455f, 0.874f, 0.95f), vec3(_e1559)) * ((_e1562 * (0.5f + (((sign(_e1521) * 0.62f) * _e1528) * clamp((_e1566 / _e1482), 0f, 1f)))) + _e1572));
let _e1576 = -(_e1482);
param_330 = _e1576;
param_331 = _e1482;
param_332 = ((_e1566 * -8f) + 0.9f);
let _e1580 = sbT_f((&param_330), (&param_331), (&param_332));
ch = (abs((_e1507 - vec2<f32>((4f + (5f * fract((_e1510 * 13f)))), (3f + (5f * fract((_e1510 * 29f))))))) - vec2<f32>(0.5f, 0.7f));
let _e1596 = sbSun;
let _e1598 = sbAmb;
let _e1602 = ch[0u];
let _e1604 = ch[1u];
param_333 = _e1482;
param_334 = max(_e1602, _e1604);
let _e1606 = sbIn_f((&param_333), (&param_334));
let _e1609 = ch;
ch = (_e1609 + vec2<f32>(-0.5f, 0.2f));
let _e1611 = sbAmb;
param_335 = _e1576;
param_336 = _e1482;
param_337 = max(((3f - (2.4f * fract((_e1510 * 11f)))) - _e1534), (0.9f - _e1537));
let _e1613 = sbT_f((&param_335), (&param_336), (&param_337));
let _e1616 = sbNgt;
let _e1622 = l[0u];
let _e1626 = l[1u];
param_338 = _e1482;
param_339 = max((abs((_e1622 - 9f)) - 0.4f), (abs((_e1626 - 4f)) - 0.5f));
let _e1631 = sbIn_f((&param_338), (&param_339));
let _e1634 = d_5[0u];
let _e1636 = d_5[2u];
param_340 = vec3<f32>(_e1634, 0.02f, _e1636);
let _e1638 = sbSky_f((&param_340));
let _e1641 = max((_e1464 - 12f), 0f);
phi_6883_ = mix(_e1453, mix((mix(mix(mix(_e1574, (_e1574 * 0.35f), vec3((_e1580 * 0.5f))), (vec3<f32>(0.8f, 0.6f, 0.45f) * ((_e1596 * 0.7f) + _e1598)), vec3(_e1606)), (_e1611 * vec3<f32>(0.12f, 0.14f, 0.2f)), vec3(_e1613)) + (((vec3<f32>(1.9f, 0.95f, 0.34f) * _e1616) * step(0.5f, fract((_e1510 * 5f)))) * _e1631)), (_e1638 * 0.8f), vec3((1f - exp((_e1641 * -0.012f))))), vec3(clamp((_e653 * 4f), 0f, 1f)));
}
let _e1653 = phi_6883_;
phi_6882_ = _e1653;
} else {
if _e917 {
let _e1655 = sbL[2u];
phi_6818_ = -(_e1655);
} else {
let _e1657 = sbSd;
let _e1660 = sbL[0u];
phi_6818_ = (-(_e1657) * _e1660);
}
let _e1663 = phi_6818_;
param_341 = _e1421;
let _e1664 = sbClr_f((&param_341));
if _e917 {
sbSd = 3f;
phi_6827_ = _e1664;
} else {
let _e1669 = sbPx;
param_342 = vec3<f32>(0f, _e1421.y, _e1421.z);
param_343 = (_e1669 * _e919);
let _e1671 = sbShd_f((&param_342), (&param_343));
phi_6827_ = (_e1664 * (1f - _e1671));
}
let _e1675 = phi_6827_;
if _e917 {
let _e1677 = P_1[0u];
phi_6821_ = (_e1677 + 1.5f);
} else {
let _e1680 = P_1[2u];
phi_6821_ = _e1680;
}
let _e1682 = phi_6821_;
if _e917 {
let _e1685 = sbL[0u];
phi_6828_ = _e1685;
} else {
let _e1687 = sbL[2u];
phi_6828_ = _e1687;
}
let _e1689 = phi_6828_;
param_344 = _e1682;
let _e1691 = P_1[1u];
param_345 = _e1691;
param_346 = _e919;
param_347 = _e1675;
param_348 = max(_e1663, 0f);
param_349 = _e1689;
param_350 = _e917;
let _e1692 = sbFront_f((&param_344), (&param_345), (&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
phi_6882_ = _e1692;
}
let _e1694 = phi_6882_;
phi_6881_ = _e1694;
}
let _e1696 = phi_6881_;
let _e1698 = local_11;
let _e1701 = local_12;
phi_6925_ = (_e1701 + (_e1696 * _e1698));
}
let _e1704 = phi_6925_;
phi_6936_ = _e1704;
if (_e1407 && _e1404) {
let _e1707 = ((_e870 - 0.6f) / _e872);
let _e1708 = sbO[1u];
let _e1709 = d_5[1u];
let _e1712 = ((_e1708 + (_e1709 * _e1707)) - _e881);
let _e1713 = sbO[1u];
let _e1714 = d_5[1u];
let _e1717 = ((_e1713 + (_e1714 * _e882)) - _e881);
let _e1724 = sbPx;
let _e1731 = local_13;
param_351 = 0f;
param_352 = 0f;
param_353 = -1f;
param_354 = 0.7f;
let _e1734 = sbLit_f((&param_351), (&param_352), (&param_353), (&param_354));
phi_6936_ = mix(_e1704, (vec3<f32>(0.5f, 0.36f, 0.25f) * _e1734), vec3(((clamp(((min((max(_e1712, _e1717) + 0.25f), (0.12f - min(_e1712, _e1717))) * _e921) / (_e1724 * _e1707)), 0f, 1f) * step(0f, _e1707)) * select(_e1731, 0f, _e1198))));
}
let _e1739 = phi_6936_;
param_355 = _e1739;
param_356 = _e745;
param_357 = min(_e919, _e892);
let _e1741 = sbWash_f((&param_355), (&param_356), (&param_357));
param_358 = (_e1741 * 1.1f);
let _e1743 = screenOf_f((&param_358));
return _e1743;
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_359: f32;
var phi_6947_: f32;
let _e457 = given.uStand[0u];
param_359 = _e457;
let _e458 = rot_f((&param_359));
let _e459 = (*p_4);
(*p_4) = (_e458 * _e459);
let _e463 = given.uBend[0u];
if (_e463 > 1.5f) {
let _e465 = (6.2831855f / _e463);
let _e466 = (*p_4);
let _e467 = length(_e466);
if (_e467 > 0.00001f) {
let _e470 = (*p_4)[1u];
let _e472 = (*p_4)[0u];
phi_6947_ = atan2(_e470, _e472);
} else {
phi_6947_ = 0f;
}
let _e475 = phi_6947_;
let _e482 = abs(((_e475 - (floor((_e475 / _e465)) * _e465)) - (3.1415927f / _e463)));
(*p_4) = (vec2<f32>(cos(_e482), sin(_e482)) * _e467);
}
let _e489 = given.uBend[1u];
let _e491 = (*p_4);
let _e492 = (*p_4);
let _e497 = (*p_4);
(*p_4) = (_e497 * max(0.2f, (1f + ((0.55f * _e489) * dot(_e491, _e492)))));
let _e501 = given.uBend[2u];
let _e504 = (*p_4)[1u];
let _e507 = given.uTime;
let _e511 = (*p_4)[1u];
let _e519 = (*p_4)[0u];
let _e524 = (*p_4)[0u];
let _e533 = (*p_4);
(*p_4) = (_e533 + (vec2<f32>((sin(((_e504 * 9f) + (_e507 * 0.53f))) + (0.6f * sin(((_e511 * 21f) - (_e507 * 0.71f))))), (sin(((_e519 * 8f) - (_e507 * 0.47f))) + (0.6f * sin(((_e524 * 19f) + (_e507 * 0.67f)))))) * (0.02f * _e501)));
let _e535 = (*p_4);
let _e538 = given.uStand[3u];
let _e542 = given.uStand;
return ((_e535 / vec2(_e538)) + _e542.yz);
}
fn main_1() {
var param_360: vec2<f32>;
var param_361: vec2<f32>;
var param_362: vec3<f32>;
var param_363: vec2<f32>;
var param_364: vec3<f32>;
var param_365: f32;
var param_366: vec3<f32>;
var param_367: vec2<f32>;
var phi_6578_: vec2<f32>;
var phi_6579_: vec3<f32>;
let _e462 = gl_FragCoord_1[0u];
let _e465 = given.uRes[1u];
let _e467 = gl_FragCoord_1[1u];
let _e469 = gl_FragCoord_1;
let _e474 = vec4<f32>(_e462, (_e465 - _e467), _e469.z, _e469.w).xy;
let _e476 = given.uRes;
let _e480 = ((_e474 - (_e476 * 0.5f)) / vec2(_e465));
let _e482 = given.uSize;
let _e485 = (_e480 / vec2((0.5f + _e482)));
let _e487 = given.uWorld;
let _e488 = (_e487 > 0.5f);
phi_6578_ = _e485;
if _e488 {
param_360 = _e485;
let _e489 = worldStand_f((&param_360));
phi_6578_ = _e489;
}
let _e491 = phi_6578_;
param_361 = _e491;
let _e492 = render_f((&param_361));
let _e493 = max(_e492, vec3<f32>(0f, 0f, 0f));
phi_6579_ = _e493;
if _e488 {
param_362 = _e493;
param_363 = _e480;
let _e494 = worldColour_f((&param_362), (&param_363));
phi_6579_ = _e494;
}
let _e496 = phi_6579_;
param_364 = _e496;
let _e498 = given.uHue;
param_365 = _e498;
let _e499 = hueShift_f((&param_364), (&param_365));
param_366 = _e499;
let _e500 = grade_f((&param_366));
let _e502 = given.uTime;
param_367 = (_e474 + vec2((fract(_e502) * 91.7f)));
let _e507 = hash21_f((&param_367));
let _e512 = clamp((_e500 + vec3(((_e507 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e512.x, _e512.y, _e512.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
