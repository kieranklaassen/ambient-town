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
var<private> spC: f32;
var<private> spS: f32;
var<private> spSide: f32;
var<private> spBow: f32;
var<private> spOff: f32;
var<private> spW: f32;
var<private> spFine: f32;
var<private> spLift: f32;
var<private> spIn: vec2<f32>;
var<private> spIs: vec3<f32>;
var<private> spDeep: f32;
var<private> spRin: f32;
var<private> spWear: f32;
var<private> spEdge: f32;
var<private> spDune: vec2<f32>;
var<private> spRing: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e399 = (*p);
(*p) = fract((_e399 * vec2<f32>(105.354f, 406.228f)));
let _e402 = (*p);
let _e403 = (*p);
let _e406 = (*p);
(*p) = (_e406 + vec2(dot(_e402, (_e403 + vec2<f32>(47.04f, 47.04f)))));
let _e410 = (*p)[0u];
let _e412 = (*p)[1u];
return fract((_e410 * _e412));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = (*c);
let _e407 = (*c)[2u];
let _e411 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e399.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e411)) * _e407);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e401 = (*c_1);
let _e406 = (*c_1);
let _e412 = (*c_1)[2u];
let _e414 = (*c_1)[1u];
let _e417 = mix(vec4<f32>(_e401.z, _e401.y, -1f, 0.6666667f), vec4<f32>(_e406.y, _e406.z, 0f, -0.33333334f), vec4(step(_e412, _e414)));
q = _e417;
let _e420 = (*c_1)[0u];
let _e425 = (*c_1)[0u];
let _e430 = q[0u];
let _e431 = (*c_1)[0u];
r = mix(vec4<f32>(_e417.x, _e417.y, _e417.w, _e420), vec4<f32>(_e425, _e417.y, _e417.z, _e417.x), vec4(step(_e430, _e431)));
let _e436 = r[0u];
let _e438 = r[3u];
let _e440 = r[1u];
let _e442 = (_e436 - min(_e438, _e440));
let _e444 = r[2u];
let _e445 = r[3u];
let _e446 = r[1u];
let _e453 = r[0u];
let _e456 = r[0u];
return vec3<f32>(abs((_e444 + ((_e445 - _e446) / ((6f * _e442) + 0.000001f)))), (_e442 / (_e453 + 0.000001f)), _e456);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4588_: bool;
let _e403 = given.uCalm;
let _e404 = (_e403 <= 0f);
phi_4588_ = _e404;
if _e404 {
let _e406 = given.uPull;
phi_4588_ = (_e406 <= 0f);
}
let _e409 = phi_4588_;
if _e409 {
let _e410 = (*c_2);
return _e410;
}
let _e411 = (*c_2);
param = _e411;
let _e412 = gradeToHsv_f((&param));
h = _e412;
let _e414 = given.uArcMid;
let _e416 = given.uArcWide;
let _e418 = h[0u];
let _e426 = h[1u];
let _e429 = h[2u];
param_1 = vec3<f32>(fract((_e414 + (_e416 * sin((6.2831855f * (_e418 - 0.32f)))))), (_e426 * 0.9f), _e429);
let _e431 = gradeToRgb_f((&param_1));
let _e432 = (*c_2);
let _e434 = given.uPull;
(*c_2) = mix(_e432, _e431, vec3(_e434));
let _e437 = (*c_2);
let _e439 = (*c_2);
(*c_2) = mix(_e439, vec3(dot(_e437, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e403));
let _e443 = min(_e403, 0.5f);
let _e444 = (*c_2);
return ((_e444 * (1f - (0.2f * _e443))) + vec3((0.024f * _e443)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e400 = (*turn);
let _e401 = (_e400 * 6.2831855f);
let _e402 = cos(_e401);
let _e403 = (*c_3);
let _e405 = (*c_3);
let _e410 = (*c_3);
return (((_e403 * _e402) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e405) * sin(_e401))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e410)) * (1f - _e402)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e399 = (*c_4);
return dot(_e399, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5026_: f32;
var phi_5027_: vec3<f32>;
var phi_5028_: f32;
let _e403 = (*c_5);
let _e407 = given.uTouch[0u];
(*c_5) = (min(_e403, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e407)));
let _e411 = (*c_5);
let _e414 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e411, vec3((1f + (select(1.1f, 0.7f, (_e414 < 0f)) * _e414)))), vec3<f32>(0f, 0f, 0f));
let _e422 = (*c_5);
param_2 = _e422;
let _e423 = worldLight_f((&param_2));
let _e426 = given.uTouch[3u];
phi_5026_ = _e423;
if (_e426 > 0f) {
let _e428 = (*c_5);
(*c_5) = max((_e428 + vec3((_e426 * (1f - (2f * min(_e423, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e436 = (*c_5);
param_3 = _e436;
let _e437 = worldLight_f((&param_3));
phi_5026_ = _e437;
}
let _e439 = phi_5026_;
let _e441 = given.uToned;
if (_e441 > 0f) {
let _e443 = clamp(_e439, 0f, 1f);
if (_e443 < 0.5f) {
let _e447 = given.uTones[0i];
let _e450 = given.uTones[1i];
phi_5027_ = mix(_e447, _e450, vec3(smoothstep(0f, 0.5f, _e443)));
} else {
let _e456 = given.uTones[1i];
let _e459 = given.uTones[2i];
phi_5027_ = mix(_e456, _e459, vec3(smoothstep(0.5f, 1f, _e443)));
}
let _e464 = phi_5027_;
let _e465 = (*c_5);
(*c_5) = mix(_e465, _e464, vec3(_e441));
}
let _e468 = (*c_5);
param_4 = _e468;
let _e469 = worldLight_f((&param_4));
let _e471 = (*c_5);
let _e474 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e469), _e471, vec3((1f + (select(1.2f, 1f, (_e474 < 0f)) * _e474)))), vec3<f32>(0f, 0f, 0f));
let _e484 = given.uMist[3u];
if (_e484 > 0f) {
let _e487 = (*p_1)[1u];
let _e489 = clamp((0.5f + _e487), 0f, 1f);
let _e491 = given.uMistFrom;
if (_e491 < 0f) {
phi_5028_ = mix(1f, (1f - _e489), -(_e491));
} else {
phi_5028_ = mix(1f, _e489, _e491);
}
let _e498 = phi_5028_;
let _e499 = (*c_5);
let _e501 = given.uMist;
(*c_5) = mix(_e499, _e501.xyz, vec3(clamp((_e484 * mix(1f, (1.4f * _e498), abs(_e491))), 0f, 1f)));
}
let _e510 = (*c_5);
let _e512 = given.uEdge;
let _e513 = (*p_1);
return (_e510 * (1f - (_e512 * smoothstep(0.3f, 1.05f, length((_e513 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = (*light);
(*light) = max(_e399, vec3<f32>(0f, 0f, 0f));
let _e401 = (*light);
let _e402 = (*light);
let _e406 = (*light);
(*light) = ((_e401 * (vec3<f32>(1f, 1f, 1f) + (_e402 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e406));
let _e409 = (*light);
return pow(_e409, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e404 = (*p_2);
let _e405 = floor(_e404);
let _e406 = (*p_2);
let _e407 = fract(_e406);
f = ((_e407 * _e407) * (vec2<f32>(3f, 3f) - (_e407 * 2f)));
param_5 = _e405;
let _e412 = hash21_f((&param_5));
param_6 = (_e405 + vec2<f32>(1f, 0f));
let _e414 = hash21_f((&param_6));
let _e416 = f[0u];
param_7 = (_e405 + vec2<f32>(0f, 1f));
let _e419 = hash21_f((&param_7));
param_8 = (_e405 + vec2<f32>(1f, 1f));
let _e421 = hash21_f((&param_8));
let _e422 = f[0u];
let _e425 = f[1u];
return mix(mix(_e412, _e414, _e416), mix(_e419, _e421, _e422), _e425);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e399 = (*a);
let _e400 = cos(_e399);
let _e401 = (*a);
let _e402 = sin(_e401);
return mat2x2<f32>(vec2<f32>(_e400, -(_e402)), vec2<f32>(_e402, _e400));
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_4764_: f32;
var phi_4763_: f32;
var phi_4762_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4764_ = 0.5f;
phi_4763_ = 0f;
phi_4762_ = 0i;
loop {
let _e402 = phi_4764_;
let _e404 = phi_4763_;
let _e406 = phi_4762_;
local = _e404;
if (_e406 < 5i) {
let _e408 = (*p_3);
param_9 = _e408;
let _e409 = noise_f((&param_9));
param_10 = 0.5f;
let _e412 = rot_f((&param_10));
let _e413 = (*p_3);
(*p_3) = (((_e412 * _e413) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e402 * 0.5f);
local_2 = (_e404 + (_e402 * _e409));
continue;
} else {
break;
}
continuing {
let _e423 = local_1;
phi_4764_ = _e423;
let _e426 = local_2;
phi_4763_ = _e426;
phi_4762_ = (_e406 + 1i);
}
}
let _e420 = local;
return _e420;
}
fn spStuff_f(was: ptr<function, vec3<f32>>, light_1: ptr<function, vec3<f32>>, g: ptr<function, vec3<f32>>, deep: ptr<function, f32>, depth: ptr<function, f32>, s: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, lit: ptr<function, f32>, off: ptr<function, f32>, foot: ptr<function, f32>, behind: ptr<function, vec3<f32>>, sun: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var f_1: vec3<f32>;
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
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var phi_4797_: vec3<f32>;
var phi_4800_: vec3<f32>;
var phi_4798_: vec3<f32>;
var phi_4801_: vec3<f32>;
var phi_4802_: vec3<f32>;
var phi_4803_: vec3<f32>;
var phi_4804_: vec3<f32>;
let _e430 = (*was);
let _e432 = (*g)[0u];
let _e434 = (*g)[1u];
let _e436 = (*g)[2u];
let _e438 = max(_e432, max(_e434, _e436));
let _e439 = spW;
let _e441 = spW;
let _e443 = (*foot);
let _e445 = (*off);
let _e446 = smoothstep((-0.2f * _e439), ((0.25f * _e441) + _e443), _e445);
let _e447 = (*v);
let _e448 = (*n);
let _e449 = reflect(_e447, _e448);
let _e450 = (*l);
let _e452 = clamp(dot(_e449, _e450), 0f, 1f);
let _e455 = given.uOwn[5i];
phi_4797_ = _e430;
if (_e455 < 0f) {
let _e457 = (*s);
param_11 = (_e457.xy * vec2<f32>(5f, 21f));
let _e460 = fbm_f((&param_11));
let _e461 = (*s);
param_12 = (_e461.xy * 70f);
let _e464 = noise_f((&param_12));
let _e467 = given.uKind[0i];
let _e473 = spFine;
let _e478 = (*s);
param_13 = (floor((_e478.xy * 1.7f)) + vec2<f32>(0.5f, 0.5f));
let _e483 = noise_f((&param_13));
let _e487 = ((((_e467 * _e467) * ((0.5f + (0.55f * _e460)) + ((0.3f * (_e464 - 0.5f)) * _e473))) + vec3<f32>(0.03f, 0.03f, 0.03f)) * (1f + (0.25f * (_e483 - 0.5f))));
let _e488 = (*g);
let _e492 = pow((_e488 / vec3(max(_e438, 0.001f))), vec3<f32>(2f, 2f, 2f));
let _e493 = (*deep);
let _e498 = (_e493 * (1f - exp((_e438 * -4f))));
let _e505 = (*light_1);
phi_4797_ = mix(_e430, (mix(_e487, ((_e487 * 0.2f) + (_e492 * 0.4f)), vec3((0.9f * _e498))) * ((_e505 * 1.35f) + ((_e492 * _e498) * (0.12f + (0.5f * _e438))))), vec3(-(_e455)));
}
let _e517 = phi_4797_;
phi_4800_ = _e517;
if (_e455 > 0f) {
let _e521 = given.uKind[0i];
let _e524 = (_e521 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e521 * 0.7f)));
let _e525 = (*s);
param_14 = (_e525.xy * vec2<f32>(90f, 14f));
let _e528 = noise_f((&param_14));
let _e529 = spFine;
f_1 = _e449;
let _e535 = (_e449.xy + vec2((0.14f * ((_e528 * _e529) - 0.5f))));
f_1[0u] = _e535.x;
f_1[1u] = _e535.y;
let _e540 = f_1[1u];
let _e541 = f_1[0u];
let _e546 = f_1;
let _e551 = (*light_1);
let _e555 = (*light_1)[0u];
let _e557 = (*light_1)[1u];
let _e560 = (*light_1)[2u];
let _e569 = (*lit);
let _e578 = (*g);
let _e579 = (*g);
let _e585 = (*depth);
let _e589 = (*deep);
let _e594 = (*light_1);
phi_4800_ = mix(_e517, ((((_e524 * (((_e551 * 0.35f) + vec3<f32>(0.05f, 0.05f, 0.05f)) + vec3((((smoothstep(-0.3f, 0.9f, (_e540 + (0.4f * _e541))) * 0.5f) + (0.8f * smoothstep(0.75f, 0.97f, dot(_e546, vec3<f32>(-0.55138016f, 0.45112923f, 0.7017566f))))) * (0.22f + (0.6f * ((_e555 + _e557) + _e560))))))) + ((mix(_e524, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e569) * ((2.2f * pow(_e452, 34f)) + (0.5f * pow(_e452, 6f))))) * (1f - ((0.75f * _e446) * _e585))) + (((((_e578 * _e579) / vec3(max(_e438, 0.001f))) * _e589) * (0.12f + (0.5f * _e438))) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e594))), vec3(_e455));
}
let _e601 = phi_4800_;
let _e604 = given.uOwn[4i];
phi_4801_ = _e601;
if (_e604 < 0f) {
let _e606 = (*foot);
let _e607 = (0.003f + _e606);
let _e608 = (-0.003f - _e606);
let _e610 = spIs[0u];
let _e611 = smoothstep(_e608, _e607, _e610);
let _e613 = spIs[1u];
let _e616 = spIs[2u];
let _e620 = given.uKind[1i];
let _e623 = given.uKind[3i];
let _e628 = given.uKind[2i];
let _e633 = given.uKind[0i];
let _e635 = mix(mix(mix(_e620, _e623, vec3(smoothstep(_e608, _e607, _e616))), _e628, vec3(smoothstep(_e608, _e607, _e613))), _e633, vec3(_e611));
let _e636 = spIn;
let _e638 = spFine;
phi_4798_ = _e635;
if (_e638 > 0f) {
let _e640 = spFine;
phi_4798_ = mix(_e635, _e623, vec3(((_e611 * _e640) * (1f - smoothstep(0.07f, (_e606 + 0.073f), length(_e636))))));
}
let _e649 = phi_4798_;
let _e651 = (*s);
param_15 = (_e651.xy * 9f);
let _e654 = noise_f((&param_15));
let _e658 = (((_e649 * _e649) * (0.8f + (0.4f * _e654))) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e659 = (*s);
param_16 = (_e659.xy * 30f);
let _e662 = noise_f((&param_16));
let _e666 = (*off);
let _e670 = (*off);
let _e671 = (*foot);
let _e674 = (_e670 / (0.005f + (0.6f * _e671)));
let _e677 = exp((-(_e674) * _e674));
let _e679 = spFine;
let _e683 = (*n);
let _e684 = (*s);
param_17 = (_e684.xy * 14f);
let _e687 = noise_f((&param_17));
let _e689 = (*s);
param_18 = ((_e689.xy * 14f) + vec2<f32>(37f, 37f));
let _e693 = noise_f((&param_18));
let _e698 = normalize((_e683 + (vec3<f32>((_e687 - 0.5f), (_e693 - 0.5f), 0f) * 0.06f)));
let _e699 = (*v);
let _e701 = (*l);
let _e703 = clamp(dot(reflect(_e699, _e698), _e701), 0f, 1f);
let _e704 = (*light_1);
let _e708 = (1f - _e677);
let _e709 = (*lit);
let _e720 = (*sun);
let _e722 = (*v);
let _e733 = (*light_1);
phi_4801_ = mix(_e601, (((((mix((vec3<f32>(0.86f, 0.83f, 0.76f) * (0.92f + (0.1f * _e662))), _e658, vec3(smoothstep(_e608, _e607, _e666))) * (1f - ((0.6f * _e677) * _e679))) * ((_e704 * 1.15f) + vec3<f32>(0.05f, 0.05f, 0.05f))) + (vec3<f32>(1f, 0.94f, 0.84f) * ((_e708 * _e709) * ((0.5f * pow(_e703, 60f)) + (0.12f * pow(_e703, 8f)))))) + ((_e720 * (_e708 * 0.1f)) * pow((1f - clamp(-(dot(_e722, _e698)), 0f, 1f)), 3f))) + (((_e658 * clamp(_e438, 0f, 1f)) * _e446) * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e733 * 0.5f)))), vec3(-(_e604)));
}
let _e742 = phi_4801_;
let _e745 = given.uOwn[7i];
phi_4802_ = _e742;
if (_e745 > 0f) {
let _e748 = (*s)[2u];
let _e749 = spWear;
let _e753 = spWear;
let _e758 = spDune;
let _e761 = spFine;
let _e763 = (*s);
param_19 = (_e763.xy * 41f);
let _e766 = noise_f((&param_19));
let _e767 = (*s);
param_20 = ((_e767.xy * 41f) + vec2<f32>(17f, 17f));
let _e771 = noise_f((&param_20));
let _e775 = ((-(_e758) * 0.7f) + ((vec2<f32>(_e766, _e771) - vec2<f32>(0.5f, 0.5f)) * (0.22f * _e761)));
let _e780 = (*l);
let _e784 = (*l)[2u];
let _e789 = given.uKind[2i];
let _e793 = (*s);
param_21 = (_e793.xy * 60f);
let _e796 = noise_f((&param_21));
let _e798 = spFine;
let _e801 = (*s);
param_22 = (_e801.xy * 13f);
let _e804 = noise_f((&param_22));
let _e808 = (*light_1);
let _e817 = (*s);
param_23 = (_e817.xy * 3f);
let _e820 = fbm_f((&param_23));
phi_4802_ = mix(_e742, (((((_e789 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e789 * 0.65f))) * ((0.88f + ((0.24f * _e796) * _e798)) + (0.12f * _e804))) * ((_e808 * (0.6f + (0.6f * (clamp(dot(normalize(vec3<f32>(_e775.x, _e775.y, 1f)), _e780), 0f, 1f) / max(_e784, 0.2f))))) + (_e789 * (0.25f * _e438)))) * 1.45f) * (0.75f + (0.5f * _e820))), vec3((((1f - smoothstep(-0.004f, 0.012f, (_e748 - _e749))) * smoothstep(-0.17f, -0.1f, _e753)) * smoothstep(0f, 0.25f, _e745))));
}
let _e827 = phi_4802_;
phi_4803_ = _e827;
if (_e745 < 0f) {
let _e829 = spDeep;
let _e830 = (-0.1f * _e829);
let _e832 = (*s)[2u];
let _e837 = (*s);
let _e839 = (*v);
let _e842 = (*v)[2u];
let _e847 = (*s)[2u];
let _e852 = spFine;
let _e854 = ((_e837.xy - ((_e839.xy / vec2(max(-(_e842), 0.12f))) * max((_e830 - _e847), 0f))) * 7f);
let _e856 = given.uTime;
let _e858 = vec2((_e856 * 0.21f));
let _e859 = (_e854 + _e858);
param_24 = _e859;
let _e860 = noise_f((&param_24));
param_25 = ((_e854 + vec2<f32>(0.3f, 0f)) + _e858);
let _e863 = noise_f((&param_25));
param_26 = _e859;
let _e865 = noise_f((&param_26));
param_27 = ((_e854 + vec2<f32>(0f, 0.3f)) + _e858);
let _e868 = noise_f((&param_27));
let _e873 = given.uLow;
let _e876 = ((vec2<f32>((_e860 - _e863), (_e865 - _e868)) * (_e852 * 0.05f)) * (1f + (5f * _e873)));
let _e880 = normalize(vec3<f32>(_e876.x, _e876.y, 1f));
let _e881 = (*v);
let _e883 = (*v);
let _e893 = given.uKind[2i];
let _e894 = (*g);
let _e901 = mix(_e893, (_e894 / vec3(max(_e438, 0.001f))), vec3(clamp((_e438 * 2f), 0f, 1f)));
let _e908 = (*light_1);
let _e912 = (*sun);
let _e917 = given.uKind[4i];
let _e918 = spRing;
let _e922 = (*l);
let _e927 = (*lit);
phi_4803_ = mix(_e827, ((mix((((_e827 * 0.45f) * _e901) + (((_e901 * _e901) * (0.04f + (0.5f * _e438))) * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e908))), _e912, vec3((0.3f + (0.7f * pow((1f - clamp(-(dot(_e883, _e880)), 0f, 1f)), 4f))))) + ((_e917 * _e918) * 0.8f)) + (vec3<f32>(1f, 0.9f, 0.72f) * ((pow(clamp(dot(reflect(_e881, _e880), _e922), 0f, 1f), 220f) * 3f) * clamp((_e927 * 2f), 0f, 1f)))), vec3((smoothstep(0f, 0.012f, (_e830 - _e832)) * -(_e745))));
}
let _e936 = phi_4803_;
phi_4804_ = _e936;
if (_e604 > 0f) {
let _e938 = (*depth);
let _e940 = (smoothstep(0.8f, 0.96f, _e938) * _e604);
let _e944 = (*behind);
let _e947 = (*depth);
let _e953 = (*n)[2u];
let _e959 = (*g);
let _e960 = (*g);
let _e965 = (*behind);
let _e966 = spRing;
let _e979 = given.uKind[4i];
let _e980 = spRing;
phi_4804_ = mix(((_e936 * (1f - (0.55f * _e604))) + (((((_e944 * _e604) * 0.3f) * clamp(_e947, 0f, 1f)) * (1f - _e940)) * (1f - smoothstep(0f, 0.35f, (_e953 + 0.25f))))), (((_e965 * (0.62f + (0.4f * _e966))) + ((((_e959 * _e960) / vec3(max(_e438, 0.001f))) * (0.1f + (0.5f * _e438))) / vec3((1f + _e438)))) + ((_e979 * _e980) * 0.3f)), vec3(_e940));
}
let _e987 = phi_4804_;
return _e987;
}
fn spPlaster_f(light_2: ptr<function, vec3<f32>>, g_1: ptr<function, vec3<f32>>, deep_1: ptr<function, f32>, s_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e405 = (*g_1)[0u];
let _e407 = (*g_1)[1u];
let _e409 = (*g_1)[2u];
let _e411 = max(_e405, max(_e407, _e409));
let _e412 = (*g_1);
let _e416 = pow((_e412 / vec3(max(_e411, 0.001f))), vec3<f32>(2.6f, 2.6f, 2.6f));
let _e417 = (*s_1);
param_28 = (_e417 * 60f);
let _e419 = noise_f((&param_28));
let _e421 = (*s_1);
param_29 = (_e421 * 23f);
let _e423 = noise_f((&param_29));
let _e427 = spFine;
let _e430 = (vec3<f32>(0.95f, 0.92f, 0.87f) * (0.94f + ((0.1f * ((_e419 * 0.6f) + (_e423 * 0.4f))) * _e427)));
let _e431 = (*deep_1);
let _e436 = (_e431 * (1f - exp((_e411 * -4f))));
let _e443 = (*light_2);
let _e446 = given.uEnergy;
return ((mix(_e430, (_e430 * (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e416 * 0.9f))), vec3((0.95f * _e436))) * (_e443 + ((_e416 * _e436) * (0.03f + ((0.2f * _e446) * _e411))))) * 1.4f);
}
fn spSky_f(h_1: ptr<function, f32>, a_1: ptr<function, f32>) -> vec3<f32> {
let _e402 = given.uKind[0i];
let _e406 = given.uKind[1i];
let _e412 = (*h_1);
let _e416 = (*a_1);
(*a_1) = max(_e416, 0f);
let _e419 = given.uLevel;
let _e425 = given.uKind[3i];
let _e426 = (*a_1);
let _e428 = (*a_1);
let _e430 = (*a_1);
let _e432 = (*a_1);
return ((mix((((_e406 * _e406) * 1.35f) + vec3<f32>(0.05f, 0.05f, 0.05f)), (((_e402 * _e402) * 0.9f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(smoothstep(-0.1f, 0.75f, _e412))) * (0.8f + (0.5f * _e419))) + (_e425 * ((((0.3f * _e426) * _e428) * _e430) + (0.6f * pow(_e432, 24f)))));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e399 = (*x);
let _e401 = (clamp(_e399, 0f, 1f) * 15f);
let _e403 = i32(floor(_e401));
let _e406 = given.uBands[_e403];
let _e411 = given.uBands[min((_e403 + 1i), 15i)];
return mix(_e406, _e411, fract(_e401));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e399 = (*k);
(*k) = clamp(_e399, 0f, 4f);
let _e401 = (*k);
let _e403 = i32(floor(_e401));
let _e406 = given.uKind[_e403];
let _e411 = given.uKind[min((_e403 + 1i), 4i)];
let _e412 = (*k);
return mix(_e406, _e411, vec3(fract(_e412)));
}
fn spStrap_f(e: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, k_1: ptr<function, f32>, t2_: ptr<function, vec2<f32>>, way: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var phi_4768_: f32;
var phi_4770_: f32;
let _e406 = (*e)[1u];
let _e408 = (*e)[0u];
let _e409 = (*k_1);
if (_e406 > (_e408 * _e409)) {
let _e412 = (*t2_);
let _e413 = (*e);
let _e416 = (*t2_)[1u];
let _e417 = (*e)[0u];
let _e420 = (*t2_)[0u];
let _e421 = (*e)[1u];
(*e) = vec2<f32>(dot(_e412, _e413), ((_e416 * _e417) - (_e420 * _e421)));
let _e425 = (*way);
(*way) = -(_e425);
}
let _e427 = (*r_1);
let _e428 = (*e)[0u];
let _e430 = (*e)[1u];
q_1 = vec2<f32>((_e427 - _e428), _e430);
let _e433 = q_1[0u];
let _e434 = spC;
let _e437 = q_1[1u];
let _e438 = spS;
let _e442 = q_1[0u];
let _e443 = spS;
let _e445 = q_1[1u];
let _e446 = spC;
let _e448 = ((_e442 * _e443) + (_e445 * _e446));
let _e449 = q_1[0u];
let _e450 = spC;
let _e452 = q_1[1u];
let _e453 = spS;
spSide = ((_e449 * _e450) - (_e452 * _e453));
let _e456 = spBow;
phi_4768_ = abs(((_e433 * _e434) - (_e437 * _e438)));
if (_e456 != 0f) {
let _e458 = spSide;
let _e459 = spBow;
let _e463 = spBow;
let _e465 = spBow;
spSide = ((_e458 + ((_e459 * _e448) * _e448)) / sqrt((1f + ((((4f * _e463) * _e465) * _e448) * _e448))));
let _e472 = spSide;
phi_4768_ = abs(_e472);
}
let _e475 = phi_4768_;
let _e476 = spOff;
let _e477 = spW;
spOff = min(_e476, (_e475 - _e477));
let _e480 = spFine;
let _e481 = spLift;
let _e484 = (*way);
let _e491 = spW;
let _e493 = (_e475 - (0.5f * _e491));
let _e495 = spFine;
let _e496 = spLift;
let _e504 = spW;
let _e509 = ((((((_e480 * _e481) * 0.009f) * _e484) * exp(((-(_e448) * _e448) * 600f))) - (((_e495 * _e496) * 0.006f) * exp(((_e493 * -285.71426f) * (_e493 * 285.71426f))))) - (0.16f * max((_e475 - (_e504 * 0.72f)), 0f)));
let _e512 = given.uOwn[3i];
phi_4770_ = _e509;
if (_e512 < 0f) {
let _e517 = spW;
phi_4770_ = (_e509 - (((_e512 * -0.9f) * _e475) * min((_e475 / _e517), 1f)));
}
let _e523 = phi_4770_;
let _e524 = spW;
let _e526 = (*z);
let _e530 = (*z);
return max(((_e475 - _e524) + (0.12f * min(_e526, 0f))), (_e530 - _e523));
}
fn spCut_f(s_2: ptr<function, vec3<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: f32;
var e_1: vec2<f32>;
var phi_4771_: f32;
var phi_4772_: f32;
var phi_4773_: f32;
var phi_4775_: f32;
var phi_4779_: f32;
let _e419 = (*s_2);
let _e420 = _e419.xy;
let _e425 = ((_e420 - (floor((_e420 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e426 = (*s_2);
let _e428 = (_e426.xy - vec2<f32>(0.5f, 0.8660254f));
let _e433 = ((_e428 - (floor((_e428 / vec2<f32>(1f, 1.7320508f))) * vec2<f32>(1f, 1.7320508f))) - vec2<f32>(0.5f, 0.8660254f));
let _e438 = select(_e433, _e425, vec2((dot(_e425, _e425) < dot(_e433, _e433))));
h_2 = _e438;
let _e440 = h_2[0u];
let _e442 = h_2[1u];
let _e445 = select(1f, -1f, ((_e440 * _e442) < 0f));
h_2 = abs(_e438);
let _e447 = h_2[1u];
let _e449 = h_2[0u];
let _e451 = ((0.8660254f * _e447) - (0.5f * _e449));
phi_4771_ = _e445;
if (_e451 > 0f) {
let _e455 = h_2;
h_2 = (_e455 - (vec2<f32>(-0.5f, 0.8660254f) * (2f * _e451)));
phi_4771_ = -(_e445);
}
let _e459 = phi_4771_;
let _e460 = h_2[1u];
phi_4772_ = _e459;
if (_e460 < 0f) {
let _e462 = h_2[1u];
h_2[1u] = -(_e462);
phi_4772_ = -(_e459);
}
let _e466 = phi_4772_;
let _e467 = h_2;
spIn = _e467;
spOff = 1f;
param_30 = _e467;
param_31 = 0.3943376f;
param_32 = 0.2679492f;
param_33 = vec2<f32>(0.8660254f, 0.5f);
param_34 = _e466;
let _e469 = (*s_2)[2u];
param_35 = _e469;
let _e470 = spStrap_f((&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
let _e471 = spSide;
spIs[0u] = _e471;
let _e473 = h_2[0u];
let _e475 = h_2[1u];
let _e477 = -(_e466);
param_36 = vec2<f32>((0.5f - _e473), _e475);
param_37 = 0.1056624f;
param_38 = 1f;
param_39 = vec2<f32>(0f, 1f);
param_40 = _e477;
let _e478 = (*s_2)[2u];
param_41 = _e478;
let _e479 = spStrap_f((&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41));
let _e481 = spSide;
spIs[1u] = _e481;
let _e483 = h_2[1u];
let _e485 = h_2[0u];
param_42 = vec2<f32>((0.2886751f - _e483), (0.5f - _e485));
param_43 = 0.1830127f;
param_44 = 0.5773503f;
param_45 = vec2<f32>(0.5f, 0.8660254f);
param_46 = _e477;
let _e488 = (*s_2)[2u];
param_47 = _e488;
let _e489 = spStrap_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
let _e491 = spSide;
spIs[2u] = _e491;
let _e493 = spDeep;
let _e495 = spOff;
let _e499 = (-(_e493) * (1f - (0.42f * smoothstep(0.022f, 0.034f, _e495))));
let _e500 = h_2[0u];
let _e502 = h_2[1u];
let _e505 = h_2[0u];
let _e507 = h_2[1u];
e_1 = vec2<f32>(((0.9659258f * _e500) + (0.258819f * _e502)), ((0.258819f * _e505) - (0.9659258f * _e507)));
let _e511 = spRin;
let _e513 = ((_e511 * 0.8f) - 0.05f);
let _e515 = e_1[0u];
let _e521 = e_1[1u];
let _e524 = vec2<f32>(((_e515 - (0.62f * _e513)) / (0.4f * _e513)), (_e521 / (0.14f * _e513)));
let _e526 = (1f - dot(_e524, _e524));
let _e529 = given.uOwn[4i];
let _e534 = given.uOwn[7i];
let _e538 = given.uVar;
if (_e538 < 0.5f) {
let _e542 = given.uOwn[6i];
phi_4773_ = max(_e542, 0f);
} else {
phi_4773_ = 0f;
}
let _e545 = phi_4773_;
let _e549 = ((1f - max(_e529, 0f)) * (1f - min((max(-(_e534), 0f) + _e545), 1f)));
phi_4775_ = _e499;
if (_e529 > 0f) {
let _e551 = spDeep;
phi_4775_ = mix(_e499, -(_e551), _e529);
}
let _e555 = phi_4775_;
let _e556 = spFine;
let _e559 = spDeep;
let _e569 = spDeep;
let _e571 = h_2;
let _e577 = ((_e555 + (((((_e549 * _e556) * 0.45f) * _e559) * smoothstep(0f, 0.6f, _e526)) * (1f - (0.35f * smoothstep(0.4f, 1f, _e526))))) + (((_e549 * 0.5f) * _e569) * (1f - smoothstep(0.11f, 0.17f, (length(_e571) / _e513)))));
phi_4779_ = _e577;
if (_e534 > 0f) {
let _e579 = spWear;
let _e583 = max((0.02f - abs((_e577 - _e579))), 0f);
let _e584 = spWear;
phi_4779_ = (max(_e577, _e584) + (((0.25f * _e583) * _e583) * 50f));
}
let _e591 = phi_4779_;
let _e592 = (*s_2)[2u];
return min(min(min(_e470, _e479), _e489), ((_e592 - _e591) * 0.8f));
}
fn spSun_f(s_3: ptr<function, vec3<f32>>, l_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> f32 {
var param_48: vec3<f32>;
var phi_4795_: f32;
var phi_4794_: f32;
var phi_4793_: i32;
var phi_4796_: f32;
var local_3: f32;
var local_4: f32;
phi_4795_ = 1f;
phi_4794_ = 0.014f;
phi_4793_ = 0i;
loop {
let _e403 = phi_4795_;
let _e405 = phi_4794_;
let _e407 = phi_4793_;
phi_4796_ = _e403;
if (_e407 < 7i) {
let _e409 = (*s_3);
let _e410 = (*l_1);
param_48 = (_e409 + (_e410 * _e405));
let _e413 = spCut_f((&param_48));
let _e415 = (*soft);
let _e420 = min(_e403, (0.5f + ((0.5f * _e413) / ((_e415 * _e405) + 0.001f))));
local_3 = _e420;
if (_e420 < 0.02f) {
phi_4796_ = _e420;
break;
}
let _e423 = (_e405 + max(_e413, 0.012f));
let _e425 = (*s_3)[2u];
let _e427 = (*l_1)[2u];
local_4 = _e423;
if ((_e425 + (_e427 * _e423)) > 0.009f) {
phi_4796_ = _e420;
break;
}
continue;
} else {
break;
}
continuing {
let _e438 = local_3;
phi_4795_ = _e438;
let _e441 = local_4;
phi_4794_ = _e441;
phi_4793_ = (_e407 + 1i);
}
}
let _e433 = phi_4796_;
return smoothstep(0f, 1f, clamp(_e433, 0f, 1f));
}
fn spGlow_f(m: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = spIn;
let _e401 = smoothstep(0.2f, 0.34f, length(_e399));
let _e403 = spIn;
let _e407 = (1f - smoothstep(0.1f, 0.15f, length((_e403 - vec2<f32>(0.5f, 0.2886751f)))));
let _e408 = spIn;
let _e418 = given.uKind[0i];
let _e421 = given.uDrone;
let _e425 = given.uKind[1i];
let _e428 = given.uPad;
let _e433 = given.uKind[3i];
let _e436 = given.uPhrase;
let _e442 = given.uKind[2i];
let _e443 = spOff;
let _e448 = given.uTexture;
let _e452 = spIn;
let _e453 = spIn;
let _e454 = dot(_e452, _e453);
let _e458 = (*m);
let _e463 = given.uKeys;
let _e467 = given.uMic;
return (((_e458 * 1.5f) + ((((((_e418 * (1f - _e401)) * _e421) + ((_e425 * clamp(((_e401 - _e407) - (1f - smoothstep(0.06f, 0.09f, length((_e408 - vec2<f32>(0.5f, 0f)))))), 0f, 1f)) * _e428)) + (((_e433 * _e407) * _e436) * 1.5f)) + (((_e442 * (1f - smoothstep(0.012f, 0.035f, _e443))) * _e448) * 1.2f)) * 0.85f)) + ((((_e433 * _e463) * 1.6f) + (vec3<f32>(1f, 0.7f, 0.4f) * _e467)) * exp((_e454 * -90f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_483_: bool;
var phi_490_: bool;
var phi_497_: bool;
let _e400 = (*uv)[0u];
let _e401 = (_e400 < 0f);
phi_483_ = _e401;
if !(_e401) {
let _e403 = (*uv)[0u];
phi_483_ = (_e403 > 1f);
}
let _e406 = phi_483_;
phi_490_ = _e406;
if !(_e406) {
let _e409 = (*uv)[1u];
phi_490_ = (_e409 < 0f);
}
let _e412 = phi_490_;
phi_497_ = _e412;
if !(_e412) {
let _e415 = (*uv)[1u];
phi_497_ = (_e415 > 1f);
}
let _e418 = phi_497_;
if _e418 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e419 = (*uv);
let _e420 = textureSample(uMapT, uMapS, _e419);
return _e420;
}
fn spNormal_f(s_4: ptr<function, vec3<f32>>, e_2: ptr<function, f32>) -> vec3<f32> {
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
let _e404 = (*s_4);
param_49 = _e404;
let _e405 = spCut_f((&param_49));
let _e406 = (*s_4);
let _e407 = (*e_2);
param_50 = (_e406 + vec3<f32>(_e407, 0f, 0f));
let _e410 = spCut_f((&param_50));
let _e412 = (*s_4);
let _e413 = (*e_2);
param_51 = (_e412 + vec3<f32>(0f, _e413, 0f));
let _e416 = spCut_f((&param_51));
let _e418 = (*s_4);
let _e419 = (*e_2);
param_52 = (_e418 + vec3<f32>(0f, 0f, _e419));
let _e422 = spCut_f((&param_52));
return normalize((vec3<f32>((_e410 - _e405), (_e416 - _e405), (_e422 - _e405)) + vec3<f32>(0f, 0f, 0.00001f)));
}
fn spWalk_f(s_5: ptr<function, vec3<f32>>, v_1: ptr<function, vec3<f32>>, w: ptr<function, f32>) -> vec3<f32> {
var param_53: vec3<f32>;
var phi_4785_: f32;
var phi_4782_: f32;
var phi_4781_: f32;
var phi_4780_: i32;
var phi_1081_: bool;
var phi_4791_: f32;
var phi_4792_: f32;
var phi_4790_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
phi_4785_ = 1f;
phi_4782_ = 0f;
phi_4781_ = 0f;
phi_4780_ = 0i;
loop {
let _e403 = phi_4785_;
let _e405 = phi_4782_;
let _e407 = phi_4781_;
let _e409 = phi_4780_;
phi_4792_ = _e407;
phi_4790_ = _e403;
if (_e409 < 12i) {
let _e411 = (*s_5);
let _e412 = (*v_1);
param_53 = (_e411 + (_e412 * _e407));
let _e415 = spCut_f((&param_53));
let _e416 = (_e415 > _e405);
local_6 = _e415;
phi_1081_ = _e416;
if _e416 {
let _e418 = (*s_5)[2u];
let _e420 = (*v_1)[2u];
phi_1081_ = ((_e418 + (_e420 * _e407)) > -0.03f);
}
let _e425 = phi_1081_;
phi_4791_ = _e403;
if (_e425 && (_e409 > 0i)) {
phi_4791_ = min(_e403, _e405);
}
let _e430 = phi_4791_;
let _e431 = (_e407 + _e415);
local_5 = _e430;
local_7 = _e431;
if (_e415 < 0.0008f) {
phi_4792_ = _e431;
phi_4790_ = _e430;
break;
}
continue;
} else {
break;
}
continuing {
let _e448 = local_5;
phi_4785_ = _e448;
let _e451 = local_6;
phi_4782_ = _e451;
let _e454 = local_7;
phi_4781_ = _e454;
phi_4780_ = (_e409 + 1i);
}
}
let _e435 = phi_4792_;
let _e437 = phi_4790_;
let _e438 = (*w);
spEdge = clamp((1f - (_e437 / _e438)), 0f, 1f);
let _e442 = (*s_5);
let _e443 = (*v_1);
return (_e442 + (_e443 * _e435));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e399 = (*p_4);
(*p_4) = fract((_e399 * 0.1031f));
let _e402 = (*p_4);
let _e403 = (*p_4);
let _e407 = (*p_4);
(*p_4) = (_e407 + vec3(dot(_e402, (_e403.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e411 = (*p_4)[0u];
let _e413 = (*p_4)[1u];
let _e416 = (*p_4)[2u];
return fract(((_e411 + _e413) * _e416));
}
fn noise_ff(p_5: ptr<function, vec3<f32>>) -> f32 {
var f_2: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
let _e408 = (*p_5);
let _e409 = floor(_e408);
let _e410 = (*p_5);
let _e411 = fract(_e410);
f_2 = ((_e411 * _e411) * (vec3<f32>(3f, 3f, 3f) - (_e411 * 2f)));
param_54 = _e409;
let _e416 = hash31_f((&param_54));
param_55 = (_e409 + vec3<f32>(1f, 0f, 0f));
let _e418 = hash31_f((&param_55));
let _e420 = f_2[0u];
param_56 = (_e409 + vec3<f32>(0f, 1f, 0f));
let _e423 = hash31_f((&param_56));
param_57 = (_e409 + vec3<f32>(1f, 1f, 0f));
let _e425 = hash31_f((&param_57));
let _e426 = f_2[0u];
let _e429 = f_2[1u];
param_58 = (_e409 + vec3<f32>(0f, 0f, 1f));
let _e432 = hash31_f((&param_58));
param_59 = (_e409 + vec3<f32>(1f, 0f, 1f));
let _e434 = hash31_f((&param_59));
let _e435 = f_2[0u];
param_60 = (_e409 + vec3<f32>(0f, 1f, 1f));
let _e438 = hash31_f((&param_60));
param_61 = (_e409 + vec3<f32>(1f, 1f, 1f));
let _e440 = hash31_f((&param_61));
let _e441 = f_2[0u];
let _e443 = f_2[1u];
let _e446 = f_2[2u];
return mix(mix(mix(_e416, _e418, _e420), mix(_e423, _e425, _e426), _e429), mix(mix(_e432, _e434, _e435), mix(_e438, _e440, _e441), _e443), _e446);
}
fn fbm_ff(p_6: ptr<function, vec3<f32>>) -> f32 {
var param_62: vec3<f32>;
var phi_4767_: f32;
var phi_4766_: f32;
var phi_4765_: i32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
phi_4767_ = 0.5f;
phi_4766_ = 0f;
phi_4765_ = 0i;
loop {
let _e401 = phi_4767_;
let _e403 = phi_4766_;
let _e405 = phi_4765_;
local_8 = _e403;
if (_e405 < 4i) {
let _e407 = (*p_6);
param_62 = _e407;
let _e408 = noise_ff((&param_62));
let _e411 = (*p_6);
(*p_6) = ((_e411 * 2.03f) + vec3<f32>(3.7f, 3.7f, 3.7f));
local_9 = (_e401 * 0.5f);
local_10 = (_e403 + (_e401 * _e408));
continue;
} else {
break;
}
continuing {
let _e420 = local_9;
phi_4767_ = _e420;
let _e423 = local_10;
phi_4766_ = _e423;
phi_4765_ = (_e405 + 1i);
}
}
let _e417 = local_8;
return _e417;
}
fn spDrift_f(w_1: ptr<function, vec3<f32>>, tx: ptr<function, vec3<f32>>, ty: ptr<function, vec3<f32>>) {
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
let _e405 = (*w_1);
param_63 = _e405;
let _e406 = fbm_ff((&param_63));
let _e407 = (*w_1);
param_64 = (_e407 * 9f);
let _e409 = noise_ff((&param_64));
let _e411 = (_e406 + (0.04f * _e409));
let _e412 = (*w_1);
let _e413 = (*tx);
param_65 = (_e412 + (_e413 * 0.04f));
let _e416 = fbm_ff((&param_65));
let _e417 = (*w_1);
let _e418 = (*ty);
param_66 = (_e417 + (_e418 * 0.04f));
let _e421 = fbm_ff((&param_66));
spDune = ((vec2<f32>(_e416, _e421) - vec2(_e411)) * vec2<f32>(25f, 25f));
let _e428 = given.uOwn[7i];
let _e429 = (0.25f * _e428);
let _e433 = (1f - smoothstep((0.62f - _e429), (0.78f - _e429), _e411));
spWear = (-0.2f + (0.229f * (1f - (_e433 * _e433))));
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var hole: vec4<f32>;
var v_2: vec3<f32>;
var ro: vec3<f32>;
var s_6: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var n_1: vec3<f32>;
var param_73: vec3<f32>;
var param_74: f32;
var place: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec3<f32>;
var l_2: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var a_2: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var r_2: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var x_1: vec3<f32>;
var uv_1: vec2<f32>;
var lv: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var l_3: vec3<f32>;
var sd: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var r_3: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var phi_4805_: f32;
var phi_4810_: f32;
var phi_4806_: f32;
var phi_2481_: bool;
var phi_2488_: bool;
var phi_4844_: vec3<f32>;
var phi_4846_: f32;
var phi_4850_: f32;
var phi_4852_: f32;
var phi_4855_: f32;
var phi_4853_: f32;
var phi_4856_: f32;
var phi_4857_: f32;
var phi_4858_: f32;
var phi_4890_: vec3<f32>;
var phi_4872_: vec3<f32>;
var phi_4971_: vec3<f32>;
var phi_5001_: f32;
var phi_4954_: vec3<f32>;
var phi_4811_: vec3<f32>;
var phi_4812_: vec3<f32>;
var phi_4813_: f32;
var phi_4838_: f32;
var phi_4825_: f32;
var phi_4819_: f32;
var phi_4827_: f32;
var phi_4828_: vec3<f32>;
var phi_4831_: f32;
var phi_4957_: vec3<f32>;
var phi_4987_: vec3<f32>;
var phi_5000_: f32;
var phi_4969_: vec3<f32>;
var phi_4953_: vec3<f32>;
var phi_4946_: f32;
var phi_4939_: f32;
var phi_4932_: f32;
var phi_4925_: vec3<f32>;
var phi_4918_: vec3<f32>;
var phi_4911_: f32;
var phi_4903_: f32;
var phi_4894_: vec3<f32>;
var phi_4886_: vec3<f32>;
var phi_5017_: vec3<f32>;
var phi_5020_: vec3<f32>;
var phi_5023_: vec3<f32>;
var phi_5024_: vec3<f32>;
let _e478 = given.uVar;
let _e481 = given.uTone;
let _e486 = given.uTime;
let _e492 = given.uLevel;
let _e495 = clamp((((0.8f + (0.16f * (_e481 - 0.5f))) + (0.05f * sin((_e486 * 0.05f)))) + (0.34f * _e492)), 0.66f, 1.13f);
let _e498 = given.uOwn[1i];
phi_4810_ = _e495;
if (_e498 != 0f) {
if (_e498 > 0f) {
phi_4805_ = mix(_e495, (1.22f + (0.12f * _e492)), _e498);
} else {
phi_4805_ = mix(_e495, (0.24f + (0.2f * _e492)), -(_e498));
}
let _e509 = phi_4805_;
phi_4810_ = _e509;
}
let _e511 = phi_4810_;
let _e514 = given.uOwn[3i];
spW = (0.025f * exp2((_e514 * select(1.3f, 1.15f, (_e514 > 0f)))));
let _e522 = given.uOwn[2i];
spBow = (_e522 * select(1.15f, 2.4f, (_e522 > 0f)));
let _e528 = given.uOwn[4i];
spLift = (1f - (0.8f * max(-(_e528), 0f)));
spWear = -1f;
spDune = vec2<f32>(0f, 0f);
spRing = 0f;
let _e535 = given.uOwn[6i];
let _e536 = max(_e535, 0f);
let _e538 = max(-(_e535), 0f);
let _e541 = given.uOwn[5i];
let _e542 = max(_e541, 0f);
let _e544 = max(-(_e541), 0f);
let _e545 = (_e528 > 0f);
if _e545 {
phi_4806_ = (1f + (0.35f * _e528));
} else {
phi_4806_ = (1f + (0.86f * _e528));
}
let _e551 = phi_4806_;
let _e552 = (_e528 != 0f);
phi_2481_ = _e552;
if !(_e552) {
phi_2481_ = (_e541 != 0f);
}
let _e556 = phi_2481_;
phi_2488_ = _e556;
if !(_e556) {
let _e560 = given.uOwn[7i];
phi_2488_ = (_e560 != 0f);
}
let _e563 = phi_2488_;
spC = cos(_e511);
spS = sin(_e511);
let _e569 = spS;
spRin = ((0.3943376f - ((0.1020614f / cos((_e511 - 0.2617994f))) * _e569)) * 1.0352762f);
let _e573 = spBow;
if (_e573 != 0f) {
let _e575 = spBow;
let _e576 = spS;
let _e577 = spC;
let _e580 = (_e575 * (_e576 - (0.2679492f * _e577)));
let _e581 = spC;
let _e582 = spS;
let _e584 = (_e581 + (0.2679492f * _e582));
let _e592 = (0.2113248f / (_e584 + sqrt(max(((_e584 * _e584) + (_e580 * 0.4226496f)), 0.01f))));
let _e593 = spS;
let _e596 = spBow;
let _e599 = spC;
spRin = (max(((0.3943376f - (_e592 * _e593)) + (((_e596 * _e592) * _e592) * _e599)), 0.05f) * 1.0352762f);
}
let _e604 = spRin;
spRin = max(_e604, 0.1f);
let _e608 = given.uRes[1u];
let _e609 = (1f / _e608);
hole = vec4<f32>(0f, 0f, 0f, 0f);
if !((_e478 > 0.5f)) {
let _e613 = given.uOwn[0i];
let _e615 = exp2((1.25f * _e613));
let _e620 = (1f - _e538);
let _e621 = ((0.62f + (0.03f * sin((_e486 * 0.031f)))) * _e620);
let _e627 = normalize(vec3<f32>(sin(_e621), (0.2f * _e620), -(cos(_e621))));
let _e628 = (_e536 > 0f);
phi_4844_ = _e627;
if _e628 {
phi_4844_ = normalize(mix(_e627, vec3<f32>(0.42f, 0.85f, -0.25f), vec3(_e536)));
}
let _e633 = phi_4844_;
let _e637 = normalize(cross(_e633, vec3<f32>(0f, (1f - _e536), _e536)));
let _e641 = (*p_7)[0u];
let _e645 = (*p_7)[1u];
let _e648 = normalize((((_e633 * 1.3f) + (_e637 * _e641)) + (cross(_e637, _e633) * _e645)));
v_2 = _e648;
ro = vec3<f32>(((0.2f * sin((_e486 * 0.017f))) + 0.2f), -0.2f, 1.55f);
let _e656 = ro[2u];
ro[2u] = (_e656 - (0.75f * _e536));
let _e659 = v_2[2u];
let _e663 = max(-(_e659), (0.08f - (0.055f * _e536)));
let _e664 = ro[2u];
let _e666 = ((_e664 - 0.009f) / _e663);
let _e668 = ((_e666 * _e609) * 0.7692308f);
let _e670 = ((_e668 / _e663) * _e615);
spFine = (1f - smoothstep(0.004f, 0.016f, _e670));
let _e673 = ro;
s_6 = (_e673 + (_e648 * _e666));
let _e677 = given.uTravel;
let _e680 = vec2<f32>(0f, ((0.05f * _e677) * _e536));
let _e683 = given.uOwn[7i];
if (_e683 > 0f) {
let _e685 = s_6;
let _e687 = (_e685.xy + _e680);
param_67 = vec3<f32>(_e687.x, _e687.y, 4f);
param_68 = vec3<f32>(1f, 0f, 0f);
param_69 = vec3<f32>(0f, 1f, 0f);
spDrift_f((&param_67), (&param_68), (&param_69));
}
let _e691 = s_6;
let _e697 = given.uHits;
let _e698 = (1f - _e697);
let _e701 = (((length((_e691.xy - vec2<f32>(0.95f, 0.12f))) - 0.1f) - (2.4f * _e698)) * 3.3333333f);
phi_4846_ = _e701;
if _e628 {
let _e702 = s_6;
phi_4846_ = mix(_e701, (((length((_e702.xy - vec2<f32>(0.55f, 0.9f))) - 0.1f) - (5f * _e698)) * 1.3333334f), _e536);
}
let _e712 = phi_4846_;
let _e716 = (_e697 * exp((-(_e712) * _e712)));
let _e718 = given.uSpace;
spDeep = ((0.105f + (0.03f * _e718)) + (0.04f * _e716));
let _e723 = spDeep;
spDeep = (_e723 * _e551);
spRing = _e716;
let _e726 = ((_e613 != 0f) || _e628);
if _e726 {
let _e727 = s_6;
let _e731 = ((_e727.xy * _e615) + (_e680 * _e615));
s_6[0u] = _e731.x;
s_6[1u] = _e731.y;
}
let _e737 = s_6;
param_70 = _e737;
param_71 = _e648;
param_72 = (_e668 * _e615);
let _e738 = spWalk_f((&param_70), (&param_71), (&param_72));
s_6 = _e738;
param_73 = _e738;
param_74 = max(0.002f, (0.4f * _e670));
let _e741 = spNormal_f((&param_73), (&param_74));
n_1 = _e741;
let _e742 = spOff;
let _e743 = s_6;
place = _e743.xy;
if _e726 {
let _e745 = s_6;
place = ((_e745.xy / vec2(_e615)) - _e680);
}
let _e751 = place[0u];
let _e754 = clamp(((_e751 * 0.25f) + 0.1f), 0f, 1f);
let _e756 = place[1u];
let _e759 = clamp((0.55f - (_e756 * 0.3846154f)), 0f, 1f);
phi_4855_ = _e759;
phi_4853_ = _e754;
if (_e535 != 0f) {
if _e628 {
let _e761 = place[0u];
phi_4850_ = (0.3f + (_e761 * 0.25f));
} else {
let _e764 = place[0u];
phi_4850_ = (0.42f + (_e764 * 0.43478262f));
}
let _e768 = phi_4850_;
let _e769 = abs(_e535);
if _e628 {
let _e772 = place[1u];
phi_4852_ = (0.95f - (_e772 * 0.25f));
} else {
let _e775 = place[1u];
phi_4852_ = (0.34f - (_e775 * 0.7407407f));
}
let _e779 = phi_4852_;
phi_4855_ = clamp(mix(_e759, _e779, _e769), 0f, 1f);
phi_4853_ = clamp(mix(_e754, _e768, _e769), 0f, 1f);
}
let _e783 = phi_4855_;
let _e785 = phi_4853_;
param_75 = vec2<f32>(_e785, _e783);
let _e787 = piece_f((&param_75));
param_76 = _e787.xyz;
let _e789 = spGlow_f((&param_76));
let _e791 = s_6[2u];
let _e793 = spDeep;
let _e796 = spEdge;
let _e798 = (clamp((-(_e791) / _e793), 0f, 1f) * (1f - _e796));
let _e800 = given.uLow;
l_2 = normalize(vec3<f32>(0.72f, 0.68f, ((0.5f - (0.15f * _e800)) + (0.04f * sin((_e486 * 0.023f))))));
let _e813 = place;
let _e817 = (((vec3<f32>(1f, 0.1f, 0.55f) + (vec3<f32>(-0.5f, 0f, 0f) * _e538)) + (vec3<f32>(0f, 0.9f, 0.1f) * _e536)) - vec3<f32>(_e813.x, _e813.y, 0f));
let _e818 = (_e542 > 0f);
if _e818 {
let _e819 = l_2;
l_2 = normalize(mix(_e819, normalize(_e817), vec3(_e542)));
}
let _e824 = s_6;
let _e825 = n_1;
param_77 = (_e824 + (_e825 * 0.003f));
let _e828 = l_2;
param_78 = _e828;
param_79 = 0.1f;
let _e829 = spSun_f((&param_77), (&param_78), (&param_79));
let _e830 = n_1;
let _e831 = l_2;
let _e836 = l_2[2u];
let _e839 = spEdge;
let _e845 = place;
let _e846 = (0.9f * _e536);
let _e852 = given.uLoop;
let _e853 = (6.2831855f * _e852);
a_2 = ((_e845 - vec2<f32>((1.3f - _e846), (-0.65f + _e846))) - (vec2<f32>(cos(_e853), sin(_e853)) * 0.12f));
let _e860 = a_2[0u];
let _e862 = a_2[1u];
let _e865 = ((_e860 - (0.45f * _e862)) + 1.75f);
a_2[0u] = abs(((_e865 - (floor((_e865 / 3.5f)) * 3.5f)) - 1.75f));
let _e872 = a_2[0u];
let _e874 = a_2[1u];
let _e880 = (3f * _e670);
let _e884 = (1f - smoothstep((-0.1f - _e880), (0.06f + _e880), (length(vec2<f32>((_e872 + 0.5f), (max(_e874, 0f) * 1.1f))) - 1.8f)));
phi_4856_ = _e884;
if (_e538 > 0f) {
let _e886 = place[1u];
let _e887 = place[0u];
phi_4856_ = mix(_e884, (1f - smoothstep(-0.02f, 0.03f, ((_e886 + (0.62f * _e887)) - 0.02f))), (_e538 * 0.999f));
}
let _e896 = phi_4856_;
phi_4857_ = _e896;
if (_e544 > 0f) {
phi_4857_ = mix(_e896, 1f, _e544);
}
let _e900 = phi_4857_;
phi_4858_ = _e900;
if _e818 {
let _e903 = _e817.xy;
phi_4858_ = mix(_e900, ((0.75f + (0.5f * _e492)) * exp(((-2.2f * dot(_e903, _e903)) / (1f + (1.2f * _e536))))), _e542);
}
let _e913 = phi_4858_;
let _e914 = place[0u];
let _e915 = place[1u];
let _e920 = given.uCue;
let _e928 = max(_e913, (_e920 * (1f - smoothstep(0.2f, 0.35f, abs((((_e914 - (0.45f * _e915)) - 0.1f) - (2.8f * (1f - _e920))))))));
let _e929 = smoothstep(0.012f, 0.05f, _e670);
let _e930 = mix(mix((((_e829 * clamp(dot(_e830, _e831), 0f, 1f)) / _e836) * 0.5f), 0.5f, _e839), 0.3f, _e929);
let _e931 = mix(mix(1f, (0.25f + (0.75f * smoothstep(-0.005f, 0.1f, _e742))), _e798), 0.75f, _e929);
let _e939 = n_1[1u];
let _e943 = n_1[0u];
let _e954 = n_1;
let _e955 = l_2;
param_80 = (_e785 * 4f);
let _e963 = kindColour_f((&param_80));
param_81 = _e785;
let _e964 = band_f((&param_81));
let _e968 = ((_e798 * (1f - (0.5f * _e929))) * _e931);
let _e971 = given.uKind[4i];
let _e972 = (_e971 * _e716);
let _e976 = (((((vec3<f32>(1.75f, 1.3f, 0.84f) * _e930) * _e928) + (((vec3<f32>(0.23f, 0.3f, 0.42f) * _e931) * ((0.68f + (0.36f * _e939)) + (0.3f * _e943))) * (1f - (0.75f * _e542)))) + ((((vec3<f32>(0.42f, 0.24f, 0.12f) * _e798) * _e931) * _e928) * clamp((0.6f - (0.6f * dot(_e954, _e955))), 0f, 1f))) + (_e972 * (0.08f + (0.9f * _e968))));
phi_4890_ = _e976;
if _e628 {
phi_4890_ = (_e976 + (((_e972 * 1.1f) * _e536) * (1f - _e929)));
}
let _e983 = phi_4890_;
let _e984 = l_2;
let _e986 = dot(_e648, vec3<f32>(0.717707f, 0.6778344f, 0.15949045f));
phi_4872_ = vec3<f32>(0f, 0f, 0f);
if _e545 {
let _e987 = (*p_7)[1u];
let _e990 = v_2[2u];
let _e993 = (*p_7);
param_82 = mix((0.35f + (0.8f * _e987)), (_e990 + 0.3f), _e536);
param_83 = mix((1f - (1.1f * length((_e993 - vec2<f32>(0.25f, 0.05f))))), _e986, _e536);
let _e999 = spSky_f((&param_82), (&param_83));
phi_4872_ = _e999;
}
let _e1001 = phi_4872_;
phi_4971_ = vec3<f32>(0f, 0f, 0f);
if _e563 {
let _e1002 = reflect(_e648, vec3<f32>(0f, 0f, 1f));
r_2 = _e1002;
let _e1004 = r_2[1u];
let _e1008 = r_2[2u];
param_84 = mix(((_e1004 * 0.6f) + 0.3f), _e1008, _e536);
param_85 = dot(_e1002, vec3<f32>(0.7126268f, 0.67303646f, 0.1979519f));
let _e1011 = spSky_f((&param_84), (&param_85));
phi_4971_ = _e1011;
}
let _e1013 = phi_4971_;
phi_5001_ = 0f;
phi_4954_ = _e1001;
if _e628 {
let _e1014 = v_2[2u];
let _e1018 = ((1f - smoothstep(0f, 0.09f, -(_e1014))) * _e536);
let _e1019 = v_2[2u];
param_86 = (_e1019 * 1.6f);
param_87 = _e986;
let _e1021 = spSky_f((&param_86), (&param_87));
phi_5001_ = _e1018;
phi_4954_ = mix(_e1001, _e1021, vec3(_e1018));
}
let _e1025 = phi_5001_;
let _e1027 = phi_4954_;
phi_5000_ = _e1025;
phi_4969_ = _e1013;
phi_4953_ = _e1027;
phi_4946_ = _e670;
phi_4939_ = _e742;
phi_4932_ = (_e930 * _e928);
phi_4925_ = _e984;
phi_4918_ = _e648;
phi_4911_ = _e798;
phi_4903_ = _e968;
phi_4894_ = (_e789 + ((_e963 * _e964) * 0.35f));
phi_4886_ = _e983;
} else {
let _e1030 = given.uRes[0u];
let _e1034 = (0.18f * (1f - smoothstep(0.6f, 1.1f, (_e1030 * _e609))));
let _e1036 = (*p_7)[0u];
(*p_7)[0u] = (_e1036 - _e1034);
let _e1038 = (_e536 > 0f);
if _e1038 {
let _e1039 = (*p_7)[0u];
let _e1040 = (*p_7)[0u];
(*p_7)[0u] = mix(_e1039, (_e1040 + _e1034), _e536);
}
let _e1043 = (_e535 != 0f);
phi_4811_ = vec3<f32>(0.27352405f, 0.9431864f, -0.18863727f);
if _e1043 {
phi_4811_ = normalize(mix(vec3<f32>(0.27352405f, 0.9431864f, -0.18863727f), select(vec3<f32>(0.95f, 0.42f, -0.35f), vec3<f32>(0f, 1f, 0f), vec3((_e535 > 0f))), vec3(abs(_e535))));
}
let _e1052 = phi_4811_;
let _e1053 = (0.9f * _e538);
let _e1057 = normalize(cross(_e1052, vec3<f32>(0.25f, _e1053, (1f - _e1053))));
let _e1060 = (*p_7)[0u];
let _e1064 = (*p_7)[1u];
let _e1067 = normalize((((_e1052 * 0.85f) + (_e1057 * _e1060)) + (cross(_e1057, _e1052) * _e1064)));
phi_4812_ = vec3<f32>(-0.12f, -0.2f, 0.1f);
if _e1043 {
phi_4812_ = mix(vec3<f32>(-0.12f, -0.2f, 0.1f), select(vec3<f32>(-0.45f, -0.05f, 0.15f), vec3<f32>(0f, -0.1f, 0f), vec3((_e535 > 0f))), vec3(abs(_e535)));
}
let _e1075 = phi_4812_;
let _e1076 = dot(_e1075, _e1067);
let _e1084 = (-(_e1076) + sqrt(max((((_e1076 * _e1076) - dot(_e1075, _e1075)) + 1f), 0f)));
let _e1086 = (_e1075 + (_e1067 * _e1084));
x_1 = _e1086;
let _e1087 = _e1086.xz;
let _e1088 = length(_e1087);
let _e1089 = (_e1088 + 0.0001f);
let _e1091 = x_1[2u];
let _e1094 = x_1[0u];
let _e1097 = (vec3<f32>(-(_e1091), 0f, _e1094) / vec3(_e1089));
let _e1098 = x_1[0u];
let _e1100 = x_1[1u];
let _e1104 = x_1[2u];
let _e1105 = x_1[1u];
let _e1108 = vec3<f32>(((_e1098 * _e1100) / _e1089), (-0.0001f - _e1088), ((_e1104 * _e1105) / _e1089));
let _e1111 = given.uOwn[0i];
let _e1112 = (_e1111 != 0f);
phi_4813_ = 12f;
if _e1112 {
phi_4813_ = floor(((12f * exp2((_e1111 * 1.1f))) + 0.5f));
}
let _e1119 = phi_4813_;
phi_4838_ = 0.15931821f;
phi_4825_ = 0.98722726f;
if (_e545 || _e1038) {
let _e1127 = ((0.16f + (0.22f * _e536)) * (1f - (0.6f * max(_e528, 0f))));
phi_4838_ = sin(_e1127);
phi_4825_ = cos(_e1127);
}
let _e1131 = phi_4838_;
let _e1133 = phi_4825_;
let _e1134 = x_1[2u];
let _e1135 = x_1[0u];
let _e1138 = x_1[1u];
uv_1 = ((vec2<f32>(atan2(_e1134, (_e1135 + 0.00001f)), log((_e1089 / max((1f + _e1138), 0.01f)))) * _e1119) * vec2<f32>(0.15915494f, 0.15915494f));
let _e1150 = vec3<f32>(dot(_e1067, _e1097), dot(_e1067, _e1108), -(dot(_e1067, _e1086)));
lv = _e1150;
let _e1155 = ((((_e1084 * _e609) * 1.1764705f) * _e1119) / (6.2831855f * _e1089));
let _e1157 = lv[2u];
let _e1160 = (_e1155 / max(-(_e1157), 0.2f));
spFine = (1f - smoothstep(0.004f, 0.016f, _e1160));
let _e1164 = uv_1[1u];
phi_4819_ = clamp((_e1164 * -0.23809525f), 0f, 1f);
if _e1112 {
let _e1168 = uv_1[1u];
phi_4819_ = clamp((-(_e1168) / (_e1119 * 0.35f)), 0f, 1f);
}
let _e1174 = phi_4819_;
if _e1038 {
let _e1179 = uv_1[0u];
uv_1[0u] = (_e1179 + (((_e536 * _e486) * 0.012f) * _e1119));
}
let _e1183 = given.uOwn[7i];
if (_e1183 > 0f) {
param_88 = ((_e1086 * 2.2f) + vec3<f32>(5f, 5f, 5f));
param_89 = _e1097;
param_90 = _e1108;
spDrift_f((&param_88), (&param_89), (&param_90));
}
let _e1190 = given.uHits;
let _e1193 = (((_e1174 * 4.2f) - 1f) - (3.6f * (1f - _e1190)));
let _e1198 = (_e1190 * exp(((_e1193 * -2.5f) * (_e1193 * 2.5f))));
let _e1200 = given.uSpace;
spDeep = ((0.1f + (0.03f * _e1200)) + (0.03f * _e1198));
let _e1205 = spDeep;
spDeep = (_e1205 * _e551);
spRing = _e1198;
let _e1207 = uv_1;
param_91 = vec3<f32>(_e1207.x, _e1207.y, 0.009f);
param_92 = _e1150;
param_93 = _e1155;
let _e1211 = spWalk_f((&param_91), (&param_92), (&param_93));
s_6 = _e1211;
param_94 = _e1211;
param_95 = max(0.002f, (0.4f * _e1160));
let _e1214 = spNormal_f((&param_94), (&param_95));
n_1 = _e1214;
let _e1215 = spOff;
let _e1217 = s_6[2u];
let _e1219 = spDeep;
let _e1222 = spEdge;
let _e1224 = (clamp((-(_e1217) / _e1219), 0f, 1f) * (1f - _e1222));
let _e1225 = x_1[0u];
let _e1226 = x_1[2u];
param_96 = vec2<f32>(fract(((atan2(_e1225, (_e1226 + 0.00001f)) * 0.15915494f) + 0.5f)), (0.1f + (0.8f * _e1174)));
let _e1235 = piece_f((&param_96));
param_97 = _e1235.xyz;
let _e1237 = spGlow_f((&param_97));
let _e1238 = (vec3<f32>(0f, 0.86f, 0f) - _e1086);
let _e1241 = dot(_e1238, _e1086);
let _e1247 = given.uLow;
let _e1251 = given.uLoop;
let _e1252 = (6.2831855f * _e1251);
let _e1260 = normalize(vec3<f32>(-0.8f, ((0.48f - (0.06f * _e1247)) + (0.04f * cos(_e1252))), (0.4f + (0.12f * sin(_e1252)))));
sd = _e1260;
let _e1261 = x_1[1u];
let _e1265 = sd[1u];
let _e1269 = (_e1086 + ((_e1260 * (_e1133 - _e1261)) / vec3(_e1265))).xz;
let _e1273 = (1f - smoothstep(-0.03f, 0.03f, (length(_e1269) - 0.23f)));
let _e1277 = given.uCue;
let _e1292 = normalize(mix(normalize(vec3<f32>(dot(_e1238, _e1097), dot(_e1238, _e1108), (0.12f - _e1241))), vec3<f32>(dot(_e1260, _e1097), dot(_e1260, _e1108), -(dot(_e1260, _e1086))), vec3(_e1273)));
l_3 = _e1292;
phi_4827_ = _e1273;
if (_e541 != 0f) {
phi_4827_ = (_e1273 * (1f - (0.7f * abs(_e541))));
}
let _e1299 = phi_4827_;
let _e1300 = s_6;
let _e1301 = n_1;
param_98 = (_e1300 + (_e1301 * 0.003f));
param_99 = _e1292;
param_100 = mix(0.25f, 0.1f, _e1299);
let _e1305 = spSun_f((&param_98), (&param_99), (&param_100));
let _e1306 = n_1;
let _e1311 = l_3[2u];
let _e1313 = spEdge;
let _e1314 = mix((_e1305 * clamp(dot(_e1306, _e1292), 0f, 1f)), clamp(_e1311, 0f, 1f), _e1313);
let _e1318 = mix(1f, (0.2f + (0.8f * smoothstep(-0.005f, 0.1f, _e1215))), _e1224);
let _e1323 = x_1[0u];
let _e1329 = (mix(((vec3<f32>(0.375f, 0.45f, 0.55f) / vec3((0.4f + dot(_e1238, _e1238)))) * (0.92f + (0.55f * _e1323))), vec3<f32>(3.1f, 2.25f, 1.35f), vec3(_e1299)) * _e1314);
phi_4828_ = _e1329;
if (_e544 > 0f) {
let _e1335 = x_1[0u];
let _e1336 = x_1[2u];
phi_4828_ = (_e1329 + ((((vec3<f32>(0.95f, 0.9f, 0.8f) * _e544) * _e1314) * (1f - _e1299)) * smoothstep(-1.1f, 0.7f, (_e1335 + (0.5f * _e1336)))));
}
let _e1343 = phi_4828_;
let _e1349 = n_1[1u];
param_101 = (_e1174 * 4f);
let _e1361 = kindColour_f((&param_101));
param_102 = (1f - _e1174);
let _e1363 = band_f((&param_102));
let _e1367 = (_e1224 * _e1318);
let _e1370 = given.uKind[4i];
let _e1375 = x_1[1u];
if (_e1375 > 0f) {
phi_4831_ = _e1089;
} else {
phi_4831_ = (1.9999f - _e1088);
}
let _e1379 = phi_4831_;
let _e1380 = (_e1379 / _e1131);
let _e1381 = (4f / _e608);
let _e1383 = smoothstep(1.3f, (1.3f + _e1381), _e1380);
param_103 = ((_e1087 * 12f) + vec2((_e486 * 0.02f)));
let _e1402 = noise_f((&param_103));
let _e1409 = (1f - smoothstep((1f - (8f / _e608)), 1f, _e1380));
phi_4957_ = vec3<f32>(0f, 0f, 0f);
if _e545 {
let _e1416 = x_1[1u];
param_104 = (0.1f + (0.9f * _e1416));
param_105 = dot(_e1086, vec3<f32>(0.59136367f, 0.645124f, 0.483843f));
let _e1420 = spSky_f((&param_104), (&param_105));
phi_4957_ = _e1420;
}
let _e1422 = phi_4957_;
phi_4987_ = vec3<f32>(0f, 0f, 0f);
if _e563 {
let _e1423 = reflect(_e1150, vec3<f32>(0f, 0f, 1f));
r_3 = _e1423;
let _e1425 = r_3[1u];
param_106 = ((0.5f * _e1425) + 0.4f);
param_107 = dot(_e1423, _e1292);
let _e1429 = spSky_f((&param_106), (&param_107));
phi_4987_ = _e1429;
}
let _e1431 = phi_4987_;
if _e1038 {
param_108 = ((_e1087 * 6f) + vec2((_e486 * 0.012f)));
let _e1436 = fbm_f((&param_108));
let _e1439 = x_1[0u];
let _e1442 = x_1[2u];
param_109 = (0.15f + (0.9f * _e1436));
param_110 = ((0.7f + (0.6f * _e1439)) + (0.3f * _e1442));
let _e1445 = spSky_f((&param_109), (&param_110));
let _e1446 = (_e1445 * 1.15f);
hole = vec4<f32>(_e1446.x, _e1446.y, _e1446.z, (_e536 * _e1409));
}
phi_5000_ = (_e1383 - 1f);
phi_4969_ = _e1431;
phi_4953_ = _e1422;
phi_4946_ = _e1160;
phi_4939_ = _e1215;
phi_4932_ = (_e1314 * mix(0.5f, 1.3f, _e1299));
phi_4925_ = _e1292;
phi_4918_ = _e1150;
phi_4911_ = _e1224;
phi_4903_ = (_e1367 * step(1.3f, _e1380));
phi_4894_ = (_e1237 + ((_e1361 * _e1363) * 0.35f));
phi_4886_ = mix(mix(mix(((((_e1343 + ((vec3<f32>(1.8f, 1.3f, 0.75f) * (_e1277 * (1f - smoothstep(0.06f, 0.16f, abs(((dot(_e1087, vec2<f32>(0.95f, 0.3f)) + 0.5f) - (1.3f * (1f - _e1277)))))))) * _e1314)) + ((vec3<f32>(0.12f, 0.085f, 0.068f) * _e1318) * (0.7f + (0.6f * _e1349)))) + ((vec3<f32>(0.34f, 0.2f, 0.09f) * exp((-3.5f * dot(_e1269, _e1269)))) * _e1318)) + ((_e1370 * _e1198) * (0.05f + _e1367))), vec3<f32>(0.9f, 0.85f, 0.8f), vec3(((1f - _e1383) * (0.75f + (0.2f * cos(((_e1380 - 1.06f) * 52f))))))), vec3<f32>(0.12f, 0.09f, 0.07f), vec3((1f - smoothstep((1.05f - _e1381), 1.05f, _e1380)))), (vec3<f32>(1.1f, 1.5f, 2f) + vec3((0.6f * _e1402))), vec3(_e1409));
}
let _e1454 = phi_5000_;
let _e1456 = phi_4969_;
let _e1458 = phi_4953_;
let _e1460 = phi_4946_;
let _e1462 = phi_4939_;
let _e1464 = phi_4932_;
let _e1466 = phi_4925_;
let _e1468 = phi_4918_;
let _e1470 = phi_4911_;
let _e1472 = phi_4903_;
let _e1474 = phi_4894_;
let _e1476 = phi_4886_;
param_111 = _e1476;
param_112 = _e1474;
param_113 = _e1472;
let _e1477 = s_6;
param_114 = _e1477.xy;
let _e1479 = spPlaster_f((&param_111), (&param_112), (&param_113), (&param_114));
phi_5020_ = _e1479;
if _e563 {
param_115 = _e1479;
param_116 = _e1476;
param_117 = _e1474;
param_118 = _e1472;
param_119 = _e1470;
let _e1480 = s_6;
param_120 = _e1480;
let _e1481 = n_1;
param_121 = _e1481;
param_122 = _e1468;
param_123 = _e1466;
param_124 = _e1464;
param_125 = _e1462;
param_126 = _e1460;
param_127 = _e1458;
param_128 = _e1456;
let _e1482 = spStuff_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
if (_e1454 < 0f) {
phi_5017_ = mix(_e1482, _e1479, vec3(-(_e1454)));
} else {
phi_5017_ = _e1482;
}
let _e1488 = phi_5017_;
phi_5020_ = _e1488;
}
let _e1490 = phi_5020_;
phi_5023_ = _e1490;
if (_e1454 > 0f) {
phi_5023_ = mix(_e1490, _e1458, vec3(_e1454));
}
let _e1495 = phi_5023_;
let _e1497 = hole[3u];
phi_5024_ = _e1495;
if (_e1497 > 0f) {
let _e1499 = hole;
let _e1501 = hole[3u];
phi_5024_ = mix(_e1495, _e1499.xyz, vec3(_e1501));
}
let _e1505 = phi_5024_;
param_129 = _e1505;
let _e1506 = screenOf_f((&param_129));
return _e1506;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_130: f32;
var phi_5025_: f32;
let _e402 = given.uStand[0u];
param_130 = _e402;
let _e403 = rot_f((&param_130));
let _e404 = (*p_8);
(*p_8) = (_e403 * _e404);
let _e408 = given.uBend[0u];
if (_e408 > 1.5f) {
let _e410 = (6.2831855f / _e408);
let _e411 = (*p_8);
let _e412 = length(_e411);
if (_e412 > 0.00001f) {
let _e415 = (*p_8)[1u];
let _e417 = (*p_8)[0u];
phi_5025_ = atan2(_e415, _e417);
} else {
phi_5025_ = 0f;
}
let _e420 = phi_5025_;
let _e427 = abs(((_e420 - (floor((_e420 / _e410)) * _e410)) - (3.1415927f / _e408)));
(*p_8) = (vec2<f32>(cos(_e427), sin(_e427)) * _e412);
}
let _e434 = given.uBend[1u];
let _e436 = (*p_8);
let _e437 = (*p_8);
let _e442 = (*p_8);
(*p_8) = (_e442 * max(0.2f, (1f + ((0.55f * _e434) * dot(_e436, _e437)))));
let _e446 = given.uBend[2u];
let _e449 = (*p_8)[1u];
let _e452 = given.uTime;
let _e456 = (*p_8)[1u];
let _e464 = (*p_8)[0u];
let _e469 = (*p_8)[0u];
let _e478 = (*p_8);
(*p_8) = (_e478 + (vec2<f32>((sin(((_e449 * 9f) + (_e452 * 0.53f))) + (0.6f * sin(((_e456 * 21f) - (_e452 * 0.71f))))), (sin(((_e464 * 8f) - (_e452 * 0.47f))) + (0.6f * sin(((_e469 * 19f) + (_e452 * 0.67f)))))) * (0.02f * _e446)));
let _e480 = (*p_8);
let _e483 = given.uStand[3u];
let _e487 = given.uStand;
return ((_e480 / vec2(_e483)) + _e487.yz);
}
fn main_1() {
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec3<f32>;
var param_134: vec2<f32>;
var param_135: vec3<f32>;
var param_136: f32;
var param_137: vec3<f32>;
var param_138: vec2<f32>;
var phi_4760_: vec2<f32>;
var phi_4761_: vec3<f32>;
let _e407 = gl_FragCoord_1[0u];
let _e410 = given.uRes[1u];
let _e412 = gl_FragCoord_1[1u];
let _e414 = gl_FragCoord_1;
let _e419 = vec4<f32>(_e407, (_e410 - _e412), _e414.z, _e414.w).xy;
let _e421 = given.uRes;
let _e425 = ((_e419 - (_e421 * 0.5f)) / vec2(_e410));
let _e427 = given.uSize;
let _e430 = (_e425 / vec2((0.5f + _e427)));
let _e432 = given.uWorld;
let _e433 = (_e432 > 0.5f);
phi_4760_ = _e430;
if _e433 {
param_131 = _e430;
let _e434 = worldStand_f((&param_131));
phi_4760_ = _e434;
}
let _e436 = phi_4760_;
param_132 = _e436;
let _e437 = render_f((&param_132));
let _e438 = max(_e437, vec3<f32>(0f, 0f, 0f));
phi_4761_ = _e438;
if _e433 {
param_133 = _e438;
param_134 = _e425;
let _e439 = worldColour_f((&param_133), (&param_134));
phi_4761_ = _e439;
}
let _e441 = phi_4761_;
param_135 = _e441;
let _e443 = given.uHue;
param_136 = _e443;
let _e444 = hueShift_f((&param_135), (&param_136));
param_137 = _e444;
let _e445 = grade_f((&param_137));
let _e447 = given.uTime;
param_138 = (_e419 + vec2((fract(_e447) * 91.7f)));
let _e452 = hash21_f((&param_138));
let _e457 = clamp((_e445 + vec3(((_e452 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e457.x, _e457.y, _e457.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
