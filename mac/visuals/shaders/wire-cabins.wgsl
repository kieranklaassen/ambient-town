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
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> wcW: vec3<f32>;
var<private> wcA: f32;
var<private> wcB: f32;
var<private> wcKz: vec4<f32>;
var<private> wcKw: vec4<f32>;
var<private> wcSag: vec3<f32>;
var<private> wcHz: f32;
var<private> wcSp: f32;
var<private> wcPh: f32;
var<private> wcTram: f32;
var<private> wcRnd: f32;
var<private> wcDim: vec3<f32>;
var<private> wcLit: vec3<f32>;
var<private> wcInk: vec3<f32>;
var<private> wcLow: vec3<f32>;
var<private> wcTop: vec3<f32>;
var<private> wcMid: vec3<f32>;
var<private> wcPx: f32;
var<private> wcClock: f32;
var<private> wcH: f32;
var<private> wcVil: vec4<f32>;
var<private> wcLc: f32;
var<private> wcOpen: f32;
var<private> wcVc: vec2<f32>;
var<private> wcMa: vec2<f32>;
var<private> wcDeep: vec3<f32>;
var<private> wcFh: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e490 = (*p);
(*p) = fract((_e490 * vec2<f32>(105.354f, 406.228f)));
let _e493 = (*p);
let _e494 = (*p);
let _e497 = (*p);
(*p) = (_e497 + vec2(dot(_e493, (_e494 + vec2<f32>(47.04f, 47.04f)))));
let _e501 = (*p)[0u];
let _e503 = (*p)[1u];
return fract((_e501 * _e503));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e490 = (*c);
let _e498 = (*c)[2u];
let _e502 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e490.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e502)) * _e498);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e492 = (*c_1);
let _e497 = (*c_1);
let _e503 = (*c_1)[2u];
let _e505 = (*c_1)[1u];
let _e508 = mix(vec4<f32>(_e492.z, _e492.y, -1f, 0.6666667f), vec4<f32>(_e497.y, _e497.z, 0f, -0.33333334f), vec4(step(_e503, _e505)));
q = _e508;
let _e511 = (*c_1)[0u];
let _e516 = (*c_1)[0u];
let _e521 = q[0u];
let _e522 = (*c_1)[0u];
r = mix(vec4<f32>(_e508.x, _e508.y, _e508.w, _e511), vec4<f32>(_e516, _e508.y, _e508.z, _e508.x), vec4(step(_e521, _e522)));
let _e527 = r[0u];
let _e529 = r[3u];
let _e531 = r[1u];
let _e533 = (_e527 - min(_e529, _e531));
let _e535 = r[2u];
let _e536 = r[3u];
let _e537 = r[1u];
let _e544 = r[0u];
let _e547 = r[0u];
return vec3<f32>(abs((_e535 + ((_e536 - _e537) / ((6f * _e533) + 0.000001f)))), (_e533 / (_e544 + 0.000001f)), _e547);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6959_: bool;
let _e494 = given.uCalm;
let _e495 = (_e494 <= 0f);
phi_6959_ = _e495;
if _e495 {
let _e497 = given.uPull;
phi_6959_ = (_e497 <= 0f);
}
let _e500 = phi_6959_;
if _e500 {
let _e501 = (*c_2);
return _e501;
}
let _e502 = (*c_2);
param = _e502;
let _e503 = gradeToHsv_f((&param));
h = _e503;
let _e505 = given.uArcMid;
let _e507 = given.uArcWide;
let _e509 = h[0u];
let _e517 = h[1u];
let _e520 = h[2u];
param_1 = vec3<f32>(fract((_e505 + (_e507 * sin((6.2831855f * (_e509 - 0.32f)))))), (_e517 * 0.9f), _e520);
let _e522 = gradeToRgb_f((&param_1));
let _e523 = (*c_2);
let _e525 = given.uPull;
(*c_2) = mix(_e523, _e522, vec3(_e525));
let _e528 = (*c_2);
let _e530 = (*c_2);
(*c_2) = mix(_e530, vec3(dot(_e528, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e494));
let _e534 = min(_e494, 0.5f);
let _e535 = (*c_2);
return ((_e535 * (1f - (0.2f * _e534))) + vec3((0.024f * _e534)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e491 = (*turn);
let _e492 = (_e491 * 6.2831855f);
let _e493 = cos(_e492);
let _e494 = (*c_3);
let _e496 = (*c_3);
let _e501 = (*c_3);
return (((_e494 * _e493) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e496) * sin(_e492))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e501)) * (1f - _e493)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e490 = (*c_4);
return dot(_e490, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7481_: f32;
var phi_7482_: vec3<f32>;
var phi_7483_: f32;
let _e494 = (*c_5);
let _e498 = given.uTouch[0u];
(*c_5) = (min(_e494, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e498)));
let _e502 = (*c_5);
let _e505 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e502, vec3((1f + (select(1.1f, 0.7f, (_e505 < 0f)) * _e505)))), vec3<f32>(0f, 0f, 0f));
let _e513 = (*c_5);
param_2 = _e513;
let _e514 = worldLight_f((&param_2));
let _e517 = given.uTouch[3u];
phi_7481_ = _e514;
if (_e517 > 0f) {
let _e519 = (*c_5);
(*c_5) = max((_e519 + vec3((_e517 * (1f - (2f * min(_e514, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e527 = (*c_5);
param_3 = _e527;
let _e528 = worldLight_f((&param_3));
phi_7481_ = _e528;
}
let _e530 = phi_7481_;
let _e532 = given.uToned;
if (_e532 > 0f) {
let _e534 = clamp(_e530, 0f, 1f);
if (_e534 < 0.5f) {
let _e538 = given.uTones[0i];
let _e541 = given.uTones[1i];
phi_7482_ = mix(_e538, _e541, vec3(smoothstep(0f, 0.5f, _e534)));
} else {
let _e547 = given.uTones[1i];
let _e550 = given.uTones[2i];
phi_7482_ = mix(_e547, _e550, vec3(smoothstep(0.5f, 1f, _e534)));
}
let _e555 = phi_7482_;
let _e556 = (*c_5);
(*c_5) = mix(_e556, _e555, vec3(_e532));
}
let _e559 = (*c_5);
param_4 = _e559;
let _e560 = worldLight_f((&param_4));
let _e562 = (*c_5);
let _e565 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e560), _e562, vec3((1f + (select(1.2f, 1f, (_e565 < 0f)) * _e565)))), vec3<f32>(0f, 0f, 0f));
let _e575 = given.uMist[3u];
if (_e575 > 0f) {
let _e578 = (*p_1)[1u];
let _e580 = clamp((0.5f + _e578), 0f, 1f);
let _e582 = given.uMistFrom;
if (_e582 < 0f) {
phi_7483_ = mix(1f, (1f - _e580), -(_e582));
} else {
phi_7483_ = mix(1f, _e580, _e582);
}
let _e589 = phi_7483_;
let _e590 = (*c_5);
let _e592 = given.uMist;
(*c_5) = mix(_e590, _e592.xyz, vec3(clamp((_e575 * mix(1f, (1.4f * _e589), abs(_e582))), 0f, 1f)));
}
let _e601 = (*c_5);
let _e603 = given.uEdge;
let _e604 = (*p_1);
return (_e601 * (1f - (_e603 * smoothstep(0.3f, 1.05f, length((_e604 * vec2<f32>(0.8f, 1.1f)))))));
}
fn wcR_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e492 = (*x);
let _e493 = (*a);
let _e495 = (*b);
let _e496 = (*a);
(*x) = clamp(((_e492 - _e493) / (_e495 - _e496)), 0f, 1f);
let _e500 = (*x);
let _e501 = (*x);
let _e503 = (*x);
return ((_e500 * _e501) * (3f - (2f * _e503)));
}
fn wcIn_f(e: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e494 = (*e);
param_5 = -(_e494);
let _e496 = (*e);
param_6 = _e496;
let _e497 = (*d);
param_7 = _e497;
let _e498 = wcR_f((&param_5), (&param_6), (&param_7));
return (1f - _e498);
}
fn wcStation_f(col: ptr<function, vec3<f32>>, b_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var phi_7185_: vec3<f32>;
let _e497 = (*b_1)[1u];
if (_e497 > 0.013f) {
let _e499 = wcLit;
phi_7185_ = (_e499 * vec3<f32>(0.66f, 0.24f, 0.18f));
} else {
let _e501 = wcLit;
param_8 = -0.012f;
param_9 = 0.006f;
let _e503 = (*b_1)[1u];
param_10 = _e503;
let _e504 = wcR_f((&param_8), (&param_9), (&param_10));
phi_7185_ = mix((_e501 * 0.6f), vec3<f32>(1f, 0.74f, 0.4f), vec3(_e504));
}
let _e508 = phi_7185_;
let _e509 = (*col);
let _e511 = (*b_1)[0u];
let _e514 = (*b_1)[1u];
let _e518 = (*b_1)[1u];
let _e520 = (*b_1)[0u];
let _e524 = (*b_1)[1u];
let _e528 = wcPx;
param_11 = _e528;
param_12 = min(max((abs(_e511) - 0.021f), (abs(_e514) - 0.015f)), max(((_e518 - 0.036f) + (0.75f * abs(_e520))), (0.013f - _e524)));
let _e529 = wcIn_f((&param_11), (&param_12));
(*col) = mix(_e509, _e508, vec3(_e529));
let _e532 = (*col);
let _e534 = wcW[1u];
let _e537 = given.uMic;
let _e541 = (*b_1);
let _e542 = length(_e541);
return (_e532 + ((vec3<f32>(1f, 0.74f, 0.4f) * ((0.12f * _e534) + (0.5f * _e537))) * exp((_e542 * -28f))));
}
fn wcWire_f(z: ptr<function, f32>) -> f32 {
var e_1: vec4<f32>;
var phi_7137_: vec4<f32>;
var phi_7138_: vec4<f32>;
var phi_7139_: f32;
var phi_7140_: f32;
let _e492 = wcKz[1u];
let _e493 = (*z);
let _e496 = wcKz[2u];
let _e497 = (*z);
let _e499 = (step(_e492, _e493) + step(_e496, _e497));
let _e500 = (_e499 < 0.5f);
if _e500 {
let _e501 = wcKz;
let _e503 = wcKw;
phi_7138_ = vec4<f32>(_e501.x, _e501.y, _e503.x, _e503.y);
} else {
if (_e499 < 1.5f) {
let _e511 = wcKz;
let _e513 = wcKw;
phi_7137_ = vec4<f32>(_e511.y, _e511.z, _e513.y, _e513.z);
} else {
let _e520 = wcKz;
let _e522 = wcKw;
phi_7137_ = vec4<f32>(_e520.z, _e520.w, _e522.z, _e522.w);
}
let _e530 = phi_7137_;
phi_7138_ = _e530;
}
let _e532 = phi_7138_;
e_1 = _e532;
let _e533 = (*z);
let _e535 = e_1[0u];
let _e538 = e_1[1u];
let _e539 = e_1[0u];
let _e542 = clamp(((_e533 - _e535) / (_e538 - _e539)), 0f, 1f);
if _e500 {
let _e544 = wcSag[0u];
phi_7140_ = _e544;
} else {
if (_e499 < 1.5f) {
let _e547 = wcSag[1u];
phi_7139_ = _e547;
} else {
let _e549 = wcSag[2u];
phi_7139_ = _e549;
}
let _e551 = phi_7139_;
phi_7140_ = _e551;
}
let _e553 = phi_7140_;
let _e554 = wcHz;
let _e556 = e_1[2u];
let _e558 = e_1[3u];
let _e565 = (*z);
return (_e554 + ((mix(_e556, _e558, _e542) - (((4f * _e542) * (1f - _e542)) * _e553)) / _e565));
}
fn wcHang_f(z_1: ptr<function, f32>) -> vec2<f32> {
var param_13: f32;
let _e491 = wcB;
let _e492 = wcA;
let _e493 = (*z_1);
let _e496 = (*z_1);
param_13 = _e496;
let _e497 = wcWire_f((&param_13));
return vec2<f32>((_e491 + (_e492 / _e493)), _e497);
}
fn wcBox_f(q_1: ptr<function, vec2<f32>>, h_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
let _e492 = (*q_1);
let _e494 = (*h_1);
let _e496 = (*r_1);
(*q_1) = ((abs(_e492) - _e494) + vec2(_e496));
let _e499 = (*q_1);
let _e503 = (*q_1)[0u];
let _e505 = (*q_1)[1u];
let _e509 = (*r_1);
return ((length(max(_e499, vec2<f32>(0f, 0f))) + min(max(_e503, _e505), 0f)) - _e509);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e490 = (*k);
(*k) = clamp(_e490, 0f, 4f);
let _e492 = (*k);
let _e494 = i32(floor(_e492));
let _e497 = given.uKind[_e494];
let _e502 = given.uKind[min((_e494 + 1i), 4i)];
let _e503 = (*k);
return mix(_e497, _e502, vec3(fract(_e503)));
}
fn wcPaint_f(id: ptr<function, f32>) -> f32 {
let _e490 = (*id);
let _e491 = (_e490 + 2f);
return (_e491 - (floor((_e491 / 3f)) * 3f));
}
fn wcCabin_f(q_2: ptr<function, vec2<f32>>, e_2: ptr<function, f32>, id_1: ptr<function, f32>, lit: ptr<function, f32>, lamp: ptr<function, vec3<f32>>, door: ptr<function, f32>) -> vec4<f32> {
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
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
var phi_7148_: vec3<f32>;
var phi_7149_: vec3<f32>;
var phi_7150_: f32;
var phi_7151_: f32;
var phi_7152_: f32;
let _e528 = wcTram;
let _e531 = wcRnd;
let _e533 = ((0.5f + (0.22f * _e528)) - (0.06f * _e531));
let _e534 = wcRnd;
let _e537 = wcTram;
let _e539 = ((0.37f + (0.06f * _e534)) - (0.03f * _e537));
let _e540 = (*id_1);
param_14 = _e540;
let _e541 = wcPaint_f((&param_14));
let _e542 = (_e541 < 0.5f);
if _e542 {
phi_7148_ = vec3<f32>(0.88f, 0.2f, 0.1f);
} else {
phi_7148_ = select(vec3<f32>(0.2f, 0.39f, 0.5f), vec3<f32>(0.93f, 0.87f, 0.74f), vec3((_e541 < 1.5f)));
}
let _e547 = phi_7148_;
let _e550 = given.uOwn[6i];
let _e551 = abs(_e550);
phi_7149_ = _e547;
if (_e551 > 0f) {
let _e553 = (*id_1);
param_15 = (_e553 - (floor((_e553 / 5f)) * 5f));
let _e558 = kindColour_f((&param_15));
phi_7149_ = mix(_e547, (_e558 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e558 * 0.55f))), vec3((0.85f * _e551)));
}
let _e566 = phi_7149_;
let _e568 = (*q_2)[0u];
let _e570 = (*q_2)[1u];
let _e577 = wcRnd;
let _e583 = (*q_2)[1u];
let _e588 = (*q_2)[0u];
let _e591 = (*q_2)[1u];
let _e597 = (*q_2)[1u];
let _e603 = (*q_2)[0u];
let _e606 = (*q_2)[1u];
let _e611 = (*e_2);
param_16 = _e611;
param_17 = min(min(max((abs((_e568 - ((0.09f * sin((3.1415927f * clamp((_e570 * -1.8181818f), 0f, 1f)))) * (1f - _e577)))) - 0.026f), (abs((_e583 + 0.29f)) - 0.29f)), (length(vec2<f32>((abs(_e588) - 0.11f), (_e591 - 0.045f))) - 0.05f)), max((abs((abs((_e597 + 0.265f)) - 0.265f)) - 0.033f), ((abs(_e603) - 0.16f) + (0.3f * _e606))));
let _e612 = wcIn_f((&param_16), (&param_17));
let _e613 = (-0.36f * _e533);
let _e614 = (*q_2)[0u];
let _e615 = (_e614 - _e613);
let _e616 = (*q_2)[1u];
let _e626 = (((_e616 + 0.55f) + _e539) / ((1f - (0.13f * max(_e615, 0f))) - (0.28f * max(-(_e615), 0f))));
let _e627 = (_e626 / _e539);
let _e628 = wcRnd;
param_18 = (0.035f + (0.1f * _e628));
param_19 = _e615;
let _e631 = wcIn_f((&param_18), (&param_19));
let _e632 = (1f - _e631);
let _e633 = (*q_2)[0u];
let _e634 = -(_e627);
let _e641 = wcRnd;
let _e644 = wcTram;
param_20 = vec2<f32>((_e633 * (1f + (0.1f * clamp(_e634, 0f, 1f)))), _e626);
param_21 = vec2<f32>(_e533, _e539);
param_22 = ((0.14f + (0.25f * _e641)) - (0.1f * _e644));
let _e647 = wcBox_f((&param_20), (&param_21), (&param_22));
let _e648 = (*e_2);
param_23 = _e648;
param_24 = _e647;
let _e649 = wcIn_f((&param_23), (&param_24));
let _e650 = wcDim;
let _e652 = wcLit;
let _e653 = wcDim;
let _e659 = (mix((_e650 * 0.86f), mix(_e652, _e653, vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(_e632)) * (0.86f + (0.16f * _e627)));
let _e668 = (*e_2);
param_25 = _e668;
param_26 = (abs((_e626 + (0.5f * _e539))) - 0.03f);
let _e669 = wcIn_f((&param_25), (&param_26));
let _e673 = wcInk;
param_27 = 0.8f;
param_28 = 0.88f;
param_29 = _e634;
let _e674 = wcR_f((&param_27), (&param_28), (&param_29));
let _e678 = wcLit;
param_30 = 0.8f;
param_31 = 0.86f;
param_32 = _e627;
let _e679 = wcR_f((&param_30), (&param_31), (&param_32));
let _e683 = (_e533 - _e613);
let _e684 = (_e615 / _e683);
let _e685 = (_e684 * 3f);
let _e687 = clamp(floor(_e685), 0f, 2f);
let _e689 = (_e615 > 0f);
if ((_e689 && (_e687 > 0.5f)) && (_e687 < 1.5f)) {
let _e694 = (*door);
phi_7150_ = (0.1f + (0.26f * _e694));
} else {
phi_7150_ = 0f;
}
let _e698 = phi_7150_;
if _e689 {
phi_7151_ = (((_e685 - _e687) - 0.5f) * (_e683 * 0.33333334f));
} else {
phi_7151_ = (_e615 + (0.5f * (_e533 + _e613)));
}
let _e706 = phi_7151_;
if _e689 {
phi_7152_ = (_e683 * 0.14f);
} else {
phi_7152_ = (0.36f * (_e533 + _e613));
}
let _e715 = phi_7152_;
param_33 = vec2<f32>(_e706, (_e626 + ((_e698 - 0.2f) * _e539)));
param_34 = vec2<f32>(_e715, ((0.46f + _e698) * _e539));
param_35 = 0.05f;
let _e719 = wcBox_f((&param_33), (&param_34), (&param_35));
let _e720 = wcLow;
let _e721 = wcTop;
let _e722 = wcMid;
param_36 = -0.3f;
param_37 = 0.75f;
param_38 = (_e627 + (0.25f * _e684));
let _e726 = wcR_f((&param_36), (&param_37), (&param_38));
let _e729 = wcLit;
param_39 = 0.03f;
param_40 = (abs((fract((((_e684 * 1.2f) + (_e626 * 0.8f)) + 0.3f)) - 0.5f)) - 0.15f);
let _e738 = wcIn_f((&param_39), (&param_40));
let _e744 = (*lamp);
let _e752 = (*lit);
let _e760 = vec2<f32>(((abs((_e684 - 0.5f)) - 0.33f) * 0.62f), (_e626 - 0.03f));
let _e761 = wcInk;
let _e768 = (*e_2);
param_41 = _e768;
param_42 = min((length(_e760) - 0.045f), (length((_e760 + vec2<f32>(0f, 0.16f))) - 0.095f));
let _e769 = wcIn_f((&param_41), (&param_42));
let _e771 = (*door);
let _e779 = (*e_2);
param_43 = _e779;
param_44 = (_e719 - 0.015f);
let _e780 = wcIn_f((&param_43), (&param_44));
let _e784 = (*e_2);
param_45 = _e784;
param_46 = _e719;
let _e785 = wcIn_f((&param_45), (&param_46));
let _e788 = wcInk;
let _e789 = wcLit;
let _e791 = (*q_2)[0u];
let _e796 = max(_e612, _e649);
let _e800 = mix(mix(_e788, (_e789 * 0.6f), vec3((0.2f * step(0f, _e791)))), mix((mix(mix(mix((_e566 * _e659), (select(vec3<f32>(0.8f, 0.22f, 0.12f), vec3<f32>(0.95f, 0.9f, 0.8f), vec3(_e542)) * _e659), vec3((0.9f * _e669))), _e673, vec3((0.75f * _e674))), _e678, vec3((0.6f * _e679))) * (1f - (0.5f * _e780))), mix(mix((mix(mix(_e720, mix(_e721, _e722, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e726)), _e729, vec3((0.5f * _e738))) * mix(0.72f, 0.96f, _e632)), (mix(_e744, vec3<f32>(1f, 0.97f, 0.86f), vec3((0.25f * clamp(_e627, 0f, 1f)))) * (0.85f + (0.25f * _e627))), vec3(_e752)), _e761, vec3((((0.6f * _e769) * (1f - _e771)) * step(0f, _e615)))), vec3(_e785)), vec3((_e649 / max(_e796, 0.001f))));
return vec4<f32>(_e800.x, _e800.y, _e800.z, _e796);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e490 = (*a_1);
let _e491 = cos(_e490);
let _e492 = (*a_1);
let _e493 = sin(_e492);
return mat2x2<f32>(vec2<f32>(_e491, -(_e493)), vec2<f32>(_e493, _e491));
}
fn wcLamp_f(id_2: ptr<function, f32>) -> vec4<f32> {
var param_47: f32;
var c_6: vec3<f32>;
var param_48: f32;
var phi_7141_: f32;
var phi_7142_: f32;
var phi_7143_: f32;
var phi_7144_: f32;
var phi_7145_: f32;
var phi_7146_: vec3<f32>;
var phi_7147_: vec3<f32>;
let _e494 = given.uVar;
if (_e494 < 0.5f) {
phi_7141_ = 3f;
} else {
let _e496 = (*id_2);
param_47 = _e496;
let _e497 = wcPaint_f((&param_47));
phi_7141_ = _e497;
}
let _e499 = phi_7141_;
let _e500 = (*id_2);
let _e504 = (_e500 - (floor((_e500 / 5f)) * 5f));
if (_e504 < 0.5f) {
let _e507 = given.uDrone;
phi_7145_ = _e507;
} else {
if (_e504 < 1.5f) {
let _e510 = given.uPad;
phi_7144_ = _e510;
} else {
if (_e504 < 2.5f) {
let _e513 = given.uTexture;
phi_7143_ = _e513;
} else {
if (_e504 < 3.5f) {
let _e516 = given.uPhrase;
phi_7142_ = _e516;
} else {
let _e518 = given.uHits;
phi_7142_ = _e518;
}
let _e520 = phi_7142_;
phi_7143_ = _e520;
}
let _e522 = phi_7143_;
phi_7144_ = _e522;
}
let _e524 = phi_7144_;
phi_7145_ = _e524;
}
let _e526 = phi_7145_;
param_48 = _e504;
let _e527 = kindColour_f((&param_48));
c_6 = _e527;
if (_e499 < 0.5f) {
phi_7147_ = vec3<f32>(1f, 0.68f, 0.28f);
} else {
if (_e499 < 1.5f) {
phi_7146_ = vec3<f32>(1f, 0.45f, 0.46f);
} else {
phi_7146_ = select(vec3<f32>(1f, 0.74f, 0.4f), vec3<f32>(0.42f, 0.9f, 0.62f), vec3((_e499 < 2.5f)));
}
let _e534 = phi_7146_;
phi_7147_ = _e534;
}
let _e536 = phi_7147_;
let _e538 = c_6[0u];
let _e540 = c_6[1u];
let _e542 = c_6[2u];
let _e550 = mix(_e536, (_e527 / vec3(max(max(_e538, max(_e540, _e542)), 0.2f))), vec3((0.5f * _e526)));
return vec4<f32>(_e550.x, _e550.y, _e550.z, _e526);
}
fn wcThere_f(z_2: ptr<function, f32>) -> f32 {
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
param_49 = 0.5f;
param_50 = 0.62f;
let _e496 = (*z_2);
param_51 = _e496;
let _e497 = wcR_f((&param_49), (&param_50), (&param_51));
let _e499 = wcKz[3u];
let _e501 = wcKz[3u];
param_52 = (_e499 - 0.5f);
param_53 = (_e501 - 0.15f);
let _e503 = (*z_2);
param_54 = _e503;
let _e504 = wcR_f((&param_52), (&param_53), (&param_54));
return (_e497 * (1f - _e504));
}
fn wcNear_f(z_3: ptr<function, f32>, more: ptr<function, f32>) -> vec2<f32> {
let _e491 = (*z_3);
let _e493 = wcSp;
let _e495 = wcPh;
let _e500 = (*more);
let _e501 = (floor(((((_e491 - 0.5f) / _e493) - fract(_e495)) + 0.5f)) + _e500);
let _e502 = wcSp;
let _e503 = wcPh;
let _e508 = wcPh;
return vec2<f32>((0.5f + (_e502 * (_e501 + fract(_e503)))), (_e501 - floor(_e508)));
}
fn wcZ_f(x_1: ptr<function, f32>) -> f32 {
let _e490 = wcA;
let _e492 = (*x_1);
let _e493 = wcB;
let _e495 = wcA;
return (abs(_e490) / max(((_e492 - _e493) * sign(_e495)), 0.02f));
}
fn wcLine_f(col_1: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, lit0_: ptr<function, f32>) -> vec3<f32> {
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
var k_1: vec2<f32>;
var param_68: f32;
var param_69: f32;
var q_3: vec2<f32>;
var param_70: f32;
var param_71: f32;
var lamp_1: vec4<f32>;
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
var c_7: vec4<f32>;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: f32;
var phi_7156_: i32;
var phi_1587_: bool;
var phi_7157_: i32;
var phi_1761_: bool;
var phi_1769_: bool;
var phi_1778_: bool;
var phi_1779_: bool;
var phi_1797_: bool;
let _e531 = (*p_2)[0u];
param_55 = _e531;
let _e532 = wcZ_f((&param_55));
let _e534 = wcKz[3u];
param_56 = min(_e532, _e534);
let _e536 = wcWire_f((&param_56));
let _e538 = (*p_2)[1u];
let _e540 = ((_e538 - _e536) * _e532);
phi_7156_ = 0i;
loop {
let _e542 = phi_7156_;
let _e543 = (_e542 < 1i);
phi_1587_ = _e543;
if _e543 {
let _e544 = wcKz[3u];
phi_1587_ = (((_e532 < (_e544 + 1f)) && (_e540 < 0.12f)) && (_e540 > -0.5f));
}
let _e552 = phi_1587_;
if _e552 {
let _e553 = (*p_2)[0u];
param_57 = (_e553 + 0.004f);
let _e555 = wcZ_f((&param_57));
let _e556 = wcKz[3u];
param_58 = min(_e555, _e556);
let _e558 = wcWire_f((&param_58));
let _e560 = ((_e558 - _e536) * 249.99998f);
let _e561 = (*p_2)[1u];
let _e567 = (abs((_e561 - _e536)) / sqrt((1f + (_e560 * _e560))));
let _e568 = wcKz[3u];
param_59 = (_e568 + 0.6f);
let _e570 = wcKz[3u];
param_60 = _e570;
param_61 = _e532;
let _e571 = wcR_f((&param_59), (&param_60), (&param_61));
let _e573 = wcPx;
let _e575 = max((0.0032f / _e532), (0.5f * _e573));
let _e576 = (*col_1);
let _e577 = wcInk;
let _e579 = wcPx;
param_62 = (_e575 + (1.4f * _e579));
param_63 = _e575;
param_64 = _e567;
let _e582 = wcR_f((&param_62), (&param_63), (&param_64));
(*col_1) = mix(_e576, _e577, vec3(((0.9f * _e571) * _e582)));
let _e589 = given.uTime;
let _e593 = (((1f / _e532) - 1.265f) + (fract((_e589 * 0.02f)) * 1.43f));
let _e597 = given.uHits;
let _e598 = (1f - _e597);
let _e600 = ((_e532 - 1f) - (2.6f * _e598));
let _e602 = (*col_1);
let _e603 = wcLit;
let _e605 = (0.4f * _e575);
let _e606 = wcPx;
param_65 = (_e605 + (1.2f * _e606));
param_66 = _e605;
param_67 = _e567;
let _e609 = wcR_f((&param_65), (&param_66), (&param_67));
let _e612 = given.uMid;
(*col_1) = mix(_e602, mix(_e603, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((_e571 * _e609) * clamp((((0.5f + (0.5f * _e612)) * exp(((_e593 * -7f) * (_e593 * 7f)))) + (_e597 * exp(((_e600 * -2.5f) * (_e600 * 2.5f))))), 0f, 1f))));
param_68 = _e532;
param_69 = 0f;
let _e628 = wcNear_f((&param_68), (&param_69));
k_1 = _e628;
let _e629 = (*p_2);
let _e631 = k_1[0u];
param_70 = max(_e631, 0.3f);
let _e633 = wcHang_f((&param_70));
let _e634 = (_e629 - _e633);
q_3 = _e634;
let _e635 = k_1[0u];
param_71 = _e635;
let _e636 = wcThere_f((&param_71));
let _e637 = k_1[0u];
let _e638 = max(_e637, 0.3f);
let _e639 = (0.235f / _e638);
phi_7157_ = 0i;
loop {
let _e641 = phi_7157_;
let _e642 = (_e641 < 1i);
phi_1779_ = _e642;
if _e642 {
let _e643 = (_e636 > 0f);
phi_1761_ = _e643;
if _e643 {
let _e645 = q_3[0u];
phi_1761_ = (abs(_e645) < _e639);
}
let _e649 = phi_1761_;
phi_1769_ = _e649;
if _e649 {
let _e651 = q_3[1u];
phi_1769_ = (_e651 < (0.03525f / _e638));
}
let _e655 = phi_1769_;
phi_1778_ = _e655;
if _e655 {
let _e657 = q_3[1u];
phi_1778_ = (_e657 > (-0.37600002f / _e638));
}
let _e661 = phi_1778_;
phi_1779_ = _e661;
}
let _e663 = phi_1779_;
if _e663 {
let _e665 = k_1[1u];
param_72 = _e665;
let _e666 = wcLamp_f((&param_72));
lamp_1 = _e666;
let _e668 = given.uVar;
let _e669 = (_e668 > 0.5f);
phi_1797_ = _e669;
if _e669 {
let _e670 = k_1[1u];
phi_1797_ = (abs(((_e670 - (floor((_e670 / 5f)) * 5f)) - 2f)) < 0.5f);
}
let _e679 = phi_1797_;
let _e680 = select(0f, 1f, _e679);
param_73 = 0.7f;
param_74 = 0.95f;
let _e681 = k_1[0u];
param_75 = _e681;
let _e682 = wcR_f((&param_73), (&param_74), (&param_75));
param_76 = 2.6f;
param_77 = 1.9f;
let _e683 = k_1[0u];
param_78 = _e683;
let _e684 = wcR_f((&param_76), (&param_77), (&param_78));
let _e685 = (_e682 * _e684);
let _e687 = given.uPhrase;
let _e690 = wcClock;
let _e692 = k_1[1u];
let _e704 = wcClock;
let _e706 = k_1[1u];
let _e711 = (*col_1);
let _e712 = (_e685 * _e597);
let _e714 = vec2(_e639);
param_79 = 0.85f;
param_80 = 0.2f;
param_81 = length(((_e634 / _e714) + vec2<f32>(0f, 0.8f)));
let _e718 = wcR_f((&param_79), (&param_80), (&param_81));
(*col_1) = mix(_e711, vec3<f32>(1f, 0.896f, 0.76f), vec3(((_e712 * 0.8f) * _e718)));
param_82 = ((((0.012f + (0.09f * _e687)) * sin(((_e690 * 0.8f) - (_e692 * 1.1f)))) + (((_e685 * 0.2f) * _e597) * sin((9.424778f * _e598)))) + ((_e680 * 0.1f) * sin(((_e704 * 0.4f) + _e706))));
let _e722 = rot_f((&param_82));
let _e725 = wcPx;
let _e728 = (*lit0_);
let _e730 = lamp_1[3u];
let _e732 = given.uEnergy;
let _e738 = given.uKeys;
param_83 = ((_e722 * _e634) / _e714);
param_84 = ((0.8f * _e725) / _e639);
let _e748 = k_1[1u];
param_85 = _e748;
param_86 = clamp((((_e728 + (_e730 * (0.35f + (0.6f * _e732)))) + (0.5f * _e738)) + _e712), 0f, 1f);
param_87 = (_e666.xyz * (0.85f + ((0.25f * _e685) * _e597)));
param_88 = _e680;
let _e749 = wcCabin_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
c_7 = _e749;
let _e750 = (*col_1);
let _e753 = c_7[3u];
(*col_1) = mix(_e750, _e749.xyz, vec3((_e753 * _e636)));
continue;
} else {
break;
}
continuing {
phi_7157_ = (_e641 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7156_ = (_e542 + 1i);
}
}
let _e759 = (*col_1);
return _e759;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_362_: bool;
var phi_369_: bool;
var phi_376_: bool;
let _e491 = (*uv)[0u];
let _e492 = (_e491 < 0f);
phi_362_ = _e492;
if !(_e492) {
let _e494 = (*uv)[0u];
phi_362_ = (_e494 > 1f);
}
let _e497 = phi_362_;
phi_369_ = _e497;
if !(_e497) {
let _e500 = (*uv)[1u];
phi_369_ = (_e500 < 0f);
}
let _e503 = phi_369_;
phi_376_ = _e503;
if !(_e503) {
let _e506 = (*uv)[1u];
phi_376_ = (_e506 > 1f);
}
let _e509 = phi_376_;
if _e509 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e510 = (*uv);
let _e511 = textureSample(uMapT, uMapS, _e510);
return _e511;
}
fn wcHash_f(n: ptr<function, f32>) -> f32 {
let _e490 = (*n);
(*n) = fract((_e490 * 0.1031f));
let _e493 = (*n);
let _e495 = (*n);
(*n) = (_e495 * (_e493 + 33.33f));
let _e497 = (*n);
let _e498 = (*n);
let _e500 = (*n);
(*n) = (_e500 * (_e497 + _e498));
let _e502 = (*n);
return fract(_e502);
}
fn wcN2_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
let _e495 = (*p_3);
let _e496 = floor(_e495);
let _e497 = (*p_3);
let _e498 = (_e497 - _e496);
let _e502 = ((_e498 * _e498) * (vec2<f32>(3f, 3f) - (_e498 * 2f)));
u = _e502;
param_89 = _e496;
let _e506 = hash21_f((&param_89));
param_90 = (_e496 + vec2<f32>(1f, 0f));
let _e508 = hash21_f((&param_90));
param_91 = (_e496 + vec2<f32>(0f, 1f));
let _e510 = hash21_f((&param_91));
param_92 = (_e496 + vec2<f32>(1f, 1f));
let _e512 = hash21_f((&param_92));
let _e515 = (((_e506 - _e508) - _e510) + _e512);
let _e516 = (_e508 - _e506);
let _e518 = u[0u];
let _e521 = (_e510 - _e506);
let _e523 = u[1u];
let _e526 = u[0u];
let _e528 = u[1u];
let _e535 = (((_e498 * 6f) * (vec2<f32>(1f, 1f) - _e498)) * (vec2<f32>(_e516, _e521) + (_e502.yx * _e515)));
return vec3<f32>((((_e506 + (_e516 * _e518)) + (_e521 * _e523)) + ((_e515 * _e526) * _e528)), _e535.x, _e535.y);
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
let _e495 = (*p_4);
let _e496 = floor(_e495);
let _e497 = (*p_4);
let _e498 = fract(_e497);
f = ((_e498 * _e498) * (vec2<f32>(3f, 3f) - (_e498 * 2f)));
param_93 = _e496;
let _e503 = hash21_f((&param_93));
param_94 = (_e496 + vec2<f32>(1f, 0f));
let _e505 = hash21_f((&param_94));
let _e507 = f[0u];
param_95 = (_e496 + vec2<f32>(0f, 1f));
let _e510 = hash21_f((&param_95));
param_96 = (_e496 + vec2<f32>(1f, 1f));
let _e512 = hash21_f((&param_96));
let _e513 = f[0u];
let _e516 = f[1u];
return mix(mix(_e503, _e505, _e507), mix(_e510, _e512, _e513), _e516);
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_97: vec2<f32>;
var param_98: vec2<f32>;
let _e492 = (*p_5);
param_97 = _e492;
let _e493 = hash21_f((&param_97));
let _e494 = (*p_5);
param_98 = ((_e494 + vec2(_e493)) + vec2<f32>(17.3f, 17.3f));
let _e498 = hash21_f((&param_98));
return vec2<f32>(_e493, _e498);
}
fn wcStars_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
let _e495 = (*p_6);
let _e496 = (_e495 * 44f);
let _e497 = floor(_e496);
param_99 = (_e497 + vec2<f32>(3f, 3f));
let _e499 = hash21_f((&param_99));
let _e501 = wcW[1u];
param_100 = _e497;
let _e507 = hash22_f((&param_100));
param_101 = 0.07f;
param_102 = 0f;
param_103 = length((((_e496 - _e497) - vec2<f32>(0.2f, 0.2f)) - (_e507 * 0.6f)));
let _e511 = wcR_f((&param_101), (&param_102), (&param_103));
return (((((vec3<f32>(0.8f, 0.87f, 1f) * _e501) * step(0.78f, _e499)) * _e511) * (_e499 - 0.55f)) * 2f);
}
fn wcN1s_f(x_2: ptr<function, f32>) -> vec2<f32> {
var param_104: f32;
var param_105: f32;
let _e492 = (*x_2);
let _e493 = floor(_e492);
let _e494 = (*x_2);
let _e495 = (_e494 - _e493);
param_104 = _e493;
let _e496 = wcHash_f((&param_104));
param_105 = (_e493 + 1f);
let _e498 = wcHash_f((&param_105));
return vec2<f32>(mix(_e496, _e498, ((_e495 * _e495) * (3f - (2f * _e495)))), ((((_e498 - _e496) * 6f) * _e495) * (1f - _e495)));
}
fn wcN1_f(x_3: ptr<function, f32>) -> f32 {
var param_106: f32;
let _e491 = (*x_3);
param_106 = _e491;
let _e492 = wcN1s_f((&param_106));
return _e492.x;
}
fn wcSlope_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var k_2: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var la: vec4<f32>;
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
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var aq: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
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
var w: vec2<f32>;
var n_1: vec3<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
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
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: vec2<f32>;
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
var wq: vec2<f32>;
var wi: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var heard: vec4<f32>;
var param_237: vec2<f32>;
var phi_7294_: f32;
var phi_7374_: vec3<f32>;
var phi_7306_: vec3<f32>;
var phi_7295_: i32;
var phi_7406_: f32;
var phi_7422_: vec3<f32>;
var phi_7416_: vec3<f32>;
var phi_7407_: i32;
var phi_4641_: bool;
var phi_7410_: bool;
var phi_4649_: bool;
var phi_4650_: bool;
var phi_7456_: vec3<f32>;
var phi_7455_: vec3<f32>;
var phi_7301_: vec3<f32>;
var phi_7296_: i32;
var phi_7404_: vec3<f32>;
var phi_7300_: vec3<f32>;
var phi_7297_: i32;
var phi_7400_: vec3<f32>;
var local: vec3<f32>;
var phi_7307_: f32;
var phi_7299_: vec3<f32>;
var phi_7298_: i32;
var phi_7311_: f32;
var phi_7312_: f32;
var local_1: vec3<f32>;
var phi_7349_: vec3<f32>;
var phi_7317_: i32;
var phi_5306_: bool;
var phi_7347_: vec3<f32>;
var phi_7321_: i32;
var phi_5362_: bool;
var phi_5383_: bool;
var phi_5384_: bool;
var phi_7385_: vec3<f32>;
var phi_7393_: f32;
var phi_7388_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var phi_7345_: vec3<f32>;
var phi_7328_: i32;
var phi_5889_: bool;
var phi_5895_: bool;
var phi_5899_: bool;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
let _e630 = (*p_7)[0u];
let _e632 = (*p_7)[0u];
let _e634 = (*p_7)[0u];
let _e637 = wcHz;
let _e639 = (*p_7)[0u];
param_107 = (_e639 * 3f);
let _e641 = wcN1_f((&param_107));
let _e646 = (*p_7)[1u];
let _e647 = (_e646 - (((0.07f * _e630) * _e632) - (0.03f * _e634)));
let _e648 = (_e647 - ((_e637 - 0.072f) + (0.02f * (_e641 - 0.5f))));
let _e649 = (*p_7)[0u];
let _e650 = wcB;
if (_e649 > (_e650 + 0.04f)) {
let _e653 = (*p_7)[0u];
param_108 = _e653;
let _e654 = wcZ_f((&param_108));
phi_7294_ = _e654;
} else {
phi_7294_ = 30f;
}
let _e656 = phi_7294_;
let _e657 = wcH;
let _e658 = wcHz;
let _e661 = (_e657 / max((_e658 - _e647), 0.03f));
let _e662 = (*p_7);
let _e663 = wcVc;
let _e665 = ((_e662 - _e663) * vec2<f32>(1f, 1.8f));
let _e666 = wcMid;
let _e667 = wcLow;
param_109 = 0.6f;
param_110 = -0.8f;
let _e668 = (*p_7)[0u];
param_111 = _e668;
let _e669 = wcR_f((&param_109), (&param_110), (&param_111));
let _e671 = mix(_e666, _e667, vec3(_e669));
let _e674 = given.uOwn[5i];
let _e675 = max(_e674, 0f);
let _e677 = wcW[0u];
let _e679 = (1f - (0.8f * _e677));
let _e680 = wcOpen;
let _e682 = clamp((1.6f * _e680), 0f, 1f);
let _e683 = dot(_e665, _e665);
let _e686 = exp((_e683 * -60f));
let _e688 = given.uDrone;
let _e693 = given.uOwn[1i];
let _e695 = ((0.1f + (0.25f * _e688)) + (0.2f * _e693));
phi_7374_ = vec3<f32>(0f, 0f, 0f);
phi_7306_ = vec3<f32>(0f, 0f, 0f);
phi_7295_ = 0i;
loop {
let _e697 = phi_7374_;
let _e699 = phi_7306_;
let _e701 = phi_7295_;
local = _e697;
local_1 = _e699;
local_2 = _e697;
local_3 = _e699;
local_4 = _e699;
local_5 = _e697;
local_6 = _e699;
if (_e701 < 4i) {
let _e703 = (_e701 < 1i);
if _e703 {
phi_7406_ = 0f;
} else {
phi_7406_ = (f32(_e701) - 2f);
}
let _e709 = phi_7406_;
param_112 = min(select(_e656, _e661, _e703), 14f);
param_113 = _e709;
let _e710 = wcNear_f((&param_112), (&param_113));
k_2 = _e710;
let _e712 = k_2[0u];
let _e713 = max(_e712, 0.3f);
let _e714 = (*p_7)[0u];
let _e715 = wcB;
let _e717 = wcA;
let _e719 = ((_e714 - _e715) - (_e717 / _e713));
let _e720 = k_2[0u];
param_114 = _e720;
let _e721 = wcThere_f((&param_114));
let _e723 = (_e661 - _e713);
let _e725 = vec2<f32>((_e719 * _e661), (_e723 * 0.8f));
phi_7422_ = _e697;
phi_7416_ = _e699;
phi_7407_ = 0i;
loop {
let _e727 = phi_7422_;
let _e729 = phi_7416_;
let _e731 = phi_7407_;
local_9 = _e727;
local_10 = _e729;
let _e732 = (_e731 < 1i);
phi_4650_ = _e732;
if _e732 {
let _e733 = (_e721 > 0f);
phi_4649_ = _e733;
if _e733 {
if _e703 {
let _e734 = (_e648 < 0f);
phi_4641_ = _e734;
if _e734 {
phi_4641_ = (dot(_e725, _e725) < 0.6f);
}
let _e738 = phi_4641_;
phi_7410_ = _e738;
} else {
phi_7410_ = ((abs(_e719) * _e713) < 0.4f);
}
let _e743 = phi_7410_;
phi_4649_ = _e743;
}
let _e745 = phi_4649_;
phi_4650_ = _e745;
}
let _e747 = phi_4650_;
if _e747 {
let _e749 = k_2[1u];
param_115 = _e749;
let _e750 = wcLamp_f((&param_115));
la = _e750;
param_116 = _e713;
let _e751 = wcWire_f((&param_116));
let _e753 = (_e751 - (0.3f / _e713));
let _e754 = (*p_7)[1u];
let _e756 = wcHz;
let _e758 = wcH;
let _e762 = ((_e753 - _e754) / max(((_e753 - _e756) + (_e758 / _e713)), 0.01f));
let _e765 = la[3u];
let _e768 = given.uEnergy;
param_117 = 2.6f;
param_118 = 1.9f;
param_119 = _e713;
let _e772 = wcR_f((&param_117), (&param_118), (&param_119));
let _e775 = given.uHits;
let _e779 = la;
la = (_e779 * ((_e721 * _e679) * ((0.6f + ((0.5f * _e765) * (0.5f + _e768))) + ((0.6f * _e772) * _e775))));
if _e703 {
let _e781 = la;
let _e783 = dot(_e725, _e725);
let _e789 = wcSp;
param_120 = 0.5f;
param_121 = 0.25f;
param_122 = (abs(_e723) / _e789);
let _e791 = wcR_f((&param_120), (&param_121), (&param_122));
phi_7456_ = (_e727 + ((_e781.xyz * exp((_e783 * -9f))) * _e791));
phi_7455_ = _e729;
} else {
let _e794 = la;
param_123 = 1f;
param_124 = 0.3f;
param_125 = ((abs(_e719) * _e713) / (0.09f + (0.26f * max(_e762, 0f))));
let _e803 = wcR_f((&param_123), (&param_124), (&param_125));
param_126 = 1.1f;
param_127 = 0.6f;
param_128 = _e762;
let _e805 = wcR_f((&param_126), (&param_127), (&param_128));
param_129 = 0f;
param_130 = 0.1f;
param_131 = _e762;
let _e807 = wcR_f((&param_129), (&param_130), (&param_131));
phi_7456_ = _e727;
phi_7455_ = (_e729 + ((((_e794.xyz * 0.46f) * _e803) * _e805) * _e807));
}
let _e811 = phi_7456_;
let _e813 = phi_7455_;
local_11 = _e811;
local_12 = _e813;
continue;
} else {
break;
}
continuing {
let _e1634 = local_11;
phi_7422_ = _e1634;
let _e1637 = local_12;
phi_7416_ = _e1637;
phi_7407_ = (_e731 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1626 = local_9;
phi_7374_ = _e1626;
let _e1629 = local_10;
phi_7306_ = _e1629;
phi_7295_ = (_e701 + 1i);
}
}
phi_7301_ = _e671;
phi_7296_ = 0i;
loop {
let _e817 = phi_7301_;
let _e819 = phi_7296_;
local_14 = _e817;
if ((_e819 < 1i) && (_e648 > -0.01f)) {
let _e823 = wcMid;
param_132 = 0f;
param_133 = 0.1f;
param_134 = _e648;
let _e824 = wcR_f((&param_132), (&param_133), (&param_134));
let _e827 = wcTop;
param_135 = 0.02f;
param_136 = 0.4f;
param_137 = _e648;
let _e828 = wcR_f((&param_135), (&param_136), (&param_137));
let _e831 = (*p_7);
param_138 = _e831;
let _e832 = wcStars_f((&param_138));
let _e833 = (mix(mix(_e671, _e823, vec3(_e824)), _e827, vec3(_e828)) + _e832);
let _e836 = given.uOwn[7i];
let _e838 = max(-(_e836), 0f);
phi_7404_ = _e833;
if (_e838 > 0f) {
let _e840 = (*p_7)[0u];
let _e842 = (*p_7)[0u];
let _e845 = given.uTime;
let _e851 = (*p_7)[1u];
let _e853 = (_e845 * 0.05f);
aq = vec2<f32>((((_e840 * 1.1f) + (0.16f * sin(((_e842 * 3f) + (_e845 * 0.03f))))) + (0.05f * sin(((_e851 * 7f) - _e853)))), _e648);
let _e859 = (*p_7)[0u];
let _e861 = (*p_7)[0u];
let _e870 = aq[1u];
let _e871 = (_e870 - (((_e859 * 0.2f) + (0.05f * sin(((_e861 * 5f) + (_e845 * 0.04f))))) + 0.06f));
let _e873 = aq[0u];
let _e875 = aq[0u];
param_139 = vec2<f32>(((_e873 * 26f) + (sin((_e875 * 9f)) * 2f)), (_e845 * 0.12f));
let _e882 = noise_f((&param_139));
let _e884 = aq[0u];
param_140 = vec2<f32>((_e884 * 5f), (_e853 + 4f));
let _e888 = noise_f((&param_140));
let _e894 = given.uKind[1i];
let _e898 = given.uKind[0i];
param_141 = 0.02f;
param_142 = 0.32f;
param_143 = _e871;
let _e900 = wcR_f((&param_141), (&param_142), (&param_143));
let _e902 = mix(mix(_e894, vec3<f32>(0.35f, 0.95f, 0.6f), vec3<f32>(0.45f, 0.45f, 0.45f)), mix(_e898, vec3<f32>(0.6f, 0.35f, 0.85f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e900));
param_144 = -0.03f;
param_145 = 0.03f;
param_146 = _e871;
let _e906 = wcR_f((&param_144), (&param_145), (&param_146));
let _e908 = max(_e871, 0f);
let _e914 = given.uPad;
let _e918 = given.uMid;
phi_7404_ = (_e833 + ((((((_e902 * _e902) * _e838) * (0.35f + ((0.65f * _e882) * (0.5f + _e888)))) * _e906) * exp((_e908 * -4f))) * ((1.2f + (0.6f * _e914)) + (0.25f * _e918))));
}
let _e924 = phi_7404_;
let _e925 = (*p_7);
let _e927 = length((_e925 - vec2<f32>(0.36f, 0.4f)));
let _e928 = wcLit;
let _e930 = wcRnd;
let _e937 = wcLit;
param_147 = 0f;
param_148 = 0.5f;
let _e939 = wcRnd;
param_149 = _e939;
let _e940 = wcR_f((&param_147), (&param_148), (&param_149));
let _e942 = wcPx;
param_150 = _e942;
param_151 = (_e927 - 0.1f);
let _e943 = wcIn_f((&param_150), (&param_151));
let _e947 = wcDeep;
let _e949 = wcDim;
let _e950 = wcLit;
param_152 = 0.12f;
param_153 = -0.12f;
let _e953 = wcFh[1u];
param_154 = _e953;
let _e954 = wcR_f((&param_152), (&param_153), (&param_154));
let _e956 = wcFh[0u];
param_155 = 0.07f;
param_156 = 0f;
param_157 = _e648;
let _e965 = wcR_f((&param_155), (&param_156), (&param_157));
let _e970 = wcPx;
let _e972 = wcFh[0u];
param_158 = -(_e970);
let _e976 = wcPx;
param_159 = _e976;
param_160 = (((1.3f * _e972) - 0.02f) - _e648);
let _e977 = wcR_f((&param_158), (&param_159), (&param_160));
local_13 = mix(mix((_e924 + (((_e928 * 0.6f) * _e930) * exp((_e927 * -5f)))), mix(_e937, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((_e940 * _e943))), mix(mix((_e947 * 0.55f), mix(_e949, _e950, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(mix(_e954, 0.4f, clamp((((20f * _e956) - 0.2f) - (16f * _e648)), 0f, 1f)))), _e671, vec3((0.25f + (0.4f * _e965)))), vec3(_e977));
continue;
} else {
break;
}
continuing {
let _e1647 = local_13;
phi_7301_ = _e1647;
phi_7296_ = (_e819 + 1i);
}
}
let _e1652 = local_14;
phi_7300_ = _e1652;
phi_7297_ = 0i;
loop {
let _e982 = phi_7300_;
let _e984 = phi_7297_;
local_17 = _e982;
if ((_e984 < 1i) && (_e648 < 0.01f)) {
let _e988 = (*p_7)[0u];
let _e990 = vec2<f32>((_e988 * _e661), _e661);
w = _e990;
param_161 = (_e990 * vec2<f32>(2.8f, 2f));
let _e992 = wcN2_f((&param_161));
n_1 = _e992;
let _e994 = n_1[2u];
let _e997 = n_1[1u];
let _e1000 = wcLc;
let _e1004 = wcTram;
let _e1010 = (((((0.45f * _e994) - (0.5f * _e997)) * (1.2f - (0.7f * _e1000))) * (1f + (2f * _e1004))) / (1f + (0.05f * _e661)));
let _e1012 = given.uTone;
let _e1020 = ((0.4f + (0.2f * _e1012)) + ((0.5f * _e1010) / sqrt((1f + (_e1010 * _e1010)))));
let _e1021 = wcDeep;
let _e1022 = wcDim;
let _e1027 = wcLit;
param_162 = 0.6f;
param_163 = 0.95f;
param_164 = _e1020;
let _e1028 = wcR_f((&param_162), (&param_163), (&param_164));
let _e1031 = mix(mix(_e1021, _e1022, vec3((0.1f + (0.9f * _e1020)))), _e1027, vec3((0.25f * _e1028)));
let _e1034 = given.uOwn[6i];
let _e1036 = max(-(_e1034), 0f);
phi_7400_ = _e1031;
if (_e1036 > 0f) {
param_165 = (_e990 * vec2<f32>(16f, 9f));
let _e1040 = noise_f((&param_165));
param_166 = 8f;
param_167 = 2f;
param_168 = _e661;
let _e1042 = wcR_f((&param_166), (&param_167), (&param_168));
let _e1047 = wcDim;
let _e1048 = wcLit;
param_169 = ((_e990 * vec2<f32>(0.9f, 0.6f)) + vec2<f32>(4f, 4f));
let _e1057 = noise_f((&param_169));
param_170 = 0.2f;
param_171 = 0.5f;
param_172 = (_e1057 + (0.45f * _e1036));
let _e1060 = wcR_f((&param_170), (&param_171), (&param_172));
phi_7400_ = mix(_e1031, ((mix(vec3<f32>(0.3f, 0.27f, 0.1f), vec3<f32>(0.62f, 0.52f, 0.22f), vec3(((0.6f * _e1020) + ((0.4f * _e1040) * _e1042)))) * mix(_e1047, _e1048, vec3((0.3f + (0.7f * _e1020))))) * 1.15f), vec3((_e1036 * _e1060)));
}
let _e1065 = phi_7400_;
let _e1067 = w[0u];
let _e1068 = wcA;
let _e1070 = wcB;
let _e1081 = wcPx;
param_173 = (0.006f + (_e1081 * _e661));
param_174 = 0.006f;
param_175 = abs((abs(((((_e1067 - _e1068) - (_e1070 * _e661)) - 0.1f) - (0.16f * sin((_e661 * 2.7f))))) - 0.022f));
let _e1084 = wcR_f((&param_173), (&param_174), (&param_175));
let _e1091 = (_e1065 * (1f - ((0.28f * _e1084) * exp((_e661 * -0.1f)))));
let _e1095 = local;
param_176 = 1f;
param_177 = 8f;
param_178 = _e661;
let _e1100 = wcR_f((&param_176), (&param_177), (&param_178));
let _e1106 = wcPx;
let _e1108 = wcPx;
param_179 = _e1108;
param_180 = -(_e1106);
param_181 = _e648;
let _e1109 = wcR_f((&param_179), (&param_180), (&param_181));
local_15 = mix(_e982, mix((_e1091 + ((((_e1091 * 0.5f) + vec3<f32>(0.11f, 0.11f, 0.11f)) * _e1095) * (vec3<f32>(2f, 2f, 2f) - _e1091))), _e671, vec3((_e1100 * (0.55f + (0.35f * _e693))))), vec3(_e1109));
continue;
} else {
break;
}
continuing {
let _e1654 = local_15;
phi_7300_ = _e1654;
phi_7297_ = (_e984 + 1i);
}
}
phi_7307_ = 10.6f;
let _e1663 = local_17;
phi_7299_ = _e1663;
phi_7298_ = 0i;
loop {
let _e1114 = phi_7307_;
let _e1116 = phi_7299_;
let _e1118 = phi_7298_;
local_7 = _e1116;
local_8 = _e1116;
if (_e1118 < 7i) {
let _e1120 = (_e1114 * 0.75f);
let _e1121 = f32(_e1118);
let _e1122 = (_e1121 * 0.16666667f);
let _e1123 = (1f - _e1122);
let _e1124 = wcHz;
let _e1127 = wcH;
let _e1128 = (((_e647 - _e1124) * _e1120) + _e1127);
local_16 = _e1120;
if (_e1118 == 1i) {
let _e1131 = wcMa[1u];
phi_7312_ = _e1131;
} else {
if (_e1118 == 4i) {
let _e1134 = wcMa[0u];
phi_7311_ = _e1134;
} else {
phi_7311_ = 0f;
}
let _e1136 = phi_7311_;
phi_7312_ = _e1136;
}
let _e1138 = phi_7312_;
let _e1139 = wcInk;
let _e1145 = local_1;
phi_7349_ = mix(_e1116, (mix((_e1139 * 1.3f), _e671, vec3((0.25f * _e1123))) + (_e1145 * 0.15f)), vec3(_e1138));
phi_7317_ = 0i;
loop {
let _e1151 = phi_7349_;
let _e1153 = phi_7317_;
local_20 = _e1151;
let _e1154 = (_e1153 < 1i);
phi_5306_ = _e1154;
if _e1154 {
phi_5306_ = ((_e1118 == 4i) && (_e682 > 0f));
}
let _e1159 = phi_5306_;
if _e1159 {
let _e1160 = wcDeep;
let _e1161 = wcDim;
param_182 = 0.24f;
param_183 = 0.12f;
param_184 = length((_e665 + vec2<f32>(0f, 0.04f)));
let _e1165 = wcR_f((&param_182), (&param_183), (&param_184));
let _e1169 = wcVil[3u];
let _e1172 = wcVil;
local_19 = mix(_e1151, (((mix(_e1151, mix(_e1160, _e1161, vec3<f32>(0.7f, 0.7f, 0.7f)), vec3(_e1165)) * (1f - _e1169)) + _e1172.xyz) + ((vec3<f32>(0.2f, 0.148f, 0.08f) * _e679) * _e686)), vec3(_e682));
continue;
} else {
break;
}
continuing {
let _e1672 = local_19;
phi_7349_ = _e1672;
phi_7317_ = (_e1153 + 1i);
}
}
let _e1677 = local_20;
phi_7347_ = _e1677;
phi_7321_ = 0i;
loop {
let _e1182 = phi_7347_;
let _e1184 = phi_7321_;
local_22 = _e1182;
let _e1185 = (_e1184 < 1i);
phi_5384_ = _e1185;
if _e1185 {
let _e1186 = (_e1128 > -0.1f);
phi_5362_ = _e1186;
if _e1186 {
phi_5362_ = (_e1128 < (0.53f + (0.1f * _e675)));
}
let _e1191 = phi_5362_;
phi_5383_ = _e1191;
if _e1191 {
let _e1192 = (*p_7)[0u];
let _e1194 = wcA;
let _e1196 = wcB;
let _e1203 = given.uOwn[6i];
phi_5383_ = (abs(((((_e1192 * _e1120) - _e1194) - (_e1196 * _e1120)) + 0.08f)) > (0.37f - (0.12f * max(_e1203, 0f))));
}
let _e1209 = phi_5383_;
phi_5384_ = _e1209;
}
let _e1211 = phi_5384_;
if _e1211 {
let _e1212 = (*p_7)[0u];
let _e1216 = (((_e1212 * _e1120) * 5.5555553f) + (_e1121 * 7.37f));
let _e1217 = floor(_e1216);
param_185 = (_e1217 + (_e1121 * 31f));
let _e1220 = wcHash_f((&param_185));
let _e1225 = (((_e1216 - _e1217) - 0.5f) - (0.15f * (_e1220 - 0.5f)));
let _e1226 = (_e1225 * 0.18f);
let _e1227 = (*p_7)[0u];
let _e1230 = wcA;
let _e1232 = wcB;
let _e1236 = abs((((((_e1227 * _e1120) - _e1226) - _e1230) - (_e1232 * _e1120)) + 0.08f));
param_186 = ((_e1217 + 3.7f) + _e1121);
let _e1239 = wcHash_f((&param_186));
param_187 = 0.48f;
param_188 = 0.8f;
param_189 = _e1236;
let _e1242 = wcR_f((&param_187), (&param_188), (&param_189));
param_190 = 1.9f;
param_191 = 0.8f;
param_192 = _e1236;
let _e1243 = wcR_f((&param_190), (&param_191), (&param_192));
param_193 = 0f;
param_194 = 0.25f;
param_195 = (((_e1242 - (0.25f * _e1243)) - (_e1220 * (0.6f - (0.5f * _e674)))) - (0.3f * max(-(_e674), 0f)));
let _e1254 = wcR_f((&param_193), (&param_194), (&param_195));
let _e1258 = (((0.28f + (0.24f * _e1239)) * _e1254) * (1f + (0.2f * _e675)));
let _e1260 = (_e1128 + (0.1f * _e1220));
let _e1262 = (_e1260 / max(_e1258, 0.03f));
let _e1264 = abs(_e1226);
let _e1267 = (_e1220 * 3f);
let _e1269 = fract((((_e1262 * 8f) + (_e1264 * 9f)) + _e1267));
let _e1270 = wcPx;
param_196 = (_e1270 * _e1120);
param_197 = (_e1264 - ((min((_e1258 * 0.24f), 0.062f) * (1f - _e1262)) * (0.62f + (0.5f * (1f - _e1269)))));
let _e1281 = wcIn_f((&param_196), (&param_197));
param_198 = -0.02f;
param_199 = 0.1f;
param_200 = (_e1262 - (0.4f * _e1264));
let _e1284 = wcR_f((&param_198), (&param_199), (&param_200));
param_201 = 0.03f;
param_202 = 0.08f;
param_203 = _e1258;
let _e1288 = wcR_f((&param_201), (&param_202), (&param_203));
let _e1289 = (((_e1281 * _e1284) * step(_e1262, 1f)) * _e1288);
let _e1290 = wcInk;
let _e1291 = wcDim;
let _e1292 = wcLit;
param_204 = 0.5f;
param_205 = 0.15f;
param_206 = _e1269;
let _e1294 = wcR_f((&param_204), (&param_205), (&param_206));
param_207 = 0.03f;
param_208 = -0.02f;
param_209 = _e1226;
let _e1296 = wcR_f((&param_207), (&param_208), (&param_209));
let _e1299 = mix(_e1290, mix(_e1291, _e1292, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((0.5f * _e1294) * _e1296)));
let _e1302 = given.uOwn[6i];
let _e1304 = max(-(_e1302), 0f);
phi_7385_ = _e1299;
if (_e1304 > 0f) {
param_210 = vec2<f32>(((_e1225 * 16.2f) + (_e1220 * 40f)), (_e1128 * 60f));
let _e1311 = noise_f((&param_210));
let _e1320 = wcDim;
let _e1321 = wcLit;
phi_7385_ = mix(_e1299, ((mix(vec3<f32>(0.5f, 0.26f, 0.06f), vec3<f32>(0.98f, 0.72f, 0.24f), vec3(((0.25f + (0.5f * _e1311)) + (_e1225 * -0.8640001f)))) * mix(_e1320, _e1321, vec3<f32>(0.6f, 0.6f, 0.6f))) * (0.85f + (0.3f * _e1220))), vec3((_e1304 * step(_e1220, 0.86f))));
}
let _e1332 = phi_7385_;
let _e1333 = max(_e1302, 0f);
phi_7393_ = _e1289;
phi_7388_ = _e1332;
if (_e1333 > 0f) {
let _e1336 = (0.072f + (0.02f * _e1220));
let _e1341 = (_e1258 * (0.28f + (0.24f * fract((_e1220 * 7f)))));
let _e1343 = (_e1226 - (0.2f * _e1336));
let _e1353 = wcPx;
let _e1354 = (_e1353 * _e1120);
param_211 = _e1354;
param_212 = max((_e1264 - _e1336), (_e1260 - (_e1341 + (max((0.45f * (_e1336 - abs(_e1343))), 0f) * step(0.35f, fract((_e1220 * 5f)))))));
let _e1358 = wcIn_f((&param_211), (&param_212));
param_213 = 0.03f;
param_214 = 0.08f;
param_215 = _e1258;
let _e1359 = wcR_f((&param_213), (&param_214), (&param_215));
param_216 = -0.3f;
param_217 = -0.2f;
param_218 = _e1128;
let _e1361 = wcR_f((&param_216), (&param_217), (&param_218));
param_219 = 0f;
param_220 = 0.006f;
param_221 = _e1343;
let _e1363 = wcR_f((&param_219), (&param_220), (&param_221));
param_222 = -(_e1354);
param_223 = _e1354;
param_224 = ((_e1260 - _e1341) + 0.012f);
let _e1367 = wcR_f((&param_222), (&param_223), (&param_224));
let _e1376 = wcDim;
let _e1377 = wcLit;
let _e1387 = wcDim;
let _e1389 = wcLit;
let _e1391 = wcW[0u];
let _e1401 = vec2<f32>(((_e1226 / _e1336) * 2.5f), (_e1260 * 13.333333f));
let _e1402 = floor(_e1401);
wi = _e1402;
wq = (_e1401 - (_e1402 + vec2<f32>(0.5f, 0.5f)));
param_225 = (_e1402 + (vec2<f32>(_e1217, _e1121) * 1.7f));
let _e1408 = hash21_f((&param_225));
let _e1412 = wq[0u];
let _e1416 = wq[1u];
param_226 = (_e1354 * 16.666668f);
param_227 = max((abs(_e1412) - 0.24f), (abs(_e1416) - 0.28f));
let _e1420 = wcIn_f((&param_226), (&param_227));
let _e1424 = wi[1u];
let _e1429 = wi[0u];
param_228 = floor((_e1220 * 4.99f));
let _e1436 = kindColour_f((&param_228));
let _e1438 = wcInk;
let _e1441 = given.uMid;
let _e1445 = given.uKeys;
let _e1449 = wcW[0u];
phi_7393_ = mix(_e1289, ((_e1358 * _e1359) * _e1361), _e1333);
phi_7388_ = mix(_e1332, mix(mix((((mix(vec3<f32>(0.8f, 0.62f, 0.48f), mix(vec3<f32>(0.55f, 0.62f, 0.66f), vec3<f32>(0.85f, 0.78f, 0.66f), vec3(fract((_e1220 * 13f)))), vec3(step(0.4f, fract(_e1267)))) * mix(_e1376, _e1377, vec3<f32>(0.35f, 0.35f, 0.35f))) * mix(1f, 0.6f, _e1363)) * (0.75f + (0.35f * clamp((_e1128 * 4f), 0f, 1f)))), mix((_e1387 * 0.8f), (_e1389 * vec3<f32>(0.75f, 0.4f, 0.3f)), vec3((0.35f + (0.4f * _e1391)))), vec3(_e1367)), mix((_e1438 * 1.4f), (mix(vec3<f32>(1f, 0.74f, 0.4f), _e1436, vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.85f + (0.35f * _e1441)) + (0.5f * _e1445))), vec3((step(0.45f, _e1408) * (1f - (0.75f * _e1449))))), vec3((((_e1420 * (1f - _e1367)) * step(0.5f, (_e1424 + 0.6f))) * step(abs((_e1429 + 0.5f)), 2.1f)))), vec3(_e1333));
}
let _e1461 = phi_7393_;
let _e1463 = phi_7388_;
let _e1470 = local_2;
let _e1473 = local_3;
local_21 = mix(_e1182, (mix(_e1463, _e671, vec3(((0.55f + (0.4f * _e693)) * _e1123))) + (((_e1470 * 0.4f) + (_e1473 * 0.35f)) * (vec3<f32>(0.1f, 0.1f, 0.1f) + _e1463))), vec3(_e1461));
continue;
} else {
break;
}
continuing {
let _e1679 = local_21;
phi_7347_ = _e1679;
phi_7321_ = (_e1184 + 1i);
}
}
let _e1691 = local_22;
phi_7345_ = _e1691;
phi_7328_ = 0i;
loop {
let _e1483 = phi_7345_;
let _e1485 = phi_7328_;
local_18 = _e1483;
let _e1486 = (_e1485 < 1i);
phi_5899_ = _e1486;
if _e1486 {
let _e1487 = (_e1128 > -0.4f);
phi_5889_ = _e1487;
if _e1487 {
phi_5889_ = (_e1128 < (0.65f + (0.6f * max(_e695, 0f))));
}
let _e1493 = phi_5889_;
phi_5895_ = _e1493;
if _e1493 {
phi_5895_ = ((_e1118 - (i32(floor((f32(_e1118) / f32(2i)))) * 2i)) == 1i);
}
let _e1503 = phi_5895_;
phi_5899_ = (_e1503 && (_e1118 < 5i));
}
let _e1507 = phi_5899_;
if _e1507 {
let _e1508 = (*p_7)[0u];
let _e1514 = given.uTravel;
let _e1520 = (*p_7)[0u];
let _e1523 = vec2<f32>(((((_e1508 * _e1120) * 0.9f) + (_e1121 * 2.5f)) + (_e1514 * 0.02f)), (((_e1128 * 2.6f) - (_e1121 * 1.5f)) + (0.3f * _e1520)));
param_229 = _e1523;
let _e1524 = noise_f((&param_229));
let _e1528 = given.uTime;
param_230 = ((_e1523 * vec2<f32>(2.3f, 2.7f)) + vec2<f32>((_e1528 * 0.01f), 2f));
let _e1532 = noise_f((&param_230));
let _e1534 = ((0.62f * _e1524) + (0.38f * _e1532));
let _e1536 = given.uTexture;
let _e1538 = (0.12f * (1f - _e1536));
param_231 = (0.34f - _e1538);
param_232 = (_e1538 + 0.65999997f);
param_233 = (_e1534 + (0.04f * _e1536));
let _e1544 = wcR_f((&param_231), (&param_232), (&param_233));
param_234 = (0.34f + max(_e695, -0.1f));
param_235 = 0f;
param_236 = abs(((_e1128 - 0.15f) - (0.3f * _e695)));
let _e1551 = wcR_f((&param_234), (&param_235), (&param_236));
let _e1560 = (*p_7)[0u];
param_237 = vec2<f32>(clamp(((_e1560 * 0.56179774f) + 0.5f), 0f, 1f), _e1122);
let _e1565 = piece_f((&param_237));
heard = _e1565;
let _e1566 = wcDim;
let _e1567 = wcLit;
let _e1569 = given.uPad;
let _e1576 = (mix(_e1566, _e1567, vec3((0.15f + ((0.35f + (0.2f * _e1569)) * _e1534)))) * 0.85f);
let _e1582 = heard[3u];
let _e1584 = given.uEnergy;
let _e1592 = local_4;
let _e1596 = local_5;
local_23 = mix(_e1483, ((mix(_e1576, ((_e1576 * 0.5f) + (_e1565.xyz * 0.6f)), vec3(clamp((_e1582 * (0.3f + (0.5f * _e1584))), 0f, 1f))) + (_e1592 * 0.5f)) + (_e1596 * 0.15f)), vec3((clamp(((_e1544 * _e1551) * (((0.3f + (0.2f * _e1123)) + (0.3f * _e688)) + (0.6f * _e693))), 0f, 1f) * (1f - (_e682 * _e686)))));
continue;
} else {
break;
}
continuing {
let _e1693 = local_23;
phi_7345_ = _e1693;
phi_7328_ = (_e1485 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1660 = local_16;
phi_7307_ = _e1660;
let _e1665 = local_18;
phi_7299_ = _e1665;
phi_7298_ = (_e1118 + 1i);
}
}
let _e1608 = local_6;
let _e1611 = local_7;
let _e1616 = local_8;
let _e1619 = given.uCue;
return ((_e1616 + ((_e1608 * 0.57f) * (vec3<f32>(1f, 1f, 1f) - (_e1611 * 0.8f)))) + ((vec3<f32>(0.3f, 0.222f, 0.12f) * _e1619) * _e686));
}
fn wcShadow_f(p_8: ptr<function, vec2<f32>>) -> vec4<f32> {
var k_3: vec2<f32>;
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
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
let _e508 = wcA;
let _e511 = (*p_8)[0u];
let _e514 = (*p_8)[0u];
let _e515 = wcB;
let _e518 = (((_e508 - 0.5f) - (0.15f * _e511)) / min((_e514 - _e515), -0.02f));
param_238 = _e518;
param_239 = 0f;
let _e519 = wcNear_f((&param_238), (&param_239));
k_3 = _e519;
let _e521 = k_3[0u];
let _e523 = (max(_e521, 0.3f) + 0.15f);
param_240 = 1f;
param_241 = 1.5f;
let _e524 = k_3[0u];
param_242 = _e524;
let _e525 = wcR_f((&param_240), (&param_241), (&param_242));
param_243 = 2.4f;
param_244 = 3.3f;
let _e526 = k_3[0u];
param_245 = _e526;
let _e527 = wcR_f((&param_243), (&param_244), (&param_245));
let _e530 = k_3[0u];
let _e533 = wcSp;
param_246 = 0.5f;
param_247 = 0.4f;
param_248 = (abs((_e518 - _e530)) / _e533);
let _e535 = wcR_f((&param_246), (&param_247), (&param_248));
let _e536 = ((_e525 * (1f - _e527)) * _e535);
let _e537 = (*p_8);
let _e538 = wcA;
let _e539 = wcB;
let _e540 = k_3[0u];
let _e545 = wcHz;
let _e546 = wcH;
let _e552 = k_3[0u];
let _e553 = ((_e537 - vec2<f32>((((_e538 + (_e539 * _e540)) - 0.5f) / _e523), (_e545 - ((_e546 * 0.9f) / _e523)))) * _e552);
let _e554 = length(_e553);
param_249 = _e553;
param_250 = vec2<f32>(0.11f, 0.075f);
param_251 = 0.06f;
let _e555 = wcBox_f((&param_249), (&param_250), (&param_251));
param_252 = -0.03f;
param_253 = 0.05f;
param_254 = _e555;
let _e556 = wcR_f((&param_252), (&param_253), (&param_254));
let _e559 = (vec3(_e554) - vec3<f32>(0.265f, 0.235f, 0.205f));
let _e566 = given.uHits;
let _e569 = wcLit;
let _e580 = wcW[1u];
let _e583 = ((((((exp(((_e559 * vec3<f32>(-31.249998f, -31.249998f, -31.249998f)) * (_e559 * vec3<f32>(31.249998f, 31.249998f, 31.249998f)))) * vec3<f32>(0.11f, 0.08f, 0.1f)) * (1f + _e566)) + ((_e569 * 0.1f) * exp(((-(_e554) * _e554) * 45f)))) * _e536) * _e556) * (1f - (0.4f * _e580)));
let _e592 = given.uOwn[1i];
return (vec4<f32>(_e583.x, _e583.y, _e583.z, (((1f - _e556) * _e536) * 0.6f)) * (1f - max(_e592, 0f)));
}
fn wcLumps_f(q_4: ptr<function, vec2<f32>>, n_2: ptr<function, i32>) -> vec3<f32> {
var v: vec3<f32>;
var param_255: vec2<f32>;
var phi_7136_: f32;
var phi_7135_: f32;
var phi_7134_: mat2x2<f32>;
var phi_7133_: vec3<f32>;
var phi_7132_: i32;
var local_24: vec3<f32>;
var local_25: f32;
var local_26: f32;
var local_27: mat2x2<f32>;
var local_28: vec3<f32>;
phi_7136_ = 0.55f;
phi_7135_ = 1f;
phi_7134_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_7133_ = vec3<f32>(0f, 0f, 0f);
phi_7132_ = 0i;
loop {
let _e494 = phi_7136_;
let _e496 = phi_7135_;
let _e498 = phi_7134_;
let _e500 = phi_7133_;
let _e502 = phi_7132_;
local_24 = _e500;
let _e504 = (*n_2);
if ((_e502 < 4i) && (_e502 < _e504)) {
let _e507 = (*q_4);
param_255 = _e507;
let _e508 = wcN2_f((&param_255));
v = _e508;
let _e510 = v[0u];
let _e512 = ((2f * _e510) - 1f);
let _e515 = sqrt(((_e512 * _e512) + 0.04f));
let _e521 = (((_e508.yz * ((_e512 / _e515) * 2f)) * _e498) * _e496);
let _e527 = (*q_4);
(*q_4) = (((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e527) * 2.05f) + vec2<f32>(3.7f, 1.9f));
local_25 = (_e494 * 0.43f);
local_26 = (_e496 * 2.05f);
local_27 = (mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e498);
local_28 = (_e500 + (vec3<f32>(_e515, _e521.x, _e521.y) * _e494));
continue;
} else {
break;
}
continuing {
let _e539 = local_25;
phi_7136_ = _e539;
let _e542 = local_26;
phi_7135_ = _e542;
let _e545 = local_27;
phi_7134_ = _e545;
let _e548 = local_28;
phi_7133_ = _e548;
phi_7132_ = (_e502 + 1i);
}
}
let _e536 = local_24;
return _e536;
}
fn wcValley_f(q_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
let _e501 = (*q_5)[1u];
let _e504 = clamp(((0.2f - _e501) * 2f), 0f, 1f);
let _e505 = (0.12f + _e504);
let _e508 = (*q_5)[0u];
param_256 = vec2<f32>(((_e508 * (1f / _e505)) * 3f), (3f / _e505));
let _e513 = noise_f((&param_256));
let _e514 = wcDim;
let _e515 = wcLit;
let _e516 = mix(_e514, _e515, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e524 = (*q_5)[0u];
let _e526 = (*q_5)[1u];
param_257 = vec2<f32>((_e524 * 12f), (_e526 * 40f));
let _e529 = noise_f((&param_257));
let _e531 = (*q_5)[0u];
param_258 = 0.5f;
param_259 = 0.65f;
param_260 = ((0.85f * _e529) + (0.5f * abs(_e531)));
let _e535 = wcR_f((&param_258), (&param_259), (&param_260));
let _e538 = wcLow;
let _e539 = wcLit;
let _e541 = (*q_5)[0u];
let _e543 = (*q_5)[1u];
param_261 = 0.003f;
param_262 = ((abs(((_e541 - 0.1f) - ((0.045f * sin((_e543 * 26f))) * (0.4f + _e504)))) - 0.003f) - (0.016f * _e504));
let _e554 = wcIn_f((&param_261), (&param_262));
let _e558 = wcVil[3u];
let _e561 = wcVil;
let _e564 = wcMid;
let _e565 = wcDim;
param_263 = 0.36f;
param_264 = 0.05f;
param_265 = _e504;
let _e567 = wcR_f((&param_263), (&param_264), (&param_265));
return mix(((mix(mix((mix(vec3<f32>(0.44f, 0.6f, 0.44f), vec3<f32>(0.68f, 0.7f, 0.44f), vec3(_e513)) * _e516), ((vec3<f32>(0.3f, 0.46f, 0.42f) * _e516) * (0.75f + (0.4f * _e513))), vec3(_e535)), mix(_e538, _e539, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e554)) * (1f - _e558)) + _e561.xyz), mix(_e564, _e565, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((0.12f + (0.6f * _e567))));
}
fn wcSea_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_266: vec2<f32>;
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
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: vec2<f32>;
var q_6: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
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
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var T: vec2<f32>;
var param_307: f32;
var T2_: vec2<f32>;
var param_308: f32;
var b_2: vec3<f32>;
var param_309: vec2<f32>;
var param_310: i32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: vec2<f32>;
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
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var heard_1: vec4<f32>;
var param_339: vec2<f32>;
var sh: vec4<f32>;
var param_340: vec2<f32>;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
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
var dq: vec2<f32>;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: vec2<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: vec2<f32>;
var param_383: vec2<f32>;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: vec2<f32>;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec2<f32>;
var param_407: vec2<f32>;
var mq: vec2<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var heard_2: vec4<f32>;
var param_418: vec2<f32>;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: vec3<f32>;
var param_428: vec2<f32>;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var phi_2822_: bool;
var phi_7205_: f32;
var phi_7186_: i32;
var phi_7215_: f32;
var phi_7195_: vec3<f32>;
var phi_7191_: f32;
var phi_7187_: i32;
var phi_7188_: f32;
var phi_7189_: f32;
var phi_7239_: vec3<f32>;
var phi_7224_: f32;
var phi_7198_: i32;
var local_29: f32;
var phi_3017_: bool;
var local_30: f32;
var phi_7237_: vec3<f32>;
var phi_7222_: f32;
var phi_7207_: i32;
var phi_3075_: bool;
var phi_3076_: bool;
var phi_7274_: f32;
var phi_7235_: vec3<f32>;
var phi_7220_: f32;
var phi_7219_: i32;
var phi_3321_: bool;
var local_31: f32;
var phi_7261_: f32;
var phi_7266_: vec3<f32>;
var phi_7265_: f32;
var local_32: f32;
var phi_7284_: f32;
var phi_7281_: vec3<f32>;
var phi_7280_: f32;
var phi_7233_: vec3<f32>;
var phi_7231_: f32;
var phi_7232_: vec3<f32>;
var phi_7229_: i32;
var phi_7241_: f32;
var phi_7242_: vec3<f32>;
var phi_7288_: vec3<f32>;
var local_33: vec3<f32>;
var local_34: f32;
var local_35: vec3<f32>;
var local_36: f32;
var local_37: vec3<f32>;
var local_38: vec3<f32>;
var local_39: f32;
var local_40: f32;
var local_41: vec3<f32>;
var local_42: vec3<f32>;
var local_43: f32;
var local_44: f32;
var local_45: vec3<f32>;
var local_46: vec3<f32>;
var local_47: f32;
var local_48: f32;
var local_49: vec3<f32>;
var local_50: f32;
var local_51: vec3<f32>;
let _e667 = (*p_9)[1u];
let _e670 = given.uOwn[6i];
let _e672 = max(-(_e670), 0f);
let _e673 = (_e672 > 0f);
phi_2822_ = _e673;
if _e673 {
let _e674 = (*p_9)[1u];
let _e675 = wcHz;
phi_2822_ = (_e674 < _e675);
}
let _e678 = phi_2822_;
if _e678 {
let _e679 = wcH;
let _e680 = wcHz;
let _e681 = (*p_9)[1u];
let _e684 = (_e679 / max((_e680 - _e681), 0.004f));
let _e686 = (*p_9)[0u];
let _e691 = given.uTime;
param_266 = vec2<f32>(((_e686 * _e684) * 2f), ((_e684 * 9f) + (_e691 * 0.12f)));
let _e695 = noise_f((&param_266));
let _e701 = (*p_9)[0u];
(*p_9)[0u] = (_e701 + (((_e672 * (_e695 - 0.5f)) * 0.11f) / (_e684 + 1.2f)));
}
let _e703 = wcLc;
let _e708 = wcLit;
let _e709 = wcLow;
let _e710 = wcLit;
let _e713 = given.uPad;
let _e718 = wcMid;
let _e719 = wcLow;
param_267 = -0.7f;
param_268 = 0.8f;
let _e721 = (*p_9)[0u];
param_269 = _e721;
let _e722 = wcR_f((&param_267), (&param_268), (&param_269));
let _e724 = mix(_e718, _e719, vec3(_e722));
let _e725 = wcTram;
let _e728 = wcRnd;
let _e730 = ((1f + (0.7f * _e725)) - (0.6f * _e728));
let _e733 = given.uOwn[5i];
let _e734 = abs(_e733);
phi_7205_ = -2f;
phi_7186_ = 0i;
loop {
let _e736 = phi_7205_;
let _e738 = phi_7186_;
local_29 = _e736;
local_30 = _e736;
local_31 = _e736;
let _e740 = wcOpen;
if ((_e738 < 1i) && (_e740 > 0.003f)) {
let _e743 = (*p_9);
let _e744 = wcVc;
let _e746 = wcOpen;
let _e752 = given.uOwn[1i];
let _e760 = (*p_9);
param_270 = (_e760 * vec2<f32>(8f, 14f));
let _e762 = noise_f((&param_270));
local_34 = ((1f - length(((_e743 - _e744) / ((vec2<f32>(0.36f, 0.2f) * (0.4f + (0.6f * _e746))) + (vec2<f32>(0.35f, 0.06f) * max(-(_e752), 0f)))))) + (0.7f * (_e762 - 0.5f)));
continue;
} else {
break;
}
continuing {
let _e1655 = local_34;
phi_7205_ = _e1655;
phi_7186_ = (_e738 + 1i);
}
}
phi_7215_ = 1.05f;
phi_7195_ = vec3<f32>(0f, 0f, 0f);
phi_7191_ = 1f;
phi_7187_ = 0i;
loop {
let _e768 = phi_7215_;
let _e770 = phi_7195_;
let _e772 = phi_7191_;
let _e774 = phi_7187_;
phi_7233_ = _e770;
phi_7231_ = _e772;
if (_e774 < 5i) {
let _e776 = f32(_e774);
let _e777 = (_e776 * 0.25f);
if (_e774 == 2i) {
let _e780 = wcMa[0u];
phi_7189_ = _e780;
} else {
if (_e774 == 3i) {
let _e783 = wcMa[1u];
phi_7188_ = _e783;
} else {
phi_7188_ = 0f;
}
let _e785 = phi_7188_;
phi_7189_ = _e785;
}
let _e787 = phi_7189_;
let _e789 = wcInk;
phi_7239_ = (_e770 + (mix(_e789, _e724, vec3((_e776 * 0.075f))) * (_e772 * _e787)));
phi_7224_ = (_e772 * (1f - _e787));
phi_7198_ = 0i;
loop {
let _e798 = phi_7239_;
let _e800 = phi_7224_;
let _e802 = phi_7198_;
local_37 = _e798;
local_39 = _e800;
let _e803 = (_e802 < 1i);
phi_3017_ = _e803;
if _e803 {
let _e806 = local_29;
phi_3017_ = ((_e774 == 3i) && (_e806 > -0.3f));
}
let _e810 = phi_3017_;
if _e810 {
param_271 = -0.28f;
param_272 = -0.1f;
let _e812 = local_30;
param_273 = _e812;
let _e813 = wcR_f((&param_271), (&param_272), (&param_273));
let _e814 = wcHz;
let _e815 = (*p_9)[1u];
param_274 = 0.07f;
param_275 = 0.13f;
param_276 = (_e814 - _e815);
let _e817 = wcR_f((&param_274), (&param_275), (&param_276));
param_277 = 0f;
param_278 = 0.1f;
let _e819 = wcOpen;
param_279 = _e819;
let _e820 = wcR_f((&param_277), (&param_278), (&param_279));
let _e821 = ((_e813 * _e817) * _e820);
let _e823 = (*p_9);
let _e824 = wcVc;
param_280 = (_e823 - _e824);
let _e826 = wcValley_f((&param_280));
local_35 = (_e798 + (_e826 * (_e800 * _e821)));
local_36 = (_e800 * (1f - _e821));
continue;
} else {
break;
}
continuing {
let _e1665 = local_35;
phi_7239_ = _e1665;
let _e1668 = local_36;
phi_7224_ = _e1668;
phi_7198_ = (_e802 + 1i);
}
}
let _e1675 = local_37;
phi_7237_ = _e1675;
let _e1680 = local_39;
phi_7222_ = _e1680;
phi_7207_ = 0i;
loop {
let _e833 = phi_7237_;
let _e835 = phi_7222_;
let _e837 = phi_7207_;
local_41 = _e833;
local_43 = _e835;
local_45 = _e833;
local_47 = _e835;
let _e838 = (_e837 < 1i);
phi_3076_ = _e838;
if _e838 {
let _e839 = (_e774 == 4i);
phi_3075_ = _e839;
if _e839 {
let _e840 = (*p_9)[0u];
phi_3075_ = (_e840 > -0.25f);
}
let _e843 = phi_3075_;
phi_3076_ = _e843;
}
let _e845 = phi_3076_;
if _e845 {
let _e846 = (*p_9);
let _e848 = wcKz[3u];
param_281 = _e848;
let _e849 = wcHang_f((&param_281));
q_6 = ((_e846 - _e849) - vec2<f32>(0.012f, 0f));
let _e853 = q_6[0u];
let _e854 = abs(_e853);
param_282 = -0.02f;
param_283 = 0.06f;
param_284 = _e854;
let _e858 = wcR_f((&param_282), (&param_283), (&param_284));
param_285 = 0.05f;
param_286 = 0.3f;
param_287 = _e854;
let _e860 = wcR_f((&param_285), (&param_286), (&param_287));
param_288 = ((_e853 * 28f) + 3f);
let _e877 = wcN1_f((&param_288));
param_289 = 0f;
param_290 = 0.05f;
param_291 = _e854;
let _e880 = wcR_f((&param_289), (&param_290), (&param_291));
let _e882 = (mix((-0.025f - (((_e854 * mix(1.25f, 2.2f, max(_e733, 0f))) * _e858) * (1f - (0.45f * _e860)))), (-0.025f - (0.3f * (1f - exp(((-(_e853) * _e853) * 30f))))), max(-(_e733), 0f)) + ((0.045f * (_e877 - 0.5f)) * _e880));
let _e884 = q_6[1u];
let _e886 = max((_e882 - _e884), 0f);
let _e887 = q_6[1u];
let _e891 = (_e853 / (max(-(_e887), 0f) + 0.05f));
let _e892 = wcDeep;
let _e894 = wcDim;
let _e896 = wcLit;
let _e897 = wcLow;
param_292 = (_e886 * 14f);
let _e907 = wcN1_f((&param_292));
param_293 = (((_e891 * 6f) + 2f) + (1.5f * _e907));
let _e910 = wcN1_f((&param_293));
param_294 = ((_e891 * 17f) - (_e886 * 9f));
let _e916 = wcN1_f((&param_294));
param_295 = -0.1f;
param_296 = 0.1f;
param_297 = (((max(_e891, ((2f * _e891) - 0.7f)) - 0.7f) + (0.8f * _e910)) + (0.35f * _e916));
let _e919 = wcR_f((&param_295), (&param_296), (&param_297));
let _e923 = wcPx;
let _e925 = q_6[1u];
param_298 = -(_e923);
let _e927 = wcPx;
param_299 = _e927;
param_300 = (_e882 - _e925);
let _e928 = wcR_f((&param_298), (&param_299), (&param_300));
phi_7274_ = _e928;
if _e673 {
let _e929 = wcHz;
param_301 = -0.004f;
param_302 = 0.004f;
param_303 = ((_e667 - _e929) + 0.012f);
let _e932 = wcR_f((&param_301), (&param_302), (&param_303));
phi_7274_ = (_e928 * mix(1f, _e932, _e672));
}
let _e936 = phi_7274_;
param_304 = 0.06f;
param_305 = 0.26f;
param_306 = _e886;
let _e938 = wcR_f((&param_304), (&param_305), (&param_306));
local_38 = (_e833 + (mix(mix(mix((_e892 * 0.9f), _e894, vec3<f32>(0.3f, 0.3f, 0.3f)), (mix(_e896, _e897, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.95f), vec3((0.85f * _e919))), _e724, vec3((0.2f + (0.5f * _e938)))) * (_e835 * _e936)));
local_40 = (_e835 * (1f - _e936));
continue;
} else {
break;
}
continuing {
let _e1677 = local_38;
phi_7237_ = _e1677;
let _e1682 = local_40;
phi_7222_ = _e1682;
phi_7207_ = (_e837 + 1i);
}
}
let _e948 = (*p_9)[1u];
let _e949 = wcHz;
let _e951 = wcH;
let _e954 = (((_e948 - _e949) + (_e951 / _e768)) * _e768);
let _e955 = (_e954 * 3.3333333f);
let _e956 = (*p_9)[0u];
let _e961 = given.uTravel;
let _e963 = (((_e956 * _e768) + (_e776 * 11.3f)) + (_e961 * 0.008f));
if (_e672 > 0.99f) {
phi_7284_ = (_e768 * 1.74f);
let _e1707 = local_45;
phi_7281_ = _e1707;
let _e1712 = local_47;
phi_7280_ = _e1712;
continue;
}
let _e1689 = local_41;
phi_7235_ = _e1689;
let _e1694 = local_43;
phi_7220_ = _e1694;
phi_7219_ = 0i;
loop {
let _e967 = phi_7235_;
let _e969 = phi_7220_;
let _e971 = phi_7219_;
local_32 = _e969;
local_46 = _e967;
local_48 = _e969;
local_49 = _e967;
local_50 = _e969;
let _e972 = (_e971 < 1i);
phi_3321_ = _e972;
if _e972 {
phi_3321_ = ((_e955 < (0.7f + _e730)) && (_e969 > 0.01f));
}
let _e978 = phi_3321_;
if _e978 {
param_307 = ((_e963 * 0.75f) + _e776);
let _e981 = wcN1s_f((&param_307));
T = _e981;
param_308 = ((_e963 * 1.9f) + 4f);
let _e984 = wcN1s_f((&param_308));
T2_ = _e984;
let _e985 = wcRnd;
let _e988 = wcRnd;
let _e994 = given.uTime;
param_309 = vec2<f32>((_e963 * mix(1.35f, 0.6f, _e985)), (((_e955 * mix(0.45f, 0.9f, _e988)) + (_e776 * 3.7f)) - (_e994 * 0.003f)));
param_310 = (4i - ((_e774 + 1i) / 2i));
let _e1001 = wcLumps_f((&param_309), (&param_310));
b_2 = _e1001;
let _e1003 = T[0u];
let _e1006 = T2_[0u];
let _e1013 = b_2[0u];
let _e1015 = wcRnd;
let _e1018 = (((0.12f + (_e730 * ((0.75f * _e1003) + (0.28f * _e1006)))) - _e955) + ((_e1013 - 0.42f) * mix(1.15f, 0.8f, _e1015)));
if (_e774 < 3i) {
param_311 = -0.3f;
param_312 = 0.2f;
let _e1021 = local_31;
param_313 = _e1021;
let _e1022 = wcR_f((&param_311), (&param_312), (&param_313));
param_314 = 0f;
param_315 = 0.1f;
let _e1023 = wcOpen;
param_316 = _e1023;
let _e1024 = wcR_f((&param_314), (&param_315), (&param_316));
phi_7261_ = (_e1022 * _e1024);
} else {
phi_7261_ = 0f;
}
let _e1027 = phi_7261_;
let _e1029 = given.uTexture;
param_317 = vec2<f32>((((_e963 * 3f) + (_e954 * 4.6666665f)) - (_e994 * 0.05f)), ((_e954 * 16.666666f) + _e776));
let _e1038 = noise_f((&param_317));
param_318 = 0.42f;
param_319 = 0.8f;
param_320 = _e1038;
let _e1039 = wcR_f((&param_318), (&param_319), (&param_320));
param_321 = -0.9f;
param_322 = -0.05f;
param_323 = _e1018;
let _e1041 = wcR_f((&param_321), (&param_322), (&param_323));
let _e1043 = max(_e1018, 0f);
let _e1046 = exp((_e1043 * -2f));
param_324 = 0f;
param_325 = (0.18f + (_e776 * 0.055f));
param_326 = _e1018;
let _e1049 = wcR_f((&param_324), (&param_325), (&param_326));
let _e1053 = b_2[0u];
param_327 = 0.3f;
param_328 = 0.75f;
param_329 = (_e1027 + (0.8f * (_e1053 - 0.45f)));
let _e1057 = wcR_f((&param_327), (&param_328), (&param_329));
let _e1061 = ((clamp((_e1049 + (0.75f * ((_e1029 * _e1039) * _e1041))), 0f, 1f) * (1f - _e1057)) * (1f - _e672));
let _e1063 = b_2[1u];
let _e1068 = T[1u];
let _e1072 = T2_[1u];
let _e1076 = b_2[2u];
let _e1082 = dot(vec2<f32>((((_e1063 * -0.85f) - ((0.5f * _e730) * _e1068)) - (0.35f * _e1072)), ((_e1076 * -0.5f) + (0.75f * _e1046))), normalize(vec2<f32>(0.9f, (0.3f + (0.4f * _e703)))));
let _e1083 = (_e1082 * 1.15f);
let _e1085 = given.uTone;
let _e1093 = ((0.4f + (0.2f * _e1085)) + ((_e1082 * 0.575f) / sqrt((1f + (_e1083 * _e1083)))));
let _e1094 = wcDim;
param_330 = 0.2f;
param_331 = 0.75f;
param_332 = _e1093;
let _e1095 = wcR_f((&param_330), (&param_331), (&param_332));
let _e1098 = wcDeep;
param_333 = 0.6f;
param_334 = 0.1f;
let _e1099 = b_2[0u];
param_335 = _e1099;
let _e1100 = wcR_f((&param_333), (&param_334), (&param_335));
let _e1107 = wcDim;
let _e1108 = wcDeep;
param_336 = 0.35f;
param_337 = 1.7f;
param_338 = (_e1018 + (0.35f * (1f - _e1093)));
let _e1113 = wcR_f((&param_336), (&param_337), (&param_338));
let _e1119 = wcLit;
let _e1123 = mix(mix(mix(mix(_e1094, mix(_e708, mix(_e709, _e710, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.3f + (0.7f * _e713)))), vec3(_e1095)), _e1098, vec3(((0.5f * _e1100) * (1f - (0.6f * _e1093))))), mix(_e1107, _e1108, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((0.55f * _e1113) + (0.45f * _e1027)))), _e1119, vec3(((0.5f * _e1046) * _e1093)));
let _e1124 = (*p_9)[0u];
param_339 = vec2<f32>(clamp(((_e1124 * 0.56179774f) + 0.5f), 0f, 1f), (1f - _e777));
let _e1130 = piece_f((&param_339));
heard_1 = _e1130;
let _e1131 = (*p_9);
let _e1132 = b_2[0u];
param_340 = (_e1131 + (vec2<f32>(0f, (0.03f * (_e1132 - 0.4f))) / vec2(_e768)));
let _e1139 = wcShadow_f((&param_340));
sh = _e1139;
let _e1142 = (_e1130.xyz * 0.5f);
let _e1145 = heard_1[3u];
let _e1147 = given.uEnergy;
let _e1149 = (0.25f + (0.5f * _e1147));
let _e1155 = mix(_e1123, ((_e1123 * 0.7f) + _e1142), vec3(clamp(((_e1145 * _e1149) * (0.3f + _e1093)), 0f, 1f)));
let _e1156 = wcDeep;
let _e1159 = sh[3u];
let _e1165 = given.uCue;
let _e1167 = (*p_9);
let _e1168 = wcVc;
let _e1170 = (*p_9);
let _e1171 = wcVc;
let _e1179 = mix((mix(_e1155, mix(_e1156, _e1155, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(_e1159)) + _e1139.xyz), vec3<f32>(1f, 0.86f, 0.65f), vec3(((0.75f * _e1165) * exp(-(dot((_e1167 - _e1168), ((_e1170 - _e1171) * vec2<f32>(12f, 40f))))))));
let _e1180 = max(_e670, 0f);
phi_7266_ = _e1179;
phi_7265_ = _e1061;
if (_e1180 > 0f) {
let _e1184 = ((_e963 * 9f) + (_e776 * 3f));
let _e1185 = floor(_e1184);
param_341 = (_e1185 + (_e776 * 17f));
let _e1188 = wcHash_f((&param_341));
param_342 = ((_e963 * 2f) + 8f);
let _e1201 = wcN1_f((&param_342));
let _e1204 = ((max((1f - (abs(((_e1184 - _e1185) - 0.5f)) * (1.6f + _e1188))), 0f) * (0.06f + (0.07f * _e1188))) * (0.5f + (0.5f * _e1201)));
let _e1205 = T[0u];
let _e1207 = T2_[0u];
param_343 = (_e963 * 6f);
let _e1211 = wcN1_f((&param_343));
let _e1219 = b_2[0u];
let _e1221 = ((((0.02f + (_e730 * (((0.95f * _e1205) + (0.3f * _e1207)) + (0.07f * _e1211)))) - _e955) + _e1204) + ((0.004f * _e1029) * _e1219));
param_344 = 0f;
param_345 = 0.5f;
param_346 = _e1221;
let _e1222 = wcR_f((&param_344), (&param_345), (&param_346));
let _e1223 = T[1u];
let _e1225 = T2_[1u];
param_347 = (((_e963 * 5f) - (_e1221 * 2.5f)) + _e776);
let _e1232 = wcN1_f((&param_347));
param_348 = -0.6f;
param_349 = 0.8f;
param_350 = (((0.9f * _e1223) + (0.4f * _e1225)) + (1.4f * (_e1232 - 0.5f)));
let _e1236 = wcR_f((&param_348), (&param_349), (&param_350));
param_351 = vec2<f32>((_e963 * 26f), (_e954 * 100f));
let _e1240 = noise_f((&param_351));
let _e1241 = wcDeep;
let _e1243 = wcDim;
let _e1244 = wcLit;
let _e1255 = mix((_e1241 * vec3<f32>(0.42f, 0.62f, 0.5f)), (mix(_e1243, _e1244, vec3<f32>(0.4f, 0.4f, 0.4f)) * vec3<f32>(0.6f, 0.78f, 0.46f)), vec3((0.15f + (((0.5f * _e1236) * (0.5f + (0.8f * _e1240))) * mix(1f, 0.7f, _e1222)))));
let _e1258 = heard_1[3u];
let _e1263 = wcDim;
let _e1264 = wcLit;
let _e1270 = given.uDrone;
let _e1274 = b_2[0u];
param_352 = (0.3f - (0.1f * _e1270));
param_353 = 1.15f;
param_354 = ((_e1221 - _e1204) + (0.35f * (_e1274 - 0.4f)));
let _e1278 = wcR_f((&param_352), (&param_353), (&param_354));
param_355 = 0f;
param_356 = (0.018f + (_e776 * 0.005f));
param_357 = _e1221;
let _e1286 = wcR_f((&param_355), (&param_356), (&param_357));
param_358 = 0.3f;
param_359 = 0.75f;
param_360 = _e1027;
let _e1287 = wcR_f((&param_358), (&param_359), (&param_360));
phi_7266_ = mix(_e1179, mix(mix(mix(_e1255, ((_e1255 * 0.6f) + _e1142), vec3(clamp((_e1258 * _e1149), 0f, 1f))), mix(_e1263, _e1264, vec3((0.3f + (0.3f * _e713)))), vec3((_e1278 * (0.75f + (0.1f * _e776))))), _e724, vec3((_e776 * 0.1375f))), vec3(_e1180));
phi_7265_ = mix(_e1061, (_e1286 * (1f - _e1287)), _e1180);
}
let _e1297 = phi_7266_;
let _e1299 = phi_7265_;
let _e1303 = given.uSpace;
local_42 = (_e967 + (mix(_e1297, _e724, vec3(((_e777 * _e777) * mix(0.4f, 0.75f, _e1303)))) * (_e969 * _e1299)));
local_44 = (_e969 * (1f - _e1299));
continue;
} else {
break;
}
continuing {
let _e1691 = local_42;
phi_7235_ = _e1691;
let _e1696 = local_44;
phi_7220_ = _e1696;
phi_7219_ = (_e971 + 1i);
}
}
let _e1314 = local_32;
if (_e1314 < 0.01f) {
let _e1717 = local_49;
phi_7233_ = _e1717;
let _e1720 = local_50;
phi_7231_ = _e1720;
break;
}
phi_7284_ = (_e768 * 1.74f);
let _e1709 = local_46;
phi_7281_ = _e1709;
let _e1714 = local_48;
phi_7280_ = _e1714;
continue;
} else {
break;
}
continuing {
let _e1318 = phi_7284_;
let _e1320 = phi_7281_;
let _e1322 = phi_7280_;
phi_7215_ = _e1318;
phi_7195_ = _e1320;
phi_7191_ = _e1322;
phi_7187_ = (_e774 + 1i);
}
}
let _e1325 = phi_7233_;
let _e1327 = phi_7231_;
phi_7232_ = _e1325;
phi_7229_ = 0i;
loop {
let _e1329 = phi_7232_;
let _e1331 = phi_7229_;
local_33 = _e1329;
if ((_e1331 < 1i) && (_e1327 > 0.01f)) {
let _e1335 = (*p_9)[1u];
let _e1336 = wcHz;
let _e1337 = (_e1335 - _e1336);
let _e1338 = wcHz;
phi_7241_ = _e1337;
if (_e673 && (_e667 < _e1338)) {
let _e1342 = mix(_e1337, -(_e1337), _e672);
let _e1343 = wcHz;
(*p_9)[1u] = (_e1343 + _e1342);
phi_7241_ = _e1342;
}
let _e1346 = phi_7241_;
let _e1347 = wcMid;
let _e1348 = wcLow;
param_361 = -0.4f;
param_362 = 0.9f;
let _e1349 = (*p_9)[0u];
param_363 = _e1349;
let _e1350 = wcR_f((&param_361), (&param_362), (&param_363));
param_364 = 0f;
param_365 = 0.14f;
param_366 = _e1346;
let _e1354 = wcR_f((&param_364), (&param_365), (&param_366));
let _e1357 = wcTop;
let _e1358 = (*p_9)[0u];
param_367 = 0.06f;
param_368 = 0.58f;
param_369 = (_e1346 - (0.12f * _e1358));
let _e1361 = wcR_f((&param_367), (&param_368), (&param_369));
let _e1363 = mix(mix(_e724, mix(_e1347, _e1348, vec3((0.35f * _e1350))), vec3(_e1354)), _e1357, vec3(_e1361));
let _e1366 = given.uOwn[7i];
let _e1368 = max(-(_e1366), 0f);
phi_7242_ = _e1363;
if (_e1368 > 0f) {
let _e1370 = (*p_9);
let _e1371 = wcHz;
let _e1374 = (_e1370 - vec2<f32>(-0.26f, (_e1371 + 0.12f)));
dq = _e1374;
let _e1375 = length(_e1374);
let _e1376 = wcLow;
let _e1377 = wcLit;
let _e1386 = wcLit;
let _e1388 = wcLow;
param_370 = 0.1f;
param_371 = -0.2f;
let _e1390 = dq[1u];
param_372 = _e1390;
let _e1391 = wcR_f((&param_370), (&param_371), (&param_372));
let _e1396 = wcW[1u];
param_373 = ((_e1374 * 9f) + vec2<f32>(3f, 3f));
let _e1400 = noise_f((&param_373));
param_374 = 0.4f;
param_375 = 0.7f;
param_376 = _e1400;
let _e1401 = wcR_f((&param_374), (&param_375), (&param_376));
param_377 = 0f;
param_378 = 0.3f;
param_379 = _e1368;
let _e1405 = wcR_f((&param_377), (&param_378), (&param_379));
let _e1409 = wcPx;
param_380 = _e1409;
param_381 = ((_e1375 - 0.1f) - (0.17f * _e1368));
let _e1410 = wcIn_f((&param_380), (&param_381));
phi_7242_ = mix(mix(_e1363, mix(_e1376, _e1377, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((0.55f * _e1368) * exp((_e1375 * -3f))))), (mix(mix(_e1386, vec3<f32>(1f, 0.97f, 0.9f), vec3<f32>(0.5f, 0.5f, 0.5f)), _e1388, vec3((_e1391 * 0.7f))) * (1f - ((0.12f * _e1396) * _e1401))), vec3((_e1405 * _e1410)));
}
let _e1415 = phi_7242_;
let _e1416 = (*p_9)[0u];
let _e1419 = given.uTravel;
let _e1422 = (*p_9)[1u];
let _e1424 = (*p_9)[0u];
let _e1427 = vec2<f32>(((_e1416 * 1.3f) + (_e1419 * 0.003f)), ((_e1422 * 9f) - (_e1424 * 1.6f)));
let _e1428 = wcLit;
let _e1429 = wcLow;
param_382 = _e1427;
let _e1431 = noise_f((&param_382));
param_383 = ((_e1427 * vec2<f32>(2.3f, 2.9f)) + vec2<f32>(4f, 4f));
let _e1435 = noise_f((&param_383));
param_384 = 0.48f;
param_385 = 0.85f;
param_386 = ((0.65f * _e1431) + (0.35f * _e1435));
let _e1438 = wcR_f((&param_384), (&param_385), (&param_386));
param_387 = 0.08f;
param_388 = 0.2f;
param_389 = _e1346;
let _e1440 = wcR_f((&param_387), (&param_388), (&param_389));
let _e1444 = (*p_9);
param_390 = _e1444;
let _e1445 = wcStars_f((&param_390));
param_391 = 0.05f;
param_392 = 0.3f;
param_393 = _e1346;
let _e1446 = wcR_f((&param_391), (&param_392), (&param_393));
let _e1449 = wcDim;
let _e1450 = wcDeep;
let _e1457 = mix(_e1449, (_e1450 * (1f - (0.3f * _e734))), vec3((0.45f + (0.4f * _e734))));
let _e1458 = wcLow;
param_394 = -0.05f;
param_395 = 0.1f;
let _e1461 = wcFh[1u];
param_396 = _e1461;
let _e1462 = wcR_f((&param_394), (&param_395), (&param_396));
param_397 = 0.05f;
param_398 = -0.01f;
param_399 = _e1346;
let _e1467 = wcR_f((&param_397), (&param_398), (&param_399));
let _e1472 = wcPx;
let _e1475 = wcFh[0u];
param_400 = -(_e1472);
let _e1478 = wcPx;
param_401 = _e1478;
param_402 = ((_e1475 - 0.018f) - _e1346);
let _e1479 = wcR_f((&param_400), (&param_401), (&param_402));
let _e1483 = (_e1329 + (mix((mix(_e1415, mix(_e1428, _e1429, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(((0.5f * _e1438) * _e1440))) + (_e1445 * _e1446)), mix(mix(_e1457, mix(_e1457, _e1458, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e1462)), _e724, vec3(((0.3f - (0.2f * _e734)) + (0.55f * _e1467)))), vec3(_e1479)) * _e1327));
let _e1484 = wcHz;
phi_7288_ = _e1483;
if (_e673 && (_e667 < _e1484)) {
let _e1487 = wcH;
let _e1488 = wcHz;
let _e1491 = (_e1487 / max((_e1488 - _e667), 0.004f));
let _e1492 = wcHz;
param_403 = 0.62f;
param_404 = 0f;
param_405 = (_e1492 - _e667);
let _e1494 = wcR_f((&param_403), (&param_404), (&param_405));
let _e1495 = (*p_9)[0u];
let _e1497 = vec2<f32>((_e1495 * _e1491), _e1491);
let _e1500 = given.uTime;
param_406 = ((_e1497 * vec2<f32>(3f, 11f)) + vec2<f32>(0f, (_e1500 * 0.15f)));
let _e1504 = noise_f((&param_406));
param_407 = ((_e1497 * vec2<f32>(9f, 31f)) - vec2((_e1500 * 0.2f)));
let _e1510 = noise_f((&param_407));
let _e1513 = ((_e1504 - 0.5f) + (0.5f * (_e1510 - 0.5f)));
let _e1514 = (*p_9);
let _e1516 = wcKz[3u];
param_408 = _e1516;
let _e1517 = wcHang_f((&param_408));
mq = ((_e1514 - _e1517) - vec2<f32>(0.012f, -0.02f));
let _e1521 = mq[0u];
let _e1526 = mq[0u];
param_409 = 0.05f;
param_410 = 0.3f;
param_411 = abs(_e1526);
let _e1528 = wcR_f((&param_409), (&param_410), (&param_411));
let _e1533 = mq[0u];
let _e1535 = mq[0u];
let _e1545 = wcDim;
let _e1546 = wcDeep;
let _e1549 = mq[1u];
param_412 = -0.01f;
param_413 = 0.01f;
param_414 = (mix((-0.025f - ((abs(_e1521) * mix(1.25f, 2.2f, max(_e733, 0f))) * (1f - (0.45f * _e1528)))), (-0.025f - (0.3f * (1f - exp(((-(_e1533) * _e1535) * 30f))))), max(-(_e733), 0f)) - _e1549);
let _e1551 = wcR_f((&param_412), (&param_413), (&param_414));
param_415 = -0.4f;
param_416 = -0.2f;
let _e1553 = (*p_9)[0u];
param_417 = _e1553;
let _e1554 = wcR_f((&param_415), (&param_416), (&param_417));
let _e1558 = wcDeep;
let _e1560 = wcTop;
let _e1568 = (mix(mix((_e1558 * vec3<f32>(0.62f, 0.75f, 0.75f)), _e1560, vec3<f32>(0.3f, 0.3f, 0.3f)), mix(_e1483, mix(_e1545, _e1546, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((0.75f * _e1551) * _e1554))), vec3((0.3f + (0.6f * _e1494)))) * (1f + (0.16f * _e1513)));
let _e1569 = (*p_9)[0u];
let _e1573 = wcHz;
param_418 = vec2<f32>(clamp(((_e1569 * 0.56179774f) + 0.5f), 0f, 1f), (1f - clamp(((_e1573 - _e667) * 2f), 0f, 1f)));
let _e1579 = piece_f((&param_418));
heard_2 = _e1579;
let _e1585 = heard_2[3u];
let _e1587 = given.uEnergy;
let _e1594 = wcLit;
let _e1597 = given.uHigh;
param_419 = 0.34f;
param_420 = 0.6f;
param_421 = _e1513;
let _e1600 = wcR_f((&param_419), (&param_420), (&param_421));
param_422 = 16f;
param_423 = 4f;
param_424 = _e1491;
let _e1603 = wcR_f((&param_422), (&param_423), (&param_424));
let _e1605 = (mix(_e1568, ((_e1568 * 0.75f) + (_e1579.xyz * 0.45f)), vec3(clamp((_e1585 * (0.3f + (0.5f * _e1587))), 0f, 1f))) + (((((_e1594 * 0.22f) * (0.3f + _e1597)) * _e1600) * _e1494) * _e1603));
let _e1606 = (*p_9)[0u];
let _e1608 = (*p_9)[0u];
param_425 = _e1608;
let _e1609 = wcZ_f((&param_425));
let _e1612 = wcHz;
let _e1615 = (*p_9)[0u];
param_426 = _e1615;
let _e1616 = wcZ_f((&param_426));
param_427 = _e1605;
param_428 = vec2<f32>((_e1606 + ((0.008f * _e1513) / _e1609)), (((2f * _e1612) - _e667) - (0.4f / _e1616)));
param_429 = 0.5f;
let _e1620 = wcLine_f((&param_427), (&param_428), (&param_429));
let _e1622 = wcHz;
param_430 = 0.07f;
param_431 = 0f;
param_432 = (_e1622 - _e667);
let _e1624 = wcR_f((&param_430), (&param_431), (&param_432));
let _e1628 = wcLit;
let _e1630 = given.uCue;
let _e1632 = (*p_9);
let _e1633 = wcVc;
let _e1635 = (*p_9);
let _e1636 = wcVc;
let _e1638 = dot((_e1632 - _e1633), (_e1635 - _e1636));
phi_7288_ = mix(_e1483, mix(mix(mix(_e1605, _e1620, vec3<f32>(0.6f, 0.6f, 0.6f)), _e724, vec3((0.5f * _e1624))), _e1628, vec3(((0.5f * _e1630) * exp((_e1638 * -14f))))), vec3(_e672));
}
let _e1648 = phi_7288_;
local_51 = _e1648;
continue;
} else {
break;
}
continuing {
let _e1723 = local_51;
phi_7232_ = _e1723;
phi_7229_ = (_e1331 + 1i);
}
}
let _e1651 = local_33;
return _e1651;
}
fn wcVillage_f(p_10: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_433: f32;
var q_7: vec2<f32>;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var phi_7175_: vec4<f32>;
var phi_7174_: i32;
var local_52: vec4<f32>;
var local_53: vec4<f32>;
let _e499 = wcW[1u];
let _e503 = given.uCue;
let _e506 = given.uKeys;
let _e508 = clamp((((0.4f + (0.6f * _e499)) + _e503) + _e506), 0f, 1f);
let _e509 = wcPx;
let _e510 = (_e509 * 38.461536f);
let _e511 = wcDim;
let _e512 = wcLit;
let _e514 = wcInk;
let _e517 = given.uVar;
let _e518 = vec3(_e517);
let _e519 = mix(mix(_e511, _e512, vec3<f32>(0.6f, 0.6f, 0.6f)), (_e514 * 1.6f), _e518);
let _e521 = wcDim;
let _e522 = wcLit;
phi_7175_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_7174_ = 0i;
loop {
let _e526 = phi_7175_;
let _e528 = phi_7174_;
local_52 = _e526;
if (_e528 < 11i) {
let _e530 = f32(_e528);
param_433 = (_e530 + 5f);
let _e532 = wcHash_f((&param_433));
let _e534 = (0.5f + (0.22f * _e532));
let _e535 = (*p_10);
let _e537 = (_e530 * 3.7f);
let _e549 = ((_e535 * vec2<f32>(38.461536f, 38.461536f)) - vec2<f32>((((_e537 - (floor((_e537 / 9f)) * 9f)) - 4.4f) * 1.05f), ((1.6f - (0.36f * _e530)) + (0.4f * _e532))));
q_7 = _e549;
let _e551 = q_7[0u];
let _e553 = select(0.74f, 1f, (_e551 > 0f));
let _e554 = q_7[0u];
let _e558 = q_7[1u];
param_434 = _e510;
param_435 = max((abs(_e554) - _e534), (abs((_e558 - 0.06f)) - 0.36f));
let _e563 = wcIn_f((&param_434), (&param_435));
let _e564 = q_7[1u];
let _e568 = q_7[0u];
let _e573 = q_7[1u];
param_436 = _e510;
param_437 = max(((0.6f * (_e564 - 0.42f)) - (0.45f * ((_e534 * 1.15f) - abs(_e568)))), (0.37f - _e573));
let _e576 = wcIn_f((&param_436), (&param_437));
let _e578 = wcInk;
let _e581 = q_7[0u];
let _e586 = q_7[1u];
param_438 = _e510;
param_439 = (max(abs((abs(_e581) - (0.45f * _e534))), abs((_e586 - 0.12f))) - 0.09f);
let _e591 = wcIn_f((&param_438), (&param_439));
let _e593 = mix((_e519 * _e553), mix(_e578, vec3<f32>(1f, 0.74f, 0.4f), vec3(_e508)), vec3(_e591));
let _e600 = (mix((_e519 * vec3<f32>(0.75f, 0.3f, 0.22f)), mix(_e521, _e522, vec3<f32>(0.5f, 0.5f, 0.5f)), _e518) * _e553);
let _e609 = dot(_e549, _e549);
let _e613 = (((vec3<f32>(1f, 0.74f, 0.4f) * _e508) * 0.1f) * exp((_e609 * -1.1f)));
local_53 = (mix(mix(_e526, vec4<f32>(_e593.x, _e593.y, _e593.z, 1f), vec4(_e563)), vec4<f32>(_e600.x, _e600.y, _e600.z, 1f), vec4(_e576)) + vec4<f32>(_e613.x, _e613.y, _e613.z, 0f));
continue;
} else {
break;
}
continuing {
let _e624 = local_53;
phi_7175_ = _e624;
phi_7174_ = (_e528 + 1i);
}
}
let _e621 = local_52;
return _e621;
}
fn wcMasts_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var o: vec2<f32>;
var q_8: vec2<f32>;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var phi_7176_: i32;
var phi_7177_: f32;
var phi_7178_: i32;
var phi_2375_: bool;
var phi_2376_: bool;
o = vec2<f32>(0f, 0f);
phi_7176_ = 0i;
loop {
let _e499 = phi_7176_;
if (_e499 < 2i) {
if (_e499 == 0i) {
let _e503 = wcKz[1u];
phi_7177_ = _e503;
} else {
let _e505 = wcKz[2u];
phi_7177_ = _e505;
}
let _e507 = phi_7177_;
let _e508 = (*p_11);
param_440 = _e507;
let _e509 = wcHang_f((&param_440));
q_8 = ((_e508 - _e509) * _e507);
phi_7178_ = 0i;
loop {
let _e513 = phi_7178_;
let _e514 = (_e513 < 1i);
phi_2376_ = _e514;
if _e514 {
let _e516 = q_8[0u];
let _e518 = (abs(_e516) < 0.2f);
phi_2375_ = _e518;
if _e518 {
let _e520 = q_8[1u];
phi_2375_ = (_e520 < 0.1f);
}
let _e523 = phi_2375_;
phi_2376_ = _e523;
}
let _e525 = phi_2376_;
if _e525 {
let _e527 = q_8[1u];
let _e529 = (0.028f - (0.02f * _e527));
let _e530 = wcPx;
let _e533 = q_8[0u];
let _e534 = abs(_e533);
let _e535 = q_8[1u];
let _e541 = (_e534 - _e529);
let _e551 = q_8[1u];
let _e554 = q_8[1u];
param_441 = (_e530 * _e507);
param_442 = min(max(min((abs(_e541) - 0.009f), max(_e541, ((abs(((_e534 / _e529) - (abs((fract((_e535 * 9f)) - 0.5f)) * 2f))) * 0.03f) - 0.006f))), _e551), max((_e534 - 0.16f), (abs(_e554) - 0.014f)));
let _e559 = wcIn_f((&param_441), (&param_442));
let _e561 = (*p_11)[1u];
let _e562 = wcHz;
let _e565 = wcH;
param_443 = 0f;
param_444 = 0.3f;
param_445 = (((_e561 - _e562) * _e507) + _e565);
let _e567 = wcR_f((&param_443), (&param_444), (&param_445));
o[_e499] = (_e559 * _e567);
continue;
} else {
break;
}
continuing {
phi_7178_ = (_e513 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7176_ = (_e499 + 1i);
}
}
let _e572 = o;
return _e572;
}
fn band_f(x_4: ptr<function, f32>) -> f32 {
let _e490 = (*x_4);
let _e492 = (clamp(_e490, 0f, 1f) * 15f);
let _e494 = i32(floor(_e492));
let _e497 = given.uBands[_e494];
let _e502 = given.uBands[min((_e494 + 1i), 15i)];
return mix(_e497, _e502, fract(_e492));
}
fn wcFar_f(x_5: ptr<function, f32>) -> vec2<f32> {
var param_446: f32;
var h_2: vec2<f32>;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var phi_7171_: f32;
var phi_7170_: i32;
var phi_7173_: f32;
var local_54: f32;
var local_55: f32;
let _e498 = (*x_5);
let _e500 = ((_e498 * 8.6f) + 8f);
let _e503 = given.uOwn[5i];
param_446 = (_e500 * 7f);
let _e505 = wcN1_f((&param_446));
h_2 = vec2<f32>(0f, 0f);
phi_7171_ = 0f;
phi_7170_ = -1i;
loop {
let _e509 = phi_7171_;
let _e511 = phi_7170_;
local_54 = _e509;
if (_e511 < 2i) {
let _e515 = (floor(_e500) + f32(_e511));
param_447 = (_e515 + 71f);
let _e517 = wcHash_f((&param_447));
param_448 = (_e515 + 7f);
let _e521 = wcHash_f((&param_448));
let _e523 = (((_e500 - _e515) - 0.35f) - (0.3f * _e521));
let _e527 = max(_e503, 0f);
let _e531 = (abs(_e523) / ((mix(0.62f, 1f, _e517) * 0.86f) * (1f - (0.25f * _e527))));
let _e534 = (_e531 + ((0.5f * (_e505 - 0.5f)) * min(_e531, 0.3f)));
let _e545 = max(-(_e503), 0f);
param_449 = clamp((_e515 * 0.06666667f), 0f, 1f);
let _e552 = band_f((&param_449));
let _e560 = ((mix(max((1f - (_e534 * (1.25f - (0.25f * _e534)))), 0f), exp(((-(_e534) * _e534) * 2.2f)), _e545) * ((0.03f + ((0.075f * _e517) * _e517)) + (0.04f * _e552))) * ((1f + (2.6f * _e527)) + (0.4f * _e545)));
let _e562 = h_2[0u];
if (_e560 > _e562) {
let _e564 = h_2[0u];
h_2 = vec2<f32>(_e560, _e523);
phi_7173_ = _e564;
} else {
phi_7173_ = max(_e509, _e560);
}
let _e568 = phi_7173_;
local_55 = _e568;
continue;
} else {
break;
}
continuing {
let _e583 = local_55;
phi_7171_ = _e583;
phi_7170_ = (_e511 + 1i);
}
}
let _e571 = h_2[0u];
let _e573 = h_2[1u];
let _e574 = h_2[0u];
let _e576 = local_54;
param_450 = 0f;
param_451 = 0.035f;
param_452 = (_e574 - _e576);
let _e578 = wcR_f((&param_450), (&param_451), (&param_452));
return vec2<f32>(_e571, (_e573 * _e578));
}
fn wcHour_f(day: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e492 = (*day);
let _e494 = wcW[0u];
let _e496 = (*night);
let _e498 = wcW[1u];
let _e501 = (*eve);
let _e503 = wcW[2u];
return (((_e492 * _e494) + (_e496 * _e498)) + (_e501 * _e503));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_453: vec3<f32>;
var param_454: vec3<f32>;
var param_455: vec3<f32>;
var param_456: vec3<f32>;
var param_457: vec3<f32>;
var param_458: vec3<f32>;
var param_459: vec3<f32>;
var param_460: vec3<f32>;
var param_461: vec3<f32>;
var param_462: vec3<f32>;
var param_463: vec3<f32>;
var param_464: vec3<f32>;
var param_465: vec3<f32>;
var param_466: vec3<f32>;
var param_467: vec3<f32>;
var param_468: vec3<f32>;
var param_469: vec3<f32>;
var param_470: vec3<f32>;
var param_471: vec3<f32>;
var param_472: vec3<f32>;
var param_473: vec3<f32>;
var param_474: f32;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var param_477: vec2<f32>;
var param_478: vec2<f32>;
var param_479: vec3<f32>;
var param_480: vec2<f32>;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: f32;
var param_485: f32;
var param_486: vec3<f32>;
var param_487: vec2<f32>;
var param_488: vec3<f32>;
var param_489: vec2<f32>;
var param_490: f32;
var phi_7457_: f32;
var phi_7458_: f32;
var phi_6318_: bool;
var phi_6319_: bool;
var phi_7459_: f32;
var phi_7460_: vec2<f32>;
var phi_7461_: i32;
var phi_6372_: bool;
var phi_6373_: bool;
var phi_7466_: vec3<f32>;
var phi_7462_: i32;
var phi_7465_: vec3<f32>;
var phi_7463_: i32;
var phi_7475_: f32;
var local_56: vec3<f32>;
var local_57: vec3<f32>;
var phi_7476_: vec3<f32>;
var phi_7477_: f32;
var local_58: vec3<f32>;
var local_59: vec3<f32>;
var local_60: vec3<f32>;
var local_61: vec3<f32>;
let _e530 = given.uOwn[0i];
let _e533 = given.uOwn[1i];
let _e536 = given.uOwn[4i];
let _e537 = max(_e536, 0f);
let _e539 = (1f - (0.48f * _e537));
let _e541 = given.uVar;
let _e542 = (_e541 < 0.5f);
wcW = vec3<f32>((1f - abs(_e530)), max(-(_e530), 0f), max(_e530, 0f));
let _e549 = !(_e542);
if _e549 {
let _e550 = wcW;
wcW = _e550.yxz;
}
param_453 = vec3<f32>(0.5f, 0.68f, 0.79f);
param_454 = vec3<f32>(0.025f, 0.05f, 0.12f);
param_455 = vec3<f32>(0.28f, 0.19f, 0.38f);
let _e552 = wcHour_f((&param_453), (&param_454), (&param_455));
wcTop = _e552;
param_456 = vec3<f32>(0.82f, 0.87f, 0.87f);
param_457 = vec3<f32>(0.08f, 0.14f, 0.26f);
param_458 = vec3<f32>(0.74f, 0.37f, 0.4f);
let _e553 = wcHour_f((&param_456), (&param_457), (&param_458));
wcMid = _e553;
param_459 = vec3<f32>(0.99f, 0.84f, 0.7f);
param_460 = vec3<f32>(0.2f, 0.28f, 0.41f);
param_461 = vec3<f32>(1f, 0.6f, 0.33f);
let _e554 = wcHour_f((&param_459), (&param_460), (&param_461));
wcLow = _e554;
param_462 = vec3<f32>(1f, 0.95f, 0.88f);
param_463 = vec3<f32>(0.6f, 0.7f, 0.86f);
param_464 = vec3<f32>(1f, 0.69f, 0.52f);
let _e555 = wcHour_f((&param_462), (&param_463), (&param_464));
wcLit = _e555;
param_465 = vec3<f32>(0.63f, 0.71f, 0.83f);
param_466 = vec3<f32>(0.18f, 0.26f, 0.43f);
param_467 = vec3<f32>(0.46f, 0.31f, 0.49f);
let _e556 = wcHour_f((&param_465), (&param_466), (&param_467));
wcDim = _e556;
param_468 = vec3<f32>(0.43f, 0.54f, 0.71f);
param_469 = vec3<f32>(0.07f, 0.12f, 0.24f);
param_470 = vec3<f32>(0.27f, 0.18f, 0.38f);
let _e557 = wcHour_f((&param_468), (&param_469), (&param_470));
wcDeep = _e557;
param_471 = vec3<f32>(0.13f, 0.16f, 0.22f);
param_472 = vec3<f32>(0.02f, 0.032f, 0.06f);
param_473 = vec3<f32>(0.1f, 0.06f, 0.13f);
let _e558 = wcHour_f((&param_471), (&param_472), (&param_473));
wcInk = _e558;
let _e560 = given.uTime;
wcClock = (_e560 - (floor((_e560 / 6283.185f)) * 6283.185f));
let _e566 = given.uLoop;
wcLc = (0.5f - (0.5f * cos((6.2831855f * _e566))));
let _e572 = given.uCue;
wcOpen = clamp((((4f * _e572) * (1f - _e572)) + max(-(_e533), 0f)), 0f, 1f);
let _e582 = given.uOwn[3i];
if (_e582 < 0f) {
phi_7457_ = (-2.2f * _e582);
} else {
phi_7457_ = (-0.5f * _e582);
}
let _e587 = phi_7457_;
wcSp = (1.15f * exp2(_e587));
let _e591 = given.uTravel;
wcPh = ((_e591 * 0.02f) + 0.08f);
let _e596 = given.uOwn[2i];
wcRnd = max(-(_e596), 0f);
wcTram = max(_e596, 0f);
wcA = select(1.2f, -1.36f, _e542);
wcB = select(-0.42f, 0.56f, _e542);
wcHz = select(0.36f, -0.02f, _e542);
if _e542 {
let _e604 = given.uDrone;
phi_7458_ = ((0.56f - (0.1f * _e604)) - (0.1f * max(_e533, 0f)));
} else {
phi_7458_ = 1.05f;
}
let _e611 = phi_7458_;
wcH = _e611;
let _e612 = vec4(_e542);
wcKz = select(vec4<f32>(0.5f, 2.6f, 6f, 12f), vec4<f32>(0.5f, 3f, 5.6f, 9f), _e612);
wcKw = select(vec4<f32>(-0.22f, -0.42f, -0.52f, -0.6f), vec4<f32>(0.62f, 0.47f, 1.12f, 2.5f), _e612);
let _e618 = given.uPhrase;
let _e621 = wcClock;
wcSag = (select(vec3<f32>(0.1f, 0.1f, 0.12f), vec3<f32>(0.24f, 0.13f, 0.16f), vec3(_e542)) + (sin((vec3((_e621 * 0.9f)) - vec3<f32>(0f, 1.3f, 2.6f))) * (0.004f + (0.03f * _e618))));
let _e628 = (*p_12);
(*p_12) = ((_e628 * _e539) + (select(vec2<f32>(0.12f, 0f), vec2<f32>(-0.08f, 0.02f), vec2(_e542)) * _e537));
let _e636 = given.uRes[1u];
wcPx = ((1.1f / _e636) * _e539);
let _e645 = (*p_12)[1u];
(*p_12)[1u] = (_e645 + ((0.2f * max(-(_e536), 0f)) * select(1f, -1f, _e542)));
wcFh = vec2<f32>(0f, 0f);
wcVil = vec4<f32>(0f, 0f, 0f, 0f);
let _e647 = (*p_12)[1u];
let _e649 = (_e647 > select(0.2f, -0.06f, _e542));
phi_6319_ = _e649;
if !(_e649) {
phi_6318_ = _e542;
if _e542 {
let _e653 = given.uOwn[6i];
phi_6318_ = (max(-(_e653), 0f) > 0f);
}
let _e658 = phi_6318_;
phi_6319_ = _e658;
}
let _e660 = phi_6319_;
if _e660 {
if _e542 {
let _e662 = (*p_12)[0u];
phi_7459_ = _e662;
} else {
let _e664 = (*p_12)[0u];
phi_7459_ = ((_e664 * 0.8f) + 0.06f);
}
let _e668 = phi_7459_;
param_474 = _e668;
let _e669 = wcFar_f((&param_474));
wcFh = _e669;
}
let _e670 = (*p_12);
param_475 = _e670;
let _e671 = wcMasts_f((&param_475));
wcMa = _e671;
if _e542 {
let _e672 = wcHz;
phi_7460_ = vec2<f32>(0.26f, (_e672 - 0.27f));
} else {
let _e675 = wcHz;
phi_7460_ = vec2<f32>(0.33f, (_e675 - 0.12f));
}
let _e679 = phi_7460_;
wcVc = _e679;
phi_7461_ = 0i;
loop {
let _e681 = phi_7461_;
let _e682 = (_e681 < 1i);
phi_6373_ = _e682;
if _e682 {
let _e683 = wcOpen;
let _e684 = (_e683 > 0.003f);
phi_6372_ = _e684;
if _e684 {
let _e685 = (*p_12);
let _e686 = wcVc;
phi_6372_ = (length(((_e685 - _e686) + vec2<f32>(0.03f, 0.03f))) < 0.2f);
}
let _e692 = phi_6372_;
phi_6373_ = _e692;
}
let _e694 = phi_6373_;
if _e694 {
let _e695 = (*p_12);
let _e696 = wcVc;
param_476 = ((_e695 - _e696) + vec2<f32>(select(0f, 0.06f, _e542), 0f));
let _e701 = wcVillage_f((&param_476));
wcVil = _e701;
continue;
} else {
break;
}
continuing {
phi_7461_ = (_e681 + 1i);
}
}
phi_7466_ = vec3<f32>(0f, 0f, 0f);
phi_7462_ = 0i;
loop {
let _e704 = phi_7466_;
let _e706 = phi_7462_;
local_59 = _e704;
if ((_e706 < 1i) && _e542) {
let _e709 = (*p_12);
param_477 = _e709;
let _e710 = wcSea_f((&param_477));
local_58 = _e710;
continue;
} else {
break;
}
continuing {
let _e801 = local_58;
phi_7466_ = _e801;
phi_7462_ = (_e706 + 1i);
}
}
let _e805 = local_59;
phi_7465_ = _e805;
phi_7463_ = 0i;
loop {
let _e713 = phi_7465_;
let _e715 = phi_7463_;
local_56 = _e713;
local_57 = _e713;
local_61 = _e713;
if ((_e715 < 1i) && _e549) {
let _e718 = (*p_12);
param_478 = _e718;
let _e719 = wcSlope_f((&param_478));
local_60 = _e719;
continue;
} else {
break;
}
continuing {
let _e807 = local_60;
phi_7465_ = _e807;
phi_7463_ = (_e715 + 1i);
}
}
let _e723 = given.uOwn[7i];
let _e724 = max(_e723, 0f);
let _e814 = local_61;
phi_7476_ = _e814;
if (_e724 > 0f) {
let _e726 = wcKz;
let _e727 = wcKw;
let _e728 = wcSag;
let _e729 = wcA;
let _e730 = wcB;
let _e731 = wcPh;
wcA = select(-1.15f, 1.15f, _e542);
wcB = select(0.3f, -0.42f, _e542);
wcPh = (0.4f - (_e591 * 0.017f));
wcKz = select(vec4<f32>(0.5f, 13f, 13.1f, 13.2f), vec4<f32>(0.5f, 9f, 9.1f, 9.2f), _e612);
wcKw = select(vec4<f32>(0.02f, -0.5f, -0.5f, -0.5f), vec4<f32>(0.3f, 1.5f, 1.5f, 1.5f), _e612);
wcSag = (_e728 + vec3(select(0.2f, 0.5f, _e542)));
if _e542 {
let _e742 = wcW[1u];
let _e745 = wcW[2u];
phi_7475_ = ((_e742 * 0.85f) + (_e745 * 0.3f));
} else {
let _e749 = wcW[0u];
phi_7475_ = (0.8f - (0.4f * _e749));
}
let _e753 = phi_7475_;
let _e755 = local_56;
param_479 = _e755;
let _e756 = (*p_12);
param_480 = _e756;
param_481 = _e753;
let _e757 = wcLine_f((&param_479), (&param_480), (&param_481));
param_482 = 0f;
param_483 = 0.4f;
param_484 = _e724;
let _e758 = wcR_f((&param_482), (&param_483), (&param_484));
let _e761 = local_57;
wcKz = _e726;
wcKw = _e727;
wcSag = _e728;
wcA = _e729;
wcB = _e730;
wcPh = _e731;
phi_7476_ = mix(_e761, _e757, vec3(_e758));
}
let _e764 = phi_7476_;
let _e765 = (*p_12);
let _e767 = wcKz[3u];
param_485 = _e767;
let _e768 = wcHang_f((&param_485));
param_486 = _e764;
param_487 = ((_e765 - _e768) - vec2<f32>(select(0f, 0.012f, _e542), -0.012f));
let _e773 = wcStation_f((&param_486), (&param_487));
if _e542 {
let _e775 = wcW[1u];
let _e778 = wcW[2u];
phi_7477_ = ((_e775 * 0.85f) + (_e778 * 0.3f));
} else {
let _e782 = wcW[0u];
phi_7477_ = (0.8f - (0.4f * _e782));
}
let _e786 = phi_7477_;
param_488 = _e773;
let _e787 = (*p_12);
param_489 = _e787;
param_490 = _e786;
let _e788 = wcLine_f((&param_488), (&param_489), (&param_490));
return clamp(_e788, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_491: f32;
var phi_7480_: f32;
let _e493 = given.uStand[0u];
param_491 = _e493;
let _e494 = rot_f((&param_491));
let _e495 = (*p_13);
(*p_13) = (_e494 * _e495);
let _e499 = given.uBend[0u];
if (_e499 > 1.5f) {
let _e501 = (6.2831855f / _e499);
let _e502 = (*p_13);
let _e503 = length(_e502);
if (_e503 > 0.00001f) {
let _e506 = (*p_13)[1u];
let _e508 = (*p_13)[0u];
phi_7480_ = atan2(_e506, _e508);
} else {
phi_7480_ = 0f;
}
let _e511 = phi_7480_;
let _e518 = abs(((_e511 - (floor((_e511 / _e501)) * _e501)) - (3.1415927f / _e499)));
(*p_13) = (vec2<f32>(cos(_e518), sin(_e518)) * _e503);
}
let _e525 = given.uBend[1u];
let _e527 = (*p_13);
let _e528 = (*p_13);
let _e533 = (*p_13);
(*p_13) = (_e533 * max(0.2f, (1f + ((0.55f * _e525) * dot(_e527, _e528)))));
let _e537 = given.uBend[2u];
let _e540 = (*p_13)[1u];
let _e543 = given.uTime;
let _e547 = (*p_13)[1u];
let _e555 = (*p_13)[0u];
let _e560 = (*p_13)[0u];
let _e569 = (*p_13);
(*p_13) = (_e569 + (vec2<f32>((sin(((_e540 * 9f) + (_e543 * 0.53f))) + (0.6f * sin(((_e547 * 21f) - (_e543 * 0.71f))))), (sin(((_e555 * 8f) - (_e543 * 0.47f))) + (0.6f * sin(((_e560 * 19f) + (_e543 * 0.67f)))))) * (0.02f * _e537)));
let _e571 = (*p_13);
let _e574 = given.uStand[3u];
let _e578 = given.uStand;
return ((_e571 / vec2(_e574)) + _e578.yz);
}
fn main_1() {
var param_492: vec2<f32>;
var param_493: vec2<f32>;
var param_494: vec3<f32>;
var param_495: vec2<f32>;
var param_496: vec3<f32>;
var param_497: f32;
var param_498: vec3<f32>;
var param_499: vec2<f32>;
var phi_7130_: vec2<f32>;
var phi_7131_: vec3<f32>;
let _e498 = gl_FragCoord_1[0u];
let _e501 = given.uRes[1u];
let _e503 = gl_FragCoord_1[1u];
let _e505 = gl_FragCoord_1;
let _e510 = vec4<f32>(_e498, (_e501 - _e503), _e505.z, _e505.w).xy;
let _e512 = given.uRes;
let _e516 = ((_e510 - (_e512 * 0.5f)) / vec2(_e501));
let _e518 = given.uSize;
let _e521 = (_e516 / vec2((0.5f + _e518)));
let _e523 = given.uWorld;
let _e524 = (_e523 > 0.5f);
phi_7130_ = _e521;
if _e524 {
param_492 = _e521;
let _e525 = worldStand_f((&param_492));
phi_7130_ = _e525;
}
let _e527 = phi_7130_;
param_493 = _e527;
let _e528 = render_f((&param_493));
let _e529 = max(_e528, vec3<f32>(0f, 0f, 0f));
phi_7131_ = _e529;
if _e524 {
param_494 = _e529;
param_495 = _e516;
let _e530 = worldColour_f((&param_494), (&param_495));
phi_7131_ = _e530;
}
let _e532 = phi_7131_;
param_496 = _e532;
let _e534 = given.uHue;
param_497 = _e534;
let _e535 = hueShift_f((&param_496), (&param_497));
param_498 = _e535;
let _e536 = grade_f((&param_498));
let _e538 = given.uTime;
param_499 = (_e510 + vec2((fract(_e538) * 91.7f)));
let _e543 = hash21_f((&param_499));
let _e548 = clamp((_e536 + vec3(((_e543 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e548.x, _e548.y, _e548.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
