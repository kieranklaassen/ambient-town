struct gwWood {
d: f32,
n: vec2<f32>,
u: f32,
along: f32,
}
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
var<private> gwGain: f32;
var<private> gwFlood: f32;
var<private> gwDry: f32;
var<private> gwB: bool;
var<private> gwHigh: vec3<f32>;
var<private> gwSun: vec3<f32>;
var<private> gwMoss: f32;
var<private> gwIce: vec3<f32>;
var<private> gwSnow: f32;
var<private> gwEye: vec3<f32>;
var<private> gwRo: vec3<f32>;
var<private> gwYr: f32;
var<private> gwRd: vec3<f32>;
var<private> gwSd: vec3<f32>;
var<private> gwSp: vec2<f32>;
var<private> gwWarm: f32;
var<private> gwLow: vec3<f32>;
var<private> gwMist: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e463 = (*p);
(*p) = fract((_e463 * vec2<f32>(105.354f, 406.228f)));
let _e466 = (*p);
let _e467 = (*p);
let _e470 = (*p);
(*p) = (_e470 + vec2(dot(_e466, (_e467 + vec2<f32>(47.04f, 47.04f)))));
let _e474 = (*p)[0u];
let _e476 = (*p)[1u];
return fract((_e474 * _e476));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e463 = (*c);
let _e471 = (*c)[2u];
let _e475 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e463.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e475)) * _e471);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e465 = (*c_1);
let _e470 = (*c_1);
let _e476 = (*c_1)[2u];
let _e478 = (*c_1)[1u];
let _e481 = mix(vec4<f32>(_e465.z, _e465.y, -1f, 0.6666667f), vec4<f32>(_e470.y, _e470.z, 0f, -0.33333334f), vec4(step(_e476, _e478)));
q = _e481;
let _e484 = (*c_1)[0u];
let _e489 = (*c_1)[0u];
let _e494 = q[0u];
let _e495 = (*c_1)[0u];
r = mix(vec4<f32>(_e481.x, _e481.y, _e481.w, _e484), vec4<f32>(_e489, _e481.y, _e481.z, _e481.x), vec4(step(_e494, _e495)));
let _e500 = r[0u];
let _e502 = r[3u];
let _e504 = r[1u];
let _e506 = (_e500 - min(_e502, _e504));
let _e508 = r[2u];
let _e509 = r[3u];
let _e510 = r[1u];
let _e517 = r[0u];
let _e520 = r[0u];
return vec3<f32>(abs((_e508 + ((_e509 - _e510) / ((6f * _e506) + 0.000001f)))), (_e506 / (_e517 + 0.000001f)), _e520);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5774_: bool;
let _e467 = given.uCalm;
let _e468 = (_e467 <= 0f);
phi_5774_ = _e468;
if _e468 {
let _e470 = given.uPull;
phi_5774_ = (_e470 <= 0f);
}
let _e473 = phi_5774_;
if _e473 {
let _e474 = (*c_2);
return _e474;
}
let _e475 = (*c_2);
param = _e475;
let _e476 = gradeToHsv_f((&param));
h = _e476;
let _e478 = given.uArcMid;
let _e480 = given.uArcWide;
let _e482 = h[0u];
let _e490 = h[1u];
let _e493 = h[2u];
param_1 = vec3<f32>(fract((_e478 + (_e480 * sin((6.2831855f * (_e482 - 0.32f)))))), (_e490 * 0.9f), _e493);
let _e495 = gradeToRgb_f((&param_1));
let _e496 = (*c_2);
let _e498 = given.uPull;
(*c_2) = mix(_e496, _e495, vec3(_e498));
let _e501 = (*c_2);
let _e503 = (*c_2);
(*c_2) = mix(_e503, vec3(dot(_e501, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e467));
let _e507 = min(_e467, 0.5f);
let _e508 = (*c_2);
return ((_e508 * (1f - (0.2f * _e507))) + vec3((0.024f * _e507)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e464 = (*turn);
let _e465 = (_e464 * 6.2831855f);
let _e466 = cos(_e465);
let _e467 = (*c_3);
let _e469 = (*c_3);
let _e474 = (*c_3);
return (((_e467 * _e466) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e469) * sin(_e465))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e474)) * (1f - _e466)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e463 = (*c_4);
return dot(_e463, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6291_: f32;
var phi_6292_: vec3<f32>;
var phi_6293_: f32;
let _e467 = (*c_5);
let _e471 = given.uTouch[0u];
(*c_5) = (min(_e467, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e471)));
let _e475 = (*c_5);
let _e478 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e475, vec3((1f + (select(1.1f, 0.7f, (_e478 < 0f)) * _e478)))), vec3<f32>(0f, 0f, 0f));
let _e486 = (*c_5);
param_2 = _e486;
let _e487 = worldLight_f((&param_2));
let _e490 = given.uTouch[3u];
phi_6291_ = _e487;
if (_e490 > 0f) {
let _e492 = (*c_5);
(*c_5) = max((_e492 + vec3((_e490 * (1f - (2f * min(_e487, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e500 = (*c_5);
param_3 = _e500;
let _e501 = worldLight_f((&param_3));
phi_6291_ = _e501;
}
let _e503 = phi_6291_;
let _e505 = given.uToned;
if (_e505 > 0f) {
let _e507 = clamp(_e503, 0f, 1f);
if (_e507 < 0.5f) {
let _e511 = given.uTones[0i];
let _e514 = given.uTones[1i];
phi_6292_ = mix(_e511, _e514, vec3(smoothstep(0f, 0.5f, _e507)));
} else {
let _e520 = given.uTones[1i];
let _e523 = given.uTones[2i];
phi_6292_ = mix(_e520, _e523, vec3(smoothstep(0.5f, 1f, _e507)));
}
let _e528 = phi_6292_;
let _e529 = (*c_5);
(*c_5) = mix(_e529, _e528, vec3(_e505));
}
let _e532 = (*c_5);
param_4 = _e532;
let _e533 = worldLight_f((&param_4));
let _e535 = (*c_5);
let _e538 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e533), _e535, vec3((1f + (select(1.2f, 1f, (_e538 < 0f)) * _e538)))), vec3<f32>(0f, 0f, 0f));
let _e548 = given.uMist[3u];
if (_e548 > 0f) {
let _e551 = (*p_1)[1u];
let _e553 = clamp((0.5f + _e551), 0f, 1f);
let _e555 = given.uMistFrom;
if (_e555 < 0f) {
phi_6293_ = mix(1f, (1f - _e553), -(_e555));
} else {
phi_6293_ = mix(1f, _e553, _e555);
}
let _e562 = phi_6293_;
let _e563 = (*c_5);
let _e565 = given.uMist;
(*c_5) = mix(_e563, _e565.xyz, vec3(clamp((_e548 * mix(1f, (1.4f * _e562), abs(_e555))), 0f, 1f)));
}
let _e574 = (*c_5);
let _e576 = given.uEdge;
let _e577 = (*p_1);
return (_e574 * (1f - (_e576 * smoothstep(0.3f, 1.05f, length((_e577 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e463 = (*light);
(*light) = max(_e463, vec3<f32>(0f, 0f, 0f));
let _e465 = (*light);
let _e466 = (*light);
let _e470 = (*light);
(*light) = ((_e465 * (vec3<f32>(1f, 1f, 1f) + (_e466 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e470));
let _e473 = (*light);
return pow(_e473, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn gwStep_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e465 = (*x);
let _e466 = (*a);
let _e468 = (*b);
let _e469 = (*a);
let _e472 = clamp(((_e465 - _e466) / (_e468 - _e469)), 0f, 1f);
return ((_e472 * _e472) * (3f - (2f * _e472)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e468 = (*p_2);
let _e469 = floor(_e468);
let _e470 = (*p_2);
let _e471 = fract(_e470);
f = ((_e471 * _e471) * (vec2<f32>(3f, 3f) - (_e471 * 2f)));
param_5 = _e469;
let _e476 = hash21_f((&param_5));
param_6 = (_e469 + vec2<f32>(1f, 0f));
let _e478 = hash21_f((&param_6));
let _e480 = f[0u];
param_7 = (_e469 + vec2<f32>(0f, 1f));
let _e483 = hash21_f((&param_7));
param_8 = (_e469 + vec2<f32>(1f, 1f));
let _e485 = hash21_f((&param_8));
let _e486 = f[0u];
let _e489 = f[1u];
return mix(mix(_e476, _e478, _e480), mix(_e483, _e485, _e486), _e489);
}
fn gwSplash_f(at: ptr<function, vec2<f32>>) -> f32 {
var v: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
let _e476 = given.uHits;
let _e479 = (0.22f + (0.75f * (1f - _e476)));
let _e480 = (*at);
let _e485 = ((_e480 / vec2(_e479)) + vec2<f32>(-0.1f, (0.5f * _e479)));
v = _e485;
let _e486 = length(_e485);
let _e488 = v[0u];
let _e490 = v[1u];
let _e493 = atan2(_e488, (abs(_e490) + 0.05f));
param_9 = vec2<f32>((_e493 * 11f), (_e486 * 9f));
let _e497 = noise_f((&param_9));
param_10 = vec2<f32>((_e493 * 30f), ((_e486 * 40f) + 5f));
let _e503 = noise_f((&param_10));
param_11 = 0.5f;
param_12 = 0.8f;
param_13 = (((_e497 * 0.45f) + (_e503 * 0.55f)) + (0.35f * (0.6f - _e486)));
let _e509 = gwStep_f((&param_11), (&param_12), (&param_13));
param_14 = 0.8f;
param_15 = 0.25f;
param_16 = _e486;
let _e510 = gwStep_f((&param_14), (&param_15), (&param_16));
param_17 = -0.02f;
param_18 = 0.02f;
let _e513 = (*at)[1u];
param_19 = _e513;
let _e514 = gwStep_f((&param_17), (&param_18), (&param_19));
let _e516 = (*at);
let _e517 = (*at);
let _e518 = dot(_e516, _e517);
return ((((_e509 * _e510) * _e514) + (0.5f * exp((_e518 * -40f)))) * _e476);
}
fn gwIn_f(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
var param_22: f32;
let _e467 = (*px);
let _e469 = (*px);
param_20 = _e469;
param_21 = -(_e467);
let _e470 = (*d);
param_22 = _e470;
let _e471 = gwStep_f((&param_20), (&param_21), (&param_22));
return _e471;
}
fn gwBell_f(x_1: ptr<function, f32>) -> f32 {
let _e463 = (*x_1);
let _e465 = (*x_1);
return exp((-(_e463) * _e465));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e463 = (*n);
return fract((sin((_e463 * 127.1f)) * 43758.547f));
}
fn gwNear_f(col: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, light_1: ptr<function, vec3<f32>>, px_1: ptr<function, f32>) {
var param_23: f32;
var e: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var crown: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var d_1: vec2<f32>;
var g: vec2<f32>;
var param_34: f32;
var param_35: f32;
var phi_5985_: i32;
var phi_3243_: bool;
var phi_5986_: i32;
var phi_3434_: bool;
phi_5985_ = 0i;
loop {
let _e484 = phi_5985_;
let _e485 = (_e484 < 4i);
phi_3243_ = _e485;
if _e485 {
let _e488 = given.uOwn[6i];
phi_3243_ = (max(-(_e488), 0f) < 0.5f);
}
let _e493 = phi_3243_;
if _e493 {
let _e494 = f32(_e484);
param_23 = (_e494 + 5f);
let _e496 = hash11_f((&param_23));
let _e498 = given.uTime;
let _e506 = gwSnow;
let _e509 = gwSnow;
let _e511 = (((0.0045f + (0.0012f * _e494)) * (1f - _e506)) + (0.00001f * _e509));
let _e512 = (*p_3);
let _e524 = (_e512 - vec2<f32>(((-0.2f + (0.23f * _e494)) + (0.12f * sin(((_e498 * (0.035f + (0.02f * _e496))) + (_e494 * 2.1f))))), ((-0.29f - ((0.035f * _e494) * _e496)) - (0.02f * _e494))));
e = _e524;
let _e525 = (*light_1);
let _e528 = e[1u];
param_24 = ((_e528 + (0.6f * _e511)) * 499.99997f);
let _e532 = gwBell_f((&param_24));
let _e535 = e[0u];
param_25 = (_e535 * 40f);
let _e537 = gwBell_f((&param_25));
let _e539 = (*col);
(*col) = (_e539 + (((_e525 * 0.13f) * _e532) * _e537));
let _e541 = (*col);
let _e542 = (*light_1);
param_26 = (length(_e524) - _e511);
let _e546 = (*px_1);
param_27 = _e546;
let _e547 = gwIn_f((&param_26), (&param_27));
let _e550 = e[1u];
(*col) = mix(_e541, (_e542 * vec3<f32>(0.04f, 0.02f, 0.01f)), vec3((_e547 * step((_e511 * -0.4f), _e550))));
continue;
} else {
break;
}
continuing {
phi_5985_ = (_e484 + 1i);
}
}
let _e558 = given.uOwn[6i];
let _e559 = abs(_e558);
let _e563 = given.uOwn[5i];
let _e565 = max(-(_e563), 0f);
let _e569 = min((0.75f * (_e559 + _e565)), 0.9f);
let _e572 = given.uTime;
let _e577 = vec2<f32>(((-0.69f - _e569) + (0.004f * sin((_e572 * 0.3f)))), 0.27f);
crown = _e577;
let _e578 = (*p_3);
let _e579 = (_e578 - _e577);
let _e580 = gwHigh;
let _e582 = (vec3<f32>(0.008f, 0.011f, 0.009f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e580));
let _e584 = (*p_3)[1u];
let _e585 = (_e584 + 0.55f);
let _e586 = (_e585 * 1.2195122f);
let _e588 = (*p_3)[0u];
let _e591 = crown[0u];
let _e597 = (_e588 - mix((-0.9f - _e569), _e591, (((_e586 * _e586) * 0.6f) + (_e585 * 0.4878049f))));
let _e598 = (*col);
let _e599 = (*light_1);
param_28 = 0f;
param_29 = -0.012f;
param_30 = _e597;
let _e601 = gwStep_f((&param_28), (&param_29), (&param_30));
param_31 = ((abs(_e597) - 0.016f) + (_e585 * 0.006097561f));
let _e608 = (*px_1);
param_32 = _e608;
let _e609 = gwIn_f((&param_31), (&param_32));
(*col) = mix(_e598, (_e582 + ((_e599 * 0.1f) * _e601)), vec3((_e609 * step(_e586, 1f))));
phi_5986_ = 0i;
loop {
let _e615 = phi_5986_;
let _e616 = (_e615 < 11i);
phi_3434_ = _e616;
if _e616 {
phi_3434_ = (dot(_e579, _e579) < 0.17f);
}
let _e620 = phi_3434_;
if _e620 {
let _e621 = f32(_e615);
param_33 = (_e621 + 1f);
let _e623 = hash11_f((&param_33));
let _e632 = (((-0.75f + (0.465f * _e621)) + (0.2f * _e623)) + (0.02f * sin(((_e572 * 0.5f) + _e621))));
let _e634 = (0.26f + (0.12f * _e623));
let _e637 = vec2<f32>(cos(_e632), sin(_e632));
d_1 = _e637;
let _e640 = d_1[1u];
let _e643 = d_1[0u];
g = vec2<f32>(dot(_e579, _e637), dot(_e579, vec2<f32>(-(_e640), _e643)));
let _e648 = g[1u];
let _e649 = d_1[0u];
let _e653 = g[0u];
let _e655 = g[0u];
let _e657 = d_1[0u];
let _e662 = g[0u];
let _e664 = clamp((_e662 / _e634), 0f, 1f);
let _e671 = ((0.055f * sqrt(clamp((_e664 * 3f), 0f, 1f))) * (1f - (_e664 * _e664)));
let _e672 = g[0u];
let _e673 = abs((_e648 + (((select(-1.5f, 1.5f, (_e649 >= 0f)) * _e653) * _e655) * (0.4f + abs(_e657)))));
let _e690 = g[0u];
let _e692 = g[0u];
let _e696 = (*col);
let _e697 = (*light_1);
param_34 = max(min((_e673 - 0.002f), max((_e673 - _e671), ((abs((fract(((_e672 - (_e673 * 0.9f)) * 80f)) - 0.5f)) * 0.0125f) - (0.0022f * (1f - (_e673 / max(_e671, 0.001f))))))), max(-(_e690), (_e692 - _e634)));
let _e702 = (*px_1);
param_35 = _e702;
let _e703 = gwIn_f((&param_34), (&param_35));
(*col) = mix(_e696, (_e582 + (((_e697 * 0.035f) * _e623) * vec3<f32>(0.8f, 1f, 0.4f))), vec3(_e703));
continue;
} else {
break;
}
continuing {
phi_5986_ = (_e615 + 1i);
}
}
return;
}
fn gwNoise_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f_1: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
let _e469 = (*q_1);
i = floor(_e469);
let _e471 = (*q_1);
let _e472 = fract(_e471);
f_1 = ((_e472 * _e472) * (vec2<f32>(3f, 3f) - (_e472 * 2f)));
let _e478 = i[1u];
let _e482 = (_e478 - (floor((_e478 / 64f)) * 64f));
let _e483 = i[1u];
let _e484 = (_e483 + 1f);
let _e488 = (_e484 - (floor((_e484 / 64f)) * 64f));
let _e490 = i[0u];
param_36 = vec2<f32>(_e490, _e482);
let _e492 = hash21_f((&param_36));
let _e493 = i[0u];
param_37 = vec2<f32>((_e493 + 1f), _e482);
let _e496 = hash21_f((&param_37));
let _e498 = f_1[0u];
let _e500 = i[0u];
param_38 = vec2<f32>(_e500, _e488);
let _e502 = hash21_f((&param_38));
let _e503 = i[0u];
param_39 = vec2<f32>((_e503 + 1f), _e488);
let _e506 = hash21_f((&param_39));
let _e507 = f_1[0u];
let _e510 = f_1[1u];
return mix(mix(_e492, _e496, _e498), mix(_e502, _e506, _e507), _e510);
}
fn gwPour_f(x_2: ptr<function, f32>, h_1: ptr<function, f32>, k: ptr<function, f32>, full: ptr<function, f32>, px_2: ptr<function, f32>) -> vec2<f32> {
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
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
var phi_5955_: f32;
var phi_5954_: i32;
var local: f32;
var local_1: f32;
let _e489 = (*full);
let _e492 = (*h_1);
let _e496 = (*h_1);
let _e497 = sqrt(_e496);
let _e499 = given.uTime;
let _e506 = (((_e499 - (floor((_e499 / 3200f)) * 3200f)) * 0.4f) - (_e497 * 1.35f));
let _e507 = (*x_2);
let _e509 = (*k);
param_40 = vec2<f32>(((_e507 * 90f) + (_e509 * 7f)), (_e506 * 2f));
let _e514 = gwNoise_f((&param_40));
let _e516 = (*x_2);
let _e518 = (*k);
param_41 = vec2<f32>(((_e516 * 230f) + (_e518 * 5f)), (_e506 * 4f));
let _e523 = gwNoise_f((&param_41));
let _e525 = ((_e514 * 0.55f) + (_e523 * 0.45f));
let _e526 = (*x_2);
param_42 = 1f;
param_43 = 0.45f;
param_44 = (abs(_e526) / ((0.02f + (0.055f * _e489)) * (1f + (0.4f * _e492))));
let _e529 = gwStep_f((&param_42), (&param_43), (&param_44));
let _e530 = (*h_1);
param_45 = 0f;
param_46 = 0.05f;
param_47 = (_e530 - (0.03f * _e525));
let _e533 = gwStep_f((&param_45), (&param_46), (&param_47));
let _e535 = (*h_1);
let _e540 = (*full);
let _e542 = (*h_1);
param_48 = (0.42f + (0.3f * clamp((_e535 * 1.5f), 0f, 1f)));
param_49 = 0.75f;
param_50 = (_e525 + ((0.35f * _e540) * exp((_e542 * -6f))));
let _e548 = gwStep_f((&param_48), (&param_49), (&param_50));
let _e550 = (*full);
let _e554 = (*h_1);
phi_5955_ = 0f;
phi_5954_ = 0i;
loop {
let _e560 = phi_5955_;
let _e562 = phi_5954_;
local = _e560;
if (_e562 < 2i) {
let _e564 = (_e562 == 0i);
let _e565 = select(0.007f, 0.012f, _e564);
let _e566 = select(20f, 8f, _e564);
let _e567 = (*x_2);
let _e570 = floor(((_e567 / _e565) + 40f));
let _e571 = f32(_e562);
let _e574 = (*k);
param_51 = vec2<f32>((_e570 + (_e571 * 31f)), (_e574 + 2f));
let _e577 = hash21_f((&param_51));
let _e580 = ((_e506 + (_e577 * 3f)) * _e566);
let _e581 = floor(_e580);
let _e588 = (*k);
param_52 = vec2<f32>(((_e581 - (floor((_e581 / 64f)) * 64f)) + (64f * _e571)), (_e570 + (_e588 * 3f)));
let _e592 = hash21_f((&param_52));
let _e594 = fract((_e592 * 57.31f));
let _e596 = fract((_e592 * 913.7f));
let _e606 = (*x_2);
let _e618 = (*full);
param_53 = 0f;
param_54 = 0.3f;
param_55 = ((((0.12f + _e618) * _e529) * 1.15f) - (_e592 * 0.95f));
let _e624 = gwStep_f((&param_53), (&param_54), (&param_55));
let _e625 = ((_e565 * (0.1f + ((0.2f * _e594) * _e594))) * _e624);
let _e626 = (*px_2);
let _e628 = max((_e626 * 0.7f), 0.00001f);
param_56 = (_e625 - _e628);
param_57 = (_e625 + _e628);
param_58 = length(vec2<f32>((((fract((_e606 / _e565)) - 0.5f) + (0.5f * (_e596 - 0.5f))) * _e565), ((((((fract(_e580) - 0.5f) + (0.35f * (_e594 - 0.5f))) * 2f) * _e497) / (_e566 * 1.35f)) / (1.7f + (2f * _e596)))));
let _e636 = gwStep_f((&param_56), (&param_57), (&param_58));
param_59 = 0.02f;
param_60 = 0.2f;
let _e641 = (*h_1);
param_61 = _e641;
let _e642 = gwStep_f((&param_59), (&param_60), (&param_61));
local_1 = (_e560 + ((((1f - _e636) * clamp((_e625 / _e628), 0f, 1f)) * _e642) * (0.45f + (0.55f * _e596))));
continue;
} else {
break;
}
continuing {
let _e655 = local_1;
phi_5955_ = _e655;
phi_5954_ = (_e562 + 1i);
}
}
let _e650 = local;
return vec2<f32>(((((_e529 * _e533) * _e548) * (0.3f + (0.7f * _e550))) * exp((_e554 * -1.1f))), min(_e650, 1f));
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e463 = (*x_3);
let _e465 = (clamp(_e463, 0f, 1f) * 15f);
let _e467 = i32(floor(_e465));
let _e470 = given.uBands[_e467];
let _e475 = given.uBands[min((_e467 + 1i), 15i)];
return mix(_e470, _e475, fract(_e465));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_342_: bool;
var phi_349_: bool;
var phi_356_: bool;
let _e464 = (*uv)[0u];
let _e465 = (_e464 < 0f);
phi_342_ = _e465;
if !(_e465) {
let _e467 = (*uv)[0u];
phi_342_ = (_e467 > 1f);
}
let _e470 = phi_342_;
phi_349_ = _e470;
if !(_e470) {
let _e473 = (*uv)[1u];
phi_349_ = (_e473 < 0f);
}
let _e476 = phi_349_;
phi_356_ = _e476;
if !(_e476) {
let _e479 = (*uv)[1u];
phi_356_ = (_e479 > 1f);
}
let _e482 = phi_356_;
if _e482 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e483 = (*uv);
let _e484 = textureSample(uMapT, uMapS, _e483);
return _e484;
}
fn gwFull_f(k_1: ptr<function, f32>) -> f32 {
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
let _e468 = (*k_1);
let _e472 = (_e468 - (floor((_e468 / 24f)) * 24f));
let _e474 = ((_e472 + 0.5f) * 0.041666668f);
param_62 = vec2<f32>(_e474, 0.3f);
let _e476 = piece_f((&param_62));
param_63 = vec2<f32>(_e474, 0.7f);
let _e479 = piece_f((&param_63));
param_64 = (_e472 + 3f);
let _e483 = hash11_f((&param_64));
let _e486 = gwGain;
param_65 = _e474;
let _e488 = band_f((&param_65));
let _e492 = given.uLevel;
let _e495 = given.uLoop;
param_66 = ((fract(((_e474 - _e495) + 0.5f)) - 0.5f) * 16.666668f);
let _e501 = gwBell_f((&param_66));
let _e507 = given.uCue;
let _e510 = gwFlood;
let _e513 = gwDry;
return clamp(((((0.14f + (0.14f * _e483)) + (_e486 * (((0.32f * (_e476.w + _e479.w)) + (0.5f * _e488)) + ((0.3f * _e492) * _e501)))) + (0.3f * _e507)) * ((1f + (0.8f * _e510)) - (0.7f * _e513))), 0f, 1f);
}
fn gwBox_f(o: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, cov: ptr<function, f32>) -> f32 {
var t1_: vec3<f32>;
var t2_: vec3<f32>;
let _e469 = (*d_2);
let _e471 = abs((vec3<f32>(1f, 1f, 1f) / _e469));
let _e472 = (*b_1);
let _e473 = (_e471 * _e472);
let _e475 = (*o);
let _e476 = ((vec3<f32>(-1f, -1f, -1f) / _e469) * _e475);
let _e477 = (_e476 - _e473);
t1_ = _e477;
let _e478 = (_e476 + _e473);
t2_ = _e478;
let _e480 = t1_[0u];
let _e482 = t1_[1u];
let _e485 = t1_[2u];
let _e486 = max(max(_e480, _e482), _e485);
let _e487 = (*d_2);
(*n_1) = ((-(sign(_e487)) * step(_e477.yzx, _e477)) * step(_e477.zxy, _e477));
let _e502 = t2_[0u];
let _e504 = t2_[1u];
let _e507 = t2_[2u];
let _e512 = given.uRes[1u];
let _e515 = (*n_1);
(*cov) = clamp((((min(min(_e502, _e504), _e507) - _e486) * _e512) / (max(_e486, 0.001f) * min(dot((abs(_e515) + (step(_e478, _e478.yzx) * step(_e478, _e478.zxy))), _e471), 8f))), 0f, 1f);
return _e486;
}
fn gwBoxes_f(col_1: ptr<function, vec3<f32>>, q0_: ptr<function, vec2<f32>>, q1_: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>, ts: ptr<function, vec2<f32>>, lit: ptr<function, f32>) {
var bn: vec3<f32>;
var ca: vec2<f32>;
var n_2: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var b_2: vec3<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var phi_2194_: bool;
var phi_2201_: bool;
var phi_5966_: f32;
var phi_5965_: i32;
var phi_5977_: f32;
var phi_5972_: f32;
var phi_5981_: f32;
var phi_5980_: f32;
var phi_5975_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e491 = (*q0_);
let _e492 = length(_e491);
let _e493 = (*q1_);
let _e494 = length(_e493);
let _e496 = (*q0_)[1u];
let _e498 = (*q0_)[0u];
let _e501 = (*turn_1);
let _e502 = (atan2(_e496, (_e498 + 0.00001f)) - _e501);
let _e504 = (*q1_)[1u];
let _e506 = (*q1_)[0u];
let _e509 = (*turn_1);
let _e512 = (((atan2(_e504, (_e506 + 0.00001f)) - _e509) - _e502) + 3.1415927f);
let _e518 = ((_e502 + (_e512 - (floor((_e512 / 6.2831855f)) * 6.2831855f))) - 3.1415927f);
let _e525 = gwB;
let _e526 = !(_e525);
phi_2194_ = _e526;
if _e526 {
phi_2194_ = (min(_e492, _e494) < 1.2f);
}
let _e530 = phi_2194_;
phi_2201_ = _e530;
if _e530 {
phi_2201_ = (max(_e492, _e494) > 0.8f);
}
let _e534 = phi_2201_;
bn = vec3<f32>(0f, 0f, 0f);
phi_5966_ = 1000f;
phi_5965_ = 0i;
phi_5977_ = 0f;
phi_5972_ = 0f;
loop {
let _e536 = phi_5966_;
let _e538 = phi_5965_;
let _e540 = phi_5977_;
let _e542 = phi_5972_;
local_2 = _e536;
local_3 = _e536;
local_4 = _e542;
local_5 = _e542;
local_6 = _e542;
local_7 = _e542;
local_8 = _e540;
if ((_e538 < 8i) && _e534) {
let _e547 = (floor((min(_e502, _e518) * 3.8197186f)) + (0.5f * f32(_e538)));
if (_e547 > ((max(_e502, _e518) * 3.8197186f) + 0.9f)) {
break;
}
let _e550 = (fract(_e547) > 0.25f);
let _e551 = (_e547 * 0.2617994f);
let _e552 = (*turn_1);
let _e555 = (*turn_1);
let _e558 = vec2<f32>(cos((_e551 + _e552)), sin((_e551 + _e555)));
ca = _e558;
let _e559 = gwRo;
let _e565 = ca[0u];
let _e567 = gwRo[1u];
let _e570 = ca[1u];
let _e572 = gwRo[0u];
let _e576 = gwRo[2u];
let _e579 = gwRd;
let _e582 = ca[0u];
let _e584 = gwRd[1u];
let _e586 = ca[1u];
let _e588 = gwRd[0u];
let _e592 = gwRd[2u];
let _e593 = vec3<f32>(dot(_e579.xy, _e558), ((_e582 * _e584) - (_e586 * _e588)), _e592);
param_67 = vec3<f32>((dot(_e559.xy, _e558) - select(0.93f, 1.03f, _e550)), ((_e565 * _e567) - (_e570 * _e572)), (_e576 - 0.15f));
param_68 = (_e593 + (step(abs(_e593), vec3<f32>(0.00001f, 0.00001f, 0.00001f)) * 0.00002f));
param_69 = select(vec3<f32>(0.075f, 0.06f, 0.138f), vec3<f32>(0.1f, 0.012f, 0.18f), vec3(_e550));
let _e600 = gwBox_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
let _e601 = param_70;
n_2 = _e601;
let _e602 = param_71;
phi_5981_ = _e536;
phi_5980_ = _e540;
phi_5975_ = _e542;
if ((_e602 > 0f) && (_e600 < _e536)) {
let _e607 = n_2[0u];
let _e610 = n_2[1u];
let _e611 = ca[1u];
let _e613 = ca[0u];
let _e616 = ((_e558 * _e607) + (vec2<f32>(-(_e611), _e613) * _e610));
let _e618 = n_2[2u];
bn = vec3<f32>(_e616.x, _e616.y, _e618);
phi_5981_ = _e600;
phi_5980_ = _e602;
phi_5975_ = (_e547 - (floor((_e547 / 24f)) * 24f));
}
let _e627 = phi_5981_;
let _e629 = phi_5980_;
let _e631 = phi_5975_;
local_9 = _e627;
local_10 = _e629;
local_11 = _e631;
continue;
} else {
break;
}
continuing {
let _e736 = local_9;
phi_5966_ = _e736;
phi_5965_ = (_e538 + 1i);
let _e740 = local_10;
phi_5977_ = _e740;
let _e743 = local_11;
phi_5972_ = _e743;
}
}
let _e634 = local_2;
if (_e634 > 100f) {
return;
}
let _e636 = gwRo;
let _e637 = gwRd;
let _e639 = local_3;
let _e641 = (_e636 + (_e637 * _e639));
b_2 = _e641;
let _e643 = length(_e641.xy);
let _e646 = b_2[2u];
let _e649 = local_4;
let _e652 = local_5;
param_72 = vec2<f32>((_e643 * 70f), (5f * (_e646 + _e652)));
let _e656 = noise_f((&param_72));
param_73 = 0.1f;
param_74 = 0f;
param_75 = abs((fract((_e643 * 17f)) - 0.5f));
let _e661 = gwStep_f((&param_73), (&param_74), (&param_75));
let _e665 = gwHigh;
let _e668 = bn[1u];
let _e672 = gwSun;
let _e673 = (*lit);
let _e676 = bn;
let _e678 = (*ts);
let _e682 = (0.2f + _e656);
let _e688 = (*lit);
let _e690 = gwMoss;
let _e698 = local_6;
let _e700 = local_7;
param_76 = ((_e641.zy * vec2<f32>(14f, 9f)) + vec2<f32>(_e698, _e700));
let _e703 = noise_f((&param_76));
let _e704 = gwMoss;
param_77 = 0.5f;
param_78 = 0.75f;
param_79 = (_e703 + (0.3f * _e704));
let _e707 = gwStep_f((&param_77), (&param_78), (&param_79));
let _e708 = gwMoss;
let _e714 = gwIce;
let _e715 = gwSnow;
param_80 = 0.2f;
param_81 = 0.6f;
let _e716 = bn[1u];
param_82 = _e716;
let _e717 = gwStep_f((&param_80), (&param_81), (&param_82));
let _e721 = (*col_1);
let _e723 = b_2[1u];
let _e724 = gwYr;
param_83 = -0.002f;
param_84 = 0.002f;
param_85 = (_e723 - _e724);
let _e726 = gwStep_f((&param_83), (&param_84), (&param_85));
let _e728 = local_8;
(*col_1) = mix(_e721, mix(mix((((mix(vec3<f32>(0.005f, 0.005f, 0.005f), vec3<f32>(0.03f, 0.024f, 0.016f), vec3((_e656 * _e656))) + ((_e665 * 0.1f) * clamp(_e668, 0f, 1f))) + ((((_e672 * _e673) * 0.16f) * clamp(dot(_e676.xy, _e678), 0f, 1f)) * _e682)) * (1f - (0.6f * _e661))), ((vec3<f32>(0.03f, 0.045f, 0.01f) * ((0.3f + _e688) + (0.3f * _e690))) * _e682), vec3((_e707 * (0.45f + (0.5f * _e708))))), _e714, vec3((_e715 * _e717))), vec3((_e728 * _e726)));
return;
}
fn gwTimber_f(o_1: ptr<function, gwWood>, to: ptr<function, vec2<f32>>, near: ptr<function, f32>, moss: ptr<function, f32>) -> vec3<f32> {
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var phi_5951_: vec3<f32>;
var phi_5952_: f32;
let _e475 = (*o_1).along;
let _e478 = (*o_1).u;
param_86 = vec2<f32>((_e475 * 7f), ((_e478 * 4f) + 20f));
let _e482 = noise_f((&param_86));
let _e484 = (*o_1).along;
let _e486 = (*o_1).u;
param_87 = vec2<f32>((_e484 * 26f), (_e486 * 9f));
let _e489 = noise_f((&param_87));
let _e491 = ((_e482 * 0.6f) + (_e489 * 0.4f));
let _e492 = (*o_1).u;
let _e494 = (*o_1).n;
let _e495 = (*to);
let _e498 = clamp((_e492 * dot(_e494, _e495)), 0f, 1f);
let _e499 = (*o_1).u;
let _e502 = (*o_1).n[1u];
let _e503 = (_e499 * _e502);
let _e506 = mix(vec3<f32>(0.003f, 0.003f, 0.003f), vec3<f32>(0.02f, 0.015f, 0.01f), vec3((_e491 * _e491)));
let _e507 = gwB;
phi_5951_ = _e506;
if _e507 {
let _e509 = (*near);
phi_5951_ = ((_e506 * 1.5f) + ((vec3<f32>(0.085f, 0.045f, 0.022f) * _e509) * _e491));
}
let _e514 = phi_5951_;
let _e515 = gwHigh;
let _e521 = gwSun;
let _e522 = (*near);
let _e524 = gwB;
if _e524 {
phi_5952_ = (((0.7f * _e498) * _e498) * (0.2f + _e491));
} else {
phi_5952_ = ((2.2f * pow(_e498, 7f)) * _e491);
}
let _e533 = phi_5952_;
let _e538 = (*near);
let _e540 = gwMoss;
let _e544 = (*moss);
let _e547 = gwMoss;
param_88 = 0.35f;
param_89 = 0.6f;
param_90 = ((_e491 + (0.3f * _e503)) + (0.25f * _e547));
let _e550 = gwStep_f((&param_88), (&param_89), (&param_90));
let _e552 = gwMoss;
let _e558 = gwIce;
let _e559 = gwSnow;
param_91 = 0.1f;
param_92 = 0.5f;
param_93 = (_e503 + (0.35f * (_e491 - 0.5f)));
let _e563 = gwStep_f((&param_91), (&param_92), (&param_93));
return mix(mix(((_e514 + (((_e515 * 0.07f) * clamp(_e503, 0f, 1f)) * _e491)) + ((_e521 * _e522) * _e533)), (mix(vec3<f32>(0.005f, 0.01f, 0.002f), vec3<f32>(0.04f, 0.065f, 0.008f), vec3(_e491)) * ((0.15f + _e538) + (0.5f * _e540))), vec3(((_e544 * _e550) * (0.45f + (0.55f * _e552))))), _e558, vec3((_e559 * _e563)));
}
fn gwOpen_f(ds: ptr<function, f32>) -> vec3<f32> {
var n_3: vec3<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var g_1: vec3<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var sl: vec2<f32>;
var rr: vec3<f32>;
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
var phi_5956_: f32;
var phi_5962_: f32;
var phi_5960_: vec3<f32>;
var phi_5963_: vec3<f32>;
let _e503 = gwRd;
let _e504 = normalize(_e503);
n_3 = _e504;
let _e506 = n_3[1u];
let _e508 = gwRd[0u];
let _e510 = gwRd[2u];
let _e511 = (_e508 / _e510);
let _e512 = (*ds);
let _e517 = (*ds);
let _e523 = gwWarm;
let _e524 = (((exp((_e512 * -3f)) * 0.75f) + (exp((_e517 * -9f)) * 1.6f)) * _e523);
let _e525 = gwLow;
let _e526 = gwHigh;
param_94 = -0.03f;
param_95 = 0.4f;
param_96 = _e506;
let _e527 = gwStep_f((&param_94), (&param_95), (&param_96));
let _e530 = gwSun;
let _e534 = gwSun;
param_97 = 0.034f;
param_98 = 0.03f;
let _e536 = (*ds);
param_99 = _e536;
let _e537 = gwStep_f((&param_97), (&param_98), (&param_99));
param_100 = vec2<f32>((_e511 * 6f), 1f);
let _e542 = noise_f((&param_100));
param_101 = vec2<f32>((_e511 * 31f), 2f);
let _e547 = noise_f((&param_101));
let _e550 = (_e511 * 9f);
let _e551 = (_e550 + 0.3f);
param_102 = floor(_e551);
let _e553 = hash11_f((&param_102));
let _e557 = ((fract(_e551) - 0.3f) - (0.4f * _e553));
let _e571 = given.uOwn[6i];
let _e576 = (max(((0.03f + (0.045f * _e542)) + (0.024f * _e547)), (((0.1f + (0.07f * fract((_e553 * 7.3f)))) * step(0.5f, _e553)) * (1f - ((_e557 * _e557) * 44f)))) * (1f - (0.95f * max(-(_e571), 0f))));
let _e577 = max(_e571, 0f);
let _e578 = (_e577 > 0f);
phi_5962_ = _e576;
if _e578 {
let _e580 = gwSd[0u];
let _e582 = gwSd[2u];
param_103 = vec2<f32>((_e506 * 7f), 3f);
let _e587 = noise_f((&param_103));
param_104 = vec2<f32>(floor((_e506 * 22f)), 9f);
let _e594 = noise_f((&param_104));
param_105 = vec2<f32>((_e506 * 70f), (_e511 * 30f));
let _e601 = noise_f((&param_105));
let _e604 = ((((_e511 - (_e580 / _e582)) + (0.05f * (_e587 - 0.5f))) + (0.04f * (_e594 - 0.5f))) + (0.02f * (_e601 - 0.5f)));
if (_e604 > 0f) {
phi_5956_ = (2.6f * (_e604 - 0.1f));
} else {
phi_5956_ = (-2.6f * (_e604 + 0.15f));
}
let _e611 = phi_5956_;
param_106 = vec2<f32>((_e511 * 5f), 2f);
let _e615 = noise_f((&param_106));
phi_5962_ = max(_e576, ((_e577 * _e611) * (0.9f + (0.3f * _e615))));
}
let _e621 = phi_5962_;
let _e622 = gwHigh;
let _e624 = gwLow;
let _e626 = gwMist;
let _e631 = gwSun;
let _e635 = gwIce;
let _e636 = gwSnow;
let _e639 = mix((mix((_e622 * vec3<f32>(0.3f, 0.4f, 0.3f)), (_e624 * 0.75f), vec3((0.3f + (0.4f * _e626)))) + ((_e631 * _e524) * 0.3f)), _e635, vec3((_e636 * 0.5f)));
phi_5960_ = _e639;
if _e578 {
param_107 = vec2<f32>((_e550 + (2f * _e506)), (_e506 * 24f));
let _e645 = noise_f((&param_107));
param_108 = 0.02f;
param_109 = 0.2f;
param_110 = _e506;
let _e647 = gwStep_f((&param_108), (&param_109), (&param_110));
phi_5960_ = (_e639 * (1f - (((_e577 * 0.75f) * _e645) * _e647)));
}
let _e652 = phi_5960_;
param_111 = (_e506 - _e621);
param_112 = 0.003f;
let _e654 = gwIn_f((&param_111), (&param_112));
let _e656 = mix(((mix(_e525, _e526, vec3(_e527)) + ((_e530 * _e524) * 0.75f)) + ((_e534 * 5f) * _e537)), _e652, vec3(_e654));
if (_e506 > -0.001f) {
return _e656;
}
let _e658 = gwYr;
let _e660 = gwRo[1u];
let _e663 = gwRd[1u];
let _e665 = ((_e658 - _e660) / min(_e663, -0.0001f));
let _e670 = gwRo;
let _e671 = gwRd;
let _e673 = (_e670 + (_e671 * _e665));
g_1 = _e673;
let _e675 = g_1[0u];
let _e678 = given.uTime;
let _e682 = g_1[2u];
let _e684 = vec2<f32>(((_e675 * 2f) - (_e678 * 0.12f)), (_e682 * 5f));
param_113 = _e684;
let _e685 = noise_f((&param_113));
let _e686 = (_e685 - 0.5f);
param_114 = ((_e684 * vec2<f32>(2.6f, 2.2f)) + vec2<f32>(0f, 9f));
let _e689 = noise_f((&param_114));
let _e690 = (_e689 - 0.5f);
let _e691 = g_1[0u];
let _e695 = g_1[2u];
param_115 = vec2<f32>(((_e691 * 26f) - (_e678 * 0.5f)), (_e695 * 60f));
let _e698 = noise_f((&param_115));
let _e710 = given.uLow;
sl = ((vec2<f32>((0.5f * (_e686 + _e690)), ((_e686 + (_e690 * 0.9f)) + ((_e698 - 0.5f) * 0.35f))) * (0.2f + (0.12f * _e710))) * (1f / (1f + ((0.3f * _e665) * _e665))));
let _e716 = sl[0u];
let _e719 = sl[1u];
let _e723 = normalize(reflect(_e504, normalize(vec3<f32>((_e716 * 0.6f), 1f, _e719))));
rr = _e723;
let _e725 = sl[1u];
let _e734 = gwLow;
let _e735 = gwHigh;
param_116 = -0.02f;
param_117 = 0.4f;
let _e737 = rr[1u];
param_118 = _e737;
let _e738 = gwStep_f((&param_116), (&param_117), (&param_118));
param_119 = 0.03f;
param_120 = 0.09f;
let _e741 = rr[1u];
param_121 = _e741;
let _e742 = gwStep_f((&param_119), (&param_120), (&param_121));
let _e744 = mix((_e652 * 0.6f), mix(_e734, _e735, vec3(_e738)), vec3(_e742));
let _e745 = g_1[2u];
let _e748 = rr[2u];
let _e755 = g_1[2u];
phi_5963_ = _e744;
if (_e755 < 0.1f) {
param_122 = 1.06f;
param_123 = 0.98f;
param_124 = length((_e673 + (_e723 * ((0.1f - _e745) / max(_e748, 0.05f)))).xy);
let _e757 = gwStep_f((&param_122), (&param_123), (&param_124));
phi_5963_ = (_e744 * (1f - (0.9f * _e757)));
}
let _e762 = phi_5963_;
let _e763 = gwSd;
let _e765 = clamp(dot(_e723, _e763), 0f, 1f);
let _e766 = (*ds);
let _e772 = gwHigh;
let _e782 = given.uHigh;
let _e786 = ((pow(_e765, 60f) * 0.5f) + (pow(_e765, 300f) * (2.2f + (3f * _e782))));
let _e787 = gwSun;
let _e788 = gwWarm;
let _e796 = g_1[2u];
param_125 = ((_e796 + 0.03f) * 14.285714f);
let _e799 = gwBell_f((&param_125));
let _e800 = g_1[0u];
param_126 = ((_e800 - 0.6f) * 2.5f);
let _e803 = gwBell_f((&param_126));
let _e806 = given.uLevel;
let _e810 = gwSun;
let _e812 = gwHigh;
let _e814 = gwWarm;
param_127 = 0f;
param_128 = 0.012f;
param_129 = -(_e506);
let _e822 = gwStep_f((&param_127), (&param_128), (&param_129));
return mix(_e656, ((((mix(vec3<f32>(0.004f, 0.016f, 0.014f), vec3<f32>(0.016f, 0.045f, 0.03f), vec3(_e685)) * (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e772 * 2f))) + (_e762 * (0.05f + (0.95f * pow((1f - clamp((abs(_e506) + (0.4f * _e725)), 0f, 1f)), 5f))))) + (((_e787 * _e788) * _e786) / vec3((1f + (0.35f * _e786))))) + (((((((_e810 * exp((_e766 * -1.2f))) + _e812) * _e814) * ((_e799 * _e803) * clamp((0.2f + _e806), 0f, 1f))) * _e698) * _e698) * 3f)), vec3(_e822));
}
fn gwTown_f(q_2: ptr<function, vec2<f32>>, w: ptr<function, vec3<f32>>, px_3: ptr<function, f32>, shade: ptr<function, f32>, light_2: ptr<function, vec3<f32>>, water: ptr<function, f32>) -> vec3<f32> {
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: f32;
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
var param_168: vec2<f32>;
var param_169: f32;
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
var param_182: vec2<f32>;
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
var param_204: vec2<f32>;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var phi_5984_: vec3<f32>;
var phi_5982_: vec3<f32>;
let _e549 = (*q_2)[1u];
let _e550 = (_e549 - -0.13f);
let _e552 = (*w)[0u];
let _e554 = (*w)[1u];
let _e557 = given.uOwn[6i];
let _e559 = max(-(_e557), 0f);
let _e560 = (1.5f * _e559);
let _e562 = gwLow;
let _e563 = gwSun;
let _e566 = gwHigh;
let _e568 = (*q_2)[0u];
param_130 = 0f;
param_131 = 0.6f;
param_132 = (_e550 + (0.12f * _e568));
let _e571 = gwStep_f((&param_130), (&param_131), (&param_132));
let _e574 = (*q_2)[0u];
let _e577 = given.uTime;
param_133 = vec2<f32>(((_e574 * 1.6f) + (_e577 * 0.004f)), (_e550 * 9f));
let _e582 = noise_f((&param_133));
let _e584 = (*q_2)[0u];
param_134 = vec2<f32>(((_e584 * 4f) + (_e577 * 0.006f)), ((_e550 * 23f) + 4f));
let _e591 = noise_f((&param_134));
let _e594 = gwSun;
let _e596 = gwLow;
param_135 = 0.48f;
param_136 = 0.85f;
param_137 = ((_e582 * 0.6f) + (_e591 * 0.4f));
let _e599 = gwStep_f((&param_135), (&param_136), (&param_137));
let _e602 = mix(mix((_e562 + (_e563 * 0.12f)), _e566, vec3(_e571)), ((_e594 * 0.55f) + (_e596 * 0.4f)), vec3((_e599 * 0.6f)));
let _e603 = (_e559 > 0f);
phi_5984_ = _e602;
if _e603 {
let _e604 = (*q_2);
let _e606 = length((_e604 - vec2<f32>(0.5f, 0.16f)));
let _e607 = gwSun;
let _e609 = gwWarm;
param_138 = 0.085f;
param_139 = 0.082f;
param_140 = _e606;
let _e615 = gwStep_f((&param_138), (&param_139), (&param_140));
let _e617 = gwMist;
phi_5984_ = (_e602 + (((_e607 * _e559) * _e609) * ((0.4f * exp((_e606 * -4f))) + ((1.4f * _e615) * (1f - (0.75f * _e617))))));
}
let _e625 = phi_5984_;
let _e627 = (1f - (0.9f * _e559));
let _e632 = (*q_2)[0u];
param_141 = vec2<f32>((_e632 * 4f), 5f);
let _e635 = noise_f((&param_141));
let _e639 = (*q_2)[0u];
param_142 = vec2<f32>((_e639 * 34f), 8f);
let _e642 = noise_f((&param_142));
let _e645 = (*light_2);
let _e647 = gwLow;
let _e650 = gwMist;
let _e656 = (*q_2);
param_143 = (_e656 * vec2<f32>(60f, 80f));
let _e658 = noise_f((&param_143));
let _e661 = (mix((_e645 * vec3<f32>(0.12f, 0.17f, 0.05f)), _e647, vec3(clamp(((0.25f + (_e550 * 2f)) + (0.4f * _e650)), 0f, 1f))) * (0.8f + (0.4f * _e658)));
phi_5982_ = _e661;
if _e603 {
let _e662 = (*q_2)[0u];
param_144 = vec2<f32>(((_e662 * 6f) + (0.05f * _e577)), (_e550 * 160f));
let _e668 = noise_f((&param_144));
param_145 = 0f;
param_146 = -0.02f;
param_147 = _e550;
let _e669 = gwStep_f((&param_145), (&param_146), (&param_147));
let _e670 = (_e668 * _e669);
let _e671 = (*q_2)[0u];
let _e672 = (_e671 - 0.5f);
let _e674 = gwLow;
let _e675 = gwHigh;
param_148 = 0f;
param_149 = -0.2f;
param_150 = _e550;
let _e676 = gwStep_f((&param_148), (&param_149), (&param_150));
let _e683 = gwSun;
let _e684 = gwWarm;
let _e694 = gwMist;
phi_5982_ = mix(_e661, ((mix(_e674, _e675, vec3((_e676 * 0.8f))) * (0.7f + (0.35f * _e670))) + ((((_e683 * _e684) * (0.25f + ((0.7f * _e670) * _e670))) * exp(((_e672 * -7.142857f) * (_e672 * 7.142857f)))) * (1f - (0.6f * _e694)))), vec3(_e559));
}
let _e702 = phi_5982_;
let _e703 = gwIce;
let _e704 = gwSnow;
param_151 = (_e550 - (((_e627 * 0.035f) + (((1f - (0.95f * _e559)) * 0.06f) * _e635)) + ((0.02f * _e627) * _e642)));
param_152 = 0.004f;
let _e711 = gwIn_f((&param_151), (&param_152));
let _e713 = mix(_e625, mix(_e702, _e703, vec3(((_e704 * 0.75f) * (1f - _e559)))), vec3(_e711));
let _e718 = (_e552 - (0.62f * floor(((_e552 * 1.6129032f) + 0.5f))));
let _e721 = max((_e554 - 0.24f), 0f);
let _e724 = (length(vec2<f32>(_e718, _e721)) - 0.205f);
let _e728 = (_e554 * 17f);
let _e729 = floor(_e728);
param_153 = _e729;
let _e737 = hash11_f((&param_153));
let _e739 = (((_e552 * 8.5f) + (0.5f * (_e729 - (floor((_e729 / 2f)) * 2f)))) + (0.3f * _e737));
let _e740 = vec2<f32>(_e552, _e554);
param_154 = (_e740 * vec2<f32>(3f, 2.2f));
let _e742 = noise_f((&param_154));
param_155 = (_e740 * 46f);
let _e744 = noise_f((&param_155));
let _e745 = (*water);
param_156 = 0.3f;
param_157 = -0.05f;
param_158 = ((_e554 - _e745) - (0.16f * _e742));
let _e749 = gwStep_f((&param_156), (&param_157), (&param_158));
param_159 = 0.1f;
param_160 = 0.02f;
param_161 = abs((fract((_e728 + 0.5f)) - 0.5f));
let _e754 = gwStep_f((&param_159), (&param_160), (&param_161));
param_162 = 0.06f;
param_163 = 0.01f;
param_164 = abs((fract((_e739 + 0.5f)) - 0.5f));
let _e759 = gwStep_f((&param_162), (&param_163), (&param_164));
param_165 = 0.006f;
param_166 = 0.0015f;
let _e761 = (*px_3);
param_167 = _e761;
let _e762 = gwStep_f((&param_165), (&param_166), (&param_167));
param_168 = vec2<f32>(floor(_e739), _e729);
let _e766 = hash21_f((&param_168));
param_169 = floor((atan2(_e718, (_e721 + 0.001f)) * 7f));
let _e782 = hash11_f((&param_169));
param_170 = 0.065f;
param_171 = 0.06f;
param_172 = _e724;
let _e786 = gwStep_f((&param_170), (&param_171), (&param_172));
let _e795 = gwMoss;
param_173 = 0.4f;
param_174 = 0.75f;
param_175 = (_e742 + (0.25f * _e749));
let _e798 = gwStep_f((&param_173), (&param_174), (&param_175));
let _e802 = (*light_2);
let _e804 = (*shade);
param_176 = 0.675f;
param_177 = 0.705f;
param_178 = _e554;
let _e808 = gwStep_f((&param_176), (&param_177), (&param_178));
let _e812 = (*light_2);
let _e813 = gwHigh;
let _e815 = gwSnow;
let _e819 = (_e554 - (0.76f - _e560));
param_179 = (abs((_e819 + 0.035f)) - 0.018f);
let _e823 = (*px_3);
param_180 = _e823;
let _e824 = gwIn_f((&param_179), (&param_180));
let _e829 = (_e552 - select(1.71f, 0.3f, (_e552 < 1f)));
let _e832 = max(((0.71f - _e560) - _e554), 0f);
let _e833 = (_e829 * 90.90909f);
let _e834 = floor(_e833);
param_181 = (_e834 + 40f);
let _e836 = hash11_f((&param_181));
param_182 = vec2<f32>(((_e834 * 3f) + 9f), (((_e577 - (floor((_e577 / 3200f)) * 3200f)) * 0.7f) - (sqrt(_e832) * 6f)));
let _e848 = gwNoise_f((&param_182));
let _e850 = given.uPhrase;
let _e851 = gwGain;
let _e855 = given.uCue;
let _e858 = gwFlood;
let _e861 = gwDry;
let _e865 = (*px_3);
let _e867 = (*px_3);
param_183 = (0.004f + _e865);
param_184 = (0.003f - _e867);
param_185 = (abs((fract(_e833) - 0.5f)) * 0.011f);
let _e873 = gwStep_f((&param_183), (&param_184), (&param_185));
param_186 = 0.15f;
param_187 = 0.05f;
param_188 = abs(_e829);
let _e875 = gwStep_f((&param_186), (&param_187), (&param_188));
param_189 = 0.35f;
param_190 = 0.8f;
param_191 = ((_e848 + 0.3f) - (0.5f * _e832));
let _e882 = gwStep_f((&param_189), (&param_190), (&param_191));
param_192 = _e836;
param_193 = (_e836 + 0.4f);
param_194 = (clamp(((((0.25f + (_e850 * _e851)) + (0.4f * _e855)) + (0.5f * _e858)) - (0.4f * _e861)), 0f, 1f) * 1.3f);
let _e885 = gwStep_f((&param_192), (&param_193), (&param_194));
let _e888 = gwSun;
let _e890 = gwHigh;
let _e893 = gwWarm;
let _e898 = (*light_2);
param_195 = -0.3f;
param_196 = 0.3f;
param_197 = _e554;
let _e903 = gwStep_f((&param_195), (&param_196), (&param_197));
param_198 = (length(vec2<f32>((_e718 + 0.085f), _e721)) - 0.205f);
let _e905 = (*px_3);
param_199 = _e905;
let _e906 = gwIn_f((&param_198), (&param_199));
param_200 = _e724;
let _e909 = (*px_3);
param_201 = _e909;
let _e910 = gwIn_f((&param_200), (&param_201));
param_202 = _e819;
let _e913 = (*px_3);
param_203 = _e913;
let _e914 = gwIn_f((&param_202), (&param_203));
let _e917 = gwGain;
param_204 = vec2<f32>(((_e552 * 2.2f) - (_e577 * 0.09f)), 4f);
let _e923 = noise_f((&param_204));
param_205 = 0.3f;
param_206 = 0.7f;
param_207 = _e923;
let _e924 = gwStep_f((&param_205), (&param_206), (&param_207));
let _e925 = ((_e850 * _e917) * _e924);
let _e926 = gwSun;
let _e930 = gwHigh;
param_208 = ((abs((_e819 - 0.006f)) - 0.006f) - (0.004f * _e925));
let _e938 = (*px_3);
param_209 = _e938;
let _e939 = gwIn_f((&param_208), (&param_209));
return mix(mix(_e713, mix(mix(mix((((mix((mix(((mix(vec3<f32>(0.5f, 0.37f, 0.24f), vec3<f32>(0.85f, 0.68f, 0.48f), vec3(((0.35f * _e766) + (0.65f * _e742)))) * (0.75f + (0.35f * _e744))) * (1f - (0.4f * (max(_e754, _e759) * _e762)))), (vec3<f32>(0.7f, 0.55f, 0.39f) * (0.8f + (0.4f * _e782))), vec3((_e786 * step(0.001f, _e721)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.28f, 0.33f, 0.2f), vec3((_e749 * 0.85f)))), vec3<f32>(0.09f, 0.15f, 0.035f), vec3((_e795 * _e798))) * _e802) * (1f - (0.68f * _e804))) * (1f - (0.5f * _e808))), (_e812 * mix(vec3<f32>(0.85f, 0.68f, 0.48f), (_e813 + vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e815))), vec3(_e824)), (((_e888 * 0.7f) + (_e890 * 0.8f)) * _e893), vec3(((((_e873 * _e875) * step(0.001f, _e832)) * (_e882 * _e885)) * 0.7f))), mix((((vec3<f32>(0.75f, 0.56f, 0.36f) * _e898) * (0.5f + (0.2f * _e744))) * _e903), _e713, vec3(_e906)), vec3(_e910)), vec3(_e914)), ((_e926 * (0.4f + (1.2f * _e925))) + (_e930 * 0.4f)), vec3((0.8f * _e939)));
}
fn gwBeam_f(o_2: ptr<function, gwWood>, c_6: ptr<function, f32>, w_1: ptr<function, f32>, n_4: ptr<function, vec2<f32>>, along: ptr<function, f32>) {
let _e467 = (*c_6);
let _e469 = (*w_1);
let _e470 = (abs(_e467) - _e469);
let _e472 = (*o_2).d;
if (_e470 < _e472) {
let _e474 = (*n_4);
let _e475 = (*c_6);
let _e476 = (*w_1);
let _e480 = (*along);
(*o_2) = gwWood(_e470, _e474, clamp((_e475 / max(_e476, 0.0001f)), -1f, 1f), _e480);
}
return;
}
fn gwFace_f(q_3: ptr<function, vec2<f32>>, turn_2: ptr<function, f32>) -> gwWood {
var up: vec2<f32>;
var param_210: gwWood;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: gwWood;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: gwWood;
var param_221: f32;
var param_222: f32;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: gwWood;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: gwWood;
var param_231: f32;
var param_232: f32;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: gwWood;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: gwWood;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var phi_5946_: gwWood;
var phi_5949_: gwWood;
var phi_5947_: i32;
var phi_5948_: gwWood;
var local_12: gwWood;
var local_13: gwWood;
let _e501 = (*q_3);
let _e503 = max(length(_e501), 0.0001f);
let _e505 = (*q_3)[1u];
let _e507 = (*q_3)[0u];
let _e510 = (*turn_2);
let _e511 = (atan2(_e505, (_e507 + 0.000001f)) - _e510);
let _e515 = (_e511 - (floor((_e511 / 6.2831855f)) * 6.2831855f));
let _e516 = (*q_3);
let _e518 = (_e516 / vec2(_e503));
up = _e518;
let _e520 = up[1u];
let _e523 = up[0u];
let _e524 = vec2<f32>(-(_e520), _e523);
let _e527 = given.uOwn[2i];
let _e529 = max(-(_e527), 0f);
let _e530 = max(_e527, 0f);
let _e537 = (_e503 * cos((_e515 - (0.3926991f * floor(((_e515 * 2.546479f) + 0.5f))))));
param_210 = gwWood(1000f, vec2<f32>(0f, 1f), 0f, 0f);
param_211 = (_e537 - 0.955f);
param_212 = (0.03f + (0.014f * _e529));
param_213 = _e518;
param_214 = (_e515 * 0.95f);
gwBeam_f((&param_210), (&param_211), (&param_212), (&param_213), (&param_214));
let _e542 = param_210;
param_215 = _e542;
param_216 = (_e537 - 0.8f);
param_217 = (0.02f + (0.01f * _e529));
param_218 = _e518;
param_219 = (_e515 * 0.8f);
gwBeam_f((&param_215), (&param_216), (&param_217), (&param_218), (&param_219));
let _e547 = param_215;
param_220 = _e547;
param_221 = (_e537 - 0.46f);
param_222 = ((0.013f - (0.033f * _e529)) + (0.003f * _e530));
param_223 = _e518;
param_224 = (_e515 * 0.46f);
gwBeam_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
let _e554 = param_220;
param_225 = _e554;
param_226 = (_e503 - 0.06f);
param_227 = 0.06f;
param_228 = _e518;
param_229 = (_e515 * 0.2f);
gwBeam_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
let _e557 = param_225;
phi_5946_ = _e557;
if (abs((_e503 - 0.9f)) < 0.12f) {
param_230 = _e557;
param_231 = (_e503 * sin((_e515 - (0.2617994f * floor(((_e515 * 3.8197186f) + 0.5f))))));
param_232 = 0.012f;
param_233 = _e524;
param_234 = _e503;
gwBeam_f((&param_230), (&param_231), (&param_232), (&param_233), (&param_234));
let _e568 = param_230;
phi_5946_ = _e568;
}
let _e570 = phi_5946_;
phi_5948_ = _e570;
if (_e503 < 0.97f) {
param_235 = _e570;
param_236 = (_e503 * sin((_e515 - (0.5235988f * (floor((_e515 * 1.9098593f)) + 0.5f)))));
param_237 = ((0.006f + (0.009f * _e530)) - (0.03f * _e529));
param_238 = _e524;
param_239 = _e503;
gwBeam_f((&param_235), (&param_236), (&param_237), (&param_238), (&param_239));
let _e583 = param_235;
phi_5949_ = _e583;
phi_5947_ = 0i;
loop {
let _e588 = phi_5949_;
let _e590 = phi_5947_;
local_13 = _e588;
if (_e590 < 2i) {
let _e593 = select(-1f, 1f, (_e590 == 0i));
let _e598 = floor((((_e515 - (_e593 * asin(min((0.15f / _e503), 1f)))) * 1.9098593f) + 0.5f));
let _e599 = (_e598 + 12f);
let _e603 = (_e599 - (floor((_e599 / 12f)) * 12f));
param_240 = ((_e603 * 1.7f) + (f32(_e590) * 13f));
let _e608 = hash11_f((&param_240));
let _e610 = (*turn_2);
let _e614 = (((_e598 * 0.5235988f) + _e610) + (0.09f * (_e608 - 0.5f)));
let _e618 = vec2<f32>(-(sin(_e614)), cos(_e614));
let _e632 = (*q_3);
param_241 = _e588;
param_242 = (dot(_e632, _e618) - (_e593 * 0.15f));
param_243 = (((0.017f + (0.01f * _e608)) * (1f - (0.45f * _e530))) + (_e529 * (0.01f - (0.06f * (_e603 - (floor((_e603 / 2f)) * 2f))))));
param_244 = _e618;
param_245 = (_e503 + (_e608 * 9f));
gwBeam_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
let _e638 = param_241;
local_12 = _e638;
continue;
} else {
break;
}
continuing {
let _e645 = local_12;
phi_5949_ = _e645;
phi_5947_ = (_e590 + 1i);
}
}
let _e649 = local_13;
phi_5948_ = _e649;
}
let _e641 = phi_5948_;
return _e641;
}
fn gwWall_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e464 = (*p_4)[0u];
let _e467 = gwEye[0u];
let _e469 = gwEye[2u];
let _e475 = ((_e467 - ((_e464 * 0.7692308f) * _e469)) / min(((_e464 * 0.34615386f) - 0.893f), -0.08f));
let _e476 = gwEye[2u];
let _e479 = ((_e476 + (_e475 * 0.45f)) * 0.7692308f);
let _e481 = (*p_4)[1u];
return vec3<f32>(_e475, ((_e481 - -0.13f) * _e479), _e479);
}
fn gwAim_f(p_5: ptr<function, vec2<f32>>) {
let _e465 = given.uOwn[4i];
let _e467 = max(-(_e465), 0f);
let _e468 = max(_e465, 0f);
gwEye = vec3<f32>((0.12f * _e465), 0f, ((2.6f - (0.75f * _e468)) + (1.1f * _e467)));
gwRo = ((vec3<f32>(1.02f, -0.69f, -0.95f) + (vec3<f32>(0f, 0.2f, -1f) * _e467)) + (vec3<f32>(0.05f, 0.06f, 0.3f) * _e468));
let _e479 = gwFlood;
let _e480 = gwDry;
let _e485 = given.uDrone;
let _e487 = gwGain;
gwYr = ((-0.9f + (0.09f * (_e479 - _e480))) + ((0.025f * _e485) * _e487));
let _e490 = cross(vec3<f32>(-0.2462f, 0.0998f, 0.9641f), vec3<f32>(0.9689f, 0f, 0.2474f));
let _e492 = (*p_5)[0u];
let _e496 = (*p_5)[1u];
gwRd = ((vec3<f32>(-0.33237f, 0.13473f, 1.301535f) + (vec3<f32>(0.9689f, 0f, 0.2474f) * _e492)) + (_e490 * _e496));
gwSd = normalize(vec3<f32>((-0.06f + (0.13f * _e467)), 0.085f, 1f));
let _e503 = gwSd;
let _e505 = gwSd;
let _e509 = gwSd;
gwSp = ((vec2<f32>(dot(_e503, vec3<f32>(0.9689f, 0f, 0.2474f)), dot(_e505, _e490)) * 1.35f) / vec2(dot(_e509, vec3<f32>(-0.2462f, 0.0998f, 0.9641f))));
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_246: vec2<f32>;
var w_2: vec3<f32>;
var sp: vec2<f32>;
var q0_1: vec2<f32>;
var q1_1: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var wh: vec4<f32>;
var f0_: gwWood;
var param_251: vec2<f32>;
var param_252: f32;
var f1_: gwWood;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: gwWood;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: vec3<f32>;
var param_267: f32;
var param_268: f32;
var param_269: vec3<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: gwWood;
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
var param_290: f32;
var param_291: f32;
var q_4: vec2<f32>;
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
var param_302: vec3<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: gwWood;
var param_309: vec2<f32>;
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
var param_320: f32;
var q_5: vec2<f32>;
var at_1: vec2<f32>;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var z: vec3<f32>;
var f_2: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: vec3<f32>;
var param_345: vec2<f32>;
var param_346: vec3<f32>;
var param_347: f32;
var param_348: vec2<f32>;
var param_349: vec3<f32>;
var phi_6150_: f32;
var phi_5989_: i32;
var phi_5990_: i32;
var phi_5991_: i32;
var phi_5992_: i32;
var phi_5993_: vec4<f32>;
var phi_5995_: vec4<f32>;
var phi_6205_: f32;
var phi_6145_: f32;
var phi_6122_: f32;
var phi_6099_: f32;
var phi_6076_: f32;
var phi_6049_: f32;
var phi_6043_: f32;
var phi_6037_: f32;
var phi_6031_: f32;
var phi_6025_: vec2<f32>;
var phi_6016_: f32;
var phi_6009_: vec2<f32>;
var phi_6006_: f32;
var phi_6007_: i32;
var phi_6013_: f32;
var phi_6018_: vec3<f32>;
var phi_6019_: vec3<f32>;
var phi_6056_: vec3<f32>;
var phi_6057_: vec3<f32>;
var phi_6054_: i32;
var phi_6235_: vec3<f32>;
var phi_6055_: vec3<f32>;
var phi_6109_: vec3<f32>;
var phi_6079_: f32;
var phi_6080_: vec2<f32>;
var phi_6106_: vec3<f32>;
var phi_6081_: i32;
var phi_6164_: f32;
var phi_6166_: f32;
var phi_4951_: bool;
var phi_4959_: bool;
var phi_6208_: f32;
var phi_6217_: vec3<f32>;
var phi_6256_: vec3<f32>;
var phi_6102_: f32;
var phi_6103_: f32;
var local_14: vec3<f32>;
var phi_6156_: vec3<f32>;
var phi_6157_: vec3<f32>;
var phi_6158_: vec3<f32>;
var phi_6159_: f32;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
let _e580 = given.uVar;
gwB = (_e580 > 0.5f);
let _e584 = given.uOwn[0i];
let _e586 = max(-(_e584), 0f);
let _e587 = max(_e584, 0f);
let _e590 = given.uOwn[1i];
gwMist = max(_e590, 0f);
let _e594 = given.uOwn[3i];
gwDry = max(-(_e594), 0f);
gwFlood = max(_e594, 0f);
let _e600 = given.uOwn[5i];
gwSnow = max(-(_e600), 0f);
gwMoss = max(_e600, 0f);
let _e605 = given.uEnergy;
gwGain = (0.5f + _e605);
let _e608 = given.uPad;
let _e610 = gwGain;
let _e614 = given.uLevel;
let _e616 = gwGain;
gwWarm = ((0.75f + ((0.5f * _e608) * _e610)) + ((0.35f * _e614) * _e616));
let _e619 = vec3(_e587);
let _e621 = vec3(_e586);
gwSun = mix(mix(vec3<f32>(1f, 0.74f, 0.42f), vec3<f32>(1f, 0.36f, 0.13f), _e619), vec3<f32>(0.4f, 0.52f, 0.75f), _e621);
let _e623 = gwB;
gwLow = mix(mix(select(vec3<f32>(0.3f, 0.215f, 0.115f), vec3<f32>(0.62f, 0.42f, 0.32f), vec3(_e623)), vec3<f32>(0.36f, 0.11f, 0.05f), _e619), vec3<f32>(0.03f, 0.05f, 0.085f), _e621);
let _e628 = gwB;
gwHigh = mix(mix(select(vec3<f32>(0.06f, 0.115f, 0.14f), vec3<f32>(0.15f, 0.2f, 0.31f), vec3(_e628)), vec3<f32>(0.085f, 0.06f, 0.1f), _e619), vec3<f32>(0.01f, 0.017f, 0.035f), _e621);
let _e634 = (1f - max(_e586, _e587));
let _e637 = (_e634 * max(-(_e590), 0f));
let _e638 = gwLow;
let _e639 = gwB;
gwLow = mix(_e638, (vec3<f32>(0.3f, 0.46f, 0.54f) * select(0.6f, 1f, _e639)), vec3((0.75f * _e637)));
let _e645 = gwHigh;
let _e646 = gwB;
gwHigh = mix(_e645, (vec3<f32>(0.054f, 0.18f, 0.38f) * select(0.45f, 1f, _e646)), vec3(_e637));
let _e651 = gwSun;
let _e652 = gwSnow;
gwSun = mix(_e651, vec3<f32>(0.8f, 0.82f, 0.86f), vec3(((0.6f * _e652) * _e634)));
let _e657 = gwLow;
let _e658 = gwLow;
let _e661 = gwSnow;
gwLow = mix(_e657, vec3(dot(_e658, vec3<f32>(0.42f, 0.42f, 0.42f))), vec3((0.8f * _e661)));
let _e665 = gwHigh;
let _e667 = gwLow;
let _e670 = gwSun;
gwIce = (((_e665 * 0.9f) + (_e667 * 0.6f)) + (_e670 * 0.06f));
let _e675 = given.uRes[1u];
let _e676 = (1f / _e675);
let _e677 = (*p_6);
param_246 = _e677;
gwAim_f((&param_246));
let _e678 = gwSp;
let _e679 = (*p_6);
let _e681 = length((_e678 - _e679));
w_2 = vec3<f32>(0f, 0f, 0f);
let _e682 = gwSun;
let _e684 = gwHigh;
let _e687 = gwWarm;
let _e688 = (((_e682 * 0.72f) + (_e684 * 0.5f)) * _e687);
let _e689 = (*p_6);
sp = _e689;
let _e690 = gwB;
if !(_e690) {
let _e693 = gwRo[2u];
let _e696 = gwRd[2u];
let _e697 = (-(_e693) / _e696);
let _e698 = gwRo[2u];
let _e700 = gwRd[2u];
let _e701 = ((0.3f - _e698) / _e700);
let _e702 = gwRo;
let _e704 = gwRd;
q0_1 = (_e702.xy + (_e704.xy * _e697));
let _e708 = gwRo;
let _e710 = gwRd;
q1_1 = (_e708.xy + (_e710.xy * _e701));
let _e719 = given.uTravel;
let _e720 = (_e719 * 0.06f);
let _e725 = gwYr;
let _e726 = gwSp;
let _e727 = (*p_6);
let _e731 = ((_e726 - _e727) / vec2(max(_e681, 0.001f)));
let _e740 = gwWarm;
let _e743 = given.uPhrase;
let _e745 = gwGain;
phi_6205_ = 1f;
phi_6145_ = 0f;
phi_6122_ = 0f;
phi_6099_ = 1f;
phi_6076_ = 0f;
phi_6049_ = ((_e697 * _e676) * 0.6f);
phi_6043_ = _e725;
phi_6037_ = ((_e701 * _e676) * 0.6f);
phi_6031_ = (((0.12f + (1.3f * exp((_e681 * -2f)))) * _e740) * (1f + ((1.4f * _e743) * _e745)));
phi_6025_ = normalize((_e731 + vec2<f32>(0.3001f, -0.0999f)));
phi_6016_ = 0f;
phi_6009_ = vec2<f32>(9f, 9f);
phi_6006_ = (_e720 - (floor((_e720 / 6.2831855f)) * 6.2831855f));
} else {
let _e749 = gwFlood;
let _e750 = gwDry;
let _e755 = given.uDrone;
let _e757 = gwGain;
let _e759 = ((-0.22f + (0.07f * (_e749 - _e750))) + ((0.012f * _e755) * _e757));
let _e760 = (*p_6);
param_247 = _e760;
let _e761 = gwWall_f((&param_247));
w_2 = _e761;
let _e763 = w_2[2u];
let _e767 = (*p_6)[1u];
let _e768 = ((-0.13f + (_e759 / _e763)) - _e767);
phi_6150_ = 0f;
if (_e768 > 0f) {
let _e770 = (*p_6)[1u];
let _e772 = (-0.099999994f - _e770);
let _e775 = (*p_6)[0u];
let _e779 = given.uTime;
let _e783 = vec2<f32>((((_e775 * (1f / _e772)) * 0.8f) + (_e779 * 0.05f)), (5f / _e772));
param_248 = _e783;
let _e784 = noise_f((&param_248));
param_249 = ((_e783 * vec2<f32>(2.3f, 2.1f)) + vec2<f32>(7f, 7f));
let _e788 = noise_f((&param_249));
let _e791 = ((_e784 - 0.5f) + (0.6f * (_e788 - 0.5f)));
let _e792 = (*p_6)[0u];
let _e796 = w_2[2u];
let _e800 = (*p_6)[1u];
let _e806 = given.uLow;
let _e811 = vec2<f32>((_e792 + ((_e791 * 0.05f) * _e768)), (((2f * (-0.13f + (_e759 / _e796))) - _e800) + ((_e791 * (0.008f + (0.09f * _e768))) * (0.8f + (0.5f * _e806)))));
sp = _e811;
param_250 = _e811;
let _e812 = gwWall_f((&param_250));
w_2 = _e812;
phi_6150_ = _e791;
}
let _e814 = phi_6150_;
let _e816 = w_2[0u];
if (_e816 < 0.33f) {
phi_5989_ = 0i;
} else {
let _e818 = w_2[0u];
phi_5989_ = select(2i, 1i, (_e818 < 1.75f));
}
let _e822 = phi_5989_;
let _e825 = given.uOwn[6i];
let _e826 = max(_e825, 0f);
let _e827 = (_e826 > 0f);
phi_5992_ = _e822;
if _e827 {
let _e828 = w_2[0u];
if (_e828 < mix(0.33f, -0.16f, _e826)) {
phi_5991_ = 0i;
} else {
let _e831 = w_2[0u];
if (_e831 < mix(1.75f, 0.68f, _e826)) {
phi_5990_ = 1i;
} else {
let _e834 = w_2[0u];
phi_5990_ = i32((2f + clamp(floor((((_e834 - mix(2.45f, 1.1f, _e826)) * 1.1904762f) + 0.5f)), 0f, 3f)));
}
let _e844 = phi_5990_;
phi_5991_ = _e844;
}
let _e846 = phi_5991_;
phi_5992_ = _e846;
}
let _e848 = phi_5992_;
if (_e848 == 0i) {
phi_5993_ = vec4<f32>(-0.52f, 0.36f, 0.66f, 0.05f);
} else {
phi_5993_ = select(vec4<f32>(2.45f, 0.12f, 0.4f, 0.067f), vec4<f32>(0.98f, 0.2f, 0.47f, 0.083f), vec4((_e848 == 1i)));
}
let _e854 = phi_5993_;
wh = _e854;
if _e827 {
if (_e848 > 2i) {
phi_5995_ = vec4<f32>((mix(2.45f, 1.1f, _e826) + (0.84f * f32((_e848 - 2i)))), 0.16f, ((0.37f * _e826) + 0.001f), (0.06f + (0.005f * f32(_e848))));
} else {
let _e867 = wh;
let _e872 = wh[3u];
phi_5995_ = mix(_e867, vec4<f32>(((0.84f * f32(_e848)) - 0.58f), 0.16f, 0.37f, _e872), vec4<f32>(_e826, _e826, _e826, 0f));
}
let _e878 = phi_5995_;
wh = _e878;
}
let _e880 = wh[2u];
let _e882 = given.uTravel;
let _e884 = wh[3u];
let _e885 = (_e882 * _e884);
let _e890 = f32(_e848);
let _e894 = w_2;
let _e896 = wh;
let _e900 = ((_e894.xy - _e896.xy) / vec2(_e880));
q0_1 = _e900;
q1_1 = (_e900 - vec2<f32>(0.09f, 0.015f));
let _e903 = w_2[2u];
let _e906 = (((_e676 * _e903) * 0.7f) / _e880);
let _e907 = gwWarm;
let _e910 = wh[1u];
phi_6205_ = (1f - (0.28f * _e890));
phi_6145_ = _e814;
phi_6122_ = _e768;
phi_6099_ = _e880;
phi_6076_ = (_e890 * 8f);
phi_6049_ = _e906;
phi_6043_ = ((_e759 - _e910) / _e880);
phi_6037_ = _e906;
phi_6031_ = (0.4f * _e907);
phi_6025_ = vec2<f32>(-0.8f, 0.6f);
phi_6016_ = _e759;
phi_6009_ = (_e900 - vec2<f32>(0.3f, -0.15f));
phi_6006_ = (_e885 - (floor((_e885 / 6.2831855f)) * 6.2831855f));
}
let _e914 = phi_6205_;
let _e916 = phi_6145_;
let _e918 = phi_6122_;
let _e920 = phi_6099_;
let _e922 = phi_6076_;
let _e924 = phi_6049_;
let _e926 = phi_6043_;
let _e928 = phi_6037_;
let _e930 = phi_6031_;
let _e932 = phi_6025_;
let _e934 = phi_6016_;
let _e936 = phi_6009_;
let _e938 = phi_6006_;
let _e939 = q0_1;
param_251 = _e939;
param_252 = _e938;
let _e940 = gwFace_f((&param_251), (&param_252));
f0_ = _e940;
let _e942 = q1_1;
param_253 = _e942;
param_254 = (_e938 + 0.05f);
let _e943 = gwFace_f((&param_253), (&param_254));
f1_ = _e943;
let _e946 = given.uOwn[6i];
let _e948 = max(-(_e946), 0f);
let _e949 = (_e948 > 0f);
if _e949 {
phi_6007_ = 0i;
loop {
let _e951 = phi_6007_;
if (_e951 < 2i) {
let _e956 = (vec2<f32>(select(-1.2f, 1.2f, (_e951 == 0i)), 0.45f) * vec2<f32>(0.7802743f, 0.7802743f));
let _e958 = q1_1[1u];
if (_e958 < 0f) {
let _e960 = q1_1;
let _e962 = gwB;
let _e967 = f1_;
param_255 = _e967;
param_256 = dot(_e960, _e956);
param_257 = ((0.035f + (0.02f * select(0f, 1f, _e962))) * _e948);
param_258 = _e956;
let _e968 = q1_1[1u];
param_259 = _e968;
gwBeam_f((&param_255), (&param_256), (&param_257), (&param_258), (&param_259));
let _e969 = param_255;
f1_ = _e969;
}
continue;
} else {
break;
}
continuing {
phi_6007_ = (_e951 + 1i);
}
}
}
if (_e948 > 0.99f) {
phi_6013_ = 0f;
} else {
param_260 = _e936;
param_261 = _e938;
let _e972 = gwFace_f((&param_260), (&param_261));
param_262 = 0.03f;
param_263 = -0.02f;
param_264 = min(_e972.d, (abs((length(_e936) - 0.94f)) - 0.07f));
let _e979 = gwStep_f((&param_262), (&param_263), (&param_264));
phi_6013_ = _e979;
}
let _e981 = phi_6013_;
let _e982 = gwB;
if _e982 {
let _e984 = w_2[2u];
let _e987 = sp;
param_265 = _e987;
let _e988 = w_2;
param_266 = _e988;
param_267 = ((_e676 * _e984) * 0.7f);
param_268 = _e981;
param_269 = _e688;
param_270 = _e934;
let _e989 = gwTown_f((&param_265), (&param_266), (&param_267), (&param_268), (&param_269), (&param_270));
phi_6018_ = _e989;
} else {
param_271 = _e681;
let _e990 = gwOpen_f((&param_271));
phi_6018_ = _e990;
}
let _e992 = phi_6018_;
let _e993 = gwB;
if _e993 {
phi_6019_ = (_e688 * 0.45f);
} else {
let _e995 = gwLow;
let _e996 = gwHigh;
let _e999 = gwSun;
let _e1006 = gwWarm;
phi_6019_ = ((mix(_e995, _e996, vec3<f32>(0.3f, 0.3f, 0.3f)) * 0.8f) + ((_e999 * (0.08f + (0.7f * exp((_e681 * -2.6f))))) * _e1006));
}
let _e1010 = phi_6019_;
let _e1011 = (*p_6);
let _e1012 = gwB;
let _e1018 = ((length((_e1011 - select(vec2<f32>(-0.12f, -0.5f), vec2<f32>(-0.3f, -0.45f), vec2(_e1012)))) - 0.62f) * 35.714283f);
let _e1021 = vec3<f32>((_e1018 - 0.7f), _e1018, (_e1018 + 0.7f));
let _e1025 = gwSun;
let _e1028 = gwB;
let _e1031 = given.uCue;
let _e1035 = gwGain;
param_272 = 0f;
param_273 = 0.5f;
let _e1040 = (*p_6)[0u];
param_274 = _e1040;
let _e1041 = gwStep_f((&param_272), (&param_273), (&param_274));
param_275 = 0.35f;
param_276 = -0.2f;
let _e1044 = (*p_6)[1u];
param_277 = _e1044;
let _e1045 = gwStep_f((&param_275), (&param_276), (&param_277));
let _e1048 = f1_;
param_278 = _e1048;
param_279 = _e932;
param_280 = _e930;
param_281 = 0.3f;
let _e1049 = gwTimber_f((&param_278), (&param_279), (&param_280), (&param_281));
let _e1050 = gwB;
let _e1052 = gwMist;
let _e1056 = given.uTexture;
let _e1058 = gwGain;
let _e1064 = f1_.d;
param_282 = _e1064;
param_283 = _e928;
let _e1065 = gwIn_f((&param_282), (&param_283));
let _e1068 = q1_1[1u];
param_284 = -(_e928);
param_285 = _e928;
param_286 = (_e1068 - _e926);
let _e1070 = gwStep_f((&param_284), (&param_285), (&param_286));
let _e1073 = mix((_e992 + ((((exp((-(_e1021) * _e1021)) * (_e1025 + vec3<f32>(0.3f, 0.3f, 0.3f))) * ((0.025f + (select(0.22f, 0.4f, _e1028) * _e1031)) + ((0.05f * _e608) * _e1035))) * _e1041) * _e1045)), mix(_e1049, _e1010, vec3(((select(0.14f, 0.06f, _e1050) + (0.35f * _e1052)) + ((0.1f * _e1056) * _e1058)))), vec3((_e1065 * _e1070)));
let _e1074 = -(_e924);
let _e1076 = q0_1[1u];
param_287 = _e1074;
param_288 = _e924;
param_289 = (_e1076 - _e926);
let _e1078 = gwStep_f((&param_287), (&param_288), (&param_289));
let _e1079 = q0_1;
let _e1081 = max(length(_e1079), 0.0001f);
let _e1082 = gwB;
phi_6056_ = _e1073;
if _e1082 {
let _e1083 = q0_1[1u];
let _e1085 = q0_1[0u];
let _e1088 = (atan2(_e1083, (_e1085 + 0.00001f)) - _e938);
let _e1089 = (_e1088 * 3.8197186f);
let _e1114 = q0_1;
let _e1121 = f0_.u;
let _e1127 = gwIce;
let _e1128 = gwSnow;
let _e1129 = q0_1[1u];
param_290 = min(max((abs((_e1081 * sin((_e1088 - (0.2617994f * floor((_e1089 + 0.5f))))))) - 0.055f), (abs((_e1081 - 0.93f)) - 0.07f)), max((abs((_e1081 * sin((_e1088 - (0.2617994f * (floor(_e1089) + 0.5f)))))) - 0.014f), (abs((_e1081 - 1.02f)) - 0.1f)));
param_291 = _e924;
let _e1136 = gwIn_f((&param_290), (&param_291));
phi_6056_ = mix(_e1073, mix((_e688 * mix(vec3<f32>(0.05f, 0.035f, 0.025f), vec3<f32>(0.22f, 0.15f, 0.09f), vec3(((clamp(dot((_e1114 / vec2(_e1081)), _e932), 0f, 1f) * 0.8f) + (0.2f * _e1121))))), _e1127, vec3((_e1128 * clamp((_e1129 / _e1081), 0f, 1f)))), vec3((_e1136 * _e1078)));
}
let _e1141 = phi_6056_;
let _e1144 = given.uOwn[7i];
let _e1146 = max(-(_e1144), 0f);
phi_6055_ = _e1141;
if (_e1146 > 0f) {
phi_6057_ = _e1141;
phi_6054_ = 0i;
loop {
let _e1149 = phi_6057_;
let _e1151 = phi_6054_;
local_16 = _e1149;
if (_e1151 < 2i) {
let _e1153 = q1_1;
let _e1154 = q0_1;
let _e1155 = f32(_e1151);
let _e1159 = mix(_e1153, _e1154, vec2((0.25f + (0.5f * _e1155))));
q_4 = _e1159;
let _e1161 = max(length(_e1159), 0.0001f);
let _e1163 = q_4[1u];
let _e1165 = q_4[0u];
let _e1170 = ((atan2(_e1163, (_e1165 + 0.000001f)) - _e938) - (0.15f * _e1155));
let _e1174 = (_e1170 - (floor((_e1170 / 6.2831855f)) * 6.2831855f));
let _e1176 = (_e1174 * 1.9098592f);
let _e1177 = floor(_e1176);
let _e1178 = fract(_e1176);
param_292 = (_e1177 + 3f);
let _e1180 = hash11_f((&param_292));
let _e1182 = (1f - _e1178);
let _e1190 = (1f - _e1146);
let _e1206 = given.uTime;
param_293 = vec2<f32>(((_e1178 * 7f) + (_e1177 * 5f)), ((_e1161 * 2.5f) + (0.1f * _e1206)));
let _e1210 = noise_f((&param_293));
phi_6235_ = _e1149;
if (((_e1177 - (floor((_e1177 / 2f)) * 2f)) < 0.5f) == (_e1151 > 0i)) {
let _e1229 = given.uKind[i32((_e1177 - (floor((_e1177 / 5f)) * 5f)))];
let _e1232 = mix(vec3(dot(_e1229, vec3<f32>(0.333f, 0.333f, 0.333f))), _e1229, vec3<f32>(0.92f, 0.92f, 0.92f));
let _e1235 = gwB;
let _e1238 = gwHigh;
let _e1240 = gwLow;
let _e1243 = gwSun;
param_294 = 0.06f;
param_295 = 0.05f;
param_296 = abs(((_e1161 - 0.62f) - (0.06f * _e1180)));
let _e1261 = gwStep_f((&param_294), (&param_295), (&param_296));
let _e1269 = gwMist;
param_297 = -(min(((((min(_e1178, _e1182) - 0.02f) - (0.1f * _e1190)) * _e1161) * 0.52f), min(((0.79f - (((0.5f * _e1178) * _e1182) * (0.3f + (0.3f * _e1180)))) - _e1161), ((_e1161 - 0.17f) - (0.5f * _e1190)))));
param_298 = _e924;
let _e1274 = gwIn_f((&param_297), (&param_298));
let _e1275 = q_4[1u];
param_299 = _e1074;
param_300 = _e924;
param_301 = (_e1275 - _e926);
let _e1277 = gwStep_f((&param_299), (&param_300), (&param_301));
phi_6235_ = mix(_e1149, mix(((((((_e1232 * mix(vec3<f32>(0.6f, 0.6f, 0.6f), _e1232, vec3<f32>(0.8f, 0.8f, 0.8f))) * select(1f, 0.55f, _e1235)) * (((_e1238 * 2.2f) + (_e1240 * 0.9f)) + (((_e1243 * _e930) * 1.1f) * (0.45f + (0.8f * _e1210))))) * (0.92f + (0.08f * sin((_e1161 * 260f))))) * ((0.7f + (0.7f * _e1161)) + (0.6f * _e608))) * (1f - ((0.3f * _e1261) * step(0.4f, _e1180)))), _e1010, vec3(((0.3f - (0.2f * _e1155)) * _e1269))), vec3(((_e1274 * _e1277) * 0.94f)));
}
let _e1283 = phi_6235_;
local_15 = _e1283;
continue;
} else {
break;
}
continuing {
let _e1698 = local_15;
phi_6057_ = _e1698;
phi_6054_ = (_e1151 + 1i);
}
}
let _e1703 = local_16;
phi_6055_ = _e1703;
}
let _e1286 = phi_6055_;
param_302 = _e1286;
let _e1287 = q0_1;
param_303 = _e1287;
let _e1288 = q1_1;
param_304 = _e1288;
param_305 = _e938;
param_306 = _e932;
param_307 = _e930;
gwBoxes_f((&param_302), (&param_303), (&param_304), (&param_305), (&param_306), (&param_307));
let _e1289 = param_302;
let _e1290 = gwB;
param_308 = _e940;
param_309 = _e932;
param_310 = _e930;
param_311 = select(0.6f, 0.35f, _e1290);
let _e1292 = gwTimber_f((&param_308), (&param_309), (&param_310), (&param_311));
let _e1294 = f0_.d;
param_312 = _e1294;
param_313 = _e924;
let _e1295 = gwIn_f((&param_312), (&param_313));
let _e1298 = mix(_e1289, _e1292, vec3((_e1295 * _e1078)));
let _e1301 = given.uKind[4i];
let _e1303 = mix(vec3<f32>(1f, 0.36f, 0.08f), (_e1301 * _e1301), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1304 = max(_e1144, 0f);
let _e1305 = (_e1304 > 0f);
phi_6109_ = _e1298;
if _e1305 {
let _e1306 = q0_1[1u];
let _e1308 = q0_1[0u];
let _e1311 = (atan2(_e1306, (_e1308 + 0.00001f)) - _e938);
let _e1314 = floor(((_e1311 * 3.8197186f) + 0.5f));
let _e1321 = length(vec2<f32>((_e1081 * sin((_e1311 - (0.2617994f * _e1314)))), (_e1081 - 0.93f)));
param_314 = ((_e1314 - (floor((_e1314 / 24f)) * 24f)) + _e922);
let _e1327 = gwFull_f((&param_314));
param_315 = 0.03f;
param_316 = 0.02f;
param_317 = _e1321;
let _e1330 = gwStep_f((&param_315), (&param_316), (&param_317));
let _e1338 = abs((_e1081 - 0.9f));
param_318 = 1.5f;
param_319 = 1f;
param_320 = _e1081;
let _e1348 = gwStep_f((&param_318), (&param_319), (&param_320));
phi_6109_ = (_e1298 + (((((_e1303 * _e1304) * _e1078) * (((_e1330 * 3f) + (exp((_e1321 * -22f)) * 1.2f)) + (0.25f * exp((_e1338 * -5f))))) * (0.25f + (1.1f * _e1327))) * _e1348));
}
let _e1352 = phi_6109_;
let _e1353 = gwB;
if _e1353 {
phi_6079_ = 1f;
} else {
phi_6079_ = ((0.15f + (0.9f * exp((_e681 * -1.8f)))) + (3f * exp((_e681 * -5f))));
}
let _e1364 = phi_6079_;
let _e1365 = gwB;
if _e1365 {
let _e1366 = q0_1;
phi_6080_ = _e1366;
} else {
let _e1367 = gwRo;
let _e1369 = gwRd;
let _e1372 = gwRo[2u];
let _e1375 = gwRd[2u];
phi_6080_ = (_e1367.xy + (_e1369.xy * ((-0.05f - _e1372) / _e1375)));
}
let _e1380 = phi_6080_;
q_5 = _e1380;
let _e1382 = q_5[0u];
let _e1385 = acos(clamp((_e1382 * 1.0526316f), -1f, 1f));
phi_6106_ = _e1352;
phi_6081_ = 0i;
loop {
let _e1387 = phi_6106_;
let _e1389 = phi_6081_;
local_14 = _e1387;
if (_e1389 < 2i) {
let _e1391 = gwB;
if _e1391 {
if (_e1389 == 0i) {
phi_6164_ = _e1385;
} else {
phi_6164_ = -(_e1385);
}
let _e1395 = phi_6164_;
phi_6166_ = floor((((_e1395 - _e938) * 3.8197186f) + 0.5f));
} else {
phi_6166_ = (floor(((-(_e1385) - _e938) * 3.8197186f)) + f32(_e1389));
}
let _e1407 = phi_6166_;
let _e1409 = ((_e1407 * 0.2617994f) + _e938);
at_1 = (vec2<f32>(cos(_e1409), sin(_e1409)) * 0.95f);
let _e1415 = at_1[1u];
let _e1417 = q_5[1u];
let _e1418 = (_e1415 - _e1417);
let _e1419 = q_5[0u];
let _e1421 = at_1[0u];
let _e1422 = (_e1419 - _e1421);
let _e1423 = (_e1418 < 0f);
phi_4951_ = _e1423;
if !(_e1423) {
phi_4951_ = (abs(_e1422) > 0.11f);
}
let _e1428 = phi_4951_;
phi_4959_ = _e1428;
if !(_e1428) {
let _e1430 = q_5[1u];
phi_4959_ = (_e1430 < _e926);
}
let _e1433 = phi_4959_;
if _e1433 {
phi_6256_ = _e1387;
continue;
}
let _e1438 = (_e1409 - (6.2831855f * floor(((_e1409 + 3.1415927f) * 0.15915494f))));
let _e1443 = ((_e1407 - (floor((_e1407 / 24f)) * 24f)) + _e922);
param_321 = _e1443;
let _e1444 = gwFull_f((&param_321));
param_322 = -1.62f;
param_323 = -1.2f;
param_324 = _e1438;
let _e1445 = gwStep_f((&param_322), (&param_323), (&param_324));
param_325 = 1.9f;
param_326 = 1.1f;
param_327 = _e1438;
let _e1447 = gwStep_f((&param_325), (&param_326), (&param_327));
let _e1448 = ((_e1444 * _e1445) * _e1447);
let _e1450 = gwB;
if _e1450 {
phi_6208_ = (0.25f + (0.25f * _e914));
} else {
phi_6208_ = 1f;
}
let _e1454 = phi_6208_;
z = (vec3<f32>(_e1422, _e1418, _e924) * _e1454);
let _e1457 = z[0u];
param_328 = _e1457;
let _e1459 = z[1u];
param_329 = _e1459;
param_330 = _e1443;
param_331 = _e1448;
let _e1461 = z[2u];
param_332 = _e1461;
let _e1462 = gwPour_f((&param_328), (&param_329), (&param_330), (&param_331), (&param_332));
param_333 = 0.11f;
param_334 = 0.08f;
param_335 = abs(_e1422);
let _e1467 = gwStep_f((&param_333), (&param_334), (&param_335));
f_2 = (((_e1462 * clamp((_e1448 * 9f), 0f, 1f)) * _e1467) * _e914);
let _e1470 = gwHigh;
let _e1471 = gwSun;
let _e1480 = given.uKind[i32((_e1443 - (floor((_e1443 / 5f)) * 5f)))];
let _e1484 = gwWarm;
let _e1490 = given.uKeys;
let _e1492 = given.uMic;
let _e1495 = ((((mix(_e1470, _e1471, vec3<f32>(0.62f, 0.62f, 0.62f)) * mix(vec3<f32>(1f, 1f, 1f), (_e1480 * 1.5f), vec3<f32>(0.2f, 0.2f, 0.2f))) * _e1484) * _e1364) * ((1f + (0.5f * _e1031)) + max(_e1490, _e1492)));
phi_6217_ = _e1495;
if _e1305 {
phi_6217_ = mix(_e1495, (_e1303 * (1.6f + (2f * exp((_e1418 * -2f))))), vec3(_e1304));
}
let _e1505 = phi_6217_;
let _e1510 = f_2[0u];
let _e1514 = gwHigh;
let _e1518 = f_2[1u];
phi_6256_ = mix(mix(_e1387, ((_e1387 * 0.5f) + (_e1505 * 0.7f)), vec3(_e1510)), ((_e1505 * 1.6f) + (_e1514 * 0.12f)), vec3((_e1518 * 0.9f)));
continue;
} else {
break;
}
continuing {
let _e1523 = phi_6256_;
phi_6106_ = _e1523;
phi_6081_ = (_e1389 + 1i);
}
}
let _e1526 = q_5[1u];
let _e1528 = ((_e1526 - _e926) * _e920);
let _e1529 = gwB;
if _e1529 {
let _e1531 = sp[0u];
phi_6102_ = (_e1531 * 1.5f);
} else {
let _e1533 = q_5[0u];
phi_6102_ = _e1533;
}
let _e1535 = phi_6102_;
let _e1540 = given.uTime;
param_336 = vec2<f32>(((_e1535 * 3f) + 4f), ((_e1528 * 4f) - (_e1540 * 0.05f)));
let _e1544 = noise_f((&param_336));
param_337 = vec2<f32>(((_e1535 * 8f) - (_e1540 * 0.04f)), ((_e1528 * 9f) - (_e1540 * 0.1f)));
let _e1553 = noise_f((&param_337));
let _e1558 = gwB;
param_338 = 0.2f;
param_339 = 0.85f;
param_340 = (((_e1544 * 0.6f) + (_e1553 * 0.4f)) + 0.15f);
let _e1563 = gwStep_f((&param_338), (&param_339), (&param_340));
let _e1566 = given.uSpace;
let _e1570 = gwGain;
let _e1573 = gwMist;
let _e1577 = gwB;
if _e1577 {
phi_6103_ = 0.7f;
} else {
param_341 = -0.1f;
param_342 = 0.5f;
param_343 = _e1535;
let _e1578 = gwStep_f((&param_341), (&param_342), (&param_343));
phi_6103_ = _e1578;
}
let _e1580 = phi_6103_;
let _e1586 = local_14;
let _e1587 = mix(_e1586, (_e1010 * 1.1f), vec3(min((((exp((-(abs(_e1528)) * select(7f, 8f, _e1558))) * _e1563) * ((((0.08f * _e1566) + 0.06f) + ((0.6f * _e1056) * _e1570)) + (0.4f * _e1573))) * _e1580), 0.6f)));
let _e1588 = gwB;
if _e1588 {
let _e1590 = gwLow;
let _e1593 = gwMist;
let _e1595 = w_2[2u];
let _e1601 = mix(_e1587, ((_e688 * 0.4f) + (_e1590 * 0.4f)), vec3((_e1593 * clamp((0.08f + (0.16f * _e1595)), 0f, 1f))));
phi_6157_ = _e1601;
if (_e918 > 0f) {
let _e1612 = gwHigh;
let _e1616 = ((_e1601 * (0.3f + (0.5f * exp((_e918 * -5f))))) + (mix(vec3<f32>(0.006f, 0.02f, 0.018f), vec3<f32>(0.02f, 0.05f, 0.045f), vec3((0.5f + _e916))) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1612 * 2f))));
if _e949 {
phi_6156_ = mix(_e1601, _e1616, vec3(mix(1f, smoothstep(0f, 0.22f, _e918), _e948)));
} else {
phi_6156_ = _e1616;
}
let _e1622 = phi_6156_;
phi_6157_ = _e1622;
}
let _e1624 = phi_6157_;
param_344 = _e1624;
let _e1625 = (*p_6);
param_345 = _e1625;
param_346 = _e688;
param_347 = _e676;
gwNear_f((&param_344), (&param_345), (&param_346), (&param_347));
let _e1626 = param_344;
phi_6158_ = _e1626;
} else {
let _e1627 = gwMist;
phi_6158_ = mix(_e1587, _e1010, vec3((_e1627 * 0.25f)));
}
let _e1632 = phi_6158_;
let _e1633 = gwB;
let _e1636 = (*p_6);
let _e1638 = gwB;
param_348 = ((_e1636 - select(vec2<f32>(0f, -0.36f), vec2<f32>(-0.12f, -0.23f), vec2(_e1633))) / vec2(select(0.85f, 0.6f, _e1638)));
let _e1642 = gwSplash_f((&param_348));
let _e1643 = gwSun;
let _e1645 = gwB;
if _e1645 {
phi_6159_ = 1.1f;
} else {
phi_6159_ = (0.8f + (1.2f * exp((_e681 * -2f))));
}
let _e1652 = phi_6159_;
let _e1657 = mix(_e1632, (mix(_e1643, _e1301, vec3<f32>(0.25f, 0.25f, 0.25f)) * _e1652), vec3((min(_e1642, 1f) * 0.85f)));
let _e1658 = dot(_e1657, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e1665 = given.uTone;
param_349 = (((max(mix(vec3(_e1658), _e1657, vec3<f32>(1.18f, 1.18f, 1.18f)), vec3<f32>(0f, 0f, 0f)) * 1.25f) * _e1658) / vec3((_e1658 + mix(0.1f, 0.045f, _e1665))));
let _e1670 = screenOf_f((&param_349));
return _e1670;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e463 = (*a_1);
let _e464 = cos(_e463);
let _e465 = (*a_1);
let _e466 = sin(_e465);
return mat2x2<f32>(vec2<f32>(_e464, -(_e466)), vec2<f32>(_e466, _e464));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_350: f32;
var phi_6290_: f32;
let _e466 = given.uStand[0u];
param_350 = _e466;
let _e467 = rot_f((&param_350));
let _e468 = (*p_7);
(*p_7) = (_e467 * _e468);
let _e472 = given.uBend[0u];
if (_e472 > 1.5f) {
let _e474 = (6.2831855f / _e472);
let _e475 = (*p_7);
let _e476 = length(_e475);
if (_e476 > 0.00001f) {
let _e479 = (*p_7)[1u];
let _e481 = (*p_7)[0u];
phi_6290_ = atan2(_e479, _e481);
} else {
phi_6290_ = 0f;
}
let _e484 = phi_6290_;
let _e491 = abs(((_e484 - (floor((_e484 / _e474)) * _e474)) - (3.1415927f / _e472)));
(*p_7) = (vec2<f32>(cos(_e491), sin(_e491)) * _e476);
}
let _e498 = given.uBend[1u];
let _e500 = (*p_7);
let _e501 = (*p_7);
let _e506 = (*p_7);
(*p_7) = (_e506 * max(0.2f, (1f + ((0.55f * _e498) * dot(_e500, _e501)))));
let _e510 = given.uBend[2u];
let _e513 = (*p_7)[1u];
let _e516 = given.uTime;
let _e520 = (*p_7)[1u];
let _e528 = (*p_7)[0u];
let _e533 = (*p_7)[0u];
let _e542 = (*p_7);
(*p_7) = (_e542 + (vec2<f32>((sin(((_e513 * 9f) + (_e516 * 0.53f))) + (0.6f * sin(((_e520 * 21f) - (_e516 * 0.71f))))), (sin(((_e528 * 8f) - (_e516 * 0.47f))) + (0.6f * sin(((_e533 * 19f) + (_e516 * 0.67f)))))) * (0.02f * _e510)));
let _e544 = (*p_7);
let _e547 = given.uStand[3u];
let _e551 = given.uStand;
return ((_e544 / vec2(_e547)) + _e551.yz);
}
fn main_1() {
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: vec3<f32>;
var param_354: vec2<f32>;
var param_355: vec3<f32>;
var param_356: f32;
var param_357: vec3<f32>;
var param_358: vec2<f32>;
var phi_5944_: vec2<f32>;
var phi_5945_: vec3<f32>;
let _e471 = gl_FragCoord_1[0u];
let _e474 = given.uRes[1u];
let _e476 = gl_FragCoord_1[1u];
let _e478 = gl_FragCoord_1;
let _e483 = vec4<f32>(_e471, (_e474 - _e476), _e478.z, _e478.w).xy;
let _e485 = given.uRes;
let _e489 = ((_e483 - (_e485 * 0.5f)) / vec2(_e474));
let _e491 = given.uSize;
let _e494 = (_e489 / vec2((0.5f + _e491)));
let _e496 = given.uWorld;
let _e497 = (_e496 > 0.5f);
phi_5944_ = _e494;
if _e497 {
param_351 = _e494;
let _e498 = worldStand_f((&param_351));
phi_5944_ = _e498;
}
let _e500 = phi_5944_;
param_352 = _e500;
let _e501 = render_f((&param_352));
let _e502 = max(_e501, vec3<f32>(0f, 0f, 0f));
phi_5945_ = _e502;
if _e497 {
param_353 = _e502;
param_354 = _e489;
let _e503 = worldColour_f((&param_353), (&param_354));
phi_5945_ = _e503;
}
let _e505 = phi_5945_;
param_355 = _e505;
let _e507 = given.uHue;
param_356 = _e507;
let _e508 = hueShift_f((&param_355), (&param_356));
param_357 = _e508;
let _e509 = grade_f((&param_357));
let _e511 = given.uTime;
param_358 = (_e483 + vec2((fract(_e511) * 91.7f)));
let _e516 = hash21_f((&param_358));
let _e521 = clamp((_e509 + vec3(((_e516 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e521.x, _e521.y, _e521.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
