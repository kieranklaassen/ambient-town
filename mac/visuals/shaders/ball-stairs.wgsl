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
var<private> bsW1_: vec4<f32>;
var<private> bsW2_: vec4<f32>;
var<private> bsW3_: vec4<f32>;
var<private> bsAmt: f32;
var<private> bsW4_: vec4<f32>;
var<private> bsBath: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> bsKey: vec3<f32>;
var<private> bsPaint: array<vec3<f32>, 5>;
var<private> bsC: array<vec4<f32>, 10>;
var<private> bsSun: vec3<f32>;
var<private> bsSky: vec3<f32>;
var<private> bsRay: vec3<f32>;
var<private> bsBump: vec3<f32>;
var<private> bsA: f32;
var<private> bsRide: bool;
var<private> bsGold: vec4<f32>;
var<private> bsFlow: f32;
var<private> bsPast: bool;
var<private> bsPx: f32;
var<private> bsAir: vec3<f32>;
var<private> bsWall: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e414 = (*p);
(*p) = fract((_e414 * vec2<f32>(105.354f, 406.228f)));
let _e417 = (*p);
let _e418 = (*p);
let _e421 = (*p);
(*p) = (_e421 + vec2(dot(_e417, (_e418 + vec2<f32>(47.04f, 47.04f)))));
let _e425 = (*p)[0u];
let _e427 = (*p)[1u];
return fract((_e425 * _e427));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e414 = (*c);
let _e422 = (*c)[2u];
let _e426 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e414.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e426)) * _e422);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e416 = (*c_1);
let _e421 = (*c_1);
let _e427 = (*c_1)[2u];
let _e429 = (*c_1)[1u];
let _e432 = mix(vec4<f32>(_e416.z, _e416.y, -1f, 0.6666667f), vec4<f32>(_e421.y, _e421.z, 0f, -0.33333334f), vec4(step(_e427, _e429)));
q = _e432;
let _e435 = (*c_1)[0u];
let _e440 = (*c_1)[0u];
let _e445 = q[0u];
let _e446 = (*c_1)[0u];
r = mix(vec4<f32>(_e432.x, _e432.y, _e432.w, _e435), vec4<f32>(_e440, _e432.y, _e432.z, _e432.x), vec4(step(_e445, _e446)));
let _e451 = r[0u];
let _e453 = r[3u];
let _e455 = r[1u];
let _e457 = (_e451 - min(_e453, _e455));
let _e459 = r[2u];
let _e460 = r[3u];
let _e461 = r[1u];
let _e468 = r[0u];
let _e471 = r[0u];
return vec3<f32>(abs((_e459 + ((_e460 - _e461) / ((6f * _e457) + 0.000001f)))), (_e457 / (_e468 + 0.000001f)), _e471);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5317_: bool;
let _e418 = given.uCalm;
let _e419 = (_e418 <= 0f);
phi_5317_ = _e419;
if _e419 {
let _e421 = given.uPull;
phi_5317_ = (_e421 <= 0f);
}
let _e424 = phi_5317_;
if _e424 {
let _e425 = (*c_2);
return _e425;
}
let _e426 = (*c_2);
param = _e426;
let _e427 = gradeToHsv_f((&param));
h = _e427;
let _e429 = given.uArcMid;
let _e431 = given.uArcWide;
let _e433 = h[0u];
let _e441 = h[1u];
let _e444 = h[2u];
param_1 = vec3<f32>(fract((_e429 + (_e431 * sin((6.2831855f * (_e433 - 0.32f)))))), (_e441 * 0.9f), _e444);
let _e446 = gradeToRgb_f((&param_1));
let _e447 = (*c_2);
let _e449 = given.uPull;
(*c_2) = mix(_e447, _e446, vec3(_e449));
let _e452 = (*c_2);
let _e454 = (*c_2);
(*c_2) = mix(_e454, vec3(dot(_e452, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e418));
let _e458 = min(_e418, 0.5f);
let _e459 = (*c_2);
return ((_e459 * (1f - (0.2f * _e458))) + vec3((0.024f * _e458)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e415 = (*turn);
let _e416 = (_e415 * 6.2831855f);
let _e417 = cos(_e416);
let _e418 = (*c_3);
let _e420 = (*c_3);
let _e425 = (*c_3);
return (((_e418 * _e417) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e420) * sin(_e416))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e425)) * (1f - _e417)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e414 = (*c_4);
return dot(_e414, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6221_: f32;
var phi_6222_: vec3<f32>;
var phi_6223_: f32;
let _e418 = (*c_5);
let _e422 = given.uTouch[0u];
(*c_5) = (min(_e418, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e422)));
let _e426 = (*c_5);
let _e429 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e426, vec3((1f + (select(1.1f, 0.7f, (_e429 < 0f)) * _e429)))), vec3<f32>(0f, 0f, 0f));
let _e437 = (*c_5);
param_2 = _e437;
let _e438 = worldLight_f((&param_2));
let _e441 = given.uTouch[3u];
phi_6221_ = _e438;
if (_e441 > 0f) {
let _e443 = (*c_5);
(*c_5) = max((_e443 + vec3((_e441 * (1f - (2f * min(_e438, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e451 = (*c_5);
param_3 = _e451;
let _e452 = worldLight_f((&param_3));
phi_6221_ = _e452;
}
let _e454 = phi_6221_;
let _e456 = given.uToned;
if (_e456 > 0f) {
let _e458 = clamp(_e454, 0f, 1f);
if (_e458 < 0.5f) {
let _e462 = given.uTones[0i];
let _e465 = given.uTones[1i];
phi_6222_ = mix(_e462, _e465, vec3(smoothstep(0f, 0.5f, _e458)));
} else {
let _e471 = given.uTones[1i];
let _e474 = given.uTones[2i];
phi_6222_ = mix(_e471, _e474, vec3(smoothstep(0.5f, 1f, _e458)));
}
let _e479 = phi_6222_;
let _e480 = (*c_5);
(*c_5) = mix(_e480, _e479, vec3(_e456));
}
let _e483 = (*c_5);
param_4 = _e483;
let _e484 = worldLight_f((&param_4));
let _e486 = (*c_5);
let _e489 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e484), _e486, vec3((1f + (select(1.2f, 1f, (_e489 < 0f)) * _e489)))), vec3<f32>(0f, 0f, 0f));
let _e499 = given.uMist[3u];
if (_e499 > 0f) {
let _e502 = (*p_1)[1u];
let _e504 = clamp((0.5f + _e502), 0f, 1f);
let _e506 = given.uMistFrom;
if (_e506 < 0f) {
phi_6223_ = mix(1f, (1f - _e504), -(_e506));
} else {
phi_6223_ = mix(1f, _e504, _e506);
}
let _e513 = phi_6223_;
let _e514 = (*c_5);
let _e516 = given.uMist;
(*c_5) = mix(_e514, _e516.xyz, vec3(clamp((_e499 * mix(1f, (1.4f * _e513), abs(_e506))), 0f, 1f)));
}
let _e525 = (*c_5);
let _e527 = given.uEdge;
let _e528 = (*p_1);
return (_e525 * (1f - (_e527 * smoothstep(0.3f, 1.05f, length((_e528 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e414 = (*light);
(*light) = max(_e414, vec3<f32>(0f, 0f, 0f));
let _e416 = (*light);
let _e417 = (*light);
let _e421 = (*light);
(*light) = ((_e416 * (vec3<f32>(1f, 1f, 1f) + (_e417 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e421));
let _e424 = (*light);
return pow(_e424, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bsDye_f(k: ptr<function, f32>) -> vec3<f32> {
var phi_5498_: vec3<f32>;
var phi_5499_: vec3<f32>;
var phi_5500_: vec3<f32>;
var phi_5501_: vec3<f32>;
let _e414 = (*k);
if (_e414 < 1f) {
let _e417 = bsPaint[0i];
phi_5501_ = _e417;
} else {
let _e418 = (*k);
if (_e418 < 2f) {
let _e421 = bsPaint[1i];
phi_5500_ = _e421;
} else {
let _e422 = (*k);
if (_e422 < 3f) {
let _e425 = bsPaint[2i];
phi_5499_ = _e425;
} else {
let _e426 = (*k);
if (_e426 < 4f) {
let _e429 = bsPaint[3i];
phi_5498_ = _e429;
} else {
let _e431 = bsPaint[4i];
phi_5498_ = _e431;
}
let _e433 = phi_5498_;
phi_5499_ = _e433;
}
let _e435 = phi_5499_;
phi_5500_ = _e435;
}
let _e437 = phi_5500_;
phi_5501_ = _e437;
}
let _e439 = phi_5501_;
return _e439;
}
fn bsNose_f(l: ptr<function, f32>) -> f32 {
let _e414 = (*l);
return (0.42f * min(_e414, 7.6f));
}
fn bsE_f(d: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e415 = (*d);
let _e417 = (*b);
return clamp((0.5f + ((0.5f * _e415) / _e417)), 0f, 1f);
}
fn bsLight_f(w: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> f32 {
var k_1: vec2<f32>;
var param_5: f32;
var param_6: f32;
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
var param_21: f32;
var param_22: f32;
var param_23: f32;
var phi_5492_: f32;
var phi_5494_: f32;
var phi_5496_: f32;
var phi_5490_: f32;
var phi_5493_: f32;
let _e437 = given.uOwn[6i];
let _e438 = (_e437 > 0f);
phi_5492_ = 1f;
if _e438 {
let _e439 = (*w);
let _e441 = bsBath;
let _e445 = bsBath;
let _e447 = ((_e439.xz - select(vec2<f32>(-0.1f, -0.9f), vec2<f32>(0.1f, 4.4f), vec2(_e441))) * select(0.62f, 0.42f, _e445));
let _e448 = dot(_e447, _e447);
let _e453 = (*w)[1u];
phi_5492_ = ((exp((-(_e448) * _e448)) * clamp((1.4f - (0.3f * max(_e453, 0f))), 0f, 1f)) + 0.06f);
}
let _e461 = phi_5492_;
let _e463 = (*w)[0u];
let _e464 = bsBath;
let _e466 = (_e463 + select(1.9f, 6.5f, _e464));
let _e469 = (*soft);
let _e470 = ((0.02f + (0.018f * _e466)) + _e469);
let _e471 = bsBath;
if _e471 {
let _e473 = (*w)[1u];
let _e475 = (_e473 + (_e466 * 0.89f));
let _e477 = (*w)[2u];
let _e485 = (abs((fract((((_e477 - (_e466 * 0.42f)) + 0.6f) * 0.3846154f)) - 0.5f)) * 2.6f);
let _e486 = (*w)[0u];
let _e487 = (*w)[1u];
let _e492 = (*w)[2u];
let _e493 = (*w)[1u];
k_1 = vec2<f32>(((_e486 - (1.13f * (1f - _e487))) - 0.78f), ((_e492 - (0.48f * (1f - _e493))) - 2.3f));
let _e500 = k_1[0u];
let _e504 = k_1[1u];
let _e505 = max((abs(_e500) - 0.34f), _e504);
param_5 = (0.85f - _e485);
param_6 = _e470;
let _e507 = bsE_f((&param_5), (&param_6));
param_7 = (abs((_e475 - 3.4f)) - 0.07f);
param_8 = _e470;
let _e511 = bsE_f((&param_7), (&param_8));
param_9 = (_e485 - 0.05f);
param_10 = _e470;
let _e514 = bsE_f((&param_9), (&param_10));
param_11 = (_e475 - 1.2f);
param_12 = _e470;
let _e517 = bsE_f((&param_11), (&param_12));
param_13 = (7.5f - _e475);
param_14 = _e470;
let _e520 = bsE_f((&param_13), (&param_14));
param_15 = _e505;
param_16 = 0.09f;
let _e522 = bsE_f((&param_15), (&param_16));
let _e523 = (((((_e507 * _e511) * _e514) * _e517) * _e520) * _e522);
phi_5494_ = _e523;
if (_e437 < 0f) {
param_17 = _e505;
param_18 = 0.09f;
let _e525 = bsE_f((&param_17), (&param_18));
phi_5494_ = mix(_e523, _e525, clamp(-(_e437), 0f, 1f));
}
let _e530 = phi_5494_;
if _e438 {
phi_5496_ = mix(_e530, _e461, clamp(_e437, 0f, 1f));
} else {
phi_5496_ = _e530;
}
let _e534 = phi_5496_;
return _e534;
}
let _e536 = (*w)[2u];
let _e540 = (*w)[1u];
let _e541 = (*w)[2u];
param_19 = _e541;
let _e542 = bsNose_f((&param_19));
let _e545 = ((_e536 + (0.5f * _e466)) + (0.35f * (_e540 - _e542)));
param_20 = ((abs((fract((_e545 * 1.1363636f)) - 0.5f)) * 0.88f) - 0.13f);
param_21 = _e470;
let _e558 = bsE_f((&param_20), (&param_21));
param_22 = (1.75f - (abs((fract(((_e545 * 0.18939394f) + 0.3f)) - 0.5f)) * 5.28f));
param_23 = 0.1f;
let _e560 = bsE_f((&param_22), (&param_23));
let _e561 = (_e558 * _e560);
phi_5490_ = _e561;
if (_e437 < 0f) {
phi_5490_ = mix(_e561, (0.9f + (0.1f * _e561)), clamp(-(_e437), 0f, 1f));
}
let _e569 = phi_5490_;
if _e438 {
phi_5493_ = mix(_e569, _e461, clamp(_e437, 0f, 1f));
} else {
phi_5493_ = _e569;
}
let _e573 = phi_5493_;
return _e573;
}
fn bsDeep_f(w_1: ptr<function, vec2<f32>>) -> f32 {
var s: vec4<f32>;
var phi_5488_: f32;
let _e416 = (*w_1)[1u];
let _e417 = bsW1_;
let _e420 = (*w_1)[0u];
let _e421 = bsW2_;
let _e424 = bsW3_;
let _e429 = ((fract(((((_e417 * _e416) + (_e421 * _e420)) + _e424) * vec4<f32>(0.15915494f, 0.15915494f, 0.15915494f, 0.15915494f))) * 2f) - vec4<f32>(1f, 1f, 1f, 1f));
let _e433 = (_e429 * ((abs(_e429) - vec4<f32>(1f, 1f, 1f, 1f)) * 4f));
s = _e433;
let _e434 = bsAmt;
let _e436 = bsW4_;
let _e441 = bsW4_[3u];
let _e442 = (*w_1)[0u];
let _e443 = bsBath;
let _e453 = given.uLow;
let _e455 = given.uMid;
let _e457 = given.uHigh;
let _e461 = ((_e434 + dot(_e433.xyz, _e436.xyz)) + (_e441 * dot(max((vec3<f32>(1f, 1f, 1f) - (abs((vec3((_e442 * select(1.2f, 0.5f, _e443))) - vec3<f32>(-1.6f, 0f, 1.6f))) * 0.6f)), vec3<f32>(0f, 0f, 0f)), vec3<f32>(_e453, _e455, _e457))));
let _e462 = (*w_1)[1u];
let _e463 = (_e462 - 1.2f);
let _e464 = bsBath;
if _e464 {
return _e461;
}
let _e465 = (*w_1)[0u];
let _e468 = s[3u];
let _e471 = (*w_1)[1u];
let _e474 = (((_e465 - 0.1f) - (0.3f * _e468)) / mix(1.95f, 1.2f, smoothstep(1.5f, 6f, _e471)));
let _e479 = (_e461 + (0.45f / (1f + ((0.16f * _e463) * _e463))));
if (_e479 > 0f) {
phi_5488_ = (_e479 * (1.05f - (_e474 * _e474)));
} else {
phi_5488_ = _e479;
}
let _e485 = phi_5488_;
return _e485;
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e414 = (*p_2);
(*p_2) = fract((_e414 * 0.1031f));
let _e417 = (*p_2);
let _e418 = (*p_2);
let _e422 = (*p_2);
(*p_2) = (_e422 + vec3(dot(_e417, (_e418.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e426 = (*p_2)[0u];
let _e428 = (*p_2)[1u];
let _e431 = (*p_2)[2u];
return fract(((_e426 + _e428) * _e431));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
let _e423 = (*p_3);
let _e424 = floor(_e423);
let _e425 = (*p_3);
let _e426 = fract(_e425);
f = ((_e426 * _e426) * (vec3<f32>(3f, 3f, 3f) - (_e426 * 2f)));
param_24 = _e424;
let _e431 = hash31_f((&param_24));
param_25 = (_e424 + vec3<f32>(1f, 0f, 0f));
let _e433 = hash31_f((&param_25));
let _e435 = f[0u];
param_26 = (_e424 + vec3<f32>(0f, 1f, 0f));
let _e438 = hash31_f((&param_26));
param_27 = (_e424 + vec3<f32>(1f, 1f, 0f));
let _e440 = hash31_f((&param_27));
let _e441 = f[0u];
let _e444 = f[1u];
param_28 = (_e424 + vec3<f32>(0f, 0f, 1f));
let _e447 = hash31_f((&param_28));
param_29 = (_e424 + vec3<f32>(1f, 0f, 1f));
let _e449 = hash31_f((&param_29));
let _e450 = f[0u];
param_30 = (_e424 + vec3<f32>(0f, 1f, 1f));
let _e453 = hash31_f((&param_30));
param_31 = (_e424 + vec3<f32>(1f, 1f, 1f));
let _e455 = hash31_f((&param_31));
let _e456 = f[0u];
let _e458 = f[1u];
let _e461 = f[2u];
return mix(mix(mix(_e431, _e433, _e435), mix(_e438, _e440, _e441), _e444), mix(mix(_e447, _e449, _e450), mix(_e453, _e455, _e456), _e458), _e461);
}
fn bsAxis_f(h_1: ptr<function, vec4<f32>>) -> vec3<f32> {
let _e415 = (*h_1)[0u];
let _e418 = (*h_1)[1u];
return normalize(vec3<f32>((_e415 - 0.5f), 0.75f, (_e418 - 0.5f)));
}
fn bsStep_f(a: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e416 = (*x);
let _e417 = (*a);
let _e419 = (*b_1);
let _e420 = (*a);
return smoothstep(0f, 1f, ((_e416 - _e417) / (_e419 - _e420)));
}
fn bsGrey_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e414 = (*c_6);
return dot(_e414, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn bsRich_f(c_7: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
var param_32: vec3<f32>;
let _e416 = (*c_7);
param_32 = _e416;
let _e417 = bsGrey_f((&param_32));
let _e419 = (*c_7);
let _e420 = (*k_2);
return max(mix(vec3(_e417), _e419, vec3(_e420)), vec3<f32>(0f, 0f, 0f));
}
fn bsShade_f(ball: ptr<function, vec4<f32>>, h_2: ptr<function, vec4<f32>>, gold: ptr<function, bool>, q_1: ptr<function, vec3<f32>>, w_2: ptr<function, vec3<f32>>, pc: ptr<function, vec4<f32>>) -> vec3<f32> {
var n: vec3<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: vec4<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var c_8: vec4<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var phi_5502_: f32;
var phi_5503_: vec3<f32>;
var phi_5507_: vec3<f32>;
var phi_5509_: vec3<f32>;
var phi_5508_: f32;
var phi_5505_: f32;
var phi_5504_: i32;
var phi_1568_: bool;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: f32;
var phi_5510_: f32;
var phi_5511_: f32;
var phi_5512_: f32;
var phi_5513_: f32;
var local_5: vec3<f32>;
var phi_5530_: vec3<f32>;
var phi_5526_: f32;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: f32;
let _e443 = (*q_1);
let _e444 = (*ball);
let _e448 = (*ball)[3u];
n = ((_e443 - _e444.xyz) / vec3(max(_e448, 0.001f)));
let _e452 = (*gold);
phi_5503_ = vec3<f32>(0.95f, 0.58f, 0.1f);
if !(_e452) {
let _e455 = (*h_2)[0u];
let _e459 = (0.86f + (0.28f * fract((_e455 * 31.7f))));
let _e460 = bsBath;
if _e460 {
let _e462 = (*w_2)[2u];
phi_5502_ = (_e462 * 0.3846154f);
} else {
let _e465 = (*w_2)[2u];
let _e468 = (*w_2)[0u];
phi_5502_ = ((_e465 * 0.45454544f) + (0.4f * _e468));
}
let _e472 = phi_5502_;
let _e476 = (_e472 - (floor((_e472 / 5f)) * 5f));
let _e479 = given.uOwn[2i];
param_33 = _e476;
let _e482 = bsDye_f((&param_33));
let _e483 = (_e476 + 1f);
param_34 = (_e483 - (floor((_e483 / 5f)) * 5f));
let _e488 = bsDye_f((&param_34));
let _e494 = (*h_2)[2u];
param_35 = (_e494 * 5f);
let _e496 = bsDye_f((&param_35));
let _e501 = (*pc);
let _e504 = (*pc)[0u];
let _e506 = (*pc)[1u];
let _e508 = (*pc)[2u];
param_36 = (_e501.xyz / vec3(max(max(_e504, max(_e506, _e508)), 0.001f)));
param_37 = 1.4f;
let _e514 = bsRich_f((&param_36), (&param_37));
let _e517 = (*pc)[3u];
let _e522 = (*h_2)[1u];
let _e533 = n;
let _e535 = (*h_2);
let _e538 = ((_e533 * 6f) + (_e535.xyz * 9f));
param_38 = 0.32f;
param_39 = 0.2f;
param_40 = length((fract(_e538) - vec3<f32>(0.5f, 0.5f, 0.5f)));
let _e542 = bsStep_f((&param_38), (&param_39), (&param_40));
param_41 = floor(_e538);
let _e545 = hash31_f((&param_41));
let _e549 = given.uTexture;
let _e553 = (*h_2)[2u];
phi_5503_ = (mix(mix((mix(_e496, mix(_e482, _e488, vec3(smoothstep(0.7f, 1f, fract(_e476)))), vec3(clamp(_e479, 0f, 1f))) * _e459), (_e514 * 0.75f), vec3(((0.6f * clamp((_e517 * 1.4f), 0f, 1f)) * step(0.6f, fract((_e522 * 5.7f)))))), (vec3<f32>(0.86f, 0.83f, 0.77f) * _e459), vec3((0.94f * clamp(-(_e479), 0f, 1f)))) * (1f - ((((0.65f * _e542) * step(0.55f, _e545)) * clamp((_e549 * 1.4f), 0f, 1f)) * select(0.2f, 1f, (abs((_e553 - 0.5f)) < 0.1f)))));
}
let _e562 = phi_5503_;
let _e565 = given.uOwn[7i];
let _e567 = (*gold);
phi_5507_ = _e562;
if ((_e565 > 0f) && !(_e567)) {
let _e570 = (*h_2);
param_42 = _e570;
let _e571 = bsAxis_f((&param_42));
let _e572 = clamp(_e565, 0f, 1f);
let _e574 = (1f - (0.52f * _e572));
let _e579 = n;
let _e582 = (_e579 + ((_e571 * ((1f / (_e574 * _e574)) - 1f)) * dot(_e571, _e579)));
let _e586 = (_e582 / vec3(max(length(_e582), 0.001f)));
n = _e586;
let _e588 = (*h_2)[3u];
let _e591 = (*h_2)[0u];
let _e594 = (*h_2)[2u];
let _e598 = (*h_2);
param_43 = ((_e586 * 3f) + (_e598.xyz * 9f));
let _e602 = noise_f((&param_43));
let _e605 = (*h_2)[3u];
let _e609 = n;
let _e611 = (*h_2);
param_44 = ((_e609 * 7f) + (_e611.xyz * 7f));
let _e615 = noise_f((&param_44));
param_45 = 0.05f;
param_46 = 0.01f;
param_47 = abs(((dot(_e586, vec3<f32>((_e588 - 0.5f), (0.5f - _e591), _e594)) + (0.25f * _e602)) - (0.25f * _e605)));
let _e622 = bsStep_f((&param_45), (&param_46), (&param_47));
let _e624 = (*h_2)[3u];
phi_5507_ = mix((_e562 * (1f - (_e572 * ((0.4f * _e615) - 0.12f)))), vec3<f32>(0.8f, 0.78f, 0.74f), vec3((((_e572 * 0.6f) * _e622) * step(0.62f, _e624))));
}
let _e630 = phi_5507_;
phi_5509_ = vec3<f32>(0f, 0f, 0f);
phi_5508_ = 1f;
phi_5505_ = 1f;
phi_5504_ = 0i;
loop {
let _e632 = phi_5509_;
let _e634 = phi_5508_;
let _e636 = phi_5505_;
let _e638 = phi_5504_;
local = _e636;
local_1 = _e634;
local_2 = _e634;
local_3 = _e632;
local_4 = _e634;
local_5 = _e632;
if (_e638 < 10i) {
let _e641 = bsC[_e638];
c_8 = _e641;
let _e642 = _e641.xyz;
let _e643 = (*q_1);
let _e644 = (_e642 - _e643);
let _e646 = c_8[3u];
let _e647 = bsSun;
let _e648 = dot(_e644, _e647);
let _e650 = max(dot(_e644, _e644), 0.00001f);
let _e651 = (_e646 < 0.01f);
phi_1568_ = _e651;
if !(_e651) {
let _e653 = (*ball);
phi_1568_ = (distance(_e642, _e653.xyz) < 0.001f);
}
let _e658 = phi_1568_;
let _e659 = select(1f, 0f, _e658);
let _e667 = max(_e646, 0.01f);
let _e679 = n;
let _e692 = ((((_e659 * clamp((0.15f + ((0.85f * dot(_e679, _e644)) * inverseSqrt(_e650))), 0f, 1f)) * _e646) * _e646) / max(_e650, ((_e646 * _e646) + 0.00001f)));
local_6 = (_e632 + (((_e630 * 0.5f) + vec3<f32>(0.22f, 0.22f, 0.22f)) * _e692));
local_7 = (_e634 * (1f - (0.6f * _e692)));
local_8 = (_e636 * (1f - (((0.9f * _e659) * clamp((0.58f - ((1.6f * (sqrt(max((_e650 - (_e648 * _e648)), 0f)) - _e646)) / _e667)), 0f, 1f)) * clamp((0.3f + ((1.4f * _e648) / _e667)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e902 = local_6;
phi_5509_ = _e902;
let _e905 = local_7;
phi_5508_ = _e905;
let _e908 = local_8;
phi_5505_ = _e908;
phi_5504_ = (_e638 + 1i);
}
}
let _e701 = (*w_2);
param_48 = _e701;
param_49 = 0f;
let _e702 = bsLight_f((&param_48), (&param_49));
let _e704 = local;
let _e706 = n;
let _e707 = bsSun;
let _e711 = bsKey;
let _e714 = bsSky;
let _e717 = n[1u];
let _e722 = local_1;
let _e725 = local_2;
let _e729 = bsKey;
let _e731 = bsSky;
let _e735 = local_3;
let _e738 = local_4;
let _e741 = (_e630 * ((((_e711 * 1.55f) * ((_e702 * _e704) * smoothstep(-0.1f, 1f, dot(_e706, _e707)))) + ((((_e714 * 0.58f) * (0.55f + (0.45f * _e717))) * _e722) * mix(1f, _e725, 0.6f))) + ((_e735 * ((_e729 * 0.07f) + (_e731 * 0.25f))) * _e738)));
let _e743 = (*gold);
phi_5530_ = _e741;
if ((_e565 < 0f) && !(_e743)) {
let _e747 = (*h_2)[0u];
let _e752 = (*h_2)[3u];
let _e758 = n;
let _e759 = bsRay;
let _e762 = clamp(-(dot(_e758, _e759)), 0f, 1f);
let _e764 = (*h_2)[2u];
if (_e764 < 0.2f) {
let _e767 = given.uDrone;
phi_5513_ = _e767;
} else {
let _e768 = (*h_2)[2u];
if (_e768 < 0.4f) {
let _e771 = given.uPad;
phi_5512_ = _e771;
} else {
let _e772 = (*h_2)[2u];
if (_e772 < 0.6f) {
let _e775 = given.uTexture;
phi_5511_ = _e775;
} else {
let _e776 = (*h_2)[2u];
if (_e776 < 0.8f) {
let _e779 = given.uPhrase;
phi_5510_ = _e779;
} else {
let _e781 = given.uHits;
phi_5510_ = _e781;
}
let _e783 = phi_5510_;
phi_5511_ = _e783;
}
let _e785 = phi_5511_;
phi_5512_ = _e785;
}
let _e787 = phi_5512_;
phi_5513_ = _e787;
}
let _e789 = phi_5513_;
param_50 = _e630;
param_51 = 1.5f;
let _e790 = bsRich_f((&param_50), (&param_51));
let _e799 = local_5;
phi_5530_ = mix(_e741, ((_e741 * 0.35f) + (((((_e790 * (0.25f + ((1.3f * _e762) * _e762))) + (vec3<f32>(0.252f, 0.21f, 0.14f) * pow(_e762, 4f))) + (_e799 * 0.35f)) * (0.3f + ((1.5f * fract((_e747 * 5.3f))) * fract(((_e752 * 9.1f) + 0.3f))))) * (1.9f + _e789))), vec3(clamp(-(_e565), 0f, 1f)));
}
let _e812 = phi_5530_;
let _e813 = (*w_2);
let _e815 = bsBump;
let _e818 = length((_e813.xz - _e815.xy));
let _e820 = given.uHits;
let _e823 = (_e818 - ((1f - _e820) * 2.2f));
let _e824 = bsBath;
if _e824 {
let _e826 = (*w_2)[2u];
phi_5526_ = _e826;
} else {
let _e828 = (*w_2)[2u];
phi_5526_ = (_e828 + 4f);
}
let _e831 = phi_5526_;
let _e834 = given.uCue;
let _e836 = ((_e831 * 0.07692308f) - (0.85f * _e834));
let _e838 = n[1u];
param_52 = 3f;
param_53 = 1f;
param_54 = _e818;
let _e848 = bsStep_f((&param_52), (&param_53), (&param_54));
let _e858 = (_e812 + (((_e630 + vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.4f + (0.6f * _e838))) * ((((_e820 * exp(((-(_e823) * _e823) * 9f))) * 1.5f) * _e848) + ((_e834 * 2.2f) * exp(((-(_e836) * _e836) * 50f))))));
let _e859 = (*gold);
if _e859 {
let _e860 = n;
let _e861 = bsSun;
let _e875 = bsRay;
return ((_e858 + ((vec3<f32>(0.9f, 0.62f, 0.2f) * pow(clamp(dot(_e860, normalize((_e861 + vec3<f32>(0f, 0.3f, -0.8f)))), 0f, 1f), 12f)) * 0.6f)) + (_e630 * ((0.08f + (0.5f * _e834)) + ((0.9f * clamp(-(_e565), 0f, 1f)) * (0.4f - (0.6f * dot(_e860, _e875)))))));
}
let _e884 = (*h_2)[1u];
let _e890 = given.uKeys;
let _e892 = n[1u];
return (_e858 + (((_e630 * step(0.9f, fract((_e884 * 13.1f)))) * _e890) * (0.5f + (0.5f * _e892))));
}
fn bsOver_f(d_1: ptr<function, f32>, l_1: ptr<function, f32>) -> f32 {
var param_55: f32;
var phi_5489_: f32;
let _e416 = bsBath;
if _e416 {
let _e417 = (*d_1);
phi_5489_ = _e417;
} else {
let _e418 = (*l_1);
param_55 = _e418;
let _e419 = bsNose_f((&param_55));
let _e420 = (*d_1);
let _e421 = (*d_1);
let _e422 = (*d_1);
phi_5489_ = (_e419 + (0.5f * (_e420 + sqrt(((_e421 * _e422) + 0.05f)))));
}
let _e430 = phi_5489_;
return _e430;
}
fn bsHash_f(p_4: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e414 = (*p_4);
let _e417 = fract((_e414.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
let _e422 = (_e417 + vec4(dot(_e417, (_e417.wzxy + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)))));
return fract(((_e422.xxyz + _e422.yzzw) * _e422.zywx));
}
fn bsTop_f(w_3: ptr<function, vec2<f32>>) -> f32 {
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
let _e417 = (*w_3);
param_56 = _e417;
let _e418 = bsDeep_f((&param_56));
param_57 = _e418;
let _e420 = (*w_3)[1u];
param_58 = _e420;
let _e421 = bsOver_f((&param_57), (&param_58));
return _e421;
}
fn bsHeap_f(rd: ptr<function, vec3<f32>>, w_4: ptr<function, vec3<f32>>, s_1: ptr<function, f32>, px: ptr<function, f32>, pc_1: ptr<function, vec4<f32>>) -> vec4<f32> {
var param_59: vec2<f32>;
var o: vec3<f32>;
var param_60: vec2<f32>;
var cell: vec2<f32>;
var h2_: vec4<f32>;
var acc: vec4<f32>;
var h_3: vec4<f32>;
var ball_1: vec4<f32>;
var param_61: vec2<f32>;
var at: vec2<f32>;
var b_2: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec4<f32>;
var q_2: vec3<f32>;
var param_69: vec4<f32>;
var param_70: vec4<f32>;
var param_71: bool;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec4<f32>;
var param_75: f32;
var on: vec3<f32>;
var param_76: vec2<f32>;
var phi_5536_: f32;
var phi_5537_: f32;
var phi_5538_: f32;
var phi_5599_: f32;
var phi_5560_: f32;
var phi_5555_: f32;
var phi_5552_: bool;
var phi_5549_: bool;
var phi_5547_: vec4<f32>;
var phi_5545_: vec4<f32>;
var phi_5543_: f32;
var phi_5540_: f32;
var phi_5539_: i32;
var phi_5559_: f32;
var phi_5554_: f32;
var phi_5563_: f32;
var phi_5564_: f32;
var phi_5565_: f32;
var phi_5566_: f32;
var phi_5567_: f32;
var phi_5697_: f32;
var phi_5685_: f32;
var phi_5584_: f32;
var phi_5580_: f32;
var phi_5576_: f32;
var phi_2446_: bool;
var phi_5577_: f32;
var phi_5705_: f32;
var phi_5667_: bool;
var phi_5706_: f32;
var phi_5678_: bool;
var phi_5704_: f32;
var phi_5666_: bool;
var phi_5652_: bool;
var phi_5649_: vec4<f32>;
var phi_5636_: vec4<f32>;
var phi_5633_: f32;
var phi_5631_: f32;
var local_9: f32;
var phi_5541_: i32;
var local_10: f32;
var local_11: vec4<f32>;
var local_12: vec4<f32>;
var local_13: bool;
var local_14: f32;
var local_15: bool;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var phi_2615_: bool;
var phi_2632_: bool;
var phi_2633_: bool;
var phi_2643_: bool;
var phi_2649_: bool;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: bool;
var local_24: bool;
var local_25: vec4<f32>;
var local_26: vec4<f32>;
var local_27: f32;
var local_28: f32;
let _e447 = (*rd)[1u];
let _e448 = bsBath;
if _e448 {
phi_5537_ = 0f;
} else {
let _e450 = (*w_4)[2u];
if (_e450 > 7.6f) {
phi_5536_ = 0f;
} else {
let _e453 = (*rd)[2u];
phi_5536_ = (0.42f * _e453);
}
let _e456 = phi_5536_;
let _e458 = (*w_4)[0u];
let _e462 = (*rd)[0u];
let _e465 = (*s_1);
phi_5537_ = ((_e456 - ((0.5f * min(_e458, 0f)) * _e462)) / _e465);
}
let _e468 = phi_5537_;
let _e470 = min((_e447 - _e468), -0.22f);
let _e471 = (*w_4);
param_59 = _e471.xz;
let _e473 = bsTop_f((&param_59));
let _e474 = bsA;
let _e478 = (*w_4)[1u];
let _e481 = (*rd);
bsRay = _e481;
let _e482 = bsRide;
phi_5538_ = (((_e473 - (0.2f * _e474)) - _e478) / _e470);
if _e482 {
phi_5538_ = 0f;
}
let _e484 = phi_5538_;
let _e485 = (*w_4);
let _e487 = (*rd);
let _e490 = (*s_1);
let _e493 = (_e485.xz + ((_e487.xz * _e484) / vec2(_e490)));
let _e494 = (*w_4)[1u];
let _e495 = (*rd)[1u];
o = vec3<f32>(_e493.x, _e493.y, (_e494 + (_e495 * _e484)));
let _e501 = bsRide;
if !(_e501) {
let _e503 = o;
param_60 = _e503.xy;
let _e505 = bsTop_f((&param_60));
let _e506 = bsA;
let _e510 = o[2u];
let _e513 = clamp((((_e505 - (0.15f * _e506)) - _e510) / _e470), -0.3f, 0.3f);
let _e514 = (*rd);
let _e517 = (*s_1);
let _e519 = ((_e514.xz * _e513) / vec2(_e517));
let _e520 = (*rd)[1u];
let _e525 = o;
o = (_e525 + vec3<f32>(_e519.x, _e519.y, (_e520 * _e513)));
}
let _e527 = bsBath;
let _e529 = select(vec2<f32>(-9f, -9f), vec2<f32>(-4f, 0f), vec2(_e527));
let _e530 = bsBath;
let _e532 = select(vec2<f32>(1.66f, 99f), vec2<f32>(4f, 13f), vec2(_e530));
let _e533 = o;
let _e537 = bsA;
cell = (clamp(_e533.xy, _e529, (_e532 - vec2<f32>(0.06f, 0.06f))) / vec2(_e537));
h2_ = vec4<f32>(0f, 0f, 0f, 0f);
acc = vec4<f32>(0f, 0f, 0f, 0f);
phi_5599_ = 100000f;
phi_5560_ = 0f;
phi_5555_ = 0f;
phi_5552_ = false;
phi_5549_ = false;
phi_5547_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5545_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5543_ = 100000f;
phi_5540_ = 0f;
phi_5539_ = 0i;
loop {
let _e541 = phi_5599_;
let _e543 = phi_5560_;
let _e545 = phi_5555_;
let _e547 = phi_5552_;
let _e549 = phi_5549_;
let _e551 = phi_5547_;
let _e553 = phi_5545_;
let _e555 = phi_5543_;
let _e557 = phi_5540_;
let _e559 = phi_5539_;
local_9 = _e557;
local_10 = _e555;
local_11 = _e553;
local_12 = _e551;
local_13 = _e549;
local_14 = _e557;
local_15 = _e547;
local_16 = _e557;
local_17 = _e557;
local_18 = _e557;
local_19 = _e557;
if (_e559 < 10i) {
h_3 = vec4<f32>(0.3f, 0.3f, 0.3f, 0.3f);
let _e561 = (_e559 == 9i);
if _e561 {
let _e563 = bsGold[0u];
let _e565 = o[0u];
let _e568 = bsGold[2u];
let _e570 = o[2u];
let _e573 = bsGold[1u];
let _e575 = o[1u];
let _e578 = bsGold[3u];
let _e580 = (*s_1);
let _e581 = (*s_1);
ball_1 = (vec4<f32>((_e563 - _e565), (_e568 - _e570), (_e573 - _e575), _e578) * vec4<f32>(_e580, 1f, _e581, 1f));
phi_5697_ = _e543;
phi_5685_ = _e545;
} else {
let _e590 = (_e559 - (i32(floor((f32(_e559) / f32(3i)))) * 3i));
phi_5559_ = _e543;
phi_5554_ = _e545;
if (_e590 == 0i) {
let _e593 = cell[0u];
let _e598 = ((floor(_e593) + f32((_e559 / 3i))) - 1f);
phi_5559_ = _e598;
phi_5554_ = fract(((_e598 * 0.618f) + (0.3f * fract((_e598 * 0.37f)))));
}
let _e606 = phi_5559_;
let _e608 = phi_5554_;
let _e610 = cell[1u];
let _e611 = bsFlow;
let _e617 = ((floor(((_e610 + _e611) + _e608)) + f32(_e590)) - 1f);
param_61 = vec2<f32>((_e606 + 100f), (_e617 - (floor((_e617 / 256f)) * 256f)));
let _e624 = bsHash_f((&param_61));
h_3 = _e624;
let _e626 = bsFlow;
let _e634 = bsA;
let _e635 = (((vec2<f32>(_e606, ((_e617 - _e608) - _e626)) + vec2<f32>(0.5f, 0.5f)) + ((_e624.xy - vec2<f32>(0.5f, 0.5f)) * 0.44f)) * _e634);
at = _e635;
b_2 = max((_e635 - _e532), (_e529 - _e635));
let _e640 = h_3[2u];
let _e641 = (_e640 * 5f);
let _e642 = bsA;
let _e644 = h_3[3u];
let _e646 = h_3[3u];
if (_e641 < 1f) {
let _e652 = given.uDrone;
phi_5566_ = _e652;
} else {
if (_e641 < 2f) {
let _e655 = given.uPad;
phi_5565_ = _e655;
} else {
if (_e641 < 3f) {
let _e658 = given.uTexture;
phi_5564_ = _e658;
} else {
if (_e641 < 4f) {
let _e661 = given.uPhrase;
phi_5563_ = _e661;
} else {
let _e663 = given.uHits;
phi_5563_ = _e663;
}
let _e665 = phi_5563_;
phi_5564_ = _e665;
}
let _e667 = phi_5564_;
phi_5565_ = _e667;
}
let _e669 = phi_5565_;
phi_5566_ = _e669;
}
let _e671 = phi_5566_;
let _e674 = ((_e642 * (0.44f + ((0.18f * _e644) * _e646))) * (1f + (0.14f * _e671)));
let _e677 = b_2[0u];
let _e679 = b_2[1u];
param_62 = (0.7f * _e674);
param_63 = 0f;
param_64 = max(_e677, _e679);
let _e681 = bsStep_f((&param_62), (&param_63), (&param_64));
let _e682 = (_e674 * _e681);
let _e683 = at;
let _e684 = vec2(_e682);
let _e687 = clamp(_e683, (_e529 + _e684), (_e532 - _e684));
at = _e687;
let _e688 = bsBump;
b_2 = (_e687 - _e688.xy);
param_65 = _e687;
let _e691 = bsDeep_f((&param_65));
param_66 = _e691;
let _e693 = at[1u];
param_67 = _e693;
let _e694 = bsOver_f((&param_66), (&param_67));
let _e695 = bsA;
let _e699 = o[2u];
let _e701 = bsA;
let _e706 = bsA;
let _e709 = h_3[0u];
let _e716 = bsBump[2u];
let _e717 = b_2;
let _e724 = bsBath;
phi_5567_ = _e682;
if !(_e724) {
let _e726 = h_3[3u];
phi_5567_ = (_e682 * smoothstep(0.02f, 0.2f, (_e691 + (0.3f * (_e726 - 0.5f)))));
}
let _e733 = phi_5567_;
let _e734 = at;
let _e735 = o;
let _e738 = (*s_1);
at = ((_e734 - _e735.xy) * _e738);
let _e741 = at[0u];
let _e742 = at[1u];
let _e743 = (*s_1);
ball_1 = vec4<f32>(_e741, (((((_e694 - (0.35f * _e695)) - _e699) + ((_e682 - (0.46f * _e701)) * 0.4f)) + ((_e706 * 0.2f) * (fract((_e709 * 7.3f)) - 0.5f))) + (_e716 * max((1f - (dot(_e717, _e717) * 3f)), 0f))), _e742, (_e733 * _e743));
phi_5697_ = _e606;
phi_5685_ = _e608;
}
let _e747 = phi_5697_;
let _e749 = phi_5685_;
let _e750 = ball_1;
bsC[_e559] = _e750;
let _e752 = _e750.xyz;
let _e753 = (*rd);
let _e754 = dot(_e752, _e753);
let _e760 = given.uOwn[7i];
local_21 = _e747;
local_22 = _e749;
phi_5584_ = 1f;
phi_5580_ = _e754;
phi_5576_ = (dot(_e752, _e752) - (_e754 * _e754));
if ((_e760 > 0f) && (_e559 < 9i)) {
let _e764 = h_3;
param_68 = _e764;
let _e765 = bsAxis_f((&param_68));
let _e766 = clamp(_e760, 0f, 1f);
let _e771 = ball_1;
let _e772 = _e771.xyz;
let _e773 = (_e765 * ((1f / (1f - (0.52f * _e766))) - 1f));
let _e776 = (_e772 + (_e773 * dot(_e765, _e772)));
let _e777 = (*rd);
let _e778 = (*rd);
let _e781 = (_e777 + (_e773 * dot(_e765, _e778)));
let _e782 = dot(_e781, _e781);
let _e784 = (dot(_e776, _e781) / _e782);
let _e792 = ball_1[3u];
ball_1[3u] = (_e792 * (1f + (0.22f * _e766)));
phi_5584_ = _e782;
phi_5580_ = _e784;
phi_5576_ = (dot(_e776, _e776) - ((_e784 * _e784) * _e782));
}
let _e795 = phi_5584_;
let _e797 = phi_5580_;
let _e799 = phi_5576_;
let _e801 = ball_1[3u];
let _e802 = (_e801 < 0.01f);
phi_2446_ = _e802;
if !(_e802) {
let _e804 = bsRide;
phi_2446_ = (_e561 && !(_e804));
}
let _e808 = phi_2446_;
if _e808 {
phi_5577_ = 0f;
} else {
let _e809 = ball_1[3u];
let _e813 = (*px);
phi_5577_ = clamp((((_e809 - sqrt(max(_e799, 0f))) / _e813) + 0.5f), 0f, 1f);
}
let _e818 = phi_5577_;
let _e819 = ball_1[3u];
let _e820 = ball_1[3u];
let _e826 = (_e797 - sqrt((max(((_e819 * _e820) - _e799), 0f) / _e795)));
if ((_e818 > 0f) && (_e826 < _e555)) {
phi_5705_ = _e541;
phi_5667_ = _e547;
if (_e557 > 0.5f) {
h2_ = _e551;
phi_5705_ = _e555;
phi_5667_ = true;
}
let _e832 = phi_5705_;
let _e834 = phi_5667_;
let _e835 = ball_1;
let _e836 = h_3;
phi_5704_ = _e832;
phi_5666_ = _e834;
phi_5652_ = _e561;
phi_5649_ = _e836;
phi_5636_ = _e835;
phi_5633_ = _e826;
phi_5631_ = _e818;
} else {
phi_5706_ = _e541;
phi_5678_ = _e547;
if ((_e818 > 0.5f) && (_e826 < _e541)) {
let _e840 = h_3;
h2_ = _e840;
phi_5706_ = _e826;
phi_5678_ = true;
}
let _e842 = phi_5706_;
let _e844 = phi_5678_;
phi_5704_ = _e842;
phi_5666_ = _e844;
phi_5652_ = _e549;
phi_5649_ = _e551;
phi_5636_ = _e553;
phi_5633_ = _e555;
phi_5631_ = _e557;
}
let _e846 = phi_5704_;
let _e848 = phi_5666_;
let _e850 = phi_5652_;
let _e852 = phi_5649_;
let _e854 = phi_5636_;
let _e856 = phi_5633_;
let _e858 = phi_5631_;
local_20 = _e846;
local_23 = _e848;
local_24 = _e850;
local_25 = _e852;
local_26 = _e854;
local_27 = _e856;
local_28 = _e858;
continue;
} else {
break;
}
continuing {
let _e991 = local_20;
phi_5599_ = _e991;
let _e994 = local_21;
phi_5560_ = _e994;
let _e997 = local_22;
phi_5555_ = _e997;
let _e1000 = local_23;
phi_5552_ = _e1000;
let _e1003 = local_24;
phi_5549_ = _e1003;
let _e1006 = local_25;
phi_5547_ = _e1006;
let _e1009 = local_26;
phi_5545_ = _e1009;
let _e1012 = local_27;
phi_5543_ = _e1012;
let _e1015 = local_28;
phi_5540_ = _e1015;
phi_5539_ = (_e559 + 1i);
}
}
let _e861 = local_9;
phi_5541_ = select(1i, 0i, (_e861 > 0f));
loop {
let _e865 = phi_5541_;
if (_e865 < 1i) {
let _e867 = (*rd);
let _e869 = local_10;
let _e870 = (_e867 * _e869);
q_2 = _e870;
let _e872 = o[0u];
let _e874 = q_2[0u];
let _e875 = (*s_1);
let _e879 = o[2u];
let _e881 = q_2[1u];
let _e884 = o[1u];
let _e886 = q_2[2u];
let _e887 = (*s_1);
let _e892 = local_11;
param_69 = _e892;
let _e894 = local_12;
param_70 = _e894;
let _e896 = local_13;
param_71 = _e896;
param_72 = _e870;
param_73 = vec3<f32>((_e872 + (_e874 / _e875)), (_e879 + _e881), (_e884 + (_e886 / _e887)));
let _e897 = (*pc_1);
param_74 = _e897;
let _e898 = bsShade_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74));
let _e904 = local_14;
acc = (vec4<f32>(_e898.x, _e898.y, _e898.z, 1f) * _e904);
let _e907 = local_15;
if _e907 {
let _e908 = acc;
let _e911 = local_16;
let _e913 = local_17;
let _e915 = local_18;
let _e919 = h2_[2u];
param_75 = (_e919 * 5f);
let _e921 = bsDye_f((&param_75));
let _e923 = bsSky;
let _e925 = mix((_e908.xyz / vec3<f32>(_e911, _e913, _e915)), ((_e921 * 0.4f) * _e923), vec3<f32>(0.4f, 0.4f, 0.4f));
let _e931 = local_19;
let _e934 = acc;
acc = (_e934 + (vec4<f32>(_e925.x, _e925.y, _e925.z, 1f) * (1f - _e931)));
}
continue;
} else {
break;
}
continuing {
phi_5541_ = (_e865 + 1i);
}
}
let _e937 = (*w_4);
let _e939 = (*rd)[0u];
let _e940 = (*s_1);
let _e942 = (*rd)[1u];
let _e944 = (*rd)[2u];
let _e945 = (*s_1);
let _e949 = (_e937 + (vec3<f32>((_e939 / _e940), _e942, (_e944 / _e945)) * 0.9f));
on = _e949;
let _e950 = bsBath;
let _e951 = !(_e950);
phi_2615_ = _e951;
if _e951 {
let _e953 = acc[3u];
phi_2615_ = (_e953 < 0.98f);
}
let _e956 = phi_2615_;
phi_2633_ = _e956;
if _e956 {
let _e958 = (*w_4)[0u];
let _e959 = (_e958 > 1.6f);
phi_2632_ = _e959;
if !(_e959) {
let _e962 = on[1u];
param_76 = _e949.xz;
let _e964 = bsTop_f((&param_76));
phi_2632_ = (_e962 > (_e964 - 0.1f));
}
let _e968 = phi_2632_;
phi_2633_ = _e968;
}
let _e970 = phi_2633_;
bsPast = _e970;
let _e973 = given.uOwn[6i];
let _e974 = (_e973 < 0f);
phi_2643_ = _e974;
if _e974 {
let _e976 = (*w_4)[0u];
phi_2643_ = (_e976 < -0.35f);
}
let _e979 = phi_2643_;
phi_2649_ = _e979;
if _e979 {
let _e981 = (*w_4)[2u];
phi_2649_ = (_e981 < 1f);
}
let _e984 = phi_2649_;
if _e984 {
bsPast = false;
}
let _e985 = acc;
return _e985;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_385_: bool;
var phi_392_: bool;
var phi_399_: bool;
let _e415 = (*uv)[0u];
let _e416 = (_e415 < 0f);
phi_385_ = _e416;
if !(_e416) {
let _e418 = (*uv)[0u];
phi_385_ = (_e418 > 1f);
}
let _e421 = phi_385_;
phi_392_ = _e421;
if !(_e421) {
let _e424 = (*uv)[1u];
phi_392_ = (_e424 < 0f);
}
let _e427 = phi_392_;
phi_399_ = _e427;
if !(_e427) {
let _e430 = (*uv)[1u];
phi_399_ = (_e430 > 1f);
}
let _e433 = phi_399_;
if _e433 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e434 = (*uv);
let _e435 = textureSample(uMapT, uMapS, _e434);
return _e435;
}
fn noise_ff(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
let _e419 = (*p_5);
let _e420 = floor(_e419);
let _e421 = (*p_5);
let _e422 = fract(_e421);
f_1 = ((_e422 * _e422) * (vec2<f32>(3f, 3f) - (_e422 * 2f)));
param_77 = _e420;
let _e427 = hash21_f((&param_77));
param_78 = (_e420 + vec2<f32>(1f, 0f));
let _e429 = hash21_f((&param_78));
let _e431 = f_1[0u];
param_79 = (_e420 + vec2<f32>(0f, 1f));
let _e434 = hash21_f((&param_79));
param_80 = (_e420 + vec2<f32>(1f, 1f));
let _e436 = hash21_f((&param_80));
let _e437 = f_1[0u];
let _e440 = f_1[1u];
return mix(mix(_e427, _e429, _e431), mix(_e434, _e436, _e437), _e440);
}
fn bsOpen_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var phi_5497_: vec3<f32>;
let _e421 = given.uOwn[1i];
let _e423 = clamp(-(_e421), 0f, 1f);
let _e426 = (*rd_1)[1u];
let _e427 = (_e426 - 0.02f);
let _e428 = vec3(_e423);
let _e430 = vec3(clamp(_e421, 0f, 1f));
let _e431 = mix(mix(vec3<f32>(0.95f, 0.98f, 1f), vec3<f32>(0.07f, 0.11f, 0.22f), _e428), vec3<f32>(1.7f, 0.95f, 0.55f), _e430);
let _e433 = mix(mix(vec3<f32>(0.18f, 0.38f, 0.72f), vec3<f32>(0.004f, 0.008f, 0.024f), _e428), vec3<f32>(0.4f, 0.34f, 0.55f), _e430);
let _e434 = (*rd_1);
let _e436 = abs(_e427);
let _e439 = (_e434.xz / vec2((_e436 + 0.16f)));
let _e447 = given.uTime;
param_81 = ((_e439 * 0.9f) + vec2<f32>((_e447 * 0.012f), 0f));
let _e451 = noise_ff((&param_81));
param_82 = (((_e439 * 2.1f) + vec2<f32>(5f, 5f)) + vec2<f32>((_e447 * 0.016f), 0f));
let _e458 = noise_ff((&param_82));
param_83 = (_e439 * 4.7f);
let _e462 = noise_ff((&param_83));
let _e466 = given.uPad;
if (_e427 > 0f) {
let _e472 = bsKey;
let _e481 = (*rd_1);
let _e484 = (*rd_1)[2u];
let _e489 = ((_e481.xy / vec2(max((_e484 + 1.2f), 0.2f))) * 38f);
param_84 = floor(_e489);
let _e493 = hash21_f((&param_84));
phi_5497_ = (mix(mix(_e433, _e431, vec3(exp((_e436 * -4.2f)))), ((_e431 * 1.05f) + (_e472 * 0.1f)), vec3(((smoothstep(0.46f, 0.8f, ((((_e451 * 0.55f) + (_e458 * 0.3f)) + (_e462 * 0.15f)) + (0.06f * _e466))) * 0.75f) * (1f - (0.6f * _e423))))) + ((((((vec3<f32>(0.8f, 0.85f, 1f) * _e423) * (1f - smoothstep(0f, 0.16f, length((fract(_e489) - vec2<f32>(0.5f, 0.5f)))))) * step(0.86f, _e493)) * (0.5f + (0.5f * sin(((_e447 * 0.7f) + (_e493 * 90f)))))) * 1.4f) * clamp((_e427 * 5f), 0f, 1f)));
} else {
let _e514 = (*rd_1)[0u];
let _e518 = (0.02f - _e426);
param_85 = (vec2<f32>((_e514 * 3f), (_e447 * 0.05f)) + vec2<f32>(0f, (1.5f / max(_e518, 0.02f))));
let _e523 = noise_ff((&param_85));
phi_5497_ = (mix((_e431 * 0.75f), ((_e433 * 0.8f) + vec3<f32>(0f, 0.03f, 0.03f)), vec3(clamp((_e518 * 5f), 0f, 1f))) * (0.82f + (0.3f * _e523)));
}
let _e535 = phi_5497_;
return _e535;
}
fn bsIn_f(e: ptr<function, f32>, d_2: ptr<function, f32>) -> f32 {
let _e415 = (*d_2);
let _e417 = (*e);
return clamp((0.5f - ((0.5f * _e415) / _e417)), 0f, 1f);
}
fn bsMeet_f(v: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, r_1: ptr<function, f32>) -> f32 {
var phi_5707_: f32;
let _e416 = (*v);
let _e417 = (*rd_2);
let _e418 = dot(_e416, _e417);
let _e419 = (*r_1);
let _e420 = (*r_1);
let _e422 = (*v);
let _e423 = (*v);
let _e427 = (((_e419 * _e420) - dot(_e422, _e423)) + (_e418 * _e418));
if (_e427 > 0f) {
phi_5707_ = (_e418 - sqrt(_e427));
} else {
phi_5707_ = 100000f;
}
let _e432 = phi_5707_;
return _e432;
}
fn bsAlong_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var q_3: vec2<f32>;
let _e416 = (*p_6)[0u];
let _e419 = (*p_6)[2u];
q_3 = (mat2x2<f32>(vec2<f32>(0.5f, -0.8660254f), vec2<f32>(0.8660254f, 0.5f)) * vec2<f32>((_e416 + 6f), _e419));
let _e423 = q_3[1u];
let _e425 = q_3[0u];
return (6f * (atan2(_e423, _e425) + 1.0471976f));
}
fn bsPlace_f(p_7: ptr<function, vec3<f32>>, rho: ptr<function, f32>) -> vec2<f32> {
var param_86: vec3<f32>;
let _e417 = (*p_7)[0u];
let _e420 = (*p_7)[2u];
(*rho) = length(vec2<f32>((_e417 + 6f), _e420));
let _e423 = (*rho);
let _e426 = (*rho);
let _e429 = (*p_7);
param_86 = _e429;
let _e430 = bsAlong_f((&param_86));
return vec2<f32>(((12f * (_e423 - 6f)) / (_e426 + 6f)), _e430);
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_87: vec3<f32>;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var gp: vec2<f32>;
var param_91: vec2<f32>;
var ro: vec3<f32>;
var rd_3: vec3<f32>;
var w_5: vec3<f32>;
var rl: vec3<f32>;
var pos: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var uv_1: vec2<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: f32;
var er: vec2<f32>;
var param_102: f32;
var lit: vec3<f32>;
var tile: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var q_4: vec3<f32>;
var param_108: vec2<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var h_4: vec4<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: vec4<f32>;
var q_5: vec3<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var d_3: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: f32;
var q_6: vec3<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var c_9: vec3<f32>;
var n_1: vec3<f32>;
var param_144: vec2<f32>;
var q_7: vec3<f32>;
var m: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var a_1: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: f32;
var pr: vec3<f32>;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var b_3: vec4<f32>;
var n_2: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var phi_5708_: f32;
var phi_2960_: bool;
var phi_5709_: i32;
var phi_5710_: vec2<f32>;
var phi_5711_: vec3<f32>;
var phi_5712_: vec3<f32>;
var phi_5867_: f32;
var phi_5853_: f32;
var phi_5825_: f32;
var phi_5809_: f32;
var phi_5800_: f32;
var phi_5773_: f32;
var phi_5764_: f32;
var phi_5755_: f32;
var phi_5723_: i32;
var phi_5718_: bool;
var phi_5713_: i32;
var phi_5912_: f32;
var phi_5910_: f32;
var phi_5908_: f32;
var phi_5907_: bool;
var phi_5906_: i32;
var phi_6219_: bool;
var phi_5913_: f32;
var phi_5923_: f32;
var phi_5918_: i32;
var phi_5922_: f32;
var phi_5925_: i32;
var phi_5924_: f32;
var phi_6044_: f32;
var phi_6026_: f32;
var phi_6008_: f32;
var phi_5866_: f32;
var phi_5799_: f32;
var phi_5790_: f32;
var phi_5781_: vec3<f32>;
var phi_5763_: f32;
var phi_5754_: f32;
var phi_5745_: vec3<f32>;
var phi_5717_: bool;
var phi_5714_: i32;
var phi_5876_: f32;
var phi_5877_: f32;
var phi_5878_: f32;
var phi_5895_: f32;
var phi_5892_: i32;
var phi_5893_: f32;
var local_29: f32;
var local_30: f32;
var phi_6119_: f32;
var phi_6034_: f32;
var phi_6016_: f32;
var phi_5994_: vec3<f32>;
var phi_5937_: bool;
var phi_5887_: f32;
var phi_5882_: vec3<f32>;
var phi_5891_: vec3<f32>;
var phi_6106_: f32;
var phi_6084_: vec3<f32>;
var phi_6118_: f32;
var phi_6102_: f32;
var phi_6080_: vec3<f32>;
var phi_6033_: f32;
var phi_6015_: f32;
var phi_5993_: vec3<f32>;
var phi_5936_: bool;
var phi_5715_: vec2<f32>;
var local_31: bool;
var phi_5761_: f32;
var phi_5752_: f32;
var phi_5719_: i32;
var local_32: f32;
var local_33: f32;
var phi_6038_: f32;
var phi_6020_: f32;
var local_34: i32;
var phi_4021_: bool;
var phi_5786_: f32;
var phi_5777_: vec3<f32>;
var phi_5768_: f32;
var phi_5759_: f32;
var phi_5750_: f32;
var phi_5732_: vec3<f32>;
var phi_5724_: i32;
var local_35: f32;
var local_36: f32;
var phi_5868_: f32;
var phi_5871_: vec3<f32>;
var phi_5870_: f32;
var phi_6108_: f32;
var phi_6086_: vec3<f32>;
var phi_5977_: vec3<f32>;
var local_37: i32;
var phi_4218_: bool;
var phi_5757_: f32;
var phi_5748_: f32;
var phi_5727_: i32;
var local_38: f32;
var local_39: f32;
var phi_5854_: f32;
var local_40: f32;
var phi_5856_: f32;
var local_41: f32;
var local_42: f32;
var phi_5858_: f32;
var phi_5792_: f32;
var phi_5783_: f32;
var phi_5765_: f32;
var phi_5756_: f32;
var phi_5747_: f32;
var phi_5738_: vec3<f32>;
var phi_5728_: i32;
var phi_5830_: f32;
var phi_5829_: f32;
var phi_5828_: i32;
var local_43: f32;
var local_44: f32;
var phi_5831_: f32;
var phi_6070_: f32;
var phi_6007_: vec3<f32>;
var phi_5840_: f32;
var phi_5839_: f32;
var phi_6069_: f32;
var phi_6043_: f32;
var phi_6025_: f32;
var phi_6006_: vec3<f32>;
var phi_6130_: f32;
var phi_6112_: f32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: vec3<f32>;
var local_49: vec3<f32>;
var local_50: f32;
var local_51: f32;
var local_52: f32;
var local_53: vec3<f32>;
var local_54: f32;
var local_55: f32;
var local_56: f32;
var phi_5813_: vec3<f32>;
var phi_5810_: i32;
var local_57: f32;
var local_58: f32;
var local_59: f32;
var phi_5812_: vec3<f32>;
var phi_5811_: i32;
var local_60: vec3<f32>;
var local_61: f32;
var local_62: f32;
var local_63: f32;
var local_64: f32;
var local_65: f32;
var local_66: f32;
var local_67: f32;
var local_68: f32;
var local_69: i32;
var local_70: bool;
var local_71: f32;
var local_72: bool;
var local_73: f32;
var local_74: f32;
var local_75: f32;
var local_76: f32;
var local_77: f32;
var local_78: vec3<f32>;
var local_79: f32;
var local_80: f32;
var local_81: f32;
var local_82: f32;
var local_83: vec3<f32>;
var local_84: bool;
var local_85: bool;
var local_86: f32;
var local_87: f32;
var local_88: f32;
var local_89: f32;
var local_90: f32;
var local_91: f32;
var local_92: f32;
var local_93: vec3<f32>;
var local_94: vec3<f32>;
var local_95: f32;
var local_96: f32;
var local_97: f32;
var local_98: f32;
var local_99: f32;
var local_100: vec3<f32>;
var local_101: f32;
var local_102: f32;
var local_103: f32;
var local_104: f32;
var local_105: f32;
var local_106: f32;
var local_107: f32;
var local_108: f32;
var local_109: f32;
var local_110: f32;
var local_111: f32;
var local_112: f32;
var local_113: f32;
var local_114: f32;
var local_115: vec3<f32>;
var local_116: vec3<f32>;
var local_117: f32;
var local_118: f32;
var local_119: vec3<f32>;
var local_120: vec3<f32>;
var local_121: vec3<f32>;
let _e518 = given.uVar;
bsBath = (_e518 > 0.5f);
bsRide = false;
bsPast = false;
let _e522 = given.uOwn[0i];
bsA = (0.33f * exp2((0.75f * _e522)));
let _e528 = given.uRes[1u];
bsPx = (0.8f / _e528);
let _e533 = given.uOwn[1i];
let _e535 = clamp(-(_e533), 0f, 1f);
let _e539 = given.uOwn[3i];
let _e542 = given.uOwn[4i];
let _e544 = given.uHits;
let _e549 = given.uLoop;
let _e550 = (6.2831855f * _e549);
let _e551 = bsBath;
if _e551 {
let _e553 = given.uTravel;
phi_5708_ = (0.6f * sin((_e553 * 0.05f)));
} else {
let _e558 = given.uTravel;
let _e559 = (_e558 * 0.35f);
phi_5708_ = (_e559 - (floor((_e559 / 256f)) * 256f));
}
let _e565 = phi_5708_;
bsFlow = _e565;
let _e566 = bsBath;
if _e566 {
let _e568 = given.uDrone;
bsAmt = ((0.05f + (0.12f * _e568)) + (select(0.2f, 0.9f, (_e539 < 0f)) * _e539));
bsW1_ = vec4<f32>(0.75f, 0.4f, 0.8f, 0f);
bsW2_ = vec4<f32>(0.25f, 0.8f, -0.15f, 0f);
let _e576 = given.uTime;
let _e580 = given.uTravel;
bsW3_ = vec4<f32>((-0.11f * _e576), (0.09f * _e576), (-0.5f * _e580), 0f);
let _e584 = given.uPhrase;
let _e587 = given.uEnergy;
bsW4_ = vec4<f32>(0.1f, 0.07f, (0.15f * _e584), (0.04f + (0.18f * _e587)));
} else {
let _e592 = given.uDrone;
bsAmt = ((0.5f + (0.22f * _e592)) + (select(0.45f, 0.85f, (_e539 < 0f)) * _e539));
bsW1_ = vec4<f32>(0.95f, 0.53f, 1.5f, 0.55f);
bsW2_ = vec4<f32>(0.8f, -1.4f, 0f, 0f);
let _e600 = given.uTravel;
bsW3_ = vec4<f32>(1f, 2f, (0.7f * _e600), 0.6f);
let _e604 = given.uPhrase;
let _e607 = given.uEnergy;
bsW4_ = vec4<f32>(0.1f, 0.1f, (0.12f * _e604), (0.06f + (0.22f * _e607)));
}
let _e611 = vec3(_e535);
let _e613 = vec3(clamp(_e533, 0f, 1f));
let _e616 = given.uTone;
bsKey = (mix(mix(vec3<f32>(3.1f, 2.65f, 2.05f), vec3<f32>(0.35f, 0.45f, 0.7f), _e611), vec3<f32>(3.3f, 1.7f, 0.7f), _e613) * (0.85f + (0.35f * _e616)));
let _e623 = given.uPad;
bsSky = (mix(mix(vec3<f32>(0.5f, 0.57f, 0.68f), vec3<f32>(0.1f, 0.13f, 0.22f), _e611), vec3<f32>(0.42f, 0.36f, 0.5f), _e613) * ((0.9f + (0.5f * _e623)) - (0.12f * _e616)));
let _e631 = given.uOwn[6i];
let _e632 = (_e631 > 0f);
if _e632 {
let _e633 = bsSky;
let _e634 = bsSky;
let _e638 = vec3(clamp(_e631, 0f, 1f));
bsSky = mix(_e633, ((_e634 * 0.1f) + vec3<f32>(0.012f, 0.012f, 0.016f)), _e638);
let _e640 = bsKey;
let _e641 = bsKey;
bsKey = mix(_e640, ((_e641 * 0.95f) * vec3<f32>(1f, 0.94f, 0.84f)), _e638);
}
let _e645 = bsSky;
let _e647 = bsKey;
bsAir = ((_e645 * 0.9f) + (_e647 * 0.1f));
let _e650 = (_e631 < 0f);
if _e650 {
let _e651 = bsAir;
bsAir = mix(_e651, mix(mix(vec3<f32>(0.95f, 0.98f, 1f), vec3<f32>(0.07f, 0.11f, 0.22f), _e611), vec3<f32>(1.5f, 0.9f, 0.55f), _e613), vec3(clamp(-(_e631), 0f, 1f)));
}
if _e632 {
let _e658 = bsAir;
let _e659 = bsSky;
bsAir = mix(_e658, _e659, vec3(clamp(_e631, 0f, 1f)));
}
phi_2960_ = _e650;
if _e650 {
phi_2960_ = (_e533 < 0f);
}
let _e665 = phi_2960_;
if _e665 {
let _e671 = bsSky;
bsSky = (_e671 * (1f - ((0.5f * clamp(-(_e631), 0f, 1f)) * _e535)));
}
let _e675 = given.uOwn[5i];
bsWall = mix(vec3<f32>(0.86f, 0.85f, 0.82f), select(vec3<f32>(0.14f, 0.3f, 0.29f), vec3<f32>(0.78f, 0.5f, 0.44f), vec3((_e675 < 0f))), vec3(abs(_e675)));
let _e682 = bsBath;
bsSun = select(vec3<f32>(-0.65607065f, 0.73105013f, -0.18744875f), vec3<f32>(-0.7128029f, 0.63133967f, -0.30548695f), vec3(_e682));
if _e632 {
let _e685 = bsSun;
bsSun = normalize(mix(_e685, vec3<f32>(0.12f, 0.95f, 0.12f), vec3((0.75f * clamp(_e631, 0f, 1f)))));
}
bsPaint = array<vec3<f32>, 5>(vec3<f32>(0.05f, 0.08f, 0.25f), vec3<f32>(0.88f, 0.78f, 0.58f), vec3<f32>(0.3f, 0.46f, 0.3f), vec3<f32>(0.88f, 0.2f, 0.12f), vec3<f32>(0.8f, 0.42f, 0.44f));
phi_5709_ = 0i;
loop {
let _e692 = phi_5709_;
if (_e692 < 5i) {
let _e696 = given.uKind[_e692];
param_87 = _e696;
param_88 = 1.6f;
let _e697 = bsRich_f((&param_87), (&param_88));
let _e699 = bsPaint[_e692];
param_89 = _e699;
let _e700 = bsGrey_f((&param_89));
param_90 = _e697;
let _e701 = bsGrey_f((&param_90));
let _e705 = bsPaint[_e692];
bsPaint[_e692] = mix(_e705, min((_e697 * (_e700 / max(_e701, 0.02f))), vec3<f32>(0.95f, 0.95f, 0.95f)), vec3<f32>(0.25f, 0.25f, 0.25f));
let _e711 = given.uOwn[7i];
let _e715 = clamp((3f * max(abs(_e631), abs(_e711))), 0f, 1f);
if (_e715 > 0f) {
let _e717 = bsPaint[_e692];
bsPaint[_e692] = mix(_e717, ((_e696 * _e696) * 0.95f), vec3(_e715));
}
continue;
} else {
break;
}
continuing {
phi_5709_ = (_e692 + 1i);
}
}
let _e724 = given.uTime;
let _e729 = bsBath;
let _e732 = (vec2<f32>((0.4f * sin((_e724 * 0.03f))), 0f) + select(vec2<f32>(-0.3f, -1.2f), vec2<f32>(1.2f, 4.2f), vec2(_e729)));
bsBump = vec3<f32>(_e732.x, _e732.y, (0.22f * ((4f * _e544) * (1f - _e544))));
let _e737 = bsBath;
if _e737 {
phi_5710_ = vec2<f32>((-0.6f + (1.6f * sin(_e550))), (5f - (1.8f * cos(_e550))));
} else {
phi_5710_ = vec2<f32>((0.35f * sin(_e550)), (-0.1f - (1.1f * cos(_e550))));
}
let _e752 = phi_5710_;
gp = _e752;
param_91 = _e752;
let _e753 = bsTop_f((&param_91));
let _e756 = given.uCue;
bsGold = vec4<f32>(_e752.x, _e752.y, ((_e753 + 0.14f) + ((1.2f * _e756) * (1f - _e756))), 0.3f);
let _e764 = bsBath;
if _e764 {
phi_5711_ = vec3<f32>(1.6f, (4.2f + (1.6f * _e542)), -3.4f);
} else {
phi_5711_ = vec3<f32>((-1.2f + (0.06f * sin((_e724 * 0.05f)))), ((1.9f + (select(1.5f, 0.9f, (_e542 < 0f)) * _e542)) + (0.4f * max(_e539, 0f))), -5.2f);
}
let _e781 = phi_5711_;
ro = _e781;
let _e782 = bsBath;
if _e782 {
phi_5712_ = vec3<f32>(-0.7f, 0.3f, (5.2f - (1.5f * max(_e542, 0f))));
} else {
phi_5712_ = vec3<f32>(-0.4f, (1.1f - (0.6f * _e542)), 3.2f);
}
let _e791 = phi_5712_;
let _e793 = normalize((_e791 - _e781));
let _e795 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e793));
let _e799 = (*p_8)[0u];
let _e803 = (*p_8)[1u];
let _e806 = normalize((((_e793 * 1.25f) + (_e795 * _e799)) + (cross(_e793, _e795) * _e803)));
rd_3 = _e806;
let _e807 = bsWall;
w_5 = _e781;
rl = _e806;
let _e808 = bsBath;
phi_5867_ = 0f;
phi_5853_ = 1f;
phi_5825_ = 100000f;
phi_5809_ = 100000f;
phi_5800_ = 0f;
phi_5773_ = 0f;
phi_5764_ = 0f;
phi_5755_ = 0.6f;
phi_5723_ = 4i;
phi_5718_ = false;
phi_5713_ = select(1i, 0i, !(_e808));
loop {
let _e812 = phi_5867_;
let _e814 = phi_5853_;
let _e816 = phi_5825_;
let _e818 = phi_5809_;
let _e820 = phi_5800_;
let _e822 = phi_5773_;
let _e824 = phi_5764_;
let _e826 = phi_5755_;
let _e828 = phi_5723_;
let _e830 = phi_5718_;
let _e832 = phi_5713_;
local_73 = _e812;
local_75 = _e820;
local_79 = _e824;
local_81 = _e826;
local_84 = _e830;
local_33 = _e814;
local_34 = _e828;
local_95 = _e822;
local_37 = _e828;
local_38 = _e814;
local_39 = _e814;
local_40 = _e814;
local_41 = _e814;
local_42 = _e814;
local_56 = _e818;
local_57 = _e816;
local_58 = _e818;
if (_e832 < 1i) {
let _e835 = (_e781.xz + vec2<f32>(6f, 0f));
let _e836 = _e806.xz;
let _e837 = dot(_e836, _e836);
let _e838 = dot(_e835, _e836);
let _e839 = dot(_e835, _e835);
let _e840 = (_e838 * _e838);
let _e843 = (_e840 - (_e837 * (_e839 - 16.81f)));
let _e844 = -(_e838);
let _e851 = ((_e844 + sqrt(max((_e840 - (_e837 * (_e839 - 62.41f))), 0f))) / _e837);
local_61 = _e851;
phi_5912_ = _e816;
phi_5910_ = _e818;
if ((_e843 > 0f) && (_e838 < 0f)) {
let _e855 = sqrt(_e843);
phi_5912_ = ((_e844 + _e855) / _e837);
phi_5910_ = ((_e844 - _e855) / _e837);
}
let _e861 = phi_5912_;
let _e863 = phi_5910_;
local_63 = _e861;
local_64 = _e863;
phi_5908_ = 0.3f;
phi_5907_ = false;
phi_5906_ = 0i;
loop {
let _e865 = phi_5908_;
let _e867 = phi_5907_;
let _e869 = phi_5906_;
phi_5923_ = _e865;
phi_5918_ = 1i;
if (_e869 < 20i) {
phi_6219_ = _e867;
phi_5913_ = _e865;
if (!(_e867) && (_e865 > _e863)) {
let _e875 = (_e781 + (_e806 * _e861));
pos = _e875;
let _e877 = pos[1u];
param_92 = _e875;
let _e878 = bsAlong_f((&param_92));
param_93 = _e878;
let _e879 = bsNose_f((&param_93));
if (_e877 < _e879) {
phi_5923_ = _e861;
phi_5918_ = 2i;
break;
}
phi_6219_ = true;
phi_5913_ = _e861;
}
let _e882 = phi_6219_;
let _e884 = phi_5913_;
local_72 = _e882;
if (_e884 > (_e851 + 0.4f)) {
phi_5923_ = _e884;
phi_5918_ = 4i;
break;
}
let _e888 = (_e781 + (_e806 * _e884));
pos = _e888;
param_94 = _e888;
let _e889 = bsPlace_f((&param_94), (&param_95));
let _e890 = param_95;
uv_1 = _e889;
let _e892 = pos[1u];
param_96 = _e889;
let _e893 = bsTop_f((&param_96));
let _e895 = bsA;
let _e897 = uv_1[0u];
let _e902 = ((_e892 - _e893) - (_e895 * (0.5f + (0.6f * smoothstep(1.2f, 1.7f, _e897)))));
if (_e902 < 0.01f) {
phi_5923_ = _e884;
phi_5918_ = 1i;
break;
}
let _e905 = pos[0u];
let _e908 = rd_3[2u];
let _e911 = pos[2u];
let _e913 = rd_3[0u];
let _e920 = rd_3[1u];
local_71 = (_e884 + max(((_e902 * 0.75f) / clamp((((2.52f * (((_e905 + 6f) * _e908) - (_e911 * _e913))) / (_e890 * _e890)) - _e920), 0.55f, 1f)), 0.008f));
continue;
} else {
break;
}
continuing {
let _e2018 = local_71;
phi_5908_ = _e2018;
let _e2021 = local_72;
phi_5907_ = _e2021;
phi_5906_ = (_e869 + 1i);
}
}
let _e929 = phi_5923_;
let _e931 = phi_5918_;
phi_5922_ = _e929;
if (_e931 == 4i) {
phi_5922_ = _e851;
}
let _e934 = phi_5922_;
let _e936 = gp[1u];
let _e937 = (_e936 * 0.16666667f);
let _e939 = gp[0u];
let _e942 = gp[0u];
let _e944 = ((6f * (12f + _e939)) / (12f - _e942));
let _e949 = bsGold[2u];
let _e955 = bsGold[3u];
param_97 = (vec3<f32>(((_e944 * cos(_e937)) - 6f), _e949, (_e944 * sin(_e937))) - _e781);
param_98 = _e806;
param_99 = ((_e955 * _e944) * 0.16666667f);
let _e958 = bsMeet_f((&param_97), (&param_98), (&param_99));
phi_5925_ = _e931;
phi_5924_ = _e934;
if (_e958 < (_e934 + 0.35f)) {
bsRide = true;
phi_5925_ = 1i;
phi_5924_ = _e958;
}
let _e962 = phi_5925_;
let _e964 = phi_5924_;
let _e966 = (_e781 + (_e806 * _e964));
pos = _e966;
param_100 = _e966;
let _e967 = bsPlace_f((&param_100), (&param_101));
let _e968 = param_101;
uv_1 = _e967;
let _e971 = uv_1[0u];
let _e973 = pos[1u];
let _e975 = uv_1[1u];
w_5 = vec3<f32>(_e971, _e973, _e975);
let _e978 = pos[0u];
let _e981 = pos[2u];
let _e984 = (vec2<f32>((_e978 + 6f), _e981) / vec2(_e968));
er = _e984;
let _e987 = rd_3[1u];
let _e989 = er[1u];
let _e992 = er[0u];
rl = vec3<f32>(dot(_e836, _e984), _e987, dot(_e836, vec2<f32>(-(_e989), _e992)));
let _e998 = w_5[2u];
param_102 = _e998;
let _e999 = bsNose_f((&param_102));
let _e1000 = pos[1u];
let _e1001 = (_e999 - _e1000);
local_62 = (_e968 * 0.16666667f);
local_65 = _e964;
local_69 = _e962;
local_70 = (_e962 == 1i);
phi_6044_ = _e822;
phi_6026_ = _e824;
phi_6008_ = _e826;
if (_e962 == 2i) {
let _e1008 = er[0u];
phi_6044_ = 0.1f;
phi_6026_ = (0.13f * exp((_e1001 * -0.35f)));
phi_6008_ = ((0.5f + (0.3f * exp((_e1001 * -0.7f)))) * (0.75f + (0.25f * _e1008)));
}
let _e1016 = phi_6044_;
let _e1018 = phi_6026_;
let _e1020 = phi_6008_;
let _e1021 = w_5;
lit = _e1021;
local_66 = _e1016;
local_67 = _e1018;
local_68 = _e1020;
continue;
} else {
break;
}
continuing {
let _e1985 = local_61;
phi_5867_ = _e1985;
let _e1988 = local_62;
phi_5853_ = _e1988;
let _e1991 = local_63;
phi_5825_ = _e1991;
let _e1994 = local_64;
phi_5809_ = _e1994;
let _e1997 = local_65;
phi_5800_ = _e1997;
let _e2000 = local_66;
phi_5773_ = _e2000;
let _e2003 = local_67;
phi_5764_ = _e2003;
let _e2006 = local_68;
phi_5755_ = _e2006;
let _e2009 = local_69;
phi_5723_ = _e2009;
let _e2012 = local_70;
phi_5718_ = _e2012;
phi_5713_ = (_e832 + 1i);
}
}
let _e1023 = bsBath;
let _e2035 = local_73;
phi_5866_ = _e2035;
let _e2040 = local_75;
phi_5799_ = _e2040;
phi_5790_ = 0f;
phi_5781_ = vec3<f32>(0f, 0f, 0f);
let _e2051 = local_79;
phi_5763_ = _e2051;
let _e2056 = local_81;
phi_5754_ = _e2056;
phi_5745_ = _e807;
let _e2064 = local_84;
phi_5717_ = _e2064;
phi_5714_ = select(1i, 0i, _e1023);
loop {
let _e1026 = phi_5866_;
let _e1028 = phi_5799_;
let _e1030 = phi_5790_;
let _e1032 = phi_5781_;
let _e1034 = phi_5763_;
let _e1036 = phi_5754_;
let _e1038 = phi_5745_;
let _e1040 = phi_5717_;
let _e1042 = phi_5714_;
local_31 = _e1040;
local_87 = _e1034;
local_89 = _e1036;
local_32 = _e1028;
local_91 = _e1030;
local_93 = _e1032;
local_35 = _e1026;
local_36 = _e1026;
local_105 = _e1028;
local_115 = _e1038;
if (_e1042 < 1i) {
let _e1045 = rd_3[0u];
if (_e1045 < 0f) {
let _e1048 = ro[0u];
let _e1050 = rd_3[0u];
phi_5876_ = ((-6.5f - _e1048) / min(_e1050, -0.0001f));
} else {
phi_5876_ = 100000f;
}
let _e1054 = phi_5876_;
let _e1055 = rd_3[0u];
if (_e1055 < 0f) {
phi_5877_ = 100000f;
} else {
let _e1058 = ro[0u];
let _e1060 = rd_3[0u];
phi_5877_ = ((6.5f - _e1058) / max(_e1060, 0.0001f));
}
let _e1064 = phi_5877_;
let _e1066 = ro[2u];
let _e1069 = rd_3[2u];
let _e1071 = ((16.5f - _e1066) / max(_e1069, 0.001f));
let _e1073 = rd_3[1u];
if (_e1073 < 0f) {
let _e1076 = ro[1u];
let _e1078 = rd_3[1u];
phi_5878_ = ((0.35f - _e1076) / min(_e1078, -0.0001f));
} else {
phi_5878_ = 100000f;
}
let _e1082 = phi_5878_;
let _e1084 = min(min(_e1054, _e1064), _e1071);
let _e1085 = min(_e1082, _e1084);
pos = (_e781 + (_e806 * _e1085));
let _e1088 = bsPx;
let _e1089 = (_e1088 * _e1085);
local_74 = _e1084;
if (_e1082 < _e1084) {
let _e1092 = pos[0u];
let _e1096 = pos[2u];
let _e1097 = pos[2u];
let _e1100 = min((4f - abs(_e1092)), min(_e1096, (13f - _e1097)));
let _e1101 = rd_3[1u];
let _e1104 = (_e1089 / max(-(_e1101), 0.1f));
let _e1105 = pos;
tile = (abs((fract((_e1105.xz * vec2<f32>(2f, 2f))) - vec2<f32>(0.5f, 0.5f))) * 0.5f);
let _e1114 = tile[0u];
let _e1116 = tile[1u];
param_103 = (0.012f + _e1104);
param_104 = 0f;
param_105 = (0.25f - max(_e1114, _e1116));
let _e1119 = bsStep_f((&param_103), (&param_104), (&param_105));
param_106 = _e1104;
param_107 = (abs((_e1100 + 0.18f)) - 0.1f);
let _e1129 = bsIn_f((&param_106), (&param_107));
phi_6119_ = _e1085;
phi_6034_ = 0.55f;
phi_6016_ = 0.85f;
phi_5994_ = mix((_e1038 * (1f - ((0.25f * _e1119) / (1f + (30f * _e1104))))), vec3<f32>(0.1f, 0.25f, 0.42f), vec3(_e1129));
phi_5937_ = _e1040;
if (_e1100 > 0f) {
let _e1133 = bsAmt;
let _e1134 = bsA;
let _e1138 = ro[1u];
let _e1140 = rd_3[1u];
phi_5895_ = (((_e1133 + (0.3f * _e1134)) - _e1138) / _e1140);
phi_5892_ = 0i;
loop {
let _e1143 = phi_5895_;
let _e1145 = phi_5892_;
local_29 = _e1143;
local_30 = _e1143;
if (_e1145 < 3i) {
let _e1148 = (_e781 + (_e806 * _e1143));
q_4 = _e1148;
param_108 = _e1148.xz;
let _e1150 = bsTop_f((&param_108));
let _e1151 = bsA;
let _e1155 = q_4[1u];
let _e1157 = rd_3[1u];
local_86 = (_e1143 + ((((_e1150 + (0.3f * _e1151)) - _e1155) / _e1157) * 0.8f));
continue;
} else {
break;
}
continuing {
let _e2073 = local_86;
phi_5895_ = _e2073;
phi_5892_ = (_e1145 + 1i);
}
}
let _e1162 = rd_3[0u];
let _e1166 = ro[0u];
let _e1168 = rd_3[0u];
if (abs(_e1168) < 0.0001f) {
phi_5893_ = 0.0001f;
} else {
let _e1171 = rd_3[0u];
phi_5893_ = _e1171;
}
let _e1173 = phi_5893_;
let _e1175 = ro[2u];
let _e1177 = rd_3[2u];
let _e1180 = min((((4f * sign(_e1162)) - _e1166) / _e1173), ((13f - _e1175) / max(_e1177, 0.001f)));
let _e1181 = bsGold;
param_109 = (_e1181.xzy - _e781);
param_110 = _e806;
let _e1185 = bsGold[3u];
param_111 = _e1185;
let _e1186 = bsMeet_f((&param_109), (&param_110), (&param_111));
let _e1188 = local_29;
bsRide = (_e1186 < (_e1188 + 0.35f));
let _e1191 = bsRide;
let _e1193 = local_30;
let _e1194 = select(_e1193, _e1186, _e1191);
let _e1196 = min(_e1194, _e1180);
pos = (_e781 + (_e806 * _e1196));
phi_6119_ = _e1196;
phi_6034_ = 0f;
phi_6016_ = 0.6f;
phi_5994_ = vec3<f32>(0.6f, 0.75f, 0.8f);
phi_5937_ = (_e1194 < _e1180);
}
let _e1200 = phi_6119_;
let _e1202 = phi_6034_;
let _e1204 = phi_6016_;
let _e1206 = phi_5994_;
let _e1208 = phi_5937_;
phi_6118_ = _e1200;
phi_6102_ = _e1030;
phi_6080_ = _e1032;
phi_6033_ = _e1202;
phi_6015_ = _e1204;
phi_5993_ = _e1206;
phi_5936_ = _e1208;
} else {
let _e1209 = (_e1054 < _e1071);
let _e1213 = pos[1u];
param_112 = _e1089;
param_113 = (_e1213 - 1.15f);
let _e1215 = bsIn_f((&param_112), (&param_113));
let _e1220 = pos[2u];
let _e1226 = (abs((fract(((_e1220 + 0.6f) * 0.3846154f)) - 0.5f)) * 2.6f);
let _e1228 = pos[1u];
let _e1233 = pos[1u];
phi_5887_ = _e1030;
phi_5882_ = _e1032;
if _e1209 {
param_114 = _e1089;
param_115 = max(max((_e1226 - 0.85f), (abs((_e1228 - 4.35f)) - 3.15f)), max((0.05f - abs((_e1233 - 3.4f))), (0.04f - _e1226)));
let _e1240 = bsIn_f((&param_114), (&param_115));
let _e1241 = bsSky;
let _e1243 = bsKey;
let _e1245 = bsSky;
let _e1247 = pos[1u];
phi_5887_ = _e1240;
phi_5882_ = mix((_e1241 * 1.6f), ((_e1243 * 0.6f) + _e1245), vec3(clamp(((_e1247 - 1.2f) * 0.16666667f), 0f, 1f)));
}
let _e1254 = phi_5887_;
let _e1256 = phi_5882_;
phi_5891_ = _e1256;
if _e632 {
let _e1257 = bsSky;
phi_5891_ = mix(_e1256, (_e1257 * 0.4f), vec3(clamp(_e631, 0f, 1f)));
}
let _e1263 = phi_5891_;
phi_6106_ = _e1254;
phi_6084_ = _e1263;
if _e650 {
param_116 = _e806;
let _e1267 = bsOpen_f((&param_116));
let _e1269 = clamp(-(_e631), 0f, 1f);
phi_6106_ = mix(_e1254, 1f, _e1269);
phi_6084_ = mix(select(vec3<f32>(0f, 0f, 0f), _e1263, vec3((_e1254 > 0f))), _e1267, vec3(_e1269));
}
let _e1274 = phi_6106_;
let _e1276 = phi_6084_;
phi_6118_ = _e1085;
phi_6102_ = _e1274;
phi_6080_ = _e1276;
phi_6033_ = select(0.42f, 0f, _e1209);
phi_6015_ = select(0.75f, 0.5f, _e1209);
phi_5993_ = (_e1038 * (1f - (0.12f * _e1215)));
phi_5936_ = _e1040;
}
let _e1278 = phi_6118_;
let _e1280 = phi_6102_;
let _e1282 = phi_6080_;
let _e1284 = phi_6033_;
let _e1286 = phi_6015_;
let _e1288 = phi_5993_;
let _e1290 = phi_5936_;
let _e1291 = pos;
lit = _e1291;
w_5 = _e1291;
local_76 = _e1278;
local_77 = _e1280;
local_78 = _e1282;
local_80 = _e1284;
local_82 = _e1286;
local_83 = _e1288;
local_85 = _e1290;
continue;
} else {
break;
}
continuing {
let _e2037 = local_74;
phi_5866_ = _e2037;
let _e2042 = local_76;
phi_5799_ = _e2042;
let _e2045 = local_77;
phi_5790_ = _e2045;
let _e2048 = local_78;
phi_5781_ = _e2048;
let _e2053 = local_80;
phi_5763_ = _e2053;
let _e2058 = local_82;
phi_5754_ = _e2058;
let _e2061 = local_83;
phi_5745_ = _e2061;
let _e2066 = local_85;
phi_5717_ = _e2066;
phi_5714_ = (_e1042 + 1i);
}
}
let _e1293 = bsBath;
if _e1293 {
let _e1295 = w_5[0u];
let _e1299 = w_5[2u];
phi_5715_ = vec2<f32>((0.5f + (_e1295 * 0.11904763f)), clamp((1f - (_e1299 * 0.07692308f)), 0f, 1f));
} else {
let _e1305 = w_5[0u];
let _e1310 = w_5[2u];
phi_5715_ = vec2<f32>((0.5f + (_e1305 * 0.23684211f)), clamp((1f - ((_e1310 + 3f) * 0.083333336f)), 0f, 1f));
}
let _e1317 = phi_5715_;
param_117 = _e1317;
let _e1318 = piece_f((&param_117));
h_4 = vec4<f32>(0f, 0f, 0f, 0f);
let _e1320 = local_31;
let _e2099 = local_87;
phi_5761_ = _e2099;
let _e2104 = local_89;
phi_5752_ = _e2104;
phi_5719_ = select(1i, 0i, _e1320);
loop {
let _e1323 = phi_5761_;
let _e1325 = phi_5752_;
let _e1327 = phi_5719_;
local_96 = _e1323;
local_98 = _e1325;
if (_e1327 < 1i) {
let _e1329 = bsPx;
let _e1331 = local_32;
let _e1333 = rl;
param_118 = _e1333;
let _e1334 = w_5;
param_119 = _e1334;
let _e1336 = local_33;
param_120 = _e1336;
param_121 = (_e1329 * _e1331);
param_122 = _e1318;
let _e1337 = bsHeap_f((&param_118), (&param_119), (&param_120), (&param_121), (&param_122));
h_4 = _e1337;
let _e1338 = bsBath;
phi_6038_ = _e1323;
phi_6020_ = _e1325;
if _e1338 {
phi_6038_ = 0f;
phi_6020_ = 0.05f;
}
let _e1340 = phi_6038_;
let _e1342 = phi_6020_;
local_88 = _e1340;
local_90 = _e1342;
continue;
} else {
break;
}
continuing {
let _e2101 = local_88;
phi_5761_ = _e2101;
let _e2106 = local_90;
phi_5752_ = _e2106;
phi_5719_ = (_e1327 + 1i);
}
}
let _e1344 = bsBath;
let _e1345 = !(_e1344);
phi_4021_ = _e1345;
if _e1345 {
let _e1347 = local_34;
let _e1349 = bsPast;
phi_4021_ = ((_e1347 == 4i) || _e1349);
}
let _e1352 = phi_4021_;
let _e2116 = local_91;
phi_5786_ = _e2116;
let _e2121 = local_93;
phi_5777_ = _e2121;
let _e2126 = local_95;
phi_5768_ = _e2126;
let _e2129 = local_96;
phi_5759_ = _e2129;
let _e2134 = local_98;
phi_5750_ = _e2134;
phi_5732_ = vec3<f32>(0f, 0f, 0f);
phi_5724_ = select(1i, 0i, _e1352);
loop {
let _e1355 = phi_5786_;
let _e1357 = phi_5777_;
let _e1359 = phi_5768_;
let _e1361 = phi_5759_;
let _e1363 = phi_5750_;
let _e1365 = phi_5732_;
let _e1367 = phi_5724_;
local_101 = _e1361;
local_103 = _e1363;
local_107 = _e1355;
local_109 = _e1359;
local_49 = _e1365;
local_53 = _e1357;
if (_e1367 < 1i) {
let _e1370 = local_35;
let _e1372 = (_e781 + (_e806 * _e1370));
q_5 = _e1372;
param_123 = _e1372;
let _e1373 = bsAlong_f((&param_123));
let _e1375 = q_5[1u];
param_124 = _e1373;
let _e1376 = bsNose_f((&param_124));
let _e1377 = (_e1375 - _e1376);
let _e1378 = bsPx;
let _e1380 = local_36;
let _e1381 = (_e1378 * _e1380);
let _e1382 = max(_e1377, 0f);
param_125 = _e1381;
param_126 = (abs((_e1377 - 1.15f)) - 0.03f);
let _e1391 = bsIn_f((&param_125), (&param_126));
let _e1394 = ((1f - (0.35f * exp((_e1382 * -2.2f)))) * (1f - (0.22f * _e1391)));
let _e1399 = q_5[1u];
param_127 = 3.6f;
param_128 = 3f;
param_129 = _e1377;
let _e1406 = bsStep_f((&param_127), (&param_128), (&param_129));
let _e1408 = q_5[1u];
lit = vec3<f32>(1.9f, _e1408, _e1373);
d_3 = vec2<f32>(((_e1373 - 8.9f) * 1.3f), _e1377);
let _e1414 = d_3[0u];
let _e1418 = d_3[1u];
local_97 = (((0.42f * _e1394) * smoothstep(-1f, 0.5f, _e1377)) * _e1406);
local_99 = (((0.66f + (0.1f * sin((_e1373 * 0.6f)))) + (0.02f * _e1399)) * _e1394);
if (_e1418 < 2f) {
let _e1420 = d_3[1u];
phi_5868_ = -(_e1420);
} else {
let _e1422 = d_3[0u];
let _e1423 = d_3[1u];
phi_5868_ = (length(vec2<f32>(_e1422, (_e1423 - 2f))) - 1f);
}
let _e1429 = phi_5868_;
let _e1430 = max((abs(_e1414) - 1f), _e1429);
let _e1431 = bsKey;
let _e1434 = given.uMic;
let _e1437 = max(_e1430, 0f);
let _e1441 = (((_e1431 * 0.2f) + (vec3<f32>(0.5f, 0.3f, 0.12f) * _e1434)) * exp((_e1437 * -0.9f)));
param_130 = (_e1381 * 1.2f);
param_131 = _e1430;
let _e1443 = bsIn_f((&param_130), (&param_131));
let _e1444 = bsKey;
let _e1446 = bsSky;
let _e1448 = ((_e1444 * 0.8f) + (_e1446 * 1.2f));
phi_5871_ = _e1441;
phi_5870_ = _e1443;
if _e632 {
let _e1449 = clamp(_e631, 0f, 1f);
phi_5871_ = (_e1441 * (1f - _e1449));
phi_5870_ = (_e1443 * (1f - (0.9f * _e1449)));
}
let _e1456 = phi_5871_;
let _e1458 = phi_5870_;
phi_6108_ = _e1458;
phi_6086_ = _e1448;
phi_5977_ = _e1456;
if _e650 {
param_132 = _e806;
let _e1459 = bsOpen_f((&param_132));
let _e1461 = clamp(-(_e631), 0f, 1f);
phi_6108_ = mix(_e1458, 1f, _e1461);
phi_6086_ = mix(_e1448, _e1459, vec3(_e1461));
phi_5977_ = (_e1456 * (1f - _e1461));
}
let _e1468 = phi_6108_;
let _e1470 = phi_6086_;
let _e1472 = phi_5977_;
local_92 = _e1468;
local_94 = _e1470;
local_100 = _e1472;
continue;
} else {
break;
}
continuing {
let _e2118 = local_92;
phi_5786_ = _e2118;
let _e2123 = local_94;
phi_5777_ = _e2123;
phi_5768_ = 0.03f;
let _e2131 = local_97;
phi_5759_ = _e2131;
let _e2136 = local_99;
phi_5750_ = _e2136;
let _e2139 = local_100;
phi_5732_ = _e2139;
phi_5724_ = (_e1367 + 1i);
}
}
let _e1474 = bsBath;
let _e1477 = local_37;
let _e1480 = bsPast;
let _e1482 = ((!(_e1474) && (_e1477 == 1i)) && !(_e1480));
phi_4218_ = _e1482;
if _e1482 {
let _e1484 = h_4[3u];
phi_4218_ = (_e1484 < 0.98f);
}
let _e1487 = phi_4218_;
let _e2153 = local_101;
phi_5757_ = _e2153;
let _e2158 = local_103;
phi_5748_ = _e2158;
phi_5727_ = select(1i, 0i, _e1487);
loop {
let _e1490 = phi_5757_;
let _e1492 = phi_5748_;
let _e1494 = phi_5727_;
local_111 = _e1490;
local_113 = _e1492;
if (_e1494 < 1i) {
let _e1497 = w_5[2u];
param_133 = _e1497;
let _e1498 = bsNose_f((&param_133));
let _e1500 = w_5[1u];
let _e1503 = rl[1u];
let _e1505 = rl[2u];
let _e1508 = local_38;
let _e1512 = ((_e1498 - _e1500) / min((_e1503 - ((0.42f * _e1505) / _e1508)), -0.05f));
let _e1513 = w_5[2u];
let _e1514 = rl[2u];
let _e1517 = local_39;
let _e1519 = (_e1513 + ((_e1514 * _e1512) / _e1517));
let _e1520 = w_5[1u];
let _e1521 = rl[1u];
let _e1525 = floor((_e1519 * 2.5f));
let _e1526 = rl[1u];
if (_e1526 < -0.001f) {
let _e1530 = rl[1u];
phi_5854_ = (((_e1525 * 0.168f) - (_e1520 + (_e1521 * _e1512))) / _e1530);
} else {
phi_5854_ = 10000f;
}
let _e1533 = phi_5854_;
let _e1534 = rl[2u];
if (_e1534 > 0.001f) {
let _e1540 = local_40;
let _e1542 = rl[2u];
phi_5856_ = (((((_e1525 + 1f) * 0.4f) - _e1519) * _e1540) / _e1542);
} else {
phi_5856_ = 10000f;
}
let _e1545 = phi_5856_;
let _e1546 = (_e1533 < _e1545);
let _e1547 = rl;
q_6 = (_e1547 * (_e1512 + min(min(_e1533, _e1545), 2f)));
let _e1552 = w_5;
let _e1554 = q_6[0u];
let _e1556 = local_41;
let _e1559 = q_6[1u];
let _e1561 = q_6[2u];
let _e1563 = local_42;
let _e1566 = (_e1552 + vec3<f32>((_e1554 / _e1556), _e1559, (_e1561 / _e1563)));
lit = _e1566;
param_134 = _e1566.xz;
let _e1568 = bsDeep_f((&param_134));
if _e1546 {
let _e1570 = lit[2u];
param_135 = 1f;
param_136 = 0.5f;
param_137 = fract((_e1570 * 2.5f));
let _e1573 = bsStep_f((&param_135), (&param_136), (&param_137));
phi_5858_ = (0.65f + (0.35f * _e1573));
} else {
let _e1577 = lit[1u];
phi_5858_ = (0.5f + (0.2f * fract((_e1577 * 5.952381f))));
}
let _e1583 = phi_5858_;
param_138 = 0.3f;
param_139 = -0.35f;
param_140 = _e1568;
let _e1584 = bsStep_f((&param_138), (&param_139), (&param_140));
param_141 = 0.35f;
param_142 = 0f;
param_143 = _e1568;
let _e1589 = bsStep_f((&param_141), (&param_142), (&param_143));
local_102 = (select(0.12f, 0.7f, _e1546) * _e1589);
local_104 = (_e1583 * (0.06f + (0.94f * _e1584)));
continue;
} else {
break;
}
continuing {
let _e2155 = local_102;
phi_5757_ = _e2155;
let _e2160 = local_104;
phi_5748_ = _e2160;
phi_5727_ = (_e1494 + 1i);
}
}
let _e1592 = bsBath;
let _e2172 = local_105;
phi_5792_ = _e2172;
let _e2177 = local_107;
phi_5783_ = _e2177;
let _e2182 = local_109;
phi_5765_ = _e2182;
let _e2187 = local_111;
phi_5756_ = _e2187;
let _e2192 = local_113;
phi_5747_ = _e2192;
let _e2197 = local_115;
phi_5738_ = _e2197;
phi_5728_ = select(1i, 0i, _e1592);
loop {
let _e1595 = phi_5792_;
let _e1597 = phi_5783_;
let _e1599 = phi_5765_;
let _e1601 = phi_5756_;
let _e1603 = phi_5747_;
let _e1605 = phi_5738_;
let _e1607 = phi_5728_;
local_45 = _e1603;
local_46 = _e1601;
local_47 = _e1599;
local_48 = _e1605;
local_50 = _e1597;
local_51 = _e1597;
local_52 = _e1597;
local_54 = _e1595;
local_55 = _e1597;
local_59 = _e1595;
if (_e1607 < 1i) {
let _e1610 = given.uTravel;
let _e1619 = vec3<f32>((-1.7f + (0.5f * sin((_e1610 * 0.03f)))), 0f, (7.4f + (0.6f * cos((_e1610 * 0.023f)))));
c_9 = _e1619;
n_1 = vec3<f32>(0f, 1f, 0f);
param_144 = _e1619.xz;
let _e1621 = bsTop_f((&param_144));
c_9[1u] = (_e1621 + 0.22f);
let _e1624 = c_9;
let _e1626 = dot((_e1624 - _e781), _e806);
let _e1632 = (length(((_e781 + (_e806 * _e1626)) - _e1624)) < 1.2f);
phi_5830_ = 1f;
phi_5829_ = (_e1626 - 1.3f);
phi_5828_ = select(14i, 0i, _e1632);
loop {
let _e1635 = phi_5830_;
let _e1637 = phi_5829_;
let _e1639 = phi_5828_;
local_43 = _e1637;
local_44 = _e1635;
if (_e1639 < 14i) {
let _e1643 = c_9;
q_7 = ((_e781 + (_e806 * _e1637)) - _e1643);
let _e1646 = q_7[0u];
let _e1649 = q_7[1u];
q_7[1u] = (_e1649 - (0.2f * _e1646));
let _e1651 = q_7;
let _e1652 = _e1651.xz;
m = ((_e1652 / vec2(max(length(_e1652), 0.001f))) * 0.75f);
let _e1659 = m[0u];
let _e1661 = m[1u];
let _e1663 = (_e1651 - vec3<f32>(_e1659, 0f, _e1661));
n_1 = _e1663;
let _e1665 = (length(_e1663) - 0.2f);
local_117 = _e1665;
local_118 = (_e1637 + (_e1665 * 0.95f));
continue;
} else {
break;
}
continuing {
let _e2203 = local_117;
phi_5830_ = _e2203;
let _e2206 = local_118;
phi_5829_ = _e2206;
phi_5828_ = (_e1639 + 1i);
}
}
let _e1669 = bsPx;
let _e1671 = local_43;
let _e1672 = (_e1669 * _e1671);
let _e1674 = q_7[2u];
let _e1676 = q_7[0u];
let _e1678 = atan2(_e1674, (_e1676 + 0.0001f));
let _e1686 = n_1;
n_1 = (_e1686 / vec3(max(length(_e1686), 0.001f)));
if _e1632 {
let _e1693 = local_44;
param_145 = _e1672;
param_146 = (_e1693 - (2f * _e1672));
let _e1695 = bsIn_f((&param_145), (&param_146));
param_147 = -0.2f;
param_148 = -0.1f;
let _e1697 = q_7[1u];
param_149 = _e1697;
let _e1698 = bsStep_f((&param_147), (&param_148), (&param_149));
phi_5831_ = (_e1695 * _e1698);
} else {
phi_5831_ = 0f;
}
let _e1701 = phi_5831_;
let _e1703 = ro[1u];
let _e1706 = rd_3[1u];
let _e1708 = ((1f - _e1703) / min(_e1706, -0.001f));
let _e1710 = (_e781 + (_e806 * _e1708));
a_1 = _e1710;
let _e1711 = bsPx;
let _e1713 = ((_e1711 * _e1708) * 2f);
let _e1715 = a_1[0u];
let _e1720 = a_1[2u];
param_150 = _e1713;
param_151 = max((abs((_e1715 - 0.78f)) - 0.34f), (_e1720 - 2.3f));
let _e1723 = bsIn_f((&param_150), (&param_151));
let _e1724 = rd_3[1u];
let _e1726 = (_e1723 * step(_e1724, 0f));
phi_6070_ = _e1599;
phi_6007_ = _e1605;
phi_5840_ = _e1601;
phi_5839_ = _e1603;
if (_e1701 > 0f) {
let _e1733 = n_1[1u];
let _e1737 = n_1;
let _e1738 = bsSun;
let _e1742 = q_7;
let _e1743 = c_9;
lit = (_e1742 + _e1743);
phi_6070_ = 0.05f;
phi_6007_ = mix(_e1605, mix(vec3<f32>(0.9f, 0.88f, 0.84f), vec3<f32>(0.8f, 0.06f, 0.04f), vec3(smoothstep(-0.03f, 0.03f, (abs((fract((_e1678 * 0.63661975f)) - 0.5f)) - 0.12f)))), vec3(_e1701));
phi_5840_ = mix(_e1601, smoothstep(-0.1f, 1f, dot(_e1737, _e1738)), _e1701);
phi_5839_ = mix(_e1603, (0.65f + (0.35f * _e1733)), _e1701);
}
let _e1746 = phi_6070_;
let _e1748 = phi_6007_;
let _e1750 = phi_5840_;
let _e1752 = phi_5839_;
phi_6069_ = _e1746;
phi_6043_ = _e1750;
phi_6025_ = _e1752;
phi_6006_ = _e1748;
if (_e1726 > 0f) {
let _e1754 = bsWall;
let _e1755 = a_1[2u];
param_152 = _e1713;
param_153 = (1.75f - _e1755);
let _e1757 = bsIn_f((&param_152), (&param_153));
lit = _e1710;
phi_6069_ = 0.02f;
phi_6043_ = mix(_e1750, 0.5f, _e1726);
phi_6025_ = mix(_e1752, 1f, _e1726);
phi_6006_ = mix(_e1754, vec3<f32>(0.16f, 0.32f, 0.45f), vec3(_e1757));
}
let _e1763 = phi_6069_;
let _e1765 = phi_6043_;
let _e1767 = phi_6025_;
let _e1769 = phi_6006_;
let _e1773 = h_4;
h_4 = (_e1773 * ((1f - _e1701) * (1f - _e1726)));
local_110 = _e1763;
local_112 = _e1765;
local_114 = _e1767;
local_116 = _e1769;
phi_6130_ = _e1595;
phi_6112_ = _e1597;
if (_e1726 > 0.5f) {
phi_6130_ = _e1708;
phi_6112_ = 0f;
}
let _e1777 = phi_6130_;
let _e1779 = phi_6112_;
local_106 = _e1777;
local_108 = _e1779;
continue;
} else {
break;
}
continuing {
let _e2174 = local_106;
phi_5792_ = _e2174;
let _e2179 = local_108;
phi_5783_ = _e2179;
let _e2184 = local_110;
phi_5765_ = _e2184;
let _e2189 = local_112;
phi_5756_ = _e2189;
let _e2194 = local_114;
phi_5747_ = _e2194;
let _e2199 = local_116;
phi_5738_ = _e2199;
phi_5728_ = (_e1607 + 1i);
}
}
let _e1781 = bsSky;
let _e1783 = local_45;
let _e1785 = bsKey;
let _e1787 = local_46;
let _e1789 = lit;
param_154 = _e1789;
let _e1791 = local_47;
param_155 = _e1791;
let _e1792 = bsLight_f((&param_154), (&param_155));
let _e1796 = local_48;
let _e1799 = local_49;
let _e1802 = local_50;
let _e1804 = local_51;
let _e1806 = local_52;
let _e1809 = local_53;
let _e1811 = h_4;
let _e1814 = h_4[3u];
let _e1818 = bsAir;
let _e1820 = local_54;
let _e1825 = given.uSpace;
let _e1834 = local_55;
let _e1836 = h_4[3u];
let _e1844 = local_56;
phi_5813_ = mix((_e1811.xyz + (mix((_e1799 + (_e1796 * ((_e1781 * _e1783) + ((_e1785 * _e1787) * _e1792)))), _e1809, vec3<f32>(_e1802, _e1804, _e1806)) * (1f - _e1814))), _e1818, vec3(((1f - exp((-(max((_e1820 - 6f), 0f)) * (0.015f + (0.02f * _e1825))))) * (1f - ((clamp(-(_e631), 0f, 1f) * _e1834) * (1f - _e1836))))));
phi_5810_ = select(0i, 2i, (_e1844 > 10000f));
loop {
let _e1848 = phi_5813_;
let _e1850 = phi_5810_;
local_120 = _e1848;
if (_e1850 < 2i) {
let _e1854 = local_57;
let _e1856 = local_58;
let _e1857 = select(_e1856, _e1854, (_e1850 == 0i));
let _e1859 = (_e781 + (_e806 * _e1857));
pr = _e1859;
param_156 = _e1859;
let _e1860 = bsAlong_f((&param_156));
let _e1862 = pr[1u];
param_157 = _e1860;
let _e1863 = bsNose_f((&param_157));
let _e1864 = (_e1862 - _e1863);
let _e1865 = bsPx;
let _e1866 = (_e1865 * _e1857);
let _e1869 = (fract((_e1860 * 2.5f)) - 0.5f);
param_158 = _e1866;
param_159 = (abs((_e1864 - 0.93f)) - 0.05f);
let _e1874 = bsIn_f((&param_158), (&param_159));
let _e1875 = bsWall;
let _e1876 = bsSky;
let _e1878 = bsSky;
let _e1879 = bsKey;
let _e1888 = bsSky;
let _e1890 = bsKey;
param_160 = _e1866;
param_161 = (abs((_e1869 * 0.4f)) - 0.028f);
let _e1898 = bsIn_f((&param_160), (&param_161));
let _e1905 = local_59;
local_119 = mix(_e1848, mix((_e1875 * ((_e1876 * 0.6f) + (((_e1878 + _e1879) * 0.3f) * clamp((_e1869 * -14.285713f), 0f, 1f)))), (vec3<f32>(0.34f, 0.15f, 0.08f) * ((_e1888 * 0.8f) + (_e1890 * 0.25f))), vec3(_e1874)), vec3(((max(_e1874, ((_e1898 * step(0f, _e1864)) * step(_e1864, 0.92f))) * step(_e1857, (_e1905 + 0.01f))) * step(0.1f, _e1857))));
continue;
} else {
break;
}
continuing {
let _e2235 = local_119;
phi_5813_ = _e2235;
phi_5810_ = (_e1850 + 1i);
}
}
let _e1914 = bsBath;
let _e2242 = local_120;
phi_5812_ = _e2242;
phi_5811_ = select(0i, 2i, _e1914);
loop {
let _e1917 = phi_5812_;
let _e1919 = phi_5811_;
local_60 = _e1917;
if (_e1919 < 2i) {
b_3 = vec4<f32>(-0.5f, -0.57f, 0.2f, 3f);
if (_e1919 == 1i) {
b_3 = vec4<f32>(0.66f, -0.63f, 0.29f, 0f);
}
let _e1923 = given.uTravel;
let _e1926 = b_3[0u];
let _e1935 = b_3[1u];
b_3[1u] = (_e1935 + ((0.012f * sin(((_e1923 * 0.13f) + (_e1926 * 9f)))) + (0.25f * min(_e539, 0f))));
let _e1937 = (*p_8);
let _e1938 = b_3;
let _e1942 = b_3[2u];
let _e1944 = ((_e1937 - _e1938.xy) / vec2(_e1942));
let _e1945 = dot(_e1944, _e1944);
let _e1951 = vec3<f32>(_e1944.x, _e1944.y, sqrt(max((1f - _e1945), 0f)));
n_2 = _e1951;
let _e1953 = b_3[3u];
param_162 = (_e1953 + 0.5f);
let _e1955 = bsDye_f((&param_162));
let _e1956 = bsKey;
let _e1961 = bsSky;
let _e1963 = n_2[1u];
param_163 = 1.04f;
param_164 = 0.86f;
param_165 = sqrt(_e1945);
let _e1970 = bsStep_f((&param_163), (&param_164), (&param_165));
local_121 = mix(_e1917, (_e1955 * (((_e1956 * 0.45f) * smoothstep(-0.3f, 1f, dot(_e1951, vec3<f32>(-0.62f, 0.72f, 0.3f)))) + (_e1961 * (0.45f + (0.4f * _e1963))))), vec3(_e1970));
continue;
} else {
break;
}
continuing {
let _e2244 = local_121;
phi_5812_ = _e2244;
phi_5811_ = (_e1919 + 1i);
}
}
let _e1975 = local_60;
param_166 = _e1975;
let _e1976 = screenOf_f((&param_166));
return _e1976;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e414 = (*a_2);
let _e415 = cos(_e414);
let _e416 = (*a_2);
let _e417 = sin(_e416);
return mat2x2<f32>(vec2<f32>(_e415, -(_e417)), vec2<f32>(_e417, _e415));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_167: f32;
var phi_6220_: f32;
let _e417 = given.uStand[0u];
param_167 = _e417;
let _e418 = rot_f((&param_167));
let _e419 = (*p_9);
(*p_9) = (_e418 * _e419);
let _e423 = given.uBend[0u];
if (_e423 > 1.5f) {
let _e425 = (6.2831855f / _e423);
let _e426 = (*p_9);
let _e427 = length(_e426);
if (_e427 > 0.00001f) {
let _e430 = (*p_9)[1u];
let _e432 = (*p_9)[0u];
phi_6220_ = atan2(_e430, _e432);
} else {
phi_6220_ = 0f;
}
let _e435 = phi_6220_;
let _e442 = abs(((_e435 - (floor((_e435 / _e425)) * _e425)) - (3.1415927f / _e423)));
(*p_9) = (vec2<f32>(cos(_e442), sin(_e442)) * _e427);
}
let _e449 = given.uBend[1u];
let _e451 = (*p_9);
let _e452 = (*p_9);
let _e457 = (*p_9);
(*p_9) = (_e457 * max(0.2f, (1f + ((0.55f * _e449) * dot(_e451, _e452)))));
let _e461 = given.uBend[2u];
let _e464 = (*p_9)[1u];
let _e467 = given.uTime;
let _e471 = (*p_9)[1u];
let _e479 = (*p_9)[0u];
let _e484 = (*p_9)[0u];
let _e493 = (*p_9);
(*p_9) = (_e493 + (vec2<f32>((sin(((_e464 * 9f) + (_e467 * 0.53f))) + (0.6f * sin(((_e471 * 21f) - (_e467 * 0.71f))))), (sin(((_e479 * 8f) - (_e467 * 0.47f))) + (0.6f * sin(((_e484 * 19f) + (_e467 * 0.67f)))))) * (0.02f * _e461)));
let _e495 = (*p_9);
let _e498 = given.uStand[3u];
let _e502 = given.uStand;
return ((_e495 / vec2(_e498)) + _e502.yz);
}
fn main_1() {
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec3<f32>;
var param_171: vec2<f32>;
var param_172: vec3<f32>;
var param_173: f32;
var param_174: vec3<f32>;
var param_175: vec2<f32>;
var phi_5486_: vec2<f32>;
var phi_5487_: vec3<f32>;
let _e422 = gl_FragCoord_1[0u];
let _e425 = given.uRes[1u];
let _e427 = gl_FragCoord_1[1u];
let _e429 = gl_FragCoord_1;
let _e434 = vec4<f32>(_e422, (_e425 - _e427), _e429.z, _e429.w).xy;
let _e436 = given.uRes;
let _e440 = ((_e434 - (_e436 * 0.5f)) / vec2(_e425));
let _e442 = given.uSize;
let _e445 = (_e440 / vec2((0.5f + _e442)));
let _e447 = given.uWorld;
let _e448 = (_e447 > 0.5f);
phi_5486_ = _e445;
if _e448 {
param_168 = _e445;
let _e449 = worldStand_f((&param_168));
phi_5486_ = _e449;
}
let _e451 = phi_5486_;
param_169 = _e451;
let _e452 = render_f((&param_169));
let _e453 = max(_e452, vec3<f32>(0f, 0f, 0f));
phi_5487_ = _e453;
if _e448 {
param_170 = _e453;
param_171 = _e440;
let _e454 = worldColour_f((&param_170), (&param_171));
phi_5487_ = _e454;
}
let _e456 = phi_5487_;
param_172 = _e456;
let _e458 = given.uHue;
param_173 = _e458;
let _e459 = hueShift_f((&param_172), (&param_173));
param_174 = _e459;
let _e460 = grade_f((&param_174));
let _e462 = given.uTime;
param_175 = (_e434 + vec2((fract(_e462) * 91.7f)));
let _e467 = hash21_f((&param_175));
let _e472 = clamp((_e460 + vec3(((_e467 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e472.x, _e472.y, _e472.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
