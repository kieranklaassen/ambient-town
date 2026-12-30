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
var<private> rwHit: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> rwPx: f32;
var<private> rwSky: vec3<f32>;
var<private> rwSun: vec3<f32>;
var<private> rwL: vec3<f32>;
var<private> rwWht: f32;
var<private> rwBlk: f32;
var<private> rwWin: vec4<f32>;
var<private> rwDark: f32;
var<private> rwFew: f32;
var<private> rwBig: f32;
var<private> rwAng: vec3<f32>;
var<private> rwStep: f32;
var<private> rwLoud: f32;
var<private> rwLine: f32;
var<private> rwRing: f32;
var<private> rwSy: f32;
var<private> rwTrem: f32;
var<private> rwAu: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e441 = (*p);
(*p) = fract((_e441 * vec2<f32>(105.354f, 406.228f)));
let _e444 = (*p);
let _e445 = (*p);
let _e448 = (*p);
(*p) = (_e448 + vec2(dot(_e444, (_e445 + vec2<f32>(47.04f, 47.04f)))));
let _e452 = (*p)[0u];
let _e454 = (*p)[1u];
return fract((_e452 * _e454));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e441 = (*c);
let _e449 = (*c)[2u];
let _e453 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e441.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e453)) * _e449);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e443 = (*c_1);
let _e448 = (*c_1);
let _e454 = (*c_1)[2u];
let _e456 = (*c_1)[1u];
let _e459 = mix(vec4<f32>(_e443.z, _e443.y, -1f, 0.6666667f), vec4<f32>(_e448.y, _e448.z, 0f, -0.33333334f), vec4(step(_e454, _e456)));
q = _e459;
let _e462 = (*c_1)[0u];
let _e467 = (*c_1)[0u];
let _e472 = q[0u];
let _e473 = (*c_1)[0u];
r = mix(vec4<f32>(_e459.x, _e459.y, _e459.w, _e462), vec4<f32>(_e467, _e459.y, _e459.z, _e459.x), vec4(step(_e472, _e473)));
let _e478 = r[0u];
let _e480 = r[3u];
let _e482 = r[1u];
let _e484 = (_e478 - min(_e480, _e482));
let _e486 = r[2u];
let _e487 = r[3u];
let _e488 = r[1u];
let _e495 = r[0u];
let _e498 = r[0u];
return vec3<f32>(abs((_e486 + ((_e487 - _e488) / ((6f * _e484) + 0.000001f)))), (_e484 / (_e495 + 0.000001f)), _e498);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5822_: bool;
let _e445 = given.uCalm;
let _e446 = (_e445 <= 0f);
phi_5822_ = _e446;
if _e446 {
let _e448 = given.uPull;
phi_5822_ = (_e448 <= 0f);
}
let _e451 = phi_5822_;
if _e451 {
let _e452 = (*c_2);
return _e452;
}
let _e453 = (*c_2);
param = _e453;
let _e454 = gradeToHsv_f((&param));
h = _e454;
let _e456 = given.uArcMid;
let _e458 = given.uArcWide;
let _e460 = h[0u];
let _e468 = h[1u];
let _e471 = h[2u];
param_1 = vec3<f32>(fract((_e456 + (_e458 * sin((6.2831855f * (_e460 - 0.32f)))))), (_e468 * 0.9f), _e471);
let _e473 = gradeToRgb_f((&param_1));
let _e474 = (*c_2);
let _e476 = given.uPull;
(*c_2) = mix(_e474, _e473, vec3(_e476));
let _e479 = (*c_2);
let _e481 = (*c_2);
(*c_2) = mix(_e481, vec3(dot(_e479, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e445));
let _e485 = min(_e445, 0.5f);
let _e486 = (*c_2);
return ((_e486 * (1f - (0.2f * _e485))) + vec3((0.024f * _e485)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e442 = (*turn);
let _e443 = (_e442 * 6.2831855f);
let _e444 = cos(_e443);
let _e445 = (*c_3);
let _e447 = (*c_3);
let _e452 = (*c_3);
return (((_e445 * _e444) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e447) * sin(_e443))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e452)) * (1f - _e444)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e441 = (*c_4);
return dot(_e441, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6618_: f32;
var phi_6619_: vec3<f32>;
var phi_6620_: f32;
let _e445 = (*c_5);
let _e449 = given.uTouch[0u];
(*c_5) = (min(_e445, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e449)));
let _e453 = (*c_5);
let _e456 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e453, vec3((1f + (select(1.1f, 0.7f, (_e456 < 0f)) * _e456)))), vec3<f32>(0f, 0f, 0f));
let _e464 = (*c_5);
param_2 = _e464;
let _e465 = worldLight_f((&param_2));
let _e468 = given.uTouch[3u];
phi_6618_ = _e465;
if (_e468 > 0f) {
let _e470 = (*c_5);
(*c_5) = max((_e470 + vec3((_e468 * (1f - (2f * min(_e465, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e478 = (*c_5);
param_3 = _e478;
let _e479 = worldLight_f((&param_3));
phi_6618_ = _e479;
}
let _e481 = phi_6618_;
let _e483 = given.uToned;
if (_e483 > 0f) {
let _e485 = clamp(_e481, 0f, 1f);
if (_e485 < 0.5f) {
let _e489 = given.uTones[0i];
let _e492 = given.uTones[1i];
phi_6619_ = mix(_e489, _e492, vec3(smoothstep(0f, 0.5f, _e485)));
} else {
let _e498 = given.uTones[1i];
let _e501 = given.uTones[2i];
phi_6619_ = mix(_e498, _e501, vec3(smoothstep(0.5f, 1f, _e485)));
}
let _e506 = phi_6619_;
let _e507 = (*c_5);
(*c_5) = mix(_e507, _e506, vec3(_e483));
}
let _e510 = (*c_5);
param_4 = _e510;
let _e511 = worldLight_f((&param_4));
let _e513 = (*c_5);
let _e516 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e511), _e513, vec3((1f + (select(1.2f, 1f, (_e516 < 0f)) * _e516)))), vec3<f32>(0f, 0f, 0f));
let _e526 = given.uMist[3u];
if (_e526 > 0f) {
let _e529 = (*p_1)[1u];
let _e531 = clamp((0.5f + _e529), 0f, 1f);
let _e533 = given.uMistFrom;
if (_e533 < 0f) {
phi_6620_ = mix(1f, (1f - _e531), -(_e533));
} else {
phi_6620_ = mix(1f, _e531, _e533);
}
let _e540 = phi_6620_;
let _e541 = (*c_5);
let _e543 = given.uMist;
(*c_5) = mix(_e541, _e543.xyz, vec3(clamp((_e526 * mix(1f, (1.4f * _e540), abs(_e533))), 0f, 1f)));
}
let _e552 = (*c_5);
let _e554 = given.uEdge;
let _e555 = (*p_1);
return (_e552 * (1f - (_e554 * smoothstep(0.3f, 1.05f, length((_e555 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e441 = (*light);
(*light) = max(_e441, vec3<f32>(0f, 0f, 0f));
let _e443 = (*light);
let _e444 = (*light);
let _e448 = (*light);
(*light) = ((_e443 * (vec3<f32>(1f, 1f, 1f) + (_e444 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e448));
let _e451 = (*light);
return pow(_e451, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rwIn_f(x: ptr<function, f32>, a: ptr<function, f32>, b: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e444 = (*x);
let _e445 = (*a);
let _e447 = (*w);
let _e451 = (*b);
let _e452 = (*x);
let _e454 = (*w);
return (clamp((((_e444 - _e445) / _e447) + 0.5f), 0f, 1f) * clamp((((_e451 - _e452) / _e454) + 0.5f), 0f, 1f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_269_: bool;
var phi_276_: bool;
var phi_283_: bool;
let _e442 = (*uv)[0u];
let _e443 = (_e442 < 0f);
phi_269_ = _e443;
if !(_e443) {
let _e445 = (*uv)[0u];
phi_269_ = (_e445 > 1f);
}
let _e448 = phi_269_;
phi_276_ = _e448;
if !(_e448) {
let _e451 = (*uv)[1u];
phi_276_ = (_e451 < 0f);
}
let _e454 = phi_276_;
phi_283_ = _e454;
if !(_e454) {
let _e457 = (*uv)[1u];
phi_283_ = (_e457 > 1f);
}
let _e460 = phi_283_;
if _e460 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e461 = (*uv);
let _e462 = textureSample(uMapT, uMapS, _e461);
return _e462;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e446 = (*p_2);
let _e447 = floor(_e446);
let _e448 = (*p_2);
let _e449 = fract(_e448);
f = ((_e449 * _e449) * (vec2<f32>(3f, 3f) - (_e449 * 2f)));
param_5 = _e447;
let _e454 = hash21_f((&param_5));
param_6 = (_e447 + vec2<f32>(1f, 0f));
let _e456 = hash21_f((&param_6));
let _e458 = f[0u];
param_7 = (_e447 + vec2<f32>(0f, 1f));
let _e461 = hash21_f((&param_7));
param_8 = (_e447 + vec2<f32>(1f, 1f));
let _e463 = hash21_f((&param_8));
let _e464 = f[0u];
let _e467 = f[1u];
return mix(mix(_e454, _e456, _e458), mix(_e461, _e463, _e464), _e467);
}
fn rwAir_f(rd: ptr<function, vec3<f32>>, night: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e445 = (*rd);
let _e448 = max(length(_e445.xz), 0.001f);
let _e450 = (*rd)[1u];
let _e451 = (_e450 / _e448);
let _e452 = rwPx;
let _e453 = (2f * _e452);
let _e454 = (*rd);
let _e457 = (_e454.xz / vec2(_e448));
let _e458 = rwSky;
let _e460 = rwSun;
let _e463 = rwSky;
let _e465 = (*night);
let _e467 = mix(((_e458 * 0.9f) + (_e460 * 0.22f)), (_e463 * 0.8f), vec3(_e465));
let _e468 = rwSky;
let _e469 = (*night);
let _e472 = max(_e451, 0f);
let _e479 = rwSun;
let _e480 = (*night);
let _e484 = (*rd);
let _e485 = rwL;
param_9 = ((_e457 * 3.1f) + vec2<f32>(2f, 2f));
let _e495 = noise_f((&param_9));
param_10 = (_e457 * 14f);
let _e499 = noise_f((&param_10));
param_11 = ((_e457 * 6f) + vec2<f32>(9f, 9f));
let _e504 = noise_f((&param_11));
let _e507 = rwSky;
let _e510 = (_e452 * -2f);
let _e515 = rwSky;
let _e522 = (*night);
return mix(mix(mix(_e467, (_e515 * 0.26f), vec3<f32>(0.7f, 0.7f, 0.7f)), mix(mix(_e467, (_e507 * 0.4f), vec3<f32>(0.5f, 0.5f, 0.5f)), (mix(_e467, (_e468 * mix(0.5f, 0.3f, _e469)), vec3(clamp((1f - exp((-3f * _e472))), 0f, 1f))) + (((_e479 * (1f - _e480)) * 0.5f) * pow(clamp(((dot(_e484, _e485) * 0.5f) + 0.5f), 0f, 1f), 6f))), vec3(smoothstep(_e510, _e453, (_e451 - ((0.03f + (0.075f * _e495)) + (0.02f * _e499)))))), vec3(smoothstep(_e510, _e453, (_e451 - (0.005f + (0.045f * _e504)))))), _e467, vec3(((1f - _e522) * exp((-90f * _e472)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e441 = (*n);
return fract((sin((_e441 * 127.1f)) * 43758.547f));
}
fn rwRoom_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>, q_1: ptr<function, vec3<f32>>, id: ptr<function, i32>, c_6: ptr<function, vec3<f32>>, sun: ptr<function, f32>) {
var t3_: vec3<f32>;
var k: vec2<f32>;
var u: vec3<f32>;
var param_12: f32;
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
var param_66: vec3<f32>;
var param_67: f32;
var phi_5994_: f32;
var phi_5995_: f32;
var phi_5996_: f32;
var phi_5997_: i32;
var phi_5998_: i32;
var phi_711_: bool;
var phi_5999_: vec2<f32>;
var phi_6000_: vec3<f32>;
var phi_6001_: f32;
var phi_6006_: f32;
var phi_6014_: vec3<f32>;
var phi_6008_: f32;
var phi_976_: bool;
var phi_6010_: f32;
var phi_6015_: vec3<f32>;
var phi_6016_: vec3<f32>;
var phi_6017_: f32;
var phi_6019_: vec3<f32>;
let _e506 = (*rd_1);
let _e510 = (*rd_1)[0u];
if (_e510 < 0f) {
let _e513 = (*ro)[0u];
let _e516 = given.uOwn[6i];
phi_5994_ = (_e513 - (-2.3f * exp2((6f * max(_e516, 0f)))));
} else {
let _e524 = given.uOwn[6i];
let _e530 = (*ro)[0u];
phi_5994_ = ((1.75f * exp2((6f * max(_e524, 0f)))) - _e530);
}
let _e533 = phi_5994_;
let _e535 = (*rd_1)[1u];
if (_e535 < 0f) {
let _e538 = (*ro)[1u];
phi_5995_ = _e538;
} else {
let _e541 = given.uOwn[6i];
let _e547 = (*ro)[1u];
phi_5995_ = ((3.5f * exp2((6f * max(_e541, 0f)))) - _e547);
}
let _e550 = phi_5995_;
let _e552 = (*rd_1)[2u];
if (_e552 < 0f) {
let _e555 = (*ro)[2u];
phi_5996_ = (3f + _e555);
} else {
let _e559 = given.uOwn[6i];
let _e565 = (*ro)[2u];
phi_5996_ = ((17f * exp2((6f * max(_e559, 0f)))) - _e565);
}
let _e568 = phi_5996_;
t3_ = (vec3<f32>(_e533, _e550, _e568) / max(abs(_e506), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e572 = t3_[0u];
let _e574 = t3_[1u];
let _e576 = t3_[2u];
let _e578 = min(_e572, min(_e574, _e576));
let _e579 = (*ro);
let _e580 = (*rd_1);
(*q_1) = (_e579 + (_e580 * _e578));
let _e583 = t3_[0u];
if (_e578 == _e583) {
let _e585 = (*rd_1)[0u];
phi_5998_ = select(1i, 0i, (_e585 < 0f));
} else {
let _e588 = t3_[1u];
if (_e578 == _e588) {
let _e590 = (*rd_1)[1u];
phi_5997_ = select(3i, 2i, (_e590 < 0f));
} else {
let _e593 = (*rd_1)[2u];
phi_5997_ = select(4i, 5i, (_e593 < 0f));
}
let _e597 = phi_5997_;
phi_5998_ = _e597;
}
let _e599 = phi_5998_;
(*id) = _e599;
let _e600 = rwPx;
let _e603 = (*soft);
let _e605 = (((_e600 * _e578) * 1.6f) + (_e603 * 0.1f));
let _e607 = (*q_1)[0u];
let _e610 = given.uOwn[6i];
let _e611 = max(_e610, 0f);
let _e613 = exp2((6f * _e611));
let _e614 = (-2.3f * _e613);
let _e617 = rwL[0u];
let _e619 = ((_e607 - _e614) / -(_e617));
let _e620 = rwWht;
let _e623 = rwBlk;
let _e625 = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.86f, 0.52f, 0.38f), vec3(_e620)), vec3<f32>(0.2f, 0.25f, 0.28f), vec3(_e623));
let _e626 = (*id);
let _e627 = (_e626 == 2i);
phi_711_ = _e627;
if !(_e627) {
let _e629 = (*id);
phi_711_ = (_e629 == 3i);
}
let _e632 = phi_711_;
if _e632 {
let _e633 = (*q_1)[0u];
let _e636 = (*q_1)[0u];
phi_5999_ = vec2<f32>((_e633 - _e614), ((1.75f * _e613) - _e636));
} else {
let _e640 = (*q_1)[1u];
let _e642 = (*q_1)[1u];
phi_5999_ = vec2<f32>(_e640, ((3.5f * _e613) - _e642));
}
let _e646 = phi_5999_;
k = max(_e646, vec2<f32>(0f, 0f));
let _e648 = (*id);
if (_e648 == 0i) {
let _e650 = (*q_1);
phi_6000_ = _e650;
} else {
let _e651 = (*q_1);
let _e652 = rwL;
phi_6000_ = (_e651 + (_e652 * _e619));
}
let _e656 = phi_6000_;
u = _e656;
let _e657 = (*id);
if (_e657 == 0i) {
phi_6001_ = (_e605 + 0.008f);
} else {
let _e662 = (*soft);
phi_6001_ = ((0.1f + (0.05f * _e619)) + (_e662 * 0.1f));
}
let _e666 = phi_6001_;
let _e668 = u[2u];
let _e671 = (fract((_e668 * 0.3846154f)) * 2.6f);
let _e674 = (1f / (1f + (_e666 * 7f)));
let _e676 = u[1u];
let _e678 = rwWin[2u];
param_12 = _e671;
let _e687 = rwWin[0u];
param_13 = _e687;
let _e689 = rwWin[1u];
param_14 = _e689;
param_15 = _e666;
let _e690 = rwIn_f((&param_12), (&param_13), (&param_14), (&param_15));
let _e691 = u[1u];
param_16 = _e691;
let _e692 = rwWin[2u];
param_17 = _e692;
let _e694 = rwWin[3u];
param_18 = _e694;
param_19 = _e666;
let _e695 = rwIn_f((&param_16), (&param_17), (&param_18), (&param_19));
param_20 = _e671;
param_21 = 1.225f;
param_22 = 1.275f;
param_23 = _e666;
let _e697 = rwIn_f((&param_20), (&param_21), (&param_22), (&param_23));
let _e707 = ((_e690 * _e695) * ((1f - (_e674 * _e697)) * (1f - (_e674 * clamp((((0.018f - (abs((fract((((_e676 - _e678) * 1.3642565f) + 0.5f)) - 0.5f)) * 0.733f)) / _e666) + 0.5f), 0f, 1f)))));
let _e709 = max(-(_e610), 0f);
let _e710 = (1f - _e709);
phi_6014_ = _e625;
phi_6008_ = _e707;
if (_e709 > 0f) {
let _e712 = u[2u];
let _e717 = (*soft);
let _e719 = ((_e666 * 0.22f) + (_e717 * 0.4f));
let _e720 = u[1u];
param_24 = (fract((_e712 * 2.3809524f)) * 0.42f);
param_25 = 0.15f;
param_26 = 0.25f;
param_27 = _e719;
let _e727 = rwIn_f((&param_24), (&param_25), (&param_26), (&param_27));
let _e728 = u[1u];
param_28 = _e728;
param_29 = 0.06f;
param_30 = 3.4f;
param_31 = _e719;
let _e729 = rwIn_f((&param_28), (&param_29), (&param_30), (&param_31));
let _e736 = u[2u];
param_32 = floor((_e736 * 2.3809524f));
let _e739 = hash11_f((&param_32));
let _e745 = (*id);
if (_e745 == 1i) {
let _e748 = (*q_1)[2u];
phi_6006_ = _e748;
} else {
let _e749 = u[2u];
phi_6006_ = _e749;
}
let _e751 = phi_6006_;
param_33 = (floor((_e751 * 2.3809524f)) + 3f);
let _e755 = hash11_f((&param_33));
phi_6014_ = mix(_e625, ((_e625 * vec3<f32>(0.62f, 0.44f, 0.3f)) * (0.8f + (0.3f * _e755))), vec3(_e709));
phi_6008_ = mix(_e707, (((_e727 * _e729) * clamp(((((abs((fract(((_e720 * 0.9090909f) + 0.2f)) - 0.5f)) * 1.1f) - 0.05f) / _e719) + 0.5f), 0f, 1f)) * (0.6f + (0.4f * _e739))), _e709);
}
let _e762 = phi_6014_;
let _e764 = phi_6008_;
let _e765 = (*id);
let _e766 = (_e765 == 1i);
phi_976_ = _e766;
if !(_e766) {
let _e768 = (*id);
phi_976_ = (_e768 == 2i);
}
let _e771 = phi_976_;
(*sun) = select(0f, _e764, _e771);
let _e773 = (_e611 > 0f);
if _e773 {
let _e774 = (*sun);
let _e775 = (*id);
(*sun) = mix(_e774, select(0f, 1f, (_e775 == 2i)), _e611);
}
let _e779 = (*id);
if (_e779 == 0i) {
let _e781 = rwWin[0u];
let _e783 = rwWin[1u];
let _e785 = (0.03f + _e605);
param_34 = _e671;
param_35 = (_e781 - 0.11f);
param_36 = (_e783 + 0.13f);
param_37 = _e785;
let _e786 = rwIn_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e787 = rwWin[2u];
let _e789 = rwWin[3u];
let _e792 = (*q_1)[1u];
param_38 = _e792;
param_39 = (_e787 - 0.08f);
param_40 = (_e789 + 0.08f);
param_41 = _e785;
let _e793 = rwIn_f((&param_38), (&param_39), (&param_40), (&param_41));
let _e794 = (_e786 * _e793);
let _e795 = (*q_1)[1u];
let _e802 = (*q_1)[1u];
let _e803 = rwWin[2u];
(*c_6) = mix((_e762 * ((0.36f + (0.04f * _e795)) + ((0.42f * _e794) * _e710))), vec3((1.75f + (0.35f * clamp(((_e802 - _e803) * 0.5f), 0f, 1f)))), vec3(_e764));
let _e814 = k;
k = (_e814 + vec2(((9f * _e794) * _e710)));
} else {
let _e817 = (*id);
if (_e817 == 1i) {
let _e820 = (*q_1)[1u];
(*c_6) = (_e762 * (0.8f - (0.06f * abs((_e820 - 1.75f)))));
} else {
let _e826 = (*id);
if (_e826 == 2i) {
(*c_6) = vec3<f32>(0.42f, 0.42f, 0.42f);
} else {
let _e828 = (*id);
if (_e828 == 3i) {
let _e832 = k[0u];
let _e837 = (*q_1)[2u];
(*c_6) = ((mix(_e762, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.62f + (0.03f * _e832))) * (0.7f + (0.3f * clamp(((((abs((fract(((_e837 * 0.3846154f) + 0.02f)) - 0.5f)) * 2.6f) - 0.1f) / _e605) + 0.5f), 0f, 1f))));
} else {
let _e851 = (*id);
if (_e851 == 5i) {
let _e853 = (*q_1)[0u];
param_42 = _e853;
param_43 = -0.2f;
param_44 = 0.75f;
param_45 = 0.04f;
let _e854 = rwIn_f((&param_42), (&param_43), (&param_44), (&param_45));
let _e856 = (*q_1)[1u];
param_46 = _e856;
param_47 = 1.4f;
param_48 = 2.6f;
param_49 = 0.04f;
let _e857 = rwIn_f((&param_46), (&param_47), (&param_48), (&param_49));
let _e859 = (*q_1)[0u];
phi_6010_ = ((_e854 * _e857) * clamp((abs((_e859 - 0.27f)) * 20f), 0f, 1f));
} else {
let _e865 = (*q_1)[0u];
param_50 = _e865;
param_51 = -0.75f;
param_52 = 0.75f;
param_53 = _e605;
let _e866 = rwIn_f((&param_50), (&param_51), (&param_52), (&param_53));
let _e868 = (*q_1)[1u];
param_54 = _e868;
param_55 = -1f;
param_56 = 2.9f;
param_57 = _e605;
let _e869 = rwIn_f((&param_54), (&param_55), (&param_56), (&param_57));
phi_6010_ = (_e866 * _e869);
}
let _e872 = phi_6010_;
let _e873 = (*q_1)[0u];
param_58 = _e873;
param_59 = -0.93f;
param_60 = 0.93f;
param_61 = _e605;
let _e874 = rwIn_f((&param_58), (&param_59), (&param_60), (&param_61));
let _e876 = (*q_1)[1u];
param_62 = _e876;
param_63 = -1f;
param_64 = 3.06f;
param_65 = _e605;
let _e877 = rwIn_f((&param_62), (&param_63), (&param_64), (&param_65));
let _e879 = (*id);
if (_e879 == 5i) {
phi_6015_ = (_e762 * 0.36f);
} else {
phi_6015_ = ((_e762 * 0.45f) * (1f - (0.3f * (_e874 * _e877))));
}
let _e887 = phi_6015_;
let _e888 = (*id);
if (_e888 == 5i) {
phi_6016_ = vec3<f32>(2f, 2f, 2f);
} else {
let _e890 = rwSky;
let _e893 = rwDark;
let _e899 = given.uMic;
phi_6016_ = (mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(1.1f, 0.88f, 0.55f) / max(_e890, vec3<f32>(0.05f, 0.05f, 0.05f))), vec3((0.25f + (0.65f * _e893)))) * (1.7f + (0.8f * _e899)));
}
let _e904 = phi_6016_;
(*c_6) = mix(_e887, _e904, vec3(_e872));
let _e907 = (*id);
if (_e907 == 5i) {
phi_6017_ = 9f;
} else {
phi_6017_ = (9f * _e872);
}
let _e911 = phi_6017_;
let _e912 = k;
k = (_e912 + vec2(_e911));
}
}
}
}
let _e915 = rwSky;
let _e917 = k[0u];
let _e918 = k[0u];
let _e926 = k[1u];
let _e927 = k[1u];
let _e934 = (*c_6);
(*c_6) = (_e934 * ((_e915 * (1f - (0.28f / (1f + ((_e917 * _e918) * 12f))))) * (1f - (0.28f / (1f + ((_e926 * _e927) * 12f))))));
if _e773 {
let _e936 = (*c_6);
let _e937 = (*id);
if (_e937 == 2i) {
let _e939 = rwSky;
phi_6019_ = (_e939 * vec3<f32>(0.36f, 0.39f, 0.43f));
} else {
let _e941 = (*rd_1);
param_66 = _e941;
param_67 = 0f;
let _e942 = rwAir_f((&param_66), (&param_67));
phi_6019_ = _e942;
}
let _e944 = phi_6019_;
(*c_6) = mix(_e936, _e944, vec3(_e611));
}
return;
}
fn rwGl_f(k_1: ptr<function, f32>) -> f32 {
let _e441 = (*k_1);
let _e442 = rwHit;
let _e443 = (_e441 - _e442);
let _e445 = given.uHits;
return (_e445 / (1f + (((_e443 * _e443) * _e443) * _e443)));
}
fn rwBall_f(k_2: ptr<function, f32>, wt: ptr<function, f32>) -> vec4<f32> {
var phi_6020_: f32;
let _e442 = (*k_2);
let _e444 = (*k_2);
let _e445 = (*k_2);
let _e452 = step(0.5f, abs((_e444 - (3f * floor(((_e445 * 0.33333334f) + 0.2f))))));
let _e453 = rwFew;
(*wt) = (1f - (_e453 * _e452));
let _e464 = rwBig;
let _e466 = (*wt);
let _e467 = rwFew;
let _e476 = ((_e442 * 0.066086955f) * (1.28f - (_e442 * 0.012173913f)));
let _e477 = (2.3f - _e476);
let _e479 = rwAng[0u];
let _e480 = (*k_2);
let _e482 = rwAng[1u];
let _e485 = sin((_e479 + (_e480 * _e482)));
let _e486 = rwStep;
phi_6020_ = _e485;
if (_e486 > 0f) {
let _e488 = rwAng[0u];
let _e489 = (*k_2);
let _e493 = rwStep;
phi_6020_ = mix(_e485, sin((_e488 - (0.13f * _e489))), _e493);
}
let _e496 = phi_6020_;
let _e499 = rwLoud;
let _e501 = (*k_2);
let _e506 = given.uBands[i32((_e501 * 0.64f))];
let _e511 = rwLine;
let _e514 = given.uPhrase;
let _e517 = rwAng[2u];
let _e518 = (*k_2);
let _e524 = ((((0.19f - (_e442 * 0.0039130435f)) + ((_e499 * _e477) * (0.7f + (0.5f * _e506)))) * _e511) * (_e496 + ((0.5f * _e514) * sin((_e517 - (0.785f * _e518))))));
let _e525 = rwRing;
let _e526 = (*k_2);
let _e538 = (*k_2);
return vec4<f32>((_e524 + (_e525 * select(0.4f, -0.4f, (fract((_e526 * 0.5f)) < 0.25f)))), ((_e476 + 0.81999993f) + (((_e524 * _e524) * 0.5f) / _e477)), (1.75f * exp((_e538 * 0.0953f))), (mix((0.185f - ((_e442 * 0.0050869565f) * (1.7f - (_e442 * 0.030434784f)))), (0.06f + ((_e442 * 0.015652174f) * (_e442 * 0.04347826f))), _e464) * (_e466 + ((0.7f * _e467) * (1f - _e452)))));
}
fn rwDay_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var vp: vec2<f32>;
var rd_2: vec3<f32>;
var h1_: vec4<f32>;
var h2_: vec4<f32>;
var d: vec3<f32>;
var C: vec4<f32>;
var param_68: f32;
var param_69: f32;
var o: vec3<f32>;
var g: vec2<f32>;
var q2_: vec3<f32>;
var param_70: f32;
var v: vec2<f32>;
var sp: vec2<f32>;
var al: vec2<f32>;
var h_1: vec4<f32>;
var gg: vec3<f32>;
var n_1: vec3<f32>;
var q_2: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: i32;
var param_76: vec3<f32>;
var param_77: f32;
var sh: vec2<f32>;
var w2_: vec2<f32>;
var C_1: vec4<f32>;
var param_78: f32;
var param_79: f32;
var m: vec3<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec3<f32>;
var param_84: f32;
var m_1: vec4<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var lo: vec3<f32>;
var f_1: vec2<f32>;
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
var param_112: vec3<f32>;
var phi_6027_: f32;
var phi_6026_: f32;
var phi_6022_: f32;
var phi_6025_: f32;
var phi_6021_: f32;
var phi_6028_: f32;
var phi_6029_: i32;
var phi_6042_: vec3<f32>;
var phi_6031_: f32;
var phi_6030_: i32;
var phi_6071_: vec3<f32>;
var phi_6060_: vec3<f32>;
var phi_1763_: bool;
var phi_1764_: bool;
var phi_1813_: bool;
var phi_6077_: vec3<f32>;
var phi_6066_: vec3<f32>;
var phi_6073_: vec3<f32>;
var phi_6062_: vec3<f32>;
var phi_6037_: f32;
var local: f32;
var phi_6052_: i32;
var phi_6099_: vec3<f32>;
var phi_6092_: vec3<f32>;
var phi_6085_: vec3<f32>;
var phi_6081_: vec3<f32>;
var phi_6054_: f32;
var phi_6053_: i32;
var phi_6055_: i32;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var phi_6083_: vec3<f32>;
var phi_6079_: vec3<f32>;
var phi_6101_: f32;
var phi_6102_: i32;
var phi_2379_: bool;
var phi_6103_: vec2<f32>;
var phi_6104_: vec2<f32>;
var phi_6115_: vec3<f32>;
var phi_6106_: vec3<f32>;
var phi_6114_: vec3<f32>;
var phi_6105_: vec3<f32>;
var phi_6116_: vec3<f32>;
var phi_6118_: vec3<f32>;
var phi_6121_: vec3<f32>;
var phi_6258_: vec3<f32>;
var phi_6243_: vec3<f32>;
var phi_6196_: f32;
var phi_6257_: vec3<f32>;
var phi_6242_: vec3<f32>;
var phi_6195_: f32;
var phi_6119_: vec3<f32>;
var phi_6087_: vec3<f32>;
var phi_6285_: vec3<f32>;
var phi_6283_: vec3<f32>;
var phi_6284_: vec3<f32>;
var phi_6270_: vec3<f32>;
var phi_6256_: vec3<f32>;
var phi_6241_: vec3<f32>;
var phi_6194_: f32;
var local_3: i32;
var phi_2989_: bool;
var phi_6138_: f32;
var phi_6139_: f32;
var phi_6142_: f32;
var phi_6151_: vec3<f32>;
var phi_6140_: i32;
var phi_6145_: vec3<f32>;
var phi_3129_: bool;
var phi_6153_: vec3<f32>;
var phi_6193_: vec3<f32>;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e512 = given.uOwn[4i];
let _e515 = given.uOwn[7i];
let _e516 = (_e515 < 0f);
let _e521 = given.uTime;
let _e535 = vec3<f32>(((0.85f + (select(-0.85f, 2.75f, _e516) * _e515)) + (0.05f * sin((_e521 * 0.036959916f)))), ((1.5f + (0.03f * sin((_e521 * 0.048332196f)))) + (select(0.95f, 1.1f, (_e512 > 0f)) * _e512)), 0f);
ro_1 = _e535;
let _e541 = vec2<f32>((0.2f + (select(-0.2f, 0.72f, _e516) * _e515)), (0.06f + (0.2f * _e512)));
vp = _e541;
let _e542 = (*p_3);
let _e543 = (_e542 - _e541);
let _e547 = normalize(vec3<f32>(_e543.x, _e543.y, 1.3f));
rd_2 = _e547;
let _e549 = (*p_3)[0u];
let _e551 = vp[0u];
let _e552 = (_e549 - _e551);
let _e553 = (_e552 * 0.7692308f);
let _e555 = (*p_3)[1u];
let _e557 = vp[1u];
let _e559 = ((_e555 - _e557) * 0.7692308f);
let _e561 = given.uPhrase;
let _e563 = (1f + (0.5f * _e561));
let _e564 = rwFew;
let _e567 = rwBig;
let _e569 = ((0.23f + (0.13f * _e564)) + (0.24f * _e567));
let _e570 = rwSy;
let _e572 = rwLoud;
let _e577 = rwRing;
let _e579 = ((((0.2f + (_e572 * 2.8f)) * _e563) + _e569) + (0.4f * _e577));
if (_e553 < 0f) {
let _e582 = ro_1[0u];
let _e584 = (_e552 * -0.7692308f);
let _e585 = ((_e582 - _e579) / _e584);
let _e590 = clamp((log((max(_e585, 1.75f) * 0.5714286f)) * 0.456f), 0f, 1f);
let _e591 = ro_1[0u];
let _e594 = rwLoud;
let _e602 = rwRing;
phi_6025_ = _e585;
phi_6021_ = ((((_e591 + (((0.2f - (0.09f * _e590)) + (_e594 * (2.8f - (1.8f * _e590)))) * _e563)) + _e569) + (0.4f * _e602)) / _e584);
} else {
phi_6026_ = 1.2f;
phi_6022_ = 17f;
if (_e553 > 0f) {
let _e608 = ro_1[0u];
phi_6027_ = 1.2f;
if _e516 {
let _e612 = ro_1[0u];
phi_6027_ = max(1.2f, ((-(_e579) - _e612) / _e553));
}
let _e617 = phi_6027_;
phi_6026_ = _e617;
phi_6022_ = ((_e579 - _e608) / _e553);
}
let _e619 = phi_6026_;
let _e621 = phi_6022_;
phi_6025_ = _e619;
phi_6021_ = _e621;
}
let _e623 = phi_6025_;
let _e625 = phi_6021_;
phi_6028_ = _e625;
if (_e559 > 0f) {
let _e628 = ro_1[1u];
phi_6028_ = min(_e625, (((3.12f - _e628) / _e559) + 0.1f));
}
let _e634 = phi_6028_;
if (_e634 < 1.6f) {
phi_6029_ = -1i;
} else {
phi_6029_ = i32(min(((log((_e634 * 0.5714286f)) * 10.492f) + 0.5f), 23f));
}
let _e650 = phi_6029_;
let _e651 = rwSky;
let _e653 = rwSun;
let _e655 = rwBlk;
let _e657 = rwSky;
h1_ = vec4<f32>(0f, 0f, 0f, 0f);
h2_ = vec4<f32>(0f, 0f, 0f, 0f);
d = _e547;
let _e660 = rwSy;
let _e662 = d[1u];
d[1u] = (_e662 / _e660);
let _e664 = d;
let _e665 = dot(_e664, _e664);
phi_6042_ = vec3<f32>(0f, 0f, 0f);
phi_6031_ = 1f;
phi_6030_ = i32(max(((log((max(_e623, 1.6f) * 0.5714286f)) * 10.492f) - 0.5f), 0f));
phi_6071_ = vec3<f32>(0f, 0f, 0f);
phi_6060_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e667 = phi_6042_;
let _e669 = phi_6031_;
let _e671 = phi_6030_;
let _e673 = phi_6071_;
let _e675 = phi_6060_;
local = _e669;
local_11 = _e667;
local_1 = _e675;
local_2 = _e673;
local_4 = _e669;
if (_e671 <= _e650) {
let _e677 = f32(_e671);
param_68 = _e677;
let _e678 = rwBall_f((&param_68), (&param_69));
let _e679 = param_69;
C = _e678;
let _e681 = (_e678.xyz - _e535);
o = _e681;
let _e683 = o[2u];
let _e684 = (1.3f / _e683);
let _e686 = C[3u];
let _e689 = ((_e681.xy * _e684) + _e541);
let _e690 = (*p_3);
let _e691 = (_e690 - _e689);
g = _e691;
let _e692 = (_e669 < 0.01f);
phi_1764_ = _e692;
if !(_e692) {
let _e694 = (_e559 < 0f);
phi_1763_ = _e694;
if _e694 {
let _e696 = g[1u];
phi_1763_ = (_e696 < ((((-(_e569) * _e684) * max(_e570, 1f)) * 1.3f) - 0.03f));
}
let _e704 = phi_1763_;
phi_1764_ = _e704;
}
let _e706 = phi_1764_;
if _e706 {
break;
}
q2_ = _e681;
let _e707 = rwSy;
let _e709 = q2_[1u];
q2_[1u] = (_e709 / _e707);
let _e711 = q2_;
let _e712 = d;
let _e714 = (dot(_e711, _e712) / _e665);
let _e717 = length((_e711 - (_e712 * _e714)));
let _e718 = rwPx;
let _e719 = o[2u];
let _e721 = ((_e718 * _e719) * 1.1f);
let _e726 = ((1f - smoothstep((_e686 - _e721), (_e686 + _e721), _e717)) * _e679);
let _e727 = (_e726 > 0f);
phi_1813_ = _e727;
if _e727 {
let _e729 = h2_[3u];
phi_1813_ = (_e729 == 0f);
}
let _e732 = phi_1813_;
phi_6073_ = _e673;
phi_6062_ = _e675;
phi_6037_ = _e669;
if _e732 {
let _e733 = q2_;
let _e738 = vec4<f32>(_e733.x, _e733.y, _e733.z, (_e669 * _e726));
let _e746 = vec3<f32>(_e686, _e677, (_e714 - sqrt((max(((_e686 * _e686) - (_e717 * _e717)), 0f) / _e665))));
let _e748 = h1_[3u];
if (_e748 == 0f) {
h1_ = _e738;
phi_6077_ = _e746;
phi_6066_ = _e675;
} else {
h2_ = _e738;
phi_6077_ = _e673;
phi_6066_ = _e746;
}
let _e751 = phi_6077_;
let _e753 = phi_6066_;
phi_6073_ = _e751;
phi_6062_ = _e753;
phi_6037_ = (_e669 * (1f - _e726));
}
let _e757 = phi_6073_;
let _e759 = phi_6062_;
let _e761 = phi_6037_;
let _e762 = (0.00312f / _e683);
param_70 = _e677;
let _e763 = rwGl_f((&param_70));
let _e765 = ro_1[0u];
let _e768 = ro_1[1u];
v = (((vec2<f32>(-(_e765), (3.12f - _e768)) * _e684) + _e541) - _e689);
let _e774 = ro_1[0u];
let _e777 = ro_1[1u];
sp = (vec2<f32>((0.035f + (0.045f * _e774)), (-0.045f * (3.12f - _e777))) * _e684);
let _e782 = rwRing;
local_8 = _e757;
local_9 = _e759;
if (_e782 > 0f) {
let _e784 = rwRing;
let _e792 = v[0u];
v[0u] = (_e792 + ((_e784 * select(0.4f, -0.4f, (fract((_e677 * 0.5f)) < 0.25f))) * _e684));
}
let _e794 = v;
let _e797 = sp[0u];
let _e798 = sp[0u];
let _e801 = (_e794.xx + vec2<f32>(_e797, -(_e798)));
let _e804 = sp[1u];
let _e805 = sp[1u];
let _e809 = max((_e794.yy + vec2<f32>(_e804, -(_e805))), vec2<f32>(0.001f, 0.001f));
let _e811 = g[1u];
let _e813 = (vec2(_e811) / _e809);
let _e817 = rwTrem;
let _e835 = rwPx;
let _e838 = rwPx;
let _e843 = rwPx;
al = ((clamp(((vec2((max(_e762, (_e835 * 0.6f)) + (_e838 * 0.5f))) - ((abs(((_e691.xx - (_e801 * _e813)) - (((_e813 * (_e817 * _e684)) * (vec2<f32>(1f, 1f) - _e813)) * select(-1f, 1f, (fract((_e677 * 0.5f)) < 0.25f))))) * _e809) / sqrt(((_e801 * _e801) + (_e809 * _e809))))) / vec2(_e843)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f)) * step(vec2<f32>(0f, 0f), _e813)) * step(_e813, vec2<f32>(1f, 1f)));
let _e852 = al[0u];
let _e854 = al[1u];
let _e856 = rwPx;
let _e862 = (((max(_e852, _e854) * min(1f, (_e762 / (_e856 * 0.6f)))) * 0.85f) * _e679);
local_6 = (_e667 + (((mix((vec3<f32>(0.3f, 0.26f, 0.22f) * _e651), _e653, vec3<f32>(0.1f, 0.1f, 0.1f)) + (_e657 * (_e655 * 0.2f))) + vec3((_e763 * 0.5f))) * (_e761 * _e862)));
local_7 = (_e761 * (1f - _e862));
continue;
} else {
break;
}
continuing {
let _e1630 = local_6;
phi_6042_ = _e1630;
let _e1633 = local_7;
phi_6031_ = _e1633;
phi_6030_ = (_e671 + 1i);
let _e1637 = local_8;
phi_6071_ = _e1637;
let _e1640 = local_9;
phi_6060_ = _e1640;
}
}
let _e873 = local;
let _e877 = h2_[3u];
if (_e877 > 0f) {
phi_6052_ = 4i;
} else {
let _e880 = h1_[3u];
phi_6052_ = select(2i, 3i, (_e880 > 0f));
}
let _e884 = phi_6052_;
phi_6099_ = vec3<f32>(0f, 0f, 0f);
let _e1656 = local_11;
phi_6092_ = _e1656;
phi_6085_ = _e547;
phi_6081_ = _e535;
phi_6054_ = 0f;
phi_6053_ = select(0i, 2i, (_e873 < 0.01f));
loop {
let _e886 = phi_6099_;
let _e888 = phi_6092_;
let _e890 = phi_6085_;
let _e892 = phi_6081_;
let _e894 = phi_6054_;
let _e896 = phi_6053_;
local_16 = _e886;
local_18 = _e886;
local_5 = _e888;
if (_e896 < _e884) {
phi_6055_ = _e896;
if ((_e896 == 1i) && (_e894 == 0f)) {
let _e902 = h1_[3u];
if (_e902 == 0f) {
break;
}
phi_6055_ = 2i;
}
let _e905 = phi_6055_;
let _e906 = (_e905 == 3i);
let _e907 = h2_;
let _e908 = h1_;
let _e910 = select(_e908, _e907, vec4(_e906));
h_1 = _e910;
let _e913 = local_1;
let _e915 = local_2;
gg = select(_e915, _e913, vec3(_e906));
n_1 = vec3<f32>(0f, 1f, 0f);
let _e917 = (_e905 > 1i);
phi_6083_ = _e890;
phi_6079_ = _e892;
local_3 = _e905;
if _e917 {
let _e918 = d;
let _e920 = gg[2u];
n_1 = ((_e918 * _e920) - _e910.xyz);
let _e924 = rwSy;
let _e926 = n_1[1u];
n_1[1u] = (_e926 / _e924);
let _e928 = n_1;
let _e931 = normalize((_e928 - (_e547 * 0.00001f)));
n_1 = _e931;
let _e932 = gg[2u];
phi_6083_ = reflect(_e547, _e931);
phi_6079_ = (_e535 + (_e547 * _e932));
}
let _e937 = phi_6083_;
let _e939 = phi_6079_;
let _e941 = (_e905 == 1i);
param_71 = _e939;
param_72 = _e937;
param_73 = (select(0f, 1f, _e917) + (2f * select(0f, 1f, _e941)));
rwRoom_f((&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
let _e945 = param_74;
q_2 = _e945;
let _e946 = param_75;
let _e947 = param_76;
let _e948 = param_77;
let _e949 = (_e946 == 2i);
if (_e905 == 0i) {
sh = vec2<f32>(1f, 1f);
phi_6257_ = _e937;
phi_6242_ = _e939;
phi_6195_ = _e894;
phi_6119_ = _e947;
if ((_e946 == 1i) || _e949) {
let _e954 = select(vec3<f32>(-0.97f, 0.22f, -0.1f), vec3<f32>(-0.12f, 0.99f, 0f), vec3(_e949));
let _e956 = q_2[2u];
let _e958 = rwL[2u];
let _e960 = q_2[0u];
let _e962 = rwL[0u];
let _e966 = (_e956 + (_e958 * (_e960 / -(_e962))));
if _e949 {
let _e967 = q_2[2u];
phi_6101_ = _e967;
} else {
let _e968 = q_2[2u];
let _e969 = q_2[0u];
phi_6101_ = (_e968 - (0.1f * _e969));
}
let _e973 = phi_6101_;
w2_ = (log((max(vec2<f32>((min(_e966, _e973) - 0.3f), (max(_e966, _e973) + 0.3f)), vec2<f32>(1.6f, 1.6f)) * vec2<f32>(0.5714286f, 0.5714286f))) * 10.492f);
let _e984 = w2_[0u];
phi_6102_ = max(i32((_e984 - 0.5f)), 0i);
loop {
let _e989 = phi_6102_;
let _e991 = w2_[1u];
if (_e989 <= min(i32((_e991 + 1f)), 23i)) {
param_78 = f32(_e989);
let _e997 = rwBall_f((&param_78), (&param_79));
let _e998 = param_79;
C_1 = _e997;
let _e1000 = (_e997.xyz - _e945);
let _e1001 = rwL;
let _e1003 = max(dot(_e1000, _e1001), 0f);
let _e1005 = given.uTone;
let _e1009 = (0.014f + ((0.028f - (0.018f * _e1005)) * _e1003));
let _e1010 = rwL;
m = (_e1000 - (_e1010 * _e1003));
let _e1013 = rwSy;
let _e1015 = m[1u];
m[1u] = (_e1015 / _e1013);
let _e1018 = C_1[3u];
let _e1020 = C_1[3u];
let _e1022 = m;
let _e1030 = sh[0u];
sh[0u] = (_e1030 * (1f - (((1f - smoothstep((_e1018 - _e1009), (_e1020 + _e1009), length(_e1022))) * 0.94f) * _e998)));
let _e1032 = dot(_e1000, _e954);
let _e1034 = (_e1000 - (_e954 * _e1032));
m = _e1034;
let _e1035 = C_1[3u];
let _e1036 = C_1[3u];
let _e1038 = ((_e1035 * _e1036) + 0.00001f);
let _e1049 = (1f + (dot(_e1034, _e1034) / ((_e1038 * 1.2f) + ((0.04f * _e1032) * _e1032))));
let _e1055 = sh[1u];
sh[1u] = (_e1055 * (1f - ((0.8f * _e1038) / (((_e1038 + ((0.03f * _e1032) * _e1032)) * _e1049) * _e1049))));
continue;
} else {
break;
}
continuing {
phi_6102_ = (_e989 + 1i);
}
}
let _e1058 = q_2[0u];
let _e1059 = (_e1058 * 4.166667f);
let _e1060 = floor(_e1059);
let _e1061 = rwPx;
let _e1062 = q_2[2u];
let _e1065 = q_2[2u];
let _e1067 = q_2[2u];
let _e1069 = (1f + ((0.02f * _e1065) * _e1067));
phi_2379_ = _e949;
if _e949 {
let _e1073 = given.uOwn[6i];
phi_2379_ = (max(_e1073, 0f) > 0.5f);
}
let _e1077 = phi_2379_;
if _e1077 {
phi_6104_ = (_e945.xz * vec2<f32>(0.7f, 1.6f));
} else {
if _e949 {
let _e1080 = q_2[0u];
let _e1082 = q_2[2u];
phi_6103_ = vec2<f32>((_e1080 * 40f), ((_e1082 * 1.3f) + (_e1060 * 7f)));
} else {
phi_6103_ = (_e945.zy * vec2<f32>(2.3f, 2.8f));
}
let _e1090 = phi_6103_;
phi_6104_ = _e1090;
}
let _e1092 = phi_6104_;
param_80 = _e1092;
let _e1093 = noise_f((&param_80));
let _e1098 = q_2[1u];
let _e1100 = rwPx;
let _e1110 = rwWht;
let _e1113 = rwBlk;
phi_6114_ = mix(mix(vec3<f32>(1.7f, 1.7f, 1.7f), vec3<f32>(1.5f, 0.95f, 0.7f), vec3(_e1110)), vec3<f32>(0.5f, 0.55f, 0.56f), vec3(_e1113));
phi_6105_ = ((vec3<f32>(0.97f, 0.95f, 0.91f) * (0.93f + (0.07f * _e1093))) * (1f - (0.3f * (1f - clamp((((_e1098 - 0.175f) / (0.012f + (_e1100 * 6f))) + 0.5f), 0f, 1f)))));
if _e949 {
let _e1116 = rwBlk;
param_81 = (_e1060 + 3f);
let _e1121 = hash11_f((&param_81));
let _e1136 = ((mix(vec3<f32>(0.86f, 0.75f, 0.61f), vec3<f32>(0.3f, 0.24f, 0.2f), vec3((_e1116 * 0.8f))) * ((0.88f + (0.12f * _e1121)) + ((0.08f / _e1069) * _e1093))) * (1f - ((0.5f * smoothstep((0.48f - ((_e1061 * _e1062) * 7f)), 0.5f, abs((fract(_e1059) - 0.5f)))) * (1f / _e1069))));
let _e1139 = given.uOwn[6i];
let _e1140 = max(_e1139, 0f);
phi_6115_ = vec3<f32>(1.6f, 1.6f, 1.6f);
phi_6106_ = _e1136;
if (_e1140 > 0f) {
let _e1142 = rwWht;
let _e1145 = rwBlk;
let _e1149 = q_2[2u];
param_82 = (_e945.xz * 0.6f);
let _e1153 = noise_f((&param_82));
let _e1156 = q_2[0u];
let _e1163 = q_2[2u];
let _e1164 = q_2[2u];
let _e1171 = vec3(_e1140);
phi_6115_ = mix(vec3<f32>(1.6f, 1.6f, 1.6f), vec3<f32>(0.85f, 0.85f, 0.85f), _e1171);
phi_6106_ = mix(_e1136, (mix(mix(vec3<f32>(0.93f, 0.9f, 0.86f), vec3<f32>(0.72f, 0.4f, 0.26f), vec3(_e1142)), vec3<f32>(0.5f, 0.52f, 0.55f), vec3((_e1145 * 0.6f))) * ((0.9f + (0.12f * _e1093)) + ((0.04f * sin((((_e1149 * 9f) + (3f * _e1153)) + (_e1156 * 1.2f)))) / (1f + ((_e1163 * _e1164) * 0.02f))))), _e1171);
}
let _e1175 = phi_6115_;
let _e1177 = phi_6106_;
phi_6114_ = _e1175;
phi_6105_ = _e1177;
}
let _e1179 = phi_6114_;
let _e1181 = phi_6105_;
let _e1183 = sh[1u];
let _e1185 = rwSun;
let _e1188 = sh[0u];
if _e949 {
let _e1195 = given.uKind[0i];
let _e1197 = given.uDrone;
phi_6116_ = (_e1195 * _e1197);
} else {
let _e1201 = given.uKind[1i];
let _e1203 = given.uPad;
phi_6116_ = (_e1201 * _e1203);
}
let _e1206 = phi_6116_;
let _e1214 = given.uCue;
let _e1218 = q_2[2u];
let _e1219 = ((2f + ((1f - _e1214) * 9f)) - _e1218);
let _e1220 = rwSun;
let _e1223 = sh[0u];
let _e1231 = (((_e1181 * ((_e947 * _e1183) + (((_e1185 * _e948) * _e1188) * _e1179))) + (((_e1181 * _e1206) * 0.09f) * (1f - (0.6f * _e948)))) + ((((_e1220 * _e1214) * 0.5f) * _e1223) / vec3((1f + (((_e1219 * _e1219) * _e1219) * _e1219)))));
let _e1234 = given.uOwn[6i];
let _e1235 = max(_e1234, 0f);
phi_6121_ = _e1231;
if (_e1235 > 0f) {
if _e949 {
let _e1237 = rwSky;
let _e1239 = rwSun;
phi_6118_ = mix(_e1231, ((_e1237 * 0.8f) + (_e1239 * 0.2f)), vec3((_e1235 * (1f - exp((-0.018f * length((_e945.xz - _e535.xz))))))));
} else {
param_83 = _e547;
param_84 = 0f;
let _e1252 = rwAir_f((&param_83), (&param_84));
phi_6118_ = mix(_e1231, _e1252, vec3(_e1235));
}
let _e1256 = phi_6118_;
phi_6121_ = _e1256;
}
let _e1258 = phi_6121_;
phi_6258_ = _e937;
phi_6243_ = _e939;
phi_6196_ = _e894;
if _e949 {
let _e1260 = rd_2[1u];
let _e1263 = (1f - clamp(-(_e1260), 0f, 1f));
let _e1264 = (_e1263 * _e1263);
let _e1268 = sh[1u];
let _e1273 = rd_2[0u];
let _e1274 = rd_2[1u];
let _e1277 = rd_2[2u];
phi_6258_ = vec3<f32>(_e1273, -(_e1274), _e1277);
phi_6243_ = _e945;
phi_6196_ = (((0.05f + ((0.5f * _e1264) * _e1264)) * _e1268) * (1f - _e1235));
}
let _e1280 = phi_6258_;
let _e1282 = phi_6243_;
let _e1284 = phi_6196_;
phi_6257_ = _e1280;
phi_6242_ = _e1282;
phi_6195_ = _e1284;
phi_6119_ = _e1258;
}
let _e1286 = phi_6257_;
let _e1288 = phi_6242_;
let _e1290 = phi_6195_;
let _e1292 = phi_6119_;
let _e1293 = rwSky;
let _e1295 = rwBlk;
let _e1300 = given.uSpace;
let _e1305 = given.uOwn[6i];
let _e1311 = q_2[2u];
let _e1313 = q_2[2u];
phi_6284_ = mix(_e1292, ((_e1293 * 0.85f) * (1f - (0.6f * _e1295))), vec3(((((0.06f + (0.24f * _e1300)) * (1f - (0.8f * max(_e1305, 0f)))) * _e1311) / (_e1313 + 12f))));
phi_6270_ = _e888;
phi_6256_ = _e1286;
phi_6241_ = _e1288;
phi_6194_ = _e1290;
} else {
if _e941 {
phi_6285_ = (_e886 + (_e947 * _e894));
phi_6283_ = _e888;
} else {
let _e1320 = rwSun;
let _e1324 = rwBlk;
let _e1328 = (_e947 + (((_e1320 * _e948) * select(0.9f, 0.5f, _e949)) * (1f - (0.7f * _e1324))));
phi_6087_ = _e1328;
if _e949 {
phi_6087_ = (_e1328 * vec3<f32>(0.8f, 0.68f, 0.55f));
}
let _e1331 = phi_6087_;
let _e1333 = gg[1u];
param_85 = vec2<f32>((_e1333 * 0.04347826f), 0.25f);
let _e1336 = piece_f((&param_85));
let _e1337 = gg[1u];
param_86 = vec2<f32>((_e1337 * 0.04347826f), 0.62f);
let _e1340 = piece_f((&param_86));
let _e1341 = (_e1336 + _e1340);
m_1 = _e1341;
let _e1344 = given.uEnergy;
let _e1347 = (_e1341.xyz * (0.4f + (0.6f * _e1344)));
let _e1348 = n_1;
let _e1352 = (1f - clamp(dot(_e1348, -(_e547)), 0f, 1f));
let _e1354 = clamp(dot(_e1348, vec3<f32>(-0.447f, 0.497f, -0.745f)), 0f, 1f);
let _e1355 = (_e1352 * _e1352);
let _e1356 = (_e1355 * _e1355);
let _e1357 = (_e1354 * _e1354);
let _e1358 = (_e1357 * _e1357);
let _e1364 = rwBlk;
let _e1366 = mix(mix(vec3<f32>(0.9f, 0.56f, 0.2f), vec3<f32>(0.95f, 0.74f, 0.45f), vec3(_e1356)), (vec3<f32>(0.12f, 0.13f, 0.16f) + vec3((0.75f * _e1356))), vec3(_e1364));
let _e1373 = m_1[3u];
let _e1381 = rwSky;
let _e1383 = n_1[0u];
let _e1390 = n_1[1u];
let _e1394 = rwSun;
let _e1395 = rwL;
let _e1406 = rwWht;
let _e1409 = rwSun;
let _e1410 = rwL;
let _e1413 = rwWht;
let _e1417 = rwWht;
let _e1421 = given.uKeys;
let _e1426 = n_1[1u];
let _e1432 = h_1[3u];
let _e1433 = gg[1u];
param_87 = _e1433;
let _e1434 = rwGl_f((&param_87));
let _e1437 = given.uKind[4i];
phi_6285_ = _e886;
phi_6283_ = (_e888 + ((((mix(((_e1331 * mix(_e1366, ((_e1366 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1347 * 1.3f))) + (_e1347 * 0.15f)), vec3(clamp((_e1373 * 0.8f), 0f, 1f)))) + (_e1347 * 0.1f)), (vec3<f32>(0.86f, 0.83f, 0.78f) * (((_e1381 * ((0.32f + (0.35f * clamp((0.5f - (0.5f * _e1383)), 0f, 1f))) + (0.14f * _e1390))) + ((_e1394 * clamp(((dot(_e1348, _e1395) * 0.8f) + 0.2f), 0f, 1f)) * 0.6f)) + (_e1347 * 0.35f))), vec3(_e1406)) + (((_e1409 * pow(clamp(dot(_e937, _e1410), 0f, 1f), mix(90f, 12f, _e1413))) * mix(1.5f, 0.12f, _e1417)) * (1f + (5f * _e1421)))) * (0.5f + (0.5f * smoothstep(-0.7f, 0.5f, _e1426)))) + ((((_e1437 * 1.3f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1434) * (0.1f + ((2.6f * _e1358) * _e1358)))) * _e1432));
}
let _e1449 = phi_6285_;
let _e1451 = phi_6283_;
phi_6284_ = _e1449;
phi_6270_ = _e1451;
phi_6256_ = _e937;
phi_6241_ = _e939;
phi_6194_ = _e894;
}
let _e1453 = phi_6284_;
let _e1455 = phi_6270_;
let _e1457 = phi_6256_;
let _e1459 = phi_6241_;
let _e1461 = phi_6194_;
local_10 = _e1453;
local_12 = _e1455;
local_13 = _e1457;
local_14 = _e1459;
local_15 = _e1461;
continue;
} else {
break;
}
continuing {
let _e1463 = local_3;
let _e1653 = local_10;
phi_6099_ = _e1653;
let _e1658 = local_12;
phi_6092_ = _e1658;
let _e1661 = local_13;
phi_6085_ = _e1661;
let _e1664 = local_14;
phi_6081_ = _e1664;
let _e1667 = local_15;
phi_6054_ = _e1667;
phi_6053_ = (_e1463 + 1i);
}
}
lo = (vec3<f32>(-0.09f, 3.12f, 0f) - _e535);
let _e1467 = lo[1u];
let _e1469 = rd_2[1u];
let _e1471 = (_e1467 / max(_e1469, 0.0001f));
let _e1473 = lo[0u];
let _e1476 = rd_2[0u];
let _e1478 = ((_e1473 + 0.18f) / min(_e1476, -0.0001f));
let _e1479 = rwBlk;
let _e1482 = rwSky;
let _e1486 = given.uLow;
let _e1489 = ((mix(vec3<f32>(0.36f, 0.24f, 0.15f), vec3<f32>(0.1f, 0.1f, 0.1f), vec3(_e1479)) * mix(_e1482, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.2f, 0.2f))) * (0.5f + (0.3f * _e1486)));
phi_6142_ = _e1478;
if (_e515 != 0f) {
let _e1492 = ro_1[0u];
let _e1493 = rd_2[0u];
let _e1497 = (_e1492 > (-0.09f - (0.18f * step(0f, _e1493))));
phi_2989_ = _e1497;
if _e1497 {
let _e1498 = ro_1[0u];
phi_2989_ = (_e1498 < 0.09f);
}
let _e1501 = phi_2989_;
if _e1501 {
phi_6139_ = -1f;
} else {
let _e1502 = ro_1[0u];
if (_e1502 < -0.09f) {
let _e1504 = lo[0u];
let _e1505 = rd_2[0u];
phi_6138_ = (_e1504 / max(_e1505, 0.0001f));
} else {
phi_6138_ = _e1478;
}
let _e1509 = phi_6138_;
phi_6139_ = _e1509;
}
let _e1511 = phi_6139_;
phi_6142_ = _e1511;
}
let _e1513 = phi_6142_;
let _e1516 = given.uOwn[6i];
let _e1517 = max(_e1516, 0f);
let _e1714 = local_18;
phi_6145_ = _e1714;
if (_e1517 > 0f) {
let _e1708 = local_16;
phi_6151_ = _e1708;
phi_6140_ = 0i;
loop {
let _e1520 = phi_6151_;
let _e1522 = phi_6140_;
local_19 = _e1520;
if (_e1522 < 5i) {
let _e1524 = f32(_e1522);
let _e1529 = (3.2f + ((3.1f * _e1524) * (1f + (0.12f * _e1524))));
let _e1530 = rwPx;
let _e1532 = ((_e1530 * _e1529) * 1.2f);
f_1 = (_e535.xy + (vec2<f32>(_e553, _e559) * _e1529));
let _e1538 = f_1[0u];
let _e1542 = f_1[1u];
param_88 = abs(((abs(_e1538) - 1.15f) + (0.12f * (_e1542 - 3.12f))));
param_89 = -1f;
param_90 = 0.05f;
param_91 = _e1532;
let _e1547 = rwIn_f((&param_88), (&param_89), (&param_90), (&param_91));
let _e1548 = f_1[1u];
param_92 = _e1548;
param_93 = 0f;
param_94 = 3.12f;
param_95 = _e1532;
let _e1549 = rwIn_f((&param_92), (&param_93), (&param_94), (&param_95));
let _e1551 = f_1[1u];
param_96 = _e1551;
param_97 = 3.02f;
param_98 = 3.12f;
param_99 = _e1532;
let _e1552 = rwIn_f((&param_96), (&param_97), (&param_98), (&param_99));
let _e1553 = f_1[0u];
param_100 = abs(_e1553);
param_101 = -1f;
param_102 = 1.3f;
param_103 = _e1532;
let _e1555 = rwIn_f((&param_100), (&param_101), (&param_102), (&param_103));
local_17 = mix(_e1520, (_e1489 * 0.9f), vec3(((max((_e1547 * _e1549), (_e1552 * _e1555)) * _e1517) * (1f - smoothstep(0f, 1f, (_e1524 * 0.12f))))));
continue;
} else {
break;
}
continuing {
let _e1710 = local_17;
phi_6151_ = _e1710;
phi_6140_ = (_e1522 + 1i);
}
}
let _e1716 = local_19;
phi_6145_ = _e1716;
}
let _e1568 = phi_6145_;
let _e1569 = (_e1513 > 0f);
phi_3129_ = _e1569;
if _e1569 {
let _e1571 = rd_2[2u];
phi_3129_ = ((_e1571 * _e1513) < (17f * exp2((6f * _e1517))));
}
let _e1578 = phi_3129_;
phi_6153_ = _e1568;
if _e1578 {
let _e1580 = rd_2[1u];
let _e1582 = lo[1u];
let _e1584 = rwPx;
param_104 = (_e1580 * _e1513);
let _e1587 = lo[1u];
param_105 = _e1587;
param_106 = (_e1582 + 0.2f);
param_107 = ((_e1584 * _e1513) * 1.6f);
let _e1588 = rwIn_f((&param_104), (&param_105), (&param_106), (&param_107));
phi_6153_ = mix(_e1568, (_e1489 * 1.1f), vec3(_e1588));
}
let _e1592 = phi_6153_;
let _e1594 = rd_2[2u];
phi_6193_ = _e1592;
if ((_e1594 * _e1471) < (17f * exp2((6f * _e1517)))) {
let _e1601 = rd_2[0u];
let _e1603 = lo[0u];
let _e1605 = rwPx;
param_108 = (_e1601 * _e1471);
let _e1608 = lo[0u];
param_109 = _e1608;
param_110 = (_e1603 + 0.18f);
param_111 = ((_e1605 * _e1471) * 1.6f);
let _e1609 = rwIn_f((&param_108), (&param_109), (&param_110), (&param_111));
phi_6193_ = mix(_e1592, (_e1489 * 0.8f), vec3(_e1609));
}
let _e1613 = phi_6193_;
let _e1615 = local_4;
let _e1618 = local_5;
param_112 = (_e1618 + (_e1613 * _e1615));
let _e1620 = screenOf_f((&param_112));
return _e1620;
}
fn rwBulb_f(g_1: ptr<function, vec2<f32>>, I: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e442 = (*g_1);
let _e443 = (*g_1);
let _e444 = dot(_e442, _e443);
let _e446 = (*I)[0u];
let _e448 = (*I)[1u];
let _e450 = (*I)[2u];
let _e453 = (max(_e446, max(_e448, _e450)) + 0.02f);
let _e455 = max((1f - _e444), 0f);
let _e456 = (*I);
let _e459 = mix((_e456 / vec3(_e453)), vec3<f32>(1f, 0.95f, 0.85f), vec3<f32>(0.45f, 0.45f, 0.45f));
let _e460 = (*I);
let _e467 = (_e444 * _e444);
let _e475 = (*I);
let _e479 = (*g_1)[1u];
let _e483 = (*I);
let _e491 = (*g_1)[0u];
let _e492 = (*g_1)[0u];
let _e495 = (*g_1)[1u];
let _e496 = (*g_1)[1u];
let _e504 = (*g_1);
let _e505 = (_e504 - vec2<f32>(-0.38f, 0.42f));
let _e506 = rwWht;
let _e509 = rwBlk;
let _e513 = given.uKeys;
let _e516 = rwWht;
return (mix(mix(((_e460 * (1.3f + (1.6f * _e455))) + ((_e459 * ((3.6f * _e453) + 0.2f)) / vec3(((1f + (_e467 * 40f)) + (_e444 * 6f))))), (_e475 * ((1.6f + (0.8f * _e455)) - (0.5f * _e479))), vec3(_e506)), ((_e483 * (0.12f + (_e467 * _e444))) + ((_e459 * ((3f * _e453) + 0.4f)) / vec3((1f + (((_e491 * _e492) * 160f) + ((_e495 * _e496) * 14f)))))), vec3(_e509)) + vec3((((0.3f + (2f * _e513)) * (1f - _e516)) / (1f + (dot(_e505, _e505) * 160f)))));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_113: vec2<f32>;
var param_114: vec2<f32>;
let _e443 = (*p_4);
param_113 = _e443;
let _e444 = hash21_f((&param_113));
let _e445 = (*p_4);
param_114 = ((_e445 + vec2(_e444)) + vec2<f32>(17.3f, 17.3f));
let _e449 = hash21_f((&param_114));
return vec2<f32>(_e444, _e449);
}
fn rwE_f(a_1: ptr<function, f32>) -> vec2<f32> {
let _e441 = (*a_1);
let _e443 = (*a_1);
return vec2<f32>(cos(_e441), sin(_e443));
}
fn rwNight_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var vp_1: vec2<f32>;
var from_: vec3<f32>;
var tint: vec3<f32>;
var param_115: vec2<f32>;
var Ic: array<vec3<f32>, 6>;
var am: array<f32, 6>;
var one: vec2<f32>;
var param_116: f32;
var rd_3: vec3<f32>;
var t3_1: vec3<f32>;
var q_3: vec3<f32>;
var n_2: vec3<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var w_1: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var g_2: vec2<f32>;
var f_2: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var h1_1: vec3<f32>;
var tp: vec3<f32>;
var e1_: vec2<f32>;
var param_135: f32;
var sw: vec2<f32>;
var o_1: vec3<f32>;
var c2_: vec2<f32>;
var g_3: vec2<f32>;
var param_136: f32;
var v_1: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var phi_6359_: f32;
var phi_6287_: i32;
var phi_6502_: vec3<f32>;
var phi_6503_: vec3<f32>;
var phi_6506_: f32;
var phi_6507_: f32;
var phi_6430_: vec3<f32>;
var phi_6295_: f32;
var phi_6289_: f32;
var phi_6288_: i32;
var phi_6291_: f32;
var phi_6292_: f32;
var phi_3769_: bool;
var phi_6297_: vec2<f32>;
var phi_6300_: vec3<f32>;
var phi_6322_: vec3<f32>;
var phi_6317_: vec3<f32>;
var phi_6321_: vec3<f32>;
var phi_6311_: vec3<f32>;
var phi_6301_: bool;
var phi_6306_: f32;
var phi_6307_: vec2<f32>;
var phi_6308_: f32;
var phi_6349_: vec3<f32>;
var phi_6348_: vec3<f32>;
var phi_6397_: vec3<f32>;
var phi_6388_: vec3<f32>;
var local_20: f32;
var phi_6369_: i32;
var phi_6367_: i32;
var phi_6400_: vec3<f32>;
var phi_6391_: vec3<f32>;
var phi_6380_: vec3<f32>;
var phi_6377_: vec3<f32>;
var phi_6374_: f32;
var phi_6365_: i32;
var phi_6446_: i32;
var phi_6447_: i32;
var phi_6448_: i32;
var phi_6449_: i32;
var phi_6454_: f32;
var phi_6582_: vec3<f32>;
var phi_6571_: vec3<f32>;
var phi_6480_: vec3<f32>;
var phi_6561_: vec3<f32>;
var phi_6492_: vec3<f32>;
var phi_6554_: vec3<f32>;
var phi_6491_: vec3<f32>;
var phi_6488_: f32;
var phi_6372_: f32;
var local_21: f32;
var local_22: vec3<f32>;
var local_23: f32;
var phi_6384_: f32;
var phi_6383_: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var phi_6444_: f32;
var local_27: vec3<f32>;
var local_28: f32;
var local_29: vec3<f32>;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: f32;
var local_36: f32;
var local_37: vec3<f32>;
let _e490 = given.uOwn[4i];
let _e493 = given.uOwn[7i];
let _e496 = given.uOwn[3i];
let _e499 = (select(1f, 1.6f, (_e496 > 0f)) * _e496);
let _e500 = (4.3f + _e499);
let _e502 = given.uTime;
let _e515 = vec3<f32>((0.1f * sin((_e502 * 0.036959916f))), ((1.35f + (0.03f * sin((_e502 * 0.048332196f)))) + (select(0.95f, 1.6f, (_e490 > 0f)) * _e490)), 0f);
ro_2 = _e515;
let _e518 = vec2<f32>(0f, (0.03f + (0.2f * _e490)));
vp_1 = _e518;
let _e520 = given.uTone;
let _e523 = rwAu;
let _e527 = rwDark;
let _e530 = mix(mix(mix(vec3<f32>(1f, 0.5f, 0.17f), vec3<f32>(1f, 0.66f, 0.34f), vec3(_e520)), vec3<f32>(1f, 0.26f, 0.1f), vec3((0.75f * _e523))), vec3<f32>(1f, 0.82f, 0.58f), vec3((0.5f * _e527)));
let _e531 = rwWht;
let _e534 = rwBlk;
let _e536 = mix(mix(vec3<f32>(0.1f, 0.092f, 0.1f), vec3<f32>(0.75f, 0.72f, 0.68f), vec3(_e531)), vec3<f32>(0.05f, 0.1f, 0.1f), vec3(_e534));
let _e537 = rwWht;
let _e540 = rwBlk;
let _e543 = rwFew;
from_ = _e515;
phi_6359_ = 0f;
phi_6287_ = 0i;
loop {
let _e546 = phi_6359_;
let _e548 = phi_6287_;
local_20 = _e546;
if (_e548 < 3i) {
let _e550 = (_e548 == 0i);
if _e550 {
let _e553 = given.uKind[0i];
phi_6503_ = _e553;
} else {
if (_e548 == 1i) {
let _e557 = given.uKind[1i];
phi_6502_ = _e557;
} else {
let _e560 = given.uKind[2i];
let _e563 = given.uKind[3i];
phi_6502_ = mix(_e560, _e563, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e566 = phi_6502_;
phi_6503_ = _e566;
}
let _e568 = phi_6503_;
tint = _e568;
let _e570 = tint[0u];
let _e572 = tint[1u];
let _e574 = tint[2u];
let _e581 = (_e530 * mix(vec3<f32>(1f, 1f, 1f), (_e568 / vec3(max(max(_e570, max(_e572, _e574)), 0.05f))), vec3<f32>(0.2f, 0.2f, 0.2f)));
let _e583 = (f32(_e548) * 0.4f);
if _e550 {
let _e586 = given.uDrone;
phi_6507_ = _e586;
} else {
if (_e548 == 1i) {
let _e589 = given.uPad;
phi_6506_ = _e589;
} else {
let _e591 = given.uTexture;
let _e593 = given.uPhrase;
phi_6506_ = clamp((0.65f * (_e591 + _e593)), 0f, 1f);
}
let _e598 = phi_6506_;
phi_6507_ = _e598;
}
let _e600 = phi_6507_;
let _e603 = given.uCue;
let _e605 = (((_e583 + -0.9f) + _e603) * 4f);
param_115 = vec2<f32>((_e583 + 0.1f), 0.4f);
let _e607 = piece_f((&param_115));
let _e609 = (_e607.xyz * 0.2f);
let _e617 = rwFew;
let _e620 = (((1f + ((0.6f * _e603) / (1f + (_e605 * _e605)))) + (0.3f * _e603)) * (1f + (1.2f * _e617)));
let _e621 = (_e548 * 5i);
let _e624 = given.uBands[_e621];
let _e628 = given.uBands[(_e621 + 2i)];
let _e632 = given.uEnergy;
let _e635 = given.uLevel;
let _e637 = ((0.38f + (0.28f * _e600)) + ((0.2f * _e632) * _e635));
let _e638 = (2i * _e548);
Ic[_e638] = (((_e581 * (_e637 + (0.22f * _e624))) + _e609) * _e620);
let _e645 = (_e638 + 1i);
Ic[_e645] = (((_e581 * (_e637 + (0.22f * _e628))) + _e609) * _e620);
let _e652 = rwLoud;
let _e658 = rwLine;
am[_e638] = ((0.32f + ((2f * _e652) * (0.6f + (0.8f * _e624)))) * _e658);
let _e661 = rwLoud;
let _e667 = rwLine;
am[_e645] = ((0.32f + ((2f * _e661) * (0.6f + (0.8f * _e628)))) * _e667);
let _e670 = am[_e638];
let _e671 = am[_e645];
local_28 = max(_e546, max(_e670, _e671));
continue;
} else {
break;
}
continuing {
let _e1583 = local_28;
phi_6359_ = _e1583;
phi_6287_ = (_e548 + 1i);
}
}
let _e676 = rwAng[0u];
param_116 = _e676;
let _e677 = rwE_f((&param_116));
one = _e677;
phi_6430_ = vec3<f32>(0f, 0f, 0f);
phi_6295_ = 0f;
phi_6289_ = 1f;
phi_6288_ = 0i;
loop {
let _e679 = phi_6430_;
let _e681 = phi_6295_;
let _e683 = phi_6289_;
let _e685 = phi_6288_;
local_27 = _e679;
if (_e685 < 2i) {
if (_e683 <= 0f) {
break;
}
let _e688 = (*p_5);
let _e689 = (_e688 - _e518);
let _e693 = normalize(vec3<f32>(_e689.x, _e689.y, 1f));
rd_3 = _e693;
let _e697 = rd_3[0u];
if (_e697 < 0f) {
let _e701 = given.uOwn[6i];
let _e707 = from_[0u];
phi_6291_ = ((5f * exp2((6f * max(_e701, 0f)))) + _e707);
} else {
let _e711 = given.uOwn[6i];
let _e717 = from_[0u];
phi_6291_ = ((5f * exp2((6f * max(_e711, 0f)))) - _e717);
}
let _e720 = phi_6291_;
let _e722 = rd_3[1u];
if (_e722 < 0f) {
let _e725 = from_[1u];
phi_6292_ = _e725;
} else {
let _e728 = given.uOwn[6i];
let _e734 = from_[1u];
phi_6292_ = ((_e500 * exp2((6f * max(_e728, 0f)))) - _e734);
}
let _e737 = phi_6292_;
let _e740 = given.uOwn[6i];
let _e741 = max(_e740, 0f);
let _e746 = from_[2u];
t3_1 = (vec3<f32>(_e720, _e737, ((12f * exp2((6f * _e741))) - _e746)) / max(abs(_e693), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e751 = t3_1[0u];
let _e753 = t3_1[1u];
let _e755 = t3_1[2u];
let _e757 = min(_e751, min(_e753, _e755));
let _e758 = rwPx;
let _e761 = ((_e757 * _e758) + (_e681 * 0.08f));
let _e762 = (_e761 * 1.6f);
let _e763 = from_;
let _e765 = (_e763 + (_e693 * _e757));
q_3 = _e765;
n_2 = vec3<f32>(0f, 0f, -1f);
let _e767 = q_3[2u];
let _e768 = (_e767 * 2.173913f);
let _e769 = floor(_e768);
let _e771 = t3_1[1u];
let _e772 = (_e757 == _e771);
phi_3769_ = _e772;
if _e772 {
let _e773 = rd_3[1u];
phi_3769_ = (_e773 > 0f);
}
let _e776 = phi_3769_;
if _e776 {
let _e778 = q_3[0u];
let _e782 = q_3[2u];
phi_6297_ = vec2<f32>(((_e778 * 1.4f) + (_e769 * 9f)), (_e782 * 20f));
} else {
phi_6297_ = ((_e765.xz * vec2<f32>(0.9f, 0.6f)) + vec2<f32>(4f, 4f));
}
let _e789 = phi_6297_;
param_117 = _e789;
let _e790 = noise_f((&param_117));
let _e791 = t3_1[1u];
if (_e757 == _e791) {
let _e793 = rd_3[1u];
let _e794 = (_e793 < 0f);
n_2 = vec3<f32>(0f, select(-1f, 1f, _e794), 0f);
if _e794 {
phi_6300_ = vec3<f32>(0.05f, 0.05f, 0.055f);
} else {
param_118 = (_e769 + 2f);
let _e798 = hash11_f((&param_118));
phi_6300_ = (((mix(mix(vec3<f32>(0.6f, 0.42f, 0.28f), vec3<f32>(0.85f, 0.82f, 0.78f), vec3(_e537)), vec3<f32>(0.1f, 0.22f, 0.2f), vec3(_e540)) * (0.7f + (0.4f * _e798))) * (0.85f + (0.3f * _e790))) * (1f - ((0.75f * smoothstep((0.46f - (_e761 * 6.4f)), 0.48f, abs((fract(_e768) - 0.5f)))) / (1f + (_e761 * 25.6f)))));
}
let _e817 = phi_6300_;
phi_6321_ = _e817;
phi_6311_ = vec3<f32>(0f, 0f, 0f);
phi_6301_ = _e794;
} else {
let _e818 = t3_1[0u];
if (_e757 == _e818) {
let _e820 = rd_3[0u];
n_2 = vec3<f32>(select(-1f, 1f, (_e820 < 0f)), 0f, 0f);
phi_6322_ = _e536;
phi_6317_ = vec3<f32>(0f, 0f, 0f);
} else {
let _e825 = q_3[0u];
let _e828 = q_3[1u];
w_1 = vec2<f32>((_e825 + 3.1f), (_e828 - 1.6f));
let _e832 = w_1[0u];
param_119 = _e832;
param_120 = -0.8f;
param_121 = 0.8f;
param_122 = _e762;
let _e833 = rwIn_f((&param_119), (&param_120), (&param_121), (&param_122));
let _e835 = w_1[1u];
param_123 = _e835;
param_124 = -1.35f;
param_125 = 1.35f;
param_126 = _e762;
let _e836 = rwIn_f((&param_123), (&param_124), (&param_125), (&param_126));
let _e837 = (_e833 * _e836);
let _e838 = w_1[0u];
let _e844 = w_1[1u];
let _e852 = rwSky;
let _e854 = given.uMic;
let _e858 = w_1[1u];
phi_6322_ = (_e536 * (1f - _e837));
phi_6317_ = ((((_e852 * (2.2f + (1.6f * _e854))) * (1.1f - (0.15f * _e858))) * _e837) * mix(0.2f, 1f, (clamp(((abs(_e838) / _e762) - (0.012499999f / _e761)), 0f, 1f) * clamp(((abs((abs(_e844) - 0.45f)) - 0.02f) / _e762), 0f, 1f))));
}
let _e868 = phi_6322_;
let _e870 = phi_6317_;
phi_6321_ = _e868;
phi_6311_ = _e870;
phi_6301_ = false;
}
let _e872 = phi_6321_;
let _e874 = phi_6311_;
let _e876 = phi_6301_;
let _e878 = max(-(_e740), 0f);
let _e880 = !(_e876);
phi_6349_ = _e872;
phi_6348_ = _e874;
if ((_e878 > 0f) && _e880) {
let _e882 = t3_1[1u];
if (_e757 == _e882) {
phi_6307_ = _e765.xz;
} else {
let _e885 = t3_1[0u];
if (_e757 == _e885) {
let _e887 = q_3[2u];
phi_6306_ = _e887;
} else {
let _e889 = q_3[0u];
phi_6306_ = _e889;
}
let _e891 = phi_6306_;
let _e893 = q_3[1u];
phi_6307_ = vec2<f32>(_e891, _e893);
}
let _e896 = phi_6307_;
g_2 = _e896;
f_2 = (abs((fract((_e896 * vec2<f32>(1.1627907f, 0.8064516f))) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(0.86f, 1.24f));
let _e903 = f_2[0u];
let _e910 = f_2[1u];
let _e916 = (clamp((((0.41f - _e903) / _e762) + 0.5f), 0f, 1f) * clamp((((0.595f - _e910) / _e762) + 0.5f), 0f, 1f));
let _e918 = g_2[0u];
let _e928 = clamp(((((abs((fract(((_e918 * 0.3875969f) + 0.5f)) - 0.5f)) * 2.58f) - 0.07f) / _e762) + 0.5f), 0f, 1f);
let _e929 = t3_1[1u];
if (_e757 == _e929) {
phi_6308_ = 1f;
} else {
let _e934 = q_3[1u];
let _e936 = g_2[0u];
param_127 = vec2<f32>((_e936 * 0.7f), 3f);
let _e939 = noise_f((&param_127));
let _e942 = g_2[0u];
let _e944 = q_3[1u];
param_128 = vec2<f32>((_e942 * 2.6f), (_e944 * 1.5f));
let _e947 = noise_f((&param_128));
param_129 = (_e896 * 7f);
let _e951 = noise_f((&param_129));
phi_6308_ = smoothstep((-0.08f - _e762), (0.08f + _e762), ((((_e934 - 0.4f) - (1.4f * _e939)) - (0.5f * _e947)) - (0.22f * _e951)));
}
let _e956 = phi_6308_;
let _e957 = rwSky;
let _e959 = given.uMic;
let _e964 = q_3[1u];
phi_6349_ = (_e872 * (1f - (((0.9f * _e878) * _e916) * _e928)));
phi_6348_ = mix(_e874, (((((_e957 * (2.2f + (1.2f * _e959))) * mix(vec3<f32>(1.15f, 1f, 0.95f), vec3<f32>(0.5f, 0.6f, 0.75f), vec3(clamp((_e964 / _e500), 0f, 1f)))) * mix(0.13f, 1f, _e956)) * _e916) * _e928), vec3(_e878));
}
let _e982 = phi_6349_;
let _e984 = phi_6348_;
let _e985 = (_e741 > 0f);
phi_6397_ = _e984;
phi_6388_ = _e982;
if (_e985 && _e880) {
param_130 = _e693;
param_131 = 1f;
let _e987 = rwAir_f((&param_130), (&param_131));
let _e988 = _e693.xy;
let _e990 = rd_3[2u];
let _e994 = ((_e988 / vec2(max(_e990, 0.1f))) * 46f);
let _e995 = floor(_e994);
param_132 = (_e995 + vec2<f32>(5f, 5f));
let _e997 = hash21_f((&param_132));
let _e998 = rd_3[1u];
let _e999 = rd_3[2u];
param_133 = _e995;
let _e1004 = hash22_f((&param_133));
let _e1006 = (((_e994 - _e995) - vec2<f32>(0.3f, 0.3f)) - (_e1004 * 0.4f));
let _e1007 = rwDark;
let _e1018 = dot(_e1006, _e1006);
let _e1028 = rd_3[2u];
let _e1035 = ((_e988 / vec2(max(_e1028, 0.1f))) - vec2<f32>((0.56f + (0.1f * _e493)), 0.25f));
let _e1036 = length(_e1035);
let _e1037 = rwPx;
let _e1039 = (0.012f * _e681);
let _e1041 = rwPx;
param_134 = (_e1035 * 46f);
let _e1048 = noise_f((&param_134));
phi_6397_ = mix(_e984, ((_e987 + vec3((((((((0.5f + _e1007) * step(0.86f, _e997)) * clamp((((_e998 / max(_e999, 0.1f)) * 6f) - 0.7f), 0f, 1f)) * (_e997 - 0.8f)) * 3f) * exp((_e1018 * -110f))) * select(0.35f, 1f, (_e685 == 0i))))) + (vec3<f32>(1f, 0.93f, 0.8f) * ((((1f - smoothstep(((0.036f - _e1037) - _e1039), ((0.036f + _e1041) + _e1039), _e1036)) * 1.2f) * (1f - (0.4f * _e1048))) + (0.05f / (1f + ((_e1036 * _e1036) * 90f)))))), vec3(_e741));
phi_6388_ = (_e982 * (1f - _e741));
}
let _e1064 = phi_6397_;
let _e1066 = phi_6388_;
h1_1 = vec3<f32>(0f, 0f, 0f);
let _e1068 = given.uPhrase;
let _e1072 = local_20;
let _e1076 = rwFew;
let _e1077 = rwBig;
let _e1080 = ((((_e1072 * (1f + (0.4f * _e1068))) * 1.1f) + 0.4f) + (0.2f * (_e1076 + _e1077)));
let _e1086 = mix(vec4<f32>(2.7f, 6.5f, 5.1f, 3.4f), select(vec4<f32>(1.35f, 2.2f, 2.3f, 8.2f), vec4<f32>(2.9f, 6.2f, 3.3f, 0.9f), vec4((_e493 < 0f))), vec4(abs(_e493)));
let _e1090 = (*p_5)[0u];
let _e1092 = (_e1086.x - (_e1086.z * _e1090));
let _e1095 = (*p_5)[0u];
let _e1099 = (1f / max((_e1086.y + (_e1086.w * _e1095)), 0.5f));
let _e1111 = (_e685 == 0i);
let _e1112 = select(2i, 4i, _e1111);
phi_6369_ = i32(clamp((((_e1092 - _e1080) * _e1099) * 17f), 0f, 17f));
phi_6367_ = i32(clamp(((((_e1092 + _e1080) * _e1099) * 17f) + 1f), 0f, 17f));
if (_e493 > 0f) {
phi_6369_ = 0i;
phi_6367_ = 17i;
}
let _e1115 = phi_6369_;
let _e1117 = phi_6367_;
phi_6400_ = vec3<f32>(0f, 0f, 0f);
phi_6391_ = vec3<f32>(0f, 0f, 0f);
phi_6380_ = vec3<f32>(0f, 0f, 0f);
phi_6377_ = vec3<f32>(0f, 0f, 0f);
phi_6374_ = 1f;
phi_6365_ = 0i;
loop {
let _e1119 = phi_6400_;
let _e1121 = phi_6391_;
let _e1123 = phi_6380_;
let _e1125 = phi_6377_;
let _e1127 = phi_6374_;
let _e1129 = phi_6365_;
local_21 = _e1127;
local_22 = _e1125;
local_23 = _e1127;
local_36 = _e1127;
local_37 = _e1125;
local_24 = _e1123;
local_25 = _e1121;
local_26 = _e1119;
if (_e1129 <= ((_e1112 + _e1117) - _e1115)) {
let _e1133 = (_e1129 < _e1112);
if _e1133 {
if (_e685 > 0i) {
phi_6448_ = ((9i * _e1129) + 4i);
} else {
if (_e1129 == 0i) {
phi_6447_ = 1i;
} else {
if (_e1129 == 1i) {
phi_6446_ = 7i;
} else {
phi_6446_ = select(16i, 10i, (_e1129 == 2i));
}
let _e1142 = phi_6446_;
phi_6447_ = _e1142;
}
let _e1144 = phi_6447_;
phi_6448_ = _e1144;
}
let _e1146 = phi_6448_;
phi_6449_ = _e1146;
} else {
phi_6449_ = ((_e1115 + _e1129) - _e1112);
}
let _e1150 = phi_6449_;
let _e1151 = (_e1150 / 3i);
let _e1152 = f32(_e1150);
let _e1153 = (_e1152 * 0.05882353f);
let _e1157 = select((1f - _e543), 1f, ((_e1150 - (3i * _e1151)) == 1i));
let _e1158 = rwAng[0u];
let _e1160 = rwAng[1u];
let _e1167 = vec3<f32>((_e1086.x - (_e1086.y * _e1153)), _e500, (_e1086.z + (_e1086.w * _e1153)));
tp = _e1167;
let _e1169 = Ic[_e1151];
param_135 = (_e1158 + (_e1152 * _e1160));
let _e1170 = rwE_f((&param_135));
e1_ = _e1170;
let _e1172 = am[_e1151];
let _e1177 = one[1u];
let _e1179 = one[0u];
let _e1191 = rwStep;
let _e1196 = e1_[0u];
let _e1199 = e1_[1u];
let _e1203 = ((mix(_e1170, ((_e677 + ((vec2<f32>(_e1177, -(_e1179)) * 0.1f) * _e1152)) / vec2(sqrt((1f + ((0.01f * _e1152) * _e1152))))), vec2(_e1191)) + vec2<f32>(0f, (((0.8f * _e1068) * _e1196) * _e1199))) * (_e1172 * (1f - (_e1152 * 0.014705882f))));
sw = _e1203;
let _e1205 = tp[0u];
let _e1207 = sw[1u];
let _e1210 = sw[0u];
let _e1211 = max(_e493, 0f);
let _e1226 = rwRing;
let _e1232 = tp[2u];
let _e1233 = sw[0u];
let _e1234 = sw[1u];
let _e1238 = vec3<f32>((_e1205 + mix((_e1207 * 0.9f), _e1210, _e1211)), (mix(mix(0.75f, (_e499 + 3.5000002f), (_e1153 * (0.4f + (_e1152 * 0.03529412f)))), ((_e499 + 3.4f) - ((((_e499 + 2.7000003f) * 4f) * _e1153) * (1f - _e1153))), _e1226) + (dot(_e1203, _e1203) * 0.1f)), (_e1232 + mix(_e1233, (_e1234 * 0.9f), _e1211)));
let _e1243 = rwBig;
let _e1246 = rwFew;
let _e1251 = ro_2[0u];
if _e1111 {
let _e1253 = ro_2[1u];
phi_6454_ = _e1253;
} else {
let _e1255 = ro_2[1u];
phi_6454_ = -(_e1255);
}
let _e1258 = phi_6454_;
let _e1259 = vec3<f32>(_e1251, _e1258, 0f);
let _e1260 = (_e1238 - _e1259);
o_1 = _e1260;
let _e1262 = o_1[2u];
let _e1263 = (1f / _e1262);
let _e1265 = max((((mix((0.19f - (_e1152 * 0.0017647059f)), (0.09f + (_e1152 * 0.012352941f)), _e1243) * _e1157) * (1f + (0.5f * _e1246))) * _e1263), 0.0001f);
let _e1266 = rwPx;
let _e1269 = ((_e1266 / _e1265) + (0.18f * _e681));
let _e1272 = ((_e1260.xy * _e1263) + _e518);
c2_ = _e1272;
let _e1273 = (*p_5);
g_3 = (_e1273 - _e1272);
let _e1277 = given.uKind[4i];
param_136 = (_e1152 * 1.35f);
let _e1281 = rwGl_f((&param_136));
let _e1284 = ((_e1169 + (((_e530 + _e1277) * 1.6f) * _e1281)) * _e1157);
if _e1133 {
let _e1287 = (_e1284 * select(1.5f, 3f, (_e685 > 0i)));
let _e1288 = (_e1238 - _e765);
let _e1290 = (dot(_e1288, _e1288) + 0.3f);
let _e1291 = n_2;
phi_6582_ = _e1119;
phi_6571_ = (_e1121 + ((_e1287 * max(dot(_e1288, _e1291), 0f)) / vec3((_e1290 * sqrt(_e1290)))));
phi_6480_ = _e1287;
} else {
let _e1300 = g_3;
let _e1306 = clamp((1f - (dot(_e1300, _e1300) / ((0.16f / _e1262) * _e1263))), 0f, 1f);
phi_6582_ = (_e1119 + ((((((_e1284 * _e1157) * _e1157) * 1.3f) * _e1306) * _e1306) * _e1306));
phi_6571_ = _e1121;
phi_6480_ = _e1284;
}
let _e1315 = phi_6582_;
let _e1317 = phi_6571_;
let _e1319 = phi_6480_;
let _e1323 = tp[2u];
v_1 = ((((_e1167.xy - _e1259.xy) / vec2(_e1323)) + _e518) - _e1272);
let _e1328 = g_3;
g_3 = (_e1328 / vec2(_e1265));
let _e1331 = rwSy;
let _e1333 = g_3[1u];
g_3[1u] = (_e1333 / _e1331);
let _e1337 = g_3;
let _e1342 = rwBlk;
let _e1345 = (((1f - smoothstep((1f - _e1269), (1f + _e1269), length(_e1337))) * _e1157) * (1f - (0.35f * _e1342)));
let _e1347 = !(_e1133);
local_31 = _e1315;
local_32 = _e1317;
phi_6554_ = _e1123;
phi_6491_ = _e1125;
phi_6488_ = _e1127;
if ((_e1345 > 0f) && _e1347) {
let _e1350 = h1_1[2u];
if (_e1350 == 0f) {
let _e1352 = g_3;
h1_1 = vec3<f32>(_e1352.x, _e1352.y, (_e1127 * _e1345));
phi_6561_ = _e1319;
phi_6492_ = _e1125;
} else {
phi_6561_ = _e1123;
phi_6492_ = (_e1125 + ((_e1319 * (_e1127 * _e1345)) * 2.5f));
}
let _e1362 = phi_6561_;
let _e1364 = phi_6492_;
phi_6554_ = _e1362;
phi_6491_ = _e1364;
phi_6488_ = (_e1127 * (1f - _e1345));
}
let _e1368 = phi_6554_;
let _e1370 = phi_6491_;
let _e1372 = phi_6488_;
let _e1374 = (*p_5)[1u];
let _e1376 = c2_[1u];
let _e1379 = v_1[1u];
let _e1381 = ((_e1374 - _e1376) / max(_e1379, 0.001f));
let _e1382 = (0.006f / _e1262);
let _e1383 = (*p_5)[0u];
let _e1385 = c2_[0u];
let _e1388 = v_1[0u];
let _e1391 = rwTrem;
let _e1396 = e1_[0u];
let _e1399 = rwPx;
let _e1402 = rwPx;
let _e1407 = rwPx;
let _e1410 = rwPx;
let _e1421 = (((((clamp((((max(_e1382, (_e1399 * 0.6f)) + (_e1402 * 0.5f)) - abs((((_e1383 - _e1385) - (_e1388 * _e1381)) - ((((_e1391 * _e1263) * _e1381) * (1f - _e1381)) * _e1396)))) / _e1407), 0f, 1f) * min(1f, (_e1382 / (_e1410 * 0.6f)))) * _e1157) * step(0f, _e1381)) * step(_e1381, 1f)) * select(0f, 1f, _e1347));
let _e1424 = v_1[1u];
let _e1426 = v_1[1u];
local_33 = _e1368;
local_34 = (_e1370 + (((_e1319 * (0.16f + (0.9f / (1f + ((((_e1381 * _e1381) * _e1424) * _e1426) * 900f))))) + vec3<f32>(0.01f, 0.01f, 0.01f)) * (_e1372 * _e1421)));
local_35 = (_e1372 * (1f - _e1421));
continue;
} else {
break;
}
continuing {
let _e1619 = local_31;
phi_6400_ = _e1619;
let _e1622 = local_32;
phi_6391_ = _e1622;
let _e1625 = local_33;
phi_6380_ = _e1625;
let _e1628 = local_34;
phi_6377_ = _e1628;
let _e1631 = local_35;
phi_6374_ = _e1631;
phi_6365_ = (_e1129 + 1i);
}
}
let _e1652 = local_36;
phi_6384_ = _e1652;
let _e1655 = local_37;
phi_6383_ = _e1655;
if _e985 {
if _e1111 {
let _e1440 = ro_2[1u];
phi_6372_ = _e1440;
} else {
let _e1442 = ro_2[1u];
phi_6372_ = -(_e1442);
}
let _e1445 = phi_6372_;
let _e1447 = ro_2[0u];
let _e1449 = (_e500 - _e1445);
let _e1453 = ((vec2<f32>((_e1086.x - _e1447), _e1449) / vec2(_e1086.z)) + _e518);
let _e1455 = ro_2[0u];
let _e1461 = ((vec2<f32>(((_e1086.x - _e1086.y) - _e1455), _e1449) / vec2((_e1086.z + _e1086.w))) + _e518);
let _e1462 = (_e1453 - _e1461);
let _e1466 = (_e1461 - (_e1462 * 0.2f));
let _e1467 = ((_e1453 + (_e1462 * 0.6f)) - _e1466);
let _e1468 = (*p_5);
let _e1469 = (_e1468 - _e1466);
let _e1473 = clamp((dot(_e1469, _e1467) / dot(_e1467, _e1467)), 0f, 1f);
let _e1479 = rwPx;
let _e1483 = (_e741 * clamp((((mix(0.006f, 0.014f, _e1473) - length((_e1469 - (_e1467 * _e1473)))) / _e1479) + 0.5f), 0f, 1f));
let _e1485 = local_21;
let _e1488 = rwSky;
let _e1493 = local_22;
let _e1497 = local_23;
phi_6384_ = (_e1497 * (1f - _e1483));
phi_6383_ = (_e1493 + (((_e530 * 0.02f) + (_e1488 * 0.12f)) * (_e1485 * _e1483)));
}
let _e1500 = phi_6384_;
let _e1502 = phi_6383_;
let _e1504 = h1_1[2u];
let _e1505 = h1_1;
param_137 = _e1505.xy;
let _e1508 = local_24;
param_138 = _e1508;
let _e1509 = rwBulb_f((&param_137), (&param_138));
let _e1513 = local_25;
let _e1515 = rwSky;
let _e1517 = n_2[1u];
let _e1526 = given.uSpace;
let _e1530 = local_26;
let _e1536 = rd_3[1u];
let _e1539 = (1f - clamp(-(_e1536), 0f, 1f));
local_29 = (_e679 + (((_e1502 + (_e1509 * _e1504)) + ((((_e1066 * ((_e1513 * 2.6f) + (_e1515 * (0.35f - (0.1f * _e1517))))) + _e1064) * _e1500) + (_e1530 * (0.1f + (0.2f * _e1526))))) * _e683));
if (_e876 && _e1111) {
phi_6444_ = ((0.45f + (0.55f * (_e1539 * _e1539))) * mix(0.75f, 1f, smoothstep(0.25f, 0.65f, _e790)));
} else {
phi_6444_ = 0f;
}
let _e1548 = phi_6444_;
let _e1569 = (*p_5);
(*p_5) = (_e1569 + (sin((((_e765.zx * vec2<f32>(9f, 5f)) + (_e765.xz * vec2<f32>(4f, 13f))) + (vec2<f32>(fract((_e502 * 0.2f)), fract((_e502 * 0.14285715f))) * 6.2831855f))) * ((0.0016f + (0.004f * _e790)) / (1f + ((_e741 * 0.12f) * _e757)))));
let _e1572 = vp_1[1u];
let _e1575 = (*p_5)[1u];
(*p_5)[1u] = ((2f * _e1572) - _e1575);
from_ = _e765;
local_30 = _e1548;
continue;
} else {
break;
}
continuing {
let _e1591 = local_29;
phi_6430_ = _e1591;
phi_6295_ = 1f;
let _e1595 = local_30;
phi_6289_ = _e1595;
phi_6288_ = (_e685 + 1i);
}
}
let _e1579 = local_27;
param_139 = _e1579;
let _e1580 = screenOf_f((&param_139));
return _e1580;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var phi_6616_: vec3<f32>;
let _e445 = given.uRes[1u];
rwPx = (1f / _e445);
let _e449 = given.uOwn[0i];
rwDark = clamp(-(_e449), 0f, 1f);
rwAu = clamp(_e449, 0f, 1f);
let _e455 = given.uOwn[1i];
rwWht = clamp(-(_e455), 0f, 1f);
rwBlk = clamp(_e455, 0f, 1f);
let _e461 = given.uOwn[2i];
rwFew = smoothstep(0f, 1f, -(_e461));
rwBig = clamp(_e461, 0f, 1f);
let _e467 = given.uOwn[3i];
let _e468 = (_e467 > 0f);
rwSy = exp2((_e467 * select(1.3f, 0.85f, _e468)));
let _e474 = given.uOwn[5i];
rwStep = clamp(-(_e474), 0f, 1f);
rwRing = smoothstep(0f, 1f, _e474);
let _e479 = given.uHits;
rwHit = (3f + ((1f - _e479) * 19f));
let _e484 = given.uTexture;
let _e487 = given.uTime;
rwTrem = ((0.03f * _e484) * sin((6.2831855f * fract((_e487 * 1.3f)))));
let _e494 = given.uCue;
rwLine = (1f - ((3.2f * _e494) * (1f - _e494)));
let _e500 = given.uLevel;
let _e503 = given.uDrone;
let _e507 = given.uPad;
let _e511 = given.uLow;
rwLoud = (0.18f * clamp(((((0.22f * _e500) + (0.45f * _e503)) + (0.4f * _e507)) + (0.15f * _e511)), 0f, 1f));
let _e517 = fract((_e487 * 0.006666667f));
let _e519 = given.uLoop;
rwAng = vec3<f32>((6.2831855f * fract((12f * _e517))), ((6.2831855f * _e517) + (0.1f * (0.5f - (0.5f * cos((6.2831855f * _e519)))))), (6.2831855f * fract((_e487 * 0.027777778f))));
let _e535 = given.uVar;
if (_e535 > 0.5f) {
let _e537 = rwDark;
let _e540 = rwAu;
rwSky = (mix(vec3<f32>(0.045f, 0.08f, 0.16f), vec3<f32>(0.3f, 0.42f, 0.6f), vec3(_e537)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.4f, 0.45f), vec3(_e540)));
let _e544 = (*p_6);
param_140 = _e544;
let _e545 = rwNight_f((&param_140));
phi_6616_ = _e545;
} else {
let _e549 = ((0.82f + (0.2f * _e507)) + (0.1f * _e500));
rwWin = mix(vec4<f32>(0.55f, 1.95f, 0.95f, 3.15f), select(vec4<f32>(0.2f, 2.4f, 1.75f, 2.75f), vec4<f32>(0.95f, 1.55f, 0.25f, 3.3f), vec4(_e468)), vec4(abs(_e467)));
let _e555 = rwAu;
let _e558 = rwDark;
rwSky = (mix(mix(vec3<f32>(0.92f, 0.985f, 1.07f), vec3<f32>(0.7875f, 0.6225f, 0.495f), vec3(_e555)), vec3<f32>(0.1f, 0.16f, 0.3f), vec3(_e558)) * _e549);
let _e563 = given.uTone;
let _e566 = rwAu;
let _e569 = rwDark;
rwSun = ((mix(mix(mix(vec3<f32>(1f, 0.93f, 0.82f), vec3<f32>(1f, 0.83f, 0.62f), vec3(_e563)), vec3<f32>(1.5f, 0.66f, 0.24f), vec3(_e566)), vec3<f32>(0.2f, 0.3f, 0.48f), vec3(_e569)) * _e549) * (1f + (0.1f * sin((_e487 * 0.12566371f)))));
let _e579 = rwAu;
let _e583 = given.uOwn[6i];
rwL = normalize(vec3<f32>(-1f, (mix(0.31f, 0.2f, _e579) + (0.4f * max(_e583, 0f))), (-0.3f + (0.06f * sin((_e487 * 0.026179941f))))));
let _e593 = (*p_6);
param_141 = _e593;
let _e594 = rwDay_f((&param_141));
phi_6616_ = _e594;
}
let _e596 = phi_6616_;
return _e596;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e441 = (*a_2);
let _e442 = cos(_e441);
let _e443 = (*a_2);
let _e444 = sin(_e443);
return mat2x2<f32>(vec2<f32>(_e442, -(_e444)), vec2<f32>(_e444, _e442));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_142: f32;
var phi_6617_: f32;
let _e444 = given.uStand[0u];
param_142 = _e444;
let _e445 = rot_f((&param_142));
let _e446 = (*p_7);
(*p_7) = (_e445 * _e446);
let _e450 = given.uBend[0u];
if (_e450 > 1.5f) {
let _e452 = (6.2831855f / _e450);
let _e453 = (*p_7);
let _e454 = length(_e453);
if (_e454 > 0.00001f) {
let _e457 = (*p_7)[1u];
let _e459 = (*p_7)[0u];
phi_6617_ = atan2(_e457, _e459);
} else {
phi_6617_ = 0f;
}
let _e462 = phi_6617_;
let _e469 = abs(((_e462 - (floor((_e462 / _e452)) * _e452)) - (3.1415927f / _e450)));
(*p_7) = (vec2<f32>(cos(_e469), sin(_e469)) * _e454);
}
let _e476 = given.uBend[1u];
let _e478 = (*p_7);
let _e479 = (*p_7);
let _e484 = (*p_7);
(*p_7) = (_e484 * max(0.2f, (1f + ((0.55f * _e476) * dot(_e478, _e479)))));
let _e488 = given.uBend[2u];
let _e491 = (*p_7)[1u];
let _e494 = given.uTime;
let _e498 = (*p_7)[1u];
let _e506 = (*p_7)[0u];
let _e511 = (*p_7)[0u];
let _e520 = (*p_7);
(*p_7) = (_e520 + (vec2<f32>((sin(((_e491 * 9f) + (_e494 * 0.53f))) + (0.6f * sin(((_e498 * 21f) - (_e494 * 0.71f))))), (sin(((_e506 * 8f) - (_e494 * 0.47f))) + (0.6f * sin(((_e511 * 19f) + (_e494 * 0.67f)))))) * (0.02f * _e488)));
let _e522 = (*p_7);
let _e525 = given.uStand[3u];
let _e529 = given.uStand;
return ((_e522 / vec2(_e525)) + _e529.yz);
}
fn main_1() {
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec3<f32>;
var param_146: vec2<f32>;
var param_147: vec3<f32>;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec2<f32>;
var phi_5992_: vec2<f32>;
var phi_5993_: vec3<f32>;
let _e449 = gl_FragCoord_1[0u];
let _e452 = given.uRes[1u];
let _e454 = gl_FragCoord_1[1u];
let _e456 = gl_FragCoord_1;
let _e461 = vec4<f32>(_e449, (_e452 - _e454), _e456.z, _e456.w).xy;
let _e463 = given.uRes;
let _e467 = ((_e461 - (_e463 * 0.5f)) / vec2(_e452));
let _e469 = given.uSize;
let _e472 = (_e467 / vec2((0.5f + _e469)));
let _e474 = given.uWorld;
let _e475 = (_e474 > 0.5f);
phi_5992_ = _e472;
if _e475 {
param_143 = _e472;
let _e476 = worldStand_f((&param_143));
phi_5992_ = _e476;
}
let _e478 = phi_5992_;
param_144 = _e478;
let _e479 = render_f((&param_144));
let _e480 = max(_e479, vec3<f32>(0f, 0f, 0f));
phi_5993_ = _e480;
if _e475 {
param_145 = _e480;
param_146 = _e467;
let _e481 = worldColour_f((&param_145), (&param_146));
phi_5993_ = _e481;
}
let _e483 = phi_5993_;
param_147 = _e483;
let _e485 = given.uHue;
param_148 = _e485;
let _e486 = hueShift_f((&param_147), (&param_148));
param_149 = _e486;
let _e487 = grade_f((&param_149));
let _e489 = given.uTime;
param_150 = (_e461 + vec2((fract(_e489) * 91.7f)));
let _e494 = hash21_f((&param_150));
let _e499 = clamp((_e487 + vec3(((_e494 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e499.x, _e499.y, _e499.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
