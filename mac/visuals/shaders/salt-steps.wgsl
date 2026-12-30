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
var<private> slSun: vec3<f32>;
var<private> slHor: vec3<f32>;
var<private> slTop: vec3<f32>;
var<private> slSunC: vec3<f32>;
var<private> slAmb: vec3<f32>;
var<private> slPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e450 = (*p);
(*p) = fract((_e450 * vec2<f32>(105.354f, 406.228f)));
let _e453 = (*p);
let _e454 = (*p);
let _e457 = (*p);
(*p) = (_e457 + vec2(dot(_e453, (_e454 + vec2<f32>(47.04f, 47.04f)))));
let _e461 = (*p)[0u];
let _e463 = (*p)[1u];
return fract((_e461 * _e463));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e450 = (*c);
let _e458 = (*c)[2u];
let _e462 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e450.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e462)) * _e458);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e452 = (*c_1);
let _e457 = (*c_1);
let _e463 = (*c_1)[2u];
let _e465 = (*c_1)[1u];
let _e468 = mix(vec4<f32>(_e452.z, _e452.y, -1f, 0.6666667f), vec4<f32>(_e457.y, _e457.z, 0f, -0.33333334f), vec4(step(_e463, _e465)));
q = _e468;
let _e471 = (*c_1)[0u];
let _e476 = (*c_1)[0u];
let _e481 = q[0u];
let _e482 = (*c_1)[0u];
r = mix(vec4<f32>(_e468.x, _e468.y, _e468.w, _e471), vec4<f32>(_e476, _e468.y, _e468.z, _e468.x), vec4(step(_e481, _e482)));
let _e487 = r[0u];
let _e489 = r[3u];
let _e491 = r[1u];
let _e493 = (_e487 - min(_e489, _e491));
let _e495 = r[2u];
let _e496 = r[3u];
let _e497 = r[1u];
let _e504 = r[0u];
let _e507 = r[0u];
return vec3<f32>(abs((_e495 + ((_e496 - _e497) / ((6f * _e493) + 0.000001f)))), (_e493 / (_e504 + 0.000001f)), _e507);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6201_: bool;
let _e454 = given.uCalm;
let _e455 = (_e454 <= 0f);
phi_6201_ = _e455;
if _e455 {
let _e457 = given.uPull;
phi_6201_ = (_e457 <= 0f);
}
let _e460 = phi_6201_;
if _e460 {
let _e461 = (*c_2);
return _e461;
}
let _e462 = (*c_2);
param = _e462;
let _e463 = gradeToHsv_f((&param));
h = _e463;
let _e465 = given.uArcMid;
let _e467 = given.uArcWide;
let _e469 = h[0u];
let _e477 = h[1u];
let _e480 = h[2u];
param_1 = vec3<f32>(fract((_e465 + (_e467 * sin((6.2831855f * (_e469 - 0.32f)))))), (_e477 * 0.9f), _e480);
let _e482 = gradeToRgb_f((&param_1));
let _e483 = (*c_2);
let _e485 = given.uPull;
(*c_2) = mix(_e483, _e482, vec3(_e485));
let _e488 = (*c_2);
let _e490 = (*c_2);
(*c_2) = mix(_e490, vec3(dot(_e488, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e454));
let _e494 = min(_e454, 0.5f);
let _e495 = (*c_2);
return ((_e495 * (1f - (0.2f * _e494))) + vec3((0.024f * _e494)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e451 = (*turn);
let _e452 = (_e451 * 6.2831855f);
let _e453 = cos(_e452);
let _e454 = (*c_3);
let _e456 = (*c_3);
let _e461 = (*c_3);
return (((_e454 * _e453) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e456) * sin(_e452))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e461)) * (1f - _e453)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e450 = (*c_4);
return dot(_e450, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6877_: f32;
var phi_6878_: vec3<f32>;
var phi_6879_: f32;
let _e454 = (*c_5);
let _e458 = given.uTouch[0u];
(*c_5) = (min(_e454, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e458)));
let _e462 = (*c_5);
let _e465 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e462, vec3((1f + (select(1.1f, 0.7f, (_e465 < 0f)) * _e465)))), vec3<f32>(0f, 0f, 0f));
let _e473 = (*c_5);
param_2 = _e473;
let _e474 = worldLight_f((&param_2));
let _e477 = given.uTouch[3u];
phi_6877_ = _e474;
if (_e477 > 0f) {
let _e479 = (*c_5);
(*c_5) = max((_e479 + vec3((_e477 * (1f - (2f * min(_e474, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e487 = (*c_5);
param_3 = _e487;
let _e488 = worldLight_f((&param_3));
phi_6877_ = _e488;
}
let _e490 = phi_6877_;
let _e492 = given.uToned;
if (_e492 > 0f) {
let _e494 = clamp(_e490, 0f, 1f);
if (_e494 < 0.5f) {
let _e498 = given.uTones[0i];
let _e501 = given.uTones[1i];
phi_6878_ = mix(_e498, _e501, vec3(smoothstep(0f, 0.5f, _e494)));
} else {
let _e507 = given.uTones[1i];
let _e510 = given.uTones[2i];
phi_6878_ = mix(_e507, _e510, vec3(smoothstep(0.5f, 1f, _e494)));
}
let _e515 = phi_6878_;
let _e516 = (*c_5);
(*c_5) = mix(_e516, _e515, vec3(_e492));
}
let _e519 = (*c_5);
param_4 = _e519;
let _e520 = worldLight_f((&param_4));
let _e522 = (*c_5);
let _e525 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e520), _e522, vec3((1f + (select(1.2f, 1f, (_e525 < 0f)) * _e525)))), vec3<f32>(0f, 0f, 0f));
let _e535 = given.uMist[3u];
if (_e535 > 0f) {
let _e538 = (*p_1)[1u];
let _e540 = clamp((0.5f + _e538), 0f, 1f);
let _e542 = given.uMistFrom;
if (_e542 < 0f) {
phi_6879_ = mix(1f, (1f - _e540), -(_e542));
} else {
phi_6879_ = mix(1f, _e540, _e542);
}
let _e549 = phi_6879_;
let _e550 = (*c_5);
let _e552 = given.uMist;
(*c_5) = mix(_e550, _e552.xyz, vec3(clamp((_e535 * mix(1f, (1.4f * _e549), abs(_e542))), 0f, 1f)));
}
let _e561 = (*c_5);
let _e563 = given.uEdge;
let _e564 = (*p_1);
return (_e561 * (1f - (_e563 * smoothstep(0.3f, 1.05f, length((_e564 * vec2<f32>(0.8f, 1.1f)))))));
}
fn slSeg_f(q_1: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e452 = (*b);
let _e453 = (*a);
let _e454 = (_e452 - _e453);
let _e455 = (*q_1);
let _e456 = (*a);
let _e458 = (*q_1);
let _e459 = (*a);
return length(((_e455 - _e456) - (_e454 * clamp((dot((_e458 - _e459), _e454) / max(dot(_e454, _e454), 0.00001f)), 0f, 1f))));
}
fn slRake_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e456 = (*q_2);
param_5 = _e456;
param_6 = vec2<f32>(0f, 0f);
param_7 = vec2<f32>(-1.4f, -0.2f);
let _e457 = slSeg_f((&param_5), (&param_6), (&param_7));
let _e459 = (*q_2);
param_8 = _e459;
param_9 = vec2<f32>(0.03f, 0.3f);
param_10 = vec2<f32>(-0.03f, -0.3f);
let _e460 = slSeg_f((&param_8), (&param_9), (&param_10));
return min((_e457 - 0.022f), (_e460 - 0.05f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e450 = (*n);
return fract((sin((_e450 * 127.1f)) * 43758.547f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e455 = (*p_2);
let _e456 = floor(_e455);
let _e457 = (*p_2);
let _e458 = fract(_e457);
f = ((_e458 * _e458) * (vec2<f32>(3f, 3f) - (_e458 * 2f)));
param_11 = _e456;
let _e463 = hash21_f((&param_11));
param_12 = (_e456 + vec2<f32>(1f, 0f));
let _e465 = hash21_f((&param_12));
let _e467 = f[0u];
param_13 = (_e456 + vec2<f32>(0f, 1f));
let _e470 = hash21_f((&param_13));
param_14 = (_e456 + vec2<f32>(1f, 1f));
let _e472 = hash21_f((&param_14));
let _e473 = f[0u];
let _e476 = f[1u];
return mix(mix(_e463, _e465, _e467), mix(_e470, _e472, _e473), _e476);
}
fn slRun_f(q_3: ptr<function, vec2<f32>>, v: ptr<function, f32>) -> f32 {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var phi_6378_: f32;
let _e454 = (*q_3)[1u];
let _e455 = (*v);
let _e457 = given.uTime;
let _e459 = (_e454 + (_e455 * _e457));
(*q_3)[1u] = (_e459 - (floor((_e459 / 64f)) * 64f));
let _e464 = (*q_3);
param_15 = _e464;
let _e465 = noise_f((&param_15));
let _e466 = (*q_3)[1u];
if (_e466 < 62f) {
phi_6378_ = _e465;
} else {
let _e468 = (*q_3);
param_16 = (_e468 - vec2<f32>(0f, 64f));
let _e470 = noise_f((&param_16));
let _e471 = (*q_3)[1u];
phi_6378_ = mix(_e465, _e470, ((0.5f * _e471) - 31f));
}
let _e476 = phi_6378_;
return _e476;
}
fn slS_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e452 = (*x);
let _e453 = (*a_1);
let _e455 = (*b_1);
let _e456 = (*a_1);
(*x) = clamp(((_e452 - _e453) / (_e455 - _e456)), 0f, 1f);
let _e460 = (*x);
let _e461 = (*x);
let _e463 = (*x);
return ((_e460 * _e461) * (3f - (2f * _e463)));
}
fn slLip_f(d: ptr<function, f32>) -> f32 {
var param_17: f32;
var param_18: f32;
var param_19: f32;
param_17 = 0.17f;
param_18 = 0.07f;
let _e453 = (*d);
param_19 = _e453;
let _e454 = slS_f((&param_17), (&param_18), (&param_19));
return (0.07f * _e454);
}
fn slKind_f(k: ptr<function, i32>) -> f32 {
var phi_6374_: f32;
var phi_6375_: f32;
var phi_6376_: f32;
var phi_6377_: f32;
let _e450 = (*k);
if (_e450 == 0i) {
let _e453 = given.uDrone;
phi_6377_ = _e453;
} else {
let _e454 = (*k);
if (_e454 == 1i) {
let _e457 = given.uPad;
phi_6376_ = _e457;
} else {
let _e458 = (*k);
if (_e458 == 2i) {
let _e461 = given.uTexture;
phi_6375_ = _e461;
} else {
let _e462 = (*k);
if (_e462 == 3i) {
let _e465 = given.uPhrase;
phi_6374_ = _e465;
} else {
let _e467 = given.uHits;
phi_6374_ = ((2f * _e467) * (1f - _e467));
}
let _e472 = phi_6374_;
phi_6375_ = _e472;
}
let _e474 = phi_6375_;
phi_6376_ = _e474;
}
let _e476 = phi_6376_;
phi_6377_ = _e476;
}
let _e478 = phi_6377_;
return _e478;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_358_: bool;
var phi_365_: bool;
var phi_372_: bool;
let _e451 = (*uv)[0u];
let _e452 = (_e451 < 0f);
phi_358_ = _e452;
if !(_e452) {
let _e454 = (*uv)[0u];
phi_358_ = (_e454 > 1f);
}
let _e457 = phi_358_;
phi_365_ = _e457;
if !(_e457) {
let _e460 = (*uv)[1u];
phi_365_ = (_e460 < 0f);
}
let _e463 = phi_365_;
phi_372_ = _e463;
if !(_e463) {
let _e466 = (*uv)[1u];
phi_372_ = (_e466 > 1f);
}
let _e469 = phi_372_;
if _e469 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e470 = (*uv);
let _e471 = textureSample(uMapT, uMapS, _e470);
return _e471;
}
fn slHeard_f(uv_1: ptr<function, vec2<f32>>, br: ptr<function, vec3<f32>>) -> f32 {
var m: vec4<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e456 = (*uv_1);
param_20 = clamp(_e456, vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e458 = piece_f((&param_20));
m = _e458;
let _e460 = m[3u];
let _e462 = given.uEnergy;
param_21 = 0f;
param_22 = 0.55f;
param_23 = (_e460 * (0.7f + (0.7f * _e462)));
let _e466 = slS_f((&param_21), (&param_22), (&param_23));
let _e467 = m[3u];
if (_e467 > 0.004f) {
let _e469 = (*br);
let _e471 = m[3u];
(*br) = mix(_e469, (pow((_e458.xyz / vec3(_e471)), vec3<f32>(2.6f, 2.6f, 2.6f)) * 0.5f), vec3((0.3f * _e466)));
}
return _e466;
}
fn slDye_f(k_1: ptr<function, i32>) -> vec3<f32> {
let _e450 = (*k_1);
let _e453 = given.uKind[_e450];
return pow(_e453, vec3<f32>(2.2f, 2.2f, 2.2f));
}
fn slBrine_f(k_2: ptr<function, i32>) -> vec3<f32> {
var param_24: i32;
var phi_6379_: vec3<f32>;
var phi_6380_: vec3<f32>;
var phi_6381_: vec3<f32>;
var phi_6382_: vec3<f32>;
let _e451 = (*k_2);
if (_e451 == 0i) {
phi_6381_ = vec3<f32>(0.11f, 0.05f, 0.022f);
} else {
let _e453 = (*k_2);
if (_e453 == 1i) {
phi_6380_ = vec3<f32>(0.4f, 0.12f, 0.13f);
} else {
let _e455 = (*k_2);
if (_e455 == 2i) {
phi_6379_ = vec3<f32>(0.42f, 0.23f, 0.08f);
} else {
let _e457 = (*k_2);
phi_6379_ = select(vec3<f32>(0.36f, 0.09f, 0.05f), vec3<f32>(0.09f, 0.17f, 0.16f), vec3((_e457 == 3i)));
}
let _e462 = phi_6379_;
phi_6380_ = _e462;
}
let _e464 = phi_6380_;
phi_6381_ = _e464;
}
let _e466 = phi_6381_;
let _e467 = (*k_2);
let _e470 = given.uKind[_e467];
let _e473 = mix(_e466, (pow(_e470, vec3<f32>(2.2f, 2.2f, 2.2f)) * 0.6f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e476 = given.uOwn[6i];
phi_6382_ = _e473;
if (_e476 < 0f) {
let _e478 = (*k_2);
param_24 = _e478;
let _e479 = slDye_f((&param_24));
phi_6382_ = mix(_e473, (_e479 * 1.15f), vec3((0.97f * clamp(-(_e476), 0f, 1f))));
}
let _e487 = phi_6382_;
let _e488 = (*k_2);
let _e492 = vec3(fract((f32(_e488) * 0.43f)));
let _e496 = given.uOwn[4i];
return mix(mix(_e487, mix(vec3<f32>(0.03f, 0.2f, 0.17f), vec3<f32>(0.16f, 0.36f, 0.24f), _e492), vec3((0.85f * clamp(-(_e496), 0f, 1f)))), mix(vec3<f32>(0.34f, 0.02f, 0.06f), vec3<f32>(0.6f, 0.17f, 0.12f), _e492), vec3((0.85f * clamp(_e496, 0f, 1f))));
}
fn slRise_f(q_4: ptr<function, vec2<f32>>, d_1: ptr<function, vec2<f32>>) -> f32 {
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e453 = (*q_4);
let _e454 = (*d_1);
param_25 = (_e453 + _e454);
let _e456 = noise_f((&param_25));
let _e457 = (*q_4);
param_26 = _e457;
let _e458 = noise_f((&param_26));
return (_e456 - _e458);
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e452 = (*b_2);
let _e453 = (*a_2);
let _e456 = (*k_3);
let _e459 = clamp((0.5f + ((0.5f * (_e452 - _e453)) / _e456)), 0f, 1f);
let _e460 = (*b_2);
let _e461 = (*a_2);
let _e463 = (*k_3);
return (mix(_e460, _e461, _e459) - ((_e463 * _e459) * (1f - _e459)));
}
fn slFront_f(k_4: ptr<function, f32>, s: ptr<function, f32>, u: ptr<function, f32>, cell: ptr<function, vec4<f32>>) -> f32 {
var param_27: f32;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var phi_6390_: f32;
var phi_6388_: f32;
var phi_6386_: f32;
var phi_6389_: f32;
var phi_6387_: f32;
var phi_6385_: f32;
var phi_6391_: f32;
var phi_6394_: f32;
let _e460 = (*k_4);
param_27 = ((_e460 * 0.37f) + 5f);
let _e463 = hash11_f((&param_27));
let _e464 = mix(1f, 2.1f, _e463);
let _e471 = given.uOwn[7i];
let _e473 = clamp(-(_e471), 0f, 1f);
let _e474 = (1f - _e473);
let _e478 = (0.7f * (1f - (0.85f * _e473)));
let _e479 = (*k_4);
let _e481 = (*s);
let _e487 = (_e479 + ((0.24f * _e474) * sin(((_e481 * 0.8f) + (_e463 * 40f)))));
let _e488 = (*s);
let _e489 = (*u);
let _e495 = (_e463 * 19f);
let _e496 = (((_e488 + (((1.1f * (fract((_e463 * 7.3f)) - 0.5f)) * _e474) * max((_e489 - _e487), 0f))) / _e464) + _e495);
let _e497 = floor(_e496);
let _e498 = (*k_4);
param_28 = vec2<f32>(_e497, _e498);
let _e500 = hash21_f((&param_28));
let _e503 = (_e497 + (_e478 * (_e500 - 0.5f)));
if (_e496 < _e503) {
let _e505 = (_e497 - 1f);
let _e506 = (*k_4);
param_29 = vec2<f32>(_e505, _e506);
let _e508 = hash21_f((&param_29));
phi_6389_ = _e505;
phi_6387_ = _e503;
phi_6385_ = (_e505 + (_e478 * (_e508 - 0.5f)));
} else {
let _e512 = (_e497 + 1f);
let _e513 = (*k_4);
param_30 = vec2<f32>(_e512, _e513);
let _e515 = hash21_f((&param_30));
let _e518 = (_e512 + (_e478 * (_e515 - 0.5f)));
phi_6390_ = _e497;
phi_6388_ = _e518;
phi_6386_ = _e503;
if (_e496 >= _e518) {
let _e520 = (_e497 + 2f);
let _e521 = (*k_4);
param_31 = vec2<f32>(_e520, _e521);
let _e523 = hash21_f((&param_31));
phi_6390_ = _e512;
phi_6388_ = (_e520 + (_e478 * (_e523 - 0.5f)));
phi_6386_ = _e518;
}
let _e528 = phi_6390_;
let _e530 = phi_6388_;
let _e532 = phi_6386_;
phi_6389_ = _e528;
phi_6387_ = _e530;
phi_6385_ = _e532;
}
let _e534 = phi_6389_;
let _e536 = phi_6387_;
let _e538 = phi_6385_;
let _e539 = (_e496 - _e538);
let _e540 = (_e536 - _e538);
let _e541 = (_e539 / _e540);
let _e543 = ((2f * _e541) - 1f);
(*cell) = vec4<f32>(_e534, (((0.5f * (_e538 + _e536)) - _e495) * _e464), ((min(_e541, (1f - _e541)) * _e540) * _e464), _e541);
let _e557 = ((_e534 - (floor((_e534 / 2f)) * 2f)) < 0.5f);
if _e557 {
phi_6391_ = _e534;
} else {
phi_6391_ = (_e534 + 1f);
}
let _e560 = phi_6391_;
let _e561 = (*k_4);
param_32 = (vec2<f32>(_e560, _e561) + vec2<f32>(51f, 51f));
let _e564 = hash21_f((&param_32));
if (_e564 < 0.42f) {
let _e566 = (_e560 + 0.5f);
let _e569 = ((select(_e536, _e538, _e557) - _e495) * _e464);
if _e557 {
phi_6394_ = (_e536 - _e496);
} else {
phi_6394_ = _e539;
}
let _e572 = phi_6394_;
let _e573 = (_e572 * _e464);
(*cell)[0u] = _e566;
(*cell)[1u] = _e569;
(*cell)[2u] = _e573;
}
let _e578 = (_e543 * _e543);
let _e580 = (*k_4);
param_33 = (vec2<f32>(_e534, _e580) + vec2<f32>(7.7f, 7.7f));
let _e583 = hash21_f((&param_33));
return (_e487 - ((0.04f + ((0.46f * _e474) * _e583)) * (1f - (_e578 * _e578))));
}
fn slIn_f(k_5: ptr<function, f32>, s_1: ptr<function, f32>, u_1: ptr<function, f32>, cell_1: ptr<function, vec4<f32>>) -> f32 {
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: vec4<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec4<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e467 = (*k_5);
param_34 = _e467;
let _e468 = (*s_1);
param_35 = _e468;
let _e469 = (*u_1);
param_36 = _e469;
let _e470 = slFront_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e471 = param_37;
(*cell_1) = _e471;
let _e472 = (*k_5);
param_38 = (_e472 + 1f);
let _e474 = (*s_1);
param_39 = _e474;
let _e475 = (*u_1);
param_40 = _e475;
let _e476 = slFront_f((&param_38), (&param_39), (&param_40), (&param_41));
let _e477 = (*u_1);
let _e479 = (*u_1);
let _e484 = given.uOwn[7i];
let _e486 = clamp(-(_e484), 0f, 1f);
param_42 = (_e477 - _e470);
param_43 = ((_e476 - _e479) + 0.05f);
param_44 = (0.2f - (0.14f * _e486));
let _e489 = smin_f((&param_42), (&param_43), (&param_44));
param_45 = _e489;
let _e493 = (*cell_1)[2u];
param_46 = _e493;
param_47 = (0.3f - (0.24f * _e486));
let _e494 = smin_f((&param_45), (&param_46), (&param_47));
return _e494;
}
fn slEdge_f(rd: ptr<function, vec3<f32>>, t: ptr<function, f32>, s_2: ptr<function, f32>, u_2: ptr<function, f32>) -> f32 {
var param_48: vec2<f32>;
let _e455 = (*rd)[0u];
let _e456 = (*t);
let _e459 = (*t);
let _e464 = given.uLevel;
let _e468 = given.uCue;
let _e473 = (*s_2);
let _e478 = (*s_2);
let _e480 = (*u_2);
param_48 = vec2<f32>((_e478 * 0.7f), (_e480 * 0.5f));
let _e483 = noise_f((&param_48));
return ((((((((_e455 * _e456) * 0.8f) + (_e459 * 0.45f)) - 5.6f) - (4f * _e464)) - ((64f * _e468) * (1f - _e468))) + (1.6f * sin((_e473 * 0.5f)))) + (1.2f * _e483));
}
fn slBend_f(s_3: ptr<function, f32>) -> f32 {
var phi_6383_: f32;
var phi_6384_: f32;
let _e450 = (*s_3);
let _e455 = (*s_3);
let _e460 = ((1.9f * sin(((_e450 * 0.17f) + 0.9f))) + (0.5f * sin(((_e455 * 0.41f) + 2f))));
let _e463 = given.uOwn[7i];
phi_6383_ = _e460;
if (_e463 < 0f) {
phi_6383_ = (_e460 * (1f - clamp(-(_e463), 0f, 1f)));
}
let _e470 = phi_6383_;
phi_6384_ = _e470;
if (_e463 > 0f) {
let _e472 = (*s_3);
let _e473 = (_e472 - 5f);
let _e474 = (_e473 * _e473);
phi_6384_ = mix(_e470, (2.4f - ((6f * _e474) / (20f + _e474))), clamp(_e463, 0f, 1f));
}
let _e482 = phi_6384_;
return _e482;
}
fn slShown_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e450 = (*c_6);
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e450, vec3<f32>(0f, 0f, 0f)) * -1.5f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn slN_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var param_49: vec2<f32>;
var param_50: vec2<f32>;
let _e452 = (*q_5);
param_49 = _e452;
let _e453 = noise_f((&param_49));
let _e454 = (*q_5);
param_50 = (_e454 * 2.5f);
let _e456 = noise_f((&param_50));
return (_e453 + (0.5f * _e456));
}
fn slSky_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
let _e457 = (*d_2);
(*d_2) = normalize(_e457);
let _e460 = (*d_2)[1u];
let _e461 = clamp(_e460, 0f, 1f);
let _e462 = (*d_2);
let _e463 = slSun;
let _e465 = clamp(dot(_e462, _e463), 0f, 1f);
let _e466 = slHor;
let _e467 = slTop;
let _e473 = slSunC;
let _e479 = (*d_2);
let _e486 = given.uTravel;
param_51 = (((_e479.xz / vec2((_e461 + 0.22f))) * vec2<f32>(0.9f, 1.7f)) + vec2<f32>((_e486 * 0.02f), 3f));
let _e490 = slN_f((&param_51));
let _e491 = slHor;
let _e492 = slSunC;
param_52 = 0.75f;
param_53 = 1.15f;
param_54 = _e490;
let _e496 = slS_f((&param_52), (&param_53), (&param_54));
param_55 = 0f;
param_56 = 0.2f;
param_57 = _e461;
let _e498 = slS_f((&param_55), (&param_56), (&param_57));
return mix((mix(_e466, _e467, vec3(sqrt(clamp((_e461 * 1.5f), 0f, 1f)))) + ((((_e473 * 0.3f) * _e465) * _e465) * _e465)), (mix(_e491, (_e492 * 0.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * 1.15f), vec3(((0.6f * _e496) * _e498)));
}
fn slPans_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_1: vec3<f32>;
var param_58: vec2<f32>;
var param_59: vec3<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var cell_2: vec4<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec4<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec4<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec4<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec4<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: vec4<f32>;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec4<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: vec4<f32>;
var dye: vec3<f32>;
var param_119: vec2<f32>;
var param_120: i32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec4<f32>;
var q_6: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec4<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: i32;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: i32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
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
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var rf: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: vec4<f32>;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: i32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: i32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: vec2<f32>;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: i32;
var param_225: i32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: vec2<f32>;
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
var param_243: vec2<f32>;
var param_244: f32;
var param_245: i32;
var param_246: i32;
var param_247: i32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec3<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var at: vec3<f32>;
var fq: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: vec2<f32>;
var param_302: vec2<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: vec3<f32>;
var phi_6402_: f32;
var phi_6401_: i32;
var phi_6621_: f32;
var phi_6620_: f32;
var phi_6619_: f32;
var phi_6618_: f32;
var phi_6415_: f32;
var phi_6407_: f32;
var phi_6406_: i32;
var phi_6633_: f32;
var phi_6632_: f32;
var phi_6631_: f32;
var phi_6630_: f32;
var local: f32;
var phi_6419_: f32;
var phi_6414_: f32;
var phi_6413_: f32;
var phi_6410_: f32;
var phi_6418_: f32;
var phi_6445_: vec3<f32>;
var phi_6434_: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var phi_6443_: vec3<f32>;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var phi_6452_: f32;
var phi_6464_: f32;
var local_15: f32;
var phi_6465_: f32;
var phi_6473_: vec3<f32>;
var phi_6472_: vec3<f32>;
var phi_6537_: f32;
var phi_6496_: vec3<f32>;
var local_16: f32;
var local_17: f32;
var phi_6510_: vec3<f32>;
var phi_6500_: f32;
var phi_6506_: vec3<f32>;
var phi_6507_: vec3<f32>;
var phi_2973_: bool;
var local_18: f32;
var phi_6543_: vec3<f32>;
var local_19: f32;
var phi_6578_: f32;
var phi_6577_: vec3<f32>;
var phi_3402_: bool;
var phi_6617_: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
let _e722 = given.uOwn[3i];
let _e724 = clamp(-(_e722), 0f, 1f);
let _e725 = clamp(_e722, 0f, 1f);
let _e728 = given.uOwn[5i];
let _e730 = exp2((0.62f * _e728));
let _e731 = (0.26f * _e730);
let _e735 = ((0.24f + (0.4f * _e724)) - (0.1f * _e725));
let _e738 = given.uOwn[2i];
let _e746 = given.uSpace;
let _e749 = (((3.1f * exp2((0.5f * _e738))) * mix(mix(1f, 1.5f, _e724), 0.75f, _e725)) * (0.985f + (0.03f * _e746)));
slSun = vec3<f32>(-0.9073349f, 0.39286667f, 0.1496635f);
let _e751 = (*p_3)[0u];
let _e754 = (*p_3)[1u];
let _e757 = vec3<f32>((_e751 * 0.86956525f), ((_e754 - _e735) * 0.86956525f), 1f);
rd_1 = _e757;
let _e759 = rd_1[0u];
let _e761 = (0.68f + (_e759 * 0.733f));
let _e762 = rd_1[0u];
let _e764 = (0.733f - (_e762 * 0.68f));
let _e767 = rd_1[1u];
let _e768 = ((_e731 * _e761) - _e767);
let _e769 = (*p_3)[0u];
param_58 = vec2<f32>((_e769 * 4.8f), 3f);
let _e778 = slN_f((&param_58));
let _e781 = slHor;
let _e782 = slAmb;
let _e784 = mix(_e781, (_e782 * 1.6f), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e785 = rd_1[0u];
let _e786 = rd_1[1u];
param_59 = vec3<f32>(_e785, (max(_e786, 0f) + 0.05f), 1f);
let _e790 = slSky_f((&param_59));
let _e791 = (*p_3)[0u];
let _e793 = (*p_3)[1u];
let _e796 = (*p_3)[1u];
let _e798 = (*p_3)[0u];
param_60 = vec2<f32>(((_e791 * 9f) + (_e793 * 5f)), ((_e796 * 7f) - (_e798 * 6f)));
let _e802 = slN_f((&param_60));
let _e803 = slAmb;
let _e804 = slSunC;
let _e806 = given.uCue;
param_61 = 0.4f;
param_62 = 1.1f;
param_63 = _e802;
let _e810 = slS_f((&param_61), (&param_62), (&param_63));
let _e814 = mix((vec3<f32>(0.2f, 0.115f, 0.075f) * (_e803 + ((_e804 * (0.6f + (1.2f * _e806))) * _e810))), _e784, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e815 = slPx;
let _e817 = (*p_3)[1u];
let _e819 = slPx;
param_64 = _e819;
param_65 = -(_e815);
param_66 = (_e817 - (((_e735 + 0.16f) + (0.05f * sin(((_e769 * 3f) + 2f)))) + (0.05f * _e778)));
let _e820 = slS_f((&param_64), (&param_65), (&param_66));
let _e822 = mix(_e790, _e814, vec3(_e820));
let _e823 = (*p_3)[0u];
param_67 = vec2<f32>((_e823 * 8f), 9f);
let _e826 = noise_f((&param_67));
let _e829 = (_e749 * (0.0066f + (0.006f * _e826)));
if (_e768 < _e829) {
param_68 = _e822;
let _e831 = slShown_f((&param_68));
return _e831;
}
param_69 = ((_e749 / _e768) * _e764);
let _e834 = slBend_f((&param_69));
param_70 = (((_e749 + (_e731 * _e834)) / _e768) * _e764);
let _e839 = slBend_f((&param_70));
let _e842 = ((_e749 + (_e731 * _e839)) / _e768);
let _e843 = (_e842 * _e764);
param_71 = _e843;
let _e845 = slBend_f((&param_71));
let _e846 = ((_e842 * _e761) - _e845);
phi_6402_ = floor((_e846 - 0.9f));
phi_6401_ = 0i;
loop {
let _e850 = phi_6402_;
let _e852 = phi_6401_;
local_1 = _e850;
local_2 = _e850;
local_3 = _e850;
local_4 = _e850;
local_5 = _e850;
local_6 = _e850;
local_7 = _e850;
local_8 = _e850;
local_9 = _e850;
local_10 = _e850;
local_11 = _e850;
local_12 = _e850;
local_13 = _e850;
local_14 = _e850;
local_15 = _e850;
local_16 = _e850;
local_17 = _e850;
local_18 = _e850;
local_19 = _e850;
phi_6419_ = _e846;
phi_6414_ = _e843;
phi_6413_ = _e842;
phi_6410_ = -1f;
if (_e852 < 5i) {
let _e854 = (_e850 * _e731);
let _e855 = (_e749 - _e854);
let _e856 = rd_1[1u];
if ((_e856 < -0.001f) && (_e855 > 0f)) {
let _e860 = rd_1[1u];
let _e862 = (_e855 / -(_e860));
let _e863 = (_e862 * _e764);
param_72 = _e863;
let _e865 = slBend_f((&param_72));
let _e866 = ((_e862 * _e761) - _e865);
let _e867 = (_e850 - 1f);
param_73 = _e850;
param_74 = _e863;
param_75 = _e867;
let _e868 = slFront_f((&param_73), (&param_74), (&param_75), (&param_76));
let _e869 = param_76;
cell_2 = _e869;
let _e870 = (_e866 - _e868);
if (_e870 < 0f) {
let _e872 = rd_1[1u];
let _e875 = (_e862 + (_e731 / -(_e872)));
let _e877 = (_e875 * _e764);
param_77 = _e877;
let _e878 = slBend_f((&param_77));
param_78 = _e850;
param_79 = _e877;
param_80 = _e867;
let _e880 = slFront_f((&param_78), (&param_79), (&param_80), (&param_81));
phi_6621_ = (((_e875 * _e761) - _e878) - _e880);
phi_6620_ = _e870;
phi_6619_ = _e875;
phi_6618_ = _e862;
phi_6415_ = _e843;
phi_6407_ = _e842;
phi_6406_ = 0i;
loop {
let _e883 = phi_6621_;
let _e885 = phi_6620_;
let _e887 = phi_6619_;
let _e889 = phi_6618_;
let _e891 = phi_6415_;
let _e893 = phi_6407_;
let _e895 = phi_6406_;
local = _e893;
local_27 = _e891;
local_28 = _e893;
if (_e895 < 2i) {
let _e902 = mix(_e889, _e887, clamp((-(_e885) / max((_e883 - _e885), 0.001f)), 0f, 1f));
let _e903 = (_e902 * _e764);
param_82 = _e903;
let _e905 = slBend_f((&param_82));
param_83 = _e850;
param_84 = _e903;
param_85 = _e867;
let _e907 = slFront_f((&param_83), (&param_84), (&param_85), (&param_86));
let _e908 = param_86;
cell_2 = _e908;
let _e909 = (((_e902 * _e761) - _e905) - _e907);
local_25 = _e903;
local_26 = _e902;
if (_e909 < 0f) {
phi_6633_ = _e883;
phi_6632_ = _e909;
phi_6631_ = _e887;
phi_6630_ = _e902;
} else {
phi_6633_ = _e909;
phi_6632_ = _e885;
phi_6631_ = _e902;
phi_6630_ = _e889;
}
let _e912 = phi_6633_;
let _e914 = phi_6632_;
let _e916 = phi_6631_;
let _e918 = phi_6630_;
local_21 = _e912;
local_22 = _e914;
local_23 = _e916;
local_24 = _e918;
continue;
} else {
break;
}
continuing {
let _e1916 = local_21;
phi_6621_ = _e1916;
let _e1919 = local_22;
phi_6620_ = _e1919;
let _e1922 = local_23;
phi_6619_ = _e1922;
let _e1925 = local_24;
phi_6618_ = _e1925;
let _e1928 = local_25;
phi_6415_ = _e1928;
let _e1931 = local_26;
phi_6407_ = _e1931;
phi_6406_ = (_e895 + 1i);
}
}
let _e920 = rd_1[1u];
let _e923 = local;
phi_6419_ = _e846;
let _e1941 = local_27;
phi_6414_ = _e1941;
let _e1944 = local_28;
phi_6413_ = _e1944;
phi_6410_ = clamp((((_e923 * -(_e920)) - _e855) / _e731), 0f, 1f);
break;
}
param_87 = (_e850 + 1f);
param_88 = _e863;
param_89 = _e850;
let _e929 = slFront_f((&param_87), (&param_88), (&param_89), (&param_90));
if (_e866 < _e929) {
phi_6419_ = _e866;
phi_6414_ = _e863;
phi_6413_ = _e862;
phi_6410_ = -1f;
break;
}
} else {
let _e931 = max(_e761, 0.1f);
param_91 = _e843;
let _e932 = slBend_f((&param_91));
let _e935 = (((_e850 + _e932) / _e931) * _e764);
param_92 = _e850;
param_93 = _e935;
param_94 = (_e850 - 1f);
let _e937 = slFront_f((&param_92), (&param_93), (&param_94), (&param_95));
let _e938 = param_95;
cell_2 = _e938;
param_96 = _e935;
let _e939 = slBend_f((&param_96));
let _e941 = ((_e937 + _e939) / _e931);
let _e942 = rd_1[1u];
let _e945 = ((_e749 + (_e941 * _e942)) - _e854);
if (_e945 < 0f) {
phi_6419_ = _e846;
phi_6414_ = (_e941 * _e764);
phi_6413_ = _e941;
phi_6410_ = clamp((-(_e945) / _e731), 0f, 1f);
break;
}
}
local_20 = (_e850 + 1f);
continue;
} else {
break;
}
continuing {
let _e1912 = local_20;
phi_6402_ = _e1912;
phi_6401_ = (_e852 + 1i);
}
}
let _e954 = phi_6419_;
let _e956 = phi_6414_;
let _e958 = phi_6413_;
let _e960 = phi_6410_;
let _e961 = (_e960 >= 0f);
phi_6418_ = _e954;
if _e961 {
param_97 = _e956;
let _e963 = slBend_f((&param_97));
phi_6418_ = ((_e958 * _e761) - _e963);
}
let _e966 = phi_6418_;
let _e967 = vec2<f32>(_e956, _e966);
let _e968 = slPx;
let _e970 = ((_e968 * _e958) * 0.86956525f);
let _e972 = max((_e958 - 6f), 0f);
let _e976 = (1f - exp((_e972 * -0.017f)));
param_98 = _e757;
param_99 = _e958;
param_100 = _e956;
param_101 = _e966;
let _e977 = slEdge_f((&param_98), (&param_99), (&param_100), (&param_101));
let _e981 = ((_e846 - 11f) + (13f * (1f - _e806)));
param_102 = 0.5f;
param_103 = -0.5f;
param_104 = _e977;
let _e982 = slS_f((&param_102), (&param_103), (&param_104));
let _e987 = (_e806 * exp(((-(_e981) * _e981) * 0.15f)));
let _e988 = max(_e982, _e987);
let _e991 = given.uOwn[4i];
let _e998 = mix(mix(vec3<f32>(0.27f, 0.155f, 0.085f), vec3<f32>(0.06f, 0.06f, 0.065f), vec3(clamp(-(_e991), 0f, 1f))), vec3<f32>(0.36f, 0.11f, 0.055f), vec3(clamp(_e991, 0f, 1f)));
param_105 = (_e967 * 6f);
let _e1000 = noise_f((&param_105));
param_106 = (_e967 * 21f);
let _e1003 = noise_f((&param_106));
let _e1005 = ((_e1000 * 0.6f) + (_e1003 * 0.4f));
param_107 = (_e967 * 1.3f);
let _e1007 = noise_f((&param_107));
param_108 = 0.2f;
param_109 = 0.7f;
param_110 = (_e1007 + (0.4f * _e1005));
let _e1010 = slS_f((&param_108), (&param_109), (&param_110));
let _e1013 = (vec3<f32>(0.88f, 0.85f, 0.8f) * mix(vec3<f32>(0.75f, 0.66f, 0.56f), vec3<f32>(1f, 1f, 1f), vec3(_e1010)));
let _e1016 = given.uOwn[6i];
let _e1017 = (_e1016 > 0f);
phi_6445_ = _e998;
phi_6434_ = _e1013;
if _e1017 {
let _e1018 = clamp(_e1016, 0f, 1f);
phi_6445_ = (_e998 * mix(1f, 0.25f, _e1018));
phi_6434_ = (_e1013 * mix(1f, 0.05f, _e1018));
}
let _e1024 = phi_6445_;
let _e1026 = phi_6434_;
let _e1028 = local_1;
let _e1029 = (_e1028 + 64f);
let _e1037 = given.uBands[i32((_e1029 - (floor((_e1029 / 16f)) * 16f)))];
let _e1040 = given.uEnergy;
let _e1041 = (0.4f + _e1040);
let _e1043 = (0.75f + ((0.9f * _e1037) * _e1041));
let _e1044 = (_e1016 < 0f);
phi_6443_ = _e1026;
if _e1044 {
if _e961 {
let _e1046 = local_2;
let _e1049 = local_3;
param_111 = _e1049;
param_112 = _e956;
param_113 = (_e1046 - 1f);
let _e1050 = slFront_f((&param_111), (&param_112), (&param_113), (&param_114));
let _e1051 = param_114;
cell_2 = _e1051;
} else {
let _e1053 = local_4;
param_115 = _e1053;
param_116 = _e956;
param_117 = _e966;
let _e1054 = slIn_f((&param_115), (&param_116), (&param_117), (&param_118));
let _e1055 = param_118;
cell_2 = _e1055;
}
if _e961 {
}
let _e1057 = cell_2[0u];
let _e1059 = local_5;
param_119 = (vec2<f32>(_e1059, _e1057) + vec2<f32>(3.3f, 3.3f));
let _e1062 = hash21_f((&param_119));
param_120 = i32((_e1062 * 4.99f));
let _e1065 = slDye_f((&param_120));
dye = _e1065;
let _e1067 = dye[0u];
let _e1069 = dye[1u];
let _e1071 = dye[2u];
phi_6443_ = (_e1026 * mix(vec3<f32>(1f, 1f, 1f), (((_e1065 / vec3(max(max(_e1067, max(_e1069, _e1071)), 0.25f))) * 0.8f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((clamp(-(_e1016), 0f, 1f) * 0.95f))));
}
let _e1086 = phi_6443_;
if _e961 {
let _e1089 = local_6;
let _e1092 = vec2<f32>((_e956 * 17f), ((_e1089 * 1.7f) + _e960));
let _e1095 = local_7;
param_121 = vec2<f32>((_e956 * 4f), (_e1095 * 3.1f));
let _e1098 = noise_f((&param_121));
param_122 = _e1092;
let _e1100 = noise_f((&param_122));
param_123 = 0.2f;
param_124 = -0.15f;
param_125 = ((_e960 - (((_e1098 * 0.6f) + (_e1100 * 0.55f)) * 0.95f)) + 0.1f);
let _e1106 = slS_f((&param_123), (&param_124), (&param_125));
let _e1108 = cell_2[3u];
param_126 = _e1092;
param_127 = vec2<f32>(0.6f, 0f);
let _e1115 = slRise_f((&param_126), (&param_127));
let _e1124 = slSunC;
let _e1129 = slAmb;
param_128 = 1.02f;
param_129 = 0.8f;
param_130 = _e960;
let _e1135 = slS_f((&param_128), (&param_129), (&param_130));
let _e1139 = slSunC;
let _e1143 = slAmb;
param_131 = 1.3f;
param_132 = 0f;
param_133 = ((min(_e960, (1f - _e960)) * _e731) / _e970);
let _e1150 = slS_f((&param_131), (&param_132), (&param_133));
phi_6537_ = 0f;
phi_6496_ = mix((mix((_e1024 * (0.5f + (0.9f * _e1005))), _e1086, vec3(_e1106)) * (((((_e1124 * clamp((((0.36f + (0.9f * (_e1108 - 0.5f))) + (0.35f * (_e1005 - 0.5f))) + (0.45f * _e1115)), 0f, 1f)) * _e988) * mix(1f, _e1043, _e1106)) + ((_e1129 * mix(0.95f, 0.45f, _e960)) * mix(1f, _e1043, 0.6f))) * mix(0.35f, 1f, _e1135))), (_e1086 * ((((_e1139 * 0.5f) * _e988) * _e1043) + _e1143)), vec3((0.5f * _e1150)));
} else {
let _e1155 = local_8;
param_134 = _e1155;
param_135 = _e956;
param_136 = _e966;
let _e1156 = slIn_f((&param_134), (&param_135), (&param_136), (&param_137));
let _e1157 = param_137;
cell_2 = _e1157;
q_6 = vec2<f32>(0.060335398f, -0.035491407f);
let _e1159 = q_6[0u];
let _e1162 = q_6[1u];
let _e1165 = local_9;
param_138 = _e1165;
param_139 = (_e956 + _e1159);
param_140 = (_e966 + _e1162);
let _e1166 = slIn_f((&param_138), (&param_139), (&param_140), (&param_141));
let _e1167 = cell_2;
let _e1171 = local_10;
param_142 = ((_e1167.xx * 0.713f) + vec2((_e1171 * 1.37f)));
let _e1175 = hash21_f((&param_142));
let _e1177 = cell_2[0u];
let _e1179 = local_11;
param_143 = (vec2<f32>(_e1179, _e1177) + vec2<f32>(3.3f, 3.3f));
let _e1182 = hash21_f((&param_143));
let _e1184 = i32((_e1182 * 4.99f));
param_144 = (_e967 * 9f);
let _e1186 = slN_f((&param_144));
param_145 = ((_e967 + vec2<f32>(0.03620124f, -0.021294845f)) * 9f);
let _e1189 = slN_f((&param_145));
let _e1192 = (_e1156 + (0.07f * (_e1186 - 0.75f)));
param_146 = _e1184;
let _e1196 = slBrine_f((&param_146));
let _e1198 = cell_2[1u];
let _e1202 = local_12;
param_147 = vec2<f32>((0.9f - (_e1198 * 0.071428575f)), (0.88f - (_e1202 * 0.071428575f)));
param_148 = _e1196;
let _e1206 = slHeard_f((&param_147), (&param_148));
let _e1207 = param_148;
param_149 = 0.3f;
param_150 = 0.6f;
param_151 = _e1175;
let _e1208 = slS_f((&param_149), (&param_150), (&param_151));
param_152 = _e1184;
let _e1213 = slKind_f((&param_152));
let _e1217 = given.uDrone;
param_153 = 1f;
param_154 = 6f;
let _e1220 = local_13;
param_155 = _e1220;
let _e1221 = slS_f((&param_153), (&param_154), (&param_155));
let _e1226 = given.uOwn[1i];
let _e1229 = clamp(((((_e1208 + ((0.9f * _e1206) * step(0.12f, _e1182))) + (0.3f * _e1213)) + ((0.6f * _e1217) * _e1221)) + (1.4f * _e1226)), 0f, 1f);
param_156 = (_e967 * 4f);
let _e1231 = noise_f((&param_156));
let _e1238 = clamp(_e1226, 0f, 1f);
let _e1246 = ((((_e1192 - 0.12f) + (0.07f * _e1238)) - (0.5f * (1f - _e1229))) + (((0.12f * (_e1231 - 0.5f)) + (0.05f * (_e1005 - 0.5f))) * (1.5f - _e1229)));
param_157 = (-0.02f - _e970);
param_158 = (0.02f + _e970);
param_159 = _e1246;
let _e1249 = slS_f((&param_157), (&param_158), (&param_159));
param_160 = 0.02f;
param_161 = 0.2f;
param_162 = _e1229;
let _e1250 = slS_f((&param_160), (&param_161), (&param_162));
param_163 = (_e1166 + (0.07f * (_e1189 - 0.75f)));
let _e1252 = slLip_f((&param_163));
param_164 = _e1192;
let _e1253 = slLip_f((&param_164));
param_165 = 0.06f;
param_166 = 0.015f;
param_167 = _e970;
let _e1257 = slS_f((&param_165), (&param_166), (&param_167));
let _e1259 = ((_e1252 - _e1253) + ((0.022f * (_e1189 - _e1186)) * _e1257));
let _e1261 = slSun[1u];
param_168 = 0.35f;
param_169 = 0f;
param_170 = (_e1246 + 0.3f);
let _e1267 = slS_f((&param_168), (&param_169), (&param_170));
param_171 = -0.3f;
param_172 = 0.1f;
param_173 = _e1246;
let _e1269 = slS_f((&param_171), (&param_172), (&param_173));
let _e1276 = cell_2[0u];
let _e1279 = local_14;
param_174 = vec2<f32>((_e1276 * 3.1f), _e1279);
let _e1281 = hash21_f((&param_174));
let _e1284 = (step(0.95f, _e1281) * (1f - _e1238));
let _e1291 = ((_e1249 * _e1250) * (1f - _e1284));
let _e1292 = slSunC;
let _e1296 = slAmb;
let _e1302 = (mix((_e1086 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.66f, 0.5f), vec3((((0.8f * _e1267) * _e1269) * step(_e1246, 0.1f))))), (_e1024 * (0.7f + (0.6f * _e1005))), vec3(_e1284)) * ((((_e1292 * clamp(((_e1261 * 1.25f) - (_e1259 * 8f)), 0f, 1f)) * _e988) * _e1043) + (_e1296 * (1f - (2f * max(_e1259, 0f))))));
param_175 = 0f;
param_176 = 0.35f;
param_177 = _e1246;
let _e1303 = slS_f((&param_175), (&param_176), (&param_177));
let _e1308 = slSunC;
let _e1311 = slAmb;
let _e1316 = (_e1184 == 4i);
if _e1316 {
let _e1318 = given.uHits;
phi_6452_ = _e1318;
} else {
phi_6452_ = 0f;
}
let _e1320 = phi_6452_;
let _e1323 = rd_1[0u];
let _e1327 = rd_1[1u];
let _e1330 = vec3<f32>((_e1323 + (0.08f * (_e1175 - 0.5f))), (0.02f - _e1327), 1f);
rf = _e1330;
let _e1332 = rf[1u];
param_178 = 0.5f;
param_179 = 0.95f;
param_180 = _e1175;
let _e1335 = slS_f((&param_178), (&param_179), (&param_180));
let _e1344 = (((0.16f + (0.6f * _e1335)) + (0.5f * pow((1f - clamp((_e1332 / length(_e1330)), 0f, 1f)), 3f))) + (0.35f * _e1238));
phi_6464_ = _e1344;
if _e1044 {
phi_6464_ = (_e1344 * (1f - (0.6f * clamp(-(_e1016), 0f, 1f))));
}
let _e1351 = phi_6464_;
let _e1352 = (_e956 * 3f);
param_181 = vec2<f32>(_e1352, (_e966 * 8f));
param_182 = 0.2f;
let _e1355 = slRun_f((&param_181), (&param_182));
param_183 = (_e1330 + vec3<f32>(0f, (0.015f * (_e1355 - 0.5f)), 0f));
let _e1360 = slSky_f((&param_183));
let _e1362 = local_15;
param_184 = (_e1362 + 1f);
param_185 = (_e956 + (_e764 * 0.3f));
param_186 = _e966;
let _e1366 = slFront_f((&param_184), (&param_185), (&param_186), (&param_187));
let _e1369 = rd_1[1u];
param_188 = 0.02f;
param_189 = -0.02f;
param_190 = (((-((_e1366 - _e966)) * _e1369) / max(_e761, 0.05f)) - (_e730 * 0.23399998f));
let _e1375 = slS_f((&param_188), (&param_189), (&param_190));
let _e1378 = given.uKind[1i];
let _e1381 = given.uPad;
let _e1386 = slAmb;
let _e1387 = slSunC;
let _e1400 = slSunC;
let _e1402 = given.uKeys;
param_191 = vec2<f32>((_e956 * 9f), (_e966 * 30f));
param_192 = 1f;
let _e1408 = slRun_f((&param_191), (&param_192));
param_193 = 0.75f;
param_194 = 0.95f;
param_195 = _e1408;
let _e1409 = slS_f((&param_193), (&param_194), (&param_195));
param_196 = 0f;
param_197 = 0.1f;
param_198 = _e1246;
let _e1412 = slS_f((&param_196), (&param_197), (&param_198));
let _e1414 = ((mix(((mix((_e1207 + vec3<f32>(0.08f, 0.08f, 0.08f)), (_e1207 * 0.55f), vec3(_e1303)) * (((_e1308 * 0.5f) * _e988) + _e1311)) * ((0.6f + (0.6f * _e1206)) + _e1320)), mix((_e1360 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + _e1378), vec3((0.9f * _e1381)))), (((_e1024 * (_e1386 + ((_e1387 * 0.3f) * _e988))) * 1.3f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3((_e1375 * 0.8f))), vec3(clamp(_e1351, 0f, 1f))) + (((_e1400 * _e1402) * 0.5f) * _e1409)) * mix(0.6f, 1f, _e1412));
phi_6473_ = _e1414;
phi_6472_ = _e1302;
if _e1017 {
param_199 = _e1184;
let _e1415 = slDye_f((&param_199));
param_200 = 0.4f;
param_201 = 0.62f;
param_202 = _e1175;
let _e1416 = slS_f((&param_200), (&param_201), (&param_202));
param_203 = _e1184;
let _e1419 = slKind_f((&param_203));
if _e1316 {
let _e1426 = given.uHits;
phi_6465_ = _e1426;
} else {
phi_6465_ = 0f;
}
let _e1428 = phi_6465_;
param_204 = 0.5f;
param_205 = 0f;
param_206 = _e1246;
let _e1431 = slS_f((&param_204), (&param_205), (&param_206));
param_207 = vec2<f32>(_e1352, (_e966 * 5f));
param_208 = 0.25f;
let _e1436 = slRun_f((&param_207), (&param_208));
let _e1440 = (((_e1415 * mix(0.12f, 0.85f, _e1416)) * (((0.1f + ((0.7f * _e1419) * _e1041)) + (0.5f * _e1206)) + _e1428)) * ((0.5f + (0.7f * _e1431)) + (0.35f * (_e1436 - 0.5f))));
let _e1441 = clamp(_e1016, 0f, 1f);
param_209 = -0.14f;
param_210 = 0.02f;
param_211 = _e1246;
let _e1447 = slS_f((&param_209), (&param_210), (&param_211));
phi_6473_ = (_e1414 + (_e1440 * (_e1441 * 1.5f)));
phi_6472_ = (_e1302 + ((((_e1440 * _e1441) * 0.18f) * _e1447) * _e1229));
}
let _e1452 = phi_6473_;
let _e1454 = phi_6472_;
let _e1457 = (_e967 * 30f);
param_212 = floor(_e1457);
let _e1459 = hash21_f((&param_212));
param_213 = 0.35f;
param_214 = 0f;
param_215 = length((fract(_e1457) - vec2<f32>(0.5f, 0.5f)));
let _e1463 = slS_f((&param_213), (&param_214), (&param_215));
param_216 = 0.035f;
param_217 = 0.012f;
param_218 = _e970;
let _e1466 = slS_f((&param_216), (&param_217), (&param_218));
let _e1469 = given.uTime;
let _e1477 = slSunC;
let _e1479 = (1f - _e1291);
let _e1482 = given.uTexture;
param_219 = 0.4f;
param_220 = 0.7f;
param_221 = _e1005;
let _e1492 = slS_f((&param_219), (&param_220), (&param_221));
phi_6537_ = _e1291;
phi_6496_ = ((mix(_e1454, _e1452, vec3(_e1291)) + ((((_e1477 * (((_e1463 * step(0.9f, _e1459)) * _e1466) * (0.5f + (0.5f * sin(((_e1469 * 1.3f) + (_e1459 * 900f))))))) * _e1479) * (0.15f + (1.5f * _e1482))) * (0.3f + (0.7f * _e988)))) * (1f + (((0.35f * _e1482) * _e1479) * _e1492)));
}
let _e1497 = phi_6537_;
let _e1499 = phi_6496_;
phi_6510_ = _e1499;
if (_e1017 && _e961) {
let _e1503 = local_16;
param_222 = vec2<f32>((_e956 * 3.1f), (_e1503 * 2.7f));
let _e1506 = noise_f((&param_222));
let _e1510 = local_17;
param_223 = (floor((_e956 * 0.6f)) + (_e1510 * 3f));
let _e1513 = hash11_f((&param_223));
let _e1515 = i32((_e1513 * 4.99f));
param_224 = _e1515;
let _e1517 = slDye_f((&param_224));
param_225 = _e1515;
let _e1519 = slKind_f((&param_225));
param_226 = 0.6f;
param_227 = 0.8f;
param_228 = _e1506;
let _e1523 = slS_f((&param_226), (&param_227), (&param_228));
param_229 = 1f;
param_230 = 0f;
param_231 = _e960;
let _e1525 = slS_f((&param_229), (&param_230), (&param_231));
param_232 = vec2<f32>((_e956 * 22f), ((_e966 - (_e731 * _e960)) * 4f));
param_233 = 0.5f;
let _e1532 = slRun_f((&param_232), (&param_233));
phi_6510_ = (_e1499 + (((((_e1517 * clamp(_e1016, 0f, 1f)) * (0.08f + (0.7f * _e1519))) * _e1523) * _e1525) * (0.5f + (0.7f * _e1532))));
}
let _e1538 = phi_6510_;
param_234 = -4f;
param_235 = -2f;
param_236 = _e966;
let _e1547 = slS_f((&param_234), (&param_235), (&param_236));
param_237 = 12f;
param_238 = 9f;
param_239 = _e966;
let _e1548 = slS_f((&param_237), (&param_238), (&param_239));
if _e961 {
param_240 = (0.06f + _e970);
param_241 = 0.03f;
param_242 = abs((_e956 - ((3.2f + (0.45f * _e966)) + (0.7f * sin((_e966 * 1.1f))))));
let _e1551 = slS_f((&param_240), (&param_241), (&param_242));
param_243 = vec2<f32>((_e956 * 30f), ((_e966 - (_e731 * _e960)) * 5f));
param_244 = 1f;
let _e1558 = slRun_f((&param_243), (&param_244));
phi_6500_ = (((_e1547 * _e1548) * _e1551) * (0.6f + (0.4f * _e1558)));
} else {
phi_6500_ = 0f;
}
let _e1563 = phi_6500_;
let _e1568 = given.uTime;
let _e1572 = (((_e966 - (_e960 * 0.6f)) - 9f) + (11f * fract((_e1568 * 0.035f))));
let _e1575 = given.uHits;
let _e1576 = (1f - _e1575);
let _e1578 = ((_e966 - 2.4f) + (4f * _e1576));
let _e1579 = slSunC;
let _e1583 = slAmb;
let _e1584 = ((_e1579 * (0.25f + (0.6f * _e988))) + _e1583);
phi_6507_ = _e1584;
if (_e1016 != 0f) {
if _e1017 {
param_245 = 3i;
let _e1586 = slDye_f((&param_245));
phi_6506_ = (_e1586 * 1.6f);
} else {
param_246 = 3i;
let _e1588 = slDye_f((&param_246));
param_247 = 0i;
let _e1589 = slDye_f((&param_247));
param_248 = vec2<f32>((_e966 * 0.7f), 3f);
let _e1592 = noise_f((&param_248));
phi_6506_ = (mix(_e1588, _e1589, vec3(_e1592)) * _e1584);
}
let _e1597 = phi_6506_;
phi_6507_ = mix(_e1584, _e1597, vec3((0.85f * abs(_e1016))));
}
let _e1603 = phi_6507_;
let _e1606 = given.uPhrase;
let _e1623 = (_e1538 + ((_e1603 * _e1563) * (((0.04f + (1.2f * _e1606)) + (0.5f * exp(((-(_e1572) * _e1572) * 3f)))) + ((2f * _e1575) * exp(((-(_e1578) * _e1578) * 1.6f))))));
phi_2973_ = _e961;
if _e961 {
let _e1626 = given.uOwn[1i];
phi_2973_ = (_e1626 > 0f);
}
let _e1629 = phi_2973_;
phi_6543_ = _e1623;
if _e1629 {
let _e1633 = given.uOwn[1i];
let _e1637 = local_18;
param_249 = vec2<f32>((_e956 * 2.4f), ((_e1637 * 3.1f) + 7f));
let _e1641 = noise_f((&param_249));
param_250 = 0.45f;
param_251 = 0.6f;
param_252 = _e1641;
let _e1642 = slS_f((&param_250), (&param_251), (&param_252));
param_253 = vec2<f32>((_e956 * 26f), ((_e966 - (_e731 * _e960)) * 5f));
param_254 = 1f;
let _e1649 = slRun_f((&param_253), (&param_254));
phi_6543_ = (_e1623 + ((((_e1603 * 0.55f) * _e1633) * _e1642) * (0.35f + (0.65f * _e1649))));
}
let _e1655 = phi_6543_;
let _e1660 = length(vec2<f32>((_e956 - 4.4f), ((_e966 - 2.15f) * 1.2f)));
let _e1662 = (_e1660 - (0.75f * _e1576));
let _e1666 = local_19;
let _e1688 = slPx;
let _e1697 = slSunC;
let _e1700 = slAmb;
param_255 = 0.2f;
param_256 = 0.55f;
param_257 = ((((_e1688 * 0.86956525f) * _e749) * (abs(_e761) + 0.35f)) / (_e768 * _e768));
let _e1703 = slS_f((&param_255), (&param_256), (&param_257));
let _e1705 = mix((_e1655 + ((((_e1603 * _e1575) * _e1497) * step(abs((_e1666 - 2f)), 0.5f)) * ((0.5f * exp(((-(_e1660) * _e1660) * 1.5f))) + (exp(((-(_e1662) * _e1662) * 90f)) * (0.6f + (0.6f * cos((_e1662 * 60f)))))))), (mix(_e1024, vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(0.45f, 0.45f, 0.45f)) * (((_e1697 * 0.45f) * _e988) + _e1700)), vec3(_e1703));
param_258 = vec2<f32>((_e843 * 0.6f), (_e846 * 0.4f));
let _e1714 = noise_f((&param_258));
let _e1716 = ((11.5f + (3.4f * sin(((_e843 * 0.19f) + 1.6f)))) + (2f * _e1714));
param_259 = _e1716;
param_260 = (_e1716 + 1.2f);
param_261 = _e846;
let _e1718 = slS_f((&param_259), (&param_260), (&param_261));
phi_6578_ = _e988;
phi_6577_ = _e1705;
if (_e1718 > 0f) {
param_262 = _e757;
param_263 = _e842;
param_264 = _e843;
param_265 = _e846;
let _e1720 = slEdge_f((&param_262), (&param_263), (&param_264), (&param_265));
param_266 = 0.5f;
param_267 = -0.5f;
param_268 = _e1720;
let _e1721 = slS_f((&param_266), (&param_267), (&param_268));
let _e1723 = mix(_e988, max(_e1721, _e987), _e1718);
let _e1726 = vec2<f32>((_e843 * 0.9f), (_e846 * 1.4f));
param_269 = _e1726;
let _e1727 = slN_f((&param_269));
param_270 = (_e1726 + vec2<f32>(0.25f, -0.17f));
let _e1729 = slN_f((&param_270));
let _e1732 = slSunC;
let _e1733 = (0.9f * (_e1727 - _e1729));
let _e1738 = slAmb;
param_271 = 0.85f;
param_272 = 1.2f;
param_273 = _e1727;
let _e1743 = slS_f((&param_271), (&param_272), (&param_273));
let _e1746 = slAmb;
phi_6578_ = _e1723;
phi_6577_ = mix(_e1705, mix((((_e1024 * 1.15f) * (((_e1732 * clamp((0.42f + _e1733), 0f, 1f)) * _e1723) + (_e1738 * (1f + _e1733)))) * mix(1f, 0.45f, _e1743)), mix(_e1746, _e784, vec3((0.3f + (0.7f * _e1723)))), vec3((_e976 * 0.6f))), vec3(_e1718));
}
let _e1757 = phi_6578_;
let _e1759 = phi_6577_;
let _e1763 = rd_1[1u];
let _e1766 = (((_e749 - (_e730 * 0.78f)) - 0.06f) / max(-(_e1763), 0.02f));
let _e1767 = slPx;
let _e1768 = (_e1767 * _e1766);
let _e1769 = (_e1768 * 0.86956525f);
let _e1770 = (_e1766 * _e764);
param_274 = _e1770;
let _e1772 = slBend_f((&param_274));
let _e1774 = vec2<f32>(_e1770, ((_e1766 * _e761) - _e1772));
param_275 = (_e1774 + vec2<f32>(-3.3000002f, -3.21f));
let _e1778 = slRake_f((&param_275));
param_276 = (0.04f + _e1769);
param_277 = -0.02f;
param_278 = _e1778;
let _e1779 = slS_f((&param_276), (&param_277), (&param_278));
let _e1783 = slSunC;
let _e1786 = slAmb;
param_279 = (_e1774 - vec2<f32>(3.4f, 3.15f));
let _e1790 = slRake_f((&param_279));
param_280 = _e1769;
param_281 = (_e1768 * -0.86956525f);
param_282 = _e1790;
let _e1791 = slS_f((&param_280), (&param_281), (&param_282));
let _e1794 = slAmb;
param_283 = 34f;
param_284 = 60f;
param_285 = _e958;
let _e1802 = slS_f((&param_283), (&param_284), (&param_285));
let _e1805 = slPx;
param_286 = 0f;
param_287 = (2f * _e1805);
param_288 = (_e768 - _e829);
let _e1808 = slS_f((&param_286), (&param_287), (&param_288));
let _e1810 = mix(_e822, mix(mix(mix((_e1759 * (1f - (0.45f * _e1779))), (vec3<f32>(0.3f, 0.17f, 0.08f) * (((_e1783 * 0.6f) * _e1757) + _e1786)), vec3(_e1791)), mix((_e1794 * vec3<f32>(1.1f, 1.2f, 1.35f)), _e784, vec3((0.3f + (0.7f * _e1757)))), vec3(_e976)), _e814, vec3(_e1802)), vec3(_e1808));
let _e1814 = (7f + (0.4f * sin((_e1568 * 0.03f))));
param_289 = _e1814;
let _e1815 = slBend_f((&param_289));
let _e1816 = (7.75f + _e1815);
let _e1825 = vec3<f32>(((_e1816 * 0.733f) - (_e1814 * 0.68f)), ((_e730 * 2.08f) - _e749), ((_e1816 * 0.68f) + (_e1814 * 0.733f)));
at = _e1825;
let _e1826 = (*p_3);
let _e1832 = at[2u];
let _e1836 = at[2u];
let _e1837 = (((_e1826 - vec2<f32>(0f, _e735)) - ((_e1825.xy * 1.15f) / vec2(_e1832))) * _e1836);
let _e1839 = (_e1837 * vec2<f32>(2.415459f, 2.415459f));
fq = _e1839;
let _e1840 = slPx;
let _e1841 = at[2u];
let _e1842 = (_e1840 * _e1841);
let _e1844 = (_e1842 * 2.415459f);
let _e1849 = fq[0u];
let _e1851 = (abs(_e1849) < 2.2f);
phi_3402_ = _e1851;
if _e1851 {
let _e1853 = fq[1u];
phi_3402_ = (abs((_e1853 - 0.8f)) < 1.2f);
}
let _e1858 = phi_3402_;
phi_6617_ = _e1810;
if _e1858 {
param_290 = _e1839;
param_291 = vec2<f32>(-0.12f, 0f);
param_292 = vec2<f32>(0f, 0.8f);
let _e1859 = slSeg_f((&param_290), (&param_291), (&param_292));
param_293 = _e1839;
param_294 = vec2<f32>(0.16f, 0f);
param_295 = vec2<f32>(0.03f, 0.8f);
let _e1860 = slSeg_f((&param_293), (&param_294), (&param_295));
param_296 = _e1839;
param_297 = vec2<f32>(0f, 0.85f);
param_298 = vec2<f32>(-0.16f, 1.3f);
let _e1863 = slSeg_f((&param_296), (&param_297), (&param_298));
param_299 = _e1839;
param_300 = vec2<f32>(-0.5f, 1.7f);
param_301 = vec2<f32>(-0.03f, 1.74f);
let _e1870 = slSeg_f((&param_299), (&param_300), (&param_301));
param_302 = _e1839;
param_303 = vec2<f32>(0f, 1.15f);
param_304 = vec2<f32>(-1.7f, (0.1f + (0.1f * sin((_e1568 * 0.4f)))));
let _e1874 = slSeg_f((&param_302), (&param_303), (&param_304));
let _e1876 = slAmb;
let _e1877 = slSunC;
let _e1880 = (_e1842 * -2.415459f);
param_305 = _e1844;
param_306 = _e1880;
param_307 = (_e1874 - 0.035f);
let _e1881 = slS_f((&param_305), (&param_306), (&param_307));
param_308 = 0.9f;
param_309 = 0.8f;
let _e1885 = fq[1u];
param_310 = _e1885;
let _e1886 = slS_f((&param_308), (&param_309), (&param_310));
let _e1889 = slAmb;
let _e1890 = slSunC;
param_311 = 0.1f;
param_312 = -0.25f;
let _e1891 = fq[0u];
param_313 = _e1891;
let _e1892 = slS_f((&param_311), (&param_312), (&param_313));
param_314 = _e1844;
param_315 = _e1880;
param_316 = min(min((min(_e1859, _e1860) - 0.09f), (_e1863 - 0.18f)), (length((_e1839 - vec2<f32>(-0.26f, 1.62f))) - 0.14f));
let _e1896 = slS_f((&param_314), (&param_315), (&param_316));
let _e1899 = slAmb;
let _e1900 = slSunC;
param_317 = _e1844;
param_318 = _e1880;
param_319 = (_e1870 - 0.045f);
let _e1904 = slS_f((&param_317), (&param_318), (&param_319));
phi_6617_ = mix(mix(mix(_e1810, (vec3<f32>(0.12f, 0.07f, 0.05f) * (_e1876 + _e1877)), vec3(_e1881)), (mix(vec3<f32>(0.34f, 0.05f, 0.035f), vec3<f32>(0.03f, 0.035f, 0.06f), vec3(_e1886)) * (_e1889 + (_e1890 * _e1892))), vec3(_e1896)), (vec3<f32>(0.5f, 0.36f, 0.2f) * (_e1899 + (_e1900 * 0.6f))), vec3(_e1904));
}
let _e1908 = phi_6617_;
param_320 = _e1908;
let _e1909 = slShown_f((&param_320));
return _e1909;
}
fn slBarrow_f(q_7: ptr<function, vec2<f32>>, stride: ptr<function, f32>) -> f32 {
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: vec2<f32>;
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: vec2<f32>;
var param_329: vec2<f32>;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
let _e469 = (*stride);
let _e473 = (*q_7);
param_321 = _e473;
param_322 = vec2<f32>(0f, 0.85f);
param_323 = vec2<f32>(((0.16f * _e469) - 0.03f), 0.05f);
let _e474 = slSeg_f((&param_321), (&param_322), (&param_323));
let _e476 = (*stride);
let _e480 = (*q_7);
param_324 = _e480;
param_325 = vec2<f32>(0f, 0.85f);
param_326 = vec2<f32>(((-0.16f * _e476) - 0.06f), 0.05f);
let _e481 = slSeg_f((&param_324), (&param_325), (&param_326));
let _e484 = (*q_7);
param_327 = _e484;
param_328 = vec2<f32>(0f, 0.9f);
param_329 = vec2<f32>(0.1f, 1.35f);
let _e485 = slSeg_f((&param_327), (&param_328), (&param_329));
let _e488 = (*q_7);
let _e493 = (*q_7);
param_330 = _e493;
param_331 = vec2<f32>(0.12f, 1.33f);
param_332 = vec2<f32>(0.5f, 0.82f);
let _e494 = slSeg_f((&param_330), (&param_331), (&param_332));
let _e497 = (*q_7);
param_333 = _e497;
param_334 = vec2<f32>(0.4f, 0.8f);
param_335 = vec2<f32>(1.5f, 0.35f);
let _e498 = slSeg_f((&param_333), (&param_334), (&param_335));
let _e501 = (*q_7);
let _e506 = (*q_7);
param_336 = _e506;
param_337 = vec2<f32>(0.85f, 0.75f);
param_338 = vec2<f32>(1.45f, 0.75f);
let _e507 = slSeg_f((&param_336), (&param_337), (&param_338));
let _e510 = (*q_7)[0u];
let _e518 = (*q_7)[1u];
return min(min(min(min(min(min(min((_e474 - 0.08f), (_e481 - 0.08f)), (_e485 - 0.17f)), (length((_e488 - vec2<f32>(0.17f, 1.64f))) - 0.13f)), (_e494 - 0.055f)), (_e498 - 0.035f)), (length((_e501 - vec2<f32>(1.55f, 0.22f))) - 0.2f)), ((_e507 - 0.04f) - ((0.22f * clamp((1f - (abs((_e510 - 1.15f)) * 1.6f)), 0f, 1f)) * step(0.7f, _e518))));
}
fn slHeap_f(x_1: ptr<function, f32>, y: ptr<function, f32>, seed: ptr<function, f32>, fine: ptr<function, f32>) -> vec3<f32> {
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: vec2<f32>;
var param_344: vec2<f32>;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: i32;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: i32;
var param_352: i32;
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
var phi_6634_: f32;
var phi_6635_: vec3<f32>;
var phi_6636_: vec3<f32>;
let _e482 = (*x_1);
let _e484 = asin(clamp(_e482, -1f, 1f));
let _e486 = (*seed);
let _e488 = (*y);
let _e492 = vec2<f32>(((_e484 * 4f) + _e486), ((_e488 * 4f) - abs(_e484)));
param_339 = _e492;
param_340 = vec2<f32>(0.22f, 0.05f);
let _e493 = slRise_f((&param_339), (&param_340));
param_341 = (_e492 * 3.1f);
param_342 = vec2<f32>(0.396f, 0.089999996f);
let _e496 = slRise_f((&param_341), (&param_342));
let _e498 = (-(_e493) - (0.5f * _e496));
let _e499 = (*fine);
phi_6634_ = _e498;
if (_e499 > 0f) {
let _e502 = (*y);
let _e505 = (*y);
let _e507 = (*seed);
let _e511 = (*fine);
param_343 = (vec2<f32>(((_e484 * 30f) + (_e502 * 9f)), ((_e505 * 42f) + (_e507 * 9f))) * 1.4f);
param_344 = vec2<f32>(0.7f, 0.4f);
let _e514 = slRise_f((&param_343), (&param_344));
phi_6634_ = (_e498 - ((_e511 * 0.9f) * _e514));
}
let _e518 = phi_6634_;
let _e519 = (*x_1);
let _e521 = (*x_1);
let _e522 = (*x_1);
param_345 = -0.02f;
param_346 = 0.8f;
param_347 = ((((_e519 * 0.85f) - (sqrt(max((1f - (_e521 * _e522)), 0f)) * 0.16f)) + 0.1f) + (0.3f * _e518));
let _e532 = slS_f((&param_345), (&param_346), (&param_347));
let _e533 = slSunC;
let _e536 = (0.4f * _e518);
let _e539 = slAmb;
let _e541 = (*y);
let _e549 = given.uOwn[4i];
let _e557 = (((((_e533 * vec3<f32>(0.9f, 0.84f, 0.78f)) * _e532) * (1f + _e536)) + ((_e539 * vec3<f32>(0.5f, 0.68f, 0.88f)) * ((0.6f + (0.35f * _e541)) + _e536))) * mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.75f, 0.92f, 0.86f), vec3(clamp(-(_e549), 0f, 1f))), vec3<f32>(1f, 0.72f, 0.68f), vec3(clamp(_e549, 0f, 1f))));
let _e558 = (*seed);
let _e563 = i32((fract(((_e558 * 0.96f) + 0.1f)) * 4.99f));
let _e566 = given.uOwn[6i];
phi_6635_ = _e557;
if (_e566 < 0f) {
param_348 = _e563;
let _e568 = slDye_f((&param_348));
phi_6635_ = (_e557 * mix(vec3<f32>(1f, 1f, 1f), ((_e568 * 1.15f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(clamp(-(_e566), 0f, 1f))));
}
let _e577 = phi_6635_;
phi_6636_ = _e577;
if (_e566 > 0f) {
let _e580 = (*seed);
let _e583 = (*y);
let _e586 = given.uTime;
param_349 = vec2<f32>(((_e484 * 2.2f) + (_e580 * 5f)), ((_e583 * 5f) - (_e586 * 0.02f)));
let _e590 = noise_f((&param_349));
let _e593 = (*seed);
let _e595 = (*y);
param_350 = vec2<f32>(((_e484 * 7f) + _e593), (_e595 * 15f));
let _e598 = noise_f((&param_350));
let _e602 = abs((((_e590 * 0.65f) + (0.35f * _e598)) - 0.5f));
let _e603 = clamp(_e566, 0f, 1f);
param_351 = _e563;
let _e606 = slDye_f((&param_351));
param_352 = _e563;
let _e608 = slKind_f((&param_352));
let _e611 = given.uEnergy;
param_353 = 0.05f;
param_354 = 0f;
param_355 = _e602;
let _e616 = slS_f((&param_353), (&param_354), (&param_355));
param_356 = 1f;
param_357 = 0.2f;
let _e617 = (*y);
param_358 = _e617;
let _e618 = slS_f((&param_356), (&param_357), (&param_358));
param_359 = 0.2f;
param_360 = 0f;
param_361 = _e602;
let _e620 = slS_f((&param_359), (&param_360), (&param_361));
param_362 = 0.6f;
param_363 = 0f;
let _e622 = (*y);
param_364 = _e622;
let _e623 = slS_f((&param_362), (&param_363), (&param_364));
phi_6636_ = ((_e577 * mix(1f, 0.07f, _e603)) + (((_e606 * _e603) * (0.3f + ((1.5f * _e608) * (0.4f + _e611)))) * ((_e616 * _e618) + ((0.25f * _e620) * _e623))));
}
let _e629 = phi_6636_;
let _e630 = (*y);
param_365 = 0f;
param_366 = 0.14f;
param_367 = (_e630 + (0.1f * _e518));
let _e633 = slS_f((&param_365), (&param_366), (&param_367));
return (_e629 * mix(0.6f, 1f, _e633));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e450 = (*a_3);
let _e451 = cos(_e450);
let _e452 = (*a_3);
let _e453 = sin(_e452);
return mat2x2<f32>(vec2<f32>(_e451, -(_e453)), vec2<f32>(_e453, _e451));
}
fn slCone_f(q_8: ptr<function, vec2<f32>>, R: ptr<function, f32>, Hc: ptr<function, f32>, sink: ptr<function, f32>, seed_1: ptr<function, f32>) -> vec2<f32> {
let _e455 = (*q_8)[1u];
let _e456 = (*Hc);
let _e458 = clamp((_e455 / _e456), 0f, 1f);
let _e459 = (1f - _e458);
let _e460 = (*q_8)[1u];
let _e461 = (*R);
let _e464 = (*seed_1);
let _e469 = (*q_8)[0u];
let _e470 = (*R);
let _e473 = (*seed_1);
let _e478 = (*q_8)[1u];
let _e479 = (*R);
let _e482 = (*seed_1);
let _e488 = (*R);
let _e496 = (1f + (0.035f * ((sin((((_e460 / _e461) * 9f) + (_e464 * 3f))) * sin((((_e469 / _e470) * 7f) + (_e473 * 1.7f)))) + (0.6f * sin((((_e478 / _e479) * 41f) + (_e482 * 3f)))))));
let _e497 = ((_e488 * sqrt(((_e459 * _e459) + ((0.09f * _e459) * _e458)))) * _e496);
let _e498 = (*q_8)[0u];
let _e499 = (*q_8)[1u];
let _e501 = (*sink);
let _e506 = (*R);
let _e509 = (*q_8)[0u];
let _e513 = (*q_8)[1u];
let _e514 = (*Hc);
return vec2<f32>(max(max(((abs(_e509) - _e497) * 0.75f), (_e513 - _e514)), (length(vec2<f32>(_e498, (min(_e499, 0f) / max(_e501, 0.03f)))) - (_e506 * _e496))), _e497);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_368: vec2<f32>;
var param_369: vec2<f32>;
let _e452 = (*p_4);
param_368 = _e452;
let _e453 = hash21_f((&param_368));
let _e454 = (*p_4);
param_369 = ((_e454 + vec2(_e453)) + vec2<f32>(17.3f, 17.3f));
let _e458 = hash21_f((&param_369));
return vec2<f32>(_e453, _e458);
}
fn slCones_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var g: vec2<f32>;
var param_370: vec2<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: vec3<f32>;
var param_376: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var hit: vec4<f32>;
var mir: vec4<f32>;
var h_1: vec2<f32>;
var param_381: vec2<f32>;
var q_9: vec2<f32>;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var m_1: vec2<f32>;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: vec2<f32>;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec2<f32>;
var br_1: vec3<f32>;
var param_407: i32;
var param_408: i32;
var param_409: i32;
var param_410: vec2<f32>;
var param_411: vec3<f32>;
var param_412: vec2<f32>;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: vec2<f32>;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var id: vec2<f32>;
var h_2: vec2<f32>;
var param_432: vec2<f32>;
var mid: vec2<f32>;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var w: vec2<f32>;
var param_436: f32;
var v_1: vec2<f32>;
var s_4: vec2<f32>;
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
var param_448: vec2<f32>;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var mq: vec2<f32>;
var sq: vec2<f32>;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var bq: vec2<f32>;
var param_463: vec2<f32>;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: vec3<f32>;
var phi_6639_: f32;
var phi_6640_: f32;
var phi_6669_: f32;
var phi_6651_: f32;
var phi_6642_: f32;
var phi_6641_: i32;
var phi_6643_: f32;
var phi_6652_: f32;
var phi_6648_: f32;
var phi_6647_: f32;
var phi_6646_: f32;
var phi_6840_: f32;
var phi_4483_: bool;
var phi_6663_: f32;
var phi_6837_: f32;
var phi_6836_: f32;
var phi_6846_: f32;
var phi_6845_: f32;
var phi_6834_: f32;
var phi_6747_: f32;
var phi_6736_: f32;
var phi_6686_: f32;
var phi_6692_: f32;
var phi_6690_: f32;
var phi_6688_: f32;
var phi_6693_: f32;
var phi_6718_: f32;
var phi_6701_: vec3<f32>;
var phi_6828_: f32;
var phi_6716_: f32;
var phi_6699_: f32;
var phi_6698_: i32;
var phi_6829_: f32;
var phi_6830_: f32;
var phi_6872_: f32;
var phi_6851_: f32;
var phi_6847_: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var phi_6732_: vec3<f32>;
var phi_6731_: f32;
var phi_6743_: vec3<f32>;
var phi_6774_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6791_: f32;
var phi_5383_: bool;
var phi_6797_: f32;
var phi_6775_: i32;
var phi_6794_: f32;
var phi_6782_: f32;
var phi_5526_: bool;
var phi_5532_: bool;
var phi_6803_: f32;
var phi_6822_: vec3<f32>;
var phi_5612_: bool;
var phi_5619_: bool;
var phi_6818_: f32;
var phi_6826_: vec3<f32>;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
let _e574 = given.uOwn[3i];
let _e576 = clamp(-(_e574), 0f, 1f);
let _e577 = clamp(_e574, 0f, 1f);
let _e578 = slPx;
let _e580 = given.uSpace;
let _e586 = (((0.48f + (0.04f * _e580)) + (0.5f * _e576)) - (0.16f * _e577));
let _e589 = given.uOwn[1i];
let _e590 = clamp(_e589, 0f, 1f);
let _e594 = ((-0.06f + (0.2f * _e576)) - (0.1f * _e577));
let _e597 = given.uOwn[7i];
let _e598 = clamp(_e597, 0f, 1f);
let _e603 = clamp(-(_e597), 0f, 1f);
let _e606 = ((0.36f * (1f - (0.75f * _e598))) * (1f - (0.4f * _e603)));
slSun = vec3<f32>(0.9574507f, 0.2601768f, 0.12488487f);
let _e608 = (*p_5)[1u];
let _e609 = (_e594 - _e608);
let _e610 = abs(_e609);
let _e612 = (_e586 / max(_e609, 0.002f));
let _e614 = (*p_5)[0u];
let _e616 = vec2<f32>((_e614 * _e612), _e612);
g = _e616;
let _e618 = g[0u];
let _e621 = g[1u];
param_370 = vec2<f32>((_e618 * 2f), (_e621 * 7f));
param_371 = 0.25f;
let _e624 = slRun_f((&param_370), (&param_371));
param_372 = 0f;
param_373 = 0.1f;
param_374 = _e609;
let _e626 = slS_f((&param_372), (&param_373), (&param_374));
let _e627 = ((_e624 - 0.5f) * _e626);
let _e628 = slHor;
let _e629 = slHor;
let _e632 = given.uKind[0i];
let _e637 = given.uDrone;
slHor = mix(_e628, (_e629 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e632 * 0.8f))), vec3((0.6f * _e637)));
let _e641 = slTop;
let _e642 = slTop;
let _e645 = given.uKind[1i];
let _e649 = given.uPad;
slTop = mix(_e641, (_e642 * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e645)), vec3((0.9f * _e649)));
let _e653 = (*p_5)[0u];
param_375 = vec3<f32>(_e653, ((_e610 + (0.006f * _e627)) + 0.004f), 1f);
let _e658 = slSky_f((&param_375));
let _e660 = length((_e616 - vec2<f32>(1f, 2.9f)));
let _e662 = given.uHits;
let _e663 = (1f - _e662);
let _e665 = (_e660 - (1.3f * _e663));
let _e666 = (_e609 > 0f);
if _e666 {
phi_6639_ = (_e662 * ((0.55f * exp(((-(_e660) * _e660) * 2.5f))) + (exp(((-(_e665) * _e665) * 25f)) * (0.5f + (0.5f * cos((_e665 * 34f)))))));
} else {
phi_6639_ = 0f;
}
let _e684 = phi_6639_;
if _e666 {
let _e685 = g[0u];
let _e687 = g[1u];
param_376 = vec2<f32>((_e685 * 3f), (_e687 * 9f));
param_377 = -0.5f;
let _e690 = slRun_f((&param_376), (&param_377));
param_378 = 0.62f;
param_379 = 0.9f;
param_380 = _e690;
let _e691 = slS_f((&param_378), (&param_379), (&param_380));
let _e693 = given.uPhrase;
let _e697 = given.uKeys;
let _e701 = (*p_5)[0u];
let _e704 = abs(((_e701 - _e606) - 0.06f));
phi_6640_ = ((_e691 * ((0.06f + (1.3f * _e693)) + (1.2f * _e697))) * exp((_e704 * -5f)));
} else {
phi_6640_ = 0f;
}
let _e710 = phi_6640_;
let _e711 = (_e578 * _e612);
hit = vec4<f32>(0f, 0f, 0f, 0f);
mir = vec4<f32>(0f, 0f, 0f, 0f);
let _e712 = slSun;
let _e714 = normalize(_e712.xz);
let _e716 = slSun[1u];
let _e717 = slSun;
let _e723 = given.uOwn[2i];
let _e725 = exp2((-0.5f * _e723));
let _e728 = given.uOwn[5i];
let _e731 = (exp2((0.7f * _e728)) * _e725);
let _e736 = (*p_5)[1u];
phi_6747_ = 0f;
phi_6736_ = 0f;
phi_6686_ = 0f;
if (((_e736 - _e594) * 1.08f) < (max(((0.72f * _e731) - _e586), 0f) + 0.02f)) {
phi_6669_ = 0f;
phi_6651_ = 0f;
phi_6642_ = 0f;
phi_6641_ = 0i;
loop {
let _e745 = phi_6669_;
let _e747 = phi_6651_;
let _e749 = phi_6642_;
let _e751 = phi_6641_;
local_35 = _e745;
local_36 = _e747;
local_37 = _e749;
if (_e751 < 18i) {
if (_e749 >= 1f) {
break;
}
let _e755 = f32((_e751 & 1i));
let _e763 = (1.08f + (_e725 * ((1.4f * f32((_e751 >> u32(1i)))) + (0.8f * _e755))));
if (_e755 < 0.5f) {
phi_6643_ = 1.12f;
} else {
phi_6643_ = (2.4f - (3.6f * _e598));
}
let _e769 = phi_6643_;
let _e770 = ((_e606 * _e763) - _e769);
let _e771 = f32(_e751);
let _e774 = fract(((_e771 * 0.618f) + 0.83f));
let _e775 = (_e774 * 6f);
let _e781 = given.uBands[(((_e751 * 5i) + 3i) & 15i)];
let _e783 = given.uEnergy;
let _e788 = (((0.46f * exp2((-0.2f * _e728))) * _e725) * (0.9f + (_e774 * 0.17999999f)));
let _e796 = ((0.5f * _e731) * ((0.84f + (0.2f * fract((_e774 * 22.2f)))) + (0.28f * (_e781 * (0.4f + _e783)))));
phi_6652_ = _e788;
phi_6648_ = _e796;
phi_6647_ = _e770;
phi_6646_ = _e763;
if (_e597 < 0f) {
param_381 = vec2<f32>(((_e771 * 1.7f) + 2f), 5f);
let _e801 = hash22_f((&param_381));
h_1 = _e801;
let _e803 = h_1[0u];
let _e814 = h_1[1u];
let _e819 = h_1[1u];
let _e825 = h_1[1u];
phi_6652_ = (_e788 * (1f + (_e603 * ((0.9f * _e819) - 0.35f))));
phi_6648_ = (_e796 * (1f + (_e603 * ((1.1f * _e825) - 0.4f))));
phi_6647_ = (_e770 + (_e603 * ((((_e803 - 0.5f) * (1.6f + (_e763 * 0.95f))) + 1.1f) + (0.1f * _e763))));
phi_6646_ = (_e763 + (_e603 * (0.7f + (0.9f * _e814))));
}
let _e832 = phi_6652_;
let _e834 = phi_6648_;
let _e836 = phi_6647_;
let _e838 = phi_6646_;
let _e839 = (*p_5)[0u];
let _e842 = (*p_5)[1u];
let _e846 = vec2<f32>(((_e839 * _e838) - _e836), (((_e842 - _e594) * _e838) + _e586));
q_9 = _e846;
let _e848 = (_e616 - vec2<f32>(_e836, _e838));
let _e851 = max(-(dot(_e848, _e714)), 0f);
let _e852 = (_e851 * (_e716 / length(_e717.xz)));
phi_6840_ = _e747;
if (_e666 && (_e852 < _e834)) {
param_382 = (0.03f + (0.06f * _e851));
param_383 = (-0.03f - (0.03f * _e851));
param_384 = (length((_e848 + (_e714 * _e851))) - (_e832 * (1f - (_e852 / _e834))));
let _e866 = slS_f((&param_382), (&param_383), (&param_384));
phi_6840_ = max(_e747, _e866);
}
let _e869 = phi_6840_;
let _e871 = q_9[0u];
let _e874 = (abs(_e871) > (_e832 * 1.2f));
local_34 = _e869;
phi_4483_ = _e874;
if !(_e874) {
let _e877 = q_9[1u];
phi_4483_ = (abs(_e877) > (_e834 * 1.1f));
}
let _e882 = phi_4483_;
if _e882 {
phi_6845_ = _e745;
phi_6834_ = _e749;
continue;
}
let _e883 = (_e578 * _e838);
let _e884 = (_e586 / _e838);
param_385 = _e846;
param_386 = _e832;
param_387 = _e834;
param_388 = _e884;
param_389 = _e775;
let _e885 = slCone_f((&param_385), (&param_386), (&param_387), (&param_388), (&param_389));
m_1 = _e885;
param_390 = _e883;
param_391 = -(_e883);
let _e888 = m_1[0u];
param_392 = _e888;
let _e889 = slS_f((&param_390), (&param_391), (&param_392));
phi_6836_ = _e749;
if (_e889 > 0f) {
if (_e749 < 0.5f) {
let _e892 = q_9[0u];
let _e894 = m_1[1u];
let _e899 = q_9[1u];
hit = vec4<f32>((_e892 / max(_e894, (0.03f * _e832))), (_e899 / _e834), _e775, _e838);
if (_e749 > 0f) {
phi_6663_ = max(_e889, 0.99f);
} else {
phi_6663_ = _e889;
}
let _e905 = phi_6663_;
phi_6837_ = _e905;
} else {
phi_6837_ = 1f;
}
let _e907 = phi_6837_;
phi_6836_ = _e907;
}
let _e909 = phi_6836_;
let _e911 = q_9[1u];
phi_6846_ = _e745;
if ((_e911 < 0f) && (_e745 <= 0f)) {
let _e915 = q_9[0u];
let _e919 = q_9[1u];
param_393 = vec2<f32>((_e915 + ((0.1f * _e627) * _e884)), -(_e919));
param_394 = _e832;
param_395 = _e834;
param_396 = _e884;
param_397 = _e775;
let _e922 = slCone_f((&param_393), (&param_394), (&param_395), (&param_396), (&param_397));
m_1 = _e922;
param_398 = (2f * _e883);
param_399 = (-2f * _e883);
let _e925 = m_1[0u];
param_400 = _e925;
let _e926 = slS_f((&param_398), (&param_399), (&param_400));
let _e927 = q_9[0u];
let _e929 = m_1[1u];
let _e933 = q_9[1u];
mir = vec4<f32>((_e927 / max(_e929, (0.03f * _e832))), (-(_e933) / _e834), _e775, 0f);
phi_6846_ = _e926;
}
let _e938 = phi_6846_;
phi_6845_ = _e938;
phi_6834_ = _e909;
continue;
} else {
break;
}
continuing {
let _e940 = phi_6845_;
let _e942 = phi_6834_;
phi_6669_ = _e940;
let _e1585 = local_34;
phi_6651_ = _e1585;
phi_6642_ = _e942;
phi_6641_ = (_e751 + 1i);
}
}
let _e1603 = local_35;
phi_6747_ = _e1603;
let _e1606 = local_36;
phi_6736_ = _e1606;
let _e1609 = local_37;
phi_6686_ = _e1609;
}
let _e945 = phi_6747_;
let _e947 = phi_6736_;
let _e949 = phi_6686_;
let _e951 = (_e666 && (_e949 < 1f));
phi_6718_ = 0f;
phi_6701_ = vec3<f32>(0f, 0f, 0f);
if _e951 {
let _e952 = g[0u];
let _e953 = g[1u];
let _e957 = (((_e952 - (_e606 * _e953)) + 0.5f) * 0.3846154f);
let _e958 = floor(_e957);
let _e959 = g[1u];
let _e962 = ((_e959 * 0.2f) + (0.37f * _e958));
param_401 = (_e616 * 12f);
let _e975 = noise_f((&param_401));
param_402 = (_e616 * 2f);
let _e977 = noise_f((&param_402));
param_403 = 0.04f;
param_404 = 0.25f;
param_405 = ((_e711 * _e612) / _e586);
let _e990 = slS_f((&param_403), (&param_404), (&param_405));
let _e992 = ((((min((1.3f - (abs((fract(_e957) - 0.5f)) * 2.6f)), (2.5f - (abs((fract(_e962) - 0.5f)) * 5f))) - 0.08f) + ((0.06f * (_e977 - 0.5f)) + (0.015f * (_e975 - 0.5f)))) + (0.25f * _e590)) + (0.3f * _e990));
param_406 = (vec2<f32>(_e958, floor(_e962)) + vec2<f32>(2f, 2f));
let _e995 = hash21_f((&param_406));
let _e997 = i32((_e995 * 4.99f));
param_407 = _e997;
let _e998 = slBrine_f((&param_407));
let _e1001 = given.uOwn[4i];
let _e1002 = abs(_e1001);
let _e1005 = vec3((0.5f * (1f - _e1002)));
br_1 = mix(_e998, vec3<f32>(0.42f, 0.1f, 0.11f), _e1005);
param_408 = _e997;
let _e1007 = slKind_f((&param_408));
let _e1008 = (_e589 > 0f);
phi_6692_ = _e1007;
phi_6690_ = _e995;
if _e1008 {
let _e1009 = br_1;
param_409 = 1i;
let _e1010 = slBrine_f((&param_409));
br_1 = mix(_e1009, mix(_e1010, vec3<f32>(0.42f, 0.1f, 0.11f), _e1005), vec3(_e590));
phi_6692_ = mix(_e1007, _e649, _e590);
phi_6690_ = mix(_e995, 0.4f, _e590);
}
let _e1017 = phi_6692_;
let _e1019 = phi_6690_;
if _e1008 {
phi_6688_ = mix(_e958, (_e957 - 0.5f), _e590);
} else {
phi_6688_ = _e958;
}
let _e1023 = phi_6688_;
param_410 = vec2<f32>((0.45f + (_e1023 * 0.19f)), (1.05f - (_e962 * 0.14f)));
let _e1029 = br_1;
param_411 = _e1029;
let _e1030 = slHeard_f((&param_410), (&param_411));
let _e1031 = param_411;
br_1 = _e1031;
let _e1032 = (*p_5)[0u];
let _e1042 = br_1[0u];
let _e1044 = br_1[1u];
let _e1047 = br_1[2u];
let _e1064 = slSunC;
let _e1066 = slAmb;
let _e1072 = slSunC;
let _e1074 = slAmb;
if (abs((_e958 + 0.5f)) < 0.6f) {
phi_6693_ = 1.4f;
} else {
phi_6693_ = (0.62f + (0.4f * fract((_e1019 * 7f))));
}
let _e1088 = phi_6693_;
let _e1093 = min(((_e1088 + (0.3f * _e1030)) + (1.5f * _e589)), 1.4f);
param_412 = ((_e616 * vec2<f32>(1.1f, 0.8f)) + vec2<f32>(7f, 7f));
let _e1096 = noise_f((&param_412));
param_413 = 0.7f;
param_414 = 0f;
param_415 = _e992;
let _e1100 = slS_f((&param_413), (&param_414), (&param_415));
param_416 = _e1093;
param_417 = ((_e1093 + 0.06f) + _e711);
param_418 = (((0.75f * _e1096) + (0.2f * _e975)) + (0.3f * _e1100));
let _e1105 = slS_f((&param_416), (&param_417), (&param_418));
param_419 = -0.01f;
param_420 = (0.02f + _e711);
param_421 = _e992;
let _e1107 = slS_f((&param_419), (&param_420), (&param_421));
let _e1109 = (_e1107 * (1f - _e1105));
param_422 = -0.02f;
param_423 = (-0.04f - _e711);
param_424 = _e992;
let _e1111 = slS_f((&param_422), (&param_423), (&param_424));
let _e1117 = slSunC;
let _e1119 = slAmb;
param_425 = 0f;
param_426 = (0.12f + _e711);
param_427 = _e992;
let _e1123 = slS_f((&param_425), (&param_426), (&param_427));
phi_6718_ = _e1109;
phi_6701_ = mix(((mix(vec3<f32>(0.86f, 0.8f, 0.77f), vec3<f32>(0.2f, 0.12f, 0.09f), vec3(_e1111)) * (0.8f + (0.3f * _e975))) * ((_e1117 * 0.32f) + _e1119)), ((mix(((_e1031 * (((0.9f + _e1030) + (0.6f * _e1017)) - (0.4f * _e637))) * ((_e1064 * 0.4f) + _e1066)), (_e658 * mix(vec3<f32>(1f, 1f, 1f), (_e1031 / vec3(max(max(_e1042, _e1044), max(_e1047, 0.01f)))), vec3(((0.22f + (0.5f * _e1002)) + (0.45f * _e1030))))), vec3(mix((0.15f + (0.2f * _e1019)), 0.85f, pow((1f - (_e609 / length(vec3<f32>(_e1032, _e609, 1f)))), 5f)))) + (((_e1072 * 0.35f) + _e1074) * ((1.6f * _e684) + _e710))) * mix(0.55f, 1f, _e1123)), vec3(_e1109));
}
let _e1129 = phi_6718_;
let _e1131 = phi_6701_;
let _e1138 = g[1u];
let _e1140 = g[0u];
let _e1143 = ((((1.65f - (2f * _e590)) + (0.7f * clamp(-(_e589), 0f, 1f))) - _e1138) + (0.75f * (_e1140 - 0.75f)));
phi_6732_ = _e1131;
phi_6731_ = _e1129;
if (_e951 && (_e1143 > -0.3f)) {
param_428 = (_e616 * 4f);
let _e1147 = noise_f((&param_428));
let _e1150 = (_e1143 + (0.5f * (_e1147 - 0.5f)));
let _e1151 = (_e616 * vec2<f32>(14f, 8f));
param_429 = 0.3f;
param_430 = 0.5f;
param_431 = _e1150;
let _e1154 = slS_f((&param_429), (&param_430), (&param_431));
phi_6828_ = -99f;
phi_6716_ = _e1154;
phi_6699_ = 0.3f;
phi_6698_ = 0i;
loop {
let _e1156 = phi_6828_;
let _e1158 = phi_6716_;
let _e1160 = phi_6699_;
let _e1162 = phi_6698_;
local_29 = _e1160;
local_30 = _e1158;
local_31 = _e1158;
local_32 = _e1158;
local_33 = _e1158;
if (_e1162 < 4i) {
let _e1170 = (floor((_e1151 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e1162 & 1i)), f32((_e1162 >> u32(1i)))));
id = _e1170;
param_432 = _e1170;
let _e1171 = hash22_f((&param_432));
h_2 = _e1171;
let _e1172 = (_e1171 * 0.3f);
let _e1174 = (_e1172 + vec2<f32>(0.35f, 0.14999999f));
mid = _e1174;
let _e1176 = ((_e1151 - _e1170) - _e1174);
let _e1178 = h_2[1u];
let _e1182 = h_2[0u];
param_433 = 0f;
param_434 = 0.12f;
param_435 = (_e1150 + (0.2f * (_e1182 - 0.5f)));
let _e1186 = slS_f((&param_433), (&param_434), (&param_435));
let _e1188 = (((0.3f + (0.26f * _e1178)) * _e1186) + 0.001f);
let _e1189 = h_2[0u];
let _e1191 = ((_e1189 * 1.6f) - 0.8f);
param_436 = _e1191;
let _e1192 = rot_f((&param_436));
let _e1196 = vec2(_e1188);
let _e1197 = ((_e1192 * (_e1176 - vec2<f32>(0f, _e1188))) / _e1196);
w = _e1197;
v_1 = abs(_e1197);
param_437 = _e1191;
let _e1199 = rot_f((&param_437));
s_4 = (abs((_e1199 * _e1176)) / _e1196);
let _e1204 = v_1[0u];
let _e1206 = v_1[1u];
let _e1207 = max(_e1204, _e1206);
let _e1209 = s_4[0u];
let _e1211 = s_4[1u];
let _e1214 = id[1u];
let _e1217 = mid[1u];
let _e1218 = (-(_e1214) - _e1217);
phi_6872_ = _e1156;
phi_6851_ = _e1158;
phi_6847_ = _e1160;
if ((min(_e1207, max(_e1209, _e1211)) < 1f) && (_e1218 > _e1156)) {
if (_e1207 < 1f) {
let _e1226 = h_2[0u];
let _e1230 = given.uTexture;
let _e1234 = given.uKeys;
let _e1237 = h_2[0u];
let _e1241 = given.uTime;
let _e1243 = h_2[0u];
let _e1252 = v_1[0u];
let _e1253 = v_1[1u];
if (_e1252 > _e1253) {
let _e1256 = w[0u];
phi_6829_ = sign(_e1256);
} else {
let _e1259 = w[1u];
phi_6829_ = (0.5f * sign(_e1259));
}
let _e1263 = phi_6829_;
param_438 = 0.1f;
param_439 = 0.4f;
param_440 = _e1207;
let _e1265 = slS_f((&param_438), (&param_439), (&param_440));
phi_6830_ = (((0.75f + (0.25f * _e1226)) + ((((0.1f + (0.9f * _e1230)) + (0.6f * _e1234)) * step(0.6f, _e1237)) * clamp(sin(((_e1241 * 0.5f) + (_e1243 * 50f))), 0f, 1f))) * ((0.8f + (0.2f * fract((_e1207 * 2.6f)))) + ((0.2f * _e1263) * _e1265)));
} else {
let _e1269 = s_4[0u];
let _e1270 = s_4[1u];
phi_6830_ = select(0.42f, 0.6f, (_e1269 > _e1270));
}
let _e1274 = phi_6830_;
phi_6872_ = _e1218;
phi_6851_ = 1f;
phi_6847_ = _e1274;
}
let _e1276 = phi_6872_;
let _e1278 = phi_6851_;
let _e1280 = phi_6847_;
local_38 = _e1276;
local_39 = _e1278;
local_40 = _e1280;
continue;
} else {
break;
}
continuing {
let _e1618 = local_38;
phi_6828_ = _e1618;
let _e1621 = local_39;
phi_6716_ = _e1621;
let _e1624 = local_40;
phi_6699_ = _e1624;
phi_6698_ = (_e1162 + 1i);
}
}
param_441 = 0.06f;
param_442 = 0.26f;
param_443 = (_e711 * 14f);
let _e1283 = slS_f((&param_441), (&param_442), (&param_443));
let _e1285 = local_29;
let _e1286 = mix(_e1285, 0.68f, _e1283);
let _e1287 = slSunC;
let _e1290 = slAmb;
let _e1297 = local_30;
let _e1299 = local_31;
let _e1301 = local_32;
let _e1305 = local_33;
phi_6732_ = mix(_e1131, (vec3<f32>(0.95f, 0.87f, 0.85f) * (((_e1287 * 0.62f) * _e1286) + (_e1290 * (0.3f + (0.7f * _e1286))))), vec3<f32>(_e1297, _e1299, _e1301));
phi_6731_ = (_e1129 * (1f - _e1305));
}
let _e1309 = phi_6732_;
let _e1311 = phi_6731_;
phi_6753_ = _e658;
if _e666 {
let _e1314 = given.uOwn[6i];
phi_6743_ = _e1309;
if (_e1314 > 0f) {
phi_6743_ = (_e1309 * mix(1f, mix(0.1f, 0.45f, _e1311), clamp(_e1314, 0f, 1f)));
}
let _e1321 = phi_6743_;
let _e1327 = (_e1321 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.5f, 0.66f), vec3((_e947 * (1f - (0.55f * _e1311))))));
phi_6774_ = _e1327;
if (_e945 > 0f) {
let _e1330 = mir[0u];
param_444 = _e1330;
let _e1332 = mir[1u];
param_445 = _e1332;
let _e1334 = mir[2u];
param_446 = _e1334;
param_447 = 0f;
let _e1335 = slHeap_f((&param_444), (&param_445), (&param_446), (&param_447));
phi_6774_ = mix(_e1327, mix(_e1327, _e1335, vec3<f32>(0.7f, 0.7f, 0.7f)), vec3((_e945 * _e1311)));
}
let _e1341 = phi_6774_;
phi_6753_ = _e1341;
}
let _e1343 = phi_6753_;
let _e1344 = (*p_5)[0u];
param_448 = vec2<f32>((_e1344 * 7f), 1f);
let _e1347 = noise_f((&param_448));
let _e1350 = slHor;
let _e1351 = slAmb;
param_449 = _e578;
param_450 = -(_e578);
param_451 = (_e610 - (0.008f + (0.012f * _e1347)));
let _e1355 = slS_f((&param_449), (&param_450), (&param_451));
let _e1359 = slHor;
let _e1361 = given.uMic;
let _e1369 = (*p_5)[0u];
let _e1373 = (vec2<f32>(((_e1369 - _e606) - 0.02f), _e610) * vec2<f32>(8.333334f, 8.333334f));
mq = _e1373;
let _e1375 = mq[0u];
let _e1379 = mq[1u];
let _e1382 = mq[1u];
let _e1385 = mq[0u];
let _e1387 = mq[1u];
let _e1392 = mq[1u];
let _e1395 = min(max(((abs(_e1375) - 0.2f) + (0.07f * _e1379)), (_e1382 - 1f)), max(((abs(_e1385) + (1.1f * (_e1387 - 1f))) - 0.16f), (0.98f - _e1392)));
let _e1397 = given.uTravel;
param_452 = (_e1397 * 0.15f);
let _e1399 = rot_f((&param_452));
sq = (_e1399 * (_e1373 - vec2<f32>(0f, 1.02f)));
phi_6791_ = _e1395;
if (_e597 < 0f) {
phi_6791_ = (_e1395 + (3f * _e603));
}
let _e1406 = phi_6791_;
let _e1408 = (dot(_e1373, _e1373) < 5f);
phi_5383_ = _e1408;
if _e1408 {
phi_5383_ = (_e597 > -0.5f);
}
let _e1411 = phi_5383_;
phi_6794_ = 9f;
if _e1411 {
phi_6797_ = 9f;
phi_6775_ = 0i;
loop {
let _e1413 = phi_6797_;
let _e1415 = phi_6775_;
local_42 = _e1413;
if (_e1415 < 3i) {
param_453 = 1.0471976f;
let _e1417 = rot_f((&param_453));
let _e1418 = sq;
sq = (_e1417 * _e1418);
let _e1421 = sq[0u];
let _e1425 = sq[1u];
let _e1429 = sq[0u];
let _e1430 = sq[1u];
let _e1436 = sq[1u];
local_41 = min(_e1413, min(max((abs(_e1421) - 0.02f), (abs(_e1425) - 0.75f)), max((abs((_e1429 - (0.07f * sign(_e1430)))) - 0.06f), (abs((abs(_e1436) - 0.52f)) - 0.2f))));
continue;
} else {
break;
}
continuing {
let _e1645 = local_41;
phi_6797_ = _e1645;
phi_6775_ = (_e1415 + 1i);
}
}
let _e1649 = local_42;
phi_6794_ = _e1649;
}
let _e1446 = phi_6794_;
let _e1447 = (_e578 * 8.333334f);
let _e1448 = slAmb;
let _e1449 = slSunC;
param_454 = -0.1f;
param_455 = 0.18f;
let _e1451 = mq[0u];
param_456 = _e1451;
let _e1452 = slS_f((&param_454), (&param_455), (&param_456));
let _e1456 = slHor;
if _e666 {
phi_6782_ = (0.6f * _e1311);
} else {
phi_6782_ = 1f;
}
let _e1460 = phi_6782_;
let _e1461 = (_e578 * -8.333334f);
param_457 = _e1447;
param_458 = _e1461;
param_459 = _e1406;
let _e1462 = slS_f((&param_457), (&param_458), (&param_459));
let _e1466 = slAmb;
param_460 = _e1447;
param_461 = _e1461;
param_462 = _e1446;
let _e1468 = slS_f((&param_460), (&param_461), (&param_462));
let _e1472 = mix(mix(mix(mix(_e1343, mix(_e1350, _e1351, vec3<f32>(0.75f, 0.75f, 0.75f)), vec3((_e1355 * 0.85f))), _e1359, vec3(((0.6f * _e1361) * exp((_e610 * -25f))))), mix((vec3<f32>(0.7f, 0.6f, 0.55f) * (_e1448 + ((_e1449 * 0.5f) * _e1452))), _e1456, vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((_e1462 * _e1460))), (vec3<f32>(0.3f, 0.2f, 0.18f) * _e1466), vec3(((_e1468 * _e1460) * 0.8f)));
let _e1474 = given.uTime;
let _e1479 = (*p_5)[0u];
let _e1482 = (*p_5)[1u];
bq = vec2<f32>(((_e1479 - (0.62f + (0.1f * sin((_e1474 * 0.02f))))) * 13f), (((_e1482 - _e594) * 13f) + _e586));
let _e1488 = bq[0u];
let _e1490 = (abs(_e1488) < 2.2f);
phi_5526_ = _e1490;
if _e1490 {
let _e1492 = bq[1u];
phi_5526_ = (abs(_e1492) < 2f);
}
let _e1496 = phi_5526_;
phi_5532_ = _e1496;
if _e1496 {
phi_5532_ = (_e597 > -0.5f);
}
let _e1499 = phi_5532_;
phi_6822_ = _e1472;
if _e1499 {
let _e1501 = bq[0u];
let _e1504 = bq[1u];
param_463 = vec2<f32>(-(_e1501), abs(_e1504));
param_464 = sin((_e1474 * 0.9f));
let _e1509 = slBarrow_f((&param_463), (&param_464));
let _e1510 = slAmb;
param_465 = (_e578 * 13f);
param_466 = (_e578 * -13f);
param_467 = _e1509;
let _e1513 = slS_f((&param_465), (&param_466), (&param_467));
let _e1514 = bq[1u];
if (_e1514 > 0f) {
phi_6803_ = 1f;
} else {
phi_6803_ = (0.55f * _e1311);
}
let _e1518 = phi_6803_;
phi_6822_ = mix(_e1472, (vec3<f32>(0.12f, 0.12f, 0.12f) * _e1510), vec3((_e1513 * _e1518)));
}
let _e1523 = phi_6822_;
phi_6826_ = _e1523;
if (_e949 > 0f) {
let _e1526 = hit[3u];
let _e1529 = given.uCue;
let _e1532 = ((_e1526 - 1f) - (10f * (1f - _e1529)));
let _e1533 = hit[3u];
let _e1536 = ((_e1533 - 1f) - (7f * _e663));
let _e1537 = (_e589 < 0f);
phi_5612_ = _e1537;
if !(_e1537) {
let _e1541 = given.uOwn[6i];
phi_5612_ = (_e1541 != 0f);
}
let _e1544 = phi_5612_;
phi_5619_ = _e1544;
if !(_e1544) {
phi_5619_ = (_e597 != 0f);
}
let _e1548 = phi_5619_;
if _e1548 {
phi_6818_ = ((1.1f * _e662) * exp(((-(_e1536) * _e1536) * 0.3f)));
} else {
phi_6818_ = 0f;
}
let _e1556 = phi_6818_;
param_468 = 6f;
param_469 = 1.5f;
let _e1557 = hit[3u];
param_470 = _e1557;
let _e1558 = slS_f((&param_468), (&param_469), (&param_470));
let _e1560 = hit[0u];
param_471 = _e1560;
let _e1562 = hit[1u];
param_472 = _e1562;
let _e1564 = hit[2u];
param_473 = _e1564;
param_474 = _e1558;
let _e1565 = slHeap_f((&param_471), (&param_472), (&param_473), (&param_474));
phi_6826_ = mix(_e1523, (_e1565 * ((1f + ((1.3f * _e1529) * exp(((-(_e1532) * _e1532) * 0.2f)))) + _e1556)), vec3(_e949));
}
let _e1578 = phi_6826_;
param_475 = _e1578;
let _e1579 = slShown_f((&param_475));
return _e1579;
}
fn slHour_f(c_7: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, red: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e452 = (*c_7);
let _e453 = (*night);
let _e456 = given.uOwn[0i];
let _e461 = (*red);
return mix(mix(_e452, _e453, vec3(clamp(-(_e456), 0f, 1f))), _e461, vec3(clamp(_e456, 0f, 1f)));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: vec3<f32>;
var param_480: vec3<f32>;
var param_481: vec3<f32>;
var param_482: vec3<f32>;
var param_483: vec3<f32>;
var param_484: vec3<f32>;
var param_485: vec3<f32>;
var param_486: vec3<f32>;
var param_487: vec3<f32>;
var param_488: vec3<f32>;
var param_489: vec3<f32>;
var param_490: vec3<f32>;
var param_491: vec2<f32>;
var param_492: vec2<f32>;
var phi_6875_: vec3<f32>;
let _e469 = given.uRes[1u];
slPx = (1f / _e469);
let _e472 = given.uVar;
let _e473 = (_e472 > 0.5f);
if _e473 {
let _e476 = given.uRes[0u];
param_476 = 1.3f;
param_477 = 0.6f;
param_478 = (_e476 / _e469);
let _e478 = slS_f((&param_476), (&param_477), (&param_478));
let _e481 = (*p_6)[0u];
(*p_6)[0u] = (_e481 + (0.19f * _e478));
}
let _e483 = vec3(_e473);
param_479 = select(vec3<f32>(1.9f, 1.5f, 1.02f), vec3<f32>(2.1f, 1.2f, 0.66f), _e483);
param_480 = vec3<f32>(0.28f, 0.38f, 0.62f);
param_481 = vec3<f32>(2f, 0.66f, 0.28f);
let _e485 = slHour_f((&param_479), (&param_480), (&param_481));
let _e487 = given.uTone;
let _e491 = given.uLevel;
slSunC = (_e485 * ((0.92f + (0.08f * _e487)) + (0.08f * _e491)));
param_482 = select(vec3<f32>(0.2f, 0.27f, 0.4f), vec3<f32>(0.21f, 0.23f, 0.38f), _e483);
param_483 = vec3<f32>(0.032f, 0.048f, 0.1f);
param_484 = vec3<f32>(0.15f, 0.11f, 0.25f);
let _e496 = slHour_f((&param_482), (&param_483), (&param_484));
slAmb = _e496;
param_485 = select(vec3<f32>(0.2f, 0.36f, 0.62f), vec3<f32>(0.34f, 0.38f, 0.6f), _e483);
param_486 = vec3<f32>(0.015f, 0.03f, 0.08f);
param_487 = vec3<f32>(0.18f, 0.14f, 0.36f);
let _e498 = slHour_f((&param_485), (&param_486), (&param_487));
slTop = _e498;
param_488 = select(vec3<f32>(0.85f, 0.66f, 0.5f), vec3<f32>(1f, 0.55f, 0.36f), _e483);
param_489 = vec3<f32>(0.06f, 0.1f, 0.18f);
param_490 = vec3<f32>(0.93f, 0.27f, 0.14f);
let _e500 = slHour_f((&param_488), (&param_489), (&param_490));
slHor = _e500;
if _e473 {
let _e501 = (*p_6);
param_491 = _e501;
let _e502 = slCones_f((&param_491));
phi_6875_ = _e502;
} else {
let _e503 = (*p_6);
param_492 = _e503;
let _e504 = slPans_f((&param_492));
phi_6875_ = _e504;
}
let _e506 = phi_6875_;
return _e506;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_493: f32;
var phi_6876_: f32;
let _e453 = given.uStand[0u];
param_493 = _e453;
let _e454 = rot_f((&param_493));
let _e455 = (*p_7);
(*p_7) = (_e454 * _e455);
let _e459 = given.uBend[0u];
if (_e459 > 1.5f) {
let _e461 = (6.2831855f / _e459);
let _e462 = (*p_7);
let _e463 = length(_e462);
if (_e463 > 0.00001f) {
let _e466 = (*p_7)[1u];
let _e468 = (*p_7)[0u];
phi_6876_ = atan2(_e466, _e468);
} else {
phi_6876_ = 0f;
}
let _e471 = phi_6876_;
let _e478 = abs(((_e471 - (floor((_e471 / _e461)) * _e461)) - (3.1415927f / _e459)));
(*p_7) = (vec2<f32>(cos(_e478), sin(_e478)) * _e463);
}
let _e485 = given.uBend[1u];
let _e487 = (*p_7);
let _e488 = (*p_7);
let _e493 = (*p_7);
(*p_7) = (_e493 * max(0.2f, (1f + ((0.55f * _e485) * dot(_e487, _e488)))));
let _e497 = given.uBend[2u];
let _e500 = (*p_7)[1u];
let _e503 = given.uTime;
let _e507 = (*p_7)[1u];
let _e515 = (*p_7)[0u];
let _e520 = (*p_7)[0u];
let _e529 = (*p_7);
(*p_7) = (_e529 + (vec2<f32>((sin(((_e500 * 9f) + (_e503 * 0.53f))) + (0.6f * sin(((_e507 * 21f) - (_e503 * 0.71f))))), (sin(((_e515 * 8f) - (_e503 * 0.47f))) + (0.6f * sin(((_e520 * 19f) + (_e503 * 0.67f)))))) * (0.02f * _e497)));
let _e531 = (*p_7);
let _e534 = given.uStand[3u];
let _e538 = given.uStand;
return ((_e531 / vec2(_e534)) + _e538.yz);
}
fn main_1() {
var param_494: vec2<f32>;
var param_495: vec2<f32>;
var param_496: vec3<f32>;
var param_497: vec2<f32>;
var param_498: vec3<f32>;
var param_499: f32;
var param_500: vec3<f32>;
var param_501: vec2<f32>;
var phi_6372_: vec2<f32>;
var phi_6373_: vec3<f32>;
let _e458 = gl_FragCoord_1[0u];
let _e461 = given.uRes[1u];
let _e463 = gl_FragCoord_1[1u];
let _e465 = gl_FragCoord_1;
let _e470 = vec4<f32>(_e458, (_e461 - _e463), _e465.z, _e465.w).xy;
let _e472 = given.uRes;
let _e476 = ((_e470 - (_e472 * 0.5f)) / vec2(_e461));
let _e478 = given.uSize;
let _e481 = (_e476 / vec2((0.5f + _e478)));
let _e483 = given.uWorld;
let _e484 = (_e483 > 0.5f);
phi_6372_ = _e481;
if _e484 {
param_494 = _e481;
let _e485 = worldStand_f((&param_494));
phi_6372_ = _e485;
}
let _e487 = phi_6372_;
param_495 = _e487;
let _e488 = render_f((&param_495));
let _e489 = max(_e488, vec3<f32>(0f, 0f, 0f));
phi_6373_ = _e489;
if _e484 {
param_496 = _e489;
param_497 = _e476;
let _e490 = worldColour_f((&param_496), (&param_497));
phi_6373_ = _e490;
}
let _e492 = phi_6373_;
param_498 = _e492;
let _e494 = given.uHue;
param_499 = _e494;
let _e495 = hueShift_f((&param_498), (&param_499));
param_500 = _e495;
let _e496 = grade_f((&param_500));
let _e498 = given.uTime;
param_501 = (_e470 + vec2((fract(_e498) * 91.7f)));
let _e503 = hash21_f((&param_501));
let _e508 = clamp((_e496 + vec3(((_e503 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e508.x, _e508.y, _e508.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
