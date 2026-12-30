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
var<private> dkHome: vec2<f32>;
var<private> dkRt: vec2<f32>;
var<private> dkFw: vec2<f32>;
var<private> dkBo: bool;
var<private> dkPx: f32;
var<private> dkAge: f32;
var<private> dkS: f32;
var<private> dkH: f32;
var<private> dkGirth: f32;
var<private> dkChop: f32;
var<private> dkFog: f32;
var<private> dkReach: f32;
var<private> dkMist: vec3<f32>;
var<private> dkStone: vec3<f32>;
var<private> dkMurk: vec3<f32>;
var<private> dkYaw: f32;
var<private> dkB: vec2<f32>;
var<private> dkL: vec3<f32>;
var<private> dkLc: vec3<f32>;
var<private> dkSkyLo: vec3<f32>;
var<private> dkSkyHi: vec3<f32>;
var<private> dkDrop: vec2<f32>;
var<private> dkKp: array<vec2<f32>, 5>;
var<private> dkKc: array<vec3<f32>, 5>;
var<private> dkCov: f32;
var<private> dkId: vec2<f32>;
var<private> dkMat: f32;
var<private> dkPast: f32;
var<private> dkN: vec3<f32>;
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
var phi_6417_: bool;
let _e445 = given.uCalm;
let _e446 = (_e445 <= 0f);
phi_6417_ = _e446;
if _e446 {
let _e448 = given.uPull;
phi_6417_ = (_e448 <= 0f);
}
let _e451 = phi_6417_;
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
var phi_7056_: f32;
var phi_7057_: vec3<f32>;
var phi_7058_: f32;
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
phi_7056_ = _e465;
if (_e468 > 0f) {
let _e470 = (*c_5);
(*c_5) = max((_e470 + vec3((_e468 * (1f - (2f * min(_e465, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e478 = (*c_5);
param_3 = _e478;
let _e479 = worldLight_f((&param_3));
phi_7056_ = _e479;
}
let _e481 = phi_7056_;
let _e483 = given.uToned;
if (_e483 > 0f) {
let _e485 = clamp(_e481, 0f, 1f);
if (_e485 < 0.5f) {
let _e489 = given.uTones[0i];
let _e492 = given.uTones[1i];
phi_7057_ = mix(_e489, _e492, vec3(smoothstep(0f, 0.5f, _e485)));
} else {
let _e498 = given.uTones[1i];
let _e501 = given.uTones[2i];
phi_7057_ = mix(_e498, _e501, vec3(smoothstep(0.5f, 1f, _e485)));
}
let _e506 = phi_7057_;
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
phi_7058_ = mix(1f, (1f - _e531), -(_e533));
} else {
phi_7058_ = mix(1f, _e531, _e533);
}
let _e540 = phi_7058_;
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
fn band_f(x: ptr<function, f32>) -> f32 {
let _e441 = (*x);
let _e443 = (clamp(_e441, 0f, 1f) * 15f);
let _e445 = i32(floor(_e443));
let _e448 = given.uBands[_e445];
let _e453 = given.uBands[min((_e445 + 1i), 15i)];
return mix(_e448, _e453, fract(_e443));
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e443 = (*b);
let _e444 = (*a);
let _e447 = (*k);
let _e450 = clamp((0.5f + ((0.5f * (_e443 - _e444)) / _e447)), 0f, 1f);
let _e451 = (*b);
let _e452 = (*a);
let _e454 = (*k);
return (mix(_e451, _e452, _e450) - ((_e454 * _e450) * (1f - _e450)));
}
fn dkNet_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e445 = given.uTime;
let _e446 = (_e445 * 0.31f);
let _e447 = (*q_1);
let _e456 = (*q_1);
(*q_1) = (_e456 + (sin(((_e447.yx * 1.3f) + vec2<f32>(_e446, (_e445 * -0.2573f)))) * 0.45f));
let _e458 = (*q_1);
let _e467 = (*q_1);
(*q_1) = (_e467 + (sin(((_e458.yx * 2.9f) + vec2<f32>((_e445 * -0.403f), (_e445 * 0.34100002f)))) * 0.22f));
let _e470 = (*q_1)[0u];
let _e473 = (*q_1)[1u];
let _e478 = (*q_1)[1u];
let _e480 = (*q_1)[0u];
param_5 = abs(sin(((_e470 * 1.6f) + (_e473 * 0.6f))));
param_6 = abs(sin((((_e478 * 1.7f) - (_e480 * 0.8f)) + 1f)));
param_7 = 0.25f;
let _e486 = smin_f((&param_5), (&param_6), (&param_7));
let _e488 = clamp((_e486 * 1.5f), 0f, 1f);
let _e489 = (1f - _e488);
let _e493 = (*q_1)[0u];
let _e498 = (*q_1)[1u];
return (((_e489 * _e489) * (1.15f - _e488)) * (1.1f + ((0.8f * sin(((_e493 * 0.7f) + _e446))) * sin(((_e498 * 0.9f) - (_e445 * 0.403f))))));
}
fn dkUp_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e443 = (*x_1);
let _e444 = (*a_1);
let _e446 = (*b_1);
let _e447 = (*a_1);
(*x_1) = clamp(((_e443 - _e444) / (_e446 - _e447)), 0f, 1f);
let _e451 = (*x_1);
let _e452 = (*x_1);
let _e454 = (*x_1);
return ((_e451 * _e452) * (3f - (2f * _e454)));
}
fn dkNode_f(n: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_8: vec2<f32>;
var c_6: vec4<f32>;
var phi_6594_: f32;
var phi_1219_: bool;
var phi_6593_: f32;
let _e443 = (*n);
if all((_e443 == vec2<f32>(0f, 0f))) {
let _e446 = dkBo;
if _e446 {
let _e449 = given.uOwn[5i];
phi_6594_ = mix(0.172f, 0.1f, max(_e449, 0f));
} else {
phi_6594_ = 0.1f;
}
let _e453 = phi_6594_;
let _e454 = dkGirth;
return vec4<f32>(0f, 0f, (_e453 * mix(1f, _e454, 0.5f)), 9f);
}
let _e458 = (*n);
param_8 = (_e458 + vec2<f32>(31f, 57f));
let _e460 = hash21_f((&param_8));
let _e464 = fract((_e460 * 331.3f));
let _e465 = (*n);
let _e473 = given.uOwn[5i];
let _e474 = max(_e473, 0f);
let _e478 = (_e465 + (((vec2<f32>(fract((_e460 * 91.7f)), fract((_e460 * 37.9f))) - vec2<f32>(0.5f, 0.5f)) * 0.17f) * (1f - (0.85f * _e474))));
let _e483 = dkGirth;
c_6 = vec4<f32>(_e478.x, _e478.y, ((0.072f + (0.05f * fract((_e460 * 17.3f)))) * _e483), 9f);
let _e488 = (*n);
let _e489 = dkHome;
let _e490 = (_e488 - _e489);
let _e495 = given.uOwn[6i];
let _e499 = (_e464 < ((0.2f * (1f - _e474)) + (0.35f * max(_e495, 0f))));
phi_1219_ = _e499;
if _e499 {
phi_1219_ = (dot(_e490, _e490) > 9f);
}
let _e503 = phi_1219_;
if _e503 {
if (_e464 < 0.12f) {
phi_6593_ = (0.06f + (1.6f * _e464));
} else {
phi_6593_ = -1f;
}
let _e508 = phi_6593_;
c_6[3u] = _e508;
}
let _e510 = c_6;
return _e510;
}
fn dkOff_f(d: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e441 = (*d);
let _e442 = (*d);
return select(_e441, vec2<f32>(0.0001f, 0.0001f), (abs(_e442) < vec2<f32>(0.0001f, 0.0001f)));
}
fn dkShade_f(P: ptr<function, vec2<f32>>) -> f32 {
var d_1: vec2<f32>;
var param_9: vec2<f32>;
var dl: vec2<f32>;
var tn: vec2<f32>;
var c_7: vec4<f32>;
var param_10: vec2<f32>;
var m: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var phi_6757_: f32;
var phi_6753_: i32;
var phi_6754_: f32;
var phi_2406_: bool;
var phi_6766_: f32;
var phi_6765_: f32;
var local: f32;
var local_1: f32;
let _e451 = dkL;
let _e452 = _e451.xz;
let _e453 = (*P);
let _e454 = (_e453 - _e452);
let _e455 = length(_e454);
let _e456 = (_e455 + 0.0001f);
let _e458 = (_e454 / vec2(_e456));
d_1 = _e458;
param_9 = _e458;
let _e459 = dkOff_f((&param_9));
let _e460 = (vec2<f32>(1f, 1f) / _e459);
dl = abs(_e460);
tn = (((floor(_e452) + step(vec2<f32>(0f, 0f), _e459)) - _e452) * _e460);
phi_6757_ = 1f;
phi_6753_ = 0i;
loop {
let _e468 = phi_6757_;
let _e470 = phi_6753_;
local = _e468;
if (_e470 < 4i) {
let _e473 = tn[0u];
let _e475 = tn[1u];
let _e476 = (_e473 < _e475);
if _e476 {
let _e477 = tn[0u];
phi_6754_ = _e477;
} else {
let _e478 = tn[1u];
phi_6754_ = _e478;
}
let _e480 = phi_6754_;
if (_e480 > (_e455 + 0.3001f)) {
break;
}
param_10 = floor(((_e452 + (_e458 * _e480)) + vec2<f32>(0.5f, 0.5f)));
let _e487 = dkNode_f((&param_10));
c_7 = _e487;
let _e489 = c_7[3u];
phi_6765_ = _e468;
if (_e489 > 1f) {
let _e492 = (_e487.xy - _e452);
m = _e492;
let _e493 = dot(_e492, _e458);
let _e495 = m[0u];
let _e497 = d_1[1u];
let _e500 = m[1u];
let _e502 = d_1[0u];
let _e507 = given.uVar;
let _e514 = ((((0.01f + (0.05f * _e507)) * (_e456 - _e493)) / max(_e493, 0.1f)) + 0.006f);
let _e515 = (_e493 > 0f);
phi_2406_ = _e515;
if _e515 {
let _e517 = c_7[2u];
phi_2406_ = (_e493 < (_e456 - (_e517 * 1.4f)));
}
let _e522 = phi_2406_;
phi_6766_ = _e468;
if _e522 {
let _e524 = c_7[2u];
let _e526 = c_7[2u];
param_11 = (_e524 - _e514);
param_12 = (_e526 + _e514);
param_13 = abs(((_e495 * _e497) - (_e500 * _e502)));
let _e528 = dkUp_f((&param_11), (&param_12), (&param_13));
phi_6766_ = min(_e468, _e528);
}
let _e531 = phi_6766_;
phi_6765_ = _e531;
}
let _e533 = phi_6765_;
local_1 = _e533;
if _e476 {
let _e535 = dl[0u];
let _e536 = tn[0u];
tn[0u] = (_e536 + _e535);
} else {
let _e539 = dl[1u];
let _e540 = tn[1u];
tn[1u] = (_e540 + _e539);
}
continue;
} else {
break;
}
continuing {
let _e547 = local_1;
phi_6757_ = _e547;
phi_6753_ = (_e470 + 1i);
}
}
let _e544 = local;
return _e544;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e446 = (*p_2);
let _e447 = floor(_e446);
let _e448 = (*p_2);
let _e449 = fract(_e448);
f = ((_e449 * _e449) * (vec2<f32>(3f, 3f) - (_e449 * 2f)));
param_14 = _e447;
let _e454 = hash21_f((&param_14));
param_15 = (_e447 + vec2<f32>(1f, 0f));
let _e456 = hash21_f((&param_15));
let _e458 = f[0u];
param_16 = (_e447 + vec2<f32>(0f, 1f));
let _e461 = hash21_f((&param_16));
param_17 = (_e447 + vec2<f32>(1f, 1f));
let _e463 = hash21_f((&param_17));
let _e464 = f[0u];
let _e467 = f[1u];
return mix(mix(_e454, _e456, _e458), mix(_e461, _e463, _e464), _e467);
}
fn dkLit_f(P_1: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> vec3<f32> {
var N: vec3<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var f2_: vec2<f32>;
var ff: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var q_2: vec2<f32>;
var f_1: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var l: vec3<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec2<f32>;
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
var phi_6771_: f32;
var phi_6772_: f32;
var phi_6813_: f32;
var phi_6767_: vec2<f32>;
var phi_6768_: vec2<f32>;
var phi_6824_: f32;
var phi_6812_: f32;
var phi_6802_: vec3<f32>;
var phi_6777_: f32;
var phi_6778_: f32;
var phi_6781_: f32;
var phi_6782_: f32;
var phi_6783_: f32;
var phi_6784_: vec2<f32>;
var phi_6793_: vec3<f32>;
var phi_6792_: vec3<f32>;
var phi_6789_: i32;
var phi_6831_: vec3<f32>;
var phi_6790_: f32;
var local_2: vec3<f32>;
var phi_6828_: vec3<f32>;
var phi_6829_: vec3<f32>;
var local_3: vec3<f32>;
let _e500 = dkStone;
let _e501 = dkN;
N = _e501;
let _e502 = dkMat;
let _e503 = (_e502 < 0.5f);
let _e504 = dkPx;
let _e505 = (*z);
let _e509 = clamp((0.0009f / ((_e504 * _e505) + 0.00001f)), 0f, 1f);
if _e503 {
let _e511 = N[0u];
let _e514 = N[2u];
let _e517 = atan2(-(_e511), (0.00001f - _e514));
let _e519 = dkId[0u];
let _e522 = dkId[1u];
let _e527 = given.uOwn[6i];
let _e528 = (_e527 < 0f);
phi_6771_ = _e517;
if _e528 {
let _e530 = (*P_1)[0u];
let _e532 = (*P_1)[2u];
phi_6771_ = mix(_e517, ((_e530 + _e532) * 9f), max(-(_e527), 0f));
}
let _e539 = phi_6771_;
let _e542 = (*P_1)[1u];
let _e546 = (vec2<f32>((_e539 * 1.6f), (_e542 * 3f)) + vec2(((_e519 * 7.3f) + (_e522 * 13.1f))));
param_18 = (_e546 * vec2<f32>(5f, 0.5f));
let _e548 = noise_f((&param_18));
param_19 = (_e546 * 2.1f);
let _e550 = noise_f((&param_19));
param_20 = 5f;
param_21 = 3.5f;
let _e551 = (*z);
param_22 = _e551;
let _e552 = dkUp_f((&param_20), (&param_21), (&param_22));
let _e553 = (_e509 * _e552);
if (_e553 > 0f) {
param_23 = (_e546 * vec2<f32>(17f, 13f));
let _e556 = noise_f((&param_23));
phi_6772_ = mix(0.5f, _e556, _e553);
} else {
phi_6772_ = 0.5f;
}
let _e559 = phi_6772_;
let _e564 = (((0.5f * (_e550 + _e559)) + (0.35f * _e548)) - 0.125f);
phi_6813_ = _e564;
if _e528 {
let _e566 = (*P_1)[1u];
f2_ = vec2<f32>((_e539 * 0.7f), (_e566 * 9f));
let _e570 = f2_[1u];
let _e571 = floor(_e570);
let _e578 = f2_[0u];
f2_[0u] = (_e578 + (0.5f * (_e571 - (floor((_e571 / 2f)) * 2f))));
let _e580 = f2_;
ff = abs((fract(_e580) - vec2<f32>(0.5f, 0.5f)));
param_24 = 0.43f;
param_25 = 0.49f;
let _e585 = ff[1u];
param_26 = _e585;
let _e586 = dkUp_f((&param_24), (&param_25), (&param_26));
param_27 = 0.44f;
param_28 = 0.49f;
let _e588 = ff[0u];
param_29 = _e588;
let _e589 = dkUp_f((&param_27), (&param_28), (&param_29));
let _e593 = f2_;
param_30 = floor(_e593);
let _e595 = hash21_f((&param_30));
phi_6813_ = (_e564 * mix(1f, ((1f - (0.55f * max(_e586, _e589))) * (0.7f + (0.6f * _e595))), (min((_e509 * 4f), 1f) * max(-(_e527), 0f))));
}
let _e607 = phi_6813_;
let _e608 = (*P_1)[1u];
param_31 = 0.2f;
param_32 = 0.05f;
param_33 = (_e608 + (0.05f * _e548));
let _e611 = dkUp_f((&param_31), (&param_32), (&param_33));
let _e615 = N;
param_34 = 0.5f;
param_35 = 1.8f;
let _e616 = (*z);
param_36 = _e616;
let _e617 = dkUp_f((&param_34), (&param_35), (&param_36));
let _e620 = N[2u];
let _e626 = N[0u];
N = normalize((_e615 + (vec3<f32>(((((_e548 - 0.5f) * _e620) + _e559) - 0.5f), (_e550 - 0.5f), ((0.5f - _e548) * _e626)) * (0.22f * _e617))));
param_37 = 0.45f;
param_38 = 0.75f;
param_39 = _e548;
let _e634 = dkUp_f((&param_37), (&param_38), (&param_39));
phi_6824_ = ((0.25f + (0.75f * _e611)) + (0.5f * _e634));
phi_6812_ = _e607;
phi_6802_ = (_e500 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.55f, 0.4f), vec3(_e611)));
} else {
let _e637 = dkMat;
if (_e637 < 1.5f) {
let _e640 = (*P_1)[0u];
let _e642 = (*P_1)[2u];
let _e645 = (*P_1)[1u];
phi_6768_ = vec2<f32>((_e640 + _e642), _e645);
} else {
let _e648 = dkN[0u];
let _e651 = dkN[2u];
if (abs(_e648) > abs(_e651)) {
let _e654 = (*P_1);
phi_6767_ = _e654.zx;
} else {
let _e656 = (*P_1);
phi_6767_ = _e656.xz;
}
let _e659 = phi_6767_;
phi_6768_ = _e659;
}
let _e661 = phi_6768_;
q_2 = (_e661 * vec2<f32>(9f, 22f));
let _e664 = q_2[1u];
let _e665 = floor(_e664);
let _e672 = q_2[0u];
q_2[0u] = (_e672 + (0.5f * (_e665 - (floor((_e665 / 2f)) * 2f))));
let _e674 = q_2;
f_1 = abs((fract(_e674) - vec2<f32>(0.5f, 0.5f)));
param_40 = (_e674 * vec2<f32>(0.55f, 0.23f));
let _e679 = noise_f((&param_40));
param_41 = 0.36f;
param_42 = 0.48f;
let _e683 = f_1[1u];
param_43 = _e683;
let _e684 = dkUp_f((&param_41), (&param_42), (&param_43));
param_44 = 0.42f;
param_45 = 0.49f;
let _e686 = f_1[0u];
param_46 = _e686;
let _e687 = dkUp_f((&param_44), (&param_45), (&param_46));
let _e691 = q_2;
param_47 = floor(_e691);
let _e693 = hash21_f((&param_47));
phi_6824_ = 0.4f;
phi_6812_ = ((0.35f + (0.5f * _e679)) * mix(1f, ((1f - (0.5f * max(_e684, _e687))) * (0.75f + (0.5f * _e693))), _e509));
phi_6802_ = (_e500 * vec3<f32>(1.05f, 0.9f, 0.78f));
}
let _e701 = phi_6824_;
let _e703 = phi_6812_;
let _e705 = phi_6802_;
let _e706 = dkL;
let _e707 = (*P_1);
let _e708 = (_e706 - _e707);
l = _e708;
let _e709 = dot(_e708, _e708);
let _e711 = sqrt((_e709 + 0.00001f));
let _e712 = N;
let _e714 = (dot(_e712, _e708) / _e711);
if (_e714 > select(-0.09f, -0.2f, _e503)) {
let _e717 = (*P_1);
param_48 = _e717.xz;
let _e719 = dkShade_f((&param_48));
phi_6777_ = _e719;
} else {
phi_6777_ = 0f;
}
let _e721 = phi_6777_;
let _e722 = dkBo;
if _e722 {
let _e724 = l[1u];
param_49 = 0.2f;
param_50 = 0.9f;
param_51 = (-(_e724) / _e711);
let _e727 = dkUp_f((&param_49), (&param_50), (&param_51));
phi_6778_ = (1f - (0.8f * _e727));
} else {
phi_6778_ = 1f;
}
let _e731 = phi_6778_;
let _e732 = dkBo;
let _e734 = dkReach;
let _e737 = (1f / (select(0.35f, 0.1f, _e732) + (_e734 * _e709)));
let _e738 = dkLc;
let _e746 = (((((_e738 * _e737) * clamp(((_e714 * 0.92f) + 0.08f), 0f, 1f)) * _e721) * _e731) * 0.62f);
let _e747 = _e708.xz;
let _e750 = dkBo;
let _e755 = given.uTexture;
if _e503 {
phi_6781_ = clamp((0.1f + _e714), 0f, 1f);
} else {
let _e762 = N[1u];
phi_6781_ = clamp((0.75f - (0.4f * _e762)), 0f, 1f);
}
let _e767 = phi_6781_;
let _e768 = ((exp((-(dot(_e747, _e747)) * select(0.22f, 0.42f, _e750))) * (0.25f + (1.1f * _e755))) * _e767);
let _e771 = given.uOwn[6i];
let _e772 = (_e771 > 0f);
phi_6782_ = _e768;
if _e772 {
phi_6782_ = (_e768 * (1f - (0.9f * max(_e771, 0f))));
}
let _e778 = phi_6782_;
let _e781 = given.uOwn[7i];
phi_6783_ = _e778;
if (_e781 < 0f) {
phi_6783_ = (_e778 * (1f - (0.8f * max(-(_e781), 0f))));
}
let _e789 = phi_6783_;
phi_6793_ = _e746;
if (_e789 > 0.01f) {
let _e791 = dkLc;
if _e503 {
let _e794 = (*P_1)[0u];
let _e796 = (*P_1)[2u];
let _e800 = (*P_1)[1u];
phi_6784_ = vec2<f32>(((_e794 - _e796) * 6f), (_e800 * 7f));
} else {
let _e803 = (*P_1);
phi_6784_ = (_e803.xz * 7f);
}
let _e807 = phi_6784_;
param_52 = _e807;
let _e808 = dkNet_f((&param_52));
let _e810 = dkBo;
let _e814 = given.uEnergy;
phi_6793_ = (_e746 + ((((_e791 * _e789) * _e808) * select(0.5f, 0.17f, _e810)) * (0.4f + _e814)));
}
let _e819 = phi_6793_;
phi_6792_ = _e819;
phi_6789_ = 0i;
loop {
let _e821 = phi_6792_;
let _e823 = phi_6789_;
local_2 = _e821;
if (_e823 < 5i) {
let _e826 = dkKp[_e823];
let _e828 = given.uCue;
let _e837 = (*P_1);
let _e838 = (vec3<f32>(_e826.x, _e826.y, (((1.8f * _e828) * (1f - _e828)) - 0.12f)).xzy - _e837);
let _e839 = dot(_e838, _e838);
phi_6831_ = _e821;
if (_e839 < 3f) {
let _e842 = dkKc[_e823];
let _e843 = N;
phi_6831_ = (_e821 + ((((_e842 * clamp((0.25f + ((0.75f * dot(_e843, _e838)) * inverseSqrt((_e839 + 0.0001f)))), 0f, 1f)) * 0.22f) / vec3((0.06f + _e839))) * (1f - (_e839 * 0.33333334f))));
}
let _e861 = phi_6831_;
local_3 = _e861;
continue;
} else {
break;
}
continuing {
let _e1018 = local_3;
phi_6792_ = _e1018;
phi_6789_ = (_e823 + 1i);
}
}
if _e503 {
let _e863 = (*d_2);
let _e865 = dkN;
phi_6790_ = (1f - abs(dot(normalize(_e863), _e865)));
} else {
phi_6790_ = 0.3f;
}
let _e870 = phi_6790_;
let _e871 = (*z);
param_53 = (_e871 * 0.16f);
let _e873 = band_f((&param_53));
let _e876 = given.uEnergy;
let _e885 = (*P_1)[1u];
param_54 = 0.7f;
param_55 = 2.2f;
let _e890 = (*z);
param_56 = _e890;
let _e891 = dkUp_f((&param_54), (&param_55), (&param_56));
let _e895 = given.uVar;
let _e899 = local_2;
let _e903 = ((_e899 + (((((vec3<f32>(0.5f, 0.75f, 0.85f) * (0.006f + ((0.05f * _e873) * (0.3f + _e876)))) * (0.2f + (1.5f * _e870))) * exp((_e885 * -1.2f))) * (0.06f + _e891)) * (1f + _e895))) * ((_e705 * _e703) * 2f));
phi_6828_ = _e903;
if _e772 {
let _e906 = dkSkyLo;
let _e907 = dkSkyHi;
let _e909 = N[1u];
let _e915 = N;
let _e916 = _e915.xz;
let _e917 = dkRt;
let _e920 = dkFw;
param_57 = -0.2f;
param_58 = 0.8f;
let _e929 = (*P_1)[1u];
param_59 = _e929;
let _e930 = dkUp_f((&param_57), (&param_58), (&param_59));
phi_6828_ = (_e903 + ((((_e705 * (0.5f + _e703)) * mix(_e906, _e907, vec3((0.5f + (0.4f * _e909))))) * (0.05f + (0.42f * clamp((((dot(_e916, _e917) * 0.9f) - (0.2f * dot(_e916, _e920))) + 0.25f), 0f, 1f)))) * _e930));
}
let _e934 = phi_6828_;
phi_6829_ = _e934;
if _e503 {
let _e937 = (*d_2);
let _e943 = dkN;
let _e946 = clamp(dot(_e943.xz, normalize(((normalize((_e747 + vec2<f32>(0.0001f, 0.0001f))) - normalize(_e937.xz)) + vec2<f32>(0.00001f, 0.00001f)))), 0f, 1f);
let _e947 = (_e946 * _e946);
let _e948 = (_e947 * _e947);
let _e949 = (_e948 * _e948);
let _e950 = (_e949 * _e949);
let _e951 = dkLc;
let _e959 = l[1u];
let _e961 = l[1u];
let _e967 = dkAge;
let _e969 = (*P_1);
let _e971 = dkDrop;
let _e974 = ((_e967 * 1.9f) - length((_e969.xz - _e971)));
let _e975 = (*P_1)[1u];
let _e977 = (_e975 - (_e974 * 1.1f));
let _e980 = given.uKind[4i];
let _e983 = given.uHits;
param_60 = 0f;
param_61 = 0.04f;
param_62 = _e974;
let _e985 = dkUp_f((&param_60), (&param_61), (&param_62));
param_63 = 0.9f;
param_64 = 1.3f;
let _e987 = (*z);
param_65 = _e987;
let _e988 = dkUp_f((&param_63), (&param_64), (&param_65));
param_66 = 1.1f;
param_67 = 0.5f;
param_68 = _e974;
let _e996 = dkUp_f((&param_66), (&param_67), (&param_68));
phi_6829_ = ((_e934 + (((((((_e951 * _e950) * _e950) * _e701) * _e737) * _e721) * 0.5f) * exp(((-(_e959) * _e961) * 1.2f)))) + ((((((mix(vec3<f32>(1f, 0.9f, 0.7f), _e980, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e983) * _e985) * _e988) * 0.75f) * exp(((-(_e977) * _e977) * 3000f))) * _e996));
}
let _e1000 = phi_6829_;
return _e1000;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_472_: bool;
var phi_479_: bool;
var phi_486_: bool;
let _e442 = (*uv)[0u];
let _e443 = (_e442 < 0f);
phi_472_ = _e443;
if !(_e443) {
let _e445 = (*uv)[0u];
phi_472_ = (_e445 > 1f);
}
let _e448 = phi_472_;
phi_479_ = _e448;
if !(_e448) {
let _e451 = (*uv)[1u];
phi_479_ = (_e451 < 0f);
}
let _e454 = phi_479_;
phi_486_ = _e454;
if !(_e454) {
let _e457 = (*uv)[1u];
phi_486_ = (_e457 > 1f);
}
let _e460 = phi_486_;
if _e460 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e461 = (*uv);
let _e462 = textureSample(uMapT, uMapS, _e461);
return _e462;
}
fn dkRing_f(w: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, far: ptr<function, f32>, s: ptr<function, f32>) -> vec2<f32> {
let _e444 = (*w);
let _e445 = (*c_8);
let _e446 = (_e444 - _e445);
let _e448 = (length(_e446) + 0.001f);
let _e449 = (*far);
let _e450 = (_e448 - _e449);
let _e462 = (*s);
return ((((_e446 / vec2(_e448)) * cos((_e450 * 48f))) * exp((((_e450 * -30f) * (_e450 * 30f)) * 0.2f))) * _e462);
}
fn dkAir_f(o: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> f32 {
let _e443 = dkL;
let _e444 = (*o);
(*o) = (_e444 - _e443);
let _e446 = (*d_3);
let _e447 = length(_e446);
let _e448 = (*o);
let _e449 = (*d_3);
let _e451 = (dot(_e448, _e449) / _e447);
let _e452 = (*o);
let _e453 = (*o);
let _e459 = sqrt((max((dot(_e452, _e453) - (_e451 * _e451)), 0f) + 0.0012f));
let _e460 = (*t);
let _e464 = (*t);
return (atan2(((_e460 * _e447) * _e459), ((_e459 * _e459) + (((_e464 * _e447) + _e451) * _e451))) / _e459);
}
fn dkSeg_f(p_3: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> f32 {
let _e443 = (*b_2);
let _e444 = (*a_2);
let _e445 = (_e443 - _e444);
let _e446 = (*p_3);
let _e447 = (*a_2);
let _e449 = (*p_3);
let _e450 = (*a_2);
return length(((_e446 - _e447) - (_e445 * clamp((dot((_e449 - _e450), _e445) / dot(_e445, _e445)), 0f, 1f))));
}
fn dkBoat_f(q_3: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec4<f32> {
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var m_1: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
let _e458 = dkYaw;
let _e460 = ((0.31f * _e458) + 0.02f);
let _e462 = (*q_3)[0u];
let _e463 = (_e462 / _e460);
let _e464 = abs(_e463);
let _e471 = ((0.045f + ((((0.055f * _e463) * _e463) * _e463) * _e463)) - (0.012f * _e463));
let _e473 = (*q_3)[1u];
let _e476 = (*q_3)[1u];
let _e482 = (*q_3)[1u];
let _e485 = max(max((_e473 - _e471), (((_e464 - 0.84f) - (1.6f * min(_e476, 0.1f))) * _e460)), (-0.01f - _e482));
let _e487 = vec2<f32>((-0.215f * _e458), 0.4f);
let _e489 = vec2<f32>((-0.17f * _e458), 0.335f);
let _e492 = (*q_3);
param_69 = _e492;
param_70 = vec2<f32>((-0.205f * _e458), 0.04f);
param_71 = _e487;
let _e493 = dkSeg_f((&param_69), (&param_70), (&param_71));
let _e496 = (*q_3);
param_72 = _e496;
param_73 = _e487;
param_74 = (_e489 + vec2<f32>(0f, 0.06f));
let _e497 = dkSeg_f((&param_72), (&param_73), (&param_74));
let _e500 = (*q_3);
let _e503 = (_e500 - vec2<f32>((0.09f * _e458), 0.1f));
m_1 = _e503;
let _e510 = min((length((_e503 * vec2<f32>(1f, 0.62f))) - 0.045f), (length((_e503 + vec2<f32>(0.018f, -0.088f))) - 0.024f));
let _e513 = (*px);
let _e517 = (*q_3);
let _e518 = (_e489 - _e517);
let _e519 = dkLc;
let _e525 = (*q_3)[1u];
param_75 = 0.01f;
param_76 = 0.002f;
param_77 = abs(((_e525 - _e471) + 0.005f));
let _e529 = dkUp_f((&param_75), (&param_76), (&param_77));
param_78 = -0.012f;
param_79 = 0.004f;
param_80 = _e510;
let _e534 = dkUp_f((&param_78), (&param_79), (&param_80));
let _e537 = m_1[0u];
param_81 = 0f;
param_82 = 0.05f;
param_83 = -(_e537);
let _e539 = dkUp_f((&param_81), (&param_82), (&param_83));
let _e545 = (*q_3);
let _e552 = (*px);
let _e555 = clamp((0.5f - ((length(max((abs((_e545 - _e489)) - vec2<f32>(0.014f, 0.022f)), vec2<f32>(0f, 0f))) - 0.006f) / _e552)), 0f, 1f);
let _e556 = dkLc;
let _e560 = mix(((_e519 / vec3((0.6f + (60f * dot(_e518, _e518))))) * ((0.03f + ((0.4f * _e529) * step(_e464, 1f))) + (((0.6f * _e534) * _e539) * step(_e510, _e485)))), ((_e556 * 4f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e555));
return vec4<f32>(_e560.x, _e560.y, _e560.z, max(clamp((0.5f - (min(min(_e485, min((_e493 - 0.004f), (_e497 - 0.003f))), _e510) / _e513)), 0f, 1f), _e555));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e441 = (*a_3);
let _e442 = cos(_e441);
let _e443 = (*a_3);
let _e444 = sin(_e443);
return mat2x2<f32>(vec2<f32>(_e442, -(_e444)), vec2<f32>(_e444, _e442));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e441 = (*n_1);
return fract((sin((_e441 * 127.1f)) * 43758.547f));
}
fn dkIsle_f(q_4: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec4<f32> {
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
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var o_1: vec2<f32>;
var o_2: vec2<f32>;
var param_100: f32;
var sz: vec2<f32>;
var w_1: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var phi_3829_: bool;
var phi_6841_: f32;
var phi_6838_: vec3<f32>;
var phi_6835_: i32;
var phi_6839_: f32;
var phi_6836_: vec3<f32>;
var phi_6846_: f32;
var phi_6844_: vec3<f32>;
var phi_6842_: i32;
var phi_6845_: f32;
var phi_6843_: vec3<f32>;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: vec3<f32>;
var local_10: f32;
var local_11: vec3<f32>;
let _e467 = (*q_4)[1u];
if (_e467 > 0.75f) {
let _e470 = (*q_4)[0u];
let _e471 = (_e470 * 12f);
param_84 = (floor(_e471) + 5f);
let _e474 = hash11_f((&param_84));
let _e476 = fract((_e474 * 17.7f));
let _e477 = dkS;
let _e478 = dkH;
let _e481 = (*q_4)[1u];
let _e482 = (((_e477 + _e478) + 0.35f) - _e481);
let _e485 = (_e482 / (0.5f + (0.6f * _e476)));
let _e486 = clamp(_e485, 0f, 1f);
let _e506 = given.uTime;
let _e520 = (*px_1);
param_85 = 1f;
param_86 = 0.97f;
param_87 = _e485;
let _e524 = dkUp_f((&param_85), (&param_86), (&param_87));
let _e528 = (*q_4)[0u];
param_88 = 0.4f;
param_89 = 0.34f;
param_90 = abs(_e528);
let _e530 = dkUp_f((&param_88), (&param_89), (&param_90));
let _e534 = given.uOwn[6i];
param_91 = 0.2f;
param_92 = 0.6f;
param_93 = max(_e534, 0f);
let _e536 = dkUp_f((&param_91), (&param_92), (&param_93));
let _e539 = dkLc;
let _e540 = (vec3<f32>(0.035f, 0.032f, 0.02f) * _e539);
return vec4<f32>(_e540.x, _e540.y, _e540.z, ((((clamp((0.5f - ((((abs(((((fract(_e471) - 0.5f) + ((_e474 - 0.35f) * 0.5f)) + (((0.16f * sin(((_e482 * 8f) + (_e474 * 30f)))) + (0.08f * sin(((_e482 * 19f) + (_e474 * 50f))))) * _e486)) + ((0.08f * sin(((_e506 * 0.3f) + (_e474 * 9f)))) * _e486))) * 0.083333336f) - mix((0.009f * _e476), 0.001f, _e486)) - 0.001f) / _e520)), 0f, 1f) * _e524) * step(_e474, 0.62f)) * _e530) * (1f - _e536)));
}
let _e545 = (*q_4)[1u];
let _e547 = (*q_4)[1u];
let _e551 = ((0.07f * _e545) - (0.025f * sin((_e547 * 8f))));
let _e553 = (*q_4)[0u];
let _e558 = (*q_4)[1u];
let _e560 = ((abs(((_e553 - _e551) + 0.01f)) - 0.015f) + (0.014f * _e558));
let _e561 = (*px_1);
let _e565 = (*q_4)[1u];
let _e567 = (clamp((0.5f - (_e560 / _e561)), 0f, 1f) * step(_e565, 0.55f));
let _e568 = (*q_4)[0u];
param_94 = -0.004f;
param_95 = 0f;
param_96 = (_e560 + (0.2f * (_e551 - _e568)));
let _e572 = dkUp_f((&param_94), (&param_95), (&param_96));
let _e575 = dkLc;
let _e576 = (mix(vec3<f32>(0.05f, 0.04f, 0.03f), vec3<f32>(0.3f, 0.26f, 0.2f), vec3(_e572)) * _e575);
param_97 = 0.7f;
let _e577 = rot_f((&param_97));
let _e578 = (*q_4);
let _e579 = (_e577 * _e578);
let _e582 = given.uTime;
let _e584 = (*q_4)[1u];
param_98 = ((_e579 * 85f) + vec2((0.2f * sin(((_e582 * 0.5f) + (_e584 * 8f))))));
let _e591 = noise_f((&param_98));
param_99 = ((_e579 * 31f) + vec2<f32>(9f, 9f));
let _e594 = noise_f((&param_99));
let _e595 = (*q_4)[1u];
let _e596 = (_e595 > 0.22f);
phi_3829_ = _e596;
if _e596 {
let _e597 = (*q_4)[0u];
phi_3829_ = (abs(_e597) < 0.4f);
}
let _e601 = phi_3829_;
phi_6839_ = _e567;
phi_6836_ = _e576;
if _e601 {
phi_6841_ = _e567;
phi_6838_ = _e576;
phi_6835_ = 0i;
loop {
let _e603 = phi_6841_;
let _e605 = phi_6838_;
let _e607 = phi_6835_;
local_6 = _e603;
local_7 = _e605;
if (_e607 < 9i) {
let _e609 = f32(_e607);
let _e613 = fract(((_e609 * 0.618f) + 0.3f));
let _e615 = fract((_e613 * 7.31f));
let _e616 = (*q_4);
let _e628 = (_e616 - vec2<f32>(((((_e613 - 0.5f) * 0.4f) * (1.1f - (_e609 * 0.0625f))) + 0.03f), ((0.64f - (_e609 * 0.035f)) + (0.06f * _e615))));
o_1 = _e628;
let _e630 = (0.06f + (0.035f * _e615));
let _e637 = (_e591 - 0.5f);
let _e640 = (*px_1);
let _e644 = clamp((0.5f - ((((length((_e628 * vec2<f32>(0.8f, 1.25f))) - _e630) + (0.06f * (_e594 - 0.4f))) + (0.07f * _e637)) / (_e640 + 0.003f))), 0f, 1f);
let _e646 = o_1[1u];
let _e651 = o_1[0u];
let _e660 = (clamp((((0.45f + ((0.5f * _e646) / _e630)) - ((0.2f * _e651) / _e630)) + (0.9f * _e637)), 0f, 1f) * (1f - (_e609 * 0.06875f)));
let _e664 = dkLc;
let _e667 = given.uPhrase;
let _e670 = given.uEnergy;
local_4 = max(_e603, _e644);
local_5 = mix(_e605, ((mix(vec3<f32>(0.006f, 0.02f, 0.008f), vec3<f32>(0.5f, 0.66f, 0.2f), vec3((_e660 * _e660))) * _e664) * (1.3f + ((1.6f * _e667) * (0.4f + _e670)))), vec3(_e644));
continue;
} else {
break;
}
continuing {
let _e800 = local_4;
phi_6841_ = _e800;
let _e803 = local_5;
phi_6838_ = _e803;
phi_6835_ = (_e607 + 1i);
}
}
let _e807 = local_6;
phi_6839_ = _e807;
let _e810 = local_7;
phi_6836_ = _e810;
}
let _e680 = phi_6839_;
let _e682 = phi_6836_;
let _e683 = (*q_4)[1u];
let _e684 = (*q_4)[0u];
let _e685 = (*q_4)[0u];
let _e693 = (*px_1);
let _e696 = clamp((0.5f - (((_e683 - (0.1f * (1f - ((_e684 * _e685) * 5f)))) - (0.02f * _e594)) / _e693)), 0f, 1f);
let _e697 = dkStone;
let _e698 = dkLc;
let _e705 = mix(_e682, ((_e697 * _e698) * (0.04f + ((0.2f * _e594) * _e591))), vec3(_e696));
let _e706 = max(_e680, _e696);
let _e707 = (*q_4)[1u];
phi_6845_ = _e706;
phi_6843_ = _e705;
if (_e707 < 0.3f) {
phi_6846_ = _e706;
phi_6844_ = _e705;
phi_6842_ = 0i;
loop {
let _e710 = phi_6846_;
let _e712 = phi_6844_;
let _e714 = phi_6842_;
local_10 = _e710;
local_11 = _e712;
if (_e714 < 10i) {
let _e716 = f32(_e714);
let _e719 = fract((_e716 * 0.414f));
let _e721 = fract((_e719 * 23.7f));
let _e722 = (*q_4);
o_2 = (_e722 - vec2<f32>(((fract((_e716 * 0.618f)) - 0.5f) * (0.35f + (_e716 * 0.06111111f))), ((0.13f - (_e716 * 0.015555556f)) + (0.03f * _e719))));
param_100 = ((0.5f - _e721) * 1.3f);
let _e737 = rot_f((&param_100));
let _e738 = o_2;
let _e739 = (_e738 * _e737);
o_2 = _e739;
let _e744 = vec2<f32>((0.055f + (0.05f * _e719)), (0.035f + (0.03f * _e721)));
sz = _e744;
w_1 = ((abs(_e739) - _e744) + vec2((0.012f * (_e594 - 0.5f))));
let _e752 = w_1[0u];
let _e754 = w_1[1u];
let _e756 = (*px_1);
let _e759 = clamp((0.5f - (max(_e752, _e754) / _e756)), 0f, 1f);
let _e761 = o_2[1u];
let _e763 = sz[1u];
let _e766 = o_2[0u];
let _e769 = sz[0u];
param_101 = 0.3f;
param_102 = 0.7f;
param_103 = ((_e761 / _e763) + ((0.2f * _e766) / _e769));
let _e772 = dkUp_f((&param_101), (&param_102), (&param_103));
let _e773 = dkStone;
let _e774 = dkLc;
local_8 = max(_e710, _e759);
local_9 = mix(_e712, ((((_e773 * _e774) * (0.05f + (0.75f * _e772))) * (0.5f + (0.8f * _e591))) * (1.1f - (_e716 * 0.055555556f))), vec3(_e759));
continue;
} else {
break;
}
continuing {
let _e813 = local_8;
phi_6846_ = _e813;
let _e816 = local_9;
phi_6844_ = _e816;
phi_6842_ = (_e714 + 1i);
}
}
let _e820 = local_10;
phi_6845_ = _e820;
let _e823 = local_11;
phi_6843_ = _e823;
}
let _e790 = phi_6845_;
let _e792 = phi_6843_;
return vec4<f32>(_e792.x, _e792.y, _e792.z, _e790);
}
fn dkShaft_f(o_3: ptr<function, vec3<f32>>, d_4: ptr<function, vec3<f32>>, far_1: ptr<function, f32>) -> f32 {
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
let _e451 = (*o_3);
let _e452 = dkB;
let _e457 = (_e451 - vec3<f32>(_e452.x, _e452.y, 0f).xzy);
let _e458 = (*d_4);
let _e460 = dkS;
let _e461 = dkH;
let _e462 = (_e460 + _e461);
let _e463 = (*d_4);
let _e464 = dot(_e463, vec3<f32>(-0.158f, -0.987f, 0f));
let _e465 = (*d_4);
let _e466 = (*d_4);
let _e470 = max((dot(_e465, _e466) - (_e464 * _e464)), 0.001f);
let _e473 = (*d_4);
let _e476 = (((_e464 * dot(_e457, vec3<f32>(-0.158f, -0.987f, 0f))) - dot(_e473, _e457)) / _e470);
let _e479 = (dot(_e457, cross(_e458, vec3<f32>(-0.158f, -0.987f, 0f))) / sqrt(_e470));
let _e480 = (_e479 * 2.9411764f);
let _e482 = (*o_3)[1u];
let _e484 = (*d_4)[1u];
let _e486 = (_e482 + (_e484 * _e476));
if ((abs(_e480) >= 1f) || (_e476 < 0f)) {
return 0f;
}
let _e492 = (1f - (_e480 * _e480));
let _e495 = (0.34f * sqrt((_e492 / _e470)));
let _e498 = given.uTime;
param_104 = vec2<f32>(((_e479 * 14.705882f) + (0.3f * sin((_e498 * 0.05f)))), (3f * sin((_e498 * 0.011f))));
let _e507 = noise_f((&param_104));
param_105 = vec2<f32>((_e479 * 55.88235f), (4f + sin((_e498 * 0.02f))));
let _e515 = noise_f((&param_105));
param_106 = -0.12f;
param_107 = 0.12f;
param_108 = _e486;
let _e520 = dkUp_f((&param_106), (&param_107), (&param_108));
param_109 = (_e462 + 0.02f);
param_110 = (_e462 - 0.15f);
param_111 = _e486;
let _e528 = dkUp_f((&param_109), (&param_110), (&param_111));
let _e530 = (*far_1);
return ((((((_e492 * ((0.45f + (0.8f * _e507)) + (0.35f * _e515))) * _e495) * _e520) * (0.55f + ((0.45f * _e486) / _e462))) * _e528) * clamp(((((_e530 - _e476) / (_e495 + 0.001f)) * 0.5f) + 0.5f), 0f, 1f));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e441 = (*p_4);
(*p_4) = fract((_e441 * 0.1031f));
let _e444 = (*p_4);
let _e445 = (*p_4);
let _e449 = (*p_4);
(*p_4) = (_e449 + vec3(dot(_e444, (_e445.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e453 = (*p_4)[0u];
let _e455 = (*p_4)[1u];
let _e458 = (*p_4)[2u];
return fract(((_e453 + _e455) * _e458));
}
fn noise_ff(p_5: ptr<function, vec3<f32>>) -> f32 {
var f_2: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
let _e450 = (*p_5);
let _e451 = floor(_e450);
let _e452 = (*p_5);
let _e453 = fract(_e452);
f_2 = ((_e453 * _e453) * (vec3<f32>(3f, 3f, 3f) - (_e453 * 2f)));
param_112 = _e451;
let _e458 = hash31_f((&param_112));
param_113 = (_e451 + vec3<f32>(1f, 0f, 0f));
let _e460 = hash31_f((&param_113));
let _e462 = f_2[0u];
param_114 = (_e451 + vec3<f32>(0f, 1f, 0f));
let _e465 = hash31_f((&param_114));
param_115 = (_e451 + vec3<f32>(1f, 1f, 0f));
let _e467 = hash31_f((&param_115));
let _e468 = f_2[0u];
let _e471 = f_2[1u];
param_116 = (_e451 + vec3<f32>(0f, 0f, 1f));
let _e474 = hash31_f((&param_116));
param_117 = (_e451 + vec3<f32>(1f, 0f, 1f));
let _e476 = hash31_f((&param_117));
let _e477 = f_2[0u];
param_118 = (_e451 + vec3<f32>(0f, 1f, 1f));
let _e480 = hash31_f((&param_118));
param_119 = (_e451 + vec3<f32>(1f, 1f, 1f));
let _e482 = hash31_f((&param_119));
let _e483 = f_2[0u];
let _e485 = f_2[1u];
let _e488 = f_2[2u];
return mix(mix(mix(_e458, _e460, _e462), mix(_e465, _e467, _e468), _e471), mix(mix(_e474, _e476, _e477), mix(_e480, _e482, _e483), _e485), _e488);
}
fn dkOut_f(u: ptr<function, f32>, du: ptr<function, f32>, y: ptr<function, f32>, dy: ptr<function, f32>, w_2: ptr<function, f32>, h_1: ptr<function, f32>) -> f32 {
let _e446 = (*w_2);
let _e447 = (*u);
(*u) = (_e447 / _e446);
let _e449 = (*w_2);
let _e450 = (*du);
(*du) = (_e450 / _e449);
let _e452 = (*h_1);
let _e453 = (*y);
(*y) = (_e453 / _e452);
let _e455 = (*h_1);
let _e456 = (*dy);
(*dy) = (_e456 / _e455);
let _e458 = (*du);
let _e459 = (*du);
let _e461 = (*dy);
let _e462 = (*dy);
let _e465 = (((_e458 * _e459) + (_e461 * _e462)) + 0.000001f);
let _e466 = (*u);
let _e467 = (*du);
let _e469 = (*y);
let _e470 = (*dy);
let _e472 = ((_e466 * _e467) + (_e469 * _e470));
let _e474 = (*u);
let _e475 = (*u);
let _e477 = (*y);
let _e478 = (*y);
return ((sqrt(max(((_e472 * _e472) - (_e465 * (((_e474 * _e475) + (_e477 * _e478)) - 1f))), 0f)) - _e472) / _e465);
}
fn dkIn_f(u_1: ptr<function, f32>, y_1: ptr<function, f32>, w_3: ptr<function, f32>) -> f32 {
let _e443 = (*w_3);
let _e444 = dkH;
let _e445 = (*w_3);
let _e448 = vec2<f32>(_e443, ((_e444 * _e445) * 2f));
let _e449 = (*u_1);
let _e450 = (*y_1);
let _e452 = (vec2<f32>(_e449, _e450) / _e448);
return ((0.5f * (dot(_e452, _e452) - 1f)) / max(length((_e452 / _e448)), 0.1f));
}
fn dkWalk_f(o_4: ptr<function, vec3<f32>>, d_5: ptr<function, vec3<f32>>, far_2: ptr<function, f32>, trav: ptr<function, f32>) -> f32 {
var dx: vec2<f32>;
var param_120: vec2<f32>;
var st: vec2<f32>;
var tn_1: vec2<f32>;
var dl_1: vec2<f32>;
var P_2: vec3<f32>;
var c_9: vec4<f32>;
var param_121: vec2<f32>;
var bq: vec2<f32>;
var e: vec2<f32>;
var w_4: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var q_5: vec2<f32>;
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
var param_137: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var Q: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var phi_6644_: f32;
var phi_6595_: i32;
var phi_6596_: f32;
var phi_6738_: f32;
var phi_6598_: f32;
var phi_6597_: f32;
var phi_1510_: bool;
var phi_1590_: bool;
var phi_1596_: bool;
var phi_1606_: bool;
var phi_1615_: bool;
var phi_6739_: f32;
var phi_6731_: f32;
var phi_6633_: f32;
var phi_6624_: f32;
var phi_6623_: f32;
var phi_1708_: bool;
var phi_1715_: bool;
var phi_6629_: f32;
var phi_1789_: bool;
var phi_1797_: bool;
var phi_1817_: bool;
var phi_6673_: f32;
var phi_1964_: bool;
var phi_6693_: bool;
var phi_6724_: vec3<f32>;
var phi_2050_: bool;
var phi_2051_: bool;
var phi_6694_: vec3<f32>;
var phi_6701_: f32;
var phi_6702_: f32;
var phi_6706_: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: f32;
let _e487 = (*d_5);
param_120 = _e487.xz;
let _e489 = dkOff_f((&param_120));
dx = _e489;
let _e490 = (vec2<f32>(1f, 1f) / _e489);
let _e491 = sign(_e489);
st = _e491;
let _e492 = (*o_4);
let _e497 = (*o_4);
tn_1 = (((floor(_e492.xz) + step(vec2<f32>(0f, 0f), _e491)) - _e497.xz) * _e490);
let _e501 = abs(_e490);
dl_1 = _e501;
let _e502 = dot(_e489, _e489);
dkCov = 1f;
phi_6644_ = 0f;
phi_6595_ = 0i;
loop {
let _e504 = phi_6644_;
let _e506 = phi_6595_;
local_12 = _e504;
local_13 = _e504;
if (_e506 < 10i) {
let _e509 = tn_1[0u];
let _e511 = tn_1[1u];
let _e512 = (_e509 < _e511);
if _e512 {
let _e513 = tn_1[0u];
phi_6596_ = _e513;
} else {
let _e514 = tn_1[1u];
phi_6596_ = _e514;
}
let _e516 = phi_6596_;
let _e517 = (*o_4);
let _e518 = (*d_5);
let _e520 = (_e517 + (_e518 * _e516));
P_2 = _e520;
let _e523 = floor((_e520.xz + vec2<f32>(0.5f, 0.5f)));
param_121 = _e523;
let _e524 = dkNode_f((&param_121));
c_9 = _e524;
let _e525 = (*o_4);
let _e528 = (_e525.xz - _e524.xy);
let _e531 = (-(dot(_e528, _e489)) / _e502);
let _e534 = length((_e528 + (_e489 * _e531)));
let _e536 = c_9[2u];
bq = vec2<f32>(-1000f, 1000f);
let _e539 = given.uOwn[6i];
let _e540 = (_e539 < 0f);
local_14 = _e516;
phi_6738_ = 1f;
phi_6598_ = _e536;
phi_6597_ = _e534;
if _e540 {
e = ((_e501 * _e536) * 0.9f);
w_4 = (-(_e528) * _e490);
let _e549 = (_e536 * (1f + (0.28f * max(-(_e539), 0f))));
let _e551 = w_4[0u];
let _e553 = e[0u];
let _e556 = w_4[1u];
let _e558 = e[1u];
let _e561 = w_4[0u];
let _e562 = e[0u];
let _e564 = w_4[1u];
let _e565 = e[1u];
bq = vec2<f32>(max((_e551 - _e553), (_e556 - _e558)), min((_e561 + _e562), (_e564 + _e565)));
let _e570 = bq[0u];
let _e571 = w_4[0u];
let _e572 = e[0u];
let _e576 = c_9[2u];
let _e579 = dx[0u];
let _e582 = dx[1u];
phi_6738_ = select(3f, 2f, (_e570 > (_e571 - _e572)));
phi_6598_ = _e549;
phi_6597_ = (_e534 + max((_e549 - (((_e576 * 0.9f) * (abs(_e579) + abs(_e582))) * inverseSqrt(_e502))), 0f));
}
let _e592 = phi_6738_;
let _e594 = phi_6598_;
let _e596 = phi_6597_;
let _e597 = (_e594 * 1.3f);
let _e600 = ((_e596 < _e597) && (_e531 > 0f));
phi_1510_ = _e600;
if _e600 {
let _e602 = c_9[3u];
phi_1510_ = (_e602 > 0f);
}
let _e605 = phi_1510_;
if _e605 {
let _e606 = dkPx;
let _e607 = (*trav);
let _e609 = (_e606 * (_e531 + _e607));
let _e612 = (_e596 * _e596);
let _e616 = sqrt((max(((_e594 * _e594) - _e612), 0f) / _e502));
let _e617 = (_e531 - _e616);
let _e619 = (*o_4)[1u];
let _e621 = (*d_5)[1u];
let _e623 = (_e619 + (_e621 * _e617));
dkId = _e523;
dkMat = 0f;
dkPast = (_e531 + 0.001f);
let _e629 = sqrt((max(((_e597 * _e597) - _e612), 0f) / _e502));
let _e630 = (_e531 - _e629);
let _e631 = (*o_4)[1u];
let _e632 = (*d_5)[1u];
let _e634 = (_e631 + (_e632 * _e630));
let _e635 = dkS;
let _e636 = (_e635 - 0.09f);
let _e638 = c_9[3u];
let _e639 = (_e638 > 1f);
phi_1590_ = _e639;
if _e639 {
let _e640 = dkS;
phi_1590_ = (_e634 < (_e640 + 0.02f));
}
let _e644 = phi_1590_;
phi_1596_ = _e644;
if _e644 {
let _e645 = (*d_5)[1u];
phi_1596_ = (_e645 > 0f);
}
let _e648 = phi_1596_;
phi_1606_ = _e648;
if _e648 {
phi_1606_ = ((_e596 > _e594) || (_e623 > _e636));
}
let _e653 = phi_1606_;
let _e655 = (_e653 && (_e630 > 0f));
phi_1615_ = _e655;
if _e655 {
phi_1615_ = (_e539 >= 0f);
}
let _e658 = phi_1615_;
if _e658 {
if (_e634 > _e636) {
let _e661 = (_e528 + (_e489 * _e630));
dkN = (vec3<f32>(_e661.x, _e661.y, 0f).xzy / vec3(_e597));
dkCov = clamp((((_e597 - _e596) / (_e609 * 1.6f)) + 0.5f), 0f, 1f);
return _e630;
}
let _e673 = (*o_4)[1u];
let _e675 = (*d_5)[1u];
let _e676 = ((_e636 - _e673) / _e675);
if (_e676 < (_e531 + _e629)) {
dkN = vec3<f32>(0f, -1f, 0f);
return _e676;
}
}
phi_6731_ = _e592;
phi_6633_ = _e616;
phi_6624_ = _e623;
phi_6623_ = _e617;
if _e540 {
let _e680 = bq[0u];
phi_6739_ = _e592;
if (_e680 < _e617) {
phi_6739_ = 0f;
}
let _e683 = phi_6739_;
let _e684 = bq[0u];
let _e685 = max(_e617, _e684);
let _e688 = (*o_4)[1u];
let _e689 = (*d_5)[1u];
phi_6731_ = _e683;
phi_6633_ = max((_e531 - _e685), 0f);
phi_6624_ = (_e688 + (_e689 * _e685));
phi_6623_ = _e685;
}
let _e693 = phi_6731_;
let _e695 = phi_6633_;
let _e697 = phi_6624_;
let _e699 = phi_6623_;
let _e704 = (*far_2);
let _e706 = (((_e596 < (_e594 + (_e609 * 0.8f))) && (_e699 > 0f)) && (_e699 < _e704));
phi_1708_ = _e706;
if _e706 {
let _e707 = dkS;
phi_1708_ = (_e697 < (_e707 + 0.01f));
}
let _e711 = phi_1708_;
phi_1715_ = _e711;
if _e711 {
let _e712 = c_9[3u];
phi_1715_ = (_e697 < _e712);
}
let _e715 = phi_1715_;
if _e715 {
let _e717 = (_e528 + (_e489 * _e699));
dkN = vec3<f32>(_e717.x, _e717.y, 0f).xzy;
let _e722 = dkN;
let _e725 = dkN;
dkN = (_e725 / vec3(max(length(_e722), 0.0001f)));
if (_e693 > 2.5f) {
let _e730 = st[1u];
dkN = vec3<f32>(0f, 0f, -(_e730));
} else {
if (_e693 > 1.5f) {
let _e735 = st[0u];
dkN = vec3<f32>(-(_e735), 0f, 0f);
}
}
dkCov = clamp((((_e594 - _e596) / (_e609 * 1.6f)) + 0.5f), 0f, 1f);
return _e699;
}
let _e743 = (*d_5)[1u];
if (_e743 < 0f) {
let _e745 = c_9[3u];
let _e746 = (*o_4)[1u];
let _e748 = (*d_5)[1u];
phi_6629_ = ((_e745 - _e746) / _e748);
} else {
phi_6629_ = -1f;
}
let _e751 = phi_6629_;
let _e752 = c_9[3u];
let _e753 = (_e752 < 1f);
phi_1789_ = _e753;
if _e753 {
phi_1789_ = (_e751 > (_e531 - _e695));
}
let _e757 = phi_1789_;
phi_1797_ = _e757;
if _e757 {
phi_1797_ = (_e751 < (_e531 + _e695));
}
let _e761 = phi_1797_;
let _e762 = (*far_2);
if (_e761 && (_e751 < _e762)) {
dkN = vec3<f32>(0f, 1f, 0f);
return _e751;
}
}
let _e765 = (*far_2);
let _e766 = (_e504 > _e765);
phi_1817_ = _e766;
if !(_e766) {
let _e768 = (*trav);
phi_1817_ = ((_e768 > 0f) && (_e506 > 6i));
}
let _e773 = phi_1817_;
if _e773 {
break;
}
let _e775 = P_2[1u];
let _e776 = dkS;
if (_e775 > _e776) {
if _e512 {
let _e779 = P_2[2u];
phi_6673_ = _e779;
} else {
let _e781 = P_2[0u];
phi_6673_ = _e781;
}
let _e783 = phi_6673_;
let _e785 = (fract(_e783) - 0.5f);
let _e787 = (*o_4)[1u];
let _e788 = dkS;
let _e789 = (_e787 - _e788);
let _e790 = P_2[1u];
let _e791 = dkS;
let _e792 = (_e790 - _e791);
let _e793 = dkPx;
let _e794 = (*trav);
let _e797 = ((_e793 * (_e516 + _e794)) + 0.00001f);
let _e798 = (*o_4);
let _e800 = (*d_5);
let _e807 = (floor((_e798.xz + ((_e800.xz * 0.5f) * (_e504 + _e516)))) + vec2<f32>(0.5f, 0.5f));
param_122 = _e785;
param_123 = _e792;
param_124 = 0.5f;
let _e808 = dkIn_f((&param_122), (&param_123), (&param_124));
if (_e808 > 0f) {
let _e810 = (*o_4);
q_5 = (_e810.xz - _e807);
let _e814 = q_5[0u];
param_125 = _e814;
let _e816 = (*d_5)[0u];
param_126 = _e816;
param_127 = _e789;
let _e818 = (*d_5)[1u];
param_128 = _e818;
param_129 = 0.5f;
let _e819 = dkH;
param_130 = _e819;
let _e820 = dkOut_f((&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130));
let _e822 = q_5[1u];
param_131 = _e822;
let _e824 = (*d_5)[2u];
param_132 = _e824;
param_133 = _e789;
let _e825 = (*d_5)[1u];
param_134 = _e825;
param_135 = 0.5f;
let _e826 = dkH;
param_136 = _e826;
let _e827 = dkOut_f((&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
phi_6693_ = false;
if (_e539 > 0f) {
let _e829 = (*o_4);
let _e830 = (*d_5);
let _e831 = max(_e820, _e827);
let _e834 = (_e829 + (_e830 * clamp(_e831, _e504, _e516)));
param_137 = (_e834 * 2.6f);
let _e836 = noise_ff((&param_137));
param_138 = (_e834.xz * 9f);
let _e840 = noise_f((&param_138));
let _e846 = (((_e836 * 0.75f) + (0.25f * _e840)) < ((max(_e539, 0f) * 2.6f) - 0.3f));
phi_1964_ = _e846;
if !(_e846) {
phi_1964_ = (_e831 < (_e504 - 0.001f));
}
let _e851 = phi_1964_;
phi_6693_ = _e851;
}
let _e853 = phi_6693_;
if !(_e853) {
let _e856 = clamp(max(_e820, _e827), _e504, _e516);
let _e857 = (*o_4);
let _e858 = (*d_5);
let _e860 = (_e857 + (_e858 * _e856));
P_2 = _e860;
let _e863 = dkH;
q_5 = ((_e860.xz - _e807) * (-4f * _e863));
let _e866 = dkS;
let _e867 = P_2[1u];
let _e869 = dkH;
let _e870 = ((_e866 - _e867) / _e869);
if (_e820 > _e827) {
let _e872 = q_5[0u];
phi_6724_ = vec3<f32>(_e872, _e870, 0f);
} else {
let _e874 = q_5[1u];
phi_6724_ = vec3<f32>(0f, _e870, _e874);
}
let _e877 = phi_6724_;
dkN = normalize(_e877);
dkMat = 2f;
return _e856;
}
}
let _e879 = (_e539 > 0f);
phi_2051_ = _e879;
if _e879 {
let _e880 = dkH;
let _e882 = (_e792 > (_e880 + 0.12f));
phi_2050_ = _e882;
if !(_e882) {
let _e884 = P_2;
param_139 = (floor((_e884.xz + select(vec2<f32>(0f, 0.5f), vec2<f32>(0.5f, 0f), vec2(_e512)))) + vec2(select(8.7f, 3.3f, _e512)));
let _e893 = hash21_f((&param_139));
phi_2050_ = (_e893 < ((max(_e539, 0f) * 1.8f) - 0.8f));
}
let _e899 = phi_2050_;
phi_2051_ = _e899;
}
let _e901 = phi_2051_;
if _e901 {
if _e512 {
let _e903 = dl_1[0u];
let _e904 = tn_1[0u];
tn_1[0u] = (_e904 + _e903);
} else {
let _e907 = dl_1[1u];
let _e908 = tn_1[1u];
tn_1[1u] = (_e908 + _e907);
}
continue;
}
param_140 = _e785;
param_141 = _e792;
param_142 = 0.43f;
let _e910 = dkIn_f((&param_140), (&param_141), (&param_142));
let _e912 = ((_e910 / _e797) + 0.5f);
if _e512 {
let _e914 = st[0u];
phi_6694_ = vec3<f32>(-(_e914), 0f, 0f);
} else {
let _e918 = st[1u];
phi_6694_ = vec3<f32>(0f, 0f, -(_e918));
}
let _e922 = phi_6694_;
dkMat = 1f;
dkN = _e922;
dkPast = (_e516 + 0.001f);
if (_e912 >= 1f) {
return _e516;
}
if _e512 {
let _e926 = dl_1[0u];
phi_6701_ = _e926;
} else {
let _e928 = dl_1[1u];
phi_6701_ = _e928;
}
let _e930 = phi_6701_;
let _e932 = (_e516 + (0.11f * _e930));
let _e933 = (*o_4);
let _e934 = (*d_5);
Q = (_e933 + (_e934 * _e932));
if _e512 {
let _e938 = Q[2u];
phi_6702_ = _e938;
} else {
let _e940 = Q[0u];
phi_6702_ = _e940;
}
let _e942 = phi_6702_;
let _e944 = (fract(_e942) - 0.5f);
let _e946 = Q[1u];
let _e947 = dkS;
param_143 = _e944;
param_144 = (_e946 - _e947);
param_145 = 0.43f;
let _e949 = dkIn_f((&param_143), (&param_144), (&param_145));
let _e951 = ((_e949 / _e797) + 0.5f);
if (_e951 > 0f) {
let _e954 = (_e932 - _e516);
let _e955 = max(_e954, 0.0001f);
let _e957 = dkH;
param_146 = _e785;
param_147 = ((_e944 - _e785) / _e955);
param_148 = _e792;
let _e960 = (*d_5)[1u];
param_149 = _e960;
param_150 = 0.43f;
param_151 = (0.86f * _e957);
let _e961 = dkOut_f((&param_146), (&param_147), (&param_148), (&param_149), (&param_150), (&param_151));
let _e962 = clamp(_e961, 0f, _e954);
let _e963 = dkH;
let _e967 = ((-2f * _e963) * mix(_e785, _e944, (_e962 / _e955)));
let _e969 = (*d_5)[1u];
let _e971 = ((-0.001f - _e792) - (_e969 * _e962));
if _e512 {
phi_6706_ = vec3<f32>(0f, _e971, _e967);
} else {
phi_6706_ = vec3<f32>(_e967, _e971, 0f);
}
let _e975 = phi_6706_;
let _e977 = clamp(_e912, 0f, 1f);
dkN = normalize(mix(normalize(_e975), _e922, vec3(_e977)));
dkCov = clamp(_e951, 0f, 1f);
dkPast = (_e932 + 0.001f);
return (_e516 + (_e962 * (1f - _e977)));
}
if (_e912 > 0f) {
dkCov = _e912;
return _e516;
}
}
if _e512 {
let _e988 = dl_1[0u];
let _e989 = tn_1[0u];
tn_1[0u] = (_e989 + _e988);
} else {
let _e992 = dl_1[1u];
let _e993 = tn_1[1u];
tn_1[1u] = (_e993 + _e992);
}
continue;
} else {
break;
}
continuing {
let _e1007 = local_14;
phi_6644_ = _e1007;
phi_6595_ = (_e506 + 1i);
}
}
let _e996 = (*far_2);
let _e998 = local_12;
dkMat = select(4f, 3f, (_e998 > _e996));
let _e1001 = (*far_2);
let _e1003 = local_13;
return min(_e1003, _e1001);
}
fn dkAt_f(x_2: ptr<function, f32>, z_1: ptr<function, f32>) -> vec2<f32> {
let _e442 = dkHome;
let _e443 = (*x_2);
let _e444 = dkRt;
let _e447 = (*z_1);
let _e448 = dkFw;
return ((_e442 + (_e444 * _e443)) + (_e448 * _e447));
}
fn dkWay_f(q_6: ptr<function, f32>, lo: ptr<function, vec3<f32>>, at: ptr<function, vec3<f32>>, hi: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e444 = (*at);
let _e445 = (*q_6);
let _e447 = (*hi);
let _e448 = (*lo);
let _e451 = (*q_6);
return mix(_e444, select(_e448, _e447, vec3((_e445 > 0f))), vec3(abs(_e451)));
}
fn dkSet_f() {
var param_152: f32;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: f32;
var param_177: f32;
var lv: array<f32, 5>;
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
var phi_6589_: vec2<f32>;
var phi_6590_: vec2<f32>;
var phi_6591_: vec3<f32>;
var phi_6592_: i32;
let _e478 = given.uVar;
let _e479 = (_e478 > 0.5f);
let _e481 = given.uTime;
let _e484 = given.uOwn[4i];
let _e488 = given.uOwn[5i];
let _e489 = max(_e488, 0f);
let _e491 = (select(0.45f, -0.36f, _e479) * (1f - _e489));
dkBo = !(_e479);
let _e495 = given.uRes[1u];
dkPx = (1f / _e495);
let _e498 = given.uHits;
dkAge = (1f - _e498);
dkRt = vec2<f32>(cos(_e491), -(sin(_e491)));
let _e505 = dkRt[1u];
let _e508 = dkRt[0u];
dkFw = vec2<f32>(-(_e505), _e508);
if _e479 {
let _e510 = dkRt;
let _e512 = dkFw;
phi_6589_ = ((_e510 * 0.47f) + (_e512 * 0.8f));
} else {
let _e515 = dkRt;
let _e517 = dkFw;
phi_6589_ = ((_e515 * -0.385f) + (_e517 * 0.6f));
}
let _e521 = phi_6589_;
dkHome = -(_e521);
let _e523 = dkHome;
dkHome = mix(_e523, vec2<f32>(-0.5f, -0.62f), vec2(_e489));
dkS = (select(1.22f, 1.15f, _e479) * (1f + (select(0.45f, 0.75f, (_e484 > 0f)) * _e484)));
dkH = (0.5f * (1f + (0.35f * _e484)));
let _e537 = given.uOwn[1i];
dkGirth = (1f + (select(0.55f, 0.75f, (_e537 > 0f)) * _e537));
let _e543 = given.uLow;
let _e547 = given.uMid;
dkChop = ((0.016f + (0.012f * _e543)) + (0.01f * _e547));
let _e551 = given.uDrone;
let _e556 = given.uSpace;
let _e562 = given.uOwn[0i];
dkFog = (((0.3f * (1f - (0.4f * _e551))) / (0.75f + (0.5f * _e556))) * exp2((select(2f, 0.9f, (_e562 > 0f)) * _e562)));
dkReach = mix(0.9f, 0.35f, clamp(-(_e562), 0f, 1f));
dkMist = (vec3<f32>(0.0012f, 0.0024f, 0.0026f) + (vec3<f32>(0.1f, 0.16f, 0.17f) * (select(0f, 0.02f, _e479) + max(_e562, 0f))));
let _e578 = given.uOwn[2i];
param_152 = _e578;
param_153 = vec3<f32>(0.95f, 0.97f, 0.92f);
param_154 = vec3<f32>(0.5f, 0.46f, 0.38f);
param_155 = vec3<f32>(0.62f, 0.23f, 0.14f);
let _e579 = dkWay_f((&param_152), (&param_153), (&param_154), (&param_155));
dkStone = _e579;
param_156 = _e578;
param_157 = vec3<f32>(0.03f, 0.3f, 0.42f);
param_158 = vec3<f32>(0.07f, 0.17f, 0.11f);
param_159 = vec3<f32>(0.2f, 0.06f, 0.05f);
let _e580 = dkWay_f((&param_156), (&param_157), (&param_158), (&param_159));
dkMurk = (_e580 * 2.2f);
let _e583 = given.uLoop;
dkYaw = cos(((0.35f * sin((6.2831855f * _e583))) + 0.5f));
if _e479 {
let _e590 = max(-(_e488), 0f);
param_160 = mix((0.45f - (0.2f * _e590)), 0f, _e489);
param_161 = (2.75f - (0.6f * _e590));
let _e596 = dkAt_f((&param_160), (&param_161));
phi_6590_ = (floor(_e596) + vec2<f32>(0.5f, 0.5f));
} else {
let _e600 = max(-(_e488), 0f);
let _e608 = given.uPhrase;
param_162 = ((mix(0.57f, 0f, max(_e489, _e600)) + (0.1f * sin((_e481 * 0.027f)))) + ((0.22f * _e608) * sin((_e481 * 0.09f))));
param_163 = (mix(2.55f, 2.1f, _e600) + (0.12f * sin(((_e481 * 0.021f) + 2f))));
let _e620 = dkAt_f((&param_162), (&param_163));
phi_6590_ = _e620;
}
let _e622 = phi_6590_;
dkB = _e622;
if _e479 {
let _e623 = dkB;
phi_6591_ = vec3<f32>(_e623.x, _e623.y, 0.42f).xzy;
} else {
let _e628 = dkB;
let _e629 = dkYaw;
let _e631 = dkRt;
let _e633 = (_e628 - (_e631 * (0.17f * _e629)));
phi_6591_ = vec3<f32>(_e633.x, _e633.y, 0.335f).xzy;
}
let _e639 = phi_6591_;
dkL = _e639;
let _e644 = given.uOwn[3i];
param_164 = _e644;
param_165 = vec3<f32>(0.34f, 0.6f, 1f);
param_166 = select(vec3<f32>(1f, 0.5f, 0.17f), vec3<f32>(0.86f, 0.92f, 0.72f), vec3(_e479));
param_167 = vec3<f32>(1f, 0.3f, 0.07f);
let _e645 = dkWay_f((&param_164), (&param_165), (&param_166), (&param_167));
let _e649 = given.uPad;
let _e652 = given.uEnergy;
let _e657 = given.uLevel;
dkLc = ((_e645 * select(0.85f, 1.05f, _e479)) * ((0.8f + ((0.9f * _e649) * (0.4f + _e652))) + (0.25f * _e657)));
dkSkyHi = vec3<f32>(0f, 0f, 0f);
dkSkyLo = vec3<f32>(0f, 0f, 0f);
let _e663 = given.uOwn[6i];
if (_e663 > 0f) {
param_168 = _e644;
param_169 = vec3<f32>(0.1f, 0.17f, 0.34f);
param_170 = vec3<f32>(0.5f, 0.56f, 0.6f);
param_171 = vec3<f32>(0.85f, 0.36f, 0.16f);
let _e665 = dkWay_f((&param_168), (&param_169), (&param_170), (&param_171));
param_172 = _e644;
param_173 = vec3<f32>(0.012f, 0.03f, 0.09f);
param_174 = vec3<f32>(0.13f, 0.25f, 0.4f);
param_175 = vec3<f32>(0.16f, 0.1f, 0.2f);
let _e666 = dkWay_f((&param_172), (&param_173), (&param_174), (&param_175));
let _e667 = max(_e663, 0f);
let _e672 = (_e667 * ((0.6f + (0.5f * _e649)) + (0.25f * _e551)));
let _e675 = given.uKind[1i];
dkSkyLo = ((_e665 * mix(vec3<f32>(1f, 1f, 1f), ((_e675 * _e675) * 2f), vec3<f32>(0.35f, 0.35f, 0.35f))) * _e672);
let _e683 = given.uKind[0i];
dkSkyHi = ((_e666 * mix(vec3<f32>(1f, 1f, 1f), ((_e683 * _e683) * 2.2f), vec3<f32>(0.3f, 0.3f, 0.3f))) * _e672);
let _e689 = dkMist;
let _e690 = dkSkyLo;
dkMist = mix(_e689, _e690, vec3(_e667));
let _e695 = dkFog;
dkFog = (_e695 * (1f - (0.45f * _e667)));
}
param_176 = select(0.2f, 0.12f, _e479);
param_177 = 1.75f;
let _e698 = dkAt_f((&param_176), (&param_177));
dkDrop = _e698;
let _e701 = given.uTexture;
let _e703 = given.uPhrase;
lv = array<f32, 5>(_e551, (0.7f * _e649), _e701, _e703, _e498);
param_178 = -0.75f;
param_179 = 4.3f;
let _e705 = dkAt_f((&param_178), (&param_179));
dkKp[0i] = _e705;
param_180 = 1.75f;
param_181 = 4.2f;
let _e707 = dkAt_f((&param_180), (&param_181));
dkKp[1i] = _e707;
param_182 = -0.15f;
param_183 = 3.2f;
let _e709 = dkAt_f((&param_182), (&param_183));
dkKp[2i] = _e709;
param_184 = 1.75f;
param_185 = 2.35f;
let _e711 = dkAt_f((&param_184), (&param_185));
dkKp[3i] = _e711;
param_186 = -1.6f;
param_187 = 3f;
let _e713 = dkAt_f((&param_186), (&param_187));
dkKp[4i] = _e713;
phi_6592_ = 0i;
loop {
let _e716 = phi_6592_;
if (_e716 < 5i) {
let _e720 = given.uKind[_e716];
let _e721 = (_e720 * _e720);
let _e727 = lv[_e716];
let _e729 = given.uCue;
dkKc[_e716] = (((_e721 / vec3(max(dot(_e721, vec3<f32>(0.35f, 0.5f, 0.15f)), 0.06f))) * (_e727 + (1.4f * _e729))) * (0.35f + _e652));
continue;
} else {
break;
}
continuing {
phi_6592_ = (_e716 + 1i);
}
}
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_188: f32;
var param_189: f32;
var param_190: f32;
var o_5: vec3<f32>;
var param_191: f32;
var param_192: f32;
var d_6: vec3<f32>;
var param_193: vec3<f32>;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
var e_1: vec2<f32>;
var q_7: vec2<f32>;
var s_1: vec4<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var l_1: vec3<f32>;
var dn: vec3<f32>;
var lw: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var sl: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var hv: vec3<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var v: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var w_5: vec3<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec3<f32>;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var q_8: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: vec3<f32>;
var phi_6847_: vec2<f32>;
var phi_6848_: f32;
var phi_6859_: bool;
var phi_6855_: vec3<f32>;
var phi_6853_: vec3<f32>;
var phi_6851_: f32;
var phi_6850_: f32;
var phi_6849_: i32;
var phi_6918_: f32;
var phi_6863_: f32;
var phi_6916_: f32;
var phi_6889_: vec3<f32>;
var phi_6880_: vec3<f32>;
var phi_6861_: f32;
var phi_4547_: bool;
var phi_6864_: f32;
var phi_4589_: bool;
var phi_6870_: vec4<f32>;
var phi_6898_: vec3<f32>;
var phi_6885_: vec3<f32>;
var phi_7032_: bool;
var phi_6897_: vec3<f32>;
var phi_6884_: vec3<f32>;
var phi_6895_: f32;
var phi_6950_: vec3<f32>;
var phi_6949_: i32;
var local_15: vec3<f32>;
var phi_6952_: vec3<f32>;
var phi_6951_: i32;
var local_16: vec3<f32>;
var phi_6967_: vec3<f32>;
var phi_6960_: vec3<f32>;
var phi_6968_: vec3<f32>;
var phi_6961_: vec3<f32>;
var phi_6958_: i32;
var phi_6993_: f32;
var phi_6997_: f32;
var phi_6998_: f32;
var phi_6999_: f32;
var phi_7000_: f32;
var phi_7042_: vec3<f32>;
var phi_7035_: vec3<f32>;
var phi_6966_: vec3<f32>;
var phi_6959_: vec3<f32>;
var phi_6932_: vec3<f32>;
var phi_6923_: vec3<f32>;
var phi_6930_: vec3<f32>;
var phi_7028_: bool;
var phi_7027_: vec3<f32>;
var phi_7026_: vec3<f32>;
var phi_7025_: f32;
var phi_7024_: f32;
var phi_7016_: vec3<f32>;
var phi_7017_: vec3<f32>;
var phi_7014_: i32;
var phi_7019_: f32;
var phi_7015_: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
dkSet_f();
let _e548 = given.uRes[0u];
let _e551 = given.uRes[1u];
param_188 = 1.2f;
param_189 = 0.7f;
param_190 = (_e548 / _e551);
let _e553 = dkUp_f((&param_188), (&param_189), (&param_190));
let _e556 = (*p_6)[0u];
(*p_6)[0u] = (_e556 + (0.17f * _e553));
let _e559 = given.uTravel;
param_191 = (0.045f * sin((_e559 * 0.021f)));
param_192 = (0.07f * sin(((_e559 * 0.017f) + 1f)));
let _e567 = dkAt_f((&param_191), (&param_192));
o_5 = vec3<f32>(_e567.x, _e567.y, 0.29f).xzy;
let _e572 = (*p_6)[0u];
let _e573 = dkRt;
let _e575 = dkFw;
let _e577 = ((_e573 * _e572) + (_e575 * 0.95f));
let _e579 = (*p_6)[1u];
let _e583 = given.uOwn[5i];
let _e585 = max(-(_e583), 0f);
d_6 = vec3<f32>(_e577.x, _e577.y, ((_e579 + 0.125f) - (0.43f * _e585))).xzy;
let _e592 = dkLc;
let _e595 = given.uOwn[3i];
let _e598 = mix(vec3<f32>(0.8f, 0.86f, 0.72f), _e592, vec3(abs(_e595)));
let _e599 = dkLc;
let _e603 = given.uOwn[0i];
let _e609 = given.uVar;
let _e610 = (_e609 > 0.5f);
let _e611 = dkS;
let _e614 = o_5[1u];
let _e617 = o_5[1u];
o_5[1u] = (_e617 + (_e585 * ((_e611 * 0.82f) - _e614)));
if _e610 {
let _e619 = dkRt;
let _e621 = dkFw;
phi_6847_ = ((_e619 * -0.25f) + (_e621 * 0.1f));
} else {
let _e624 = dkRt;
let _e626 = dkFw;
phi_6847_ = ((_e624 * 0.09f) - (_e626 * 0.35f));
}
let _e630 = phi_6847_;
let _e632 = o_5;
let _e634 = (_e632.xz + (_e630 * _e585));
o_5[0u] = _e634.x;
o_5[2u] = _e634.y;
let _e640 = d_6[1u];
if (_e640 < -0.001f) {
let _e642 = o_5[1u];
let _e644 = d_6[1u];
phi_6848_ = (-(_e642) / _e644);
} else {
phi_6848_ = 10000f;
}
let _e647 = phi_6848_;
let _e648 = d_6;
let _e649 = length(_e648);
phi_6859_ = false;
phi_6855_ = vec3<f32>(0f, 0f, 0f);
phi_6853_ = vec3<f32>(1f, 1f, 1f);
phi_6851_ = 0f;
phi_6850_ = _e647;
phi_6849_ = 0i;
loop {
let _e651 = phi_6859_;
let _e653 = phi_6855_;
let _e655 = phi_6853_;
let _e657 = phi_6851_;
let _e659 = phi_6850_;
let _e661 = phi_6849_;
phi_7016_ = _e653;
if (_e661 < 3i) {
let _e663 = o_5;
param_193 = _e663;
let _e664 = d_6;
param_194 = _e664;
param_195 = _e659;
param_196 = _e657;
let _e665 = dkWalk_f((&param_193), (&param_194), (&param_195), (&param_196));
if (_e661 == 2i) {
dkCov = 1f;
}
let _e667 = o_5;
let _e668 = d_6;
let _e670 = (_e667 + (_e668 * _e665));
phi_6916_ = 0f;
phi_6889_ = vec3<f32>(0f, 0f, 0f);
phi_6880_ = _e653;
phi_6861_ = 1f;
if _e610 {
let _e671 = o_5;
param_197 = _e671;
let _e672 = d_6;
param_198 = _e672;
param_199 = _e665;
let _e673 = dkShaft_f((&param_197), (&param_198), (&param_199));
let _e676 = given.uPad;
let _e679 = ((_e598 * _e673) * (0.25f + (0.28f * _e676)));
let _e683 = given.uOwn[6i];
let _e688 = dkMat;
phi_6918_ = 0f;
phi_6863_ = 1f;
if (_e688 == 2f) {
let _e691 = dkB;
let _e692 = (_e670.xz - _e691);
e_1 = _e692;
let _e694 = e_1[1u];
let _e696 = e_1[0u];
let _e698 = atan2(_e694, (_e696 + 0.0001f));
let _e709 = (((length(_e692) + (0.035f * sin(((_e698 * 3f) + 1f)))) + (0.02f * sin((_e698 * 7f)))) - 0.36f);
let _e710 = dkPx;
phi_6918_ = _e709;
phi_6863_ = clamp((0.5f + (_e709 / ((_e710 * (_e665 + _e657)) * 1.5f))), 0f, 1f);
}
let _e718 = phi_6918_;
let _e720 = phi_6863_;
phi_6916_ = _e718;
phi_6889_ = _e679;
phi_6880_ = (_e653 + ((_e655 * _e679) * (1f - max(_e683, 0f))));
phi_6861_ = _e720;
}
let _e722 = phi_6916_;
let _e724 = phi_6889_;
let _e726 = phi_6880_;
let _e728 = phi_6861_;
let _e729 = dkB;
let _e730 = o_5;
let _e733 = dkFw;
let _e735 = d_6;
let _e737 = dkFw;
let _e740 = (dot((_e729 - _e730.xz), _e733) / max(dot(_e735.xz, _e737), 0.05f));
let _e743 = (!(_e651) && (_e740 > 0f));
phi_4547_ = _e743;
if _e743 {
phi_4547_ = (_e740 < select(_e665, 9f, (_e728 < 0.5f)));
}
let _e748 = phi_4547_;
phi_7032_ = _e651;
phi_6897_ = _e726;
phi_6884_ = _e655;
if _e748 {
let _e749 = o_5;
let _e751 = d_6;
let _e755 = dkB;
let _e757 = dkRt;
let _e759 = o_5[1u];
let _e760 = d_6[1u];
let _e763 = vec2<f32>(dot(((_e749.xz + (_e751.xz * _e740)) - _e755), _e757), (_e759 + (_e760 * _e740)));
q_7 = _e763;
let _e765 = q_7[0u];
let _e767 = (abs(_e765) < 0.6f);
phi_4589_ = _e767;
if _e767 {
let _e769 = q_7[1u];
if _e610 {
let _e770 = dkS;
let _e771 = dkH;
phi_6864_ = ((_e770 + _e771) + 0.4f);
} else {
phi_6864_ = 0.6f;
}
let _e775 = phi_6864_;
phi_4589_ = (_e769 < _e775);
}
let _e778 = phi_4589_;
phi_6898_ = _e726;
phi_6885_ = _e655;
if _e778 {
let _e779 = dkPx;
let _e782 = ((_e779 * (_e740 + _e657)) * 1.1f);
if _e610 {
param_200 = _e763;
param_201 = _e782;
let _e783 = dkIsle_f((&param_200), (&param_201));
phi_6870_ = _e783;
} else {
param_202 = _e763;
param_203 = _e782;
let _e784 = dkBoat_f((&param_202), (&param_203));
phi_6870_ = _e784;
}
let _e786 = phi_6870_;
s_1 = _e786;
let _e787 = dkFog;
let _e793 = s_1[3u];
let _e795 = dkMist;
let _e801 = s_1[3u];
phi_6898_ = (_e726 + ((_e655 * _e793) * mix(_e795, _e786.xyz, vec3(exp(((-(_e787) * _e740) * _e649))))));
phi_6885_ = (_e655 * (1f - _e801));
}
let _e805 = phi_6898_;
let _e807 = phi_6885_;
phi_7032_ = true;
phi_6897_ = _e805;
phi_6884_ = _e807;
}
let _e809 = phi_7032_;
let _e811 = phi_6897_;
let _e813 = phi_6884_;
let _e814 = dkFog;
let _e821 = given.uOwn[6i];
let _e822 = (_e821 > 0f);
let _e823 = dkMat;
let _e825 = (_e822 && (_e823 > 3.5f));
phi_6895_ = exp(((-(_e814) * _e665) * _e649));
if _e825 {
phi_6895_ = 1f;
}
let _e827 = phi_6895_;
let _e828 = dkMist;
let _e832 = o_5;
param_204 = _e832;
let _e833 = d_6;
param_205 = _e833;
param_206 = _e665;
let _e834 = dkAir_f((&param_204), (&param_205), (&param_206));
let _e838 = (_e811 + (_e813 * ((_e724 + (_e828 * (1f - _e827))) + (((_e599 * 0.0022f) * (1f + (3f * max(_e603, 0f)))) * _e834))));
let _e839 = (_e813 * _e827);
let _e840 = dkMat;
if (_e840 == 3f) {
let _e842 = dkL;
let _e843 = (_e842 - _e670);
l_1 = _e843;
let _e844 = d_6;
let _e846 = (_e844 / vec3(_e649));
dn = _e846;
let _e847 = _e670.xz;
let _e848 = dkHome;
let _e849 = (_e847 - _e848);
let _e850 = dkRt;
let _e852 = dkFw;
let _e854 = vec2<f32>(dot(_e849, _e850), dot(_e849, _e852));
lw = _e854;
let _e855 = (_e854 * vec2<f32>(5f, 11f));
let _e857 = given.uTime;
let _e858 = (_e857 * 0.05f);
let _e863 = ((vec2<f32>(sin(_e858), cos(_e858)) * 5f) + vec2<f32>(9f, 9f));
param_207 = (_e855 + _e863);
let _e865 = noise_f((&param_207));
param_208 = ((_e854 * vec2<f32>(13.5f, 25.3f)) - (_e863.yx * 1.3f));
let _e870 = noise_f((&param_208));
param_209 = ((_e855 * 0.42f) - (_e863 * 0.3f));
let _e874 = noise_f((&param_209));
let _e886 = dkChop;
sl = ((((((vec2<f32>(_e865, _e870) - vec2<f32>(0.5f, 0.5f)) * 2.2f) / vec2((1f + ((_e647 * _e647) * 0.04f)))) + vec2(_e874)) - vec2<f32>(0.5f, 0.5f)) * _e886);
let _e889 = fract((_e857 * 0.03448276f));
let _e890 = dkAge;
let _e893 = given.uHits;
param_210 = _e847;
let _e895 = dkDrop;
param_211 = _e895;
param_212 = (_e890 * 1.9f);
param_213 = (0.1f * _e893);
let _e896 = dkRing_f((&param_210), (&param_211), (&param_212), (&param_213));
param_214 = 0.1f;
param_215 = 1.6f;
let _e897 = dkAt_f((&param_214), (&param_215));
param_216 = 0f;
param_217 = 0.01f;
param_218 = _e889;
let _e903 = dkUp_f((&param_216), (&param_217), (&param_218));
param_219 = _e847;
param_220 = _e897;
param_221 = (_e889 * 9f);
param_222 = ((0.05f * exp((_e889 * -9f))) * _e903);
let _e905 = dkRing_f((&param_219), (&param_220), (&param_221), (&param_222));
let _e907 = sl;
sl = (_e907 + (_e896 + _e905));
let _e909 = dot(_e843, _e843);
let _e910 = sqrt(_e909);
param_223 = _e847;
let _e911 = dkShade_f((&param_223));
let _e913 = dn[1u];
let _e914 = (1f + _e913);
let _e915 = (_e914 * _e914);
let _e916 = dkLc;
let _e923 = l_1[1u];
phi_6950_ = ((((_e916 * _e911) * 0.11f) / vec3((0.05f + _e909))) * ((_e923 / _e910) + 0.15f));
phi_6949_ = 0i;
loop {
let _e928 = phi_6950_;
let _e930 = phi_6949_;
local_15 = _e928;
if (_e930 < 5i) {
let _e933 = dkKp[_e930];
let _e934 = (_e847 - _e933);
let _e935 = dot(_e934, _e934);
let _e937 = dkKc[_e930];
local_17 = (_e928 + ((_e937 * (0.052f / (0.02f + _e935))) / vec3((1f + (_e935 * _e935)))));
continue;
} else {
break;
}
continuing {
let _e1663 = local_17;
phi_6950_ = _e1663;
phi_6949_ = (_e930 + 1i);
}
}
let _e948 = lw[0u];
let _e950 = lw[1u];
let _e955 = lw[1u];
param_224 = vec2<f32>((0.5f + ((_e948 / (_e950 + 0.4f)) * 0.62f)), (1f - clamp(((_e955 - 0.7f) * 0.22222222f), 0f, 1f)));
let _e961 = piece_f((&param_224));
let _e962 = _e961.xyz;
let _e963 = dkMurk;
let _e965 = local_15;
let _e967 = (_e962 * _e962);
let _e972 = given.uEnergy;
let _e973 = (0.35f + _e972);
param_225 = 0.3f;
param_226 = 0.75f;
param_227 = ((0.6f * _e874) + (0.4f * _e865));
let _e978 = dkUp_f((&param_225), (&param_226), (&param_227));
let _e981 = dkDrop;
let _e982 = (_e847 - _e981);
let _e985 = given.uKind[4i];
let _e986 = mix(vec3<f32>(1f, 0.8f, 0.5f), _e985, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e990 = dot(_e982, _e982);
let _e1000 = ((_e843 / vec3(_e910)) - _e846);
hv = _e1000;
let _e1003 = hv[1u];
let _e1007 = sl;
let _e1009 = ((_e1000.xz / vec2(max(_e1003, 0.001f))) - (_e1007 * 3f));
let _e1012 = dkChop;
let _e1013 = dkChop;
param_228 = 0.35f;
param_229 = 0.75f;
param_230 = ((_e870 * 0.6f) + (_e865 * 0.5f));
let _e1022 = dkUp_f((&param_228), (&param_229), (&param_230));
let _e1026 = given.uOwn[7i];
phi_6967_ = _e838;
phi_6960_ = _e839;
if (_e1026 < 0f) {
param_231 = ((_e854 * vec2<f32>(1.3f, 1.1f)) + vec2<f32>(3f, 3f));
let _e1030 = noise_f((&param_231));
param_232 = ((_e854 * vec2<f32>(4f, 5f)) + vec2<f32>(1f, 1f));
let _e1034 = noise_f((&param_232));
let _e1038 = (((_e1030 * 0.62f) + (_e1034 * 0.28f)) + (_e865 * 0.1f));
let _e1039 = lw[1u];
let _e1041 = lw[0u];
param_233 = (_e854 * 1.7f);
let _e1045 = noise_f((&param_233));
param_234 = 5f;
param_235 = 0.6f;
param_236 = _e647;
let _e1048 = dkUp_f((&param_234), (&param_235), (&param_236));
param_237 = 0f;
param_238 = 0.05f;
param_239 = (((max(-(_e1026), 0f) * 1.3f) - 0.2f) - _e1038);
let _e1054 = dkUp_f((&param_237), (&param_238), (&param_239));
let _e1057 = (cos(((((_e1039 * 9f) + (_e1041 * 3f)) + (2.5f * _e1045)) * 4f)) * _e1048);
let _e1058 = dkStone;
param_240 = floor((_e847 * 190f));
let _e1065 = hash21_f((&param_240));
let _e1070 = dkLc;
let _e1072 = dkBo;
let _e1074 = dkReach;
let _e1079 = l_1[1u];
let _e1085 = l_1[0u];
phi_6952_ = (((_e1070 * _e911) * (0.34f / (select(0.3f, 0.09f, _e1072) + (_e1074 * _e909)))) * clamp((((((_e1079 / _e910) * 1.1f) + 0.05f) + (((0.1f * _e1057) * _e1085) / _e910)) + (0.12f * (_e1038 - 0.5f))), 0f, 1f));
phi_6951_ = 0i;
loop {
let _e1095 = phi_6952_;
let _e1097 = phi_6951_;
local_16 = _e1095;
if (_e1097 < 5i) {
let _e1100 = dkKp[_e1097];
let _e1101 = (_e847 - _e1100);
let _e1103 = dkKc[_e1097];
local_18 = (_e1095 + ((_e1103 * 0.035f) / vec3((0.06f + dot(_e1101, _e1101)))));
continue;
} else {
break;
}
continuing {
let _e1668 = local_18;
phi_6952_ = _e1668;
phi_6951_ = (_e1097 + 1i);
}
}
let _e1111 = dkSkyLo;
let _e1112 = dkSkyHi;
let _e1118 = dkMist;
let _e1125 = local_16;
let _e1136 = (_e838 + (((_e839 * _e1054) * ((mix(_e1058, vec3<f32>(0.92f, 0.9f, 0.86f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.8f + (0.4f * _e1038))) * (1f - ((0.12f * _e1065) * _e1048)))) * ((_e1125 + ((((_e1111 + (_e1112 * 2f)) * (0.2f + (0.03f * _e1057))) + (_e1118 * 0.5f)) + ((_e967 * 0.35f) * _e973))) + (((_e986 * _e893) * 0.3f) * exp((_e990 * -5f))))));
if (_e1054 > 0.99f) {
phi_7016_ = _e1136;
break;
}
phi_6967_ = _e1136;
phi_6960_ = (_e839 * (1f - _e1054));
}
let _e1141 = phi_6967_;
let _e1143 = phi_6960_;
phi_6966_ = _e1141;
phi_6959_ = _e1143;
if (_e1026 > 0f) {
phi_6968_ = _e1141;
phi_6961_ = _e1143;
phi_6958_ = 0i;
loop {
let _e1146 = phi_6968_;
let _e1148 = phi_6961_;
let _e1150 = phi_6958_;
local_21 = _e1146;
local_22 = _e1148;
if (_e1150 < 2i) {
let _e1152 = (_e1150 == 0i);
let _e1153 = select(5.7f, 3.1f, _e1152);
let _e1154 = dkPx;
if (_e914 < 1f) {
let _e1158 = dn[1u];
phi_6993_ = (0.3f + (0.7f * abs(_e1158)));
} else {
phi_6993_ = 1f;
}
let _e1163 = phi_6993_;
let _e1177 = (((_e847 * _e1153) + (sin((vec2((_e857 * 0.3f)) + (_e670.zx * 2f))) * 0.03f)) + vec2((f32(_e1150) * 7.3f)));
let _e1178 = floor(_e1177);
param_241 = (_e1178 + vec2<f32>(2.7f, 2.7f));
let _e1180 = hash21_f((&param_241));
let _e1182 = fract((_e1180 * 57.3f));
let _e1184 = (0.3f + (0.17f * _e1182));
let _e1185 = max(_e1026, 0f);
let _e1189 = vec2(_e1153);
param_242 = (((_e1178 * 0.33f) / _e1189) * 3.1f);
let _e1192 = noise_f((&param_242));
param_243 = 0.3f;
param_244 = 0.62f;
param_245 = (_e1192 + (0.25f * _e1185));
let _e1195 = dkUp_f((&param_243), (&param_244), (&param_245));
let _e1209 = ((fract(_e1177) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(fract((_e1180 * 91f)), fract((_e1180 * 37f))) - vec2<f32>(0.5f, 0.5f)) * (1f - (2f * _e1184))));
v = _e1209;
let _e1210 = length(_e1209);
let _e1212 = v[1u];
let _e1214 = v[0u];
let _e1218 = (atan2(_e1212, (_e1214 + 0.00001f)) + (_e1180 * 40f));
param_246 = 0f;
param_247 = 0.012f;
param_248 = ((abs((fract((_e1218 * 0.15915494f)) - 0.5f)) * _e1210) - 0.012f);
let _e1231 = dkUp_f((&param_246), (&param_247), (&param_248));
let _e1233 = ((clamp((((_e1184 - _e1210) / ((((_e1154 * _e647) * _e1153) / _e1163) + 0.004f)) + 0.5f), 0f, 1f) * step(_e1180, ((0.25f + (0.75f * _e1185)) * _e1195))) * max(_e1231, 0f));
param_249 = 0.02f;
param_250 = 0.3f;
param_251 = _e1210;
let _e1239 = dkUp_f((&param_249), (&param_250), (&param_251));
param_252 = 0.7f;
param_253 = 1f;
param_254 = (_e1210 / _e1184);
let _e1244 = dkUp_f((&param_252), (&param_253), (&param_254));
let _e1248 = dkLc;
let _e1250 = dkBo;
let _e1252 = dkReach;
let _e1257 = l_1[1u];
let _e1260 = v;
let _e1269 = dkSkyLo;
let _e1270 = dkSkyHi;
let _e1274 = dkMist;
let _e1277 = dkLc;
let _e1280 = given.uTexture;
let _e1287 = (_e1146 + (((_e1148 * _e1233) * ((mix(vec3<f32>(0.07f, 0.15f, 0.05f), vec3<f32>(0.2f, 0.27f, 0.07f), vec3(_e1182)) * (1f + ((0.35f * cos((_e1218 * 9f))) * _e1239))) * (0.75f + (0.5f * _e1244)))) * ((((((_e1248 * _e911) * (0.8f / (select(0.3f, 0.09f, _e1250) + (_e1252 * _e909)))) * clamp((((_e1257 / _e910) + 0.1f) + (0.25f * dot(_e1260, vec2<f32>((_e1180 - 0.5f), (_e1182 - 0.5f))))), 0f, 1f)) + ((_e1269 + _e1270) * 0.35f)) + (_e1274 * 0.4f)) + ((_e1277 * 0.05f) * (1f + _e1280)))));
let _e1289 = (_e1148 * (1f - _e1233));
phi_7042_ = _e1287;
phi_7035_ = _e1289;
if _e1152 {
let _e1290 = d_6;
let _e1291 = d_6[1u];
let _e1297 = ((_e670 - (_e1290 * (0.05f / min(_e1291, -0.001f)))).xz * _e1153);
let _e1298 = floor(_e1297);
param_255 = (_e1298 + vec2<f32>(2.7f, 2.7f));
let _e1300 = hash21_f((&param_255));
param_256 = (_e1298 + vec2<f32>(9.1f, 9.1f));
let _e1302 = hash21_f((&param_256));
let _e1308 = (((fract((vec2<f32>(13.7f, 71.3f) * _e1302)) * 0.4f) + vec2<f32>(0.3f, 0.3f)) - fract(_e1297));
v = _e1308;
let _e1309 = (_e1308 / _e1189);
let _e1313 = vec3<f32>(_e1309.x, _e1309.y, 0f).xzy;
let _e1316 = (_e1313 - (_e846 * dot(_e1313, _e846)));
w_5 = _e1316;
let _e1318 = (length(_e1316) * 29.411762f);
param_257 = (_e1298 + vec2<f32>(5.5f, 5.5f));
let _e1320 = hash21_f((&param_257));
let _e1322 = floor((_e1320 * 4.99f));
let _e1324 = w_5[1u];
let _e1329 = given.uKind[i32(_e1322)];
let _e1330 = w_5[1u];
let _e1332 = dkRt;
let _e1343 = dkPx;
param_258 = (_e1298 + vec2<f32>(3.3f, 3.3f));
let _e1349 = hash21_f((&param_258));
let _e1353 = w_5[1u];
let _e1356 = ((clamp((((((0.72f + (0.28f * abs(cos((atan2(_e1330, (dot(_e1316.xz, _e1332) + 0.00001f)) * 3.5f))))) - _e1318) * 0.034f) / (_e1343 * _e647)) + 0.5f), 0f, 1f) * step(_e1349, (0.3f * _e1185))) * select(0f, 1f, (_e1353 < 0.02f)));
param_259 = 0.6f;
param_260 = 0f;
param_261 = _e1318;
let _e1358 = dkUp_f((&param_259), (&param_260), (&param_261));
let _e1365 = dkLc;
let _e1368 = dkReach;
let _e1373 = dkLc;
let _e1376 = dkSkyLo;
let _e1379 = dkMist;
if (_e1322 < 0.5f) {
let _e1385 = given.uDrone;
phi_7000_ = _e1385;
} else {
if (_e1322 < 1.5f) {
let _e1388 = given.uPad;
phi_6999_ = _e1388;
} else {
if (_e1322 < 2.5f) {
phi_6998_ = _e1280;
} else {
if (_e1322 < 3.5f) {
let _e1392 = given.uPhrase;
phi_6997_ = _e1392;
} else {
phi_6997_ = _e893;
}
let _e1394 = phi_6997_;
phi_6998_ = _e1394;
}
let _e1396 = phi_6998_;
phi_6999_ = _e1396;
}
let _e1398 = phi_6999_;
phi_7000_ = _e1398;
}
let _e1400 = phi_7000_;
phi_7042_ = (_e1287 + ((((_e1289 * _e1356) * mix((_e1329 * _e1329), vec3<f32>(1f, 1f, 1f), vec3((0.25f + (0.4f * _e1358))))) * ((((((((_e1365 * _e911) * 0.6f) / vec3((0.2f + (_e1368 * _e909)))) + (_e1373 * 0.06f)) + (_e1376 * 0.6f)) + (_e1379 * 0.5f)) + vec3<f32>(0.05f, 0.05f, 0.05f)) + vec3(((0.25f * _e1400) * (0.4f + _e972))))) * (0.75f - (_e1324 * 7.3529406f))));
phi_7035_ = (_e1289 * (1f - _e1356));
}
let _e1414 = phi_7042_;
let _e1416 = phi_7035_;
local_19 = _e1414;
local_20 = _e1416;
continue;
} else {
break;
}
continuing {
let _e1675 = local_19;
phi_6968_ = _e1675;
let _e1678 = local_20;
phi_6961_ = _e1678;
phi_6958_ = (_e1150 + 1i);
}
}
let _e1689 = local_21;
phi_6966_ = _e1689;
let _e1692 = local_22;
phi_6959_ = _e1692;
}
let _e1419 = phi_6966_;
let _e1421 = phi_6959_;
let _e1422 = dkLc;
o_5 = _e670;
let _e1436 = d_6;
let _e1438 = sl[0u];
let _e1440 = sl[1u];
d_6 = reflect(_e1436, normalize(vec3<f32>(_e1438, 1f, _e1440)));
let _e1444 = d_6[1u];
d_6[1u] = max(abs(_e1444), 0.001f);
phi_7028_ = false;
phi_7027_ = (_e1419 + (_e1421 * ((((_e965 * _e963) + ((((_e967 * 0.15f) + (_e962 * 0.008f)) * _e973) * _e978)) + (_e986 * ((length(_e896) * 0.9f) + ((_e893 * 0.09f) * exp((_e990 * -4f)))))) + (((_e1422 * (exp((-(dot(_e1009, _e1009)) / (0.0006f + ((_e1012 * _e1013) * 2.5f)))) * _e1022)) * _e911) * select(1.2f, 0.18f, _e610)))));
phi_7026_ = (_e1421 * (vec3<f32>(0.8f, 0.95f, 0.88f) * (0.05f + ((0.95f * _e915) * _e915))));
phi_7025_ = (_e657 + _e665);
phi_7024_ = 10000f;
continue;
}
phi_6932_ = _e838;
if _e825 {
let _e1447 = d_6[1u];
let _e1448 = (_e1447 / _e649);
let _e1449 = d_6;
let _e1450 = _e1449.xz;
let _e1451 = dkRt;
let _e1453 = dkFw;
let _e1457 = d_6[1u];
let _e1463 = given.uTime;
param_262 = (((vec2<f32>(dot(_e1450, _e1451), dot(_e1450, _e1453)) * 1.7f) / vec2((abs(_e1457) + 0.25f))) + vec2((_e1463 * 0.006f)));
let _e1467 = noise_f((&param_262));
let _e1468 = dkSkyLo;
let _e1469 = dkSkyHi;
param_263 = 0f;
param_264 = 0.62f;
param_265 = _e1448;
let _e1470 = dkUp_f((&param_263), (&param_264), (&param_265));
param_266 = 0f;
param_267 = 0.25f;
param_268 = _e1448;
let _e1477 = dkUp_f((&param_266), (&param_267), (&param_268));
phi_6932_ = (_e838 + ((_e839 * mix(_e1468, _e1469, vec3(_e1470))) * (1f + ((0.5f * ((_e1467 * _e1467) - 0.3f)) * _e1477))));
}
let _e1483 = phi_6932_;
let _e1484 = dkMat;
if (_e1484 > 3.5f) {
phi_7016_ = _e1483;
break;
}
param_269 = _e670;
let _e1487 = d_6;
param_270 = _e1487;
param_271 = (_e665 + _e657);
let _e1488 = dkLit_f((&param_269), (&param_270), (&param_271));
phi_6930_ = _e1488;
if ((_e728 < 1f) || (_e722 > 0f)) {
if _e822 {
let _e1493 = dkSkyHi;
param_272 = 0f;
param_273 = 0.3f;
param_274 = max(_e821, 0f);
let _e1496 = dkUp_f((&param_272), (&param_273), (&param_274));
phi_6923_ = mix((_e598 * 2f), (_e1493 * 1.3f), vec3(_e1496));
} else {
phi_6923_ = (_e598 * 2f);
}
let _e1501 = phi_6923_;
let _e1502 = max(_e722, 0f);
phi_6930_ = mix(_e1501, (_e1488 * (1f + (2.5f * exp((_e1502 * -14f))))), vec3(_e728));
}
let _e1512 = phi_6930_;
let _e1513 = dkCov;
let _e1516 = (_e1483 + ((_e839 * _e1513) * _e1512));
let _e1517 = dkCov;
let _e1520 = dkCov;
if (_e1520 > 0.98f) {
phi_7016_ = _e1516;
break;
}
let _e1522 = d_6;
let _e1523 = dkPast;
let _e1525 = o_5;
o_5 = (_e1525 + (_e1522 * _e1523));
let _e1527 = dkPast;
let _e1529 = dkPast;
phi_7028_ = _e809;
phi_7027_ = _e1516;
phi_7026_ = (_e839 * (1f - _e1517));
phi_7025_ = (_e657 + _e1527);
phi_7024_ = (_e659 - _e1529);
continue;
} else {
break;
}
continuing {
let _e1532 = phi_7028_;
let _e1534 = phi_7027_;
let _e1536 = phi_7026_;
let _e1538 = phi_7025_;
let _e1540 = phi_7024_;
phi_6859_ = _e1532;
phi_6855_ = _e1534;
phi_6853_ = _e1536;
phi_6851_ = _e1538;
phi_6850_ = _e1540;
phi_6849_ = (_e661 + 1i);
}
}
let _e1543 = phi_7016_;
let _e1545 = given.uHits;
let _e1547 = given.uKeys;
phi_7015_ = _e1543;
if ((_e1545 + _e1547) > 0f) {
phi_7017_ = _e1543;
phi_7014_ = 0i;
loop {
let _e1551 = phi_7017_;
let _e1553 = phi_7014_;
local_24 = _e1551;
if (_e1553 < 5i) {
let _e1555 = f32(_e1553);
let _e1557 = given.uTime;
let _e1565 = fract((((_e1557 - (floor((_e1557 / 900f)) * 900f)) * 0.11111111f) + (_e1555 * 0.37f)));
let _e1568 = (*p_6);
q_8 = (_e1568 - vec2<f32>(((0.31f * _e1555) - 0.85f), (0.35f - ((0.5f * _e1565) * _e1565))));
phi_7019_ = (_e1547 * (1f - _e1565));
if (_e1553 == 0i) {
let _e1577 = (*p_6);
q_8 = (_e1577 - vec2<f32>(select(0.11f, 0.07f, _e610), -0.283f));
param_275 = 0.5f;
param_276 = 0f;
let _e1581 = dkAge;
param_277 = _e1581;
let _e1582 = dkUp_f((&param_275), (&param_276), (&param_277));
phi_7019_ = (_e1545 * _e1582);
}
let _e1585 = phi_7019_;
let _e1587 = q_8[1u];
if (_e1587 > 0f) {
let _e1589 = q_8[1u];
q_8[1u] = (_e1589 * 0.05f);
}
let _e1591 = dkLc;
let _e1595 = q_8;
let _e1596 = dot(_e1595, _e1595);
local_23 = (_e1551 + ((((_e1591 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1585) * 1.6f) * exp((_e1596 * -30000f))));
continue;
} else {
break;
}
continuing {
let _e1704 = local_23;
phi_7017_ = _e1704;
phi_7014_ = (_e1553 + 1i);
}
}
let _e1709 = local_24;
phi_7015_ = _e1709;
}
let _e1604 = phi_7015_;
let _e1605 = dkLc;
let _e1607 = given.uMic;
let _e1610 = (*p_6)[1u];
let _e1612 = abs((_e1610 + 0.1f));
let _e1617 = (*p_6)[0u];
let _e1620 = given.uTime;
let _e1625 = (*p_6)[1u];
param_278 = vec2<f32>(((_e1617 * 4f) + (3f * sin((_e1620 * 0.02f)))), (_e1625 * 14f));
let _e1628 = noise_f((&param_278));
let _e1632 = given.uTone;
param_279 = ((_e1604 + ((((_e1605 * _e1607) * 0.1f) * exp((_e1612 * -24f))) * _e1628)) * (1.5f + (0.5f * _e1632)));
let _e1636 = screenOf_f((&param_279));
return _e1636;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_280: f32;
var phi_7055_: f32;
let _e444 = given.uStand[0u];
param_280 = _e444;
let _e445 = rot_f((&param_280));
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
phi_7055_ = atan2(_e457, _e459);
} else {
phi_7055_ = 0f;
}
let _e462 = phi_7055_;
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
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec3<f32>;
var param_284: vec2<f32>;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: vec3<f32>;
var param_288: vec2<f32>;
var phi_6587_: vec2<f32>;
var phi_6588_: vec3<f32>;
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
phi_6587_ = _e472;
if _e475 {
param_281 = _e472;
let _e476 = worldStand_f((&param_281));
phi_6587_ = _e476;
}
let _e478 = phi_6587_;
param_282 = _e478;
let _e479 = render_f((&param_282));
let _e480 = max(_e479, vec3<f32>(0f, 0f, 0f));
phi_6588_ = _e480;
if _e475 {
param_283 = _e480;
param_284 = _e467;
let _e481 = worldColour_f((&param_283), (&param_284));
phi_6588_ = _e481;
}
let _e483 = phi_6588_;
param_285 = _e483;
let _e485 = given.uHue;
param_286 = _e485;
let _e486 = hueShift_f((&param_285), (&param_286));
param_287 = _e486;
let _e487 = grade_f((&param_287));
let _e489 = given.uTime;
param_288 = (_e461 + vec2((fract(_e489) * 91.7f)));
let _e494 = hash21_f((&param_288));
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
