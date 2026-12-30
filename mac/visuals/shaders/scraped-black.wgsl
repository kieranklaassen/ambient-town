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
var<private> sbPx: f32;
var<private> sbT: vec3<f32>;
var<private> sbK: f32;
var<private> sbGap: f32;
var<private> sbRib: f32;
var<private> sbSaw: f32;
var<private> sbV: vec3<f32>;
var<private> sbAt: f32;
var<private> sbGain: f32;
var<private> sbPale: f32;
var<private> sbBack: f32;
var<private> sbLamp: f32;
var<private> sbDye: f32;
var<private> sbHue: vec3<f32>;
var<private> sbHalf: f32;
var<private> sbL: vec3<f32>;
var<private> sbRule: vec2<f32>;
var<private> sbW: f32;
var<private> sbTd: f32;
var<private> sbTurn: f32;
var<private> sbTh: f32;
var<private> sbLoose: f32;
var<private> sbSlab: f32;
var<private> sbN: i32;
var<private> sbArc: f32;
var<private> sbMany: f32;
var<private> sbWd: f32;
var<private> sbPlain: bool;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e419 = (*p);
(*p) = fract((_e419 * vec2<f32>(105.354f, 406.228f)));
let _e422 = (*p);
let _e423 = (*p);
let _e426 = (*p);
(*p) = (_e426 + vec2(dot(_e422, (_e423 + vec2<f32>(47.04f, 47.04f)))));
let _e430 = (*p)[0u];
let _e432 = (*p)[1u];
return fract((_e430 * _e432));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e419 = (*c);
let _e427 = (*c)[2u];
let _e431 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e419.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e431)) * _e427);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e421 = (*c_1);
let _e426 = (*c_1);
let _e432 = (*c_1)[2u];
let _e434 = (*c_1)[1u];
let _e437 = mix(vec4<f32>(_e421.z, _e421.y, -1f, 0.6666667f), vec4<f32>(_e426.y, _e426.z, 0f, -0.33333334f), vec4(step(_e432, _e434)));
q = _e437;
let _e440 = (*c_1)[0u];
let _e445 = (*c_1)[0u];
let _e450 = q[0u];
let _e451 = (*c_1)[0u];
r = mix(vec4<f32>(_e437.x, _e437.y, _e437.w, _e440), vec4<f32>(_e445, _e437.y, _e437.z, _e437.x), vec4(step(_e450, _e451)));
let _e456 = r[0u];
let _e458 = r[3u];
let _e460 = r[1u];
let _e462 = (_e456 - min(_e458, _e460));
let _e464 = r[2u];
let _e465 = r[3u];
let _e466 = r[1u];
let _e473 = r[0u];
let _e476 = r[0u];
return vec3<f32>(abs((_e464 + ((_e465 - _e466) / ((6f * _e462) + 0.000001f)))), (_e462 / (_e473 + 0.000001f)), _e476);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6919_: bool;
let _e423 = given.uCalm;
let _e424 = (_e423 <= 0f);
phi_6919_ = _e424;
if _e424 {
let _e426 = given.uPull;
phi_6919_ = (_e426 <= 0f);
}
let _e429 = phi_6919_;
if _e429 {
let _e430 = (*c_2);
return _e430;
}
let _e431 = (*c_2);
param = _e431;
let _e432 = gradeToHsv_f((&param));
h = _e432;
let _e434 = given.uArcMid;
let _e436 = given.uArcWide;
let _e438 = h[0u];
let _e446 = h[1u];
let _e449 = h[2u];
param_1 = vec3<f32>(fract((_e434 + (_e436 * sin((6.2831855f * (_e438 - 0.32f)))))), (_e446 * 0.9f), _e449);
let _e451 = gradeToRgb_f((&param_1));
let _e452 = (*c_2);
let _e454 = given.uPull;
(*c_2) = mix(_e452, _e451, vec3(_e454));
let _e457 = (*c_2);
let _e459 = (*c_2);
(*c_2) = mix(_e459, vec3(dot(_e457, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e423));
let _e463 = min(_e423, 0.5f);
let _e464 = (*c_2);
return ((_e464 * (1f - (0.2f * _e463))) + vec3((0.024f * _e463)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e420 = (*turn);
let _e421 = (_e420 * 6.2831855f);
let _e422 = cos(_e421);
let _e423 = (*c_3);
let _e425 = (*c_3);
let _e430 = (*c_3);
return (((_e423 * _e422) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e425) * sin(_e421))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e430)) * (1f - _e422)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e419 = (*c_4);
return dot(_e419, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7607_: f32;
var phi_7608_: vec3<f32>;
var phi_7609_: f32;
let _e423 = (*c_5);
let _e427 = given.uTouch[0u];
(*c_5) = (min(_e423, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e427)));
let _e431 = (*c_5);
let _e434 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e431, vec3((1f + (select(1.1f, 0.7f, (_e434 < 0f)) * _e434)))), vec3<f32>(0f, 0f, 0f));
let _e442 = (*c_5);
param_2 = _e442;
let _e443 = worldLight_f((&param_2));
let _e446 = given.uTouch[3u];
phi_7607_ = _e443;
if (_e446 > 0f) {
let _e448 = (*c_5);
(*c_5) = max((_e448 + vec3((_e446 * (1f - (2f * min(_e443, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e456 = (*c_5);
param_3 = _e456;
let _e457 = worldLight_f((&param_3));
phi_7607_ = _e457;
}
let _e459 = phi_7607_;
let _e461 = given.uToned;
if (_e461 > 0f) {
let _e463 = clamp(_e459, 0f, 1f);
if (_e463 < 0.5f) {
let _e467 = given.uTones[0i];
let _e470 = given.uTones[1i];
phi_7608_ = mix(_e467, _e470, vec3(smoothstep(0f, 0.5f, _e463)));
} else {
let _e476 = given.uTones[1i];
let _e479 = given.uTones[2i];
phi_7608_ = mix(_e476, _e479, vec3(smoothstep(0.5f, 1f, _e463)));
}
let _e484 = phi_7608_;
let _e485 = (*c_5);
(*c_5) = mix(_e485, _e484, vec3(_e461));
}
let _e488 = (*c_5);
param_4 = _e488;
let _e489 = worldLight_f((&param_4));
let _e491 = (*c_5);
let _e494 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e489), _e491, vec3((1f + (select(1.2f, 1f, (_e494 < 0f)) * _e494)))), vec3<f32>(0f, 0f, 0f));
let _e504 = given.uMist[3u];
if (_e504 > 0f) {
let _e507 = (*p_1)[1u];
let _e509 = clamp((0.5f + _e507), 0f, 1f);
let _e511 = given.uMistFrom;
if (_e511 < 0f) {
phi_7609_ = mix(1f, (1f - _e509), -(_e511));
} else {
phi_7609_ = mix(1f, _e509, _e511);
}
let _e518 = phi_7609_;
let _e519 = (*c_5);
let _e521 = given.uMist;
(*c_5) = mix(_e519, _e521.xyz, vec3(clamp((_e504 * mix(1f, (1.4f * _e518), abs(_e511))), 0f, 1f)));
}
let _e530 = (*c_5);
let _e532 = given.uEdge;
let _e533 = (*p_1);
return (_e530 * (1f - (_e532 * smoothstep(0.3f, 1.05f, length((_e533 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e424 = (*p_2);
let _e425 = floor(_e424);
let _e426 = (*p_2);
let _e427 = fract(_e426);
f = ((_e427 * _e427) * (vec2<f32>(3f, 3f) - (_e427 * 2f)));
param_5 = _e425;
let _e432 = hash21_f((&param_5));
param_6 = (_e425 + vec2<f32>(1f, 0f));
let _e434 = hash21_f((&param_6));
let _e436 = f[0u];
param_7 = (_e425 + vec2<f32>(0f, 1f));
let _e439 = hash21_f((&param_7));
param_8 = (_e425 + vec2<f32>(1f, 1f));
let _e441 = hash21_f((&param_8));
let _e442 = f[0u];
let _e445 = f[1u];
return mix(mix(_e432, _e434, _e436), mix(_e439, _e441, _e442), _e445);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e419 = (*a);
let _e420 = cos(_e419);
let _e421 = (*a);
let _e422 = sin(_e421);
return mat2x2<f32>(vec2<f32>(_e420, -(_e422)), vec2<f32>(_e422, _e420));
}
fn sbBurr_f(fc: ptr<function, vec2<f32>>) -> f32 {
var param_9: f32;
var param_10: vec2<f32>;
var phi_7089_: f32;
var phi_7088_: i32;
var local: f32;
var local_1: f32;
let _e421 = (*fc);
let _e424 = given.uRes[1u];
phi_7089_ = 0f;
phi_7088_ = 0i;
loop {
let _e430 = phi_7089_;
let _e432 = phi_7088_;
local = _e430;
if (_e432 < 4i) {
let _e434 = f32(_e432);
param_9 = (0.31f + (0.785f * _e434));
let _e437 = rot_f((&param_9));
param_10 = (((_e437 * (_e421 / vec2(max(1f, (_e424 * 0.0013157895f))))) * vec2<f32>(0.25f, 1.27f)) + vec2((31.7f * _e434)));
let _e443 = noise_f((&param_10));
local_1 = (_e430 + _e443);
continue;
} else {
break;
}
continuing {
let _e451 = local_1;
phi_7089_ = _e451;
phi_7088_ = (_e432 + 1i);
}
}
let _e447 = local;
return smoothstep(1.1f, 2.9f, _e447);
}
fn sbStroke_f(p_3: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, wide: ptr<function, f32>) -> f32 {
var d: vec2<f32>;
var param_11: vec2<f32>;
let _e424 = (*b);
let _e425 = (*a_1);
let _e426 = (_e424 - _e425);
d = _e426;
let _e427 = dot(_e426, _e426);
let _e428 = (*p_3);
let _e429 = (*a_1);
let _e432 = (dot((_e428 - _e429), _e426) / _e427);
let _e433 = (*p_3);
let _e434 = (*a_1);
let _e437 = d[1u];
let _e440 = d[0u];
let _e445 = (*wide);
let _e448 = (1f - _e432);
let _e450 = ((dot((_e433 - _e434), vec2<f32>(-(_e437), _e440)) / sqrt(_e427)) + (((_e445 * 1.2f) * _e432) * _e448));
let _e451 = (*wide);
let _e456 = (_e451 * sqrt(max(((4f * _e432) * _e448), 0f)));
let _e458 = sbPx;
let _e460 = sbPx;
let _e471 = (*wide);
param_11 = vec2<f32>((_e432 * 5f), ((_e450 / _e471) * 5f));
let _e475 = noise_f((&param_11));
return ((((1f - smoothstep(((_e456 * 0.35f) - _e458), (_e456 + _e460), abs(_e450))) * smoothstep(0f, 0.1f, _e432)) * (1f - smoothstep(0.5f, 1f, _e432))) * (0.72f + (0.28f * _e475)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e419 = (*x);
let _e421 = (clamp(_e419, 0f, 1f) * 15f);
let _e423 = i32(floor(_e421));
let _e426 = given.uBands[_e423];
let _e431 = given.uBands[min((_e423 + 1i), 15i)];
return mix(_e426, _e431, fract(_e421));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e419 = (*k);
(*k) = clamp(_e419, 0f, 4f);
let _e421 = (*k);
let _e423 = i32(floor(_e421));
let _e426 = given.uKind[_e423];
let _e431 = given.uKind[min((_e423 + 1i), 4i)];
let _e432 = (*k);
return mix(_e426, _e431, vec3(fract(_e432)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_312_: bool;
var phi_319_: bool;
var phi_326_: bool;
let _e420 = (*uv)[0u];
let _e421 = (_e420 < 0f);
phi_312_ = _e421;
if !(_e421) {
let _e423 = (*uv)[0u];
phi_312_ = (_e423 > 1f);
}
let _e426 = phi_312_;
phi_319_ = _e426;
if !(_e426) {
let _e429 = (*uv)[1u];
phi_319_ = (_e429 < 0f);
}
let _e432 = phi_319_;
phi_326_ = _e432;
if !(_e432) {
let _e435 = (*uv)[1u];
phi_326_ = (_e435 > 1f);
}
let _e438 = phi_326_;
if _e438 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e439 = (*uv);
let _e440 = textureSample(uMapT, uMapS, _e439);
return _e440;
}
fn sbBell_f(x_1: ptr<function, f32>) -> f32 {
let _e419 = (*x_1);
let _e421 = (*x_1);
return exp((-(_e419) * _e421));
}
fn sbShade_f(kind: ptr<function, f32>, s: ptr<function, f32>, x_2: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: vec2<f32>;
var pm: vec4<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var phi_7358_: f32;
var phi_7359_: f32;
var phi_7369_: f32;
var phi_7365_: f32;
var phi_4166_: bool;
var phi_7370_: f32;
var phi_7375_: f32;
var phi_7373_: f32;
var phi_7376_: f32;
var phi_7381_: f32;
var phi_7386_: f32;
var phi_7385_: f32;
var phi_7382_: f32;
var phi_7387_: f32;
var phi_7388_: f32;
var phi_7392_: f32;
var phi_7389_: vec3<f32>;
var phi_7394_: f32;
var phi_7390_: f32;
var phi_4670_: bool;
var phi_7403_: f32;
var phi_7402_: f32;
var phi_7404_: f32;
var phi_7401_: f32;
var phi_7405_: f32;
let _e453 = given.uPad;
let _e455 = (1f + (1.3f * _e453));
let _e456 = sbMany;
let _e457 = (_e456 * 0.16666667f);
let _e458 = (*x_2);
let _e461 = given.uLoop;
let _e467 = given.uTime;
let _e471 = (((_e458 - 0.1f) + (0.16f * sin((6.2831855f * _e461)))) + (0.14f * sin((_e467 * 0.07f))));
let _e472 = (*x_2);
let _e474 = (*k_1);
let _e476 = (*s);
param_12 = vec2<f32>((_e472 * 9f), ((_e474 * 5f) + (_e476 * 8f)));
let _e480 = noise_f((&param_12));
let _e482 = given.uSpace;
let _e485 = (*k_1);
let _e487 = pow((0.62f + (0.22f * _e482)), (_e485 / _e457));
let _e488 = sbWd;
param_13 = (_e471 / (0.8f * _e488));
let _e491 = sbBell_f((&param_13));
let _e493 = (*k_1);
let _e494 = sbMany;
let _e497 = (*k_1);
let _e498 = sbMany;
let _e502 = given.uPhrase;
let _e507 = given.uCue;
let _e509 = (*k_1);
let _e511 = sbMany;
let _e515 = (*kind);
if (_e515 > 1.5f) {
let _e517 = (*s);
let _e519 = (*k_1);
phi_7358_ = exp((-(_e517) / (0.07f + (0.02f * _e519))));
} else {
let _e524 = (*s);
let _e525 = (*k_1);
phi_7358_ = exp((_e524 / ((0.04f + (0.01f * _e525)) * (0.6f + (0.8f * _e480)))));
}
let _e534 = phi_7358_;
let _e535 = (*kind);
if (_e535 > 1.5f) {
let _e537 = (*s);
phi_7359_ = exp((-(_e537) / (0.26f * _e455)));
} else {
let _e542 = (*s);
phi_7359_ = (0.75f * exp((_e542 / (0.1f * _e455))));
}
let _e548 = phi_7359_;
let _e559 = (*kind);
let _e562 = sbWd;
param_14 = (_e471 / (1.3f * _e562));
let _e565 = sbBell_f((&param_14));
let _e571 = given.uDrone;
let _e576 = (*kind);
phi_7369_ = _e491;
phi_7365_ = (((((0.95f * _e487) + (0.6f * smoothstep(((_e493 / _e494) - 0.1f), ((_e497 / _e498) + 0.3f), _e502))) + (((0.5f * _e507) * _e509) / (_e511 - 1f))) * (((0.55f * _e534) * (0.12f + _e491)) + (((0.4f * _e548) * _e491) * (0.7f + (0.6f * _e480))))) + ((((select(0.035f, 0.07f, (_e559 > 1.5f)) * _e565) * _e487) * (0.5f + _e480)) * (1f + (1.5f * _e571))));
if (_e576 > 2.5f) {
let _e579 = (*x_2);
let _e581 = (*s);
let _e583 = (*k_1);
param_15 = vec2<f32>((_e579 * 7f), ((_e581 * 9f) + _e583));
let _e586 = noise_f((&param_15));
let _e588 = (*s);
phi_7369_ = 0.4f;
phi_7365_ = (((0.05f * _e487) * _e586) * exp((_e588 * 1.6666666f)));
}
let _e593 = phi_7369_;
let _e595 = phi_7365_;
let _e596 = (*x_2);
let _e597 = sbW;
let _e600 = ((_e596 / (2f * _e597)) + 0.5f);
let _e601 = (_e600 * 16f);
let _e602 = fract(_e601);
let _e603 = (_e602 - 0.5f);
pm = vec4<f32>(0f, 0f, 0f, 0f);
let _e604 = sbPale;
let _e605 = sbBack;
let _e607 = sbLamp;
let _e609 = sbDye;
let _e611 = ((((_e604 + _e605) + _e607) + _e609) > 0f);
phi_4166_ = _e611;
if !(_e611) {
let _e615 = given.uOwn[4i];
phi_4166_ = (_e615 < 0f);
}
let _e618 = phi_4166_;
phi_7394_ = _e480;
phi_7390_ = _e595;
if _e618 {
let _e619 = (*k_1);
let _e621 = sbMany;
param_16 = vec2<f32>(_e600, ((_e619 + 0.5f) / _e621));
let _e624 = piece_f((&param_16));
pm = _e624;
let _e627 = given.uOwn[4i];
let _e629 = max(-(_e627), 0f);
let _e630 = (*k_1);
let _e631 = sbMany;
let _e634 = (_e630 / max((_e631 - 1f), 1f));
let _e635 = (*kind);
if (_e635 > 2.5f) {
let _e637 = (*x_2);
let _e639 = (*s);
let _e641 = (*k_1);
param_17 = vec2<f32>((_e637 * 7f), ((_e639 * 9f) + _e641));
let _e644 = noise_f((&param_17));
let _e647 = sbPale;
phi_7385_ = mix(_e595, (0.24f + (0.1f * _e644)), _e647);
phi_7382_ = _e644;
} else {
let _e650 = pm[3u];
let _e652 = sbGain;
let _e653 = (clamp(_e650, 0f, 1f) * _e652);
let _e654 = sbTd;
let _e655 = (*s);
let _e657 = max((_e654 - _e655), 0f);
let _e660 = exp((_e657 * -6.25f));
let _e661 = sbPale;
phi_7375_ = _e595;
if (_e661 > 0f) {
let _e663 = (*kind);
if (_e663 > 1.5f) {
phi_7370_ = ((((0.93f - (0.34f * _e660)) - (0.06f * _e480)) - (0.2f * _e653)) - (0.1f * (1f - _e593)));
} else {
let _e676 = (*s);
let _e683 = (*s);
phi_7370_ = (((((0.52f + (0.14f * _e480)) + (0.2f * exp((_e676 * 20f)))) - (0.12f * _e653)) + (0.2f * _e683)) + (0.12f * _e593));
}
let _e689 = phi_7370_;
let _e690 = sbPale;
phi_7375_ = mix(_e595, _e689, _e690);
}
let _e693 = phi_7375_;
phi_7376_ = _e693;
if (_e629 > 0f) {
let _e695 = (*x_2);
let _e697 = (*k_1);
let _e700 = (*s);
param_18 = vec2<f32>(((_e695 * 1.6f) + (_e697 * 7f)), (_e700 * 1.5f));
let _e703 = noise_f((&param_18));
let _e705 = (*x_2);
let _e707 = (*s);
let _e709 = (*k_1);
param_19 = vec2<f32>((_e705 * 5f), ((_e707 * 5f) + (_e709 * 3f)));
let _e713 = noise_f((&param_19));
let _e716 = (*x_2);
let _e718 = (*k_1);
param_20 = vec2<f32>((_e716 * 2.2f), ((_e718 * 9f) + 3f));
let _e722 = noise_f((&param_20));
let _e724 = (*x_2);
let _e726 = (*k_1);
param_21 = vec2<f32>((_e724 * 9f), (_e726 * 3f));
let _e729 = noise_f((&param_21));
let _e731 = ((0.13f * _e722) * mix(0.5f, 1.2f, _e729));
let _e733 = (*kind);
if (_e733 > 1.5f) {
let _e739 = (*s);
phi_7373_ = ((((0.42f + (0.3f * ((_e703 * 0.7f) + (0.3f * _e713)))) + (0.22f * _e593)) * mix(0.75f, 1f, smoothstep(0f, 0.16f, _e739))) * (1f - (0.4f * _e660)));
} else {
let _e750 = (*s);
let _e753 = (*s);
phi_7373_ = (((0.34f + (0.3f * _e593)) * smoothstep((-0.07f - _e731), (-0.05f - _e731), _e750)) * (1f + ((0.6f * _e753) / (0.05f + _e731))));
}
let _e759 = phi_7373_;
let _e762 = sbPale;
let _e768 = sbPale;
let _e773 = sbPale;
let _e782 = (*s);
let _e784 = (*kind);
phi_7376_ = mix(_e693, max((_e693 * 0.6f), ((_e759 * ((mix((0.5f + (0.5f * _e487)), 1f, _e762) * (0.85f + (0.4f * _e571))) - ((0.18f * _e653) * _e768))) + (((1f - _e773) * 0.16f) * _e653))), (_e629 * mix(1f, smoothstep((-0.08f - _e731), (-0.030000001f - _e731), _e782), select(1f, 0f, (_e784 > 1.5f)))));
}
let _e791 = phi_7376_;
let _e792 = sbBack;
phi_7386_ = _e791;
if (_e792 > 0f) {
let _e794 = (*x_2);
let _e795 = sbW;
let _e797 = sbW;
param_22 = (_e794 / ((0.34f * _e795) + ((0.5f * _e797) * (1f - _e634))));
let _e803 = sbBell_f((&param_22));
let _e809 = given.uLevel;
let _e814 = ((_e803 * (0.3f + ((0.7f * _e634) * _e634))) * ((0.8f + (0.2f * _e809)) + (0.3f * _e507)));
let _e815 = (*kind);
if (_e815 > 1.5f) {
let _e821 = (*s);
let _e828 = (*s);
phi_7381_ = (((0.2f * _e791) + ((_e814 * (0.62f + (0.3f * _e480))) * (0.55f + (0.45f * smoothstep(0f, 0.1f, _e821))))) + ((_e814 * 0.5f) * exp((_e828 * -33.333336f))));
} else {
let _e836 = (*s);
phi_7381_ = ((_e791 * 0.25f) + ((0.05f * _e814) * exp((_e836 * 16.666668f))));
}
let _e842 = phi_7381_;
let _e843 = sbBack;
phi_7386_ = mix(_e791, _e842, _e843);
}
let _e846 = phi_7386_;
phi_7385_ = _e846;
phi_7382_ = _e480;
}
let _e848 = phi_7385_;
let _e850 = phi_7382_;
let _e851 = sbLamp;
phi_7392_ = _e848;
if (_e851 > 0f) {
let _e854 = given.uLevel;
let _e864 = (((0.55f + (0.25f * _e854)) + (0.3f * smoothstep((_e634 - 0.2f), (_e634 + 0.2f), _e502))) * (0.8f + (0.4f * _e850)));
let _e865 = (*kind);
if (_e865 > 2.5f) {
let _e867 = (*s);
let _e869 = abs((_e867 + 0.1f));
phi_7388_ = (0.05f + (0.1f * exp((_e869 * -10f))));
} else {
let _e875 = (*kind);
if (_e875 > 1.5f) {
let _e879 = (*s);
let _e880 = sbTd;
let _e882 = sbTd;
phi_7387_ = ((_e848 * 0.3f) + ((_e864 * 0.85f) * exp(((_e879 - _e880) / (0.3f * _e882)))));
} else {
let _e889 = (*s);
let _e893 = (*s);
let _e895 = sbTh;
phi_7387_ = (((_e864 * 1.25f) * (1f - smoothstep(-0.06f, -0.02f, _e889))) * exp(((_e893 + 0.05f) / (0.45f * _e895))));
}
let _e901 = phi_7387_;
phi_7388_ = _e901;
}
let _e903 = phi_7388_;
let _e904 = sbLamp;
phi_7392_ = mix(_e848, _e903, _e904);
}
let _e907 = phi_7392_;
let _e908 = sbDye;
if (_e908 > 0f) {
let _e910 = sbHue;
let _e911 = (*k_1);
param_23 = (3f * abs(((fract(((((_e911 * 0.5f) / _e457) * 0.34f) + 0.1f)) * 2f) - 1f)));
let _e921 = kindColour_f((&param_23));
let _e923 = pm[3u];
if (_e923 > 0.02f) {
let _e925 = pm;
let _e927 = pm[3u];
phi_7389_ = (_e925.xyz / vec3(_e927));
} else {
let _e932 = given.uKind[0i];
phi_7389_ = _e932;
}
let _e934 = phi_7389_;
let _e935 = pm[3u];
let _e941 = sbDye;
sbHue = mix(_e910, mix(_e921, _e934, vec3((clamp((_e935 * 1.6f), 0f, 1f) * 0.85f))), vec3(_e941));
}
phi_7394_ = _e850;
phi_7390_ = _e907;
}
let _e945 = phi_7394_;
let _e947 = phi_7390_;
let _e948 = sbPale;
let _e950 = (1f - (1.75f * _e948));
let _e951 = (*kind);
if (_e951 > 2.5f) {
return _e947;
}
let _e953 = (*kind);
if (_e953 > 1.5f) {
param_24 = ((_e603 + (0.3f * (_e945 - 0.5f))) * 5f);
let _e959 = sbBell_f((&param_24));
let _e961 = (*s);
param_25 = _e600;
let _e966 = band_f((&param_25));
let _e969 = sbGain;
let _e974 = (*k_1);
let _e976 = sbMany;
param_26 = vec2<f32>(_e600, ((_e974 + 0.5f) / _e976));
let _e979 = piece_f((&param_26));
let _e983 = (*s);
let _e992 = sbGain;
let _e997 = ((_e947 + ((((((_e950 * _e959) * exp((_e961 * -3.3333333f))) * _e966) * 0.3f) * _e969) * _e487)) + ((((((max(_e950, 0f) * clamp(_e979.w, 0f, 1f)) * exp((_e983 * -2.5f))) * (0.6f + (0.6f * _e945))) * 0.3f) * _e992) * (0.4f + (0.6f * _e487))));
let _e998 = sbPlain;
let _e999 = !(_e998);
phi_4670_ = _e999;
if !(_e999) {
let _e1003 = given.uOwn[5i];
phi_4670_ = (_e1003 > 0f);
}
let _e1006 = phi_4670_;
phi_7402_ = _e997;
if _e1006 {
let _e1007 = (*k_1);
let _e1008 = sbMany;
let _e1011 = given.uOwn[7i];
phi_7403_ = _e997;
if (_e1007 == floor((_e1008 * select(0.2f, 0.6f, (_e1011 > 0f))))) {
let _e1018 = given.uHits;
let _e1020 = (*x_2);
let _e1021 = sbWd;
let _e1023 = (*s);
let _e1025 = sbTd;
let _e1028 = sbTd;
param_27 = vec2<f32>((_e1020 / _e1021), _e1023);
param_28 = vec2<f32>(-0.95f, (0.5f * _e1025));
param_29 = vec2<f32>(0.9f, (0.3f * _e1028));
param_30 = 0.09f;
let _e1031 = sbStroke_f((&param_27), (&param_28), (&param_29), (&param_30));
let _e1033 = (*x_2);
let _e1034 = sbWd;
param_31 = (_e1033 / _e1034);
let _e1036 = sbBell_f((&param_31));
let _e1038 = (*s);
let _e1039 = sbTd;
param_32 = ((_e1038 / _e1039) - 0.5f);
let _e1042 = sbBell_f((&param_32));
phi_7403_ = (_e997 + ((_e950 * _e1018) * ((0.8f * _e1031) + ((0.35f * _e1036) * _e1042))));
}
let _e1048 = phi_7403_;
phi_7402_ = _e1048;
}
let _e1050 = phi_7402_;
phi_7401_ = _e1050;
} else {
let _e1051 = (*k_1);
phi_7404_ = _e947;
if (_e1051 == 1f) {
let _e1054 = given.uHits;
let _e1056 = (*x_2);
let _e1057 = (*s);
param_33 = vec2<f32>(_e1056, _e1057);
param_34 = vec2<f32>(-0.95f, -0.33f);
param_35 = vec2<f32>(0.9f, -0.23f);
param_36 = 0.09f;
let _e1059 = sbStroke_f((&param_33), (&param_34), (&param_35), (&param_36));
let _e1062 = (*x_2);
param_37 = (_e1062 * 1.1111112f);
let _e1064 = sbBell_f((&param_37));
let _e1066 = (*s);
param_38 = ((_e1066 + 0.28f) * 4.5454545f);
let _e1069 = sbBell_f((&param_38));
phi_7404_ = (_e947 + (_e950 * (((_e1054 * 0.9f) * _e1059) + (((_e1054 * 0.2f) * _e1064) * _e1069))));
}
let _e1075 = phi_7404_;
phi_7401_ = _e1075;
}
let _e1077 = phi_7401_;
let _e1078 = (*k_1);
let _e1080 = (*kind);
phi_7405_ = _e1077;
if ((_e1078 == 0f) && (_e1080 > 1.5f)) {
let _e1084 = given.uHits;
let _e1087 = (*s);
let _e1088 = sbTd;
let _e1093 = (*x_2);
param_39 = (_e1093 * 1.1111112f);
let _e1095 = sbBell_f((&param_39));
phi_7405_ = (_e1077 + ((((_e950 * _e1084) * 0.4f) * exp(((_e1087 - _e1088) * 2.2222223f))) * _e1095));
}
let _e1099 = phi_7405_;
let _e1101 = given.uKeys;
let _e1104 = (*k_1);
param_40 = vec2<f32>(floor(_e601), _e1104);
let _e1106 = hash21_f((&param_40));
let _e1112 = (*s);
let _e1113 = (*s);
return (_e1099 + ((((_e950 * _e1101) * step(0.5f, _e1106)) * exp(((((0.5f - _e602) * _e603) * 90f) - ((_e1112 * _e1113) * 1500f)))) * 0.9f));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_41: vec2<f32>;
var param_42: vec2<f32>;
let _e421 = (*p_4);
param_41 = _e421;
let _e422 = hash21_f((&param_41));
let _e423 = (*p_4);
param_42 = ((_e423 + vec2(_e422)) + vec2<f32>(17.3f, 17.3f));
let _e427 = hash21_f((&param_42));
return vec2<f32>(_e422, _e427);
}
fn sbWear_f(x_3: ptr<function, f32>) -> f32 {
var param_43: f32;
let _e420 = (*x_3);
param_43 = ((_e420 - 0.1f) * 1.6129032f);
let _e423 = sbBell_f((&param_43));
let _e425 = (*x_3);
return ((0.11f * _e423) + (0.004f * sin(((_e425 * 5f) + 1f))));
}
fn sbSteps_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, s_1: ptr<function, f32>, x_4: ptr<function, f32>, k_2: ptr<function, f32>, kind_1: ptr<function, f32>) -> f32 {
var param_44: f32;
var P: vec3<f32>;
var h_1: vec2<f32>;
var param_45: vec2<f32>;
var fw: vec2<f32>;
var o: vec3<f32>;
var d_1: vec3<f32>;
var q_1: vec3<f32>;
var param_46: f32;
var param_47: f32;
var q_2: vec3<f32>;
var q_3: vec3<f32>;
var phi_7276_: f32;
var phi_7272_: f32;
var phi_7269_: i32;
var phi_7270_: vec2<f32>;
var phi_7298_: f32;
var phi_3716_: bool;
var phi_3727_: bool;
var phi_3744_: bool;
var phi_7285_: f32;
var phi_7282_: f32;
var phi_7294_: f32;
var phi_7281_: f32;
var phi_3782_: bool;
var phi_7302_: f32;
var phi_7303_: f32;
var phi_3840_: bool;
var phi_7317_: f32;
var phi_7316_: f32;
var phi_7314_: f32;
var phi_3927_: bool;
var phi_7356_: f32;
var phi_7355_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
let _e436 = sbW;
param_44 = _e436;
let _e437 = sbWear_f((&param_44));
let _e438 = sbTd;
let _e439 = sbTurn;
let _e443 = (_e438 * (1f + (2.2f * abs(_e439))));
let _e444 = sbTh;
let _e446 = sbTurn;
let _e450 = sbLoose;
let _e452 = sbSlab;
let _e453 = mix((((_e444 + 0.13f) + (4f * abs(_e446))) + _e450), 0.17f, _e452);
P = vec3<f32>(0f, 0f, 0f);
(*kind_1) = 0f;
(*k_2) = 0f;
(*x_4) = 0f;
(*s_1) = 0f;
phi_7276_ = 10000f;
phi_7272_ = 0f;
phi_7269_ = 0i;
loop {
let _e455 = phi_7276_;
let _e457 = phi_7272_;
let _e459 = phi_7269_;
local_2 = _e455;
if (_e459 < 14i) {
let _e461 = sbN;
if (_e459 >= _e461) {
break;
}
let _e463 = f32(_e459);
let _e465 = sbTh;
let _e466 = ((_e463 + 1f) * _e465);
let _e467 = sbW;
let _e468 = sbLoose;
if (_e468 > 0f) {
param_45 = vec2<f32>((_e463 + 4f), 3f);
let _e472 = hash22_f((&param_45));
phi_7270_ = (_e472 - vec2<f32>(0.5f, 0.5f));
} else {
phi_7270_ = vec2<f32>(0f, 0f);
}
let _e475 = phi_7270_;
h_1 = _e475;
let _e476 = sbLoose;
let _e479 = h_1[1u];
let _e481 = (_e457 + ((_e476 * 0.75f) * _e479));
let _e482 = sbLoose;
let _e485 = h_1[0u];
let _e490 = (_e467 * (1f - ((_e482 * 0.55f) * fract((_e485 * 17.3f)))));
let _e493 = vec2<f32>(sin(_e481), cos(_e481));
fw = _e493;
let _e494 = (*ro);
let _e495 = P;
let _e496 = (_e494 - _e495);
o = _e496;
let _e497 = (*rd);
d_1 = _e497;
let _e498 = _e496.xz;
let _e500 = fw[1u];
let _e502 = fw[0u];
let _e505 = dot(_e498, vec2<f32>(_e500, -(_e502)));
let _e506 = dot(_e498, _e493);
o[0u] = _e505;
o[2u] = _e506;
let _e510 = _e497.xz;
let _e511 = fw[1u];
let _e512 = fw[0u];
let _e515 = dot(_e510, vec2<f32>(_e511, -(_e512)));
let _e516 = dot(_e510, _e493);
d_1[0u] = _e515;
d_1[2u] = _e516;
let _e520 = sbLoose;
let _e522 = h_1[0u];
let _e524 = o[0u];
o[0u] = (_e524 - ((_e520 * 2.1f) * _e522));
let _e526 = sbArc;
let _e527 = d_1[0u];
let _e529 = d_1[0u];
let _e531 = d_1[2u];
let _e532 = sbArc;
let _e534 = o[0u];
let _e536 = d_1[0u];
let _e538 = (_e531 + (((2f * _e532) * _e534) * _e536));
let _e539 = o[2u];
let _e540 = sbArc;
let _e541 = o[0u];
let _e543 = o[0u];
let _e545 = (_e539 + ((_e540 * _e541) * _e543));
let _e549 = ((_e538 * _e538) - ((4f * ((_e526 * _e527) * _e529)) * _e545));
phi_7294_ = 9f;
phi_7281_ = _e455;
if (_e549 > 0f) {
let _e555 = (_e538 + (select(1f, -1f, (_e538 < 0f)) * sqrt(_e549)));
let _e560 = ((-2f * _e545) / select(_e555, 0.00001f, (abs(_e555) < 0.00001f)));
let _e561 = o;
let _e562 = d_1;
q_1 = (_e561 + (_e562 * _e560));
phi_7298_ = 9f;
if (_e538 > 0f) {
let _e567 = q_1[0u];
phi_7298_ = clamp(_e567, -(_e490), _e490);
}
let _e571 = phi_7298_;
let _e573 = q_1[1u];
let _e574 = (_e573 - _e466);
let _e577 = ((_e560 > 0.02f) && (_e560 < _e455));
phi_3716_ = _e577;
if _e577 {
let _e579 = q_1[0u];
phi_3716_ = (abs(_e579) < _e490);
}
let _e583 = phi_3716_;
let _e585 = (_e583 && (_e574 < 0f));
phi_3727_ = _e585;
if _e585 {
phi_3727_ = (_e574 > (-0.2f - _e453));
}
let _e590 = phi_3727_;
phi_7282_ = _e455;
if _e590 {
let _e592 = q_1[0u];
param_46 = _e592;
let _e593 = sbWear_f((&param_46));
let _e594 = (_e574 + _e593);
let _e595 = (_e594 < 0f);
phi_3744_ = _e595;
if _e595 {
phi_3744_ = (_e594 > -(_e453));
}
let _e599 = phi_3744_;
phi_7285_ = _e455;
if _e599 {
(*s_1) = _e594;
let _e600 = q_1[0u];
(*x_4) = _e600;
(*k_2) = _e463;
(*kind_1) = 1f;
phi_7285_ = _e560;
}
let _e602 = phi_7285_;
phi_7282_ = _e602;
}
let _e604 = phi_7282_;
phi_7294_ = _e571;
phi_7281_ = _e604;
}
let _e606 = phi_7294_;
let _e608 = phi_7281_;
let _e610 = d_1[1u];
phi_7316_ = _e608;
if (_e610 < -0.0001f) {
let _e613 = (*ro)[1u];
let _e615 = d_1[1u];
let _e616 = ((_e466 - _e613) / _e615);
let _e617 = (_e616 < _e608);
phi_3782_ = _e617;
if _e617 {
let _e618 = o[0u];
let _e619 = d_1[0u];
phi_3782_ = (abs((_e618 + (_e619 * _e616))) < (_e490 + 0.5f));
}
let _e626 = phi_3782_;
phi_7303_ = _e616;
if _e626 {
if (_e606 > 8f) {
let _e628 = o[0u];
let _e629 = d_1[0u];
phi_7302_ = (_e628 + (_e629 * _e616));
} else {
phi_7302_ = _e606;
}
let _e633 = phi_7302_;
param_47 = _e633;
let _e634 = sbWear_f((&param_47));
let _e636 = (*ro)[1u];
let _e638 = d_1[1u];
phi_7303_ = (((_e466 - _e634) - _e636) / _e638);
}
let _e641 = phi_7303_;
let _e642 = o;
let _e643 = d_1;
q_2 = (_e642 + (_e643 * _e641));
let _e647 = q_2[2u];
let _e648 = sbArc;
let _e650 = q_2[0u];
let _e652 = q_2[0u];
let _e654 = (_e647 + ((_e648 * _e650) * _e652));
let _e657 = ((_e641 > 0.02f) && (_e641 < _e608));
phi_3840_ = _e657;
if _e657 {
let _e658 = q_2[0u];
phi_3840_ = (abs(_e658) < _e490);
}
let _e662 = phi_3840_;
phi_7317_ = _e608;
if ((_e662 && (_e654 > -0.09f)) && (_e654 < _e443)) {
(*s_1) = max(_e654, 0f);
let _e668 = q_2[0u];
(*x_4) = _e668;
(*k_2) = _e463;
(*kind_1) = 2f;
phi_7317_ = _e641;
}
let _e670 = phi_7317_;
phi_7316_ = _e670;
}
let _e672 = phi_7316_;
let _e673 = d_1[0u];
phi_7355_ = _e672;
if (abs(_e673) > 0.00001f) {
let _e676 = d_1[0u];
if (_e676 < 0f) {
phi_7314_ = _e490;
} else {
phi_7314_ = -(_e490);
}
let _e680 = phi_7314_;
let _e681 = o[0u];
let _e683 = d_1[0u];
let _e684 = ((_e680 - _e681) / _e683);
let _e685 = o;
let _e686 = d_1;
q_3 = (_e685 + (_e686 * _e684));
let _e690 = q_3[2u];
let _e691 = sbArc;
let _e694 = (_e690 + ((_e691 * _e680) * _e680));
let _e696 = q_3[1u];
let _e698 = ((_e696 - _e466) + _e437);
let _e707 = (((((_e684 > 0.02f) && (_e684 < _e672)) && (_e694 > 0f)) && (_e694 < _e443)) && (_e698 < 0f));
phi_3927_ = _e707;
if _e707 {
phi_3927_ = (_e698 > -(_e453));
}
let _e711 = phi_3927_;
phi_7356_ = _e672;
if _e711 {
(*s_1) = _e698;
(*x_4) = _e694;
(*k_2) = _e463;
(*kind_1) = 3f;
phi_7356_ = _e684;
}
let _e713 = phi_7356_;
phi_7355_ = _e713;
}
let _e715 = phi_7355_;
let _e719 = sbTd;
let _e721 = P;
let _e723 = (_e721.xz + (vec2<f32>(sin(_e457), cos(_e457)) * _e719));
P[0u] = _e723.x;
P[2u] = _e723.y;
let _e728 = sbTurn;
local_3 = _e715;
local_4 = (_e457 + _e728);
continue;
} else {
break;
}
continuing {
let _e735 = local_3;
phi_7276_ = _e735;
let _e738 = local_4;
phi_7272_ = _e738;
phi_7269_ = (_e459 + 1i);
}
}
let _e732 = local_2;
return _e732;
}
fn sbStair_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var ro_1: vec3<f32>;
var ta: vec3<f32>;
var rd_1: vec3<f32>;
var e: vec3<f32>;
var q_4: vec3<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var q_5: vec3<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var P_1: vec3<f32>;
var fw_1: vec2<f32>;
var q_6: vec3<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var phi_7406_: f32;
var phi_4918_: bool;
var phi_4924_: bool;
var phi_7488_: f32;
var phi_7474_: f32;
var phi_7460_: f32;
var phi_7443_: f32;
var phi_7410_: f32;
var phi_7407_: i32;
var phi_5138_: bool;
var phi_5149_: bool;
var phi_7589_: f32;
var phi_7581_: f32;
var phi_7573_: f32;
var phi_7565_: f32;
var phi_7546_: f32;
var phi_5164_: bool;
var phi_5194_: bool;
var phi_5203_: bool;
var phi_7592_: f32;
var phi_7584_: f32;
var phi_7576_: f32;
var phi_7568_: f32;
var phi_7560_: f32;
var phi_7587_: f32;
var phi_7579_: f32;
var phi_7571_: f32;
var phi_7563_: f32;
var phi_7559_: f32;
var phi_7408_: f32;
var local_5: f32;
var phi_5256_: bool;
var phi_5264_: bool;
var phi_5278_: bool;
var phi_7512_: f32;
var phi_7483_: f32;
var phi_7469_: f32;
var phi_7455_: f32;
var phi_7511_: f32;
var phi_7482_: f32;
var phi_7468_: f32;
var phi_7454_: f32;
var phi_7437_: f32;
var phi_7428_: f32;
var phi_7421_: bool;
var phi_7417_: f32;
var phi_7414_: f32;
var phi_7419_: f32;
var phi_7418_: f32;
var phi_7434_: f32;
var phi_7451_: f32;
var phi_7435_: f32;
var phi_7501_: f32;
var phi_7495_: vec2<f32>;
var phi_7533_: f32;
var phi_7532_: f32;
var phi_7504_: f32;
var phi_7522_: f32;
var phi_7539_: f32;
var phi_7542_: f32;
var phi_7541_: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e458 = sbHalf;
let _e460 = min(1f, (_e458 * 1.6666666f));
let _e461 = (*p_5);
let _e462 = (1f - _e460);
(*p_5) = ((_e461 + vec2<f32>((0.02f - (0.28f * _e462)), (-0.035f + (0.16f * _e462)))) / vec2((0.2f + (0.8f * _e460))));
let _e475 = given.uOwn[0i];
let _e479 = given.uOwn[6i];
let _e480 = max(_e479, 0f);
let _e483 = given.uOwn[7i];
let _e484 = max(_e483, 0f);
if (_e475 > 0f) {
phi_7406_ = (-1.1f * _e475);
} else {
phi_7406_ = (-0.8f * _e475);
}
let _e489 = phi_7406_;
let _e490 = exp2(_e489);
sbTd = (0.95f * _e490);
sbTh = (0.5f * _e490);
sbWd = ((1f + (1.5f * _e480)) + ((0.2f * (_e490 - 1f)) * step(_e490, 1f)));
let _e500 = sbWd;
sbW = (1.4f * _e500);
sbMany = (6f + (8f * clamp((max(_e475, 0f) + _e484), 0f, 1f)));
let _e506 = sbMany;
sbN = i32(ceil(_e506));
let _e509 = sbMany;
sbMany = max(_e509, 2f);
sbTurn = (-0.43f * _e484);
sbArc = (0.13f * _e480);
sbSlab = max(-(_e479), 0f);
sbLoose = max(-(_e483), 0f);
let _e517 = (_e475 == 0f);
phi_4918_ = _e517;
if _e517 {
phi_4918_ = (_e479 == 0f);
}
let _e520 = phi_4918_;
phi_4924_ = _e520;
if _e520 {
phi_4924_ = (_e483 == 0f);
}
let _e523 = phi_4924_;
sbPlain = _e523;
ro_1 = vec3<f32>(3.1f, 2.2f, -3.5f);
ta = vec3<f32>(0.36f, 1.42f, 2f);
if (_e484 > 0f) {
let _e525 = sbTd;
let _e527 = (_e525 * -2.3255813f);
let _e530 = sbTh;
sbTh = (_e530 * (1f - (0.45f * _e484)));
let _e532 = ro_1;
let _e535 = vec3(_e484);
ro_1 = mix(_e532, vec3<f32>((_e527 + 2.2f), 6.6f, -5.2f), _e535);
let _e537 = ta;
ta = mix(_e537, vec3<f32>((_e527 + 0.05f), 1.5f, 0.1f), _e535);
let _e545 = sbW;
sbW = (_e545 * (1f - ((0.2f * _e484) * min(_e490, 1f))));
}
if (_e480 > 0f) {
let _e548 = ro_1;
let _e549 = vec3(_e480);
ro_1 = mix(_e548, vec3<f32>(0.5f, 3.3f, -5.4f), _e549);
let _e551 = ta;
ta = mix(_e551, vec3<f32>(0.05f, 1.25f, 2.2f), _e549);
}
let _e555 = given.uOwn[5i];
if (_e555 > 0f) {
let _e557 = ro_1;
let _e559 = ta[0u];
let _e562 = ta[2u];
let _e565 = vec3(_e555);
ro_1 = mix(_e557, vec3<f32>((_e559 + 0.9f), 9f, (_e562 - 1.6f)), _e565);
let _e567 = ta;
let _e568 = ta[0u];
let _e570 = ta[2u];
ta = mix(_e567, vec3<f32>((_e568 + 0.1f), 1f, (_e570 + 0.55f)), _e565);
}
if (_e555 < 0f) {
let _e575 = ro_1;
let _e577 = ta[0u];
let _e581 = ta[2u];
let _e585 = vec3(-(_e555));
ro_1 = mix(_e575, vec3<f32>(((_e577 * 0.2f) + 0.35f), 1.05f, (_e581 - 7f)), _e585);
let _e587 = ta;
let _e588 = ta[0u];
let _e590 = ta[2u];
ta = mix(_e587, vec3<f32>((_e588 * 0.3f), 1.5f, _e590), _e585);
}
let _e593 = ta;
let _e594 = ro_1;
let _e596 = normalize((_e593 - _e594));
let _e598 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e596));
let _e602 = (*p_5)[0u];
let _e606 = (*p_5)[1u];
let _e609 = normalize((((_e596 * 1.5f) + (_e598 * _e602)) + (cross(_e596, _e598) * _e606)));
rd_1 = _e609;
e = vec3<f32>(0f, 0f, 0f);
let _e610 = sbPlain;
if _e610 {
phi_7488_ = 0f;
phi_7474_ = 0f;
phi_7460_ = 0f;
phi_7443_ = 0f;
phi_7410_ = 10000f;
phi_7407_ = 0i;
loop {
let _e612 = phi_7488_;
let _e614 = phi_7474_;
let _e616 = phi_7460_;
let _e618 = phi_7443_;
let _e620 = phi_7410_;
let _e622 = phi_7407_;
local_5 = _e620;
local_11 = _e620;
local_12 = _e612;
local_13 = _e614;
local_14 = _e616;
local_15 = _e618;
if (_e622 < 6i) {
let _e624 = f32(_e622);
let _e625 = sbTd;
let _e626 = (_e624 * _e625);
let _e628 = sbTh;
let _e629 = ((_e624 + 1f) * _e628);
let _e631 = ro_1[2u];
let _e634 = rd_1[2u];
let _e635 = ((_e626 - _e631) / _e634);
let _e636 = ro_1;
q_4 = (_e636 + (_e609 * _e635));
let _e640 = q_4[1u];
let _e643 = q_4[0u];
param_48 = _e643;
let _e644 = sbWear_f((&param_48));
let _e645 = ((_e640 - _e629) + _e644);
let _e646 = (_e635 < _e620);
phi_5138_ = _e646;
if _e646 {
let _e647 = q_4[0u];
let _e649 = sbW;
phi_5138_ = (abs(_e647) < _e649);
}
let _e652 = phi_5138_;
let _e654 = (_e652 && (_e645 < 0f));
phi_5149_ = _e654;
if _e654 {
let _e655 = sbTh;
phi_5149_ = (_e645 > (-0.13f - _e655));
}
let _e660 = phi_5149_;
phi_7589_ = _e612;
phi_7581_ = _e614;
phi_7573_ = _e616;
phi_7565_ = _e618;
phi_7546_ = _e620;
if _e660 {
let _e661 = q_4[0u];
phi_7589_ = _e624;
phi_7581_ = _e661;
phi_7573_ = _e645;
phi_7565_ = 1f;
phi_7546_ = _e635;
}
let _e663 = phi_7589_;
let _e665 = phi_7581_;
let _e667 = phi_7573_;
let _e669 = phi_7565_;
let _e671 = phi_7546_;
let _e672 = (_e645 >= 0f);
phi_5164_ = _e672;
if _e672 {
let _e674 = rd_1[1u];
phi_5164_ = (_e674 < -0.0001f);
}
let _e677 = phi_5164_;
phi_7587_ = _e663;
phi_7579_ = _e665;
phi_7571_ = _e667;
phi_7563_ = _e669;
phi_7559_ = _e671;
if _e677 {
let _e678 = q_4[0u];
param_49 = _e678;
let _e679 = sbWear_f((&param_49));
let _e682 = ro_1[1u];
let _e685 = rd_1[1u];
let _e686 = (((_e629 - _e679) - _e682) / _e685);
let _e687 = ro_1;
q_4 = (_e687 + (_e609 * _e686));
let _e690 = (_e686 < _e671);
phi_5194_ = _e690;
if _e690 {
let _e691 = q_4[0u];
let _e693 = sbW;
phi_5194_ = (abs(_e691) < _e693);
}
let _e696 = phi_5194_;
phi_5203_ = _e696;
if _e696 {
let _e698 = q_4[2u];
let _e699 = sbTd;
phi_5203_ = (_e698 < (_e626 + _e699));
}
let _e703 = phi_5203_;
phi_7592_ = _e663;
phi_7584_ = _e665;
phi_7576_ = _e667;
phi_7568_ = _e669;
phi_7560_ = _e671;
if _e703 {
let _e705 = q_4[2u];
let _e708 = q_4[0u];
phi_7592_ = _e624;
phi_7584_ = _e708;
phi_7576_ = max((_e705 - _e626), 0f);
phi_7568_ = 2f;
phi_7560_ = _e686;
}
let _e710 = phi_7592_;
let _e712 = phi_7584_;
let _e714 = phi_7576_;
let _e716 = phi_7568_;
let _e718 = phi_7560_;
phi_7587_ = _e710;
phi_7579_ = _e712;
phi_7571_ = _e714;
phi_7563_ = _e716;
phi_7559_ = _e718;
}
let _e720 = phi_7587_;
let _e722 = phi_7579_;
let _e724 = phi_7571_;
let _e726 = phi_7563_;
let _e728 = phi_7559_;
local_6 = _e720;
local_7 = _e722;
local_8 = _e724;
local_9 = _e726;
local_10 = _e728;
continue;
} else {
break;
}
continuing {
let _e1231 = local_6;
phi_7488_ = _e1231;
let _e1234 = local_7;
phi_7474_ = _e1234;
let _e1237 = local_8;
phi_7460_ = _e1237;
let _e1240 = local_9;
phi_7443_ = _e1240;
let _e1243 = local_10;
phi_7410_ = _e1243;
phi_7407_ = (_e622 + 1i);
}
}
let _e730 = sbW;
let _e732 = ro_1[0u];
let _e735 = rd_1[0u];
if (abs(_e735) < 0.00001f) {
phi_7408_ = 0.00001f;
} else {
let _e738 = rd_1[0u];
phi_7408_ = _e738;
}
let _e740 = phi_7408_;
let _e741 = ((_e730 - _e732) / _e740);
let _e742 = ro_1;
e = (_e742 + (_e609 * _e741));
let _e746 = e[2u];
let _e747 = sbTd;
let _e750 = clamp(floor((_e746 / _e747)), 0f, 5f);
let _e753 = local_5;
let _e755 = ((_e741 > 0f) && (_e741 < _e753));
phi_5256_ = _e755;
if _e755 {
let _e756 = e[2u];
phi_5256_ = (_e756 > 0f);
}
let _e759 = phi_5256_;
phi_5264_ = _e759;
if _e759 {
let _e760 = e[2u];
let _e761 = sbTd;
phi_5264_ = (_e760 < (6f * _e761));
}
let _e765 = phi_5264_;
phi_5278_ = _e765;
if _e765 {
let _e767 = e[1u];
let _e769 = sbTh;
let _e771 = sbW;
param_50 = _e771;
let _e772 = sbWear_f((&param_50));
phi_5278_ = (_e767 < (((_e750 + 1f) * _e769) - _e772));
}
let _e776 = phi_5278_;
let _e1272 = local_11;
phi_7512_ = _e1272;
let _e1275 = local_12;
phi_7483_ = _e1275;
let _e1278 = local_13;
phi_7469_ = _e1278;
let _e1281 = local_14;
phi_7455_ = _e1281;
if _e776 {
let _e778 = e[1u];
let _e780 = sbTh;
let _e783 = e[2u];
phi_7512_ = _e741;
phi_7483_ = _e750;
phi_7469_ = _e783;
phi_7455_ = (_e778 - ((_e750 + 1f) * _e780));
}
let _e785 = phi_7512_;
let _e787 = phi_7483_;
let _e789 = phi_7469_;
let _e791 = phi_7455_;
phi_7511_ = _e785;
phi_7482_ = _e787;
phi_7468_ = _e789;
phi_7454_ = _e791;
let _e1288 = local_15;
phi_7437_ = _e1288;
phi_7428_ = _e750;
phi_7421_ = _e776;
} else {
let _e792 = ro_1;
param_51 = _e792;
param_52 = _e609;
let _e793 = sbSteps_f((&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
let _e794 = param_53;
let _e795 = param_54;
let _e796 = param_55;
let _e797 = param_56;
phi_7511_ = _e793;
phi_7482_ = _e796;
phi_7468_ = _e795;
phi_7454_ = _e794;
phi_7437_ = _e797;
phi_7428_ = 0f;
phi_7421_ = false;
}
let _e799 = phi_7511_;
let _e801 = phi_7482_;
let _e803 = phi_7468_;
let _e805 = phi_7454_;
let _e807 = phi_7437_;
let _e809 = phi_7428_;
let _e811 = phi_7421_;
let _e814 = given.uOwn[4i];
let _e815 = max(_e814, 0f);
let _e817 = max(-(_e814), 0f);
let _e818 = sbPale;
let _e819 = sbBack;
let _e821 = sbLamp;
phi_7418_ = 0f;
if ((((_e818 + _e819) + _e821) + _e817) > 0f) {
let _e825 = sbMany;
let _e827 = sbMany;
let _e828 = sbTh;
let _e831 = (*p_5);
let _e832 = (*p_5);
let _e836 = sbPale;
let _e837 = mix((0.04f * _e817), (0.82f - (0.12f * dot(_e831, _e832))), _e836);
let _e839 = rd_1[1u];
phi_7417_ = _e837;
if (_e839 < -0.001f) {
let _e841 = ro_1;
let _e843 = ro_1[1u];
let _e845 = rd_1[1u];
let _e848 = (_e841 - ((_e609 * _e843) / vec3(_e845)));
q_5 = _e848;
let _e850 = q_5[0u];
let _e852 = sbW;
let _e855 = q_5[2u];
let _e860 = length(max(vec2<f32>((abs(_e850) - _e852), (-0.1f - _e855)), vec2<f32>(0f, 0f)));
let _e863 = exp((_e860 * -1.6f));
let _e864 = _e848.xz;
param_57 = (_e864 * 1.3f);
let _e872 = noise_f((&param_57));
let _e881 = sbPale;
param_58 = (_e864 * 3f);
let _e890 = noise_f((&param_58));
let _e893 = sbPale;
let _e894 = rd_1[1u];
phi_7417_ = mix(mix(_e837, (((mix(0.1f, 0.4f, _e817) * (0.6f + (0.5f * _e872))) * mix(exp((-0.12f * length((_e864 - _e841.xz)))), 1f, 0.2f)) * (1f - (0.5f * _e863))), (_e817 * (1f - _e881))), (((0.86f - (0.34f * _e863)) + (0.06f * _e817)) * mix(0.96f, 1f, _e890)), (_e893 * smoothstep(0f, 0.1f, -(_e894))));
}
let _e900 = phi_7417_;
let _e901 = sbBack;
phi_7419_ = _e900;
if (_e901 > 0f) {
let _e903 = sbTurn;
let _e904 = (_e903 * (_e825 - 1f));
let _e905 = sbMany;
let _e906 = sbTd;
P_1 = vec3<f32>(0f, (_e827 * _e828), (_e905 * _e906));
let _e909 = sbPlain;
let _e911 = sbTurn;
if (!(_e909) && (_e911 != 0f)) {
let _e914 = sbTd;
let _e915 = sbTurn;
let _e917 = sbTurn;
let _e921 = sbTurn;
let _e925 = (vec2<f32>((1f - cos((_e904 + _e917))), sin((_e904 + _e921))) * (_e914 / _e915));
P_1[0u] = _e925.x;
P_1[2u] = _e925.y;
}
let _e932 = vec2<f32>(sin(_e904), cos(_e904));
fw_1 = _e932;
let _e934 = dot(_e609.xz, _e932);
let _e935 = P_1;
let _e937 = ro_1;
let _e944 = (dot((_e935.xz - _e937.xz), _e932) / select(_e934, 0.0001f, (abs(_e934) < 0.0001f)));
let _e947 = ((_e937 + (_e609 * _e944)) - _e935);
q_6 = _e947;
let _e950 = fw_1[1u];
let _e952 = fw_1[0u];
let _e955 = dot(_e947.xz, vec2<f32>(_e950, -(_e952)));
let _e956 = sbW;
let _e957 = (0.42f * _e956);
let _e958 = sbTh;
let _e961 = (2.3f * min((_e958 * 2f), 1.2f));
let _e965 = q_6[1u];
if (_e965 < (_e961 - _e957)) {
phi_7414_ = -1f;
} else {
let _e968 = q_6[1u];
phi_7414_ = (length(vec2<f32>(_e955, ((_e968 - _e961) + _e957))) - _e957);
}
let _e975 = phi_7414_;
let _e976 = max((abs(_e955) - _e957), _e975);
let _e979 = step(0f, _e944);
let _e980 = ((1f - smoothstep(-0.02f, 0.02f, _e976)) * _e979);
let _e981 = max(_e976, 0f);
let _e985 = (exp((_e981 * -1.6f)) * _e979);
let _e987 = given.uLevel;
let _e991 = given.uCue;
let _e996 = q_6[1u];
let _e999 = given.uTravel;
param_59 = vec2<f32>((_e955 * 3f), ((_e996 * 4f) - (_e999 * 0.05f)));
let _e1003 = noise_f((&param_59));
let _e1010 = given.uDrone;
let _e1015 = sbPale;
let _e1020 = sbBack;
phi_7419_ = mix(_e900, (((((0.74f + (0.16f * _e987)) + (0.1f * _e991)) * _e980) * (0.85f + (0.15f * _e1003))) + ((1f - _e980) * (((_e985 * _e985) * (0.2f + (0.2f * _e1010))) + ((0.5f * _e900) * _e1015)))), _e1020);
}
let _e1023 = phi_7419_;
phi_7418_ = _e1023;
}
let _e1025 = phi_7418_;
phi_7451_ = _e1025;
phi_7435_ = _e807;
if _e811 {
let _e1026 = sbPale;
if (_e1026 > 0f) {
let _e1028 = e;
param_60 = (_e1028.zy * vec2<f32>(3f, 5f));
let _e1031 = noise_f((&param_60));
let _e1034 = sbPale;
phi_7434_ = mix(0.03f, (0.26f + (0.1f * _e1031)), _e1034);
} else {
let _e1040 = e;
param_61 = (_e1040.zy * vec2<f32>(6f, 9f));
let _e1043 = noise_f((&param_61));
phi_7434_ = ((0.03f * exp((_e809 * -0.5f))) * _e1043);
}
let _e1046 = phi_7434_;
sbRule = vec2<f32>(2.2f, 0f);
phi_7451_ = _e1046;
phi_7435_ = 0f;
}
let _e1048 = phi_7451_;
let _e1050 = phi_7435_;
if (_e1050 > 0.5f) {
let _e1052 = sbDye;
let _e1056 = sbPlain;
phi_7501_ = _e1048;
if (((_e1052 > 0f) || (_e1050 < 2.5f)) || !(_e1056)) {
param_62 = _e1050;
param_63 = _e805;
param_64 = _e803;
param_65 = _e801;
let _e1059 = sbShade_f((&param_62), (&param_63), (&param_64), (&param_65));
phi_7501_ = _e1059;
}
let _e1061 = phi_7501_;
if (_e1050 > 2.5f) {
phi_7495_ = vec2<f32>(2.2f, 0f);
} else {
phi_7495_ = select(vec2<f32>(1.2f, 0f), vec2<f32>(0.06f, 0f), vec2((_e1050 > 1.5f)));
}
let _e1067 = phi_7495_;
sbRule = _e1067;
let _e1068 = sbMany;
phi_7532_ = mix(_e1025, _e1061, clamp((_e1068 - _e801), 0f, 1f));
} else {
phi_7533_ = _e1048;
if !(_e811) {
let _e1073 = (*p_5);
let _e1075 = ((_e1073 - vec2<f32>(0.31f, 0.36f)) * vec2<f32>(5f, 3.5714285f));
let _e1077 = given.uCue;
let _e1080 = given.uMic;
let _e1084 = given.uDrone;
let _e1091 = sbPale;
phi_7533_ = (_e1048 + (((((0.3f * _e1077) + (0.12f * _e1080)) + (0.04f * _e1084)) * exp(-(dot(_e1075, _e1075)))) * (1f - (1.4f * _e1091))));
}
let _e1097 = phi_7533_;
phi_7532_ = _e1097;
}
let _e1099 = phi_7532_;
phi_7541_ = _e1099;
if (_e815 > 0f) {
let _e1101 = sbTh;
let _e1102 = (1.45f * _e1101);
let _e1104 = ro_1[1u];
let _e1107 = rd_1[1u];
if (_e1107 > -0.0001f) {
phi_7504_ = -0.0001f;
} else {
let _e1109 = rd_1[1u];
phi_7504_ = _e1109;
}
let _e1111 = phi_7504_;
let _e1112 = ((_e1102 - _e1104) / _e1111);
let _e1113 = rd_1[1u];
phi_7542_ = _e1099;
if ((_e1113 < -0.0001f) && (_e1112 < _e799)) {
let _e1117 = ro_1;
let _e1119 = (_e1117 + (_e609 * _e1112));
let _e1121 = length((_e1119 - _e1117));
let _e1122 = _e1119.xz;
let _e1125 = given.uTime;
param_66 = ((_e1122 * vec2<f32>(3f, 5f)) + vec2<f32>((_e1125 * 0.1f), (_e1125 * -0.14f)));
let _e1131 = noise_f((&param_66));
let _e1132 = (_e1131 - 0.5f);
param_67 = ((_e1122 * vec2<f32>(9f, 16f)) - vec2((_e1125 * 0.2f)));
let _e1137 = noise_f((&param_67));
let _e1138 = (_e1137 - 0.5f);
let _e1140 = rd_1[0u];
let _e1143 = rd_1[1u];
let _e1148 = rd_1[2u];
let _e1152 = normalize(vec3<f32>((_e1140 + (0.06f * _e1132)), (-(_e1143) + (0.04f * _e1138)), (_e1148 + (0.05f * _e1132))));
param_68 = (_e1119 + (_e1152 * 0.02f));
param_69 = _e1152;
let _e1155 = sbSteps_f((&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73));
let _e1156 = param_70;
let _e1157 = param_71;
let _e1158 = param_72;
let _e1159 = param_73;
if ((_e1159 > 0.5f) && (_e1159 < 2.5f)) {
param_74 = _e1159;
param_75 = _e1156;
param_76 = _e1157;
param_77 = _e1158;
let _e1163 = sbShade_f((&param_74), (&param_75), (&param_76), (&param_77));
phi_7522_ = _e1163;
} else {
let _e1164 = sbPale;
phi_7522_ = mix(0.02f, 0.78f, _e1164);
}
let _e1167 = phi_7522_;
let _e1168 = sbDye;
if (_e1168 > 0f) {
let _e1172 = given.uKind[0i];
let _e1173 = sbHue;
sbHue = mix(_e1172, _e1173, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e1179 = given.uHigh;
let _e1183 = given.uDrone;
if ((_e1050 > 1.5f) && (_e1050 < 2.5f)) {
let _e1197 = sbTh;
phi_7539_ = ((0.35f * _e1099) * exp((-2.5f * max((_e1102 - ((_e801 + 1f) * _e1197)), 0f))));
} else {
phi_7539_ = 0f;
}
let _e1205 = phi_7539_;
let _e1206 = sbBack;
let _e1209 = sbPale;
let _e1214 = sbPale;
sbRule = vec2<f32>(0f, (5f * _e1132));
phi_7542_ = mix(_e1099, ((((_e1167 * mix((0.85f + (0.5f * _e1206)), 0.85f, _e1209)) + _e1205) + ((0.22f * ((smoothstep(0.1f, 0.4f, (_e1132 + (0.5f * _e1138))) * ((0.2f + (0.6f * _e1179)) + (0.5f * _e1183))) * exp((((-0.12f * _e1121) * _e1121) * 0.2f)))) * mix(0.6f, -0.5f, _e1214))) + 0.02f), _e815);
}
let _e1223 = phi_7542_;
phi_7541_ = _e1223;
}
let _e1225 = phi_7541_;
return _e1225;
}
fn sbShell_f(q_7: ptr<function, vec3<f32>>) -> vec4<f32> {
var best: vec4<f32>;
var c_6: vec2<f32>;
var param_78: f32;
var param_79: f32;
var phi_7090_: vec2<f32>;
var phi_7091_: f32;
var phi_7092_: i32;
var phi_663_: bool;
var phi_7097_: f32;
var phi_7098_: f32;
var phi_7103_: f32;
var phi_7095_: f32;
var phi_7093_: f32;
let _e423 = (*q_7);
let _e426 = (length(_e423.xz) + 0.00001f);
let _e428 = (*q_7)[2u];
let _e431 = (*q_7)[0u];
let _e433 = atan2(-(_e428), (_e431 + 0.00001f));
let _e438 = given.uOwn[0i];
let _e442 = vec2<f32>((1f - (0.75f * max(_e438, 0f))), 1f);
let _e443 = (_e438 > 0f);
if _e443 {
let _e445 = (*q_7)[1u];
phi_7090_ = (vec2<f32>(_e426, _e445) * _e442);
} else {
let _e449 = (*q_7)[1u];
phi_7090_ = vec2<f32>(_e426, _e449);
}
let _e452 = phi_7090_;
if _e443 {
let _e455 = sbT;
phi_7091_ = length((_e455.xy * _e442));
} else {
let _e459 = sbT;
phi_7091_ = length(_e459.xy);
}
let _e463 = phi_7091_;
let _e466 = sbK;
let _e471 = floor(((log((max(length(_e452), 0.003f) / _e463)) / (6.2831855f * _e466)) - (_e433 * 0.15915494f)));
best = vec4<f32>(1000f, 0f, 0f, 0f);
sbGap = 1000f;
phi_7092_ = 0i;
loop {
let _e473 = phi_7092_;
if (_e473 < 2i) {
let _e477 = min((_e471 + f32(_e473)), select(0f, -1f, (_e433 > 0f)));
let _e479 = (_e433 + (6.2831855f * _e477));
let _e480 = sbK;
let _e482 = exp((_e480 * _e479));
let _e484 = sbT[0u];
let _e488 = (*q_7)[1u];
let _e490 = sbT[1u];
let _e494 = vec2<f32>((_e426 - (_e484 * _e482)), ((_e488 + (_e490 * _e482)) * 0.88f));
c_6 = _e494;
let _e497 = sbT[2u];
let _e499 = (length(_e494) - (_e497 * _e482));
let _e500 = sbRib;
let _e501 = (_e500 > 0f);
phi_663_ = _e501;
if _e501 {
phi_663_ = (_e499 < (0.4f * _e482));
}
let _e505 = phi_663_;
phi_7097_ = _e499;
if _e505 {
let _e507 = c_6[1u];
let _e509 = c_6[0u];
let _e511 = atan2(_e507, (_e509 + 0.00001f));
let _e515 = (0.5f + (0.5f * cos((_e479 * 7f))));
let _e516 = sbT[2u];
let _e518 = sbRib;
param_78 = ((_e511 - 0.75f) * 4.166667f);
let _e530 = sbBell_f((&param_78));
param_79 = ((_e511 + 0.35f) * 5f);
let _e533 = sbBell_f((&param_79));
phi_7097_ = (_e499 - (((_e516 * _e482) * _e518) * ((0.05f * cos((_e479 * 14f))) + ((((((0.36f * _e515) * _e515) * _e515) * _e515) * _e515) * (_e530 + (0.6f * _e533))))));
}
let _e541 = phi_7097_;
let _e542 = sbSaw;
phi_7103_ = _e541;
if ((_e542 > 0f) && (_e541 < 0.15f)) {
let _e546 = (0.03f * _e482);
let _e557 = sbT[0u];
if (_e479 < -1.1f) {
phi_7098_ = max((((abs((fract(((_e479 * 2.1f) + ((0.6f * dot(_e494, _e494)) / (_e482 * _e482)))) - 0.5f)) * 0.4761905f) * length((_e494 + vec2<f32>((_e557 * _e482), 0f)))) - (0.016f * _e482)), _e541);
} else {
phi_7098_ = 1000f;
}
let _e571 = phi_7098_;
phi_7103_ = min((abs((_e541 + _e546)) - _e546), _e571);
}
let _e574 = phi_7103_;
if ((_e473 == 1i) && (_e477 > _e471)) {
let _e579 = best[0u];
sbGap = (abs((_e574 - _e579)) / _e482);
}
let _e584 = best[0u];
if (_e574 < _e584) {
let _e586 = sbT[2u];
let _e589 = (_e494 / vec2((_e586 * _e482)));
best = vec4<f32>(_e574, _e479, _e589.x, _e589.y);
}
continue;
} else {
break;
}
continuing {
phi_7092_ = (_e473 + 1i);
}
}
let _e594 = (*q_7)[0u];
let _e596 = sbT[0u];
let _e599 = (*q_7)[1u];
let _e601 = sbT[1u];
let _e604 = vec2<f32>((_e594 - _e596), ((_e599 + _e601) * 0.88f));
let _e607 = sbT[2u];
let _e608 = (length(_e604) - _e607);
let _e610 = (*q_7)[2u];
let _e613 = (length(vec2<f32>(max(_e608, 0f), _e610)) - 0.012f);
let _e615 = (*q_7)[2u];
let _e619 = (length(vec2<f32>((_e608 - 0.02f), (_e615 + 0.012f))) - 0.034f);
let _e620 = sbSaw;
phi_7095_ = _e619;
phi_7093_ = _e613;
if (_e620 > 0f) {
let _e622 = sbSaw;
let _e625 = sbSaw;
phi_7095_ = (_e619 + (2f * _e625));
phi_7093_ = (_e613 + (2f * _e622));
}
let _e629 = phi_7095_;
let _e631 = phi_7093_;
let _e633 = best[0u];
if (_e631 < _e633) {
let _e635 = sbT[2u];
let _e637 = (_e604 / vec2(_e635));
best = vec4<f32>(_e631, 1f, _e637.x, _e637.y);
}
let _e641 = best[0u];
if (_e629 < _e641) {
let _e643 = sbT[2u];
let _e645 = (_e604 / vec2(_e643));
best = vec4<f32>(_e629, 2f, _e645.x, _e645.y);
}
let _e649 = sbSaw;
if (_e649 > 0f) {
let _e651 = best[0u];
let _e652 = (*q_7);
let _e653 = sbT[1u];
let _e657 = sbV;
let _e659 = sbAt;
best[0u] = max(_e651, (dot((_e652 + vec3<f32>(0f, (0.72f * _e653), 0f)), _e657) - _e659));
}
let _e662 = best;
return _e662;
}
fn sbOther_f(p_6: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, u: ptr<function, vec2<f32>>, was: ptr<function, f32>, on: ptr<function, f32>, pool: ptr<function, f32>, m: ptr<function, f32>, floorY: ptr<function, f32>, front: ptr<function, f32>, flatly: ptr<function, f32>, sand: ptr<function, f32>, water: ptr<function, f32>, size: ptr<function, f32>) -> f32 {
var low: vec2<f32>;
var pm_1: vec4<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var w: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var phi_7107_: f32;
var phi_7108_: f32;
var phi_7109_: f32;
var phi_7112_: f32;
var phi_7110_: vec3<f32>;
let _e444 = (*p_6);
let _e445 = (_e444 - vec2<f32>(-0.22f, 0.14f));
let _e446 = (*p_6);
let _e448 = (*c_7)[0u];
let _e450 = (*floorY);
let _e452 = (_e446 - vec2<f32>((_e448 - 0.1f), _e450));
low = _e452;
let _e454 = (*p_6)[0u];
let _e458 = (*p_6)[1u];
param_80 = vec2<f32>((0.5f + (_e454 * 0.5714286f)), (0.5f - _e458));
let _e461 = piece_f((&param_80));
let _e462 = (*p_6)[0u];
let _e466 = (_e461 * (1f - smoothstep(0.62f, 0.87f, abs(_e462))));
pm_1 = _e466;
let _e470 = given.uSpace;
let _e474 = exp((-(dot(_e445, _e445)) * (2.4f - (1.2f * _e470))));
let _e476 = pm_1[3u];
let _e478 = sbGain;
let _e479 = (clamp(_e476, 0f, 1f) * _e478);
let _e480 = (*floorY);
let _e482 = (*p_6)[1u];
let _e483 = ((_e480 + 0.15f) - _e482);
let _e485 = (*flatly);
let _e487 = (*u);
let _e490 = (*u);
let _e493 = (*flatly);
let _e495 = mix(((_e487 - vec2<f32>(0.5f, -0.52f)) * vec2<f32>(1f, 6.25f)), ((_e490 - vec2<f32>(0.3f, -0.26f)) * vec2<f32>(1.1111112f, 1.2195122f)), vec2(_e493));
let _e496 = dot(_e495, _e495);
let _e501 = (*u)[0u];
let _e504 = (*u)[1u];
let _e507 = (*flatly);
let _e513 = (exp((-(_e496) * _e496)) * (1f - smoothstep(0.85f, 1.25f, (max(abs(_e501), abs(_e504)) - (0.6f * (1f - _e507))))));
let _e514 = (*p_6);
param_81 = ((_e514 * vec2<f32>(9f, 60f)) + vec2<f32>(3f, 3f));
let _e517 = noise_f((&param_81));
let _e518 = (*was);
let _e520 = given.uDrone;
let _e526 = given.uOwn[1i];
let _e535 = (0.5f * _e517);
let _e541 = (*flatly);
let _e544 = (0.1f * (1f - _e474));
let _e546 = (*on);
let _e548 = (*floorY);
let _e550 = (*floorY);
let _e552 = (*p_6)[1u];
let _e556 = (*m);
let _e558 = (*on);
let _e567 = (*flatly);
let _e574 = (*on);
let _e575 = (*flatly);
let _e580 = sbPale;
let _e581 = mix(mix(_e518, (((((_e474 * (0.13f + (0.16f * _e520))) * (1f - (0.8f * max(_e526, 0f)))) + ((0.1f + (0.2f * _e474)) * _e479)) * (0.75f + _e535)) * (1f - (0.92f * _e513))), _e541), ((mix((mix((0.84f - _e544), mix(0.5f, 0.9f, _e546), (1f - smoothstep((_e548 + 0.03f), (_e550 + 0.06f), _e552))) - ((0.2f * _e556) * _e558)), ((0.9f - _e544) - ((0.22f * _e479) * (0.6f + (0.4f * _e517)))), _e567) + ((0.05f * (_e520 - 0.3f)) * _e474)) * (1f - ((0.62f * _e513) * mix(_e574, 1f, _e575)))), _e580);
let _e582 = sbBack;
phi_7107_ = _e581;
if (_e582 > 0f) {
let _e584 = (*p_6);
let _e585 = (*c_7)[0u];
let _e587 = (*floorY);
let _e590 = (*flatly);
let _e594 = length((_e584 - mix(vec2<f32>((_e585 - 0.13f), (_e587 + 0.17f)), vec2<f32>(0f, 0f), vec2(_e590))));
let _e595 = (*flatly);
let _e596 = mix(0.23f, 0.3f, _e595);
let _e598 = max((_e594 - _e596), 0f);
let _e601 = exp((_e598 * -4.2f));
let _e607 = given.uLevel;
let _e611 = given.uCue;
let _e614 = (*p_6);
let _e617 = given.uTravel;
param_82 = ((_e614 * vec2<f32>(3f, 9f)) + vec2((_e617 * 0.01f)));
let _e621 = noise_f((&param_82));
let _e632 = low[0u];
let _e640 = (*m);
let _e644 = (*front);
let _e646 = (*front);
let _e648 = (*p_6)[1u];
let _e656 = (*floorY);
let _e658 = (*floorY);
let _e660 = (*p_6)[1u];
let _e663 = (*flatly);
let _e666 = sbBack;
let _e667 = sbPale;
phi_7107_ = mix(_e581, mix((((1f - smoothstep((_e596 - 0.012f), (_e596 + 0.012f), _e594)) * (((0.62f + (0.14f * _e607)) + (0.1f * _e611)) + (0.12f * (_e621 - 0.5f)))) + ((_e601 * _e601) * (0.2f + (0.18f * _e520)))), ((((exp(-(pow((abs(_e632) * 2.2222223f), 2f))) * ((0.16f + (0.25f * _e520)) + (0.3f * _e640))) * smoothstep((_e644 - 0.004f), (_e646 + 0.004f), _e648)) * (0.6f + _e535)) * (1f - (0.8f * _e513))), mix((1f - smoothstep((_e656 + 0.044f), (_e658 + 0.05f), _e660)), 0f, _e663)), (_e666 * (1f - (0.45f * _e667))));
}
let _e673 = phi_7107_;
let _e674 = (*sand);
phi_7108_ = _e673;
if (_e674 > 0f) {
let _e677 = (max(_e483, 0f) + 0.03f);
let _e679 = smoothstep(0f, 0.1f, _e483);
let _e681 = low[0u];
let _e686 = (*p_6);
let _e688 = (*flatly);
let _e690 = mix(vec2<f32>(((_e681 * (0.2f / _e677)) * 4f), (0.8f / _e677)), (_e686 * vec2<f32>(4f, 12f)), vec2(_e688));
w = _e690;
let _e692 = w[1u];
param_83 = ((_e690 * vec2<f32>(0.45f, 0.6f)) + vec2<f32>(5f, 5f));
let _e696 = noise_f((&param_83));
param_84 = (_e690 * 1.3f);
let _e700 = noise_f((&param_84));
let _e702 = (((_e692 * 5.5f) + (3.2f * _e696)) + (1.2f * _e700));
let _e709 = (_e452 * vec2<f32>(1.7f, 1.3f));
let _e710 = dot(_e709, _e709);
let _e714 = (*flatly);
let _e715 = mix(exp((_e710 * -2.2f)), _e474, _e714);
let _e716 = (*p_6)[0u];
let _e719 = (*p_6)[1u];
param_85 = vec2<f32>((0.5f + (_e716 * 0.5714286f)), clamp((1f - ((_e719 + 0.5f) / max((_e480 + 0.65f), 0.05f))), 0f, 1f));
let _e727 = piece_f((&param_85));
let _e730 = sbGain;
let _e732 = (*flatly);
let _e733 = mix((clamp(_e727.w, 0f, 1f) * _e730), _e479, _e732);
let _e745 = sbPale;
let _e748 = sbPale;
let _e752 = (*flatly);
let _e759 = sbPale;
let _e763 = (((mix(((((0.3f + (0.2f * _e520)) + (0.3f * _e733)) * _e715) + 0.05f), ((0.8f - (0.24f * _e733)) - (0.12f * (1f - _e715))), _e745) * mix(1f, (0.84f + ((0.42f * (cos(_e702) + (0.35f * cos(((2f * _e702) + 0.7f))))) * mix(1f, 0.45f, _e748))), mix(_e679, 1f, _e752))) * (0.85f + (0.3f * _e517))) * (1f - (mix(0.94f, 0.6f, _e759) * _e513)));
let _e770 = sbBack;
let _e773 = abs(_e483);
let _e780 = exp((_e483 * 9f));
let _e784 = sbPale;
let _e786 = sbBack;
let _e789 = (*sand);
phi_7108_ = mix(_e673, mix(mix(mix((0.02f + ((0.1f * _e520) * exp((_e773 * -14f)))), (0.86f - (_e780 * 0.1f)), _e784), _e673, _e786), mix(_e763, ((_e763 * (0.4f + (0.8f * _e679))) + ((1f - _e679) * 0.22f)), _e770), mix(step(0f, _e483), 1f, _e485)), _e789);
}
let _e792 = phi_7108_;
let _e793 = (*water);
phi_7109_ = _e792;
if (_e793 > 0f) {
let _e795 = (*floorY);
let _e796 = (_e795 - 0.028f);
let _e797 = (*p_6)[1u];
let _e798 = (_e796 - _e797);
let _e799 = (*p_6)[0u];
let _e802 = max(_e798, 0f);
let _e807 = given.uTime;
param_86 = vec2<f32>((_e799 * 7f), (((_e798 * 60f) / (1f + (7f * _e802))) + (_e807 * 0.2f)));
let _e811 = noise_f((&param_86));
let _e814 = sbPale;
let _e816 = (*flatly);
let _e820 = exp((_e802 * -3f));
let _e821 = (*p_6)[0u];
let _e827 = (*c_7)[0u];
let _e829 = (*floorY);
let _e833 = length((vec2<f32>((_e821 + (0.06f * (_e811 - 0.5f))), (_e796 + _e798)) - vec2<f32>((_e827 - 0.13f), (_e829 + 0.17f))));
let _e834 = sbPale;
let _e842 = sbBack;
let _e847 = max((_e833 - 0.2f), 0f);
let _e857 = sbPale;
let _e867 = given.uHigh;
let _e872 = low[0u];
let _e878 = sbPale;
param_87 = (_e798 * 499.99997f);
let _e883 = sbBell_f((&param_87));
let _e885 = low[0u];
let _e891 = (*m);
let _e898 = max(-(_e798), 0f);
let _e907 = sbPale;
let _e909 = sbBack;
let _e911 = (*p_6);
param_88 = ((_e911 * 7f) + vec2((_e807 * 0.08f)));
let _e916 = noise_f((&param_88));
let _e917 = (*p_6);
param_89 = (((_e917 * 9f) - vec2((_e807 * 0.07f))) + vec2<f32>(20f, 20f));
let _e923 = noise_f((&param_89));
let _e926 = abs(((_e916 + _e923) - 1f));
let _e927 = sbPx;
let _e929 = sbPx;
let _e942 = sbPale;
let _e946 = (*flatly);
let _e948 = (*water);
phi_7109_ = mix(_e792, mix(mix(mix(mix((0.03f + (((0.08f + (0.12f * _e520)) * exp((_e898 * -6f))) * (0.6f + (0.4f * _e474)))), 0.86f, _e907), _e792, _e909), ((((((mix(mix((0.03f + (0.1f * _e520)), 0.8f, _e814), 0f, _e816) + (0.07f * (1f - _e834))) * _e820) * (0.7f + (0.5f * _e811))) + (((_e842 * (((1f - smoothstep(0.2f, 0.25f, _e833)) * 0.5f) + (0.22f * exp((_e847 * -5f))))) * (0.6f + (0.6f * _e811))) * (1f - (0.6f * _e857)))) + (((((0.32f * smoothstep(0.62f, 0.8f, _e811)) * _e820) * ((0.25f + _e479) + (_e867 * 0.3f))) * exp(-(pow((_e872 * 2f), 2f)))) * mix(1f, -0.8f, _e878))) + (((_e883 * 0.4f) * exp(-(pow((_e885 * 3.3333333f), 2f)))) * (0.5f + _e891))), smoothstep(-(_e927), _e929, _e798)), ((_e792 * (0.85f + (0.1f * _e926))) + ((((0.3f * _e474) * exp((_e926 * -9f))) * (0.5f + _e479)) * mix(1f, 0.4f, _e942))), _e946), _e948);
}
let _e951 = phi_7109_;
let _e952 = sbLamp;
phi_7112_ = _e951;
if (_e952 > 0f) {
let _e954 = (*u);
let _e955 = (*on);
let _e958 = (*flatly);
let _e964 = max((length((_e954 * vec2<f32>(1f, mix((1f + (2f * _e955)), 1f, _e958)))) - 0.6f), 0f);
let _e968 = sbLamp;
let _e969 = sbPale;
let _e977 = given.uLevel;
let _e984 = (*on);
let _e987 = (*flatly);
phi_7112_ = (_e951 + (((((_e968 * (1f - (0.7f * _e969))) * exp((_e964 * -2.2f))) * ((0.2f + (0.2f * _e520)) + (0.1f * _e977))) * (0.5f + (0.6f * _e517))) * mix((0.35f + (0.9f * _e984)), 1f, _e987)));
}
let _e992 = phi_7112_;
let _e993 = sbDye;
if (_e993 > 0f) {
let _e995 = pm_1[3u];
if (_e995 > 0.02f) {
let _e998 = pm_1[3u];
phi_7110_ = (_e466.xyz / vec3(_e998));
} else {
let _e1003 = given.uKind[0i];
phi_7110_ = _e1003;
}
let _e1005 = phi_7110_;
let _e1006 = sbHue;
let _e1007 = sbHue;
let _e1010 = given.uKind[0i];
let _e1011 = pm_1[3u];
let _e1018 = sbPale;
let _e1022 = sbDye;
sbHue = mix(_e1006, mix(_e1007, mix(_e1010, _e1005, vec3(clamp((_e1011 * 2f), 0f, 1f))), vec3(mix(0.8f, (0.25f + (0.5f * _e479)), _e1018))), vec3(_e1022));
}
return clamp(_e992, 0f, 1f);
}
fn sbLone_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var c_8: vec2<f32>;
var h3_: vec3<f32>;
var g: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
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
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var q_8: vec3<f32>;
var h_2: vec4<f32>;
var param_119: vec3<f32>;
var n: vec3<f32>;
var L: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: vec2<f32>;
var phi_7122_: vec2<f32>;
var phi_7115_: f32;
var phi_7118_: f32;
var phi_7116_: vec2<f32>;
var phi_7121_: vec2<f32>;
var phi_7127_: f32;
var phi_2281_: bool;
var phi_7149_: f32;
var phi_7141_: vec2<f32>;
var phi_2399_: bool;
var phi_7136_: f32;
var phi_7134_: f32;
var phi_7132_: f32;
var phi_7135_: f32;
var phi_7133_: f32;
var phi_7131_: f32;
var phi_7179_: f32;
var phi_7162_: bool;
var phi_7153_: f32;
var phi_7198_: i32;
var phi_7185_: i32;
var phi_7183_: f32;
var phi_7181_: f32;
var phi_7171_: f32;
var phi_7170_: f32;
var phi_7165_: i32;
var phi_7188_: f32;
var phi_7186_: i32;
var phi_7268_: f32;
var phi_7201_: f32;
var phi_7193_: i32;
var local_16: bool;
var local_17: bool;
var local_18: f32;
var phi_7205_: f32;
var phi_7204_: f32;
var phi_7206_: f32;
var phi_3300_: bool;
var phi_7209_: f32;
var phi_7210_: f32;
var phi_7214_: f32;
var phi_7211_: f32;
var phi_7212_: f32;
var phi_7235_: f32;
var phi_7267_: f32;
var phi_7261_: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
let _e471 = sbHalf;
let _e473 = min(1f, (_e471 * 2.3809524f));
let _e476 = (0.235f * (0.3f + (0.7f * _e473)));
let _e477 = sbHalf;
let _e482 = vec2<f32>((0.2f * clamp(((_e477 - 0.2f) * 1.6666666f), 0f, 1f)), -0.13f);
c_8 = _e482;
let _e483 = (*p_7);
let _e489 = given.uOwn[5i];
let _e490 = max(_e489, 0f);
let _e493 = given.uOwn[6i];
let _e494 = abs(_e493);
let _e497 = clamp((_e490 + (1.3f * _e494)), 0f, 1f);
let _e500 = given.uOwn[4i];
let _e502 = max(-(_e500), 0f);
let _e503 = max(_e500, 0f);
let _e506 = given.uOwn[0i];
let _e507 = max(_e506, 0f);
let _e509 = max(-(_e506), 0f);
let _e514 = sbPale;
let _e516 = sbBack;
let _e518 = sbLamp;
let _e520 = ((((((((_e497 + _e502) + _e503) + _e507) + _e509) + _e514) + _e516) + _e518) > 0f);
phi_7122_ = ((_e483 - _e482) / vec2(_e476));
phi_7115_ = _e476;
if _e520 {
let _e521 = c_8;
c_8 = mix(_e521, vec2<f32>(0.02f, 0f), vec2(_e497));
let _e536 = (_e476 * (((1f + (0.42f * _e490)) * (1f + (((0.4f * _e507) + (0.25f * _e509)) * (1f - _e494)))) * (1f - (0.45f * _e494))));
let _e542 = c_8[1u];
c_8[1u] = (_e542 + ((0.04f * max(_e503, _e502)) * (1f - _e497)));
let _e544 = (*p_7);
let _e545 = c_8;
phi_7122_ = ((_e544 - _e545) / vec2(_e536));
phi_7115_ = _e536;
}
let _e550 = phi_7122_;
let _e552 = phi_7115_;
h3_ = vec3<f32>(0.5f, 0.5f, 0.5f);
let _e553 = (_e494 > 0f);
phi_7121_ = _e550;
if _e553 {
let _e554 = max(_e494, 0.05f);
let _e555 = (0.3f / _e554);
let _e556 = (*p_7);
let _e557 = c_8;
g = ((_e556 - _e557) / vec2(_e555));
let _e561 = (_e493 < 0f);
if _e561 {
let _e563 = g[1u];
let _e569 = g[0u];
g[0u] = (_e569 + ((0.43f * floor((_e563 + 0.5f))) * _e494));
}
let _e571 = g;
let _e573 = floor((_e571 + vec2<f32>(0.5f, 0.5f)));
let _e575 = ((_e571 - _e573) * _e555);
param_90 = (_e573 + vec2<f32>(7f, 7f));
let _e577 = hash22_f((&param_90));
param_91 = ((_e573 * 1.7f) + vec2<f32>(3.1f, 3.1f));
let _e580 = hash21_f((&param_91));
h3_ = vec3<f32>(_e577.x, _e577.y, _e580);
phi_7118_ = 1f;
phi_7116_ = _e575;
if _e561 {
let _e585 = h3_[2u];
let _e587 = h3_[2u];
let _e591 = h3_[0u];
let _e595 = (mix(1f, ((0.34f + ((0.8f * _e585) * _e587)) * smoothstep(0.2f, 0.24f, _e591)), _e494) + 0.001f);
let _e596 = h3_;
phi_7118_ = _e595;
phi_7116_ = (_e575 - (((_e596.xy - vec2<f32>(0.5f, 0.5f)) * 2f) * max(((0.15f / _e554) - ((1.15f * _e552) * _e595)), 0f)));
}
let _e608 = phi_7118_;
let _e610 = phi_7116_;
phi_7121_ = (_e610 / vec2((_e552 * _e608)));
}
let _e615 = phi_7121_;
let _e617 = c_8[1u];
let _e627 = ((_e617 - (0.5f * _e552)) - (((((0.12f * _e509) - (0.02f * _e507)) * _e552) * 2f) * (1f - _e497)));
let _e630 = (*p_7)[0u];
let _e636 = (*p_7)[0u];
let _e640 = (((_e627 - 0.1f) + (0.003f * sin(((_e630 * 4f) + 1f)))) + (0.002f * sin((_e636 * 11f))));
let _e642 = given.uCue;
let _e643 = (*p_7);
let _e644 = c_8;
let _e648 = given.uSpace;
let _e652 = (((_e643 - _e644) - vec2<f32>(0.2f, 0.1f)) / (vec2<f32>(0.42f, 0.3f) * (0.85f + (0.4f * _e648))));
let _e654 = given.uDrone;
param_92 = 0.7f;
let _e663 = rot_f((&param_92));
let _e664 = (*p_7);
let _e668 = given.uTravel;
param_93 = (((_e663 * _e664) * vec2<f32>(4f, 30f)) + vec2((_e668 * 0.012f)));
let _e672 = noise_f((&param_93));
let _e679 = (*p_7)[1u];
let _e682 = sbPx;
let _e684 = sbPx;
let _e686 = (*p_7)[1u];
let _e688 = ((1f - smoothstep((_e627 - 0.04f), (_e627 + 0.06f), _e679)) * smoothstep((_e640 - _e682), (_e640 + _e684), _e686));
let _e689 = (*p_7)[0u];
let _e691 = c_8[0u];
param_94 = (((_e689 - _e691) + 0.06f) / (0.4f + (0.25f * _e648)));
let _e697 = sbBell_f((&param_94));
let _e698 = (*p_7)[0u];
let _e701 = (*p_7)[1u];
param_95 = vec2<f32>((0.5f + (_e698 * 0.5714286f)), clamp((0.9f - ((_e701 - _e640) * 7.142857f)), 0f, 1f));
let _e707 = piece_f((&param_95));
let _e710 = (*p_7)[0u];
let _e715 = sbGain;
let _e716 = ((clamp(_e707.w, 0f, 1f) * (1f - smoothstep(0.6f, 0.87f, abs(_e710)))) * _e715);
let _e717 = (0.2f * _e654);
let _e725 = (*p_7);
param_96 = (_e725 * vec2<f32>(9f, 120f));
let _e727 = noise_f((&param_96));
let _e732 = ((_e615 - vec2<f32>(0.42f, -0.58f)) * vec2<f32>(1.0526316f, 7.142857f));
let _e733 = dot(_e732, _e732);
let _e741 = (*p_7)[1u];
param_97 = ((_e741 - _e640) * 357.14288f);
let _e744 = sbBell_f((&param_97));
let _e753 = (*p_7)[1u];
let _e757 = ((mix(((((0.05f + (0.1f * _e654)) + (0.08f * _e642)) * exp(-(dot(_e652, _e652)))) * (0.8f + (0.4f * _e672))), ((((_e697 * (0.1f + _e717)) + ((0.24f * _e716) * (0.35f + (0.65f * _e697)))) * (0.75f + (0.5f * _e727))) * (1f - (0.96f * exp((-(_e733) * _e733))))), _e688) + (_e744 * (((_e697 * _e697) * (0.14f + _e717)) + (0.2f * _e716)))) * (0.15f + (0.85f * smoothstep((_e640 - 0.05f), _e640, _e753))));
let _e758 = (_e627 - 0.028f);
phi_7127_ = _e757;
if _e520 {
let _e759 = (*p_7);
param_98 = _e759;
let _e760 = c_8;
param_99 = _e760;
param_100 = _e615;
param_101 = _e757;
param_102 = _e688;
param_103 = _e697;
param_104 = _e716;
param_105 = _e627;
param_106 = _e640;
param_107 = _e497;
param_108 = _e502;
param_109 = _e503;
param_110 = _e552;
let _e761 = sbOther_f((&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
phi_7127_ = _e761;
}
let _e763 = phi_7127_;
let _e766 = ((_e503 > 0f) && (_e497 < 0.5f));
phi_2281_ = _e766;
if _e766 {
let _e767 = (*p_7)[1u];
phi_2281_ = (_e767 < _e758);
}
let _e770 = phi_2281_;
phi_7149_ = 0f;
phi_7141_ = _e615;
if _e770 {
let _e771 = (*p_7)[1u];
let _e772 = (_e758 - _e771);
let _e776 = (*p_7)[0u];
let _e779 = (*p_7)[0u];
let _e781 = (*p_7)[1u];
let _e787 = given.uTime;
param_111 = vec2<f32>((_e779 * 9f), (((_e781 * 90f) / (1f + (6f * _e772))) - (_e787 * 0.25f)));
let _e791 = noise_f((&param_111));
let _e798 = c_8;
phi_7149_ = (_e503 * (1f - smoothstep(0.1f, 0.5f, _e497)));
phi_7141_ = ((vec2<f32>((_e776 + ((0.003f + (0.05f * _e772)) * (_e791 - 0.5f))), (_e758 + (_e772 * 1.06f))) - _e798) / vec2(_e552));
}
let _e803 = phi_7149_;
let _e805 = phi_7141_;
let _e806 = c_8[0u];
let _e810 = vec2<f32>((_e806 - (0.72f * _e473)), (_e640 + 0.038f));
let _e811 = c_8[0u];
let _e815 = vec2<f32>((_e811 - (0.2f * _e473)), (_e640 + 0.06f));
let _e816 = (*p_7);
let _e819 = ((_e816 - mix(_e810, _e815, vec2<f32>(0.5f, 0.5f))) * vec2<f32>(3.3333333f, 14.285714f));
let _e821 = given.uHits;
let _e822 = (*p_7);
param_112 = _e822;
param_113 = _e810;
param_114 = _e815;
param_115 = 0.022f;
let _e823 = sbStroke_f((&param_112), (&param_113), (&param_114), (&param_115));
let _e829 = (*p_7)[1u];
let _e834 = (_e763 + (_e821 * ((0.8f * _e823) + ((0.16f * exp(-(dot(_e819, _e819)))) * step(_e640, _e829)))));
phi_2399_ = _e520;
if !(_e520) {
phi_2399_ = (_e489 != 0f);
}
let _e838 = phi_2399_;
phi_7135_ = -0.27f;
phi_7133_ = -0.7f;
phi_7131_ = 0.25f;
if _e838 {
let _e840 = max(-(_e489), 0f);
let _e844 = mix(mix(0.25f, 0.36f, (_e507 * (1f - _e840))), 0.05f, _e840);
let _e853 = (mix(mix(mix(-0.7f, -0.25f, _e507), -1.25f, _e509), mix(-0.1f, -0.85f, _e509), _e840) - ((0.75f * _e490) * (1f - (0.3f * _e509))));
let _e854 = mix(-0.27f, 0.1f, _e840);
phi_7136_ = _e854;
phi_7134_ = _e853;
phi_7132_ = _e844;
if _e553 {
let _e856 = h3_[0u];
let _e858 = (_e493 < 0f);
let _e864 = h3_[1u];
let _e870 = h3_[2u];
phi_7136_ = (_e854 + (((_e864 - 0.5f) * 1.6f) * _e494));
phi_7134_ = (_e853 + (((_e870 - 0.5f) * select(0.7f, 1.2f, _e858)) * _e494));
phi_7132_ = (_e844 + (((_e856 - 0.5f) * select(0.5f, 5.6f, _e858)) * _e494));
}
let _e877 = phi_7136_;
let _e879 = phi_7134_;
let _e881 = phi_7132_;
phi_7135_ = _e877;
phi_7133_ = _e879;
phi_7131_ = _e881;
}
let _e883 = phi_7135_;
let _e885 = phi_7133_;
let _e887 = phi_7131_;
param_116 = _e887;
let _e888 = rot_f((&param_116));
param_117 = _e885;
let _e889 = rot_f((&param_117));
param_118 = _e883;
let _e890 = rot_f((&param_118));
let _e892 = mix(mix(0.62f, 0.86f, _e507), 0.06f, _e509);
phi_7179_ = _e892;
if _e553 {
let _e894 = h3_[0u];
let _e899 = sbT[1u];
sbT[1u] = (_e899 * mix(1f, (0.6f + (0.9f * _e894)), _e494));
let _e902 = h3_[1u];
let _e907 = sbT[2u];
sbT[2u] = (_e907 * mix(1f, (0.84f + (0.3f * _e902)), _e494));
let _e909 = h3_[0u];
phi_7179_ = (_e892 * mix(1f, (0.6f + (0.9f * _e909)), _e494));
}
let _e915 = phi_7179_;
let _e916 = sbSaw;
if (_e916 > 0f) {
sbV = vec3<f32>(0f, 0f, -1f);
let _e918 = sbV;
let _e920 = (_e888 * _e918.xy);
sbV[0u] = _e920.x;
sbV[1u] = _e920.y;
let _e925 = sbV;
let _e927 = (_e889 * _e925.yz);
sbV[1u] = _e927.x;
sbV[2u] = _e927.y;
let _e931 = sbV;
let _e933 = (_e890 * _e931.xz);
sbV[0u] = _e933.x;
sbV[2u] = _e933.y;
let _e936 = sbSaw;
sbAt = mix(1.3f, 0f, _e936);
}
let _e938 = (_e805 - vec2<f32>(0.15f, 0.1f));
phi_7162_ = (dot(_e938, _e938) < 1.25f);
if _e520 {
phi_7162_ = ((dot(_e805, _e805) < select(1.7f, 1.2f, _e553)) && (_e803 >= 0f));
}
let _e947 = phi_7162_;
let _e948 = sbRib;
if (_e948 > 0f) {
let _e950 = sbRib;
phi_7153_ = (0.8f - (0.2f * _e950));
} else {
phi_7153_ = 0.8f;
}
let _e954 = phi_7153_;
phi_7198_ = 9i;
phi_7185_ = 44i;
phi_7183_ = 4.6f;
phi_7181_ = 0.004f;
phi_7171_ = 1.7f;
if (_e520 && _e947) {
let _e958 = sqrt((1.7f - dot(_e805, _e805)));
let _e961 = sbSaw;
let _e963 = ((_e494 + _e961) > 0f);
phi_7198_ = select(5i, 2i, _e963);
phi_7185_ = select(28i, 20i, _e963);
phi_7183_ = (3f + _e958);
phi_7181_ = select(0.008f, 0.014f, _e963);
phi_7171_ = (3f - _e958);
}
let _e968 = phi_7198_;
let _e970 = phi_7185_;
let _e972 = phi_7183_;
let _e974 = phi_7181_;
let _e976 = phi_7171_;
q_8 = vec3<f32>(0f, 0f, 0f);
h_2 = vec4<f32>(0f, 0f, 0f, 0f);
phi_7170_ = _e976;
phi_7165_ = 0i;
loop {
let _e978 = phi_7170_;
let _e980 = phi_7165_;
phi_7188_ = 0f;
if ((_e980 < 44i) && _e947) {
let _e986 = vec3<f32>(_e805.x, _e805.y, (_e978 - 3f));
q_8 = _e986;
let _e988 = (_e888 * _e986.xy);
q_8[0u] = _e988.x;
q_8[1u] = _e988.y;
let _e993 = q_8;
let _e995 = (_e889 * _e993.yz);
q_8[1u] = _e995.x;
q_8[2u] = _e995.y;
let _e999 = q_8;
let _e1001 = (_e890 * _e999.xz);
q_8[0u] = _e1001.x;
q_8[2u] = _e1001.y;
let _e1004 = q_8[1u];
q_8[1u] = (_e1004 - _e915);
let _e1006 = q_8;
param_119 = _e1006;
let _e1007 = sbShell_f((&param_119));
h_2 = _e1007;
let _e1009 = h_2[0u];
if (_e1009 < _e974) {
phi_7188_ = 1f;
break;
}
let _e1011 = h_2[0u];
let _e1013 = (_e978 + (_e1011 * _e954));
local_19 = _e1013;
if ((_e1013 > _e972) || (_e980 > _e970)) {
phi_7188_ = 0f;
break;
}
continue;
} else {
break;
}
continuing {
let _e1563 = local_19;
phi_7170_ = _e1563;
phi_7165_ = (_e980 + 1i);
}
}
let _e1019 = phi_7188_;
let _e1020 = sbGap;
n = vec3<f32>(0f, 0f, 0f);
let _e1021 = sbL;
L = _e1021;
let _e1023 = (_e888 * _e1021.xy);
L[0u] = _e1023.x;
L[1u] = _e1023.y;
let _e1028 = L;
let _e1030 = (_e889 * _e1028.yz);
L[1u] = _e1030.x;
L[2u] = _e1030.y;
let _e1034 = L;
let _e1036 = (_e890 * _e1034.xz);
L[0u] = _e1036.x;
L[2u] = _e1036.y;
phi_7186_ = 0i;
loop {
let _e1040 = phi_7186_;
let _e1042 = (_e1019 > 0.5f);
local_16 = _e1042;
local_17 = _e1042;
if ((_e1040 < 4i) && _e1042) {
let _e1058 = (((vec3<f32>(f32((((_e1040 + 3i) >> u32(1i)) & 1i)), f32(((_e1040 >> u32(1i)) & 1i)), f32((_e1040 & 1i))) * 2f) - vec3<f32>(1f, 1f, 1f)) * 0.012f);
let _e1059 = q_8;
param_120 = (_e1059 + _e1058);
let _e1061 = sbShell_f((&param_120));
let _e1064 = n;
n = (_e1064 + (_e1058 * _e1061.x));
continue;
} else {
break;
}
continuing {
phi_7186_ = (_e1040 + 1i);
}
}
phi_7268_ = 0.06f;
phi_7201_ = 1f;
phi_7193_ = 0i;
loop {
let _e1068 = phi_7268_;
let _e1070 = phi_7201_;
let _e1072 = phi_7193_;
local_18 = _e1070;
let _e1075 = local_16;
if ((_e1072 < _e968) && _e1075) {
let _e1077 = q_8;
let _e1078 = L;
param_121 = (_e1077 + (_e1078 * _e1068));
let _e1081 = sbShell_f((&param_121));
local_20 = (_e1068 + max(_e1081.x, 0.07f));
local_21 = min(_e1070, clamp((0.5f + ((5f * _e1081.x) / _e1068)), 0f, 1f));
continue;
} else {
break;
}
continuing {
let _e1569 = local_20;
phi_7268_ = _e1569;
let _e1572 = local_21;
phi_7201_ = _e1572;
phi_7193_ = (_e1072 + 1i);
}
}
let _e1092 = local_17;
phi_7261_ = _e834;
if _e1092 {
let _e1093 = n;
let _e1097 = (_e1093 / vec3(max(length(_e1093), 0.00001f)));
n = _e1097;
let _e1099 = (_e1097.xz * _e890);
n[0u] = _e1099.x;
n[2u] = _e1099.y;
let _e1104 = n;
let _e1106 = (_e1104.yz * _e889);
n[1u] = _e1106.x;
n[2u] = _e1106.y;
let _e1110 = n;
let _e1112 = (_e1110.xy * _e888);
n[0u] = _e1112.x;
n[1u] = _e1112.y;
let _e1115 = n[0u];
let _e1117 = n[1u];
sbRule = vec2<f32>(0.9f, (8f * ((_e1115 * 0.6f) + (_e1117 * 0.5f))));
let _e1122 = sbDye;
if (_e1122 > 0f) {
let _e1125 = h3_[2u];
let _e1128 = h_2[1u];
let _e1132 = sbHue;
param_122 = (3f * abs(((2f * fract(((_e1125 * 3.7f) + (0.12f * _e1128)))) - 1f)));
let _e1137 = kindColour_f((&param_122));
let _e1139 = h3_[1u];
param_123 = floor((_e1139 * 4.99f));
let _e1142 = kindColour_f((&param_123));
let _e1148 = given.uKind[1i];
let _e1153 = h_2[3u];
let _e1155 = h_2[2u];
param_124 = ((atan2(_e1153, (_e1155 + 0.00001f)) - 0.5f) * 2.5f);
let _e1160 = sbBell_f((&param_124));
let _e1164 = sbDye;
sbHue = mix(_e1132, mix(mix(_e1137, _e1142, vec3((0.85f * _e494))), _e1148, vec3(((0.6f * (1f - (0.8f * _e494))) * _e1160))), vec3(_e1164));
let _e1167 = h_2[1u];
if (_e1167 > 0.5f) {
let _e1169 = sbHue;
let _e1172 = given.uKind[3i];
let _e1173 = sbDye;
sbHue = mix(_e1169, _e1172, vec3((0.7f * _e1173)));
}
}
let _e1177 = n;
let _e1178 = sbL;
let _e1181 = given.uPad;
let _e1182 = (0.36f * _e1181);
let _e1190 = local_18;
let _e1192 = (pow(clamp(((dot(_e1177, _e1178) + (0.08f + _e1182)) / (_e1182 + 1.08f)), 0f, 1f), 2.1f) * mix(0.25f, 1f, _e1190));
let _e1193 = n[2u];
let _e1197 = pow((1f - clamp(-(_e1193), 0f, 1f)), 2.5f);
let _e1199 = h_2[1u];
if (_e1199 < 0.5f) {
let _e1202 = h_2[3u];
let _e1204 = h_2[2u];
let _e1206 = atan2(_e1202, (_e1204 + 0.00001f));
let _e1207 = sbK;
let _e1208 = h_2[1u];
let _e1210 = exp((_e1207 * _e1208));
let _e1213 = clamp(((_e1206 + 1.1f) * 0.3846154f), 0f, 1f);
let _e1214 = h_2[1u];
param_125 = vec2<f32>((_e1214 * 9f), (_e1206 * 1.5f));
let _e1218 = noise_f((&param_125));
let _e1220 = h_2[1u];
param_126 = vec2<f32>((_e1220 * 34f), (_e1206 * 2.5f));
let _e1224 = noise_f((&param_126));
param_127 = ((_e1206 - 0.75f) * 8.333334f);
let _e1229 = sbBell_f((&param_127));
param_128 = ((_e1206 - 0.2f) * 6.25f);
let _e1232 = sbBell_f((&param_128));
param_129 = ((_e1206 + 0.35f) * 10f);
let _e1237 = sbBell_f((&param_129));
let _e1240 = (0.5f * ((_e1218 * 0.6f) + (_e1224 * 0.4f)));
let _e1248 = (_e1192 * ((0.72f + _e1240) * (1f - ((0.45f * clamp(((_e1229 + (_e1232 * 0.8f)) + (_e1237 * 0.6f)), 0f, 1f)) * (0.75f + _e1240)))));
let _e1249 = (_e1213 * 16f);
let _e1251 = (fract(_e1249) - 0.5f);
param_130 = (_e1251 * 5f);
let _e1253 = sbBell_f((&param_130));
param_131 = _e1213;
let _e1256 = band_f((&param_131));
let _e1258 = sbGain;
let _e1263 = (_e1248 + (((((_e1253 * smoothstep(0.25f, 0.5f, _e1210)) * _e1256) * _e1258) * 0.6f) * (0.14f + _e1248)));
let _e1264 = h_2[1u];
let _e1269 = h_2[1u];
let _e1275 = given.uKeys;
param_132 = (vec2<f32>(floor((_e1269 * 2.2f)), floor(_e1249)) + vec2<f32>(60f, 60f));
let _e1277 = hash21_f((&param_132));
let _e1280 = (vec2<f32>((fract((_e1264 * 2.2f)) - 0.5f), _e1251) * vec2<f32>(0.8f, 1f));
let _e1281 = dot(_e1280, _e1280);
let _e1295 = ((_e1263 + (((((_e1275 * step(0.62f, _e1277)) * exp((_e1281 * -40f))) * smoothstep(0.3f, 0.6f, _e1210)) * (0.4f + _e1263)) * 2f)) * (0.35f + (0.65f * smoothstep(0f, 0.3f, _e1020))));
phi_7204_ = (0.02f + ((1.2f * _e1295) / ((1f + ((0.2f * _e1181) * _e1295)) + (0.12f * _e1295))));
} else {
let _e1304 = h_2[1u];
if (_e1304 < 1.5f) {
let _e1306 = h_2;
let _e1307 = _e1306.zw;
let _e1310 = given.uMic;
phi_7205_ = (0.012f + (((0.2f + (0.4f * _e1310)) * smoothstep(0.45f, 1.05f, length(_e1307))) * clamp(dot(_e1307, vec2<f32>(0.85f, -0.5f)), 0f, 1f)));
} else {
let _e1320 = given.uPhrase;
let _e1323 = n;
phi_7205_ = ((0.07f + ((0.06f + (0.5f * _e1320)) * pow(clamp(dot(_e1323, vec3<f32>(0.5f, -0.7f, -0.5f)), 0f, 1f), 3f))) + (1.1f * _e1192));
}
let _e1332 = phi_7205_;
phi_7204_ = _e1332;
}
let _e1334 = phi_7204_;
let _e1335 = n;
let _e1338 = given.uLoop;
let _e1344 = given.uTime;
let _e1352 = clamp(dot(reflect(vec3<f32>(0f, 0f, 1f), _e1335), normalize(vec3<f32>(((-0.42f + (0.1f * sin((6.2831855f * _e1338)))) + (0.07f * sin((_e1344 * 0.07f)))), 0.62f, -0.66f))), 0f, 1f);
let _e1353 = h_2[1u];
phi_7206_ = _e1334;
if (_e1353 < 0.5f) {
let _e1365 = given.uLevel;
phi_7206_ = (_e1334 + ((((smoothstep((0.91f - (0.14f * _e642)), (0.985f - (0.05f * _e642)), _e1352) * 0.7f) + (0.3f * pow(_e1352, 12f))) * (0.75f + (0.25f * _e1365))) * (0.6f + (0.4f * smoothstep(0f, 0.2f, _e1020)))));
}
let _e1375 = phi_7206_;
let _e1377 = n;
let _e1382 = h_2[1u];
let _e1392 = given.uPhrase;
let _e1396 = ((_e1375 + (((_e821 * 0.5f) * pow(clamp(dot(_e1377, vec3<f32>(-0.72f, -0.65f, -0.25f)), 0f, 1f), 1.5f)) * select(0.3f, 1f, (_e1382 < 0.5f)))) + ((_e1197 * clamp((dot(_e1377, vec3<f32>(0.75f, -0.5f, -0.1f)) + 0.15f), 0f, 1f)) * (0.06f + (0.6f * _e1392))));
let _e1397 = sbPale;
phi_7210_ = _e1396;
if (_e1397 > 0f) {
let _e1399 = clamp(_e1396, 0f, 1f);
param_133 = (_e1020 * 10f);
let _e1411 = sbBell_f((&param_133));
let _e1413 = h_2[1u];
let _e1417 = h_2[1u];
let _e1418 = (_e1417 > 0.5f);
phi_3300_ = _e1418;
if _e1418 {
let _e1419 = h_2[1u];
phi_3300_ = (_e1419 < 1.5f);
}
let _e1422 = phi_3300_;
if _e1422 {
phi_7209_ = (0.06f + (0.5f * _e1396));
} else {
phi_7209_ = (((0.16f + ((0.8f * _e1399) / (0.35f + (0.65f * _e1399)))) - ((0.5f * _e1197) * (1f - (0.6f * _e1399)))) - ((0.14f * _e1411) * step(_e1413, 0.5f)));
}
let _e1426 = phi_7209_;
let _e1427 = sbPale;
phi_7210_ = mix(_e1396, _e1426, _e1427);
}
let _e1430 = phi_7210_;
let _e1431 = sbBack;
phi_7214_ = _e1430;
if (_e1431 > 0f) {
let _e1433 = n[2u];
let _e1438 = n[1u];
let _e1448 = given.uLevel;
let _e1453 = sbBack;
phi_7214_ = mix(_e1430, (((0.22f * _e1430) * (1f + _e1392)) + ((pow((1f - clamp(-(_e1433), 0f, 1f)), 3.2f) * (0.5f + (0.5f * clamp((_e1438 + 0.5f), 0f, 1f)))) * (0.75f + (0.25f * _e1448)))), _e1453);
}
let _e1456 = phi_7214_;
let _e1457 = sbLamp;
phi_7235_ = _e1456;
if (_e1457 > 0f) {
let _e1459 = h_2[1u];
if (_e1459 < 0.5f) {
let _e1461 = n[2u];
let _e1466 = h_2[1u];
let _e1469 = h_2[3u];
let _e1471 = h_2[2u];
param_134 = vec2<f32>((_e1466 * 9f), (atan2(_e1469, (_e1471 + 0.00001f)) * 2f));
let _e1476 = noise_f((&param_134));
phi_7212_ = (((0.16f + (0.7f * smoothstep(-0.1f, 0.9f, -(_e1461)))) * (0.45f + (0.75f * _e1476))) * (0.45f + (0.55f * smoothstep(0f, 0.45f, _e1020))));
} else {
let _e1484 = h_2[1u];
if (_e1484 < 1.5f) {
let _e1486 = h_2;
phi_7211_ = (0.95f - (0.45f * length(_e1486.zw)));
} else {
phi_7211_ = 0.6f;
}
let _e1492 = phi_7211_;
phi_7212_ = _e1492;
}
let _e1494 = phi_7212_;
let _e1496 = given.uLevel;
let _e1502 = h_2[1u];
let _e1510 = sbPale;
let _e1514 = sbLamp;
phi_7235_ = mix(_e1456, (((_e1494 * ((0.62f + (0.3f * _e1496)) + (0.25f * _e654))) * (0.8f + (0.5f * exp((0.25f * min(_e1502, 0f)))))) + ((0.4f * _e1456) * (1f - _e1510))), _e1514);
}
let _e1517 = phi_7235_;
phi_7267_ = _e1517;
if (_e803 > 0f) {
let _e1520 = sbPale;
let _e1523 = sbBack;
let _e1526 = (*p_7)[1u];
phi_7267_ = mix(_e834, (((_e1517 * 0.62f) + (0.1f * _e1520)) + (0.12f * _e1523)), (_e803 * (1f - smoothstep(0f, 0.5f, ((_e758 - _e1526) / _e552)))));
}
let _e1534 = phi_7267_;
phi_7261_ = _e1534;
}
let _e1536 = phi_7261_;
return _e1536;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var q_9: vec2<f32>;
var param_139: f32;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: vec2<f32>;
var b2_: vec2<f32>;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var phi_7595_: f32;
var phi_7596_: f32;
var phi_7598_: f32;
var phi_7600_: f32;
var phi_7599_: f32;
var phi_7602_: vec3<f32>;
var phi_7601_: vec3<f32>;
var phi_7605_: vec3<f32>;
let _e435 = given.uRes[1u];
sbPx = (1f / _e435);
let _e439 = given.uRes[0u];
sbHalf = ((0.5f * _e439) / _e435);
let _e443 = given.uEnergy;
sbGain = (0.5f + _e443);
sbK = 0.1063f;
sbT = vec3<f32>(0.6f, 0.84f, 0.455f);
let _e447 = given.uOwn[2i];
sbPale = max(_e447, 0f);
sbBack = max(-(_e447), 0f);
let _e453 = given.uOwn[3i];
sbDye = max(_e453, 0f);
sbLamp = max(-(_e453), 0f);
let _e459 = given.uOwn[7i];
sbRib = max(_e459, 0f);
sbSaw = max(-(_e459), 0f);
let _e465 = given.uOwn[0i];
if (_e465 > 0f) {
let _e467 = sbT;
sbT = mix(_e467, vec3<f32>(0.3f, 1.42f, 0.36f), vec3(_e465));
let _e470 = sbK;
sbK = mix(_e470, 0.055f, _e465);
}
if (_e465 < 0f) {
let _e473 = sbT;
let _e474 = -(_e465);
sbT = mix(_e473, vec3<f32>(0.68f, 0.08f, 0.34f), vec3(_e474));
let _e477 = sbK;
sbK = mix(_e477, 0.088f, _e474);
}
sbHue = vec3<f32>(0.94f, 0.915f, 0.87f);
sbRule = vec2<f32>(0f, 0f);
let _e480 = given.uLoop;
let _e486 = given.uTime;
sbL = normalize(vec3<f32>(((-0.72f + (0.14f * sin((6.2831855f * _e480)))) + (0.1f * sin((_e486 * 0.07f)))), 0.62f, -0.36f));
let _e493 = (*p_8);
let _e495 = gl_FragCoord_1[0u];
let _e497 = gl_FragCoord_1[1u];
let _e499 = gl_FragCoord_1;
let _e504 = vec4<f32>(_e495, (_e435 - _e497), _e499.z, _e499.w).xy;
param_135 = _e504;
let _e505 = hash22_f((&param_135));
let _e508 = sbPx;
let _e512 = given.uOwn[1i];
let _e518 = (_e493 + ((((_e505 - vec2<f32>(0.5f, 0.5f)) * 1.4f) * _e508) * (1f - max((0.9f * _e512), (-0.3f * _e512)))));
let _e520 = given.uVar;
if (_e520 < 0.5f) {
param_136 = _e518;
let _e522 = sbLone_f((&param_136));
phi_7595_ = _e522;
} else {
param_137 = _e518;
let _e523 = sbStair_f((&param_137));
phi_7595_ = _e523;
}
let _e525 = phi_7595_;
let _e526 = clamp(_e525, 0f, 1f);
let _e527 = max(_e512, 0f);
let _e529 = max(-(_e512), 0f);
if (_e527 < 1f) {
param_138 = _e504;
let _e531 = sbBurr_f((&param_138));
phi_7596_ = _e531;
} else {
phi_7596_ = 0.5f;
}
let _e533 = phi_7596_;
let _e535 = given.uTexture;
let _e539 = given.uTone;
let _e557 = clamp((_e526 + ((((((0.5f - _e533) * (((0.26f + (0.2f * _e535)) + (0.16f * (_e539 - 0.5f))) * (1f - (0.85f * _e529)))) * 4f) * _e526) * (1f - _e526)) * (0.5f + (0.5f * smoothstep(0.05f, 0.4f, _e526))))), 0f, 1f);
let _e558 = (1f - _e533);
phi_7598_ = _e558;
if (_e529 > 0f) {
phi_7598_ = mix(_e558, 0.45f, (_e529 * 0.8f));
}
let _e563 = phi_7598_;
phi_7600_ = _e557;
phi_7599_ = _e563;
if (_e527 > 0f) {
let _e566 = min(132f, (0.36f * _e435));
let _e568 = sbPx;
let _e569 = ((_e566 * 2.6f) * _e568);
let _e571 = sbRule[0u];
param_139 = _e571;
let _e572 = rot_f((&param_139));
let _e573 = (*p_8);
let _e574 = (_e572 * _e573);
q_9 = _e574;
let _e576 = sbRule[1u];
let _e577 = (*p_8);
param_140 = (_e577 * 5f);
let _e579 = noise_f((&param_140));
let _e582 = (_e576 + (0.9f * (_e579 - 0.5f)));
let _e584 = q_9[1u];
let _e590 = abs((fract((((_e584 * _e566) * 0.5f) + _e582)) - 0.5f));
param_141 = 1f;
let _e592 = rot_f((&param_141));
let _e600 = abs((fract(((((_e592 * _e574).y * _e566) * 0.5f) + _e582)) - 0.5f));
let _e602 = (*p_8);
param_142 = (_e602 * vec2<f32>(70f, 90f));
let _e604 = noise_f((&param_142));
let _e608 = ((0.1f * (_e604 - 0.5f)) * (0.6f + _e535));
let _e615 = clamp((((((_e526 * 1.12f) - (_e590 * 1.92f)) + _e608) / _e569) + 0.5f), 0f, 1f);
let _e624 = sbPale;
let _e635 = sbPale;
phi_7600_ = mix(_e557, clamp(mix((mix(_e615, max(_e615, clamp(((((((_e526 * 1.6f) - 1f) - _e600) + _e608) / _e569) + 0.5f), 0f, 1f)), clamp((1f - _e624), 0f, 1f)) * mix(1f, clamp((((((_e526 * 2.6f) - (_e600 * 1.8f)) + _e608) / _e569) + 0.5f), 0f, 1f), _e635)), _e526, clamp((_e569 - 0.8f), 0f, 1f)), 0f, 1f), _e527);
phi_7599_ = mix(_e563, 0.2f, _e527);
}
let _e645 = phi_7600_;
let _e647 = phi_7599_;
param_143 = 0.6f;
let _e649 = rot_f((&param_143));
let _e650 = (*p_8);
let _e654 = given.uTravel;
param_144 = (((_e649 * _e650) * vec2<f32>(3f, 24f)) + vec2((_e654 * 0.01f)));
let _e658 = noise_f((&param_144));
let _e663 = (vec3<f32>(0.03f, 0.028f, 0.027f) + vec3(((0.05f * _e647) * (0.7f + (0.6f * _e658)))));
let _e664 = sbDye;
phi_7602_ = vec3<f32>(0.94f, 0.915f, 0.87f);
phi_7601_ = _e663;
if (_e664 > 0f) {
let _e666 = sbHue;
let _e670 = sbDye;
let _e672 = mix(vec3<f32>(0.94f, 0.915f, 0.87f), clamp(((_e666 * 1.06f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e670));
let _e678 = sbDye;
phi_7602_ = _e672;
phi_7601_ = mix(_e663, (_e663 + (((_e672 * 0.1f) * _e672) * (0.3f + _e645))), vec3(_e678));
}
let _e682 = phi_7602_;
let _e684 = phi_7601_;
let _e686 = mix(_e684, _e682, vec3(_e645));
let _e687 = sbDye;
phi_7605_ = _e686;
if (_e687 > 0f) {
let _e689 = sbDye;
let _e693 = sbPale;
phi_7605_ = mix(_e686, vec3<f32>(0.97f, 0.95f, 0.9f), vec3((((_e689 * 0.75f) * smoothstep(0.8f, 1f, _e645)) * (1f - (0.85f * _e693)))));
}
let _e700 = phi_7605_;
let _e703 = given.uKind[0i];
let _e705 = given.uDrone;
let _e710 = given.uKind[1i];
let _e712 = given.uPad;
let _e717 = given.uKind[2i];
let _e722 = given.uKind[3i];
let _e724 = given.uPhrase;
let _e726 = ((((vec3<f32>(0.15f, 0.15f, 0.15f) + (_e703 * _e705)) + (_e710 * _e712)) + (_e717 * _e535)) + (_e722 * _e724));
let _e741 = given.uOwn[4i];
let _e746 = given.uOwn[5i];
let _e750 = given.uOwn[6i];
let _e757 = (_e520 * (1f - clamp((2f * max(max(abs(_e447), abs(_e741)), max(abs(_e746), max(_e750, _e459)))), 0f, 1f)));
let _e758 = (*p_8);
let _e760 = sbHalf;
b2_ = (abs(_e758) - vec2<f32>((_e760 - 0.03f), 0.47f));
let _e765 = b2_[0u];
let _e767 = b2_[1u];
let _e769 = (*p_8);
param_145 = (_e769 * 9f);
let _e771 = noise_f((&param_145));
let _e774 = (max(_e765, _e767) + (0.002f * (_e771 - 0.5f)));
let _e775 = sbPx;
let _e777 = sbPx;
let _e783 = sbPx;
let _e785 = sbPx;
let _e791 = (*p_8);
param_146 = (_e791 * 14f);
let _e793 = noise_f((&param_146));
return mix(mix((_e700 * mix(vec3<f32>(1f, 1f, 1f), (_e726 / vec3(max(dot(_e726, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.05f))), vec3((((0.09f * _e645) * (1f - _e645)) * 4f)))), vec3<f32>(0.05f, 0.048f, 0.046f), vec3((_e757 * smoothstep(-(_e775), _e777, _e774)))), vec3<f32>(0.94f, 0.915f, 0.87f), vec3((((_e757 * 0.42f) * (1f - smoothstep((0.003f - _e783), (0.003f + _e785), abs(_e774)))) * (0.5f + (0.5f * _e793)))));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_147: f32;
var phi_7606_: f32;
let _e422 = given.uStand[0u];
param_147 = _e422;
let _e423 = rot_f((&param_147));
let _e424 = (*p_9);
(*p_9) = (_e423 * _e424);
let _e428 = given.uBend[0u];
if (_e428 > 1.5f) {
let _e430 = (6.2831855f / _e428);
let _e431 = (*p_9);
let _e432 = length(_e431);
if (_e432 > 0.00001f) {
let _e435 = (*p_9)[1u];
let _e437 = (*p_9)[0u];
phi_7606_ = atan2(_e435, _e437);
} else {
phi_7606_ = 0f;
}
let _e440 = phi_7606_;
let _e447 = abs(((_e440 - (floor((_e440 / _e430)) * _e430)) - (3.1415927f / _e428)));
(*p_9) = (vec2<f32>(cos(_e447), sin(_e447)) * _e432);
}
let _e454 = given.uBend[1u];
let _e456 = (*p_9);
let _e457 = (*p_9);
let _e462 = (*p_9);
(*p_9) = (_e462 * max(0.2f, (1f + ((0.55f * _e454) * dot(_e456, _e457)))));
let _e466 = given.uBend[2u];
let _e469 = (*p_9)[1u];
let _e472 = given.uTime;
let _e476 = (*p_9)[1u];
let _e484 = (*p_9)[0u];
let _e489 = (*p_9)[0u];
let _e498 = (*p_9);
(*p_9) = (_e498 + (vec2<f32>((sin(((_e469 * 9f) + (_e472 * 0.53f))) + (0.6f * sin(((_e476 * 21f) - (_e472 * 0.71f))))), (sin(((_e484 * 8f) - (_e472 * 0.47f))) + (0.6f * sin(((_e489 * 19f) + (_e472 * 0.67f)))))) * (0.02f * _e466)));
let _e500 = (*p_9);
let _e503 = given.uStand[3u];
let _e507 = given.uStand;
return ((_e500 / vec2(_e503)) + _e507.yz);
}
fn main_1() {
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: vec2<f32>;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var phi_7086_: vec2<f32>;
var phi_7087_: vec3<f32>;
let _e427 = gl_FragCoord_1[0u];
let _e430 = given.uRes[1u];
let _e432 = gl_FragCoord_1[1u];
let _e434 = gl_FragCoord_1;
let _e439 = vec4<f32>(_e427, (_e430 - _e432), _e434.z, _e434.w).xy;
let _e441 = given.uRes;
let _e445 = ((_e439 - (_e441 * 0.5f)) / vec2(_e430));
let _e447 = given.uSize;
let _e450 = (_e445 / vec2((0.5f + _e447)));
let _e452 = given.uWorld;
let _e453 = (_e452 > 0.5f);
phi_7086_ = _e450;
if _e453 {
param_148 = _e450;
let _e454 = worldStand_f((&param_148));
phi_7086_ = _e454;
}
let _e456 = phi_7086_;
param_149 = _e456;
let _e457 = render_f((&param_149));
let _e458 = max(_e457, vec3<f32>(0f, 0f, 0f));
phi_7087_ = _e458;
if _e453 {
param_150 = _e458;
param_151 = _e445;
let _e459 = worldColour_f((&param_150), (&param_151));
phi_7087_ = _e459;
}
let _e461 = phi_7087_;
param_152 = _e461;
let _e463 = given.uHue;
param_153 = _e463;
let _e464 = hueShift_f((&param_152), (&param_153));
param_154 = _e464;
let _e465 = grade_f((&param_154));
let _e467 = given.uTime;
param_155 = (_e439 + vec2((fract(_e467) * 91.7f)));
let _e472 = hash21_f((&param_155));
let _e477 = clamp((_e465 + vec3(((_e472 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e477.x, _e477.y, _e477.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
