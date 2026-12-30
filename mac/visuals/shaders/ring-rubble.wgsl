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
var<private> rrCueX: f32;
var<private> rrL: vec3<f32>;
var<private> rrSunC: vec3<f32>;
var<private> rrTurnA: mat2x2<f32>;
var<private> rrTurnB: mat2x2<f32>;
var<private> rrSeed: f32;
var<private> rrCover: f32;
var<private> rrN: vec3<f32>;
var<private> rrS: vec3<f32>;
var<private> rrSl: vec3<f32>;
var<private> rrSun: f32;
var<private> rrRough: f32;
var<private> rrFine: f32;
var<private> rrMark: f32;
var<private> rrFog: f32;
var<private> rrLoud: f32;
var<private> rrTint: vec3<f32>;
var<private> rrK: f32;
var<private> rrCell: vec2<f32>;
var<private> rrTilt: mat2x2<f32>;
var<private> rrThick: f32;
var<private> rrDens: f32;
var<private> rrHere: f32;
var<private> rrBig: f32;
var<private> rrBehind: f32;
var<private> rrThrough: f32;
var<private> rrHw: f32;
var<private> rrSum: vec3<f32>;
var<private> rrHazeC: vec3<f32>;
var<private> rrIce: vec3<f32>;
var<private> rrDirt: vec3<f32>;
var<private> rrLs: vec3<f32>;
var<private> rrShineC: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e435 = (*p);
(*p) = fract((_e435 * vec2<f32>(105.354f, 406.228f)));
let _e438 = (*p);
let _e439 = (*p);
let _e442 = (*p);
(*p) = (_e442 + vec2(dot(_e438, (_e439 + vec2<f32>(47.04f, 47.04f)))));
let _e446 = (*p)[0u];
let _e448 = (*p)[1u];
return fract((_e446 * _e448));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e435 = (*c);
let _e443 = (*c)[2u];
let _e447 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e435.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e447)) * _e443);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e437 = (*c_1);
let _e442 = (*c_1);
let _e448 = (*c_1)[2u];
let _e450 = (*c_1)[1u];
let _e453 = mix(vec4<f32>(_e437.z, _e437.y, -1f, 0.6666667f), vec4<f32>(_e442.y, _e442.z, 0f, -0.33333334f), vec4(step(_e448, _e450)));
q = _e453;
let _e456 = (*c_1)[0u];
let _e461 = (*c_1)[0u];
let _e466 = q[0u];
let _e467 = (*c_1)[0u];
r = mix(vec4<f32>(_e453.x, _e453.y, _e453.w, _e456), vec4<f32>(_e461, _e453.y, _e453.z, _e453.x), vec4(step(_e466, _e467)));
let _e472 = r[0u];
let _e474 = r[3u];
let _e476 = r[1u];
let _e478 = (_e472 - min(_e474, _e476));
let _e480 = r[2u];
let _e481 = r[3u];
let _e482 = r[1u];
let _e489 = r[0u];
let _e492 = r[0u];
return vec3<f32>(abs((_e480 + ((_e481 - _e482) / ((6f * _e478) + 0.000001f)))), (_e478 / (_e489 + 0.000001f)), _e492);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5497_: bool;
let _e439 = given.uCalm;
let _e440 = (_e439 <= 0f);
phi_5497_ = _e440;
if _e440 {
let _e442 = given.uPull;
phi_5497_ = (_e442 <= 0f);
}
let _e445 = phi_5497_;
if _e445 {
let _e446 = (*c_2);
return _e446;
}
let _e447 = (*c_2);
param = _e447;
let _e448 = gradeToHsv_f((&param));
h = _e448;
let _e450 = given.uArcMid;
let _e452 = given.uArcWide;
let _e454 = h[0u];
let _e462 = h[1u];
let _e465 = h[2u];
param_1 = vec3<f32>(fract((_e450 + (_e452 * sin((6.2831855f * (_e454 - 0.32f)))))), (_e462 * 0.9f), _e465);
let _e467 = gradeToRgb_f((&param_1));
let _e468 = (*c_2);
let _e470 = given.uPull;
(*c_2) = mix(_e468, _e467, vec3(_e470));
let _e473 = (*c_2);
let _e475 = (*c_2);
(*c_2) = mix(_e475, vec3(dot(_e473, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e439));
let _e479 = min(_e439, 0.5f);
let _e480 = (*c_2);
return ((_e480 * (1f - (0.2f * _e479))) + vec3((0.024f * _e479)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e436 = (*turn);
let _e437 = (_e436 * 6.2831855f);
let _e438 = cos(_e437);
let _e439 = (*c_3);
let _e441 = (*c_3);
let _e446 = (*c_3);
return (((_e439 * _e438) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e441) * sin(_e437))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e446)) * (1f - _e438)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e435 = (*c_4);
return dot(_e435, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5849_: f32;
var phi_5850_: vec3<f32>;
var phi_5851_: f32;
let _e439 = (*c_5);
let _e443 = given.uTouch[0u];
(*c_5) = (min(_e439, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e443)));
let _e447 = (*c_5);
let _e450 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e447, vec3((1f + (select(1.1f, 0.7f, (_e450 < 0f)) * _e450)))), vec3<f32>(0f, 0f, 0f));
let _e458 = (*c_5);
param_2 = _e458;
let _e459 = worldLight_f((&param_2));
let _e462 = given.uTouch[3u];
phi_5849_ = _e459;
if (_e462 > 0f) {
let _e464 = (*c_5);
(*c_5) = max((_e464 + vec3((_e462 * (1f - (2f * min(_e459, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e472 = (*c_5);
param_3 = _e472;
let _e473 = worldLight_f((&param_3));
phi_5849_ = _e473;
}
let _e475 = phi_5849_;
let _e477 = given.uToned;
if (_e477 > 0f) {
let _e479 = clamp(_e475, 0f, 1f);
if (_e479 < 0.5f) {
let _e483 = given.uTones[0i];
let _e486 = given.uTones[1i];
phi_5850_ = mix(_e483, _e486, vec3(smoothstep(0f, 0.5f, _e479)));
} else {
let _e492 = given.uTones[1i];
let _e495 = given.uTones[2i];
phi_5850_ = mix(_e492, _e495, vec3(smoothstep(0.5f, 1f, _e479)));
}
let _e500 = phi_5850_;
let _e501 = (*c_5);
(*c_5) = mix(_e501, _e500, vec3(_e477));
}
let _e504 = (*c_5);
param_4 = _e504;
let _e505 = worldLight_f((&param_4));
let _e507 = (*c_5);
let _e510 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e505), _e507, vec3((1f + (select(1.2f, 1f, (_e510 < 0f)) * _e510)))), vec3<f32>(0f, 0f, 0f));
let _e520 = given.uMist[3u];
if (_e520 > 0f) {
let _e523 = (*p_1)[1u];
let _e525 = clamp((0.5f + _e523), 0f, 1f);
let _e527 = given.uMistFrom;
if (_e527 < 0f) {
phi_5851_ = mix(1f, (1f - _e525), -(_e527));
} else {
phi_5851_ = mix(1f, _e525, _e527);
}
let _e534 = phi_5851_;
let _e535 = (*c_5);
let _e537 = given.uMist;
(*c_5) = mix(_e535, _e537.xyz, vec3(clamp((_e520 * mix(1f, (1.4f * _e534), abs(_e527))), 0f, 1f)));
}
let _e546 = (*c_5);
let _e548 = given.uEdge;
let _e549 = (*p_1);
return (_e546 * (1f - (_e548 * smoothstep(0.3f, 1.05f, length((_e549 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e435 = (*light);
(*light) = max(_e435, vec3<f32>(0f, 0f, 0f));
let _e437 = (*light);
let _e438 = (*light);
let _e442 = (*light);
(*light) = ((_e437 * (vec3<f32>(1f, 1f, 1f) + (_e438 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e442));
let _e445 = (*light);
return pow(_e445, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e440 = (*p_2);
let _e441 = floor(_e440);
let _e442 = (*p_2);
let _e443 = fract(_e442);
f = ((_e443 * _e443) * (vec2<f32>(3f, 3f) - (_e443 * 2f)));
param_5 = _e441;
let _e448 = hash21_f((&param_5));
param_6 = (_e441 + vec2<f32>(1f, 0f));
let _e450 = hash21_f((&param_6));
let _e452 = f[0u];
param_7 = (_e441 + vec2<f32>(0f, 1f));
let _e455 = hash21_f((&param_7));
param_8 = (_e441 + vec2<f32>(1f, 1f));
let _e457 = hash21_f((&param_8));
let _e458 = f[0u];
let _e461 = f[1u];
return mix(mix(_e448, _e450, _e452), mix(_e455, _e457, _e458), _e461);
}
fn rrLine_f(q_1: ptr<function, vec2<f32>>, px: ptr<function, f32>, camY: ptr<function, f32>) -> vec3<f32> {
let _e438 = (*q_1)[1u];
let _e439 = (*px);
let _e441 = (_e438 / (0.002f + _e439));
let _e445 = (*q_1)[1u];
let _e446 = abs(_e445);
let _e452 = (*px);
let _e454 = (*px);
let _e455 = (*q_1)[1u];
let _e459 = (*camY);
let _e462 = (*camY);
let _e465 = (*q_1)[1u];
let _e470 = (*q_1)[0u];
let _e472 = given.uLoop;
let _e475 = rrHw;
let _e477 = (_e470 - (((_e472 - 0.5f) * 2.2f) * _e475));
let _e479 = sin((3.1415927f * _e472));
let _e480 = rrSunC;
let _e483 = given.uMid;
return ((_e480 * ((exp((-(_e441) * _e441)) + (0.14f * exp((_e446 * -55f)))) + ((0.3f * smoothstep(-(_e452), _e454, -(_e455))) * smoothstep((_e459 * -0.055555556f), (_e462 * -0.033333335f), _e465)))) * ((0.4f + (0.3f * _e483)) + (((0.9f * _e479) * _e479) * exp(((-(_e477) * _e477) * 90f)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_448_: bool;
var phi_455_: bool;
var phi_462_: bool;
let _e436 = (*uv)[0u];
let _e437 = (_e436 < 0f);
phi_448_ = _e437;
if !(_e437) {
let _e439 = (*uv)[0u];
phi_448_ = (_e439 > 1f);
}
let _e442 = phi_448_;
phi_455_ = _e442;
if !(_e442) {
let _e445 = (*uv)[1u];
phi_455_ = (_e445 < 0f);
}
let _e448 = phi_455_;
phi_462_ = _e448;
if !(_e448) {
let _e451 = (*uv)[1u];
phi_462_ = (_e451 > 1f);
}
let _e454 = phi_462_;
if _e454 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e455 = (*uv);
let _e456 = textureSample(uMapT, uMapS, _e455);
return _e456;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e435 = (*x);
let _e437 = (clamp(_e435, 0f, 1f) * 15f);
let _e439 = i32(floor(_e437));
let _e442 = given.uBands[_e439];
let _e447 = given.uBands[min((_e439 + 1i), 15i)];
return mix(_e442, _e447, fract(_e437));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e437 = (*p_3);
param_9 = _e437;
let _e438 = hash21_f((&param_9));
let _e439 = (*p_3);
param_10 = ((_e439 + vec2(_e438)) + vec2<f32>(17.3f, 17.3f));
let _e443 = hash21_f((&param_10));
return vec2<f32>(_e438, _e443);
}
fn rrH1_f(n: ptr<function, f32>) -> f32 {
let _e435 = (*n);
(*n) = fract((_e435 * 0.1031f));
let _e438 = (*n);
let _e440 = (*n);
(*n) = (_e440 * (_e438 + 33.33f));
let _e442 = (*n);
let _e443 = (*n);
let _e445 = (*n);
(*n) = (_e445 * (_e442 + _e443));
let _e447 = (*n);
return fract(_e447);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e435 = (*k);
(*k) = clamp(_e435, 0f, 4f);
let _e437 = (*k);
let _e439 = i32(floor(_e437));
let _e442 = given.uKind[_e439];
let _e447 = given.uKind[min((_e439 + 1i), 4i)];
let _e448 = (*k);
return mix(_e442, _e447, vec3(fract(_e448)));
}
fn rrN1_f(x_1: ptr<function, f32>) -> f32 {
var param_11: f32;
var param_12: f32;
let _e437 = (*x_1);
let _e438 = floor(_e437);
let _e439 = (*x_1);
let _e440 = (_e439 - _e438);
param_11 = _e438;
let _e441 = rrH1_f((&param_11));
param_12 = (_e438 + 1f);
let _e443 = rrH1_f((&param_12));
return mix(_e441, _e443, ((_e440 * _e440) * (3f - (2f * _e440))));
}
fn rrComb_f(r_1: ptr<function, f32>, fp: ptr<function, f32>) -> f32 {
var param_13: f32;
var phi_5779_: f32;
var phi_5775_: f32;
var phi_5773_: f32;
var phi_5772_: i32;
var phi_3106_: bool;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
phi_5779_ = 0f;
phi_5775_ = 0.42f;
phi_5773_ = 1.3f;
phi_5772_ = 0i;
loop {
let _e438 = phi_5779_;
let _e440 = phi_5775_;
let _e442 = phi_5773_;
let _e444 = phi_5772_;
local = _e438;
if (_e444 < 8i) {
let _e446 = (*fp);
let _e447 = (_e446 * _e442);
let _e448 = (_e447 > 1f);
phi_3106_ = _e448;
if !(_e448) {
let _e451 = given.uVar;
phi_3106_ = (_e451 < 0.5f);
}
let _e454 = phi_3106_;
if _e454 {
break;
}
let _e455 = (*r_1);
param_13 = (((_e455 * _e442) + (f32(_e444) * 113.7f)) + 500f);
let _e461 = rrN1_f((&param_13));
local_1 = (_e438 + ((_e440 * (_e461 - 0.5f)) * (1f - smoothstep(0.35f, 1f, _e447))));
local_2 = (_e440 * 0.93f);
local_3 = (_e442 * 2.15f);
continue;
} else {
break;
}
continuing {
let _e475 = local_1;
phi_5779_ = _e475;
let _e478 = local_2;
phi_5775_ = _e478;
let _e481 = local_3;
phi_5773_ = _e481;
phi_5772_ = (_e444 + 1i);
}
}
let _e472 = local;
return _e472;
}
fn rrMid_f(z: ptr<function, f32>) -> f32 {
let _e435 = (*z);
let _e438 = (*z);
let _e440 = (*z);
let _e444 = given.uPhrase;
let _e446 = (*z);
let _e449 = given.uTime;
return (((0.28f + (0.13f * _e435)) - ((0.032f * _e438) * _e440)) + ((0.04f * _e444) * sin(((_e446 * 1.7f) - (_e449 * 0.25f)))));
}
fn rrLane_f(q_2: ptr<function, vec2<f32>>, dy: ptr<function, f32>, H: ptr<function, f32>, hor: ptr<function, f32>, sm: ptr<function, f32>, mx: ptr<function, f32>, w0_: ptr<function, f32>, ecl: ptr<function, vec2<f32>>) -> vec3<f32> {
var w: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var c_6: vec2<f32>;
var param_29: f32;
var param_30: f32;
var hh: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var pc: vec4<f32>;
var param_33: vec2<f32>;
var ms: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var phi_5781_: f32;
var phi_5796_: vec3<f32>;
var phi_5782_: f32;
var phi_5791_: f32;
var phi_5784_: i32;
var phi_5811_: f32;
var phi_5790_: f32;
var phi_5788_: f32;
var phi_5787_: f32;
var phi_5786_: f32;
var phi_5785_: i32;
var phi_5809_: f32;
var phi_5808_: f32;
var phi_5806_: i32;
var phi_5816_: f32;
var phi_5827_: f32;
var phi_5826_: f32;
var phi_5817_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var phi_5792_: f32;
var phi_5800_: f32;
var phi_5799_: i32;
var phi_5824_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
let _e471 = given.uRes[1u];
let _e472 = (1f / _e471);
let _e475 = given.uOwn[5i];
let _e476 = (*dy);
(*dy) = max(_e476, 0.0015f);
let _e478 = (*H);
let _e479 = (*dy);
let _e480 = (_e478 / _e479);
let _e482 = (*q_2)[0u];
w = vec2<f32>((_e482 * _e480), _e480);
let _e486 = w[0u];
param_14 = _e480;
let _e487 = rrMid_f((&param_14));
let _e488 = (_e486 - _e487);
let _e489 = (*sm);
let _e490 = (_e480 - _e489);
let _e491 = (*q_2)[0u];
let _e497 = (*H);
let _e501 = (_e472 * length(vec2<f32>(_e480, (((((_e491 - 0.13f) + (0.064f * _e480)) * _e480) * _e480) / _e497))));
let _e504 = (*H);
let _e505 = (((_e472 * _e480) * _e480) / _e504);
let _e507 = (1f - smoothstep(0.1f, 0.5f, _e505));
let _e508 = (*w0_);
let _e510 = max(_e490, 0f);
let _e517 = ((((_e508 * 0.75f) * exp((_e510 * -0.33f))) * smoothstep(-0.25f, 0.5f, _e490)) + 0.012f);
let _e518 = (*w0_);
let _e521 = max(-(_e490), 0f);
let _e530 = (*w0_);
let _e532 = (-(_e530) - _e488);
let _e533 = (*w0_);
let _e534 = (_e488 - _e533);
let _e536 = given.uTime;
let _e539 = (0.15f * sin((_e536 * 0.05f)));
let _e540 = max(_e532, 0f);
let _e542 = (*w0_);
let _e546 = max(_e534, 0f);
let _e548 = (*w0_);
let _e565 = ((0.5f - abs(cos(((((_e490 * 7.5f) - (_e540 * 9f)) + _e539) * 0.5f)))) * _e507);
let _e573 = (_e532 - ((_e517 * _e565) * exp((-(_e540) / (_e542 * 1.5f)))));
let _e576 = (_e534 - ((((((_e518 * 0.75f) * exp((_e521 * -0.45f))) * (1f - smoothstep(-0.5f, 0.25f, _e490))) + 0.012f) * ((0.5f - abs(cos((((9f * (_e490 + _e546)) - _e539) * 0.5f)))) * _e507)) * exp((-(_e546) / (_e548 * 1.5f)))));
let _e578 = max((_e501 * 0.8f), 0.002f);
let _e579 = (_e578 + 0.004f);
let _e580 = (-0.004f - _e578);
let _e581 = smoothstep(_e580, _e579, _e573);
let _e585 = (_e488 < 0f);
if _e585 {
phi_5781_ = -(_e573);
} else {
phi_5781_ = _e576;
}
let _e588 = phi_5781_;
param_15 = (_e588 + select(40f, 0f, _e585));
param_16 = _e501;
let _e591 = rrComb_f((&param_15), (&param_16));
let _e595 = abs(_e588);
let _e596 = (_e595 - 0.35f);
let _e603 = (15f * _e596);
let _e622 = ((_e591 * (1f - smoothstep(25f, 90f, _e480))) + (((((0.22f * sin((_e596 * (26f + _e603)))) * (exp(((0.35f - _e595) * 1.1f)) * step(0f, _e596))) * smoothstep(0f, 0.1f, _e596)) * (1f - smoothstep(0.15f, 0.45f, ((_e501 * (26f + (30f * _e596))) * 0.16f)))) * (1f - smoothstep(8f, 30f, _e480))));
let _e623 = smoothstep(0.15f, 0.6f, _e501);
param_17 = ((_e588 * 0.8f) + 104f);
let _e626 = rrN1_f((&param_17));
param_18 = ((_e588 * 0.13f) + 61f);
let _e629 = rrN1_f((&param_18));
let _e634 = mix(_e626, mix(((1.3f * _e629) - 0.15f), 0.5f, smoothstep(1.2f, 5f, _e501)), _e623);
let _e635 = rrDirt;
let _e636 = rrIce;
param_19 = ((_e588 * 1.7f) + 209f);
let _e644 = rrN1_f((&param_19));
let _e645 = mix(_e644, 0.45f, _e623);
let _e652 = (mix(_e635, _e636, vec3(clamp((0.45f + (0.5f * _e634)), 0f, 1f))) * mix(vec3<f32>(0.82f, 0.93f, 1.06f), mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.12f, 0.84f, 0.6f), vec3(smoothstep(0.5f, 0.85f, _e645))), vec3(smoothstep(0.2f, 0.5f, _e645))));
let _e655 = given.uOwn[7i];
let _e656 = max(_e655, 0f);
phi_5796_ = _e652;
if (_e656 > 0f) {
param_20 = ((_e588 * 1.35f) + 300f);
let _e660 = rrN1_f((&param_20));
param_21 = ((_e588 * 0.2f) + 90f);
let _e663 = rrN1_f((&param_21));
param_22 = (4.99f * clamp(((1.7f * mix(_e660, _e663, _e623)) - 0.35f), 0f, 1f));
let _e669 = kindColour_f((&param_22));
phi_5796_ = mix(_e652, (((_e669 * _e669) * 1.05f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((_e656 * 0.85f)));
}
let _e677 = phi_5796_;
let _e685 = max((clamp((0.48f + (1.3f * _e622)), 0f, 1f) - (0.28f * max(-(_e475), 0f))), 0f);
let _e695 = (1f - smoothstep(0.35f, 1.1f, (_e505 * 110f)));
phi_5782_ = 0f;
if (_e695 > 0f) {
let _e700 = w[0u];
let _e703 = given.uTravel;
let _e707 = vec2<f32>((_e700 * 85f), ((_e480 + (_e703 * 0.004f)) * 62f));
let _e708 = (_e707 * 0.37f);
param_23 = _e708;
let _e709 = noise_f((&param_23));
param_24 = (_e708 + vec2<f32>(0.4f, 0.1f));
let _e711 = noise_f((&param_24));
param_25 = _e707;
let _e714 = noise_f((&param_25));
param_26 = (_e707 + vec2<f32>(0.45f, 0.1f));
let _e716 = noise_f((&param_26));
let _e719 = (_e707 * 2.3f);
param_27 = _e719;
let _e720 = noise_f((&param_27));
param_28 = (_e719 + vec2<f32>(0.45f, 0.1f));
let _e722 = noise_f((&param_28));
let _e727 = given.uTexture;
phi_5782_ = ((((0.9f * (_e709 - _e711)) + (_e714 - _e716)) + (0.7f * (_e720 - _e722))) * (_e695 * (0.5f + (1.3f * _e727))));
}
let _e733 = phi_5782_;
let _e736 = ((0.02f + (((_e685 * _e685) * (3f - (2f * _e685))) * (0.3f + _e634))) * exp(clamp(_e733, -1.6f, 0.7f)));
let _e739 = given.uOwn[6i];
let _e741 = max(-(_e739), 0f);
phi_5790_ = _e736;
if (_e741 > 0f) {
phi_5791_ = _e736;
phi_5784_ = 0i;
loop {
let _e744 = phi_5791_;
let _e746 = phi_5784_;
local_10 = _e744;
if (_e746 < 3i) {
let _e748 = (_e746 == 0i);
if _e748 {
phi_5811_ = 0.034f;
} else {
phi_5811_ = select(0.22f, 0.085f, (_e746 == 1i));
}
let _e752 = phi_5811_;
let _e754 = (max(_e501, _e505) / _e752);
let _e761 = (_e588 / _e752);
let _e762 = floor(_e761);
let _e765 = given.uTravel;
param_29 = (_e762 + 50f);
let _e770 = rrH1_f((&param_29));
c_6 = (vec2<f32>(fract(_e761), fract((((_e480 + (_e765 * 0.004f)) / _e752) + (7.3f * _e770)))) - vec2<f32>(0.5f, 0.5f));
if _e585 {
let _e777 = c_6[0u];
c_6[0u] = -(_e777);
}
let _e779 = c_6;
let _e784 = c_6[0u];
let _e788 = c_6[1u];
param_30 = (_e762 + 9f);
let _e796 = rrH1_f((&param_30));
let _e800 = c_6;
local_9 = mix(_e744, (((0.2f + _e744) * ((((1f - smoothstep(0.34f, 0.42f, length(_e779))) * (0.25f + (1.5f * clamp(((0.45f + (2f * _e784)) - (0.7f * _e788)), 0f, 1f)))) * (0.35f + (1.1f * _e796))) + (1.6f * (1f - smoothstep(0.02f, 0.1f, length((_e800 - vec2<f32>(0.15f, -0.08f)))))))) * 0.85f), (_e741 * ((1f - smoothstep(0.25f, 0.6f, _e754)) * smoothstep(0.025f, 0.07f, (_e754 + select(0f, 0.08f, _e748))))));
continue;
} else {
break;
}
continuing {
let _e1210 = local_9;
phi_5791_ = _e1210;
phi_5784_ = (_e746 + 1i);
}
}
let _e1215 = local_10;
phi_5790_ = _e1215;
}
let _e814 = phi_5790_;
let _e815 = max(_e739, 0f);
phi_5792_ = _e814;
if (_e815 > 0f) {
let _e824 = given.uTravel;
let _e827 = vec2<f32>((_e588 * 5f), (((_e480 * 3.2f) + (0.7f * sin((_e588 * 2f)))) + (_e824 * 0.012f)));
let _e828 = floor(_e827);
phi_5788_ = 9f;
phi_5787_ = 9f;
phi_5786_ = 0f;
phi_5785_ = -1i;
loop {
let _e831 = phi_5788_;
let _e833 = phi_5787_;
let _e835 = phi_5786_;
let _e837 = phi_5785_;
local_4 = _e835;
local_5 = _e833;
local_6 = _e831;
local_7 = _e835;
if (_e837 <= 1i) {
phi_5809_ = _e833;
phi_5808_ = _e831;
phi_5806_ = -1i;
phi_5816_ = _e835;
loop {
let _e840 = phi_5809_;
let _e842 = phi_5808_;
let _e844 = phi_5806_;
let _e846 = phi_5816_;
local_11 = _e842;
local_12 = _e840;
local_13 = _e846;
if (_e844 <= 1i) {
let _e850 = vec2<f32>(f32(_e844), f32(_e837));
param_31 = ((_e828 + _e850) + vec2<f32>(80f, 80f));
let _e853 = hash22_f((&param_31));
hh = _e853;
let _e858 = length((((_e850 + vec2<f32>(0.1f, 0.1f)) + (_e853 * 0.8f)) - (_e827 - _e828)));
if (_e858 < _e842) {
let _e861 = hh[0u];
phi_5827_ = _e842;
phi_5826_ = _e858;
phi_5817_ = _e861;
} else {
phi_5827_ = min(_e840, _e858);
phi_5826_ = _e842;
phi_5817_ = _e846;
}
let _e864 = phi_5827_;
let _e866 = phi_5826_;
let _e868 = phi_5817_;
local_14 = _e864;
local_15 = _e866;
local_16 = _e868;
continue;
} else {
break;
}
continuing {
let _e1228 = local_14;
phi_5809_ = _e1228;
let _e1231 = local_15;
phi_5808_ = _e1231;
phi_5806_ = (_e844 + 1i);
let _e1235 = local_16;
phi_5816_ = _e1235;
}
}
continue;
} else {
break;
}
continuing {
let _e1218 = local_11;
phi_5788_ = _e1218;
let _e1221 = local_12;
phi_5787_ = _e1221;
let _e1224 = local_13;
phi_5786_ = _e1224;
phi_5785_ = (_e837 + 1i);
}
}
let _e872 = local_4;
let _e873 = (0.1f * _e872);
let _e874 = (0.06f + _e873);
let _e877 = max((_e501 * 5f), (_e505 * 3.2f));
let _e881 = local_5;
let _e883 = local_6;
let _e884 = (_e881 - _e883);
let _e891 = local_7;
let _e899 = (1f - smoothstep(0f, 0.1f, abs(((_e884 - _e874) - 0.09f))));
phi_5792_ = mix(_e814, mix(0.01f, (((0.28f + (0.45f * _e814)) * (0.55f + (0.75f * _e891))) + (_e899 * 0.25f)), smoothstep(_e874, ((_e873 + 0.12f) + _e877), _e884)), (_e815 * (1f - smoothstep(0.4f, 1.2f, _e877))));
}
let _e907 = phi_5792_;
param_32 = clamp((_e595 * 0.55f), 0f, 1f);
let _e910 = band_f((&param_32));
let _e912 = given.uEnergy;
let _e919 = (_e907 * (1f + (((1.1f * _e912) * _e910) * smoothstep(0.3f, 0.8f, (0.5f + _e622)))));
let _e920 = (*q_2)[0u];
let _e921 = rrHw;
let _e925 = (*dy);
let _e926 = (*hor);
param_33 = vec2<f32>(((_e920 / (2f * _e921)) + 0.5f), clamp((_e925 / (_e926 + 0.5f)), 0f, 1f));
let _e931 = piece_f((&param_33));
pc = _e931;
let _e934 = pc[3u];
let _e937 = (_e931.xyz / vec3(max(_e934, 0.02f)));
let _e952 = (((_e517 * 3.4f) * pow(clamp((1f - (abs(cos(((((_e490 - (0.16f * max(_e573, 0f))) * 7.5f) + _e539) * 0.5f))) * 1.25f)), 0f, 1f), 1.5f)) * _e507);
let _e963 = w[0u];
let _e964 = (*mx);
ms = vec2<f32>((_e963 - _e964), _e490);
let _e968 = ms[1u];
let _e970 = ms[0u];
let _e976 = ms[0u];
let _e979 = ms[0u];
let _e988 = (*ecl)[0u];
let _e993 = rrSunC;
let _e996 = rrShineC;
let _e1000 = (*ecl)[1u];
let _e1003 = ((_e677 * _e919) * ((((_e993 * 0.46f) * ((1f - (0.9f * max((((1f - smoothstep(((_e952 - _e579) - 0.03f), (_e952 + _e579), _e573)) * step(0.001f, _e952)) * smoothstep(_e580, (_e579 * 2f), _e573)), (((1f - smoothstep(0.03f, 0.11f, abs((_e968 + (0.16f * _e970))))) * step(_e976, 0f)) * exp((min(_e979, 0f) * 0.6f)))))) * (1f - (0.93f * _e988)))) + (_e996 * 0.2f)) + (vec3<f32>(0.7f, 0.18f, 0.05f) * _e1000)));
let _e1006 = pc[3u];
let _e1008 = pc[3u];
let _e1014 = rrSunC;
let _e1026 = (*w0_);
let _e1034 = rrSunC;
let _e1036 = given.uKeys;
let _e1039 = w[0u];
let _e1041 = (_e480 * 22f);
param_34 = floor(vec2<f32>((_e1039 * 30f), _e1041));
let _e1044 = hash21_f((&param_34));
let _e1047 = w[0u];
phi_5800_ = 0f;
phi_5799_ = 0i;
loop {
let _e1059 = phi_5800_;
let _e1061 = phi_5799_;
local_8 = _e1059;
if (_e1061 < 4i) {
let _e1063 = f32(_e1061);
let _e1065 = select(1f, -1f, (_e1061 < 2i));
let _e1067 = (-(_e1065) * _e490);
let _e1069 = given.uVar;
if (_e1069 < 0.5f) {
break;
}
if (_e1067 < -0.05f) {
phi_5824_ = _e1059;
continue;
}
let _e1078 = (*w0_);
let _e1098 = ((_e488 - ((0.02f + (((_e1065 * _e1078) * 1.15f) * (1f - exp((-(_e1067) / (0.28f + (0.24f * (_e1063 - (floor((_e1063 / 2f)) * 2f))))))))) + (0.02f * sin((((_e1067 * 9f) - (_e536 * 0.2f)) + _e1063))))) / ((0.008f + (0.02f * _e1067)) + _e501));
param_35 = vec2<f32>(((_e1067 * 14f) - (_e536 * 0.1f)), _e1063);
let _e1111 = noise_f((&param_35));
phi_5824_ = (_e1059 + (((exp((-(_e1098) * _e1098)) * smoothstep(-0.05f, 0.05f, _e1067)) * exp((_e1067 * -1.1f))) * (0.6f + (0.5f * _e1111))));
continue;
} else {
break;
}
continuing {
let _e1117 = phi_5824_;
phi_5800_ = _e1117;
phi_5799_ = (_e1061 + 1i);
}
}
let _e1119 = rrHazeC;
let _e1121 = given.uPad;
let _e1125 = rrSunC;
let _e1129 = given.uKind[1i];
let _e1134 = local_8;
let _e1136 = (*ecl)[0u];
let _e1143 = given.uHits;
let _e1146 = (abs(_e490) - (1.8f * (1f - _e1143)));
let _e1149 = given.uKind[4i];
let _e1151 = rrSunC;
let _e1164 = (*w0_);
let _e1165 = (*w0_);
let _e1177 = given.uSpace;
let _e1188 = rrHazeC;
let _e1190 = (*ecl)[0u];
let _e1196 = rrSunC;
let _e1198 = (*dy);
return (mix(mix((((_e1119 * (0.003f + (0.008f * _e1121))) + ((((_e1125 * 0.35f) + ((_e1129 * 0.25f) * _e1121)) * _e1134) * (1f - (0.8f * _e1136)))) + (((((((_e1149 + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1151) * 0.7f) * _e1143) * smoothstep(0.75f, 1.1f, _e480)) * exp(((-(_e1146) * _e1146) * 26f))) * exp(((-(_e488) * _e488) / ((_e1164 * _e1165) * 1.2f))))), (((_e1003 + (((_e1003 * (_e937 - vec3<f32>(0.35f, 0.35f, 0.35f))) * _e1006) + (((_e937 * _e1008) * _e919) * 0.06f))) + (((((_e677 * _e1014) * 0.5f) * exp(((-(_e573) * _e573) / ((_e579 * _e579) * 6f)))) * _e581) * (0.3f + (((3f * _e517) / _e1026) * clamp((_e565 + 0.5f), 0f, 1f))))) + (((((_e1034 * _e1036) * 2.2f) * smoothstep(0.8f, 0.95f, _e1044)) * (1f - smoothstep(0f, 0.35f, length((fract(vec2<f32>((_e1047 * 30f), _e1041)) - vec2<f32>(0.5f, 0.5f)))))) * (1f - smoothstep(0.25f, 0.6f, (_e505 * 22f))))), vec3(min((_e581 + smoothstep(_e580, _e579, _e576)), 1f))), ((_e1188 * 0.75f) * (1f - (0.8f * _e1190))), vec3((1f - exp(((-(((0.008f + (0.01f * _e1121)) + (0.01f * _e1177))) * exp((1.9f * _e475))) * (_e480 - 0.5f)))))) + ((_e1196 * 0.4f) * exp((-(_e1198) / (0.002f + _e472)))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e435 = (*a);
let _e436 = cos(_e435);
let _e437 = (*a);
let _e438 = sin(_e437);
return mat2x2<f32>(vec2<f32>(_e436, -(_e438)), vec2<f32>(_e438, _e436));
}
fn rrSky_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_36: vec2<f32>;
var c_7: vec2<f32>;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var phi_5674_: vec3<f32>;
let _e448 = given.uOwn[0i];
let _e449 = max(_e448, 0f);
let _e450 = (*q_3);
let _e451 = (_e450 * 34f);
let _e452 = floor(_e451);
param_36 = _e452;
let _e453 = hash22_f((&param_36));
h_1 = _e453;
let _e455 = h_1[0u];
let _e456 = h_1[0u];
let _e457 = (_e455 * _e456);
let _e462 = given.uOwn[7i];
let _e464 = max(-(_e462), 0f);
phi_5674_ = vec3<f32>(0f, 0f, 0f);
if (_e464 > 0f) {
param_37 = 0.5f;
let _e466 = rot_f((&param_37));
let _e467 = (*q_3);
let _e469 = ((_e466 * _e467) + vec2<f32>(0.05f, -0.12f));
c_7 = _e469;
param_38 = ((_e469 * vec2<f32>(3f, 5f)) + vec2<f32>(4f, 4f));
let _e472 = noise_f((&param_38));
param_39 = ((_e469 * vec2<f32>(8f, 13f)) + vec2<f32>(9f, 9f));
let _e475 = noise_f((&param_39));
param_40 = (_e469 * 30f);
let _e477 = noise_f((&param_40));
let _e479 = c_7[1u];
let _e483 = ((_e479 * 4.2f) + ((_e472 - 0.5f) * 1.1f));
let _e485 = (-(_e483) * _e483);
let _e489 = (exp(_e485) * (0.35f + (0.8f * _e472)));
let _e497 = (*q_3);
param_41 = floor((_e497 * 90f));
let _e500 = hash21_f((&param_41));
let _e502 = (*q_3);
let _e506 = (*q_3);
param_42 = (floor((_e506 * 90f)) + vec2<f32>(21f, 21f));
let _e510 = hash22_f((&param_42));
let _e519 = given.uKind[0i];
let _e523 = given.uKind[1i];
let _e540 = given.uDrone;
let _e545 = (*q_3);
param_43 = (floor((_e545 * 90f)) + vec2<f32>(3f, 3f));
let _e549 = hash21_f((&param_43));
phi_5674_ = ((((((((mix((_e519 * _e519), (_e523 * _e523), vec3(clamp((_e475 * 1.3f), 0f, 1f))) * 0.42f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e489) * (0.6f + ((0.8f * _e475) * _e477))) * (1f - (0.75f * (smoothstep(0.35f, 0.75f, ((_e475 * 0.6f) + (_e472 * 0.5f))) * exp((_e485 * 4f)))))) * (0.75f + (0.6f * _e540))) + (((vec3<f32>(0.9f, 0.93f, 1f) * (step(0.86f, _e500) * (1f - smoothstep(0.08f, 0.3f, length(((fract((_e502 * 90f)) - vec2<f32>(0.3f, 0.3f)) - (_e510 * 0.4f))))))) * _e549) * (0.12f + (0.6f * _e489)))) * (_e464 * (1f - _e449)));
}
let _e559 = phi_5674_;
let _e561 = (*q_3)[1u];
let _e571 = given.uOwn[5i];
param_44 = (_e452 + vec2<f32>(9f, 9f));
let _e582 = hash22_f((&param_44));
return ((_e559 + mix(vec3<f32>(0.005f, 0.007f, 0.012f), (vec3<f32>(0.55f, 0.7f, 0.85f) * (0.9f - (0.5f * _e561))), vec3((_e449 * _e449)))) + (((((vec3<f32>(0.8f, 0.88f, 1f) * clamp((1f - _e571), 0f, 1f)) * (1f - _e449)) * (_e457 * (_e457 * _e457))) * 0.8f) * (1f - smoothstep(0f, 0.09f, length(((fract(_e451) - vec2<f32>(0.1f, 0.1f)) - (_e582 * 0.8f)))))));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e435 = (*p_4);
(*p_4) = fract((_e435 * 0.1031f));
let _e438 = (*p_4);
let _e439 = (*p_4);
let _e443 = (*p_4);
(*p_4) = (_e443 + vec3(dot(_e438, (_e439.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e447 = (*p_4)[0u];
let _e449 = (*p_4)[1u];
let _e452 = (*p_4)[2u];
return fract(((_e447 + _e449) * _e452));
}
fn rrPlanet_f(q_4: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, R: ptr<function, f32>) -> vec4<f32> {
var d: vec2<f32>;
var n_1: vec3<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var sh: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var phi_5673_: vec3<f32>;
let _e447 = (*q_4);
let _e448 = (*c_8);
let _e450 = (*R);
let _e452 = ((_e447 - _e448) / vec2(_e450));
d = _e452;
let _e453 = length(_e452);
let _e454 = (*R);
let _e457 = given.uRes[1u];
let _e458 = (_e454 * _e457);
let _e460 = (3f / _e458);
let _e466 = (1f - smoothstep((0.996f - _e460), (1f + (1.5f / _e458)), _e453));
let _e468 = max((_e453 - 1f), 0f);
let _e478 = vec3<f32>(_e452.x, _e452.y, sqrt(max((1f - (_e453 * _e453)), 0f)));
n_1 = _e478;
let _e480 = d[1u];
let _e482 = d[0u];
let _e484 = d[0u];
let _e487 = (_e480 * (1f + ((0.2f * _e482) * _e484)));
let _e488 = d[0u];
let _e493 = given.uTime;
let _e498 = d[0u];
let _e504 = ((0.012f * sin((((_e488 * 7f) + (_e487 * 30f)) + (_e493 * 0.02f)))) + (0.008f * sin(((_e498 * 13f) - (_e487 * 21f)))));
param_45 = (((_e487 + (_e504 * 0.4f)) * 5f) + 43f);
let _e509 = rrN1_f((&param_45));
param_46 = (((_e487 + (_e504 * 0.7f)) * 15f) + 70f);
let _e514 = rrN1_f((&param_46));
param_47 = (((_e487 + _e504) * 44f) + 190f);
let _e518 = rrN1_f((&param_47));
let _e532 = mix(mix(vec3<f32>(0.6f, 0.35f, 0.22f), vec3<f32>(0.95f, 0.79f, 0.55f), vec3(smoothstep(0.2f, 0.75f, ((0.55f * _e509) + (0.45f * _e514))))), vec3<f32>(0.6f, 0.64f, 0.68f), vec3((0.6f * smoothstep(0.45f, 0.9f, ((_e514 * 0.5f) + (abs(_e487) * 0.6f))))));
let _e535 = given.uOwn[7i];
let _e536 = max(_e535, 0f);
phi_5673_ = _e532;
if (_e536 > 0f) {
let _e538 = d[0u];
let _e539 = d[1u];
let _e540 = d[1u];
let _e553 = ((_e487 * 5f) + 0.5f);
let _e557 = vec2<f32>((((asin(clamp((_e538 / max(sqrt((1f - min((_e539 * _e540), 0.98f))), 0.1f)), -1f, 1f)) * 1.3f) + (_e493 * 0.002f)) + (0.37f * floor(_e553))), _e553);
let _e558 = floor(_e557);
param_48 = vec3<f32>(_e558.x, _e558.y, 3f);
let _e562 = hash31_f((&param_48));
let _e563 = (vec3<f32>(1f, 3.7f, 7.3f) * _e562);
sh = _e563;
let _e574 = sh[1u];
let _e578 = (length((((fract(_e557) - vec2<f32>(0.5f, 0.5f)) - ((fract(_e563.yz) - vec2<f32>(0.5f, 0.5f)) * 0.16f)) * vec2<f32>(1f, 1.35f))) / (0.2f + (0.25f * fract(_e574))));
let _e580 = sh[0u];
let _e584 = (step(0.5f, _e580) * (1f - smoothstep(0.7f, 1f, _e578)));
param_49 = (4f * fract((((_e509 * 0.9f) + (0.35f * _e514)) + (0.4f * _e584))));
let _e592 = kindColour_f((&param_49));
let _e602 = d[0u];
phi_5673_ = (mix(_e532, (((_e592 * _e592) * 0.95f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((_e536 * 0.88f))) * (1f + (((_e536 * _e584) * 0.35f) * sin(((_e578 * 8f) - (_e602 * 12f))))));
}
let _e610 = phi_5673_;
let _e613 = (_e610 * (0.82f + (0.26f * _e518)));
let _e616 = given.uKind[0i];
let _e621 = given.uDrone;
let _e626 = given.uEnergy;
param_50 = clamp(((_e487 * 0.95f) + 0.02f), 0f, 1f);
let _e631 = band_f((&param_50));
let _e639 = n_1[2u];
let _e641 = ((_e487 - 0.1f) - (0.12f * _e639));
param_51 = ((_e641 * 70f) + 90f);
let _e648 = rrN1_f((&param_51));
let _e656 = rrL;
let _e659 = rrL[2u];
let _e669 = given.uOwn[1i];
let _e674 = rrL;
let _e688 = rrSunC;
let _e692 = rrSunC;
let _e696 = rrL;
let _e703 = mix(((((_e692 * vec3<f32>(0.8f, 0.72f, 0.62f)) * 0.16f) * exp((_e468 * -34f))) * clamp((dot(_e452, _e696.xy) + 0.3f), 0f, 1f)), ((((((mix(_e613, (_e613 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e616 * 1.4f))), vec3((0.35f * _e621))) * (1f + (((1.1f * _e626) * _e631) * (0.4f + _e514)))) * (1f - (0.6f * ((smoothstep(0f, 0.015f, _e641) * (1f - smoothstep(0.12f, 0.15f, _e641))) * (0.35f + (0.65f * smoothstep(0.3f, 0.7f, _e648))))))) * 0.56f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * _e688) * (0.02f + mix(smoothstep(-0.6f, 0.95f, (dot(_e478, normalize((vec3<f32>(_e656.x, _e656.y, (_e659 * 0.6f)) + vec3<f32>(-0.1f, 0.25f, -0.75f)))) + (0.7f * max(_e669, 0f)))), (smoothstep(0.02f, 0.5f, dot(_e478, normalize(vec3<f32>(_e674.x, _e674.y, -1.05f)))) * 1.1f), max(-(_e535), 0f)))), vec3(_e466));
return vec4<f32>(_e703.x, _e703.y, _e703.z, _e466);
}
fn rrPock_f(q_5: ptr<function, vec3<f32>>) -> f32 {
var param_52: vec3<f32>;
var phi_5670_: f32;
let _e436 = (*q_5);
param_52 = floor(_e436);
let _e438 = hash31_f((&param_52));
let _e443 = (*q_5);
let _e455 = (length(((fract(_e443) - vec3<f32>(0.5f, 0.5f, 0.5f)) - ((vec3<f32>(_e438, fract((_e438 * 37.7f)), fract((_e438 * 91.3f))) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.3f))) / (0.2f + (0.14f * fract((_e438 * 17.1f)))));
if (_e455 > 1f) {
phi_5670_ = 0f;
} else {
phi_5670_ = (((1.25f * smoothstep(0f, 0.8f, _e455)) - 1f) * (1f - smoothstep(0.82f, 1f, _e455)));
}
let _e464 = phi_5670_;
return _e464;
}
fn noise_ff(p_5: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
let _e444 = (*p_5);
let _e445 = floor(_e444);
let _e446 = (*p_5);
let _e447 = fract(_e446);
f_1 = ((_e447 * _e447) * (vec3<f32>(3f, 3f, 3f) - (_e447 * 2f)));
param_53 = _e445;
let _e452 = hash31_f((&param_53));
param_54 = (_e445 + vec3<f32>(1f, 0f, 0f));
let _e454 = hash31_f((&param_54));
let _e456 = f_1[0u];
param_55 = (_e445 + vec3<f32>(0f, 1f, 0f));
let _e459 = hash31_f((&param_55));
param_56 = (_e445 + vec3<f32>(1f, 1f, 0f));
let _e461 = hash31_f((&param_56));
let _e462 = f_1[0u];
let _e465 = f_1[1u];
param_57 = (_e445 + vec3<f32>(0f, 0f, 1f));
let _e468 = hash31_f((&param_57));
param_58 = (_e445 + vec3<f32>(1f, 0f, 1f));
let _e470 = hash31_f((&param_58));
let _e471 = f_1[0u];
param_59 = (_e445 + vec3<f32>(0f, 1f, 1f));
let _e474 = hash31_f((&param_59));
param_60 = (_e445 + vec3<f32>(1f, 1f, 1f));
let _e476 = hash31_f((&param_60));
let _e477 = f_1[0u];
let _e479 = f_1[1u];
let _e482 = f_1[2u];
return mix(mix(mix(_e452, _e454, _e456), mix(_e459, _e461, _e462), _e465), mix(mix(_e468, _e470, _e471), mix(_e474, _e476, _e477), _e479), _e482);
}
fn rrShade_f(ecl_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var n_2: vec3<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var phi_5768_: vec3<f32>;
var phi_5769_: vec3<f32>;
var phi_5770_: vec3<f32>;
var phi_5771_: vec3<f32>;
let _e447 = rrS;
param_61 = (_e447 * 0.45f);
let _e449 = noise_ff((&param_61));
let _e450 = rrS;
param_62 = (_e450 * 1.7f);
let _e452 = noise_ff((&param_62));
let _e453 = rrSl;
param_63 = (_e453 * 1.7f);
let _e455 = noise_ff((&param_63));
let _e457 = rrS;
param_64 = ((_e457 * 4.1f) + vec3<f32>(9f, 9f, 9f));
let _e460 = noise_ff((&param_64));
let _e461 = rrSl;
param_65 = ((_e461 * 4.1f) + vec3<f32>(9f, 9f, 9f));
let _e464 = noise_ff((&param_65));
let _e467 = rrFine;
let _e469 = rrRough;
let _e473 = rrS;
param_66 = (_e473 * 0.8f);
let _e475 = rrPock_f((&param_66));
let _e476 = rrSl;
param_67 = (_e476 * 0.8f);
let _e478 = rrPock_f((&param_67));
let _e484 = given.uOwn[6i];
let _e486 = max(-(_e484), 0f);
let _e489 = max(_e484, 0f);
let _e494 = rrN;
let _e495 = rrL;
let _e497 = rrRough;
let _e501 = normalize(((_e494 + ((_e495 * ((((_e452 - _e455) + (((0.55f * (_e460 - _e464)) * _e467) * step(_e469, 0.9f))) + (0.5f * (_e475 - _e478))) * ((1f - (0.95f * _e486)) * (1f - (0.8f * _e489))))) * _e497)) + vec3<f32>(0f, 0f, -0.0001f)));
n_2 = _e501;
let _e502 = rrIce;
let _e503 = rrDirt;
let _e508 = rrMark;
let _e510 = rrFine;
let _e512 = rrS;
param_68 = (_e512 * 6.3f);
let _e514 = noise_ff((&param_68));
let _e518 = ((mix(_e502, _e503, vec3((0.75f * smoothstep(0.3f, 0.75f, _e449)))) * _e508) * (1f + ((0.7f * _e510) * (_e514 - 0.5f))));
let _e519 = (_e486 > 0f);
phi_5768_ = _e518;
if _e519 {
let _e520 = rrMark;
param_69 = (fract((_e520 * 9.7f)) * 4f);
let _e524 = kindColour_f((&param_69));
let _e525 = rrIce;
phi_5768_ = mix(_e518, mix((_e525 * 0.5f), (_e524 * _e524), vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(_e486));
}
let _e532 = phi_5768_;
let _e535 = given.uOwn[7i];
let _e536 = max(_e535, 0f);
phi_5769_ = _e532;
if (_e536 > 0f) {
let _e538 = rrMark;
param_70 = (fract(((_e538 * 23.7f) + 0.2f)) * 4.99f);
let _e543 = kindColour_f((&param_70));
phi_5769_ = mix(_e532, (((_e543 * _e543) + vec3<f32>(0.03f, 0.03f, 0.03f)) * (0.6f + (0.5f * _e449))), vec3((_e536 * 0.85f)));
}
let _e553 = phi_5769_;
let _e554 = rrL;
let _e558 = clamp(((dot(_e501, _e554) * 1.08f) + 0.04f), 0f, 1f);
let _e559 = rrLs;
let _e563 = clamp(((dot(_e501, _e559) * 0.6f) + 0.4f), 0f, 1f);
let _e566 = (_e558 * (0.55f + (0.45f * _e558)));
let _e567 = rrSunC;
let _e569 = rrSun;
let _e572 = (*ecl_1)[0u];
let _e577 = (*ecl_1)[1u];
let _e583 = rrShineC;
let _e587 = rrHazeC;
let _e590 = n_2[1u];
let _e596 = (_e553 * ((((((_e567 * _e566) * _e569) * (1f - (0.9f * _e572))) + (((vec3<f32>(1f, 0.3f, 0.1f) * _e577) * (0.15f + _e566)) * 0.9f)) + ((_e583 * _e563) * _e563)) + ((_e587 * 0.1f) * clamp((0.5f - (0.5f * _e590)), 0f, 1f))));
phi_5770_ = _e596;
if _e519 {
let _e597 = rrL;
let _e601 = clamp(dot(_e501, normalize((_e597 + vec3<f32>(0f, 0f, -1f)))), 0f, 1f);
let _e603 = n_2[2u];
let _e606 = (1f - clamp(-(_e603), 0f, 1f));
let _e607 = (_e601 * _e601);
let _e608 = (_e607 * _e607);
let _e609 = (_e608 * _e608);
let _e610 = rrSunC;
let _e612 = ((0.5f * _e609) * _e609);
let _e618 = (*ecl_1)[0u];
let _e624 = rrShineC;
let _e625 = rrHazeC;
phi_5770_ = (_e596 + ((((_e610 * (_e609 * (_e612 + 0.08f))) * (1f - (0.8f * _e618))) + ((((_e553 * _e606) * _e606) * (_e624 + _e625)) * 0.8f)) * _e486));
}
let _e633 = phi_5770_;
phi_5771_ = _e633;
if (_e489 > 0f) {
let _e635 = rrL;
let _e639 = clamp(dot(_e501, normalize((_e635 + vec3<f32>(0f, 0.15f, -1f)))), 0f, 1f);
let _e640 = (_e639 * _e639);
let _e641 = (_e640 * _e640);
let _e643 = rrIce;
let _e644 = rrIce;
let _e646 = rrShineC;
let _e648 = rrSunC;
let _e650 = n_2[1u];
let _e657 = rrSunC;
param_71 = floor(((_e501 * 5f) + vec3<f32>(7f, 7f, 7f)));
let _e664 = hash31_f((&param_71));
phi_5771_ = mix(_e633, (((_e633 * 0.75f) + ((_e643 * _e644) * ((_e646 * 0.35f) + ((_e648 * 0.1f) * clamp((0.4f + _e650), 0f, 1f))))) + (_e657 * ((((0.35f * _e641) * _e641) * _e641) + (0.05f * _e664)))), vec3(_e489));
}
let _e672 = phi_5771_;
let _e674 = given.uEnergy;
let _e676 = rrLoud;
let _e679 = (_e672 * (1f + ((1.2f * _e674) * _e676)));
let _e680 = rrTint;
let _e683 = rrLoud;
let _e687 = rrSunC;
let _e690 = given.uKeys;
let _e692 = rrMark;
let _e697 = rrL;
let _e704 = rrHazeC;
let _e706 = rrFog;
return mix(((_e679 + (((_e679 * (_e680 - vec3<f32>(0.3f, 0.3f, 0.3f))) * _e683) * 1.1f)) + ((((_e687 * 1.2f) * _e690) * step(0.5f, fract((_e692 * 33f)))) * smoothstep(0.6f, 1f, dot(_e501, normalize((_e697 + vec3<f32>(0f, 0f, -1f))))))), (_e704 * 0.55f), vec3(_e706));
}
fn rrStreak_f(l: ptr<function, vec4<f32>>, w_1: ptr<function, vec2<f32>>) -> f32 {
let _e437 = (*l)[0u];
let _e439 = (*w_1)[0u];
let _e440 = (_e437 - _e439);
let _e442 = (*l)[2u];
let _e444 = (*l)[2u];
let _e448 = (*w_1)[1u];
let _e450 = (*l)[1u];
let _e455 = (*l)[2u];
let _e462 = (*l)[2u];
return ((((1f - smoothstep((_e442 * 0.2f), ((_e444 * 1.2f) + 0.0001f), abs((_e448 - _e450)))) * smoothstep(0f, (_e455 + 0.0001f), _e440)) * (1f - smoothstep(0f, 1f, _e440))) * smoothstep(0.02f, 0.12f, _e462));
}
fn rrLumpAt_f(id: ptr<function, vec2<f32>>) -> vec4<f32> {
var h_2: vec2<f32>;
var param_72: vec2<f32>;
var g: vec2<f32>;
var param_73: vec2<f32>;
let _e439 = (*id);
let _e440 = rrK;
param_72 = (_e439 + vec2((_e440 * 31.7f)));
let _e444 = hash22_f((&param_72));
h_2 = _e444;
let _e445 = (*id);
let _e446 = rrK;
param_73 = ((_e445 + vec2((_e446 * 17.3f))) + vec2<f32>(71f, 71f));
let _e451 = hash22_f((&param_73));
g = _e451;
let _e452 = (*id);
let _e454 = rrCell;
let _e455 = ((_e452 + vec2<f32>(0.5f, 0.5f)) * _e454);
let _e457 = rrTilt[1];
let _e459 = rrThick;
let _e460 = (dot(_e455, _e457) / _e459);
let _e461 = rrDens;
let _e466 = rrHere;
let _e471 = g[0u];
let _e475 = rrCell[1u];
let _e477 = g[1u];
let _e479 = g[1u];
let _e481 = rrBig;
let _e486 = ((_e475 * min((0.1f + (((0.34f * _e477) * _e479) * _e481)), 0.45f)) * smoothstep(0f, 0.2f, (((_e461 * exp((-(_e460) * _e460))) * (1f + (1.1f * _e466))) - _e471)));
let _e488 = rrCell;
let _e494 = given.uTime;
let _e497 = h_2[0u];
let _e504 = (_e455 + (((_e444 - vec2<f32>(0.5f, 0.5f)) * (_e488 - vec2((2.2f * _e486)))) * (0.94f + (0.06f * sin(((_e494 * 0.13f) + (_e497 * 40f)))))));
let _e505 = h_2[0u];
return vec4<f32>(_e504.x, _e504.y, _e486, _e505);
}
fn rrShells_f(q_6: ptr<function, vec2<f32>>, ecl_2: ptr<function, vec2<f32>>, camY_1: ptr<function, f32>) {
var hit: vec4<f32>;
var hitNb: vec2<f32>;
var W: vec2<f32>;
var pc_1: vec4<f32>;
var param_74: vec2<f32>;
var w_2: vec2<f32>;
var s: vec4<f32>;
var param_75: vec2<f32>;
var l_1: vec4<f32>;
var param_76: vec2<f32>;
var nb: vec4<f32>;
var param_77: vec2<f32>;
var m: vec4<f32>;
var u: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec4<f32>;
var param_80: vec2<f32>;
var param_81: vec4<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var c_9: vec2<f32>;
var phi_5732_: f32;
var phi_5714_: f32;
var phi_5713_: f32;
var phi_5712_: i32;
var phi_5757_: f32;
var phi_5746_: bool;
var phi_2030_: bool;
var phi_2160_: bool;
var phi_2161_: bool;
var phi_5717_: f32;
var phi_5718_: f32;
var phi_5764_: f32;
var phi_5766_: f32;
var phi_5758_: f32;
var phi_5747_: bool;
var local_17: f32;
var local_18: bool;
var phi_5754_: vec3<f32>;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: bool;
let _e460 = given.uRes[1u];
let _e464 = given.uOwn[3i];
let _e466 = given.uPad;
let _e471 = given.uOwn[5i];
let _e476 = given.uSpace;
let _e484 = given.uTexture;
let _e490 = rrTilt;
rrBig = (1f + (0.6f * max(-(_e464), 0f)));
hit = vec4<f32>(0f, 0f, 0f, 0f);
hitNb = vec2<f32>(0f, 0f);
let _e496 = rrCover;
let _e498 = rrCover;
rrBehind = 1f;
rrThrough = 1f;
phi_5732_ = _e498;
phi_5714_ = (1f - _e496);
phi_5713_ = 1.3f;
phi_5712_ = 0i;
phi_5757_ = 1f;
phi_5746_ = false;
loop {
let _e500 = phi_5732_;
let _e502 = phi_5714_;
let _e504 = phi_5713_;
let _e506 = phi_5712_;
let _e508 = phi_5757_;
let _e510 = phi_5746_;
local_17 = _e502;
local_18 = _e510;
local_19 = _e508;
local_20 = _e508;
local_21 = _e508;
if (_e506 < 9i) {
let _e512 = (*q_6);
let _e515 = given.uTravel;
let _e517 = (*camY_1);
let _e519 = ((_e512 * _e504) + vec2<f32>((_e515 * 0.014f), _e517));
W = _e519;
let _e521 = given.uVar;
let _e524 = ((_e521 > 0.5f) || (_e502 < 0.03f));
phi_2030_ = _e524;
if !(_e524) {
let _e527 = W[1u];
phi_2030_ = (abs(_e527) > 0.95f);
}
let _e531 = phi_2030_;
if _e531 {
break;
}
let _e534 = W[1u];
let _e536 = W[1u];
let _e541 = (*q_6)[0u];
let _e542 = rrHw;
let _e546 = f32(_e506);
param_74 = vec2<f32>(((_e541 / (2f * _e542)) + 0.5f), clamp((1f - (_e546 * 0.11111111f)), 0f, 1f));
let _e551 = piece_f((&param_74));
pc_1 = _e551;
let _e553 = pc_1[3u];
rrHere = _e553;
let _e555 = pc_1[3u];
let _e558 = (_e551.xyz / vec3(max(_e555, 0.02f)));
let _e559 = (_e519 * transpose(_e490));
w_2 = _e559;
rrK = (_e546 + 20f);
rrCell = vec2<f32>(0.27f, 0.17f);
rrThick = 0.5f;
rrDens = select(0f, ((0.8f + (0.7f * _e484)) * exp((1.1f * _e464))), (_e506 > 1i));
let _e563 = rrCell;
param_75 = floor((_e559 / _e563));
let _e566 = rrLumpAt_f((&param_75));
s = _e566;
rrK = _e546;
rrCell = vec2<f32>(0.95f, 0.54f);
rrThick = 0.42f;
rrDens = (0.75f * exp((1.3f * _e464)));
let _e567 = rrCell;
let _e569 = floor((_e559 / _e567));
param_76 = _e569;
let _e570 = rrLumpAt_f((&param_76));
l_1 = _e570;
param_77 = (_e569 + vec2<f32>(1f, 0f));
let _e572 = rrLumpAt_f((&param_77));
nb = _e572;
let _e574 = (_e559 - _e566.xy);
let _e576 = (_e559 - _e570.xy);
let _e579 = s[2u];
let _e580 = s[2u];
let _e582 = (dot(_e574, _e574) < (_e579 * _e580));
phi_2161_ = _e582;
if _e582 {
let _e585 = given.uOwn[6i];
let _e589 = given.uOwn[7i];
let _e594 = (((abs(_e585) + abs(_e589)) + abs(_e464)) <= 0f);
phi_2160_ = _e594;
if !(_e594) {
let _e598 = l_1[2u];
let _e599 = l_1[2u];
phi_2160_ = (dot(_e576, _e576) > (_e598 * _e599));
}
let _e603 = phi_2160_;
phi_2161_ = _e603;
}
let _e605 = phi_2161_;
let _e607 = select(_e570, _e566, vec4(_e605));
m = _e607;
let _e611 = m[2u];
let _e614 = (select(_e576, _e574, vec2(_e605)) / vec2(max(_e611, 0.0001f)));
u = _e614;
let _e615 = m[2u];
let _e616 = (_e615 / (_e504 * (1f / _e460)));
let _e621 = m[3u];
param_78 = ((_e614 * 2.1f) + vec2((_e621 * 50f)));
let _e625 = noise_f((&param_78));
let _e627 = (0.98f - ((0.36f * smoothstep(3f, 6f, _e616)) * _e625));
let _e630 = given.uOwn[6i];
let _e632 = max(-(_e630), 0f);
phi_5717_ = _e627;
if (_e632 > 0f) {
phi_5717_ = mix(_e627, 0.98f, _e632);
}
let _e636 = phi_5717_;
let _e637 = max(_e630, 0f);
phi_5718_ = _e636;
if (_e637 > 0f) {
let _e640 = u[1u];
let _e642 = u[0u];
let _e645 = m[3u];
let _e649 = given.uTime;
let _e651 = m[3u];
let _e654 = ((atan2(_e640, (_e642 + 0.00001f)) + (_e645 * 40f)) + ((_e649 * 0.02f) * (_e651 - 0.5f)));
let _e655 = m[3u];
let _e658 = (4f + floor((_e655 * 2.99f)));
let _e659 = (6.2831855f / _e658);
let _e660 = (3.1415927f / _e658);
let _e671 = m[3u];
phi_5718_ = mix(_e636, (((0.97f * cos(_e660)) / cos(((_e654 - (floor((_e654 / _e659)) * _e659)) - _e660))) * (1f - (0.3f * abs(sin(((_e654 * 0.5f) + (_e671 * 9f))))))), (_e637 * smoothstep(2f, 5f, _e616)));
}
let _e683 = phi_5718_;
let _e691 = m[2u];
let _e693 = ((1f - smoothstep((_e683 - min((2f / max(_e616, 0.001f)), 0.9f)), _e683, length(_e614))) * step(0.0001f, _e691));
let _e700 = (1f - exp(((-((((0.05f + (0.09f * _e466)) * exp((1.9f * _e471))) * (0.7f + (0.6f * _e476)))) * exp(((-(_e534) * _e536) * 8f))) * (0.1f + (_e504 * 0.22f)))));
let _e701 = rrThrough;
let _e704 = rrHazeC;
param_79 = _e570;
param_80 = _e559;
let _e706 = rrStreak_f((&param_79), (&param_80));
param_81 = _e572;
param_82 = _e559;
let _e707 = rrStreak_f((&param_81), (&param_82));
let _e713 = (*ecl_2)[0u];
let _e717 = pc_1[3u];
let _e722 = pc_1[3u];
let _e727 = rrSum;
rrSum = (_e727 + (((((_e704 * ((_e701 * _e502) * _e700)) * (1f - (0.8f * max(_e706, _e707)))) * (1f - (0.8f * _e713))) * (0.7f + (0.5f * _e717))) * mix(vec3<f32>(1f, 1f, 1f), (_e558 * 1.6f), vec3((0.5f * _e722)))));
phi_5766_ = _e500;
phi_5758_ = _e508;
phi_5747_ = _e510;
if ((_e693 > _e500) && (_e500 < 0.5f)) {
hit = _e607;
let _e733 = (_e614 / vec2(_e683));
hit[0u] = _e733.x;
hit[1u] = _e733.y;
hit[2u] = _e616;
let _e741 = w_2[1u];
let _e743 = nb[1u];
let _e746 = nb[0u];
let _e748 = w_2[0u];
hitNb = vec2<f32>((_e741 - _e743), (_e746 - _e748));
let _e752 = nb[2u];
let _e753 = rrThrough;
rrBehind = _e753;
let _e754 = pc_1[3u];
rrLoud = _e754;
rrTint = _e558;
rrFog = (1f - exp(((_e504 * -0.02f) * exp((1.2f * _e471)))));
phi_5764_ = _e752;
if _e605 {
phi_5764_ = 0f;
}
let _e763 = phi_5764_;
phi_5766_ = _e693;
phi_5758_ = _e763;
phi_5747_ = true;
}
let _e765 = phi_5766_;
let _e767 = phi_5758_;
let _e769 = phi_5747_;
let _e774 = rrThrough;
rrThrough = (_e774 * (1f - (_e700 * 0.8f)));
local_22 = _e765;
local_23 = (_e502 * (1f - _e693));
local_24 = (_e504 * 1.42f);
local_25 = _e767;
local_26 = _e769;
continue;
} else {
break;
}
continuing {
let _e929 = local_22;
phi_5732_ = _e929;
let _e932 = local_23;
phi_5714_ = _e932;
let _e935 = local_24;
phi_5713_ = _e935;
phi_5712_ = (_e506 + 1i);
let _e939 = local_25;
phi_5757_ = _e939;
let _e942 = local_26;
phi_5746_ = _e942;
}
}
let _e779 = local_17;
rrCover = (1f - _e779);
let _e782 = local_18;
if _e782 {
let _e783 = hit;
let _e784 = _e783.xy;
rrN = vec3<f32>(_e783.x, _e783.y, -(sqrt(max((1f - dot(_e784, _e784)), 0f))));
let _e793 = rrN;
let _e795 = rrTilt;
let _e796 = (_e793.xy * _e795);
rrN[0u] = _e796.x;
rrN[1u] = _e796.y;
let _e802 = given.uTime;
let _e804 = hit[3u];
param_83 = (_e802 * (0.01f + (0.03f * _e804)));
let _e808 = rot_f((&param_83));
let _e809 = rrN;
rrS = (_e809 * 2.1f);
let _e811 = rrS;
let _e812 = rrL;
rrSl = (_e811 + (_e812 * 0.24f));
let _e815 = rrS;
let _e817 = (_e808 * _e815.xz);
rrS[0u] = _e817.x;
rrS[2u] = _e817.y;
let _e822 = rrSl;
let _e824 = (_e808 * _e822.xz);
rrSl[0u] = _e824.x;
rrSl[2u] = _e824.y;
let _e831 = given.uOwn[6i];
let _e832 = max(_e831, 0f);
if (_e832 > 0f) {
let _e834 = hit;
let _e835 = _e834.xy;
c_9 = _e835;
let _e837 = c_9[1u];
let _e839 = c_9[0u];
let _e842 = hit[3u];
let _e846 = hit[3u];
let _e849 = ((atan2(_e837, (_e839 + 0.00001f)) + (_e842 * 40f)) + ((_e802 * 0.02f) * (_e846 - 0.5f)));
let _e850 = hit[3u];
let _e854 = (6.2831855f / (4f + floor((_e850 * 2.99f))));
let _e860 = c_9[1u];
let _e861 = c_9[0u];
let _e864 = ((((floor((_e849 / _e854)) + 0.5f) * _e854) - _e849) + atan2(_e860, (_e861 + 0.00001f)));
let _e865 = rrN;
let _e867 = hit[3u];
if (length(_e835) < (0.45f + (0.2f * _e867))) {
phi_5754_ = vec3<f32>(0.25f, 0.3f, -1f);
} else {
phi_5754_ = vec3<f32>(cos(_e864), sin(_e864), -0.5f);
}
let _e875 = phi_5754_;
rrN = normalize(mix(_e865, _e875, vec3(_e832)));
}
let _e879 = hit[3u];
let _e881 = rrS;
rrS = (_e881 + vec3((_e879 * 40f)));
let _e884 = hit[3u];
let _e886 = rrSl;
rrSl = (_e886 + vec3((_e884 * 40f)));
let _e890 = hit[2u];
rrRough = (0.7f * smoothstep(5f, 12f, _e890));
let _e893 = hit[2u];
rrFine = (0.7f * smoothstep(18f, 50f, _e893));
let _e896 = hit[3u];
rrMark = (0.85f + (0.3f * fract((_e896 * 71f))));
let _e902 = local_19;
let _e905 = local_20;
let _e909 = hitNb[0u];
let _e915 = hitNb[1u];
let _e919 = local_21;
let _e922 = hitNb[1u];
rrSun = (1f - ((((0.9f * (1f - smoothstep((_e902 * 0.5f), ((_e905 * 1.2f) + 0.0001f), abs(_e909)))) * step(0f, _e915)) * smoothstep(0f, 0.001f, _e919)) * (1f - smoothstep(0.6f, 1.6f, _e922))));
}
return;
}
fn rrPits_f(q_7: ptr<function, vec3<f32>>) -> f32 {
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var phi_752_: bool;
let _e439 = given.uOwn[6i];
let _e442 = (max(-(_e439), 0f) > 0.99f);
phi_752_ = _e442;
if !(_e442) {
phi_752_ = (max(_e439, 0f) > 0.99f);
}
let _e447 = phi_752_;
if _e447 {
return 0f;
}
let _e449 = (1f - abs(_e439));
let _e451 = (*q_7);
param_84 = ((_e451 * 1.15f) + vec3<f32>(2f, 2f, 2f));
let _e454 = rrPock_f((&param_84));
let _e457 = (*q_7);
param_85 = ((_e457 * 3.1f) + vec3<f32>(5.3f, 5.3f, 5.3f));
let _e460 = rrPock_f((&param_85));
return (((_e449 * 0.085f) * _e454) + ((_e449 * 0.045f) * _e460));
}
fn rrShape_f(q_8: ptr<function, vec3<f32>>) -> f32 {
var param_86: vec3<f32>;
var param_87: vec3<f32>;
let _e437 = (*q_8);
param_86 = (_e437 * 1.25f);
let _e439 = noise_ff((&param_86));
let _e444 = given.uOwn[6i];
let _e446 = max(-(_e444), 0f);
let _e450 = max(_e444, 0f);
let _e453 = (*q_8);
param_87 = ((_e453 * 3.3f) + vec3<f32>(3f, 3f, 3f));
let _e456 = noise_ff((&param_87));
return ((((0.32f * (_e439 - 0.5f)) * (1f - (0.85f * _e446))) * (1f - _e450)) + (((0.2f * (_e456 - 0.5f)) * (1f - _e446)) * (1f - (0.9f * _e450))));
}
fn rrGem_f(a_1: ptr<function, vec3<f32>>) -> f32 {
var phi_5672_: f32;
var phi_5671_: i32;
var local_27: f32;
var local_28: f32;
let _e436 = (*a_1)[1u];
let _e439 = (*a_1)[2u];
phi_5672_ = (abs(((_e436 * 0.78f) + (_e439 * 0.12f))) - 0.1f);
phi_5671_ = 0i;
loop {
let _e445 = phi_5672_;
let _e447 = phi_5671_;
local_27 = _e445;
if (_e447 < 4i) {
let _e449 = f32(_e447);
let _e451 = ((_e449 * 0.785f) + 0.2f);
let _e453 = (*a_1)[0u];
let _e456 = (*a_1)[2u];
let _e460 = (*a_1)[1u];
local_28 = max(_e445, (abs((((_e453 * cos(_e451)) + (_e456 * sin(_e451))) + (_e460 * select(-0.5f, 0.35f, ((_e447 - (i32(floor((f32(_e447) / f32(2i)))) * 2i)) == 0i))))) - (0.015f * _e449)));
continue;
} else {
break;
}
continuing {
let _e483 = local_28;
phi_5672_ = _e483;
phi_5671_ = (_e447 + 1i);
}
}
let _e478 = local_27;
return ((_e478 - 0.55f) * 0.8f);
}
fn rrOwnPlace_f(q_9: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e435 = rrTurnA;
let _e436 = (*q_9);
let _e438 = (_e435 * _e436.xz);
(*q_9)[0u] = _e438.x;
(*q_9)[2u] = _e438.y;
let _e443 = rrTurnB;
let _e444 = (*q_9);
let _e446 = (_e443 * _e444.xy);
(*q_9)[0u] = _e446.x;
(*q_9)[1u] = _e446.y;
let _e450 = (*q_9);
let _e451 = rrSeed;
return (_e450 + vec3(_e451));
}
fn rrBoulder_f(uv_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, seed: ptr<function, f32>, turn_1: ptr<function, f32>) {
var param_88: f32;
var param_89: f32;
var q_10: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var phi_5676_: f32;
var phi_5675_: i32;
var phi_5683_: vec3<f32>;
var phi_5685_: vec3<f32>;
var phi_5681_: f32;
var phi_1601_: bool;
var phi_5682_: vec3<f32>;
var phi_5679_: f32;
var phi_5702_: f32;
var phi_5691_: vec3<f32>;
var phi_5686_: i32;
var phi_5687_: vec3<f32>;
var phi_5688_: vec3<f32>;
var phi_5689_: vec3<f32>;
var local_29: vec3<f32>;
var local_30: f32;
var local_31: f32;
var local_32: vec3<f32>;
var local_33: f32;
var local_34: vec3<f32>;
var local_35: i32;
let _e456 = (*uv_1);
let _e457 = (*uv_1);
let _e458 = dot(_e456, _e457);
let _e459 = (*turn_1);
param_88 = _e459;
let _e460 = rot_f((&param_88));
rrTurnA = _e460;
let _e461 = (*seed);
param_89 = (_e461 * 5f);
let _e463 = rot_f((&param_89));
rrTurnB = _e463;
let _e464 = (*seed);
rrSeed = _e464;
let _e465 = (*uv_1);
let _e472 = vec3<f32>(_e465.x, _e465.y, -(sqrt(max((1.16f - _e458), 0f))));
q_10 = _e472;
phi_5676_ = 1f;
phi_5675_ = 0i;
phi_5683_ = _e472;
loop {
let _e474 = phi_5676_;
let _e476 = phi_5675_;
let _e478 = phi_5683_;
phi_5682_ = _e478;
phi_5679_ = _e474;
if (_e476 < 13i) {
if (_e458 > 1.15f) {
phi_5682_ = _e478;
phi_5679_ = _e474;
break;
}
let _e481 = q_10;
param_90 = _e481;
let _e482 = rrOwnPlace_f((&param_90));
let _e483 = q_10;
let _e486 = rrSeed;
param_91 = (_e482 - vec3(_e486));
let _e489 = rrGem_f((&param_91));
let _e492 = given.uOwn[6i];
param_92 = _e482;
let _e495 = rrShape_f((&param_92));
param_93 = _e482;
let _e497 = rrPits_f((&param_93));
let _e498 = ((mix((length(_e483) - 0.8f), _e489, max(_e492, 0f)) - _e495) - _e497);
phi_5685_ = _e478;
phi_5681_ = _e474;
if (_e498 < _e474) {
let _e500 = q_10;
phi_5685_ = _e500;
phi_5681_ = _e498;
}
let _e502 = phi_5685_;
let _e504 = phi_5681_;
let _e505 = (_e498 < 0.006f);
local_31 = _e504;
local_32 = _e502;
phi_1601_ = _e505;
if !(_e505) {
let _e508 = q_10[2u];
phi_1601_ = (_e508 > 0.3f);
}
let _e511 = phi_1601_;
if _e511 {
phi_5682_ = _e502;
phi_5679_ = _e504;
break;
}
let _e514 = q_10[2u];
q_10[2u] = (_e514 + (_e498 * 0.8f));
continue;
} else {
break;
}
continuing {
let _e612 = local_31;
phi_5676_ = _e612;
phi_5675_ = (_e476 + 1i);
let _e616 = local_32;
phi_5683_ = _e616;
}
}
let _e518 = phi_5682_;
let _e520 = phi_5679_;
let _e521 = (*px_1);
rrCover = (1f - smoothstep(0.006f, ((2.5f * _e521) + 0.006f), _e520));
q_10 = _e518;
param_94 = _e518;
let _e526 = rrOwnPlace_f((&param_94));
phi_5702_ = 1f;
phi_5691_ = vec3<f32>(0f, 0f, 0f);
phi_5686_ = 0i;
loop {
let _e528 = phi_5702_;
let _e530 = phi_5691_;
let _e532 = phi_5686_;
local_29 = _e530;
local_30 = _e528;
if (_e532 < 4i) {
let _e534 = rrCover;
if (_e534 <= 0f) {
break;
}
if (_e532 == 0i) {
phi_5689_ = vec3<f32>(0.02f, -0.02f, -0.02f);
} else {
if (_e532 == 1i) {
phi_5688_ = vec3<f32>(-0.02f, -0.02f, 0.02f);
} else {
if (_e532 == 2i) {
phi_5687_ = vec3<f32>(-0.02f, 0.02f, -0.02f);
} else {
phi_5687_ = vec3<f32>(0.02f, 0.02f, 0.02f);
}
let _e540 = phi_5687_;
phi_5688_ = _e540;
}
let _e542 = phi_5688_;
phi_5689_ = _e542;
}
let _e544 = phi_5689_;
let _e545 = q_10;
param_95 = (_e545 + _e544);
let _e547 = rrOwnPlace_f((&param_95));
let _e548 = q_10;
let _e551 = rrSeed;
param_96 = (_e547 - vec3(_e551));
let _e554 = rrGem_f((&param_96));
let _e557 = given.uOwn[6i];
let _e558 = max(_e557, 0f);
param_97 = _e547;
let _e560 = rrShape_f((&param_97));
param_98 = _e547;
let _e562 = rrPits_f((&param_98));
let _e566 = q_10;
let _e567 = rrL;
let _e569 = (_e532 + 1i);
let _e570 = f32(_e569);
let _e572 = (_e566 + ((_e567 * 0.085f) * _e570));
param_99 = _e572;
let _e573 = rrOwnPlace_f((&param_99));
let _e576 = rrSeed;
param_100 = (_e573 - vec3(_e576));
let _e579 = rrGem_f((&param_100));
param_101 = _e573;
let _e581 = rrShape_f((&param_101));
param_102 = _e573;
let _e583 = rrPits_f((&param_102));
local_33 = min(_e528, (1.15f + ((3f * ((mix((length(_e572) - 0.8f), _e579, _e558) - _e581) - _e583)) / _e570)));
local_34 = (_e530 + (_e544 * ((mix(length((_e548 + _e544)), _e554, _e558) - _e560) - _e562)));
local_35 = _e569;
continue;
} else {
break;
}
continuing {
let _e624 = local_33;
phi_5702_ = _e624;
let _e627 = local_34;
phi_5691_ = _e627;
let _e630 = local_35;
phi_5686_ = _e630;
}
}
let _e590 = local_29;
rrN = normalize((_e590 + vec3<f32>(0f, 0f, -0.00001f)));
rrS = (_e526 * 6f);
let _e594 = q_10;
let _e595 = rrL;
param_103 = (_e594 + (_e595 * 0.04f));
let _e598 = rrOwnPlace_f((&param_103));
rrSl = (_e598 * 6f);
let _e601 = local_30;
rrSun = clamp(_e601, 0f, 1f);
rrRough = 1.1f;
let _e603 = (*px_1);
rrFine = (1f - smoothstep(0.006f, 0.02f, _e603));
param_104 = _e526;
let _e606 = rrPits_f((&param_104));
rrMark = (1f + (2.5f * min(_e606, 0f)));
rrFog = 0f;
rrLoud = 0f;
rrTint = vec3<f32>(0.5f, 0.5f, 0.5f);
return;
}
fn rrEclipse_f(x_2: ptr<function, f32>) -> vec2<f32> {
let _e435 = (*x_2);
let _e436 = rrCueX;
let _e439 = given.uCue;
let _e441 = abs((_e435 - _e436));
let _e442 = (_e441 - 0.28f);
return (vec2<f32>((1f - smoothstep(0.12f, 0.34f, _e441)), exp(((_e442 * -11f) * (_e442 * 11f)))) * smoothstep(0f, 0.25f, _e439));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_11: vec2<f32>;
var param_105: f32;
var ecl_3: vec2<f32>;
var param_106: f32;
var param_107: f32;
var ka: vec2<f32>;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var pl: vec4<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec3<f32>;
var phi_5828_: f32;
var phi_5829_: f32;
var phi_5830_: f32;
var phi_5831_: vec2<f32>;
var phi_4709_: bool;
var phi_5832_: f32;
var phi_5833_: f32;
var phi_5834_: vec2<f32>;
var phi_5839_: vec2<f32>;
var phi_5835_: f32;
var phi_5842_: f32;
var phi_5836_: f32;
var phi_5843_: vec3<f32>;
var phi_5844_: f32;
var phi_5847_: vec3<f32>;
var phi_5846_: vec3<f32>;
let _e470 = given.uOwn[0i];
let _e473 = given.uOwn[2i];
let _e476 = given.uRes[0u];
let _e480 = given.uRes[1u];
rrHw = ((0.5f * _e476) / _e480);
let _e483 = given.uLoop;
rrL = normalize(vec3<f32>(0.86f, (0.2f + (0.03f * sin((6.2831855f * _e483)))), (-0.08f - (0.8f * _e470))));
rrLs = vec3<f32>(-0.70964974f, 0.48073047f, 0.51506835f);
let _e500 = given.uTone;
rrSunC = ((mix(vec3<f32>(1f, 0.95f, 0.87f), select(vec3<f32>(0.92f, 0.98f, 1.05f), vec3<f32>(1f, 0.55f, 0.22f), vec3((_e470 < 0f))), vec3(abs(_e470))) * 2.9f) * (0.9f + (0.2f * _e500)));
let _e509 = given.uDrone;
let _e513 = given.uMic;
let _e514 = (0.3f * _e513);
let _e520 = given.uKind[0i];
rrShineC = (((mix(vec3<f32>(0.42f, 0.28f, 0.16f), vec3<f32>(0.3f, 0.16f, 0.1f), vec3(max(-(_e470), 0f))) * ((0.55f + (0.7f * _e509)) + _e514)) * 0.8f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + _e520), vec3((0.4f * _e509))));
let _e527 = vec3((_e473 < 0f));
let _e530 = vec3(abs(_e473));
rrIce = mix(vec3<f32>(0.82f, 0.85f, 0.88f), select(vec3<f32>(0.45f, 0.83f, 0.86f), vec3<f32>(0.52f, 0.25f, 0.14f), _e527), _e530);
rrDirt = mix(vec3<f32>(0.42f, 0.37f, 0.33f), select(vec3<f32>(0.12f, 0.34f, 0.46f), vec3<f32>(0.12f, 0.08f, 0.075f), _e527), _e530);
let _e534 = rrIce;
let _e535 = rrDirt;
let _e537 = rrSunC;
let _e539 = rrShineC;
let _e545 = given.uKind[1i];
let _e549 = given.uPad;
rrHazeC = ((mix(_e534, _e535, vec3<f32>(0.4f, 0.4f, 0.4f)) * ((_e537 * vec3<f32>(0.27f, 0.25f, 0.23f)) + (_e539 * 0.4f))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e545 * 1.1f)), vec3((0.6f * _e549))));
let _e555 = given.uCue;
rrCueX = (-0.75f + (1.9f * (1f - _e555)));
let _e560 = given.uVar;
let _e561 = (_e560 > 0.5f);
let _e564 = given.uOwn[1i];
let _e567 = given.uOwn[4i];
let _e570 = given.uOwn[5i];
let _e571 = max(_e567, 0f);
let _e573 = max(-(_e567), 0f);
let _e574 = (1f / _e480);
let _e575 = rrHw;
let _e576 = min(_e575, 0.95f);
if _e561 {
phi_5828_ = (-0.05f - (0.3f * _e571));
} else {
phi_5828_ = (0.09f + (0.42f * _e571));
}
let _e582 = phi_5828_;
param_105 = _e582;
let _e583 = rot_f((&param_105));
let _e584 = (*p_6);
q_11 = (_e583 * _e584);
if _e561 {
phi_5829_ = ((0.25f + (0.3f * _e573)) - (0.08f * _e571));
} else {
let _e593 = given.uPhrase;
let _e596 = q_11[0u];
let _e599 = given.uTime;
phi_5829_ = ((0.02f + (0.22f * _e573)) - ((0.012f * _e593) * sin(((_e596 * 5f) - (_e599 * 0.35f)))));
}
let _e606 = phi_5829_;
let _e608 = q_11[1u];
q_11[1u] = (_e608 - _e606);
if _e561 {
let _e610 = rrHw;
let _e615 = q_11[0u];
q_11[0u] = (_e615 + (0.12f * (1f - smoothstep(0.3f, 0.6f, _e610))));
}
if _e561 {
let _e618 = q_11[0u];
let _e619 = q_11[1u];
let _e621 = q_11[1u];
phi_5830_ = (_e618 + ((1.1f * _e619) * _e621));
} else {
let _e625 = q_11[0u];
phi_5830_ = _e625;
}
let _e627 = phi_5830_;
param_106 = _e627;
let _e628 = rrEclipse_f((&param_106));
ecl_3 = _e628;
let _e632 = exp(((0.5f * _e573) - (0.4f * _e571)));
let _e636 = given.uOwn[3i];
param_107 = 1.6f;
let _e640 = rrMid_f((&param_107));
let _e641 = (_e640 + 0.02f);
let _e645 = vec2<f32>((_e641 * 0.625f), (0.012f - (_e632 * 0.325f)));
let _e648 = rrHw;
let _e652 = ((0.4f - (0.12f * _e573)) * min(1f, (0.45f + (0.6f * _e648))));
let _e654 = given.uHits;
let _e656 = (1f - _e654);
let _e657 = ((0.08f * _e654) * _e656);
let _e659 = vec2<f32>((_e576 * 0.5f), -0.2f);
ka = _e659;
let _e662 = (_e659 + vec2<f32>((-0.14f - _e657), 0.03f));
let _e663 = q_11;
if _e561 {
phi_5831_ = _e645;
} else {
let _e664 = ka;
phi_5831_ = (((_e664 + _e662) * 0.5f) - vec2<f32>(0.012f, 0f));
}
let _e669 = phi_5831_;
let _e670 = (_e663 - _e669);
let _e672 = ka[0u];
ka[0u] = (_e672 + _e657);
let _e674 = q_11;
let _e675 = rrHw;
let _e676 = min(_e675, 1f);
let _e682 = ((_e674 - vec2<f32>((0.04f - _e676), -0.24f)) / vec2(_e652));
let _e683 = ka;
let _e685 = ((_e674 - _e683) * vec2<f32>(11.764706f, 11.764706f));
let _e687 = ((_e674 - _e662) * vec2<f32>(16.129032f, 16.129032f));
let _e689 = (dot(_e682, _e682) < 1.15f);
let _e690 = !(_e689);
phi_4709_ = _e690;
if _e690 {
phi_4709_ = (dot(_e685, _e685) < dot(_e687, _e687));
}
let _e695 = phi_4709_;
if _e561 {
phi_5833_ = 0.042f;
} else {
if _e689 {
phi_5832_ = _e652;
} else {
phi_5832_ = select(0.062f, 0.085f, _e695);
}
let _e698 = phi_5832_;
phi_5833_ = _e698;
}
let _e700 = phi_5833_;
if _e561 {
let _e701 = q_11;
phi_5839_ = ((_e701 - _e645) / vec2(_e700));
} else {
if _e689 {
phi_5834_ = _e682;
} else {
phi_5834_ = select(_e687, _e685, vec2(_e695));
}
let _e708 = phi_5834_;
phi_5839_ = _e708;
}
let _e710 = phi_5839_;
if _e561 {
phi_5842_ = 7.7f;
} else {
if _e689 {
phi_5835_ = 4.3f;
} else {
phi_5835_ = select(5.3f, 9.1f, _e695);
}
let _e714 = phi_5835_;
phi_5842_ = _e714;
}
let _e716 = phi_5842_;
let _e718 = given.uTime;
if _e689 {
phi_5836_ = 0.012f;
} else {
phi_5836_ = select(-0.027f, 0.021f, _e695);
}
let _e721 = phi_5836_;
param_108 = _e710;
param_109 = (_e574 / _e700);
param_110 = _e716;
param_111 = (_e718 * _e721);
rrBoulder_f((&param_108), (&param_109), (&param_110), (&param_111));
if ((!(_e561) && _e690) && !(_e695)) {
let _e727 = q_11[1u];
let _e729 = ka[1u];
let _e732 = q_11[0u];
let _e733 = ka[0u];
let _e742 = rrSun;
rrSun = (_e742 * (1f - (0.85f * (1f - smoothstep(0.03f, 0.075f, abs(((_e727 - _e729) + (0.2f * (_e732 - _e733)))))))));
}
let _e744 = rrCover;
param_112 = -0.2285f;
let _e745 = rot_f((&param_112));
rrTilt = _e745;
rrSum = vec3<f32>(0f, 0f, 0f);
let _e747 = (0.28f + (0.62f * _e573));
let _e748 = q_11;
param_113 = _e748;
param_114 = _e628;
param_115 = _e747;
rrShells_f((&param_113), (&param_114), (&param_115));
let _e749 = rrCover;
if (_e749 > 0f) {
param_116 = _e628;
let _e751 = rrShade_f((&param_116));
phi_5843_ = _e751;
} else {
phi_5843_ = vec3<f32>(0f, 0f, 0f);
}
let _e753 = phi_5843_;
if _e561 {
phi_5844_ = 0f;
} else {
phi_5844_ = (-0.04f + (0.04f * _e564));
}
let _e769 = phi_5844_;
let _e771 = q_11;
param_117 = _e771;
param_118 = vec2<f32>(((-(_e576) * select(0.62f, 0.9f, _e561)) - (0.25f * max(_e564, 0f))), _e769);
param_119 = (select(0.74f, 0.62f, _e561) * exp((_e564 * select(1.4f, 1.55f, (_e564 > 0f)))));
let _e772 = rrPlanet_f((&param_117), (&param_118), (&param_119));
pl = _e772;
let _e773 = (*p_6);
param_120 = _e773;
let _e774 = rrSky_f((&param_120));
let _e776 = pl[3u];
let _e784 = ((_e774 * (1f - _e776)) + (_e772.xyz * ((1f + (0.5f * _e509)) + _e514)));
if _e561 {
let _e785 = rrSunC;
let _e787 = q_11[1u];
let _e788 = max(_e787, 0f);
let _e793 = rrHazeC;
let _e795 = q_11[1u];
let _e796 = max(_e795, 0f);
let _e805 = q_11[1u];
let _e807 = q_11;
param_121 = _e807;
param_122 = -(_e805);
param_123 = (0.52f * _e632);
param_124 = _e606;
param_125 = 1.6f;
param_126 = _e641;
param_127 = (0.16f * exp((0.9f * _e636)));
param_128 = _e628;
let _e808 = rrLane_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
let _e809 = q_11[1u];
phi_5847_ = (_e753 * (1.2f + (0.8f * _e513)));
phi_5846_ = mix((_e784 + (((_e785 * 0.16f) * exp((_e788 * -70f))) + (((_e793 * 0.3f) * exp((_e796 * -16f))) * max(_e570, 0f)))), _e808, vec3((1f - smoothstep(0f, _e574, _e809))));
} else {
let _e817 = q_11[1u];
let _e820 = q_11[1u];
let _e833 = rrThrough;
let _e835 = q_11;
param_129 = _e835;
param_130 = _e574;
param_131 = _e747;
let _e836 = rrLine_f((&param_129), (&param_130), (&param_131));
let _e837 = rrThrough;
let _e842 = ecl_3[0u];
phi_5847_ = _e753;
phi_5846_ = (((_e784 * (1f - (((1f - smoothstep(-0.004f, 0.004f, _e817)) * (0.6f + (0.38f * clamp((_e820 * -4f), 0f, 1f)))) * (1f - (0.75f * max(_e470, 0f)))))) * _e833) + ((_e836 * (0.15f + (0.85f * _e837))) * (1f - (0.85f * _e842))));
}
let _e848 = phi_5847_;
let _e850 = phi_5846_;
let _e851 = rrSum;
let _e852 = rrBehind;
let _e854 = rrCover;
let _e860 = (select(0.085f, 0.06f, _e561) + (0.12f * _e656));
let _e861 = length(_e670);
let _e866 = given.uKind[4i];
let _e870 = rrSunC;
param_132 = (_e670 * 28f);
let _e875 = noise_f((&param_132));
let _e884 = (_e861 - _e860);
param_133 = ((_e851 + mix(_e850, (_e848 * _e852), vec3(_e854))) + ((((((((_e866 * 0.7f) + vec3<f32>(0.4f, 0.4f, 0.4f)) * (1f - (0.6f * _e744))) * _e870) * 0.4f) * _e654) * (0.5f + (0.7f * _e875))) * (exp(((-(_e861) * _e861) / (_e860 * _e860))) + (0.6f * exp(((-(_e884) * _e884) * 2500f))))));
let _e893 = screenOf_f((&param_133));
return _e893;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_134: f32;
var phi_5848_: f32;
let _e438 = given.uStand[0u];
param_134 = _e438;
let _e439 = rot_f((&param_134));
let _e440 = (*p_7);
(*p_7) = (_e439 * _e440);
let _e444 = given.uBend[0u];
if (_e444 > 1.5f) {
let _e446 = (6.2831855f / _e444);
let _e447 = (*p_7);
let _e448 = length(_e447);
if (_e448 > 0.00001f) {
let _e451 = (*p_7)[1u];
let _e453 = (*p_7)[0u];
phi_5848_ = atan2(_e451, _e453);
} else {
phi_5848_ = 0f;
}
let _e456 = phi_5848_;
let _e463 = abs(((_e456 - (floor((_e456 / _e446)) * _e446)) - (3.1415927f / _e444)));
(*p_7) = (vec2<f32>(cos(_e463), sin(_e463)) * _e448);
}
let _e470 = given.uBend[1u];
let _e472 = (*p_7);
let _e473 = (*p_7);
let _e478 = (*p_7);
(*p_7) = (_e478 * max(0.2f, (1f + ((0.55f * _e470) * dot(_e472, _e473)))));
let _e482 = given.uBend[2u];
let _e485 = (*p_7)[1u];
let _e488 = given.uTime;
let _e492 = (*p_7)[1u];
let _e500 = (*p_7)[0u];
let _e505 = (*p_7)[0u];
let _e514 = (*p_7);
(*p_7) = (_e514 + (vec2<f32>((sin(((_e485 * 9f) + (_e488 * 0.53f))) + (0.6f * sin(((_e492 * 21f) - (_e488 * 0.71f))))), (sin(((_e500 * 8f) - (_e488 * 0.47f))) + (0.6f * sin(((_e505 * 19f) + (_e488 * 0.67f)))))) * (0.02f * _e482)));
let _e516 = (*p_7);
let _e519 = given.uStand[3u];
let _e523 = given.uStand;
return ((_e516 / vec2(_e519)) + _e523.yz);
}
fn main_1() {
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec3<f32>;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec2<f32>;
var phi_5668_: vec2<f32>;
var phi_5669_: vec3<f32>;
let _e443 = gl_FragCoord_1[0u];
let _e446 = given.uRes[1u];
let _e448 = gl_FragCoord_1[1u];
let _e450 = gl_FragCoord_1;
let _e455 = vec4<f32>(_e443, (_e446 - _e448), _e450.z, _e450.w).xy;
let _e457 = given.uRes;
let _e461 = ((_e455 - (_e457 * 0.5f)) / vec2(_e446));
let _e463 = given.uSize;
let _e466 = (_e461 / vec2((0.5f + _e463)));
let _e468 = given.uWorld;
let _e469 = (_e468 > 0.5f);
phi_5668_ = _e466;
if _e469 {
param_135 = _e466;
let _e470 = worldStand_f((&param_135));
phi_5668_ = _e470;
}
let _e472 = phi_5668_;
param_136 = _e472;
let _e473 = render_f((&param_136));
let _e474 = max(_e473, vec3<f32>(0f, 0f, 0f));
phi_5669_ = _e474;
if _e469 {
param_137 = _e474;
param_138 = _e461;
let _e475 = worldColour_f((&param_137), (&param_138));
phi_5669_ = _e475;
}
let _e477 = phi_5669_;
param_139 = _e477;
let _e479 = given.uHue;
param_140 = _e479;
let _e480 = hueShift_f((&param_139), (&param_140));
param_141 = _e480;
let _e481 = grade_f((&param_141));
let _e483 = given.uTime;
param_142 = (_e455 + vec2((fract(_e483) * 91.7f)));
let _e488 = hash21_f((&param_142));
let _e493 = clamp((_e481 + vec3(((_e488 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e493.x, _e493.y, _e493.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
